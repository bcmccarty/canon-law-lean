import CanonLaw.Basic

/-!
# Rung 2–3 Statutory Lacuna, Competence Deadlock & Threshold Asymmetry Hunter (`CanonLaw.LacunaHunter`)

Independent atomic per-canon formalization and exhaustive finite-space / temporal-step
hunters across Books I, II, IV, VI, and VII of the 1983 *Codex Iuris Canonici* (CIC),
the 1990 *Codex Canonum Ecclesiarum Orientalium* (CCEO), Pope Francis's 2015 *Mitis Iudex
Dominus Iesus*, and Pope Francis's 2023 *Expedit ut iura*.

Every canon rule is encoded **independently** from its literal statutory text — without
hand-smoothing cross-canon tensions — and fed into executable pure Lean 4 hunters
(zero `sorry`, zero custom `axiom`, zero `native_decide`/`unsafe`/`partial`, zero warnings).

## Findings Summary
1. **Historical Calibration — 2023 *Expedit ut iura* (April 2, 2023; effective May 7, 2023)**:
   - Pre-2023: CIC c. 700 gave dismissed Latin religious **10 days** (*intra decem dies*),
     whereas CCEO c. 501 §2 gave dismissed Eastern religious **15 days** (*intra quindecim
     dies*) and CIC c. 1737 §2 gave general administrative appellants **15 useful days**.
   - Our hunter `huntLatinReligiousDisadvantage .pre2023` automatically discovers concrete
     days **11–15** where a dismissed Latin religious lost suspensive recourse while Eastern
     religious and general administrative appellants retained it.
   - Post-2023 *Expedit ut iura* amended **both** CIC c. 700 (Art. 1) and CCEO c. 501 §2
     (Art. 2) to **30 days** (*intra triginta dies*) and removed the c. 1734 §1 *remonstratio*
     prerequisite from c. 700 — clearing the historical Latin-religious disadvantage (`= []`),
     while leaving **two live 2026 asymmetries**:
     (a) **Intra-code 30-day vs. 15-day gap**: general hierarchical recourse (CIC c. 1737 §2,
         e.g., removal of a diocesan pastor under c. 1745 or extrajudicial penal decree under
         c. 1720) remains capped at **15 useful days** (after a 10-useful-day *remonstratio*
         under c. 1734 §2), half the 30-day window of 2023 c. 700;
     (b) **Cross-code remedy asymmetry**: CCEO c. 501 §2 grants a dismissed Eastern religious
         the option of requesting a **judicial process** in addition to recourse, whereas
         CIC c. 700 provides administrative recourse only.
2. **Live Hunter 1 — Book I c. 144 §2 (*Ecclesia supplet*) Literal Enumeration Lacuna**:
   - Literal CIC c. 144 §2 enumerates *"cann. 882, 883, 966, et 1111, § 1"* — omitting
     Book IV **c. 1112** (delegated lay witnesses for marriage where clerics are lacking).
   - Exhaustive search over all 35 `(ActKind × SupplyTrigger)` pairs discovers **4 concrete
     lacuna witnesses** (all 4 valid triggers on `layMarriageDelegationCan1112`), contrasting
     cleric delegation (c. 1111 §1, supplied) vs. lay delegation (c. 1112, omitted).
3. **Live Hunter 2 — Book II *Sede Vacante* (cc. 427–428) × Book VII *Processus Brevior* (cc. 1683–1687)**:
   - Multi-step governance state machine (`occupied → vacantUnder1Yr → vacantOver1Yr`) proves
     that during *sede vacante* / *sede impedita* without a Coadjutor Bishop (c. 409 §1) or
     episcopal Apostolic Administrator, the Diocesan Administrator holds ordinary executive
     power (c. 427 §1) yet CANNOT personally pronounce a *processus brevior* sentence
     (cc. 1683, 1687 §1: *"Ipsi Episcopo dioecesano competit"*), creating a concrete local
     competence deadlock for manifestly null joint petitions.
4. **Live Hunter 3 — Cross-Book Canonical Age-Threshold Sweep (`age ∈ 0..25`, `sex ∈ {male, female}`)**:
   - Exhaustive 52-state sweep across cc. 97, 1083 §1, 1252, 1323 n. 1°, 1324 §1 n. 4° & §3,
     1478 §3, and 1550 §1 proves:
     (a) Sex-asymmetric universal marriage validity at ages **14–15** (c. 1083 §1);
     (b) At ages **14–15**, a female can validly contract marriage (c. 1083 §1) and litigate
         her own marriage nullity trial without parental consent (c. 1478 §3) while **100%
         immune from all Book VI penal sanctions** (c. 1323 n. 1°);
     (c) Six `(sex, age)` pairs where marriage validity coexists with full Book VI *latae
         sententiae* immunity (c. 1324 §3).
5. **Live Hunter 4 — Dispensation Power Non-Monotonicity Across cc. 1078, 1079 & 1080**:
   - Exhaustive search over `(Authority × Context × Impediment)` proves that in *omnia parata*
     (c. 1080 §1: *"iis exceptis de quibus in can. 1078, § 2, n. 1"*), a Local Ordinary CAN
     dispense **public *crimen* (conjugicide, c. 1090)** — papal-reserved under c. 1078 §2
     n. 2° — yet CANNOT dispense **diaconate (c. 1087)** or **pontifical vow of chastity
     (c. 1088)**, even though in danger of death (c. 1079 §1) the Local Ordinary dispenses
     all three (excluding only presbyterate and divine law).
6. **Verified Legislative Patch Engine (`LacunaPatchSet`)**:
   - Proves constructively that concrete candidate patches eliminate every target defect
     list (`= []`) with **zero regressions** on core invariants (*nihil innovetur* c. 428 §1,
     non-supply of judicial power c. 144 §1, under-16 penal exemption c. 1323 n. 1°, papal
     non-appealability c. 1732, and presbyterate/divine-law non-dispensability cc. 1078–1079).
-/

namespace CanonLaw.LacunaHunter

open CanonLaw

/-! ## Section 1: Historical Calibration — 2023 *Expedit ut iura* Recourse Asymmetry (CIC c. 700, CCEO c. 501 §2, CIC cc. 1734, 1737) -/

/-- Legislative snapshot for evaluating recourse deadlines before and after Pope Francis's
*motu proprio* ***Expedit ut iura*** (signed April 2, 2023; effective May 7, 2023).

Verbatim Latin (CIC c. 700):
- Pre-2023 (1983 CIC): *"Decretum vero, ut valeat, indicare debet ius, quo dimissus gaudet,
  recurrendi **intra decem dies** a recepta notificatione ad auctoritatem competentem."*
- Post-2023 (*Expedit ut iura*, Art. 1): *"Decretum vero, ut valeat, indicare debet ius, quo
  dimissus gaudet, recurrendi, absque petitione de qua in can. 1734, § 1, **intra triginta
  dies** a recepta notificatione ad auctoritatem competentem. Recursus effectum habet
  suspensivum."*
- Post-2023 (*Expedit ut iura*, Art. 2) simultaneously amended CCEO c. 501 §2 from **15 days**
  (*intra quindecim dies*) to **30 days** (*intra triginta dies*). -/
inductive RecourseSnapshot where
  /-- Original 1983 CIC + 1990 CCEO deadlines (prior to May 7, 2023). -/
  | pre2023
  /-- Current universal law post-2023 *Expedit ut iura* (effective May 7, 2023). -/
  | post2023_expeditUtIura
  deriving DecidableEq, Repr, BEq

/-- Independent atomic rule — **CIC c. 700**: suspensive recourse window (in days) for a
dismissed professed religious in the Latin Church (`10` pre-2023 vs. `30` post-2023). -/
def cic700_dismissalRecourseWindow : RecourseSnapshot → Nat
  | .pre2023 => 10
  | .post2023_expeditUtIura => 30

/-- Independent atomic rule — **CCEO c. 501 §2**: suspensive recourse window (in days) for a
dismissed Eastern religious (`15` pre-2023 vs. `30` post-2023 *Expedit ut iura* Art. 2). -/
def cceo501_dismissalRecourseWindow : RecourseSnapshot → Nat
  | .pre2023 => 15
  | .post2023_expeditUtIura => 30

/-- Independent atomic rule — **CIC c. 1737 §2**: general hierarchical recourse window
(in useful days) against singular administrative decrees (e.g., pastor removal under c. 1745
or extrajudicial penal decree under c. 1720). Unchanged (`15`) by 2023 *Expedit ut iura*. -/
def cic1737_generalRecourseWindow : RecourseSnapshot → Nat
  | .pre2023 => 15
  | .post2023_expeditUtIura => 15

/-- Independent atomic rule — **CIC c. 1734 §2**: mandatory prior written *remonstratio*
window (in useful days) for general diocesan-bishop administrative decrees (`10` days). -/
def cic1734_remonstratioWindow : Nat := 10

/-- Independent atomic rule — **CIC c. 1732**: decrees of the Roman Pontiff or an Ecumenical
Council are strictly excluded from hierarchical recourse (core invariant). -/
def cic1732_allowsRecourseAgainstSupremeAuthority : Bool := false

/-- Independent atomic rule — **CCEO c. 501 §2 vs. CIC c. 700**: Eastern religious dismissed
under CCEO c. 501 §2 may elect a **judicial process** instead of administrative recourse,
whereas Latin CIC c. 700 grants suspensive administrative recourse only. -/
def cceo501_allowsJudicialElection : Bool := true
def cic700_allowsJudicialElection : Bool := false

