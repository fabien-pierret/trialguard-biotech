# TrialGuard — Mathematical Theory & 3-Layer Epistemic Architecture (Post-Audit v2)

> **Author:** Fabien Pierret (*Independent Researcher*, ORCID `0009-0001-1223-2170`)  
> **Project:** Projet D — *Biotech Crash Radar / Clinical Trial $\mathrm{SIPS}_\infty$ Auditor* (`trialguard`)  
> **Date:** November 27, 2026  
> **Epistemic Hygiene:** 100% nonparametric partial identification, ordered-field algebra, minimax risk theory, sequential FWER control, empirical-Bayes pharmacovigilance, and deterministic cheminformatics. **Zero quantum woo.** Strict 3-layer separation between machine-checked Lean 4 theorems (Layer 1), analytical statistical/molecular bridge mappings (Layer 2), and empirical retrospective Nasdaq biotech validation (Layer 3).

---

## 1. The Clinical Conjunctive Survival Problem

A Phase II/III clinical trial is not an additive average of four independent scores; it is a **conjunctive survival gate**. A trial fails—an event associated with large single-session equity drawdowns for single-asset Nasdaq biotechs (evaluated empirically in Layer 3)—if **any one** of four distinct clinical failure mechanisms triggers:

1. **Pillar 1 ($F_1$, Post-Selection & Endpoint Drift):** Primary outcome switching on ClinicalTrials.gov, unadjusted baseline subgroup dredging, or severe endpoint multiplicity inflating false-positive Phase II signals on a null drug.
2. **Pillar 2 ($F_2$, Attrition & Hidden-Bias Collapse):** Differential dropout $(d_T, d_C)$ wide enough that the nonparametric Manski Intent-to-Treat (ITT) lower bound crosses zero ($\Delta_{\mathrm{LB}} \le 0$), or hidden selection bias $\Gamma$ in external-control / single-arm / post-randomization subgroup claims exceeding the Rosenbaum sensitivity threshold $\Gamma^*$.
3. **Pillar 3 ($F_3$, Pharmacovigilance & Toxicity Hold):** Elevated Serious Adverse Event (SAE) burden in trial results or disproportionate organ/fatal adverse-event reporting (PRR) in openFDA FAERS for the drug or mechanistic class.
4. **Pillar 4 ($F_4$, Molecular & Target Liability):** Severe medicinal-chemistry attrition flags (PAINS/Brenk alerts, Pfizer 3/75 physicochemical toxicity zone $\mathrm{cLogP} > 3 \land \mathrm{TPSA} < 75\,\text{\AA}^2$, low QED/CNS-MPO, ChEMBL drug warnings) or weak human genetic/functional target support (including optional research-only AlphaGenome AVI Phred annotations).

Notice that these four mechanisms are **not orthogonal** in clinical biology—poor physicochemical properties (Pillar 4) often drive clinical toxicity (Pillar 3), which increases treatment-arm dropout (Pillar 2). Precisely because positive dependence places the true union failure probability $\mathbb{P}(\bigcup F_k)$ inside the interval $[S_\infty(r), R_{\mathrm{OR}}(r)]$, a mathematically faithful clinical crash score must respect the Fréchet–Boole probability sandwich rather than diluting single-pillar failures through weighted marginal averages.

Existing multimodal clinical trial predictors (`HINT`, `SPOT`, `TrialBench` baselines, `MEXA-CTP`, `MMCTOP`, `DeepImagine`, `SAE-Audit`) are black-box neural/GNN/MoE/LLM architectures operating in unconstrained latent embedding spaces—they provide **no structural Fréchet–minimax veto guarantee**, no formal nonparametric Manski–Rosenbaum attrition layer, and no machine-checked FWER audit. Moreover, any marginal-risk scorecard or probability-space ensemble combining calibrated pillar risks $r \in [0,1]^K$ via a finite-integer-$p$ weighted $L_p$ mean strictly violates Fréchet's lower bound on every single-pillar failure (Theorem 1D–1F below).

---

## 2. Layer 1 — Machine-Checked Algebraic Core (Lean 4.36.0, `0 sorry`)

All Layer 1 statements below are formally verified over exact rationals $\mathbb{Q}$ (transferring verbatim to any ordered field $\mathbb{R}$) and finite probability spaces in [`lean/TrialGuardCore.lean`](../lean/TrialGuardCore.lean) (`58` public theorems, `0 sorry`, `-DwarningAsError=true`, kernel-native `Lean.collectAxioms` audit confirming standard axioms `[propext, Classical.choice, Quot.sound]` ONLY).

