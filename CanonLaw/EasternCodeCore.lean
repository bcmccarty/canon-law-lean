import CanonLaw.Basic

/-!
# Deep CCEO 1990 Core Formalization & Z3 Comparative Replay (`CanonLaw.EasternCodeCore`)

Machine-checked formalization of the **1990 Code of Canons of the Eastern Churches**
(*Codex Canonum Ecclesiarum Orientalium*, CCEO, incorporating the 2015 Motu Proprio
*Mitis et Misericors Iesus*) juxtaposed against the **1983 Latin Code of Canon Law**
(*Codex Iuris Canonici*, CIC, incorporating the 2016 *De Concordia Inter Codices*)
across four core institutional subsystems:

1. **Unified Sacraments of Initiation & Infant Holy Communion**
   (CCEO cc. 675 §2, 694–697, 710 vs. CIC cc. 849, 882–883, 913 §§1–2):
   Baptism + Chrismation with Holy Myron by a presbyter + immediate infant
   participation in the Divine Eucharist (CCEO cc. 697, 710), contrasted with
   CIC c. 913 §1 (sufficient knowledge and careful preparation) and the CIC
   c. 913 §2 danger-of-death discernment criterion.
2. **Eastern Marriage Form, Faculties & Patriarchal Dispensation Scope**
   (CCEO cc. 152, 504–505, 795–796, 801–808, 828–835 vs. CIC cc. 1078–1079,
   1084–1091, 1108 §§1–3, 1112, 1116–1117, 1127 §§1–2):
   Sacred rite requiring a priest's blessing for validity (CCEO c. 828 §§1–2),
   territorial/personal/worldwide patriarchal faculties (c. 829 §§1–3),
   extraordinary form before witnesses (c. 832), mixed marriage with an Eastern
   non-Catholic requiring a priest's sacred blessing for validity (c. 834 §2 /
   CIC c. 1127 §1), reservation of form dispensation to the Apostolic See or
   Patriarch (c. 835 vs. CIC c. 1127 §2), and the exact patriarchal impediment
   dispensation scope (c. 795 §2: conjugicide and perpetual vows in congregations
   of any juridical condition, while sacred orders and monastic/order vows remain
   reserved to the Apostolic See).
3. **Patriarchal Ordinary Tribunal, 2015 *Mitis et Misericors Iesus* & Eastern
   Hierarchical Recourse**
   (CCEO cc. 78 §2, 996–1006, 1059, 1063–1065, 1365, 1369–1373, 1544 vs.
   CIC cc. 57, 201, 1417, 1438, 1444, 1732–1739):
   Appellate and 3rd-instance adjudication within patriarchal territory by the
   Patriarchal Ordinary Tribunal via rotating panels of judges (CCEO c. 1063 §3)
   versus the Roman Rota (CIC c. 1444 §1 n. 2°) and diaspora convergence
   (CCEO c. 1065), unconditional preservation of direct appeal to the Roman
   Pontiff (CCEO c. 1059 §1 / CIC c. 1417 §1), the 2015 *Mitis et Misericors
   Iesus* Eparchial Bishop *processus brevior* (CCEO cc. 1369–1373) and single
   executable sentence (c. 1365), and Eastern administrative recourse (cc. 999,
   1001, 1004, 1006).
4. **Eastern Temporal Goods & Patriarchal Alienation Tiers**
   (CCEO cc. 152, 1035–1038 vs. CIC cc. 1291–1292):
   Eparchial Bishop + Finance Council + College of Eparchial Consultors in
   `[minSum, maxSum]` (c. 1036 §1), Patriarch + Permanent Synod autonomous
   approval in the exact double-maximum band `(maxSum, 2 * maxSum]` inside
   patriarchal territory (c. 1036 §2), Patriarch + full Synod of Bishops above
   `2 * maxSum` or for precious/ex-voto goods inside patriarchal territory
   (c. 1036 §3), mandatory Apostolic See consent outside patriarchal territory
   or in non-patriarchal Churches *sui iuris* above `maxSum` or for
   precious/ex-voto goods (c. 1036 §4), and mandatory disclosure of prior
   alienations (c. 1038 §2).

Every concrete witness, exact USD boundary value, blocking-clause enumeration,
and universal UNSAT invariant synthesized by Z3 5.3.0 in `tools/cceo_deep_smt.py`
(`tools/cceo_deep_report.json`) is replayed and independently verified inside
Lean 4's trusted kernel.

Pure Lean 4 standard library; zero `sorry`, zero `admit`, zero custom axioms,
zero `native_decide`/`unsafe`/`partial`, zero warnings.
-/

namespace CanonLaw.EasternCodeCore

open CanonLaw

/-! ## Verbatim Latin Statutory Traceability -/

/-- Verbatim official Latin statutory citation record for audit traceability. -/
structure CoreLatinSource where
  code : String
  canonRef : String
  latinText : String
  deriving DecidableEq, Repr, BEq

/-- Verbatim official Vatican Latin texts of the primary CCEO 1990 (including
2015 *Mitis et Misericors Iesus*) and CIC 1983/2016 canons formalized below. -/
def verbatimLatinSources : List CoreLatinSource :=
  [ { code := "CCEO 1990"
      canonRef := "c. 152"
      latinText := "Quae in iure communi de Ecclesiis patriarchalibus vel de Patriarchis dicuntur, de Ecclesiis archiepiscopalibus maioribus vel de Archiepiscopis maioribus valere intelleguntur, nisi aliter iure communi expresse cavetur vel ex natura rei constat." }
  , { code := "CCEO 1990"
      canonRef := "c. 675 §2"
      latinText := "Tantummodo baptismo in re suscepto homo fit capax ceterorum sacramentorum." }
  , { code := "CCEO 1990"
      canonRef := "c. 697"
      latinText := "Initiatio sacramentalis in mysterium salutis susceptione Divinae Eucharistiae perficitur, ideoque Divina Eucharistia post baptismum et chrismationem sancti myri christifideli ministretur quam primum secundum normam iuris particularis propriae Ecclesiae sui iuris." }
  , { code := "CCEO 1990"
      canonRef := "c. 710"
      latinText := "Circa infantium in Divina Eucharistia participationem post baptismum et chrismationem sancti myri serventur opportunis adhibitis cautelis praescripta librorum liturgicorum propriae Ecclesiae sui iuris." }
  , { code := "CIC 1983"
      canonRef := "c. 913 §§1-2"
      latinText := "§ 1. Ut sanctissima Eucharistia ministrari possit pueris, requiritur ut ipsi sufficienti cognitione et accurata praeparatione gaudeant, ita ut mysterium Christi pro suo captu percipiant et Corpus Domini cum fide et devotione sumere valeant. § 2. Pueris tamen in periculo mortis versantibus sanctissima Eucharistia ministrari potest, si Corpus Christi a communi cibo discernere et communionem reverenter suscipere possint." }
  , { code := "CCEO 1990"
      canonRef := "c. 795 §§1-3"
      latinText := "§ 1. Hierarcha loci ... dispensare potest ab impedimentis iuris ecclesiastici sequentibus exceptis: 1° ordinis sacri; 2° voti publici perpetui castitatis in instituto religioso emissi, nisi agitur de congregationibus iuris eparchialis; 3° coniugicidii. § 2. Dispensatio ab his impedimentis reservatur Sedi Apostolicae; Patriarcha vero dispensare potest ab impedimentis coniugicidii et voti publici perpetui castitatis in congregationibus cuiusvis condicionis iuridicae emissi. § 3. Numquam datur dispensatio ab impedimento consanguinitatis in linea recta aut in secundo gradu lineae collateralis." }
  , { code := "CCEO 1990"
      canonRef := "c. 796 §1"
      latinText := "Urgente periculo mortis Hierarcha loci ... dispensare potest a forma celebrationis matrimonii iure praescripta et ab omnibus et singulis impedimentis iuris ecclesiastici sive publicis sive occultis excepto impedimento ordinis sacri sacerdotii." }
  , { code := "CCEO 1990"
      canonRef := "c. 828 §§1-2"
      latinText := "§ 1. Ea tantum matrimonia valida sunt, quae celebrantur ritu sacro coram Hierarcha loci vel parocho loci vel sacerdote, cui ab alterutro collata est facultas matrimonium benedicendi, et duobus saltem testibus ... salvis exceptionibus, de quibus in cann. 832 et 834, § 2. § 2. Sacer hic censetur ritus ipso interventu sacerdotis assistentis et benedicentis." }
  , { code := "CCEO 1990"
      canonRef := "c. 829 §3"
      latinText := "Patriarcha ipso iure facultate praeditus est servatis aliis de iure servandis matrimonia per se ipsum benedicendi ubique terrarum, dummodo alterutra saltem pars ascripta sit Ecclesiae, cui praeest." }
  , { code := "CCEO 1990"
      canonRef := "c. 834 §2"
      latinText := "Si vero pars catholica alicui Ecclesiae orientali sui iuris ascripta matrimonium celebrat cum parte, quae ad Ecclesiam orientalem acatholicam pertinet, forma celebrationis matrimonii iure praescripta servanda est tantum ad liceitatem; ad validitatem autem requiritur benedictio sacerdotis servatis aliis de iure servandis." }
  , { code := "CCEO 1990"
      canonRef := "c. 835"
      latinText := "Dispensatio a forma celebrationis matrimonii iure praescripta reservatur Sedi Apostolicae vel Patriarchae, qui eam ne concedat nisi gravissima de causa." }
  , { code := "CIC 1983 (2016 De Concordia)"
      canonRef := "c. 1108 §3"
      latinText := "Solus sacerdos valide assistit matrimonio inter partes orientales vel inter partem latinam et partem orientalem sive catholicam sive non catholicam." }
  , { code := "CCEO 1990"
      canonRef := "c. 999 §1"
      latinText := "Antequam aliquis recursum interponit, debet revocationem vel emendationem decreti scripto ab eiusdem auctore petere intra peremptorium terminum decem dierum a die intimationis decreti computandum; qua petitione facta etiam suspensio exsecutionis ipso iure petita intellegitur." }
  , { code := "CCEO 1990"
      canonRef := "c. 1004"
      latinText := "Auctoritas superior, quae de recursu videt, potest decretum non solum confirmare vel nullum declarare, sed etiam rescindere et revocare, non vero emendare, nisi iure particulari propriae Ecclesiae sui iuris etiam haec potestas auctoritati superiori tribuitur." }
  , { code := "CCEO 1990"
      canonRef := "c. 1006"
      latinText := "Recursus adversus decretum administrativum Patriarchae ... fit ad specialem coetum Episcoporum ad normam iuris particularis constituendum, nisi quaestio ad Sedem Apostolicam defertur; adversus decisionem huius coetus non datur ulterior recursus salva provocatione ad ipsum Romanum Pontificem." }
  , { code := "CCEO 1990"
      canonRef := "c. 1036 §§2-4"
      latinText := "§ 2. In Ecclesiis patriarchalibus, si valor bonorum summam maximam a Synodo Episcoporum Ecclesiae patriarchalis statutam excedit, sed non duplo, requiritur consensus: 1° Patriarchae datus de consensu Synodi permanentis ... § 3. In Ecclesiis patriarchalibus, si valor bonorum summam maximam a Synodo Episcoporum Ecclesiae patriarchalis statutam duplo excedit et, si de rebus pretiosis vel ex voto Ecclesiae donatis agitur, servetur § 2, sed Patriarcha indiget consensu eiusdem Synodi. § 4. In ceteris casibus requiritur consensus Sedis Apostolicae, si valor bonorum excedit summam ab ipsa Sede Apostolica statutam vel approbatam et, si de rebus pretiosis vel ex voto Ecclesiae donatis agitur." }
  , { code := "CCEO 1990"
      canonRef := "c. 1038 §2"
      latinText := "Consilium, consensus aut confirmatio pro non datis habentur, nisi in eis petendis exprimuntur alienationes iam peractae." }
  , { code := "CCEO 1990"
      canonRef := "c. 1059 §1"
      latinText := "Ob primatum Romani Pontificis integrum est cuilibet christifideli causam suam in quovis statu et gradu iudicii cognoscendam ad ipsum Romanum Pontificem deferre, qui pro toto orbe catholico iudex est supremus." }
  , { code := "CCEO 1990"
      canonRef := "c. 1063 §3"
      latinText := "Hoc tribunal est tribunal appellationis in secundo et in ulterioribus gradibus iudicii ope iudicum, qui sibi invicem succedunt, pro causis in tribunalibus inferioribus iam definitis; huic tribunali competunt etiam iura tribunalis metropolitani eis in locis territorii Ecclesiae patriarchalis, ubi provinciae erectae non sunt." }
  , { code := "CCEO 1990"
      canonRef := "c. 1065"
      latinText := "Tribunal tertii gradus est Sedes Apostolica, nisi aliter iure communi expresse cavetur." }
  , { code := "CCEO (2015 Mitis et Misericors Iesus)"
      canonRef := "c. 1365"
      latinText := "Sententia, quae matrimonii nullitatem primum declaravit, elapsis terminis a cann. 1311-1314 ordinatis, fit exsecutiva." }
  , { code := "CCEO (2015 Mitis et Misericors Iesus)"
      canonRef := "c. 1369"
      latinText := "Ipsi Episcopo eparchiali competit iudicare causas de matrimonii nullitate processu breviore quoties: 1° petitio ab utroque coniuge vel ab alterutro, altero consentiente, proponatur; 2° recurrant rerum personarumque adiuncta, testimoniis vel instrumentis suffulta, quae accuratiorem disquisitionem aut investigationem non exigant, et nullitatem manifestam reddant." }
  , { code := "CCEO (2015 Mitis et Misericors Iesus)"
      canonRef := "c. 1373 §1"
      latinText := "Actis receptis, Episcopus eparchialis, collatis consiliis cum instructore et assessore, perpensisque animadversionibus defensoris vinculi et, si quae habeantur, defensionibus partium, si moralem certitudinem de matrimonii nullitate adipiscitur, sententiam ferat. Secus causam ad ordinarium tramitem remittat." }
  ]

