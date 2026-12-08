import CanonLaw.Basic

/-!
# Book II: The People of God (`CanonLaw.PeopleOfGod`)

Machine-checked Lean 4 formalization of core constitutional, governance, clerical,
parochial, and consecrated-life norms from Book II of the 1983 Code of Canon Law
(*Codex Iuris Canonici*, CIC, cc. 204–746), including the 2022 update to c. 265
(*Competentias quasdam decernere*):

1. **Christ's Faithful, Incardination & Loss of the Clerical State (cc. 204–293)**:
   - Baptismal constitution of the Christian faithful (c. 204 §1) and divine-institution
     distinction between clerics and laity, with consecrated life drawn from both (c. 207).
   - Mandatory clerical incardination banning acephalous/transient clerics (c. 265),
     incardination upon diaconate (c. 266 §1), atomic excardination/incardination transfer
     (c. 267 §§1–2), and the one-year vacancy + College of Consultors consent bar on a
     Diocesan Administrator (c. 272).
   - Indelibility of valid sacred ordination and the three exclusive modes of loss of the
     clerical state (c. 290), papal-only dispensation from clerical celibacy (c. 291),
     juridical effects and danger-of-death absolution exception (c. 292; cf. c. 976), and
     Apostolic See rescript requirement for readmission (c. 293).
2. **Supreme Authority of the Church (cc. 330–341)**:
   - Supreme, full, immediate, universal, freely exercisable ordinary power of the Roman
     Pontiff (c. 331), acquisition of office upon legitimate election, acceptance, and
     episcopal consecration (c. 332 §1), and validity of a free, properly manifested papal
     resignation without need of anyone's acceptance (c. 332 §2).
   - Absolute bar against appeal or recourse against a sentence or decree of the Roman
     Pontiff (c. 333 §3; cf. cc. 1404, 1629 n. 1°, 1732).
   - College of Bishops never supreme without its head (c. 336), *ipso iure* interruption
     of an Ecumenical Council upon papal vacancy (c. 340), and strict requirement of papal
     approval, confirmation, and promulgation for binding conciliar and collegial decrees
     (c. 341 §§1–2).
3. **Particular Churches, Bishops, Impeded See & Vacant See (cc. 368–430)**:
   - Diocesan Bishop's ordinary, proper, and immediate power (c. 381 §1); Coadjutor Bishop's
     right of succession (c. 403 §3) and immediate succession upon vacancy (c. 409 §1) vs.
     Auxiliary Bishop's lack of right of succession (c. 403 §1).
   - *Sede impedita* criteria and governance hierarchy, including immediate recourse to the
     Holy See upon penal impediment (cc. 412–415).
   - *Sede vacante* causes (c. 416), interim governance (c. 419), 8-day election window for
     the College of Consultors and devolution to Metropolitan or senior suffragan (c. 421),
     validity qualifications for a Diocesan Administrator (priest/bishop, age ≥ 35, not
     already named for the vacant see; c. 425 §1), and *Sede vacante nihil innovetur* plus
     inviolability of curial documents (c. 428 §§1–2).
4. **Parishes & Pastors (cc. 515–552)**:
   - Physical-person and presbyteral-order validity requirements for a pastor (cc. 520 §1,
     521 §1), stability of office and Bishops' Conference decree for fixed terms (c. 522),
     one-year vacancy/impediment bar on interim appointment of pastors (c. 525), and one
     pastor per parish / one parish per pastor norms (c. 526 §§1–2).
5. **Institutes of Consecrated Life (cc. 573–746)**:
   - Evangelical counsels of chastity, poverty, and obedience (c. 573 §2), public vs.
     private vows (cc. 607 §2, 654, 1192 §1), pontifical right vs. diocesan right (c. 589),
     and the formation/profession validity ladder: novitiate age ≥ 17 and all five
     invalidating impediments (cc. 597 §1, 643 §1), 12-month novitiate duration (c. 648 §1),
     temporary profession age ≥ 18 and 3–6 / ≤ 9 year limits (cc. 655–657), and perpetual
     profession age ≥ 21 with 3-year temporary profession (or 33 months with just-cause
     anticipation under c. 657 §3; c. 658).
-/

namespace CanonLaw.PeopleOfGod

open CanonLaw

/-! ## Shared Governance Helpers -/

/-- Canonical length of one year in days when not reckoned by calendar (c. 202 §1). -/
def canonicalYearDays : Nat := 365

/-- Constructs an `ActOutcome` from boolean validity and liceity checks: an invalid
act is always illicit (`invalidIllicit`), whereas a valid act is `validLicit` if
`licit = true` and `validIllicit` otherwise. -/
def governanceOutcome (valid licit : Bool) : ActOutcome :=
  if valid then
    if licit then ActOutcome.validLicit else ActOutcome.validIllicit
  else
    ActOutcome.invalidIllicit

@[simp] theorem governanceOutcome_false (l : Bool) :
    governanceOutcome false l = ActOutcome.invalidIllicit := rfl

@[simp] theorem governanceOutcome_true_true :
    governanceOutcome true true = ActOutcome.validLicit := rfl

@[simp] theorem governanceOutcome_true_false :
    governanceOutcome true false = ActOutcome.validIllicit := rfl

@[simp] theorem governanceOutcome_validity_eq_valid (v l : Bool) :
    (governanceOutcome v l).validity = .valid ↔ v = true := by
  cases v <;> cases l <;> decide

theorem governanceOutcome_invalid_implies_illicit (v l : Bool)
    (h : (governanceOutcome v l).validity = .invalid) :
    (governanceOutcome v l).liceity = .illicit := by
  cases v <;> cases l <;> simp [governanceOutcome, ActOutcome.validLicit,
    ActOutcome.validIllicit, ActOutcome.invalidIllicit] at h ⊢

/-! ## Section 1: Christ's Faithful, Incardination & Loss of the Clerical State (cc. 204–293) -/

/-- Under c. 204 §1, through Baptism a person is incorporated into Christ and constituted
as a member of the People of God (*Christifidelis*). -/
def isChristianFaithful (p : Person) : Bool :=
  p.isBaptized

/-- Under c. 207 §1, by divine institution there are among the Christian faithful sacred
ministers (clerics) and the other faithful (lay persons). -/
inductive HierarchicalCondition where
  | cleric
  | lay
  deriving DecidableEq, Repr, BEq

/-- Classifies a baptized person's hierarchical condition under c. 207 §1. -/
def hierarchicalCondition (p : Person) : HierarchicalCondition :=
  if p.isCleric then .cleric else .lay

/-- Under c. 207 §2, members of institutes of consecrated life are drawn from BOTH
clerics and laity without altering the divine hierarchical constitution of the Church. -/
structure FaithfulProfile where
  person : Person
  inConsecratedLife : Bool
  deriving DecidableEq, Repr, BEq

theorem canon204_catholic_is_christian_faithful (p : Person) (h : p.isCatholic = true) :
    isChristianFaithful p = true :=
  BaptismStatus.isCatholic_implies_isBaptized p.baptism h

theorem canon207_consecrated_life_preserves_hierarchical_condition
    (p : Person) (c1 c2 : Bool) :
    hierarchicalCondition (FaithfulProfile.mk p c1).person =
    hierarchicalCondition (FaithfulProfile.mk p c2).person := rfl

/-- Entities capable of incardinating a cleric under c. 265 (including the 2022 addition
for authorized public clerical associations under *Competentias quasdam decernere*). -/
inductive IncardinationEntity where
  | particularChurch (dioceseId : Nat)
  | personalPrelature (prelatureId : Nat)
  | consecratedLifeInstitute (instituteId : Nat)
  | societyOfApostolicLife (societyId : Nat)
  | authorizedPublicClericalAssociation (assocId : Nat)
  deriving DecidableEq, Repr, BEq

/-- Canonical record tracking both a cleric's indelible sacramental ordination and
juridical clerical state, incardination, and celibacy obligation (cc. 265–293). -/
structure ClericRecord where
  person : Person
  /-- Entity in which the cleric is currently incardinated (c. 265). -/
  incardinatedIn : Option IncardinationEntity
  /-- Whether sacred ordination was validly received; once true, NEVER becomes false (c. 290). -/
  validlyOrdained : Bool
  /-- Whether the person currently holds the juridical clerical state (cc. 266, 290). -/
  inClericalState : Bool
  /-- Whether the person remains bound by the obligation of clerical celibacy (cc. 277 §1, 291). -/
  boundByCelibacy : Bool
  /-- Whether the Roman Pontiff has personally granted a dispensation from celibacy (c. 291). -/
  hasPapalCelibacyDispensation : Bool := false
  deriving DecidableEq, Repr, BEq

namespace ClericRecord

/-- Returns `true` iff the cleric is unattached/acephalous (in the clerical state without
incardination in any canonical entity), which is strictly forbidden by c. 265. -/
def isAcephalous (c : ClericRecord) : Bool :=
  c.inClericalState && c.incardinatedIn.isNone

/-- Returns `true` iff the record complies with c. 265: every cleric must be incardinated,
so unattached or transient (*vagi*) clerics are never permitted. -/
def satisfiesIncardination (c : ClericRecord) : Bool :=
  !c.inClericalState || c.incardinatedIn.isSome

end ClericRecord

/-- Under c. 265, complying with the incardination mandate is equivalent to not being an
acephalous/wandering cleric. -/
theorem canon265_no_acephalous_clerics (c : ClericRecord) :
    c.satisfiesIncardination = true ↔ c.isAcephalous = false := by
  unfold ClericRecord.satisfiesIncardination ClericRecord.isAcephalous
  cases c.inClericalState <;> cases c.incardinatedIn <;> simp

/-- Under c. 265, any active cleric satisfying the incardination law is incardinated in
some definite canonical entity. -/
theorem canon265_cleric_must_have_entity (c : ClericRecord)
    (hcleric : c.inClericalState = true)
    (hinc : c.satisfiesIncardination = true) :
    ∃ e : IncardinationEntity, c.incardinatedIn = some e := by
  unfold ClericRecord.satisfiesIncardination at hinc
  cases he : c.incardinatedIn with
  | none => simp [hcleric, he] at hinc
  | some e => exact ⟨e, rfl⟩

/-- Under c. 266 §1, through reception of the diaconate a person becomes a cleric and is
incardinated in the particular church (or other authorized entity) for whose service he is
advanced. -/
def ordainAndIncardinateDeacon (p : Person) (entity : IncardinationEntity) : ClericRecord :=
  { person := { p with clericalState := .deacon }
    incardinatedIn := some entity
    validlyOrdained := true
    inClericalState := true
    boundByCelibacy := true
    hasPapalCelibacyDispensation := false }

theorem canon266_diaconate_establishes_incardination (p : Person) (e : IncardinationEntity) :
    (ordainAndIncardinateDeacon p e).inClericalState = true ∧
    (ordainAndIncardinateDeacon p e).isAcephalous = false ∧
    (ordainAndIncardinateDeacon p e).satisfiesIncardination = true := by
  simp [ordainAndIncardinateDeacon, ClericRecord.isAcephalous,
    ClericRecord.satisfiesIncardination]

/-- Attempted transfer of incardination from one entity to another under c. 267 §§1–2. -/
structure ExcardinationTransfer where
  cleric : ClericRecord
  target : IncardinationEntity
  /-- Signed letter of excardination from the current diocesan bishop (c. 267 §1). -/
  excardinationLetterSigned : Bool
  /-- Signed letter of incardination from the receiving diocesan bishop (c. 267 §1). -/
  incardinationLetterSigned : Bool
  /-- Whether incardination in the receiving church has actually been obtained (c. 267 §2). -/
  targetIncardinationObtained : Bool
  deriving DecidableEq, Repr, BEq

/-- Evaluates and applies an excardination/incardination transfer under c. 267 §§1–2.
Crucially, under c. 267 §2 excardination does NOT take effect unless incardination in
another particular church has been obtained, preventing any acephalous gap. -/
def applyExcardinationTransfer (t : ExcardinationTransfer) : ClericRecord :=
  if t.cleric.inClericalState && t.cleric.incardinatedIn.isSome &&
      t.excardinationLetterSigned && t.incardinationLetterSigned &&
      t.targetIncardinationObtained then
    { t.cleric with incardinatedIn := some t.target }
  else
    t.cleric

/-- Under c. 267 §2, excardination granted without obtaining incardination in the receiving
church has zero legal effect: the cleric remains incardinated in his original entity. -/
theorem canon267_excardination_ineffective_without_incardination (t : ExcardinationTransfer)
    (hno : t.targetIncardinationObtained = false) :
    (applyExcardinationTransfer t).incardinatedIn = t.cleric.incardinatedIn := by
  simp [applyExcardinationTransfer, hno]

/-- Atomic preservation invariant (cc. 265, 267 §2): any attempted transfer starting from a
canonically incardinated cleric NEVER produces an acephalous cleric. -/
theorem canon267_transfer_preserves_incardination (t : ExcardinationTransfer)
    (hsat : t.cleric.satisfiesIncardination = true) :
    (applyExcardinationTransfer t).satisfiesIncardination = true := by
  unfold applyExcardinationTransfer
  split
  · simp [ClericRecord.satisfiesIncardination]
  · exact hsat

