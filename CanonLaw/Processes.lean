import CanonLaw.Basic

/-!
# Book VII: Processes (`CanonLaw.Processes`)

Formalization of Book VII of the 1983 Code of Canon Law (*Codex Iuris Canonici*, CIC,
cc. 1400–1752), incorporating Pope Francis's 2015 *motu proprio* reform of marriage
nullity processes, ***Mitis Iudex Dominus Iesus*** (August 15, 2015; effective
December 8, 2015, revising cc. 1671–1691).

## Coverage & Verified Canon Citations
1. **Competent Forum & *Prima Sedes*** (cc. 1404–1416, 1442–1445):
   - c. 1404 (*Prima Sedes a nemine iudicatur*) & c. 1406 §1 (*pro infectis habentur*).
   - c. 1405 §1 nn. 1°–4° (cases reserved solely to the Roman Pontiff: heads of state,
     Cardinals, papal legates, bishops in penal cases, papally avocated cases),
     c. 1405 §2 (acts confirmed *in forma specifica*), c. 1405 §3 (Rotal reservation for
     bishops in contentious cases and supreme religious moderators/dioceses), and
     c. 1406 §2 (absolute incompetence of other judges).
   - c. 1407 §2 (relative vs. absolute incompetence).
2. **Tribunals, Collegiate Bench & Mandatory Officers** (cc. 1419–1445, 2015 *Mitis Iudex* c. 1673):
   - `TribunalTier`: first instance (c. 1419), second-instance appellate (c. 1438),
     Roman Rota (c. 1444), Apostolic Signatura (c. 1445), and Roman Pontiff (c. 1442).
   - c. 1425 §1 (3-judge collegiate bench for bond of sacred ordination, bond of marriage,
     penal dismissal from clerical state, and imposing/declaring excommunication),
     c. 1425 §4 (first-instance single clerical judge with Conference of Bishops permission),
     and 2015 *Mitis Iudex* c. 1673 §§3–5 (clerical president with up to two lay judges,
     diocesan bishop's direct first-instance single clerical judge faculty when a college
     cannot be constituted, and mandatory second-instance collegiality *ad validitatem*).
   - cc. 1430–1433 (mandatory Promoter of Justice and Defender of the Bond; c. 1433
     invalidity of acts if not cited and neither actually intervening nor inspecting acts
     before sentence).
3. **Proofs, Moral Certitude & Favor of Law** (cc. 1526, 1608, 1060):
   - c. 1526 §§1–2 (burden of proof, legal presumptions, admissions in public-good cases).
   - c. 1608 §§1–4 (moral certitude derived *ex actis et probatis*; dismissal of respondent
     or upholding the favor of law under c. 1060 when moral certitude is not reached).
4. **Nullity of Sentences** (cc. 1619–1627):
   - c. 1620 (all 8 grounds of irremediable nullity) & c. 1621 (exception in perpetuity;
     action within 10 years = 120 months from publication).
   - c. 1622 (all 6 grounds of remediable nullity) & c. 1623 (3-month complaint window).
   - Structural bridge connecting cc. 1404/1406, c. 1425 §1, and c. 1433 defects to
     cc. 1620–1623 sentence nullity.
5. ***Res Iudicata* & Status of Persons** (cc. 1630, 1641–1644):
   - c. 1641 nn. 1°–4° (four ways ordinary contentious sentences pass into *res iudicata*).
   - c. 1643 (cases concerning the status of persons — marriage nullity, ordination
     validity, separation of spouses — NEVER become *res iudicata*).
   - c. 1644 §§1–2 (*nova propositio causae* at any time upon presentation of new and
     grave proofs or arguments within the peremptory 30-day limit).
6. **2015 *Mitis Iudex Dominus Iesus* Marriage Nullity Processes** (cc. 1671–1691):
   - c. 1679 (first affirmative sentence becomes executable once the 15-useful-day appeal
     window of c. 1630 §1 elapses without appeal, abolishing the pre-2015 mandatory
     double-conforming sentence requirement of former c. 1682 §1).
   - cc. 1683–1687 (*processus brevior* before the Diocesan Bishop: requires joint petition
     or one spouse with the other's consent, manifest nullity, Defender of the Bond,
     Diocesan Bishop as sole competent judge, and moral certitude — otherwise mandatory
     remission to the ordinary process under c. 1687 §1).
   - c. 1688 (*processus documentalis*: certain, authentic document free from contradiction
     or exception proving an undispensed diriment impediment, undispensed defect of
     legitimate form, or lack of valid proxy mandate; excludes consent defects).
7. **Hierarchical Recourse Against Administrative Decrees** (cc. 1732–1739):
   - c. 1732 (exclusion of decrees of the Roman Pontiff and of an Ecumenical Council).
   - c. 1734 §§1–3 (mandatory prior written *remonstratio* within 10 useful days, and §3
     statutory exemptions including recourse to a bishop against subordinate authorities).
   - c. 1735 (30-day response / administrative silence rule).
   - c. 1737 §2 (15-useful-day peremptory deadline for hierarchical recourse).
-/

namespace CanonLaw.Processes

open CanonLaw

/-! ## Section 1: Competent Forum, *Prima Sedes* & Papal Reservation (cc. 1404–1416, 1442–1445) -/

/-- Canonical hierarchy of ecclesiastical tribunals (cc. 1419, 1438, 1442–1445). -/
inductive TribunalTier where
  /-- Diocesan or interdiocesan tribunal of first instance (cc. 1419, 1423). -/
  | firstInstance
  /-- Metropolitan or designated tribunal of second instance (cc. 1438–1439). -/
  | secondInstanceAppellate
  /-- Ordinary tribunal constituted by the Roman Pontiff to receive appeals and judge
  c. 1405 §3 reserved cases: the Roman Rota (cc. 1443–1444). -/
  | romanRota
  /-- Supreme Tribunal of the Apostolic Signatura (c. 1445). -/
  | apostolicSignatura
  /-- The Roman Pontiff himself, supreme judge for the entire Catholic world (c. 1442). -/
  | romanPontiff
  deriving DecidableEq, Repr, BEq

namespace TribunalTier

/-- Numeric rank of the tribunal tier (`firstInstance = 0` up to `romanPontiff = 4`). -/
def rank : TribunalTier → Nat
  | .firstInstance => 0
  | .secondInstanceAppellate => 1
  | .romanRota => 2
  | .apostolicSignatura => 3
  | .romanPontiff => 4

/-- Returns `true` iff the tier is the Roman Pontiff personally (c. 1442). -/
def isRomanPontiff : TribunalTier → Bool
  | .romanPontiff => true
  | _ => false

/-- Returns `true` iff the tier is an Apostolic tribunal or the Roman Pontiff
(cc. 1442–1445). -/
def isApostolicSeeTier : TribunalTier → Bool
  | .romanRota => true
  | .apostolicSignatura => true
  | .romanPontiff => true
  | .firstInstance => false
  | .secondInstanceAppellate => false

theorem isRomanPontiff_implies_isApostolicSeeTier (t : TribunalTier) :
    t.isRomanPontiff = true → t.isApostolicSeeTier = true := by
  cases t <;> simp [isRomanPontiff, isApostolicSeeTier]

theorem rank_le_romanPontiff (t : TribunalTier) :
    t.rank ≤ TribunalTier.romanPontiff.rank := by
  cases t <;> decide

end TribunalTier

/-- Subject or matter whose jurisdictional forum is governed by cc. 1404–1414. -/
inductive ForumSubject where
  /-- The Roman Pontiff / First See (*Prima Sedes*, c. 1404). -/
  | romanPontiff
  /-- Those who hold the highest civil office of a state (c. 1405 §1 n. 1°). -/
  | headOfState
  /-- Cardinals of the Holy Roman Church (c. 1405 §1 n. 2°). -/
  | cardinal
  /-- Legates of the Apostolic See (c. 1405 §1 n. 3°). -/
  | apostolicLegate
  /-- Bishops in **penal** cases (c. 1405 §1 n. 3°). -/
  | bishopPenal
  /-- Other cases that the Roman Pontiff has called to his own judgment (c. 1405 §1 n. 4°). -/
  | papallyAvocated
  /-- Judicial review of an act or instrument confirmed specifically (*in forma specifica*)
  by the Roman Pontiff, parameterized by whether his prior mandate was obtained (c. 1405 §2). -/
  | confirmedInFormaSpecifica (hasPapalMandate : Bool)
  /-- Bishops in **contentious** matters, reserved to the Roman Rota without prejudice
  to c. 1419 §2 (c. 1405 §3 n. 1°). -/
  | bishopContentious
  /-- Abbots primate, supreme moderators of pontifical-right religious institutes, or
  dioceses/persons with no superior below the Roman Pontiff (c. 1405 §3 nn. 2°–3°). -/
  | supremeModeratorOrNoLowerSuperior
  /-- Ordinary physical or juridic person, parameterized by whether the tribunal holds a
  territorial/relative title of competence under cc. 1408–1414 (domicile, contract, delict, etc.). -/
  | ordinarySubject (hasTerritorialTitle : Bool)
  deriving DecidableEq, Repr, BEq

namespace ForumSubject

/-- Returns `true` iff the subject falls under the four categories reserved solely to the
Roman Pontiff himself under c. 1405 §1 nn. 1°–4°. -/
def isPapallyReservedCan1405_1 : ForumSubject → Bool
  | .headOfState => true
  | .cardinal => true
  | .apostolicLegate => true
  | .bishopPenal => true
  | .papallyAvocated => true
  | _ => false

/-- Returns `true` iff the subject falls under first-instance Rotal reservation (c. 1405 §3). -/
def isRotallyReservedCan1405_3 : ForumSubject → Bool
  | .bishopContentious => true
  | .supremeModeratorOrNoLowerSuperior => true
  | _ => false

end ForumSubject

/-- Outcome of checking a tribunal's competence under cc. 1404–1407. -/
inductive CompetenceStatus where
  /-- The tribunal is canonically competent to hear the case. -/
  | competent
  /-- The tribunal lacks a territorial/relative title of competence (c. 1407 §2). -/
  | relativelyIncompetent
  /-- The tribunal is **absolutely incompetent** (c. 1406 §2; produces irremediable
  nullity under c. 1620 n. 1°). -/
  | absolutelyIncompetent
  /-- Violation of c. 1404 (*Prima Sedes a nemine iudicatur*): purported acts and
  decisions against the Roman Pontiff are considered as not placed (*pro infectis habentur*,
  c. 1406 §1), absolutely incompetent, and irremediably null. -/
  | nonExistentPrimaSedes
  deriving DecidableEq, Repr, BEq

namespace CompetenceStatus

/-- Returns `true` iff the tribunal is competent. -/
def isCompetent : CompetenceStatus → Bool
  | .competent => true
  | _ => false

/-- Returns `true` iff the defect renders any resulting sentence irremediably null
under c. 1620 n. 1° (absolute incompetence or violation of c. 1404 / c. 1406 §1). -/
def causesIrremediableNullity : CompetenceStatus → Bool
  | .absolutelyIncompetent => true
  | .nonExistentPrimaSedes => true
  | .competent => false
  | .relativelyIncompetent => false

/-- Canonical validity of judicial acts placed under this competence status. -/
def actsValidity : CompetenceStatus → Validity
  | .competent => .valid
  | .relativelyIncompetent => .valid
  | .absolutelyIncompetent => .invalid
  | .nonExistentPrimaSedes => .invalid

theorem causesIrremediableNullity_iff_actsInvalid (s : CompetenceStatus) :
    s.causesIrremediableNullity = true ↔ s.actsValidity = .invalid := by
  cases s <;> simp [causesIrremediableNullity, actsValidity]

end CompetenceStatus

/-- Evaluates the competence of `tribunal` to judge `subject` under cc. 1404–1407 and c. 1442:
- **c. 1404 & c. 1406 §1**: No tribunal whatsoever may judge the Roman Pontiff
  (`nonExistentPrimaSedes`).
- **c. 1405 §1 & c. 1406 §2**: Heads of state, Cardinals, apostolic legates, bishops in penal
  cases, and papally avocated cases are reserved solely to the Roman Pontiff; any other
  tribunal is **absolutely incompetent**.
- **c. 1405 §2 & c. 1406 §2**: Reviewing an act confirmed *in forma specifica* by the Pope
  requires either the Roman Pontiff himself or prior papal mandate; otherwise absolute
  incompetence.
- **c. 1405 §3 & c. 1442**: Bishops in contentious cases and supreme religious moderators /
  dioceses with no superior below the Pope are reserved to the Roman Rota (or the Roman
  Pontiff as supreme judge); lower tribunals are **absolutely incompetent**.
