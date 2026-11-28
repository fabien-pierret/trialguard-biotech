#!/usr/bin/env python3
"""Build & rigorously validate the 3 X Launch Waves for TrialGuard (@Jeff2k3y).

Enforces strictly:
  - 3 dark-terminal 2500x1000 (5:2) cover PNGs (`01_couverture_5x2.png`)
  - 3 Unicode-clean X Articles (ZERO raw $LaTeX$ delimiters)
  - 3 Threads x 9 posts = 27/27 posts <= 280 X-weighted chars (URLs counted as 23 chars)
  - ZERO links in Post 1 of EVERY wave
"""

from __future__ import annotations

import json
import re
import shutil
from pathlib import Path
from typing import Dict, List

from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "lancement_X"
FIGS = ROOT / "sim" / "figures"

URL_RE = re.compile(r"https?://\S+")


def x_weighted_len(text: str) -> int:
    """Twitter/X weighted character count (every URL counts as 23 chars)."""
    return len(URL_RE.sub("X" * 23, text))


def load_font(size: int, bold: bool = False) -> ImageFont.FreeTypeFont:
    candidates = [
        "/System/Library/Fonts/Supplemental/Arial Bold.ttf" if bold else "/System/Library/Fonts/Supplemental/Arial.ttf",
        "/System/Library/Fonts/Helvetica.ttc",
        "/Library/Fonts/Arial.ttf",
    ]
    for c in candidates:
        if Path(c).exists():
            try:
                return ImageFont.truetype(c, size)
            except Exception:
                pass
    return ImageFont.load_default()


def render_cover_5x2(out_path: Path, eyebrow: str, title_line1: str, title_line2: str, stat_line: str, accent_rgb=(16, 185, 129)) -> None:
    W, H = 2500, 1000
    img = Image.new("RGB", (W, H), (8, 12, 20))
    draw = ImageDraw.Draw(img)

    # Subtle architectural grid
    for x in range(0, W, 100):
        draw.line([(x, 0), (x, H)], fill=(20, 30, 48), width=1)
    for y in range(0, H, 100):
        draw.line([(0, y), (W, y)], fill=(20, 30, 48), width=1)

    # Accent vertical bar & corner badges
    draw.rectangle([(110, 140), (128, 860)], fill=accent_rgb)
    draw.rectangle([(110, 140), (2390, 144)], fill=(35, 48, 72))
    draw.rectangle([(110, 856), (2390, 860)], fill=(35, 48, 72))

    f_eye = load_font(38, bold=True)
    f_h1 = load_font(104, bold=True)
    f_stat = load_font(44, bold=False)
    f_foot = load_font(34, bold=True)

    draw.text((180, 195), eyebrow, fill=accent_rgb, font=f_eye)
    draw.text((180, 300), title_line1, fill=(248, 250, 252), font=f_h1)
    draw.text((180, 435), title_line2, fill=(239, 68, 68) if accent_rgb == (239, 68, 68) else (56, 189, 248), font=f_h1)
    draw.text((180, 620), stat_line, fill=(203, 213, 225), font=f_stat)
    draw.text((180, 770), "@Jeff2k3y  |  WallStreetDebug  |  Lean 4.36.0 (58 Theorems, 0 sorry)  |  biotech.wallstreetdebug.com", fill=(148, 163, 184), font=f_foot)

    out_path.parent.mkdir(parents=True, exist_ok=True)
    img.save(out_path, format="PNG", optimize=True)


