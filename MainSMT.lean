import CanonLaw.SMTExport
import CanonLaw.SMTExportV2

/-!
# Native Lean 4 → SMT-LIB2 v2.1 Z3 Verification Runner (`MainSMT`)

Executable entrypoint for `lake exe canon-smt`. Executes all **30** single-source
canonical verification queries authored directly in Lean 4:
- **12 v1 queries (`Q1`–`Q6`)** from `CanonLaw.SMTExport.allQueries` (`QF_LIA`), and
- **18 v2 queries (`Q7`–`Q15`)** from `CanonLaw.SMTExportV2.allQueriesV2Extended`
  (`(set-logic ALL)` with `(declare-datatype ...)` finite enum declarations).

For every query, `canon-smt` compiles the Lean AST directly to SMT-LIB2 2.6,
pipes it natively into Z3 (`z3 -smt2 -in smt.random_seed=42`), verifies exact
`sat`/`unsat` agreement, AND for every **SAT** check parses Z3's actual
`(get-model)` output back into a Lean environment via `parseSmtModelV1` /
`parseSmtModelV2` and independently verifies `evalFormula` / `evalFormulaV2`
returns `true` (exiting non-zero if any parsed Z3 model ever fails Lean
evaluation). Emits deterministic `tools/lean_smt_export_report.json`.

Usage:
  lake exe canon-smt [--out <path>] [--z3 <path>] [--print-smt] [--help]

Zero `sorry`, zero `admit`, zero `unsafe`, zero warnings.
-/

open CanonLaw.SMTExport
open CanonLaw.SMTExportV2

namespace CanonLaw.MainSMT

/-- Command-line configuration for the native SMT-LIB2 runner. -/
structure RunnerConfig where
  outPath : String := "tools/lean_smt_export_report.json"
  z3Override : Option String := none
  printSmt : Bool := false
  showHelp : Bool := false
  deriving Repr

/-- Unified execution record for a single Lean-compiled SMT-LIB2 query run against Z3. -/
structure QueryResult where
  id : String
  suite : String
  logic : String
  title : String
  canons : String
  enumDecls : List String
  intVars : List String
  boolVars : List String
  enumVars : List String
  smtLib2 : String
  expectedSat : Bool
  expectedStatus : String
  actualStatus : String
  z3ExitCode : UInt32
  modelVerifiedInLean : Option Bool
  passed : Bool
  modelSummary : String
  stderr : String

/-- Parse command-line arguments cleanly using structural recursion. -/
def parseArgsLoop (args : List String) (cfg : RunnerConfig) : Except String RunnerConfig :=
  match args with
  | [] => .ok cfg
  | "--help" :: rest | "-h" :: rest =>
      parseArgsLoop rest { cfg with showHelp := true }
  | "--print-smt" :: rest =>
      parseArgsLoop rest { cfg with printSmt := true }
  | "--out" :: path :: rest =>
      parseArgsLoop rest { cfg with outPath := path }
  | "--out" :: [] =>
      .error "Missing path argument after --out"
  | "--z3" :: path :: rest =>
      parseArgsLoop rest { cfg with z3Override := some path }
  | "--z3" :: [] =>
      .error "Missing path argument after --z3"
  | flag :: _ =>
      .error s!"Unknown argument: {flag}"

def parseCliArgs (args : List String) : Except String RunnerConfig :=
  parseArgsLoop args {}

/-- Usage banner for `canon-smt`. -/
def usageText : String :=
  "canon-smt — Native Lean 4 -> SMT-LIB2 (QF_LIA + declare-datatype) Z3 Verifier\n" ++
  "Usage: lake exe canon-smt [--out <path>] [--z3 <path>] [--print-smt] [--help]\n" ++
  "  --out <path>   Output JSON report path (default: tools/lean_smt_export_report.json)\n" ++
  "  --z3 <path>    Explicit path to Z3 binary (default: /opt/homebrew/bin/z3 if present, else z3)\n" ++
  "  --print-smt    Print each compiled SMT-LIB2 script before running Z3\n" ++
  "  --help, -h     Show this help message"

/-- Escape a Lean `String` for RFC-8259 JSON string literals. -/
def jsonEscapeChar (c : Char) : String :=
  match c with
  | '"'  => "\\\""
  | '\\' => "\\\\"
  | '\n' => "\\n"
  | '\r' => "\\r"
  | '\t' => "\\t"
  | _    => String.singleton c

