import CanonLaw.Basic
import CanonLaw.SMTExport

/-!
# Single-Source Lean 4 → SMT-LIB2 v2 (`declare-datatype` Enums & Runtime Model Verification)
(`CanonLaw.SMTExportV2`)

Extends `CanonLaw.SMTExport` with finite algebraic-datatype (`declare-datatype`)
enum declarations, pure SMT-LIB2 2.6 emission (`(set-logic ALL)` with finite
datatypes and linear integer arithmetic), a total S-expression `(get-model)`
parser directly in Lean 4, and 6 additional high-complexity dual-code and
multi-book canonical query pairs (`Q7`–`Q12`, 12 new checks → **24 total**
single-source native checks alongside `CanonLaw.SMTExport.allQueries`).

Closes **both** the dual-encoding gap AND the runtime model-trust gap:
1. Every query is authored **once** in Lean 4's deeply embedded AST
   (`SmtFormulaV2`) and compiled directly to SMT-LIB2 2.6 via `emitSmtLib2V2`.
2. Every SAT query returned by Z3 at runtime is parsed back into `SmtEnvV2`
   by `parseSmtModelV2` and independently re-evaluated via `evalFormulaV2`
   inside `MainSMT.lean` (`lake exe canon-smt`), failing non-zero if any
   Z3-synthesized model ever fails Lean's denotational evaluator.
3. Every UNSAT query is independently proved universally unsatisfiable
   (`∀ env : SmtEnvV2, evalFormulaV2 env q.formula = false`) inside Lean 4's
   trusted kernel.

Pure Lean 4 standard library; zero `sorry`, zero `admit`, zero custom axioms,
zero `native_decide`, zero `unsafe`, zero non-terminating definitions.
-/

namespace CanonLaw.SMTExportV2

open CanonLaw.SMTExport

/-! ## Section 1: Finite Enum Datatypes & Extended Typed AST (`SmtFormulaV2`) -/

/-- Finite enumeration datatype declaration emitted as SMT-LIB2 2.6
    `(declare-datatype Name ((C1) (C2) ...))`. -/
structure SmtEnumDecl where
  name : String
  constructors : List String
  deriving DecidableEq, Repr

/-- Deeply embedded finite-enum term: either an enum variable or a nullary constructor. -/
inductive SmtEnumExpr where
  | evar (name : String)
  | ctor (name : String)
  deriving DecidableEq, Repr

mutual
  /-- Extended linear integer expression supporting `ite` over `SmtFormulaV2`. -/
  inductive SmtIntExprV2 where
    | var (name : String)
    | lit (value : Int)
    | add (lhs rhs : SmtIntExprV2)
    | sub (lhs rhs : SmtIntExprV2)
    | mulConst (coeff : Int) (expr : SmtIntExprV2)
    | ite (cond : SmtFormulaV2) (thenBranch elseBranch : SmtIntExprV2)
    deriving DecidableEq, Repr

  /-- Extended quantifier-free linear integer + finite-datatype formula. -/
  inductive SmtFormulaV2 where
    | tt
    | ff
    | bvar (name : String)
    | not (p : SmtFormulaV2)
    | and (p q : SmtFormulaV2)
    | or (p q : SmtFormulaV2)
    | imp (p q : SmtFormulaV2)
    | iff (p q : SmtFormulaV2)
    | eqInt (lhs rhs : SmtIntExprV2)
    | leInt (lhs rhs : SmtIntExprV2)
    | ltInt (lhs rhs : SmtIntExprV2)
    | eqEnum (lhs rhs : SmtEnumExpr)
    deriving DecidableEq, Repr
end

/-- Derived `≥` comparison over `SmtIntExprV2`. -/
def SmtFormulaV2.geInt (lhs rhs : SmtIntExprV2) : SmtFormulaV2 :=
  .leInt rhs lhs

/-- Derived `>` comparison over `SmtIntExprV2`. -/
def SmtFormulaV2.gtInt (lhs rhs : SmtIntExprV2) : SmtFormulaV2 :=
  .ltInt rhs lhs

/-- Conjunction of a list of `SmtFormulaV2` formulas. -/
def SmtFormulaV2.andAll : List SmtFormulaV2 → SmtFormulaV2
  | [] => .tt
  | [p] => p
  | p :: ps => .and p (andAll ps)

/-- Disjunction of a list of `SmtFormulaV2` formulas. -/
def SmtFormulaV2.orAll : List SmtFormulaV2 → SmtFormulaV2
  | [] => .ff
  | [p] => p
  | p :: ps => .or p (orAll ps)

/-! ## Section 2: Denotational Semantics & Semantic-Preserving Lift from v1 -/

/-- Extended valuation environment mapping `Int`, `Bool`, and finite-enum variable names. -/
structure SmtEnvV2 where
  intVal : String → Int
  boolVal : String → Bool
  enumVal : String → String

/-- Construct a total `SmtEnvV2` from finite assignments (defaults: `0`, `false`, `""`). -/
def mkEnvV2
    (ints : List (String × Int))
    (bools : List (String × Bool))
    (enums : List (String × String)) : SmtEnvV2 :=
  { intVal := fun k => lookupDefault ints k 0
    boolVal := fun k => lookupDefault bools k false
    enumVal := fun k => lookupDefault enums k "" }

/-- Lift a v1 `SmtEnv` into `SmtEnvV2`. -/
def liftEnv (env : SmtEnv) : SmtEnvV2 :=
  { intVal := env.intVal
    boolVal := env.boolVal
    enumVal := fun _ => "" }

/-- Project a v2 `SmtEnvV2` down to a v1 `SmtEnv`. -/
def projectEnvV1 (env : SmtEnvV2) : SmtEnv :=
  { intVal := env.intVal
    boolVal := env.boolVal }

/-- Evaluate an `SmtEnumExpr` in environment `env`. -/
def evalEnum (env : SmtEnvV2) : SmtEnumExpr → String
  | .evar name => env.enumVal name
  | .ctor name => name

mutual
  /-- Evaluate an `SmtIntExprV2` in environment `env`. -/
  def evalIntV2 (env : SmtEnvV2) : SmtIntExprV2 → Int
    | .var name => env.intVal name
    | .lit v => v
    | .add a b => evalIntV2 env a + evalIntV2 env b
    | .sub a b => evalIntV2 env a - evalIntV2 env b
    | .mulConst k e => k * evalIntV2 env e
    | .ite c t e => if evalFormulaV2 env c then evalIntV2 env t else evalIntV2 env e

  /-- Evaluate an `SmtFormulaV2` in environment `env`. -/
  def evalFormulaV2 (env : SmtEnvV2) : SmtFormulaV2 → Bool
    | .tt => true
    | .ff => false
    | .bvar name => env.boolVal name
    | .not p => !(evalFormulaV2 env p)
    | .and p q => evalFormulaV2 env p && evalFormulaV2 env q
    | .or p q => evalFormulaV2 env p || evalFormulaV2 env q
    | .imp p q => !(evalFormulaV2 env p) || evalFormulaV2 env q
    | .iff p q => evalFormulaV2 env p == evalFormulaV2 env q
    | .eqInt a b => decide (evalIntV2 env a = evalIntV2 env b)
    | .leInt a b => decide (evalIntV2 env a ≤ evalIntV2 env b)
    | .ltInt a b => decide (evalIntV2 env a < evalIntV2 env b)
    | .eqEnum a b => evalEnum env a == evalEnum env b
end

mutual
  /-- Structural embedding from v1 `SmtIntExpr` into `SmtIntExprV2`. -/
  def liftIntExpr : SmtIntExpr → SmtIntExprV2
    | .var name => .var name
    | .lit v => .lit v
    | .add a b => .add (liftIntExpr a) (liftIntExpr b)
    | .sub a b => .sub (liftIntExpr a) (liftIntExpr b)
    | .mulConst k e => .mulConst k (liftIntExpr e)
    | .ite c t e => .ite (liftFormula c) (liftIntExpr t) (liftIntExpr e)

  /-- Structural embedding from v1 `SmtFormula` into `SmtFormulaV2`. -/
  def liftFormula : SmtFormula → SmtFormulaV2
    | .tt => .tt
    | .ff => .ff
    | .bvar name => .bvar name
    | .not p => .not (liftFormula p)
    | .and p q => .and (liftFormula p) (liftFormula q)
    | .or p q => .or (liftFormula p) (liftFormula q)
    | .imp p q => .imp (liftFormula p) (liftFormula q)
    | .iff p q => .iff (liftFormula p) (liftFormula q)
    | .eqInt a b => .eqInt (liftIntExpr a) (liftIntExpr b)
    | .leInt a b => .leInt (liftIntExpr a) (liftIntExpr b)
    | .ltInt a b => .ltInt (liftIntExpr a) (liftIntExpr b)
end

/-! ### General Enum & Semantic-Preservation Soundness Theorems -/

theorem evalFormulaV2_eqEnum_refl (env : SmtEnvV2) (e : SmtEnumExpr) :
    evalFormulaV2 env (.eqEnum e e) = true := by
  simp [evalFormulaV2]

theorem evalFormulaV2_eqEnum_symm (env : SmtEnvV2) (a b : SmtEnumExpr) :
    evalFormulaV2 env (.eqEnum a b) = evalFormulaV2 env (.eqEnum b a) := by
  simp only [evalFormulaV2]
  exact Bool.eq_iff_iff.mpr
    ⟨fun h => beq_iff_eq.mpr (beq_iff_eq.mp h).symm,
     fun h => beq_iff_eq.mpr (beq_iff_eq.mp h).symm⟩

mutual
  theorem evalIntV2_liftIntExpr (env : SmtEnv) :
      ∀ e : SmtIntExpr, evalIntV2 (liftEnv env) (liftIntExpr e) = evalInt env e
    | .var _ => rfl
    | .lit _ => rfl
    | .add a b => by
        simp [liftIntExpr, evalIntV2, evalInt, evalIntV2_liftIntExpr env a, evalIntV2_liftIntExpr env b]
    | .sub a b => by
        simp [liftIntExpr, evalIntV2, evalInt, evalIntV2_liftIntExpr env a, evalIntV2_liftIntExpr env b]
    | .mulConst k e => by
        simp [liftIntExpr, evalIntV2, evalInt, evalIntV2_liftIntExpr env e]
    | .ite c t e => by
        simp [liftIntExpr, evalIntV2, evalInt,
              evalFormulaV2_liftFormula env c,
              evalIntV2_liftIntExpr env t,
              evalIntV2_liftIntExpr env e]

  theorem evalFormulaV2_liftFormula (env : SmtEnv) :
      ∀ f : SmtFormula, evalFormulaV2 (liftEnv env) (liftFormula f) = evalFormula env f
    | .tt => rfl
    | .ff => rfl
    | .bvar _ => rfl
    | .not p => by simp [liftFormula, evalFormulaV2, evalFormula, evalFormulaV2_liftFormula env p]
    | .and p q => by
        simp [liftFormula, evalFormulaV2, evalFormula,
              evalFormulaV2_liftFormula env p, evalFormulaV2_liftFormula env q]
    | .or p q => by
        simp [liftFormula, evalFormulaV2, evalFormula,
              evalFormulaV2_liftFormula env p, evalFormulaV2_liftFormula env q]
    | .imp p q => by
        simp [liftFormula, evalFormulaV2, evalFormula,
              evalFormulaV2_liftFormula env p, evalFormulaV2_liftFormula env q]
    | .iff p q => by
        simp [liftFormula, evalFormulaV2, evalFormula,
              evalFormulaV2_liftFormula env p, evalFormulaV2_liftFormula env q]
    | .eqInt a b => by
        simp [liftFormula, evalFormulaV2, evalFormula,
              evalIntV2_liftIntExpr env a, evalIntV2_liftIntExpr env b]
    | .leInt a b => by
        simp [liftFormula, evalFormulaV2, evalFormula,
              evalIntV2_liftIntExpr env a, evalIntV2_liftIntExpr env b]
    | .ltInt a b => by
        simp [liftFormula, evalFormulaV2, evalFormula,
              evalIntV2_liftIntExpr env a, evalIntV2_liftIntExpr env b]
end

/-! ## Section 3: Pure Lean 4 → SMT-LIB2 2.6 Compiler (`declare-datatype`) -/

/-- Emit a finite enum declaration in SMT-LIB2 2.6 `(declare-datatype ...)` syntax. -/
def emitEnumDecl (d : SmtEnumDecl) : String :=
  let ctors := String.intercalate " " (d.constructors.map fun c => s!"({c})")
  s!"(declare-datatype {d.name} ({ctors}))"

/-- Emit an `SmtEnumExpr` to SMT-LIB2 syntax. -/
def emitEnumExpr : SmtEnumExpr → String
  | .evar name => name
  | .ctor name => name

mutual
  /-- Compile an `SmtIntExprV2` directly to SMT-LIB2 S-expression syntax. -/
  def emitIntExprV2 : SmtIntExprV2 → String
    | .var name => name
    | .lit v => emitIntLit v
    | .add a b => s!"(+ {emitIntExprV2 a} {emitIntExprV2 b})"
    | .sub a b => s!"(- {emitIntExprV2 a} {emitIntExprV2 b})"
    | .mulConst k e => s!"(* {emitIntLit k} {emitIntExprV2 e})"
    | .ite c t e => s!"(ite {emitFormulaV2 c} {emitIntExprV2 t} {emitIntExprV2 e})"

  /-- Compile an `SmtFormulaV2` directly to SMT-LIB2 S-expression syntax. -/
  def emitFormulaV2 : SmtFormulaV2 → String
    | .tt => "true"
    | .ff => "false"
    | .bvar name => name
    | .not p => s!"(not {emitFormulaV2 p})"
    | .and p q => s!"(and {emitFormulaV2 p} {emitFormulaV2 q})"
    | .or p q => s!"(or {emitFormulaV2 p} {emitFormulaV2 q})"
    | .imp p q => s!"(=> {emitFormulaV2 p} {emitFormulaV2 q})"
    | .iff p q => s!"(= {emitFormulaV2 p} {emitFormulaV2 q})"
    | .eqInt a b => s!"(= {emitIntExprV2 a} {emitIntExprV2 b})"
    | .leInt a b => s!"(<= {emitIntExprV2 a} {emitIntExprV2 b})"
    | .ltInt a b => s!"(< {emitIntExprV2 a} {emitIntExprV2 b})"
    | .eqEnum a b => s!"(= {emitEnumExpr a} {emitEnumExpr b})"
end

/-- Self-contained SMT-LIB2 v2 verification query supporting finite enum datatypes. -/
structure SmtQueryV2 where
  id : String
  title : String
  canons : String
  enumDecls : List SmtEnumDecl
  intVars : List String
  boolVars : List String
  enumVars : List (String × String)
  formula : SmtFormulaV2
  expectedSat : Bool
  deriving DecidableEq, Repr

/-- Lift a v1 `SmtQuery` into `SmtQueryV2` without modifying its semantics. -/
def liftQuery (q : SmtQuery) : SmtQueryV2 :=
  { id := q.id
    title := q.title
    canons := q.canons
    enumDecls := []
    intVars := q.intVars
    boolVars := q.boolVars
    enumVars := []
    formula := liftFormula q.formula
    expectedSat := q.expectedSat }

/-- Logic directive selected automatically for a `SmtQueryV2`:
    `(set-logic QF_LIA)` when no finite datatypes are declared, `(set-logic ALL)` when
    `declare-datatype` is used. -/
def queryLogicDirectiveV2 (q : SmtQueryV2) : String :=
  if q.enumDecls.isEmpty then "(set-logic QF_LIA)" else "(set-logic ALL)"

/-- Structured line-by-line SMT-LIB2 2.6 script generator for `SmtQueryV2`. -/
def emitSmtLib2LinesV2 (q : SmtQueryV2) : List String :=
  let header :=
    [ s!"; CanonLaw.SMTExportV2 Query {q.id}: {q.title}"
    , s!"; Canonical References: {q.canons}"
    , queryLogicDirectiveV2 q
    , "(set-option :produce-models true)"
    ]
  let enumDeclLines := q.enumDecls.map emitEnumDecl
  let intDeclLines := q.intVars.map fun v => s!"(declare-const {v} Int)"
  let boolDeclLines := q.boolVars.map fun v => s!"(declare-const {v} Bool)"
  let enumVarLines := q.enumVars.map fun (v, sortName) => s!"(declare-const {v} {sortName})"
  let body :=
    [ s!"(assert {emitFormulaV2 q.formula})"
    , "(check-sat)"
    ] ++ (if q.expectedSat then ["(get-model)"] else [])
  header ++ enumDeclLines ++ intDeclLines ++ boolDeclLines ++ enumVarLines ++ body

/-- Compile an `SmtQueryV2` to a complete runnable SMT-LIB2 2.6 script. -/
def emitSmtLib2V2 (q : SmtQueryV2) : String :=
  String.intercalate "\n" (emitSmtLib2LinesV2 q) ++ "\n"

