import CanonLaw.Basic

/-!
# Open-Texture 3-Valued Strong Kleene ($K_3$) Lattice & Minimal Decision-Pivot Sensitivity Engine (`CanonLaw.OpenTexture`)

Machine-checked Lean 4 formalization of **H.L.A. Hart's "Open Texture"** and the
boundary between **black-letter canonical rules** and **prudential / judicial
discretion** across the 1983 Code of Canon Law (*Codex Iuris Canonici*, cc. 19,
90, 1060, 1084–1103, 1291–1293, 1321–1324, 1608).

## Core Mathematical & Legal Architecture
1. **Strong Kleene 3-Valued Bilattice (`TriVal`)**:
   - Three epistemic/prudential truth values: `knownFalse`, `openPrudential`,
     and `knownTrue`.
   - Two orthogonal partial orders (Fitting's bilattice):
     * **Epistemic / Information Refinement Order (`TriVal.refines`)**:
       `openPrudential` refines to every value, while determined values
       (`knownFalse`, `knownTrue`) are maximal. Every Strong Kleene connective
       (`kNot`, `kAnd`, `kOr`, `kImplies`, `kAll`, `kAny`) is proved
       information-monotone, yielding **exact classical-completion soundness**:
       whenever a 3-valued canonical evaluator produces a determined ruling
       `ofBool r`, EVERY classical completion of the open-textured judicial
       facts produces the exact same ruling `r`!
     * **Truth Order (`TriVal.truthLe`)**: `knownFalse ≤ₜ openPrudential ≤ₜ knownTrue`,
       capturing factor unateness (positive vs. negative monotonicity) needed for
       non-pivot invariance.
   - Algebraic laws: partial orders, commutativity, associativity, idempotence,
     De Morgan laws, distributivity, absorption, failure of excluded middle for
     unsettled open-textured judgments (`kOr .openPrudential (kNot .openPrudential) = .openPrudential`).
2. **Generic Minimal Decision-Pivot & Sensitivity Analyzer (`SensitivityModel`)**:
   - Identifies the exact minimal set of active legal hinges (`computePivots`)
     where resolving a single open-textured fact strictly alters the ruling,
     and distinguishes **complete hinges** (`isCompleteHinge`: opposite
     determined outcomes) from **one-sided veto pivots**.
   - Proves general soundness meta-theorems:
     * `determined_implies_zero_pivots`: whenever black-letter law settles the
       case, `computePivots = []`.
     * `non_pivot_resolution_invariant` (Bilattice Non-Pivot Invariance): for
       any information-monotone, factor-unate model, resolving ANY non-pivot
       factor leaves the legal ruling completely unchanged!
     * `pivot_has_determined_resolution`: every active pivot admits at least one
       resolution that settles the open case.
3. **Canonical Domain Instantiations**:
   - **Domain A — Matrimony (`OpenMarriageCase`, cc. 1084–1103)**: Black-letter
     impediments/form vs. open-textured judicial consent grounds (c. 1095 nn. 2°–3°,
     c. 1101 §2, c. 1103).
   - **Domain B — 2021 Book VI Penal *Latae Sententiae* (`OpenPenalCase`,
     cc. 11, 1321–1324)**: Black-letter subjection/age-18 threshold vs. open-textured
     *dolus*, grave fear, and imperfect use of reason.
   - **Domain C — Book V Alienation Validity vs. Liceity (`OpenAlienationCase`,
     cc. 1291–1293)** & **Canonical Doubt Tie-Breakers (cc. 90 §2, 1060, 1608 §4)**:
     Proves black-letter validity is 100% immune to open-textured `justCause`
     and `writtenExpertAppraisal`, while those facts strictly pivot liceity;
     and contrasts the opposing statutory tie-breakers (*in dubio* favor in
     c. 90 §2 / c. 1060 vs. *in dubio* burden-failure in c. 1608 §4).
-/

namespace CanonLaw.OpenTexture

open CanonLaw

/-! ## Section 1: Strong Kleene 3-Valued Bilattice (`TriVal`) -/

/-- Strong Kleene 3-valued epistemic/prudential truth value ($K_3$):
- `knownFalse`: factually or canonically established false;
- `openPrudential`: open-textured prudential or judicial judgment not yet settled
  with moral certitude (cc. 19, 1608 §1);
- `knownTrue`: factually or canonically established true. -/
inductive TriVal where
  | knownFalse
  | openPrudential
  | knownTrue
  deriving DecidableEq, Repr, BEq

namespace TriVal

/-- Embeds a classical two-valued Boolean into `TriVal`. -/
def ofBool : Bool → TriVal
  | false => .knownFalse
  | true => .knownTrue

/-- Projects a `TriVal` to `Option Bool` (`none` for `openPrudential`). -/
def toOptionBool : TriVal → Option Bool
  | .knownFalse => some false
  | .openPrudential => none
  | .knownTrue => some true

/-- Returns `true` iff the value is canonically determined (`knownFalse` or `knownTrue`). -/
def isDetermined : TriVal → Bool
  | .knownFalse => true
  | .openPrudential => false
  | .knownTrue => true

/-- Returns `true` iff the value remains open to prudential/judicial judgment. -/
def isOpen : TriVal → Bool
  | .openPrudential => true
  | .knownFalse => false
  | .knownTrue => false

/-- Strong Kleene negation (`¬ₖ`). -/
def kNot : TriVal → TriVal
  | .knownFalse => .knownTrue
  | .openPrudential => .openPrudential
  | .knownTrue => .knownFalse

/-- Strong Kleene conjunction (`∧ₖ`). A single `knownFalse` strictly absorbs
`openPrudential`, modeling how a black-letter falsifier overrides open texture. -/
def kAnd : TriVal → TriVal → TriVal
  | .knownFalse, _ => .knownFalse
  | _, .knownFalse => .knownFalse
  | .knownTrue, .knownTrue => .knownTrue
  | _, _ => .openPrudential

/-- Strong Kleene disjunction (`∨ₖ`). A single `knownTrue` strictly absorbs
`openPrudential`, modeling how a black-letter sufficient ground overrides open texture. -/
def kOr : TriVal → TriVal → TriVal
  | .knownTrue, _ => .knownTrue
  | _, .knownTrue => .knownTrue
  | .knownFalse, .knownFalse => .knownFalse
  | _, _ => .openPrudential

/-- Strong Kleene material implication (`p →ₖ q := ¬ₖ p ∨ₖ q`). -/
def kImplies (p q : TriVal) : TriVal :=
  kOr (kNot p) q

/-- N-ary Strong Kleene conjunction over a list of conditions. -/
def kAll (xs : List TriVal) : TriVal :=
  xs.foldr kAnd .knownTrue

/-- N-ary Strong Kleene disjunction over a list of grounds. -/
def kAny (xs : List TriVal) : TriVal :=
  xs.foldr kOr .knownFalse

/-- **Epistemic / Information Refinement Order (`p.refines q`, i.e., `p ⊑ₖ q`)**:
`openPrudential` refines to any value (it may later be settled true, false, or
remain open); determined values refine only to themselves. -/
def refines : TriVal → TriVal → Bool
  | .openPrudential, _ => true
  | .knownFalse, .knownFalse => true
  | .knownTrue, .knownTrue => true
  | _, _ => false

/-- **Truth Order (`p.truthLe q`, i.e., `p ≤ₜ q`)**:
`knownFalse ≤ₜ openPrudential ≤ₜ knownTrue`, forming the second axis of
Fitting's bilattice. -/
def truthRank : TriVal → Nat
  | .knownFalse => 0
  | .openPrudential => 1
  | .knownTrue => 2

def truthLe (p q : TriVal) : Bool :=
  decide (p.truthRank ≤ q.truthRank)

/-! ### Partial-Order Meta-Theorems (Information Order & Truth Order) -/

theorem refines_refl (p : TriVal) : p.refines p = true := by
  cases p <;> rfl

theorem refines_trans {p q r : TriVal}
    (hpq : p.refines q = true) (hqr : q.refines r = true) :
    p.refines r = true := by
  cases p <;> cases q <;> cases r <;> simp_all [refines]

theorem refines_antisymm {p q : TriVal}
    (hpq : p.refines q = true) (hqp : q.refines p = true) :
    p = q := by
  cases p <;> cases q <;> simp_all [refines]

theorem openPrudential_refines_all (p : TriVal) :
    TriVal.openPrudential.refines p = true := rfl

theorem ofBool_refines_iff (b : Bool) (q : TriVal) :
    (ofBool b).refines q = true ↔ q = ofBool b := by
  cases b <;> cases q <;> simp [ofBool, refines]

theorem determined_maximal {p q : TriVal}
    (hdet : p.isDetermined = true) (href : p.refines q = true) :
    q = p := by
  cases p <;> cases q <;> simp_all [isDetermined, refines]

theorem isDetermined_iff_ne_open (p : TriVal) :
    p.isDetermined = true ↔ p ≠ .openPrudential := by
  cases p <;> simp [isDetermined]

theorem isDetermined_iff_exists_ofBool (p : TriVal) :
    p.isDetermined = true ↔ ∃ b : Bool, p = ofBool b := by
  cases p with
  | knownFalse => exact ⟨fun _ => ⟨false, rfl⟩, fun _ => rfl⟩
  | openPrudential =>
    constructor
    · intro h; simp [isDetermined] at h
    · rintro ⟨b, hb⟩; cases b <;> simp [ofBool] at hb
  | knownTrue => exact ⟨fun _ => ⟨true, rfl⟩, fun _ => rfl⟩

theorem truthLe_refl (p : TriVal) : p.truthLe p = true := by
  cases p <;> decide

theorem truthLe_trans {p q r : TriVal}
    (hpq : p.truthLe q = true) (hqr : q.truthLe r = true) :
    p.truthLe r = true := by
  cases p <;> cases q <;> cases r <;> simp_all [truthLe, truthRank]

theorem truthLe_antisymm {p q : TriVal}
    (hpq : p.truthLe q = true) (hqp : q.truthLe p = true) :
    p = q := by
  cases p <;> cases q <;> simp_all [truthLe, truthRank]

theorem knownFalse_truthLe_all (p : TriVal) :
    TriVal.knownFalse.truthLe p = true := by
  cases p <;> decide

theorem all_truthLe_knownTrue (p : TriVal) :
    p.truthLe TriVal.knownTrue = true := by
  cases p <;> decide

/-! ### Strong Kleene ($K_3$) Algebraic Laws -/

theorem kNot_kNot (p : TriVal) : kNot (kNot p) = p := by
  cases p <;> rfl

theorem kAnd_comm (p q : TriVal) : kAnd p q = kAnd q p := by
  cases p <;> cases q <;> rfl

theorem kAnd_assoc (p q r : TriVal) : kAnd (kAnd p q) r = kAnd p (kAnd q r) := by
  cases p <;> cases q <;> cases r <;> rfl

theorem kAnd_idem (p : TriVal) : kAnd p p = p := by
  cases p <;> rfl

theorem kOr_comm (p q : TriVal) : kOr p q = kOr q p := by
  cases p <;> cases q <;> rfl

theorem kOr_assoc (p q r : TriVal) : kOr (kOr p q) r = kOr p (kOr q r) := by
  cases p <;> cases q <;> cases r <;> rfl

theorem kOr_idem (p : TriVal) : kOr p p = p := by
  cases p <;> rfl

theorem kAnd_knownFalse_left (p : TriVal) : kAnd .knownFalse p = .knownFalse := by
  cases p <;> rfl

theorem kAnd_knownFalse_right (p : TriVal) : kAnd p .knownFalse = .knownFalse := by
  cases p <;> rfl

theorem kAnd_knownTrue_left (p : TriVal) : kAnd .knownTrue p = p := by
  cases p <;> rfl

theorem kAnd_knownTrue_right (p : TriVal) : kAnd p .knownTrue = p := by
  cases p <;> rfl

theorem kOr_knownTrue_left (p : TriVal) : kOr .knownTrue p = .knownTrue := by
  cases p <;> rfl

theorem kOr_knownTrue_right (p : TriVal) : kOr p .knownTrue = .knownTrue := by
  cases p <;> rfl

theorem kOr_knownFalse_left (p : TriVal) : kOr .knownFalse p = p := by
  cases p <;> rfl

theorem kOr_knownFalse_right (p : TriVal) : kOr p .knownFalse = p := by
  cases p <;> rfl

/-- De Morgan's Law for Strong Kleene conjunction. -/
theorem kNot_kAnd (p q : TriVal) : kNot (kAnd p q) = kOr (kNot p) (kNot q) := by
  cases p <;> cases q <;> rfl

/-- De Morgan's Law for Strong Kleene disjunction. -/
theorem kNot_kOr (p q : TriVal) : kNot (kOr p q) = kAnd (kNot p) (kNot q) := by
  cases p <;> cases q <;> rfl

/-- Distributivity of `kAnd` over `kOr`. -/
theorem kAnd_kOr_distrib_left (p q r : TriVal) :
    kAnd p (kOr q r) = kOr (kAnd p q) (kAnd p r) := by
  cases p <;> cases q <;> cases r <;> rfl

/-- Distributivity of `kOr` over `kAnd`. -/
theorem kOr_kAnd_distrib_left (p q r : TriVal) :
    kOr p (kAnd q r) = kAnd (kOr p q) (kOr p r) := by
  cases p <;> cases q <;> cases r <;> rfl

/-- Open-textured judgments do NOT satisfy excluded middle prior to judicial
determination (Hartian open texture / c. 1608 §1 moral certitude). -/
theorem kOr_open_kNot_open :
    kOr .openPrudential (kNot .openPrudential) = .openPrudential := rfl

/-! ### Information-Monotonicity & Truth-Monotonicity of All Kleene Connectives -/

theorem kNot_monotone {p₁ p₂ : TriVal} (hp : p₁.refines p₂ = true) :
    (kNot p₁).refines (kNot p₂) = true := by
  cases p₁ <;> cases p₂ <;> simp_all [refines, kNot]

theorem kAnd_monotone {p₁ p₂ q₁ q₂ : TriVal}
    (hp : p₁.refines p₂ = true) (hq : q₁.refines q₂ = true) :
    (kAnd p₁ q₁).refines (kAnd p₂ q₂) = true := by
  cases p₁ <;> cases p₂ <;> cases q₁ <;> cases q₂ <;> simp_all [refines, kAnd]

theorem kOr_monotone {p₁ p₂ q₁ q₂ : TriVal}
    (hp : p₁.refines p₂ = true) (hq : q₁.refines q₂ = true) :
    (kOr p₁ q₁).refines (kOr p₂ q₂) = true := by
  cases p₁ <;> cases p₂ <;> cases q₁ <;> cases q₂ <;> simp_all [refines, kOr]

theorem kImplies_monotone {p₁ p₂ q₁ q₂ : TriVal}
    (hp : p₁.refines p₂ = true) (hq : q₁.refines q₂ = true) :
    (kImplies p₁ q₁).refines (kImplies p₂ q₂) = true :=
  kOr_monotone (kNot_monotone hp) hq

theorem kNot_truthAntitone {p₁ p₂ : TriVal} (hp : p₁.truthLe p₂ = true) :
    (kNot p₂).truthLe (kNot p₁) = true := by
  cases p₁ <;> cases p₂ <;> simp_all [truthLe, truthRank, kNot]

theorem kAnd_truthMonotone {p₁ p₂ q₁ q₂ : TriVal}
    (hp : p₁.truthLe p₂ = true) (hq : q₁.truthLe q₂ = true) :
    (kAnd p₁ q₁).truthLe (kAnd p₂ q₂) = true := by
  cases p₁ <;> cases p₂ <;> cases q₁ <;> cases q₂ <;> simp_all [truthLe, truthRank, kAnd]

theorem kOr_truthMonotone {p₁ p₂ q₁ q₂ : TriVal}
    (hp : p₁.truthLe p₂ = true) (hq : q₁.truthLe q₂ = true) :
    (kOr p₁ q₁).truthLe (kOr p₂ q₂) = true := by
  cases p₁ <;> cases p₂ <;> cases q₁ <;> cases q₂ <;> simp_all [truthLe, truthRank, kOr]

/-- Pointwise information refinement on lists of `TriVal`s. -/
def listRefines : List TriVal → List TriVal → Bool
  | [], [] => true
  | x :: xs, y :: ys => x.refines y && listRefines xs ys
  | _, _ => false

theorem kAll_monotone {xs ys : List TriVal} (h : listRefines xs ys = true) :
    (kAll xs).refines (kAll ys) = true := by
  induction xs generalizing ys with
  | nil =>
    cases ys with
    | nil => rfl
    | cons _ _ => simp [listRefines] at h
  | cons x xs ih =>
    cases ys with
    | nil => simp [listRefines] at h
    | cons y ys =>
      simp [listRefines] at h
      exact kAnd_monotone h.1 (ih h.2)

theorem kAny_monotone {xs ys : List TriVal} (h : listRefines xs ys = true) :
    (kAny xs).refines (kAny ys) = true := by
  induction xs generalizing ys with
  | nil =>
    cases ys with
    | nil => rfl
    | cons _ _ => simp [listRefines] at h
  | cons x xs ih =>
    cases ys with
    | nil => simp [listRefines] at h
    | cons y ys =>
      simp [listRefines] at h
      exact kOr_monotone h.1 (ih h.2)

/-! ### Exact Classical-Completion Soundness Meta-Theorems -/

theorem ofBool_inj {a b : Bool} (h : ofBool a = ofBool b) : a = b := by
  cases a <;> cases b <;> simp [ofBool] at h ⊢

theorem ofBool_kNot (b : Bool) : kNot (ofBool b) = ofBool (!b) := by
  cases b <;> rfl

theorem ofBool_kAnd (a b : Bool) : kAnd (ofBool a) (ofBool b) = ofBool (a && b) := by
  cases a <;> cases b <;> rfl

theorem ofBool_kOr (a b : Bool) : kOr (ofBool a) (ofBool b) = ofBool (a || b) := by
  cases a <;> cases b <;> rfl

theorem ofBool_kImplies (a b : Bool) :
    kImplies (ofBool a) (ofBool b) = ofBool (!a || b) := by
  cases a <;> cases b <;> rfl

/-- **Fundamental Classical-Completion Soundness Meta-Theorem**:
For ANY partial state `p` refined by `q` (`ref p q`) and ANY information-monotone
evaluator `f`, if `f p = ofBool r` (i.e., black-letter law already determines the
ruling), then `f q = ofBool r` for EVERY refinement/completion `q`! -/
theorem determined_implies_invariant_under_all_completions
    {α : Type} {ref : α → α → Prop} {f : α → TriVal}
    (hmono : ∀ x y, ref x y → (f x).refines (f y) = true)
    {x y : α} {r : Bool}
    (href : ref x y) (hdet : f x = ofBool r) :
    f y = ofBool r := by
  have h := hmono x y href
  rw [hdet] at h
  exact (ofBool_refines_iff r (f y)).mp h

/-- Scalar specialization of `determined_implies_invariant_under_all_completions`:
if `p.refines (ofBool b) = true` and `f : TriVal → TriVal` is monotone with
`f p = ofBool r`, then `f (ofBool b) = ofBool r`. -/
theorem scalar_determined_invariant_under_completion
    {f : TriVal → TriVal}
    (hmono : ∀ x y, x.refines y = true → (f x).refines (f y) = true)
    {p : TriVal} {b r : Bool}
    (href : p.refines (ofBool b) = true) (hdet : f p = ofBool r) :
    f (ofBool b) = ofBool r :=
  determined_implies_invariant_under_all_completions
    (ref := fun x y => x.refines y = true) hmono href hdet

end TriVal

/-! ## Section 2: Generic Minimal Decision-Pivot & Sensitivity Engine -/

/-- Truth-order polarity of an evaluator with respect to an individual open-textured
factor (either positive/monotone or negative/antitone in `TriVal.truthLe`). -/
inductive FactorPolarity where
  | positive
  | negative
  deriving DecidableEq, Repr, BEq

/-- Generic sensitivity model pairing a 3-valued canonical evaluator `eval` with
a finite list of inspectable/updatable open-textured prudential factors `κ`. -/
structure SensitivityModel (α κ : Type) where
  eval : α → TriVal
  factors : List κ
  getFactor : α → κ → TriVal
  setFactor : α → κ → TriVal → α

namespace SensitivityModel

/-- A factor `k` is an **active decision pivot** (legal hinge) in state `s` iff:
1. The overall ruling is currently unsettled (`m.eval s = .openPrudential`),
2. Factor `k` is currently unsettled (`m.getFactor s k = .openPrudential`), AND
3. Resolving `k` to `.knownTrue` vs. `.knownFalse` yields strictly distinct
   legal outcomes. -/
def isPivot {α κ : Type} (m : SensitivityModel α κ) (s : α) (k : κ) : Bool :=
  decide (m.eval s = .openPrudential) &&
  decide (m.getFactor s k = .openPrudential) &&
  decide (m.eval (m.setFactor s k .knownTrue) ≠ m.eval (m.setFactor s k .knownFalse))

/-- A factor `k` is a **complete decision hinge** in state `s` iff it is an
active pivot whose `.knownTrue` and `.knownFalse` resolutions produce opposite
*determined* legal verdicts (no other open factor remains blocking either branch). -/
def isCompleteHinge {α κ : Type} (m : SensitivityModel α κ) (s : α) (k : κ) : Bool :=
  m.isPivot s k &&
  (m.eval (m.setFactor s k .knownTrue)).isDetermined &&
  (m.eval (m.setFactor s k .knownFalse)).isDetermined

/-- Computes the exact list of active decision pivots in state `s`. -/
def computePivots {α κ : Type} (m : SensitivityModel α κ) (s : α) : List κ :=
  m.factors.filter (m.isPivot s)

/-- **Meta-Theorem 1 (Determined ⇒ Zero Pivots)**: Whenever black-letter law
strictly determines the case (`m.eval s ≠ .openPrudential`), there are ZERO
active prudential pivots (`m.computePivots s = []`). -/
theorem determined_implies_zero_pivots {α κ : Type} (m : SensitivityModel α κ)
    (s : α) (hdet : m.eval s ≠ .openPrudential) :
    m.computePivots s = [] := by
  unfold computePivots
  induction m.factors with
  | nil => rfl
  | cons k ks ih =>
    have hfalse : m.isPivot s k = false := by
      simp [isPivot, hdet]
    simp [List.filter, hfalse, ih]

/-- **Meta-Theorem 2 (All Factors Determined ⇒ Zero Pivots)**: If every listed
open-textured factor is already settled, `m.computePivots s = []`. -/
theorem all_factors_determined_implies_zero_pivots {α κ : Type}
    (m : SensitivityModel α κ) (s : α)
    (hall : ∀ k ∈ m.factors, (m.getFactor s k).isDetermined = true) :
    m.computePivots s = [] := by
  unfold computePivots
  exact List.filter_eq_nil_iff.mpr (fun k hk => by
    have hkdet : (m.getFactor s k).isDetermined = true := hall k hk
    have hne : m.getFactor s k ≠ .openPrudential :=
      (TriVal.isDetermined_iff_ne_open _).mp hkdet
    simp [isPivot, hne])

/-- **Meta-Theorem 3 (Pivot Characterization)**: Membership in `computePivots`
certifies that the case is open, the factor is open, and setting it true vs.
false strictly distinguishes the ruling. -/
theorem mem_computePivots_iff {α κ : Type} (m : SensitivityModel α κ)
    (s : α) (k : κ) :
    k ∈ m.computePivots s ↔
      k ∈ m.factors ∧
      m.eval s = .openPrudential ∧
      m.getFactor s k = .openPrudential ∧
      m.eval (m.setFactor s k .knownTrue) ≠ m.eval (m.setFactor s k .knownFalse) := by
  simp [computePivots, List.mem_filter, isPivot, and_assoc]

/-- **Meta-Theorem 4 (Every Active Pivot Has a Resolving Direction)**: For any
active pivot `k ∈ m.computePivots s`, at least one of `.knownTrue` or
`.knownFalse` strictly settles the open ruling to a determined verdict. -/
theorem pivot_has_determined_resolution {α κ : Type} (m : SensitivityModel α κ)
    (s : α) (k : κ) (hpiv : k ∈ m.computePivots s) :
    (m.eval (m.setFactor s k .knownTrue)).isDetermined = true ∨
    (m.eval (m.setFactor s k .knownFalse)).isDetermined = true := by
  have hneq := ((mem_computePivots_iff m s k).mp hpiv).2.2.2
  cases ht : m.eval (m.setFactor s k .knownTrue) <;>
    cases hf : m.eval (m.setFactor s k .knownFalse) <;>
    simp_all [TriVal.isDetermined]

/-- A `SensitivityModel` is **well-behaved on factor `k` with polarity `pol`**
when:
1. Setting `k` back to its current value leaves `s` unchanged (`set_get`);
2. Updating `k` to a more informed value is information-monotone (`info_mono`);
3. Updating `k` is unate (either positive or negative) in the bilattice truth
   order (`truth_unate`). -/
structure WellBehavedOn {α κ : Type} (m : SensitivityModel α κ)
    (k : κ) (pol : FactorPolarity) : Prop where
  set_get : ∀ s, m.setFactor s k (m.getFactor s k) = s
  info_mono : ∀ s v, (m.getFactor s k).refines v = true →
    (m.eval s).refines (m.eval (m.setFactor s k v)) = true
  truth_unate : ∀ s v₁ v₂, v₁.truthLe v₂ = true →
    match pol with
    | .positive => (m.eval (m.setFactor s k v₁)).truthLe (m.eval (m.setFactor s k v₂)) = true
    | .negative => (m.eval (m.setFactor s k v₂)).truthLe (m.eval (m.setFactor s k v₁)) = true

/-- **Meta-Theorem 5 (Bilattice Non-Pivot Invariance — Soundness of Non-Pivots)**:
For ANY well-behaved factor `k ∈ m.factors` that is NOT in `m.computePivots s`,
refining `k` to ANY compatible value `v` leaves `m.eval` completely UNCHANGED! -/
theorem non_pivot_resolution_invariant {α κ : Type} (m : SensitivityModel α κ)
    (s : α) (k : κ) (pol : FactorPolarity) (v : TriVal)
    (hw : m.WellBehavedOn k pol)
    (hmem : k ∈ m.factors)
    (hnotpiv : k ∉ m.computePivots s)
    (href : (m.getFactor s k).refines v = true) :
    m.eval (m.setFactor s k v) = m.eval s := by
  by_cases hopen : m.eval s = .openPrudential
  · by_cases hkopen : m.getFactor s k = .openPrudential
    · -- Both overall outcome and factor k are open; since k is not a pivot,
      -- setting k to knownTrue and knownFalse yield the exact same outcome.
      have heq_ends :
          m.eval (m.setFactor s k .knownTrue) = m.eval (m.setFactor s k .knownFalse) :=
        Decidable.byContradiction (fun hneq =>
          hnotpiv ((mem_computePivots_iff m s k).mpr ⟨hmem, hopen, hkopen, hneq⟩))
      -- By bilattice truth-order unateness, every v ∈ {knownFalse, openPrudential, knownTrue}
      -- is sandwiched between the endpoints, hence equals both endpoints AND equals m.eval s!
      have h_sand : ∀ u : TriVal,
          m.eval (m.setFactor s k u) = m.eval (m.setFactor s k .knownFalse) := by
        intro u
        have hlo := hw.truth_unate s .knownFalse u (TriVal.knownFalse_truthLe_all u)
        have hhi := hw.truth_unate s u .knownTrue (TriVal.all_truthLe_knownTrue u)
        cases pol with
        | positive =>
          dsimp at hlo hhi
          rw [heq_ends] at hhi
          exact TriVal.truthLe_antisymm hhi hlo
        | negative =>
          dsimp at hlo hhi
          rw [heq_ends] at hhi
          exact TriVal.truthLe_antisymm hlo hhi
      have hv := h_sand v
      have hs0 := h_sand (m.getFactor s k)
      rw [hw.set_get s] at hs0
      rw [hv, ← hs0]
    · -- Factor k is already determined, so refines forces v = getFactor s k.
      have hdetk : (m.getFactor s k).isDetermined = true :=
        (TriVal.isDetermined_iff_ne_open _).mpr hkopen
      have hv_eq : v = m.getFactor s k := TriVal.determined_maximal hdetk href
      rw [hv_eq, hw.set_get s]
  · -- Overall ruling is already determined; information monotonicity freezes it.
    have hdet : (m.eval s).isDetermined = true :=
      (TriVal.isDetermined_iff_ne_open _).mpr hopen
    exact TriVal.determined_maximal hdet (hw.info_mono s v href)

end SensitivityModel

/-! ## Section 3: Domain A — Matrimony Open-Texture Evaluator & Pivot Engine (cc. 1084–1103) -/

/-- Open-textured judicial consent grounds in matrimonial nullity trials
(cc. 1095 nn. 2°–3°, 1101 §2, 1103). -/
inductive MarriageOpenFactor where
  /-- c. 1095 n. 2°: Grave defect of discretion of judgment. -/
  | lackOfDiscretion_c1095_2
  /-- c. 1095 n. 3°: Incapacity to assume essential obligations for causes of
  a psychic nature. -/
  | psychicIncapacity_c1095_3
  /-- c. 1103: Force or grave fear inflicted from without. -/
  | graveFear_c1103
  /-- c. 1101 §2: Total or partial simulation excluding marriage or an essential
  element/property. -/
  | simulation_c1101_2
  deriving DecidableEq, Repr, BEq

/-- Matrimonial validity case combining black-letter objective canonical facts
(`Bool`, cc. 1084, 1085, 1091, 1108/1117) with open-textured judicial consent
facts (`TriVal`, cc. 1095, 1101 §2, 1103). -/
structure OpenMarriageCase where
  /-- c. 1085: Prior valid marriage bond (*ligamen*). -/
  hasPriorBond : Bool
  /-- c. 1084: Antecedent and perpetual impotence. -/
  hasPerpetualImpotence : Bool
  /-- c. 1091: Undispensed diriment impediment of consanguinity. -/
  hasUndispensedConsanguinity : Bool
  /-- cc. 1108, 1117: Canonical form satisfied (or not required / dispensed). -/
  formSatisfied : Bool
  /-- c. 1095 n. 2°: Open-textured judicial judgment on grave defect of discretion. -/
  lackOfDiscretion : TriVal
  /-- c. 1095 n. 3°: Open-textured judicial judgment on psychic incapacity. -/
  psychicIncapacity : TriVal
  /-- c. 1103: Open-textured judicial judgment on grave fear. -/
  graveFear : TriVal
  /-- c. 1101 §2: Open-textured judicial judgment on simulation. -/
  simulation : TriVal
  deriving DecidableEq, Repr, BEq

/-- Classical fully-determined matrimonial case (all judicial facts resolved to `Bool`). -/
structure ClassicalMarriageCase where
  hasPriorBond : Bool
  hasPerpetualImpotence : Bool
  hasUndispensedConsanguinity : Bool
  formSatisfied : Bool
  lackOfDiscretion : Bool
  psychicIncapacity : Bool
  graveFear : Bool
  simulation : Bool
  deriving DecidableEq, Repr, BEq

/-- Embeds a classical matrimonial case into `OpenMarriageCase`. -/
def OpenMarriageCase.ofClassical (c : ClassicalMarriageCase) : OpenMarriageCase where
  hasPriorBond := c.hasPriorBond
  hasPerpetualImpotence := c.hasPerpetualImpotence
  hasUndispensedConsanguinity := c.hasUndispensedConsanguinity
  formSatisfied := c.formSatisfied
  lackOfDiscretion := TriVal.ofBool c.lackOfDiscretion
  psychicIncapacity := TriVal.ofBool c.psychicIncapacity
  graveFear := TriVal.ofBool c.graveFear
  simulation := TriVal.ofBool c.simulation

/-- Classical two-valued matrimonial validity evaluator. -/
def evalMarriageClassical (c : ClassicalMarriageCase) : Bool :=
  !c.hasPriorBond && !c.hasPerpetualImpotence &&
  !c.hasUndispensedConsanguinity && c.formSatisfied &&
  !c.lackOfDiscretion && !c.psychicIncapacity && !c.graveFear && !c.simulation

/-- Information refinement order on `OpenMarriageCase`: black-letter objective
facts are fixed identically while each open-textured `TriVal` refines under `⊑ₖ`. -/
def OpenMarriageCase.refines (c₁ c₂ : OpenMarriageCase) : Bool :=
  decide (c₁.hasPriorBond = c₂.hasPriorBond) &&
  decide (c₁.hasPerpetualImpotence = c₂.hasPerpetualImpotence) &&
  decide (c₁.hasUndispensedConsanguinity = c₂.hasUndispensedConsanguinity) &&
  decide (c₁.formSatisfied = c₂.formSatisfied) &&
  c₁.lackOfDiscretion.refines c₂.lackOfDiscretion &&
  c₁.psychicIncapacity.refines c₂.psychicIncapacity &&
  c₁.graveFear.refines c₂.graveFear &&
  c₁.simulation.refines c₂.simulation

/-- Strong Kleene ($K_3$) 3-valued matrimonial validity evaluator. -/
def evalMarriageTri (c : OpenMarriageCase) : TriVal :=
  let blackLetterValid : TriVal :=
    TriVal.ofBool
      (!c.hasPriorBond && !c.hasPerpetualImpotence &&
       !c.hasUndispensedConsanguinity && c.formSatisfied)
  let consentValid : TriVal :=
    TriVal.kAnd (TriVal.kNot c.lackOfDiscretion)
      (TriVal.kAnd (TriVal.kNot c.psychicIncapacity)
        (TriVal.kAnd (TriVal.kNot c.graveFear) (TriVal.kNot c.simulation)))
  TriVal.kAnd blackLetterValid consentValid

theorem evalMarriageTri_ofClassical (c : ClassicalMarriageCase) :
    evalMarriageTri (OpenMarriageCase.ofClassical c) =
      TriVal.ofBool (evalMarriageClassical c) := by
  simp only [evalMarriageTri, OpenMarriageCase.ofClassical, evalMarriageClassical,
    TriVal.ofBool_kNot, TriVal.ofBool_kAnd, Bool.and_assoc]

/-- **Soundness / Monotonicity Theorem (Domain A)**: `evalMarriageTri` is
strictly monotone across ALL information refinements `c₁ ⊑ c₂`. -/
theorem evalMarriageTri_monotone {c₁ c₂ : OpenMarriageCase}
    (href : c₁.refines c₂ = true) :
    (evalMarriageTri c₁).refines (evalMarriageTri c₂) = true := by
  simp [OpenMarriageCase.refines] at href
  rcases href with ⟨⟨⟨⟨⟨⟨⟨h1, h2⟩, h3⟩, h4⟩, h5⟩, h6⟩, h7⟩, h8⟩
  unfold evalMarriageTri
  rw [h1, h2, h3, h4]
  exact TriVal.kAnd_monotone (TriVal.refines_refl _)
    (TriVal.kAnd_monotone (TriVal.kNot_monotone h5)
      (TriVal.kAnd_monotone (TriVal.kNot_monotone h6)
        (TriVal.kAnd_monotone (TriVal.kNot_monotone h7) (TriVal.kNot_monotone h8))))

/-- **Classical-Completion Soundness (Domain A)**: Whenever `evalMarriageTri c`
returns a determined verdict `ofBool r`, EVERY classical completion `b` of `c`
yields `evalMarriageClassical b = r`! -/
theorem evalMarriageTri_classical_sound {c : OpenMarriageCase}
    {b : ClassicalMarriageCase} {r : Bool}
    (href : c.refines (OpenMarriageCase.ofClassical b) = true)
    (hdet : evalMarriageTri c = TriVal.ofBool r) :
    evalMarriageClassical b = r := by
  have h := TriVal.determined_implies_invariant_under_all_completions
    (ref := fun x y => OpenMarriageCase.refines x y = true)
    (fun _ _ hr => evalMarriageTri_monotone hr) href hdet
  rw [evalMarriageTri_ofClassical] at h
  exact TriVal.ofBool_inj h

/-- Complete list of all 4 matrimonial open-textured factors. -/
def allMarriageOpenFactors : List MarriageOpenFactor :=
  [ .lackOfDiscretion_c1095_2
  , .psychicIncapacity_c1095_3
  , .graveFear_c1103
  , .simulation_c1101_2
  ]

def OpenMarriageCase.getFactor (c : OpenMarriageCase) : MarriageOpenFactor → TriVal
  | .lackOfDiscretion_c1095_2 => c.lackOfDiscretion
  | .psychicIncapacity_c1095_3 => c.psychicIncapacity
  | .graveFear_c1103 => c.graveFear
  | .simulation_c1101_2 => c.simulation

def OpenMarriageCase.setFactor (c : OpenMarriageCase) (k : MarriageOpenFactor)
    (v : TriVal) : OpenMarriageCase :=
  match k with
  | .lackOfDiscretion_c1095_2 => { c with lackOfDiscretion := v }
  | .psychicIncapacity_c1095_3 => { c with psychicIncapacity := v }
  | .graveFear_c1103 => { c with graveFear := v }
  | .simulation_c1101_2 => { c with simulation := v }

/-- Sensitivity model instantiation for Matrimony (Domain A). -/
def marriageModel : SensitivityModel OpenMarriageCase MarriageOpenFactor where
  eval := evalMarriageTri
  factors := allMarriageOpenFactors
  getFactor := OpenMarriageCase.getFactor
  setFactor := OpenMarriageCase.setFactor

/-- Computes the exact minimal list of decisive open-textured judicial pivots
for a matrimonial case. -/
def marriagePivots (c : OpenMarriageCase) : List MarriageOpenFactor :=
  marriageModel.computePivots c

/-- Every matrimonial open-textured consent defect is well-behaved with
negative truth polarity (making a defect truer can only decrease validity). -/
theorem marriageModel_wellBehaved (k : MarriageOpenFactor) :
    marriageModel.WellBehavedOn k .negative where
  set_get := by
    intro c
    cases k <;> cases c <;> rfl
  info_mono := by
    intro c v hv
    cases k <;>
      exact evalMarriageTri_monotone (by
        simp [marriageModel, OpenMarriageCase.refines, OpenMarriageCase.setFactor,
          OpenMarriageCase.getFactor, TriVal.refines_refl] at hv ⊢
        exact hv)
  truth_unate := by
    intro c v₁ v₂ hle
    cases k <;> dsimp [marriageModel, evalMarriageTri, OpenMarriageCase.setFactor]
    · exact TriVal.kAnd_truthMonotone (TriVal.truthLe_refl _)
        (TriVal.kAnd_truthMonotone (TriVal.kNot_truthAntitone hle) (TriVal.truthLe_refl _))
    · exact TriVal.kAnd_truthMonotone (TriVal.truthLe_refl _)
        (TriVal.kAnd_truthMonotone (TriVal.truthLe_refl _)
          (TriVal.kAnd_truthMonotone (TriVal.kNot_truthAntitone hle) (TriVal.truthLe_refl _)))
    · exact TriVal.kAnd_truthMonotone (TriVal.truthLe_refl _)
        (TriVal.kAnd_truthMonotone (TriVal.truthLe_refl _)
          (TriVal.kAnd_truthMonotone (TriVal.truthLe_refl _)
            (TriVal.kAnd_truthMonotone (TriVal.kNot_truthAntitone hle) (TriVal.truthLe_refl _))))
    · exact TriVal.kAnd_truthMonotone (TriVal.truthLe_refl _)
        (TriVal.kAnd_truthMonotone (TriVal.truthLe_refl _)
          (TriVal.kAnd_truthMonotone (TriVal.truthLe_refl _)
            (TriVal.kAnd_truthMonotone (TriVal.truthLe_refl _) (TriVal.kNot_truthAntitone hle))))

/-- **Soundness of Non-Pivots (Domain A)**: Fixing any matrimonial open-textured
factor NOT in `marriagePivots c` leaves `evalMarriageTri` completely unchanged! -/
theorem marriage_non_pivot_invariant (c : OpenMarriageCase)
    (k : MarriageOpenFactor) (v : TriVal)
    (hnotpiv : k ∉ marriagePivots c)
    (href : (c.getFactor k).refines v = true) :
    evalMarriageTri (c.setFactor k v) = evalMarriageTri c := by
  have hmem : k ∈ allMarriageOpenFactors := by
    cases k <;> simp [allMarriageOpenFactors]
  exact marriageModel.non_pivot_resolution_invariant c k .negative v
    (marriageModel_wellBehaved k) hmem hnotpiv href

/-- **Theorem A1 (Black-Letter Impediment / Form Override)**: If ANY objective
black-letter invalidity ground holds (`hasPriorBond`, `hasPerpetualImpotence`,
`hasUndispensedConsanguinity`, or `!formSatisfied`), then `evalMarriageTri c = .knownFalse`
and `marriagePivots c = []` — EVEN IF all 4 open-textured judicial consent facts
are `.openPrudential`! -/
theorem black_letter_impediment_overrides_all_open_texture (c : OpenMarriageCase)
    (hbl : c.hasPriorBond = true ∨
           c.hasPerpetualImpotence = true ∨
           c.hasUndispensedConsanguinity = true ∨
           c.formSatisfied = false) :
    evalMarriageTri c = .knownFalse ∧ marriagePivots c = [] := by
  have hfalse : evalMarriageTri c = .knownFalse := by
    rcases hbl with h | h | h | h <;>
      simp [evalMarriageTri, h, TriVal.ofBool, TriVal.kAnd_knownFalse_left]
  refine ⟨hfalse, ?_⟩
  exact marriageModel.determined_implies_zero_pivots c (by
    change evalMarriageTri c ≠ .openPrudential
    rw [hfalse]; decide)

/-- **Theorem A2 (Exact Single-Pivot Complete Hinge — c. 1095 n. 2°)**: When
objective black-letter elements hold and ONLY `lackOfDiscretion` is open (the
other 3 defects are `.knownFalse`), `evalMarriageTri c = .openPrudential`,
`marriagePivots c = [.lackOfDiscretion_c1095_2]`, and it is a complete hinge. -/
theorem single_open_discretion_exact_pivot (c : OpenMarriageCase)
    (hbond : c.hasPriorBond = false)
    (himp : c.hasPerpetualImpotence = false)
    (hcons : c.hasUndispensedConsanguinity = false)
    (hform : c.formSatisfied = true)
    (hdisc : c.lackOfDiscretion = .openPrudential)
    (hpsy : c.psychicIncapacity = .knownFalse)
    (hfear : c.graveFear = .knownFalse)
    (hsim : c.simulation = .knownFalse) :
    evalMarriageTri c = .openPrudential ∧
    marriagePivots c = [.lackOfDiscretion_c1095_2] ∧
    marriageModel.isCompleteHinge c .lackOfDiscretion_c1095_2 = true := by
  cases c
  simp only at hbond himp hcons hform hdisc hpsy hfear hsim
  subst hbond himp hcons hform hdisc hpsy hfear hsim
  decide

/-- **Theorem A3 (Two Simultaneous Open Defects Are Both One-Sided Veto Pivots)**:
When both `lackOfDiscretion` (c. 1095 n. 2°) and `graveFear` (c. 1103) are open
(others `.knownFalse`, black-letter elements valid), BOTH appear in
`marriagePivots`, neither is a complete hinge alone, yet confirming either one
unilaterally determines invalidity (`.knownFalse`). -/
theorem two_open_defects_both_veto_pivots (c : OpenMarriageCase)
    (hbond : c.hasPriorBond = false)
    (himp : c.hasPerpetualImpotence = false)
    (hcons : c.hasUndispensedConsanguinity = false)
    (hform : c.formSatisfied = true)
    (hdisc : c.lackOfDiscretion = .openPrudential)
    (hpsy : c.psychicIncapacity = .knownFalse)
    (hfear : c.graveFear = .openPrudential)
    (hsim : c.simulation = .knownFalse) :
    marriagePivots c = [.lackOfDiscretion_c1095_2, .graveFear_c1103] ∧
    marriageModel.isCompleteHinge c .lackOfDiscretion_c1095_2 = false ∧
    evalMarriageTri (c.setFactor .lackOfDiscretion_c1095_2 .knownTrue) = .knownFalse ∧
    evalMarriageTri (c.setFactor .graveFear_c1103 .knownTrue) = .knownFalse := by
  cases c
  simp only at hbond himp hcons hform hdisc hpsy hfear hsim
  subst hbond himp hcons hform hdisc hpsy hfear hsim
  decide

/-- **Theorem A4 (Confirmed Defect Moots Remaining Open Texture)**: Once a
single consent defect (e.g., c. 1101 §2 simulation) is established as
`.knownTrue`, the marriage is `.knownFalse` with ZERO pivots, regardless of any
other open-textured judicial grounds. -/
theorem confirmed_simulation_moots_all_other_open_defects (c : OpenMarriageCase)
    (hsim : c.simulation = .knownTrue) :
    evalMarriageTri c = .knownFalse ∧ marriagePivots c = [] := by
  have hfalse : evalMarriageTri c = .knownFalse := by
    simp [evalMarriageTri, hsim, TriVal.kNot, TriVal.kAnd_knownFalse_right]
  refine ⟨hfalse, ?_⟩
  exact marriageModel.determined_implies_zero_pivots c (by
    change evalMarriageTri c ≠ .openPrudential
    rw [hfalse]; decide)

/-! ## Section 4: Domain B — 2021 Book VI Penal *Latae Sententiae* Open-Texture Engine (cc. 11, 1321–1324) -/

/-- Open-textured judicial imputability and excusing/mitigating factors under
2021 Book VI (cc. 1321 §2, 1323 n. 4°, 1324 §1 nn. 1°, 5° & §3). -/
inductive PenalOpenFactor where
  /-- c. 1321 §2: Deliberate violation (*dolus*). -/
  | dolus_c1321_2
  /-- c. 1323 n. 4° / c. 1324 §1 n. 5° & §3: Compulsion of grave fear (always
  blocks *latae sententiae* under c. 1324 §3, even for intrinsically evil acts). -/
  | graveFear_c1324_1_5
  /-- c. 1324 §1 n. 1° & §3: Only imperfect use of reason. -/
  | imperfectUseOfReason_c1324_1_1
  deriving DecidableEq, Repr, BEq

/-- Penal *latae sententiae* evaluation case combining black-letter objective
thresholds (`isCatholic` c. 11, `age` cc. 1323 n. 1° / 1324 §1 n. 4° & §3,
`isLataeDelict` c. 1314) with open-textured judicial facts (`TriVal`). -/
structure OpenPenalCase where
  /-- c. 11: Subject to merely ecclesiastical penal law. -/
  isCatholic : Bool
  /-- cc. 1323 n. 1° (< 16) & 1324 §1 n. 4°, §3 (16–17): Age in completed years;
  anyone with `age < 18` can NEVER incur a *latae sententiae* penalty! -/
  age : Nat
  /-- c. 1314: Whether the committed delict carries a *latae sententiae* penalty. -/
  isLataeDelict : Bool
  /-- c. 1321 §2: Open-textured judicial judgment on deliberate *dolus*. -/
  hasDolus : TriVal
  /-- c. 1323 n. 4° / c. 1324 §1 n. 5° & §3: Open-textured judicial judgment
  on grave fear. -/
  actedUnderGraveFear : TriVal
  /-- c. 1324 §1 n. 1° & §3: Open-textured judicial judgment on imperfect use
  of reason. -/
  imperfectUseOfReason : TriVal
  deriving DecidableEq, Repr, BEq

/-- Classical fully-determined penal *latae sententiae* case. -/
structure ClassicalPenalCase where
  isCatholic : Bool
  age : Nat
  isLataeDelict : Bool
  hasDolus : Bool
  actedUnderGraveFear : Bool
  imperfectUseOfReason : Bool
  deriving DecidableEq, Repr, BEq

def OpenPenalCase.ofClassical (c : ClassicalPenalCase) : OpenPenalCase where
  isCatholic := c.isCatholic
  age := c.age
  isLataeDelict := c.isLataeDelict
  hasDolus := TriVal.ofBool c.hasDolus
  actedUnderGraveFear := TriVal.ofBool c.actedUnderGraveFear
  imperfectUseOfReason := TriVal.ofBool c.imperfectUseOfReason

def evalLataeClassical (c : ClassicalPenalCase) : Bool :=
  c.isCatholic && decide (c.age ≥ 18) && c.isLataeDelict &&
  c.hasDolus && !c.actedUnderGraveFear && !c.imperfectUseOfReason

def OpenPenalCase.refines (c₁ c₂ : OpenPenalCase) : Bool :=
  decide (c₁.isCatholic = c₂.isCatholic) &&
  decide (c₁.age = c₂.age) &&
  decide (c₁.isLataeDelict = c₂.isLataeDelict) &&
  c₁.hasDolus.refines c₂.hasDolus &&
  c₁.actedUnderGraveFear.refines c₂.actedUnderGraveFear &&
  c₁.imperfectUseOfReason.refines c₂.imperfectUseOfReason

/-- Strong Kleene ($K_3$) 3-valued evaluator for incurring a *latae sententiae*
penalty under 2021 Book VI (cc. 11, 1314, 1321–1324). -/
def evalLataeTri (c : OpenPenalCase) : TriVal :=
  let blackLetterSubject : TriVal :=
    TriVal.ofBool (c.isCatholic && decide (c.age ≥ 18) && c.isLataeDelict)
  let judicialConditions : TriVal :=
    TriVal.kAnd c.hasDolus
      (TriVal.kAnd (TriVal.kNot c.actedUnderGraveFear)
                   (TriVal.kNot c.imperfectUseOfReason))
  TriVal.kAnd blackLetterSubject judicialConditions

theorem evalLataeTri_ofClassical (c : ClassicalPenalCase) :
    evalLataeTri (OpenPenalCase.ofClassical c) =
      TriVal.ofBool (evalLataeClassical c) := by
  simp only [evalLataeTri, OpenPenalCase.ofClassical, evalLataeClassical,
    TriVal.ofBool_kNot, TriVal.ofBool_kAnd, Bool.and_assoc]
  rfl

/-- **Soundness / Monotonicity Theorem (Domain B)**: `evalLataeTri` is strictly
monotone across ALL information refinements `c₁ ⊑ c₂`. -/
theorem evalLataeTri_monotone {c₁ c₂ : OpenPenalCase}
    (href : c₁.refines c₂ = true) :
    (evalLataeTri c₁).refines (evalLataeTri c₂) = true := by
  simp [OpenPenalCase.refines] at href
  rcases href with ⟨⟨⟨⟨⟨h1, h2⟩, h3⟩, h4⟩, h5⟩, h6⟩
  unfold evalLataeTri
  rw [h1, h2, h3]
  exact TriVal.kAnd_monotone (TriVal.refines_refl _)
    (TriVal.kAnd_monotone h4
      (TriVal.kAnd_monotone (TriVal.kNot_monotone h5) (TriVal.kNot_monotone h6)))

/-- **Classical-Completion Soundness (Domain B)**: Whenever `evalLataeTri c`
returns a determined verdict `ofBool r`, EVERY classical completion `b` yields
`evalLataeClassical b = r`. -/
theorem evalLataeTri_classical_sound {c : OpenPenalCase}
    {b : ClassicalPenalCase} {r : Bool}
    (href : c.refines (OpenPenalCase.ofClassical b) = true)
    (hdet : evalLataeTri c = TriVal.ofBool r) :
    evalLataeClassical b = r := by
  have h := TriVal.determined_implies_invariant_under_all_completions
    (ref := fun x y => OpenPenalCase.refines x y = true)
    (fun _ _ hr => evalLataeTri_monotone hr) href hdet
  rw [evalLataeTri_ofClassical] at h
  exact TriVal.ofBool_inj h

def allPenalOpenFactors : List PenalOpenFactor :=
  [ .dolus_c1321_2
  , .graveFear_c1324_1_5
  , .imperfectUseOfReason_c1324_1_1
  ]

def OpenPenalCase.getFactor (c : OpenPenalCase) : PenalOpenFactor → TriVal
  | .dolus_c1321_2 => c.hasDolus
  | .graveFear_c1324_1_5 => c.actedUnderGraveFear
  | .imperfectUseOfReason_c1324_1_1 => c.imperfectUseOfReason

def OpenPenalCase.setFactor (c : OpenPenalCase) (k : PenalOpenFactor)
    (v : TriVal) : OpenPenalCase :=
  match k with
  | .dolus_c1321_2 => { c with hasDolus := v }
  | .graveFear_c1324_1_5 => { c with actedUnderGraveFear := v }
  | .imperfectUseOfReason_c1324_1_1 => { c with imperfectUseOfReason := v }

/-- Sensitivity model instantiation for 2021 Book VI *latae sententiae* (Domain B). -/
def penalModel : SensitivityModel OpenPenalCase PenalOpenFactor where
  eval := evalLataeTri
  factors := allPenalOpenFactors
  getFactor := OpenPenalCase.getFactor
  setFactor := OpenPenalCase.setFactor

/-- Computes the exact minimal list of active judicial pivots for a *latae
sententiae* case. -/
def penalPivots (c : OpenPenalCase) : List PenalOpenFactor :=
  penalModel.computePivots c

def PenalOpenFactor.polarity : PenalOpenFactor → FactorPolarity
  | .dolus_c1321_2 => .positive
  | .graveFear_c1324_1_5 => .negative
  | .imperfectUseOfReason_c1324_1_1 => .negative

/-- Every penal open-textured factor is well-behaved (`dolus_c1321_2` has
positive truth polarity; `graveFear` and `imperfectUseOfReason` have negative
truth polarity). -/
theorem penalModel_wellBehaved (k : PenalOpenFactor) :
    penalModel.WellBehavedOn k k.polarity where
  set_get := by
    intro c
    cases k <;> cases c <;> rfl
  info_mono := by
    intro c v hv
    cases k <;>
      exact evalLataeTri_monotone (by
        simp [penalModel, OpenPenalCase.refines, OpenPenalCase.setFactor,
          OpenPenalCase.getFactor, TriVal.refines_refl] at hv ⊢
        exact hv)
  truth_unate := by
    intro c v₁ v₂ hle
    cases k <;> dsimp [penalModel, evalLataeTri, OpenPenalCase.setFactor, PenalOpenFactor.polarity]
    · exact TriVal.kAnd_truthMonotone (TriVal.truthLe_refl _)
        (TriVal.kAnd_truthMonotone hle (TriVal.truthLe_refl _))
    · exact TriVal.kAnd_truthMonotone (TriVal.truthLe_refl _)
        (TriVal.kAnd_truthMonotone (TriVal.truthLe_refl _)
          (TriVal.kAnd_truthMonotone (TriVal.kNot_truthAntitone hle) (TriVal.truthLe_refl _)))
    · exact TriVal.kAnd_truthMonotone (TriVal.truthLe_refl _)
        (TriVal.kAnd_truthMonotone (TriVal.truthLe_refl _)
          (TriVal.kAnd_truthMonotone (TriVal.truthLe_refl _) (TriVal.kNot_truthAntitone hle)))

/-- **Soundness of Non-Pivots (Domain B)**: Fixing any open-textured penal
factor NOT in `penalPivots c` leaves `evalLataeTri` completely unchanged! -/
theorem penal_non_pivot_invariant (c : OpenPenalCase)
    (k : PenalOpenFactor) (v : TriVal)
    (hnotpiv : k ∉ penalPivots c)
    (href : (c.getFactor k).refines v = true) :
    evalLataeTri (c.setFactor k v) = evalLataeTri c := by
  have hmem : k ∈ allPenalOpenFactors := by
    cases k <;> simp [allPenalOpenFactors]
  exact penalModel.non_pivot_resolution_invariant c k k.polarity v
    (penalModel_wellBehaved k) hmem hnotpiv href

/-- **Theorem B1 (Minor Under 18 Strictly Blocks *Latae Sententiae* Despite
Open Texture — cc. 1323 n. 1°, 1324 §1 n. 4° & §3)**: For ANY `age < 18`,
`evalLataeTri c = .knownFalse` and `penalPivots c = []`, regardless of whether
`hasDolus`, `actedUnderGraveFear`, or `imperfectUseOfReason` are `.openPrudential`! -/
theorem minor_under_18_strictly_blocks_latae_despite_open_texture
    (c : OpenPenalCase) (hage : c.age < 18) :
    evalLataeTri c = .knownFalse ∧ penalPivots c = [] := by
  have hnot18 : ¬(c.age ≥ 18) := by omega
  have hfalse : evalLataeTri c = .knownFalse := by
    simp [evalLataeTri, hnot18, TriVal.ofBool, TriVal.kAnd_knownFalse_left]
  refine ⟨hfalse, ?_⟩
  exact penalModel.determined_implies_zero_pivots c (by
    change evalLataeTri c ≠ .openPrudential
    rw [hfalse]; decide)

/-- **Theorem B2 (Non-Catholic Strictly Exempt From Ecclesiastical *Latae
Sententiae* — c. 11)**: If `c.isCatholic = false`, `evalLataeTri c = .knownFalse`
and `penalPivots c = []` regardless of all open-textured judicial facts. -/
theorem non_catholic_strictly_blocks_latae_despite_open_texture
    (c : OpenPenalCase) (hnc : c.isCatholic = false) :
    evalLataeTri c = .knownFalse ∧ penalPivots c = [] := by
  have hfalse : evalLataeTri c = .knownFalse := by
    simp [evalLataeTri, hnc, TriVal.ofBool, TriVal.kAnd_knownFalse_left]
  refine ⟨hfalse, ?_⟩
  exact penalModel.determined_implies_zero_pivots c (by
    change evalLataeTri c ≠ .openPrudential
    rw [hfalse]; decide)

/-- **Theorem B3 (Adult Disputed Grave Fear Is the Exact Sole Pivot —
c. 1324 §1 n. 5° & §3)**: For a Catholic adult (`age ≥ 18`) committing a *latae
sententiae* delict with established `hasDolus = .knownTrue`, settled
`imperfectUseOfReason = .knownFalse`, and open `actedUnderGraveFear = .openPrudential`,
`evalLataeTri c = .openPrudential`, `penalPivots c = [.graveFear_c1324_1_5]`,
and it is a complete decision hinge! -/
theorem adult_disputed_grave_fear_is_exact_pivot (c : OpenPenalCase)
    (hcath : c.isCatholic = true)
    (hage : c.age ≥ 18)
    (hdel : c.isLataeDelict = true)
    (hdol : c.hasDolus = .knownTrue)
    (hfear : c.actedUnderGraveFear = .openPrudential)
    (hreas : c.imperfectUseOfReason = .knownFalse) :
    evalLataeTri c = .openPrudential ∧
    penalPivots c = [.graveFear_c1324_1_5] ∧
    penalModel.isCompleteHinge c .graveFear_c1324_1_5 = true := by
  have h18 : decide (c.age ≥ 18) = true := decide_eq_true hage
  have heval : evalLataeTri c = .openPrudential := by
    simp [evalLataeTri, hcath, h18, hdel, hdol, hfear, hreas, TriVal.ofBool,
      TriVal.kNot, TriVal.kAnd]
  have hp_dol : penalModel.isPivot c .dolus_c1321_2 = false := by
    simp [SensitivityModel.isPivot, penalModel, OpenPenalCase.getFactor, hdol]
  have hp_reas : penalModel.isPivot c .imperfectUseOfReason_c1324_1_1 = false := by
    simp [SensitivityModel.isPivot, penalModel, OpenPenalCase.getFactor, hreas]
  have ht_fear : evalLataeTri (c.setFactor .graveFear_c1324_1_5 .knownTrue) = .knownFalse := by
    simp [evalLataeTri, OpenPenalCase.setFactor, hcath, h18, hdel, hdol, hreas,
      TriVal.ofBool, TriVal.kNot, TriVal.kAnd]
  have hf_fear : evalLataeTri (c.setFactor .graveFear_c1324_1_5 .knownFalse) = .knownTrue := by
    simp [evalLataeTri, OpenPenalCase.setFactor, hcath, h18, hdel, hdol, hreas,
      TriVal.ofBool, TriVal.kNot, TriVal.kAnd]
  have hp_fear : penalModel.isPivot c .graveFear_c1324_1_5 = true := by
    unfold SensitivityModel.isPivot
    change decide (evalLataeTri c = .openPrudential) &&
      decide (c.getFactor .graveFear_c1324_1_5 = .openPrudential) &&
      decide (evalLataeTri (c.setFactor .graveFear_c1324_1_5 .knownTrue) ≠
              evalLataeTri (c.setFactor .graveFear_c1324_1_5 .knownFalse)) = true
    rw [heval, ht_fear, hf_fear]
    simp [OpenPenalCase.getFactor, hfear]
  refine ⟨heval, ?_, ?_⟩
  · unfold penalPivots SensitivityModel.computePivots
    change allPenalOpenFactors.filter (penalModel.isPivot c) = [.graveFear_c1324_1_5]
    simp [allPenalOpenFactors, hp_dol, hp_fear, hp_reas]
  · unfold SensitivityModel.isCompleteHinge
    rw [hp_fear]
    change true && (evalLataeTri (c.setFactor .graveFear_c1324_1_5 .knownTrue)).isDetermined &&
      (evalLataeTri (c.setFactor .graveFear_c1324_1_5 .knownFalse)).isDetermined = true
    rw [ht_fear, hf_fear]
    rfl

/-- **Theorem B4 (Absence of *Dolus* Moots Fear and Reason — c. 1321 §2)**:
When `hasDolus = .knownFalse`, `evalLataeTri c = .knownFalse` and
`penalPivots c = []` even if grave fear and imperfect use of reason are open. -/
theorem no_dolus_moots_fear_and_reason (c : OpenPenalCase)
    (hno : c.hasDolus = .knownFalse) :
    evalLataeTri c = .knownFalse ∧ penalPivots c = [] := by
  have hfalse : evalLataeTri c = .knownFalse := by
    simp [evalLataeTri, hno, TriVal.kAnd_knownFalse_left, TriVal.kAnd_knownFalse_right]
  refine ⟨hfalse, ?_⟩
  exact penalModel.determined_implies_zero_pivots c (by
    change evalLataeTri c ≠ .openPrudential
    rw [hfalse]; decide)

/-! ## Section 5: Domain C — Book V Alienation Validity vs. Open-Textured Liceity (cc. 1291–1293) & Canonical Doubt Tie-Breakers (cc. 90 §2, 1060, 1608 §4) -/

/-- Open-textured prudential liceity requirements for alienation of ecclesiastical
goods under c. 1293 §1 nn. 1°–2°. -/
inductive AlienationOpenFactor where
  /-- c. 1293 §1 n. 1°: Just cause (urgent necessity, evident utility, piety,
  charity, or another grave pastoral reason). -/
  | justCause_c1293_1_1
  /-- c. 1293 §1 n. 2°: Written appraisal by experts of the asset to be alienated. -/
  | writtenExpertAppraisal_c1293_1_2
  deriving DecidableEq, Repr, BEq

/-- Alienation case separating black-letter Book V validity requirements
(cc. 1257 §1, 1291–1292 §§1–3) from open-textured liceity judgments
(c. 1293 §1 nn. 1°–2°). -/
structure OpenAlienationCase where
  /-- cc. 1257 §1, 1291: Public juridic person's stable patrimony. -/
  isPublicStablePatrimony : Bool
  assetValue : Nat
  minSum : Nat
  maxSum : Nat
  /-- c. 1292 §2: Ex-voto gift to the Church or precious artistic/historical asset. -/
  isExVotoOrPreciousArt : Bool
  /-- c. 1292 §1: Permission of the Diocesan Bishop. -/
  hasDiocesanBishopPermission : Bool
  /-- c. 1292 §1: Consent of the Diocesan Finance Council. -/
  hasFinanceCouncilConsent : Bool
  /-- c. 1292 §1: Consent of the College of Consultors. -/
  hasCollegeOfConsultorsConsent : Bool
  /-- c. 1292 §2: Permission of the Holy See (required above `maxSum` or for
  ex-voto / precious artistic or historical goods). -/
  hasHolySeePermission : Bool
  /-- c. 1292 §3: Full disclosure of any previously alienated parts of a divisible
  asset. -/
  disclosedPriorDivisibleParts : Bool
  /-- c. 1293 §1 n. 1°: Open-textured prudential judgment on just cause. -/
  hasJustCause : TriVal
  /-- c. 1293 §1 n. 2°: Open-textured assessment of expert written appraisal. -/
  hasWrittenExpertAppraisal : TriVal
  deriving DecidableEq, Repr, BEq

def OpenAlienationCase.refines (c₁ c₂ : OpenAlienationCase) : Bool :=
  decide (c₁.isPublicStablePatrimony = c₂.isPublicStablePatrimony) &&
  decide (c₁.assetValue = c₂.assetValue) &&
  decide (c₁.minSum = c₂.minSum) &&
  decide (c₁.maxSum = c₂.maxSum) &&
  decide (c₁.isExVotoOrPreciousArt = c₂.isExVotoOrPreciousArt) &&
  decide (c₁.hasDiocesanBishopPermission = c₂.hasDiocesanBishopPermission) &&
  decide (c₁.hasFinanceCouncilConsent = c₂.hasFinanceCouncilConsent) &&
  decide (c₁.hasCollegeOfConsultorsConsent = c₂.hasCollegeOfConsultorsConsent) &&
  decide (c₁.hasHolySeePermission = c₂.hasHolySeePermission) &&
  decide (c₁.disclosedPriorDivisibleParts = c₂.disclosedPriorDivisibleParts) &&
  c₁.hasJustCause.refines c₂.hasJustCause &&
  c₁.hasWrittenExpertAppraisal.refines c₂.hasWrittenExpertAppraisal

/-- Returns `true` iff the alienation triggers the formal c. 1292–1293
controls (public juridic person stable patrimony at or above `minSum`, or
ex-voto / precious artistic-historical asset). -/
def OpenAlienationCase.requiresCanonicalControls (c : OpenAlienationCase) : Bool :=
  c.isPublicStablePatrimony &&
  (decide (c.assetValue ≥ c.minSum) || c.isExVotoOrPreciousArt)

/-- **Black-Letter Alienation Validity (c. 1292 §§1–3)**: Purely determined by
objective canonical permissions, consents, thresholds, and divisible-asset
disclosure — 100% independent of open-textured `hasJustCause` and
`hasWrittenExpertAppraisal`! -/
def evalAlienationValidityTri (c : OpenAlienationCase) : TriVal :=
  if !c.requiresCanonicalControls then
    .knownTrue
  else
    let needsHolySee := decide (c.assetValue > c.maxSum) || c.isExVotoOrPreciousArt
    TriVal.ofBool (
      c.disclosedPriorDivisibleParts &&
      c.hasDiocesanBishopPermission &&
      c.hasFinanceCouncilConsent &&
      c.hasCollegeOfConsultorsConsent &&
      (!needsHolySee || c.hasHolySeePermission)
    )

/-- **Alienation Liceity (cc. 1292–1293 §1)**: Combines black-letter validity
with open-textured `hasJustCause` (c. 1293 §1 n. 1°) and
`hasWrittenExpertAppraisal` (c. 1293 §1 n. 2°). -/
def evalAlienationLiceityTri (c : OpenAlienationCase) : TriVal :=
  if !c.requiresCanonicalControls then
    .knownTrue
  else
    TriVal.kAnd (evalAlienationValidityTri c)
      (TriVal.kAnd c.hasJustCause c.hasWrittenExpertAppraisal)

theorem evalAlienationValidityTri_monotone {c₁ c₂ : OpenAlienationCase}
    (href : c₁.refines c₂ = true) :
    (evalAlienationValidityTri c₁).refines (evalAlienationValidityTri c₂) = true := by
  simp [OpenAlienationCase.refines] at href
  rcases href with ⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨h1, h2⟩, h3⟩, h4⟩, h5⟩, h6⟩, h7⟩, h8⟩, h9⟩, h10⟩, _⟩, _⟩
  unfold evalAlienationValidityTri OpenAlienationCase.requiresCanonicalControls
  rw [h1, h2, h3, h4, h5, h6, h7, h8, h9, h10]
  exact TriVal.refines_refl _

theorem evalAlienationLiceityTri_monotone {c₁ c₂ : OpenAlienationCase}
    (href : c₁.refines c₂ = true) :
    (evalAlienationLiceityTri c₁).refines (evalAlienationLiceityTri c₂) = true := by
  have hval := evalAlienationValidityTri_monotone href
  simp [OpenAlienationCase.refines] at href
  rcases href with ⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨h1, h2⟩, h3⟩, h4⟩, h5⟩, _⟩, _⟩, _⟩, _⟩, _⟩, h11⟩, h12⟩
  have hreq : c₁.requiresCanonicalControls = c₂.requiresCanonicalControls := by
    simp [OpenAlienationCase.requiresCanonicalControls, h1, h2, h3, h5]
  unfold evalAlienationLiceityTri
  rw [hreq]
  cases c₂.requiresCanonicalControls
  · rfl
  · exact TriVal.kAnd_monotone hval (TriVal.kAnd_monotone h11 h12)

def allAlienationOpenFactors : List AlienationOpenFactor :=
  [ .justCause_c1293_1_1
  , .writtenExpertAppraisal_c1293_1_2
  ]

def OpenAlienationCase.getFactor (c : OpenAlienationCase) : AlienationOpenFactor → TriVal
  | .justCause_c1293_1_1 => c.hasJustCause
  | .writtenExpertAppraisal_c1293_1_2 => c.hasWrittenExpertAppraisal

def OpenAlienationCase.setFactor (c : OpenAlienationCase) (k : AlienationOpenFactor)
    (v : TriVal) : OpenAlienationCase :=
  match k with
  | .justCause_c1293_1_1 => { c with hasJustCause := v }
  | .writtenExpertAppraisal_c1293_1_2 => { c with hasWrittenExpertAppraisal := v }

def alienationValidityModel : SensitivityModel OpenAlienationCase AlienationOpenFactor where
  eval := evalAlienationValidityTri
  factors := allAlienationOpenFactors
  getFactor := OpenAlienationCase.getFactor
  setFactor := OpenAlienationCase.setFactor

def alienationLiceityModel : SensitivityModel OpenAlienationCase AlienationOpenFactor where
  eval := evalAlienationLiceityTri
  factors := allAlienationOpenFactors
  getFactor := OpenAlienationCase.getFactor
  setFactor := OpenAlienationCase.setFactor

def alienationValidityPivots (c : OpenAlienationCase) : List AlienationOpenFactor :=
  alienationValidityModel.computePivots c

def alienationLiceityPivots (c : OpenAlienationCase) : List AlienationOpenFactor :=
  alienationLiceityModel.computePivots c

theorem alienationLiceityModel_wellBehaved (k : AlienationOpenFactor) :
    alienationLiceityModel.WellBehavedOn k .positive where
  set_get := by
    intro c
    cases k <;> cases c <;> rfl
  info_mono := by
    intro c v hv
    cases k <;>
      exact evalAlienationLiceityTri_monotone (by
        simp [alienationLiceityModel, OpenAlienationCase.refines, OpenAlienationCase.setFactor,
          OpenAlienationCase.getFactor, TriVal.refines_refl] at hv ⊢
        exact hv)
  truth_unate := by
    intro c v₁ v₂ hle
    cases k <;> dsimp [alienationLiceityModel, evalAlienationLiceityTri, OpenAlienationCase.setFactor]
    · change (if !c.requiresCanonicalControls then TriVal.knownTrue
        else (evalAlienationValidityTri c).kAnd (v₁.kAnd c.hasWrittenExpertAppraisal)).truthLe
        (if !c.requiresCanonicalControls then TriVal.knownTrue
        else (evalAlienationValidityTri c).kAnd (v₂.kAnd c.hasWrittenExpertAppraisal)) = true
      cases c.requiresCanonicalControls
      · exact TriVal.truthLe_refl _
      · exact TriVal.kAnd_truthMonotone (TriVal.truthLe_refl _)
          (TriVal.kAnd_truthMonotone hle (TriVal.truthLe_refl _))
    · change (if !c.requiresCanonicalControls then TriVal.knownTrue
        else (evalAlienationValidityTri c).kAnd (c.hasJustCause.kAnd v₁)).truthLe
        (if !c.requiresCanonicalControls then TriVal.knownTrue
        else (evalAlienationValidityTri c).kAnd (c.hasJustCause.kAnd v₂)) = true
      cases c.requiresCanonicalControls
      · exact TriVal.truthLe_refl _
      · exact TriVal.kAnd_truthMonotone (TriVal.truthLe_refl _)
          (TriVal.kAnd_truthMonotone (TriVal.truthLe_refl _) hle)

/-- **Soundness of Non-Pivots (Domain C Liceity)**: Fixing any alienation
liceity factor NOT in `alienationLiceityPivots c` leaves `evalAlienationLiceityTri`
completely unchanged! -/
theorem alienation_liceity_non_pivot_invariant (c : OpenAlienationCase)
    (k : AlienationOpenFactor) (v : TriVal)
    (hnotpiv : k ∉ alienationLiceityPivots c)
    (href : (c.getFactor k).refines v = true) :
    evalAlienationLiceityTri (c.setFactor k v) = evalAlienationLiceityTri c := by
  have hmem : k ∈ allAlienationOpenFactors := by
    cases k <;> simp [allAlienationOpenFactors]
  exact alienationLiceityModel.non_pivot_resolution_invariant c k .positive v
    (alienationLiceityModel_wellBehaved k) hmem hnotpiv href

/-- **Theorem C1 (Alienation Validity Is 100% Immune to Open Texture —
cc. 1292 vs. 1293 §1)**: Changing `hasJustCause` or `hasWrittenExpertAppraisal`
NEVER alters `evalAlienationValidityTri`, validity is ALWAYS determined, and
`alienationValidityPivots` is ALWAYS `[]`! -/
theorem alienation_validity_immune_to_open_texture (c : OpenAlienationCase)
    (jc wa : TriVal) :
    evalAlienationValidityTri { c with hasJustCause := jc, hasWrittenExpertAppraisal := wa } =
      evalAlienationValidityTri c ∧
    (evalAlienationValidityTri c).isDetermined = true ∧
    alienationValidityPivots c = [] := by
  have hdet : (evalAlienationValidityTri c).isDetermined = true := by
    have hofBool : ∀ b : Bool, (TriVal.ofBool b).isDetermined = true := fun b => by
      cases b <;> rfl
    unfold evalAlienationValidityTri
    cases c.requiresCanonicalControls
    · rfl
    · simp [hofBool]
  refine ⟨rfl, hdet, ?_⟩
  exact alienationValidityModel.determined_implies_zero_pivots c
    ((TriVal.isDetermined_iff_ne_open _).mp hdet)

/-- **Theorem C2 (Invalid Alienation Moots Open-Textured Liceity)**: If
black-letter validity fails (e.g., missing Finance Council consent or missing
Holy See permission above `maxSum`), then `evalAlienationLiceityTri c = .knownFalse`
and `alienationLiceityPivots c = []`, regardless of `hasJustCause` and
`hasWrittenExpertAppraisal`. -/
theorem invalid_alienation_moots_liceity_open_texture (c : OpenAlienationCase)
    (hinv : evalAlienationValidityTri c = .knownFalse) :
    evalAlienationLiceityTri c = .knownFalse ∧ alienationLiceityPivots c = [] := by
  have hreq : c.requiresCanonicalControls = true := by
    cases h : c.requiresCanonicalControls
    · simp [evalAlienationValidityTri, h] at hinv
    · rfl
  have hlic : evalAlienationLiceityTri c = .knownFalse := by
    simp [evalAlienationLiceityTri, hreq, hinv, TriVal.kAnd_knownFalse_left]
  refine ⟨hlic, ?_⟩
  exact alienationLiceityModel.determined_implies_zero_pivots c (by
    change evalAlienationLiceityTri c ≠ .openPrudential
    rw [hlic]; decide)

/-- **Theorem C3 (Open `justCause` Strictly Pivots Liceity While Validity Remains
Settled True — cc. 1292–1293)**: When canonical controls apply, black-letter
validity holds, written appraisal is confirmed, and ONLY `hasJustCause` is open,
validity is strictly `.knownTrue` with `0` pivots while liceity is
`.openPrudential` with exact sole complete hinge `[.justCause_c1293_1_1]`! -/
theorem valid_alienation_open_justCause_exact_liceity_pivot (c : OpenAlienationCase)
    (hreq : c.requiresCanonicalControls = true)
    (hval : evalAlienationValidityTri c = .knownTrue)
    (hjc : c.hasJustCause = .openPrudential)
    (hwa : c.hasWrittenExpertAppraisal = .knownTrue) :
    evalAlienationValidityTri c = .knownTrue ∧
    alienationValidityPivots c = [] ∧
    evalAlienationLiceityTri c = .openPrudential ∧
    alienationLiceityPivots c = [.justCause_c1293_1_1] ∧
    alienationLiceityModel.isCompleteHinge c .justCause_c1293_1_1 = true := by
  have hvp : alienationValidityPivots c = [] :=
    (alienation_validity_immune_to_open_texture c .openPrudential .openPrudential).2.2
  have hlic : evalAlienationLiceityTri c = .openPrudential := by
    simp [evalAlienationLiceityTri, hreq, hval, hjc, hwa, TriVal.kAnd]
  have ht_jc : evalAlienationLiceityTri (c.setFactor .justCause_c1293_1_1 .knownTrue) = .knownTrue := by
    unfold evalAlienationLiceityTri
    change (if !c.requiresCanonicalControls then TriVal.knownTrue
      else TriVal.kAnd (evalAlienationValidityTri c)
        (TriVal.kAnd .knownTrue c.hasWrittenExpertAppraisal)) = .knownTrue
    rw [hreq, hval, hwa]
    rfl
  have hf_jc : evalAlienationLiceityTri (c.setFactor .justCause_c1293_1_1 .knownFalse) = .knownFalse := by
    unfold evalAlienationLiceityTri
    change (if !c.requiresCanonicalControls then TriVal.knownTrue
      else TriVal.kAnd (evalAlienationValidityTri c)
        (TriVal.kAnd .knownFalse c.hasWrittenExpertAppraisal)) = .knownFalse
    rw [hreq, hval, hwa]
    rfl
  have hp_jc : alienationLiceityModel.isPivot c .justCause_c1293_1_1 = true := by
    unfold SensitivityModel.isPivot
    change decide (evalAlienationLiceityTri c = .openPrudential) &&
      decide (c.getFactor .justCause_c1293_1_1 = .openPrudential) &&
      decide (evalAlienationLiceityTri (c.setFactor .justCause_c1293_1_1 .knownTrue) ≠
              evalAlienationLiceityTri (c.setFactor .justCause_c1293_1_1 .knownFalse)) = true
    rw [hlic, ht_jc, hf_jc]
    simp [OpenAlienationCase.getFactor, hjc]
  have hp_wa : alienationLiceityModel.isPivot c .writtenExpertAppraisal_c1293_1_2 = false := by
    simp [SensitivityModel.isPivot, alienationLiceityModel, OpenAlienationCase.getFactor, hwa]
  refine ⟨hval, hvp, hlic, ?_, ?_⟩
  · unfold alienationLiceityPivots SensitivityModel.computePivots
    change allAlienationOpenFactors.filter (alienationLiceityModel.isPivot c) = [.justCause_c1293_1_1]
    simp [allAlienationOpenFactors, hp_jc, hp_wa]
  · unfold SensitivityModel.isCompleteHinge
    rw [hp_jc]
    change true &&
      (evalAlienationLiceityTri (c.setFactor .justCause_c1293_1_1 .knownTrue)).isDetermined &&
      (evalAlienationLiceityTri (c.setFactor .justCause_c1293_1_1 .knownFalse)).isDetermined = true
    rw [ht_jc, hf_jc]
    rfl

/-! ### Statutory Doubt Tie-Breakers: How Canon Law Resolves `openPrudential` (cc. 90 §2, 1060, 1608 §4) -/

/-- Statutory canonical tie-breaker rules converting an unresolved
`openPrudential` state into an actionable two-valued legal ruling:
- **Favor of validity (`resolveInFavorOfValidity`, cc. 90 §2, 1060)**: in doubt
  about the sufficiency of cause for a dispensation (c. 90 §2) or in doubt about
  the validity of a marriage (*favor matrimonii*, c. 1060), doubt resolves to
  `true` (valid)!
- **Requirement of moral certitude (`resolveRequiringMoralCertitude`, cc. 1608 §4,
  1321 §1)**: when the judge lacks moral certitude for an affirmative sentence
  of nullity or penal conviction, doubt resolves to `false` (dismiss/acquit)! -/
def resolveInFavorOfValidity : TriVal → Bool
  | .knownFalse => false
  | .openPrudential => true
  | .knownTrue => true

def resolveRequiringMoralCertitude : TriVal → Bool
  | .knownFalse => false
  | .openPrudential => false
  | .knownTrue => true

/-- **Canon 90 §§1–2 (Open-Textured Dispensation Cause)**:
- If the legislator himself (or superior) grants a dispensation from merely
  ecclesiastical law, it is **valid** regardless of whether `justCause` is
  `.knownFalse`, `.openPrudential`, or `.knownTrue`.
- If an inferior authority grants it, validity depends on `justCause`, EXCEPT
  that **c. 90 §2** (*in dubio de sufficientia causae*) resolves `.openPrudential`
  to **valid** (`true`)! -/
def dispensationValidUnderCanon90 (isLegislatorOrHigher : Bool)
    (justAndReasonableCause : TriVal) : Bool :=
  if isLegislatorOrHigher then
    true
  else
    resolveInFavorOfValidity justAndReasonableCause

/-- **Dual Statutory Tie-Breaker Contrast (cc. 90 §2 & 1060 vs. cc. 1608 §4 & 1321 §1)**:
On EVERY determined value (`ofBool b`), both tie-breakers agree identically
(`= b`), whereas on `.openPrudential` they diverge to strictly opposite classical
verdicts (`true` under *favor iuris* vs. `false` under moral-certitude burden)! -/
theorem statutory_tieBreakers_agree_on_determined_and_diverge_on_open (b : Bool) :
    resolveInFavorOfValidity (TriVal.ofBool b) = b ∧
    resolveRequiringMoralCertitude (TriVal.ofBool b) = b ∧
    resolveInFavorOfValidity .openPrudential = true ∧
    resolveRequiringMoralCertitude .openPrudential = false := by
  cases b <;> decide

theorem canon90_s2_doubt_about_cause_validates_dispensation
    (isLeg : Bool) :
    dispensationValidUnderCanon90 isLeg .openPrudential = true := by
  cases isLeg <;> rfl

theorem canon90_s1_inferior_without_cause_invalid_while_legislator_valid :
    dispensationValidUnderCanon90 false .knownFalse = false ∧
    dispensationValidUnderCanon90 true .knownFalse = true := by
  decide

end CanonLaw.OpenTexture
