# Grant Application — Foresight Institute Biotech & Health Extension Grant ($75,000)

> **Program:** Foresight Institute — Biotech & Health Extension / Longevity Infrastructure Grants (`$50,000–$100,000`)  
> **Applicant:** Fabien Pierret (Independent Researcher, ORCID: `0009-0001-1223-2170`)  
> **Project Title:** *TrialGuard: Open-Source, Lean 4-Verified Statistical & Pharmacovigilance Auditing for Phase II/III Clinical Trials*  
> **Requested Grant:** `$75,000` USD (6–9 months · 100% Open-Source MIT / CC BY 4.0)  
> **Live Proof of Work:** `https://biotech.wallstreetdebug.com` · `https://github.com/fabien-pierret/trialguard-biotech` · `https://fabien-pierret.github.io/trialguard-biotech/`

---

## 1. The Bottleneck in Longevity & Biotech Translation

Longevity, neurodegeneration (Alzheimer's, ALS), and complex chronic-disease clinical trials suffer from extreme late-stage attrition. Billions of dollars and years of patient enrollment are lost when weak Phase II signals—manufactured by post-hoc subgroup dredging, endpoint switching on ClinicalTrials.gov, unmodeled differential dropout, or early organ toxicity—advance into doomed Phase III studies.

Existing AI trial-outcome predictors (`HINT`, `SPOT`, `TrialBench`, `MMCTOP`, `SAE-Audit`) are opaque neural or LLM models that offer no worst-case statistical guarantees and cannot prevent compensatory averaging from masking a fatal single-pillar flaw.

## 2. What Is Already Built & Machine-Checked Today

Rather than proposing an unvalidated concept, I am applying to scale an already-built, live, formally verified infrastructure:

- **Standalone Lean 4.36.0 Formal Core (`lean/TrialGuardCore.lean`):** **58 public theorems** (`0 sorry`, `-DwarningAsError=true`, kernel-native `Lean.collectAxioms` audit confirming standard axioms `[propext, Classical.choice, Quot.sound]` only) establishing: (i) finite-space Fréchet–Boole probability sandwich and dimension-free uniqueness of Chebyshev minimax ($\mathrm{SIPS}_\infty$); (ii) strict Fréchet violation and single-pillar crash blindness of all weighted finite-integer-$p$ $L_p$ marginal-risk scorecards; (iii) sharp nonparametric Manski attrition bounds (with $[a,b]$ shift-invariance for lower-is-better scales such as ADAS-Cog) and population $2\times 2$ Rosenbaum hidden-bias sensitivity thresholds $\Gamma^*$; (iv) 2D Frozen-Protocol Geometric Alpha-Spending for sequential ClinicalTrials.gov amendments; and (v) exact rational cross-multiplication equivalence for openFDA FAERS Proportional Reporting Ratios (PRR).
- **Live Multimodal Biomedical Stack (`trialguard` MIT + `https://biotech.wallstreetdebug.com`):** Real-time connectors to ClinicalTrials.gov API v2, openFDA FAERS, PubChem, ChEMBL, RDKit (PAINS/Brenk/Pfizer 3/75), and optional research-only AlphaGenome Variant Impact (`AVI_PHRED`) target annotations.
- **Strictly Causal Retrospective Benchmark (24 Real Nasdaq Phase II/III Trials):** Using date-bounded pre-readout FAERS (`receivedate < readout_year`, zero future leakage), TrialGuard flags **12/12 real crashes** (including Alzheimer's/ALS failures `SAVA`, `BIIB`, `CRTX`, `AMLX`, `ATHA` and IPF/oncology failures `FGEN`, `PRTA`, `NKTR`) at **0.0% false alarm** (Brier `0.0501`–`0.0634`), whereas equal-weight $L_1$ misses **4/12 crashes** (`FGEN -83%`, `AMLX -82%`, `BIIB`, `INCY`).

## 3. 6-Month Deliverables ($75,000 USD)

1. **Automated ClinicalTrials.gov Version-History Diff Engine:** Continuous scraping of ClinicalTrials.gov revision XML/JSON histories to detect mid-trial primary endpoint edits, inclusion-criteria narrowing, and enrollment halts automatically across all active longevity, neurodegeneration, and oncology Phase II/III trials.
2. **Prospective Uncontaminated Public Leaderboard (`CT Open`-Aligned):** Timestamped SHA-256 pre-readout risk audits published weekly ahead of Phase II/III readouts so the biotech and longevity community can verify out-of-sample calibration in real time.
3. **Expanded Genetic & Molecular Layer (`OpenTargets` + `AlphaGenome AVI`):** Open-source pipeline combining Mendelian/GWAS target support (Minikel et al. *Nature* 2024) with research-only functional variant annotations (`AVI_PHRED`) and RDKit structural alerts for longevity small molecules.
4. **Foresight Longevity & Biotech Working Group Demo:** Public audit dataset, CLI, and web dashboard free for academic trialists and longevity grantmakers.

## 4. Lean Budget ($75,000 USD)

| Line Item | Amount (USD) | Purpose |
| :--- | :---: | :--- |
| Principal Investigator engineering & statistical research (6–9 mo) | `$54,000` | Version-history diff parser, prospective registry, Lean 4 finite-sample CI extension |
| Cloud edge hosting, ClinicalTrials/FAERS archival & API compute | `$10,000` | Daily ClinicalTrials.gov diff ingestion, openFDA PRR background tables, Cloudflare Workers |
| Independent biostatistics & formal-verification external audit | `$7,000` | External review of finite-sample Imbens–Manski CI & Mantel–Haenszel modules |
| Open-access dissemination & Foresight workshop | `$4,000` | Zenodo/HAL archival, documentation, Foresight Biotech node presentation |
| **Total** | **`$75,000`** | **100% open-source MIT / CC BY 4.0** |
