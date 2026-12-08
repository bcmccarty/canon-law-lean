import CanonLaw.Basic

/-!
# Comparative Latin & Eastern Canon Law Beyond Marriage (`CanonLaw.EasternCodeDivergences`)

Independent per-code statutory formalization and exhaustive comparative divergence
finder contrasting the **1983 Latin Code of Canon Law** (*Codex Iuris Canonici*,
CIC, including the 2021 revised Book VI *Pascite Gregem Dei*) against the
**1990 Code of Canons of the Eastern Churches** (*Codex Canonum Ecclesiarum
Orientalium*, CCEO) across four landmark non-matrimonial domains:

1. **Penal Law — Zero *Latae Sententiae* Penalties in CCEO**
   (CCEO cc. 1408, 1436 §1, 1437, 1442, 1450 §2, 1456 §1, 1459 §1 vs.
   CIC 2021 cc. 1314, 1364 §1, 1382 §1, 1386 §1, 1387, 1397 §2):
   Unlike CIC 2021, which attaches automatic (*latae sententiae*) excommunication
   to grave delicts, the CCEO abolished all *latae sententiae* penalties; every
   Eastern canonical penalty binds only after imposition by sentence or decree
   (CCEO c. 1408).
2. **Sacraments of Initiation — Presbyter as Ordinary Minister of Chrismation**
   (CCEO cc. 694–696 vs. CIC cc. 882–883):
   In the Eastern Churches, a presbyter is the ordinary minister of Chrismation
   with Holy Myron and validly and licitly confers it jointly with infant Baptism
   (CCEO cc. 694–695), validly even for Latin faithful (CCEO c. 696 §1); in the
   Latin Church, the bishop is the ordinary minister and a presbyter lacking
   special faculty confers infant Confirmation invalidly outside danger of death
   (CIC c. 882). Both Codes converge in danger of death (CIC c. 883 n. 3°).
3. **Clerical Celibacy & Married Priesthood**
   (CCEO cc. 180 n. 3°, 373, 758 §3 vs. CIC cc. 277 §1, 378 §1, 1042 n. 1°):
   In CIC, a married man faces a simple impediment to presbyteral ordination
   (with an express exception only for the permanent diaconate, c. 1042 n. 1°);
   in CCEO, married men may be validly and licitly ordained to the diaconate and
   presbyterate according to the particular law of their Church *sui iuris*
   (CCEO cc. 373, 758 §3), while the **episcopate** remains strictly reserved to
   celibates in **both** Codes (CCEO c. 180 n. 3°, CIC cc. 378 §1, 1042 n. 1°).
4. **Supra-Diocesan Governance — Patriarchal Synod vs. Latin Episcopal Conference**
   (CCEO cc. 43, 63, 76, 110 §§1–3, 181 §§1–2 vs. CIC cc. 331, 377 §1, 455 §§1–2):
   The Synod of Bishops of a Patriarchal Church elects its Patriarch (CCEO c. 63),
   elects bishops within patriarchal territory (CCEO c. 181 §1), legislates directly
   for its Church *sui iuris* (CCEO c. 110 §1), and exercises tribunal authority
   (CCEO c. 110 §2); a Latin Episcopal Conference cannot elect bishops (papal
   appointment, CIC c. 377 §1) and its general decrees require a two-thirds vote
   plus Apostolic See *recognitio* (CIC c. 455 §2). Both Codes uphold papal
   primacy and mandatory ecclesiastical communion with the Roman Pontiff
   (CCEO cc. 43, 76 ↔ CIC c. 331).

Pure Lean 4 standard library; zero `sorry`, zero `admit`, zero custom axioms,
zero `native_decide`/`unsafe`/`partial`, zero warnings.
-/

namespace CanonLaw.EasternCodeDivergences

open CanonLaw

/-- Constructive decidable list membership using only `DecidableEq`. -/
private def memB [DecidableEq α] (a : α) : List α → Bool
  | [] => false
  | x :: xs => decide (a = x) || memB a xs

private theorem mem_of_memB [DecidableEq α] {a : α} {l : List α} (h : memB a l = true) :
    a ∈ l := by
  induction l with
  | nil => simp [memB] at h
  | cons x xs ih =>
    simp [memB] at h
    rcases h with rfl | hxs
    · exact List.mem_cons_self
    · exact List.mem_cons_of_mem x (ih hxs)

/-! ## Verbatim Latin Statutory Traceability -/

/-- Verbatim Latin statutory citation record for comparative audit traceability. -/
structure ComparativeLatinSource where
  code : String
  canonRef : String
  latinText : String
  deriving DecidableEq, Repr, BEq

