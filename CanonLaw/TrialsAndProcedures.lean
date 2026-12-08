import CanonLaw.Basic

/-!
# Book VII: Trials, Proofs, Appeals, Penal Procedure & Pastor Removal (`CanonLaw.TrialsAndProcedures`)

Formalization of the remaining procedural, evidentiary, appellate, penal-trial, and
administrative-removal subsystems of Book VII of the 1983 Code of Canon Law
(*Codex Iuris Canonici*, CIC, cc. 1446–1752), incorporating the 2015 *Mitis Iudex
Dominus Iesus* revisions (cc. 1678 §3, 1691 §2) and Book VI c. 1342 §2.

## Coverage & Verified Canon Citations
1. **Judge Recusal, Multi-Instance Bar & Ordinary Trial Foundations** (cc. 1446–1529):
   - **c. 1447**: Multi-instance invalidity bar — anyone involved in a case as judge,
     promoter of justice, defender of the bond, procurator, advocate, witness, or expert
     CANNOT afterwards validly decide the same case as judge in another instance or act
     as assessor in the same case.
   - **c. 1448 §§1–2**: Conflict-of-interest abstention/recusal for judge, promoter of
     justice, defender of the bond, assessor, and auditor — consanguinity or affinity in
     any degree of the direct line or up to the 4th degree of the collateral line (using
     `KinshipRelation` from `CanonLaw.Basic`), guardianship/trusteeship, close intimacy,
     great animosity, or profit/loss.
   - **c. 1501 (*Nemo iudex sine actore*)**: A judge cannot adjudicate any case unless a
     petition has been submitted by an interested party or the Promoter of Justice.
   - **c. 1526 §1**: Burden of proof lies upon the party making the assertion.
2. **Witnesses, Confessional Seal Absolute Incapacity & Proofs** (cc. 1547–1606, c. 1678 §3):
   - **c. 1550 §1**: Minors under 14 years of age and those of feeble mind are inadmissible
     as witnesses unless the judge decrees their hearing expedient.
   - **c. 1550 §2 n. 1°**: Parties, party representatives, judge and assistants, and advocates
     in the same case are **incapable** as witnesses.
   - **c. 1550 §2 n. 2° (Confessional Seal Absolute Incapacity)**: Priests are strictly
     **INCAPABLE** as witnesses regarding everything made known to them from sacramental
     confession — **EVEN IF the penitent requests or consents to its manifestation**;
     moreover, anything heard by anyone in any way on the occasion of confession cannot
     be admitted **even as an indication of the truth**.
   - **c. 1573**: Single witness rule — deposition of one witness cannot produce full proof
     unless it is a qualified witness testifying to matters done *ex officio* or
     circumstances of things and persons suggest otherwise.
   - **c. 1574 & 2015 *Mitis Iudex* c. 1678 §3**: Mandatory use of one or more experts
     (*periti*) in marriage nullity cases concerning impotence (c. 1084) or defect of
     consent due to mental illness / psychological anomaly (c. 1095), unless manifestly
     useless from the circumstances.
   - **c. 1598 §1**: Publication of acts under pain of **nullity** (*sub poena nullitatis*),
     requiring that parties and advocates be permitted to inspect unpublished acts while
     keeping the right of defense intact even under a public-good secrecy decree.
3. **Appeals, *Restitutio in Integrum* & Oral Contentious Process** (cc. 1628–1670, c. 1691 §2):
   - **c. 1629 nn. 1°–5°**: All 5 categories of non-appealable rulings (Pope / Apostolic
     Signatura, null sentence unless joined with complaint of nullity, *res iudicata*,
     interlocutory decrees without definitive force unless joined with definitive appeal,
     *expeditissime* matters).
   - **cc. 1630 §1, 1633 §1, 1638**: 15-useful-day introduction before *a quo* judge,
     1-month (`30`-day) prosecution before *ad quem* judge, and suspensive effect on
     execution.
   - **cc. 1645–1646 (*Restitutio in integrum*)**: All 5 grounds of manifest injustice
     against *res iudicata* (c. 1645 §2 nn. 1°–5°), forum split (*a quo* judge for nn. 1°–3°
     vs. appellate tribunal for nn. 4°–5°), 3-month window (c. 1646 §§1–2), and tolling
     during minority (`Person.isMinor`, c. 1646 §3).
   - **c. 1656 §§1–2 & 2015 *Mitis Iudex* c. 1691 §2**: Oral contentious process strictly
     excluded for marriage nullity cases (and ordination nullity / penal trials), with
     explicit **nullity of judicial acts** if used outside permitted cases (c. 1656 §2).
4. **Penal Trial & Extrajudicial Decree Limits** (cc. 1717–1731, c. 1342 §2):
   - **c. 1717 §§1–3**: Mandatory preliminary investigation (*investigatio praevia*) upon
     probable notice of a delict (unless superfluous), and bar against the investigator
     acting as judge in a subsequent judicial penal trial.
   - **c. 1342 §2**: **Perpetual penalties** (including dismissal from the clerical state)
     and decree-prohibited penalties **CANNOT** be imposed or declared by extrajudicial
     decree — a formal judicial penal trial is mandatory.
   - **cc. 1723, 1725, 1728 §2**: Accused's inviolable defense rights — mandatory advocate
     (appointed *ex officio* if needed, c. 1723), inviolable right to write or speak **last**
     (c. 1725), and immunity from coerced confession or oath (c. 1728 §2).
5. **Removal & Transfer of Pastors & Supreme Law** (cc. 1740–1752):
   - **cc. 1740–1747 (Removal of Pastors)**: Harmful or ineffective ministry (even without
     grave personal fault), mandatory consultation with **two pastors** from the stable
     group (c. 1742 §1), written indication of cause and **15-day** invitation to resign
     (c. 1742 §1), and upon opposition, mandatory inspection of acts, defense response,
     and re-consultation with the same two pastors **for validity** (c. 1745).
   - **cc. 1748–1751 (Transfer of Pastors)**: Good of souls or necessity/utility of the
     Church (c. 1748), written proposal, and upon refusal, mandatory consultation with two
     pastors (c. 1750) and renewed exhortation with fixed deadline (c. 1751).
   - **c. 1752 (*Salus animarum suprema lex*)**: Canonical equity and the **salvation of
     souls**, which must always remain the supreme law in the Church (final canon of the
     1983 Code).
-/

namespace CanonLaw.TrialsAndProcedures

open CanonLaw

/-! ## Section 1: Judge Recusal, Multi-Instance Bar & Ordinary Trial Foundations (cc. 1446–1529) -/

/-- Prior procedural role held by a person in the same canonical cause (**c. 1447**). -/
inductive PriorCaseRole where
  | none
  | judge
  | promoterOfJustice
  | defenderOfTheBond
  | procurator
  | advocate
  | witness
  | expert
  deriving DecidableEq, Repr, BEq

namespace PriorCaseRole

/-- Complete list of the 7 disqualifying roles enumerated in c. 1447. -/
def allDisqualifyingRoles : List PriorCaseRole :=
  [ .judge
  , .promoterOfJustice
  , .defenderOfTheBond
  , .procurator
  , .advocate
  , .witness
  , .expert ]

/-- Returns `true` iff the person held one of the 7 prior roles enumerated in c. 1447. -/
def isDisqualifying : PriorCaseRole → Bool
  | .none => false
  | _ => true

theorem disqualifyingRoles_count : allDisqualifyingRoles.length = 7 := rfl

theorem isDisqualifying_iff_mem (r : PriorCaseRole) :
    r.isDisqualifying = true ↔ r ∈ allDisqualifyingRoles := by
  cases r <;> simp [isDisqualifying, allDisqualifyingRoles]

end PriorCaseRole

/-- Subsequent adjudicative role attempted in the same cause (**c. 1447**). -/
inductive SubsequentAdjudicativeRole where
  /-- Deciding the same cause as judge in another instance (c. 1447). -/
  | judgeInAnotherInstance
  /-- Performing the function of assessor in the same cause (c. 1447). -/
  | assessorInSameCase
  deriving DecidableEq, Repr, BEq

/-- **c. 1447**: Evaluates whether a person who held `priorRole` in a cause can **validly**
exercise `nextRole` in the same cause. Any prior involvement as judge, promoter of justice,
defender of the bond, procurator, advocate, witness, or expert renders subsequent judgment
in another instance or service as assessor **INVALID**. -/
def evaluateCan1447Validity (priorRole : PriorCaseRole)
    (_nextRole : SubsequentAdjudicativeRole) : Validity :=
  if priorRole.isDisqualifying then .invalid else .valid

/-- **c. 1447**: Anyone involved in a cause in any of the 7 enumerated roles (judge, promoter
of justice, defender of the bond, procurator, advocate, witness, or expert) CANNOT afterwards
validly decide the same cause as judge in another instance. -/
theorem can1447_prior_role_invalidates_judge_in_another_instance (r : PriorCaseRole)
    (h : r.isDisqualifying = true) :
    evaluateCan1447Validity r .judgeInAnotherInstance = .invalid := by
  simp [evaluateCan1447Validity, h]

/-- **c. 1447**: Anyone involved in a cause in any of the 7 enumerated roles CANNOT validly
perform the function of assessor in the same cause. -/
theorem can1447_prior_role_invalidates_assessor (r : PriorCaseRole)
    (h : r.isDisqualifying = true) :
    evaluateCan1447Validity r .assessorInSameCase = .invalid := by
  simp [evaluateCan1447Validity, h]

/-- **c. 1447 biconditional**: Subsequent adjudication as judge in another instance or
service as assessor in the same cause is valid iff the person had NO prior c. 1447 role. -/
theorem can1447_valid_iff_no_prior_role (r : PriorCaseRole)
    (nextRole : SubsequentAdjudicativeRole) :
    evaluateCan1447Validity r nextRole = .valid ↔ r = .none := by
  cases r <;> simp [evaluateCan1447Validity, PriorCaseRole.isDisqualifying]

/-- Tribunal officials subject to the conflict-of-interest abstention obligation of **c. 1448**. -/
inductive RecusableOfficial where
  /-- Judge (c. 1448 §1). -/
  | judge
  /-- Promoter of justice (c. 1448 §2). -/
  | promoterOfJustice
  /-- Defender of the bond (c. 1448 §2). -/
  | defenderOfTheBond
  /-- Assessor (c. 1448 §2). -/
  | assessor
  /-- Auditor (c. 1448 §2). -/
  | auditor
  deriving DecidableEq, Repr, BEq