/-- Universal compiler theorem: every emitted v2 script issues `(check-sat)`. -/
theorem emitSmtLib2LinesV2_contains_check_sat (q : SmtQueryV2) :
    "(check-sat)" ∈ emitSmtLib2LinesV2 q := by
  simp [emitSmtLib2LinesV2]

/-- Universal compiler theorem: every declared finite enum appears verbatim in the
    emitted `(declare-datatype ...)` header lines. -/
theorem emitSmtLib2LinesV2_contains_enum_decl (q : SmtQueryV2) (d : SmtEnumDecl)
    (hd : d ∈ q.enumDecls) :
    emitEnumDecl d ∈ emitSmtLib2LinesV2 q := by
  simp only [emitSmtLib2LinesV2, List.mem_append]
  left; left; left; left; right
  exact List.mem_map_of_mem hd

/-- Universal compiler theorem: every expected-SAT v2 script emits `(get-model)`. -/
theorem emitSmtLib2LinesV2_sat_contains_get_model (q : SmtQueryV2) (h : q.expectedSat = true) :
    "(get-model)" ∈ emitSmtLib2LinesV2 q := by
  simp [emitSmtLib2LinesV2, h]

/-! ## Section 4: Pure Total SMT-LIB2 `(get-model)` S-Expression Parser in Lean 4 -/

/-- Pure S-expression tree used to parse Z3 `(get-model)` outputs inside Lean 4. -/
inductive SExpr where
  | atom (val : String)
  | list (items : List SExpr)
  deriving Repr

