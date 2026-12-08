import CanonLaw.Basic

/-!
# Canonical Temporal State Machine & Trace Model Checker (`CanonLaw.TemporalStateMachine`)

Labeled transition system (`CanonicalWorld`, `CanonicalEvent`, `step`, `runTrace`) modeling
multi-step canonical lifecycles across Sacraments, Governance, Matrimony, Penal Law, and
Processes of the 1983 *Codex Iuris Canonici* (incorporating 2015 *Mitis Iudex Dominus Iesus*
and 2021 *Pascite Gregem Dei*).

## Formal Guarantees
1. **Unbounded Trace-Induction Invariants** (proved by structural induction over arbitrary
   finite event traces `trace : List CanonicalEvent`):
   - **Canonical Clock Monotonicity**: `year` never decreases across any trace.
   - **Sacramental Character Indelibility** (cc. 290, 845 §1): valid Baptism, Confirmation,
     and Holy Orders are irreversible; `clericalGrade.rank` is monotonically non-decreasing
     even across repeated `dismissFromClericalState` events.
   - ***Ratum et Consummatum* Indissolubility** (c. 1141): once a marriage reaches
     `.ratumEtConsummatum`, NO trace omitting `spouseDies` can dissolve or nullify it.
   - **Status-of-Persons Non-*Res Iudicata* Liveness** (cc. 1643–1644): once a marriage
     nullity sentence is pronounced, reopening via `reopenNovaPropositio true` remains
     permanently available across ALL subsequent traces of arbitrary length.
   - ***Lex Mitior* Monotonicity** (c. 1313 §1): `effectiveMaxPenalty` is monotonically
     non-increasing across any sequence of penal law amendments after delict commission.
2. **Sound & Complete Bounded Trace Model Checker** (`boundedTraceExplore`,
   `findShortestWitness`): pure structurally recursive trace search proved both sound and
   complete for all traces of length `≤ maxDepth`.
3. **Verified Multi-Step Counterexample & Lifecycle Traces**:
   - Mid-trial criminal prescription collapse under 2021 c. 1362 §3 (timely cited yet
     expires mid-trial after the 3-year suspension cap elapses).
   - *Sede vacante* × *processus brevior* competence deadlock under Book II cc. 427–428
     and Book VII cc. 1683, 1687 §1 (unlocked only upon `installNewBishop`).
   - Dismissed-priest celibacy marriage trap under Book II cc. 290–291 and Book IV c. 1087
     (unlocked only upon `grantPapalCelibacyDispensation`).
   - Urgent danger-of-death remission of Apostolic-See-reserved excommunication with
     mandatory post-remission recourse under cc. 976 and 1357 §3.
-/

namespace CanonLaw.TemporalStateMachine

open CanonLaw

/-! ## Section 1: Multi-Domain State & Event Alphabet -/

/-- Statutory criminal prescription window under 2021 revised Book VI **c. 1362 §§1–2**. -/
inductive DelictWindow where
  /-- Standard 3-year criminal prescription (c. 1362 §1). -/
  | threeYr
  /-- 7-year criminal prescription for enumerated grave delicts (c. 1362 §1 n. 2°). -/
  | sevenYr
  /-- 20-year prescription for c. 1398 §1 delicts against minors, running from the victim's
  18th birthday (c. 1362 §1 n. 1° & §2; SST Art. 8). -/
  | twentyYrMinor (victimAgeAtDelict : Nat)
  deriving DecidableEq, Repr, BEq

namespace DelictWindow

/-- Base duration in years under 2021 c. 1362 §1. -/
def baseYears : DelictWindow → Nat
  | .threeYr => 3
  | .sevenYr => 7
  | .twentyYrMinor _ => 20

/-- Year in which the prescription clock begins to run given `commitYear` (c. 1362 §2). -/
def clockStartYear (commitYear : Nat) : DelictWindow → Nat
  | .threeYr => commitYear
  | .sevenYr => commitYear
  | .twentyYrMinor victimAge => commitYear + (18 - victimAge)

end DelictWindow

/-- Matrimonial bond status tracked across the canonical lifecycle (cc. 1085, 1141–1142, 1643). -/
inductive MarriageStatus where
  | unmarried
  | validUnconsummated
  | ratumEtConsummatum
  | dissolvedByDeath
  | dissolvedNonConsummated
  | declaredNull
  deriving DecidableEq, Repr, BEq

/-- Diocesan see governance state (Book II cc. 416–430). -/
inductive SeeGovernanceState where
  | occupied
  | vacant (yearsVacant : Nat) (hasAdmin : Bool)
  deriving DecidableEq, Repr, BEq

