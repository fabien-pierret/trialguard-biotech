"""TrialGuard: Formally Verified Minimax SIPS_infinity Clinical Trial Crash Auditor."""

from trialguard.math_core import (
    ClinicalRisk4,
    ManskiResult,
    TrialVerdict,
    clip01,
    cumulative_alpha_spend,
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

__version__ = "0.1.0"
__all__ = [
    "__version__",
    "ClinicalRisk4",
    "ManskiResult",
    "TrialVerdict",
    "clip01",
    "minimax4",
    "noisy_or4",
    "hybrid_score4",
    "lp_score4",
    "manski_bounds",
    "rosenbaum_adjusted",
    "rosenbaum_critical_gamma",
    "fwer_uncorrected",
    "fwer_bernoulli_lower_bound",
    "geometric_alpha_spend",
    "cumulative_alpha_spend",
    "faers_prr",
    "score_trial_pillars",
]