### Exact 1-to-1 Theorem Correspondence Table (Paper ↔ Lean 4)

| Paper Label | Mathematical Result | Exact Lean 4 Theorem(s) in `TrialGuardCore.lean` |
| :---: | :--- | :--- |
| **Thm 1A** | Fréchet–Boole Sandwich (Abstract Subadditive & Concrete Finite Space) | `frechet_boole_abstract_sandwich`, `frechet_boole_finite_space_sandwich` |
| **Thm 1B** | `SIPS_∞` Minimax Gate Equivalence & Global Uniqueness IFF ($K=4$) | `clinical_gate_iff_minimax4`, `minimax4_unique_iff` |
| **Thm 1C** | Dimension-Free Minimax Gate Equivalence & Global Uniqueness IFF ($\forall K \ge 1$) | `clinical_gate_iff_maxNat`, `maxNat_unique_iff` |
| **Thm 1D–1E** | Strict Fréchet Violation & Threshold Blindness of Weighted $L_p$ ($K=4$, $p \in \mathbb{N}_+$) | `lp_violates_frechet_single_pillar4`, `lp_uniform_blindness4` |
| **Thm 1F** | Dimension-Free Universal $L_p$ Fréchet Violation & Blindness ($\forall K \ge 2$) | `maxNat_singlePillarAt`, `lp_violates_frechet_arbitrary_K`, `lp_blindness_arbitrary_K` |
| **Thm 1G** | Dimension-Free Conjunctive Noisy-OR Sandwich, Veto, Clean & Monotonicity ($\forall K \ge 1$) | `noisyOrNat_frechet_boole_sandwich`, `noisyOrNat_single_pillar_veto`, `noisyOrNat_zero_clean`, `noisyOrNat_monotone` |
| **Thm 1H** | Four-Pillar Noisy-OR & Hybrid Investor Score Sandwich / Fatality Veto | `noisyOr4_frechet_boole_sandwich`, `noisyOr4_single_pillar_veto`, `noisyOr4_zero_clean`, `noisyOr4_monotone`, `hybridScore4_sandwich`, `hybridScore4_fatality_veto` |
| **Thm 2A–2C** | Manski ITT Containment, Sharpness in $[0,M]$ ($M \ge 0$), Shift Invariance $[a,b]$ | `manski_bounds_contain_true_itt`, `manski_bounds_sharp`, `manskiLB_ab_shift_eq`, `manski_bounds_contain_observed` |
| **Thm 2D** | Exact Identification Width, Zero-Attrition Collapse, Antitonicity & Sign-Reversal IFF | `manski_exact_width`, `manski_zero_attrition_collapse`, `manski_lb_antitone_attrition`, `manski_sign_reversal_iff` |
| **Thm 2E–2G** | Rosenbaum Positive Denominator, Identity, Dominance Bounds, Antitonicity & $\Gamma^*$ IFF | `rosenbaum_denom_pos`, `rosenbaum_at_one`, `rosenbaum_bounds`, `rosenbaum_strict_antitone`, `rosenbaum_critical_gamma_gt_one`, `rosenbaum_sign_reversal_iff` |
| **Thm 3A–3C** | Uncorrected Independent-Null FWER Monotonicity, Amplification & Bernoulli Lower Bound | `fwerUncorr_strict_mono`, `fwerUncorr_switch_amplification`, `fwerUncorr_lower_bound` |
| **Thm 3D–3F** | Geometric Alpha-Spending Closed Form, Strict Budget ($T \ge 0$) & 2D Double-Sum Control | `cumAlphaSpend_closed_form`, `cumAlphaSpend_strict_budget`, `bonferroni_double_sum_fwer_control` |
| **Thm 4A–4C** | FAERS PRR Cross-Multiplication Equivalence ($a,b \ge 0, a+b>0, c>0, d \ge 0$) & Monotonicity | `faersPRR_ge_iff`, `faersPRR_strict_mono_a`, `faersPRR_strict_anti_b` |
| **Prop 4D** | Clipped Nonnegative Weighted-Sum Pillar Monotonicity into `minimax4`, `noisyOr4`, `hybridScore4` | `clip01_in_unit`, `clip01_monotone`, `clipped_additive_pillar_mono` |
| **Witnesses 4E** | 8 Explicit Rational Witnesses Mechanically Invoking Conditional Theorems | `witness_finite_space_frechet_boole` … `witness_clean_approved_and_additive_mono` |