/-- Combined multi-domain canonical state across Sacraments, Governance, Matrimony, Penal
Law, and Processes. -/
structure CanonicalWorld where
  /-- Monotonic canonical year counter. -/
  year : Nat
  /-- Valid Baptism received (indelible character, c. 845 §1). -/
  baptized : Bool
  /-- Valid Confirmation received (indelible character, c. 845 §1). -/
  confirmed : Bool
  /-- Highest validly received degree of Holy Orders (indelible, cc. 290, 845 §1). -/
  clericalGrade : ClericalState
  /-- True iff the person currently enjoys canonical membership in the clerical state
  (may be lost under c. 290 nn. 2°–3° without invalidating `clericalGrade`). -/
  inClericalState : Bool
  /-- True iff the Roman Pontiff has explicitly granted dispensation from clerical celibacy
  (c. 291 — sole authority capable of dispensing celibacy!). -/
  celibacyDispensedByPope : Bool
  /-- Current matrimonial status (cc. 1085, 1141–1142). -/
  marriageStatus : MarriageStatus
  /-- True iff a marriage nullity sentence has been issued in this person's case. -/
  hasPendingNullitySentence : Bool
  /-- True iff the nullity case remains open to *nova propositio causae* upon presentation
  of new and grave proofs (cc. 1643–1644 — NEVER becomes *res iudicata*). -/
  canReopenWithNewGraveProofs : Bool
  /-- Current episcopal see governance state (cc. 416–430). -/
  seeStatus : SeeGovernanceState
  /-- True iff a joint, manifestly null *processus brevior* petition is awaiting judgment
  (2015 *Mitis Iudex* c. 1683). -/
  pendingBreviorPetition : Bool
  /-- True iff a *processus brevior* affirmative sentence has been pronounced (c. 1687 §1). -/
  breviorSentencePronounced : Bool
  /-- Optional committed delict and its statutory prescription window (2021 c. 1362). -/
  delictCommitted : Option DelictWindow
  /-- Year in which the delict was committed. -/
  delictCommitYear : Nat
  /-- Current statutory penalty severity in force. -/
  lawPenaltyLevel : Nat
  /-- Minimum statutory penalty severity in force at any point since the delict was committed
  (**c. 1313 §1 *lex mitior***). -/
  minLawPenaltyLevel : Nat
  /-- Year in which judicial citation was issued under c. 1362 §3 (if any). -/
  citationYear : Option Nat
  /-- True iff a penal trial is currently active. -/
  trialActive : Bool
  /-- True iff the Dicastery for the Doctrine of the Faith has derogated from prescription
  (SST Art. 8 §3). -/
  ddfDerogated : Bool
  /-- True iff criminal action on the committed delict is currently prescribed (c. 1362). -/
  prescribed : Bool
  /-- True iff the person is in urgent danger of death (cc. 976, 1079). -/
  inDangerOfDeath : Bool
  /-- True iff the person is currently bound by an Apostolic-See-reserved excommunication. -/
  underReservedExcommunication : Bool
  /-- True iff the person owes mandatory 1-month recourse after danger-of-death remission
  of a reserved censure (**c. 1357 §3**). -/
  pendingRecourseAfterRemission : Bool
  deriving DecidableEq, Repr, BEq

/-- Canonical default initial world (year 0, unbaptized unmarried layperson in an occupied
diocese, no delict or censure). -/
def initialWorld : CanonicalWorld :=
  { year := 0
    baptized := false
    confirmed := false
    clericalGrade := .lay
    inClericalState := false
    celibacyDispensedByPope := false
    marriageStatus := .unmarried
    hasPendingNullitySentence := false
    canReopenWithNewGraveProofs := false
    seeStatus := .occupied
    pendingBreviorPetition := false
    breviorSentencePronounced := false
    delictCommitted := none
    delictCommitYear := 0
    lawPenaltyLevel := 0
    minLawPenaltyLevel := 0
    citationYear := none
    trialActive := false
    ddfDerogated := false
    prescribed := false
    inDangerOfDeath := false
    underReservedExcommunication := false
    pendingRecourseAfterRemission := false }

/-- Event alphabet of the canonical labeled transition system. -/
inductive CanonicalEvent where
  /-- Advance the canonical clock (and any ongoing vacancy duration) by `n` years. -/
  | advanceYears (n : Nat)
  /-- Confer valid Baptism (cc. 845 §1, 849). -/
  | receiveBaptism
  /-- Confer valid Confirmation (cc. 845 §1, 889 §1; requires prior Baptism). -/
  | receiveConfirmation
  /-- Confer valid Holy Orders to a strictly higher grade (cc. 290, 845 §1, 1024). -/
  | receiveOrdination (grade : ClericalState)
  /-- Contract a valid marriage (when no prior bond or undispensed sacred order exists). -/
  | contractValidMarriage (consummated : Bool)
  /-- Consummate an existing valid unconsummated baptized marriage (c. 1061 §1 → c. 1141). -/
  | consummateMarriage
  /-- Death of the spouse (the SOLE cause dissolving *ratum et consummatum*, c. 1141). -/
  | spouseDies
  /-- Papal dissolution *super rato et non consummato* (c. 1142 — valid ONLY when
  unconsummated; NEVER dissolves *ratum et consummatum*!). -/
  | papalDissolveNonConsummated
  /-- Pronounce a judicial sentence declaring marriage null (cc. 1643–1644; cannot nullify
  an objectively valid *ratum et consummatum* bond). -/
  | declareMarriageNull
  /-- Request *nova propositio causae* on a marriage nullity case (cc. 1643–1644). -/
  | reopenNovaPropositio (hasNewGraveProofs : Bool)
  /-- Dismiss cleric from the clerical state (c. 290 n. 2° — strips `inClericalState`,
  preserves valid `clericalGrade` and undispensed celibacy per c. 291!). -/
  | dismissFromClericalState
  /-- Roman Pontiff grants dispensation from clerical celibacy (c. 291). -/
  | grantPapalCelibacyDispensation
  /-- Episcopal see falls vacant (c. 416). -/
  | seeFallsVacant
  /-- College of Consultors elects a Diocesan Administrator (cc. 421, 427 §1). -/
  | electDiocesanAdmin
  /-- A new Diocesan Bishop takes canonical possession of the see (c. 382). -/
  | installNewBishop
  /-- Both spouses file an eligible manifestly null *processus brevior* petition (c. 1683). -/
  | fileJointBreviorPetition
  /-- Attempt to pronounce an affirmative *processus brevior* sentence (c. 1687 §1). -/
  | attemptBreviorSentence
  /-- Commit an ecclesiastical delict with statutory prescription window and initial penalty
  severity (2021 cc. 1313 §1, 1362). -/
  | commitDelict (w : DelictWindow) (penaltySeverity : Nat)
  /-- Subsequent penal law amendment changing statutory penalty severity (c. 1313 §1
  *lex mitior*). -/
  | amendPenalLaw (newSeverity : Nat)
  /-- Issue judicial citation initiating a penal trial (suspends prescription for at most
  3 years under 2021 **c. 1362 §3**). -/
  | issueCitation
  /-- Dicastery for the Doctrine of the Faith derogates from criminal prescription
  (SST Art. 8 §3). -/
  | grantDDFDerogation
  /-- Incur an Apostolic-See-reserved *latae sententiae* excommunication. -/
  | incurReservedExcommunication
  /-- Enter urgent danger of death (c. 976). -/
  | enterDangerOfDeath
  /-- Any priest absolves/remits a reserved excommunication in danger of death, activating
  mandatory 1-month recourse upon recovery (**cc. 976, 1357 §3**). -/
  | priestAbsolveInDangerOfDeath
  deriving DecidableEq, Repr, BEq

