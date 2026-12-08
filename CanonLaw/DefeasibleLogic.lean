import CanonLaw.Basic

/-!
# Defeasible & Default-Logic Canonical Meta-Interpreter (`CanonLaw.DefeasibleLogic`)

A general, verified Catala-style **Defeasible / Default-Logic Meta-Interpreter**
for canonical normative systems, parameterized over arbitrary factual state types `S`
and outcome types `O`. Rather than hard-coding normative priority inside ad-hoc
`if`/`else` chains, rules declare their statutory provenance (`CodeSystem`, `NormTier`,
promulgation year, c. 18 strict-interpretation flag, and explicit overrides) and are
evaluated uniformly under the 1983 *Codex Iuris Canonici*'s own statutory meta-rules:

- **Divine Law Supremacy & Indefeasibility** (cc. 24 §1, 85, 86, 1290): Divine natural
  and divine positive norms are never defeated by any ecclesiastical norm and defeat
  every merely ecclesiastical norm.
- **Authentic Interpretation Precedence** (c. 16 §2): Official Authentic Interpretations
  approved by the Roman Pontiff defeat lower ecclesiastical norms.
- **Explicit Statutory Overrides & Revocations** (cc. 16 §2, 20): Explicit legislative
  exceptions and revocations defeat their named targets (saving divine law).
- **Same-Code *Lex Specialis* & *Lex Posterior*** (c. 20): Within the *same* `CodeSystem`,
  higher normative tiers defeat lower tiers and later promulgations defeat earlier ones
  of equal tier; rules from distinct autonomous codes (CIC 1983 vs. CCEO 1990) never
  automatically defeat each other.
- **Three-Way Canonical Resolution**: Every evaluation returns `.lacuna` (triggering
  Book I c. 19), `.determinate` (unique undefeated conclusion with winning/defeated audit
  trails), or `.conflict` (multiple undefeated rules with disagreeing conclusions).

## Meta-Theoretic Guarantees
All general meta-theorems hold over **arbitrary** rule lists and states, including exact
**permutation invariance (`List.Perm`)** proving that resolved canonical verdicts have
zero sensitivity to rule ordering.

## Concrete Canonical Rule Bases
1. **Book I c. 87 §1 × Book III c. 767 §1** (Lay Homily Dispensation): `.conflict`
   without the May 26, 1987 Authentic Interpretation; `.determinate false` with it.
2. **Book I c. 144 §2 (*Ecclesia supplet*) × Book IV cc. 1111 §1, 1112**: `.determinate true`
   for cleric marriage delegation; `.lacuna` for omitted lay marriage delegation.
3. **Dual-Code CIC 1983 c. 1102 §2 × CCEO 1990 c. 826 + Divine Prior Bond (c. 1085)**:
   `.conflict` across autonomous codes; `.determinate false` once divine natural law fires.
4. **Same-Code *Lex Posterior* (c. 20)**: Jan 23, 2025 DDW Note (`Prot. n. 51/25`)
   defeating the Sept 4, 2024 DLT letter on transferred Holy Days of Obligation.
-/

namespace CanonLaw.DefeasibleLogic

open CanonLaw

/-! ## Section 1: Normative Hierarchy, Defeasible Rules & Canonical Defeat Relation -/

/-- Autonomous legal system / corpus from which a canonical rule originates.
Separating `cic1983` from `cceo1990` ensures that later Eastern norms (1990) do not
automatically abrogate earlier Latin norms (1983) via *lex posterior*. -/
inductive CodeSystem where
  | cic1983
  | cceo1990
  | specialUniversal
  | authenticInterp
  | particularLaw
  deriving DecidableEq, Repr, BEq

/-- Normative rank within the canonical hierarchy (cc. 16 §2, 20, 24 §1, 85–86). -/
inductive NormTier where
  | divineNatural
  | divinePositive
  | authenticInterpretation
  | lexSpecialis
  | universalEcclesiastical
  | particularEcclesiastical
  deriving DecidableEq, Repr, BEq

namespace NormTier

/-- Numeric precedence rank (`particularEcclesiastical = 0` up to `divineNatural = 5`). -/
def rank : NormTier → Nat
  | .particularEcclesiastical => 0
  | .universalEcclesiastical => 1
  | .lexSpecialis => 2
  | .authenticInterpretation => 3
  | .divinePositive => 4
  | .divineNatural => 5

/-- Returns `true` iff the tier represents divine law (natural or positive), which can
never be defeated by any ecclesiastical norm (cc. 24 §1, 85, 86, 1290). -/
def isDivine : NormTier → Bool
  | .divineNatural => true
  | .divinePositive => true
  | .authenticInterpretation => false
  | .lexSpecialis => false
  | .universalEcclesiastical => false
  | .particularEcclesiastical => false

end NormTier

/-- A declarative, defeasible canonical rule over factual state `S` and conclusion type `O`. -/
structure DefeasibleRule (S O : Type) where
  id : String
  canon : String
  code : CodeSystem
  tier : NormTier
  promulgationYear : Nat
  /-- True iff the rule is subject to strict interpretation under c. 18 (penalties,
  rights restrictions, or statutory exceptions). -/
  strictInterpretation : Bool
  /-- Rule identifiers explicitly overridden or revoked by this rule (cc. 16 §2, 20). -/
  explicitOverrides : List String
  /-- Factual trigger predicate determining whether the rule fires in state `s`. -/
  condition : S → Bool
  /-- Normative conclusion asserted when this rule fires and remains undefeated. -/
  conclusion : O

