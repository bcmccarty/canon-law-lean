import CanonLaw.Basic

/-!
# Book IV, Title VII: Matrimonial Law (`CanonLaw.Marriage`)

Formalization of the matrimonial law of the 1983 Code of Canon Law
(*Codex Iuris Canonici*, Book IV, Part I, Title VII, cc. 1055–1165),
incorporating the 2009 *Omnium in Mentem* amendments to cc. 1086 §1 and 1117.

## Scope
- **Foundations & Sacramentality** (cc. 1055–1059): covenant of man and woman,
  essential properties (unity and indissolubility), consent as efficient cause
  unsuppliable by any human power, and sacramentality between the baptized.
- **All 12 Diriment Impediments** (cc. 1073, 1083–1094): age (c. 1083),
  antecedent perpetual impotence (c. 1084), prior bond / *ligamen* (c. 1085),
  disparity of cult (c. 1086), sacred orders (c. 1087), public perpetual vow of
  chastity in a religious institute (c. 1088), abduction (c. 1089), crime /
  *crimen* (c. 1090), consanguinity (c. 1091), affinity (c. 1092), public
  propriety (c. 1093), and legal relationship / adoption (c. 1094).
- **Dispensation Rules** (cc. 1078–1080): non-dispensable divine/natural law
  impediments and c. 1078 §3 consanguinity, Apostolic-See reservations
  (c. 1078 §2), local ordinary faculties (c. 1078 §1), danger-of-death faculties
  and the presbyterate exception (c. 1079), and urgent *omnia parata* faculties
  (c. 1080).
- **Matrimonial Consent & Defects** (cc. 1057, 1095–1103): incapacities
  (c. 1095), ignorance (c. 1096), error of person and directly intended quality
  (c. 1097), fraud (c. 1098), error determining the will (c. 1099), simulation
  (c. 1101 §2), future and past/present conditions (c. 1102), and force or grave
  fear (c. 1103).
- **Canonical Form** (cc. 1108, 1116, 1117, 1124, 1127, 1129): ordinary form,
  extraordinary form before witnesses only, scope of obligation, mixed-marriage
  liceity, and form dispensations.

All definitions and proofs use pure Lean 4 standard library with zero `sorry`
and zero custom axioms.
-/

namespace CanonLaw.Marriage

open CanonLaw

/-! ## 1. Diriment Impediments (cc. 1073, 1083–1094) -/

/-- Sacred order degree giving rise to the impediment of c. 1087.
Distinguishing `diaconate` from `presbyterate` / `episcopate` is canonically
necessary because in urgent danger of death (c. 1079 §1) the local ordinary can
dispense from the diaconate but never from the sacred order of presbyterate
(nor a fortiori the episcopate, which contains the fullness of the presbyterate). -/
inductive SacredOrder where
  | diaconate
  | presbyterate
  | episcopate
  deriving DecidableEq, Repr, BEq

namespace SacredOrder

/-- Extracts the sacred order corresponding to a person's clerical state, if any. -/
def ofClericalState : ClericalState → Option SacredOrder
  | .lay => none
  | .deacon => some .diaconate
  | .priest => some .presbyterate
  | .bishop => some .episcopate

/-- Returns `true` iff the sacred order is the presbyterate or episcopate
(excluded from non-papal dispensation even in danger of death under c. 1079 §1). -/
def isPresbyterateOrHigher : SacredOrder → Bool
  | .diaconate => false
  | .presbyterate => true
  | .episcopate => true

end SacredOrder

/-- Forms of the diriment impediment of crime (*crimen*, c. 1090 §§1–2). -/
inductive CrimeKind where
  /-- c. 1090 §1: Bringing about the death of one's own or the intended party's
  spouse with the intention of entering marriage with a certain person. -/
  | individualConjugicide
  /-- c. 1090 §2: Physical or moral cooperation between two persons to bring about
  the death of a spouse. -/
  | mutualCooperation
  deriving DecidableEq, Repr, BEq

/-- The twelve diriment impediments to marriage under Book IV, Title VII,
Chapter III of the 1983 Code of Canon Law (cc. 1083–1094). -/
inductive DirimentImpediment where
  /-- c. 1083 §1: Man before completing his 16th year or woman before completing
  her 14th year. -/
  | age
  /-- c. 1084 §1: Antecedent and perpetual impotence to have sexual intercourse
  (absolute or relative, on the part of either man or woman). -/
  | impotence
  /-- c. 1085 §1: Bond of a prior valid marriage (*ligamen*), even if unconsummated. -/
  | priorBond
  /-- c. 1086 §1 (as amended by *Omnium in Mentem*, 2009): Marriage between one
  person baptized in or received into the Catholic Church and one unbaptized person. -/
  | disparityOfCult
  /-- c. 1087: Sacred orders (diaconate, presbyterate, or episcopate). -/
  | sacredOrders (order : SacredOrder)
  /-- c. 1088: Public perpetual vow of chastity in a religious institute.
  `pontificalRight = true` marks reservation to the Apostolic See (c. 1078 §2 n. 1). -/
  | perpetualVowOfChastity (pontificalRight : Bool)
  /-- c. 1089: Abduction or detention of a woman with a view to contracting marriage
  with her, until she is separated from the abductor in a safe and free place. -/
  | abduction
  /-- c. 1090: Crime (*crimen* — conjugicide or physical/moral cooperation). -/
  | crime (kind : CrimeKind)
  /-- c. 1091: Consanguinity in any degree of the direct line (§1) or up to and
  including the 4th degree of the collateral line (§2). -/
  | consanguinity (rel : KinshipRelation)
  /-- c. 1092: Affinity in the direct line in any degree. -/
  | affinity (degree : Nat)
  /-- c. 1093: Public propriety in the 1st degree of the direct line arising from
  an invalid marriage after common life or notorious/public concubinage. -/
  | publicPropriety
  /-- c. 1094: Legal relationship arising from adoption in the direct line or in
  the 2nd degree of the collateral line. -/
  | legalRelationship (rel : KinshipRelation)
  deriving DecidableEq, Repr, BEq

namespace DirimentImpediment

/-- Legal origin of each diriment impediment (cc. 11, 1075, 1078 §3, 1083–1094). -/
def origin : DirimentImpediment → LawOrigin
  | .impotence => .divineNatural
  | .priorBond => .divineNatural
  | .consanguinity rel =>
    match rel.line with
    | .direct => .divineNatural
    | .collateral => .merelyEcclesiastical
  | .age => .merelyEcclesiastical
  | .disparityOfCult => .merelyEcclesiastical
  | .sacredOrders _ => .merelyEcclesiastical
  | .perpetualVowOfChastity _ => .merelyEcclesiastical
  | .abduction => .merelyEcclesiastical
  | .crime _ => .merelyEcclesiastical
  | .affinity _ => .merelyEcclesiastical
  | .publicPropriety => .merelyEcclesiastical
  | .legalRelationship _ => .merelyEcclesiastical

/-- Returns `true` iff no authority may ever validly dispense this impediment:
- Divine/natural law impediments: antecedent perpetual impotence (c. 1084),
  prior valid bond (c. 1085), direct-line consanguinity (c. 1091 §1).
- Explicit non-dispensability of c. 1078 §3: direct-line consanguinity and
  2nd-degree collateral (sibling) consanguinity. -/
def isNeverDispensable : DirimentImpediment → Bool
  | .impotence => true
  | .priorBond => true
  | .consanguinity rel =>
    match rel.line with
    | .direct => true
    | .collateral => decide (rel.degree = 2)
  | _ => false

/-- Impediments whose ordinary dispensation is reserved to the Apostolic See
under c. 1078 §2:
1. Sacred orders (c. 1087) or public perpetual vow of chastity in a religious
   institute of pontifical right (c. 1088, c. 1078 §2 n. 1);
2. Crime (c. 1090, c. 1078 §2 n. 2). -/
def isReservedToApostolicSee : DirimentImpediment → Bool
  | .sacredOrders _ => true
  | .perpetualVowOfChastity pontificalRight => pontificalRight
  | .crime _ => true
  | _ => false

/-- Impediments listed in c. 1078 §2 n. 1 (sacred orders or public perpetual vow
of chastity in an institute of pontifical right), which are excluded from the
urgent *omnia parata* dispensation faculty of c. 1080 §1. -/
def isReserved1078_2_1 : DirimentImpediment → Bool
  | .sacredOrders _ => true
  | .perpetualVowOfChastity pontificalRight => pontificalRight
  | _ => false

/-- Returns `true` iff the impediment arises from the sacred order of the
presbyterate (or episcopate), which cannot be dispensed by any non-papal
authority even in urgent danger of death (c. 1079 §1). -/
def isPresbyterateImpediment : DirimentImpediment → Bool
  | .sacredOrders order => order.isPresbyterateOrHigher
  | _ => false

/-- Every divine-law impediment is never dispensable. -/
theorem divine_implies_neverDispensable (imp : DirimentImpediment)
    (h : imp.origin.isDivine = true) :
    imp.isNeverDispensable = true := by
  cases imp with
  | consanguinity rel =>
    cases rel with
    | mk line deg =>
      cases line <;> simp [origin, LawOrigin.isDivine, isNeverDispensable] at h ⊢
  | _ =>
    simp [origin, LawOrigin.isDivine, isNeverDispensable] at h ⊢

/-- Impediments reserved to the Apostolic See (c. 1078 §2) are ecclesiastical and
hence not in the never-dispensable class. -/
theorem reserved_implies_not_neverDispensable (imp : DirimentImpediment)
    (h : imp.isReservedToApostolicSee = true) :
    imp.isNeverDispensable = false := by
  cases imp <;> simp [isReservedToApostolicSee, isNeverDispensable] at h ⊢

/-- Every impediment in c. 1078 §2 n. 1 is reserved to the Apostolic See. -/
theorem reserved1078_2_1_implies_reserved (imp : DirimentImpediment)
    (h : imp.isReserved1078_2_1 = true) :
    imp.isReservedToApostolicSee = true := by
  cases imp <;> simp_all [isReserved1078_2_1, isReservedToApostolicSee]

/-- Every presbyterate/episcopate impediment is in c. 1078 §2 n. 1. -/
theorem presbyterate_implies_reserved1078_2_1 (imp : DirimentImpediment)
    (h : imp.isPresbyterateImpediment = true) :
    imp.isReserved1078_2_1 = true := by
  cases imp with
  | sacredOrders ord =>
    cases ord <;> simp [isPresbyterateImpediment, isReserved1078_2_1] at h ⊢
  | _ =>
    simp [isPresbyterateImpediment] at h

end DirimentImpediment

/-! ## 2. Kinship & Person Predicates for Impediments -/

/-- Minimum valid canonical age under c. 1083 §1: completed 16th year for a man,
completed 14th year for a woman. -/
def meetsCanonicalAge (p : Person) : Bool :=
  match p.sex with
  | .male => decide (p.age ≥ 16)
  | .female => decide (p.age ≥ 14)

/-- Disparity of cult under c. 1086 §1 (as amended by *Omnium in Mentem*, 2009):
one party was baptized in or received into the Catholic Church and the other is
unbaptized. -/
def hasDisparityOfCult (p1 p2 : Person) : Bool :=
  (p1.isCatholic && !p2.isBaptized) || (p2.isCatholic && !p1.isBaptized)

/-- Mixed marriage under c. 1124: one party is Catholic and the other is a
*baptized* non-Catholic (valid, though requiring permission for liceity). -/
def isMixedMarriage (p1 p2 : Person) : Bool :=
  (p1.isCatholic && !p2.isCatholic && p2.isBaptized) ||
  (p2.isCatholic && !p1.isCatholic && p1.isBaptized)

/-- Consanguinity impediment boundary under c. 1091 §§1–2:
- Direct line: invalid in every degree (`degree ≥ 1`, c. 1091 §1).
- Collateral line: invalid up to and including the 4th degree (`2 ≤ degree ≤ 4`, c. 1091 §2). -/
def isConsanguinityImpediment (rel : KinshipRelation) : Bool :=
  match rel.line with
  | .direct => decide (rel.degree ≥ 1)
  | .collateral => decide (rel.degree ≥ 2 ∧ rel.degree ≤ 4)

/-- Affinity impediment boundary under c. 1092 and c. 109:
invalidates in the direct line in any degree (`degree ≥ 1`), provided the
underlying marriage creating affinity was valid (`aff.marriageValid = true`).
Collateral affinity does not invalidate under the 1983 CIC. -/
def isAffinityImpediment (aff : AffinityRelation) : Bool :=
  match aff.toKinship with
  | some k =>
    match k.line with
    | .direct => decide (k.degree ≥ 1)
    | .collateral => false
  | none => false