/-! ## Section 2: Query Predicates & Deterministic Transition System (`step`, `runTrace`) -/

/-- **2021 c. 1362 §§1–3**: Computes whether criminal action for a committed delict is
currently prescribed at `currentYear`, accounting for:
- age-18 clock start for c. 1398 §1 minor delicts (c. 1362 §2),
- at most **3 years** of suspension following timely judicial citation (c. 1362 §3), and
- DDF derogation lifting prescription (SST Art. 8 §3). -/
def computePrescribed (delict : Option DelictWindow) (commitYear : Nat)
    (citationYr : Option Nat) (ddfDerogated : Bool) (currentYear : Nat) : Bool :=
  if ddfDerogated then
    false
  else
    match delict with
    | none => false
    | some dw =>
      let startYr := dw.clockStartYear commitYear
      let rawElapsed := currentYear - startYr
      let suspCredit :=
        match citationYr with
        | none => 0
        | some cYr =>
          let suspStart := max startYr cYr
          min 3 (currentYear - suspStart)
      decide (rawElapsed - suspCredit ≥ dw.baseYears)

/-- Query: returns `true` iff criminal action on the current delict is prescribed under
2021 **c. 1362 §§1–3**. -/
def isActionPrescribedNow (w : CanonicalWorld) : Bool :=
  computePrescribed w.delictCommitted w.delictCommitYear w.citationYear w.ddfDerogated w.year

/-- Query: returns `true` iff the person can currently contract a valid marriage with
respect to prior bond (**c. 1085**) and sacred orders / celibacy (**cc. 290, 291, 1087**). -/
def canContractValidMarriageNow (w : CanonicalWorld) : Bool :=
  decide (w.marriageStatus ≠ .validUnconsummated ∧ w.marriageStatus ≠ .ratumEtConsummatum) &&
  (!w.clericalGrade.isCleric || w.celibacyDispensedByPope)

/-- Query: returns `true` iff a local authority can currently pronounce an affirmative
*processus brevior* sentence (**cc. 1683, 1687 §1**: requires an occupied see with a
Diocesan Bishop AND a pending eligible joint petition). -/
def canPronounceBreviorNow (w : CanonicalWorld) : Bool :=
  decide (w.seeStatus = .occupied) && w.pendingBreviorPetition

/-- Query: effective maximum applicable penalty severity under **c. 1313 §1 (*lex mitior*)**
— the minimum of the original law and every subsequent amendment since delict commission. -/
def effectiveMaxPenalty (w : CanonicalWorld) : Nat :=
  w.minLawPenaltyLevel

/-- Query: returns `true` iff any priest can currently remit the person's Apostolic-See-reserved
excommunication under **c. 976** (requires urgent danger of death). -/
def canRemitReservedCensureNow (w : CanonicalWorld) : Bool :=
  w.underReservedExcommunication && w.inDangerOfDeath

/-- Query: returns `true` iff a previously decided marriage nullity case can currently be
reopened (*nova propositio causae*) under **cc. 1643–1644**. -/
def canReopenNullityCaseNow (w : CanonicalWorld) (hasNewGraveProofs : Bool) : Bool :=
  w.hasPendingNullitySentence && w.canReopenWithNewGraveProofs && hasNewGraveProofs