/-- Canonical defeat relation `defeats r1 r2` implementing CIC Book I meta-rules:
1. **Divine Indefeasibility**: No rule ever defeats a divine natural or positive norm.
2. **Divine Supremacy (cc. 24 §1, 85, 86, 1290)**: Any divine norm defeats any
   non-divine ecclesiastical norm.
3. **Explicit Override (cc. 16 §2, 20)**: `r1` defeats `r2` if `r1.id ≠ r2.id` and
   `r2.id` appears in `r1.explicitOverrides`.
4. **Authentic Interpretation Supremacy (c. 16 §2)**: An official Authentic Interpretation
   (`tier = .authenticInterpretation`, `code = .authenticInterp`) defeats non-divine,
   non-authentic-interpretation ecclesiastical norms.
5. **Same-Code *Lex Specialis* & *Lex Posterior* (c. 20)**: When `r1.code == r2.code`,
   a higher `NormTier.rank` defeats a lower one, and within the same tier a strictly later
   `promulgationYear` defeats an earlier norm. -/
def defeats {S O : Type} (r1 r2 : DefeasibleRule S O) : Bool :=
  if r2.tier.isDivine then
    false
  else if r1.tier.isDivine then
    true
  else if r1.id != r2.id && r1.explicitOverrides.contains r2.id then
    true
  else if r1.tier == .authenticInterpretation && r1.code == .authenticInterp &&
      r2.tier != .authenticInterpretation then
    true
  else if r1.code == r2.code then
    decide (r1.tier.rank > r2.tier.rank) ||
      (r1.tier == r2.tier && decide (r1.promulgationYear > r2.promulgationYear))
  else
    false

/-! ## Section 2: Verified Defeasible Meta-Interpreter -/

/-- Rules whose factual condition holds in state `s`. -/
def activeRules {S O : Type} (rules : List (DefeasibleRule S O)) (s : S) :
    List (DefeasibleRule S O) :=
  rules.filter (fun r => r.condition s)

/-- Active rules that are not defeated by any other active rule in state `s`. -/
def undefeatedRules {S O : Type} (rules : List (DefeasibleRule S O)) (s : S) :
    List (DefeasibleRule S O) :=
  let active := activeRules rules s
  active.filter (fun r => !active.any (fun r' => defeats r' r))

/-- Active rules defeated by at least one other active rule in state `s`. -/
def defeatedRules {S O : Type} (rules : List (DefeasibleRule S O)) (s : S) :
    List (DefeasibleRule S O) :=
  let active := activeRules rules s
  active.filter (fun r => active.any (fun r' => defeats r' r))

/-- Full resolution result including rule-ID audit trails. -/
inductive ResolutionResult (O : Type) where
  /-- No undefeated active rule applies — statutory gap triggering Book I c. 19. -/
  | lacuna
  /-- All undefeated active rules agree on a unique outcome `outcome`. -/
  | determinate (outcome : O) (winningRuleIds : List String) (defeatedRuleIds : List String)
  /-- Multiple undefeated active rules assert incompatible conclusions (normative conflict). -/
  | conflict (competingRules : List (String × String × O))
  deriving DecidableEq, Repr, BEq

/-- Order-independent canonical verdict projection of a `ResolutionResult`. -/
inductive VerdictKind (O : Type) where
  | lacuna
  | determinate (outcome : O)
  | conflict
  deriving DecidableEq, Repr, BEq

/-- Extracts the order-independent canonical verdict from a `ResolutionResult`. -/
def ResolutionResult.verdict {O : Type} : ResolutionResult O → VerdictKind O
  | .lacuna => .lacuna
  | .determinate o _ _ => .determinate o
  | .conflict _ => .conflict

/-- General defeasible meta-interpreter over arbitrary state `S` and decidable outcome `O`. -/
def resolveDefeasible {S O : Type} [DecidableEq O]
    (rules : List (DefeasibleRule S O)) (s : S) : ResolutionResult O :=
  let undefeated := undefeatedRules rules s
  let defeated := defeatedRules rules s
  match undefeated with
  | [] => .lacuna
  | r :: rs =>
    if rs.all (fun r' => decide (r'.conclusion = r.conclusion)) then
      .determinate r.conclusion ((r :: rs).map (·.id)) (defeated.map (·.id))
    else
      .conflict ((r :: rs).map (fun r' => (r'.id, r'.canon, r'.conclusion)))

/-! ## Section 3: General Meta-Theorems (Arbitrary Rule Lists & States) -/

/-- No rule ever defeats itself (`defeats` is strictly irreflexive). -/
theorem defeats_irrefl {S O : Type} (r : DefeasibleRule S O) :
    defeats r r = false := by
  unfold defeats
  cases hdiv : r.tier.isDivine
  · have hnotai : (r.tier == .authenticInterpretation && r.code == .authenticInterp &&
        r.tier != .authenticInterpretation) = false := by
      cases r.tier <;> cases r.code <;> rfl
    have hgtRank : ¬ (r.tier.rank > r.tier.rank) := Nat.lt_irrefl _
    have hgtYr : ¬ (r.promulgationYear > r.promulgationYear) := Nat.lt_irrefl _
    simp [hnotai, hgtRank, hgtYr]
  · rfl

/-- **Divine Indefeasibility**: No rule of any kind ever defeats a divine natural or divine
positive norm (cc. 24 §1, 85, 86, 1290). -/
theorem divine_rule_never_defeated {S O : Type} (r1 r2 : DefeasibleRule S O)
    (hdiv : r2.tier.isDivine = true) :
    defeats r1 r2 = false := by
  simp [defeats, hdiv]

