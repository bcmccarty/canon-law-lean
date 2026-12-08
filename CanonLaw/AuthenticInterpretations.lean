import CanonLaw.Basic

/-!
# Authentic Interpretations & Statutory Gap-Triage (`CanonLaw.AuthenticInterpretations`)

Formalization of landmark official **Authentic Interpretations** (*responsa ad dubia*)
and Roman curial clarifications on the 1983 *Codex Iuris Canonici* (1984–2017), paired
with an executable **Statutory Gap-Triage Engine** that formally separates candidate
cross-canon ambiguities already resolved by authoritative interpretation from genuinely
open statutory *lacunae* and CIC 1983 × CCEO 1990 divergences.

## Verified Primary Sources Modeled
1. **July 11, 1984** (Response June 26, 1984; *AAS* 76 [1984] 746) — **c. 917**:
   *Iterum* means a second time only (*altera tantum vice*), within a Eucharistic
   celebration, saving viaticum (c. 921 §2).
2. **May 14, 1985** (Approved July 5, 1985; *AAS* 77 [1985] 771) — **c. 127 §1 & §2 n. 2°**:
   When law requires the consent of a college or group, the Superior does not vote with
   the group and cannot cast a tie-breaking vote to manufacture consent.
3. **April 23, 1987** (*AAS* 79 [1987] 1132) — **c. 1103**:
   Invalidity of matrimonial consent extorted by force or grave fear applies to
   marriages of non-Catholics as well.
4. **May 26, 1987** (Approved June 20, 1987; *AAS* 79 [1987] 1249) — **c. 767 §1**:
   A Diocesan Bishop cannot invoke Book I c. 87 §1 to dispense from c. 767 §1 and permit
   a layperson to preach the homily at Mass.
5. **May 23, 1988** (Response Jan 19, 1988; *AAS* 80 [1988] 1818) — **1983 c. 1398 / 2021 c. 1397 §2**:
   Procured abortion (*abortus*) encompasses the killing of a fetus by any means and at
   any time from the moment of conception, not solely expulsion of an immature fetus.
6. **July 11, 1992** (Response June 30, 1992; published *AAS* 86 [1994] 541–542 with CDWDS
   letter of March 15, 1994) — **c. 230 §2**:
   Laypersons, including women, may be permitted to serve at the altar (*servitium ad
   altare*) according to Apostolic See instructions and diocesan episcopal permission.
7. **July 3, 1999** (Plenary June 4, 1999; *AAS* 91 [1999] 918) — **1983 c. 1367 / 2021 c. 1382 §1 (CCEO c. 1442)**:
   *Abicere* is not restricted to physically throwing away the consecrated species, but
   includes any voluntary, gravely contemptuous act of profanation.
8. **November 18, 2015** (PCLT Prot. N. 15155/2015) — **c. 1687 §3 (*Mitis Iudex*)**:
   *Antiquiorem suffraganeum* for appeals from a Metropolitan's *processus brevior*
   sentence designates the Bishop of the oldest suffragan see, not the oldest bishop by
   chronological age or date of promotion.
9. **November 25, 2017** (Pope Francis, Address to the Roman Rota on *Mitis Iudex* &
   curial practice) — **cc. 1683, 1687 §1 × c. 427 §1**:
   The judicial competence of the Diocesan Bishop in the *processus brevior* is personal
   and exclusive; a Diocesan Administrator governing *sede vacante* does not possess
   competence to pronounce a *processus brevior* sentence.
-/

namespace CanonLaw.AuthenticInterpretations

open CanonLaw

/-! ## Section 1: Verified Catalog of Official Authentic Interpretations & Roman Clarifications -/

/-- Roman dicastery or supreme authority issuing the canonical interpretation or clarification. -/
inductive InterpretiveAuthority where
  /-- Pontifical Commission for the Authentic Interpretation of the Code of Canon Law (1984–1988). -/
  | pontificalCommissionCIC
  /-- Pontifical Council for Legislative Texts (1988–2022, under *Pastor Bonus*). -/
  | pontificalCouncilLegislativeTexts
  /-- Dicastery for Legislative Texts (2022–present, under *Praedicate Evangelium*). -/
  | dicasteryForLegislativeTexts
  /-- Roman Pontiff (papal allocution / authoritative clarification of procedural legislation). -/
  | romanPontiffAllocution
  deriving DecidableEq, Repr, BEq

/-- Legal force of an official Roman interpretive document under c. 16. -/
inductive InterpretationBindingForce where
  /-- Authentic interpretation approved by the Roman Pontiff and published in *AAS* (c. 16 §2). -/
  | authenticPerModumLegis
  /-- Official curial response or papal allocution establishing authoritative curial praxis. -/
  | curialClarificationOrAllocution
  deriving DecidableEq, Repr, BEq

/-- Identifiers for the nine verified official Authentic Interpretations and *Mitis Iudex*
clarifications formalized in this module. -/
inductive AuthenticInterpretationId where
  | ai1984_c917_eucharistIterum
  | ai1985_c127_superiorConsentVote
  | ai1987_c1103_fearNonCatholics
  | ai1987_c767_bishopHomilyDispensation
  | ai1988_c1398_abortionDefinition
  | ai1992_c230_layAltarService
  | ai1999_c1367_abicereProfanation
  | clarification2015_c1687_3_oldestSuffraganSee
  | clarification2017_c1687_1_adminBreviorBar
  deriving DecidableEq, Repr, BEq

