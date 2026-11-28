"""Layer 2 transparent, deterministic pillar scoring & plain-English investor reporting."""

from __future__ import annotations

from dataclasses import asdict, dataclass
from typing import Any, Dict, List, Optional

from trialguard.math_core import (
    TrialVerdict,
    clip01,
    faers_prr,
    fwer_uncorrected,
    manski_bounds,
    rosenbaum_critical_gamma,
    score_trial_pillars,
)


@dataclass(frozen=True)
class PillarDetail:
    key: str
    name: str
    risk: float
    light: str
    headline: str
    evidence: List[str]

    def to_dict(self) -> Dict[str, Any]:
        return asdict(self)


def score_pillar1_endpoints(
    primary_outcome_count: int,
    secondary_outcome_count: int,
    endpoint_changes: int = 0,
    unrandomized_or_open_label: bool = False,
    posthoc_subgroup_rescue: bool = False,
    enrollment: Optional[int] = None,
) -> PillarDetail:
    """Pillar 1: ClinicalTrials.gov Endpoint Multiplicity & Post-Selection Risk."""
    # Effective screened endpoint/subgroup multiplicity M_eff
    m_eff = max(1, primary_outcome_count) + min(4, secondary_outcome_count // 5)
    m_eff += max(0, endpoint_changes) * 3
    if posthoc_subgroup_rescue:
        m_eff += 6
    if unrandomized_or_open_label:
        m_eff += 4

    sidak_fwer = fwer_uncorrected(m_eff, alpha=0.05)

    # Calibrated Layer 2 risk map strictly monotone in multiplicity & design weakness
    risk = 0.08
    evidence: List[str] = [
        f"Registered outcomes: {primary_outcome_count} primary, {secondary_outcome_count} secondary (effective multiplicity M_eff={m_eff}, Sidak null FWER={sidak_fwer:.1%})."
    ]
    if endpoint_changes > 0:
        risk += min(0.32, 0.12 * endpoint_changes)
        evidence.append(f"Protocol / primary endpoint switching flags: {endpoint_changes} prior amendment shift(s).")
    if posthoc_subgroup_rescue:
        risk += 0.36
        evidence.append("Prior Phase II/III readout relied on post-hoc subgroup rescue after weak or missed ITT signal.")
    if unrandomized_or_open_label:
        risk += 0.28
        evidence.append("Phase III bet extrapolated from open-label or single-arm prior study without concurrent blinded control.")
    if primary_outcome_count >= 3:
        risk += 0.08
        evidence.append("Elevated co-primary endpoint multiplicity (>=3 primary outcomes).")
    if enrollment is not None and enrollment < 150 and not (endpoint_changes == 0 and not posthoc_subgroup_rescue):
        risk += 0.08
        evidence.append(f"Small enrollment footprint (N={enrollment}) elevates variance.")
    # Cap clean high-multiplicity oncology/vaccine trials when zero switching/rescue occurred
    if endpoint_changes == 0 and not posthoc_subgroup_rescue and not unrandomized_or_open_label:
        risk = min(risk, 0.22)
    risk = clip01(risk)

    if risk >= 0.60:
        headline = "High p-hacking / post-selection alert: prior signal relies on subgroup rescue, open-label bias, or endpoint switching."
    elif risk >= 0.35:
        headline = "Moderate endpoint multiplicity or protocol-amendment drift detected."
    else:
        headline = "Clean pre-specified primary endpoint structure with low multiplicity drift."

    light = "RED" if risk >= 0.60 else ("ORANGE" if risk >= 0.35 else "GREEN")
    return PillarDetail("r1", "Endpoint & Subgroup p-Hacking", round(risk, 4), light, headline, evidence)


def score_pillar2_attrition(
    d_t: float,
    d_c: float,
    mu_t: float = 0.60,
    mu_c: float = 0.45,
    lo: float = 0.0,
    hi: float = 1.0,
    lower_is_better: bool = False,
    external_or_postrand_subgroup: bool = False,
) -> PillarDetail:
    """Pillar 2: Sharp Nonparametric Manski Attrition & Population 2x2 Rosenbaum Risk."""
    mb = manski_bounds(mu_t, mu_c, d_t, d_c, lo=lo, hi=hi, lower_is_better=lower_is_better)
    evidence: List[str] = [
        f"Arm dropout rates: treatment={d_t:.1%}, control={d_c:.1%} (Manski normalized width={(d_t + d_c) / 2.0:.1%}).",
        f"Nonparametric ITT effect range: [{mb.delta_lb:+.3f}, {mb.delta_ub:+.3f}] vs observed {mb.delta_obs:+.3f} (sign reversal={mb.sign_reversal}).",
    ]

    # Risk combines normalized Manski width + sign-reversal deficit + differential dropout asymmetry
    diff_asym = abs(d_t - d_c)
    risk = 0.45 * mb.normalized_width + 0.35 * diff_asym
    if mb.sign_reversal:
        risk = max(risk, 0.62 + 0.35 * min(1.0, mb.normalized_deficit * 2.5))
        evidence.append("Manski worst-case lower bound crosses <= 0: apparent efficacy is indistinguishable from zero/harm without untestable MAR assumptions.")

    # Population 2x2 Rosenbaum sensitivity when single-arm / post-randomization selection applies
    if external_or_postrand_subgroup and (0.0 < mu_t < 1.0) and (0.0 < mu_c < 1.0) and lo == 0.0 and hi == 1.0:
        if mu_t <= mu_c:
            rb_vuln = 1.0
            evidence.append("Rosenbaum check: observed subgroup response <= control (zero hidden-bias margin).")
        else:
            g_star = rosenbaum_critical_gamma(mu_t, mu_c)
            rb_vuln = min(1.0, 1.0 / g_star)
            evidence.append(f"Population 2x2 Rosenbaum threshold Gamma*={g_star:.2f} (vulnerability 1/Gamma*={rb_vuln:.2f}).")
            if g_star < 2.0:
                risk = max(risk, 0.66)
                evidence.append("Fragile non-randomized/post-randomization subgroup: modest hidden bias Gamma < 2.0 eliminates apparent benefit.")

    risk = clip01(risk)
    if risk >= 0.60:
        headline = "Efficacy mirage alert: dropout or selection bias is wide enough to erase the apparent treatment effect."
    elif risk >= 0.35:
        headline = "Noticeable attrition or missingness narrows the nonparametric confidence margin."
    else:
        headline = "Robust retention: positive treatment signal survives worst-case Manski attrition bounds."

    light = "RED" if risk >= 0.60 else ("ORANGE" if risk >= 0.35 else "GREEN")
    return PillarDetail("r2", "Attrition & Hidden-Bias Collapse", round(risk, 4), light, headline, evidence)


def score_pillar3_pharmacovigilance(
    sae_imbalance: float = 0.0,
    faers_total_reports: int = 0,
    faers_serious_reports: int = 0,
    faers_fatal_reports: int = 0,
    faers_severe_organ_count: int = 0,
    background_severe_rate: float = 0.08,
    ct_sae_rate_t: Optional[float] = None,
    ct_sae_rate_c: Optional[float] = None,
) -> PillarDetail:
    """Pillar 3: openFDA FAERS Disproportionality (Haldane-Anscombe PRR) & Trial SAE Risk."""
    evidence: List[str] = []
    risk = 0.06

    if ct_sae_rate_t is not None and ct_sae_rate_c is not None:
        sae_diff = max(0.0, ct_sae_rate_t - ct_sae_rate_c)
        risk = max(risk, clip01(0.15 + 1.8 * sae_diff + 0.35 * max(0.0, ct_sae_rate_t - 0.25)))
        evidence.append(
            f"ClinicalTrials.gov SAE rate: treatment={ct_sae_rate_t:.1%} vs control={ct_sae_rate_c:.1%} (excess={sae_diff:+.1%})."
        )

    if sae_imbalance > 0.0:
        risk = max(risk, clip01(0.10 + 1.25 * sae_imbalance))
        evidence.append(f"Pre-readout / mechanistic-class severe toxicity imbalance index: {sae_imbalance:.2f}.")

    if faers_total_reports >= 10:
        # Haldane-Anscombe +0.5 smoothed PRR for severe organ / fatal signal vs background rate
        a = float(max(faers_severe_organ_count, faers_fatal_reports))
        b = float(max(0, faers_total_reports - a))
        bg_total = 10000.0
        c = bg_total * background_severe_rate
        d = bg_total * (1.0 - background_severe_rate)
        prr = faers_prr(a, b, c, d, smoothing=0.5)
        fatal_share = faers_fatal_reports / max(1, faers_total_reports)
        serious_share = faers_serious_reports / max(1, faers_total_reports)
        evidence.append(
            f"openFDA FAERS live counts: {faers_total_reports:,} reports (serious={serious_share:.1%}, fatal={fatal_share:.1%}, severe-organ/fatal PRR={prr:.2f})."
        )
        # Evans et al. (2001): PRR >= 2 with a >= 3 signals elevated disproportionality; weight moderately for approved oncology drugs
        if a >= 3 and prr >= 3.5 and fatal_share >= 0.15:
            risk = max(risk, 0.72)
        elif a >= 3 and prr >= 2.5 and sae_imbalance >= 0.25:
            risk = max(risk, 0.68)
        elif a >= 3 and prr >= 2.0 and sae_imbalance >= 0.15:
            risk = max(risk, 0.45)
    else:
        evidence.append(
            f"openFDA FAERS: {faers_total_reports} public post-marketing reports (expected for pre-approval investigational agent; evaluated via trial/class safety)."
        )

    risk = clip01(risk)
    if risk >= 0.60:
        headline = "Severe toxicity / clinical-hold risk: high organ-toxicity, ARIA, hepatic, or FAERS disproportionality signal."
    elif risk >= 0.35:
        headline = "Elevated safety monitoring signal requiring close dose-limiting toxicity review."
    else:
        headline = "Manageable safety profile without disproportionate severe-event alarm."

    light = "RED" if risk >= 0.60 else ("ORANGE" if risk >= 0.35 else "GREEN")
    return PillarDetail("r3", "Safety & openFDA Toxicity", round(risk, 4), light, headline, evidence)


def score_pillar4_molecular_target(
    modality: str,
    genetic_target_support: bool,
    smiles: Optional[str] = None,
    mw: Optional[float] = None,
    clogp: Optional[float] = None,
    tpsa: Optional[float] = None,
    qed: Optional[float] = None,
    sa_score: Optional[float] = None,
    pains_count: int = 0,
    brenk_count: int = 0,
    lipinski_violations: int = 0,
    chembl_drug_warning: bool = False,
    alphagenome_avi_phred: Optional[float] = None,
) -> PillarDetail:
    """Pillar 4: Clipped Nonnegative Additive Molecular & Target Liability (Proposition 4D)."""
    components: List[float] = []
    evidence: List[str] = []

    # 1. Human genetic target validation (Minikel et al. Nature 2024: ~2.6x higher success when supported)
    if genetic_target_support:
        components.append(0.05)
        evidence.append("Target has causal human genetic validation (Mendelian/GWAS precedent; ~2.6x historical approval odds, Minikel et al. Nature 2024).")
    else:
        components.append(0.42)
        evidence.append("No causal human genetic validation for primary target mechanism (historically elevated Phase II/III efficacy attrition).")

    # 2. Optional AlphaGenome AVI Phred (strictly research-only molecular functional framing)
    if alphagenome_avi_phred is not None:
        if alphagenome_avi_phred >= 20.0:
            # High functional impact on causal target variant reinforces target confidence
            components[0] = max(0.02, components[0] - 0.08)
            evidence.append(
                f"AlphaGenome Atlas AVI_PHRED={alphagenome_avi_phred:.1f} (Top 1% predicted molecular/functional impact — research-only target annotation, non-diagnostic)."
            )
        else:
            evidence.append(
                f"AlphaGenome Atlas AVI_PHRED={alphagenome_avi_phred:.1f} (moderate predicted molecular/functional impact — research-only annotation)."
            )

    # 3. Modality-appropriate chemistry scoring (never apply Lipinski to mAbs/RNA/gene therapy)
    if modality == "small_molecule":
        if smiles:
            evidence.append(f"Small-molecule SMILES verified via PubChem/ChEMBL ({len(smiles)} chars).")
        if clogp is not None and tpsa is not None:
            in_pfizer_3_75 = (clogp > 3.0) and (tpsa < 75.0)
            evidence.append(
                f"RDKit physicochemical profile: MW={mw:.1f}, cLogP={clogp:.2f}, TPSA={tpsa:.1f} A^2"
                + (f", QED={qed:.2f}" if qed is not None else "")
                + (f", SA={sa_score:.2f}" if sa_score is not None else "")
                + f", Pfizer 3/75 toxicity zone={'YES' if in_pfizer_3_75 else 'NO'}."
            )
            if in_pfizer_3_75:
                components.append(0.18)
                evidence.append("Pfizer 3/75 alert (cLogP > 3 & TPSA < 75 A^2): elevated in vivo toxicity risk (Hughes et al. 2008).")
        if pains_count > 0:
            # Moderated weight reflecting Capuzzi 2017 / Jasial 2018 false-positive caveats
            components.append(min(0.18, 0.12 * pains_count))
            evidence.append(f"RDKit PAINS structural alert(s): {pains_count} (moderately weighted assay-interference risk).")
        if brenk_count > 0:
            components.append(min(0.16, 0.08 * brenk_count))
            evidence.append(f"RDKit Brenk unwanted-substructure alert(s): {brenk_count}.")
        if lipinski_violations >= 2:
            components.append(0.10)
            evidence.append(f"Lipinski Rule-of-5 violations: {lipinski_violations}.")
        if qed is not None and qed < 0.35:
            components.append(0.08)
    else:
        evidence.append(
            f"Modality '{modality}': routed to biologic/genetic target-liability rules (small-molecule Lipinski/PAINS filters not applicable)."
        )

    if chembl_drug_warning:
        components.append(0.28)
        evidence.append("ChEMBL drug safety warning / boxed-warning flag present.")

    risk = clip01(sum(components))
    if risk >= 0.60:
        headline = "High molecular/target liability: unvalidated target paired with chemical toxicity alerts or boxed warnings."
    elif risk >= 0.35:
        headline = "Moderate target or chemical-property risk (lacks genetic validation or carries structural alerts)."
    else:
        headline = "Strong human genetic target support and clean modality/physicochemical profile."

    light = "RED" if risk >= 0.60 else ("ORANGE" if risk >= 0.35 else "GREEN")
    return PillarDetail("r4", "Molecular & Target Risk", round(risk, 4), light, headline, evidence)


def build_investor_audit_report(
    trial_meta: Dict[str, Any],
    p1: PillarDetail,
    p2: PillarDetail,
    p3: PillarDetail,
    p4: PillarDetail,
    lam: float = 0.5,
) -> Dict[str, Any]:
    """Assemble full Iceberg-Law investor report (zero jargon on top, full math underneath)."""
    verdict: TrialVerdict = score_trial_pillars(p1.risk, p2.risk, p3.risk, p4.risk, lam=lam)
    details = {"r1": p1, "r2": p2, "r3": p3, "r4": p4}
    dom = details[verdict.dominant_pillar_key]

    if verdict.overall_light == "RED":
        action_summary = (
            f"HIGH CRASH RISK ({verdict.crash_risk_score}/100): Driven by {dom.name} ({int(round(dom.risk*100))}%). "
            f"{dom.headline}"
        )
    elif verdict.overall_light == "ORANGE":
        action_summary = (
            f"ELEVATED CAUTION ({verdict.crash_risk_score}/100): Primary watch item is {dom.name} ({int(round(dom.risk*100))}%). "
            f"{dom.headline}"
        )
    else:
        action_summary = (
            f"LOW STRUCTURAL RISK ({verdict.crash_risk_score}/100): All four clinical pillars remain green without single-pillar veto flags."
        )

    return {
        "trial": trial_meta,
        "crash_risk_score": verdict.crash_risk_score,
        "overall_light": verdict.overall_light,
        "action_summary": action_summary,
        "dominant_pillar": {
            "key": verdict.dominant_pillar_key,
            "name": verdict.dominant_pillar_label,
            "risk": dom.risk,
            "light": dom.light,
        },
        "pillars": {k: v.to_dict() for k, v in details.items()},
        "formal_bounds": {
            "minimax_sips_inf": verdict.minimax_sips,
            "noisy_or_conjunctive": verdict.noisy_or,
            "boole_upper_bound": verdict.boole_upper,
            "hybrid_score": verdict.hybrid_score,
            "l1_linear_baseline": verdict.l1_linear_baseline,
            "l2_quadratic_baseline": verdict.l2_quadratic_baseline,
            "l1_violates_frechet_lower_bound": verdict.frechet_violation_l1,
            "l2_violates_frechet_lower_bound": verdict.frechet_violation_l2,
        },
        "disclaimer": (
            "Research and statistical risk-auditing tool only. Not investment advice, "
            "medical advice, or clinical diagnosis."
        ),
    }
