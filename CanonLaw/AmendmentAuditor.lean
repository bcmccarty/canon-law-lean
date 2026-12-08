import CanonLaw.Basic

/-!
# Rung 2–3 Cross-Reference Drift Auditor & Temporal Penal Defect Hunter (`CanonLaw.AmendmentAuditor`)

Independent formal statutory defect hunters and historical calibration proofs for the
1983 Code of Canon Law (*Codex Iuris Canonici*, CIC), 2021 revised Book VI (*Pascite
Gregem Dei*, effective Dec 8, 2021), and 2022 *Motu Proprio* *Recognitum Librum VI*
(Apr 26, 2022):

## 1. Historical Calibration — Automatic Rediscovery of the 2021→2022 *Recognitum Librum VI* Bug
- Models versioned snapshots (`v1983`, `v2021_postPascite_preRecognitum`,
  `v2022_postRecognitum`, `v2026_current`) with an independent semantic table
  `canonTopicAt` and an independent cross-book citation graph `crossRefsAt` covering
  Books II, III, IV, V, and VII pointers into Book VI (and Book II → Book IV c. 1087).
- Automatically rediscovers the real historical broken pointers in **Book II c. 695 §1**
  during the 4.5-month window (Dec 8, 2021 – Apr 25, 2022) after *Pascite Gregem Dei*
  moved procured abortion from c. 1398 to c. 1397 §2 and split minor/coerced sexual
  offenses out of c. 1395 §2 into c. 1395 §3 and c. 1398 §1, BEFORE Pope Francis issued
  ***Recognitum Librum VI*** (26 April 2022):
  > *«Sodalis dimitti debet ob delicta de quibus in cann. 1395, 1397 et 1398, nisi in
  > delictis, de quibus in cann. 1395 §§ 2-3, et 1398 § 1, Superior maior censeat
  > dimissionem non esse omnino necessariam et emendationi sodalis atque restitutioni
  > iustitiae et reparationi scandali satis alio modo consuli posse.»* (c. 695 §1, 2022)
- Proves `auditCrossRefs .v2022_postRecognitum = []` and `auditCrossRefs .v2026_current = []`,
  and provides a general **Amendment Regression Simulator (`simulateRenumbering`)** proving
  that any future renumbering of a referenced canon flags every broken cross-book caller.

## 2. Live 2026 Temporal State-Machine Hunter — Mid-Trial Prescription Expiry Trap (2021 c. 1362 §§1–3)
- Independently models the 2021 c. 1362 §1 windows (3-year standard, 7-year c. 1362 §1 n. 2°,
  20-year c. 1398 §1 from victim age 18) together with the c. 1362 §3 three-year suspension cap:
  > *«Reo ad normam can. 1723 citato vel modo praeviso in can. 1507, § 3, certiore facto de
  > exhibitione accusationis libelli iuxta can. 1721, § 1, praescriptio actionis criminalis
  > suspenditur per tres annos, quo termino elapso vel interrupta suspensione, cessationis
  > processus poenalis causa, rursus currit tempus...»* (c. 1362 §3, 2021)
- Exhaustively hunts reachable timelines (`huntMidTrialExpiryTraps`) and constructively
  proves that timely-filed criminal prosecutions across ALL THREE prescription windows can
  **expire mid-trial** when contested litigation + appeal exceeds the 3-year suspension cap.
- Formalizes a candidate legislative patch (`PatchTollingUntilDefinitiveSentence`: tolling
  throughout active litigation while preserving prescription upon > 3 years of tribunal
  inactivity) and proves BOTH zero active-trial expiry traps AND zero regression on
  untimely filings.

## 3. Live 2026 Cross-Book Penal / Clerical Interaction Hunters
- **Hunter A (Book II cc. 290–291 × Book IV c. 1087 — Dismissed Cleric × Un-dispensed
  Celibacy Trap):** Exhaustively sweeps all 16 states of `(ordained, lossMode, papalDispensation)`,
  proving the exact 2 trap states where a dismissed/rescript-laicized cleric loses clerical
  rights under c. 290/292 yet STILL contracts an **invalid** marriage under c. 1087:
  > *«Praeter casus de quibus in can. 290, n. 1, amissio status clericalis non secumfert
  > dispensationem ab obligatione caelibatus, quae ab uno tantum Romano Pontifice conceditur.»*
  > (c. 291)
  > *«Invalide matrimonium attentant, qui in sacris ordinibus sunt constituti.»* (c. 1087)
- **Hunter B (Book VI cc. 1323, 1324 §3 × c. 1329 §2 — Principal vs. Necessary Accomplice
  *Latae Sententiae* Asymmetric Split):** Exhaustively sweeps 144 combinations of principal
  and accomplice ages, grave fear, causal necessity, and delicts, proving the exact 10
  asymmetric split states where the principal incurs NO *latae sententiae* censure yet the
  adult necessary accomplice DOES incur *latae sententiae* excommunication under c. 1329 §2:
  > *«In poenam latae sententiae delicto adnexam incurrunt complices, qui in lege vel
  > praecepto non nominantur, si sine eorum opera delictum patratum non esset, et poena sit
  > talis naturae, ut ipsos afficere possit; secus poenis ferendae sententiae puniri possunt.»*
  > (c. 1329 §2)
-/

namespace CanonLaw.AmendmentAuditor

open CanonLaw

/-! ## Section 1: Historical Calibration — Versioned Cross-Reference Drift Auditor -/

/-- Historical snapshots of the 1983 Latin Code of Canon Law across the 2021–2022 Book VI
amendment cycle. -/
inductive CodeSnapshot where
  /-- Original 1983 CIC (incorporating 1998 *Ad Tuendam Fidem* c. 750 §2 / c. 1371 n. 1°). -/
  | v1983
  /-- Dec 8, 2021 – Apr 25, 2022: after *Pascite Gregem Dei* entered into force,
  BEFORE *Recognitum Librum VI* harmonized Book II c. 695 §1. -/
  | v2021_postPascite_preRecognitum
  /-- Apr 26, 2022: immediately after Pope Francis's *Motu Proprio* *Recognitum Librum VI*. -/
  | v2022_postRecognitum
  /-- Current 2026 Latin CIC state. -/
  | v2026_current
  deriving DecidableEq, Repr, BEq

/-- Canon citation with optional paragraph precision (`paragraph = 0` denotes whole canon). -/
structure CanonRef where
  canon : Nat
  paragraph : Nat := 0
  deriving DecidableEq, Repr, BEq

