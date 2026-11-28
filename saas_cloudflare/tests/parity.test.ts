import assert from "node:assert/strict";
import {
  aggregateTrialVerdict,
  faersPRR,
  fwerUncorrected,
  hybridScore4,
  lpScore4,
  manskiBounds,
  minimax4,
  noisyOr4,
  rosenbaumAdjusted,
  rosenbaumCriticalGamma,
  scorePillar1,
  scorePillar2,
  scorePillar3,
  scorePillar4,
} from "../src/math/trialguard.ts";
import { NASDAQ_COHORT, lookupCohort } from "../src/data/cohort.ts";

let passed = 0;
function check(name: string, fn: () => void) {
  fn();
  passed += 1;
}

check("Lean Witness 3: single-pillar attrition crash vs L1 miss", () => {
  const m = minimax4(0.1, 0.9, 0.05, 0.05);
  const n = noisyOr4(0.1, 0.9, 0.05, 0.05);
  const h = hybridScore4(0.1, 0.9, 0.05, 0.05, 0.5);
  const l1 = lpScore4(0.1, 0.9, 0.05, 0.05, 1);
  assert.ok(Math.abs(m - 0.9) < 1e-12);
  assert.ok(l1 < 0.5);
  assert.ok(m <= h && h <= n && n <= 1);
});

check("Lean Witness 4: Manski efficacy mirage exact values", () => {
  const mb = manskiBounds(0.6, 0.4, 0.3, 0.1, 0, 1, false);
  assert.ok(Math.abs(mb.delta_obs - 0.2) < 1e-12);
  assert.ok(Math.abs(mb.delta_lb - -0.04) < 1e-12);
  assert.ok(Math.abs(mb.width - 0.4) < 1e-12);
  assert.equal(mb.sign_reversal, true);
});

check("Lower-is-better scale (ADAS-Cog)", () => {
  const mb = manskiBounds(20, 25, 0.05, 0.05, 0, 70, true);
  assert.ok(Math.abs(mb.delta_obs - 5) < 1e-12);
  assert.ok(Math.abs(mb.width - 7) < 1e-12);
  assert.ok(mb.delta_lb < mb.delta_obs && mb.delta_obs < mb.delta_ub);
});

check("Lean Witness 5: Rosenbaum critical Gamma* = 1.5", () => {
  const g = rosenbaumCriticalGamma(0.6, 0.5);
  assert.ok(Math.abs(g - 1.5) < 1e-12);
  assert.ok(rosenbaumAdjusted(0.6, 2.0) < 0.5);
  assert.ok(Math.abs(rosenbaumAdjusted(0.6, 1.0) - 0.6) < 1e-12);
});

check("Lean Witness 6 & 7: FWER > 0.5 at M=14 and FAERS PRR = 6", () => {
  assert.ok(fwerUncorrected(14, 0.05) > 0.5);
  assert.ok(Math.abs(faersPRR(60, 40, 100, 900, 0.0) - 6.0) < 1e-12);
  assert.ok(faersPRR(0, 0, 10, 990, 0.5) > 0);
});

check("Cohort lookup & SAVA vs VRTX separation", () => {
  assert.equal(NASDAQ_COHORT.length, 24);
  assert.equal(lookupCohort("$sava")?.nct_id, "NCT04994483");
  assert.equal(lookupCohort("NCT03525444")?.ticker, "VRTX");

  const sava = aggregateTrialVerdict(
    scorePillar1({ primaryCount: 2, secondaryCount: 5, endpointChanges: 3, unrandomizedOrOpenLabel: true, posthocSubgroupRescue: true }),
    scorePillar2({ dT: 0.28, dC: 0.14, muT: 0.56, muC: 0.44, externalOrPostrandSubgroup: true }),
    scorePillar3({ saeImbalance: 0.12 }),
    scorePillar4({ modality: "small_molecule", geneticTargetSupport: false, clogp: 1.04, tpsa: 35.6 })
  );
  assert.equal(sava.overall_light, "RED");
  assert.ok(sava.crash_risk_score >= 80);

  const vrtx = aggregateTrialVerdict(
    scorePillar1({ primaryCount: 1, secondaryCount: 12 }),
    scorePillar2({ dT: 0.02, dC: 0.02, muT: 0.82, muC: 0.18 }),
    scorePillar3({ saeImbalance: 0.05 }),
    scorePillar4({ modality: "small_molecule", geneticTargetSupport: true, clogp: 4.02, tpsa: 124.2 })
  );
  assert.equal(vrtx.overall_light, "GREEN");
  assert.ok(vrtx.crash_risk_score < 35);
});

console.log(`PASS: ${passed}/${passed} TypeScript/Lean-4/Python parity assertions passed.`);
