import CanonLaw.Basic

/-!
# Book IV Part I Remedies, Privileges, Sponsors, Stipends & Indulgences (`CanonLaw.MarriageRemedies`)

Formalization of the remaining rule-bearing subsystems of Book IV, Part I of the
1983 Code of Canon Law (*Codex Iuris Canonici*):

1. **Dissolution of the Marriage Bond** (cc. 1141–1150 & Petrine Privilege):
   - *Ratum et consummatum* absolute indissolubility by any human power (c. 1141).
   - Papal dissolution of non-consummated marriage (*ratum non consummatum*, c. 1142).
   - Pauline Privilege (*in favorem fidei*, cc. 1143–1147), including interpellations
     (c. 1144) and *ipso facto* dissolution upon contracting a new valid marriage.
   - Polygamy privilege (c. 1148), captivity/persecution privilege (c. 1149),
     Petrine Privilege (*in favorem fidei*, papal-only), and favor of the faith
     in doubt (c. 1150).
2. **Separation with the Bond Remaining** (cc. 1151–1155):
   - Adultery separation right, bars (consent, giving cause, reciprocal adultery,
     express or tacit condonation), and the **6-month tacit condonation presumption**
     absent ecclesiastical or civil recourse (c. 1152 §§1–3).
   - Grave mental or physical danger to spouse or children: immediate departure
     on own authority when delay is dangerous, and obligation to restore conjugal
     living when the cause ceases (c. 1153 §§1–2).
3. **Simple Convalidation & Radical Sanation (*Sanatio in Radice*)** (cc. 1156–1165):
   - Simple convalidation of diriment impediments (cc. 1156–1158), consent defects
     (c. 1159), and defect of form (c. 1160).
   - Radical sanation without renewal of consent (c. 1161), retroactivity to
     celebration or to later consent (cc. 1161 §2, 1162 §2), absolute consent
     perseverance requirement (cc. 1162 §1, 1163 §1), impossibility while a
     natural/divine impediment persists (c. 1163 §2), and Diocesan Bishop vs.
     Apostolic See competence including the c. 1165 §2 *quod iam cessavit* bar
     on ceased natural/divine impediments.
4. **Sacramental Sponsors, Mass Offerings & Indulgences** (cc. 872–874, 892–893,
   945–958, 992–997):
   - Baptism & Confirmation sponsors (cc. 874, 893) and baptized non-Catholic
     Christian witnesses (c. 874 §2).
   - Mass offerings/stipends: separate Mass per offering (c. 948), single-offering
     daily retention cap with Christmas Day exception (c. 951 §1), concelebrated
     second-Mass bar (c. 951 §2), and 1-year obligation & transfer rule (cc. 953, 956).
   - Indulgences: partial/plenary (c. 993), application for self or deceased
     (c. 994), granting/delegation competence (c. 995), and subject capacity,
     state of grace, intention, and prescribed works (c. 996).

All definitions and proofs use pure Lean 4 standard library with zero `sorry`,
zero `admit`, zero custom axioms, and zero `native_decide`/`unsafe`/`partial`.
-/

namespace CanonLaw.MarriageRemedies

open CanonLaw

/-! ## 1. Dissolution of the Marriage Bond (cc. 1141–1150 & Petrine Privilege) -/

/-- State of a valid marriage bond relevant to canonical dissolution rules
(cc. 1061, 1141–1150). -/
structure ValidMarriageBond where
  party1 : Person
  party2 : Person
  /-- c. 1061 §1: Whether the marriage was consummated in a human manner *after*
  both spouses were baptized (*ratum et consummatum*, c. 1141). -/
  consummatedAfterBothBaptized : Bool
  /-- Whether the marriage has been consummated at all (relevant to c. 1142
  non-consummated marriage between a baptized and an unbaptized person). -/
  consummated : Bool
  /-- Whether both parties were unbaptized at the moment the marriage was contracted
  (precondition of cc. 1143, 1148, 1149). -/
  bothUnbaptizedAtMarriage : Bool := false
  /-- Whether at least one of the spouses has died (c. 1141). -/
  spouseDeceased : Bool := false
  deriving DecidableEq, Repr, BEq

namespace ValidMarriageBond

/-- c. 1061 §1: A valid marriage between two baptized persons is called *ratum*
(ratified / sacramental). -/
def isRatified (b : ValidMarriageBond) : Bool :=
  b.party1.isBaptized && b.party2.isBaptized

/-- c. 1061 §1 & c. 1141: A marriage is *ratum et consummatum* iff both parties
are baptized and have consummated the marriage after both were baptized. -/
def isRatumEtConsummatum (b : ValidMarriageBond) : Bool :=
  b.isRatified && b.consummatedAfterBothBaptized

/-- c. 1142: A marriage is non-consummated iff consummation has not occurred. -/
def isNonConsummated (b : ValidMarriageBond) : Bool :=
  !b.consummated

end ValidMarriageBond

/-- Canonical causes and privileges for dissolution of a valid marriage bond
(cc. 1141–1150 & Petrine Privilege). -/
inductive DissolutionMechanism where
  /-- c. 1141: Natural death of a spouse (the sole cause dissolving *ratum et consummatum*). -/
  | death
  /-- c. 1142 (*ratum non consummatum*): Papal dissolution of a non-consummated
  marriage between baptized persons or between a baptized and an unbaptized person,
  for a just cause, at the request of both parties or of one even if the other is
  unwilling. -/
  | nonConsummatedPapal
      (authority : AuthorityLevel)
      (hasJustCause : Bool)
      (atLeastOnePartyRequests : Bool)
      (otherPartyWilling : Bool := false)
  /-- cc. 1143–1147 (Pauline Privilege): Dissolution *in favorem fidei* of a
  marriage entered into by two unbaptized persons, taking effect *ipso facto* when
  the newly baptized party contracts a new valid marriage after the unbaptized
  party departs without just cause given after baptism and interpellations (c. 1144)
  are performed negatively or dispensed by the Local Ordinary. -/
  | paulinePrivilege
      (unbaptizedPartyDeparts : Bool)
      (baptizedGaveJustCauseAfterBaptism : Bool)
      (interpellationsDoneNegativelyOrDispensed : Bool)
      (newValidMarriageContracted : Bool)
  /-- c. 1148 (Polygamy privilege): Unbaptized polygamist who receives Baptism in
  the Catholic Church and finds it a hardship to remain with the first spouse may
  retain one spouse (contracted in canonical form, §2) and dismiss the others. -/
  | polygamyPrivilege
      (receivedBaptismInCatholicChurch : Bool)
      (hardshipToRemainWithFirst : Bool)
      (newMarriageInCanonicalForm : Bool)
  /-- c. 1149 (Captivity or persecution privilege): Unbaptized person baptized in
  the Catholic Church unable to re-establish cohabitation with the unbaptized
  spouse due to captivity or persecution may contract another marriage, even if
  the other spouse meanwhile received baptism, without prejudice to c. 1141. -/
  | captivityOrPersecution
      (receivedBaptismInCatholicChurch : Bool)
      (cohabitationImpossibleByCaptivityOrPersecution : Bool)
      (newValidMarriageContracted : Bool)
  /-- Petrine Privilege (*in favorem fidei*, *Potestas Ecclesiae*): Papal-only
  dissolution of a non-sacramental valid marriage (at least one party unbaptized)
  granted by the Roman Pontiff in favor of the faith. -/
  | petrinePrivilege
      (authority : AuthorityLevel)
      (inFavorOfFaith : Bool)
  deriving DecidableEq, Repr, BEq