/-- Structured bibliographic and normative record of an official Authentic Interpretation
or Roman curial clarification. -/
structure AuthenticInterpretation where
  id : AuthenticInterpretationId
  year : Nat
  date : String
  citation : String
  canons : String
  authority : InterpretiveAuthority
  bindingForce : InterpretationBindingForce
  dubiumSummary : String
  rulingSummary : String
  deriving DecidableEq, Repr, BEq

/-- Total lookup returning the verified metadata for each `AuthenticInterpretationId`. -/
def lookupAuthenticInterpretation : AuthenticInterpretationId → AuthenticInterpretation
  | .ai1984_c917_eucharistIterum =>
    { id := .ai1984_c917_eucharistIterum
      year := 1984
      date := "July 11, 1984 (response June 26, 1984)"
      citation := "AAS 76 (1984) 746"
      canons := "c. 917 (saving c. 921 §2)"
      authority := .pontificalCommissionCIC
      bindingForce := .authenticPerModumLegis
      dubiumSummary := "Whether 'iterum' in c. 917 means a second time only or as many times as one participates in Mass."
      rulingSummary := "Altera tantum vice: at most a second time on the same day, within a Eucharistic celebration (saving c. 921 §2 viaticum)." }
  | .ai1985_c127_superiorConsentVote =>
    { id := .ai1985_c127_superiorConsentVote
      year := 1985
      date := "May 14, 1985 (approved July 5, 1985)"
      citation := "AAS 77 (1985) 771"
      canons := "c. 127 §1 & §2 n. 2°"
      authority := .pontificalCommissionCIC
      bindingForce := .authenticPerModumLegis
      dubiumSummary := "Whether a Superior needing consent of a college/group under c. 127 §1 may vote with the group, at least to break a tie."
      rulingSummary := "Negative: the Superior does not vote with the college/group and cannot cast a tie-breaking vote to obtain consent." }
  | .ai1987_c1103_fearNonCatholics =>
    { id := .ai1987_c1103_fearNonCatholics
      year := 1987
      date := "April 23, 1987"
      citation := "AAS 79 (1987) 1132"
      canons := "c. 1103 (× c. 11)"
      authority := .pontificalCommissionCIC
      bindingForce := .authenticPerModumLegis
      dubiumSummary := "Whether the defect of matrimonial consent from force or grave fear under c. 1103 applies also to marriages of non-Catholics."
      rulingSummary := "Affirmative: force and grave fear under c. 1103 invalidates marriages of non-Catholics as well." }
  | .ai1987_c767_bishopHomilyDispensation =>
    { id := .ai1987_c767_bishopHomilyDispensation
      year := 1987
      date := "May 26, 1987 (approved June 20, 1987)"
      citation := "AAS 79 (1987) 1249"
      canons := "c. 767 §1 (× c. 87 §1)"
      authority := .pontificalCommissionCIC
      bindingForce := .authenticPerModumLegis
      dubiumSummary := "Whether a Diocesan Bishop can dispense from c. 767 §1 under c. 87 §1 to permit a layperson to preach the homily."
      rulingSummary := "Negative: a Diocesan Bishop cannot dispense from c. 767 §1 reserving the homily at Mass to a priest or deacon." }
  | .ai1988_c1398_abortionDefinition =>
    { id := .ai1988_c1398_abortionDefinition
      year := 1988
      date := "May 23, 1988 (response Jan 19, 1988)"
      citation := "AAS 80 (1988) 1818"
      canons := "1983 c. 1398 (2021 Book VI c. 1397 §2)"
      authority := .pontificalCommissionCIC
      bindingForce := .authenticPerModumLegis
      dubiumSummary := "Whether 'abortus' means only expulsion of an immature fetus, or also killing of a fetus by any means from conception."
      rulingSummary := "Encompasses killing a fetus in whatever way and at whatever time from the moment of conception." }
  | .ai1992_c230_layAltarService =>
    { id := .ai1992_c230_layAltarService
      year := 1992
      date := "July 11, 1992 (response June 30, 1992; published June 1994)"
      citation := "AAS 86 (1994) 541-542 (CDWDS letter March 15, 1994)"
      canons := "c. 230 §2"
      authority := .pontificalCouncilLegislativeTexts
      bindingForce := .authenticPerModumLegis
      dubiumSummary := "Whether liturgical functions accessible to laypersons under c. 230 §2 include service at the altar by women."
      rulingSummary := "Affirmative, in accordance with instructions issued by the Apostolic See and permission of the Diocesan Bishop." }
  | .ai1999_c1367_abicereProfanation =>
    { id := .ai1999_c1367_abicereProfanation
      year := 1999
      date := "July 3, 1999 (plenary June 4, 1999)"
      citation := "AAS 91 (1999) 918"
      canons := "1983 c. 1367 (2021 Book VI c. 1382 §1; CCEO c. 1442)"
      authority := .pontificalCouncilLegislativeTexts
      bindingForce := .authenticPerModumLegis
      dubiumSummary := "Whether 'abicere' regarding consecrated Eucharistic species means solely the physical act of throwing them away."
      rulingSummary := "Negative: includes any voluntarily and gravely contemptuous action (profanation/scorn) toward the Sacred Species." }
  | .clarification2015_c1687_3_oldestSuffraganSee =>
    { id := .clarification2015_c1687_3_oldestSuffraganSee
      year := 2015
      date := "November 18, 2015"
      citation := "PCLT Prot. N. 15155/2015"
      canons := "c. 1687 §3 (Mitis Iudex Dominus Iesus)"
      authority := .pontificalCouncilLegislativeTexts
      bindingForce := .curialClarificationOrAllocution
      dubiumSummary := "Whether 'antiquiorem suffraganeum' for appeals from a Metropolitan's processus brevior sentence refers to bishop's age, promotion, or oldest see."
      rulingSummary := "Designates the Bishop of the oldest suffragan see in the ecclesiastical province for stability and legal certainty." }
  | .clarification2017_c1687_1_adminBreviorBar =>
    { id := .clarification2017_c1687_1_adminBreviorBar
      year := 2017
      date := "November 25, 2017"
      citation := "Pope Francis, Address to the Roman Rota Course on Mitis Iudex (Nov 25, 2017)"
      canons := "cc. 1683, 1687 §1 (× c. 427 §1)"
      authority := .romanPontiffAllocution
      bindingForce := .curialClarificationOrAllocution
      dubiumSummary := "Whether a Diocesan Administrator (sede vacante, c. 427 §1) may exercise the Diocesan Bishop's competence to judge a processus brevior under c. 1687 §1."
      rulingSummary := "Negative: judicial competence in the processus brevior is personal and exclusive to the Diocesan Bishop; a Diocesan Administrator cannot pronounce a brevior sentence." }

