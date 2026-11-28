# Fusing ClinicalTrials.gov, openFDA FAERS, RDKit, and Human Genetics Into an Open Biotech Auditor

Public biomedical data is extraordinary—ClinicalTrials.gov API v2, openFDA FAERS, ChEMBL, PubChem, RDKit, and AlphaGenome are all open or accessible via API—yet biotech due diligence is still trapped behind expensive paywalls and opaque heuristics.

We just shipped TrialGuard (MIT license) and Biotech Crash Radar (biotech.wallstreetdebug.com), fusing four live biomedical data pillars under one formally verified Lean 4 mathematical roof.

1. Pillar 1 — ClinicalTrials.gov API v2 (Endpoints & Multiplicity)
Automatically pulls registered primary/secondary outcomes, enrollment, randomization/masking, and protocol structure—flagging open-label extrapolations, endpoint switching, and subgroup dredging.

2. Pillar 2 — Live Participant Flow & Manski–Rosenbaum Bounds
Extracts arm-level dropout directly from ClinicalTrials.gov resultsSection (matching exact STARTED vs COMPLETED milestones) and tests whether apparent efficacy survives worst-case missingness.

3. Pillar 3 — openFDA FAERS Disproportionality (Haldane–Anscombe PRR)
Computes Proportional Reporting Ratios with +0.5 continuity smoothing (handling sparse pre-approval Phase II/III cells without division-by-zero instability) and strict pre-readout date filtering to prevent post-marketing confounding.

4. Pillar 4 — RDKit Chemistry, ChEMBL Warnings & Human Genetic Target Support
For small molecules, resolves SMILES via PubChem/ChEMBL and computes Wildman–Crippen cLogP, TPSA, Pfizer 3/75 toxicity zone (cLogP > 3 and TPSA < 75 Å²), QED, and moderately weighted PAINS/Brenk alerts. For biologics, RNAi, mRNA, and gene therapies, bypasses small-molecule Lipinski rules cleanly and scores causal human genetic target validation (Minikel et al. Nature 2024: ~2.6× approval odds), with an optional research-only AlphaGenome AVI Phred hook when an API key is configured.

Full 24-trial live dataset, MIT Python CLI (`trialguard`), Lean 4.36.0 proofs (58 theorems, 0 sorry), and Cloudflare edge radar are live now:
- Live Web Radar: https://biotech.wallstreetdebug.com
- GitHub (MIT): https://github.com/fabien-pierret/trialguard-biotech
- Preprint & 300 DPI Figures: https://fabien-pierret.github.io/trialguard-biotech/
