#!/usr/bin/env bash
set -euo pipefail

# One-command reproducible verification script for the Lean 4 Code of Canon Law
# formalization and Z3 SMT / full-corpus empirical audit suite.
#
# Usage:
#   ./scripts/reproduce_all.sh           # Full verification (incremental lake build)
#   ./scripts/reproduce_all.sh --clean   # Full verification with `lake clean && lake build`

export PATH="$HOME/.elan/bin:/opt/homebrew/bin:/usr/local/bin:$PATH"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
cd "$REPO_ROOT"

CLEAN_BUILD=0
for arg in "$@"; do
  case "$arg" in
    --clean) CLEAN_BUILD=1 ;;
    -h|--help)
      echo "Usage: $0 [--clean]"
      echo "  --clean   Run 'lake clean' before 'lake build'"
      exit 0
      ;;
    *)
      echo "Unknown option: $arg" >&2
      exit 2
      ;;
  esac
done

sha256_file() {
  if command -v shasum >/dev/null 2>&1; then
    shasum -a 256 "$1" | awk '{print $1}'
  elif command -v sha256sum >/dev/null 2>&1; then
    sha256sum "$1" | awk '{print $1}'
  else
    echo "Neither shasum nor sha256sum found in PATH" >&2
    exit 1
  fi
}

find_z3_python() {
  for cand in python3 /opt/homebrew/bin/python3 /usr/local/bin/python3; do
    if command -v "$cand" >/dev/null 2>&1; then
      if "$cand" -c "import z3" >/dev/null 2>&1; then
        echo "$cand"
        return 0
      fi
    fi
  done
  return 1
}

echo "========================================================================"
echo "  Codex Iuris Canonici (1983) — Lean 4 & Z3 Reproducible Audit Suite"
echo "========================================================================"
echo "Repository : $REPO_ROOT"
echo "Toolchain  : $(cat lean-toolchain)"
echo "Lean       : $(lean --version)"
echo

# ------------------------------------------------------------------------------
# Step 1: Re-run all 14 Python / Z3 empirical audit, graph & certificate scripts
# ------------------------------------------------------------------------------
echo "[1/5] Re-running Python / Z3 empirical audit, graph & certificate scripts (14/14)..."
PYTHON_BIN="$(find_z3_python || true)"
if [[ -z "$PYTHON_BIN" ]]; then
  echo "ERROR: Could not locate a Python 3 interpreter with z3-solver installed." >&2
  exit 1
fi
Z3_VER="$("$PYTHON_BIN" -c 'import z3; print(z3.get_version_string())')"
echo "      Using $PYTHON_BIN (Z3 $Z3_VER)"

SMT_CERT_BEFORE="$(sha256_file CanonLaw/SMTCertificates.lean)"
CORPUS_LEAN_BEFORE="$(sha256_file CanonLaw/FullCorpusAudit.lean)"
DOSSIER_JSON_BEFORE="$(sha256_file dossier/amendment_proposals.json)"
DOSSIER_MD_BEFORE="$(sha256_file dossier/AMENDMENT_PROPOSALS.md)"
DOSSIER_LEAN_BEFORE="$(sha256_file CanonLaw/AmendmentDossier.lean)"
MODALITY_LEAN_BEFORE="$(sha256_file CanonLaw/CorpusModalityAudit.lean)"
CITEGRAPH_REPORT_BEFORE="$(sha256_file tools/citation_graph_report.json)"
CITEGRAPH_WEB_BEFORE="$(sha256_file web/public/data/citation-graph.json)"

BUILD_LOG="$(mktemp)"
AXIOM_LOG="$(mktemp)"
SMT_TMP_JSON="$(mktemp)"
BEFORE_JSON_DIR="$(mktemp -d)"
cleanup() {
  rm -rf "$BUILD_LOG" "$AXIOM_LOG" "$SMT_TMP_JSON" "$BEFORE_JSON_DIR"
}
trap cleanup EXIT

Z3_WITNESS_REPORTS=(
  "tools/blind_v2_report.json"
  "tools/modality_audit_report.json"
  "tools/particular_law_report.json"
  "tools/novelty_stress_report.json"
  "tools/nonpenal_blind_report.json"
  "tools/consecrated_processual_report.json"
  "tools/sacraments_teaching_temporal_report.json"
)
for rpt in "${Z3_WITNESS_REPORTS[@]}"; do
  cp "$rpt" "$BEFORE_JSON_DIR/$(basename "$rpt")"