/-- Evaluates whether `m` validly dissolves the marriage bond `b` under
cc. 1141–1150 and Petrine Privilege jurisprudence. -/
def canDissolveBond (b : ValidMarriageBond) (m : DissolutionMechanism) : Bool :=
  match m with
  | .death =>
    b.spouseDeceased
  | .nonConsummatedPapal authority hasJustCause atLeastOneRequests _ =>
    !b.isRatumEtConsummatum &&
    b.isNonConsummated &&
    (b.party1.isBaptized || b.party2.isBaptized) &&
    decide (authority = .apostolicSee) &&
    hasJustCause &&
    atLeastOneRequests
  | .paulinePrivilege departs gaveJustCause interpellated newMarriage =>
    !b.isRatumEtConsummatum &&
    b.bothUnbaptizedAtMarriage &&
    (b.party1.isBaptized != b.party2.isBaptized) &&
    departs &&
    !gaveJustCause &&
    interpellated &&
    newMarriage
  | .polygamyPrivilege baptizedCatholic hardship canonicalForm =>
    !b.isRatumEtConsummatum &&
    b.bothUnbaptizedAtMarriage &&
    !b.isRatified &&
    baptizedCatholic &&
    hardship &&
    canonicalForm
  | .captivityOrPersecution baptizedCatholic impossible newMarriage =>
    !b.isRatumEtConsummatum &&
    b.bothUnbaptizedAtMarriage &&
    baptizedCatholic &&
    impossible &&
    newMarriage
  | .petrinePrivilege authority inFavorOfFaith =>
    !b.isRatumEtConsummatum &&
    !b.isRatified &&
    decide (authority = .apostolicSee) &&
    inFavorOfFaith

/-- c. 1144 §2: The Local Ordinary (or higher) may dispense from Pauline
interpellations (before or after baptism) when a summary extrajudicial process
establishes that interpellation cannot be made or would be useless. -/
def canDispensePaulineInterpellations
    (auth : AuthorityLevel) (impossibleOrUselessEstablished : Bool) : Bool :=
  auth.isLocalOrdinaryOrHigher && impossibleOrUselessEstablished

/-- c. 1147: For a grave cause, the Local Ordinary may allow a baptized party
using the Pauline privilege to contract marriage with a non-Catholic party
(baptized or unbaptized), observing the norms on mixed marriages. -/
def canPermitPaulineMarriageWithNonCatholic
    (auth : AuthorityLevel) (hasGraveCause : Bool) (mixedMarriageNormsObserved : Bool) : Bool :=
  auth.isLocalOrdinaryOrHigher && hasGraveCause && mixedMarriageNormsObserved

/-- Canonical resolution rule in doubt (c. 1060 vs. c. 1150). -/
inductive DoubtFavor where
  /-- c. 1060: Marriage enjoys the favor of the law (*favor matrimonii*). -/
  | favorOfMarriage
  /-- c. 1150: In a doubtful matter, the privilege of the faith enjoys the favor
  of the law (*privilegium fidei gaudet favore legis*). -/
  | favorOfTheFaith
  deriving DecidableEq, Repr, BEq

/-- c. 1150: Resolves canonical doubt between c. 1060 and c. 1150. -/
def resolvePrivilegeDoubt (concernsPrivilegeOfFaith : Bool) : DoubtFavor :=
  if concernsPrivilegeOfFaith then .favorOfTheFaith else .favorOfMarriage

/-! ### 1.1 Machine-Checked Theorems on Dissolution (cc. 1141–1150) -/

/-- c. 1141: A ratified and consummated marriage (*ratum et consummatum*) CANNOT
be dissolved by ANY human power (not even the Roman Pontiff) or by any cause
other than death. -/
theorem ratum_et_consummatum_indissoluble_by_any_human_power
    (b : ValidMarriageBond) (m : DissolutionMechanism)
    (hrc : b.isRatumEtConsummatum = true)
    (hnotDeath : m ≠ .death) :
    canDissolveBond b m = false := by
  cases m with
  | death => exact absurd rfl hnotDeath
  | nonConsummatedPapal _ _ _ _ => simp [canDissolveBond, hrc]
  | paulinePrivilege _ _ _ _ => simp [canDissolveBond, hrc]
  | polygamyPrivilege _ _ _ => simp [canDissolveBond, hrc]
  | captivityOrPersecution _ _ _ => simp [canDissolveBond, hrc]
  | petrinePrivilege _ _ => simp [canDissolveBond, hrc]

/-- c. 1141: If a *ratum et consummatum* marriage is dissolved, the cause MUST be
death of a spouse. -/
theorem ratum_et_consummatum_dissolved_only_by_death
    (b : ValidMarriageBond) (m : DissolutionMechanism)
    (hrc : b.isRatumEtConsummatum = true)
    (hdiss : canDissolveBond b m = true) :
    m = .death ∧ b.spouseDeceased = true := by
  cases m with
  | death =>
    simp [canDissolveBond] at hdiss
    exact ⟨rfl, hdiss⟩
  | nonConsummatedPapal _ _ _ _ => simp [canDissolveBond, hrc] at hdiss
  | paulinePrivilege _ _ _ _ => simp [canDissolveBond, hrc] at hdiss
  | polygamyPrivilege _ _ _ => simp [canDissolveBond, hrc] at hdiss
  | captivityOrPersecution _ _ _ => simp [canDissolveBond, hrc] at hdiss
  | petrinePrivilege _ _ => simp [canDissolveBond, hrc] at hdiss

/-- c. 1142: No authority below the Roman Pontiff (not even a Diocesan Bishop or
Local Ordinary) can dissolve a non-consummated marriage. -/
theorem non_consummated_dissolution_papal_only
    (b : ValidMarriageBond) (auth : AuthorityLevel)
    (hne : auth ≠ .apostolicSee) (jc req willing : Bool) :
    canDissolveBond b (.nonConsummatedPapal auth jc req willing) = false := by
  simp [canDissolveBond, hne]

/-- c. 1142: The Roman Pontiff CAN dissolve a non-consummated marriage between
baptized persons (or between a baptized and an unbaptized person) for a just cause
at the request of one party, EVEN IF the other party is unwilling. -/
theorem non_consummated_papal_dissolution_even_if_other_unwilling
    (b : ValidMarriageBond)
    (hnc : b.consummated = false)
    (hncab : b.consummatedAfterBothBaptized = false)
    (hbap : b.party1.isBaptized = true ∨ b.party2.isBaptized = true) :
    canDissolveBond b (.nonConsummatedPapal .apostolicSee true true false) = true := by
  have hb : (b.party1.isBaptized || b.party2.isBaptized) = true := by
    rcases hbap with h1 | h2
    · simp [h1]
    · simp [h2]
  simp [canDissolveBond, ValidMarriageBond.isRatumEtConsummatum,
    ValidMarriageBond.isNonConsummated, hnc, hncab, hb]

/-- c. 1143 §1: Under the Pauline privilege, the prior bond is dissolved ONLY at
the moment the newly baptized party contracts a new valid marriage (`newMarriage = true`). -/
theorem pauline_privilege_requires_new_marriage
    (b : ValidMarriageBond) (dep cause interp : Bool) :
    canDissolveBond b (.paulinePrivilege dep cause interp false) = false := by
  simp [canDissolveBond]

/-- c. 1143 §2 & c. 1144 §1: Pauline privilege fails if the baptized party gave
just cause for departure after baptism, OR if interpellations were neither
performed negatively nor validly dispensed, OR if both parties were not unbaptized
at marriage. -/
theorem pauline_privilege_strict_preconditions
    (b : ValidMarriageBond) (dep cause interp newM : Bool) :
    (cause = true → canDissolveBond b (.paulinePrivilege dep cause interp newM) = false) ∧
    (interp = false → canDissolveBond b (.paulinePrivilege dep cause interp newM) = false) ∧
    (b.bothUnbaptizedAtMarriage = false →
      canDissolveBond b (.paulinePrivilege dep cause interp newM) = false) := by
  refine ⟨?_, ?_, ?_⟩
  · intro hc; simp [canDissolveBond, hc]
  · intro hi; simp [canDissolveBond, hi]
  · intro hu; simp [canDissolveBond, hu]