/-- When all conditions of c. 267 §§1–2 hold, incardination transfers cleanly to `t.target`. -/
theorem canon267_complete_transfer_updates_entity (t : ExcardinationTransfer)
    (hcleric : t.cleric.inClericalState = true)
    (hcur : t.cleric.incardinatedIn.isSome = true)
    (hexc : t.excardinationLetterSigned = true)
    (hinc : t.incardinationLetterSigned = true)
    (hobt : t.targetIncardinationObtained = true) :
    (applyExcardinationTransfer t).incardinatedIn = some t.target := by
  simp [applyExcardinationTransfer, hcleric, hcur, hexc, hinc, hobt]

/-- Actor attempting an incardination/excardination act in a diocese (c. 272). -/
inductive DiocesanGovernanceActor where
  | diocesanBishop
  | coadjutorBishop
  | diocesanAdministrator
  | interimAuxiliaryOrConsultors
  deriving DecidableEq, Repr, BEq

/-- The three clerical mobility acts regulated by c. 272. -/
inductive IncardinationAction where
  | excardination
  | incardination
  | permissionToMove
  deriving DecidableEq, Repr, BEq

/-- Request to grant excardination, incardination, or permission to move (c. 272). -/
structure IncardinationGrantRequest where
  actor : DiocesanGovernanceActor
  action : IncardinationAction
  /-- Days elapsed since the episcopal see fell vacant (c. 272; 1 year = 365 days per c. 202 §1). -/
  seeVacancyDays : Nat
  /-- Whether the College of Consultors has given its consent (c. 272). -/
  collegeOfConsultorsConsent : Bool
  deriving DecidableEq, Repr, BEq

/-- Evaluates validity of granting excardination, incardination, or permission to move (c. 272).
A Diocesan Bishop holds ordinary competence (cc. 267 §1, 381 §1); a Coadjutor Bishop does not
grant these in his own name while the Diocesan Bishop holds the see (absent special mandate;
upon vacancy he becomes Diocesan Bishop immediately under c. 409 §1). A Diocesan Administrator
cannot validly grant any of these unless the episcopal see has been vacant for a full year
(`≥ 365` days) AND he has the consent of the College of Consultors. -/
def evaluateIncardinationGrant (req : IncardinationGrantRequest) : Validity :=
  match req.actor with
  | .diocesanBishop => .valid
  | .diocesanAdministrator =>
      if req.seeVacancyDays ≥ canonicalYearDays && req.collegeOfConsultorsConsent then
        .valid
      else
        .invalid
  | .coadjutorBishop => .invalid
  | .interimAuxiliaryOrConsultors => .invalid

/-- Under c. 272, a Diocesan Administrator CANNOT validly grant excardination, incardination,
or permission to move before the episcopal see has been vacant for one full year—even with
the consent of the College of Consultors. -/
theorem canon272_administrator_barred_before_one_year (req : IncardinationGrantRequest)
    (hadmin : req.actor = .diocesanAdministrator)
    (hlt : req.seeVacancyDays < canonicalYearDays) :
    evaluateIncardinationGrant req = .invalid := by
  have hnotge : ¬ (req.seeVacancyDays ≥ canonicalYearDays) := by omega
  simp [evaluateIncardinationGrant, hadmin, hnotge]

/-- Under c. 272, a Diocesan Administrator CANNOT validly grant excardination, incardination,
or permission to move without the consent of the College of Consultors—even after a full
year of vacancy. -/
theorem canon272_administrator_requires_consultors_consent (req : IncardinationGrantRequest)
    (hadmin : req.actor = .diocesanAdministrator)
    (hnoconsent : req.collegeOfConsultorsConsent = false) :
    evaluateIncardinationGrant req = .invalid := by
  simp [evaluateIncardinationGrant, hadmin, hnoconsent]

/-- Under c. 272, once the episcopal see has been vacant for at least one year AND the
College of Consultors consents, the Diocesan Administrator validly grants the act. -/
theorem canon272_administrator_valid_after_year_with_consent (req : IncardinationGrantRequest)
    (hadmin : req.actor = .diocesanAdministrator)
    (hge : req.seeVacancyDays ≥ canonicalYearDays)
    (hconsent : req.collegeOfConsultorsConsent = true) :
    evaluateIncardinationGrant req = .valid := by
  simp [evaluateIncardinationGrant, hadmin, hge, hconsent]

/-- A Diocesan Bishop always holds ordinary competence to grant incardination/excardination
in his diocese (cc. 267 §1, 381 §1). -/
theorem canon272_diocesan_bishop_always_competent (req : IncardinationGrantRequest)
    (hbishop : req.actor = .diocesanBishop) :
    evaluateIncardinationGrant req = .valid := by
  simp [evaluateIncardinationGrant, hbishop]

/-- Interim governors prior to election of a Diocesan Administrator (c. 419) cannot grant
incardination or excardination (c. 272). -/
theorem canon272_interim_governance_barred (req : IncardinationGrantRequest)
    (hinterim : req.actor = .interimAuxiliaryOrConsultors) :
    evaluateIncardinationGrant req = .invalid := by
  simp [evaluateIncardinationGrant, hinterim]

/-! ### Loss of the Clerical State & Celibacy Dispensation (cc. 290–293) -/

/-- Gravity of cause presented for a rescript of the Apostolic See granting loss of the
clerical state (c. 290 n. 3°): deacons require grave causes; presbyters require most grave
causes. -/
inductive RescriptCause where
  | none
  | ordinary
  | grave
  | mostGrave
  deriving DecidableEq, Repr, BEq

/-- Evaluates whether `cause` meets the threshold of c. 290 n. 3° for a cleric's order. -/
def RescriptCause.sufficientFor (order : ClericalState) (cause : RescriptCause) : Bool :=
  match order, cause with
  | .deacon, .grave => true
  | .deacon, .mostGrave => true
  | .priest, .mostGrave => true
  | .bishop, .mostGrave => true
  | _, _ => false

/-- Modes by which loss of the clerical state may be sought or effected (c. 290 nn. 1°–3°),
together with non-canonical attempts to prove exclusivity of the three canonical modes. -/
inductive ClericalLossMode where
  /-- c. 290 n. 1°: Judicial sentence or administrative decree declaring ordination invalid. -/
  | declarationOfInvalidOrdination
  /-- c. 290 n. 2°: Penalty of dismissal legitimately imposed. -/
  | penaltyOfDismissal
  /-- c. 290 n. 3°: Rescript of the Apostolic See with required gravity of cause. -/
  | apostolicSeeRescript (cause : RescriptCause)
  /-- Non-canonical attempt (e.g., unilateral resignation or local decree without penalty). -/
  | unilateralOrLocalAttempt
  deriving DecidableEq, Repr, BEq

/-- Applies a purported loss-of-clerical-state event under cc. 290–291.
- Under **c. 290**, sacred ordination once validly received (`validlyOrdained = true`)
  NEVER becomes invalid under ANY mode.