- **cc. 1407–1417**: Ordinary subjects may always bring a case to the Roman Pontiff
  (c. 1417 §1), or to any tribunal possessing a legitimate territorial title; lack of a
  territorial title is **relative incompetence** (c. 1407 §2). -/
def evaluateCompetence (tribunal : TribunalTier) (subject : ForumSubject) : CompetenceStatus :=
  match subject with
  | .romanPontiff => .nonExistentPrimaSedes
  | .headOfState | .cardinal | .apostolicLegate | .bishopPenal | .papallyAvocated =>
    match tribunal with
    | .romanPontiff => .competent
    | _ => .absolutelyIncompetent
  | .confirmedInFormaSpecifica hasMandate =>
    match tribunal with
    | .romanPontiff => .competent
    | _ => if hasMandate then .competent else .absolutelyIncompetent
  | .bishopContentious | .supremeModeratorOrNoLowerSuperior =>
    match tribunal with
    | .romanPontiff | .romanRota => .competent
    | _ => .absolutelyIncompetent
  | .ordinarySubject hasTerritorialTitle =>
    match tribunal with
    | .romanPontiff => .competent
    | _ => if hasTerritorialTitle then .competent else .relativelyIncompetent

/-- **c. 1404 & c. 1406 §1 (*Prima Sedes a nemine iudicatur*)**: The First See is judged by
no one; any purported judicial action against the Roman Pontiff by any tribunal tier is
considered as not placed (*pro infectis habentur*). -/
theorem prima_sedes_judged_by_no_one (tribunal : TribunalTier) :
    evaluateCompetence tribunal .romanPontiff = .nonExistentPrimaSedes := by
  rfl

/-- **cc. 1404, 1406 §1, 1620 n. 1°**: Purported judicial acts against the Roman Pontiff
are always invalid and irremediably null across every tribunal tier. -/
theorem prima_sedes_acts_invalid_and_irremediably_null (tribunal : TribunalTier) :
    (evaluateCompetence tribunal .romanPontiff).actsValidity = .invalid ∧
    (evaluateCompetence tribunal .romanPontiff).causesIrremediableNullity = true := by
  simp [evaluateCompetence, CompetenceStatus.actsValidity,
    CompetenceStatus.causesIrremediableNullity]

/-- **c. 1405 §1 & c. 1406 §2**: For every case reserved solely to the Roman Pontiff under
c. 1405 §1 (heads of state, Cardinals, apostolic legates, bishops in penal cases, papally
avocated cases), any non-papal tribunal is **absolutely incompetent**. -/
theorem non_papal_tribunal_absolutely_incompetent_on_papal_reserved
    (tribunal : TribunalTier) (subject : ForumSubject)
    (hres : subject.isPapallyReservedCan1405_1 = true)
    (hnotPope : tribunal ≠ .romanPontiff) :
    evaluateCompetence tribunal subject = .absolutelyIncompetent := by
  cases subject <;> simp [ForumSubject.isPapallyReservedCan1405_1] at hres
  all_goals
    cases tribunal <;> simp_all [evaluateCompetence]

/-- **c. 1405 §1**: The Roman Pontiff is competent to judge every c. 1405 §1 reserved subject. -/
theorem roman_pontiff_competent_on_papal_reserved
    (subject : ForumSubject)
    (hres : subject.isPapallyReservedCan1405_1 = true) :
    evaluateCompetence .romanPontiff subject = .competent := by
  cases subject <;> simp [ForumSubject.isPapallyReservedCan1405_1] at hres
  all_goals rfl

/-- **c. 1405 §1 & c. 1406 §2 biconditional**: A tribunal is competent over a c. 1405 §1
papally reserved case if and only if it is the Roman Pontiff. -/
theorem papal_reserved_competent_iff_romanPontiff
    (tribunal : TribunalTier) (subject : ForumSubject)
    (hres : subject.isPapallyReservedCan1405_1 = true) :
    evaluateCompetence tribunal subject = .competent ↔ tribunal = .romanPontiff := by
  constructor
  · intro hcomp
    cases tribunal
    · have habs := non_papal_tribunal_absolutely_incompetent_on_papal_reserved
        .firstInstance subject hres (by decide)
      rw [habs] at hcomp; cases hcomp
    · have habs := non_papal_tribunal_absolutely_incompetent_on_papal_reserved
        .secondInstanceAppellate subject hres (by decide)
      rw [habs] at hcomp; cases hcomp
    · have habs := non_papal_tribunal_absolutely_incompetent_on_papal_reserved
        .romanRota subject hres (by decide)
      rw [habs] at hcomp; cases hcomp
    · have habs := non_papal_tribunal_absolutely_incompetent_on_papal_reserved
        .apostolicSignatura subject hres (by decide)
      rw [habs] at hcomp; cases hcomp
    · rfl
  · intro hpope
    subst hpope
    exact roman_pontiff_competent_on_papal_reserved subject hres

/-- **c. 1405 §1 n. 3° vs. c. 1405 §3 n. 1°**: Contrast theorem for judging a bishop —
the Roman Rota is competent to judge a bishop in a **contentious** matter, but is
**absolutely incompetent** (absent special papal commission) in a **penal** case against a
bishop, which is reserved solely to the Roman Pontiff. -/
theorem bishop_penal_vs_contentious_rota_competence :
    evaluateCompetence .romanRota .bishopContentious = .competent ∧
    evaluateCompetence .romanRota .bishopPenal = .absolutelyIncompetent := by
  decide

/-- **c. 1405 §2**: A non-papal judge cannot review an act confirmed *in forma specifica* by
the Roman Pontiff without prior papal mandate; doing so incurs absolute incompetence. -/
theorem in_forma_specifica_without_mandate_absolutely_incompetent
    (tribunal : TribunalTier) (hnotPope : tribunal ≠ .romanPontiff) :
    evaluateCompetence tribunal (.confirmedInFormaSpecifica false) = .absolutelyIncompetent := by
  cases tribunal <;> simp_all [evaluateCompetence]

/-- **c. 1405 §3 & c. 1406 §2**: Local first- and second-instance tribunals are absolutely
incompetent in cases reserved to the Roman Rota (bishops in contentious cases, supreme
religious moderators, dioceses). -/
theorem local_tribunals_absolutely_incompetent_on_rotal_reserved
    (subject : ForumSubject) (hrot : subject.isRotallyReservedCan1405_3 = true) :
    evaluateCompetence .firstInstance subject = .absolutelyIncompetent ∧
    evaluateCompetence .secondInstanceAppellate subject = .absolutelyIncompetent := by
  cases subject <;> simp [ForumSubject.isRotallyReservedCan1405_3] at hrot
  all_goals decide

/-- **c. 1407 §2 vs. c. 1620 n. 1°**: Lack of a territorial forum title for an ordinary
subject produces only **relative** incompetence, which does NOT trigger c. 1620 n. 1°
irremediable nullity. -/
theorem relative_incompetence_not_irremediable
    (tribunal : TribunalTier) (hnotPope : tribunal ≠ .romanPontiff) :
    evaluateCompetence tribunal (.ordinarySubject false) = .relativelyIncompetent ∧
    (evaluateCompetence tribunal (.ordinarySubject false)).causesIrremediableNullity = false := by
  cases tribunal <;> simp_all [evaluateCompetence, CompetenceStatus.causesIrremediableNullity]

/-! ## Section 2: Tribunals, Collegiate Bench & Mandatory Officers (cc. 1419–1445, c. 1673) -/

/-- Canonical classification of judicial cases, determining collegiate bench reservation
(c. 1425 §1), mandatory tribunal officers (cc. 1430–1432), favor of law (cc. 1060, 1608 §4),
and *res iudicata* exclusion (c. 1643). -/
inductive CaseType where
  /-- Ordinary contentious case (e.g., property, contracts, damages). -/
  | ordinaryContentious
  /-- Contentious case involving the public good (other than marriage/ordination; c. 1430). -/
  | publicGoodContentious
  /-- Contentious case concerning the bond of marriage (cc. 1060, 1425 §1 n. 1° b, 1432, 1643). -/
  | marriageNullity
  /-- Contentious case concerning the bond of sacred ordination (cc. 1425 §1 n. 1° a, 1432, 1643). -/
  | sacredOrdinationNullity
  /-- Case concerning the separation of spouses (status of persons, c. 1643). -/
  | separationOfSpouses
  /-- Penal case concerning delicts that can entail dismissal from the clerical state
  (cc. 1425 §1 n. 2° a, 1430). -/
  | penalDismissalFromClericalState
  /-- Penal case concerning imposing or declaring an excommunication
  (cc. 1425 §1 n. 2° b, 1430). -/
  | penalExcommunication
  /-- Other penal case not entailing dismissal from clerical state or excommunication (c. 1430). -/
  | penalOther
  deriving DecidableEq, Repr, BEq

namespace CaseType

/-- **c. 1425 §1**: Cases reserved to a collegiate tribunal of three judges (any contrary
custom being reprobated): bond of sacred ordination, bond of marriage, penal dismissal from
the clerical state, and imposing or declaring excommunication. -/
def requiresCollegiateBench : CaseType → Bool
  | .marriageNullity => true
  | .sacredOrdinationNullity => true
  | .penalDismissalFromClericalState => true
  | .penalExcommunication => true
  | .ordinaryContentious => false
  | .publicGoodContentious => false
  | .separationOfSpouses => false
  | .penalOther => false

/-- **c. 1432**: Cases requiring the participation of the **Defender of the Bond**
(*defensor vinculi*): nullity of sacred ordination and nullity or dissolution of marriage. -/
def requiresDefenderOfBond : CaseType → Bool
  | .marriageNullity => true
  | .sacredOrdinationNullity => true
  | _ => false

/-- **c. 1430 & c. 1696**: Cases requiring the participation of the **Promoter of Justice**
(*promotor iustitiae*): penal cases, contentious cases in which the public good is at stake
(c. 1430), and cases of separation of spouses (c. 1696). -/
def requiresPromoterOfJustice : CaseType → Bool
  | .publicGoodContentious => true
  | .separationOfSpouses => true
  | .penalDismissalFromClericalState => true
  | .penalExcommunication => true
  | .penalOther => true
  | _ => false

/-- **c. 1643**: Cases concerning the **status of persons** (marriage nullity, sacred
ordination validity, and separation of spouses), which NEVER pass into *res iudicata*. -/
def concernsStatusOfPersons : CaseType → Bool
  | .marriageNullity => true
  | .sacredOrdinationNullity => true
  | .separationOfSpouses => true
  | _ => false

/-- **cc. 1060, 124 §2, 1608 §4**: Cases concerning a sacred bond that enjoys the **favor
of law** (*favor iuris*), requiring the judge to pronounce in favor of validity when moral
certitude of nullity is not attained. -/
def hasFavorOfLaw : CaseType → Bool
  | .marriageNullity => true
  | .sacredOrdinationNullity => true
  | _ => false

theorem defender_cases_require_collegiate_bench (ct : CaseType) :
    ct.requiresDefenderOfBond = true → ct.requiresCollegiateBench = true := by
  cases ct <;> simp [requiresDefenderOfBond, requiresCollegiateBench]

theorem defender_cases_concern_status_of_persons (ct : CaseType) :
    ct.requiresDefenderOfBond = true → ct.concernsStatusOfPersons = true := by
  cases ct <;> simp [requiresDefenderOfBond, concernsStatusOfPersons]

end CaseType

/-- Composition and procedural authorization of a judicial bench (cc. 1421, 1425, 1673). -/
structure BenchConfig where
  /-- Tribunal tier hearing the case. -/
  tier : TribunalTier
  /-- Number of clerical judges sitting on the bench. -/
  clericalJudges : Nat
  /-- Number of lay judges sitting on the bench (c. 1421 §2; 2015 *Mitis Iudex* c. 1673 §3). -/
  layJudges : Nat
  /-- True iff a collegiate tribunal cannot be constituted in the diocese (or nearby tribunal
  under c. 1673 §4). -/
  collegeCannotBeConstituted : Bool
  /-- True iff the Conference of Bishops permitted entrusting first-instance reserved cases
  to a single clerical judge while the impossibility lasts (c. 1425 §4). -/
  conferencePermittedSingleJudge : Bool
  /-- True iff the Diocesan Bishop (bishop moderator) actually entrusted the case to a
  single clerical judge (c. 1425 §4; 2015 *Mitis Iudex* c. 1673 §4). -/
  bishopEntrustedSingleJudge : Bool
  /-- True iff a marriage nullity case is lawfully proceeding via the briefer process
  (cc. 1683–1687) or documentary process (c. 1688), expressly exempted in c. 1425 §1 n. 1° b. -/
  usingSpecialMatrimonialProcess : Bool
  deriving DecidableEq, Repr, BEq

namespace BenchConfig

/-- Total number of judges sitting on the bench. -/
def totalJudges (b : BenchConfig) : Nat := b.clericalJudges + b.layJudges