def jsonEscape (s : String) : String :=
  String.join (s.toList.map jsonEscapeChar)

def jsonStr (s : String) : String :=
  "\"" ++ jsonEscape s ++ "\""

def jsonStrList (xs : List String) : String :=
  "[" ++ String.intercalate ", " (xs.map jsonStr) ++ "]"

def jsonOptBool : Option Bool → String
  | some true => "true"
  | some false => "false"
  | none => "null"

/-- Collapse multi-line Z3 model output into a single compact deterministic line. -/
def collapseWhitespace (s : String) : String :=
  let tokens := (s.replace "\r" " ").replace "\n" " " |>.splitOn " "
  let nonEmpty := tokens.filter (fun t => !t.isEmpty)
  String.intercalate " " nonEmpty

/-- Extract the first non-empty line (`sat` / `unsat` / `unknown`) and remaining model body. -/
def parseZ3Stdout (stdout : String) : String × String :=
  let lines := (stdout.splitOn "\n").map (fun l => l.trimAscii.toString)
  let nonEmpty := lines.filter (fun l => !l.isEmpty)
  match nonEmpty with
  | [] => ("empty", "")
  | status :: rest =>
      let modelStr := collapseWhitespace (String.intercalate " " rest)
      (status, modelStr)

/-- Resolve the Z3 executable path cleanly across macOS Homebrew and Linux PATH. -/
def resolveZ3Binary (override : Option String) : IO String := do
  match override with
  | some p => pure p
  | none =>
      let brewZ3 : System.FilePath := "/opt/homebrew/bin/z3"
      if (← brewZ3.pathExists) then
        pure "/opt/homebrew/bin/z3"
      else
        pure "z3"

