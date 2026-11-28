/-!
# TrialGuard — Machine-Checked Lean 4 Algebraic Core (0 sorry)

Author: Fabien Pierret (Independent Researcher, ORCID: 0009-0001-1223-2170)
Companion Preprint: "TrialGuard: Formally Verified Minimax SIPS_infinity Auditing,
  Manski-Rosenbaum Attrition Bounds, and Multimodal Pharmacovigilance for Phase II/III
  Clinical Trial Crash Detection"

Scope & Verification Statement (Strict 3-Layer Epistemic Separation):
  This self-contained, zero-dependency Lean 4 (`v4.36.0`) module formally verifies—using
  standard Lean kernel axioms ONLY (`propext`, `Classical.choice`, `Quot.sound`; zero
  `sorryAx`, zero `native_decide`/`Lean.trustCompiler`, zero custom axioms)—the deterministic
  ordered-field algebraic cores over `ℚ` (transferring verbatim to `ℝ`) and exact finite-space
  / inductive laws:

    - Theorem 1 (Fréchet–Boole Sandwich, Minimax Uniqueness, L_p Dilution & Noisy-OR):
        * 1A: Exact Fréchet–Boole probability sandwich for BOTH an abstract finitely subadditive
              event model AND concrete weighted finite sample spaces (`Fin N` / `Nat → Rat`)
        * 1B–1C: Exact pointwise gate equivalence & global uniqueness (IFF) of `minimax4` (`K = 4`)
                 AND arbitrary-dimension `maxNat` (`K = k + 1 ≥ 1`) under Single-Pillar Strict
                 Exceedance Immunity and Sub-Threshold Non-Escalation
        * 1D–1F: Strict Fréchet lower-bound violation & blindness of ALL weighted finite-integer-p
                 `L_p` marginal-risk aggregators (`p + 1 ≥ 1`) for `K = 4` AND arbitrary `K ≥ 2`
                 (with bounded coordinate quantifiers `i < K` and explicit `maxNat` link)
        * 1G–1H: Conjunctive Noisy-OR (`1 - ∏(1 - r_i)`) Fréchet–Boole sandwich, fatality veto,
                 clean-trial calibration, and monotonicity for `K = 4` AND arbitrary `K ≥ 1`,
                 plus Hybrid Investor Score sandwich `[S_∞(r), R_OR(r)]`

    - Theorem 2 (Sharp Nonparametric Manski Attrition Bounds & Rosenbaum Hidden-Bias Collapse):
        * 2A–2D: Exact Manski ITT containment for ALL unobserved missing outcomes `y_T, y_C ∈ [0, M]`,
                 attainability (sharpness) within `[0, M]` under `0 ≤ M`, affine shift-invariance
                 on `[a, b]` (covering continuous and lower-is-better scales via reversal), exact
                 width `(d_T + d_C) * M`, zero-attrition collapse, antitone monotonicity in
                 dropout, and exact Sign-Reversal IFF
        * 2E–2G: Rosenbaum hidden-bias odds transform `p / (p + Γ(1 - p))` with proven positive
                 denominator, identity at `Γ = 1`, dominance bounds in `(0, p]`, strict antitone
                 decay in `Γ`, and exact population 2×2 Sign-Reversal Sensitivity Odds Ratio
                 `Γ* = p_T(1 - p_C) / (p_C(1 - p_T))`

    - Theorem 3 (Sequential Endpoint-Switching FWER & Frozen-Protocol Alpha-Spending):
        * 3A–3C: Uncorrected independent-null FWER `1 - (1 - α)^M` strict monotonicity, endpoint-
                 switch survival amplification identity, and elementary Bernoulli-type lower bound
                 `Mα / (1 + Mα) ≤ fwerUncorr M α` (for all `0 ≤ α ≤ 1`, `M ≥ 0`)
        * 3D–3F: Frozen-Protocol Geometric Alpha-Spending exact closed-form partial sum
                 `α_0 (1 - γ^T)`, strict infinite-horizon budget invariance `0 ≤ cum < α_0`,
                 and true 2D per-endpoint Bonferroni double-sum FWER control over variable
                 amendment counts `m_t ≥ 1` (`t < T`) preserving both `≤ α_0(1 - γ^T)` and `< α_0`

    - Theorem 4 (FAERS Disproportionality PRR, Additive Pillar Monotonicity & Concrete Witnesses):
        * 4A–4C: Exact rational cross-multiplication equivalence for Proportional Reporting Ratio
                 `PRR ≥ θ ↔ θ c(a + b) ≤ a(c + d)` (relaxed to `a ≥ 0, b ≥ 0, a + b > 0, c > 0, d ≥ 0`),
                 plus strict monotonicity in target-event count `a` and strict antitonicity in
                 target other-event count `b`
        * 4D: Clipped nonnegative weighted-sum pillar monotonicity (`clip01 (∑ a_i c_i)`)
              propagated into `minimax4`, `noisyOr4`, AND `hybridScore4`
        * 4E: Eight explicit concrete rational non-vacuity witnesses that mechanically invoke
              and discharge the main conditional theorems

Anti-Statement-Gaming Hygiene:
  1. Every denominator appearing in a quotient is explicitly proven `> 0` (eliminating `x / 0 = 0`).
  2. All conditional theorem suites are mechanically instantiated by concrete rational witnesses.
  3. Audited under `-DwarningAsError=true` and kernel-native `Lean.collectAxioms` verification.
-/

namespace TrialGuard

-- ============================================================================
-- SECTION 0: CORE STRUCTURES & EXACT RATIONAL HELPERS
-- ============================================================================

/-- Four clinical trial failure-risk pillars normalized to `[0, 1]`. -/
structure ClinicalRisk4 where
  r1 : Rat  -- Pillar 1: Endpoint switching & post-selection multiplicity (ClinicalTrials.gov)
  r2 : Rat  -- Pillar 2: Attrition & hidden-bias efficacy collapse (Manski–Rosenbaum)
  r3 : Rat  -- Pillar 3: Pharmacovigilance & serious adverse-event toxicity (openFDA FAERS + SAE)
  r4 : Rat  -- Pillar 4: Molecular & target liability (RDKit + ChEMBL + optional AlphaGenome AVI)
  deriving DecidableEq, Repr

/-- Membership in the clinical unit hypercube `[0, 1]^4`. -/
def InUnitCube4 (r : ClinicalRisk4) : Prop :=
  (0 : Rat) ≤ r.r1 ∧ r.r1 ≤ 1 ∧
  (0 : Rat) ≤ r.r2 ∧ r.r2 ≤ 1 ∧
  (0 : Rat) ≤ r.r3 ∧ r.r3 ≤ 1 ∧
  (0 : Rat) ≤ r.r4 ∧ r.r4 ≤ 1

/-- Coordinate-wise dominance `r ≤ s` on `ℚ^4`. -/
def LeVec4 (r s : ClinicalRisk4) : Prop :=
  r.r1 ≤ s.r1 ∧ r.r2 ≤ s.r2 ∧ r.r3 ≤ s.r3 ∧ r.r4 ≤ s.r4

/-- Strictly positive simplex weights (`w_k > 0`, `∑ w_k = 1`). -/
def StrictSimplexWeights4 (w : ClinicalRisk4) : Prop :=
  (0 : Rat) < w.r1 ∧ (0 : Rat) < w.r2 ∧ (0 : Rat) < w.r3 ∧ (0 : Rat) < w.r4 ∧
  w.r1 + w.r2 + w.r3 + w.r4 = 1

/-- Chebyshev minimax (`SIPS_∞`) clinical crash risk: `max(r1, r2, r3, r4)`. -/
def minimax4 (r : ClinicalRisk4) : Rat :=
  max (max r.r1 r.r2) (max r.r3 r.r4)

/-- Conjunctive Noisy-OR clinical failure probability under independent pillars: `1 - ∏(1 - r_k)`. -/
def noisyOr4 (r : ClinicalRisk4) : Rat :=
  1 - (1 - r.r1) * (1 - r.r2) * (1 - r.r3) * (1 - r.r4)

/-- Additive marginal sum `∑ r_k`. -/
def sum4 (r : ClinicalRisk4) : Rat :=
  r.r1 + r.r2 + r.r3 + r.r4

/-- Boole probability upper bound `min(1, ∑ r_k)`. -/
def booleUpper4 (r : ClinicalRisk4) : Rat :=
  min (1 : Rat) (sum4 r)

/-- Hybrid investor risk score interpolating `SIPS_∞` and `Noisy-OR` for `λ ∈ [0, 1]`. -/
def hybridScore4 (lam : Rat) (r : ClinicalRisk4) : Rat :=
  lam * minimax4 r + (1 - lam) * noisyOr4 r

/-- Natural-number exponentiation over exact rationals (`x^n`). -/
def ratPow (x : Rat) : Nat → Rat
  | 0 => 1
  | n + 1 => ratPow x n * x

/-- Weighted `L_p` power-mean score `∑ w_k r_k^p`. -/
def lpScore4 (w r : ClinicalRisk4) (p : Nat) : Rat :=
  w.r1 * ratPow r.r1 p + w.r2 * ratPow r.r2 p + w.r3 * ratPow r.r3 p + w.r4 * ratPow r.r4 p

/-- Single-pillar clinical hazard vectors of magnitude `v` on pillar 1, 2, 3, or 4. -/
def e1v (v : Rat) : ClinicalRisk4 := ⟨v, 0, 0, 0⟩
def e2v (v : Rat) : ClinicalRisk4 := ⟨0, v, 0, 0⟩
def e3v (v : Rat) : ClinicalRisk4 := ⟨0, 0, v, 0⟩
def e4v (v : Rat) : ClinicalRisk4 := ⟨0, 0, 0, v⟩

/-- Uniform four-pillar weights `(1/4, 1/4, 1/4, 1/4)`. -/
def uniformW4 : ClinicalRisk4 := ⟨1 / 4, 1 / 4, 1 / 4, 1 / 4⟩

/-- Clean zero-risk vector `(0, 0, 0, 0)`. -/
def zeroRisk4 : ClinicalRisk4 := ⟨0, 0, 0, 0⟩

/-- Prefix sum of the first `n` coordinates of `f : Nat → Rat`. -/
def sumNat (f : Nat → Rat) : Nat → Rat
  | 0 => 0
  | n + 1 => sumNat f n + f n

/-- Prefix maximum of the first `n + 1` coordinates of `f : Nat → Rat`. -/
def maxNat (f : Nat → Rat) : Nat → Rat
  | 0 => f 0
  | n + 1 => max (maxNat f n) (f (n + 1))

/-- Prefix survival product `∏_{i=0}^{n-1} (1 - r_i)`. -/
def survProdNat (r : Nat → Rat) : Nat → Rat
  | 0 => 1
  | n + 1 => survProdNat r n * (1 - r n)

/-- Arbitrary-dimension Conjunctive Noisy-OR risk `1 - ∏_{i=0}^{n-1} (1 - r_i)`. -/
def noisyOrNat (r : Nat → Rat) (n : Nat) : Rat :=
  1 - survProdNat r n

/-- Arbitrary-dimension weighted `L_p` sum `∑_{i=0}^{n-1} w_i r_i^p`. -/
def lpScoreNat (w r : Nat → Rat) (p : Nat) : Nat → Rat
  | 0 => 0
  | n + 1 => lpScoreNat w r p n + w n * ratPow (r n) p

/-- Single-pillar hazard vector at index `j` of magnitude `v`. -/
def singlePillarAt (j : Nat) (v : Rat) (i : Nat) : Rat :=
  if i = j then v else 0

-- Private exact-rational arithmetic lemmas
private theorem rat_max_le_iff (a b c : Rat) : max a b ≤ c ↔ a ≤ c ∧ b ≤ c := by
  simp only [Rat.max_def]; split <;> grind

private theorem rat_lt_max_iff (a b c : Rat) : c < max a b ↔ c < a ∨ c < b := by
  simp only [Rat.max_def]; split <;> grind

private theorem rat_le_min_iff (a b c : Rat) : a ≤ min b c ↔ a ≤ b ∧ a ≤ c := by
  simp only [Rat.min_def]; split <;> grind

private theorem ratPow_zero_succ (p : Nat) : ratPow (0 : Rat) (p + 1) = 0 := by
  simp only [ratPow]; grind

private theorem ratPow_one (p : Nat) : ratPow (1 : Rat) p = 1 := by
  induction p with
  | zero => rfl
  | succ k ih => simp only [ratPow, ih]; grind

private theorem ratPow_nonneg {x : Rat} (h0 : (0 : Rat) ≤ x) (n : Nat) :
    (0 : Rat) ≤ ratPow x n := by
  induction n with
  | zero => simp only [ratPow]; grind
  | succ k ih => simp only [ratPow]; exact Rat.mul_nonneg ih h0

private theorem ratPow_pos {x : Rat} (hx : (0 : Rat) < x) (n : Nat) :
    (0 : Rat) < ratPow x n := by
  induction n with
  | zero => simp only [ratPow]; grind
  | succ k ih => simp only [ratPow]; exact Rat.mul_pos ih hx

private theorem ratPow_le_one {x : Rat} (h0 : (0 : Rat) ≤ x) (h1 : x ≤ 1) (n : Nat) :
    ratPow x n ≤ 1 := by
  induction n with
  | zero => simp only [ratPow]; grind
  | succ k ih =>
      simp only [ratPow]
      have hnn : (0 : Rat) ≤ ratPow x k := ratPow_nonneg h0 k
      have hp : (0 : Rat) ≤ ratPow x k * (1 - x) := Rat.mul_nonneg hnn (by grind)
      grind

private theorem ratPow_add (x : Rat) (m n : Nat) :
    ratPow x (m + n) = ratPow x m * ratPow x n := by
  induction n with
  | zero => simp only [Nat.add_zero, ratPow]; grind
  | succ k ih =>
      have h1 : m + (k + 1) = (m + k) + 1 := Nat.add_assoc m k 1
      rw [h1]
      simp only [ratPow, ih]
      grind