/-- **Divine Indefeasibility Against Ecclesiastical Norms**: No non-divine ecclesiastical
rule can ever defeat a divine law rule. -/
theorem divine_rule_never_defeated_by_ecclesiastical {S O : Type} (r1 r2 : DefeasibleRule S O)
    (hdiv2 : r2.tier.isDivine = true) (_hecc1 : r1.tier.isDivine = false) :
    defeats r1 r2 = false :=
  divine_rule_never_defeated r1 r2 hdiv2

/-- **Divine Supremacy (cc. 24 §1, 85, 86)**: Every divine law rule defeats every
merely ecclesiastical rule. -/
theorem divine_rule_defeats_ecclesiastical {S O : Type} (r1 r2 : DefeasibleRule S O)
    (hdiv1 : r1.tier.isDivine = true) (hecc2 : r2.tier.isDivine = false) :
    defeats r1 r2 = true := by
  simp [defeats, hdiv1, hecc2]

/-- **Autonomous Code Separation**: Two non-divine rules from distinct `CodeSystem`s
(e.g., CIC 1983 vs. CCEO 1990), neither being an Authentic Interpretation and without an
explicit override, NEVER automatically defeat each other — regardless of tier or year. -/
theorem cross_code_ecclesiastical_rules_never_auto_defeat {S O : Type}
    (r1 r2 : DefeasibleRule S O)
    (hndiv1 : r1.tier.isDivine = false)
    (hndiv2 : r2.tier.isDivine = false)
    (hnotAI : r1.code ≠ .authenticInterp)
    (hdiffCode : r1.code ≠ r2.code)
    (hnoOver : r1.explicitOverrides.contains r2.id = false) :
    defeats r1 r2 = false := by
  have hcodeAI : (r1.code == .authenticInterp) = false := by
    cases hc : r1.code
    · rfl
    · rfl
    · rfl
    · exact absurd hc hnotAI
    · rfl
  have hcodeEq : (r1.code == r2.code) = false := by
    cases hc1 : r1.code <;> cases hc2 : r2.code <;>
      first | rfl | exact absurd (hc1.trans hc2.symm) hdiffCode
  unfold defeats
  rw [hndiv2, hndiv1, hnoOver, hcodeAI, hcodeEq]
  simp

/-- **Same-Code *Lex Specialis* (c. 20)**: Within the same `CodeSystem`, a higher non-divine
norm tier defeats a lower non-divine norm tier. -/
theorem same_code_lex_specialis {S O : Type} (r1 r2 : DefeasibleRule S O)
    (hndiv2 : r2.tier.isDivine = false)
    (hsame : r1.code = r2.code)
    (hrank : r1.tier.rank > r2.tier.rank) :
    defeats r1 r2 = true := by
  have hcodeEq : (r1.code == r2.code) = true := by
    rw [hsame]
    cases r2.code <;> rfl
  unfold defeats
  simp only [hndiv2, Bool.false_eq_true, ↓reduceIte]
  split
  · rfl
  · split
    · rfl
    · split
      · rfl
      · simp [hrank]

/-- **Same-Code *Lex Posterior* (c. 20)**: Within the same `CodeSystem` and equal non-divine
`NormTier`, a strictly later promulgation year defeats an earlier rule. -/
theorem same_code_lex_posterior {S O : Type} (r1 r2 : DefeasibleRule S O)
    (hndiv2 : r2.tier.isDivine = false)
    (hsameCode : r1.code = r2.code)
    (hsameTier : r1.tier = r2.tier)
    (hlater : r1.promulgationYear > r2.promulgationYear) :
    defeats r1 r2 = true := by
  have hcodeEq : (r1.code == r2.code) = true := by
    rw [hsameCode]
    cases r2.code <;> rfl
  have htierEq : (r1.tier == r2.tier) = true := by
    rw [hsameTier]
    cases r2.tier <;> rfl
  unfold defeats
  simp only [hndiv2, Bool.false_eq_true, ↓reduceIte]
  split
  · rfl
  · split
    · rfl
    · split
      · rfl
      · simp [htierEq, hlater]

/-- **Authentic Interpretation Supremacy (c. 16 §2)**: An official Authentic Interpretation
defeats any non-divine, non-authentic-interpretation ecclesiastical rule. -/
theorem authentic_interpretation_defeats_ecclesiastical {S O : Type}
    (r1 r2 : DefeasibleRule S O)
    (hcode1 : r1.code = .authenticInterp)
    (htier1 : r1.tier = .authenticInterpretation)
    (hndiv2 : r2.tier.isDivine = false)
    (hnotai2 : r2.tier ≠ .authenticInterpretation) :
    defeats r1 r2 = true := by
  have htier2ne : (r2.tier != .authenticInterpretation) = true := by
    cases ht : r2.tier
    · rfl
    · rfl
    · exact absurd ht hnotai2
    · rfl
    · rfl
    · rfl
  unfold defeats
  simp only [hndiv2, Bool.false_eq_true, ↓reduceIte]
  split
  · rfl
  · split
    · rfl
    · have h1 : (r1.tier == .authenticInterpretation) = true := by rw [htier1]; rfl
      have h2 : (r1.code == .authenticInterp) = true := by rw [hcode1]; rfl
      simp [h1, h2, htier2ne]