/-- Verbatim official Latin texts of key CCEO 1990 and CIC 1983/2021 canons
formalized in this comparative module. -/
def comparativeLatinSources : List ComparativeLatinSource :=
  [ { code := "CCEO 1990"
      canonRef := "c. 1408"
      latinText := "Poena reum non obligat nisi postquam sententia vel decreto irrogata est, salvo iure Romani Pontificis vel Concilii Oecumenici aliter statuendi." }
  , { code := "CIC 2021 (Pascite Gregem Dei)"
      canonRef := "c. 1314"
      latinText := "Plerumque poena est ferendae sententiae, ita ut reum non teneat, nisi postquam irrogata sit; est autem latae sententiae, ita ut in eam incurratur ipso facto commissi delicti, si lex vel praeceptum id expresse statuat." }
  , { code := "CCEO 1990"
      canonRef := "c. 694"
      latinText := "Secundum traditionem Ecclesiarum orientalium chrismatio sancti myri administratur a presbytero sive una cum baptismo sive separatim." }
  , { code := "CCEO 1990"
      canonRef := "c. 696 §1"
      latinText := "Omnes presbyteri Ecclesiarum orientalium hoc sacramentum valide administrare possunt sive una cum baptismo sive separatim omnibus christifidelibus cuiusvis Ecclesiae sui iuris etiam Ecclesiae latinae." }
  , { code := "CCEO 1990"
      canonRef := "c. 373"
      latinText := "Caelibatus clericorum propter regnum coelorum delectus et sacerdotio tam congruus ubique permagni faciendus est, prout fert universae Ecclesiae traditio; item status clericorum matrimonio iunctorum praxi Ecclesiae primaevae et Ecclesiarum orientalium per saecula sancitus in honore habendus est." }
  , { code := "CCEO 1990"
      canonRef := "c. 180 n. 3°"
      latinText := "Ut quis idoneus ad episcopatum habeatur, requiritur, ut sit: ... 3° vinculo matrimonii non ligatus." }
  , { code := "CIC 1983"
      canonRef := "c. 1042 n. 1°"
      latinText := "Sunt a recipiendis ordinibus simpliciter impediti: 1° vir uxorem habens, nisi ad diaconatum permanentem legitime destinetur." }
  , { code := "CCEO 1990"
      canonRef := "c. 43"
      latinText := "Ecclesiae Romanae Episcopus ... vi muneris sui suprema, plena, immediata et universali in Ecclesia gaudet potestate ordinaria, quam semper libere exercere potest." }
  , { code := "CCEO 1990"
      canonRef := "c. 110 §1"
      latinText := "Synodo Episcoporum Ecclesiae patriarchalis exclusive competit leges ferre pro tota Ecclesia patriarchali, quae vim habent ad normam can. 150, §§ 2 et 3." }
  , { code := "CCEO 1990"
      canonRef := "c. 181 §1"
      latinText := "Episcopi intra fines territorii Ecclesiae patriarchalis ad sedem episcopalem vacantem vel ad aliud munus implendum nominantur per electionem canonicam ad normam cann. 947-957." }
  ]

/-! ## 1. Penal Law — Zero *Latae Sententiae* Penalties in CCEO
    (CCEO cc. 1408, 1436 §1, 1437, 1442, 1450 §2, 1456 §1, 1459 §1 vs.
    CIC 2021 cc. 1314, 1364 §1, 1382 §1, 1386 §1, 1387, 1397 §2) -/

/-- Five canonical grave delicts common to both the 2021 revised Book VI of CIC
and Title XXVII of CCEO. -/
inductive SharedGraveDelict where
  /-- CIC 2021 c. 1364 §1 vs. CCEO cc. 1436 §1 (heresy/apostasy), 1437 (schism). -/
  | heresyApostasySchism
  /-- CIC 2021 c. 1397 §2 vs. CCEO c. 1450 §2. -/
  | procuredAbortion
  /-- CIC 2021 c. 1386 §1 vs. CCEO c. 1456 §1. -/
  | directSealViolation
  /-- CIC 2021 c. 1387 vs. CCEO c. 1459 §1. -/
  | episcopalConsecrationWithoutMandate
  /-- CIC 2021 c. 1382 §1 vs. CCEO c. 1442. -/
  | eucharistDesecration
  deriving DecidableEq, Repr, BEq

/-- Exhaustive enumeration of all 5 shared grave delicts. -/
def allSharedGraveDelicts : List SharedGraveDelict :=
  [ .heresyApostasySchism
  , .procuredAbortion
  , .directSealViolation
  , .episcopalConsecrationWithoutMandate
  , .eucharistDesecration ]

/-- Mode of incurring a canonical penalty (CIC c. 1314 vs. CCEO c. 1408). -/
inductive CodePenaltyMode where
  /-- Incurred *ipso facto* upon commission of the delict (CIC c. 1314). -/
  | lataeSententiae
  /-- Binds ONLY after formal imposition by judicial sentence or administrative
  decree (CIC c. 1314; universal rule of CCEO c. 1408). -/
  | ferendaeSententiae
  deriving DecidableEq, Repr, BEq

/-- Exact 2021 Book VI CIC canon number for each shared grave delict. -/
def cicDelictCanon : SharedGraveDelict → Nat
  | .heresyApostasySchism => 1364
  | .procuredAbortion => 1397
  | .directSealViolation => 1386
  | .episcopalConsecrationWithoutMandate => 1387
  | .eucharistDesecration => 1382

/-- Exact CCEO Title XXVII canon number for each shared grave delict
(c. 1436 for heresy/apostasy alongside c. 1437 for schism). -/
def cceoDelictCanon : SharedGraveDelict → Nat
  | .heresyApostasySchism => 1436
  | .procuredAbortion => 1450
  | .directSealViolation => 1456
  | .episcopalConsecrationWithoutMandate => 1459
  | .eucharistDesecration => 1442

/-- Independent **CIC 2021** penal mode encoder (cc. 1314, 1364 §1, 1382 §1,
1386 §1, 1387, 1397 §2): all five shared grave delicts carry *latae sententiae*
excommunication. -/
def cicPenaltyMode : SharedGraveDelict → CodePenaltyMode
  | .heresyApostasySchism => .lataeSententiae
  | .procuredAbortion => .lataeSententiae
  | .directSealViolation => .lataeSententiae
  | .episcopalConsecrationWithoutMandate => .lataeSententiae
  | .eucharistDesecration => .lataeSententiae

