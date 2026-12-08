import CanonLaw.Basic

/-!
# Book VI: Penal Sanctions in the Church (`CanonLaw.Penal`)

Formalization of the **2021 Revised Book VI** of the 1983 Code of Canon Law
(*Codex Iuris Canonici*, cc. 1311–1399), promulgated by Pope Francis via the
Apostolic Constitution *Pascite Gregem Dei* (May 23, 2021; effective December 8, 2021),
together with Book IV c. 976 on danger-of-death absolution from censures.

## Coverage & Verified 2021 Book VI Canon Numbers
- **Penalty modes** (c. 1314): *ferendae sententiae* vs. *latae sententiae*.
- **Imputability** (c. 1321 §§1–4): presumption of innocence (§1), grave imputability
  by *dolus* or *culpa* (§2), express provision required to punish *culpa* (§3).
- **Complete exemptions from penalty** (c. 1323 nn. 1°–7°), including the n. 4° proviso
  for intrinsically evil or soul-harming acts and the c. 1326 §1 n. 4° exception for
  deliberately sought mental impairment.
- **Mitigating circumstances & the *Latae Sententiae* Shield** (c. 1324 §1 nn. 1°–10°, §3):
  any c. 1324 §1 mitigating circumstance completely prevents incurring a *latae sententiae*
  penalty, while permitting diminished *ferendae sententiae* penalties or penances.
- **Censures / medicinal penalties** (cc. 1331–1333: excommunication, interdict, suspension)
  and **expiatory penalties** (c. 1336 §§2–5).
- **Particular delicts** under 2021 Book VI numbering:
  * c. 1364 §1 — Apostasy, heresy, or schism (*latae sententiae* excommunication, unreserved)
  * c. 1365 (pre-2021 c. 1371 n. 1°) — Teaching a condemned doctrine or obstinately rejecting
    c. 750 §2 (*definitive tenenda*) or c. 752 after warning (*ferendae sententiae* censure
    and deprivation of office — NOT *latae sententiae* excommunication)
  * c. 1370 §1 — Physical force against the Roman Pontiff (*latae sententiae* excommunication,
    reserved to the Apostolic See)
  * c. 1370 §2 — Physical force against a Bishop (*latae sententiae* interdict, unreserved)
  * c. 1370 §3 — Physical force out of contempt (*ferendae sententiae*)
  * c. 1371 §1 (pre-2021 c. 1371 n. 2°) — Persistent disobedience to a lawful command or
    prohibition of the Apostolic See, Ordinary, or Superior after warning (*ferendae sententiae*)
  * c. 1378 §2 — Negligent unlawful exercise/omission of ecclesiastical office (*ferendae sententiae*,
    expressly punishes *culpa* per c. 1321 §3)
  * c. 1379 §3 — Attempted ordination of a woman (*latae sententiae* excommunication,
    reserved to the Apostolic See)
  * c. 1382 §1 — Desecration/sacrilegious retention of consecrated species (*latae sententiae*
    excommunication, reserved to the Apostolic See; pre-2021 c. 1367)
  * c. 1384 — Absolution of an accomplice against c. 977 (*latae sententiae* excommunication,
    reserved to the Apostolic See; pre-2021 c. 1378 §1)
  * c. 1386 §1 — Direct violation of the sacramental seal (*latae sententiae* excommunication,
    reserved to the Apostolic See; pre-2021 c. 1388 §1) and indirect violation (*ferendae sententiae*)
  * c. 1387 — Consecration of a bishop without pontifical mandate (*latae sententiae*
    excommunication, reserved to the Apostolic See; pre-2021 c. 1382)
  * c. 1388 §1 — Receiving ordination without dimissorial letters (*latae sententiae* suspension,
    unreserved; pre-2021 c. 1383)
  * c. 1397 §1 — Homicide, abduction, mutilation, or grave wounding (*ferendae sententiae*)
  * c. 1397 §2 — Procured abortion (*latae sententiae* excommunication, unreserved; pre-2021 c. 1398)
  * c. 1398 §1 — Clerical offense against the sixth commandment with a minor or vulnerable
    person (flagship 2021 Book VI canon; *ferendae sententiae* deprivation of office and
    other just penalties, not excluding dismissal from the clerical state; reserved to DDF
    under *Sacramentorum Sanctitatis Tutela*)
- **Remission of censures** (cc. 1354–1358, c. 976): Apostolic See reservation (c. 1354 §3),
  ordinary remission (c. 1355 §§1–2), urgent internal-forum confessor remission with recourse
  (c. 1357 §§1–2), withdrawal from contumacy (c. 1358 §1), and universal danger-of-death
  absolution by any priest (c. 976, with recourse under c. 1357 §3).
-/

namespace CanonLaw

/-! ## Core Penal Types (cc. 1312–1336) -/

/-- Degree of subjective imputability of an external violation (2021 revised c. 1321 §§2–3). -/
inductive Imputability where
  /-- Violation is not gravely imputable (c. 1321 §§2, 4). -/
  | none
  /-- Grave culpability arising from omission of due diligence (*culpa*, c. 1321 §§2–3). -/
  | culpa
  /-- Deliberate violation of a law or precept (*dolus*, c. 1321 §§2–3). -/
  | dolus
  deriving DecidableEq, Repr, BEq

namespace Imputability

/-- Under c. 1321 §§2–3, a deliberate violation (`dolus`) suffices for any delict,
whereas a violation through omission of due diligence (`culpa`) is punishable only
when the law or precept expressly provides for *culpa*. Absence of grave imputability
(`none`) never incurs a penalty. -/
def sufficesFor (imp : Imputability) (punishesCulpa : Bool) : Bool :=
  match imp with
  | .dolus => true
  | .culpa => punishesCulpa
  | .none => false

theorem dolus_always_suffices (punishesCulpa : Bool) :
    Imputability.dolus.sufficesFor punishesCulpa = true := rfl

theorem none_never_suffices (punishesCulpa : Bool) :
    Imputability.none.sufficesFor punishesCulpa = false := rfl

theorem culpa_suffices_iff (punishesCulpa : Bool) :
    Imputability.culpa.sufficesFor punishesCulpa = true ↔ punishesCulpa = true := by
  cases punishesCulpa <;> simp [sufficesFor]

end Imputability

/-- Complete statutory exemptions from any canonical penalty (c. 1323 nn. 1°–7°). -/
inductive ExemptingFactor where
  /-- c. 1323 n. 1°: Has not completed the sixteenth year of age. -/
  | underAgeSixteen
  /-- c. 1323 n. 2°: Without fault, was ignorant of violating the law or precept
  (inadvertence and error are equivalent to ignorance). -/
  | nonCulpableIgnorance
  /-- c. 1323 n. 3°: Acted under physical force, or under a chance occurrence that could
  not be foreseen or, if foreseen, could not be avoided. -/
  | physicalForceOrAccident
  /-- c. 1323 n. 4°: Acted under compulsion of grave fear (even relative), necessity, or
  grave inconvenience — exempts UNLESS the act is intrinsically evil or tends to harm souls
  (in which case c. 1324 §1 n. 5° applies instead as a mitigating circumstance). -/
  | graveFearOrNecessity
  /-- c. 1323 n. 5°: Acted in lawful self-defense or defense of another against an unjust
  aggressor, with due moderation. -/
  | legitimateSelfDefense
  /-- c. 1323 n. 6°: Lacked the use of reason (without prejudice to c. 1326 §1 n. 4°). -/
  | lackOfUseOfReason
  /-- c. 1323 n. 7°: Erroneously, without personal fault, believed that a circumstance
  under c. 1323 n. 4° or n. 5° existed. -/
  | nonCulpablePutativeExcuse
  deriving DecidableEq, Repr, BEq

/-- Mitigating circumstances that mandate diminution of a prescribed penalty or substitution
of a penance (c. 1324 §1 nn. 1°–10°), and completely prevent incurring any *latae sententiae*
penalty (c. 1324 §3). -/
inductive MitigatingFactor where
  /-- c. 1324 §1 n. 1°: Had only an imperfect use of reason. -/
  | imperfectUseOfReason
  /-- c. 1324 §1 n. 2°: Lacked the use of reason due to culpable drunkenness or similar
  mental disturbance (not deliberately sought to commit/excuse the offense, cf. c. 1326 §1 n. 4°). -/
  | culpableDrunkennessOrDisturbance
  /-- c. 1324 §1 n. 3°: Acted in serious heat of passion that did not wholly obscure
  deliberation and consent, provided the passion was not deliberately stimulated or nourished. -/
  | heatOfPassion
  /-- c. 1324 §1 n. 4°: A minor who has completed the sixteenth year of age (ages 16–17). -/
  | minorOverSixteen
  /-- c. 1324 §1 n. 5°: Compelled by grave fear (even relative), necessity, or grave
  inconvenience, when the act is intrinsically evil or tends to harm souls. -/
  | graveFearOrNecessityOnEvilAct
  /-- c. 1324 §1 n. 6°: Acted in lawful self-defense or defense of another against an
  unjust aggressor, without observing due moderation. -/
  | excessiveSelfDefense
  /-- c. 1324 §1 n. 7°: Acted against someone who gravely and unjustly provoked the offender. -/
  | graveUnjustProvocation
  /-- c. 1324 §1 n. 8°: Erroneously, through personal fault, believed that a circumstance
  under c. 1323 n. 4° or n. 5° existed. -/
  | culpablePutativeExcuse
  /-- c. 1324 §1 n. 9°: Without personal fault, was unaware that a penalty was attached to
  the law or precept. -/
  | nonCulpableIgnoranceOfPenalty
  /-- c. 1324 §1 n. 10°: Acted without full imputability, provided imputability remained grave. -/
  | diminishedGraveImputability
  deriving DecidableEq, Repr, BEq

/-- Mode by which a canonical penalty is incurred (c. 1314). -/
inductive PenaltyMode where
  /-- Ordinarily not binding until imposed by a judge or superior (c. 1314). -/
  | ferendaeSententiae
  /-- Incurred automatically (*ipso facto*) upon commission of the delict when expressly
  established by law or precept (c. 1314). -/
  | lataeSententiae
  deriving DecidableEq, Repr, BEq

/-- Censures / medicinal penalties (Book VI, Part I, Title IV, Ch. I, cc. 1331–1333). -/
inductive CensureKind where
  /-- c. 1331: Excommunication. -/
  | excommunication
  /-- c. 1332: Interdict. -/
  | interdict
  /-- c. 1333: Suspension (affects clerics only, c. 1333 §1). -/
  | suspension
  deriving DecidableEq, Repr, BEq

/-- Expiatory penalties under 2021 revised c. 1336 §§2–5. -/
inductive ExpiatoryPenaltyKind where
  /-- c. 1336 §2: Order to reside in a place, pay a fine, etc. -/
  | penalOrder
  /-- c. 1336 §3: Prohibition against residence, ministry, acts of order/governance, etc. -/
  | penalProhibition
  /-- c. 1336 §4: Deprivation of office, duty, faculty, delegated power, or remuneration. -/
  | penalDeprivation
  /-- c. 1336 §5: Dismissal from the clerical state (clerics only). -/
  | dismissalFromClericalState
  /-- General expiatory penalty determined according to gravity under c. 1336 §§2–4. -/
  | justExpiatoryPenalty
  deriving DecidableEq, Repr, BEq

/-- Classification of canonical penalties (cc. 1312 §1, 1331–1336). -/
inductive PenaltyKind where
  /-- Medicinal penalty / censure (cc. 1331–1333). -/
  | censure (kind : CensureKind)
  /-- Expiatory penalty (c. 1336). -/
  | expiatory (kind : ExpiatoryPenaltyKind)
  deriving DecidableEq, Repr, BEq