- Under **c. 290 n. 1°**, a declaration of invalidity applies only when ordination was
  actually invalid (`validlyOrdained = false`), removing both clerical state and the
  clerical obligation of celibacy (c. 291 opening proviso: *"Apart from the case mentioned
  in can. 290, n. 1"*).
- Under **c. 290 nn. 2°–3°**, the cleric loses the clerical state and incardination, while
  sacred ordination remains indelible (`validlyOrdained` unchanged) and the obligation of
  celibacy remains intact (`boundByCelibacy` unchanged, c. 291). -/
def applyClericalLoss (c : ClericRecord) (mode : ClericalLossMode) : ClericRecord :=
  match mode with
  | .declarationOfInvalidOrdination =>
      if !c.validlyOrdained then
        { c with
          inClericalState := false
          incardinatedIn := none
          boundByCelibacy := false }
      else
        -- Validly received sacred ordination can NEVER become invalid (c. 290).
        c
  | .penaltyOfDismissal =>
      if c.inClericalState then
        { c with
          inClericalState := false
          incardinatedIn := none }
      else
        c
  | .apostolicSeeRescript cause =>
      if c.inClericalState && cause.sufficientFor c.person.clericalState then
        { c with
          inClericalState := false
          incardinatedIn := none }
      else
        c
  | .unilateralOrLocalAttempt => c

/-- **Canon 290 (Indelibility of Sacred Ordination)**: Once validly received, sacred
ordination NEVER becomes invalid under any canonical or non-canonical mode of losing the
clerical state. -/
theorem canon290_valid_ordination_never_invalidated (c : ClericRecord)
    (hvalid : c.validlyOrdained = true) (mode : ClericalLossMode) :
    (applyClericalLoss c mode).validlyOrdained = true := by
  cases mode with
  | declarationOfInvalidOrdination => simp [applyClericalLoss, hvalid]
  | penaltyOfDismissal =>
      simp only [applyClericalLoss]
      split <;> simp [hvalid]
  | apostolicSeeRescript cause =>
      simp only [applyClericalLoss]
      split <;> simp [hvalid]
  | unilateralOrLocalAttempt => simp [applyClericalLoss, hvalid]

/-- Penal dismissal removes the clerical state yet leaves valid sacred ordination intact (c. 290). -/
theorem canon290_valid_ordination_survives_dismissal (c : ClericRecord)
    (hvalid : c.validlyOrdained = true) (hcleric : c.inClericalState = true) :
    (applyClericalLoss c .penaltyOfDismissal).inClericalState = false ∧
    (applyClericalLoss c .penaltyOfDismissal).validlyOrdained = true := by
  simp [applyClericalLoss, hvalid, hcleric]

/-- An Apostolic See rescript with sufficient cause removes the clerical state yet leaves
valid sacred ordination intact (c. 290 n. 3°). -/
theorem canon290_valid_ordination_survives_rescript (c : ClericRecord) (cause : RescriptCause)
    (hvalid : c.validlyOrdained = true)
    (hcleric : c.inClericalState = true)
    (hcause : cause.sufficientFor c.person.clericalState = true) :
    (applyClericalLoss c (.apostolicSeeRescript cause)).inClericalState = false ∧
    (applyClericalLoss c (.apostolicSeeRescript cause)).validlyOrdained = true := by
  simp [applyClericalLoss, hvalid, hcleric, hcause]

/-- Unilateral self-laicization or a non-penal local decree cannot remove the clerical state (c. 290). -/
theorem canon290_unilateral_attempt_ineffective (c : ClericRecord) :
    applyClericalLoss c .unilateralOrLocalAttempt = c := rfl

/-- Under c. 290 n. 3°, a grave cause suffices for a deacon to obtain a rescript of the
Apostolic See, whereas a presbyter requires a *most grave* cause. -/
theorem canon290_deacon_grave_cause_suffices :
    RescriptCause.grave.sufficientFor .deacon = true := rfl

theorem canon290_presbyter_grave_cause_insufficient :
    RescriptCause.grave.sufficientFor .priest = false := rfl

theorem canon290_presbyter_most_grave_cause_suffices :
    RescriptCause.mostGrave.sufficientFor .priest = true := rfl

/-- Under c. 290 n. 1° and the opening proviso of c. 291, a declaration of invalid ordination
for an invalidly ordained person removes both clerical state and the clerical obligation of
celibacy. -/
theorem canon290_invalid_ordination_declaration_removes_state_and_celibacy (c : ClericRecord)
    (hinv : c.validlyOrdained = false) :
    (applyClericalLoss c .declarationOfInvalidOrdination).inClericalState = false ∧
    (applyClericalLoss c .declarationOfInvalidOrdination).boundByCelibacy = false := by
  simp [applyClericalLoss, hinv]

/-- Authority purporting to dispense a cleric from the obligation of celibacy (c. 291). -/
inductive CelibacyDispensationAuthority where
  | romanPontiff
  | romanCuriaWithoutPapalGrant
  | diocesanBishop
  | localOrdinary
  | religiousSuperior
  deriving DecidableEq, Repr, BEq

/-- Under c. 291, ONLY the Roman Pontiff can grant a dispensation from clerical celibacy. -/
def canDispenseCelibacy (auth : CelibacyDispensationAuthority) : Bool :=
  match auth with
  | .romanPontiff => true
  | _ => false

/-- Applies an attempted dispensation from clerical celibacy under c. 291. -/
def applyCelibacyDispensation (c : ClericRecord) (auth : CelibacyDispensationAuthority) :
    ClericRecord :=
  if canDispenseCelibacy auth then
    { c with
      boundByCelibacy := false
      hasPapalCelibacyDispensation := true }
  else
    c

/-- **Canon 291**: Loss of the clerical state by penal dismissal (c. 290 n. 2°) does NOT
carry a dispensation from the obligation of celibacy. -/
theorem canon291_dismissal_does_not_dispense_celibacy (c : ClericRecord)
    (hcel : c.boundByCelibacy = true) :
    (applyClericalLoss c .penaltyOfDismissal).boundByCelibacy = true := by
  simp only [applyClericalLoss]
  split <;> simp [hcel]

/-- **Canon 291**: Loss of the clerical state by rescript of the Apostolic See (c. 290 n. 3°)
does NOT itself carry a dispensation from celibacy. -/
theorem canon291_rescript_does_not_dispense_celibacy (c : ClericRecord) (cause : RescriptCause)
    (hcel : c.boundByCelibacy = true) :
    (applyClericalLoss c (.apostolicSeeRescript cause)).boundByCelibacy = true := by
  simp only [applyClericalLoss]
  split <;> simp [hcel]

/-- **Canon 291 (Papal Exclusivity)**: Dispensation from clerical celibacy is granted
solely by the Roman Pontiff. -/
theorem canon291_only_roman_pontiff_dispenses_celibacy (auth : CelibacyDispensationAuthority) :
    canDispenseCelibacy auth = true ↔ auth = .romanPontiff := by
  cases auth <;> simp [canDispenseCelibacy]

/-- Any non-papal attempt to dispense from clerical celibacy leaves the obligation intact (c. 291). -/
theorem canon291_non_papal_dispensation_ineffective (c : ClericRecord)
    (auth : CelibacyDispensationAuthority)
    (hnotpope : auth ≠ .romanPontiff)
    (hcel : c.boundByCelibacy = true) :
    (applyCelibacyDispensation c auth).boundByCelibacy = true := by
  have hfalse : canDispenseCelibacy auth = false := by
    cases auth with
    | romanPontiff => exact absurd rfl hnotpope
    | _ => rfl
  simp [applyCelibacyDispensation, hfalse, hcel]

/-- A dispensation granted personally by the Roman Pontiff frees from celibacy (c. 291). -/
theorem canon291_papal_dispensation_frees_celibacy (c : ClericRecord) :
    (applyCelibacyDispensation c .romanPontiff).boundByCelibacy = false ∧
    (applyCelibacyDispensation c .romanPontiff).hasPapalCelibacyDispensation = true := by
  simp [applyCelibacyDispensation, canDispenseCelibacy]

/-- Loss of the clerical state never leaves the person in an acephalous clerical state (cc. 265, 290). -/
theorem canon290_loss_preserves_no_acephalous (c : ClericRecord) (mode : ClericalLossMode)
    (hsat : c.satisfiesIncardination = true) :
    (applyClericalLoss c mode).satisfiesIncardination = true := by
  cases mode with
  | declarationOfInvalidOrdination =>
      simp only [applyClericalLoss]
      split
      · simp [ClericRecord.satisfiesIncardination]
      · exact hsat
  | penaltyOfDismissal =>
      simp only [applyClericalLoss]
      split
      · simp [ClericRecord.satisfiesIncardination]
      · exact hsat
  | apostolicSeeRescript cause =>
      simp only [applyClericalLoss]
      split
      · simp [ClericRecord.satisfiesIncardination]
      · exact hsat
  | unilateralOrLocalAttempt => exact hsat

/-- Kind of exercise of the power of order by a cleric who has lost the clerical state
(cc. 290, 292, 900 §1, 966 §1, 976). -/
inductive OrderExerciseKind where
  /-- Sacramental absolution, which requires a faculty for validity outside danger of death
  (c. 966 §1) but is supplied by law itself in danger of death (c. 976). -/
  | sacramentalAbsolution
  /-- Acts resting on the indelible power of order alone without jurisdiction (e.g., confecting
  the Eucharist under c. 900 §1), which remain valid by c. 290 yet gravely illicit by c. 292. -/
  | powerOfOrderAlone
  deriving DecidableEq, Repr, BEq

/-- Evaluates exercise of the power of order by a cleric under cc. 290 and 292 (aligned with
Book IV cc. 900 §1, 966 §1, 976).
- Outside the clerical state (`inClericalState = false`), exercise of the power of order is
  strictly prohibited (illicit, c. 292), EXCEPT for sacramental absolution in danger of death
  by a validly ordained priest or bishop, which is both valid and licit (c. 292 *firmo
  praescripto can. 976*).
- For sacramental absolution outside danger of death, lack of faculty renders the act
  invalid and illicit (c. 966 §1).
- For acts resting on the indelible power of order alone (e.g., Mass, c. 900 §1), a validly
  ordained priest/bishop acts VALIDLY (c. 290) yet gravely ILLICITLY (c. 292). -/
def canLaicizedClericExerciseOrder (c : ClericRecord) (kind : OrderExerciseKind)
    (penitentInDangerOfDeath : Bool) : ActOutcome :=
  if c.inClericalState then
    if c.validlyOrdained && c.person.isPriestOrBishop then
      ActOutcome.validLicit
    else
      ActOutcome.invalidIllicit
  else if !c.validlyOrdained || !c.person.isPriestOrBishop then
    ActOutcome.invalidIllicit
  else
    match kind with
    | .sacramentalAbsolution =>
        if penitentInDangerOfDeath then ActOutcome.validLicit else ActOutcome.invalidIllicit
    | .powerOfOrderAlone => ActOutcome.validIllicit

/-- Outside danger of death, a cleric who has lost the clerical state is strictly prohibited
(illicit) from exercising the power of order (c. 292). -/
theorem canon292_laicized_prohibited_outside_danger_of_death (c : ClericRecord)
    (hlaic : c.inClericalState = false) (kind : OrderExerciseKind) :
    (canLaicizedClericExerciseOrder c kind false).liceity = .illicit := by
  unfold canLaicizedClericExerciseOrder
  simp only [hlaic, Bool.false_eq_true, ↓reduceIte]
  split
  · rfl
  · cases kind <;> rfl

/-- Outside danger of death, sacramental absolution attempted by a laicized priest is invalid
and illicit for lack of faculties (cc. 292, 966 §1). -/
theorem canon292_laicized_absolution_invalid_outside_danger_of_death (c : ClericRecord)
    (hlaic : c.inClericalState = false) :
    canLaicizedClericExerciseOrder c .sacramentalAbsolution false = ActOutcome.invalidIllicit := by
  unfold canLaicizedClericExerciseOrder
  simp only [hlaic, Bool.false_eq_true, ↓reduceIte]
  split <;> rfl

/-- Even after losing the clerical state, a validly ordained priest or bishop validly and
licitly absolves a penitent in danger of death (c. 292 *"firmo praescripto can. 976"*). -/
theorem canon292_laicized_priest_absolves_in_danger_of_death (c : ClericRecord)
    (hlaic : c.inClericalState = false)
    (hvalid : c.validlyOrdained = true)
    (hpriest : c.person.isPriestOrBishop = true) :
    canLaicizedClericExerciseOrder c .sacramentalAbsolution true = ActOutcome.validLicit := by
  simp [canLaicizedClericExerciseOrder, hlaic, hvalid, hpriest]

/-- Interplay of cc. 290 and 292 (cf. c. 900 §1): because sacred ordination once validly
received NEVER becomes invalid, an act resting solely on the power of order performed by a
validly ordained laicized priest is VALID yet gravely ILLICIT. -/
theorem canon290_292_laicized_priest_order_alone_valid_yet_illicit (c : ClericRecord)
    (hlaic : c.inClericalState = false)
    (hvalid : c.validlyOrdained = true)
    (hpriest : c.person.isPriestOrBishop = true) (dod : Bool) :
    canLaicizedClericExerciseOrder c .powerOfOrderAlone dod = ActOutcome.validIllicit := by
  simp [canLaicizedClericExerciseOrder, hlaic, hvalid, hpriest]

/-- Under c. 293, a cleric who loses the clerical state cannot be enrolled among clerics
again except through a rescript of the Apostolic See. -/
def canReadmitToClericalState (auth : AuthorityLevel) : Bool :=
  auth == .apostolicSee

theorem canon293_readmission_only_by_apostolic_see (auth : AuthorityLevel) :
    canReadmitToClericalState auth = true ↔ auth = .apostolicSee := by
  cases auth <;> decide

/-! ## Section 2: Supreme Authority of the Church (cc. 330–341) -/

/-- The six canonical attributes of the Roman Pontiff's office under c. 331. -/
structure PapalPowerProfile where
  supreme : Bool
  full : Bool
  immediate : Bool
  universal : Bool
  ordinary : Bool
  alwaysFreelyExercisable : Bool
  deriving DecidableEq, Repr, BEq

/-- The office of the Roman Pontiff as defined by c. 331. -/
def romanPontiffPower : PapalPowerProfile :=
  { supreme := true
    full := true
    immediate := true
    universal := true
    ordinary := true
    alwaysFreelyExercisable := true }

/-- Under c. 331, the Roman Pontiff possesses supreme, full, immediate, universal ordinary
power in the Church, which he is always able to exercise freely. -/
theorem canon331_papal_power_complete :
    romanPontiffPower.supreme = true ∧
    romanPontiffPower.full = true ∧
    romanPontiffPower.immediate = true ∧
    romanPontiffPower.universal = true ∧
    romanPontiffPower.ordinary = true ∧
    romanPontiffPower.alwaysFreelyExercisable = true := by
  simp [romanPontiffPower]

/-- Acquisition of the supreme pontificate under c. 332 §1: legitimate election,
acceptance by the elect, and episcopal consecration (if not already a bishop). -/
structure PapalElectionAcceptance where
  elect : Person
  legitimatelyElected : Bool
  acceptedElection : Bool
  deriving DecidableEq, Repr, BEq

/-- Under c. 332 §1, the Roman Pontiff obtains full and supreme power by his acceptance
of legitimate election together with episcopal consecration. -/
def obtainsSupremePontificalPower (e : PapalElectionAcceptance) : Bool :=
  e.legitimatelyElected && e.acceptedElection && e.elect.isBishop

/-- A legitimately elected bishop obtains supreme power from the moment of acceptance (c. 332 §1). -/
theorem canon332_1_elected_bishop_obtains_power_on_acceptance (e : PapalElectionAcceptance)
    (helec : e.legitimatelyElected = true)
    (hacc : e.acceptedElection = true)
    (hbishop : e.elect.isBishop = true) :
    obtainsSupremePontificalPower e = true := by
  simp [obtainsSupremePontificalPower, helec, hacc, hbishop]

/-- A person elected Pope who lacks episcopal character does NOT yet possess full and
supreme power until episcopally consecrated (c. 332 §1). -/
theorem canon332_1_non_bishop_requires_consecration (e : PapalElectionAcceptance)
    (hnotb : e.elect.isBishop = false) :
    obtainsSupremePontificalPower e = false := by
  simp [obtainsSupremePontificalPower, hnotb]

/-- Resignation of the Roman Pontiff under c. 332 §2. -/
structure PapalResignation where
  /-- Resignation is made freely (*libere fiat*; required for validity). -/
  madeFreely : Bool
  /-- Resignation is properly manifested (*rite manifestetur*; required for validity). -/
  properlyManifested : Bool
  /-- Whether anyone accepts the resignation (legally irrelevant for validity under c. 332 §2). -/
  acceptedByAnyone : Bool
  deriving DecidableEq, Repr, BEq

/-- Evaluates validity of a papal resignation under c. 332 §2: it is required for validity
that the resignation be made freely and properly manifested, NOT that it be accepted by
anyone. -/
def evaluatePapalResignation (r : PapalResignation) : Validity :=
  if r.madeFreely && r.properlyManifested then .valid else .invalid

/-- **Canon 332 §2**: A papal resignation made freely and properly manifested is VALID
even when NOT accepted by anyone. -/
theorem canon332_2_unaccepted_resignation_valid :
    evaluatePapalResignation ⟨true, true, false⟩ = .valid := rfl

/-- **Canon 332 §2**: Validity of a papal resignation is completely independent of whether
anyone accepts it. -/
theorem canon332_2_resignation_independent_of_acceptance (f m : Bool) :
    evaluatePapalResignation ⟨f, m, true⟩ = evaluatePapalResignation ⟨f, m, false⟩ := rfl

/-- **Canon 332 §2**: A coerced (non-free) papal resignation is INVALID even if manifested
and accepted. -/
theorem canon332_2_coerced_resignation_invalid (r : PapalResignation)
    (hnotfree : r.madeFreely = false) :
    evaluatePapalResignation r = .invalid := by
  simp [evaluatePapalResignation, hnotfree]

/-- **Canon 332 §2**: A papal resignation that is not properly manifested is INVALID. -/
theorem canon332_2_unmanifested_resignation_invalid (r : PapalResignation)
    (hnotman : r.properlyManifested = false) :
    evaluatePapalResignation r = .invalid := by
  simp [evaluatePapalResignation, hnotman]

/-- Exact validity biconditional for papal resignation (c. 332 §2). -/
theorem canon332_2_resignation_valid_iff (r : PapalResignation) :
    evaluatePapalResignation r = .valid ↔
    r.madeFreely = true ∧ r.properlyManifested = true := by
  cases r with
  | mk f m a => cases f <;> cases m <;> simp [evaluatePapalResignation]

/-- Kind of ecclesiastical act against which appeal or recourse may be attempted. -/
inductive EcclesiasticalActKind where
  | judicialSentence
  | administrativeDecree
  | legislativeAct
  deriving DecidableEq, Repr, BEq

/-- Procedural remedy attempted against an ecclesiastical act (c. 333 §3). -/
inductive ChallengeRemedy where
  | appeal
  | hierarchicalRecourse
  deriving DecidableEq, Repr, BEq

/-- Authority issuing an ecclesiastical sentence, decree, or act. -/
inductive IssuingAuthority where
  | romanPontiff
  | ecumenicalCouncilConfirmedByPope
  | diocesanBishop
  | metropolitan
  | diocesanTribunal
  | pastor
  deriving DecidableEq, Repr, BEq

/-- Evaluates whether an appeal or hierarchical recourse is canonically admissible against
an act of `issuer` (c. 333 §3; aligned with Book VII cc. 1404, 1629 n. 1°, 1732).
Neither appeal nor recourse is permitted against a sentence or decree of the Roman Pontiff
(or of an Ecumenical Council confirmed by him). -/
def isAppealOrRecourseAdmissible (issuer : IssuingAuthority)
    (_act : EcclesiasticalActKind) (_remedy : ChallengeRemedy) : Bool :=
  match issuer with
  | .romanPontiff => false
  | .ecumenicalCouncilConfirmedByPope => false
  | .diocesanBishop => true
  | .metropolitan => true
  | .diocesanTribunal => true
  | .pastor => true

/-- **Canon 333 §3**: NO appeal or recourse whatsoever is permitted against any sentence,
decree, or act of the Roman Pontiff (*Prima Sedes a nemine iudicatur*, c. 1404). -/
theorem canon333_3_no_appeal_or_recourse_against_pope
    (act : EcclesiasticalActKind) (remedy : ChallengeRemedy) :
    isAppealOrRecourseAdmissible .romanPontiff act remedy = false := rfl

theorem canon333_3_no_appeal_against_papal_sentence :
    isAppealOrRecourseAdmissible .romanPontiff .judicialSentence .appeal = false := rfl

theorem canon333_3_no_recourse_against_papal_decree :
    isAppealOrRecourseAdmissible .romanPontiff .administrativeDecree .hierarchicalRecourse = false :=
  rfl

/-- Confirmed decrees of an Ecumenical Council share supreme authority and admit neither
appeal nor hierarchical recourse (cc. 333 §3, 341 §1, 1629 n. 1°, 1732). -/
theorem canon333_3_confirmed_council_decree_unappealable
    (act : EcclesiasticalActKind) (remedy : ChallengeRemedy) :
    isAppealOrRecourseAdmissible .ecumenicalCouncilConfirmedByPope act remedy = false := rfl

/-! ### College of Bishops & Ecumenical Council (cc. 336–341) -/

/-- Under c. 336, the College of Bishops, whose head is the Supreme Pontiff and whose
members are bishops in hierarchical communion with head and members, is the subject of
supreme and full power over the universal Church ONLY together with its head and NEVER
without its head. -/
def collegeHasSupremePower (togetherWithRomanPontiff : Bool) (membersInCommunion : Bool) : Bool :=
  togetherWithRomanPontiff && membersInCommunion

theorem canon336_college_never_supreme_without_head (membersInCommunion : Bool) :
    collegeHasSupremePower false membersInCommunion = false := rfl

/-- Decree adopted by an Ecumenical Council (cc. 340, 341 §1). -/
structure EcumenicalCouncilDecree where
  /-- Approved by the Council Fathers (c. 341 §1). -/
  approvedByCouncilFathers : Bool
  /-- Approved by the Roman Pontiff together with the Council Fathers (c. 341 §1). -/
  approvedByRomanPontiff : Bool
  /-- Confirmed by the Roman Pontiff (c. 341 §1). -/
  confirmedByRomanPontiff : Bool
  /-- Promulgated at the order of the Roman Pontiff (c. 341 §1). -/
  promulgatedAtPapalOrder : Bool
  /-- Whether the Apostolic See fell vacant during the council before continuation by the
  new Pontiff; under c. 340 the council is interrupted *ipso iure*. -/
  apostolicSeeVacantDuringSession : Bool := false
  deriving DecidableEq, Repr, BEq

/-- Evaluates whether an Ecumenical Council decree has obligatory force (cc. 340, 341 §1). -/
def EcumenicalCouncilDecree.hasObligatoryForce (d : EcumenicalCouncilDecree) : Bool :=
  !d.apostolicSeeVacantDuringSession &&
  d.approvedByCouncilFathers &&
  d.approvedByRomanPontiff &&
  d.confirmedByRomanPontiff &&
  d.promulgatedAtPapalOrder

/-- **Canon 341 §1**: An Ecumenical Council decree has NO obligatory force without papal
confirmation. -/
theorem canon341_1_requires_papal_confirmation (d : EcumenicalCouncilDecree)
    (hno : d.confirmedByRomanPontiff = false) :
    d.hasObligatoryForce = false := by
  simp [EcumenicalCouncilDecree.hasObligatoryForce, hno]

/-- **Canon 341 §1**: An Ecumenical Council decree has NO obligatory force without approval
by the Roman Pontiff together with the Council Fathers. -/
theorem canon341_1_requires_papal_approval (d : EcumenicalCouncilDecree)
    (hno : d.approvedByRomanPontiff = false) :
    d.hasObligatoryForce = false := by
  simp [EcumenicalCouncilDecree.hasObligatoryForce, hno]

/-- **Canon 341 §1**: An Ecumenical Council decree requires approval of the Council Fathers. -/
theorem canon341_1_requires_council_fathers_approval (d : EcumenicalCouncilDecree)
    (hno : d.approvedByCouncilFathers = false) :
    d.hasObligatoryForce = false := by
  simp [EcumenicalCouncilDecree.hasObligatoryForce, hno]

/-- **Canon 341 §1**: An Ecumenical Council decree has NO obligatory force unless promulgated
at the order of the Roman Pontiff. -/
theorem canon341_1_requires_papal_promulgation (d : EcumenicalCouncilDecree)
    (hno : d.promulgatedAtPapalOrder = false) :
    d.hasObligatoryForce = false := by
  simp [EcumenicalCouncilDecree.hasObligatoryForce, hno]

/-- **Canon 340**: If the Apostolic See becomes vacant during the celebration of a council,
the council is interrupted *ipso iure*, so decrees voted during vacancy lack binding force. -/
theorem canon340_council_interrupted_on_papal_vacancy (d : EcumenicalCouncilDecree)
    (hvac : d.apostolicSeeVacantDuringSession = true) :
    d.hasObligatoryForce = false := by
  simp [EcumenicalCouncilDecree.hasObligatoryForce, hvac]

/-- Exact biconditional for binding force of an Ecumenical Council decree (cc. 340, 341 §1). -/
theorem canon341_1_binding_iff (d : EcumenicalCouncilDecree) :
    d.hasObligatoryForce = true ↔
    d.apostolicSeeVacantDuringSession = false ∧
    d.approvedByCouncilFathers = true ∧
    d.approvedByRomanPontiff = true ∧
    d.confirmedByRomanPontiff = true ∧
    d.promulgatedAtPapalOrder = true := by
  unfold EcumenicalCouncilDecree.hasObligatoryForce
  cases d.apostolicSeeVacantDuringSession <;>
    cases d.approvedByCouncilFathers <;>
    cases d.approvedByRomanPontiff <;>
    cases d.confirmedByRomanPontiff <;>
    cases d.promulgatedAtPapalOrder <;> decide

/-- Decree issued by the College of Bishops in a truly collegial action outside an
Ecumenical Council (c. 341 §2). -/
structure ExtraConciliarCollegialDecree where
  initiatedOrFreelyAcceptedByPope : Bool
  trulyCollegialAction : Bool
  confirmedByRomanPontiff : Bool
  promulgatedAtPapalOrder : Bool
  deriving DecidableEq, Repr, BEq

/-- Under c. 341 §2, extra-conciliar collegial decrees require papal initiation/acceptance,
papal confirmation, and papal promulgation to have obligatory force. -/
def ExtraConciliarCollegialDecree.hasObligatoryForce
    (d : ExtraConciliarCollegialDecree) : Bool :=
  d.initiatedOrFreelyAcceptedByPope &&
  d.trulyCollegialAction &&
  d.confirmedByRomanPontiff &&
  d.promulgatedAtPapalOrder

theorem canon341_2_extra_conciliar_requires_confirmation_and_promulgation
    (d : ExtraConciliarCollegialDecree)
    (h : d.hasObligatoryForce = true) :
    d.confirmedByRomanPontiff = true ∧ d.promulgatedAtPapalOrder = true := by
  simp only [ExtraConciliarCollegialDecree.hasObligatoryForce, Bool.and_eq_true] at h
  exact ⟨h.1.2, h.2⟩

/-! ## Section 3: Particular Churches, Bishops, Impeded See & Vacant See (cc. 368–430) -/

/-- Episcopal offices within a particular church (cc. 381, 403). -/
inductive EpiscopalOffice where
  /-- Diocesan Bishop (c. 381 §1): ordinary, proper, and immediate power. -/
  | diocesanBishop
  /-- Coadjutor Bishop (c. 403 §3): possesses the right of succession. -/
  | coadjutorBishop
  /-- Auxiliary Bishop (c. 403 §§1–2): does NOT possess the right of succession. -/
  | auxiliaryBishop
  deriving DecidableEq, Repr, BEq

namespace EpiscopalOffice

/-- Returns `true` iff the episcopal office carries the right of succession to the see
(c. 403 §§1, 3). -/
def hasRightOfSuccession : EpiscopalOffice → Bool
  | .coadjutorBishop => true
  | .diocesanBishop => false
  | .auxiliaryBishop => false

/-- Returns `true` iff the office confers ordinary, proper, and immediate power over the
particular church (c. 381 §1). -/
def hasOrdinaryProperImmediatePower : EpiscopalOffice → Bool
  | .diocesanBishop => true
  | .coadjutorBishop => false
  | .auxiliaryBishop => false

end EpiscopalOffice

theorem canon381_diocesan_bishop_power :
    EpiscopalOffice.diocesanBishop.hasOrdinaryProperImmediatePower = true := rfl

theorem canon403_coadjutor_has_right_of_succession :
    EpiscopalOffice.coadjutorBishop.hasRightOfSuccession = true := rfl

theorem canon403_auxiliary_lacks_right_of_succession :
    EpiscopalOffice.auxiliaryBishop.hasRightOfSuccession = false := rfl

/-! ### Impeded See (*Sede Impedita*, cc. 412–415) -/

/-- Canonical causes rendering an episcopal see impeded under c. 412. -/
inductive ImpedimentCause where
  | captivity
  | banishment
  | exile
  | incapacity
  deriving DecidableEq, Repr, BEq

/-- Under c. 412, an episcopal see is impeded if by captivity, banishment, exile, or
incapacity the diocesan bishop is clearly prevented from fulfilling his pastoral function
so that he cannot communicate with those in his diocese even by letter. -/
def isSeeImpeded (cause : Option ImpedimentCause)
    (cannotCommunicateEvenByLetter : Bool) : Bool :=
  cause.isSome && cannotCommunicateEvenByLetter

theorem canon412_impeded_requires_no_letter_communication (cause : Option ImpedimentCause) :
    isSeeImpeded cause false = false := by
  simp [isSeeImpeded]

/-- State of an impeded diocese for determining interim governance (cc. 413, 415). -/
structure ImpededSeeState where
  /-- Under c. 415, if an ecclesiastical penalty prevents the diocesan bishop from exercising
  his function, immediate recourse must be made to the Holy See. -/
  impededByPenalty : Bool := false
  /-- Whether the Holy See has provided otherwise (c. 413 §1). -/
  holySeeProvidedOtherwise : Bool := false
  /-- Whether an unimpeded coadjutor bishop is present (c. 413 §1). -/
  hasUnimpededCoadjutor : Bool := false
  /-- Whether the diocesan bishop's c. 413 §1 succession list names an available person. -/
  hasAvailablePersonOnList : Bool := false
  deriving DecidableEq, Repr, BEq

/-- Resulting interim governor of an impeded see (cc. 413, 415). -/
inductive ImpededSeeGovernor where
  /-- c. 415: Metropolitan (or senior suffragan) has immediate recourse to the Holy See. -/
  | holySeeViaMetropolitanRecourse
  /-- c. 413 §1: Special provision made by the Holy See. -/
  | holySeeProvision
  /-- c. 413 §1: Coadjutor bishop governs the diocese. -/
  | coadjutorBishop
  /-- c. 413 §1: Auxiliary, vicar general, episcopal vicar, or priest on the bishop's list. -/
  | nextOnEpiscopalList
  /-- c. 413 §2: Priest elected by the College of Consultors when no list is available. -/
  | priestElectedByConsultors
  deriving DecidableEq, Repr, BEq

/-- Evaluates the governance order of an impeded see under cc. 413 §§1–2 and 415. -/
def impededSeeGovernor (s : ImpededSeeState) : ImpededSeeGovernor :=
  if s.impededByPenalty then
    .holySeeViaMetropolitanRecourse
  else if s.holySeeProvidedOtherwise then
    .holySeeProvision
  else if s.hasUnimpededCoadjutor then
    .coadjutorBishop
  else if s.hasAvailablePersonOnList then
    .nextOnEpiscopalList
  else
    .priestElectedByConsultors

/-- Under c. 415, a penal impediment requires immediate recourse to the Holy See,
taking precedence over normal c. 413 succession. -/
theorem canon415_penal_impediment_recourse_to_holy_see (s : ImpededSeeState)
    (hpen : s.impededByPenalty = true) :
    impededSeeGovernor s = .holySeeViaMetropolitanRecourse := by
  simp [impededSeeGovernor, hpen]

/-- Under c. 413 §1, absent penal impediment or special Holy See provision, an unimpeded
coadjutor bishop governs an impeded see. -/
theorem canon413_1_impeded_coadjutor_priority (s : ImpededSeeState)
    (hnopen : s.impededByPenalty = false)
    (hnohs : s.holySeeProvidedOtherwise = false)
    (hcoad : s.hasUnimpededCoadjutor = true) :
    impededSeeGovernor s = .coadjutorBishop := by
  simp [impededSeeGovernor, hnopen, hnohs, hcoad]

/-- Under c. 413 §2, if there is no unimpeded coadjutor and no available person on the
episcopal list (and no special Holy See provision or penal impediment), the College of
Consultors elects a priest to govern the impeded diocese. -/
theorem canon413_2_impeded_consultors_fallback (s : ImpededSeeState)
    (hnopen : s.impededByPenalty = false)
    (hnohs : s.holySeeProvidedOtherwise = false)
    (hnocoad : s.hasUnimpededCoadjutor = false)
    (hnolist : s.hasAvailablePersonOnList = false) :
    impededSeeGovernor s = .priestElectedByConsultors := by
  simp [impededSeeGovernor, hnopen, hnohs, hnocoad, hnolist]

/-! ### Vacant See (*Sede Vacante*, cc. 409, 416–430) -/

/-- The four canonical causes by which an episcopal see becomes vacant (c. 416). -/
inductive VacancyCause where
  | death
  | papalAcceptedResignation
  | transfer
  | notifiedPrivation
  deriving DecidableEq, Repr, BEq

/-- State of a vacant episcopal see for computing succession and governance
(cc. 409 §1, 419, 421 §§1–2). -/
structure VacantSeeState where
  /-- Cause of the vacancy (c. 416). -/
  cause : VacancyCause
  /-- Whether a coadjutor bishop who has legitimately taken possession is present (c. 409 §1). -/
  hasCoadjutorWithPossession : Bool := false
  /-- Whether the Holy See has provided otherwise (c. 419). -/
  holySeeProvidedOtherwise : Bool := false
  /-- Whether an auxiliary bishop is present for interim governance before election (c. 419). -/
  hasAuxiliaryBishop : Bool := false
  /-- Days elapsed since the College of Consultors received notice of the vacancy (c. 421 §1). -/
  daysSinceVacancyNotice : Nat := 0
  /-- Day on which the College of Consultors elected a valid Diocesan Administrator,
  if an election has taken place (must be `≤ 8` under c. 421 §1). -/
  consultorsElectionDay : Option Nat := none
  /-- Whether the person elected by the College of Consultors satisfies c. 425 §1 validity. -/
  electedAdminValid : Bool := false
  /-- Whether the metropolitan see itself is also vacant (c. 421 §2 fallback to senior suffragan). -/
  metropolitanSeeVacant : Bool := false
  deriving DecidableEq, Repr, BEq

/-- Resulting governance of a see after the diocesan bishop's office falls vacant
(cc. 409 §1, 419, 421 §§1–2). -/
inductive VacantSeeGovernor where
  /-- c. 409 §1: Coadjutor immediately becomes the new Diocesan Bishop (see is no longer vacant). -/
  | coadjutorBecomesDiocesanBishop
  /-- c. 419: Special provision by the Holy See. -/
  | holySeeProvision
  /-- c. 421 §1: Diocesan Administrator legitimately elected by the College of Consultors within 8 days. -/
  | diocesanAdministratorElectedByConsultors
  /-- c. 419: Senior auxiliary bishop governs temporarily while awaiting administrator election. -/
  | interimAuxiliaryBishop
  /-- c. 419: College of Consultors governs temporarily (no auxiliary) while awaiting election. -/
  | interimCollegeOfConsultors
  /-- c. 421 §2: Designation devolves to the Metropolitan after 8 days without valid election. -/
  | administratorDesignatedByMetropolitan
  /-- c. 421 §2: Designation devolves to the senior suffragan bishop when Metropolitan see is vacant. -/
  | administratorDesignatedBySeniorSuffragan
  deriving DecidableEq, Repr, BEq

/-- Computes whether the College of Consultors timely elected a valid Diocesan Administrator
within the 8-day window of c. 421 §1. -/
def hasTimelyValidAdminElection (s : VacantSeeState) : Bool :=
  match s.consultorsElectionDay with
  | some d => s.electedAdminValid && decide (d ≤ 8)
  | none => false

/-- Evaluates the canonical governance succession order for a vacant see
(cc. 409 §1, 419, 421 §§1–2). -/
def vacantSeeGovernor (s : VacantSeeState) : VacantSeeGovernor :=
  if s.hasCoadjutorWithPossession then
    .coadjutorBecomesDiocesanBishop
  else if s.holySeeProvidedOtherwise then
    .holySeeProvision
  else if hasTimelyValidAdminElection s then
    .diocesanAdministratorElectedByConsultors
  else if s.daysSinceVacancyNotice ≤ 8 then
    if s.hasAuxiliaryBishop then .interimAuxiliaryBishop else .interimCollegeOfConsultors
  else
    if s.metropolitanSeeVacant then
      .administratorDesignatedBySeniorSuffragan
    else
      .administratorDesignatedByMetropolitan

/-- **Canon 409 §1**: When the episcopal see falls vacant, a Coadjutor Bishop who has
legitimately taken possession IMMEDIATELY becomes the Diocesan Bishop of that see—no
Diocesan Administrator election occurs. -/
theorem canon409_1_coadjutor_immediately_succeeds (s : VacantSeeState)
    (hcoad : s.hasCoadjutorWithPossession = true) :
    vacantSeeGovernor s = .coadjutorBecomesDiocesanBishop := by
  simp [vacantSeeGovernor, hcoad]

/-- **Canon 403 §1**: An Auxiliary Bishop lacks the right of succession and NEVER
automatically becomes the Diocesan Bishop when the see falls vacant. -/
theorem canon403_auxiliary_never_automatically_succeeds (s : VacantSeeState)
    (hnocoad : s.hasCoadjutorWithPossession = false) :
    vacantSeeGovernor s ≠ .coadjutorBecomesDiocesanBishop := by
  unfold vacantSeeGovernor
  simp only [hnocoad, Bool.false_eq_true, ↓reduceIte]
  split
  · decide
  · split
    · decide
    · split
      · split <;> decide
      · split <;> decide

/-- Under c. 419, when no coadjutor or special Holy See provision exists and no timely
election has occurred yet within 8 days, governance devolves temporarily upon the
auxiliary bishop (senior in promotion). -/
theorem canon419_interim_auxiliary_within_eight_days (s : VacantSeeState)
    (hnocoad : s.hasCoadjutorWithPossession = false)
    (hnohs : s.holySeeProvidedOtherwise = false)
    (hnoelec : hasTimelyValidAdminElection s = false)
    (hdays : s.daysSinceVacancyNotice ≤ 8)
    (haux : s.hasAuxiliaryBishop = true) :
    vacantSeeGovernor s = .interimAuxiliaryBishop := by
  simp [vacantSeeGovernor, hnocoad, hnohs, hnoelec, hdays, haux]

/-- Under c. 419, without a coadjutor, auxiliary bishop, or special Holy See provision,
interim governance during the 8-day window devolves upon the College of Consultors. -/
theorem canon419_interim_consultors_without_auxiliary (s : VacantSeeState)
    (hnocoad : s.hasCoadjutorWithPossession = false)
    (hnohs : s.holySeeProvidedOtherwise = false)
    (hnoelec : hasTimelyValidAdminElection s = false)
    (hdays : s.daysSinceVacancyNotice ≤ 8)
    (hnoaux : s.hasAuxiliaryBishop = false) :
    vacantSeeGovernor s = .interimCollegeOfConsultors := by
  simp [vacantSeeGovernor, hnocoad, hnohs, hnoelec, hdays, hnoaux]

/-- **Canon 421 §1**: A valid Diocesan Administrator elected by the College of Consultors
within 8 days of notice governs the vacant diocese even after day 8 has passed. -/
theorem canon421_1_timely_election_establishes_administrator (s : VacantSeeState) (d : Nat)
    (hnocoad : s.hasCoadjutorWithPossession = false)
    (hnohs : s.holySeeProvidedOtherwise = false)
    (hday : s.consultorsElectionDay = some d)
    (hdle : d ≤ 8)
    (hval : s.electedAdminValid = true) :
    vacantSeeGovernor s = .diocesanAdministratorElectedByConsultors := by
  simp [vacantSeeGovernor, hasTimelyValidAdminElection, hnocoad, hnohs, hday, hdle, hval]

/-- **Canon 421 §2**: If more than 8 days elapse without legitimate election of a Diocesan
Administrator, designation devolves upon the Metropolitan (when the metropolitan see is
occupied). -/
theorem canon421_2_after_eight_days_devolves_to_metropolitan (s : VacantSeeState)
    (hnocoad : s.hasCoadjutorWithPossession = false)
    (hnohs : s.holySeeProvidedOtherwise = false)
    (hnoelec : hasTimelyValidAdminElection s = false)
    (hgt : s.daysSinceVacancyNotice > 8)
    (hmetocc : s.metropolitanSeeVacant = false) :
    vacantSeeGovernor s = .administratorDesignatedByMetropolitan := by
  have hnotle : ¬ (s.daysSinceVacancyNotice ≤ 8) := by omega
  simp [vacantSeeGovernor, hnocoad, hnohs, hnoelec, hnotle, hmetocc]

/-- **Canon 421 §2**: If the metropolitan see itself is also vacant after 8 days without
election, designation devolves upon the suffragan bishop senior in promotion. -/
theorem canon421_2_metropolitan_vacant_devolves_to_senior_suffragan (s : VacantSeeState)
    (hnocoad : s.hasCoadjutorWithPossession = false)
    (hnohs : s.holySeeProvidedOtherwise = false)
    (hnoelec : hasTimelyValidAdminElection s = false)
    (hgt : s.daysSinceVacancyNotice > 8)
    (hmetvac : s.metropolitanSeeVacant = true) :
    vacantSeeGovernor s = .administratorDesignatedBySeniorSuffragan := by
  have hnotle : ¬ (s.daysSinceVacancyNotice ≤ 8) := by omega
  simp [vacantSeeGovernor, hnocoad, hnohs, hnoelec, hnotle, hmetvac]

/-- Candidate for designation as Diocesan Administrator (c. 425 §§1–2). -/
structure DiocesanAdminCandidate where
  person : Person
  /-- True iff the candidate has already been elected, appointed, or presented for this
  same vacant see (invalidating bar under c. 425 §1). -/
  alreadyNamedForSameVacantSee : Bool := false
  /-- Outstanding in doctrine and prudence (c. 425 §2; suitability/liceity). -/
  outstandingInDoctrineAndPrudence : Bool := true
  deriving DecidableEq, Repr, BEq

/-- Evaluates validity and liceity of designating `c` as Diocesan Administrator (c. 425 §§1–2).
For VALIDITY (c. 425 §1), the candidate must be:
1. a priest (`sacerdos`, i.e., priest or bishop — `isPriestOrBishop`),
2. at least 35 years of age (`age ≥ 35`), and
3. not already elected, appointed, or presented for the same vacant see. -/
def evaluateDiocesanAdminDesignation (c : DiocesanAdminCandidate) : ActOutcome :=
  let valid :=
    c.person.isPriestOrBishop &&
    decide (c.person.age ≥ 35) &&
    !c.alreadyNamedForSameVacantSee
  governanceOutcome valid c.outstandingInDoctrineAndPrudence

/-- **Canon 425 §1**: A layperson or deacon CANNOT validly be designated Diocesan Administrator. -/
theorem canon425_1_admin_requires_priest (c : DiocesanAdminCandidate)
    (hnotpriest : c.person.isPriestOrBishop = false) :
    (evaluateDiocesanAdminDesignation c).validity = .invalid := by
  simp [evaluateDiocesanAdminDesignation, hnotpriest, ActOutcome.invalidIllicit]

/-- **Canon 425 §1**: Anyone who has not completed 35 years of age CANNOT validly be
designated Diocesan Administrator. -/
theorem canon425_1_admin_requires_age_35 (c : DiocesanAdminCandidate)
    (hage : c.person.age < 35) :
    (evaluateDiocesanAdminDesignation c).validity = .invalid := by
  have hnotge : ¬ (c.person.age ≥ 35) := by omega
  simp [evaluateDiocesanAdminDesignation, hnotge, ActOutcome.invalidIllicit]

/-- **Canon 425 §1**: A priest already elected, appointed, or presented for the same vacant
see CANNOT validly be designated Diocesan Administrator. -/
theorem canon425_1_admin_excludes_already_named_for_see (c : DiocesanAdminCandidate)
    (halready : c.alreadyNamedForSameVacantSee = true) :
    (evaluateDiocesanAdminDesignation c).validity = .invalid := by
  simp [evaluateDiocesanAdminDesignation, halready, ActOutcome.invalidIllicit]

/-- Exact validity biconditional for designating a Diocesan Administrator (c. 425 §1). -/
theorem canon425_1_valid_iff (c : DiocesanAdminCandidate) :
    (evaluateDiocesanAdminDesignation c).validity = .valid ↔
    c.person.isPriestOrBishop = true ∧
    c.person.age ≥ 35 ∧
    c.alreadyNamedForSameVacantSee = false := by
  unfold evaluateDiocesanAdminDesignation
  rw [governanceOutcome_validity_eq_valid]
  cases c.person.isPriestOrBishop <;> cases c.alreadyNamedForSameVacantSee <;> simp

/-! ### *Sede Vacante Nihil Innovetur* (c. 428 §§1–2) -/

/-- Kinds of diocesan administrative acts evaluated under *sede vacante* restrictions
(cc. 272, 427, 428 §§1–2, 525 n. 2°). -/
inductive DiocesanAdministrativeAct where
  /-- Routine pastoral and administrative maintenance (c. 427 §1). -/
  | ordinaryMaintenance
  /-- Innovation altering diocesan structures or status (barred by c. 428 §1). -/
  | innovationAlteringStatus
  /-- Any act prejudicial to the diocese or episcopal rights (barred by c. 428 §2). -/
  | prejudicialToDioceseOrEpiscopalRights
  /-- Removing, destroying, or altering diocesan curia documents (barred to all by c. 428 §2). -/
  | removingDestroyingOrAlteringCuriaDocuments
  /-- Granting incardination, excardination, or permission to move (c. 272). -/
  | incardinationOrExcardination
  /-- Freely appointing a pastor to a vacant parish (c. 525 n. 2°). -/
  | appointingPastor
  deriving DecidableEq, Repr, BEq

/-- Evaluates whether `act` is canonically permitted given whether the see is vacant,
how many days it has been vacant, and whether the College of Consultors consents
(cc. 272, 427, 428 §§1–2, 525 n. 2°). -/
def isDiocesanActPermitted (seeVacant : Bool) (act : DiocesanAdministrativeAct)
    (vacancyDays : Nat) (consultorsConsent : Bool) : Bool :=
  if !seeVacant then
    match act with
    | .prejudicialToDioceseOrEpiscopalRights => false
    | .removingDestroyingOrAlteringCuriaDocuments => false
    | _ => true
  else
    match act with
    | .ordinaryMaintenance => true
    | .innovationAlteringStatus => false
    | .prejudicialToDioceseOrEpiscopalRights => false
    | .removingDestroyingOrAlteringCuriaDocuments => false
    | .incardinationOrExcardination =>
        decide (vacancyDays ≥ canonicalYearDays) && consultorsConsent
    | .appointingPastor =>
        decide (vacancyDays ≥ canonicalYearDays)

/-- **Canon 428 §1 (*Sede vacante nihil innovetur*)**: While an episcopal see is vacant,
nothing may be innovated—regardless of how long the vacancy lasts or whether the College
of Consultors consents. -/
theorem canon428_1_nihil_innovetur (vacancyDays : Nat) (consultorsConsent : Bool) :
    isDiocesanActPermitted true .innovationAlteringStatus vacancyDays consultorsConsent = false :=
  rfl

/-- **Canon 428 §2**: Acts prejudicial to the diocese or episcopal rights are strictly
forbidden during a vacant see. -/
theorem canon428_2_no_prejudice_to_episcopal_rights (seeVacant : Bool)
    (vacancyDays : Nat) (consultorsConsent : Bool) :
    isDiocesanActPermitted seeVacant .prejudicialToDioceseOrEpiscopalRights
      vacancyDays consultorsConsent = false := by
  cases seeVacant <;> rfl

/-- **Canon 428 §2**: Removing, destroying, or altering documents of the diocesan curia
is strictly prohibited to administrators and all others alike. -/
theorem canon428_2_curia_documents_inviolable (seeVacant : Bool)
    (vacancyDays : Nat) (consultorsConsent : Bool) :
    isDiocesanActPermitted seeVacant .removingDestroyingOrAlteringCuriaDocuments
      vacancyDays consultorsConsent = false := by
  cases seeVacant <;> rfl

/-- Routine administration remains permitted during *sede vacante* (c. 427 §1). -/
theorem canon427_ordinary_maintenance_permitted (vacancyDays : Nat) (consultorsConsent : Bool) :
    isDiocesanActPermitted true .ordinaryMaintenance vacancyDays consultorsConsent = true := rfl

/-- Cross-canon coherence between c. 428 vacancy administration and c. 272 incardination bar:
during *sede vacante*, incardination/excardination is permitted iff `evaluateIncardinationGrant`
for a Diocesan Administrator is valid. -/
theorem canon428_vacancy_incardination_matches_canon272
    (action : IncardinationAction) (days : Nat) (consent : Bool) :
    isDiocesanActPermitted true .incardinationOrExcardination days consent = true ↔
    evaluateIncardinationGrant ⟨.diocesanAdministrator, action, days, consent⟩ = .valid := by
  unfold isDiocesanActPermitted evaluateIncardinationGrant
  by_cases hdays : days ≥ canonicalYearDays <;> cases consent <;> simp [hdays]

/-! ## Section 4: Parishes & Pastors (cc. 515–552) -/

/-- Candidate entity proposed for the office of pastor (*parochus*, cc. 520 §1, 521 §1). -/
inductive PastorAppointee where
  | physicalPerson (p : Person)
  /-- Under c. 520 §1, a juridic person CANNOT be a pastor. -/
  | juridicPerson (entityId : Nat)
  deriving DecidableEq, Repr, BEq

/-- Context for appointing a pastor to a parish (cc. 520 §1, 521 §§1–3, 525). -/
structure PastorAppointmentContext where
  appointee : PastorAppointee
  /-- Outstanding in sound doctrine and integrity of morals (c. 521 §2; liceity). -/
  suitableDoctrineAndMorals : Bool := true
  /-- Suitability clearly established by bishop's prescribed means (c. 521 §3; liceity). -/
  suitabilityVerified : Bool := true
  /-- Whether the appointment is made by a Diocesan Administrator / interim governor while
  the see is vacant or impeded (c. 525). -/
  appointedDuringVacancyOrImpediment : Bool := false
  /-- Days the see has been vacant or impeded (c. 525 n. 2° requires `≥ 365` days). -/
  vacancyOrImpedimentDays : Nat := 0
  /-- True iff merely installing or confirming a presbyter legitimately presented or elected
  (c. 525 n. 1°, permitted even before one year). -/
  isInstallationOfPresentedOrElected : Bool := false
  deriving DecidableEq, Repr, BEq

/-- Evaluates validity and liceity of an appointment to the office of pastor
(cc. 520 §1, 521 §§1–3, 525).
- **Validity**:
  1. Appointee must be a physical person (c. 520 §1) in the sacred order of the presbyterate
     (`isPriestOrBishop`, c. 521 §1).
  2. If appointed by an interim administrator during a vacant or impeded see, competence
     requires either installation/confirmation of a presented/elected presbyter (c. 525 n. 1°)
     or that the see has been vacant/impeded for at least one year (c. 525 n. 2°; c. 427 §1).
- **Liceity**: Sound doctrine, integrity of morals, and verified suitability (c. 521 §§2–3). -/
def evaluatePastorAppointment (ctx : PastorAppointmentContext) : ActOutcome :=
  let appointeeValid :=
    match ctx.appointee with
    | .physicalPerson p => p.isPriestOrBishop
    | .juridicPerson _ => false
  let appointerCompetent :=
    !ctx.appointedDuringVacancyOrImpediment ||
    ctx.isInstallationOfPresentedOrElected ||
    decide (ctx.vacancyOrImpedimentDays ≥ canonicalYearDays)
  governanceOutcome (appointeeValid && appointerCompetent)
    (ctx.suitableDoctrineAndMorals && ctx.suitabilityVerified)

/-- **Canon 520 §1**: A juridic person (such as a religious institute) CANNOT validly be
appointed pastor. -/
theorem canon520_1_juridic_person_cannot_be_pastor (ctx : PastorAppointmentContext)
    (eid : Nat) (hjur : ctx.appointee = .juridicPerson eid) :
    (evaluatePastorAppointment ctx).validity = .invalid := by
  simp [evaluatePastorAppointment, hjur, ActOutcome.invalidIllicit]

/-- **Canon 521 §1**: To become a pastor validly, a person MUST be in the sacred order of
the presbyterate (priest or bishop). -/
theorem canon521_1_pastor_must_be_priest (ctx : PastorAppointmentContext) (p : Person)
    (happ : ctx.appointee = .physicalPerson p)
    (hval : (evaluatePastorAppointment ctx).validity = .valid) :
    p.isPriestOrBishop = true := by
  unfold evaluatePastorAppointment at hval
  rw [governanceOutcome_validity_eq_valid] at hval
  simp [happ] at hval
  exact hval.1

/-- **Canon 521 §1**: A deacon CANNOT validly be appointed pastor. -/
theorem canon521_1_deacon_cannot_be_pastor (ctx : PastorAppointmentContext) (p : Person)
    (happ : ctx.appointee = .physicalPerson p)
    (hdeacon : p.clericalState = .deacon) :
    (evaluatePastorAppointment ctx).validity = .invalid := by
  simp [evaluatePastorAppointment, happ, Person.isPriestOrBishop, ClericalState.isPriestOrBishop,
    hdeacon, ActOutcome.invalidIllicit]

/-- **Canon 521 §1**: A layperson CANNOT validly be appointed pastor. -/
theorem canon521_1_layperson_cannot_be_pastor (ctx : PastorAppointmentContext) (p : Person)
    (happ : ctx.appointee = .physicalPerson p)
    (hlay : p.clericalState = .lay) :
    (evaluatePastorAppointment ctx).validity = .invalid := by
  simp [evaluatePastorAppointment, happ, Person.isPriestOrBishop, ClericalState.isPriestOrBishop,
    hlay, ActOutcome.invalidIllicit]

/-- Exact validity characterization when appointed by a Diocesan Bishop (c. 521 §1). -/
theorem canon521_1_valid_pastor_by_bishop_iff (ctx : PastorAppointmentContext) (p : Person)
    (happ : ctx.appointee = .physicalPerson p)
    (hbishop : ctx.appointedDuringVacancyOrImpediment = false) :
    (evaluatePastorAppointment ctx).validity = .valid ↔ p.isPriestOrBishop = true := by
  unfold evaluatePastorAppointment
  rw [governanceOutcome_validity_eq_valid]
  simp [happ, hbishop]

/-- **Canon 525 n. 2°**: During a vacant or impeded see lasting less than one year, an
interim administrator lacks competence to freely appoint a pastor. -/
theorem canon525_2_administrator_barred_before_one_year (ctx : PastorAppointmentContext)
    (hvac : ctx.appointedDuringVacancyOrImpediment = true)
    (hnotinst : ctx.isInstallationOfPresentedOrElected = false)
    (hlt : ctx.vacancyOrImpedimentDays < canonicalYearDays) :
    (evaluatePastorAppointment ctx).validity = .invalid := by
  have hnotge : ¬ (ctx.vacancyOrImpedimentDays ≥ canonicalYearDays) := by omega
  simp [evaluatePastorAppointment, hvac, hnotinst, hnotge, ActOutcome.invalidIllicit]

/-- **Canon 525 n. 1°**: Even before one year of vacancy, an interim administrator validly
installs or confirms a priest legitimately presented or elected for a parish. -/
theorem canon525_1_installation_permitted_before_one_year (ctx : PastorAppointmentContext)
    (p : Person) (happ : ctx.appointee = .physicalPerson p)
    (hpriest : p.isPriestOrBishop = true)
    (hinst : ctx.isInstallationOfPresentedOrElected = true) :
    (evaluatePastorAppointment ctx).validity = .valid := by
  unfold evaluatePastorAppointment
  rw [governanceOutcome_validity_eq_valid]
  simp [happ, hpriest, hinst]

/-- **Canon 525 n. 2°**: After the see has been vacant or impeded for at least one year,
the Diocesan Administrator validly appoints a priest as pastor. -/
theorem canon525_2_administrator_competent_after_one_year (ctx : PastorAppointmentContext)
    (p : Person) (happ : ctx.appointee = .physicalPerson p)
    (hpriest : p.isPriestOrBishop = true)
    (hge : ctx.vacancyOrImpedimentDays ≥ canonicalYearDays) :
    (evaluatePastorAppointment ctx).validity = .valid := by
  unfold evaluatePastorAppointment
  rw [governanceOutcome_validity_eq_valid]
  simp [happ, hpriest, hge]

/-- Duration specification for stability of the office of pastor (c. 522). -/
inductive PastorTerm where
  /-- Indefinite appointment (general canonical norm of stability, c. 522). -/
  | indefinite
  /-- Fixed-term appointment; permissible ONLY if the Conference of Bishops has permitted
  it by decree (c. 522). -/
  | fixedTerm (years : Nat) (bishopsConferenceDecreePermits : Bool)
  deriving DecidableEq, Repr, BEq

/-- Evaluates whether a pastor's term satisfies the stability norm of c. 522. -/
def satisfiesStabilityOfOffice (term : PastorTerm) : Bool :=
  match term with
  | .indefinite => true
  | .fixedTerm years permits => permits && decide (years > 0)

theorem canon522_indefinite_term_satisfies_stability :
    satisfiesStabilityOfOffice .indefinite = true := rfl

/-- Under c. 522, a diocesan bishop cannot appoint a pastor for a fixed term unless the
Conference of Bishops has permitted this by decree. -/
theorem canon522_fixed_term_requires_conference_decree (years : Nat) :
    satisfiesStabilityOfOffice (.fixedTerm years false) = false := rfl

/-- Parochial staffing structure for c. 526 §§1–2 invariants. -/
structure ParishStaffing where
  parishId : Nat
  /-- Distinct pastor/moderator IDs assigned to this single parish (c. 526 §2 requires `= 1`). -/
  pastorIds : List Nat
  /-- Number of parishes entrusted to this pastor (c. 526 §1 defaults to `= 1`). -/
  parishesEntrustedToPastor : Nat
  /-- Lack of priests or other special circumstances permitting multiple neighboring parishes
  under one pastor (c. 526 §1). -/
  lackOfPriestsOrSpecialCircumstances : Bool := false
  /-- Whether a contrary custom or privilege is claimed (always reprobated/revoked by c. 526 §2). -/
  contraryCustomOrPrivilegeClaimed : Bool := false
  deriving DecidableEq, Repr, BEq

/-- Under c. 526 §2, in the same parish there must be strictly ONE pastor (or moderator
under c. 517 §1); any contrary custom is reprobated and any contrary privilege is revoked. -/
def satisfiesOnePastorPerParish (s : ParishStaffing) : Bool :=
  decide (s.pastorIds.length = 1)

/-- Under c. 526 §1, a pastor is to have parochial care of only one parish, unless a lack
of priests or other special circumstances permits entrusting several neighboring parishes
to the same pastor. -/
def satisfiesOneParishPerPastor (s : ParishStaffing) : Bool :=
  decide (s.parishesEntrustedToPastor = 1) ||
  (s.lackOfPriestsOrSpecialCircumstances && decide (s.parishesEntrustedToPastor ≥ 1))

/-- **Canon 526 §2**: Strictly one pastor (or moderator) per parish; zero pastors or two
or more co-pastors violates c. 526 §2, regardless of any contrary custom or privilege. -/
theorem canon526_2_strictly_one_pastor_per_parish (s : ParishStaffing) :
    satisfiesOnePastorPerParish s = true ↔ s.pastorIds.length = 1 :=
  decide_eq_true_iff

theorem canon526_2_no_co_pastors (s : ParishStaffing) (hge : s.pastorIds.length ≥ 2) :
    satisfiesOnePastorPerParish s = false := by
  have hne : s.pastorIds.length ≠ 1 := by omega
  simp [satisfiesOnePastorPerParish, hne]

/-- **Canon 526 §1**: Entrusting more than one parish to the same pastor violates c. 526 §1
unless justified by a lack of priests or other special circumstances. -/
theorem canon526_1_multiple_parishes_require_necessity (s : ParishStaffing)
    (hgt : s.parishesEntrustedToPastor > 1)
    (hnonec : s.lackOfPriestsOrSpecialCircumstances = false) :
    satisfiesOneParishPerPastor s = false := by
  have hne : s.parishesEntrustedToPastor ≠ 1 := by omega
  simp [satisfiesOneParishPerPastor, hne, hnonec]

/-- Under c. 526 §1, a single pastor may care for multiple neighboring parishes when a lack
of priests or special circumstances exists. -/
theorem canon526_1_multiple_parishes_permitted_in_shortage (s : ParishStaffing)
    (hge : s.parishesEntrustedToPastor ≥ 1)
    (hshortage : s.lackOfPriestsOrSpecialCircumstances = true) :
    satisfiesOneParishPerPastor s = true := by
  simp [satisfiesOneParishPerPastor, hge, hshortage]

/-! ## Section 5: Institutes of Consecrated Life (cc. 573–746) -/

/-- The three evangelical counsels of consecrated life (cc. 573 §2, 598–601). -/
inductive EvangelicalCounsel where
  | chastity
  | poverty
  | obedience
  deriving DecidableEq, Repr, BEq

/-- Record of which evangelical counsels are professed (cc. 573 §2, 654). -/
structure EvangelicalCounselsProfessed where
  chastity : Bool
  poverty : Bool
  obedience : Bool
  deriving DecidableEq, Repr, BEq

namespace EvangelicalCounselsProfessed

/-- Canonical triple of all three evangelical counsels: chastity, poverty, and obedience. -/
def complete : EvangelicalCounselsProfessed := ⟨true, true, true⟩

/-- Returns `true` iff all three evangelical counsels are included (cc. 573 §2, 654). -/
def hasAllThree (e : EvangelicalCounselsProfessed) : Bool :=
  e.chastity && e.poverty && e.obedience

end EvangelicalCounselsProfessed

/-- Publicity of a vow (cc. 607 §2, 654, 1192 §1): a vow is *public* if accepted by a
legitimate ecclesiastical superior in the name of the Church; otherwise *private*. -/
inductive VowPublicity where
  | publicVow
  | privateVow
  deriving DecidableEq, Repr, BEq

/-- Classifies a vow as public or private under c. 1192 §1. -/
def classifyVowPublicity (acceptedByLegitimateSuperiorInNameOfChurch : Bool) : VowPublicity :=
  if acceptedByLegitimateSuperiorInNameOfChurch then .publicVow else .privateVow

theorem canon1192_1_public_vow_iff (accepted : Bool) :
    classifyVowPublicity accepted = .publicVow ↔ accepted = true := by
  cases accepted <;> decide

/-- Duration category of religious profession (cc. 607 §2, 655–658). -/
inductive ProfessionDuration where
  | temporary
  | perpetual
  deriving DecidableEq, Repr, BEq

/-- Juridical approval right of an institute of consecrated life (c. 589). -/
inductive InstituteRight where
  /-- Erected by the Apostolic See or approved by it through a formal decree (c. 589). -/
  | pontificalRight
  /-- Erected by a diocesan bishop without a decree of approval from the Apostolic See (c. 589). -/
  | diocesanRight
  deriving DecidableEq, Repr, BEq

/-- Canonical erection and approval status of an institute of consecrated life (c. 589). -/
structure InstituteApprovalStatus where
  erectedByApostolicSee : Bool
  approvedByApostolicSeeDecree : Bool
  erectedByDiocesanBishop : Bool
  deriving DecidableEq, Repr, BEq

/-- Classifies an institute of consecrated life as pontifical right, diocesan right, or
not canonically erected (`none`) under c. 589. -/
def classifyInstituteRight (s : InstituteApprovalStatus) : Option InstituteRight :=
  if s.erectedByApostolicSee || s.approvedByApostolicSeeDecree then
    some .pontificalRight
  else if s.erectedByDiocesanBishop then
    some .diocesanRight
  else
    none

theorem canon589_erected_by_apostolic_see_is_pontifical (s : InstituteApprovalStatus)
    (h : s.erectedByApostolicSee = true) :
    classifyInstituteRight s = some .pontificalRight := by
  simp [classifyInstituteRight, h]

/-- Under c. 589, a diocesan-erected institute receiving a formal decree of approval from
the Apostolic See becomes an institute of pontifical right. -/
theorem canon589_papal_decree_elevates_to_pontifical (s : InstituteApprovalStatus)
    (h : s.approvedByApostolicSeeDecree = true) :
    classifyInstituteRight s = some .pontificalRight := by
  simp [classifyInstituteRight, h]

/-- Under c. 589, an institute erected by a diocesan bishop without an Apostolic See decree
of approval is of diocesan right. -/
theorem canon589_diocesan_without_papal_decree_is_diocesan (s : InstituteApprovalStatus)
    (hnoerect : s.erectedByApostolicSee = false)
    (hnodecree : s.approvedByApostolicSeeDecree = false)
    (hdioc : s.erectedByDiocesanBishop = true) :
    classifyInstituteRight s = some .diocesanRight := by
  simp [classifyInstituteRight, hnoerect, hnodecree, hdioc]

theorem canon589_not_erected_returns_none :
    classifyInstituteRight ⟨false, false, false⟩ = none := rfl

/-! ### Admission to Novitiate & Religious Profession Validity Ladder (cc. 643–658) -/

/-- Context for admission to the novitiate of a religious institute (cc. 597 §1, 643 §1). -/
structure NovitiateAdmissionContext where
  candidate : Person
  /-- c. 643 §1 n. 2°: Spouse while marriage continues to exist. -/
  isCurrentlyMarried : Bool := false
  /-- c. 643 §1 n. 3°: Currently bound by a sacred bond to another institute or society. -/
  boundToAnotherInstituteOrSociety : Bool := false
  /-- c. 643 §1 n. 4°: Induced by force, grave fear, or fraud/malice (or superior accepted so). -/
  inducedByForceFearOrFraud : Bool := false
  /-- c. 643 §1 n. 5°: Concealed prior incorporation in another institute or society. -/
  concealedPriorIncorporation : Bool := false
  deriving DecidableEq, Repr, BEq

/-- Evaluates validity of admission to the novitiate (cc. 597 §1, 643 §1 nn. 1°–5°).
For validity, the candidate must be Catholic (c. 597 §1), have completed 17 years of age
(c. 643 §1 n. 1°), and be free of the invalidating impediments of c. 643 §1 nn. 2°–5°. -/
def evaluateNovitiateAdmission (ctx : NovitiateAdmissionContext) : Validity :=
  if ctx.candidate.isCatholic &&
      decide (ctx.candidate.age ≥ 17) &&
      !ctx.isCurrentlyMarried &&
      !ctx.boundToAnotherInstituteOrSociety &&
      !ctx.inducedByForceFearOrFraud &&
      !ctx.concealedPriorIncorporation then
    .valid
  else
    .invalid

/-- **Canon 643 §1 n. 1°**: One who has not yet completed 17 years of age is admitted to
the novitiate INVALIDLY. -/
theorem canon643_novitiate_invalid_under_17 (ctx : NovitiateAdmissionContext)
    (hage : ctx.candidate.age < 17) :
    evaluateNovitiateAdmission ctx = .invalid := by
  have hnotge : ¬ (ctx.candidate.age ≥ 17) := by omega
  simp [evaluateNovitiateAdmission, hnotge]

/-- **Canon 643 §1 n. 2°**: A spouse, while the marriage continues to exist, is admitted
to the novitiate INVALIDLY. -/
theorem canon643_married_person_invalid_for_novitiate (ctx : NovitiateAdmissionContext)
    (hmar : ctx.isCurrentlyMarried = true) :
    evaluateNovitiateAdmission ctx = .invalid := by
  simp [evaluateNovitiateAdmission, hmar]

/-- **Canon 643 §1 n. 4°**: Entry induced by force, grave fear, or fraud is INVALID. -/
theorem canon643_coerced_entry_invalid (ctx : NovitiateAdmissionContext)
    (hforce : ctx.inducedByForceFearOrFraud = true) :
    evaluateNovitiateAdmission ctx = .invalid := by
  simp [evaluateNovitiateAdmission, hforce]

/-- **Canon 643 §1 n. 5°**: Concealing prior incorporation in another institute or society
renders admission to the novitiate INVALID. -/
theorem canon643_concealed_incorporation_invalid (ctx : NovitiateAdmissionContext)
    (hconc : ctx.concealedPriorIncorporation = true) :
    evaluateNovitiateAdmission ctx = .invalid := by
  simp [evaluateNovitiateAdmission, hconc]

/-- Valid novitiate admission implies the candidate is at least 17 years old (c. 643 §1 n. 1°). -/
theorem canon643_valid_novitiate_implies_age_ge_17 (ctx : NovitiateAdmissionContext)
    (hval : evaluateNovitiateAdmission ctx = .valid) :
    ctx.candidate.age ≥ 17 := by
  by_cases hge : ctx.candidate.age ≥ 17
  · exact hge
  · have hage : ctx.candidate.age < 17 := by omega
    rw [canon643_novitiate_invalid_under_17 ctx hage] at hval
    exact absurd hval (by decide)

/-- Under c. 648 §1, for validity the novitiate must comprise twelve months spent in the
novitiate community itself. -/
def isNovitiateDurationValid (monthsInNovitiateCommunity : Nat) : Bool :=
  decide (monthsInNovitiateCommunity ≥ 12)

theorem canon648_1_novitiate_requires_12_months (m : Nat) (hlt : m < 12) :
    isNovitiateDurationValid m = false := by
  have hnotge : ¬ (m ≥ 12) := by omega
  simp [isNovitiateDurationValid, hnotge]

/-- Under c. 655, temporary profession is made for a period defined by proper law of not
less than 3 years and not more than 6 years. -/
def isTemporaryProfessionPeriodLicit (years : Nat) : Bool :=
  decide (3 ≤ years ∧ years ≤ 6)

theorem canon655_temporary_period_bounds (years : Nat) :
    isTemporaryProfessionPeriodLicit years = true ↔ 3 ≤ years ∧ years ≤ 6 :=
  decide_eq_true_iff

/-- Under c. 657 §2, although the competent superior may extend the period of temporary
vows, the total time bound by temporary vows CANNOT exceed 9 years. -/
def isTotalTemporaryVowDurationPermitted (totalYears : Nat) : Bool :=
  decide (totalYears ≤ 9)

theorem canon657_2_temporary_vows_exceeding_nine_years_barred (totalYears : Nat)
    (hgt : totalYears > 9) :
    isTotalTemporaryVowDurationPermitted totalYears = false := by
  have hnotle : ¬ (totalYears ≤ 9) := by omega
  simp [isTotalTemporaryVowDurationPermitted, hnotle]

/-- Context for validity of temporary religious profession (cc. 654, 656). -/
structure TemporaryProfessionContext where
  candidate : Person
  /-- c. 656 n. 2°: Novitiate has been validly completed (including c. 648 §1 12-month rule). -/
  novitiateValidlyCompleted : Bool
  /-- c. 656 n. 3°: Admission freely given by competent superior with vote of council. -/
  freelyAdmittedBySuperiorWithCouncil : Bool
  /-- c. 656 n. 4°: Profession expressed and made without force, grave fear, or fraud. -/
  expressedWithoutForceFearOrFraud : Bool
  /-- c. 656 n. 5°: Profession received by a legitimate superior personally or through another. -/
  receivedByLegitimateSuperior : Bool
  /-- cc. 607 §2, 654, 1192 §1: Religious profession requires PUBLIC vows. -/
  vowPublicity : VowPublicity := .publicVow
  /-- cc. 573 §2, 654: Profession of the three evangelical counsels. -/
  counsels : EvangelicalCounselsProfessed := EvangelicalCounselsProfessed.complete
  deriving DecidableEq, Repr, BEq

/-- Evaluates validity of temporary religious profession (cc. 597 §1, 654, 656 nn. 1°–5°). -/
def evaluateTemporaryProfession (ctx : TemporaryProfessionContext) : Validity :=
  if ctx.candidate.isCatholic &&
      decide (ctx.candidate.age ≥ 18) &&
      ctx.novitiateValidlyCompleted &&
      ctx.freelyAdmittedBySuperiorWithCouncil &&
      ctx.expressedWithoutForceFearOrFraud &&
      ctx.receivedByLegitimateSuperior &&
      (ctx.vowPublicity == .publicVow) &&
      ctx.counsels.hasAllThree then
    .valid
  else
    .invalid

/-- **Canon 656 n. 1°**: Temporary profession is INVALID if the candidate has not completed
at least 18 years of age. -/
theorem canon656_temporary_profession_invalid_under_18 (ctx : TemporaryProfessionContext)
    (hage : ctx.candidate.age < 18) :
    evaluateTemporaryProfession ctx = .invalid := by
  have hnotge : ¬ (ctx.candidate.age ≥ 18) := by omega
  simp [evaluateTemporaryProfession, hnotge]

/-- **Canon 656 n. 2°**: Temporary profession is INVALID without a validly completed novitiate. -/
theorem canon656_temporary_profession_requires_valid_novitiate (ctx : TemporaryProfessionContext)
    (hnonov : ctx.novitiateValidlyCompleted = false) :
    evaluateTemporaryProfession ctx = .invalid := by
  simp [evaluateTemporaryProfession, hnonov]

/-- **Canons 607 §2, 654, 1192 §1**: A private vow does NOT constitute valid religious
profession in a religious institute; public vows are required. -/
theorem canon654_temporary_profession_requires_public_vow (ctx : TemporaryProfessionContext)
    (hpriv : ctx.vowPublicity = .privateVow) :
    evaluateTemporaryProfession ctx = .invalid := by
  have hne : (VowPublicity.privateVow == VowPublicity.publicVow) = false := rfl
  simp [evaluateTemporaryProfession, hpriv, hne]

/-- **Canon 654**: Valid religious profession requires all three evangelical counsels
(chastity, poverty, and obedience). -/
theorem canon654_temporary_profession_requires_all_three_counsels
    (ctx : TemporaryProfessionContext)
    (hmiss : ctx.counsels.hasAllThree = false) :
    evaluateTemporaryProfession ctx = .invalid := by
  simp [evaluateTemporaryProfession, hmiss]

/-- Valid temporary profession implies the candidate is at least 18 years old and has
attained canonical majority under Book I c. 97 §1 (c. 656 n. 1°). -/
theorem canon656_valid_temporary_implies_age_ge_18_and_major (ctx : TemporaryProfessionContext)
    (hval : evaluateTemporaryProfession ctx = .valid) :
    ctx.candidate.age ≥ 18 ∧ ctx.candidate.isMajor = true := by
  have hge : ctx.candidate.age ≥ 18 := by
    by_cases h : ctx.candidate.age ≥ 18
    · exact h
    · have hage : ctx.candidate.age < 18 := by omega
      rw [canon656_temporary_profession_invalid_under_18 ctx hage] at hval
      exact absurd hval (by decide)
  exact ⟨hge, by simp [Person.isMajor, hge]⟩

/-- Context for validity of perpetual religious profession (cc. 654, 656 nn. 3°–5°, 657 §3, 658). -/
structure PerpetualProfessionContext where
  candidate : Person
  /-- Months completed in previous temporary profession (c. 658 n. 2° requires at least 3 years
  = 36 months, or at least 33 months with just-cause anticipation of up to 3 months under
  c. 657 §3). -/
  temporaryProfessionMonths : Nat
  /-- Whether a just cause exists for anticipating perpetual profession by up to 3 months
  under c. 657 §3 (note: this applies ONLY to the 3-year duration of c. 658 n. 2°, NOT to
  the minimum age of 21 in c. 658 n. 1°). -/
  hasJustCauseForAnticipation : Bool := false
  /-- c. 656 n. 3° (incorporated via c. 658): Free admission by superior with council vote. -/
  freelyAdmittedBySuperiorWithCouncil : Bool
  /-- c. 656 n. 4° (incorporated via c. 658): Expressed without force, grave fear, or fraud. -/
  expressedWithoutForceFearOrFraud : Bool
  /-- c. 656 n. 5° (incorporated via c. 658): Received by legitimate superior. -/
  receivedByLegitimateSuperior : Bool
  /-- cc. 607 §2, 654: Public vows required for religious profession. -/
  vowPublicity : VowPublicity := .publicVow
  /-- cc. 573 §2, 654: All three evangelical counsels required. -/
  counsels : EvangelicalCounselsProfessed := EvangelicalCounselsProfessed.complete
  deriving DecidableEq, Repr, BEq

/-- Evaluates validity of perpetual religious profession (cc. 597 §1, 654, 657 §3, 658). -/
def evaluatePerpetualProfession (ctx : PerpetualProfessionContext) : Validity :=
  let minTempMonths := if ctx.hasJustCauseForAnticipation then 33 else 36
  if ctx.candidate.isCatholic &&
      decide (ctx.candidate.age ≥ 21) &&
      decide (ctx.temporaryProfessionMonths ≥ minTempMonths) &&
      ctx.freelyAdmittedBySuperiorWithCouncil &&
      ctx.expressedWithoutForceFearOrFraud &&
      ctx.receivedByLegitimateSuperior &&
      (ctx.vowPublicity == .publicVow) &&
      ctx.counsels.hasAllThree then
    .valid
  else
    .invalid

/-- **Canon 658 n. 1°**: Perpetual profession is INVALID if the candidate has not completed
at least 21 years of age—even when just-cause anticipation under c. 657 §3 is invoked. -/
theorem canon658_perpetual_profession_invalid_under_21 (ctx : PerpetualProfessionContext)
    (hage : ctx.candidate.age < 21) :
    evaluatePerpetualProfession ctx = .invalid := by
  have hnotge : ¬ (ctx.candidate.age ≥ 21) := by omega
  simp [evaluatePerpetualProfession, hnotge]

/-- **Canon 658 n. 2°**: Without just-cause anticipation (c. 657 §3), perpetual profession
is INVALID if previous temporary profession lasted less than 3 years (36 months). -/
theorem canon658_perpetual_requires_three_years_without_anticipation
    (ctx : PerpetualProfessionContext)
    (hnoant : ctx.hasJustCauseForAnticipation = false)
    (hlt : ctx.temporaryProfessionMonths < 36) :
    evaluatePerpetualProfession ctx = .invalid := by
  have hnotge : ¬ (ctx.temporaryProfessionMonths ≥ 36) := by omega
  simp [evaluatePerpetualProfession, hnoant, hnotge]

/-- **Canon 657 §3 & c. 658 n. 2°**: Even with a just cause for anticipation, perpetual
profession cannot be anticipated by more than 3 months (fewer than 33 months is INVALID). -/
theorem canon657_3_anticipation_cannot_exceed_three_months (ctx : PerpetualProfessionContext)
    (hlt : ctx.temporaryProfessionMonths < 33) :
    evaluatePerpetualProfession ctx = .invalid := by
  unfold evaluatePerpetualProfession
  cases h : ctx.hasJustCauseForAnticipation
  · have hnotge : ¬ (ctx.temporaryProfessionMonths ≥ 36) := by omega
    simp [hnotge]
  · have hnotge : ¬ (ctx.temporaryProfessionMonths ≥ 33) := by omega
    simp [hnotge]

/-- **Canon 657 §3**: With a just cause for anticipation, 33 months of temporary profession
suffices for valid perpetual profession when all other c. 658 requirements are met. -/
theorem canon657_3_anticipation_valid_at_33_months (ctx : PerpetualProfessionContext)
    (hcath : ctx.candidate.isCatholic = true)
    (hage : ctx.candidate.age ≥ 21)
    (hmonths : ctx.temporaryProfessionMonths ≥ 33)
    (hjust : ctx.hasJustCauseForAnticipation = true)
    (hadm : ctx.freelyAdmittedBySuperiorWithCouncil = true)
    (hfree : ctx.expressedWithoutForceFearOrFraud = true)
    (hrec : ctx.receivedByLegitimateSuperior = true)
    (hpub : ctx.vowPublicity = .publicVow)
    (hcoun : ctx.counsels.hasAllThree = true) :
    evaluatePerpetualProfession ctx = .valid := by
  have heq : (VowPublicity.publicVow == VowPublicity.publicVow) = true := rfl
  simp [evaluatePerpetualProfession, hcath, hage, hmonths, hjust, hadm, hfree, hrec, hpub, heq,
    hcoun]

/-- **Canon 656 n. 4° (via c. 658)**: Perpetual profession made under force, grave fear, or
fraud is INVALID. -/
theorem canon658_perpetual_profession_requires_freedom (ctx : PerpetualProfessionContext)
    (hcoerced : ctx.expressedWithoutForceFearOrFraud = false) :
    evaluatePerpetualProfession ctx = .invalid := by
  simp [evaluatePerpetualProfession, hcoerced]

/-- **Canons 607 §2, 654, 1192 §1**: Perpetual religious profession requires public vows. -/
theorem canon658_perpetual_profession_requires_public_vow (ctx : PerpetualProfessionContext)
    (hpriv : ctx.vowPublicity = .privateVow) :
    evaluatePerpetualProfession ctx = .invalid := by
  have hne : (VowPublicity.privateVow == VowPublicity.publicVow) = false := rfl
  simp [evaluatePerpetualProfession, hpriv, hne]

/-- **Consecrated Life Age Ladder (cc. 643 §1 n. 1°, 656 n. 1°, 658 n. 1°, and c. 97 §1)**:
Valid perpetual profession entails age ≥ 21, which strictly satisfies both the temporary
profession age floor (≥ 18, canonical majority) and the novitiate age floor (≥ 17). -/
theorem consecrated_life_age_ladder (ctx : PerpetualProfessionContext)
    (hval : evaluatePerpetualProfession ctx = .valid) :
    ctx.candidate.age ≥ 21 ∧
    ctx.candidate.age ≥ 18 ∧
    ctx.candidate.age ≥ 17 ∧
    ctx.candidate.isMajor = true := by
  have h21 : ctx.candidate.age ≥ 21 := by
    by_cases h : ctx.candidate.age ≥ 21
    · exact h
    · have hage : ctx.candidate.age < 21 := by omega
      rw [canon658_perpetual_profession_invalid_under_21 ctx hage] at hval
      exact absurd hval (by decide)
  have h18 : ctx.candidate.age ≥ 18 := by omega
  have h17 : ctx.candidate.age ≥ 17 := by omega
  exact ⟨h21, h18, h17, by simp [Person.isMajor, h18]⟩

end CanonLaw.PeopleOfGod