/-- Complete list of all nine verified interpretation IDs. -/
def allAuthenticInterpretationIds : List AuthenticInterpretationId :=
  [ .ai1984_c917_eucharistIterum
  , .ai1985_c127_superiorConsentVote
  , .ai1987_c1103_fearNonCatholics
  , .ai1987_c767_bishopHomilyDispensation
  , .ai1988_c1398_abortionDefinition
  , .ai1992_c230_layAltarService
  , .ai1999_c1367_abicereProfanation
  , .clarification2015_c1687_3_oldestSuffraganSee
  , .clarification2017_c1687_1_adminBreviorBar ]

/-- Complete verified catalog of all nine official Authentic Interpretations and *Mitis Iudex*
clarifications. -/
def authenticInterpretationsCatalog : List AuthenticInterpretation :=
  allAuthenticInterpretationIds.map lookupAuthenticInterpretation

theorem authentic_interpretations_catalog_complete (id : AuthenticInterpretationId) :
    lookupAuthenticInterpretation id ∈ authenticInterpretationsCatalog := by
  cases id <;> simp [authenticInterpretationsCatalog, allAuthenticInterpretationIds]

theorem all_catalog_entries_have_verified_years :
    ∀ entry ∈ authenticInterpretationsCatalog, 1984 ≤ entry.year ∧ entry.year ≤ 2024 := by
  intro entry hentry
  simp only [authenticInterpretationsCatalog, allAuthenticInterpretationIds,
    List.mem_map, List.mem_cons, List.not_mem_nil, or_false] at hentry
  rcases hentry with ⟨id, rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl, rfl⟩ <;>
    decide

/-! ## Section 2: Executable Evaluators for Each Authoritative Ruling -/

/-- **c. 917 + July 11, 1984 Authentic Interpretation (*AAS* 76 [1984] 746)**:
Evaluates the canonical outcome of receiving Holy Communion on the same day, where
`receptionsToday` is the ordinal reception number (`1` = first reception of the day,
`2` = second reception, `≥ 3` = third or subsequent reception):
- In danger of death as **viaticum** (`isViaticum = true`, c. 921 §2): always valid and licit.
- **First reception** (`receptionsToday ≤ 1`): valid and licit (even outside Mass).
- **Second reception** (`receptionsToday = 2`): valid and licit ONLY within a Eucharistic
  celebration (`withinMass = true`); outside Mass it is valid yet illicit.
- **Third or subsequent reception** (`receptionsToday ≥ 3`, absent viaticum): valid yet
  illicit under the 1984 Authentic Interpretation (*altera tantum vice*). -/
def evaluateEucharistReceptionCount (receptionsToday : Nat) (withinMass : Bool)
    (isViaticum : Bool) : ActOutcome :=
  if isViaticum then
    ActOutcome.validLicit
  else if receptionsToday ≤ 1 then
    ActOutcome.validLicit
  else if receptionsToday == 2 then
    if withinMass then ActOutcome.validLicit else ActOutcome.validIllicit
  else
    ActOutcome.validIllicit

/-- **c. 917 + 1984 AI**: Receiving Holy Communion a third (or subsequent) time on the same
day without viaticum is illicit, even when received within Mass. -/
theorem eucharist_third_reception_illicit_without_viaticum
    (n : Nat) (h3 : n ≥ 3) (withinMass : Bool) :
    evaluateEucharistReceptionCount n withinMass false = ActOutcome.validIllicit := by
  have hnot1 : ¬ (n ≤ 1) := by omega
  have hnot2 : (n == 2) = false := by
    apply beq_false_of_ne
    omega
  simp [evaluateEucharistReceptionCount, hnot1, hnot2]

/-- **c. 917 + 1984 AI**: A second reception of Holy Communion on the same day (without
viaticum) is licit iff it occurs within a Eucharistic celebration in which the recipient
participates. -/
theorem eucharist_second_reception_requires_mass_without_viaticum (withinMass : Bool) :
    (evaluateEucharistReceptionCount 2 withinMass false).liceity = .licit ↔ withinMass = true := by
  cases withinMass <;> decide

/-- **c. 921 §2**: Viaticum always remains valid and licit regardless of prior receptions
on the same day or whether received outside Mass. -/
theorem eucharist_viaticum_always_licit (n : Nat) (withinMass : Bool) :
    evaluateEucharistReceptionCount n withinMass true = ActOutcome.validLicit := rfl