/-- Deterministic single-step transition function of the canonical labeled transition system. -/
def step (w : CanonicalWorld) (ev : CanonicalEvent) : CanonicalWorld :=
  match ev with
  | .advanceYears n =>
    let newYear := w.year + n
    let newSee :=
      match w.seeStatus with
      | .occupied => .occupied
      | .vacant yrs hasAdmin => .vacant (yrs + n) hasAdmin
    { w with
      year := newYear
      seeStatus := newSee
      prescribed :=
        computePrescribed w.delictCommitted w.delictCommitYear w.citationYear
          w.ddfDerogated newYear }
  | .receiveBaptism =>
    { w with baptized := true }
  | .receiveConfirmation =>
    if w.baptized then { w with confirmed := true } else w
  | .receiveOrdination grade =>
    if w.baptized && decide (w.clericalGrade.rank < grade.rank) then
      { w with
        clericalGrade := grade
        inClericalState := true
        celibacyDispensedByPope := false }
    else
      w
  | .contractValidMarriage consummated =>
    if canContractValidMarriageNow w then
      let status :=
        if w.baptized && consummated then .ratumEtConsummatum else .validUnconsummated
      { w with marriageStatus := status }
    else
      w
  | .consummateMarriage =>
    if w.marriageStatus = .validUnconsummated && w.baptized then
      { w with marriageStatus := .ratumEtConsummatum }
    else
      w
  | .spouseDies =>
    match w.marriageStatus with
    | .validUnconsummated | .ratumEtConsummatum =>
      { w with marriageStatus := .dissolvedByDeath }
    | _ => w
  | .papalDissolveNonConsummated =>
    if w.marriageStatus = .validUnconsummated then
      { w with marriageStatus := .dissolvedNonConsummated }
    else
      w
  | .declareMarriageNull =>
    if w.marriageStatus = .ratumEtConsummatum then
      w
    else
      { w with
        marriageStatus := .declaredNull
        hasPendingNullitySentence := true
        canReopenWithNewGraveProofs := true }
  | .reopenNovaPropositio hasNewGraveProofs =>
    if canReopenNullityCaseNow w hasNewGraveProofs then
      { w with
        hasPendingNullitySentence := true
        canReopenWithNewGraveProofs := true }
    else
      w
  | .dismissFromClericalState =>
    if w.clericalGrade.isCleric then
      { w with inClericalState := false }
    else
      w
  | .grantPapalCelibacyDispensation =>
    if w.clericalGrade.isCleric then
      { w with celibacyDispensedByPope := true }
    else
      w
  | .seeFallsVacant =>
    { w with seeStatus := .vacant 0 false }
  | .electDiocesanAdmin =>
    match w.seeStatus with
    | .vacant yrs _ => { w with seeStatus := .vacant yrs true }
    | .occupied => w
  | .installNewBishop =>
    { w with seeStatus := .occupied }
  | .fileJointBreviorPetition =>
    { w with
      pendingBreviorPetition := true
      breviorSentencePronounced := false }
  | .attemptBreviorSentence =>
    if canPronounceBreviorNow w then
      { w with
        pendingBreviorPetition := false
        breviorSentencePronounced := true
        marriageStatus :=
          if w.marriageStatus = .ratumEtConsummatum then .ratumEtConsummatum else .declaredNull
        hasPendingNullitySentence := true
        canReopenWithNewGraveProofs := true }
    else
      w
  | .commitDelict dw sev =>
    let presc := computePrescribed (some dw) w.year none false w.year
    { w with
      delictCommitted := some dw
      delictCommitYear := w.year
      lawPenaltyLevel := sev
      minLawPenaltyLevel := sev
      citationYear := none
      trialActive := false
      ddfDerogated := false
      prescribed := presc }
  | .amendPenalLaw newSev =>
    { w with
      lawPenaltyLevel := newSev
      minLawPenaltyLevel := min w.minLawPenaltyLevel newSev }
  | .issueCitation =>
    if w.delictCommitted.isSome && w.citationYear.isNone && !isActionPrescribedNow w then
      { w with
        citationYear := some w.year
        trialActive := true
        prescribed :=
          computePrescribed w.delictCommitted w.delictCommitYear (some w.year)
            w.ddfDerogated w.year }
    else
      w
  | .grantDDFDerogation =>
    { w with
      ddfDerogated := true
      prescribed := false }
  | .incurReservedExcommunication =>
    { w with underReservedExcommunication := true }
  | .enterDangerOfDeath =>
    { w with inDangerOfDeath := true }
  | .priestAbsolveInDangerOfDeath =>
    if canRemitReservedCensureNow w then
      { w with
        underReservedExcommunication := false
        pendingRecourseAfterRemission := true }
    else
      w

/-- Executes a finite sequence of canonical events from starting state `w`. -/
def runTrace (w : CanonicalWorld) (trace : List CanonicalEvent) : CanonicalWorld :=
  trace.foldl step w

/-- Trace composition lemma: executing `t1 ++ t2` equals running `t2` from `runTrace w t1`. -/
theorem runTrace_append (w : CanonicalWorld) (t1 t2 : List CanonicalEvent) :
    runTrace w (t1 ++ t2) = runTrace (runTrace w t1) t2 := by
  simp [runTrace, List.foldl_append]

theorem runTrace_nil (w : CanonicalWorld) : runTrace w [] = w := rfl

theorem runTrace_cons (w : CanonicalWorld) (e : CanonicalEvent) (rest : List CanonicalEvent) :
    runTrace w (e :: rest) = runTrace (step w e) rest := rfl

/-! ## Section 3: Unbounded Trace-Induction Safety & Liveness Invariants -/

/-- Single-step lemma: no event ever moves the canonical clock backwards. -/
theorem step_year_monotone (w : CanonicalWorld) (ev : CanonicalEvent) :
    w.year ≤ (step w ev).year := by
  cases ev with
  | advanceYears n => simp [step]
  | _ =>
    dsimp [step]
    first
    | exact Nat.le_refl _
    | (split <;> exact Nat.le_refl _)

/-- **Unbounded Clock Monotonicity**: Across EVERY event trace of arbitrary length,
the canonical year never decreases. -/
theorem year_monotone_for_all_traces (trace : List CanonicalEvent) :
    ∀ w : CanonicalWorld, w.year ≤ (runTrace w trace).year := by
  induction trace with
  | nil => intro w; exact Nat.le_refl w.year
  | cons ev rest ih =>
    intro w
    rw [runTrace_cons]
    exact Nat.le_trans (step_year_monotone w ev) (ih (step w ev))

/-- Single-step lemma (c. 845 §1): no event can erase valid Baptism. -/
theorem step_preserves_baptism (w : CanonicalWorld) (ev : CanonicalEvent)
    (hb : w.baptized = true) : (step w ev).baptized = true := by
  cases ev <;> dsimp [step] <;>
    first
    | exact hb
    | rfl
    | (split <;> first | exact hb | rfl)

/-- **Unbounded Sacramental Indelibility — Baptism (c. 845 §1)**: Once validly baptized,
a person remains validly baptized across EVERY canonical event trace of arbitrary length. -/
theorem baptism_irreversible_for_all_traces (trace : List CanonicalEvent) :
    ∀ w : CanonicalWorld, w.baptized = true → (runTrace w trace).baptized = true := by
  induction trace with
  | nil => intro w hb; exact hb
  | cons ev rest ih =>
    intro w hb
    rw [runTrace_cons]
    exact ih (step w ev) (step_preserves_baptism w ev hb)

/-- Single-step lemma (c. 845 §1): no event can erase valid Confirmation. -/
theorem step_preserves_confirmation (w : CanonicalWorld) (ev : CanonicalEvent)
    (hc : w.confirmed = true) : (step w ev).confirmed = true := by
  cases ev <;> dsimp [step] <;>
    first
    | exact hc
    | rfl
    | (split <;> first | exact hc | rfl)