/-- Personal interest or relationship between a tribunal official and a party/matter in a case
for evaluating mandatory abstention/recusal under **c. 1448 §§1–2**. -/
structure ConflictOfInterestContext where
  /-- Optional consanguinity relation with a party (Roman method, c. 108 / `CanonLaw.Basic`). -/
  consanguinity : Option KinshipRelation
  /-- Optional affinity relation with a party (c. 109 / `CanonLaw.Basic`). -/
  affinity : Option KinshipRelation
  /-- Guardianship or trusteeship (*tutela et curatela*, c. 1448 §1). -/
  guardianshipOrTrusteeship : Bool
  /-- Close intimacy of life (*intima vitae consuetudo*, c. 1448 §1). -/
  closeIntimacy : Bool
  /-- Great animosity (*magna simultas*, c. 1448 §1). -/
  greatAnimosity : Bool
  /-- Interest of making a profit or avoiding a loss (*lucrum faciendum aut damnum vitandum*). -/
  profitOrLossInterest : Bool
  deriving DecidableEq, Repr, BEq

/-- **c. 1448 §1 kinship threshold**: Consanguinity or affinity triggers mandatory recusal
in **any degree** of the direct line (`degree ≥ 1`) and **up to the 4th degree** of the
collateral line (`2 ≤ degree ≤ 4`). -/
def kinshipTriggersRecusal (k : KinshipRelation) : Bool :=
  match k.line with
  | .direct => decide (k.degree ≥ 1)
  | .collateral => decide (k.degree ≥ 2 ∧ k.degree ≤ 4)

/-- Checks whether an optional kinship relation triggers c. 1448 recusal. -/
def optKinshipTriggersRecusal : Option KinshipRelation → Bool
  | none => false
  | some k => kinshipTriggersRecusal k

/-- **c. 1448 §§1–2**: Returns `true` iff the official (`judge`, `promoterOfJustice`,
`defenderOfTheBond`, `assessor`, or `auditor`) MUST abstain from the case due to a
disqualifying conflict of interest. -/
def mustAbstainCan1448 (_official : RecusableOfficial)
    (ctx : ConflictOfInterestContext) : Bool :=
  optKinshipTriggersRecusal ctx.consanguinity ||
  optKinshipTriggersRecusal ctx.affinity ||
  ctx.guardianshipOrTrusteeship ||
  ctx.closeIntimacy ||
  ctx.greatAnimosity ||
  ctx.profitOrLossInterest

/-- **c. 1448 §1**: Consanguinity in ANY degree of the direct line (degree ≥ 1) mandates
abstention for every c. 1448 official. -/
theorem direct_line_consanguinity_always_triggers_recusal
    (off : RecusableOfficial) (deg : Nat) (hdeg : deg ≥ 1)
    (aff : Option KinshipRelation) (g i a p : Bool) :
    mustAbstainCan1448 off ⟨some ⟨.direct, deg⟩, aff, g, i, a, p⟩ = true := by
  simp [mustAbstainCan1448, optKinshipTriggersRecusal, kinshipTriggersRecusal, hdeg]

/-- **c. 1448 §1**: Affinity in the collateral line up to the 4th degree (e.g., brother-in-law
deg 2, uncle-in-law deg 3, first cousin-in-law deg 4) mandates abstention. -/
theorem collateral_affinity_up_to_4th_degree_triggers_recusal
    (off : RecusableOfficial) (deg : Nat) (hlo : deg ≥ 2) (hhi : deg ≤ 4)
    (cons : Option KinshipRelation) (g i a p : Bool) :
    mustAbstainCan1448 off ⟨cons, some ⟨.collateral, deg⟩, g, i, a, p⟩ = true := by
  simp [mustAbstainCan1448, optKinshipTriggersRecusal, kinshipTriggersRecusal, hlo, hhi]

/-- **c. 1448 §1 boundary**: Collateral consanguinity or affinity in the 5th degree or beyond
(`degree > 4`) does NOT by itself trigger c. 1448 recusal. -/
theorem collateral_kinship_beyond_4th_degree_does_not_trigger_recusal
    (off : RecusableOfficial) (deg : Nat) (hgt : deg > 4) :
    mustAbstainCan1448 off ⟨some ⟨.collateral, deg⟩, none, false, false, false, false⟩ = false := by
  have hnotle : ¬ (deg ≤ 4) := by omega
  simp [mustAbstainCan1448, optKinshipTriggersRecusal, kinshipTriggersRecusal, hnotle]