/-- Helper for c. 1093: public propriety arising from an *invalid* marriage
after establishment of common life invalidates in the 1st degree of the direct line. -/
def publicProprietyFromInvalidMarriage
    (aff : AffinityRelation) (commonLifeEstablished : Bool) : Bool :=
  !aff.marriageValid && commonLifeEstablished &&
  decide (aff.spouseConsanguinity = ⟨.direct, 1⟩)

/-- Legal relationship (adoption) impediment boundary under c. 1094:
invalidates in the direct line (`degree ≥ 1`) or in the 2nd degree of the
collateral line (adoptive siblings). -/
def isLegalRelationshipImpediment (rel : KinshipRelation) : Bool :=
  match rel.line with
  | .direct => decide (rel.degree ≥ 1)
  | .collateral => decide (rel.degree = 2)

/-! ## 3. Dispensation Faculties (cc. 1078–1080) -/

/-- Canonical circumstances governing dispensation faculties from diriment
impediments and canonical form (cc. 1078–1080). -/
inductive DispensationContext where
  /-- Ordinary circumstances (c. 1078). -/
  | ordinary
  /-- Urgent danger of death (c. 1079 §1): local ordinary's emergency faculty. -/
  | dangerOfDeath
  /-- Urgent danger of death when the local ordinary cannot be reached
  (c. 1079 §§2, 4): extends the c. 1079 §1 faculty to the pastor, properly
  delegated sacred minister, or priest/deacon assisting under c. 1116 §2. -/
  | dangerOfDeathOrdinaryUnreachable
  /-- Danger of death, occult impediment, internal forum (c. 1079 §3): empowers
  a confessor (`anyPriest` or higher) to dispense occult ecclesiastical
  impediments except the sacred order of presbyterate. -/
  | dangerOfDeathOccultConfessor
  /-- Urgent *omnia parata* case (c. 1080 §1): impediment discovered when
  everything is already prepared for the wedding and delay risks probable danger
  of grave harm. When `isOccult = true`, c. 1079 §§2–3 ministers share the faculty. -/
  | urgentOmniaParata (isOccult : Bool := false)
  deriving DecidableEq, Repr, BEq

/-- Decidable canonical competence predicate for dispensing a diriment impediment
under cc. 1078–1080:
1. Never-dispensable impediments (divine/natural law & c. 1078 §3) cannot be
   dispensed by any authority in any circumstance.
2. The Apostolic See can dispense any dispensable ecclesiastical impediment.
3. Under c. 1078 §§1–2 (`.ordinary`), a local ordinary or diocesan bishop can
   dispense all non-reserved ecclesiastical impediments.
4. Under c. 1079 §1 (`.dangerOfDeath`), a local ordinary or diocesan bishop can
   dispense all ecclesiastical impediments *except* the sacred order of the
   presbyterate (and a fortiori episcopate).
5. Under c. 1079 §§2–3 (`.dangerOfDeathOrdinaryUnreachable`,
   `.dangerOfDeathOccultConfessor`), pastors, delegated ministers, assisting
   priests (c. 1116 §2), and confessors share the c. 1079 §1 scope (still
   excluding presbyterate/episcopate).
6. Under c. 1080 §1 (`.urgentOmniaParata`), local ordinaries (and for occult
   cases, c. 1079 §§2–3 ministers) can dispense all ecclesiastical impediments
   except those of c. 1078 §2 n. 1 (sacred orders and pontifical perpetual vow). -/
def canDispenseImpediment
    (auth : AuthorityLevel) (imp : DirimentImpediment) (ctx : DispensationContext) : Bool :=
  if imp.isNeverDispensable then
    false
  else if auth = .apostolicSee then
    true
  else
    match ctx with
    | .ordinary =>
      auth.isLocalOrdinaryOrHigher && !imp.isReservedToApostolicSee
    | .dangerOfDeath =>
      auth.isLocalOrdinaryOrHigher && !imp.isPresbyterateImpediment
    | .dangerOfDeathOrdinaryUnreachable =>
      !imp.isPresbyterateImpediment
    | .dangerOfDeathOccultConfessor =>
      !imp.isPresbyterateImpediment
    | .urgentOmniaParata isOccult =>
      (auth.isLocalOrdinaryOrHigher || isOccult) && !imp.isReserved1078_2_1

/-- Record of a granted (or attempted) dispensation from a diriment impediment.
For disparity of cult (c. 1086 §2), `disparityConditionsFulfilled` records
whether the promises and conditions of cc. 1125–1126 were fulfilled. -/
structure ImpedimentDispensation where
  impediment : DirimentImpediment
  authority : AuthorityLevel
  context : DispensationContext := .ordinary
  disparityConditionsFulfilled : Bool := true
  deriving DecidableEq, Repr, BEq

/-! ## 4. Matrimonial Consent & Defects (cc. 1057, 1095–1103) -/

/-- Varieties of simulation by a positive act of the will (c. 1101 §2). -/
inductive SimulationKind where
  /-- Total simulation: excluding marriage itself. -/
  | total
  /-- Partial simulation: excluding unity / conjugal fidelity (c. 1056). -/
  | excludingUnity
  /-- Partial simulation: excluding indissolubility (c. 1056). -/
  | excludingIndissolubility
  /-- Partial simulation: excluding openness to procreation (*bonum prolis*, c. 1055 §1). -/
  | excludingProcreation
  /-- Partial simulation: excluding the good of the spouses (*bonum coniugum*, c. 1055 §1). -/
  | excludingGoodOfSpouses
  /-- Partial simulation: excluding sacramental dignity between the baptized (c. 1055 §2). -/
  | excludingSacramentality
  deriving DecidableEq, Repr, BEq

/-- Invalidating defects and incapacities of matrimonial consent (cc. 1057, 1095–1103).
By c. 1057 §1, no human power can supply matrimonial consent. -/
inductive ConsentDefect where
  /-- c. 1095 n. 1: Lack of sufficient use of reason. -/
  | lackOfUseOfReason
  /-- c. 1095 n. 2: Grave defect of discretion of judgment concerning essential
  matrimonial rights and duties mutually to be handed over and accepted. -/
  | graveDefectOfDiscretion
  /-- c. 1095 n. 3: Incapacity to assume the essential obligations of marriage
  for causes of a psychic nature. -/
  | incapacityToAssumeObligations
  /-- c. 1096 §1: Ignorance that marriage is a permanent partnership between a man
  and a woman ordered to the procreation of offspring by some sexual cooperation. -/
  | ignoranceOfMarriage
  /-- c. 1097 §1: Error concerning the person. -/
  | errorOfPerson
  /-- c. 1097 §2: Error concerning a quality of the person that was directly and
  principally intended. -/
  | errorOfQualityDirectlyIntended
  /-- c. 1098: Fraud (*dolus*) perpetrated to obtain consent concerning a quality
  of the other party that by its very nature can gravely disturb conjugal life. -/
  | fraud
  /-- c. 1099: Error concerning unity, indissolubility, or sacramental dignity
  when it actually determines the will. -/
  | errorDeterminingWill
  /-- c. 1101 §2: Simulation by a positive act of the will excluding marriage
  itself or an essential element or essential property. -/
  | simulation (kind : SimulationKind)
  /-- c. 1102 §1: Consent subject to a condition about the future. -/
  | futureCondition
  /-- c. 1102 §2: Consent subject to a condition about the past or present that
  does not in fact exist. -/
  | unfulfilledPastOrPresentCondition
  /-- c. 1103: Force or grave fear imposed from without (even unintentionally)
  from which a person must choose marriage to be freed. -/
  | forceOrGraveFear
  deriving DecidableEq, Repr, BEq

/-- Under c. 1097 §2, error concerning a quality of the person invalidates marriage
if and only if that quality was directly and principally intended. -/
def errorOfQualityInvalidates (directlyAndPrincipallyIntended : Bool) : Bool :=
  directlyAndPrincipallyIntended

/-- Under c. 1099, error concerning unity, indissolubility, or sacramental
dignity vitiates matrimonial consent if and only if it determines the will. -/
def errorOfEssentialPropertyInvalidates (determinesWill : Bool) : Bool :=
  determinesWill

/-- Condition attached to matrimonial consent (c. 1102 §§1–3). -/
inductive MatrimonialCondition where
  /-- c. 1102 §1: Condition about the future (always invalidates). -/
  | future
  /-- c. 1102 §2: Condition about the past or present; valid iff `holds = true`.
  Under c. 1102 §3, lawful placement requires written permission of the local ordinary. -/
  | pastOrPresent (holds : Bool) (hasOrdinaryPermission : Bool := false)
  deriving DecidableEq, Repr, BEq

/-! ## 5. Canonical Form of Marriage (cc. 1108, 1116, 1117, 1127, 1129) -/

/-- Under c. 1117 (as amended by *Omnium in Mentem*, 2009), canonical form must
be observed if at least one of the contracting parties was baptized in the
Catholic Church or received into it. -/
def boundByCanonicalForm (p1 p2 : Person) : Bool :=
  p1.isCatholic || p2.isCatholic

/-- Form in which the marriage is celebrated (cc. 1108, 1116, 1127). -/
inductive CelebrationForm where
  /-- c. 1108 §1: Ordinary canonical form before a competent assisting minister
  (local ordinary, pastor, or delegated priest/deacon) and at least two witnesses. -/
  | ordinaryCanonical (competentAssistant : Bool) (witnessCount : Nat)
  /-- c. 1116 §1: Extraordinary canonical form before witnesses only (`witnessCount ≥ 2`)
  when a competent assistant cannot be present or approached without grave
  inconvenience, either in danger of death (§1 n. 1) or when prudently foreseen
  to last for a month (§1 n. 2). Under §2, another available priest/deacon should
  be called without prejudice to validity before witnesses only. -/
  | extraordinaryBeforeWitnesses
      (competentUnreachableWithoutGraveInconvenience : Bool)
      (foreseenOneMonth : Bool)
      (witnessCount : Nat)
      (otherClericCalledIfAvailable : Bool := true)
  /-- c. 1127 §1: Marriage between a Latin Catholic and an Eastern non-Catholic:
  canonical form is required for liceity only; presence of a sacred minister is
  required for validity. -/
  | easternNonCatholicSacredMinister (sacredMinisterPresent : Bool)
  /-- Public non-canonical ceremony (e.g., civil ceremony or non-Catholic religious
  ceremony), satisfying c. 1127 §2's public-form requirement when form is dispensed,
  or valid outright when neither party is bound by canonical form (c. 1117). -/
  | publicNonCanonical
  /-- Purely private exchange of consent without any public form or witnesses. -/
  | privateWithoutPublicForm
  deriving DecidableEq, Repr, BEq

namespace CelebrationForm

/-- Returns `true` iff some public form of celebration took place (c. 1127 §2). -/
def isPublicForm : CelebrationForm → Bool
  | .ordinaryCanonical competentAssistant wc => competentAssistant || decide (wc ≥ 2)
  | .extraordinaryBeforeWitnesses _ _ wc _ => decide (wc ≥ 2)
  | .easternNonCatholicSacredMinister sacredMinisterPresent => sacredMinisterPresent
  | .publicNonCanonical => true
  | .privateWithoutPublicForm => false

end CelebrationForm

/-- Dispensation from the canonical form of marriage (cc. 1079 §§1–2, 1127 §2, 1129). -/
structure FormDispensation where
  authority : AuthorityLevel
  context : DispensationContext := .ordinary
  deriving DecidableEq, Repr, BEq

/-- Evaluates whether a dispensation from canonical form is canonically valid
under cc. 1079 §§1–2, 1127 §2, 1129, and the 1985 Authentic Interpretation of c. 1127 §2:
- The Apostolic See may dispense any marriage from canonical form.
- Outside danger of death (`.ordinary`), a local ordinary or diocesan bishop can
  dispense from form ONLY for a mixed or disparity-of-cult marriage (one Catholic
  and one non-Catholic, cc. 1127 §2 & 1129), provided a public form of celebration
  is observed. A local ordinary cannot ordinarily dispense two Catholics from form.
- In urgent danger of death (`anyDangerOfDeath = true`):
  - Under c. 1079 §1 (`.dangerOfDeath`), a local ordinary or diocesan bishop may
    dispense from form even for two Catholics.
  - Under c. 1079 §2 (`.dangerOfDeathOrdinaryUnreachable`), the pastor, delegated
    minister, or c. 1116 §2 assisting minister shares the same faculty.
- Note: c. 1079 §3 (confessor internal forum) and c. 1080 §1 (*omnia parata*)
  concern impediments, not canonical form. -/
def isValidFormDispensation
    (p1 p2 : Person) (anyDangerOfDeath : Bool) (form : CelebrationForm)
    (fd : FormDispensation) : Bool :=
  if fd.authority = .apostolicSee then
    true
  else
    let isMixedOrDisparity := p1.isCatholic != p2.isCatholic
    match fd.context with
    | .ordinary =>
      isMixedOrDisparity && fd.authority.isLocalOrdinaryOrHigher && form.isPublicForm
    | .dangerOfDeath =>
      anyDangerOfDeath && fd.authority.isLocalOrdinaryOrHigher
    | .dangerOfDeathOrdinaryUnreachable =>
      anyDangerOfDeath
    | .dangerOfDeathOccultConfessor =>
      false
    | .urgentOmniaParata _ =>
      false