/-- **Unbounded Sacramental Indelibility — Confirmation (c. 845 §1)**: Once validly
confirmed, a person remains confirmed across EVERY canonical event trace of arbitrary length. -/
theorem confirmation_irreversible_for_all_traces (trace : List CanonicalEvent) :
    ∀ w : CanonicalWorld, w.confirmed = true → (runTrace w trace).confirmed = true := by
  induction trace with
  | nil => intro w hc; exact hc
  | cons ev rest ih =>
    intro w hc
    rw [runTrace_cons]
    exact ih (step w ev) (step_preserves_confirmation w ev hc)

/-- Single-step lemma (cc. 290, 845 §1): no event — not even `dismissFromClericalState` or
`grantPapalCelibacyDispensation` — can ever lower `clericalGrade.rank`. -/
theorem step_ordination_grade_monotone (w : CanonicalWorld) (ev : CanonicalEvent) :
    w.clericalGrade.rank ≤ (step w ev).clericalGrade.rank := by
  cases ev with
  | receiveOrdination g =>
    dsimp [step]
    by_cases h : (w.baptized && decide (w.clericalGrade.rank < g.rank)) = true
    · simp only [h, ↓reduceIte]
      have hlt : w.clericalGrade.rank < g.rank := by
        simp only [Bool.and_eq_true, decide_eq_true_eq] at h
        exact h.2
      exact Nat.le_of_lt hlt
    · simp only [h, Bool.false_eq_true, ↓reduceIte]
      exact Nat.le_refl _
  | _ =>
    dsimp [step]
    first
    | exact Nat.le_refl _
    | (split <;> exact Nat.le_refl _)

/-- **Unbounded Sacred Ordination Indelibility (cc. 290, 845 §1)**: Across EVERY canonical
event trace of arbitrary length — including repeated dismissals from the clerical state and
papal dispensations from celibacy — `clericalGrade.rank` is monotonically non-decreasing. -/
theorem ordination_grade_monotone_for_all_traces (trace : List CanonicalEvent) :
    ∀ w : CanonicalWorld, w.clericalGrade.rank ≤ (runTrace w trace).clericalGrade.rank := by
  induction trace with
  | nil => intro w; exact Nat.le_refl _
  | cons ev rest ih =>
    intro w
    rw [runTrace_cons]
    exact Nat.le_trans (step_ordination_grade_monotone w ev) (ih (step w ev))

/-- Helper: `c.isCleric = true ↔ c.rank ≥ 1`. -/
theorem clericalState_isCleric_iff_rank_pos (c : ClericalState) :
    c.isCleric = true ↔ 1 ≤ c.rank := by
  cases c <;> decide

/-- **c. 290 Corollary**: Once validly ordained to any clerical grade (deacon, priest, or
bishop), the character of Holy Orders (`clericalGrade.isCleric = true`) is NEVER lost
across any trace of arbitrary length. -/
theorem valid_ordination_never_invalidated_for_all_traces (trace : List CanonicalEvent)
    (w : CanonicalWorld) (hord : w.clericalGrade.isCleric = true) :
    (runTrace w trace).clericalGrade.isCleric = true := by
  rw [clericalState_isCleric_iff_rank_pos] at hord ⊢
  exact Nat.le_trans hord (ordination_grade_monotone_for_all_traces trace w)

/-- Single-step lemma (c. 1141): when `w.marriageStatus = .ratumEtConsummatum` and
`ev ≠ .spouseDies`, `marriageStatus` remains `.ratumEtConsummatum`. -/
theorem step_preserves_ratum_et_consummatum (w : CanonicalWorld) (ev : CanonicalEvent)
    (hm : w.marriageStatus = .ratumEtConsummatum) (hnd : ev ≠ .spouseDies) :
    (step w ev).marriageStatus = .ratumEtConsummatum := by
  cases ev with
  | spouseDies => exact absurd rfl hnd
  | contractValidMarriage c =>
    have hnot : canContractValidMarriageNow w = false := by
      simp [canContractValidMarriageNow, hm]
    simp [step, hnot, hm]
  | consummateMarriage =>
    simp [step, hm]
  | papalDissolveNonConsummated =>
    simp [step, hm]
  | declareMarriageNull =>
    simp [step, hm]
  | attemptBreviorSentence =>
    dsimp [step]
    split <;> simp [hm]
  | _ =>
    dsimp [step]
    first
    | exact hm
    | (split <;> exact hm)

/-- **Unbounded *Ratum et Consummatum* Indissolubility (c. 1141)**: For EVERY event trace of
arbitrary length that does NOT contain `spouseDies`, a valid consummated sacramental marriage
remains `.ratumEtConsummatum` — immune to papal dissolution *super rato*, nullity decrees,
*processus brevior*, remarriage attempts, dismissals, and passage of time! -/
theorem ratum_et_consummatum_indissoluble_for_all_non_death_traces
    (trace : List CanonicalEvent) :
    ∀ w : CanonicalWorld,
      w.marriageStatus = .ratumEtConsummatum →
      CanonicalEvent.spouseDies ∉ trace →
      (runTrace w trace).marriageStatus = .ratumEtConsummatum := by
  induction trace with
  | nil =>
    intro w hm _
    exact hm
  | cons ev rest ih =>
    intro w hm hnotMem
    rw [runTrace_cons]
    have hne : ev ≠ .spouseDies := fun heq => hnotMem (by simp [heq])
    have hrest : .spouseDies ∉ rest := fun hmem => hnotMem (by simp [hmem])
    exact ih (step w ev) (step_preserves_ratum_et_consummatum w ev hm hne) hrest

/-- Single-step lemma (cc. 1643–1644): once a marriage nullity sentence has been issued and
marked reopenable, NO event in the canonical transition system ever revokes reopening rights. -/
theorem step_preserves_nova_propositio_liveness (w : CanonicalWorld) (ev : CanonicalEvent)
    (hsent : w.hasPendingNullitySentence = true)
    (hopen : w.canReopenWithNewGraveProofs = true) :
    (step w ev).hasPendingNullitySentence = true ∧
    (step w ev).canReopenWithNewGraveProofs = true := by
  cases ev <;> dsimp [step] <;>
    first
    | exact ⟨hsent, hopen⟩
    | exact ⟨rfl, rfl⟩
    | (split <;> first | exact ⟨hsent, hopen⟩ | exact ⟨rfl, rfl⟩)