/-- **c. 1448 §§1–2**: Great animosity, close intimacy, guardianship/trusteeship, or financial
profit/loss interest each independently mandate abstention by judge, promoter, defender,
assessor, and auditor alike. -/
theorem non_kinship_conflicts_mandate_abstention (off : RecusableOfficial)
    (ctx : ConflictOfInterestContext)
    (h : ctx.guardianshipOrTrusteeship = true ∨ ctx.closeIntimacy = true ∨
         ctx.greatAnimosity = true ∨ ctx.profitOrLossInterest = true) :
    mustAbstainCan1448 off ctx = true := by
  rcases h with h' | h' | h' | h' <;> simp [mustAbstainCan1448, h']

/-- **c. 1448 §1 with `CanonLaw.romanConsanguinity`**: First cousins (`romanConsanguinity 2 2`,
collateral 4th degree) MUST recuse, whereas first cousins once removed
(`romanConsanguinity 2 3`, collateral 5th degree) are NOT barred by kinship alone. -/
theorem first_cousin_recuses_but_fifth_degree_does_not (off : RecusableOfficial) :
    mustAbstainCan1448 off ⟨romanConsanguinity 2 2, none, false, false, false, false⟩ = true ∧
    mustAbstainCan1448 off ⟨romanConsanguinity 2 3, none, false, false, false, false⟩ = false := by
  cases off <;> decide

/-- Origin of a judicial petition (*libellus*) initiating a canonical trial (**c. 1501**). -/
inductive PetitionInitiator where
  /-- No judicial petition was submitted. -/
  | noPetition
  /-- Proposed by a party who has a canonical interest in the case (c. 1501). -/
  | interestedParty
  /-- Proposed by the Promoter of Justice (c. 1501). -/
  | promoterOfJustice
  /-- Proposed by a stranger lacking any canonical standing/interest. -/
  | uninterestedStranger
  deriving DecidableEq, Repr, BEq

/-- **c. 1501 (*Nemo iudex sine actore*)**: A judge can take cognizance of a case iff a
canonical petition has been properly proposed by an interested party or the Promoter of
Justice. -/
def canJudgeCognizeCase (initiator : PetitionInitiator) (conformsToCanons : Bool) : Bool :=
  conformsToCanons &&
  match initiator with
  | .interestedParty | .promoterOfJustice => true
  | .noPetition | .uninterestedStranger => false

/-- **c. 1501 (*Nemo iudex sine actore*)**: Without a judicial petition, a judge can NEVER
adjudicate a case (and any resulting sentence suffers irremediable nullity under c. 1620 n. 4°). -/
theorem nemo_iudex_sine_actore (conforms : Bool) :
    canJudgeCognizeCase .noPetition conforms = false := by
  simp [canJudgeCognizeCase]

/-- **c. 1501**: A petition by an uninterested stranger cannot validly open a trial. -/
theorem uninterested_stranger_cannot_initiate_trial (conforms : Bool) :
    canJudgeCognizeCase .uninterestedStranger conforms = false := by
  simp [canJudgeCognizeCase]

/-- **c. 1526 §1**: Party who bears the burden of proof (*onus probandi incumbit ei qui
asserit*) in a contentious claim. -/
inductive LitigationSide where
  | petitioner
  | respondent
  deriving DecidableEq, Repr, BEq

/-- **c. 1526 §1**: The burden of proof always lies upon whichever party makes the assertion. -/
def burdenOfProofSide (assertingSide : LitigationSide) : LitigationSide := assertingSide

theorem burden_of_proof_on_asserter (side : LitigationSide) :
    burdenOfProofSide side = side := rfl

/-! ## Section 2: Witnesses, Confessional Seal Absolute Incapacity & Proofs (cc. 1547–1606, c. 1678 §3) -/

/-- Role or evidentiary source of a proposed witness in a canonical trial (**c. 1550**). -/
inductive WitnessSource where
  /-- Ordinary third-party witness testifying to non-confidential facts. -/
  | ordinaryThirdParty
  /-- Trial participant enumerated in **c. 1550 §2 n. 1°**: party, party representative,
  judge or assistant, advocate, or one who assists/assisted a party in the same case. -/
  | trialParticipantOrAdvocate
  /-- Knowledge obtained by a **priest** from **sacramental confession** (**c. 1550 §2 n. 2°**),
  parameterized by whether the penitent explicitly requested/consented to manifestation. -/
  | sacramentalConfessionToPriest (penitentRequestedRelease : Bool)
  /-- Information overheard or acquired by **anyone** in any way on the occasion of
  sacramental confession (**c. 1550 §2 n. 2°** sentence 2: cannot be accepted even as an
  indication of the truth). -/
  | overheardOnOccasionOfConfession
  deriving DecidableEq, Repr, BEq

/-- Proposed witness evaluation context (**c. 1550 §§1–2**). -/
structure WitnessProposal where
  /-- Physical person proposed as witness (uses `Person` from `CanonLaw.Basic`). -/
  person : Person
  /-- True iff the person suffers from feeble-mindedness / limited mental capacity
  (*mente debiles*, c. 1550 §1). -/
  isFeebleMinded : Bool
  /-- Source/role of the proposed testimony. -/
  source : WitnessSource
  /-- True iff the judge issued an explicit decree declaring it expedient to hear a minor
  under 14 or feeble-minded person (c. 1550 §1). -/
  judgeDecreedHearingExpedient : Bool
  deriving DecidableEq, Repr, BEq

/-- Admissibility and capacity classification of a proposed witness (**c. 1550 §§1–2**). -/
inductive WitnessCapacityStatus where
  /-- Capable and admissible as an ordinary witness. -/
  | admissible
  /-- Ordinarily excluded under c. 1550 §1 (age < 14 or feeble-minded), admitted solely
  by special judicial decree declaring the hearing expedient. -/
  | heardBySpecialJudicialDecree
  /-- Inadmissible under c. 1550 §1 (age < 14 or feeble-minded without judicial decree). -/
  | inadmissibleUnderCan1550_1
  /-- Strictly **INCAPABLE** under c. 1550 §2 n. 1° (party, judge, assistant, advocate). -/
  | incapableTrialParticipant
  /-- Strictly **INCAPABLE** under **c. 1550 §2 n. 2°**: priest regarding sacramental
  confession — absolute bar that CANNOT be waived even by the penitent's explicit request
  or by any judicial decree! -/
  | absolutelyIncapableConfessionalSeal
  /-- Strictly excluded under **c. 1550 §2 n. 2°** sentence 2: anything heard by anyone on
  the occasion of confession cannot be received **even as an indication of the truth**. -/
  | barredEvenAsIndicationOfTruth
  deriving DecidableEq, Repr, BEq

namespace WitnessCapacityStatus

/-- Returns `true` iff the witness may testify in the trial. -/
def canBeHeard : WitnessCapacityStatus → Bool
  | .admissible => true
  | .heardBySpecialJudicialDecree => true
  | _ => false

/-- Returns `true` iff the testimony may be admitted even as an *indicium veritatis*
(indication of the truth). False for all confessional-seal / occasion-of-confession matter. -/
def canServeEvenAsIndication : WitnessCapacityStatus → Bool
  | .absolutelyIncapableConfessionalSeal => false
  | .barredEvenAsIndicationOfTruth => false
  | _ => true

end WitnessCapacityStatus

/-- **c. 1550 §§1–2**: Evaluates canonical witness capacity and admissibility:
1. **c. 1550 §2 n. 2°** (highest-priority absolute lock):
   - A priest (`person.isPriestOrBishop = true`) regarding anything known from sacramental
     confession is **strictly incapable**, EVEN IF the penitent requests its release AND
     EVEN IF a judge tries to decree it expedient! (If a non-priest purports to hear a
     confession or overhears on the occasion of confession, c. 1550 §2 n. 2° sentence 2
     still bars it even as an indication of the truth!)
   - Anything heard by anyone in any way on the occasion of confession is barred even as
     an indication of the truth.
2. **c. 1550 §2 n. 1°**: Parties, judges, assistants, and advocates in the same case are
   incapable (cannot be overridden by a c. 1550 §1 expediency decree).
3. **c. 1550 §1**: Minors below age 14 (`person.age < 14`) or feeble-minded persons are
   inadmissible unless the judge decrees their hearing expedient. -/
def evaluateWitnessCapacity (w : WitnessProposal) : WitnessCapacityStatus :=
  match w.source with
  | .sacramentalConfessionToPriest _ =>
    if w.person.isPriestOrBishop then
      .absolutelyIncapableConfessionalSeal
    else
      .barredEvenAsIndicationOfTruth
  | .overheardOnOccasionOfConfession =>
    .barredEvenAsIndicationOfTruth
  | .trialParticipantOrAdvocate =>
    .incapableTrialParticipant
  | .ordinaryThirdParty =>
    if w.person.age < 14 || w.isFeebleMinded then
      if w.judgeDecreedHearingExpedient then
        .heardBySpecialJudicialDecree
      else
        .inadmissibleUnderCan1550_1
    else
      .admissible

/-- **c. 1550 §2 n. 2° (Confessional Seal Absolute Incapacity)**: A priest or bishop is
STRICTLY INCAPABLE as a witness regarding anything learned from sacramental confession —
**EVEN IF the penitent explicitly requests manifestation** and **EVEN IF a judge decrees
the hearing expedient**. -/
theorem priest_absolutely_incapable_on_confession_even_with_penitent_consent
    (p : Person) (hpriest : p.isPriestOrBishop = true)
    (feeble consent decree : Bool) :
    let w : WitnessProposal := ⟨p, feeble, .sacramentalConfessionToPriest consent, decree⟩
    evaluateWitnessCapacity w = .absolutelyIncapableConfessionalSeal ∧
    (evaluateWitnessCapacity w).canBeHeard = false ∧
    (evaluateWitnessCapacity w).canServeEvenAsIndication = false := by
  simp [evaluateWitnessCapacity, hpriest, WitnessCapacityStatus.canBeHeard,
    WitnessCapacityStatus.canServeEvenAsIndication]

/-- **c. 1550 §2 n. 2° sentence 2**: Anything heard by ANY person (lay or cleric) in any way
on the occasion of sacramental confession cannot be received **even as an indication of the
truth** (*ne ut indicium quidem veritatis*). -/
theorem occasion_of_confession_barred_even_as_indication
    (p : Person) (feeble decree : Bool) :
    let w : WitnessProposal := ⟨p, feeble, .overheardOnOccasionOfConfession, decree⟩
    evaluateWitnessCapacity w = .barredEvenAsIndicationOfTruth ∧
    (evaluateWitnessCapacity w).canBeHeard = false ∧
    (evaluateWitnessCapacity w).canServeEvenAsIndication = false := by
  simp [evaluateWitnessCapacity, WitnessCapacityStatus.canBeHeard,
    WitnessCapacityStatus.canServeEvenAsIndication]

/-- **c. 1550 §2 n. 1°**: Parties, judges, assistants, and advocates in the same case are
incapable as witnesses, regardless of any judicial expediency decree. -/
theorem trial_participants_incapable_as_witnesses (p : Person) (feeble decree : Bool) :
    evaluateWitnessCapacity ⟨p, feeble, .trialParticipantOrAdvocate, decree⟩ =
      .incapableTrialParticipant := rfl

/-- **c. 1550 §1**: A minor under 14 years of age is inadmissible as a witness without an
express judicial decree of expediency, and may be heard when such a decree is issued. -/
theorem minor_under_fourteen_witness_rules (p : Person) (hage : p.age < 14) (feeble : Bool) :
    evaluateWitnessCapacity ⟨p, feeble, .ordinaryThirdParty, false⟩ =
      .inadmissibleUnderCan1550_1 ∧
    evaluateWitnessCapacity ⟨p, feeble, .ordinaryThirdParty, true⟩ =
      .heardBySpecialJudicialDecree := by
  simp [evaluateWitnessCapacity, hage]

/-- **c. 1550 §1 boundary**: A witness aged 14 or older of sound mind testifying as an
ordinary third party is directly admissible without needing a special decree. -/
theorem witness_age_fourteen_sound_mind_admissible (p : Person) (hage : p.age ≥ 14)
    (decree : Bool) :
    evaluateWitnessCapacity ⟨p, false, .ordinaryThirdParty, decree⟩ = .admissible := by
  have hnotlt : ¬ (p.age < 14) := by omega
  simp [evaluateWitnessCapacity, hnotlt]

/-- **c. 1550 §2 n. 2° contrast**: The exact same adult priest is admissible as a witness
for ordinary non-confessional facts, yet STRICTLY INCAPABLE regarding anything learned in
sacramental confession even if the penitent consents. -/
theorem priest_admissible_for_ordinary_facts_but_incapable_for_confession
    (p : Person) (hpriest : p.isPriestOrBishop = true) (hage : p.age ≥ 14) :
    evaluateWitnessCapacity ⟨p, false, .ordinaryThirdParty, false⟩ = .admissible ∧
    evaluateWitnessCapacity ⟨p, false, .sacramentalConfessionToPriest true, true⟩ =
      .absolutelyIncapableConfessionalSeal := by
  exact ⟨witness_age_fourteen_sound_mind_admissible p hage false,
    (priest_absolutely_incapable_on_confession_even_with_penitent_consent p hpriest false true true).1⟩

/-! ### Single Witness Rule (c. 1573) & Mandatory Experts (c. 1574, 2015 *Mitis Iudex* c. 1678 §3) -/

/-- Witness-count and evidentiary qualification profile for evaluating **c. 1573**. -/
structure WitnessProofProfile where
  /-- Number of credible, concordant witnesses testifying to the fact. -/
  credibleWitnessCount : Nat
  /-- True iff a single witness is a **qualified witness** testifying to matters done
  *ex officio* (c. 1573). -/
  qualifiedWitnessExOfficio : Bool
  /-- True iff the **circumstances of things and persons** (*rerum et personarum adiuncta*)
  corroborate full proof (c. 1573). -/
  circumstancesSuggestFullProof : Bool
  deriving DecidableEq, Repr, BEq

/-- **c. 1573**: Determines whether witness testimony can produce **full proof**
(*plena probatio*):
- Zero witnesses cannot produce witness proof.
- Two or more credible concordant witnesses can produce full proof.
- A **single witness** CANNOT produce full proof UNLESS it is a qualified witness deposing
  to matters done *ex officio*, OR circumstances of things and persons suggest otherwise. -/
def canProduceFullWitnessProof (wp : WitnessProofProfile) : Bool :=
  if wp.credibleWitnessCount ≥ 2 then
    true
  else if wp.credibleWitnessCount = 1 then
    wp.qualifiedWitnessExOfficio || wp.circumstancesSuggestFullProof
  else
    false

/-- **c. 1573 (*Testis unus, testis nullus* qualified rule)**: The uncorroborated deposition
of a single ordinary (non-*ex officio*) witness CANNOT produce full proof. -/
theorem single_ordinary_witness_cannot_produce_full_proof :
    canProduceFullWitnessProof ⟨1, false, false⟩ = false := rfl

/-- **c. 1573 exceptions**: A single witness CAN produce full proof iff either it is a
qualified witness deposing *ex officio* OR circumstances of things and persons suggest
otherwise. -/
theorem single_witness_full_proof_iff (qual circ : Bool) :
    canProduceFullWitnessProof ⟨1, qual, circ⟩ = true ↔ qual = true ∨ circ = true := by
  cases qual <;> cases circ <;> simp [canProduceFullWitnessProof]

/-- Ground of a marriage nullity or contentious case for checking mandatory expert
examination (**c. 1574**, **2015 *Mitis Iudex* c. 1678 §3**). -/
inductive ExpertCaseGround where
  /-- Marriage nullity due to **impotence** (c. 1084; mandatory expert under c. 1678 §3). -/
  | marriageImpotence
  /-- Marriage nullity due to **defect of consent from mental illness / psychological anomaly**
  (c. 1095; mandatory expert under c. 1678 §3). -/
  | marriageMentalIllnessConsentDefect
  /-- Other marriage nullity ground (e.g., simulation, force/fear, age impediment). -/
  | marriageOtherGround
  /-- Non-matrimonial case where law or judge requires expert opinion (c. 1574). -/
  | otherCaseLawOrJudgeRequiresExpert
  /-- Ordinary case where no expert is required by law or judge. -/
  | ordinaryNoExpertRequired
  deriving DecidableEq, Repr, BEq

/-- **c. 1574 & 2015 *Mitis Iudex* c. 1678 §3**: Determines whether the judge MUST employ
one or more experts (*periti*). For impotence or mental-illness consent defects in marriage
nullity cases, an expert is mandatory UNLESS clearly evident from the circumstances that
doing so would be useless. -/
def requiresExpertOpinion (ground : ExpertCaseGround)
    (manifestlyUselessFromCircumstances : Bool) : Bool :=
  match ground with
  | .marriageImpotence | .marriageMentalIllnessConsentDefect =>
    !manifestlyUselessFromCircumstances
  | .otherCaseLawOrJudgeRequiresExpert => true
  | .marriageOtherGround | .ordinaryNoExpertRequired => false

/-- **2015 *Mitis Iudex* c. 1678 §3**: In marriage nullity cases for impotence or mental
illness / psychological consent defect, the judge MUST employ an expert whenever not
manifestly useless. -/
theorem can1678_3_mandates_expert_for_impotence_and_mental_illness :
    requiresExpertOpinion .marriageImpotence false = true ∧
    requiresExpertOpinion .marriageMentalIllnessConsentDefect false = true := by
  decide

/-- **2015 *Mitis Iudex* c. 1678 §3 proviso**: Where expert examination is manifestly
useless from the circumstances, the c. 1678 §3 obligation is dispensed. -/
theorem can1678_3_dispensed_when_manifestly_useless :
    requiresExpertOpinion .marriageImpotence true = false ∧
    requiresExpertOpinion .marriageMentalIllnessConsentDefect true = false := by
  decide

/-! ### Publication of the Acts Under Pain of Nullity (c. 1598 §1) -/

/-- Record of the publication of trial acts under **c. 1598 §1**. -/
structure PublicationOfActsState where
  /-- True iff the judge issued a decree permitting parties and advocates to inspect
  unpublished acts at the tribunal chancery (c. 1598 §1). -/
  decreePermittedInspection : Bool
  /-- True iff a specific act was withheld from inspection. -/
  specificActWithheld : Bool
  /-- True iff the case pertains to the public good AND withholding avoids a most grave
  danger (*gravissima pericula*, c. 1598 §1). -/
  publicGoodMostGraveDanger : Bool
  /-- True iff the parties' right of defense remained intact notwithstanding any withheld
  act (c. 1598 §1; cf. c. 1620 n. 7°). -/
  rightOfDefenseIntact : Bool
  deriving DecidableEq, Repr, BEq

/-- **c. 1598 §1**: Evaluates the validity of the publication of acts (*sub poena nullitatis*):
1. Omitting the decree permitting inspection of acts causes **nullity** (`.invalid`).
2. Withholding an act is valid ONLY in a public-good case to avoid a most grave danger AND
   ONLY when the right of defense remains intact. -/
def evaluatePublicationOfActs (s : PublicationOfActsState) : Validity :=
  if !s.decreePermittedInspection then
    .invalid
  else if !s.rightOfDefenseIntact then
    .invalid
  else if s.specificActWithheld && !s.publicGoodMostGraveDanger then
    .invalid
  else
    .valid

/-- **c. 1598 §1**: Failing to permit parties and advocates to inspect unpublished acts
renders the proceedings **INVALID** (under pain of nullity). -/
theorem omitting_publication_of_acts_invalid (withheld danger defense : Bool) :
    evaluatePublicationOfActs ⟨false, withheld, danger, defense⟩ = .invalid := rfl

/-- **c. 1598 §1 & c. 1620 n. 7°**: Even in a public-good case facing a most grave danger,
withholding an act in a way that impairs the right of defense is **INVALID**. -/
theorem withholding_act_violating_defense_invalid (permitted withheld danger : Bool) :
    evaluatePublicationOfActs ⟨permitted, withheld, danger, false⟩ = .invalid := by
  cases permitted <;> simp [evaluatePublicationOfActs]

/-- **c. 1598 §1**: Public-good withholding of a specific act to avoid a most grave danger
is valid when inspection of acts was decreed and the right of defense remains intact. -/
theorem public_good_grave_danger_redaction_valid_if_defense_intact :
    evaluatePublicationOfActs ⟨true, true, true, true⟩ = .valid := rfl

/-! ## Section 3: Appeals, *Restitutio in Integrum* & Oral Process Limits (cc. 1628–1670, c. 1691 §2) -/

/-- Classification of a judicial ruling for determining appealability under **c. 1629 nn. 1°–5°**. -/
inductive RulingAppealCategory where
  /-- Standard appealable definitive sentence (or interlocutory sentence with definitive force). -/
  | ordinaryDefinitiveSentence
  /-- **c. 1629 n. 1°**: Sentence of the Supreme Pontiff or of the Apostolic Signatura. -/
  | supremePontiffOrSignatura
  /-- **c. 1629 n. 2°**: Sentence tainted with defect of nullity, parameterized by whether
  the appeal is joined with a complaint of nullity under c. 1625. -/
  | nullSentence (joinedWithComplaintOfNullity : Bool)
  /-- **c. 1629 n. 3°**: Sentence that has passed into *res iudicata*. -/
  | resIudicataSentence
  /-- **c. 1629 n. 4°**: Decree or interlocutory sentence without force of a definitive
  sentence, parameterized by whether joined with appeal from the definitive sentence. -/
  | nonDefinitiveInterlocutory (joinedWithDefinitiveAppeal : Bool)
  /-- **c. 1629 n. 5°**: Sentence or decree in a case where law prescribes settlement with
  utmost expedition (*expeditissime*). -/
  | expeditissimeMatter
  deriving DecidableEq, Repr, BEq

/-- **c. 1629 nn. 1°–5°**: Returns `true` iff ordinary judicial appeal lies from the ruling. -/
def isAppealAllowedCan1629 : RulingAppealCategory → Bool
  | .ordinaryDefinitiveSentence => true
  | .supremePontiffOrSignatura => false
  | .nullSentence joined => joined
  | .resIudicataSentence => false
  | .nonDefinitiveInterlocutory joined => joined
  | .expeditissimeMatter => false

/-- **c. 1629 n. 1° & n. 3° & n. 5°**: No appeal ever lies from a sentence of the Supreme
Pontiff or Apostolic Signatura, a *res iudicata* sentence, or an *expeditissime* matter. -/
theorem can1629_absolute_no_appeal_categories :
    isAppealAllowedCan1629 .supremePontiffOrSignatura = false ∧
    isAppealAllowedCan1629 .resIudicataSentence = false ∧
    isAppealAllowedCan1629 .expeditissimeMatter = false := by
  decide

/-- **c. 1629 n. 2° & n. 4°**: Standalone appeal from a null sentence or non-definitive
interlocutory decree is barred, but becomes admissible when properly joined (c. 1625 /
definitive appeal). -/
theorem can1629_conditional_joinder_exceptions :
    isAppealAllowedCan1629 (.nullSentence false) = false ∧
    isAppealAllowedCan1629 (.nullSentence true) = true ∧
    isAppealAllowedCan1629 (.nonDefinitiveInterlocutory false) = false ∧
    isAppealAllowedCan1629 (.nonDefinitiveInterlocutory true) = true := by
  decide

/-- **c. 1630 §1**: Peremptory time limit for introducing an appeal before the *a quo* judge:
**15 useful days**. -/
def appealIntroductionWindowUsefulDays : Nat := 15

/-- **c. 1633 §1**: Statutory time limit for prosecuting an appeal before the *ad quem* judge:
**1 month** (`30` days, per c. 202 §1), unless the *a quo* judge established a longer time. -/
def appealProsecutionDefaultDays : Nat := 30

/-- Procedural record of a judicial appeal under **cc. 1629, 1630 §1, 1633 §1, 1638**. -/
structure JudicialAppealRecord where
  /-- Category of the challenged ruling (c. 1629). -/
  rulingCategory : RulingAppealCategory
  /-- Useful days elapsed from publication notice until appeal was introduced before the
  *a quo* judge (must be `≤ 15`, c. 1630 §1). -/
  introductionUsefulDays : Nat
  /-- Days elapsed from introduction until prosecution before the *ad quem* judge. -/
  prosecutionDays : Nat
  /-- Optional longer prosecution period established by the *a quo* judge (c. 1633 §1). -/
  extendedProsecutionDays : Option Nat
  /-- True iff the law expressly provides an exception excluding suspensive effect (c. 1638). -/
  statutoryNonSuspensiveException : Bool
  deriving DecidableEq, Repr, BEq

/-- Effective prosecution deadline in days under c. 1633 §1 (`max 30 ext` if extended). -/
def JudicialAppealRecord.effectiveProsecutionDeadline (a : JudicialAppealRecord) : Nat :=
  match a.extendedProsecutionDays with
  | none => appealProsecutionDefaultDays
  | some d => if d > appealProsecutionDefaultDays then d else appealProsecutionDefaultDays

/-- Status of a judicial appeal (**cc. 1629–1638**). -/
inductive AppealStatus where
  /-- Validly introduced and prosecuted; suspends execution of the sentence (c. 1638). -/
  | validSuspensive
  /-- Validly introduced and prosecuted, without suspensive effect due to express statutory
  exception (c. 1638). -/
  | validDevolutiveOnly
  /-- Barred by c. 1629 (non-appealable ruling). -/
  | barredByCan1629
  /-- Deserted/untimely because introduction exceeded 15 useful days (c. 1630 §1). -/
  | untimelyIntroduction
  /-- Deserted because prosecution exceeded 1 month / extended deadline (c. 1633 §1). -/
  | desertedUntimelyProsecution
  deriving DecidableEq, Repr, BEq

/-- **cc. 1629, 1630 §1, 1633 §1, 1638**: Evaluates the validity and suspensive effect of
a judicial appeal. -/
def evaluateJudicialAppeal (a : JudicialAppealRecord) : AppealStatus :=
  if !isAppealAllowedCan1629 a.rulingCategory then
    .barredByCan1629
  else if a.introductionUsefulDays > appealIntroductionWindowUsefulDays then
    .untimelyIntroduction
  else if a.prosecutionDays > a.effectiveProsecutionDeadline then
    .desertedUntimelyProsecution
  else if a.statutoryNonSuspensiveException then
    .validDevolutiveOnly
  else
    .validSuspensive

/-- **cc. 1630 §1, 1633 §1, 1638**: An appeal from an ordinary definitive sentence
introduced within 15 useful days and prosecuted within 1 month (`30` days), absent a
statutory exception, is valid and **suspends execution** of the sentence. -/
theorem timely_appeal_suspends_execution (introDays prosDays : Nat)
    (hintro : introDays ≤ 15) (hpros : prosDays ≤ 30) :
    evaluateJudicialAppeal ⟨.ordinaryDefinitiveSentence, introDays, prosDays, none, false⟩ =
      .validSuspensive := by
  have h1 : ¬ (introDays > 15) := by omega
  have h2 : ¬ (prosDays > 30) := by omega
  simp [evaluateJudicialAppeal, isAppealAllowedCan1629,
    appealIntroductionWindowUsefulDays, JudicialAppealRecord.effectiveProsecutionDeadline,
    appealProsecutionDefaultDays, h1, h2]

/-- **c. 1630 §1**: Introducing an appeal after 15 useful days fails even if prosecuted promptly. -/
theorem appeal_after_15_useful_days_untimely (introDays prosDays : Nat) (hlate : introDays > 15)
    (ext : Option Nat) (nonSusp : Bool) :
    evaluateJudicialAppeal ⟨.ordinaryDefinitiveSentence, introDays, prosDays, ext, nonSusp⟩ =
      .untimelyIntroduction := by
  simp [evaluateJudicialAppeal, isAppealAllowedCan1629,
    appealIntroductionWindowUsefulDays, hlate]

/-- **c. 1633 §1**: Failing to prosecute an appeal within 1 month (`30` days, when no longer
term was set by the *a quo* judge) results in desertion of the appeal. -/
theorem appeal_unprosecuted_after_one_month_deserted (introDays prosDays : Nat)
    (hintro : introDays ≤ 15) (hlate : prosDays > 30) (nonSusp : Bool) :
    evaluateJudicialAppeal ⟨.ordinaryDefinitiveSentence, introDays, prosDays, none, nonSusp⟩ =
      .desertedUntimelyProsecution := by
  have h1 : ¬ (introDays > 15) := by omega
  simp [evaluateJudicialAppeal, isAppealAllowedCan1629,
    appealIntroductionWindowUsefulDays, JudicialAppealRecord.effectiveProsecutionDeadline,
    appealProsecutionDefaultDays, h1, hlate]

/-! ### *Restitutio in Integrum* (cc. 1645–1646) -/

/-- All **5 grounds** establishing manifest injustice for *restitutio in integrum* against a
*res iudicata* sentence under **c. 1645 §2 nn. 1°–5°**. -/
inductive RestitutioGround where
  /-- c. 1645 §2 n. 1°: Sentence so based on proofs subsequently discovered to be false that
  without them the dispositive part cannot stand. -/
  | basedOnFalseProofs
  /-- c. 1645 §2 n. 2°: Documents subsequently revealed that undoubtedly prove new facts
  demanding a contrary decision. -/
  | newlyDiscoveredDecisiveDocuments
  /-- c. 1645 §2 n. 3°: Sentence rendered through deceit/fraud of one party to the harm of
  the other. -/
  | fraudOfOpposingParty
  /-- c. 1645 §2 n. 4°: Prescript of a law that is NOT merely procedural was evidently neglected. -/
  | evidentNeglectOfNonProceduralLaw
  /-- c. 1645 §2 n. 5°: Sentence runs counter to a preceding decision that became *res iudicata*. -/
  | contraryToPrecedingResIudicata
  deriving DecidableEq, Repr, BEq

/-- Complete enumeration of all 5 grounds of c. 1645 §2. -/
def allRestitutioGrounds : List RestitutioGround :=
  [ .basedOnFalseProofs
  , .newlyDiscoveredDecisiveDocuments
  , .fraudOfOpposingParty
  , .evidentNeglectOfNonProceduralLaw
  , .contraryToPrecedingResIudicata ]

theorem restitutio_grounds_count : allRestitutioGrounds.length = 5 := rfl

theorem every_restitutio_ground_enumerated (g : RestitutioGround) :
    g ∈ allRestitutioGrounds := by
  cases g <;> simp [allRestitutioGrounds]

/-- Competent forum to receive a petition for *restitutio in integrum* (**c. 1646 §§1–2**). -/
inductive RestitutioForum where
  /-- Judge who rendered the sentence (c. 1646 §1, for c. 1645 §2 nn. 1°–3°). -/
  | judgeWhoRenderedSentence
  /-- Appellate tribunal (c. 1646 §2, for c. 1645 §2 nn. 4°–5°). -/
  | appellateTribunal
  deriving DecidableEq, Repr, BEq

/-- **c. 1646 §§1–2**: Determines the competent forum for a *restitutio in integrum* petition. -/
def requiredRestitutioForum : RestitutioGround → RestitutioForum
  | .basedOnFalseProofs => .judgeWhoRenderedSentence
  | .newlyDiscoveredDecisiveDocuments => .judgeWhoRenderedSentence
  | .fraudOfOpposingParty => .judgeWhoRenderedSentence
  | .evidentNeglectOfNonProceduralLaw => .appellateTribunal
  | .contraryToPrecedingResIudicata => .appellateTribunal

/-- **c. 1646 §§1–2**: Statutory time limit for proposing *restitutio in integrum*: **3 months**. -/
def restitutioWindowMonths : Nat := 3

/-- Petition for *restitutio in integrum* against a *res iudicata* sentence (**cc. 1645–1646**). -/
structure RestitutioRequest where
  /-- True iff the challenged sentence has actually passed into *res iudicata* (c. 1645 §1). -/
  sentenceIsResIudicata : Bool
  /-- Ground of manifest injustice alleged (c. 1645 §2 nn. 1°–5°). -/
  ground : RestitutioGround
  /-- Forum to which the petition was submitted (c. 1646 §§1–2). -/
  submittedForum : RestitutioForum
  /-- The aggrieved party (uses `Person.isMinor` for c. 1646 §3 tolling). -/
  aggrievedParty : Person
  /-- Months elapsed from the statutory trigger (discovery of ground for nn. 1°–3° or
  delayed n. 5°; publication notice for n. 4°/known n. 5°; c. 1646 §§1–2). -/
  monthsSinceTrigger : Nat
  deriving DecidableEq, Repr, BEq

/-- **cc. 1645–1646**: Evaluates whether a petition for *restitutio in integrum* is admissible:
1. Requires a *res iudicata* sentence (c. 1645 §1).
2. Requires submission to the competent forum (*a quo* judge for nn. 1°–3°, appellate
   tribunal for nn. 4°–5°; c. 1646 §§1–2).
3. Requires filing within **3 months** — EXCEPT that the 3-month limit does NOT run while
   the aggrieved party is a **minor** (`age < 18`, c. 1646 §3)! -/
def admissibleForRestitutioInIntegrum (req : RestitutioRequest) : Bool :=
  req.sentenceIsResIudicata &&
  decide (req.submittedForum = requiredRestitutioForum req.ground) &&
  (req.aggrievedParty.isMinor || decide (req.monthsSinceTrigger ≤ restitutioWindowMonths))

/-- **c. 1646 §§1–2**: For a major (adult, age ≥ 18), filing *restitutio in integrum* after
3 months is barred. -/
theorem restitutio_adult_barred_after_three_months (req : RestitutioRequest)
    (hmajor : req.aggrievedParty.age ≥ 18) (hlate : req.monthsSinceTrigger > 3) :
    admissibleForRestitutioInIntegrum req = false := by
  have hnotMinor : req.aggrievedParty.isMinor = false := by
    have hnotlt : ¬ (req.aggrievedParty.age < 18) := by omega
    simp [Person.isMinor, hnotlt]
  have hnotle : ¬ (req.monthsSinceTrigger ≤ 3) := by omega
  simp [admissibleForRestitutioInIntegrum, restitutioWindowMonths, hnotMinor, hnotle]

/-- **c. 1646 §3 (Minor Tolling)**: As long as the aggrieved party is a minor (`age < 18`),
the 3-month deadline does NOT run — even if many months have elapsed since the trigger! -/
theorem restitutio_minor_tolls_three_month_limit
    (g : RestitutioGround) (p : Person) (hminor : p.age < 18) (months : Nat) :
    admissibleForRestitutioInIntegrum ⟨true, g, requiredRestitutioForum g, p, months⟩ = true := by
  have hm : p.isMinor = true := by simp [Person.isMinor, hminor]
  simp [admissibleForRestitutioInIntegrum, hm]

/-- **c. 1645 §1**: *Restitutio in integrum* lies ONLY against a sentence that has passed
into *res iudicata* (status-of-persons cases that never become *res iudicata* use c. 1644
*nova propositio causae* instead). -/
theorem restitutio_requires_res_iudicata (req : RestitutioRequest)
    (hnot : req.sentenceIsResIudicata = false) :
    admissibleForRestitutioInIntegrum req = false := by
  simp [admissibleForRestitutioInIntegrum, hnot]

/-- **c. 1646 §§1–2 forum split**: Filing a c. 1645 §2 n. 4° (substantive-law neglect)
petition before the *a quo* judge instead of the appellate tribunal is inadmissible. -/
theorem restitutio_substantive_law_neglect_requires_appellate_tribunal
    (p : Person) (months : Nat) :
    admissibleForRestitutioInIntegrum
      ⟨true, .evidentNeglectOfNonProceduralLaw, .judgeWhoRenderedSentence, p, months⟩ = false := by
  simp [admissibleForRestitutioInIntegrum, requiredRestitutioForum]

/-! ### Oral Contentious Process Limits (c. 1656 §§1–2, 2015 *Mitis Iudex* c. 1691 §2) -/

/-- Type of canonical case for checking eligibility for the oral contentious process
(**cc. 1656 §§1–2, 1691 §2, 1693 §1, 1710, 1728**). -/
inductive OralProcessCaseKind where
  /-- Ordinary contentious case not excluded by law (c. 1656 §1). -/
  | ordinaryContentious
  /-- Separation of spouses (permitted in oral process unless party or Promoter of Justice
  demands ordinary contentious process, c. 1693 §1). -/
  | separationOfSpouses
  /-- **Marriage nullity** — strictly EXCLUDED from oral contentious process
  (**2015 *Mitis Iudex* c. 1691 §2**; former c. 1690). -/
  | marriageNullity
  /-- **Sacred ordination nullity** — excluded from oral contentious process (c. 1710). -/
  | sacredOrdinationNullity
  /-- **Penal trial** — governed by special penal procedure (cc. 1717–1731), excluded from
  oral contentious process. -/
  | penalTrial
  deriving DecidableEq, Repr, BEq

namespace OralProcessCaseKind

/-- Returns `true` iff the case kind is NOT excluded by law from the oral contentious process. -/
def permittedByLaw : OralProcessCaseKind → Bool
  | .ordinaryContentious => true
  | .separationOfSpouses => true
  | .marriageNullity => false
  | .sacredOrdinationNullity => false
  | .penalTrial => false

end OralProcessCaseKind

/-- Outcome of using the oral contentious process under **c. 1656 §§1–2** and **c. 1691 §2**. -/
inductive OralProcessEvaluation where
  /-- Validly conducted in the oral contentious process (c. 1656 §1). -/
  | validOralProcess
  /-- Ordinary contentious process required because a party (or Promoter of Justice in
  separation cases) requested the ordinary contentious process (cc. 1656 §1, 1693 §1). -/
  | mustUseOrdinaryProcessByRequest
  /-- **NULLITY OF JUDICIAL ACTS** (**c. 1656 §2**): oral contentious process was used
  outside the cases permitted by law (e.g., marriage nullity contrary to c. 1691 §2)! -/
  | actsNullExcludedByLaw
  deriving DecidableEq, Repr, BEq

/-- **c. 1656 §§1–2 & 2015 *Mitis Iudex* c. 1691 §2**: Evaluates the legal effect of
employing the oral contentious process. -/
def evaluateOralContentiousProcess (kind : OralProcessCaseKind)
    (partyRequestedOrdinaryProcess : Bool) : OralProcessEvaluation :=
  if !kind.permittedByLaw then
    .actsNullExcludedByLaw
  else if partyRequestedOrdinaryProcess then
    .mustUseOrdinaryProcessByRequest
  else
    .validOralProcess

/-- Validity projection of `OralProcessEvaluation`: using the oral process in an excluded
case renders all judicial acts **NULL** (`.invalid`, **c. 1656 §2**). -/
def OralProcessEvaluation.actsValidity : OralProcessEvaluation → Validity
  | .validOralProcess => .valid
  | .mustUseOrdinaryProcessByRequest => .valid
  | .actsNullExcludedByLaw => .invalid

/-- **c. 1656 §2 & 2015 *Mitis Iudex* c. 1691 §2**: Marriage nullity cases are strictly
excluded from the oral contentious process; attempting to try marriage nullity orally
renders the judicial acts **NULL** (`.invalid`), even if neither party requested the
ordinary process! -/
theorem marriage_nullity_oral_process_acts_null (partyReq : Bool) :
    evaluateOralContentiousProcess .marriageNullity partyReq = .actsNullExcludedByLaw ∧
    (evaluateOralContentiousProcess .marriageNullity partyReq).actsValidity = .invalid := by
  simp [evaluateOralContentiousProcess, OralProcessCaseKind.permittedByLaw,
    OralProcessEvaluation.actsValidity]

/-- **c. 1656 §2 & c. 1710**: Sacred ordination nullity and penal trials are likewise barred
from the oral contentious process under pain of nullity of acts. -/
theorem ordination_and_penal_oral_process_acts_null (partyReq : Bool) :
    evaluateOralContentiousProcess .sacredOrdinationNullity partyReq = .actsNullExcludedByLaw ∧
    evaluateOralContentiousProcess .penalTrial partyReq = .actsNullExcludedByLaw := by
  simp [evaluateOralContentiousProcess, OralProcessCaseKind.permittedByLaw]

/-- **c. 1693 §1 vs. c. 1691 §2 contrast**: Separation of spouses CAN validly use the oral
contentious process when no party/Promoter requests the ordinary process, whereas marriage
nullity NEVER can. -/
theorem separation_vs_marriage_nullity_oral_process_contrast :
    evaluateOralContentiousProcess .separationOfSpouses false = .validOralProcess ∧
    evaluateOralContentiousProcess .marriageNullity false = .actsNullExcludedByLaw := by
  decide

/-! ## Section 4: Penal Trial & Extrajudicial Decree Limits (cc. 1717–1731, c. 1342 §2) -/

/-- Duration/nature of a canonical penalty for determining whether an extrajudicial decree
is permitted under **c. 1342 §§1–2**. -/
inductive PenaltyProcedureNature where
  /-- Perpetual expiatory penalty (e.g., dismissal from the clerical state, perpetual
  deprivation of office; strictly barred from extrajudicial decree under **c. 1342 §2**). -/
  | perpetualPenalty
  /-- Non-perpetual penalty whose establishing law or precept forbids application by decree
  (**c. 1342 §2**). -/
  | temporaryDecreeForbiddenByLaw
  /-- Non-perpetual penalty not forbidden by law from being applied by decree (c. 1342 §1). -/
  | temporaryDecreePermittedByLaw
  deriving DecidableEq, Repr, BEq

/-- Procedural track chosen by the Ordinary to impose or declare a penalty (**cc. 1342, 1718**). -/
inductive PenalProcessTrack where
  /-- Formal judicial penal trial (cc. 1721–1728). -/
  | judicialPenalTrial
  /-- Extrajudicial administrative decree (c. 1342 §1, c. 1720). -/
  | extrajudicialDecree
  deriving DecidableEq, Repr, BEq

/-- Full procedural record for imposing or declaring a penalty (**cc. 1342, 1717–1728**). -/
structure PenalProcedureRecord where
  /-- Nature of the penalty sought (c. 1342 §2). -/
  penaltyNature : PenaltyProcedureNature
  /-- Track used: judicial penal trial vs. extrajudicial decree. -/
  track : PenalProcessTrack
  /-- True iff preliminary investigation (*investigatio praevia*) was conducted OR was
  entirely superfluous (c. 1717 §1). -/
  preliminaryInvestigationDoneOrSuperfluous : Bool
  /-- True iff the person who conducted the preliminary investigation is acting as judge
  in the judicial trial (prohibited by c. 1717 §3; cf. c. 1447). -/
  investigatorActingAsJudge : Bool
  /-- For extrajudicial track: true iff just causes preclude a judicial trial (c. 1342 §1)
  AND c. 1720 safeguards (notifying accused, defense opportunity, two assessors) were kept. -/
  justCausesAndCan1720SafeguardsMet : Bool
  /-- For judicial track: true iff the accused had an advocate (self-appointed or appointed
  *ex officio* by the judge before joinder of issue, **c. 1723**). -/
  accusedHasAdvocate : Bool
  /-- For judicial track: true iff the accused (or advocate/procurator) was afforded the
  inviolable right to write or speak **last** (**c. 1725**). -/
  accusedAllowedToSpeakLast : Bool
  /-- For judicial track: true iff the accused was unlawfully placed under oath or coerced
  to confess the delict (prohibited by **c. 1728 §2**). -/
  accusedPutUnderOathOrCoerced : Bool
  deriving DecidableEq, Repr, BEq

/-- Outcome of evaluating a penal procedure under **cc. 1342 §§1–2, 1717–1728**. -/
inductive PenalProcedureOutcome where
  /-- Penal procedure satisfies all statutory preconditions and defense safeguards. -/
  | validProcedure
  /-- Violated **c. 1342 §2**: perpetual penalty (or decree-forbidden penalty) CANNOT be
  imposed or declared by extrajudicial decree — a judicial penal trial is mandatory! -/
  | barredPerpetualOrForbiddenByDecree
  /-- Missing mandatory preliminary investigation (*investigatio praevia*, c. 1717 §1). -/
  | missingPreliminaryInvestigation
  /-- Violated **c. 1717 §3**: the preliminary investigator cannot act as judge in the
  subsequent judicial penal trial. -/
  | investigatorDisqualifiedAsJudge
  /-- Missing just causes or c. 1720 defense/two-assessors safeguards for extrajudicial decree. -/
  | invalidExtrajudicialDecree
  /-- Violated **c. 1723**: accused lacked mandatory advocate in the judicial penal trial. -/
  | missingMandatoryAdvocate
  /-- Violated **c. 1725**: accused was denied the inviolable right to write or speak last. -/
  | deniedRightToSpeakLast
  /-- Violated **c. 1728 §2**: accused was unlawfully subjected to oath or coerced confession. -/
  | unlawfulOathOnAccused
  deriving DecidableEq, Repr, BEq

/-- **cc. 1342 §§1–2, 1717–1728**: Evaluates the canonical legitimacy of a penal process. -/
def evaluatePenalProcedure (r : PenalProcedureRecord) : PenalProcedureOutcome :=
  if !r.preliminaryInvestigationDoneOrSuperfluous then
    .missingPreliminaryInvestigation
  else
    match r.track with
    | .extrajudicialDecree =>
      match r.penaltyNature with
      | .perpetualPenalty | .temporaryDecreeForbiddenByLaw =>
        .barredPerpetualOrForbiddenByDecree
      | .temporaryDecreePermittedByLaw =>
        if r.justCausesAndCan1720SafeguardsMet then .validProcedure
        else .invalidExtrajudicialDecree
    | .judicialPenalTrial =>
      if r.investigatorActingAsJudge then
        .investigatorDisqualifiedAsJudge
      else if !r.accusedHasAdvocate then
        .missingMandatoryAdvocate
      else if !r.accusedAllowedToSpeakLast then
        .deniedRightToSpeakLast
      else if r.accusedPutUnderOathOrCoerced then
        .unlawfulOathOnAccused
      else
        .validProcedure

/-- **c. 1342 §2**: Perpetual penalties (such as dismissal from the clerical state) can NEVER
be imposed or declared by extrajudicial decree, even if preliminary investigation and c. 1720
safeguards were observed! -/
theorem perpetual_penalty_barred_from_extrajudicial_decree
    (invJudge just1720 adv last oath : Bool) :
    evaluatePenalProcedure
      ⟨.perpetualPenalty, .extrajudicialDecree, true, invJudge, just1720, adv, last, oath⟩ =
      .barredPerpetualOrForbiddenByDecree := rfl

/-- **c. 1342 §2**: A perpetual penalty can ONLY be validly imposed via a formal **judicial
penal trial** (never by extrajudicial decree). -/
theorem perpetual_penalty_valid_only_via_judicial_trial (r : PenalProcedureRecord)
    (hperp : r.penaltyNature = .perpetualPenalty)
    (hvalid : evaluatePenalProcedure r = .validProcedure) :
    r.track = .judicialPenalTrial := by
  cases htr : r.track
  · rfl
  · cases hinv : r.preliminaryInvestigationDoneOrSuperfluous <;>
      simp [evaluatePenalProcedure, hperp, htr, hinv] at hvalid

/-- **c. 1717 §1**: Proceeding without a preliminary investigation (when not superfluous)
invalidates the initiation of either track. -/
theorem missing_preliminary_investigation_bars_penal_process (r : PenalProcedureRecord)
    (hno : r.preliminaryInvestigationDoneOrSuperfluous = false) :
    evaluatePenalProcedure r = .missingPreliminaryInvestigation := by
  simp [evaluatePenalProcedure, hno]

/-- **c. 1717 §3**: The person who conducted the preliminary investigation CANNOT act as
judge if a judicial penal process follows. -/
theorem preliminary_investigator_cannot_judge_penal_trial (r : PenalProcedureRecord)
    (hpre : r.preliminaryInvestigationDoneOrSuperfluous = true)
    (htr : r.track = .judicialPenalTrial)
    (hinv : r.investigatorActingAsJudge = true) :
    evaluatePenalProcedure r = .investigatorDisqualifiedAsJudge := by
  simp [evaluatePenalProcedure, hpre, htr, hinv]

/-- **c. 1723**: In a judicial penal trial, omitting a mandatory advocate for the accused
invalidates the procedure. -/
theorem penal_trial_requires_mandatory_advocate (r : PenalProcedureRecord)
    (hpre : r.preliminaryInvestigationDoneOrSuperfluous = true)
    (htr : r.track = .judicialPenalTrial)
    (hnotInv : r.investigatorActingAsJudge = false)
    (hnoAdv : r.accusedHasAdvocate = false) :
    evaluatePenalProcedure r = .missingMandatoryAdvocate := by
  simp [evaluatePenalProcedure, hpre, htr, hnotInv, hnoAdv]

/-- **c. 1725**: In a judicial penal trial, denying the accused (personally or via advocate)
the right to write or speak **last** violates an inviolable defense guarantee. -/
theorem penal_trial_guarantees_accused_speaks_last (r : PenalProcedureRecord)
    (hpre : r.preliminaryInvestigationDoneOrSuperfluous = true)
    (htr : r.track = .judicialPenalTrial)
    (hnotInv : r.investigatorActingAsJudge = false)
    (hadv : r.accusedHasAdvocate = true)
    (hnoLast : r.accusedAllowedToSpeakLast = false) :
    evaluatePenalProcedure r = .deniedRightToSpeakLast := by
  simp [evaluatePenalProcedure, hpre, htr, hnotInv, hadv, hnoLast]

/-- **c. 1728 §2**: In a judicial penal trial, administering an oath to the accused or
coercing confession violates penal due process. -/
theorem penal_trial_forbids_oath_on_accused (r : PenalProcedureRecord)
    (hpre : r.preliminaryInvestigationDoneOrSuperfluous = true)
    (htr : r.track = .judicialPenalTrial)
    (hnotInv : r.investigatorActingAsJudge = false)
    (hadv : r.accusedHasAdvocate = true)
    (hlast : r.accusedAllowedToSpeakLast = true)
    (hoath : r.accusedPutUnderOathOrCoerced = true) :
    evaluatePenalProcedure r = .unlawfulOathOnAccused := by
  simp [evaluatePenalProcedure, hpre, htr, hnotInv, hadv, hlast, hoath]

/-- **cc. 1342 §2, 1717, 1723, 1725, 1728 §2**: A judicial penal trial for a perpetual
penalty meeting all safeguards (preliminary investigation, distinct judge, mandatory
advocate, accused speaking last, no oath on accused) is canonically valid. -/
theorem perpetual_penalty_judicial_trial_valid_with_all_safeguards :
    evaluatePenalProcedure
      ⟨.perpetualPenalty, .judicialPenalTrial, true, false, false, true, true, false⟩ =
      .validProcedure := rfl

/-! ## Section 5: Removal & Transfer of Pastors & Supreme Law (cc. 1740–1752) -/

/-- Minimum number of pastors from the stable presbyteral-council group that the Diocesan
Bishop MUST consult in removal and contested transfer procedures (**cc. 1742 §1, 1745 n. 2°,
1750**). -/
def mandatoryConsultingPastorsCount : Nat := 2

/-- Minimum resignation invitation period in days under **c. 1742 §1**: **15 days**. -/
def pastorResignationInvitationDays : Nat := 15

/-- Pastor's response to the Diocesan Bishop's paternal invitation to resign (**cc. 1743–1745**). -/
inductive PastorRemovalResponse where
  /-- Pastor voluntarily resigns (c. 1743). -/
  | resigned
  /-- Pastor neither resigns nor replies within 15 days (c. 1744). -/
  | noReply
  /-- Pastor opposes the removal and alleges counter-reasons (c. 1745). -/
  | opposedWithReasons
  deriving DecidableEq, Repr, BEq

/-- Full procedural record for the administrative removal of a pastor (**cc. 1740–1747**). -/
structure PastorRemovalRecord where
  /-- True iff the pastor's ministry has become harmful or at least ineffective (even
  without grave personal fault; c. 1740). -/
  ministryHarmfulOrIneffective : Bool
  /-- Number of pastors consulted initially from the stable group established by the
  presbyteral council (must be `≥ 2`, **c. 1742 §1**). -/
  initialConsultedStablePastors : Nat
  /-- True iff the bishop indicated the cause and arguments in writing for validity and
  paternally persuaded resignation (**c. 1742 §1**). -/
  causeAndArgumentsIndicated : Bool
  /-- Days granted in the written invitation to resign (must be `≥ 15`, **c. 1742 §1**). -/
  resignationWindowDays : Nat
  /-- How the pastor responded to the invitation. -/
  response : PastorRemovalResponse
  /-- If `noReply`: true iff the bishop repeated the invitation and extended useful time
  before issuing the removal decree (**c. 1744 §1**). -/
  repeatedInvitationOnNoReply : Bool
  /-- If `opposedWithReasons`: true iff the bishop invited the pastor to **inspect the acts**
  and gather proofs/written response (**c. 1745 n. 1°**, required for validity). -/
  invitedToInspectActsAndRespond : Bool
  /-- If `opposedWithReasons`: true iff the bishop reconsidered the matter with the **same
  two pastors** consulted initially (**c. 1745 n. 2°**, required for validity). -/
  reconsultedSameTwoPastors : Bool
  deriving DecidableEq, Repr, BEq