/-- cc. 1143–1144: Positive witness — when two unbaptized spouses married, one
later receives Baptism, the unbaptized spouse departs without just cause,
interpellations are completed/dispensed, and a new valid marriage is contracted,
the Pauline privilege dissolves the prior bond *ipso facto*. -/
theorem pauline_privilege_dissolves_when_conditions_met
    (b : ValidMarriageBond)
    (hunbap : b.bothUnbaptizedAtMarriage = true)
    (hb1 : b.party1.isBaptized = true) (hb2 : b.party2.isBaptized = false) :
    canDissolveBond b (.paulinePrivilege true false true true) = true := by
  simp [canDissolveBond, ValidMarriageBond.isRatumEtConsummatum,
    ValidMarriageBond.isRatified, hunbap, hb1, hb2]

/-- c. 1149: Under the captivity/persecution privilege, even if the separated spouse
has in the meantime received baptism (`b.isRatified = true`), the Catholic convert
may still contract a new marriage provided the marriage was NOT consummated after
both were baptized (preserving c. 1141). -/
theorem captivity_privilege_works_if_not_consummated_after_baptism
    (b : ValidMarriageBond)
    (hunbap : b.bothUnbaptizedAtMarriage = true)
    (hncab : b.consummatedAfterBothBaptized = false) :
    canDissolveBond b (.captivityOrPersecution true true true) = true := by
  simp [canDissolveBond, ValidMarriageBond.isRatumEtConsummatum, hunbap, hncab]

/-- Petrine Privilege (*in favorem fidei*): Reserved exclusively to the Roman
Pontiff and limited to non-sacramental (non-ratified) marriages. -/
theorem petrine_privilege_papal_only_and_non_sacramental
    (b : ValidMarriageBond) (auth : AuthorityLevel) (ff : Bool) :
    (auth ≠ .apostolicSee → canDissolveBond b (.petrinePrivilege auth ff) = false) ∧
    (b.isRatified = true → canDissolveBond b (.petrinePrivilege auth ff) = false) ∧
    (b.isRatified = false → canDissolveBond b (.petrinePrivilege .apostolicSee true) = true) := by
  refine ⟨?_, ?_, ?_⟩
  · intro hne; simp [canDissolveBond, hne]
  · intro hrat; simp [canDissolveBond, hrat]
  · intro hnotrat
    simp [canDissolveBond, ValidMarriageBond.isRatumEtConsummatum, hnotrat]

/-- c. 1150: In a doubtful matter, the privilege of the faith enjoys the favor
of the law. -/
theorem privilege_of_faith_enjoys_favor_of_law :
    resolvePrivilegeDoubt true = .favorOfTheFaith ∧
    resolvePrivilegeDoubt false = .favorOfMarriage := by
  decide

/-! ## 2. Separation with the Bond Remaining (cc. 1151–1155) -/

/-- Factual record for evaluating a spouse's canonical right to permanent
separation on the ground of adultery (c. 1152 §§1–3). -/
structure AdulterySeparationCase where
  otherCommittedAdultery : Bool
  innocentConsented : Bool := false
  innocentGaveCause : Bool := false
  innocentAlsoCommittedAdultery : Bool := false
  expresslyCondoned : Bool := false
  /-- c. 1152 §2: Voluntarily had marital relations with conjugal affection after
  learning of the adultery. -/
  spontaneousMaritalRelationsAfterDiscovery : Bool := false
  /-- c. 1152 §2: Months of continued conjugal cohabitation after discovery. -/
  monthsCohabitedSinceDiscovery : Nat := 0
  /-- c. 1152 §2: Whether recourse was made to ecclesiastical or civil authority. -/
  madeEcclesiasticalOrCivilRecourse : Bool := false
  deriving DecidableEq, Repr, BEq

/-- c. 1152 §2: Tacit condonation exists if the innocent spouse voluntarily had
marital relations with conjugal affection after discovery, OR is presumed if the
spouse maintained conjugal living for **6 months** without recourse to
ecclesiastical or civil authority. -/
def isTacitlyCondoned (c : AdulterySeparationCase) : Bool :=
  c.spontaneousMaritalRelationsAfterDiscovery ||
  (decide (c.monthsCohabitedSinceDiscovery ≥ 6) && !c.madeEcclesiasticalOrCivilRecourse)

/-- c. 1152 §§1–2: Permanent right to sever conjugal living for adultery (while
the marriage bond remains intact, c. 1151). -/
def hasRightToSeparateForAdultery (c : AdulterySeparationCase) : Bool :=
  c.otherCommittedAdultery &&
  !c.innocentConsented &&
  !c.innocentGaveCause &&
  !c.innocentAlsoCommittedAdultery &&
  !c.expresslyCondoned &&
  !isTacitlyCondoned c

/-- c. 1152 §3: After voluntary separation for adultery, the innocent spouse must
bring a case for separation to competent ecclesiastical authority within 6 months. -/
def timelySeparationPetitionFiled (monthsSinceVoluntarySeparation : Nat) : Bool :=
  decide (monthsSinceVoluntarySeparation ≤ 6)

/-- Factual record for evaluating separation due to grave mental or physical
danger or unduly difficult common life (c. 1153 §§1–2). -/
structure DangerSeparationCase where
  causesGraveMentalOrPhysicalDanger : Bool
  makesCommonLifeTooDifficult : Bool := false
  hasLocalOrdinaryDecree : Bool := false
  /-- c. 1153 §1: Danger in delay permits immediate departure on own authority. -/
  dangerInDelay : Bool := false
  /-- c. 1153 §2: Whether the cause for separation has ceased. -/
  causeHasCeased : Bool := false
  /-- c. 1153 §2: Whether ecclesiastical authority has established otherwise. -/
  ecclesiasticalAuthorityEstablishedOtherwise : Bool := false
  deriving DecidableEq, Repr, BEq

/-- c. 1153 §1: Existence of an active legitimate cause for separation due to
grave danger or unduly difficult common life. -/
def hasLegitimateDangerCause (c : DangerSeparationCase) : Bool :=
  !c.causeHasCeased &&
  (c.causesGraveMentalOrPhysicalDanger || c.makesCommonLifeTooDifficult)

/-- c. 1153 §1: Legitimate departure by decree of the local ordinary, or on the
spouse's own authority if there is danger in delay. -/
def mayDepartForDanger (c : DangerSeparationCase) : Bool :=
  hasLegitimateDangerCause c && (c.hasLocalOrdinaryDecree || c.dangerInDelay)

/-- c. 1153 §2: When the cause for separation ceases, conjugal living must be
restored unless ecclesiastical authority has established otherwise. -/
def mustRestoreConjugalLiving (c : DangerSeparationCase) : Bool :=
  c.causeHasCeased && !c.ecclesiasticalAuthorityEstablishedOtherwise

/-- Structured outcome of separation evaluation (cc. 1151–1155), recording that
the matrimonial bond itself ALWAYS remains intact (`bondRemainsIntact = true`). -/
structure SeparationEvaluation where
  maySeparate : Bool
  bondRemainsIntact : Bool
  mustRestoreIfCauseCeased : Bool
  deriving DecidableEq, Repr, BEq

/-- Evaluates a c. 1152 adultery separation case (bond always remains intact). -/
def evaluateAdulterySeparation (c : AdulterySeparationCase) : SeparationEvaluation :=
  { maySeparate := hasRightToSeparateForAdultery c
    bondRemainsIntact := true
    mustRestoreIfCauseCeased := false }

/-- Evaluates a c. 1153 danger separation case (bond always remains intact). -/
def evaluateDangerSeparation (c : DangerSeparationCase) : SeparationEvaluation :=
  { maySeparate := mayDepartForDanger c
    bondRemainsIntact := true
    mustRestoreIfCauseCeased := mustRestoreConjugalLiving c }

/-! ### 2.1 Machine-Checked Theorems on Separation (cc. 1151–1155) -/