/-- True iff the bench is a valid single **clerical** judge (no lay single judge is permitted
under cc. 1421 §2, 1425 §4, 1673 §4). -/
def isSingleClericalJudge (b : BenchConfig) : Bool :=
  decide (b.clericalJudges = 1 ∧ b.layJudges = 0)

/-- True iff the bench is a valid collegiate panel of 3 or 5 judges (c. 1425 §§1–2).
- Under 2015 *Mitis Iudex* **c. 1673 §3**, a marriage nullity college is presided over by at
  least 1 clerical judge (`clericalJudges ≥ 1`), with the remaining judges possibly lay.
- Under general **c. 1421 §2**, at most 1 lay judge may be employed in a college
  (`layJudges ≤ 1`, so at least 2 clerics in a 3-judge college). -/
def isValidCollegiateBench (ct : CaseType) (b : BenchConfig) : Bool :=
  let validSize := decide (b.totalJudges = 3 ∨ b.totalJudges = 5)
  match ct with
  | .marriageNullity => validSize && decide (b.clericalJudges ≥ 1)
  | _ => validSize && decide (b.clericalJudges ≥ 1 ∧ b.layJudges ≤ 1)

end BenchConfig

/-- Evaluates whether `b` is a legitimate judicial bench for `ct` under cc. 1421, 1425 §§1–4,
1441, 1442, and 2015 *Mitis Iudex* c. 1673 §§3–5:
- The Roman Pontiff as supreme judge (c. 1442) may judge personally with any clerical bench
  (`clericalJudges ≥ 1`).
- Non-reserved cases (`requiresCollegiateBench = false`) may be heard by a single clerical
  judge OR a valid collegiate bench.
- Reserved cases (`requiresCollegiateBench = true`):
  * Valid if heard by a valid collegiate bench (`isValidCollegiateBench ct b`).
  * In **first instance only** (`tier = .firstInstance`), a single clerical judge is permitted:
    - For `marriageNullity`: under **2015 *Mitis Iudex* c. 1673 §4** when a college cannot be
      constituted and the bishop moderator entrusts the case to a single clerical judge (NO
      Conference of Bishops permission required!), OR when using the briefer/documentary
      process (cc. 1683–1688, c. 1425 §1 n. 1° b).
    - For other reserved cases (ordination nullity, penal dismissal, excommunication): under
      **c. 1425 §4** when a college cannot be constituted, the **Conference of Bishops**
      grants permission, and the Diocesan Bishop entrusts it to a single clerical judge.
  * In **second instance** (`tier = .secondInstanceAppellate`), a collegiate bench is ALWAYS
    required for validity (**c. 1673 §5** & **c. 1441**). -/
def isLegitimateBench (ct : CaseType) (b : BenchConfig) : Bool :=
  if b.tier = .romanPontiff then
    decide (b.clericalJudges ≥ 1)
  else if !ct.requiresCollegiateBench then
    b.isSingleClericalJudge || b.isValidCollegiateBench ct
  else if b.isValidCollegiateBench ct then
    true
  else if b.tier = .firstInstance && b.isSingleClericalJudge then
    match ct with
    | .marriageNullity =>
      (b.collegeCannotBeConstituted && b.bishopEntrustedSingleJudge) ||
      b.usingSpecialMatrimonialProcess
    | _ =>
      b.collegeCannotBeConstituted && b.conferencePermittedSingleJudge &&
      b.bishopEntrustedSingleJudge
  else
    false

/-- **c. 1425 §1**: Absent an authorized single-judge exception, a single clerical judge is
illegitimate for any c. 1425 §1 reserved case in first instance. -/
theorem single_judge_illegitimate_when_college_possible
    (ct : CaseType) (b : BenchConfig)
    (hres : ct.requiresCollegiateBench = true)
    (htier : b.tier = .firstInstance)
    (hsingle : b.isSingleClericalJudge = true)
    (hcan : b.collegeCannotBeConstituted = false)
    (hnospec : b.usingSpecialMatrimonialProcess = false) :
    isLegitimateBench ct b = false := by
  have hcl : b.clericalJudges = 1 ∧ b.layJudges = 0 := by
    simpa [BenchConfig.isSingleClericalJudge] using hsingle
  have htot : b.totalJudges = 1 := by
    simp [BenchConfig.totalJudges, hcl.1, hcl.2]
  have hnotcol : b.isValidCollegiateBench ct = false := by
    cases ct <;> simp [BenchConfig.isValidCollegiateBench, htot]
  cases ct <;> simp_all [CaseType.requiresCollegiateBench, isLegitimateBench]

/-- **2015 *Mitis Iudex* c. 1673 §4**: In a first-instance marriage nullity case where a
collegiate tribunal cannot be constituted, the Diocesan Bishop may directly entrust the case
to a single clerical judge **regardless of whether the Conference of Bishops granted
permission**. -/
theorem mitis_iudex_single_clerical_judge_without_conference_permission
    (b : BenchConfig)
    (htier : b.tier = .firstInstance)
    (hsingle : b.isSingleClericalJudge = true)
    (hcannot : b.collegeCannotBeConstituted = true)
    (hbishop : b.bishopEntrustedSingleJudge = true) :
    isLegitimateBench .marriageNullity b = true := by
  simp [isLegitimateBench, CaseType.requiresCollegiateBench, htier, hsingle, hcannot, hbishop]

/-- **2015 *Mitis Iudex* c. 1673 §4 vs. c. 1425 §4 concrete contrast**: Without Conference
of Bishops permission, a first-instance single clerical judge entrusted by the Diocesan
Bishop when a college cannot be constituted IS legitimate for marriage nullity (c. 1673 §4),
but is NOT legitimate for penal dismissal from the clerical state (c. 1425 §4). -/
theorem mitis_iudex_vs_can1425_conference_permission_contrast :
    let b : BenchConfig := {
      tier := .firstInstance
      clericalJudges := 1
      layJudges := 0
      collegeCannotBeConstituted := true
      conferencePermittedSingleJudge := false
      bishopEntrustedSingleJudge := true
      usingSpecialMatrimonialProcess := false
    }
    isLegitimateBench .marriageNullity b = true ∧
    isLegitimateBench .penalDismissalFromClericalState b = false := by
  decide

/-- **c. 1425 §4 vs. 2015 *Mitis Iudex* c. 1673 §4 contrast**: For non-matrimonial reserved
cases (e.g. penal dismissal from the clerical state, excommunication, or ordination nullity),
the Conference of Bishops permission is still required under c. 1425 §4 for a first-instance
single clerical judge. -/
theorem non_marriage_reserved_single_judge_requires_conference_permission
    (ct : CaseType) (b : BenchConfig)
    (hres : ct.requiresCollegiateBench = true)
    (hnotMar : ct ≠ .marriageNullity)
    (htier : b.tier = .firstInstance)
    (hsingle : b.isSingleClericalJudge = true)
    (hnoconf : b.conferencePermittedSingleJudge = false) :
    isLegitimateBench ct b = false := by
  have hcl : b.clericalJudges = 1 ∧ b.layJudges = 0 := by
    simpa [BenchConfig.isSingleClericalJudge] using hsingle
  have htot : b.totalJudges = 1 := by
    simp [BenchConfig.totalJudges, hcl.1, hcl.2]
  cases ct <;> simp [CaseType.requiresCollegiateBench] at hres
  · exact absurd rfl hnotMar
  · simp [isLegitimateBench, CaseType.requiresCollegiateBench,
      BenchConfig.isValidCollegiateBench, htot, htier, hsingle, hnoconf]
  · simp [isLegitimateBench, CaseType.requiresCollegiateBench,
      BenchConfig.isValidCollegiateBench, htot, htier, hsingle, hnoconf]
  · simp [isLegitimateBench, CaseType.requiresCollegiateBench,
      BenchConfig.isValidCollegiateBench, htot, htier, hsingle, hnoconf]

/-- **cc. 1421, 1425 §4, 1673 §3–4**: A bench with zero clerical judges (e.g., a sole lay
judge or an all-lay panel) is NEVER legitimate for any case type. -/
theorem zero_clerical_judges_never_legitimate (ct : CaseType) (b : BenchConfig)
    (hnocl : b.clericalJudges = 0) :
    isLegitimateBench ct b = false := by
  have hnotSingle : b.isSingleClericalJudge = false := by
    simp [BenchConfig.isSingleClericalJudge, hnocl]
  have hnotCol : b.isValidCollegiateBench ct = false := by
    cases ct <;> simp [BenchConfig.isValidCollegiateBench, hnocl]
  cases htier : b.tier <;>
    simp [isLegitimateBench, htier, hnocl, hnotSingle, hnotCol]

/-- **2015 *Mitis Iudex* c. 1673 §5 & c. 1441**: In second instance (appeal), a single judge
is NEVER legitimate for a marriage nullity case (or any c. 1425 §1 reserved case); the
appellate tribunal must always be collegiate for validity. -/
theorem second_instance_reserved_case_requires_collegiate_bench
    (ct : CaseType) (b : BenchConfig)
    (hres : ct.requiresCollegiateBench = true)
    (htier : b.tier = .secondInstanceAppellate)
    (hsingle : b.totalJudges = 1) :
    isLegitimateBench ct b = false := by
  have hnotCol : b.isValidCollegiateBench ct = false := by
    cases ct <;> simp [BenchConfig.isValidCollegiateBench, hsingle]
  simp [isLegitimateBench, htier, hres, hnotCol]

/-- **2015 *Mitis Iudex* c. 1673 §3 vs. c. 1421 §2**: A 3-judge college consisting of 1
clerical presiding judge and 2 lay judges is legitimate for marriage nullity (c. 1673 §3),
whereas in a penal excommunication trial c. 1421 §2 permits at most 1 lay judge. -/
theorem two_lay_judges_valid_in_marriage_but_not_penal :
    let b : BenchConfig := {
      tier := .firstInstance
      clericalJudges := 1
      layJudges := 2
      collegeCannotBeConstituted := false
      conferencePermittedSingleJudge := false
      bishopEntrustedSingleJudge := false
      usingSpecialMatrimonialProcess := false
    }
    isLegitimateBench .marriageNullity b = true ∧
    isLegitimateBench .penalExcommunication b = false := by
  decide

/-! ### Mandatory Participation of Promoter of Justice & Defender of the Bond (cc. 1430–1433) -/

/-- Participation record of a mandatory tribunal officer (Promoter of Justice under c. 1430
or Defender of the Bond under c. 1432) for evaluating c. 1433 validity of acts. -/
structure OfficerParticipation where
  /-- True iff the officer was lawfully cited to the trial (c. 1433). -/
  cited : Bool
  /-- True iff the officer actually took part in the trial even if not cited (c. 1433). -/
  actuallyIntervened : Bool
  /-- True iff, after inspecting the acts, the officer was at least able to fulfill their
  function before the sentence was rendered (c. 1433). -/
  inspectedActsBeforeSentence : Bool
  deriving DecidableEq, Repr, BEq

namespace OfficerParticipation

/-- **c. 1433**: A required officer's participation avoids invalidity of acts iff the officer
was cited, OR actually intervened even though not cited, OR after inspecting the acts was at
least able to fulfill their function before the sentence. -/
def satisfiesCan1433 (p : OfficerParticipation) : Bool :=
  p.cited || p.actuallyIntervened || p.inspectedActsBeforeSentence

/-- Default record representing total omission: not cited, did not intervene, and did not
inspect acts before sentence. -/
def omitted : OfficerParticipation := ⟨false, false, false⟩

theorem omitted_fails_can1433 : OfficerParticipation.omitted.satisfiesCan1433 = false := rfl

end OfficerParticipation

/-- Evaluates the validity of trial acts with respect to mandatory participation of the
Defender of the Bond (c. 1432) and the Promoter of Justice (c. 1430) under **c. 1433**. -/
def evaluateOfficerValidity (ct : CaseType)
    (defender : OfficerParticipation) (promoter : OfficerParticipation) : Validity :=
  let defenderOk := !ct.requiresDefenderOfBond || defender.satisfiesCan1433
  let promoterOk := !ct.requiresPromoterOfJustice || promoter.satisfiesCan1433
  if defenderOk && promoterOk then .valid else .invalid

/-- **cc. 1432–1433**: In a marriage nullity trial, if the Defender of the Bond was NOT
cited and neither actually intervened nor inspected the acts before the sentence, the acts
are **INVALID**. -/
theorem uncited_uninvolved_defender_invalidates_marriage_nullity_acts
    (defender promoter : OfficerParticipation)
    (hnotCited : defender.cited = false)
    (hnotInt : defender.actuallyIntervened = false)
    (hnotInsp : defender.inspectedActsBeforeSentence = false) :
    evaluateOfficerValidity .marriageNullity defender promoter = .invalid := by
  simp [evaluateOfficerValidity, CaseType.requiresDefenderOfBond,
    OfficerParticipation.satisfiesCan1433, hnotCited, hnotInt, hnotInsp]