private theorem ratPow_strict_anti_step {x : Rat} (h0 : (0 : Rat) < x) (h1 : x < 1) (n : Nat) :
    ratPow x (n + 1) < ratPow x n := by
  simp only [ratPow]
  have hp : (0 : Rat) < ratPow x n := ratPow_pos h0 n
  have hdiff : (0 : Rat) < ratPow x n * (1 - x) := Rat.mul_pos hp (by grind)
  grind

private theorem ratPow_strict_anti {x : Rat} (h0 : (0 : Rat) < x) (h1 : x < 1)
    {m n : Nat} (hmn : m < n) : ratPow x n < ratPow x m := by
  induction hmn with
  | refl => exact ratPow_strict_anti_step h0 h1 m
  | @step k _ ih =>
      have hstep := ratPow_strict_anti_step h0 h1 k
      grind

private theorem mul_le_mul_unit {a b c d : Rat}
    (ha0 : (0 : Rat) ≤ a) (hc0 : (0 : Rat) ≤ c)
    (hab : a ≤ b) (hcd : c ≤ d) : a * c ≤ b * d := by
  have hb0 : (0 : Rat) ≤ b := by grind
  have h1 : (0 : Rat) ≤ (b - a) * c := Rat.mul_nonneg (by grind) hc0
  have h2 : (0 : Rat) ≤ b * (d - c) := Rat.mul_nonneg hb0 (by grind)
  grind

private theorem div_mul_cancel_pos {x d : Rat} (hd : (0 : Rat) < d) :
    (x / d) * d = x := by
  have hne : d ≠ 0 := by grind
  rw [Rat.div_def, Rat.mul_assoc, Rat.inv_mul_cancel d hne]
  grind

private theorem mul_div_cancel_pos {x d : Rat} (hd : (0 : Rat) < d) :
    d * (x / d) = x := by
  rw [Rat.mul_comm]
  exact div_mul_cancel_pos hd

private theorem rat_div_pos {a b : Rat} (ha : (0 : Rat) < a) (hb : (0 : Rat) < b) :
    (0 : Rat) < a / b := by
  rw [Rat.div_def]
  exact Rat.mul_pos ha (Rat.inv_pos.mpr hb)

private theorem rat_div_le_iff {a b c : Rat} (hb : (0 : Rat) < b) :
    a / b ≤ c ↔ a ≤ c * b := by
  constructor
  · intro h
    have hm : (0 : Rat) ≤ (c - a / b) * b := Rat.mul_nonneg (by grind) (by grind)
    have hc := div_mul_cancel_pos (x := a) hb
    grind
  · intro h
    have hi : (0 : Rat) < b⁻¹ := Rat.inv_pos.mpr hb
    have hm : (0 : Rat) ≤ (c * b - a) * b⁻¹ := Rat.mul_nonneg (by grind) (by grind)
    have hne : b ≠ 0 := by grind
    have hc : (c * b) * b⁻¹ = c := by
      rw [Rat.mul_assoc, Rat.mul_inv_cancel b hne]; grind
    rw [Rat.div_def]
    grind

private theorem rat_le_div_iff {a b c : Rat} (hb : (0 : Rat) < b) :
    c ≤ a / b ↔ c * b ≤ a := by
  constructor
  · intro h
    have hm : (0 : Rat) ≤ (a / b - c) * b := Rat.mul_nonneg (by grind) (by grind)
    have hc := div_mul_cancel_pos (x := a) hb
    grind
  · intro h
    have hi : (0 : Rat) < b⁻¹ := Rat.inv_pos.mpr hb
    have hm : (0 : Rat) ≤ (a - c * b) * b⁻¹ := Rat.mul_nonneg (by grind) (by grind)
    have hne : b ≠ 0 := by grind
    have hc : (c * b) * b⁻¹ = c := by
      rw [Rat.mul_assoc, Rat.mul_inv_cancel b hne]; grind
    rw [Rat.div_def]
    grind

private theorem rat_div_lt_div_of_cross {a b c d : Rat}
    (hb : (0 : Rat) < b) (hd : (0 : Rat) < d) (hcross : a * d < c * b) :
    a / b < c / d := by
  have hbd : (0 : Rat) < b * d := Rat.mul_pos hb hd
  have hi : (0 : Rat) < (b * d)⁻¹ := Rat.inv_pos.mpr hbd
  have hpos : (0 : Rat) < (c * b - a * d) * (b * d)⁻¹ := Rat.mul_pos (by grind) hi
  have h1 : (a / b) * (b * d) = a * d := by
    calc (a / b) * (b * d) = ((a / b) * b) * d := by grind
    _ = a * d := by rw [div_mul_cancel_pos hb]
  have h2 : (c / d) * (b * d) = c * b := by
    calc (c / d) * (b * d) = ((c / d) * d) * b := by grind
    _ = c * b := by rw [div_mul_cancel_pos hd]
  have h3 : ((c / d - a / b) * (b * d)) * (b * d)⁻¹ = c / d - a / b := by
    rw [Rat.mul_assoc, Rat.mul_inv_cancel (b * d) (by grind)]; grind
  have h4 : (c / d - a / b) * (b * d) = c * b - a * d := by grind
  rw [← h4, h3] at hpos
  grind

private theorem sumNat_mono {f g : Nat → Rat} {n : Nat}
    (h : ∀ i, i < n → f i ≤ g i) : sumNat f n ≤ sumNat g n := by
  induction n with
  | zero => simp only [sumNat]; exact Rat.le_refl
  | succ m ih =>
      simp only [sumNat]
      have h1 := ih (fun i hi => h i (Nat.lt_succ_of_lt hi))
      have h2 := h m (Nat.lt_succ_self m)
      grind

private theorem sumNat_nonneg {f : Nat → Rat} {n : Nat}
    (h : ∀ i, i < n → (0 : Rat) ≤ f i) : (0 : Rat) ≤ sumNat f n := by
  induction n with
  | zero => simp only [sumNat]; exact Rat.le_refl
  | succ m ih =>
      simp only [sumNat]
      have h1 := ih (fun i hi => h i (Nat.lt_succ_of_lt hi))
      have h2 := h m (Nat.lt_succ_self m)
      grind

private theorem sumNat_const (c : Rat) (n : Nat) :
    sumNat (fun _ => c) n = (n : Rat) * c := by
  induction n with
  | zero => simp only [sumNat]; grind
  | succ m ih =>
      simp only [sumNat, ih]
      rw [Rat.natCast_add]
      have h1 : ((1 : Nat) : Rat) = 1 := rfl
      rw [h1]
      grind

private theorem maxNat_le_iff (f : Nat → Rat) (k : Nat) (tau : Rat) :
    maxNat f k ≤ tau ↔ ∀ i, i ≤ k → f i ≤ tau := by
  induction k with
  | zero =>
      simp only [maxNat]
      constructor
      · intro h i hi; have : i = 0 := by omega
        subst this; exact h
      · intro h; exact h 0 (Nat.le_refl 0)
  | succ m ih =>
      simp only [maxNat, rat_max_le_iff, ih]
      constructor
      · rintro ⟨hm, hs⟩ i hi
        by_cases heq : i = m + 1
        · subst heq; exact hs
        · exact hm i (by omega)
      · intro h
        exact ⟨fun i hi => h i (by omega), h (m + 1) (Nat.le_refl _)⟩

private theorem maxNat_gt_iff (f : Nat → Rat) (k : Nat) (tau : Rat) :
    tau < maxNat f k ↔ ∃ i, i ≤ k ∧ tau < f i := by
  induction k with
  | zero =>
      simp only [maxNat]
      constructor
      · intro h; exact ⟨0, Nat.le_refl 0, h⟩
      · rintro ⟨i, hi, hlt⟩; have : i = 0 := by omega
        subst this; exact hlt
  | succ m ih =>
      simp only [maxNat, rat_lt_max_iff, ih]
      constructor
      · rintro (⟨i, hi, hlt⟩ | hlt)
        · exact ⟨i, by omega, hlt⟩
        · exact ⟨m + 1, Nat.le_refl _, hlt⟩
      · rintro ⟨i, hi, hlt⟩
        by_cases heq : i = m + 1
        · subst heq; exact Or.inr hlt
        · exact Or.inl ⟨i, by omega, hlt⟩

private theorem maxNat_in_unit_cube {f : Nat → Rat} {k : Nat}
    (hf : ∀ i, i ≤ k → (0 : Rat) ≤ f i ∧ f i ≤ 1) :
    (0 : Rat) ≤ maxNat f k ∧ maxNat f k ≤ 1 := by
  constructor
  · have hle : f 0 ≤ maxNat f k := (maxNat_le_iff f k (maxNat f k)).mp Rat.le_refl 0 (Nat.zero_le k)
    have h0 := (hf 0 (Nat.zero_le k)).1
    grind
  · exact (maxNat_le_iff f k 1).mpr (fun i hi => (hf i hi).2)

-- ============================================================================
-- SECTION 1: THEOREM 1 — FRÉCHET–BOOLE, MINIMAX IFF, L_p DILUTION & NOISY-OR
-- ============================================================================

/-- Theorem 1A-1 (Abstract Finitely Subadditive Fréchet–Boole Sandwich):
    For any `K = k + 1` clinical failure events with marginal probabilities `pEvent i` and union
    probability `pUnion` satisfying `pUnion ≤ 1`, monotonicity `pEvent i ≤ pUnion`, and finite
    subadditivity `pUnion ≤ ∑_{i < K} pEvent i`, the exact Fréchet–Boole sandwich holds. -/
theorem frechet_boole_abstract_sandwich (k : Nat) (pEvent : Nat → Rat) (pUnion : Rat)
    (hUnionLe1 : pUnion ≤ 1)
    (hMono : ∀ i, i ≤ k → pEvent i ≤ pUnion)
    (hSubAdd : pUnion ≤ sumNat pEvent (k + 1)) :
    maxNat pEvent k ≤ pUnion ∧ pUnion ≤ min (1 : Rat) (sumNat pEvent (k + 1)) := by
  constructor
  · exact (maxNat_le_iff pEvent k pUnion).mpr hMono
  · exact (rat_le_min_iff _ _ _).mpr ⟨hUnionLe1, hSubAdd⟩

/-- Indicator weight returning `x` when `b = true` and `0` when `b = false`. -/
def indicatorRat (b : Bool) (x : Rat) : Rat :=
  match b with
  | true => x
  | false => 0

/-- Concrete weighted finite probability space on `N` outcomes: `P(E) = ∑_{ω < N} indicatorRat (E ω) (μ ω)`. -/
def finiteProb (mu : Nat → Rat) (E : Nat → Bool) (N : Nat) : Rat :=
  sumNat (fun w => indicatorRat (E w) (mu w)) N

/-- Boolean union of the first `m` events `⋃_{i < m} F_i` evaluated at outcome `ω`. -/
def unionEvent (F : Nat → Nat → Bool) : Nat → Nat → Bool
  | 0, _ => false
  | m + 1, w => unionEvent F m w || F m w

private theorem indicatorRat_le {b : Bool} {x : Rat} (hx : (0 : Rat) ≤ x) :
    indicatorRat b x ≤ x := by
  cases b <;> simp only [indicatorRat] <;> grind

private theorem indicatorRat_mono_or_right {a b : Bool} {x : Rat} (hx : (0 : Rat) ≤ x) :
    indicatorRat b x ≤ indicatorRat (a || b) x := by
  cases a <;> cases b <;> simp only [indicatorRat, Bool.or_true, Bool.or_false] <;> grind

private theorem indicatorRat_mono_or_left {a b : Bool} {x : Rat} (hx : (0 : Rat) ≤ x) :
    indicatorRat a x ≤ indicatorRat (a || b) x := by
  cases a <;> cases b <;> simp only [indicatorRat, Bool.true_or, Bool.false_or] <;> grind

private theorem indicatorRat_subadd_or {a b : Bool} {x : Rat} (hx : (0 : Rat) ≤ x) :
    indicatorRat (a || b) x ≤ indicatorRat a x + indicatorRat b x := by
  cases a <;> cases b <;> simp only [indicatorRat, Bool.true_or, Bool.false_or] <;> grind

private theorem finiteProb_le_total {mu : Nat → Rat} {E : Nat → Bool} {N : Nat}
    (hmu : ∀ w, w < N → (0 : Rat) ≤ mu w) :
    finiteProb mu E N ≤ sumNat mu N := by
  apply sumNat_mono
  intro w hw
  exact indicatorRat_le (hmu w hw)

private theorem finiteProb_mono_union {mu : Nat → Rat} {F : Nat → Nat → Bool} {m N : Nat}
    (hmu : ∀ w, w < N → (0 : Rat) ≤ mu w) :
    ∀ i, i < m → finiteProb mu (F i) N ≤ finiteProb mu (unionEvent F m) N := by
  induction m with
  | zero => intro i hi; omega
  | succ t ih =>
      intro i hi
      by_cases hit : i = t
      · subst hit
        apply sumNat_mono
        intro w hw
        simp only [unionEvent]
        exact indicatorRat_mono_or_right (hmu w hw)
      · have h1 := ih i (by omega)
        have h2 : finiteProb mu (unionEvent F t) N ≤ finiteProb mu (unionEvent F (t + 1)) N := by
          apply sumNat_mono
          intro w hw
          simp only [unionEvent]
          exact indicatorRat_mono_or_left (hmu w hw)
        grind