/-- c. 1151: Separation under c. 1152 or c. 1153 NEVER dissolves the marriage bond. -/
theorem separation_preserves_marriage_bond
    (ca : AdulterySeparationCase) (cd : DangerSeparationCase) :
    (evaluateAdulterySeparation ca).bondRemainsIntact = true ∧
    (evaluateDangerSeparation cd).bondRemainsIntact = true :=
  ⟨rfl, rfl⟩

/-- c. 1152 §2: Maintaining conjugal cohabitation for 6 or more months after
discovering adultery without ecclesiastical or civil recourse establishes presumed
tacit condonation and extinguishes the right to separate for adultery. -/
theorem tacit_condonation_after_six_months_bars_separation
    (c : AdulterySeparationCase)
    (hmonths : c.monthsCohabitedSinceDiscovery ≥ 6)
    (hnoRecourse : c.madeEcclesiasticalOrCivilRecourse = false) :
    isTacitlyCondoned c = true ∧
    hasRightToSeparateForAdultery c = false := by
  have htac : isTacitlyCondoned c = true := by
    simp [isTacitlyCondoned, hmonths, hnoRecourse]
  exact ⟨htac, by simp [hasRightToSeparateForAdultery, htac]⟩

/-- c. 1152 §2: Making ecclesiastical or civil recourse prevents the 6-month
presumption of tacit condonation (absent spontaneous marital relations). -/
theorem recourse_prevents_six_month_tacit_condonation
    (c : AdulterySeparationCase)
    (hnoRel : c.spontaneousMaritalRelationsAfterDiscovery = false)
    (hrec : c.madeEcclesiasticalOrCivilRecourse = true) :
    isTacitlyCondoned c = false := by
  simp [isTacitlyCondoned, hnoRel, hrec]

/-- c. 1152 §1: Consenting to adultery, giving cause for it, committing reciprocal
adultery, or expressly condoning it bars the right to separate. -/
theorem adultery_separation_bars (c : AdulterySeparationCase)
    (hbar : c.innocentConsented = true ∨ c.innocentGaveCause = true ∨
            c.innocentAlsoCommittedAdultery = true ∨ c.expresslyCondoned = true) :
    hasRightToSeparateForAdultery c = false := by
  unfold hasRightToSeparateForAdultery
  rcases hbar with h | h | h | h
  · simp [h]
  · simp [h]
  · simp [h]
  · simp [h]

/-- c. 1153 §1: When grave mental or physical danger is present and there is
danger in delay, a spouse may depart immediately on their own authority even
without a prior decree of the local ordinary. -/
theorem danger_in_delay_permits_immediate_departure_without_decree
    (c : DangerSeparationCase)
    (hdanger : c.causesGraveMentalOrPhysicalDanger = true)
    (hdelay : c.dangerInDelay = true)
    (hactive : c.causeHasCeased = false) :
    mayDepartForDanger { c with hasLocalOrdinaryDecree := false } = true := by
  simp [mayDepartForDanger, hasLegitimateDangerCause, hdanger, hdelay, hactive]

/-- c. 1153 §2: Once the danger/cause for separation ceases, departure is no longer
justified and conjugal living must be restored unless ecclesiastical authority has
established otherwise. -/
theorem danger_ceased_requires_restoration
    (c : DangerSeparationCase)
    (hceased : c.causeHasCeased = true)
    (hnoOther : c.ecclesiasticalAuthorityEstablishedOtherwise = false) :
    mayDepartForDanger c = false ∧
    mustRestoreConjugalLiving c = true := by
  simp [mayDepartForDanger, hasLegitimateDangerCause, mustRestoreConjugalLiving,
    hceased, hnoOther]

/-! ## 3. Simple Convalidation & Radical Sanation (*Sanatio in Radice*, cc. 1156–1165) -/

/-- Cause of the original marriage's nullity for simple convalidation (cc. 1156–1160). -/
inductive SimpleConvalidationNullity where
  /-- cc. 1156–1158: Diriment impediment (`isPublic = true` if provable in external
  forum; `impedimentCeasedOrDispensed = true` if ceased or validly dispensed). -/
  | dirimentImpediment (isPublic : Bool) (impedimentCeasedOrDispensed : Bool)
  /-- c. 1159: Defect of consent (`isProvable = true` if provable in external forum). -/
  | defectOfConsent (isProvable : Bool)
  /-- c. 1160: Defect of canonical form. -/
  | defectOfForm
  deriving DecidableEq, Repr, BEq

/-- Manner in which matrimonial consent is renewed for simple convalidation
(cc. 1157–1160). -/
inductive ConsentRenewalMode where
  /-- No renewal of consent. -/
  | none
  /-- Private and secret renewal by one party (cc. 1158 §2, 1159 §2). -/
  | privateOneParty
  /-- Private and secret renewal by both parties (c. 1158 §2 when both know occult impediment). -/
  | privateBothParties
  /-- Renewal in canonical form (cc. 1158 §1, 1159 §3, 1160). -/
  | canonicalForm
  deriving DecidableEq, Repr, BEq

/-- Record of an attempted simple convalidation (cc. 1156–1160). -/
structure SimpleConvalidationCase where
  nullity : SimpleConvalidationNullity
  renewalMode : ConsentRenewalMode
  /-- c. 1157: Renewal must be a new act of the will concerning a marriage known
  or thought to be null from the beginning. -/
  isNewActOfWill : Bool := true
  /-- cc. 1156 §1, 1158 §2, 1159 §1: Consent of the other party perseveres. -/
  otherPartyConsentPerseveres : Bool := true
  /-- c. 1158 §2: Whether both parties are aware of an occult impediment. -/
  bothAwareOfOccultImpediment : Bool := false
  deriving DecidableEq, Repr, BEq

/-- Decidable validity evaluator for simple convalidation under cc. 1156–1160. -/
def evaluateSimpleConvalidation (sc : SimpleConvalidationCase) : Validity :=
  if !sc.isNewActOfWill || !sc.otherPartyConsentPerseveres then
    .invalid
  else
    match sc.nullity with
    | .dirimentImpediment isPublic ceasedOrDispensed =>
      if !ceasedOrDispensed then
        .invalid
      else if isPublic then
        -- c. 1158 §1: Public impediment requires renewal by both in canonical form.
        match sc.renewalMode with
        | .canonicalForm => .valid
        | _ => .invalid
      else
        -- c. 1158 §2: Occult/unprovable impediment allows private secret renewal
        -- by the party conscious of it (or both if both know).
        match sc.renewalMode with
        | .none => .invalid
        | .privateOneParty => if sc.bothAwareOfOccultImpediment then .invalid else .valid
        | .privateBothParties => .valid
        | .canonicalForm => .valid
    | .defectOfConsent isProvable =>
      if isProvable then
        -- c. 1159 §3: Provable defect of consent requires canonical form.
        match sc.renewalMode with
        | .canonicalForm => .valid
        | _ => .invalid
      else
        -- c. 1159 §2: Unprovable defect allows private secret consent by the
        -- party who had not consented, provided the other's consent persists.
        match sc.renewalMode with
        | .none => .invalid
        | .privateOneParty => .valid
        | .privateBothParties => .valid
        | .canonicalForm => .valid
    | .defectOfForm =>
      -- c. 1160: Marriage null for defect of form must be contracted anew in canonical form.
      match sc.renewalMode with
      | .canonicalForm => .valid
      | _ => .invalid

/-- Impediment classification for radical sanation (*sanatio in radice*, cc. 1163, 1165). -/
inductive SanationImpedimentKind where
  /-- No impediment (e.g., defect of canonical form only). -/
  | none
  /-- Merely ecclesiastical impediment NOT reserved to the Apostolic See under c. 1078 §2. -/
  | ecclesiasticalUnreserved
  /-- Merely ecclesiastical impediment reserved to the Apostolic See under c. 1078 §2
  (sacred orders, public perpetual vow in pontifical-right institute, or crime). -/
  | ecclesiasticalReservedToApostolicSee
  /-- Impediment of natural law or divine positive law.
  `hasCeased = false`: still exists (never sanable by ANY authority, c. 1163 §2).
  `hasCeased = true`: has already ceased (*quod iam cessavit*): sanable ONLY by
  the Apostolic See, NEVER by the Diocesan Bishop (c. 1165 §§1–2). -/
  | divineOrNatural (hasCeased : Bool)
  deriving DecidableEq, Repr, BEq