/-- Semantic statutory topic of a canon target, independent of canon numbering. -/
inductive CanonTopic where
  /-- Apostasy, heresy, or schism (c. 1364 §1 in both 1983 & 2021). -/
  | heresyApostasySchism
  /-- Teaching condemned doctrine or obstinately rejecting c. 750 §2 / c. 752 after warning
  (1983 c. 1371 §1 [n. 1°] → 2021 c. 1365). -/
  | rejectionOfDefinitiveDoctrine
  /-- Persistent disobedience to a lawful command/prohibition after warning
  (1983 c. 1371 n. 2° → 2021 c. 1371 §1). -/
  | persistentDisobedienceAfterWarning
  /-- Unlawful alienation or administration of ecclesiastical goods without required consent
  or permission (1983 c. 1377 → 2021 c. 1376 §1). -/
  | unlawfulAlienationOfGoods
  /-- Priest absolving an accomplice against c. 977 (1983 c. 1378 §1 → 2021 c. 1384). -/
  | absolutionOfAccomplice
  /-- Direct violation of the sacramental seal of confession (1983 c. 1388 §1 → 2021 c. 1386 §1). -/
  | violationOfSacramentalSeal
  /-- Consecration of a bishop without pontifical mandate (1983 c. 1382 → 2021 c. 1387). -/
  | episcopalConsecrationWithoutMandate
  /-- Desecration or sacrilegious retention of consecrated species (1983 c. 1367 → 2021 c. 1382 §1). -/
  | desecrationOfConsecratedSpecies
  /-- Homicide, abduction, physical detention, mutilation, or grave wounding
  (1983 c. 1397 → 2021 c. 1397 §1). -/
  | homicideAbductionMutilation
  /-- Procured abortion (1983 c. 1398 → 2021 c. 1397 §2). -/
  | procuredAbortion
  /-- Clerical concubinage or continuing scandalous external sin against 6th commandment
  (c. 1395 §1 in both 1983 & 2021). -/
  | clericalConcubinage
  /-- 1983 bundled c. 1395 §2: clerical 6th commandment offense committed with force, threats,
  publicly, OR with a minor. (Split in 2021 into c. 1395 §2, c. 1395 §3, and c. 1398 §1!) -/
  | clericalSixthCmdBundled1983
  /-- 2021 c. 1395 §2: clerical public offense against the 6th commandment ONLY. -/
  | clericalSixthCmdPublicOnly
  /-- 2021 c. 1395 §3: clerical 6th commandment offense by force, threats, or abuse of authority. -/
  | clericalSixthCmdForceThreatsAbuse
  /-- 2021 c. 1398 §1: clerical 6th commandment offense with a minor or vulnerable person. -/
  | clericalSixthCmdWithMinorOrVulnerable
  /-- Diriment marriage impediment of sacred orders (Book IV c. 1087, unchanged). -/
  | sacredOrdersMarriageImpediment
  deriving DecidableEq, Repr, BEq

/-- Semantic content lookup `canonTopicAt snap ref`: encodes what each canon actually
signified in `v1983` versus post-*Pascite Gregem Dei* (`v2021_postPascite_preRecognitum`,
`v2022_postRecognitum`, `v2026_current`). Note that Book VI's own text is IDENTICAL across
all three post-2021 snapshots — only Book II c. 695 §1's cross-references changed in 2022! -/
def canonTopicAt (snap : CodeSnapshot) (ref : CanonRef) : Option CanonTopic :=
  match snap with
  | .v1983 =>
      match ref with
      | ⟨1087, 0⟩ => some .sacredOrdersMarriageImpediment
      | ⟨1364, 1⟩ => some .heresyApostasySchism
      | ⟨1367, 0⟩ => some .desecrationOfConsecratedSpecies
      | ⟨1371, 1⟩ => some .rejectionOfDefinitiveDoctrine
      | ⟨1377, 0⟩ => some .unlawfulAlienationOfGoods
      | ⟨1378, 1⟩ => some .absolutionOfAccomplice
      | ⟨1382, 0⟩ => some .episcopalConsecrationWithoutMandate
      | ⟨1388, 1⟩ => some .violationOfSacramentalSeal
      | ⟨1395, 1⟩ => some .clericalConcubinage
      | ⟨1395, 2⟩ => some .clericalSixthCmdBundled1983
      | ⟨1397, 0⟩ => some .homicideAbductionMutilation
      | ⟨1398, 0⟩ => some .procuredAbortion
      | _ => none
  | .v2021_postPascite_preRecognitum | .v2022_postRecognitum | .v2026_current =>
      match ref with
      | ⟨1087, 0⟩ => some .sacredOrdersMarriageImpediment
      | ⟨1364, 1⟩ => some .heresyApostasySchism
      | ⟨1365, 0⟩ => some .rejectionOfDefinitiveDoctrine
      | ⟨1371, 1⟩ => some .persistentDisobedienceAfterWarning
      | ⟨1376, 1⟩ => some .unlawfulAlienationOfGoods
      | ⟨1382, 1⟩ => some .desecrationOfConsecratedSpecies
      | ⟨1384, 0⟩ => some .absolutionOfAccomplice
      | ⟨1386, 1⟩ => some .violationOfSacramentalSeal
      | ⟨1387, 0⟩ => some .episcopalConsecrationWithoutMandate
      | ⟨1395, 1⟩ => some .clericalConcubinage
      | ⟨1395, 2⟩ => some .clericalSixthCmdPublicOnly
      | ⟨1395, 3⟩ => some .clericalSixthCmdForceThreatsAbuse
      | ⟨1397, 1⟩ => some .homicideAbductionMutilation
      | ⟨1397, 2⟩ => some .procuredAbortion
      | ⟨1398, 0⟩ => some .clericalSixthCmdWithMinorOrVulnerable
      | ⟨1398, 1⟩ => some .clericalSixthCmdWithMinorOrVulnerable
      | _ => none

/-- A directed cross-canon dependency edge from a calling canon (`sourceBook`, `sourceCanon`)
to a target canon (`targetCanon`) expected to carry `intendedTopic`. -/
structure CrossRef where
  sourceBook : Nat
  sourceCanon : CanonRef
  targetCanon : CanonRef
  intendedTopic : CanonTopic
  label : String
  deriving DecidableEq, Repr, BEq

/-- A detected cross-reference drift where `ref.targetCanon` no longer resolves to
`some ref.intendedTopic`. -/
structure BrokenCrossRef where
  ref : CrossRef
  actualTopic : Option CanonTopic
  deriving DecidableEq, Repr, BEq

/-- Book II c. 695 §1 cross-references as written in 1983 (and STILL unpatched in the
code from Dec 8, 2021 until Apr 26, 2022!):
- 1983 Latin: *«Sodalis dimitti debet ob delicta de quibus in cann. 1397, 1398 et 1395,
  nisi in delictis de quibus in can. 1395, § 2, Superior censeat dimissionem non esse
  omnino necessariam...»* -/
def canon695RefsPreRecognitum : List CrossRef :=
  [ { sourceBook := 2, sourceCanon := ⟨695, 1⟩, targetCanon := ⟨1395, 1⟩
      intendedTopic := .clericalConcubinage
      label := "c. 695 §1 → c. 1395 §1 (mandatory dismissal for concubinage)" }
  , { sourceBook := 2, sourceCanon := ⟨695, 1⟩, targetCanon := ⟨1397, 0⟩
      intendedTopic := .homicideAbductionMutilation
      label := "c. 695 §1 → c. 1397 (mandatory dismissal for homicide/abduction/mutilation)" }
  , { sourceBook := 2, sourceCanon := ⟨695, 1⟩, targetCanon := ⟨1398, 0⟩
      intendedTopic := .procuredAbortion
      label := "c. 695 §1 → c. 1398 (mandatory dismissal for procured abortion — shifted to c. 1397 §2 in 2021!)" }
  , { sourceBook := 2, sourceCanon := ⟨695, 1⟩, targetCanon := ⟨1395, 2⟩
      intendedTopic := .clericalSixthCmdBundled1983
      label := "c. 695 §1 nisi clause → c. 1395 §2 (1983 bundled public/coerced/minor — split into c. 1395 §§2–3 & c. 1398 §1 in 2021!)" }
  ]

/-- Book II c. 695 §1 cross-references AFTER Pope Francis's *Motu Proprio*
***Recognitum Librum VI*** (26 April 2022):
- 2022 Latin: *«Sodalis dimitti debet ob delicta de quibus in cann. 1395, 1397 et 1398,
  nisi in delictis, de quibus in cann. 1395 §§ 2-3, et 1398 § 1, Superior maior censeat
  dimissionem non esse omnino necessariam...»* -/