/-- Outcome of evaluating a pastor removal decree under **cc. 1740–1745**. -/
inductive PastorRemovalOutcome where
  /-- Pastor voluntarily resigned (c. 1743); removal decree unnecessary. -/
  | resolvedByResignation
  /-- Removal decree is canonically **VALID** (cc. 1740–1745). -/
  | validRemovalDecree
  /-- Invalid: ministry was neither harmful nor ineffective (c. 1740). -/
  | invalidNoCanonicalCause
  /-- Invalid under **c. 1742 §1**: failed to consult at least 2 pastors from the stable
  group, failed to indicate cause/arguments, or failed to grant 15 days to resign. -/
  | invalidFailedCan1742Preliminaries
  /-- Invalid under **c. 1744 §1**: failed to repeat invitation extending useful time when
  pastor did not reply. -/
  | invalidFailedCan1744RepeatInvitation
  /-- Invalid under **c. 1745**: upon pastor's opposition, failed to invite inspection of
  acts/response (n. 1°) or failed to re-consult the same two pastors (n. 2°). -/
  | invalidFailedCan1745DefenseAndReconsultation
  deriving DecidableEq, Repr, BEq

/-- **cc. 1740–1745**: Evaluates the canonical validity of a pastor removal procedure. -/
def evaluatePastorRemoval (r : PastorRemovalRecord) : PastorRemovalOutcome :=
  if !r.ministryHarmfulOrIneffective then
    .invalidNoCanonicalCause
  else if r.initialConsultedStablePastors < mandatoryConsultingPastorsCount ||
      !r.causeAndArgumentsIndicated ||
      r.resignationWindowDays < pastorResignationInvitationDays then
    .invalidFailedCan1742Preliminaries
  else
    match r.response with
    | .resigned => .resolvedByResignation
    | .noReply =>
      if r.repeatedInvitationOnNoReply then .validRemovalDecree
      else .invalidFailedCan1744RepeatInvitation
    | .opposedWithReasons =>
      if r.invitedToInspectActsAndRespond && r.reconsultedSameTwoPastors then
        .validRemovalDecree
      else
        .invalidFailedCan1745DefenseAndReconsultation