done

"$PYTHON_BIN" tools/smt_hunter.py >/dev/null
"$PYTHON_BIN" tools/corpus_audit.py >/dev/null
"$PYTHON_BIN" tools/vocare_peccatores_smt.py >/dev/null
"$PYTHON_BIN" tools/blind_multibook_smt.py >/dev/null
"$PYTHON_BIN" tools/cceo_deep_smt.py >/dev/null
"$PYTHON_BIN" tools/blind_corpus_smt_v2.py >/dev/null
"$PYTHON_BIN" tools/amendment_dossier.py >/dev/null
"$PYTHON_BIN" tools/corpus_modality_audit.py >/dev/null
"$PYTHON_BIN" tools/particular_law_smt.py >/dev/null
"$PYTHON_BIN" tools/novelty_stress_hunter.py >/dev/null
"$PYTHON_BIN" tools/nonpenal_blind_hunter.py >/dev/null
"$PYTHON_BIN" tools/consecrated_processual_hunter.py >/dev/null
"$PYTHON_BIN" tools/sacraments_teaching_temporal_hunter.py >/dev/null
"$PYTHON_BIN" tools/build_citation_graph.py >/dev/null

# Validate the consolidated 30-proposal / 39-web-lag JSON dossier integrity (Tier 1-7: Proposals #1-#30)
"$PYTHON_BIN" - <<'PYEOF'
import json
d = json.load(open("dossier/amendment_proposals.json", encoding="utf-8"))
assert d.get("schema_version") == "1.5.0", d.get("schema_version")
props = d.get("proposals", [])
assert len(props) == 30, f"Expected 30 proposals, got {len(props)}"
ids = [p["id"] for p in props]
for ap in ["AP-4.1", "AP-4.4", "AP-5.1", "AP-5.4", "AP-6.1", "AP-6.3", "AP-7.1", "AP-7.2"]:
    assert ap in ids, f"Missing {ap} in dossier/amendment_proposals.json"
assert d.get("summary", {}).get("vatican_web_edition_lag_canons", 39) == 39, d.get("summary")
cg = json.load(open("tools/citation_graph_report.json", encoding="utf-8"))
assert cg["summary"]["totalNodes"] == 3298, cg["summary"]
assert cg["summary"]["totalPointEdges"] == 881, cg["summary"]
assert cg["summary"]["totalAllEdgesInclRanges"] == 1514, cg["summary"]
assert cg["summary"]["webLagTotal"] == 39, cg["summary"]
PYEOF

SMT_CERT_AFTER="$(sha256_file CanonLaw/SMTCertificates.lean)"
CORPUS_LEAN_AFTER="$(sha256_file CanonLaw/FullCorpusAudit.lean)"
DOSSIER_JSON_AFTER="$(sha256_file dossier/amendment_proposals.json)"
DOSSIER_MD_AFTER="$(sha256_file dossier/AMENDMENT_PROPOSALS.md)"
DOSSIER_LEAN_AFTER="$(sha256_file CanonLaw/AmendmentDossier.lean)"
MODALITY_LEAN_AFTER="$(sha256_file CanonLaw/CorpusModalityAudit.lean)"
CITEGRAPH_REPORT_AFTER="$(sha256_file tools/citation_graph_report.json)"
CITEGRAPH_WEB_AFTER="$(sha256_file web/public/data/citation-graph.json)"

check_hash() {
  local label="$1" before="$2" after="$3"
  if [[ "$before" != "$after" ]]; then
    echo "ERROR: Non-deterministic regeneration in $label!" >&2
    echo "  before: $before" >&2
    echo "  after : $after" >&2
    exit 1
  fi
}

check_hash "CanonLaw/SMTCertificates.lean" "$SMT_CERT_BEFORE" "$SMT_CERT_AFTER"
check_hash "CanonLaw/FullCorpusAudit.lean" "$CORPUS_LEAN_BEFORE" "$CORPUS_LEAN_AFTER"
check_hash "dossier/amendment_proposals.json" "$DOSSIER_JSON_BEFORE" "$DOSSIER_JSON_AFTER"
check_hash "dossier/AMENDMENT_PROPOSALS.md" "$DOSSIER_MD_BEFORE" "$DOSSIER_MD_AFTER"
check_hash "CanonLaw/AmendmentDossier.lean" "$DOSSIER_LEAN_BEFORE" "$DOSSIER_LEAN_AFTER"
check_hash "CanonLaw/CorpusModalityAudit.lean" "$MODALITY_LEAN_BEFORE" "$MODALITY_LEAN_AFTER"
check_hash "tools/citation_graph_report.json" "$CITEGRAPH_REPORT_BEFORE" "$CITEGRAPH_REPORT_AFTER"
check_hash "web/public/data/citation-graph.json" "$CITEGRAPH_WEB_BEFORE" "$CITEGRAPH_WEB_AFTER"