/-! ## Section 1: Unified Sacraments of Initiation & Infant Holy Communion
    (CCEO cc. 675 §2, 694–697, 710 vs. CIC cc. 849, 882–883, 913 §§1–2) -/

/-- Scenario for comparative evaluation of Chrismation/Confirmation and Holy
Eucharist across CCEO 1990 (cc. 675 §2, 694–697, 710) and CIC 1983 (cc. 849,
882–883, 913 §§1–2). Mirrors the 11 symbolic variables of Module 1 in
`tools/cceo_deep_smt.py`. -/
structure InitiationCase where
  ageYears : Nat
  baptized : Bool
  chrismated : Bool
  inDangerOfDeath : Bool
  /-- CIC c. 913 §1: `sufficienti cognitione et accurata praeparatione`. -/
  hasSufficientKnowledgePrep : Bool
  /-- CIC c. 913 §2: `Corpus Christi a communi cibo discernere`. -/
  canDiscernBodyOfChrist : Bool
  /-- CIC c. 913 §2: `communionem reverenter suscipere`. -/
  canReceiveReverently : Bool
  ministerIsEasternPresbyter : Bool
  ministerIsBishop : Bool
  latinPresbyterHasFaculty : Bool
  /-- CCEO c. 710: `opportunis adhibitis cautelis`. -/
  liturgicalCautionsObserved : Bool
  deriving DecidableEq, Repr, BEq

/-- CCEO Chrismation with Holy Myron validity (CCEO cc. 675 §2, 694, 696 §§1–2). -/
def evalCCEOChrismation (c : InitiationCase) : Validity :=
  if c.baptized && (c.ministerIsEasternPresbyter || c.ministerIsBishop || c.latinPresbyterHasFaculty) then
    .valid
  else
    .invalid

/-- CIC Confirmation validity by a Latin minister (CIC cc. 849, 882, 883 n. 3°). -/
def evalCICConfirmation (c : InitiationCase) : Validity :=
  if c.baptized && (c.ministerIsBishop || c.latinPresbyterHasFaculty || c.inDangerOfDeath) then
    .valid
  else
    .invalid

/-- CCEO Holy Eucharist validity and liceity (CCEO cc. 675 §2, 697, 710).
Baptism confers ontological capacity (c. 675 §2); after Baptism and Chrismation
with liturgical cautions observed, even infants participate validly and licitly
with no age-of-reason prerequisite (c. 710). -/
def evalCCEOEucharist (c : InitiationCase) : ActOutcome :=
  if !c.baptized then
    ActOutcome.invalidIllicit
  else if c.chrismated && c.liturgicalCautionsObserved then
    ActOutcome.validLicit
  else
    ActOutcome.validIllicit

/-- CIC Holy Eucharist validity and liceity (CIC cc. 849, 913 §§1–2).
Baptism confers ontological capacity (c. 849); outside danger of death, licit
admission of children requires sufficient knowledge and careful preparation
(c. 913 §1); in danger of death, ability to distinguish the Body of Christ from
ordinary food and receive Communion reverently (c. 913 §2). -/
def evalCICEucharist (c : InitiationCase) : ActOutcome :=
  if !c.baptized then
    ActOutcome.invalidIllicit
  else if c.inDangerOfDeath then
    if c.canDiscernBodyOfChrist && c.canReceiveReverently then
      ActOutcome.validLicit
    else
      ActOutcome.validIllicit
  else if c.hasSufficientKnowledgePrep then
    ActOutcome.validLicit
  else
    ActOutcome.validIllicit

/-- Universal Baptism gateway invariant in CCEO (c. 675 §2): an unbaptized
person can never validly receive the Divine Eucharist. -/
theorem baptism_gateway_cceo_eucharist (c : InitiationCase) (h : c.baptized = false) :
    (evalCCEOEucharist c).validity = .invalid := by
  simp [evalCCEOEucharist, ActOutcome.invalidIllicit, h]

/-- Universal Baptism gateway invariant in CIC (c. 849): an unbaptized person
can never validly receive the Holy Eucharist. -/
theorem baptism_gateway_cic_eucharist (c : InitiationCase) (h : c.baptized = false) :
    (evalCICEucharist c).validity = .invalid := by
  simp [evalCICEucharist, ActOutcome.invalidIllicit, h]

/-- Universal Baptism gateway invariant for Chrismation/Confirmation in both
Codes (CCEO c. 675 §2 ↔ CIC c. 849); kernel proof of Z3 UNSAT
`M1_baptism_gateway_universal_unsat`. -/
theorem baptism_gateway_chrismation_both_codes (c : InitiationCase) (h : c.baptized = false) :
    evalCCEOChrismation c = .invalid ∧ evalCICConfirmation c = .invalid := by
  simp [evalCCEOChrismation, evalCICConfirmation, h]

/-- Universal CCEO infant Eucharist theorem (CCEO cc. 697, 710): any baptized,
chrismated faithful with liturgical cautions observed receives the Divine
Eucharist validly and licitly regardless of age or cognitive preparation. -/
theorem cceo_infant_eucharist_no_age_prerequisite (c : InitiationCase)
    (hb : c.baptized = true) (hch : c.chrismated = true)
    (hlit : c.liturgicalCautionsObserved = true) :
    evalCCEOEucharist c = ActOutcome.validLicit := by
  simp [evalCCEOEucharist, hb, hch, hlit]

/-- Universal CIC c. 913 §1 liceity gate: outside danger of death, absence of
sufficient knowledge and careful preparation always renders admission illicit. -/
theorem cic_eucharist_outside_danger_requires_preparation (c : InitiationCase)
    (hnd : c.inDangerOfDeath = false) (hnp : c.hasSufficientKnowledgePrep = false) :
    (evalCICEucharist c).liceity = .illicit := by
  cases hb : c.baptized <;> simp [evalCICEucharist, ActOutcome.invalidIllicit,
    ActOutcome.validIllicit, hb, hnd, hnp]

/-- Universal CCEO c. 696 §1 theorem: any Eastern presbyter validly confers
Chrismation with Holy Myron on any baptized Christian regardless of danger of
death or bishop presence. -/
theorem eastern_presbyter_valid_chrismation_for_all_baptized (c : InitiationCase)
    (hb : c.baptized = true) (hep : c.ministerIsEasternPresbyter = true) :
    evalCCEOChrismation c = .valid := by
  simp [evalCCEOChrismation, hb, hep]

/-- Z3-synthesized witness `M1_infant_eucharist_ordinary_split` (age 0 infant
outside danger of death). -/
def z3WitnessInfantEucharistOrdinary : InitiationCase :=
  { ageYears := 0
    baptized := true
    chrismated := true
    inDangerOfDeath := false
    hasSufficientKnowledgePrep := false
    canDiscernBodyOfChrist := false
    canReceiveReverently := false
    ministerIsEasternPresbyter := true
    ministerIsBishop := false
    latinPresbyterHasFaculty := false
    liturgicalCautionsObserved := true }

/-- Kernel replay of Z3 witness `M1_infant_eucharist_ordinary_split`: an infant
(age 0) baptized and chrismated by an Eastern presbyter receives the Eucharist
validly and licitly under CCEO cc. 697, 710, whereas CIC c. 913 §1 renders
admission illicit (while Baptism confers validity under CIC c. 849), and the
same presbyter's Chrismation is valid in CCEO (c. 696 §1) vs. invalid as Latin
Confirmation without faculty (CIC c. 882). -/
theorem z3_witness_infant_eucharist_ordinary_split :
    evalCCEOEucharist z3WitnessInfantEucharistOrdinary = ActOutcome.validLicit ∧
    evalCICEucharist z3WitnessInfantEucharistOrdinary = ActOutcome.validIllicit ∧
    evalCCEOChrismation z3WitnessInfantEucharistOrdinary = .valid ∧
    evalCICConfirmation z3WitnessInfantEucharistOrdinary = .invalid := by
  decide

/-- Z3-synthesized witness `M1_danger_of_death_newborn_split` (newborn infant
in danger of death who cannot yet distinguish the Body of Christ from food). -/
def z3WitnessNewbornDangerOfDeath : InitiationCase :=
  { z3WitnessInfantEucharistOrdinary with inDangerOfDeath := true }

