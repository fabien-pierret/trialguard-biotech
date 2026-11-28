/**
 * Exact-parity TypeScript math core mirroring lean/TrialGuardCore.lean (Lean 4.36.0, 58 theorems, 0 sorry)
 * and Python trialguard/math_core.py.
 */

export type TrafficLight = "GREEN" | "ORANGE" | "RED";

export interface PillarDetail {
  key: "r1" | "r2" | "r3" | "r4";
  name: string;
  risk: number;
  light: TrafficLight;
  headline: string;
  evidence: string[];
}

export interface ManskiResult {
  delta_obs: number;
  delta_lb: number;
  delta_ub: number;
  width: number;
  normalized_width: number;
  normalized_deficit: number;
  sign_reversal: boolean;
  scale_range: number;
}

export interface FormalBounds {
  minimax_sips_inf: number;
  noisy_or_conjunctive: number;
  boole_upper_bound: number;
  hybrid_score: number;
  l1_linear_baseline: number;
  l2_quadratic_baseline: number;
  l1_violates_frechet_lower_bound: boolean;
  l2_violates_frechet_lower_bound: boolean;
}

export function clip01(x: number): number {
  if (!Number.isFinite(x)) throw new Error("Value must be finite");
  return Math.min(1, Math.max(0, x));
}

export function minimax4(r1: number, r2: number, r3: number, r4: number): number {
  return Math.max(r1, r2, r3, r4);
}

export function noisyOr4(r1: number, r2: number, r3: number, r4: number): number {
  return 1 - (1 - r1) * (1 - r2) * (1 - r3) * (1 - r4);
}

export function booleUpper4(r1: number, r2: number, r3: number, r4: number): number {
  return Math.min(1, r1 + r2 + r3 + r4);
}

export function hybridScore4(r1: number, r2: number, r3: number, r4: number, lam = 0.5): number {
  return lam * minimax4(r1, r2, r3, r4) + (1 - lam) * noisyOr4(r1, r2, r3, r4);
}

export function lpScore4(r1: number, r2: number, r3: number, r4: number, p = 1): number {
  const sum = 0.25 * (r1 ** p + r2 ** p + r3 ** p + r4 ** p);
  return sum ** (1 / p);
}

export function manskiBounds(
  muT: number,
  muC: number,
  dT: number,
  dC: number,
  lo = 0,
  hi = 1,
  lowerIsBetter = false
): ManskiResult {
  if (!(hi > lo)) throw new Error("hi must be > lo");
  if (dT < 0 || dT > 1 || dC < 0 || dC > 1) throw new Error("dT, dC must be in [0, 1]");
  const M = hi - lo;
  const mt = Math.min(M, Math.max(0, lowerIsBetter ? hi - muT : muT - lo));
  const mc = Math.min(M, Math.max(0, lowerIsBetter ? hi - muC : muC - lo));
  const delta_obs = mt - mc;
  const delta_lb = (1 - dT) * mt - (1 - dC) * mc - dC * M;
  const delta_ub = (1 - dT) * mt + dT * M - (1 - dC) * mc;
  return {
    delta_obs,
    delta_lb,
    delta_ub,
    width: (dT + dC) * M,
    normalized_width: (dT + dC) / 2,
    normalized_deficit: Math.min(1, Math.max(0, -delta_lb / M)),
    sign_reversal: delta_lb <= 0,
    scale_range: M,
  };
}

export function rosenbaumAdjusted(p: number, gamma: number): number {
  if (!(p > 0 && p < 1) || gamma < 1) throw new Error("Require 0 < p < 1 and gamma >= 1");
  return p / (p + gamma * (1 - p));
}

export function rosenbaumCriticalGamma(pT: number, pC: number): number {
  if (!(pT > 0 && pT < 1 && pC > 0 && pC < 1)) throw new Error("Require 0 < pT, pC < 1");
  return (pT * (1 - pC)) / (pC * (1 - pT));
}

export function fwerUncorrected(m: number, alpha = 0.05): number {
  return 1 - (1 - alpha) ** m;
}

export function faersPRR(a: number, b: number, c: number, d: number, smoothing = 0.5): number {
  const aa = a + smoothing;
  const bb = b + smoothing;
  const cc = c + smoothing;
  const dd = d + smoothing;
  return (aa / (aa + bb)) / (cc / (cc + dd));
}

export function trafficLight(risk: number): TrafficLight {
  if (risk >= 0.6) return "RED";
  if (risk >= 0.35) return "ORANGE";
  return "GREEN";
}

export function round4(x: number): number {
  return Math.round(x * 10000) / 10000;
}

export function round6(x: number): number {
  return Math.round(x * 1000000) / 1000000;
}