# Cross-architecture semantic & verdict parity check for Z3 SAT-witness JSON reports:
# Every status/verdict, count, census, Latin anchor, and theorem pointer must match 100%,
# while tolerating equally valid Z3 tie-breaking inside unconstrained witness/model subtrees
# across different CPU architectures or Z3 patch releases.
"$PYTHON_BIN" - "$BEFORE_JSON_DIR" "${Z3_WITNESS_REPORTS[@]}" <<'PYEOF'
import hashlib, json, os, sys

before_dir = sys.argv[1]
reports = sys.argv[2:]
def is_z3_model_dict(k, v):
    if not isinstance(v, dict):
        return False
    kl = k.lower()
    if kl in ("witness", "witness_min", "model", "z3_model", "sat_model", "sample_witness", "witness_model"):
        return True
    if kl.endswith("_witness"):
        return True
    if "outcomes" in v:
        return True
    return False

def schema_only(obj):
    if isinstance(obj, dict):
        return {k: schema_only(v) for k, v in obj.items()}
    if isinstance(obj, list):
        return [schema_only(x) for x in obj]
    return type(obj).__name__

def strip_witness_values(obj):
    if isinstance(obj, dict):
        out = {}
        for k, v in obj.items():
            if is_z3_model_dict(k, v):
                out[k] = schema_only(v)
            elif k == "z3_version":
                out[k] = "<z3_version>"
            else:
                out[k] = strip_witness_values(v)
        return out
    if isinstance(obj, list):
        return [strip_witness_values(x) for x in obj]
    return obj

def first_diff(a, b, path="$"):
    if type(a) is not type(b):
        return f"{path}: type {type(a).__name__} != {type(b).__name__}"
    if isinstance(a, dict):
        if set(a.keys()) != set(b.keys()):
            return f"{path}: keys {sorted(a.keys())} != {sorted(b.keys())}"
        for k in sorted(a.keys()):
            d = first_diff(a[k], b[k], f"{path}.{k}")
            if d:
                return d
        return None
    if isinstance(a, list):
        if len(a) != len(b):
            return f"{path}: len {len(a)} != {len(b)}"
        for i, (x, y) in enumerate(zip(a, b)):
            d = first_diff(x, y, f"{path}[{i}]")
            if d:
                return d
        return None
    if a != b:
        return f"{path}: {a!r} != {b!r}"
    return None

for rpt in reports:
    before_path = os.path.join(before_dir, os.path.basename(rpt))
    b_raw = open(before_path, "rb").read()
    a_raw = open(rpt, "rb").read()
    b_sha = hashlib.sha256(b_raw).hexdigest()
    a_sha = hashlib.sha256(a_raw).hexdigest()
    b_obj = json.loads(b_raw.decode("utf-8"))
    a_obj = json.loads(a_raw.decode("utf-8"))
    if b_sha == a_sha:
        mode = f"SHA-256 : {a_sha[:16]}... (exact bit-for-bit)"
    else:
        b_sem = strip_witness_values(b_obj)
        a_sem = strip_witness_values(a_obj)
        if b_sem != a_sem:
            diff = first_diff(b_sem, a_sem)
            print(f"ERROR: Semantic/verdict mismatch in {rpt}: {diff}", file=sys.stderr)
            sys.exit(1)
        mode = f"SHA-256 : {a_sha[:16]}... (100% verdict/census parity)"
    print(f"            {os.path.basename(rpt):38s} {mode}")
PYEOF