/-- **Unbounded Status-of-Persons Liveness (cc. 1643–1644)**: After `declareMarriageNull`
(on any non-*ratum et consummatum* state), across EVERY subsequent trace of arbitrary length
(regardless of years elapsed, vacancies, or new decrees), `canReopenNullityCaseNow _ true`
remains `true` — marriage status NEVER passes into *res iudicata* or locks out reopening! -/
theorem status_of_persons_always_reopenable_for_all_traces
    (trace : List CanonicalEvent) :
    ∀ w : CanonicalWorld,
      w.hasPendingNullitySentence = true →
      w.canReopenWithNewGraveProofs = true →
      canReopenNullityCaseNow (runTrace w trace) true = true := by
  induction trace with
  | nil =>
    intro w hs ho
    simp [runTrace, canReopenNullityCaseNow, hs, ho]
  | cons ev rest ih =>
    intro w hs ho
    rw [runTrace_cons]
    have ⟨hs', ho'⟩ := step_preserves_nova_propositio_liveness w ev hs ho
    exact ih (step w ev) hs' ho'

/-- Corollary immediately after `declareMarriageNull` (cc. 1643–1644). -/
theorem declared_null_always_reopenable_after_any_trace
    (w : CanonicalWorld) (hnotRC : w.marriageStatus ≠ .ratumEtConsummatum)
    (trace : List CanonicalEvent) :
    canReopenNullityCaseNow (runTrace (step w .declareMarriageNull) trace) true = true := by
  have hstep : (step w .declareMarriageNull).hasPendingNullitySentence = true ∧
               (step w .declareMarriageNull).canReopenWithNewGraveProofs = true := by
    simp [step, hnotRC]
  exact status_of_persons_always_reopenable_for_all_traces trace _ hstep.1 hstep.2

/-- Single-step lemma (c. 1313 §1 *lex mitior*): every event other than a brand-new
`commitDelict` leaves `effectiveMaxPenalty` monotonically non-increasing. -/
theorem step_lex_mitior_monotone (w : CanonicalWorld) (ev : CanonicalEvent)
    (hnoNew : ∀ dw sev, ev ≠ .commitDelict dw sev) :
    effectiveMaxPenalty (step w ev) ≤ effectiveMaxPenalty w := by
  cases ev with
  | commitDelict dw sev => exact absurd rfl (hnoNew dw sev)
  | amendPenalLaw newSev =>
    simp [step, effectiveMaxPenalty, Nat.min_le_left]
  | _ =>
    dsimp [step, effectiveMaxPenalty]
    first
    | exact Nat.le_refl _
    | (split <;> exact Nat.le_refl _)

/-- **Unbounded *Lex Mitior* Monotonicity (c. 1313 §1)**: Across ANY trace containing no
new delict (including arbitrary sequences of `amendPenalLaw` events — both harsher and
milder!), `effectiveMaxPenalty` is monotonically non-increasing. -/
theorem lex_mitior_monotone_for_all_traces (trace : List CanonicalEvent) :
    ∀ w : CanonicalWorld,
      (∀ e ∈ trace, ∀ dw sev, e ≠ .commitDelict dw sev) →
      effectiveMaxPenalty (runTrace w trace) ≤ effectiveMaxPenalty w := by
  induction trace with
  | nil => intro w _; exact Nat.le_refl _
  | cons ev rest ih =>
    intro w hno
    rw [runTrace_cons]
    have hev : ∀ dw sev, ev ≠ .commitDelict dw sev := fun dw sev =>
      hno ev (by simp) dw sev
    have hrest : ∀ e ∈ rest, ∀ dw sev, e ≠ .commitDelict dw sev := fun e he dw sev =>
      hno e (by simp [he]) dw sev
    exact Nat.le_trans (ih (step w ev) hrest) (step_lex_mitior_monotone w ev hev)

/-- **c. 1313 §1–§2 Concrete Amendment Corollary**: Raising a penalty after delict commission
cannot raise `effectiveMaxPenalty`, while lowering a penalty to `0` (abolition) immediately
drops `effectiveMaxPenalty` to `0`. -/
theorem lex_mitior_harsher_then_abolition_example :
    let w1 := runTrace initialWorld [.commitDelict .sevenYr 5, .amendPenalLaw 9]
    let w2 := runTrace w1 [.amendPenalLaw 0, .amendPenalLaw 7]
    effectiveMaxPenalty w1 = 5 ∧ effectiveMaxPenalty w2 = 0 := by
  decide

/-! ## Section 4: Sound & Complete Bounded Trace Model Checker -/

/-- Pure structurally recursive bounded trace explorer: enumerates all event traces of
length `≤ maxDepth` over `alphabet` whose terminal state from `init` satisfies `goal`. -/
def boundedTraceExplore (init : CanonicalWorld) (alphabet : List CanonicalEvent)
    (goal : CanonicalWorld → Bool) : Nat → List (List CanonicalEvent)
  | 0 => if goal init then [[]] else []
  | depth + 1 =>
    let here := if goal init then [[]] else []
    let deeper := alphabet.flatMap fun ev =>
      (boundedTraceExplore (step init ev) alphabet goal depth).map (ev :: ·)
    here ++ deeper

/-- Iterative-deepening shortest-witness finder returning a minimal-length trace of length
`≤ maxDepth` reaching `goal` from `init` (if one exists). -/
def findShortestWitness (init : CanonicalWorld) (alphabet : List CanonicalEvent)
    (goal : CanonicalWorld → Bool) (maxDepth : Nat) : Option (List CanonicalEvent) :=
  (List.range (maxDepth + 1)).findSome? fun d =>
    (boundedTraceExplore init alphabet goal d).head?

