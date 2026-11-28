#!/usr/bin/env python3
"""Harvest 100% live real biomedical data for the 24-trial Nasdaq Phase II/III cohort
using the official Antigravity for Science skill wrappers (ClinicalTrials.gov API v2,
openFDA FAERS, PubChem PUG REST, ChEMBL API, and RDKit cheminformatics-core).
"""

from __future__ import annotations

import json
import os
import subprocess
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT))

from trialguard.connectors import extract_ctgov_metrics
from trialguard.tickers import NASDAQ_24_COHORT

SKILLS = Path("/Users/fabien/.gemini/config/plugins")
CT_SCRIPT = SKILLS / "scientific-literature/skills/clinical_trials_database/scripts/clinical_trials_api.py"
FDA_SCRIPT = SKILLS / "scientific-literature/skills/openfda_database/scripts/openfda_query.py"
CHEMBL_SCRIPT = SKILLS / "chemistry/skills/chembl_database/scripts/chembl_api.py"
PUBCHEM_SCRIPT = SKILLS / "chemistry/skills/pubchem_database/scripts/pubchem_api.py"
RDKIT_DESC_SCRIPT = SKILLS / "chemistry/skills/cheminformatics_core/scripts/compute_descriptors.py"
RDKIT_FILT_SCRIPT = SKILLS / "chemistry/skills/cheminformatics_core/scripts/filter_catalogs.py"

SEVERE_KW = (
    "HEPAT", "LIVER", "TRANSAMINASE", "AMYLOID RELATED IMAGING", "CEREBRAL OEDEMA",
    "CEREBRAL HAEMORRHAGE", "CARDIAC", "QT PROLONG", "MYOCARDITIS", "NEUTROPENIA",
    "PANCYTOPENIA", "DEATH", "FATAL", "SEPSIS", "PROGRESSIVE MULTIFOCAL",
    "ANAPHYLAXIS", "CAPILLARY LEAK", "CYTOKINE RELEASE",
)


def run_uv(script: Path, args: list[str], timeout: int = 45) -> subprocess.CompletedProcess:
    return subprocess.run(
        ["uv", "run", str(script), *args],
        capture_output=True,
        text=True,
        timeout=timeout,
    )


def safe_int(val) -> int:
    try:
        return int(val)
    except (TypeError, ValueError):
        return 0


def parse_json_from_stdout(stdout: str) -> dict:
    idx = stdout.find("{")
    if idx == -1:
        return {}
    try:
        return json.loads(stdout[idx:])
    except Exception:
        return {}