export function scorePillar1(opts: {
  primaryCount: number;
  secondaryCount: number;
  endpointChanges?: number;
  unrandomizedOrOpenLabel?: boolean;
  posthocSubgroupRescue?: boolean;
  enrollment?: number | null;
}): PillarDetail {
  const ec = opts.endpointChanges ?? 0;
  let mEff = Math.max(1, opts.primaryCount) + Math.min(4, Math.floor(opts.secondaryCount / 5)) + Math.max(0, ec) * 3;
  if (opts.posthocSubgroupRescue) mEff += 6;
  if (opts.unrandomizedOrOpenLabel) mEff += 4;
  const sidak = fwerUncorrected(mEff, 0.05);

  let risk = 0.08;
  const evidence: string[] = [
    `Registered endpoints: ${opts.primaryCount} primary, ${opts.secondaryCount} secondary (effective multiplicity M_eff=${mEff}, Sidak null FWER=${(sidak * 100).toFixed(1)}%).`,
  ];
  if (ec > 0) {
    risk += Math.min(0.32, 0.12 * ec);
    evidence.push(`Protocol / primary endpoint switching flags: ${ec} prior amendment shift(s).`);
  }
  if (opts.posthocSubgroupRescue) {
    risk += 0.36;
    evidence.push("Prior Phase II/III readout relied on post-hoc subgroup rescue after weak or missed ITT signal.");
  }
  if (opts.unrandomizedOrOpenLabel) {
    risk += 0.28;
    evidence.push("Phase III bet extrapolated from open-label or single-arm prior study without blinded concurrent control.");
  }
  if (opts.primaryCount >= 3) {
    risk += 0.08;
    evidence.push("Elevated co-primary endpoint multiplicity (>=3 primary outcomes).");
  }
  if (opts.enrollment != null && opts.enrollment < 150 && !(ec === 0 && !opts.posthocSubgroupRescue)) {
    risk += 0.08;
    evidence.push(`Small enrollment footprint (N=${opts.enrollment}) increases statistical variance.`);
  }
  if (ec === 0 && !opts.posthocSubgroupRescue && !opts.unrandomizedOrOpenLabel) {
    risk = Math.min(risk, 0.22);
  }
  risk = round4(clip01(risk));
  const light = trafficLight(risk);
  const headline =
    risk >= 0.6
      ? "High p-hacking / post-selection alert: prior signal relies on subgroup rescue, open-label bias, or endpoint switching."
      : risk >= 0.35
      ? "Moderate endpoint multiplicity or protocol-amendment drift detected."
      : "Clean pre-specified primary endpoint structure with low multiplicity drift.";
  return { key: "r1", name: "Endpoint & Subgroup p-Hacking", risk, light, headline, evidence };
}

export function scorePillar2(opts: {
  dT: number;
  dC: number;
  muT?: number;
  muC?: number;
  externalOrPostrandSubgroup?: boolean;
}): PillarDetail {
  const muT = opts.muT ?? 0.6;
  const muC = opts.muC ?? 0.45;
  const mb = manskiBounds(muT, muC, opts.dT, opts.dC, 0, 1, false);
  const evidence: string[] = [
    `Arm dropout rates: treatment=${(opts.dT * 100).toFixed(1)}%, control=${(opts.dC * 100).toFixed(1)}% (Manski normalized width=${(mb.normalized_width * 100).toFixed(1)}%).`,
    `Nonparametric ITT range: [${mb.delta_lb >= 0 ? "+" : ""}${mb.delta_lb.toFixed(3)}, ${mb.delta_ub >= 0 ? "+" : ""}${mb.delta_ub.toFixed(3)}] vs observed +${mb.delta_obs.toFixed(3)} (sign reversal=${mb.sign_reversal}).`,
  ];
  let risk = 0.45 * mb.normalized_width + 0.35 * Math.abs(opts.dT - opts.dC);
  if (mb.sign_reversal) {
    risk = Math.max(risk, 0.62 + 0.35 * Math.min(1, mb.normalized_deficit * 2.5));
    evidence.push("Manski worst-case lower bound crosses <= 0: apparent benefit can be completely erased by missing-patient outcomes.");
  }
  if (opts.externalOrPostrandSubgroup && muT > 0 && muT < 1 && muC > 0 && muC < 1) {
    if (muT <= muC) {
      risk = Math.max(risk, 0.85);
      evidence.push("Rosenbaum sensitivity: observed subgroup response <= control.");
    } else {
      const gStar = rosenbaumCriticalGamma(muT, muC);
      evidence.push(`Population 2x2 Rosenbaum threshold Gamma*=${gStar.toFixed(2)} (hidden-bias vulnerability 1/Gamma*=${Math.min(1, 1 / gStar).toFixed(2)}).`);
      if (gStar < 2.0) {
        risk = Math.max(risk, 0.66);
        evidence.push("Fragile non-randomized/post-randomization subgroup: modest hidden bias Gamma < 2.0 eliminates apparent benefit.");
      }
    }
  }
  risk = round4(clip01(risk));
  const light = trafficLight(risk);
  const headline =
    risk >= 0.6
      ? "Efficacy mirage alert: dropout or selection bias is wide enough to erase the apparent treatment effect."
      : risk >= 0.35
      ? "Noticeable attrition or missingness narrows the nonparametric confidence margin."
      : "Robust retention: positive treatment signal survives worst-case Manski attrition bounds.";
  return { key: "r2", name: "Attrition & Hidden-Bias Collapse", risk, light, headline, evidence };
}