/-- Natural consent status for radical sanation (cc. 1162 §§1–2, 1163 §1). -/
inductive SanationConsentHistory where
  /-- Naturally sufficient consent was given at celebration and perseveres in both
  parties (c. 1161 §2, c. 1163 §1: retroactive to celebration). -/
  | givenAtCelebrationAndPerseveres
  /-- Consent was lacking at celebration, given at a later moment, and perseveres
  (c. 1162 §2: sanation takes effect from the moment consent was given). -/
  | givenLaterAndPerseveres
  /-- Consent was lacking from the beginning and never subsequently given, or was
  revoked by either party (c. 1162 §1: radical sanation is IMPOSSIBLE). -/
  | lackingOrRevoked
  deriving DecidableEq, Repr, BEq

/-- Retroactivity anchor of a validly granted radical sanation (cc. 1161 §2, 1162 §2). -/
inductive SanationRetroactivity where
  /-- c. 1161 §2: Canonical effects retroactive to the moment of celebration. -/
  | retroactiveToCelebration
  /-- c. 1162 §2: Sanation granted from the moment consent was subsequently given. -/
  | retroactiveToConsentGiven
  deriving DecidableEq, Repr, BEq

/-- Record of an attempted radical sanation (*sanatio in radice*, cc. 1161–1165). -/
structure RadicalSanationCase where
  authority : AuthorityLevel
  impediment : SanationImpedimentKind
  consentHistory : SanationConsentHistory
  /-- c. 1161 §3: Probable that the parties wish to persevere in conjugal life
  (liceity requirement). -/
  probablePerseveranceInConjugalLife : Bool := true
  /-- c. 1165 §2: Mixed marriage c. 1125 conditions. -/
  isMixedMarriage : Bool := false
  canon1125ConditionsFulfilled : Bool := true
  /-- c. 1161 §1: Included explicitly to prove radical sanation succeeds WITHOUT
  renewal of consent. -/
  renewalOfConsentGiven : Bool := false
  deriving DecidableEq, Repr, BEq

/-- Evaluation result of a radical sanation (*sanatio in radice*, cc. 1161–1165). -/
structure RadicalSanationResult where
  outcome : ActOutcome
  retroactivity : Option SanationRetroactivity
  deriving DecidableEq, Repr, BEq

/-- Competence predicate for radical sanation under c. 1165 §§1–2:
- **Apostolic See** (c. 1165 §1): competent for any sanable impediment, including
  c. 1078 §2 reserved impediments and ceased natural/divine-law impediments
  (still barred by c. 1163 §2 if a natural/divine impediment has NOT ceased!).
- **Diocesan Bishop** (c. 1165 §2): competent ONLY for no impediment or an
  unreserved ecclesiastical impediment; explicitly barred from c. 1078 §2 reserved
  impediments AND from natural/divine-law impediments even after they have ceased
  (*quod iam cessavit*, c. 1165 §2).
- Lower authorities (`localOrdinary` without episcopal office, `pastor`, etc.):
  lack ordinary power to grant radical sanation. -/
def hasSanationCompetence (auth : AuthorityLevel) (imp : SanationImpedimentKind) : Bool :=
  match imp with
  | .divineOrNatural false =>
    -- c. 1163 §2: NEVER sanable while a natural or divine-law impediment still exists!
    false
  | .divineOrNatural true =>
    -- c. 1165 §§1–2: Once ceased (*quod iam cessavit*), reserved strictly to Apostolic See.
    decide (auth = .apostolicSee)
  | .ecclesiasticalReservedToApostolicSee =>
    -- c. 1165 §§1–2: Reserved to Apostolic See (c. 1078 §2).
    decide (auth = .apostolicSee)
  | .none =>
    -- c. 1165 §§1–2: Apostolic See or Diocesan Bishop.
    decide (auth = .apostolicSee || auth = .diocesanBishop)
  | .ecclesiasticalUnreserved =>
    -- c. 1165 §§1–2: Apostolic See or Diocesan Bishop.
    decide (auth = .apostolicSee || auth = .diocesanBishop)

/-- Decidable evaluator for radical sanation (*sanatio in radice*, cc. 1161–1165). -/
def evaluateRadicalSanation (rs : RadicalSanationCase) : RadicalSanationResult :=
  match rs.consentHistory with
  | .lackingOrRevoked =>
    -- c. 1162 §1 & c. 1163 §1: Impossible without persevering natural consent.
    { outcome := ActOutcome.invalidIllicit, retroactivity := none }
  | .givenAtCelebrationAndPerseveres =>
    if hasSanationCompetence rs.authority rs.impediment then
      let licit :=
        rs.probablePerseveranceInConjugalLife &&
        (!rs.isMixedMarriage || rs.canon1125ConditionsFulfilled)
      { outcome := ⟨.valid, if licit then .licit else .illicit⟩
        retroactivity := some .retroactiveToCelebration }
    else
      { outcome := ActOutcome.invalidIllicit, retroactivity := none }
  | .givenLaterAndPerseveres =>
    if hasSanationCompetence rs.authority rs.impediment then
      let licit :=
        rs.probablePerseveranceInConjugalLife &&
        (!rs.isMixedMarriage || rs.canon1125ConditionsFulfilled)
      { outcome := ⟨.valid, if licit then .licit else .illicit⟩
        retroactivity := some .retroactiveToConsentGiven }
    else
      { outcome := ActOutcome.invalidIllicit, retroactivity := none }

/-! ### 3.1 Machine-Checked Theorems on Convalidation & Radical Sanation (cc. 1156–1165) -/

/-- cc. 1156–1160: Simple convalidation ALWAYS requires renewal of consent
(`renewalMode = .none` is never valid). -/
theorem simple_convalidation_requires_consent_renewal (sc : SimpleConvalidationCase)
    (hnone : sc.renewalMode = .none) :
    evaluateSimpleConvalidation sc = .invalid := by
  unfold evaluateSimpleConvalidation
  cases hnull : sc.nullity with
  | dirimentImpediment pub ceased =>
    cases pub <;> cases ceased <;> simp [hnone]
  | defectOfConsent prov =>
    cases prov <;> simp [hnone]
  | defectOfForm =>
    simp [hnone]

/-- c. 1156 §1: Simple convalidation of a diriment impediment is impossible unless
the impediment has ceased or been validly dispensed. -/
theorem simple_convalidation_requires_impediment_ceased_or_dispensed
    (sc : SimpleConvalidationCase) (isPub : Bool)
    (hnull : sc.nullity = .dirimentImpediment isPub false) :
    evaluateSimpleConvalidation sc = .invalid := by
  unfold evaluateSimpleConvalidation
  simp [hnull]

/-- c. 1158 §1 & c. 1160: Simple convalidation of a public diriment impediment or
a defect of canonical form strictly requires renewal in canonical form. -/
theorem simple_convalidation_public_or_form_requires_canonical_form
    (sc : SimpleConvalidationCase)
    (hmode : sc.renewalMode ≠ .canonicalForm) :
    (∀ ceased, sc.nullity = .dirimentImpediment true ceased →
      evaluateSimpleConvalidation sc = .invalid) ∧
    (sc.nullity = .defectOfForm → evaluateSimpleConvalidation sc = .invalid) := by
  constructor
  · intro ceased hnull
    unfold evaluateSimpleConvalidation
    cases hrm : sc.renewalMode <;> simp_all
  · intro hnull
    unfold evaluateSimpleConvalidation
    cases hrm : sc.renewalMode <;> simp_all