/-- Kernel replay of Z3 witness `M1_danger_of_death_newborn_split`: even in
danger of death, a newborn (age 0) unable to distinguish the Body of Christ
from ordinary food remains inadmissible under CIC c. 913 §2 while admissible
under CCEO c. 710 (even as Confirmation/Chrismation converges in validity). -/
theorem z3_witness_newborn_danger_of_death_split :
    evalCCEOEucharist z3WitnessNewbornDangerOfDeath = ActOutcome.validLicit ∧
    evalCICEucharist z3WitnessNewbornDangerOfDeath = ActOutcome.validIllicit ∧
    evalCCEOChrismation z3WitnessNewbornDangerOfDeath = .valid ∧
    evalCICConfirmation z3WitnessNewbornDangerOfDeath = .valid := by
  decide

/-- Z3-synthesized witness `M1_danger_of_death_discerning_child_convergence`
(4-year-old child in danger of death able to discern Christ's Body and receive
reverently, though lacking full CIC c. 913 §1 catechetical preparation). -/
def z3WitnessDiscerningChildDanger : InitiationCase :=
  { ageYears := 4
    baptized := true
    chrismated := true
    inDangerOfDeath := true
    hasSufficientKnowledgePrep := false
    canDiscernBodyOfChrist := true
    canReceiveReverently := true
    ministerIsEasternPresbyter := true
    ministerIsBishop := false
    latinPresbyterHasFaculty := false
    liturgicalCautionsObserved := true }

/-- Kernel replay of Z3 witness `M1_danger_of_death_discerning_child_convergence`:
in danger of death, a young child (< 7) capable of discerning the Body of Christ
from ordinary food and receiving reverently is validly and licitly admitted to
Holy Communion in both CCEO c. 710 and CIC c. 913 §2. -/
theorem z3_witness_discerning_child_danger_of_death_convergence :
    evalCCEOEucharist z3WitnessDiscerningChildDanger = ActOutcome.validLicit ∧
    evalCICEucharist z3WitnessDiscerningChildDanger = ActOutcome.validLicit := by
  decide

/-! ## Section 2: Eastern Marriage Form, Faculties & Patriarchal Dispensation Scope
    (CCEO cc. 152, 504–505, 795–796, 801–808, 828–835 vs.
     CIC cc. 1078–1079, 1084–1091, 1108 §§1–3, 1112, 1116–1117, 1127 §§1–2) -/

/-- Ecclesial status of a spouse relevant to canonical marriage form. -/
inductive SpouseEcclesialStatus where
  | easternCatholic
  | latinCatholic
  | easternNonCatholicOrthodox
  | otherNonCatholic
  deriving DecidableEq, Repr, BEq

def SpouseEcclesialStatus.isCatholic : SpouseEcclesialStatus → Bool
  | .easternCatholic => true
  | .latinCatholic => true
  | _ => false

/-- Official witness / minister presiding at a marriage celebration. -/
inductive MarriageMinister where
  /-- Catholic priest/bishop both assisting and imparting the sacred blessing (CCEO c. 828 §2). -/
  | catholicPriestWithBlessing
  /-- Catholic priest merely assisting without the sacred blessing. -/
  | catholicPriestWithoutBlessing
  /-- Catholic deacon assisting (valid in CIC c. 1108 §1 for Latin-Latin; invalid in CCEO c. 828). -/
  | catholicDeacon
  /-- Delegated lay witness under CIC c. 1112 §1 (no parallel in CCEO). -/
  | delegatedLayPerson
  /-- Eastern non-Catholic (Orthodox) priest imparting the sacred blessing (CCEO c. 834 §2 / CIC c. 1127 §1). -/
  | orthodoxPriestWithBlessing
  /-- Celebration before witnesses alone (extraordinary form or civil ceremony). -/
  | witnessesOnly
  deriving DecidableEq, Repr, BEq

/-- Jurisdictional basis of a Catholic minister's faculty to bless/assist at marriage. -/
inductive MarriageFaculty where
  | none
  /-- Local Hierarch/pastor within territory where at least one party is subject or own Church (CCEO c. 829 §1). -/
  | localTerritorialOwnChurch
  /-- Local pastor in territory where neither non-subject spouse belongs to his Eastern Church (invalid under c. 829 §1). -/
  | localTerritorialOtherEasternNoDel
  /-- Personal Hierarch/pastor for own subject within jurisdiction (CCEO c. 829 §2). -/
  | personalSubject
  /-- Patriarch personally blessing anywhere in the world for own Church faithful (CCEO c. 829 §3). -/
  | patriarchUbiqueOwnChurch
  /-- Expressly delegated priest within territory (CCEO c. 830 / CIC c. 1111). -/
  | delegatedPriest
  deriving DecidableEq, Repr, BEq

/-- Authority granting a dispensation from canonical form. -/
inductive FormDispensationAuthority where
  | none
  | localHierarchOrOrdinary
  | patriarchOrMajorArchbp
  | apostolicSee
  deriving DecidableEq, Repr, BEq

/-- Full marriage form scenario mirroring the 12 symbolic form variables of Module 2. -/
structure MarriageFormCase where
  partyA : SpouseEcclesialStatus
  partyB : SpouseEcclesialStatus
  minister : MarriageMinister
  faculty : MarriageFaculty
  twoWitnesses : Bool
  insideTerritory : Bool
  /-- CCEO c. 832 §1 / CIC c. 1116 §1: no competent minister without grave
  inconvenience, and either danger of death or condition foreseen for 1 month. -/
  extraordinaryConditions : Bool
  formDispAuthority : FormDispensationAuthority
  publicFormObserved : Bool
  graveCauseForDisp : Bool
  gravissimaCausa : Bool
  dangerOfDeath : Bool
  deriving DecidableEq, Repr, BEq

def MarriageFormCase.eitherCatholic (m : MarriageFormCase) : Bool :=
  m.partyA.isCatholic || m.partyB.isCatholic

def MarriageFormCase.eitherEasternCatholic (m : MarriageFormCase) : Bool :=
  (match m.partyA with | .easternCatholic => true | _ => false) ||
  (match m.partyB with | .easternCatholic => true | _ => false)

def MarriageFormCase.mixedWithOrthodox (m : MarriageFormCase) : Bool :=
  (m.partyA.isCatholic && (match m.partyB with | .easternNonCatholicOrthodox => true | _ => false)) ||
  ((match m.partyA with | .easternNonCatholicOrthodox => true | _ => false) && m.partyB.isCatholic)

def MarriageFormCase.mixedWithOtherNonCatholic (m : MarriageFormCase) : Bool :=
  (m.partyA.isCatholic && (match m.partyB with | .otherNonCatholic => true | _ => false)) ||
  ((match m.partyA with | .otherNonCatholic => true | _ => false) && m.partyB.isCatholic)

/-- CCEO faculty validity for a Catholic priest (CCEO cc. 829 §§1–3, 830). -/
def cceoMarriageFacultyValid (m : MarriageFormCase) : Bool :=
  match m.faculty with
  | .none => false
  | .localTerritorialOwnChurch => m.insideTerritory
  | .localTerritorialOtherEasternNoDel => false
  | .personalSubject => true
  | .patriarchUbiqueOwnChurch => m.eitherEasternCatholic
  | .delegatedPriest => m.insideTerritory

/-- CCEO form dispensation validity (CCEO c. 835, c. 796 §1). -/
def cceoFormDispensationValid (m : MarriageFormCase) : Bool :=
  match m.formDispAuthority with
  | .none => false
  | .localHierarchOrOrdinary => m.dangerOfDeath
  | .patriarchOrMajorArchbp => m.gravissimaCausa && m.publicFormObserved
  | .apostolicSee => m.publicFormObserved

/-- Overall Eastern canonical form validity (CCEO cc. 828–835, c. 796 §1). -/
def evalCCEOFormValidity (m : MarriageFormCase) : Validity :=
  if !m.eitherCatholic then
    .valid
  else
    let extraValid := m.extraordinaryConditions && m.twoWitnesses
    let dispValid := cceoFormDispensationValid m
    if m.mixedWithOrthodox then
      -- CCEO c. 834 §2: priest's sacred blessing required for validity (Catholic or Orthodox)
      let priestBlessing := match m.minister with
        | .catholicPriestWithBlessing => true
        | .orthodoxPriestWithBlessing => true
        | _ => false
      if priestBlessing || extraValid || dispValid then .valid else .invalid
    else
      -- CCEO c. 828 §§1-2: priest assisting AND blessing + valid faculty + 2 witnesses
      let ordValid :=
        (match m.minister with | .catholicPriestWithBlessing => true | _ => false) &&
        cceoMarriageFacultyValid m && m.twoWitnesses
      if ordValid || extraValid || dispValid then .valid else .invalid

/-- CIC faculty validity (CIC cc. 1109, 1111). -/
def cicMarriageFacultyValid (m : MarriageFormCase) : Bool :=
  match m.faculty with
  | .localTerritorialOwnChurch => m.insideTerritory
  | .personalSubject => true
  | .delegatedPriest => m.insideTerritory
  | _ => false

/-- CIC form dispensation validity (CIC c. 1127 §2, c. 1079 §1). -/
def cicFormDispensationValid (m : MarriageFormCase) : Bool :=
  match m.formDispAuthority with
  | .none => false
  | .localHierarchOrOrdinary =>
      m.dangerOfDeath || (m.mixedWithOtherNonCatholic && m.graveCauseForDisp && m.publicFormObserved)
  | .patriarchOrMajorArchbp => false
  | .apostolicSee => m.publicFormObserved

/-- Overall Latin canonical form validity (CIC cc. 1108 §§1–3 [2016 *De Concordia*],
1112, 1116–1117, 1127 §§1–2, 1079 §1). -/
def evalCICFormValidity (m : MarriageFormCase) : Validity :=
  if !m.eitherCatholic then
    .valid
  else
    let extraValid := m.extraordinaryConditions && m.twoWitnesses
    let dispValid := cicFormDispensationValid m
    if m.mixedWithOrthodox then
      -- CIC c. 1127 §1: intervention of a priest required for validity
      let priestInterv := match m.minister with
        | .catholicPriestWithBlessing => true
        | .catholicPriestWithoutBlessing => true
        | .orthodoxPriestWithBlessing => true
        | _ => false
      if priestInterv || extraValid || dispValid then .valid else .invalid
    else
      let ministerOk :=
        if m.eitherEasternCatholic then
          -- CIC c. 1108 §3 (2016 De Concordia): priest required if an Eastern party is involved
          match m.minister with
          | .catholicPriestWithBlessing => true
          | .catholicPriestWithoutBlessing => true
          | _ => false
        else
          match m.minister with
          | .catholicPriestWithBlessing => true
          | .catholicPriestWithoutBlessing => true
          | .catholicDeacon => true
          | .delegatedLayPerson => true
          | _ => false
      let ordValid := ministerOk && cicMarriageFacultyValid m && m.twoWitnesses
      if ordValid || extraValid || dispValid then .valid else .invalid

/-- Universal CCEO c. 834 §1 theorem: two non-Catholics are not bound by
Eastern canonical form. -/
theorem cceo_non_catholics_not_bound_by_form (m : MarriageFormCase)
    (h : m.eitherCatholic = false) :
    evalCCEOFormValidity m = .valid := by
  simp [evalCCEOFormValidity, h]

