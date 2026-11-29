/**
 * Iceberg-Law HTML Template for Biotech Crash Radar (biotech.wallstreetdebug.com)
 * Strict CSP compliant: zero inline executable JS, zero onclick=, all interactivity in /app.js.
 */

export interface TemplateConfig {
  APP_VERSION: string;
  HUB_URL: string;
  AUDIT_URL: string;
  EVOLVE_URL: string;
  PROOF_URL: string;
  STRIPE_PRO_MONTHLY_URL: string;
  STRIPE_DESK_MONTHLY_URL: string;
  GUMROAD_SUBSCRIBE_URL: string;
  GITHUB_REPO_URL: string;
  PAGES_URL: string;
  ORCID_URL: string;
}

export function renderBiotechHtml(cfg: TemplateConfig): string {
  const jsonLd = JSON.stringify({
    "@context": "https://schema.org",
    "@type": "SoftwareApplication",
    name: "Biotech Crash Radar — TrialGuard Clinical Trial SIPS_infinity Auditor",
    applicationCategory: "FinanceApplication",
    operatingSystem: "Web, Python CLI",
    url: "https://biotech.wallstreetdebug.com",
    codeRepository: cfg.GITHUB_REPO_URL,
    description:
      "Clinical trial failure radar for Nasdaq biotech investors and healthcare funds. Combines live ClinicalTrials.gov API v2, openFDA FAERS toxicity signals, PubChem/RDKit chemistry alerts, and Lean 4 verified minimax SIPS_infinity & Manski-Rosenbaum attrition bounds.",
    author: {
      "@type": "Person",
      name: "Fabien Pierret",
      sameAs: [cfg.ORCID_URL, "https://github.com/fabien-pierret", "https://x.com/SiliconDeskHQ", cfg.HUB_URL],
    },
    offers: [
      { "@type": "Offer", name: "Open-Source Core (MIT)", price: "0", priceCurrency: "USD" },
      { "@type": "Offer", name: "WallStreetDebug Club Pro", price: "29", priceCurrency: "USD" },
      { "@type": "Offer", name: "Quant & Healthcare Desk (5 Seats)", price: "199", priceCurrency: "USD" },
    ],
  });

  return `<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8" />
<meta name="viewport" content="width=device-width,initial-scale=1" />
<title>Biotech Crash Radar — Phase II/III Clinical Trial Risk Score (0–100) | WallStreetDebug</title>
<meta name="description" content="Type any Nasdaq biotech ticker or ClinicalTrials.gov NCT ID to get a clear 0–100 Clinical Crash Risk Score with Green/Orange/Red alerts across p-hacking, dropout mirage, openFDA toxicity, and molecular risk." />
<link rel="canonical" href="https://biotech.wallstreetdebug.com/" />
<link rel="icon" type="image/svg+xml" href="/favicon.svg" />
<link rel="alternate" type="text/plain" title="LLMs AEO Manifest" href="/llms.txt" />
<meta property="og:type" content="website" />
<meta property="og:url" content="https://biotech.wallstreetdebug.com/" />
<meta property="og:title" content="Biotech Crash Radar — Phase II/III Clinical Trial Risk Score (0–100)" />
<meta property="og:description" content="Spot a Phase III biotech -80% crash before readout using live ClinicalTrials.gov v2, openFDA FAERS, PubChem &amp; Manski-Rosenbaum bounds." />
<meta property="og:image" content="https://biotech.wallstreetdebug.com/og-image.png" />
<meta property="og:image:width" content="1200" />
<meta property="og:image:height" content="630" />
<meta name="twitter:card" content="summary_large_image" />
<meta name="twitter:site" content="@SiliconDeskHQ" />
<meta name="twitter:title" content="Biotech Crash Radar — Phase II/III Clinical Trial Risk Score (0–100)" />
<meta name="twitter:description" content="Live ClinicalTrials.gov v2 + openFDA FAERS + PubChem &amp; Lean 4 verified minimax crash scorer for Nasdaq biotech trials." />
<meta name="twitter:image" content="https://biotech.wallstreetdebug.com/og-image.png" />
<script type="application/ld+json">${jsonLd}</script>
<style>
  :root {
    --bg: #080c14; --surface: #101726; --surface-2: #162033; --border: #233048;
    --text: #f8fafc; --muted: #94a3b8; --dim: #64748b;
    --green: #10b981; --orange: #f59e0b; --red: #ef4444; --blue: #38bdf8;
    --mono: ui-monospace, SFMono-Regular, Menlo, Monaco, Consolas, monospace;
  }
  * { box-sizing: border-box; margin: 0; padding: 0; }
  body { background: radial-gradient(circle at 20% 0%, #111c33 0%, var(--bg) 52%); color: var(--text); font-family: -apple-system, BlinkMacSystemFont, "Inter", "Segoe UI", sans-serif; line-height: 1.55; min-height: 100vh; }
  a { color: var(--blue); text-decoration: none; }
  a:hover { text-decoration: underline; }
  .wrap { max-width: 1060px; margin: 0 auto; padding: 20px 18px 72px; }
  header { display: flex; justify-content: space-between; align-items: center; gap: 12px; flex-wrap: wrap; padding-bottom: 18px; border-bottom: 1px solid var(--border); margin-bottom: 28px; }
  .brand { display: flex; align-items: center; gap: 10px; font-weight: 800; font-size: 16px; letter-spacing: -0.01em; color: var(--text); }
  .brand-dot { width: 10px; height: 10px; border-radius: 50%; background: var(--green); box-shadow: 0 0 12px var(--green); }
  .nav-links { display: flex; gap: 14px; flex-wrap: wrap; font-size: 13px; color: var(--muted); }
  .nav-links a { color: var(--muted); }
  .nav-links a:hover { color: var(--text); }
  .hero { text-align: center; max-width: 780px; margin: 0 auto 28px; }
  .eyebrow { display: inline-flex; align-items: center; gap: 8px; font-family: var(--mono); font-size: 11.5px; color: #34d399; background: rgba(16, 185, 129, 0.1); border: 1px solid rgba(16, 185, 129, 0.35); padding: 4px 11px; border-radius: 999px; margin-bottom: 14px; }
  h1 { font-size: clamp(28px, 4.4vw, 44px); font-weight: 850; line-height: 1.1; letter-spacing: -0.025em; margin-bottom: 12px; }
  h1 span { color: var(--red); }
  .subtitle { color: var(--muted); font-size: 16px; margin-bottom: 22px; }
  .search-box { display: flex; gap: 10px; max-width: 660px; margin: 0 auto 14px; background: var(--surface); border: 1px solid var(--border); padding: 8px; border-radius: 14px; box-shadow: 0 12px 30px rgba(0,0,0,0.35); }
  .search-box input { flex: 1; background: transparent; border: none; color: var(--text); font-size: 16px; padding: 10px 12px; outline: none; font-family: var(--mono); }
  .search-box input::placeholder { color: var(--dim); font-family: inherit; }
  .btn { cursor: pointer; border: none; border-radius: 10px; font-weight: 700; font-size: 14px; padding: 11px 20px; transition: transform 0.12s ease, opacity 0.12s ease; display: inline-flex; align-items: center; justify-content: center; gap: 6px; }
  .btn:hover { opacity: 0.92; transform: translateY(-1px); text-decoration: none; }
  .btn-primary { background: linear-gradient(135deg, #10b981, #059669); color: #03150e; }
  .btn-outline { background: var(--surface-2); color: var(--text); border: 1px solid var(--border); }
  .presets { display: flex; flex-wrap: wrap; justify-content: center; gap: 7px; margin-bottom: 12px; }
  .pill { cursor: pointer; font-family: var(--mono); font-size: 12px; padding: 5px 10px; border-radius: 8px; border: 1px solid var(--border); background: var(--surface); color: var(--text); }
  .pill:hover { border-color: var(--blue); }
  .pill.crash { border-color: rgba(239,68,68,0.45); color: #fca5a5; }
  .pill.pass { border-color: rgba(16,185,129,0.45); color: #6ee7b7; }
  .mode-row { display: flex; justify-content: center; gap: 16px; font-size: 12.5px; color: var(--muted); margin-top: 6px; }
  .mode-row label { display: inline-flex; align-items: center; gap: 6px; cursor: pointer; }

  /* Result Card */
  .card { background: var(--surface); border: 1px solid var(--border); border-radius: 16px; padding: 22px; margin-bottom: 22px; }
  .hidden { display: none !important; }
  .status-line { text-align: center; font-family: var(--mono); font-size: 13px; color: var(--blue); padding: 14px; }
  .err-box { background: rgba(239,68,68,0.12); border: 1px solid rgba(239,68,68,0.4); color: #fecaca; padding: 14px 16px; border-radius: 12px; font-size: 14px; margin-bottom: 18px; }
  .score-header { display: grid; grid-template-columns: 180px 1fr; gap: 22px; align-items: center; padding-bottom: 20px; border-bottom: 1px solid var(--border); margin-bottom: 20px; }
  @media (max-width: 680px) { .score-header { grid-template-columns: 1fr; text-align: center; } }
  .gauge { border-radius: 14px; padding: 18px 12px; text-align: center; border: 2px solid var(--border); background: var(--surface-2); }
  .gauge.RED { border-color: var(--red); background: rgba(239,68,68,0.12); }
  .gauge.ORANGE { border-color: var(--orange); background: rgba(245,158,11,0.12); }
  .gauge.GREEN { border-color: var(--green); background: rgba(16,185,129,0.12); }
  .gauge-num { font-size: 52px; font-weight: 900; line-height: 1; font-family: var(--mono); }
  .gauge.RED .gauge-num { color: #f87171; }
  .gauge.ORANGE .gauge-num { color: #fbbf24; }
  .gauge.GREEN .gauge-num { color: #34d399; }
  .gauge-sub { font-size: 11px; text-transform: uppercase; letter-spacing: 0.08em; color: var(--muted); margin-top: 6px; font-family: var(--mono); }
  .verdict-badge { display: inline-block; font-family: var(--mono); font-size: 11.5px; font-weight: 800; padding: 4px 10px; border-radius: 6px; margin-bottom: 8px; }
  .verdict-badge.RED { background: rgba(239,68,68,0.22); color: #fca5a5; }
  .verdict-badge.ORANGE { background: rgba(245,158,11,0.22); color: #fde68a; }
  .verdict-badge.GREEN { background: rgba(16,185,129,0.22); color: #6ee7b7; }
  .trial-title { font-size: 20px; font-weight: 800; margin-bottom: 6px; }
  .trial-meta { font-family: var(--mono); font-size: 12px; color: var(--muted); margin-bottom: 10px; display: flex; flex-wrap: wrap; gap: 10px; }
  .action-summary { font-size: 15px; color: #e2e8f0; background: var(--surface-2); border-left: 3px solid var(--blue); padding: 10px 14px; border-radius: 8px; }

  .pillars-grid { display: grid; grid-template-columns: repeat(2, 1fr); gap: 14px; margin-bottom: 18px; }
  @media (max-width: 720px) { .pillars-grid { grid-template-columns: 1fr; } }
  .pillar { background: var(--surface-2); border: 1px solid var(--border); border-radius: 12px; padding: 15px; border-top: 3px solid var(--border); }
  .pillar.RED { border-top-color: var(--red); }
  .pillar.ORANGE { border-top-color: var(--orange); }
  .pillar.GREEN { border-top-color: var(--green); }
  .pillar-top { display: flex; justify-content: space-between; align-items: center; margin-bottom: 8px; gap: 8px; }
  .pillar-name { font-weight: 750; font-size: 14.5px; }
  .light-tag { font-family: var(--mono); font-size: 11.5px; font-weight: 800; padding: 3px 8px; border-radius: 6px; }
  .light-tag.RED { background: rgba(239,68,68,0.22); color: #fca5a5; }
  .light-tag.ORANGE { background: rgba(245,158,11,0.22); color: #fde68a; }
  .light-tag.GREEN { background: rgba(16,185,129,0.22); color: #6ee7b7; }
  .pillar-headline { font-size: 13.5px; color: #e2e8f0; margin-bottom: 8px; }
  .pillar-ev { list-style: none; font-size: 12.2px; color: var(--muted); }
  .pillar-ev li { padding-left: 12px; position: relative; margin-bottom: 4px; }
  .pillar-ev li::before { content: "›"; position: absolute; left: 0; color: var(--dim); }

  details.hood { background: #0b1120; border: 1px solid var(--border); border-radius: 12px; padding: 14px 16px; }
  details.hood summary { cursor: pointer; font-family: var(--mono); font-size: 12.5px; color: #93c5fd; font-weight: 700; }
  .hood-grid { display: grid; grid-template-columns: repeat(auto-fit, minmax(170px, 1fr)); gap: 10px; margin-top: 12px; }
  .metric-box { background: var(--surface); border: 1px solid var(--border); border-radius: 8px; padding: 10px; font-family: var(--mono); }
  .metric-box .k { font-size: 11px; color: var(--muted); }
  .metric-box .v { font-size: 17px; font-weight: 800; margin-top: 2px; }

  /* Manski Calculator */
  h2 { font-size: 20px; font-weight: 800; margin-bottom: 10px; }
  .section-sub { color: var(--muted); font-size: 14px; margin-bottom: 16px; }
  .calc-grid { display: grid; grid-template-columns: repeat(auto-fit, minmax(140px, 1fr)); gap: 10px; margin-bottom: 12px; }
  .field label { display: block; font-size: 11.5px; color: var(--muted); margin-bottom: 4px; font-family: var(--mono); }
  .field input { width: 100%; background: var(--surface-2); border: 1px solid var(--border); color: var(--text); padding: 8px 10px; border-radius: 8px; font-family: var(--mono); font-size: 13.5px; }
  .calc-out { background: #0b1120; border: 1px solid var(--border); border-radius: 10px; padding: 12px 14px; font-family: var(--mono); font-size: 13px; margin-top: 12px; }

  /* Pricing */
  .pricing { display: grid; grid-template-columns: repeat(3, 1fr); gap: 16px; margin-top: 14px; }
  @media (max-width: 820px) { .pricing { grid-template-columns: 1fr; } }
  .plan { background: var(--surface); border: 1px solid var(--border); border-radius: 16px; padding: 20px; display: flex; flex-direction: column; justify-content: space-between; }
  .plan.featured { border-color: var(--green); box-shadow: 0 0 0 1px rgba(16,185,129,0.25); }
  .plan h3 { font-size: 16px; font-weight: 800; margin-bottom: 6px; }
  .price { font-size: 32px; font-weight: 900; font-family: var(--mono); margin: 8px 0 12px; }
  .price span { font-size: 13px; color: var(--muted); font-weight: 500; }
  .plan ul { list-style: none; font-size: 13.5px; color: #cbd5e1; margin-bottom: 18px; }
  .plan li { margin-bottom: 6px; padding-left: 16px; position: relative; }
  .plan li::before { content: "✓"; position: absolute; left: 0; color: var(--green); font-weight: 800; }

  footer { margin-top: 38px; padding-top: 18px; border-top: 1px solid var(--border); font-size: 12.2px; color: var(--muted); display: flex; flex-direction: column; gap: 8px; }
  .disclaimer { font-size: 11.8px; color: var(--dim); background: rgba(148,163,184,0.06); border: 1px solid var(--border); border-radius: 10px; padding: 10px 14px; }
</style>
</head>
<body>
<div class="wrap">
  <header>
    <div class="brand"><span class="brand-dot"></span> Biotech Crash Radar <span style="font-weight:500;color:var(--muted);font-size:13px;">by WallStreetDebug</span></div>
    <nav class="nav-links">
      <a href="${cfg.HUB_URL}" target="_blank" rel="noopener">WallStreetDebug Hub</a>
      <a href="${cfg.AUDIT_URL}" target="_blank" rel="noopener">Quant Audit</a>
      <a href="${cfg.EVOLVE_URL}" target="_blank" rel="noopener">EvolveGuard</a>
      <a href="${cfg.PROOF_URL}" target="_blank" rel="noopener">Proof-CI</a>
      <a href="${cfg.GITHUB_REPO_URL}" target="_blank" rel="noopener">GitHub (MIT)</a>
      <a href="/llms.txt">llms.txt</a>
    </nav>
  </header>

  <section class="hero">
    <div class="eyebrow">LIVE CLINICALTRIALS.GOV v2 · OPENFDA FAERS · PUBCHEM/RDKIT · LEAN 4 (58 THEOREMS, 0 SORRY)</div>
    <h1>Spot a Phase III Biotech <span>-80% Crash</span> Before Readout.</h1>
    <p class="subtitle">
      Enter any Nasdaq biotech ticker or ClinicalTrials.gov NCT ID. Get a plain-English <strong>0–100 Clinical Crash Risk Score</strong> with Green / Orange / Red lights across 4 independent failure gates — zero PhD jargon on top, machine-checked math under the hood.
    </p>
    <form id="audit-form" class="search-box">
      <input id="query-input" type="text" value="SAVA" placeholder="Ticker (SAVA, BIIB, VRTX, MDGL...) or NCT ID (NCT04994483)" aria-label="Nasdaq Ticker or NCT ID" required />
      <button id="audit-btn" type="submit" class="btn btn-primary">Run Crash Audit</button>
    </form>
    <div class="presets" id="preset-bar">
      <button type="button" class="pill crash" data-q="SAVA">$SAVA (-84% Crash)</button>
      <button type="button" class="pill crash" data-q="FGEN">$FGEN (-83% Crash)</button>
      <button type="button" class="pill crash" data-q="AMLX">$AMLX (-82% Crash)</button>
      <button type="button" class="pill crash" data-q="CRTX">$CRTX (-77% Crash)</button>
      <button type="button" class="pill crash" data-q="BIIB">$BIIB (ARIA Halt)</button>
      <button type="button" class="pill pass" data-q="VRTX">$VRTX (FDA Approval)</button>
      <button type="button" class="pill pass" data-q="MDGL">$MDGL (+268% MASH)</button>
      <button type="button" class="pill pass" data-q="KRTX">$KRTX (+59% KarXT)</button>
    </div>
    <div class="mode-row">
      <label><input type="radio" name="audit-mode" value="pre_readout" checked /> Strictly Pre-Readout (Zero Future Leakage)</label>
      <label><input type="radio" name="audit-mode" value="live_2026" /> Live 2026 Post-Marketing + Results</label>
    </div>
  </section>

  <div id="loading-line" class="status-line hidden">Querying live ClinicalTrials.gov API v2, openFDA FAERS &amp; PubChem...</div>
  <div id="error-box" class="err-box hidden"></div>

  <section id="result-card" class="card hidden">
    <div class="score-header">
      <div id="score-gauge" class="gauge">
        <div id="score-num" class="gauge-num">--</div>
        <div class="gauge-sub">Crash Risk / 100</div>
      </div>
      <div>
        <div id="overall-badge" class="verdict-badge">--</div>
        <div id="trial-title" class="trial-title">--</div>
        <div id="trial-meta" class="trial-meta"></div>
        <div id="action-summary" class="action-summary"></div>
      </div>
    </div>

    <div id="pillars-grid" class="pillars-grid"></div>

    <details class="hood">
      <summary>Under the Hood — Lean 4.36.0 Minimax SIPS_∞ &amp; Fréchet–Boole Proof Receipt (Click to Expand)</summary>
      <div id="hood-metrics" class="hood-grid"></div>
      <p style="font-size:12px;color:var(--muted);margin-top:12px;">
        <strong>Why single red flags cannot be averaged away:</strong> Theorem 1D–1F (machine-checked in standalone Lean 4.36.0, 58 theorems, 0 sorry, kernel-native <code>Lean.collectAxioms</code>) proves that every weighted finite-p L_p scorecard strictly violates Fréchet's lower bound on single-pillar clinical fatalities. TrialGuard enforces the Fréchet–Boole sandwich <code>S_∞(r) ≤ H_0.5(r) ≤ R_OR(r)</code>.
      </p>
    </details>
  </section>

  <section class="card">
    <h2>Interactive Dropout Mirage Calculator (Manski–Rosenbaum)</h2>
    <p class="section-sub">Check whether a biotech's Phase II/III press-release headline survives worst-case missing-patient attrition without untestable MAR/LOCF assumptions.</p>
    <form id="manski-form">
      <div class="calc-grid">
        <div class="field"><label for="m-mut">Treatment Response (μ_T)</label><input id="m-mut" type="number" step="0.01" value="0.56" /></div>
        <div class="field"><label for="m-muc">Control Response (μ_C)</label><input id="m-muc" type="number" step="0.01" value="0.44" /></div>
        <div class="field"><label for="m-dt">Treatment Dropout (d_T)</label><input id="m-dt" type="number" step="0.01" min="0" max="1" value="0.28" /></div>
        <div class="field"><label for="m-dc">Control Dropout (d_C)</label><input id="m-dc" type="number" step="0.01" min="0" max="1" value="0.14" /></div>
      </div>
      <button type="submit" class="btn btn-outline">Test Attrition Mirage</button>
    </form>
    <div id="manski-out" class="calc-out">Observed effect: +0.120 · Click "Test Attrition Mirage" to compute sharp nonparametric bounds.</div>
  </section>

  <section>
    <h2>WallStreetDebug Biotech Plans</h2>
    <p class="section-sub">Transparent plans for retail Nasdaq biotech investors, healthcare hedge funds, and quant research desks.</p>
    <div class="pricing">
      <div class="plan">
        <div>
          <h3>Open-Source Core (MIT)</h3>
          <div class="price">$0<span> / forever</span></div>
          <ul>
            <li>Live ClinicalTrials.gov v2 + openFDA FAERS + PubChem crash score</li>
            <li>24 tracked Nasdaq Phase II/III benchmark trials &amp; Manski calculator</li>
            <li>Open-source Python SDK &amp; 58 Lean 4.36.0 machine-checked theorems</li>
          </ul>
        </div>
        <a class="btn btn-outline" href="${cfg.GITHUB_REPO_URL}" target="_blank" rel="noopener">View GitHub Repo (MIT)</a>
      </div>
      <div class="plan featured">
        <div>
          <h3>WallStreetDebug Club Pro</h3>
          <div class="price">$29<span> / month</span></div>
          <ul>
            <li>Unlimited live ClinicalTrials.gov + openFDA + PubChem crash scans</li>
            <li>Pre-readout Phase II/III catalyst watchlist &amp; Manski–Rosenbaum audit</li>
            <li>Full access across the WallStreetDebug Suite (Biotech, Audit, Evolve, Proof, PQ)</li>
          </ul>
        </div>
        <a class="btn btn-primary" href="${cfg.STRIPE_PRO_MONTHLY_URL}" target="_blank" rel="noopener">Start Club Pro ($29/mo)</a>
      </div>
      <div class="plan">
        <div>
          <h3>Quant Desk (5 Seats)</h3>
          <div class="price">$199<span> / month</span></div>
          <ul>
            <li>5-seat fund license + full JSON REST API access (<code>/api/audit</code>)</li>
            <li>Automated Phase II/III protocol-amendment &amp; FAERS PRR surveillance</li>
            <li>MIT Python SDK (<code>trialguard</code>) + RDKit PAINS/Brenk &amp; AlphaGenome AVI bridge</li>
          </ul>
        </div>
        <a class="btn btn-outline" href="${cfg.STRIPE_DESK_MONTHLY_URL}" target="_blank" rel="noopener">Start Quant Desk ($199/mo)</a>
      </div>
    </div>
  </section>

  <footer>
    <div class="disclaimer">
      <strong>Important Scientific &amp; Financial Disclaimer:</strong> Biotech Crash Radar (<code>trialguard</code>) is an open-source statistical, pharmacovigilance, and cheminformatics research tool. It provides <strong>no investment advice</strong>, <strong>no medical advice</strong>, and <strong>no clinical diagnosis</strong>. Live public datasets are retrieved from ClinicalTrials.gov API v2, openFDA FAERS, and PubChem PUG REST (please respect each database's terms of use).
    </div>
    <div>
      Built by <strong>Fabien Pierret</strong> (<a href="${cfg.ORCID_URL}" target="_blank" rel="noopener">ORCID 0009-0001-1223-2170</a>) ·
      <a href="${cfg.HUB_URL}" target="_blank" rel="noopener">WallStreetDebug Hub</a> ·
      <a href="${cfg.GITHUB_REPO_URL}" target="_blank" rel="noopener">GitHub (MIT)</a> ·
      <a href="https://x.com/SiliconDeskHQ" target="_blank" rel="noopener">@SiliconDeskHQ</a> ·
      <a href="${cfg.PAGES_URL}" target="_blank" rel="noopener">Preprint &amp; Figures</a> ·
      <a href="/llms.txt">llms.txt</a> ·
      v${cfg.APP_VERSION}
    </div>
  </footer>
</div>
<script type="module" src="/app.js"></script>
</body>
</html>`;
}