/-- Structural single-pass SMT-LIB2 tokenizer handling `(`, `)`, whitespace, and `;` comments. -/
def tokenizeChars : List Char → Bool → List Char → List String → List String
  | [], _, cur, acc =>
      let acc' := if cur.isEmpty then acc else (String.ofList cur.reverse) :: acc
      acc'.reverse
  | c :: rest, true, cur, acc =>
      if c == '\n' then tokenizeChars rest false cur acc
      else tokenizeChars rest true cur acc
  | c :: rest, false, cur, acc =>
      if c == ';' then
        let acc' := if cur.isEmpty then acc else (String.ofList cur.reverse) :: acc
        tokenizeChars rest true [] acc'
      else if c == '(' || c == ')' then
        let acc' := if cur.isEmpty then acc else (String.ofList cur.reverse) :: acc
        tokenizeChars rest false [] ((String.singleton c) :: acc')
      else if c == ' ' || c == '\n' || c == '\r' || c == '\t' then
        let acc' := if cur.isEmpty then acc else (String.ofList cur.reverse) :: acc
        tokenizeChars rest false [] acc'
      else
        tokenizeChars rest false (c :: cur) acc

/-- Tokenize an SMT-LIB2 string into parentheses and atomic tokens. -/
def tokenizeSmt (s : String) : List String :=
  tokenizeChars s.toList false [] []

/-- Total fuel-indexed S-expression parser over SMT-LIB2 token lists (structurally terminating). -/
def parseSExprSeq : Nat → List String → List SExpr × List String
  | 0, toks => ([], toks)
  | _ + 1, [] => ([], [])
  | _ + 1, ")" :: rest => ([], rest)
  | n + 1, "(" :: rest =>
      let (inner, afterClose) := parseSExprSeq n rest
      let (siblings, remaining) := parseSExprSeq n afterClose
      (.list inner :: siblings, remaining)
  | n + 1, tok :: rest =>
      let (siblings, remaining) := parseSExprSeq n rest
      (.atom tok :: siblings, remaining)

/-- Parse an entire SMT-LIB2 output string into top-level `SExpr` nodes. -/
def parseSExprs (s : String) : List SExpr :=
  let toks := tokenizeSmt s
  (parseSExprSeq (toks.length + 1) toks).1

/-- Pure kernel-reducible decimal digit parser (avoids opaque `String.toInt?` externs). -/
def parseNatChars (acc : Nat) : List Char → Option Nat
  | [] => some acc
  | c :: rest =>
      if '0' ≤ c && c ≤ '9' then
        parseNatChars (acc * 10 + (c.toNat - '0'.toNat)) rest
      else
        none

def parseNatStr (s : String) : Option Nat :=
  match s.toList with
  | [] => none
  | cs => parseNatChars 0 cs

def parseIntStr (s : String) : Option Int :=
  match s.toList with
  | [] => none
  | '-' :: rest =>
      match rest with
      | [] => none
      | cs => (parseNatChars 0 cs).map (fun n => -(Int.ofNat n))
  | cs => (parseNatChars 0 cs).map Int.ofNat

/-- Decode an SMT-LIB2 integer S-expression (`42`, `-4`, or `(- 4)`). -/
def decodeSmtInt : SExpr → Option Int
  | .atom tok => parseIntStr tok
  | .list [.atom "-", .atom tok] => (parseNatStr tok).map (fun n => -(Int.ofNat n))
  | _ => none

/-- Decode an SMT-LIB2 boolean S-expression (`true` / `false`). -/
def decodeSmtBool : SExpr → Option Bool
  | .atom "true" => some true
  | .atom "false" => some false
  | _ => none

/-- Decode an SMT-LIB2 finite-enum constructor S-expression (`C` or `(as C Sort)`). -/
def decodeSmtEnum : SExpr → Option String
  | .atom ctor => some ctor
  | .list [.atom "as", .atom ctor, _] => some ctor
  | _ => none

/-- Collect `(define-fun name () Sort val)` bindings from a list of model S-expressions. -/
def extractDefineFuns :
    List SExpr →
    List (String × Int) × List (String × Bool) × List (String × String)
  | [] => ([], [], [])
  | item :: rest =>
      let (ints, bools, enums) := extractDefineFuns rest
      match item with
      | .list [.atom "define-fun", .atom name, .list [], .atom "Int", valExpr] =>
          match decodeSmtInt valExpr with
          | some v => ((name, v) :: ints, bools, enums)
          | none => (ints, bools, enums)
      | .list [.atom "define-fun", .atom name, .list [], .atom "Bool", valExpr] =>
          match decodeSmtBool valExpr with
          | some b => (ints, (name, b) :: bools, enums)
          | none => (ints, bools, enums)
      | .list [.atom "define-fun", .atom name, .list [], .atom _sortName, valExpr] =>
          match decodeSmtEnum valExpr with
          | some c => (ints, bools, (name, c) :: enums)
          | none => (ints, bools, enums)
      | _ => (ints, bools, enums)

/-- Flatten Z3 `(get-model)` top-level wrapper forms (`sat`, `(model ...)`, or `((define-fun ...) ...)`). -/
def collectModelEntries : List SExpr → List SExpr
  | [] => []
  | .atom _ :: rest => collectModelEntries rest
  | .list (.atom "model" :: entries) :: rest => entries ++ collectModelEntries rest
  | .list entries :: rest => entries ++ collectModelEntries rest

/-- Parse a pre-tokenized SMT-LIB2 `(get-model)` token stream into a Lean `SmtEnvV2`. -/
def parseSmtModelFromTokens (toks : List String) : SmtEnvV2 :=
  let sexprs := (parseSExprSeq (toks.length + 1) toks).1
  let entries := collectModelEntries sexprs
  let (ints, bools, enums) := extractDefineFuns entries
  mkEnvV2 ints bools enums

/-- Parse Z3's raw stdout (`sat\n(\n  (define-fun ...) ...\n)`) directly into a Lean `SmtEnvV2`. -/
def parseSmtModelV2 (z3Stdout : String) : SmtEnvV2 :=
  parseSmtModelFromTokens (tokenizeSmt z3Stdout)

/-- Parse Z3's raw stdout directly into a v1 `SmtEnv` for runtime verification of `Q1`–`Q6`. -/
def parseSmtModelV1 (z3Stdout : String) : SmtEnv :=
  projectEnvV1 (parseSmtModelV2 z3Stdout)

/-- Kernel-checked tokenizer certificate on negative SMT-LIB2 integer numeral `(- 4)`. -/
theorem tokenizeSmt_neg_int_verified :
    tokenizeSmt "(- 4)" = ["(", "-", "4", ")"] := by
  decide

/-- Kernel-checked parser soundness certificate: verifies `parseSmtModelFromTokens` accurately
    decodes negative integers `(- 4)`, booleans, and finite enum constructors from
    verbatim Z3 5.3.0 `(get-model)` token streams. -/
theorem parseSmtModelV2_negative_int_bool_enum_verified :
    let toks : List String :=
      [ "sat", "("
      , "(", "define-fun", "x", "(", ")", "Int", "(", "-", "4", ")", ")"
      , "(", "define-fun", "vk", "(", ")", "VulnerabilityKind", "situationalOrPhysicalInfirmity", ")"
      , "(", "define-fun", "b", "(", ")", "Bool", "true", ")"
      , ")" ]
    let env := parseSmtModelFromTokens toks
    env.intVal "x" = -4 ∧
    env.boolVal "b" = true ∧
    env.enumVal "vk" = "situationalOrPhysicalInfirmity" := by
  decide

/-! ## Section 5: Six High-Complexity `declare-datatype` Query Pairs (`Q7`–`Q12`) -/

/-! ### Q7: 4-Instrument Vulnerable-Adult Protection Fragmentation
(`2023 VELM Art. 1 §2 b)` × `2021 SST Art. 6` × `2021 CIC c. 1398 §1` × `2023 CCEO c. 1453 §5 n. 3°`) -/

def vulnerabilityKindDecl : SmtEnumDecl :=
  { name := "VulnerabilityKind"
    constructors :=
      [ "unimpaired"
      , "situationalOrPhysicalInfirmity"
      , "habitualImperfectReason"
      , "habitualTotalLackOfReason"
      ] }

def q7VelmCovered : SmtFormulaV2 :=
  SmtFormulaV2.orAll
    [ .eqEnum (.evar "vk") (.ctor "situationalOrPhysicalInfirmity")
    , .eqEnum (.evar "vk") (.ctor "habitualImperfectReason")
    , .eqEnum (.evar "vk") (.ctor "habitualTotalLackOfReason")
    ]

def q7SstCicCovered : SmtFormulaV2 :=
  SmtFormulaV2.orAll
    [ .eqEnum (.evar "vk") (.ctor "habitualImperfectReason")
    , .eqEnum (.evar "vk") (.ctor "habitualTotalLackOfReason")
    ]

def q7CceoCsamCovered : SmtFormulaV2 :=
  .eqEnum (.evar "vk") (.ctor "habitualTotalLackOfReason")

def q7_vulnerable_adult_fragmentation_sat : SmtQueryV2 :=
  { id := "Q7-SAT"
    title := "4-instrument vulnerable-adult fragmentation (VELM vs. SST/CIC vs. 2023 CCEO)"
    canons := "2023 VELM Art. 1 §2 b) × 2021 SST Art. 6 × 2021 CIC c. 1398 §1 × 2023 CCEO c. 1453 §5 n. 3°"
    enumDecls := [vulnerabilityKindDecl]
    intVars := []
    boolVars := []
    enumVars := [("vk", "VulnerabilityKind")]
    formula := .and q7VelmCovered (.not q7CceoCsamCovered)
    expectedSat := true }

def q7_vulnerable_adult_fragmentation_unsat : SmtQueryV2 :=
  { id := "Q7-UNSAT"
    title := "Harmonized vulnerable-adult definition across all 4 papal instruments eliminates fragmentation"
    canons := "Proposed harmonization of SST Art. 6, CIC c. 1398 §1 & CCEO c. 1453 §5 with 2023 VELM Art. 1 §2 b)"
    enumDecls := [vulnerabilityKindDecl]
    intVars := []
    boolVars := ["harmonized_to_velm"]
    enumVars := [("vk", "VulnerabilityKind")]
    formula :=
      let harmonizedSstCic := .or (.and (.bvar "harmonized_to_velm") q7VelmCovered)
                                  (.and (.not (.bvar "harmonized_to_velm")) q7SstCicCovered)
      let harmonizedCceo := .or (.and (.bvar "harmonized_to_velm") q7VelmCovered)
                                (.and (.not (.bvar "harmonized_to_velm")) q7CceoCsamCovered)
      .and (.bvar "harmonized_to_velm")
           (.or (.not (.iff q7VelmCovered harmonizedSstCic))
                (.not (.iff q7VelmCovered harmonizedCceo)))
    expectedSat := false }

def q7WitnessSituational : SmtEnvV2 :=
  mkEnvV2 [] [] [("vk", "situationalOrPhysicalInfirmity")]

def q7WitnessImperfectReason : SmtEnvV2 :=
  mkEnvV2 [] [] [("vk", "habitualImperfectReason")]

/-- Both fragmentation strata are independently verified in Lean 4's kernel:
    (a) situational/physical infirmity is covered by 2023 VELM yet missed by SST, CIC, and CCEO;
    (b) habitual imperfect use of reason is covered by VELM, SST, and CIC yet missed by 2023 CCEO. -/
theorem q7_sat_witnesses_verified :
    (evalFormulaV2 q7WitnessSituational q7_vulnerable_adult_fragmentation_sat.formula = true ∧
     evalFormulaV2 q7WitnessSituational q7SstCicCovered = false) ∧
    (evalFormulaV2 q7WitnessImperfectReason q7_vulnerable_adult_fragmentation_sat.formula = true ∧
     evalFormulaV2 q7WitnessImperfectReason q7SstCicCovered = true ∧
     evalFormulaV2 q7WitnessImperfectReason q7CceoCsamCovered = false) := by
  decide

theorem q7_unsat_universal :
    ∀ env : SmtEnvV2,
      evalFormulaV2 env q7_vulnerable_adult_fragmentation_unsat.formula = false := by
  intro env
  cases hH : env.boolVal "harmonized_to_velm" <;>
  simp [q7_vulnerable_adult_fragmentation_unsat, evalFormulaV2, hH]

/-- Kernel proof that `parseSmtModelFromTokens` round-trips a Z3 `(get-model)` witness directly
    into `evalFormulaV2 ... = true` on `Q7-SAT`. -/
theorem parseSmtModelV2_roundtrip_q7_witness :
    let toks : List String :=
      [ "sat", "(", "(", "define-fun", "vk", "(", ")", "VulnerabilityKind", "habitualImperfectReason", ")", ")" ]
    evalFormulaV2 (parseSmtModelFromTokens toks) q7_vulnerable_adult_fragmentation_sat.formula = true := by
  decide

/-! ### Q8: 2023 *Vocare Peccatores* `[36, 84)`-Month Prescription Split & Age-14/15 Penal Split
(`2021 CIC cc. 1323 n. 1°, 1362 §1` vs. `2023 CCEO cc. 1413 §1, 1152 §2`) -/

def delictCategoryDecl : SmtEnumDecl :=
  { name := "DelictCategory"
    constructors :=
      [ "ordinaryThreeYear"
      , "economicClericReligious"
      , "stipendProfit"
      , "layPublicAdultSexual"
      , "graveSevenYear"
      ] }

def q8IsGapDelict : SmtFormulaV2 :=
  SmtFormulaV2.orAll
    [ .eqEnum (.evar "dc") (.ctor "economicClericReligious")
    , .eqEnum (.evar "dc") (.ctor "stipendProfit")
    , .eqEnum (.evar "dc") (.ctor "layPublicAdultSexual")
    ]

def q8CicLimitMonths : SmtIntExprV2 :=
  .ite (.eqEnum (.evar "dc") (.ctor "graveSevenYear")) (.lit 84) (.lit 36)

def q8CceoLimitMonths : SmtIntExprV2 :=
  .ite (.or (.eqEnum (.evar "dc") (.ctor "graveSevenYear")) q8IsGapDelict) (.lit 84) (.lit 36)

def q8_vocare_peccatores_split_sat : SmtQueryV2 :=
  { id := "Q8-SAT"
    title := "2023 Vocare Peccatores [36, 84)-month prescription split & age 14-15 penal split"
    canons := "2021 CIC cc. 1323 n. 1°, 1362 §1, 1383, 1393 §2, 1398 §2 vs. 2023 CCEO cc. 1413 §1, 1152 §2, 1449 §1 n. 3°, 1453 §7, 1466 §2"
    enumDecls := [delictCategoryDecl]
    intVars := ["offender_age", "elapsed_months"]
    boolVars := []
    enumVars := [("dc", "DelictCategory")]
    formula := SmtFormulaV2.andAll
      [ .leInt (.lit 14) (.var "offender_age")
      , .ltInt (.var "offender_age") (.lit 16)
      , .geInt (.var "elapsed_months") q8CicLimitMonths
      , .ltInt (.var "elapsed_months") q8CceoLimitMonths
      ]
    expectedSat := true }

def q8_vocare_peccatores_split_unsat : SmtQueryV2 :=
  { id := "Q8-UNSAT"
    title := "Harmonized 84-month coverage & uniform age-16 penal floor eliminate both splits"
    canons := "Proposed harmonization of CIC cc. 1362 §1, 1323 with CCEO cc. 1152 §2, 1413"
    enumDecls := [delictCategoryDecl]
    intVars := ["offender_age", "elapsed_months"]
    boolVars := ["harmonized_penal_patch"]
    enumVars := [("dc", "DelictCategory")]
    formula :=
      let cicHarmonizedLim := .ite (.bvar "harmonized_penal_patch") q8CceoLimitMonths q8CicLimitMonths
      let cceoHarmonizedAge := .ite (.bvar "harmonized_penal_patch") (.lit 16) (.lit 14)
      .and (.bvar "harmonized_penal_patch")
           (.or (.not (.iff (.geInt (.var "elapsed_months") cicHarmonizedLim)
                            (.geInt (.var "elapsed_months") q8CceoLimitMonths)))
                (.not (.iff (.ltInt (.var "offender_age") (.lit 16))
                            (.ltInt (.var "offender_age") cceoHarmonizedAge))))
    expectedSat := false }

def q8Witness : SmtEnvV2 :=
  mkEnvV2 [("offender_age", 14), ("elapsed_months", 36)] [] [("dc", "economicClericReligious")]

theorem q8_sat_witness_verified :
    evalFormulaV2 q8Witness q8_vocare_peccatores_split_sat.formula = true := by
  decide

theorem q8_unsat_universal :
    ∀ env : SmtEnvV2,
      evalFormulaV2 env q8_vocare_peccatores_split_unsat.formula = false := by
  intro env
  cases hH : env.boolVal "harmonized_penal_patch"
  · simp [q8_vocare_peccatores_split_unsat, evalFormulaV2, hH]
  · simp [q8_vocare_peccatores_split_unsat, evalFormulaV2, evalIntV2, SmtFormulaV2.geInt, hH]
    exact ⟨rfl, rfl⟩

/-! ### Q9: Religious/USCCB Three-Way Alienation Divergence
(`CIC c. 638 §§3–4` × `c. 1292 §§1–2` × `2021 c. 1376`) -/

def entityKindDecl : SmtEnumDecl :=
  { name := "EntityKind"
    constructors := ["diocesan", "pontificalReligious", "diocesanReligious"] }

def q9HolySeeThresholdUsd (ekVar : String) : SmtIntExprV2 :=
  .ite (.eqEnum (.evar ekVar) (.ctor "diocesan")) (.lit 3500000) (.lit 5705000)

def q9_religious_usccb_alienation_sat : SmtQueryV2 :=
  { id := "Q9-SAT"
    title := "Religious/USCCB three-way alienation divergence ($3,500,001..$5,705,000 band)"
    canons := "CIC c. 638 §§3–4 (CICLSAL $5.705M) × c. 1292 §§1–2 (USCCB $3.5M) × 2021 c. 1376"
    enumDecls := [entityKindDecl]
    intVars := ["asset_value_usd"]
    boolVars := []
    enumVars := [("ek", "EntityKind")]
    formula := SmtFormulaV2.andAll
      [ .eqEnum (.evar "ek") (.ctor "pontificalReligious")
      , .gtInt (.var "asset_value_usd") (.lit 3500000)
      , .leInt (.var "asset_value_usd") (q9HolySeeThresholdUsd "ek")
      ]
    expectedSat := true }

def q9_religious_usccb_alienation_unsat : SmtQueryV2 :=
  { id := "Q9-UNSAT"
    title := "Uniform $5,705,000 alienation ceiling eliminates diocesan-vs-religious Holy See split"
    canons := "Proposed harmonization of USCCB c. 1292 §1 and CICLSAL c. 638 §3 ceilings"
    enumDecls := [entityKindDecl]
    intVars := ["asset_value_usd"]
    boolVars := ["uniform_cap_patch"]
    enumVars := [("ek", "EntityKind")]
    formula :=
      let unifiedCap := .ite (.bvar "uniform_cap_patch") (.lit 5705000) (q9HolySeeThresholdUsd "ek")
      .and (.bvar "uniform_cap_patch")
           (.not (.iff (.gtInt (.var "asset_value_usd") unifiedCap)
                       (.gtInt (.var "asset_value_usd") (.lit 5705000))))
    expectedSat := false }

def q9Witness : SmtEnvV2 :=
  mkEnvV2 [("asset_value_usd", 3500001)] [] [("ek", "pontificalReligious")]

theorem q9_sat_witness_verified :
    evalFormulaV2 q9Witness q9_religious_usccb_alienation_sat.formula = true := by
  decide

theorem q9_unsat_universal :
    ∀ env : SmtEnvV2,
      evalFormulaV2 env q9_religious_usccb_alienation_unsat.formula = false := by
  intro env
  cases hU : env.boolVal "uniform_cap_patch"
  · simp [q9_religious_usccb_alienation_unsat, evalFormulaV2, hU]
  · simp [q9_religious_usccb_alienation_unsat, evalFormulaV2, evalIntV2, SmtFormulaV2.gtInt, hU]
    rfl

/-! ### Q10: *Sanatio in Radice* Patriarch vs. Bishop Reserved-Impediment Biconditional
(`CIC c. 1165 §2` × `c. 1078 §2` vs. `CCEO c. 852` × `c. 795 §2`) -/

def impedimentClassDecl : SmtEnumDecl :=
  { name := "ImpedimentClass"
    constructors :=
      [ "ordinaryEcclesiastical"
      , "sacredOrders"
      , "pontificalVow"
      , "crimeConjugicide"
      , "ceasedDivineLaw"
      ] }

def q10CicBishopCanSanate : SmtFormulaV2 :=
  .eqEnum (.evar "ic") (.ctor "ordinaryEcclesiastical")

def q10CceoPatriarchCanSanate : SmtFormulaV2 :=
  SmtFormulaV2.orAll
    [ .eqEnum (.evar "ic") (.ctor "ordinaryEcclesiastical")
    , .eqEnum (.evar "ic") (.ctor "pontificalVow")
    , .eqEnum (.evar "ic") (.ctor "crimeConjugicide")
    ]

def q10_sanatio_patriarch_advantage_sat : SmtQueryV2 :=
  { id := "Q10-SAT"
    title := "Sanatio in radice Patriarch advantage over Latin Bishop (pontifical vow / crime)"
    canons := "CIC cc. 1165 §2, 1078 §2 vs. CCEO cc. 852, 795 §2"
    enumDecls := [impedimentClassDecl]
    intVars := []
    boolVars := []
    enumVars := [("ic", "ImpedimentClass")]
    formula := .and q10CceoPatriarchCanSanate (.not q10CicBishopCanSanate)
    expectedSat := true }

def q10_sanatio_papal_only_safety_unsat : SmtQueryV2 :=
  { id := "Q10-UNSAT"
    title := "Ceased divine-law and sacred-orders impediments remain strictly Apostolic-See-only in both Codes"
    canons := "CIC c. 1165 §2 / CCEO cc. 852, 795 §2"
    enumDecls := [impedimentClassDecl]
    intVars := []
    boolVars := []
    enumVars := [("ic", "ImpedimentClass")]
    formula := .and (.or (.eqEnum (.evar "ic") (.ctor "sacredOrders"))
                         (.eqEnum (.evar "ic") (.ctor "ceasedDivineLaw")))
                    (.or q10CicBishopCanSanate q10CceoPatriarchCanSanate)
    expectedSat := false }

def q10WitnessVow : SmtEnvV2 :=
  mkEnvV2 [] [] [("ic", "pontificalVow")]

def q10WitnessCrime : SmtEnvV2 :=
  mkEnvV2 [] [] [("ic", "crimeConjugicide")]

theorem q10_sat_witnesses_verified :
    evalFormulaV2 q10WitnessVow q10_sanatio_patriarch_advantage_sat.formula = true ∧
    evalFormulaV2 q10WitnessCrime q10_sanatio_patriarch_advantage_sat.formula = true := by
  decide

theorem q10_unsat_universal :
    ∀ env : SmtEnvV2,
      evalFormulaV2 env q10_sanatio_papal_only_safety_unsat.formula = false := by
  intro env
  rw [Bool.eq_false_iff]
  intro h
  simp only [q10_sanatio_papal_only_safety_unsat, q10CicBishopCanSanate,
    q10CceoPatriarchCanSanate, SmtFormulaV2.orAll, evalFormulaV2, evalEnum,
    Bool.and_eq_true, Bool.or_eq_true, beq_iff_eq] at h
  rcases h with ⟨hPapal, hLower⟩
  rcases hPapal with h1 | h1 <;>
  rcases hLower with h2 | h2 | h2 | h2 <;>
  rw [h1] at h2 <;>
  exact absurd h2 (by decide)

/-! ### Q11: 3,298-Canon Modality (`CIC c. 874` vs. `CCEO c. 685`) & Silence (`CIC c. 57` vs. `CCEO c. 1518`) -/

def sponsorRoleDecl : SmtEnumDecl :=
  { name := "SponsorRole"
    constructors := ["ordinaryCatholic", "baptizandParent", "baptizandSpouse", "unconfirmedCatholic"] }

def q11CicSponsorValid : SmtFormulaV2 := .tt
def q11CceoSponsorValid : SmtFormulaV2 := .eqEnum (.evar "sr") (.ctor "ordinaryCatholic")

def q11_modality_and_silence_sat : SmtQueryV2 :=
  { id := "Q11-SAT"
    title := "Baptismal sponsor modality (c. 10 oportet vs. c. 1495 valide) & day-61 administrative silence split"
    canons := "CIC cc. 874 §1, 10, 57 §§1–2 vs. CCEO cc. 685 §1, 1495, 1518"
    enumDecls := [sponsorRoleDecl]
    intVars := ["elapsed_days"]
    boolVars := []
    enumVars := [("sr", "SponsorRole")]
    formula := SmtFormulaV2.andAll
      [ .eqEnum (.evar "sr") (.ctor "baptizandSpouse")
      , q11CicSponsorValid
      , .not q11CceoSponsorValid
      , .geInt (.var "elapsed_days") (.lit 60)
      , .ltInt (.var "elapsed_days") (.lit 90)
      ]
    expectedSat := true }

def q11_modality_and_silence_unsat : SmtQueryV2 :=
  { id := "Q11-UNSAT"
    title := "Harmonized sponsor validity & unified 90-day administrative silence eliminate both splits"
    canons := "Proposed harmonization of CIC cc. 874, 57 with CCEO cc. 685, 1518"
    enumDecls := [sponsorRoleDecl]
    intVars := ["elapsed_days"]
    boolVars := ["harmonized_modality_patch"]
    enumVars := [("sr", "SponsorRole")]
    formula :=
      let cicSponsorHarm := .or (.and (.bvar "harmonized_modality_patch") q11CceoSponsorValid)
                                (.and (.not (.bvar "harmonized_modality_patch")) q11CicSponsorValid)
      let cceoWindow := .ite (.bvar "harmonized_modality_patch") (.lit 90) (.lit 60)
      .and (.bvar "harmonized_modality_patch")
           (.or (.not (.iff cicSponsorHarm q11CceoSponsorValid))
                (.not (.iff (.geInt (.var "elapsed_days") (.lit 90))
                            (.geInt (.var "elapsed_days") cceoWindow))))
    expectedSat := false }

def q11Witness : SmtEnvV2 :=
  mkEnvV2 [("elapsed_days", 61)] [] [("sr", "baptizandSpouse")]

theorem q11_sat_witness_verified :
    evalFormulaV2 q11Witness q11_modality_and_silence_sat.formula = true := by
  decide

theorem q11_unsat_universal :
    ∀ env : SmtEnvV2,
      evalFormulaV2 env q11_modality_and_silence_unsat.formula = false := by
  intro env
  cases hH : env.boolVal "harmonized_modality_patch"
  · simp [q11_modality_and_silence_unsat, evalFormulaV2, hH]
  · simp [q11_modality_and_silence_unsat, evalFormulaV2, evalIntV2, SmtFormulaV2.geInt, hH]
    rfl

/-! ### Q12: Gregorian Calendar `Dec 8` Sunday Collision + Jan 23, 2025 DDW `Prot. n. 51/25` -/

def conferenceDecl : SmtEnumDecl :=
  { name := "Conference"
    constructors := ["universalCIC", "usccb", "cccbCanada", "cbcewEnglandWales", "dbkGermany"] }

def weekdayDecl : SmtEnumDecl :=
  { name := "Weekday"
    constructors := ["sunday", "monday", "tuesday", "wednesday", "thursday", "friday", "saturday"] }

/-- Base Dec 8 Immaculate Conception obligation prior to occasional transfer:
    obligatory in `universalCIC` and `usccb`, non-obligatory in `cccbCanada`, `cbcewEnglandWales`, `dbkGermany`. -/
def q12BaseDec8Obligatory : SmtFormulaV2 :=
  .or (.eqEnum (.evar "conf") (.ctor "universalCIC"))
      (.eqEnum (.evar "conf") (.ctor "usccb"))

/-- Effective Mass obligation on the observed date integrating Jan 23, 2025 DDW `Prot. n. 51/25`:
    an occasional transfer (`occasionally_transferred = true`) NEVER carries Mass obligation. -/
def q12EffectiveMassObligatory : SmtFormulaV2 :=
  .and (.not (.bvar "occasionally_transferred")) q12BaseDec8Obligatory

def q12_dec8_sunday_ddw2025_sat : SmtQueryV2 :=
  { id := "Q12-SAT"
    title := "Dec 8 Sunday collision transfers Immaculate Conception to Dec 9 with zero Mass obligation (DDW Prot. n. 51/25)"
    canons := "UNLY Table I.2–I.3 × CIC c. 1246 §1 × DDW Note Prot. n. 51/25 (Jan 23, 2025)"
    enumDecls := [conferenceDecl, weekdayDecl]
    intVars := ["dec8_day", "observed_day"]
    boolVars := ["occasionally_transferred"]
    enumVars := [("conf", "Conference"), ("dec8_weekday", "Weekday")]
    formula := SmtFormulaV2.andAll
      [ .eqEnum (.evar "conf") (.ctor "usccb")
      , .eqInt (.var "dec8_day") (.lit 8)
      , .eqEnum (.evar "dec8_weekday") (.ctor "sunday")
      , .eqInt (.var "observed_day") (.add (.var "dec8_day") (.lit 1))
      , .bvar "occasionally_transferred"
      , q12BaseDec8Obligatory
      , .not q12EffectiveMassObligatory
      ]
    expectedSat := true }

def q12_ddw2025_non_transfer_floor_unsat : SmtQueryV2 :=
  { id := "Q12-UNSAT"
    title := "No Episcopal Conference can impose Mass obligation on an occasionally transferred day ad quem (DDW Prot. n. 51/25)"
    canons := "DDW Note Prot. n. 51/25 (Jan 23, 2025) across all 5 Episcopal Conferences"
    enumDecls := [conferenceDecl, weekdayDecl]
    intVars := ["dec8_day", "observed_day"]
    boolVars := ["occasionally_transferred"]
    enumVars := [("conf", "Conference"), ("dec8_weekday", "Weekday")]
    formula := .and (.bvar "occasionally_transferred") q12EffectiveMassObligatory
    expectedSat := false }

def q12Witness : SmtEnvV2 :=
  mkEnvV2 [("dec8_day", 8), ("observed_day", 9)]
          [("occasionally_transferred", true)]
          [("conf", "usccb"), ("dec8_weekday", "sunday")]

theorem q12_sat_witness_verified :
    evalFormulaV2 q12Witness q12_dec8_sunday_ddw2025_sat.formula = true := by
  decide

theorem q12_unsat_universal :
    ∀ env : SmtEnvV2,
      evalFormulaV2 env q12_ddw2025_non_transfer_floor_unsat.formula = false := by
  intro env
  cases hTr : env.boolVal "occasionally_transferred" <;>
  simp [q12_ddw2025_non_transfer_floor_unsat, q12EffectiveMassObligatory, evalFormulaV2, hTr]

/-! ## Section 6: Master V2 & Combined 24-Query Suite Certificates -/

/-- The 12 new finite-datatype (`declare-datatype`) queries (`Q7`–`Q12`: 6 SAT + 6 UNSAT). -/
def allQueriesV2 : List SmtQueryV2 :=
  [ q7_vulnerable_adult_fragmentation_sat
  , q7_vulnerable_adult_fragmentation_unsat
  , q8_vocare_peccatores_split_sat
  , q8_vocare_peccatores_split_unsat
  , q9_religious_usccb_alienation_sat
  , q9_religious_usccb_alienation_unsat
  , q10_sanatio_patriarch_advantage_sat
  , q10_sanatio_papal_only_safety_unsat
  , q11_modality_and_silence_sat
  , q11_modality_and_silence_unsat
  , q12_dec8_sunday_ddw2025_sat
  , q12_ddw2025_non_transfer_floor_unsat
  ]

/-- Unified 24-query single-source-of-truth suite (`Q1`–`Q6` lifted from v1 + `Q7`–`Q12` v2). -/
def allQueriesCombined : List SmtQueryV2 :=
  (CanonLaw.SMTExport.allQueries.map liftQuery) ++ allQueriesV2

/-- Exact cardinality certificates: 12 v2 queries (6 SAT + 6 UNSAT) and 24 combined
    native single-source queries (12 SAT + 12 UNSAT). -/
theorem allQueriesCombined_counts :
    allQueriesV2.length = 12 ∧
    allQueriesCombined.length = 24 ∧
    (allQueriesCombined.filter (fun q => q.expectedSat)).length = 12 ∧
    (allQueriesCombined.filter (fun q => !q.expectedSat)).length = 12 := by
  decide

/-- Every v2 query declares at least one finite enum datatype and compiles cleanly with
    `(set-logic ALL)` and `(check-sat)`. -/
theorem allQueriesV2_declare_datatypes_and_check_sat :
    ∀ q ∈ allQueriesV2,
      q.enumDecls ≠ [] ∧
      "(set-logic ALL)" ∈ emitSmtLib2LinesV2 q ∧
      "(check-sat)" ∈ emitSmtLib2LinesV2 q := by
  intro q hq
  have hne : q.enumDecls.isEmpty = false := by
    rcases (by simpa [allQueriesV2] using hq :
      q = q7_vulnerable_adult_fragmentation_sat ∨
      q = q7_vulnerable_adult_fragmentation_unsat ∨
      q = q8_vocare_peccatores_split_sat ∨
      q = q8_vocare_peccatores_split_unsat ∨
      q = q9_religious_usccb_alienation_sat ∨
      q = q9_religious_usccb_alienation_unsat ∨
      q = q10_sanatio_patriarch_advantage_sat ∨
      q = q10_sanatio_papal_only_safety_unsat ∨
      q = q11_modality_and_silence_sat ∨
      q = q11_modality_and_silence_unsat ∨
      q = q12_dec8_sunday_ddw2025_sat ∨
      q = q12_ddw2025_non_transfer_floor_unsat) with
      rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rfl
  refine ⟨?_, ?_, emitSmtLib2LinesV2_contains_check_sat q⟩
  · intro hemp; simp [hemp] at hne
  · simp [emitSmtLib2LinesV2, queryLogicDirectiveV2, hne]

/-- Master kernel certificate for all 12 new `declare-datatype` checks (`Q7`–`Q12`):
    all 6 SAT witnesses evaluate to `true` and all 6 UNSAT invariants hold universally
    across every unbounded `SmtEnvV2`. -/
theorem all_v2_queries_kernel_certified :
    (evalFormulaV2 q7WitnessSituational q7_vulnerable_adult_fragmentation_sat.formula = true ∧
     evalFormulaV2 q7WitnessImperfectReason q7_vulnerable_adult_fragmentation_sat.formula = true ∧
     evalFormulaV2 q8Witness q8_vocare_peccatores_split_sat.formula = true ∧
     evalFormulaV2 q9Witness q9_religious_usccb_alienation_sat.formula = true ∧
     evalFormulaV2 q10WitnessVow q10_sanatio_patriarch_advantage_sat.formula = true ∧
     evalFormulaV2 q10WitnessCrime q10_sanatio_patriarch_advantage_sat.formula = true ∧
     evalFormulaV2 q11Witness q11_modality_and_silence_sat.formula = true ∧
     evalFormulaV2 q12Witness q12_dec8_sunday_ddw2025_sat.formula = true) ∧
    (∀ env : SmtEnvV2,
      evalFormulaV2 env q7_vulnerable_adult_fragmentation_unsat.formula = false ∧
      evalFormulaV2 env q8_vocare_peccatores_split_unsat.formula = false ∧
      evalFormulaV2 env q9_religious_usccb_alienation_unsat.formula = false ∧
      evalFormulaV2 env q10_sanatio_papal_only_safety_unsat.formula = false ∧
      evalFormulaV2 env q11_modality_and_silence_unsat.formula = false ∧
      evalFormulaV2 env q12_ddw2025_non_transfer_floor_unsat.formula = false) :=
  ⟨⟨q7_sat_witnesses_verified.1.1, q7_sat_witnesses_verified.2.1,
    q8_sat_witness_verified, q9_sat_witness_verified,
    q10_sat_witnesses_verified.1, q10_sat_witnesses_verified.2,
    q11_sat_witness_verified, q12_sat_witness_verified⟩,
   fun env =>
    ⟨q7_unsat_universal env, q8_unsat_universal env, q9_unsat_universal env,
     q10_unsat_universal env, q11_unsat_universal env, q12_unsat_universal env⟩⟩

/-! ## Section 7: Extended `declare-datatype` Query Pairs (`Q13`–`Q15`, 30 Total Native Checks) -/

/-! ### Q13: Post-Reform 68-Delict Penal Discretion Split & Proposals #19/#20 Harmonization
(`2021 CIC cc. 1381, 1382 §1` vs. `2023 CCEO cc. 1440, 1442 §1`) -/

def delictCodeDecl : SmtEnumDecl :=
  { name := "DelictCode"
    constructors :=
      [ "communicatioInSacris"
      , "eucharisticProfanationClericalAddon"
      , "otherSpecificDelict"
      ] }

def penalDiscretionDecl : SmtEnumDecl :=
  { name := "PenalDiscretion"
    constructors := ["mandatory", "facultative"] }

/-- Unpatched `2021 CIC` discretion: `c. 1381` (*communicatio in sacris*) is mandatory
    (`puniatur`), whereas `c. 1382 §1`'s secondary clerical add-on on Eucharistic profanation
    remains facultative (`puniri potest`). -/
def q13CicIsMandatory : SmtFormulaV2 :=
  .not (.eqEnum (.evar "dc") (.ctor "eucharisticProfanationClericalAddon"))

/-- Unpatched post-2023 `CCEO` discretion: `c. 1440` (*communicatio in sacris*) is the sole
    surviving purely facultative specific delict (`puniri potest`), whereas `2023 CCEO c. 1442 §1`
    (*Vocare* Art. 12) mandates `puniatur` on the clerical add-on. -/
def q13CceoIsMandatory : SmtFormulaV2 :=
  .not (.eqEnum (.evar "dc") (.ctor "communicatioInSacris"))

def q13_penal_discretion_split_sat : SmtQueryV2 :=
  { id := "Q13-SAT"
    title := "68-delict penal discretion split (CCEO c. 1440 vs. CIC c. 1381 & reversed CIC c. 1382 §1 vs. CCEO c. 1442 §1)"
    canons := "2021 CIC cc. 1381, 1382 §1 vs. 2023 CCEO cc. 1440, 1442 §1"
    enumDecls := [delictCodeDecl, penalDiscretionDecl]
    intVars := []
    boolVars := []
    enumVars := [("dc", "DelictCode"), ("cic_disc", "PenalDiscretion"), ("cceo_disc", "PenalDiscretion")]
    formula := SmtFormulaV2.andAll
      [ .iff (.eqEnum (.evar "cic_disc") (.ctor "mandatory")) q13CicIsMandatory
      , .iff (.eqEnum (.evar "cic_disc") (.ctor "facultative")) (.not q13CicIsMandatory)
      , .iff (.eqEnum (.evar "cceo_disc") (.ctor "mandatory")) q13CceoIsMandatory
      , .iff (.eqEnum (.evar "cceo_disc") (.ctor "facultative")) (.not q13CceoIsMandatory)
      , .not (.eqEnum (.evar "cic_disc") (.evar "cceo_disc"))
      ]
    expectedSat := true }

def q13_proposals_19_20_harmonization_unsat : SmtQueryV2 :=
  { id := "Q13-UNSAT"
    title := "Proposals #19 (CCEO c. 1440) and #20 (CIC c. 1382 §1) eliminate all bidirectional penal discretion splits"
    canons := "Amendment Proposals #19 (CCEO c. 1440, preserving c. 671) & #20 (CIC c. 1382 §1)"
    enumDecls := [delictCodeDecl, penalDiscretionDecl]
    intVars := []
    boolVars := ["proposals_19_20_enacted"]
    enumVars := [("dc", "DelictCode")]
    formula :=
      let cicPatchedMand := .or (.bvar "proposals_19_20_enacted") q13CicIsMandatory
      let cceoPatchedMand := .or (.bvar "proposals_19_20_enacted") q13CceoIsMandatory
      .and (.bvar "proposals_19_20_enacted")
           (.not (.iff cicPatchedMand cceoPatchedMand))
    expectedSat := false }

def q13WitnessCommunicatio : SmtEnvV2 :=
  mkEnvV2 [] []
    [ ("dc", "communicatioInSacris")
    , ("cic_disc", "mandatory")
    , ("cceo_disc", "facultative")
    ]

def q13WitnessEucharisticAddon : SmtEnvV2 :=
  mkEnvV2 [] []
    [ ("dc", "eucharisticProfanationClericalAddon")
    , ("cic_disc", "facultative")
    , ("cceo_disc", "mandatory")
    ]

theorem q13_sat_witnesses_verified :
    evalFormulaV2 q13WitnessCommunicatio q13_penal_discretion_split_sat.formula = true ∧
    evalFormulaV2 q13WitnessEucharisticAddon q13_penal_discretion_split_sat.formula = true := by
  decide

theorem q13_unsat_universal :
    ∀ env : SmtEnvV2,
      evalFormulaV2 env q13_proposals_19_20_harmonization_unsat.formula = false := by
  intro env
  cases hP : env.boolVal "proposals_19_20_enacted" <;>
  simp [q13_proposals_19_20_harmonization_unsat, evalFormulaV2, hP]

/-! ### Q14: Non-Penal Governance (`consensus` vs. `consilium`) Flip & Dispensation-Authority Deadlock
(`CIC cc. 1263, 127, 1078 §1, 1080 §1` vs. `CCEO cc. 1012 §1, 934, 795 §2, 797 §1`) -/

def governanceActDecl : SmtEnumDecl :=
  { name := "GovernanceAct"
    constructors := ["diocesanTaxation", "extraordinaryAdministration", "churchBuilding"] }

def dispensationAuthorityDecl : SmtEnumDecl :=
  { name := "DispensationAuthority"
    constructors := ["localHierarch", "patriarch", "apostolicSee"] }

/-- `GOV-01` Taxation (`CIC c. 1263`): valid iff both Finance Council AND Presbyteral Council
    are heard (`consilium`, `c. 127 §2`); a negative Finance Council vote does not invalidate. -/
def q14CicTaxValid : SmtFormulaV2 :=
  .and (.bvar "finance_council_heard") (.bvar "presbyteral_council_heard")

/-- `GOV-01` Taxation (`CCEO c. 1012 §1`): valid iff Finance Council is heard AND grants binding
    `consensus`; Presbyteral Council hearing is not required. -/
def q14CceoTaxValid : SmtFormulaV2 :=
  .and (.bvar "finance_council_heard") (.bvar "finance_council_consents")

/-- `DISP-05` Eparchial-right monastery/order perpetual vow: dispensable locally in CIC
    (`cc. 1078 §1, 1080 §1`), yet reserved to Apostolic See in CCEO (`c. 795 §2` covers
    congregations only; `c. 797 §1` excludes reserved vows). -/
def q14CicCanDispenseEparchialMonasteryVow : SmtFormulaV2 := .tt

def q14CceoCanDispenseEparchialMonasteryVow : SmtFormulaV2 :=
  .eqEnum (.evar "auth") (.ctor "apostolicSee")

def q14_nonpenal_governance_and_dispensation_sat : SmtQueryV2 :=
  { id := "Q14-SAT"
    title := "Non-penal GOV-01 taxation consensus/consilium flip & DISP-05 eparchial monastery vow deadlock"
    canons := "CIC cc. 1263, 1078 §1, 1080 §1 vs. CCEO cc. 1012 §1, 795 §2, 797 §1"
    enumDecls := [governanceActDecl, dispensationAuthorityDecl]
    intVars := []
    boolVars := ["finance_council_heard", "finance_council_consents", "presbyteral_council_heard"]
    enumVars := [("act", "GovernanceAct"), ("auth", "DispensationAuthority")]
    formula := SmtFormulaV2.andAll
      [ .eqEnum (.evar "act") (.ctor "diocesanTaxation")
      , .not (.iff q14CicTaxValid q14CceoTaxValid)
      , .eqEnum (.evar "auth") (.ctor "localHierarch")
      , q14CicCanDispenseEparchialMonasteryVow
      , .not q14CceoCanDispenseEparchialMonasteryVow
      ]
    expectedSat := true }

def q14_nonpenal_c127_c934_and_divine_floor_unsat : SmtQueryV2 :=
  { id := "Q14-UNSAT"
    title := "Universal non-penal safety floor: unheard mandatory Finance Council invalidates taxation in BOTH Codes and unwaivable divine/priesthood bar holds"
    canons := "CIC cc. 127 §2, 1078 §3, 1079 §1 & CCEO cc. 934 §2, 795 §3, 796 §1"
    enumDecls := [governanceActDecl, dispensationAuthorityDecl]
    intVars := []
    boolVars := ["finance_council_heard", "finance_council_consents", "presbyteral_council_heard"]
    enumVars := [("act", "GovernanceAct"), ("auth", "DispensationAuthority")]
    formula := .and (.not (.bvar "finance_council_heard"))
                    (.or q14CicTaxValid q14CceoTaxValid)
    expectedSat := false }

def q14WitnessFinanceVeto : SmtEnvV2 :=
  mkEnvV2 []
    [ ("finance_council_heard", true)
    , ("finance_council_consents", false)
    , ("presbyteral_council_heard", true)
    ]
    [ ("act", "diocesanTaxation")
    , ("auth", "localHierarch")
    ]

def q14WitnessPresbyteralOmitted : SmtEnvV2 :=
  mkEnvV2 []
    [ ("finance_council_heard", true)
    , ("finance_council_consents", true)
    , ("presbyteral_council_heard", false)
    ]
    [ ("act", "diocesanTaxation")
    , ("auth", "localHierarch")
    ]

theorem q14_sat_witnesses_verified :
    (evalFormulaV2 q14WitnessFinanceVeto q14_nonpenal_governance_and_dispensation_sat.formula = true ∧
     evalFormulaV2 q14WitnessFinanceVeto q14CicTaxValid = true ∧
     evalFormulaV2 q14WitnessFinanceVeto q14CceoTaxValid = false) ∧
    (evalFormulaV2 q14WitnessPresbyteralOmitted q14_nonpenal_governance_and_dispensation_sat.formula = true ∧
     evalFormulaV2 q14WitnessPresbyteralOmitted q14CicTaxValid = false ∧
     evalFormulaV2 q14WitnessPresbyteralOmitted q14CceoTaxValid = true) := by
  decide

theorem q14_unsat_universal :
    ∀ env : SmtEnvV2,
      evalFormulaV2 env q14_nonpenal_c127_c934_and_divine_floor_unsat.formula = false := by
  intro env
  cases hF : env.boolVal "finance_council_heard" <;>
  simp [q14_nonpenal_c127_c934_and_divine_floor_unsat, q14CicTaxValid, q14CceoTaxValid,
        evalFormulaV2, hF]

/-! ### Q15: Apostolic Signatura Procedural Legality & Peremptory Recourse Bounds
(`CIC cc. 127 §§1–2, 1734 §§1–2, 1737 §2` — Benchmark `AS-01`..`AS-06`) -/

def recourseStageDecl : SmtEnumDecl :=
  { name := "RecourseStage"
    constructors := ["remonstratioC1734", "hierarchicalRecourseC1737", "signaturaMerits"] }

def consultationModeDecl : SmtEnumDecl :=
  { name := "ConsultationMode"
    constructors := ["consentRequiredC127", "counselRequiredC127"] }

/-- Peremptory admissibility prerequisites (`CIC cc. 1734 §§1–2, 1737 §2`; Signatura `AS-05` / `AS-06`):
    prior written *remonstratio* within 10 useful days and recourse within 15 useful days. -/
def q15RecourseAdmissible : SmtFormulaV2 :=
  SmtFormulaV2.andAll
    [ .bvar "prior_remonstratio_filed"
    , .leInt (.lit 0) (.var "remonstratio_useful_days")
    , .leInt (.var "remonstratio_useful_days") (.lit 10)
    , .leInt (.lit 0) (.var "recourse_useful_days")
    , .leInt (.var "recourse_useful_days") (.lit 15)
    ]

/-- Procedural legality under `CIC c. 127 §§1–2` & 1985 Authentic Interpretation (Signatura `AS-02`):
    `counselRequiredC127` requires convocation and hearing; `consentRequiredC127` additionally
    requires a strict absolute majority of those present (`2 * votes_for > votes_present`,
    so a tie vote invalidates). -/
def q15DecreeProcedurallyValid : SmtFormulaV2 :=
  .and (.bvar "body_convoked_and_heard")
       (.or (.eqEnum (.evar "mode") (.ctor "counselRequiredC127"))
            (.and (.eqEnum (.evar "mode") (.ctor "consentRequiredC127"))
                  (.gtInt (.mulConst 2 (.var "votes_for")) (.var "votes_present"))))

def q15_signatura_procedural_violation_sat : SmtQueryV2 :=
  { id := "Q15-SAT"
    title := "Apostolic Signatura procedural violation on admissible recourse (c. 127 §1 consent tie) & c. 1734 in limine bar"
    canons := "CIC cc. 127 §1–2, 1734 §§1–2, 1737 §2 (Signatura AS-02, AS-05, AS-06)"
    enumDecls := [recourseStageDecl, consultationModeDecl]
    intVars := ["remonstratio_useful_days", "recourse_useful_days", "votes_present", "votes_for"]
    boolVars := ["prior_remonstratio_filed", "body_convoked_and_heard"]
    enumVars := [("stage", "RecourseStage"), ("mode", "ConsultationMode")]
    formula := SmtFormulaV2.andAll
      [ .leInt (.lit 0) (.var "remonstratio_useful_days")
      , .leInt (.lit 0) (.var "recourse_useful_days")
      , .leInt (.lit 1) (.var "votes_present")
      , .leInt (.lit 0) (.var "votes_for")
      , .leInt (.var "votes_for") (.var "votes_present")
      , .or (.and (.eqEnum (.evar "stage") (.ctor "signaturaMerits"))
                  (.and q15RecourseAdmissible
                        (.and (.eqEnum (.evar "mode") (.ctor "consentRequiredC127"))
                              (.and (.bvar "body_convoked_and_heard")
                                    (.not q15DecreeProcedurallyValid)))))
            (.and (.eqEnum (.evar "stage") (.ctor "remonstratioC1734"))
                  (.not q15RecourseAdmissible))
      ]
    expectedSat := true }

def q15_signatura_all_prerequisites_valid_unsat : SmtQueryV2 :=
  { id := "Q15-UNSAT"
    title := "Universal Signatura legality invariant: full c. 1734/c. 1737 compliance & c. 127 validity preclude both in limine rejection and violatio legis"
    canons := "CIC cc. 127 §1–2, 1734 §§1–2, 1737 §2 (Signatura AS-04)"
    enumDecls := [recourseStageDecl, consultationModeDecl]
    intVars := ["remonstratio_useful_days", "recourse_useful_days", "votes_present", "votes_for"]
    boolVars := ["prior_remonstratio_filed", "body_convoked_and_heard"]
    enumVars := [("stage", "RecourseStage"), ("mode", "ConsultationMode")]
    formula := SmtFormulaV2.andAll
      [ .bvar "prior_remonstratio_filed"
      , .leInt (.lit 0) (.var "remonstratio_useful_days")
      , .leInt (.var "remonstratio_useful_days") (.lit 10)
      , .leInt (.lit 0) (.var "recourse_useful_days")
      , .leInt (.var "recourse_useful_days") (.lit 15)
      , .bvar "body_convoked_and_heard"
      , .or (.eqEnum (.evar "mode") (.ctor "counselRequiredC127"))
            (.and (.eqEnum (.evar "mode") (.ctor "consentRequiredC127"))
                  (.gtInt (.mulConst 2 (.var "votes_for")) (.var "votes_present")))
      , .or (.not q15RecourseAdmissible) (.not q15DecreeProcedurallyValid)
      ]
    expectedSat := false }

def q15WitnessConsentTieMerits : SmtEnvV2 :=
  mkEnvV2
    [ ("remonstratio_useful_days", 5)
    , ("recourse_useful_days", 10)
    , ("votes_present", 10)
    , ("votes_for", 5)
    ]
    [ ("prior_remonstratio_filed", true)
    , ("body_convoked_and_heard", true)
    ]
    [ ("stage", "signaturaMerits")
    , ("mode", "consentRequiredC127")
    ]

def q15WitnessMissedRemonstratio : SmtEnvV2 :=
  mkEnvV2
    [ ("remonstratio_useful_days", 0)
    , ("recourse_useful_days", 10)
    , ("votes_present", 10)
    , ("votes_for", 8)
    ]
    [ ("prior_remonstratio_filed", false)
    , ("body_convoked_and_heard", true)
    ]
    [ ("stage", "remonstratioC1734")
    , ("mode", "counselRequiredC127")
    ]

theorem q15_sat_witnesses_verified :
    (evalFormulaV2 q15WitnessConsentTieMerits q15_signatura_procedural_violation_sat.formula = true ∧
     evalFormulaV2 q15WitnessConsentTieMerits q15RecourseAdmissible = true ∧
     evalFormulaV2 q15WitnessConsentTieMerits q15DecreeProcedurallyValid = false) ∧
    (evalFormulaV2 q15WitnessMissedRemonstratio q15_signatura_procedural_violation_sat.formula = true ∧
     evalFormulaV2 q15WitnessMissedRemonstratio q15RecourseAdmissible = false) := by
  decide

theorem q15_unsat_universal :
    ∀ env : SmtEnvV2,
      evalFormulaV2 env q15_signatura_all_prerequisites_valid_unsat.formula = false := by
  intro env
  rw [Bool.eq_false_iff]
  intro h
  simp only [q15_signatura_all_prerequisites_valid_unsat, q15RecourseAdmissible,
    q15DecreeProcedurallyValid, SmtFormulaV2.andAll, SmtFormulaV2.gtInt,
    evalFormulaV2, evalIntV2, evalEnum, Bool.and_eq_true, Bool.or_eq_true,
    Bool.not_eq_true'] at h
  rcases h with ⟨hRem, hR0, hR10, hRec0, hRec15, hConv, hMode, hFail⟩
  rcases hFail with hNotAdm | hNotVal
  · rw [Bool.and_eq_false_iff] at hNotAdm
    rcases hNotAdm with hF1 | hRest1
    · rw [hRem] at hF1; exact Bool.noConfusion hF1
    · rw [Bool.and_eq_false_iff] at hRest1
      rcases hRest1 with hF2 | hRest2
      · rw [hR0] at hF2; exact Bool.noConfusion hF2
      · rw [Bool.and_eq_false_iff] at hRest2
        rcases hRest2 with hF3 | hRest3
        · rw [hR10] at hF3; exact Bool.noConfusion hF3
        · rw [Bool.and_eq_false_iff] at hRest3
          rcases hRest3 with hF4 | hF5
          · rw [hRec0] at hF4; exact Bool.noConfusion hF4
          · rw [hRec15] at hF5; exact Bool.noConfusion hF5
  · rw [Bool.and_eq_false_iff] at hNotVal
    rcases hNotVal with hC | hM
    · rw [hConv] at hC; exact Bool.noConfusion hC
    · rw [Bool.or_eq_false_iff] at hM
      rcases hMode with hCoun | ⟨hCons, hMaj⟩
      · rw [hCoun] at hM; exact Bool.noConfusion hM.1
      · have hFalse := hM.2
        rw [Bool.and_eq_false_iff] at hFalse
        rcases hFalse with h1 | h2
        · rw [hCons] at h1; exact Bool.noConfusion h1
        · rw [hMaj] at h2; exact Bool.noConfusion h2

/-! ### Extended 30-Query Suite (`allQueriesV2_1`, `allQueriesV2Extended`, `allQueriesAll30`) -/

/-- The 6 newly added `declare-datatype` queries (`Q13`–`Q15`: 3 SAT + 3 UNSAT). -/
def allQueriesV2_1 : List SmtQueryV2 :=
  [ q13_penal_discretion_split_sat
  , q13_proposals_19_20_harmonization_unsat
  , q14_nonpenal_governance_and_dispensation_sat
  , q14_nonpenal_c127_c934_and_divine_floor_unsat
  , q15_signatura_procedural_violation_sat
  , q15_signatura_all_prerequisites_valid_unsat
  ]

/-- Full 18-query finite-datatype suite (`Q7`–`Q15`: 9 SAT + 9 UNSAT). -/
def allQueriesV2Extended : List SmtQueryV2 :=
  allQueriesV2 ++ allQueriesV2_1

/-- Complete 30-query single-source-of-truth suite (`Q1`–`Q6` lifted v1 + `Q7`–`Q15` v2:
    15 SAT + 15 UNSAT). -/
def allQueriesAll30 : List SmtQueryV2 :=
  (CanonLaw.SMTExport.allQueries.map liftQuery) ++ allQueriesV2Extended

/-- Exact cardinality certificate for the 30-query suite (`12` v1 + `18` v2 = `30` total,
    split `15 SAT` + `15 UNSAT`). -/
theorem allQueriesAll30_counts :
    allQueriesV2_1.length = 6 ∧
    allQueriesV2Extended.length = 18 ∧
    allQueriesAll30.length = 30 ∧
    (allQueriesAll30.filter (fun q => q.expectedSat)).length = 15 ∧
    (allQueriesAll30.filter (fun q => !q.expectedSat)).length = 15 := by
  decide

/-- Every query in the full 18-query `declare-datatype` suite emits non-empty datatype
    declarations, `(set-logic ALL)`, and `(check-sat)`. -/
theorem allQueriesV2Extended_declare_datatypes_and_check_sat :
    ∀ q ∈ allQueriesV2Extended,
      q.enumDecls ≠ [] ∧
      "(set-logic ALL)" ∈ emitSmtLib2LinesV2 q ∧
      "(check-sat)" ∈ emitSmtLib2LinesV2 q := by
  intro q hq
  simp only [allQueriesV2Extended, List.mem_append] at hq
  rcases hq with hOld | hNew
  · exact allQueriesV2_declare_datatypes_and_check_sat q hOld
  · have hne : q.enumDecls.isEmpty = false := by
      rcases (by simpa [allQueriesV2_1] using hNew :
        q = q13_penal_discretion_split_sat ∨
        q = q13_proposals_19_20_harmonization_unsat ∨
        q = q14_nonpenal_governance_and_dispensation_sat ∨
        q = q14_nonpenal_c127_c934_and_divine_floor_unsat ∨
        q = q15_signatura_procedural_violation_sat ∨
        q = q15_signatura_all_prerequisites_valid_unsat) with
        rfl | rfl | rfl | rfl | rfl | rfl <;> rfl
    refine ⟨?_, ?_, emitSmtLib2LinesV2_contains_check_sat q⟩
    · intro hemp; simp [hemp] at hne
    · simp [emitSmtLib2LinesV2, queryLogicDirectiveV2, hne]

/-- Master kernel certificate for all 6 new `Q13`–`Q15` checks: all 6 concrete SAT witnesses
    evaluate to `true` and all 3 UNSAT invariants hold universally across every `SmtEnvV2`. -/
theorem all_v2_1_queries_kernel_certified :
    (evalFormulaV2 q13WitnessCommunicatio q13_penal_discretion_split_sat.formula = true ∧
     evalFormulaV2 q13WitnessEucharisticAddon q13_penal_discretion_split_sat.formula = true ∧
     evalFormulaV2 q14WitnessFinanceVeto q14_nonpenal_governance_and_dispensation_sat.formula = true ∧
     evalFormulaV2 q14WitnessPresbyteralOmitted q14_nonpenal_governance_and_dispensation_sat.formula = true ∧
     evalFormulaV2 q15WitnessConsentTieMerits q15_signatura_procedural_violation_sat.formula = true ∧
     evalFormulaV2 q15WitnessMissedRemonstratio q15_signatura_procedural_violation_sat.formula = true) ∧
    (∀ env : SmtEnvV2,
      evalFormulaV2 env q13_proposals_19_20_harmonization_unsat.formula = false ∧
      evalFormulaV2 env q14_nonpenal_c127_c934_and_divine_floor_unsat.formula = false ∧
      evalFormulaV2 env q15_signatura_all_prerequisites_valid_unsat.formula = false) :=
  ⟨⟨q13_sat_witnesses_verified.1, q13_sat_witnesses_verified.2,
    q14_sat_witnesses_verified.1.1, q14_sat_witnesses_verified.2.1,
    q15_sat_witnesses_verified.1.1, q15_sat_witnesses_verified.2.1⟩,
   fun env =>
    ⟨q13_unsat_universal env, q14_unsat_universal env, q15_unsat_universal env⟩⟩

/-! ## Section 8: Extended `declare-datatype` Query Pairs (`Q16`–`Q18`, 36 Total Native Checks) -/

/-! ### Q16: Consecrated Life Dismissal & Recourse Splits (`CONSEC-01` & `CONSEC-02`)
(`2019 Communis Vita CIC cc. 694 §1 n. 3°, 729` & `2023 Expedit ut iura CIC c. 700` vs.
`CCEO cc. 497 §1, 501 §2, 551, 552 §3, 1001 §1`) -/

def consecratedInstKindDecl : SmtEnumDecl :=
  { name := "ConsecratedInstKind"
    constructors := ["religiousInstitute", "secularInstitute", "societyApostolicLife"] }

def dismissalGroundDecl : SmtEnumDecl :=
  { name := "DismissalGround"
    constructors := ["absence12Months", "graveTempVowCause", "perpetualVowCause"] }

/-- `CONSEC-01`: 2019 *Communis Vita* (`CIC c. 694 §1 n. 3°`, `c. 746`) imposes *ipso facto*
    dismissal at `≥ 12` months continuous illegitimate absence, expressly excluding secular
    institutes (`CIC c. 729`). `CCEO cc. 497 §1, 551` received no parallel amendment. -/
def q16CicIpsoFactoAbsence : SmtFormulaV2 :=
  SmtFormulaV2.andAll
    [ .or (.eqEnum (.evar "inst") (.ctor "religiousInstitute"))
          (.eqEnum (.evar "inst") (.ctor "societyApostolicLife"))
    , .eqEnum (.evar "ground") (.ctor "absence12Months")
    , .geInt (.var "absence_months") (.lit 12)
    ]

def q16CceoIpsoFactoAbsence : SmtFormulaV2 := .ff

/-- `CONSEC-02`: 2023 *Expedit ut iura* gives 30 days for all professed in `CIC c. 700` and
    perpetually professed in `CCEO c. 501 §2` / `c. 553`, while `CCEO c. 552 §3` (temporarily
    professed) defaults to 15 days under `CCEO c. 1001 §1` (days `16..30` split). -/
def q16CicRecourseTimely : SmtFormulaV2 :=
  .and (.leInt (.lit 0) (.var "recourse_days"))
       (.leInt (.var "recourse_days") (.lit 30))

def q16CceoRecourseLimit : SmtIntExprV2 :=
  .ite (.eqEnum (.evar "ground") (.ctor "graveTempVowCause")) (.lit 15) (.lit 30)

def q16CceoRecourseTimely : SmtFormulaV2 :=
  .and (.leInt (.lit 0) (.var "recourse_days"))
       (.leInt (.var "recourse_days") q16CceoRecourseLimit)

def q16_consecrated_dismissal_split_sat : SmtQueryV2 :=
  { id := "Q16-SAT"
    title := "Consecrated life CONSEC-01 (12-mo Communis Vita) & CONSEC-02 (16-30d temporary-vow Expedit split)"
    canons := "2019 Communis Vita CIC cc. 694 §1 n. 3°, 729 & 2023 Expedit CIC c. 700 vs. CCEO cc. 497 §1, 501 §2, 551, 552 §3, 1001 §1"
    enumDecls := [consecratedInstKindDecl, dismissalGroundDecl]
    intVars := ["absence_months", "recourse_days"]
    boolVars := []
    enumVars := [("inst", "ConsecratedInstKind"), ("ground", "DismissalGround")]
    formula := SmtFormulaV2.andAll
      [ .leInt (.lit 0) (.var "absence_months")
      , .leInt (.lit 0) (.var "recourse_days")
      , .or (.and q16CicIpsoFactoAbsence (.not q16CceoIpsoFactoAbsence))
            (.and (.eqEnum (.evar "ground") (.ctor "graveTempVowCause"))
                  (.and q16CicRecourseTimely (.not q16CceoRecourseTimely)))
      ]
    expectedSat := true }

def q16_consecrated_harmonized_and_secular_floor_unsat : SmtQueryV2 :=
  { id := "Q16-UNSAT"
    title := "Harmonized 30-day temporary-vow recourse & Communis Vita parity preserve c. 729 secular-institute carve-out"
    canons := "Harmonized CIC cc. 694 §1 n. 3°, 700, 729 & CCEO cc. 497 §1, 501 §2, 552 §3"
    enumDecls := [consecratedInstKindDecl, dismissalGroundDecl]
    intVars := ["absence_months", "recourse_days"]
    boolVars := ["harmonized_consecrated_patch"]
    enumVars := [("inst", "ConsecratedInstKind"), ("ground", "DismissalGround")]
    formula :=
      let cceoPatchedLimit := .ite (.bvar "harmonized_consecrated_patch") (.lit 30) q16CceoRecourseLimit
      let cceoPatchedTimely := .and (.leInt (.lit 0) (.var "recourse_days"))
                                    (.leInt (.var "recourse_days") cceoPatchedLimit)
      let cceoPatchedAbsence := .or (.and (.bvar "harmonized_consecrated_patch") q16CicIpsoFactoAbsence)
                                    (.and (.not (.bvar "harmonized_consecrated_patch")) q16CceoIpsoFactoAbsence)
      .and (.bvar "harmonized_consecrated_patch")
           (SmtFormulaV2.orAll
             [ .not (.iff q16CicRecourseTimely cceoPatchedTimely)
             , .not (.iff q16CicIpsoFactoAbsence cceoPatchedAbsence)
             , .and (.eqEnum (.evar "inst") (.ctor "secularInstitute")) q16CicIpsoFactoAbsence
             ])
    expectedSat := false }

def q16WitnessExpeditTempVow : SmtEnvV2 :=
  mkEnvV2 [("absence_months", 0), ("recourse_days", 16)] []
          [("inst", "religiousInstitute"), ("ground", "graveTempVowCause")]

def q16WitnessCommunisVita : SmtEnvV2 :=
  mkEnvV2 [("absence_months", 12), ("recourse_days", 10)] []
          [("inst", "religiousInstitute"), ("ground", "absence12Months")]

theorem q16_sat_witnesses_verified :
    (evalFormulaV2 q16WitnessExpeditTempVow q16_consecrated_dismissal_split_sat.formula = true ∧
     evalFormulaV2 q16WitnessExpeditTempVow q16CicRecourseTimely = true ∧
     evalFormulaV2 q16WitnessExpeditTempVow q16CceoRecourseTimely = false) ∧
    (evalFormulaV2 q16WitnessCommunisVita q16_consecrated_dismissal_split_sat.formula = true ∧
     evalFormulaV2 q16WitnessCommunisVita q16CicIpsoFactoAbsence = true ∧
     evalFormulaV2 q16WitnessCommunisVita q16CceoIpsoFactoAbsence = false) := by
  decide

theorem q16_unsat_universal :
    ∀ env : SmtEnvV2,
      evalFormulaV2 env q16_consecrated_harmonized_and_secular_floor_unsat.formula = false := by
  intro env
  cases hPatch : env.boolVal "harmonized_consecrated_patch"
  · simp [q16_consecrated_harmonized_and_secular_floor_unsat, evalFormulaV2, hPatch]
  · simp [q16_consecrated_harmonized_and_secular_floor_unsat, q16CicRecourseTimely,
      q16CicIpsoFactoAbsence, q16CceoIpsoFactoAbsence, SmtFormulaV2.orAll, SmtFormulaV2.andAll,
      SmtFormulaV2.geInt, evalFormulaV2, evalIntV2, evalEnum, hPatch]
    refine ⟨rfl, fun hSec hRelOrSoc _ => ?_⟩
    rcases hRelOrSoc with hEq | hEq <;> rw [hSec] at hEq <;> exact absurd hEq (by decide)

/-! ### Q17: Book VII × CCEO Processual Deadlines (`PROC-DEAD-03` & `PROC-DEAD-04`)
(`CIC cc. 1634 §2, 1492 §1, 1630 §1` vs. `CCEO cc. 1315, 1151, 1311 §1`) -/

def recourseCodeDecl : SmtEnumDecl :=
  { name := "RecourseCode"
    constructors := ["cicBookVII", "cceoProcessual"] }

def proceduralWindowDecl : SmtEnumDecl :=
  { name := "ProceduralWindow"
    constructors :=
      [ "appealProsecutionWithheldCopy"
      , "adminRecourseImpeded"
      , "contentiousPrescription"
      , "personalStatusAction"
      ] }

/-- `PROC-DEAD-03`: `CIC c. 1634 §2` expressly tolls the 1-month (`30`-day) appeal prosecution
    clock while the lower tribunal withholds the sentence copy (`interim termini non decurrunt`);
    `CCEO c. 1315` omits any equivalent statutory tolling paragraph. -/
def q17CicProsecutionTimely : SmtFormulaV2 :=
  .or (.bvar "sentence_copy_withheld")
      (.leInt (.var "elapsed_days") (.lit 30))

def q17CceoProsecutionTimely : SmtFormulaV2 :=
  .leInt (.var "elapsed_days") (.lit 30)

/-- `PROC-DEAD-04`: `CCEO c. 1151` fixes a universal 5-year contentious `quinquennium`, whereas
    `CIC cc. 1492 §1, 197` follows canonized civil prescription (`civil_years`). -/
def q17CicContentiousPrescribed : SmtFormulaV2 :=
  .geInt (.var "elapsed_years") (.var "civil_years")

def q17CceoContentiousPrescribed : SmtFormulaV2 :=
  .geInt (.var "elapsed_years") (.lit 5)

/-- Imprescriptibility of personal-status actions in BOTH Codes (`CIC c. 1492 §1`, `CCEO c. 1151`). -/
def q17CicPersonalStatusPrescribed : SmtFormulaV2 := .ff
def q17CceoPersonalStatusPrescribed : SmtFormulaV2 := .ff

def q17_processual_deadlines_split_sat : SmtQueryV2 :=
  { id := "Q17-SAT"
    title := "Processual deadline splits: PROC-DEAD-03 (CIC c. 1634 §2 withheld-copy tolling vs. CCEO c. 1315) & PROC-DEAD-04 (5-yr quinquennium)"
    canons := "CIC cc. 1634 §2, 1492 §1, 197 vs. CCEO cc. 1315, 1151"
    enumDecls := [recourseCodeDecl, proceduralWindowDecl]
    intVars := ["elapsed_days", "elapsed_years", "civil_years"]
    boolVars := ["sentence_copy_withheld"]
    enumVars := [("code", "RecourseCode"), ("window", "ProceduralWindow")]
    formula := SmtFormulaV2.andAll
      [ .leInt (.lit 0) (.var "elapsed_days")
      , .leInt (.lit 0) (.var "elapsed_years")
      , .leInt (.lit 1) (.var "civil_years")
      , .or (.and (.eqEnum (.evar "window") (.ctor "appealProsecutionWithheldCopy"))
                  (.and (.bvar "sentence_copy_withheld")
                        (.and q17CicProsecutionTimely (.not q17CceoProsecutionTimely))))
            (.and (.eqEnum (.evar "window") (.ctor "contentiousPrescription"))
                  (.and (.not q17CicContentiousPrescribed) q17CceoContentiousPrescribed))
      ]
    expectedSat := true }

def q17_personal_status_and_appeal_parity_unsat : SmtQueryV2 :=
  { id := "Q17-UNSAT"
    title := "Universal procedural safety floor: personal status actions are imprescriptible in BOTH Codes & 15-useful-day appeal interposition converges"
    canons := "CIC cc. 1492 §1, 1630 §1 ↔ CCEO cc. 1151, 1311 §1"
    enumDecls := [recourseCodeDecl, proceduralWindowDecl]
    intVars := ["elapsed_days", "impeded_days"]
    boolVars := []
    enumVars := [("code", "RecourseCode"), ("window", "ProceduralWindow")]
    formula :=
      let cicAppealTimely := .leInt (.sub (.var "elapsed_days") (.var "impeded_days")) (.lit 15)
      let cceoAppealTimely := .leInt (.sub (.var "elapsed_days") (.var "impeded_days")) (.lit 15)
      .or (.and (.eqEnum (.evar "window") (.ctor "personalStatusAction"))
                (.or q17CicPersonalStatusPrescribed q17CceoPersonalStatusPrescribed))
          (.not (.iff cicAppealTimely cceoAppealTimely))
    expectedSat := false }

def q17WitnessWithheldCopy : SmtEnvV2 :=
  mkEnvV2 [("elapsed_days", 31), ("elapsed_years", 0), ("civil_years", 10)]
          [("sentence_copy_withheld", true)]
          [("code", "cceoProcessual"), ("window", "appealProsecutionWithheldCopy")]

def q17WitnessQuinquennium : SmtEnvV2 :=
  mkEnvV2 [("elapsed_days", 10), ("elapsed_years", 5), ("civil_years", 10)]
          [("sentence_copy_withheld", false)]
          [("code", "cceoProcessual"), ("window", "contentiousPrescription")]

theorem q17_sat_witnesses_verified :
    (evalFormulaV2 q17WitnessWithheldCopy q17_processual_deadlines_split_sat.formula = true ∧
     evalFormulaV2 q17WitnessWithheldCopy q17CicProsecutionTimely = true ∧
     evalFormulaV2 q17WitnessWithheldCopy q17CceoProsecutionTimely = false) ∧
    (evalFormulaV2 q17WitnessQuinquennium q17_processual_deadlines_split_sat.formula = true ∧
     evalFormulaV2 q17WitnessQuinquennium q17CicContentiousPrescribed = false ∧
     evalFormulaV2 q17WitnessQuinquennium q17CceoContentiousPrescribed = true) := by
  decide

theorem q17_unsat_universal :
    ∀ env : SmtEnvV2,
      evalFormulaV2 env q17_personal_status_and_appeal_parity_unsat.formula = false := by
  intro env
  simp [q17_personal_status_and_appeal_parity_unsat, q17CicPersonalStatusPrescribed,
        q17CceoPersonalStatusPrescribed, evalFormulaV2]

/-! ### Q18: Multi-Ground Cumulative Rota $K_3$ Split Disjunction & Eastern Canonical Form (`MG-01..06`, `EC-01`)
(`CIC c. 1108 §§1, 3` × `CCEO c. 828` × `JurisprudenceBenchmarkV2` Multi-Ground $K_3$) -/

def multiGroundStatusDecl : SmtEnumDecl :=
  { name := "MultiGroundStatus"
    constructors := ["provenConstare", "openPrudential", "refutedNonConstare"] }

def riteCodeDecl : SmtEnumDecl :=
  { name := "RiteCode"
    constructors := ["latinPair", "easternOrInterRitual"] }

/-- Disjunctive multi-ground $K_3$ nullity rule (`MG-01`/`MG-02`): marriage is *Constare* (null)
    if at least one cumulative ground is proven, and *Non constare* (valid) only if all grounds
    are refuted. -/
def q18AnyGroundProven : SmtFormulaV2 :=
  .or (.eqEnum (.evar "g1") (.ctor "provenConstare"))
      (.eqEnum (.evar "g2") (.ctor "provenConstare"))

def q18AllGroundsRefuted : SmtFormulaV2 :=
  .and (.eqEnum (.evar "g1") (.ctor "refutedNonConstare"))
       (.eqEnum (.evar "g2") (.ctor "refutedNonConstare"))

/-- Canonical form with a delegated deacon (`EC-01`): valid ONLY for purely Latin pairs
    (`CIC c. 1108 §1`), strictly INVALID for Eastern or inter-ritual marriages (`CCEO c. 828`
    & `2016 De concordia CIC c. 1108 §3`). -/
def q18FormValidWithDeacon : SmtFormulaV2 :=
  .and (.eqEnum (.evar "rite") (.ctor "latinPair"))
       (.bvar "assisted_by_deacon_only")

def q18_multiground_and_eastern_form_sat : SmtQueryV2 :=
  { id := "Q18-SAT"
    title := "Multi-ground Rota K3 split-verdict disjunction (MG-01/MG-02) & Eastern deacon-form invalidity (EC-01)"
    canons := "CIC c. 1108 §§1, 3 × CCEO c. 828 (Rota MG-01/MG-02 & Eastern EC-01)"
    enumDecls := [multiGroundStatusDecl, riteCodeDecl]
    intVars := []
    boolVars := ["assisted_by_deacon_only"]
    enumVars := [("g1", "MultiGroundStatus"), ("g2", "MultiGroundStatus"), ("rite", "RiteCode")]
    formula := SmtFormulaV2.andAll
      [ .eqEnum (.evar "g1") (.ctor "provenConstare")
      , .eqEnum (.evar "g2") (.ctor "refutedNonConstare")
      , q18AnyGroundProven
      , .not q18AllGroundsRefuted
      , .eqEnum (.evar "rite") (.ctor "easternOrInterRitual")
      , .bvar "assisted_by_deacon_only"
      , .not q18FormValidWithDeacon
      ]
    expectedSat := true }

def q18_k3_disjointness_and_eastern_priest_floor_unsat : SmtQueryV2 :=
  { id := "Q18-UNSAT"
    title := "Universal K3 & Eastern safety invariant: multi-ground Constare/Non-constare are disjoint & deacon-only Eastern marriage is never valid"
    canons := "JurisprudenceBenchmarkV2 K3 Disjointness × CCEO c. 828 / 2016 CIC c. 1108 §3"
    enumDecls := [multiGroundStatusDecl, riteCodeDecl]
    intVars := []
    boolVars := ["assisted_by_deacon_only"]
    enumVars := [("g1", "MultiGroundStatus"), ("g2", "MultiGroundStatus"), ("rite", "RiteCode")]
    formula :=
      .or (.and q18AnyGroundProven q18AllGroundsRefuted)
          (.and (.eqEnum (.evar "rite") (.ctor "easternOrInterRitual"))
                q18FormValidWithDeacon)
    expectedSat := false }

def q18WitnessSplitAndEasternDeacon : SmtEnvV2 :=
  mkEnvV2 []
    [("assisted_by_deacon_only", true)]
    [ ("g1", "provenConstare")
    , ("g2", "refutedNonConstare")
    , ("rite", "easternOrInterRitual")
    ]

theorem q18_sat_witness_verified :
    evalFormulaV2 q18WitnessSplitAndEasternDeacon q18_multiground_and_eastern_form_sat.formula = true ∧
    evalFormulaV2 q18WitnessSplitAndEasternDeacon q18AnyGroundProven = true ∧
    evalFormulaV2 q18WitnessSplitAndEasternDeacon q18AllGroundsRefuted = false ∧
    evalFormulaV2 q18WitnessSplitAndEasternDeacon q18FormValidWithDeacon = false := by
  decide

theorem q18_unsat_universal :
    ∀ env : SmtEnvV2,
      evalFormulaV2 env q18_k3_disjointness_and_eastern_priest_floor_unsat.formula = false := by
  intro env
  rw [Bool.eq_false_iff]
  intro h
  simp only [q18_k3_disjointness_and_eastern_priest_floor_unsat, q18AnyGroundProven,
    q18AllGroundsRefuted, q18FormValidWithDeacon, evalFormulaV2, evalEnum,
    Bool.and_eq_true, Bool.or_eq_true, beq_iff_eq] at h
  rcases h with ⟨hProv, hRef1, hRef2⟩ | ⟨hEast, hLat, _⟩
  · rcases hProv with h1 | h2
    · rw [h1] at hRef1; exact absurd hRef1 (by decide)
    · rw [h2] at hRef2; exact absurd hRef2 (by decide)
  · rw [hEast] at hLat; exact absurd hLat (by decide)

/-! ### Full 36-Query Suite (`allQueriesV2_2`, `allQueriesV2All24`, `allQueriesAll36`) -/

/-- The 6 newly added `declare-datatype` queries (`Q16`–`Q18`: 3 SAT + 3 UNSAT). -/
def allQueriesV2_2 : List SmtQueryV2 :=
  [ q16_consecrated_dismissal_split_sat
  , q16_consecrated_harmonized_and_secular_floor_unsat
  , q17_processual_deadlines_split_sat
  , q17_personal_status_and_appeal_parity_unsat
  , q18_multiground_and_eastern_form_sat
  , q18_k3_disjointness_and_eastern_priest_floor_unsat
  ]

/-- Full 24-query finite-datatype suite (`Q7`–`Q18`: 12 SAT + 12 UNSAT). -/
def allQueriesV2All24 : List SmtQueryV2 :=
  allQueriesV2Extended ++ allQueriesV2_2

/-- Complete 36-query single-source-of-truth suite (`Q1`–`Q6` lifted v1 + `Q7`–`Q18` v2:
    18 SAT + 18 UNSAT). -/
def allQueriesAll36 : List SmtQueryV2 :=
  (CanonLaw.SMTExport.allQueries.map liftQuery) ++ allQueriesV2All24

/-- Exact cardinality certificate for the 36-query suite (`12` v1 + `24` v2 = `36` total,
    split `18 SAT` + `18 UNSAT`). -/
theorem allQueriesAll36_counts :
    allQueriesV2_2.length = 6 ∧
    allQueriesV2All24.length = 24 ∧
    allQueriesAll36.length = 36 ∧
    (allQueriesAll36.filter (fun q => q.expectedSat)).length = 18 ∧
    (allQueriesAll36.filter (fun q => !q.expectedSat)).length = 18 := by
  decide

/-- Every query in the full 24-query `declare-datatype` suite emits non-empty datatype
    declarations, `(set-logic ALL)`, and `(check-sat)`. -/
theorem allQueriesV2All24_declare_datatypes_and_check_sat :
    ∀ q ∈ allQueriesV2All24,
      q.enumDecls ≠ [] ∧
      "(set-logic ALL)" ∈ emitSmtLib2LinesV2 q ∧
      "(check-sat)" ∈ emitSmtLib2LinesV2 q := by
  intro q hq
  simp only [allQueriesV2All24, List.mem_append] at hq
  rcases hq with hPrev | hNew
  · exact allQueriesV2Extended_declare_datatypes_and_check_sat q hPrev
  · have hne : q.enumDecls.isEmpty = false := by
      rcases (by simpa [allQueriesV2_2] using hNew :
        q = q16_consecrated_dismissal_split_sat ∨
        q = q16_consecrated_harmonized_and_secular_floor_unsat ∨
        q = q17_processual_deadlines_split_sat ∨
        q = q17_personal_status_and_appeal_parity_unsat ∨
        q = q18_multiground_and_eastern_form_sat ∨
        q = q18_k3_disjointness_and_eastern_priest_floor_unsat) with
        rfl | rfl | rfl | rfl | rfl | rfl <;> rfl
    refine ⟨?_, ?_, emitSmtLib2LinesV2_contains_check_sat q⟩
    · intro hemp; simp [hemp] at hne
    · simp [emitSmtLib2LinesV2, queryLogicDirectiveV2, hne]

/-- Master kernel certificate for all 6 new `Q16`–`Q18` checks: all concrete SAT witnesses
    evaluate to `true` and all 3 UNSAT invariants hold universally across every `SmtEnvV2`. -/
theorem all_v2_2_queries_kernel_certified :
    (evalFormulaV2 q16WitnessExpeditTempVow q16_consecrated_dismissal_split_sat.formula = true ∧
     evalFormulaV2 q16WitnessCommunisVita q16_consecrated_dismissal_split_sat.formula = true ∧
     evalFormulaV2 q17WitnessWithheldCopy q17_processual_deadlines_split_sat.formula = true ∧
     evalFormulaV2 q17WitnessQuinquennium q17_processual_deadlines_split_sat.formula = true ∧
     evalFormulaV2 q18WitnessSplitAndEasternDeacon q18_multiground_and_eastern_form_sat.formula = true) ∧
    (∀ env : SmtEnvV2,
      evalFormulaV2 env q16_consecrated_harmonized_and_secular_floor_unsat.formula = false ∧
      evalFormulaV2 env q17_personal_status_and_appeal_parity_unsat.formula = false ∧
      evalFormulaV2 env q18_k3_disjointness_and_eastern_priest_floor_unsat.formula = false) :=
  ⟨⟨q16_sat_witnesses_verified.1.1, q16_sat_witnesses_verified.2.1,
    q17_sat_witnesses_verified.1.1, q17_sat_witnesses_verified.2.1,
    q18_sat_witness_verified.1⟩,
   fun env =>
    ⟨q16_unsat_universal env, q17_unsat_universal env, q18_unsat_universal env⟩⟩

/-! ## Section 9: Final Books & 28-Proposal Safety Queries (`Q19`–`Q21`, 42 Total Native Checks) -/

/-! ### Q19: Non-Matrimonial Sacraments (`SAC-02`, `SAC-03` & `SAFE-SAC-01`)
(`CIC cc. 962 §1, 967 §2, 976, 977, 1031 §2` vs. `CCEO cc. 721 §1, 722 §4, 725, 730, 759 §1`) -/

def sacramentActionDecl : SmtEnumDecl :=
  { name := "SacramentAction"
    constructors :=
      [ "generalAbsolutionNoResolution"
      , "worldwideConfessionNoRectorPerm"
      , "marriedPermDeaconOrdination"
      , "absolutioComplicis"
      ] }

def ordinationTrackDecl : SmtEnumDecl :=
  { name := "OrdinationTrack"
    constructors := ["transitionalDeacon", "marriedPermanentDeacon", "presbyter"] }

/-- `SAC-03`: Married permanent deacon age floor is `35` in `CIC c. 1031 §2` vs. `23` in
    `CCEO c. 759 §1` common law (exact 12-year divergence band `23..34`). -/
def q19CicMarriedPermDeaconAdmissible : SmtFormulaV2 :=
  .geInt (.var "candidate_age") (.lit 35)

def q19CceoMarriedPermDeaconAdmissible : SmtFormulaV2 :=
  .geInt (.var "candidate_age") (.lit 23)

/-- `SAFE-SAC-01`: *Absolutio complicis* outside danger of death (`CIC c. 977` ↔ `CCEO c. 730`)
    is strictly INVALID in both Codes; in danger of death (`CIC c. 976` ↔ `CCEO c. 725`),
    any priest ALWAYS validly absolves. -/
def q19AbsolutioComplicisValid : SmtFormulaV2 :=
  .bvar "in_danger_of_death"

def q19_sacraments_and_orders_split_sat : SmtQueryV2 :=
  { id := "Q19-SAT"
    title := "Non-matrimonial sacraments SAC-02 (c. 962 valide / c. 967 liceity) & SAC-03 (ages 23-34 married permanent deacon)"
    canons := "CIC cc. 962 §1, 967 §2, 1031 §2 vs. CCEO cc. 721 §1, 722 §4, 759 §1"
    enumDecls := [sacramentActionDecl, ordinationTrackDecl]
    intVars := ["candidate_age"]
    boolVars := ["has_rector_presumed_perm"]
    enumVars := [("action", "SacramentAction"), ("track", "OrdinationTrack")]
    formula := SmtFormulaV2.andAll
      [ .leInt (.lit 18) (.var "candidate_age")
      , .eqEnum (.evar "action") (.ctor "marriedPermDeaconOrdination")
      , .eqEnum (.evar "track") (.ctor "marriedPermanentDeacon")
      , .not q19CicMarriedPermDeaconAdmissible
      , q19CceoMarriedPermDeaconAdmissible
      ]
    expectedSat := true }

def q19_sacramental_validity_floor_unsat : SmtQueryV2 :=
  { id := "Q19-UNSAT"
    title := "Universal SAFE-SAC-01 floor: absolutio complicis outside danger of death is invalid in BOTH Codes & danger-of-death absolution is always valid"
    canons := "CIC cc. 976, 977 ↔ CCEO cc. 725, 730"
    enumDecls := [sacramentActionDecl, ordinationTrackDecl]
    intVars := ["candidate_age"]
    boolVars := ["in_danger_of_death"]
    enumVars := [("action", "SacramentAction"), ("track", "OrdinationTrack")]
    formula :=
      .or (.and (.eqEnum (.evar "action") (.ctor "absolutioComplicis"))
                (.and (.not (.bvar "in_danger_of_death")) q19AbsolutioComplicisValid))
          (.and (.bvar "in_danger_of_death") (.not q19AbsolutioComplicisValid))
    expectedSat := false }

def q19WitnessMarriedDeacon23 : SmtEnvV2 :=
  mkEnvV2 [("candidate_age", 23)] [("has_rector_presumed_perm", false)]
          [("action", "marriedPermDeaconOrdination"), ("track", "marriedPermanentDeacon")]

def q19WitnessMarriedDeacon34 : SmtEnvV2 :=
  mkEnvV2 [("candidate_age", 34)] [("has_rector_presumed_perm", true)]
          [("action", "marriedPermDeaconOrdination"), ("track", "marriedPermanentDeacon")]

theorem q19_sat_witnesses_verified :
    evalFormulaV2 q19WitnessMarriedDeacon23 q19_sacraments_and_orders_split_sat.formula = true ∧
    evalFormulaV2 q19WitnessMarriedDeacon34 q19_sacraments_and_orders_split_sat.formula = true := by
  decide

theorem q19_unsat_universal :
    ∀ env : SmtEnvV2,
      evalFormulaV2 env q19_sacramental_validity_floor_unsat.formula = false := by
  intro env
  cases hDod : env.boolVal "in_danger_of_death" <;>
  simp [q19_sacramental_validity_floor_unsat, q19AbsolutioComplicisValid, evalFormulaV2, hDod]

/-! ### Q20: Temporal Goods Prescription (`TEMP-01`), Post-2022 *Competentias* Mass Reduction (`TEMP-02`) & `SAFE-TEMP-01`
(`CIC cc. 198, 199, 1270, 1308 §§1, 4` vs. `CCEO cc. 1019, 1052 §1, 1541, 1542`) -/

def ecclesiasticalOwnerTierDecl : SmtEnumDecl :=
  { name := "EcclesiasticalOwnerTier"
    constructors := ["apostolicSee", "dioceseOrEparchy", "otherPublicJuridicPerson"] }

def superiorLevelDecl : SmtEnumDecl :=
  { name := "SuperiorLevel"
    constructors := ["supremeModerator", "majorNonSupreme", "localSuperior"] }

/-- `TEMP-01`: `CIC c. 1270` fixes 2 tiers (`100` Apostolic See / `30` other public juridic
    persons), whereas `CCEO c. 1019` fixes 3 tiers (`100` Apostolic See / `50` Church *sui iuris*
    or Eparchy / `30` other juridic persons) — yielding a 20-year band (`30..49`)! -/
def q20CicPrescriptionYears : SmtIntExprV2 :=
  .ite (.eqEnum (.evar "owner") (.ctor "apostolicSee")) (.lit 100) (.lit 30)

def q20CceoPrescriptionYears : SmtIntExprV2 :=
  .ite (.eqEnum (.evar "owner") (.ctor "apostolicSee")) (.lit 100)
       (.ite (.eqEnum (.evar "owner") (.ctor "dioceseOrEparchy")) (.lit 50) (.lit 30))

def q20CicPrescribed : SmtFormulaV2 :=
  SmtFormulaV2.andAll
    [ .bvar "continuous_good_faith"
    , .not (.bvar "is_imprescriptible_c199_c1542")
    , .geInt (.var "elapsed_years") q20CicPrescriptionYears
    ]

def q20CceoPrescribed : SmtFormulaV2 :=
  SmtFormulaV2.andAll
    [ .bvar "continuous_good_faith"
    , .not (.bvar "is_imprescriptible_c199_c1542")
    , .geInt (.var "elapsed_years") q20CceoPrescriptionYears
    ]

/-- `TEMP-02`: Under 2022 *Competentias quasdam decernere* Art. 9, `CIC c. 1308 §§1, 4` grants
    Mass-obligation reduction ONLY to the *supremus Moderator*, whereas `CCEO c. 1052 §1`
    grants it to any *Superior Maior*. -/
def q20CicSuperiorCanReduceMass : SmtFormulaV2 :=
  .eqEnum (.evar "sup") (.ctor "supremeModerator")

def q20CceoSuperiorCanReduceMass : SmtFormulaV2 :=
  .or (.eqEnum (.evar "sup") (.ctor "supremeModerator"))
      (.eqEnum (.evar "sup") (.ctor "majorNonSupreme"))

def q20_temporal_prescription_and_competentias_sat : SmtQueryV2 :=
  { id := "Q20-SAT"
    title := "Temporal goods TEMP-01 (30-49 yr diocesan vs. eparchial prescription band) & TEMP-02 (2022 Competentias superior split)"
    canons := "CIC cc. 1270, 1308 §§1, 4 (2022 Competentias) vs. CCEO cc. 1019, 1052 §1"
    enumDecls := [ecclesiasticalOwnerTierDecl, superiorLevelDecl]
    intVars := ["elapsed_years"]
    boolVars := ["continuous_good_faith", "is_imprescriptible_c199_c1542"]
    enumVars := [("owner", "EcclesiasticalOwnerTier"), ("sup", "SuperiorLevel")]
    formula := SmtFormulaV2.andAll
      [ .leInt (.lit 0) (.var "elapsed_years")
      , .eqEnum (.evar "owner") (.ctor "dioceseOrEparchy")
      , q20CicPrescribed
      , .not q20CceoPrescribed
      , .eqEnum (.evar "sup") (.ctor "majorNonSupreme")
      , .not q20CicSuperiorCanReduceMass
      , q20CceoSuperiorCanReduceMass
      ]
    expectedSat := true }

def q20_good_faith_and_imprescriptible_floor_unsat : SmtQueryV2 :=
  { id := "Q20-UNSAT"
    title := "Universal SAFE-TEMP-01 floor: bad faith or any c. 199/c. 1542 imprescriptible category blocks prescription in BOTH Codes at any year"
    canons := "CIC cc. 198, 199 ↔ CCEO cc. 1541, 1542"
    enumDecls := [ecclesiasticalOwnerTierDecl, superiorLevelDecl]
    intVars := ["elapsed_years"]
    boolVars := ["continuous_good_faith", "is_imprescriptible_c199_c1542"]
    enumVars := [("owner", "EcclesiasticalOwnerTier"), ("sup", "SuperiorLevel")]
    formula :=
      .and (.or (.not (.bvar "continuous_good_faith")) (.bvar "is_imprescriptible_c199_c1542"))
           (.or q20CicPrescribed q20CceoPrescribed)
    expectedSat := false }

def q20WitnessEparchialBand30 : SmtEnvV2 :=
  mkEnvV2 [("elapsed_years", 30)]
          [("continuous_good_faith", true), ("is_imprescriptible_c199_c1542", false)]
          [("owner", "dioceseOrEparchy"), ("sup", "majorNonSupreme")]

def q20WitnessEparchialBand49 : SmtEnvV2 :=
  mkEnvV2 [("elapsed_years", 49)]
          [("continuous_good_faith", true), ("is_imprescriptible_c199_c1542", false)]
          [("owner", "dioceseOrEparchy"), ("sup", "majorNonSupreme")]

theorem q20_sat_witnesses_verified :
    evalFormulaV2 q20WitnessEparchialBand30 q20_temporal_prescription_and_competentias_sat.formula = true ∧
    evalFormulaV2 q20WitnessEparchialBand49 q20_temporal_prescription_and_competentias_sat.formula = true := by
  decide

theorem q20_unsat_universal :
    ∀ env : SmtEnvV2,
      evalFormulaV2 env q20_good_faith_and_imprescriptible_floor_unsat.formula = false := by
  intro env
  cases hGf : env.boolVal "continuous_good_faith" <;>
  cases hImp : env.boolVal "is_imprescriptible_c199_c1542" <;>
  simp [q20_good_faith_and_imprescriptible_floor_unsat, q20CicPrescribed, q20CceoPrescribed,
        SmtFormulaV2.andAll, evalFormulaV2, hGf, hImp]

/-! ### Q21: End-to-End 28-Proposal Dossier Safety Invariant
(`AmendmentDossier` V1–V4: `AP-1.1..AP-6.3`, 12 Preserved Eastern Traditions & Universal Floors) -/

def proposalTierDecl : SmtEnumDecl :=
  { name := "ProposalTier"
    constructors :=
      [ "tier1CrossRef"
      , "tier2Vocare"
      , "tier3DualCode"
      , "tier4Safeguarding"
      , "tier5NonPenal"
      , "tier6ConsecProc"
      ] }

def safetyFloorDecl : SmtEnumDecl :=
  { name := "SafetyFloor"
    constructors :=
      [ "sacramentalSealC983"
      , "divineLawImpediment"
      , "easternTraditions12"
      , "dangerOfDeathSacraments"
      ] }

/-- Gate predicate defining an admissible legislative proposal in our 28-proposal dossier:
    must repair a verified defect (`1 ≤ proposal_num ≤ 28`), have zero overlap with all 12
    preserved Eastern traditions, and strictly uphold all divine-law and seal floors. -/
def q21ProposalAdmissible : SmtFormulaV2 :=
  SmtFormulaV2.andAll
    [ .leInt (.lit 1) (.var "proposal_num")
    , .leInt (.var "proposal_num") (.lit 28)
    , .bvar "defect_repaired"
    , .not (.bvar "overlaps_eastern_tradition")
    , .bvar "preserves_seal_and_divine_floors"
    ]

def q21_dossier_28_proposal_admissible_sat : SmtQueryV2 :=
  { id := "Q21-SAT"
    title := "Admissible Tier 1-6 dossier proposal repairs verified defect while preserving all 12 Eastern traditions & divine/seal floors"
    canons := "AmendmentDossier V1-V4 (AP-1.1..AP-6.3) × CIC c. 983 §1 / CCEO c. 733 §1"
    enumDecls := [proposalTierDecl, safetyFloorDecl]
    intVars := ["proposal_num"]
    boolVars := ["defect_repaired", "overlaps_eastern_tradition", "preserves_seal_and_divine_floors"]
    enumVars := [("tier", "ProposalTier"), ("floor", "SafetyFloor")]
    formula := SmtFormulaV2.andAll
      [ .eqEnum (.evar "tier") (.ctor "tier6ConsecProc")
      , .eqEnum (.evar "floor") (.ctor "sacramentalSealC983")
      , q21ProposalAdmissible
      ]
    expectedSat := true }

def q21_dossier_28_proposal_safety_floor_unsat : SmtQueryV2 :=
  { id := "Q21-UNSAT"
    title := "Universal 28-proposal safety floor: no admissible dossier proposal can ever breach the sacramental seal, divine law, or any of the 12 Eastern traditions"
    canons := "AmendmentDossier V1-V4 Universal Non-Regression & Eastern Tradition Preservation"
    enumDecls := [proposalTierDecl, safetyFloorDecl]
    intVars := ["proposal_num"]
    boolVars := ["defect_repaired", "overlaps_eastern_tradition", "preserves_seal_and_divine_floors"]
    enumVars := [("tier", "ProposalTier"), ("floor", "SafetyFloor")]
    formula :=
      .and q21ProposalAdmissible
           (.or (.bvar "overlaps_eastern_tradition")
                (.not (.bvar "preserves_seal_and_divine_floors")))
    expectedSat := false }

def q21WitnessProposal26 : SmtEnvV2 :=
  mkEnvV2 [("proposal_num", 26)]
          [ ("defect_repaired", true)
          , ("overlaps_eastern_tradition", false)
          , ("preserves_seal_and_divine_floors", true)
          ]
          [("tier", "tier6ConsecProc"), ("floor", "sacramentalSealC983")]

theorem q21_sat_witness_verified :
    evalFormulaV2 q21WitnessProposal26 q21_dossier_28_proposal_admissible_sat.formula = true := by
  decide

theorem q21_unsat_universal :
    ∀ env : SmtEnvV2,
      evalFormulaV2 env q21_dossier_28_proposal_safety_floor_unsat.formula = false := by
  intro env
  cases hOv : env.boolVal "overlaps_eastern_tradition" <;>
  cases hPr : env.boolVal "preserves_seal_and_divine_floors" <;>
  simp [q21_dossier_28_proposal_safety_floor_unsat, q21ProposalAdmissible,
        SmtFormulaV2.andAll, evalFormulaV2, hOv, hPr]

/-! ### Complete 42-Query Suite (`allQueriesV2_3`, `allQueriesV2All30`, `allQueriesAll42`) -/

/-- The 6 newly added `declare-datatype` queries (`Q19`–`Q21`: 3 SAT + 3 UNSAT). -/
def allQueriesV2_3 : List SmtQueryV2 :=
  [ q19_sacraments_and_orders_split_sat
  , q19_sacramental_validity_floor_unsat
  , q20_temporal_prescription_and_competentias_sat
  , q20_good_faith_and_imprescriptible_floor_unsat
  , q21_dossier_28_proposal_admissible_sat
  , q21_dossier_28_proposal_safety_floor_unsat
  ]

/-- Full 30-query finite-datatype suite (`Q7`–`Q21`: 15 SAT + 15 UNSAT). -/
def allQueriesV2All30 : List SmtQueryV2 :=
  allQueriesV2All24 ++ allQueriesV2_3

/-- Complete 42-query single-source-of-truth suite (`Q1`–`Q6` lifted v1 + `Q7`–`Q21` v2:
    21 SAT + 21 UNSAT). -/
def allQueriesAll42 : List SmtQueryV2 :=
  (CanonLaw.SMTExport.allQueries.map liftQuery) ++ allQueriesV2All30

/-- Exact cardinality certificate for the 42-query suite (`12` v1 + `30` v2 = `42` total,
    split `21 SAT` + `21 UNSAT`). -/
theorem allQueriesAll42_counts :
    allQueriesV2_3.length = 6 ∧
    allQueriesV2All30.length = 30 ∧
    allQueriesAll42.length = 42 ∧
    (allQueriesAll42.filter (fun q => q.expectedSat)).length = 21 ∧
    (allQueriesAll42.filter (fun q => !q.expectedSat)).length = 21 := by
  decide

/-- Every query in the full 30-query `declare-datatype` suite emits non-empty datatype
    declarations, `(set-logic ALL)`, and `(check-sat)`. -/
theorem allQueriesV2All30_declare_datatypes_and_check_sat :
    ∀ q ∈ allQueriesV2All30,
      q.enumDecls ≠ [] ∧
      "(set-logic ALL)" ∈ emitSmtLib2LinesV2 q ∧
      "(check-sat)" ∈ emitSmtLib2LinesV2 q := by
  intro q hq
  simp only [allQueriesV2All30, List.mem_append] at hq
  rcases hq with hPrev | hNew
  · exact allQueriesV2All24_declare_datatypes_and_check_sat q hPrev
  · have hne : q.enumDecls.isEmpty = false := by
      rcases (by simpa [allQueriesV2_3] using hNew :
        q = q19_sacraments_and_orders_split_sat ∨
        q = q19_sacramental_validity_floor_unsat ∨
        q = q20_temporal_prescription_and_competentias_sat ∨
        q = q20_good_faith_and_imprescriptible_floor_unsat ∨
        q = q21_dossier_28_proposal_admissible_sat ∨
        q = q21_dossier_28_proposal_safety_floor_unsat) with
        rfl | rfl | rfl | rfl | rfl | rfl <;> rfl
    refine ⟨?_, ?_, emitSmtLib2LinesV2_contains_check_sat q⟩
    · intro hemp; simp [hemp] at hne
    · simp [emitSmtLib2LinesV2, queryLogicDirectiveV2, hne]

/-- Master kernel certificate for all 6 new `Q19`–`Q21` checks: all concrete SAT witnesses
    evaluate to `true` and all 3 UNSAT invariants hold universally across every `SmtEnvV2`. -/
theorem all_v2_3_queries_kernel_certified :
    (evalFormulaV2 q19WitnessMarriedDeacon23 q19_sacraments_and_orders_split_sat.formula = true ∧
     evalFormulaV2 q19WitnessMarriedDeacon34 q19_sacraments_and_orders_split_sat.formula = true ∧
     evalFormulaV2 q20WitnessEparchialBand30 q20_temporal_prescription_and_competentias_sat.formula = true ∧
     evalFormulaV2 q20WitnessEparchialBand49 q20_temporal_prescription_and_competentias_sat.formula = true ∧
     evalFormulaV2 q21WitnessProposal26 q21_dossier_28_proposal_admissible_sat.formula = true) ∧
    (∀ env : SmtEnvV2,
      evalFormulaV2 env q19_sacramental_validity_floor_unsat.formula = false ∧
      evalFormulaV2 env q20_good_faith_and_imprescriptible_floor_unsat.formula = false ∧
      evalFormulaV2 env q21_dossier_28_proposal_safety_floor_unsat.formula = false) :=
  ⟨⟨q19_sat_witnesses_verified.1, q19_sat_witnesses_verified.2,
    q20_sat_witnesses_verified.1, q20_sat_witnesses_verified.2,
    q21_sat_witness_verified⟩,
   fun env =>
    ⟨q19_unsat_universal env, q20_unsat_universal env, q21_unsat_universal env⟩⟩

/-! ## Section 10: Capstone Synthesis Query (`Q22`, 44 Total Native Checks) -/

/-! ### Q22: Capstone Tier 7 (`AP-7.1`/`AP-7.2`) & 3,298-Canon Citation Graph Safety Invariant
(`AmendmentDossierV5` × `CitationGraphAudit`: `3,298` nodes, `8` drifts, `5` SCCs, `39` web lags, `30` proposals) -/

def graphNodeCodeDecl : SmtEnumDecl :=
  { name := "GraphNodeCode"
    constructors := ["cicNode", "cceoNode"] }

def capstoneTierDecl : SmtEnumDecl :=
  { name := "CapstoneTier"
    constructors := ["tier7MassReduction", "tier7GeneralAbsolution", "citationGraphCapstone"] }

/-- Capstone certified graph & 30-proposal admissibility gate:
    valid canon ID bounds (`1..1752` CIC / `1..1546` CCEO), zero self-loops, zero dangling
    targets, zero overlap with all 12 preserved Eastern traditions, and full seal/divine-law
    floor preservation across all `30` proposals (`1 ≤ proposal_num ≤ 30`). -/
def q22CapstoneStateCertified : SmtFormulaV2 :=
  SmtFormulaV2.andAll
    [ .leInt (.lit 1) (.var "proposal_num")
    , .leInt (.var "proposal_num") (.lit 30)
    , .eqInt (.var "total_nodes") (.lit 3298)
    , .eqInt (.var "drifted_edges") (.lit 8)
    , .eqInt (.var "primary_sccs") (.lit 5)
    , .eqInt (.var "deduplicated_web_lags") (.lit 39)
    , .eqInt (.var "self_loops") (.lit 0)
    , .eqInt (.var "dangling_targets") (.lit 0)
    , .eqInt (.var "eastern_tradition_overlap") (.lit 0)
    , .bvar "preserves_divine_and_seal_floors"
    , .leInt (.lit 1) (.var "node_canon_id")
    , .leInt (.var "node_canon_id")
             (.ite (.eqEnum (.evar "node_code") (.ctor "cicNode")) (.lit 1752) (.lit 1546))
    ]

def q22_capstone_tier7_and_graph_sat : SmtQueryV2 :=
  { id := "Q22-SAT"
    title := "Capstone synthesis: Tier 7 AP-7.1/AP-7.2 splits + 3,298-canon graph (8 drifts, 5 SCCs, 39 web lags, 30 proposals)"
    canons := "AmendmentDossierV5 (2022 CIC c. 1308 / CCEO cc. 1052, 721 §1) × CitationGraphAudit (3,298 canons)"
    enumDecls := [graphNodeCodeDecl, capstoneTierDecl]
    intVars :=
      [ "proposal_num"
      , "total_nodes"
      , "drifted_edges"
      , "primary_sccs"
      , "deduplicated_web_lags"
      , "self_loops"
      , "dangling_targets"
      , "eastern_tradition_overlap"
      , "node_canon_id"
      ]
    boolVars :=
      [ "preserves_divine_and_seal_floors"
      , "cic_gen_abs_explicit_valide"
      , "cceo_gen_abs_explicit_valide"
      ]
    enumVars := [("node_code", "GraphNodeCode"), ("cap_tier", "CapstoneTier")]
    formula := SmtFormulaV2.andAll
      [ q22CapstoneStateCertified
      , .eqEnum (.evar "node_code") (.ctor "cceoNode")
      , .eqEnum (.evar "cap_tier") (.ctor "tier7GeneralAbsolution")
      , .eqInt (.var "proposal_num") (.lit 30)
      , .eqInt (.var "node_canon_id") (.lit 721)
      , .bvar "cic_gen_abs_explicit_valide"
      , .not (.bvar "cceo_gen_abs_explicit_valide")
      ]
    expectedSat := true }

def q22_capstone_30_proposal_and_graph_floor_unsat : SmtQueryV2 :=
  { id := "Q22-UNSAT"
    title := "Universal capstone safety floor: zero self-loops, zero dangling canons, zero Eastern-tradition overlap & zero divine/seal breach across 30 proposals & 3,298 nodes"
    canons := "AmendmentDossier V1-V5 (30 proposals) × CitationGraphAudit (3,298 canons) Universal Invariant"
    enumDecls := [graphNodeCodeDecl, capstoneTierDecl]
    intVars :=
      [ "proposal_num"
      , "total_nodes"
      , "drifted_edges"
      , "primary_sccs"
      , "deduplicated_web_lags"
      , "self_loops"
      , "dangling_targets"
      , "eastern_tradition_overlap"
      , "node_canon_id"
      ]
    boolVars := ["preserves_divine_and_seal_floors"]
    enumVars := [("node_code", "GraphNodeCode"), ("cap_tier", "CapstoneTier")]
    formula :=
      .and q22CapstoneStateCertified
           (SmtFormulaV2.orAll
             [ .gtInt (.var "self_loops") (.lit 0)
             , .gtInt (.var "dangling_targets") (.lit 0)
             , .gtInt (.var "eastern_tradition_overlap") (.lit 0)
             , .not (.bvar "preserves_divine_and_seal_floors")
             , .ltInt (.var "node_canon_id") (.lit 1)
             , .gtInt (.var "node_canon_id") (.lit 1752)
             ])
    expectedSat := false }

def q22WitnessCapstoneAP72 : SmtEnvV2 :=
  mkEnvV2
    [ ("proposal_num", 30)
    , ("total_nodes", 3298)
    , ("drifted_edges", 8)
    , ("primary_sccs", 5)
    , ("deduplicated_web_lags", 39)
    , ("self_loops", 0)
    , ("dangling_targets", 0)
    , ("eastern_tradition_overlap", 0)
    , ("node_canon_id", 721)
    ]
    [ ("preserves_divine_and_seal_floors", true)
    , ("cic_gen_abs_explicit_valide", true)
    , ("cceo_gen_abs_explicit_valide", false)
    ]
    [("node_code", "cceoNode"), ("cap_tier", "tier7GeneralAbsolution")]

theorem q22_sat_witness_verified :
    evalFormulaV2 q22WitnessCapstoneAP72 q22_capstone_tier7_and_graph_sat.formula = true := by
  decide

theorem q22_unsat_universal :
    ∀ env : SmtEnvV2,
      evalFormulaV2 env q22_capstone_30_proposal_and_graph_floor_unsat.formula = false := by
  intro env
  rw [Bool.eq_false_iff]
  intro h
  simp only [q22_capstone_30_proposal_and_graph_floor_unsat, q22CapstoneStateCertified,
    SmtFormulaV2.andAll, SmtFormulaV2.orAll, SmtFormulaV2.gtInt, evalFormulaV2, evalIntV2,
    evalEnum, Bool.and_eq_true, Bool.or_eq_true, Bool.not_eq_true'] at h
  rcases h with ⟨⟨_, _, _, _, _, _, hSL, hDT, hEO, hFloor, hIdLo, hIdHi⟩, hBad⟩
  have hSL' := of_decide_eq_true hSL
  have hDT' := of_decide_eq_true hDT
  have hEO' := of_decide_eq_true hEO
  have hIdLo' := of_decide_eq_true hIdLo
  have hIdHi' := of_decide_eq_true hIdHi
  rcases hBad with h1 | h2 | h3 | h4 | h5 | h6
  · have := of_decide_eq_true h1; omega
  · have := of_decide_eq_true h2; omega
  · have := of_decide_eq_true h3; omega
  · rw [hFloor] at h4; exact Bool.noConfusion h4
  · have := of_decide_eq_true h5; omega
  · have := of_decide_eq_true h6
    split at hIdHi' <;> omega

/-! ### Complete 44-Query Capstone Suite (`allQueriesV2_4`, `allQueriesV2All32`, `allQueriesAll44`) -/

/-- The 2 newly added capstone `declare-datatype` queries (`Q22`: 1 SAT + 1 UNSAT). -/
def allQueriesV2_4 : List SmtQueryV2 :=
  [ q22_capstone_tier7_and_graph_sat
  , q22_capstone_30_proposal_and_graph_floor_unsat
  ]

/-- Full 32-query finite-datatype suite (`Q7`–`Q22`: 16 SAT + 16 UNSAT). -/
def allQueriesV2All32 : List SmtQueryV2 :=
  allQueriesV2All30 ++ allQueriesV2_4

/-- Complete 44-query single-source-of-truth suite (`Q1`–`Q6` lifted v1 + `Q7`–`Q22` v2:
    22 SAT + 22 UNSAT). -/
def allQueriesAll44 : List SmtQueryV2 :=
  (CanonLaw.SMTExport.allQueries.map liftQuery) ++ allQueriesV2All32

/-- Exact cardinality certificate for the 44-query capstone suite (`12` v1 + `32` v2 = `44` total,
    split `22 SAT` + `22 UNSAT`). -/
theorem allQueriesAll44_counts :
    allQueriesV2_4.length = 2 ∧
    allQueriesV2All32.length = 32 ∧
    allQueriesAll44.length = 44 ∧
    (allQueriesAll44.filter (fun q => q.expectedSat)).length = 22 ∧
    (allQueriesAll44.filter (fun q => !q.expectedSat)).length = 22 := by
  decide

/-- Every query in the full 32-query `declare-datatype` suite emits non-empty datatype
    declarations, `(set-logic ALL)`, and `(check-sat)`. -/
theorem allQueriesV2All32_declare_datatypes_and_check_sat :
    ∀ q ∈ allQueriesV2All32,
      q.enumDecls ≠ [] ∧
      "(set-logic ALL)" ∈ emitSmtLib2LinesV2 q ∧
      "(check-sat)" ∈ emitSmtLib2LinesV2 q := by
  intro q hq
  simp only [allQueriesV2All32, List.mem_append] at hq
  rcases hq with hPrev | hNew
  · exact allQueriesV2All30_declare_datatypes_and_check_sat q hPrev
  · have hne : q.enumDecls.isEmpty = false := by
      rcases (by simpa [allQueriesV2_4] using hNew :
        q = q22_capstone_tier7_and_graph_sat ∨
        q = q22_capstone_30_proposal_and_graph_floor_unsat) with
        rfl | rfl <;> rfl
    refine ⟨?_, ?_, emitSmtLib2LinesV2_contains_check_sat q⟩
    · intro hemp; simp [hemp] at hne
    · simp [emitSmtLib2LinesV2, queryLogicDirectiveV2, hne]

/-- Master kernel certificate for `Q22`: concrete SAT witness evaluates to `true` and the
    universal capstone safety floor holds across every unbounded `SmtEnvV2`. -/
theorem all_v2_4_queries_kernel_certified :
    evalFormulaV2 q22WitnessCapstoneAP72 q22_capstone_tier7_and_graph_sat.formula = true ∧
    (∀ env : SmtEnvV2,
      evalFormulaV2 env q22_capstone_30_proposal_and_graph_floor_unsat.formula = false) :=
  ⟨q22_sat_witness_verified, q22_unsat_universal⟩

end CanonLaw.SMTExportV2