/-- **cc. 1432–1433**: In a sacred ordination nullity trial, omitting the Defender of the
Bond without actual intervention or pre-sentence inspection invalidates the acts. -/
theorem uncited_uninvolved_defender_invalidates_ordination_nullity_acts
    (defender promoter : OfficerParticipation)
    (hnotCited : defender.cited = false)
    (hnotInt : defender.actuallyIntervened = false)
    (hnotInsp : defender.inspectedActsBeforeSentence = false) :
    evaluateOfficerValidity .sacredOrdinationNullity defender promoter = .invalid := by
  simp [evaluateOfficerValidity, CaseType.requiresDefenderOfBond,
    OfficerParticipation.satisfiesCan1433, hnotCited, hnotInt, hnotInsp]

/-- **cc. 1430, 1433**: In any penal or public-good case requiring the Promoter of Justice,
omitting the Promoter without actual intervention or pre-sentence inspection invalidates
the acts. -/
theorem uncited_uninvolved_promoter_invalidates_required_acts
    (ct : CaseType) (defender promoter : OfficerParticipation)
    (hreq : ct.requiresPromoterOfJustice = true)
    (hnotCited : promoter.cited = false)
    (hnotInt : promoter.actuallyIntervened = false)
    (hnotInsp : promoter.inspectedActsBeforeSentence = false) :
    evaluateOfficerValidity ct defender promoter = .invalid := by
  simp [evaluateOfficerValidity, hreq, OfficerParticipation.satisfiesCan1433,
    hnotCited, hnotInt, hnotInsp]

/-- **c. 1433 saving clause**: Even if the Defender of the Bond was not cited in a marriage
nullity trial, the acts remain valid if the Defender actually intervened OR inspected the
acts and could fulfill their function before the sentence. -/
theorem uncited_defender_saved_by_intervention_or_inspection
    (defender promoter : OfficerParticipation)
    (hcured : defender.actuallyIntervened = true ∨ defender.inspectedActsBeforeSentence = true) :
    evaluateOfficerValidity .marriageNullity defender promoter = .valid := by
  rcases hcured with hint | hinsp
  · simp [evaluateOfficerValidity, CaseType.requiresDefenderOfBond,
      CaseType.requiresPromoterOfJustice, OfficerParticipation.satisfiesCan1433, hint]
  · simp [evaluateOfficerValidity, CaseType.requiresDefenderOfBond,
      CaseType.requiresPromoterOfJustice, OfficerParticipation.satisfiesCan1433, hinsp]

/-! ## Section 3: Proofs, Moral Certitude & Favor of Law (cc. 1526, 1608, 1060) -/

/-- A factual allegation presented in a canonical trial for determining the burden of proof
under c. 1526 §§1–2. -/
structure Allegation where
  /-- True iff the matter is presumed by the law itself (c. 1526 §2 n. 1°). -/
  presumedByLaw : Bool
  /-- True iff the fact alleged by one party is admitted by the other (c. 1526 §2 n. 2°). -/
  admittedByOpposingParty : Bool
  /-- True iff the law or the judge nevertheless demands proof (e.g., marriage nullity and
  other public-good cases under cc. 1526 §2 n. 2°, 1536 §2). -/
  lawOrJudgeRequiresProof : Bool
  deriving DecidableEq, Repr, BEq

/-- **c. 1526 §§1–2**: Determines whether the party asserting `a` bears the burden of proof
(*onus probandi incumbit ei qui asserit*). Matters presumed by law need no proof; facts
admitted by the opposing party need no proof UNLESS the law or judge nevertheless demands it. -/
def allegationRequiresProof (a : Allegation) : Bool :=
  !a.presumedByLaw && (!a.admittedByOpposingParty || a.lawOrJudgeRequiresProof)

/-- **c. 1526 §2 n. 1°**: What is presumed by the law itself does not require proof. -/
theorem presumed_by_law_requires_no_proof (a : Allegation) (h : a.presumedByLaw = true) :
    allegationRequiresProof a = false := by
  simp [allegationRequiresProof, h]

/-- **c. 1526 §2 n. 2°**: Even when both spouses/parties admit a fact, if the law or judge
requires proof (as in marriage nullity / public-good cases), the burden of proof remains. -/
theorem admitted_fact_still_requires_proof_when_law_demands (a : Allegation)
    (hnotPres : a.presumedByLaw = false)
    (hdemands : a.lawOrJudgeRequiresProof = true) :
    allegationRequiresProof a = true := by
  simp [allegationRequiresProof, hnotPres, hdemands]

/-- Evidentiary state in the judge's mind at the time of pronouncing sentence (c. 1608 §§1–3). -/
structure ProofState where
  /-- True iff the judge's conviction is derived from the acts and proofs of the case
  (*ex actis et probatis*, c. 1608 §2), rather than merely private knowledge. -/
  derivedFromActsAndProofs : Bool
  /-- True iff the judge's conscience reaches firmness excluding prudent positive doubt
  regarding the matter to be decided (c. 1608 §§1, 3). -/
  excludesPrudentDoubt : Bool
  /-- True iff the appraisal of proofs respects all statutory prescripts on the efficacy of
  certain proofs (c. 1608 §3). -/
  respectsLegalProofPrescripts : Bool
  deriving DecidableEq, Repr, BEq

namespace ProofState

/-- **c. 1608 §§1–3**: The judge possesses canonical **moral certitude** iff conviction is
derived *ex actis et probatis*, excludes prudent doubt, and respects legal proof prescripts. -/
def hasMoralCertitude (ps : ProofState) : Bool :=
  ps.derivedFromActsAndProofs && ps.excludesPrudentDoubt && ps.respectsLegalProofPrescripts

/-- **c. 1608 §2**: Private knowledge outside the acts and proofs can NEVER supply canonical
moral certitude. -/
theorem private_knowledge_cannot_supply_moral_certitude (ps : ProofState)
    (hnotActs : ps.derivedFromActsAndProofs = false) :
    ps.hasMoralCertitude = false := by
  simp [hasMoralCertitude, hnotActs]

end ProofState

/-- Required judicial pronouncement under c. 1608 §§1, 4 and c. 1060. -/
inductive SentencePronouncement where
  /-- Petitioner's claim or nullity is established (*constat de nullitate* / affirmative). -/
  | affirmative
  /-- Petitioner's right is not established; respondent is dismissed as absolved (c. 1608 §4). -/
  | notEstablishedDismissRespondent
  /-- Judge must pronounce for the status enjoying the favor of law — e.g.,
  *non constat de nullitate*, upholding the validity of marriage (cc. 1060, 1608 §4). -/
  | upholdFavorOfLaw
  deriving DecidableEq, Repr, BEq

/-- **c. 1608 §§1–4 & c. 1060**: Evaluates the legally required judicial pronouncement. -/
def pronounceSentence (ct : CaseType) (ps : ProofState) : SentencePronouncement :=
  if ps.hasMoralCertitude then
    .affirmative
  else if ct.hasFavorOfLaw then
    .upholdFavorOfLaw
  else
    .notEstablishedDismissRespondent

/-- **c. 1608 §1**: An affirmative sentence may be pronounced if and only if the judge has
attained moral certitude derived from the acts and proofs. -/
theorem affirmative_sentence_iff_moral_certitude (ct : CaseType) (ps : ProofState) :
    pronounceSentence ct ps = .affirmative ↔ ps.hasMoralCertitude = true := by
  cases h : ps.hasMoralCertitude <;> cases hf : ct.hasFavorOfLaw <;>
    simp [pronounceSentence, h, hf]

/-- **c. 1608 §§1, 4**: Absence of moral certitude strictly blocks an affirmative sentence. -/
theorem no_moral_certitude_blocks_affirmative (ct : CaseType) (ps : ProofState)
    (hno : ps.hasMoralCertitude = false) :
    pronounceSentence ct ps ≠ .affirmative := by
  intro haff
  have hcert := (affirmative_sentence_iff_moral_certitude ct ps).mp haff
  rw [hno] at hcert
  cases hcert

/-- **cc. 1060, 1608 §4**: In a marriage nullity trial, if the judge fails to attain moral
certitude (derived *ex actis et probatis*), the judge MUST pronounce *non constat de
nullitate*, upholding the validity of the marriage (*favor matrimonii*). -/
theorem marriage_nullity_doubt_upholds_bond (ps : ProofState)
    (hno : ps.hasMoralCertitude = false) :
    pronounceSentence .marriageNullity ps = .upholdFavorOfLaw := by
  simp [pronounceSentence, hno, CaseType.hasFavorOfLaw]

/-- **c. 1608 §4**: In an ordinary contentious or penal case lacking favor of the opposing
status, absence of moral certitude mandates pronouncing that the petitioner's right is not
established and dismissing the respondent as absolved. -/
theorem non_favor_case_doubt_dismisses_respondent (ct : CaseType) (ps : ProofState)
    (hnoFavor : ct.hasFavorOfLaw = false)
    (hnoCert : ps.hasMoralCertitude = false) :
    pronounceSentence ct ps = .notEstablishedDismissRespondent := by
  simp [pronounceSentence, hnoCert, hnoFavor]

/-! ## Section 4: Nullity of Sentences — Irremediable vs. Remediable (cc. 1619–1627) -/

/-- All **8 grounds of irremediable nullity** (*vitium nullitatis insanabilis*) of a judicial
sentence under **c. 1620 nn. 1°–8°**. -/
inductive IrremediableNullityGround where
  /-- c. 1620 n. 1°: Rendered by an absolutely incompetent judge (cf. c. 1406). -/
  | absolutelyIncompetentJudge
  /-- c. 1620 n. 2°: Rendered by a person who lacks the power of judging in the tribunal. -/
  | lackedPowerOfJudging
  /-- c. 1620 n. 3°: Judge rendered the sentence coerced by force or grave fear. -/
  | coercedByForceOrGraveFear
  /-- c. 1620 n. 4°: Trial took place without the judicial petition of c. 1501 or was not
  instituted against some respondent. -/
  | noJudicialPetitionOrNoRespondent
  /-- c. 1620 n. 5°: Rendered between parties, at least one of whom lacked standing to stand
  in trial (*legitima persona standi in iudicio*). -/
  | partyLackedStanding
  /-- c. 1620 n. 6°: Someone acted in the name of another without a legitimate mandate. -/
  | actedWithoutLegitimateMandate
  /-- c. 1620 n. 7°: The right of defense was denied to one or the other party. -/
  | rightOfDefenseDenied
  /-- c. 1620 n. 8°: The controversy was not decided even partially. -/
  | controversyNotEvenPartiallyDecided
  deriving DecidableEq, Repr, BEq

/-- Complete enumeration of all 8 irremediable nullity grounds of c. 1620. -/
def allIrremediableNullityGrounds : List IrremediableNullityGround :=
  [ .absolutelyIncompetentJudge
  , .lackedPowerOfJudging
  , .coercedByForceOrGraveFear
  , .noJudicialPetitionOrNoRespondent
  , .partyLackedStanding
  , .actedWithoutLegitimateMandate
  , .rightOfDefenseDenied
  , .controversyNotEvenPartiallyDecided ]

theorem irremediable_grounds_count : allIrremediableNullityGrounds.length = 8 := rfl

theorem every_irremediable_ground_enumerated (g : IrremediableNullityGround) :
    g ∈ allIrremediableNullityGrounds := by
  cases g <;> simp [allIrremediableNullityGrounds]

/-- All **6 grounds of remediable nullity** (*vitium nullitatis sanabilis*) of a judicial
sentence under **c. 1622 nn. 1°–6°**. -/
inductive RemediableNullityGround where
  /-- c. 1622 n. 1°: Rendered by a non-legitimate number of judges contrary to c. 1425 §1. -/
  | illegitimateNumberOfJudges
  /-- c. 1622 n. 2°: Does not contain the motives or reasons for the decision. -/
  | lacksMotivesOrReasons
  /-- c. 1622 n. 3°: Lacks the signatures prescribed by law. -/
  | lacksRequiredSignatures
  /-- c. 1622 n. 4°: Does not indicate the year, month, day, and place in which it was rendered. -/
  | lacksDateOrPlace
  /-- c. 1622 n. 5°: Based on a null judicial act whose nullity has not been sanated under c. 1619. -/
  | basedOnUnsanatedNullAct
  /-- c. 1622 n. 6°: Rendered against a party legitimately absent according to c. 1593 §2. -/
  | renderedAgainstLegitimatelyAbsentParty
  deriving DecidableEq, Repr, BEq

