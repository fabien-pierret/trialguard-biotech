"""Live biomedical API connectors (ClinicalTrials.gov v2, openFDA FAERS, PubChem, ChEMBL, RDKit, optional AlphaGenome AVI).

Respects polite rate limits and retries. No API keys are printed or required for
ClinicalTrials.gov, openFDA (keyless tier), PubChem, ChEMBL, or RDKit.
AlphaGenome Atlas AVI queries are activated only when ALPHAGENOME_API_KEY is
present in the environment and are framed strictly as research-only molecular annotations.
"""

from __future__ import annotations

import json
import os
import time
import urllib.error
import urllib.parse
import urllib.request
from typing import Any, Dict, List, Optional, Tuple

USER_AGENT = "TrialGuard-Biotech-Auditor/0.1.0 (https://biotech.wallstreetdebug.com)"

SEVERE_MEDDRA_KEYWORDS = (
    "HEPAT",
    "LIVER",
    "TRANSAMINASE",
    "AMYLOID RELATED IMAGING",
    "CEREBRAL OEDEMA",
    "CEREBRAL HAEMORRHAGE",
    "CARDIAC",
    "QT PROLONG",
    "MYOCARDITIS",
    "NEUTROPENIA",
    "PANCYTOPENIA",
    "DEATH",
    "FATAL",
    "SEPSIS",
    "PROGRESSIVE MULTIFOCAL",
    "ANAPHYLAXIS",
    "CAPILLARY LEAK",
    "CYTOKINE RELEASE",
)


def _http_get_json(url: str, timeout: int = 20, retries: int = 2) -> Optional[Dict[str, Any]]:
    req = urllib.request.Request(url, headers={"User-Agent": USER_AGENT, "Accept": "application/json"})
    for attempt in range(retries + 1):
        try:
            with urllib.request.urlopen(req, timeout=timeout) as resp:
                return json.loads(resp.read().decode("utf-8"))
        except urllib.error.HTTPError as e:
            if e.code == 404:
                return None
            if attempt < retries and e.code in (429, 500, 502, 503, 504):
                time.sleep(1.0 * (attempt + 1))
                continue
            return None
        except Exception:
            if attempt < retries:
                time.sleep(0.8 * (attempt + 1))
                continue
            return None
    return None


def fetch_clinical_trial_v2(nct_id: str) -> Optional[Dict[str, Any]]:
    """Fetch study protocol and results summary from ClinicalTrials.gov REST API v2."""
    nct = nct_id.strip().upper()
    url = f"https://clinicaltrials.gov/api/v2/studies/{urllib.parse.quote(nct)}"
    return _http_get_json(url, timeout=25)