/-- Independent **CCEO 1990** penal mode encoder (cc. 1408, 1436 §1, 1437, 1442,
1450 §2, 1456 §1, 1459 §1): CCEO deliberately abolished all *latae sententiae*
penalties; every penalty in Title XXVII is strictly *ferendae sententiae*. -/
def cceoPenaltyMode : SharedGraveDelict → CodePenaltyMode
  | .heresyApostasySchism => .ferendaeSententiae
  | .procuredAbortion => .ferendaeSententiae
  | .directSealViolation => .ferendaeSententiae
  | .episcopalConsecrationWithoutMandate => .ferendaeSententiae
  | .eucharistDesecration => .ferendaeSententiae

/-- Returns `true` iff a fully imputable adult Latin offender incurs an automatic
(*latae sententiae*) excommunication *before* any judicial sentence or decree. -/
def cicPenalAutomatic (d : SharedGraveDelict) (sentenceOrDecreeIssued : Bool) : Bool :=
  match cicPenaltyMode d with
  | .lataeSententiae => true
  | .ferendaeSententiae => sentenceOrDecreeIssued

/-- Returns `true` iff a fully imputable adult Eastern offender incurs major
excommunication under CCEO c. 1408 (strictly requires `sentenceOrDecreeIssued = true`). -/
def cceoPenalAutomatic (d : SharedGraveDelict) (sentenceOrDecreeIssued : Bool) : Bool :=
  match cceoPenaltyMode d with
  | .lataeSententiae => true
  | .ferendaeSententiae => sentenceOrDecreeIssued

/-- **Universal Eastern Penal Invariant (CCEO c. 1408):** No delict in the Eastern
Code ever imposes a *latae sententiae* penalty; absent a formal judicial sentence
or administrative decree, no Eastern Catholic incurs a penalty automatically. -/
theorem cceo_never_imposes_latae_sententiae (d : SharedGraveDelict) :
    cceoPenaltyMode d = .ferendaeSententiae ∧
    cceoPenalAutomatic d false = false := by
  cases d <;> simp [cceoPenaltyMode, cceoPenalAutomatic]

/-- **Exhaustive Penal Divergence Theorem (CIC 2021 vs. CCEO 1990):** For EVERY
one of the 5 shared grave delicts, before any sentence or decree is issued, the
Latin offender automatically incurs *latae sententiae* excommunication (`true`),
whereas the Eastern offender incurs NO automatic penalty (`false`) under CCEO c. 1408;
once a formal sentence or decree is issued, BOTH Codes bind the offender (`true`). -/
theorem same_delict_automatic_for_latin_not_for_eastern (d : SharedGraveDelict) :
    cicPenalAutomatic d false = true ∧
    cceoPenalAutomatic d false = false ∧
    cicPenalAutomatic d true = true ∧
    cceoPenalAutomatic d true = true := by
  cases d <;> decide

/-! ## 2. Sacraments of Initiation — Presbyter as Ordinary Minister of Chrismation
    (CCEO cc. 694–696 vs. CIC cc. 882–883) -/

/-- Minister attempting to confer Confirmation / Chrismation with Holy Myron. -/
inductive ChrismationMinister where
  | bishop
  | presbyter
  deriving DecidableEq, Repr, BEq

/-- Recipient age/initiation stage relevant to Confirmation / Chrismation faculties
(CIC c. 883 n. 2° vs. CCEO c. 695 §1). -/
inductive RecipientInitiationStage where
  /-- Infant Baptism (under age 7): Latin presbyter lacks c. 883 n. 2° ipso iure
  faculty, whereas Eastern presbyter confers Chrismation jointly with Baptism by
  ordinary right (CCEO cc. 694–695). -/
  | infantAtBaptism
  /-- Adult or child beyond infancy receiving Baptism or reception into full
  communion (CIC c. 883 n. 2° grants faculty by law to the Latin presbyter). -/
  | adultAtBaptismOrReception
  deriving DecidableEq, Repr, BEq

/-- Complete scenario comparing Confirmation (CIC cc. 882–883) and Chrismation
with Holy Myron (CCEO cc. 694–696), assuming proper matter (consecrated chrism/myron),
proper form, right intention, and an unconfirmed baptized recipient. -/
structure ChrismationScenario where
  minister : ChrismationMinister
  stage : RecipientInitiationStage
  inDangerOfDeath : Bool
  /-- Special episcopal delegation/faculty (relevant to Latin presbyter, CIC c. 882). -/
  hasSpecialFaculty : Bool
  /-- Whether the recipient belongs to the minister's own Church *sui iuris*
  (governs liceity for Eastern presbyters under CCEO c. 696 §3). -/
  sameSuiIurisChurch : Bool
  deriving DecidableEq, Repr, BEq

/-- Independent **CIC 1983 (cc. 882–883)** evaluator for Confirmation:
- **Bishop** (c. 882): ordinary minister — always valid; licit for own Church/subjects.
- **Presbyter** (cc. 882–883): valid ONLY if in danger of death (c. 883 n. 3°),
  baptizing/receiving a person beyond infancy (c. 883 n. 2°), or possessing
  special faculty from law/competent authority (c. 882); otherwise **INVALID**! -/
