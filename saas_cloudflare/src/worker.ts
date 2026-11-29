/**
 * Cloudflare Worker Entrypoint — Biotech Crash Radar / TrialGuard Edge Auditor
 * Custom Domain: https://biotech.wallstreetdebug.com
 * Live Edge Integrations: ClinicalTrials.gov REST API v2 + openFDA FAERS + PubChem PUG REST
 */

import { CLIENT_BUNDLE_JS, LLMS_TXT, OG_IMAGE_B64 } from "./generated/assets.ts";
import { NASDAQ_COHORT, lookupCohort } from "./data/cohort.ts";
import {
  aggregateTrialVerdict,
  manskiBounds,
  rosenbaumCriticalGamma,
  scorePillar1,
  scorePillar2,
  scorePillar3,
  scorePillar4,
} from "./math/trialguard.ts";
import { renderBiotechHtml } from "./ui/template.ts";

export interface WorkerEnv {
  APP_VERSION?: string;
  HUB_URL?: string;
  AUDIT_URL?: string;
  EVOLVE_URL?: string;
  PROOF_URL?: string;
  STRIPE_PRO_MONTHLY_URL?: string;
  STRIPE_DESK_MONTHLY_URL?: string;
  GUMROAD_SUBSCRIBE_URL?: string;
  GITHUB_REPO_URL?: string;
  PAGES_URL?: string;
  ORCID_URL?: string;
}

const SECURITY_HEADERS: Record<string, string> = {
  "X-Content-Type-Options": "nosniff",
  "X-Frame-Options": "DENY",
  "Referrer-Policy": "strict-origin-when-cross-origin",
  "Permissions-Policy": "camera=(), microphone=(), geolocation=()",
};

const STRICT_CSP =
  "default-src 'self'; script-src 'self'; style-src 'self' 'unsafe-inline'; img-src 'self' data:; connect-src 'self'; frame-ancestors 'none'; base-uri 'self'; form-action 'self'";

const FAVICON_SVG = `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 64 64"><rect width="64" height="64" rx="14" fill="#090d16"/><circle cx="32" cy="32" r="22" fill="none" stroke="#10b981" stroke-width="3.5" stroke-dasharray="9 5"/><circle cx="32" cy="32" r="11" fill="none" stroke="#ef4444" stroke-width="3.5"/><circle cx="32" cy="32" r="4" fill="#10b981"/></svg>`;

const OG_IMAGE_BYTES = Uint8Array.from(atob(OG_IMAGE_B64), (c) => c.charCodeAt(0));

const SITEMAP_XML = `<?xml version="1.0" encoding="UTF-8"?>
<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">
  <url>
    <loc>https://biotech.wallstreetdebug.com/</loc>
    <lastmod>2026-11-29</lastmod>
    <changefreq>weekly</changefreq>
    <priority>1.0</priority>
  </url>
</urlset>
`;

const SEVERE_KEYWORDS = [
  "HEPAT", "LIVER", "TRANSAMINASE", "AMYLOID RELATED IMAGING", "CEREBRAL OEDEMA",
  "CARDIAC", "QT PROLONG", "MYOCARDITIS", "NEUTROPENIA", "DEATH", "FATAL",
  "SEPSIS", "ANAPHYLAXIS", "CAPILLARY LEAK", "CYTOKINE RELEASE",
];

function finalizeResponse(request: Request, response: Response): Response {
  const url = new URL(request.url);
  const isWorkersDev = url.hostname.endsWith(".workers.dev");
  const isHead = request.method === "HEAD";
  if (!isWorkersDev && !isHead) return response;
  const headers = new Headers(response.headers);
  if (isWorkersDev) {
    headers.set("X-Robots-Tag", "noindex, nofollow");
  }
  return new Response(isHead ? null : response.body, {
    status: response.status,
    statusText: response.statusText,
    headers,
  });
}

function jsonResponse(body: unknown, status = 200): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: {
      "Content-Type": "application/json; charset=utf-8",
      "Access-Control-Allow-Origin": "*",
      "Access-Control-Allow-Methods": "GET, HEAD, POST, OPTIONS",
      "Access-Control-Allow-Headers": "Content-Type",
      ...SECURITY_HEADERS,
    },
  });
}