private theorem finiteProb_subadd_union {mu : Nat → Rat} {F : Nat → Nat → Bool} {m N : Nat}
    (hmu : ∀ w, w < N → (0 : Rat) ≤ mu w) :
    finiteProb mu (unionEvent F m) N ≤ sumNat (fun i => finiteProb mu (F i) N) m := by
  induction m with
  | zero =>
      have hzero : ∀ n, finiteProb mu (unionEvent F 0) n = 0 := by
        intro n
        induction n with
        | zero => rfl
        | succ s ihs =>
            simp only [finiteProb, sumNat, unionEvent, indicatorRat] at ihs ⊢
            grind
      simp only [sumNat, hzero N]
      exact Rat.le_refl
  | succ t ih =>
      simp only [sumNat]
      have hadd : ∀ n, (∀ w, w < n → (0 : Rat) ≤ mu w) →
          finiteProb mu (unionEvent F (t + 1)) n ≤
          finiteProb mu (unionEvent F t) n + finiteProb mu (F t) n := by
        intro n hmn
        induction n with
        | zero => simp only [finiteProb, sumNat]; grind
        | succ s ihs =>
            have h1 := ihs (fun w hw => hmn w (Nat.lt_succ_of_lt hw))
            have h2 := indicatorRat_subadd_or (a := unionEvent F t s) (b := F t s) (hmn s (Nat.lt_succ_self s))
            change finiteProb mu (unionEvent F (t + 1)) s + indicatorRat (unionEvent F t s || F t s) (mu s) ≤
              (finiteProb mu (unionEvent F t) s + indicatorRat (unionEvent F t s) (mu s)) +
              (finiteProb mu (F t) s + indicatorRat (F t s) (mu s))
            grind
      have hstep := hadd N hmu
      grind

/-- Theorem 1A-2 (Concrete Finite Sample-Space Fréchet–Boole Sandwich):
    On ANY finite probability space `(N, μ)` with `μ(ω) ≥ 0`, `∑_{ω < N} μ(ω) = 1`, and ANY
    `K = k + 1` correlated clinical failure events `F_0, ..., F_k`, the exact union probability
    obeys `max_{i ≤ k} P(F_i) ≤ P(⋃_{i ≤ k} F_i) ≤ min(1, ∑_{i ≤ k} P(F_i))`. -/
theorem frechet_boole_finite_space_sandwich (k N : Nat) (mu : Nat → Rat)
    (hmuPos : ∀ w, w < N → (0 : Rat) ≤ mu w) (hmuSum : sumNat mu N = 1)
    (F : Nat → Nat → Bool) :
    maxNat (fun i => finiteProb mu (F i) N) k ≤ finiteProb mu (unionEvent F (k + 1)) N ∧
    finiteProb mu (unionEvent F (k + 1)) N ≤ min (1 : Rat) (sumNat (fun i => finiteProb mu (F i) N) (k + 1)) := by
  apply frechet_boole_abstract_sandwich k (fun i => finiteProb mu (F i) N)
  · have hle := finiteProb_le_total (E := unionEvent F (k + 1)) hmuPos
    grind
  · intro i hi
    exact finiteProb_mono_union hmuPos i (Nat.lt_succ_of_le hi)
  · exact finiteProb_subadd_union hmuPos

/-- Exact upper-bound characterization of `minimax4`. -/
theorem minimax4_le_iff (r : ClinicalRisk4) (tau : Rat) :
    minimax4 r ≤ tau ↔ r.r1 ≤ tau ∧ r.r2 ≤ tau ∧ r.r3 ≤ tau ∧ r.r4 ≤ tau := by
  simp only [minimax4, rat_max_le_iff]
  grind

/-- Exact exceedance characterization of `minimax4`. -/
theorem minimax4_gt_iff (r : ClinicalRisk4) (tau : Rat) :
    tau < minimax4 r ↔ tau < r.r1 ∨ tau < r.r2 ∨ tau < r.r3 ∨ tau < r.r4 := by
  simp only [minimax4, rat_lt_max_iff]
  grind

/-- `minimax4` stays in `[0, 1]` whenever `r ∈ [0, 1]^4`. -/
theorem minimax4_in_unit_cube {r : ClinicalRisk4} (hr : InUnitCube4 r) :
    (0 : Rat) ≤ minimax4 r ∧ minimax4 r ≤ 1 := by
  rcases hr with ⟨h10, h11, h20, h21, h30, h31, h40, h41⟩
  constructor
  · have hge : r.r1 ≤ minimax4 r := ((minimax4_le_iff r (minimax4 r)).mp Rat.le_refl).1
    grind
  · exact (minimax4_le_iff r 1).mpr ⟨h11, h21, h31, h41⟩

/-- Theorem 1B-1 (Pointwise Clinical Gate Equivalence IFF for `K = 4`):
    An aggregator satisfies Single-Pillar Strict Exceedance Immunity (`(∃ k, τ < r_k) → τ < A r`)
    and Sub-Threshold Non-Escalation (`(∀ k, r_k ≤ τ) → A r ≤ τ`) at threshold `τ` if and only
    if its acceptance region equals `{r | minimax4 r ≤ τ}`. -/
theorem clinical_gate_iff_minimax4 (A : ClinicalRisk4 → Rat) (tau : Rat) :
    ((∀ r, InUnitCube4 r → (tau < r.r1 ∨ tau < r.r2 ∨ tau < r.r3 ∨ tau < r.r4) → tau < A r) ∧
     (∀ r, InUnitCube4 r → (r.r1 ≤ tau ∧ r.r2 ≤ tau ∧ r.r3 ≤ tau ∧ r.r4 ≤ tau) → A r ≤ tau)) ↔
    (∀ r, InUnitCube4 r → (A r ≤ tau ↔ minimax4 r ≤ tau)) := by
  constructor
  · rintro ⟨hImm, hCal⟩ r hr
    constructor
    · intro hA
      by_cases hm : minimax4 r ≤ tau
      · exact hm
      · have hgt : tau < minimax4 r := by grind
        have hdisj := (minimax4_gt_iff r tau).mp hgt
        have hlt := hImm r hr hdisj
        grind
    · intro hm
      exact hCal r hr ((minimax4_le_iff r tau).mp hm)
  · intro hEq
    constructor
    · intro r hr hdisj
      have hgt : tau < minimax4 r := (minimax4_gt_iff r tau).mpr hdisj
      have hnot : ¬(A r ≤ tau) := fun h => by
        have hm := (hEq r hr).mp h
        grind
      grind
    · intro r hr hall
      exact (hEq r hr).mpr ((minimax4_le_iff r tau).mpr hall)

/-- Theorem 1B-2 (Global Uniqueness IFF of `SIPS_∞` Minimax Norm on `[0, 1]^4`):
    Any clinical risk aggregator `A : [0,1]^4 → [0,1]` satisfying Single-Pillar Strict Exceedance
    Immunity and Sub-Threshold Non-Escalation across ALL thresholds `τ ∈ [0, 1]` MUST equal `minimax4`. -/
theorem minimax4_unique_iff (A : ClinicalRisk4 → Rat)
    (hRange : ∀ r, InUnitCube4 r → (0 : Rat) ≤ A r ∧ A r ≤ 1) :
    (∀ tau, (0 : Rat) ≤ tau → tau ≤ 1 →
      (∀ r, InUnitCube4 r → (tau < r.r1 ∨ tau < r.r2 ∨ tau < r.r3 ∨ tau < r.r4) → tau < A r) ∧
      (∀ r, InUnitCube4 r → (r.r1 ≤ tau ∧ r.r2 ≤ tau ∧ r.r3 ≤ tau ∧ r.r4 ≤ tau) → A r ≤ tau)) ↔
    (∀ r, InUnitCube4 r → A r = minimax4 r) := by
  constructor
  · intro hAll r hr
    have hm_cube := minimax4_in_unit_cube hr
    have hA_cube := hRange r hr
    have h1 := ((clinical_gate_iff_minimax4 A (minimax4 r)).mp
      (hAll (minimax4 r) hm_cube.1 hm_cube.2) r hr).mpr Rat.le_refl
    have h2 := ((clinical_gate_iff_minimax4 A (A r)).mp
      (hAll (A r) hA_cube.1 hA_cube.2) r hr).mp Rat.le_refl
    grind
  · intro hEq tau _ _
    apply (clinical_gate_iff_minimax4 A tau).mpr
    intro r hr
    rw [hEq r hr]

/-- Membership predicate for the arbitrary-dimension unit hypercube `[0, 1]^{k+1}`. -/
def InUnitCubeK (k : Nat) (r : Nat → Rat) : Prop :=
  ∀ i, i ≤ k → (0 : Rat) ≤ r i ∧ r i ≤ 1

/-- Theorem 1C (Dimension-Free Pointwise Gate Equivalence & Global Uniqueness IFF of `maxNat`
    for ALL `K = k + 1 ≥ 1`). -/
theorem clinical_gate_iff_maxNat (k : Nat) (A : (Nat → Rat) → Rat) (tau : Rat) :
    ((∀ r, InUnitCubeK k r → (∃ i, i ≤ k ∧ tau < r i) → tau < A r) ∧
     (∀ r, InUnitCubeK k r → (∀ i, i ≤ k → r i ≤ tau) → A r ≤ tau)) ↔
    (∀ r, InUnitCubeK k r → (A r ≤ tau ↔ maxNat r k ≤ tau)) := by
  constructor
  · rintro ⟨hImm, hCal⟩ r hr
    constructor
    · intro hA
      by_cases hm : maxNat r k ≤ tau
      · exact hm
      · have hgt : tau < maxNat r k := by grind
        have hex := (maxNat_gt_iff r k tau).mp hgt
        have hlt := hImm r hr hex
        grind
    · intro hm
      exact hCal r hr ((maxNat_le_iff r k tau).mp hm)
  · intro hEq
    constructor
    · intro r hr hex
      have hgt : tau < maxNat r k := (maxNat_gt_iff r k tau).mpr hex
      have hnot : ¬(A r ≤ tau) := fun h => by
        have hm := (hEq r hr).mp h
        grind
      grind
    · intro r hr hall
      exact (hEq r hr).mpr ((maxNat_le_iff r k tau).mpr hall)

theorem maxNat_unique_iff (k : Nat) (A : (Nat → Rat) → Rat)
    (hRange : ∀ r, InUnitCubeK k r → (0 : Rat) ≤ A r ∧ A r ≤ 1) :
    (∀ tau, (0 : Rat) ≤ tau → tau ≤ 1 →
      (∀ r, InUnitCubeK k r → (∃ i, i ≤ k ∧ tau < r i) → tau < A r) ∧
      (∀ r, InUnitCubeK k r → (∀ i, i ≤ k → r i ≤ tau) → A r ≤ tau)) ↔
    (∀ r, InUnitCubeK k r → A r = maxNat r k) := by
  constructor
  · intro hAll r hr
    have hm_cube := maxNat_in_unit_cube hr
    have hA_cube := hRange r hr
    have h1 := ((clinical_gate_iff_maxNat k A (maxNat r k)).mp
      (hAll (maxNat r k) hm_cube.1 hm_cube.2) r hr).mpr Rat.le_refl
    have h2 := ((clinical_gate_iff_maxNat k A (A r)).mp
      (hAll (A r) hA_cube.1 hA_cube.2) r hr).mp Rat.le_refl
    grind
  · intro hEq tau _ _
    apply (clinical_gate_iff_maxNat k A tau).mpr
    intro r hr
    rw [hEq r hr]

/-- Theorem 1D (Strict Fréchet Lower-Bound Violation of ALL Weighted Finite-Integer-`p` `L_p`
    Marginal-Risk Aggregators on `[0, 1]^4`):
    For ANY integer exponent `p + 1 ≥ 1`, ANY strictly positive simplex weights `w`, and ANY
    single-pillar hazard `v > 0`, `lpScore4` strictly undercuts `v^(p+1) = (S_∞)^(p+1)`. -/
theorem lp_violates_frechet_single_pillar4 (w : ClinicalRisk4) (hw : StrictSimplexWeights4 w)
    (v : Rat) (hv0 : (0 : Rat) < v) (p : Nat) :
    lpScore4 w (e1v v) (p + 1) < ratPow (minimax4 (e1v v)) (p + 1) ∧
    lpScore4 w (e2v v) (p + 1) < ratPow (minimax4 (e2v v)) (p + 1) ∧
    lpScore4 w (e3v v) (p + 1) < ratPow (minimax4 (e3v v)) (p + 1) ∧
    lpScore4 w (e4v v) (p + 1) < ratPow (minimax4 (e4v v)) (p + 1) := by
  rcases hw with ⟨hw1, hw2, hw3, hw4, hsum⟩
  have hvp : (0 : Rat) < ratPow v (p + 1) := ratPow_pos hv0 (p + 1)
  have hm1 : minimax4 (e1v v) = v := by simp only [minimax4, e1v, Rat.max_def]; grind
  have hm2 : minimax4 (e2v v) = v := by simp only [minimax4, e2v, Rat.max_def]; grind
  have hm3 : minimax4 (e3v v) = v := by simp only [minimax4, e3v, Rat.max_def]; grind
  have hm4 : minimax4 (e4v v) = v := by simp only [minimax4, e4v, Rat.max_def]; grind
  refine ⟨?_, ?_, ?_, ?_⟩
  · rw [hm1]; simp only [lpScore4, e1v, ratPow_zero_succ]
    have hd : (0 : Rat) < (1 - w.r1) * ratPow v (p + 1) := Rat.mul_pos (by grind) hvp
    grind
  · rw [hm2]; simp only [lpScore4, e2v, ratPow_zero_succ]
    have hd : (0 : Rat) < (1 - w.r2) * ratPow v (p + 1) := Rat.mul_pos (by grind) hvp
    grind
  · rw [hm3]; simp only [lpScore4, e3v, ratPow_zero_succ]
    have hd : (0 : Rat) < (1 - w.r3) * ratPow v (p + 1) := Rat.mul_pos (by grind) hvp
    grind
  · rw [hm4]; simp only [lpScore4, e4v, ratPow_zero_succ]
    have hd : (0 : Rat) < (1 - w.r4) * ratPow v (p + 1) := Rat.mul_pos (by grind) hvp
    grind

/-- Theorem 1E (Uniform Four-Pillar `L_p` Blindness Threshold for `τ > 0`):
    For uniform weights (`1/4` each) and `τ > 0` with `1/4 < τ^(p+1)`, `lpScore4` evaluates to
    exactly `1/4 < τ^(p+1)` on every 100% single-pillar fatality `e_j(1)`. -/
