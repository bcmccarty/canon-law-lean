import CanonLaw.Basic

/-!
# Book I: General Norms (`CanonLaw.GeneralNorms`)

Formalization of foundational norms from Book I of the 1983 Code of Canon Law
(*Codex Iuris Canonici*, CIC):
- **Title I: Ecclesiastical Laws** — c. 10 (invalidating/disqualifying laws must be express),
  c. 11 (subjects bound by merely ecclesiastical laws vs. divine law).
- **Title II: Custom** — cc. 23–28 (divine law bar c. 24 §1, reasonableness & reprobation c. 24 §2,
  capable community & intention c. 25, 30-year vs. centenary/immemorial thresholds c. 26,
  revocation protections c. 28).
- **Title IV: Singular Administrative Acts** — c. 38 (acquired rights/law), c. 63 (subreption &
  obreption in rescripts), cc. 76–78 (privileges presumed perpetual & cessation/50-year local revival),
  cc. 85–90 (dispensation boundaries, constitutive elements c. 86, episcopal/ordinary competence c. 87,
  pastors c. 89, cause & validity/liceity c. 90).
- **Title VI, Ch. I: Physical Persons** — cc. 97–98 (majority, minority, infancy),
  cc. 108–109 (consanguinity by the Roman method and affinity over an explicit pedigree model,
  plus a verified computable finite-pedigree evaluator).
- **Title VII: Juridic Acts** — cc. 124–126 (capacity, essential elements, formalities,
  irresistible external force, grave fear/fraud, and substantial error).
- **Title IX: Ecclesiastical Offices** — cc. 145–196 (suitability & simony c. 149, modes of loss c. 184,
  *ipso iure* nullity of resignation from grave fear/fraud/error/simony c. 188, acceptance & revocation c. 189).
- **Title X: Prescription** — cc. 197–199 (continuous good faith c. 198, all 7 non-prescriptible
  categories of c. 199).
- **Title XI: Computation of Time** — cc. 200–203 (continuous vs. useful time c. 201, standard units c. 202,
  *dies a quo* and *dies ad quem* rules c. 203).
-/

namespace CanonLaw.GeneralNorms

open CanonLaw

/-! ## Section 1: Ecclesiastical Laws & Subjects Bound (cc. 10–11) -/

/-- Canonical effect of violating a law (c. 10). -/
inductive LawEffect where
  /-- Prohibitory law: renders a contrary act illicit, but not invalid. -/
  | merelyProhibitory
  /-- Invalidating (*irritans*) law: renders a contrary act null (c. 10). -/
  | invalidating
  /-- Disqualifying (*inhabilitans*) law: renders a person incapable of an act (c. 10). -/
  | disqualifying
  deriving DecidableEq, Repr, BEq

/-- Subject-matter domain of an ecclesiastical law (relevant to c. 87 §1). -/
inductive LawDomain where
  | disciplinary
  | procedural
  | penal
  deriving DecidableEq, Repr, BEq

/-- Representation of a canonical norm with attributes governing binding scope (c. 11),
invalidating effect (c. 10), and dispensability (cc. 85–89). -/
structure CanonicalLaw where
  origin : LawOrigin
  /-- True iff the law defines essentially constitutive elements of a juridic institute or act (c. 86). -/
  constitutive : Bool
  /-- Disciplinary, procedural, or penal domain (c. 87 §1). -/
  domain : LawDomain
  /-- True iff the law expressly establishes nullity of an act or incapacity of a person (c. 10). -/
  expresslyInvalidating : Bool
  /-- Intended canonical effect of the law. -/
  effect : LawEffect
  /-- Optional authority to which dispensation is specially reserved (c. 87 §1). -/
  reservedTo : Option AuthorityLevel
  /-- Optional express age threshold overriding the default completion of the 7th year (c. 11). -/
  expressAgeException : Option Nat
  deriving DecidableEq, Repr, BEq

/-- Evaluates whether `p` is bound by `law` (c. 11):
- Divine law (natural or positive) binds every person.
- Merely ecclesiastical law binds those baptized in or received into the Catholic Church,
  possessing sufficient use of reason, and having completed the 7th year of age (unless
  the law expressly provides another age threshold). -/
def isBoundByLaw (law : CanonicalLaw) (p : Person) : Bool :=
  if law.origin.isDivine then
    true
  else
    p.isCatholic && p.hasUseOfReason && decide (p.age ≥ law.expressAgeException.getD 7)

/-- Under c. 10, only laws that *expressly* establish nullity or incapacity are to be
considered invalidating or disqualifying. -/
def CanonicalLaw.actsAsInvalidating (law : CanonicalLaw) : Bool :=
  law.expresslyInvalidating && (law.effect != .merelyProhibitory)

/-- Canonical outcome of an act performed contrary to `law` by person `p` (cc. 10–11). -/
def outcomeOfViolatingLaw (law : CanonicalLaw) (p : Person) : ActOutcome :=
  if !isBoundByLaw law p then
    ActOutcome.validLicit
  else if law.actsAsInvalidating then
    ActOutcome.invalidIllicit
  else
    ActOutcome.validIllicit

/-- Divine law binds every physical person regardless of baptism, age, or use of reason (c. 11). -/
theorem divine_law_binds_all (law : CanonicalLaw) (p : Person)
    (hdiv : law.origin.isDivine = true) :
    isBoundByLaw law p = true := by
  simp [isBoundByLaw, hdiv]

/-- Merely ecclesiastical law does not bind non-Catholics (c. 11). -/
theorem ecclesiastical_law_not_binding_non_catholic (law : CanonicalLaw) (p : Person)
    (hecc : law.origin = .merelyEcclesiastical) (hnc : p.isCatholic = false) :
    isBoundByLaw law p = false := by
  simp [isBoundByLaw, hecc, LawOrigin.isDivine, hnc]

/-- Merely ecclesiastical law does not bind a person lacking sufficient use of reason (c. 11). -/
theorem ecclesiastical_law_requires_use_of_reason (law : CanonicalLaw) (p : Person)
    (hecc : law.origin = .merelyEcclesiastical) (hreason : p.hasUseOfReason = false) :
    isBoundByLaw law p = false := by
  simp [isBoundByLaw, hecc, LawOrigin.isDivine, hreason]

/-- Absent an express provision otherwise, merely ecclesiastical law does not bind anyone
under 7 years of age (c. 11). -/
theorem ecclesiastical_law_not_binding_under_seven (law : CanonicalLaw) (p : Person)
    (hecc : law.origin = .merelyEcclesiastical)
    (hnoexc : law.expressAgeException = none)
    (hage : p.age < 7) :
    isBoundByLaw law p = false := by
  have hnotge : ¬ (p.age ≥ 7) := by omega
  simp [isBoundByLaw, hecc, LawOrigin.isDivine, hnoexc, hnotge]

/-- For a standard merely ecclesiastical law (no express age exception), `isBoundByLaw`
coincides exactly with `Person.boundByEcclesiasticalLaw` (c. 11). -/
theorem ecclesiastical_law_eq_boundByEcclesiasticalLaw (law : CanonicalLaw) (p : Person)
    (hecc : law.origin = .merelyEcclesiastical)
    (hnoexc : law.expressAgeException = none) :
    isBoundByLaw law p = p.boundByEcclesiasticalLaw := by
  simp [isBoundByLaw, hecc, LawOrigin.isDivine, hnoexc, Person.boundByEcclesiasticalLaw]

/-- Under c. 10, a law that does not *expressly* establish nullity or incapacity never
invalidates an act. -/
theorem canon10_non_express_law_never_invalidates (law : CanonicalLaw) (p : Person)
    (hnoexp : law.expresslyInvalidating = false) :
    (outcomeOfViolatingLaw law p).validity = .valid := by
  unfold outcomeOfViolatingLaw CanonicalLaw.actsAsInvalidating
  cases hb : isBoundByLaw law p <;> simp [hnoexp, ActOutcome.validLicit, ActOutcome.validIllicit]

/-- A merely prohibitory law preserves validity even when violated by a bound subject (c. 10). -/
theorem canon10_prohibitory_law_preserves_validity (law : CanonicalLaw) (p : Person)
    (hprohib : law.effect = .merelyProhibitory) :
    (outcomeOfViolatingLaw law p).validity = .valid := by
  have hne : (law.effect != .merelyProhibitory) = false := by rw [hprohib]; rfl
  unfold outcomeOfViolatingLaw CanonicalLaw.actsAsInvalidating
  cases hb : isBoundByLaw law p <;> simp [hne, ActOutcome.validLicit, ActOutcome.validIllicit]

/-- Violating an expressly invalidating or disqualifying law by a bound subject yields
an invalid (and illicit) act (c. 10). -/
theorem canon10_express_invalidating_law_invalidates_bound (law : CanonicalLaw) (p : Person)
    (hbound : isBoundByLaw law p = true)
    (hexp : law.expresslyInvalidating = true)
    (hne : law.effect ≠ .merelyProhibitory) :
    outcomeOfViolatingLaw law p = ActOutcome.invalidIllicit := by
  have hneBool : (law.effect != .merelyProhibitory) = true := by
    cases he : law.effect
    · exact absurd he hne
    · rfl
    · rfl
  simp [outcomeOfViolatingLaw, CanonicalLaw.actsAsInvalidating, hbound, hexp, hneBool]

/-! ## Section 2: Canonical Age & Majority (cc. 97–98) -/

/-- Canonical age classification of a physical person (c. 97 §§1–2). -/
inductive AgeCategory where
  /-- Before completion of the 7th year (`age < 7`): infant, *non sui compos* (c. 97 §2). -/
  | infant
  /-- Completed 7th year but below 18th (`7 ≤ age < 18`): non-infant minor (c. 97 §§1–2). -/
  | nonInfantMinor
  /-- Completed 18th year (`age ≥ 18`): major (c. 97 §1). -/
  | major
  deriving DecidableEq, Repr, BEq

/-- Classifies a physical person's canonical age category under c. 97. -/
def ageCategory (p : Person) : AgeCategory :=
  if p.age < 7 then .infant
  else if p.age < 18 then .nonInfantMinor
  else .major

/-- Under c. 97 §2, a person is presumed to possess the use of reason upon completing
the 7th year of age, and is *non sui compos* before that age. -/
def presumedUseOfReason (p : Person) : Bool :=
  decide (p.age ≥ 7)

/-- Under c. 98 §1, a person who has reached majority (and has use of reason) has the
full exercise of his or her rights. -/
def hasFullExerciseOfRights (p : Person) : Bool :=
  p.isMajor && p.hasUseOfReason

theorem major_iff_not_minor (p : Person) : p.isMajor = !p.isMinor := by
  unfold Person.isMajor Person.isMinor
  by_cases h : p.age ≥ 18
  · have hlt : ¬ (p.age < 18) := by omega
    simp [h, hlt]
  · have hlt : p.age < 18 := by omega
    simp [h, hlt]

theorem infant_implies_minor (p : Person) (h : p.isInfant = true) :
    p.isMinor = true := by
  unfold Person.isInfant Person.isMinor at *
  have hlt7 : p.age < 7 := of_decide_eq_true h
  have hlt18 : p.age < 18 := by omega
  exact decide_eq_true hlt18

theorem infant_not_major (p : Person) (h : p.isInfant = true) :
    p.isMajor = false := by
  rw [major_iff_not_minor, infant_implies_minor p h]
  rfl

theorem major_not_infant (p : Person) (h : p.isMajor = true) :
    p.isInfant = false := by
  unfold Person.isMajor Person.isInfant at *
  have hge18 : p.age ≥ 18 := of_decide_eq_true h
  have hnotlt7 : ¬ (p.age < 7) := by omega
  exact decide_eq_false hnotlt7

theorem infant_not_presumed_reason (p : Person) (h : p.isInfant = true) :
    presumedUseOfReason p = false := by
  unfold Person.isInfant presumedUseOfReason at *
  have hlt7 : p.age < 7 := of_decide_eq_true h
  have hnotge7 : ¬ (p.age ≥ 7) := by omega
  exact decide_eq_false hnotge7

theorem infant_not_bound_by_ecclesiastical_law (p : Person) (h : p.isInfant = true) :
    p.boundByEcclesiasticalLaw = false := by
  unfold Person.isInfant Person.boundByEcclesiasticalLaw at *
  have hlt7 : p.age < 7 := of_decide_eq_true h
  have hnotge7 : ¬ (p.age ≥ 7) := by omega
  simp [hnotge7]

theorem ageCategory_infant_iff (p : Person) :
    ageCategory p = .infant ↔ p.isInfant = true := by
  unfold ageCategory Person.isInfant
  by_cases h7 : p.age < 7
  · simp [h7]
  · by_cases h18 : p.age < 18 <;> simp [h7, h18]

theorem ageCategory_major_iff (p : Person) :
    ageCategory p = .major ↔ p.isMajor = true := by
  unfold ageCategory Person.isMajor
  by_cases h7 : p.age < 7
  · have hnot18 : ¬ (p.age ≥ 18) := by omega
    simp [h7, hnot18]
  · by_cases h18 : p.age < 18
    · have hnot18 : ¬ (p.age ≥ 18) := by omega
      simp [h7, h18, hnot18]
    · have hge18 : p.age ≥ 18 := by omega
      simp [h7, h18, hge18]