def evalCICConfirmation (s : ChrismationScenario) : ActOutcome :=
  match s.minister with
  | .bishop =>
    if s.sameSuiIurisChurch || s.inDangerOfDeath then
      ActOutcome.validLicit
    else
      ActOutcome.validIllicit
  | .presbyter =>
    let hasFaculty :=
      s.inDangerOfDeath ||
      s.hasSpecialFaculty ||
      (s.stage = .adultAtBaptismOrReception)
    if hasFaculty then
      if s.sameSuiIurisChurch || s.inDangerOfDeath then
        ActOutcome.validLicit
      else
        ActOutcome.validIllicit
    else
      ActOutcome.invalidIllicit

/-- Independent **CCEO 1990 (cc. 694–696)** evaluator for Chrismation with Holy Myron:
- Both **bishop** and **presbyter** are valid ministers for ALL Christian faithful
  of any *sui iuris* Church, including Latin Catholics, jointly with infant Baptism
  or separately (CCEO cc. 694, 695 §1, 696 §1).
- Licitly administered to faithful of the minister's own Church *sui iuris* (or in
  danger of death, CCEO c. 696 §3). -/
def evalCCEOChrismation (s : ChrismationScenario) : ActOutcome :=
  if s.sameSuiIurisChurch || s.inDangerOfDeath then
    ActOutcome.validLicit
  else
    ActOutcome.validIllicit

/-- **Core Sacramental Divergence (CCEO cc. 694–695 vs. CIC c. 882):**
Outside danger of death and without special episcopal faculty, a presbyter
conferring Confirmation/Chrismation jointly with infant Baptism acts **VALIDLY and
LICITLY** under CCEO cc. 694–695, yet **INVALIDLY** under CIC c. 882! -/
theorem priest_infant_chrismation_valid_in_cceo_invalid_in_cic :
    let s : ChrismationScenario := {
      minister := .presbyter
      stage := .infantAtBaptism
      inDangerOfDeath := false
      hasSpecialFaculty := false
      sameSuiIurisChurch := true
    }
    evalCCEOChrismation s = ActOutcome.validLicit ∧
    evalCICConfirmation s = ActOutcome.invalidIllicit := by
  decide

/-- **Cross-Rite Validity Yet Illiceity (CCEO c. 696 §§1, 3 vs. CIC c. 882):**
An Eastern presbyter chrismating a Latin infant outside danger of death without
special faculty acts **VALIDLY yet ILLICITLY** under CCEO c. 696 §§1, 3, whereas
a Latin presbyter in the symmetric position acts **INVALIDLY** under CIC c. 882. -/
theorem eastern_priest_chrismating_other_rite_infant_valid_yet_illicit :
    let s : ChrismationScenario := {
      minister := .presbyter
      stage := .infantAtBaptism
      inDangerOfDeath := false
      hasSpecialFaculty := false
      sameSuiIurisChurch := false
    }
    evalCCEOChrismation s = ActOutcome.validIllicit ∧
    evalCICConfirmation s = ActOutcome.invalidIllicit := by
  decide

/-- **Danger-of-Death Sacramental Parity (CIC c. 883 n. 3° ↔ CCEO cc. 694–696):**
In danger of death, BOTH Codes agree identically: every presbyter (or bishop)
confers Confirmation / Chrismation **VALIDLY and LICITLY**, regardless of infant
stage, special faculty, or ritual Church. -/
theorem chrismation_danger_of_death_parity (s : ChrismationScenario)
    (hd : s.inDangerOfDeath = true) :
    evalCICConfirmation s = ActOutcome.validLicit ∧
    evalCCEOChrismation s = ActOutcome.validLicit := by
  cases s with
  | mk m st d fac same =>
    subst hd
    cases m <;> simp [evalCICConfirmation, evalCCEOChrismation]

/-- **Episcopal Minister Parity (CIC c. 882 ↔ CCEO cc. 694–696):**
When the minister is a bishop, BOTH Codes produce the exact same validity and
liceity outcome across every scenario. -/
theorem chrismation_bishop_parity (s : ChrismationScenario)
    (hb : s.minister = .bishop) :
    evalCICConfirmation s = evalCCEOChrismation s := by
  cases s with
  | mk m st d fac same =>
    subst hb
    simp [evalCICConfirmation, evalCCEOChrismation]

/-! ## 3. Clerical Celibacy & Married Priesthood
    (CCEO cc. 180 n. 3°, 373, 758 §3 vs. CIC cc. 277 §1, 378 §1, 1042 n. 1°) -/

/-- Marital state of a male candidate for sacred ordination. -/
inductive CandidateMaritalState where
  | celibate
  | married
  deriving DecidableEq, Repr, BEq

/-- Target sacred order grade distinguishing permanent from transitional diaconate
(crucial for the CIC c. 1042 n. 1° exception!). -/
inductive OrdinationTarget where
  | permanentDiaconate
  | transitionalDiaconate
  | presbyterate
  | episcopate
  deriving DecidableEq, Repr, BEq

/-- Scenario evaluating whether a canonically qualified, baptized male candidate
is impeded by marital state from receiving `target` under universal law (absent an
extraordinary papal dispensation). -/
structure ClericalOrdinationScenario where
  maritalState : CandidateMaritalState
  target : OrdinationTarget
  /-- CCEO c. 758 §3: Whether the particular law of the Eastern Church *sui iuris*
  (and applicable Apostolic See norms) admits married candidates to diaconate/presbyterate. -/
  easternParticularLawPermitsMarried : Bool
  deriving DecidableEq, Repr, BEq

/-- Independent **CIC 1983 (cc. 277 §1, 378 §1, 1042 n. 1°)** licit admission check:
- Celibate candidates face no marital impediment for any grade.
- Married candidates are barred by simple impediment (c. 1042 n. 1°) from
  transitional diaconate, presbyterate, and episcopate, EXCEPT when lawfully
  destined for the **permanent diaconate** (`nisi ad diaconatum permanentem legitime destinetur`). -/