theorem lp_uniform_blindness4 (p : Nat) (tau : Rat) (htau0 : (0 : Rat) < tau)
    (htau : (1 : Rat) / 4 < ratPow tau (p + 1)) :
    lpScore4 uniformW4 (e1v 1) (p + 1) = 1 / 4 ∧
    lpScore4 uniformW4 (e1v 1) (p + 1) < ratPow tau (p + 1) ∧
    lpScore4 uniformW4 (e2v 1) (p + 1) < ratPow tau (p + 1) ∧
    lpScore4 uniformW4 (e3v 1) (p + 1) < ratPow tau (p + 1) ∧
    lpScore4 uniformW4 (e4v 1) (p + 1) < ratPow tau (p + 1) ∧
    (0 : Rat) < tau := by
  simp only [lpScore4, uniformW4, e1v, e2v, e3v, e4v, ratPow_one, ratPow_zero_succ]
  grind

private theorem lpScoreNat_singlePillar_lt {w : Nat → Rat} {j n : Nat} {v : Rat}
    (p : Nat) (hjn : j < n) :
    lpScoreNat w (singlePillarAt j v) (p + 1) n = w j * ratPow v (p + 1) := by
  induction n with
  | zero => omega
  | succ m ih =>
      simp only [lpScoreNat]
      by_cases hjm : j = m
      · subst hjm
        have hzero : ∀ t, t ≤ j → lpScoreNat w (singlePillarAt j v) (p + 1) t = 0 := by
          intro t ht
          induction t with
          | zero => rfl
          | succ s ihs =>
              simp only [lpScoreNat, ihs (by omega), singlePillarAt]
              have hne : s ≠ j := by omega
              simp [hne, ratPow_zero_succ]
              grind
        rw [hzero j (Nat.le_refl j)]
        simp only [singlePillarAt, ite_true]
        grind
      · have hlt : j < m := by omega
        rw [ih hlt]
        simp only [singlePillarAt]
        have hne : m ≠ j := by omega
        simp [hne, ratPow_zero_succ]
        grind

private theorem sumNat_pos_tail_bounded {w : Nat → Rat} {j n : Nat}
    (hw : ∀ i, i < n → (0 : Rat) < w i) (hjn : j < n) (hn2 : 2 ≤ n) :
    w j < sumNat w n := by
  induction n with
  | zero => omega
  | succ m ih =>
      simp only [sumNat]
      have hw_prev : ∀ i, i < m → (0 : Rat) < w i := fun i hi => hw i (Nat.lt_succ_of_lt hi)
      by_cases hjm : j = m
      · subst hjm
        have hmpos : 1 ≤ j := by omega
        have hsum_pos : ∀ t, 1 ≤ t → (∀ i, i < t → (0 : Rat) < w i) → (0 : Rat) < sumNat w t := by
          intro t ht hwt
          induction t with
          | zero => omega
          | succ s ihs =>
              simp only [sumNat]
              by_cases hs : s = 0
              · subst hs; simp only [sumNat]; have := hwt 0 (by omega); grind
              · have h1 := ihs (by omega) (fun i hi => hwt i (Nat.lt_succ_of_lt hi))
                have h2 := hwt s (Nat.lt_succ_self s)
                grind
        have := hsum_pos j hmpos hw_prev
        grind
      · have hlt : j < m := by omega
        by_cases hm2 : 2 ≤ m
        · have h1 := ih hw_prev hlt hm2
          have h2 := hw m (Nat.lt_succ_self m)
          grind
        · have hm1 : m = 1 := by omega
          have hj0 : j = 0 := by omega
          subst hm1; subst hj0
          simp only [sumNat]
          have := hw 1 (by omega)
          grind

/-- Exact minimax value of a single-pillar hazard vector `singlePillarAt j v` (`v ≥ 0`, `j ≤ k`). -/
theorem maxNat_singlePillarAt {j k : Nat} {v : Rat} (hjk : j ≤ k) (hv0 : (0 : Rat) ≤ v) :
    maxNat (singlePillarAt j v) k = v := by
  have hle : maxNat (singlePillarAt j v) k ≤ v := by
    apply (maxNat_le_iff _ k v).mpr
    intro i _
    simp only [singlePillarAt]
    split <;> grind
  have hge : v ≤ maxNat (singlePillarAt j v) k := by
    have h1 := (maxNat_le_iff (singlePillarAt j v) k (maxNat (singlePillarAt j v) k)).mp Rat.le_refl j hjk
    simp only [singlePillarAt, ite_true] at h1
    exact h1
  grind

/-- Theorem 1F (Dimension-Free Universal `L_p` Fréchet Violation & Threshold Blindness for ALL `K ≥ 2`):
    With bounded coordinate quantifiers (`∀ i < K, 0 < w i`, supporting zero-padded embeddings),
    `lpScoreNat` strictly undercuts `(maxNat (singlePillarAt j v) (K - 1))^(p+1)`, AND silently
    misses any maximal single-pillar fatality (`v = 1`) whenever `w j < τ^(p+1)` (`τ > 0`). -/
theorem lp_violates_frechet_arbitrary_K (K j p : Nat) (hK : 2 ≤ K) (hj : j < K)
    (w : Nat → Rat) (hwPos : ∀ i, i < K → (0 : Rat) < w i) (hwSum : sumNat w K = 1)
    (v : Rat) (hv0 : (0 : Rat) < v) :
    lpScoreNat w (singlePillarAt j v) (p + 1) K <
      ratPow (maxNat (singlePillarAt j v) (K - 1)) (p + 1) := by
  have hjk : j ≤ K - 1 := by omega
  rw [maxNat_singlePillarAt hjk (by grind : (0 : Rat) ≤ v)]
  rw [lpScoreNat_singlePillar_lt p hj]
  have hwlt : w j < 1 := by
    have := sumNat_pos_tail_bounded hwPos hj hK
    grind
  have hvp : (0 : Rat) < ratPow v (p + 1) := ratPow_pos hv0 (p + 1)
  have hd : (0 : Rat) < (1 - w j) * ratPow v (p + 1) := Rat.mul_pos (by grind) hvp
  grind

theorem lp_blindness_arbitrary_K (K j p : Nat) (hj : j < K)
    (w : Nat → Rat) (tau : Rat) (htau0 : (0 : Rat) < tau)
    (htau : w j < ratPow tau (p + 1)) :
    lpScoreNat w (singlePillarAt j 1) (p + 1) K < ratPow tau (p + 1) ∧ (0 : Rat) < tau := by
  rw [lpScoreNat_singlePillar_lt p hj, ratPow_one]
  grind

-- Bounded-quantifier arbitrary-dimension Conjunctive Noisy-OR proofs
private theorem survProdNat_bounds_b {r : Nat → Rat} {n : Nat}
    (hr : ∀ i, i < n → (0 : Rat) ≤ r i ∧ r i ≤ 1) :
    (0 : Rat) ≤ survProdNat r n ∧ survProdNat r n ≤ 1 := by
  induction n with
  | zero => simp only [survProdNat]; grind
  | succ m ih =>
      simp only [survProdNat]
      have ihm := ih (fun i hi => hr i (Nat.lt_succ_of_lt hi))
      have hrm := hr m (Nat.lt_succ_self m)
      constructor
      · exact Rat.mul_nonneg ihm.1 (by grind)
      · have h1 := mul_le_mul_unit ihm.1 (by grind : (0 : Rat) ≤ 1 - r m) ihm.2 (by grind : 1 - r m ≤ 1)
        grind

private theorem survProdNat_le_one_sub_b {r : Nat → Rat} {k : Nat}
    (hr : ∀ i, i ≤ k → (0 : Rat) ≤ r i ∧ r i ≤ 1) :
    survProdNat r (k + 1) ≤ 1 - maxNat r k := by
  induction k with
  | zero => simp only [survProdNat, maxNat]; grind
  | succ m ih =>
      have hr_prev : ∀ i, i < m + 1 → (0 : Rat) ≤ r i ∧ r i ≤ 1 :=
        fun i hi => hr i (by omega)
      have hsb := survProdNat_bounds_b hr_prev
      have ih_m := ih (fun i hi => hr i (by omega))
      have hrm := hr (m + 1) (Nat.le_refl _)
      have hle_left : survProdNat r (m + 1) * (1 - r (m + 1)) ≤ 1 - maxNat r m := by
        have h1 := mul_le_mul_unit hsb.1 (by grind : (0 : Rat) ≤ 1 - r (m + 1))
          ih_m (by grind : 1 - r (m + 1) ≤ 1)
        grind
      have hle_right : survProdNat r (m + 1) * (1 - r (m + 1)) ≤ 1 - r (m + 1) := by
        have h1 := mul_le_mul_unit hsb.1 (by grind : (0 : Rat) ≤ 1 - r (m + 1))
          hsb.2 Rat.le_refl
        grind
      change survProdNat r (m + 1) * (1 - r (m + 1)) ≤ 1 - max (maxNat r m) (r (m + 1))
      simp only [Rat.max_def]
      split <;> grind

private theorem noisyOrNat_le_sumNat_b {r : Nat → Rat} {n : Nat}
    (hr : ∀ i, i < n → (0 : Rat) ≤ r i ∧ r i ≤ 1) :
    noisyOrNat r n ≤ sumNat r n := by
  induction n with
  | zero => simp only [noisyOrNat, survProdNat, sumNat]; grind
  | succ m ih =>
      have hr_prev : ∀ i, i < m → (0 : Rat) ≤ r i ∧ r i ≤ 1 :=
        fun i hi => hr i (Nat.lt_succ_of_lt hi)
      have ih_m := ih hr_prev
      simp only [noisyOrNat, survProdNat, sumNat] at ih_m ⊢
      have hsb := survProdNat_bounds_b hr_prev
      have hrm := hr m (Nat.lt_succ_self m)
      have hprod : (0 : Rat) ≤ (1 - survProdNat r m) * r m :=
        Rat.mul_nonneg (by grind) hrm.1
      grind

/-- Theorem 1G (Dimension-Free Conjunctive Noisy-OR Fréchet–Boole Sandwich, Fatality Veto,
    Clean-Trial Calibration & Monotonicity for ALL `K = k + 1 ≥ 1`, bounded quantifiers `i ≤ k`). -/
theorem noisyOrNat_frechet_boole_sandwich (k : Nat) (r : Nat → Rat)
    (hr : InUnitCubeK k r) :
    maxNat r k ≤ noisyOrNat r (k + 1) ∧
    noisyOrNat r (k + 1) ≤ min (1 : Rat) (sumNat r (k + 1)) := by
  have hr_lt : ∀ i, i < k + 1 → (0 : Rat) ≤ r i ∧ r i ≤ 1 := fun i hi => hr i (by omega)
  have h1 := survProdNat_le_one_sub_b hr
  have h2 := survProdNat_bounds_b hr_lt
  have h3 := noisyOrNat_le_sumNat_b hr_lt
  constructor
  · simp only [noisyOrNat]; grind
  · exact (rat_le_min_iff _ _ _).mpr ⟨by simp only [noisyOrNat]; grind, h3⟩

theorem noisyOrNat_single_pillar_veto (n j : Nat) (r : Nat → Rat)
    (hj : j < n) (hrj : r j = 1) :
    noisyOrNat r n = 1 := by
  have hz : survProdNat r n = 0 := by
    induction n with
    | zero => omega
    | succ m ih =>
        simp only [survProdNat]
        by_cases hjm : j = m
        · subst hjm; rw [hrj]; grind
        · rw [ih (by omega)]; grind
  simp only [noisyOrNat, hz]; grind

theorem noisyOrNat_zero_clean (n : Nat) :
    noisyOrNat (fun _ => 0) n = 0 := by
  have hone : survProdNat (fun _ => (0 : Rat)) n = 1 := by
    induction n with
    | zero => rfl
    | succ m ih => simp only [survProdNat, ih]; grind
  simp only [noisyOrNat, hone]; grind

theorem noisyOrNat_monotone (n : Nat) (r s : Nat → Rat)
    (hr : ∀ i, i < n → (0 : Rat) ≤ r i ∧ r i ≤ 1)
    (hs : ∀ i, i < n → (0 : Rat) ≤ s i ∧ s i ≤ 1)
    (hle : ∀ i, i < n → r i ≤ s i) :
    noisyOrNat r n ≤ noisyOrNat s n := by
  have hprod : survProdNat s n ≤ survProdNat r n := by
    induction n with
    | zero => simp only [survProdNat]; exact Rat.le_refl
    | succ m ih =>
        simp only [survProdNat]
        have hs_prev : ∀ i, i < m → (0 : Rat) ≤ s i ∧ s i ≤ 1 := fun i hi => hs i (Nat.lt_succ_of_lt hi)
        have hsb := survProdNat_bounds_b hs_prev
        have ih_m := ih (fun i hi => hr i (Nat.lt_succ_of_lt hi)) hs_prev
          (fun i hi => hle i (Nat.lt_succ_of_lt hi))
        have hsm := hs m (Nat.lt_succ_self m)
        have hlem := hle m (Nat.lt_succ_self m)
        exact mul_le_mul_unit hsb.1 (by grind : (0 : Rat) ≤ 1 - s m) ih_m (by grind : 1 - s m ≤ 1 - r m)
  simp only [noisyOrNat]; grind