/-- If no rule fires in state `s`, the meta-interpreter returns `.lacuna` (c. 19). -/
theorem no_active_rules_yields_lacuna {S O : Type} [DecidableEq O]
    (rules : List (DefeasibleRule S O)) (s : S)
    (h : activeRules rules s = []) :
    resolveDefeasible rules s = .lacuna := by
  simp [resolveDefeasible, undefeatedRules, h]

/-- Exact characterization of `.lacuna`: the meta-interpreter returns `.lacuna` iff no
active rule remains undefeated (either no rule fired or all active rules were mutually
defeated). -/
theorem lacuna_iff_no_undefeated_rules {S O : Type} [DecidableEq O]
    (rules : List (DefeasibleRule S O)) (s : S) :
    resolveDefeasible rules s = .lacuna ↔ undefeatedRules rules s = [] := by
  unfold resolveDefeasible
  cases hu : undefeatedRules rules s with
  | nil => simp
  | cons r rs =>
    dsimp only
    split <;> simp

/-- **Determinate Soundness**: Whenever `undefeatedRules rules s` is non-empty and every
undefeated rule agrees on conclusion `v`, the meta-interpreter returns `.determinate v`. -/
theorem unique_outcome_yields_determinate {S O : Type} [DecidableEq O]
    (rules : List (DefeasibleRule S O)) (s : S) (v : O)
    (hne : undefeatedRules rules s ≠ [])
    (hall : ∀ r ∈ undefeatedRules rules s, r.conclusion = v) :
    (resolveDefeasible rules s).verdict = .determinate v := by
  unfold resolveDefeasible
  cases hu : undefeatedRules rules s with
  | nil => exact absurd hu hne
  | cons r rs =>
    dsimp only
    have hr : r.conclusion = v := hall r (by simp [hu])
    have hrs : rs.all (fun r' => decide (r'.conclusion = r.conclusion)) = true := by
      rw [List.all_eq_true]
      intro r' hr'
      have h1 : r'.conclusion = v := hall r' (by simp [hu, hr'])
      exact decide_eq_true (h1.trans hr.symm)
    rw [hrs]
    simp [hr, ResolutionResult.verdict]

/-- **Conflict Soundness**: Whenever two undefeated active rules assert disagreeing
conclusions (`r1.conclusion ≠ r2.conclusion`), the meta-interpreter MUST return `.conflict`. -/
theorem two_undefeated_disagreeing_rules_yield_conflict {S O : Type} [DecidableEq O]
    (rules : List (DefeasibleRule S O)) (s : S)
    (r1 r2 : DefeasibleRule S O)
    (h1 : r1 ∈ undefeatedRules rules s)
    (h2 : r2 ∈ undefeatedRules rules s)
    (hne : r1.conclusion ≠ r2.conclusion) :
    (resolveDefeasible rules s).verdict = .conflict := by
  unfold resolveDefeasible
  cases hu : undefeatedRules rules s with
  | nil =>
    rw [hu] at h1
    cases h1
  | cons r rs =>
    dsimp only
    have hnotall : rs.all (fun r' => decide (r'.conclusion = r.conclusion)) = false := by
      cases hall : rs.all (fun r' => decide (r'.conclusion = r.conclusion))
      · rfl
      · exfalso
        have hforall : ∀ r' ∈ rs, r'.conclusion = r.conclusion := by
          intro r' hr'
          exact of_decide_eq_true (List.all_eq_true.mp hall r' hr')
        rw [hu] at h1 h2
        have eq1 : r1.conclusion = r.conclusion := by
          cases List.mem_cons.mp h1 with
          | inl h => exact congrArg DefeasibleRule.conclusion h
          | inr h => exact hforall r1 h
        have eq2 : r2.conclusion = r.conclusion := by
          cases List.mem_cons.mp h2 with
          | inl h => exact congrArg DefeasibleRule.conclusion h
          | inr h => exact hforall r2 h
        exact hne (eq1.trans eq2.symm)
    simp [hnotall, ResolutionResult.verdict]