/-- Universal CCEO c. 832 §1 theorem: extraordinary form before two witnesses
always yields a valid marriage when statutory necessity conditions hold. -/
theorem cceo_extraordinary_form_valid_before_witnesses (m : MarriageFormCase)
    (he : m.extraordinaryConditions = true) (hw : m.twoWitnesses = true) :
    evalCCEOFormValidity m = .valid := by
  unfold evalCCEOFormValidity
  cases hc : m.eitherCatholic
  · simp
  · cases ho : m.mixedWithOrthodox <;> simp [he, hw]

/-- Universal theorem proving Z3 UNSAT `M2_eastern_priest_blessing_universal_unsat`:
outside extraordinary form (c. 832) and form dispensation (c. 835 / c. 796 §1),
no marriage bound by CCEO c. 834 §1 can be valid without a priest imparting the
sacred blessing (Catholic priest under c. 828 §§1–2 or Orthodox priest under
c. 834 §2). -/
theorem cceo_bound_marriage_requires_priest_blessing_universal (m : MarriageFormCase)
    (hBound : m.eitherCatholic = true)
    (hNoExtra : m.extraordinaryConditions = false)
    (hNoDisp : m.formDispAuthority = .none)
    (hValid : evalCCEOFormValidity m = .valid) :
    m.minister = .catholicPriestWithBlessing ∨ m.minister = .orthodoxPriestWithBlessing := by
  unfold evalCCEOFormValidity at hValid
  rw [hBound] at hValid
  simp only [Bool.not_true, Bool.false_eq_true, ↓reduceIte, hNoExtra, Bool.false_and,
    cceoFormDispensationValid, hNoDisp, Bool.or_false] at hValid
  cases ho : m.mixedWithOrthodox
  · rw [ho] at hValid
    simp only [Bool.false_eq_true, ↓reduceIte] at hValid
    cases hm : m.minister <;> simp [hm] at hValid
    exact Or.inl rfl
  · rw [ho] at hValid
    simp only [↓reduceIte] at hValid
    cases hm : m.minister <;> simp [hm] at hValid
    · exact Or.inl rfl
    · exact Or.inr rfl

/-- Z3-synthesized witness `M2_deacon_sacred_blessing_split`. -/
def z3WitnessDeaconBlessingSplit : MarriageFormCase :=
  { partyA := .latinCatholic
    partyB := .latinCatholic
    minister := .catholicDeacon
    faculty := .localTerritorialOwnChurch
    twoWitnesses := true
    insideTerritory := true
    extraordinaryConditions := false
    formDispAuthority := .none
    publicFormObserved := false
    graveCauseForDisp := false
    gravissimaCausa := false
    dangerOfDeath := false }

/-- Kernel replay of `M2_deacon_sacred_blessing_split`: a Catholic deacon
satisfies Latin form (CIC c. 1108 §1) but fails Eastern form (CCEO c. 828 §§1–2). -/
theorem z3_witness_deacon_sacred_blessing_split :
    evalCCEOFormValidity z3WitnessDeaconBlessingSplit = .invalid ∧
    evalCICFormValidity z3WitnessDeaconBlessingSplit = .valid := by
  decide

/-- Z3-synthesized witness `M2_orthodox_mixed_marriage_priest_blessing_valid`. -/
def z3WitnessOrthodoxMixedValid : MarriageFormCase :=
  { partyA := .easternCatholic
    partyB := .easternNonCatholicOrthodox
    minister := .orthodoxPriestWithBlessing
    faculty := .none
    twoWitnesses := true
    insideTerritory := false
    extraordinaryConditions := false
    formDispAuthority := .none
    publicFormObserved := false
    graveCauseForDisp := false
    gravissimaCausa := false
    dangerOfDeath := false }

/-- Kernel replay of `M2_orthodox_mixed_marriage_priest_blessing_valid`:
an Eastern Catholic + Orthodox marriage before an Orthodox priest imparting
the sacred blessing is valid in both CCEO c. 834 §2 and CIC c. 1127 §1. -/
theorem z3_witness_orthodox_mixed_marriage_priest_blessing_valid :
    evalCCEOFormValidity z3WitnessOrthodoxMixedValid = .valid ∧
    evalCICFormValidity z3WitnessOrthodoxMixedValid = .valid := by
  decide

/-- Z3-synthesized witness `M2_orthodox_mixed_marriage_without_priest_invalid`. -/
def z3WitnessOrthodoxMixedNoPriest : MarriageFormCase :=
  { z3WitnessOrthodoxMixedValid with minister := .witnessesOnly }

/-- Kernel replay of `M2_orthodox_mixed_marriage_without_priest_invalid`:
without a priest's blessing, an Orthodox mixed marriage is invalid in both Codes. -/
theorem z3_witness_orthodox_mixed_marriage_without_priest_invalid :
    evalCCEOFormValidity z3WitnessOrthodoxMixedNoPriest = .invalid ∧
    evalCICFormValidity z3WitnessOrthodoxMixedNoPriest = .invalid := by
  decide

/-- Z3-synthesized witness `M2_form_dispensation_reservation_split`. -/
def z3WitnessFormDispensationSplit : MarriageFormCase :=
  { partyA := .easternCatholic
    partyB := .otherNonCatholic
    minister := .witnessesOnly
    faculty := .none
    twoWitnesses := true
    insideTerritory := false
    extraordinaryConditions := false
    formDispAuthority := .localHierarchOrOrdinary
    publicFormObserved := true
    graveCauseForDisp := true
    gravissimaCausa := false
    dangerOfDeath := false }

/-- Kernel replay of `M2_form_dispensation_reservation_split`: outside danger
of death, a Local Ordinary's dispensation from form is valid under CIC c. 1127 §2
yet invalid under CCEO c. 835 (reserved to Apostolic See or Patriarch). -/
theorem z3_witness_form_dispensation_reservation_split :
    evalCCEOFormValidity z3WitnessFormDispensationSplit = .invalid ∧
    evalCICFormValidity z3WitnessFormDispensationSplit = .valid := by
  decide

/-- Z3-synthesized witness `M2_patriarch_ubique_terrarum_faculty`. -/
def z3WitnessPatriarchUbique : MarriageFormCase :=
  { partyA := .easternCatholic
    partyB := .easternCatholic
    minister := .catholicPriestWithBlessing
    faculty := .patriarchUbiqueOwnChurch
    twoWitnesses := true
    insideTerritory := false
    extraordinaryConditions := false
    formDispAuthority := .none
    publicFormObserved := false
    graveCauseForDisp := false
    gravissimaCausa := false
    dangerOfDeath := false }

/-- Kernel replay of `M2_patriarch_ubique_terrarum_faculty`: by CCEO c. 829 §3,
a Patriarch validly blesses marriages of his Church's faithful anywhere in the
world, even outside patriarchal territory. -/
theorem z3_witness_patriarch_ubique_terrarum_faculty :
    evalCCEOFormValidity z3WitnessPatriarchUbique = .valid ∧
    evalCICFormValidity z3WitnessPatriarchUbique = .invalid := by
  decide

/-! ### Patriarchal vs. Apostolic-See Marriage Impediment Dispensation Scope
    (CCEO cc. 152, 504–505, 795 §§1–3, 796 §1 vs. CIC cc. 1078 §§1–3, 1079 §1) -/

/-- Fine-grained diriment impediment taxonomy distinguishing CCEO's religious
institute categories (monasteries/orders cc. 433, 504 §1 vs. congregations of
eparchial, patriarchal, or pontifical right c. 505 §2) and sacred orders. -/
inductive CoreImpediment where
  | age
  | disparityOfCult
  | abduction
  | consanguinityCollateral3rd4th
  | affinityDirect
  | publicPropriety
  | adoption
  | conjugicide
  | vowCongregationEparchial
  | vowCongregationPatriarchal
  | vowCongregationPontifical
  | vowMonasteryOrOrder
  | sacredOrderDeacon
  | sacredOrderPresbyter
  | impotence
  | priorBond
  | consanguinityDirect
  | consanguinityCollateral2nd
  deriving DecidableEq, Repr, BEq

/-- Complete enumeration of all 18 modeled diriment impediments. -/
def allCoreImpediments : List CoreImpediment :=
  [ .age, .disparityOfCult, .abduction, .consanguinityCollateral3rd4th,
    .affinityDirect, .publicPropriety, .adoption, .conjugicide,
    .vowCongregationEparchial, .vowCongregationPatriarchal,
    .vowCongregationPontifical, .vowMonasteryOrOrder,
    .sacredOrderDeacon, .sacredOrderPresbyter,
    .impotence, .priorBond, .consanguinityDirect, .consanguinityCollateral2nd ]

/-- Impediments never dispensable in either Code (divine/natural law +
CCEO c. 795 §3 / CIC c. 1078 §3). -/
def CoreImpediment.isNeverDispensable : CoreImpediment → Bool
  | .impotence => true
  | .priorBond => true
  | .consanguinityDirect => true
  | .consanguinityCollateral2nd => true
  | _ => false

/-- Ordinary ecclesiastical impediments dispensable by a Local Hierarch / Local Ordinary. -/
def CoreImpediment.isOrdinaryEcclesiastical : CoreImpediment → Bool
  | .age => true
  | .disparityOfCult => true
  | .abduction => true
  | .consanguinityCollateral3rd4th => true
  | .affinityDirect => true
  | .publicPropriety => true
  | .adoption => true
  | _ => false

/-- Authority tier granting a marriage impediment dispensation. -/
inductive CoreDispensationAuthority where
  | localHierarchOrOrdinary
  | patriarchOrMajorArchbp
  | apostolicSee
  deriving DecidableEq, Repr, BEq

/-- CCEO impediment dispensation competence (CCEO cc. 152, 795 §§1–3, 796 §1).
- Never dispensable: impotence, prior bond, direct-line & 2nd-degree collateral
  consanguinity (c. 795 §3).
- Danger of death (c. 796 §1): all ecclesiastical impediments except presbyterate.
- Ordinary scope:
  - Apostolic See: all ecclesiastical impediments.
  - Patriarch / Major Archbishop (c. 795 §2, c. 152): ordinary ecclesiastical +
    conjugicide (c. 807) + perpetual public vow in congregations of ANY juridical
    condition (eparchial, patriarchal, or pontifical); NOT sacred orders and NOT
    monastery/order perpetual vows!
  - Local Hierarch (c. 795 §1): ordinary ecclesiastical + eparchial-right
    congregation vow only. -/
def cceoCanDispenseImpediment (imp : CoreImpediment) (auth : CoreDispensationAuthority)
    (inDangerOfDeath : Bool) (isPatriarchalOrMajorArch : Bool)
    (partyAscribedToPatriarch : Bool) : Bool :=
  if imp.isNeverDispensable then
    false
  else if inDangerOfDeath then
    match auth with
    | .apostolicSee => true
    | _ => match imp with | .sacredOrderPresbyter => false | _ => true
  else
    match auth with
    | .apostolicSee => true
    | .patriarchOrMajorArchbp =>
        isPatriarchalOrMajorArch && partyAscribedToPatriarch &&
        (imp.isOrdinaryEcclesiastical ||
         match imp with
         | .conjugicide => true
         | .vowCongregationEparchial => true
         | .vowCongregationPatriarchal => true
         | .vowCongregationPontifical => true
         | _ => false)
    | .localHierarchOrOrdinary =>
        imp.isOrdinaryEcclesiastical ||
        match imp with | .vowCongregationEparchial => true | _ => false

