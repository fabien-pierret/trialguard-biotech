# The Phase II Efficacy Mirage: How Dropout and Subgroup Dredging Trigger -80% Phase III Crashes

Every biotech investor has seen this press release: a small Phase II trial reports a glowing '+15% responder gain' or a 'statistically significant p = 0.03 subgroup,' the stock doubles, and two years later Phase III implodes -80%.

Two quiet statistical illusions drive most of those disasters—and both have exact, assumption-free algebraic tests we just machine-checked in Lean 4.36.0.

1. The Manski Attrition Mirage (Zero MAR Assumptions)
Standard clinical analyses routinely assume missing patients dropped out 'at random' (MAR) or carry forward their last score (LOCF). In real CNS, Alzheimer's, ALS, and fibrosis trials, patients who drop out of the treatment arm disproportionately suffer toxicity or lack of efficacy.

Without ANY distributional assumptions, Charles Manski's nonparametric bounds give the exact worst-case Intent-to-Treat lower bound:
Δ_LB = (1 - d_T)·μ_T - (1 - d_C)·μ_C - d_C·M.

Example (verified as Witness 4 in Lean 4): a trial claims 60% treatment vs 40% control response (+20% apparent win), with 30% treatment dropout and 10% control dropout. The exact worst-case ITT lower bound drops to -4% (below zero!). The entire headline win is nonparametrically indistinguishable from harm.

2. Population 2×2 Rosenbaum Sensitivity Γ* for Single-Arm & Post-Randomization Subgroups
When a sponsor rescues a trial using an external historical control or a post-randomization responder subgroup, hidden selection bias enters. Our Lean 4 Theorem 2G proves the exact collapse odds ratio Γ* = p_T(1 - p_C) / (p_C(1 - p_T)). For weak subgroups like 56% vs 44% (Γ* = 1.62) or 53% vs 47% (Γ* = 1.27), modest hidden bias completely erases the signal—whereas genetically validated winners like Vertex CFTR (Γ* = 20.75) are nearly indestructible.

3. Endpoint Switching & Subgroup Multiplicity (FWER Explosion)
When a sponsor tests M = 14 candidate endpoints or baseline subgroups at nominal α = 0.05 without adjustment, the false-positive rate on a pure placebo drug explodes past 51% (62.4% at M = 20 in our 500-trial Monte Carlo benchmark). Anchoring a Frozen-Protocol 2D geometric alpha-spending schedule α_t = α₀(1 - γ)γ^t holds cumulative error strictly below 5% across arbitrary amendment horizons.

Test any Phase II/III readout with the free interactive Dropout Mirage Calculator on https://biotech.wallstreetdebug.com and inspect the MIT code at https://github.com/fabien-pierret/trialguard-biotech.