async function fetchJsonSafe(url: string, timeoutMs = 6000): Promise<any | null> {
  const ctrl = new AbortController();
  const timer = setTimeout(() => ctrl.abort(), timeoutMs);
  try {
    const resp = await fetch(url, {
      signal: ctrl.signal,
      headers: { "User-Agent": "TrialGuard-Biotech-Edge/0.1.0", Accept: "application/json" },
    });
    if (!resp.ok) return null;
    return await resp.json();
  } catch {
    return null;
  } finally {
    clearTimeout(timer);
  }
}

async function fetchLiveCtGov(nctId: string) {
  const study = await fetchJsonSafe(`https://clinicaltrials.gov/api/v2/studies/${encodeURIComponent(nctId)}`);
  if (!study) return null;
  const ps = study.protocolSection ?? {};
  const rs = study.resultsSection ?? {};
  const idm = ps.identificationModule ?? {};
  const sm = ps.statusModule ?? {};
  const dm = ps.designModule ?? {};
  const om = ps.outcomesModule ?? {};
  const sp = ps.sponsorCollaboratorsModule?.leadSponsor ?? {};
  const cm = ps.conditionsModule ?? {};
  const am = ps.armsInterventionsModule ?? {};

  // Exact match on STARTED / COMPLETED milestones (never substring match NOT COMPLETED)
  let live_d_t: number | null = null;
  let live_d_c: number | null = null;
  const pfm = rs.participantFlowModule ?? {};
  const periods = pfm.periods ?? [];
  if (periods.length > 0) {
    const started: Record<string, number> = {};
    const completed: Record<string, number> = {};
    const groupTitles: Record<string, string> = {};
    for (const g of pfm.groups ?? []) groupTitles[g.id ?? ""] = String(g.title ?? "");
    for (const ms of periods[0].milestones ?? []) {
      const mtype = String(ms.type ?? "").trim().toUpperCase();
      for (const a of ms.achievements ?? []) {
        const gid = String(a.groupId ?? "");
        const num = Number(a.numSubjects ?? 0);
        if (mtype === "STARTED") started[gid] = num;
        else if (mtype === "COMPLETED") completed[gid] = num;
      }
    }
    const drops: Array<{ title: string; drop: number }> = [];
    for (const [gid, n0] of Object.entries(started)) {
      if (n0 > 0 && gid in completed) {
        drops.push({ title: groupTitles[gid] ?? gid, drop: Math.max(0, Math.min(1, (n0 - completed[gid]) / n0)) });
      }
    }
    if (drops.length >= 2) {
      const ctrl = drops.filter((x) => /placebo|control|everolimus|nivolumab/i.test(x.title));
      const trt = drops.filter((x) => !ctrl.includes(x));
      if (ctrl.length && trt.length) {
        live_d_t = Math.max(...trt.map((x) => x.drop));
        live_d_c = Math.min(...ctrl.map((x) => x.drop));
      } else {
        live_d_t = Math.max(...drops.map((x) => x.drop));
        live_d_c = Math.min(...drops.map((x) => x.drop));
      }
    }
  }

  let live_sae_t: number | null = null;
  let live_sae_c: number | null = null;
  const eventGroups = rs.adverseEventsModule?.eventGroups ?? [];
  const saes: Array<{ title: string; rate: number }> = [];
  for (const eg of eventGroups) {
    const risk = Number(eg.seriousNumAtRisk ?? 0);
    const aff = Number(eg.seriousNumAffected ?? 0);
    if (risk > 0) saes.push({ title: String(eg.title ?? ""), rate: aff / risk });
  }
  if (saes.length >= 2) {
    const ctrl = saes.filter((x) => /placebo|control|everolimus|nivolumab/i.test(x.title));
    const trt = saes.filter((x) => !ctrl.includes(x));
    if (ctrl.length && trt.length) {
      live_sae_t = Math.max(...trt.map((x) => x.rate));
      live_sae_c = Math.min(...ctrl.map((x) => x.rate));
    } else {
      live_sae_t = Math.max(...saes.map((x) => x.rate));
      live_sae_c = Math.min(...saes.map((x) => x.rate));
    }
  }

  return {
    nct_id: idm.nctId ?? nctId,
    brief_title: idm.briefTitle ?? "",
    sponsor: sp.name ?? "",
    overall_status: sm.overallStatus ?? "",
    phases: dm.phases ?? [],
    enrollment: dm.enrollmentInfo?.count ?? null,
    allocation: String(dm.designInfo?.allocation ?? "").toUpperCase(),
    masking: String(dm.designInfo?.maskingInfo?.masking ?? "").toUpperCase(),
    primary_outcome_count: (om.primaryOutcomes ?? []).length,
    secondary_outcome_count: (om.secondaryOutcomes ?? []).length,
    conditions: cm.conditions ?? [],
    interventions: (am.interventions ?? []).map((x: any) => ({ type: x.type ?? "", name: x.name ?? "" })),
    has_results: Boolean(study.hasResults),
    live_d_t,
    live_d_c,
    live_sae_t,
    live_sae_c,
  };
}