/-- **c. 1742 §1**: Consulting fewer than 2 pastors from the stable presbyteral-council
group invalidates the removal procedure. -/
theorem pastor_removal_requires_two_consulting_pastors (r : PastorRemovalRecord)
    (hcause : r.ministryHarmfulOrIneffective = true)
    (hfew : r.initialConsultedStablePastors < 2) :
    evaluatePastorRemoval r = .invalidFailedCan1742Preliminaries := by
  simp [evaluatePastorRemoval, mandatoryConsultingPastorsCount, hcause, hfew]

/-- **c. 1742 §1**: Granting fewer than 15 days in the written invitation to resign
invalidates the removal procedure. -/
theorem pastor_removal_requires_15_day_resignation_invitation (r : PastorRemovalRecord)
    (hcause : r.ministryHarmfulOrIneffective = true)
    (hshort : r.resignationWindowDays < 15) :
    evaluatePastorRemoval r = .invalidFailedCan1742Preliminaries := by
  simp [evaluatePastorRemoval, pastorResignationInvitationDays, hcause, hshort]

/-- **c. 1745 n. 1°**: When a pastor opposes removal with reasons, issuing a removal decree
without inviting the pastor to inspect the acts and respond is **INVALID**. -/
theorem opposed_pastor_removal_requires_acts_inspection (r : PastorRemovalRecord)
    (hcause : r.ministryHarmfulOrIneffective = true)
    (hpastors : r.initialConsultedStablePastors ≥ 2)
    (hind : r.causeAndArgumentsIndicated = true)
    (hdays : r.resignationWindowDays ≥ 15)
    (hopp : r.response = .opposedWithReasons)
    (hnoInsp : r.invitedToInspectActsAndRespond = false) :
    evaluatePastorRemoval r = .invalidFailedCan1745DefenseAndReconsultation := by
  have h1 : ¬ (r.initialConsultedStablePastors < 2) := by omega
  have h2 : ¬ (r.resignationWindowDays < 15) := by omega
  simp [evaluatePastorRemoval, mandatoryConsultingPastorsCount,
    pastorResignationInvitationDays, hcause, h1, hind, h2, hopp, hnoInsp]

