import { build } from "esbuild";
import path from "node:path";
import { execFileSync } from "node:child_process";

const rootDir = path.resolve(import.meta.dirname, "..");
const outFile = path.join(rootDir, "dist/parity_tests.mjs");

await build({
  entryPoints: [path.join(rootDir, "tests/parity.test.ts")],
  bundle: true,
  format: "esm",
  platform: "node",
  outfile: outFile,
});

execFileSync("node", [outFile], { stdio: "inherit" });