/-- Complete enumeration of all 6 remediable nullity grounds of c. 1622. -/
def allRemediableNullityGrounds : List RemediableNullityGround :=
  [ .illegitimateNumberOfJudges
  , .lacksMotivesOrReasons
  , .lacksRequiredSignatures
  , .lacksDateOrPlace
  , .basedOnUnsanatedNullAct
  , .renderedAgainstLegitimatelyAbsentParty ]

theorem remediable_grounds_count : allRemediableNullityGrounds.length = 6 := rfl

theorem every_remediable_ground_enumerated (g : RemediableNullityGround) :
    g ∈ allRemediableNullityGrounds := by
  cases g <;> simp [allRemediableNullityGrounds]

/-- Overall nullity classification of a canonical sentence (cc. 1620–1623). -/
inductive NullitySeverity where
  /-- No defect of nullity; the sentence is valid. -/
  | none
  /-- Suffers from remediable nullity (c. 1622; 3-month complaint window, c. 1623). -/
  | remediable
  /-- Suffers from irremediable nullity (c. 1620; perpetual by exception, 10 years by
  action, c. 1621). -/
  | irremediable
  deriving DecidableEq, Repr, BEq

/-- Defect profile of a judicial sentence listing any irremediable (c. 1620) and remediable
(c. 1622) nullity grounds present. -/
structure SentenceDefectProfile where
  irremediableGrounds : List IrremediableNullityGround
  remediableGrounds : List RemediableNullityGround
  deriving DecidableEq, Repr, BEq

/-- Classifies the overall nullity severity of a sentence; any c. 1620 irremediable ground
dominates c. 1622 remediable grounds. -/
def classifySentenceNullity (p : SentenceDefectProfile) : NullitySeverity :=
  if !p.irremediableGrounds.isEmpty then
    .irremediable
  else if !p.remediableGrounds.isEmpty then
    .remediable
  else
    .none

/-- Procedural mode for proposing a complaint of nullity (*querela nullitatis*, cc. 1621, 1623). -/
inductive NullityComplaintMode where
  /-- Proposed affirmatively by way of action before the judge who rendered the sentence. -/
  | byAction
  /-- Proposed defensively by way of exception when enforcement is sought. -/
  | byException
  deriving DecidableEq, Repr, BEq

/-- **c. 1621**: Statutory time limit for proposing a complaint of irremediable nullity by
way of action: **10 years** (= `120` months) from the date of publication of the sentence. -/
def irremediableActionWindowMonths : Nat := 120

/-- **c. 1623**: Statutory time limit for proposing a complaint of remediable nullity:
**3 months** from the notice of publication of the sentence. -/
def remediableComplaintWindowMonths : Nat := 3

/-- Evaluates whether a complaint of nullity (*querela nullitatis*) may still be proposed
given `severity`, `mode`, and `monthsSincePublication` (cc. 1621, 1623):
- Valid sentence (`.none`): no complaint of nullity lies.
- Irremediable nullity (c. 1621): by way of exception **in perpetuity** (unbounded); by way
  of action within **10 years** (`120` months).
- Remediable nullity (c. 1623): within **3 months** from notice of publication. -/
def canProposeNullityComplaint (severity : NullitySeverity) (mode : NullityComplaintMode)
    (monthsSincePublication : Nat) : Bool :=
  match severity with
  | .none => false
  | .irremediable =>
    match mode with
    | .byException => true
    | .byAction => decide (monthsSincePublication ≤ irremediableActionWindowMonths)
  | .remediable =>
    decide (monthsSincePublication ≤ remediableComplaintWindowMonths)

/-- Structural bridge deriving a `SentenceDefectProfile` from competence (cc. 1404–1406),
bench composition (c. 1425 §1, c. 1673), mandatory officers (cc. 1430–1433), and any
additional c. 1620/1622 defects. -/
def deriveDefectProfile
    (comp : CompetenceStatus)
    (benchLegit : Bool)
    (officers : Validity)
    (nullActSanatedUnderCan1619 : Bool)
    (extraIrremediable : List IrremediableNullityGround := [])
    (extraRemediable : List RemediableNullityGround := []) : SentenceDefectProfile :=
  let irrem :=
    (if comp.causesIrremediableNullity then [.absolutelyIncompetentJudge] else []) ++
    extraIrremediable
  let rem :=
    (if !benchLegit then [.illegitimateNumberOfJudges] else []) ++
    (if officers = .invalid && !nullActSanatedUnderCan1619 then
      [.basedOnUnsanatedNullAct]
     else []) ++
    extraRemediable
  ⟨irrem, rem⟩

/-- Any c. 1620 ground causes irremediable nullity, even if c. 1622 remediable grounds are
also present. -/
theorem irremediable_ground_dominates_remediable
    (g : IrremediableNullityGround) (gs : List IrremediableNullityGround)
    (rs : List RemediableNullityGround) :
    classifySentenceNullity ⟨g :: gs, rs⟩ = .irremediable := by
  simp [classifySentenceNullity]

/-- **c. 1621**: A complaint of irremediable nullity can be raised by way of exception in
perpetuity, no matter how many months have elapsed. -/
theorem irremediable_nullity_exception_perpetual (months : Nat) :
    canProposeNullityComplaint .irremediable .byException months = true := rfl

/-- **c. 1621**: A complaint of irremediable nullity by way of action is admissible iff at
most 10 years (`120` months) have elapsed since publication. -/
theorem irremediable_nullity_action_iff_within_ten_years (months : Nat) :
    canProposeNullityComplaint .irremediable .byAction months = true ↔ months ≤ 120 := by
  dsimp [canProposeNullityComplaint, irremediableActionWindowMonths]
  exact decide_eq_true_iff

/-- **c. 1623**: A complaint of remediable nullity is admissible iff at most 3 months have
elapsed since notice of publication. -/
theorem remediable_nullity_iff_within_three_months (mode : NullityComplaintMode) (months : Nat) :
    canProposeNullityComplaint .remediable mode months = true ↔ months ≤ 3 := by
  dsimp [canProposeNullityComplaint, remediableComplaintWindowMonths]
  exact decide_eq_true_iff

/-- **cc. 1621 vs. 1623 contrast**: After 3 months and up to 10 years (`3 < m ≤ 120`), a
remediable nullity complaint has expired while an irremediable nullity complaint remains
open both by action and by exception. -/
theorem remediable_expires_while_irremediable_action_survives (m : Nat)
    (hgt : 3 < m) (hle : m ≤ 120) :
    canProposeNullityComplaint .remediable .byAction m = false ∧
    canProposeNullityComplaint .irremediable .byAction m = true ∧
    canProposeNullityComplaint .irremediable .byException m = true := by
  have hnotle : ¬ (m ≤ 3) := by omega
  simp [canProposeNullityComplaint, remediableComplaintWindowMonths,
    irremediableActionWindowMonths, hnotle, hle]

/-- **Cross-section bridge (cc. 1404, 1406 §1 → c. 1620 n. 1°)**: Any purported sentence
against the Roman Pontiff automatically classifies as irremediably null. -/
theorem prima_sedes_violation_yields_irremediable_nullity
    (tribunal : TribunalTier) (benchLegit : Bool) (officers : Validity) (sanated : Bool) :
    classifySentenceNullity
      (deriveDefectProfile (evaluateCompetence tribunal .romanPontiff)
        benchLegit officers sanated) = .irremediable := by
  simp [evaluateCompetence, CompetenceStatus.causesIrremediableNullity,
    deriveDefectProfile, classifySentenceNullity]

/-- **Cross-section bridge (cc. 1432, 1433 → c. 1622 n. 5°)**: In a marriage nullity trial
with a competent tribunal and legitimate bench, omitting the Defender of the Bond (without
intervention, inspection, or c. 1619 sanation) renders the sentence remediably null. -/
theorem uncited_defender_yields_remediable_nullity_if_unsanated
    (promoter : OfficerParticipation) :
    classifySentenceNullity
      (deriveDefectProfile .competent true
        (evaluateOfficerValidity .marriageNullity OfficerParticipation.omitted promoter)
        false) = .remediable := by
  simp [evaluateOfficerValidity, CaseType.requiresDefenderOfBond,
    OfficerParticipation.omitted, OfficerParticipation.satisfiesCan1433,
    CompetenceStatus.causesIrremediableNullity, deriveDefectProfile, classifySentenceNullity]

/-! ## Section 5: *Res Iudicata*, Appeals & Status of Persons (cc. 1630, 1641–1644) -/

/-- **c. 1630 §1**: Peremptory time limit for introducing a judicial appeal before the judge
who rendered the sentence: **15 useful days** from notice of publication. -/
def judicialAppealWindowUsefulDays : Nat := 15

/-- **c. 1644 §1**: Peremptory time limit for bringing forward new and grave proofs or
arguments after proposing a challenge (*nova propositio causae*) in a status-of-persons
case: **30 days**. -/
def novaPropositioProofWindowDays : Nat := 30

/-- The four statutory triggers by which a valid sentence in an eligible case passes into
*res iudicata* under **c. 1641 nn. 1°–4°**. -/
inductive ResIudicataTrigger where
  /-- c. 1641 n. 1°: Two conforming sentences rendered between the same parties over the
  same petition on the same grounds. -/
  | twoConformingSentences
  /-- c. 1641 n. 2°: An appeal against the sentence was not introduced within the useful
  time (15 useful days, c. 1630 §1). -/
  | appealDeadlineExpired
  /-- c. 1641 n. 3°: At the appellate grade, the trial was abated or renounced. -/
  | appealAbatedOrRenounced
  /-- c. 1641 n. 4°: A definitive sentence was rendered from which there is no appeal
  according to c. 1629. -/
  | nonAppealableDefinitiveSentence
  deriving DecidableEq, Repr, BEq

/-- Context for determining whether a sentence passes into *res iudicata* (cc. 1641–1643). -/
structure FinalityContext where
  caseType : CaseType
  nullitySeverity : NullitySeverity
  trigger : Option ResIudicataTrigger
  deriving DecidableEq, Repr, BEq

/-- **cc. 1641–1643**: A sentence passes into *res iudicata* iff:
1. The case does **NOT** concern the status of persons (**c. 1643**),
2. The sentence suffers from no defect of nullity (`nullitySeverity = .none`), and
3. One of the four statutory triggers of **c. 1641** has occurred. -/
def passesIntoResIudicata (ctx : FinalityContext) : Bool :=
  !ctx.caseType.concernsStatusOfPersons &&
  decide (ctx.nullitySeverity = .none) &&
  ctx.trigger.isSome

/-- **c. 1643**: Cases concerning the **status of persons** NEVER become *res iudicata*,
regardless of conforming sentences, expired appeal windows, or any c. 1641 trigger. -/
theorem status_of_persons_never_res_iudicata (ctx : FinalityContext)
    (hstatus : ctx.caseType.concernsStatusOfPersons = true) :
    passesIntoResIudicata ctx = false := by
  simp [passesIntoResIudicata, hstatus]

/-- **c. 1643 corollary**: Marriage nullity cases NEVER become *res iudicata*. -/
theorem marriage_nullity_never_res_iudicata
    (sev : NullitySeverity) (trig : Option ResIudicataTrigger) :
    passesIntoResIudicata ⟨.marriageNullity, sev, trig⟩ = false := by
  exact status_of_persons_never_res_iudicata ⟨.marriageNullity, sev, trig⟩ rfl

/-- **c. 1643 corollary**: Sacred ordination nullity cases NEVER become *res iudicata*. -/
theorem ordination_nullity_never_res_iudicata
    (sev : NullitySeverity) (trig : Option ResIudicataTrigger) :
    passesIntoResIudicata ⟨.sacredOrdinationNullity, sev, trig⟩ = false := by
  exact status_of_persons_never_res_iudicata ⟨.sacredOrdinationNullity, sev, trig⟩ rfl

/-- **c. 1643 corollary**: Cases of separation of spouses NEVER become *res iudicata*. -/
theorem separation_of_spouses_never_res_iudicata
    (sev : NullitySeverity) (trig : Option ResIudicataTrigger) :
    passesIntoResIudicata ⟨.separationOfSpouses, sev, trig⟩ = false := by
  exact status_of_persons_never_res_iudicata ⟨.separationOfSpouses, sev, trig⟩ rfl

/-- **c. 1641**: A valid sentence in an ordinary contentious case passes into *res iudicata*
once any of the four c. 1641 triggers occurs. -/
theorem ordinary_contentious_passes_into_res_iudicata (t : ResIudicataTrigger) :
    passesIntoResIudicata ⟨.ordinaryContentious, .none, some t⟩ = true := by
  rfl

