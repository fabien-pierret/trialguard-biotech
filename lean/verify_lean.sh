#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LEAN_FILE="${SCRIPT_DIR}/TrialGuardCore.lean"
LEAN_BIN="${LEAN_BIN:-$(command -v lean || echo /opt/homebrew/bin/lean)}"

echo "=== TrialGuard Lean 4 Formal Verification & Kernel-Native Axiom Audit ==="
echo "Toolchain: $("${LEAN_BIN}" --version)"
echo "Target:    ${LEAN_FILE}"

# 1. Char/raw-string/nested-comment-aware syntactic hygiene audit (fail-closed)
python3 - "${LEAN_FILE}" <<'PY'
import re, sys

src = open(sys.argv[1], encoding="utf-8").read()

# Proper Lean 4 lexer stripper: handles nested /- -/, -- line comments, char literals 'x'/'\x',
# standard strings "...", and raw strings r#*"..."#* so char literal '"' cannot desync state.
out = []
i, n, depth = 0, len(src), 0
while i < n:
    if depth > 0:
        if src[i:i+2] == "/-":
            depth += 1
            i += 2
        elif src[i:i+2] == "-/":
            depth -= 1
            i += 2
        else:
            if src[i] == "\n":
                out.append("\n")
            i += 1
        continue
    # Line comment
    if src[i:i+2] == "--":
        while i < n and src[i] != "\n":
            i += 1
        continue
    # Block comment
    if src[i:i+2] == "/-":
        depth = 1
        i += 2
        continue
    # Raw string r#*"..."#*
    if src[i] == "r" and (i == 0 or not (src[i-1].isalnum() or src[i-1] in "_'")):
        j = i + 1
        while j < n and src[j] == "#":
            j += 1
        if j < n and src[j] == '"':
            hashes = j - (i + 1)
            end_seq = '"' + ("#" * hashes)
            k = src.find(end_seq, j + 1)
            if k == -1:
                print("FAIL: Unterminated raw string literal.", file=sys.stderr)
                sys.exit(1)
            out.append('""')
            i = k + len(end_seq)
            continue
    # Char literal: '\'' or '\n' or '\uXXXX' or 'c' (only when NOT preceded by identifier char, since ' can be prime in ident)
    if src[i] == "'" and (i == 0 or not (src[i-1].isalnum() or src[i-1] in "_'")):
        if i + 1 < n and src[i+1] == "\\":
            k = src.find("'", i + 3)
            if k != -1 and k - i <= 10:
                out.append("'a'")
                i = k + 1
                continue
        elif i + 2 < n and src[i+2] == "'" and src[i+1] != "\n":
            out.append("'a'")
            i += 3
            continue
    # Standard string literal
    if src[i] == '"':
        j = i + 1
        while j < n:
            if src[j] == "\\" and j + 1 < n:
                j += 2
                continue
            if src[j] == '"':
                j += 1
                break
            j += 1
        else:
            print("FAIL: Unterminated string literal.", file=sys.stderr)
            sys.exit(1)
        out.append('""')
        i = j
        continue
    out.append(src[i])
    i += 1

code = "".join(out)
standalone_print_re = re.compile(r"^\s*#print\s+axioms\s+[A-Za-z_][A-Za-z0-9_'\.]*\s*$")
non_print_lines = []
for lineno, line in enumerate(code.splitlines(), 1):
    if standalone_print_re.match(line):
        continue
    if re.search(r"#print\b", line):
        print(f"FAIL: Disallowed non-axiom #print at line {lineno}: {line.strip()}", file=sys.stderr)
        sys.exit(1)
    non_print_lines.append(line)

code_no_print = "\n".join(non_print_lines)
forbidden = re.findall(
    r"(?:\b(?:sorry|admit|sorryAx|native_decide|axiom|opaque|partial|unsafe|implemented_by|extern|elab|macro|syntax|initialize|builtin_initialize|import|Lean\.trustCompiler|Lean\.ofReduceBool|debug\.skipKernelTC|run_cmd|run_meta)\b|(?:#eval|#reduce|#check)\b)",
    code_no_print,
)
if forbidden:
    print(f"FAIL: Forbidden Lean tokens detected: {sorted(set(forbidden))}", file=sys.stderr)
    sys.exit(1)

print("Syntactic hygiene: PASS (0 sorry/admit/axiom/opaque/partial/unsafe/native_decide/meta/import/spoof)")
PY

# 2. Strict standalone zero-import kernel compilation with -DwarningAsError=true
TMP_DIR="$(mktemp -d)"
trap 'rm -rf "${TMP_DIR}"' EXIT

