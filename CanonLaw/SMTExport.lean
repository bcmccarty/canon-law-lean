import CanonLaw.Basic

/-!
# Single-Source-of-Truth Lean 4 → SMT-LIB2 (`QF_LIA`) Compiler & Kernel Certificates
(`CanonLaw.SMTExport`)

Closes the Python/Lean dual-encoding gap by deeply embedding a typed Legal
Expression AST (`SmtIntExpr`, `SmtFormula`) directly inside Lean 4. Every
canonical query in `allQueries` is authored **once** in Lean 4 and simultaneously:

1. **Evaluated** inside Lean 4's trusted kernel via the denotational semantics
   `evalInt` / `evalFormula` over arbitrary integer/boolean environments `SmtEnv`;
2. **Compiled** directly to standard SMT-LIB2 (`QF_LIA`) via `emitSmtLib2` and
   piped natively to Z3 by `MainSMT.lean` (`lake exe canon-smt`);
3. **Kernel-certified** with concrete `SmtEnv` satisfaction proofs for all 6
   SAT divergence witnesses and universal `∀ env : SmtEnv` unsatisfiability
   proofs for all 6 UNSAT harmonized / universal-floor invariants.

## Six Flagship Canonical Query Pairs (12 Checks Total)
1. **Q1 — Dual-Code Conditioned Marriage** (`CIC c. 1102 §§1–2` vs. `CCEO c. 826`):
   unpatched past/present condition divergence (SAT) vs. harmonized bar (UNSAT).
2. **Q2 — Mid-Trial Criminal Prescription Collapse** (`2021 CIC c. 1362 §3` /
   `2023 CCEO c. 1152 §3`): 3-year suspension cap collapse at `trialDuration = 4`
   (SAT) vs. active-litigation tolling patch (UNSAT).
3. **Q3 — Lay/Religious Minor-Abuse Pre-Majority Expiry** (`2021 CIC c. 1398 §2` /
   `2023 CCEO c. 1453 §7`): 7-year commission-clock expiry while victim is still a
   minor (`victimAge ≤ 10`, SAT) vs. 20-years-from-18 patch (UNSAT).
4. **Q4 — Patriarchal Double-`maxSum` Alienation Band** (`CCEO c. 1036 §§2, 4` vs.
   `CIC c. 1292 §2`): autonomous `(maxSum, 2 * maxSum]` band inside patriarchal
   territory (SAT) vs. outside-territory convergence `c. 1036 §4` (UNSAT).
5. **Q5 — Conclave Age-80 Interregnum Boundary** (*Universi Dominici Gregis* Art. 33):
   Cardinal aged 79 at vacancy turning 80 before opening remains a valid elector
   (SAT) vs. strict exclusion for all Cardinals aged `≥ 80` at vacancy (UNSAT).
6. **Q6 — 2012 DBK *Kirchenaustritt* Dual-Status Paradox × 2009 *Omnium in Mentem***
   (`DBK Sept 20, 2012`, `CIC cc. 751, 921, 976, 1117, 1364 §1`): barred from
   ordinary sacraments inside Germany yet bound by `c. 1117` and not automatically
   excommunicated (SAT) vs. universal danger-of-death & `c. 1117` inviolability (UNSAT).

Pure Lean 4 standard library; zero `sorry`, zero `admit`, zero custom axioms,
zero `native_decide`, zero `unsafe`, zero `partial`.
-/

namespace CanonLaw.SMTExport

/-! ## Section 1: Deeply Embedded Typed Legal Expression AST (`QF_LIA`) -/

/-- Supported SMT-LIB2 `QF_LIA` sorts. -/
inductive SmtSort where
  | int
  | bool
  deriving DecidableEq, Repr, BEq

mutual
  /-- Deeply embedded linear integer expression (`QF_LIA`). -/
  inductive SmtIntExpr where
    | var (name : String)
    | lit (value : Int)
    | add (lhs rhs : SmtIntExpr)
    | sub (lhs rhs : SmtIntExpr)
    | mulConst (coeff : Int) (expr : SmtIntExpr)
    | ite (cond : SmtFormula) (thenBranch elseBranch : SmtIntExpr)
    deriving DecidableEq, Repr

  /-- Deeply embedded quantifier-free linear integer arithmetic formula (`QF_LIA`). -/
  inductive SmtFormula where
    | tt
    | ff
    | bvar (name : String)
    | not (p : SmtFormula)
    | and (p q : SmtFormula)
    | or (p q : SmtFormula)
    | imp (p q : SmtFormula)
    | iff (p q : SmtFormula)
    | eqInt (lhs rhs : SmtIntExpr)
    | leInt (lhs rhs : SmtIntExpr)
    | ltInt (lhs rhs : SmtIntExpr)
    deriving DecidableEq, Repr