echo "      PASS: All 14 scripts succeeded; generated Lean certificates, dossiers & graph match bit-for-bit; 7/7 Z3 reports verified."
echo "            SMTCertificates.lean                   SHA-256 : ${SMT_CERT_AFTER:0:16}..."
echo "            FullCorpusAudit.lean                   SHA-256 : ${CORPUS_LEAN_AFTER:0:16}..."
echo "            AmendmentDossier.lean                  SHA-256 : ${DOSSIER_LEAN_AFTER:0:16}..."
echo "            CorpusModalityAudit.lean               SHA-256 : ${MODALITY_LEAN_AFTER:0:16}..."
echo "            amendment_proposals.json               SHA-256 : ${DOSSIER_JSON_AFTER:0:16}... (30 proposals, 39 web lags)"
echo "            AMENDMENT_PROPOSALS.md                 SHA-256 : ${DOSSIER_MD_AFTER:0:16}..."
echo "            citation_graph_report.json             SHA-256 : ${CITEGRAPH_REPORT_AFTER:0:16}..."
echo "            web/public/data/citation-graph.json    SHA-256 : ${CITEGRAPH_WEB_AFTER:0:16}..."
echo

# ------------------------------------------------------------------------------
# Step 2: Build the full 59-file Lean 4 library & native executables (0 warnings)
# ------------------------------------------------------------------------------
if [[ "$CLEAN_BUILD" -eq 1 ]]; then
  echo "[2/5] Running clean Lean 4 build (lake clean && lake build && lake build canon-smt canon-cli)..."
  lake clean
else
  echo "[2/5] Running Lean 4 build (lake build && lake build canon-smt canon-cli)..."
fi

{
  lake build
  lake build canon-smt canon-cli
} 2>&1 | tee "$BUILD_LOG"

WARN_COUNT="$(grep -cE '(^|: )warning:' "$BUILD_LOG" || true)"
if [[ "$WARN_COUNT" -ne 0 ]]; then
  echo "ERROR: lake build emitted $WARN_COUNT warning(s)." >&2
  exit 1
fi
echo "      PASS: lake build and native executables (canon-smt, canon-cli) succeeded with 0 errors and 0 warnings."
echo

# ------------------------------------------------------------------------------
# Step 3: Run native Lean 4 executables (canon-smt 44/44 Z3 + 11/11 canon-cli)
# ------------------------------------------------------------------------------
echo "[3/5] Running native Lean 4 executables (lake exe canon-smt & lake exe canon-cli)..."
if ! command -v z3 >/dev/null 2>&1; then
  echo "ERROR: z3 CLI binary not found in PATH (required by canon-smt)." >&2
  exit 1
fi
Z3_CLI_VER="$(z3 --version)"
SMT_EXPORT_BEFORE="$(sha256_file tools/lean_smt_export_report.json)"
if [[ "$Z3_CLI_VER" == *"5.3.0"* ]]; then
  lake exe canon-smt >/dev/null
  SMT_EXPORT_AFTER="$(sha256_file tools/lean_smt_export_report.json)"
  check_hash "tools/lean_smt_export_report.json" "$SMT_EXPORT_BEFORE" "$SMT_EXPORT_AFTER"
  SMT_REPORT_USED="tools/lean_smt_export_report.json"
  SMT_HASH_MSG="SHA-256 : ${SMT_EXPORT_AFTER:0:16}... (bit-for-bit match)"
else
  lake exe canon-smt --out "$SMT_TMP_JSON" >/dev/null
  SMT_REPORT_USED="$SMT_TMP_JSON"
  SMT_HASH_MSG="44/44 verified ($Z3_CLI_VER)"
fi
"$PYTHON_BIN" - "$SMT_REPORT_USED" <<'PYEOF'
import json, sys
rep = json.load(open(sys.argv[1], encoding="utf-8"))
assert rep["schema_version"] == "2.4", rep["schema_version"]
assert rep["total_queries"] == 44, rep["total_queries"]
assert rep["passed_queries"] == 44, rep["passed_queries"]
assert rep["sat_queries"] == 22, rep["sat_queries"]
assert rep["sat_models_verified_in_lean"] == 22, rep["sat_models_verified_in_lean"]
assert rep["all_sat_models_verified_in_lean"] is True, rep["all_sat_models_verified_in_lean"]
assert rep["unsat_queries"] == 22, rep["unsat_queries"]
assert rep["all_passed"] is True, rep["all_passed"]
for item in rep["results"]:
    assert item["passed"] is True, item["id"]
    if item["expected"] == "sat":
        assert item["model_verified_in_lean"] is True, item["id"]
PYEOF

