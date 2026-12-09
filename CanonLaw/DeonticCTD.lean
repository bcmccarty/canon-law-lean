import CanonLaw.Basic

/-!
# Dyadic Deontic Logic & Contrary-to-Duty Canonical Obligations (`CanonLaw.DeonticCTD`)

Preference-based **Dyadic Deontic Logic** (*DDL*, following Hansson 1969, Åqvist 1984,
Carmo & Jones 2002, and Benzmüller & Parent's LogiKEy methodology) formalized in pure
Lean 4 and applied to **Chisholm's Contrary-to-Duty (CTD) Paradox** and **five real
contrary-to-duty obligation chains** in the 1983 *Codex Iuris Canonici* (incorporating
2019 *Communis Vita* and 2021 *Pascite Gregem Dei*).

## Formal Structure
1. **Preference-Based Dyadic Semantics (Section 1):**
   - `PreferenceModel W` pairs a finite world list `worlds : List W` with an ideality rank
     `ideality : W → Nat` (automatically transitive, total, and well-founded, guaranteeing
     Hansson's Limit Assumption on every satisfiable condition).
   - Defines `bestWorlds`, dyadic obligation `dyadicO` ($O(B \mid A)$), decidable evaluator
     `dyadicOBool` with exact reflection theorem `dyadicOBool_iff`, dyadic prohibition
     `dyadicF` ($F(B \mid A) \equiv O(\neg B \mid A)$), and dyadic permission `dyadicP`
     with constructive deontic duality (`dyadicP_iff_not_dyadicF`).
2. **General Dyadic Deontic Meta-Theory (Section 2):**
   - Proves over **arbitrary** `PreferenceModel W`: deontic consistency (`dyadicO_consistent`),
     obligation-implies-permission (`dyadicO_implies_dyadicP`), aggregation (`dyadicO_conjunction`),
     consequent monotonicity (`dyadicO_monotone_consequent`), reflexivity (`dyadicO_reflexive`),
     **Cautious Monotony** (`dyadicO_cautious_monotony`), extensionality, and explicit blocking
     of antecedent strengthening and factual detachment (`dyadicO_factual_detachment_blocked`).
3. **Chisholm's Paradox Benchmark (Section 3):**
   - Proves `chisholm_monadic_sdl_explodes`: the four Chisholm clauses derive `False` in
     monadic Standard Deontic Logic (`MonadicSDL`).
   - Proves `chisholm_dyadic_consistent` and `dyadic_no_deontic_explosion`: all four dyadic
     Chisholm clauses hold simultaneously in a 4-world `PreferenceModel` with zero
     contradiction.
4. **Five Canonical Contrary-to-Duty Chains (Section 4):**
   - **CTD 1** — Reserved Censure Danger-of-Death Remission & 1-Month Recourse (`cc. 976, 1357 §3`).
   - **CTD 2** — Unpermitted Civilly Valid Alienation & Restitutory Duty (`cc. 1291–1292, 1296, 128`).
   - **CTD 3** — Violation of Sacred Place & Mandatory Penitential Repair (`c. 1211`).
   - **CTD 4** — Invalid Marriage & Duty to Convalidate or Separate (`cc. 1073, 1156–1165`).
   - **CTD 5** — Religious Illegitimate Absence & Mandatory Pastoral Search
     (`c. 665 §2` × 2019 *Communis Vita* `c. 694 §1 n. 3°`).
-/

namespace CanonLaw.DeonticCTD

open CanonLaw

/-! ## Section 1: Preference-Based Dyadic Deontic Semantics -/

/-- A finite preference-based dyadic deontic model over worlds of type `W`, ranked by
`ideality : W → Nat` (higher numeric value denotes a strictly more ideal world). Because
`worlds` is finite and `Nat` is well-ordered, Hansson's Limit Assumption holds
automatically on every non-empty condition set. -/
structure PreferenceModel (W : Type) where
  worlds : List W
  ideality : W → Nat

/-- All worlds in `m` satisfying condition `cond`. -/
def condWorlds {W : Type} (m : PreferenceModel W) (cond : W → Bool) : List W :=
  m.worlds.filter cond

/-- Maximum ideality rank across a list of worlds (`0` for the empty list). -/
def maxIdealityAux {W : Type} (rank : W → Nat) : List W → Nat
  | [] => 0
  | w :: ws => max (rank w) (maxIdealityAux rank ws)

/-- The maximally ideal (`ideality`-maximizing) worlds in `m` satisfying condition `cond`
(Hansson's $\max_\ge(\llbracket \text{cond} \rrbracket)$). -/
def bestWorlds {W : Type} (m : PreferenceModel W) (cond : W → Bool) : List W :=
  let cs := condWorlds m cond
  let mx := maxIdealityAux m.ideality cs
  cs.filter (fun w => decide (m.ideality w = mx))

/-- **Dyadic Obligation** $O(\text{oblig} \mid \text{cond})$: there exists at least one
best `cond`-world, and every best `cond`-world satisfies `oblig`. -/
def dyadicO {W : Type} (m : PreferenceModel W) (cond oblig : W → Bool) : Prop :=
  bestWorlds m cond ≠ [] ∧ ∀ w ∈ bestWorlds m cond, oblig w = true

/-- Computable Boolean decision procedure for dyadic obligation $O(\text{oblig} \mid \text{cond})$. -/
def dyadicOBool {W : Type} (m : PreferenceModel W) (cond oblig : W → Bool) : Bool :=
  let bs := bestWorlds m cond
  !bs.isEmpty && bs.all oblig

/-- **Dyadic Prohibition** $F(\text{act} \mid \text{cond}) \equiv O(\neg \text{act} \mid \text{cond})$. -/
def dyadicF {W : Type} (m : PreferenceModel W) (cond act : W → Bool) : Prop :=
  dyadicO m cond (fun w => !act w)

/-- **Dyadic Permission** $P(\text{act} \mid \text{cond})$: some best `cond`-world realizes `act`. -/
def dyadicP {W : Type} (m : PreferenceModel W) (cond act : W → Bool) : Prop :=
  ∃ w ∈ bestWorlds m cond, act w = true

/-- Computable Boolean decision procedure for dyadic prohibition $F(\text{act} \mid \text{cond})$. -/
def dyadicFBool {W : Type} (m : PreferenceModel W) (cond act : W → Bool) : Bool :=
  dyadicOBool m cond (fun w => !act w)

/-- Computable Boolean decision procedure for dyadic permission $P(\text{act} \mid \text{cond})$. -/
def dyadicPBool {W : Type} (m : PreferenceModel W) (cond act : W → Bool) : Bool :=
  (bestWorlds m cond).any act

/-- The universal tautology condition $\top$. -/
def topCond {W : Type} : W → Bool := fun _ => true

/-! ### Foundational Semantics Lemmas (Limit Assumption, Maximality & Reflection) -/

theorem maxIdealityAux_ge_mem {W : Type} (rank : W → Nat) :
    ∀ (l : List W) (w : W), w ∈ l → rank w ≤ maxIdealityAux rank l
  | [], _, h => by cases h
  | x :: xs, w, h => by
    simp only [List.mem_cons] at h
    unfold maxIdealityAux
    cases h with
    | inl hEq =>
      subst hEq
      exact Nat.le_max_left _ _
    | inr hMem =>
      exact Nat.le_trans (maxIdealityAux_ge_mem rank xs w hMem) (Nat.le_max_right _ _)

theorem exists_mem_maxIdealityAux {W : Type} (rank : W → Nat) :
    ∀ (l : List W), l ≠ [] → ∃ w ∈ l, rank w = maxIdealityAux rank l
  | [], h => absurd rfl h
  | [x], _ => ⟨x, by simp, by simp [maxIdealityAux]⟩
  | x :: y :: rest, _ => by
    have hne : y :: rest ≠ [] := by simp
    rcases exists_mem_maxIdealityAux rank (y :: rest) hne with ⟨w, hwMem, hwRank⟩
    unfold maxIdealityAux
    by_cases hle : rank x ≤ maxIdealityAux rank (y :: rest)
    · refine ⟨w, List.mem_cons_of_mem x hwMem, ?_⟩
      rw [hwRank, Nat.max_eq_right hle]
    · refine ⟨x, List.mem_cons_self, ?_⟩
      have hge : maxIdealityAux rank (y :: rest) ≤ rank x := by omega
      rw [Nat.max_eq_left hge]

/-- **Limit Assumption**: For every finite `PreferenceModel`, `bestWorlds m cond` is
non-empty iff `condWorlds m cond` is non-empty. -/
theorem bestWorlds_nonempty_iff {W : Type} (m : PreferenceModel W) (cond : W → Bool) :
    bestWorlds m cond ≠ [] ↔ condWorlds m cond ≠ [] := by
  constructor
  · intro hne hempty
    apply hne
    unfold bestWorlds
    rw [hempty]
    rfl
  · intro hne
    rcases exists_mem_maxIdealityAux m.ideality (condWorlds m cond) hne with ⟨w, hwMem, hwMax⟩
    intro hempty
    have hmem : w ∈ bestWorlds m cond := by
      unfold bestWorlds
      rw [List.mem_filter]
      exact ⟨hwMem, decide_eq_true hwMax⟩
    rw [hempty] at hmem
    cases hmem

/-- Exact semantic characterization of `bestWorlds`: a world belongs to `bestWorlds m cond`
iff it belongs to `m.worlds`, satisfies `cond`, and attains maximum ideality among all
`cond`-worlds in `m`. -/
theorem mem_bestWorlds_iff {W : Type} (m : PreferenceModel W) (cond : W → Bool) (w : W) :
    w ∈ bestWorlds m cond ↔
      w ∈ m.worlds ∧ cond w = true ∧
      ∀ w' ∈ m.worlds, cond w' = true → m.ideality w' ≤ m.ideality w := by
  unfold bestWorlds condWorlds
  rw [List.mem_filter, List.mem_filter]
  constructor
  · rintro ⟨⟨hwM, hwC⟩, hwEq⟩
    have hEq : m.ideality w = maxIdealityAux m.ideality (m.worlds.filter cond) :=
      of_decide_eq_true hwEq
    refine ⟨hwM, hwC, ?_⟩
    intro w' hw'M hw'C
    rw [hEq]
    exact maxIdealityAux_ge_mem m.ideality (m.worlds.filter cond) w'
      (List.mem_filter.mpr ⟨hw'M, hw'C⟩)
  · rintro ⟨hwM, hwC, hmax⟩
    refine ⟨⟨hwM, hwC⟩, ?_⟩
    apply decide_eq_true
    have hle1 : m.ideality w ≤ maxIdealityAux m.ideality (m.worlds.filter cond) :=
      maxIdealityAux_ge_mem m.ideality (m.worlds.filter cond) w (List.mem_filter.mpr ⟨hwM, hwC⟩)
    have hne : m.worlds.filter cond ≠ [] := by
      intro hempty
      have hm : w ∈ m.worlds.filter cond := List.mem_filter.mpr ⟨hwM, hwC⟩
      rw [hempty] at hm
      cases hm
    rcases exists_mem_maxIdealityAux m.ideality (m.worlds.filter cond) hne with ⟨w0, hw0Mem, hw0Eq⟩
    have hw0Parts := List.mem_filter.mp hw0Mem
    have hle2 : maxIdealityAux m.ideality (m.worlds.filter cond) ≤ m.ideality w := by
      rw [← hw0Eq]
      exact hmax w0 hw0Parts.1 hw0Parts.2
    exact Nat.le_antisymm hle1 hle2

/-- Exact soundness and completeness of `dyadicOBool` with respect to `dyadicO`. -/
theorem dyadicOBool_iff {W : Type} (m : PreferenceModel W) (cond oblig : W → Bool) :
    dyadicOBool m cond oblig = true ↔ dyadicO m cond oblig := by
  unfold dyadicOBool dyadicO
  simp only [Bool.and_eq_true, Bool.not_eq_true', List.isEmpty_eq_false_iff, List.all_eq_true]

/-- Exact soundness and completeness of `dyadicPBool` with respect to `dyadicP`. -/
theorem dyadicPBool_iff {W : Type} (m : PreferenceModel W) (cond act : W → Bool) :
    dyadicPBool m cond act = true ↔ dyadicP m cond act := by
  unfold dyadicPBool dyadicP
  exact List.any_eq_true

/-- **Constructive Deontic Duality**: On any satisfiable condition (`condWorlds m cond ≠ []`),
dyadic permission $P(B \mid A)$ holds iff dyadic prohibition $F(B \mid A) = O(\neg B \mid A)$
does NOT hold. -/
theorem dyadicP_iff_not_dyadicF {W : Type} (m : PreferenceModel W) (cond act : W → Bool)
    (hsat : condWorlds m cond ≠ []) :
    dyadicP m cond act ↔ ¬ dyadicF m cond act := by
  have hbs : bestWorlds m cond ≠ [] := (bestWorlds_nonempty_iff m cond).mpr hsat
  constructor
  · rintro ⟨w, hwMem, hwAct⟩ ⟨_, hAll⟩
    have hNot : (!act w) = true := hAll w hwMem
    rw [hwAct] at hNot
    cases hNot
  · intro hNotF
    cases hAny : (bestWorlds m cond).any act with
    | true => exact List.any_eq_true.mp hAny
    | false =>
      exfalso
      apply hNotF
      refine ⟨hbs, ?_⟩
      intro w hwMem
      cases hAct : act w with
      | false =>
        show (!act w) = true
        rw [hAct]
        rfl
      | true =>
        have hTrue : (bestWorlds m cond).any act = true :=
          List.any_eq_true.mpr ⟨w, hwMem, hAct⟩
        rw [hTrue] at hAny
        cases hAny

/-! ## Section 2: General Carmo–Jones / Hansson Dyadic Deontic Meta-Theorems -/

/-- **Dyadic Consistency (D-Axiom / No Deontic Explosion)**: Under any `PreferenceModel`
and any condition `cond`, a formula and its negation can NEVER both be obligatory. -/
theorem dyadicO_consistent {W : Type} (m : PreferenceModel W) (cond oblig : W → Bool) :
    dyadicO m cond oblig → ¬ dyadicO m cond (fun w => !oblig w) := by
  rintro ⟨hne, hall1⟩ ⟨_, hall2⟩
  cases hbs : bestWorlds m cond with
  | nil => exact hne hbs
  | cons w _ =>
    have hm : w ∈ bestWorlds m cond := by simp [hbs]
    have h1 : oblig w = true := hall1 w hm
    have h2 : !oblig w = true := hall2 w hm
    rw [h1] at h2
    cases h2

/-- **Obligation Implies Permission**: Whenever $O(B \mid A)$ holds, $P(B \mid A)$ holds. -/
theorem dyadicO_implies_dyadicP {W : Type} (m : PreferenceModel W) (cond oblig : W → Bool)
    (h : dyadicO m cond oblig) :
    dyadicP m cond oblig := by
  rcases h with ⟨hne, hall⟩
  cases hbs : bestWorlds m cond with
  | nil => exact absurd hbs hne
  | cons w _ =>
    have hm : w ∈ bestWorlds m cond := by simp [hbs]
    exact ⟨w, hm, hall w hm⟩

/-- **Aggregation (Conjunction Rule)**: If $O(p \mid A)$ and $O(q \mid A)$, then
$O(p \wedge q \mid A)$. -/
theorem dyadicO_conjunction {W : Type} (m : PreferenceModel W) (cond p q : W → Bool)
    (hp : dyadicO m cond p) (hq : dyadicO m cond q) :
    dyadicO m cond (fun w => p w && q w) := by
  refine ⟨hp.1, ?_⟩
  intro w hw
  simp [hp.2 w hw, hq.2 w hw]

/-- **Consequent Monotonicity (RM)**: If $p$ entails $q$ across all worlds and $O(p \mid A)$,
then $O(q \mid A)$. -/
theorem dyadicO_monotone_consequent {W : Type} (m : PreferenceModel W) (cond p q : W → Bool)
    (himp : ∀ w, p w = true → q w = true)
    (hp : dyadicO m cond p) :
    dyadicO m cond q :=
  ⟨hp.1, fun w hw => himp w (hp.2 w hw)⟩

/-- **Condition Reflexivity ($O(A \mid A)$)**: Every satisfiable condition entails itself
as a dyadic obligation. -/
theorem dyadicO_reflexive {W : Type} (m : PreferenceModel W) (cond : W → Bool)
    (hsat : condWorlds m cond ≠ []) :
    dyadicO m cond cond := by
  refine ⟨(bestWorlds_nonempty_iff m cond).mpr hsat, ?_⟩
  intro w hw
  exact ((mem_bestWorlds_iff m cond w).mp hw).2.1

/-- **Extensionality of Conditions**: Pointwise equivalent conditions induce identical
dyadic obligations. -/
theorem dyadicO_extensional_cond {W : Type} (m : PreferenceModel W) (c1 c2 p : W → Bool)
    (heq : ∀ w, c1 w = c2 w) :
    dyadicO m c1 p → dyadicO m c2 p := by
  have hfun : c1 = c2 := funext heq
  subst hfun
  exact id

/-- **Hansson / Lewis / Carmo–Jones Rational Monotony (System E / CJ)**: If $O(c \mid a)$
holds and $b$ is deontically *permitted* under $a$ ($P(b \mid a)$, meaning some best $a$-world
satisfies $b$), then $O(c \mid a \wedge b)$ still holds. Unlike unrestricted antecedent
strengthening (which triggers Chisholm's Paradox when strengthening by a violation $\neg a$),
strengthening by a *permitted* proposition preserves all obligations. -/
theorem dyadicO_rational_monotony {W : Type} (m : PreferenceModel W) (a b c : W → Bool)
    (hoc : dyadicO m a c) (hpb : dyadicP m a b) :
    dyadicO m (fun w => a w && b w) c := by
  rcases hpb with ⟨w0, hw0Best, hw0B⟩
  have hw0Parts := (mem_bestWorlds_iff m a w0).mp hw0Best
  have hw0CondAB : w0 ∈ condWorlds m (fun w => a w && b w) := by
    unfold condWorlds
    rw [List.mem_filter]
    exact ⟨hw0Parts.1, by simp [hw0Parts.2.1, hw0B]⟩
  have hSatAB : condWorlds m (fun w => a w && b w) ≠ [] := by
    intro hempty
    rw [hempty] at hw0CondAB
    cases hw0CondAB
  refine ⟨(bestWorlds_nonempty_iff m (fun w => a w && b w)).mpr hSatAB, ?_⟩
  intro w hwAB
  have hParts := (mem_bestWorlds_iff m (fun w => a w && b w) w).mp hwAB
  have haW : a w = true := (Bool.and_eq_true _ _).mp hParts.2.1 |>.1
  have hwBestA : w ∈ bestWorlds m a := by
    rw [mem_bestWorlds_iff]
    refine ⟨hParts.1, haW, ?_⟩
    intro w' hw'M hw'A
    have h1 : m.ideality w' ≤ m.ideality w0 := hw0Parts.2.2 w' hw'M hw'A
    have h2 : m.ideality w0 ≤ m.ideality w :=
      hParts.2.2 w0 hw0Parts.1 (by simp [hw0Parts.2.1, hw0B])
    exact Nat.le_trans h1 h2
  exact hoc.2 w hwBestA

/-- **Hansson / Carmo–Jones Cautious Monotony**: If $O(b \mid a)$ and $O(c \mid a)$, then
$O(c \mid a \wedge b)$. Follows immediately from `dyadicO_rational_monotony` and
`dyadicO_implies_dyadicP`. -/
theorem dyadicO_cautious_monotony {W : Type} (m : PreferenceModel W) (a b c : W → Bool)
    (hob : dyadicO m a b) (hoc : dyadicO m a c) :
    dyadicO m (fun w => a w && b w) c :=
  dyadicO_rational_monotony m a b c hoc (dyadicO_implies_dyadicP m a b hob)

/-! ## Section 3: Chisholm's Paradox Benchmark (Monadic SDL Explosion vs. Dyadic Consistency) -/

/-- Minimal axiomatization of monadic Standard Deontic Logic (*SDL*) with normative
detachment (`k_detachment`) and deontic consistency (`d_consistent`). -/
structure MonadicSDL (P : Type) where
  holds : P → Prop
  oblig : P → Prop
  notP : P → P
  impP : P → P → P
  /-- K-detachment: $O(p) \wedge O(p \to q) \to O(q)$. -/
  k_detachment : ∀ p q, oblig p → oblig (impP p q) → oblig q
  /-- D-consistency: $\neg (O(p) \wedge O(\neg p))$. -/
  d_consistent : ∀ p, ¬ (oblig p ∧ oblig (notP p))

/-- **Chisholm's Paradox Explosion in Monadic SDL**: Any monadic SDL model satisfying the
four classical Chisholm clauses ($O(A)$, $O(A \to B)$, $\neg A \to O(\neg B)$, and actual
violation $\neg A$) collapses into `False` (deontic explosion). -/
theorem chisholm_monadic_sdl_explodes {P : Type} (sdl : MonadicSDL P) (a b : P)
    (h1 : sdl.oblig a)
    (h2 : sdl.oblig (sdl.impP a b))
    (h3 : sdl.holds (sdl.notP a) → sdl.oblig (sdl.notP b))
    (h4 : sdl.holds (sdl.notP a)) :
    False :=
  sdl.d_consistent b ⟨sdl.k_detachment a b h1 h2, h3 h4⟩

/-- The four possible worlds of Chisholm's Contrary-to-Duty scenario. -/
inductive ChisholmWorld where
  /-- Ideal world (rank 3): goes to assist (`A`) and tells neighbor (`B`). -/
  | goAndTell
  /-- Best contrary-to-duty world (rank 2): does not go (`¬A`) and does not tell (`¬B`). -/
  | notGoAndNotTell
  /-- Sub-ideal compliance (rank 1): goes (`A`) without telling (`¬B`). -/
  | goAndNotTell
  /-- Worst world (rank 0): does not go (`¬A`) yet falsely tells (`B`). -/
  | notGoAndTell
  deriving DecidableEq, Repr, BEq

def chisholmA : ChisholmWorld → Bool
  | .goAndTell => true
  | .goAndNotTell => true
  | .notGoAndNotTell => false
  | .notGoAndTell => false

def chisholmB : ChisholmWorld → Bool
  | .goAndTell => true
  | .notGoAndTell => true
  | .goAndNotTell => false
  | .notGoAndNotTell => false

/-- Four-world preference model resolving Chisholm's Paradox without explosion. -/
def chisholmModel : PreferenceModel ChisholmWorld where
  worlds := [.goAndTell, .notGoAndNotTell, .goAndNotTell, .notGoAndTell]
  ideality
    | .goAndTell => 3
    | .notGoAndNotTell => 2
    | .goAndNotTell => 1
    | .notGoAndTell => 0

/-- **Chisholm's Paradox Resolved in Dyadic Deontic Logic**: All four dyadic Chisholm
clauses—$O(A \mid \top)$, $O(B \mid A)$, $O(\neg B \mid \neg A)$, and an actual world
violating $A$ while obeying $\neg B$—hold simultaneously in `chisholmModel` with zero
contradiction, and neither $O(B \mid \neg A)$ nor $O(\neg B \mid \top)$ explodes. -/
theorem chisholm_dyadic_consistent :
    dyadicO chisholmModel topCond chisholmA ∧
    dyadicO chisholmModel chisholmA chisholmB ∧
    dyadicO chisholmModel (fun w => !chisholmA w) (fun w => !chisholmB w) ∧
    (∃ w ∈ chisholmModel.worlds, chisholmA w = false ∧ chisholmB w = false) ∧
    ¬ dyadicO chisholmModel (fun w => !chisholmA w) chisholmB ∧
    ¬ dyadicO chisholmModel topCond (fun w => !chisholmB w) := by
  have h1 : dyadicO chisholmModel topCond chisholmA := (dyadicOBool_iff _ _ _).mp (by decide)
  have h2 : dyadicO chisholmModel chisholmA chisholmB := (dyadicOBool_iff _ _ _).mp (by decide)
  have h3 : dyadicO chisholmModel (fun w => !chisholmA w) (fun w => !chisholmB w) :=
    (dyadicOBool_iff _ _ _).mp (by decide)
  have hTopB : dyadicO chisholmModel topCond chisholmB := (dyadicOBool_iff _ _ _).mp (by decide)
  have hNoB_given_notA : ¬ dyadicO chisholmModel (fun w => !chisholmA w) chisholmB := by
    intro hBad
    exact dyadicO_consistent chisholmModel (fun w => !chisholmA w) chisholmB hBad h3
  have hNoNotB_top : ¬ dyadicO chisholmModel topCond (fun w => !chisholmB w) :=
    dyadicO_consistent chisholmModel topCond chisholmB hTopB
  exact ⟨h1, h2, h3, ⟨.notGoAndNotTell, by simp [chisholmModel], rfl, rfl⟩,
    hNoB_given_notA, hNoNotB_top⟩

/-- **Blocking Factual Detachment & Antecedent Strengthening**: Explicitly exhibits a
`PreferenceModel` where $O(A \mid \top)$ and $O(B \mid A)$ both hold, yet under the
contrary-to-duty condition $\neg A$, $O(B \mid \neg A)$ fails and $O(\neg B \mid \neg A)$
holds instead—blocking the inference that triggers Chisholm collapse in monadic SDL. -/
theorem dyadicO_factual_detachment_blocked :
    ∃ (m : PreferenceModel ChisholmWorld) (a b : ChisholmWorld → Bool),
      dyadicO m topCond a ∧
      dyadicO m a b ∧
      dyadicO m (fun w => !a w) (fun w => !b w) ∧
      ¬ dyadicO m (fun w => !a w) b := by
  rcases chisholm_dyadic_consistent with ⟨h1, h2, h3, _, hNoB, _⟩
  exact ⟨chisholmModel, chisholmA, chisholmB, h1, h2, h3, hNoB⟩

/-- Alias emphasizing global freedom from deontic explosion across any condition `cond`
and obligation `oblig` in any `PreferenceModel`. -/
theorem dyadic_no_deontic_explosion {W : Type} (m : PreferenceModel W)
    (cond oblig : W → Bool) :
    ¬ (dyadicO m cond oblig ∧ dyadicO m cond (fun w => !oblig w)) := by
  rintro ⟨h1, h2⟩
  exact dyadicO_consistent m cond oblig h1 h2

/-! ## Section 4: Five Real Canonical Contrary-to-Duty (CTD) Chains (1983 CIC) -/

/-! ### 4.1 CTD 1 — Reserved Censure Danger-of-Death Remission & 1-Month Recourse
(`cc. 976, 1357 §§1, 3`) -/

/-- Possible normative worlds for a Catholic relative to a reserved *latae sententiae*
censure, danger-of-death / urgent remission (`cc. 976, 1357 §1`), and the mandatory
one-month recourse obligation upon recovery (`c. 1357 §3`, *sub poena reincidentiae*). -/
inductive CensureRecourseWorld where
  /-- Ideal (rank 4): no reserved delict committed; no recourse required. -/
  | noDelictNoRecourse
  /-- Best CTD world (rank 3): delict committed and absolved in danger of death / urgent
  case, AND mandatory recourse made within one month (`c. 1357 §3`). -/
  | delictAbsolvedAndRecourseMade
  /-- Sub-ideal (rank 2): no delict committed, spurious recourse filed. -/
  | noDelictSpuriousRecourse
  /-- Sub-ideal (rank 1): delict committed, not yet absolved under `cc. 976, 1357 §1`
  (post-remission 1-month recourse not yet triggered). -/
  | delictNotAbsolvedNoRecourse
  /-- Worst world (rank 0): delict committed and absolved, yet omits mandatory 1-month
  recourse (incurring *reincidentia*, `c. 1357 §3`). -/
  | delictAbsolvedNoRecourse
  deriving DecidableEq, Repr, BEq

def ctd1CommittedDelict : CensureRecourseWorld → Bool
  | .noDelictNoRecourse | .noDelictSpuriousRecourse => false
  | .delictAbsolvedAndRecourseMade | .delictNotAbsolvedNoRecourse | .delictAbsolvedNoRecourse => true

def ctd1Absolved : CensureRecourseWorld → Bool
  | .delictAbsolvedAndRecourseMade | .delictAbsolvedNoRecourse => true
  | .noDelictNoRecourse | .noDelictSpuriousRecourse | .delictNotAbsolvedNoRecourse => false

def ctd1RecourseWithinMonth : CensureRecourseWorld → Bool
  | .delictAbsolvedAndRecourseMade | .noDelictSpuriousRecourse => true
  | .noDelictNoRecourse | .delictNotAbsolvedNoRecourse | .delictAbsolvedNoRecourse => false

def ctd1CensureModel : PreferenceModel CensureRecourseWorld where
  worlds := [.noDelictNoRecourse, .delictAbsolvedAndRecourseMade,
             .noDelictSpuriousRecourse, .delictNotAbsolvedNoRecourse,
             .delictAbsolvedNoRecourse]
  ideality
    | .noDelictNoRecourse => 4
    | .delictAbsolvedAndRecourseMade => 3
    | .noDelictSpuriousRecourse => 2
    | .delictNotAbsolvedNoRecourse => 1
    | .delictAbsolvedNoRecourse => 0

/-- **CTD 1 (`cc. 976, 1357 §3`)**: Proves primary $O(\neg \text{Delict} \mid \top)$,
complying $O(\neg \text{Recourse} \mid \neg \text{Delict})$, contrary-to-duty
$O(\text{Recourse}_{1\text{mo}} \mid \text{Delict} \wedge \text{Absolved})$,
pre-remission non-triggering $O(\neg \text{Recourse}_{1\text{mo}} \mid \text{Delict} \wedge \neg \text{Absolved})$,
and zero deontic explosion. -/
theorem ctd1_censure_danger_of_death_recourse_consistent :
    dyadicO ctd1CensureModel topCond (fun w => !ctd1CommittedDelict w) ∧
    dyadicO ctd1CensureModel (fun w => !ctd1CommittedDelict w) (fun w => !ctd1RecourseWithinMonth w) ∧
    dyadicO ctd1CensureModel (fun w => ctd1CommittedDelict w && ctd1Absolved w) ctd1RecourseWithinMonth ∧
    dyadicO ctd1CensureModel (fun w => ctd1CommittedDelict w && !ctd1Absolved w) (fun w => !ctd1RecourseWithinMonth w) ∧
    ¬ dyadicO ctd1CensureModel (fun w => ctd1CommittedDelict w && ctd1Absolved w)
        (fun w => !ctd1RecourseWithinMonth w) := by
  have h1 : dyadicO ctd1CensureModel topCond (fun w => !ctd1CommittedDelict w) :=
    (dyadicOBool_iff _ _ _).mp (by decide)
  have h2 : dyadicO ctd1CensureModel (fun w => !ctd1CommittedDelict w) (fun w => !ctd1RecourseWithinMonth w) :=
    (dyadicOBool_iff _ _ _).mp (by decide)
  have h3 : dyadicO ctd1CensureModel (fun w => ctd1CommittedDelict w && ctd1Absolved w) ctd1RecourseWithinMonth :=
    (dyadicOBool_iff _ _ _).mp (by decide)
  have h4 : dyadicO ctd1CensureModel (fun w => ctd1CommittedDelict w && !ctd1Absolved w)
      (fun w => !ctd1RecourseWithinMonth w) :=
    (dyadicOBool_iff _ _ _).mp (by decide)
  exact ⟨h1, h2, h3, h4, dyadicO_consistent _ _ _ h3⟩

/-! ### 4.2 CTD 2 — Unpermitted Civilly Valid Alienation & Restitutory Duty
(`cc. 1291–1292, 1296, 128`) -/

/-- Possible worlds for ecclesiastical property alienation (`cc. 1291–1292, 1296, 128`). -/
inductive AlienationCTDWorld where
  /-- Ideal (rank 3): canonical permissions obtained; no restitutory action required. -/
  | permittedNoRestitution
  /-- Best CTD world (rank 2): alienated without canonical formalities yet civilly valid
  (`c. 1296`), AND competent authority pursues restitutory action (`cc. 1296, 128`). -/
  | unpermittedWithRestitution
  /-- Sub-ideal (rank 1): permitted alienation accompanied by unnecessary restitution suit. -/
  | permittedSpuriousRestitution
  /-- Worst world (rank 0): unpermitted civilly valid alienation left unremedied. -/
  | unpermittedNoRestitution
  deriving DecidableEq, Repr, BEq

def ctd2Permitted : AlienationCTDWorld → Bool
  | .permittedNoRestitution | .permittedSpuriousRestitution => true
  | .unpermittedWithRestitution | .unpermittedNoRestitution => false

def ctd2RestitutoryAction : AlienationCTDWorld → Bool
  | .unpermittedWithRestitution | .permittedSpuriousRestitution => true
  | .permittedNoRestitution | .unpermittedNoRestitution => false

def ctd2AlienationModel : PreferenceModel AlienationCTDWorld where
  worlds := [.permittedNoRestitution, .unpermittedWithRestitution,
             .permittedSpuriousRestitution, .unpermittedNoRestitution]
  ideality
    | .permittedNoRestitution => 3
    | .unpermittedWithRestitution => 2
    | .permittedSpuriousRestitution => 1
    | .unpermittedNoRestitution => 0

/-- **CTD 2 (`cc. 1291–1292, 1296, 128`)**: Proves primary $O(\text{Permitted} \mid \top)$,
complying $O(\neg \text{Restitution} \mid \text{Permitted})$, contrary-to-duty
$O(\text{RestitutoryAction} \mid \neg \text{Permitted})$, and zero deontic explosion. -/
theorem ctd2_invalid_alienation_restitution_consistent :
    dyadicO ctd2AlienationModel topCond ctd2Permitted ∧
    dyadicO ctd2AlienationModel ctd2Permitted (fun w => !ctd2RestitutoryAction w) ∧
    dyadicO ctd2AlienationModel (fun w => !ctd2Permitted w) ctd2RestitutoryAction ∧
    ¬ dyadicO ctd2AlienationModel (fun w => !ctd2Permitted w) (fun w => !ctd2RestitutoryAction w) := by
  have h1 : dyadicO ctd2AlienationModel topCond ctd2Permitted := (dyadicOBool_iff _ _ _).mp (by decide)
  have h2 : dyadicO ctd2AlienationModel ctd2Permitted (fun w => !ctd2RestitutoryAction w) :=
    (dyadicOBool_iff _ _ _).mp (by decide)
  have h3 : dyadicO ctd2AlienationModel (fun w => !ctd2Permitted w) ctd2RestitutoryAction :=
    (dyadicOBool_iff _ _ _).mp (by decide)
  exact ⟨h1, h2, h3, dyadicO_consistent _ _ _ h3⟩

/-! ### 4.3 CTD 3 — Desecrated Sacred Place & Mandatory Penitential Repair (`c. 1211`) -/

/-- Possible worlds for a sacred place under `c. 1211`. -/
inductive SacredPlaceCTDWorld where
  /-- Ideal (rank 3): church inviolate; worship permitted without penitential repair. -/
  | intactWorshipPermitted
  /-- Best CTD world (rank 2): church violated by gravely injurious act; worship suspended
  until repaired by a penitential rite before resuming Mass (`c. 1211`). -/
  | desecratedRepairedBeforeMass
  /-- Sub-ideal (rank 1): church intact, unnecessary penitential rite performed. -/
  | intactUnnecessaryRite
  /-- Worst world (rank 0): church desecrated and Mass celebrated without penitential repair. -/
  | desecratedMassWithoutRepair
  deriving DecidableEq, Repr, BEq

def ctd3Desecrated : SacredPlaceCTDWorld → Bool
  | .intactWorshipPermitted | .intactUnnecessaryRite => false
  | .desecratedRepairedBeforeMass | .desecratedMassWithoutRepair => true

def ctd3WorshipPermittedDirectly : SacredPlaceCTDWorld → Bool
  | .intactWorshipPermitted | .desecratedMassWithoutRepair => true
  | .desecratedRepairedBeforeMass | .intactUnnecessaryRite => false

def ctd3PenitentialRiteBeforeMass : SacredPlaceCTDWorld → Bool
  | .desecratedRepairedBeforeMass | .intactUnnecessaryRite => true
  | .intactWorshipPermitted | .desecratedMassWithoutRepair => false

def ctd3SacredPlaceModel : PreferenceModel SacredPlaceCTDWorld where
  worlds := [.intactWorshipPermitted, .desecratedRepairedBeforeMass,
             .intactUnnecessaryRite, .desecratedMassWithoutRepair]
  ideality
    | .intactWorshipPermitted => 3
    | .desecratedRepairedBeforeMass => 2
    | .intactUnnecessaryRite => 1
    | .desecratedMassWithoutRepair => 0

/-- **CTD 3 (`c. 1211`)**: Proves primary $O(\neg \text{Desecrated} \mid \top)$, complying
$O(\text{WorshipPermitted} \mid \neg \text{Desecrated})$, contrary-to-duty
$O(\text{PenitentialRiteBeforeMass} \mid \text{Desecrated})$, prohibition of un-repaired
worship $F(\text{WorshipWithoutRepair} \mid \text{Desecrated})$, and zero explosion. -/
theorem ctd3_desecrated_church_penitential_repair_consistent :
    dyadicO ctd3SacredPlaceModel topCond (fun w => !ctd3Desecrated w) ∧
    dyadicO ctd3SacredPlaceModel (fun w => !ctd3Desecrated w) ctd3WorshipPermittedDirectly ∧
    dyadicO ctd3SacredPlaceModel ctd3Desecrated ctd3PenitentialRiteBeforeMass ∧
    dyadicF ctd3SacredPlaceModel ctd3Desecrated ctd3WorshipPermittedDirectly ∧
    ¬ dyadicO ctd3SacredPlaceModel ctd3Desecrated (fun w => !ctd3PenitentialRiteBeforeMass w) := by
  have h1 : dyadicO ctd3SacredPlaceModel topCond (fun w => !ctd3Desecrated w) :=
    (dyadicOBool_iff _ _ _).mp (by decide)
  have h2 : dyadicO ctd3SacredPlaceModel (fun w => !ctd3Desecrated w) ctd3WorshipPermittedDirectly :=
    (dyadicOBool_iff _ _ _).mp (by decide)
  have h3 : dyadicO ctd3SacredPlaceModel ctd3Desecrated ctd3PenitentialRiteBeforeMass :=
    (dyadicOBool_iff _ _ _).mp (by decide)
  have h4 : dyadicF ctd3SacredPlaceModel ctd3Desecrated ctd3WorshipPermittedDirectly :=
    (dyadicOBool_iff _ _ _).mp (by decide)
  exact ⟨h1, h2, h3, h4, dyadicO_consistent _ _ _ h3⟩

/-! ### 4.4 CTD 4 — Invalid Marriage & Duty to Convalidate or Separate
(`cc. 1073, 1156–1165`) -/

/-- Possible worlds for a marriage relative to canonical validity and convalidation /
separation duties (`cc. 1073, 1156–1165`). -/
inductive MarriageConvalidationCTDWorld where
  /-- Ideal (rank 3): valid canonical marriage celebrated; no remedy required. -/
  | validNoRemedyNeeded
  /-- Best CTD world (rank 2): marriage discovered invalid, AND parties convalidate
  (simple convalidation `cc. 1156–1160` or *sanatio in radice* `cc. 1161–1165`) or live
  in continence / separate. -/
  | invalidConvalidatedOrSeparated
  /-- Sub-ideal (rank 1): valid marriage with redundant convalidation attempt. -/
  | validRedundantRemedy
  /-- Worst world (rank 0): discovered invalidity left unremedied without separation. -/
  | invalidUnremedied
  deriving DecidableEq, Repr, BEq

def ctd4ValidMarriage : MarriageConvalidationCTDWorld → Bool
  | .validNoRemedyNeeded | .validRedundantRemedy => true
  | .invalidConvalidatedOrSeparated | .invalidUnremedied => false

def ctd4ConvalidateOrSeparate : MarriageConvalidationCTDWorld → Bool
  | .invalidConvalidatedOrSeparated | .validRedundantRemedy => true
  | .validNoRemedyNeeded | .invalidUnremedied => false

def ctd4MarriageModel : PreferenceModel MarriageConvalidationCTDWorld where
  worlds := [.validNoRemedyNeeded, .invalidConvalidatedOrSeparated,
             .validRedundantRemedy, .invalidUnremedied]
  ideality
    | .validNoRemedyNeeded => 3
    | .invalidConvalidatedOrSeparated => 2
    | .validRedundantRemedy => 1
    | .invalidUnremedied => 0

/-- **CTD 4 (`cc. 1073, 1156–1165`)**: Proves primary $O(\text{ValidMarriage} \mid \top)$,
complying $O(\neg \text{RemedyNeeded} \mid \text{ValidMarriage})$, contrary-to-duty
$O(\text{ConvalidateOrSeparate} \mid \neg \text{ValidMarriage})$, and zero explosion. -/
theorem ctd4_invalid_marriage_convalidation_consistent :
    dyadicO ctd4MarriageModel topCond ctd4ValidMarriage ∧
    dyadicO ctd4MarriageModel ctd4ValidMarriage (fun w => !ctd4ConvalidateOrSeparate w) ∧
    dyadicO ctd4MarriageModel (fun w => !ctd4ValidMarriage w) ctd4ConvalidateOrSeparate ∧
    ¬ dyadicO ctd4MarriageModel (fun w => !ctd4ValidMarriage w) (fun w => !ctd4ConvalidateOrSeparate w) := by
  have h1 : dyadicO ctd4MarriageModel topCond ctd4ValidMarriage := (dyadicOBool_iff _ _ _).mp (by decide)
  have h2 : dyadicO ctd4MarriageModel ctd4ValidMarriage (fun w => !ctd4ConvalidateOrSeparate w) :=
    (dyadicOBool_iff _ _ _).mp (by decide)
  have h3 : dyadicO ctd4MarriageModel (fun w => !ctd4ValidMarriage w) ctd4ConvalidateOrSeparate :=
    (dyadicOBool_iff _ _ _).mp (by decide)
  exact ⟨h1, h2, h3, dyadicO_consistent _ _ _ h3⟩

/-! ### 4.5 CTD 5 — Religious Illegitimate Absence & Mandatory Pastoral Search
(`c. 665 §2` × 2019 *Communis Vita* `c. 694 §1 n. 3°`) -/

/-- Possible worlds for religious common life, illegitimate absence, and the Superior's
mandatory pastoral search duty (`c. 665 §2`) prior to 12-month *ipso facto* dismissal
(`2019 Communis Vita c. 694 §1 n. 3°`). -/
inductive ReligiousAbsenceCTDWorld where
  /-- Ideal (rank 3): religious observes common life (`c. 665 §1`); no search needed. -/
  | commonLifeNoSearch
  /-- Best CTD world (rank 2): religious is illegitimately absent, AND Superiors actively
  seek out and assist the member to return (`c. 665 §2`) before invoking `c. 694 §1 n. 3°`. -/
  | absentWithPastoralSearch
  /-- Sub-ideal (rank 1): religious present in house, unnecessary search initiated. -/
  | commonLifeSpuriousSearch
  /-- Worst world (rank 0): illegitimate absence with Superiors omitting `c. 665 §2` search. -/
  | absentWithoutPastoralSearch
  deriving DecidableEq, Repr, BEq

def ctd5CommonLife : ReligiousAbsenceCTDWorld → Bool
  | .commonLifeNoSearch | .commonLifeSpuriousSearch => true
  | .absentWithPastoralSearch | .absentWithoutPastoralSearch => false

def ctd5Absent : ReligiousAbsenceCTDWorld → Bool := fun w => !ctd5CommonLife w

def ctd5PastoralSearch : ReligiousAbsenceCTDWorld → Bool
  | .absentWithPastoralSearch | .commonLifeSpuriousSearch => true
  | .commonLifeNoSearch | .absentWithoutPastoralSearch => false

def ctd5ReligiousAbsenceModel : PreferenceModel ReligiousAbsenceCTDWorld where
  worlds := [.commonLifeNoSearch, .absentWithPastoralSearch,
             .commonLifeSpuriousSearch, .absentWithoutPastoralSearch]
  ideality
    | .commonLifeNoSearch => 3
    | .absentWithPastoralSearch => 2
    | .commonLifeSpuriousSearch => 1
    | .absentWithoutPastoralSearch => 0

/-- **CTD 5 (`c. 665 §2` × 2019 *Communis Vita* `c. 694 §1 n. 3°`)**: Proves primary
$O(\text{CommonLife} \mid \top)$, complying $O(\neg \text{Search} \mid \text{CommonLife})$,
contrary-to-duty $O(\text{SuperiorPastoralSearch} \mid \text{Absent})$, and zero explosion. -/
theorem ctd5_religious_absence_pastoral_search_consistent :
    dyadicO ctd5ReligiousAbsenceModel topCond ctd5CommonLife ∧
    dyadicO ctd5ReligiousAbsenceModel ctd5CommonLife (fun w => !ctd5PastoralSearch w) ∧
    dyadicO ctd5ReligiousAbsenceModel ctd5Absent ctd5PastoralSearch ∧
    ¬ dyadicO ctd5ReligiousAbsenceModel ctd5Absent (fun w => !ctd5PastoralSearch w) := by
  have h1 : dyadicO ctd5ReligiousAbsenceModel topCond ctd5CommonLife :=
    (dyadicOBool_iff _ _ _).mp (by decide)
  have h2 : dyadicO ctd5ReligiousAbsenceModel ctd5CommonLife (fun w => !ctd5PastoralSearch w) :=
    (dyadicOBool_iff _ _ _).mp (by decide)
  have h3 : dyadicO ctd5ReligiousAbsenceModel ctd5Absent ctd5PastoralSearch :=
    (dyadicOBool_iff _ _ _).mp (by decide)
  exact ⟨h1, h2, h3, dyadicO_consistent _ _ _ h3⟩

/-! ## Section 5: Unified Canonical CTD Benchmark Catalog & Master Soundness Theorem -/

/-- Metadata entry summarizing each verified canonical Contrary-to-Duty chain. -/
structure CanonicalCTDBenchmark where
  id : String
  canons : String
  primaryDuty : String
  ctdTrigger : String
  ctdObligation : String
  theoremName : String
  deriving DecidableEq, Repr, BEq

/-- Complete catalog of all five canonical Contrary-to-Duty benchmarks formalized above. -/
def allCanonicalCTDBenchmarks : List CanonicalCTDBenchmark :=
  [ { id := "CTD-1"
      canons := "CIC cc. 976, 1357 §§1, 3"
      primaryDuty := "O(¬Delict | ⊤)"
      ctdTrigger := "Delict ∧ AbsolvedInDangerOfDeath"
      ctdObligation := "O(RecourseWithin1Month | Delict ∧ Absolved)"
      theoremName := "ctd1_censure_danger_of_death_recourse_consistent" }
  , { id := "CTD-2"
      canons := "CIC cc. 1291-1292, 1296, 128"
      primaryDuty := "O(PermittedAlienation | ⊤)"
      ctdTrigger := "¬PermittedAlienation"
      ctdObligation := "O(RestitutoryAction | ¬PermittedAlienation)"
      theoremName := "ctd2_invalid_alienation_restitution_consistent" }
  , { id := "CTD-3"
      canons := "CIC c. 1211"
      primaryDuty := "O(¬Desecrated | ⊤)"
      ctdTrigger := "Desecrated"
      ctdObligation := "O(PenitentialRiteBeforeMass | Desecrated)"
      theoremName := "ctd3_desecrated_church_penitential_repair_consistent" }
  , { id := "CTD-4"
      canons := "CIC cc. 1073, 1156-1165"
      primaryDuty := "O(ValidMarriage | ⊤)"
      ctdTrigger := "¬ValidMarriage"
      ctdObligation := "O(ConvalidateOrSeparate | ¬ValidMarriage)"
      theoremName := "ctd4_invalid_marriage_convalidation_consistent" }
  , { id := "CTD-5"
      canons := "CIC c. 665 §2 × 2019 Communis Vita c. 694 §1 n. 3°"
      primaryDuty := "O(CommonLife | ⊤)"
      ctdTrigger := "IllegitimateAbsence"
      ctdObligation := "O(SuperiorPastoralSearch | IllegitimateAbsence)"
      theoremName := "ctd5_religious_absence_pastoral_search_consistent" }
  ]

theorem canonical_ctd_benchmark_count :
    allCanonicalCTDBenchmarks.length = 5 := rfl

/-- **Master Canonical CTD Soundness Theorem**: Certifies simultaneously that all five
real canonical Contrary-to-Duty chains hold consistently in preference-based Dyadic Deontic
Logic without Chisholm explosion, alongside Chisholm's Paradox resolution. -/
theorem all_five_canonical_ctd_chains_consistent :
    dyadicO chisholmModel (fun w => !chisholmA w) (fun w => !chisholmB w) ∧
    dyadicO ctd1CensureModel (fun w => ctd1CommittedDelict w && ctd1Absolved w) ctd1RecourseWithinMonth ∧
    dyadicO ctd2AlienationModel (fun w => !ctd2Permitted w) ctd2RestitutoryAction ∧
    dyadicO ctd3SacredPlaceModel ctd3Desecrated ctd3PenitentialRiteBeforeMass ∧
    dyadicO ctd4MarriageModel (fun w => !ctd4ValidMarriage w) ctd4ConvalidateOrSeparate ∧
    dyadicO ctd5ReligiousAbsenceModel ctd5Absent ctd5PastoralSearch :=
  ⟨chisholm_dyadic_consistent.2.2.1,
   ctd1_censure_danger_of_death_recourse_consistent.2.2.1,
   ctd2_invalid_alienation_restitution_consistent.2.2.1,
   ctd3_desecrated_church_penitential_repair_consistent.2.2.1,
   ctd4_invalid_marriage_convalidation_consistent.2.2.1,
   ctd5_religious_absence_pastoral_search_consistent.2.2.1⟩

end CanonLaw.DeonticCTD