/-- c. 1158 §2: An occult (unprovable) diriment impediment known to one party
validly convalidates via private secret renewal by that party once the impediment
has ceased or been dispensed. -/
theorem simple_convalidation_occult_allows_private_one_party :
    evaluateSimpleConvalidation {
      nullity := .dirimentImpediment false true
      renewalMode := .privateOneParty
      isNewActOfWill := true
      otherPartyConsentPerseveres := true
      bothAwareOfOccultImpediment := false
    } = .valid := by
  decide

/-- c. 1161 §1: Radical sanation (*sanatio in radice*) operates WITHOUT renewal of
consent — toggling `renewalOfConsentGiven` has zero effect on the evaluation. -/
theorem sanatio_in_radice_independent_of_consent_renewal
    (rs : RadicalSanationCase) (r : Bool) :
    evaluateRadicalSanation { rs with renewalOfConsentGiven := r } =
      evaluateRadicalSanation rs := by
  rfl

/-- c. 1162 §1 & c. 1163 §1: Radical sanation is IMPOSSIBLE if natural matrimonial
consent was lacking ab initio (and never later given) or revoked by either party,
regardless of authority (even the Apostolic See). -/
theorem sanatio_in_radice_impossible_without_persevering_consent
    (rs : RadicalSanationCase)
    (hlack : rs.consentHistory = .lackingOrRevoked) :
    (evaluateRadicalSanation rs).outcome = ActOutcome.invalidIllicit ∧
    (evaluateRadicalSanation rs).retroactivity = none := by
  simp [evaluateRadicalSanation, hlack]

/-- c. 1163 §2: Radical sanation is NEVER possible while an impediment of natural
law or divine positive law still persists — not even by the Apostolic See. -/
theorem sanatio_in_radice_impossible_while_divine_impediment_persists
    (rs : RadicalSanationCase)
    (hdiv : rs.impediment = .divineOrNatural false) :
    (evaluateRadicalSanation rs).outcome = ActOutcome.invalidIllicit ∧
    (evaluateRadicalSanation rs).retroactivity = none := by
  unfold evaluateRadicalSanation
  cases rs.consentHistory <;> simp [hdiv, hasSanationCompetence]

/-- c. 1165 §§1–2 (*quod iam cessavit*): A Diocesan Bishop CANNOT grant radical
sanation when an impediment is reserved to the Apostolic See (c. 1078 §2) OR when
it concerns a natural/divine-law impediment even AFTER it has ceased; the
Apostolic See CAN grant radical sanation in both cases (with persevering consent). -/
theorem sanatio_in_radice_diocesanBishop_vs_apostolicSee_boundary
    (rs : RadicalSanationCase)
    (hcons : rs.consentHistory = .givenAtCelebrationAndPerseveres) :
    (evaluateRadicalSanation { rs with
        authority := .diocesanBishop,
        impediment := .ecclesiasticalReservedToApostolicSee }).outcome.validity = .invalid ∧
    (evaluateRadicalSanation { rs with
        authority := .diocesanBishop,
        impediment := .divineOrNatural true }).outcome.validity = .invalid ∧
    (evaluateRadicalSanation { rs with
        authority := .apostolicSee,
        impediment := .ecclesiasticalReservedToApostolicSee }).outcome.validity = .valid ∧
    (evaluateRadicalSanation { rs with
        authority := .apostolicSee,
        impediment := .divineOrNatural true }).outcome.validity = .valid ∧
    (evaluateRadicalSanation { rs with
        authority := .apostolicSee,
        impediment := .divineOrNatural true }).retroactivity = some .retroactiveToCelebration := by
  simp [evaluateRadicalSanation, hcons, hasSanationCompetence, ActOutcome.invalidIllicit]

/-- c. 1165 §2: Authorities below the Diocesan Bishop (including a mere Local
Ordinary such as a Vicar General, a pastor, or a priest) lack ordinary competence
to grant radical sanation. -/
theorem sanatio_in_radice_below_diocesanBishop_incompetent
    (auth : AuthorityLevel) (imp : SanationImpedimentKind)
    (hlow : auth.rank < AuthorityLevel.diocesanBishop.rank) :
    hasSanationCompetence auth imp = false := by
  cases auth <;> cases imp <;> simp [AuthorityLevel.rank, hasSanationCompetence] at hlow ⊢
  all_goals rename_i b; cases b <;> rfl

/-- cc. 1161 §2, 1162 §2, 1165 §2: Diocesan Bishop validly grants radical sanation
for an unreserved ecclesiastical impediment or defect of form without consent
renewal, retroactive to celebration (c. 1161 §2) or to the later moment when
consent was given (c. 1162 §2). -/
theorem sanatio_in_radice_diocesanBishop_retroactivity :
    evaluateRadicalSanation {
      authority := .diocesanBishop
      impediment := .none
      consentHistory := .givenAtCelebrationAndPerseveres
      renewalOfConsentGiven := false
    } = { outcome := ActOutcome.validLicit, retroactivity := some .retroactiveToCelebration } ∧
    evaluateRadicalSanation {
      authority := .diocesanBishop
      impediment := .ecclesiasticalUnreserved
      consentHistory := .givenLaterAndPerseveres
      renewalOfConsentGiven := false
    } = { outcome := ActOutcome.validLicit, retroactivity := some .retroactiveToConsentGiven } := by
  decide

/-! ## 4. Sacramental Sponsors, Mass Offerings & Indulgences
    (cc. 872–874, 892–893, 945–958, 992–997) -/

/-! ### 4.1 Baptism & Confirmation Sponsors (cc. 872–874, 892–893) -/

/-- Sacrament for which a sponsor is being evaluated (cc. 874, 893). -/
inductive SponsorSacrament where
  | baptism
  | confirmation
  deriving DecidableEq, Repr, BEq

/-- Canonical eligibility outcome for a sponsor candidate (cc. 874 §§1–2, 893 §1). -/
inductive SponsorRoleOutcome where
  /-- Eligible to act as a canonical Catholic sponsor / godparent (c. 874 §1, c. 893 §1). -/
  | eligibleSponsor
  /-- c. 874 §2: Baptized non-Catholic may participate ONLY as a Christian witness
  of Baptism together with a Catholic sponsor. -/
  | christianWitnessOnly
  /-- Ineligible to serve as sponsor or witness. -/
  | ineligible
  deriving DecidableEq, Repr, BEq

/-- Candidate record for Baptism or Confirmation sponsorship (cc. 874, 893). -/
structure SponsorCandidate where
  person : Person
  sacrament : SponsorSacrament
  /-- c. 874 §1 n. 1°: Designated with aptitude and intention to fulfill the office. -/
  isDesignatedWithAptitudeAndIntention : Bool := true
  /-- c. 874 §1 n. 2°: Age exception granted by Diocesan Bishop, pastor, or minister. -/
  hasAgeException : Bool := false
  /-- c. 874 §1 n. 3°: Confirmed Catholic who has received Most Holy Eucharist
  and leads a life of faith in keeping with the function. -/
  isConfirmed : Bool := true
  hasReceivedEucharist : Bool := true
  leadsLifeOfFaith : Bool := true
  /-- c. 874 §1 n. 4°: Bound by a canonically imposed or declared penalty. -/
  boundByImposedOrDeclaredPenalty : Bool := false
  /-- c. 874 §1 n. 5°: Father or mother of the recipient. -/
  isParentOfRecipient : Bool := false
  /-- c. 874 §2: Serving alongside a Catholic sponsor (required for Christian witness). -/
  alongsideCatholicSponsor : Bool := false
  deriving DecidableEq, Repr, BEq

