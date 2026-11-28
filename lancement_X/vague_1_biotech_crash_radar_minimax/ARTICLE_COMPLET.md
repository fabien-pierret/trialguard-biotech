# Why Weighted Averages Miss -83% Phase III Biotech Crashes (And How Lean 4 Fixes It)

A Phase III biotech trial does not fail on average. It fails if ANY ONE critical gate breaks.

Last year, single-asset Nasdaq biotechs lost -60% to -84% in a single trading session after Phase III readouts: Cassava Sciences (SAVA -83.8%), FibroGen (FGEN -83.0%), Amylyx (AMLX -82.2%), Athira (ATHA -77.9%), Cortexyme (CRTX -76.8%), Prothena (PRTA -68.7%), and Nektar (NKTR -60.9%).

Most investor scorecards—and probability-space risk composites—average four signals together (clinical design, dropout, safety, and chemistry). That averaging hides a fatal algebraic flaw.

1. The Fréchet Dilution Bug (Proved in Lean 4.36.0)
In probability theory, if a clinical trial fails whenever ANY of K distinct hazards fires, Fréchet's inequality guarantees the true crash probability is AT LEAST max(r₁, ..., r_K).

We formalized this in standalone Lean 4.36.0 (58 public theorems, 0 sorry, kernel-audited via Lean.collectAxioms with standard axioms only): EVERY weighted finite-p L_p marginal-risk average strictly violates Fréchet's lower bound on single-pillar clinical fatalities. At K = 4 pillars, an equal-weight linear L₁ scorecard dilutes a 100% fatal flaw down to 25%.

2. Real Retrospective Test on 24 Nasdaq Phase II/III Trials
We harvested live records from ClinicalTrials.gov API v2, openFDA FAERS (strictly date-bounded prior to readout to eliminate future leakage), PubChem, ChEMBL, and RDKit across 12 iconic Phase II/III crashes and 12 landmark FDA approvals (VRTX, REGN, ALNY, MDGL, KRTX, NBIX, KRYS, ARGX, MRNA, BPMC, BMRN, EXEL).

On the exact same 4 pillars:
- Equal-weight L₁ linear average violates Fréchet's bound on 24/24 trials and MISSES 4 of 12 real crashes (FGEN -83.0%, AMLX -82.2%, BIIB -29.2%, INCY -22.9%). Passed portfolio mean move: +27.29%.
- Quadratic L₂ misses FGEN (-83.0%). Passed portfolio mean move: +43.92%.
- TrialGuard Minimax SIPS∞ & Hybrid H₀.₅ flag 12/12 real crashes (100% recall, mean avoided crash -55.02%) at 0/12 false alarms (0.0%), lifting passed portfolio mean move to +54.49% (Brier 0.0501–0.0634).

3. Iceberg Architecture: Zero Jargon on Top, Lean 4 Underneath
You do not need to read proofs to use it. Type any tracked Nasdaq ticker or live ClinicalTrials.gov NCT ID on biotech.wallstreetdebug.com and you get a clear 0–100 Clinical Crash Risk Score with Green / Orange / Red lights across all 4 pillars.

Open-source MIT code, Lean 4 proofs, and reproducible benchmark: https://github.com/fabien-pierret/trialguard-biotech
Live Biotech Crash Radar: https://biotech.wallstreetdebug.com

Research and statistical auditing software only—not investment advice or medical advice.