end

/-- Derived `≥` comparison over `SmtIntExpr`. -/
def SmtFormula.geInt (lhs rhs : SmtIntExpr) : SmtFormula :=
  .leInt rhs lhs

/-- Derived `>` comparison over `SmtIntExpr`. -/
def SmtFormula.gtInt (lhs rhs : SmtIntExpr) : SmtFormula :=
  .ltInt rhs lhs

/-- Conjunction of a list of formulas. -/
def SmtFormula.andAll : List SmtFormula → SmtFormula
  | [] => .tt
  | [p] => p
  | p :: ps => .and p (andAll ps)

/-- Disjunction of a list of formulas. -/
def SmtFormula.orAll : List SmtFormula → SmtFormula
  | [] => .ff
  | [p] => p
  | p :: ps => .or p (orAll ps)

/-! ## Section 2: Exact Lean 4 Denotational Evaluator -/

/-- Valuation environment mapping integer and boolean variable names to Lean values. -/
structure SmtEnv where
  intVal : String → Int
  boolVal : String → Bool

/-- Lookup helper for finite association lists (returning a default when absent). -/
def lookupDefault [BEq α] (xs : List (α × β)) (key : α) (default : β) : β :=
  match xs with
  | [] => default
  | (k, v) :: rest => if k == key then v else lookupDefault rest key default

/-- Construct a total `SmtEnv` from explicit finite variable assignments (unassigned
    variables default to `0` / `false`). -/
def mkEnv (ints : List (String × Int)) (bools : List (String × Bool)) : SmtEnv :=
  { intVal := fun k => lookupDefault ints k 0
    boolVal := fun k => lookupDefault bools k false }

mutual
  /-- Evaluate an `SmtIntExpr` in environment `env`. -/
  def evalInt (env : SmtEnv) : SmtIntExpr → Int
    | .var name => env.intVal name
    | .lit v => v
    | .add a b => evalInt env a + evalInt env b
    | .sub a b => evalInt env a - evalInt env b
    | .mulConst k e => k * evalInt env e
    | .ite c t e => if evalFormula env c then evalInt env t else evalInt env e

  /-- Evaluate an `SmtFormula` in environment `env`. -/
  def evalFormula (env : SmtEnv) : SmtFormula → Bool
    | .tt => true
    | .ff => false
    | .bvar name => env.boolVal name
    | .not p => !(evalFormula env p)
    | .and p q => evalFormula env p && evalFormula env q
    | .or p q => evalFormula env p || evalFormula env q
    | .imp p q => !(evalFormula env p) || evalFormula env q
    | .iff p q => evalFormula env p == evalFormula env q
    | .eqInt a b => decide (evalInt env a = evalInt env b)
    | .leInt a b => decide (evalInt env a ≤ evalInt env b)
    | .ltInt a b => decide (evalInt env a < evalInt env b)
end

/-! ### General AST Algebraic Soundness Theorems -/

theorem evalFormula_not_not (env : SmtEnv) (p : SmtFormula) :
    evalFormula env (.not (.not p)) = evalFormula env p := by
  simp [evalFormula]

theorem evalFormula_and_comm (env : SmtEnv) (p q : SmtFormula) :
    evalFormula env (.and p q) = evalFormula env (.and q p) := by
  simp [evalFormula, Bool.and_comm]

theorem evalFormula_or_comm (env : SmtEnv) (p q : SmtFormula) :
    evalFormula env (.or p q) = evalFormula env (.or q p) := by
  simp [evalFormula, Bool.or_comm]

theorem evalFormula_imp_iff (env : SmtEnv) (p q : SmtFormula) :
    evalFormula env (.imp p q) = evalFormula env (.or (.not p) q) := by
  simp [evalFormula]

theorem evalFormula_iff_symm (env : SmtEnv) (p q : SmtFormula) :
    evalFormula env (.iff p q) = evalFormula env (.iff q p) := by
  simp only [evalFormula]
  cases evalFormula env p <;> cases evalFormula env q <;> rfl

theorem evalFormula_deMorgan_and (env : SmtEnv) (p q : SmtFormula) :
    evalFormula env (.not (.and p q)) = evalFormula env (.or (.not p) (.not q)) := by
  simp [evalFormula, Bool.not_and]

theorem evalInt_add_comm (env : SmtEnv) (a b : SmtIntExpr) :
    evalInt env (.add a b) = evalInt env (.add b a) := by
  simp [evalInt, Int.add_comm]

