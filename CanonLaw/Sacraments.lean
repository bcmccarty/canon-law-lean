import CanonLaw.Basic

/-!
# Book IV, Part I: The Sacraments (`CanonLaw.Sacraments`)

Machine-checked Lean 4 formalization of sacramental validity and liceity under the
1983 Code of Canon Law (*Codex Iuris Canonici*, Book IV, Part I, cc. 840–1054,
together with c. 1055 on sacramental Matrimony, c. 290 on the indelible character
of sacred ordination, and 2021 revised Book VI c. 1335 §2 on suspension of censure
prohibitions in danger of death or upon a faithful's just-cause request for an
undeclared *latae sententiae* censure).

## Key Formalized Norms & Theorems
- **Seven Sacraments & Indelible Character** (cc. 840, 845 §1): `Sacrament`,
  `imprintsCharacter` (Baptism, Confirmation, Holy Orders), non-repeatability
  theorems, and Holy Orders grade-progression asymmetry (higher grade valid;
  same or lower grade invalid).
- **Baptism as Gateway** (cc. 842 §1, 849): For every sacrament other than Baptism,
  valid reception requires the recipient to be baptized.
- **Baptism** (cc. 849–878): True water, Trinitarian formula, right intention,
  unbaptized recipient (c. 864), ordinary vs. extraordinary minister (c. 861 §§1–2),
  and emergency Baptism by any person—even an unbaptized layperson—in necessity or
  danger of death.
- **Confirmation** (cc. 879–896): Baptized non-confirmed recipient (c. 889 §1),
  bishop ordinary minister / presbyter with special grant (c. 882) or *ipso iure*
  faculty under c. 883 nn. 1°–3° (equivalent to diocesan bishop, baptizing a
  non-infant or receiving into full communion by office/mandate, or any presbyter
  in danger of death), consecrated chrism and prescribed formula (c. 880).
- **Most Holy Eucharist** (cc. 897–958): Validly ordained priest or bishop alone
  (c. 900 §1), unspoiled wheat bread and natural grape wine for validity
  (c. 924 §§2–3), unleavened bread and water-mixed wine for Latin-rite liceity
  (cc. 924 §1, 926), valid-yet-illicit celebration by a suspended priest (c. 900 §2),
  and c. 1335 §2 suspension for undeclared *latae sententiae* censures on just request.
- **Penance** (cc. 959–997): Priest minister (c. 965), faculty required for validity
  outside danger of death (c. 966 §1), accomplice absolution invalidity outside
  danger of death and validity in danger of death (c. 977), universal danger-of-death
  absolution validity and liceity by any priest—even lacking faculties, suspended,
  excommunicated, or laicized (c. 976)—and c. 1335 §2 suspension for undeclared
  censures on just request.
- **Anointing of the Sick** (cc. 998–1007): Priest minister (c. 1003 §1), baptized
  recipient having reached the use of reason (excluding infants lacking reason) and
  beginning to be in danger due to sickness or old age (c. 1004 §1), repeatable
  (c. 1004 §2).
- **Holy Orders** (cc. 1008–1054): Three grades (c. 1009 §1), consecrated bishop
  minister (c. 1012), baptized male recipient (c. 1024), higher-grade progression vs.
  non-repeatability of same or lower grades (c. 845 §1), pontifical mandate for
  liceity of episcopal consecration (c. 1013 — without it, valid yet gravely illicit),
  co-consecrators (c. 1014), and dimissorial letters (c. 1015).
- **Matrimony (Sacramental Threshold)** (c. 1055 §§1–2): Valid sacramental Matrimony
  requires both spouses to be baptized.
-/

namespace CanonLaw

/-! ## Shared Sacramental Outcome & Censure Helpers (cc. 1331, 1333, 1335 §2) -/

/-- Constructs an `ActOutcome` from boolean validity and liceity checks: an invalid
sacramental act is always illicit (`invalidIllicit`), whereas a valid act is
`validLicit` if `licit = true` and `validIllicit` otherwise. -/
def sacramentalOutcome (valid licit : Bool) : ActOutcome :=
  if valid then
    if licit then ActOutcome.validLicit else ActOutcome.validIllicit
  else
    ActOutcome.invalidIllicit

@[simp] theorem sacramentalOutcome_false (l : Bool) :
    sacramentalOutcome false l = ActOutcome.invalidIllicit := rfl

@[simp] theorem sacramentalOutcome_true_true :
    sacramentalOutcome true true = ActOutcome.validLicit := rfl

@[simp] theorem sacramentalOutcome_true_false :
    sacramentalOutcome true false = ActOutcome.validIllicit := rfl

@[simp] theorem sacramentalOutcome_validity_eq_valid (v l : Bool) :
    (sacramentalOutcome v l).validity = .valid ↔ v = true := by
  cases v <;> cases l <;> decide

theorem sacramentalOutcome_invalid_implies_illicit (v l : Bool)
    (h : (sacramentalOutcome v l).validity = .invalid) :
    (sacramentalOutcome v l).liceity = .illicit := by
  cases v <;> cases l <;> simp [sacramentalOutcome, ActOutcome.validLicit,
    ActOutcome.validIllicit, ActOutcome.invalidIllicit] at h ⊢

/-- Returns `true` iff a person is currently bound by excommunication or suspension
(cc. 1331, 1333), which ordinarily renders sacramental administration illicit
unless suspended under c. 1335 §2. -/
def Person.isCensured (p : Person) : Bool :=
  p.underExcommunication || p.suspended

theorem Person.isCensured_of_suspended {p : Person} (h : p.suspended = true) :
    p.isCensured = true := by
  simp [Person.isCensured, h]

theorem Person.isCensured_of_excommunicated {p : Person} (h : p.underExcommunication = true) :
    p.isCensured = true := by
  simp [Person.isCensured, h]

/-- Under 2021 revised Book VI c. 1335 §2 (1983 CIC c. 1335), a censure's prohibition
against celebrating/administering sacraments is suspended:
1. whenever necessary to provide for the faithful who are in danger of death;
2. if the censure is an undeclared *latae sententiae* censure, whenever a member of
   the faithful requests a sacrament for any just cause. -/
def censureProhibitionSuspended (inDangerOfDeath : Bool)
    (undeclaredCensureWithJustRequest : Bool) : Bool :=
  inDangerOfDeath || undeclaredCensureWithJustRequest

/-- Returns `true` iff the minister's censure actively prohibits licit sacramental
celebration/administration after accounting for c. 1335 §2 suspension. -/
def ministerProhibitedByCensure (minister : Person)
    (inDangerOfDeath : Bool)
    (undeclaredCensureWithJustRequest : Bool) : Bool :=
  minister.isCensured &&
    !censureProhibitionSuspended inDangerOfDeath undeclaredCensureWithJustRequest

@[simp] theorem ministerProhibitedByCensure_of_danger (m : Person) (u : Bool) :
    ministerProhibitedByCensure m true u = false := by
  simp [ministerProhibitedByCensure, censureProhibitionSuspended]

@[simp] theorem ministerProhibitedByCensure_of_undeclared_request (m : Person) (d : Bool) :
    ministerProhibitedByCensure m d true = false := by
  simp [ministerProhibitedByCensure, censureProhibitionSuspended]

theorem ministerProhibitedByCensure_of_uncensured {m : Person} (h : m.isCensured = false)
    (d u : Bool) :
    ministerProhibitedByCensure m d u = false := by
  simp [ministerProhibitedByCensure, h]

/-! ## The Seven Sacraments (cc. 840–848) -/

/-- The seven sacraments of the New Testament instituted by Christ and entrusted to
the Church (c. 840). -/
inductive Sacrament where
  | baptism
  | confirmation
  | eucharist
  | penance
  | anointingOfTheSick
  | holyOrders
  | matrimony
  deriving DecidableEq, Repr, BEq

namespace Sacrament

/-- Under c. 845 §1, Baptism, Confirmation, and Holy Orders imprint an indelible
spiritual character and therefore cannot be validly repeated. -/
def imprintsCharacter : Sacrament → Bool
  | .baptism => true
  | .confirmation => true
  | .holyOrders => true
  | .eucharist => false
  | .penance => false
  | .anointingOfTheSick => false
  | .matrimony => false

/-- A sacrament is repeatable iff it does not imprint an indelible character
(c. 845 §1; cf. c. 1004 §2 for Anointing of the Sick). -/
def isRepeatable (s : Sacrament) : Bool :=
  !s.imprintsCharacter

/-- Under c. 842 §2, Baptism, Confirmation, and the Most Holy Eucharist are the
three sacraments of Christian initiation. -/
def isInitiationSacrament : Sacrament → Bool
  | .baptism => true
  | .confirmation => true
  | .eucharist => true
  | _ => false

theorem imprintsCharacter_iff (s : Sacrament) :
    s.imprintsCharacter = true ↔ s = .baptism ∨ s = .confirmation ∨ s = .holyOrders := by
  cases s <;> simp [imprintsCharacter]

theorem imprintsCharacter_iff_not_repeatable (s : Sacrament) :
    s.imprintsCharacter = true ↔ s.isRepeatable = false := by
  cases s <;> simp [imprintsCharacter, isRepeatable]

theorem anointing_is_repeatable :
    Sacrament.anointingOfTheSick.isRepeatable = true := rfl

end Sacrament

/-! ## Grades of Holy Orders (c. 1009 §1) -/

/-- The three grades of the Sacrament of Holy Orders (c. 1009 §1). -/
inductive OrderGrade where
  | diaconate
  | presbyterate
  | episcopate
  deriving DecidableEq, Repr, BEq

namespace OrderGrade

/-- Numeric rank corresponding to `ClericalState.rank` (`diaconate = 1`,
`presbyterate = 2`, `episcopate = 3`). -/
def rank : OrderGrade → Nat
  | .diaconate => 1
  | .presbyterate => 2
  | .episcopate => 3

/-- The clerical state attained upon valid reception of `grade`. -/
def resultingState : OrderGrade → ClericalState
  | .diaconate => .deacon
  | .presbyterate => .priest
  | .episcopate => .bishop

/-- Returns `true` iff a recipient in `state` has already received `grade`
(i.e. holds the same or a higher order grade, and hence cannot validly receive
`grade` again under c. 845 §1). -/
def alreadyReceived (grade : OrderGrade) (state : ClericalState) : Bool :=
  decide (grade.rank ≤ state.rank)

theorem alreadyReceived_iff_le_rank (grade : OrderGrade) (state : ClericalState) :
    grade.alreadyReceived state = true ↔ grade.rank ≤ state.rank :=
  decide_eq_true_iff

theorem not_alreadyReceived_of_lt_rank {grade : OrderGrade} {state : ClericalState}
    (h : state.rank < grade.rank) :
    grade.alreadyReceived state = false := by
  simp only [alreadyReceived, decide_eq_false_iff_not]
  omega

theorem alreadyReceived_resultingState (g : OrderGrade) :
    g.alreadyReceived g.resultingState = true := by
  cases g <;> decide