/-- Reservation scope for remission of a penalty (cc. 1354 §3, 1355–1356). -/
inductive ReservationScope where
  /-- Not reserved to the Apostolic See; ordinary remission channels apply (cc. 1355–1356). -/
  | unreserved
  /-- Reserved to the Apostolic See; reservation is strictly interpreted (c. 1354 §3). -/
  | reservedToApostolicSee
  deriving DecidableEq, Repr, BEq

/-- Statutory penalty prescribed by law for a canonical delict. -/
structure PrescribedPenalty where
  mode : PenaltyMode
  kind : PenaltyKind
  reservation : ReservationScope
  deriving DecidableEq, Repr, BEq

/-! ## Particular Delicts Under 2021 Revised Book VI (cc. 1364–1399) -/

/-- Particular canonical delicts under the 2021 revised Book VI (*Pascite Gregem Dei*,
Part II, cc. 1364–1399). -/
inductive Delict where
  /-- c. 1364 §1: Apostasy, heresy, or schism
  (*latae sententiae* excommunication, unreserved). -/
  | apostasyHeresyOrSchism
  /-- 2021 revised c. 1365 (pre-2021 1983 CIC c. 1371 n. 1°): Apart from c. 1364 §1,
  teaching a doctrine condemned by the Roman Pontiff or an Ecumenical Council, or
  obstinately rejecting the teaching mentioned in c. 750 §2 (*definitive tenenda*) or
  c. 752 and failing to retract after warning by the Apostolic See or Ordinary
  (*ferendae sententiae* censure and deprivation of office, plus optional c. 1336 §§2–4;
  NOT *latae sententiae* excommunication). -/
  | obstinateRejectionOfDefinitiveDoctrine
  /-- c. 1370 §1: Physical force against the Roman Pontiff
  (*latae sententiae* excommunication reserved to the Apostolic See). -/
  | physicalForceAgainstRomanPontiff
  /-- c. 1370 §2: Physical force against a Bishop
  (*latae sententiae* interdict, unreserved; cleric also incurs *latae sententiae* suspension). -/
  | physicalForceAgainstBishop
  /-- c. 1370 §3: Physical force against a cleric, religious, or member of the faithful
  out of contempt for the faith, Church, authority, or ministry (*ferendae sententiae*). -/
  | physicalForceOutOfContempt
  /-- 2021 revised c. 1371 §1 (pre-2021 1983 CIC c. 1371 n. 2°): Disobeying the lawful
  command or prohibition of the Apostolic See, Ordinary, or Superior and persisting in
  disobedience after being warned (*ferendae sententiae* censure, deprivation of office,
  or c. 1336 §§2–4 penalties). -/
  | persistentDisobedienceAfterWarning
  /-- c. 1378 §2: Performing or omitting an act of ecclesiastical power, office, or function
  unlawfully and with harm or scandal through culpable negligence (*ferendae sententiae*
  expiatory penalty under c. 1336 §§2–4; expressly punishes *culpa* per c. 1321 §3). -/
  | negligentAbuseOfEcclesiasticalOffice
  /-- c. 1379 §3: Attempting to confer a sacred order on a woman, or a woman attempting
  to receive a sacred order (*latae sententiae* excommunication reserved to Apostolic See). -/
  | attemptedOrdinationOfWoman
  /-- c. 1382 §1 (pre-2021 c. 1367): Throwing away the consecrated Eucharistic species,
  or taking or retaining them for a sacrilegious purpose
  (*latae sententiae* excommunication reserved to the Apostolic See). -/
  | desecrationOfConsecratedSpecies
  /-- c. 1384 (pre-2021 c. 1378 §1): Priest acting against c. 977 by absolving an
  accomplice in a sin against the sixth commandment
  (*latae sententiae* excommunication reserved to the Apostolic See). -/
  | absolutionOfAccomplice
  /-- c. 1386 §1, 1st clause (pre-2021 c. 1388 §1): Confessor directly violating the
  sacramental seal (*latae sententiae* excommunication reserved to the Apostolic See). -/
  | directViolationOfSacramentalSeal
  /-- c. 1386 §1, 2nd clause (pre-2021 c. 1388 §1): Confessor indirectly violating the
  sacramental seal (*ferendae sententiae* penalty according to gravity). -/
  | indirectViolationOfSacramentalSeal
  /-- c. 1387 (pre-2021 c. 1382): Consecrating a bishop without a pontifical mandate, or
  receiving episcopal consecration without a pontifical mandate
  (*latae sententiae* excommunication reserved to the Apostolic See). -/
  | consecrationOfBishopWithoutMandate
  /-- c. 1388 §1, 2nd sentence (pre-2021 c. 1383): Receiving sacred ordination from another
  bishop without lawful dimissorial letters (*latae sententiae* suspension, unreserved). -/
  | receivingOrdinationWithoutDimissorials
  /-- c. 1397 §1: Homicide, abduction, physical detention, mutilation, or grave wounding
  (*ferendae sententiae* expiatory penalty under c. 1336, with dismissal from the clerical
  state in more serious cases per §3). -/
  | homicideOrGraveWounding
  /-- c. 1397 §2 (pre-2021 c. 1398): Procured abortion
  (*latae sententiae* excommunication, NOT reserved to the Apostolic See; dismissal from
  clerical state in more serious cases per §3). -/
  | procuredAbortion
  /-- 2021 revised c. 1398 §1 (flagship 2021 Book VI canon; pre-2021 c. 1395 §2):
  Delict against the sixth commandment with a minor or vulnerable person (or grooming /
  CSAM under nn. 1°–3°): mandatory *ferendae sententiae* deprivation of office and other
  just penalties, not excluding dismissal from the clerical state for clerics (§1), or
  c. 1336 §§2–4 penalties for non-clerical religious or lay office-holders (§2). -/
  | offenseAgainstSixthCommandmentWithMinor
  deriving DecidableEq, Repr, BEq

namespace Delict

/-- Exact 2021 revised Book VI canon number establishing each delict. -/
def canonNumber : Delict → Nat
  | .apostasyHeresyOrSchism => 1364
  | .obstinateRejectionOfDefinitiveDoctrine => 1365
  | .physicalForceAgainstRomanPontiff => 1370
  | .physicalForceAgainstBishop => 1370
  | .physicalForceOutOfContempt => 1370
  | .persistentDisobedienceAfterWarning => 1371
  | .negligentAbuseOfEcclesiasticalOffice => 1378
  | .attemptedOrdinationOfWoman => 1379
  | .desecrationOfConsecratedSpecies => 1382
  | .absolutionOfAccomplice => 1384
  | .directViolationOfSacramentalSeal => 1386
  | .indirectViolationOfSacramentalSeal => 1386
  | .consecrationOfBishopWithoutMandate => 1387
  | .receivingOrdinationWithoutDimissorials => 1388
  | .homicideOrGraveWounding => 1397
  | .procuredAbortion => 1397
  | .offenseAgainstSixthCommandmentWithMinor => 1398

/-- Primary penalty prescribed by 2021 revised Book VI for each delict. -/
def prescribedPenalty : Delict → PrescribedPenalty
  | .apostasyHeresyOrSchism =>
      ⟨.lataeSententiae, .censure .excommunication, .unreserved⟩
  | .obstinateRejectionOfDefinitiveDoctrine =>
      ⟨.ferendaeSententiae, .expiatory .penalDeprivation, .unreserved⟩
  | .physicalForceAgainstRomanPontiff =>
      ⟨.lataeSententiae, .censure .excommunication, .reservedToApostolicSee⟩
  | .physicalForceAgainstBishop =>
      ⟨.lataeSententiae, .censure .interdict, .unreserved⟩
  | .physicalForceOutOfContempt =>
      ⟨.ferendaeSententiae, .expiatory .justExpiatoryPenalty, .unreserved⟩
  | .persistentDisobedienceAfterWarning =>
      ⟨.ferendaeSententiae, .expiatory .justExpiatoryPenalty, .unreserved⟩
  | .negligentAbuseOfEcclesiasticalOffice =>
      ⟨.ferendaeSententiae, .expiatory .justExpiatoryPenalty, .unreserved⟩
  | .attemptedOrdinationOfWoman =>
      ⟨.lataeSententiae, .censure .excommunication, .reservedToApostolicSee⟩
  | .desecrationOfConsecratedSpecies =>
      ⟨.lataeSententiae, .censure .excommunication, .reservedToApostolicSee⟩
  | .absolutionOfAccomplice =>
      ⟨.lataeSententiae, .censure .excommunication, .reservedToApostolicSee⟩
  | .directViolationOfSacramentalSeal =>
      ⟨.lataeSententiae, .censure .excommunication, .reservedToApostolicSee⟩
  | .indirectViolationOfSacramentalSeal =>
      ⟨.ferendaeSententiae, .expiatory .justExpiatoryPenalty, .unreserved⟩
  | .consecrationOfBishopWithoutMandate =>
      ⟨.lataeSententiae, .censure .excommunication, .reservedToApostolicSee⟩
  | .receivingOrdinationWithoutDimissorials =>
      ⟨.lataeSententiae, .censure .suspension, .unreserved⟩
  | .homicideOrGraveWounding =>
      ⟨.ferendaeSententiae, .expiatory .justExpiatoryPenalty, .unreserved⟩
  | .procuredAbortion =>
      ⟨.lataeSententiae, .censure .excommunication, .unreserved⟩
  | .offenseAgainstSixthCommandmentWithMinor =>
      ⟨.ferendaeSententiae, .expiatory .penalDeprivation, .unreserved⟩

/-- Returns `true` iff the law expressly provides for punishment upon *culpa*
(omission of due diligence) under c. 1321 §3. In 2021 revised Book VI, c. 1378 §2
expressly punishes culpable negligence in ecclesiastical office/function. -/
def punishesCulpa : Delict → Bool
  | .negligentAbuseOfEcclesiasticalOffice => true
  | _ => false

/-- Returns `true` iff the delict is intrinsically evil or tends to be harmful to souls,
which excludes full exemption under c. 1323 n. 4° (downgrading grave fear or necessity
to a mitigating factor under c. 1324 §1 n. 5° instead). Purely administrative/disciplinary
offenses (`persistentDisobedienceAfterWarning`, `negligentAbuseOfEcclesiasticalOffice`,
`receivingOrdinationWithoutDimissorials`) remain exemptible under c. 1323 n. 4°. -/
def isIntrinsicallyEvilOrHarmfulToSouls : Delict → Bool
  | .persistentDisobedienceAfterWarning => false
  | .negligentAbuseOfEcclesiasticalOffice => false
  | .receivingOrdinationWithoutDimissorials => false
  | _ => true

/-- Returns `true` iff the delict prescribes a *latae sententiae* penalty reserved to the
Apostolic See for remission (cc. 1354 §3, 1355). -/
def isReservedToApostolicSee (d : Delict) : Bool :=
  decide (d.prescribedPenalty.reservation = .reservedToApostolicSee)

/-- Returns `true` iff 2021 revised Book VI explicitly authorizes dismissal from the
clerical state (c. 1336 §5) for a guilty cleric committing this delict
(cc. 1364 §2, 1370 §1, 1379 §3, 1382 §1, 1397 §3, 1398 §1). -/
def allowsDismissalFromClericalState : Delict → Bool
  | .apostasyHeresyOrSchism => true
  | .physicalForceAgainstRomanPontiff => true
  | .attemptedOrdinationOfWoman => true
  | .desecrationOfConsecratedSpecies => true
  | .homicideOrGraveWounding => true
  | .procuredAbortion => true
  | .offenseAgainstSixthCommandmentWithMinor => true
  | _ => false