/-- **Active Divine Rule Persistence**: Any firing divine law rule ALWAYS survives in
`undefeatedRules`, regardless of how many ecclesiastical rules are present. -/
theorem active_divine_rule_always_undefeated {S O : Type}
    (rules : List (DefeasibleRule S O)) (s : S) (r : DefeasibleRule S O)
    (hact : r ∈ activeRules rules s)
    (hdiv : r.tier.isDivine = true) :
    r ∈ undefeatedRules rules s := by
  unfold undefeatedRules
  rw [List.mem_filter]
  refine ⟨hact, ?_⟩
  simp only [Bool.not_eq_true']
  cases hany : (activeRules rules s).any (fun r' => defeats r' r)
  · rfl
  · exfalso
    rcases List.any_eq_true.mp hany with ⟨r', _, hdef⟩
    rw [divine_rule_never_defeated r' r hdiv] at hdef
    cases hdef

/-- **Divine Law Dominance Theorem**: If a divine rule `rd` fires in state `s` and every
other firing rule is ecclesiastical (`!r.tier.isDivine`), then the meta-interpreter
necessarily resolves to `.determinate rd.conclusion`. -/
theorem unique_divine_rule_overrides_all_ecclesiastical {S O : Type} [DecidableEq O]
    (rules : List (DefeasibleRule S O)) (s : S) (rd : DefeasibleRule S O)
    (hact : rd ∈ activeRules rules s)
    (hdiv : rd.tier.isDivine = true)
    (hothers : ∀ r ∈ activeRules rules s, r.tier.isDivine = true → r.conclusion = rd.conclusion) :
    (resolveDefeasible rules s).verdict = .determinate rd.conclusion := by
  have hund : rd ∈ undefeatedRules rules s :=
    active_divine_rule_always_undefeated rules s rd hact hdiv
  apply unique_outcome_yields_determinate rules s rd.conclusion
  · intro hempty
    rw [hempty] at hund
    cases hund
  · intro r hr
    unfold undefeatedRules at hr
    rw [List.mem_filter] at hr
    rcases hr with ⟨hrAct, hrNotDef⟩
    cases hrDiv : r.tier.isDivine
    · exfalso
      simp only [Bool.not_eq_true'] at hrNotDef
      have htrue : (activeRules rules s).any (fun r' => defeats r' r) = true :=
        List.any_eq_true.mpr ⟨rd, hact, divine_rule_defeats_ecclesiastical rd r hdiv hrDiv⟩
      rw [htrue] at hrNotDef
      cases hrNotDef
    · exact hothers r hrAct hrDiv

/-! ### Exact Order / Permutation Invariance (`List.Perm`) -/

private theorem list_any_perm {α : Type} {l1 l2 : List α} (h : l1.Perm l2) (p : α → Bool) :
    l1.any p = l2.any p := by
  apply Bool.eq_iff_iff.mpr
  simp only [List.any_eq_true]
  constructor
  · rintro ⟨x, hx, hp⟩
    exact ⟨x, h.subset hx, hp⟩
  · rintro ⟨x, hx, hp⟩
    exact ⟨x, h.symm.subset hx, hp⟩

/-- Active rule lists are permutation-equivalent under any reordering of input rules. -/
theorem activeRules_perm {S O : Type} {rules1 rules2 : List (DefeasibleRule S O)}
    (hperm : rules1.Perm rules2) (s : S) :
    (activeRules rules1 s).Perm (activeRules rules2 s) := by
  unfold activeRules
  exact hperm.filter _

/-- Undefeated rule lists are permutation-equivalent under any reordering of input rules. -/
theorem undefeatedRules_perm {S O : Type} {rules1 rules2 : List (DefeasibleRule S O)}
    (hperm : rules1.Perm rules2) (s : S) :
    (undefeatedRules rules1 s).Perm (undefeatedRules rules2 s) := by
  have hact : (activeRules rules1 s).Perm (activeRules rules2 s) := activeRules_perm hperm s
  have hpred : (fun r => !(activeRules rules1 s).any (fun r' => defeats r' r)) =
      (fun r => !(activeRules rules2 s).any (fun r' => defeats r' r)) := by
    funext r
    rw [list_any_perm hact]
  unfold undefeatedRules
  dsimp only
  rw [hpred]
  exact hact.filter _

/-- Exact membership invariance of `undefeatedRules` under arbitrary rule permutation. -/
theorem undefeated_mem_iff_perm {S O : Type} {rules1 rules2 : List (DefeasibleRule S O)}
    (hperm : rules1.Perm rules2) (s : S) (r : DefeasibleRule S O) :
    r ∈ undefeatedRules rules1 s ↔ r ∈ undefeatedRules rules2 s :=
  (undefeatedRules_perm hperm s).mem_iff

/-- Defeated rule lists are permutation-equivalent under any reordering of input rules. -/
theorem defeatedRules_perm {S O : Type} {rules1 rules2 : List (DefeasibleRule S O)}
    (hperm : rules1.Perm rules2) (s : S) :
    (defeatedRules rules1 s).Perm (defeatedRules rules2 s) := by
  have hact : (activeRules rules1 s).Perm (activeRules rules2 s) := activeRules_perm hperm s
  have hpred : (fun r => (activeRules rules1 s).any (fun r' => defeats r' r)) =
      (fun r => (activeRules rules2 s).any (fun r' => defeats r' r)) := by
    funext r
    exact list_any_perm hact _
  unfold defeatedRules
  dsimp only
  rw [hpred]
  exact hact.filter _

/-- **Order / Permutation Invariance Theorem**: Reordering any canonical rule base
arbitrarily (`rules1.Perm rules2`) NEVER alters the resolved canonical verdict
(`.lacuna`, `.determinate v`, or `.conflict`), proving complete absence of `if`/`else`
ordering bias. -/
theorem resolveDefeasible_verdict_perm {S O : Type} [DecidableEq O]
    {rules1 rules2 : List (DefeasibleRule S O)} (hperm : rules1.Perm rules2) (s : S) :
    (resolveDefeasible rules1 s).verdict = (resolveDefeasible rules2 s).verdict := by
  have hpu : (undefeatedRules rules1 s).Perm (undefeatedRules rules2 s) :=
    undefeatedRules_perm hperm s
  unfold resolveDefeasible
  cases hu1 : undefeatedRules rules1 s with
  | nil =>
    rw [hu1] at hpu
    have hu2 : undefeatedRules rules2 s = [] := hpu.nil_eq.symm
    rw [hu2]
  | cons r1 rs1 =>
    cases hu2 : undefeatedRules rules2 s with
    | nil =>
      rw [hu1, hu2] at hpu
      have hcontra := hpu.symm.nil_eq
      cases hcontra
    | cons r2 rs2 =>
      rw [hu1, hu2] at hpu
      dsimp only
      cases hall1 : rs1.all (fun r' => decide (r'.conclusion = r1.conclusion)) with
      | true =>
        have hforall1 : ∀ r' ∈ r1 :: rs1, r'.conclusion = r1.conclusion := by
          intro r' hr'
          cases List.mem_cons.mp hr' with
          | inl heq => exact congrArg DefeasibleRule.conclusion heq
          | inr hmem => exact of_decide_eq_true (List.all_eq_true.mp hall1 r' hmem)
        have hr2eq : r2.conclusion = r1.conclusion :=
          hforall1 r2 (hpu.symm.subset (by simp))
        have hall2 : rs2.all (fun r' => decide (r'.conclusion = r2.conclusion)) = true := by
          rw [List.all_eq_true]
          intro r' hr'
          have h1 : r'.conclusion = r1.conclusion :=
            hforall1 r' (hpu.symm.subset (List.mem_cons_of_mem r2 hr'))
          exact decide_eq_true (h1.trans hr2eq.symm)
        rw [hall2]
        simp [hr2eq, ResolutionResult.verdict]
      | false =>
        have hall2 : rs2.all (fun r' => decide (r'.conclusion = r2.conclusion)) = false := by
          cases hc2 : rs2.all (fun r' => decide (r'.conclusion = r2.conclusion))
          · rfl
          · exfalso
            have hforall2 : ∀ r' ∈ r2 :: rs2, r'.conclusion = r2.conclusion := by
              intro r' hr'
              cases List.mem_cons.mp hr' with
              | inl heq => exact congrArg DefeasibleRule.conclusion heq
              | inr hmem => exact of_decide_eq_true (List.all_eq_true.mp hc2 r' hmem)
            have hr1eq : r1.conclusion = r2.conclusion :=
              hforall2 r1 (hpu.subset (by simp))
            have htrue1 : rs1.all (fun r' => decide (r'.conclusion = r1.conclusion)) = true := by
              rw [List.all_eq_true]
              intro r' hr'
              have h2 : r'.conclusion = r2.conclusion :=
                hforall2 r' (hpu.subset (List.mem_cons_of_mem r1 hr'))
              exact decide_eq_true (h2.trans hr1eq.symm)
            rw [htrue1] at hall1
            cases hall1
        simp [hall2, ResolutionResult.verdict]