/-- A sentence suffering from remediable or irremediable nullity cannot pass into *res iudicata*. -/
theorem null_sentence_never_res_iudicata (ctx : FinalityContext)
    (hnull : ctx.nullitySeverity ≠ .none) :
    passesIntoResIudicata ctx = false := by
  cases h : ctx.nullitySeverity
  · exact absurd h hnull
  · simp [passesIntoResIudicata, h]
  · simp [passesIntoResIudicata, h]

/-- Request for a new presentation of a case (*nova propositio causae*) before the appellate
tribunal after two conforming sentences in a status-of-persons case (**c. 1644 §§1–2**). -/
structure NovaPropositioRequest where
  caseType : CaseType
  /-- True iff new and grave proofs or arguments are brought forward (c. 1644 §1). -/
  hasNewAndGraveProofsOrArguments : Bool
  /-- Days elapsed from the proposed challenge until submission of the new proofs/arguments
  (peremptory limit of 30 days, c. 1644 §1). -/
  daysToPresentProofs : Nat
  /-- Years elapsed since the prior sentence (unbounded: recourse lies at *any* time,
  *quovis tempore*, c. 1644 §1). -/
  yearsSincePriorSentence : Nat
  deriving DecidableEq, Repr, BEq

/-- **c. 1644 §1**: Evaluates whether a *nova propositio causae* is admissible: the case
must concern the status of persons, new and grave proofs or arguments must be offered, and
they must be presented within the peremptory 30-day window from the challenge — with NO
expiration based on years elapsed since the prior sentence. -/
def admissibleForNovaPropositio (req : NovaPropositioRequest) : Bool :=
  req.caseType.concernsStatusOfPersons &&
  req.hasNewAndGraveProofsOrArguments &&
  decide (req.daysToPresentProofs ≤ novaPropositioProofWindowDays)

/-- **cc. 1643–1644 §1**: Any status-of-persons case can ALWAYS be reopened at any time
(*quovis tempore*, regardless of `yearsSincePriorSentence`), provided new and grave proofs
or arguments are presented within the 30-day peremptory window. -/
theorem status_case_reopenable_at_any_time
    (ct : CaseType) (hstatus : ct.concernsStatusOfPersons = true)
    (days years : Nat) (hdays : days ≤ 30) :
    admissibleForNovaPropositio ⟨ct, true, days, years⟩ = true := by
  simp [admissibleForNovaPropositio, novaPropositioProofWindowDays, hstatus, hdays]

/-- **c. 1644 §1**: Without new and grave proofs or arguments, *nova propositio* is barred. -/
theorem nova_propositio_requires_new_grave_proofs (req : NovaPropositioRequest)
    (hno : req.hasNewAndGraveProofsOrArguments = false) :
    admissibleForNovaPropositio req = false := by
  simp [admissibleForNovaPropositio, hno]

/-- **c. 1644 §1**: Presenting new proofs beyond the 30-day peremptory limit bars admission. -/
theorem nova_propositio_barred_after_30_days (req : NovaPropositioRequest)
    (hlate : req.daysToPresentProofs > 30) :
    admissibleForNovaPropositio req = false := by
  have hnotle : ¬ (req.daysToPresentProofs ≤ 30) := by omega
  simp [admissibleForNovaPropositio, novaPropositioProofWindowDays, hnotle]

/-! ## Section 6: 2015 *Mitis Iudex Dominus Iesus* Marriage Nullity Processes (cc. 1671–1691) -/

/-! ### 6A. Ordinary Matrimonial Nullity Process Executability (c. 1679 vs. pre-2015 c. 1682) -/

/-- State of an ordinary marriage nullity sentence for determining executability under the
2015 *Mitis Iudex* reform (c. 1679) vs. the original 1983 rule (former c. 1682 §1). -/
structure OrdinaryNullitySentenceState where
  /-- True iff the sentence first declared the nullity of the marriage (affirmative). -/
  isFirstAffirmative : Bool
  /-- Nullity severity of the sentence itself (must be `.none` to be executable). -/
  nullitySeverity : NullitySeverity
  /-- Useful days elapsed since notice of publication of the sentence (cc. 1630 §1, 1679). -/
  usefulDaysSincePublication : Nat
  /-- True iff a party, Defender of the Bond, or Promoter of Justice filed a timely appeal
  under c. 1680 §1. -/
  appealFiled : Bool
  /-- True iff a second conforming sentence declaring nullity has already been rendered. -/
  hasSecondConformingSentence : Bool
  deriving DecidableEq, Repr, BEq

/-- True iff the 15-useful-day appeal window of c. 1630 §1 has completely elapsed. -/
def appealWindowElapsed (usefulDays : Nat) : Bool :=
  decide (usefulDays > judicialAppealWindowUsefulDays)

/-- **2015 *Mitis Iudex Dominus Iesus*, c. 1679**: A valid sentence that first declared the
nullity of the marriage becomes **executable** once the 15-useful-day appeal terms of
cc. 1630–1633 have elapsed without an appeal (or upon a second conforming sentence). -/
def isExecutableUnderMitisIudex (s : OrdinaryNullitySentenceState) : Bool :=
  decide (s.nullitySeverity = .none) &&
  (s.hasSecondConformingSentence ||
   (s.isFirstAffirmative && !s.appealFiled && appealWindowElapsed s.usefulDaysSincePublication))

/-- **Original 1983 CIC former c. 1682 §1** (historical baseline): Prior to 2015 *Mitis
Iudex*, executability required mandatory automatic review and a **second conforming
sentence**. -/
def isExecutableUnderPre2015Code (s : OrdinaryNullitySentenceState) : Bool :=
  decide (s.nullitySeverity = .none) && s.hasSecondConformingSentence

/-- **2015 *Mitis Iudex* c. 1679**: A single valid affirmative sentence declaring marriage
nullity becomes executable once more than 15 useful days pass without appeal, even without
a second conforming sentence. -/
theorem mitis_iudex_single_affirmative_executable_when_unappealed
    (days : Nat) (helapsed : days > 15) :
    isExecutableUnderMitisIudex ⟨true, .none, days, false, false⟩ = true := by
  simp [isExecutableUnderMitisIudex, appealWindowElapsed, judicialAppealWindowUsefulDays,
    helapsed]

/-- **2015 *Mitis Iudex* reform contrast (c. 1679 vs. pre-2015 c. 1682 §1)**: An unappealed
first affirmative sentence after 16 useful days IS executable under 2015 *Mitis Iudex*,
whereas it was NOT executable under the 1983 mandatory double-conforming rule. -/
theorem mitis_iudex_abolished_mandatory_double_conforming :
    let s : OrdinaryNullitySentenceState := ⟨true, .none, 16, false, false⟩
    isExecutableUnderMitisIudex s = true ∧ isExecutableUnderPre2015Code s = false := by
  decide

/-- **cc. 1679, 1680**: Filing a timely appeal suspends executability of a first affirmative
sentence until a confirming decree or second conforming sentence is rendered. -/
theorem appeal_suspends_first_affirmative_executability
    (s : OrdinaryNullitySentenceState)
    (happeal : s.appealFiled = true)
    (hnoSecond : s.hasSecondConformingSentence = false) :
    isExecutableUnderMitisIudex s = false := by
  simp [isExecutableUnderMitisIudex, happeal, hnoSecond]

/-- **cc. 1630 §1, 1679**: A first affirmative sentence is NOT yet executable while the
15-useful-day appeal window is still open (`usefulDaysSincePublication ≤ 15`). -/
theorem first_affirmative_not_executable_during_appeal_window
    (s : OrdinaryNullitySentenceState)
    (hwithin : s.usefulDaysSincePublication ≤ 15)
    (hnoSecond : s.hasSecondConformingSentence = false) :
    isExecutableUnderMitisIudex s = false := by
  have hnotgt : ¬ (s.usefulDaysSincePublication > 15) := by omega
  simp [isExecutableUnderMitisIudex, appealWindowElapsed, judicialAppealWindowUsefulDays,
    hnoSecond, hnotgt]

/-- **Monotonicity of the 2015 reform**: Every sentence executable under the pre-2015 Code
remains executable under 2015 *Mitis Iudex*. -/
theorem mitis_iudex_preserves_pre2015_executability (s : OrdinaryNullitySentenceState) :
    isExecutableUnderPre2015Code s = true → isExecutableUnderMitisIudex s = true := by
  intro h
  cases hsev : s.nullitySeverity <;> cases hsec : s.hasSecondConformingSentence <;>
    simp_all [isExecutableUnderPre2015Code, isExecutableUnderMitisIudex]

/-- **Synthesis of 2015 *Mitis Iudex* c. 1679 with cc. 1643–1644**: An unappealed first
affirmative marriage nullity sentence after the 15-useful-day window elapses becomes
**executable** under c. 1679, yet STILL **never becomes *res iudicata*** under c. 1643
and remains open to *nova propositio causae* at any later year upon new and grave proofs
within 30 days under c. 1644 §1. -/
theorem mitis_iudex_executable_yet_never_res_iudicata (daysAfterPub yearsLater : Nat)
    (helapsed : daysAfterPub > 15) :
    isExecutableUnderMitisIudex ⟨true, .none, daysAfterPub, false, false⟩ = true ∧
    passesIntoResIudicata ⟨.marriageNullity, .none, some .appealDeadlineExpired⟩ = false ∧
    admissibleForNovaPropositio ⟨.marriageNullity, true, 15, yearsLater⟩ = true := by
  refine ⟨?_, ?_, ?_⟩
  · exact mitis_iudex_single_affirmative_executable_when_unappealed daysAfterPub helapsed
  · exact marriage_nullity_never_res_iudicata .none (some .appealDeadlineExpired)
  · exact status_case_reopenable_at_any_time .marriageNullity rfl 15 yearsLater (by decide)

/-! ### 6B. Briefer Matrimonial Process before the Bishop (*Processus Brevior*, cc. 1683–1687) -/

/-- Spousal petition and consent configuration for the briefer matrimonial process
(**c. 1683 n. 1°**). -/
inductive SpousalPetitionMode where
  /-- Both spouses jointly propose the petition (c. 1683 n. 1°). -/
  | bothSpousesJointly
  /-- One spouse proposes the petition with the consent of the other (c. 1683 n. 1°). -/
  | oneSpouseWithOthersConsent
  /-- One spouse petitions unilaterally without the other spouse's consent. -/
  | unilateralWithoutConsent
  deriving DecidableEq, Repr, BEq

namespace SpousalPetitionMode

/-- **c. 1683 n. 1°**: Returns `true` iff the petition is proposed by both spouses or by one
with the consent of the other. -/
def satisfiesCan1683 : SpousalPetitionMode → Bool
  | .bothSpousesJointly => true
  | .oneSpouseWithOthersConsent => true
  | .unilateralWithoutConsent => false

end SpousalPetitionMode

/-- Admissibility prerequisites for the briefer matrimonial process (*processus brevior*,
**cc. 1683, 1685–1686**). -/
structure BrieferProcessAdmissibility where
  /-- Petition mode of the spouses (c. 1683 n. 1°). -/
  petitionMode : SpousalPetitionMode
  /-- True iff circumstances of things and persons, supported by testimonies and records,
  do not demand a more accurate inquiry and render the nullity **manifest** (c. 1683 n. 2°). -/
  circumstancesRenderNullityManifest : Bool
  /-- True iff the Defender of the Bond was cited and able to submit observations
  (cc. 1432–1433, 1685–1686). -/
  defenderOfBondParticipated : Bool
  deriving DecidableEq, Repr, BEq

/-- **cc. 1683, 1685–1686**: Checks whether a marriage nullity petition is admissible for
the *processus brevior*. -/
def admissibleForBrieferProcess (adm : BrieferProcessAdmissibility) : Bool :=
  adm.petitionMode.satisfiesCan1683 &&
  adm.circumstancesRenderNullityManifest &&
  adm.defenderOfBondParticipated

/-- Judge attempting to pronounce the sentence in a *processus brevior* (c. 1687 §1). -/
inductive BrieferProcessJudge where
  /-- The Diocesan Bishop himself (sole competent judge under cc. 1683, 1687 §1). -/
  | diocesanBishop
  /-- The Judicial Vicar (may admit libellus and instruct under c. 1685, but CANNOT issue
  the c. 1687 §1 sentence). -/
  | judicialVicar
  /-- Single clerical judge under c. 1673 §4. -/
  | singleClericalJudge
  /-- Ordinary 3-judge collegiate tribunal. -/
  | collegiateTribunal
  deriving DecidableEq, Repr, BEq