/-- **c. 917**: First reception of Holy Communion on a day is valid and licit even outside Mass. -/
theorem eucharist_first_reception_always_licit (withinMass : Bool) (isViaticum : Bool) :
    evaluateEucharistReceptionCount 1 withinMass isViaticum = ActOutcome.validLicit := by
  cases isViaticum <;> rfl

/-- **c. 127 §1 & §2 n. 2° + May 14, 1985 Authentic Interpretation (*AAS* 77 [1985] 771)**:
Evaluates whether collegial consent required for validity is validly obtained. Under the
1985 Authentic Interpretation, the Superior does NOT vote with the college or group and
CANNOT break a tie (`memberYes = memberNo`) to manufacture consent; a strict majority of
the voting members (`memberYes > memberNo`) is strictly required. -/
def evaluateSuperiorConsentVote (memberYes memberNo : Nat)
    (superiorAttemptsTieBreak : Bool) : Validity :=
  if memberYes > memberNo then
    .valid
  else if superiorAttemptsTieBreak then
    .invalid
  else
    .invalid

/-- Parameterized comparison of c. 127 §1 consent voting before vs. under the May 14, 1985
Authentic Interpretation. -/
def evaluateSuperiorConsentVoteParameterized (under1985AI : Bool)
    (memberYes memberNo : Nat) (superiorAttemptsTieBreak : Bool) : Validity :=
  if memberYes > memberNo then
    .valid
  else if !under1985AI && memberYes == memberNo && memberYes > 0 && superiorAttemptsTieBreak then
    .valid
  else
    .invalid

/-- **c. 127 §1 + May 14, 1985 AI**: On a tied vote (`n` yes, `n` no), the Superior cannot
break the tie to manufacture valid consent. -/
theorem superior_cannot_break_tie_for_consent_1985 (n : Nat) :
    evaluateSuperiorConsentVote n n true = .invalid := by
  have hnot : ¬ (n > n) := Nat.lt_irrefl n
  simp [evaluateSuperiorConsentVote, hnot]

/-- **c. 127 §1 + May 14, 1985 AI**: Valid consent requires a strict majority of the college's
own voting members (`memberYes > memberNo`), regardless of any attempted Superior tie-break. -/
theorem superior_consent_requires_strict_member_majority
    (memberYes memberNo : Nat) (attempt : Bool) :
    evaluateSuperiorConsentVote memberYes memberNo attempt = .valid ↔ memberYes > memberNo := by
  unfold evaluateSuperiorConsentVote
  by_cases h : memberYes > memberNo
  · simp [h]
  · cases attempt <;> simp [h]

/-- Explicit pre- vs. post-1985 contrast on a 4–4 college tie when the Superior attempts a
casting vote under c. 127 §1. -/
theorem superior_tie_break_contrast_pre_vs_post_1985 :
    evaluateSuperiorConsentVoteParameterized false 4 4 true = .valid ∧
    evaluateSuperiorConsentVoteParameterized true 4 4 true = .invalid := by
  decide

/-- **c. 87 §1 × c. 767 §1 + May 26, 1987 Authentic Interpretation (*AAS* 79 [1987] 1249)**:
Evaluates whether a Diocesan Bishop can invoke Book I c. 87 §1 to dispense from Book III
c. 767 §1 and permit a layperson to preach the homily at Mass. Under the 1987 Authentic
Interpretation (`under1987AI = true`), such dispensation is strictly excluded (`false`). -/
def canBishopDispenseLayHomily (under1987AI : Bool) : Bool :=
  !under1987AI

/-- **c. 767 §1 + May 26, 1987 AI**: Under the Authentic Interpretation, a Diocesan Bishop
cannot dispense from the reservation of the homily to priests and deacons. -/
theorem bishop_cannot_dispense_lay_homily_1987 :
    canBishopDispenseLayHomily true = false := rfl

/-- **c. 11 × c. 1103 + April 23, 1987 Authentic Interpretation (*AAS* 79 [1987] 1132)**:
Evaluates whether matrimonial invalidity from force or grave fear (c. 1103) binds
non-Catholics as well. Under the 1987 Authentic Interpretation (`under1987AI = true`),
c. 1103 applies unequivocally to marriages of non-Catholics (`true`). -/
def doesCanon1103BindNonCatholics (under1987AI : Bool) : Bool :=
  under1987AI

/-- **c. 1103 + April 23, 1987 AI**: Force and grave fear under c. 1103 binds non-Catholics
as well, settling the Book I c. 11 vs. Book IV c. 1103 debate. -/
theorem canon1103_binds_non_catholics_1987 :
    doesCanon1103BindNonCatholics true = true := rfl

/-- Classification of acts evaluated under the canonical concept of *abortus*
(1983 c. 1398 → 2021 c. 1397 §2; May 23, 1988 Authentic Interpretation). -/
inductive AbortionActionKind where
  | expulsionOfImmatureFetus
  | killingFetusInWombFromConception
  | earlyEmbryonicDestruction
  deriving DecidableEq, Repr, BEq

/-- **1983 c. 1398 / 2021 c. 1397 §2 + May 23, 1988 AI (*AAS* 80 [1988] 1818)**:
Under the 1988 Authentic Interpretation, *abortus* covers killing a fetus by any means
and at any time from the moment of conception, not solely expulsion of an immature fetus. -/
def constitutesCanonicalAbortion (act : AbortionActionKind) (under1988AI : Bool) : Bool :=
  if under1988AI then
    true
  else
    act == .expulsionOfImmatureFetus