/-! ## 6. Complete Matrimonial Case & Decidable Validity Evaluator -/

/-- Complete factual and canonical record of an attempted marriage for evaluation
under Book IV, Title VII of the 1983 Code of Canon Law (cc. 1055–1165). -/
structure MarriageCase where
  party1 : Person
  party2 : Person
  /-- c. 1084 §1: Certain antecedent and perpetual impotence (distinct from
  doubtful impotence c. 1084 §2 and sterility c. 1084 §3). -/
  hasAntecedentPerpetualImpotence : Bool := false
  /-- c. 1084 §3: Sterility (neither prohibits nor invalidates marriage,
  absent c. 1098 fraud). -/
  isSterile : Bool := false
  /-- c. 1085 §1: Either party is bound by a prior valid marriage bond. -/
  hasPriorValidBond : Bool := false
  /-- c. 1088: Public perpetual vow of chastity in a religious institute of
  *diocesan* right. (Pontifical-right vows are read directly from
  `Person.hasPerpetualPontificalVow`.) -/
  hasPerpetualDiocesanVow : Bool := false
  /-- c. 1089: Woman abducted or detained with a view to marriage and not yet
  separated and established in a safe and free place. -/
  isAbductedOrDetained : Bool := false
  /-- c. 1090: Impediment of crime (*crimen*), if present. -/
  crime : Option CrimeKind := none
  /-- c. 1091: Consanguinity relation between the parties, if any. -/
  consanguinity : Option KinshipRelation := none
  /-- c. 1092 + c. 109: Affinity relation between the parties, if any. -/
  affinity : Option AffinityRelation := none
  /-- c. 1093: Public propriety in the 1st degree of the direct line. -/
  hasPublicProprietyFirstDegreeDirect : Bool := false
  /-- c. 1094: Legal relationship arising from adoption, if any. -/
  legalRelationship : Option KinshipRelation := none
  /-- c. 1080 §1: Whether the urgent *omnia parata* wedding condition holds. -/
  urgentOmniaParata : Bool := false
  /-- Dispensations granted (or attempted) from diriment impediments (cc. 1078–1080). -/
  dispensations : List ImpedimentDispensation := []
  /-- Consent defects present in either party (cc. 1057, 1095–1103).
  Lack of use of reason (c. 1095 n. 1) is also detected automatically from
  `Person.hasUseOfReason = false`. -/
  consentDefects : List ConsentDefect := []
  /-- Conditions attached to matrimonial consent (c. 1102 §§1–3). -/
  conditions : List MatrimonialCondition := []
  /-- Celebration form of the marriage (cc. 1108, 1116, 1127). -/
  form : CelebrationForm := .ordinaryCanonical true 2
  /-- Dispensation from canonical form, if granted or attempted (cc. 1079, 1127 §2). -/
  formDispensation : Option FormDispensation := none
  /-- c. 1124: Permission of competent authority for a mixed marriage (liceity only). -/
  hasMixedMarriagePermission : Bool := true
  /-- c. 1083 §2: Whether either party is below the Episcopal Conference's higher
  age for licit celebration without permission (liceity only). -/
  belowConferenceLicitAge : Bool := false
  deriving DecidableEq, Repr, BEq

namespace MarriageCase

/-- Under cc. 11 & 1059, ecclesiastical marriage law governs a marriage whenever
at least one party is baptized in or received into the Catholic Church. -/
def involvesCatholic (mc : MarriageCase) : Bool :=
  mc.party1.isCatholic || mc.party2.isCatholic

/-- Returns `true` iff at least one of the contracting parties is in danger of death. -/
def anyPartyInDangerOfDeath (mc : MarriageCase) : Bool :=
  mc.party1.inDangerOfDeath || mc.party2.inDangerOfDeath

end MarriageCase

/-- Checks whether the factual precondition of a `DispensationContext` actually
obtains in the marriage case `mc`. -/
def dispensationContextHolds (mc : MarriageCase) : DispensationContext → Bool
  | .ordinary => true
  | .dangerOfDeath => mc.anyPartyInDangerOfDeath
  | .dangerOfDeathOrdinaryUnreachable => mc.anyPartyInDangerOfDeath
  | .dangerOfDeathOccultConfessor => mc.anyPartyInDangerOfDeath
  | .urgentOmniaParata _ => mc.urgentOmniaParata

/-- Checks whether a dispensation record `d` validly dispenses its target
impediment within marriage case `mc` (cc. 1078–1080). -/
def isValidImpedimentDispensation (mc : MarriageCase) (d : ImpedimentDispensation) : Bool :=
  dispensationContextHolds mc d.context &&
  canDispenseImpediment d.authority d.impediment d.context

/-- Returns `true` iff impediment `imp` is validly dispensed by at least one
entry in `mc.dispensations`. -/
def isImpedimentDispensed (mc : MarriageCase) (imp : DirimentImpediment) : Bool :=
  mc.dispensations.any fun d =>
    decide (d.impediment = imp) && isValidImpedimentDispensation mc d

/-- Detects all diriment impediments actually binding the marriage case `mc`
(cc. 11, 1059, 1073, 1083–1094):
- Divine/natural law impediments (impotence c. 1084, prior bond c. 1085) and
  never-dispensable consanguinity (direct line & 2nd-degree collateral, c. 1091,
  c. 1078 §3) bind all couples universally.
- Merely ecclesiastical impediments bind whenever at least one party is Catholic
  (cc. 11, 1059). -/
def activeImpediments (mc : MarriageCase) : List DirimentImpediment :=
  let cath := mc.involvesCatholic
  let impAge : List DirimentImpediment :=
    if cath && (!meetsCanonicalAge mc.party1 || !meetsCanonicalAge mc.party2) then
      [.age]
    else []
  let impImpotence : List DirimentImpediment :=
    if mc.hasAntecedentPerpetualImpotence then [.impotence] else []
  let impPriorBond : List DirimentImpediment :=
    if mc.hasPriorValidBond then [.priorBond] else []
  let impDisparity : List DirimentImpediment :=
    if hasDisparityOfCult mc.party1 mc.party2 then [.disparityOfCult] else []
  let impOrders : List DirimentImpediment :=
    if cath then
      match SacredOrder.ofClericalState mc.party1.clericalState,
            SacredOrder.ofClericalState mc.party2.clericalState with
      | some o1, some o2 =>
        if o1 = o2 then [.sacredOrders o1] else [.sacredOrders o1, .sacredOrders o2]
      | some o1, none => [.sacredOrders o1]
      | none, some o2 => [.sacredOrders o2]
      | none, none => []
    else []
  let impPontificalVow : List DirimentImpediment :=
    if cath && (mc.party1.hasPerpetualPontificalVow || mc.party2.hasPerpetualPontificalVow) then
      [.perpetualVowOfChastity true]
    else []
  let impDiocesanVow : List DirimentImpediment :=
    if cath && mc.hasPerpetualDiocesanVow then
      [.perpetualVowOfChastity false]
    else []
  let impAbduction : List DirimentImpediment :=
    if cath && mc.isAbductedOrDetained then [.abduction] else []
  let impCrime : List DirimentImpediment :=
    if cath then
      match mc.crime with
      | some k => [.crime k]
      | none => []
    else []
  let impConsang : List DirimentImpediment :=
    match mc.consanguinity with
    | some rel =>
      if isConsanguinityImpediment rel then
        let imp := DirimentImpediment.consanguinity rel
        if imp.isNeverDispensable || cath then [imp] else []
      else []
    | none => []
  let impAffinity : List DirimentImpediment :=
    if cath then
      match mc.affinity with
      | some aff =>
        if isAffinityImpediment aff then [.affinity aff.spouseConsanguinity.degree] else []
      | none => []
    else []
  let impPublicPropriety : List DirimentImpediment :=
    if cath && mc.hasPublicProprietyFirstDegreeDirect then [.publicPropriety] else []
  let impAdoption : List DirimentImpediment :=
    if cath then
      match mc.legalRelationship with
      | some rel =>
        if isLegalRelationshipImpediment rel then [.legalRelationship rel] else []
      | none => []
    else []
  impAge ++ impImpotence ++ impPriorBond ++ impDisparity ++ impOrders ++
  impPontificalVow ++ impDiocesanVow ++ impAbduction ++ impCrime ++
  impConsang ++ impAffinity ++ impPublicPropriety ++ impAdoption

/-- Extracts consent defects arising from conditions attached to consent (c. 1102 §§1–2). -/
def conditionDefects (conds : List MatrimonialCondition) : List ConsentDefect :=
  conds.filterMap fun
    | .future => some .futureCondition
    | .pastOrPresent false _ => some .unfulfilledPastOrPresentCondition
    | .pastOrPresent true _ => none

/-- All active consent defects in marriage case `mc` (cc. 1057, 1095–1103). -/
def activeConsentDefects (mc : MarriageCase) : List ConsentDefect :=
  (if !mc.party1.hasUseOfReason || !mc.party2.hasUseOfReason then [.lackOfUseOfReason] else [])
  ++ mc.consentDefects
  ++ conditionDefects mc.conditions

/-- Returns `true` iff `mc` carries a canonically valid dispensation from
canonical form (cc. 1079 §§1–2, 1127 §2, 1129). -/
def hasValidFormDispensation (mc : MarriageCase) : Bool :=
  match mc.formDispensation with
  | some fd => isValidFormDispensation mc.party1 mc.party2 mc.anyPartyInDangerOfDeath mc.form fd
  | none => false

/-- Checks whether the canonical form requirement is satisfied for `mc`
(cc. 1108, 1116, 1117, 1127, 1079). -/
def satisfiesCanonicalForm (mc : MarriageCase) : Bool :=
  if !boundByCanonicalForm mc.party1 mc.party2 then
    true
  else if hasValidFormDispensation mc then
    true
  else
    match mc.form with
    | .ordinaryCanonical competentAssistant witnessCount =>
      competentAssistant && decide (witnessCount ≥ 2)
    | .extraordinaryBeforeWitnesses unreachable foreseenOneMonth witnessCount _ =>
      unreachable && decide (witnessCount ≥ 2) &&
      (mc.anyPartyInDangerOfDeath || foreseenOneMonth)
    | .easternNonCatholicSacredMinister sacredMinisterPresent =>
      isMixedMarriage mc.party1 mc.party2 && sacredMinisterPresent
    | .publicNonCanonical => false
    | .privateWithoutPublicForm => false

/-- Structured invalidity grounds under Book IV, Title VII (cc. 1055–1165). -/
inductive MarriageInvalidityGround where
  /-- c. 1055 §1, c. 1057 §2: Parties are not a man and a woman. -/
  | sameSexAttempt
  /-- c. 1073: An active diriment impediment has not been validly dispensed. -/
  | undispensedImpediment (impediment : DirimentImpediment)
  /-- cc. 1057 §1, 1095–1103: Defect or incapacity of matrimonial consent. -/
  | consentDefect (defect : ConsentDefect)
  /-- cc. 1108, 1116, 1117, 1127: Required canonical form neither observed nor validly dispensed. -/
  | lackOfCanonicalForm
  deriving DecidableEq, Repr, BEq

/-- Structured illiceity grounds for marriages that may be valid yet unlawful. -/
inductive MarriageIlliceityGround where
  /-- c. 1083 §2: Below the Episcopal Conference's higher age for licit celebration. -/
  | belowConferenceLicitAge
  /-- c. 1086 §2: Disparity of cult dispensed without cc. 1125–1126 guarantees. -/
  | missingDisparityGuarantees
  /-- c. 1102 §3: Past or present condition attached without written permission of local ordinary. -/
  | unauthorizedPastOrPresentCondition
  /-- c. 1116 §2: Extraordinary form celebrated without calling an available priest or deacon. -/
  | availableClericNotCalled
  /-- c. 1124: Mixed marriage between Catholic and baptized non-Catholic without permission. -/
  | missingMixedMarriagePermission
  /-- c. 1127 §1: Latin Catholic marrying Eastern non-Catholic before sacred minister
  without Latin canonical form (required for liceity only). -/
  | easternRiteFormLiceityOnly
  deriving DecidableEq, Repr, BEq

/-- Collects all invalidity grounds for `mc`. -/
def collectInvalidityGrounds (mc : MarriageCase) : List MarriageInvalidityGround :=
  (if mc.party1.sex = mc.party2.sex then [.sameSexAttempt] else [])
  ++ ((activeImpediments mc).filter (fun imp => !isImpedimentDispensed mc imp)).map
       MarriageInvalidityGround.undispensedImpediment
  ++ (activeConsentDefects mc).map MarriageInvalidityGround.consentDefect
  ++ (if satisfiesCanonicalForm mc then [] else [.lackOfCanonicalForm])