### Theorem 1 — Fréchet–Boole Sandwich, Minimax Uniqueness, Marginal $L_p$ Dilution Impossibility & Conjunctive Noisy-OR

- **Theorem 1A (Finite-Space & Abstract Fréchet–Boole Sandwich):** On any finite weighted probability space $(N, \mu)$ ($\mu(\omega) \ge 0, \sum_{\omega < N}\mu(\omega) = 1$)—and more generally any finitely subadditive measure model (Fréchet 1935; Boole 1854)—for any $K = k + 1$ correlated clinical failure events $F_0, \dots, F_k$ with marginals $r_i = \mathbb{P}(F_i)$:
  $$S_\infty(r) = \max_{0 \le i \le k} r_i \;\le\; \mathbb{P}\!\left(\bigcup_{i=0}^{k} F_i\right) \;\le\; \min\!\left(1,\; \sum_{i=0}^{k} r_i\right).$$
- **Theorem 1B–1C (Minimax $\mathrm{SIPS}_\infty$ Gate Equivalence & Uniqueness IFF for $K=4$ and all $K \ge 1$):** An aggregator $A : [0,1]^K \to [0,1]$ satisfies both *Single-Pillar Strict Exceedance Immunity* ($\forall r,\; (\exists i,\, r_i > \tau) \implies A(r) > \tau$) and *Sub-Threshold Non-Escalation* ($\forall r,\; (\forall i,\, r_i \le \tau) \implies A(r) \le \tau$) across all $\tau \in [0, 1]$ **if and only if** $A(r) = \max_{i} r_i = S_\infty(r)$. *(Note: Sub-Threshold Non-Escalation is strictly stronger than clean-trial calibration $A(0)=0$, because it forbids multi-pillar compounding below $\tau$; by contrast, Noisy-OR satisfies $A(0)=0$ while permitting positive compounding.)*
- **Theorem 1D–1F (Universal Marginal-$L_p$ Fréchet Violation & Threshold Blindness for all $K \ge 2$, $p \in \mathbb{N}_+$):** For any weighted marginal-risk $L_p$ aggregator $\sum_{i < K} w_i r_i^p$ with strictly positive simplex weights ($\forall i < K, w_i > 0, \sum_{i < K} w_i = 1$) and any single-pillar clinical hazard $e_j(v)$ ($v > 0$),
  $$\sum_{i < K} w_i (e_j(v))_i^p = w_j v^p < v^p = \left(\max_{i < K} (e_j(v))_i\right)^p,$$
  strictly violating the Fréchet lower bound. Furthermore, for any alert threshold $\tau > 0$ satisfying $w_j < \tau^p$ (over $\mathbb{R}$, equivalently $\tau > w_j^{1/p}$; for uniform $K=4$, $\tau > 0.25$ for $L_1$ and $\tau > 0.50$ for $L_2$), the $L_p$ scorecard silently misses a maximal single-pillar clinical fatality ($v = 1$).
- **Theorem 1G–1H (Conjunctive Noisy-OR & Hybrid Investor Score):** For $R_{\mathrm{OR}}(r) = 1 - \prod_{i=0}^{K-1}(1 - r_i)$ on $[0,1]^K$: (1) $S_\infty(r) \le R_{\mathrm{OR}}(r) \le \min(1, \sum r_i)$; (2) $(\exists j,\, r_j = 1) \implies R_{\mathrm{OR}}(r) = 1$; (3) $R_{\mathrm{OR}}(0) = 0$; (4) coordinate-wise monotonicity. For any $\lambda \in [0, 1]$, the normalized **Hybrid Investor Score**
  $$H_\lambda(r) = \lambda\, S_\infty(r) + (1 - \lambda)\, R_{\mathrm{OR}}(r) \in [S_\infty(r), R_{\mathrm{OR}}(r)] \subseteq [0, 1]$$
  preserves single-pillar fatality veto ($r_j = 1 \implies H_\lambda(r) = 1$), stays consistent with positive inter-pillar dependence, and—for $\lambda \in [0, 1)$—strictly rewards multi-pillar corroboration. The investor-facing display rescales $H_\lambda(r)$ to $100 \cdot H_\lambda(r) \in [0, 100]$.