/-- Concrete timeline witness produced by the recourse-deadline hunters. -/
structure RecourseDayWitness where
  day : Nat
  cic700Open : Bool
  cceo501Open : Bool
  cic1737Open : Bool
  deriving DecidableEq, Repr, BEq

/-- Evaluates recourse openness on `day` (days elapsed since decree notification) across
CIC c. 700, CCEO c. 501 §2, and CIC c. 1737 §2. -/
def evalRecourseDay (snap : RecourseSnapshot) (day : Nat) : RecourseDayWitness :=
  { day := day
    cic700Open := decide (day ≤ cic700_dismissalRecourseWindow snap)
    cceo501Open := decide (day ≤ cceo501_dismissalRecourseWindow snap)
    cic1737Open := decide (day ≤ cic1737_generalRecourseWindow snap) }

/-- Concrete day range `1..35` swept by the recourse deadline hunters. -/
def recourseSweepDays : List Nat :=
  (List.range 35).map (· + 1)

/-- **Historical Calibration Hunter**: Sweeps `day ∈ 1..35` for days on which a dismissed
Latin religious (`cic700Open = false`) has LOST suspensive recourse while an Eastern
religious (`cceo501Open = true`) or general administrative appellant (`cic1737Open = true`)
still retains open recourse. -/
def huntLatinReligiousDisadvantage (snap : RecourseSnapshot) : List RecourseDayWitness :=
  (recourseSweepDays.map (evalRecourseDay snap)).filter fun w =>
    !w.cic700Open && (w.cceo501Open || w.cic1737Open)

/-- **Cross-Code Religious Dismissal Deadline Hunter**: Sweeps `day ∈ 1..35` for days where
CIC c. 700 and CCEO c. 501 §2 disagree on whether suspensive dismissal recourse is open. -/
def huntCrossCodeReligiousWindowGap (snap : RecourseSnapshot) : List RecourseDayWitness :=
  (recourseSweepDays.map (evalRecourseDay snap)).filter fun w =>
    w.cic700Open != w.cceo501Open

/-- **Live 2026 Intra-Code Asymmetry Hunter**: Sweeps `day ∈ 1..35` for days where a
dismissed religious retains suspensive recourse (`cic700Open = true`) while a general
administrative appellant (e.g., removed pastor under c. 1745 or recipient of an
extrajudicial penal decree under c. 1720) is time-barred under CIC c. 1737 §2
(`cic1737Open = false`). -/
def huntDismissalVsGeneralRecourseAsymmetry (snap : RecourseSnapshot) : List RecourseDayWitness :=
  (recourseSweepDays.map (evalRecourseDay snap)).filter fun w =>
    w.cic700Open && !w.cic1737Open

/-- **Historical Calibration Theorem (Pre-2023 *Expedit ut iura*)**: Independent encoding
of 1983 CIC c. 700 (10 days), 1990 CCEO c. 501 §2 (15 days), and CIC c. 1737 §2 (15 days)
automatically rediscovers the **5 concrete days (11–15)** on which dismissed Latin religious
were uniquely disadvantaged prior to 2023 *Expedit ut iura*. -/
theorem calibration_pre2023_rediscovers_latin_religious_disadvantage :
    (huntLatinReligiousDisadvantage .pre2023).map (·.day) = [11, 12, 13, 14, 15] ∧
    (huntCrossCodeReligiousWindowGap .pre2023).map (·.day) = [11, 12, 13, 14, 15] := by
  decide

/-- **Historical Calibration Theorem (Post-2023 *Expedit ut iura* Resolution)**: Pope
Francis's April 2, 2023 *motu proprio* *Expedit ut iura* (amending BOTH CIC c. 700 and
CCEO c. 501 §2 to 30 days) completely eliminates BOTH the pre-2023 Latin-religious
disadvantage AND the cross-code religious dismissal deadline gap. -/
theorem calibration_post2023_clears_historical_religious_window_gap :
    huntLatinReligiousDisadvantage .post2023_expeditUtIura = [] ∧
    huntCrossCodeReligiousWindowGap .post2023_expeditUtIura = [] := by
  decide

/-- **Live 2026 Finding (Post-2023 Intra-Code Administrative Recourse Asymmetry)**: Because
2023 *Expedit ut iura* raised CIC c. 700 to 30 days without modifying CIC c. 1737 §2 (still
15 useful days), our hunter automatically discovers **15 live 2026 asymmetric days
(days 16–30)** where a dismissed religious has open suspensive recourse while a removed
diocesan pastor (c. 1745) or extrajudicially penalized cleric (c. 1720) is time-barred. -/
theorem live2026_post2023_general_recourse_asymmetry :
    huntDismissalVsGeneralRecourseAsymmetry .pre2023 = [] ∧
    (huntDismissalVsGeneralRecourseAsymmetry .post2023_expeditUtIura).length = 15 ∧
    (huntDismissalVsGeneralRecourseAsymmetry .post2023_expeditUtIura).map (·.day) =
      [16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 27, 28, 29, 30] := by
  decide

/-- **Live 2026 Cross-Code Structural Asymmetry (CCEO c. 501 §2 vs. CIC c. 700)**: Even
after *Expedit ut iura* harmonized both deadlines to 30 days, CCEO c. 501 §2 preserves an
Eastern religious's right to elect a judicial process, absent from Latin CIC c. 700. -/
theorem live2026_cceo501_judicial_option_absent_in_cic700 :
    cceo501_dismissalRecourseWindow .post2023_expeditUtIura =
      cic700_dismissalRecourseWindow .post2023_expeditUtIura ∧
    cceo501_allowsJudicialElection = true ∧
    cic700_allowsJudicialElection = false := by
  decide

/-! ## Section 2: Live Hunter 1 — Book I c. 144 §2 (*Ecclesia Supplet*) Literal Enumeration Lacuna -/

/-- Canonical act or faculty tested for supplied jurisdiction/faculty under **Book I c. 144**.

Verbatim Latin:
- **Can. 144 §1**: *"In errore communi de facto aut de iure, itemque in dubio positivo et
  probabili sive iuris sive facti, supplet Ecclesia, pro foro tam externo quam interno,
  potestatem regiminis exsecutivam."*
- **Can. 144 §2**: *"Eadem norma applicatur facultatibus de quibus in cann. 882, 883, 966,
  et 1111, § 1."*
- **Can. 1112 §1**: *"Ubi desunt sacerdotes et diaconi, potest Episcopus dioecesanus,
  praevio voto favorabili Episcoporum conferentiae et obtenta licentia Sanctae Sedis,
  delegare laicos, qui matrimoniis assistant, firmo praescripto can. 1108 § 3."* -/
inductive SuppliedActKind where
  /-- Executive power of governance (c. 144 §1). -/
  | executiveGovernanceAct
  /-- Faculty to administer Confirmation (c. 882; explicitly listed in c. 144 §2). -/
  | confirmationMinisterCan882
  /-- *Ipso iure* faculties to administer Confirmation (c. 883; explicitly listed in c. 144 §2). -/
  | confirmationIpsoIureCan883
  /-- Faculty to absolve sins in Confession (c. 966; explicitly listed in c. 144 §2). -/
  | penanceFacultyCan966
  /-- Clerical delegation to assist at marriages (c. 1111 §1; explicitly listed in c. 144 §2). -/
  | clericMarriageDelegationCan1111
  /-- **Lay delegation** to assist at marriages where priests/deacons are lacking
  (**Book IV c. 1112 §1** — **OMITTED** from the literal canon list of Book I c. 144 §2!). -/
  | layMarriageDelegationCan1112
  /-- Judicial power of governance (intentionally excluded from c. 144 §1 executive supply). -/
  | judicialPowerAct
  deriving DecidableEq, Repr, BEq

/-- Complete enumeration of all 7 act kinds swept by Hunter 1. -/
def allSuppliedActKinds : List SuppliedActKind :=
  [ .executiveGovernanceAct
  , .confirmationMinisterCan882
  , .confirmationIpsoIureCan883
  , .penanceFacultyCan966
  , .clericMarriageDelegationCan1111
  , .layMarriageDelegationCan1112
  , .judicialPowerAct ]

/-- Trigger condition for *Ecclesia supplet* under **c. 144 §1**. -/
inductive SupplyTrigger where
  | commonErrorOfFact
  | commonErrorOfLaw
  | positiveProbableDoubtOfLaw
  | positiveProbableDoubtOfFact
  | noErrorOrDoubt
  deriving DecidableEq, Repr, BEq

/-- Complete enumeration of all 5 trigger conditions swept by Hunter 1. -/
def allSupplyTriggers : List SupplyTrigger :=
  [ .commonErrorOfFact
  , .commonErrorOfLaw
  , .positiveProbableDoubtOfLaw
  , .positiveProbableDoubtOfFact
  , .noErrorOrDoubt ]

/-- True iff `t` satisfies the c. 144 §1 triggering condition (common error or positive and
probable doubt of law or fact). -/
def SupplyTrigger.isValidTrigger : SupplyTrigger → Bool
  | .noErrorOrDoubt => false
  | _ => true

/-- Independent atomic rule — **Book I c. 144 §1**: supplies **executive power of governance**
only (never judicial power, and never non-governance sacramental faculties on its own). -/
def c144_1_suppliesExecutivePower (act : SuppliedActKind) (trig : SupplyTrigger) : Bool :=
  trig.isValidTrigger && decide (act = .executiveGovernanceAct)