theorem episcopate_alreadyReceived_iff_isBishop (state : ClericalState) :
    OrderGrade.episcopate.alreadyReceived state = state.isBishop := by
  cases state <;> rfl

end OrderGrade

/-! ## Structured Celebration Contexts & Evaluators -/

/-- Celebration context for the Sacrament of Baptism (cc. 849–878). -/
structure BaptismContext where
  minister : Person
  recipient : Person
  /-- Washing of true natural water (c. 849; required for validity). -/
  usesTrueWater : Bool
  /-- Trinitarian baptismal formula (c. 849; required for validity). -/
  usesTrinitarianFormula : Bool
  /-- Minister's intention to do what the Church does (cc. 849, 861 §2; required for validity). -/
  ministerHasRightIntention : Bool
  /-- Case of necessity per c. 861 §2 (danger of death is also checked on `recipient`). -/
  inCaseOfNecessity : Bool := false
  /-- Minister is a catechist or other person designated by the local ordinary when an
  ordinary minister is absent or impeded (c. 861 §2; relevant to liceity outside necessity). -/
  designatedWhenOrdinaryAbsent : Bool := false
  /-- Proper preparation/consent observed outside necessity (cc. 865 §1, 868 §1; liceity). -/
  properPreparationOrConsent : Bool := true
  /-- Minister's censure is an undeclared *latae sententiae* censure and a member of
  the faithful requests the sacrament for a just cause (2021 Book VI c. 1335 §2). -/
  undeclaredCensureWithJustRequest : Bool := false
  deriving DecidableEq, Repr, BEq

/-- Evaluates validity and liceity of a Baptism celebration
(cc. 845 §1, 849, 861 §§1–2, 864, 1335 §2).
- **Validity**: Unbaptized recipient (cc. 845 §1, 864), true water, Trinitarian formula,
  and minister's right intention (c. 849). Any person whatsoever—even an unbaptized
  layperson—baptizes validly when these hold.
- **Liceity**: In necessity or danger of death, any person with right intention baptizes
  licitly (c. 861 §2; c. 1335 §2). Outside necessity, liceity requires an ordinary
  minister (bishop, priest, or deacon; c. 861 §1) or a person designated by the local
  ordinary when an ordinary minister is absent or impeded (c. 861 §2), not actively
  prohibited by censure (cc. 1331, 1333, 1335 §2), with proper preparation/consent. -/
def evaluateBaptism (ctx : BaptismContext) : ActOutcome :=
  let valid :=
    !ctx.recipient.isBaptized &&
    ctx.usesTrueWater &&
    ctx.usesTrinitarianFormula &&
    ctx.ministerHasRightIntention
  let emergency := ctx.inCaseOfNecessity || ctx.recipient.inDangerOfDeath
  let licit :=
    emergency ||
    (ctx.properPreparationOrConsent &&
     !ministerProhibitedByCensure ctx.minister emergency ctx.undeclaredCensureWithJustRequest &&
     (ctx.minister.isCleric || ctx.designatedWhenOrdinaryAbsent))
  sacramentalOutcome valid licit

/-- Celebration context for the Sacrament of Confirmation (cc. 879–896). -/
structure ConfirmationContext where
  minister : Person
  recipient : Person
  /-- Whether the recipient has already received valid Confirmation (cc. 845 §1, 889 §1). -/
  recipientAlreadyConfirmed : Bool
  /-- Special grant of faculty to confirm from competent authority (c. 882). Not needed
  by a bishop (ordinary minister) or when a presbyter holds *ipso iure* faculty (c. 883). -/
  ministerHasSpecialFaculty : Bool
  /-- Chrism consecrated by a bishop (c. 880 §§1–2; required for validity). -/
  usesConsecratedChrism : Bool
  /-- Anointing with imposition of the hand and prescribed formula (c. 880 §1; validity). -/
  usesPrescribedFormula : Bool
  /-- Minister's intention to do what the Church does (required for validity). -/
  ministerHasRightIntention : Bool
  /-- Suitable instruction, disposition, and ability to renew baptismal promises outside
  danger of death (c. 889 §2; liceity). -/
  recipientSuitablyDisposed : Bool := true
  /-- Minister is equivalent in law to a diocesan bishop acting within territorial
  jurisdiction (c. 883 n. 1°; *ipso iure* faculty). -/
  equivalentToDiocesanBishop : Bool := false
  /-- Presbyter baptizes the recipient by virtue of office or mandate of the diocesan
  bishop (c. 883 n. 2°; grants *ipso iure* faculty ONLY when the recipient is no longer
  an infant, i.e. `!recipient.isInfant`, age ≥ 7 per c. 97 §2). -/
  baptizesNonInfantByOfficeOrMandate : Bool := false
  /-- Presbyter admits an already-baptized person into the full communion of the Catholic
  Church by virtue of office or mandate of the diocesan bishop (c. 883 n. 2°; applies
  when `recipient.baptism = .receivedIntoCatholicChurch`). -/
  receivesIntoFullCommunionByOfficeOrMandate : Bool := false
  /-- Minister's censure is an undeclared *latae sententiae* censure and a member of
  the faithful requests the sacrament for a just cause (2021 Book VI c. 1335 §2). -/
  undeclaredCensureWithJustRequest : Bool := false
  deriving DecidableEq, Repr, BEq

/-- Evaluates whether a presbyter possesses the *ipso iure* faculty of Confirmation
under **c. 883 nn. 1°–3°**:
1. Equivalent in law to a diocesan bishop within jurisdiction (c. 883 n. 1°);
2. Baptizing a person who is no longer an infant (`!recipient.isInfant`) or admitting
   an already-baptized person into full Catholic communion (`receivedIntoCatholicChurch`)
   by virtue of office or mandate of the diocesan bishop (c. 883 n. 2°);
3. For those in danger of death, any presbyter (c. 883 n. 3°). -/
def ConfirmationContext.hasIpsoIureFaculty (ctx : ConfirmationContext) : Bool :=
  ctx.equivalentToDiocesanBishop ||
  (ctx.baptizesNonInfantByOfficeOrMandate && !ctx.recipient.isInfant) ||
  (ctx.receivesIntoFullCommunionByOfficeOrMandate &&
    decide (ctx.recipient.baptism = .receivedIntoCatholicChurch)) ||
  ctx.recipient.inDangerOfDeath

/-- Evaluates validity and liceity of a Confirmation celebration
(cc. 842 §1, 845 §1, 880, 882–883, 889, 1335 §2).
- **Validity**: Baptized and not yet confirmed recipient (cc. 842 §1, 845 §1, 889 §1),
  competent minister (bishop as ordinary minister, or presbyter with special faculty
  under c. 882 or *ipso iure* faculty under c. 883 nn. 1°–3°), consecrated chrism,
  prescribed formula, and right intention (c. 880).
- **Liceity**: In danger of death, licit (cc. 883 n. 3°, 889 §2, 1335 §2). Outside danger
  of death, requires minister not actively prohibited by censure (c. 1335 §2) and
  suitably disposed recipient (c. 889 §2). -/
def evaluateConfirmation (ctx : ConfirmationContext) : ActOutcome :=
  let competentMinister :=
    ctx.minister.isBishop ||
    (ctx.minister.isPriestOrBishop &&
      (ctx.ministerHasSpecialFaculty || ctx.hasIpsoIureFaculty))
  let valid :=
    ctx.recipient.isBaptized &&
    !ctx.recipientAlreadyConfirmed &&
    competentMinister &&
    ctx.usesConsecratedChrism &&
    ctx.usesPrescribedFormula &&
    ctx.ministerHasRightIntention
  let licit :=
    ctx.recipient.inDangerOfDeath ||
    (!ministerProhibitedByCensure ctx.minister ctx.recipient.inDangerOfDeath
       ctx.undeclaredCensureWithJustRequest &&
     ctx.recipientSuitablyDisposed)
  sacramentalOutcome valid licit

/-- Celebration context for the Most Holy Eucharist (cc. 897–958). -/
structure EucharistContext where
  minister : Person
  recipient : Person
  /-- Pure, unspoiled wheat bread (c. 924 §2; required for validity). -/
  usesWheatBread : Bool
  /-- Natural, unspoiled grape wine (c. 924 §3; required for validity). -/
  usesNaturalGrapeWine : Bool
  /-- Unleavened wheat bread in the Latin Church (c. 926; required for liceity, not validity). -/
  usesUnleavenedBread : Bool := true
  /-- A little water mixed with the wine (c. 924 §1; required for liceity, not validity). -/
  mixesWaterWithWine : Bool := true
  /-- Proper consecratory words of institution (required for validity). -/
  usesConsecratoryForm : Bool
  /-- Minister's intention to do what the Church does (required for validity). -/
  ministerHasRightIntention : Bool
  /-- Recipient free from grave sin and canonical prohibition (cc. 912, 915–916; liceity). -/
  recipientProperlyDisposed : Bool := true
  /-- Celebration is strictly necessary to provide Viaticum for the faithful in danger of
  death (2021 Book VI c. 1335 §2; suspends censure prohibition). -/
  necessaryForDyingViaticum : Bool := false
  /-- Minister's censure is an undeclared *latae sententiae* censure and a member of
  the faithful requests Mass/Communion for a just cause (2021 Book VI c. 1335 §2). -/
  undeclaredCensureWithJustRequest : Bool := false
  deriving DecidableEq, Repr, BEq

/-- Evaluates validity and liceity of confecting the Eucharistic sacrifice (Mass)
by the celebrant (cc. 900 §§1–2, 924 §§1–3, 926, 1335 §2).
- **Validity**: Validly ordained priest or bishop alone (c. 900 §1), wheat bread
  (c. 924 §2), natural grape wine (c. 924 §3), consecratory form, and right intention.
- **Liceity**: Minister not actively prohibited by censure (cc. 900 §2, 1335 §2),
  unleavened bread in the Latin Church (c. 926), and a little water mixed with the
  wine (c. 924 §1). -/
def evaluateMassConfecting (ctx : EucharistContext) : ActOutcome :=
  let valid :=
    ctx.minister.isPriestOrBishop &&
    ctx.usesWheatBread &&
    ctx.usesNaturalGrapeWine &&
    ctx.usesConsecratoryForm &&
    ctx.ministerHasRightIntention
  let licit :=
    !ministerProhibitedByCensure ctx.minister ctx.necessaryForDyingViaticum
      ctx.undeclaredCensureWithJustRequest &&
    ctx.usesUnleavenedBread &&
    ctx.mixesWaterWithWine
  sacramentalOutcome valid licit

/-- Evaluates validity and liceity of celebrating and receiving the Eucharist
(cc. 842 §1, 849, 900, 912, 916, 924, 926, 1335 §2). Requires both valid confecting
of the Eucharist and a baptized recipient. -/
def evaluateEucharist (ctx : EucharistContext) : ActOutcome :=
  let mass := evaluateMassConfecting ctx
  let valid := decide (mass.validity = .valid) && ctx.recipient.isBaptized
  let licit :=
    decide (mass.liceity = .licit) &&
    (ctx.recipient.inDangerOfDeath ||
      (ctx.recipientProperlyDisposed && !ctx.recipient.underExcommunication))
  sacramentalOutcome valid licit