theorem evalInt_mulConst_zero (env : SmtEnv) (e : SmtIntExpr) :
    evalInt env (.mulConst 0 e) = 0 := by
  simp [evalInt]

theorem evalInt_mulConst_one (env : SmtEnv) (e : SmtIntExpr) :
    evalInt env (.mulConst 1 e) = evalInt env e := by
  simp [evalInt]

theorem evalInt_ite_true (env : SmtEnv) (c : SmtFormula) (t e : SmtIntExpr)
    (hc : evalFormula env c = true) :
    evalInt env (.ite c t e) = evalInt env t := by
  simp [evalInt, hc]

theorem evalInt_ite_false (env : SmtEnv) (c : SmtFormula) (t e : SmtIntExpr)
    (hc : evalFormula env c = false) :
    evalInt env (.ite c t e) = evalInt env e := by
  simp [evalInt, hc]

/-! ## Section 3: Pure Lean 4 → SMT-LIB2 (`QF_LIA`) Compiler -/

/-- Emit an integer numeral in strict SMT-LIB2 2.6 syntax (`(- n)` for negative values). -/
def emitIntLit (n : Int) : String :=
  if n < 0 then s!"(- {n.natAbs})" else s!"{n}"

mutual
  /-- Compile an `SmtIntExpr` directly to SMT-LIB2 S-expression syntax. -/
  def emitIntExpr : SmtIntExpr → String
    | .var name => name
    | .lit v => emitIntLit v
    | .add a b => s!"(+ {emitIntExpr a} {emitIntExpr b})"
    | .sub a b => s!"(- {emitIntExpr a} {emitIntExpr b})"
    | .mulConst k e => s!"(* {emitIntLit k} {emitIntExpr e})"
    | .ite c t e => s!"(ite {emitFormula c} {emitIntExpr t} {emitIntExpr e})"

  /-- Compile an `SmtFormula` directly to SMT-LIB2 S-expression syntax. -/
  def emitFormula : SmtFormula → String
    | .tt => "true"
    | .ff => "false"
    | .bvar name => name
    | .not p => s!"(not {emitFormula p})"
    | .and p q => s!"(and {emitFormula p} {emitFormula q})"
    | .or p q => s!"(or {emitFormula p} {emitFormula q})"
    | .imp p q => s!"(=> {emitFormula p} {emitFormula q})"
    | .iff p q => s!"(= {emitFormula p} {emitFormula q})"
    | .eqInt a b => s!"(= {emitIntExpr a} {emitIntExpr b})"
    | .leInt a b => s!"(<= {emitIntExpr a} {emitIntExpr b})"
    | .ltInt a b => s!"(< {emitIntExpr a} {emitIntExpr b})"
end

/-- Self-contained SMT-LIB2 verification query authored once in Lean 4. -/
structure SmtQuery where
  id : String
  title : String
  canons : String
  intVars : List String
  boolVars : List String
  formula : SmtFormula
  expectedSat : Bool
  deriving DecidableEq, Repr

/-- Structured line-by-line SMT-LIB2 script generator (enabling universal structural
    proofs over emitted directives). -/
def emitSmtLib2Lines (q : SmtQuery) : List String :=
  let header :=
    [ s!"; CanonLaw.SMTExport Query {q.id}: {q.title}"
    , s!"; Canonical References: {q.canons}"
    , "(set-logic QF_LIA)"
    , "(set-option :produce-models true)"
    ]
  let intDecls := q.intVars.map fun v => s!"(declare-const {v} Int)"
  let boolDecls := q.boolVars.map fun v => s!"(declare-const {v} Bool)"
  let body :=
    [ s!"(assert {emitFormula q.formula})"
    , "(check-sat)"
    ] ++ (if q.expectedSat then ["(get-model)"] else [])
  header ++ intDecls ++ boolDecls ++ body

/-- Compile an `SmtQuery` to a complete runnable SMT-LIB2 (`QF_LIA`) script. -/
def emitSmtLib2 (q : SmtQuery) : String :=
  String.intercalate "\n" (emitSmtLib2Lines q) ++ "\n"

/-- Universal compiler guarantee: every emitted SMT-LIB2 script declares `(set-logic QF_LIA)`. -/
theorem emitSmtLib2Lines_contains_qf_lia (q : SmtQuery) :
    "(set-logic QF_LIA)" ∈ emitSmtLib2Lines q := by
  simp [emitSmtLib2Lines]