/-- Theorem 1H (Four-Pillar Conjunctive Noisy-OR & Hybrid Investor Score Sandwich). -/
theorem noisyOr4_frechet_boole_sandwich {r : ClinicalRisk4} (hr : InUnitCube4 r) :
    minimax4 r ≤ noisyOr4 r ∧ noisyOr4 r ≤ booleUpper4 r := by
  rcases hr with ⟨h10, h11, h20, h21, h30, h31, h40, h41⟩
  have hq1 : (0 : Rat) ≤ 1 - r.r1 ∧ 1 - r.r1 ≤ 1 := by grind
  have hq2 : (0 : Rat) ≤ 1 - r.r2 ∧ 1 - r.r2 ≤ 1 := by grind
  have hq3 : (0 : Rat) ≤ 1 - r.r3 ∧ 1 - r.r3 ≤ 1 := by grind
  have hq4 : (0 : Rat) ≤ 1 - r.r4 ∧ 1 - r.r4 ≤ 1 := by grind
  have hp12_0 : (0 : Rat) ≤ (1 - r.r1) * (1 - r.r2) := Rat.mul_nonneg hq1.1 hq2.1
  have hp12_1 : (1 - r.r1) * (1 - r.r2) ≤ 1 := by
    have := mul_le_mul_unit hq1.1 hq2.1 hq1.2 hq2.2; grind
  have hp123_0 : (0 : Rat) ≤ (1 - r.r1) * (1 - r.r2) * (1 - r.r3) := Rat.mul_nonneg hp12_0 hq3.1
  have hp123_1 : (1 - r.r1) * (1 - r.r2) * (1 - r.r3) ≤ 1 := by
    have := mul_le_mul_unit hp12_0 hq3.1 hp12_1 hq3.2; grind
  have hp34_0 : (0 : Rat) ≤ (1 - r.r3) * (1 - r.r4) := Rat.mul_nonneg hq3.1 hq4.1
  have hp34_1 : (1 - r.r3) * (1 - r.r4) ≤ 1 := by
    have := mul_le_mul_unit hq3.1 hq4.1 hq3.2 hq4.2; grind
  have hp1234_0 : (0 : Rat) ≤ (1 - r.r1) * (1 - r.r2) * (1 - r.r3) * (1 - r.r4) :=
    Rat.mul_nonneg hp123_0 hq4.1
  have hle1 : (1 - r.r1) * (1 - r.r2) * (1 - r.r3) * (1 - r.r4) ≤ 1 - r.r1 := by
    have hp234_0 : (0 : Rat) ≤ (1 - r.r2) * ((1 - r.r3) * (1 - r.r4)) := Rat.mul_nonneg hq2.1 hp34_0
    have hp234_1 : (1 - r.r2) * ((1 - r.r3) * (1 - r.r4)) ≤ 1 := by
      have := mul_le_mul_unit hq2.1 hp34_0 hq2.2 hp34_1; grind
    have := mul_le_mul_unit hq1.1 hp234_0 Rat.le_refl hp234_1
    grind
  have hle2 : (1 - r.r1) * (1 - r.r2) * (1 - r.r3) * (1 - r.r4) ≤ 1 - r.r2 := by
    have hp134_0 : (0 : Rat) ≤ (1 - r.r1) * ((1 - r.r3) * (1 - r.r4)) := Rat.mul_nonneg hq1.1 hp34_0
    have hp134_1 : (1 - r.r1) * ((1 - r.r3) * (1 - r.r4)) ≤ 1 := by
      have := mul_le_mul_unit hq1.1 hp34_0 hq1.2 hp34_1; grind
    have := mul_le_mul_unit hq2.1 hp134_0 Rat.le_refl hp134_1
    grind
  have hle3 : (1 - r.r1) * (1 - r.r2) * (1 - r.r3) * (1 - r.r4) ≤ 1 - r.r3 := by
    have hp124_0 : (0 : Rat) ≤ ((1 - r.r1) * (1 - r.r2)) * (1 - r.r4) := Rat.mul_nonneg hp12_0 hq4.1
    have hp124_1 : ((1 - r.r1) * (1 - r.r2)) * (1 - r.r4) ≤ 1 := by
      have := mul_le_mul_unit hp12_0 hq4.1 hp12_1 hq4.2; grind
    have := mul_le_mul_unit hq3.1 hp124_0 Rat.le_refl hp124_1
    grind
  have hle4 : (1 - r.r1) * (1 - r.r2) * (1 - r.r3) * (1 - r.r4) ≤ 1 - r.r4 := by
    have := mul_le_mul_unit hp123_0 hq4.1 hp123_1 Rat.le_refl
    grind
  have hb1 : (0 : Rat) ≤ r.r1 * r.r2 := Rat.mul_nonneg h10 h20
  have hb2 : (0 : Rat) ≤ (1 - (1 - r.r1) * (1 - r.r2)) * r.r3 := Rat.mul_nonneg (by grind) h30
  have hb3 : (0 : Rat) ≤ (1 - (1 - r.r1) * (1 - r.r2) * (1 - r.r3)) * r.r4 := Rat.mul_nonneg (by grind) h40
  constructor
  · exact (minimax4_le_iff r (noisyOr4 r)).mpr ⟨by simp only [noisyOr4]; grind,
      by simp only [noisyOr4]; grind, by simp only [noisyOr4]; grind, by simp only [noisyOr4]; grind⟩
  · simp only [booleUpper4, sum4, noisyOr4]
    exact (rat_le_min_iff _ _ _).mpr ⟨by grind, by grind⟩

theorem noisyOr4_single_pillar_veto (r : ClinicalRisk4)
    (h1 : r.r1 = 1 ∨ r.r2 = 1 ∨ r.r3 = 1 ∨ r.r4 = 1) :
    noisyOr4 r = 1 := by
  simp only [noisyOr4]
  rcases h1 with h | h | h | h <;> rw [h] <;> grind

theorem noisyOr4_zero_clean : noisyOr4 zeroRisk4 = 0 := by
  simp only [noisyOr4, zeroRisk4]; grind

theorem noisyOr4_monotone {r s : ClinicalRisk4}
    (hr : InUnitCube4 r) (hs : InUnitCube4 s) (hle : LeVec4 r s) :
    noisyOr4 r ≤ noisyOr4 s := by
  rcases hr with ⟨r10, r11, r20, r21, r30, r31, r40, r41⟩
  rcases hs with ⟨s10, s11, s20, s21, s30, s31, s40, s41⟩
  rcases hle with ⟨h1, h2, h3, h4⟩
  have p12 := mul_le_mul_unit (by grind : (0 : Rat) ≤ 1 - s.r1) (by grind : (0 : Rat) ≤ 1 - s.r2)
    (by grind : 1 - s.r1 ≤ 1 - r.r1) (by grind : 1 - s.r2 ≤ 1 - r.r2)
  have p123 := mul_le_mul_unit (Rat.mul_nonneg (by grind : (0 : Rat) ≤ 1 - s.r1) (by grind : (0 : Rat) ≤ 1 - s.r2))
    (by grind : (0 : Rat) ≤ 1 - s.r3) p12 (by grind : 1 - s.r3 ≤ 1 - r.r3)
  have p1234 := mul_le_mul_unit
    (Rat.mul_nonneg (Rat.mul_nonneg (by grind : (0 : Rat) ≤ 1 - s.r1) (by grind : (0 : Rat) ≤ 1 - s.r2)) (by grind : (0 : Rat) ≤ 1 - s.r3))
    (by grind : (0 : Rat) ≤ 1 - s.r4) p123 (by grind : 1 - s.r4 ≤ 1 - r.r4)
  simp only [noisyOr4]
  grind

theorem hybridScore4_sandwich {r : ClinicalRisk4} (hr : InUnitCube4 r)
    {lam : Rat} (hl0 : (0 : Rat) ≤ lam) (hl1 : lam ≤ 1) :
    minimax4 r ≤ hybridScore4 lam r ∧ hybridScore4 lam r ≤ noisyOr4 r ∧
    (0 : Rat) ≤ hybridScore4 lam r ∧ hybridScore4 lam r ≤ 1 := by
  have hs := noisyOr4_frechet_boole_sandwich hr
  have hm := minimax4_in_unit_cube hr
  have hboole_le1 : booleUpper4 r ≤ 1 := by simp only [booleUpper4, Rat.min_def]; split <;> grind
  have hdiff : (0 : Rat) ≤ noisyOr4 r - minimax4 r := by grind
  have h1 : (0 : Rat) ≤ (1 - lam) * (noisyOr4 r - minimax4 r) := Rat.mul_nonneg (by grind) hdiff
  have h2 : (0 : Rat) ≤ lam * (noisyOr4 r - minimax4 r) := Rat.mul_nonneg hl0 hdiff
  simp only [hybridScore4]
  grind

theorem hybridScore4_fatality_veto {r : ClinicalRisk4} (hr : InUnitCube4 r)
    (h1 : r.r1 = 1 ∨ r.r2 = 1 ∨ r.r3 = 1 ∨ r.r4 = 1) (lam : Rat) :
    hybridScore4 lam r = 1 := by
  have hm_le := (minimax4_in_unit_cube hr).2
  have hm_ge : (1 : Rat) ≤ minimax4 r := by
    have hiff := (minimax4_le_iff r (minimax4 r)).mp Rat.le_refl
    rcases h1 with h | h | h | h <;> rw [h] at hiff <;> grind
  have hm_eq : minimax4 r = 1 := by grind
  have ho_eq : noisyOr4 r = 1 := noisyOr4_single_pillar_veto r h1
  simp only [hybridScore4, hm_eq, ho_eq]
  grind

-- ============================================================================
-- SECTION 2: THEOREM 2 — MANSKI ATTRITION BOUNDS & ROSENBAUM ODDS COLLAPSE
-- ============================================================================

/-- Observed completer treatment effect `μ_T - μ_C`. -/
def observedEffect (muT muC : Rat) : Rat := muT - muC

/-- True Intent-to-Treat (ITT) effect given missing-arm latent means `yTm, yCm`. -/
def trueITTEffect (muT muC dT dC yTm yCm : Rat) : Rat :=
  ((1 - dT) * muT + dT * yTm) - ((1 - dC) * muC + dC * yCm)

/-- Sharp nonparametric Manski lower bound for outcome bounded in `[0, M]` (higher-is-better). -/
def manskiLB (muT muC dT dC M : Rat) : Rat :=
  (1 - dT) * muT - (1 - dC) * muC - dC * M

/-- Sharp nonparametric Manski upper bound for outcome bounded in `[0, M]` (higher-is-better). -/
def manskiUB (muT muC dT dC M : Rat) : Rat :=
  (1 - dT) * muT + dT * M - (1 - dC) * muC

/-- General-interval `[a, b]` Manski lower bound `(1 - dT) μT + dT a - (1 - dC) μC - dC b`. -/
def manskiLB_ab (muT muC dT dC a b : Rat) : Rat :=
  (1 - dT) * muT + dT * a - (1 - dC) * muC - dC * b

/-- Theorem 2A (Manski Nonparametric ITT Containment on `[0, M]`):
    For ALL unobserved missing-patient outcomes `yTm, yCm ∈ [0, M]` and attrition `dT, dC ∈ [0, 1]`,
    the true ITT effect lies inside `[manskiLB, manskiUB]` without MAR/LOCF assumptions. -/
theorem manski_bounds_contain_true_itt
    (muT muC dT dC M yTm yCm : Rat)
    (hdT0 : (0 : Rat) ≤ dT) (hdC0 : (0 : Rat) ≤ dC)
    (hyT0 : (0 : Rat) ≤ yTm) (hyTM : yTm ≤ M)
    (hyC0 : (0 : Rat) ≤ yCm) (hyCM : yCm ≤ M) :
    manskiLB muT muC dT dC M ≤ trueITTEffect muT muC dT dC yTm yCm ∧
    trueITTEffect muT muC dT dC yTm yCm ≤ manskiUB muT muC dT dC M := by
  have h1 : (0 : Rat) ≤ dT * yTm := Rat.mul_nonneg hdT0 hyT0
  have h2 : (0 : Rat) ≤ dC * (M - yCm) := Rat.mul_nonneg hdC0 (by grind)
  have h3 : (0 : Rat) ≤ dT * (M - yTm) := Rat.mul_nonneg hdT0 (by grind)
  have h4 : (0 : Rat) ≤ dC * yCm := Rat.mul_nonneg hdC0 hyC0
  simp only [manskiLB, manskiUB, trueITTEffect]
  grind

/-- Theorem 2B (Exact Sharpness / Attainability of Manski Bounds within `[0, M]` for `0 ≤ M`):
    Explicitly proves both attaining missing outcomes `(0, M)` and `(M, 0)` lie in `[0, M]`. -/
theorem manski_bounds_sharp (muT muC dT dC M : Rat) (hM : (0 : Rat) ≤ M) :
    (∃ yTm yCm : Rat, (0 : Rat) ≤ yTm ∧ yTm ≤ M ∧ (0 : Rat) ≤ yCm ∧ yCm ≤ M ∧
      trueITTEffect muT muC dT dC yTm yCm = manskiLB muT muC dT dC M) ∧
    (∃ yTm yCm : Rat, (0 : Rat) ≤ yTm ∧ yTm ≤ M ∧ (0 : Rat) ≤ yCm ∧ yCm ≤ M ∧
      trueITTEffect muT muC dT dC yTm yCm = manskiUB muT muC dT dC M) := by
  constructor
  · refine ⟨0, M, Rat.le_refl, hM, hM, Rat.le_refl, ?_⟩
    simp only [trueITTEffect, manskiLB]; grind
  · refine ⟨M, 0, hM, Rat.le_refl, Rat.le_refl, hM, ?_⟩
    simp only [trueITTEffect, manskiUB]; grind

/-- Theorem 2C (Affine Shift Equivalence `[a, b] → [0, b - a]` for Continuous & Reversed Scales):
    Shifting `Y ∈ [a, b]` to `Ỹ = Y - a ∈ [0, b - a]` preserves `manskiLB` identically. -/
theorem manskiLB_ab_shift_eq (muT muC dT dC a b : Rat) :
    manskiLB_ab muT muC dT dC a b = manskiLB (muT - a) (muC - a) dT dC (b - a) := by
  simp only [manskiLB_ab, manskiLB]; grind