/-- Celebration context for the Sacrament of Penance / Reconciliation (cc. 959–997). -/
structure PenanceContext where
  minister : Person
  recipient : Person
  /-- Minister possesses the faculty to hear confessions by law or grant (c. 966 §§1–2). -/
  ministerHasFaculty : Bool
  /-- Minister has lost the clerical state / been laicized, while retaining the indelible
  character of priestly ordination (c. 290; still absolves validly and licitly in danger
  of death under c. 976). -/
  ministerLaicized : Bool := false
  /-- Penitent is an accomplice in a sin against the sixth commandment (c. 977: absolution
  is invalid except in danger of death). -/
  isAccompliceInSixthCommandment : Bool := false
  /-- Sacramental formula of absolution pronounced (required for validity). -/
  usesAbsolutionForm : Bool
  /-- Minister's intention to do what the Church does (required for validity). -/
  ministerHasRightIntention : Bool
  /-- Penitent is contrite and resolved to amend (c. 987; required for valid reception). -/
  penitentContriteAndDisposed : Bool
  /-- Minister's censure is an undeclared *latae sententiae* censure and the penitent
  requests confession for a just cause (2021 Book VI c. 1335 §2). -/
  undeclaredCensureWithJustRequest : Bool := false
  deriving DecidableEq, Repr, BEq

/-- Evaluates validity and liceity of sacramental absolution in Penance
(cc. 842 §1, 965, 966 §1, 976, 977, 987, 1335 §2).
- **Validity**: Baptized penitent (cc. 842 §1, 849), validly ordained priest or bishop
  (c. 965), proper form, right intention, contrite penitent (c. 987), AND either the
  penitent is in danger of death (cc. 976–977) or the priest possesses active faculties,
  is not laicized, and is not absolving a sixth-commandment accomplice (cc. 966 §1, 977).
- **Liceity**: In danger of death, any priest absolves validly AND licitly, even if
  lacking faculties, suspended, excommunicated, or laicized (c. 976). Outside danger of
  death, minister must not be actively prohibited by censure (cc. 1331, 1333, 1335 §2). -/
def evaluatePenance (ctx : PenanceContext) : ActOutcome :=
  let hasRequiredFaculty :=
    ctx.recipient.inDangerOfDeath ||
    (ctx.ministerHasFaculty && !ctx.ministerLaicized && !ctx.isAccompliceInSixthCommandment)
  let valid :=
    ctx.recipient.isBaptized &&
    ctx.minister.isPriestOrBishop &&
    hasRequiredFaculty &&
    ctx.usesAbsolutionForm &&
    ctx.ministerHasRightIntention &&
    ctx.penitentContriteAndDisposed
  let licit :=
    ctx.recipient.inDangerOfDeath ||
    !ministerProhibitedByCensure ctx.minister ctx.recipient.inDangerOfDeath
      ctx.undeclaredCensureWithJustRequest
  sacramentalOutcome valid licit

/-- Celebration context for the Sacrament of Anointing of the Sick (cc. 998–1007). -/
structure AnointingContext where
  minister : Person
  recipient : Person
  /-- Recipient begins to be in danger due to sickness or old age (c. 1004 §1; validity). -/
  inDangerFromSicknessOrOldAge : Bool
  /-- Oil of the sick blessed by a bishop or by a priest in necessity (cc. 998–999; validity). -/
  usesBlessedOil : Bool
  /-- Prescribed liturgical words pronounced with anointing (cc. 998, 1000 §1; validity). -/
  usesPrescribedFormula : Bool
  /-- Minister's intention to do what the Church does (required for validity). -/
  ministerHasRightIntention : Bool
  /-- Minister has pastoral care or at least presumed consent of proper pastor (c. 1003 §2; liceity). -/
  hasPastoralRightOrConsent : Bool := true
  /-- Minister's censure is an undeclared *latae sententiae* censure and a member of
  the faithful requests the sacrament for a just cause (2021 Book VI c. 1335 §2). -/
  undeclaredCensureWithJustRequest : Bool := false
  deriving DecidableEq, Repr, BEq

/-- Evaluates validity and liceity of Anointing of the Sick
(cc. 842 §1, 998–1000, 1003 §§1–2, 1004 §1, 1335 §2).
- **Validity**: Baptized faithful who has reached the use of reason (excluding infants
  lacking reason) and begins to be in danger from sickness or old age (cc. 842 §1, 1004 §1),
  priest or bishop minister (c. 1003 §1), blessed oil, prescribed formula, and right
  intention (cc. 998–999).
- **Liceity**: In danger of death, licit (c. 1335 §2). Otherwise, minister not actively
  prohibited by censure (c. 1335 §2) with pastoral right or presumed consent (c. 1003 §2). -/
def evaluateAnointing (ctx : AnointingContext) : ActOutcome :=
  let valid :=
    ctx.recipient.isBaptized &&
    ctx.recipient.hasUseOfReason &&
    ctx.inDangerFromSicknessOrOldAge &&
    ctx.minister.isPriestOrBishop &&
    ctx.usesBlessedOil &&
    ctx.usesPrescribedFormula &&
    ctx.ministerHasRightIntention
  let licit :=
    ctx.recipient.inDangerOfDeath ||
    (!ministerProhibitedByCensure ctx.minister ctx.recipient.inDangerOfDeath
       ctx.undeclaredCensureWithJustRequest &&
     ctx.hasPastoralRightOrConsent)
  sacramentalOutcome valid licit

/-- Celebration context for the Sacrament of Holy Orders (cc. 1008–1054). -/
structure HolyOrdersContext where
  minister : Person
  recipient : Person
  /-- Grade of Holy Orders being conferred (c. 1009 §1). -/
  targetGrade : OrderGrade
  /-- Imposition of hands by the consecrating bishop (c. 1009 §2; required for validity). -/
  impositionOfHands : Bool
  /-- Essential consecratory prayer prescribed for the grade (c. 1009 §2; required for validity). -/
  consecratoryPrayer : Bool
  /-- Minister's intention to do what the Church does (required for validity). -/
  ministerHasRightIntention : Bool
  /-- Pontifical mandate for episcopal consecration (c. 1013; required for LICEITY, not validity). -/
  hasPontificalMandate : Bool := false
  /-- Presence of at least two co-consecrating bishops or Apostolic See dispensation (c. 1014; liceity). -/
  hasCoConsecratorsOrDispensation : Bool := true
  /-- Proper bishop or legitimate dimissorial letters for diaconate/presbyterate (c. 1015; liceity). -/
  hasDimissorialOrProperBishop : Bool := true
  /-- Canonical age, intervals, formation, and absence of irregularities/impediments (cc. 1025–1052; liceity). -/
  meetsAgeAndCanonicalRequirements : Bool := true
  /-- Minister's censure is an undeclared *latae sententiae* censure and a member of
  the faithful requests the sacrament for a just cause (2021 Book VI c. 1335 §2). -/
  undeclaredCensureWithJustRequest : Bool := false
  deriving DecidableEq, Repr, BEq

/-- Evaluates validity and liceity of sacred ordination in Holy Orders
(cc. 842 §1, 845 §1, 1009, 1012–1015, 1024, 1335 §2).
- **Validity**: Consecrated bishop minister (c. 1012), baptized male recipient (c. 1024),
  target order grade strictly higher than recipient's current grade (c. 845 §1: same or
  lower grade cannot be repeated), imposition of hands, consecratory prayer, and right
  intention (c. 1009 §2).
- **Liceity**: Minister not actively prohibited by censure (cc. 1331, 1333, 1335 §2),
  canonical qualifications observed, plus:
  * Diaconate: proper bishop or dimissorial letters (c. 1015).
  * Presbyterate: proper bishop/dimissorial letters and recipient is a deacon (cc. 1015, 1031).
  * Episcopate: **pontifical mandate** (c. 1013), co-consecrators/dispensation (c. 1014),
    and recipient is a presbyter (c. 378 §1 n. 4). -/
def evaluateHolyOrders (ctx : HolyOrdersContext) : ActOutcome :=
  let valid :=
    ctx.minister.isBishop &&
    ctx.recipient.isBaptized &&
    decide (ctx.recipient.sex = .male) &&
    !ctx.targetGrade.alreadyReceived ctx.recipient.clericalState &&
    ctx.impositionOfHands &&
    ctx.consecratoryPrayer &&
    ctx.ministerHasRightIntention
  let gradeLiceity :=
    match ctx.targetGrade with
    | .diaconate =>
      ctx.hasDimissorialOrProperBishop
    | .presbyterate =>
      ctx.hasDimissorialOrProperBishop && decide (ctx.recipient.clericalState = .deacon)
    | .episcopate =>
      ctx.hasPontificalMandate && ctx.hasCoConsecratorsOrDispensation &&
      decide (ctx.recipient.clericalState = .priest)
  let licit :=
    !ministerProhibitedByCensure ctx.minister false ctx.undeclaredCensureWithJustRequest &&
    ctx.meetsAgeAndCanonicalRequirements &&
    gradeLiceity
  sacramentalOutcome valid licit

/-- Sacramental threshold context for Matrimony (cc. 842 §1, 1055 §§1–2).
Detailed evaluation of diriment impediments, consent defects, and canonical form
lives in `CanonLaw.Marriage`. -/
structure MatrimonySacramentContext where
  recipient : Person
  spouse : Person
  /-- Whether the underlying matrimonial contract is canonically valid (valid consent,
  no undispensed diriment impediments, canonical form satisfied where binding). -/
  validNaturalContract : Bool
  /-- Whether canonical liceity norms (e.g., permissions/prohibiting norms) are observed. -/
  canonicalLiceityObserved : Bool := true
  deriving DecidableEq, Repr, BEq

/-- Evaluates whether a marriage constitutes a valid and licit *sacrament* of Matrimony
(cc. 842 §1, 849, 1055 §§1–2). Under c. 1055 §2, a valid matrimonial contract is a
sacrament between the baptized; if either party is unbaptized, there is no sacramental
Matrimony (even if a natural bond exists). -/
def evaluateMatrimonySacrament (ctx : MatrimonySacramentContext) : ActOutcome :=
  let valid :=
    ctx.recipient.isBaptized &&
    ctx.spouse.isBaptized &&
    ctx.validNaturalContract
  sacramentalOutcome valid ctx.canonicalLiceityObserved

/-! ## Unified Sacramental Celebration & Evaluation -/

/-- Unified representation of any celebration of the seven sacraments (c. 840). -/
inductive SacramentCelebration where
  | baptism (ctx : BaptismContext)
  | confirmation (ctx : ConfirmationContext)
  | eucharist (ctx : EucharistContext)
  | penance (ctx : PenanceContext)
  | anointingOfTheSick (ctx : AnointingContext)
  | holyOrders (ctx : HolyOrdersContext)
  | matrimony (ctx : MatrimonySacramentContext)
  deriving DecidableEq, Repr, BEq