/-- Universal compiler guarantee: every emitted SMT-LIB2 script issues `(check-sat)`. -/
theorem emitSmtLib2_contains_check_sat (q : SmtQuery) :
    "(check-sat)" ∈ emitSmtLib2Lines q := by
  simp [emitSmtLib2Lines]

/-- Universal compiler guarantee: every expected-SAT script requests `(get-model)`. -/
theorem emitSmtLib2Lines_sat_contains_get_model (q : SmtQuery) (h : q.expectedSat = true) :
    "(get-model)" ∈ emitSmtLib2Lines q := by
  simp [emitSmtLib2Lines, h]

/-- Universal compiler guarantee: every emitted script contains `(assert <emitFormula q.formula>)`. -/
theorem emitSmtLib2Lines_contains_assert (q : SmtQuery) :
    s!"(assert {emitFormula q.formula})" ∈ emitSmtLib2Lines q := by
  simp [emitSmtLib2Lines]

/-! ## Section 4: Six Flagship Canonical Queries (12 Single-Source Checks) -/

/-! ### Q1: Dual-Code Conditioned Marriage (`CIC c. 1102 §§1–2` vs. `CCEO c. 826`) -/

/-- `CIC c. 1102 §§1–2`: Future conditions invalidate; past/present conditions are valid iff
    the conditioned fact exists. -/
def q1CicCondMarriageValid : SmtFormula :=
  .and (.not (.bvar "cond_is_future")) (.bvar "cond_fact_exists")

/-- `CCEO c. 826`: *Matrimonium sub condicione valide celebrari non potest.* -/
def q1CceoCondMarriageValid : SmtFormula := .ff

/-- Harmonized patch (barring all conditions uniformly across both Codes). -/
def q1CicHarmonizedValid : SmtFormula :=
  .and (.not (.bvar "harmonized_bar_all_conditions")) q1CicCondMarriageValid

def q1_dual_code_conditioned_marriage_sat : SmtQuery :=
  { id := "Q1-SAT"
    title := "Dual-code conditioned marriage divergence (unpatched)"
    canons := "CIC c. 1102 §§1–2 vs. CCEO c. 826"
    intVars := []
    boolVars := ["cond_is_future", "cond_fact_exists"]
    formula := .not (.iff q1CicCondMarriageValid q1CceoCondMarriageValid)
    expectedSat := true }

def q1_dual_code_conditioned_marriage_unsat : SmtQuery :=
  { id := "Q1-UNSAT"
    title := "Dual-code conditioned marriage parity (harmonized patch)"
    canons := "CIC c. 1102 harmonized with CCEO c. 826"
    intVars := []
    boolVars := ["cond_is_future", "cond_fact_exists", "harmonized_bar_all_conditions"]
    formula := .and (.bvar "harmonized_bar_all_conditions")
                    (.not (.iff q1CicHarmonizedValid q1CceoCondMarriageValid))
    expectedSat := false }

def q1Witness : SmtEnv :=
  mkEnv [] [("cond_is_future", false), ("cond_fact_exists", true)]

theorem q1_sat_witness_verified :
    evalFormula q1Witness q1_dual_code_conditioned_marriage_sat.formula = true := by
  decide

theorem q1_unsat_universal :
    ∀ env : SmtEnv,
      evalFormula env q1_dual_code_conditioned_marriage_unsat.formula = false := by
  intro env
  cases h : env.boolVal "harmonized_bar_all_conditions" <;>
  simp [q1_dual_code_conditioned_marriage_unsat, q1CicHarmonizedValid,
        q1CicCondMarriageValid, q1CceoCondMarriageValid, evalFormula, h]

/-! ### Q2: Mid-Trial Criminal Prescription Collapse (`2021 CIC c. 1362 §3` / `2023 CCEO c. 1152 §3`) -/

def q2DomainGuards : SmtFormula :=
  SmtFormula.andAll
    [ SmtFormula.orAll
        [ .eqInt (.var "limit_years") (.lit 3)
        , .eqInt (.var "limit_years") (.lit 7)
        , .eqInt (.var "limit_years") (.lit 20) ]
    , .leInt (.lit 0) (.var "pre_citation_years")
    , .ltInt (.var "pre_citation_years") (.var "limit_years")
    , .leInt (.lit 1) (.var "trial_duration_years")
    ]

/-- Unpatched `c. 1362 §3` / `c. 1152 §3`: 3-year suspension cap causes prescription to
    resume mid-trial once `trial_duration_years > 3`. -/
def q2UnpatchedMidTrialCollapse : SmtFormula :=
  SmtFormula.andAll
    [ q2DomainGuards
    , .ltInt (.lit 3) (.var "trial_duration_years")
    , .geInt (.add (.var "pre_citation_years") (.sub (.var "trial_duration_years") (.lit 3)))
             (.var "limit_years")
    ]