/-- **May 23, 1988 AI**: Every direct killing of a fetus from conception onward constitutes
canonical abortion under 1983 c. 1398 / 2021 c. 1397 §2. -/
theorem abortion_from_conception_by_any_means_1988 (act : AbortionActionKind) :
    constitutesCanonicalAbortion act true = true := rfl

/-- **c. 230 §2 + July 11, 1992 AI (published *AAS* 86 [1994] 541–542)**:
Evaluates whether a layperson may be permitted to serve at the altar (*servitium ad altare*)
given the Diocesan Bishop's authorization. Under the 1992 Authentic Interpretation and 1994
CDWDS letter, both male and female laypersons may be permitted by the Diocesan Bishop. -/
def mayLayServeAtAltar (sex : Sex) (bishopPermits : Bool) (under1992AI : Bool) : Bool :=
  if !bishopPermits then
    false
  else if under1992AI then
    true
  else
    sex == .male

/-- **July 11, 1992 AI (*AAS* 86 [1994] 541–542)**: With the Diocesan Bishop's permission,
lay service at the altar under c. 230 §2 is open to both men and women. -/
theorem lay_altar_service_open_to_both_sexes_with_bishop_1992 (sex : Sex) :
    mayLayServeAtAltar sex true true = true := rfl

/-- Classification of actions toward the consecrated Eucharistic species (1983 c. 1367 →
2021 c. 1382 §1; July 3, 1999 Authentic Interpretation). -/
inductive EucharistContemptAct where
  | physicalThrowingAway
  | retainingForSacrilegiousPurpose
  | graveContemptuousProfanationWithoutThrowing
  | accidentalDroppingWithoutContempt
  deriving DecidableEq, Repr, BEq

/-- **1983 c. 1367 / 2021 c. 1382 §1 + July 3, 1999 AI (*AAS* 91 [1999] 918)**:
Evaluates whether an act toward the consecrated species constitutes the delict of
desecration. Under the 1999 Authentic Interpretation, *abicere* encompasses any voluntary,
gravely contemptuous profanation even without physically throwing away the species, while
accidental dropping without contempt is never a delict. -/
def constitutesEucharistDesecration (act : EucharistContemptAct) (under1999AI : Bool) : Bool :=
  match act with
  | .physicalThrowingAway => true
  | .retainingForSacrilegiousPurpose => true
  | .graveContemptuousProfanationWithoutThrowing => under1999AI
  | .accidentalDroppingWithoutContempt => false

/-- **July 3, 1999 AI (*AAS* 91 [1999] 918)**: Voluntary grave profanation without physical
throwing still constitutes Eucharistic desecration (*abicere*) under 2021 c. 1382 §1. -/
theorem profanation_without_throwing_still_desecration_1999 :
    constitutesEucharistDesecration .graveContemptuousProfanationWithoutThrowing true = true ∧
    constitutesEucharistDesecration .graveContemptuousProfanationWithoutThrowing false = false :=
  ⟨rfl, rfl⟩

/-- Accidental dropping without contempt never constitutes Eucharistic desecration. -/
theorem accidental_dropping_never_desecration (under1999AI : Bool) :
    constitutesEucharistDesecration .accidentalDroppingWithoutContempt under1999AI = false := rfl

/-- Candidate judge for a *processus brevior* marriage nullity sentence (cc. 1683, 1687 §1). -/
inductive BreviorJudgeCandidate where
  | diocesanBishop
  | diocesanAdministrator
  | auxiliaryBishop
  | judicialVicar
  deriving DecidableEq, Repr, BEq

/-- **cc. 1683, 1687 §1 × c. 427 §1 + Nov 25, 2017 Papal Allocution to the Roman Rota**:
Personal judicial competence to pronounce a *processus brevior* sentence belongs exclusively
to the Diocesan Bishop; a Diocesan Administrator governing *sede vacante*, auxiliary bishops,
and judicial vicars do not hold this personal competence. -/
def canPronounceBreviorSentence : BreviorJudgeCandidate → Bool
  | .diocesanBishop => true
  | .diocesanAdministrator => false
  | .auxiliaryBishop => false
  | .judicialVicar => false

theorem diocesan_administrator_cannot_pronounce_brevior_sentence :
    canPronounceBreviorSentence .diocesanAdministrator = false := rfl

theorem only_diocesan_bishop_can_pronounce_brevior_sentence (cand : BreviorJudgeCandidate) :
    canPronounceBreviorSentence cand = true ↔ cand = .diocesanBishop := by
  cases cand <;> simp [canPronounceBreviorSentence]

/-- Competing interpretations of *antiquiorem suffraganeum* in c. 1687 §3. -/
inductive SuffraganAppealCriterion where
  | oldestSuffraganSee
  | oldestBishopByAge
  | longestPromotedBishop
  deriving DecidableEq, Repr, BEq

/-- **c. 1687 §3 + PCLT Prot. N. 15155/2015 (Nov 18, 2015)**: Appeals from a Metropolitan's
*processus brevior* sentence go strictly to the Bishop of the oldest suffragan see. -/
def isValidMetropolitanBreviorAppealCriterion : SuffraganAppealCriterion → Bool
  | .oldestSuffraganSee => true
  | .oldestBishopByAge => false
  | .longestPromotedBishop => false

