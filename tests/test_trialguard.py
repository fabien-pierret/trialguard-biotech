"""Comprehensive unit, Lean-4-parity, edge-case, and CLI test suite for `trialguard`."""

from __future__ import annotations

import json
from fractions import Fraction
import pytest

from trialguard.cli import main as cli_main
from trialguard.connectors import extract_ctgov_metrics, query_alphagenome_avi_optional
from trialguard.math_core import (
    ClinicalRisk4,
    boole_upper4,
    clip01,
    cumulative_alpha_spend,
    exact_fraction_parity_check,
    faers_prr,
    fwer_bernoulli_lower_bound,
    fwer_uncorrected,
    geometric_alpha_spend,
    hybrid_score4,
    lp_score4,
    manski_bounds,
    minimax4,
    noisy_or4,
    rosenbaum_adjusted,
    rosenbaum_critical_gamma,
    score_trial_pillars,
)
from trialguard.scoring import (
    build_investor_audit_report,
    score_pillar1_endpoints,
    score_pillar2_attrition,
    score_pillar3_pharmacovigilance,
    score_pillar4_molecular_target,
)
from trialguard.tickers import NASDAQ_24_COHORT, lookup_trial


def test_lean_witness_1_and_3_minimax_vs_lp_dilution() -> None:
    """Exact bit-for-bit parity with Lean `witness_single_pillar_attrition_crash`."""
    res = exact_fraction_parity_check(
        Fraction(1, 10), Fraction(9, 10), Fraction(1, 20), Fraction(1, 20), Fraction(1, 2)
    )
    assert res["l1_uniform"] == Fraction(11, 40) < Fraction(1, 2)
    assert res["minimax4"] == Fraction(9, 10)
    assert res["minimax4"] <= res["hybrid4"] <= res["noisy_or4"] <= res["boole_upper4"]

    v = score_trial_pillars(0.10, 0.90, 0.05, 0.05, lam=0.5)
    assert v.overall_light == "RED"
    assert v.minimax_sips == pytest.approx(0.90)
    assert v.l1_linear_baseline == pytest.approx(0.275)
    assert v.frechet_violation_l1 is True
    assert v.frechet_violation_l2 is True


def test_lean_theorem_1_noisy_or_fatality_and_clean_calibration() -> None:
    """Verify Noisy-OR & Hybrid fatality preservation (r_j=1 -> 1) and clean zero calibration."""
    clean = ClinicalRisk4(0.0, 0.0, 0.0, 0.0)
    assert minimax4(clean) == 0.0
    assert noisy_or4(clean) == 0.0
    assert hybrid_score4(clean, 0.5) == 0.0

    for idx in range(4):
        vals = [0.0, 0.0, 0.0, 0.0]
        vals[idx] = 1.0
        r = ClinicalRisk4(*vals)
        assert minimax4(r) == 1.0
        assert noisy_or4(r) == 1.0
        assert hybrid_score4(r, 0.5) == 1.0
        assert lp_score4(r, p=1) == pytest.approx(0.25)
        assert lp_score4(r, p=2) == pytest.approx(0.50)
        assert lp_score4(r, p=3) == pytest.approx(0.25 ** (1 / 3))


def test_lean_theorem_2_manski_mirage_and_lower_is_better() -> None:
    """Exact parity with Lean `witness_manski_efficacy_mirage` & `[a,b]` lower-is-better reversal."""
    mb = manski_bounds(mu_t=0.60, mu_c=0.40, d_t=0.30, d_c=0.10, lo=0.0, hi=1.0)
    assert mb.delta_obs == pytest.approx(0.20)
    assert mb.delta_lb == pytest.approx(-0.04)
    assert mb.width == pytest.approx(0.40)
    assert mb.normalized_width == pytest.approx(0.20)
    assert mb.sign_reversal is True

    # Lower-is-better scale (e.g. ADAS-Cog in [0, 70]): lower treatment score = clinical benefit
    adas = manski_bounds(mu_t=20.0, mu_c=25.0, d_t=0.05, d_c=0.05, lo=0.0, hi=70.0, lower_is_better=True)
    assert adas.delta_obs == pytest.approx(5.0)
    assert adas.width == pytest.approx(7.0)
    assert adas.delta_lb < adas.delta_obs < adas.delta_ub

    # Zero attrition collapse
    zero = manski_bounds(mu_t=0.70, mu_c=0.30, d_t=0.0, d_c=0.0)
    assert zero.delta_lb == pytest.approx(zero.delta_obs)
    assert zero.delta_ub == pytest.approx(zero.delta_obs)
    assert zero.width == pytest.approx(0.0)


