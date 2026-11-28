"""Command-line interface for TrialGuard (`trialguard`)."""

from __future__ import annotations

import argparse
import json
import sys
from typing import List, Optional

from trialguard.connectors import (
    compute_rdkit_profile,
    extract_ctgov_metrics,
    fetch_clinical_trial_v2,
    fetch_openfda_faers_summary,
    fetch_pubchem_smiles,
    query_alphagenome_avi_optional,
)
from trialguard.math_core import manski_bounds, rosenbaum_critical_gamma
from trialguard.scoring import (
    build_investor_audit_report,
    score_pillar1_endpoints,
    score_pillar2_attrition,
    score_pillar3_pharmacovigilance,
    score_pillar4_molecular_target,
)
from trialguard.tickers import NASDAQ_24_COHORT, lookup_trial


def cmd_audit(args: argparse.Namespace) -> int:
    spec = lookup_trial(args.query)
    nct_id = spec.nct_id if spec else args.query.strip().upper()

    ct_raw = fetch_clinical_trial_v2(nct_id) if nct_id.startswith("NCT") else None
    ct = extract_ctgov_metrics(ct_raw) if ct_raw else {}

    drug_q = spec.faers_query if spec else (
        (ct.get("interventions") or [{}])[0].get("name", "") if ct else args.query
    )
    faers = fetch_openfda_faers_summary(drug_q) if (args.live and drug_q) else {
        "total_reports": 0, "serious_reports": 0, "fatal_reports": 0, "severe_organ_count": 0
    }

    chem_q = spec.chem_query if spec else (drug_q if args.live else None)
    pubchem = fetch_pubchem_smiles(chem_q) if (args.live and chem_q) else {"found": False}
    rdkit_prof = compute_rdkit_profile(pubchem["smiles"]) if pubchem.get("smiles") else {"rdkit_available": False}
    avi = query_alphagenome_avi_optional(args.variant)

    p1 = score_pillar1_endpoints(
        primary_outcome_count=int(ct.get("primary_outcome_count", 1)),
        secondary_outcome_count=int(ct.get("secondary_outcome_count", 3)),
        endpoint_changes=spec.pre_phase_endpoint_changes if spec else 0,
        unrandomized_or_open_label=(
            spec.pre_phase_unrandomized_or_open_label
            if spec
            else (ct.get("allocation") == "NON_RANDOMIZED" or ct.get("masking") == "NONE")
        ),
        posthoc_subgroup_rescue=spec.pre_phase_posthoc_subgroup_rescue if spec else False,
        enrollment=ct.get("enrollment"),
    )

    d_t = ct.get("live_d_t") if (ct.get("live_d_t") is not None and not args.pre_readout) else (
        spec.pre_phase_dropout_t if spec else 0.12
    )
    d_c = ct.get("live_d_c") if (ct.get("live_d_c") is not None and not args.pre_readout) else (
        spec.pre_phase_dropout_c if spec else 0.10
    )
    p2 = score_pillar2_attrition(
        d_t=float(d_t),
        d_c=float(d_c),
        mu_t=spec.pre_phase_obs_t if spec else 0.60,
        mu_c=spec.pre_phase_obs_c if spec else 0.45,
        external_or_postrand_subgroup=bool(
            spec and (spec.pre_phase_unrandomized_or_open_label or spec.pre_phase_posthoc_subgroup_rescue)
        ),
    )

    p3 = score_pillar3_pharmacovigilance(
        sae_imbalance=spec.pre_phase_sae_imbalance if spec else 0.05,
        faers_total_reports=int(faers.get("total_reports", 0)),
        faers_serious_reports=int(faers.get("serious_reports", 0)),
        faers_fatal_reports=int(faers.get("fatal_reports", 0)),
        faers_severe_organ_count=int(faers.get("severe_organ_count", 0)),
        ct_sae_rate_t=None if args.pre_readout else ct.get("live_sae_t"),
        ct_sae_rate_c=None if args.pre_readout else ct.get("live_sae_c"),
    )

    p4 = score_pillar4_molecular_target(
        modality=spec.modality if spec else ("small_molecule" if pubchem.get("found") else "biologic"),
        genetic_target_support=spec.genetic_target_support if spec else False,
        smiles=pubchem.get("smiles"),
        mw=rdkit_prof.get("mw") or pubchem.get("mw"),
        clogp=rdkit_prof.get("clogp") or pubchem.get("xlogp"),
        tpsa=rdkit_prof.get("tpsa") or pubchem.get("tpsa"),
        qed=rdkit_prof.get("qed"),
        pains_count=int(rdkit_prof.get("pains_count", 0)),
        brenk_count=int(rdkit_prof.get("brenk_count", 0)),
        lipinski_violations=int(rdkit_prof.get("lipinski_violations", 0)),
        alphagenome_avi_phred=avi.get("avi_phred"),
    )

    meta = {
        "query": args.query,
        "ticker": spec.ticker if spec else None,
        "company": spec.company if spec else ct.get("sponsor"),
        "nct_id": nct_id,
        "drug_name": spec.drug_name if spec else drug_q,
        "indication": spec.indication if spec else (", ".join(ct.get("conditions", [])[:2])),
        "phases": ct.get("phases", []),
        "enrollment": ct.get("enrollment"),
        "mode": "pre_readout" if args.pre_readout else "live_registry",
        "alphagenome": avi,
    }
    report = build_investor_audit_report(meta, p1, p2, p3, p4, lam=args.lam)
    print(json.dumps(report, indent=2))
    return 0


