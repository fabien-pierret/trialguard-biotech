# Grant Proposal — Astera Institute Open Science & Biomedical Infrastructure ($150,000)

> **Program:** Astera Institute — Open Science / High-Leverage Scientific Infrastructure (`$100,000–$250,000`)  
> **Applicant:** Fabien Pierret (Independent Researcher, ORCID: `0009-0001-1223-2170`)  
> **Project Title:** *TrialGuard Open Registry: Formally Verified Statistical Integrity, Nonparametric Attrition Auditing, and Multimodal Pharmacovigilance for Public Clinical Trials*  
> **Requested Grant:** `$150,000` USD (12 months · 100% Open-Source MIT / CC BY 4.0)  
> **Live Artifacts:** `https://biotech.wallstreetdebug.com` · `https://github.com/fabien-pierret/trialguard-biotech` · `https://fabien-pierret.github.io/trialguard-biotech/`

---

## 1. Scientific Problem & Open-Science Gap

Clinical trial registries (`ClinicalTrials.gov`), pharmacovigilance databases (`openFDA FAERS`), chemical repositories (`ChEMBL`, `PubChem`), and functional genomics atlases (`AlphaGenome`) are all publicly funded—yet they remain siloed and un-audited by rigorous statistical integrity tools. When late-stage trials rely on post-hoc subgroup salvage, unreported primary-outcome switching, or missing-not-at-random patient dropout, patients are exposed to futile or toxic arms and biomedical capital is misallocated at billion-dollar scale.

Open science lacks a **transparent, machine-checked, non-black-box auditing layer** that fuses these public datasets without relying on proprietary commercial paywalls or opaque LLM scores.

## 2. Demonstrated Prototype & Machine-Checked Foundations

A complete, working v0.1.0 open-source prototype is already live and reproducible:

1. **Machine-Checked Lean 4.36.0 Verification (`58` public theorems, `0 sorry`):** Independently audited by two adversarial verification passes and verified with kernel-native `Lean.collectAxioms` under `-DwarningAsError=true`. Proves finite-space Fréchet–Boole bounds, dimension-free uniqueness of Chebyshev minimax ($\mathrm{SIPS}_\infty$), universal Fréchet violation of weighted finite-$p$ $L_p$ marginal-risk aggregators, sharp Manski attrition bounds with $[a,b]$ scale shift-invariance, population $2\times 2$ Rosenbaum hidden-bias collapse $\Gamma^*$, 2D Frozen-Protocol Geometric Alpha-Spending, and exact FAERS PRR cross-multiplication equivalence.
2. **MIT Python Library (`trialguard`) + Live Edge Service (`biotech.wallstreetdebug.com`):** Queries ClinicalTrials.gov API v2, openFDA FAERS (with Haldane–Anscombe smoothing), PubChem, ChEMBL, and RDKit live, returning both plain-language Red/Orange/Green pillar alerts and full machine-readable formal bounds.
3. **Reproducible 24-Trial Benchmark (Zero Future Leakage):** Strictly causal pre-readout evaluation across 24 real historical Nasdaq Phase II/III trials achieves **12/12 crash detection (`100%`) at `0%` false alarm** (Brier `0.0501`–`0.0634`) while demonstrating empirically how unfiltered post-marketing FAERS introduces `16.7%` confounding false alarms—establishing rigorous temporal-cutoff standards for the field.

## 3. 12-Month Open-Science Infrastructure Roadmap ($150,000 USD)

1. **Full ClinicalTrials.gov Historical Revision Diff Archive (50,000+ Phase II/III Interventional Studies):** Open CC-BY Parquet dataset tracking every primary/secondary outcome addition, deletion, timeframe edit, and eligibility change across the full ClinicalTrials.gov history, paired with Frozen-Protocol Alpha-Spending multiplicity scores.
2. **Exact Finite-Sample Imbens–Manski & Mantel–Haenszel Lean 4 / Python Library:** Extend Layer 1/2 from population/plug-in bounds to finite-sample partial-identification confidence intervals (Imbens & Manski 2004) and exact noncentral hypergeometric Rosenbaum sensitivity bounds, with automated Lean 4 certificates.
3. **Time-Indexed openFDA FAERS Disproportionality Warehouse (PRR + EBGM):** Open quarterly background contingency tables enabling strictly causal, zero-leakage historical and prospective pharmacovigilance backtesting across all FDA-regulated drug classes.
4. **Public API & Open Pre-Registration Audit Badges:** Free programmatic REST API and embeddable trial-integrity audit badges for academic medical centers, journal peer reviewers, institutional review boards (IRBs), and biotech funding bodies.

## 4. 12-Month Budget ($150,000 USD)

| Line Item | Amount (USD) | Purpose |
| :--- | :---: | :--- |
| Principal Investigator full-time R&D (12 months) | `$105,000` | Full ClinicalTrials.gov diff pipeline, Imbens–Manski/EBGM engine, Lean 4 v2 proofs |
| Data engineering infrastructure & open Parquet archival | `$20,000` | Bulk ClinicalTrials.gov XML/JSON & quarterly FAERS processing, CDN/Workers edge |
| Independent biostatistician & formal-methods review bounties | `$15,000` | External validation of 500-trial historical benchmark and finite-sample statistical code |
| Open-access publications, tutorials & reproducibility workshops | `$10,000` | Peer-reviewed submission (*Biostatistics* / *Nature Medicine* Methods), Zenodo/HAL |
| **Total** | **`$150,000`** | **100% MIT / CC BY 4.0 public good** |