/-- Independent atomic rule — **Book I c. 144 §2 (literal text)**: extends c. 144 §1 supply
ONLY to the four expressly enumerated canons: **cc. 882, 883, 966, and 1111 §1**.
Because **c. 1112** is absent from the literal list, `layMarriageDelegationCan1112` returns
`false` under strict literal interpretation! -/
def c144_2_literalSuppliesFaculty (act : SuppliedActKind) (trig : SupplyTrigger) : Bool :=
  trig.isValidTrigger &&
  match act with
  | .confirmationMinisterCan882 => true
  | .confirmationIpsoIureCan883 => true
  | .penanceFacultyCan966 => true
  | .clericMarriageDelegationCan1111 => true
  | .layMarriageDelegationCan1112 => false
  | .executiveGovernanceAct => false
  | .judicialPowerAct => false

/-- Combined literal Book I c. 144 §§1–2 supply check. -/
def c144_literalSupplies (act : SuppliedActKind) (trig : SupplyTrigger) : Bool :=
  c144_1_suppliesExecutivePower act trig || c144_2_literalSuppliesFaculty act trig

/-- Functional classification: returns `true` iff `act` is a delegated sacramental or
marriage-witnessing faculty whose defect directly imperils sacramental/marital validity
for the faithful (cc. 882, 883, 966, 1111 §1, **and** c. 1112 §1). -/
def isDelegatedSacramentalOrMarriageFaculty : SuppliedActKind → Bool
  | .confirmationMinisterCan882 => true
  | .confirmationIpsoIureCan883 => true
  | .penanceFacultyCan966 => true
  | .clericMarriageDelegationCan1111 => true
  | .layMarriageDelegationCan1112 => true
  | .executiveGovernanceAct => false
  | .judicialPowerAct => false

/-- Witness of a statutory enumeration lacuna in Book I c. 144 §2. -/
structure Can144LacunaWitness where
  act : SuppliedActKind
  trigger : SupplyTrigger
  deriving DecidableEq, Repr, BEq

/-- **Exhaustive Hunter 1 (`7 × 5 = 35` states)**: Searches every `(SuppliedActKind ×
SupplyTrigger)` pair for a delegated sacramental/marriage faculty exercised under a valid
c. 144 trigger that falls OUTSIDE the literal enumeration of c. 144 §§1–2. -/
def huntCan144Lacunae : List Can144LacunaWitness :=
  (allSuppliedActKinds.flatMap fun act =>
    allSupplyTriggers.map fun trig => (act, trig)).filterMap fun (act, trig) =>
    if isDelegatedSacramentalOrMarriageFaculty act && trig.isValidTrigger &&
       !c144_literalSupplies act trig then
      some ⟨act, trig⟩
    else
      none

/-- **Live 2026 Hunter 1 Finding (Book I c. 144 §2 × Book IV c. 1112 Lacuna)**:
Exhaustive search over all 35 `(SuppliedActKind × SupplyTrigger)` states discovers
exactly **4 concrete lacuna witnesses** — all four c. 144 triggers on a layperson
delegated under **c. 1112 §1** to assist at marriage! -/
theorem hunter1_discovers_can1112_lay_delegation_lacuna :
    huntCan144Lacunae =
      [ ⟨.layMarriageDelegationCan1112, .commonErrorOfFact⟩
      , ⟨.layMarriageDelegationCan1112, .commonErrorOfLaw⟩
      , ⟨.layMarriageDelegationCan1112, .positiveProbableDoubtOfLaw⟩
      , ⟨.layMarriageDelegationCan1112, .positiveProbableDoubtOfFact⟩ ] := by
  decide

/-- **Live 2026 Asymmetry (Cleric c. 1111 §1 vs. Lay c. 1112 §1 under Common Error)**:
Under identical common error of fact, a priest/deacon lacking valid delegation under
c. 1111 §1 IS supplied by literal c. 144 §2, whereas a lay witness lacking valid delegation
under c. 1112 §1 falls into an explicit statutory omission (*lacuna*). -/
theorem hunter1_cleric_supplied_while_lay_witness_omitted :
    c144_literalSupplies .clericMarriageDelegationCan1111 .commonErrorOfFact = true ∧
    c144_literalSupplies .layMarriageDelegationCan1112 .commonErrorOfFact = false := by
  decide

/-- **Intentional Exclusion Invariant**: Judicial power is NEVER supplied by c. 144 §§1–2
under any trigger (and is never misflagged as a c. 144 §2 lacuna). -/
theorem hunter1_judicial_power_never_supplied (trig : SupplyTrigger) :
    c144_literalSupplies .judicialPowerAct trig = false := by
  cases trig <;> rfl

/-! ## Section 3: Live Hunter 2 — *Sede Vacante* (cc. 427–428) × *Processus Brevior* (cc. 1683–1687) Competence Deadlock -/

/-- Episcopal see governance state in the Book II multi-step state machine (cc. 409–430).

Verbatim Latin:
- **Can. 427 §1**: *"Administrator dioecesanus obligationibus tenetur et potestate gaudet
  Episcopi dioecesani, exclusis iis quae natura sua vel ipsius iuris vi ei refragantur."*
- **Can. 428 §1**: *"Sede vacante, nihil innovetur."*
- **Can. 1683** (*Mitis Iudex Dominus Iesus*, 2015): *"Ipsi Episcopo dioecesano competit
  iudicare causas de matrimonii nullitate processu breviore..."*
- **Can. 1687 §1**: *"Actis receptis, Episcopus dioecesanus, collatis consiliis cum
  instructore et assessore... si moralem certitudinem de matrimonii nullitate adipiscitur,
  sententiam ferat. Secus causam ad ordinarium tramitem remittat."* -/
inductive SeeStatus where
  | occupied
  | impeded
  | vacantUnder1Yr
  | vacantOver1Yr
  deriving DecidableEq, Repr, BEq

def allSeeStatuses : List SeeStatus :=
  [.occupied, .impeded, .vacantUnder1Yr, .vacantOver1Yr]

/-- State-machine transitions governing episcopal see status (cc. 412, 416, 421, 272). -/
inductive GovernanceEvent where
  | bishopBecomesImpeded
  | bishopDiesOrResigns
  | oneYearVacancyElapses
  | newBishopTakesPossession
  deriving DecidableEq, Repr, BEq

/-- Multi-step transition function for diocesan see governance. -/
def stepSeeStatus (s : SeeStatus) (ev : GovernanceEvent) : SeeStatus :=
  match s, ev with
  | _, .newBishopTakesPossession => .occupied
  | .occupied, .bishopBecomesImpeded => .impeded
  | .occupied, .bishopDiesOrResigns => .vacantUnder1Yr
  | .impeded, .bishopDiesOrResigns => .vacantUnder1Yr
  | .vacantUnder1Yr, .oneYearVacancyElapses => .vacantOver1Yr
  | s, _ => s

/-- Execute a finite sequence of governance events from an initial `SeeStatus`. -/
def runGovernanceTrace (init : SeeStatus) (events : List GovernanceEvent) : SeeStatus :=
  events.foldl stepSeeStatus init

/-- Local diocesan authority exercising interim or ordinary governance. -/
inductive LocalDiocesanAuthority where
  /-- Residential Diocesan Bishop (or Coadjutor who immediately succeeded per c. 409 §1). -/
  | diocesanBishop
  /-- Coadjutor Bishop governing an impeded see (c. 413 §1). -/
  | coadjutorBishop
  /-- Apostolic Administrator who is a consecrated Bishop appointed by the Holy See (c. 381 §2). -/
  | apostolicAdministratorBishop
  /-- Diocesan Administrator elected by College of Consultors (presbyter, cc. 421, 425 §1). -/
  | diocesanAdministrator
  /-- Judicial Vicar (continues in office during vacancy per c. 1420 §5, cannot pronounce
  c. 1687 §1 sentence). -/
  | judicialVicar
  deriving DecidableEq, Repr, BEq

/-- Determines the highest active local governance authority given `see`, whether a
Coadjutor Bishop exists (cc. 409 §1, 413 §1), and whether the Holy See appointed an
episcopal Apostolic Administrator. -/
def activeLocalGovernor (see : SeeStatus) (hasCoadjutor hasEpiscopalApostolicAdmin : Bool) :
    LocalDiocesanAuthority :=
  match see with
  | .occupied => .diocesanBishop
  | .impeded =>
    if hasCoadjutor then .coadjutorBishop
    else if hasEpiscopalApostolicAdmin then .apostolicAdministratorBishop
    else .diocesanAdministrator
  | .vacantUnder1Yr | .vacantOver1Yr =>
    if hasCoadjutor then .diocesanBishop
    else if hasEpiscopalApostolicAdmin then .apostolicAdministratorBishop
    else .diocesanAdministrator

/-- Independent atomic rule — **Book II c. 427 §1**: Diocesan Administrator (and bishops
governing the diocese) possesses the ordinary executive power of a Diocesan Bishop. -/
def c427_1_hasExecutivePower : LocalDiocesanAuthority → Bool
  | .diocesanBishop => true
  | .coadjutorBishop => true
  | .apostolicAdministratorBishop => true
  | .diocesanAdministrator => true
  | .judicialVicar => false

/-- Independent atomic rule — **Book II c. 428 §1 (*Sede vacante nihil innovetur*)**:
Nothing may be innovated while the see is vacant (core invariant!). -/
def c428_1_permitsInnovation : SeeStatus → Bool
  | .occupied => true
  | .impeded => false
  | .vacantUnder1Yr => false
  | .vacantOver1Yr => false