def canon695RefsPostRecognitum : List CrossRef :=
  [ { sourceBook := 2, sourceCanon := ⟨695, 1⟩, targetCanon := ⟨1395, 1⟩
      intendedTopic := .clericalConcubinage
      label := "c. 695 §1 → c. 1395 §1 (concubinage)" }
  , { sourceBook := 2, sourceCanon := ⟨695, 1⟩, targetCanon := ⟨1397, 1⟩
      intendedTopic := .homicideAbductionMutilation
      label := "c. 695 §1 → c. 1397 §1 (homicide/abduction/mutilation)" }
  , { sourceBook := 2, sourceCanon := ⟨695, 1⟩, targetCanon := ⟨1397, 2⟩
      intendedTopic := .procuredAbortion
      label := "c. 695 §1 → c. 1397 §2 (procured abortion)" }
  , { sourceBook := 2, sourceCanon := ⟨695, 1⟩, targetCanon := ⟨1395, 2⟩
      intendedTopic := .clericalSixthCmdPublicOnly
      label := "c. 695 §1 nisi → c. 1395 §2 (public 6th commandment offense)" }
  , { sourceBook := 2, sourceCanon := ⟨695, 1⟩, targetCanon := ⟨1395, 3⟩
      intendedTopic := .clericalSixthCmdForceThreatsAbuse
      label := "c. 695 §1 nisi → c. 1395 §3 (force/threats/abuse of authority)" }
  , { sourceBook := 2, sourceCanon := ⟨695, 1⟩, targetCanon := ⟨1398, 1⟩
      intendedTopic := .clericalSixthCmdWithMinorOrVulnerable
      label := "c. 695 §1 nisi → c. 1398 §1 (6th commandment offense with minor/vulnerable)" }
  ]

/-- Cross-book doctrinal, sacramental, temporal, clerical, and procedural dependency edges
(Books II, III, IV, V, VII) under the 1983 vs. 2021 Book VI tables. -/
def crossBookStructuralRefs (post2021 : Bool) : List CrossRef :=
  if !post2021 then
    [ { sourceBook := 2, sourceCanon := ⟨291, 0⟩, targetCanon := ⟨1087, 0⟩
        intendedTopic := .sacredOrdersMarriageImpediment
        label := "Book II cc. 290–291 → Book IV c. 1087 (sacred orders impediment)" }
    , { sourceBook := 3, sourceCanon := ⟨750, 1⟩, targetCanon := ⟨1364, 1⟩
        intendedTopic := .heresyApostasySchism
        label := "Book III c. 750 §1 → Book VI c. 1364 §1 (heresy)" }
    , { sourceBook := 3, sourceCanon := ⟨750, 2⟩, targetCanon := ⟨1371, 1⟩
        intendedTopic := .rejectionOfDefinitiveDoctrine
        label := "Book III c. 750 §2 → 1983 Book VI c. 1371 n. 1° (definitive tenenda)" }
    , { sourceBook := 4, sourceCanon := ⟨977, 0⟩, targetCanon := ⟨1378, 1⟩
        intendedTopic := .absolutionOfAccomplice
        label := "Book IV c. 977 → 1983 Book VI c. 1378 §1 (absolution of accomplice)" }
    , { sourceBook := 4, sourceCanon := ⟨1013, 0⟩, targetCanon := ⟨1382, 0⟩
        intendedTopic := .episcopalConsecrationWithoutMandate
        label := "Book IV c. 1013 → 1983 Book VI c. 1382 (consecration without mandate)" }
    , { sourceBook := 5, sourceCanon := ⟨1292, 0⟩, targetCanon := ⟨1377, 0⟩
        intendedTopic := .unlawfulAlienationOfGoods
        label := "Book V c. 1292 → 1983 Book VI c. 1377 (unlawful alienation)" }
    , { sourceBook := 7, sourceCanon := ⟨1550, 2⟩, targetCanon := ⟨1388, 1⟩
        intendedTopic := .violationOfSacramentalSeal
        label := "Book VII c. 1550 §2 n. 2° → 1983 Book VI c. 1388 §1 (sacramental seal)" }
    ]
  else
    [ { sourceBook := 2, sourceCanon := ⟨291, 0⟩, targetCanon := ⟨1087, 0⟩
        intendedTopic := .sacredOrdersMarriageImpediment
        label := "Book II cc. 290–291 → Book IV c. 1087 (sacred orders impediment)" }
    , { sourceBook := 3, sourceCanon := ⟨750, 1⟩, targetCanon := ⟨1364, 1⟩
        intendedTopic := .heresyApostasySchism
        label := "Book III c. 750 §1 → Book VI c. 1364 §1 (heresy)" }
    , { sourceBook := 3, sourceCanon := ⟨750, 2⟩, targetCanon := ⟨1365, 0⟩
        intendedTopic := .rejectionOfDefinitiveDoctrine
        label := "Book III c. 750 §2 → 2021 Book VI c. 1365 (definitive tenenda)" }
    , { sourceBook := 4, sourceCanon := ⟨977, 0⟩, targetCanon := ⟨1384, 0⟩
        intendedTopic := .absolutionOfAccomplice
        label := "Book IV c. 977 → 2021 Book VI c. 1384 (absolution of accomplice)" }
    , { sourceBook := 4, sourceCanon := ⟨1013, 0⟩, targetCanon := ⟨1387, 0⟩
        intendedTopic := .episcopalConsecrationWithoutMandate
        label := "Book IV c. 1013 → 2021 Book VI c. 1387 (consecration without mandate)" }
    , { sourceBook := 5, sourceCanon := ⟨1292, 0⟩, targetCanon := ⟨1376, 1⟩
        intendedTopic := .unlawfulAlienationOfGoods
        label := "Book V c. 1292 → 2021 Book VI c. 1376 §1 (unlawful alienation)" }
    , { sourceBook := 7, sourceCanon := ⟨1550, 2⟩, targetCanon := ⟨1386, 1⟩
        intendedTopic := .violationOfSacramentalSeal
        label := "Book VII c. 1550 §2 n. 2° → 2021 Book VI c. 1386 §1 (sacramental seal)" }
    ]

/-- Full cross-reference dependency graph active in each historical code snapshot. -/
def crossRefsAt : CodeSnapshot → List CrossRef
  | .v1983 => canon695RefsPreRecognitum ++ crossBookStructuralRefs false
  | .v2021_postPascite_preRecognitum => canon695RefsPreRecognitum ++ crossBookStructuralRefs true
  | .v2022_postRecognitum => canon695RefsPostRecognitum ++ crossBookStructuralRefs true
  | .v2026_current => canon695RefsPostRecognitum ++ crossBookStructuralRefs true

/-- Audits a single cross-reference against a topic resolution function. -/
def auditSingleRef (resolve : CanonRef → Option CanonTopic) (r : CrossRef) :
    Option BrokenCrossRef :=
  let actual := resolve r.targetCanon
  if actual = some r.intendedTopic then none else some ⟨r, actual⟩

/-- Audits every cross-reference in `refs` against `resolve`, returning all broken pointers. -/
def auditRefList (resolve : CanonRef → Option CanonTopic) (refs : List CrossRef) :
    List BrokenCrossRef :=
  refs.filterMap (auditSingleRef resolve)

/-- Audits the entire cross-canon dependency graph of `snap`. -/
def auditCrossRefs (snap : CodeSnapshot) : List BrokenCrossRef :=
  auditRefList (canonTopicAt snap) (crossRefsAt snap)

/-- **Amendment Regression Simulator (`simulateRenumbering`)**:
Given a snapshot `snap`, simulates moving the canon at `oldRef` to `newRef` (putting
`newTopicAtOld` at `oldRef` — e.g. `none` or a recycled delict topic) without updating
calling canons in Books I–VII, and returns the exact list of broken callers. -/
def simulateRenumbering (snap : CodeSnapshot) (oldRef newRef : CanonRef)
    (newTopicAtOld : Option CanonTopic) : List BrokenCrossRef :=
  let patchedResolve (q : CanonRef) : Option CanonTopic :=
    if q = oldRef then
      newTopicAtOld
    else if q = newRef then
      canonTopicAt snap oldRef
    else
      canonTopicAt snap q
  auditRefList patchedResolve (crossRefsAt snap)

/-- **Historical Calibration 1A (1983 CIC Baseline Clean)**:
In the original 1983 Code, every cross-reference in the dependency graph resolves cleanly. -/
theorem calibration_1983_clean :
    auditCrossRefs .v1983 = [] := by
  decide