/-- Collects all illiceity grounds for `mc` (for distinguishing valid+licit vs.
valid+illicit marriages). -/
def collectIlliceityGrounds (mc : MarriageCase) : List MarriageIlliceityGround :=
  let cath := mc.involvesCatholic
  let illAge : List MarriageIlliceityGround :=
    if cath && mc.belowConferenceLicitAge then [.belowConferenceLicitAge] else []
  let illDisparity : List MarriageIlliceityGround :=
    if hasDisparityOfCult mc.party1 mc.party2 &&
       mc.dispensations.any (fun d =>
         decide (d.impediment = .disparityOfCult) &&
         isValidImpedimentDispensation mc d &&
         !d.disparityConditionsFulfilled) &&
       !mc.dispensations.any (fun d =>
         decide (d.impediment = .disparityOfCult) &&
         isValidImpedimentDispensation mc d &&
         d.disparityConditionsFulfilled) then
      [.missingDisparityGuarantees]
    else []
  let illCond : List MarriageIlliceityGround :=
    if cath && mc.conditions.any (fun
        | .pastOrPresent true false => true
        | _ => false) then
      [.unauthorizedPastOrPresentCondition]
    else []
  let illCleric1116 : List MarriageIlliceityGround :=
    if boundByCanonicalForm mc.party1 mc.party2 && !hasValidFormDispensation mc then
      match mc.form with
      | .extraordinaryBeforeWitnesses true foreseen wc false =>
        if decide (wc ≥ 2) && (mc.anyPartyInDangerOfDeath || foreseen) then
          [.availableClericNotCalled]
        else []
      | _ => []
    else []
  let illMixed : List MarriageIlliceityGround :=
    if isMixedMarriage mc.party1 mc.party2 && !mc.hasMixedMarriagePermission then
      [.missingMixedMarriagePermission]
    else []
  let illEastern : List MarriageIlliceityGround :=
    if isMixedMarriage mc.party1 mc.party2 && !hasValidFormDispensation mc then
      match mc.form with
      | .easternNonCatholicSacredMinister true => [.easternRiteFormLiceityOnly]
      | _ => []
    else []
  illAge ++ illDisparity ++ illCond ++ illCleric1116 ++ illMixed ++ illEastern

/-- Complete decidable evaluation of a matrimonial case under the 1983 CIC. -/
structure MarriageEvaluation where
  outcome : ActOutcome
  /-- c. 1055 §2: `true` iff the marriage is valid and both parties are baptized. -/
  isSacramental : Bool
  invalidityGrounds : List MarriageInvalidityGround
  illiceityGrounds : List MarriageIlliceityGround
  deriving DecidableEq, Repr, BEq

namespace MarriageEvaluation

def validity (e : MarriageEvaluation) : Validity := e.outcome.validity
def liceity (e : MarriageEvaluation) : Liceity := e.outcome.liceity
def isValid (e : MarriageEvaluation) : Bool := e.outcome.isValid
def isLicit (e : MarriageEvaluation) : Bool := e.outcome.isLicit

end MarriageEvaluation

/-- Decidable matrimonial evaluator returning canonical validity, liceity,
sacramentality (c. 1055 §2), and structured invalidity/illiceity grounds. -/
def evaluateMarriage (mc : MarriageCase) : MarriageEvaluation :=
  let inv := collectInvalidityGrounds mc
  let ill := collectIlliceityGrounds mc
  if inv.isEmpty then
    let lic : Liceity := if ill.isEmpty then .licit else .illicit
    { outcome := ⟨.valid, lic⟩
      isSacramental := mc.party1.isBaptized && mc.party2.isBaptized
      invalidityGrounds := []
      illiceityGrounds := ill }
  else
    { outcome := ActOutcome.invalidIllicit
      isSacramental := false
      invalidityGrounds := inv
      illiceityGrounds := ill }

/-! ## 7. Machine-Checked Theorems of Matrimonial Law -/

/-! ### 7.1 Core Evaluator Characterization -/

/-- A marriage is valid if and only if no invalidity grounds obtain. -/
theorem valid_iff_no_invalidity_grounds (mc : MarriageCase) :
    (evaluateMarriage mc).validity = .valid ↔ collectInvalidityGrounds mc = [] := by
  unfold evaluateMarriage MarriageEvaluation.validity
  cases h : collectInvalidityGrounds mc with
  | nil => simp
  | cons g gs => simp [ActOutcome.invalidIllicit]

/-- Any invalidity ground in `collectInvalidityGrounds mc` renders the marriage
invalid and appears in `(evaluateMarriage mc).invalidityGrounds`. -/
theorem invalidityGround_implies_invalid {mc : MarriageCase} {g : MarriageInvalidityGround}
    (hg : g ∈ collectInvalidityGrounds mc) :
    (evaluateMarriage mc).validity = .invalid ∧
    g ∈ (evaluateMarriage mc).invalidityGrounds := by
  unfold evaluateMarriage MarriageEvaluation.validity
  cases h : collectInvalidityGrounds mc with
  | nil =>
    rw [h] at hg
    cases hg
  | cons x xs =>
    rw [h] at hg
    simp [ActOutcome.invalidIllicit, hg]

/-- Under c. 1055 §2, a valid matrimonial contract between two baptized persons
is by that very fact a sacrament. -/
theorem valid_marriage_between_baptized_is_sacrament (mc : MarriageCase)
    (hvalid : (evaluateMarriage mc).validity = .valid)
    (hb1 : mc.party1.isBaptized = true) (hb2 : mc.party2.isBaptized = true) :
    (evaluateMarriage mc).isSacramental = true := by
  have hnil := (valid_iff_no_invalidity_grounds mc).mp hvalid
  unfold evaluateMarriage
  simp [hnil, hb1, hb2]

/-- An invalid marriage is never sacramental (c. 1055 §2). -/
theorem invalid_marriage_not_sacramental (mc : MarriageCase)
    (hinv : (evaluateMarriage mc).validity = .invalid) :
    (evaluateMarriage mc).isSacramental = false := by
  unfold evaluateMarriage at hinv ⊢
  unfold MarriageEvaluation.validity at hinv
  cases h : collectInvalidityGrounds mc with
  | nil => simp [h] at hinv
  | cons x xs => simp

/-- Under c. 1055 §1 and c. 1057 §2, marriage is a covenant between a man and a
woman; an attempt between two persons of the same sex is invalid. -/
theorem same_sex_attempt_invalid (mc : MarriageCase)
    (hsex : mc.party1.sex = mc.party2.sex) :
    (evaluateMarriage mc).validity = .invalid ∧
    MarriageInvalidityGround.sameSexAttempt ∈ (evaluateMarriage mc).invalidityGrounds := by
  apply invalidityGround_implies_invalid
  unfold collectInvalidityGrounds
  simp [hsex]

/-- Under c. 1084 §3, sterility neither prohibits nor invalidates marriage
(leaving the evaluation completely unchanged). -/
theorem sterility_does_not_affect_evaluation (mc : MarriageCase) (s : Bool) :
    evaluateMarriage { mc with isSterile := s } = evaluateMarriage mc := by
  rfl

/-! ### 7.2 Never-Dispensable Impediments (cc. 1078 §3, 1084, 1085, 1091) -/

/-- No authority in any circumstance can validly dispense a never-dispensable
impediment (divine/natural law and c. 1078 §3). -/
theorem neverDispensable_cannot_be_dispensed
    (auth : AuthorityLevel) (imp : DirimentImpediment) (ctx : DispensationContext)
    (h : imp.isNeverDispensable = true) :
    canDispenseImpediment auth imp ctx = false := by
  unfold canDispenseImpediment
  simp [h]

/-- c. 1084 §1: No authority (not even the Apostolic See, even in danger of death)
can dispense from antecedent and perpetual impotence. -/
theorem cannot_dispense_impotence (auth : AuthorityLevel) (ctx : DispensationContext) :
    canDispenseImpediment auth .impotence ctx = false :=
  neverDispensable_cannot_be_dispensed auth .impotence ctx rfl

/-- c. 1085 §1: No authority can dispense from the impediment of a prior valid bond. -/
theorem cannot_dispense_priorBond (auth : AuthorityLevel) (ctx : DispensationContext) :
    canDispenseImpediment auth .priorBond ctx = false :=
  neverDispensable_cannot_be_dispensed auth .priorBond ctx rfl

/-- c. 1078 §3 & c. 1091 §1: No authority can ever dispense from consanguinity
in any degree of the direct line. -/
theorem cannot_dispense_direct_consanguinity
    (auth : AuthorityLevel) (deg : Nat) (ctx : DispensationContext) :
    canDispenseImpediment auth (.consanguinity ⟨.direct, deg⟩) ctx = false :=
  neverDispensable_cannot_be_dispensed auth (.consanguinity ⟨.direct, deg⟩) ctx rfl

/-- c. 1078 §3 & c. 1091 §2: No authority can ever dispense from consanguinity
in the 2nd degree of the collateral line (siblings). -/
theorem cannot_dispense_sibling_consanguinity
    (auth : AuthorityLevel) (ctx : DispensationContext) :
    canDispenseImpediment auth (.consanguinity ⟨.collateral, 2⟩) ctx = false :=
  neverDispensable_cannot_be_dispensed auth (.consanguinity ⟨.collateral, 2⟩) ctx rfl

/-- No list of dispensations can ever validly dispense a never-dispensable impediment. -/
theorem neverDispensable_never_dispensed (mc : MarriageCase) (imp : DirimentImpediment)
    (h : imp.isNeverDispensable = true) :
    isImpedimentDispensed mc imp = false := by
  unfold isImpedimentDispensed
  rw [List.any_eq_false]
  intro d _
  by_cases heq : d.impediment = imp
  · subst heq
    simp [isValidImpedimentDispensation, neverDispensable_cannot_be_dispensed _ _ _ h]
  · simp [heq]

/-! ### 7.3 Dispensation Hierarchy, Apostolic-See Reservations & Emergency Faculties (cc. 1078–1080) -/

/-- Authority monotonicity of impediment dispensation: if `auth1` stands at or above
`auth2` in the canonical hierarchy, `auth1` can dispense every impediment that
`auth2` can dispense in the same context. -/
theorem canDispenseImpediment_monotone
    {auth1 auth2 : AuthorityLevel} {imp : DirimentImpediment} {ctx : DispensationContext}
    (hge : auth1.atLeast auth2 = true)
    (hdisp : canDispenseImpediment auth2 imp ctx = true) :
    canDispenseImpediment auth1 imp ctx = true := by
  unfold canDispenseImpediment at hdisp ⊢
  by_cases hnev : imp.isNeverDispensable = true
  · simp [hnev] at hdisp
  · simp only [hnev, Bool.false_eq_true, ↓reduceIte] at hdisp ⊢
    cases auth1 <;> cases auth2 <;> cases ctx <;>
      simp_all [AuthorityLevel.atLeast, AuthorityLevel.rank,
        AuthorityLevel.isLocalOrdinaryOrHigher]

/-- c. 1078 §2: No authority below the Apostolic See (including a local ordinary
or diocesan bishop) can ordinarily dispense an Apostolic-See-reserved impediment. -/
theorem nonPapal_cannot_ordinarily_dispense_reserved
    (auth : AuthorityLevel) (imp : DirimentImpediment)
    (hne : auth ≠ .apostolicSee)
    (hres : imp.isReservedToApostolicSee = true) :
    canDispenseImpediment auth imp .ordinary = false := by
  unfold canDispenseImpediment
  have hnev := DirimentImpediment.reserved_implies_not_neverDispensable imp hres
  simp [hnev, hne, hres]

/-- c. 1078 §2 n. 1: Local ordinary cannot ordinarily dispense sacred orders (c. 1087). -/
theorem localOrdinary_cannot_ordinarily_dispense_sacredOrders (ord : SacredOrder) :
    canDispenseImpediment .localOrdinary (.sacredOrders ord) .ordinary = false :=
  nonPapal_cannot_ordinarily_dispense_reserved .localOrdinary (.sacredOrders ord)
    (by decide) rfl

/-- c. 1078 §2 n. 1: Local ordinary cannot ordinarily dispense a public perpetual
vow of chastity in a religious institute of pontifical right (c. 1088). -/
theorem localOrdinary_cannot_ordinarily_dispense_pontificalVow :
    canDispenseImpediment .localOrdinary (.perpetualVowOfChastity true) .ordinary = false :=
  nonPapal_cannot_ordinarily_dispense_reserved .localOrdinary (.perpetualVowOfChastity true)
    (by decide) rfl