/-- **c. 1745 n. 2°**: When a pastor opposes removal with reasons, failing to re-consult the
same two pastors invalidates the removal decree. -/
theorem opposed_pastor_removal_requires_reconsulting_same_two_pastors (r : PastorRemovalRecord)
    (hcause : r.ministryHarmfulOrIneffective = true)
    (hpastors : r.initialConsultedStablePastors ≥ 2)
    (hind : r.causeAndArgumentsIndicated = true)
    (hdays : r.resignationWindowDays ≥ 15)
    (hopp : r.response = .opposedWithReasons)
    (hnoRecons : r.reconsultedSameTwoPastors = false) :
    evaluatePastorRemoval r = .invalidFailedCan1745DefenseAndReconsultation := by
  have h1 : ¬ (r.initialConsultedStablePastors < 2) := by omega
  have h2 : ¬ (r.resignationWindowDays < 15) := by omega
  simp [evaluatePastorRemoval, mandatoryConsultingPastorsCount,
    pastorResignationInvitationDays, hcause, h1, hind, h2, hopp, hnoRecons]

/-- **c. 1744 §1**: When a pastor neither resigns nor replies within 15 days, issuing a
removal decree without repeating the invitation and extending useful time is **INVALID**. -/
theorem no_reply_pastor_removal_requires_repeat_invitation (r : PastorRemovalRecord)
    (hcause : r.ministryHarmfulOrIneffective = true)
    (hpastors : r.initialConsultedStablePastors ≥ 2)
    (hind : r.causeAndArgumentsIndicated = true)
    (hdays : r.resignationWindowDays ≥ 15)
    (hnorep : r.response = .noReply)
    (hnoRepeat : r.repeatedInvitationOnNoReply = false) :
    evaluatePastorRemoval r = .invalidFailedCan1744RepeatInvitation := by
  have h1 : ¬ (r.initialConsultedStablePastors < 2) := by omega
  have h2 : ¬ (r.resignationWindowDays < 15) := by omega
  simp [evaluatePastorRemoval, mandatoryConsultingPastorsCount,
    pastorResignationInvitationDays, hcause, h1, hind, h2, hnorep, hnoRepeat]