lake exe canon-cli audit | grep -q "ALL 6/6 COMPILED-KERNEL INTEGRITY CHECKS PASSED"
lake exe canon-cli help | grep -q "SUBCOMMANDS (11)"
lake exe canon-cli lookup cic 1078 | grep -q "CanonLaw.Marriage"
lake exe canon-cli lookup cceo 1380 | grep -q "CanonLaw.FullCorpusAudit"
lake exe canon-cli dossier | grep -q "Total Legislative Proposals : 30"
lake exe canon-cli conclave --age-at-vacancy 79 --ballots 35 --votes-for 80 --total-electors 120 --post2007 | grep -q "VALID ELECTION"
lake exe canon-cli particular --jurisdiction germany --feast assumption --day monday --kirchenaustritt | grep -q "1117"
lake exe canon-cli open-texture false open moral false | grep -q "KNOWN FALSE"
lake exe canon-cli calendar 2030-12-09 usccb | grep -q "51/25"
lake exe canon-cli calendar 2039-03-25 universal | grep -q "FRIDAY SOLEMNITY LIFT"
lake exe canon-cli velm csam habitual-imperfect cleric | grep -q "CSAM"
lake exe canon-cli velm sexual minor lay-moderator 8 7 | grep -q "Dicastery for the Laity, the Family and Life"
lake exe canon-cli benchmark | grep -q "36/36 (100%)"
lake exe canon-cli benchmark MG-01 | grep -q "Agostino De Angelis"
lake exe canon-cli stats | grep -q "3298"

echo "      PASS: lake exe canon-smt verified 44/44 queries & 22/22 live Z3 SAT models in Lean ($SMT_HASH_MSG)."
echo "      PASS: lake exe canon-cli passed 11/11 subcommands (15 live smoke checks, incl. 6/6 kernel audit)."
echo

# ------------------------------------------------------------------------------
# Step 4: Static soundness scan across all 61 Lean files (59 library + 2 exe)
# ------------------------------------------------------------------------------
echo "[4/5] Running static soundness scan across all Lean files (59 library + 2 exe)..."
STATIC_SUMMARY="$("$PYTHON_BIN" - <<'PYEOF'
import glob, re, sys

lib_files = sorted(["CanonLaw.lean"] + glob.glob("CanonLaw/*.lean"))
exe_files = sorted(["MainSMT.lean", "MainCLI.lean"])
files = lib_files + exe_files
forbidden = [
    "sorry", "admit", "axiom", "unsafe", "partial",
    "implemented_by", "extern", "native_decide", "opaque",
]

lib_lines = 0
total_lines = 0
declared_thms = 0
public_thms = 0
hits = []

def strip_comments_and_strings(src: str) -> str:
    out = []
    i = 0
    n = len(src)
    depth = 0
    in_str = False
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
        elif in_str:
            if src[i] == "\\" and i + 1 < n:
                i += 2
            elif src[i] == '"':
                in_str = False
                i += 1
            else:
                if src[i] == "\n":
                    out.append("\n")
                i += 1
        else:
            if src[i:i+2] == "/-":
                depth = 1
                i += 2
            elif src[i:i+2] == "--":
                j = src.find("\n", i)
                if j == -1:
                    break
                out.append("\n")
                i = j + 1
            elif src[i] == '"':
                in_str = True
                out.append('""')
                i += 1
            else:
                out.append(src[i])
                i += 1
    return "".join(out)

for path in files:
    raw = open(path, encoding="utf-8").read()
    nlines = len(raw.splitlines())
    total_lines += nlines
    if path in lib_files:
        lib_lines += nlines
    cleaned = strip_comments_and_strings(raw)
    declared_thms += len(re.findall(r"^[ \t]*(?:(?:private|protected|@\[[^\]]+\])\s+)*theorem\s+", cleaned, re.M))
    public_thms += len(re.findall(r"^[ \t]*(?:(?:protected|@\[[^\]]+\])\s+)*theorem\s+", cleaned, re.M))
    for tok in forbidden:
        for m in re.finditer(r"\b" + tok + r"\b", cleaned):
            line_no = cleaned[:m.start()].count("\n") + 1
            hits.append(f"{path}:{line_no}: forbidden token '{tok}'")

if hits:
    for h in hits:
        print("FAIL:", h, file=sys.stderr)
    sys.exit(1)