/-- **Model-Checker Soundness Theorem**: Every trace returned by `boundedTraceExplore`
genuinely reaches a state satisfying `goal` and has length `≤ maxDepth`. -/
theorem boundedTraceExplore_sound (alphabet : List CanonicalEvent)
    (goal : CanonicalWorld → Bool) :
    ∀ (depth : Nat) (init : CanonicalWorld) (tr : List CanonicalEvent),
      tr ∈ boundedTraceExplore init alphabet goal depth →
      goal (runTrace init tr) = true ∧ tr.length ≤ depth := by
  intro depth
  induction depth with
  | zero =>
    intro init tr hmem
    simp only [boundedTraceExplore] at hmem
    split at hmem
    · rename_i hg
      simp only [List.mem_singleton] at hmem
      subst hmem
      exact ⟨hg, Nat.le_refl 0⟩
    · simp at hmem
  | succ d ih =>
    intro init tr hmem
    simp only [boundedTraceExplore, List.mem_append] at hmem
    rcases hmem with hhere | hdeep
    · split at hhere
      · rename_i hg
        simp only [List.mem_singleton] at hhere
        subst hhere
        exact ⟨hg, Nat.zero_le _⟩
      · simp at hhere
    · simp only [List.mem_flatMap, List.mem_map] at hdeep
      rcases hdeep with ⟨ev, _, tr', htr', rfl⟩
      have ⟨hg, hlen⟩ := ih (step init ev) tr' htr'
      exact ⟨by simpa [runTrace_cons] using hg, Nat.succ_le_succ hlen⟩

/-- **Model-Checker Completeness Theorem**: Every trace over `alphabet` of length `≤ depth`
that reaches `goal` is guaranteed to be discovered by `boundedTraceExplore`. -/
theorem boundedTraceExplore_complete (alphabet : List CanonicalEvent)
    (goal : CanonicalWorld → Bool) :
    ∀ (tr : List CanonicalEvent) (depth : Nat) (init : CanonicalWorld),
      (∀ e ∈ tr, e ∈ alphabet) →
      tr.length ≤ depth →
      goal (runTrace init tr) = true →
      tr ∈ boundedTraceExplore init alphabet goal depth := by
  intro tr
  induction tr with
  | nil =>
    intro depth init _ _ hg
    cases depth with
    | zero => simp [boundedTraceExplore, runTrace] at hg ⊢; exact hg
    | succ d => simp [boundedTraceExplore, runTrace] at hg ⊢; exact hg
  | cons ev rest ih =>
    intro depth init halph hlen hg
    cases depth with
    | zero => simp at hlen
    | succ d =>
      simp only [boundedTraceExplore, List.mem_append]
      right
      simp only [List.mem_flatMap, List.mem_map]
      have hev : ev ∈ alphabet := halph ev (by simp)
      have hrest : ∀ e ∈ rest, e ∈ alphabet := fun e he => halph e (by simp [he])
      have hlen' : rest.length ≤ d := Nat.le_of_succ_le_succ hlen
      have hg' : goal (runTrace (step init ev) rest) = true := by
        simpa [runTrace_cons] using hg
      exact ⟨ev, hev, rest, ih d (step init ev) hrest hlen' hg', rfl⟩

/-! ## Section 5: Four Verified Multi-Step Counterexample & Lifecycle Traces -/

/-- **Counterexample Trace 1 (2021 c. 1362 §3 Mid-Trial Prescription Collapse)**:
A 3-year delict is timely cited at year 2 (before prescription expires, leaving `trialActive = true`),
yet 5 years later (at year 7) the 3-year citation suspension cap has elapsed and criminal
action expires **MID-TRIAL** (`isActionPrescribedNow = true` while `trialActive = true`),
unless the DDF grants derogation (`grantDDFDerogation`). -/
def midTrialCollapseTrace : List CanonicalEvent :=
  [.commitDelict .threeYr 2, .advanceYears 2, .issueCitation, .advanceYears 5]

theorem trace_midTrial_prescription_collapse :
    let atCitation := runTrace initialWorld [.commitDelict .threeYr 2, .advanceYears 2, .issueCitation]
    let midTrial := runTrace initialWorld midTrialCollapseTrace
    let afterDDF := step midTrial .grantDDFDerogation
    atCitation.trialActive = true ∧
    isActionPrescribedNow atCitation = false ∧
    midTrial.trialActive = true ∧
    isActionPrescribedNow midTrial = true ∧
    midTrial.prescribed = true ∧
    isActionPrescribedNow afterDDF = false := by
  decide

/-- **Counterexample Trace 2 (Book II cc. 427–428 × Book VII cc. 1683, 1687 §1
*Sede Vacante* *Processus Brevior* Deadlock)**:
When the see falls vacant and a Diocesan Administrator is elected, an eligible joint
manifestly null petition hits a local competence deadlock (`canPronounceBreviorNow = false`;
attempting to issue sentence fails), unlocking ONLY after `installNewBishop`. -/
def vacancyBreviorDeadlockTrace : List CanonicalEvent :=
  [.seeFallsVacant, .electDiocesanAdmin, .fileJointBreviorPetition]

theorem trace_vacancy_brevior_deadlock :
    let deadlocked := runTrace initialWorld vacancyBreviorDeadlockTrace
    let failedAttempt := step deadlocked .attemptBreviorSentence
    let unlocked := runTrace failedAttempt [.installNewBishop]
    let resolved := step unlocked .attemptBreviorSentence
    deadlocked.seeStatus = .vacant 0 true ∧
    canPronounceBreviorNow deadlocked = false ∧
    failedAttempt.breviorSentencePronounced = false ∧
    canPronounceBreviorNow unlocked = true ∧
    resolved.breviorSentencePronounced = true ∧
    resolved.marriageStatus = .declaredNull := by
  decide