/-- **cc. 1740–1745**: Complete valid opposed-removal decree when all safeguards (cause,
2 stable pastors, written cause/arguments, ≥ 15-day invitation, acts inspection & response,
re-consultation of the same 2 pastors) are satisfied. -/
theorem opposed_pastor_removal_valid_when_all_safeguards_met :
    evaluatePastorRemoval
      ⟨true, 2, true, 15, .opposedWithReasons, false, true, true⟩ =
      .validRemovalDecree := rfl

/-! ### Transfer of Pastors (cc. 1748–1751) & Supreme Law (c. 1752) -/

/-- Full procedural record for the transfer of a pastor (**cc. 1748–1752**). -/
structure PastorTransferRecord where
  /-- True iff the good of souls OR the necessity or advantage of the Church demands
  transfer from a parish the pastor governs usefully (c. 1748). -/
  goodOfSoulsOrChurchNecessity : Bool
  /-- True iff the bishop proposed the transfer in writing and paternally persuaded consent
  (c. 1748). -/
  proposedInWritingWithPersuasion : Bool
  /-- True iff the pastor refused the proposed transfer in writing (c. 1749). -/
  pastorRefused : Bool
  /-- If refused: number of pastors from the c. 1742 §1 stable group with whom the bishop
  discussed the reasons (must be `≥ 2`, **c. 1750**). -/
  consultedStablePastorsOnRefusal : Nat
  /-- If refused: true iff the bishop renewed paternal exhortations and set a useful time
  limit before issuing the decree of transfer (**c. 1751 §§1–2**). -/
  renewedExhortationWithTimeLimit : Bool
  /-- True iff canonical equity and the salvation of souls (*salus animarum*) guided the
  application of c. 1747 provisions (**c. 1752**). -/
  observedCanonicalEquityAndSalusAnimarum : Bool
  deriving DecidableEq, Repr, BEq