def extract_ctgov_metrics(study: Dict[str, Any]) -> Dict[str, Any]:
    """Extract deterministic protocol, attrition (participantFlow), and SAE metrics from API v2 JSON."""
    ps = study.get("protocolSection", {}) or {}
    rs = study.get("resultsSection", {}) or {}
    idm = ps.get("identificationModule", {}) or {}
    sm = ps.get("statusModule", {}) or {}
    dm = ps.get("designModule", {}) or {}
    om = ps.get("outcomesModule", {}) or {}
    sp = (ps.get("sponsorCollaboratorsModule", {}) or {}).get("leadSponsor", {}) or {}
    cm = ps.get("conditionsModule", {}) or {}
    am = ps.get("armsInterventionsModule", {}) or {}

    design_info = dm.get("designInfo", {}) or {}
    allocation = str(design_info.get("allocation", "")).upper()
    masking = str((design_info.get("maskingInfo", {}) or {}).get("masking", "")).upper()
    primary_outcomes = om.get("primaryOutcomes", []) or []
    secondary_outcomes = om.get("secondaryOutcomes", []) or []

    # Extract arm dropout rates from resultsSection.participantFlowModule when posted
    arm_dropouts: List[Tuple[str, float, int, int]] = []
    pfm = rs.get("participantFlowModule", {}) or {}
    groups = {g.get("id", ""): g.get("title", "") for g in (pfm.get("groups", []) or [])}
    periods = pfm.get("periods", []) or []
    if periods:
        started: Dict[str, int] = {}
        completed: Dict[str, int] = {}
        for ms in periods[0].get("milestones", []) or []:
            title = str(ms.get("type", "")).strip().upper()
            for a in ms.get("achievements", []) or []:
                gid = a.get("groupId", "")
                try:
                    val = int(a.get("numSubjects", 0))
                except (TypeError, ValueError):
                    val = 0
                if title == "STARTED":
                    started[gid] = val
                elif title == "COMPLETED":
                    completed[gid] = val
        for gid, n_start in started.items():
            if n_start > 0 and gid in completed:
                n_comp = completed[gid]
                drop = max(0.0, min(1.0, (n_start - n_comp) / n_start))
                arm_dropouts.append((groups.get(gid, gid), round(drop, 4), n_start, n_comp))

    # Extract serious adverse event rates from resultsSection.adverseEventsModule when posted
    aem = rs.get("adverseEventsModule", {}) or {}
    sae_rates: List[Tuple[str, float, int, int]] = []
    for eg in aem.get("eventGroups", []) or []:
        title = str(eg.get("title", ""))
        try:
            sa_aff = int(eg.get("seriousNumAffected", 0))
            sa_risk = int(eg.get("seriousNumAtRisk", 0))
        except (TypeError, ValueError):
            sa_aff, sa_risk = 0, 0
        if sa_risk > 0:
            sae_rates.append((title, round(sa_aff / sa_risk, 4), sa_aff, sa_risk))

    # Identify treatment vs placebo/control arms heuristically for post-results extraction
    d_t_live, d_c_live = None, None
    if len(arm_dropouts) >= 2:
        ctrl = [x for x in arm_dropouts if any(k in x[0].lower() for k in ("placebo", "control", "everolimus", "nivolumab", "pembrolizumab + placebo"))]
        trt = [x for x in arm_dropouts if x not in ctrl]
        if ctrl and trt:
            d_t_live = max(x[1] for x in trt)
            d_c_live = min(x[1] for x in ctrl)
        else:
            d_t_live = max(x[1] for x in arm_dropouts)
            d_c_live = min(x[1] for x in arm_dropouts)

    sae_t_live, sae_c_live = None, None
    if len(sae_rates) >= 2:
        ctrl = [x for x in sae_rates if any(k in x[0].lower() for k in ("placebo", "control", "everolimus", "nivolumab", "pembrolizumab + placebo"))]
        trt = [x for x in sae_rates if x not in ctrl]
        if ctrl and trt:
            sae_t_live = max(x[1] for x in trt)
            sae_c_live = min(x[1] for x in ctrl)
        else:
            sae_t_live = max(x[1] for x in sae_rates)
            sae_c_live = min(x[1] for x in sae_rates)

    interventions = [
        {"type": iv.get("type", ""), "name": iv.get("name", "")}
        for iv in (am.get("interventions", []) or [])
    ]

    return {
        "nct_id": idm.get("nctId", ""),
        "brief_title": idm.get("briefTitle", ""),
        "sponsor": sp.get("name", ""),
        "overall_status": sm.get("overallStatus", ""),
        "phases": dm.get("phases", []) or [],
        "enrollment": (dm.get("enrollmentInfo", {}) or {}).get("count"),
        "allocation": allocation,
        "masking": masking,
        "primary_outcome_count": len(primary_outcomes),
        "secondary_outcome_count": len(secondary_outcomes),
        "conditions": cm.get("conditions", []) or [],
        "interventions": interventions,
        "start_date": (sm.get("startDateStruct", {}) or {}).get("date"),
        "primary_completion_date": (sm.get("primaryCompletionDateStruct", {}) or {}).get("date"),
        "last_update_date": (sm.get("lastUpdatePostDateStruct", {}) or {}).get("date"),
        "has_results": bool(study.get("hasResults", False)),
        "live_arm_dropouts": arm_dropouts,
        "live_d_t": d_t_live,
        "live_d_c": d_c_live,
        "live_sae_rates": sae_rates,
        "live_sae_t": sae_t_live,
        "live_sae_c": sae_c_live,
    }