theorem ageCategory_nonInfantMinor_iff (p : Person) :
    ageCategory p = .nonInfantMinor ↔ p.age ≥ 7 ∧ p.age < 18 := by
  unfold ageCategory
  by_cases h7 : p.age < 7
  · have hnotge7 : ¬ (p.age ≥ 7) := by omega
    simp [h7, hnotge7]
  · have hge7 : p.age ≥ 7 := by omega
    by_cases h18 : p.age < 18 <;> simp [h7, h18, hge7]

/-! ## Section 3: Dispensation Norms (cc. 85–90) -/

/-- Sufficiency of the canonical cause for granting a dispensation (c. 90 §§1–2). -/
inductive CauseSufficiency where
  /-- Just and reasonable cause proportionate to the gravity of the law (c. 90 §1). -/
  | justAndReasonable
  /-- Doubt about the sufficiency of the cause (c. 90 §2: valid and licit). -/
  | doubtful
  /-- Absent or manifestly insufficient cause (c. 90 §1: illicit, and invalid unless by legislator/superior). -/
  | absent
  deriving DecidableEq, Repr, BEq

/-- Context for evaluating a singular dispensation request under cc. 85–90. -/
structure DispensationRequest where
  law : CanonicalLaw
  granter : AuthorityLevel
  /-- True iff the granter is the legislator of the law or the legislator's superior (c. 90 §1). -/
  isLegislatorOrSuperior : Bool
  /-- True iff dispensing power was expressly granted or delegated for this law (cc. 85, 89). -/
  expresslyDelegated : Bool
  /-- Sufficiency of the cause motivating the dispensation (c. 90). -/
  cause : CauseSufficiency
  /-- True iff recourse to the Holy See is difficult and delay entails danger of grave harm (c. 87 §2). -/
  urgentRecourseDifficulty : Bool
  /-- True iff the Holy See is accustomed to dispense from this law (c. 87 §2). -/
  holySeeAccustomedToDispense : Bool
  deriving DecidableEq, Repr, BEq

/-- Under cc. 85–86, a law is susceptible of dispensation only if it is merely ecclesiastical
(not divine) and does not define essentially constitutive elements of a juridic institute or act. -/
def isLawDispensable (law : CanonicalLaw) : Bool :=
  !law.origin.isDivine && !law.constitutive

/-- Evaluates whether the granter holds competence to dispense from `req.law` (cc. 85, 87–89). -/
def hasDispensingCompetence (req : DispensationRequest) : Bool :=
  if req.granter == .apostolicSee then
    true
  else if req.expresslyDelegated then
    true
  else if req.granter.atLeast .localOrdinary &&
      req.law.domain == .disciplinary &&
      req.law.reservedTo == some .apostolicSee &&
      req.urgentRecourseDifficulty &&
      req.holySeeAccustomedToDispense then
    -- c. 87 §2 emergency faculty of any ordinary for disciplinary laws ("iisdem legibus")
    true
  else
    let reservationSatisfied :=
      match req.law.reservedTo with
      | none => true
      | some resAuth => req.granter.atLeast resAuth
    reservationSatisfied &&
      req.granter.atLeast .diocesanBishop &&
      (req.law.domain == .disciplinary)

/-- Evaluates validity and liceity of a dispensation under cc. 85–90. -/
def evaluateDispensation (req : DispensationRequest) : ActOutcome :=
  if !isLawDispensable req.law then
    ActOutcome.invalidIllicit
  else if !hasDispensingCompetence req then
    ActOutcome.invalidIllicit
  else
    match req.cause with
    | .justAndReasonable => ActOutcome.validLicit
    | .doubtful => ActOutcome.validLicit
    | .absent =>
      if req.isLegislatorOrSuperior then
        ActOutcome.validIllicit
      else
        ActOutcome.invalidIllicit

/-- Divine law (natural or positive) is never subject to ecclesiastical dispensation (c. 85). -/
theorem divine_law_never_dispensable (req : DispensationRequest)
    (hdiv : req.law.origin.isDivine = true) :
    (evaluateDispensation req).validity = .invalid := by
  simp [evaluateDispensation, isLawDispensable, hdiv, ActOutcome.invalidIllicit]

/-- Laws defining essentially constitutive elements of juridic institutes or acts are never
subject to dispensation (c. 86). -/
theorem constitutive_law_never_dispensable (req : DispensationRequest)
    (hconst : req.law.constitutive = true) :
    (evaluateDispensation req).validity = .invalid := by
  simp [evaluateDispensation, isLawDispensable, hconst, ActOutcome.invalidIllicit]

/-- A dispensation granted without a just and reasonable cause is always illicit (c. 90 §1). -/
theorem dispensation_without_cause_always_illicit (req : DispensationRequest)
    (habs : req.cause = .absent) :
    (evaluateDispensation req).liceity = .illicit := by
  unfold evaluateDispensation
  split
  · rfl
  · split
    · rfl
    · rw [habs]
      cases req.isLegislatorOrSuperior <;> rfl

/-- When granted without a just and reasonable cause by anyone other than the legislator or
his superior, a dispensation is both invalid and illicit (c. 90 §1). -/
theorem dispensation_without_cause_by_subordinate_invalid (req : DispensationRequest)
    (habs : req.cause = .absent)
    (hsub : req.isLegislatorOrSuperior = false) :
    evaluateDispensation req = ActOutcome.invalidIllicit := by
  unfold evaluateDispensation
  split
  · rfl
  · split
    · rfl
    · simp [habs, hsub]

/-- When granted without a just and reasonable cause by the legislator or his superior
(for a dispensable law within competence), the dispensation is valid yet illicit (c. 90 §1). -/
theorem dispensation_without_cause_by_legislator_valid_yet_illicit (req : DispensationRequest)
    (hdisp : isLawDispensable req.law = true)
    (hcomp : hasDispensingCompetence req = true)
    (habs : req.cause = .absent)
    (hleg : req.isLegislatorOrSuperior = true) :
    evaluateDispensation req = ActOutcome.validIllicit := by
  simp [evaluateDispensation, hdisp, hcomp, habs, hleg]

/-- In doubt about the sufficiency of the cause, a dispensation by a competent authority from
a dispensable law is both valid and licit (c. 90 §2). -/
theorem dispensation_in_doubt_valid_and_licit (req : DispensationRequest)
    (hdisp : isLawDispensable req.law = true)
    (hcomp : hasDispensingCompetence req = true)
    (hdoubt : req.cause = .doubtful) :
    evaluateDispensation req = ActOutcome.validLicit := by
  simp [evaluateDispensation, hdisp, hcomp, hdoubt]

/-- Under c. 87 §1, a diocesan bishop cannot dispense from procedural or penal laws without
express delegation. -/
theorem diocesan_bishop_cannot_dispense_procedural_or_penal (req : DispensationRequest)
    (hbish : req.granter = .diocesanBishop)
    (hndel : req.expresslyDelegated = false)
    (hdom : req.law.domain ≠ .disciplinary) :
    (evaluateDispensation req).validity = .invalid := by
  have hdomBool : (req.law.domain == .disciplinary) = false := by
    cases hd : req.law.domain
    · exact absurd hd hdom
    · rfl
    · rfl
  have hnotSee : (req.granter == .apostolicSee) = false := by rw [hbish]; rfl
  have hcomp : hasDispensingCompetence req = false := by
    simp [hasDispensingCompetence, hnotSee, hndel, hdomBool]
  unfold evaluateDispensation
  cases hdisp : isLawDispensable req.law <;> simp [hcomp, ActOutcome.invalidIllicit]

/-- Under c. 87 §1, a diocesan bishop cannot dispense from a law specially reserved to
the Apostolic See without express delegation or c. 87 §2 urgency. -/
theorem diocesan_bishop_cannot_dispense_apostolic_reserved (req : DispensationRequest)
    (hbish : req.granter = .diocesanBishop)
    (hndel : req.expresslyDelegated = false)
    (hnurg : req.urgentRecourseDifficulty = false)
    (hres : req.law.reservedTo = some .apostolicSee) :
    (evaluateDispensation req).validity = .invalid := by
  have hnotSee : (req.granter == .apostolicSee) = false := by rw [hbish]; rfl
  have hnotAtLeastSee : req.granter.atLeast .apostolicSee = false := by rw [hbish]; rfl
  have hcomp : hasDispensingCompetence req = false := by
    simp [hasDispensingCompetence, hnotSee, hndel, hnurg, hres, hnotAtLeastSee]
  unfold evaluateDispensation
  cases hdisp : isLawDispensable req.law <;> simp [hcomp, ActOutcome.invalidIllicit]

/-- Under c. 89, a pastor (or lower priest) cannot dispense from a law unless expressly
delegated to do so. -/
theorem pastor_cannot_dispense_without_express_grant (req : DispensationRequest)
    (hlow : req.granter ≤ .pastor)
    (hndel : req.expresslyDelegated = false) :
    (evaluateDispensation req).validity = .invalid := by
  have hnotSee : (req.granter == .apostolicSee) = false := by
    cases hg : req.granter <;> rw [hg] at hlow <;> first | rfl | exact absurd hlow (by decide)
  have hnotOrd : req.granter.atLeast .localOrdinary = false := by
    cases hg : req.granter <;> rw [hg] at hlow <;> first | rfl | exact absurd hlow (by decide)
  have hnotBish : req.granter.atLeast .diocesanBishop = false := by
    cases hg : req.granter <;> rw [hg] at hlow <;> first | rfl | exact absurd hlow (by decide)
  have hcomp : hasDispensingCompetence req = false := by
    simp [hasDispensingCompetence, hnotSee, hndel, hnotOrd, hnotBish]
  unfold evaluateDispensation
  cases hdisp : isLawDispensable req.law <;> simp [hcomp, ActOutcome.invalidIllicit]

/-- Under c. 87 §2, when recourse to the Holy See is difficult with danger of grave harm
in delay and the Holy See is accustomed to dispense, a Local Ordinary validly and licitly
dispenses from a dispensable Apostolic-See-reserved disciplinary law given a just cause. -/
theorem ordinary_urgent_dispensation_canon87_2 (req : DispensationRequest)
    (hdisp : isLawDispensable req.law = true)
    (hord : req.granter.atLeast .localOrdinary = true)
    (hdom : req.law.domain = .disciplinary)
    (hres : req.law.reservedTo = some .apostolicSee)
    (hurg : req.urgentRecourseDifficulty = true)
    (hacc : req.holySeeAccustomedToDispense = true)
    (hcause : req.cause = .justAndReasonable) :
    evaluateDispensation req = ActOutcome.validLicit := by
  have hdomBool : (req.law.domain == .disciplinary) = true := by rw [hdom]; rfl
  have hresBool : (req.law.reservedTo == some .apostolicSee) = true := by rw [hres]; rfl
  have hcomp : hasDispensingCompetence req = true := by
    unfold hasDispensingCompetence
    split
    · rfl
    · split
      · rfl
      · simp [hord, hdomBool, hresBool, hurg, hacc]
  simp [evaluateDispensation, hdisp, hcomp, hcause]

/-! ## Section 4: Juridic Acts (cc. 124–126) -/

/-- Canonical status of a juridic act (cc. 124–126), capturing the distinction between
nullity (`invalid`), full stability (`valid`), and valid-yet-rescindable acts
(`validRescindable`, cc. 125 §2, 126). -/
inductive JuridicActStatus where
  | valid
  | validRescindable
  | invalid
  deriving DecidableEq, Repr, BEq

namespace JuridicActStatus

/-- Projects a juridic act status onto its canonical validity. -/
def toValidity : JuridicActStatus → Validity
  | .valid => .valid
  | .validRescindable => .valid
  | .invalid => .invalid

/-- Returns `true` iff the act is valid *ipso iure* yet subject to judicial rescission (c. 125 §2). -/
def isRescindable : JuridicActStatus → Bool
  | .validRescindable => true
  | .valid => false
  | .invalid => false

end JuridicActStatus

/-- Factual elements governing the validity and rescindability of a juridic act (cc. 124–126). -/
structure JuridicActContext where
  /-- Legal capacity of the acting person (c. 124 §1). -/
  agentCapable : Bool
  /-- Presence of elements that essentially constitute the act (c. 124 §1). -/
  hasEssentialElements : Bool
  /-- Observance of formalities and requirements prescribed for validity (c. 124 §1). -/
  hasRequiredFormalities : Bool
  /-- External force inflicted on a person unable to resist it in any way (c. 125 §1). -/
  irresistibleExternalForce : Bool
  /-- Grave fear unjustly inflicted (c. 125 §2). -/
  graveUnjustFear : Bool
  /-- Malice / fraud (*dolus*) inducing the act (c. 125 §2). -/
  fraud : Bool
  /-- Ignorance or error concerning the substance of the act or a condition *sine qua non* (c. 126). -/
  substantialErrorOrSineQuaNon : Bool
  /-- Accidental ignorance or error giving rise to a rescissory action (c. 126). -/
  accidentalErrorWithRescission : Bool
  /-- True when special law expressly invalidates the act for grave fear or fraud
  (c. 125 §2 "unless the law provides otherwise", e.g., cc. 1098, 1103). -/
  lawInvalidatesFearOrFraud : Bool
  deriving DecidableEq, Repr, BEq