/-- Returns `true` iff `p` is eligible to be dismissed from the clerical state for `d`:
dismissal from the clerical state applies ONLY to clerics (c. 1336 §5, c. 1398 §§1–2). -/
def canDismissOffenderFromClericalState (d : Delict) (p : Person) : Bool :=
  d.allowsDismissalFromClericalState && p.isCleric

/-- Returns `true` iff the delict is a *delictum gravius* whose penal process is reserved
to the Dicastery for the Doctrine of the Faith under *Sacramentorum Sanctitatis Tutela*
(bridging 2021 Book VI to Book VII penal trials). -/
def isReservedToDDFUnderSST : Delict → Bool
  | .attemptedOrdinationOfWoman => true
  | .desecrationOfConsecratedSpecies => true
  | .absolutionOfAccomplice => true
  | .directViolationOfSacramentalSeal => true
  | .offenseAgainstSixthCommandmentWithMinor => true
  | _ => false

/-- Every *latae sententiae* delict in the catalog requires *dolus* (no *culpa* provision). -/
theorem lataeSententiae_delicts_require_dolus (d : Delict)
    (h : d.prescribedPenalty.mode = .lataeSententiae) :
    d.punishesCulpa = false := by
  cases d <;> simp [prescribedPenalty, punishesCulpa] at h ⊢

end Delict

namespace ExemptingFactor

/-- Under c. 1323 n. 4°, grave fear, necessity, or grave inconvenience completely exempts
from penalty ONLY when the act is neither intrinsically evil nor tends to harm souls. -/
def effectivelyExempts (e : ExemptingFactor) (d : Delict) : Bool :=
  match e with
  | .graveFearOrNecessity => !d.isIntrinsicallyEvilOrHarmfulToSouls
  | _ => true

/-- Full statutory check of c. 1323 enforcing BOTH:
- c. 1323 n. 4°: grave fear/necessity exempts only when the act is neither intrinsically
  evil nor harmful to souls; and
- c. 1323 n. 6° ("without prejudice to can. 1326 § 1 n. 4"): lack of use of reason does NOT
  exempt when mental impairment was deliberately sought to commit or excuse the offense. -/
def effectivelyExemptsIn (e : ExemptingFactor) (d : Delict)
    (deliberatelySoughtImpairment : Bool) : Bool :=
  match e with
  | .graveFearOrNecessity => !d.isIntrinsicallyEvilOrHarmfulToSouls
  | .lackOfUseOfReason => !deliberatelySoughtImpairment
  | _ => true

theorem unconditional_exemption_effectivelyExempts (e : ExemptingFactor) (d : Delict)
    (hne : e ≠ .graveFearOrNecessity) :
    e.effectivelyExempts d = true := by
  cases e <;> simp [effectivelyExempts] at hne ⊢

theorem unconditional_exemption_effectivelyExemptsIn (e : ExemptingFactor) (d : Delict)
    (delib : Bool) (hneFear : e ≠ .graveFearOrNecessity) (hneReason : e ≠ .lackOfUseOfReason) :
    e.effectivelyExemptsIn d delib = true := by
  cases e <;> simp [effectivelyExemptsIn] at hneFear hneReason ⊢

end ExemptingFactor

namespace MitigatingFactor

/-- Statutory check of c. 1324 §1 enforcing the c. 1326 §1 n. 4° proviso in c. 1324 §1 n. 2°:
drunkenness or mental disturbance deliberately sought to commit or excuse the offense is an
aggravating circumstance (c. 1326 §1 n. 4°), NOT a mitigating circumstance under c. 1324 §1 n. 2°. -/
def effectivelyMitigates (m : MitigatingFactor) (deliberatelySoughtImpairment : Bool) : Bool :=
  match m with
  | .culpableDrunkennessOrDisturbance => !deliberatelySoughtImpairment
  | _ => true

theorem effectivelyMitigates_of_not_deliberate (m : MitigatingFactor) :
    m.effectivelyMitigates false = true := by
  cases m <;> rfl

theorem unconditional_mitigation_effectivelyMitigates (m : MitigatingFactor) (delib : Bool)
    (hne : m ≠ .culpableDrunkennessOrDisturbance) :
    m.effectivelyMitigates delib = true := by
  cases m <;> simp [effectivelyMitigates] at hne ⊢

end MitigatingFactor

/-! ## Penal Evaluation (cc. 11, 1314, 1321, 1323, 1324, 1326) -/

/-- Structured record of an external violation for penal liability evaluation under
2021 revised Book VI. -/
structure OffenseRecord where
  /-- The physical person who committed the external violation (c. 11, c. 1321 §2). -/
  offender : Person
  /-- The particular delict committed (2021 revised Book VI, Part II). -/
  delict : Delict
  /-- Subjective imputability of the violation: `dolus`, `culpa`, or `none` (c. 1321 §§2–3). -/
  imputability : Imputability
  /-- Explicit statutory exempting circumstances present (c. 1323 nn. 1°–7°). -/
  exemptingFactors : List ExemptingFactor := []
  /-- Explicit statutory mitigating circumstances present (c. 1324 §1 nn. 1°–10°). -/
  mitigatingFactors : List MitigatingFactor := []
  /-- Whether impairment of reason was deliberately sought to commit or excuse the
  offense (c. 1326 §1 n. 4°; bars automatic exemption under c. 1323 n. 6°). -/
  deliberatelySoughtImpairment : Bool := false
  deriving DecidableEq, Repr, BEq

namespace OffenseRecord

/-- Returns `true` iff at least one complete exemption under c. 1323 applies to `r`:
1. `r.offender.age < 16` (c. 1323 n. 1°),
2. lack of use of reason (`r.offender.hasUseOfReason = false`) not due to deliberate
   impairment (c. 1326 §1 n. 4°) or culpable drunkenness (c. 1324 §1 n. 2°), or
3. an explicit `ExemptingFactor` in `r.exemptingFactors` satisfying `effectivelyExemptsIn`
   (enforcing both c. 1323 n. 4° and c. 1323 n. 6° / c. 1326 §1 n. 4°). -/
def hasEffectiveExemption (r : OffenseRecord) : Bool :=
  decide (r.offender.age < 16) ||
  (!r.offender.hasUseOfReason && !r.deliberatelySoughtImpairment &&
    !(r.mitigatingFactors.any (fun m => decide (m = .culpableDrunkennessOrDisturbance)))) ||
  r.exemptingFactors.any (fun e => e.effectivelyExemptsIn r.delict r.deliberatelySoughtImpairment)

/-- Returns `true` iff at least one mitigating circumstance from c. 1324 §1 applies to `r`:
1. minor who has completed age 16 (`16 ≤ age < 18`, c. 1324 §1 n. 4°),
2. grave fear/necessity on an intrinsically evil or soul-harming act (downgraded from
   c. 1323 n. 4° to c. 1324 §1 n. 5°), or
