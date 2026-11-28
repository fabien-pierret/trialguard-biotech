/**
 * Strict-CSP browser client for Biotech Crash Radar (/app.js)
 * Zero inline JS, zero innerHTML injection of untrusted HTML (DOM construction via textContent).
 */

function el<K extends keyof HTMLElementTagNameMap>(
  tag: K,
  className?: string,
  text?: string
): HTMLElementTagNameMap[K] {
  const node = document.createElement(tag);
  if (className) node.className = className;
  if (text !== undefined) node.textContent = text;
  return node;
}

function getSelectedMode(): string {
  const checked = document.querySelector<HTMLInputElement>('input[name="audit-mode"]:checked');
  return checked?.value === "live_2026" ? "live_2026" : "pre_readout";
}

function renderAuditResult(data: any): void {
  const card = document.getElementById("result-card")!;
  const gauge = document.getElementById("score-gauge")!;
  const scoreNum = document.getElementById("score-num")!;
  const badge = document.getElementById("overall-badge")!;
  const title = document.getElementById("trial-title")!;
  const meta = document.getElementById("trial-meta")!;
  const summary = document.getElementById("action-summary")!;
  const grid = document.getElementById("pillars-grid")!;
  const hood = document.getElementById("hood-metrics")!;

  const light = String(data.overall_light ?? "ORANGE");
  gauge.className = `gauge ${light}`;
  scoreNum.textContent = String(data.crash_risk_score ?? "--");

  badge.className = `verdict-badge ${light}`;
  badge.textContent =
    light === "RED"
      ? "RED LIGHT — HIGH CLINICAL CRASH RISK"
      : light === "ORANGE"
      ? "ORANGE LIGHT — ELEVATED CAUTION"
      : "GREEN LIGHT — LOW STRUCTURAL RISK";

  const t = data.trial ?? {};
  const tickerStr = t.ticker ? `$${t.ticker} · ` : "";
  title.textContent = `${tickerStr}${t.drug_name || t.nct_id} (${t.company || "Sponsor"})`;

  meta.replaceChildren();
  const chips: string[] = [
    `NCT: ${t.nct_id}`,
    `Indication: ${t.indication}`,
    `Modality: ${t.modality}`,
    t.enrollment ? `N = ${Number(t.enrollment).toLocaleString("en-US")}` : "",
    data.live_feeds?.openfda_faers ? `openFDA FAERS: ${Number(data.live_feeds.openfda_faers.total).toLocaleString("en-US")} reports` : "",
  ].filter(Boolean);
  if (t.historical_outcome) {
    const h = t.historical_outcome;
    const sign = h.event_return_pct >= 0 ? "+" : "";
    chips.push(`Historical Readout (${h.readout_year}): ${h.label} (${sign}${h.event_return_pct}%)`);
  }
  for (const c of chips) {
    meta.appendChild(el("span", "", c));
  }

  summary.textContent = String(data.action_summary ?? "");

  grid.replaceChildren();
  for (const key of ["r1", "r2", "r3", "r4"]) {
    const p = data.pillars?.[key];
    if (!p) continue;
    const box = el("div", `pillar ${p.light}`);
    const top = el("div", "pillar-top");
    top.appendChild(el("div", "pillar-name", p.name));
    top.appendChild(el("span", `light-tag ${p.light}`, `${p.light} · ${Math.round(p.risk * 100)}%`));
    box.appendChild(top);
    box.appendChild(el("div", "pillar-headline", p.headline));
    const ul = el("ul", "pillar-ev");
    for (const ev of p.evidence ?? []) {
      ul.appendChild(el("li", "", String(ev)));
    }
    box.appendChild(ul);
    grid.appendChild(box);
  }

  hood.replaceChildren();
  const fb = data.formal_bounds ?? {};
  const items: Array<[string, string]> = [
    ["Minimax SIPS_∞ (Fréchet LB)", `${(fb.minimax_sips_inf * 100).toFixed(1)}%`],
    ["Conjunctive Noisy-OR", `${(fb.noisy_or_conjunctive * 100).toFixed(1)}%`],
    ["TrialGuard Hybrid H_0.5", `${(fb.hybrid_score * 100).toFixed(1)}%`],
    ["Boole Upper Bound", `${(fb.boole_upper_bound * 100).toFixed(1)}%`],
    ["Naive L1 Linear Baseline", `${(fb.l1_linear_baseline * 100).toFixed(1)}% ${fb.l1_violates_frechet_lower_bound ? "(VIOLATES FRÉCHET)" : ""}`],
    ["Naive L2 Quadratic Baseline", `${(fb.l2_quadratic_baseline * 100).toFixed(1)}% ${fb.l2_violates_frechet_lower_bound ? "(VIOLATES FRÉCHET)" : ""}`],
  ];
  for (const [k, v] of items) {
    const m = el("div", "metric-box");
    m.appendChild(el("div", "k", k));
    m.appendChild(el("div", "v", v));
    hood.appendChild(m);
  }

  card.classList.remove("hidden");
}