def cicAllowsOrdinationByMaritalState (s : ClericalOrdinationScenario) : Bool :=
  match s.maritalState, s.target with
  | .celibate, _ => true
  | .married, .permanentDiaconate => true
  | .married, .transitionalDiaconate => false
  | .married, .presbyterate => false
  | .married, .episcopate => false

/-- Independent **CCEO 1990 (cc. 180 n. 3°, 373, 758 §3)** licit admission check:
- Celibate candidates face no marital impediment for any grade.
- Married candidates may be admitted to the permanent diaconate, transitional
  diaconate, and **presbyterate** in accordance with the particular law of their
  Church *sui iuris* (CCEO cc. 373, 758 §3).
- Married candidates are **strictly barred from the episcopate** (CCEO c. 180 n. 3°:
  *vinculo matrimonii non ligatus*). -/
def cceoAllowsOrdinationByMaritalState (s : ClericalOrdinationScenario) : Bool :=
  match s.maritalState, s.target with
  | .celibate, _ => true
  | .married, .permanentDiaconate => s.easternParticularLawPermitsMarried
  | .married, .transitionalDiaconate => s.easternParticularLawPermitsMarried
  | .married, .presbyterate => s.easternParticularLawPermitsMarried
  | .married, .episcopate => false

/-- **Married Priesthood Divergence (CCEO cc. 373, 758 §3 vs. CIC cc. 277 §1, 1042 n. 1°):**
When Eastern particular law permits married clergy, a married man is barred from
transitional diaconate and presbyteral ordination in CIC (`false`), yet admitted
in CCEO (`true`). -/
theorem married_man_presbyterate_divergence :
    cicAllowsOrdinationByMaritalState ⟨.married, .presbyterate, true⟩ = false ∧
    cceoAllowsOrdinationByMaritalState ⟨.married, .presbyterate, true⟩ = true ∧
    cicAllowsOrdinationByMaritalState ⟨.married, .transitionalDiaconate, true⟩ = false ∧
    cceoAllowsOrdinationByMaritalState ⟨.married, .transitionalDiaconate, true⟩ = true := by
  decide

/-- **Permanent Diaconate Convergence (CIC c. 1042 n. 1° ↔ CCEO cc. 373, 758 §3):**
Both Codes admit married men to the permanent diaconate (when permitted by Eastern
particular law). -/
theorem married_man_permanent_diaconate_parity :
    cicAllowsOrdinationByMaritalState ⟨.married, .permanentDiaconate, true⟩ = true ∧
    cceoAllowsOrdinationByMaritalState ⟨.married, .permanentDiaconate, true⟩ = true := by
  decide

/-- **Universal Episcopal Celibacy Invariant (CCEO c. 180 n. 3° ↔ CIC cc. 378 §1, 1042 n. 1°):**
Regardless of particular law, a married man is universally barred from episcopal
ordination in **BOTH** Codes, while a celibate candidate is universally unbarred. -/
theorem episcopate_celibacy_invariant_in_both_codes (partLaw : Bool) :
    cicAllowsOrdinationByMaritalState ⟨.married, .episcopate, partLaw⟩ = false ∧
    cceoAllowsOrdinationByMaritalState ⟨.married, .episcopate, partLaw⟩ = false ∧
    cicAllowsOrdinationByMaritalState ⟨.celibate, .episcopate, partLaw⟩ = true ∧
    cceoAllowsOrdinationByMaritalState ⟨.celibate, .episcopate, partLaw⟩ = true := by
  cases partLaw <;> decide

/-! ## 4. Supra-Diocesan Governance — Patriarchal Synod vs. Latin Episcopal Conference
    (CCEO cc. 43, 63, 76, 110 §§1–3, 181 §§1–2 vs. CIC cc. 331, 377 §1, 455 §§1–2) -/

/-- Supra-diocesan governance actions comparing a Latin Episcopal Conference
(CIC cc. 447–459) with the Synod of Bishops of an Eastern Patriarchal Church
(CCEO cc. 55–154, 181–182). -/
inductive SupraDiocesanAction where
  /-- Elect the head of the Church *sui iuris* (Patriarch — CCEO c. 63, requesting
  ecclesiastical communion from the Roman Pontiff per c. 76). -/
  | electPatriarch
  /-- Elect an eparchial/diocesan bishop within the traditional territory
  (CCEO c. 181 §1 vs. CIC c. 377 §1 papal appointment). -/
  | electBishopInsideTerritory
  /-- Appoint a bishop outside patriarchal territory / diaspora
  (papal appointment in BOTH Codes: CCEO c. 181 §2 & CIC c. 377 §1). -/
  | electBishopOutsideTerritory
  /-- Promulgate general laws directly for the Church without prior Apostolic See
  *recognitio* (CCEO c. 110 §1 vs. CIC c. 455 §2). -/
  | promulgateGeneralLawDirectly
  /-- Promulgate general decrees with a 2/3 majority AND Apostolic See *recognitio*
  (CIC c. 455 §2; valid in BOTH). -/
  | promulgateDecreeWithTwoThirdsAndRecognitio
  /-- Exercise superior judicial tribunal competence (CCEO c. 110 §2 vs. Latin
  Episcopal Conference, which possesses no judicial tribunal competence). -/
  | actAsSuperiorTribunal
  /-- Attempt to override or appeal against a supreme act of the Roman Pontiff
  (forbidden in BOTH Codes: CCEO c. 43 ↔ CIC cc. 331, 333 §3). -/
  | overrideRomanPontiffPrimacy
  /-- Exercise valid Catholic supra-diocesan authority without ecclesiastical
  communion with the Roman Pontiff (forbidden in BOTH Codes: CCEO cc. 43, 76 ↔ CIC c. 331). -/
  | governWithoutPapalCommunion
  deriving DecidableEq, Repr, BEq