/-- **Conflict Resolution by Higher-Priority Override**: Given two active disagreeing rules
`r1`, `r2` in `s`, adding a third active rule `rOver` that defeats both `r1` and `r2`
(and is defeated by neither) cleanly resolves the conflict to `.determinate rOver.conclusion`. -/
theorem explicit_override_resolves_conflict {S O : Type} [DecidableEq O]
    (r1 r2 rOver : DefeasibleRule S O) (s : S)
    (hact1 : r1.condition s = true)
    (hact2 : r2.condition s = true)
    (hactO : rOver.condition s = true)
    (hdef1 : defeats rOver r1 = true)
    (hdef2 : defeats rOver r2 = true)
    (hndef1 : defeats r1 rOver = false)
    (hndef2 : defeats r2 rOver = false) :
    (resolveDefeasible [r1, r2, rOver] s).verdict = .determinate rOver.conclusion := by
  have hirr : defeats rOver rOver = false := defeats_irrefl rOver
  have hund : undefeatedRules [r1, r2, rOver] s = [rOver] := by
    simp [undefeatedRules, activeRules, hact1, hact2, hactO, hdef1, hdef2, hndef1, hndef2, hirr]
  simp [resolveDefeasible, hund, ResolutionResult.verdict]

/-! ## Section 4: Four Concrete Canonical Rule Bases Exercising the Meta-Interpreter -/

/-! ### Rule Base 1: Lay Homily Dispensation (c. 87 §1 × c. 767 §1 + May 26, 1987 AI) -/

/-- Factual state for evaluating a Diocesan Bishop's attempt to dispense c. 767 §1 under c. 87 §1. -/
structure HomilyDispensationState where
  bishopAttemptsDispensation : Bool
  preacherIsLayperson : Bool
  deriving DecidableEq, Repr, BEq

/-- Book I c. 87 §1: A Diocesan Bishop can dispense universal disciplinary laws for spiritual good. -/
def rule_c87_1_bishopDispensation : DefeasibleRule HomilyDispensationState Bool where
  id := "cic_c87_1"
  canon := "c. 87 §1"
  code := .cic1983
  tier := .universalEcclesiastical
  promulgationYear := 1983
  strictInterpretation := false
  explicitOverrides := []
  condition := fun s => s.bishopAttemptsDispensation && s.preacherIsLayperson
  conclusion := true

/-- Book III c. 767 §1: Among forms of preaching, the homily is reserved to a priest or deacon. -/
def rule_c767_1_homilyReserved : DefeasibleRule HomilyDispensationState Bool where
  id := "cic_c767_1"
  canon := "c. 767 §1"
  code := .cic1983
  tier := .universalEcclesiastical
  promulgationYear := 1983
  strictInterpretation := true
  explicitOverrides := []
  condition := fun s => s.preacherIsLayperson
  conclusion := false

/-- May 26, 1987 Authentic Interpretation (*AAS* 79 [1987] 1249): A Diocesan Bishop cannot
dispense from c. 767 §1 to allow a layperson to preach the homily at Mass. -/
def rule_ai1987_c767_noDispensation : DefeasibleRule HomilyDispensationState Bool where
  id := "ai_1987_c767"
  canon := "AI May 26, 1987 (AAS 79, 1249)"
  code := .authenticInterp
  tier := .authenticInterpretation
  promulgationYear := 1987
  strictInterpretation := false
  explicitOverrides := ["cic_c87_1"]
  condition := fun s => s.bishopAttemptsDispensation && s.preacherIsLayperson
  conclusion := false