def test_lean_theorem_2_rosenbaum_sensitivity_threshold() -> None:
    """Exact parity with Lean `witness_rosenbaum_subgroup_fragility`."""
    g_star = rosenbaum_critical_gamma(0.60, 0.50)
    assert g_star == pytest.approx(1.5)
    assert rosenbaum_adjusted(0.60, 1.0) == pytest.approx(0.60)
    assert rosenbaum_adjusted(0.60, g_star) == pytest.approx(0.50)
    assert rosenbaum_adjusted(0.60, 2.0) < 0.50
    assert rosenbaum_adjusted(0.60, 1.2) > 0.50


def test_lean_theorem_3_fwer_and_geometric_alpha_spending() -> None:
    """Exact parity with Lean Theorem 3C, 3D, 3E, 3F."""
    for m in (0, 1, 5, 14, 30):
        assert fwer_bernoulli_lower_bound(m, 0.05) <= fwer_uncorrected(m, 0.05) + 1e-12
    assert fwer_uncorrected(14, 0.05) > 0.50

    alpha0, gamma = 0.05, 0.5
    s = sum(geometric_alpha_spend(alpha0, gamma, t) for t in range(25))
    assert s == pytest.approx(cumulative_alpha_spend(alpha0, gamma, 25))
    assert 0.0 <= s < alpha0


def test_lean_theorem_4_faers_prr_and_zero_cell_smoothing() -> None:
    """Exact parity with Lean `witness_faers_prr_breach` + Haldane-Anscombe smoothing."""
    assert faers_prr(60, 40, 100, 900, smoothing=0.0) == pytest.approx(6.0)
    # Zero cells handled smoothly without division by zero
    prr_zero = faers_prr(0, 0, 10, 990, smoothing=0.5)
    assert prr_zero > 0.0
    # Strict monotonicity in a and antitonicity in b
    assert faers_prr(10, 40, 100, 900) < faers_prr(30, 40, 100, 900)
    assert faers_prr(30, 80, 100, 900) < faers_prr(30, 40, 100, 900)


def test_invalid_inputs_fail_closed() -> None:
    with pytest.raises(ValueError):
        clip01(float("nan"))
    with pytest.raises(ValueError):
        ClinicalRisk4(1.2, 0.1, 0.1, 0.1)
    with pytest.raises(ValueError):
        manski_bounds(0.5, 0.4, 1.5, 0.1)
    with pytest.raises(ValueError):
        rosenbaum_adjusted(0.5, 0.5)
    with pytest.raises(ValueError):
        faers_prr(-1, 10, 10, 100)


def test_layer2_scoring_biologic_vs_small_molecule_and_alphagenome_neutral() -> None:
    """Verify biologics skip Lipinski penalties & absent AlphaGenome key remains neutral."""
    p4_bio = score_pillar4_molecular_target(modality="biologic", genetic_target_support=True)
    assert p4_bio.light == "GREEN"
    assert p4_bio.risk < 0.20

    p4_toxic_sm = score_pillar4_molecular_target(
        modality="small_molecule",
        genetic_target_support=False,
        smiles="CCCC",
        mw=420.0,
        clogp=4.5,
        tpsa=42.0,
        pains_count=1,
        brenk_count=1,
        chembl_drug_warning=True,
    )
    assert p4_toxic_sm.light == "RED"
    assert p4_toxic_sm.risk >= 0.70

    # AlphaGenome high AVI_PHRED reinforces genetic target confidence (lowers risk)
    p4_base = score_pillar4_molecular_target(modality="small_molecule", genetic_target_support=False)
    p4_avi = score_pillar4_molecular_target(
        modality="small_molecule", genetic_target_support=False, alphagenome_avi_phred=28.5
    )
    assert p4_avi.risk < p4_base.risk

    # Absent API key stays strictly neutral
    avi_res = query_alphagenome_avi_optional("chr11:5225488:A>T")
    assert avi_res["avi_phred"] is None
    assert "atlas_url" in avi_res


