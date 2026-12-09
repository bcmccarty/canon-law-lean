import CanonLaw.SMTExport

/-!
# Native Lean 4 → SMT-LIB2 Z3 Verification Runner (`MainSMT`)

Executable entrypoint for `lake exe canon-smt`. Iterates over all 12 flagship
single-source-of-truth queries in `CanonLaw.SMTExport.allQueries`, compiles
each `SmtFormula` directly to SMT-LIB2 (`QF_LIA`) via `emitSmtLib2`, pipes the
generated script into Z3 (`z3 -smt2 -in smt.random_seed=42`), verifies exact
`sat`/`unsat` agreement against Lean's kernel-checked expectations, prints a
summary table, and writes deterministic `tools/lean_smt_export_report.json`.

Usage:
  lake exe canon-smt [--out <path>] [--z3 <path>] [--print-smt] [--help]

Zero `sorry`, zero `admit`, zero `unsafe`, zero `partial`, zero warnings.
-/

open CanonLaw.SMTExport

namespace CanonLaw.MainSMT

/-- Command-line configuration for the native SMT-LIB2 runner. -/
structure RunnerConfig where
  outPath : String := "tools/lean_smt_export_report.json"
  z3Override : Option String := none
  printSmt : Bool := false
  showHelp : Bool := false
  deriving Repr

/-- Execution record for a single Lean-compiled SMT-LIB2 query run against Z3. -/
structure QueryResult where
  query : SmtQuery
  smtLib2 : String
  expectedStatus : String
  actualStatus : String
  z3ExitCode : UInt32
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
  "canon-smt — Native Lean 4 -> SMT-LIB2 (QF_LIA) Z3 Verification Runner\n" ++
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

/-- Pipe a single compiled SMT-LIB2 script directly into `z3 -smt2 -in smt.random_seed=42`. -/
def runZ3OnQuery (z3Bin : String) (q : SmtQuery) : IO QueryResult := do
  let smt := emitSmtLib2 q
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
  let (actualStatus, modelSummary) := parseZ3Stdout stdout
  let expectedStatus := if q.expectedSat then "sat" else "unsat"
  let passed := (exitCode == 0) && (actualStatus == expectedStatus)
  pure {
    query := q
    smtLib2 := smt
    expectedStatus := expectedStatus
    actualStatus := actualStatus
    z3ExitCode := exitCode
    passed := passed
    modelSummary := modelSummary
    stderr := stderr.trimAscii.toString
  }

/-- Serialize a single `QueryResult` to deterministic indented JSON. -/
def resultToJson (r : QueryResult) : String :=
  "    {\n" ++
  s!"      \"id\": {jsonStr r.query.id},\n" ++
  s!"      \"title\": {jsonStr r.query.title},\n" ++
  s!"      \"canons\": {jsonStr r.query.canons},\n" ++
  s!"      \"expected\": {jsonStr r.expectedStatus},\n" ++
  s!"      \"actual\": {jsonStr r.actualStatus},\n" ++
  s!"      \"passed\": {if r.passed then "true" else "false"},\n" ++
  s!"      \"z3_exit_code\": {r.z3ExitCode},\n" ++
  s!"      \"int_vars\": {jsonStrList r.query.intVars},\n" ++
  s!"      \"bool_vars\": {jsonStrList r.query.boolVars},\n" ++
  s!"      \"model_summary\": {jsonStr r.modelSummary},\n" ++
  s!"      \"smtlib2\": {jsonStr r.smtLib2}\n" ++
  "    }"

/-- Serialize the complete deterministic verification report JSON. -/
def reportToJson (z3Version : String) (results : List QueryResult) : String :=
  let total := results.length
  let passedCount := (results.filter (fun r => r.passed)).length
  let satCount := (results.filter (fun r => r.query.expectedSat)).length
  let unsatCount := (results.filter (fun r => !r.query.expectedSat)).length
  let allOk := passedCount == total
  let items := String.intercalate ",\n" (results.map resultToJson)
  "{\n" ++
  "  \"schema_version\": \"1.0\",\n" ++
  "  \"generator\": \"CanonLaw.SMTExport / MainSMT (native Lean 4 -> SMT-LIB2 QF_LIA)\",\n" ++
  "  \"logic\": \"QF_LIA\",\n" ++
  "  \"smt_random_seed\": 42,\n" ++
  s!"  \"z3_version\": {jsonStr z3Version},\n" ++
  s!"  \"total_queries\": {total},\n" ++
  s!"  \"passed_queries\": {passedCount},\n" ++
  s!"  \"sat_queries\": {satCount},\n" ++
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
        IO.println s!"CanonLaw Native Lean 4 -> SMT-LIB2 (QF_LIA) Verifier"
        IO.println s!"Z3 Solver: {z3Ver} ({z3Bin})"
        IO.println "------------------------------------------------------------------------"
        let mut results : List QueryResult := []
        for q in allQueries do
          if cfg.printSmt then
            IO.println s!"\n--- {q.id} SMT-LIB2 ---"
            IO.print (emitSmtLib2 q)
          let r ← runZ3OnQuery z3Bin q
          let tag := if r.passed then "[PASS]" else "[FAIL]"
          IO.println s!"{tag} {padRight q.id 10} expected={padRight r.expectedStatus 6} actual={padRight r.actualStatus 6} | {q.title}"
          if !r.stderr.isEmpty then
            IO.eprintln s!"  stderr: {r.stderr}"
          results := results ++ [r]
        let total := results.length
        let passedCount := (results.filter (fun r => r.passed)).length
        let jsonOut := reportToJson z3Ver results
        IO.FS.writeFile cfg.outPath jsonOut
        IO.println "------------------------------------------------------------------------"
        IO.println s!"Summary: {passedCount}/{total} Lean-emitted QF_LIA queries verified by Z3."
        IO.println s!"Report written to: {cfg.outPath}"
        if passedCount == total then pure 0 else pure 1