/-- Patched active-litigation tolling: chargeable elapsed time remains frozen at
    `pre_citation_years` throughout active canonical trial (`pre_citation_years ≥ limit_years`
    is impossible once validly cited before prescription). -/
def q2PatchedMidTrialCollapse : SmtFormula :=
  .and q2DomainGuards (.geInt (.var "pre_citation_years") (.var "limit_years"))

def q2_mid_trial_prescription_collapse_sat : SmtQuery :=
  { id := "Q2-SAT"
    title := "Mid-trial criminal prescription collapse under 3-year suspension cap"
    canons := "2021 CIC c. 1362 §3 / 2023 CCEO c. 1152 §3"
    intVars := ["limit_years", "pre_citation_years", "trial_duration_years"]
    boolVars := []
    formula := q2UnpatchedMidTrialCollapse
    expectedSat := true }

def q2_mid_trial_prescription_collapse_unsat : SmtQuery :=
  { id := "Q2-UNSAT"
    title := "Mid-trial criminal prescription collapse prevented by active-litigation tolling"
    canons := "Proposed amendment to CIC c. 1362 §3 / CCEO c. 1152 §3"
    intVars := ["limit_years", "pre_citation_years", "trial_duration_years"]
    boolVars := []
    formula := q2PatchedMidTrialCollapse
    expectedSat := false }

def q2Witness : SmtEnv :=
  mkEnv [("limit_years", 3), ("pre_citation_years", 2), ("trial_duration_years", 4)] []

theorem q2_sat_witness_verified :
    evalFormula q2Witness q2_mid_trial_prescription_collapse_sat.formula = true := by
  decide

theorem q2_unsat_universal :
    ∀ env : SmtEnv,
      evalFormula env q2_mid_trial_prescription_collapse_unsat.formula = false := by
  intro env
  rw [Bool.eq_false_iff]
  intro h
  simp [q2_mid_trial_prescription_collapse_unsat, q2PatchedMidTrialCollapse,
    q2DomainGuards, SmtFormula.andAll, SmtFormula.orAll, SmtFormula.geInt,
    evalFormula, evalInt] at h
  have hlt := of_decide_eq_true h.1.2.2.1
  have hge := of_decide_eq_true h.2
  omega

/-! ### Q3: Lay/Religious Minor-Abuse Pre-Majority Expiry (`2021 CIC c. 1398 §2` / `2023 CCEO c. 1453 §7`) -/

def q3MinorGuard : SmtFormula :=
  .and (.leInt (.lit 0) (.var "victim_age_at_delict"))
       (.ltInt (.var "victim_age_at_delict") (.lit 18))

/-- Unpatched `CIC c. 1398 §2` / `CCEO c. 1453 §7`: 7-year prescription runs from date of
    commission (`expiry_age = victim_age_at_delict + 7`), expiring before victim reaches 18
    whenever `victim_age_at_delict ≤ 10`. -/
def q3UnpatchedPreMajorityExpiry : SmtFormula :=
  SmtFormula.andAll
    [ q3MinorGuard
    , .eqInt (.var "expiry_age") (.add (.var "victim_age_at_delict") (.lit 7))
    , .ltInt (.var "expiry_age") (.lit 18)
    ]

/-- Patched rule: 20-year prescription running from the victim's 18th birthday
    (`expiry_age = 18 + 20 = 38`). -/
def q3PatchedPreMajorityExpiry : SmtFormula :=
  SmtFormula.andAll
    [ q3MinorGuard
    , .eqInt (.var "expiry_age") (.add (.lit 18) (.lit 20))
    , .ltInt (.var "expiry_age") (.lit 18)
    ]

def q3_lay_minor_abuse_pre_majority_sat : SmtQuery :=
  { id := "Q3-SAT"
    title := "Lay/religious minor-abuse action expires while victim is still a minor"
    canons := "2021 CIC c. 1398 §2 (c. 1362 §1 n. 2°) / 2023 CCEO c. 1453 §7 (c. 1152 §2 n. 2°)"
    intVars := ["victim_age_at_delict", "expiry_age"]
    boolVars := []
    formula := q3UnpatchedPreMajorityExpiry
    expectedSat := true }

def q3_lay_minor_abuse_pre_majority_unsat : SmtQuery :=
  { id := "Q3-UNSAT"
    title := "20-year-from-majority patch eliminates pre-adulthood expiry"
    canons := "Proposed harmonization of CIC c. 1398 §2 / CCEO c. 1453 §7 with SST Art. 8 §2"
    intVars := ["victim_age_at_delict", "expiry_age"]
    boolVars := []
    formula := q3PatchedPreMajorityExpiry
    expectedSat := false }