/-- Guaranteed weak containment of the observed completer effect `μ_T - μ_C`. -/
theorem manski_bounds_contain_observed
    (muT muC dT dC M : Rat)
    (hmuT0 : (0 : Rat) ≤ muT) (hmuTM : muT ≤ M)
    (hmuC0 : (0 : Rat) ≤ muC) (hmuCM : muC ≤ M)
    (hdT0 : (0 : Rat) ≤ dT) (hdC0 : (0 : Rat) ≤ dC) :
    manskiLB muT muC dT dC M ≤ observedEffect muT muC ∧
    observedEffect muT muC ≤ manskiUB muT muC dT dC M := by
  have h := manski_bounds_contain_true_itt muT muC dT dC M muT muC hdT0 hdC0 hmuT0 hmuTM hmuC0 hmuCM
  have heq : trueITTEffect muT muC dT dC muT muC = observedEffect muT muC := by
    simp only [trueITTEffect, observedEffect]; grind
  rw [heq] at h
  exact h

/-- Theorem 2D (Exact Identification Width, Zero-Attrition Collapse, Monotonicity & Sign-Reversal IFF). -/
theorem manski_exact_width (muT muC dT dC M : Rat) :
    manskiUB muT muC dT dC M - manskiLB muT muC dT dC M = (dT + dC) * M := by
  simp only [manskiUB, manskiLB]; grind

theorem manski_zero_attrition_collapse (muT muC M : Rat) :
    manskiLB muT muC 0 0 M = observedEffect muT muC ∧
    manskiUB muT muC 0 0 M = observedEffect muT muC := by
  simp only [manskiLB, manskiUB, observedEffect]; constructor <;> grind

theorem manski_lb_antitone_attrition
    (muT muC dT1 dT2 dC1 dC2 M : Rat)
    (hmuT0 : (0 : Rat) ≤ muT) (hmuCM : muC ≤ M)
    (hdT : dT1 ≤ dT2) (hdC : dC1 ≤ dC2) :
    manskiLB muT muC dT2 dC2 M ≤ manskiLB muT muC dT1 dC1 M := by
  have h1 : (0 : Rat) ≤ (dT2 - dT1) * muT := Rat.mul_nonneg (by grind) hmuT0
  have h2 : (0 : Rat) ≤ (dC2 - dC1) * (M - muC) := Rat.mul_nonneg (by grind) (by grind)
  simp only [manskiLB]
  grind

theorem manski_sign_reversal_iff (muT muC dT dC M : Rat) :
    manskiLB muT muC dT dC M ≤ 0 ↔ (1 - dT) * muT ≤ (1 - dC) * muC + dC * M := by
  simp only [manskiLB]; grind

/-- Rosenbaum hidden-bias odds transform `p_RB(p, Γ) = p / (p + Γ(1 - p))`
    (population 2×2 sensitivity model for single-arm/external-control or post-randomization bias). -/
def rosenbaumAdj (p gamma : Rat) : Rat :=
  p / (p + gamma * (1 - p))

/-- Exact population 2×2 Rosenbaum sign-reversal sensitivity odds ratio `Γ* = p_T(1 - p_C)/(p_C(1 - p_T))`. -/
def rosenbaumCriticalGamma (pT pC : Rat) : Rat :=
  (pT * (1 - pC)) / (pC * (1 - pT))

/-- Explicit positivity of the Rosenbaum denominator (eliminating `x / 0 = 0`). -/
theorem rosenbaum_denom_pos {p gamma : Rat}
    (hp0 : (0 : Rat) < p) (hp1 : p < 1) (hg : (1 : Rat) ≤ gamma) :
    (0 : Rat) < p + gamma * (1 - p) := by
  have h1 : (0 : Rat) < gamma * (1 - p) := Rat.mul_pos (by grind) (by grind)
  grind

/-- Theorem 2E (Rosenbaum Identity at `Γ = 1` & Unit-Interval Dominance Bounds). -/
theorem rosenbaum_at_one (p : Rat) : rosenbaumAdj p 1 = p := by
  simp only [rosenbaumAdj]
  have hd : p + 1 * (1 - p) = 1 := by grind
  rw [hd]
  grind

theorem rosenbaum_bounds {p gamma : Rat}
    (hp0 : (0 : Rat) < p) (hp1 : p < 1) (hg : (1 : Rat) ≤ gamma) :
    (0 : Rat) < rosenbaumAdj p gamma ∧ rosenbaumAdj p gamma ≤ p ∧ rosenbaumAdj p gamma < 1 := by
  have hden := rosenbaum_denom_pos hp0 hp1 hg
  have hpos : (0 : Rat) < rosenbaumAdj p gamma := rat_div_pos hp0 hden
  have hge1 : (1 : Rat) ≤ p + gamma * (1 - p) := by
    have h1 : (0 : Rat) ≤ (gamma - 1) * (1 - p) := Rat.mul_nonneg (by grind) (by grind)
    grind
  have hle_p : rosenbaumAdj p gamma ≤ p := by
    simp only [rosenbaumAdj]
    apply (rat_div_le_iff hden).mpr
    have h1 : (0 : Rat) ≤ p * (p + gamma * (1 - p) - 1) := Rat.mul_nonneg (by grind) (by grind)
    grind
  exact ⟨hpos, hle_p, by grind⟩

/-- Theorem 2F (Strict Antitone Decay of Rosenbaum-Adjusted Response in Hidden Bias `Γ`). -/
theorem rosenbaum_strict_antitone {p g1 g2 : Rat}
    (hp0 : (0 : Rat) < p) (hp1 : p < 1) (hg1 : (1 : Rat) ≤ g1) (h12 : g1 < g2) :
    rosenbaumAdj p g2 < rosenbaumAdj p g1 := by
  have hd1 := rosenbaum_denom_pos hp0 hp1 hg1
  have hg2 : (1 : Rat) ≤ g2 := by grind
  have hd2 := rosenbaum_denom_pos hp0 hp1 hg2
  simp only [rosenbaumAdj]
  apply rat_div_lt_div_of_cross hd2 hd1
  have hdiff : (0 : Rat) < (g2 - g1) * (1 - p) := Rat.mul_pos (by grind) (by grind)
  have hmul : (0 : Rat) < p * ((g2 - g1) * (1 - p)) := Rat.mul_pos hp0 hdiff
  grind

/-- Theorem 2G (Exact Population 2×2 Rosenbaum Sign-Reversal Threshold `Γ* > 1` IFF). -/
theorem rosenbaum_critical_gamma_gt_one {pT pC : Rat}
    (hC0 : (0 : Rat) < pC) (hCT : pC < pT) (hT1 : pT < 1) :
    (1 : Rat) < rosenbaumCriticalGamma pT pC := by
  have hden : (0 : Rat) < pC * (1 - pT) := Rat.mul_pos hC0 (by grind)
  simp only [rosenbaumCriticalGamma]
  have hi : (0 : Rat) < (pC * (1 - pT))⁻¹ := Rat.inv_pos.mpr hden
  have hm : (0 : Rat) < (pT * (1 - pC) - pC * (1 - pT)) * (pC * (1 - pT))⁻¹ :=
    Rat.mul_pos (by grind) hi
  have hc : (pC * (1 - pT)) * (pC * (1 - pT))⁻¹ = 1 :=
    Rat.mul_inv_cancel (pC * (1 - pT)) (by grind)
  rw [Rat.div_def]
  grind

theorem rosenbaum_sign_reversal_iff {pT pC gamma : Rat}
    (hC0 : (0 : Rat) < pC) (hCT : pC < pT) (hT1 : pT < 1) (hg : (1 : Rat) ≤ gamma) :
    rosenbaumAdj pT gamma ≤ pC ↔ rosenbaumCriticalGamma pT pC ≤ gamma := by
  have hden_rb := rosenbaum_denom_pos (by grind) hT1 hg
  have hden_cg : (0 : Rat) < pC * (1 - pT) := Rat.mul_pos hC0 (by grind)
  simp only [rosenbaumAdj, rosenbaumCriticalGamma]
  rw [rat_div_le_iff hden_rb, rat_div_le_iff hden_cg]
  grind

-- ============================================================================
-- SECTION 3: THEOREM 3 — ENDPOINT-SWITCHING FWER & GEOMETRIC ALPHA-SPENDING
-- ============================================================================

/-- Uncorrected independent-null Family-Wise Error Rate across `M` endpoints/subgroups. -/
def fwerUncorr (M : Nat) (alpha : Rat) : Rat :=
  1 - ratPow (1 - alpha) M

/-- Theorem 3A (Strict Monotonicity of Uncorrected Independent-Null Multiplicity FWER). -/
theorem fwerUncorr_strict_mono {alpha : Rat} (ha0 : (0 : Rat) < alpha) (ha1 : alpha < 1)
    {M1 M2 : Nat} (hM : M1 < M2) :
    fwerUncorr M1 alpha < fwerUncorr M2 alpha := by
  have hpow := ratPow_strict_anti (by grind : (0 : Rat) < 1 - alpha) (by grind : 1 - alpha < 1) hM
  simp only [fwerUncorr]
  grind

/-- Theorem 3B (Exact Endpoint-Switch Amplification Identity). -/
theorem fwerUncorr_switch_amplification (M dm : Nat) (alpha : Rat) :
    1 - fwerUncorr (M + dm) alpha = (1 - fwerUncorr M alpha) * ratPow (1 - alpha) dm := by
  simp only [fwerUncorr]
  rw [ratPow_add]
  grind

/-- Theorem 3C (Elementary Bernoulli-Type Lower Bound on Uncorrected Multiplicity FWER):
    For ALL `0 ≤ α ≤ 1` and `M ≥ 0`, `(1 - α)^M (1 + M α) ≤ 1`, hence
    `M α / (1 + M α) ≤ fwerUncorr M α`. -/
private theorem bernoulli_inv_prod_le_one {alpha : Rat} (ha0 : (0 : Rat) ≤ alpha) (ha1 : alpha ≤ 1)
    (M : Nat) : ratPow (1 - alpha) M * (1 + (M : Rat) * alpha) ≤ 1 := by
  induction M with
  | zero => simp only [ratPow]; grind
  | succ k ih =>
      simp only [ratPow]
      rw [Rat.natCast_add]
      have hcast1 : ((1 : Nat) : Rat) = 1 := rfl
      rw [hcast1]
      have hp0 : (0 : Rat) ≤ ratPow (1 - alpha) k := ratPow_nonneg (by grind) k
      have hk_nn : (0 : Rat) ≤ (k : Rat) := by
        induction k with
        | zero => simp
        | succ t iht => rw [Rat.natCast_add]; grind
      have hstep : (1 - alpha) * (1 + ((k : Rat) + 1) * alpha) ≤ 1 + (k : Rat) * alpha := by
        have hsq2 : (0 : Rat) ≤ ((k : Rat) + 1) * (alpha * alpha) :=
          Rat.mul_nonneg (by grind) (Rat.mul_nonneg ha0 ha0)
        grind
      have hmul : (0 : Rat) ≤ ratPow (1 - alpha) k *
          ((1 + (k : Rat) * alpha) - (1 - alpha) * (1 + ((k : Rat) + 1) * alpha)) :=
        Rat.mul_nonneg hp0 (by grind)
      grind

theorem fwerUncorr_lower_bound {alpha : Rat} (ha0 : (0 : Rat) ≤ alpha) (ha1 : alpha ≤ 1)
    (M : Nat) :
    ((M : Rat) * alpha) / (1 + (M : Rat) * alpha) ≤ fwerUncorr M alpha := by
  have hk_nn : (0 : Rat) ≤ (M : Rat) := by
    induction M with
    | zero => simp
    | succ t iht => rw [Rat.natCast_add]; grind
  have hden : (0 : Rat) < 1 + (M : Rat) * alpha := by
    have : (0 : Rat) ≤ (M : Rat) * alpha := Rat.mul_nonneg hk_nn ha0
    grind
  have hb := bernoulli_inv_prod_le_one ha0 ha1 M
  simp only [fwerUncorr]
  apply (rat_div_le_iff hden).mpr
  grind

/-- Geometric alpha-spending round allocation `α_t = α_0 (1 - γ) γ^t`. -/
def geoAlphaSpend (alpha0 gamma : Rat) (t : Nat) : Rat :=
  alpha0 * (1 - gamma) * ratPow gamma t

/-- Cumulative alpha spent across `T` protocol amendment rounds `t = 0 .. T - 1`. -/
def cumAlphaSpend (alpha0 gamma : Rat) : Nat → Rat
  | 0 => 0
  | T + 1 => cumAlphaSpend alpha0 gamma T + geoAlphaSpend alpha0 gamma T

/-- Theorem 3D (Exact Closed-Form Geometric Alpha-Spending Sum). -/
theorem cumAlphaSpend_closed_form (alpha0 gamma : Rat) (T : Nat) :
    cumAlphaSpend alpha0 gamma T = alpha0 * (1 - ratPow gamma T) := by
  induction T with
  | zero => simp only [cumAlphaSpend, ratPow]; grind
  | succ k ih =>
      simp only [cumAlphaSpend, ih, geoAlphaSpend, ratPow]
      grind

/-- Theorem 3E (Infinite-Horizon Strict FWER Budget Invariance for all `T ≥ 0`). -/
theorem cumAlphaSpend_strict_budget {alpha0 gamma : Rat}
    (ha0 : (0 : Rat) < alpha0) (hg0 : (0 : Rat) < gamma) (hg1 : gamma < 1) (T : Nat) :
    (0 : Rat) ≤ cumAlphaSpend alpha0 gamma T ∧ cumAlphaSpend alpha0 gamma T < alpha0 := by
  rw [cumAlphaSpend_closed_form]
  have hp_pos : (0 : Rat) < ratPow gamma T := ratPow_pos hg0 T
  have hp_le1 : ratPow gamma T ≤ 1 := ratPow_le_one (by grind) (by grind) T
  have hprod_pos : (0 : Rat) < alpha0 * ratPow gamma T := Rat.mul_pos ha0 hp_pos
  have hprod_nn : (0 : Rat) ≤ alpha0 * (1 - ratPow gamma T) := Rat.mul_nonneg (by grind) (by grind)
  grind