/-- Decidable sponsor eligibility evaluator under cc. 874 §§1–2 and 893 §1. -/
def evaluateSponsor (c : SponsorCandidate) : SponsorRoleOutcome :=
  if c.isDesignatedWithAptitudeAndIntention &&
     (decide (c.person.age ≥ 16) || c.hasAgeException) &&
     c.person.isCatholic &&
     c.isConfirmed &&
     c.hasReceivedEucharist &&
     c.leadsLifeOfFaith &&
     !c.boundByImposedOrDeclaredPenalty &&
     !c.isParentOfRecipient then
    .eligibleSponsor
  else if c.sacrament = .baptism &&
          !c.person.isCatholic &&
          c.person.isBaptized &&
          c.alongsideCatholicSponsor &&
          !c.isParentOfRecipient then
    .christianWitnessOnly
  else
    .ineligible

/-- c. 874 §1 n. 5° & c. 893 §1: The father or mother of the recipient can NEVER
serve as sponsor (or Christian witness). -/
theorem parent_never_eligible_sponsor (c : SponsorCandidate)
    (hpar : c.isParentOfRecipient = true) :
    evaluateSponsor c = .ineligible := by
  simp [evaluateSponsor, hpar]

/-- c. 874 §1 n. 2° & c. 893 §1: A person under 16 without an authorized age
exception cannot serve as a Catholic sponsor. -/
theorem under_sixteen_without_exception_not_sponsor (c : SponsorCandidate)
    (hage : c.person.age < 16) (hnoExc : c.hasAgeException = false) :
    evaluateSponsor c ≠ .eligibleSponsor := by
  have hnotge : ¬ (c.person.age ≥ 16) := Nat.not_le.mpr hage
  unfold evaluateSponsor
  simp only [hnotge, decide_false, hnoExc, Bool.or_self, Bool.and_false, Bool.false_and,
    Bool.false_eq_true, ↓reduceIte]
  split <;> decide

/-- c. 874 §1 n. 4° & c. 893 §1: A person bound by a canonically imposed or
declared penalty cannot serve as a Catholic sponsor. -/
theorem penalized_person_not_sponsor (c : SponsorCandidate)
    (hpen : c.boundByImposedOrDeclaredPenalty = true) :
    evaluateSponsor c ≠ .eligibleSponsor := by
  unfold evaluateSponsor
  simp only [hpen, Bool.not_true, Bool.and_false, Bool.false_and,
    Bool.false_eq_true, ↓reduceIte]
  split <;> decide

/-- c. 874 §2: A baptized non-Catholic can NEVER be a Catholic sponsor; at
Baptism (not parent) they may act ONLY as a Christian witness alongside a Catholic
sponsor, and are ineligible without a Catholic sponsor or at Confirmation. -/
theorem baptized_non_catholic_witness_only_rule (c : SponsorCandidate)
    (hnc : c.person.isCatholic = false) (hbap : c.person.isBaptized = true)
    (hnotPar : c.isParentOfRecipient = false) :
    evaluateSponsor c ≠ .eligibleSponsor ∧
    (c.sacrament = .baptism → c.alongsideCatholicSponsor = true →
      evaluateSponsor c = .christianWitnessOnly) ∧
    (c.alongsideCatholicSponsor = false → evaluateSponsor c = .ineligible) ∧
    (c.sacrament = .confirmation → evaluateSponsor c = .ineligible) := by
  refine ⟨?_, ?_, ?_, ?_⟩
  · unfold evaluateSponsor
    simp only [hnc, Bool.and_false, Bool.false_and, Bool.false_eq_true, ↓reduceIte]
    split <;> decide
  · intro hs ha
    simp [evaluateSponsor, hnc, hbap, hnotPar, hs, ha]
  · intro hna
    simp [evaluateSponsor, hnc, hna]
  · intro hs
    simp [evaluateSponsor, hnc, hs]

/-- c. 874 §§1–2: An unbaptized person is ALWAYS ineligible as either sponsor or
Christian witness. -/
theorem unbaptized_always_ineligible_sponsor (c : SponsorCandidate)
    (hunbap : c.person.isBaptized = false) :
    evaluateSponsor c = .ineligible := by
  have hnc : c.person.isCatholic = false := by
    cases h : c.person.isCatholic with
    | false => rfl
    | true =>
      have hb := BaptismStatus.isCatholic_implies_isBaptized c.person.baptism h
      simp [Person.isBaptized] at hunbap
      rw [hb] at hunbap
      cases hunbap
  simp [evaluateSponsor, hnc, hunbap]

/-! ### 4.2 Mass Offerings / Stipends (cc. 945–958) -/

/-- Liturgical day type governing Mass stipend retention (c. 951 §1). -/
inductive LiturgicalDayKind where
  | ordinaryDay
  | christmasDay
  deriving DecidableEq, Repr, BEq

/-- Record of a priest's Mass offerings and applications on a single day
(cc. 948, 951). -/
structure MassOfferingDayRecord where
  day : LiturgicalDayKind := .ordinaryDay
  /-- Number of separate Mass offerings accepted (c. 948). -/
  separateOfferingsAccepted : Nat
  /-- Number of separate Masses applied (c. 948). -/
  separateMassesApplied : Nat
  /-- Number of offerings retained by the priest for himself on this day (c. 951 §1). -/
  offeringsRetainedByPriest : Nat
  /-- c. 951 §2: Whether an offering was accepted for a second Mass concelebrated
  on the same day. -/
  acceptedOfferingForSecondConcelebratedMass : Bool := false
  deriving DecidableEq, Repr, BEq

/-- c. 948: Separate Masses must be applied for the intentions of those for whom
each individual offering was made and accepted. -/
def satisfiesSeparateMassPerOffering (r : MassOfferingDayRecord) : Bool :=
  decide (r.separateMassesApplied ≥ r.separateOfferingsAccepted)

/-- c. 951 §1: Maximum number of Mass offerings a priest may retain for himself
when celebrating `massesCelebrated` Masses on one day: at most ONE on any day
other than Christmas Day (on Christmas Day, one per celebrated Mass). -/
def maxRetainableOfferings (day : LiturgicalDayKind) (massesCelebrated : Nat) : Nat :=
  match day with
  | .ordinaryDay => min 1 massesCelebrated
  | .christmasDay => massesCelebrated

/-- c. 951 §§1–2: Checks daily Mass offering retention compliance (including the
prohibition of accepting any offering for a second concelebrated Mass, §2). -/
def satisfiesDailyStipendRules (r : MassOfferingDayRecord) : Bool :=
  satisfiesSeparateMassPerOffering r &&
  decide (r.offeringsRetainedByPriest ≤ maxRetainableOfferings r.day r.separateMassesApplied) &&
  !r.acceptedOfferingForSecondConcelebratedMass

/-- c. 953: No one is permitted to accept more offerings for Masses to be applied
by himself than he can satisfy within a year. -/
def permittedToAcceptMassOfferings (offeringsToApply annualCapacity : Nat) : Bool :=
  decide (offeringsToApply ≤ annualCapacity)

/-- c. 956: Mass obligations that have not been discharged within a year
(`monthsUnfulfilled ≥ 12`) must be transferred to the Ordinary. -/
def mustTransferMassObligationsToOrdinary (monthsUnfulfilled : Nat) : Bool :=
  decide (monthsUnfulfilled ≥ 12)

/-- c. 948: Applying fewer separate Masses than separate offerings accepted is
unlawful. -/
theorem separate_mass_required_for_each_offering (r : MassOfferingDayRecord)
    (hlt : r.separateMassesApplied < r.separateOfferingsAccepted) :
    satisfiesSeparateMassPerOffering r = false ∧
    satisfiesDailyStipendRules r = false := by
  have hnotge : ¬ (r.separateMassesApplied ≥ r.separateOfferingsAccepted) := Nat.not_le.mpr hlt
  simp [satisfiesDailyStipendRules, satisfiesSeparateMassPerOffering, hnotge]

