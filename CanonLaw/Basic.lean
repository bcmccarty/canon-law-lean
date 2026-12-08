/-!
# Shared Canonical Foundations (`CanonLaw.Basic`)

Core types, canonical predicates, and shared kinship helpers for the Lean 4
formalization of the 1983 Code of Canon Law (*Codex Iuris Canonici*, CIC),
including the 2021 revised Book VI (*Pascite Gregem Dei*).

All definitions use pure Lean 4 standard library types with zero external
dependencies.
-/

namespace CanonLaw

/-- Biological sex of a physical person (relevant e.g. to cc. 1024, 1083 §1). -/
inductive Sex where
  | male
  | female
  deriving DecidableEq, Repr, BEq

/-- Baptismal and ecclesial status of a physical person (cc. 11, 96, 849, 1086, 1117). -/
inductive BaptismStatus where
  | unbaptized
  | baptizedCatholic
  | baptizedNonCatholic
  | receivedIntoCatholicChurch
  deriving DecidableEq, Repr, BEq

namespace BaptismStatus

/-- Returns `true` iff the person has received valid Baptism (cc. 96, 849). -/
def isBaptized : BaptismStatus → Bool
  | .unbaptized => false
  | .baptizedCatholic => true
  | .baptizedNonCatholic => true
  | .receivedIntoCatholicChurch => true

/-- Returns `true` iff the person was baptized in the Catholic Church or
received into it (c. 11). -/
def isCatholic : BaptismStatus → Bool
  | .baptizedCatholic => true
  | .receivedIntoCatholicChurch => true
  | .unbaptized => false
  | .baptizedNonCatholic => false

theorem isCatholic_implies_isBaptized (b : BaptismStatus) :
    b.isCatholic = true → b.isBaptized = true := by
  cases b <;> simp [isCatholic, isBaptized]

end BaptismStatus

/-- Canonical clerical state according to the three degrees of Holy Orders
(cc. 207 §1, 1009 §1). -/
inductive ClericalState where
  | lay
  | deacon
  | priest
  | bishop
  deriving DecidableEq, Repr, BEq

namespace ClericalState

/-- Numeric rank of clerical order (`lay = 0`, `deacon = 1`, `priest = 2`, `bishop = 3`). -/
def rank : ClericalState → Nat
  | .lay => 0
  | .deacon => 1
  | .priest => 2
  | .bishop => 3

/-- Returns `true` iff the person is a cleric (deacon, priest, or bishop; c. 266 §1). -/
def isCleric : ClericalState → Bool
  | .lay => false
  | .deacon => true
  | .priest => true
  | .bishop => true

/-- Returns `true` iff the person has received presbyteral or episcopal ordination
(cc. 900 §1, 965, 1003 §1). -/
def isPriestOrBishop : ClericalState → Bool
  | .priest => true
  | .bishop => true
  | .lay => false
  | .deacon => false

/-- Returns `true` iff the person is a consecrated bishop (c. 1012). -/
def isBishop : ClericalState → Bool
  | .bishop => true
  | .lay => false
  | .deacon => false
  | .priest => false

theorem isBishop_implies_isPriestOrBishop (c : ClericalState) :
    c.isBishop = true → c.isPriestOrBishop = true := by
  cases c <;> simp [isBishop, isPriestOrBishop]

theorem isPriestOrBishop_implies_isCleric (c : ClericalState) :
    c.isPriestOrBishop = true → c.isCleric = true := by
  cases c <;> simp [isPriestOrBishop, isCleric]

theorem isBishop_implies_isCleric (c : ClericalState) :
    c.isBishop = true → c.isCleric = true := fun h =>
  isPriestOrBishop_implies_isCleric c (isBishop_implies_isPriestOrBishop c h)

end ClericalState

/-- Ecclesiastical authority hierarchy for governance, dispensations, faculties,
and remission of censures (cc. 85–90, 134, 1078–1079, 1354–1357). -/
inductive AuthorityLevel where
  | apostolicSee
  | diocesanBishop
  | localOrdinary
  | pastor
  | delegatedPriest
  | anyPriest
  deriving DecidableEq, Repr, BEq

namespace AuthorityLevel

/-- Numeric authority rank (`anyPriest = 0` up to `apostolicSee = 5`). -/
def rank : AuthorityLevel → Nat
  | .anyPriest => 0
  | .delegatedPriest => 1
  | .pastor => 2
  | .localOrdinary => 3
  | .diocesanBishop => 4
  | .apostolicSee => 5

/-- `a.atLeast b` is `true` iff authority `a` stands at or above `b` in the hierarchy. -/
def atLeast (a b : AuthorityLevel) : Bool :=
  decide (b.rank ≤ a.rank)

/-- Returns `true` iff the authority is a Local Ordinary or higher (c. 134 §2). -/
def isLocalOrdinaryOrHigher (a : AuthorityLevel) : Bool :=
  a.atLeast .localOrdinary

instance : LE AuthorityLevel where
  le a b := a.rank ≤ b.rank

instance : LT AuthorityLevel where
  lt a b := a.rank < b.rank

