"""Exact-parity mathematical core matching lean/TrialGuardCore.lean (Lean 4.36.0, 58 theorems, 0 sorry)."""

from __future__ import annotations

import math
from dataclasses import asdict, dataclass
from fractions import Fraction
from typing import Dict, Sequence, Tuple


def _validate_finite(x: float, name: str) -> float:
    if not isinstance(x, (int, float)) or math.isnan(x) or math.isinf(x):
        raise ValueError(f"{name} must be a finite real number, got {x!r}")
    return float(x)


def clip01(x: float) -> float:
    """Clip value to [0.0, 1.0] (matches Lean `TrialGuard.clip01`)."""
    v = _validate_finite(x, "x")
    return min(1.0, max(0.0, v))


@dataclass(frozen=True)
class ClinicalRisk4:
    """Four clinical trial failure-risk pillars normalized to [0, 1]."""

    r1: float  # Pillar 1: Endpoint switching & post-selection multiplicity
    r2: float  # Pillar 2: Manski attrition & Rosenbaum hidden-bias collapse
    r3: float  # Pillar 3: Pharmacovigilance (openFDA FAERS + SAE toxicity)
    r4: float  # Pillar 4: Molecular & target liability (RDKit/ChEMBL + optional AlphaGenome AVI)

    def __post_init__(self) -> None:
        for k in ("r1", "r2", "r3", "r4"):
            v = _validate_finite(getattr(self, k), k)
            if v < 0.0 or v > 1.0:
                raise ValueError(f"{k} must lie in [0, 1], got {v}")

    def as_tuple(self) -> Tuple[float, float, float, float]:
        return (self.r1, self.r2, self.r3, self.r4)


def minimax4(r: ClinicalRisk4) -> float:
    """Chebyshev minimax SIPS_infinity risk max(r1, r2, r3, r4) (Lean `TrialGuard.minimax4`)."""
    return max(r.r1, r.r2, r.r3, r.r4)


def noisy_or4(r: ClinicalRisk4) -> float:
    """Conjunctive Noisy-OR clinical crash probability 1 - prod(1 - r_k) (Lean `TrialGuard.noisyOr4`)."""
    return 1.0 - (1.0 - r.r1) * (1.0 - r.r2) * (1.0 - r.r3) * (1.0 - r.r4)


def boole_upper4(r: ClinicalRisk4) -> float:
    """Boole probability upper bound min(1, sum r_k) (Lean `TrialGuard.booleUpper4`)."""
    return min(1.0, r.r1 + r.r2 + r.r3 + r.r4)


def hybrid_score4(r: ClinicalRisk4, lam: float = 0.5) -> float:
    """Hybrid investor risk score lam*S_inf(r) + (1-lam)*R_OR(r) in [S_inf, R_OR]."""
    lam_v = _validate_finite(lam, "lam")
    if lam_v < 0.0 or lam_v > 1.0:
        raise ValueError(f"lam must lie in [0, 1], got {lam_v}")
    return lam_v * minimax4(r) + (1.0 - lam_v) * noisy_or4(r)


def lp_score4(
    r: ClinicalRisk4,
    p: int = 1,
    weights: Sequence[float] = (0.25, 0.25, 0.25, 0.25),
) -> float:
    """Weighted L_p power-mean baseline (sum w_k r_k^p)^(1/p)."""
    if p < 1:
        raise ValueError(f"p must be >= 1, got {p}")
    if len(weights) != 4:
        raise ValueError("weights must have length 4")
    vals = r.as_tuple()
    total = sum(float(w) * (v**p) for w, v in zip(weights, vals))
    return total ** (1.0 / p)


@dataclass(frozen=True)
class ManskiResult:
    """Sharp nonparametric Manski attrition bounds (Lean Theorem 2A-2D)."""

    delta_obs: float
    delta_lb: float
    delta_ub: float
    width: float
    normalized_width: float
    normalized_deficit: float
    sign_reversal: bool
    scale_range: float

    def to_dict(self) -> Dict[str, object]:
        return asdict(self)