/-- Evaluates the canonical status of a juridic act under cc. 124–126. -/
def evaluateJuridicAct (ctx : JuridicActContext) : JuridicActStatus :=
  if !ctx.agentCapable || !ctx.hasEssentialElements || !ctx.hasRequiredFormalities then
    .invalid
  else if ctx.irresistibleExternalForce then
    .invalid
  else if ctx.substantialErrorOrSineQuaNon then
    .invalid
  else if (ctx.graveUnjustFear || ctx.fraud) && ctx.lawInvalidatesFearOrFraud then
    .invalid
  else if ctx.graveUnjustFear || ctx.fraud || ctx.accidentalErrorWithRescission then
    .validRescindable
  else
    .valid

theorem juridicAct_requires_capacity (ctx : JuridicActContext)
    (h : ctx.agentCapable = false) :
    evaluateJuridicAct ctx = .invalid := by
  simp [evaluateJuridicAct, h]

theorem juridicAct_requires_essential_elements (ctx : JuridicActContext)
    (h : ctx.hasEssentialElements = false) :
    evaluateJuridicAct ctx = .invalid := by
  simp [evaluateJuridicAct, h]

theorem juridicAct_requires_formalities (ctx : JuridicActContext)
    (h : ctx.hasRequiredFormalities = false) :
    evaluateJuridicAct ctx = .invalid := by
  simp [evaluateJuridicAct, h]

/-- Under c. 125 §1, an act placed out of irresistible external force is always null
(considered never to have taken place). -/
theorem irresistible_force_yields_nullity (ctx : JuridicActContext)
    (h : ctx.irresistibleExternalForce = true) :
    evaluateJuridicAct ctx = .invalid := by
  unfold evaluateJuridicAct
  split
  · rfl
  · rfl

/-- Under c. 126, an act placed out of ignorance or error concerning its substance or a
condition *sine qua non* is always invalid. -/
theorem substantial_error_yields_nullity (ctx : JuridicActContext)
    (h : ctx.substantialErrorOrSineQuaNon = true) :
    evaluateJuridicAct ctx = .invalid := by
  unfold evaluateJuridicAct
  split
  · rfl
  · split
    · rfl
    · rfl

/-- Under c. 125 §2, absent special invalidating law, an act placed out of grave unjustly
inflicted fear (with c. 124 §1 elements intact and no irresistible force or substantial error)
is valid yet rescindable by judicial sentence. -/
theorem grave_fear_valid_but_rescindable (ctx : JuridicActContext)
    (hcap : ctx.agentCapable = true)
    (hess : ctx.hasEssentialElements = true)
    (hform : ctx.hasRequiredFormalities = true)
    (hforce : ctx.irresistibleExternalForce = false)
    (herr : ctx.substantialErrorOrSineQuaNon = false)
    (hdefault : ctx.lawInvalidatesFearOrFraud = false)
    (hfear : ctx.graveUnjustFear = true) :
    evaluateJuridicAct ctx = .validRescindable ∧
    (evaluateJuridicAct ctx).toValidity = .valid ∧
    (evaluateJuridicAct ctx).isRescindable = true := by
  simp [evaluateJuridicAct, hcap, hess, hform, hforce, herr, hdefault, hfear,
    JuridicActStatus.toValidity, JuridicActStatus.isRescindable]

/-- Under c. 125 §2, absent special invalidating law, an act induced by fraud (*dolus*)
(with c. 124 §1 elements intact and no irresistible force or substantial error)
is valid yet rescindable. -/
theorem fraud_valid_but_rescindable (ctx : JuridicActContext)
    (hcap : ctx.agentCapable = true)
    (hess : ctx.hasEssentialElements = true)
    (hform : ctx.hasRequiredFormalities = true)
    (hforce : ctx.irresistibleExternalForce = false)
    (herr : ctx.substantialErrorOrSineQuaNon = false)
    (hdefault : ctx.lawInvalidatesFearOrFraud = false)
    (hfraud : ctx.fraud = true) :
    evaluateJuridicAct ctx = .validRescindable ∧
    (evaluateJuridicAct ctx).toValidity = .valid ∧
    (evaluateJuridicAct ctx).isRescindable = true := by
  simp [evaluateJuridicAct, hcap, hess, hform, hforce, herr, hdefault, hfraud,
    JuridicActStatus.toValidity, JuridicActStatus.isRescindable]

/-- Under c. 125 §2 ("unless the law provides otherwise"), when special law expressly
invalidates acts placed out of grave fear or fraud, such an act is null. -/
theorem fear_or_fraud_invalid_when_law_specifies (ctx : JuridicActContext)
    (hvitiated : ctx.graveUnjustFear = true ∨ ctx.fraud = true)
    (hspec : ctx.lawInvalidatesFearOrFraud = true) :
    evaluateJuridicAct ctx = .invalid := by
  have hv : (ctx.graveUnjustFear || ctx.fraud) = true := by
    rcases hvitiated with h | h <;> simp [h]
  unfold evaluateJuridicAct
  split
  · rfl
  · split
    · rfl
    · split
      · rfl
      · simp [hv, hspec]

/-- A juridic act fulfilling c. 124 §1 with no vitiating defects is unconditionally valid. -/
theorem sound_juridicAct_valid (ctx : JuridicActContext)
    (hcap : ctx.agentCapable = true)
    (hess : ctx.hasEssentialElements = true)
    (hform : ctx.hasRequiredFormalities = true)
    (hforce : ctx.irresistibleExternalForce = false)
    (hfear : ctx.graveUnjustFear = false)
    (hfraud : ctx.fraud = false)
    (herr : ctx.substantialErrorOrSineQuaNon = false)
    (hacc : ctx.accidentalErrorWithRescission = false) :
    evaluateJuridicAct ctx = .valid := by
  simp [evaluateJuridicAct, hcap, hess, hform, hforce, hfear, hfraud, herr, hacc]

/-! ## Section 5: Consanguinity & Affinity over an Explicit Pedigree Model (cc. 108–109) -/

/-- Explicit biological pedigree recording parent-child descent (`parentOf p c` means `p`
is a biological parent of `c`). -/
structure Pedigree where
  parentOf : Nat → Nat → Prop

/-- `AncestorDist ped anc desc d` means `anc` is an ancestor of `desc` at exact
generation distance `d` in `ped`. -/
inductive AncestorDist (ped : Pedigree) : Nat → Nat → Nat → Prop where
  | zero (x : Nat) : AncestorDist ped x x 0
  | step {anc p desc d : Nat} :
      AncestorDist ped anc p d →
      ped.parentOf p desc →
      AncestorDist ped anc desc (d + 1)

theorem AncestorDist.trans {ped : Pedigree} {a b c d1 d2 : Nat}
    (h1 : AncestorDist ped a b d1) (h2 : AncestorDist ped b c d2) :
    AncestorDist ped a c (d1 + d2) := by
  induction h2 with
  | zero => exact h1
  | step _ hpar ih => exact .step ih hpar

theorem AncestorDist.eq_of_zero {ped : Pedigree} {a b : Nat}
    (h : AncestorDist ped a b 0) : a = b := by
  cases h
  rfl

/-- A pedigree is acyclic if no person is a strict ancestor of themselves. -/
def Pedigree.IsAcyclic (ped : Pedigree) : Prop :=
  ∀ x d, AncestorDist ped x x d → d = 0

/-- Direct-line consanguinity of degree `d` (c. 108 §2): one person descends strictly from
the other across `d ≥ 1` generations. -/
def DirectConsanguinity (ped : Pedigree) (a b : Nat) (d : Nat) : Prop :=
  d ≥ 1 ∧ (AncestorDist ped a b d ∨ AncestorDist ped b a d)

/-- `AreDirectlyRelated ped a b` holds when `a` and `b` stand in the direct line of
consanguinity at some degree `d ≥ 1`. -/
def AreDirectlyRelated (ped : Pedigree) (a b : Nat) : Prop :=
  ∃ d, DirectConsanguinity ped a b d

/-- Collateral-line consanguinity of degree `d` (c. 108 §3): `a` and `b` are distinct,
neither descends from the other, and both descend from a common ancestor `c` at positive
generation distances `d1 ≥ 1` and `d2 ≥ 1` with Roman degree `d = d1 + d2`. -/
def CollateralConsanguinity (ped : Pedigree) (a b : Nat) (d : Nat) : Prop :=
  a ≠ b ∧
  ¬ AreDirectlyRelated ped a b ∧
  ∃ c d1 d2, d1 ≥ 1 ∧ d2 ≥ 1 ∧
    AncestorDist ped c a d1 ∧ AncestorDist ped c b d2 ∧
    d = d1 + d2

/-- Canonical consanguinity relation over an explicit pedigree (c. 108 §§1–3). -/
def Consanguinity (ped : Pedigree) (a b : Nat) (rel : KinshipRelation) : Prop :=
  match rel.line with
  | .direct => DirectConsanguinity ped a b rel.degree
  | .collateral => CollateralConsanguinity ped a b rel.degree

theorem directConsanguinity_symm {ped : Pedigree} {a b d : Nat}
    (h : DirectConsanguinity ped a b d) :
    DirectConsanguinity ped b a d :=
  ⟨h.1, h.2.symm⟩

theorem areDirectlyRelated_symm {ped : Pedigree} {a b : Nat}
    (h : AreDirectlyRelated ped a b) :
    AreDirectlyRelated ped b a :=
  let ⟨d, hd⟩ := h
  ⟨d, directConsanguinity_symm hd⟩

theorem collateralConsanguinity_symm {ped : Pedigree} {a b d : Nat}
    (h : CollateralConsanguinity ped a b d) :
    CollateralConsanguinity ped b a d := by
  rcases h with ⟨hne, hndir, c, d1, d2, hd1, hd2, ha, hb, hdeg⟩
  refine ⟨hne.symm, fun hba => hndir (areDirectlyRelated_symm hba), c, d2, d1, hd2, hd1, hb, ha, ?_⟩
  omega

/-- **Symmetry of consanguinity (c. 108)**: consanguinity in any line and degree is symmetric. -/
theorem consanguinity_symm {ped : Pedigree} {a b : Nat} {rel : KinshipRelation}
    (h : Consanguinity ped a b rel) :
    Consanguinity ped b a rel := by
  cases rel with
  | mk line deg =>
    cases line with
    | direct => exact directConsanguinity_symm h
    | collateral => exact collateralConsanguinity_symm h

theorem consanguinity_symm_iff (ped : Pedigree) (a b : Nat) (rel : KinshipRelation) :
    Consanguinity ped a b rel ↔ Consanguinity ped b a rel :=
  ⟨consanguinity_symm, consanguinity_symm⟩

/-- **Direct-line degree invariant (c. 108 §2)**: every direct-line consanguinity has degree ≥ 1. -/
theorem direct_consanguinity_degree_ge_one {ped : Pedigree} {a b d : Nat}
    (h : Consanguinity ped a b ⟨.direct, d⟩) :
    d ≥ 1 :=
  h.1

/-- **Collateral-line degree invariant (c. 108 §3)**: every collateral-line consanguinity has
degree ≥ 2 (closest collateral relatives are siblings in the 2nd degree). -/
theorem collateral_consanguinity_degree_ge_two {ped : Pedigree} {a b d : Nat}
    (h : Consanguinity ped a b ⟨.collateral, d⟩) :
    d ≥ 2 := by
  rcases h with ⟨_, _, _, d1, d2, hd1, hd2, _, _, hdeg⟩
  dsimp only at hdeg
  omega

/-- Every pedigree consanguinity relation satisfies `KinshipRelation.isWellFormed`. -/
theorem consanguinity_wellFormed {ped : Pedigree} {a b : Nat} {rel : KinshipRelation}
    (h : Consanguinity ped a b rel) :
    rel.isWellFormed = true := by
  cases rel with
  | mk line deg =>
    cases line with
    | direct =>
      have hge := direct_consanguinity_degree_ge_one h
      simp [KinshipRelation.isWellFormed, hge]
    | collateral =>
      have hge := collateral_consanguinity_degree_ge_two h
      simp [KinshipRelation.isWellFormed, hge]

/-- **Non-overlap of direct and collateral lines (c. 108)**: two persons can never be
simultaneously related in the direct line and in the collateral line. -/
theorem direct_collateral_disjoint {ped : Pedigree} {a b d1 d2 : Nat} :
    ¬ (Consanguinity ped a b ⟨.direct, d1⟩ ∧ Consanguinity ped a b ⟨.collateral, d2⟩) := by
  rintro ⟨hdir, hcol⟩
  exact hcol.2.1 ⟨d1, hdir⟩

/-- In an acyclic pedigree, no person is consanguineous with themselves in any line or degree. -/
theorem consanguinity_irrefl {ped : Pedigree} (hacyc : ped.IsAcyclic) (x : Nat)
    (rel : KinshipRelation) :
    ¬ Consanguinity ped x x rel := by
  cases rel with
  | mk line deg =>
    cases line with
    | direct =>
      rintro ⟨hge, hpath | hpath⟩
      · have h0 := hacyc x deg hpath
        dsimp only at hge
        omega
      · have h0 := hacyc x deg hpath
        dsimp only at hge
        omega
    | collateral =>
      rintro ⟨hne, _⟩
      exact hne rfl