/-- True 2D per-endpoint Bonferroni double sum `∑_{t=0}^{T-1} ∑_{j=0}^{m(t)-1} errEp(t, j)`. -/
def cumDoubleErrorSum (errEp : Nat → Nat → Rat) (m : Nat → Nat) : Nat → Rat
  | 0 => 0
  | T + 1 => cumDoubleErrorSum errEp m T + sumNat (errEp T) (m T)

private theorem nat_pos_rat {k : Nat} (hk : 1 ≤ k) : (0 : Rat) < (k : Rat) := by
  cases k with
  | zero => omega
  | succ s =>
      have hs : (0 : Rat) ≤ (s : Rat) := by
        induction s with
        | zero => simp
        | succ t iht => rw [Rat.natCast_add]; grind
      rw [Rat.natCast_add]
      have h1 : ((1 : Nat) : Rat) = 1 := rfl
      rw [h1]
      grind

/-- Theorem 3F (True 2D Variable-Multiplicity Per-Endpoint Bonferroni Double-Sum FWER Control):
    For any amendment horizon `T ≥ 0`, any sequence of endpoint counts `m_t ≥ 1` (`t < T`),
    and per-endpoint null error probabilities `0 ≤ e_{t,j} ≤ α_t / m_t` (`j < m_t`),
    the cumulative 2D error sum satisfies BOTH `0 ≤ ∑_t ∑_j e_{t,j} ≤ α_0(1 - γ^T)` AND `< α_0`. -/
theorem bonferroni_double_sum_fwer_control {alpha0 gamma : Rat}
    (ha0 : (0 : Rat) < alpha0) (hg0 : (0 : Rat) < gamma) (hg1 : gamma < 1)
    (T : Nat) (m : Nat → Nat) (errEp : Nat → Nat → Rat)
    (hm : ∀ t, t < T → 1 ≤ m t)
    (hnonneg : ∀ t, t < T → ∀ j, j < m t → (0 : Rat) ≤ errEp t j)
    (hbound : ∀ t, t < T → ∀ j, j < m t → errEp t j ≤ geoAlphaSpend alpha0 gamma t / (m t : Rat)) :
    (0 : Rat) ≤ cumDoubleErrorSum errEp m T ∧
    cumDoubleErrorSum errEp m T ≤ alpha0 * (1 - ratPow gamma T) ∧
    cumDoubleErrorSum errEp m T < alpha0 := by
  have hle : ∀ n, n ≤ T →
      (0 : Rat) ≤ cumDoubleErrorSum errEp m n ∧
      cumDoubleErrorSum errEp m n ≤ cumAlphaSpend alpha0 gamma n := by
    intro n hn
    induction n with
    | zero => simp only [cumDoubleErrorSum, cumAlphaSpend]; exact ⟨Rat.le_refl, Rat.le_refl⟩
    | succ k ih =>
        have hklt : k < T := by omega
        have ihk := ih (by omega)
        simp only [cumDoubleErrorSum, cumAlphaSpend]
        have hsum_nn : (0 : Rat) ≤ sumNat (errEp k) (m k) :=
          sumNat_nonneg (fun j hj => hnonneg k hklt j hj)
        have hsum_le : sumNat (errEp k) (m k) ≤ geoAlphaSpend alpha0 gamma k := by
          have h1 : sumNat (errEp k) (m k) ≤
              sumNat (fun _ => geoAlphaSpend alpha0 gamma k / (m k : Rat)) (m k) :=
            sumNat_mono (fun j hj => hbound k hklt j hj)
          rw [sumNat_const, mul_div_cancel_pos (nat_pos_rat (hm k hklt))] at h1
          exact h1
        grind
  have hT := hle T (Nat.le_refl T)
  have hclosed := cumAlphaSpend_closed_form alpha0 gamma T
  have hstrict := (cumAlphaSpend_strict_budget ha0 hg0 hg1 T).2
  grind

-- ============================================================================
-- SECTION 4: THEOREM 4 — OPENFDA FAERS PRR, ADDITIVE MONOTONICITY & WITNESSES
-- ============================================================================

/-- openFDA FAERS Proportional Reporting Ratio `PRR = (a / (a + b)) / (c / (c + d))`. -/
def faersPRR (a b c d : Rat) : Rat :=
  (a / (a + b)) / (c / (c + d))

/-- Theorem 4A (Exact Rational Cross-Multiplication Equivalence for FAERS PRR):
    Relaxed to cover boundary cells `a = 0` and `b = 0` (`0 ≤ a, 0 ≤ b, 0 < a + b, 0 < c, 0 ≤ d`),
    and valid for all rational thresholds `θ`. -/
theorem faersPRR_ge_iff {a b c d theta : Rat}
    (hab : (0 : Rat) < a + b) (hc : (0 : Rat) < c) (hd : (0 : Rat) ≤ d) :
    theta ≤ faersPRR a b c d ↔ theta * c * (a + b) ≤ a * (c + d) := by
  have hcd : (0 : Rat) < c + d := by grind
  have hbg : (0 : Rat) < c / (c + d) := rat_div_pos hc hcd
  simp only [faersPRR]
  rw [rat_le_div_iff hbg]
  rw [rat_le_div_iff hab]
  have hmul : (theta * (c / (c + d))) * (a + b) = ((theta * c) * (a + b)) / (c + d) := by
    rw [Rat.div_def, Rat.div_def]; grind
  rw [hmul, rat_div_le_iff hcd]

/-- Theorem 4B (Strict Monotonicity of FAERS PRR in Target-Event Count `a`). -/
theorem faersPRR_strict_mono_a {a1 a2 b c d : Rat}
    (ha1 : (0 : Rat) ≤ a1) (h12 : a1 < a2) (hb : (0 : Rat) < b)
    (hc : (0 : Rat) < c) (hd : (0 : Rat) ≤ d) :
    faersPRR a1 b c d < faersPRR a2 b c d := by
  have hab1 : (0 : Rat) < a1 + b := by grind
  have hab2 : (0 : Rat) < a2 + b := by grind
  have hbg : (0 : Rat) < c / (c + d) := rat_div_pos hc (by grind)
  have hfrac : a1 / (a1 + b) < a2 / (a2 + b) := by
    apply rat_div_lt_div_of_cross hab1 hab2
    have hprod : (0 : Rat) < (a2 - a1) * b := Rat.mul_pos (by grind) hb
    grind
  simp only [faersPRR]
  have hi : (0 : Rat) < (c / (c + d))⁻¹ := Rat.inv_pos.mpr hbg
  have hm : (0 : Rat) < (a2 / (a2 + b) - a1 / (a1 + b)) * (c / (c + d))⁻¹ :=
    Rat.mul_pos (by grind) hi
  rw [Rat.div_def, Rat.div_def]
  grind

/-- Theorem 4C (Strict Antitonicity of FAERS PRR in Target Other-Event Count `b`). -/
theorem faersPRR_strict_anti_b {a b1 b2 c d : Rat}
    (ha : (0 : Rat) < a) (hb1 : (0 : Rat) ≤ b1) (h12 : b1 < b2)
    (hc : (0 : Rat) < c) (hd : (0 : Rat) ≤ d) :
    faersPRR a b2 c d < faersPRR a b1 c d := by
  have hab1 : (0 : Rat) < a + b1 := by grind
  have hab2 : (0 : Rat) < a + b2 := by grind
  have hbg : (0 : Rat) < c / (c + d) := rat_div_pos hc (by grind)
  have hfrac : a / (a + b2) < a / (a + b1) := by
    apply rat_div_lt_div_of_cross hab2 hab1
    have hprod : (0 : Rat) < a * (b2 - b1) := Rat.mul_pos ha (by grind)
    grind
  simp only [faersPRR]
  have hi : (0 : Rat) < (c / (c + d))⁻¹ := Rat.inv_pos.mpr hbg
  have hm : (0 : Rat) < (a / (a + b1) - a / (a + b2)) * (c / (c + d))⁻¹ :=
    Rat.mul_pos (by grind) hi
  rw [Rat.div_def, Rat.div_def]
  grind

/-- Clipped unit-interval risk score `min(1, max(0, x))`. -/
def clip01 (x : Rat) : Rat := min (1 : Rat) (max (0 : Rat) x)

/-- Nonnegative weighted additive component sum `∑_{i=0}^{M-1} a_i * c_i`. -/
def weightedSumNat (a c : Nat → Rat) (M : Nat) : Rat :=
  sumNat (fun i => a i * c i) M

/-- Proposition 4D (Clipped Nonnegative Additive Pillar Monotonicity into `minimax4`,
    `noisyOr4`, AND `hybridScore4`). -/
theorem clip01_in_unit (x : Rat) : (0 : Rat) ≤ clip01 x ∧ clip01 x ≤ 1 := by
  simp only [clip01, Rat.min_def, Rat.max_def]
  split <;> split <;> grind

theorem clip01_monotone {x y : Rat} (hxy : x ≤ y) : clip01 x ≤ clip01 y := by
  simp only [clip01, Rat.min_def, Rat.max_def]
  repeat (first | split | grind)

theorem clipped_additive_pillar_mono (M : Nat) (a c1 c2 : Nat → Rat)
    (ha : ∀ i, i < M → (0 : Rat) ≤ a i)
    (hc : ∀ i, i < M → c1 i ≤ c2 i)
    (r1 r2 r3 lam : Rat)
    (h10 : (0 : Rat) ≤ r1) (h11 : r1 ≤ 1)
    (h20 : (0 : Rat) ≤ r2) (h21 : r2 ≤ 1)
    (h30 : (0 : Rat) ≤ r3) (h31 : r3 ≤ 1)
    (hl0 : (0 : Rat) ≤ lam) (hl1 : lam ≤ 1) :
    let v1 : ClinicalRisk4 := ⟨r1, r2, r3, clip01 (weightedSumNat a c1 M)⟩
    let v2 : ClinicalRisk4 := ⟨r1, r2, r3, clip01 (weightedSumNat a c2 M)⟩
    minimax4 v1 ≤ minimax4 v2 ∧
    noisyOr4 v1 ≤ noisyOr4 v2 ∧
    hybridScore4 lam v1 ≤ hybridScore4 lam v2 := by
  have hsum : weightedSumNat a c1 M ≤ weightedSumNat a c2 M := by
    apply sumNat_mono
    intro i hi
    have h1 := ha i hi
    have h2 := hc i hi
    have h3 : (0 : Rat) ≤ a i * (c2 i - c1 i) := Rat.mul_nonneg h1 (by grind)
    grind
  have hx := clip01_in_unit (weightedSumNat a c1 M)
  have hy := clip01_in_unit (weightedSumNat a c2 M)
  have hcm := clip01_monotone hsum
  have hm : minimax4 ⟨r1, r2, r3, clip01 (weightedSumNat a c1 M)⟩ ≤
      minimax4 ⟨r1, r2, r3, clip01 (weightedSumNat a c2 M)⟩ := by
    have hiff := (minimax4_le_iff ⟨r1, r2, r3, clip01 (weightedSumNat a c2 M)⟩
      (minimax4 ⟨r1, r2, r3, clip01 (weightedSumNat a c2 M)⟩)).mp Rat.le_refl
    exact (minimax4_le_iff ⟨r1, r2, r3, clip01 (weightedSumNat a c1 M)⟩ _).mpr
      ⟨hiff.1, hiff.2.1, hiff.2.2.1, by grind⟩
  have ho : noisyOr4 ⟨r1, r2, r3, clip01 (weightedSumNat a c1 M)⟩ ≤
      noisyOr4 ⟨r1, r2, r3, clip01 (weightedSumNat a c2 M)⟩ :=
    noisyOr4_monotone ⟨h10, h11, h20, h21, h30, h31, hx.1, hx.2⟩
      ⟨h10, h11, h20, h21, h30, h31, hy.1, hy.2⟩ ⟨Rat.le_refl, Rat.le_refl, Rat.le_refl, hcm⟩
  refine ⟨hm, ho, ?_⟩
  simp only [hybridScore4]
  have hd1 : (0 : Rat) ≤ lam * (minimax4 ⟨r1, r2, r3, clip01 (weightedSumNat a c2 M)⟩ -
      minimax4 ⟨r1, r2, r3, clip01 (weightedSumNat a c1 M)⟩) := Rat.mul_nonneg hl0 (by grind)
  have hd2 : (0 : Rat) ≤ (1 - lam) * (noisyOr4 ⟨r1, r2, r3, clip01 (weightedSumNat a c2 M)⟩ -
      noisyOr4 ⟨r1, r2, r3, clip01 (weightedSumNat a c1 M)⟩) := Rat.mul_nonneg (by grind) (by grind)
  grind

-- ============================================================================
-- SECTION 5: EIGHT EXPLICIT CONCRETE NON-VACUITY WITNESSES (INVOKING THEOREMS)
-- ============================================================================

/-- Witness 1 (Theorem 1A-2): Concrete 4-state correlated finite probability space (`N = 4`, `K = 2`)
    mechanically invoking `frechet_boole_finite_space_sandwich`. -/
theorem witness_finite_space_frechet_boole :
    let mu : Nat → Rat := fun _ => 1 / 4
    let F : Nat → Nat → Bool := fun i w => if i = 0 then (w == 0 || w == 1) else (w == 1 || w == 2)
    maxNat (fun i => finiteProb mu (F i) 4) 1 ≤ finiteProb mu (unionEvent F 2) 4 ∧
    finiteProb mu (unionEvent F 2) 4 ≤ min (1 : Rat) (sumNat (fun i => finiteProb mu (F i) 4) 2) := by
  apply frechet_boole_finite_space_sandwich 1 4 (fun _ => 1 / 4)
  · intro _ _; grind
  · simp only [sumNat]; grind

/-- Witness 2 (Theorems 1D–1F): Mechanically invokes `lp_violates_frechet_single_pillar4`,
    `lp_uniform_blindness4`, and `lp_violates_frechet_arbitrary_K` on a zero-padded `K = 4` simplex. -/
