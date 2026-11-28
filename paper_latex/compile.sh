#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "${SCRIPT_DIR}"

STAGE="$(mktemp -d)"
BUILD_TMP="$(mktemp -d)"
trap 'rm -rf "${STAGE}" "${BUILD_TMP}"' EXIT

echo "=== Compiling TrialGuard Preprint with Tectonic (including .bbl export) ==="
/opt/homebrew/bin/tectonic -X compile main.tex -k -o "${BUILD_TMP}"
cp -f "${BUILD_TMP}/main.pdf" main.pdf
cp -f "${BUILD_TMP}/main.pdf" TrialGuard_Biotech_Preprint_Pierret_2026.pdf

echo "=== Building clean self-contained arXiv / HAL submission archive ==="
mkdir -p "${STAGE}/figures"
cp main.tex references.bib "${STAGE}/"
if [ -f "${BUILD_TMP}/main.bbl" ]; then
  cp "${BUILD_TMP}/main.bbl" "${STAGE}/main.bbl"
fi
cp ../sim/figures/fig*.png "${STAGE}/figures/"
python3 - "${STAGE}/main.tex" <<'PY'
import sys
p = sys.argv[1]
txt = open(p, encoding="utf-8").read().replace("../sim/figures/", "figures/")
open(p, "w", encoding="utf-8").write(txt)
PY

COPYFILE_DISABLE=1 tar --no-mac-metadata -czf TrialGuard_arXiv_submission.tar.gz -C "${STAGE}" .
python3 - <<'PY'
import tarfile
with tarfile.open("TrialGuard_arXiv_submission.tar.gz", "r:gz") as tf:
    names = [m.name for m in tf.getmembers()]
bad = [n for n in names if "/._" in n or n.startswith("._")]
assert not bad, f"macOS AppleDouble files leaked: {bad}"
assert "./main.tex" in names and "./main.bbl" in names and "./references.bib" in names, f"Missing core files: {names}"
print(f"Verified clean arXiv/HAL tarball: {len(names)} entries, 0 AppleDouble files, main.bbl included.")
PY
ls -lh TrialGuard_Biotech_Preprint_Pierret_2026.pdf TrialGuard_arXiv_submission.tar.gz