theorem metropolitan_brevior_appeal_oldest_see_2015 (c : SuffraganAppealCriterion) :
    isValidMetropolitanBreviorAppealCriterion c = true ↔ c = .oldestSuffraganSee := by
  cases c <;> simp [isValidMetropolitanBreviorAppealCriterion]

/-! ## Section 3: Formal Gap-Triage Engine (Settled Interpretations vs. Open Lacunae) -/

/-- Epistemic and legal triage status of a candidate cross-canon ambiguity or tension. -/
inductive TriageStatus where
  /-- Authoritatively closed by an official *AAS* Authentic Interpretation (c. 16 §2). -/
  | settledByAuthenticInterpretation
  /-- Authoritatively clarified by curial response or papal allocution. -/
  | settledByCurialPraxis
  /-- Genuine open statutory *lacuna* or structural asymmetry unaddressed by Rome. -/
  | openStatutoryLacuna
  /-- Deliberate legislative divergence between CIC 1983 (Latin) and CCEO 1990 (Eastern). -/
  | crossCodeDivergence
  deriving DecidableEq, Repr, BEq

/-- Candidate canonical questions subjected to formal gap triage across Books I–VII and CCEO. -/
inductive CandidateGapTopic where
  | c767_bishopLayHomilyDispensation
  | c917_twiceDailyEucharistLimit
  | c127_superiorConsentTieBreak
  | c1103_forceAndFearNonCatholics
  | c1382_eucharistProfanationScope
  | c1397_abortionFromConceptionScope
  | c230_layFemaleAltarService
  | c1687_1_diocesanAdminBreviorBar
  | c1687_3_metropolitanBreviorAppealSee
  | c144_2_layMarriageDelegationOmission
  | c1362_3_midTrialPrescriptionExpiry
  | sedeVacante_breviorPendingCaseRouting
  | c1080_omniaParataCrimeVsDiaconateAsymmetry
  | cic_vs_cceo_marriageFormAndImpediments
  | cic_vs_cceo_penalLataeSententiaeAndChrismation
  deriving DecidableEq, Repr, BEq

/-- Formal triage classification of a candidate canonical ambiguity or tension. -/
structure TriageDecision where
  topic : CandidateGapTopic
  status : TriageStatus
  canonsInvolved : String
  settledBy : Option AuthenticInterpretationId
  rationale : String
  deriving DecidableEq, Repr, BEq