/-- Exhaustive enumeration of all 8 supra-diocesan governance actions. -/
def allSupraDiocesanActions : List SupraDiocesanAction :=
  [ .electPatriarch
  , .electBishopInsideTerritory
  , .electBishopOutsideTerritory
  , .promulgateGeneralLawDirectly
  , .promulgateDecreeWithTwoThirdsAndRecognitio
  , .actAsSuperiorTribunal
  , .overrideRomanPontiffPrimacy
  , .governWithoutPapalCommunion ]

/-- Independent **CIC 1983 (cc. 331, 377 §1, 455 §§1–2)** competence check for a
Latin Episcopal Conference. -/
def latinEpiscopalConferenceCompetent : SupraDiocesanAction → Bool
  | .electPatriarch => false
  | .electBishopInsideTerritory => false
  | .electBishopOutsideTerritory => false
  | .promulgateGeneralLawDirectly => false
  | .promulgateDecreeWithTwoThirdsAndRecognitio => true
  | .actAsSuperiorTribunal => false
  | .overrideRomanPontiffPrimacy => false
  | .governWithoutPapalCommunion => false

/-- Independent **CCEO 1990 (cc. 43, 63, 76, 110 §§1–3, 181 §§1–2)** competence
check for the Synod of Bishops of a Patriarchal Church (acting in communion with
the Roman Pontiff). -/
def patriarchalSynodCompetent : SupraDiocesanAction → Bool
  | .electPatriarch => true
  | .electBishopInsideTerritory => true
  | .electBishopOutsideTerritory => false
  | .promulgateGeneralLawDirectly => true
  | .promulgateDecreeWithTwoThirdsAndRecognitio => true
  | .actAsSuperiorTribunal => true
  | .overrideRomanPontiffPrimacy => false
  | .governWithoutPapalCommunion => false

/-- **Governance Competence Divergence (CCEO cc. 63, 110, 181 §1 vs. CIC cc. 377 §1, 455):**
The Patriarchal Synod possesses four core powers absent from a Latin Episcopal
Conference: electing its Patriarch (c. 63), electing territorial bishops (c. 181 §1),
promulgating general laws directly (c. 110 §1), and acting as superior tribunal
(c. 110 §2). -/
theorem patriarchal_synod_vs_episcopal_conference_competence :
    (patriarchalSynodCompetent .electPatriarch = true ∧
      latinEpiscopalConferenceCompetent .electPatriarch = false) ∧
    (patriarchalSynodCompetent .electBishopInsideTerritory = true ∧
      latinEpiscopalConferenceCompetent .electBishopInsideTerritory = false) ∧
    (patriarchalSynodCompetent .promulgateGeneralLawDirectly = true ∧
      latinEpiscopalConferenceCompetent .promulgateGeneralLawDirectly = false) ∧
    (patriarchalSynodCompetent .actAsSuperiorTribunal = true ∧
      latinEpiscopalConferenceCompetent .actAsSuperiorTribunal = false) := by
  decide

/-- **Diaspora Episcopal Appointment Parity (CCEO c. 181 §2 ↔ CIC c. 377 §1):**
Outside patriarchal territory (and across the Latin Church), neither body elects
bishops directly; appointment belongs to the Roman Pontiff. -/
theorem diaspora_bishops_appointed_by_pope_in_both_codes :
    patriarchalSynodCompetent .electBishopOutsideTerritory = false ∧
    latinEpiscopalConferenceCompetent .electBishopOutsideTerritory = false := by
  decide

/-- **Universal Papal Primacy & Ecclesiastical Communion Invariant (CCEO cc. 43, 76 ↔ CIC c. 331):**
Neither a Patriarchal Synod nor a Latin Episcopal Conference may override the
Roman Pontiff's supreme, full, immediate, universal ordinary power or govern
outside ecclesiastical communion with the Bishop of Rome. -/
theorem both_codes_require_papal_communion_and_primacy :
    patriarchalSynodCompetent .overrideRomanPontiffPrimacy = false ∧
    latinEpiscopalConferenceCompetent .overrideRomanPontiffPrimacy = false ∧
    patriarchalSynodCompetent .governWithoutPapalCommunion = false ∧
    latinEpiscopalConferenceCompetent .governWithoutPapalCommunion = false := by
  decide

/-- Every action competent to a Latin Episcopal Conference is also competent to a
Patriarchal Synod (strict competence containment). -/
theorem epConference_competence_subset_patriarchalSynod (a : SupraDiocesanAction) :
    latinEpiscopalConferenceCompetent a = true → patriarchalSynodCompetent a = true := by
  cases a <;> decide

/-! ## 5. Exhaustive Cross-Domain Comparative Divergence Finder -/

/-- Domain tag for the four non-marriage structural CIC 1983 ↔ CCEO 1990 divergences. -/
inductive StructuralDivergenceDomain where
  | penalLataeSententiae
  | chrismationPresbyterMinister
  | marriedClergyOrdination
  | supraDiocesanGovernance
  deriving DecidableEq, Repr, BEq