WAVES: List[Dict] = [
    {
        "slug": "vague_1_biotech_crash_radar_minimax",
        "accent": (239, 68, 68),
        "eyebrow": "BIOTECH CRASH RADAR · LEAN 4.36.0 · 24 REAL NASDAQ TRIALS",
        "t1": "Why Weighted Risk Averages Miss",
        "t2": "-83% Phase III Biotech Crashes",
        "stat": "TrialGuard SIPS∞: 12/12 real crashes flagged at 0% false alarm (vs 8/12 for linear L1)",
        "figures": ["fig1_frechet_minimax_vs_lp_dilution.png", "fig4_nasdaq_24_retrospective_benchmark.png"],
        "article_title": "Why Weighted Averages Miss -83% Phase III Biotech Crashes (And How Lean 4 Fixes It)",
        "article_body": """A Phase III biotech trial does not fail on average. It fails if ANY ONE critical gate breaks.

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

Research and statistical auditing software only—not investment advice or medical advice.""",
        "thread": [
            "A Phase III biotech trial does not fail on average.\n\nIt crashes -83% overnight if ANY ONE gate breaks: p-hacking, patient dropout, organ toxicity, or unvalidated chemistry.\n\nLinear scorecards dilute fatal flaws by 4x. Here is the Lean 4 proof and 24-trial Nasdaq audit.",
            "We formalized clinical crash gating in standalone Lean 4.36.0 (58 theorems, 0 sorry, kernel-checked via Lean.collectAxioms).\n\nTheorem 1 proves EVERY weighted L_p marginal-risk average strictly violates Fréchet's lower bound on a single-pillar fatality.",
            "With 4 clinical pillars, an equal-weight L₁ average turns a 100% single-pillar fatality into a 25% 'safe' score.\n\nAcross 1,500 simulated single-pillar hazards at a 60% Red alert gate:\n- L₁ linear misses 100%\n- L₂ misses 100%\n- TrialGuard SIPS∞ misses 0%",
            "We tested this on 24 REAL historical Nasdaq Phase II/III trials harvested live from ClinicalTrials.gov v2, openFDA FAERS, PubChem, ChEMBL, and RDKit:\n\n12 real crashes (SAVA, FGEN, AMLX, CRTX, ATHA, BIIB, PRTA, NKTR, ICPT, INCY, CERE, ALKS) vs 12 FDA approvals.",
            "Zero future leakage: openFDA FAERS was date-bounded strictly BEFORE each trial's readout year, and post-results status was excluded.\n\nOn the EXACT SAME 4 pillars:\n- Linear L₁ missed 4/12 crashes (FGEN -83%, AMLX -82%)\n- TrialGuard caught 12/12 at 0% false alarm.",
            "Look at the portfolio impact:\n\nMean readout move of trials passed by Linear L₁: +27.29%.\nPassed by Quadratic L₂: +43.92%.\nPassed by TrialGuard Hybrid H₀.₅: +54.49% (avoiding -55.02% average crashes).",
            "We also tested unfiltered 2026 post-marketing FAERS data to audit temporal leakage.\n\nResult: approved drugs for fatal diseases (MASH cirrhosis, renal cancer) accumulate post-marketing deaths, pushing false alarms from 0% to 16.7%. Date cutoffs matter.",
            "We hid 100% of the Lean 4 math under the hood.\n\nType any Nasdaq ticker ($SAVA, $FGEN, $VRTX, $MDGL) or live ClinicalTrials.gov NCT ID to get a 0–100 Clinical Crash Risk Score and 4 clear Green/Orange/Red lights.",
            "Try the live Biotech Crash Radar or inspect the MIT Python package & Lean 4 proofs:\n\nLive app: https://biotech.wallstreetdebug.com\nMIT code & 58 Lean 4 proofs: https://github.com/fabien-pierret/trialguard-biotech\n\n(Research tool only — not financial or medical advice.)",
        ],
    },
    {
        "slug": "vague_2_manski_attrition_phacking_mirage",
        "accent": (56, 189, 248),
        "eyebrow": "MANSKI ATTRITION BOUNDS · ROSENBAUM Γ* · CLINICALTRIALS.GOV",
        "t1": "How 28% Patient Dropout Turns",
        "t2": "a +20% Phase II Win Into a Mirage",
        "stat": "Lean 4 exact Manski sign-reversal IFF + 2D Frozen-Protocol alpha-spending (< 5% FWER)",
        "figures": ["fig2_manski_rosenbaum_phase_diagram.png", "fig3_endpoint_switching_fwer_control.png"],
        "article_title": "The Phase II Efficacy Mirage: How Dropout and Subgroup Dredging Trigger -80% Phase III Crashes",
        "article_body": """Every biotech investor has seen this press release: a small Phase II trial reports a glowing '+15% responder gain' or a 'statistically significant p = 0.03 subgroup,' the stock doubles, and two years later Phase III implodes -80%.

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

Test any Phase II/III readout with the free interactive Dropout Mirage Calculator on https://biotech.wallstreetdebug.com and inspect the MIT code at https://github.com/fabien-pierret/trialguard-biotech.""",
        "thread": [
            "How does a biotech post a '+20% Phase II win' and still crash -80% in Phase III?\n\nUsually two hidden statistical traps: differential patient dropout and unadjusted endpoint switching.\n\nWe built a free assumption-free mirage detector backed by 58 Lean 4 proofs.",
            "Trap 1: The Manski Attrition Mirage.\n\nTake a trial claiming 60% treatment vs 40% control response (+20% headline win), with 30% treatment dropout vs 10% control dropout.\n\nDrop untestable 'missing-at-random' assumptions and the sharp Intent-to-Treat lower bound falls to -4%.",
            "We proved the exact nonparametric Manski sign-reversal IFF criterion in Lean 4.36.0 (including shift invariance for lower-is-better clinical scales like ADAS-Cog in Alzheimer's).\n\nWhen Δ_LB ≤ 0, the headline win cannot be separated from zero or harm.",
            "Look at live dropout extracted directly from ClinicalTrials.gov API v2 participant flow across our 24 Nasdaq trials:\n\nCrashes: BIIB 48%, INCY 44%, CRTX 40%, ATHA 36%, CERE 30%, SAVA 23%.\nApprovals: VRTX 1.5%, BMRN 3.3%, MRNA 3.6%, ARGX 4.8%.",
            "Trap 2: Single-arm external controls & post-randomization subgroup rescues.\n\nOur Lean 4 Theorem 2G gives the exact Rosenbaum hidden-bias collapse threshold Γ* = p_T(1-p_C)/(p_C(1-p_T)).\n\nWeak rescues collapse at Γ* = 1.27–1.62. Vertex CFTR survives to Γ* = 20.75.",
            "Trap 3: Baseline subgroup dredging & primary-endpoint switching.\n\nScreen 14 endpoints/subgroups at p < 0.05 on a pure placebo drug and the false-positive rate explodes past 51% (62.4% at M = 20 in 500 Monte Carlo runs).",
            "Our Lean 4 Theorem 3F formalizes 2D Frozen-Protocol Geometric Alpha-Spending anchored to initial ClinicalTrials.gov registration.\n\nAcross 500 null trials up to 20 amendment rounds, empirical FWER stays flat at 3.2% (strictly below the 5.0% ceiling).",
            "You can test any biotech Phase II/III readout right now in 5 seconds:\n\nEnter treatment response, control response, and both dropout rates in our live Manski–Rosenbaum Mirage Calculator, or run `trialguard manski` from the terminal.",
            "Interactive Manski Mirage Calculator & Live Radar: https://biotech.wallstreetdebug.com\nOpen-source MIT Python CLI & Lean 4 proofs: https://github.com/fabien-pierret/trialguard-biotech\n\n(Statistical research tool only — not investment or medical advice.)",
        ],
    },
    {
        "slug": "vague_3_openfda_rdkit_live_radar_opensource",
        "accent": (16, 185, 129),
        "eyebrow": "OPENFDA FAERS · RDKIT · CHEMBL · ALPHAGENOME · OPEN SOURCE MIT",
        "t1": "4 Live Biomedical APIs Fused Into",
        "t2": "One Open-Source Biotech Crash Radar",
        "stat": "ClinicalTrials.gov v2 + openFDA FAERS + PubChem/ChEMBL + RDKit + optional AlphaGenome AVI",
        "figures": ["fig5_multimodal_4pillar_nasdaq_heatmap.png", "fig6_rdkit_pfizer375_and_faers_prr.png"],
        "article_title": "Fusing ClinicalTrials.gov, openFDA FAERS, RDKit, and Human Genetics Into an Open Biotech Auditor",
        "article_body": """Public biomedical data is extraordinary—ClinicalTrials.gov API v2, openFDA FAERS, ChEMBL, PubChem, RDKit, and AlphaGenome are all open or accessible via API—yet biotech due diligence is still trapped behind expensive paywalls and opaque heuristics.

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
- Preprint & 300 DPI Figures: https://fabien-pierret.github.io/trialguard-biotech/""",
        "thread": [
            "Public science databases already hold the warning signs of most Phase III biotech crashes.\n\nNobody fuses ClinicalTrials.gov, openFDA FAERS, RDKit chemistry, and human genetics under a formally verified risk engine.\n\nSo we built it and open-sourced the core.",
            "Meet TrialGuard (Biotech Crash Radar): 4 live biomedical pillars, 58 machine-checked Lean 4.36.0 theorems (0 sorry), and zero jargon on screen.\n\nType a Nasdaq ticker or live NCT ID -> get a 0–100 Crash Risk Score + 4 traffic lights.",
            "Pillar 1 (ClinicalTrials.gov API v2): counts primary/secondary outcomes, checks blinding/randomization, and audits endpoint switching & subgroup multiplicity via Šidák FWER and Frozen-Protocol alpha-spending.",
            "Pillar 2 (Manski–Rosenbaum): extracts exact STARTED vs COMPLETED arm attrition from ClinicalTrials.gov and runs assumption-free worst-case ITT bounds plus population 2×2 Rosenbaum Γ* sensitivity.",
            "Pillar 3 (openFDA FAERS): computes live Proportional Reporting Ratios (PRR) with Haldane–Anscombe +0.5 smoothing (exact rational equivalence proved in Lean 4 Theorem 4A) and strict pre-readout date cutoffs.",
            "Pillar 4 (RDKit + ChEMBL + Genetics): computes cLogP, TPSA, Pfizer 3/75 zone, and PAINS/Brenk alerts for small molecules—while routing biologics/RNA/gene therapies to human genetic target validation (Minikel et al. Nature 2024).",
            "Optional AlphaGenome Atlas hook: when ALPHAGENOME_API_KEY is set, TrialGuard integrates research-only functional variant scores (AVI Phred) to refine target validation—strictly non-diagnostic and neutral when absent.",
            "Full reproducibility: all 24 live-harvested Nasdaq Phase II/III trials, raw JSON provenance, 6 publication 300-DPI figures, and the camera-ready preprint (Zenodo DOI #8 / HAL) run in one command.",
            "Run a live ticker or NCT scan now:\n\nWeb Radar: https://biotech.wallstreetdebug.com\nMIT Code & Lean 4: https://github.com/fabien-pierret/trialguard-biotech\nPreprint & Figures: https://fabien-pierret.github.io/trialguard-biotech/",
        ],
    },
]


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    plan_lines = [
        "# Plan de Publication 𝕏 — 3 Vagues `TrialGuard / Biotech Crash Radar` (`@Jeff2k3y`)\n",
        "> **Standard validé :** `0` lien dans le Post 1 de chaque thread · **`27/27` posts `≤ 280` caractères 𝕏** · 3 couvertures `2500×1000` (`5:2`) · 6 figures 300 DPI · Zéro `$LaTeX$` brut.\n",
        "| Vague | Dossier | Angle éditorial | Figures jointes | Règle Post 1 |",
        "| :---: | :--- | :--- | :--- | :---: |",
    ]
    total_posts = 0
    max_len = 0

    for idx, w in enumerate(WAVES, 1):
        wdir = OUT / w["slug"]
        wdir.mkdir(parents=True, exist_ok=True)
        render_cover_5x2(wdir / "01_couverture_5x2.png", w["eyebrow"], w["t1"], w["t2"], w["stat"], accent_rgb=w["accent"])

        for fig_name in w["figures"]:
            src = FIGS / fig_name
            assert src.exists(), f"Missing figure {src}"
            shutil.copy2(src, wdir / fig_name)

        # Validate zero $LaTeX$ in article
        assert not re.search(r"\$[^0-9\s][^$]+\$", w["article_body"]), f"Raw LaTeX found in {w['slug']} article!"

        article_md = f"# {w['article_title']}\n\n{w['article_body']}\n"
        (wdir / "ARTICLE_COMPLET.md").write_text(article_md, encoding="utf-8")
        (wdir / "ARTICLE_PRET_A_COLLER.txt").write_text(f"{w['article_title']}\n\n{w['article_body']}\n", encoding="utf-8")
        html_paras = "".join(f"<p>{p.replace(chr(10), '<br/>')}</p>\n" for p in w["article_body"].split("\n\n"))
        (wdir / "ARTICLE_CORPS_PRET_A_COPIER.html").write_text(
            f"<!doctype html><html><meta charset='utf-8'><body><h1>{w['article_title']}</h1>\n{html_paras}</body></html>\n",
            encoding="utf-8",
        )

        # Validate every thread post strictly
        posts = w["thread"]
        assert len(posts) == 9, f"Expected 9 posts in {w['slug']}"
        assert not URL_RE.search(posts[0]), f"FAIL: Link found in Post 1 of {w['slug']}!"

        md_parts = [f"# Thread 𝕏 — Vague {idx} (`@Jeff2k3y`)\n"]
        txt_parts = []
        post_stats = []
        for pidx, post in enumerate(posts, 1):
            wlen = x_weighted_len(post)
            assert wlen <= 280, f"FAIL: {w['slug']} Post {pidx} has {wlen} > 280 X-chars:\n{post}"
            total_posts += 1
            max_len = max(max_len, wlen)
            post_stats.append({"post": pidx, "x_weighted_chars": wlen, "has_link": bool(URL_RE.search(post))})
            md_parts.append(f"## Post {pidx}/9 ({wlen}/280 car.)\n\n{post}\n")
            txt_parts.append(f"--- POST {pidx}/9 ({wlen}/280) ---\n{post}\n")

        (wdir / "THREAD_X_COMPLET.md").write_text("\n".join(md_parts), encoding="utf-8")
        (wdir / "THREAD_X_PRET_A_POSTER.txt").write_text("\n".join(txt_parts), encoding="utf-8")
        (wdir / "metadata.json").write_text(
            json.dumps(
                {
                    "wave": idx,
                    "slug": w["slug"],
                    "account": "@Jeff2k3y",
                    "title": w["article_title"],
                    "cover": "01_couverture_5x2.png",
                    "figures": w["figures"],
                    "post_count": len(posts),
                    "post1_has_link": False,
                    "posts": post_stats,
                },
                indent=2,
            ),
            encoding="utf-8",
        )
        plan_lines.append(f"| **{idx}** | `{w['slug']}/` | {w['article_title']} | {', '.join(f'`{f}`' for f in w['figures'])} | **0 lien ✅** |")

    (OUT / "00_PLAN_PUBLICATION_3_VAGUES.md").write_text("\n".join(plan_lines) + "\n", encoding="utf-8")
    print(f"PASS: 3 X waves built & verified ({total_posts}/27 posts <= {max_len}/280 X-chars, 0 links in Post 1, 3 covers 2500x1000).")


if __name__ == "__main__":
    main()