/-- Independent atomic rule — **Book VII c. 1683 (2015 *Mitis Iudex*)**: Admissibility
prerequisites for a marriage nullity petition in *processus brevior*. -/
def c1683_petitionEligible (jointOrConsented manifestNullity : Bool) : Bool :=
  jointOrConsented && manifestNullity

/-- Independent atomic rule — **Book VII cc. 1683, 1687 §1 (2015 *Mitis Iudex*)**:
Personal competence to pronounce an affirmative *processus brevior* sentence belongs solely
to the **Diocesan Bishop** (or an equivalent bishop governing the see under cc. 381 §2 / 413);
a presbyter **Diocesan Administrator** (and the Judicial Vicar) is strictly excluded! -/
def c1687_1_canPronounceBrieferSentence : LocalDiocesanAuthority → Bool
  | .diocesanBishop => true
  | .coadjutorBishop => true
  | .apostolicAdministratorBishop => true
  | .diocesanAdministrator => false
  | .judicialVicar => false

/-- Concrete state witness where a manifestly null joint petition hits a local
*processus brevior* competence deadlock. -/
structure BreviorDeadlockWitness where
  see : SeeStatus
  hasCoadjutor : Bool
  hasEpiscopalApostolicAdmin : Bool
  activeGovernor : LocalDiocesanAuthority
  deriving DecidableEq, Repr, BEq

/-- **Exhaustive Hunter 2 (`4 × 2 × 2 = 16` governance states on eligible c. 1683 petitions)**:
Searches all combinations of `(SeeStatus, hasCoadjutor, hasEpiscopalApostolicAdmin)` on an
eligible c. 1683 joint/manifest petition (`true, true`) for states where a functioning local
governor holds c. 427 §1 executive power, YET NO local authority can pronounce a c. 1687 §1
*processus brevior* sentence. -/
def huntProcessusBreviorDeadlocks : List BreviorDeadlockWitness :=
  let bools := [false, true]
  (allSeeStatuses.flatMap fun see =>
    bools.flatMap fun coad =>
      bools.map fun apAdm => (see, coad, apAdm)).filterMap fun (see, coad, apAdm) =>
    let gov := activeLocalGovernor see coad apAdm
    if c1683_petitionEligible true true && c427_1_hasExecutivePower gov &&
       !c1687_1_canPronounceBrieferSentence gov then
      some ⟨see, coad, apAdm, gov⟩
    else
      none

/-- **Live 2026 Hunter 2 Finding (*Sede Vacante* × *Processus Brevior* Competence Deadlock)**:
Exhaustive search automatically discovers **3 concrete local deadlock states** (`impeded`,
`vacantUnder1Yr`, `vacantOver1Yr` when neither Coadjutor Bishop nor episcopal Apostolic
Administrator is appointed) where a Diocesan Administrator governs under c. 427 §1 yet NO
local diocesan authority can pronounce an affirmative *processus brevior* sentence under
cc. 1683, 1687 §1! -/
theorem hunter2_discovers_sede_vacante_brevior_deadlock :
    huntProcessusBreviorDeadlocks =
      [ ⟨.impeded, false, false, .diocesanAdministrator⟩
      , ⟨.vacantUnder1Yr, false, false, .diocesanAdministrator⟩
      , ⟨.vacantOver1Yr, false, false, .diocesanAdministrator⟩ ] := by
  decide

/-- **Multi-Step Reachability Proof (Hunter 2)**: Starting from an occupied see, the real-world
transition trace `[bishopDiesOrResigns, oneYearVacancyElapses]` reaches a prolonged vacant
see (`vacantOver1Yr`) in which a Diocesan Administrator holds c. 427 §1 executive power yet
is blocked from pronouncing a c. 1687 §1 *processus brevior* sentence. -/
theorem hunter2_reachable_prolonged_vacancy_deadlock :
    let finalSee := runGovernanceTrace .occupied [.bishopDiesOrResigns, .oneYearVacancyElapses]
    let gov := activeLocalGovernor finalSee false false
    finalSee = .vacantOver1Yr ∧
    c427_1_hasExecutivePower gov = true ∧
    c1687_1_canPronounceBrieferSentence gov = false ∧
    c428_1_permitsInnovation finalSee = false := by
  decide

/-- **Book II c. 409 §1 Positive Safeguard**: Having a Coadjutor Bishop prevents the
*sede vacante* *processus brevior* deadlock because the Coadjutor immediately succeeds as
Diocesan Bishop upon vacancy. -/
theorem hunter2_coadjutor_prevents_deadlock (see : SeeStatus) (apAdm : Bool) :
    c1687_1_canPronounceBrieferSentence (activeLocalGovernor see true apAdm) = true := by
  cases see <;> rfl

/-! ## Section 4: Live Hunter 3 — Cross-Book Canonical Age-Threshold Sweep (`age ∈ 0..25`) -/

/-- Independent atomic per-canon age rules across Books I, IV, VI, and VII.

Verbatim Latin snippets:
- **Can. 97 §1–§2**: *"Persona quae duodevicesimum aetatis annum explevit, maior est; infra
  hanc aetatem, minor. Minor, ante plenum septennium, dicitur infans..."*
- **Can. 1083 §1**: *"Vir ante decimum sextum aetatis annum completum, mulier ante decimum
  quartum item completum, matrimonium validum inire non possunt."*
- **Can. 1252**: *"Lege abstinentiae tenentur qui decimum quartum aetatis annum expleverunt;
  lege vero ieiunii adstringuntur omnes maiores usque ad inceptum sexagesimum annum."*
- **Can. 1323 n. 1°**: *"Nulli poenae est obnoxius qui, cum legem vel praeceptum violavit:
  1° decimum sextum aetatis annum nondum explevit."*
- **Can. 1324 §1 n. 4° & §3**: *"Poena... temperari debet... si delictum patratum sit:
  4° ab eo qui minoris aetatis erat, post decimum sextum annum expletum... §3. In
  adiunctis de quibus in §1, reus poena latae sententiae non tenetur."*
- **Can. 1478 §3**: *"In causis autem spiritualibus et cum spiritualibus conexis, si minores
  usum rationis assecuti sint, agere et respondere possunt sine parentum vel tutorum
  consensu, et quidem per se ipsi, si quartum decimum aetatis annum expleverint."*
- **Can. 1550 §1**: *"Ne admittantur ad testimonium ferendum minores infra decimum quartum
  aetatis annum..."* -/
def c97_hasDefaultUseOfReason (age : Nat) : Bool := decide (age ≥ 7)
def c97_isMajor (age : Nat) : Bool := decide (age ≥ 18)

def c1083_canMarryValidly (sex : Sex) (age : Nat) : Bool :=
  match sex with
  | .male => decide (age ≥ 16)
  | .female => decide (age ≥ 14)

def c1252_boundByAbstinence (age : Nat) : Bool := decide (age ≥ 14)
def c1252_boundByFasting (age : Nat) : Bool := decide (age ≥ 18 ∧ age < 60)
def c1323_1_penallyExempt (age : Nat) : Bool := decide (age < 16)
def c1324_shieldedFromLataeSententiae (age : Nat) : Bool := decide (age < 18)
def c1478_3_marriageTrialStanding (age : Nat) : Bool := decide (age ≥ 14)
def c1550_1_ordinaryWitnessCapacity (age : Nat) : Bool := decide (age ≥ 14)

/-- Complete age sweep `0..25` (26 ages × 2 sexes = 52 `(sex, age)` states). -/
def ageSweepRange : List Nat := List.range 26

/-- **Hunter 3A (Sex-Asymmetric Marriage Validity)**: Exhaustively sweeps `age ∈ 0..25` for
ages where male and female universal marriage validity under **c. 1083 §1** disagree. -/
def huntSexAsymmetricMarriageAges : List Nat :=
  ageSweepRange.filter fun age =>
    c1083_canMarryValidly .male age != c1083_canMarryValidly .female age

/-- **Hunter 3B (Marriage & Litigation Capacity vs. Complete Penal Immunity)**:
Exhaustively sweeps all 52 `(sex, age)` pairs for persons who can **validly contract
marriage (c. 1083 §1)** AND **independently litigate a marriage nullity trial without
parental consent (c. 1478 §3)** AND **testify as ordinary witnesses (c. 1550 §1)**, while
simultaneously **100% exempt from ALL Book VI canonical penalties (c. 1323 n. 1°)**! -/
def huntMarriageCapableYetPenallyImmune : List (Sex × Nat) :=
  ([Sex.male, Sex.female].flatMap fun sex =>
    ageSweepRange.map fun age => (sex, age)).filter fun (sex, age) =>
    c1083_canMarryValidly sex age &&
    c1478_3_marriageTrialStanding age &&
    c1550_1_ordinaryWitnessCapacity age &&
    c1323_1_penallyExempt age

/-- **Hunter 3C (Marriage Validity vs. *Latae Sententiae* Shield)**:
Exhaustively sweeps all 52 `(sex, age)` pairs for persons capable of valid marriage under
c. 1083 §1 yet shielded from ALL *latae sententiae* censures under c. 1323 n. 1° / c. 1324 §3. -/
def huntMarriageCapableYetLataeShielded : List (Sex × Nat) :=
  ([Sex.male, Sex.female].flatMap fun sex =>
    ageSweepRange.map fun age => (sex, age)).filter fun (sex, age) =>
    c1083_canMarryValidly sex age && c1324_shieldedFromLataeSententiae age