async function fetchLiveOpenFda(drugQuery: string, cutoffYear?: number) {
  const baseQ = `patient.drug.medicinalproduct:"${drugQuery.trim().toUpperCase()}"`;
  const q = cutoffYear ? `${baseQ}+AND+receivedate:[20040101+TO+${cutoffYear}1231]` : baseQ;
  const encQ = encodeURIComponent(q).replace(/%2B/g, "+").replace(/%3A/g, ":").replace(/%22/g, '"');
  const [tot, ser, fat, rx] = await Promise.all([
    fetchJsonSafe(`https://api.fda.gov/drug/event.json?search=${encQ}&limit=1`),
    fetchJsonSafe(`https://api.fda.gov/drug/event.json?search=${encQ}+AND+serious:1&limit=1`),
    fetchJsonSafe(`https://api.fda.gov/drug/event.json?search=${encQ}+AND+seriousnessdeath:1&limit=1`),
    fetchJsonSafe(`https://api.fda.gov/drug/event.json?search=${encQ}&count=patient.reaction.reactionmeddrapt.exact&limit=8`),
  ]);
  const total = Number(tot?.meta?.results?.total ?? 0);
  const serious = Number(ser?.meta?.results?.total ?? 0);
  const fatal = Number(fat?.meta?.results?.total ?? 0);
  const top_reactions: Array<{ term: string; count: number }> = (rx?.results ?? []).slice(0, 5).map((r: any) => ({
    term: String(r.term ?? ""),
    count: Number(r.count ?? 0),
  }));
  let severe_organ = 0;
  for (const r of top_reactions) {
    if (SEVERE_KEYWORDS.some((kw) => r.term.toUpperCase().includes(kw))) severe_organ += r.count;
  }
  return { total, serious, fatal, severe_organ: Math.min(total, severe_organ), top_reactions };
}

async function fetchLivePubChem(chemName: string) {
  const enc = encodeURIComponent(chemName.trim());
  const data = await fetchJsonSafe(
    `https://pubchem.ncbi.nlm.nih.gov/rest/pug/compound/name/${enc}/property/CanonicalSMILES,ConnectivitySMILES,MolecularWeight,XLogP,TPSA,HBondDonorCount,HBondAcceptorCount/JSON`
  );
  const p = data?.PropertyTable?.Properties?.[0];
  if (!p) return null;
  const mw = p.MolecularWeight != null ? Number(p.MolecularWeight) : null;
  const clogp = p.XLogP != null ? Number(p.XLogP) : null;
  const tpsa = p.TPSA != null ? Number(p.TPSA) : null;
  const hbd = p.HBondDonorCount != null ? Number(p.HBondDonorCount) : 0;
  const hba = p.HBondAcceptorCount != null ? Number(p.HBondAcceptorCount) : 0;
  const lip =
    (mw != null && mw > 500 ? 1 : 0) +
    (clogp != null && clogp > 5 ? 1 : 0) +
    (hbd > 5 ? 1 : 0) +
    (hba > 10 ? 1 : 0);
  return {
    cid: p.CID ?? null,
    smiles: p.CanonicalSMILES ?? p.ConnectivitySMILES ?? null,
    mw,
    clogp,
    tpsa,
    lipinski_violations: lip,
  };
}