async function runAudit(query: string): Promise<void> {
  const loading = document.getElementById("loading-line")!;
  const errBox = document.getElementById("error-box")!;
  const card = document.getElementById("result-card")!;
  errBox.classList.add("hidden");
  loading.classList.remove("hidden");
  try {
    const mode = getSelectedMode();
    const resp = await fetch(`/api/audit?q=${encodeURIComponent(query)}&mode=${encodeURIComponent(mode)}`);
    const data = await resp.json();
    if (!resp.ok) {
      card.classList.add("hidden");
      errBox.textContent = String(data.error ?? "Audit failed.");
      errBox.classList.remove("hidden");
      return;
    }
    renderAuditResult(data);
  } catch (err: any) {
    card.classList.add("hidden");
    errBox.textContent = `Network error: ${err?.message ?? "unable to reach audit API"}`;
    errBox.classList.remove("hidden");
  } finally {
    loading.classList.add("hidden");
  }
}

async function runManski(): Promise<void> {
  const out = document.getElementById("manski-out")!;
  const mu_t = Number((document.getElementById("m-mut") as HTMLInputElement).value);
  const mu_c = Number((document.getElementById("m-muc") as HTMLInputElement).value);
  const d_t = Number((document.getElementById("m-dt") as HTMLInputElement).value);
  const d_c = Number((document.getElementById("m-dc") as HTMLInputElement).value);
  try {
    const resp = await fetch("/api/manski", {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ mu_t, mu_c, d_t, d_c }),
    });
    const d = await resp.json();
    if (!resp.ok) {
      out.textContent = `Error: ${d.error}`;
      return;
    }
    const verdict = d.sign_reversal
      ? "MIRAGE ALERT (Δ_LB ≤ 0: apparent gain is nonparametrically indistinguishable from zero/harm!)"
      : "ROBUST SIGNAL (Δ_LB > 0: treatment benefit survives worst-case missingness.)";
    const gTxt = d.rosenbaum_gamma_star != null ? ` | Rosenbaum Γ* = ${d.rosenbaum_gamma_star}` : "";
    out.textContent = `Observed Δ = ${d.delta_obs >= 0 ? "+" : ""}${d.delta_obs.toFixed(3)} | Sharp Manski ITT Bounds = [${d.delta_lb.toFixed(3)}, ${d.delta_ub.toFixed(3)}] | Width = ${d.width.toFixed(3)}${gTxt} → ${verdict}`;
  } catch (e: any) {
    out.textContent = `Calculation error: ${e?.message ?? "unknown"}`;
  }
}

document.addEventListener("DOMContentLoaded", () => {
  const form = document.getElementById("audit-form") as HTMLFormElement | null;
  const input = document.getElementById("query-input") as HTMLInputElement | null;
  const presets = document.getElementById("preset-bar");
  const manskiForm = document.getElementById("manski-form") as HTMLFormElement | null;

  form?.addEventListener("submit", (e) => {
    e.preventDefault();
    if (input && input.value.trim()) void runAudit(input.value.trim());
  });

  presets?.addEventListener("click", (e) => {
    const btn = (e.target as HTMLElement).closest<HTMLButtonElement>("button[data-q]");
    if (!btn || !input) return;
    const q = btn.dataset.q ?? "";
    input.value = q;
    void runAudit(q);
  });

  document.querySelectorAll<HTMLInputElement>('input[name="audit-mode"]').forEach((el) => {
    el.addEventListener("change", () => {
      if (input && input.value.trim()) void runAudit(input.value.trim());
    });
  });

  manskiForm?.addEventListener("submit", (e) => {
    e.preventDefault();
    void runManski();
  });

  // Initial instant load for $SAVA
  if (input?.value) void runAudit(input.value);
});