def fetch_openfda_faers_summary(drug_name: str, api_key: Optional[str] = None) -> Dict[str, Any]:
    """Query openFDA drug/event endpoint for total, serious, fatal, and top MedDRA reactions."""
    q = f'patient.drug.medicinalproduct:"{drug_name.strip().upper()}"'
    key = api_key or os.environ.get("FDA_API_KEY")
    key_param = f"&api_key={urllib.parse.quote(key)}" if key else ""

    safe_chars = ':+:"'

    def _count(extra: str = "") -> int:
        search = f"{q}+AND+{extra}" if extra else q
        encoded = urllib.parse.quote(search, safe=safe_chars)
        url = f"https://api.fda.gov/drug/event.json?search={encoded}&limit=1{key_param}"
        data = _http_get_json(url, timeout=15, retries=1)
        if not data:
            return 0
        return int(((data.get("meta", {}) or {}).get("results", {}) or {}).get("total", 0))

    total = _count()
    serious = _count("serious:1") if total > 0 else 0
    fatal = _count("seriousnessdeath:1") if total > 0 else 0

    top_reactions: List[Dict[str, Any]] = []
    severe_organ_count = 0
    if total > 0:
        encoded_q = urllib.parse.quote(q, safe=safe_chars)
        url_rx = (
            f"https://api.fda.gov/drug/event.json?search={encoded_q}"
            f"&count=patient.reaction.reactionmeddrapt.exact&limit=10{key_param}"
        )
        rx_data = _http_get_json(url_rx, timeout=15, retries=1)
        for item in (rx_data or {}).get("results", [])[:10]:
            term = str(item.get("term", ""))
            cnt = int(item.get("count", 0))
            top_reactions.append({"term": term, "count": cnt})
            if any(kw in term.upper() for kw in SEVERE_MEDDRA_KEYWORDS):
                severe_organ_count += cnt

    return {
        "drug_query": drug_name.strip().upper(),
        "total_reports": total,
        "serious_reports": serious,
        "fatal_reports": fatal,
        "severe_organ_count": min(total, severe_organ_count),
        "top_reactions": top_reactions[:5],
    }


def fetch_pubchem_smiles(compound_name: str) -> Dict[str, Any]:
    """Resolve compound name via PubChem PUG REST to CID, Canonical SMILES, MW, XLogP, TPSA."""
    enc = urllib.parse.quote(compound_name.strip())
    url = (
        f"https://pubchem.ncbi.nlm.nih.gov/rest/pug/compound/name/{enc}"
        "/property/CanonicalSMILES,ConnectivitySMILES,MolecularWeight,XLogP,TPSA,HBondDonorCount,HBondAcceptorCount/JSON"
    )
    data = _http_get_json(url, timeout=15, retries=1)
    props = ((data or {}).get("PropertyTable", {}) or {}).get("Properties", [])
    if not props:
        return {"found": False, "query": compound_name}
    p = props[0]
    smiles = p.get("CanonicalSMILES") or p.get("ConnectivitySMILES") or p.get("SMILES")
    return {
        "found": True,
        "query": compound_name,
        "cid": p.get("CID"),
        "smiles": smiles,
        "mw": float(p["MolecularWeight"]) if p.get("MolecularWeight") is not None else None,
        "xlogp": float(p["XLogP"]) if p.get("XLogP") is not None else None,
        "tpsa": float(p["TPSA"]) if p.get("TPSA") is not None else None,
        "hbd": int(p["HBondDonorCount"]) if p.get("HBondDonorCount") is not None else None,
        "hba": int(p["HBondAcceptorCount"]) if p.get("HBondAcceptorCount") is not None else None,
    }