/-- c. 951 §1: On any day other than Christmas Day, a priest celebrating multiple
Masses may retain at most ONE offering for himself (retaining 2 or more is always
unlawful). -/
theorem non_christmas_retains_at_most_one_offering
    (r : MassOfferingDayRecord)
    (hord : r.day = .ordinaryDay)
    (hret : r.offeringsRetainedByPriest ≥ 2) :
    maxRetainableOfferings .ordinaryDay r.separateMassesApplied ≤ 1 ∧
    satisfiesDailyStipendRules r = false := by
  have hcap : maxRetainableOfferings .ordinaryDay r.separateMassesApplied ≤ 1 := by
    unfold maxRetainableOfferings
    exact Nat.min_le_left 1 r.separateMassesApplied
  have hnotle : ¬ (r.offeringsRetainedByPriest ≤
      maxRetainableOfferings .ordinaryDay r.separateMassesApplied) := by
    omega
  refine ⟨hcap, ?_⟩
  simp [satisfiesDailyStipendRules, hord, hnotle]

/-- c. 951 §1: Christmas Day exception — a priest celebrating three Masses on
Christmas Day may lawfully retain all three offerings (provided no second Mass is
concelebrated for a stipend). -/
theorem christmas_day_allows_retaining_multiple_offerings :
    satisfiesDailyStipendRules {
      day := .christmasDay
      separateOfferingsAccepted := 3
      separateMassesApplied := 3
      offeringsRetainedByPriest := 3
      acceptedOfferingForSecondConcelebratedMass := false
    } = true := by
  decide

/-- c. 951 §2: Accepting an offering under any title for a second Mass
concelebrated on the same day is always unlawful (even on Christmas Day). -/
theorem concelebrated_second_mass_no_offering (r : MassOfferingDayRecord)
    (hconc : r.acceptedOfferingForSecondConcelebratedMass = true) :
    satisfiesDailyStipendRules r = false := by
  simp [satisfiesDailyStipendRules, hconc]

/-- cc. 953 & 956: Accepting offerings beyond one-year capacity is prohibited, and
obligations unfulfilled after 12 months must be transferred to the Ordinary. -/
theorem mass_offering_one_year_transfer_rules (n cap m : Nat) :
    (n > cap → permittedToAcceptMassOfferings n cap = false) ∧
    (m ≥ 12 → mustTransferMassObligationsToOrdinary m = true) ∧
    (m < 12 → mustTransferMassObligationsToOrdinary m = false) := by
  refine ⟨?_, ?_, ?_⟩
  · intro hgt
    have hnotle : ¬ (n ≤ cap) := Nat.not_le.mpr hgt
    simp [permittedToAcceptMassOfferings, hnotle]
  · intro hge
    simp [mustTransferMassObligationsToOrdinary, hge]
  · intro hlt
    have hnotge : ¬ (m ≥ 12) := Nat.not_le.mpr hlt
    simp [mustTransferMassObligationsToOrdinary, hnotge]

/-! ### 4.3 Indulgences (cc. 992–997) -/

/-- Kind of indulgence under c. 993 (partial or plenary remission of temporal
punishment due to sins whose guilt is already forgiven). -/
inductive IndulgenceKind where
  | partialIndulgence
  | plenaryIndulgence
  deriving DecidableEq, Repr, BEq

/-- Recipient application of an indulgence under c. 994 (for oneself or applied
to the dead by way of suffrage). -/
inductive IndulgenceApplication where
  | forSelf
  | forDeceasedBySuffrage
  deriving DecidableEq, Repr, BEq

/-- Context for gaining an indulgence under cc. 992–997. -/
structure IndulgenceGainContext where
  subject : Person
  kind : IndulgenceKind
  application : IndulgenceApplication := .forSelf
  /-- c. 996 §1: In the state of grace at least at the completion of the prescribed works. -/
  inStateOfGraceAtCompletion : Bool
  /-- c. 996 §2: At least a general / habitual intention of gaining the indulgence. -/
  hasAtLeastGeneralIntention : Bool
  /-- c. 996 §2: Fulfilled the enjoined works in the established time and proper method. -/
  fulfilledPrescribedWorks : Bool
  deriving DecidableEq, Repr, BEq

/-- c. 996 §1: Capacity to gain indulgences — baptized, not excommunicated, and
in the state of grace at least at the completion of the prescribed works. -/
def isCapableOfIndulgences (p : Person) (inStateOfGraceAtCompletion : Bool) : Bool :=
  p.isBaptized && !p.underExcommunication && inStateOfGraceAtCompletion

/-- c. 996 §§1–2: Decidable predicate for gaining an indulgence. -/
def canGainIndulgence (ctx : IndulgenceGainContext) : Bool :=
  isCapableOfIndulgences ctx.subject ctx.inStateOfGraceAtCompletion &&
  ctx.hasAtLeastGeneralIntention &&
  ctx.fulfilledPrescribedWorks

/-- c. 995 §1: Power to bestow indulgences belongs to the supreme authority of
the Church and those to whom it is acknowledged in law or granted by the Roman Pontiff. -/
def canBestowIndulgences
    (auth : AuthorityLevel) (acknowledgedInLawOrPapallyGranted : Bool) : Bool :=
  decide (auth = .apostolicSee) || acknowledgedInLawOrPapallyGranted

/-- c. 995 §2: No authority below the Roman Pontiff can entrust the power of
granting indulgences to others unless expressly granted by the Apostolic See. -/
def canDelegateIndulgencePower
    (auth : AuthorityLevel) (expresslyGrantedByApostolicSee : Bool) : Bool :=
  decide (auth = .apostolicSee) || expresslyGrantedByApostolicSee

/-- c. 996 §1: An unbaptized person, an excommunicated person, or a person not
in the state of grace at the completion of the prescribed works CANNOT gain an
indulgence. -/
theorem indulgence_capacity_requirements (ctx : IndulgenceGainContext) :
    (ctx.subject.isBaptized = false → canGainIndulgence ctx = false) ∧
    (ctx.subject.underExcommunication = true → canGainIndulgence ctx = false) ∧
    (ctx.inStateOfGraceAtCompletion = false → canGainIndulgence ctx = false) := by
  refine ⟨?_, ?_, ?_⟩
  · intro hb; simp [canGainIndulgence, isCapableOfIndulgences, hb]
  · intro he; simp [canGainIndulgence, isCapableOfIndulgences, he]
  · intro hg; simp [canGainIndulgence, isCapableOfIndulgences, hg]

/-- c. 996 §2: Gaining an indulgence requires at least a general/habitual
intention and fulfillment of the prescribed works. -/
theorem indulgence_requires_intention_and_works (ctx : IndulgenceGainContext) :
    (ctx.hasAtLeastGeneralIntention = false → canGainIndulgence ctx = false) ∧
    (ctx.fulfilledPrescribedWorks = false → canGainIndulgence ctx = false) := by
  refine ⟨?_, ?_⟩
  · intro hi; simp [canGainIndulgence, hi]
  · intro hw; simp [canGainIndulgence, hw]

/-- c. 994 & c. 996: A baptized, non-excommunicated member of the faithful in the
state of grace with at least general intention who completes the prescribed works
gains either a partial or plenary indulgence, applicable either for oneself or for
the deceased by way of suffrage. -/
theorem indulgence_gained_for_self_or_deceased
    (p : Person) (k : IndulgenceKind) (app : IndulgenceApplication)
    (hb : p.isBaptized = true) (hnoEx : p.underExcommunication = false) :
    canGainIndulgence {
      subject := p
      kind := k
      application := app
      inStateOfGraceAtCompletion := true
      hasAtLeastGeneralIntention := true
      fulfilledPrescribedWorks := true
    } = true := by
  simp [canGainIndulgence, isCapableOfIndulgences, hb, hnoEx]

/-- c. 995 §2: No authority below the Roman Pontiff can entrust the power of
granting indulgences to others without an express grant from the Apostolic See. -/
theorem indulgence_delegation_requires_apostolic_see_grant
    (auth : AuthorityLevel) (hne : auth ≠ .apostolicSee) :
    canDelegateIndulgencePower auth false = false ∧
    canDelegateIndulgencePower .apostolicSee false = true := by
  simp [canDelegateIndulgencePower, hne]

end CanonLaw.MarriageRemedies