/-- Concrete structural divergence witness discovered across the four comparative domains. -/
inductive StructuralDivergenceWitness where
  | penalDivergence
      (delict : SharedGraveDelict)
      (cicAutomatic : Bool)
      (cceoAutomatic : Bool)
  | chrismationDivergence
      (scenario : ChrismationScenario)
      (cicOutcome : ActOutcome)
      (cceoOutcome : ActOutcome)
  | ordinationDivergence
      (scenario : ClericalOrdinationScenario)
      (cicAllowed : Bool)
      (cceoAllowed : Bool)
  | governanceDivergence
      (action : SupraDiocesanAction)
      (latinCompetent : Bool)
      (easternCompetent : Bool)
  deriving DecidableEq, Repr, BEq

/-- Domain classification of a structural divergence witness. -/
def StructuralDivergenceWitness.domain : StructuralDivergenceWitness → StructuralDivergenceDomain
  | .penalDivergence _ _ _ => .penalLataeSententiae
  | .chrismationDivergence _ _ _ => .chrismationPresbyterMinister
  | .ordinationDivergence _ _ _ => .marriedClergyOrdination
  | .governanceDivergence _ _ _ => .supraDiocesanGovernance

/-- Exhaustive enumeration of all `2 × 2 × 2 × 2 × 2 = 32` `ChrismationScenario` states. -/
def allChrismationScenarios : List ChrismationScenario :=
  [ChrismationMinister.bishop, .presbyter].flatMap fun m =>
    [RecipientInitiationStage.infantAtBaptism, .adultAtBaptismOrReception].flatMap fun st =>
      [false, true].flatMap fun dod =>
        [false, true].flatMap fun fac =>
          [false, true].map fun same =>
            ⟨m, st, dod, fac, same⟩

/-- Exhaustive enumeration of all `2 × 4 × 2 = 16` `ClericalOrdinationScenario` states. -/
def allClericalOrdinationScenarios : List ClericalOrdinationScenario :=
  [CandidateMaritalState.celibate, .married].flatMap fun ms =>
    [OrdinationTarget.permanentDiaconate, .transitionalDiaconate, .presbyterate, .episcopate].flatMap fun tgt =>
      [false, true].map fun pl =>
        ⟨ms, tgt, pl⟩

/-- Exhaustive domain-level divergence finders. -/
def huntPenalDivergences : List StructuralDivergenceWitness :=
  allSharedGraveDelicts.filterMap fun d =>
    let rCIC := cicPenalAutomatic d false
    let rCCEO := cceoPenalAutomatic d false
    if rCIC ≠ rCCEO then some (.penalDivergence d rCIC rCCEO) else none

def huntChrismationDivergences : List StructuralDivergenceWitness :=
  allChrismationScenarios.filterMap fun s =>
    let rCIC := evalCICConfirmation s
    let rCCEO := evalCCEOChrismation s
    if rCIC ≠ rCCEO then some (.chrismationDivergence s rCIC rCCEO) else none

def huntOrdinationDivergences : List StructuralDivergenceWitness :=
  allClericalOrdinationScenarios.filterMap fun s =>
    let rCIC := cicAllowsOrdinationByMaritalState s
    let rCCEO := cceoAllowsOrdinationByMaritalState s
    if rCIC ≠ rCCEO then some (.ordinationDivergence s rCIC rCCEO) else none

def huntGovernanceDivergences : List StructuralDivergenceWitness :=
  allSupraDiocesanActions.filterMap fun a =>
    let rCIC := latinEpiscopalConferenceCompetent a
    let rCCEO := patriarchalSynodCompetent a
    if rCIC ≠ rCCEO then some (.governanceDivergence a rCIC rCCEO) else none

/-- Unified exhaustive comparative finder sweeping all `5 + 32 + 16 + 8 = 61`
non-marriage CIC 1983 ↔ CCEO 1990 states across Penal, Sacramental, Clerical,
and Supra-Diocesan Governance law. -/
def huntStructuralCrossCodeDivergences : List StructuralDivergenceWitness :=
  huntPenalDivergences ++
  huntChrismationDivergences ++
  huntOrdinationDivergences ++
  huntGovernanceDivergences

/-! ### 5.1 Completeness & Exact Discovery Theorems -/

/-- Search-space completeness: every finite-domain state in all four comparative
domains is exhaustively covered. -/
theorem comparative_search_spaces_complete
    (d : SharedGraveDelict) (cs : ChrismationScenario)
    (os : ClericalOrdinationScenario) (ga : SupraDiocesanAction) :
    d ∈ allSharedGraveDelicts ∧
    cs ∈ allChrismationScenarios ∧
    os ∈ allClericalOrdinationScenarios ∧
    ga ∈ allSupraDiocesanActions := by
  refine ⟨?_, ?_, ?_, ?_⟩
  · cases d <;> simp [allSharedGraveDelicts]
  · cases cs with
    | mk m st dod fac same =>
      unfold allChrismationScenarios
      rw [List.mem_flatMap]; refine ⟨m, by cases m <;> simp, ?_⟩
      rw [List.mem_flatMap]; refine ⟨st, by cases st <;> simp, ?_⟩
      rw [List.mem_flatMap]; refine ⟨dod, by cases dod <;> simp, ?_⟩
      rw [List.mem_flatMap]; refine ⟨fac, by cases fac <;> simp, ?_⟩
      rw [List.mem_map]; exact ⟨same, by cases same <;> simp, rfl⟩
  · cases os with
    | mk ms tgt pl =>
      unfold allClericalOrdinationScenarios
      rw [List.mem_flatMap]; refine ⟨ms, by cases ms <;> simp, ?_⟩
      rw [List.mem_flatMap]; refine ⟨tgt, by cases tgt <;> simp, ?_⟩
      rw [List.mem_map]; exact ⟨pl, by cases pl <;> simp, rfl⟩
  · cases ga <;> simp [allSupraDiocesanActions]