/-- c. 1078 §2 n. 2: Local ordinary cannot ordinarily dispense the impediment of
crime (c. 1090). -/
theorem localOrdinary_cannot_ordinarily_dispense_crime (k : CrimeKind) :
    canDispenseImpediment .localOrdinary (.crime k) .ordinary = false :=
  nonPapal_cannot_ordinarily_dispense_reserved .localOrdinary (.crime k)
    (by decide) rfl

/-- c. 1078 §1 & c. 1088: Contrast — a public perpetual vow in a religious
institute of *diocesan* right is NOT reserved to the Apostolic See and CAN be
dispensed ordinarily by the local ordinary. -/
theorem localOrdinary_can_ordinarily_dispense_diocesanVow :
    canDispenseImpediment .localOrdinary (.perpetualVowOfChastity false) .ordinary = true := by
  decide

/-- c. 1078 §2: The Apostolic See CAN dispense every Apostolic-See-reserved impediment. -/
theorem apostolicSee_can_dispense_reserved (imp : DirimentImpediment)
    (hres : imp.isReservedToApostolicSee = true) (ctx : DispensationContext) :
    canDispenseImpediment .apostolicSee imp ctx = true := by
  unfold canDispenseImpediment
  have hnev := DirimentImpediment.reserved_implies_not_neverDispensable imp hres
  simp [hnev]

/-- c. 1079 §1: In urgent danger of death, the local ordinary can dispense every
dispensable ecclesiastical impediment *except* the sacred order of presbyterate
(and episcopate). -/
theorem danger_of_death_localOrdinary_dispenses_except_presbyterate
    (imp : DirimentImpediment)
    (hdisp : imp.isNeverDispensable = false)
    (hnotPresb : imp.isPresbyterateImpediment = false) :
    canDispenseImpediment .localOrdinary imp .dangerOfDeath = true := by
  unfold canDispenseImpediment
  simp [hdisp, hnotPresb, AuthorityLevel.isLocalOrdinaryOrHigher,
    AuthorityLevel.atLeast, AuthorityLevel.rank]

/-- c. 1079 §1: Even in urgent danger of death, the local ordinary CANNOT
dispense from the impediment arising from the sacred order of presbyterate. -/
theorem danger_of_death_localOrdinary_cannot_dispense_presbyterate :
    canDispenseImpediment .localOrdinary (.sacredOrders .presbyterate) .dangerOfDeath = false := by
  decide

/-- c. 1079 §§1–3: No authority below the Apostolic See (local ordinary, diocesan
bishop, pastor, delegated priest, or confessor) can dispense the sacred order of
presbyterate or episcopate even in danger of death. -/
theorem danger_of_death_nonPapal_cannot_dispense_presbyterate
    (auth : AuthorityLevel) (ord : SacredOrder)
    (hne : auth ≠ .apostolicSee)
    (hord : ord.isPresbyterateOrHigher = true)
    (ctx : DispensationContext) :
    canDispenseImpediment auth (.sacredOrders ord) ctx = false := by
  unfold canDispenseImpediment
  cases ctx <;>
    simp [DirimentImpediment.isNeverDispensable, hne,
      DirimentImpediment.isReservedToApostolicSee,
      DirimentImpediment.isPresbyterateImpediment,
      DirimentImpediment.isReserved1078_2_1, hord]

/-- c. 1079 §1: In urgent danger of death, the local ordinary CAN dispense from
the sacred order of the diaconate (unlike the presbyterate), a pontifical
perpetual vow of chastity, and the impediment of crime. -/
theorem danger_of_death_localOrdinary_expanded_faculties :
    canDispenseImpediment .localOrdinary (.sacredOrders .diaconate) .dangerOfDeath = true ∧
    canDispenseImpediment .localOrdinary (.perpetualVowOfChastity true) .dangerOfDeath = true ∧
    canDispenseImpediment .localOrdinary (.crime .individualConjugicide) .dangerOfDeath = true ∧
    canDispenseImpediment .localOrdinary (.crime .mutualCooperation) .dangerOfDeath = true := by
  decide

/-- c. 1079 §2: In urgent danger of death when the local ordinary cannot be
reached, a pastor, delegated sacred minister, or c. 1116 §2 assisting priest
can dispense any dispensable ecclesiastical impediment except presbyterate/episcopate. -/
theorem danger_of_death_unreachable_ministers_dispense
    (auth : AuthorityLevel) (imp : DirimentImpediment)
    (hdisp : imp.isNeverDispensable = false)
    (hnotPresb : imp.isPresbyterateImpediment = false) :
    canDispenseImpediment auth imp .dangerOfDeathOrdinaryUnreachable = true := by
  unfold canDispenseImpediment
  cases auth <;> simp [hdisp, hnotPresb]

/-- c. 1080 §1: In an urgent *omnia parata* wedding case, the local ordinary can
dispense the impediment of crime (c. 1078 §2 n. 2), but still cannot dispense
sacred orders or a pontifical perpetual vow of chastity (c. 1078 §2 n. 1). -/
theorem omnia_parata_scope (k : CrimeKind) (ord : SacredOrder) :
    canDispenseImpediment .localOrdinary (.crime k) (.urgentOmniaParata false) = true ∧
    canDispenseImpediment .localOrdinary (.sacredOrders ord) (.urgentOmniaParata false) = false ∧
    canDispenseImpediment .localOrdinary (.perpetualVowOfChastity true) (.urgentOmniaParata false) = false := by
  cases k <;> cases ord <;> decide

/-! ### 7.4 Effect of Undispensed Diriment Impediments (c. 1073) -/

/-- c. 1073: Any active, undispensed diriment impediment renders a marriage
invalid and appears among its structured invalidity grounds. -/
theorem undispensed_impediment_invalidates (mc : MarriageCase) (imp : DirimentImpediment)
    (hact : imp ∈ activeImpediments mc)
    (hundisp : isImpedimentDispensed mc imp = false) :
    (evaluateMarriage mc).validity = .invalid ∧
    MarriageInvalidityGround.undispensedImpediment imp ∈ (evaluateMarriage mc).invalidityGrounds := by
  apply invalidityGround_implies_invalid
  unfold collectInvalidityGrounds
  have hmem : imp ∈ (activeImpediments mc).filter (fun i => !isImpedimentDispensed mc i) := by
    rw [List.mem_filter]
    exact ⟨hact, by simp [hundisp]⟩
  have hmap : MarriageInvalidityGround.undispensedImpediment imp ∈
      ((activeImpediments mc).filter (fun i => !isImpedimentDispensed mc i)).map
        MarriageInvalidityGround.undispensedImpediment :=
    List.mem_map_of_mem hmem
  exact List.mem_append_left _ (List.mem_append_left _ (List.mem_append_right _ hmap))

/-- Converse of c. 1073: In every valid marriage, every active diriment impediment
must have been validly dispensed. -/
theorem valid_marriage_has_all_impediments_dispensed (mc : MarriageCase)
    (hvalid : (evaluateMarriage mc).validity = .valid)
    (imp : DirimentImpediment) (hact : imp ∈ activeImpediments mc) :
    isImpedimentDispensed mc imp = true := by
  cases hdisp : isImpedimentDispensed mc imp with
  | true => rfl
  | false =>
    have ⟨hinv, _⟩ := undispensed_impediment_invalidates mc imp hact hdisp
    rw [hvalid] at hinv
    cases hinv