/-- **Counterexample Trace 3 (Book II cc. 290–291 × Book IV c. 1087 Dismissed Priest
Marriage Trap)**:
After valid Baptism, priestly ordination, and dismissal from the clerical state,
`inClericalState = false` yet `clericalGrade = .priest` remains indelible (c. 290) and
celibacy remains undispensed (c. 291), blocking valid marriage (`canContractValidMarriageNow = false`)
until the Roman Pontiff explicitly grants `grantPapalCelibacyDispensation`. -/
def dismissedPriestTrapTrace : List CanonicalEvent :=
  [.receiveBaptism, .receiveOrdination .priest, .dismissFromClericalState]

theorem trace_dismissed_priest_marriage_trap :
    let trapped := runTrace initialWorld dismissedPriestTrapTrace
    let blockedAttempt := step trapped (.contractValidMarriage true)
    let dispensed := step trapped .grantPapalCelibacyDispensation
    let married := step dispensed (.contractValidMarriage true)
    trapped.inClericalState = false ∧
    trapped.clericalGrade = .priest ∧
    canContractValidMarriageNow trapped = false ∧
    blockedAttempt.marriageStatus = .unmarried ∧
    canContractValidMarriageNow dispensed = true ∧
    dispensed.clericalGrade = .priest ∧
    married.marriageStatus = .ratumEtConsummatum := by
  decide

/-- **Lifecycle Trace 4 (cc. 976, 1357 §3 Danger-of-Death Remission & Mandatory Recourse)**:
Outside danger of death, an ordinary priest cannot remit an Apostolic-See-reserved
excommunication; upon `enterDangerOfDeath`, `priestAbsolveInDangerOfDeath` validly clears
`underReservedExcommunication` and immediately activates `pendingRecourseAfterRemission = true`
(mandatory 1-month recourse upon recovery under c. 1357 §3). -/
def dangerOfDeathRemissionTrace : List CanonicalEvent :=
  [.incurReservedExcommunication, .enterDangerOfDeath, .priestAbsolveInDangerOfDeath]

theorem trace_danger_of_death_remission_recourse :
    let outsideDanger := runTrace initialWorld [.incurReservedExcommunication, .priestAbsolveInDangerOfDeath]
    let remitted := runTrace initialWorld dangerOfDeathRemissionTrace
    outsideDanger.underReservedExcommunication = true ∧
    outsideDanger.pendingRecourseAfterRemission = false ∧
    remitted.underReservedExcommunication = false ∧
    remitted.pendingRecourseAfterRemission = true := by
  decide

/-- **2021 c. 1362 §1 n. 1° & §2 / c. 1398 §1 (Minor-Victim Clock Start at Age 18)**:
For a delict committed against a 12-year-old minor, the 20-year prescription clock does NOT
begin until 6 years later (when the victim turns 18): at year 25 (19 years after age 18)
action is NOT yet prescribed, while at year 26 (20 years after age 18) it prescribes unless
timely cited or derogated by the DDF. -/
theorem trace_twentyYr_minor_clock_starts_at_age_18 :
    let w25 := runTrace initialWorld [.commitDelict (.twentyYrMinor 12) 4, .advanceYears 25]
    let w26 := step w25 (.advanceYears 1)
    let w26DDF := step w26 .grantDDFDerogation
    isActionPrescribedNow w25 = false ∧
    isActionPrescribedNow w26 = true ∧
    isActionPrescribedNow w26DDF = false := by
  decide

/-- **Automated Bounded Model-Checker Demonstration**: Running `findShortestWitness` over
a finite clerical/matrimonial alphabet automatically discovers the 3-step dismissed-priest
marriage trap (`inClericalState = false ∧ clericalGrade.isCleric = true ∧ !canContractValidMarriageNow`)
without hand-constructing the trace! -/
theorem model_checker_discovers_dismissed_priest_trap :
    let alphabet : List CanonicalEvent :=
      [.receiveBaptism, .receiveOrdination .priest, .dismissFromClericalState,
       .grantPapalCelibacyDispensation]
    let trapGoal : CanonicalWorld → Bool := fun w =>
      !w.inClericalState && w.clericalGrade.isCleric && !canContractValidMarriageNow w
    findShortestWitness initialWorld alphabet trapGoal 3 =
      some [.receiveBaptism, .receiveOrdination .priest, .dismissFromClericalState] := by
  decide

/-- **Automated Bounded Model-Checker Demonstration (Vacancy Deadlock)**: Running
`findShortestWitness` over a governance/matrimonial alphabet automatically discovers a
minimal 2-step *sede vacante* *processus brevior* deadlock (`seeStatus ≠ .occupied ∧
pendingBreviorPetition = true ∧ !canPronounceBreviorNow`). -/
theorem model_checker_discovers_vacancy_brevior_deadlock :
    let alphabet : List CanonicalEvent :=
      [.seeFallsVacant, .electDiocesanAdmin, .fileJointBreviorPetition, .installNewBishop]
    let deadlockGoal : CanonicalWorld → Bool := fun w =>
      decide (w.seeStatus ≠ .occupied) && w.pendingBreviorPetition && !canPronounceBreviorNow w
    findShortestWitness initialWorld alphabet deadlockGoal 3 =
      some [.seeFallsVacant, .fileJointBreviorPetition] := by
  decide

/-- **Automated Bounded Model-Checker Demonstration (Mid-Trial Prescription Collapse)**:
Running `findShortestWitness` over a 4-event penal timeline alphabet automatically discovers
a minimal 4-step trace in which a timely-cited delict expires **mid-trial** under 2021
c. 1362 §3 (`trialActive = true ∧ isActionPrescribedNow = true`). -/
theorem model_checker_discovers_midTrial_prescription_collapse :
    let alphabet : List CanonicalEvent :=
      [.commitDelict .threeYr 2, .advanceYears 2, .issueCitation, .advanceYears 5]
    let collapseGoal : CanonicalWorld → Bool := fun w =>
      w.trialActive && isActionPrescribedNow w
    findShortestWitness initialWorld alphabet collapseGoal 4 =
      some midTrialCollapseTrace := by
  decide

end CanonLaw.TemporalStateMachine