/-- **Rule Base 1A**: Without the 1987 Authentic Interpretation, Book I c. 87 §1 and
Book III c. 767 §1 produce a genuine `.conflict` in the defeasible meta-interpreter. -/
theorem homily_without_1987_ai_yields_conflict :
    resolveDefeasible [rule_c87_1_bishopDispensation, rule_c767_1_homilyReserved]
      ⟨true, true⟩ =
    .conflict [("cic_c87_1", "c. 87 §1", true), ("cic_c767_1", "c. 767 §1", false)] := by
  decide

/-- **Rule Base 1B**: Adding the May 26, 1987 Authentic Interpretation mechanically resolves
the conflict to `.determinate false`, defeating both lower 1983 rules. -/
theorem homily_with_1987_ai_resolves_determinate_false :
    resolveDefeasible
      [rule_c87_1_bishopDispensation, rule_c767_1_homilyReserved, rule_ai1987_c767_noDispensation]
      ⟨true, true⟩ =
    .determinate false ["ai_1987_c767"] ["cic_c87_1", "cic_c767_1"] := by
  decide

/-! ### Rule Base 2: *Ecclesia Supplet* (Book I c. 144 §2 × Book IV cc. 1111 §1, 1112) -/

/-- Sacramental or marital faculty evaluated under literal c. 144 §2. -/
inductive SuppliedFacultyCase where
  | confirmationC882
  | penanceC966
  | clericMarriageC1111
  | layMarriageC1112
  deriving DecidableEq, Repr, BEq

/-- State for evaluating literal Book I c. 144 §2 supplied faculties. -/
structure EcclesiaSuppletState where
  facultyCase : SuppliedFacultyCase
  hasCommonErrorOrProbableDoubt : Bool
  deriving DecidableEq, Repr, BEq

def rule_c144_2_confirmation : DefeasibleRule EcclesiaSuppletState Bool where
  id := "cic_c144_2_c882"
  canon := "c. 144 §2 (cc. 882–883)"
  code := .cic1983
  tier := .universalEcclesiastical
  promulgationYear := 1983
  strictInterpretation := false
  explicitOverrides := []
  condition := fun s => s.hasCommonErrorOrProbableDoubt && s.facultyCase == .confirmationC882
  conclusion := true

def rule_c144_2_penance : DefeasibleRule EcclesiaSuppletState Bool where
  id := "cic_c144_2_c966"
  canon := "c. 144 §2 (c. 966)"
  code := .cic1983
  tier := .universalEcclesiastical
  promulgationYear := 1983
  strictInterpretation := false
  explicitOverrides := []
  condition := fun s => s.hasCommonErrorOrProbableDoubt && s.facultyCase == .penanceC966
  conclusion := true

def rule_c144_2_clericMarriage : DefeasibleRule EcclesiaSuppletState Bool where
  id := "cic_c144_2_c1111"
  canon := "c. 144 §2 (c. 1111 §1)"
  code := .cic1983
  tier := .universalEcclesiastical
  promulgationYear := 1983
  strictInterpretation := false
  explicitOverrides := []
  condition := fun s => s.hasCommonErrorOrProbableDoubt && s.facultyCase == .clericMarriageC1111
  conclusion := true

/-- Complete literal rule base of c. 144 §2 (omitting c. 1112 lay delegation). -/
def ecclesiaSuppletRuleBase : List (DefeasibleRule EcclesiaSuppletState Bool) :=
  [rule_c144_2_confirmation, rule_c144_2_penance, rule_c144_2_clericMarriage]

/-- **Rule Base 2A**: Cleric marriage delegation (c. 1111 §1) under common error resolves
determinately to `.determinate true`. -/
theorem ecclesia_supplet_cleric_marriage_determinate_true :
    resolveDefeasible ecclesiaSuppletRuleBase ⟨.clericMarriageC1111, true⟩ =
    .determinate true ["cic_c144_2_c1111"] [] := by
  decide

/-- **Rule Base 2B**: Delegated lay marriage witness (c. 1112) under common error
mechanically returns `.lacuna`, detecting the literal c. 144 §2 omission without ad-hoc logic. -/
theorem ecclesia_supplet_lay_marriage_yields_lacuna :
    resolveDefeasible ecclesiaSuppletRuleBase ⟨.layMarriageC1112, true⟩ = .lacuna := by
  decide

/-! ### Rule Base 3: Dual-Code Conditioned Marriage (CIC c. 1102 §2 × CCEO c. 826 + Divine c. 1085) -/

/-- State for evaluating a marriage contracted under a past or present condition across
CIC 1983 and CCEO 1990, optionally with a divine-law prior bond impediment (c. 1085). -/
structure ConditionedMarriageState where
  hasPastOrPresentCondition : Bool
  conditionFulfilled : Bool
  hasPriorValidBond : Bool
  deriving DecidableEq, Repr, BEq

/-- CIC 1983 c. 1102 §2: A marriage entered into with a past or present condition is valid
if that which is the subject of the condition exists. -/
def rule_cic_c1102_2_pastConditionValid : DefeasibleRule ConditionedMarriageState Bool where
  id := "cic_c1102_2"
  canon := "CIC c. 1102 §2"
  code := .cic1983
  tier := .universalEcclesiastical
  promulgationYear := 1983
  strictInterpretation := false
  explicitOverrides := []
  condition := fun s => s.hasPastOrPresentCondition && s.conditionFulfilled
  conclusion := true