export default {
  async fetch(request: Request, env: WorkerEnv): Promise<Response> {
    const resp = await handleRequest(request, env);
    return finalizeResponse(request, resp);
  },
};

async function handleRequest(request: Request, env: WorkerEnv): Promise<Response> {
  const url = new URL(request.url);
  const path = url.pathname;

  if (request.method === "OPTIONS") {
    return new Response(null, {
      status: 204,
      headers: {
        "Access-Control-Allow-Origin": "*",
        "Access-Control-Allow-Methods": "GET, HEAD, POST, OPTIONS",
        "Access-Control-Allow-Headers": "Content-Type",
      },
    });
  }

  const isGetOrHead = request.method === "GET" || request.method === "HEAD";

  if (isGetOrHead && (path === "/" || path === "/index.html")) {
    const html = renderBiotechHtml({
      APP_VERSION: env.APP_VERSION ?? "0.1.0",
      HUB_URL: env.HUB_URL ?? "https://wallstreetdebug.com",
      AUDIT_URL: env.AUDIT_URL ?? "https://audit.wallstreetdebug.com",
      EVOLVE_URL: env.EVOLVE_URL ?? "https://evolve.wallstreetdebug.com",
      PROOF_URL: env.PROOF_URL ?? "https://proof.wallstreetdebug.com",
      STRIPE_PRO_MONTHLY_URL: env.STRIPE_PRO_MONTHLY_URL ?? "https://buy.stripe.com/00w00j4Mu3hn2Gk5pk5c401",
      STRIPE_DESK_MONTHLY_URL: env.STRIPE_DESK_MONTHLY_URL ?? "https://buy.stripe.com/6oUbJ192K4lrft67xs5c402",
      GUMROAD_SUBSCRIBE_URL: env.GUMROAD_SUBSCRIBE_URL ?? "https://fabienpierret.gumroad.com/subscribe",
      GITHUB_REPO_URL: env.GITHUB_REPO_URL ?? "https://github.com/fabien-pierret/trialguard-biotech",
      PAGES_URL: env.PAGES_URL ?? "https://fabien-pierret.github.io/trialguard-biotech/",
      ORCID_URL: env.ORCID_URL ?? "https://orcid.org/0009-0001-1223-2170",
    });
    return new Response(html, {
      status: 200,
      headers: {
        "Content-Type": "text/html; charset=utf-8",
        "Content-Security-Policy": STRICT_CSP,
        ...SECURITY_HEADERS,
      },
    });
  }

  if (isGetOrHead && path === "/app.js") {
    return new Response(CLIENT_BUNDLE_JS, {
      status: 200,
      headers: { "Content-Type": "application/javascript; charset=utf-8", "Cache-Control": "public, max-age=300", ...SECURITY_HEADERS },
    });
  }

  if (isGetOrHead && path === "/favicon.svg") {
    return new Response(FAVICON_SVG, {
      status: 200,
      headers: { "Content-Type": "image/svg+xml; charset=utf-8", "Cache-Control": "public, max-age=86400", ...SECURITY_HEADERS },
    });
  }

  if (isGetOrHead && path === "/og-image.png") {
    return new Response(OG_IMAGE_BYTES, {
      status: 200,
      headers: { "Content-Type": "image/png", "Cache-Control": "public, max-age=86400", ...SECURITY_HEADERS },
    });
  }

  if (isGetOrHead && path === "/sitemap.xml") {
    return new Response(SITEMAP_XML, {
      status: 200,
      headers: { "Content-Type": "application/xml; charset=utf-8", "Cache-Control": "public, max-age=3600", ...SECURITY_HEADERS },
    });
  }

  if (isGetOrHead && path === "/llms.txt") {
    return new Response(LLMS_TXT, {
      status: 200,
      headers: { "Content-Type": "text/plain; charset=utf-8", "Cache-Control": "public, max-age=300", ...SECURITY_HEADERS },
    });
  }

  if (isGetOrHead && path === "/robots.txt") {
    return new Response(
      "User-agent: *\nAllow: /\n# AI context: https://biotech.wallstreetdebug.com/llms.txt\nSitemap: https://biotech.wallstreetdebug.com/sitemap.xml\n",
      {
        status: 200,
        headers: { "Content-Type": "text/plain; charset=utf-8", "Cache-Control": "public, max-age=86400", ...SECURITY_HEADERS },
      }
    );
  }

  if (isGetOrHead && path === "/api/health") {
    return jsonResponse({
      status: "ok",
      service: "biotech-trialguard-radar",
      version: env.APP_VERSION ?? "0.1.0",
      lean4_theorems: 58,
      lean4_sorry: 0,
      curated_nasdaq_trials: NASDAQ_COHORT.length,
      live_apis: ["ClinicalTrials.gov API v2", "openFDA FAERS", "PubChem PUG REST"],
    });
  }

  if (isGetOrHead && path === "/api/cohort") {
      return jsonResponse({
        count: NASDAQ_COHORT.length,
        trials: NASDAQ_COHORT.map((t) => ({
          ticker: t.ticker,
          company: t.company,
          nct_id: t.nct_id,
          drug_name: t.drug_name,
          indication: t.indication,
          modality: t.modality,
          outcome_label: t.outcome_label,
          readout_year: t.readout_year,
          event_return_pct: t.event_return_pct,
        })),
      });
    }

    if (request.method === "GET" && path === "/api/audit") {
      const rawQ = (url.searchParams.get("q") ?? "").trim();
      const mode = url.searchParams.get("mode") === "live_2026" ? "live_2026" : "pre_readout";
      if (!rawQ) return jsonResponse({ error: "Missing query parameter 'q' (Nasdaq ticker or NCT ID)." }, 400);

      const entry = lookupCohort(rawQ);
      const upper = rawQ.toUpperCase().replace(/^\$/, "");
      const nctId = entry ? entry.nct_id : /^NCT\d{8}$/.test(upper) ? upper : null;
      if (!nctId) {
        return jsonResponse(
          {
            error: `Unrecognized ticker '${rawQ}'. Enter one of our 24 tracked Nasdaq tickers (e.g. SAVA, BIIB, FGEN, CRTX, AMLX, VRTX, MDGL, KRTX) or any valid ClinicalTrials.gov NCT ID (e.g. NCT04994483).`,
            available_tickers: NASDAQ_COHORT.map((t) => t.ticker),
          },
          404
        );
      }

      const ct = await fetchLiveCtGov(nctId);
      const drugQ = entry?.faers_query ?? ct?.interventions?.[0]?.name ?? "";
      const chemQ = entry ? entry.chem_query : drugQ || null;
      const cutoffYr = entry && mode === "pre_readout" ? entry.readout_year - 1 : undefined;

      const [faers, pubchem] = await Promise.all([
        drugQ ? fetchLiveOpenFda(drugQ, cutoffYr) : Promise.resolve({ total: 0, serious: 0, fatal: 0, severe_organ: 0, top_reactions: [] }),
        chemQ ? fetchLivePubChem(chemQ) : Promise.resolve(null),
      ]);

      const p1 = scorePillar1({
        primaryCount: ct?.primary_outcome_count ?? 1,
        secondaryCount: ct?.secondary_outcome_count ?? 3,
        endpointChanges: entry?.pre_phase_endpoint_changes ?? 0,
        unrandomizedOrOpenLabel: entry
          ? entry.pre_phase_unrandomized_or_open_label
          : ct?.allocation === "NON_RANDOMIZED" || ct?.masking === "NONE",
        posthocSubgroupRescue: entry?.pre_phase_posthoc_subgroup_rescue ?? false,
        enrollment: ct?.enrollment ?? null,
      });

      const dT =
        mode === "live_2026" && ct?.live_d_t != null
          ? ct.live_d_t
          : entry?.pre_phase_dropout_t ?? ct?.live_d_t ?? 0.14;
      const dC =
        mode === "live_2026" && ct?.live_d_c != null
          ? ct.live_d_c
          : entry?.pre_phase_dropout_c ?? ct?.live_d_c ?? 0.12;

      const p2 = scorePillar2({
        dT,
        dC,
        muT: entry?.pre_phase_obs_t ?? 0.58,
        muC: entry?.pre_phase_obs_c ?? 0.45,
        externalOrPostrandSubgroup: Boolean(
          entry ? entry.pre_phase_unrandomized_or_open_label || entry.pre_phase_posthoc_subgroup_rescue : ct?.allocation === "NON_RANDOMIZED"
        ),
      });

      const p3 = scorePillar3({
        saeImbalance: entry?.pre_phase_sae_imbalance ?? 0.08,
        faersTotal: faers.total,
        faersSerious: faers.serious,
        faersFatal: faers.fatal,
        faersSevereOrgan: faers.severe_organ,
        ctSaeT: mode === "live_2026" ? ct?.live_sae_t : null,
        ctSaeC: mode === "live_2026" ? ct?.live_sae_c : null,
      });

      const p4 = scorePillar4({
        modality: entry?.modality ?? (pubchem ? "small_molecule" : "biologic"),
        geneticTargetSupport: entry?.genetic_target_support ?? false,
        smiles: pubchem?.smiles ?? null,
        mw: pubchem?.mw ?? null,
        clogp: pubchem?.clogp ?? null,
        tpsa: pubchem?.tpsa ?? null,
        lipinskiViolations: pubchem?.lipinski_violations ?? 0,
        chemblWarning: entry?.pre_existing_chembl_warning ?? false,
      });

      const verdict = aggregateTrialVerdict(p1, p2, p3, p4, 0.5);
      return jsonResponse({
        query: rawQ,
        mode,
        trial: {
          ticker: entry?.ticker ?? null,
          company: entry?.company ?? ct?.sponsor ?? "Unknown Sponsor",
          nct_id: nctId,
          drug_name: entry?.drug_name ?? drugQ,
          indication: entry?.indication ?? (ct?.conditions?.slice(0, 2).join(", ") || "Investigational"),
          modality: entry?.modality ?? (pubchem ? "small_molecule" : "biologic"),
          target_gene: entry?.target_gene ?? "Not specified",
          phases: ct?.phases ?? [],
          enrollment: ct?.enrollment ?? null,
          ctgov_status: ct?.overall_status ?? "LIVE_LOOKUP",
          brief_title: ct?.brief_title ?? "",
          historical_outcome: entry ? { label: entry.outcome_label, readout_year: entry.readout_year, event_return_pct: entry.event_return_pct, note: entry.prior_evidence_note } : null,
        },
        live_feeds: {
          clinicaltrials_v2: Boolean(ct),
          openfda_faers: faers,
          pubchem_chemistry: pubchem,
        },
        ...verdict,
        disclaimer: "Statistical research & risk-auditing tool only. Not investment advice, medical advice, or clinical diagnosis.",
      });
    }

    if (request.method === "POST" && path === "/api/manski") {
      try {
        const body: any = await request.json();
        const muT = Number(body.mu_t);
        const muC = Number(body.mu_c);
        const dT = Number(body.d_t);
        const dC = Number(body.d_c);
        const lo = body.lo != null ? Number(body.lo) : 0;
        const hi = body.hi != null ? Number(body.hi) : 1;
        const lowerIsBetter = Boolean(body.lower_is_better);
        const mb = manskiBounds(muT, muC, dT, dC, lo, hi, lowerIsBetter);
        let gammaStar: number | null = null;
        if (lo === 0 && hi === 1 && !lowerIsBetter && muT > 0 && muT < 1 && muC > 0 && muC < 1) {
          gammaStar = Math.round(rosenbaumCriticalGamma(muT, muC) * 1000) / 1000;
        }
        return jsonResponse({ ...mb, rosenbaum_gamma_star: gammaStar });
      } catch (e: any) {
        return jsonResponse({ error: e?.message ?? "Invalid Manski input parameters." }, 400);
      }
    }

    return jsonResponse({ error: "Not found" }, 404);
}