/-- **Historical Calibration 1B (Automatic Rediscovery of 2021→2022 *Recognitum Librum VI* Bug!)**:
Running `auditCrossRefs` on `.v2021_postPascite_preRecognitum` (Dec 8, 2021 – Apr 25, 2022)
AUTOMATICALLY flags the exact 3 broken pointers in **Book II c. 695 §1**:
1. `c. 695 §1 → c. 1397` (split into `c. 1397 §1` homicide/mutilation vs. `§2` abortion),
2. `c. 695 §1 → c. 1398` (expected `procuredAbortion`, silently hijacked to `clericalSixthCmdWithMinorOrVulnerable`!),
3. `c. 695 §1 nisi → c. 1395 §2` (expected 1983 bundled public/coerced/minor, narrowed to `clericalSixthCmdPublicOnly`!).
Every single broken pointer originates in Book II c. 695 §1! -/
theorem calibration_2021_catches_recognitum_librum_VI_bug :
    (auditCrossRefs .v2021_postPascite_preRecognitum).length = 3 ∧
    (auditCrossRefs .v2021_postPascite_preRecognitum).all
      (fun b => decide (b.ref.sourceBook = 2 ∧ b.ref.sourceCanon = ⟨695, 1⟩)) = true ∧
    (auditCrossRefs .v2021_postPascite_preRecognitum).map (fun b => b.ref.targetCanon) =
      [⟨1397, 0⟩, ⟨1398, 0⟩, ⟨1395, 2⟩] ∧
    (auditCrossRefs .v2021_postPascite_preRecognitum).map (fun b => b.actualTopic) =
      [none, some .clericalSixthCmdWithMinorOrVulnerable, some .clericalSixthCmdPublicOnly] := by
  decide

/-- **Historical Calibration 1C (2022 *Recognitum Librum VI* & 2026 Current Clean)**:
After Pope Francis promulgated *Recognitum Librum VI* on April 26, 2022, updating
Book II c. 695 §1, cross-reference integrity is completely restored (`auditCrossRefs = []`). -/
theorem calibration_2022_and_2026_clean :
    auditCrossRefs .v2022_postRecognitum = [] ∧
    auditCrossRefs .v2026_current = [] := by
  decide

/-- **Pre-2021 Book III c. 750 §2 → c. 1371 n. 1° Drift Verification**:
If a Book III reference to *definitive tenenda* sanctions is NOT updated from 1983
`c. 1371 §1` to 2021 `c. 1365`, the auditor catches that `c. 1371 §1` now resolves to
`persistentDisobedienceAfterWarning` instead of `rejectionOfDefinitiveDoctrine`! -/
theorem pre2021_c1371_doctrinal_pointer_drifts_in_2021 :
    auditSingleRef (canonTopicAt .v2021_postPascite_preRecognitum)
      { sourceBook := 3, sourceCanon := ⟨750, 2⟩, targetCanon := ⟨1371, 1⟩
        intendedTopic := .rejectionOfDefinitiveDoctrine
        label := "stale 1983 c. 1371 n. 1° pointer" } =
    some ⟨{ sourceBook := 3, sourceCanon := ⟨750, 2⟩, targetCanon := ⟨1371, 1⟩
            intendedTopic := .rejectionOfDefinitiveDoctrine
            label := "stale 1983 c. 1371 n. 1° pointer" },
          some .persistentDisobedienceAfterWarning⟩ := by
  decide

/-- **General Amendment Regression Theorem (`simulateRenumbering`)**:
Whenever ANY referenced canon `r ∈ crossRefsAt snap` is renumbered away from `r.targetCanon`
and replaced by a topic `newTopicAtOld ≠ some r.intendedTopic`, `simulateRenumbering` is
MATHEMATICALLY GUARANTEED to flag `r` as a broken caller! -/
theorem simulateRenumbering_detects_broken_caller
    (snap : CodeSnapshot) (r : CrossRef) (newRef : CanonRef)
    (newTopicAtOld : Option CanonTopic)
    (hMem : r ∈ crossRefsAt snap)
    (hDiff : newTopicAtOld ≠ some r.intendedTopic) :
    ⟨r, newTopicAtOld⟩ ∈ simulateRenumbering snap r.targetCanon newRef newTopicAtOld := by
  unfold simulateRenumbering auditRefList
  rw [List.mem_filterMap]
  refine ⟨r, hMem, ?_⟩
  simp [auditSingleRef, hDiff]

/-- Whole-canon renumbering simulator: simulates relocating or recycling all paragraphs of
canon number `oldCanon` in `snap` without updating callers in Books I–VII. -/
def simulateRenumberingCanon (snap : CodeSnapshot) (oldCanon : Nat) : List BrokenCrossRef :=
  let patchedResolve (q : CanonRef) : Option CanonTopic :=
    if q.canon = oldCanon then none else canonTopicAt snap q
  auditRefList patchedResolve (crossRefsAt snap)

/-- **Concrete Future Amendment Regression Checks (2026 Snapshot)**:
Simulating hypothetical renumberings on `.v2026_current` immediately catches:
1. Moving c. 1387 breaks Book IV c. 1013 (episcopal consecration without mandate);
2. Moving c. 1376 §1 breaks Book V c. 1292 (unlawful alienation of temporal goods);
3. Moving c. 1386 §1 breaks Book VII c. 1550 §2 n. 2° (sacramental seal witness bar);
4. Relocating any of the 7 core Book VI canons (`1364, 1376, 1384, 1386, 1387, 1397, 1398`)
   automatically flags broken callers across Books II, III, IV, V, or VII! -/
theorem future_renumbering_regression_witnesses :
    (simulateRenumbering .v2026_current ⟨1387, 0⟩ ⟨1399, 0⟩ none).map (fun b => b.ref.sourceCanon) =
      [⟨1013, 0⟩] ∧
    (simulateRenumbering .v2026_current ⟨1376, 1⟩ ⟨1399, 1⟩ none).map (fun b => b.ref.sourceCanon) =
      [⟨1292, 0⟩] ∧
    (simulateRenumbering .v2026_current ⟨1386, 1⟩ ⟨1399, 2⟩ none).map (fun b => b.ref.sourceCanon) =
      [⟨1550, 2⟩] ∧
    ([1364, 1376, 1384, 1386, 1387, 1397, 1398].all fun c =>
      !(simulateRenumberingCanon .v2026_current c).isEmpty) = true := by
  decide

/-! ## Section 2: Live 2026 Temporal State-Machine Hunter — Mid-Trial Prescription Expiry Trap (2021 c. 1362 §§1–3) -/

/-- Universal Book VI prescription classes under 2021 revised c. 1362 §1 (*Pascite Gregem Dei*). -/
inductive TemporalDelictKind where
  /-- Default Book VI delict: **3 years** (c. 1362 §1). -/
  | standardThreeYear
  /-- Enumerated 2021 c. 1362 §1 n. 2° delicts (cc. 1376, 1377, 1378, 1393 §1, 1394,
  1395, 1397, 1398 §2): **7 years**. -/
  | sevenYearEnumerated
  /-- 2021 c. 1398 §1 clerical abuse of a minor: **20 years** running from the day the
  victim completes age **18** (c. 1362 §1 n. 2°, §2 & *SST* Art. 8 §2). -/
  | twentyYearMinorAbuse
  deriving DecidableEq, Repr, BEq