namespace SacramentCelebration

/-- Projects the sacrament being celebrated. -/
def sacrament : SacramentCelebration → Sacrament
  | .baptism _ => .baptism
  | .confirmation _ => .confirmation
  | .eucharist _ => .eucharist
  | .penance _ => .penance
  | .anointingOfTheSick _ => .anointingOfTheSick
  | .holyOrders _ => .holyOrders
  | .matrimony _ => .matrimony

/-- Projects the primary recipient of the sacrament. -/
def recipient : SacramentCelebration → Person
  | .baptism ctx => ctx.recipient
  | .confirmation ctx => ctx.recipient
  | .eucharist ctx => ctx.recipient
  | .penance ctx => ctx.recipient
  | .anointingOfTheSick ctx => ctx.recipient
  | .holyOrders ctx => ctx.recipient
  | .matrimony ctx => ctx.recipient

/-- Returns `true` iff the recipient has already received the indelible character
corresponding to this celebration (c. 845 §1). Always `false` for non-character sacraments. -/
def alreadyReceivedCharacter : SacramentCelebration → Bool
  | .baptism ctx => ctx.recipient.isBaptized
  | .confirmation ctx => ctx.recipientAlreadyConfirmed
  | .holyOrders ctx => ctx.targetGrade.alreadyReceived ctx.recipient.clericalState
  | .eucharist _ => false
  | .penance _ => false
  | .anointingOfTheSick _ => false
  | .matrimony _ => false

end SacramentCelebration

/-- Unified decidable evaluator of validity and liceity across all seven sacraments. -/
def evaluateSacrament : SacramentCelebration → ActOutcome
  | .baptism ctx => evaluateBaptism ctx
  | .confirmation ctx => evaluateConfirmation ctx
  | .eucharist ctx => evaluateEucharist ctx
  | .penance ctx => evaluatePenance ctx
  | .anointingOfTheSick ctx => evaluateAnointing ctx
  | .holyOrders ctx => evaluateHolyOrders ctx
  | .matrimony ctx => evaluateMatrimonySacrament ctx

/-! ## General Sacramental Theorems (cc. 842 §1, 845 §1, 849) -/

/-- No invalid sacramental celebration can ever be licit. -/
theorem evaluateSacrament_invalid_implies_illicit (c : SacramentCelebration)
    (hInvalid : (evaluateSacrament c).validity = .invalid) :
    (evaluateSacrament c).liceity = .illicit := by
  cases c with
  | baptism ctx => exact sacramentalOutcome_invalid_implies_illicit _ _ hInvalid
  | confirmation ctx => exact sacramentalOutcome_invalid_implies_illicit _ _ hInvalid
  | eucharist ctx => exact sacramentalOutcome_invalid_implies_illicit _ _ hInvalid
  | penance ctx => exact sacramentalOutcome_invalid_implies_illicit _ _ hInvalid
  | anointingOfTheSick ctx => exact sacramentalOutcome_invalid_implies_illicit _ _ hInvalid
  | holyOrders ctx => exact sacramentalOutcome_invalid_implies_illicit _ _ hInvalid
  | matrimony ctx => exact sacramentalOutcome_invalid_implies_illicit _ _ hInvalid

/-- Contrapositive: every licit sacramental celebration is necessarily valid. -/
theorem evaluateSacrament_licit_implies_valid (c : SacramentCelebration)
    (hLicit : (evaluateSacrament c).liceity = .licit) :
    (evaluateSacrament c).validity = .valid := by
  cases h : (evaluateSacrament c).validity with
  | valid => rfl
  | invalid =>
    have hIll := evaluateSacrament_invalid_implies_illicit c h
    rw [hLicit] at hIll
    cases hIll

/-- An invalid-yet-licit outcome is canonically impossible for any sacrament. -/
theorem evaluateSacrament_never_invalid_licit (c : SacramentCelebration) :
    evaluateSacrament c ≠ ⟨.invalid, .licit⟩ := by
  intro h
  have hInv : (evaluateSacrament c).validity = .invalid := by rw [h]
  have hIll := evaluateSacrament_invalid_implies_illicit c hInv
  rw [h] at hIll
  cases hIll

/-- **Gateway Theorem (cc. 842 §1, 849)**: For any sacrament other than Baptism,
an unbaptized recipient cannot validly receive it (the act is invalid and illicit). -/
theorem unbaptized_cannot_validly_receive_other_sacraments (c : SacramentCelebration)
    (hNotBaptism : c.sacrament ≠ .baptism)
    (hUnbap : c.recipient.isBaptized = false) :
    evaluateSacrament c = ActOutcome.invalidIllicit := by
  cases c with
  | baptism ctx =>
    exact absurd rfl hNotBaptism
  | confirmation ctx =>
    simp [evaluateSacrament, evaluateConfirmation, SacramentCelebration.recipient] at hUnbap ⊢
    simp [hUnbap]
  | eucharist ctx =>
    simp [evaluateSacrament, evaluateEucharist, SacramentCelebration.recipient] at hUnbap ⊢
    simp [hUnbap]
  | penance ctx =>
    simp [evaluateSacrament, evaluatePenance, SacramentCelebration.recipient] at hUnbap ⊢
    simp [hUnbap]
  | anointingOfTheSick ctx =>
    simp [evaluateSacrament, evaluateAnointing, SacramentCelebration.recipient] at hUnbap ⊢
    simp [hUnbap]
  | holyOrders ctx =>
    simp [evaluateSacrament, evaluateHolyOrders, SacramentCelebration.recipient] at hUnbap ⊢
    simp [hUnbap]
  | matrimony ctx =>
    simp [evaluateSacrament, evaluateMatrimonySacrament, SacramentCelebration.recipient] at hUnbap ⊢
    simp [hUnbap]

/-- **Gateway Theorem (cc. 842 §1, 849)**: For any sacrament other than Baptism,
valid reception requires the recipient to be baptized. -/
theorem baptism_gateway_for_other_sacraments (c : SacramentCelebration)
    (hNotBaptism : c.sacrament ≠ .baptism)
    (hValid : (evaluateSacrament c).validity = .valid) :
    c.recipient.isBaptized = true := by
  cases hBap : c.recipient.isBaptized with
  | true => rfl
  | false =>
    have hInv := unbaptized_cannot_validly_receive_other_sacraments c hNotBaptism hBap
    rw [hInv] at hValid
    cases hValid

/-- **Indelible Character Theorem (c. 845 §1)**: Baptism, Confirmation, and Holy Orders
imprint an indelible character and cannot be validly repeated once received. -/
theorem indelible_character_cannot_be_repeated (c : SacramentCelebration)
    (hChar : c.sacrament.imprintsCharacter = true)
    (hAlready : c.alreadyReceivedCharacter = true) :
    evaluateSacrament c = ActOutcome.invalidIllicit := by
  cases c with
  | baptism ctx =>
    simp [SacramentCelebration.alreadyReceivedCharacter] at hAlready
    simp [evaluateSacrament, evaluateBaptism, hAlready]
  | confirmation ctx =>
    simp [SacramentCelebration.alreadyReceivedCharacter] at hAlready
    simp [evaluateSacrament, evaluateConfirmation, hAlready]
  | holyOrders ctx =>
    simp [SacramentCelebration.alreadyReceivedCharacter] at hAlready
    simp [evaluateSacrament, evaluateHolyOrders, hAlready]
  | eucharist _ => simp [SacramentCelebration.sacrament, Sacrament.imprintsCharacter] at hChar
  | penance _ => simp [SacramentCelebration.sacrament, Sacrament.imprintsCharacter] at hChar
  | anointingOfTheSick _ => simp [SacramentCelebration.sacrament, Sacrament.imprintsCharacter] at hChar
  | matrimony _ => simp [SacramentCelebration.sacrament, Sacrament.imprintsCharacter] at hChar

/-! ## Baptism Theorems (cc. 849, 861, 864) -/

/-- **Non-repeatability of Baptism (cc. 845 §1, 864)**: An already baptized person
cannot validly receive Baptism again. -/
theorem baptism_cannot_be_repeated (ctx : BaptismContext)
    (hBap : ctx.recipient.isBaptized = true) :
    evaluateBaptism ctx = ActOutcome.invalidIllicit := by
  simp [evaluateBaptism, hBap]