export function scorePillar3(opts: {
  saeImbalance?: number;
  faersTotal?: number;
  faersSerious?: number;
  faersFatal?: number;
  faersSevereOrgan?: number;
  ctSaeT?: number | null;
  ctSaeC?: number | null;
}): PillarDetail {
  const saeImb = opts.saeImbalance ?? 0;
  const fTot = opts.faersTotal ?? 0;
  const fSer = opts.faersSerious ?? 0;
  const fFat = opts.faersFatal ?? 0;
  const fOrg = opts.faersSevereOrgan ?? 0;
  const evidence: string[] = [];
  let risk = 0.06;

  if (opts.ctSaeT != null && opts.ctSaeC != null) {
    const diff = Math.max(0, opts.ctSaeT - opts.ctSaeC);
    risk = Math.max(risk, clip01(0.15 + 1.8 * diff + 0.35 * Math.max(0, opts.ctSaeT - 0.25)));
    evidence.push(`ClinicalTrials.gov SAE rate: treatment=${(opts.ctSaeT * 100).toFixed(1)}% vs control=${(opts.ctSaeC * 100).toFixed(1)}% (excess=${(diff * 100).toFixed(1)}%).`);
  }
  if (saeImb > 0) {
    risk = Math.max(risk, clip01(0.1 + 1.25 * saeImb));
    evidence.push(`Pre-readout / mechanistic-class severe toxicity imbalance index: ${saeImb.toFixed(2)}.`);
  }
  if (fTot >= 10) {
    const a = Math.max(fOrg, fFat);
    const b = Math.max(0, fTot - a);
    const prr = faersPRR(a, b, 800, 9200, 0.5);
    const fatalShare = fFat / Math.max(1, fTot);
    const seriousShare = fSer / Math.max(1, fTot);
    evidence.push(`openFDA FAERS live counts: ${fTot.toLocaleString("en-US")} reports (serious=${(seriousShare * 100).toFixed(1)}%, fatal=${(fatalShare * 100).toFixed(1)}%, PRR=${prr.toFixed(2)}).`);
    if (a >= 3 && prr >= 3.5 && fatalShare >= 0.15) risk = Math.max(risk, 0.72);
    else if (a >= 3 && prr >= 2.5 && saeImb >= 0.25) risk = Math.max(risk, 0.68);
    else if (a >= 3 && prr >= 2.0 && saeImb >= 0.15) risk = Math.max(risk, 0.45);
  } else {
    evidence.push(`openFDA FAERS: ${fTot} public post-marketing reports (typical for investigational pre-approval drugs; audited via trial/class safety).`);
  }
  risk = round4(clip01(risk));
  const light = trafficLight(risk);
  const headline =
    risk >= 0.6
      ? "Severe toxicity / clinical-hold risk: elevated organ-toxicity, ARIA, hepatic, or FAERS disproportionality signal."
      : risk >= 0.35
      ? "Elevated safety monitoring signal requiring dose-limiting toxicity review."
      : "Manageable safety profile without disproportionate severe-event alarm.";
  return { key: "r3", name: "Safety & openFDA Toxicity", risk, light, headline, evidence };
}