/-- **Live 2026 Hunter 3A Finding (c. 1083 §1 Sex Asymmetry)**: Exhaustive sweep over
`0..25` proves sex-asymmetric universal marriage validity occurs at ages **`[14, 15]`**. -/
theorem hunter3_sex_asymmetry_exact :
    huntSexAsymmetricMarriageAges = [14, 15] := by
  decide

/-- **Live 2026 Hunter 3B Finding (Book IV c. 1083 §1 × Book VII cc. 1478 §3, 1550 §1 ×
Book VI c. 1323 n. 1°)**: Exhaustive 52-state sweep proves that at ages **14–15**, a female
can validly contract marriage, stand alone in a marriage nullity trial, testify as an
ordinary witness, and is bound by abstinence (c. 1252), while remaining **completely exempt
from every Book VI penal sanction** (c. 1323 n. 1°). -/
theorem hunter3_female_14_15_marries_litigates_yet_penally_immune :
    huntMarriageCapableYetPenallyImmune = [(.female, 14), (.female, 15)] ∧
    c1252_boundByAbstinence 14 = true ∧
    c1252_boundByFasting 14 = false := by
  decide

/-- **Live 2026 Hunter 3C Finding**: Six concrete `(sex, age)` pairs (`male 16–17`,
`female 14–17`) combine universal marriage validity (c. 1083 §1) with total immunity from
*latae sententiae* penalties (c. 1324 §3). -/
theorem hunter3_marriage_capable_yet_latae_shielded_exact :
    huntMarriageCapableYetLataeShielded =
      [ (.male, 16), (.male, 17)
      , (.female, 14), (.female, 15), (.female, 16), (.female, 17) ] := by
  decide

/-! ## Section 5: Live Hunter 4 — Dispensation Power Non-Monotonicity Across cc. 1078, 1079 & 1080 -/

/-- Ecclesiastical dispensing authority across Book IV cc. 1078–1080.

Verbatim Latin:
- **Can. 1078 §2**: *"Impedimenta quorum dispensatio Sedi Apostolicae reservatur sunt:
  1° impedimentum ortum ex sacris ordinibus aut ex voto publico perpetuo castitatis in
  instituto religioso iuris pontificii; 2° impedimentum criminis de quo in can. 1090."*
- **Can. 1079 §1**: *"Urgente mortis periculo, loci Ordinarius potest tum super forma in
  matrimonii celebratione servanda, tum super omnibus et singulis impedimentis iuris
  ecclesiastici sive publicis sive occultis dispensare proprios subditos ubique commorantes
  et omnes in proprio territorio actu degentes, excepto impedimento orto ex sacro
  presbyteratus ordine."*
- **Can. 1080 §1**: *"Quoties impedimentum detegatur cum iam omnia sunt parata ad nuptias,
  nec matrimonium sine probabili gravis mali periculo differri possit usquedum a competenti
  auctoritate dispensatio obtineatur, potestate gaudent dispensandi ab omnibus impedimentis,
  iis exceptis de quibus in can. 1078, § 2, n. 1, loci Ordinarius et, dummodo casus sit
  occultus, omnes de quibus in can. 1079, §§ 2–3, servatis condicionibus ibidem praescriptis."* -/
inductive DispensationAuthority where
  | apostolicSee
  | localOrdinary
  | pastorOrDelegatedMinister
  | confessorInternalForum
  deriving DecidableEq, Repr, BEq

def allDispensationAuthorities : List DispensationAuthority :=
  [.apostolicSee, .localOrdinary, .pastorOrDelegatedMinister, .confessorInternalForum]

/-- Matrimonial impediment or canonical-form requirement subject to dispensation analysis. -/
inductive DispensationTarget where
  /-- Non-reserved merely ecclesiastical impediment (age c. 1083, disparity of cult c. 1086,
  collateral consanguinity 3rd/4th c. 1091, affinity c. 1092, public propriety c. 1093,
  legal relationship c. 1094). -/
  | ordinaryEcclesiasticalImpediment (isOccult : Bool)
  /-- **c. 1090 (*crimen*)**: papal-reserved under **c. 1078 §2 n. 2°**! -/
  | crimeCan1090 (isOccult : Bool)
  /-- **c. 1087 (diaconate)**: papal-reserved under **c. 1078 §2 n. 1°**! -/
  | diaconateCan1087 (isOccult : Bool)
  /-- **c. 1088 (public perpetual vow of chastity in pontifical-right institute)**:
  papal-reserved under **c. 1078 §2 n. 1°**! -/
  | pontificalVowCan1088 (isOccult : Bool)
  /-- **c. 1087 (presbyterate)**: papal-reserved under c. 1078 §2 n. 1° AND explicitly
  excluded even in danger of death under **c. 1079 §1**! -/
  | presbyterateCan1087
  /-- Divine/natural law impediment (impotence c. 1084, prior bond c. 1085, direct-line or
  2nd-degree collateral sibling consanguinity c. 1078 §3): NEVER dispensable! -/
  | divineLawImpediment
  /-- Canonical form of marriage (c. 1108): dispensable in danger of death (c. 1079 §§1–2),
  NOT covered by c. 1080 §1 *omnia parata*! -/
  | canonicalFormCan1108
  deriving DecidableEq, Repr, BEq

def allDispensationTargets : List DispensationTarget :=
  [ .ordinaryEcclesiasticalImpediment false
  , .ordinaryEcclesiasticalImpediment true
  , .crimeCan1090 false
  , .crimeCan1090 true
  , .diaconateCan1087 false
  , .diaconateCan1087 true
  , .pontificalVowCan1088 false
  , .pontificalVowCan1088 true
  , .presbyterateCan1087
  , .divineLawImpediment
  , .canonicalFormCan1108 ]

namespace DispensationTarget

/-- True iff the target is an ecclesiastical impediment reserved to the Apostolic See under
**c. 1078 §2** (both n. 1° and n. 2°). -/
def isReservedToApostolicSeeCan1078_2 : DispensationTarget → Bool
  | .crimeCan1090 _ => true
  | .diaconateCan1087 _ => true
  | .pontificalVowCan1088 _ => true
  | .presbyterateCan1087 => true
  | _ => false

/-- True iff the target falls specifically under **c. 1078 §2 n. 1°** (sacred orders or
public perpetual vow of chastity in a pontifical-right religious institute). -/
def isCan1078_2_n1 : DispensationTarget → Bool
  | .diaconateCan1087 _ => true
  | .pontificalVowCan1088 _ => true
  | .presbyterateCan1087 => true
  | _ => false

/-- True iff the impediment is occult (relevant to c. 1079 §3 and c. 1080 §1 subordinate
dispensation faculties). -/
def isOccult : DispensationTarget → Bool
  | .ordinaryEcclesiasticalImpediment occ => occ
  | .crimeCan1090 occ => occ
  | .diaconateCan1087 occ => occ
  | .pontificalVowCan1088 occ => occ
  | .presbyterateCan1087 => false
  | .divineLawImpediment => false
  | .canonicalFormCan1108 => false

end DispensationTarget

/-- Independent atomic rule — **Book IV c. 1078 §§1–3** (ordinary non-emergency time):
- Divine law: NEVER dispensable (c. 1078 §3, c. 85).
- Apostolic See: dispenses all ecclesiastical impediments and canonical form.
- Local Ordinary: dispenses non-reserved ecclesiastical impediments only (excludes c. 1078 §2
  n. 1° & n. 2°, and excludes general non-mixed canonical form).
- Pastors & confessors: no ordinary general impediment dispensation power under c. 1078. -/
def c1078_ordinaryCanDispense (auth : DispensationAuthority) (t : DispensationTarget) : Bool :=
  match t with
  | .divineLawImpediment => false
  | .ordinaryEcclesiasticalImpediment _ =>
    match auth with
    | .apostolicSee | .localOrdinary => true
    | .pastorOrDelegatedMinister | .confessorInternalForum => false
  | .crimeCan1090 _ | .diaconateCan1087 _ | .pontificalVowCan1088 _
  | .presbyterateCan1087 | .canonicalFormCan1108 =>
    decide (auth = .apostolicSee)

/-- Independent atomic rule — **Book IV c. 1079 §§1–3** (urgent danger of death):
- Divine law: NEVER dispensable.
- Presbyterate (c. 1079 §1): reserved strictly to the Apostolic See even in danger of death!
- Local Ordinary (§1): dispenses canonical form AND all other ecclesiastical impediments
  (public OR occult — INCLUDING diaconate, pontifical vow, and crime!).
- Pastor / delegated minister (§2, when Local Ordinary cannot be reached): same scope as §1.
- Confessor in internal forum (§3, when Local Ordinary cannot be reached): **occult**
  ecclesiastical impediments only (except presbyterate; cannot dispense canonical form). -/
def c1079_dangerOfDeathCanDispense (auth : DispensationAuthority)
    (ordinaryReachable : Bool) (t : DispensationTarget) : Bool :=
  match t with
  | .divineLawImpediment => false
  | .presbyterateCan1087 => decide (auth = .apostolicSee)
  | .canonicalFormCan1108 =>
    match auth with
    | .apostolicSee | .localOrdinary => true
    | .pastorOrDelegatedMinister => !ordinaryReachable
    | .confessorInternalForum => false
  | _ =>
    match auth with
    | .apostolicSee | .localOrdinary => true
    | .pastorOrDelegatedMinister => !ordinaryReachable
    | .confessorInternalForum => !ordinaryReachable && t.isOccult