set +e
OUTPUT="$("${LEAN_BIN}" -DwarningAsError=true -o "${TMP_DIR}/TrialGuardCore.olean" "${LEAN_FILE}" 2>&1)"
LEAN_RC=$?
set -e
if [ "${LEAN_RC}" -ne 0 ]; then
  echo "${OUTPUT}"
  echo "FAIL: Lean 4 kernel rejected TrialGuardCore.lean (exit code ${LEAN_RC})." >&2
  exit "${LEAN_RC}"
fi

# 3. Kernel-Native Environment Inspection via Lean.collectAxioms (immune to ALL regex/stdout spoofing)
cat > "${TMP_DIR}/KernelAudit.lean" <<'LEANEOF'
import Lean
import TrialGuardCore

open Lean

def allowedAxioms : List Name := [`propext, `Classical.choice, `Quot.sound]

#eval show CoreM Unit from do
  let env ← getEnv
  let some modIdx := env.getModuleIdx? `TrialGuardCore
    | throwError "FAIL: TrialGuardCore module not loaded in environment"
  let modData := env.header.moduleData[modIdx.toNat]!
  let mut checked : Nat := 0
  let mut theorems : Nat := 0
  for name in modData.constNames do
    let some cinfo := env.find? name
      | throwError s!"FAIL: Constant {name} missing from kernel environment"
    match cinfo with
    | .axiomInfo _ => throwError s!"FAIL: Custom axiom declaration forbidden: {name}"
    | .opaqueInfo _ => throwError s!"FAIL: Opaque declaration forbidden: {name}"
    | .quotInfo _ => throwError s!"FAIL: Custom quotient declaration forbidden: {name}"
    | .thmInfo _ => theorems := theorems + 1
    | _ => pure ()
    let axioms ← Lean.collectAxioms name
    for ax in axioms do
      if !allowedAxioms.contains ax then
        throwError s!"FAIL: Disallowed kernel axiom '{ax}' in '{name}'"
    checked := checked + 1
  if theorems == 0 then
    throwError "FAIL: Zero theorems found in TrialGuardCore!"
  IO.println s!"KERNEL_AUDIT_PASS total_constants={checked} theorems={theorems} disallowed_axioms=0"
LEANEOF

set +e
AUDIT_OUT="$(LEAN_PATH="${TMP_DIR}${LEAN_PATH:+:${LEAN_PATH}}" "${LEAN_BIN}" -DwarningAsError=true "${TMP_DIR}/KernelAudit.lean" 2>&1)"
AUDIT_RC=$?
set -e
echo "${AUDIT_OUT}"
if [ "${AUDIT_RC}" -ne 0 ] || ! echo "${AUDIT_OUT}" | grep -q "^KERNEL_AUDIT_PASS "; then
  echo "FAIL: Kernel-native Lean.collectAxioms inspection failed (exit ${AUDIT_RC})." >&2
  exit 1
fi

# 4. Also verify anchored #print axioms output from TrialGuardCore.lean itself (zero spoofable search)
python3 - "${OUTPUT}" <<'PY'
import re, sys
output = sys.argv[1]
joined = re.sub(r",\s*\n\s*", ", ", output)
joined = re.sub(r"depends on axioms:\s*\n\s*\[", "depends on axioms: [", joined)
joined = re.sub(r"\[\s*\n\s*", "[", joined)
joined = re.sub(r"\s*\n\s*\]", "]", joined)
allowed = {"propext", "Classical.choice", "Quot.sound"}
line_re = re.compile(r"^'([A-Za-z_][A-Za-z0-9_'\.]*)'\s+depends on axioms:\s*\[([^\]]*)\]$")
zero_re = re.compile(r"^'([A-Za-z_][A-Za-z0-9_'\.]*)'\s+does not depend on any axioms$")
count = 0
for raw in joined.splitlines():
    s = raw.strip()
    if not s:
        continue
    m = line_re.fullmatch(s)
    m0 = zero_re.fullmatch(s)
    if m:
        used = {x.strip() for x in m.group(2).split(",") if x.strip()}
        if used - allowed:
            print(f"FAIL: Disallowed axiom in {s}", file=sys.stderr)
            sys.exit(1)
        count += 1
    elif m0:
        count += 1
    else:
        print(f"FAIL: Unexpected non-axiom stdout line from TrialGuardCore.lean: {s}", file=sys.stderr)
        sys.exit(1)
print(f"=== PASS: {count} #print axioms verified + 100% kernel-native Lean.collectAxioms audit passed (0 warnings, 0 sorry, standard axioms ONLY) ===")
PY