instance (a b : AuthorityLevel) : Decidable (a ≤ b) :=
  inferInstanceAs (Decidable (a.rank ≤ b.rank))

instance (a b : AuthorityLevel) : Decidable (a < b) :=
  inferInstanceAs (Decidable (a.rank < b.rank))

theorem atLeast_iff_le (a b : AuthorityLevel) :
    a.atLeast b = true ↔ b ≤ a :=
  decide_eq_true_iff

theorem atLeast_refl (a : AuthorityLevel) : a.atLeast a = true := by
  rw [atLeast_iff_le]
  exact Nat.le_refl _

theorem atLeast_trans {a b c : AuthorityLevel}
    (hab : a.atLeast b = true) (hbc : b.atLeast c = true) :
    a.atLeast c = true := by
  rw [atLeast_iff_le] at hab hbc ⊢
  exact Nat.le_trans hbc hab

theorem le_apostolicSee (a : AuthorityLevel) : a ≤ .apostolicSee := by
  cases a <;> decide

theorem anyPriest_le (a : AuthorityLevel) : .anyPriest ≤ a := by
  cases a <;> decide

theorem not_localOrdinary_atLeast_apostolicSee :
    AuthorityLevel.localOrdinary.atLeast .apostolicSee = false := by
  decide

theorem rank_inj {a b : AuthorityLevel} (h : a.rank = b.rank) : a = b := by
  cases a <;> cases b <;> simp [rank] at h ⊢

theorem le_antisymm {a b : AuthorityLevel} (hab : a ≤ b) (hba : b ≤ a) : a = b :=
  rank_inj (Nat.le_antisymm hab hba)

end AuthorityLevel

/-- Origin of a legal norm (cc. 11, 85, 199, 1075). -/
inductive LawOrigin where
  | divineNatural
  | divinePositive
  | merelyEcclesiastical
  deriving DecidableEq, Repr, BEq

namespace LawOrigin

/-- Returns `true` iff the norm is of divine origin (natural or positive).
Divine law binds all and is never subject to ecclesiastical dispensation (cc. 11, 85). -/
def isDivine : LawOrigin → Bool
  | .divineNatural => true
  | .divinePositive => true
  | .merelyEcclesiastical => false

/-- Returns `true` iff the norm is merely ecclesiastical law. -/
def isMerelyEcclesiastical : LawOrigin → Bool
  | .merelyEcclesiastical => true
  | .divineNatural => false
  | .divinePositive => false

theorem isDivine_eq_not_merelyEcclesiastical (o : LawOrigin) :
    o.isDivine = !o.isMerelyEcclesiastical := by
  cases o <;> rfl

end LawOrigin

/-- Canonical validity of a juridic or sacramental act (c. 124). -/
inductive Validity where
  | valid
  | invalid
  deriving DecidableEq, Repr, BEq

/-- Canonical liceity (lawfulness) of an act. -/
inductive Liceity where
  | licit
  | illicit
  deriving DecidableEq, Repr, BEq

/-- Combined canonical outcome distinguishing validity from liceity. -/
structure ActOutcome where
  validity : Validity
  liceity : Liceity
  deriving DecidableEq, Repr, BEq

namespace ActOutcome

def validLicit : ActOutcome := ⟨.valid, .licit⟩
def validIllicit : ActOutcome := ⟨.valid, .illicit⟩
def invalidIllicit : ActOutcome := ⟨.invalid, .illicit⟩

def isValid (o : ActOutcome) : Bool := o.validity == .valid
def isLicit (o : ActOutcome) : Bool := o.liceity == .licit

end ActOutcome

/-- Physical person with canonical attributes shared across Books I, IV, and VI. -/
structure Person where
  id : Nat
  sex : Sex
  age : Nat
  baptism : BaptismStatus
  hasUseOfReason : Bool
  clericalState : ClericalState
  hasPerpetualPontificalVow : Bool
  inDangerOfDeath : Bool
  underExcommunication : Bool
  suspended : Bool
  deriving DecidableEq, Repr, BEq

namespace Person

def isBaptized (p : Person) : Bool := p.baptism.isBaptized
def isCatholic (p : Person) : Bool := p.baptism.isCatholic
def isCleric (p : Person) : Bool := p.clericalState.isCleric
def isPriestOrBishop (p : Person) : Bool := p.clericalState.isPriestOrBishop
def isBishop (p : Person) : Bool := p.clericalState.isBishop

/-- Under c. 97 §1, a person who has completed the 18th year of age has reached majority. -/
def isMajor (p : Person) : Bool := decide (p.age ≥ 18)

/-- Under c. 97 §1, a person below the 18th year of age is a minor. -/
def isMinor (p : Person) : Bool := decide (p.age < 18)

/-- Under c. 97 §2, a minor before completing the 7th year of age is an infant. -/
def isInfant (p : Person) : Bool := decide (p.age < 7)

/-- Under c. 11, merely ecclesiastical laws bind those baptized in the Catholic Church
or received into it who possess sufficient use of reason and have completed their 7th year. -/
def boundByEcclesiasticalLaw (p : Person) : Bool :=
  p.isCatholic && p.hasUseOfReason && decide (p.age ≥ 7)