/-- Bridge theorem linking pedigree descent to the Roman-method computation `romanConsanguinity`
in `CanonLaw.Basic` (c. 108 §2). -/
theorem romanConsanguinity_of_direct {ped : Pedigree} {a b d : Nat}
    (hge : d ≥ 1) (hpath : AncestorDist ped a b d) :
    romanConsanguinity 0 d = some ⟨.direct, d⟩ ∧ Consanguinity ped a b ⟨.direct, d⟩ := by
  cases d with
  | zero => omega
  | succ n =>
    exact ⟨rfl, ⟨hge, Or.inl hpath⟩⟩

/-- Bridge theorem linking pedigree common-ancestor descent to `romanConsanguinity` (c. 108 §3). -/
theorem romanConsanguinity_of_collateral {ped : Pedigree} {a b c d1 d2 : Nat}
    (hne : a ≠ b) (hndir : ¬ AreDirectlyRelated ped a b)
    (hd1 : d1 ≥ 1) (hd2 : d2 ≥ 1)
    (ha : AncestorDist ped c a d1) (hb : AncestorDist ped c b d2) :
    romanConsanguinity d1 d2 = some ⟨.collateral, d1 + d2⟩ ∧
    Consanguinity ped a b ⟨.collateral, d1 + d2⟩ := by
  cases d1 with
  | zero => omega
  | succ m =>
    cases d2 with
    | zero => omega
    | succ n =>
      exact ⟨rfl, ⟨hne, hndir, c, m + 1, n + 1, hd1, hd2, ha, hb, rfl⟩⟩

/-- Parent and child are consanguineous in the 1st degree of the direct line (c. 108 §2). -/
theorem parent_child_first_degree_direct {ped : Pedigree} {p c : Nat}
    (hpar : ped.parentOf p c) :
    Consanguinity ped p c ⟨.direct, 1⟩ :=
  ⟨Nat.le_refl 1, Or.inl (.step (.zero p) hpar)⟩

/-- Grandparent and grandchild are consanguineous in the 2nd degree of the direct line (c. 108 §2). -/
theorem grandparent_grandchild_second_degree_direct {ped : Pedigree} {g p c : Nat}
    (h1 : ped.parentOf g p) (h2 : ped.parentOf p c) :
    Consanguinity ped g c ⟨.direct, 2⟩ :=
  ⟨Nat.le_succ 1, Or.inl (.step (.step (.zero g) h1) h2)⟩

/-- Siblings (sharing a parent, distinct, not directly related) are consanguineous in the
2nd degree of the collateral line (c. 108 §3). -/
theorem siblings_second_degree_collateral {ped : Pedigree} {p a b : Nat}
    (hne : a ≠ b) (hndir : ¬ AreDirectlyRelated ped a b)
    (ha : ped.parentOf p a) (hb : ped.parentOf p b) :
    Consanguinity ped a b ⟨.collateral, 2⟩ :=
  ⟨hne, hndir, p, 1, 1, by omega, by omega,
    .step (.zero p) ha, .step (.zero p) hb, rfl⟩

/-- Uncle/aunt and niece/nephew (sharing a grandparent, one at distance 1 and one at distance 2)
are consanguineous in the 3rd degree of the collateral line (c. 108 §3). -/
theorem uncle_niece_third_degree_collateral {ped : Pedigree} {g u p n : Nat}
    (hne : u ≠ n) (hndir : ¬ AreDirectlyRelated ped u n)
    (h1 : ped.parentOf g u) (h2 : ped.parentOf g p) (h3 : ped.parentOf p n) :
    Consanguinity ped u n ⟨.collateral, 3⟩ :=
  ⟨hne, hndir, g, 1, 2, by omega, by omega,
    .step (.zero g) h1, .step (.step (.zero g) h2) h3, rfl⟩

/-- First cousins (sharing a grandparent, distinct, not directly related) are consanguineous
in the 4th degree of the collateral line (c. 108 §3). -/
theorem first_cousins_fourth_degree_collateral {ped : Pedigree} {g px py x y : Nat}
    (hne : x ≠ y) (hndir : ¬ AreDirectlyRelated ped x y)
    (h1 : ped.parentOf g px) (h2 : ped.parentOf px x)
    (h3 : ped.parentOf g py) (h4 : ped.parentOf py y) :
    Consanguinity ped x y ⟨.collateral, 4⟩ :=
  ⟨hne, hndir, g, 2, 2, by omega, by omega,
    .step (.step (.zero g) h1) h2, .step (.step (.zero g) h3) h4, rfl⟩

/-! ### Affinity over a Pedigree (c. 109) -/

/-- Record of a marriage between two persons for computing affinity (c. 109 §1). -/
structure MarriageBondRecord where
  spouse1 : Nat
  spouse2 : Nat
  isValid : Bool
  deriving DecidableEq, Repr, BEq

/-- Canonical affinity (c. 109 §§1–2): arises *only* from a valid marriage (`m.isValid = true`),
between one spouse and the blood relatives of the other spouse, in the exact same line and degree. -/
def Affinity (ped : Pedigree) (m : MarriageBondRecord) (x y : Nat)
    (rel : KinshipRelation) : Prop :=
  m.isValid = true ∧
  ((x = m.spouse1 ∧ Consanguinity ped m.spouse2 y rel) ∨
   (x = m.spouse2 ∧ Consanguinity ped m.spouse1 y rel) ∨
   (y = m.spouse1 ∧ Consanguinity ped m.spouse2 x rel) ∨
   (y = m.spouse2 ∧ Consanguinity ped m.spouse1 x rel))

/-- No affinity arises from an invalid marriage (c. 109 §1). -/
theorem affinity_requires_valid_marriage {ped : Pedigree} {m : MarriageBondRecord}
    {x y : Nat} {rel : KinshipRelation} (hinv : m.isValid = false) :
    ¬ Affinity ped m x y rel := by
  rintro ⟨hval, _⟩
  rw [hinv] at hval
  cases hval

/-- Affinity is symmetric between the spouse and the blood relative (c. 109 §1). -/
theorem affinity_symm {ped : Pedigree} {m : MarriageBondRecord}
    {x y : Nat} {rel : KinshipRelation} (h : Affinity ped m x y rel) :
    Affinity ped m y x rel := by
  rcases h with ⟨hval, h1 | h2 | h3 | h4⟩
  · exact ⟨hval, Or.inr (Or.inr (Or.inl h1))⟩
  · exact ⟨hval, Or.inr (Or.inr (Or.inr h2))⟩
  · exact ⟨hval, Or.inl h3⟩
  · exact ⟨hval, Or.inr (Or.inl h4)⟩

/-- Affinity preserves the exact line and degree invariants of consanguinity (c. 109 §2). -/
theorem affinity_wellFormed {ped : Pedigree} {m : MarriageBondRecord}
    {x y : Nat} {rel : KinshipRelation} (h : Affinity ped m x y rel) :
    rel.isWellFormed = true := by
  rcases h with ⟨_, ⟨_, hc⟩ | ⟨_, hc⟩ | ⟨_, hc⟩ | ⟨_, hc⟩⟩ <;>
    exact consanguinity_wellFormed hc

/-- *Affinitas non parit affinitatem* (c. 109 §1): affinity exists only between a spouse
and the blood relatives of the other spouse, not between two blood relatives of opposite spouses. -/
theorem affinity_only_involves_a_spouse {ped : Pedigree} {m : MarriageBondRecord}
    {x y : Nat} {rel : KinshipRelation}
    (hx1 : x ≠ m.spouse1) (hx2 : x ≠ m.spouse2)
    (hy1 : y ≠ m.spouse1) (hy2 : y ≠ m.spouse2) :
    ¬ Affinity ped m x y rel := by
  rintro ⟨_, ⟨h, _⟩ | ⟨h, _⟩ | ⟨h, _⟩ | ⟨h, _⟩⟩
  · exact hx1 h
  · exact hx2 h
  · exact hy1 h
  · exact hy2 h

/-! ### Executable Finite-Pedigree Roman Consanguinity Evaluator (c. 108) -/

/-- A concrete finite pedigree represented as a list of `(parent, child)` edges. -/
structure FinitePedigree where
  edges : List (Nat × Nat)
  deriving DecidableEq, Repr, BEq

namespace FinitePedigree

/-- Interprets a `FinitePedigree` as a relational `Pedigree`. -/
def toPedigree (fp : FinitePedigree) : Pedigree where
  parentOf p c := (p, c) ∈ fp.edges

/-- Lists all recorded biological parents of `child` in `fp`. -/
def parentsOf (fp : FinitePedigree) (child : Nat) : List Nat :=
  (fp.edges.filter (fun e => e.2 == child)).map Prod.fst

/-- Lists all ancestors of `x` at exact generation distance `d` in `fp`. -/
def ancestorsAtDepth (fp : FinitePedigree) : Nat → Nat → List Nat
  | 0, x => [x]
  | d + 1, x => (fp.parentsOf x).flatMap (fun p => fp.ancestorsAtDepth d p)

theorem mem_parentsOf_iff (fp : FinitePedigree) (p child : Nat) :
    p ∈ fp.parentsOf child ↔ (p, child) ∈ fp.edges := by
  unfold parentsOf
  simp only [List.mem_map, List.mem_filter, beq_iff_eq]
  constructor
  · rintro ⟨⟨a, b⟩, ⟨he, rfl⟩, rfl⟩
    exact he
  · intro he
    exact ⟨(p, child), ⟨he, rfl⟩, rfl⟩

/-- Exact soundness and completeness of `ancestorsAtDepth` with respect to `AncestorDist`. -/
theorem mem_ancestorsAtDepth_iff (fp : FinitePedigree) (d anc x : Nat) :
    anc ∈ fp.ancestorsAtDepth d x ↔ AncestorDist fp.toPedigree anc x d := by
  induction d generalizing x with
  | zero =>
    simp only [ancestorsAtDepth, List.mem_singleton]
    constructor
    · rintro rfl
      exact .zero anc
    · intro h
      exact (AncestorDist.eq_of_zero h)
  | succ d ih =>
    simp only [ancestorsAtDepth, List.mem_flatMap, mem_parentsOf_iff, ih]
    constructor
    · rintro ⟨p, hpar, hanc⟩
      exact .step hanc hpar
    · intro h
      cases h with
      | step hanc hpar =>
        exact ⟨_, hpar, hanc⟩

/-- Checks whether `a` and `b` stand in a direct-line relationship at generation distance `d`. -/
def hasDirectAt (fp : FinitePedigree) (d a b : Nat) : Bool :=
  (fp.ancestorsAtDepth d b).contains a || (fp.ancestorsAtDepth d a).contains b

/-- Checks whether `a` and `b` share a common ancestor at distances `d1` and `d2`. -/
def hasCommonAncestorAt (fp : FinitePedigree) (d1 d2 a b : Nat) : Bool :=
  (fp.ancestorsAtDepth d1 a).any (fun c => (fp.ancestorsAtDepth d2 b).contains c)

/-- Checks whether `a` and `b` share a common ancestor yielding collateral degree `deg`
within ancestor search depth `maxDepth`. -/
def hasCollateralAt (fp : FinitePedigree) (maxDepth deg a b : Nat) : Bool :=
  ((List.range maxDepth).map (· + 1)).any fun d1 =>
    decide (d1 < deg) &&
    decide (deg - d1 ≤ maxDepth) &&
    fp.hasCommonAncestorAt d1 (deg - d1) a b

/-- Computes the minimal canonical Roman consanguinity relation (c. 108) between `a` and `b`
searching up to `maxDepth` generations. Direct line takes canonical precedence over collateral
descent so direct and collateral lines never overlap. -/
def computeConsanguinity (fp : FinitePedigree) (maxDepth a b : Nat) : Option KinshipRelation :=
  match ((List.range maxDepth).map (· + 1)).find? (fun d => fp.hasDirectAt d a b) with
  | some d => some ⟨.direct, d⟩
  | none =>
    if a == b then none
    else
      match ((List.range (2 * maxDepth)).map (· + 2)).find?
          (fun deg => fp.hasCollateralAt maxDepth deg a b) with
      | some deg => some ⟨.collateral, deg⟩
      | none => none

theorem hasDirectAt_symm (fp : FinitePedigree) (d a b : Nat) :
    fp.hasDirectAt d a b = fp.hasDirectAt d b a := by
  unfold hasDirectAt
  exact Bool.or_comm _ _

theorem hasCommonAncestorAt_symm (fp : FinitePedigree) (d1 d2 a b : Nat) :
    fp.hasCommonAncestorAt d1 d2 a b = fp.hasCommonAncestorAt d2 d1 b a := by
  unfold hasCommonAncestorAt
  apply Bool.eq_iff_iff.mpr
  simp only [List.any_eq_true, List.contains_eq_mem, decide_eq_true_eq]
  constructor
  · rintro ⟨c, hc1, hc2⟩
    exact ⟨c, hc2, hc1⟩
  · rintro ⟨c, hc1, hc2⟩
    exact ⟨c, hc2, hc1⟩