def test_ctgov_extractor_and_cohort_registry() -> None:
    assert len(NASDAQ_24_COHORT) == 24
    assert sum(1 for t in NASDAQ_24_COHORT if t.outcome_label == "CRASH") == 12
    assert sum(1 for t in NASDAQ_24_COHORT if t.outcome_label == "SUCCESS") == 12
    assert lookup_trial("$SAVA").nct_id == "NCT04994483"
    assert lookup_trial("nct03525444").ticker == "VRTX"

    mock_study = {
        "hasResults": True,
        "protocolSection": {
            "identificationModule": {"nctId": "NCT99999999", "briefTitle": "Mock Phase 3"},
            "statusModule": {"overallStatus": "COMPLETED"},
            "designModule": {"phases": ["PHASE3"], "enrollmentInfo": {"count": 400}},
            "outcomesModule": {"primaryOutcomes": [{"measure": "P1"}], "secondaryOutcomes": [{"measure": "S1"}]},
        },
        "resultsSection": {
            "participantFlowModule": {
                "groups": [{"id": "G1", "title": "Drug 100mg"}, {"id": "G2", "title": "Placebo"}],
                "periods": [{
                    "milestones": [
                        {"type": "STARTED", "achievements": [{"groupId": "G1", "numSubjects": "200"}, {"groupId": "G2", "numSubjects": "200"}]},
                        {"type": "COMPLETED", "achievements": [{"groupId": "G1", "numSubjects": "140"}, {"groupId": "G2", "numSubjects": "180"}]},
                    ]
                }],
            },
            "adverseEventsModule": {
                "eventGroups": [
                    {"title": "Drug 100mg", "seriousNumAffected": 40, "seriousNumAtRisk": 200},
                    {"title": "Placebo", "seriousNumAffected": 10, "seriousNumAtRisk": 200},
                ]
            },
        },
    }
    m = extract_ctgov_metrics(mock_study)
    assert m["live_d_t"] == pytest.approx(0.30)
    assert m["live_d_c"] == pytest.approx(0.10)
    assert m["live_sae_t"] == pytest.approx(0.20)
    assert m["live_sae_c"] == pytest.approx(0.05)


def test_investor_report_and_cli_smoke(capsys: pytest.CaptureFixture[str]) -> None:
    p1 = score_pillar1_endpoints(2, 5, endpoint_changes=2, posthoc_subgroup_rescue=True)
    p2 = score_pillar2_attrition(0.30, 0.12, 0.56, 0.44, external_or_postrand_subgroup=True)
    p3 = score_pillar3_pharmacovigilance(sae_imbalance=0.10)
    p4 = score_pillar4_molecular_target("small_molecule", genetic_target_support=False)
    rep = build_investor_audit_report({"ticker": "SAVA", "nct_id": "NCT04994483"}, p1, p2, p3, p4)
    assert rep["overall_light"] == "RED"
    assert rep["crash_risk_score"] >= 70
    assert rep["formal_bounds"]["l1_violates_frechet_lower_bound"] is True

    rc = cli_main(["manski", "--mu-t", "0.60", "--mu-c", "0.40", "--d-t", "0.30", "--d-c", "0.10"])
    assert rc == 0
    payload = json.loads(capsys.readouterr().out)
    assert payload["sign_reversal"] is True
    assert payload["delta_lb"] == pytest.approx(-0.04)

    rc2 = cli_main(["list-cohort"])
    assert rc2 == 0
    cohort_list = json.loads(capsys.readouterr().out)
    assert len(cohort_list) == 24