/-- Legal outcome of a *processus brevior* adjudication under **cc. 1683, 1687 §1**. -/
inductive BrieferProcessOutcome where
  /-- Diocesan Bishop reached moral certitude and issues an affirmative sentence declaring
  the nullity of the marriage (c. 1687 §1). -/
  | affirmativeNullitySentence
  /-- Diocesan Bishop did NOT reach moral certitude and MUST remit the case to the ordinary
  process (*ad ordinarium tramitem remittat*, c. 1687 §1). -/
  | remitToOrdinaryProcess
  /-- c. 1683 admissibility requirements were not met; case must proceed via ordinary process. -/
  | inadmissibleUseOrdinaryProcess
  /-- Purported judge is NOT the Diocesan Bishop; lacks competence to pronounce a
  *processus brevior* sentence (cc. 1683, 1687 §1). -/
  | incompetentJudge
  deriving DecidableEq, Repr, BEq

/-- **2015 *Mitis Iudex* cc. 1683, 1687 §1**: Evaluates the outcome of a *processus brevior*
matrimonial nullity case. Crucially:
1. Requires joint/consented petition (c. 1683 n. 1°), manifest nullity (c. 1683 n. 2°), and
   participation of the Defender of the Bond (cc. 1433, 1685–1686).
2. Only the **Diocesan Bishop** himself may issue the sentence (c. 1687 §1).
3. If the Diocesan Bishop reaches moral certitude, he issues the affirmative sentence;
   if NOT, he MUST remit the case to the ordinary process (c. 1687 §1). -/
def evaluateBrieferProcess (adm : BrieferProcessAdmissibility)
    (judge : BrieferProcessJudge) (proofs : ProofState) : BrieferProcessOutcome :=
  if !admissibleForBrieferProcess adm then
    .inadmissibleUseOrdinaryProcess
  else if judge ≠ .diocesanBishop then
    .incompetentJudge
  else if proofs.hasMoralCertitude then
    .affirmativeNullitySentence
  else
    .remitToOrdinaryProcess

/-- **c. 1683 n. 1°**: A unilateral petition without the other spouse's consent is
inadmissible for the *processus brevior*. -/
theorem briefer_process_rejects_unilateral_petition
    (manifest defPart : Bool) (judge : BrieferProcessJudge) (proofs : ProofState) :
    evaluateBrieferProcess ⟨.unilateralWithoutConsent, manifest, defPart⟩ judge proofs =
      .inadmissibleUseOrdinaryProcess := by
  simp [evaluateBrieferProcess, admissibleForBrieferProcess,
    SpousalPetitionMode.satisfiesCan1683]

/-- **c. 1683 n. 2°**: Without circumstances rendering nullity **manifest**, the *processus
brevior* is inadmissible and the case must use the ordinary process. -/
theorem briefer_process_requires_manifest_nullity
    (mode : SpousalPetitionMode) (defPart : Bool)
    (judge : BrieferProcessJudge) (proofs : ProofState) :
    evaluateBrieferProcess ⟨mode, false, defPart⟩ judge proofs =
      .inadmissibleUseOrdinaryProcess := by
  simp [evaluateBrieferProcess, admissibleForBrieferProcess]

/-- **c. 1687 §1**: No judge other than the Diocesan Bishop (not even the Judicial Vicar or a
collegiate tribunal) is competent to issue a sentence in the *processus brevior*. -/
theorem briefer_process_only_diocesan_bishop_competent
    (adm : BrieferProcessAdmissibility) (judge : BrieferProcessJudge) (proofs : ProofState)
    (hadm : admissibleForBrieferProcess adm = true)
    (hnotBishop : judge ≠ .diocesanBishop) :
    evaluateBrieferProcess adm judge proofs = .incompetentJudge := by
  cases judge <;> simp_all [evaluateBrieferProcess]

/-- **c. 1687 §1 (mandatory remission)**: If an admissible *processus brevior* reaches the
Diocesan Bishop but he does NOT attain moral certitude, he MUST remit the case to the
ordinary process. -/
theorem briefer_process_without_moral_certitude_remits_to_ordinary
    (adm : BrieferProcessAdmissibility) (proofs : ProofState)
    (hadm : admissibleForBrieferProcess adm = true)
    (hnoCert : proofs.hasMoralCertitude = false) :
    evaluateBrieferProcess adm .diocesanBishop proofs = .remitToOrdinaryProcess := by
  simp [evaluateBrieferProcess, hadm, hnoCert]

/-- **cc. 1683, 1687 §1 complete characterization**: A *processus brevior* yields an
affirmative nullity sentence iff (1) spousal petition is joint or mutually consented,
(2) nullity is manifest, (3) Defender of the Bond participated, (4) the judge is the
Diocesan Bishop himself, and (5) he attains moral certitude derived *ex actis et probatis*. -/
theorem briefer_process_affirmative_iff
    (adm : BrieferProcessAdmissibility) (judge : BrieferProcessJudge) (proofs : ProofState) :
    evaluateBrieferProcess adm judge proofs = .affirmativeNullitySentence ↔
      adm.petitionMode.satisfiesCan1683 = true ∧
      adm.circumstancesRenderNullityManifest = true ∧
      adm.defenderOfBondParticipated = true ∧
      judge = .diocesanBishop ∧
      proofs.hasMoralCertitude = true := by
  cases adm with
  | mk mode manifest defPart =>
    cases mode <;> cases manifest <;> cases defPart <;> cases judge <;>
      cases hcert : proofs.hasMoralCertitude <;>
      simp [evaluateBrieferProcess, admissibleForBrieferProcess,
        SpousalPetitionMode.satisfiesCan1683, hcert]

/-! ### 6C. Documentary Process (*Processus Documentalis*, cc. 1688–1690) -/

/-- Ground alleged in a documentary marriage nullity process (**c. 1688**).
Only three grounds are admissible: an undispensed diriment impediment, an undispensed defect
of legitimate canonical form, or lack of a valid mandate of a proxy. -/
inductive DocumentaryGround where
  /-- Diriment impediment (cc. 1083–1094), requiring equal certainty that NO dispensation was
  granted (c. 1688). -/
  | dirimentImpediment (noDispensationCertain : Bool)
  /-- Defect of legitimate canonical form (cc. 1108–1123), requiring equal certainty that NO
  dispensation was granted (c. 1688). -/
  | defectOfLegitimateForm (noDispensationCertain : Bool)
  /-- Lack of a valid mandate of a proxy (c. 1105; c. 1688). -/
  | lackOfValidProxyMandate
  /-- Defect of matrimonial consent (cc. 1095–1103): EXCLUDED from the documentary process! -/
  | consentDefect
  deriving DecidableEq, Repr, BEq

namespace DocumentaryGround

/-- Checks whether the alleged ground satisfies the substantive scope and no-dispensation
requirement of c. 1688. -/
def isEligibleCan1688 : DocumentaryGround → Bool
  | .dirimentImpediment noDisp => noDisp
  | .defectOfLegitimateForm noDisp => noDisp
  | .lackOfValidProxyMandate => true
  | .consentDefect => false

end DocumentaryGround

/-- Full record for declaring marriage nullity via the documentary process (**c. 1688**). -/
structure DocumentaryProcessRequest where
  /-- True iff the judge is the Diocesan Bishop, Judicial Vicar, or a judge designated by him. -/
  judgeAuthorized : Bool
  /-- True iff there is a certain and authentic document proving the ground. -/
  documentCertainAndAuthentic : Bool
  /-- True iff the document is subject to NO contradiction or exception
  (*nulli contradictioni vel exceptioni obnoxio*, c. 1688). -/
  freeFromContradictionOrException : Bool
  /-- The ground being proven by the document. -/
  ground : DocumentaryGround
  /-- True iff the parties were cited (*citatis partibus*, c. 1688). -/
  partiesCited : Bool
  /-- True iff the Defender of the Bond intervened (*interveniente defensore vinculi*, c. 1688). -/
  defenderOfBondIntervened : Bool
  deriving DecidableEq, Repr, BEq

/-- **2015 *Mitis Iudex* c. 1688**: Evaluates whether marriage nullity may be validly
declared by sentence through the documentary process. -/
def canDeclareNullityByDocumentaryProcess (req : DocumentaryProcessRequest) : Bool :=
  req.judgeAuthorized &&
  req.documentCertainAndAuthentic &&
  req.freeFromContradictionOrException &&
  req.ground.isEligibleCan1688 &&
  req.partiesCited &&
  req.defenderOfBondIntervened

/-- **c. 1688**: Consent defects (e.g., psychological incapacity, simulation, force/fear)
can NEVER be declared null via the documentary process. -/
theorem documentary_process_excludes_consent_defects (req : DocumentaryProcessRequest)
    (h : req.ground = .consentDefect) :
    canDeclareNullityByDocumentaryProcess req = false := by
  simp [canDeclareNullityByDocumentaryProcess, h, DocumentaryGround.isEligibleCan1688]

/-- **c. 1688**: Proving a diriment impediment by document is insufficient for the
documentary process unless it is equally certain that NO dispensation was granted. -/
theorem documentary_process_impediment_requires_no_dispensation (req : DocumentaryProcessRequest)
    (h : req.ground = .dirimentImpediment false) :
    canDeclareNullityByDocumentaryProcess req = false := by
  simp [canDeclareNullityByDocumentaryProcess, h, DocumentaryGround.isEligibleCan1688]

/-- **c. 1688**: Proving a defect of canonical form by document is insufficient unless it is
equally certain that NO dispensation from form was granted. -/
theorem documentary_process_form_defect_requires_no_dispensation (req : DocumentaryProcessRequest)
    (h : req.ground = .defectOfLegitimateForm false) :
    canDeclareNullityByDocumentaryProcess req = false := by
  simp [canDeclareNullityByDocumentaryProcess, h, DocumentaryGround.isEligibleCan1688]

/-- **c. 1688**: If the document is subject to contradiction or exception, the documentary
process cannot be used. -/
theorem documentary_process_requires_uncontradicted_document (req : DocumentaryProcessRequest)
    (h : req.freeFromContradictionOrException = false) :
    canDeclareNullityByDocumentaryProcess req = false := by
  simp [canDeclareNullityByDocumentaryProcess, h]

/-- **c. 1688**: An uncontradicted authentic document proving lack of valid proxy mandate,
with authorized judge, cited parties, and Defender of the Bond intervention, suffices for
a documentary declaration of nullity. -/
theorem documentary_process_valid_for_invalid_proxy_mandate :
    canDeclareNullityByDocumentaryProcess
      ⟨true, true, true, .lackOfValidProxyMandate, true, true⟩ = true := rfl

/-! ## Section 7: Hierarchical Recourse Against Administrative Decrees (cc. 1732–1739) -/

/-- **c. 1734 §2**: Peremptory time limit for requesting written revocation or emendation
(*remonstratio*) from the author of an administrative decree: **10 useful days**. -/
def remonstratioWindowUsefulDays : Nat := 10

/-- **c. 1735**: Statutory time limit for the author of the decree to respond to a
*remonstratio* before administrative silence starts the recourse clock: **30 days**. -/
def authorResponseWindowDays : Nat := 30

/-- **c. 1737 §2**: Peremptory time limit for proposing hierarchical recourse to the
hierarchical superior: **15 useful days**. -/
def hierarchicalRecourseWindowUsefulDays : Nat := 15

/-- Authority that issued the challenged singular administrative decree (cc. 1732, 1734 §3). -/
inductive DecreeAuthor where
  /-- Roman Pontiff (hierarchical recourse strictly excluded under c. 1732 & c. 333 §3). -/
  | romanPontiff
  /-- Ecumenical Council (hierarchical recourse strictly excluded under c. 1732). -/
  | ecumenicalCouncil
  /-- Diocesan Bishop (subject to hierarchical recourse; requires prior *remonstratio*
  under c. 1734 §§1–2). -/
  | diocesanBishop
  /-- Authority subject to the Diocesan Bishop (e.g. Vicar General, pastor; recourse to the
  bishop is exempt from prior *remonstratio* under c. 1734 §3 n. 1°). -/
  | authoritySubjectToBishop
  /-- Other ecclesiastical executive authority (e.g. religious superior or non-papal organ). -/
  | otherExecutiveAuthority
  deriving DecidableEq, Repr, BEq

namespace DecreeAuthor

/-- **c. 1732**: Returns `true` iff the decree was issued by the Roman Pontiff or an
Ecumenical Council, from which no hierarchical recourse lies. -/
def isExcludedFromRecourse : DecreeAuthor → Bool
  | .romanPontiff => true
  | .ecumenicalCouncil => true
  | _ => false

end DecreeAuthor

/-- Statutory exemptions from the mandatory prior written *remonstratio* of c. 1734 §§1–2,
enumerated in **c. 1734 §3 nn. 1°–3°**. -/
inductive RemonstratioExemption where
  /-- No exemption applies; written *remonstratio* within 10 useful days is required. -/
  | none
  /-- c. 1734 §3 n. 1°: Recourse proposed to a bishop against decrees issued by authorities
  subject to him. -/
  | recourseToBishopAgainstSubordinate
  /-- c. 1734 §3 n. 2°: Recourse proposed against a decree deciding a hierarchical recourse,
  unless the bishop gave the decision. -/
  | decreeDecidingPriorRecourseNotByBishop
  /-- c. 1734 §3 n. 3°: Recourse proposed according to the norm of cc. 57 and 1735. -/
  | recourseUnderCan57Or1735
  deriving DecidableEq, Repr, BEq