theorem hasCollateralAt_symm (fp : FinitePedigree) (maxDepth deg a b : Nat) :
    fp.hasCollateralAt maxDepth deg a b = fp.hasCollateralAt maxDepth deg b a := by
  unfold hasCollateralAt
  apply Bool.eq_iff_iff.mpr
  simp only [List.any_eq_true, List.mem_map, List.mem_range, Bool.and_eq_true,
    decide_eq_true_eq]
  constructor
  · rintro ⟨d1, ⟨k, hk, rfl⟩, ⟨hlt, hle⟩, hcom⟩
    refine ⟨deg - (k + 1), ⟨deg - (k + 1) - 1, ?_, ?_⟩, ⟨?_, ?_⟩, ?_⟩
    · omega
    · omega
    · omega
    · omega
    · have hsub : deg - (deg - (k + 1)) = k + 1 := by omega
      rw [hsub, hasCommonAncestorAt_symm]
      exact hcom
  · rintro ⟨d1, ⟨k, hk, rfl⟩, ⟨hlt, hle⟩, hcom⟩
    refine ⟨deg - (k + 1), ⟨deg - (k + 1) - 1, ?_, ?_⟩, ⟨?_, ?_⟩, ?_⟩
    · omega
    · omega
    · omega
    · omega
    · have hsub : deg - (deg - (k + 1)) = k + 1 := by omega
      rw [hsub, hasCommonAncestorAt_symm]
      exact hcom

/-- **Symmetry of the executable Roman consanguinity evaluator (c. 108)**. -/
theorem computeConsanguinity_symm (fp : FinitePedigree) (maxDepth a b : Nat) :
    fp.computeConsanguinity maxDepth a b = fp.computeConsanguinity maxDepth b a := by
  unfold computeConsanguinity
  have hdir : (fun d => fp.hasDirectAt d a b) = (fun d => fp.hasDirectAt d b a) := by
    funext d
    exact fp.hasDirectAt_symm d a b
  have hcol : (fun deg => fp.hasCollateralAt maxDepth deg a b) =
      (fun deg => fp.hasCollateralAt maxDepth deg b a) := by
    funext deg
    exact fp.hasCollateralAt_symm maxDepth deg a b
  have hbeq : (a == b) = (b == a) := by
    apply Bool.eq_iff_iff.mpr
    simp only [beq_iff_eq]
    exact eq_comm
  rw [hdir, hcol, hbeq]

/-- Any direct-line result of `computeConsanguinity` has degree ≥ 1 (c. 108 §2). -/
theorem computeConsanguinity_direct_ge_one {fp : FinitePedigree} {maxDepth a b d : Nat}
    (h : fp.computeConsanguinity maxDepth a b = some ⟨.direct, d⟩) :
    d ≥ 1 := by
  unfold computeConsanguinity at h
  cases hf : ((List.range maxDepth).map (· + 1)).find? (fun d => fp.hasDirectAt d a b) with
  | some d0 =>
    rw [hf] at h
    dsimp only at h
    injection h with heq
    injection heq with _ hdeq
    subst hdeq
    have hmem := List.mem_of_find?_eq_some hf
    simp only [List.mem_map, List.mem_range] at hmem
    rcases hmem with ⟨k, _, rfl⟩
    omega
  | none =>
    rw [hf] at h
    dsimp only at h
    by_cases hab : a = b
    · subst hab
      simp at h
    · have hneq : (a == b) = false := beq_false_of_ne hab
      rw [hneq, ite_eq_right Bool.false_ne_true] at h
      cases hc : ((List.range (2 * maxDepth)).map (· + 2)).find?
          (fun deg => fp.hasCollateralAt maxDepth deg a b) with
      | none => rw [hc] at h; cases h
      | some deg => rw [hc] at h; cases h

/-- Any collateral-line result of `computeConsanguinity` has degree ≥ 2 (c. 108 §3). -/
theorem computeConsanguinity_collateral_ge_two {fp : FinitePedigree} {maxDepth a b deg : Nat}
    (h : fp.computeConsanguinity maxDepth a b = some ⟨.collateral, deg⟩) :
    deg ≥ 2 := by
  unfold computeConsanguinity at h
  cases hf : ((List.range maxDepth).map (· + 1)).find? (fun d => fp.hasDirectAt d a b) with
  | some d0 =>
    rw [hf] at h
    cases h
  | none =>
    rw [hf] at h
    dsimp only at h
    by_cases hab : a = b
    · subst hab
      simp at h
    · have hneq : (a == b) = false := beq_false_of_ne hab
      rw [hneq, ite_eq_right Bool.false_ne_true] at h
      cases hc : ((List.range (2 * maxDepth)).map (· + 2)).find?
          (fun deg => fp.hasCollateralAt maxDepth deg a b) with
      | none => rw [hc] at h; cases h
      | some deg0 =>
        rw [hc] at h
        dsimp only at h
        injection h with heq
        injection heq with _ hdeq
        subst hdeq
        have hmem := List.mem_of_find?_eq_some hc
        simp only [List.mem_map, List.mem_range] at hmem
        rcases hmem with ⟨k, _, rfl⟩
        omega

/-- Soundness of direct-line computation against the relational `DirectConsanguinity` model. -/
theorem computeConsanguinity_direct_sound {fp : FinitePedigree} {maxDepth a b d : Nat}
    (h : fp.computeConsanguinity maxDepth a b = some ⟨.direct, d⟩) :
    DirectConsanguinity fp.toPedigree a b d := by
  have hge := computeConsanguinity_direct_ge_one h
  unfold computeConsanguinity at h
  cases hf : ((List.range maxDepth).map (· + 1)).find? (fun d => fp.hasDirectAt d a b) with
  | some d0 =>
    rw [hf] at h
    dsimp only at h
    injection h with heq
    injection heq with _ hdeq
    subst hdeq
    have hpred := List.find?_some hf
    unfold hasDirectAt at hpred
    simp only [Bool.or_eq_true, List.contains_eq_mem, decide_eq_true_eq,
      mem_ancestorsAtDepth_iff] at hpred
    exact ⟨hge, hpred⟩
  | none =>
    rw [hf] at h
    dsimp only at h
    by_cases hab : a = b
    · subst hab
      simp at h
    · have hneq : (a == b) = false := beq_false_of_ne hab
      rw [hneq, ite_eq_right Bool.false_ne_true] at h
      cases hc : ((List.range (2 * maxDepth)).map (· + 2)).find?
          (fun deg => fp.hasCollateralAt maxDepth deg a b) with
      | none => rw [hc] at h; cases h
      | some deg => rw [hc] at h; cases h

/-- Soundness of collateral-line computation: whenever `computeConsanguinity` returns
`some ⟨.collateral, deg⟩`, `a ≠ b`, there is no direct descent within `maxDepth`, and
there exists a common ancestor at positive distances summing to `deg`. -/
theorem computeConsanguinity_collateral_sound {fp : FinitePedigree} {maxDepth a b deg : Nat}
    (h : fp.computeConsanguinity maxDepth a b = some ⟨.collateral, deg⟩) :
    a ≠ b ∧
    (∀ d, 1 ≤ d → d ≤ maxDepth → ¬ DirectConsanguinity fp.toPedigree a b d) ∧
    (∃ c d1 d2, d1 ≥ 1 ∧ d2 ≥ 1 ∧
      AncestorDist fp.toPedigree c a d1 ∧ AncestorDist fp.toPedigree c b d2 ∧
      deg = d1 + d2) := by
  unfold computeConsanguinity at h
  cases hf : ((List.range maxDepth).map (· + 1)).find? (fun d => fp.hasDirectAt d a b) with
  | some d0 =>
    rw [hf] at h
    cases h
  | none =>
    rw [hf] at h
    dsimp only at h
    by_cases hab : a = b
    · subst hab
      simp at h
    · have hneq : (a == b) = false := beq_false_of_ne hab
      rw [hneq, ite_eq_right Bool.false_ne_true] at h
      have hnodir : ∀ d, 1 ≤ d → d ≤ maxDepth → ¬ DirectConsanguinity fp.toPedigree a b d := by
        intro d h1 hle hdir
        have hmem : d ∈ (List.range maxDepth).map (· + 1) := by
          simp only [List.mem_map, List.mem_range]
          exact ⟨d - 1, by omega, by omega⟩
        have hfalse := List.find?_eq_none.mp hf d hmem
        have htrue : fp.hasDirectAt d a b = true := by
          unfold hasDirectAt
          simp only [Bool.or_eq_true, List.contains_eq_mem, decide_eq_true_eq,
            mem_ancestorsAtDepth_iff]
          exact hdir.2
        exact hfalse htrue
      cases hc : ((List.range (2 * maxDepth)).map (· + 2)).find?
          (fun deg => fp.hasCollateralAt maxDepth deg a b) with
      | none => rw [hc] at h; cases h
      | some deg0 =>
        rw [hc] at h
        dsimp only at h
        injection h with heq
        injection heq with _ hdeq
        subst hdeq
        have hpred := List.find?_some hc
        unfold hasCollateralAt hasCommonAncestorAt at hpred
        simp only [List.any_eq_true, List.mem_map, List.mem_range, Bool.and_eq_true,
          decide_eq_true_eq, List.contains_eq_mem, mem_ancestorsAtDepth_iff] at hpred
        rcases hpred with ⟨d1, ⟨k, _, rfl⟩, ⟨hlt, _⟩, ⟨c, ha, hb⟩⟩
        exact ⟨hab, hnodir, ⟨c, k + 1, deg0 - (k + 1), by omega, by omega, ha, hb, by omega⟩⟩

/-- In an acyclic finite pedigree, `computeConsanguinity` always returns `none` for a
person paired with themselves. -/
theorem computeConsanguinity_irrefl_of_acyclic {fp : FinitePedigree}
    (hacyc : fp.toPedigree.IsAcyclic) (maxDepth x : Nat) :
    fp.computeConsanguinity maxDepth x x = none := by
  unfold computeConsanguinity
  have hnone : ((List.range maxDepth).map (· + 1)).find? (fun d => fp.hasDirectAt d x x) = none := by
    apply List.find?_eq_none.mpr
    intro d hmem htrue
    simp only [List.mem_map, List.mem_range] at hmem
    rcases hmem with ⟨k, _, rfl⟩
    unfold hasDirectAt at htrue
    simp only [Bool.or_eq_true, List.contains_eq_mem, decide_eq_true_eq,
      mem_ancestorsAtDepth_iff] at htrue
    rcases htrue with hpath | hpath
    · have h0 := hacyc x (k + 1) hpath
      omega
    · have h0 := hacyc x (k + 1) hpath
      omega
  rw [hnone]
  simp

end FinitePedigree

/-! ## Section 6: Custom (Book I, Title II, cc. 23–28) -/

/-- Relationship of a custom to existing written ecclesiastical law (cc. 24, 26–27). -/
inductive CustomRelationToLaw where
  /-- Custom aligned with and interpreting existing law (*secundum legem*, c. 27). -/
  | secundumLegem
  /-- Custom beyond existing written law (*praeter legem*, cc. 24 §2, 26). -/
  | praeterLegem
  /-- Custom contrary to existing written law (*contra legem*, cc. 24 §2, 26). -/
  | contraLegem
  deriving DecidableEq, Repr, BEq

/-- Scope of a canonical custom (universal vs. particular, c. 28). -/
inductive CustomScope where
  | universal
  | particular
  deriving DecidableEq, Repr, BEq

/-- Specification of an asserted canonical custom under Book I, Title II (cc. 23–28). -/
structure CustomSpec where
  /-- True iff the custom is contrary to divine natural or positive law (c. 24 §1). -/
  contraryToDivineLaw : Bool
  /-- True iff the custom is expressly reprobated in canon law (c. 24 §2). -/
  expresslyReprobated : Bool
  /-- True iff the custom is substantively reasonable (c. 24 §2). -/
  intrinsicallyReasonable : Bool
  /-- True iff observed by a community capable at least of receiving law (c. 25). -/
  communityCapableOfLaw : Bool
  /-- True iff observed with the intention of introducing law (*animus iuris inducendi*, c. 25). -/
  intentionToIntroduceLaw : Bool
  /-- Relation to written ecclesiastical law (cc. 24 §2, 26–27). -/
  relationToLaw : CustomRelationToLaw
  /-- True iff the written law contains a clause prohibiting future customs (c. 26). -/
  lawProhibitsFutureCustoms : Bool
  /-- True iff specifically approved by the competent legislator (cc. 23, 26). -/
  specificallyApprovedByLegislator : Bool
  /-- Number of continuous and complete years of legitimate observation (c. 26). -/
  continuousYears : Nat
  /-- True iff the custom is immemorial (cc. 26, 28). -/
  isImmemorial : Bool
  /-- Universal or particular scope (c. 28). -/
  scope : CustomScope
  deriving DecidableEq, Repr, BEq

namespace CustomSpec

/-- True iff the custom is centenary (≥ 100 continuous years) or immemorial (cc. 26, 28). -/
def isCentenaryOrImmemorial (c : CustomSpec) : Bool :=
  decide (c.continuousYears ≥ 100) || c.isImmemorial

/-- Under c. 24 §2, a custom expressly reprobated in the law is never reasonable. -/
def isCanonicallyReasonable (c : CustomSpec) : Bool :=
  !c.expresslyReprobated && c.intrinsicallyReasonable