/-- Independent atomic rule — **Book IV c. 1080 §1** (*omnia parata*):
- Excludes **ONLY `can. 1078, § 2, n. 1`** (sacred orders — including diaconate &
  presbyterate — and pontifical perpetual vow of chastity), plus divine law and canonical
  form (c. 1080 §1 covers diriment impediments only, NOT canonical form!).
- **Does NOT exclude `can. 1078, § 2, n. 2` (*crimen*, c. 1090)!**
- Local Ordinary: dispenses ALL non-n.1 ecclesiastical impediments (public OR occult —
  INCLUDING **public *crimen***!).
- Pastor / delegated minister / confessor (when Local Ordinary cannot be reached, per
  *"dummodo casus sit occultus, omnes de quibus in can. 1079, §§ 2–3"*): **occult** non-n.1
  impediments only (INCLUDING occult *crimen*, EXCLUDING diaconate & pontifical vow!). -/
def c1080_omniaParataCanDispense (auth : DispensationAuthority)
    (ordinaryReachable : Bool) (t : DispensationTarget) : Bool :=
  match t with
  | .divineLawImpediment => false
  | .canonicalFormCan1108 => decide (auth = .apostolicSee)
  | _ =>
    match auth with
    | .apostolicSee => true
    | .localOrdinary => !t.isCan1078_2_n1
    | .pastorOrDelegatedMinister | .confessorInternalForum =>
      !ordinaryReachable && t.isOccult && !t.isCan1078_2_n1

/-- Witness of a dispensation non-monotonicity / asymmetry between two c. 1078 §2
papal-reserved impediments in *omnia parata* (c. 1080 §1) vs. danger of death (c. 1079 §1). -/
structure DispensationInversionWitness where
  authority : DispensationAuthority
  dispensableInOmniaParata : DispensationTarget
  blockedInOmniaParata : DispensationTarget
  deriving DecidableEq, Repr, BEq

/-- **Exhaustive Hunter 4**: Searches all `(Authority × Target1 × Target2)` where:
1. Both `Target1` and `Target2` are papal-reserved under c. 1078 §2 (`ordinaryCanDispense = false`),
2. BOTH `Target1` and `Target2` ARE dispensable by `Authority` in danger of death (c. 1079),
3. YET in *omnia parata* (c. 1080 §1), `Authority` CAN dispense `Target1` while CANNOT
   dispense `Target2`! -/
def huntOmniaParataReservedInversions : List DispensationInversionWitness :=
  (allDispensationAuthorities.flatMap fun auth =>
    allDispensationTargets.flatMap fun t1 =>
      allDispensationTargets.map fun t2 => (auth, t1, t2)).filterMap fun (auth, t1, t2) =>
    if t1.isReservedToApostolicSeeCan1078_2 && t2.isReservedToApostolicSeeCan1078_2 &&
       !c1078_ordinaryCanDispense auth t1 && !c1078_ordinaryCanDispense auth t2 &&
       c1079_dangerOfDeathCanDispense auth false t1 &&
       c1079_dangerOfDeathCanDispense auth false t2 &&
       c1080_omniaParataCanDispense auth false t1 &&
       !c1080_omniaParataCanDispense auth false t2 then
      some ⟨auth, t1, t2⟩
    else
      none

/-- **Live 2026 Hunter 4 Finding (c. 1078 × c. 1079 × c. 1080 Dispensation Inversion)**:
Exhaustive search automatically discovers **15 concrete inversion witnesses**:
- **8** for `localOrdinary` (public/occult *crimen* c. 1090 vs. public/occult diaconate
  c. 1087 & pontifical vow c. 1088),
- **5** for `pastorOrDelegatedMinister` (occult *crimen* vs. public *crimen* and
  public/occult diaconate & pontifical vow, since c. 1079 §2 covers public cases in danger
  of death while c. 1080 §1 restricts pastors to occult cases!), and
- **2** for `confessorInternalForum` (occult *crimen* vs. occult diaconate & pontifical vow).
Specifically, in *omnia parata* (c. 1080 §1), a Local Ordinary CAN dispense **public
*crimen* (conjugicide, c. 1090)** yet CANNOT dispense **diaconate (c. 1087)** or
**pontifical vow (c. 1088)**, even though in danger of death (c. 1079 §1) the Local Ordinary
can dispense all three! -/
theorem hunter4_discovers_omnia_parata_crimen_inversion :
    huntOmniaParataReservedInversions.length = 15 ∧
    ⟨.localOrdinary, .crimeCan1090 false, .diaconateCan1087 false⟩ ∈
      huntOmniaParataReservedInversions ∧
    ⟨.localOrdinary, .crimeCan1090 false, .pontificalVowCan1088 false⟩ ∈
      huntOmniaParataReservedInversions := by
  refine ⟨rfl, ?_, ?_⟩
  · rw [huntOmniaParataReservedInversions, List.mem_filterMap]
    refine ⟨(.localOrdinary, .crimeCan1090 false, .diaconateCan1087 false), ?_, rfl⟩
    simp only [List.mem_flatMap, List.mem_map]
    exact ⟨.localOrdinary, by simp [allDispensationAuthorities],
      .crimeCan1090 false, by simp [allDispensationTargets],
      .diaconateCan1087 false, by simp [allDispensationTargets], rfl⟩
  · rw [huntOmniaParataReservedInversions, List.mem_filterMap]
    refine ⟨(.localOrdinary, .crimeCan1090 false, .pontificalVowCan1088 false), ?_, rfl⟩
    simp only [List.mem_flatMap, List.mem_map]
    exact ⟨.localOrdinary, by simp [allDispensationAuthorities],
      .crimeCan1090 false, by simp [allDispensationTargets],
      .pontificalVowCan1088 false, by simp [allDispensationTargets], rfl⟩

/-- **Live 2026 Hunter 4B Finding (Canonical Form & Public/Occult Splits in c. 1080 §1)**:
In *omnia parata*, a Local Ordinary dispenses public *crimen* (c. 1090) but CANNOT dispense
canonical form (unlike danger of death c. 1079 §1), while a pastor cannot dispense public
*crimen* in *omnia parata* (only occult *crimen*) even when the Ordinary is unreachable. -/
theorem hunter4_omnia_parata_form_and_public_splits :
    c1079_dangerOfDeathCanDispense .localOrdinary false .canonicalFormCan1108 = true ∧
    c1080_omniaParataCanDispense .localOrdinary false .canonicalFormCan1108 = false ∧
    c1080_omniaParataCanDispense .localOrdinary false (.crimeCan1090 false) = true ∧
    c1080_omniaParataCanDispense .pastorOrDelegatedMinister false (.crimeCan1090 false) = false ∧
    c1080_omniaParataCanDispense .pastorOrDelegatedMinister false (.crimeCan1090 true) = true := by
  decide

/-- **Core Dispensation Invariants (cc. 1078 §3, 1079 §1)**: Divine law is NEVER dispensable
by any authority in any context, and the sacred order of presbyterate is NEVER dispensable
by any authority below the Apostolic See in any context (ordinary, *omnia parata*, or danger
of death). -/
theorem hunter4_divine_law_and_presbyterate_invariants
    (auth : DispensationAuthority) (reach : Bool) :
    c1078_ordinaryCanDispense auth .divineLawImpediment = false ∧
    c1079_dangerOfDeathCanDispense auth reach .divineLawImpediment = false ∧
    c1080_omniaParataCanDispense auth reach .divineLawImpediment = false ∧
    (auth ≠ .apostolicSee →
      c1078_ordinaryCanDispense auth .presbyterateCan1087 = false ∧
      c1079_dangerOfDeathCanDispense auth reach .presbyterateCan1087 = false ∧
      c1080_omniaParataCanDispense auth reach .presbyterateCan1087 = false) := by
  cases auth <;> cases reach <;> decide

/-! ## Section 6: Verified Legislative Patch Engine (`LacunaPatchSet`) — Zero-Defect + Zero-Regression Proofs -/

/-- Candidate legislative patches addressing each live 2026 lacuna, competence bottleneck,
threshold asymmetry, and dispensation inversion discovered by Hunters 1–4 and Section 1. -/
structure LacunaPatchSet where
  /-- **Patch 1 (CIC c. 144 §2)**: Explicitly add `c. 1112 §1` (delegated lay marriage witness)
  to the canon list of c. 144 §2 (*"cann. 882, 883, 966, 1111 §1, et 1112 §1"*). -/
  addCan1112ToCan144_2 : Bool
  /-- **Patch 2 (CIC cc. 1683, 1687 §1)**: During *sede vacante* or *sede impedita* lacking
  a Coadjutor Bishop or episcopal Apostolic Administrator, grant competence to the
  **Metropolitan** (or designated neighboring Diocesan Bishop) to judge *processus brevior*,
  preserving c. 428 §1 *nihil innovetur* and keeping non-episcopal Diocesan Administrators
  excluded from personal episcopal judgment. -/
  addMetropolitanSedeVacanteBrevior : Bool
  /-- **Patch 3 (CIC c. 1083 §1)**: Equalize universal minimum age for valid marriage to
  completion of the **16th year** for both male and female (eliminating both the 14–15 sex
  asymmetry and the 14–15 marriage-valid-yet-penally-immune anomaly). -/
  equalizeMarriageAgeToSixteen : Bool
  /-- **Patch 4 (CIC c. 1737 §2)**: Align general hierarchical recourse against severe
  administrative decrees from **15 useful days** to **30 useful days**, matching 2023
  *Expedit ut iura* (CIC c. 700 & CCEO c. 501 §2). -/
  alignGeneralRecourseToThirtyDays : Bool
  /-- **Patch 5 (CIC c. 1080 §1)**: Exclude all of `c. 1078 §2` (both n. 1° and n. 2°
  *crimen*) uniformly from *omnia parata* local dispensation, eliminating the inversion where
  public conjugicide is locally dispensable in *omnia parata* while diaconate and pontifical
  vows are not (while keeping danger-of-death c. 1079 §1 intact for *salus animarum*). -/
  alignOmniaParataExclusionsToAllCan1078_2 : Bool
  deriving DecidableEq, Repr, BEq