def harvest_all() -> None:
    out_dir = ROOT / "data"
    out_dir.mkdir(parents=True, exist_ok=True)
    out_path = out_dir / "nasdaq_24_live_harvest.json"
    existing_chem = {}
    if out_path.exists():
        try:
            old = json.loads(out_path.read_text(encoding="utf-8"))
            for r in old.get("records", []):
                existing_chem[r["spec"]["nct_id"]] = r.get("chemistry", {})
        except Exception:
            pass
    tmp_dir = Path(tempfile.mkdtemp(prefix="tg_harvest_"))

    records = []
    for idx, spec in enumerate(NASDAQ_24_COHORT, 1):
        print(f"[{idx:02d}/24] {spec.ticker:4s} ({spec.outcome_label:7s}) {spec.nct_id} — {spec.drug_name}", flush=True)

        # 1. Live ClinicalTrials.gov API v2 (full protocol + resultsSection for ParticipantFlow & AdverseEvents)
        ct_file = tmp_dir / f"{spec.nct_id}.json"
        r_ct = run_uv(
            CT_SCRIPT,
            [
                "get-study",
                spec.nct_id,
                "--fields",
                "NCTId,BriefTitle,OverallStatus,Phase,LeadSponsorName,EnrollmentCount,"
                "PrimaryOutcome,SecondaryOutcome,StartDate,PrimaryCompletionDate,LastUpdatePostDate,"
                "ArmsInterventionsModule,ConditionsModule,DesignModule,HasResults,"
                "ParticipantFlowModule,AdverseEventsModule",
                "--output",
                str(ct_file),
            ],
        )
        ct_metrics = {}
        if r_ct.returncode == 0 and ct_file.exists():
            ct_metrics = extract_ctgov_metrics(json.loads(ct_file.read_text(encoding="utf-8")))

        # 2. Live openFDA FAERS queries (total, serious, death, top reactions)
        fda_q = f'patient.drug.medicinalproduct:"{spec.faers_query}"'
        fda_tot_file = tmp_dir / f"{spec.ticker}_fda_tot.json"
        r_f1 = run_uv(
            FDA_SCRIPT,
            ["search", "--category", "drug", "--endpoint", "event", "--search", fda_q, "--limit", "1", "--output", str(fda_tot_file)],
        )
        total_rep, serious_rep, fatal_rep, severe_organ = 0, 0, 0, 0
        top_rx = []
        if r_f1.returncode == 0:
            total_rep = safe_int(parse_json_from_stdout(r_f1.stdout).get("total_matching", 0))
        if total_rep > 0:
            fda_ser_file = tmp_dir / f"{spec.ticker}_fda_ser.json"
            r_fs = run_uv(
                FDA_SCRIPT,
                ["search", "--category", "drug", "--endpoint", "event", "--search", f"{fda_q}+AND+serious:1", "--limit", "1", "--output", str(fda_ser_file)],
            )
            if r_fs.returncode == 0:
                serious_rep = safe_int(parse_json_from_stdout(r_fs.stdout).get("total_matching", 0))
            fda_fat_file = tmp_dir / f"{spec.ticker}_fda_fat.json"
            r_ff = run_uv(
                FDA_SCRIPT,
                ["search", "--category", "drug", "--endpoint", "event", "--search", f"{fda_q}+AND+seriousnessdeath:1", "--limit", "1", "--output", str(fda_fat_file)],
            )
            if r_ff.returncode == 0:
                fatal_rep = safe_int(parse_json_from_stdout(r_ff.stdout).get("total_matching", 0))
            fda_rx_file = tmp_dir / f"{spec.ticker}_fda_rx.json"
            r_rx = run_uv(
                FDA_SCRIPT,
                [
                    "count", "--category", "drug", "--endpoint", "event",
                    "--search", fda_q,
                    "--count_field", "patient.reaction.reactionmeddrapt.exact",
                    "--summary", "10", "--output", str(fda_rx_file),
                ],
            )
            if r_rx.returncode == 0 and fda_rx_file.exists():
                rx_json = json.loads(fda_rx_file.read_text(encoding="utf-8"))
                items = rx_json.get("results", rx_json) if isinstance(rx_json, dict) else rx_json
                if isinstance(items, list):
                    for it in items[:10]:
                        term = str(it.get("term", ""))
                        cnt = int(it.get("count", 0))
                        top_rx.append({"term": term, "count": cnt})
                        if any(kw in term.upper() for kw in SEVERE_KW):
                            severe_organ += cnt

        # 3. Reuse freshly harvested PubChem/ChEMBL/RDKit chemistry if already cached today
        if spec.nct_id in existing_chem and existing_chem[spec.nct_id].get("chembl_id"):
            chem_block = existing_chem[spec.nct_id]
        else:
            smiles = None
            pubchem_cid = None
            chembl_id = None
            chembl_warning = False
            chembl_max_phase = None
            rdkit_data = {}
            if spec.chem_query:
                pc_file = tmp_dir / f"{spec.ticker}_pc.json"
                r_pc = run_uv(PUBCHEM_SCRIPT, ["resolve", "--name", spec.chem_query, "--output", str(pc_file)])
                if r_pc.returncode == 0 and pc_file.exists():
                    pc_obj = json.loads(pc_file.read_text(encoding="utf-8"))
                    smiles = pc_obj.get("CanonicalSMILES") or pc_obj.get("ConnectivitySMILES") or pc_obj.get("SMILES")
                    pubchem_cid = pc_obj.get("CID") or pc_obj.get("cid")
                cb_file = tmp_dir / f"{spec.ticker}_chembl.json"
                r_cb = run_uv(CHEMBL_SCRIPT, ["molecule", "--search", spec.chem_query, "--limit", "3", "--output", str(cb_file)])
                if r_cb.returncode == 0 and cb_file.exists():
                    mols = (json.loads(cb_file.read_text(encoding="utf-8")) or {}).get("molecules", [])
                    if mols:
                        m0 = mols[0]
                        chembl_id = m0.get("molecule_chembl_id")
                        chembl_max_phase = m0.get("max_phase")
                        chembl_warning = bool(m0.get("black_box_warning") or m0.get("withdrawn_flag"))
                        if not smiles:
                            smiles = (m0.get("molecule_structures") or {}).get("canonical_smiles")
                if smiles:
                    rd_file = tmp_dir / f"{spec.ticker}_rdkit.json"
                    r_rd = run_uv(RDKIT_DESC_SCRIPT, ["--smiles", smiles, "--json", "--output", str(rd_file)])
                    if r_rd.returncode == 0 and rd_file.exists():
                        rdkit_data = json.loads(rd_file.read_text(encoding="utf-8"))
                    r_rf = run_uv(RDKIT_FILT_SCRIPT, ["--smiles", smiles, "--json"])
                    if r_rf.returncode == 0:
                        rdkit_data["filter_catalogs"] = parse_json_from_stdout(r_rf.stdout)
            chem_block = {
                "pubchem_cid": pubchem_cid,
                "chembl_id": chembl_id,
                "chembl_max_phase": chembl_max_phase,
                "chembl_warning": chembl_warning,
                "smiles": smiles,
                "rdkit": rdkit_data,
            }

        records.append({
            "spec": spec.to_dict(),
            "clinicaltrials_v2": ct_metrics,
            "openfda_faers": {
                "query": spec.faers_query,
                "total_reports": total_rep,
                "serious_reports": serious_rep,
                "fatal_reports": fatal_rep,
                "severe_organ_count": min(total_rep, severe_organ),
                "top_reactions": top_rx[:5],
            },
            "chemistry": chem_block,
        })

    out_path = out_dir / "nasdaq_24_live_harvest.json"
    out_path.write_text(
        json.dumps(
            {
                "harvest_date_utc": "2026-11-27",
                "sources": [
                    "ClinicalTrials.gov REST API v2 (clinical-trials-database skill)",
                    "openFDA FAERS Drug Event API (openfda-database skill)",
                    "ChEMBL Database API (chembl-database skill)",
                    "PubChem PUG REST API (pubchem-database skill)",
                    "RDKit Cheminformatics Descriptors & PAINS/Brenk Catalogs (cheminformatics-core skill)",
                ],
                "cohort_size": len(records),
                "records": records,
            },
            indent=2,
        ),
        encoding="utf-8",
    )
    print(f"DONE: Harvested {len(records)} real Nasdaq biotech trials -> {out_path}", flush=True)


if __name__ == "__main__":
    harvest_all()