/-- Checks whether the custom meets the legislator-approval or temporal threshold of cc. 23, 26:
- Specifically approved by the competent legislator, OR
- *Secundum legem* (interprets existing law, c. 27), OR
- Against a law containing a clause prohibiting future customs: requires centenary (≥ 100 yrs)
  or immemorial observation (c. 26), OR
- Ordinary *contra legem* / *praeter legem*: requires 30 continuous and complete years (or immemorial) (c. 26). -/
def satisfiesApprovalOrTime (c : CustomSpec) : Bool :=
  if c.specificallyApprovedByLegislator then
    true
  else if c.relationToLaw == .secundumLegem then
    true
  else if c.lawProhibitsFutureCustoms then
    c.isCentenaryOrImmemorial
  else
    decide (c.continuousYears ≥ 30) || c.isImmemorial

/-- Evaluates whether an asserted custom obtains the force of law under cc. 23–26. -/
def obtainsForceOfLaw (c : CustomSpec) : Bool :=
  !c.contraryToDivineLaw &&
  c.isCanonicallyReasonable &&
  c.communityCapableOfLaw &&
  c.intentionToIntroduceLaw &&
  c.satisfiesApprovalOrTime

/-- Under c. 28, evaluates whether a later contrary law revokes an existing custom:
a later law does NOT revoke centenary/immemorial customs, and a universal law does NOT
revoke particular customs, unless it makes express mention of them. -/
def revokedByLaterLaw (c : CustomSpec) (laterLawIsUniversal : Bool)
    (expresslyMentionsCustom : Bool) : Bool :=
  if expresslyMentionsCustom then
    true
  else if c.isCentenaryOrImmemorial then
    false
  else if laterLawIsUniversal && (c.scope == .particular) then
    false
  else
    true

/-- **c. 24 §1**: No custom contrary to divine law can ever obtain the force of law,
regardless of antiquity or purported approval. -/
theorem custom_contrary_to_divine_law_never_law (c : CustomSpec)
    (hdiv : c.contraryToDivineLaw = true) :
    c.obtainsForceOfLaw = false := by
  simp [obtainsForceOfLaw, hdiv]

/-- **c. 24 §2**: A custom expressly reprobated in the law is unreasonable and can never
obtain the force of law. -/
theorem custom_expressly_reprobated_fails (c : CustomSpec)
    (hrep : c.expresslyReprobated = true) :
    c.isCanonicallyReasonable = false ∧ c.obtainsForceOfLaw = false := by
  simp [isCanonicallyReasonable, obtainsForceOfLaw, hrep]

/-- **c. 25**: A custom observed without a capable community or without the intention of
introducing law cannot obtain the force of law. -/
theorem custom_requires_capable_community_and_intention (c : CustomSpec)
    (h : c.communityCapableOfLaw = false ∨ c.intentionToIntroduceLaw = false) :
    c.obtainsForceOfLaw = false := by
  rcases h with h | h <;> simp [obtainsForceOfLaw, h]

/-- **c. 26**: Absent specific legislator approval, a *contra legem* or *praeter legem* custom
observed for fewer than 30 continuous years (and not immemorial) does not obtain the force of law. -/
theorem custom_under_thirty_years_fails (c : CustomSpec)
    (hrel : c.relationToLaw ≠ .secundumLegem)
    (hnapp : c.specificallyApprovedByLegislator = false)
    (hnimm : c.isImmemorial = false)
    (hlt : c.continuousYears < 30) :
    c.obtainsForceOfLaw = false := by
  have hrelBool : (c.relationToLaw == .secundumLegem) = false := by
    cases hr : c.relationToLaw
    · exact absurd hr hrel
    · rfl
    · rfl
  have hnot30 : ¬ (c.continuousYears ≥ 30) := by omega
  have hnot100 : ¬ (c.continuousYears ≥ 100) := by omega
  have hsat : c.satisfiesApprovalOrTime = false := by
    unfold satisfiesApprovalOrTime isCentenaryOrImmemorial
    cases c.lawProhibitsFutureCustoms <;> simp [hnapp, hrelBool, hnimm, hnot30, hnot100]
  simp [obtainsForceOfLaw, hsat]

/-- **c. 26**: Against a law containing a clause prohibiting future customs, an unapproved
custom below 100 years (and not immemorial) cannot prevail—even if observed for 30+ years. -/
theorem custom_against_prohibiting_clause_requires_centenary (c : CustomSpec)
    (hrel : c.relationToLaw ≠ .secundumLegem)
    (hprohib : c.lawProhibitsFutureCustoms = true)
    (hnapp : c.specificallyApprovedByLegislator = false)
    (hnimm : c.isImmemorial = false)
    (hlt : c.continuousYears < 100) :
    c.obtainsForceOfLaw = false := by
  have hrelBool : (c.relationToLaw == .secundumLegem) = false := by
    cases hr : c.relationToLaw
    · exact absurd hr hrel
    · rfl
    · rfl
  have hnot100 : ¬ (c.continuousYears ≥ 100) := by omega
  have hsat : c.satisfiesApprovalOrTime = false := by
    simp [satisfiesApprovalOrTime, isCentenaryOrImmemorial, hnapp, hrelBool, hprohib, hnimm, hnot100]
  simp [obtainsForceOfLaw, hsat]

/-- **c. 26**: A reasonable, non-reprobated custom not contrary to divine law, legitimately
observed by a capable community with *animus iuris inducendi* for 30 continuous years
(against a law without a future-custom prohibition clause), obtains the force of law. -/
theorem custom_thirty_years_obtains_force_of_law (c : CustomSpec)
    (hndiv : c.contraryToDivineLaw = false)
    (hnrep : c.expresslyReprobated = false)
    (hreas : c.intrinsicallyReasonable = true)
    (hcomm : c.communityCapableOfLaw = true)
    (hint : c.intentionToIntroduceLaw = true)
    (hnprohib : c.lawProhibitsFutureCustoms = false)
    (hyrs : c.continuousYears ≥ 30) :
    c.obtainsForceOfLaw = true := by
  have hsat : c.satisfiesApprovalOrTime = true := by
    unfold satisfiesApprovalOrTime
    split
    · rfl
    · split
      · rfl
      · simp [hnprohib, hyrs]
  simp [obtainsForceOfLaw, isCanonicallyReasonable, hndiv, hnrep, hreas, hcomm, hint, hsat]

/-- **c. 26**: A centenary (≥ 100 years) or immemorial reasonable custom prevails even
against a canonical law containing a clause prohibiting future customs. -/
theorem custom_centenary_or_immemorial_prevails_against_prohibition (c : CustomSpec)
    (hndiv : c.contraryToDivineLaw = false)
    (hnrep : c.expresslyReprobated = false)
    (hreas : c.intrinsicallyReasonable = true)
    (hcomm : c.communityCapableOfLaw = true)
    (hint : c.intentionToIntroduceLaw = true)
    (hcent : c.isCentenaryOrImmemorial = true) :
    c.obtainsForceOfLaw = true := by
  have hsat : c.satisfiesApprovalOrTime = true := by
    unfold satisfiesApprovalOrTime
    split
    · rfl
    · split
      · rfl
      · split
        · exact hcent
        · unfold isCentenaryOrImmemorial at hcent
          simp only [Bool.or_eq_true, decide_eq_true_eq] at hcent ⊢
          rcases hcent with h100 | himm
          · exact Or.inl (by omega)
          · exact Or.inr himm
  simp [obtainsForceOfLaw, isCanonicallyReasonable, hndiv, hnrep, hreas, hcomm, hint, hsat]

/-- **c. 28**: A later law does not revoke a centenary or immemorial custom unless it makes
express mention of it. -/
theorem centenary_or_immemorial_custom_survives_unmentioned_law (c : CustomSpec)
    (hcent : c.isCentenaryOrImmemorial = true) (laterLawIsUniversal : Bool) :
    c.revokedByLaterLaw laterLawIsUniversal false = false := by
  simp [revokedByLaterLaw, hcent]

/-- **c. 28**: A later universal law does not revoke a particular custom unless it makes
express mention of it. -/
theorem particular_custom_survives_unmentioned_universal_law (c : CustomSpec)
    (hpart : c.scope = .particular) :
    c.revokedByLaterLaw true false = false := by
  have hscopeBool : (c.scope == .particular) = true := by rw [hpart]; rfl
  unfold revokedByLaterLaw
  cases c.isCentenaryOrImmemorial <;> simp [hscopeBool]

end CustomSpec

/-! ## Section 7: Singular Administrative Acts, Rescripts & Privileges (Book I, Title IV, cc. 35–84) -/

/-- Context for evaluating the validity of a canonical rescript (cc. 38, 59–63). -/
structure RescriptContext where
  /-- True iff granted by an authority possessing competent executive power (cc. 35, 59). -/
  competentAuthority : Bool
  /-- True iff granted *motu proprio* as a rescript of favor (c. 63 §1). -/
  isMotuProprio : Bool
  /-- Subreption (c. 63 §1): concealment of facts that law, style, or canonical practice
  require to be expressed for validity. -/
  omitsRequiredFacts : Bool
  /-- Obreption (c. 63 §2): allegation of falsehood in the petition. -/
  allegesFalsehood : Bool
  /-- True iff at least one proposed motivating reason (*causa motiva*) is true (c. 63 §2). -/
  atLeastOneMotivatingReasonTrue : Bool
  /-- True iff the act injures an acquired right or contravenes law/approved custom without
  an express derogating clause (c. 38). -/
  violatesCanon38WithoutDerogation : Bool
  deriving DecidableEq, Repr, BEq

/-- Evaluates the validity of a singular rescript under cc. 38, 59, 63 §§1–2. -/
def evaluateRescript (ctx : RescriptContext) : Validity :=
  if !ctx.competentAuthority then
    .invalid
  else if ctx.violatesCanon38WithoutDerogation then
    .invalid
  else if ctx.omitsRequiredFacts && !ctx.isMotuProprio then
    .invalid
  else if ctx.allegesFalsehood && !ctx.atLeastOneMotivatingReasonTrue then
    .invalid
  else
    .valid

/-- **c. 63 §1 (Subreption)**: Concealing facts required for validity invalidates an ordinary
(non-*motu proprio*) rescript. -/
theorem subreption_invalidates_ordinary_rescript (ctx : RescriptContext)
    (homit : ctx.omitsRequiredFacts = true)
    (hnmotu : ctx.isMotuProprio = false) :
    evaluateRescript ctx = .invalid := by
  unfold evaluateRescript
  split
  · rfl
  · split
    · rfl
    · simp [homit, hnmotu]

/-- **c. 63 §1**: A rescript of favor granted *motu proprio* is not invalidated by subreption
(assuming competence, c. 38 compliance, and no invalidating obreption). -/
theorem motu_proprio_saves_rescript_from_subreption (ctx : RescriptContext)
    (hcomp : ctx.competentAuthority = true)
    (hc38 : ctx.violatesCanon38WithoutDerogation = false)
    (hmotu : ctx.isMotuProprio = true)
    (hnob : ctx.allegesFalsehood = false) :
    evaluateRescript ctx = .valid := by
  simp [evaluateRescript, hcomp, hc38, hmotu, hnob]

/-- **c. 63 §2 (Obreption)**: Alleging falsehood invalidates a rescript whenever not even one
proposed motivating reason is true. -/
theorem obreption_with_no_true_motivating_reason_invalidates_rescript (ctx : RescriptContext)
    (hfalse : ctx.allegesFalsehood = true)
    (hnoneTrue : ctx.atLeastOneMotivatingReasonTrue = false) :
    evaluateRescript ctx = .invalid := by
  unfold evaluateRescript
  split
  · rfl
  · split
    · rfl
    · split
      · rfl
      · simp [hfalse, hnoneTrue]

/-- **c. 63 §2**: Falsehood in a petition does not invalidate a rescript if at least one
proposed motivating reason is true (and no other invalidating defect is present). -/
theorem obreption_with_true_motivating_reason_preserves_validity (ctx : RescriptContext)
    (hcomp : ctx.competentAuthority = true)
    (hc38 : ctx.violatesCanon38WithoutDerogation = false)
    (hnsub : ctx.omitsRequiredFacts = false)
    (htrue : ctx.atLeastOneMotivatingReasonTrue = true) :
    evaluateRescript ctx = .valid := by
  simp [evaluateRescript, hcomp, hc38, hnsub, htrue]

/-- **c. 38**: A singular administrative act that injures an acquired right or contravenes law
or approved custom without an express derogating clause is without effect (invalid). -/
theorem canon38_violation_invalidates_rescript (ctx : RescriptContext)
    (hc38 : ctx.violatesCanon38WithoutDerogation = true) :
    evaluateRescript ctx = .invalid := by
  unfold evaluateRescript
  split
  · rfl
  · rfl

/-- Canonical classification of a privilege (c. 78 §§2–3). -/
inductive PrivilegeKind where
  /-- Personal privilege following a physical person (c. 78 §2). -/
  | personal
  /-- Real privilege attached to a thing/object (c. 78 §3). -/
  | real
  /-- Local privilege attached to a place (c. 78 §3: revives if restored within 50 years). -/
  | local
  deriving DecidableEq, Repr, BEq

/-- Representation of a canonical privilege (cc. 76–78). -/
structure Privilege where
  kind : PrivilegeKind
  /-- `none` when no contrary duration limit is proved (presumed perpetual under c. 78 §1). -/
  provenTimeLimit : Option Nat
  /-- True iff validly granted by the legislator or an empowered executive authority (cc. 63, 76). -/
  validlyGranted : Bool
  deriving DecidableEq, Repr, BEq