/-- CIC impediment dispensation competence (CIC cc. 1078 §§1–3, 1079 §1).
In CIC there is no patriarchal intermediate tier: outside danger of death,
pontifical-right vows, sacred orders, and crimen/conjugicide are strictly
reserved to the Apostolic See (c. 1078 §2). -/
def cicCanDispenseImpediment (imp : CoreImpediment) (auth : CoreDispensationAuthority)
    (inDangerOfDeath : Bool) : Bool :=
  if imp.isNeverDispensable then
    false
  else if inDangerOfDeath then
    match auth with
    | .apostolicSee => true
    | _ => match imp with | .sacredOrderPresbyter => false | _ => true
  else
    match auth with
    | .apostolicSee => true
    | .localHierarchOrOrdinary | .patriarchOrMajorArchbp =>
        imp.isOrdinaryEcclesiastical ||
        match imp with | .vowCongregationEparchial => true | _ => false

/-- Exact list of diriment impediments outside danger of death dispensable by a
Patriarch/Major Archbishop under CCEO c. 795 §2 (c. 152) yet NOT dispensable by
a Latin Diocesan Bishop/Local Ordinary under CIC c. 1078 §2 (nor by an Eastern
Local Hierarch under CCEO c. 795 §1). -/
def patriarchAdvantageImpediments : List CoreImpediment :=
  allCoreImpediments.filter fun imp =>
    cceoCanDispenseImpediment imp .patriarchOrMajorArchbp false true true &&
    !(cicCanDispenseImpediment imp .patriarchOrMajorArchbp false)

/-- Kernel replay of Z3 exhaustive blocking-clause enumeration
`M2_patriarchal_dispensation_advantage_enumerated`: exact count = 3
(`conjugicide`, `vowCongregationPatriarchal`, `vowCongregationPontifical`). -/
theorem patriarch_dispensation_advantage_exact_enumeration :
    patriarchAdvantageImpediments =
      [ .conjugicide, .vowCongregationPatriarchal, .vowCongregationPontifical ] ∧
    patriarchAdvantageImpediments.length = 3 := by
  decide

/-- Positive patriarchal dispensation theorem (CCEO c. 795 §2, c. 152): for a
Patriarchal or Major Archiepiscopal Church faithful, the Patriarch/Major
Archbishop validly dispenses conjugicide and perpetual vows in congregations of
any juridical condition, whereas a Latin Local Ordinary cannot dispense
conjugicide or pontifical-right congregation vows (CIC c. 1078 §2). -/
theorem patriarch_dispenses_conjugicide_and_congregation_vows :
    cceoCanDispenseImpediment .conjugicide .patriarchOrMajorArchbp false true true = true ∧
    cicCanDispenseImpediment .conjugicide .localHierarchOrOrdinary false = false ∧
    cceoCanDispenseImpediment .vowCongregationPontifical .patriarchOrMajorArchbp false true true = true ∧
    cicCanDispenseImpediment .vowCongregationPontifical .localHierarchOrOrdinary false = false ∧
    cceoCanDispenseImpediment .vowCongregationPatriarchal .patriarchOrMajorArchbp false true true = true ∧
    cceoCanDispenseImpediment .vowCongregationPatriarchal .localHierarchOrOrdinary false true true = false := by
  decide

/-- Universal theorem proving Z3 UNSAT
`M2_patriarch_cannot_dispense_orders_or_monastic_vows_unsat`: outside danger of
death, neither a Local Hierarch nor a Patriarch/Major Archbishop can dispense
sacred orders (diaconate or presbyterate) or perpetual public vows of chastity
in a monastery or order (CCEO cc. 433, 504 §1, 795 §2, 804–805). -/
theorem patriarch_cannot_dispense_orders_or_monastic_vows_universal
    (imp : CoreImpediment) (auth : CoreDispensationAuthority)
    (isPatr ascribed : Bool)
    (hImp : imp = .vowMonasteryOrOrder ∨ imp = .sacredOrderDeacon ∨ imp = .sacredOrderPresbyter)
    (hNotPope : auth ≠ .apostolicSee) :
    cceoCanDispenseImpediment imp auth false isPatr ascribed = false := by
  unfold cceoCanDispenseImpediment
  rcases hImp with rfl | rfl | rfl <;> cases auth
  · rfl
  · simp [CoreImpediment.isNeverDispensable, CoreImpediment.isOrdinaryEcclesiastical]
  · exact absurd rfl hNotPope
  · rfl
  · simp [CoreImpediment.isNeverDispensable, CoreImpediment.isOrdinaryEcclesiastical]
  · exact absurd rfl hNotPope
  · rfl
  · simp [CoreImpediment.isNeverDispensable, CoreImpediment.isOrdinaryEcclesiastical]
  · exact absurd rfl hNotPope

/-- Universal theorem proving Z3 UNSAT
`M2_never_dispensable_impediments_universal_unsat`: no authority (not even the
Apostolic See, even in danger of death) can dispense impotence, prior bond,
direct-line consanguinity, or 2nd-degree collateral consanguinity in either Code
(CCEO c. 795 §3, cc. 801–802, 808 ↔ CIC c. 1078 §3, cc. 1084–1085, 1091). -/
theorem never_dispensable_impediments_universal_both_codes
    (imp : CoreImpediment) (auth : CoreDispensationAuthority)
    (danger isPatr ascribed : Bool)
    (hNever : imp.isNeverDispensable = true) :
    cceoCanDispenseImpediment imp auth danger isPatr ascribed = false ∧
    cicCanDispenseImpediment imp auth danger = false := by
  unfold cceoCanDispenseImpediment cicCanDispenseImpediment
  simp [hNever]

/-- Universal theorem proving Z3 UNSAT
`M2_danger_of_death_presbyterate_reserved_unsat`: even in urgent danger of
death, no authority below the Apostolic See can dispense the sacred order of
the presbyterate in either Code (CCEO c. 796 §1 ↔ CIC c. 1079 §1). -/
theorem danger_of_death_presbyterate_reserved_both_codes
    (auth : CoreDispensationAuthority) (isPatr ascribed : Bool)
    (hNotPope : auth ≠ .apostolicSee) :
    cceoCanDispenseImpediment .sacredOrderPresbyter auth true isPatr ascribed = false ∧
    cicCanDispenseImpediment .sacredOrderPresbyter auth true = false := by
  unfold cceoCanDispenseImpediment cicCanDispenseImpediment
  cases auth
  · simp [CoreImpediment.isNeverDispensable]
  · simp [CoreImpediment.isNeverDispensable]
  · exact absurd rfl hNotPope

/-! ## Section 3: Patriarchal Ordinary Tribunal, 2015 *Mitis et Misericors Iesus*
    & Eastern Hierarchical Recourse
    (CCEO cc. 78 §2, 996–1006, 1059, 1063–1065, 1365, 1369–1373, 1544 vs.
     CIC cc. 57, 201, 1417, 1438, 1444, 1732–1739) -/

/-- Ecclesiastical governance structure for tribunal routing. -/
inductive ChurchJurisdictionStructure where
  | patriarchalOrMajorArchiepiscopal
  | metropolitanOrOtherEastern
  | latinChurch
  deriving DecidableEq, Repr, BEq

/-- Judicial forum adjudicating a given instance. -/
inductive AppellateForum where
  | eparchialOrDiocesanFirstInstance
  | metropolitanSecondInstance
  | patriarchalOrdinaryTribunal
  | romanRotaOrApostolicSee
  | romanPontiffDirect
  deriving DecidableEq, Repr, BEq

/-- Appeal routing and papal primacy scenario mirroring Module 3A. -/
structure AppealRoutingCase where
  churchStructure : ChurchJurisdictionStructure
  insidePatriarchalTerritory : Bool
  hasMetropolitanProvince : Bool
  instanceLevel : Nat
  partyInvokesRomanPontiff : Bool
  popeAdvocatedCase : Bool
  isFormalAppeal : Bool
  deriving DecidableEq, Repr, BEq

/-- CCEO judicial forum routing (CCEO cc. 1059 §1, 1063 §3, 1064 §1, 1065). -/
def routeCCEOAppeal (c : AppealRoutingCase) : AppellateForum :=
  if c.partyInvokesRomanPontiff then
    .romanPontiffDirect
  else if c.instanceLevel ≤ 1 then
    .eparchialOrDiocesanFirstInstance
  else if c.instanceLevel = 2 then
    match c.churchStructure with
    | .patriarchalOrMajorArchiepiscopal =>
        if c.insidePatriarchalTerritory && !c.hasMetropolitanProvince then
          .patriarchalOrdinaryTribunal
        else
          .metropolitanSecondInstance
    | _ => .metropolitanSecondInstance
  else
    -- 3rd or further instance:
    match c.churchStructure with
    | .patriarchalOrMajorArchiepiscopal =>
        if c.insidePatriarchalTerritory then
          .patriarchalOrdinaryTribunal  -- CCEO c. 1063 §3 rotating panels
        else
          .romanRotaOrApostolicSee      -- CCEO c. 1065 outside territory
    | _ => .romanRotaOrApostolicSee

/-- CIC judicial forum routing (CIC cc. 1417 §1, 1438, 1444 §1 n. 2°). -/
def routeCICAppeal (c : AppealRoutingCase) : AppellateForum :=
  if c.partyInvokesRomanPontiff then
    .romanPontiffDirect
  else if c.instanceLevel ≤ 1 then
    .eparchialOrDiocesanFirstInstance
  else if c.instanceLevel = 2 then
    .metropolitanSecondInstance
  else
    .romanRotaOrApostolicSee

/-- Whether recourse to the Roman Pontiff suspends the lower judge's
jurisdiction (CCEO c. 1059 §2 ↔ CIC c. 1417 §2: suspended only upon formal
appeal or papal advocation). -/
def lowerJudgeSuspendedOnPapalRecourse (c : AppealRoutingCase) : Bool :=
  c.partyInvokesRomanPontiff && (c.isFormalAppeal || c.popeAdvocatedCase)

/-- Z3-synthesized witness `M3_third_instance_routing_split`. -/
def z3WitnessThirdInstanceSplit : AppealRoutingCase :=
  { churchStructure := .patriarchalOrMajorArchiepiscopal
    insidePatriarchalTerritory := true
    hasMetropolitanProvince := true
    instanceLevel := 3
    partyInvokesRomanPontiff := false
    popeAdvocatedCase := false
    isFormalAppeal := true }