print(f"LIB_FILES={len(lib_files)} LIB_LINES={lib_lines} TOTAL_FILES={len(files)} TOTAL_LINES={total_lines} DECLARED_THMS={declared_thms} PUBLIC_THMS={public_thms} FORBIDDEN_HITS=0")
PYEOF
)"
echo "      PASS: $STATIC_SUMMARY"
echo

# ------------------------------------------------------------------------------
# Step 5: Exhaustive Lean.collectAxioms kernel audit across all 59 library files
# ------------------------------------------------------------------------------
echo "[5/5] Running exhaustive Lean.collectAxioms audit across all compiled constants..."
lake env lean --stdin >"$AXIOM_LOG" <<'LEANEOF'
import Lean
import CanonLaw

open Lean

def allowedAxioms : List Name := [`propext, `Classical.choice, `Quot.sound]

#eval show CoreM Unit from do
  let env ← getEnv
  let modNames := env.header.moduleNames
  let mut totalConsts : Nat := 0
  let mut totalThms : Nat := 0
  let mut badCount : Nat := 0
  let mut usedAxioms : NameSet := {}
  for (name, cinfo) in env.constants.map₁.toList do
    let some modIdx := env.const2ModIdx.get? name | continue
    let modName := modNames[modIdx.toNat]!
    let isCanonMod := modName == `CanonLaw || modName.getRoot == `CanonLaw
    if !isCanonMod then continue
    totalConsts := totalConsts + 1
    if cinfo matches .thmInfo _ then
      totalThms := totalThms + 1
    let axioms ← collectAxioms name
    for ax in axioms do
      usedAxioms := usedAxioms.insert ax
      if !(allowedAxioms.contains ax) then
        IO.println s!"BAD_AXIOM: {name} uses {ax}"
        badCount := badCount + 1
  let sortedAxioms := usedAxioms.toList.map (·.toString)
  IO.println s!"AUDITED_CONSTANTS={totalConsts}"
  IO.println s!"AUDITED_THMINFO={totalThms}"
  IO.println s!"USED_AXIOMS={sortedAxioms}"
  IO.println s!"BAD_AXIOM_COUNT={badCount}"
  if badCount != 0 then
    throwError s!"Disallowed axioms detected: {badCount}"
LEANEOF

AXIOM_OUT="$(cat "$AXIOM_LOG")"
echo "$AXIOM_OUT" | sed 's/^/      /'

BAD_AXIOMS="$(echo "$AXIOM_OUT" | awk -F= '/^BAD_AXIOM_COUNT=/{print $2}')"
AUDITED_CONSTS="$(echo "$AXIOM_OUT" | awk -F= '/^AUDITED_CONSTANTS=/{print $2}')"
AUDITED_THMINFO="$(echo "$AXIOM_OUT" | awk -F= '/^AUDITED_THMINFO=/{print $2}')"
USED_AXIOMS="$(echo "$AXIOM_OUT" | awk -F= '/^USED_AXIOMS=/{print $2}')"

if [[ "$BAD_AXIOMS" != "0" ]]; then
  echo "ERROR: Exhaustive axiom audit reported BAD_AXIOM_COUNT=$BAD_AXIOMS" >&2
  exit 1
fi
echo

# ------------------------------------------------------------------------------
# Final Summary Table
# ------------------------------------------------------------------------------
echo "========================================================================"
echo "  REPRODUCIBILITY SUMMARY"
echo "========================================================================"
printf "  %-34s | %s\n" "Check" "Result"
printf "  %-34s-+-%s\n" "----------------------------------" "------------------------------------"
printf "  %-34s | %s\n" "Z3 SMT, Graph & Dossier (14/14)" "PASS (Z3 $Z3_VER, deterministic)"
printf "  %-34s | %s\n" "Lean 4 Build + Executables" "PASS (59 lib + 2 exe, 0 errors, 0 warnings)"
printf "  %-34s | %s\n" "Native canon-smt & canon-cli" "PASS (44/44 Z3 + 22/22 live models + 11/11 CLI)"
printf "  %-34s | %s\n" "Static Soundness Scan" "PASS ($STATIC_SUMMARY)"
printf "  %-34s | %s\n" "Exhaustive Lean.collectAxioms" "PASS ($AUDITED_CONSTS consts, $AUDITED_THMINFO thmInfo, 0 bad)"
printf "  %-34s | %s\n" "Kernel Axioms Used" "$USED_AXIOMS"
echo "========================================================================"
echo "ALL CHECKS PASSED."