/-- Runtime factual state governing whether a privilege remains active or has ceased (c. 78 §§2–3). -/
structure PrivilegeState where
  holderDeceased : Bool
  objectOrPlaceDestroyed : Bool
  placeRestored : Bool
  yearsUntilRestoration : Nat
  yearsElapsed : Nat
  deriving DecidableEq, Repr, BEq

namespace Privilege

/-- **c. 78 §1**: A privilege is presumed to be perpetual unless the contrary is proven. -/
def isPerpetual (priv : Privilege) : Bool :=
  priv.provenTimeLimit.isNone

/-- Evaluates whether a privilege is currently active under c. 78 §§1–3. -/
def isActive (priv : Privilege) (st : PrivilegeState) : Bool :=
  if !priv.validlyGranted then
    false
  else
    let withinDuration :=
      match priv.provenTimeLimit with
      | none => true
      | some limit => decide (st.yearsElapsed ≤ limit)
    if !withinDuration then
      false
    else
      match priv.kind with
      | .personal => !st.holderDeceased
      | .real => !st.objectOrPlaceDestroyed
      | .local =>
        if !st.objectOrPlaceDestroyed then
          true
        else
          st.placeRestored && decide (st.yearsUntilRestoration ≤ 50)

/-- **c. 78 §1**: Absent proof of a time limit, a privilege is presumed perpetual. -/
theorem presumed_perpetual_iff (priv : Privilege) :
    priv.isPerpetual = true ↔ priv.provenTimeLimit = none := by
  cases h : priv.provenTimeLimit <;> simp [isPerpetual, h]

/-- **c. 78 §2**: A personal privilege is extinguished upon the death of the person. -/
theorem personal_privilege_extinguished_by_death (priv : Privilege) (st : PrivilegeState)
    (hpers : priv.kind = .personal) (hdead : st.holderDeceased = true) :
    priv.isActive st = false := by
  unfold isActive
  cases priv.validlyGranted
  · rfl
  · cases priv.provenTimeLimit <;> simp [hpers, hdead]

/-- **c. 78 §3**: A real privilege ceases upon complete destruction of the thing. -/
theorem real_privilege_ceases_on_destruction (priv : Privilege) (st : PrivilegeState)
    (hreal : priv.kind = .real) (hdest : st.objectOrPlaceDestroyed = true) :
    priv.isActive st = false := by
  unfold isActive
  cases priv.validlyGranted
  · rfl
  · cases priv.provenTimeLimit <;> simp [hreal, hdest]

/-- **c. 78 §3**: A perpetual local privilege revives if the destroyed place is restored
within 50 years. -/
theorem local_privilege_revives_within_fifty_years (priv : Privilege) (st : PrivilegeState)
    (hval : priv.validlyGranted = true)
    (hloc : priv.kind = .local)
    (hperp : priv.provenTimeLimit = none)
    (hdest : st.objectOrPlaceDestroyed = true)
    (hrest : st.placeRestored = true)
    (h50 : st.yearsUntilRestoration ≤ 50) :
    priv.isActive st = true := by
  simp [isActive, hval, hloc, hperp, hdest, hrest, h50]

/-- **c. 78 §3**: A destroyed local privilege does NOT revive if restoration occurs after
more than 50 years. -/
theorem local_privilege_does_not_revive_after_fifty_years (priv : Privilege) (st : PrivilegeState)
    (hloc : priv.kind = .local)
    (hdest : st.objectOrPlaceDestroyed = true)
    (hgt50 : st.yearsUntilRestoration > 50) :
    priv.isActive st = false := by
  have hnot50 : ¬ (st.yearsUntilRestoration ≤ 50) := by omega
  unfold isActive
  cases priv.validlyGranted
  · rfl
  · cases priv.provenTimeLimit <;> simp [hloc, hdest, hnot50]

end Privilege

/-! ## Section 8: Ecclesiastical Offices, Provision & Loss (Book I, Title IX, cc. 145–196) -/

/-- Canonical modes by which an ecclesiastical office is lost (c. 184 §1). -/
inductive OfficeLossMode where
  | lapseOfPredeterminedTime
  | reachingAgeLimit
  | resignation
  | transfer
  | removal
  | privation
  deriving DecidableEq, Repr, BEq

/-- Context for evaluating the canonical provision of an ecclesiastical office (c. 149 §§1–3). -/
structure OfficeProvisionContext where
  /-- True iff the candidate is in communion with the Church (c. 149 §1). -/
  inCommunion : Bool
  /-- True iff the candidate possesses qualities required for validity by universal/particular
  law or law of foundation (c. 149 §2). -/
  hasValidityQualities : Bool
  /-- True iff the provision was made as a result of simony (c. 149 §3). -/
  simony : Bool
  /-- True iff granted by competent authority with canonical title (c. 146). -/
  competentProvision : Bool
  deriving DecidableEq, Repr, BEq

/-- Evaluates validity of ecclesiastical office provision under cc. 146, 149 §§1–3. -/
def evaluateOfficeProvision (ctx : OfficeProvisionContext) : Validity :=
  if !ctx.competentProvision || !ctx.inCommunion || !ctx.hasValidityQualities || ctx.simony then
    .invalid
  else
    .valid

/-- **c. 149 §3**: Provision of an ecclesiastical office made through simony is invalid *ipso iure*. -/
theorem office_provision_simony_invalid (ctx : OfficeProvisionContext)
    (hsim : ctx.simony = true) :
    evaluateOfficeProvision ctx = .invalid := by
  simp [evaluateOfficeProvision, hsim]

/-- **c. 149 §2**: Provision to a candidate lacking qualities required by law for validity is invalid. -/
theorem office_provision_lacking_validity_qualities_invalid (ctx : OfficeProvisionContext)
    (hlack : ctx.hasValidityQualities = false) :
    evaluateOfficeProvision ctx = .invalid := by
  simp [evaluateOfficeProvision, hlack]

/-- Context for evaluating the resignation of an ecclesiastical office (cc. 187–189). -/
structure OfficeResignationContext where
  /-- True iff the resigning officeholder is responsible for oneself (*sui compos*, c. 187). -/
  suiCompos : Bool
  /-- True iff submitted to the competent authority in writing or orally before two witnesses (c. 189 §1). -/
  properFormAndAuthority : Bool
  /-- True iff made out of grave fear unjustly inflicted (c. 188). -/
  graveUnjustFear : Bool
  /-- True iff made out of malice / fraud (*dolus*, c. 188). -/
  fraud : Bool
  /-- True iff made out of substantial error (c. 188). -/
  substantialError : Bool
  /-- True iff made out of simony (c. 188). -/
  simony : Bool
  /-- True iff the resignation requires acceptance by competent authority (c. 189 §3). -/
  requiresAcceptance : Bool
  /-- True iff accepted by the competent authority (c. 189 §3). -/
  accepted : Bool
  /-- Months elapsed before acceptance (c. 189 §3: lacks all force if not accepted within 3 months). -/
  monthsUntilAcceptance : Nat
  deriving DecidableEq, Repr, BEq

/-- Evaluates whether an office resignation takes valid canonical effect under cc. 187–189. -/
def evaluateOfficeResignation (ctx : OfficeResignationContext) : Validity :=
  if !ctx.suiCompos || !ctx.properFormAndAuthority then
    .invalid
  else if ctx.graveUnjustFear || ctx.fraud || ctx.substantialError || ctx.simony then
    -- c. 188: invalid ipso iure
    .invalid
  else if ctx.requiresAcceptance && (!ctx.accepted || decide (ctx.monthsUntilAcceptance > 3)) then
    -- c. 189 §3: lacks all force if not accepted within three months
    .invalid
  else
    .valid

/-- **c. 189 §4**: A resignation can be revoked by the person resigning before it takes effect,
but not once it has taken effect. -/
def canRevokeResignation (alreadyEffective : Bool) : Bool :=
  !alreadyEffective

/-- **c. 187**: A resignation by a person who is *non sui compos* is invalid. -/
theorem resignation_non_sui_compos_invalid (ctx : OfficeResignationContext)
    (h : ctx.suiCompos = false) :
    evaluateOfficeResignation ctx = .invalid := by
  simp [evaluateOfficeResignation, h]

/-- **c. 188**: A resignation made out of grave fear unjustly inflicted is invalid *ipso iure*. -/
theorem resignation_grave_fear_invalid_ipso_iure (ctx : OfficeResignationContext)
    (h : ctx.graveUnjustFear = true) :
    evaluateOfficeResignation ctx = .invalid := by
  unfold evaluateOfficeResignation
  split
  · rfl
  · simp [h]

/-- **c. 188**: A resignation made out of fraud (*dolus*) is invalid *ipso iure*. -/
theorem resignation_fraud_invalid_ipso_iure (ctx : OfficeResignationContext)
    (h : ctx.fraud = true) :
    evaluateOfficeResignation ctx = .invalid := by
  unfold evaluateOfficeResignation
  split
  · rfl
  · simp [h]

/-- **c. 188**: A resignation made out of substantial error is invalid *ipso iure*. -/
theorem resignation_substantial_error_invalid_ipso_iure (ctx : OfficeResignationContext)
    (h : ctx.substantialError = true) :
    evaluateOfficeResignation ctx = .invalid := by
  unfold evaluateOfficeResignation
  split
  · rfl
  · simp [h]

/-- **c. 188**: A resignation made out of simony is invalid *ipso iure*. -/
theorem resignation_simony_invalid_ipso_iure (ctx : OfficeResignationContext)
    (h : ctx.simony = true) :
    evaluateOfficeResignation ctx = .invalid := by
  unfold evaluateOfficeResignation
  split
  · rfl
  · simp [h]

/-- **c. 188 vs. c. 125 §2**: Explicit canonical contrast showing that while an ordinary
juridic act induced by grave fear or fraud is valid yet rescindable under c. 125 §2,
c. 188 expressly provides otherwise so an office resignation with the same defect is
strictly invalid *ipso iure*. -/
theorem resignation_canon188_overrides_canon125_2
    (generalAct : JuridicActContext) (resign : OfficeResignationContext)
    (hcap : generalAct.agentCapable = true)
    (hess : generalAct.hasEssentialElements = true)
    (hform : generalAct.hasRequiredFormalities = true)
    (hforce : generalAct.irresistibleExternalForce = false)
    (herr : generalAct.substantialErrorOrSineQuaNon = false)
    (hdefault : generalAct.lawInvalidatesFearOrFraud = false)
    (hfearBoth : generalAct.graveUnjustFear = true ∧ resign.graveUnjustFear = true) :
    (evaluateJuridicAct generalAct).toValidity = .valid ∧
    (evaluateJuridicAct generalAct).isRescindable = true ∧
    evaluateOfficeResignation resign = .invalid := by
  have hg := grave_fear_valid_but_rescindable generalAct hcap hess hform hforce herr hdefault hfearBoth.1
  exact ⟨hg.2.1, hg.2.2, resignation_grave_fear_invalid_ipso_iure resign hfearBoth.2⟩

/-- **c. 189 §3**: A resignation requiring acceptance loses all force if not accepted within
three months. -/
theorem resignation_unaccepted_after_three_months_invalid (ctx : OfficeResignationContext)
    (hreq : ctx.requiresAcceptance = true)
    (hlate : ctx.accepted = false ∨ ctx.monthsUntilAcceptance > 3) :
    evaluateOfficeResignation ctx = .invalid := by
  have hcond : (!ctx.accepted || decide (ctx.monthsUntilAcceptance > 3)) = true := by
    rcases hlate with hna | hgt
    · simp [hna]
    · simp [hgt]
  unfold evaluateOfficeResignation
  split
  · rfl
  · split
    · rfl
    · simp [hreq, hcond]

/-- **c. 189 §4**: Once a resignation has taken effect, it cannot be revoked. -/
theorem resignation_irrevocable_once_effective :
    canRevokeResignation true = false ∧ canRevokeResignation false = true :=
  ⟨rfl, rfl⟩

/-! ## Section 9: Prescription (Book I, Title X, cc. 197–199) -/

/-- Subject-matter categories governing canonical prescription (cc. 197, 199), explicitly
enumerating all 7 categories exempt from prescription under c. 199 nn. 1°–7°. -/
inductive PrescriptionSubject where
  /-- c. 199 n. 1°: Rights and obligations of divine natural or positive law. -/
  | divineLawRightOrObligation
  /-- c. 199 n. 2°: Rights obtainable from apostolic privilege alone. -/
  | apostolicPrivilegeOnly
  /-- c. 199 n. 3°: Rights and obligations directly regarding the spiritual life of the faithful. -/
  | spiritualLifeRightOrObligation
  /-- c. 199 n. 4°: Certain and undoubted boundaries of ecclesiastical territories. -/
  | certainEcclesiasticalBoundaries
  /-- c. 199 n. 5°: Mass offerings and obligations. -/
  | massOfferingsAndObligations
  /-- c. 199 n. 6°: Provision of an ecclesiastical office requiring the exercise of a sacred order. -/
  | officeRequiringSacredOrder
  /-- c. 199 n. 7°: Right of visitation and obligation of obedience to ecclesiastical authority. -/
  | visitationAndObedience
  /-- Ordinary temporal or ecclesiastical right/obligation susceptible of prescription (c. 197). -/
  | ordinaryPrescriptibleRight
  deriving DecidableEq, Repr, BEq