/-- Kernel replay of `M3_third_instance_routing_split`: inside patriarchal
territory, a 3rd-instance appeal is routed autonomously to the Patriarchal
Ordinary Tribunal (CCEO c. 1063 §3), whereas CIC c. 1444 §1 n. 2° routes it
to the Roman Rota. -/
theorem z3_witness_third_instance_routing_split :
    routeCCEOAppeal z3WitnessThirdInstanceSplit = .patriarchalOrdinaryTribunal ∧
    routeCICAppeal z3WitnessThirdInstanceSplit = .romanRotaOrApostolicSee := by
  decide

/-- Z3-synthesized witness `M3_diaspora_third_instance_convergence`. -/
def z3WitnessDiasporaThirdInstance : AppealRoutingCase :=
  { z3WitnessThirdInstanceSplit with insidePatriarchalTerritory := false }

/-- Kernel replay of `M3_diaspora_third_instance_convergence`: outside
patriarchal territory, CCEO c. 1065 converges with CIC c. 1444 §1 n. 2° by
routing 3rd-instance appeals to the Apostolic See (Roman Rota). -/
theorem z3_witness_diaspora_third_instance_convergence :
    routeCCEOAppeal z3WitnessDiasporaThirdInstance = .romanRotaOrApostolicSee ∧
    routeCICAppeal z3WitnessDiasporaThirdInstance = .romanRotaOrApostolicSee := by
  decide

/-- Universal 3rd-and-further-instance split theorem: for every `instanceLevel ≥ 3`
inside patriarchal territory (when the faithful has not invoked direct papal
recourse), CCEO c. 1063 §3 routes to the Patriarchal Ordinary Tribunal while
CIC c. 1444 §1 n. 2° routes to the Roman Rota. -/
theorem third_instance_inside_patriarchal_territory_universal (c : AppealRoutingCase)
    (hPatr : c.churchStructure = .patriarchalOrMajorArchiepiscopal)
    (hTerr : c.insidePatriarchalTerritory = true)
    (hInst : c.instanceLevel ≥ 3)
    (hNoPope : c.partyInvokesRomanPontiff = false) :
    routeCCEOAppeal c = .patriarchalOrdinaryTribunal ∧
    routeCICAppeal c = .romanRotaOrApostolicSee := by
  have hNotLe1 : ¬ (c.instanceLevel ≤ 1) := by omega
  have hNe2 : c.instanceLevel ≠ 2 := by omega
  simp [routeCCEOAppeal, routeCICAppeal, hPatr, hTerr, hNoPope, hNotLe1, hNe2]

/-- Universal papal primacy invariant proving Z3 UNSAT
`M3_papal_primacy_universal_unsat`: at every judicial instance and regardless
of patriarchal territory, direct recourse to the Roman Pontiff is preserved in
both CCEO c. 1059 §1 and CIC c. 1417 §1. -/
theorem papal_primacy_universal_both_codes (c : AppealRoutingCase)
    (hPope : c.partyInvokesRomanPontiff = true) :
    routeCCEOAppeal c = .romanPontiffDirect ∧
    routeCICAppeal c = .romanPontiffDirect := by
  simp [routeCCEOAppeal, routeCICAppeal, hPope]

/-- Universal non-suspensive recourse theorem proving Z3 UNSAT
`M3_non_suspensive_papal_recourse_unsat` (CCEO c. 1059 §2 ↔ CIC c. 1417 §2):
outside formal appeal and absent papal advocation, recourse to the Roman Pontiff
never suspends the lower judge's jurisdiction. -/
theorem non_suspensive_papal_recourse_universal (c : AppealRoutingCase)
    (hNotApp : c.isFormalAppeal = false) (hNotAdv : c.popeAdvocatedCase = false) :
    lowerJudgeSuspendedOnPapalRecourse c = false := by
  simp [lowerJudgeSuspendedOnPapalRecourse, hNotApp, hNotAdv]

/-! ### 2015 *Mitis et Misericors Iesus* (*Processus Brevior* & Single Executable Sentence)
    (CCEO cc. 1365, 1369–1373) -/

/-- Procedural outcome of an Eparchial Bishop's *processus brevior* (CCEO cc. 1369, 1373 §1). -/
inductive BreviorOutcome where
  | affirmativeSentence
  | remitToOrdinaryProcess
  | inadmissibleForBrevior
  deriving DecidableEq, Repr, BEq

/-- Scenario for 2015 *Mitis et Misericors Iesus* *processus brevior* and
executability (CCEO cc. 1365, 1369, 1373 §1). -/
structure MmiBreviorCase where
  /-- CCEO c. 1369 n. 1°: joint petition or consent of the other spouse. -/
  bothSpousesConsent : Bool
  /-- CCEO c. 1369 n. 2°: circumstances/proofs render nullity manifest. -/
  manifestNullity : Bool
  /-- CCEO c. 1373 §1: Eparchial Bishop attains moral certitude. -/
  bishopMoralCertitude : Bool
  /-- CCEO c. 1365: whether an appeal was filed within cc. 1311–1314 terms. -/
  appealFiledInTime : Bool
  deriving DecidableEq, Repr, BEq

/-- Decision function for Eparchial Bishop *processus brevior* (CCEO cc. 1369, 1373 §1). -/
def evalMmiBrevior (c : MmiBreviorCase) : BreviorOutcome :=
  if !(c.bothSpousesConsent && c.manifestNullity) then
    .inadmissibleForBrevior
  else if c.bishopMoralCertitude then
    .affirmativeSentence
  else
    .remitToOrdinaryProcess

/-- Executability of a single first-instance affirmative nullity sentence once
appeal deadlines expire (CCEO c. 1365 as revised by *Mitis et Misericors Iesus*, 2015). -/
def mmiSingleSentenceExecutable (c : MmiBreviorCase) : Bool :=
  (match evalMmiBrevior c with | .affirmativeSentence => true | _ => false) &&
  !c.appealFiledInTime

/-- Z3-synthesized witness `M3_mmi_2015_single_executable_sentence`. -/
def z3WitnessMmiSingleSentence : MmiBreviorCase :=
  { bothSpousesConsent := true
    manifestNullity := true
    bishopMoralCertitude := true
    appealFiledInTime := false }

/-- Kernel replay of `M3_mmi_2015_single_executable_sentence`: an unappealed
first-instance affirmative *processus brevior* sentence is immediately
executable without a double conforming sentence (CCEO c. 1365). -/
theorem z3_witness_mmi_2015_single_executable_sentence :
    evalMmiBrevior z3WitnessMmiSingleSentence = .affirmativeSentence ∧
    mmiSingleSentenceExecutable z3WitnessMmiSingleSentence = true := by
  decide

/-- Universal theorem proving Z3 UNSAT `M3_mmi_2015_brevior_safety_unsat`:
an Eparchial Bishop's *processus brevior* yields an affirmative nullity sentence
if and only if all three cumulative statutory prerequisites hold (CCEO cc. 1369, 1373 §1). -/
theorem mmi_brevior_affirmative_iff_all_three_prerequisites (c : MmiBreviorCase) :
    evalMmiBrevior c = .affirmativeSentence ↔
      (c.bothSpousesConsent = true ∧ c.manifestNullity = true ∧ c.bishopMoralCertitude = true) := by
  cases hb : c.bothSpousesConsent <;> cases hm : c.manifestNullity <;>
    cases hc : c.bishopMoralCertitude <;> simp [evalMmiBrevior, hb, hm, hc]

/-- Universal CCEO c. 1373 §1 remission rule: whenever a *processus brevior* is
admissible yet the Eparchial Bishop does not attain moral certitude, he must
remit the cause to the ordinary process (`Secus causam ad ordinarium tramitem remittat`). -/
theorem mmi_brevior_lack_of_moral_certitude_must_remit (c : MmiBreviorCase)
    (hb : c.bothSpousesConsent = true) (hm : c.manifestNullity = true)
    (hNoCert : c.bishopMoralCertitude = false) :
    evalMmiBrevior c = .remitToOrdinaryProcess := by
  simp [evalMmiBrevior, hb, hm, hNoCert]

/-! ### Eastern Hierarchical Recourse (CCEO cc. 996–1006 vs. CIC cc. 1732–1739) -/

/-- Forum competent to receive hierarchical recourse against an administrative decree. -/
inductive RecourseForum where
  | superiorAuthority
  /-- CCEO c. 1006: `specialem coetum Episcoporum` for recourse against a Patriarch's decree. -/
  | specialGroupOfBishopsC1006
  | romanPontiffDirect
  deriving DecidableEq, Repr, BEq

/-- Administrative recourse scenario mirroring Module 3C. -/
structure HierarchicalRecourseCase where
  calendarDaysRemonstratio : Nat
  usefulDaysRemonstratio : Nat
  calendarDaysRecourse : Nat
  usefulDaysRecourse : Nat
  superiorSeeksEmendation : Bool
  particularLawGrantsEmendation : Bool
  decreeAuthorIsPatriarch : Bool
  deferredToApostolicSee : Bool
  deriving DecidableEq, Repr, BEq

/-- CCEO c. 999 §1: peremptory 10-day *remonstratio* computed continuously (c. 1544 §1). -/
def cceoRemonstratioTimely (r : HierarchicalRecourseCase) : Bool :=
  decide (r.calendarDaysRemonstratio ≤ 10)

/-- CIC c. 1734 §2: peremptory 10 useful days (*tempus utile*, c. 201 §2). -/
def cicRemonstratioTimely (r : HierarchicalRecourseCase) : Bool :=
  decide (r.usefulDaysRemonstratio ≤ 10)

/-- CCEO c. 1001 §1: peremptory 15-day hierarchical recourse deadline. -/
def cceoRecourseTimely (r : HierarchicalRecourseCase) : Bool :=
  decide (r.calendarDaysRecourse ≤ 15)

/-- CCEO c. 1004: superior deciding recourse may NOT emend (`non vero emendare`)
unless particular law of the Church *sui iuris* grants that power. -/
def cceoSuperiorMayEmend (r : HierarchicalRecourseCase) : Bool :=
  !r.superiorSeeksEmendation || r.particularLawGrantsEmendation

/-- CIC c. 1739: superior deciding recourse may emend, subrogate, or obrogate. -/
def cicSuperiorMayEmend (_r : HierarchicalRecourseCase) : Bool := true

/-- CCEO c. 1006 forum routing for administrative recourse against a Patriarch's decree. -/
def cceoRecourseForum (r : HierarchicalRecourseCase) : RecourseForum :=
  if r.deferredToApostolicSee then
    .romanPontiffDirect
  else if r.decreeAuthorIsPatriarch then
    .specialGroupOfBishopsC1006
  else
    .superiorAuthority

/-- Z3-synthesized witness `M3_recourse_time_and_emendation_split`. -/
def z3WitnessRecourseSplit : HierarchicalRecourseCase :=
  { calendarDaysRemonstratio := 11
    usefulDaysRemonstratio := 10
    calendarDaysRecourse := 12
    usefulDaysRecourse := 12
    superiorSeeksEmendation := true
    particularLawGrantsEmendation := false
    decreeAuthorIsPatriarch := true
    deferredToApostolicSee := false }