def q3Witness : SmtEnv :=
  mkEnv [("victim_age_at_delict", 10), ("expiry_age", 17)] []

theorem q3_sat_witness_verified :
    evalFormula q3Witness q3_lay_minor_abuse_pre_majority_sat.formula = true := by
  decide

theorem q3_unsat_universal :
    ∀ env : SmtEnv,
      evalFormula env q3_lay_minor_abuse_pre_majority_unsat.formula = false := by
  intro env
  rw [Bool.eq_false_iff]
  intro h
  simp [q3_lay_minor_abuse_pre_majority_unsat, q3PatchedPreMajorityExpiry,
    q3MinorGuard, SmtFormula.andAll, evalFormula, evalInt] at h
  have heq := of_decide_eq_true h.2.1
  have hlt := of_decide_eq_true h.2.2
  omega

/-! ### Q4: Patriarchal Double-`maxSum` Alienation Band (`CCEO c. 1036 §§2, 4` vs. `CIC c. 1292 §2`) -/

def q4CicRequiresHolySee : SmtFormula :=
  .or (.bvar "is_ex_voto_or_precious")
      (.gtInt (.var "asset_value") (.var "max_sum"))

def q4CceoThreshold : SmtIntExpr :=
  .ite (.bvar "within_patriarchal_territory")
       (.mulConst 2 (.var "max_sum"))
       (.var "max_sum")

def q4CceoRequiresHolySee : SmtFormula :=
  .or (.bvar "is_ex_voto_or_precious")
      (.gtInt (.var "asset_value") q4CceoThreshold)

def q4_patriarchal_double_maxsum_band_sat : SmtQuery :=
  { id := "Q4-SAT"
    title := "Autonomous patriarchal alienation band (maxSum, 2*maxSum]"
    canons := "CCEO c. 1036 §2 vs. CIC c. 1292 §2"
    intVars := ["max_sum", "asset_value"]
    boolVars := ["within_patriarchal_territory", "is_ex_voto_or_precious"]
    formula := SmtFormula.andAll
      [ .ltInt (.lit 0) (.var "max_sum")
      , .ltInt (.lit 0) (.var "asset_value")
      , .bvar "within_patriarchal_territory"
      , q4CicRequiresHolySee
      , .not q4CceoRequiresHolySee
      ]
    expectedSat := true }

def q4_patriarchal_double_maxsum_band_unsat : SmtQuery :=
  { id := "Q4-UNSAT"
    title := "Outside patriarchal territory, CCEO c. 1036 §4 converges with CIC c. 1292 §2"
    canons := "CCEO c. 1036 §4 vs. CIC c. 1292 §2"
    intVars := ["max_sum", "asset_value"]
    boolVars := ["within_patriarchal_territory", "is_ex_voto_or_precious"]
    formula := SmtFormula.andAll
      [ .ltInt (.lit 0) (.var "max_sum")
      , .ltInt (.lit 0) (.var "asset_value")
      , .not (.bvar "within_patriarchal_territory")
      , .not (.iff q4CicRequiresHolySee q4CceoRequiresHolySee)
      ]
    expectedSat := false }

def q4Witness : SmtEnv :=
  mkEnv [("max_sum", 1000), ("asset_value", 1500)]
        [("within_patriarchal_territory", true), ("is_ex_voto_or_precious", false)]

theorem q4_sat_witness_verified :
    evalFormula q4Witness q4_patriarchal_double_maxsum_band_sat.formula = true := by
  decide

theorem q4_unsat_universal :
    ∀ env : SmtEnv,
      evalFormula env q4_patriarchal_double_maxsum_band_unsat.formula = false := by
  intro env
  cases hTerr : env.boolVal "within_patriarchal_territory"
  · simp [q4_patriarchal_double_maxsum_band_unsat, q4CicRequiresHolySee,
          q4CceoRequiresHolySee, q4CceoThreshold, SmtFormula.andAll, SmtFormula.gtInt,
          evalFormula, evalInt, hTerr]
    intro _ _; rfl
  · simp [q4_patriarchal_double_maxsum_band_unsat, SmtFormula.andAll, evalFormula, hTerr]

/-! ### Q5: Conclave Age-80 Interregnum Boundary (*Universi Dominici Gregis* Art. 33) -/

/-- `UDG` Art. 33: Elector eligibility depends strictly on not having completed age 80 on the
    day the Apostolic See becomes vacant (`age_at_vacancy < 80`). -/