namespace PrescriptionSubject

/-- Returns `true` iff the subject falls under one of the 7 non-prescriptible categories of c. 199. -/
def isExemptUnderCanon199 : PrescriptionSubject → Bool
  | .ordinaryPrescriptibleRight => false
  | _ => true

/-- Returns the numbered item (`1`..`7`) of c. 199 for exempt categories, or `none` otherwise. -/
def canon199Item : PrescriptionSubject → Option Nat
  | .divineLawRightOrObligation => some 1
  | .apostolicPrivilegeOnly => some 2
  | .spiritualLifeRightOrObligation => some 3
  | .certainEcclesiasticalBoundaries => some 4
  | .massOfferingsAndObligations => some 5
  | .officeRequiringSacredOrder => some 6
  | .visitationAndObedience => some 7
  | .ordinaryPrescriptibleRight => none

theorem isExemptUnderCanon199_iff_some_item (s : PrescriptionSubject) :
    s.isExemptUnderCanon199 = true ↔ s.canon199Item.isSome = true := by
  cases s <;> decide

end PrescriptionSubject

/-- Claim to acquire/lose a right or discharge an obligation by prescription (cc. 197–199). -/
structure PrescriptionClaim where
  subject : PrescriptionSubject
  /-- Good faith at the inception of the period (c. 198). -/
  goodFaithAtStart : Bool
  /-- Continuous good faith throughout the entire course of time required (c. 198). -/
  goodFaithThroughout : Bool
  /-- Statutory years required under civil/canonical law (cc. 197, 1270). -/
  requiredYears : Nat
  /-- Years actually elapsed. -/
  elapsedYears : Nat
  deriving DecidableEq, Repr, BEq

/-- Evaluates whether a canonical prescription claim is valid under cc. 197–199. -/
def evaluatePrescription (claim : PrescriptionClaim) : Validity :=
  if claim.subject.isExemptUnderCanon199 then
    .invalid
  else if !claim.goodFaithAtStart || !claim.goodFaithThroughout then
    .invalid
  else if claim.elapsedYears < claim.requiredYears then
    .invalid
  else
    .valid

/-- **c. 199**: None of the 7 exempt categories can ever be acquired, lost, or discharged by
prescription, regardless of good faith or duration elapsed. -/
theorem canon199_exempt_never_prescribes (claim : PrescriptionClaim)
    (hex : claim.subject.isExemptUnderCanon199 = true) :
    evaluatePrescription claim = .invalid := by
  simp [evaluatePrescription, hex]

/-- **c. 199 nn. 1°–7°**: Explicit theorem confirming every single one of the 7 canonical
non-prescriptible categories yields `.invalid` for all good-faith and duration parameters. -/
theorem canon199_all_seven_categories_immune
    (gfStart gfThroughout : Bool) (reqYrs elapYrs : Nat) :
    evaluatePrescription ⟨.divineLawRightOrObligation, gfStart, gfThroughout, reqYrs, elapYrs⟩ = .invalid ∧
    evaluatePrescription ⟨.apostolicPrivilegeOnly, gfStart, gfThroughout, reqYrs, elapYrs⟩ = .invalid ∧
    evaluatePrescription ⟨.spiritualLifeRightOrObligation, gfStart, gfThroughout, reqYrs, elapYrs⟩ = .invalid ∧
    evaluatePrescription ⟨.certainEcclesiasticalBoundaries, gfStart, gfThroughout, reqYrs, elapYrs⟩ = .invalid ∧
    evaluatePrescription ⟨.massOfferingsAndObligations, gfStart, gfThroughout, reqYrs, elapYrs⟩ = .invalid ∧
    evaluatePrescription ⟨.officeRequiringSacredOrder, gfStart, gfThroughout, reqYrs, elapYrs⟩ = .invalid ∧
    evaluatePrescription ⟨.visitationAndObedience, gfStart, gfThroughout, reqYrs, elapYrs⟩ = .invalid := by
  refine ⟨rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩

/-- **c. 198**: Prescription is invalid if good faith is absent either at the beginning OR
at any point during the course of the required period (*mala fides superveniens nocet*). -/
theorem prescription_requires_continuous_good_faith (claim : PrescriptionClaim)
    (hbad : claim.goodFaithAtStart = false ∨ claim.goodFaithThroughout = false) :
    evaluatePrescription claim = .invalid := by
  have hcond : (!claim.goodFaithAtStart || !claim.goodFaithThroughout) = true := by
    rcases hbad with h | h <;> simp [h]
  unfold evaluatePrescription
  split
  · rfl
  · rfl

/-- **c. 197**: Prescription does not succeed before the required statutory period has elapsed. -/
theorem prescription_requires_full_period (claim : PrescriptionClaim)
    (hlt : claim.elapsedYears < claim.requiredYears) :
    evaluatePrescription claim = .invalid := by
  unfold evaluatePrescription
  split
  · rfl
  · split
    · rfl
    · rfl

/-- **cc. 197–198**: An ordinary prescriptible right held in continuous good faith for the
required period prescribes validly. -/
theorem ordinary_right_with_continuous_good_faith_prescribes (claim : PrescriptionClaim)
    (hord : claim.subject = .ordinaryPrescriptibleRight)
    (hgf1 : claim.goodFaithAtStart = true)
    (hgf2 : claim.goodFaithThroughout = true)
    (hge : claim.elapsedYears ≥ claim.requiredYears) :
    evaluatePrescription claim = .valid := by
  have hnotlt : ¬ (claim.elapsedYears < claim.requiredYears) := by omega
  simp [evaluatePrescription, hord, PrescriptionSubject.isExemptUnderCanon199, hgf1, hgf2, hnotlt]

/-! ## Section 10: Computation of Time (Book I, Title XI, cc. 200–203) -/

/-- Canonical mode of reckoning time (c. 201 §§1–2). -/
inductive TimeMode where
  /-- Continuous time (*tempus continuum*, c. 201 §1): undergoes no interruption. -/
  | continuous
  /-- Useful time (*tempus utile*, c. 201 §2): does not run while unaware or unable to act. -/
  | useful
  deriving DecidableEq, Repr, BEq

/-- Standard non-calendar canonical units of time (c. 202 §1). -/
inductive CanonicalTimeUnit where
  | day
  | week
  | month
  | year
  deriving DecidableEq, Repr, BEq

/-- Standard non-calendar duration in days under c. 202 §1 (day = 1, week = 7, month = 30, year = 365). -/
def CanonicalTimeUnit.toDays : CanonicalTimeUnit → Nat
  | .day => 1
  | .week => 7
  | .month => 30
  | .year => 365

/-- Daily awareness and ability to act for evaluating useful time (*tempus utile*, c. 201 §2). -/
structure DayStatus where
  isAware : Bool
  isAbleToAct : Bool
  deriving DecidableEq, Repr, BEq

/-- Whether a single day counts under the specified canonical time mode (c. 201 §§1–2). -/
def dayCounts (mode : TimeMode) (st : DayStatus) : Bool :=
  match mode with
  | .continuous => true
  | .useful => st.isAware && st.isAbleToAct

/-- Total elapsed canonical days over a timeline under `mode` (c. 201 §§1–2). -/
def elapsedCanonicalDays (mode : TimeMode) (days : List DayStatus) : Nat :=
  (days.filter (dayCounts mode)).length

/-- **c. 203 §1**: Determines whether the initial day (*dies a quo*) is included in the count:
excluded unless its beginning coincides with midnight or the law expressly provides otherwise. -/
def includesInitialDay (startsAtMidnight : Bool) (lawExpresslyIncludes : Bool) : Bool :=
  startsAtMidnight || lawExpresslyIncludes

/-- Computes the inclusive final day (*dies ad quem*, c. 203 §§1–2) for a period of
`durationDays` days beginning on `startDay`:
- If `durationDays = 0`, returns `startDay`.
- If the initial day is included (`startsAtMidnight || lawExpresslyIncludes`), the final day
  is `startDay + durationDays - 1`.
- Otherwise (*dies a quo* excluded per c. 203 §1, *dies ad quem* included per c. 203 §2),
  the final day is `startDay + durationDays`. -/
def computeFinalDay (startDay durationDays : Nat)
    (startsAtMidnight : Bool) (lawExpresslyIncludes : Bool) : Nat :=
  if durationDays == 0 then
    startDay
  else if includesInitialDay startsAtMidnight lawExpresslyIncludes then
    startDay + durationDays - 1
  else
    startDay + durationDays

/-- **c. 201 §1**: Continuous time undergoes no interruption and counts every calendar day. -/
theorem continuous_time_counts_all_days (days : List DayStatus) :
    elapsedCanonicalDays .continuous days = days.length := by
  simp [elapsedCanonicalDays, dayCounts]

/-- **c. 201 §§1–2**: Useful time never exceeds continuous time over any timeline. -/
theorem useful_time_le_continuous_time (days : List DayStatus) :
    elapsedCanonicalDays .useful days ≤ elapsedCanonicalDays .continuous days := by
  rw [continuous_time_counts_all_days]
  exact List.length_filter_le _ _

/-- **c. 201 §2**: Useful time does not run (*non currit*) during days when the person is unaware. -/
theorem useful_time_does_not_run_when_unaware (days : List DayStatus)
    (hunaware : ∀ d ∈ days, d.isAware = false) :
    elapsedCanonicalDays .useful days = 0 := by
  simp only [elapsedCanonicalDays, List.length_eq_zero_iff, List.filter_eq_nil_iff, dayCounts]
  intro d hd
  simp [hunaware d hd]

/-- **c. 201 §2**: Useful time does not run (*non currit*) during days when the person is unable to act. -/
theorem useful_time_does_not_run_when_unable (days : List DayStatus)
    (hunable : ∀ d ∈ days, d.isAbleToAct = false) :
    elapsedCanonicalDays .useful days = 0 := by
  simp only [elapsedCanonicalDays, List.length_eq_zero_iff, List.filter_eq_nil_iff, dayCounts]
  intro d hd
  simp [hunable d hd]

/-- **c. 201 §§1–2**: When a person is aware and able to act on every day, useful time equals
continuous time. -/
theorem useful_time_eq_continuous_when_always_capable (days : List DayStatus)
    (hcap : ∀ d ∈ days, d.isAware = true ∧ d.isAbleToAct = true) :
    elapsedCanonicalDays .useful days = elapsedCanonicalDays .continuous days := by
  rw [continuous_time_counts_all_days]
  induction days with
  | nil => rfl
  | cons d ds ih =>
    have ⟨haw, hab⟩ := hcap d (by simp)
    have hds : ∀ x ∈ ds, x.isAware = true ∧ x.isAbleToAct = true :=
      fun x hx => hcap x (by simp [hx])
    unfold elapsedCanonicalDays at ih ⊢
    simp [List.filter, dayCounts, haw, hab, ih hds]

/-- **c. 203 §1**: By default (not starting at midnight and no express statutory override),
the initial day (*dies a quo*) is excluded, so a `durationDays ≥ 1` period ends at
`startDay + durationDays`. -/
theorem dies_a_quo_excluded_by_default (startDay durationDays : Nat) (hpos : durationDays ≥ 1) :
    computeFinalDay startDay durationDays false false = startDay + durationDays := by
  have hne0 : (durationDays == 0) = false := by
    cases durationDays with
    | zero => omega
    | succ _ => rfl
  simp [computeFinalDay, includesInitialDay, hne0]

/-- **c. 203 §1**: When a period begins at midnight, the initial day IS included, ending
one day earlier (`startDay + durationDays - 1`). -/
theorem dies_a_quo_included_at_midnight (startDay durationDays : Nat) (hpos : durationDays ≥ 1) :
    computeFinalDay startDay durationDays true false = startDay + durationDays - 1 := by
  have hne0 : (durationDays == 0) = false := by
    cases durationDays with
    | zero => omega
    | succ _ => rfl
  simp [computeFinalDay, includesInitialDay, hne0]

/-- **c. 203 §1**: When the law expressly includes the initial day, the period ends at
`startDay + durationDays - 1`. -/
theorem dies_a_quo_included_when_law_provides (startDay durationDays : Nat) (hpos : durationDays ≥ 1) :
    computeFinalDay startDay durationDays false true = startDay + durationDays - 1 := by
  have hne0 : (durationDays == 0) = false := by
    cases durationDays with
    | zero => omega
    | succ _ => rfl
  simp [computeFinalDay, includesInitialDay, hne0]

/-- **c. 203 §1**: Excluding the initial day (*dies a quo*) shifts the deadline exactly one
calendar day later than when the initial day coincides with midnight. -/
theorem dies_a_quo_exclusion_extends_by_one_day (startDay durationDays : Nat)
    (hpos : durationDays ≥ 1) :
    computeFinalDay startDay durationDays false false =
      computeFinalDay startDay durationDays true false + 1 := by
  rw [dies_a_quo_excluded_by_default startDay durationDays hpos,
      dies_a_quo_included_at_midnight startDay durationDays hpos]
  omega

end CanonLaw.GeneralNorms