3. an explicit `MitigatingFactor` listed in `r.mitigatingFactors` satisfying
   `effectivelyMitigates` (enforcing c. 1324 §1 n. 2°'s proviso for c. 1326 §1 n. 4°). -/
def hasEffectiveMitigation (r : OffenseRecord) : Bool :=
  (decide (16 ≤ r.offender.age) && decide (r.offender.age < 18)) ||
  (r.delict.isIntrinsicallyEvilOrHarmfulToSouls &&
    r.exemptingFactors.any (fun e => decide (e = .graveFearOrNecessity))) ||
  r.mitigatingFactors.any (fun m => m.effectivelyMitigates r.deliberatelySoughtImpairment)

end OffenseRecord

/-- Statutory reason why no canonical penalty is incurred. -/
inductive NoPenaltyReason where
  /-- c. 11: Merely ecclesiastical penal laws bind only baptized/received Catholics. -/
  | notBoundByEcclesiasticalLaw
  /-- c. 1321 §§2–3: Lacks required imputability (*dolus*, or express *culpa* provision). -/
  | lacksRequiredImputability
  /-- c. 1323: Offender is completely exempt from penalty. -/
  | exemptUnderCanon1323
  deriving DecidableEq, Repr, BEq

/-- Outcome of evaluating penal liability for an `OffenseRecord`. -/
inductive PenaltyEvaluation where
  /-- No canonical penalty is incurred (c. 11, c. 1321, or c. 1323). -/
  | noPenalty (reason : NoPenaltyReason)
  /-- c. 1324 §3: Mitigating circumstance blocks the *latae sententiae* penalty;
  offender is NOT bound automatically, though a lesser *ferendae sententiae* penalty
  or penance may be imposed for repentance or repair of scandal. -/
  | lataeSententiaeShielded (blockedPenalty : PrescribedPenalty)
  /-- c. 1324 §1: Mitigating circumstance requires diminishing the prescribed
  *ferendae sententiae* penalty or substituting a penance upon imposition. -/
  | mitigatedFerendaeSententiae (prescribed : PrescribedPenalty)
  /-- c. 1314: Full *ferendae sententiae* penalty may be imposed by a judge or superior
  (not incurred automatically). -/
  | imposableFerendaeSententiae (prescribed : PrescribedPenalty)
  /-- c. 1314: Prescribed *latae sententiae* penalty is incurred automatically (*ipso facto*). -/
  | incurredLataeSententiae (penalty : PrescribedPenalty)
  deriving DecidableEq, Repr, BEq

namespace PenaltyEvaluation

/-- Returns `true` iff the offender is subject to any penal liability (incurred,
imposable, or mitigated). Returns `false` iff the outcome is `.noPenalty _`. -/
def isPenalized : PenaltyEvaluation → Bool
  | .noPenalty _ => false
  | _ => true

/-- Returns `true` iff a *latae sententiae* penalty is actually incurred *ipso facto*. -/
def incursLataeSententiae : PenaltyEvaluation → Bool
  | .incurredLataeSententiae _ => true
  | _ => false

/-- Returns `true` iff the outcome allows imposing a diminished *ferendae sententiae*
penalty or penance under c. 1324 §§1, 3. -/
def allowsMitigatedImposition : PenaltyEvaluation → Bool
  | .lataeSententiaeShielded _ => true
  | .mitigatedFerendaeSententiae _ => true
  | _ => false

end PenaltyEvaluation

/-- Decidable penal evaluator under 2021 revised Book VI (cc. 11, 1314, 1321, 1323, 1324). -/
def evaluatePenalty (r : OffenseRecord) : PenaltyEvaluation :=
  if !r.offender.isCatholic then
    .noPenalty .notBoundByEcclesiasticalLaw
  else if !r.imputability.sufficesFor r.delict.punishesCulpa then
    .noPenalty .lacksRequiredImputability
  else if r.hasEffectiveExemption then
    .noPenalty .exemptUnderCanon1323
  else
    let p := r.delict.prescribedPenalty
    if r.hasEffectiveMitigation then
      match p.mode with
      | .lataeSententiae => .lataeSententiaeShielded p
      | .ferendaeSententiae => .mitigatedFerendaeSententiae p
    else
      match p.mode with
      | .lataeSententiae => .incurredLataeSententiae p
      | .ferendaeSententiae => .imposableFerendaeSententiae p

/-! ## Remission of Censures (cc. 1354–1358, c. 976) -/

/-- Procedural status of an incurred censure (cc. 1355–1357). -/
inductive CensureStatus where
  /-- An undeclared *latae sententiae* censure (cc. 1355 §2, 1357 §1). -/
  | undeclaredLataeSententiae
  /-- A *latae sententiae* censure formally declared by sentence or decree, or a
  *ferendae sententiae* censure formally imposed (c. 1355 §1, c. 1357 §3). -/
  | declaredOrImposed
  deriving DecidableEq, Repr, BEq

/-- Concrete incurred censure whose remission is sought (cc. 1331–1333, 1354–1357, 976). -/
structure IncurredCensure where
  kind : CensureKind
  reservation : ReservationScope
  status : CensureStatus
  deriving DecidableEq, Repr, BEq

/-- Context for evaluating whether an ecclesiastical authority or priest can remit a
censure (cc. 1354–1358, c. 976). -/
structure RemissionContext where
  /-- The censure to be remitted. -/
  censure : IncurredCensure
  /-- Authority level of the minister or superior acting. -/
  authority : AuthorityLevel
  /-- The minister acting as a physical person (must be priest/bishop for sacramental
  absolution under c. 976, c. 1357 §1, or c. 1355 §2 n. 3°). -/
  minister : Person
  /-- The offender / penitent seeking remission. -/
  penitent : Person
  /-- Whether remission occurs in the internal sacramental forum (confession). -/
  inSacramentalForum : Bool
  /-- Whether the priest possesses the faculty to hear confessions (required for c. 1357 §1;
  NOT required in danger of death under c. 976). -/
  hasConfessionFaculty : Bool
  /-- Whether it is burdensome for the penitent to remain in grave sin while awaiting the
  competent Superior (c. 1357 §1). -/
  urgentGraveBurden : Bool
  /-- Whether the authority holds a special mandate/faculty from the Apostolic See to
  remit a reserved censure (c. 1354 §§2–3). -/
  hasSpecialApostolicFaculty : Bool := false
  /-- Whether the offender has withdrawn from contumacy (required for remission of any
  censure under c. 1358 §1). -/
  withdrewFromContumacy : Bool := true
  deriving DecidableEq, Repr, BEq

/-- Outcome of evaluating authority to remit a censure (cc. 1354–1358, c. 976). -/
inductive RemissionOutcome where
  /-- Remission cannot validly/competently be granted in this context. -/
  | cannotRemit
  /-- Censure is remitted without further obligation of recourse. -/
  | remittedNoRecourse
  /-- Censure is remitted, subject to the statutory obligation of recourse within one
  month (or upon recovery) to the competent Superior (c. 1357 §§2–3). -/
  | remittedWithRecourseRequired
  deriving DecidableEq, Repr, BEq

namespace RemissionOutcome

/-- Returns `true` iff the censure is validly remitted (with or without recourse). -/
def isRemitted : RemissionOutcome → Bool
  | .cannotRemit => false
  | .remittedNoRecourse => true
  | .remittedWithRecourseRequired => true

/-- Returns `true` iff remission carries a subsequent obligation of recourse (c. 1357 §§2–3). -/
def requiresRecourse : RemissionOutcome → Bool
  | .remittedWithRecourseRequired => true
  | _ => false

end RemissionOutcome

/-- Evaluates whether and on what terms a censure can be remitted under cc. 1354–1358
and c. 976:
1. Offender must have withdrawn from contumacy (c. 1358 §1).
2. Apostolic See can remit any censure without recourse (cc. 1354–1355).
3. Holder of special Apostolic faculty can remit any censure (c. 1354 §§2–3).
4. Unreserved censures can be remitted by a Local Ordinary or higher (c. 1355 §§1–2),
   and undeclared unreserved *latae sententiae* censures can also be remitted by any
   Bishop in sacramental confession (c. 1355 §2 n. 3°).
5. In danger of death (`penitent.inDangerOfDeath = true`), ANY priest in the sacramental
   forum—even lacking faculties, suspended, or excommunicated—absolves validly and licitly
   from ANY censure (c. 976), with recourse upon recovery if declared/imposed or reserved
   to the Apostolic See (c. 1357 §3).
6. Outside danger of death, under urgent grave burden (`urgentGraveBurden = true`), a
   confessor with faculties can remit an undeclared *latae sententiae* excommunication or
   interdict in the internal sacramental forum, with mandatory recourse within one month
   (c. 1357 §§1–2). -/
def evaluateCensureRemission (ctx : RemissionContext) : RemissionOutcome :=
  if !ctx.withdrewFromContumacy then
    .cannotRemit
  else if ctx.authority = .apostolicSee then
    .remittedNoRecourse
  else if ctx.hasSpecialApostolicFaculty = true ∧
      (ctx.authority.isLocalOrdinaryOrHigher = true ∨
        (ctx.inSacramentalForum = true ∧ ctx.minister.isPriestOrBishop = true)) then
    .remittedNoRecourse
  else if ctx.censure.reservation = .unreserved ∧ ctx.authority.isLocalOrdinaryOrHigher = true then
    .remittedNoRecourse
  else if ctx.censure.reservation = .unreserved ∧
      ctx.censure.status = .undeclaredLataeSententiae ∧
      ctx.inSacramentalForum = true ∧ ctx.minister.isBishop = true then
    .remittedNoRecourse
  else if ctx.penitent.inDangerOfDeath = true ∧ ctx.inSacramentalForum = true ∧
      ctx.minister.isPriestOrBishop = true then
    if ctx.censure.reservation = .reservedToApostolicSee ∨
        ctx.censure.status = .declaredOrImposed then
      .remittedWithRecourseRequired
    else
      .remittedNoRecourse
  else if ctx.urgentGraveBurden = true ∧ ctx.inSacramentalForum = true ∧
      ctx.minister.isPriestOrBishop = true ∧ ctx.hasConfessionFaculty = true ∧
      ctx.censure.status = .undeclaredLataeSententiae ∧
      (ctx.censure.kind = .excommunication ∨ ctx.censure.kind = .interdict) then
    .remittedWithRecourseRequired
  else
    .cannotRemit

/-- Decidable predicate returning `true` iff the minister/authority in `ctx` can remit
the censure (cc. 1354–1358, c. 976). -/
def canRemitCensure (ctx : RemissionContext) : Bool :=
  (evaluateCensureRemission ctx).isRemitted

/-! ## Machine-Checked Theorems -/

/-! ### 1. Subjection to Ecclesiastical Penal Law (c. 11) -/

/-- **Book I / Book VI Bridge (c. 11)**: A person who is not baptized in or received into
the Catholic Church is not bound by ecclesiastical penal laws and incurs no penalty. -/
theorem nonCatholic_not_penalized (r : OffenseRecord)
    (hNonCath : r.offender.isCatholic = false) :
    evaluatePenalty r = .noPenalty .notBoundByEcclesiasticalLaw := by
  simp [evaluatePenalty, hNonCath]

/-! ### 2. Imputability Theorems (c. 1321 §§2–3, c. 1378 §2) -/

/-- **Imputability Theorem — Absence of Grave Imputability (c. 1321 §2)**:
Without grave imputability (`imputability = .none`), no canonical penalty is incurred. -/
theorem no_imputability_no_penalty (r : OffenseRecord)
    (hNone : r.imputability = .none) :
    (evaluatePenalty r).isPenalized = false := by
  unfold evaluatePenalty
  cases r.offender.isCatholic <;> simp [hNone, Imputability.sufficesFor, PenaltyEvaluation.isPenalized]

/-- **Imputability Theorem — Culpa Without Express Provision (c. 1321 §3)**:
A violation committed through omission of due diligence (*culpa*) incurs no penalty
unless the law expressly provides punishment for *culpa*. -/
theorem culpa_without_express_provision_no_penalty (r : OffenseRecord)
    (hCulpa : r.imputability = .culpa)
    (hNoProvision : r.delict.punishesCulpa = false) :
    (evaluatePenalty r).isPenalized = false := by
  unfold evaluatePenalty
  cases r.offender.isCatholic <;>
    simp [hCulpa, hNoProvision, Imputability.sufficesFor, PenaltyEvaluation.isPenalized]

/-- **General Imputability Theorem (c. 1321 §§2–3)**:
Absent *dolus*, no penalty is incurred unless the violation is imputable by *culpa*
AND the delict expressly provides for punishing *culpa*. -/
theorem absent_dolus_or_express_culpa_no_penalty (r : OffenseRecord)
    (hNoDolus : r.imputability ≠ .dolus)
    (hNoExpressCulpa : r.imputability = .none ∨ r.delict.punishesCulpa = false) :
    (evaluatePenalty r).isPenalized = false := by
  rcases hNoExpressCulpa with hNone | hNoProv
  · exact no_imputability_no_penalty r hNone
  · cases hi : r.imputability with
    | none => exact no_imputability_no_penalty r hi
    | culpa => exact culpa_without_express_provision_no_penalty r hi hNoProv
    | dolus => exact False.elim (hNoDolus hi)

/-- **Latae Sententiae Requires Dolus (c. 1321 §3)**:
No *latae sententiae* delict in Book VI can be incurred without *dolus*. -/
theorem latae_sententiae_requires_dolus (r : OffenseRecord)
    (hNoDolus : r.imputability ≠ .dolus) :
    (evaluatePenalty r).incursLataeSententiae = false := by
  cases hi : r.imputability with
  | none =>
    unfold evaluatePenalty
    cases r.offender.isCatholic <;>
      simp [hi, Imputability.sufficesFor, PenaltyEvaluation.incursLataeSententiae]
  | dolus => exact False.elim (hNoDolus hi)
  | culpa =>
    cases hmode : r.delict.prescribedPenalty.mode with
    | lataeSententiae =>
      have hNoCulpa := Delict.lataeSententiae_delicts_require_dolus r.delict hmode
      unfold evaluatePenalty
      cases r.offender.isCatholic <;>
        simp [hi, hNoCulpa, Imputability.sufficesFor, PenaltyEvaluation.incursLataeSententiae]
    | ferendaeSententiae =>
      unfold evaluatePenalty
      cases r.offender.isCatholic <;>
      cases r.delict.punishesCulpa <;>
      cases r.hasEffectiveExemption <;>
      cases r.hasEffectiveMitigation <;>
        simp [hi, hmode, Imputability.sufficesFor, PenaltyEvaluation.incursLataeSententiae]

/-- **Positive Culpa Witness (2021 revised c. 1378 §2 + c. 1321 §3)**:
Culpable negligence in performing or omitting an act of ecclesiastical office with harm
or scandal IS punishable with a *ferendae sententiae* expiatory penalty when committed by
an adult Catholic without exemptions or mitigating factors. -/
theorem negligent_office_abuse_punishable_under_culpa (r : OffenseRecord)
    (hDelict : r.delict = .negligentAbuseOfEcclesiasticalOffice)
    (hCath : r.offender.isCatholic = true)
    (hCulpa : r.imputability = .culpa)
    (hNoExempt : r.hasEffectiveExemption = false)
    (hNoMit : r.hasEffectiveMitigation = false) :
    evaluatePenalty r =
      .imposableFerendaeSententiae ⟨.ferendaeSententiae, .expiatory .justExpiatoryPenalty, .unreserved⟩ := by
  simp [evaluatePenalty, hCath, hDelict, hCulpa, hNoExempt, hNoMit,
    Delict.punishesCulpa, Delict.prescribedPenalty, Imputability.sufficesFor]

/-! ### 3. Exempting Innocence Theorems (c. 1323 nn. 1°–7°) -/

/-- Helper lemma: whenever `r.hasEffectiveExemption = true`, `evaluatePenalty r` yields no penalty. -/
theorem effective_exemption_no_penalty (r : OffenseRecord)
    (hExempt : r.hasEffectiveExemption = true) :
    (evaluatePenalty r).isPenalized = false := by
  unfold evaluatePenalty
  cases r.offender.isCatholic <;>
  cases r.imputability.sufficesFor r.delict.punishesCulpa <;>
    simp [hExempt, PenaltyEvaluation.isPenalized]

/-- **Exempting Innocence Theorem — Age Under 16 (c. 1323 n. 1°)**:
Anyone who has not completed the sixteenth year of age (`age < 16`) is completely
exempt from any canonical penalty, for every delict. -/
theorem under_sixteen_never_penalized (r : OffenseRecord)
    (hAge : r.offender.age < 16) :
    (evaluatePenalty r).isPenalized = false := by
  apply effective_exemption_no_penalty
  simp [OffenseRecord.hasEffectiveExemption, hAge]

/-- **Exempting Innocence Theorem — Statutory Exempting Factors (c. 1323 nn. 1°–7°)**:
Any exempting factor in `r.exemptingFactors` that effectively exempts `r.delict`
(respecting c. 1323 n. 4° for intrinsically evil acts and c. 1323 n. 6° / c. 1326 §1 n. 4°
for deliberately sought impairment) completely prevents incurring any penalty. -/
theorem exempting_factor_prevents_penalty (r : OffenseRecord) (e : ExemptingFactor)
    (hMem : e ∈ r.exemptingFactors)
    (hEff : e.effectivelyExemptsIn r.delict r.deliberatelySoughtImpairment = true) :
    (evaluatePenalty r).isPenalized = false := by
  apply effective_exemption_no_penalty
  unfold OffenseRecord.hasEffectiveExemption
  have hAny : r.exemptingFactors.any (fun x => x.effectivelyExemptsIn r.delict r.deliberatelySoughtImpairment) = true :=
    List.any_eq_true.mpr ⟨e, hMem, hEff⟩
  simp [hAny]

/-- **Exempting Innocence Theorem — Unconditional Exemptions (c. 1323 nn. 1°–3°, 5°, 7°)**:
Every statutory exemption without a statutory proviso (under age 16, non-culpable ignorance,
physical force/accident, legitimate self-defense, and non-culpable putative excuse) prevents
incurring any penalty unconditionally across ALL delicts and records. -/
theorem unconditional_exemption_prevents_penalty (r : OffenseRecord) (e : ExemptingFactor)
    (hMem : e ∈ r.exemptingFactors)
    (hNotFear : e ≠ .graveFearOrNecessity)
    (hNotReason : e ≠ .lackOfUseOfReason) :
    (evaluatePenalty r).isPenalized = false :=
  exempting_factor_prevents_penalty r e hMem
    (ExemptingFactor.unconditional_exemption_effectivelyExemptsIn e r.delict
      r.deliberatelySoughtImpairment hNotFear hNotReason)

/-- **Exempting Innocence Theorem — Lack of Use of Reason (c. 1323 n. 6°)**:
An offender lacking the use of reason (not due to deliberate impairment under c. 1326 §1 n. 4°
or culpable drunkenness under c. 1324 §1 n. 2°) incurs no canonical penalty. -/
theorem lack_of_use_of_reason_never_penalized (r : OffenseRecord)
    (hNoReason : r.offender.hasUseOfReason = false)
    (hNotDelib : r.deliberatelySoughtImpairment = false)
    (hNotDrunk : r.mitigatingFactors.any (fun m => decide (m = .culpableDrunkennessOrDisturbance)) = false) :
    (evaluatePenalty r).isPenalized = false := by
  apply effective_exemption_no_penalty
  simp [OffenseRecord.hasEffectiveExemption, hNoReason, hNotDelib, hNotDrunk]

/-- **Canon 1326 §1 n. 4° — Deliberately Sought Impairment Does Not Exempt**:
Lacking use of reason because impairment was deliberately sought to commit or excuse a
delict (`deliberatelySoughtImpairment = true`) does NOT trigger exemption under c. 1323 n. 6°
(even if `.lackOfUseOfReason` is explicitly listed). -/
theorem deliberate_impairment_does_not_exempt (r : OffenseRecord)
    (hAdult : 18 ≤ r.offender.age)
    (hDelib : r.deliberatelySoughtImpairment = true)
    (hOnlyReasonOrEmpty : ∀ e ∈ r.exemptingFactors, e = .lackOfUseOfReason) :
    r.hasEffectiveExemption = false := by
  have hNotLt16 : ¬ (r.offender.age < 16) := by omega
  have hNoneEff : r.exemptingFactors.any
      (fun e => e.effectivelyExemptsIn r.delict true) = false := by
    rw [List.any_eq_false]
    intro e hMem
    have hEq := hOnlyReasonOrEmpty e hMem
    simp [hEq, ExemptingFactor.effectivelyExemptsIn]
  simp [OffenseRecord.hasEffectiveExemption, hNotLt16, hDelib, hNoneEff]

/-- **Canon 1326 §1 n. 4° — Deliberate Impairment Overrides Both c. 1323 n. 6° and c. 1324 §1 n. 2°**:
If an adult Catholic deliberately induces drunkenness or mental disturbance in order to commit
or excuse a *latae sententiae* delict (`deliberatelySoughtImpairment = true`), neither lack of
use of reason (c. 1323 n. 6°) nor culpable drunkenness (c. 1324 §1 n. 2°) shields the offender
from incurring the *latae sententiae* penalty! -/
theorem deliberate_impairment_overrides_reason_and_drunkenness_defenses (r : OffenseRecord)
    (hCath : r.offender.isCatholic = true)
    (hAdult : 18 ≤ r.offender.age)
    (hDolus : r.imputability = .dolus)
    (hMode : r.delict.prescribedPenalty.mode = .lataeSententiae)
    (hDelib : r.deliberatelySoughtImpairment = true)
    (hExemptList : r.exemptingFactors = [.lackOfUseOfReason])
    (hMitList : r.mitigatingFactors = [.culpableDrunkennessOrDisturbance]) :
    evaluatePenalty r = .incurredLataeSententiae r.delict.prescribedPenalty := by
  have hNotLt16 : ¬ (r.offender.age < 16) := by omega
  have hNotLt18 : ¬ (r.offender.age < 18) := by omega
  simp [evaluatePenalty, OffenseRecord.hasEffectiveExemption, OffenseRecord.hasEffectiveMitigation,
    ExemptingFactor.effectivelyExemptsIn, MitigatingFactor.effectivelyMitigates,
    Imputability.sufficesFor, hCath, hDolus, hMode, hDelib, hExemptList, hMitList,
    hNotLt16, hNotLt18]

/-- **Canon 1323 n. 4° Positive Witness**:
Grave fear or necessity completely exempts from purely disciplinary/administrative delicts
that are neither intrinsically evil nor harmful to souls (e.g., c. 1388 §1). -/
theorem grave_fear_exempts_non_evil_delict (r : OffenseRecord)
    (hDelict : r.delict = .receivingOrdinationWithoutDimissorials)
    (hFear : ExemptingFactor.graveFearOrNecessity ∈ r.exemptingFactors) :
    (evaluatePenalty r).isPenalized = false := by
  apply exempting_factor_prevents_penalty r .graveFearOrNecessity hFear
  simp [ExemptingFactor.effectivelyExemptsIn, hDelict, Delict.isIntrinsicallyEvilOrHarmfulToSouls]

/-! ### 4. Latae Sententiae Mitigating Shield Theorems (c. 1324 §§1, 3) -/

/-- Helper lemma: whenever `r.hasEffectiveMitigation = true`, no *latae sententiae*
penalty is incurred (c. 1324 §3). -/
theorem effective_mitigation_blocks_latae_sententiae (r : OffenseRecord)
    (hMit : r.hasEffectiveMitigation = true) :
    (evaluatePenalty r).incursLataeSententiae = false := by
  unfold evaluatePenalty
  cases r.offender.isCatholic <;>
  cases r.imputability.sufficesFor r.delict.punishesCulpa <;>
  cases r.hasEffectiveExemption <;>
  cases hmode : r.delict.prescribedPenalty.mode <;>
    simp [hMit, hmode, PenaltyEvaluation.incursLataeSententiae]

/-- **Latae Sententiae Mitigating Shield Theorem (c. 1324 §3)**:
If ANY effective mitigating circumstance from c. 1324 §1 is present (all 10 grounds when
impairment was not deliberately sought under c. 1326 §1 n. 4°, and all 9 non-drunkenness
grounds unconditionally), the offender is NEVER bound by a *latae sententiae* penalty. -/
theorem mitigating_factor_blocks_latae_sententiae (r : OffenseRecord) (m : MitigatingFactor)
    (hMem : m ∈ r.mitigatingFactors)
    (hEff : m.effectivelyMitigates r.deliberatelySoughtImpairment = true) :
    (evaluatePenalty r).incursLataeSententiae = false := by
  apply effective_mitigation_blocks_latae_sententiae
  unfold OffenseRecord.hasEffectiveMitigation
  have hAny : r.mitigatingFactors.any
      (fun x => x.effectivelyMitigates r.deliberatelySoughtImpairment) = true :=
    List.any_eq_true.mpr ⟨m, hMem, hEff⟩
  simp [hAny]

/-- **Latae Sententiae Mitigating Shield — All 10 Grounds Absent c. 1326 §1 n. 4° (c. 1324 §3)**:
Absent deliberately sought mental impairment, EVERY mitigating factor in c. 1324 §1 nn. 1°–10°
completely blocks incurring any *latae sententiae* penalty. -/
theorem mitigating_factor_blocks_latae_sententiae_all (r : OffenseRecord) (m : MitigatingFactor)
    (hMem : m ∈ r.mitigatingFactors)
    (hNotDelib : r.deliberatelySoughtImpairment = false) :
    (evaluatePenalty r).incursLataeSententiae = false :=
  mitigating_factor_blocks_latae_sententiae r m hMem
    (by rw [hNotDelib]; exact MitigatingFactor.effectivelyMitigates_of_not_deliberate m)

/-- **Minors Never Incur Latae Sententiae Penalties (c. 1323 n. 1° + c. 1324 §1 n. 4° + §3)**:
Any minor below the age of 18 (`age < 18`) is NEVER bound by a *latae sententiae* penalty:
under age 16 they are completely exempt (c. 1323 n. 1°), and at ages 16–17 they are shielded
from *latae sententiae* penalties by c. 1324 §1 n. 4° and §3. -/
theorem minor_never_incurs_latae_sententiae (r : OffenseRecord)
    (hMinor : r.offender.age < 18) :
    (evaluatePenalty r).incursLataeSententiae = false := by
  by_cases h16 : r.offender.age < 16
  · have hNoPen := under_sixteen_never_penalized r h16
    cases heval : evaluatePenalty r with
    | noPenalty _ => rfl
    | lataeSententiaeShielded _ => rfl
    | mitigatedFerendaeSententiae _ => rfl
    | imposableFerendaeSententiae _ => rfl
    | incurredLataeSententiae _ =>
      simp [heval, PenaltyEvaluation.isPenalized] at hNoPen
  · apply effective_mitigation_blocks_latae_sententiae
    have hGe16 : 16 ≤ r.offender.age := Nat.le_of_not_lt h16
    simp [OffenseRecord.hasEffectiveMitigation, hGe16, hMinor]

/-- **Grave Fear Always Blocks Latae Sententiae Penalties (c. 1323 n. 4° + c. 1324 §1 n. 5° + §3)**:
Even on an intrinsically evil or soul-harming delict (such as procured abortion under c. 1397 §2),
compulsion of grave fear or necessity blocks any *latae sententiae* penalty: either it exempts
outright (c. 1323 n. 4°) or it downgrades to a c. 1324 §1 n. 5° mitigating factor blocking
*latae sententiae* penalties under c. 1324 §3. -/
theorem grave_fear_always_blocks_latae_sententiae (r : OffenseRecord)
    (hFear : ExemptingFactor.graveFearOrNecessity ∈ r.exemptingFactors) :
    (evaluatePenalty r).incursLataeSententiae = false := by
  cases hEvil : r.delict.isIntrinsicallyEvilOrHarmfulToSouls with
  | false =>
    have hNoPen : (evaluatePenalty r).isPenalized = false := by
      apply exempting_factor_prevents_penalty r .graveFearOrNecessity hFear
      simp [ExemptingFactor.effectivelyExemptsIn, hEvil]
    cases heval : evaluatePenalty r with
    | noPenalty _ => rfl
    | lataeSententiaeShielded _ => rfl
    | mitigatedFerendaeSententiae _ => rfl
    | imposableFerendaeSententiae _ => rfl
    | incurredLataeSententiae _ =>
      simp [heval, PenaltyEvaluation.isPenalized] at hNoPen
  | true =>
    apply effective_mitigation_blocks_latae_sententiae
    unfold OffenseRecord.hasEffectiveMitigation
    have hAny : r.exemptingFactors.any (fun e => decide (e = .graveFearOrNecessity)) = true :=
      List.any_eq_true.mpr ⟨.graveFearOrNecessity, hFear, by decide⟩
    simp [hEvil, hAny]

/-- **Mitigation Contrast — Ferendae Sententiae Still Imposable in Diminished Form (c. 1324 §1)**:
While mitigating circumstances block *latae sententiae* penalties (c. 1324 §3), a *ferendae sententiae*
delict committed by a Catholic with required imputability and no complete exemption remains
punishable by a diminished penalty or substituted penance (c. 1324 §1). -/
theorem mitigating_factor_allows_mitigated_ferendae_sententiae (r : OffenseRecord)
    (m : MitigatingFactor)
    (hMem : m ∈ r.mitigatingFactors)
    (hEff : m.effectivelyMitigates r.deliberatelySoughtImpairment = true)
    (hCath : r.offender.isCatholic = true)
    (hImp : r.imputability.sufficesFor r.delict.punishesCulpa = true)
    (hNoExempt : r.hasEffectiveExemption = false)
    (hMode : r.delict.prescribedPenalty.mode = .ferendaeSententiae) :
    evaluatePenalty r = .mitigatedFerendaeSententiae r.delict.prescribedPenalty := by
  have hMit : r.hasEffectiveMitigation = true := by
    unfold OffenseRecord.hasEffectiveMitigation
    have hAny : r.mitigatingFactors.any
        (fun x => x.effectivelyMitigates r.deliberatelySoughtImpairment) = true :=
      List.any_eq_true.mpr ⟨m, hMem, hEff⟩
    simp [hAny]
  simp [evaluatePenalty, hCath, hImp, hNoExempt, hMit, hMode]

/-- **Mitigation Contrast — Latae Sententiae Explicitly Shielded (c. 1324 §3)**:
Under the exact same hypotheses as `mitigating_factor_allows_mitigated_ferendae_sententiae`,
when the delict's mode is `lataeSententiae`, the outcome is `.lataeSententiaeShielded`
(so `incursLataeSententiae = false`, yet lesser penalties/penances may still be imposed). -/
theorem mitigating_factor_shields_latae_sententiae_exact (r : OffenseRecord)
    (m : MitigatingFactor)
    (hMem : m ∈ r.mitigatingFactors)
    (hEff : m.effectivelyMitigates r.deliberatelySoughtImpairment = true)
    (hCath : r.offender.isCatholic = true)
    (hImp : r.imputability.sufficesFor r.delict.punishesCulpa = true)
    (hNoExempt : r.hasEffectiveExemption = false)
    (hMode : r.delict.prescribedPenalty.mode = .lataeSententiae) :
    evaluatePenalty r = .lataeSententiaeShielded r.delict.prescribedPenalty := by
  have hMit : r.hasEffectiveMitigation = true := by
    unfold OffenseRecord.hasEffectiveMitigation
    have hAny : r.mitigatingFactors.any
        (fun x => x.effectivelyMitigates r.deliberatelySoughtImpairment) = true :=
      List.any_eq_true.mpr ⟨m, hMem, hEff⟩
    simp [hAny]
  simp [evaluatePenalty, hCath, hImp, hNoExempt, hMit, hMode]

/-! ### 5. Reservation & Danger-of-Death Remission Theorems (cc. 1354–1358, c. 976) -/

/-- **Contumacy Precondition (c. 1358 §1)**:
Remission of a censure cannot be granted while the offender has not withdrawn from contumacy. -/
theorem no_remission_without_withdrawal_from_contumacy (ctx : RemissionContext)
    (hContumacious : ctx.withdrewFromContumacy = false) :
    canRemitCensure ctx = false := by
  simp [canRemitCensure, evaluateCensureRemission, hContumacious, RemissionOutcome.isRemitted]

/-- **Strict Interpretation of Apostolic See Reservation (cc. 1354 §3, 1355 §§1–2)**:
Outside danger of death (c. 976), urgent confessor remission (c. 1357 §1), and special
Apostolic delegation (c. 1354 §§2–3), NO authority below the Apostolic See (including a
Local Ordinary or Diocesan Bishop) can remit a censure reserved to the Apostolic See. -/
theorem below_apostolic_see_cannot_ordinarily_remit_reserved (ctx : RemissionContext)
    (hReserved : ctx.censure.reservation = .reservedToApostolicSee)
    (hNotSee : ctx.authority ≠ .apostolicSee)
    (hNoSpecial : ctx.hasSpecialApostolicFaculty = false)
    (hNotDanger : ctx.penitent.inDangerOfDeath = false)
    (hNotUrgent : ctx.urgentGraveBurden = false) :
    canRemitCensure ctx = false := by
  unfold canRemitCensure evaluateCensureRemission
  cases ctx.withdrewFromContumacy <;>
    simp [hNotSee, hNoSpecial, hReserved, hNotDanger, hNotUrgent, RemissionOutcome.isRemitted]

/-- **Local Ordinary Reservation Boundary (cc. 1354 §3, 1355)**:
A Local Ordinary cannot ordinarily remit a censure reserved to the Apostolic See. -/
theorem local_ordinary_cannot_ordinarily_remit_reserved_censure (ctx : RemissionContext)
    (hAuth : ctx.authority = .localOrdinary)
    (hReserved : ctx.censure.reservation = .reservedToApostolicSee)
    (hNoSpecial : ctx.hasSpecialApostolicFaculty = false)
    (hNotDanger : ctx.penitent.inDangerOfDeath = false)
    (hNotUrgent : ctx.urgentGraveBurden = false) :
    canRemitCensure ctx = false :=
  below_apostolic_see_cannot_ordinarily_remit_reserved ctx hReserved
    (by simp [hAuth]) hNoSpecial hNotDanger hNotUrgent

/-- **Diocesan Bishop Reservation Boundary (cc. 1354 §3, 1355)**:
Even a Diocesan Bishop cannot ordinarily remit a censure reserved to the Apostolic See. -/
theorem diocesan_bishop_cannot_ordinarily_remit_reserved_censure (ctx : RemissionContext)
    (hAuth : ctx.authority = .diocesanBishop)
    (hReserved : ctx.censure.reservation = .reservedToApostolicSee)
    (hNoSpecial : ctx.hasSpecialApostolicFaculty = false)
    (hNotDanger : ctx.penitent.inDangerOfDeath = false)
    (hNotUrgent : ctx.urgentGraveBurden = false) :
    canRemitCensure ctx = false :=
  below_apostolic_see_cannot_ordinarily_remit_reserved ctx hReserved
    (by simp [hAuth]) hNoSpecial hNotDanger hNotUrgent

/-- **Apostolic See Supreme Remission Authority (cc. 1354–1355)**:
The Apostolic See can remit any censure without obligation of further recourse,
once the offender has withdrawn from contumacy. -/
theorem apostolic_see_can_remit_any_censure (ctx : RemissionContext)
    (hAuth : ctx.authority = .apostolicSee)
    (hRepent : ctx.withdrewFromContumacy = true) :
    evaluateCensureRemission ctx = .remittedNoRecourse := by
  simp [evaluateCensureRemission, hAuth, hRepent]

/-- **Ordinary Remission of Unreserved Censures (c. 1355 §§1–2)**:
A Local Ordinary (or higher) can remit any censure not reserved to the Apostolic See,
once the offender has withdrawn from contumacy. -/
theorem local_ordinary_can_remit_unreserved_censure (ctx : RemissionContext)
    (hAuth : ctx.authority.isLocalOrdinaryOrHigher = true)
    (hUnreserved : ctx.censure.reservation = .unreserved)
    (hRepent : ctx.withdrewFromContumacy = true) :
    canRemitCensure ctx = true := by
  unfold canRemitCensure evaluateCensureRemission
  simp only [hRepent, Bool.not_true, Bool.false_eq_true, ↓reduceIte, hUnreserved, hAuth,
    and_self]
  split
  · rfl
  · split <;> rfl

/-- **Danger-of-Death Universal Absolution Theorem (c. 976)**:
In danger of death, ANY priest in the sacramental forum—regardless of authority level,
even lacking confession faculties, even suspended or excommunicated—can validly and licitly
absolve a repentant penitent from ANY censure (whether excommunication, interdict, or
suspension; declared or undeclared; reserved to the Apostolic See or unreserved). -/
theorem danger_of_death_any_priest_can_remit_any_censure (ctx : RemissionContext)
    (hDanger : ctx.penitent.inDangerOfDeath = true)
    (hForum : ctx.inSacramentalForum = true)
    (hPriest : ctx.minister.isPriestOrBishop = true)
    (hRepent : ctx.withdrewFromContumacy = true) :
    canRemitCensure ctx = true := by
  unfold canRemitCensure evaluateCensureRemission
  simp only [hRepent, Bool.not_true, Bool.false_eq_true, ↓reduceIte,
    hDanger, hForum, hPriest, and_self]
  split
  · rfl
  · split
    · rfl
    · split
      · rfl
      · split
        · rfl
        · split <;> rfl

/-- **Danger-of-Death Recourse Obligation (c. 976 + c. 1357 §3)**:
When a priest without ordinary or special Apostolic competence remits an Apostolic-See-reserved
censure in danger of death under c. 976, remission is granted WITH an obligation of recourse
upon recovery (c. 1357 §3). -/
theorem danger_of_death_reserved_requires_recourse (ctx : RemissionContext)
    (hReserved : ctx.censure.reservation = .reservedToApostolicSee)
    (hNotSee : ctx.authority ≠ .apostolicSee)
    (hNoSpecial : ctx.hasSpecialApostolicFaculty = false)
    (hDanger : ctx.penitent.inDangerOfDeath = true)
    (hForum : ctx.inSacramentalForum = true)
    (hPriest : ctx.minister.isPriestOrBishop = true)
    (hRepent : ctx.withdrewFromContumacy = true) :
    evaluateCensureRemission ctx = .remittedWithRecourseRequired := by
  simp [evaluateCensureRemission, hRepent, hNotSee, hNoSpecial, hReserved,
    hDanger, hForum, hPriest]

/-- **Urgent Internal-Forum Confessor Remission (c. 1357 §§1–2)**:
Outside danger of death, a confessor with faculties can remit an undeclared *latae sententiae*
excommunication or interdict—even one reserved to the Apostolic See—under urgent grave burden,
subject to mandatory recourse within one month (c. 1357 §2). -/
theorem confessor_urgent_remission_reserved_excommunication (ctx : RemissionContext)
    (hKind : ctx.censure.kind = .excommunication)
    (hStatus : ctx.censure.status = .undeclaredLataeSententiae)
    (hReserved : ctx.censure.reservation = .reservedToApostolicSee)
    (hNotSee : ctx.authority ≠ .apostolicSee)
    (hNoSpecial : ctx.hasSpecialApostolicFaculty = false)
    (hNotDanger : ctx.penitent.inDangerOfDeath = false)
    (hUrgent : ctx.urgentGraveBurden = true)
    (hForum : ctx.inSacramentalForum = true)
    (hPriest : ctx.minister.isPriestOrBishop = true)
    (hFaculty : ctx.hasConfessionFaculty = true)
    (hRepent : ctx.withdrewFromContumacy = true) :
    evaluateCensureRemission ctx = .remittedWithRecourseRequired := by
  simp [evaluateCensureRemission, hRepent, hNotSee, hNoSpecial, hReserved,
    hNotDanger, hUrgent, hForum, hPriest, hFaculty, hStatus, hKind]

/-- **Canon 1357 §1 Scope Limit — Declared/Imposed Censures**:
Outside danger of death and without ordinary/Apostolic faculties, a mere confessor cannot
use c. 1357 §1 to remit a *declared or imposed* censure. -/
theorem confessor_cannot_urgently_remit_declared_censure (ctx : RemissionContext)
    (hDeclared : ctx.censure.status = .declaredOrImposed)
    (hNotOrd : ctx.authority.isLocalOrdinaryOrHigher = false)
    (hNoSpecial : ctx.hasSpecialApostolicFaculty = false)
    (hNotDanger : ctx.penitent.inDangerOfDeath = false) :
    canRemitCensure ctx = false := by
  have hNotSee : ctx.authority ≠ .apostolicSee := by
    intro h
    simp [h, AuthorityLevel.isLocalOrdinaryOrHigher, AuthorityLevel.atLeast, AuthorityLevel.rank] at hNotOrd
  unfold canRemitCensure evaluateCensureRemission
  cases ctx.withdrewFromContumacy <;>
    simp [hNotSee, hNoSpecial, hNotOrd, hDeclared, hNotDanger, RemissionOutcome.isRemitted]

/-- **Canon 1357 §1 Scope Limit — Suspension**:
Outside danger of death and without ordinary/Apostolic faculties (or a Bishop in confession
for an unreserved undeclared censure), a mere confessor cannot use c. 1357 §1 to remit a
*suspension* (c. 1357 §1 applies only to excommunication and interdict). -/
theorem confessor_cannot_urgently_remit_suspension (ctx : RemissionContext)
    (hSusp : ctx.censure.kind = .suspension)
    (hNotOrd : ctx.authority.isLocalOrdinaryOrHigher = false)
    (hNotBishop : ctx.minister.isBishop = false)
    (hNoSpecial : ctx.hasSpecialApostolicFaculty = false)
    (hNotDanger : ctx.penitent.inDangerOfDeath = false) :
    canRemitCensure ctx = false := by
  have hNotSee : ctx.authority ≠ .apostolicSee := by
    intro h
    simp [h, AuthorityLevel.isLocalOrdinaryOrHigher, AuthorityLevel.atLeast, AuthorityLevel.rank] at hNotOrd
  unfold canRemitCensure evaluateCensureRemission
  cases ctx.withdrewFromContumacy <;>
    simp [hNotSee, hNoSpecial, hNotOrd, hNotBishop, hSusp, hNotDanger, RemissionOutcome.isRemitted]

/-- **Canon 965 + Canon 976 Boundary — Non-Priest Cannot Remit in Danger of Death**:
Outside ordinary/Apostolic governance competence, a layperson or deacon (`isPriestOrBishop = false`)
cannot validly absolve or remit a censure in the sacramental forum, even in danger of death. -/
theorem non_priest_cannot_remit_in_danger_of_death (ctx : RemissionContext)
    (hNotPriest : ctx.minister.isPriestOrBishop = false)
    (hNotOrd : ctx.authority.isLocalOrdinaryOrHigher = false) :
    canRemitCensure ctx = false := by
  have hNotSee : ctx.authority ≠ .apostolicSee := by
    intro h
    simp [h, AuthorityLevel.isLocalOrdinaryOrHigher, AuthorityLevel.atLeast, AuthorityLevel.rank] at hNotOrd
  have hNotBishop : ctx.minister.isBishop = false := by
    cases hcs : ctx.minister.clericalState <;>
      simp [Person.isPriestOrBishop, Person.isBishop, ClericalState.isPriestOrBishop,
        ClericalState.isBishop, hcs] at hNotPriest ⊢
  unfold canRemitCensure evaluateCensureRemission
  cases ctx.withdrewFromContumacy <;>
    simp [hNotSee, hNotOrd, hNotPriest, hNotBishop, RemissionOutcome.isRemitted]

/-- **Urgent Internal-Forum Confessor Remission — Interdict (c. 1357 §§1–2)**:
Outside danger of death, a confessor with faculties can likewise remit an undeclared
*latae sententiae* interdict under urgent grave burden, with mandatory recourse within
one month. -/
theorem confessor_urgent_remission_interdict (ctx : RemissionContext)
    (hKind : ctx.censure.kind = .interdict)
    (hStatus : ctx.censure.status = .undeclaredLataeSententiae)
    (hReserved : ctx.censure.reservation = .reservedToApostolicSee)
    (hNotSee : ctx.authority ≠ .apostolicSee)
    (hNoSpecial : ctx.hasSpecialApostolicFaculty = false)
    (hNotDanger : ctx.penitent.inDangerOfDeath = false)
    (hUrgent : ctx.urgentGraveBurden = true)
    (hForum : ctx.inSacramentalForum = true)
    (hPriest : ctx.minister.isPriestOrBishop = true)
    (hFaculty : ctx.hasConfessionFaculty = true)
    (hRepent : ctx.withdrewFromContumacy = true) :
    evaluateCensureRemission ctx = .remittedWithRecourseRequired := by
  simp [evaluateCensureRemission, hRepent, hNotSee, hNoSpecial, hReserved,
    hNotDanger, hUrgent, hForum, hPriest, hFaculty, hStatus, hKind]

/-! ### 6. Major 2021 Book VI Particular Delict Theorems (cc. 1364–1398) -/

/-- **Heresy / Apostasy / Schism Theorem (2021 revised c. 1364 §1)**:
An adult Catholic with use of reason who deliberately commits apostasy, heresy
(obstinate denial/doubt of a c. 750 §1 dogma), or schism—with no exemptions or mitigating
factors—automatically incurs an unreserved *latae sententiae* excommunication. -/
theorem canon1364_heresy_incurs_latae_sententiae_excommunication (r : OffenseRecord)
    (hDelict : r.delict = .apostasyHeresyOrSchism)
    (hCath : r.offender.isCatholic = true)
    (hAdult : 18 ≤ r.offender.age)
    (hReason : r.offender.hasUseOfReason = true)
    (hDolus : r.imputability = .dolus)
    (hNoExempt : r.exemptingFactors = [])
    (hNoMit : r.mitigatingFactors = []) :
    evaluatePenalty r =
      .incurredLataeSententiae ⟨.lataeSententiae, .censure .excommunication, .unreserved⟩ := by
  have hNotLt16 : ¬ (r.offender.age < 16) := by omega
  have hNotLt18 : ¬ (r.offender.age < 18) := by omega
  simp [evaluatePenalty, OffenseRecord.hasEffectiveExemption, OffenseRecord.hasEffectiveMitigation,
    hDelict, hCath, hReason, hDolus, hNoExempt, hNoMit, hNotLt16, hNotLt18,
    Delict.prescribedPenalty, Imputability.sufficesFor]

/-- **Rejection of *Definitive Tenenda* / Condemned Doctrine Theorem
(2021 revised c. 1365; pre-2021 1983 CIC c. 1371 n. 1°)**:
Teaching a condemned doctrine or obstinately rejecting a c. 750 §2 (*definitive tenenda*)
or c. 752 teaching after warning carries a *ferendae sententiae* penalty (censure and
deprivation of office, plus optional c. 1336 §§2–4)—it does NOT incur a *latae sententiae*
penalty! -/
theorem canon1365_definitive_tenenda_rejection_ferendae_not_latae (r : OffenseRecord)
    (hDelict : r.delict = .obstinateRejectionOfDefinitiveDoctrine)
    (hCath : r.offender.isCatholic = true)
    (hAdult : 18 ≤ r.offender.age)
    (hReason : r.offender.hasUseOfReason = true)
    (hDolus : r.imputability = .dolus)
    (hNoExempt : r.exemptingFactors = [])
    (hNoMit : r.mitigatingFactors = []) :
    evaluatePenalty r =
      .imposableFerendaeSententiae ⟨.ferendaeSententiae, .expiatory .penalDeprivation, .unreserved⟩ ∧
    (evaluatePenalty r).incursLataeSententiae = false := by
  have hNotLt16 : ¬ (r.offender.age < 16) := by omega
  have hNotLt18 : ¬ (r.offender.age < 18) := by omega
  simp [evaluatePenalty, OffenseRecord.hasEffectiveExemption, OffenseRecord.hasEffectiveMitigation,
    PenaltyEvaluation.incursLataeSententiae,
    hDelict, hCath, hReason, hDolus, hNoExempt, hNoMit, hNotLt16, hNotLt18,
    Delict.prescribedPenalty, Imputability.sufficesFor]

/-- **Book III / Book VI Doctrinal Contrast Theorem
(c. 1364 §1 Heresy vs. 2021 c. 1365 [pre-2021 c. 1371 n. 1°] *Definitive Tenenda* Rejection)**:
For the exact same adult Catholic offender acting deliberately with no exemptions or
mitigating factors:
1. Heresy (c. 1364 §1, rejecting c. 750 §1 *de fide* dogma) incurs an automatic
   *latae sententiae* excommunication (`incursLataeSententiae = true`).
2. Obstinate rejection of c. 750 §2 (*definitive tenenda*) or c. 752 after warning
   (2021 c. 1365, pre-2021 c. 1371 n. 1°) does NOT incur any *latae sententiae* penalty
   (`incursLataeSententiae = false`); its penalty is strictly *ferendae sententiae*. -/
theorem heresy_vs_definitive_tenenda_rejection_contrast (p : Person)
    (hCath : p.isCatholic = true)
    (hAdult : 18 ≤ p.age)
    (hReason : p.hasUseOfReason = true) :
    let heresyRec : OffenseRecord :=
      { offender := p, delict := .apostasyHeresyOrSchism, imputability := .dolus }
    let defTenendaRec : OffenseRecord :=
      { offender := p, delict := .obstinateRejectionOfDefinitiveDoctrine, imputability := .dolus }
    Delict.apostasyHeresyOrSchism.canonNumber = 1364 ∧
    Delict.obstinateRejectionOfDefinitiveDoctrine.canonNumber = 1365 ∧
    evaluatePenalty heresyRec =
      .incurredLataeSententiae ⟨.lataeSententiae, .censure .excommunication, .unreserved⟩ ∧
    (evaluatePenalty heresyRec).incursLataeSententiae = true ∧
    evaluatePenalty defTenendaRec =
      .imposableFerendaeSententiae ⟨.ferendaeSententiae, .expiatory .penalDeprivation, .unreserved⟩ ∧
    (evaluatePenalty defTenendaRec).incursLataeSententiae = false := by
  dsimp only
  have h1 := canon1364_heresy_incurs_latae_sententiae_excommunication
    { offender := p, delict := .apostasyHeresyOrSchism, imputability := .dolus }
    rfl hCath hAdult hReason rfl rfl rfl
  have h2 := canon1365_definitive_tenenda_rejection_ferendae_not_latae
    { offender := p, delict := .obstinateRejectionOfDefinitiveDoctrine, imputability := .dolus }
    rfl hCath hAdult hReason rfl rfl rfl
  exact ⟨rfl, rfl, h1, by rw [h1]; rfl, h2.1, h2.2⟩

/-- **Persistent Disobedience After Warning (2021 revised c. 1371 §1)**:
Disobeying a lawful command or prohibition of the Apostolic See, Ordinary, or Superior
and persisting after warning carries a *ferendae sententiae* penalty (not *latae sententiae*). -/
theorem canon1371_persistent_disobedience_ferendae (r : OffenseRecord)
    (hDelict : r.delict = .persistentDisobedienceAfterWarning)
    (hCath : r.offender.isCatholic = true)
    (hAdult : 18 ≤ r.offender.age)
    (hReason : r.offender.hasUseOfReason = true)
    (hDolus : r.imputability = .dolus)
    (hNoExempt : r.exemptingFactors = [])
    (hNoMit : r.mitigatingFactors = []) :
    evaluatePenalty r =
      .imposableFerendaeSententiae ⟨.ferendaeSententiae, .expiatory .justExpiatoryPenalty, .unreserved⟩ ∧
    (evaluatePenalty r).incursLataeSententiae = false := by
  have hNotLt16 : ¬ (r.offender.age < 16) := by omega
  have hNotLt18 : ¬ (r.offender.age < 18) := by omega
  simp [evaluatePenalty, OffenseRecord.hasEffectiveExemption, OffenseRecord.hasEffectiveMitigation,
    PenaltyEvaluation.incursLataeSententiae,
    hDelict, hCath, hReason, hDolus, hNoExempt, hNoMit, hNotLt16, hNotLt18,
    Delict.prescribedPenalty, Imputability.sufficesFor]

/-- **2021 Book VI Flagship Canon — Clerical Offense Against Sixth Commandment With Minor
(2021 revised c. 1398 §1)**:
A Catholic cleric who deliberately commits an offense against the sixth commandment with
a minor or vulnerable person (with no exemptions or mitigating factors) is subject to
mandatory *ferendae sententiae* deprivation of office and other just penalties, is eligible
for dismissal from the clerical state (c. 1336 §5, c. 1398 §1), and falls under the
*delicta graviora* competence of the Dicastery for the Doctrine of the Faith (*SST*). -/
theorem canon1398_cleric_offense_with_minor_deprivation_and_dismissal_eligible (r : OffenseRecord)
    (hDelict : r.delict = .offenseAgainstSixthCommandmentWithMinor)
    (hCath : r.offender.isCatholic = true)
    (hCleric : r.offender.isCleric = true)
    (hAdult : 18 ≤ r.offender.age)
    (hReason : r.offender.hasUseOfReason = true)
    (hDolus : r.imputability = .dolus)
    (hNoExempt : r.exemptingFactors = [])
    (hNoMit : r.mitigatingFactors = []) :
    r.delict.canonNumber = 1398 ∧
    evaluatePenalty r =
      .imposableFerendaeSententiae ⟨.ferendaeSententiae, .expiatory .penalDeprivation, .unreserved⟩ ∧
    (evaluatePenalty r).incursLataeSententiae = false ∧
    r.delict.canDismissOffenderFromClericalState r.offender = true ∧
    r.delict.isReservedToDDFUnderSST = true := by
  have hNotLt16 : ¬ (r.offender.age < 16) := by omega
  have hNotLt18 : ¬ (r.offender.age < 18) := by omega
  simp [evaluatePenalty, OffenseRecord.hasEffectiveExemption, OffenseRecord.hasEffectiveMitigation,
    PenaltyEvaluation.incursLataeSententiae, Delict.canonNumber,
    Delict.canDismissOffenderFromClericalState, Delict.allowsDismissalFromClericalState,
    Delict.isReservedToDDFUnderSST,
    hDelict, hCath, hCleric, hReason, hDolus, hNoExempt, hNoMit, hNotLt16, hNotLt18,
    Delict.prescribedPenalty, Imputability.sufficesFor]

/-- **Clerical Dismissal Applies to Clerics Only (c. 1336 §5, c. 1398 §§1–2)**:
A layperson (`p.isCleric = false`) can never be dismissed from the clerical state for
any delict (under c. 1398 §2, non-clerical offenders receive c. 1336 §§2–4 penalties instead). -/
theorem non_cleric_cannot_be_dismissed_from_clerical_state (d : Delict) (p : Person)
    (hLay : p.isCleric = false) :
    d.canDismissOffenderFromClericalState p = false := by
  simp [Delict.canDismissOffenderFromClericalState, hLay]

/-- **Consecration of a Bishop Without Pontifical Mandate Theorem (2021 revised c. 1387)**:
An adult Catholic possessing the use of reason who deliberately consecrates a bishop
(or receives episcopal consecration) without a pontifical mandate, with no exempting
or mitigating circumstances, automatically incurs a *latae sententiae* excommunication
reserved to the Apostolic See. -/
theorem consecration_without_mandate_incurs_reserved_excommunication (r : OffenseRecord)
    (hDelict : r.delict = .consecrationOfBishopWithoutMandate)
    (hCath : r.offender.isCatholic = true)
    (hAdult : 18 ≤ r.offender.age)
    (hReason : r.offender.hasUseOfReason = true)
    (hDolus : r.imputability = .dolus)
    (hNoExempt : r.exemptingFactors = [])
    (hNoMit : r.mitigatingFactors = []) :
    evaluatePenalty r =
      .incurredLataeSententiae ⟨.lataeSententiae, .censure .excommunication, .reservedToApostolicSee⟩ := by
  have hNotLt16 : ¬ (r.offender.age < 16) := by omega
  have hNotLt18 : ¬ (r.offender.age < 18) := by omega
  simp [evaluatePenalty, OffenseRecord.hasEffectiveExemption, OffenseRecord.hasEffectiveMitigation,
    hDelict, hCath, hReason, hDolus, hNoExempt, hNoMit, hNotLt16, hNotLt18,
    Delict.prescribedPenalty, Imputability.sufficesFor]

/-- **Consecration Without Mandate — Remission Reservation Corollary (cc. 1387, 1354 §3, 1355)**:
The *latae sententiae* excommunication incurred under c. 1387 is reserved to the Apostolic See,
so a Local Ordinary cannot ordinarily remit it outside danger of death, urgent c. 1357 grave
burden, or special Apostolic faculty. -/
theorem consecration_without_mandate_not_ordinarily_remissible_by_local_ordinary
    (minister penitent : Person) (status : CensureStatus)
    (hNotDanger : penitent.inDangerOfDeath = false)
    (inForum hasFaculty : Bool) :
    canRemitCensure {
      censure := ⟨.excommunication, Delict.consecrationOfBishopWithoutMandate.prescribedPenalty.reservation, status⟩
      authority := .localOrdinary
      minister := minister
      penitent := penitent
      inSacramentalForum := inForum
      hasConfessionFaculty := hasFaculty
      urgentGraveBurden := false
      hasSpecialApostolicFaculty := false
      withdrewFromContumacy := true
    } = false := by
  apply local_ordinary_cannot_ordinarily_remit_reserved_censure
  · rfl
  · rfl
  · rfl
  · exact hNotDanger
  · rfl

/-- **Procured Abortion Under 2021 Revised Book VI (c. 1397 §2)**:
Deliberately procuring an abortion (by an adult Catholic with use of reason and no
exempting or mitigating circumstances) incurs an unreserved *latae sententiae*
excommunication (NOT reserved to the Apostolic See, unlike cc. 1370 §1, 1379 §3,
1382 §1, 1384, 1386 §1, and 1387). -/
theorem procured_abortion_incurs_unreserved_excommunication (r : OffenseRecord)
    (hDelict : r.delict = .procuredAbortion)
    (hCath : r.offender.isCatholic = true)
    (hAdult : 18 ≤ r.offender.age)
    (hReason : r.offender.hasUseOfReason = true)
    (hDolus : r.imputability = .dolus)
    (hNoExempt : r.exemptingFactors = [])
    (hNoMit : r.mitigatingFactors = []) :
    evaluatePenalty r =
      .incurredLataeSententiae ⟨.lataeSententiae, .censure .excommunication, .unreserved⟩ := by
  have hNotLt16 : ¬ (r.offender.age < 16) := by omega
  have hNotLt18 : ¬ (r.offender.age < 18) := by omega
  simp [evaluatePenalty, OffenseRecord.hasEffectiveExemption, OffenseRecord.hasEffectiveMitigation,
    hDelict, hCath, hReason, hDolus, hNoExempt, hNoMit, hNotLt16, hNotLt18,
    Delict.prescribedPenalty, Imputability.sufficesFor]

/-- **Procured Abortion Under Grave Fear (c. 1397 §2 + c. 1323 n. 4° + c. 1324 §1 n. 5°, §3)**:
Even though procured abortion is intrinsically evil (so grave fear does not completely exempt
under c. 1323 n. 4°), grave fear automatically triggers c. 1324 §1 n. 5°, shielding the person
from incurring the *latae sententiae* excommunication under c. 1324 §3. -/
theorem procured_abortion_under_grave_fear_shielded (r : OffenseRecord)
    (hDelict : r.delict = .procuredAbortion)
    (hCath : r.offender.isCatholic = true)
    (hAdult : 18 ≤ r.offender.age)
    (hReason : r.offender.hasUseOfReason = true)
    (hDolus : r.imputability = .dolus)
    (hFear : r.exemptingFactors = [.graveFearOrNecessity])
    (hNoMit : r.mitigatingFactors = []) :
    evaluatePenalty r =
      .lataeSententiaeShielded ⟨.lataeSententiae, .censure .excommunication, .unreserved⟩ := by
  have hNotLt16 : ¬ (r.offender.age < 16) := by omega
  have hNotLt18 : ¬ (r.offender.age < 18) := by omega
  simp [evaluatePenalty, OffenseRecord.hasEffectiveExemption, OffenseRecord.hasEffectiveMitigation,
    ExemptingFactor.effectivelyExemptsIn, Delict.isIntrinsicallyEvilOrHarmfulToSouls,
    Delict.prescribedPenalty, Imputability.sufficesFor,
    hDelict, hCath, hReason, hDolus, hFear, hNoMit, hNotLt16, hNotLt18]

/-- **Apostolic See Reserved Delicts Classification (2021 Revised Book VI)**:
Exactly six delicts in our Book VI catalog carry a *latae sententiae* excommunication
reserved to the Apostolic See:
- c. 1370 §1 (physical force against the Roman Pontiff),
- c. 1379 §3 (attempted ordination of a woman),
- c. 1382 §1 (desecration of consecrated species),
- c. 1384 (absolution of an accomplice),
- c. 1386 §1 (direct violation of the sacramental seal), and
- c. 1387 (consecration of a bishop without pontifical mandate). -/
theorem reserved_to_apostolic_see_iff (d : Delict) :
    d.isReservedToApostolicSee = true ↔
      d = .physicalForceAgainstRomanPontiff ∨
      d = .attemptedOrdinationOfWoman ∨
      d = .desecrationOfConsecratedSpecies ∨
      d = .absolutionOfAccomplice ∨
      d = .directViolationOfSacramentalSeal ∨
      d = .consecrationOfBishopWithoutMandate := by
  cases d <;> simp [Delict.isReservedToApostolicSee, Delict.prescribedPenalty]

end CanonLaw