/-- Administrative response state following a written *remonstratio* (**c. 1735**). -/
inductive AuthorRemonstratioResponse where
  /-- Author issued a new decree (emending or rejecting) on `day` (≤ 30): the 15-useful-day
  recourse clock runs from notification of that new decree (c. 1735). -/
  | newDecreeOnDay (day : Nat)
  /-- Author made no decision within 30 days: the 15-useful-day recourse clock runs from
  the 30th day (c. 1735). -/
  | silenceAfterThirtyDays
  /-- Author has not yet responded and fewer than 30 days have elapsed. -/
  | pendingBeforeThirtyDays (elapsedDays : Nat)
  deriving DecidableEq, Repr, BEq

/-- **c. 1735**: Computes the day on which the 15-useful-day hierarchical recourse clock
begins to run following a *remonstratio*, or `none` if still within the 30-day waiting period. -/
def recourseClockStartDay : AuthorRemonstratioResponse → Option Nat
  | .newDecreeOnDay day => if day ≤ authorResponseWindowDays then some day else some authorResponseWindowDays
  | .silenceAfterThirtyDays => some authorResponseWindowDays
  | .pendingBeforeThirtyDays elapsed =>
    if elapsed ≥ authorResponseWindowDays then some authorResponseWindowDays else none

/-- Full procedural record for hierarchical recourse against an administrative decree
(**cc. 1732–1737**). -/
structure AdministrativeRecourseRequest where
  /-- Author of the challenged decree. -/
  author : DecreeAuthor
  /-- True iff the act is a singular administrative act in the external forum outside a
  trial (c. 1732). -/
  isExternalForumSingularAct : Bool
  /-- Explicit c. 1734 §3 exemption from prior *remonstratio* (note: decrees of an
  `authoritySubjectToBishop` appealed to the bishop also satisfy c. 1734 §3 n. 1°). -/
  exemption : RemonstratioExemption
  /-- True iff written petition for revocation/emendation (*remonstratio*) was submitted
  to the author (c. 1734 §1). -/
  remonstratioInWriting : Bool
  /-- Useful days elapsed from legitimate notification of the decree until the
  *remonstratio* was submitted (must be `≤ 10`, c. 1734 §2). -/
  remonstratioUsefulDays : Nat
  /-- Useful days elapsed from the trigger date (notification of decree, c. 1735 new decree,
  or 30th day of silence) until hierarchical recourse was proposed (must be `≤ 15`, c. 1737 §2). -/
  recourseUsefulDays : Nat
  deriving DecidableEq, Repr, BEq

/-- Admissibility result for hierarchical recourse against an administrative decree
(**cc. 1732–1737**). -/
inductive RecourseStatus where
  /-- Hierarchical recourse is canonically admissible. -/
  | admissible
  /-- Strictly excluded: decree was issued by the Roman Pontiff or an Ecumenical Council
  (c. 1732; cf. c. 333 §3). -/
  | excludedSupremeAuthority
  /-- Outside the scope of cc. 1732–1739 (not an external-forum singular administrative act
  outside a trial). -/
  | outsideScope
  /-- Barred for failure to submit a written *remonstratio* within the 10-useful-day
  peremptory limit (c. 1734 §§1–2). -/
  | missingOrUntimelyRemonstratio
  /-- Barred because hierarchical recourse was proposed after the 15-useful-day peremptory
  limit expired (c. 1737 §2). -/
  | untimelyRecourse
  deriving DecidableEq, Repr, BEq

/-- Checks whether prior written *remonstratio* is required under **c. 1734 §§1–3**:
- Exempt for recourse to a bishop against decrees of authorities subject to him (c. 1734 §3 n. 1°).
- Exempt for recourse against a decree deciding a prior hierarchical recourse, **UNLESS** the
  Diocesan Bishop gave that decision (c. 1734 §3 n. 2°).
- Exempt for recourse under cc. 57 and 1735 (c. 1734 §3 n. 3°). -/
def requiresPriorRemonstratio (req : AdministrativeRecourseRequest) : Bool :=
  match req.author, req.exemption with
  | .authoritySubjectToBishop, _ => false
  | .diocesanBishop, .recourseUnderCan57Or1735 => false
  | .diocesanBishop, _ => true
  | _, .none => true
  | _, .recourseToBishopAgainstSubordinate => true
  | _, .decreeDecidingPriorRecourseNotByBishop => false
  | _, .recourseUnderCan57Or1735 => false

/-- **cc. 1732–1737**: Evaluates the admissibility of hierarchical recourse against an
administrative decree. -/
def evaluateAdministrativeRecourse (req : AdministrativeRecourseRequest) : RecourseStatus :=
  if req.author.isExcludedFromRecourse then
    .excludedSupremeAuthority
  else if !req.isExternalForumSingularAct then
    .outsideScope
  else if requiresPriorRemonstratio req &&
      !(req.remonstratioInWriting && decide (req.remonstratioUsefulDays ≤ remonstratioWindowUsefulDays)) then
    .missingOrUntimelyRemonstratio
  else if !decide (req.recourseUsefulDays ≤ hierarchicalRecourseWindowUsefulDays) then
    .untimelyRecourse
  else
    .admissible

/-- **c. 1732 (cf. Book II c. 333 §3)**: Hierarchical recourse is NEVER admissible against a
decree of the Roman Pontiff. -/
theorem no_hierarchical_recourse_against_roman_pontiff
    (req : AdministrativeRecourseRequest) (h : req.author = .romanPontiff) :
    evaluateAdministrativeRecourse req = .excludedSupremeAuthority := by
  simp [evaluateAdministrativeRecourse, h, DecreeAuthor.isExcludedFromRecourse]

/-- **c. 1732**: Hierarchical recourse is NEVER admissible against a decree of an Ecumenical
Council. -/
theorem no_hierarchical_recourse_against_ecumenical_council
    (req : AdministrativeRecourseRequest) (h : req.author = .ecumenicalCouncil) :
    evaluateAdministrativeRecourse req = .excludedSupremeAuthority := by
  simp [evaluateAdministrativeRecourse, h, DecreeAuthor.isExcludedFromRecourse]

/-- **c. 1734 §§1–2**: Against a decree of a Diocesan Bishop (with no §3 exemption), failing
to submit written *remonstratio* bars hierarchical recourse. -/
theorem diocesan_bishop_decree_requires_written_remonstratio
    (req : AdministrativeRecourseRequest)
    (hauth : req.author = .diocesanBishop)
    (hext : req.isExternalForumSingularAct = true)
    (hnoEx : req.exemption = .none)
    (hnoWrite : req.remonstratioInWriting = false) :
    evaluateAdministrativeRecourse req = .missingOrUntimelyRemonstratio := by
  simp [evaluateAdministrativeRecourse, requiresPriorRemonstratio,
    DecreeAuthor.isExcludedFromRecourse, hauth, hext, hnoEx, hnoWrite]

/-- **c. 1734 §2**: Submitting *remonstratio* after the 10-useful-day peremptory limit bars
hierarchical recourse when *remonstratio* is required. -/
theorem remonstratio_after_10_useful_days_bars_recourse
    (req : AdministrativeRecourseRequest)
    (hnotExcl : req.author.isExcludedFromRecourse = false)
    (hext : req.isExternalForumSingularAct = true)
    (hreqRem : requiresPriorRemonstratio req = true)
    (hlate : req.remonstratioUsefulDays > 10) :
    evaluateAdministrativeRecourse req = .missingOrUntimelyRemonstratio := by
  have hnotle : ¬ (req.remonstratioUsefulDays ≤ 10) := by omega
  simp [evaluateAdministrativeRecourse, remonstratioWindowUsefulDays,
    hnotExcl, hext, hreqRem, hnotle]

/-- **c. 1737 §2**: Proposing hierarchical recourse after the 15-useful-day peremptory limit
renders it untimely and inadmissible. -/
theorem recourse_after_15_useful_days_inadmissible
    (req : AdministrativeRecourseRequest)
    (hnotExcl : req.author.isExcludedFromRecourse = false)
    (hext : req.isExternalForumSingularAct = true)
    (hremOk : requiresPriorRemonstratio req = false ∨
      (req.remonstratioInWriting = true ∧ req.remonstratioUsefulDays ≤ 10))
    (hlate : req.recourseUsefulDays > 15) :
    evaluateAdministrativeRecourse req = .untimelyRecourse := by
  have hnotle : ¬ (req.recourseUsefulDays ≤ 15) := by omega
  rcases hremOk with hnoReq | ⟨hw, hle⟩
  · simp [evaluateAdministrativeRecourse, hierarchicalRecourseWindowUsefulDays,
      hnotExcl, hext, hnoReq, hnotle]
  · simp [evaluateAdministrativeRecourse, remonstratioWindowUsefulDays,
      hierarchicalRecourseWindowUsefulDays, hnotExcl, hext, hw, hle, hnotle]

/-- **c. 1734 §3 n. 1° & c. 1737 §2**: Recourse to the Diocesan Bishop against a decree of
an authority subject to him is exempt from prior written *remonstratio* and is admissible
whenever proposed within 15 useful days. -/
theorem recourse_against_subordinate_exempt_from_remonstratio
    (ex : RemonstratioExemption) (remWrite : Bool) (remDays recDays : Nat)
    (htimely : recDays ≤ 15) :
    evaluateAdministrativeRecourse
      ⟨.authoritySubjectToBishop, true, ex, remWrite, remDays, recDays⟩ = .admissible := by
  simp [evaluateAdministrativeRecourse, requiresPriorRemonstratio,
    DecreeAuthor.isExcludedFromRecourse, hierarchicalRecourseWindowUsefulDays, htimely]

/-- **cc. 1732, 1734 §§1–2, 1737 §2**: A timely written *remonstratio* (≤ 10 useful days)
followed by timely hierarchical recourse (≤ 15 useful days) against an external-forum decree
of a Diocesan Bishop is admissible. -/
theorem diocesan_bishop_timely_recourse_admissible
    (remDays recDays : Nat) (hrem : remDays ≤ 10) (hrec : recDays ≤ 15) :
    evaluateAdministrativeRecourse
      ⟨.diocesanBishop, true, .none, true, remDays, recDays⟩ = .admissible := by
  simp [evaluateAdministrativeRecourse, requiresPriorRemonstratio,
    DecreeAuthor.isExcludedFromRecourse, remonstratioWindowUsefulDays,
    hierarchicalRecourseWindowUsefulDays, hrem, hrec]

/-- **c. 1734 §3 n. 2° proviso**: Even when challenging a decree that decided a prior
hierarchical recourse, if the **Diocesan Bishop** gave that decision, prior written
*remonstratio* is STILL required (*nisi decisio ab Episcopo data sit*). -/
theorem bishop_deciding_prior_recourse_still_requires_remonstratio
    (remDays recDays : Nat) :
    evaluateAdministrativeRecourse
      ⟨.diocesanBishop, true, .decreeDecidingPriorRecourseNotByBishop, false, remDays, recDays⟩ =
      .missingOrUntimelyRemonstratio := by
  simp [evaluateAdministrativeRecourse, requiresPriorRemonstratio,
    DecreeAuthor.isExcludedFromRecourse]

/-- **c. 1735**: If the author of a decree makes no decision within 30 days of receiving the
*remonstratio*, the 15-useful-day recourse clock starts running from day 30. -/
theorem silence_for_30_days_starts_recourse_clock :
    recourseClockStartDay .silenceAfterThirtyDays = some 30 := rfl

/-- **c. 1735**: While fewer than 30 days have elapsed without a response, administrative
silence has not yet triggered the recourse clock. -/
theorem pending_before_30_days_clock_not_started (d : Nat) (hd : d < 30) :
    recourseClockStartDay (.pendingBeforeThirtyDays d) = none := by
  have hnotge : ¬ (d ≥ 30) := by omega
  simp [recourseClockStartDay, authorResponseWindowDays, hnotge]

/-- Statutory deadline ordering across Book VII administrative recourse (cc. 1734, 1737, 1735):
10 useful days (*remonstratio*) < 15 useful days (recourse) < 30 days (author silence). -/
theorem administrative_recourse_deadlines_ordered :
    remonstratioWindowUsefulDays < hierarchicalRecourseWindowUsefulDays ∧
    hierarchicalRecourseWindowUsefulDays < authorResponseWindowDays := by
  decide

end CanonLaw.Processes