/-- **Matter and Form of Baptism (c. 849)**: Valid Baptism requires an unbaptized
recipient, true water, Trinitarian formula, and right intention. -/
theorem baptism_valid_requires_essentials (ctx : BaptismContext)
    (hValid : (evaluateBaptism ctx).validity = .valid) :
    ctx.recipient.isBaptized = false ∧
    ctx.usesTrueWater = true ∧
    ctx.usesTrinitarianFormula = true ∧
    ctx.ministerHasRightIntention = true := by
  simp only [evaluateBaptism, sacramentalOutcome_validity_eq_valid, Bool.and_eq_true,
    Bool.not_eq_true'] at hValid
  exact ⟨hValid.1.1.1, hValid.1.1.2, hValid.1.2, hValid.2⟩

/-- **Universal Ministerial Validity of Baptism (c. 849)**: Any minister whatsoever—
regardless of baptismal status, clerical state, or censures—confers valid Baptism
given an unbaptized recipient, true water, Trinitarian formula, and right intention. -/
theorem baptism_valid_by_any_minister (ctx : BaptismContext)
    (hUnbap : ctx.recipient.isBaptized = false)
    (hWater : ctx.usesTrueWater = true)
    (hForm : ctx.usesTrinitarianFormula = true)
    (hInt : ctx.ministerHasRightIntention = true) :
    (evaluateBaptism ctx).validity = .valid := by
  simp [evaluateBaptism, hUnbap, hWater, hForm, hInt]

/-- **Emergency Baptism Theorem — General Form (c. 861 §2)**: In a case of necessity
or danger of death, ANY person whatsoever with right intention, true water, and the
Trinitarian formula confers Baptism on an unbaptized recipient validly AND licitly. -/
theorem emergency_baptism_by_any_person_valid_and_licit (ctx : BaptismContext)
    (hRecUnbap : ctx.recipient.isBaptized = false)
    (hWater : ctx.usesTrueWater = true)
    (hForm : ctx.usesTrinitarianFormula = true)
    (hInt : ctx.ministerHasRightIntention = true)
    (hEmergency : ctx.inCaseOfNecessity = true ∨ ctx.recipient.inDangerOfDeath = true) :
    evaluateBaptism ctx = ActOutcome.validLicit := by
  rcases hEmergency with hNec | hDanger
  · simp [evaluateBaptism, hRecUnbap, hWater, hForm, hInt, hNec]
  · simp [evaluateBaptism, hRecUnbap, hWater, hForm, hInt, hDanger]

/-- **Emergency Baptism Theorem — Unbaptized Layperson Corollary (c. 861 §2)**:
Specialization of `emergency_baptism_by_any_person_valid_and_licit`: even an unbaptized
layperson with true water, Trinitarian formula, and right intention confers Baptism
validly AND licitly in necessity or danger of death. -/
theorem emergency_baptism_by_unbaptized_layperson_valid_and_licit (ctx : BaptismContext)
    (_hMinUnbap : ctx.minister.baptism = .unbaptized)
    (_hMinLay : ctx.minister.clericalState = .lay)
    (hRecUnbap : ctx.recipient.isBaptized = false)
    (hWater : ctx.usesTrueWater = true)
    (hForm : ctx.usesTrinitarianFormula = true)
    (hInt : ctx.ministerHasRightIntention = true)
    (hEmergency : ctx.inCaseOfNecessity = true ∨ ctx.recipient.inDangerOfDeath = true) :
    evaluateBaptism ctx = ActOutcome.validLicit :=
  emergency_baptism_by_any_person_valid_and_licit ctx hRecUnbap hWater hForm hInt hEmergency

/-- **Invalid Baptism Without True Water (c. 849)**: Absent true natural water,
Baptism is invalid regardless of minister or necessity. -/
theorem baptism_without_water_invalid (ctx : BaptismContext)
    (hNoWater : ctx.usesTrueWater = false) :
    evaluateBaptism ctx = ActOutcome.invalidIllicit := by
  simp [evaluateBaptism, hNoWater]

/-- **Invalid Baptism Without Trinitarian Formula (c. 849)**: Absent the proper
Trinitarian formula, Baptism is invalid regardless of minister or necessity. -/
theorem baptism_without_trinitarian_form_invalid (ctx : BaptismContext)
    (hNoForm : ctx.usesTrinitarianFormula = false) :
    evaluateBaptism ctx = ActOutcome.invalidIllicit := by
  simp [evaluateBaptism, hNoForm]

/-- **Lay Baptism Outside Necessity (cc. 849, 861 §§1–2)**: Outside necessity and without
ordinary-absent designation, a layperson with proper matter, form, and intention
baptizes validly yet illicitly. -/
theorem lay_baptism_outside_necessity_valid_yet_illicit (ctx : BaptismContext)
    (hMinLay : ctx.minister.clericalState = .lay)
    (hRecUnbap : ctx.recipient.isBaptized = false)
    (hWater : ctx.usesTrueWater = true)
    (hForm : ctx.usesTrinitarianFormula = true)
    (hInt : ctx.ministerHasRightIntention = true)
    (hNoNec : ctx.inCaseOfNecessity = false)
    (hNoDanger : ctx.recipient.inDangerOfDeath = false)
    (hNotDesig : ctx.designatedWhenOrdinaryAbsent = false) :
    evaluateBaptism ctx = ActOutcome.validIllicit := by
  simp [evaluateBaptism, Person.isCleric, ClericalState.isCleric, hMinLay, hRecUnbap,
    hWater, hForm, hInt, hNoNec, hNoDanger, hNotDesig]

/-! ## Confirmation Theorems (cc. 880, 882–883, 889, 1335 §2) -/

/-- **Non-repeatability of Confirmation (cc. 845 §1, 889 §1)**: A person already
confirmed cannot validly receive Confirmation again. -/
theorem confirmation_cannot_be_repeated (ctx : ConfirmationContext)
    (hAlready : ctx.recipientAlreadyConfirmed = true) :
    evaluateConfirmation ctx = ActOutcome.invalidIllicit := by
  simp [evaluateConfirmation, hAlready]

/-- **Presbyteral Faculty Required for Confirmation (cc. 882–883)**: A presbyter lacking
both special faculty (c. 882) and *ipso iure* faculty (c. 883 nn. 1°–3°, including
danger of death) confers Confirmation invalidly. -/
theorem confirmation_priest_without_faculty_outside_danger_invalid (ctx : ConfirmationContext)
    (hPriest : ctx.minister.clericalState = .priest)
    (hNoFac : ctx.ministerHasSpecialFaculty = false)
    (hNoIpsoIure : ctx.hasIpsoIureFaculty = false) :
    evaluateConfirmation ctx = ActOutcome.invalidIllicit := by
  simp [evaluateConfirmation, Person.isBishop, ClericalState.isBishop, hPriest, hNoFac, hNoIpsoIure]

/-- **Confirmation by Presbyter Equivalent to Diocesan Bishop (c. 883 n. 1°)**:
A presbyter equivalent in law to a diocesan bishop within jurisdiction possesses
*ipso iure* faculty to confirm validly and licitly without a special grant. -/
theorem confirmation_equivalent_to_diocesan_bishop_valid_and_licit (ctx : ConfirmationContext)
    (hPriest : ctx.minister.isPriestOrBishop = true)
    (hUncensured : ctx.minister.isCensured = false)
    (hEq : ctx.equivalentToDiocesanBishop = true)
    (hBap : ctx.recipient.isBaptized = true)
    (hNotConf : ctx.recipientAlreadyConfirmed = false)
    (hChrism : ctx.usesConsecratedChrism = true)
    (hForm : ctx.usesPrescribedFormula = true)
    (hInt : ctx.ministerHasRightIntention = true)
    (hDisp : ctx.recipientSuitablyDisposed = true) :
    evaluateConfirmation ctx = ActOutcome.validLicit := by
  simp [evaluateConfirmation, ConfirmationContext.hasIpsoIureFaculty,
    ministerProhibitedByCensure_of_uncensured hUncensured,
    hPriest, hEq, hBap, hNotConf, hChrism, hForm, hInt, hDisp]

/-- **Adult / Non-Infant Baptism Confirmation Faculty (c. 883 n. 2°)**: A presbyter who
by office or diocesan bishop's mandate baptizes a person who is no longer an infant
(`!recipient.isInfant`, age ≥ 7) confirms that person validly and licitly *ipso iure*
without a special grant. -/
theorem confirmation_presbyter_baptizing_non_infant_valid_and_licit (ctx : ConfirmationContext)
    (hPriest : ctx.minister.isPriestOrBishop = true)
    (hUncensured : ctx.minister.isCensured = false)
    (hBapNonInfant : ctx.baptizesNonInfantByOfficeOrMandate = true)
    (hNotInfant : ctx.recipient.isInfant = false)
    (hBap : ctx.recipient.isBaptized = true)
    (hNotConf : ctx.recipientAlreadyConfirmed = false)
    (hChrism : ctx.usesConsecratedChrism = true)
    (hForm : ctx.usesPrescribedFormula = true)
    (hInt : ctx.ministerHasRightIntention = true)
    (hDisp : ctx.recipientSuitablyDisposed = true) :
    evaluateConfirmation ctx = ActOutcome.validLicit := by
  simp [evaluateConfirmation, ConfirmationContext.hasIpsoIureFaculty,
    ministerProhibitedByCensure_of_uncensured hUncensured,
    hPriest, hBapNonInfant, hNotInfant, hBap, hNotConf, hChrism, hForm, hInt, hDisp]

/-- **Infant Baptism Does NOT Trigger c. 883 n. 2° (cc. 882, 883 n. 2°)**: Outside danger
of death, a parish priest who baptizes an infant (`recipient.isInfant = true`, age < 7)
does NOT acquire c. 883 n. 2° faculty; absent a special grant or other c. 883 ground,
attempting to confirm the infant is INVALID. -/
theorem confirmation_presbyter_baptizing_infant_without_special_grant_invalid
    (ctx : ConfirmationContext)
    (hPriest : ctx.minister.clericalState = .priest)
    (hNoFac : ctx.ministerHasSpecialFaculty = false)
    (hNotEq : ctx.equivalentToDiocesanBishop = false)
    (hNotRec : ctx.receivesIntoFullCommunionByOfficeOrMandate = false)
    (hInfant : ctx.recipient.isInfant = true)
    (hNoDanger : ctx.recipient.inDangerOfDeath = false) :
    evaluateConfirmation ctx = ActOutcome.invalidIllicit := by
  simp [evaluateConfirmation, ConfirmationContext.hasIpsoIureFaculty,
    Person.isBishop, ClericalState.isBishop,
    hPriest, hNoFac, hNotEq, hNotRec, hInfant, hNoDanger]

/-- **Reception into Full Communion Confirmation Faculty (c. 883 n. 2°)**: A presbyter
who by office or diocesan bishop's mandate admits an already-baptized person into the
full communion of the Catholic Church (`receivedIntoCatholicChurch`) confirms that
person validly and licitly *ipso iure* without a special grant. -/
theorem confirmation_presbyter_receiving_into_full_communion_valid_and_licit
    (ctx : ConfirmationContext)
    (hPriest : ctx.minister.isPriestOrBishop = true)
    (hUncensured : ctx.minister.isCensured = false)
    (hRecComm : ctx.receivesIntoFullCommunionByOfficeOrMandate = true)
    (hStatus : ctx.recipient.baptism = .receivedIntoCatholicChurch)
    (hNotConf : ctx.recipientAlreadyConfirmed = false)
    (hChrism : ctx.usesConsecratedChrism = true)
    (hForm : ctx.usesPrescribedFormula = true)
    (hInt : ctx.ministerHasRightIntention = true)
    (hDisp : ctx.recipientSuitablyDisposed = true) :
    evaluateConfirmation ctx = ActOutcome.validLicit := by
  have hBap : ctx.recipient.isBaptized = true := by
    simp [Person.isBaptized, hStatus, BaptismStatus.isBaptized]
  simp [evaluateConfirmation, ConfirmationContext.hasIpsoIureFaculty,
    ministerProhibitedByCensure_of_uncensured hUncensured,
    hPriest, hRecComm, hStatus, hBap, hNotConf, hChrism, hForm, hInt, hDisp]

/-- **Danger-of-Death Confirmation by Any Presbyter (c. 883 n. 3°)**: In danger of death,
any validly ordained priest (even without special faculty or under censure) confirms a
baptized non-confirmed recipient validly and licitly given valid matter, form, and intention. -/
theorem confirmation_any_priest_in_danger_of_death_valid_and_licit (ctx : ConfirmationContext)
    (hPriest : ctx.minister.isPriestOrBishop = true)
    (hBap : ctx.recipient.isBaptized = true)
    (hNotConf : ctx.recipientAlreadyConfirmed = false)
    (hDanger : ctx.recipient.inDangerOfDeath = true)
    (hChrism : ctx.usesConsecratedChrism = true)
    (hForm : ctx.usesPrescribedFormula = true)
    (hInt : ctx.ministerHasRightIntention = true) :
    evaluateConfirmation ctx = ActOutcome.validLicit := by
  simp [evaluateConfirmation, ConfirmationContext.hasIpsoIureFaculty,
    hPriest, hBap, hNotConf, hDanger, hChrism, hForm, hInt]

/-- **Laypersons and Deacons Cannot Confirm (c. 882)**: Only a bishop or an empowered
presbyter can validly confer Confirmation. -/
theorem confirmation_lay_or_deacon_invalid (ctx : ConfirmationContext)
    (hNotPriest : ctx.minister.isPriestOrBishop = false) :
    evaluateConfirmation ctx = ActOutcome.invalidIllicit := by
  have hNotBishop : ctx.minister.isBishop = false := by
    cases hB : ctx.minister.isBishop with
    | false => rfl
    | true =>
      have hP := ClericalState.isBishop_implies_isPriestOrBishop ctx.minister.clericalState hB
      simp [Person.isPriestOrBishop] at hNotPriest
      rw [hP] at hNotPriest
      cases hNotPriest
  simp [evaluateConfirmation, hNotBishop, hNotPriest]

/-! ## Eucharist & Mass Theorems (cc. 900, 924, 926, 1335 §2) -/

/-- **Eucharistic Minister (c. 900 §1)**: Valid confecting of the Eucharist requires a
validly ordained priest or bishop. -/
theorem mass_requires_priest_or_bishop (ctx : EucharistContext)
    (hValid : (evaluateMassConfecting ctx).validity = .valid) :
    ctx.minister.isPriestOrBishop = true := by
  simp only [evaluateMassConfecting, sacramentalOutcome_validity_eq_valid, Bool.and_eq_true] at hValid
  exact hValid.1.1.1.1

/-- **Non-Priest Cannot Confect the Eucharist (c. 900 §1)**: A layperson or deacon
confects the Eucharist invalidly. -/
theorem mass_non_priest_invalid (ctx : EucharistContext)
    (hNotPriest : ctx.minister.isPriestOrBishop = false) :
    evaluateMassConfecting ctx = ActOutcome.invalidIllicit := by
  simp [evaluateMassConfecting, hNotPriest]

/-- **Eucharistic Matter (c. 924 §§2–3)**: Valid confecting of the Eucharist requires
wheat bread and natural grape wine. -/
theorem mass_requires_wheat_bread_and_grape_wine (ctx : EucharistContext)
    (hValid : (evaluateMassConfecting ctx).validity = .valid) :
    ctx.usesWheatBread = true ∧ ctx.usesNaturalGrapeWine = true := by
  simp only [evaluateMassConfecting, sacramentalOutcome_validity_eq_valid, Bool.and_eq_true] at hValid
  exact ⟨hValid.1.1.1.2, hValid.1.1.2⟩

/-- **Non-Wheat Bread Invalidates Mass (c. 924 §2)**: Attempting to consecrate bread not
made of wheat is invalid. -/
theorem mass_non_wheat_bread_invalid (ctx : EucharistContext)
    (hNoWheat : ctx.usesWheatBread = false) :
    evaluateMassConfecting ctx = ActOutcome.invalidIllicit := by
  simp [evaluateMassConfecting, hNoWheat]

/-- **Non-Grape or Spoiled Wine Invalidates Mass (c. 924 §3)**: Attempting to consecrate
liquid other than natural unspoiled grape wine is invalid. -/
theorem mass_non_grape_wine_invalid (ctx : EucharistContext)
    (hNoWine : ctx.usesNaturalGrapeWine = false) :
    evaluateMassConfecting ctx = ActOutcome.invalidIllicit := by
  simp [evaluateMassConfecting, hNoWine]

/-- **Valid-yet-Illicit Mass by a Suspended Priest (cc. 900 §§1–2, 1335 §2)**: Outside
c. 1335 §2 suspension (not necessary for dying Viaticum and not an undeclared
*latae sententiae* censure on just request), Mass celebrated by a suspended priest
with valid wheat bread, natural grape wine, consecratory form, and right intention is
**valid yet illicit**. -/
theorem mass_by_suspended_priest_valid_yet_illicit (ctx : EucharistContext)
    (hPriest : ctx.minister.isPriestOrBishop = true)
    (hSusp : ctx.minister.suspended = true)
    (hNotViaticum : ctx.necessaryForDyingViaticum = false)
    (hNotUndeclaredReq : ctx.undeclaredCensureWithJustRequest = false)
    (hWheat : ctx.usesWheatBread = true)
    (hWine : ctx.usesNaturalGrapeWine = true)
    (hForm : ctx.usesConsecratoryForm = true)
    (hInt : ctx.ministerHasRightIntention = true) :
    evaluateMassConfecting ctx = ActOutcome.validIllicit := by
  simp [evaluateMassConfecting, ministerProhibitedByCensure, censureProhibitionSuspended,
    Person.isCensured, hPriest, hSusp, hNotViaticum, hNotUndeclaredReq,
    hWheat, hWine, hForm, hInt]

/-- **Valid-yet-Illicit Eucharist Celebration by a Suspended Priest (cc. 900 §§1–2, 1335 §2)**:
Full Eucharist evaluation with a baptized recipient also yields `valid` yet `illicit`
when celebrated by a suspended priest outside c. 1335 §2 suspension. -/
theorem eucharist_by_suspended_priest_valid_yet_illicit (ctx : EucharistContext)
    (hPriest : ctx.minister.isPriestOrBishop = true)
    (hSusp : ctx.minister.suspended = true)
    (hNotViaticum : ctx.necessaryForDyingViaticum = false)
    (hNotUndeclaredReq : ctx.undeclaredCensureWithJustRequest = false)
    (hBap : ctx.recipient.isBaptized = true)
    (hWheat : ctx.usesWheatBread = true)
    (hWine : ctx.usesNaturalGrapeWine = true)
    (hForm : ctx.usesConsecratoryForm = true)
    (hInt : ctx.ministerHasRightIntention = true) :
    evaluateEucharist ctx = ActOutcome.validIllicit := by
  have hMass := mass_by_suspended_priest_valid_yet_illicit ctx hPriest hSusp
    hNotViaticum hNotUndeclaredReq hWheat hWine hForm hInt
  simp [evaluateEucharist, hMass, ActOutcome.validIllicit, hBap]

/-- **Undeclared Censure Suspension on Just-Cause Request for Mass (2021 Book VI c. 1335 §2)**:
If a priest's censure is an undeclared *latae sententiae* censure and a member of the
faithful requests Mass for any just cause, the prohibition is suspended and Mass
celebrated with valid and licit matter/form/intention is **valid and licit**. -/
theorem mass_by_undeclared_censured_priest_on_just_request_valid_and_licit
    (ctx : EucharistContext)
    (hPriest : ctx.minister.isPriestOrBishop = true)
    (hUndeclaredReq : ctx.undeclaredCensureWithJustRequest = true)
    (hWheat : ctx.usesWheatBread = true)
    (hUnleavened : ctx.usesUnleavenedBread = true)
    (hWine : ctx.usesNaturalGrapeWine = true)
    (hWater : ctx.mixesWaterWithWine = true)
    (hForm : ctx.usesConsecratoryForm = true)
    (hInt : ctx.ministerHasRightIntention = true) :
    evaluateMassConfecting ctx = ActOutcome.validLicit := by
  simp [evaluateMassConfecting, hPriest, hUndeclaredReq, hWheat, hUnleavened, hWine, hWater,
    hForm, hInt]

/-- **Latin-Rite Unleavened Bread Liceity Rule (cc. 924 §2, 926)**: Using pure leavened
wheat bread with natural grape wine, consecratory form, and right intention by a priest
confects the Eucharist validly yet illicitly in the Latin Church. -/
theorem mass_leavened_wheat_bread_valid_yet_illicit (ctx : EucharistContext)
    (hPriest : ctx.minister.isPriestOrBishop = true)
    (hWheat : ctx.usesWheatBread = true)
    (hLeavened : ctx.usesUnleavenedBread = false)
    (hWine : ctx.usesNaturalGrapeWine = true)
    (hForm : ctx.usesConsecratoryForm = true)
    (hInt : ctx.ministerHasRightIntention = true) :
    evaluateMassConfecting ctx = ActOutcome.validIllicit := by
  simp [evaluateMassConfecting, hPriest, hWheat, hLeavened, hWine, hForm, hInt]

/-- **Water Mixed with Wine Liceity Rule (c. 924 §§1–3)**: Omitting the drop of water
mixed into the grape wine does not invalidate the Eucharist, but renders the celebration
valid yet illicit. -/
theorem mass_without_water_in_wine_valid_yet_illicit (ctx : EucharistContext)
    (hPriest : ctx.minister.isPriestOrBishop = true)
    (hWheat : ctx.usesWheatBread = true)
    (hWine : ctx.usesNaturalGrapeWine = true)
    (hNoWater : ctx.mixesWaterWithWine = false)
    (hForm : ctx.usesConsecratoryForm = true)
    (hInt : ctx.ministerHasRightIntention = true) :
    evaluateMassConfecting ctx = ActOutcome.validIllicit := by
  simp [evaluateMassConfecting, hPriest, hWheat, hWine, hNoWater, hForm, hInt]

/-! ## Penance Theorems (cc. 965, 966 §1, 976, 977, 1335 §2) -/

/-- **Minister of Penance (c. 965)**: Valid absolution requires a validly ordained
priest or bishop. -/
theorem penance_requires_priest_minister (ctx : PenanceContext)
    (hValid : (evaluatePenance ctx).validity = .valid) :
    ctx.minister.isPriestOrBishop = true := by
  simp only [evaluatePenance, sacramentalOutcome_validity_eq_valid, Bool.and_eq_true] at hValid
  exact hValid.1.1.1.1.2

/-- **Faculty Required for Absolution Outside Danger of Death (c. 966 §1)**:
Outside danger of death, a priest lacking faculties to hear confessions absolves
invalidly. -/
theorem absolution_without_faculty_outside_danger_invalid (ctx : PenanceContext)
    (hNoDanger : ctx.recipient.inDangerOfDeath = false)
    (hNoFac : ctx.ministerHasFaculty = false) :
    evaluatePenance ctx = ActOutcome.invalidIllicit := by
  simp [evaluatePenance, hNoDanger, hNoFac]

/-- **Absolution of an Accomplice Invalid Outside Danger of Death (c. 977)**:
Outside danger of death, absolving an accomplice in a sin against the sixth commandment
is invalid regardless of general faculties or c. 1335 §2 requests. -/
theorem absolution_accomplice_outside_danger_invalid (ctx : PenanceContext)
    (hNoDanger : ctx.recipient.inDangerOfDeath = false)
    (hAccomplice : ctx.isAccompliceInSixthCommandment = true) :
    evaluatePenance ctx = ActOutcome.invalidIllicit := by
  simp [evaluatePenance, hNoDanger, hAccomplice]

/-- **Absolution of an Accomplice Valid and Licit in Danger of Death (cc. 976–977)**:
In danger of death, the c. 977 invalidity exception applies and the priest absolves
even an accomplice in a sin against the sixth commandment validly and licitly. -/
theorem absolution_accomplice_in_danger_of_death_valid_and_licit (ctx : PenanceContext)
    (hPriest : ctx.minister.isPriestOrBishop = true)
    (hBap : ctx.recipient.isBaptized = true)
    (hDanger : ctx.recipient.inDangerOfDeath = true)
    (_hAccomplice : ctx.isAccompliceInSixthCommandment = true)
    (hForm : ctx.usesAbsolutionForm = true)
    (hInt : ctx.ministerHasRightIntention = true)
    (hContrite : ctx.penitentContriteAndDisposed = true) :
    evaluatePenance ctx = ActOutcome.validLicit := by
  simp [evaluatePenance, hPriest, hBap, hDanger, hForm, hInt, hContrite]

/-- **Danger-of-Death Absolution Theorem (c. 976)**: In danger of death, ANY validly
ordained priest—even lacking faculties, suspended, excommunicated, or laicized—absolves
a baptized contrite penitent validly and licitly. -/
theorem absolution_in_danger_of_death_valid_and_licit (ctx : PenanceContext)
    (hPriest : ctx.minister.isPriestOrBishop = true)
    (hBap : ctx.recipient.isBaptized = true)
    (hDanger : ctx.recipient.inDangerOfDeath = true)
    (hForm : ctx.usesAbsolutionForm = true)
    (hInt : ctx.ministerHasRightIntention = true)
    (hContrite : ctx.penitentContriteAndDisposed = true) :
    evaluatePenance ctx = ActOutcome.validLicit := by
  simp [evaluatePenance, hPriest, hBap, hDanger, hForm, hInt, hContrite]

/-- **Explicit Corollary (c. 976)**: A suspended, excommunicated, laicized priest
lacking faculties still absolves validly and licitly when the penitent is in danger of death. -/
theorem absolution_censured_no_faculty_in_danger_valid_and_licit (ctx : PenanceContext)
    (hPriest : ctx.minister.isPriestOrBishop = true)
    (_hNoFac : ctx.ministerHasFaculty = false)
    (_hSusp : ctx.minister.suspended = true)
    (_hExcomm : ctx.minister.underExcommunication = true)
    (_hLaicized : ctx.ministerLaicized = true)
    (hBap : ctx.recipient.isBaptized = true)
    (hDanger : ctx.recipient.inDangerOfDeath = true)
    (hForm : ctx.usesAbsolutionForm = true)
    (hInt : ctx.ministerHasRightIntention = true)
    (hContrite : ctx.penitentContriteAndDisposed = true) :
    evaluatePenance ctx = ActOutcome.validLicit :=
  absolution_in_danger_of_death_valid_and_licit ctx hPriest hBap hDanger hForm hInt hContrite

/-- **Undeclared Censure Suspension on Penitent's Just-Cause Request (2021 Book VI c. 1335 §2)**:
A priest under an undeclared *latae sententiae* censure who retains confession faculties
(not laicized, not absolving an accomplice) absolves validly AND licitly when a penitent
requests confession for any just cause. -/
theorem absolution_by_undeclared_censured_priest_on_just_request_valid_and_licit
    (ctx : PenanceContext)
    (hPriest : ctx.minister.isPriestOrBishop = true)
    (hFac : ctx.ministerHasFaculty = true)
    (hNotLaicized : ctx.ministerLaicized = false)
    (hNotAccomplice : ctx.isAccompliceInSixthCommandment = false)
    (hUndeclaredReq : ctx.undeclaredCensureWithJustRequest = true)
    (hBap : ctx.recipient.isBaptized = true)
    (hForm : ctx.usesAbsolutionForm = true)
    (hInt : ctx.ministerHasRightIntention = true)
    (hContrite : ctx.penitentContriteAndDisposed = true) :
    evaluatePenance ctx = ActOutcome.validLicit := by
  simp [evaluatePenance, hPriest, hFac, hNotLaicized, hNotAccomplice,
    hUndeclaredReq, hBap, hForm, hInt, hContrite]

/-! ## Anointing of the Sick Theorems (cc. 998–1000, 1003–1004, 1335 §2) -/

/-- **Minister of Anointing (c. 1003 §1)**: Every priest and a priest alone validly
administers the Anointing of the Sick. -/
theorem anointing_requires_priest_minister (ctx : AnointingContext)
    (hValid : (evaluateAnointing ctx).validity = .valid) :
    ctx.minister.isPriestOrBishop = true := by
  simp only [evaluateAnointing, sacramentalOutcome_validity_eq_valid, Bool.and_eq_true] at hValid
  exact hValid.1.1.1.2

/-- **Non-Priest Cannot Administer Anointing (c. 1003 §1)**: A layperson or deacon
administers Anointing of the Sick invalidly. -/
theorem anointing_non_priest_invalid (ctx : AnointingContext)
    (hNotPriest : ctx.minister.isPriestOrBishop = false) :
    evaluateAnointing ctx = ActOutcome.invalidIllicit := by
  simp [evaluateAnointing, hNotPriest]

/-- **Recipient of Anointing (cc. 842 §1, 1004 §1)**: Valid reception of Anointing of
the Sick requires a baptized person who has reached the use of reason and begins to be
in danger due to sickness or old age. -/
theorem anointing_requires_baptized_reason_and_sickness_danger (ctx : AnointingContext)
    (hValid : (evaluateAnointing ctx).validity = .valid) :
    ctx.recipient.isBaptized = true ∧
    ctx.recipient.hasUseOfReason = true ∧
    ctx.inDangerFromSicknessOrOldAge = true := by
  simp only [evaluateAnointing, sacramentalOutcome_validity_eq_valid, Bool.and_eq_true] at hValid
  exact ⟨hValid.1.1.1.1.1.1, hValid.1.1.1.1.1.2, hValid.1.1.1.1.2⟩

/-- **Infant / Person Without Use of Reason Cannot Receive Anointing (c. 1004 §1)**:
A recipient who has not attained the use of reason (such as an infant under age 7
lacking reason) cannot validly receive Anointing of the Sick. -/
theorem anointing_without_use_of_reason_invalid (ctx : AnointingContext)
    (hNoReason : ctx.recipient.hasUseOfReason = false) :
    evaluateAnointing ctx = ActOutcome.invalidIllicit := by
  simp [evaluateAnointing, hNoReason]

/-- **Healthy Person Not in Danger from Sickness or Old Age (c. 1004 §1)**: Anointing of
the Sick administered to someone not beginning to be in danger from sickness or old age
is invalid. -/
theorem anointing_without_sickness_danger_invalid (ctx : AnointingContext)
    (hNoDanger : ctx.inDangerFromSicknessOrOldAge = false) :
    evaluateAnointing ctx = ActOutcome.invalidIllicit := by
  simp [evaluateAnointing, hNoDanger]

/-- **Valid and Licit Anointing of the Sick (cc. 998–1000, 1003–1004)**: An uncensured
priest with pastoral right/consent administering blessed oil with the prescribed formula
and right intention to a baptized person with use of reason in danger from sickness or
old age confers Anointing validly and licitly. -/
theorem anointing_valid_and_licit (ctx : AnointingContext)
    (hPriest : ctx.minister.isPriestOrBishop = true)
    (hUncensured : ctx.minister.isCensured = false)
    (hConsent : ctx.hasPastoralRightOrConsent = true)
    (hBap : ctx.recipient.isBaptized = true)
    (hReason : ctx.recipient.hasUseOfReason = true)
    (hSickness : ctx.inDangerFromSicknessOrOldAge = true)
    (hOil : ctx.usesBlessedOil = true)
    (hForm : ctx.usesPrescribedFormula = true)
    (hInt : ctx.ministerHasRightIntention = true) :
    evaluateAnointing ctx = ActOutcome.validLicit := by
  simp [evaluateAnointing, ministerProhibitedByCensure_of_uncensured hUncensured,
    hPriest, hConsent, hBap, hReason, hSickness, hOil, hForm, hInt]

/-- **Undeclared Censure Suspension on Just-Cause Request for Anointing (c. 1335 §2)**:
A priest under an undeclared *latae sententiae* censure administers Anointing validly
and licitly when requested for a just cause with pastoral consent. -/
theorem anointing_by_undeclared_censured_priest_on_just_request_valid_and_licit
    (ctx : AnointingContext)
    (hPriest : ctx.minister.isPriestOrBishop = true)
    (hUndeclaredReq : ctx.undeclaredCensureWithJustRequest = true)
    (hConsent : ctx.hasPastoralRightOrConsent = true)
    (hBap : ctx.recipient.isBaptized = true)
    (hReason : ctx.recipient.hasUseOfReason = true)
    (hSickness : ctx.inDangerFromSicknessOrOldAge = true)
    (hOil : ctx.usesBlessedOil = true)
    (hForm : ctx.usesPrescribedFormula = true)
    (hInt : ctx.ministerHasRightIntention = true) :
    evaluateAnointing ctx = ActOutcome.validLicit := by
  simp [evaluateAnointing, hPriest, hUndeclaredReq, hConsent, hBap, hReason, hSickness,
    hOil, hForm, hInt]

/-! ## Holy Orders Theorems (cc. 845 §1, 1009, 1012–1015, 1024) -/

/-- **Holy Orders Validity Invariants (cc. 845 §1, 1012, 1024)**: Valid sacred ordination
requires a consecrated bishop minister, a baptized male recipient, and that the target
order grade has not already been received. -/
theorem holyOrders_valid_invariants (ctx : HolyOrdersContext)
    (hValid : (evaluateHolyOrders ctx).validity = .valid) :
    ctx.minister.isBishop = true ∧
    ctx.recipient.isBaptized = true ∧
    ctx.recipient.sex = .male ∧
    ctx.targetGrade.alreadyReceived ctx.recipient.clericalState = false := by
  simp only [evaluateHolyOrders, sacramentalOutcome_validity_eq_valid, Bool.and_eq_true,
    Bool.not_eq_true', decide_eq_true_eq] at hValid
  exact ⟨hValid.1.1.1.1.1.1, hValid.1.1.1.1.1.2, hValid.1.1.1.1.2, hValid.1.1.1.2⟩

/-- **Minister of Holy Orders (c. 1012)**: Anyone who is not a consecrated bishop
ordains invalidly. -/
theorem holyOrders_non_bishop_minister_invalid (ctx : HolyOrdersContext)
    (hNotBishop : ctx.minister.isBishop = false) :
    evaluateHolyOrders ctx = ActOutcome.invalidIllicit := by
  simp [evaluateHolyOrders, hNotBishop]

/-- **Subject of Holy Orders (c. 1024)**: Only a baptized male validly receives sacred
ordination; ordination of a female recipient is invalid. -/
theorem holyOrders_female_recipient_invalid (ctx : HolyOrdersContext)
    (hFemale : ctx.recipient.sex = .female) :
    evaluateHolyOrders ctx = ActOutcome.invalidIllicit := by
  simp [evaluateHolyOrders, hFemale]

/-- **Baptism Required for Holy Orders (cc. 842 §1, 1024)**: An unbaptized person
cannot validly receive sacred ordination. -/
theorem holyOrders_unbaptized_recipient_invalid (ctx : HolyOrdersContext)
    (hUnbap : ctx.recipient.isBaptized = false) :
    evaluateHolyOrders ctx = ActOutcome.invalidIllicit := by
  simp [evaluateHolyOrders, hUnbap]

/-- **Non-repeatability of Holy Orders (c. 845 §1)**: A cleric cannot validly be
re-ordained to an order grade already received. -/
theorem holyOrders_grade_cannot_be_repeated (ctx : HolyOrdersContext)
    (hAlready : ctx.targetGrade.alreadyReceived ctx.recipient.clericalState = true) :
    evaluateHolyOrders ctx = ActOutcome.invalidIllicit := by
  simp [evaluateHolyOrders, hAlready]

/-- **Same or Lower Order Grade Invalid (c. 845 §1)**: Attempting to confer a grade
whose rank is less than or equal to the recipient's current clerical state (same or
lower grade) is always invalid. -/
theorem holyOrders_same_or_lower_grade_invalid (ctx : HolyOrdersContext)
    (hLe : ctx.targetGrade.rank ≤ ctx.recipient.clericalState.rank) :
    evaluateHolyOrders ctx = ActOutcome.invalidIllicit := by
  apply holyOrders_grade_cannot_be_repeated
  exact (OrderGrade.alreadyReceived_iff_le_rank _ _).2 hLe

/-- **Higher Order Grade Progression Valid (cc. 845 §1, 1009, 1012, 1024)**: Advancing to
a strictly higher order grade (e.g., lay → diaconate, deacon → presbyterate,
priest → episcopate) is valid given a consecrated bishop minister, baptized male
recipient, imposition of hands, consecratory prayer, and right intention. -/
theorem holyOrders_higher_grade_progression_valid (ctx : HolyOrdersContext)
    (hMinBishop : ctx.minister.isBishop = true)
    (hRecBap : ctx.recipient.isBaptized = true)
    (hRecMale : ctx.recipient.sex = .male)
    (hHigher : ctx.recipient.clericalState.rank < ctx.targetGrade.rank)
    (hHands : ctx.impositionOfHands = true)
    (hPrayer : ctx.consecratoryPrayer = true)
    (hInt : ctx.ministerHasRightIntention = true) :
    (evaluateHolyOrders ctx).validity = .valid := by
  have hNotRep := OrderGrade.not_alreadyReceived_of_lt_rank hHigher
  simp [evaluateHolyOrders, hMinBishop, hRecBap, hRecMale, hNotRep, hHands, hPrayer, hInt]

/-- **Bishop Cannot Be Re-Ordained to Any Grade (c. 845 §1)**: A consecrated bishop
holds the fullness of Holy Orders and cannot validly receive diaconate, presbyterate,
or episcopate again. -/
theorem holyOrders_bishop_cannot_be_ordained_to_any_grade (ctx : HolyOrdersContext)
    (hBishop : ctx.recipient.clericalState = .bishop) :
    evaluateHolyOrders ctx = ActOutcome.invalidIllicit := by
  apply holyOrders_same_or_lower_grade_invalid
  rw [hBishop]
  cases ctx.targetGrade <;> decide

/-- **Non-repeatability Corollary (c. 845 §1)**: Re-ordaining someone already in the
exact clerical state of `targetGrade` is invalid. -/
theorem holyOrders_cannot_reordain_same_grade (ctx : HolyOrdersContext)
    (hState : ctx.recipient.clericalState = ctx.targetGrade.resultingState) :
    evaluateHolyOrders ctx = ActOutcome.invalidIllicit := by
  apply holyOrders_grade_cannot_be_repeated
  rw [hState]
  exact OrderGrade.alreadyReceived_resultingState ctx.targetGrade

/-- **Episcopal Consecration Without Pontifical Mandate Never Licit (c. 1013)**:
No bishop is permitted to consecrate anyone a bishop without a pontifical mandate;
the act is always illicit (whether valid or invalid). -/
theorem episcopal_consecration_without_mandate_never_licit (ctx : HolyOrdersContext)
    (hGrade : ctx.targetGrade = .episcopate)
    (hNoMandate : ctx.hasPontificalMandate = false) :
    (evaluateHolyOrders ctx).liceity = .illicit := by
  unfold evaluateHolyOrders
  rw [hGrade, hNoMandate]
  cases hV : (ctx.minister.isBishop && ctx.recipient.isBaptized &&
      decide (ctx.recipient.sex = .male) &&
      !OrderGrade.episcopate.alreadyReceived ctx.recipient.clericalState &&
      ctx.impositionOfHands && ctx.consecratoryPrayer && ctx.ministerHasRightIntention) <;>
    simp [sacramentalOutcome, ActOutcome.validIllicit, ActOutcome.invalidIllicit]

/-- **Episcopal Consecration Without Pontifical Mandate (cc. 1012, 1013, 1024)**:
Consecrating a baptized male (not already a bishop) to the episcopate by a consecrated
bishop with imposition of hands, consecratory prayer, and right intention—WITHOUT a
pontifical mandate—is **valid yet gravely illicit**. -/
theorem episcopal_consecration_without_mandate_valid_yet_illicit (ctx : HolyOrdersContext)
    (hGrade : ctx.targetGrade = .episcopate)
    (hMinBishop : ctx.minister.isBishop = true)
    (hRecBap : ctx.recipient.isBaptized = true)
    (hRecMale : ctx.recipient.sex = .male)
    (hNotAlreadyBishop : ctx.recipient.isBishop = false)
    (hHands : ctx.impositionOfHands = true)
    (hPrayer : ctx.consecratoryPrayer = true)
    (hInt : ctx.ministerHasRightIntention = true)
    (hNoMandate : ctx.hasPontificalMandate = false) :
    evaluateHolyOrders ctx = ActOutcome.validIllicit := by
  have hNotRep : OrderGrade.episcopate.alreadyReceived ctx.recipient.clericalState = false := by
    rw [OrderGrade.episcopate_alreadyReceived_iff_isBishop]
    exact hNotAlreadyBishop
  simp [evaluateHolyOrders, hGrade, hMinBishop, hRecBap, hRecMale, hNotRep,
    hHands, hPrayer, hInt, hNoMandate]

/-- **Solo Episcopal Consecration Without Co-Consecrators or Dispensation (c. 1014)**:
Consecrating a bishop without the required co-consecrators or Apostolic See dispensation
is valid yet illicit. -/
theorem episcopal_consecration_without_coconsecrators_valid_yet_illicit
    (ctx : HolyOrdersContext)
    (hGrade : ctx.targetGrade = .episcopate)
    (hMinBishop : ctx.minister.isBishop = true)
    (hRecBap : ctx.recipient.isBaptized = true)
    (hRecMale : ctx.recipient.sex = .male)
    (hNotAlreadyBishop : ctx.recipient.isBishop = false)
    (hHands : ctx.impositionOfHands = true)
    (hPrayer : ctx.consecratoryPrayer = true)
    (hInt : ctx.ministerHasRightIntention = true)
    (hNoCoCon : ctx.hasCoConsecratorsOrDispensation = false) :
    evaluateHolyOrders ctx = ActOutcome.validIllicit := by
  have hNotRep : OrderGrade.episcopate.alreadyReceived ctx.recipient.clericalState = false := by
    rw [OrderGrade.episcopate_alreadyReceived_iff_isBishop]
    exact hNotAlreadyBishop
  simp [evaluateHolyOrders, hGrade, hMinBishop, hRecBap, hRecMale, hNotRep,
    hHands, hPrayer, hInt, hNoCoCon]

/-- **Ordination to Diaconate or Presbyterate Without Dimissorial Letters (c. 1015)**:
Ordaining a candidate to diaconate or presbyterate without being the proper bishop or
holding legitimate dimissorial letters is valid yet illicit (cf. Book VI c. 1388 §1). -/
theorem diaconate_or_presbyterate_without_dimissorials_valid_yet_illicit
    (ctx : HolyOrdersContext)
    (hNotEpisc : ctx.targetGrade ≠ .episcopate)
    (hMinBishop : ctx.minister.isBishop = true)
    (hRecBap : ctx.recipient.isBaptized = true)
    (hRecMale : ctx.recipient.sex = .male)
    (hHigher : ctx.recipient.clericalState.rank < ctx.targetGrade.rank)
    (hHands : ctx.impositionOfHands = true)
    (hPrayer : ctx.consecratoryPrayer = true)
    (hInt : ctx.ministerHasRightIntention = true)
    (hNoDimiss : ctx.hasDimissorialOrProperBishop = false) :
    evaluateHolyOrders ctx = ActOutcome.validIllicit := by
  have hNotRep := OrderGrade.not_alreadyReceived_of_lt_rank hHigher
  cases hG : ctx.targetGrade with
  | episcopate => exact absurd hG hNotEpisc
  | diaconate =>
    rw [hG] at hNotRep
    simp [evaluateHolyOrders, hG, hMinBishop, hRecBap, hRecMale, hNotRep,
      hHands, hPrayer, hInt, hNoDimiss]
  | presbyterate =>
    rw [hG] at hNotRep
    simp [evaluateHolyOrders, hG, hMinBishop, hRecBap, hRecMale, hNotRep,
      hHands, hPrayer, hInt, hNoDimiss]

/-- **Licit Episcopal Consecration (cc. 1012–1014, 1024, 378 §1 n. 4)**: With a pontifical
mandate, co-consecrators (or dispensation), canonical requirements, uncensured consecrating
bishop, and baptized male presbyter recipient, episcopal consecration is valid and licit. -/
theorem episcopal_consecration_with_mandate_valid_and_licit (ctx : HolyOrdersContext)
    (hGrade : ctx.targetGrade = .episcopate)
    (hMinBishop : ctx.minister.isBishop = true)
    (hMinUncensured : ctx.minister.isCensured = false)
    (hRecBap : ctx.recipient.isBaptized = true)
    (hRecMale : ctx.recipient.sex = .male)
    (hRecPriest : ctx.recipient.clericalState = .priest)
    (hHands : ctx.impositionOfHands = true)
    (hPrayer : ctx.consecratoryPrayer = true)
    (hInt : ctx.ministerHasRightIntention = true)
    (hMandate : ctx.hasPontificalMandate = true)
    (hCoCon : ctx.hasCoConsecratorsOrDispensation = true)
    (hQual : ctx.meetsAgeAndCanonicalRequirements = true) :
    evaluateHolyOrders ctx = ActOutcome.validLicit := by
  simp [evaluateHolyOrders, OrderGrade.alreadyReceived, OrderGrade.rank, ClericalState.rank,
    ministerProhibitedByCensure_of_uncensured hMinUncensured,
    hGrade, hMinBishop, hRecBap, hRecMale, hRecPriest,
    hHands, hPrayer, hInt, hMandate, hCoCon, hQual]

/-! ## Sacramental Matrimony Theorem (cc. 842 §1, 1055 §§1–2) -/

/-- **Sacramental Matrimony Requires Both Spouses Baptized (c. 1055 §§1–2)**:
Valid reception of the sacrament of Matrimony requires both spouses to be baptized. -/
theorem matrimony_sacrament_requires_both_baptized (ctx : MatrimonySacramentContext)
    (hValid : (evaluateMatrimonySacrament ctx).validity = .valid) :
    ctx.recipient.isBaptized = true ∧ ctx.spouse.isBaptized = true := by
  simp only [evaluateMatrimonySacrament, sacramentalOutcome_validity_eq_valid, Bool.and_eq_true] at hValid
  exact ⟨hValid.1.1, hValid.1.2⟩

end CanonLaw