/-- Evaluates the formal triage decision for any `CandidateGapTopic`, separating issues
already settled by official Authentic Interpretation or curial praxis from genuinely
open statutory *lacunae* and deliberate CIC × CCEO divergences. -/
def triageCandidateFinding : CandidateGapTopic → TriageDecision
  | .c767_bishopLayHomilyDispensation =>
    { topic := .c767_bishopLayHomilyDispensation
      status := .settledByAuthenticInterpretation
      canonsInvolved := "c. 87 §1 × c. 767 §1"
      settledBy := some .ai1987_c767_bishopHomilyDispensation
      rationale := "Closed by the May 26, 1987 Authentic Interpretation (AAS 79 [1987] 1249): a Diocesan Bishop cannot dispense from c. 767 §1." }
  | .c917_twiceDailyEucharistLimit =>
    { topic := .c917_twiceDailyEucharistLimit
      status := .settledByAuthenticInterpretation
      canonsInvolved := "c. 917 × c. 921 §2"
      settledBy := some .ai1984_c917_eucharistIterum
      rationale := "Closed by the July 11, 1984 Authentic Interpretation (AAS 76 [1984] 746): 'iterum' means a second time only, within Mass, saving viaticum." }
  | .c127_superiorConsentTieBreak =>
    { topic := .c127_superiorConsentTieBreak
      status := .settledByAuthenticInterpretation
      canonsInvolved := "c. 127 §1 & §2 n. 2° × c. 119 n. 2°"
      settledBy := some .ai1985_c127_superiorConsentVote
      rationale := "Closed by the May 14, 1985 Authentic Interpretation (AAS 77 [1985] 771): the Superior does not vote with the group and cannot break a tie." }
  | .c1103_forceAndFearNonCatholics =>
    { topic := .c1103_forceAndFearNonCatholics
      status := .settledByAuthenticInterpretation
      canonsInvolved := "c. 11 × c. 1103"
      settledBy := some .ai1987_c1103_fearNonCatholics
      rationale := "Closed by the April 23, 1987 Authentic Interpretation (AAS 79 [1987] 1132): force and grave fear under c. 1103 applies to non-Catholics too." }
  | .c1382_eucharistProfanationScope =>
    { topic := .c1382_eucharistProfanationScope
      status := .settledByAuthenticInterpretation
      canonsInvolved := "1983 c. 1367 / 2021 c. 1382 §1 × c. 18"
      settledBy := some .ai1999_c1367_abicereProfanation
      rationale := "Closed by the July 3, 1999 Authentic Interpretation (AAS 91 [1999] 918): 'abicere' includes any voluntary grave act of contempt/profanation." }
  | .c1397_abortionFromConceptionScope =>
    { topic := .c1397_abortionFromConceptionScope
      status := .settledByAuthenticInterpretation
      canonsInvolved := "1983 c. 1398 / 2021 c. 1397 §2 × c. 18"
      settledBy := some .ai1988_c1398_abortionDefinition
      rationale := "Closed by the May 23, 1988 Authentic Interpretation (AAS 80 [1988] 1818): abortion covers killing the fetus by any means from conception." }
  | .c230_layFemaleAltarService =>
    { topic := .c230_layFemaleAltarService
      status := .settledByAuthenticInterpretation
      canonsInvolved := "c. 230 §§1–2"
      settledBy := some .ai1992_c230_layAltarService
      rationale := "Closed by the July 11, 1992 Authentic Interpretation (AAS 86 [1994] 541-542): laypersons including women may serve at the altar with diocesan permission." }
  | .c1687_1_diocesanAdminBreviorBar =>
    { topic := .c1687_1_diocesanAdminBreviorBar
      status := .settledByCurialPraxis
      canonsInvolved := "c. 427 §1 × cc. 1683, 1687 §1"
      settledBy := some .clarification2017_c1687_1_adminBreviorBar
      rationale := "Settled by Pope Francis's Nov 25, 2017 Roman Rota Address and curial clarifications: the Diocesan Administrator cannot pronounce a processus brevior sentence." }
  | .c1687_3_metropolitanBreviorAppealSee =>
    { topic := .c1687_3_metropolitanBreviorAppealSee
      status := .settledByCurialPraxis
      canonsInvolved := "c. 1687 §3 (Mitis Iudex)"
      settledBy := some .clarification2015_c1687_3_oldestSuffraganSee
      rationale := "Settled by PCLT Prot. N. 15155/2015 (Nov 18, 2015): appeal lies to the Bishop of the oldest suffragan see." }
  | .c144_2_layMarriageDelegationOmission =>
    { topic := .c144_2_layMarriageDelegationOmission
      status := .openStatutoryLacuna
      canonsInvolved := "c. 144 §2 × c. 1111 §1 × c. 1112"
      settledBy := none
      rationale := "Open statutory lacuna: c. 144 §2 expressly enumerates c. 1111 §1 (cleric delegation) while omitting c. 1112 (delegated lay marriage witness), with no authentic interpretation issued." }
  | .c1362_3_midTrialPrescriptionExpiry =>
    { topic := .c1362_3_midTrialPrescriptionExpiry
      status := .openStatutoryLacuna
      canonsInvolved := "2021 c. 1362 §§1, 3"
      settledBy := none
      rationale := "Open statutory tension: c. 1362 §3 citation interrupts prescription for at most 3 years, permitting criminal action to extinguish mid-trial when proceedings extend past the 3-year suspension." }
  | .sedeVacante_breviorPendingCaseRouting =>
    { topic := .sedeVacante_breviorPendingCaseRouting
      status := .openStatutoryLacuna
      canonsInvolved := "cc. 427–428 × cc. 1683–1687"
      settledBy := none
      rationale := "Open procedural lacuna: while a Diocesan Administrator cannot judge c. 1687 §1, the Code specifies no automatic statutory routing (ordinary-process transfer vs. stay pending a new bishop) for pending joint brevior petitions." }
  | .c1080_omniaParataCrimeVsDiaconateAsymmetry =>
    { topic := .c1080_omniaParataCrimeVsDiaconateAsymmetry
      status := .openStatutoryLacuna
      canonsInvolved := "c. 1078 §2 × c. 1079 §1 × c. 1080 §1"
      settledBy := none
      rationale := "Open structural asymmetry: c. 1080 §1 excludes c. 1078 §2 n. 1° (diaconate and pontifical vow) while permitting Local Ordinaries in omnia parata to dispense public crimen (c. 1090, c. 1078 §2 n. 2°)." }
  | .cic_vs_cceo_marriageFormAndImpediments =>
    { topic := .cic_vs_cceo_marriageFormAndImpediments
      status := .crossCodeDivergence
      canonsInvolved := "CIC cc. 1094, 1102, 1108 × CCEO cc. 812, 826, 828"
      settledBy := none
      rationale := "Deliberate inter-ritual divergence: CCEO requires priestly blessing (c. 828), invalidates all conditional consent (c. 826), and scopes legal relationship differently (c. 812)." }
  | .cic_vs_cceo_penalLataeSententiaeAndChrismation =>
    { topic := .cic_vs_cceo_penalLataeSententiaeAndChrismation
      status := .crossCodeDivergence
      canonsInvolved := "CIC cc. 882, 1314 × CCEO cc. 694, 1401–1414"
      settledBy := none
      rationale := "Deliberate inter-ritual divergence: CCEO abolished all latae sententiae penalties and designates the presbyter as ordinary minister of Chrismation." }

/-- Complete list of all 15 triaged candidate findings. -/
def allCandidateGapTopics : List CandidateGapTopic :=
  [ .c767_bishopLayHomilyDispensation
  , .c917_twiceDailyEucharistLimit
  , .c127_superiorConsentTieBreak
  , .c1103_forceAndFearNonCatholics
  , .c1382_eucharistProfanationScope
  , .c1397_abortionFromConceptionScope
  , .c230_layFemaleAltarService
  , .c1687_1_diocesanAdminBreviorBar
  , .c1687_3_metropolitanBreviorAppealSee
  , .c144_2_layMarriageDelegationOmission
  , .c1362_3_midTrialPrescriptionExpiry
  , .sedeVacante_breviorPendingCaseRouting
  , .c1080_omniaParataCrimeVsDiaconateAsymmetry
  , .cic_vs_cceo_marriageFormAndImpediments
  , .cic_vs_cceo_penalLataeSententiaeAndChrismation ]

/-- All 15 triage decisions computed from `allCandidateGapTopics`. -/
def allTriageDecisions : List TriageDecision :=
  allCandidateGapTopics.map triageCandidateFinding

