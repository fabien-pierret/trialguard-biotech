# Thread 𝕏 — Vague 3 (`@Jeff2k3y`)

## Post 1/9 (257/280 car.)

Public science databases already hold the warning signs of most Phase III biotech crashes.

Nobody fuses ClinicalTrials.gov, openFDA FAERS, RDKit chemistry, and human genetics under a formally verified risk engine.

So we built it and open-sourced the core.

## Post 2/9 (232/280 car.)

Meet TrialGuard (Biotech Crash Radar): 4 live biomedical pillars, 58 machine-checked Lean 4.36.0 theorems (0 sorry), and zero jargon on screen.

Type a Nasdaq ticker or live NCT ID -> get a 0–100 Crash Risk Score + 4 traffic lights.

## Post 3/9 (208/280 car.)

Pillar 1 (ClinicalTrials.gov API v2): counts primary/secondary outcomes, checks blinding/randomization, and audits endpoint switching & subgroup multiplicity via Šidák FWER and Frozen-Protocol alpha-spending.

## Post 4/9 (195/280 car.)

Pillar 2 (Manski–Rosenbaum): extracts exact STARTED vs COMPLETED arm attrition from ClinicalTrials.gov and runs assumption-free worst-case ITT bounds plus population 2×2 Rosenbaum Γ* sensitivity.

## Post 5/9 (206/280 car.)

Pillar 3 (openFDA FAERS): computes live Proportional Reporting Ratios (PRR) with Haldane–Anscombe +0.5 smoothing (exact rational equivalence proved in Lean 4 Theorem 4A) and strict pre-readout date cutoffs.

## Post 6/9 (228/280 car.)

Pillar 4 (RDKit + ChEMBL + Genetics): computes cLogP, TPSA, Pfizer 3/75 zone, and PAINS/Brenk alerts for small molecules—while routing biologics/RNA/gene therapies to human genetic target validation (Minikel et al. Nature 2024).

## Post 7/9 (216/280 car.)

Optional AlphaGenome Atlas hook: when ALPHAGENOME_API_KEY is set, TrialGuard integrates research-only functional variant scores (AVI Phred) to refine target validation—strictly non-diagnostic and neutral when absent.

## Post 8/9 (195/280 car.)

Full reproducibility: all 24 live-harvested Nasdaq Phase II/III trials, raw JSON provenance, 6 publication 300-DPI figures, and the camera-ready preprint (Zenodo DOI #8 / HAL) run in one command.

## Post 9/9 (157/280 car.)

Run a live ticker or NCT scan now:

Web Radar: https://biotech.wallstreetdebug.com
MIT Code & Lean 4: https://github.com/fabien-pierret/trialguard-biotech
Preprint & Figures: https://fabien-pierret.github.io/trialguard-biotech/