def manski_bounds(
    mu_t: float,
    mu_c: float,
    d_t: float,
    d_c: float,
    lo: float = 0.0,
    hi: float = 1.0,
    lower_is_better: bool = False,
) -> ManskiResult:
    """Compute sharp nonparametric Manski ITT bounds on bounded outcome Y in [lo, hi].

    Matches `TrialGuard.manskiLB`, `manskiUB`, and `manskiLB_ab_shift_eq`.
    For lower-is-better clinical scales (e.g. ADAS-Cog, HAM-D), reverses Y -> hi - Y
    so positive delta always means clinical benefit.
    """
    mu_t = _validate_finite(mu_t, "mu_t")
    mu_c = _validate_finite(mu_c, "mu_c")
    d_t = _validate_finite(d_t, "d_t")
    d_c = _validate_finite(d_c, "d_c")
    lo = _validate_finite(lo, "lo")
    hi = _validate_finite(hi, "hi")
    if hi <= lo:
        raise ValueError(f"hi ({hi}) must be strictly greater than lo ({lo})")
    if not (0.0 <= d_t <= 1.0 and 0.0 <= d_c <= 1.0):
        raise ValueError(f"Attrition fractions d_t={d_t}, d_c={d_c} must lie in [0, 1]")

    m_range = hi - lo
    if lower_is_better:
        mt = hi - mu_t
        mc = hi - mu_c
    else:
        mt = mu_t - lo
        mc = mu_c - lo

    mt = min(m_range, max(0.0, mt))
    mc = min(m_range, max(0.0, mc))

    delta_obs = mt - mc
    delta_lb = (1.0 - d_t) * mt - (1.0 - d_c) * mc - d_c * m_range
    delta_ub = (1.0 - d_t) * mt + d_t * m_range - (1.0 - d_c) * mc
    width = (d_t + d_c) * m_range
    norm_width = (d_t + d_c) / 2.0
    norm_deficit = min(1.0, max(0.0, -delta_lb / m_range))
    return ManskiResult(
        delta_obs=delta_obs,
        delta_lb=delta_lb,
        delta_ub=delta_ub,
        width=width,
        normalized_width=norm_width,
        normalized_deficit=norm_deficit,
        sign_reversal=(delta_lb <= 0.0),
        scale_range=m_range,
    )


def rosenbaum_adjusted(p: float, gamma: float) -> float:
    """Population 2x2 Rosenbaum hidden-bias odds transform p / (p + gamma*(1 - p))."""
    p = _validate_finite(p, "p")
    gamma = _validate_finite(gamma, "gamma")
    if not (0.0 < p < 1.0):
        raise ValueError(f"p must lie in (0, 1), got {p}")
    if gamma < 1.0:
        raise ValueError(f"gamma must be >= 1.0, got {gamma}")
    return p / (p + gamma * (1.0 - p))


def rosenbaum_critical_gamma(p_t: float, p_c: float) -> float:
    """Exact sign-reversal sensitivity odds ratio Gamma* = p_T(1-p_C) / (p_C(1-p_T))."""
    p_t = _validate_finite(p_t, "p_t")
    p_c = _validate_finite(p_c, "p_c")
    if not (0.0 < p_t < 1.0 and 0.0 < p_c < 1.0):
        raise ValueError(f"p_t={p_t} and p_c={p_c} must lie in (0, 1)")
    return (p_t * (1.0 - p_c)) / (p_c * (1.0 - p_t))


def fwer_uncorrected(m_tests: int, alpha: float = 0.05) -> float:
    """Uncorrected independent-null Sidak FWER: 1 - (1 - alpha)^M."""
    if m_tests < 0:
        raise ValueError(f"m_tests must be >= 0, got {m_tests}")
    alpha = _validate_finite(alpha, "alpha")
    if not (0.0 <= alpha <= 1.0):
        raise ValueError(f"alpha must lie in [0, 1], got {alpha}")
    return 1.0 - ((1.0 - alpha) ** m_tests)


def fwer_bernoulli_lower_bound(m_tests: int, alpha: float = 0.05) -> float:
    """Elementary Bernoulli-type lower bound M*alpha / (1 + M*alpha) (Lean Theorem 3C)."""
    if m_tests < 0:
        raise ValueError(f"m_tests must be >= 0, got {m_tests}")
    alpha = _validate_finite(alpha, "alpha")
    if not (0.0 <= alpha <= 1.0):
        raise ValueError(f"alpha must lie in [0, 1], got {alpha}")
    ma = m_tests * alpha
    return ma / (1.0 + ma)


def geometric_alpha_spend(alpha0: float, gamma: float, t: int) -> float:
    """Round-t geometric alpha allocation alpha0 * (1 - gamma) * gamma^t."""
    alpha0 = _validate_finite(alpha0, "alpha0")
    gamma = _validate_finite(gamma, "gamma")
    if alpha0 <= 0.0 or not (0.0 < gamma < 1.0) or t < 0:
        raise ValueError("Require alpha0 > 0, 0 < gamma < 1, t >= 0")
    return alpha0 * (1.0 - gamma) * (gamma**t)


def cumulative_alpha_spend(alpha0: float, gamma: float, horizon: int) -> float:
    """Closed-form cumulative alpha spent alpha0 * (1 - gamma^T) < alpha0."""
    alpha0 = _validate_finite(alpha0, "alpha0")
    gamma = _validate_finite(gamma, "gamma")
    if alpha0 <= 0.0 or not (0.0 < gamma < 1.0) or horizon < 0:
        raise ValueError("Require alpha0 > 0, 0 < gamma < 1, horizon >= 0")
    return alpha0 * (1.0 - (gamma**horizon))