/-- Exact counts across all four exhaustive sweeps (`61` states total, yielding
`5 + 2 + 3 + 4 = 14` distinct concrete structural divergence states):
- Penal (5 delicts): **5** divergences (all 5 automatic in CIC, none in CCEO).
- Chrismation (32 states): **2** divergences (presbyter + infant + no danger + no faculty,
  both own-Church `validLicit` and cross-rite `validIllicit` in CCEO vs. `invalidIllicit` in CIC).
- Clerical ordination (16 states): **3** divergences (married presbyter & transitional deacon
  when Eastern particular law permits; plus married permanent deacon when a particular Eastern
  Church requires celibacy while CIC c. 1042 n. 1° permits married permanent deacons!).
- Supra-diocesan governance (8 actions): **4** divergences (Patriarch election, territorial
  bishop election, direct general legislation, superior tribunal). -/
theorem huntStructuralCrossCodeDivergences_exact_counts :
    allSharedGraveDelicts.length = 5 ∧
    allChrismationScenarios.length = 32 ∧
    allClericalOrdinationScenarios.length = 16 ∧
    allSupraDiocesanActions.length = 8 ∧
    huntPenalDivergences.length = 5 ∧
    huntChrismationDivergences.length = 2 ∧
    huntOrdinationDivergences.length = 3 ∧
    huntGovernanceDivergences.length = 4 ∧
    huntStructuralCrossCodeDivergences.length = 14 := by
  decide

/-- Constructive discovery proof confirming flagship concrete witnesses from ALL
FOUR structural domains appear in `huntStructuralCrossCodeDivergences`. -/
theorem huntStructuralCrossCodeDivergences_covers_all_four_domains :
    StructuralDivergenceWitness.penalDivergence .procuredAbortion true false ∈
      huntStructuralCrossCodeDivergences ∧
    StructuralDivergenceWitness.chrismationDivergence
      ⟨.presbyter, .infantAtBaptism, false, false, true⟩
      ActOutcome.invalidIllicit ActOutcome.validLicit ∈
      huntStructuralCrossCodeDivergences ∧
    StructuralDivergenceWitness.ordinationDivergence
      ⟨.married, .presbyterate, true⟩ false true ∈
      huntStructuralCrossCodeDivergences ∧
    StructuralDivergenceWitness.governanceDivergence
      .electBishopInsideTerritory false true ∈
      huntStructuralCrossCodeDivergences :=
  ⟨mem_of_memB (by decide), mem_of_memB (by decide),
   mem_of_memB (by decide), mem_of_memB (by decide)⟩

/-- Soundness of the exhaustive ordination sweep: ZERO divergence ever occurs on
the episcopate (both Codes uniformly enforce episcopal celibacy, CCEO c. 180 n. 3°
↔ CIC cc. 378 §1, 1042 n. 1°). -/
theorem ordination_divergences_never_include_episcopate
    (s : ClericalOrdinationScenario) (b1 b2 : Bool)
    (hmem : StructuralDivergenceWitness.ordinationDivergence s b1 b2 ∈ huntOrdinationDivergences) :
    s.target ≠ .episcopate := by
  unfold huntOrdinationDivergences at hmem
  rw [List.mem_filterMap] at hmem
  rcases hmem with ⟨s', _, hs'⟩
  dsimp only at hs'
  split at hs'
  · rename_i hne
    simp at hs'
    rcases hs' with ⟨rfl, _, _⟩
    intro hep
    cases s' with
    | mk ms tgt pl =>
      subst hep
      cases ms <;> simp [cicAllowsOrdinationByMaritalState, cceoAllowsOrdinationByMaritalState] at hne
  · simp at hs'

/-- Soundness of the exhaustive Chrismation sweep: ZERO divergence ever occurs in
danger of death (CIC c. 883 n. 3° ↔ CCEO cc. 694–696) or when the minister is a bishop. -/
theorem chrismation_divergences_never_in_danger_or_by_bishop
    (s : ChrismationScenario) (o1 o2 : ActOutcome)
    (hmem : StructuralDivergenceWitness.chrismationDivergence s o1 o2 ∈ huntChrismationDivergences) :
    s.inDangerOfDeath = false ∧ s.minister = .presbyter := by
  unfold huntChrismationDivergences at hmem
  rw [List.mem_filterMap] at hmem
  rcases hmem with ⟨s', _, hs'⟩
  dsimp only at hs'
  split at hs'
  · rename_i hne
    simp at hs'
    rcases hs' with ⟨rfl, _, _⟩
    cases s' with
    | mk m st dod fac same =>
      cases dod with
      | true =>
        have ⟨h1, h2⟩ := chrismation_danger_of_death_parity ⟨m, st, true, fac, same⟩ rfl
        exact absurd (h1.trans h2.symm) hne
      | false =>
        cases m with
        | bishop =>
          exact absurd (chrismation_bishop_parity ⟨.bishop, st, false, fac, same⟩ rfl) hne
        | presbyter =>
          exact ⟨rfl, rfl⟩
  · simp at hs'

end CanonLaw.EasternCodeDivergences