/-- Baseline unpatched 2026 universal law (`all false`). -/
def unpatched2026 : LacunaPatchSet := ⟨false, false, false, false, false⟩

/-- Complete verified 5-patch legislative package (`all true`). -/
def fullPatchSet : LacunaPatchSet := ⟨true, true, true, true, true⟩

/-! ### Patched Atomic Evaluators & Hunters -/

/-- Patched Book I c. 144 §§1–2 evaluator. -/
def c144_patchedSupplies (ps : LacunaPatchSet) (act : SuppliedActKind)
    (trig : SupplyTrigger) : Bool :=
  c144_literalSupplies act trig ||
  (ps.addCan1112ToCan144_2 && trig.isValidTrigger && decide (act = .layMarriageDelegationCan1112))

/-- Patched Hunter 1 (c. 144 §2 lacuna hunt). -/
def huntCan144LacunaePatched (ps : LacunaPatchSet) : List Can144LacunaWitness :=
  (allSuppliedActKinds.flatMap fun act =>
    allSupplyTriggers.map fun trig => (act, trig)).filterMap fun (act, trig) =>
    if isDelegatedSacramentalOrMarriageFaculty act && trig.isValidTrigger &&
       !c144_patchedSupplies ps act trig then
      some ⟨act, trig⟩
    else
      none

/-- Patched *processus brevior* competence check (Patch 2 delegates to the Metropolitan
during vacancy/impediment without granting episcopal judicial power to the Diocesan
Administrator!). -/
def canAdjudicateBreviorPatched (ps : LacunaPatchSet) (see : SeeStatus)
    (hasCoadjutor hasEpiscopalApostolicAdmin : Bool) : Bool :=
  let gov := activeLocalGovernor see hasCoadjutor hasEpiscopalApostolicAdmin
  c1687_1_canPronounceBrieferSentence gov ||
  (ps.addMetropolitanSedeVacanteBrevior && decide (see ≠ .occupied))

/-- Patched Hunter 2 (*sede vacante* × *processus brevior* deadlock hunt). -/
def huntProcessusBreviorDeadlocksPatched (ps : LacunaPatchSet) : List BreviorDeadlockWitness :=
  let bools := [false, true]
  (allSeeStatuses.flatMap fun see =>
    bools.flatMap fun coad =>
      bools.map fun apAdm => (see, coad, apAdm)).filterMap fun (see, coad, apAdm) =>
    let gov := activeLocalGovernor see coad apAdm
    if c1683_petitionEligible true true && c427_1_hasExecutivePower gov &&
       !canAdjudicateBreviorPatched ps see coad apAdm then
      some ⟨see, coad, apAdm, gov⟩
    else
      none

/-- Patched Book IV c. 1083 §1 marriage age rule. -/
def c1083_patchedCanMarryValidly (ps : LacunaPatchSet) (sex : Sex) (age : Nat) : Bool :=
  if ps.equalizeMarriageAgeToSixteen then
    decide (age ≥ 16)
  else
    c1083_canMarryValidly sex age

/-- Patched Hunter 3A (sex-asymmetric marriage ages). -/
def huntSexAsymmetricMarriageAgesPatched (ps : LacunaPatchSet) : List Nat :=
  ageSweepRange.filter fun age =>
    c1083_patchedCanMarryValidly ps .male age != c1083_patchedCanMarryValidly ps .female age

/-- Patched Hunter 3B (marriage-capable & trial-capable yet penally immune under c. 1323 n. 1°). -/
def huntMarriageCapableYetPenallyImmunePatched (ps : LacunaPatchSet) : List (Sex × Nat) :=
  ([Sex.male, Sex.female].flatMap fun sex =>
    ageSweepRange.map fun age => (sex, age)).filter fun (sex, age) =>
    c1083_patchedCanMarryValidly ps sex age &&
    c1478_3_marriageTrialStanding age &&
    c1550_1_ordinaryWitnessCapacity age &&
    c1323_1_penallyExempt age

/-- Patched CIC c. 1737 §2 recourse window. -/
def cic1737_patchedWindow (ps : LacunaPatchSet) (snap : RecourseSnapshot) : Nat :=
  if ps.alignGeneralRecourseToThirtyDays then 30 else cic1737_generalRecourseWindow snap

/-- Patched Section 1 live 2026 dismissal-vs-general recourse asymmetry hunter. -/
def huntDismissalVsGeneralRecourseAsymmetryPatched (ps : LacunaPatchSet)
    (snap : RecourseSnapshot) : List RecourseDayWitness :=
  (recourseSweepDays.map fun day =>
    { day := day
      cic700Open := decide (day ≤ cic700_dismissalRecourseWindow snap)
      cceo501Open := decide (day ≤ cceo501_dismissalRecourseWindow snap)
      cic1737Open := decide (day ≤ cic1737_patchedWindow ps snap) }).filter fun w =>
    w.cic700Open && !w.cic1737Open

/-- Patched Book IV c. 1080 §1 *omnia parata* dispensation rule. -/
def c1080_patchedCanDispense (ps : LacunaPatchSet) (auth : DispensationAuthority)
    (ordinaryReachable : Bool) (t : DispensationTarget) : Bool :=
  if ps.alignOmniaParataExclusionsToAllCan1078_2 then
    match t with
    | .divineLawImpediment => false
    | .canonicalFormCan1108 => decide (auth = .apostolicSee)
    | _ =>
      match auth with
      | .apostolicSee => true
      | .localOrdinary => !t.isReservedToApostolicSeeCan1078_2
      | .pastorOrDelegatedMinister | .confessorInternalForum =>
        !ordinaryReachable && t.isOccult && !t.isReservedToApostolicSeeCan1078_2
  else
    c1080_omniaParataCanDispense auth ordinaryReachable t

/-- Patched Hunter 4 (*omnia parata* reserved-impediment inversion hunt). -/
def huntOmniaParataReservedInversionsPatched (ps : LacunaPatchSet) :
    List DispensationInversionWitness :=
  (allDispensationAuthorities.flatMap fun auth =>
    allDispensationTargets.flatMap fun t1 =>
      allDispensationTargets.map fun t2 => (auth, t1, t2)).filterMap fun (auth, t1, t2) =>
    if t1.isReservedToApostolicSeeCan1078_2 && t2.isReservedToApostolicSeeCan1078_2 &&
       !c1078_ordinaryCanDispense auth t1 && !c1078_ordinaryCanDispense auth t2 &&
       c1079_dangerOfDeathCanDispense auth false t1 &&
       c1079_dangerOfDeathCanDispense auth false t2 &&
       c1080_patchedCanDispense ps auth false t1 &&
       !c1080_patchedCanDispense ps auth false t2 then
      some ⟨auth, t1, t2⟩
    else
      none

/-! ### Verified Patch Effectiveness & Zero-Regression Theorems -/

/-- **Baseline Parity**: Under `unpatched2026`, all patched hunters match the live 2026
unpatched hunters verbatim. -/
theorem unpatched2026_matches_live_hunters :
    huntCan144LacunaePatched unpatched2026 = huntCan144Lacunae ∧
    huntProcessusBreviorDeadlocksPatched unpatched2026 = huntProcessusBreviorDeadlocks ∧
    huntSexAsymmetricMarriageAgesPatched unpatched2026 = huntSexAsymmetricMarriageAges ∧
    huntMarriageCapableYetPenallyImmunePatched unpatched2026 = huntMarriageCapableYetPenallyImmune ∧
    huntDismissalVsGeneralRecourseAsymmetryPatched unpatched2026 .post2023_expeditUtIura =
      huntDismissalVsGeneralRecourseAsymmetry .post2023_expeditUtIura ∧
    huntOmniaParataReservedInversionsPatched unpatched2026 =
      huntOmniaParataReservedInversions := by
  refine ⟨rfl, rfl, rfl, rfl, rfl, rfl⟩

/-- **Patch 1 Proof (c. 144 §2 + c. 1112) & Zero Regressions**:
Adding c. 1112 to c. 144 §2 clears ALL 4 lay-delegation lacuna witnesses (`= []`), while:
- Judicial power STILL cannot be supplied under any trigger (c. 144 §1 invariant), and
- All previously supplied acts (c. 144 §1 executive power, cc. 882, 883, 966, 1111 §1)
  remain supplied identically. -/
theorem patch1_clears_can144_lacuna_zero_regressions
    (ps : LacunaPatchSet) (hp : ps.addCan1112ToCan144_2 = true) :
    huntCan144LacunaePatched ps = [] ∧
    (∀ trig : SupplyTrigger, c144_patchedSupplies ps .judicialPowerAct trig = false) ∧
    (∀ act : SuppliedActKind, ∀ trig : SupplyTrigger,
      c144_literalSupplies act trig = true → c144_patchedSupplies ps act trig = true) := by
  refine ⟨?_, ?_, ?_⟩
  · simp only [huntCan144LacunaePatched, c144_patchedSupplies, hp]; decide
  · intro trig; cases trig <;> simp [c144_patchedSupplies, c144_literalSupplies,
      c144_1_suppliesExecutivePower, c144_2_literalSuppliesFaculty, SupplyTrigger.isValidTrigger]
  · intro act trig hlit
    simp [c144_patchedSupplies, hlit]