/-- Multi-step temporal state machine modeling a criminal prosecution timeline under
2021 revised c. 1362 §§1–3. -/
structure PenalTimeline where
  delictKind : TemporalDelictKind
  /-- Year the delict was committed (or ceased, if habitual/enduring, c. 1362 §2). -/
  commitYear : Nat
  /-- Victim's age at the time of the delict (governs the age-18 clock start for c. 1398 §1). -/
  victimAgeAtDelict : Nat
  /-- Year the accused was cited (c. 1723) or notified (c. 1720 n. 1° / c. 1507 §3). -/
  citationYear : Nat
  /-- Total duration (in years) of active judicial/administrative litigation + appeal
  from citation until definitive sentence. -/
  trialDurationYears : Nat
  /-- Years of complete tribunal inactivity/cessation during the pending process (used to
  contrast active-litigation tolling under the legislative patch against true abandonment). -/
  tribunalInactivityYears : Nat := 0
  /-- Whether the DDF granted an individual derogation from prescription (available only
  for DDF-reserved delicts such as c. 1398 §1, per c. 1362 §1 n. 1° / *SST* Art. 8 §3). -/
  ddfDerogated : Bool := false
  deriving DecidableEq, Repr, BEq

/-- Independent Clause 1 — 2021 c. 1362 §1 base prescription window in years. -/
def c1362_baseWindow : TemporalDelictKind → Nat
  | .standardThreeYear => 3
  | .sevenYearEnumerated => 7
  | .twentyYearMinorAbuse => 20

/-- Independent Clause 2 — 2021 c. 1362 §2 / *SST* Art. 8 §2 clock start year:
for c. 1398 §1 abuse of a minor (`victimAgeAtDelict < 18`), prescription does not start
until the victim completes the 18th year. -/
def c1362_clockStartYear (t : PenalTimeline) : Nat :=
  match t.delictKind with
  | .twentyYearMinorAbuse =>
      if t.victimAgeAtDelict < 18 then
        t.commitYear + (18 - t.victimAgeAtDelict)
      else
        t.commitYear
  | _ => t.commitYear

/-- Independent Clause 3 — 2021 c. 1362 §3 suspension cap:
*«praescriptio actionis criminalis suspenditur per tres annos, quo termino elapso ...
rursus currit tempus»* — citation suspends prescription for AT MOST **3 years**, after
which the clock resumes running and adds to time already elapsed! -/
abbrev c1362_3_suspensionCap : Nat := 3

/-- Prescription years already elapsed before formal citation/notification (`citationYear`). -/
def c1362_preCitationElapsed (t : PenalTimeline) : Nat :=
  t.citationYear - c1362_clockStartYear t

/-- Returns `true` iff DDF derogation is legally available and granted for `t`
(c. 1362 §1 n. 1° / *SST* Art. 8 §3). -/
def c1362_hasEffectiveDDFDerogation (t : PenalTimeline) : Bool :=
  t.ddfDerogated && decide (t.delictKind = .twentyYearMinorAbuse)

/-- Returns `true` iff the criminal action was validly and timely filed BEFORE initial
prescription expired (`commitYear ≤ citationYear` and `preCitationElapsed < baseWindow`). -/
def c1362_isTimelyFiled (t : PenalTimeline) : Bool :=
  decide (t.commitYear ≤ t.citationYear) &&
  decide (c1362_preCitationElapsed t < c1362_baseWindow t.delictKind)

/-- **Live 2026 c. 1362 §3 State-Machine Outcome**:
Total effective prescription years elapsed by the time definitive sentence is reached.
During the first `c1362_3_suspensionCap` (= 3) years after citation, prescription is
suspended; every year of active trial beyond 3 years (`trialDurationYears - 3`) resumes
running and adds to `preCitationElapsed`! -/
def c1362_effectiveElapsedAtSentence (t : PenalTimeline) : Nat :=
  c1362_preCitationElapsed t + (t.trialDurationYears - c1362_3_suspensionCap)

/-- Returns `true` iff the criminal action has expired by prescription under LIVE 2026
c. 1362 §§1–3 by the time definitive sentence is reached. -/
def c1362_expiredAtSentence (t : PenalTimeline) : Bool :=
  !c1362_hasEffectiveDDFDerogation t &&
  decide (c1362_baseWindow t.delictKind ≤ c1362_effectiveElapsedAtSentence t)

/-- **Mid-Trial Prescription Expiry Trap Predicate (Live 2026 Book VI)**:
`true` iff the criminal action was validly & timely filed before prescription expired,
YET expires MID-TRIAL before definitive sentence because contested litigation + appeal
exceeded c. 1362 §3's 3-year suspension cap! -/
def isMidTrialExpiryTrap (t : PenalTimeline) : Bool :=
  c1362_isTimelyFiled t && c1362_expiredAtSentence t

/-- Finite state space of reachable penal timelines spanning all 3 universal c. 1362 §1
prescription windows, pre-citation delays, realistic contested trial durations (1–6 yrs),
and DDF derogation states (no tribunal abandonment: `tribunalInactivityYears = 0`). -/
def reachableTimelines : List PenalTimeline :=
  let threeYrCases :=
    [0, 1, 2].flatMap fun pre =>
      [1, 2, 3, 4, 5, 6].map fun dur =>
        { delictKind := .standardThreeYear, commitYear := 0, victimAgeAtDelict := 30
          citationYear := pre, trialDurationYears := dur, tribunalInactivityYears := 0
          ddfDerogated := false }
  let sevenYrCases :=
    [0, 3, 5, 6].flatMap fun pre =>
      [1, 2, 3, 4, 5, 6].map fun dur =>
        { delictKind := .sevenYearEnumerated, commitYear := 0, victimAgeAtDelict := 30
          citationYear := pre, trialDurationYears := dur, tribunalInactivityYears := 0
          ddfDerogated := false }
  let twentyYrCases :=
    [false, true].flatMap fun derog =>
      [10, 17, 18, 19].flatMap fun postEighteen =>
        [1, 2, 3, 4, 5, 6].map fun dur =>
          -- Victim age 10 at delict (commitYear = 0 → turns 18 at year 8)
          { delictKind := .twentyYearMinorAbuse, commitYear := 0, victimAgeAtDelict := 10
            citationYear := 8 + postEighteen, trialDurationYears := dur
            tribunalInactivityYears := 0, ddfDerogated := derog }
  threeYrCases ++ sevenYrCases ++ twentyYrCases

/-- Exhaustive temporal hunter over `reachableTimelines` under LIVE 2026 c. 1362 §3. -/
def huntMidTrialExpiryTraps : List PenalTimeline :=
  reachableTimelines.filter isMidTrialExpiryTrap