def q5UdgElectorEligible : SmtFormula :=
  .ltInt (.var "age_at_vacancy") (.lit 80)

def q5_conclave_age80_interregnum_sat : SmtQuery :=
  { id := "Q5-SAT"
    title := "Cardinal aged 79 at vacancy turning 80 before opening remains a valid elector"
    canons := "Universi Dominici Gregis (1996) Art. 33"
    intVars := ["age_at_vacancy", "age_at_conclave_opening"]
    boolVars := []
    formula := SmtFormula.andAll
      [ .leInt (.lit 0) (.var "age_at_vacancy")
      , .leInt (.var "age_at_vacancy") (.var "age_at_conclave_opening")
      , .leInt (.var "age_at_conclave_opening") (.add (.var "age_at_vacancy") (.lit 1))
      , q5UdgElectorEligible
      , .geInt (.var "age_at_conclave_opening") (.lit 80)
      ]
    expectedSat := true }

def q5_conclave_age80_interregnum_unsat : SmtQuery :=
  { id := "Q5-UNSAT"
    title := "No Cardinal aged >= 80 on vacancy day can be a valid Conclave elector"
    canons := "Universi Dominici Gregis (1996) Art. 33"
    intVars := ["age_at_vacancy", "age_at_conclave_opening"]
    boolVars := []
    formula := SmtFormula.andAll
      [ .leInt (.var "age_at_vacancy") (.var "age_at_conclave_opening")
      , .geInt (.var "age_at_vacancy") (.lit 80)
      , q5UdgElectorEligible
      ]
    expectedSat := false }

def q5Witness : SmtEnv :=
  mkEnv [("age_at_vacancy", 79), ("age_at_conclave_opening", 80)] []

theorem q5_sat_witness_verified :
    evalFormula q5Witness q5_conclave_age80_interregnum_sat.formula = true := by
  decide

theorem q5_unsat_universal :
    ∀ env : SmtEnv,
      evalFormula env q5_conclave_age80_interregnum_unsat.formula = false := by
  intro env
  rw [Bool.eq_false_iff]
  intro h
  simp [q5_conclave_age80_interregnum_unsat, q5UdgElectorEligible,
    SmtFormula.andAll, SmtFormula.geInt, evalFormula, evalInt] at h
  have hge := of_decide_eq_true h.2.1
  have hlt := of_decide_eq_true h.2.2
  omega

/-! ### Q6: 2012 DBK *Kirchenaustritt* Dual-Status Paradox × 2009 *Omnium in Mentem* -/

def q6DecreeActive : SmtFormula :=
  .and (.bvar "in_dbk_germany") (.bvar "declared_kirchenaustritt")

def q6CanOrdinarySacraments : SmtFormula :=
  .or (.bvar "in_danger_of_death") (.not q6DecreeActive)

def q6CanDangerOfDeathSacraments : SmtFormula := .tt

def q6BoundByC1117 : SmtFormula := .tt

def q6AutoExcommC1364 : SmtFormula := .bvar "internal_apostasy_intent"

def q6_kirchenaustritt_dual_status_sat : SmtQuery :=
  { id := "Q6-SAT"
    title := "2012 DBK Kirchenaustritt dual-status paradox (barred from sacraments, bound by c. 1117, not excommunicated)"
    canons := "DBK General Decree (Sept 20, 2012) × 2009 Omnium in Mentem (CIC cc. 751, 1117, 1364 §1)"
    intVars := []
    boolVars := ["in_dbk_germany", "declared_kirchenaustritt", "internal_apostasy_intent", "in_danger_of_death"]
    formula := SmtFormula.andAll
      [ q6DecreeActive
      , .not q6CanOrdinarySacraments
      , q6BoundByC1117
      , .not q6AutoExcommC1364
      ]
    expectedSat := true }

def q6_kirchenaustritt_dual_status_unsat : SmtQuery :=
  { id := "Q6-UNSAT"
    title := "Universal inviolability of danger-of-death absolution/Viaticum and c. 1117 canonical form"
    canons := "CIC cc. 921, 976, 1117 × DBK General Decree (Sept 20, 2012)"
    intVars := []
    boolVars := ["in_dbk_germany", "declared_kirchenaustritt", "internal_apostasy_intent", "in_danger_of_death"]
    formula := .and (.bvar "in_danger_of_death")
      (SmtFormula.orAll
        [ .not q6CanOrdinarySacraments
        , .not q6CanDangerOfDeathSacraments
        , .not q6BoundByC1117
        ])
    expectedSat := false }