export function scorePillar4(opts: {
  modality: string;
  geneticTargetSupport: boolean;
  smiles?: string | null;
  mw?: number | null;
  clogp?: number | null;
  tpsa?: number | null;
  painsCount?: number;
  brenkCount?: number;
  lipinskiViolations?: number;
  chemblWarning?: boolean;
}): PillarDetail {
  const comps: number[] = [];
  const evidence: string[] = [];
  if (opts.geneticTargetSupport) {
    comps.push(0.05);
    evidence.push("Human genetic target validation present (~2.6x historical Phase I-to-approval odds, Minikel et al. Nature 2024).");
  } else {
    comps.push(0.42);
    evidence.push("No causal human genetic validation for primary target mechanism (elevated Phase II/III attrition prior).");
  }
  if (opts.modality === "small_molecule") {
    if (opts.clogp != null && opts.tpsa != null) {
      const p375 = opts.clogp > 3.0 && opts.tpsa < 75.0;
      evidence.push(`Physicochemical profile: MW=${opts.mw?.toFixed(1) ?? "?"}, cLogP=${opts.clogp.toFixed(2)}, TPSA=${opts.tpsa.toFixed(1)} A^2, Pfizer 3/75 zone=${p375 ? "YES" : "NO"}.`);
      if (p375) {
        comps.push(0.18);
        evidence.push("Pfizer 3/75 toxicity zone (cLogP > 3 & TPSA < 75 A^2; Hughes et al. 2008).");
      }
    }
    if ((opts.painsCount ?? 0) > 0) {
      comps.push(Math.min(0.18, 0.12 * (opts.painsCount ?? 0)));
      evidence.push(`RDKit PAINS alert(s): ${opts.painsCount}.`);
    }
    if ((opts.brenkCount ?? 0) > 0) {
      comps.push(Math.min(0.16, 0.08 * (opts.brenkCount ?? 0)));
      evidence.push(`RDKit Brenk unwanted-substructure alert(s): ${opts.brenkCount}.`);
    }
    if ((opts.lipinskiViolations ?? 0) >= 2) {
      comps.push(0.1);
      evidence.push(`Lipinski Ro5 violations: ${opts.lipinskiViolations}.`);
    }
  } else {
    evidence.push(`Modality '${opts.modality}': routed to biologic/genetic target rules (small-molecule Lipinski/PAINS filters excluded).`);
  }
  if (opts.chemblWarning) {
    comps.push(0.28);
    evidence.push("ChEMBL drug safety / black-box warning flag present.");
  }
  const risk = round4(clip01(comps.reduce((a, b) => a + b, 0)));
  const light = trafficLight(risk);
  const headline =
    risk >= 0.6
      ? "High molecular/target liability: unvalidated target paired with chemical toxicity alerts or safety warnings."
      : risk >= 0.35
      ? "Moderate target or physicochemical risk (lacks human genetic support or carries alerts)."
      : "Strong human genetic target support and clean modality/physicochemical profile.";
  return { key: "r4", name: "Molecular & Target Risk", risk, light, headline, evidence };
}

export function aggregateTrialVerdict(
  p1: PillarDetail,
  p2: PillarDetail,
  p3: PillarDetail,
  p4: PillarDetail,
  lam = 0.5
) {
  const mInf = minimax4(p1.risk, p2.risk, p3.risk, p4.risk);
  const nOr = noisyOr4(p1.risk, p2.risk, p3.risk, p4.risk);
  const bUp = booleUpper4(p1.risk, p2.risk, p3.risk, p4.risk);
  const hyb = hybridScore4(p1.risk, p2.risk, p3.risk, p4.risk, lam);
  const l1 = lpScore4(p1.risk, p2.risk, p3.risk, p4.risk, 1);
  const l2 = lpScore4(p1.risk, p2.risk, p3.risk, p4.risk, 2);
  const crash_risk_score = Math.round(100 * hyb);
  const overall_light: TrafficLight =
    crash_risk_score >= 65 || mInf >= 0.65 ? "RED" : crash_risk_score >= 40 || mInf >= 0.4 ? "ORANGE" : "GREEN";

  const list = [p1, p2, p3, p4];
  const dom = list.reduce((best, cur) => (cur.risk > best.risk ? cur : best), list[0]);

  const action_summary =
    overall_light === "RED"
      ? `HIGH CRASH RISK (${crash_risk_score}/100): Driven by ${dom.name} (${Math.round(dom.risk * 100)}%). ${dom.headline}`
      : overall_light === "ORANGE"
      ? `ELEVATED CAUTION (${crash_risk_score}/100): Primary watch item is ${dom.name} (${Math.round(dom.risk * 100)}%). ${dom.headline}`
      : `LOW STRUCTURAL RISK (${crash_risk_score}/100): All four clinical pillars remain green without single-pillar veto flags.`;

  const formal_bounds: FormalBounds = {
    minimax_sips_inf: round6(mInf),
    noisy_or_conjunctive: round6(nOr),
    boole_upper_bound: round6(bUp),
    hybrid_score: round6(hyb),
    l1_linear_baseline: round6(l1),
    l2_quadratic_baseline: round6(l2),
    l1_violates_frechet_lower_bound: l1 < mInf - 1e-12,
    l2_violates_frechet_lower_bound: l2 < mInf - 1e-12,
  };

  return {
    crash_risk_score,
    overall_light,
    action_summary,
    dominant_pillar: { key: dom.key, name: dom.name, risk: dom.risk, light: dom.light },
    pillars: { r1: p1, r2: p2, r3: p3, r4: p4 },
    formal_bounds,
  };
}