/-- Query `z3 --version` cleanly. -/
def queryZ3Version (z3Bin : String) : IO String := do
  let out ← IO.Process.output { cmd := z3Bin, args := #["--version"] }
  pure out.stdout.trimAscii.toString

/-- Spawn Z3 in SMT-LIB2 stdin mode with deterministic random seed `42`. -/
def invokeZ3Raw (z3Bin : String) (smt : String) : IO (UInt32 × String × String) := do
  let child ← IO.Process.spawn {
    cmd := z3Bin
    args := #["-smt2", "-in", "smt.random_seed=42"]
    stdin := .piped
    stdout := .piped
    stderr := .piped
  }
  let child ← do
    let (stdin, child) ← child.takeStdin
    stdin.putStr smt
    stdin.flush
    pure child
  let stdout ← child.stdout.readToEnd
  let stderr ← child.stderr.readToEnd
  let exitCode ← child.wait
  pure (exitCode, stdout, stderr)

/-- Execute a v1 `SmtQuery` (`Q1`–`Q6`) on Z3 and verify any SAT model inside Lean. -/
def runZ3OnQueryV1 (z3Bin : String) (q : SmtQuery) : IO QueryResult := do
  let smt := emitSmtLib2 q
  let (exitCode, stdout, stderr) ← invokeZ3Raw z3Bin smt
  let (actualStatus, modelSummary) := parseZ3Stdout stdout
  let expectedStatus := if q.expectedSat then "sat" else "unsat"
  let modelCheck : Option Bool :=
    if q.expectedSat then
      if actualStatus == "sat" then
        let parsedEnv := parseSmtModelV1 stdout
        some (evalFormula parsedEnv q.formula)
      else
        some false
    else
      none
  let modelOk := match modelCheck with
    | some ok => ok
    | none => true
  let passed := (exitCode == 0) && (actualStatus == expectedStatus) && modelOk
  pure {
    id := q.id
    suite := "v1_qf_lia"
    logic := "QF_LIA"
    title := q.title
    canons := q.canons
    enumDecls := []
    intVars := q.intVars
    boolVars := q.boolVars
    enumVars := []
    smtLib2 := smt
    expectedSat := q.expectedSat
    expectedStatus := expectedStatus
    actualStatus := actualStatus
    z3ExitCode := exitCode
    modelVerifiedInLean := modelCheck
    passed := passed
    modelSummary := modelSummary
    stderr := stderr.trimAscii.toString
  }

/-- Execute a v2 `SmtQueryV2` (`Q7`–`Q15`, `declare-datatype`) on Z3 and verify any SAT model inside Lean. -/
def runZ3OnQueryV2 (z3Bin : String) (q : SmtQueryV2) : IO QueryResult := do
  let smt := emitSmtLib2V2 q
  let (exitCode, stdout, stderr) ← invokeZ3Raw z3Bin smt
  let (actualStatus, modelSummary) := parseZ3Stdout stdout
  let expectedStatus := if q.expectedSat then "sat" else "unsat"
  let modelCheck : Option Bool :=
    if q.expectedSat then
      if actualStatus == "sat" then
        let parsedEnv := parseSmtModelV2 stdout
        some (evalFormulaV2 parsedEnv q.formula)
      else
        some false
    else
      none
  let modelOk := match modelCheck with
    | some ok => ok
    | none => true
  let passed := (exitCode == 0) && (actualStatus == expectedStatus) && modelOk
  pure {
    id := q.id
    suite := "v2_declare_datatype"
    logic := if q.enumDecls.isEmpty then "QF_LIA" else "ALL"
    title := q.title
    canons := q.canons
    enumDecls := q.enumDecls.map (fun d => d.name)
    intVars := q.intVars
    boolVars := q.boolVars
    enumVars := q.enumVars.map (fun (v, s) => s!"{v}:{s}")
    smtLib2 := smt
    expectedSat := q.expectedSat
    expectedStatus := expectedStatus
    actualStatus := actualStatus
    z3ExitCode := exitCode
    modelVerifiedInLean := modelCheck
    passed := passed
    modelSummary := modelSummary
    stderr := stderr.trimAscii.toString
  }

/-- Serialize a single `QueryResult` to deterministic indented JSON. -/
def resultToJson (r : QueryResult) : String :=
  "    {\n" ++
  s!"      \"id\": {jsonStr r.id},\n" ++
  s!"      \"suite\": {jsonStr r.suite},\n" ++
  s!"      \"logic\": {jsonStr r.logic},\n" ++
  s!"      \"title\": {jsonStr r.title},\n" ++
  s!"      \"canons\": {jsonStr r.canons},\n" ++
  s!"      \"expected\": {jsonStr r.expectedStatus},\n" ++
  s!"      \"actual\": {jsonStr r.actualStatus},\n" ++
  s!"      \"model_verified_in_lean\": {jsonOptBool r.modelVerifiedInLean},\n" ++
  s!"      \"passed\": {if r.passed then "true" else "false"},\n" ++
  s!"      \"z3_exit_code\": {r.z3ExitCode},\n" ++
  s!"      \"enum_decls\": {jsonStrList r.enumDecls},\n" ++
  s!"      \"int_vars\": {jsonStrList r.intVars},\n" ++
  s!"      \"bool_vars\": {jsonStrList r.boolVars},\n" ++
  s!"      \"enum_vars\": {jsonStrList r.enumVars},\n" ++
  s!"      \"model_summary\": {jsonStr r.modelSummary},\n" ++
  s!"      \"smtlib2\": {jsonStr r.smtLib2}\n" ++
  "    }"

/-- Serialize the complete deterministic 30-query verification report JSON. -/
def reportToJson (z3Version : String) (results : List QueryResult) : String :=
  let total := results.length
  let passedCount := (results.filter (fun r => r.passed)).length
  let v1Count := (results.filter (fun r => r.suite == "v1_qf_lia")).length
  let v2Count := (results.filter (fun r => r.suite == "v2_declare_datatype")).length
  let satCount := (results.filter (fun r => r.expectedSat)).length
  let unsatCount := (results.filter (fun r => !r.expectedSat)).length
  let satVerifiedCount :=
    (results.filter (fun r => r.expectedSat && r.modelVerifiedInLean == some true)).length
  let allSatModelsOk := satVerifiedCount == satCount
  let allOk := (passedCount == total) && allSatModelsOk
  let items := String.intercalate ",\n" (results.map resultToJson)
  "{\n" ++
  "  \"schema_version\": \"2.1\",\n" ++
  "  \"generator\": \"CanonLaw.SMTExport + CanonLaw.SMTExportV2 / MainSMT (native Lean 4 -> SMT-LIB2 QF_LIA + declare-datatype)\",\n" ++
  "  \"logics\": [\"QF_LIA\", \"ALL\"],\n" ++
  "  \"smt_random_seed\": 42,\n" ++
  s!"  \"z3_version\": {jsonStr z3Version},\n" ++
  s!"  \"total_queries\": {total},\n" ++
  s!"  \"v1_queries\": {v1Count},\n" ++
  s!"  \"v2_datatype_queries\": {v2Count},\n" ++
  s!"  \"passed_queries\": {passedCount},\n" ++
  s!"  \"sat_queries\": {satCount},\n" ++
  s!"  \"sat_models_verified_in_lean\": {satVerifiedCount},\n" ++
  s!"  \"all_sat_models_verified_in_lean\": {if allSatModelsOk then "true" else "false"},\n" ++
  s!"  \"unsat_queries\": {unsatCount},\n" ++
  s!"  \"all_passed\": {if allOk then "true" else "false"},\n" ++
  "  \"results\": [\n" ++
  items ++ "\n" ++
  "  ]\n" ++
  "}\n"

/-- Pad a string on the right for clean console table formatting. -/
def padRight (s : String) (width : Nat) : String :=
  if s.length >= width then s
  else s ++ String.ofList (List.replicate (width - s.length) ' ')

/-- Format a concise console verification badge per query. -/
def formatCheckBadge (r : QueryResult) : String :=
  if !r.passed then "[FAIL]"
  else match r.modelVerifiedInLean with
    | some true => "[PASS | LEAN-MODEL-OK]"
    | some false => "[FAIL | MODEL-MISMATCH]"
    | none => "[PASS | KERNEL-UNSAT ]"

end CanonLaw.MainSMT

open CanonLaw.MainSMT in
/-- Native Lean 4 entrypoint (`lake exe canon-smt`). -/
def main (args : List String) : IO UInt32 := do
  match parseCliArgs args with
  | .error msg =>
      IO.eprintln s!"Error: {msg}"
      IO.eprintln usageText
      pure 1
  | .ok cfg =>
      if cfg.showHelp then
        IO.println usageText
        pure 0
      else
        let z3Bin ← resolveZ3Binary cfg.z3Override
        let z3Ver ← queryZ3Version z3Bin
        IO.println "CanonLaw Native Lean 4 -> SMT-LIB2 v2.1 Verifier (QF_LIA + declare-datatype)"
        IO.println s!"Z3 Solver: {z3Ver} ({z3Bin})"
        IO.println "------------------------------------------------------------------------------------"
        let mut results : List QueryResult := []
        for q in CanonLaw.SMTExport.allQueries do
          if cfg.printSmt then
            IO.println s!"\n--- {q.id} SMT-LIB2 (v1 QF_LIA) ---"
            IO.print (emitSmtLib2 q)
          let r ← runZ3OnQueryV1 z3Bin q
          IO.println s!"{formatCheckBadge r} {padRight r.id 10} exp={padRight r.expectedStatus 5} got={padRight r.actualStatus 5} | {r.title}"
          if !r.stderr.isEmpty then
            IO.eprintln s!"  stderr: {r.stderr}"
          results := results ++ [r]
        for q in CanonLaw.SMTExportV2.allQueriesV2Extended do
          if cfg.printSmt then
            IO.println s!"\n--- {q.id} SMT-LIB2 (v2 declare-datatype) ---"
            IO.print (emitSmtLib2V2 q)
          let r ← runZ3OnQueryV2 z3Bin q
          IO.println s!"{formatCheckBadge r} {padRight r.id 10} exp={padRight r.expectedStatus 5} got={padRight r.actualStatus 5} | {r.title}"
          if !r.stderr.isEmpty then
            IO.eprintln s!"  stderr: {r.stderr}"
          results := results ++ [r]
        let total := results.length
        let passedCount := (results.filter (fun r => r.passed)).length
        let satCount := (results.filter (fun r => r.expectedSat)).length
        let satVerifiedCount :=
          (results.filter (fun r => r.expectedSat && r.modelVerifiedInLean == some true)).length
        let jsonOut := reportToJson z3Ver results
        IO.FS.writeFile cfg.outPath jsonOut
        IO.println "------------------------------------------------------------------------------------"
        IO.println s!"Summary: {passedCount}/{total} Lean-emitted SMT-LIB2 queries verified by Z3 ({satVerifiedCount}/{satCount} SAT models parsed & verified in Lean)."
        IO.println s!"Report written to: {cfg.outPath}"
        if passedCount == total && satVerifiedCount == satCount then pure 0 else pure 1