def cmd_manski(args: argparse.Namespace) -> int:
    mb = manski_bounds(
        args.mu_t,
        args.mu_c,
        args.d_t,
        args.d_c,
        lo=args.lo,
        hi=args.hi,
        lower_is_better=args.lower_is_better,
    )
    out = mb.to_dict()
    if 0.0 < args.mu_t < 1.0 and 0.0 < args.mu_c < 1.0 and args.lo == 0.0 and args.hi == 1.0:
        out["rosenbaum_gamma_star"] = round(rosenbaum_critical_gamma(args.mu_t, args.mu_c), 4)
    print(json.dumps(out, indent=2))
    return 0


def cmd_list(_args: argparse.Namespace) -> int:
    print(json.dumps([{"ticker": t.ticker, "nct_id": t.nct_id, "drug": t.drug_name, "outcome": t.outcome_label} for t in NASDAQ_24_COHORT], indent=2))
    return 0


def main(argv: Optional[List[str]] = None) -> int:
    parser = argparse.ArgumentParser(
        prog="trialguard",
        description="TrialGuard — Formally Verified Minimax SIPS_infinity Clinical Trial Auditor",
    )
    sub = parser.add_subparsers(dest="command", required=True)

    p_audit = sub.add_parser("audit", help="Audit a Nasdaq ticker or ClinicalTrials.gov NCT ID")
    p_audit.add_argument("query", help="Nasdaq ticker (e.g. SAVA, VRTX) or NCT ID (e.g. NCT04994483)")
    p_audit.add_argument("--live", action="store_true", default=True, help="Query live openFDA/PubChem APIs")
    p_audit.add_argument("--offline", dest="live", action="store_false", help="Skip external openFDA/PubChem calls")
    p_audit.add_argument("--pre-readout", action="store_true", help="Restrict to strictly pre-readout inputs")
    p_audit.add_argument("--variant", default=None, help="Optional target variant chr:pos:ref>alt for AlphaGenome AVI")
    p_audit.add_argument("--lam", type=float, default=0.5, help="Hybrid interpolation weight lambda in [0,1]")
    p_audit.set_defaults(func=cmd_audit)

    p_manski = sub.add_parser("manski", help="Compute exact Manski attrition & Rosenbaum bounds")
    p_manski.add_argument("--mu-t", type=float, required=True)
    p_manski.add_argument("--mu-c", type=float, required=True)
    p_manski.add_argument("--d-t", type=float, required=True)
    p_manski.add_argument("--d-c", type=float, required=True)
    p_manski.add_argument("--lo", type=float, default=0.0)
    p_manski.add_argument("--hi", type=float, default=1.0)
    p_manski.add_argument("--lower-is-better", action="store_true")
    p_manski.set_defaults(func=cmd_manski)

    p_list = sub.add_parser("list-cohort", help="List curated 24-trial Nasdaq Phase II/III benchmark cohort")
    p_list.set_defaults(func=cmd_list)

    args = parser.parse_args(argv)
    return args.func(args)


if __name__ == "__main__":
    sys.exit(main())