def q6Witness : SmtEnv :=
  mkEnv []
    [ ("in_dbk_germany", true)
    , ("declared_kirchenaustritt", true)
    , ("internal_apostasy_intent", false)
    , ("in_danger_of_death", false)
    ]

theorem q6_sat_witness_verified :
    evalFormula q6Witness q6_kirchenaustritt_dual_status_sat.formula = true := by
  decide

theorem q6_unsat_universal :
    ∀ env : SmtEnv,
      evalFormula env q6_kirchenaustritt_dual_status_unsat.formula = false := by
  intro env
  cases hDod : env.boolVal "in_danger_of_death" <;>
  simp [q6_kirchenaustritt_dual_status_unsat, q6CanOrdinarySacraments,
        q6CanDangerOfDeathSacraments, q6BoundByC1117, q6DecreeActive,
        SmtFormula.orAll, evalFormula, hDod]

/-! ## Section 5: Master Query Suite & Aggregate Verification Theorems -/

/-- All 12 flagship single-source-of-truth queries (6 SAT witnesses + 6 UNSAT invariants). -/
def allQueries : List SmtQuery :=
  [ q1_dual_code_conditioned_marriage_sat
  , q1_dual_code_conditioned_marriage_unsat
  , q2_mid_trial_prescription_collapse_sat
  , q2_mid_trial_prescription_collapse_unsat
  , q3_lay_minor_abuse_pre_majority_sat
  , q3_lay_minor_abuse_pre_majority_unsat
  , q4_patriarchal_double_maxsum_band_sat
  , q4_patriarchal_double_maxsum_band_unsat
  , q5_conclave_age80_interregnum_sat
  , q5_conclave_age80_interregnum_unsat
  , q6_kirchenaustritt_dual_status_sat
  , q6_kirchenaustritt_dual_status_unsat
  ]

/-- Exact query suite cardinality certificate (6 SAT + 6 UNSAT = 12). -/
theorem allQueries_counts :
    allQueries.length = 12 ∧
    (allQueries.filter (fun q => q.expectedSat)).length = 6 ∧
    (allQueries.filter (fun q => !q.expectedSat)).length = 6 := by
  decide

/-- Every query in `allQueries` compiles to a non-empty SMT-LIB2 script containing
    `(set-logic QF_LIA)` and `(check-sat)`. -/
theorem allQueries_emit_valid_directives :
    ∀ q ∈ allQueries,
      "(set-logic QF_LIA)" ∈ emitSmtLib2Lines q ∧
      "(check-sat)" ∈ emitSmtLib2Lines q := by
  intro q _
  exact ⟨emitSmtLib2Lines_contains_qf_lia q, emitSmtLib2_contains_check_sat q⟩

/-- Combined kernel certificate: all 6 SAT witnesses satisfy their exact emitted ASTs,
    and all 6 UNSAT invariants hold universally across every unbounded `SmtEnv`. -/
theorem all_twelve_queries_kernel_certified :
    (evalFormula q1Witness q1_dual_code_conditioned_marriage_sat.formula = true ∧
     evalFormula q2Witness q2_mid_trial_prescription_collapse_sat.formula = true ∧
     evalFormula q3Witness q3_lay_minor_abuse_pre_majority_sat.formula = true ∧
     evalFormula q4Witness q4_patriarchal_double_maxsum_band_sat.formula = true ∧
     evalFormula q5Witness q5_conclave_age80_interregnum_sat.formula = true ∧
     evalFormula q6Witness q6_kirchenaustritt_dual_status_sat.formula = true) ∧
    (∀ env : SmtEnv,
      evalFormula env q1_dual_code_conditioned_marriage_unsat.formula = false ∧
      evalFormula env q2_mid_trial_prescription_collapse_unsat.formula = false ∧
      evalFormula env q3_lay_minor_abuse_pre_majority_unsat.formula = false ∧
      evalFormula env q4_patriarchal_double_maxsum_band_unsat.formula = false ∧
      evalFormula env q5_conclave_age80_interregnum_unsat.formula = false ∧
      evalFormula env q6_kirchenaustritt_dual_status_unsat.formula = false) :=
  ⟨⟨q1_sat_witness_verified, q2_sat_witness_verified, q3_sat_witness_verified,
    q4_sat_witness_verified, q5_sat_witness_verified, q6_sat_witness_verified⟩,
   fun env =>
    ⟨q1_unsat_universal env, q2_unsat_universal env, q3_unsat_universal env,
     q4_unsat_universal env, q5_unsat_universal env, q6_unsat_universal env⟩⟩

end CanonLaw.SMTExport