### Theorem 2 — Sharp Nonparametric Manski Attrition Bounds & Rosenbaum Hidden-Bias Odds Collapse

Assume initial randomization ($Z \perp\!\!\!\perp (Y(1), Y(0))$) with bounded outcome $Y \in [a, b]$ ($a \le b$, range $M = b - a \ge 0$). For *higher-is-better* endpoints (e.g., binary ORR/remission on $[0, 1]$), shifting $\tilde{Y} = Y - a \in [0, M]$ preserves the Manski lower bound identically (`manskiLB_ab_shift_eq`); for *lower-is-better* clinical scales (e.g., ADAS-Cog cognitive decline or HAM-D depression scores), reversing $\tilde{Y} = b - Y \in [0, M]$ first restores the *higher-is-better* orientation. Let $\mu_T, \mu_C \in [0, M]$ denote observed completer means and $d_T, d_C \in [0, 1]$ arm attrition rates.

- **Theorem 2A–2D (Sharp Manski Population/Plug-in Bounds on $[0, M]$):** Without MAR/LOCF assumptions (Manski 1990; Horowitz & Manski 2000), for all latent missing-patient means $y_T^{\mathrm{miss}}, y_C^{\mathrm{miss}} \in [0, M]$:
  $$\Delta_{\mathrm{LB}} = (1 - d_T)\mu_T - (1 - d_C)\mu_C - d_C M \;\le\; \Delta_{\mathrm{ITT}} \;\le\; (1 - d_T)\mu_T + d_T M - (1 - d_C)\mu_C = \Delta_{\mathrm{UB}}.$$
  1. **Sharpness in $[0, M]$ ($M \ge 0$):** $(0, M) \in [0, M]^2$ attains $\Delta_{\mathrm{LB}}$ and $(M, 0) \in [0, M]^2$ attains $\Delta_{\mathrm{UB}}$;
  2. **Guaranteed weak containment:** $\Delta_{\mathrm{LB}} \le \mu_T - \mu_C \le \Delta_{\mathrm{UB}}$, collapsing to equality at $d_T = d_C = 0$;
  3. **Exact width & antitonicity:** $\Delta_{\mathrm{UB}} - \Delta_{\mathrm{LB}} = (d_T + d_C)M$, and $\Delta_{\mathrm{LB}}$ is monotonically non-increasing in $d_T, d_C$;
  4. **Exact Sign-Reversal IFF:** $\Delta_{\mathrm{LB}} \le 0 \iff (1 - d_T)\mu_T \le (1 - d_C)\mu_C + d_C M$. *(Finite-sample confidence intervals for partial identification—e.g. Imbens & Manski 2004—belong to Layer 2.)*
- **Theorem 2E–2G (Population $2 \times 2$ Rosenbaum Hidden-Bias Odds Collapse):** Consider non-randomized comparisons—specifically **single-arm trials vs. historical/external controls**, **post-randomization (per-protocol/adherence/responder) subgroups** subject to collider bias, or imbalanced observational cohorts. *(Note: baseline-covariate subgroup dredging inside an RCT preserves randomization within strata and is audited via multiplicity in Pillar 1 / Theorem 3, not hidden allocation bias.)* Under Rosenbaum's (1987, 2002) hidden-bias model bounding treatment-assignment odds ratios by $\Gamma \ge 1$ and the sharp null $Y(1) = Y(0)$, Bayes' rule yields $\mathrm{OR}(p_T, p_C) = \frac{p_T(1-p_C)}{p_C(1-p_T)} \le \Gamma \iff p_{\mathrm{RB}}(p_T, \Gamma) \le p_C$, where:
  $$p_{\mathrm{RB}}(p, \Gamma) = \frac{p}{p + \Gamma(1 - p)}, \qquad \Gamma^* = \frac{p_T(1 - p_C)}{p_C(1 - p_T)}.$$
  We prove in Lean 4: (1) positive denominator $p + \Gamma(1-p) > 0$; (2) identity $p_{\mathrm{RB}}(p, 1) = p$; (3) unit-interval dominance bounds $0 < p_{\mathrm{RB}}(p, \Gamma) \le p < 1$; (4) strict antitone decay in $\Gamma$; and (5) for $0 < p_C < p_T < 1$, $\Gamma^* > 1$ and $p_{\mathrm{RB}}(p_T, \Gamma) \le p_C \iff \Gamma \ge \Gamma^*$. *(Finite-sample Mantel–Haenszel / noncentral hypergeometric $p$-value bounds belong to Layer 2.)*