/-- c. 1084 §1: Antecedent and perpetual impotence invalidates marriage regardless
of any attempted dispensations. -/
theorem impotence_invalidates_regardless_of_dispensations
    (mc : MarriageCase) (himp : mc.hasAntecedentPerpetualImpotence = true)
    (disps : List ImpedimentDispensation) :
    (evaluateMarriage { mc with dispensations := disps }).validity = .invalid := by
  let mc' := { mc with dispensations := disps }
  have hact : DirimentImpediment.impotence ∈ activeImpediments mc' := by
    unfold activeImpediments
    simp [mc', himp]
  have hundisp := neverDispensable_never_dispensed mc' .impotence rfl
  exact (undispensed_impediment_invalidates mc' .impotence hact hundisp).1

/-- c. 1085 §1: A prior valid bond (*ligamen*) invalidates any attempted subsequent
marriage regardless of any attempted dispensations. -/
theorem priorBond_invalidates_regardless_of_dispensations
    (mc : MarriageCase) (hbond : mc.hasPriorValidBond = true)
    (disps : List ImpedimentDispensation) :
    (evaluateMarriage { mc with dispensations := disps }).validity = .invalid := by
  let mc' := { mc with dispensations := disps }
  have hact : DirimentImpediment.priorBond ∈ activeImpediments mc' := by
    unfold activeImpediments
    simp [mc', hbond]
  have hundisp := neverDispensable_never_dispensed mc' .priorBond rfl
  exact (undispensed_impediment_invalidates mc' .priorBond hact hundisp).1

/-- c. 1091 §1 & c. 1078 §3: Consanguinity in any degree (`deg ≥ 1`) of the direct
line invalidates marriage regardless of any attempted dispensations. -/
theorem direct_consanguinity_invalidates_regardless_of_dispensations
    (mc : MarriageCase) {deg : Nat} (hdeg : deg ≥ 1)
    (hcons : mc.consanguinity = some ⟨.direct, deg⟩)
    (disps : List ImpedimentDispensation) :
    (evaluateMarriage { mc with dispensations := disps }).validity = .invalid := by
  let mc' := { mc with dispensations := disps }
  have hact : DirimentImpediment.consanguinity ⟨.direct, deg⟩ ∈ activeImpediments mc' := by
    unfold activeImpediments
    simp [mc', hcons, isConsanguinityImpediment, hdeg, DirimentImpediment.isNeverDispensable]
  have hundisp := neverDispensable_never_dispensed mc' (.consanguinity ⟨.direct, deg⟩) rfl
  exact (undispensed_impediment_invalidates mc' (.consanguinity ⟨.direct, deg⟩) hact hundisp).1

/-- c. 1091 §2 & c. 1078 §3: Consanguinity in the 2nd degree of the collateral line
(siblings) invalidates marriage regardless of any attempted dispensations. -/
theorem sibling_consanguinity_invalidates_regardless_of_dispensations
    (mc : MarriageCase)
    (hcons : mc.consanguinity = some ⟨.collateral, 2⟩)
    (disps : List ImpedimentDispensation) :
    (evaluateMarriage { mc with dispensations := disps }).validity = .invalid := by
  let mc' := { mc with dispensations := disps }
  have hact : DirimentImpediment.consanguinity ⟨.collateral, 2⟩ ∈ activeImpediments mc' := by
    unfold activeImpediments
    simp [mc', hcons, isConsanguinityImpediment, DirimentImpediment.isNeverDispensable]
  have hundisp := neverDispensable_never_dispensed mc' (.consanguinity ⟨.collateral, 2⟩) rfl
  exact (undispensed_impediment_invalidates mc' (.consanguinity ⟨.collateral, 2⟩) hact hundisp).1

/-- c. 1086 §1 vs c. 1124: Disparity of cult (Catholic + unbaptized) creates a
diriment impediment that invalidates absent dispensation, whereas a mixed marriage
(Catholic + baptized non-Catholic) does NOT create disparity of cult. -/
theorem mixed_marriage_has_no_disparity_of_cult (p1 p2 : Person)
    (hmixed : isMixedMarriage p1 p2 = true) :
    hasDisparityOfCult p1 p2 = false := by
  unfold isMixedMarriage at hmixed
  unfold hasDisparityOfCult
  cases h1 : p1.baptism <;> cases h2 : p2.baptism <;>
    simp [Person.isCatholic, Person.isBaptized,
      BaptismStatus.isCatholic, BaptismStatus.isBaptized, h1, h2] at hmixed ⊢

/-! ### 7.5 Consanguinity & Affinity Bridges with `CanonLaw.Basic` (cc. 108–109, 1091–1092) -/

/-- Any direct-line consanguinity computed by the Roman method (`romanConsanguinity`)
is both a diriment impediment (c. 1091 §1) and never dispensable (c. 1078 §3). -/
theorem romanConsanguinity_direct_impediment_undispensable {d1 d2 deg : Nat}
    (h : romanConsanguinity d1 d2 = some ⟨.direct, deg⟩) :
    isConsanguinityImpediment ⟨.direct, deg⟩ = true ∧
    (DirimentImpediment.consanguinity ⟨.direct, deg⟩).isNeverDispensable = true := by
  have hge := romanConsanguinity_direct_ge_one h
  simp [isConsanguinityImpediment, hge, DirimentImpediment.isNeverDispensable]

/-- Siblings (`romanConsanguinity 1 1 = some ⟨.collateral, 2⟩`) incur a
consanguinity impediment (c. 1091 §2) that can never be dispensed (c. 1078 §3). -/
theorem romanConsanguinity_siblings_undispensable :
    romanConsanguinity 1 1 = some ⟨.collateral, 2⟩ ∧
    isConsanguinityImpediment ⟨.collateral, 2⟩ = true ∧
    ∀ auth ctx, canDispenseImpediment auth (.consanguinity ⟨.collateral, 2⟩) ctx = false := by
  refine ⟨rfl, rfl, fun auth ctx => cannot_dispense_sibling_consanguinity auth ctx⟩

/-- First cousins (`romanConsanguinity 2 2 = some ⟨.collateral, 4⟩`) incur a
consanguinity impediment (c. 1091 §2) that IS dispensable by the local ordinary
under c. 1078 §1. -/
theorem romanConsanguinity_first_cousins_dispensable :
    romanConsanguinity 2 2 = some ⟨.collateral, 4⟩ ∧
    isConsanguinityImpediment ⟨.collateral, 4⟩ = true ∧
    canDispenseImpediment .localOrdinary (.consanguinity ⟨.collateral, 4⟩) .ordinary = true := by
  decide

/-- First cousins once removed (5th degree) and second cousins (6th degree) do NOT
incur a consanguinity impediment under c. 1091 §2. -/
theorem romanConsanguinity_beyond_fourth_no_impediment :
    (∀ k, romanConsanguinity 2 3 = some k → isConsanguinityImpediment k = false) ∧
    (∀ k, romanConsanguinity 3 3 = some k → isConsanguinityImpediment k = false) := by
  decide

/-- c. 109 §1 & c. 1092: An invalid marriage generates no affinity impediment,
and collateral affinity never invalidates under the 1983 CIC. -/
theorem affinity_requires_valid_marriage_and_direct_line (k : KinshipRelation) (deg : Nat) :
    isAffinityImpediment ⟨false, k⟩ = false ∧
    isAffinityImpediment ⟨true, ⟨.collateral, deg⟩⟩ = false := by
  simp [isAffinityImpediment, AffinityRelation.toKinship]

/-! ### 7.6 Matrimonial Consent Cannot Be Supplied by Human Power (cc. 1057 §1, 1095–1103) -/

/-- c. 1057 §1: No human power can supply matrimonial consent. Any consent defect
present in `mc.consentDefects` renders the marriage invalid regardless of any
impediment dispensations or form dispensation granted by any authority. -/
theorem consent_defect_invalidates_regardless_of_dispensations
    (mc : MarriageCase) (d : ConsentDefect) (hd : d ∈ mc.consentDefects)
    (disps : List ImpedimentDispensation) (fdisp : Option FormDispensation) :
    (evaluateMarriage { mc with dispensations := disps, formDispensation := fdisp }).validity = .invalid ∧
    MarriageInvalidityGround.consentDefect d ∈
      (evaluateMarriage { mc with dispensations := disps, formDispensation := fdisp }).invalidityGrounds := by
  let mc' := { mc with dispensations := disps, formDispensation := fdisp }
  apply invalidityGround_implies_invalid
  unfold collectInvalidityGrounds
  have hact : d ∈ activeConsentDefects mc' := by
    unfold activeConsentDefects
    exact List.mem_append_left _ (List.mem_append_right _ hd)
  have hmap : MarriageInvalidityGround.consentDefect d ∈
      (activeConsentDefects mc').map MarriageInvalidityGround.consentDefect :=
    List.mem_map_of_mem hact
  exact List.mem_append_left _ (List.mem_append_right _ hmap)

/-- c. 1095 n. 1 & c. 1057 §1: If either party lacks sufficient use of reason,
the marriage is invalid regardless of any dispensations. -/
theorem lack_of_use_of_reason_invalidates
    (mc : MarriageCase)
    (hreason : mc.party1.hasUseOfReason = false ∨ mc.party2.hasUseOfReason = false)
    (disps : List ImpedimentDispensation) (fdisp : Option FormDispensation) :
    (evaluateMarriage { mc with dispensations := disps, formDispensation := fdisp }).validity = .invalid ∧
    MarriageInvalidityGround.consentDefect .lackOfUseOfReason ∈
      (evaluateMarriage { mc with dispensations := disps, formDispensation := fdisp }).invalidityGrounds := by
  let mc' := { mc with dispensations := disps, formDispensation := fdisp }
  apply invalidityGround_implies_invalid
  unfold collectInvalidityGrounds
  have hcond : (!mc'.party1.hasUseOfReason || !mc'.party2.hasUseOfReason) = true := by
    rcases hreason with h1 | h2
    · simp [mc', h1]
    · simp [mc', h2]
  have hact : ConsentDefect.lackOfUseOfReason ∈ activeConsentDefects mc' := by
    unfold activeConsentDefects
    simp [hcond]
  have hmap : MarriageInvalidityGround.consentDefect .lackOfUseOfReason ∈
      (activeConsentDefects mc').map MarriageInvalidityGround.consentDefect :=
    List.mem_map_of_mem hact
  exact List.mem_append_left _ (List.mem_append_right _ hmap)

/-- c. 1102 §1 & c. 1057 §1: A marriage subject to a condition about the future
cannot be contracted validly, regardless of any dispensations. -/
theorem future_condition_invalidates_regardless_of_dispensations
    (mc : MarriageCase) (hf : MatrimonialCondition.future ∈ mc.conditions)
    (disps : List ImpedimentDispensation) (fdisp : Option FormDispensation) :
    (evaluateMarriage { mc with dispensations := disps, formDispensation := fdisp }).validity = .invalid ∧
    MarriageInvalidityGround.consentDefect .futureCondition ∈
      (evaluateMarriage { mc with dispensations := disps, formDispensation := fdisp }).invalidityGrounds := by
  let mc' := { mc with dispensations := disps, formDispensation := fdisp }
  apply invalidityGround_implies_invalid
  unfold collectInvalidityGrounds
  have hcond : ConsentDefect.futureCondition ∈ conditionDefects mc'.conditions := by
    unfold conditionDefects
    rw [List.mem_filterMap]
    exact ⟨.future, hf, rfl⟩
  have hact : ConsentDefect.futureCondition ∈ activeConsentDefects mc' := by
    unfold activeConsentDefects
    exact List.mem_append_right _ hcond
  have hmap : MarriageInvalidityGround.consentDefect .futureCondition ∈
      (activeConsentDefects mc').map MarriageInvalidityGround.consentDefect :=
    List.mem_map_of_mem hact
  exact List.mem_append_left _ (List.mem_append_right _ hmap)

/-- c. 1102 §2: A marriage subject to a past or present condition that does not
in fact hold is invalid, regardless of any dispensations. -/
theorem unfulfilled_past_present_condition_invalidates
    (mc : MarriageCase) (perm : Bool)
    (hu : MatrimonialCondition.pastOrPresent false perm ∈ mc.conditions)
    (disps : List ImpedimentDispensation) (fdisp : Option FormDispensation) :
    (evaluateMarriage { mc with dispensations := disps, formDispensation := fdisp }).validity = .invalid := by
  let mc' := { mc with dispensations := disps, formDispensation := fdisp }
  have hground : MarriageInvalidityGround.consentDefect .unfulfilledPastOrPresentCondition ∈
      collectInvalidityGrounds mc' := by
    unfold collectInvalidityGrounds
    have hcond : ConsentDefect.unfulfilledPastOrPresentCondition ∈ conditionDefects mc'.conditions := by
      unfold conditionDefects
      rw [List.mem_filterMap]
      exact ⟨.pastOrPresent false perm, hu, rfl⟩
    have hact : ConsentDefect.unfulfilledPastOrPresentCondition ∈ activeConsentDefects mc' := by
      unfold activeConsentDefects
      exact List.mem_append_right _ hcond
    exact List.mem_append_left _ (List.mem_append_right _ (List.mem_map_of_mem hact))
  exact (invalidityGround_implies_invalid hground).1

/-! ### 7.7 Canonical Form, Non-Catholics, Extraordinary Form & Form Dispensations (cc. 1108, 1116, 1117, 1127, 1079) -/

/-- c. 1117: Two non-Catholics are not bound by canonical form. -/
theorem two_non_catholics_not_bound_by_form (p1 p2 : Person)
    (h1 : p1.isCatholic = false) (h2 : p2.isCatholic = false) :
    boundByCanonicalForm p1 p2 = false := by
  simp [boundByCanonicalForm, h1, h2]

/-- c. 1117: Any marriage between two non-Catholics automatically satisfies the
canonical form check regardless of the ceremony form used. -/
theorem two_non_catholics_satisfy_form (mc : MarriageCase)
    (h1 : mc.party1.isCatholic = false) (h2 : mc.party2.isCatholic = false) :
    satisfiesCanonicalForm mc = true := by
  simp [satisfiesCanonicalForm, boundByCanonicalForm, h1, h2]

/-- c. 1117: Lack of canonical form can never be an invalidity ground for a
marriage between two non-Catholics. -/
theorem two_non_catholics_no_form_invalidity (mc : MarriageCase)
    (h1 : mc.party1.isCatholic = false) (h2 : mc.party2.isCatholic = false) :
    MarriageInvalidityGround.lackOfCanonicalForm ∉ (evaluateMarriage mc).invalidityGrounds := by
  have hform := two_non_catholics_satisfy_form mc h1 h2
  have hnotmem : MarriageInvalidityGround.lackOfCanonicalForm ∉ collectInvalidityGrounds mc := by
    unfold collectInvalidityGrounds
    simp only [hform, ↓reduceIte, List.append_nil, List.mem_append, not_or]
    refine ⟨⟨?_, ?_⟩, ?_⟩
    · split <;> simp
    · intro h
      rw [List.mem_map] at h
      rcases h with ⟨_, _, heq⟩
      cases heq
    · intro h
      rw [List.mem_map] at h
      rcases h with ⟨_, _, heq⟩
      cases heq
  unfold evaluateMarriage
  cases h : collectInvalidityGrounds mc with
  | nil => simp
  | cons x xs =>
    rw [h] at hnotmem
    simpa using hnotmem

/-- c. 1108 & c. 1117: A marriage involving at least one Catholic celebrated
merely in a public non-canonical ceremony without a dispensation from form is
invalid for lack of canonical form. -/
theorem catholic_public_noncanonical_without_dispensation_invalid (mc : MarriageCase)
    (hcath : mc.party1.isCatholic = true ∨ mc.party2.isCatholic = true)
    (hform : mc.form = .publicNonCanonical)
    (hdisp : mc.formDispensation = none) :
    (evaluateMarriage mc).validity = .invalid ∧
    MarriageInvalidityGround.lackOfCanonicalForm ∈ (evaluateMarriage mc).invalidityGrounds := by
  apply invalidityGround_implies_invalid
  unfold collectInvalidityGrounds
  have hbound : boundByCanonicalForm mc.party1 mc.party2 = true := by
    unfold boundByCanonicalForm
    rcases hcath with h1 | h2
    · simp [h1]
    · simp [h2]
  have hsat : satisfiesCanonicalForm mc = false := by
    simp [satisfiesCanonicalForm, hasValidFormDispensation, hbound, hform, hdisp]
  simp [hsat]

/-- c. 1116 §1 n. 1: In danger of death, when a competent assistant cannot be
present or approached without grave inconvenience, contracting before at least
two witnesses validly satisfies canonical form even without a priest, deacon, or
form dispensation. -/
theorem extraordinary_form_valid_in_danger_of_death (mc : MarriageCase)
    (hdanger : mc.party1.inDangerOfDeath = true ∨ mc.party2.inDangerOfDeath = true)
    {foreseen : Bool} {wc : Nat} {called : Bool}
    (hwc : wc ≥ 2)
    (hform : mc.form = .extraordinaryBeforeWitnesses true foreseen wc called) :
    satisfiesCanonicalForm mc = true := by
  have hd : mc.anyPartyInDangerOfDeath = true := by
    unfold MarriageCase.anyPartyInDangerOfDeath
    rcases hdanger with h1 | h2
    · simp [h1]
    · simp [h2]
  unfold satisfiesCanonicalForm
  by_cases hbound : boundByCanonicalForm mc.party1 mc.party2 = true
  · simp only [hbound, Bool.not_true, Bool.false_eq_true, ↓reduceIte]
    by_cases hfd : hasValidFormDispensation mc = true
    · simp [hfd]
    · simp [hfd, hform, hwc, hd]
  · simp [hbound]

/-- c. 1116 §1 n. 2: Outside danger of death, extraordinary form before at least
two witnesses validly satisfies canonical form when a competent assistant is
unreachable without grave inconvenience and this is prudently foreseen to last
for a month. -/
theorem extraordinary_form_valid_foreseen_one_month (mc : MarriageCase)
    {wc : Nat} {called : Bool} (hwc : wc ≥ 2)
    (hform : mc.form = .extraordinaryBeforeWitnesses true true wc called) :
    satisfiesCanonicalForm mc = true := by
  unfold satisfiesCanonicalForm
  by_cases hbound : boundByCanonicalForm mc.party1 mc.party2 = true
  · simp only [hbound, Bool.not_true, Bool.false_eq_true, ↓reduceIte]
    by_cases hfd : hasValidFormDispensation mc = true
    · simp [hfd]
    · simp [hfd, hform, hwc]
  · simp [hbound]

/-- c. 1116 §1: Extraordinary form before fewer than two witnesses does not
satisfy canonical form for a marriage bound by form without form dispensation. -/
theorem extraordinary_form_requires_two_witnesses (mc : MarriageCase)
    (hcath : mc.party1.isCatholic = true ∨ mc.party2.isCatholic = true)
    (hdisp : mc.formDispensation = none)
    {unreach foreseen called : Bool} {wc : Nat} (hwc : wc < 2)
    (hform : mc.form = .extraordinaryBeforeWitnesses unreach foreseen wc called) :
    satisfiesCanonicalForm mc = false := by
  have hbound : boundByCanonicalForm mc.party1 mc.party2 = true := by
    unfold boundByCanonicalForm
    rcases hcath with h1 | h2
    · simp [h1]
    · simp [h2]
  have hnotge : ¬ (wc ≥ 2) := Nat.not_le.mpr hwc
  simp [satisfiesCanonicalForm, hasValidFormDispensation, hbound, hdisp, hform, hnotge]

/-- c. 1127 §2 & c. 1129: In ordinary circumstances, the local ordinary CAN
dispense a mixed or disparity-of-cult marriage from canonical form provided a
public form of celebration is observed, but CANNOT ordinarily dispense two
Catholics from canonical form (1985 Authentic Interpretation). -/
theorem form_dispensation_ordinary_localOrdinary_boundary (p1 p2 : Person)
    (h1 : p1.isCatholic = true) :
    (p2.isCatholic = false →
      isValidFormDispensation p1 p2 false .publicNonCanonical ⟨.localOrdinary, .ordinary⟩ = true) ∧
    (p2.isCatholic = true →
      isValidFormDispensation p1 p2 false .publicNonCanonical ⟨.localOrdinary, .ordinary⟩ = false) := by
  constructor
  · intro h2
    simp [isValidFormDispensation, h1, h2, AuthorityLevel.isLocalOrdinaryOrHigher,
      AuthorityLevel.atLeast, AuthorityLevel.rank, CelebrationForm.isPublicForm]
  · intro h2
    simp [isValidFormDispensation, h1, h2]

/-- c. 1079 §1: In urgent danger of death, the local ordinary CAN dispense from
canonical form even when both contracting parties are Catholic. -/
theorem danger_of_death_localOrdinary_dispenses_form_two_catholics
    (p1 p2 : Person) (form : CelebrationForm) :
    isValidFormDispensation p1 p2 true form ⟨.localOrdinary, .dangerOfDeath⟩ = true := by
  simp [isValidFormDispensation, AuthorityLevel.isLocalOrdinaryOrHigher,
    AuthorityLevel.atLeast, AuthorityLevel.rank]

/-! ### 7.8 End-to-End Case-Level Theorems (cc. 1055, 1079 §1, 1083, 1086, 1124) -/

/-- c. 1087 & c. 1079 §1: A Catholic priest (or bishop) attempts marriage
invalidly even in urgent danger of death unless dispensed by the Apostolic See
itself. -/
theorem presbyterate_invalidates_without_papal_dispensation
    (mc : MarriageCase)
    (hcath : mc.party1.isCatholic = true)
    (hpriest : mc.party1.clericalState = .priest)
    (hnonPapal : ∀ d ∈ mc.dispensations, d.authority ≠ .apostolicSee) :
    (evaluateMarriage mc).validity = .invalid ∧
    MarriageInvalidityGround.undispensedImpediment (.sacredOrders .presbyterate) ∈
      (evaluateMarriage mc).invalidityGrounds := by
  have hact : DirimentImpediment.sacredOrders .presbyterate ∈ activeImpediments mc := by
    unfold activeImpediments MarriageCase.involvesCatholic
    cases mc.party2.clericalState <;>
      simp [hcath, hpriest, SacredOrder.ofClericalState]
  have hundisp : isImpedimentDispensed mc (.sacredOrders .presbyterate) = false := by
    unfold isImpedimentDispensed
    rw [List.any_eq_false]
    intro d hd
    by_cases heq : d.impediment = .sacredOrders .presbyterate
    · have hne := hnonPapal d hd
      have hcant := danger_of_death_nonPapal_cannot_dispense_presbyterate
        d.authority .presbyterate hne rfl d.context
      simp [isValidImpedimentDispensation, heq, hcant]
    · simp [heq]
  exact undispensed_impediment_invalidates mc (.sacredOrders .presbyterate) hact hundisp

/-- c. 1083 §1: An underage male (`age < 16`) in a Catholic marriage incurs the
diriment impediment of age, invalidating the marriage absent dispensation. -/
theorem underage_male_invalidates_without_dispensation
    (mc : MarriageCase)
    (hcath : mc.involvesCatholic = true)
    (hsex : mc.party1.sex = .male) (hage : mc.party1.age < 16)
    (hundisp : isImpedimentDispensed mc .age = false) :
    (evaluateMarriage mc).validity = .invalid ∧
    MarriageInvalidityGround.undispensedImpediment .age ∈
      (evaluateMarriage mc).invalidityGrounds := by
  have hact : DirimentImpediment.age ∈ activeImpediments mc := by
    unfold activeImpediments
    have hnotge : ¬ (mc.party1.age ≥ 16) := Nat.not_le.mpr hage
    simp [hcath, meetsCanonicalAge, hsex, hnotge]
  exact undispensed_impediment_invalidates mc .age hact hundisp

/-- c. 1086 §1: Marriage between a Catholic and an unbaptized person incurs
disparity of cult and is invalid absent valid dispensation. -/
theorem disparity_of_cult_without_dispensation_invalid
    (mc : MarriageCase)
    (hcath : mc.party1.isCatholic = true)
    (hunbap : mc.party2.isBaptized = false)
    (hundisp : isImpedimentDispensed mc .disparityOfCult = false) :
    (evaluateMarriage mc).validity = .invalid ∧
    MarriageInvalidityGround.undispensedImpediment .disparityOfCult ∈
      (evaluateMarriage mc).invalidityGrounds := by
  have hact : DirimentImpediment.disparityOfCult ∈ activeImpediments mc := by
    unfold activeImpediments
    simp [hasDisparityOfCult, hcath, hunbap]
  exact undispensed_impediment_invalidates mc .disparityOfCult hact hundisp

/-- c. 1055 & c. 1124 (valid-yet-illicit mixed marriage): An unimpeded marriage
between an adult Catholic and an adult baptized non-Catholic celebrated in
ordinary canonical form with valid consent but *without* the c. 1124 permission
is VALID and SACRAMENTAL, yet ILLICIT. -/
theorem unimpeded_mixed_marriage_without_permission_valid_yet_illicit
    (p1 p2 : Person)
    (hsex : p1.sex ≠ p2.sex)
    (hage1 : meetsCanonicalAge p1 = true) (hage2 : meetsCanonicalAge p2 = true)
    (hb1 : p1.baptism = .baptizedCatholic) (hb2 : p2.baptism = .baptizedNonCatholic)
    (hr1 : p1.hasUseOfReason = true) (hr2 : p2.hasUseOfReason = true)
    (hc1 : p1.clericalState = .lay) (hc2 : p2.clericalState = .lay)
    (hv1 : p1.hasPerpetualPontificalVow = false) (hv2 : p2.hasPerpetualPontificalVow = false) :
    let mc : MarriageCase :=
      { party1 := p1
        party2 := p2
        form := .ordinaryCanonical true 2
        hasMixedMarriagePermission := false }
    (evaluateMarriage mc).outcome = ActOutcome.validIllicit ∧
    (evaluateMarriage mc).isSacramental = true ∧
    MarriageIlliceityGround.missingMixedMarriagePermission ∈
      (evaluateMarriage mc).illiceityGrounds := by
  dsimp only
  have hinv : collectInvalidityGrounds
      { party1 := p1, party2 := p2, form := .ordinaryCanonical true 2,
        hasMixedMarriagePermission := false } = [] := by
    unfold collectInvalidityGrounds activeImpediments activeConsentDefects
      conditionDefects satisfiesCanonicalForm hasValidFormDispensation boundByCanonicalForm
    simp [hsex, hage1, hage2, hb1, hb2, hr1, hr2, hc1, hc2, hv1, hv2,
      hasDisparityOfCult, Person.isCatholic, Person.isBaptized,
      BaptismStatus.isCatholic, BaptismStatus.isBaptized,
      SacredOrder.ofClericalState, MarriageCase.involvesCatholic]
  have hill : collectIlliceityGrounds
      { party1 := p1, party2 := p2, form := .ordinaryCanonical true 2,
        hasMixedMarriagePermission := false } = [.missingMixedMarriagePermission] := by
    unfold collectIlliceityGrounds hasValidFormDispensation
    simp [hb1, hb2, isMixedMarriage, hasDisparityOfCult, Person.isCatholic, Person.isBaptized,
      BaptismStatus.isCatholic, BaptismStatus.isBaptized, MarriageCase.involvesCatholic]
  unfold evaluateMarriage
  simp [hinv, hill, ActOutcome.validIllicit, hb1, hb2, Person.isBaptized, BaptismStatus.isBaptized]

/-! ### 7.9 Phase 2 Audit Theorems: c. 11 / c. 1059 Non-Catholic Scope & Boundary Precision -/

/-- Book I c. 11 & Book IV c. 1059: Two non-Catholics are NOT bound by merely
ecclesiastical matrimonial impediments (`age` c. 1083, `disparityOfCult` c. 1086,
`sacredOrders` c. 1087, `perpetualVowOfChastity` c. 1088, `abduction` c. 1089,
`crime` c. 1090, 3rd/4th-degree collateral `consanguinity` c. 1091, `affinity`
c. 1092, `publicPropriety` c. 1093, `legalRelationship` c. 1094) nor by merely
ecclesiastical illiceity grounds. Every impediment active for two non-Catholics
belongs exclusively to the never-dispensable class (divine/natural law & c. 1078 §3:
impotence, prior bond, direct-line consanguinity, and sibling consanguinity). -/
theorem two_non_catholics_not_bound_by_merely_ecclesiastical_impediments
    (mc : MarriageCase)
    (h1 : mc.party1.isCatholic = false) (h2 : mc.party2.isCatholic = false) :
    (∀ imp ∈ activeImpediments mc, imp.isNeverDispensable = true) ∧
    collectIlliceityGrounds mc = [] := by
  have hcath : mc.involvesCatholic = false := by
    simp [MarriageCase.involvesCatholic, h1, h2]
  have hdisp : hasDisparityOfCult mc.party1 mc.party2 = false := by
    simp [hasDisparityOfCult, h1, h2]
  have hmixed : isMixedMarriage mc.party1 mc.party2 = false := by
    simp [isMixedMarriage, h1, h2]
  have hform : boundByCanonicalForm mc.party1 mc.party2 = false := by
    simp [boundByCanonicalForm, h1, h2]
  constructor
  · intro imp hmem
    unfold activeImpediments at hmem
    simp only [hcath, hdisp, Bool.false_and, Bool.or_false, Bool.false_eq_true, ↓reduceIte,
      List.nil_append, List.append_nil] at hmem
    simp only [List.mem_append] at hmem
    rcases hmem with (himp | hbond) | hcons
    · split at himp
      · simp at himp
        subst himp
        rfl
      · cases himp
    · split at hbond
      · simp at hbond
        subst hbond
        rfl
      · cases hbond
    · cases hrel : mc.consanguinity with
      | none =>
        rw [hrel] at hcons
        cases hcons
      | some rel =>
        rw [hrel] at hcons
        dsimp only at hcons
        by_cases hic : isConsanguinityImpediment rel = true
        · simp only [hic, ↓reduceIte] at hcons
          by_cases hnev : (DirimentImpediment.consanguinity rel).isNeverDispensable = true
          · simp only [hnev, ↓reduceIte, List.mem_singleton] at hcons
            subst hcons
            exact hnev
          · simp [hnev] at hcons
        · simp [hic] at hcons
  · unfold collectIlliceityGrounds
    simp [hcath, hdisp, hmixed, hform]

/-- Book I c. 11 & Book IV cc. 1059, 1083, 1091, 1092, 1094, 1117: Positive witness
that two non-Catholics with opposite sex, use of reason, valid consent, and no
divine/natural impediments contract a VALID and LICIT marriage even when bearing
multiple Catholic ecclesiastical impediments (e.g., 4th-degree collateral
first-cousin consanguinity, Catholic age < 16/14, direct-line affinity, adoption,
and civil non-canonical ceremony without any Catholic dispensation). -/
theorem two_non_catholics_valid_despite_catholic_ecclesiastical_impediments
    (p1 p2 : Person)
    (hnc1 : p1.isCatholic = false) (hnc2 : p2.isCatholic = false)
    (hsex : p1.sex ≠ p2.sex)
    (hr1 : p1.hasUseOfReason = true) (hr2 : p2.hasUseOfReason = true)
    (aff : Option AffinityRelation) (adopt : Option KinshipRelation)
    (cr : Option CrimeKind) (abduct : Bool) (pubProp : Bool) (diocVow : Bool)
    (form : CelebrationForm) :
    let mc : MarriageCase := {
      party1 := p1
      party2 := p2
      hasPerpetualDiocesanVow := diocVow
      isAbductedOrDetained := abduct
      crime := cr
      consanguinity := some ⟨.collateral, 4⟩
      affinity := aff
      hasPublicProprietyFirstDegreeDirect := pubProp
      legalRelationship := adopt
      form := form
      formDispensation := none
      dispensations := []
    }
    (evaluateMarriage mc).outcome = ActOutcome.validLicit := by
  dsimp only
  have hcath : MarriageCase.involvesCatholic
      { party1 := p1, party2 := p2, hasPerpetualDiocesanVow := diocVow,
        isAbductedOrDetained := abduct, crime := cr, consanguinity := some ⟨.collateral, 4⟩,
        affinity := aff, hasPublicProprietyFirstDegreeDirect := pubProp,
        legalRelationship := adopt, form := form, formDispensation := none,
        dispensations := [] } = false := by
    simp [MarriageCase.involvesCatholic, hnc1, hnc2]
  have hinv : collectInvalidityGrounds
      { party1 := p1, party2 := p2, hasPerpetualDiocesanVow := diocVow,
        isAbductedOrDetained := abduct, crime := cr, consanguinity := some ⟨.collateral, 4⟩,
        affinity := aff, hasPublicProprietyFirstDegreeDirect := pubProp,
        legalRelationship := adopt, form := form, formDispensation := none,
        dispensations := [] } = [] := by
    unfold collectInvalidityGrounds activeImpediments activeConsentDefects
      conditionDefects satisfiesCanonicalForm boundByCanonicalForm
    simp [hsex, hcath, hnc1, hnc2, hr1, hr2, hasDisparityOfCult,
      isConsanguinityImpediment, DirimentImpediment.isNeverDispensable]
  have hill := (two_non_catholics_not_bound_by_merely_ecclesiastical_impediments
    { party1 := p1, party2 := p2, hasPerpetualDiocesanVow := diocVow,
      isAbductedOrDetained := abduct, crime := cr, consanguinity := some ⟨.collateral, 4⟩,
      affinity := aff, hasPublicProprietyFirstDegreeDirect := pubProp,
      legalRelationship := adopt, form := form, formDispensation := none,
      dispensations := [] } hnc1 hnc2).2
  unfold evaluateMarriage
  simp [hinv, hill, ActOutcome.validLicit]

/-- c. 1093: Public propriety arising from an invalid marriage applies if and only
if the underlying marriage was invalid, common life was established, and the blood
relation is strictly the 1st degree of the direct line (not 2nd-degree direct line
and not any collateral degree). -/
theorem publicPropriety_first_degree_direct_only
    (aff : AffinityRelation) (commonLife : Bool) :
    publicProprietyFromInvalidMarriage aff commonLife = true ↔
    (aff.marriageValid = false ∧ commonLife = true ∧ aff.spouseConsanguinity = ⟨.direct, 1⟩) := by
  unfold publicProprietyFromInvalidMarriage
  cases hmv : aff.marriageValid <;> cases commonLife <;> simp

/-- c. 1094: Legal relationship arising from adoption invalidates in any degree of
the direct line (`deg ≥ 1`) and in the 2nd degree of the collateral line (adoptive
siblings), is dispensable ordinarily by the local ordinary (c. 1078 §1), and does
NOT invalidate in the 3rd or 4th degree of the collateral line. -/
theorem legalRelationship_boundary (deg : Nat) :
    (deg ≥ 1 → isLegalRelationshipImpediment ⟨.direct, deg⟩ = true) ∧
    isLegalRelationshipImpediment ⟨.collateral, 2⟩ = true ∧
    (deg ≠ 2 → isLegalRelationshipImpediment ⟨.collateral, deg⟩ = false) ∧
    canDispenseImpediment .localOrdinary (.legalRelationship ⟨.direct, deg⟩) .ordinary = true ∧
    canDispenseImpediment .localOrdinary (.legalRelationship ⟨.collateral, 2⟩) .ordinary = true := by
  refine ⟨?_, by decide, ?_, ?_, by decide⟩
  · intro hge
    simp [isLegalRelationshipImpediment, hge]
  · intro hne
    simp [isLegalRelationshipImpediment, hne]
  · simp [canDispenseImpediment, DirimentImpediment.isNeverDispensable,
      DirimentImpediment.isReservedToApostolicSee, AuthorityLevel.isLocalOrdinaryOrHigher,
      AuthorityLevel.atLeast, AuthorityLevel.rank]

/-- c. 1127 §§1–2: For a Latin Catholic marrying an Eastern non-Catholic before an
Eastern sacred minister (with mixed-marriage permission):
- Without a dispensation from canonical form, the marriage is VALID and SACRAMENTAL
  yet ILLICIT (c. 1127 §1: canonical form required for liceity only).
- With a Local Ordinary dispensation from canonical form (c. 1127 §2), the marriage
  becomes VALID, LICIT, and SACRAMENTAL.
- Without a sacred minister present, canonical form fails even if an ordinary
  Local Ordinary form dispensation is attempted (`isPublicForm = false`). -/
theorem eastern_non_catholic_sacred_minister_form_rules
    (p1 p2 : Person)
    (hsex : p1.sex ≠ p2.sex)
    (hage1 : meetsCanonicalAge p1 = true) (hage2 : meetsCanonicalAge p2 = true)
    (hb1 : p1.baptism = .baptizedCatholic) (hb2 : p2.baptism = .baptizedNonCatholic)
    (hr1 : p1.hasUseOfReason = true) (hr2 : p2.hasUseOfReason = true)
    (hc1 : p1.clericalState = .lay) (hc2 : p2.clericalState = .lay)
    (hv1 : p1.hasPerpetualPontificalVow = false) (hv2 : p2.hasPerpetualPontificalVow = false) :
    let mcUndisp : MarriageCase :=
      { party1 := p1, party2 := p2
        form := .easternNonCatholicSacredMinister true
        formDispensation := none
        hasMixedMarriagePermission := true }
    let mcDisp : MarriageCase :=
      { mcUndisp with formDispensation := some ⟨.localOrdinary, .ordinary⟩ }
    let mcNoMinister : MarriageCase :=
      { mcDisp with form := .easternNonCatholicSacredMinister false }
    (evaluateMarriage mcUndisp).outcome = ActOutcome.validIllicit ∧
    (evaluateMarriage mcDisp).outcome = ActOutcome.validLicit ∧
    satisfiesCanonicalForm mcNoMinister = false := by
  dsimp only
  have hbase : activeImpediments
      { party1 := p1, party2 := p2, form := .easternNonCatholicSacredMinister true,
        formDispensation := none, hasMixedMarriagePermission := true } = [] := by
    unfold activeImpediments
    simp [hage1, hage2, hb1, hb2, hc1, hc2, hv1, hv2, hasDisparityOfCult,
      Person.isCatholic, Person.isBaptized, BaptismStatus.isCatholic,
      BaptismStatus.isBaptized, SacredOrder.ofClericalState, MarriageCase.involvesCatholic]
  have hcons : activeConsentDefects
      { party1 := p1, party2 := p2, form := .easternNonCatholicSacredMinister true,
        formDispensation := none, hasMixedMarriagePermission := true } = [] := by
    unfold activeConsentDefects conditionDefects
    simp [hr1, hr2]
  refine ⟨?_, ?_, ?_⟩
  · have hinv : collectInvalidityGrounds
        { party1 := p1, party2 := p2, form := .easternNonCatholicSacredMinister true,
          formDispensation := none, hasMixedMarriagePermission := true } = [] := by
      unfold collectInvalidityGrounds
      rw [hbase, hcons]
      unfold satisfiesCanonicalForm hasValidFormDispensation boundByCanonicalForm
      simp [hsex, hb1, hb2, isMixedMarriage, Person.isCatholic, Person.isBaptized,
        BaptismStatus.isCatholic, BaptismStatus.isBaptized]
    have hill : collectIlliceityGrounds
        { party1 := p1, party2 := p2, form := .easternNonCatholicSacredMinister true,
          formDispensation := none, hasMixedMarriagePermission := true } =
        [.easternRiteFormLiceityOnly] := by
      unfold collectIlliceityGrounds hasValidFormDispensation
      simp [hb1, hb2, isMixedMarriage, hasDisparityOfCult, Person.isCatholic, Person.isBaptized,
        BaptismStatus.isCatholic, BaptismStatus.isBaptized, MarriageCase.involvesCatholic]
    unfold evaluateMarriage
    simp [hinv, hill, ActOutcome.validIllicit]
  · have hinv : collectInvalidityGrounds
        { party1 := p1, party2 := p2, form := .easternNonCatholicSacredMinister true,
          formDispensation := some ⟨.localOrdinary, .ordinary⟩,
          hasMixedMarriagePermission := true } = [] := by
      unfold collectInvalidityGrounds
      have hact2 : activeImpediments
          { party1 := p1, party2 := p2, form := .easternNonCatholicSacredMinister true,
            formDispensation := some ⟨.localOrdinary, .ordinary⟩,
            hasMixedMarriagePermission := true } = [] := hbase
      have hcons2 : activeConsentDefects
          { party1 := p1, party2 := p2, form := .easternNonCatholicSacredMinister true,
            formDispensation := some ⟨.localOrdinary, .ordinary⟩,
            hasMixedMarriagePermission := true } = [] := hcons
      rw [hact2, hcons2]
      unfold satisfiesCanonicalForm hasValidFormDispensation isValidFormDispensation
        boundByCanonicalForm
      simp [hsex, hb1, hb2, Person.isCatholic, BaptismStatus.isCatholic,
        AuthorityLevel.isLocalOrdinaryOrHigher, AuthorityLevel.atLeast,
        AuthorityLevel.rank, CelebrationForm.isPublicForm]
    have hill : collectIlliceityGrounds
        { party1 := p1, party2 := p2, form := .easternNonCatholicSacredMinister true,
          formDispensation := some ⟨.localOrdinary, .ordinary⟩,
          hasMixedMarriagePermission := true } = [] := by
      unfold collectIlliceityGrounds hasValidFormDispensation isValidFormDispensation
      simp [hb1, hb2, isMixedMarriage, hasDisparityOfCult, Person.isCatholic, Person.isBaptized,
        BaptismStatus.isCatholic, BaptismStatus.isBaptized, MarriageCase.involvesCatholic,
        AuthorityLevel.isLocalOrdinaryOrHigher, AuthorityLevel.atLeast,
        AuthorityLevel.rank, CelebrationForm.isPublicForm]
    unfold evaluateMarriage
    simp [hinv, hill, ActOutcome.validLicit]
  · unfold satisfiesCanonicalForm hasValidFormDispensation isValidFormDispensation
      boundByCanonicalForm
    simp [hb1, hb2, Person.isCatholic, BaptismStatus.isCatholic, CelebrationForm.isPublicForm]

/-- cc. 1097 §2, 1098, 1099, 1101 §2: Exact consent-defect boundaries — error of
quality invalidates iff directly and principally intended (c. 1097 §2); error on
essential properties invalidates iff it determines the will (c. 1099); and fraud
(c. 1098) or any form of simulation (c. 1101 §2) invalidates regardless of any
dispensations. -/
theorem consent_defect_precision_boundaries
    (mc : MarriageCase) (sim : SimulationKind)
    (disps : List ImpedimentDispensation) (fdisp : Option FormDispensation) :
    errorOfQualityInvalidates false = false ∧
    errorOfQualityInvalidates true = true ∧
    errorOfEssentialPropertyInvalidates false = false ∧
    errorOfEssentialPropertyInvalidates true = true ∧
    (ConsentDefect.fraud ∈ mc.consentDefects →
      (evaluateMarriage { mc with dispensations := disps, formDispensation := fdisp }).validity = .invalid) ∧
    (ConsentDefect.simulation sim ∈ mc.consentDefects →
      (evaluateMarriage { mc with dispensations := disps, formDispensation := fdisp }).validity = .invalid) := by
  refine ⟨rfl, rfl, rfl, rfl, ?_, ?_⟩
  · intro hf
    exact (consent_defect_invalidates_regardless_of_dispensations mc .fraud hf disps fdisp).1
  · intro hs
    exact (consent_defect_invalidates_regardless_of_dispensations mc (.simulation sim) hs disps fdisp).1

end CanonLaw.Marriage