/-- Kernel replay of `M3_recourse_time_and_emendation_split`: at 11 calendar
days (10 useful days), *remonstratio* is timely in CIC c. 1734 §2 yet barred in
CCEO c. 999 §1; absent particular law, emendation is permitted in CIC c. 1739
yet barred in CCEO c. 1004; and recourse against a Patriarch's decree goes to
the special group of bishops (CCEO c. 1006). -/
theorem z3_witness_recourse_time_and_emendation_split :
    cceoRemonstratioTimely z3WitnessRecourseSplit = false ∧
    cicRemonstratioTimely z3WitnessRecourseSplit = true ∧
    cceoRecourseTimely z3WitnessRecourseSplit = true ∧
    cceoSuperiorMayEmend z3WitnessRecourseSplit = false ∧
    cicSuperiorMayEmend z3WitnessRecourseSplit = true ∧
    cceoRecourseForum z3WitnessRecourseSplit = .specialGroupOfBishopsC1006 := by
  decide

/-- Universal CCEO c. 1004 vs. CIC c. 1739 emendation split: absent particular
law, an Eastern superior seeking to emend a decree acts outside statutory
competence, whereas a Latin superior always holds emendation power. -/
theorem cceo_c1004_no_emendation_without_particular_law (r : HierarchicalRecourseCase)
    (hSeek : r.superiorSeeksEmendation = true)
    (hNoPart : r.particularLawGrantsEmendation = false) :
    cceoSuperiorMayEmend r = false ∧ cicSuperiorMayEmend r = true := by
  simp [cceoSuperiorMayEmend, cicSuperiorMayEmend, hSeek, hNoPart]

/-- Universal CCEO c. 1006 routing theorem: recourse against a Patriarch's
administrative decree is routed to the special group of bishops unless deferred
to the Apostolic See. -/
theorem cceo_c1006_patriarch_decree_special_bishops_group (r : HierarchicalRecourseCase)
    (hPatr : r.decreeAuthorIsPatriarch = true)
    (hNotRome : r.deferredToApostolicSee = false) :
    cceoRecourseForum r = .specialGroupOfBishopsC1006 := by
  simp [cceoRecourseForum, hPatr, hNotRome]

/-! ## Section 4: Eastern Temporal Goods & Patriarchal Alienation Tiers
    (CCEO cc. 152, 1035–1038 vs. CIC cc. 1291–1292) -/

/-- Ownership category of temporal goods proposed for alienation (CCEO c. 1036 §§1–2). -/
inductive AlienationOwnerKind where
  /-- Goods of the eparchy itself (c. 1036 §1 n. 1° / §2 n. 1°). -/
  | eparchyGoods
  /-- Goods of a juridic person subject to the Eparchial Bishop (c. 1036 §1 n. 2° / §2 n. 2°). -/
  | subjectJuridicPerson
  /-- Goods of a juridic person not subject to the Eparchial Bishop (c. 1036 §1 n. 3° / §2 n. 3°). -/
  | nonSubjectJuridicPerson
  deriving DecidableEq, Repr, BEq

/-- Statutory approval tier required for valid alienation of stable patrimony. -/
inductive AlienationTier where
  | belowMinimum
  | eparchialOrdinary
  | patriarchalPermanentSynod
  | patriarchalFullSynod
  | apostolicSeeRequired
  deriving DecidableEq, Repr, BEq

/-- Temporal goods alienation scenario mirroring the 15 symbolic variables of Module 4. -/
structure TemporalGoodsCase where
  minSumUsd : Nat
  maxSumUsd : Nat
  assetValueUsd : Nat
  stablePatrimony : Bool
  isPrecious : Bool
  isExVoto : Bool
  inPatriarchalChurch : Bool
  insidePatriarchalTerritory : Bool
  ownerKind : AlienationOwnerKind
  hadPriorAlienations : Bool
  expressedPriorAlienations : Bool
  /-- Eparchial Bishop + Finance Council + College of Eparchial Consultors (c. 1036 §1 / CIC c. 1292 §1). -/
  hasEparchialConsents : Bool
  /-- Patriarch + Permanent Synod (c. 1036 §2). -/
  hasPatriarchPermanentSynod : Bool
  /-- Patriarch + full Synod of Bishops of the Patriarchal Church (c. 1036 §3). -/
  hasPatriarchFullSynod : Bool
  /-- Consent / license of the Apostolic See (c. 1036 §4 / CIC c. 1292 §2). -/
  hasApostolicSeeConsent : Bool
  deriving DecidableEq, Repr, BEq

/-- Required CCEO statutory consent tier (CCEO c. 1036 §§1–4). -/
def requiredCCEOAlienationTier (t : TemporalGoodsCase) : AlienationTier :=
  if !t.stablePatrimony then
    .belowMinimum
  else if t.inPatriarchalChurch && t.insidePatriarchalTerritory then
    if t.assetValueUsd > 2 * t.maxSumUsd || t.isPrecious || t.isExVoto then
      .patriarchalFullSynod       -- CCEO c. 1036 §3
    else if t.assetValueUsd > t.maxSumUsd then
      .patriarchalPermanentSynod  -- CCEO c. 1036 §2 (up to DOUBLE maxSum!)
    else if t.assetValueUsd ≥ t.minSumUsd then
      .eparchialOrdinary          -- CCEO c. 1036 §1
    else
      .belowMinimum
  else
    -- CCEO c. 1036 §4 ("In ceteris casibus": outside patriarchal territory or non-patriarchal Church)
    if t.assetValueUsd > t.maxSumUsd || t.isPrecious || t.isExVoto then
      .apostolicSeeRequired
    else if t.assetValueUsd ≥ t.minSumUsd then
      .eparchialOrdinary
    else
      .belowMinimum

/-- Required CIC statutory consent tier (CIC c. 1292 §§1–2). -/
def requiredCICAlienationTier (t : TemporalGoodsCase) : AlienationTier :=
  if !t.stablePatrimony then
    .belowMinimum
  else if t.assetValueUsd > t.maxSumUsd || t.isPrecious || t.isExVoto then
    .apostolicSeeRequired
  else if t.assetValueUsd ≥ t.minSumUsd then
    .eparchialOrdinary
  else
    .belowMinimum

/-- CCEO c. 1038 §2 prior-alienation disclosure guard (`pro non datis habentur`). -/
def priorAlienationDisclosureOk (t : TemporalGoodsCase) : Bool :=
  !t.hadPriorAlienations || t.expressedPriorAlienations

/-- CCEO temporal goods alienation validity evaluator (CCEO cc. 1035–1038). -/
def evalCCEOAlienation (t : TemporalGoodsCase) : Validity :=
  if !priorAlienationDisclosureOk t then
    .invalid
  else
    let subjectOk := match t.ownerKind with
      | .subjectJuridicPerson => t.hasEparchialConsents
      | _ => true
    let nonSubjOrEparchialOk := match t.ownerKind with
      | .nonSubjectJuridicPerson => true
      | _ => t.hasEparchialConsents
    match requiredCCEOAlienationTier t with
    | .belowMinimum => .valid
    | .eparchialOrdinary => if t.hasEparchialConsents then .valid else .invalid
    | .patriarchalPermanentSynod =>
        if (t.hasPatriarchPermanentSynod || t.hasPatriarchFullSynod || t.hasApostolicSeeConsent) && subjectOk then
          .valid
        else
          .invalid
    | .patriarchalFullSynod =>
        if (t.hasPatriarchFullSynod || t.hasApostolicSeeConsent) && subjectOk then
          .valid
        else
          .invalid
    | .apostolicSeeRequired =>
        if t.hasApostolicSeeConsent && nonSubjOrEparchialOk then .valid else .invalid

/-- CIC temporal goods alienation validity evaluator (CIC cc. 1291–1292). -/
def evalCICAlienation (t : TemporalGoodsCase) : Validity :=
  if !priorAlienationDisclosureOk t then
    .invalid
  else
    match requiredCICAlienationTier t with
    | .belowMinimum => .valid
    | .eparchialOrdinary => if t.hasEparchialConsents then .valid else .invalid
    | .apostolicSeeRequired =>
        if t.hasApostolicSeeConsent && t.hasEparchialConsents then .valid else .invalid
    | .patriarchalPermanentSynod | .patriarchalFullSynod => .invalid

/-- Base benchmark USCCB-scale eparchial alienation case inside patriarchal
territory (`minSum = $25,000`, `maxSum = $3,500,000`, `2 * maxSum = $7,000,000`)
with eparchial and Patriarch + Permanent Synod consents, without Full Synod or
Apostolic See consent. -/
def benchmarkPatriarchalEparchyCase (val : Nat) : TemporalGoodsCase :=
  { minSumUsd := 25000
    maxSumUsd := 3500000
    assetValueUsd := val
    stablePatrimony := true
    isPrecious := false
    isExVoto := false
    inPatriarchalChurch := true
    insidePatriarchalTerritory := true
    ownerKind := .eparchyGoods
    hadPriorAlienations := false
    expressedPriorAlienations := false
    hasEparchialConsents := true
    hasPatriarchPermanentSynod := true
    hasPatriarchFullSynod := false
    hasApostolicSeeConsent := false }

/-- Kernel replay of Z3 `Optimize()` lower boundary (`$3,500,001 = maxSum + 1`)
of `M4_patriarchal_double_max_autonomous_band`. -/
theorem z3_witness_patriarchal_autonomous_band_lower_bound :
    evalCCEOAlienation (benchmarkPatriarchalEparchyCase 3500001) = .valid ∧
    evalCICAlienation (benchmarkPatriarchalEparchyCase 3500001) = .invalid ∧
    requiredCCEOAlienationTier (benchmarkPatriarchalEparchyCase 3500001) = .patriarchalPermanentSynod ∧
    requiredCICAlienationTier (benchmarkPatriarchalEparchyCase 3500001) = .apostolicSeeRequired := by
  decide

/-- Kernel replay of Z3 `Optimize()` upper boundary (`$7,000,000 = 2 * maxSum`)
of `M4_patriarchal_double_max_autonomous_band`. -/
theorem z3_witness_patriarchal_autonomous_band_upper_bound :
    evalCCEOAlienation (benchmarkPatriarchalEparchyCase 7000000) = .valid ∧
    evalCICAlienation (benchmarkPatriarchalEparchyCase 7000000) = .invalid ∧
    requiredCCEOAlienationTier (benchmarkPatriarchalEparchyCase 7000000) = .patriarchalPermanentSynod := by
  decide

/-- Kernel replay of Z3 `Optimize()` escalation boundary (`$7,000,001 = 2 * maxSum + 1`)
of `M4_double_max_full_synod_escalation_boundary`: Permanent Synod alone is now
insufficient; CCEO c. 1036 §3 requires the full Synod of Bishops. -/
theorem z3_witness_double_max_full_synod_escalation_boundary :
    evalCCEOAlienation (benchmarkPatriarchalEparchyCase 7000001) = .invalid ∧
    requiredCCEOAlienationTier (benchmarkPatriarchalEparchyCase 7000001) = .patriarchalFullSynod := by
  decide

/-- Kernel replay of `M4_above_double_full_synod_valid_vs_cic_holy_see`: at
`$7,000,001` inside patriarchal territory, adding full Synod of Bishops consent
validly authorizes alienation without Apostolic See consent (CCEO c. 1036 §3),
whereas CIC c. 1292 §2 remains invalid without Holy See license. -/
theorem z3_witness_above_double_full_synod_valid_vs_cic_holy_see :
    let t := { benchmarkPatriarchalEparchyCase 7000001 with hasPatriarchFullSynod := true }
    evalCCEOAlienation t = .valid ∧ evalCICAlienation t = .invalid := by
  decide