### Theorem 3 — Sequential Endpoint-Switching FWER & Frozen-Protocol Geometric Alpha-Spending

- **Theorem 3A–3C (Uncorrected Independent-Null Multiplicity FWER):** Across $M \in \mathbb{N}$ independent null tests at nominal level $\alpha \in (0, 1)$, $\mathrm{FWER}_{\mathrm{uncorr}}(M, \alpha) = 1 - (1-\alpha)^M$ is strictly increasing in $M$, satisfies the switch-amplification identity $1 - \mathrm{FWER}_{\mathrm{uncorr}}(M + \Delta m, \alpha) = (1 - \mathrm{FWER}_{\mathrm{uncorr}}(M, \alpha))(1-\alpha)^{\Delta m}$, and obeys the elementary Bernoulli-type lower bound $\frac{M\alpha}{1 + M\alpha} \le \mathrm{FWER}_{\mathrm{uncorr}}(M, \alpha)$ for all $\alpha \in [0, 1], M \ge 0$. *(Under positively correlated clinical endpoints, $M$ is calibrated via effective test count $M_{\mathrm{eff}}$ in Layer 2.)*
- **Theorem 3D–3F (Frozen-Protocol Geometric Alpha-Spending & 2D Double-Sum FWER Control):** Anchored to initial ClinicalTrials.gov registration $\mathcal{P}_0$ with budget $\alpha_0 > 0$ and retention $\gamma \in (0, 1)$, let round $t \in \{0, \dots, T-1\}$ receive $\alpha_t = \alpha_0(1-\gamma)\gamma^t$ (inspired by Lan & DeMets 1983 and alpha-investing, Foster & Stine 2008), split across $m_t \ge 1$ endpoints tested in round $t$. Then for ALL horizons $T \ge 0$:
  1. $\sum_{t=0}^{T-1} \alpha_t = \alpha_0(1 - \gamma^T) \in [0, \alpha_0)$;
  2. If per-endpoint null error rates satisfy $0 \le e_{t,j} \le \alpha_t / m_t$ for all $t < T, j < m_t$, then
     $$0 \;\le\; \sum_{t=0}^{T-1} \sum_{j=0}^{m_t - 1} e_{t,j} \;\le\; \alpha_0(1 - \gamma^T) \;<\; \alpha_0.$$
  *(Statistical validity condition: applies to pre-unblinding protocol amendments or independent interim looks; if unblinded data are dredged across $M_{\mathrm{screened}}$ candidates and only the winner is published, $m_t$ must count all $M_{\mathrm{screened}}$ screened hypotheses.)*

### Theorem 4 — Pharmacovigilance Disproportionality (PRR) & Additive Pillar Monotonicity

- **Theorem 4A–4C (FAERS PRR Rational Equivalence & Monotonicity):** For a $2 \times 2$ pharmacovigilance contingency table $(a, b, c, d)$—where $a$ is target drug + target adverse event $E$, $b$ is target drug + all other events ($\neg E$), $c$ is background drugs + $E$, and $d$ is background drugs + $\neg E$ (Evans et al. 2001)—under $a + b > 0, c > 0, d \ge 0$, for every rational threshold $\theta$:
  $$\mathrm{PRR}(a,b,c,d) = \frac{a/(a+b)}{c/(c+d)} \ge \theta \iff \theta\, c(a + b) \le a(c + d).$$
  Moreover, $\mathrm{PRR}$ is strictly increasing in $a$ ($b > 0$) and strictly decreasing in $b$ ($a > 0$).
- **Proposition 4D (Clipped Nonnegative Weighted-Sum Pillar Monotonicity):** For any nonnegative weights $a_i \ge 0$ and monotone risk components $c_{1,i} \le c_{2,i}$ ($i < M$), injecting $\mathrm{clip}_{[0,1]}(\sum_{i < M} a_i c_i)$ into any coordinate of `ClinicalRisk4` preserves weak monotonicity across `minimax4`, `noisyOr4`, AND `hybridScore4`.

---

## 3. Layer 2 — Analytical Calibration of the Four Live Pillars