/-- **cc. 1748–1752**: Evaluates the canonical legitimacy of a pastor transfer decree. -/
def evaluatePastorTransfer (t : PastorTransferRecord) : ActOutcome :=
  if !t.goodOfSoulsOrChurchNecessity || !t.proposedInWritingWithPersuasion then
    ActOutcome.invalidIllicit
  else if t.pastorRefused &&
      (t.consultedStablePastorsOnRefusal < mandatoryConsultingPastorsCount ||
       !t.renewedExhortationWithTimeLimit) then
    ActOutcome.invalidIllicit
  else if !t.observedCanonicalEquityAndSalusAnimarum then
    ActOutcome.validIllicit
  else
    ActOutcome.validLicit

/-- **c. 1750**: When a pastor refuses a proposed transfer, issuing a transfer decree without
consulting at least two pastors from the c. 1742 §1 stable group is **INVALID**. -/
theorem contested_pastor_transfer_requires_two_pastors (t : PastorTransferRecord)
    (href : t.pastorRefused = true) (hfew : t.consultedStablePastorsOnRefusal < 2) :
    (evaluatePastorTransfer t).validity = .invalid := by
  cases h1 : t.goodOfSoulsOrChurchNecessity <;>
    cases h2 : t.proposedInWritingWithPersuasion <;>
    simp [evaluatePastorTransfer, mandatoryConsultingPastorsCount,
      ActOutcome.invalidIllicit, h1, h2, href, hfew]

/-- **cc. 1748, 1750–1752**: A contested transfer complying with c. 1748 cause & written
proposal, c. 1750 two-pastor consultation, c. 1751 renewed exhortation, and c. 1752
canonical equity & *salus animarum* is valid and licit. -/
theorem contested_pastor_transfer_valid_and_licit :
    evaluatePastorTransfer ⟨true, true, true, 2, true, true⟩ = ActOutcome.validLicit := rfl

/-- **cc. 1748, 1750 contrast**: When the pastor consents to a written transfer proposal
grounded in the good of souls or Church necessity (and c. 1752 equity is observed), the
c. 1750 two-pastor consultation for contested transfers is not required. -/
theorem consented_pastor_transfer_needs_no_two_pastor_consultation :
    evaluatePastorTransfer ⟨true, true, false, 0, false, true⟩ = ActOutcome.validLicit := rfl

/-- **c. 1752 (*Salus animarum suprema lex*)**: Hierarchy of canonical interpretive and
procedural principles culminating in the final canon of the 1983 Code of Canon Law. -/
inductive CanonicalNormativePrinciple where
  /-- Administrative convenience or local custom without legal force. -/
  | administrativeConvenience
  /-- Ordinary procedural formality (capable of equitable moderation where law allows). -/
  | proceduralFormality
  /-- Canonical equity (*aequitas canonica*, c. 19, c. 1752). -/
  | canonicalEquity
  /-- **Salvation of souls (*salus animarum*)**, which in the Church must **always be the
  supreme law** (**c. 1752**, closing canon of the 1983 CIC). -/
  | salusAnimarum
  deriving DecidableEq, Repr, BEq

namespace CanonicalNormativePrinciple

/-- Numeric priority rank establishing the supremacy of `salusAnimarum` under **c. 1752**. -/
def priority : CanonicalNormativePrinciple → Nat
  | .administrativeConvenience => 0
  | .proceduralFormality => 1
  | .canonicalEquity => 2
  | .salusAnimarum => 3

/-- **c. 1752 (*Salus animarum, quae in Ecclesia suprema semper lex esse debet*)**:
No canonical normative principle outranks the salvation of souls; it stands strictly at the
apex of the Church's legal order. -/
theorem salus_animarum_is_supreme_law (p : CanonicalNormativePrinciple) :
    p.priority ≤ CanonicalNormativePrinciple.salusAnimarum.priority := by
  cases p <;> decide

/-- **c. 1752 strict supremacy**: Every principle distinct from `salusAnimarum` has strictly
lower priority than the salvation of souls. -/
theorem salus_animarum_strictly_outranks_all_other_principles
    (p : CanonicalNormativePrinciple) (hne : p ≠ .salusAnimarum) :
    p.priority < CanonicalNormativePrinciple.salusAnimarum.priority := by
  cases p
  · decide
  · decide
  · decide
  · exact absurd rfl hne

/-- The final canon number of the 1983 Code of Canon Law is **1752** (*Salus animarum*). -/
def supremeLawCanonNumber : Nat := 1752

theorem supreme_law_closes_the_code : supremeLawCanonNumber = 1752 := rfl

end CanonicalNormativePrinciple

end CanonLaw.TrialsAndProcedures