/-- Kernel replay of `M4_diaspora_c1036_4_holy_see_required`: for an Eastern
Patriarchal Church eparchy OUTSIDE patriarchal territory, a `$5,000,000`
alienation is invalid even with both Permanent Synod and full Synod consents
absent Apostolic See consent (CCEO c. 1036 §4). -/
theorem z3_witness_diaspora_c1036_4_holy_see_required :
    let t := { benchmarkPatriarchalEparchyCase 5000000 with
      insidePatriarchalTerritory := false
      hasPatriarchFullSynod := true }
    evalCCEOAlienation t = .invalid ∧
    requiredCCEOAlienationTier t = .apostolicSeeRequired ∧
    evalCICAlienation t = .invalid := by
  decide

/-- Kernel replay of Z3 `Optimize()` `M4_ex_voto_sub_threshold_trigger`: even a
`$1` ex-voto asset triggers full Synod consent inside patriarchal territory
(CCEO c. 1036 §3) and Apostolic See consent in CIC (c. 1292 §2). -/
theorem z3_witness_ex_voto_sub_threshold_trigger :
    let t := { benchmarkPatriarchalEparchyCase 1 with isExVoto := true }
    evalCCEOAlienation t = .invalid ∧
    requiredCCEOAlienationTier t = .patriarchalFullSynod ∧
    evalCICAlienation t = .invalid := by
  decide

/-- Universal exact arithmetic band theorem (CCEO c. 1036 §2 vs. CIC c. 1292 §2):
for EVERY threshold pair `0 < minSum < maxSum` and EVERY asset value `val` in
the exact half-open double-maximum band `maxSum < val ∧ val ≤ 2 * maxSum`,
an ordinary eparchial stable-patrimony alienation inside patriarchal territory
with eparchial + Patriarch/Permanent Synod consent (and without Full Synod or
Apostolic See consent) is ALWAYS valid under CCEO c. 1036 §2 and ALWAYS invalid
under CIC c. 1292 §2. -/
theorem patriarchal_autonomous_band_universal_exact
    (minSum maxSum val : Nat)
    (hLo : maxSum < val) (hHi : val ≤ 2 * maxSum) :
    let t : TemporalGoodsCase :=
      { minSumUsd := minSum
        maxSumUsd := maxSum
        assetValueUsd := val
        stablePatrimony := true
        isPrecious := false
        isExVoto := false
        inPatriarchalChurch := true
        insidePatriarchalTerritory := true
        ownerKind := .eparchyGoods
        hadPriorAlienations := false
        expressedPriorAlienations := false
        hasEparchialConsents := true
        hasPatriarchPermanentSynod := true
        hasPatriarchFullSynod := false
        hasApostolicSeeConsent := false }
    evalCCEOAlienation t = .valid ∧ evalCICAlienation t = .invalid := by
  have hNotGt2 : ¬ (val > 2 * maxSum) := by omega
  have hGtMax : val > maxSum := by omega
  simp [evalCCEOAlienation, evalCICAlienation, priorAlienationDisclosureOk,
    requiredCCEOAlienationTier, requiredCICAlienationTier, hNotGt2, hGtMax]

/-- Universal endpoint sharpness theorem: for EVERY `0 < minSum < maxSum`, at
`val = maxSum` both Codes validate with eparchial consents alone (CCEO c. 1036 §1
↔ CIC c. 1292 §1), while at `val = 2 * maxSum + 1` Permanent Synod consent alone
fails inside patriarchal territory (CCEO c. 1036 §3). -/
theorem patriarchal_autonomous_band_sharpness
    (minSum maxSum : Nat) (hMinLtMax : minSum < maxSum) :
    let mk (v : Nat) : TemporalGoodsCase :=
      { minSumUsd := minSum
        maxSumUsd := maxSum
        assetValueUsd := v
        stablePatrimony := true
        isPrecious := false
        isExVoto := false
        inPatriarchalChurch := true
        insidePatriarchalTerritory := true
        ownerKind := .eparchyGoods
        hadPriorAlienations := false
        expressedPriorAlienations := false
        hasEparchialConsents := true
        hasPatriarchPermanentSynod := true
        hasPatriarchFullSynod := false
        hasApostolicSeeConsent := false }
    (evalCCEOAlienation (mk maxSum) = .valid ∧ evalCICAlienation (mk maxSum) = .valid) ∧
    evalCCEOAlienation (mk (2 * maxSum + 1)) = .invalid := by
  have hGe : maxSum ≥ minSum := by omega
  have hNotGtMax : ¬ (maxSum > maxSum) := by omega
  have hNotGt2Max : ¬ (maxSum > 2 * maxSum) := by omega
  have hGt2 : 2 * maxSum + 1 > 2 * maxSum := by omega
  simp [evalCCEOAlienation, evalCICAlienation, priorAlienationDisclosureOk,
    requiredCCEOAlienationTier, requiredCICAlienationTier, hGe, hNotGtMax, hNotGt2Max, hGt2]

/-- Universal theorem proving Z3 UNSAT
`M4_inside_territory_above_double_or_precious_full_synod_unsat`: for ANY
thresholds and ANY stable patrimony inside patriarchal territory, if value
exceeds `2 * maxSum` or the asset is precious/ex-voto, alienation without full
Synod of Bishops (or Apostolic See) consent is ALWAYS invalid (CCEO c. 1036 §3). -/
theorem inside_territory_above_double_or_special_requires_full_synod_universal
    (t : TemporalGoodsCase)
    (hStable : t.stablePatrimony = true)
    (hPatr : t.inPatriarchalChurch = true)
    (hTerr : t.insidePatriarchalTerritory = true)
    (hTrig : t.assetValueUsd > 2 * t.maxSumUsd ∨ t.isPrecious = true ∨ t.isExVoto = true)
    (hNoFull : t.hasPatriarchFullSynod = false)
    (hNoRome : t.hasApostolicSeeConsent = false) :
    evalCCEOAlienation t = .invalid := by
  have hCond : (decide (t.assetValueUsd > 2 * t.maxSumUsd) || t.isPrecious || t.isExVoto) = true := by
    rcases hTrig with hgt | hp | he
    · simp [hgt]
    · simp [hp]
    · simp [he]
  have hTier : requiredCCEOAlienationTier t = .patriarchalFullSynod := by
    unfold requiredCCEOAlienationTier
    simp [hStable, hPatr, hTerr, hCond]
  unfold evalCCEOAlienation
  cases hd : priorAlienationDisclosureOk t
  · simp
  · simp [hTier, hNoFull, hNoRome]

/-- Universal theorem proving Z3 UNSAT
`M4_outside_territory_holy_see_mandatory_unsat`: for ANY thresholds and ANY
stable patrimony outside patriarchal territory (or in a non-patriarchal Eastern
Church *sui iuris*), if value exceeds `maxSum` or the asset is precious/ex-voto,
alienation without Apostolic See consent is ALWAYS invalid (CCEO c. 1036 §4). -/
theorem outside_territory_above_max_or_special_requires_apostolic_see_universal
    (t : TemporalGoodsCase)
    (hStable : t.stablePatrimony = true)
    (hOutside : (t.inPatriarchalChurch && t.insidePatriarchalTerritory) = false)
    (hTrig : t.assetValueUsd > t.maxSumUsd ∨ t.isPrecious = true ∨ t.isExVoto = true)
    (hNoRome : t.hasApostolicSeeConsent = false) :
    evalCCEOAlienation t = .invalid := by
  have hCond : (decide (t.assetValueUsd > t.maxSumUsd) || t.isPrecious || t.isExVoto) = true := by
    rcases hTrig with hgt | hp | he
    · simp [hgt]
    · simp [hp]
    · simp [he]
  have hTier : requiredCCEOAlienationTier t = .apostolicSeeRequired := by
    unfold requiredCCEOAlienationTier
    simp [hStable, hOutside, hCond]
  unfold evalCCEOAlienation
  cases hd : priorAlienationDisclosureOk t
  · simp
  · simp [hTier, hNoRome]

/-- Universal theorem proving Z3 UNSAT
`M4_c1038_2_prior_alienation_disclosure_unsat` (CCEO c. 1038 §2): omitting
prior alienations when requesting consent ALWAYS invalidates the alienation in
both Codes regardless of every authority consent obtained. -/
theorem c1038_2_omitted_prior_alienations_always_invalid (t : TemporalGoodsCase)
    (hHad : t.hadPriorAlienations = true)
    (hOmit : t.expressedPriorAlienations = false) :
    evalCCEOAlienation t = .invalid ∧ evalCICAlienation t = .invalid := by
  simp [evalCCEOAlienation, evalCICAlienation, priorAlienationDisclosureOk, hHad, hOmit]

/-! ## Master Four-Domain Comparative Witness Theorem -/

/-- Master existential synthesis theorem simultaneously certifying all four
Z3-synthesized CCEO 1990 vs. CIC 1983 core institutional splits inside Lean 4's
kernel:
1. Infant Holy Communion liceity split (CCEO c. 710 vs. CIC c. 913 §1);
2. Patriarchal marriage dispensation advantage on conjugicide & pontifical-right
   congregation vows (CCEO c. 795 §2 vs. CIC c. 1078 §2);
3. 3rd-instance appeal routing split (Patriarchal Ordinary Tribunal CCEO c. 1063
   §3 vs. Roman Rota CIC c. 1444 §1 n. 2°);
4. Autonomous double-maximum temporal goods alienation band `(maxSum, 2 * maxSum]`
   (Patriarch + Permanent Synod CCEO c. 1036 §2 vs. Apostolic See CIC c. 1292 §2). -/
theorem eastern_core_four_domain_divergence_summary :
    (∃ c : InitiationCase,
      evalCCEOEucharist c = ActOutcome.validLicit ∧
      evalCICEucharist c = ActOutcome.validIllicit) ∧
    (∃ imp : CoreImpediment,
      cceoCanDispenseImpediment imp .patriarchOrMajorArchbp false true true = true ∧
      cicCanDispenseImpediment imp .localHierarchOrOrdinary false = false) ∧
    (∃ a : AppealRoutingCase,
      a.instanceLevel = 3 ∧
      routeCCEOAppeal a = .patriarchalOrdinaryTribunal ∧
      routeCICAppeal a = .romanRotaOrApostolicSee) ∧
    (∃ t : TemporalGoodsCase,
      t.maxSumUsd < t.assetValueUsd ∧ t.assetValueUsd ≤ 2 * t.maxSumUsd ∧
      evalCCEOAlienation t = .valid ∧ evalCICAlienation t = .invalid) := by
  refine ⟨⟨z3WitnessInfantEucharistOrdinary, by decide⟩,
          ⟨.conjugicide, by decide⟩,
          ⟨z3WitnessThirdInstanceSplit, by decide⟩,
          ⟨benchmarkPatriarchalEparchyCase 3500001, by decide⟩⟩

end CanonLaw.EasternCodeCore