/-- CCEO 1990 c. 826: A marriage based on ANY condition (past, present, or future) cannot
be validly celebrated in the Eastern Catholic Churches. -/
def rule_cceo_c826_anyConditionInvalid : DefeasibleRule ConditionedMarriageState Bool where
  id := "cceo_c826"
  canon := "CCEO c. 826"
  code := .cceo1990
  tier := .universalEcclesiastical
  promulgationYear := 1990
  strictInterpretation := true
  explicitOverrides := []
  condition := fun s => s.hasPastOrPresentCondition
  conclusion := false

/-- Divine natural law prior valid marriage bond (*ligamen*, CIC c. 1085 / CCEO c. 802). -/
def rule_divine_c1085_priorBondInvalid : DefeasibleRule ConditionedMarriageState Bool where
  id := "divine_c1085"
  canon := "CIC c. 1085 / CCEO c. 802 (Divine Law)"
  code := .cic1983
  tier := .divineNatural
  promulgationYear := 1983
  strictInterpretation := false
  explicitOverrides := []
  condition := fun s => s.hasPriorValidBond
  conclusion := false

/-- **Rule Base 3A**: Across CIC 1983 (1983) and CCEO 1990 (1990), neither code defeats the
other despite CCEO's later promulgation year: a fulfilled past condition yields `.conflict`. -/
theorem dual_code_conditioned_marriage_yields_conflict :
    resolveDefeasible
      [rule_cic_c1102_2_pastConditionValid, rule_cceo_c826_anyConditionInvalid,
       rule_divine_c1085_priorBondInvalid]
      ⟨true, true, false⟩ =
    .conflict [("cic_c1102_2", "CIC c. 1102 §2", true), ("cceo_c826", "CCEO c. 826", false)] := by
  decide

/-- **Rule Base 3B**: Once a divine-law prior bond (c. 1085) is present, divine supremacy
defeats BOTH ecclesiastical rules (CIC and CCEO), resolving determinately to `.determinate false`. -/
theorem divine_prior_bond_overrides_both_codes :
    resolveDefeasible
      [rule_cic_c1102_2_pastConditionValid, rule_cceo_c826_anyConditionInvalid,
       rule_divine_c1085_priorBondInvalid]
      ⟨true, true, true⟩ =
    .determinate false ["divine_c1085"] ["cic_c1102_2", "cceo_c826"] := by
  decide

/-! ### Rule Base 4: *Lex Posterior* (c. 20) on Transferred Holy Days (2024 DLT × 2025 DDW Note 51/25) -/

/-- State for evaluating whether the canonical obligation to attend Mass transfers when a
Holy Day of Obligation coincides with a higher-ranking Sunday and its liturgical feast is
transferred to Monday (e.g., Immaculate Conception, Dec 8 → Monday Dec 9, 2024). -/
structure TransferredFeastState where
  coincidesWithHigherSunday : Bool
  feastTransferredToWeekday : Bool
  deriving DecidableEq, Repr, BEq

/-- September 4, 2024 letter of the Dicastery for Legislative Texts: obligation transfers
with the transferred solemnity to Monday. -/
def rule_dlt_2024_obligationTransfers : DefeasibleRule TransferredFeastState Bool where
  id := "dlt_2024_sept4"
  canon := "DLT Letter Sept 4, 2024"
  code := .specialUniversal
  tier := .lexSpecialis
  promulgationYear := 2024
  strictInterpretation := false
  explicitOverrides := []
  condition := fun s => s.coincidesWithHigherSunday && s.feastTransferredToWeekday
  conclusion := true

/-- January 23, 2025 Note of the Dicastery for Divine Worship and the Discipline of the
Sacraments (`Prot. n. 51/25`, after consultation with DLT): in the event of an occasional
transfer of a Holy Day of Obligation, the obligation to attend Mass does NOT transfer. -/
def rule_ddw_2025_note51_25_noTransfer : DefeasibleRule TransferredFeastState Bool where
  id := "ddw_2025_prot_51_25"
  canon := "DDW Note Jan 23, 2025 (Prot. n. 51/25)"
  code := .specialUniversal
  tier := .lexSpecialis
  promulgationYear := 2025
  strictInterpretation := false
  explicitOverrides := []
  condition := fun s => s.coincidesWithHigherSunday && s.feastTransferredToWeekday
  conclusion := false

/-- **Rule Base 4A**: Under the Sept 4, 2024 DLT letter alone, the transferred feast yields
`.determinate true`. -/
theorem transferred_feast_2024_dlt_alone_true :
    resolveDefeasible [rule_dlt_2024_obligationTransfers] ⟨true, true⟩ =
    .determinate true ["dlt_2024_sept4"] [] := by
  decide

/-- **Rule Base 4B (c. 20 *Lex Posterior*)**: With both the 2024 DLT letter and the Jan 23,
2025 DDW Note (`Prot. n. 51/25`) present, pure same-code *lex posterior* (`2025 > 2024`)
resolves determinately to `.determinate false` — identically in both rule orders. -/
theorem transferred_feast_2025_ddw_overrides_by_lex_posterior :
    resolveDefeasible
      [rule_dlt_2024_obligationTransfers, rule_ddw_2025_note51_25_noTransfer] ⟨true, true⟩ =
      .determinate false ["ddw_2025_prot_51_25"] ["dlt_2024_sept4"] ∧
    resolveDefeasible
      [rule_ddw_2025_note51_25_noTransfer, rule_dlt_2024_obligationTransfers] ⟨true, true⟩ =
      .determinate false ["ddw_2025_prot_51_25"] ["dlt_2024_sept4"] := by
  decide

end CanonLaw.DefeasibleLogic