/-- **Patch 2 Proof (*Sede Vacante* Metropolitan *Processus Brevior*) & Zero Regressions**:
Granting Metropolitan competence during vacancy/impediment eliminates ALL 3 competence
deadlocks (`= []`), while:
- **c. 428 §1 (*Sede vacante nihil innovetur*)** remains 100% intact (innovations still
  prohibited during vacant/impeded see), and
- A non-episcopal **Diocesan Administrator** STILL cannot personally pronounce a c. 1687 §1
  *processus brevior* sentence! -/
theorem patch2_clears_brevior_deadlock_zero_regressions
    (ps : LacunaPatchSet) (hp : ps.addMetropolitanSedeVacanteBrevior = true) :
    huntProcessusBreviorDeadlocksPatched ps = [] ∧
    c428_1_permitsInnovation .vacantUnder1Yr = false ∧
    c428_1_permitsInnovation .vacantOver1Yr = false ∧
    c1687_1_canPronounceBrieferSentence .diocesanAdministrator = false := by
  refine ⟨?_, rfl, rfl, rfl⟩
  simp only [huntProcessusBreviorDeadlocksPatched, canAdjudicateBreviorPatched, hp]; decide

/-- **Patch 3 Proof (c. 1083 §1 Equalized Age 16) & Zero Regressions**:
Equalizing universal minimum marriage age to 16 eliminates BOTH the sex asymmetry (`= []`)
AND the marriage-capable-yet-penally-immune anomaly (`= []`), while:
- Book VI **c. 1323 n. 1°** under-16 penal exemption remains 100% intact, and
- Universal marriage capacity for all adults/minors aged ≥ 16 of either sex is preserved. -/
theorem patch3_clears_age_asymmetries_zero_regressions
    (ps : LacunaPatchSet) (hp : ps.equalizeMarriageAgeToSixteen = true) :
    huntSexAsymmetricMarriageAgesPatched ps = [] ∧
    huntMarriageCapableYetPenallyImmunePatched ps = [] ∧
    (∀ age : Nat, age < 16 → c1323_1_penallyExempt age = true) ∧
    (∀ sex : Sex, ∀ age : Nat, age ≥ 16 → c1083_patchedCanMarryValidly ps sex age = true) := by
  refine ⟨?_, ?_, ?_, ?_⟩
  · simp only [huntSexAsymmetricMarriageAgesPatched, c1083_patchedCanMarryValidly, hp]; decide
  · simp only [huntMarriageCapableYetPenallyImmunePatched, c1083_patchedCanMarryValidly, hp]; decide
  · intro age hlt; simp [c1323_1_penallyExempt, hlt]
  · intro sex age hge; simp [c1083_patchedCanMarryValidly, hp, hge]

/-- **Patch 4 Proof (CIC c. 1737 §2 Alignment to 30 Days) & Zero Regressions**:
Aligning general hierarchical recourse to 30 days eliminates all 15 post-2023 intra-code
asymmetric days (`= []`) while leaving **c. 1732** (no recourse against decrees of the
Roman Pontiff or Ecumenical Council) 100% intact. -/
theorem patch4_clears_recourse_gap_zero_regressions
    (ps : LacunaPatchSet) (hp : ps.alignGeneralRecourseToThirtyDays = true) :
    huntDismissalVsGeneralRecourseAsymmetryPatched ps .post2023_expeditUtIura = [] ∧
    cic1732_allowsRecourseAgainstSupremeAuthority = false := by
  refine ⟨?_, rfl⟩
  simp only [huntDismissalVsGeneralRecourseAsymmetryPatched, cic1737_patchedWindow, hp]; decide

/-- Helper lemma for Patch 5: when `alignOmniaParataExclusionsToAllCan1078_2 = true`, no
authority can simultaneously be barred under c. 1078 §2 and empowered under patched c. 1080 §1
for any c. 1078 §2 reserved impediment. -/
theorem patch5_no_reserved_impediment_dispensed_in_omnia_parata
    (ps : LacunaPatchSet) (hp : ps.alignOmniaParataExclusionsToAllCan1078_2 = true)
    (auth : DispensationAuthority) (t : DispensationTarget)
    (hres : t.isReservedToApostolicSeeCan1078_2 = true)
    (hnotOrd : c1078_ordinaryCanDispense auth t = false) :
    c1080_patchedCanDispense ps auth false t = false := by
  cases t <;> cases auth <;>
    simp_all [DispensationTarget.isReservedToApostolicSeeCan1078_2,
      c1078_ordinaryCanDispense, c1080_patchedCanDispense]

/-- **Patch 5 Proof (Uniform c. 1080 §1 Exclusions) & Zero Regressions**:
Aligning c. 1080 §1 to exclude all c. 1078 §2 papal-reserved impediments eliminates all 15
*omnia parata* dispensation inversions (`= []`), while:
- Danger-of-death (**c. 1079 §1**) Local Ordinary powers remain fully preserved (dispensing
  diaconate, pontifical vow, crime, and canonical form for *salus animarum*), AND
- Presbyterate (**c. 1079 §1**) and divine law (**c. 1078 §3**) remain strictly
  non-dispensable below the Apostolic See / universally! -/
theorem patch5_clears_omnia_parata_inversion_zero_regressions
    (ps : LacunaPatchSet) (hp : ps.alignOmniaParataExclusionsToAllCan1078_2 = true) :
    huntOmniaParataReservedInversionsPatched ps = [] ∧
    (∀ auth : DispensationAuthority, ∀ reach : Bool,
      c1080_patchedCanDispense ps auth reach .divineLawImpediment = false) ∧
    (∀ auth : DispensationAuthority, ∀ reach : Bool, auth ≠ .apostolicSee →
      c1080_patchedCanDispense ps auth reach .presbyterateCan1087 = false) ∧
    c1079_dangerOfDeathCanDispense .localOrdinary false (.diaconateCan1087 false) = true ∧
    c1079_dangerOfDeathCanDispense .localOrdinary false .presbyterateCan1087 = false := by
  refine ⟨?_, ?_, ?_, rfl, rfl⟩
  · rw [huntOmniaParataReservedInversionsPatched, List.filterMap_eq_nil_iff]
    intro ⟨auth, t1, t2⟩ _
    by_cases hres : t1.isReservedToApostolicSeeCan1078_2 = true
    · by_cases hord : c1078_ordinaryCanDispense auth t1 = false
      · have hzero := patch5_no_reserved_impediment_dispensed_in_omnia_parata ps hp auth t1 hres hord
        simp [hres, hord, hzero]
      · simp [hord]
    · simp [hres]
  · intro auth reach; simp [c1080_patchedCanDispense, hp]
  · intro auth reach hne
    cases auth
    · exact absurd rfl hne
    · simp [c1080_patchedCanDispense, hp, DispensationTarget.isReservedToApostolicSeeCan1078_2]
    · simp [c1080_patchedCanDispense, hp, DispensationTarget.isReservedToApostolicSeeCan1078_2]
    · simp [c1080_patchedCanDispense, hp, DispensationTarget.isReservedToApostolicSeeCan1078_2]

/-- **Master Phase 4 End-to-End Theorem**: Applying `fullPatchSet` drives ALL 6 live 2026
hunter witness lists to `[]` simultaneously while preserving every core canonical invariant
(c. 144 §1 judicial non-supply, c. 428 §1 *nihil innovetur*, c. 1323 n. 1° under-16 penal
immunity, c. 1732 papal non-appealability, and cc. 1078 §3 / 1079 §1 divine-law and
presbyterate non-dispensability). -/
theorem full_patch_set_clears_all_live_hunters_with_zero_regressions :
    huntCan144LacunaePatched fullPatchSet = [] ∧
    huntProcessusBreviorDeadlocksPatched fullPatchSet = [] ∧
    huntSexAsymmetricMarriageAgesPatched fullPatchSet = [] ∧
    huntMarriageCapableYetPenallyImmunePatched fullPatchSet = [] ∧
    huntDismissalVsGeneralRecourseAsymmetryPatched fullPatchSet .post2023_expeditUtIura = [] ∧
    huntOmniaParataReservedInversionsPatched fullPatchSet = [] ∧
    c144_patchedSupplies fullPatchSet .judicialPowerAct .commonErrorOfFact = false ∧
    c428_1_permitsInnovation .vacantOver1Yr = false ∧
    c1323_1_penallyExempt 15 = true ∧
    cic1732_allowsRecourseAgainstSupremeAuthority = false ∧
    c1079_dangerOfDeathCanDispense .localOrdinary false .presbyterateCan1087 = false := by
  have h1 := patch1_clears_can144_lacuna_zero_regressions fullPatchSet rfl
  have h2 := patch2_clears_brevior_deadlock_zero_regressions fullPatchSet rfl
  have h3 := patch3_clears_age_asymmetries_zero_regressions fullPatchSet rfl
  have h4 := patch4_clears_recourse_gap_zero_regressions fullPatchSet rfl
  have h5 := patch5_clears_omnia_parata_inversion_zero_regressions fullPatchSet rfl
  exact ⟨h1.1, h2.1, h3.1, h3.2.1, h4.1, h5.1, h1.2.1 .commonErrorOfFact,
    h2.2.2.1, h3.2.2.1 15 (by decide), h4.2, h5.2.2.2.2⟩

end CanonLaw.LacunaHunter