end Person

/-- Line of kinship for consanguinity and affinity (cc. 108–109). -/
inductive KinshipLine where
  | direct
  | collateral
  deriving DecidableEq, Repr, BEq

/-- Line and degree of consanguinity or affinity computed by the Roman method (cc. 108–109). -/
structure KinshipRelation where
  line : KinshipLine
  degree : Nat
  deriving DecidableEq, Repr, BEq

namespace KinshipRelation

/-- Checks whether a kinship relation satisfies the canonical degree invariants of c. 108:
direct line has degree ≥ 1, collateral line has degree ≥ 2. -/
def isWellFormed (k : KinshipRelation) : Bool :=
  match k.line with
  | .direct => decide (k.degree ≥ 1)
  | .collateral => decide (k.degree ≥ 2)

end KinshipRelation

/-- Concrete Roman-method consanguinity computation (c. 108 §§2–3) given the generation
distances `d1` and `d2` from two persons to a common ancestor:
- `d1 = 0, d2 = 0`: same person (`none`).
- `d1 = 0, d2 = n + 1` or `d1 = n + 1, d2 = 0`: direct line, degree `n + 1` (c. 108 §2).
- `d1 = m + 1, d2 = n + 1`: collateral line, degree `(m + 1) + (n + 1)` (c. 108 §3). -/
def romanConsanguinity (d1 d2 : Nat) : Option KinshipRelation :=
  match d1, d2 with
  | 0, 0 => none
  | 0, n + 1 => some ⟨.direct, n + 1⟩
  | n + 1, 0 => some ⟨.direct, n + 1⟩
  | m + 1, n + 1 => some ⟨.collateral, (m + 1) + (n + 1)⟩

theorem romanConsanguinity_comm (d1 d2 : Nat) :
    romanConsanguinity d1 d2 = romanConsanguinity d2 d1 := by
  cases d1 <;> cases d2 <;> simp [romanConsanguinity, Nat.add_comm]

theorem romanConsanguinity_direct_ge_one {d1 d2 deg : Nat}
    (h : romanConsanguinity d1 d2 = some ⟨.direct, deg⟩) :
    deg ≥ 1 := by
  cases d1 with
  | zero =>
    cases d2 with
    | zero => simp [romanConsanguinity] at h
    | succ n =>
      simp [romanConsanguinity] at h
      omega
  | succ m =>
    cases d2 with
    | zero =>
      simp [romanConsanguinity] at h
      omega
    | succ n => simp [romanConsanguinity] at h

theorem romanConsanguinity_collateral_ge_two {d1 d2 deg : Nat}
    (h : romanConsanguinity d1 d2 = some ⟨.collateral, deg⟩) :
    deg ≥ 2 := by
  cases d1 with
  | zero =>
    cases d2 <;> simp [romanConsanguinity] at h
  | succ m =>
    cases d2 with
    | zero => simp [romanConsanguinity] at h
    | succ n =>
      simp [romanConsanguinity] at h
      omega

theorem romanConsanguinity_wellFormed {d1 d2 : Nat} {k : KinshipRelation}
    (h : romanConsanguinity d1 d2 = some k) :
    k.isWellFormed = true := by
  cases k with
  | mk line deg =>
    cases line with
    | direct =>
      have hge := romanConsanguinity_direct_ge_one h
      simp [KinshipRelation.isWellFormed, hge]
    | collateral =>
      have hge := romanConsanguinity_collateral_ge_two h
      simp [KinshipRelation.isWellFormed, hge]

/-- Affinity relationship under c. 109: arises solely from a valid marriage
(`marriageValid = true`), even if not consummated, between a person and the blood
relatives of their spouse, in the exact same line and degree as the spouse's
consanguinity. -/
structure AffinityRelation where
  marriageValid : Bool
  spouseConsanguinity : KinshipRelation
  deriving DecidableEq, Repr, BEq

namespace AffinityRelation

/-- Evaluates the canonical kinship relation of affinity (c. 109 §§1–2).
Returns `none` if the underlying marriage is invalid (c. 109 §1). -/
def toKinship (a : AffinityRelation) : Option KinshipRelation :=
  if a.marriageValid then some a.spouseConsanguinity else none

theorem toKinship_invalid_marriage (k : KinshipRelation) :
    (AffinityRelation.mk false k).toKinship = none := rfl

theorem toKinship_valid_marriage (k : KinshipRelation) :
    (AffinityRelation.mk true k).toKinship = some k := rfl

end AffinityRelation

/-- Computes affinity directly from marriage validity and an optional consanguinity
relation between the spouse and the blood relative (c. 109 §§1–2). -/
def affinityFromConsanguinity (marriageValid : Bool) (consang : Option KinshipRelation) :
    Option KinshipRelation :=
  if marriageValid then consang else none

theorem affinityFromConsanguinity_invalid (c : Option KinshipRelation) :
    affinityFromConsanguinity false c = none := rfl

theorem affinityFromConsanguinity_valid (c : Option KinshipRelation) :
    affinityFromConsanguinity true c = c := rfl

end CanonLaw
