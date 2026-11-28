# Thread 𝕏 — Vague 2 (`@Jeff2k3y`)

## Post 1/9 (260/280 car.)

How does a biotech post a '+20% Phase II win' and still crash -80% in Phase III?

Usually two hidden statistical traps: differential patient dropout and unadjusted endpoint switching.

We built a free assumption-free mirage detector backed by 58 Lean 4 proofs.

## Post 2/9 (274/280 car.)

Trap 1: The Manski Attrition Mirage.

Take a trial claiming 60% treatment vs 40% control response (+20% headline win), with 30% treatment dropout vs 10% control dropout.

Drop untestable 'missing-at-random' assumptions and the sharp Intent-to-Treat lower bound falls to -4%.

## Post 3/9 (250/280 car.)

We proved the exact nonparametric Manski sign-reversal IFF criterion in Lean 4.36.0 (including shift invariance for lower-is-better clinical scales like ADAS-Cog in Alzheimer's).

When Δ_LB ≤ 0, the headline win cannot be separated from zero or harm.

## Post 4/9 (241/280 car.)

Look at live dropout extracted directly from ClinicalTrials.gov API v2 participant flow across our 24 Nasdaq trials:

Crashes: BIIB 48%, INCY 44%, CRTX 40%, ATHA 36%, CERE 30%, SAVA 23%.
Approvals: VRTX 1.5%, BMRN 3.3%, MRNA 3.6%, ARGX 4.8%.

## Post 5/9 (263/280 car.)

Trap 2: Single-arm external controls & post-randomization subgroup rescues.

Our Lean 4 Theorem 2G gives the exact Rosenbaum hidden-bias collapse threshold Γ* = p_T(1-p_C)/(p_C(1-p_T)).

Weak rescues collapse at Γ* = 1.27–1.62. Vertex CFTR survives to Γ* = 20.75.

## Post 6/9 (219/280 car.)

Trap 3: Baseline subgroup dredging & primary-endpoint switching.

Screen 14 endpoints/subgroups at p < 0.05 on a pure placebo drug and the false-positive rate explodes past 51% (62.4% at M = 20 in 500 Monte Carlo runs).

## Post 7/9 (249/280 car.)

Our Lean 4 Theorem 3F formalizes 2D Frozen-Protocol Geometric Alpha-Spending anchored to initial ClinicalTrials.gov registration.

Across 500 null trials up to 20 amendment rounds, empirical FWER stays flat at 3.2% (strictly below the 5.0% ceiling).

## Post 8/9 (231/280 car.)

You can test any biotech Phase II/III readout right now in 5 seconds:

Enter treatment response, control response, and both dropout rates in our live Manski–Rosenbaum Mirage Calculator, or run `trialguard manski` from the terminal.

## Post 9/9 (212/280 car.)

Interactive Manski Mirage Calculator & Live Radar: https://biotech.wallstreetdebug.com
Open-source MIT Python CLI & Lean 4 proofs: https://github.com/fabien-pierret/trialguard-biotech

(Statistical research tool only — not investment or medical advice.)