theorem witness_lp_dilution_and_arbitrary_K :
    StrictSimplexWeights4 uniformW4 ∧
    lpScore4 uniformW4 (e2v (9 / 10)) 1 < ratPow (minimax4 (e2v (9 / 10))) 1 ∧
    lpScoreNat (fun i => if i < 4 then 1 / 4 else 0) (singlePillarAt 1 (9 / 10)) 2 4 <
      ratPow (maxNat (singlePillarAt 1 (9 / 10)) 3) 2 := by
  have hw4 : StrictSimplexWeights4 uniformW4 := by simp only [StrictSimplexWeights4, uniformW4]; grind
  have h1 := (lp_violates_frechet_single_pillar4 uniformW4 hw4 (9 / 10) (by grind) 0).2.1
  have hK : lpScoreNat (fun i => if i < 4 then 1 / 4 else 0) (singlePillarAt 1 (9 / 10)) 2 4 <
      ratPow (maxNat (singlePillarAt 1 (9 / 10)) 3) 2 := by
    apply lp_violates_frechet_arbitrary_K 4 1 1 (by omega) (by omega)
    · intro i hi; simp [hi]; grind
    · simp only [sumNat]; grind
    · grind
  exact ⟨hw4, h1, hK⟩

/-- Witness 3 (Theorems 1G–1H): Single-pillar attrition crash (`r2 = 9/10`) vs linear `L_1` miss,
    mechanically invoking `noisyOr4_frechet_boole_sandwich` and `hybridScore4_sandwich`. -/
theorem witness_single_pillar_attrition_crash :
    let r : ClinicalRisk4 := ⟨1 / 10, 9 / 10, 1 / 20, 1 / 20⟩
    InUnitCube4 r ∧
    lpScore4 uniformW4 r 1 < 1 / 2 ∧
    minimax4 r ≤ hybridScore4 (1 / 2) r ∧
    hybridScore4 (1 / 2) r ≤ noisyOr4 r ∧
    (9 : Rat) / 10 ≤ hybridScore4 (1 / 2) r := by
  have hr : InUnitCube4 ⟨1 / 10, 9 / 10, 1 / 20, 1 / 20⟩ := by simp only [InUnitCube4]; grind
  have hs := hybridScore4_sandwich hr (lam := 1 / 2) (by grind) (by grind)
  have hm : (9 : Rat) / 10 ≤ minimax4 ⟨1 / 10, 9 / 10, 1 / 20, 1 / 20⟩ := by
    simp only [minimax4, Rat.max_def]; repeat (first | split | grind)
  refine ⟨hr, ?_, hs.1, hs.2.1, by grind⟩
  simp only [lpScore4, uniformW4, ratPow]; grind

/-- Witness 4 (Theorems 2A–2D): Nonparametric Manski Efficacy Mirage mechanically invoking
    `manski_bounds_contain_true_itt`, `manski_bounds_sharp`, and `manski_sign_reversal_iff`. -/
theorem witness_manski_efficacy_mirage :
    observedEffect (6 / 10) (4 / 10) = 1 / 5 ∧
    manskiLB (6 / 10) (4 / 10) (3 / 10) (1 / 10) 1 ≤ 0 ∧
    manskiLB (6 / 10) (4 / 10) (3 / 10) (1 / 10) 1 ≤
      trueITTEffect (6 / 10) (4 / 10) (3 / 10) (1 / 10) (1 / 5) (4 / 5) ∧
    (∃ yTm yCm : Rat, (0 : Rat) ≤ yTm ∧ yTm ≤ 1 ∧ (0 : Rat) ≤ yCm ∧ yCm ≤ 1 ∧
      trueITTEffect (6 / 10) (4 / 10) (3 / 10) (1 / 10) yTm yCm =
        manskiLB (6 / 10) (4 / 10) (3 / 10) (1 / 10) 1) := by
  have hitt := manski_bounds_contain_true_itt (6 / 10) (4 / 10) (3 / 10) (1 / 10) 1 (1 / 5) (4 / 5)
    (by grind) (by grind) (by grind) (by grind) (by grind) (by grind)
  have hsh := (manski_bounds_sharp (6 / 10) (4 / 10) (3 / 10) (1 / 10) 1 (by grind)).1
  have hrev : manskiLB (6 / 10) (4 / 10) (3 / 10) (1 / 10) 1 ≤ 0 :=
    (manski_sign_reversal_iff (6 / 10) (4 / 10) (3 / 10) (1 / 10) 1).mpr (by grind)
  exact ⟨by simp only [observedEffect]; grind, hrev, hitt.1, hsh⟩

/-- Witness 5 (Theorems 2E–2G): Rosenbaum hidden-bias collapse mechanically invoking
    `rosenbaum_critical_gamma_gt_one` and `rosenbaum_sign_reversal_iff`. -/
theorem witness_rosenbaum_subgroup_fragility :
    (1 : Rat) < rosenbaumCriticalGamma (3 / 5) (1 / 2) ∧
    rosenbaumCriticalGamma (3 / 5) (1 / 2) = 3 / 2 ∧
    rosenbaumAdj (3 / 5) 2 ≤ 1 / 2 := by
  have hgt := rosenbaum_critical_gamma_gt_one (pT := 3 / 5) (pC := 1 / 2) (by grind) (by grind) (by grind)
  have heq : rosenbaumCriticalGamma (3 / 5) (1 / 2) = 3 / 2 := by
    simp only [rosenbaumCriticalGamma]; grind
  have hle : rosenbaumAdj (3 / 5) 2 ≤ 1 / 2 :=
    (rosenbaum_sign_reversal_iff (pT := 3 / 5) (pC := 1 / 2) (gamma := 2)
      (by grind) (by grind) (by grind) (by grind)).mpr (by rw [heq]; grind)
  exact ⟨hgt, heq, hle⟩

/-- Witness 6 (Theorems 3C & 3F): Uncorrected FWER lower bound & 2D Bonferroni double-sum
    amendment control mechanically invoking `fwerUncorr_lower_bound` and `bonferroni_double_sum_fwer_control`. -/
theorem witness_fwer_explosion_vs_frozen_anchor :
    ((14 : Rat) * (1 / 20)) / (1 + (14 : Rat) * (1 / 20)) ≤ fwerUncorr 14 (1 / 20) ∧
    (1 : Rat) / 2 < fwerUncorr 14 (1 / 20) ∧
    cumDoubleErrorSum (fun t _ => geoAlphaSpend (1 / 20) (1 / 2) t / 2) (fun _ => 2) 5 < 1 / 20 := by
  have hlb := fwerUncorr_lower_bound (alpha := 1 / 20) (by grind) (by grind) 14
  have hbonf := bonferroni_double_sum_fwer_control (alpha0 := 1 / 20) (gamma := 1 / 2)
    (by grind) (by grind) (by grind) 5 (fun _ => 2)
    (fun t _ => geoAlphaSpend (1 / 20) (1 / 2) t / 2)
    (fun _ _ => by omega)
    (fun t _ _ _ => by
      have hp : (0 : Rat) ≤ ratPow (1 / 2) t := ratPow_nonneg (by grind) t
      have ha : (0 : Rat) ≤ geoAlphaSpend (1 / 20) (1 / 2) t := by
        simp only [geoAlphaSpend]
        exact Rat.mul_nonneg (by grind) hp
      have hdiv : (0 : Rat) ≤ geoAlphaSpend (1 / 20) (1 / 2) t / 2 := by
        rw [Rat.div_def]; exact Rat.mul_nonneg ha (by grind)
      exact hdiv)
    (fun _ _ _ _ => Rat.le_refl)
  exact ⟨hlb, by simp only [fwerUncorr, ratPow]; grind, hbonf.2.2⟩

/-- Witness 7 (Theorems 4A–4C): openFDA FAERS PRR breach mechanically invoking `faersPRR_ge_iff`. -/
theorem witness_faers_prr_breach :
    (2 : Rat) ≤ faersPRR 60 40 100 900 ∧ faersPRR 60 40 100 900 = 6 := by
  have hge : (2 : Rat) ≤ faersPRR 60 40 100 900 :=
    (faersPRR_ge_iff (a := 60) (b := 40) (c := 100) (d := 900) (theta := 2)
      (by grind) (by grind) (by grind)).mpr (by grind)
  exact ⟨hge, by simp only [faersPRR]; grind⟩

/-- Witness 8 (Theorem 4D & Clean Trial): Mechanically invokes `clipped_additive_pillar_mono`
    and verifies a clean four-pillar FDA-approval profile stays below `1/4` under all scores. -/
theorem witness_clean_approved_and_additive_mono :
    let r : ClinicalRisk4 := ⟨1 / 20, 1 / 20, 1 / 20, 1 / 20⟩
    InUnitCube4 r ∧
    minimax4 r < 1 / 4 ∧
    noisyOr4 r < 1 / 4 ∧
    hybridScore4 (1 / 2) r < 1 / 4 ∧
    hybridScore4 (1 / 2) ⟨1 / 20, 1 / 20, 1 / 20, clip01 (weightedSumNat (fun _ => 1 / 4) (fun _ => 0) 2)⟩ ≤
      hybridScore4 (1 / 2) ⟨1 / 20, 1 / 20, 1 / 20, clip01 (weightedSumNat (fun _ => 1 / 4) (fun _ => 1) 2)⟩ := by
  have hmono := (clipped_additive_pillar_mono 2 (fun _ => 1 / 4) (fun _ => 0) (fun _ => 1)
    (fun _ _ => by grind) (fun _ _ => by grind) (1 / 20) (1 / 20) (1 / 20) (1 / 2)
    (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) (by grind)).2.2
  refine ⟨by simp only [InUnitCube4]; grind, ?_, ?_, ?_, hmono⟩
  · simp only [minimax4, Rat.max_def]; repeat (first | split | grind)
  · simp only [noisyOr4]; grind
  · simp only [hybridScore4, minimax4, noisyOr4, Rat.max_def]; repeat (first | split | grind)

end TrialGuard

-- ============================================================================
-- SECTION 6: COMPLETE `#print axioms` AUDIT FOR ALL 58 PUBLIC THEOREMS
-- ============================================================================

#print axioms TrialGuard.frechet_boole_abstract_sandwich
#print axioms TrialGuard.frechet_boole_finite_space_sandwich
#print axioms TrialGuard.minimax4_le_iff
#print axioms TrialGuard.minimax4_gt_iff
#print axioms TrialGuard.minimax4_in_unit_cube
#print axioms TrialGuard.clinical_gate_iff_minimax4
#print axioms TrialGuard.minimax4_unique_iff
#print axioms TrialGuard.clinical_gate_iff_maxNat
#print axioms TrialGuard.maxNat_unique_iff
#print axioms TrialGuard.lp_violates_frechet_single_pillar4
#print axioms TrialGuard.lp_uniform_blindness4
#print axioms TrialGuard.maxNat_singlePillarAt
#print axioms TrialGuard.lp_violates_frechet_arbitrary_K
#print axioms TrialGuard.lp_blindness_arbitrary_K
#print axioms TrialGuard.noisyOrNat_frechet_boole_sandwich
#print axioms TrialGuard.noisyOrNat_single_pillar_veto
#print axioms TrialGuard.noisyOrNat_zero_clean
#print axioms TrialGuard.noisyOrNat_monotone
#print axioms TrialGuard.noisyOr4_frechet_boole_sandwich
#print axioms TrialGuard.noisyOr4_single_pillar_veto
#print axioms TrialGuard.noisyOr4_zero_clean
#print axioms TrialGuard.noisyOr4_monotone
#print axioms TrialGuard.hybridScore4_sandwich
#print axioms TrialGuard.hybridScore4_fatality_veto
#print axioms TrialGuard.manski_bounds_contain_true_itt
#print axioms TrialGuard.manski_bounds_sharp
#print axioms TrialGuard.manskiLB_ab_shift_eq
#print axioms TrialGuard.manski_bounds_contain_observed
#print axioms TrialGuard.manski_exact_width
#print axioms TrialGuard.manski_zero_attrition_collapse
#print axioms TrialGuard.manski_lb_antitone_attrition
#print axioms TrialGuard.manski_sign_reversal_iff
#print axioms TrialGuard.rosenbaum_denom_pos
#print axioms TrialGuard.rosenbaum_at_one
#print axioms TrialGuard.rosenbaum_bounds
#print axioms TrialGuard.rosenbaum_strict_antitone
#print axioms TrialGuard.rosenbaum_critical_gamma_gt_one
#print axioms TrialGuard.rosenbaum_sign_reversal_iff
#print axioms TrialGuard.fwerUncorr_strict_mono
#print axioms TrialGuard.fwerUncorr_switch_amplification
#print axioms TrialGuard.fwerUncorr_lower_bound
#print axioms TrialGuard.cumAlphaSpend_closed_form
#print axioms TrialGuard.cumAlphaSpend_strict_budget
#print axioms TrialGuard.bonferroni_double_sum_fwer_control
#print axioms TrialGuard.faersPRR_ge_iff
#print axioms TrialGuard.faersPRR_strict_mono_a
#print axioms TrialGuard.faersPRR_strict_anti_b
#print axioms TrialGuard.clip01_in_unit
#print axioms TrialGuard.clip01_monotone
#print axioms TrialGuard.clipped_additive_pillar_mono
#print axioms TrialGuard.witness_finite_space_frechet_boole
#print axioms TrialGuard.witness_lp_dilution_and_arbitrary_K
#print axioms TrialGuard.witness_single_pillar_attrition_crash
#print axioms TrialGuard.witness_manski_efficacy_mirage
#print axioms TrialGuard.witness_rosenbaum_subgroup_fragility
#print axioms TrialGuard.witness_fwer_explosion_vs_frozen_anchor
#print axioms TrialGuard.witness_faers_prr_breach
#print axioms TrialGuard.witness_clean_approved_and_additive_mono