def faers_prr(
    a: float,
    b: float,
    c: float,
    d: float,
    smoothing: float = 0.5,
) -> float:
    """Proportional Reporting Ratio (a/(a+b)) / (c/(c+d)) with Haldane-Anscombe smoothing."""
    a = _validate_finite(a, "a")
    b = _validate_finite(b, "b")
    c = _validate_finite(c, "c")
    d = _validate_finite(d, "d")
    s = _validate_finite(smoothing, "smoothing")
    if a < 0 or b < 0 or c < 0 or d < 0 or s < 0:
        raise ValueError("FAERS contingency counts and smoothing must be >= 0")
    aa, bb, cc, dd = a + s, b + s, c + s, d + s
    if aa + bb <= 0.0 or cc <= 0.0 or cc + dd <= 0.0:
        raise ValueError("Require a+b > 0 and c > 0 after smoothing")
    return (aa / (aa + bb)) / (cc / (cc + dd))


def exact_fraction_parity_check(
    r1: Fraction, r2: Fraction, r3: Fraction, r4: Fraction, lam: Fraction = Fraction(1, 2)
) -> Dict[str, Fraction]:
    """Exact rational Q arithmetic mirroring Lean 4 `TrialGuardCore.lean` bit-for-bit."""
    m = max(r1, r2, r3, r4)
    nor = Fraction(1) - (Fraction(1) - r1) * (Fraction(1) - r2) * (Fraction(1) - r3) * (Fraction(1) - r4)
    boole = min(Fraction(1), r1 + r2 + r3 + r4)
    hyb = lam * m + (Fraction(1) - lam) * nor
    l1 = (r1 + r2 + r3 + r4) / 4
    return {
        "minimax4": m,
        "noisy_or4": nor,
        "boole_upper4": boole,
        "hybrid4": hyb,
        "l1_uniform": l1,
    }


PILLAR_NAMES = {
    "r1": "Endpoint & Subgroup p-Hacking",
    "r2": "Attrition & Hidden-Bias Collapse",
    "r3": "Safety & openFDA Toxicity",
    "r4": "Molecular & Target Risk",
}


def traffic_light(risk: float) -> str:
    """Map [0, 1] pillar risk to investor traffic light."""
    if risk >= 0.60:
        return "RED"
    if risk >= 0.35:
        return "ORANGE"
    return "GREEN"


@dataclass(frozen=True)
class TrialVerdict:
    """Complete investor-ready verdict backed by Lean 4 minimax / Noisy-OR bounds."""

    pillars: Dict[str, float]
    pillar_lights: Dict[str, str]
    minimax_sips: float
    noisy_or: float
    boole_upper: float
    hybrid_score: float
    crash_risk_score: int
    overall_light: str
    dominant_pillar_key: str
    dominant_pillar_label: str
    l1_linear_baseline: float
    l2_quadratic_baseline: float
    frechet_violation_l1: bool
    frechet_violation_l2: bool

    def to_dict(self) -> Dict[str, object]:
        return asdict(self)


def score_trial_pillars(
    r1: float,
    r2: float,
    r3: float,
    r4: float,
    lam: float = 0.5,
) -> TrialVerdict:
    """Aggregate 4 clinical pillar risks using Lean-verified Fréchet-minimax & Noisy-OR bounds."""
    vec = ClinicalRisk4(clip01(r1), clip01(r2), clip01(r3), clip01(r4))
    m_inf = minimax4(vec)
    n_or = noisy_or4(vec)
    b_up = boole_upper4(vec)
    hyb = hybrid_score4(vec, lam=lam)
    l1 = lp_score4(vec, p=1)
    l2 = lp_score4(vec, p=2)
    score_100 = int(round(100.0 * hyb))

    vals = {"r1": vec.r1, "r2": vec.r2, "r3": vec.r3, "r4": vec.r4}
    dom_key = max(vals, key=lambda k: vals[k])
    lights = {k: traffic_light(v) for k, v in vals.items()}

    if score_100 >= 65 or m_inf >= 0.65:
        overall = "RED"
    elif score_100 >= 40 or m_inf >= 0.40:
        overall = "ORANGE"
    else:
        overall = "GREEN"

    return TrialVerdict(
        pillars=vals,
        pillar_lights=lights,
        minimax_sips=round(m_inf, 6),
        noisy_or=round(n_or, 6),
        boole_upper=round(b_up, 6),
        hybrid_score=round(hyb, 6),
        crash_risk_score=score_100,
        overall_light=overall,
        dominant_pillar_key=dom_key,
        dominant_pillar_label=PILLAR_NAMES[dom_key],
        l1_linear_baseline=round(l1, 6),
        l2_quadratic_baseline=round(l2, 6),
        frechet_violation_l1=(l1 < m_inf - 1e-12),
        frechet_violation_l2=(l2 < m_inf - 1e-12),
    )