/-- **Symbolic Characterization of Live 2026 Mid-Trial Prescription Expiry (c. 1362 §3)**:
A timely-filed criminal action expires mid-trial under 2021 c. 1362 §3 IF AND ONLY IF
it has no effective DDF derogation AND `baseWindow ≤ preCitationElapsed + (trialDuration - 3)`. -/
theorem mid_trial_expiry_iff (t : PenalTimeline) (hTimely : c1362_isTimelyFiled t = true) :
    isMidTrialExpiryTrap t = true ↔
      c1362_hasEffectiveDDFDerogation t = false ∧
      c1362_baseWindow t.delictKind ≤ c1362_preCitationElapsed t + (t.trialDurationYears - 3) := by
  simp only [isMidTrialExpiryTrap, hTimely, Bool.true_and, c1362_expiredAtSentence,
    c1362_effectiveElapsedAtSentence, Bool.and_eq_true, Bool.not_eq_true']
  exact and_congr_right fun _ => decide_eq_true_iff

/-- **Live 2026 Defect Discovery — Exhaustive Temporal Hunter Finds 17 Mid-Trial Expiry Traps!**:
Across the 90 reachable timely-filed timelines spanning all three c. 1362 §1 windows,
LIVE 2026 c. 1362 §3 produces **17 concrete mid-trial prescription expiry traps**
(6 in the 3-year window, 5 in the 7-year window, and 6 in the 20-year c. 1398 §1 window
absent DDF derogation), hitting EVERY prescription tier! -/
theorem live_2026_mid_trial_expiry_traps_discovered :
    reachableTimelines.length = 90 ∧
    huntMidTrialExpiryTraps.length = 17 ∧
    (huntMidTrialExpiryTraps.any (fun t => decide (t.delictKind = .standardThreeYear))) = true ∧
    (huntMidTrialExpiryTraps.any (fun t => decide (t.delictKind = .sevenYearEnumerated))) = true ∧
    (huntMidTrialExpiryTraps.any (fun t => decide (t.delictKind = .twentyYearMinorAbuse))) = true := by
  decide

/-- **Concrete Named Mid-Trial Expiry Witnesses Across All Three c. 1362 Windows**:
1. **3-year delict** cited at year 2 (timely), contested trial + appeal takes 4 years → expires!
2. **7-year c. 1376 financial delict** cited at year 5 (timely), complex trial takes 5 years → expires!
3. **20-year c. 1398 §1 minor-abuse delict** (victim age 10, turns 18 at year 8) cited at year 26
   (victim age 36, timely), contested trial takes 5 years without DDF derogation → expires! -/
theorem concrete_mid_trial_expiry_witnesses :
    isMidTrialExpiryTrap
      { delictKind := .standardThreeYear, commitYear := 0, victimAgeAtDelict := 30
        citationYear := 2, trialDurationYears := 4 } = true ∧
    isMidTrialExpiryTrap
      { delictKind := .sevenYearEnumerated, commitYear := 0, victimAgeAtDelict := 30
        citationYear := 5, trialDurationYears := 5 } = true ∧
    isMidTrialExpiryTrap
      { delictKind := .twentyYearMinorAbuse, commitYear := 0, victimAgeAtDelict := 10
        citationYear := 26, trialDurationYears := 5, ddfDerogated := false } = true := by
  decide

/-! ### Candidate Legislative Patch (`PatchTollingUntilDefinitiveSentence`) & Zero-Regression Proofs -/

/-- **Candidate Legislative Patch to c. 1362 §3 (`PatchTollingUntilDefinitiveSentence`)**:
Once the accused is timely cited (c. 1723) or notified (c. 1720 n. 1°), prescription remains
tolled throughout active judicial or administrative litigation until definitive sentence;
the 3-year clock resumes ONLY upon tribunal *inactivity* (`tribunalInactivityYears > 3`),
NOT during active litigation! Untimely filings remain strictly prescribed. -/
def c1362_expiredAtSentencePatched (t : PenalTimeline) : Bool :=
  if c1362_hasEffectiveDDFDerogation t then
    false
  else if c1362_isTimelyFiled t then
    decide (c1362_baseWindow t.delictKind ≤
      c1362_preCitationElapsed t + (t.tribunalInactivityYears - c1362_3_suspensionCap))
  else
    decide (c1362_baseWindow t.delictKind ≤ c1362_preCitationElapsed t)

/-- Mid-trial expiry trap predicate under `PatchTollingUntilDefinitiveSentence`. -/
def isMidTrialExpiryTrapPatched (t : PenalTimeline) : Bool :=
  c1362_isTimelyFiled t && c1362_expiredAtSentencePatched t

/-- Exhaustive temporal hunter under the legislative patch. -/
def huntMidTrialExpiryTrapsPatched : List PenalTimeline :=
  reachableTimelines.filter isMidTrialExpiryTrapPatched

/-- **Patch Verification 2A (Exhaustive Grid = Zero Traps)**:
Under `PatchTollingUntilDefinitiveSentence`, ALL 17 mid-trial expiry traps vanish (`= []`). -/
theorem patch_eliminates_all_grid_expiry_traps :
    huntMidTrialExpiryTrapsPatched = [] := by
  decide

/-- **Patch Verification 2B (Universal Active-Litigation Safety Theorem)**:
For EVERY timely-filed timeline `t : PenalTimeline` (arbitrary `commitYear`, arbitrary
`trialDurationYears` — even a 10-year Rota appeal!), as long as the tribunal does not
lapse into > 3 years of inactivity (`t.tribunalInactivityYears ≤ 3`), the criminal action
NEVER expires mid-trial under the patch! -/
theorem patch_eliminates_all_active_trial_expiry_traps (t : PenalTimeline)
    (hTimely : c1362_isTimelyFiled t = true)
    (hActive : t.tribunalInactivityYears ≤ 3) :
    isMidTrialExpiryTrapPatched t = false := by
  unfold isMidTrialExpiryTrapPatched c1362_expiredAtSentencePatched
  have hLt : c1362_preCitationElapsed t < c1362_baseWindow t.delictKind := by
    simp only [c1362_isTimelyFiled, Bool.and_eq_true, decide_eq_true_eq] at hTimely
    exact hTimely.2
  cases c1362_hasEffectiveDDFDerogation t
  · simp only [hTimely, Bool.false_eq_true, ↓reduceIte, Bool.true_and,
      decide_eq_false_iff_not, c1362_3_suspensionCap]
    omega
  · simp [hTimely]

/-- **Patch Zero-Regression Proof 2C (Untimely Filings Remain Strictly Barred)**:
Any criminal action filed AFTER the initial 3/7/20-year prescription window (without an
effective DDF derogation) remains strictly prescribed under the patch — the patch does
NOT revive already-prescribed actions! -/
theorem untimely_filing_still_prescribed_under_patch (t : PenalTimeline)
    (hNoDerog : c1362_hasEffectiveDDFDerogation t = false)
    (hLate : c1362_baseWindow t.delictKind ≤ c1362_preCitationElapsed t) :
    c1362_expiredAtSentencePatched t = true := by
  have hNotTimely : c1362_isTimelyFiled t = false := by
    unfold c1362_isTimelyFiled
    cases decide (t.commitYear ≤ t.citationYear)
    · rfl
    · simp only [Bool.true_and, decide_eq_false_iff_not]
      omega
  simp [c1362_expiredAtSentencePatched, hNoDerog, hNotTimely, hLate]

/-- **Patch Safeguard Proof 2D (True Tribunal Abandonment Still Prescribes)**:
If a tribunal truly abandons a timely-filed case for > 3 years of complete inactivity
(e.g., 2 years pre-citation + 4 years of tribunal inactivity on a 3-year delict), the
accused's protection against indefinite dormant proceedings STILL causes prescription! -/
theorem abandoned_tribunal_inactivity_still_prescribes_under_patch :
    c1362_expiredAtSentencePatched
      { delictKind := .standardThreeYear, commitYear := 0, victimAgeAtDelict := 30
        citationYear := 2, trialDurationYears := 4, tribunalInactivityYears := 4
        ddfDerogated := false } = true := by
  decide

/-! ## Section 3: Live 2026 Cross-Book Penal / Clerical Interaction Hunters -/

/-! ### Hunter A: Dismissed Cleric × Un-dispensed Celibacy Trap (Book II cc. 290–291 × Book IV c. 1087) -/

/-- Modes of remaining in or losing the clerical state under Book II **c. 290**:
> *«Sacra ordinatio, semel valide recepta, numquam irrita fit. Clericus tamen statum
> clericalem amittit: 1° sententia iudiciali aut decreto administrativo, quo invalida
> sacra ordinatio declaratur; 2° poena dimissionis legitime irrogata; 3° rescripto
> Apostolicae Sedis...»* -/
inductive ClericalStateLossMode where
  /-- Remains in the clerical state. -/
  | activeCleric
  /-- c. 290 n. 1°: Judicial sentence or administrative decree declaring ordination invalid. -/
  | declaredInvalidOrdination_c290_1
  /-- c. 290 n. 2°: Legitimately imposed penalty of dismissal from the clerical state. -/
  | penalDismissal_c290_2
  /-- c. 290 n. 3°: Rescript of the Apostolic See granting loss of clerical state. -/
  | apostolicRescript_c290_3
  deriving DecidableEq, Repr, BEq

/-- State tuple for sweeping Book II cc. 290–292 × Book IV c. 1087 interactions. -/
structure ClericalStatusCase where
  receivedOrdination : Bool
  lossMode : ClericalStateLossMode
  hasPapalCelibacyDispensation : Bool
  deriving DecidableEq, Repr, BEq

/-- Independent Book II c. 290 clause: *«Sacra ordinatio, semel valide recepta, numquam
irrita fit»* — valid ordination persists across penal dismissal (n. 2°) and rescript (n. 3°);
only a declaration of initial invalidity (n. 1°) means no valid sacred order exists. -/
def c290_hasValidSacredOrder (c : ClericalStatusCase) : Bool :=
  c.receivedOrdination && decide (c.lossMode ≠ .declaredInvalidOrdination_c290_1)

/-- Independent Book II c. 292 clause: a cleric who loses the clerical state loses all
rights proper to the clerical state and is no longer bound by general clerical obligations
(*salvo praescripto can. 291*). -/
def c292_holdsClericalRightsAndStatus (c : ClericalStatusCase) : Bool :=
  c.receivedOrdination && decide (c.lossMode = .activeCleric)

/-- Independent Book II c. 291 clause:
*«Praeter casus de quibus in can. 290, n. 1, amissio status clericalis non secumfert
dispensationem ab obligatione caelibatus, quae ab uno tantum Romano Pontifice conceditur.»* -/
def c291_boundByCelibacyObligation (c : ClericalStatusCase) : Bool :=
  c290_hasValidSacredOrder c && !c.hasPapalCelibacyDispensation

/-- Independent Book IV c. 1087 clause:
*«Invalide matrimonium attentant, qui in sacris ordinibus sunt constituti.»*
Valid marriage requires either no valid sacred order OR a papal dispensation from celibacy
and the sacred-orders impediment (cc. 291, 1078 §2 n. 1°, 1087). -/
def c1087_canValidlyMarry (c : ClericalStatusCase) : Bool :=
  !(c290_hasValidSacredOrder c && !c.hasPapalCelibacyDispensation)

/-- **Dismissed Cleric × Un-dispensed Celibacy Trap Predicate**:
A person who has LOST clerical status/rights under Book II cc. 290/292 (appearing as a
layperson in ordinary canonical life), yet remains bound by celibacy under c. 291 and
attempts marriage **INVALIDLY** under Book IV c. 1087! -/
def isDismissedClericCelibacyTrap (c : ClericalStatusCase) : Bool :=
  c.receivedOrdination &&
  !c292_holdsClericalRightsAndStatus c &&
  c291_boundByCelibacyObligation c &&
  !c1087_canValidlyMarry c

/-- Complete 16-state space of `(receivedOrdination, lossMode, hasPapalCelibacyDispensation)`. -/
def allClericalStatusCases : List ClericalStatusCase :=
  [false, true].flatMap fun ord =>
    [.activeCleric, .declaredInvalidOrdination_c290_1,
     .penalDismissal_c290_2, .apostolicRescript_c290_3].flatMap fun mode =>
      [false, true].map fun disp =>
        ⟨ord, mode, disp⟩

/-- Exhaustive Book II × Book IV trap hunter. -/
def huntDismissedClericCelibacyTraps : List ClericalStatusCase :=
  allClericalStatusCases.filter isDismissedClericCelibacyTrap

/-- **Hunter A Exact Exhaustive Theorem (Book II cc. 290–292 × Book IV c. 1087)**:
Exhaustively sweeping all 16 combinations of `(receivedOrdination, lossMode, papalDispensation)`
isolates **EXACTLY TWO** real-world pastoral/canonical trap states:
1. Penal dismissal (c. 290 n. 2°) without papal celibacy dispensation;
2. Rescript loss of clerical state (c. 290 n. 3°) without papal celibacy dispensation.
In both states, the man is stripped of clerical rights under Book II yet STILL contracts an
**INVALID** marriage under Book IV c. 1087! -/
theorem hunterA_dismissed_cleric_celibacy_trap_exact :
    allClericalStatusCases.length = 16 ∧
    huntDismissedClericCelibacyTraps =
      [ ⟨true, .penalDismissal_c290_2, false⟩
      , ⟨true, .apostolicRescript_c290_3, false⟩ ] := by
  decide

/-- **Book II c. 290 n. 1° Contrast (Declared Invalid Ordination Is NOT a Trap)**:
When ordination is declared invalid under c. 290 n. 1°, celibacy never bound (c. 291
*praeter casus de quibus in can. 290, n. 1*) and marriage is valid under c. 1087. -/
theorem c290_invalid_ordination_not_a_trap (ord disp : Bool) :
    let c : ClericalStatusCase := ⟨ord, .declaredInvalidOrdination_c290_1, disp⟩
    c291_boundByCelibacyObligation c = false ∧
    c1087_canValidlyMarry c = true ∧
    isDismissedClericCelibacyTrap c = false := by
  cases ord <;> cases disp <;> decide

/-- **Book II c. 290 + c. 291 Resolution (Papal Dispensation Resolves Trap While Preserving Indelibility)**:
Granting a papal celibacy dispensation removes the c. 1087 marriage invalidity trap,
while c. 290's indelible valid sacred ordination remains untouched (`c290_hasValidSacredOrder = true`). -/
theorem papal_celibacy_dispensation_resolves_trap_preserving_indelibility
    (mode : ClericalStateLossMode) (hNotInv : mode ≠ .declaredInvalidOrdination_c290_1) :
    let c : ClericalStatusCase := ⟨true, mode, true⟩
    c290_hasValidSacredOrder c = true ∧
    c291_boundByCelibacyObligation c = false ∧
    c1087_canValidlyMarry c = true ∧
    isDismissedClericCelibacyTrap c = false := by
  cases mode <;> simp at hNotInv <;> decide

/-! ### Hunter B: Principal vs. Necessary Accomplice *Latae Sententiae* Asymmetric Split (Book VI cc. 1323, 1324 §3 × c. 1329 §2) -/

/-- Representative intrinsically evil *latae sententiae* excommunication delicts under
2021 revised Book VI for accomplice-split analysis. -/
inductive LataeExcommDelict where
  /-- 2021 c. 1397 §2 (pre-2021 c. 1398): Procured abortion. -/
  | procuredAbortion_c1397_2
  /-- 2021 c. 1382 §1 (pre-2021 c. 1367): Desecration of consecrated species. -/
  | desecrationOfSpecies_c1382_1
  deriving DecidableEq, Repr, BEq

/-- Catholic actor acting with *dolus* and use of reason, parameterized by age and grave fear. -/
structure DelictActor where
  age : Nat
  underGraveFear : Bool
  deriving DecidableEq, Repr, BEq

/-- Full state of a principal-accomplice pair on a *latae sententiae* excommunication delict. -/
structure AccomplicePairCase where
  delict : LataeExcommDelict
  principal : DelictActor
  accomplice : DelictActor
  /-- c. 1329 §2 (*sine eorum opera delictum patratum non esset*): whether the delict
  could NOT have been committed without the unnamed accomplice's assistance. -/
  accompliceNecessary : Bool
  deriving DecidableEq, Repr, BEq

/-- Independent Book VI cc. 1323 n. 1° & 1324 §1 nn. 4°–5°, §3 evaluator:
For an intrinsically evil *latae sententiae* delict committed with *dolus*, a Catholic
actor incurs the *latae sententiae* excommunication iff they are NOT under 16 (c. 1323 n. 1°),
NOT aged 16–17 (c. 1324 §1 n. 4°, §3), and NOT acting under grave fear (c. 1324 §1 n. 5°, §3). -/
def actorIncursLataeExcomm (a : DelictActor) : Bool :=
  decide (18 ≤ a.age) && !a.underGraveFear

/-- Independent Book VI c. 1329 §2 evaluator for an unnamed accomplice:
*«In poenam latae sententiae delicto adnexam incurrunt complices, qui in lege vel praecepto
non nominantur, si sine eorum opera delictum patratum non esset, et poena sit talis naturae,
ut ipsos afficere possit...»*
Because c. 1329 §2 turns on objective causal necessity (`accompliceNecessary = true`) and
the accomplice's own imputability/shields, an adult uncoerced necessary accomplice incurs
*latae sententiae* excommunication EVEN WHEN the principal is personally shielded! -/
def accompliceIncursLataeExcomm (c : AccomplicePairCase) : Bool :=
  c.accompliceNecessary && actorIncursLataeExcomm c.accomplice

/-- **Asymmetric Split Predicate (Principal Shielded, Necessary Accomplice Excommunicated)**:
`true` iff the principal incurs NO *latae sententiae* excommunication (shielded by c. 1323
or c. 1324 §3), while the unnamed necessary accomplice DOES incur *latae sententiae*
excommunication under c. 1329 §2! -/
def isPrincipalShieldedAccompliceExcommunicated (c : AccomplicePairCase) : Bool :=
  !actorIncursLataeExcomm c.principal && accompliceIncursLataeExcomm c

/-- Exhaustive 72-state sweep per delict over `(principalAge ∈ [15, 17, 18], principalFear,
accompliceAge ∈ [15, 17, 18], accompliceFear, accompliceNecessary)` — capturing the exact
canonical age thresholds (15 < 16 per c. 1323 n. 1°, 17 ∈ [16, 18) per c. 1324 §1 n. 4°,
18 = majority per c. 97 §1). -/
def accomplicePairCasesFor (d : LataeExcommDelict) : List AccomplicePairCase :=
  [15, 17, 18].flatMap fun pAge =>
    [false, true].flatMap fun pFear =>
      [15, 17, 18].flatMap fun aAge =>
        [false, true].flatMap fun aFear =>
          [false, true].map fun nec =>
            ⟨d, ⟨pAge, pFear⟩, ⟨aAge, aFear⟩, nec⟩

/-- Complete 144-state sweep across both *latae sententiae* excommunication delicts
(`procuredAbortion_c1397_2` and `desecrationOfSpecies_c1382_1`). -/
def allAccomplicePairCases : List AccomplicePairCase :=
  accomplicePairCasesFor .procuredAbortion_c1397_2 ++
  accomplicePairCasesFor .desecrationOfSpecies_c1382_1

/-- Exhaustive Hunter B over all 144 principal-accomplice states. -/
def huntAccompliceAsymmetrySplits : List AccomplicePairCase :=
  allAccomplicePairCases.filter isPrincipalShieldedAccompliceExcommunicated

private theorem hunterB_per_delict_sweep (d : LataeExcommDelict) :
    (accomplicePairCasesFor d).length = 72 ∧
    ((accomplicePairCasesFor d).filter isPrincipalShieldedAccompliceExcommunicated).length = 5 ∧
    ((accomplicePairCasesFor d).filter isPrincipalShieldedAccompliceExcommunicated).all (fun c =>
      c.accompliceNecessary && decide (18 ≤ c.accomplice.age) && !c.accomplice.underGraveFear) = true := by
  cases d <;> decide

/-- **Hunter B Exhaustive Sweep Theorem (Book VI cc. 1323, 1324 §3 × c. 1329 §2)**:
Across all **144** swept states, Hunter B constructively discovers **EXACTLY 10** concrete
asymmetric split states (5 shielded principal profiles × 1 unshielded adult accomplice ×
`necessary = true` × 2 delicts) where the principal incurs NO *latae sententiae* censure
yet the necessary adult accomplice DOES incur *latae sententiae* excommunication! -/
theorem hunterB_accomplice_asymmetry_sweep :
    allAccomplicePairCases.length = 144 ∧
    huntAccompliceAsymmetrySplits.length = 10 ∧
    huntAccompliceAsymmetrySplits.all (fun c =>
      c.accompliceNecessary && decide (18 ≤ c.accomplice.age) && !c.accomplice.underGraveFear) = true := by
  have h1 := hunterB_per_delict_sweep .procuredAbortion_c1397_2
  have h2 := hunterB_per_delict_sweep .desecrationOfSpecies_c1382_1
  refine ⟨?_, ?_, ?_⟩
  · simp [allAccomplicePairCases, h1.1, h2.1]
  · simp [huntAccompliceAsymmetrySplits, allAccomplicePairCases, List.filter_append, h1.2.1, h2.2.1]
  · simp [huntAccompliceAsymmetrySplits, allAccomplicePairCases, List.filter_append,
      List.all_append, h1.2.2, h2.2.2]

/-- **Exact Symbolic Characterization of the Principal/Accomplice Split (cc. 1323, 1324 §3, 1329 §2)**:
An asymmetric split (principal shielded, accomplice excommunicated) occurs IF AND ONLY IF:
1. the principal is either a minor (`age < 18`) OR under grave fear, AND
2. the accomplice is an adult (`18 ≤ age`), NOT under grave fear, AND causally necessary! -/
theorem accomplice_asymmetry_split_iff (c : AccomplicePairCase) :
    isPrincipalShieldedAccompliceExcommunicated c = true ↔
      (c.principal.age < 18 ∨ c.principal.underGraveFear = true) ∧
      c.accompliceNecessary = true ∧
      18 ≤ c.accomplice.age ∧
      c.accomplice.underGraveFear = false := by
  unfold isPrincipalShieldedAccompliceExcommunicated accompliceIncursLataeExcomm
    actorIncursLataeExcomm
  cases c.principal.underGraveFear <;>
  cases c.accomplice.underGraveFear <;>
  cases c.accompliceNecessary <;>
    simp <;> omega

/-- **Boundary 1 (Non-Necessary Accomplice Never Triggers Split — c. 1329 §2)**:
If the delict could have been committed without the unnamed accomplice's assistance,
that accomplice NEVER incurs *latae sententiae* excommunication. -/
theorem non_necessary_accomplice_never_splits (c : AccomplicePairCase)
    (hNotNec : c.accompliceNecessary = false) :
    isPrincipalShieldedAccompliceExcommunicated c = false := by
  simp [isPrincipalShieldedAccompliceExcommunicated, accompliceIncursLataeExcomm, hNotNec]

/-- **Boundary 2 (Minor Accomplice Never Triggers Split — c. 1323 n. 1° & c. 1324 §1 n. 4°, §3)**:
Any accomplice under age 18 is themselves shielded from *latae sententiae* penalties,
so an asymmetric split can never occur against a minor accomplice. -/
theorem minor_accomplice_never_splits (c : AccomplicePairCase)
    (hMinor : c.accomplice.age < 18) :
    isPrincipalShieldedAccompliceExcommunicated c = false := by
  have hNotGe : ¬ (18 ≤ c.accomplice.age) := by omega
  simp [isPrincipalShieldedAccompliceExcommunicated, accompliceIncursLataeExcomm,
    actorIncursLataeExcomm, hNotGe]

/-- **Concrete Textbook Witnesses (Procured Abortion c. 1397 §2 × c. 1324 §3 × c. 1329 §2)**:
1. A 15-year-old girl (exempt under c. 1323 n. 1°) or 25-year-old woman coerced by grave
   fear (shielded under c. 1324 §1 n. 5°, §3) who procures an abortion incurs NO *latae
   sententiae* excommunication;
2. The uncoerced 35-year-old adult without whose assistance the abortion would not have
   occurred DOES incur *latae sententiae* excommunication under c. 1329 §2! -/
theorem coerced_or_minor_abortion_necessary_adult_accomplice_split :
    isPrincipalShieldedAccompliceExcommunicated
      ⟨.procuredAbortion_c1397_2, ⟨15, false⟩, ⟨35, false⟩, true⟩ = true ∧
    isPrincipalShieldedAccompliceExcommunicated
      ⟨.procuredAbortion_c1397_2, ⟨25, true⟩, ⟨35, false⟩, true⟩ = true ∧
    isPrincipalShieldedAccompliceExcommunicated
      ⟨.procuredAbortion_c1397_2, ⟨25, true⟩, ⟨35, false⟩, false⟩ = false := by
  decide

end CanonLaw.AmendmentAuditor