def compute_rdkit_profile(smiles: str) -> Dict[str, Any]:
    """Compute exact RDKit descriptors + PAINS/Brenk alerts when RDKit is installed."""
    try:
        from rdkit import Chem
        from rdkit.Chem import Crippen, Descriptors, FilterCatalog, Lipinski, QED, rdMolDescriptors

        mol = Chem.MolFromSmiles(smiles)
        if mol is None:
            return {"rdkit_available": True, "valid_smiles": False}

        mw = float(Descriptors.MolWt(mol))
        clogp = float(Crippen.MolLogP(mol))
        tpsa = float(rdMolDescriptors.CalcTPSA(mol))
        hbd = int(Lipinski.NumHDonors(mol))
        hba = int(Lipinski.NumHAcceptors(mol))
        qed_val = float(QED.qed(mol))
        lip_viol = int(mw > 500) + int(clogp > 5) + int(hbd > 5) + int(hba > 10)

        pains_params = FilterCatalog.FilterCatalogParams()
        pains_params.AddCatalog(FilterCatalog.FilterCatalogParams.FilterCatalogs.PAINS)
        pains_cat = FilterCatalog.FilterCatalog(pains_params)
        pains_matches = [m.GetDescription() for m in pains_cat.GetMatches(mol)]

        brenk_params = FilterCatalog.FilterCatalogParams()
        brenk_params.AddCatalog(FilterCatalog.FilterCatalogParams.FilterCatalogs.BRENK)
        brenk_cat = FilterCatalog.FilterCatalog(brenk_params)
        brenk_matches = [m.GetDescription() for m in brenk_cat.GetMatches(mol)]

        return {
            "rdkit_available": True,
            "valid_smiles": True,
            "mw": round(mw, 2),
            "clogp": round(clogp, 3),
            "tpsa": round(tpsa, 2),
            "hbd": hbd,
            "hba": hba,
            "qed": round(qed_val, 3),
            "lipinski_violations": lip_viol,
            "pfizer_3_75": bool(clogp > 3.0 and tpsa < 75.0),
            "pains_count": len(pains_matches),
            "pains_alerts": pains_matches,
            "brenk_count": len(brenk_matches),
            "brenk_alerts": brenk_matches,
        }
    except ImportError:
        return {"rdkit_available": False, "valid_smiles": bool(smiles)}


def query_alphagenome_avi_optional(variant: Optional[str]) -> Dict[str, Any]:
    """Optional AlphaGenome Atlas AVI connector (strictly research-only molecular impact).

    Returns neutral status when ALPHAGENOME_API_KEY or variant is absent; never
    emits medical advice or clinical diagnoses.
    """
    if not variant:
        return {"status": "skipped", "reason": "no_variant_supplied", "avi_phred": None}
    api_key = os.environ.get("ALPHAGENOME_API_KEY")
    if not api_key:
        return {
            "status": "key_absent_neutral",
            "reason": "ALPHAGENOME_API_KEY not configured; pillar remains strictly neutral.",
            "avi_phred": None,
            "atlas_url": "https://deepmind.google.com/science/alphagenome/atlas",
        }
    try:
        from alphagenome.atlas import atlas
        from alphagenome.data import genome

        client = atlas.create(api_key)
        var = genome.Variant.from_str(variant)
        res = client.query_variant(var, requested_scorers=["AVI_SCORE"])
        score = float(getattr(res, "avi_phred", 0.0))
        return {
            "status": "ok",
            "variant": variant,
            "avi_phred": round(score, 2),
            "framing": "Predicted molecular/functional impact only (research use only; non-diagnostic).",
            "atlas_url": f"https://deepmind.google.com/science/alphagenome/atlas/variant/{urllib.parse.quote(variant)}",
        }
    except Exception as exc:
        return {
            "status": "unavailable_neutral",
            "reason": f"AlphaGenome Atlas client unavailable ({type(exc).__name__}); pillar remains neutral.",
            "avi_phred": None,
            "atlas_url": "https://deepmind.google.com/science/alphagenome/atlas",
        }
