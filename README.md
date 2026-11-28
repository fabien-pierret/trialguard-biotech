# TrialGuard (`trialguard-biotech`) — Biotech Crash Radar & Clinical Trial $\mathrm{SIPS}_\infty$ Auditor

[![Lean 4.36.0](https://img.shields.io/badge/Lean%204.36.0-58%20Theorems%20%C2%B7%200%20sorry-10b981)](./lean/TrialGuardCore.lean)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](./LICENSE)
[![Live Radar](https://img.shields.io/badge/Live%20App-biotech.wallstreetdebug.com-0ea5e9)](https://biotech.wallstreetdebug.com)
[![ORCID](https://img.shields.io/badge/ORCID-0009--0001--1223--2170-a6ce39)](https://orcid.org/0009-0001-1223-2170)

**Live Edge Radar:** [https://biotech.wallstreetdebug.com](https://biotech.wallstreetdebug.com)  
**Documentation & 300 DPI Figures (GitHub Pages):** [https://fabien-pierret.github.io/trialguard-biotech/](https://fabien-pierret.github.io/trialguard-biotech/)  
**Author:** Fabien Pierret (*Independent Researcher*, ORCID `0009-0001-1223-2170`)

---

## Why TrialGuard?

A Phase II/III biotech trial fails—often triggering a **$-55\%$ to $-85\%$ single-session crash**—if **any one** of four clinical pillars breaks:
1. **Endpoint & Subgroup p-Hacking** (ClinicalTrials.gov API v2 multiplicity, outcome switching, post-hoc subgroup rescue)
2. **Attrition & Hidden-Bias Mirage** (Sharp nonparametric Manski ITT bounds + population $2\times 2$ Rosenbaum sensitivity $\Gamma^*$)
3. **Safety & Pharmacovigilance Toxicity** (openFDA FAERS disproportionality PRR with Haldane–Anscombe smoothing + trial SAEs)
4. **Molecular & Target Liability** (PubChem/ChEMBL + RDKit PAINS/Brenk/Pfizer 3/75 + human genetic target support + optional research-only AlphaGenome `AVI_PHRED`)

Weighted linear ($L_1$) and quadratic ($L_2$) risk scorecards **strictly violate Fréchet's probability lower bound** on single-pillar failures, diluting fatal flaws below alert thresholds. **TrialGuard** combines a **58-theorem Lean 4.36.0 kernel-audited mathematical core (`0 sorry`)** with live biomedical connectors and a zero-jargon investor interface (`biotech.wallstreetdebug.com`).

---

## Quick Start (Python MIT Package)

```bash
pip install -e ".[dev]"

# Run live audit on a Nasdaq biotech ticker or any ClinicalTrials.gov NCT ID
trialguard audit SAVA --pre-readout
trialguard audit NCT03525444 --pre-readout

# Test whether a Phase II headline survives worst-case Manski attrition bounds
trialguard manski --mu-t 0.56 --mu-c 0.44 --d-t 0.28 --d-c 0.14

# Verify all 58 Lean 4 theorems with kernel-native Lean.collectAxioms audit
bash lean/verify_lean.sh

# Run full pytest suite & reproduce all 6 benchmark experiments + 300 DPI figures
pytest -v
python3 sim/run_all_experiments.py
```

---

## Verified Benchmark Summary (24 Real Historical Nasdaq Phase II/III Trials)

Evaluated strictly **pre-readout** with date-bounded openFDA FAERS (`receivedate < readout_year`, zero future leakage):

| Aggregator | Crash Recall (`/12`) | False Alarm (`/12`) | Brier Score | Fréchet Violations | Passed Portfolio Mean Move |
| :--- | :---: | :---: | :---: | :---: | :---: |
| $L_1$ Linear Mean | `66.7%` (8/12) | `0.0%` (0/12) | `0.0778` | `24 / 24` | `+27.29%` |
| $L_2$ Quadratic Mean | `91.7%` (11/12) | `0.0%` (0/12) | `0.0705` | `24 / 24` | `+43.92%` |
| **TrialGuard $\mathrm{SIPS}_\infty$** | **`100.0%` (12/12)** | **`0.0%` (0/12)** | **`0.0501`** | **`0 / 24`** | **`+54.49%`** |
| **TrialGuard Hybrid $H_{0.5}$** | **`100.0%` (12/12)** | **`0.0%` (0/12)** | **`0.0634`** | **`0 / 24`** | **`+54.49%`** |

---

## Repository Layout

- `lean/TrialGuardCore.lean` & `lean/verify_lean.sh` — Standalone Lean 4.36.0 formalization (`58` public theorems, `0 sorry`, `-DwarningAsError=true`, kernel-native `Lean.collectAxioms`) + `lean/AUDIT_REPORT_2_AGENTS.md`
- `trialguard/` — MIT Python package (`math_core.py`, `connectors.py`, `scoring.py`, `tickers.py`, `cli.py`)
- `tests/test_trialguard.py` — Automated Lean-4-parity, edge-case & CLI tests
- `data/nasdaq_24_live_harvest.json` — Live harvested records from ClinicalTrials.gov v2, openFDA, PubChem, ChEMBL & RDKit
- `sim/run_all_experiments.py` — Reproduces all 6 experiments (`sim/results/all_experiments.json`) and 6 publication 300 DPI figures (`sim/figures/`)
- `paper_latex/` — Camera-ready English LaTeX manuscript, PDF, and arXiv/HAL tarball (ready for CERN Zenodo DOI #8 & HAL)
- `saas_cloudflare/` — Live Cloudflare Workers edge app (`https://biotech.wallstreetdebug.com`) with strict CSP, `/llms.txt`, and live APIs
- `docs_site/` — GitHub Pages SEO/AEO showcase (`https://fabien-pierret.github.io/trialguard-biotech/`)

## Disclaimer

Statistical research and risk-auditing software only. **Not investment advice, medical advice, or clinical diagnosis.** Public data accessed via ClinicalTrials.gov, openFDA, ChEMBL, PubChem, and RDKit are subject to their respective terms of use.