All live external feeds map public biomedical records into calibrated marginal pillar risks $r = (r_1, r_2, r_3, r_4) \in [0, 1]^4$ with explicit neutral missing-data handling (absent optional feeds never fabricate risk):

1. **$r_1 \in [0, 1]$ — Endpoint & Post-Selection Risk (ClinicalTrials.gov API v2):** Combines registered primary/secondary endpoint multiplicity ($M_{\mathrm{eff}}$) via **Šidák multiplicity inflation** $1 - (1 - 0.05)^{M_{\mathrm{eff}}}$, protocol status/termination or late amendment signals, lack of randomization/masking, and underpowered Phase II-to-III enrollment size.
2. **$r_2 \in [0, 1]$ — Attrition & Hidden-Bias Risk (Manski–Rosenbaum Engine):** Computed from ClinicalTrials.gov `participantFlowModule` arm attrition $(d_T, d_C)$ via **normalized Manski width** $\frac{d_T + d_C}{2} \in [0, 1]$, **normalized Manski sign-reversal deficit** $\max\!\left(0, -\Delta_{\mathrm{LB}} / M\right) \in [0, 1]$ (after orientation normalization on $[a,b]$), and **clipped Rosenbaum vulnerability** $\min(1, 1/\Gamma^*)$ (or $1$ if $p_T \le p_C$) when single-arm / post-randomization subgroup claims are audited.
3. **$r_3 \in [0, 1]$ — Safety & Pharmacovigilance Risk (openFDA FAERS + ClinicalTrials.gov SAE):** Combines ClinicalTrials.gov `adverseEventsModule` serious/mortality arm imbalance with openFDA FAERS disproportionality. Because pre-approval Phase II/III drugs frequently have sparse or zero FAERS cells ($a = 0$ or $b = 0$), Layer 2 applies **Haldane–Anscombe $+0.5$ continuity smoothing** (satisfying Layer 1 preconditions $a'+b' > 0, c' > 0, d' \ge 0$), Evans' $a \ge 3$ signal floor, target-drug exclusion from background $(c,d)$, empirical-Bayes shrinkage (DuMouchel 1999 EBGM spirit), and clean fallback to trial-level SAEs / mechanistic-class signals when FAERS reports are absent.
4. **$r_4 \in [0, 1]$ — Molecular & Target Liability Risk (RDKit + ChEMBL + PubChem + Optional AlphaGenome AVI):**
   - *Small molecules (PubChem/ChEMBL SMILES → RDKit):* Calibrated nonnegative weighted sum clipped to $[0, 1]$ (Proposition 4D) combining Pfizer 3/75 toxicity zone ($\mathrm{cLogP} > 3 \land \mathrm{TPSA} < 75\,\text{\AA}^2$, Hughes et al. 2008), PAINS/Brenk alerts (weighted moderately given Capuzzi 2017 / Jasial 2018 false-positive caveats), Lipinski Ro5 violations, QED deficit, SA Score complexity, and ChEMBL `drug_warning` flags.
   - *Biologics / RNA / Cell-Gene modalities:* Routed to modality-appropriate target genetic-validation & ChEMBL safety scoring (Minikel et al., *Nature* 2024: genetically supported targets have ~2.6× progression odds) with zero spurious Lipinski small-molecule penalties.
   - *Optional AlphaGenome Variant Impact (`AVI_PHRED`, strict research-only framing):* When `ALPHAGENOME_API_KEY` and a target-linked variant (`chr:pos:ref>alt`) are provided, higher `AVI_PHRED` on a causal GWAS/LoF target variant **reduces** target-uncertainty liability in $r_4$ (consistent with human genetic target validation), whereas absent keys/variants leave $r_4$ strictly neutral. Outputs are strictly molecular/functional research annotations—never medical advice or clinical diagnoses.

---

## 4. Layer 3 — Empirical Retrospective Benchmark Protocol

All empirical metrics are evaluated on **24 real historical Nasdaq-listed biotech Phase II/III clinical trials** (12 high-profile Phase II/III failures/crashes vs. 12 landmark FDA-approved Phase III successes) harvested live via Antigravity for Science API wrappers (`clinical_trials_api.py`, `openfda_query.py`, `chembl_api.py`, `pubchem_api.py`, RDKit `compute_descriptors.py` / `filter_catalogs.py`), scored with fixed transparent pre-specified rules (zero ML training or post-hoc threshold snooping on equity returns).