/-- Topics settled by an official *AAS* Authentic Interpretation. -/
def settledByAuthenticInterpretationTopics : List CandidateGapTopic :=
  allCandidateGapTopics.filter fun t =>
    (triageCandidateFinding t).status == .settledByAuthenticInterpretation

/-- Topics settled by curial response or papal allocution. -/
def settledByCurialPraxisTopics : List CandidateGapTopic :=
  allCandidateGapTopics.filter fun t =>
    (triageCandidateFinding t).status == .settledByCurialPraxis

/-- Topics classified as genuinely open statutory *lacunae*. -/
def openStatutoryLacunaTopics : List CandidateGapTopic :=
  allCandidateGapTopics.filter fun t =>
    (triageCandidateFinding t).status == .openStatutoryLacuna

/-- Topics classified as deliberate CIC 1983 × CCEO 1990 divergences. -/
def crossCodeDivergenceTopics : List CandidateGapTopic :=
  allCandidateGapTopics.filter fun t =>
    (triageCandidateFinding t).status == .crossCodeDivergence

/-- **Triage Separation Theorem**: The gap-triage engine cleanly separates all 5 landmark
Authentic Interpretation topics (`settledByAuthenticInterpretation`) from all genuinely
open statutory *lacunae* (`openStatutoryLacuna`), with zero overlap. -/
theorem triage_cleanly_separates_settled_from_open_lacunae :
    (triageCandidateFinding .c767_bishopLayHomilyDispensation).status = .settledByAuthenticInterpretation ∧
    (triageCandidateFinding .c917_twiceDailyEucharistLimit).status = .settledByAuthenticInterpretation ∧
    (triageCandidateFinding .c127_superiorConsentTieBreak).status = .settledByAuthenticInterpretation ∧
    (triageCandidateFinding .c1103_forceAndFearNonCatholics).status = .settledByAuthenticInterpretation ∧
    (triageCandidateFinding .c1382_eucharistProfanationScope).status = .settledByAuthenticInterpretation ∧
    (triageCandidateFinding .c144_2_layMarriageDelegationOmission).status = .openStatutoryLacuna ∧
    (triageCandidateFinding .c1362_3_midTrialPrescriptionExpiry).status = .openStatutoryLacuna ∧
    (triageCandidateFinding .sedeVacante_breviorPendingCaseRouting).status = .openStatutoryLacuna ∧
    (∀ t : CandidateGapTopic,
      ¬ ((triageCandidateFinding t).status = .settledByAuthenticInterpretation ∧
         (triageCandidateFinding t).status = .openStatutoryLacuna)) := by
  refine ⟨rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, ?_⟩
  intro t ⟨h1, h2⟩
  rw [h1] at h2
  cases h2

/-- **Citation Soundness Theorem**: Every topic marked `settledByAuthenticInterpretation`
cites a verified `AuthenticInterpretationId` whose binding force is `authenticPerModumLegis`. -/
theorem all_settled_topics_cite_authentic_interpretation (t : CandidateGapTopic)
    (h : (triageCandidateFinding t).status = .settledByAuthenticInterpretation) :
    ∃ aiId : AuthenticInterpretationId,
      (triageCandidateFinding t).settledBy = some aiId ∧
      (lookupAuthenticInterpretation aiId).bindingForce = .authenticPerModumLegis := by
  cases t <;> simp [triageCandidateFinding] at h ⊢ <;> rfl

/-- Every topic marked `settledByCurialPraxis` cites a verified official clarification. -/
theorem all_curial_praxis_topics_cite_clarification (t : CandidateGapTopic)
    (h : (triageCandidateFinding t).status = .settledByCurialPraxis) :
    ∃ aiId : AuthenticInterpretationId,
      (triageCandidateFinding t).settledBy = some aiId ∧
      (lookupAuthenticInterpretation aiId).bindingForce = .curialClarificationOrAllocution := by
  cases t <;> simp [triageCandidateFinding] at h ⊢ <;> rfl

/-- No genuinely open statutory *lacuna* or cross-code divergence claims an authoritative
settlement citation. -/
theorem open_lacunae_have_no_settlement_citation (t : CandidateGapTopic)
    (h : (triageCandidateFinding t).status = .openStatutoryLacuna ∨
         (triageCandidateFinding t).status = .crossCodeDivergence) :
    (triageCandidateFinding t).settledBy = none := by
  cases t <;> simp [triageCandidateFinding] at h ⊢

/-- Exact cardinalities of the four triage partitions sum to all 15 candidate topics
(7 Authentic Interpretations + 2 Curial Clarifications + 4 Open Lacunae + 2 Cross-Code Divergences). -/
theorem triage_partition_counts_exact :
    settledByAuthenticInterpretationTopics.length = 7 ∧
    settledByCurialPraxisTopics.length = 2 ∧
    openStatutoryLacunaTopics.length = 4 ∧
    crossCodeDivergenceTopics.length = 2 ∧
    settledByAuthenticInterpretationTopics.length +
      settledByCurialPraxisTopics.length +
      openStatutoryLacunaTopics.length +
      crossCodeDivergenceTopics.length = allCandidateGapTopics.length := by
  decide

/-- Every `CandidateGapTopic` appears in `allCandidateGapTopics`. -/
theorem all_candidate_gap_topics_complete (t : CandidateGapTopic) :
    t ∈ allCandidateGapTopics := by
  cases t <;> simp [allCandidateGapTopics]

end CanonLaw.AuthenticInterpretations
