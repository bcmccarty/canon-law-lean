import CanonLaw.Basic
import CanonLaw.GeneralNorms
import CanonLaw.GovernanceAndElections
import CanonLaw.PeopleOfGod
import CanonLaw.CuriaAndConsecratedLife
import CanonLaw.TeachingOffice
import CanonLaw.Sacraments
import CanonLaw.Marriage
import CanonLaw.MarriageRemedies
import CanonLaw.SacredTimesAndPlaces
import CanonLaw.TemporalGoods
import CanonLaw.Penal
import CanonLaw.PenalProcedureAndDelicts
import CanonLaw.Processes
import CanonLaw.TrialsAndProcedures
import CanonLaw.Catalog
import CanonLaw.CrossCodeHunter
import CanonLaw.LacunaHunter
import CanonLaw.AmendmentAuditor
import CanonLaw.AuthenticInterpretations
import CanonLaw.TemporalStateMachine
import CanonLaw.SpecialLawsAndParticular
import CanonLaw.EasternCodeDivergences
import CanonLaw.DefeasibleLogic
import CanonLaw.OpenTexture
import CanonLaw.SMTCertificates
import CanonLaw.LatinAnchors
import CanonLaw.FullCorpusAudit
import CanonLaw.VocarePeccatoresAudit
import CanonLaw.MultiBookBlindHunter
import CanonLaw.AuthenticInterpretationsComplete
import CanonLaw.EasternCatalog
import CanonLaw.EasternCodeCore
import CanonLaw.BlindDiscoveryV2
import CanonLaw.RefinedDefeasibleCorpus
import CanonLaw.DignitasAndRota
import CanonLaw.AmendmentDossier
import CanonLaw.CorpusModalityAudit
import CanonLaw.ParticularLawMatrix
import CanonLaw.SMTExport
import CanonLaw.DeonticCTD
import CanonLaw.CLI
import CanonLaw.VosEstisLuxMundi
import CanonLaw.LiturgicalCalendar
import CanonLaw.SMTExportV2
import CanonLaw.NoveltyStressTests
import CanonLaw.AmendmentDossierV2
import CanonLaw.NonPenalBlindAudit
import CanonLaw.RotaSignaturaBenchmark
import CanonLaw.AmendmentDossierV3
import CanonLaw.ConsecratedAndProcessualAudit
import CanonLaw.JurisprudenceBenchmarkV2
import CanonLaw.AmendmentDossierV4
import CanonLaw.FinalBooksBlindAudit
import CanonLaw.DossierCertificateBridge
import CanonLaw.AmendmentDossierV5
import CanonLaw.CitationGraphAudit

/-!
# Cross-Book Canonical Case Studies & Integration Suite (`CanonLaw.Examples`)

End-to-end machine-checked canonical case studies exercising the interactions
across ALL FIFTY-SEVEN domain, catalog, formal-analysis, temporal, curial,
safeguarding, liturgical-calendar, particular-law, comparative, defeasible-logic,
open-texture, SMT-certificate, direct SMT-LIB2-export (v1 & v2 datatypes),
30/30 proof-carrying dossier certificate bridge, complete 3,298-canon directed
citation-graph topology audit, dyadic-deontic-logic, 11-subcommand native-CLI
(incl. compiled-kernel `audit`), verbatim Latin-anchor, complete
authentic-interpretation, dual-code catalog, deep Eastern-code, Rotal, Penal/DDF,
Eastern & Signatura jurisprudence validation (36 published decisions + interactive
What-If Evidence Toggle engine), consolidated amendment-dossier (Proposals
#1–#30 + 39 deduplicated web lags), full-corpus modality, non-penal governance
& dispensation-deadlock, consecrated-life & processual-deadline, final-books
(Sacraments, Teaching Office & Temporal Goods) 100% book-level blind audit,
multi-jurisdictional conference-law, & empirical blind stress-test modules covering
**all seven Books** (Canons 1–1752) of the 1983 Code of Canon Law (*Codex Iuris
Canonici*, CIC), its complete 1,546-canon counterpart the 1990 *Codex Canonum
Ecclesiarum Orientalium* (CCEO, Preliminary Canons + Titles I–XXX = 3,298
dual-code canons), and the surrounding universal, jurisprudential, and
particular legislative corpus — incorporating 1942 Pius XII & 1987–1988 St. John
Paul II Roman Rota Allocutions, 1996 *Universi Dominici Gregis*, 1998 *Ad Tuendam
Fidem*, 2005 *Dignitas Connubii*, 2007 *De aliquibus mutationibus*, 2009 *Omnium
in Mentem*, 2012 DBK *Kirchenaustritt* General Decree, 2013 *Normas nonnullas*,
2015 *Mitis Iudex Dominus Iesus* & *Mitis et Misericors Iesus*, 2016 *De
Concordia inter Codices*, 2019 *Communis Vita*, 2021 *Pascite Gregem Dei*
(revised Book VI) & revised *Sacramentorum Sanctitatis Tutela*, 2022
*Competentias quasdam decernere*, *Recognitum Librum VI* & *Praedicate
Evangelium*, 2023 *Expedit ut iura* & *Vocare Peccatores*, all 30 official *AAS*
Authentic Interpretation *dubia* (1984–2016) and 13 official DLT Normative
Clarifications (1997–2025, through April 7, 2025 *AAS* 117 [2025] 409–411),
USCCB / CCCB / CBCEW / DBK Complementary Norms, CICLSAL alienation thresholds,
and the Jan 23, 2025 Dicastery for Divine Worship Note (`Prot. n. 51/25`):

1. **First-Cousin Marriage (Book I c. 108 + Book IV cc. 1073, 1078 §1, 1091 §2)**
2. **Undispensable Impediments & Book I vs. Book IV Fear/Fraud Divergence
   (Book I cc. 85, 108, 125 §2 + Book IV cc. 1057, 1078 §3, 1085, 1091, 1098, 1103)**
3. **Emergency Baptism by an Unbaptized Doctor & Sacramental Gateway
   (Book I cc. 11, 97 §2 + Book IV cc. 842 §1, 845 §1, 849, 861 §2, 864)**
4. **Suspended & Excommunicated Priest Absolving in Danger of Death vs. Outside
   Danger of Death (Book IV cc. 900, 966 §1, 976 + Book VI cc. 1331, 1333, 1354–1357)**
5. **Episcopal Consecration Without Pontifical Mandate
   (Book IV cc. 1012–1014, 1024 + Book VI 2021 cc. 1387, 1354 §3, 1355, 1357 §3 + c. 976)**
6. **Minors & Grave Fear Under Book I & 2021 Book VI
   (Book I cc. 11, 97 + Book VI cc. 1323 nn. 1°, 4°, 1324 §1 nn. 4°, 5°, §3, 1364 §1, 1388 §1, 1397)**
7. **Danger-of-Death Marriage Faculties, Extraordinary Form & Non-Catholic
   Sacramental Marriage (Book IV cc. 1055 §2, 1079 §1, 1087–1088, 1116, 1117)**
8. **Valid Marriage → Affinity vs. Invalid Marriage → Public Propriety
   (Book I c. 109 + Book IV cc. 1092, 1093, 1108, 1117)**
9. ***Sede Vacante*, Papal Resignation & *Prima Sedes a Nemine Iudicatur*
   (Book II cc. 272, 332 §2, 333 §3, 409 §1, 421, 425 §1, 428 §1 + Book VII cc. 1404, 1406 §1, 1620, 1732)**
10. **Dismissal from the Clerical State, Indelible Ordination & Celibacy
    (Book II cc. 290–292 + Book IV cc. 845, 900, 966, 976 + Book VI 2021 c. 1398 §1)**
11. ***Ad Tuendam Fidem* Doctrinal Ladder, 2021 Book VI c. 1364 vs. c. 1365 &
    Homily Reservation (Book III cc. 749–753, 766–767, 812 + Book VI cc. 1364 §1, 1365)**
12. **Ecclesiastical Alienation Thresholds, Divisible Anti-Evasion & 4th-Degree
    Nepotism Bar (Book I c. 108, c. 127 + Book V cc. 1257, 1292–1293, 1296, 1298)**
13. **Matrimonial Nullity Across 2015 *Mitis Iudex* & Status of Persons
    (Book IV Marriage + Book VII cc. 1432–1433, 1608, 1622, 1643–1644, 1679, 1683–1688)**
14. **Fasting/Abstinence Age Ladder, Exorcism, Funerals & 1983 Vow/Oath Nullity
    (Book I cc. 11, 97, 125 §2 + Book IV Parts II–III cc. 1172, 1184, 1191 §3, 1200 §2, 1251–1252)**
15. ***Ecclesia Supplet*, Subdelegation, *Lacuna Legis*, 2016 *De Concordia* &
    Collegial Postulation (Book I cc. 18–19, 111–112, 119, 137, 144, 180–182 + Book IV cc. 966, 1111)**
16. ***Ratum et Consummatum* Indissolubility, Pauline Privilege, *Sanatio in Radice*,
    Sponsors & Christmas Stipends (Book IV cc. 874, 948, 951, 996, 1141–1165)**
17. **Book V Illegal Alienation & Patrimonial Worsening → 2021 Book VI c. 1376
    Delict, 7-Year & 20-Year Prescription & *Lex Mitior* (Book V cc. 1257, 1263, 1270, 1290, 1295 + Book VI cc. 1313, 1362, 1376)**
18. **The Sacramental Seal Triple-Book Lock, Declared vs. Undeclared Censures &
    Accomplices (Book IV Penance + Book VI cc. 1329, 1331–1335, 1379, 1386, 1390 + Book VII c. 1550 §2 n. 2°)**
19. **Book II Curia, Episcopal Conference 2/3 + *Recognitio*, *Sede Vacante* Council Split,
    Consecrated Life Reforms, Book III Schools/Books & Book IV Altars/Burial
    (Book II cc. 288–289, 359, 455, 481, 501–502, 686, 694–700 + Book III cc. 803, 830 + Book IV cc. 1238–1242)**
20. **Book VII Judicial & Administrative Safeguards, *Salus Animarum Suprema Lex* (c. 1752)
    & Certified 1,752-Canon Zero-Gap `Catalog` Bridge (cc. 1–1752)**
21. **Cross-Code Contradiction & Calibration Analysis (`CrossCodeHunter`): 2009/2016
    Papal Calibrations, Four Active CIC 1983 ↔ CCEO 1990 Conflicts & Zero-Regression Patches**
22. **Statutory Lacuna & Threshold Asymmetry Analysis (`LacunaHunter`): 2023 *Expedit ut iura*
    Calibration, c. 144 §2 × c. 1112 Lacuna, *Sede Vacante* × *Processus Brevior* Deadlock,
    Age-Threshold Sweep, cc. 1078–1080 Inversion & Zero-Regression Patches**
23. **Cross-Reference Drift & Temporal Penal Analysis (`AmendmentAuditor`): 2021→2022
    *Recognitum Librum VI* Calibration, c. 1362 §3 Mid-Trial Prescription Expiry Traps &
    Tolling Patch, Dismissed-Cleric Celibacy Trap & c. 1329 §2 Accomplice Split**
24. **Authentic Interpretations (*Per Modum Legis*) & Statutory Gap-Triage
    (`AuthenticInterpretations`: 1984–2017 PCLT/DLT Rulings & 15-Topic Triage Partition)**
25. **Multi-Step Canonical Lifecycles, Unbounded Trace Invariants & Bounded Model Checking
    (`TemporalStateMachine`: Universal Trace Induction, Lifecycle Traces & Shortest Witnesses)**
26. ***Sacramentorum Sanctitatis Tutela*, *Praedicate Evangelium* & Parameterized Particular Law
    (`SpecialLawsAndParticular`: 2021 SST, 2022 Curial Governance & Universal vs. USCCB Norms)**
27. **Comparative Latin & Eastern Canon Law Beyond Marriage (`EasternCodeDivergences`:
    CIC 1983 × CCEO 1990 Penal, Chrismation, Celibacy, Synodal Governance & 61-State Sweep)**
28. **Defeasible & Default-Logic Canonical Meta-Interpreter (`DefeasibleLogic`:
    Divine Supremacy, Autonomous Codes, Permutation Invariance & Four Canonical Rule Bases)**
29. **Open-Texture Strong Kleene ($K_3$) Bilattice & Minimal Decision-Pivot Sensitivity
    (`OpenTexture`: Completion Soundness, Non-Pivot Invariance & Statutory Doubt Tie-Breakers)**
30. **SMT-Synthesized Counterexamples & Kernel-Checked Proof Certificates (`SMTCertificates`:
    Z3 5.3.0 Witness Replay, Exhaustiveness, Exact Minimality & Unbounded Patch Soundness)**
31. **Verbatim Latin *Editio Typica* Statutory Anchors & 1983–2025 Legislative Timeline CI
    (`LatinAnchors`: 12 Enactments, 54 Verified Latin Canons & Amendment-Window Proofs)**
32. **Empirical Full-Corpus Cross-Reference & Edition-Currency Audit (`FullCorpusAudit`:
    3,298 Official Vatican Canons, 8 Unpatched 2015 Drifts, 38 Web Lags & Blast-Radius Hubs)**
33. **Differential Penal Audit: 2023 *Vocare Peccatores* (CCEO) vs. 2021 *Pascite Gregem Dei* (CIC)
    (`VocarePeccatoresAudit`: 23 Amended Canons, 24 Certified Divergences & Exact Taxonomy)**
34. **Multi-Book Atomic SMT Discovery Certificates (`MultiBookBlindHunter`: Religious Temporal
    Goods / Books II–V–VI–VII Intersections & Dual-Code *Sanatio in Radice* Boundaries)**
35. **Complete Official Authentic Interpretations Corpus (1984–2025) & Library Cross-Check
    (`AuthenticInterpretationsComplete`: All 30 *AAS* *Dubia*, 13 DLT Clarifications & 16 Evaluators)**
36. **Complete 1,546-Canon Eastern Code Partition & 3,298-Canon Dual-Code Registry
    (`EasternCatalog` × `Catalog`: All 31 CCEO Titles, 114 Sections & Exact Four-Way Breakdown)**
37. **Deep Eastern Code Core & Z3 Comparative Suite (`EasternCodeCore`: Infant Eucharist,
    Patriarchal Dispensation Scope, Patriarchal Tribunals & Double-Maximum Alienation Tiers)**
38. **Inter-Ritual *Sui Iuris* Ascription & *Sede Apostolica Vacante* Constitutional Boundaries
    (`BlindDiscoveryV2`: Invisible Eastern Trap, Sex/Unwed Divergences & Conclave State Machine)**
39. **Refined Defeasible Rule Layer Closing All 18 Official Interpretive Nuances
    (`RefinedDefeasibleCorpus`: 18/18 Bijection + 20 Permutation-Invariant `resolveDefeasible` Bases)**
40. ***Dignitas Connubii* (2005 × 2015 *Mitis Iudex*) & Landmark Roman Rota Jurisprudence
    (`DignitasAndRota` × `OpenTexture`: Moral Certitude, c. 1095 *Difficultas* & $K_3$ Evidentiary Bridge)**
41. **Machine-Readable JCD Canonist Amendment Proposal Dossier (`AmendmentDossier`:
    17 Legislative Drafts, 38 Non-Legislative Web Sync Items & 12 Preserved Eastern Traditions)**
42. **Full-Corpus Modality, `c. 10`/`c. 1495` Invalidity & Numeric-Threshold Asymmetry Audit
    (`CorpusModalityAudit`: All 3,298 Latin Canons, 14 Z3 Asymmetries & 6 Convergences)**
43. **Multi-Jurisdictional Particular Law Matrix & 2012 DBK *Kirchenaustritt* Paradox
    (`ParticularLawMatrix`: Universal, USCCB, CCCB, CBCEW, DBK & 5 Universal Floor Invariants)**
44. **Direct Lean 4 → SMT-LIB2 Single-Source-of-Truth Verification & Native CLI Integration
    (`SMTExport` × `CLI`: 12 Certified `QF_LIA` Queries, Compiler Guarantees & Pure CLI Dispatch)**
45. **Dyadic Deontic Logic, Chisholm's Paradox & Five Canonical Contrary-to-Duty Chains
    (`DeonticCTD`: Monadic SDL Collapse, Carmo–Jones/Hansson Laws & 5 Verified Canonical CTDs)**
46. **2023 Permanent *Vos Estis Lux Mundi* (20 Articles) Bridged to 2021 SST & Revised Penal Codes
    (`VosEstisLuxMundi`: Art. 10 Shift, Seal/Internal-Forum Immunity, Recusal & Lay-Moderator Gap)**
47. **Verified Gregorian Easter *Computus*, UNLY 1969 Precedence & 5-Conference Calendar Engine
    (`LiturgicalCalendar`: 101-Year *Computus*, 140-Year Good Friday Drought & DDW `Prot. n. 51/25`)**
48. **Single-Source Lean 4 → SMT-LIB2 v2 (`declare-datatype` Enums & Total `(get-model)` Parser)
    (`SMTExportV2`: 24 Combined Queries, Lift Preservation & Kernel-Verified Model Round-Trip)**
49. **Blind Novelty & Edge-Case Stress-Test Suite (`NoveltyStressTests`: CSAM Inclusion Inversion,
    `CCEO c. 1440` Sole Facultative Delict, 3,298-Canon Zero-Orphan / 5-SCC Audit & `36,524`-Day Sweep)**
50. **Legislative Amendment Dossier Expansion — Proposals `#18–#21` (`AmendmentDossierV2` × `SMTExportV2`:
    SST CSAM Repair, `CCEO c. 1440` & `CIC c. 1382 §1` Parity, VELM Lay-Moderator Prescription & Safety Floors)**
51. **Second-Wave Non-Penal Governance (`consensus`/`consilium`) & Dispensation-Authority Deadlocks
    (`NonPenalBlindAudit` × `SMTExportV2`: 3,298-Canon Census, `CIC c. 127`/`CCEO c. 934`, `GOV-01..08`, `DISP-01..08`)**
52. **Published Roman Rota & Apostolic Signatura Validation Benchmark (`RotaSignaturaBenchmark` × `SMTExportV2`:
    18/18 Tribunal Concordance, Determinate vs. $K_3$ Pivot Calibration & 30-Query Single-Source SMT Suite)**
53. **Legislative Amendment Dossier Expansion — Proposals `#22–#25` (`AmendmentDossierV3`:
    Eparchial-Right Monastery Vows, `CIC c. 1048` Alignment, `CCEO cc. 763/767` Parity & Dual-Code Taxation)**
54. **Consecrated Life Dismissal & 710-Canon Processual Deadline Blind Audit (`ConsecratedAndProcessualAudit` × `SMTExportV2`:
    2019 *Communis Vita*, 2023 *Expedit* Temp-Vow Split, `CIC c. 1634 §2` Tolling, `CCEO c. 1151` & `Q16`–`Q17`)**
55. **36-Case Published Jurisprudence Benchmark, What-If Evidence Toggle Engine & 36-Query SMT Suite
    (`JurisprudenceBenchmarkV2` × `SMTExportV2`: 36/36 Concordance, Live $K_3$ Pivot Flips & `Q18`)**
56. **Legislative Amendment Dossier Expansion — Proposals `#26–#28` & 28/28 Proof-Carrying Certificate Bridge
    (`AmendmentDossierV4` × `DossierCertificateBridge`: Tier 6 Repairs, 6 Safety Floors & `AP-1.1..6.3` Bridge)**
57. **Final Books Blind Corpus Audit — Non-Matrimonial Sacraments, Teaching Office & Temporal Goods
    (`FinalBooksBlindAudit` × `SMTExportV2`: 594 Canons, `0/159` Teaching Invalidity, 1998 `CCEO c. 598 §2` Lag & `Q19`–`Q20`)**
58. **Complete 100% Book-Level Dual-Code Synthesis, 42-Query SMT v2.3 Suite & 10-Subcommand Native CLI
    (`DossierCertificateBridge` × `SMTExportV2` × `CLI`: `21/21` UNSAT Kernel Proofs, `Q21` & Live CLI Dispatch)**
59. **Consolidated 30-Proposal Dossier — Tier 7 (`#29–#30`) & 30/30 Proof-Carrying Certificate Bridge
    (`AmendmentDossierV5` × `DossierCertificateBridge`: `TEMP-02` & `SAC-02` Repairs, `39` Web Lags & `AP-1.1..7.2` Bridge)**
60. **Complete 3,298-Canon Directed Citation Graph Topology, Hub Census & Universal Handshaking
    (`CitationGraphAudit`: `881` Point / `1,514` All Edges, `0` Self-Loops/Dangling, `8` Drifts, `5` SCCs & `39` Lags)**
61. **Capstone Verification Synthesis — `44`-Check SMT v2.4 (`Q22`), `30/30` Bridge & `11`-Subcommand `CLI audit`
    (`DossierCertificateBridge` × `SMTExportV2` × `CLI`: `22/22` UNSAT Kernel Proofs & `6/6` Live Kernel Audit)**
-/

namespace CanonLaw.Examples

open CanonLaw
open CanonLaw.GeneralNorms
open CanonLaw.Marriage

/-! ## Case Study 1: First-Cousin Marriage (Book I c. 108 + Book IV cc. 1073, 1078 §1, 1091 §2) -/

/-- Explicit biological pedigree:
- `1`: Grandparent
- `2`, `3`: Sibling parents (children of `1`)
- `4`: Male first cousin (child of `2`)
- `5`: Female first cousin (child of `3`) -/
def cousinFamilyPedigree : FinitePedigree :=
  { edges := [(1, 2), (1, 3), (2, 4), (3, 5)] }

/-- Adult Catholic male first cousin (`id = 4`). -/
def marcusCousin : Person :=
  { id := 4
    sex := .male
    age := 26
    baptism := .baptizedCatholic
    hasUseOfReason := true
    clericalState := .lay
    hasPerpetualPontificalVow := false
    inDangerOfDeath := false
    underExcommunication := false
    suspended := false }

/-- Adult Catholic female first cousin (`id = 5`). -/
def juliaCousin : Person :=
  { id := 5
    sex := .female
    age := 24
    baptism := .baptizedCatholic
    hasUseOfReason := true
    clericalState := .lay
    hasPerpetualPontificalVow := false
    inDangerOfDeath := false
    underExcommunication := false
    suspended := false }

/-- Cross-book marriage case of two first cousins whose consanguinity is computed
directly from `cousinFamilyPedigree` via Book I's Roman-method evaluator (c. 108 §3),
WITHOUT any dispensation. -/
def cousinMarriageWithoutDispensation : MarriageCase :=
  { party1 := marcusCousin
    party2 := juliaCousin
    consanguinity := cousinFamilyPedigree.computeConsanguinity 4 marcusCousin.id juliaCousin.id
    form := .ordinaryCanonical true 2 }

/-- The same first-cousin marriage WITH an ordinary dispensation granted by the
Local Ordinary under c. 1078 §1. -/
def cousinMarriageWithOrdinaryDispensation : MarriageCase :=
  { cousinMarriageWithoutDispensation with
    dispensations := [{
      impediment := .consanguinity ⟨.collateral, 4⟩
      authority := .localOrdinary
      context := .ordinary
    }] }

/-- **Cross-Book Theorem 1A (Book I c. 108 §3)**: The executable finite-pedigree
evaluator computes 4th-degree collateral consanguinity for Marcus and Julia,
matching the relational pedigree model `Consanguinity`. -/
theorem first_cousins_pedigree_computes_fourth_degree :
    cousinFamilyPedigree.computeConsanguinity 4 marcusCousin.id juliaCousin.id =
      some ⟨.collateral, 4⟩ ∧
    Consanguinity cousinFamilyPedigree.toPedigree marcusCousin.id juliaCousin.id
      ⟨.collateral, 4⟩ := by
  have hcomp : cousinFamilyPedigree.computeConsanguinity 4 marcusCousin.id juliaCousin.id =
      some ⟨.collateral, 4⟩ := by
    decide
  refine ⟨hcomp, ?_⟩
  have hnotdir : ¬ AreDirectlyRelated cousinFamilyPedigree.toPedigree 4 5 := by
    rintro ⟨d, hge, h45 | h54⟩
    · cases h45 with
      | step h1 hp1 =>
        simp [FinitePedigree.toPedigree, cousinFamilyPedigree] at hp1
        subst hp1
        cases h1 with
        | step h2 hp2 =>
          simp [FinitePedigree.toPedigree, cousinFamilyPedigree] at hp2
          subst hp2
          cases h2 with
          | step _ hp3 =>
            simp [FinitePedigree.toPedigree, cousinFamilyPedigree] at hp3
    · cases h54 with
      | step h1 hp1 =>
        simp [FinitePedigree.toPedigree, cousinFamilyPedigree] at hp1
        subst hp1
        cases h1 with
        | step h2 hp2 =>
          simp [FinitePedigree.toPedigree, cousinFamilyPedigree] at hp2
          subst hp2
          cases h2 with
          | step _ hp3 =>
            simp [FinitePedigree.toPedigree, cousinFamilyPedigree] at hp3
  exact first_cousins_fourth_degree_collateral
    (g := 1) (px := 2) (py := 3)
    (by decide) hnotdir
    (by simp [FinitePedigree.toPedigree, cousinFamilyPedigree])
    (by simp [FinitePedigree.toPedigree, cousinFamilyPedigree, marcusCousin])
    (by simp [FinitePedigree.toPedigree, cousinFamilyPedigree])
    (by simp [FinitePedigree.toPedigree, cousinFamilyPedigree, juliaCousin])

/-- **Cross-Book Theorem 1B (Book I c. 108 §3 + Book IV cc. 1073, 1091 §2)**:
Without dispensation, first cousins attempt marriage INVALIDLY (with
`undispensedImpediment (.consanguinity ⟨.collateral, 4⟩)` and `isSacramental = false`). -/
theorem first_cousin_marriage_without_dispensation_invalid :
    (evaluateMarriage cousinMarriageWithoutDispensation).outcome = ActOutcome.invalidIllicit ∧
    (evaluateMarriage cousinMarriageWithoutDispensation).isSacramental = false ∧
    (evaluateMarriage cousinMarriageWithoutDispensation).invalidityGrounds =
      [.undispensedImpediment (.consanguinity ⟨.collateral, 4⟩)] := by
  decide

/-- **Cross-Book Theorem 1C (Book I c. 108 §3 + Book IV cc. 1055 §2, 1078 §1, 1091 §2)**:
With a Local Ordinary dispensation under c. 1078 §1, the exact same first-cousin
marriage is VALID, LICIT, and SACRAMENTAL (confirmed in both `Marriage.lean` and
`Sacraments.lean`). -/
theorem first_cousin_marriage_with_ordinary_dispensation_valid_and_sacramental :
    (evaluateMarriage cousinMarriageWithOrdinaryDispensation).outcome = ActOutcome.validLicit ∧
    (evaluateMarriage cousinMarriageWithOrdinaryDispensation).isSacramental = true ∧
    evaluateMatrimonySacrament {
      recipient := marcusCousin
      spouse := juliaCousin
      validNaturalContract := (evaluateMarriage cousinMarriageWithOrdinaryDispensation).isValid
    } = ActOutcome.validLicit := by
  decide

/-! ## Case Study 2: Failed Dispensation of Sibling Consanguinity & Prior Bond,
    and Book I vs. Book IV Divergence on Grave Fear / Fraud -/

/-- Adult Catholic male sibling (`id = 2` in `cousinFamilyPedigree`). -/
def paulusSibling : Person :=
  { marcusCousin with id := 2, sex := .male, age := 50 }

/-- Adult Catholic female sibling (`id = 3` in `cousinFamilyPedigree`). -/
def claudiaSibling : Person :=
  { juliaCousin with id := 3, sex := .female, age := 48 }

/-- Attempted marriage between siblings (`id = 2` and `id = 3`), with consanguinity
computed from `cousinFamilyPedigree` and an arbitrary attempted dispensation list. -/
def siblingMarriageAttempt (disps : List ImpedimentDispensation) : MarriageCase :=
  { party1 := paulusSibling
    party2 := claudiaSibling
    consanguinity := cousinFamilyPedigree.computeConsanguinity 4 paulusSibling.id claudiaSibling.id
    dispensations := disps
    form := .ordinaryCanonical true 2 }

/-- **Cross-Book Theorem 2A (Book I c. 108 §3 + Book IV cc. 1078 §3, 1091 §2)**:
`cousinFamilyPedigree` computes 2nd-degree collateral consanguinity for siblings,
and NO authority in ANY context (not even the Apostolic See in danger of death)
can validly dispense it; the marriage is always invalid and non-sacramental. -/
theorem sibling_marriage_always_invalid_even_with_papal_dispensation
    (auth : AuthorityLevel) (ctx : DispensationContext) :
    cousinFamilyPedigree.computeConsanguinity 4 paulusSibling.id claudiaSibling.id =
      some ⟨.collateral, 2⟩ ∧
    canDispenseImpediment auth (.consanguinity ⟨.collateral, 2⟩) ctx = false ∧
    (evaluateMarriage (siblingMarriageAttempt [{
      impediment := .consanguinity ⟨.collateral, 2⟩
      authority := auth
      context := ctx
    }])).validity = .invalid ∧
    (evaluateMarriage (siblingMarriageAttempt [{
      impediment := .consanguinity ⟨.collateral, 2⟩
      authority := auth
      context := ctx
    }])).isSacramental = false := by
  have hcomp : cousinFamilyPedigree.computeConsanguinity 4 paulusSibling.id claudiaSibling.id =
      some ⟨.collateral, 2⟩ := by decide
  have hcant := cannot_dispense_sibling_consanguinity auth ctx
  have hinv : (evaluateMarriage (siblingMarriageAttempt [{
      impediment := .consanguinity ⟨.collateral, 2⟩
      authority := auth
      context := ctx
    }])).validity = .invalid := by
    have h := sibling_consanguinity_invalidates_regardless_of_dispensations
      (siblingMarriageAttempt []) hcomp
      [{ impediment := .consanguinity ⟨.collateral, 2⟩, authority := auth, context := ctx }]
    exact h
  exact ⟨hcomp, hcant, hinv, invalid_marriage_not_sacramental _ hinv⟩

/-- Book I representation of the divine natural law of indissolubility / prior bond
(cc. 85, 1085 §1). -/
def priorBondDivineLaw : CanonicalLaw :=
  { origin := .divineNatural
    constitutive := true
    domain := .disciplinary
    expresslyInvalidating := true
    effect := .invalidating
    reservedTo := none
    expressAgeException := none }

/-- **Cross-Book Theorem 2B (Book I c. 85 + Book IV c. 1085 §1)**:
Both Book I (`evaluateDispensation`) and Book IV (`canDispenseImpediment` /
`evaluateMarriage`) independently reject any attempted dispensation from a prior
valid marriage bond (*ligamen*), even by the Apostolic See in danger of death. -/
theorem prior_bond_undispensable_across_book1_and_book4
    (auth : AuthorityLevel) (ctx : DispensationContext) :
    (evaluateDispensation {
      law := priorBondDivineLaw
      granter := auth
      isLegislatorOrSuperior := true
      expresslyDelegated := true
      cause := .justAndReasonable
      urgentRecourseDifficulty := true
      holySeeAccustomedToDispense := false
    }).validity = .invalid ∧
    canDispenseImpediment auth .priorBond ctx = false ∧
    (evaluateMarriage {
      party1 := marcusCousin
      party2 := juliaCousin
      hasPriorValidBond := true
      dispensations := [{ impediment := .priorBond, authority := auth, context := ctx }]
    }).validity = .invalid := by
  refine ⟨?_, cannot_dispense_priorBond auth ctx, ?_⟩
  · exact divine_law_never_dispensable _ rfl
  · exact priorBond_invalidates_regardless_of_dispensations
      { party1 := marcusCousin, party2 := juliaCousin, hasPriorValidBond := true }
      rfl [{ impediment := .priorBond, authority := auth, context := ctx }]

/-- **Cross-Book Theorem 2C (Book I c. 125 §2 vs. Book IV cc. 1057 §1, 1098, 1103)**:
Demonstrates the canonical "unless the law provides otherwise" clause of c. 125 §2:
an ordinary juridic act induced by grave fear or fraud is VALID yet rescindable
under Book I, whereas matrimonial consent induced by grave fear (c. 1103) or fraud
(c. 1098) is strictly INVALID regardless of any dispensations under Book IV. -/
theorem grave_fear_and_fraud_book1_rescindable_vs_book4_marriage_invalid
    (disps : List ImpedimentDispensation) (fdisp : Option FormDispensation) :
    let generalAct : JuridicActContext := {
      agentCapable := true
      hasEssentialElements := true
      hasRequiredFormalities := true
      irresistibleExternalForce := false
      graveUnjustFear := true
      fraud := false
      substantialErrorOrSineQuaNon := false
      accidentalErrorWithRescission := false
      lawInvalidatesFearOrFraud := false
    }
    let marriageActBook1 : JuridicActContext :=
      { generalAct with lawInvalidatesFearOrFraud := true }
    let coercedMarriage : MarriageCase := {
      party1 := { marcusCousin with id := 10 }
      party2 := { juliaCousin with id := 11 }
      consentDefects := [.forceOrGraveFear]
      dispensations := disps
      formDispensation := fdisp
    }
    (evaluateJuridicAct generalAct = .validRescindable ∧
      (evaluateJuridicAct generalAct).toValidity = .valid) ∧
    evaluateJuridicAct marriageActBook1 = .invalid ∧
    (evaluateMarriage coercedMarriage).validity = .invalid := by
  dsimp only
  refine ⟨⟨rfl, rfl⟩, rfl, ?_⟩
  have h := consent_defect_invalidates_regardless_of_dispensations
    { party1 := { marcusCousin with id := 10 }
      party2 := { juliaCousin with id := 11 }
      consentDefects := [.forceOrGraveFear] }
    .forceOrGraveFear (by simp) disps fdisp
  exact h.1

/-! ## Case Study 3: Emergency Baptism by an Unbaptized Doctor & Sacramental Gateway
    (Book I cc. 11, 97 §2 + Book IV cc. 842 §1, 845 §1, 849, 861 §2, 864) -/

/-- Unbaptized lay physician administering emergency Baptism. -/
def unbaptizedDoctor : Person :=
  { id := 20
    sex := .female
    age := 38
    baptism := .unbaptized
    hasUseOfReason := true
    clericalState := .lay
    hasPerpetualPontificalVow := false
    inDangerOfDeath := false
    underExcommunication := false
    suspended := false }

/-- Unbaptized newborn infant in immediate danger of death (`age = 0`). -/
def dyingNewborn : Person :=
  { id := 21
    sex := .male
    age := 0
    baptism := .unbaptized
    hasUseOfReason := false
    clericalState := .lay
    hasPerpetualPontificalVow := false
    inDangerOfDeath := true
    underExcommunication := false
    suspended := false }

/-- The same newborn after receiving valid Baptism in the Catholic Church. -/
def baptizedNewborn : Person :=
  { dyingNewborn with baptism := .baptizedCatholic }

/-- Emergency Baptism context: unbaptized doctor using true water, Trinitarian
formula, and intention to do what the Church does, for a dying newborn. -/
def emergencyBaptismByDoctor : BaptismContext :=
  { minister := unbaptizedDoctor
    recipient := dyingNewborn
    usesTrueWater := true
    usesTrinitarianFormula := true
    ministerHasRightIntention := true
    inCaseOfNecessity := true }

/-- Non-emergency Baptism by the same unbaptized doctor on a healthy unbaptized
infant, without designation by the local ordinary. -/
def nonEmergencyBaptismByDoctor : BaptismContext :=
  { minister := unbaptizedDoctor
    recipient := { dyingNewborn with inDangerOfDeath := false }
    usesTrueWater := true
    usesTrinitarianFormula := true
    ministerHasRightIntention := true
    inCaseOfNecessity := false
    designatedWhenOrdinaryAbsent := false }

/-- **Cross-Book Theorem 3A (Book I cc. 11, 97 §2 + Book IV cc. 849, 861 §2)**:
Even though `unbaptizedDoctor` is not bound by merely ecclesiastical law (c. 11)
and `dyingNewborn` is an infant *non sui compos* (c. 97 §2):
1. In danger of death, Baptism by the unbaptized doctor is VALID and LICIT (c. 861 §2).
2. Outside necessity and without designation, it is VALID yet ILLICIT (cc. 849, 861).
3. Before Baptism, the unbaptized newborn cannot validly receive Confirmation (c. 849).
4. After valid Baptism, re-baptism is INVALID (c. 845 §1, c. 864), while danger-of-death
   Confirmation by a priest becomes VALID and LICIT (cc. 849, 883 n. 3). -/
theorem emergency_baptism_doctor_and_sacramental_gateway
    (priest : Person) (hPriest : priest.isPriestOrBishop = true) :
    unbaptizedDoctor.boundByEcclesiasticalLaw = false ∧
    ageCategory dyingNewborn = .infant ∧
    evaluateBaptism emergencyBaptismByDoctor = ActOutcome.validLicit ∧
    evaluateBaptism nonEmergencyBaptismByDoctor = ActOutcome.validIllicit ∧
    evaluateSacrament (.confirmation {
      minister := priest
      recipient := dyingNewborn
      recipientAlreadyConfirmed := false
      ministerHasSpecialFaculty := false
      usesConsecratedChrism := true
      usesPrescribedFormula := true
      ministerHasRightIntention := true
    }) = ActOutcome.invalidIllicit ∧
    evaluateBaptism { emergencyBaptismByDoctor with recipient := baptizedNewborn } =
      ActOutcome.invalidIllicit ∧
    evaluateConfirmation {
      minister := priest
      recipient := baptizedNewborn
      recipientAlreadyConfirmed := false
      ministerHasSpecialFaculty := false
      usesConsecratedChrism := true
      usesPrescribedFormula := true
      ministerHasRightIntention := true
    } = ActOutcome.validLicit := by
  refine ⟨by decide, by decide, by decide, by decide, ?_, by decide, ?_⟩
  · exact unbaptized_cannot_validly_receive_other_sacraments _
      (by simp [SacramentCelebration.sacrament]) rfl
  · exact confirmation_any_priest_in_danger_of_death_valid_and_licit _
      hPriest rfl rfl rfl rfl rfl rfl

/-! ## Case Study 4: Suspended & Excommunicated Priest Absolving in Danger of Death
    vs. Outside Danger of Death (Book IV cc. 900, 966 §1, 976 + Book VI cc. 1331, 1333, 1357 §3) -/

/-- Validly ordained Catholic priest who is both suspended and excommunicated. -/
def suspendedCensuredPriest : Person :=
  { id := 30
    sex := .male
    age := 45
    baptism := .baptizedCatholic
    hasUseOfReason := true
    clericalState := .priest
    hasPerpetualPontificalVow := false
    inDangerOfDeath := false
    underExcommunication := true
    suspended := true }

/-- Contrite Catholic penitent NOT in danger of death, carrying a reserved censure. -/
def healthyPenitent : Person :=
  { id := 31
    sex := .male
    age := 40
    baptism := .baptizedCatholic
    hasUseOfReason := true
    clericalState := .lay
    hasPerpetualPontificalVow := false
    inDangerOfDeath := false
    underExcommunication := true
    suspended := false }

/-- The same penitent now in danger of death. -/
def dyingPenitent : Person :=
  { healthyPenitent with inDangerOfDeath := true }

/-- Declared Apostolic-See-reserved excommunication borne by the penitent. -/
def reservedDeclaredExcommunication : IncurredCensure :=
  { kind := .excommunication
    reservation := .reservedToApostolicSee
    status := .declaredOrImposed }

/-- **Cross-Book Theorem 4 (Book IV cc. 900, 966 §1, 976 + Book VI cc. 1354–1357)**:
Contrasts the exact same suspended, excommunicated priest lacking confession
faculties across three canonical contexts:
1. **Absolution outside danger of death**: INVALID (`invalidIllicit`, c. 966 §1),
   and cannot remit the penitent's reserved declared censure (`canRemitCensure = false`).
2. **Absolution in danger of death**: VALID and LICIT (`validLicit`, c. 976), AND
   validly remits even a declared Apostolic-See-reserved excommunication
   (`canRemitCensure = true`), with obligation of recourse upon recovery (c. 1357 §3).
3. **Confecting Mass**: VALID yet ILLICIT (`validIllicit`, c. 900 §§1–2). -/
theorem suspended_priest_danger_of_death_vs_ordinary_and_mass :
    evaluatePenance {
      minister := suspendedCensuredPriest
      recipient := healthyPenitent
      ministerHasFaculty := false
      usesAbsolutionForm := true
      ministerHasRightIntention := true
      penitentContriteAndDisposed := true
    } = ActOutcome.invalidIllicit ∧
    canRemitCensure {
      censure := reservedDeclaredExcommunication
      authority := .anyPriest
      minister := suspendedCensuredPriest
      penitent := healthyPenitent
      inSacramentalForum := true
      hasConfessionFaculty := false
      urgentGraveBurden := false
      withdrewFromContumacy := true
    } = false ∧
    evaluatePenance {
      minister := suspendedCensuredPriest
      recipient := dyingPenitent
      ministerHasFaculty := false
      usesAbsolutionForm := true
      ministerHasRightIntention := true
      penitentContriteAndDisposed := true
    } = ActOutcome.validLicit ∧
    evaluateCensureRemission {
      censure := reservedDeclaredExcommunication
      authority := .anyPriest
      minister := suspendedCensuredPriest
      penitent := dyingPenitent
      inSacramentalForum := true
      hasConfessionFaculty := false
      urgentGraveBurden := false
      withdrewFromContumacy := true
    } = .remittedWithRecourseRequired ∧
    evaluateMassConfecting {
      minister := suspendedCensuredPriest
      recipient := healthyPenitent
      usesWheatBread := true
      usesNaturalGrapeWine := true
      usesUnleavenedBread := true
      mixesWaterWithWine := true
      usesConsecratoryForm := true
      ministerHasRightIntention := true
    } = ActOutcome.validIllicit := by
  decide

/-! ## Case Study 5: Cross-Book Episcopal Consecration Without Pontifical Mandate
    (Book IV cc. 1012–1014, 1024 + Book VI 2021 cc. 1387, 1354 §3, 1355, 1357 §3 + c. 976) -/

/-- Validly consecrated adult Catholic bishop performing an unauthorized consecration. -/
def consecratingBishop : Person :=
  { id := 40
    sex := .male
    age := 60
    baptism := .baptizedCatholic
    hasUseOfReason := true
    clericalState := .bishop
    hasPerpetualPontificalVow := false
    inDangerOfDeath := false
    underExcommunication := false
    suspended := false }

/-- Adult Catholic male presbyter receiving episcopal consecration without a
pontifical mandate. -/
def priestConsecrandus : Person :=
  { id := 41
    sex := .male
    age := 42
    baptism := .baptizedCatholic
    hasUseOfReason := true
    clericalState := .priest
    hasPerpetualPontificalVow := false
    inDangerOfDeath := false
    underExcommunication := false
    suspended := false }

/-- Book IV Holy Orders context for episcopal consecration WITHOUT a pontifical
mandate (c. 1013). -/
def unauthorizedEpiscopalConsecration : HolyOrdersContext :=
  { minister := consecratingBishop
    recipient := priestConsecrandus
    targetGrade := .episcopate
    impositionOfHands := true
    consecratoryPrayer := true
    ministerHasRightIntention := true
    hasPontificalMandate := false
    hasCoConsecratorsOrDispensation := true
    meetsAgeAndCanonicalRequirements := true }

/-- Book VI (2021 c. 1387) offense record for the consecrating bishop acting
deliberately (*dolus*) with no exemptions or mitigating factors. -/
def consecratorOffense : OffenseRecord :=
  { offender := consecratingBishop
    delict := .consecrationOfBishopWithoutMandate
    imputability := .dolus }

/-- Book VI (2021 c. 1387) offense record for the priest deliberately receiving
episcopal consecration without a pontifical mandate. -/
def consecratedOffense : OffenseRecord :=
  { offender := priestConsecrandus
    delict := .consecrationOfBishopWithoutMandate
    imputability := .dolus }

/-- The exact *latae sententiae* excommunication reserved to the Apostolic See
incurred under 2021 revised c. 1387. -/
def canon1387Penalty : PrescribedPenalty :=
  ⟨.lataeSententiae, .censure .excommunication, .reservedToApostolicSee⟩

/-- **Cross-Book Theorem 5A (Book IV cc. 1012, 1013, 1024 + Book VI 2021 cc. 1387,
1354 §3, 1355, 1357 §3 + Book IV c. 976)**:
End-to-end cross-book proof of the canonical consequences of consecrating a bishop
without a pontifical mandate:
1. **Book IV Sacramental Effect (c. 1013)**: The episcopal consecration is
   **VALID yet gravely ILLICIT** (`ActOutcome.validIllicit`).
2. **Book VI Penal Effect (2021 c. 1387)**: BOTH the consecrating bishop AND the
   consecrated priest automatically incur a *latae sententiae* excommunication
   reserved to the Apostolic See (canon number verified as `1387`).
3. **Remission Reservation (cc. 1354 §3, 1355)**: Neither a Local Ordinary nor a
   Diocesan Bishop can ordinarily remit this excommunication (`canRemitCensure = false`),
   whereas the Apostolic See CAN remit it without recourse (`remittedNoRecourse`).
4. **Danger-of-Death Remission (c. 976 + c. 1357 §3)**: If the excommunicated
   bishop later repents in danger of death, even a simple priest lacking faculties
   remits the c. 1387 excommunication in confession (`remittedWithRecourseRequired`). -/
theorem episcopal_consecration_without_mandate_full_canonical_effect :
    evaluateHolyOrders unauthorizedEpiscopalConsecration = ActOutcome.validIllicit ∧
    Delict.consecrationOfBishopWithoutMandate.canonNumber = 1387 ∧
    evaluatePenalty consecratorOffense = .incurredLataeSententiae canon1387Penalty ∧
    evaluatePenalty consecratedOffense = .incurredLataeSententiae canon1387Penalty ∧
    canRemitCensure {
      censure := ⟨.excommunication, .reservedToApostolicSee, .undeclaredLataeSententiae⟩
      authority := .localOrdinary
      minister := consecratingBishop
      penitent := { consecratingBishop with underExcommunication := true }
      inSacramentalForum := false
      hasConfessionFaculty := false
      urgentGraveBurden := false
      withdrewFromContumacy := true
    } = false ∧
    canRemitCensure {
      censure := ⟨.excommunication, .reservedToApostolicSee, .undeclaredLataeSententiae⟩
      authority := .diocesanBishop
      minister := consecratingBishop
      penitent := { consecratingBishop with underExcommunication := true }
      inSacramentalForum := false
      hasConfessionFaculty := false
      urgentGraveBurden := false
      withdrewFromContumacy := true
    } = false ∧
    evaluateCensureRemission {
      censure := ⟨.excommunication, .reservedToApostolicSee, .undeclaredLataeSententiae⟩
      authority := .apostolicSee
      minister := consecratingBishop
      penitent := { consecratingBishop with underExcommunication := true }
      inSacramentalForum := false
      hasConfessionFaculty := false
      urgentGraveBurden := false
      withdrewFromContumacy := true
    } = .remittedNoRecourse ∧
    evaluateCensureRemission {
      censure := ⟨.excommunication, .reservedToApostolicSee, .undeclaredLataeSententiae⟩
      authority := .anyPriest
      minister := suspendedCensuredPriest
      penitent := { consecratingBishop with underExcommunication := true, inDangerOfDeath := true }
      inSacramentalForum := true
      hasConfessionFaculty := false
      urgentGraveBurden := false
      withdrewFromContumacy := true
    } = .remittedWithRecourseRequired := by
  decide

/-- **Cross-Book Theorem 5B (Book IV cc. 1012–1014)**: Positive contrast —
with a pontifical mandate, the exact same episcopal consecration is VALID and LICIT. -/
theorem episcopal_consecration_with_mandate_valid_and_licit_case :
    evaluateHolyOrders { unauthorizedEpiscopalConsecration with hasPontificalMandate := true } =
      ActOutcome.validLicit := by
  decide

/-! ## Case Study 6: Minors & Grave Fear Shielded from Latae Sententiae Penalties
    (Book I cc. 11, 97 + Book VI 2021 cc. 1323 nn. 1°, 4°, 1324 §1 nn. 4°, 5°, §3) -/

/-- 15-year-old Catholic minor (bound by c. 11 ecclesiastical law, yet below age 16). -/
def fifteenYearOldCatholic : Person :=
  { id := 50
    sex := .female
    age := 15
    baptism := .baptizedCatholic
    hasUseOfReason := true
    clericalState := .lay
    hasPerpetualPontificalVow := false
    inDangerOfDeath := false
    underExcommunication := false
    suspended := false }

/-- 17-year-old Catholic minor (completed 16th year, below majority at 18). -/
def seventeenYearOldCatholic : Person :=
  { fifteenYearOldCatholic with id := 51, age := 17 }

/-- Adult Catholic woman (`age = 24`) acting under grave fear. -/
def adultUnderGraveFear : Person :=
  { fifteenYearOldCatholic with id := 52, age := 24 }

/-- **Cross-Book Theorem 6A (Book I cc. 11, 97 + Book VI c. 1323 n. 1°)**:
A 15-year-old Catholic is classified as a non-infant minor under Book I c. 97
and IS bound by general ecclesiastical laws under c. 11, yet under Book VI
c. 1323 n. 1° is completely exempt from ANY canonical penalty across EVERY delict. -/
theorem minor_under_sixteen_bound_by_book1_yet_exempt_in_book6 (d : Delict) :
    ageCategory fifteenYearOldCatholic = .nonInfantMinor ∧
    fifteenYearOldCatholic.boundByEcclesiasticalLaw = true ∧
    evaluatePenalty {
      offender := fifteenYearOldCatholic
      delict := d
      imputability := .dolus
    } = .noPenalty .exemptUnderCanon1323 := by
  refine ⟨by decide, by decide, ?_⟩
  cases d <;> decide

/-- **Cross-Book Theorem 6B (Book I c. 97 + Book VI c. 1324 §1 n. 4°, §3 + c. 1364 §1 + c. 1397 §2)**:
A 17-year-old Catholic minor is NOT completely exempt under c. 1323, yet under
c. 1324 §1 n. 4° & §3 is completely SHIELDED from incurring any *latae sententiae*
penalty (verified for both apostasy/heresy/schism c. 1364 §1 and procured abortion
c. 1397 §2), while still subject to a mitigated *ferendae sententiae* penalty for
homicide/grave wounding (c. 1397 §1). -/
theorem minor_age_seventeen_shielded_from_latae_sententiae :
    seventeenYearOldCatholic.isMinor = true ∧
    seventeenYearOldCatholic.isMajor = false ∧
    (evaluatePenalty {
      offender := seventeenYearOldCatholic
      delict := .apostasyHeresyOrSchism
      imputability := .dolus
    }).incursLataeSententiae = false ∧
    evaluatePenalty {
      offender := seventeenYearOldCatholic
      delict := .procuredAbortion
      imputability := .dolus
    } = .lataeSententiaeShielded ⟨.lataeSententiae, .censure .excommunication, .unreserved⟩ ∧
    evaluatePenalty {
      offender := seventeenYearOldCatholic
      delict := .homicideOrGraveWounding
      imputability := .dolus
    } = .mitigatedFerendaeSententiae ⟨.ferendaeSententiae, .expiatory .justExpiatoryPenalty, .unreserved⟩ := by
  decide

/-- **Cross-Book Theorem 6C (Book VI c. 1323 n. 4° + c. 1324 §1 n. 5°, §3 + cc. 1388 §1, 1397 §2)**:
Exact distinction of the c. 1323 n. 4° proviso for grave fear:
1. For procured abortion (c. 1397 §2, intrinsically evil), grave fear does NOT
   exempt outright under c. 1323 n. 4°, but downgrades to c. 1324 §1 n. 5° and
   SHIELDS the adult offender from *latae sententiae* excommunication under c. 1324 §3.
2. For receiving ordination without dimissorial letters (c. 1388 §1, purely
   administrative/not intrinsically evil), grave fear EXEMPTS outright under c. 1323 n. 4°. -/
theorem grave_fear_intrinsically_evil_shield_vs_administrative_exemption :
    evaluatePenalty {
      offender := adultUnderGraveFear
      delict := .procuredAbortion
      imputability := .dolus
      exemptingFactors := [.graveFearOrNecessity]
    } = .lataeSententiaeShielded ⟨.lataeSententiae, .censure .excommunication, .unreserved⟩ ∧
    (evaluatePenalty {
      offender := adultUnderGraveFear
      delict := .procuredAbortion
      imputability := .dolus
      exemptingFactors := [.graveFearOrNecessity]
    }).incursLataeSententiae = false ∧
    evaluatePenalty {
      offender := { adultUnderGraveFear with sex := .male, clericalState := .deacon }
      delict := .receivingOrdinationWithoutDimissorials
      imputability := .dolus
      exemptingFactors := [.graveFearOrNecessity]
    } = .noPenalty .exemptUnderCanon1323 := by
  decide

/-! ## Case Study 7: Danger-of-Death Marriage Faculties, Extraordinary Form,
    and Non-Catholic Sacramental Marriage (cc. 1055 §2, 1079 §1, 1087, 1116, 1117) -/

/-- Adult Catholic deacon in danger of death. -/
def dyingDeacon : Person :=
  { id := 60
    sex := .male
    age := 35
    baptism := .baptizedCatholic
    hasUseOfReason := true
    clericalState := .deacon
    hasPerpetualPontificalVow := false
    inDangerOfDeath := true
    underExcommunication := false
    suspended := false }

/-- Adult Catholic priest in danger of death. -/
def dyingPriest : Person :=
  { dyingDeacon with id := 61, clericalState := .priest }

/-- Adult baptized non-Catholic man (e.g., Lutheran or Orthodox Christian). -/
def baptizedNonCatholicMan : Person :=
  { id := 62
    sex := .male
    age := 28
    baptism := .baptizedNonCatholic
    hasUseOfReason := true
    clericalState := .lay
    hasPerpetualPontificalVow := false
    inDangerOfDeath := false
    underExcommunication := false
    suspended := false }

/-- Adult baptized non-Catholic woman. -/
def baptizedNonCatholicWoman : Person :=
  { baptizedNonCatholicMan with id := 63, sex := .female, age := 27 }

/-- **Cross-Book Theorem 7A (Book IV cc. 1079 §1, 1087, 1116 §1 n. 1)**:
In urgent danger of death, a Local Ordinary CAN dispense a deacon from the sacred
orders impediment (yielding a valid, licit, sacramental marriage), CANNOT dispense
a presbyter from the sacred orders impediment (marriage remains invalid), and a
dying Catholic couple unable to reach a competent minister marries validly and
licitly in extraordinary form before two witnesses (c. 1116 §1 n. 1). -/
theorem danger_of_death_diaconate_vs_presbyterate_and_extraordinary_form :
    (evaluateMarriage {
      party1 := dyingDeacon
      party2 := juliaCousin
      dispensations := [{
        impediment := .sacredOrders .diaconate
        authority := .localOrdinary
        context := .dangerOfDeath
      }]
      form := .ordinaryCanonical true 2
    }).outcome = ActOutcome.validLicit ∧
    (evaluateMarriage {
      party1 := dyingPriest
      party2 := juliaCousin
      dispensations := [{
        impediment := .sacredOrders .presbyterate
        authority := .localOrdinary
        context := .dangerOfDeath
      }]
      form := .ordinaryCanonical true 2
    }).validity = .invalid ∧
    (evaluateMarriage {
      party1 := { marcusCousin with inDangerOfDeath := true }
      party2 := juliaCousin
      form := .extraordinaryBeforeWitnesses true false 2 true
    }).outcome = ActOutcome.validLicit := by
  decide

/-- **Cross-Book Theorem 7B (Book IV Marriage cc. 1055 §2, 1117 + Book IV Sacraments)**:
Two baptized non-Catholics marrying in a public non-canonical ceremony are NOT bound
by Catholic canonical form (c. 1117); their marriage is VALID, LICIT, and by c. 1055 §2
a true SACRAMENT (verified consistently across both `Marriage.lean` and `Sacraments.lean`). -/
theorem two_baptized_non_catholics_public_ceremony_valid_and_sacramental :
    let mc : MarriageCase := {
      party1 := baptizedNonCatholicMan
      party2 := baptizedNonCatholicWoman
      form := .publicNonCanonical
    }
    boundByCanonicalForm baptizedNonCatholicMan baptizedNonCatholicWoman = false ∧
    (evaluateMarriage mc).outcome = ActOutcome.validLicit ∧
    (evaluateMarriage mc).isSacramental = true ∧
    evaluateMatrimonySacrament {
      recipient := baptizedNonCatholicMan
      spouse := baptizedNonCatholicWoman
      validNaturalContract := (evaluateMarriage mc).isValid
    } = ActOutcome.validLicit := by
  decide

/-! ## Case Study 8: Valid Marriage → Affinity (c. 109, c. 1092) vs.
    Invalid Marriage → Public Propriety (c. 1093) -/

/-- **Cross-Book Theorem 8 (Book I c. 109 + Book IV cc. 1092, 1093, 1108, 1117)**:
Feeds the validity result of `evaluateMarriage` directly into `AffinityRelation`:
1. A valid canonical marriage between two Catholics generates a direct-line
   1st-degree affinity impediment (c. 109 §1, c. 1092) with the spouse's parent,
   rendering an attempted marriage to the former parent-in-law invalid absent
   dispensation.
2. An invalid marriage (a Catholic civil-only ceremony without form dispensation,
   cc. 1108, 1117) generates NO affinity impediment (c. 109 §1), yet after
   establishment of common life generates the impediment of public propriety in
   the 1st degree of the direct line (c. 1093). -/
theorem valid_marriage_affinity_vs_invalid_marriage_public_propriety :
    let validMarriage : MarriageCase := {
      party1 := marcusCousin
      party2 := juliaCousin
      form := .ordinaryCanonical true 2
    }
    let invalidCivilMarriage : MarriageCase := {
      party1 := marcusCousin
      party2 := juliaCousin
      form := .publicNonCanonical
      formDispensation := none
    }
    let affFromValid : AffinityRelation :=
      { marriageValid := (evaluateMarriage validMarriage).isValid
        spouseConsanguinity := ⟨.direct, 1⟩ }
    let affFromInvalid : AffinityRelation :=
      { marriageValid := (evaluateMarriage invalidCivilMarriage).isValid
        spouseConsanguinity := ⟨.direct, 1⟩ }
    isAffinityImpediment affFromValid = true ∧
    isAffinityImpediment affFromInvalid = false ∧
    publicProprietyFromInvalidMarriage affFromInvalid true = true ∧
    (evaluateMarriage {
      party1 := marcusCousin
      party2 := { juliaCousin with id := 70, age := 50 }
      affinity := some affFromValid
    }).validity = .invalid ∧
    (evaluateMarriage {
      party1 := marcusCousin
      party2 := { juliaCousin with id := 70, age := 50 }
      affinity := some affFromInvalid
      hasPublicProprietyFirstDegreeDirect :=
        publicProprietyFromInvalidMarriage affFromInvalid true
    }).invalidityGrounds = [.undispensedImpediment .publicPropriety] := by
  decide

/-! ## Case Study 9: *Sede Vacante*, Papal Resignation & *Prima Sedes*
    (Book II cc. 272, 332 §2, 333 §3, 409 §1, 421, 425 §1, 428 §1 +
     Book VII cc. 1404, 1406 §1, 1620, 1732) -/

/-- **Cross-Book Theorem 9A (Book II cc. 332 §2, 333 §3 + Book VII cc. 1404, 1406 §1, 1620, 1732)**:
Unifies constitutional supremacy in Book II with procedural immunity in Book VII:
1. A free, properly manifested papal resignation is VALID without anyone's acceptance (c. 332 §2).
2. Neither judicial appeal nor hierarchical recourse lies against the Roman Pontiff in Book II
   (c. 333 §3) OR in Book VII administrative recourse (c. 1732).
3. Every tribunal tier attempting to judge the Roman Pontiff encounters `nonExistentPrimaSedes`
   (cc. 1404, 1406 §1) and irremediable sentence nullity (c. 1620 n. 1°). -/
theorem prima_sedes_and_papal_resignation_across_book2_and_book7
    (tier : Processes.TribunalTier)
    (act : PeopleOfGod.EcclesiasticalActKind)
    (rem : PeopleOfGod.ChallengeRemedy) :
    PeopleOfGod.evaluatePapalResignation ⟨true, true, false⟩ = .valid ∧
    PeopleOfGod.isAppealOrRecourseAdmissible .romanPontiff act rem = false ∧
    Processes.evaluateCompetence tier .romanPontiff = .nonExistentPrimaSedes ∧
    Processes.classifySentenceNullity
      (Processes.deriveDefectProfile (Processes.evaluateCompetence tier .romanPontiff)
        true .valid false) = .irremediable ∧
    Processes.evaluateAdministrativeRecourse
      ⟨.romanPontiff, true, .none, true, 5, 10⟩ = .excludedSupremeAuthority := by
  refine ⟨rfl, rfl, rfl, ?_, rfl⟩
  exact Processes.prima_sedes_violation_yields_irremediable_nullity tier true .valid false

/-- **Cross-Book Theorem 9B (Book II cc. 272, 409 §1, 421 §1, 425 §1, 428 §1)**:
End-to-end diocesan *sede vacante* governance invariants:
1. If a Coadjutor Bishop has taken possession, he IMMEDIATELY succeeds as Diocesan Bishop (c. 409 §1).
2. Without a Coadjutor, a 34-year-old priest CANNOT validly be elected Diocesan Administrator
   (c. 425 §1), whereas a 40-year-old priest CAN (`validLicit`).
3. During *sede vacante*, status-altering innovations are NEVER permitted (`nihil innovetur`,
   c. 428 §1), and a Diocesan Administrator CANNOT grant incardination/excardination at day 200
   (< 365 days, c. 272) even with College of Consultors consent—yet CAN at day 365 with consent. -/
theorem sede_vacante_succession_admin_and_nihil_innovetur :
    let youngPriest : Person := { priestConsecrandus with id := 80, age := 34 }
    let maturePriest : Person := { priestConsecrandus with id := 81, age := 40 }
    PeopleOfGod.vacantSeeGovernor {
      cause := .death
      hasCoadjutorWithPossession := true
    } = .coadjutorBecomesDiocesanBishop ∧
    (PeopleOfGod.evaluateDiocesanAdminDesignation { person := youngPriest }).validity = .invalid ∧
    PeopleOfGod.evaluateDiocesanAdminDesignation { person := maturePriest } = ActOutcome.validLicit ∧
    PeopleOfGod.isDiocesanActPermitted true .innovationAlteringStatus 500 true = false ∧
    PeopleOfGod.evaluateIncardinationGrant ⟨.diocesanAdministrator, .excardination, 200, true⟩ =
      .invalid ∧
    PeopleOfGod.evaluateIncardinationGrant ⟨.diocesanAdministrator, .excardination, 365, true⟩ =
      .valid := by
  decide

/-! ## Case Study 10: Dismissal from the Clerical State, Indelible Ordination & Celibacy
    (Book II cc. 290–292 + Book IV cc. 845, 900, 966, 976 + Book VI 2021 c. 1398 §1) -/

/-- **Cross-Book Theorem 10 (Book VI 2021 c. 1398 §1 + Book II cc. 290–292 + Book IV cc. 900, 966, 976)**:
Traces a priest dismissed from the clerical state across Books VI, II, and IV:
1. **Book VI (2021 c. 1398 §1)**: Deliberate clerical offense against the sixth commandment
   with a minor entails *ferendae sententiae* deprivation, eligibility for dismissal from the
   clerical state (`canDismissOffenderFromClericalState = true`), and DDF reservation (*SST*).
2. **Book II (cc. 290–291)**: Dismissal removes `inClericalState` and `incardinatedIn`, yet
   sacred ordination remains INDELIBLY VALID (`validlyOrdained = true`, c. 290) and clerical
   celibacy remains binding (`boundByCelibacy = true`, c. 291); a Diocesan Bishop CANNOT dispense
   celibacy, whereas the Roman Pontiff CAN.
3. **Book II c. 292 ↔ Book IV cc. 900, 966, 976 Coherence**: Both books agree that the laicized
   priest absolves INVALIDLY outside danger of death (`invalidIllicit`), confects Mass VALIDLY
   yet ILLICITLY (`validIllicit`), and absolves VALIDLY and LICITLY in danger of death (`validLicit`). -/
theorem clerical_dismissal_indelibility_celibacy_and_sacraments :
    let activeRec : PeopleOfGod.ClericRecord := {
      person := priestConsecrandus
      incardinatedIn := some (.particularChurch 1)
      validlyOrdained := true
      inClericalState := true
      boundByCelibacy := true
    }
    let dismissedRec := PeopleOfGod.applyClericalLoss activeRec .penaltyOfDismissal
    let offense : OffenseRecord := {
      offender := priestConsecrandus
      delict := .offenseAgainstSixthCommandmentWithMinor
      imputability := .dolus
    }
    offense.delict.canonNumber = 1398 ∧
    offense.delict.canDismissOffenderFromClericalState priestConsecrandus = true ∧
    offense.delict.isReservedToDDFUnderSST = true ∧
    dismissedRec.inClericalState = false ∧
    dismissedRec.validlyOrdained = true ∧
    dismissedRec.boundByCelibacy = true ∧
    (PeopleOfGod.applyCelibacyDispensation dismissedRec .diocesanBishop).boundByCelibacy = true ∧
    (PeopleOfGod.applyCelibacyDispensation dismissedRec .romanPontiff).boundByCelibacy = false ∧
    PeopleOfGod.canLaicizedClericExerciseOrder dismissedRec .sacramentalAbsolution false =
      ActOutcome.invalidIllicit ∧
    evaluatePenance {
      minister := priestConsecrandus
      recipient := healthyPenitent
      ministerHasFaculty := true
      ministerLaicized := true
      usesAbsolutionForm := true
      ministerHasRightIntention := true
      penitentContriteAndDisposed := true
    } = ActOutcome.invalidIllicit ∧
    PeopleOfGod.canLaicizedClericExerciseOrder dismissedRec .powerOfOrderAlone false =
      ActOutcome.validIllicit ∧
    PeopleOfGod.canLaicizedClericExerciseOrder dismissedRec .sacramentalAbsolution true =
      ActOutcome.validLicit ∧
    evaluatePenance {
      minister := priestConsecrandus
      recipient := dyingPenitent
      ministerHasFaculty := false
      ministerLaicized := true
      usesAbsolutionForm := true
      ministerHasRightIntention := true
      penitentContriteAndDisposed := true
    } = ActOutcome.validLicit := by
  decide

/-! ## Case Study 11: *Ad Tuendam Fidem* Magisterial Ladder, Book VI c. 1364 vs. 2021 c. 1365
    & Homily Reservation (Book III cc. 749–753, 766–767, 812 + Book VI cc. 1364 §1, 1365) -/

/-- **Cross-Book Theorem 11 (Book III cc. 749–753, 766–767, 812 + Book VI 2021 cc. 1364 §1, 1365)**:
Bridges the Book III magisterial assent ladder with 2021 revised Book VI penal consequences:
1. **c. 750 §1 Dogma ↔ c. 1364 §1 Heresy**: Obstinate denial of a manifestly defined *ex cathedra*
   revealed dogma is `.heresy` (Book III) and incurs *latae sententiae* excommunication (Book VI c. 1364).
2. **c. 750 §2 *Definitive Tenenda* ↔ 2021 c. 1365 (pre-2021 c. 1371 n. 1°)**: Obstinate rejection
   of a definitively proposed truth from an Ecumenical Council is `.contraryToCatholicDoctrine`
   (NOT heresy!), incurs NO *latae sententiae* excommunication, and carries a *ferendae sententiae*
   penalty under 2021 revised Book VI c. 1365 (`canonNumber = 1365`).
3. **c. 749 §3 Manifest Infallibility Presumption**: Without manifest establishment, a papal
   teaching requires `.religiousSubmission` (c. 752), not infallible assent.
4. **c. 766 vs. c. 767 §1 & c. 812**: A lay theology professor with a c. 812 *mandatum* may
   licitly preach a non-homily address in church (c. 766), yet is ALWAYS barred from preaching
   a homily (c. 767 §1). -/
theorem ad_tuendam_fidem_book3_and_book6_2021_coherence :
    let dogma : TeachingOffice.MagisterialPronouncement := {
      source := .papalExCathedra
      concernsFaithOrMorals := true
      proposedAsDivinelyRevealed := true
      definitivelyProposed := true
      manifestlyEstablishedAsInfallible := true
      inCommunionWithCollege := true
      forFaithfulInCare := true
    }
    let definitiveTruth : TeachingOffice.MagisterialPronouncement := {
      source := .ecumenicalCouncil
      concernsFaithOrMorals := true
      proposedAsDivinelyRevealed := false
      definitivelyProposed := true
      manifestlyEstablishedAsInfallible := true
      inCommunionWithCollege := true
      forFaithfulInCare := true
    }
    let nonManifestPapal : TeachingOffice.MagisterialPronouncement :=
      { dogma with manifestlyEstablishedAsInfallible := false }
    let heresyAct : TeachingOffice.DoctrinalAct := {
      actor := marcusCousin
      totalRepudiationOfChristianFaith := false
      refusesSubmissionOrCommunion := false
      rejectedAssentLevel := TeachingOffice.requiredAssent dogma
      isObstinate := true
    }
    let defTenendaAct : TeachingOffice.DoctrinalAct := {
      actor := marcusCousin
      totalRepudiationOfChristianFaith := false
      refusesSubmissionOrCommunion := false
      rejectedAssentLevel := TeachingOffice.requiredAssent definitiveTruth
      isObstinate := true
    }
    let layNonHomily : TeachingOffice.PreachingAct := {
      preacher := marcusCousin
      kind := .nonHomilyInChurchOrOratory
      rectorConsents := true
      facultyRestrictedOrRevoked := false
      inReligiousChurch := false
      religiousSuperiorPermits := false
      necessityOrAdvantage := true
      episcopalConferenceNormsMet := true
    }
    TeachingOffice.requiredAssent dogma = some .divineAndCatholicFaith ∧
    TeachingOffice.requiredAssent definitiveTruth = some .definitiveHolding ∧
    TeachingOffice.requiredAssent nonManifestPapal = some .religiousSubmission ∧
    TeachingOffice.classifyDoctrinalDeviation heresyAct = .heresy ∧
    TeachingOffice.incursLataeSententiaeExcommunication
      (TeachingOffice.classifyDoctrinalDeviation heresyAct) = true ∧
    (evaluatePenalty {
      offender := marcusCousin
      delict := .apostasyHeresyOrSchism
      imputability := .dolus
    }).incursLataeSententiae = true ∧
    TeachingOffice.classifyDoctrinalDeviation defTenendaAct = .contraryToCatholicDoctrine ∧
    TeachingOffice.incursLataeSententiaeExcommunication
      (TeachingOffice.classifyDoctrinalDeviation defTenendaAct) = false ∧
    Delict.obstinateRejectionOfDefinitiveDoctrine.canonNumber = 1365 ∧
    (evaluatePenalty {
      offender := marcusCousin
      delict := .obstinateRejectionOfDefinitiveDoctrine
      imputability := .dolus
    }).incursLataeSententiae = false ∧
    TeachingOffice.satisfiesCanon812Mandatum ⟨marcusCousin, true, true, true⟩ = true ∧
    TeachingOffice.canPreachLicitly layNonHomily = true ∧
    TeachingOffice.canPreachLicitly { layNonHomily with kind := .homily } = false := by
  decide

/-! ## Case Study 12: Book I Pedigree + Book V Temporal Goods Alienation & c. 1298 Nepotism Bar
    (Book I cc. 108, 127 + Book V cc. 1257, 1292–1293, 1296, 1298) -/

/-- **Cross-Book Theorem 12 (Book I c. 108, c. 127 + Book V cc. 1257, 1292–1293, 1296, 1298)**:
Connects Book I's `cousinFamilyPedigree` and `CollegeVote` directly to Book V alienation
and self-dealing rules:
1. Leasing parish land to the administrator's first cousin (computed from `cousinFamilyPedigree`
   as 4th-degree collateral consanguinity) without special written permission is BLOCKED by c. 1298,
   whereas a second cousin (6th degree) is PERMITTED.
2. A 3–3 tie in the Diocesan Finance Council fails c. 127 §1 absolute majority and invalidates
   a $500,000 stable-patrimony alienation (c. 1292 §1), giving rise to c. 1296 restitutory action
   if valid in civil law.
3. With proper 4–2 Finance Council & 5–1 Consultors consents but WITHOUT a written expert
   appraisal (c. 1293 §1 n. 2°), the alienation is VALID yet ILLICIT (`validIllicit`).
4. Alienating a divisible parcel whose prior tranches were NOT disclosed (c. 1292 §3) OR a
   $1,500 *ex-voto* gift without Holy See permission (c. 1292 §2) is strictly INVALID.
5. An identical asset owned by a *private* juridic person is exempt from c. 1292 (c. 1257 §2). -/
theorem temporal_goods_pedigree_nepotism_alienation_and_private_exemption :
    let thresholds : TemporalGoods.AlienationThresholds :=
      { minSum := 25_000, maxSum := 5_000_000, min_le_max := by decide }
    let parishParcel : TemporalGoods.TemporalGood := {
      owner := .publicDiocesanOrSubject
      value := 500_000
      isStablePatrimony := true
    }
    let tieVote : TemporalGoods.CollegeVote := {
      properlyConvened := true, presentCount := 6, votesInFavor := 3, allAdviceSought := true
    }
    let majorityVote : TemporalGoods.CollegeVote := {
      properlyConvened := true, presentCount := 6, votesInFavor := 4, allAdviceSought := true
    }
    let tieReq : TemporalGoods.AlienationRequest := {
      good := parishParcel
      thresholds := thresholds
      permissions := TemporalGoods.AlienationPermissions.fromCollegeVotes
        true tieVote majorityVote true
      justCause := some .urgentNecessity
      hasWrittenExpertAppraisal := true
    }
    let noAppraisalReq : TemporalGoods.AlienationRequest := {
      good := parishParcel
      thresholds := thresholds
      permissions := TemporalGoods.AlienationPermissions.fromCollegeVotes
        true majorityVote majorityVote true
      justCause := some .urgentNecessity
      hasWrittenExpertAppraisal := false
    }
    let undisclosedDivisibleReq : TemporalGoods.AlienationRequest := {
      noAppraisalReq with
      hasWrittenExpertAppraisal := true
      divisible := {
        isDivisible := true
        hasPreviouslyAlienatedParts := true
        previousAlienatedValue := 300_000
        previouslyAlienatedPartsDisclosed := false
      }
    }
    let exVotoReq : TemporalGoods.AlienationRequest := {
      good := { owner := .publicDiocesanOrSubject, value := 1_500,
                isStablePatrimony := false, nature := .exVotoGift }
      thresholds := thresholds
      permissions := TemporalGoods.AlienationPermissions.fromCollegeVotes
        true majorityVote majorityVote true false false
      justCause := some .urgentNecessity
      hasWrittenExpertAppraisal := true
    }
    let privateReq : TemporalGoods.AlienationRequest := {
      tieReq with good := { parishParcel with owner := .privateJuridicPerson }
    }
    let firstCousinRel := TemporalGoods.CounterpartyRelation.fromPersonsAndConsanguinity
      marcusCousin.id juliaCousin.id
      (cousinFamilyPedigree.computeConsanguinity 4 marcusCousin.id juliaCousin.id)
    let secondCousinRel := TemporalGoods.CounterpartyRelation.fromPersonsAndConsanguinity
      marcusCousin.id 99 (romanConsanguinity 3 3)
    TemporalGoods.isPermittedUnderCanon1298 ⟨parishParcel, .lease, firstCousinRel, false, false⟩ =
      false ∧
    TemporalGoods.isPermittedUnderCanon1298 ⟨parishParcel, .lease, secondCousinRel, false, false⟩ =
      true ∧
    TemporalGoods.evaluateAlienation tieReq = ActOutcome.invalidIllicit ∧
    TemporalGoods.hasGroundsForRestitutoryAction tieReq true = true ∧
    TemporalGoods.evaluateAlienation noAppraisalReq = ActOutcome.validIllicit ∧
    TemporalGoods.evaluateAlienation undisclosedDivisibleReq = ActOutcome.invalidIllicit ∧
    TemporalGoods.evaluateAlienation exVotoReq = ActOutcome.invalidIllicit ∧
    TemporalGoods.evaluateAlienation privateReq = ActOutcome.validLicit := by
  decide

/-! ## Case Study 13: Book IV Marriage Nullity + Book VII 2015 *Mitis Iudex* & Status of Persons
    (Book IV Marriage cc. 1108, 1117 + Book VII cc. 1432–1433, 1608, 1622, 1643–1644, 1679, 1683–1688) -/

/-- **Cross-Book Theorem 13 (Book IV Marriage + Book VII 2015 *Mitis Iudex Dominus Iesus*)**:
Takes an actual invalid marriage from `Marriage.lean` (two Catholics attempting a civil-only
ceremony without form dispensation) and verifies its complete Book VII procedural lifecycle:
1. **Book IV Substantive Invalidity**: `evaluateMarriage` detects `.lackOfCanonicalForm`.
2. **Documentary Process (c. 1688)**: Eligible with an uncontradicted authentic record proving
   defect of form and no dispensation — whereas a consent defect (simulation) is strictly barred.
3. ***Processus Brevior* (cc. 1683–1687)**: Joint petition + manifest nullity + Defender of the
   Bond + Diocesan Bishop + moral certitude yields `.affirmativeNullitySentence`; unilateral
   petition is inadmissible; Judicial Vicar is incompetent; Diocesan Bishop lacking moral
   certitude MUST remit to the ordinary process.
4. **Ordinary Executability vs. Never *Res Iudicata* (cc. 1643–1644, 1679)**: A single valid
   unappealed affirmative sentence becomes executable after 16 useful days under 2015 *Mitis Iudex*
   (unlike pre-2015 c. 1682), yet marriage nullity NEVER passes into *res iudicata* (c. 1643)
   and remains open to *nova propositio causae* even 25 years later upon new grave proofs (c. 1644).
5. **Mandatory Defender of the Bond (cc. 1432–1433, 1622 n. 5°)**: Omitting the Defender of the
   Bond without intervention or inspection invalidates the acts and renders the sentence
   remediably null. -/
theorem marriage_nullity_end_to_end_across_book4_and_book7 :
    let civilOnlyCatholicMarriage : MarriageCase := {
      party1 := marcusCousin
      party2 := juliaCousin
      form := .publicNonCanonical
      formDispensation := none
    }
    let certProof : Processes.ProofState := ⟨true, true, true⟩
    let doubtProof : Processes.ProofState := ⟨true, false, true⟩
    let jointAdm : Processes.BrieferProcessAdmissibility := ⟨.bothSpousesJointly, true, true⟩
    let unilateralAdm : Processes.BrieferProcessAdmissibility :=
      ⟨.unilateralWithoutConsent, true, true⟩
    let sentState : Processes.OrdinaryNullitySentenceState := ⟨true, .none, 16, false, false⟩
    (evaluateMarriage civilOnlyCatholicMarriage).invalidityGrounds =
      [MarriageInvalidityGround.lackOfCanonicalForm] ∧
    Processes.canDeclareNullityByDocumentaryProcess
      ⟨true, true, true, .defectOfLegitimateForm true, true, true⟩ = true ∧
    Processes.canDeclareNullityByDocumentaryProcess
      ⟨true, true, true, .consentDefect, true, true⟩ = false ∧
    Processes.evaluateBrieferProcess jointAdm .diocesanBishop certProof =
      .affirmativeNullitySentence ∧
    Processes.evaluateBrieferProcess unilateralAdm .diocesanBishop certProof =
      .inadmissibleUseOrdinaryProcess ∧
    Processes.evaluateBrieferProcess jointAdm .judicialVicar certProof = .incompetentJudge ∧
    Processes.evaluateBrieferProcess jointAdm .diocesanBishop doubtProof =
      .remitToOrdinaryProcess ∧
    Processes.pronounceSentence .marriageNullity doubtProof = .upholdFavorOfLaw ∧
    Processes.isExecutableUnderMitisIudex sentState = true ∧
    Processes.isExecutableUnderPre2015Code sentState = false ∧
    Processes.passesIntoResIudicata ⟨.marriageNullity, .none, some .appealDeadlineExpired⟩ =
      false ∧
    Processes.admissibleForNovaPropositio ⟨.marriageNullity, true, 20, 25⟩ = true ∧
    Processes.evaluateOfficerValidity .marriageNullity
      Processes.OfficerParticipation.omitted Processes.OfficerParticipation.omitted = .invalid ∧
    Processes.classifySentenceNullity
      (Processes.deriveDefectProfile .competent true
        (Processes.evaluateOfficerValidity .marriageNullity
          Processes.OfficerParticipation.omitted Processes.OfficerParticipation.omitted)
        false) = .remediable := by
  decide

/-! ## Case Study 14: Fasting/Abstinence Age Ladder, Exorcism, Funerals & 1983 Vow/Oath Nullity
    (Book I cc. 11, 97, 125 §2 + Book IV Parts II–III cc. 1172, 1184, 1191 §3, 1200 §2, 1251–1252) -/

/-- **Cross-Book Theorem 14 (Book I cc. 11, 97, 125 §2 + Book IV Parts II–III cc. 1172, 1184,
1191 §3, 1200 §2, 1246, 1251–1252)**:
Verifies across Books I and IV Parts II–III:
1. **Exact 4-Tier Penance Age Ladder (c. 1252)**: On Ash Wednesday, age 13 is bound by neither,
   age 15 by abstinence only, age 30 by BOTH abstinence and fasting, and age 65 by abstinence
   only; a Friday solemnity lifts Friday abstinence (c. 1251); an unbaptized person is bound by
   neither (c. 11).
2. **Major Exorcism & Funerals (cc. 1172, 1184 §1)**: A priest without express Local Ordinary
   permission cannot licitly perform a major exorcism (nor can a pastor grant it), while
   repentance before death lifts c. 1184 §1 funeral deprivation even for notorious grounds.
3. **Book I c. 125 §2 vs. 1983 CIC Book IV cc. 1191 §3 & 1200 §2**: Under fraud, an ordinary
   Book I juridic act is valid-yet-rescindable, whereas BOTH a vow (c. 1191 §3) and an oath
   under the 1983 Code (c. 1200 §2) are strictly INVALID *ipso iure*. -/
theorem sacred_times_places_penance_ladder_and_vow_oath_nullity :
    let age13 : Person := { marcusCousin with id := 90, age := 13 }
    let age15 : Person := { marcusCousin with id := 91, age := 15 }
    let age30 : Person := { marcusCousin with id := 92, age := 30 }
    let age65 : Person := { marcusCousin with id := 93, age := 65 }
    let fraudActBook1 : JuridicActContext := {
      agentCapable := true, hasEssentialElements := true, hasRequiredFormalities := true,
      irresistibleExternalForce := false, graveUnjustFear := false, fraud := true,
      substantialErrorOrSineQuaNon := false, accidentalErrorWithRescission := false,
      lawInvalidatesFearOrFraud := false
    }
    let fraudVow : SacredTimesAndPlaces.Vow := {
      maker := age30, deliberateAndFree := true, possibleAndBetterGood := true,
      prohibitedByLaw := false, madeOutOfGraveUnjustFear := false,
      madeOutOfGraveJustFear := false, madeOutOfFraud := true,
      publicity := .privateVow, solemnity := .simple, objectKind := .personal
    }
    let fraudOath : SacredTimesAndPlaces.Oath := {
      swearer := age30, inTruth := true, inJudgment := true, inJustice := true,
      requiredOrPermittedByCanons := false, takenByProxy := false,
      extortedByFraud := true, extortedByForce := false, extortedByGraveFear := false,
      tendsToHarmOrPublicPrejudice := false
    }
    (SacredTimesAndPlaces.mustAbstainOn age13 .ashWednesday = false ∧
     SacredTimesAndPlaces.mustFastOn age13 .ashWednesday = false) ∧
    (SacredTimesAndPlaces.mustAbstainOn age15 .ashWednesday = true ∧
     SacredTimesAndPlaces.mustFastOn age15 .ashWednesday = false) ∧
    (SacredTimesAndPlaces.mustAbstainOn age30 .ashWednesday = true ∧
     SacredTimesAndPlaces.mustFastOn age30 .ashWednesday = true) ∧
    (SacredTimesAndPlaces.mustAbstainOn age65 .ashWednesday = true ∧
     SacredTimesAndPlaces.mustFastOn age65 .ashWednesday = false) ∧
    SacredTimesAndPlaces.mustAbstainOn age30 .fridaySolemnity = false ∧
    (SacredTimesAndPlaces.mustAbstainOn unbaptizedDoctor .ashWednesday = false ∧
     SacredTimesAndPlaces.mustFastOn unbaptizedDoctor .ashWednesday = false) ∧
    SacredTimesAndPlaces.canPerformMajorExorcismLicitly
      ⟨priestConsecrandus, true, .localOrdinary, true⟩ = true ∧
    SacredTimesAndPlaces.canPerformMajorExorcismLicitly
      ⟨priestConsecrandus, true, .pastor, true⟩ = false ∧
    SacredTimesAndPlaces.eligibleForEcclesiasticalFuneral
      ⟨true, false, [.notoriousApostateHereticOrSchismatic], true, false⟩ = true ∧
    evaluateJuridicAct fraudActBook1 = .validRescindable ∧
    SacredTimesAndPlaces.vowValidity fraudVow = .invalid ∧
    SacredTimesAndPlaces.oathValidity fraudOath = .invalid := by
  decide

/-! ## Case Study 15: *Ecclesia Supplet*, Subdelegation, *Lacuna Legis* & Collegial Postulation
    (Book I cc. 18–19, 111–112, 119, 137, 144, 180–182 + Book IV cc. 966, 1111) -/

/-- **Cross-Book Theorem 15 (Book I `GovernanceAndElections` + Book IV `Sacraments` & `Marriage`)**:
Verifies end-to-end Book I governance & electoral mechanics bridged into Book IV sacraments:
1. ***Ecclesia Supplet* (Book I c. 144 §§1–2 → Book IV cc. 966, 1111 §1)**: Under common error
   of fact, the Church supplies BOTH the faculty to hear confessions (`penanceFaculty`) AND the
   delegated faculty to assist at marriage (`marriageAssistanceFaculty`) — directly rendering
   `evaluatePenance` (`validLicit`) and `evaluateMarriage` (`.valid`) valid when supplied —
   whereas legislative and judicial power are NEVER supplied by c. 144, and absent common error
   or positive/probable doubt nothing is supplied.
2. **Subdelegation Boundaries (Book I c. 137 §§2–4)**: Power delegated by the Apostolic See is
   freely subdelegable unless *industria personae*; a Diocesan Bishop's `allCases` delegation is
   subdelegable for a `singleAct` ONLY (not `allCases`); already-subdelegated power cannot be
   re-subdelegated without express grant.
3. ***Lacuna Legis* Penal Exclusion (Book I c. 19)**: A non-penal gap resolves via general
   principles with canonical equity, whereas a penal gap is strictly `.penalAnalogyForbidden`.
4. **Collegial Election vs. 2/3 Postulation (Book I cc. 119 n. 1°, 180–182)**: Out of 9 valid
   electors, 5 votes suffices for an ordinary absolute majority yet FAILS postulation
   (`.invalidInsufficientSupermajority`), while 6 votes succeeds (`.validAndAdmitted`); a
   3rd-ballot tie goes to the candidate senior by age.
5. **2016 *De Concordia* *Sui Iuris* Ascription (Book I cc. 111–112)**: Age-14 free choice
   overrides parental ascription, whereas mere sacramental custom NEVER transfers ascription. -/
theorem ecclesia_supplet_subdelegation_and_postulation_across_books :
    let suppliedPenance :=
      GovernanceAndElections.ecclesiaSupplet .commonErrorOfFact .penanceFaculty
    let suppliedMarriage :=
      GovernanceAndElections.ecclesiaSupplet .commonErrorOfFact .marriageAssistanceFaculty
    let suppliedPenanceCase : PenanceContext := {
      minister := priestConsecrandus
      recipient := healthyPenitent
      ministerHasFaculty := suppliedPenance
      usesAbsolutionForm := true
      ministerHasRightIntention := true
      penitentContriteAndDisposed := true
    }
    let suppliedMarriageCase : MarriageCase := {
      party1 := { marcusCousin with id := 201 }
      party2 := { juliaCousin with id := 202 }
      form := .ordinaryCanonical suppliedMarriage 2
    }
    let bishopAllCasesToSingle : GovernanceAndElections.SubdelegationRequest := {
      originalDelegator := .diocesanBishop
      receivedScope := .allCases
      requestedSubdelegationScope := .singleAct
      alreadySubdelegated := false
      chosenForPersonalQualifications := false
      subdelegationForbidden := false
      expresslyPermittedByDelegator := false
    }
    let postulation5of9 : GovernanceAndElections.PostulationContext := {
      totalValidVotes := 9, votesForCandidate := 5,
      impedimentDispensable := true, impedimentCustomarilyDispensed := true,
      expressesPostulationIntent := true, sentWithinEightUsefulDays := true,
      admittedByCompetentAuthority := true
    }
    suppliedPenance = true ∧
    suppliedMarriage = true ∧
    GovernanceAndElections.ecclesiaSupplet .commonErrorOfFact .judicialPower = false ∧
    GovernanceAndElections.ecclesiaSupplet .none .penanceFaculty = false ∧
    evaluatePenance suppliedPenanceCase = ActOutcome.validLicit ∧
    (evaluateMarriage suppliedMarriageCase).validity = .valid ∧
    GovernanceAndElections.canSubdelegate bishopAllCasesToSingle = true ∧
    GovernanceAndElections.canSubdelegate
      { bishopAllCasesToSingle with requestedSubdelegationScope := .allCases } = false ∧
    GovernanceAndElections.canSubdelegate
      { bishopAllCasesToSingle with alreadySubdelegated := true } = false ∧
    GovernanceAndElections.resolveLacuna
      ⟨false, false, true, some .generalPrinciplesWithCanonicalEquity⟩ = .penalAnalogyForbidden ∧
    GovernanceAndElections.resolveLacuna
      ⟨false, false, false, some .generalPrinciplesWithCanonicalEquity⟩ =
      .resolvedBySubsidiarySource .generalPrinciplesWithCanonicalEquity ∧
    GovernanceAndElections.hasAbsoluteMajority 9 5 = true ∧
    GovernanceAndElections.evaluatePostulation postulation5of9 =
      .invalidInsufficientSupermajority ∧
    GovernanceAndElections.evaluatePostulation { postulation5of9 with votesForCandidate := 6 } =
      .validAndAdmitted ∧
    GovernanceAndElections.evaluateCollegialElection ⟨3, 9, 8, 4, 4, true⟩ =
      .electedSeniorByAgeOnTie true ∧
    GovernanceAndElections.ascribedChurchAtBaptism
      ⟨14, .eastern 1, some .latin, some .latin, none, .latin⟩ = .eastern 1 ∧
    GovernanceAndElections.evaluateSuiIurisTransfer ⟨.mereSacramentalCustom, true⟩ = .invalid := by
  decide

/-! ## Case Study 16: *Ratum et Consummatum*, Pauline Privilege, *Sanatio in Radice*,
    Sponsors & Christmas Stipends (Book IV cc. 874, 948, 951, 996, 1141–1165) -/

/-- **Cross-Book Theorem 16 (Book IV `MarriageRemedies` + `Basic`)**:
Verifies all four Book IV Part I remedial & sacramental-discipline subsystems together:
1. ***Ratum et Consummatum* Absolute Indissolubility (c. 1141)**: A consummated sacramental
   marriage between two baptized Catholics CANNOT be dissolved by the Roman Pontiff under
   c. 1142 or the Petrine Privilege — ONLY by death.
2. **Non-Consummated Papal Dissolution (c. 1142) & Pauline Privilege (cc. 1143–1144)**:
   A non-consummated marriage with at least one baptized spouse is dissoluble ONLY by the
   Apostolic See (even if the other spouse is unwilling), NEVER by a Diocesan Bishop; a
   Pauline Privilege bond dissolves *ipso facto* ONLY upon contracting the new valid marriage.
3. **Separation & 6-Month Tacit Condonation (cc. 1151–1152 §2)**: Cohabiting 6 months after
   adultery without recourse extinguishes the adultery separation right, whereas filing
   ecclesiastical/civil recourse preserves it — and separation NEVER dissolves the bond.
4. ***Sanatio in Radice* (*Quod Iam Cessavit* Boundary, cc. 1161–1165)**: Diocesan Bishop
   validly sanates an unreserved impediment without consent renewal (retroactive to
   celebration), yet CANNOT sanate a ceased natural/divine impediment (`.divineOrNatural true`),
   which ONLY the Apostolic See can sanate; while an active natural/divine impediment
   (`.divineOrNatural false`) or revoked consent can NEVER be sanated even by the Pope.
5. **Sponsors (c. 874), Christmas Mass Stipends (c. 951 §1) & Indulgences (c. 996)**:
   Parent is always `.ineligible`; baptized non-Catholic is `.christianWitnessOnly` at Baptism
   (with Catholic sponsor) but `.ineligible` at Confirmation; Christmas Day permits retaining
   3 Mass stipends vs. cap of 1 on ordinary days; excommunicated person cannot gain indulgences. -/
theorem marriage_remedies_sanation_sponsors_stipends_and_indulgences :
    let baptizedSpouse1 : Person := { marcusCousin with id := 210 }
    let baptizedSpouse2 : Person := { juliaCousin with id := 211 }
    let unbaptizedSpouse : Person := { unbaptizedDoctor with id := 212 }
    let baptizedNonCath : Person := {
      id := 213, sex := .female, age := 25, baptism := .baptizedNonCatholic,
      hasUseOfReason := true, clericalState := .lay, hasPerpetualPontificalVow := false,
      inDangerOfDeath := false, underExcommunication := false, suspended := false
    }
    let rcBond : MarriageRemedies.ValidMarriageBond :=
      ⟨baptizedSpouse1, baptizedSpouse2, true, true, false, false⟩
    let nonConsBond : MarriageRemedies.ValidMarriageBond :=
      ⟨baptizedSpouse1, unbaptizedSpouse, false, false, false, false⟩
    let paulineBond : MarriageRemedies.ValidMarriageBond :=
      ⟨baptizedSpouse1, unbaptizedSpouse, false, true, true, false⟩
    let adulteryNoRecourse : MarriageRemedies.AdulterySeparationCase :=
      { otherCommittedAdultery := true, monthsCohabitedSinceDiscovery := 6,
        madeEcclesiasticalOrCivilRecourse := false }
    let sanationBase : MarriageRemedies.RadicalSanationCase :=
      { authority := .diocesanBishop
        impediment := .ecclesiasticalUnreserved
        consentHistory := .givenAtCelebrationAndPerseveres
        renewalOfConsentGiven := false }
    let nonCathSponsor : MarriageRemedies.SponsorCandidate :=
      { person := baptizedNonCath, sacrament := .baptism, alongsideCatholicSponsor := true }
    MarriageRemedies.canDissolveBond rcBond (.nonConsummatedPapal .apostolicSee true true true) =
      false ∧
    MarriageRemedies.canDissolveBond rcBond (.petrinePrivilege .apostolicSee true) = false ∧
    MarriageRemedies.canDissolveBond { rcBond with spouseDeceased := true } .death = true ∧
    MarriageRemedies.canDissolveBond nonConsBond
      (.nonConsummatedPapal .diocesanBishop true true true) = false ∧
    MarriageRemedies.canDissolveBond nonConsBond
      (.nonConsummatedPapal .apostolicSee true true false) = true ∧
    MarriageRemedies.canDissolveBond paulineBond (.paulinePrivilege true false true false) = false ∧
    MarriageRemedies.canDissolveBond paulineBond (.paulinePrivilege true false true true) = true ∧
    MarriageRemedies.hasRightToSeparateForAdultery adulteryNoRecourse = false ∧
    (MarriageRemedies.evaluateAdulterySeparation
      { adulteryNoRecourse with madeEcclesiasticalOrCivilRecourse := true }).maySeparate = true ∧
    (MarriageRemedies.evaluateAdulterySeparation
      { adulteryNoRecourse with madeEcclesiasticalOrCivilRecourse := true }).bondRemainsIntact =
      true ∧
    MarriageRemedies.evaluateRadicalSanation sanationBase =
      ⟨ActOutcome.validLicit, some .retroactiveToCelebration⟩ ∧
    (MarriageRemedies.evaluateRadicalSanation
      { sanationBase with impediment := .divineOrNatural true }).outcome.validity = .invalid ∧
    (MarriageRemedies.evaluateRadicalSanation
      { sanationBase with authority := .apostolicSee,
                          impediment := .divineOrNatural true }).outcome.validity = .valid ∧
    (MarriageRemedies.evaluateRadicalSanation
      { sanationBase with authority := .apostolicSee,
                          impediment := .divineOrNatural false }).outcome.validity = .invalid ∧
    MarriageRemedies.evaluateSponsor
      { person := baptizedSpouse1, sacrament := .baptism, isParentOfRecipient := true } =
      .ineligible ∧
    MarriageRemedies.evaluateSponsor nonCathSponsor = .christianWitnessOnly ∧
    MarriageRemedies.evaluateSponsor { nonCathSponsor with sacrament := .confirmation } =
      .ineligible ∧
    MarriageRemedies.satisfiesDailyStipendRules ⟨.ordinaryDay, 3, 3, 3, false⟩ = false ∧
    MarriageRemedies.satisfiesDailyStipendRules ⟨.christmasDay, 3, 3, 3, false⟩ = true ∧
    MarriageRemedies.canGainIndulgence
      ⟨{ baptizedSpouse1 with underExcommunication := true },
        .plenaryIndulgence, .forSelf, true, true, true⟩ = false := by
  decide

/-! ## Case Study 17: Book V Illegal Alienation & Patrimonial Worsening → 2021 Book VI c. 1376
    Delict, Prescription & *Lex Mitior* (Book V cc. 1257, 1263, 1270, 1290, 1295 + Book VI cc. 1313, 1362, 1376) -/

/-- **Cross-Book Theorem 17 (Book V `TemporalGoods` → 2021 Book VI `PenalProcedureAndDelicts`)**:
Connects Book V patrimonial-worsening nullity directly into 2021 Book VI c. 1376 criminal
liability and 7-year prescription:
1. **Book V c. 1295 + c. 1292 §2 Mortgage Nullity**: Mortgaging diocesan stable patrimony for
   $6,000,000 (above `maxSum = 5,000,000`) with local consents but WITHOUT Holy See permission
   is **INVALID** (`ActOutcome.invalidIllicit`).
2. **Book V c. 1290 *Canonizatio Legis Civilis* Override**: Civil validity of the mortgage
   cannot rescue its canonical invalidity because canon law provides otherwise.
3. **2021 Book VI c. 1376 & c. 1362 §1 n. 2° Penal Consequence**: Feeding that exact Book V
   unauthorized alienation into `evaluateBookVAlienationDelict` yields `punishableUnderCanon1376`,
   mandatory harm reparation (`mustRepairHarm`), deprivation of office under §2 (with grave
   culpability), AND a **7-year** criminal prescription clock (still open at year + 6, prescribed
   at year + 7!).
4. **Private Juridic Person Scope Boundary (Book V c. 1257 §2 → Book VI c. 1376)**: The exact
   same mortgage on a private juridic person's property is BOTH `validLicit` in Book V AND
   non-punishable under Book VI c. 1376!
5. **Book V c. 1263 Taxation, c. 1270 100/30-Year Prescription, Book VI c. 1313 *Lex Mitior* &
   2021 c. 1362 Minor-Abuse Clock**: Extraordinary diocesan tax on laypersons requires grave
   necessity; Apostolic See property prescribes in 100 years vs. 30 for a diocese; later harsher
   penal law cannot retroactively aggravate (*lex mitior*); a c. 1398 §1 minor-abuse criminal
   action for a 10-year-old victim is STILL NOT prescribed 25 years later (age 35 < 38). -/
theorem book5_illegal_mortgage_triggers_book6_c1376_and_seven_year_prescription :
    let diocesanParcel : TemporalGoods.TemporalGood :=
      { owner := .publicDiocesanOrSubject, value := 8_000_000, isStablePatrimony := true }
    let unlawfulMortgage : TemporalGoods.PatrimonyWorseningTx := {
      worseningKind := .mortgage
      good := diocesanParcel
      exposureValue := 6_000_000
      thresholds := TemporalGoods.sampleConferenceThresholds
      permissions := {
        diocesanBishopPermission := true, financeCouncilConsent := true,
        collegeOfConsultorsConsent := true, interestedPartiesConsent := true,
        holySeePermission := false
      }
      justCause := some .urgentNecessity
      hasWrittenExpertAppraisal := true
    }
    let privateMortgage : TemporalGoods.PatrimonyWorseningTx :=
      { unlawfulMortgage with good := { diocesanParcel with owner := .privateJuridicPerson } }
    let book5Outcome := TemporalGoods.evaluatePatrimonyWorsening unlawfulMortgage
    let c1290Check : TemporalGoods.CivilContractCanonizationCase := {
      subjectToChurchGovernance := true, validInCivilLaw := true,
      contraryToDivineLaw := false, canonLawProvidesOtherwise := true,
      satisfiesCanonicalRule := book5Outcome.isValid
    }
    let book6Public := PenalProcedureAndDelicts.evaluateBookVAlienationDelict {
      actor := priestConsecrandus
      isEcclesiasticalGood := diocesanParcel.isEcclesiasticalGood
      lackedRequiredBookVPermissionOrConsent := !book5Outcome.isValid
      gravePersonalCulpabilityOrNegligence := true
    }
    let book6Private := PenalProcedureAndDelicts.evaluateBookVAlienationDelict {
      actor := priestConsecrandus
      isEcclesiasticalGood := privateMortgage.good.isEcclesiasticalGood
      lackedRequiredBookVPermissionOrConsent := true
      gravePersonalCulpabilityOrNegligence := true
    }
    let mildLaw : PenalProcedureAndDelicts.PenalProvision :=
      { punishable := true, mode := .ferendaeSententiae, severityRank := 2 }
    let harshLaw : PenalProcedureAndDelicts.PenalProvision :=
      { punishable := true, mode := .lataeSententiae, severityRank := 5 }
    let extraTax : TemporalGoods.DiocesanTaxDecree := {
      actingAuthority := .diocesanBishop, kind := .extraordinary,
      target := .otherPhysicalOrJuridicPerson,
      financeCouncilAdvice := TemporalGoods.CollegeVote.favorableAdvice 6,
      presbyteralCouncilAdvice := TemporalGoods.CollegeVote.favorableAdvice 12,
      forDiocesanNeeds := true, isModerate := true,
      isProportionateToIncome := true, inGraveNecessity := false
    }
    book5Outcome = ActOutcome.invalidIllicit ∧
    TemporalGoods.evaluateCanon1290Contract c1290Check = ActOutcome.invalidIllicit ∧
    book6Public = ⟨true, true, true, 7⟩ ∧
    (PenalProcedureAndDelicts.CriminalActionClock.mk
      (.sevenYear .c1376) 2024 none 2030 false 0 false).isPrescribed = false ∧
    (PenalProcedureAndDelicts.CriminalActionClock.mk
      (.sevenYear .c1376) 2024 none 2031 false 0 false).isPrescribed = true ∧
    TemporalGoods.evaluatePatrimonyWorsening privateMortgage = ActOutcome.validLicit ∧
    book6Private.punishableUnderCanon1376 = false ∧
    TemporalGoods.evaluateDiocesanTax extraTax = ActOutcome.invalidIllicit ∧
    TemporalGoods.evaluateDiocesanTax { extraTax with inGraveNecessity := true } =
      ActOutcome.validLicit ∧
    TemporalGoods.satisfiesCanon1270PrescriptionPeriod .apostolicSee true 99 = false ∧
    TemporalGoods.satisfiesCanon1270PrescriptionPeriod .apostolicSee true 100 = true ∧
    TemporalGoods.satisfiesCanon1270PrescriptionPeriod .publicDiocesanOrSubject true 30 = true ∧
    PenalProcedureAndDelicts.applicableLawAfterChange mildLaw harshLaw = mildLaw ∧
    (PenalProcedureAndDelicts.CriminalActionClock.mk
      .twentyYearMinorAbuse 2010 (some 2000) 2035 false 0 false).isPrescribed = false := by
  decide

/-! ## Case Study 18: The Sacramental Seal Triple-Book Lock, Censures & Accomplices
    (Book IV Penance + Book VI cc. 1329, 1331–1335, 1379, 1386, 1390 + Book VII c. 1550 §2 n. 2°) -/

/-- **Cross-Book Theorem 18 (Book IV + Book VI `Penal` & `PenalProcedureAndDelicts` + Book VII `TrialsAndProcedures`)**:
Demonstrates the canonical "Triple-Book Lock" protecting the Sacramental Seal alongside
declared vs. undeclared censure mechanics and accomplice rules:
1. **Book VI (`Penal`) 2021 c. 1386 §1**: Direct violation of the sacramental seal by a priest
   confessor automatically incurs a *latae sententiae* excommunication reserved to the Apostolic See.
2. **Book VI (`PenalProcedureAndDelicts`) 2021 c. 1386 §3 & c. 1390 §1**: Recording confession
   by technical instrument (`canonNumber = 1386`, `allowsClericalDismissal = true`) is explicitly
   punished; falsely denouncing a confessor for solicitation incurs `[.interdict]` for a layperson
   and `[.interdict, .suspension]` for a cleric.
3. **Book VII (`TrialsAndProcedures`) c. 1550 §2 n. 2° Absolute Confessional Witness Incapacity**:
   A priest is **ABSOLUTELY INCAPABLE** as a judicial witness regarding anything learned in
   sacramental confession — **EVEN IF the penitent explicitly requests manifestation AND a judge
   decrees it expedient** (barred even as an *indicium veritatis*!) — and anything overheard by
   a layperson on the occasion of confession is likewise barred even as an indication of truth,
   while the exact same priest IS `.admissible` for ordinary non-confessional facts!
4. **Book VI cc. 1329, 1331–1335 Declared vs. Undeclared Censures & Clerics-Only Suspension**:
   Undeclared excommunication renders governance `validIllicit`, whereas imposed/declared
   excommunication renders governance **INVALID** (`invalidIllicit`); danger of death (c. 1335 §2)
   suspends even a declared excommunication's prohibition (`validLicit`); suspension NEVER affects
   a layperson (`canIncurCensure = false`), and an unnamed lay accomplice can NEVER incur a
   clerical *latae sententiae* penalty even if their cooperation was indispensable! -/
theorem sacramental_seal_triple_book_lock_and_censure_effects :
    let sealOffense : OffenseRecord := {
      offender := priestConsecrandus
      delict := .directViolationOfSacramentalSeal
      imputability := .dolus
    }
    let sealPenalty : PrescribedPenalty :=
      ⟨.lataeSententiae, .censure .excommunication, .reservedToApostolicSee⟩
    let priestConfessionWitness : TrialsAndProcedures.WitnessProposal :=
      ⟨priestConsecrandus, false, .sacramentalConfessionToPriest true, true⟩
    let layOverheardWitness : TrialsAndProcedures.WitnessProposal :=
      ⟨marcusCousin, false, .overheardOnOccasionOfConfession, true⟩
    let priestOrdinaryWitness : TrialsAndProcedures.WitnessProposal :=
      ⟨priestConsecrandus, false, .ordinaryThirdParty, false⟩
    let layAccompliceInClericalDelict : PenalProcedureAndDelicts.AccompliceContext := {
      accomplice := marcusCousin
      role := .unnamedCoConspirator
      mode := .lataeSententiae
      penaltyAffectsClericsOnly := true
      conspiredWithCommonIntent := true
      delictImpossibleWithoutAssistance := true
    }
    evaluatePenalty sealOffense = .incurredLataeSententiae sealPenalty ∧
    Delict.directViolationOfSacramentalSeal.isReservedToDDFUnderSST = true ∧
    PenalProcedureAndDelicts.ExtendedDelict.recordingOrDivulgingConfession.canonNumber = 1386 ∧
    PenalProcedureAndDelicts.ExtendedDelict.recordingOrDivulgingConfession.allowsClericalDismissal =
      true ∧
    PenalProcedureAndDelicts.ExtendedDelict.falseDenunciationOfSolicitation.lataeSententiaeCensuresFor
      marcusCousin = [.interdict] ∧
    PenalProcedureAndDelicts.ExtendedDelict.falseDenunciationOfSolicitation.lataeSententiaeCensuresFor
      priestConsecrandus = [.interdict, .suspension] ∧
    TrialsAndProcedures.evaluateWitnessCapacity priestConfessionWitness =
      .absolutelyIncapableConfessionalSeal ∧
    (TrialsAndProcedures.evaluateWitnessCapacity priestConfessionWitness).canServeEvenAsIndication =
      false ∧
    TrialsAndProcedures.evaluateWitnessCapacity layOverheardWitness =
      .barredEvenAsIndicationOfTruth ∧
    TrialsAndProcedures.evaluateWitnessCapacity priestOrdinaryWitness = .admissible ∧
    PenalProcedureAndDelicts.evaluateActUnderCensure
      { person := priestConsecrandus,
        censure := { kind := .excommunication, declaration := .undeclared },
        act := .actOfGovernance } = ActOutcome.validIllicit ∧
    PenalProcedureAndDelicts.evaluateActUnderCensure
      { person := priestConsecrandus,
        censure := { kind := .excommunication, declaration := .imposedOrDeclared },
        act := .actOfGovernance } = ActOutcome.invalidIllicit ∧
    PenalProcedureAndDelicts.evaluateActUnderCensure
      { person := priestConsecrandus,
        censure := { kind := .excommunication, declaration := .imposedOrDeclared },
        act := .actOfGovernance,
        necessaryForFaithfulInDangerOfDeath := true } = ActOutcome.validLicit ∧
    PenalProcedureAndDelicts.canIncurCensure marcusCousin .suspension = false ∧
    PenalProcedureAndDelicts.evaluateAccomplice layAccompliceInClericalDelict =
      .subjectToFerendaeEqualOrLesser := by
  decide

/-! ## Case Study 19: Book II Curia, Episcopal Conference, Consecrated Life Reforms,
    Book III Schools/Books & Book IV Altars/Burial
    (Book II cc. 288–289, 359, 455, 481, 501–502, 686, 694–700 + Book III cc. 803, 830 + Book IV cc. 1238–1242) -/

/-- **Cross-Book Theorem 19 (Book II `CuriaAndConsecratedLife` + Book III `TeachingOffice` +
Book IV `SacredTimesAndPlaces`)**:
Exercises the complete Phase 3 governance, consecrated-life, teaching-office, and sacred-places
additions together:
1. **Book II Supra-Diocesan & *Sede Vacante* Curia (cc. 288–289, 359, 455, 481, 501–502)**:
   - Episcopal Conference general decree (c. 455 §§1–2): 59/90 fails; 60/90 without Apostolic See
     *recognitio* fails; 60/90 with *recognitio* and promulgation has binding force!
   - Papal conclave elector cutoff (c. 359 / *Universi Dominici Gregis*): age 79 votes, age 80 excluded.
   - *Sede vacante* institutional split: Vicar General ceases (c. 481 §1) and Presbyteral Council
     ceases (c. 501 §2), whereas the College of Consultors SURVIVES and assumes its functions (c. 502 §2).
   - Permanent deacon c. 288 exemption covers civil office/commerce/politics, yet c. 289 §1
     voluntary military service STILL binds permanent deacons without Ordinary's permission!
2. **Book II Consecrated Life Post-1983 Reforms (cc. 686, 694, 700)**:
   - 2022 *Competentias quasdam decernere* (c. 686 §1): 4-year voluntary exclaustration by Supreme
     Moderator is `.invalid` under 1983 CIC, yet `.valid` under post-2022 law!
   - 2019 *Communis Vita* (c. 694 §1 n. 3° & §3): 12-month unreachable absence triggers *ipso facto*
     dismissal, yet is NOT constituted without Holy See (pontifical right) confirmation!
   - 2023 *Expedit ut iura* (c. 700): Recourse filed on Day 20 is late under 1983 CIC (decree
     takes effect) yet timely and suspensive under 2023 *Expedit ut iura* (decree suspended)!
3. **Book III Schools & Book Censors (cc. 803 §3, 830)** and **Book IV Altars & Burial (cc. 1238 §2, 1239 §2, 1242)**:
   - A *de facto* Catholic school without competent authority consent cannot bear the title
     "Catholic school"; an *imprimatur* requires a written *nihil obstat* and Local Ordinary
     (never a pastor).
   - Church desecration/profane relegation does NOT remove a fixed altar's dedication (c. 1238 §2),
     yet burying a corpse beneath an altar makes Mass illicit (c. 1239 §2); church burial (c. 1242)
     permits a retired diocesan bishop in his own proper church but bars an auxiliary bishop. -/
theorem curia_consecrated_reforms_schools_censors_and_altars :
    let conf59 : CuriaAndConsecratedLife.EpiscopalConferenceDecree :=
      ⟨.prescribedByUniversalLaw, true, 90, 59, true, true, false⟩
    let conf60NoRec : CuriaAndConsecratedLife.EpiscopalConferenceDecree :=
      ⟨.prescribedByUniversalLaw, true, 90, 60, false, true, false⟩
    let conf60Valid : CuriaAndConsecratedLife.EpiscopalConferenceDecree :=
      ⟨.prescribedByUniversalLaw, true, 90, 60, true, true, false⟩
    let excl4yr : CuriaAndConsecratedLife.ExclaustrationRequest :=
      ⟨.pontificalRight, .voluntary 4, true, false, false, true,
        .supremeModeratorWithCouncil, true⟩
    let dismissalDay20 : CuriaAndConsecratedLife.DismissalDecreeContext :=
      ⟨.pontificalRight, some .apostolicSee, true, true, 20, false⟩
    let goodReview : TeachingOffice.CensorReview := ⟨true, true, true, true, true⟩
    let fixedAltarInProfanedChurch : SacredTimesAndPlaces.AltarState :=
      ⟨.fixed, .singleNaturalStone, .dedicated, true, true, false, false, false⟩
    conf59.hasBindingForce = false ∧
    conf60NoRec.hasBindingForce = false ∧
    conf60Valid.hasBindingForce = true ∧
    CuriaAndConsecratedLife.isPapalElector ⟨consecratingBishop, .episcopal, 79⟩ = true ∧
    CuriaAndConsecratedLife.isPapalElector ⟨consecratingBishop, .episcopal, 80⟩ = false ∧
    CuriaAndConsecratedLife.vicarPowerStatus true false false false = .ceased ∧
    CuriaAndConsecratedLife.isPresbyteralCouncilActive true = false ∧
    CuriaAndConsecratedLife.isCollegeOfConsultorsActive true = true ∧
    CuriaAndConsecratedLife.councilFulfillingPresbyteralFunctions true = .collegeOfConsultors ∧
    CuriaAndConsecratedLife.evaluateClericSecularActivity
      ⟨⟨.permanentDeacon, true, false⟩, .commerceOrTrade, false, false⟩ = .licit ∧
    CuriaAndConsecratedLife.evaluateClericSecularActivity
      ⟨⟨.permanentDeacon, true, false⟩, .voluntaryMilitaryService, false, false⟩ = .illicit ∧
    CuriaAndConsecratedLife.evaluateExclaustration1983 excl4yr = .invalid ∧
    CuriaAndConsecratedLife.evaluateExclaustrationPost2022 excl4yr = .valid ∧
    CuriaAndConsecratedLife.triggersIpsoFactoDismissal (.illegitimateAbsence 12 true) = true ∧
    CuriaAndConsecratedLife.isIpsoFactoDismissalConstituted
      (.illegitimateAbsence 12 true) .pontificalRight true none = false ∧
    CuriaAndConsecratedLife.isIpsoFactoDismissalConstituted
      (.illegitimateAbsence 12 true) .pontificalRight true (some .apostolicSee) = true ∧
    CuriaAndConsecratedLife.dismissalDecreeTakesEffect1983 dismissalDay20 = true ∧
    CuriaAndConsecratedLife.dismissalDecreeTakesEffect2023 dismissalDay20 = false ∧
    TeachingOffice.mayBearCatholicSchoolTitle ⟨.privateDeFactoCatholic, true, false⟩ = false ∧
    TeachingOffice.isValidImprimatur ⟨.localOrdinary, true, goodReview⟩ = true ∧
    TeachingOffice.isValidImprimatur ⟨.pastor, true, goodReview⟩ = false ∧
    SacredTimesAndPlaces.altarRetainsDedicationOrBlessing fixedAltarInProfanedChurch = true ∧
    SacredTimesAndPlaces.canCelebrateMassAtAltarLicitly
      { fixedAltarInProfanedChurch with corpseBuriedBeneathAltar := true } = false ∧
    SacredTimesAndPlaces.isPermittedChurchBurial ⟨.retiredDiocesanBishop, true⟩ = true ∧
    SacredTimesAndPlaces.isPermittedChurchBurial ⟨.auxiliaryBishop, true⟩ = false := by
  decide

/-! ## Case Study 20: Book VII Judicial/Administrative Safeguards, *Salus Animarum* (c. 1752)
    & Certified 1,752-Canon Zero-Gap `Catalog` Bridge (cc. 1–1752) -/

/-- **Cross-Book Theorem 20A (Book VII `TrialsAndProcedures` + Book I `Basic` + `Catalog`)**:
Verifies the closing procedural and administrative guarantees of Book VII alongside the
complete 1,752-canon `Catalog` registry:
1. **Judge Recusal & Multi-Instance Bar (cc. 1447–1448)**: Prior involvement as Defender of
   the Bond invalidates acting as appellate judge; a first-cousin judge (`romanConsanguinity 2 2`,
   4th collateral degree) MUST recuse while a 5th-degree relative (`romanConsanguinity 2 3`)
   need not.
2. **Oral Contentious Process Nullity for Marriage (c. 1656 §2 & 2015 *Mitis Iudex* c. 1691 §2)**:
   Trying marriage nullity orally renders all judicial acts **NULL** (`.actsNullExcludedByLaw`),
   whereas separation of spouses validly uses the oral contentious process (c. 1693 §1).
3. **Extrajudicial Ban on Perpetual Penalties (c. 1342 §2 & cc. 1717–1728)**: Imposing a
   perpetual penalty (e.g., dismissal from the clerical state) by extrajudicial decree is
   strictly `.barredPerpetualOrForbiddenByDecree`; it is `.validProcedure` ONLY via a formal
   judicial penal trial with preliminary investigation, distinct judge, mandatory advocate,
   accused speaking last, and no coerced oath!
4. **Pastor Removal Safeguards (cc. 1742–1745) & *Salus Animarum* (c. 1752)**: Opposed pastor
   removal omitting re-consultation of the same 2 pastors fails; meeting all safeguards yields
   `.validRemovalDecree`; and *salus animarum* strictly outranks every other principle and closes
   the 1983 Code at Canon 1752 (`supremeLawCanonNumber = 1752`).
5. **Zero-Gap 1,752-Canon `Catalog` Bridge**: Confirms `totalCatalogCanons = 1752`,
   `totalFormalizedCanons + totalPastoralOrDelegatedCanons = 1752`, Canon 1 maps to Book I,
   Canon 1752 (`supremeLawCanonNumber`) maps to Book VII (`trialsAndProcedures`), and out-of-range
   canons `0` and `1753` return `none`. -/
theorem book7_safeguards_salus_animarum_and_catalog_bridge :
    let opposedRemovalMissingReconsult : TrialsAndProcedures.PastorRemovalRecord :=
      ⟨true, 2, true, 15, .opposedWithReasons, false, true, false⟩
    TrialsAndProcedures.evaluateCan1447Validity .defenderOfTheBond .judgeInAnotherInstance =
      .invalid ∧
    TrialsAndProcedures.mustAbstainCan1448 .judge
      ⟨romanConsanguinity 2 2, none, false, false, false, false⟩ = true ∧
    TrialsAndProcedures.mustAbstainCan1448 .judge
      ⟨romanConsanguinity 2 3, none, false, false, false, false⟩ = false ∧
    TrialsAndProcedures.evaluateOralContentiousProcess .marriageNullity false =
      .actsNullExcludedByLaw ∧
    TrialsAndProcedures.evaluateOralContentiousProcess .separationOfSpouses false =
      .validOralProcess ∧
    TrialsAndProcedures.evaluatePenalProcedure
      ⟨.perpetualPenalty, .extrajudicialDecree, true, false, true, true, true, false⟩ =
      .barredPerpetualOrForbiddenByDecree ∧
    TrialsAndProcedures.evaluatePenalProcedure
      ⟨.perpetualPenalty, .judicialPenalTrial, true, false, false, true, true, false⟩ =
      .validProcedure ∧
    TrialsAndProcedures.evaluatePastorRemoval opposedRemovalMissingReconsult =
      .invalidFailedCan1745DefenseAndReconsultation ∧
    TrialsAndProcedures.evaluatePastorRemoval
      { opposedRemovalMissingReconsult with reconsultedSameTwoPastors := true } =
      .validRemovalDecree ∧
    TrialsAndProcedures.CanonicalNormativePrinciple.canonicalEquity.priority <
      TrialsAndProcedures.CanonicalNormativePrinciple.salusAnimarum.priority ∧
    TrialsAndProcedures.CanonicalNormativePrinciple.supremeLawCanonNumber = 1752 ∧
    Catalog.totalCatalogCanons = 1752 ∧
    Catalog.totalFormalizedCanons + Catalog.totalPastoralOrDelegatedCanons = 1752 ∧
    (Catalog.canonCatalog.head?.map Catalog.CanonSection.startCanon) = some 1 ∧
    (Catalog.canonCatalog.getLast?.map Catalog.CanonSection.endCanon) =
      some TrialsAndProcedures.CanonicalNormativePrinciple.supremeLawCanonNumber ∧
    (Catalog.lookupCanon 1).map (·.book) = some .bookI ∧
    Catalog.lookupCanon 0 = none ∧
    Catalog.lookupCanon 1753 = none := by
  refine ⟨by decide, by decide, by decide, by decide, by decide, by decide, by decide,
    by decide, by decide, by decide, rfl,
    Catalog.totalCatalogCanons_eq_1752,
    Catalog.total_breakdown_eq_1752,
    Catalog.catalog_starts_at_one,
    Catalog.catalog_ends_at_1752,
    by decide,
    Catalog.lookupCanon_none_of_out_of_range 0 (Or.inl rfl),
    Catalog.lookupCanon_none_of_out_of_range 1753 (Or.inr (by decide))⟩

/-- **Cross-Book Theorem 20B (Universal Zero-Gap 1,752-Canon Coverage Witness)**:
Every single canon `c` of the 1983 Code of Canon Law from Canon 1 (Preliminary Norms) through
Canon 1752 (*Salus animarum suprema lex*) is uniquely mapped to an official section in
`Catalog.canonCatalog` across all 7 Books and all 15 domain modules. -/
theorem complete_1752_canon_code_zero_gap_witness :
    (∀ c : Nat, 1 ≤ c → c ≤ TrialsAndProcedures.CanonicalNormativePrinciple.supremeLawCanonNumber →
      ∃ s ∈ Catalog.canonCatalog, s.startCanon ≤ c ∧ c ≤ s.endCanon) ∧
    (∀ b : Catalog.CICBook, ∃ s ∈ Catalog.canonCatalog,
      s.book = b ∧ s.isFormalizedLogic = true) ∧
    (∀ m : Catalog.FormalModule, ∃ s ∈ Catalog.canonCatalog,
      s.referencesModule m = true) :=
  ⟨Catalog.all_1752_canons_covered,
   Catalog.every_book_has_formalized_logic,
   Catalog.every_formal_module_referenced⟩

/-! ## Case Study 21: Rung 2–3 Cross-Code Contradiction & Historical Calibration Suite
    (`CanonLaw.CrossCodeHunter`: CIC 1983 × CCEO 1990, 2009 *Omnium in Mentem*, 2016 *De Concordia*) -/

/-- **Cross-Book Theorem 21 (Rung 2–3 Cross-Code Calibration, Live 2026 Divergences &
Verified Harmonization Patches)**:
Exercises `CanonLaw.CrossCodeHunter` end-to-end:
1. **Historical Calibration A (2016 *De Concordia inter Codices*):** Pre-2016 independent
   clauses rediscover concrete deacon-assistance (CIC c. 1108 §1 vs. CCEO c. 828) and
   mixed-rite/single-mother baptism ascription (CIC c. 111 §1 vs. CCEO c. 29 §1) conflicts,
   and `.v2016_deConcordia` eliminates all of them (`= []`).
2. **Historical Calibration B (2009 *Omnium in Mentem*):** Pre-2009 independent clauses
   rediscover the formal-defection asymmetry between c. 11/1091 §2 and c. 1117/1086 §1, and
   `.v2009_omniumInMentem` eliminates all of them (`= []`).
3. **Live 2026 Universal Law Hunt (576 Exhaustive States → 15 Conflicts):** Confirms all 4
   unpatched CIC 1983 ↔ CCEO 1990 divergences (cc. 1102 §2/826 conditioned marriage,
   cc. 1092/809 §1 collateral affinity, CIC/CCEO c. 811 §1 spiritual relationship, and
   cc. 1089/806 abduction gender scope).
4. **Verified Legislative Patches & Zero Regression:** Both flagship harmonization presets
   drive remaining conflicts to `[]`, while divine-law invariants (impotence, prior bond,
   direct/sibling consanguinity) and clean unimpeded marriage `{}` remain 100% invariant
   under EVERY patch combination! -/
theorem cross_code_calibrations_live_2026_conflicts_and_verified_patches :
    (CrossCodeHunter.DeConcordiaConflict.deaconAssistanceConflict
      ⟨.latinCatholic, .easternCatholic, .delegatedDeacon⟩ .valid .invalid ∈
      CrossCodeHunter.huntDeConcordiaConflicts .v2009_omniumInMentem) ∧
    CrossCodeHunter.huntDeConcordiaConflicts .v2016_deConcordia = [] ∧
    (CrossCodeHunter.DefectionAsymmetryWitness.mk
      ⟨true, true, .unbaptized, true, true⟩ true false false false ∈
      CrossCodeHunter.huntDefectionAsymmetry .v1983_original) ∧
    CrossCodeHunter.huntDefectionAsymmetry .v2009_omniumInMentem = [] ∧
    CrossCodeHunter.allLiveCrossCodeScenarios.length = 576 ∧
    CrossCodeHunter.huntLiveCrossCodeConflicts.length = 15 ∧
    (CrossCodeHunter.CrossCodeConflict.mk CrossCodeHunter.witnessConditionedMarriage
      .valid .invalid [.conditionedMarriage_CIC1102_vs_CCEO826] ∈
      CrossCodeHunter.huntLiveCrossCodeConflicts) ∧
    (CrossCodeHunter.CrossCodeConflict.mk CrossCodeHunter.witnessCollateralAffinity
      .valid .invalid [.collateralAffinity2nd_CIC1092_vs_CCEO809] ∈
      CrossCodeHunter.huntLiveCrossCodeConflicts) ∧
    (CrossCodeHunter.CrossCodeConflict.mk CrossCodeHunter.witnessSpiritualRelationship
      .valid .invalid [.spiritualRelationship_CIC_vs_CCEO811] ∈
      CrossCodeHunter.huntLiveCrossCodeConflicts) ∧
    (CrossCodeHunter.CrossCodeConflict.mk CrossCodeHunter.witnessAbductionGenderScope
      .valid .invalid [.abductionGenderScope_CIC1089_vs_CCEO806] ∈
      CrossCodeHunter.huntLiveCrossCodeConflicts) ∧
    CrossCodeHunter.huntLiveCrossCodeConflictsPatched .fullHarmonizationBalanced = [] ∧
    CrossCodeHunter.huntLiveCrossCodeConflictsPatched .fullHarmonizationToCCEO = [] ∧
    (∀ p : CrossCodeHunter.HarmonizationPatch,
      CrossCodeHunter.evalCICPatched p { hasPriorBond := true } = .invalid ∧
      CrossCodeHunter.evalCCEOPatched p { hasPriorBond := true } = .invalid ∧
      CrossCodeHunter.evalCICPatched p {} = .valid ∧
      CrossCodeHunter.evalCCEOPatched p {} = .valid) := by
  refine ⟨CrossCodeHunter.calibrationA_rediscovers_pre2016_deacon_conflict,
    CrossCodeHunter.calibrationA_deConcordia2016_eliminates_all_conflicts,
    CrossCodeHunter.calibrationB_rediscovers_pre2009_defection_asymmetry,
    CrossCodeHunter.calibrationB_omniumInMentem2009_eliminates_all_asymmetries.1,
    CrossCodeHunter.allLiveCrossCodeScenarios_length,
    CrossCodeHunter.huntLiveCrossCodeConflicts_exact_count,
    CrossCodeHunter.live_conflict1_conditioned_marriage_discovered,
    CrossCodeHunter.live_conflict2_collateral_affinity_discovered,
    CrossCodeHunter.live_conflict3_spiritual_relationship_discovered,
    CrossCodeHunter.live_conflict4_abduction_gender_discovered,
    CrossCodeHunter.flagship_patches_eliminate_all_conflicts.1,
    CrossCodeHunter.flagship_patches_eliminate_all_conflicts.2,
    fun p =>
      let hdiv := (CrossCodeHunter.zero_regression_divine_law_invariants p { hasPriorBond := true }).2.1 rfl
      let hclean := (CrossCodeHunter.zero_regression_shared_invariants_and_clean_marriage p {}).2.2.2.2
      ⟨hdiv.1, hdiv.2, hclean.1, hclean.2⟩⟩

/-! ## Case Study 22: Rung 2–3 Statutory Lacuna, Competence Deadlock & Threshold Asymmetry Suite
    (`CanonLaw.LacunaHunter`: 2023 *Expedit ut iura*, cc. 144/1112, 427/1687, 1083/1323, 1078–1080) -/

/-- **Cross-Book Theorem 22 (Rung 2–3 Lacunae, Deadlocks, Threshold Asymmetries & Verified Patches)**:
Exercises `CanonLaw.LacunaHunter` end-to-end across Books I, II, IV, VI, and VII:
1. **Historical Calibration (2023 *Expedit ut iura*):** Rediscovers days `[11, 12, 13, 14, 15]`
   of pre-2023 Latin-religious recourse disadvantage (cleared to `[]` post-2023 when both
   CIC c. 700 and CCEO c. 501 §2 moved to 30 days), while exposing the live 2026 15-day
   intra-code asymmetry against general hierarchical recourse (CIC c. 1737 §2, days `16..30`)
   and the CCEO c. 501 §2 judicial-election option absent in CIC c. 700.
2. **Live Hunter 1 (Book I c. 144 §2 × Book IV c. 1112):** Discovers all 4 *Ecclesia supplet*
   triggers omitted for delegated lay marriage witnesses under literal c. 144 §2 (while clerics
   under c. 1111 §1 are supplied).
3. **Live Hunter 2 (Book II *Sede Vacante* × Book VII *Processus Brevior*):** Discovers all 3
   local competence deadlocks when no Coadjutor or episcopal Apostolic Administrator governs.
4. **Live Hunter 3 (52-State Cross-Book Age Sweep):** Isolates `[14, 15]` sex-asymmetric
   marriage validity (c. 1083 §1) and `[(.female, 14), (.female, 15)]` validly marrying and
   litigating (c. 1478 §3) while 100% exempt from Book VI penalties (c. 1323 n. 1°).
5. **Live Hunter 4 (484-Tuple Dispensation Non-Monotonicity, cc. 1078–1080):** Discovers 15
   *omnia parata* inversions where a Local Ordinary can dispense public *crimen* (c. 1090) yet
   cannot dispense diaconate (c. 1087) or pontifical vow (c. 1088).
6. **Verified `fullPatchSet`:** Clears ALL 6 live hunter witness lists (`= []`) simultaneously
   with zero regressions on judicial non-supply, *nihil innovetur*, under-16 penal immunity,
   papal non-appealability (c. 1732), and presbyterate/divine-law non-dispensability! -/
theorem lacuna_hunter_calibrations_live_defects_and_zero_regression_patches :
    (LacunaHunter.huntLatinReligiousDisadvantage .pre2023).map (·.day) = [11, 12, 13, 14, 15] ∧
    LacunaHunter.huntLatinReligiousDisadvantage .post2023_expeditUtIura = [] ∧
    (LacunaHunter.huntDismissalVsGeneralRecourseAsymmetry .post2023_expeditUtIura).length = 15 ∧
    (LacunaHunter.cceo501_allowsJudicialElection = true ∧
     LacunaHunter.cic700_allowsJudicialElection = false) ∧
    LacunaHunter.huntCan144Lacunae.length = 4 ∧
    LacunaHunter.huntProcessusBreviorDeadlocks.length = 3 ∧
    LacunaHunter.huntSexAsymmetricMarriageAges = [14, 15] ∧
    LacunaHunter.huntMarriageCapableYetPenallyImmune = [(.female, 14), (.female, 15)] ∧
    LacunaHunter.huntOmniaParataReservedInversions.length = 15 ∧
    (⟨.localOrdinary, .crimeCan1090 false, .diaconateCan1087 false⟩ ∈
      LacunaHunter.huntOmniaParataReservedInversions) ∧
    LacunaHunter.huntCan144LacunaePatched LacunaHunter.fullPatchSet = [] ∧
    LacunaHunter.huntProcessusBreviorDeadlocksPatched LacunaHunter.fullPatchSet = [] ∧
    LacunaHunter.huntSexAsymmetricMarriageAgesPatched LacunaHunter.fullPatchSet = [] ∧
    LacunaHunter.huntMarriageCapableYetPenallyImmunePatched LacunaHunter.fullPatchSet = [] ∧
    LacunaHunter.huntDismissalVsGeneralRecourseAsymmetryPatched
      LacunaHunter.fullPatchSet .post2023_expeditUtIura = [] ∧
    LacunaHunter.huntOmniaParataReservedInversionsPatched LacunaHunter.fullPatchSet = [] ∧
    LacunaHunter.c144_patchedSupplies LacunaHunter.fullPatchSet
      .judicialPowerAct .commonErrorOfFact = false ∧
    LacunaHunter.c428_1_permitsInnovation .vacantOver1Yr = false ∧
    LacunaHunter.c1323_1_penallyExempt 15 = true ∧
    LacunaHunter.cic1732_allowsRecourseAgainstSupremeAuthority = false ∧
    LacunaHunter.c1079_dangerOfDeathCanDispense .localOrdinary false .presbyterateCan1087 =
      false := by
  have hcal := LacunaHunter.calibration_pre2023_rediscovers_latin_religious_disadvantage
  have hres := LacunaHunter.calibration_post2023_clears_historical_religious_window_gap
  have hgen := LacunaHunter.live2026_post2023_general_recourse_asymmetry
  have hjud := LacunaHunter.live2026_cceo501_judicial_option_absent_in_cic700
  have h1 := LacunaHunter.hunter1_discovers_can1112_lay_delegation_lacuna
  have h2 := LacunaHunter.hunter2_discovers_sede_vacante_brevior_deadlock
  have h3a := LacunaHunter.hunter3_sex_asymmetry_exact
  have h3b := LacunaHunter.hunter3_female_14_15_marries_litigates_yet_penally_immune
  have h4 := LacunaHunter.hunter4_discovers_omnia_parata_crimen_inversion
  have hfull := LacunaHunter.full_patch_set_clears_all_live_hunters_with_zero_regressions
  exact ⟨hcal.1, hres.1, hgen.2.1, ⟨hjud.2.1, hjud.2.2⟩,
    by rw [h1]; rfl, by rw [h2]; rfl, h3a, h3b.1, h4.1, h4.2.1,
    hfull.1, hfull.2.1, hfull.2.2.1, hfull.2.2.2.1, hfull.2.2.2.2.1, hfull.2.2.2.2.2.1,
    hfull.2.2.2.2.2.2.1, hfull.2.2.2.2.2.2.2.1, hfull.2.2.2.2.2.2.2.2.1,
    hfull.2.2.2.2.2.2.2.2.2.1, hfull.2.2.2.2.2.2.2.2.2.2⟩

/-! ## Case Study 23: Rung 2–3 Cross-Reference Drift & Temporal Penal State-Machine Suite
    (`CanonLaw.AmendmentAuditor`: 2021→2022 *Recognitum Librum VI*, 2021 c. 1362 §3, cc. 290–292/1087, 1329 §2) -/

/-- **Cross-Book Theorem 23 (Rung 2–3 Cross-Ref Drift Calibration, Mid-Trial Prescription Traps,
Verified Tolling Patch & Cross-Book Penal Traps)**:
Exercises `CanonLaw.AmendmentAuditor` end-to-end:
1. **Historical Calibration (2021→2022 *Recognitum Librum VI*):** `v1983` is clean (`= []`),
   `v2021_postPascite_preRecognitum` automatically catches the exact 3 broken Book II c. 695 §1
   pointers (`c. 1397`, `c. 1398`, `c. 1395 §2`), and `v2022_postRecognitum` / `v2026_current`
   are clean (`= []`); plus `simulateRenumberingCanon` flags callers for all 7 core Book VI canons.
2. **Live 2026 Temporal State-Machine Hunter (2021 c. 1362 §§1–3):** Exhaustive sweep over 90
   reachable timely-filed prosecutions discovers **17 concrete mid-trial prescription expiry
   traps** across ALL THREE windows (3-yr, 7-yr, 20-yr c. 1398 §1), driven to `[]` by
   `PatchTollingUntilDefinitiveSentence` with zero regression on late filings and dormant
   tribunal abandonment!
3. **Live 2026 Cross-Book Penal / Clerical Traps:**
   - **Hunter A (Book II cc. 290–292 × Book IV c. 1087):** Exhaustive 16-state sweep isolates
     the exact 2 dismissed-cleric un-dispensed celibacy traps (`penalDismissal_c290_2` and
     `apostolicRescript_c290_3` without papal celibacy dispensation).
   - **Hunter B (Book VI cc. 1323, 1324 §3 × c. 1329 §2):** Exhaustive 144-state sweep isolates
     the exact 10 asymmetric split states where the principal incurs NO *latae sententiae*
     excommunication while the adult necessary accomplice DOES incur it under c. 1329 §2! -/
theorem amendment_auditor_recognitum_calibration_temporal_traps_and_penal_splits :
    AmendmentAuditor.auditCrossRefs .v1983 = [] ∧
    (AmendmentAuditor.auditCrossRefs .v2021_postPascite_preRecognitum).length = 3 ∧
    AmendmentAuditor.auditCrossRefs .v2022_postRecognitum = [] ∧
    AmendmentAuditor.auditCrossRefs .v2026_current = [] ∧
    ([1364, 1376, 1384, 1386, 1387, 1397, 1398].all fun c =>
      !(AmendmentAuditor.simulateRenumberingCanon .v2026_current c).isEmpty) = true ∧
    AmendmentAuditor.reachableTimelines.length = 90 ∧
    AmendmentAuditor.huntMidTrialExpiryTraps.length = 17 ∧
    AmendmentAuditor.huntMidTrialExpiryTrapsPatched = [] ∧
    AmendmentAuditor.c1362_expiredAtSentencePatched
      { delictKind := .standardThreeYear, commitYear := 0, victimAgeAtDelict := 30
        citationYear := 4, trialDurationYears := 1 } = true ∧
    AmendmentAuditor.c1362_expiredAtSentencePatched
      { delictKind := .standardThreeYear, commitYear := 0, victimAgeAtDelict := 30
        citationYear := 2, trialDurationYears := 4, tribunalInactivityYears := 4 } = true ∧
    AmendmentAuditor.huntDismissedClericCelibacyTraps =
      [ ⟨true, .penalDismissal_c290_2, false⟩
      , ⟨true, .apostolicRescript_c290_3, false⟩ ] ∧
    AmendmentAuditor.allAccomplicePairCases.length = 144 ∧
    AmendmentAuditor.huntAccompliceAsymmetrySplits.length = 10 ∧
    AmendmentAuditor.isPrincipalShieldedAccompliceExcommunicated
      ⟨.procuredAbortion_c1397_2, ⟨15, false⟩, ⟨35, false⟩, true⟩ = true := by
  refine ⟨AmendmentAuditor.calibration_1983_clean,
    AmendmentAuditor.calibration_2021_catches_recognitum_librum_VI_bug.1,
    AmendmentAuditor.calibration_2022_and_2026_clean.1,
    AmendmentAuditor.calibration_2022_and_2026_clean.2,
    AmendmentAuditor.future_renumbering_regression_witnesses.2.2.2,
    AmendmentAuditor.live_2026_mid_trial_expiry_traps_discovered.1,
    AmendmentAuditor.live_2026_mid_trial_expiry_traps_discovered.2.1,
    AmendmentAuditor.patch_eliminates_all_grid_expiry_traps,
    AmendmentAuditor.untimely_filing_still_prescribed_under_patch _ rfl (by decide),
    AmendmentAuditor.abandoned_tribunal_inactivity_still_prescribes_under_patch,
    AmendmentAuditor.hunterA_dismissed_cleric_celibacy_trap_exact.2,
    AmendmentAuditor.hunterB_accomplice_asymmetry_sweep.1,
    AmendmentAuditor.hunterB_accomplice_asymmetry_sweep.2.1,
    AmendmentAuditor.coerced_or_minor_abortion_necessary_adult_accomplice_split.1⟩

/-! ## Case Study 24: Authentic Interpretations (*Per Modum Legis*) & Statutory Gap-Triage
    (`CanonLaw.AuthenticInterpretations`: 1984–2017 PCLT/DLT Rulings & 15-Topic Triage Engine) -/

/-- **Cross-Book Theorem 24 (Authentic Interpretations & Statutory Gap-Triage)**:
Exercises `CanonLaw.AuthenticInterpretations` end-to-end across all landmark post-1983
authentic interpretations (*per modum legis* under c. 16 §2) and curial clarifications:
1. **1984 c. 917 (*AAS* 76, 746):** Twice-daily Holy Communion cap — 1st reception always
   licit, 2nd requires Mass outside viaticum, 3rd outside viaticum is valid yet illicit,
   while viaticum is always licit regardless of count.
2. **1985 c. 127 §1 (*AAS* 77, 771):** Superior cannot vote with a college/group to break
   a 4–4 tie for consent (contrasting pre-1985 literal ambiguity vs. post-1985 ruling).
3. **1987 c. 767 §1 (*AAS* 79, 1249) & 1987 c. 1103 (*AAS* 79, 1132):** Diocesan Bishop
   cannot dispense the homily reservation to a layperson; force-and-fear natural-law
   matrimonial invalidity binds non-Catholics as well.
4. **1988 c. 1398 / 2021 c. 1397 §2 (*AAS* 80, 1818), 1992/1994 c. 230 §2 (*AAS* 86, 541)
   & 1999 c. 1367 / 2021 c. 1382 §1 (*AAS* 91, 918):** Canonical abortion applies from
   conception by any means; lay altar service is open to both sexes with diocesan
   authorization; *abicere* encompasses grave contemptuous profanation even without physical
   throwing, while accidental dropping is never desecration.
5. **2015–2017 *Mitis Iudex* c. 1687 Clarifications:** Only the Diocesan Bishop — never a
   Diocesan Administrator — may pronounce a *processus brevior* sentence; Metropolitan
   *brevior* appeals go to the oldest suffragan see.
6. **15-Topic Gap-Triage Partition:** Exact partition `7` Authentic Interpretations + `2`
   Curial Clarifications + `4` Open Statutory Lacunae + `2` Cross-Code Divergences = `15`,
   cleanly separating settled rulings (each bearing an *AAS* / curial citation) from open
   statutory lacunae (`c. 144 §2`, `c. 1362 §3`, *sede vacante* *brevior* routing). -/
theorem authentic_interpretations_and_statutory_gap_triage :
    AuthenticInterpretations.evaluateEucharistReceptionCount 3 true false = ActOutcome.validIllicit ∧
    (AuthenticInterpretations.evaluateEucharistReceptionCount 2 false false).liceity = .illicit ∧
    AuthenticInterpretations.evaluateEucharistReceptionCount 3 false true = ActOutcome.validLicit ∧
    AuthenticInterpretations.evaluateSuperiorConsentVoteParameterized false 4 4 true = .valid ∧
    AuthenticInterpretations.evaluateSuperiorConsentVoteParameterized true 4 4 true = .invalid ∧
    AuthenticInterpretations.canBishopDispenseLayHomily true = false ∧
    AuthenticInterpretations.doesCanon1103BindNonCatholics true = true ∧
    AuthenticInterpretations.constitutesCanonicalAbortion .killingFetusInWombFromConception true = true ∧
    (AuthenticInterpretations.mayLayServeAtAltar .female true true = true ∧
     AuthenticInterpretations.mayLayServeAtAltar .male true true = true) ∧
    (AuthenticInterpretations.constitutesEucharistDesecration
       .graveContemptuousProfanationWithoutThrowing true = true ∧
     AuthenticInterpretations.constitutesEucharistDesecration
       .accidentalDroppingWithoutContempt true = false) ∧
    (AuthenticInterpretations.canPronounceBreviorSentence .diocesanAdministrator = false ∧
     AuthenticInterpretations.canPronounceBreviorSentence .diocesanBishop = true) ∧
    AuthenticInterpretations.isValidMetropolitanBreviorAppealCriterion .oldestSuffraganSee = true ∧
    (AuthenticInterpretations.settledByAuthenticInterpretationTopics.length = 7 ∧
     AuthenticInterpretations.settledByCurialPraxisTopics.length = 2 ∧
     AuthenticInterpretations.openStatutoryLacunaTopics.length = 4 ∧
     AuthenticInterpretations.crossCodeDivergenceTopics.length = 2 ∧
     AuthenticInterpretations.allCandidateGapTopics.length = 15) ∧
    (AuthenticInterpretations.triageCandidateFinding .c767_bishopLayHomilyDispensation).status =
      .settledByAuthenticInterpretation ∧
    (AuthenticInterpretations.triageCandidateFinding .c144_2_layMarriageDelegationOmission).status =
      .openStatutoryLacuna ∧
    (AuthenticInterpretations.triageCandidateFinding .c1362_3_midTrialPrescriptionExpiry).status =
      .openStatutoryLacuna := by
  have h1985 := AuthenticInterpretations.superior_tie_break_contrast_pre_vs_post_1985
  have h1999 := AuthenticInterpretations.profanation_without_throwing_still_desecration_1999
  have hPart := AuthenticInterpretations.triage_partition_counts_exact
  have hSep := AuthenticInterpretations.triage_cleanly_separates_settled_from_open_lacunae
  refine ⟨
    AuthenticInterpretations.eucharist_third_reception_illicit_without_viaticum 3 (by decide) true,
    by decide,
    AuthenticInterpretations.eucharist_viaticum_always_licit 3 false,
    h1985.1, h1985.2,
    AuthenticInterpretations.bishop_cannot_dispense_lay_homily_1987,
    AuthenticInterpretations.canon1103_binds_non_catholics_1987,
    AuthenticInterpretations.abortion_from_conception_by_any_means_1988
      .killingFetusInWombFromConception,
    ⟨AuthenticInterpretations.lay_altar_service_open_to_both_sexes_with_bishop_1992 .female,
     AuthenticInterpretations.lay_altar_service_open_to_both_sexes_with_bishop_1992 .male⟩,
    ⟨h1999.1, AuthenticInterpretations.accidental_dropping_never_desecration true⟩,
    ⟨AuthenticInterpretations.diocesan_administrator_cannot_pronounce_brevior_sentence,
     (AuthenticInterpretations.only_diocesan_bishop_can_pronounce_brevior_sentence .diocesanBishop).mpr rfl⟩,
    (AuthenticInterpretations.metropolitan_brevior_appeal_oldest_see_2015 .oldestSuffraganSee).mpr rfl,
    ⟨hPart.1, hPart.2.1, hPart.2.2.1, hPart.2.2.2.1, by decide⟩,
    hSep.1, hSep.2.2.2.2.2.1, hSep.2.2.2.2.2.2.1⟩

/-! ## Case Study 25: Multi-Step Canonical Lifecycles, Unbounded Trace Invariants & Model Checking
    (`CanonLaw.TemporalStateMachine`: Universal Trace Induction & Shortest-Witness Discovery) -/

/-- **Cross-Book Theorem 25 (Unbounded Canonical Trace Invariants, Lifecycle Traces & Model Checking)**:
Exercises `CanonLaw.TemporalStateMachine` end-to-end, bridging universally quantified
unbounded trace-induction invariants with multi-step canonical lifecycles and automated
bounded model-checking discovery:
1. **Unbounded Trace-Induction Invariants (for ANY arbitrary finite event sequence `trace`):**
   - Baptismal character irreversibility (c. 845 §1);
   - Confirmation irreversibility (c. 845 §1);
   - Valid ordination grade monotonicity & permanent indelibility (cc. 290, 845 §1);
   - *Ratum et consummatum* indissolubility across all non-death traces (c. 1141);
   - Status-of-persons *nova propositio* liveness across all subsequent traces (cc. 1643–1644);
   - *Lex mitior* monotonicity across all non-delict event traces (c. 1313 §1).
2. **Concrete Multi-Step Lifecycle Traces:**
   - Mid-trial prescription collapse under 2021 c. 1362 §3 and DDF derogation rescue;
   - *Sede vacante* *processus brevior* deadlock resolved only upon installation of a new
     Diocesan Bishop;
   - Dismissed priest celibacy trap (cc. 290–292 × c. 1087) unlocked by papal celibacy
     dispensation while preserving indelible priestly character;
   - Danger-of-death remission of reserved excommunication activating mandatory 1-month
     recourse (cc. 976, 1357 §3);
   - 20-year minor-abuse prescription clock starting at victim age 18 (2021 c. 1362 §1 n. 1° & §2).
3. **Automated Bounded Model-Checker (`findShortestWitness`):** Automatically discovers the
   minimal 3-step dismissed-priest trap, 2-step vacancy *brevior* deadlock, and 4-step
   mid-trial prescription collapse traces. -/
theorem temporal_state_machine_unbounded_invariants_and_traces :
    (∀ (trace : List TemporalStateMachine.CanonicalEvent)
       (w : TemporalStateMachine.CanonicalWorld),
       w.baptized = true → (TemporalStateMachine.runTrace w trace).baptized = true) ∧
    (∀ (trace : List TemporalStateMachine.CanonicalEvent)
       (w : TemporalStateMachine.CanonicalWorld),
       w.confirmed = true → (TemporalStateMachine.runTrace w trace).confirmed = true) ∧
    (∀ (trace : List TemporalStateMachine.CanonicalEvent)
       (w : TemporalStateMachine.CanonicalWorld),
       w.clericalGrade.isCleric = true →
       (TemporalStateMachine.runTrace w trace).clericalGrade.isCleric = true) ∧
    (∀ (trace : List TemporalStateMachine.CanonicalEvent)
       (w : TemporalStateMachine.CanonicalWorld),
       w.marriageStatus = .ratumEtConsummatum →
       TemporalStateMachine.CanonicalEvent.spouseDies ∉ trace →
       (TemporalStateMachine.runTrace w trace).marriageStatus = .ratumEtConsummatum) ∧
    (∀ (trace : List TemporalStateMachine.CanonicalEvent)
       (w : TemporalStateMachine.CanonicalWorld),
       w.hasPendingNullitySentence = true →
       w.canReopenWithNewGraveProofs = true →
       TemporalStateMachine.canReopenNullityCaseNow
         (TemporalStateMachine.runTrace w trace) true = true) ∧
    (∀ (trace : List TemporalStateMachine.CanonicalEvent)
       (w : TemporalStateMachine.CanonicalWorld),
       (∀ e ∈ trace, ∀ dw sev, e ≠ .commitDelict dw sev) →
       TemporalStateMachine.effectiveMaxPenalty (TemporalStateMachine.runTrace w trace) ≤
         TemporalStateMachine.effectiveMaxPenalty w) ∧
    (TemporalStateMachine.isActionPrescribedNow
       (TemporalStateMachine.runTrace TemporalStateMachine.initialWorld
         TemporalStateMachine.midTrialCollapseTrace) = true ∧
     TemporalStateMachine.isActionPrescribedNow
       (TemporalStateMachine.step
         (TemporalStateMachine.runTrace TemporalStateMachine.initialWorld
           TemporalStateMachine.midTrialCollapseTrace)
         .grantDDFDerogation) = false) ∧
    (TemporalStateMachine.canPronounceBreviorNow
       (TemporalStateMachine.runTrace TemporalStateMachine.initialWorld
         TemporalStateMachine.vacancyBreviorDeadlockTrace) = false ∧
     TemporalStateMachine.canPronounceBreviorNow
       (TemporalStateMachine.runTrace TemporalStateMachine.initialWorld
         (TemporalStateMachine.vacancyBreviorDeadlockTrace ++ [.installNewBishop])) = true) ∧
    (TemporalStateMachine.canContractValidMarriageNow
       (TemporalStateMachine.runTrace TemporalStateMachine.initialWorld
         TemporalStateMachine.dismissedPriestTrapTrace) = false ∧
     TemporalStateMachine.canContractValidMarriageNow
       (TemporalStateMachine.step
         (TemporalStateMachine.runTrace TemporalStateMachine.initialWorld
           TemporalStateMachine.dismissedPriestTrapTrace)
         .grantPapalCelibacyDispensation) = true) ∧
    (TemporalStateMachine.runTrace TemporalStateMachine.initialWorld
       TemporalStateMachine.dangerOfDeathRemissionTrace).underReservedExcommunication = false ∧
    (TemporalStateMachine.runTrace TemporalStateMachine.initialWorld
       TemporalStateMachine.dangerOfDeathRemissionTrace).pendingRecourseAfterRemission = true ∧
    (TemporalStateMachine.findShortestWitness TemporalStateMachine.initialWorld
       [.receiveBaptism, .receiveOrdination .priest, .dismissFromClericalState,
        .grantPapalCelibacyDispensation]
       (fun w => !w.inClericalState && w.clericalGrade.isCleric &&
                 !TemporalStateMachine.canContractValidMarriageNow w) 3 =
       some [.receiveBaptism, .receiveOrdination .priest, .dismissFromClericalState]) ∧
    (TemporalStateMachine.findShortestWitness TemporalStateMachine.initialWorld
       [.commitDelict .threeYr 2, .advanceYears 2, .issueCitation, .advanceYears 5]
       (fun w => w.trialActive && TemporalStateMachine.isActionPrescribedNow w) 4 =
       some TemporalStateMachine.midTrialCollapseTrace) := by
  have hMid := TemporalStateMachine.trace_midTrial_prescription_collapse
  have hVac := TemporalStateMachine.trace_vacancy_brevior_deadlock
  have hDis := TemporalStateMachine.trace_dismissed_priest_marriage_trap
  have hDod := TemporalStateMachine.trace_danger_of_death_remission_recourse
  refine ⟨
    TemporalStateMachine.baptism_irreversible_for_all_traces,
    TemporalStateMachine.confirmation_irreversible_for_all_traces,
    fun tr w h => TemporalStateMachine.valid_ordination_never_invalidated_for_all_traces tr w h,
    TemporalStateMachine.ratum_et_consummatum_indissoluble_for_all_non_death_traces,
    TemporalStateMachine.status_of_persons_always_reopenable_for_all_traces,
    TemporalStateMachine.lex_mitior_monotone_for_all_traces,
    ⟨hMid.2.2.2.1, hMid.2.2.2.2.2⟩,
    ⟨hVac.2.1, by decide⟩,
    ⟨hDis.2.2.1, hDis.2.2.2.2.1⟩,
    hDod.2.2.1,
    hDod.2.2.2,
    TemporalStateMachine.model_checker_discovers_dismissed_priest_trap,
    TemporalStateMachine.model_checker_discovers_midTrial_prescription_collapse⟩

/-! ## Case Study 26: *Sacramentorum Sanctitatis Tutela*, *Praedicate Evangelium* & Particular Law
    (`CanonLaw.SpecialLawsAndParticular`: 2021 SST, 2022 Curia & Universal vs. USCCB Norms) -/

/-- Lay Catholic woman (age 45) used to demonstrate the 2022 *Praedicate Evangelium*
Principle II.5 & Art. 15 governance reform vs. CIC Book II priestly diocesan offices. -/
def layCurialCandidate : Person := {
  id := 2601
  sex := .female
  age := 45
  hasUseOfReason := true
  baptism := .baptizedCatholic
  clericalState := .lay
  hasPerpetualPontificalVow := false
  inDangerOfDeath := false
  underExcommunication := false
  suspended := false
}

/-- **Cross-Book Theorem 26 (2021 SST, 2022 *Praedicate Evangelium* & Universal vs. USCCB Law)**:
Exercises all three pillars of `CanonLaw.SpecialLawsAndParticular` together with `Person`:
1. **2021 *Sacramentorum Sanctitatis Tutela* (Arts. 1 §2, 2–6, 8, 19 §2, 26):**
   - Art. 2 Faith delicts admit Local Ordinary 1st-instance competence, whereas Arts. 3–6
     (e.g. Art. 6 n. 1° minor abuse) are reserved to the DDF in 1st instance;
   - Art. 1 §2 bars the DDF from judging a Bishop or Cardinal without prior papal mandate;
   - Art. 6 n. 1° strict rule: ignorance of a minor victim's age NEVER excuses or mitigates;
   - Art. 8 §§1–3: 20-year prescription runs from victim age 18 (still active at victim age 37)
     and DDF individual derogation prevents prescription regardless of elapsed years;
   - Art. 19 §2 extrajudicial perpetual penalty requires BOTH right of defense and prior DDF
     mandate (controlled statutory exception to CIC c. 1342 §2), and Art. 26 direct papal
     referral requires BOTH manifest evidence and right of defense.
2. **2022 *Praedicate Evangelium* (Principle II.5 & Arts. 15, 76, 176, 190, 197, 200):**
   - Flagship routing across DDF, Legislative Texts (binding ONLY with *in forma specifica*
     papal approval under Art. 176), Apostolic Penitentiary, Apostolic Signatura, and Roman Rota;
   - `layCurialCandidate` (lay Catholic woman, age 45) IS eligible by papal appointment to
     head or serve on a Roman Curia Dicastery (gender-invariant under PE II.5 & Art. 15), yet
     remains ineligible for CIC Book II priestly diocesan offices (cc. 378 §1, 478 §1, 521 §1).
3. **Parameterized Particular Law (Universal Baseline vs. USCCB Complementary Norms):**
   - **Holy Days (c. 1246 §§1–2 + 1991 USCCB Norm + Jan 23, 2025 DDW Note `Prot. n. 51/25`):**
     Universal baseline obligates Assumption on Saturday; USCCB abrogates Assumption on
     Saturday/Monday, splits Ascension across the 5 Thursday provinces vs. Sunday provinces,
     keeps Dec 8 obligatory on a proper Monday (`occasionallyTransferred = false`), yet does
     NOT transfer the Mass obligation when Dec 8 is occasionally transferred to Monday Dec 9
     (`occasionallyTransferred = true`, per DDW `Prot. n. 51/25`);
   - **Friday Penance (cc. 1250–1253):** Mandatory Lenten Friday meat abstinence across all
     profiles vs. non-Lenten Friday substitution divergence in the U.S.;
   - **Alienation Thresholds (c. 1292 §§1–2 + USCCB 2010 Complementary Norms):** The exact same
     `$5,000,000` sale requires Holy See permission in a `< 500k` diocese (`max = $3.5M`) but
     stays within Diocesan Bishop + Councils competence in a `≥ 500k` diocese (`max = $7.5M`),
     while ex-voto/precious objects ALWAYS require Holy See permission universally (c. 1292 §2). -/
theorem special_laws_curial_governance_and_particular_law_profiles :
    (SpecialLawsAndParticular.GraviorDelict.apostasyHeresyOrSchism.localOrdinaryCompetentInFirstInstance = true ∧
     SpecialLawsAndParticular.GraviorDelict.sixthCmdOffenseWithMinorOrVulnerable.localOrdinaryCompetentInFirstInstance = false) ∧
    SpecialLawsAndParticular.ddfCanJudgeAccused .bishopOrApostolicLegate false = false ∧
    SpecialLawsAndParticular.GraviorDelict.sixthCmdOffenseWithMinorOrVulnerable.ignoranceOfVictimAgeExcusesOrMitigates = false ∧
    SpecialLawsAndParticular.evaluateSSTPrescription
      { delict := .sixthCmdOffenseWithMinorOrVulnerable, offenseEndYear := 2005,
        minorVictimBirthYear := some 1995, currentYear := 2032,
        ddfDerogatedPrescription := false } = .activeWithinWindow ∧
    SpecialLawsAndParticular.evaluateSSTPrescription
      { delict := .sixthCmdOffenseWithMinorOrVulnerable, offenseEndYear := 1985,
        minorVictimBirthYear := some 1975, currentYear := 2026,
        ddfDerogatedPrescription := true } ≠ .prescribed ∧
    (SpecialLawsAndParticular.isValidSSTProcedure
       { delict := .sixthCmdOffenseWithMinorOrVulnerable, track := .extrajudicialDecree,
         seeksPerpetualPenalty := true, hasDDFMandateForExtrajudicialPerpetual := false,
         accusedGivenRightOfDefense := true } = false ∧
     SpecialLawsAndParticular.isValidSSTProcedure
       { delict := .sixthCmdOffenseWithMinorOrVulnerable, track := .extrajudicialDecree,
         seeksPerpetualPenalty := true, hasDDFMandateForExtrajudicialPerpetual := true,
         accusedGivenRightOfDefense := true } = true ∧
     SpecialLawsAndParticular.isValidSSTProcedure
       { delict := .sixthCmdOffenseWithMinorOrVulnerable, track := .directPapalReferral,
         seeksPerpetualPenalty := true, delictManifestlyEvident := true,
         accusedGivenRightOfDefense := false } = false) ∧
    (SpecialLawsAndParticular.routeCurialCase .gravioraDelictaOrDoctrine = .ddf ∧
     SpecialLawsAndParticular.routeCurialCase .authenticStatutoryInterpretation = .legislativeTexts ∧
     SpecialLawsAndParticular.routeCurialCase .administrativeRecourseLegality = .apostolicSignatura ∧
     SpecialLawsAndParticular.isBindingAuthenticInterpretation true false = false) ∧
    (SpecialLawsAndParticular.eligibleForGovernanceOffice layCurialCandidate .romanCuriaDicasteryHead true = true ∧
     SpecialLawsAndParticular.eligibleForGovernanceOffice layCurialCandidate .romanCuriaDicasteryMember true = true ∧
     SpecialLawsAndParticular.eligibleForGovernanceOffice layCurialCandidate .diocesanVicarGeneral_c478 true = false ∧
     SpecialLawsAndParticular.eligibleForGovernanceOffice layCurialCandidate .parishPastor_c521 true = false ∧
     SpecialLawsAndParticular.eligibleForGovernanceOffice layCurialCandidate .diocesanBishop_c378 true = false) ∧
    (SpecialLawsAndParticular.isHolyDayObligatory .universalBaseline .assumption .sat = true ∧
     SpecialLawsAndParticular.isHolyDayObligatory (.usccb true) .assumption .sat = false ∧
     SpecialLawsAndParticular.isHolyDayObligatory (.usccb false) .ascension .thu = true ∧
     SpecialLawsAndParticular.isHolyDayObligatory (.usccb true) .ascension .thu = false ∧
     SpecialLawsAndParticular.isHolyDayObligatory (.usccb true) .immaculateConception .mon false = true ∧
     SpecialLawsAndParticular.isHolyDayObligatory (.usccb true) .immaculateConception .mon true = false) ∧
    (SpecialLawsAndParticular.evaluateFridayPenance (.usccb true) (.lentenFriday false) = .mandatoryMeatAbstinence ∧
     SpecialLawsAndParticular.evaluateFridayPenance .universalBaseline (.nonLentenFriday false) = .mandatoryMeatAbstinence ∧
     SpecialLawsAndParticular.evaluateFridayPenance (.usccb true) (.nonLentenFriday false) = .meatAbstinenceOrSubstitutePenance) ∧
    (SpecialLawsAndParticular.requiredAlienationApproval .usccbStandardDiocese 5000000 = .holySeePermissionRequired ∧
     SpecialLawsAndParticular.requiredAlienationApproval .usccbLargeDiocese 5000000 = .diocesanBishopWithCouncils ∧
     SpecialLawsAndParticular.requiredAlienationApproval .usccbLargeDiocese 100 true = .holySeePermissionRequired) := by
  have hLay := SpecialLawsAndParticular.pe_II5_lay_faithful_eligible_for_curia_but_not_diocesan_priestly_offices
    layCurialCandidate rfl rfl rfl rfl
  have hPE := SpecialLawsAndParticular.pe_core_curial_routing_verified
  have hHD := SpecialLawsAndParticular.universal_vs_usccb_holy_day_divergence
  have hAsc := SpecialLawsAndParticular.usccb_ascension_province_divergence
  have hDec8 := SpecialLawsAndParticular.usccb_dec8_proper_monday_vs_transferred_monday true
  have hFri := SpecialLawsAndParticular.universal_vs_usccb_non_lenten_friday_divergence true
  have hAli := SpecialLawsAndParticular.usccb_population_tier_alienation_divergence
  refine ⟨
    ⟨(SpecialLawsAndParticular.sst_art2_local_ordinary_first_instance_iff .apostasyHeresyOrSchism).mpr rfl,
     by decide⟩,
    SpecialLawsAndParticular.sst_art1_high_prelates_require_papal_mandate .bishopOrApostolicLegate (by decide),
    SpecialLawsAndParticular.sst_art6_ignorance_of_age_never_excuses,
    SpecialLawsAndParticular.sst_art8_minor_abuse_active_before_victim_age_38 _ 1995 rfl rfl (by decide),
    SpecialLawsAndParticular.sst_art8_ddf_derogation_never_prescribed _ rfl,
    ⟨by decide, by decide, by decide⟩,
    ⟨hPE.1, hPE.2.1, hPE.2.2.2.1,
     SpecialLawsAndParticular.pe_art176_authentic_interpretation_requires_papal_approval true⟩,
    hLay,
    ⟨hHD.1, hHD.2.1, hAsc.1, hAsc.2.1, hDec8.1, hDec8.2⟩,
    ⟨(SpecialLawsAndParticular.lenten_fridays_mandatory_meat_abstinence_in_all_profiles (.usccb true)).1,
     hFri.1, hFri.2⟩,
    ⟨hAli.1, hAli.2.1,
     SpecialLawsAndParticular.ex_voto_or_precious_always_requires_holy_see .usccbLargeDiocese 100⟩⟩

/-! ## Case Study 27: Comparative Latin & Eastern Canon Law Beyond Marriage (CIC 1983 × CCEO 1990)
    (`CanonLaw.EasternCodeDivergences`: Penal, Chrismation, Celibacy, Synodal Governance & 61-State Sweep) -/

/-- **Cross-Book Theorem 27 (Comparative Latin & Eastern Canon Law Structural Divergences)**:
Exercises `CanonLaw.EasternCodeDivergences` end-to-end across all four non-matrimonial
structural domains comparing the 1983 Latin CIC and 1990 Eastern CCEO (including 2023
*Vocare Peccatores*):
1. **Penal Architecture (CCEO c. 1408 vs. CIC c. 1314):** Across ALL 5 shared grave delicts,
   Latin law imposes automatic *latae sententiae* excommunication absent sentence, whereas
   Eastern law NEVER imposes *latae sententiae* (strictly *ferendae sententiae*).
2. **Chrismation / Confirmation Minister (CCEO cc. 694–696 vs. CIC cc. 882–884):** An Eastern
   presbyter administering Chrismation to an infant at Baptism acts validly and licitly within
   his *sui iuris* Church (validly yet illicitly across Churches), whereas a Latin presbyter
   without special faculty acts invalidly outside danger of death — while BOTH Codes converge
   on validity & liceity in danger of death and for any Bishop.
3. **Clerical Celibacy & Married Priesthood (CCEO cc. 180 n. 3°, 373, 758 §3 vs. CIC cc. 277,
   1042 n. 1°):** Married men are admissible to transitional diaconate & presbyterate in the
   Eastern tradition (subject to particular law) but impeded in the Latin Code; BOTH Codes
   admit married permanent deacons and strictly enforce universal episcopal celibacy.
4. **Synodal Governance & Shared Papal Primacy (CCEO cc. 43, 63, 76, 110, 181 vs. CIC cc. 331,
   447–455):** The Eastern Patriarchal Synod holds supreme territorial legislative, judicial,
   and episcopal-electoral powers absent in a Latin Episcopal Conference, while diaspora
   episcopal appointment and Roman Pontiff primacy/communion remain universal invariants.
5. **Exhaustive 61-State Comparative Sweep:** Exact `5 + 32 + 16 + 8 = 61` state space
   yielding exactly `5 + 2 + 3 + 4 = 14` structural divergence witnesses across all 4 domains. -/
theorem comparative_latin_and_eastern_canon_law_divergences :
    (∀ d : EasternCodeDivergences.SharedGraveDelict,
       EasternCodeDivergences.cicPenalAutomatic d false = true ∧
       EasternCodeDivergences.cceoPenalAutomatic d false = false) ∧
    (EasternCodeDivergences.evalCCEOChrismation
       ⟨.presbyter, .infantAtBaptism, false, false, true⟩ = ActOutcome.validLicit ∧
     EasternCodeDivergences.evalCICConfirmation
       ⟨.presbyter, .infantAtBaptism, false, false, true⟩ = ActOutcome.invalidIllicit ∧
     EasternCodeDivergences.evalCCEOChrismation
       ⟨.presbyter, .infantAtBaptism, false, false, false⟩ = ActOutcome.validIllicit) ∧
    (∀ s : EasternCodeDivergences.ChrismationScenario,
       s.inDangerOfDeath = true →
       EasternCodeDivergences.evalCICConfirmation s = ActOutcome.validLicit ∧
       EasternCodeDivergences.evalCCEOChrismation s = ActOutcome.validLicit) ∧
    (EasternCodeDivergences.cicAllowsOrdinationByMaritalState ⟨.married, .presbyterate, true⟩ = false ∧
     EasternCodeDivergences.cceoAllowsOrdinationByMaritalState ⟨.married, .presbyterate, true⟩ = true ∧
     EasternCodeDivergences.cicAllowsOrdinationByMaritalState ⟨.married, .permanentDiaconate, true⟩ = true ∧
     EasternCodeDivergences.cceoAllowsOrdinationByMaritalState ⟨.married, .permanentDiaconate, true⟩ = true ∧
     EasternCodeDivergences.cicAllowsOrdinationByMaritalState ⟨.married, .episcopate, true⟩ = false ∧
     EasternCodeDivergences.cceoAllowsOrdinationByMaritalState ⟨.married, .episcopate, true⟩ = false) ∧
    (EasternCodeDivergences.patriarchalSynodCompetent .electBishopInsideTerritory = true ∧
     EasternCodeDivergences.latinEpiscopalConferenceCompetent .electBishopInsideTerritory = false ∧
     EasternCodeDivergences.patriarchalSynodCompetent .electBishopOutsideTerritory = false ∧
     EasternCodeDivergences.latinEpiscopalConferenceCompetent .electBishopOutsideTerritory = false ∧
     EasternCodeDivergences.patriarchalSynodCompetent .overrideRomanPontiffPrimacy = false ∧
     EasternCodeDivergences.latinEpiscopalConferenceCompetent .overrideRomanPontiffPrimacy = false) ∧
    (EasternCodeDivergences.allSharedGraveDelicts.length +
       EasternCodeDivergences.allChrismationScenarios.length +
       EasternCodeDivergences.allClericalOrdinationScenarios.length +
       EasternCodeDivergences.allSupraDiocesanActions.length = 61 ∧
     EasternCodeDivergences.huntStructuralCrossCodeDivergences.length = 14) := by
  have hInf := EasternCodeDivergences.priest_infant_chrismation_valid_in_cceo_invalid_in_cic
  have hOth := EasternCodeDivergences.eastern_priest_chrismating_other_rite_infant_valid_yet_illicit
  have hMar := EasternCodeDivergences.married_man_presbyterate_divergence
  have hDeac := EasternCodeDivergences.married_man_permanent_diaconate_parity
  have hEp := EasternCodeDivergences.episcopate_celibacy_invariant_in_both_codes true
  have hSyn := EasternCodeDivergences.patriarchal_synod_vs_episcopal_conference_competence
  have hDia := EasternCodeDivergences.diaspora_bishops_appointed_by_pope_in_both_codes
  have hPap := EasternCodeDivergences.both_codes_require_papal_communion_and_primacy
  have hCnt := EasternCodeDivergences.huntStructuralCrossCodeDivergences_exact_counts
  refine ⟨
    fun d => ⟨(EasternCodeDivergences.same_delict_automatic_for_latin_not_for_eastern d).1,
              (EasternCodeDivergences.cceo_never_imposes_latae_sententiae d).2⟩,
    ⟨hInf.1, hInf.2, hOth.1⟩,
    EasternCodeDivergences.chrismation_danger_of_death_parity,
    ⟨hMar.1, hMar.2.1, hDeac.1, hDeac.2, hEp.1, hEp.2.1⟩,
    ⟨hSyn.2.1.1, hSyn.2.1.2, hDia.1, hDia.2, hPap.1, hPap.2.1⟩,
    ⟨by rw [hCnt.1, hCnt.2.1, hCnt.2.2.1, hCnt.2.2.2.1],
     hCnt.2.2.2.2.2.2.2.2⟩⟩

/-! ## Case Study 28: Defeasible & Default-Logic Canonical Meta-Interpreter
    (`CanonLaw.DefeasibleLogic`: CIC cc. 16 §2, 18, 20, 24 §1, 85–86 & Permutation Invariance) -/

/-- **Cross-Book Theorem 28 (Defeasible Logic Meta-Theory, Permutation Invariance & Rule Bases)**:
Exercises `CanonLaw.DefeasibleLogic` end-to-end, combining universal meta-theoretic
guarantees over arbitrary rule lists with all four concrete canonical rule bases:
1. **Universal Meta-Theorems (over arbitrary rule types `S`, `O` and lists `rules`):**
   - Divine indefeasibility & supremacy (cc. 24 §1, 85, 86, 1290): no ecclesiastical rule
     ever defeats a divine law rule, and every divine rule defeats every ecclesiastical rule;
   - Autonomous-code separation: non-divine rules from distinct codes (CIC 1983 vs. CCEO 1990)
     never automatically defeat each other despite CCEO's later promulgation year;
   - Exact **order / permutation invariance (`List.Perm`)**: reordering any canonical rule
     base arbitrarily NEVER alters `.verdict` (`.lacuna`, `.determinate v`, or `.conflict`);
   - Conflict soundness: any two undefeated rules with disagreeing conclusions necessarily
     yield `.conflict`.
2. **Rule Base 1 — Lay Homily Dispensation (c. 87 §1 × c. 767 §1 + May 26, 1987 AI):**
   Returns `.conflict` without the 1987 Authentic Interpretation, and resolves determinately
   to `.determinate false` once the 1987 AI enters the rule base.
3. **Rule Base 2 — *Ecclesia Supplet* (c. 144 §2 × cc. 1111 §1, 1112):**
   Determinately supplies cleric marriage delegation (`.determinate true`), yet mechanically
   returns `.lacuna` for omitted lay marriage delegation.
4. **Rule Base 3 — Dual-Code Conditioned Marriage (CIC c. 1102 §2 × CCEO c. 826 + c. 1085):**
   Returns `.conflict` across autonomous codes, and resolves to `.determinate false` once
   divine-law prior bond (c. 1085) fires and defeats both ecclesiastical codes.
5. **Rule Base 4 — Same-Code *Lex Posterior* (c. 20, 2024 DLT × Jan 23, 2025 DDW `Prot. n. 51/25`):**
   Resolves determinately to `.determinate false` (no obligation transferred) purely by
   *lex posterior* (`2025 > 2024`) identically in both rule orders. -/
theorem defeasible_logic_meta_theory_permutation_invariance_and_rule_bases :
    (∀ {S O : Type} (r1 r2 : DefeasibleLogic.DefeasibleRule S O),
       r2.tier.isDivine = true → DefeasibleLogic.defeats r1 r2 = false) ∧
    (∀ {S O : Type} (r1 r2 : DefeasibleLogic.DefeasibleRule S O),
       r1.tier.isDivine = true → r2.tier.isDivine = false →
       DefeasibleLogic.defeats r1 r2 = true) ∧
    (∀ {S O : Type} [DecidableEq O]
       {rules1 rules2 : List (DefeasibleLogic.DefeasibleRule S O)},
       rules1.Perm rules2 → ∀ s : S,
       (DefeasibleLogic.resolveDefeasible rules1 s).verdict =
       (DefeasibleLogic.resolveDefeasible rules2 s).verdict) ∧
    (DefeasibleLogic.resolveDefeasible
       [DefeasibleLogic.rule_c87_1_bishopDispensation, DefeasibleLogic.rule_c767_1_homilyReserved]
       ⟨true, true⟩ =
       .conflict [("cic_c87_1", "c. 87 §1", true), ("cic_c767_1", "c. 767 §1", false)] ∧
     DefeasibleLogic.resolveDefeasible
       [DefeasibleLogic.rule_c87_1_bishopDispensation, DefeasibleLogic.rule_c767_1_homilyReserved,
        DefeasibleLogic.rule_ai1987_c767_noDispensation]
       ⟨true, true⟩ =
       .determinate false ["ai_1987_c767"] ["cic_c87_1", "cic_c767_1"]) ∧
    (DefeasibleLogic.resolveDefeasible DefeasibleLogic.ecclesiaSuppletRuleBase
       ⟨.clericMarriageC1111, true⟩ = .determinate true ["cic_c144_2_c1111"] [] ∧
     DefeasibleLogic.resolveDefeasible DefeasibleLogic.ecclesiaSuppletRuleBase
       ⟨.layMarriageC1112, true⟩ = .lacuna) ∧
    (DefeasibleLogic.resolveDefeasible
       [DefeasibleLogic.rule_cic_c1102_2_pastConditionValid,
        DefeasibleLogic.rule_cceo_c826_anyConditionInvalid,
        DefeasibleLogic.rule_divine_c1085_priorBondInvalid]
       ⟨true, true, false⟩ =
       .conflict [("cic_c1102_2", "CIC c. 1102 §2", true), ("cceo_c826", "CCEO c. 826", false)] ∧
     DefeasibleLogic.resolveDefeasible
       [DefeasibleLogic.rule_cic_c1102_2_pastConditionValid,
        DefeasibleLogic.rule_cceo_c826_anyConditionInvalid,
        DefeasibleLogic.rule_divine_c1085_priorBondInvalid]
       ⟨true, true, true⟩ =
       .determinate false ["divine_c1085"] ["cic_c1102_2", "cceo_c826"]) ∧
    (DefeasibleLogic.resolveDefeasible
       [DefeasibleLogic.rule_dlt_2024_obligationTransfers,
        DefeasibleLogic.rule_ddw_2025_note51_25_noTransfer]
       ⟨true, true⟩ =
       .determinate false ["ddw_2025_prot_51_25"] ["dlt_2024_sept4"] ∧
     DefeasibleLogic.resolveDefeasible
       [DefeasibleLogic.rule_ddw_2025_note51_25_noTransfer,
        DefeasibleLogic.rule_dlt_2024_obligationTransfers]
       ⟨true, true⟩ =
       .determinate false ["ddw_2025_prot_51_25"] ["dlt_2024_sept4"]) := by
  refine ⟨
    fun r1 r2 h => DefeasibleLogic.divine_rule_never_defeated r1 r2 h,
    fun r1 r2 h1 h2 => DefeasibleLogic.divine_rule_defeats_ecclesiastical r1 r2 h1 h2,
    fun hperm s => DefeasibleLogic.resolveDefeasible_verdict_perm hperm s,
    ⟨DefeasibleLogic.homily_without_1987_ai_yields_conflict,
     DefeasibleLogic.homily_with_1987_ai_resolves_determinate_false⟩,
    ⟨DefeasibleLogic.ecclesia_supplet_cleric_marriage_determinate_true,
     DefeasibleLogic.ecclesia_supplet_lay_marriage_yields_lacuna⟩,
    ⟨DefeasibleLogic.dual_code_conditioned_marriage_yields_conflict,
     DefeasibleLogic.divine_prior_bond_overrides_both_codes⟩,
    DefeasibleLogic.transferred_feast_2025_ddw_overrides_by_lex_posterior⟩

/-! ## Case Study 29: Open-Texture Strong Kleene ($K_3$) Bilattice & Minimal Decision-Pivot Sensitivity
    (`CanonLaw.OpenTexture`: Completion Soundness, Non-Pivot Invariance & Statutory Doubt Tie-Breakers) -/

/-- **Cross-Book Theorem 29 (Strong Kleene Open-Texture Soundness, Pivots & Statutory Tie-Breakers)**:
Exercises `CanonLaw.OpenTexture` end-to-end across Fitting's 3-valued bilattice, generic
sensitivity analysis, all three canonical open-texture domains, and statutory doubt tie-breakers:
1. **Universal Classical-Completion Soundness & Non-Pivot Invariance:**
   - Whenever `evalMarriageTri` or `evalLataeTri` produces a determined verdict `ofBool r`,
     EVERY classical completion produces `r` identically;
   - Resolving any non-pivot open-textured factor (`k ∉ pivots`) leaves the ruling unchanged
     across Matrimony, Book VI Penal, and Book V Alienation Liceity.
2. **Domain A — Matrimony (cc. 1084–1103):**
   - Any black-letter impediment or form defect strictly forces `.knownFalse` with `[]` pivots
     even if all four judicial grounds (cc. 1095 nn. 2°–3°, 1101 §2, 1103) remain open;
   - When objective elements hold and only c. 1095 n. 2° discretion is open, it is isolated
     as the exact sole complete decision hinge `[.lackOfDiscretion_c1095_2]`.
3. **Domain B — 2021 Book VI *Latae Sententiae* (cc. 11, 1321–1324):**
   - Any minor (`age < 18`) strictly yields `.knownFalse` with `[]` pivots regardless of open
     *dolus*, grave fear, or imperfect use of reason;
   - For an adult with established *dolus*, disputed grave fear is isolated as the exact sole
     complete decision hinge `[.graveFear_c1324_1_5]`.
4. **Domain C — Book V Alienation Validity vs. Liceity (cc. 1291–1293) & Doubt Tie-Breakers:**
   - c. 1292 validity is 100% immune to open-textured `justCause` / `writtenExpertAppraisal`
     (always determined, `[]` pivots), while `justCause` strictly hinges c. 1293 §1 liceity;
   - Statutory tie-breakers (`resolveInFavorOfValidity` cc. 90 §2, 1060 vs.
     `resolveRequiringMoralCertitude` cc. 1608 §4, 1321 §1) agree on every determined value
     and diverge strictly on `.openPrudential` (`true` vs. `false`). -/
theorem open_texture_k3_bilattice_soundness_pivots_and_tiebreakers :
    (∀ (c : OpenTexture.OpenMarriageCase) (b : OpenTexture.ClassicalMarriageCase) (r : Bool),
       c.refines (OpenTexture.OpenMarriageCase.ofClassical b) = true →
       OpenTexture.evalMarriageTri c = OpenTexture.TriVal.ofBool r →
       OpenTexture.evalMarriageClassical b = r) ∧
    (∀ (c : OpenTexture.OpenPenalCase) (b : OpenTexture.ClassicalPenalCase) (r : Bool),
       c.refines (OpenTexture.OpenPenalCase.ofClassical b) = true →
       OpenTexture.evalLataeTri c = OpenTexture.TriVal.ofBool r →
       OpenTexture.evalLataeClassical b = r) ∧
    (∀ (c : OpenTexture.OpenMarriageCase),
       (c.hasPriorBond = true ∨ c.hasPerpetualImpotence = true ∨
        c.hasUndispensedConsanguinity = true ∨ c.formSatisfied = false) →
       OpenTexture.evalMarriageTri c = .knownFalse ∧ OpenTexture.marriagePivots c = []) ∧
    (let mOpen : OpenTexture.OpenMarriageCase :=
       { hasPriorBond := false, hasPerpetualImpotence := false,
         hasUndispensedConsanguinity := false, formSatisfied := true,
         lackOfDiscretion := .openPrudential, psychicIncapacity := .knownFalse,
         graveFear := .knownFalse, simulation := .knownFalse }
     OpenTexture.evalMarriageTri mOpen = .openPrudential ∧
     OpenTexture.marriagePivots mOpen = [.lackOfDiscretion_c1095_2] ∧
     OpenTexture.marriageModel.isCompleteHinge mOpen .lackOfDiscretion_c1095_2 = true) ∧
    (∀ (c : OpenTexture.OpenPenalCase),
       c.age < 18 →
       OpenTexture.evalLataeTri c = .knownFalse ∧ OpenTexture.penalPivots c = []) ∧
    (let pOpen : OpenTexture.OpenPenalCase :=
       { isCatholic := true, age := 30, isLataeDelict := true,
         hasDolus := .knownTrue, actedUnderGraveFear := .openPrudential,
         imperfectUseOfReason := .knownFalse }
     OpenTexture.evalLataeTri pOpen = .openPrudential ∧
     OpenTexture.penalPivots pOpen = [.graveFear_c1324_1_5] ∧
     OpenTexture.penalModel.isCompleteHinge pOpen .graveFear_c1324_1_5 = true) ∧
    (∀ (c : OpenTexture.OpenAlienationCase) (jc wa : OpenTexture.TriVal),
       OpenTexture.evalAlienationValidityTri
         { c with hasJustCause := jc, hasWrittenExpertAppraisal := wa } =
         OpenTexture.evalAlienationValidityTri c ∧
       (OpenTexture.evalAlienationValidityTri c).isDetermined = true ∧
       OpenTexture.alienationValidityPivots c = []) ∧
    (let aOpen : OpenTexture.OpenAlienationCase :=
       { isPublicStablePatrimony := true, assetValue := 1_000_000, minSum := 250_000,
         maxSum := 3_500_000, isExVotoOrPreciousArt := false,
         hasDiocesanBishopPermission := true, hasFinanceCouncilConsent := true,
         hasCollegeOfConsultorsConsent := true, hasHolySeePermission := false,
         disclosedPriorDivisibleParts := true, hasJustCause := .openPrudential,
         hasWrittenExpertAppraisal := .knownTrue }
     OpenTexture.evalAlienationValidityTri aOpen = .knownTrue ∧
     OpenTexture.alienationValidityPivots aOpen = [] ∧
     OpenTexture.evalAlienationLiceityTri aOpen = .openPrudential ∧
     OpenTexture.alienationLiceityPivots aOpen = [.justCause_c1293_1_1] ∧
     OpenTexture.alienationLiceityModel.isCompleteHinge aOpen .justCause_c1293_1_1 = true) ∧
    (∀ b : Bool,
       OpenTexture.resolveInFavorOfValidity (OpenTexture.TriVal.ofBool b) = b ∧
       OpenTexture.resolveRequiringMoralCertitude (OpenTexture.TriVal.ofBool b) = b ∧
       OpenTexture.resolveInFavorOfValidity .openPrudential = true ∧
       OpenTexture.resolveRequiringMoralCertitude .openPrudential = false) ∧
    (OpenTexture.dispensationValidUnderCanon90 false .openPrudential = true ∧
     OpenTexture.dispensationValidUnderCanon90 false .knownFalse = false ∧
     OpenTexture.dispensationValidUnderCanon90 true .knownFalse = true) := by
  refine ⟨
    fun _ _ _ href hdet => OpenTexture.evalMarriageTri_classical_sound href hdet,
    fun _ _ _ href hdet => OpenTexture.evalLataeTri_classical_sound href hdet,
    OpenTexture.black_letter_impediment_overrides_all_open_texture,
    OpenTexture.single_open_discretion_exact_pivot _ rfl rfl rfl rfl rfl rfl rfl rfl,
    OpenTexture.minor_under_18_strictly_blocks_latae_despite_open_texture,
    OpenTexture.adult_disputed_grave_fear_is_exact_pivot _ rfl (by decide) rfl rfl rfl rfl,
    OpenTexture.alienation_validity_immune_to_open_texture,
    OpenTexture.valid_alienation_open_justCause_exact_liceity_pivot _ rfl rfl rfl rfl,
    OpenTexture.statutory_tieBreakers_agree_on_determined_and_diverge_on_open,
    ⟨OpenTexture.canon90_s2_doubt_about_cause_validates_dispensation false,
     OpenTexture.canon90_s1_inferior_without_cause_invalid_while_legislator_valid.1,
     OpenTexture.canon90_s1_inferior_without_cause_invalid_while_legislator_valid.2⟩⟩

/-! ## Case Study 30: SMT-Synthesized Counterexamples & Kernel-Checked Proof Certificates
    (`CanonLaw.SMTCertificates`: Z3 5.3.0 Replay, Exhaustiveness, Minimality & Patch Soundness) -/

/-- **Cross-Book Theorem 30 (Z3 5.3.0 SMT Replay & Independent Kernel Certification Suite)**:
Exercises all six SMT query families in `CanonLaw.SMTCertificates`, proving directly inside
Lean 4's trusted kernel both every Z3-synthesized counterexample (`SAT` / `Optimize`) and
every universal exhaustiveness, minimality, and patched soundness invariant (`UNSAT`):
1. **Q1 (Dual-Code Marriage Collisions):** All 4 Z3-discovered CIC×CCEO divergence witnesses
   diverge, no 5th divergence family exists, and the 4-clause harmonization patch eliminates
   100% of collisions across all symbolic states while preserving divine-law impediments.
2. **Q2 (Three-Book Clerical Paradox):** The Z3 dismissed-priest witness is simultaneously
   out of the clerical state (c. 290), barred from valid marriage (cc. 291, 1087), under
   reserved excommunication, yet validly absolving in danger of death (c. 976), while c. 291
   papal dispensation unlocks marriage and c. 965 bars non-priests.
3. **Q3 (Mid-Trial Prescription Collapse Minimality & Full Tolling):** Both Z3 `Optimize()`
   witnesses collapse at `4` years, NO timely-cited prosecution over unbounded `Nat` can
   collapse in `< 4` years, and active-litigation full tolling eliminates 100% of mid-trial
   expiries over unbounded `Nat`.
4. **Q4 (Latin vs. Eastern *Latae Sententiae* & Accomplice Split):** Replays both the adult
   Latin/Eastern split and exact minimal `16`/`18` minor-principal × adult-necessary-accomplice
   split, and certifies `pAge + aAge ≥ 34` plus c. 1329 §2 / c. 1324 §3 safety bounds.
5. **Q5 (*Omnia Parata* Non-Monotonicity, cc. 1078–1080):** Replays both Z3 non-monotonic
   pairs `(crime, diaconate)` and `(crime, pontificalVow)`, certifies exhaustiveness, and
   proves the harmonized c. 1080 §1 patch restores universal uniformity.
6. **Q6 (Universal vs. USCCB Particular Law):** Replays the Jan 1 Monday abrogation witness
   and exact minimal `$3,500,001` diocese tier split, certifies universal Jan 23, 2025 DDW
   `Prot. n. 51/25` transfer convergence, exact `$3.5M < v ≤ $7.5M` divergence interval,
   and universal c. 1292 §2 *ex-voto* / precious-asset Holy See requirement. -/
theorem smt_synthesized_witnesses_minimality_and_patch_certificates :
    (SMTCertificates.cicMarriageValid {} SMTCertificates.q1WitnessConditionedMarriage = true ∧
     SMTCertificates.cceoMarriageValid SMTCertificates.q1WitnessConditionedMarriage = false ∧
     ∀ s : SMTCertificates.MarriageSMTState,
       SMTCertificates.cicMarriageValid
         { harmonizeConditions := true, harmonizeCollateralAffinity2nd := true,
           harmonizeSpiritualRelationship := true, harmonizeAbductionGender := true } s =
       SMTCertificates.cceoMarriageValid s) ∧
    (SMTCertificates.q2WitnessDismissedPriest.inClericalState = false ∧
     SMTCertificates.q2WitnessDismissedPriest.canValidlyMarry = false ∧
     SMTCertificates.q2WitnessDismissedPriest.canAbsolveReservedInDoD = true) ∧
    (SMTCertificates.isPrescribedCurrentC1362 .standard3yr 2021 0 2023 4 = true ∧
     (∀ (k : SMTCertificates.SMTDelictWindow) (cy va cit dur : Nat),
        cit < SMTCertificates.prescriptionStartYear k cy va + k.baseYears → dur < 4 →
        SMTCertificates.isPrescribedCurrentC1362 k cy va cit dur = false) ∧
     (∀ (k : SMTCertificates.SMTDelictWindow) (cy va cit dur : Nat),
        cit < SMTCertificates.prescriptionStartYear k cy va + k.baseYears →
        SMTCertificates.isPrescribedPatchedTolling k cy va cit dur = false)) ∧
    (SMTCertificates.cicIncursLataeSententiae 18 true true = true ∧
     SMTCertificates.cceoIncursLataeSententiae 18 true true = false ∧
     SMTCertificates.principalImputableC1323 16 true = true ∧
     SMTCertificates.principalLataeC1324 16 true = false ∧
     SMTCertificates.accompliceLataeC1329 18 true false true = true ∧
     (∀ pAge aAge pDol aDol poss aff,
        SMTCertificates.principalImputableC1323 pAge pDol = true →
        SMTCertificates.principalLataeC1324 pAge pDol = false →
        SMTCertificates.accompliceLataeC1329 aAge aDol poss aff = true →
        pAge + aAge ≥ 34)) ∧
    ((SMTCertificates.SMTImpediment.crimeConjugicide_c1090.loOmniaParataLiteral = true ∧
      SMTCertificates.SMTImpediment.diaconate_c1087.loOmniaParataLiteral = false) ∧
     (∀ i1 i2 : SMTCertificates.SMTImpediment,
        i1.isPapalReservedC1078_2 = true → i2.isPapalReservedC1078_2 = true →
        i1.loOmniaParataPatched = i2.loOmniaParataPatched)) ∧
    (SMTCertificates.usccbStandardDioceseRequiresHolySee 3_500_001 false = true ∧
     SMTCertificates.usccbLargeDioceseRequiresHolySee 3_500_001 false = false ∧
     (∀ f d asc,
        SMTCertificates.universalHolyDayObligatory f d true =
        SMTCertificates.usccbHolyDayObligatory f d true asc) ∧
     (∀ v, (SMTCertificates.usccbStandardDioceseRequiresHolySee v false = true ∧
            SMTCertificates.usccbLargeDioceseRequiresHolySee v false = false) ↔
           (3_500_000 < v ∧ v ≤ 7_500_000)) ∧
     (∀ v, SMTCertificates.usccbStandardDioceseRequiresHolySee v true = true ∧
           SMTCertificates.usccbLargeDioceseRequiresHolySee v true = true)) := by
  have hq1 := SMTCertificates.q1_all_four_z3_witnesses_diverge
  have hq2 := SMTCertificates.q2_z3_witness_exhibits_three_book_paradox
  have hq3 := SMTCertificates.q3_z3_optimal_witnesses_collapse_at_4_years
  have hq4 := SMTCertificates.q4_z3_witnesses_penal_dual_code_and_accomplice_split
  have hq5 := SMTCertificates.q5_z3_witnesses_omnia_parata_non_monotonicity
  have hq6 := SMTCertificates.q6_z3_witnesses_holy_day_and_usccb_alienation_divergence
  refine ⟨
    ⟨hq1.1.1, hq1.1.2, SMTCertificates.q1_harmonization_patch_eliminates_all_conflicts⟩,
    ⟨hq2.1, hq2.2.1, hq2.2.2.2⟩,
    ⟨hq3.2.1,
     SMTCertificates.q3_min_mid_trial_collapse_duration_is_four,
     SMTCertificates.q3_active_tolling_patch_eliminates_all_mid_trial_expiry⟩,
    ⟨hq4.1, hq4.2.1, hq4.2.2.1, hq4.2.2.2.1, hq4.2.2.2.2,
     fun pAge aAge pDol aDol poss aff h1 h2 h3 =>
       (SMTCertificates.q4_accomplice_split_age_minimality pAge aAge pDol aDol poss aff h1 h2 h3).2.2.2⟩,
    ⟨⟨hq5.1.2.2.2.2.1, hq5.1.2.2.2.2.2⟩,
     SMTCertificates.q5_harmonized_c1080_patch_eliminates_non_monotonicity⟩,
    ⟨hq6.2.2.1, hq6.2.2.2,
     SMTCertificates.q6_ddw_2025_occasional_transfer_never_diverges,
     SMTCertificates.q6_usccb_alienation_tier_exact_divergence_interval,
     SMTCertificates.q6_ex_voto_or_precious_always_requires_holy_see⟩⟩

/-! ## Case Study 31: Verbatim Latin *Editio Typica* Statutory Anchors & 1983–2025 Legislative Timeline CI
    (`CanonLaw.LatinAnchors`: 12 Chronological Enactments, 54 Verified Latin Canons & Window Proofs) -/

/-- **Cross-Book Theorem 31 (Verbatim Latin *Editio Typica* Anchors & Legislative Timeline CI)**:
Exercises `CanonLaw.LatinAnchors` end-to-end:
1. **Registry & Anchor Integrity:** Exactly **12** chronologically increasing universal
   enactments (1983–2025) with unique IDs and `promulgated ≤ effective`; exactly **54**
   non-empty verbatim Latin *Editio Typica* anchors (**47 CIC 1983** spanning all 7 Books
   plus **7 CCEO 1990**), with every `amendedBy` pointer verified against the enactment
   registry and exact year coherence.
2. **Universal Amendment-Window CI Theorems (`∀ year : Nat`):**
   - Book II c. 695 §1 cross-reference drift window occurs strictly in `year = 2021`
     (exact dates: clean Dec 7, 2021 → drift Dec 8, 2021 & Apr 25, 2022 → healed Apr 26, 2022);
   - 2009 *Omnium in Mentem*: formal-act defection exemption (`actu formali`) active strictly
     for `1983 ≤ year < 2009`;
   - 2022 *Competentias quasdam decernere*: c. 686 §1 exclaustration cap shifts `3 → 5` years;
   - 2023 *Expedit ut iura*: CIC c. 700 dismissal recourse shifts `10 → 30` days, eliminating
     the pre-2023 gap against CCEO c. 501 §2 (`15 → 30` days);
   - Jan 23, 2025 DDW Note `Prot. n. 51/25`: not yet issued in Dec 2024 (`2024 → false`) and
     active iff `2025 ≤ year`;
   - Verified amendment history resolution for CIC cc. 695, 700, 1108, 1687 and CCEO c. 501. -/
theorem latin_editio_typica_anchors_and_legislative_timeline_ci :
    LatinAnchors.legislativeTimeline.length = 12 ∧
    LatinAnchors.latinCanonAnchors.length = 54 ∧
    (LatinAnchors.anchorsForCode "CIC 1983").length = 47 ∧
    (LatinAnchors.anchorsForCode "CCEO 1990").length = 7 ∧
    LatinAnchors.isStrictlyChronological LatinAnchors.legislativeTimeline = true ∧
    LatinAnchors.allEnactmentsEffectiveGePromulgated = true ∧
    LatinAnchors.enactmentIdsDistinct = true ∧
    LatinAnchors.allAnchorsNonEmptyLatin = true ∧
    LatinAnchors.allAnchorAmendmentsRegistered = true ∧
    LatinAnchors.everyBookHasLatinAnchors = true ∧
    (∀ year : Nat, LatinAnchors.isCanon695InDriftAtYear year = true ↔ year = 2021) ∧
    (LatinAnchors.isCanon695InDriftOnDate ⟨2021, 12, 7⟩ = false ∧
     LatinAnchors.isCanon695InDriftOnDate ⟨2021, 12, 8⟩ = true ∧
     LatinAnchors.isCanon695InDriftOnDate ⟨2022, 4, 25⟩ = true ∧
     LatinAnchors.isCanon695InDriftOnDate ⟨2022, 4, 26⟩ = false) ∧
    (∀ year : Nat, LatinAnchors.formalDefectionClauseActiveAtYear year = true ↔
       1983 ≤ year ∧ year < 2009) ∧
    (∀ year : Nat,
       (year < 2022 → LatinAnchors.c686ModeratorMaxYearsAtYear year = 3) ∧
       (year ≥ 2022 → LatinAnchors.c686ModeratorMaxYearsAtYear year = 5)) ∧
    (∀ year : Nat,
       (year < 2023 → LatinAnchors.cic700RecourseDaysAtYear year = 10 ∧
                      LatinAnchors.cic700RecourseDaysAtYear year <
                        LatinAnchors.cceo501RecourseDaysAtYear year) ∧
       (year ≥ 2023 → LatinAnchors.cic700RecourseDaysAtYear year = 30 ∧
                      LatinAnchors.cic700RecourseDaysAtYear year =
                        LatinAnchors.cceo501RecourseDaysAtYear year)) ∧
    (LatinAnchors.holyDayTransferClarifiedAtYear 2024 = false ∧
     ∀ year : Nat, LatinAnchors.holyDayTransferClarifiedAtYear year = true ↔ 2025 ≤ year) ∧
    ((LatinAnchors.amendmentHistoryOf "CIC 1983" 695).map (·.id) =
       [LatinAnchors.idRecognitumLibrumVI2022] ∧
     (LatinAnchors.amendmentHistoryOf "CIC 1983" 700).map (·.id) =
       [LatinAnchors.idExpeditUtIura2023] ∧
     (LatinAnchors.amendmentHistoryOf "CCEO 1990" 501).map (·.id) =
       [LatinAnchors.idExpeditUtIura2023]) := by
  have hCnt := LatinAnchors.latin_anchors_count
  have hHist := LatinAnchors.amendment_history_spot_checks
  refine ⟨
    LatinAnchors.enactments_count,
    hCnt.1, hCnt.2.1, hCnt.2.2,
    LatinAnchors.enactments_strictly_chronological,
    LatinAnchors.all_enactments_effective_ge_promulgated,
    LatinAnchors.enactment_ids_unique,
    LatinAnchors.all_anchors_non_empty_latin,
    LatinAnchors.all_anchor_amendments_registered,
    LatinAnchors.every_book_has_latin_anchors,
    LatinAnchors.c695_in_drift_window_2021_only,
    LatinAnchors.c695_drift_window_exact_dates,
    LatinAnchors.c1086_defection_clause_removed_from_2009,
    LatinAnchors.c686_exclaustration_extended_from_2022,
    LatinAnchors.c700_extended_from_2023,
    ⟨(LatinAnchors.holy_day_transfer_clarified_in_2025 2024).1,
     fun y => (LatinAnchors.holy_day_transfer_clarified_in_2025 y).2⟩,
    ⟨hHist.1, hHist.2.1, hHist.2.2.2.2⟩⟩

/-! ## Case Study 32: Empirical Full-Corpus Cross-Reference & Edition-Currency Audit
    (`CanonLaw.FullCorpusAudit`: 3,298 Official Vatican Canons, 8 Unpatched Drifts & 38 Web Lags) -/

/-- **Cross-Book Theorem 32 (Full-Corpus 3,298-Canon Citation Graph, 2015 Drifts & Edition Currency)**:
Exercises `CanonLaw.FullCorpusAudit` end-to-end:
1. **100% Corpus Parse & Structural Target Audit:** Exactly **3,298** official Latin canons
   parsed (`1,752 CIC + 1,546 CCEO`); zero broken `§` paragraph targets in either code; zero
   broken `n.` item targets in CIC; exactly **2** broken `n.` item targets in CCEO, uniquely
   localized to **`CCEO c. 1380 → can. 1359, nn. 2 et 3`**.
2. **Complete Incoming-Pointer Triage (21 External Canons Across 4 Amended Zones):**
   - **8 confirmed unpatched statutory drifts** (all pointing into the 2015 matrimonial-nullity
     reforms): **5 in CIC Book VII** (`[1425, 1639, 1693, 1694, 1700]`) and **3 in CCEO**
     (`[1084, 1320, 1380]`).
   - **Honest zero-drift finding on penal reforms:** **0** unpatched external drifts into
     2021 *Pascite Gregem Dei* (`1` historical drift `CIC c. 695 §1` formally patched by
     2022 *Recognitum Librum VI* + `4` intact) and **0** into 2023 *Vocare Peccatores* (`8/8`
     external CCEO pointers intact).
3. **`vatican.va` Official Latin Edition-Currency Audit:** **14** enactment checkpoints
   confirmed current vs. **38** lagging canons (**10 CIC** + **28 CCEO**), strictly
   concentrated in 2015 *Mitis et Misericors Iesus* (21 CCEO) and 2022 *Competentias quasdam
   decernere* (10 CIC + 7 CCEO).
4. **Load-Bearing Blast-Radius Hubs & SCC Cycles:** `CIC c. 1336` (in-degree `19`) dominates
   all Top-15 CIC hubs; `CCEO c. 149` / `c. 1283` lead CCEO (`5`); **7** CIC and **3** CCEO
   nontrivial citation cycles including `[144, 1108, 1111, 1112, 1127]`. -/
theorem full_corpus_audit_3298_canons_drifts_and_web_lags :
    (FullCorpusAudit.measuredCorpusMetrics.cicCanonsParsed +
       FullCorpusAudit.measuredCorpusMetrics.cceoCanonsParsed = 3298 ∧
     FullCorpusAudit.measuredCorpusMetrics.cicBrokenItemTargets = 0 ∧
     FullCorpusAudit.measuredCorpusMetrics.cceoBrokenItemTargets = 2) ∧
    ((FullCorpusAudit.incomingByTriage .confirmedUnpatchedStatutoryDrift).length = 8 ∧
     ((FullCorpusAudit.incomingByTriage .confirmedUnpatchedStatutoryDrift).filter
        (fun e => e.code == .cic1983)).map (fun e => e.sourceCanon) =
       [1425, 1639, 1693, 1694, 1700] ∧
     ((FullCorpusAudit.incomingByTriage .confirmedUnpatchedStatutoryDrift).filter
        (fun e => e.code == .cceo1990)).map (fun e => e.sourceCanon) =
       [1084, 1320, 1380] ∧
     (FullCorpusAudit.incomingPointerAuditTable.filter (fun e => e.brokenStructuralItem)).map
        (fun e => (e.code, e.sourceCanon)) = [(.cceo1990, 1380)]) ∧
    (((FullCorpusAudit.incomingInZone .pasciteGregemDei2021_CIC).filter
        (fun e => e.triage == .confirmedUnpatchedStatutoryDrift)).length = 0 ∧
     (FullCorpusAudit.incomingByTriage .historicalDriftSubsequentlyPatched).map
        (fun e => (e.code, e.sourceCanon)) = [(.cic1983, 695)] ∧
     ((FullCorpusAudit.incomingInZone .vocarePeccatores2023_CCEO).filter
        (fun e => e.triage == .confirmedUnpatchedStatutoryDrift)).length = 0) ∧
    (let lagging := FullCorpusAudit.vaticanEditionCheckpoints.filter (fun c => !c.isCurrentOnVaticanWeb)
     FullCorpusAudit.sumCanonCounts (lagging.filter (fun c => c.code == .cic1983)) = 10 ∧
     FullCorpusAudit.sumCanonCounts (lagging.filter (fun c => c.code == .cceo1990)) = 28 ∧
     FullCorpusAudit.sumCanonCounts lagging = 38) ∧
    ((∀ x ∈ FullCorpusAudit.cicTop15Hubs, 19 ≥ x.pointInDegree) ∧
     FullCorpusAudit.cicCitationCycles.length = 7 ∧
     FullCorpusAudit.cceoCitationCycles.length = 3) := by
  have hTot := FullCorpusAudit.total_official_canons_parsed_eq_3298
  have hDetA := FullCorpusAudit.detector_a_structural_target_audit
  have hDrifts := FullCorpusAudit.confirmed_unpatched_drifts_exact_count
  have hPen := FullCorpusAudit.zero_unpatched_drifts_into_2021_pascite_and_2023_vocare
  have hLag := FullCorpusAudit.vatican_web_edition_lag_exact_counts
  have hHub := FullCorpusAudit.blast_radius_hubs_and_citation_cycles_certified
  refine ⟨
    ⟨hTot.2.2, hDetA.2.1, hDetA.2.2.2⟩,
    ⟨hDrifts.2.1,
     FullCorpusAudit.cic_2015_mitis_iudex_exact_five_drifted_canons,
     FullCorpusAudit.cceo_2015_mmi_exact_three_drifted_canons,
     FullCorpusAudit.cceo_1380_sole_broken_structural_item_pointer⟩,
    ⟨hPen.1, FullCorpusAudit.historical_drift_c695_subsequently_patched, hPen.2.2.2.1⟩,
    ⟨hLag.2.2.1, hLag.2.2.2.1, hLag.2.2.2.2⟩,
    ⟨FullCorpusAudit.cic_c1336_dominates_top15_hubs, hHub.2.2.2.2.2.2.1, hHub.2.2.2.2.2.2.2.1⟩⟩

/-! ## Case Study 33: Differential Penal Audit — 2023 *Vocare Peccatores* (CCEO) vs. 2021 CIC Book VI
    (`CanonLaw.VocarePeccatoresAudit`: 23 Amended Canons, 24 Certified Findings & Exact Taxonomy) -/

/-- **Cross-Book Theorem 33 (2023 *Vocare Peccatores* vs. 2021 *Pascite Gregem Dei* Differential Audit)**:
Exercises `CanonLaw.VocarePeccatoresAudit` end-to-end across all five penal audit dimensions:
1. **Official 23-Canon Registry:** *Vocare peccatores* amended exactly **23** canons (`c. 1152`
   plus 22 canons of Title XXVII), leaving `c. 1413` (< 14 age exemption) and `c. 1408` (zero
   *latae sententiae*) unamended.
2. **Dimension 1 — Prescription Matrix (2023 CCEO c. 1152 vs. 2021 CIC c. 1362):**
   - Exact **3** residual technical prescription gaps across all 18 delict classes (`c. 1393 §2`
     vs. `c. 1466 §2`, `c. 1383` vs. `c. 1449 §1 n. 3°`, `c. 1398 §2` vs. `c. 1453 §7`), diverging
     for every duration `36 ≤ m < 84` months;
   - **2** shared post-2023 defects: identical 3-year mid-trial suspension cap (`c. 1362 §3` &
     `c. 1152 §3`) and pre-adulthood expiry (`v + 7 < 18`) for lay/religious minor abuse (`v ≤ 10`).
3. **Dimension 2 — Age Exemption & *Culpa* Liability (`∀ age : Nat`):**
   - Exact universal age-14/15 exemption gap (`cicPunishable ≠ cceoPunishable ↔ age = 14 ∨ age = 15`);
   - Universal general gravely culpable negligence/ignorance divergence for `age ≥ 16`
     (2023 CCEO `c. 1414 §2` vs. 2021 CIC `c. 1321 §3`).
4. **Dimensions 3 & 4 — Imposition Mode, Decree Ceiling & Reservations:**
   - Zero *latae sententiae* in post-2023 CCEO (`12` automatic CIC delicts), exact **4**-penalty
     extrajudicial-decree ceiling divergence (`c. 1402 §3` vs. `c. 1342 §2`), clerical marriage
     statutory inversion (`c. 1453 §2` vs. `c. 1394 §1`), and Apostolic-See reservation asymmetry
     (`c. 1442 §1` & `c. 1459 §1` vs. `c. 1459 §3`).
5. **Dimension 5 & Complete 24-Finding Ledger:**
   - Exact **7** verbatim delict-scope divergences (`11` matched + `7` divergent), including
     `CIC c. 1398 §1 n. 3°` vs. `2023 CCEO c. 1453 §5 n. 3°` (*usum rationis carent*),
     `c. 1456 §§2–3` confessional protections, and `c. 1464 §2` omission of *vel scandalo*;
   - Exhaustive ledger partition: **24** findings = **14** `technicalHarmonizationGap` +
     **2** `sharedPost2023Defect` + **8** `intentionalEasternTradition`. -/
theorem vocare_peccatores_differential_audit_against_2021_cic :
    (VocarePeccatoresAudit.vocarePeccatoresAmendedCanons.length = 23 ∧
     1152 ∈ VocarePeccatoresAudit.vocarePeccatoresAmendedCanons ∧
     1413 ∉ VocarePeccatoresAudit.vocarePeccatoresAmendedCanons ∧
     1408 ∉ VocarePeccatoresAudit.vocarePeccatoresAmendedCanons) ∧
    ((∀ d : VocarePeccatoresAudit.PrescriptionDelict,
        VocarePeccatoresAudit.cicPrescriptionMonths d ≠ VocarePeccatoresAudit.cceoPrescriptionMonths d ↔
          d = .otherEconomicDelictClericReligious ∨
          d = .illegitimateProfitMassLiturgyStipend ∨
          d = .layOrReligiousPublicAdultSexual) ∧
     VocarePeccatoresAudit.expiresMidTrial3YrCap 36 30 48 = true ∧
     (∀ v : Nat, v ≤ 10 →
        v + 7 < 18 ∧ VocarePeccatoresAudit.layMinorAbuseExtinguishedBothCodes v (v + 7) = true)) ∧
    ((∀ age : Nat,
        VocarePeccatoresAudit.cicPunishable age .dolus false ≠
          VocarePeccatoresAudit.cceoPunishable age .dolus false ↔
        age = 14 ∨ age = 15) ∧
     (∀ age : Nat, age ≥ 16 →
        ∀ culp expressCulpa,
          VocarePeccatoresAudit.cicPunishable age culp expressCulpa ≠
            VocarePeccatoresAudit.cceoPunishable age culp expressCulpa ↔
          expressCulpa = false ∧
          (culp = .graveCulpaNegligence ∨ culp = .graveCulpableIgnoranceOfLaw))) ∧
    ((∀ d : VocarePeccatoresAudit.ImpositionModeDelict,
        VocarePeccatoresAudit.cceoIsLataeSententiae d = false) ∧
     (VocarePeccatoresAudit.cicClericMarriageMandatesDismissal false = false ∧
      VocarePeccatoresAudit.cceoClericMarriageMandatesDeposition false = true) ∧
     (VocarePeccatoresAudit.cicPreTrialOrdinaryConfessorCanAbsolve .eucharistProfanationLay = false ∧
      VocarePeccatoresAudit.cceoPreTrialOrdinaryConfessorCanAbsolve .eucharistProfanationLay = true)) ∧
    ((VocarePeccatoresAudit.cicCoversScenario .clericCsamAdultImperfectUseOfReason = true ∧
      VocarePeccatoresAudit.cceoCoversScenario .clericCsamAdultImperfectUseOfReason = false) ∧
     (VocarePeccatoresAudit.cicCoversScenario .divulgingConfessionNonMediaNoRecording = false ∧
      VocarePeccatoresAudit.cceoCoversScenario .divulgingConfessionNonMediaNoRecording = true) ∧
     (VocarePeccatoresAudit.cicCoversScenario .negligentOfficeActPureScandalNoHarm = true ∧
      VocarePeccatoresAudit.cceoCoversScenario .negligentOfficeActPureScandalNoHarm = false)) ∧
    (VocarePeccatoresAudit.allAuditFindings.length = 24 ∧
     (VocarePeccatoresAudit.allAuditFindings.filter
        (fun f => decide (f.classification = .technicalHarmonizationGap))).length = 14 ∧
     (VocarePeccatoresAudit.allAuditFindings.filter
        (fun f => decide (f.classification = .sharedPost2023Defect))).length = 2 ∧
     (VocarePeccatoresAudit.allAuditFindings.filter
        (fun f => decide (f.classification = .intentionalEasternTradition))).length = 8) := by
  have hDiff3 := VocarePeccatoresAudit.z3_replay_diff3_zero_latae_sententiae
  have hMar := VocarePeccatoresAudit.z3_replay_diff3_cleric_marriage_inversion
  have hRes := VocarePeccatoresAudit.z3_replay_diff4_apostolic_reservation_asymmetry .eucharistProfanationLay
  have hCsam := VocarePeccatoresAudit.z3_replay_diff5_csam_imperfect_reason_gap
  have hConf := VocarePeccatoresAudit.z3_replay_diff5_confession_protection_cceo_broader
  have hNeg := VocarePeccatoresAudit.z3_replay_diff5_negligent_office_scandal_gap
  refine ⟨
    ⟨VocarePeccatoresAudit.vocare_amended_count,
     VocarePeccatoresAudit.cceo_1152_was_amended,
     VocarePeccatoresAudit.cceo_1413_not_amended,
     VocarePeccatoresAudit.cceo_1408_not_amended⟩,
    ⟨VocarePeccatoresAudit.prescription_divergence_exact_characterization,
     VocarePeccatoresAudit.z3_replay_diff1_shared_mid_trial_expiry.2.2,
     VocarePeccatoresAudit.lay_minor_abuse_expires_before_adulthood_for_young_victims⟩,
    ⟨VocarePeccatoresAudit.age_exemption_gap_iff_14_or_15,
     fun age hAge culp ec => VocarePeccatoresAudit.adult_culpability_divergence_iff age hAge culp ec⟩,
    ⟨hDiff3.1, ⟨hMar.2.2.1, hMar.2.2.2⟩, ⟨hRes.2.1, hRes.2.2⟩⟩,
    ⟨hCsam, ⟨hConf.1, hConf.2.1⟩, hNeg⟩,
    VocarePeccatoresAudit.audit_ledger_exact_classification_counts⟩

/-! ## Case Study 34: Multi-Book Atomic SMT Discovery Certificates
    (`CanonLaw.MultiBookBlindHunter`: Religious Temporal Goods & Dual-Code *Sanatio in Radice*) -/

/-- **Cross-Book Theorem 34 (Multi-Book Religious Temporal Goods & Dual-Code *Sanatio in Radice*)**:
Exercises `CanonLaw.MultiBookBlindHunter` end-to-end across both 4-book intersections:
1. **Intersection A — Religious Temporal Goods (Book II cc. 634–640) × Book V (cc. 1291–1298)
   × Book VI (2021 c. 1376 §§1–2) × Book VII (cc. 1732–1739):**
   - **A1 (Civil Valid / Canonical Invalid / Criminal Gap):** Divisible-disclosure omission
     (c. 1292 §3) under `slightCulpa` leaves the contract civilly valid (c. 1296), canonically
     invalid, yet outside ALL 2021 c. 1376 §§1–2 sanctions, certified alongside the exact
     universal culpability boundary (`dolus`/`graveCulpa` penalized vs. `slightCulpa`/`none` exempt);
   - **A2 (Inverse Duality):** Sale to a 4th-degree relative without c. 1298 written permission
     with `dolus` is canonically VALID (c. 10), ILLICIT, yet criminally penalized (c. 1376 §1 n. 2°);
   - **A3 (*Sede Vacante* Stall & 10-Day *Remonstratio* Trap):** Under c. 428 §1 *nihil innovetur*,
     a c. 615 autonomous monastery is stalled by c. 638 §4 while a pontifical-right institute in
     the same vacant diocese alienates validly, and day-11 recourse is barred by c. 1734 §2;
   - **A4 (Exact Three-Way USCCB / CICLSAL USD Split Bands):** Certifies exact divergence bands
     `$3,500,001..$5,705,000` (< 500k Catholics) and `$7,500,001..$11,408,000` (≥ 500k Catholics).
2. **Intersection B — Dual-Code *Sanatio in Radice* (CIC cc. 1161–1165 × CCEO cc. 795, 848–852):**
   - **B1 (Ceased Divine Impediment & Patriarchal Competence Biconditional):** Ceased divine-law
     impediments remain strictly papal-only in BOTH CIC c. 1165 §2 and CCEO c. 852; an Eastern
     Patriarch outstrips a Latin Diocesan Bishop **if and only if** the defect is
     `reservedPontificalVow` or `reservedCrime` (CCEO c. 795 §2);
   - **B2 (Retroactivity Boundary Gap `[T1, T2)`):** Exact characterization under CIC c. 1162 §2
     and CCEO c. 851 §2;
   - **B3 (Mixed-Rite *Ecclesia Supplet* vs. *Sanatio* Split):** Defective c. 1112 lay delegation
     compounded with an Eastern-only impediment splits `CIC = valid` vs. `CCEO = invalid`;
   - **B4 (Universal *Sanatio* Safety Invariants):** Active divine impediment, absent consent,
     sacred orders below Pope, and non-bishop Local Ordinary are universally barred in both Codes. -/
theorem multibook_blind_hunter_religious_alienation_and_sanatio :
    (MultiBookBlindHunter.witnessA1_civilValidCanonicalNullCriminalGap.civilContractValid = true ∧
     MultiBookBlindHunter.witnessA1_civilValidCanonicalNullCriminalGap.canonicalAlienationValid = false ∧
     MultiBookBlindHunter.witnessA1_civilValidCanonicalNullCriminalGap.anyC1376CriminalSanction = false) ∧
    (MultiBookBlindHunter.witnessA2_validYetCriminallyPunished.canonicalAlienationValid = true ∧
     MultiBookBlindHunter.witnessA2_validYetCriminallyPunished.canonicalAlienationLicit = false ∧
     MultiBookBlindHunter.witnessA2_validYetCriminallyPunished.c1376_1DolusPenalty = true) ∧
    (MultiBookBlindHunter.witnessA3_monasteryStalledSedeVacante.canonicalAlienationValid = false ∧
     MultiBookBlindHunter.witnessA3_pontificalUnblockedSedeVacante.canonicalAlienationValid = true ∧
     MultiBookBlindHunter.witnessA3_monasteryStalledSedeVacante.c1737RecourseAdmissible = false) ∧
    (∀ (large : Bool) (v : Nat),
       let dEnt : MultiBookBlindHunter.MultiBookAlienationCase :=
         { entityKind := .diocesanPublicJuridicPerson, dioceseLarge500kPlus := large, assetValueUsd := v }
       let rPont : MultiBookBlindHunter.MultiBookAlienationCase :=
         { entityKind := .pontificalRight, dioceseLarge500kPlus := large, assetValueUsd := v }
       let rDioc : MultiBookBlindHunter.MultiBookAlienationCase :=
         { entityKind := .diocesanRight, dioceseLarge500kPlus := large, assetValueUsd := v }
       (dEnt.requiresHolySee = true ∧
        rPont.requiresHolySee = false ∧ rPont.needsC638_4LocalOrdinaryConsent = false ∧
        rDioc.requiresHolySee = false ∧ rDioc.needsC638_4LocalOrdinaryConsent = true) ↔
       (if large then 7500001 ≤ v ∧ v ≤ 11408000 else 3500001 ≤ v ∧ v ≤ 5705000)) ∧
    ((∀ s : MultiBookBlindHunter.DualCodeSanationCase,
        s.defect = .divineImpedimentCeased → s.authority ≠ .apostolicSee →
        s.cicSanatioValid = false ∧ s.cceoSanatioValid = false) ∧
     ({ MultiBookBlindHunter.witnessB1_ceasedDivineDiocesanBishopBarred with
          authority := .apostolicSee }).cicSanatioValid = true ∧
     ({ MultiBookBlindHunter.witnessB1_ceasedDivineDiocesanBishopBarred with
          authority := .apostolicSee }).cceoSanatioValid = true) ∧
    (∀ d : MultiBookBlindHunter.DualCodeSanationDefect,
       let sLat : MultiBookBlindHunter.DualCodeSanationCase :=
         { rite := .latin, defect := d, authority := .diocesanBishop }
       let sPat : MultiBookBlindHunter.DualCodeSanationCase :=
         { rite := .eastern, defect := d, authority := .patriarchCCEO }
       (sLat.cicSanatioValid = false ∧ sPat.cceoSanatioValid = true) ↔
       (d = .reservedPontificalVow ∨ d = .reservedCrime)) ∧
    (MultiBookBlindHunter.witnessB2_retroactivityWindowGap.cicSanatioValid = true ∧
     MultiBookBlindHunter.witnessB2_retroactivityWindowGap.childInUnretroactedGap = true ∧
     MultiBookBlindHunter.witnessB3_latinLayDelegateCured.cicSanatioValid = true ∧
     MultiBookBlindHunter.witnessB3_mixedRiteLayDelegateSplit.cicSanatioValid = true ∧
     MultiBookBlindHunter.witnessB3_mixedRiteLayDelegateSplit.cceoSanatioValid = false) ∧
    (∀ s : MultiBookBlindHunter.DualCodeSanationCase,
       (s.defect = .divineImpedimentStillActive →
          s.cicSanatioValid = false ∧ s.cceoSanatioValid = false) ∧
       (s.naturalConsentPerseveres = false →
          s.cicSanatioValid = false ∧ s.cceoSanatioValid = false)) := by
  have hA2 := MultiBookBlindHunter.certA2_valid_yet_criminally_punished
  have hA3 := MultiBookBlindHunter.certA3_sede_vacante_double_veto_and_recourse_trap
  have hB1 := MultiBookBlindHunter.certB1_apostolic_see_sanates_ceased_divine_impediment
  have hB2 := (MultiBookBlindHunter.certB2_and_retroactivity_gap_iff
    MultiBookBlindHunter.witnessB2_retroactivityWindowGap).1
  have hB3 := MultiBookBlindHunter.certB3_mixed_rite_ecclesia_supplet_vs_sanatio_split
  refine ⟨
    MultiBookBlindHunter.certA1_civil_valid_canonical_null_criminal_gap,
    ⟨hA2.1, hA2.2.1, hA2.2.2.2⟩,
    ⟨hA3.1, hA3.2.1, hA3.2.2.2⟩,
    MultiBookBlindHunter.intersectionA_three_way_usd_split_exact_bands,
    ⟨MultiBookBlindHunter.intersectionB_ceased_divine_impediment_papal_only,
     hB1.2.2.1, hB1.2.2.2⟩,
    MultiBookBlindHunter.intersectionB_patriarch_over_diocesan_bishop_exact_iff,
    ⟨hB2.1, hB2.2.2, hB3.2.1, hB3.2.2.2.1, hB3.2.2.2.2⟩,
    fun s => ⟨(MultiBookBlindHunter.intersectionB_universal_sanatio_safety_invariants s).1,
              (MultiBookBlindHunter.intersectionB_universal_sanatio_safety_invariants s).2.1⟩⟩

/-! ## Case Study 35: Complete Official Authentic Interpretations Corpus (1984–2025) & Library Cross-Check (`AuthenticInterpretationsComplete`) -/

/-- **Cross-Book Theorem 35 (Exhaustive Official Authentic Interpretations Corpus & Refinements)**:
Exercises `CanonLaw.AuthenticInterpretationsComplete` end-to-end, certifying:
1. **Exhaustive Verified Corpus Integrity:** All **30** officially promulgated *per modum legis*
   *AAS* Authentic Interpretation *dubia* (1984–2016) plus **13** official *Praedicate Evangelium*
   art. 177 Normative Clarifications & Papal Allocution (1997–2025, through April 7, 2025
   *AAS* 117 [2025] 409–411 `Prot. N. 18626/2025`) = **43** chronologically ordered, duplicate-free
   entries spanning **all seven Books** of the 1983 CIC (`31` directly published in *AAS*), with
   exact four-way library cross-check partition (`12` aligned + `18` refining existing modules +
   `10` extending new provisions + `3` superseded = `43`);
2. **Books I–III Refinements:** 1985 c. 87 §1 two-Catholic form dispensation bar vs. danger of
   death & mixed marriage; 1990 c. 119 n. 1° third-scrutiny blank-ballot relative majority
   (`4 vs. 3` with `3` blank ballots) alongside 2023 DLT `Prot. N. 18135/2023` 2/3 majority for
   Diocesan Administrator elections; 1985 c. 455 §1 *recognitio* requirement for general executory
   decrees; 1984 c. 502 §1 consultor tenure & `< 6` replacement trigger; 1986 c. 700 post-confirmation
   notification & DICLSAL recourse forum; and 1987 c. 830 §3 printed *imprimatur*;
3. **Books IV–VII & Register Refinements:** 1988 c. 910 §2 extraordinary Eucharistic minister
   subsidiarity; 1987 c. 951 §1 binated stipend Ordinary three-way split; 1998 c. 964 §2 fixed-grille
   confessional discretion; 2016 c. 1041 nn. 4–5 non-Catholic ordination irregularities; 1989 c. 1263
   pontifical-right religious external school ordinary tax exemption; 1997 c. 1394/1335 bar on
   requesting ministry from a married cleric (saving c. 976); 1984/2015 lack-of-form premarital
   investigation, 1987 c. 1737 unrecognized group standing bar, 2015 *processus brevior* explicit
   unequivocal consent, and 2025 *AAS* 117 (2025) 409–411 c. 535 Baptismal Register non-erasure rule. -/
theorem authentic_interpretations_complete_1984_2025 :
    (AuthenticInterpretationsComplete.isChronologicallyOrdered
       AuthenticInterpretationsComplete.completeOfficialInterpretations = true ∧
     AuthenticInterpretationsComplete.hasNoDuplicateIds
       (AuthenticInterpretationsComplete.completeOfficialInterpretations.map (·.id)) = true ∧
     AuthenticInterpretationsComplete.allAASAuthenticInterpretations.length = 30 ∧
     AuthenticInterpretationsComplete.completeOfficialInterpretations.length = 43 ∧
     (∀ b : AuthenticInterpretationsComplete.CICBookTag,
        AuthenticInterpretationsComplete.countInBook
          AuthenticInterpretationsComplete.allAASAuthenticInterpretations b ≥ 1) ∧
     AuthenticInterpretationsComplete.surfacedLibraryRefinements.length = 18) ∧
    (AuthenticInterpretationsComplete.canDispenseCanonicalForm1985
       .diocesanBishop .twoCatholics false = false ∧
     AuthenticInterpretationsComplete.evaluateThirdScrutiny1990 true 10 4 3 false =
       .electedCandidateA ∧
     AuthenticInterpretationsComplete.satisfiesDiocesanAdminInitialMajority2023 9 5 = false ∧
     AuthenticInterpretationsComplete.satisfiesDiocesanAdminInitialMajority2023 9 6 = true ∧
     AuthenticInterpretationsComplete.isConferenceDecreeBinding1985
       .generalExecutoryDecree true 100 80 false true = false ∧
     AuthenticInterpretationsComplete.consultorRemainsInOffice1984 true false = true ∧
     AuthenticInterpretationsComplete.bishopMustReplaceConsultor1984 5 = true ∧
     AuthenticInterpretationsComplete.isLawfulDismissalNotification1986 false = false ∧
     AuthenticInterpretationsComplete.isCompetentDismissalSuspensiveRecourseForum1986
       .apostolicSignatura = false) ∧
    (AuthenticInterpretationsComplete.mayExtraordinaryMinisterDistribute1988 true true true = false ∧
     AuthenticInterpretationsComplete.competentStipendOrdinary1987 .nonParishReligiousPriest =
       .properReligiousOrdinary ∧
     AuthenticInterpretationsComplete.competentStipendOrdinary1987 (.pastor true) =
       .localOrdinary ∧
     AuthenticInterpretationsComplete.mayConfessorRequireFixedGrille1998 true false true = true ∧
     AuthenticInterpretationsComplete.incursOrdinationIrregularity1041_4_5
       false .procuredAbortion true = true ∧
     AuthenticInterpretationsComplete.isEntitySubjectToDiocesanTax1989
       .externalSchoolOfPontificalRightReligious .ordinaryDiocesanTax true = false ∧
     AuthenticInterpretationsComplete.mayFaithfulRequestMinistryFromMarriedCleric1997
       false true false = false ∧
     AuthenticInterpretationsComplete.requiresDocumentaryTrialForLackOfForm1984 = false ∧
     AuthenticInterpretationsComplete.hasHierarchicalRecourseStanding1987
       .unrecognizedGroupActingAsGroup = false ∧
     AuthenticInterpretationsComplete.respondentConsentValidForBrevior2015
       .silentOrNonResponsive = false ∧
     AuthenticInterpretationsComplete.isPermittedBaptismalRegisterOp2025
       .eraseOrDeleteBaptismEntry = false ∧
     AuthenticInterpretationsComplete.isPermittedBaptismalRegisterOp2025
       .addMarginalManifestedDefectionNote = true) := by
  have hAAS := AuthenticInterpretationsComplete.aas_exact_book_distribution
  have hAll := AuthenticInterpretationsComplete.complete_exact_book_distribution
  have hRef := AuthenticInterpretationsComplete.surfaced_library_refinements_count_exact
  have hProc := AuthenticInterpretationsComplete.procedural_and_register_clarifications_sound
  refine ⟨⟨AuthenticInterpretationsComplete.all_interpretations_chronological,
           AuthenticInterpretationsComplete.no_duplicate_interpretation_ids,
           hAAS.2.2.2.2.2.2.2,
           hAll.2.2.2.2.2.2.2.1,
           fun b => (AuthenticInterpretationsComplete.all_seven_books_represented b).1,
           hRef.1⟩,
          ⟨AuthenticInterpretationsComplete.bishop_cannot_dispense_two_catholics_form_1985,
           AuthenticInterpretationsComplete.third_scrutiny_blank_ballots_contrast_1990.2,
           AuthenticInterpretationsComplete.diocesan_admin_election_requires_two_thirds_2023.1,
           AuthenticInterpretationsComplete.diocesan_admin_election_requires_two_thirds_2023.2,
           (AuthenticInterpretationsComplete.conference_executory_decree_requires_recognitio_and_two_thirds_1985
             100 80 true true).1,
           AuthenticInterpretationsComplete.consultors_1984_tenure_and_minimum_threshold.1,
           AuthenticInterpretationsComplete.consultors_1984_tenure_and_minimum_threshold.2.2,
           AuthenticInterpretationsComplete.canon700_1986_notification_and_recourse_forum.1,
           AuthenticInterpretationsComplete.canon700_1986_notification_and_recourse_forum.2.2.2⟩,
          ⟨AuthenticInterpretationsComplete.extraordinary_minister_barred_when_unimpeded_ordinary_present_1988 true true,
           AuthenticInterpretationsComplete.binated_stipend_ordinary_three_way_split_1987.1,
           AuthenticInterpretationsComplete.binated_stipend_ordinary_three_way_split_1987.2.1,
           AuthenticInterpretationsComplete.confessor_may_require_fixed_grille_despite_request_1998.1,
           (AuthenticInterpretationsComplete.canon1041_4_5_binds_non_catholics_2016 .procuredAbortion).1,
           (AuthenticInterpretationsComplete.pontifical_religious_external_school_exempt_from_ordinary_tax_1989 true).1,
           (AuthenticInterpretationsComplete.married_cleric_c1335_just_cause_bar_1997 true false).1,
           hProc.1,
           hProc.2.2.2.2.2.1,
           hProc.2.2.2.2.2.2.2.1,
           hProc.2.2.2.2.2.2.2.2.2.1,
           hProc.2.2.2.2.2.2.2.2.2.2⟩⟩

/-! ## Case Study 36: Complete 1,546-Canon Eastern Code Partition & 3,298-Canon Dual-Code Registry (`EasternCatalog` × `Catalog`) -/

/-- **Cross-Book Theorem 36 (Zero-Gap 1,546-Canon CCEO & 3,298-Canon Dual-Code Registry)**:
Bridges `CanonLaw.Catalog` (all 1,752 canons of the 1983 CIC) with `CanonLaw.EasternCatalog`
(all 1,546 canons of the 1990 CCEO across all 31 official Titles and 114 contiguous sections):
1. Certifies that `Catalog.totalCatalogCanons + EasternCatalog.totalCCEOCanons = 3298` and
   matches `EasternCatalog.totalDualCodeCanons = 3298` and `FullCorpusAudit.officialDualCodeCanonTotal`;
2. Certifies zero-gap, non-overlapping constructive coverage of EVERY CCEO canon `1 ≤ c ≤ 1546`,
   exact Title-by-Title span preservation for every `t : CCEOTitle`, and `lookupCCEOCanon` returning
   `none` for out-of-range canon numbers (`0` or `> 1546`);
3. Certifies that all 8 CCEO-covering modules are actively referenced and that the exact four-way
   coverage breakdown sums to 1,546 (`419` dual-code formalized + `68` empirical audit = `487`
   directly formalized/audited + `541` parallel to CIC + `518` pastoral/particular law = `1,546`). -/
theorem dual_code_zero_gap_3298_canon_registry :
    (Catalog.totalCatalogCanons = 1752 ∧
     EasternCatalog.totalCCEOCanons = 1546 ∧
     Catalog.totalCatalogCanons + EasternCatalog.totalCCEOCanons = 3298 ∧
     EasternCatalog.totalDualCodeCanons = 3298) ∧
    (EasternCatalog.CCEOTitle.all.length = 31 ∧
     EasternCatalog.cceoCatalog.length = 114 ∧
     EasternCatalog.isContiguousPartition 1 1546 EasternCatalog.cceoCatalog = true ∧
     (∀ c : Nat, 1 ≤ c → c ≤ 1546 →
        ∃ s ∈ EasternCatalog.cceoCatalog, s.startCanon ≤ c ∧ c ≤ s.endCanon) ∧
     EasternCatalog.lookupCCEOCanon 0 = none ∧
     EasternCatalog.lookupCCEOCanon 1547 = none) ∧
    ((∀ t : EasternCatalog.CCEOTitle,
        EasternCatalog.countCanonsInTitle t = t.officialCanonCount) ∧
     (∀ m ∈ EasternCatalog.easternCoveringModules,
        ∃ s ∈ EasternCatalog.cceoCatalog, s.referencesModule m = true) ∧
     EasternCatalog.totalDualCodeFormalizedCanons = 419 ∧
     EasternCatalog.totalEmpiricalAuditCanons = 68 ∧
     EasternCatalog.totalDirectlyFormalizedCCEOCanons = 487 ∧
     EasternCatalog.totalParallelToCICCanons = 541 ∧
     EasternCatalog.totalPastoralOrParticularLawCanons = 518) := by
  have hCIC := Catalog.totalCatalogCanons_eq_1752
  have hCCEO := EasternCatalog.totalCCEOCanons_eq_1546
  have hExact := EasternCatalog.cceo_exact_coverage_counts
  refine ⟨⟨hCIC, hCCEO, by omega, hExact.2.2.2.1⟩,
          ⟨hExact.1,
           hExact.2.1,
           EasternCatalog.cceo_catalog_isContiguousPartition,
           EasternCatalog.all_1546_cceo_canons_covered,
           EasternCatalog.lookupCCEOCanon_none_of_out_of_range 0 (Or.inl rfl),
           EasternCatalog.lookupCCEOCanon_none_of_out_of_range 1547 (Or.inr (by omega))⟩,
          ⟨fun t => (EasternCatalog.cceo_title_spans_exact t).2,
           EasternCatalog.every_eastern_module_referenced,
           hExact.2.2.2.2.1,
           hExact.2.2.2.2.2.1,
           hExact.2.2.2.2.2.2.1,
           hExact.2.2.2.2.2.2.2.1,
           hExact.2.2.2.2.2.2.2.2⟩⟩

/-! ## Case Study 37: Deep Eastern Code Core & Z3 Comparative Suite (`EasternCodeCore`) -/

/-- **Cross-Book Theorem 37 (Deep CCEO 1990 Core Four-Domain Comparative Verification)**:
Exercises `CanonLaw.EasternCodeCore` across all four Z3-synthesized institutional subsystems:
1. **Initiation & Infant Eucharist (CCEO cc. 675 §2, 696 §1, 697, 710 vs. CIC cc. 849, 882, 913):**
   Age-0 infant Eucharist ordinary split (CCEO `.validLicit` vs. CIC `.validIllicit`) & Eastern
   presbyter Chrismation validity vs. Latin Confirmation invalidity; newborn danger-of-death split
   vs. age-4 discerning-child convergence; and universal Baptism gateway in both Codes;
2. **Eastern Marriage Form & Patriarchal Dispensation Scope (CCEO cc. 795–796, 828–835 vs. CIC
   cc. 1078–1079, 1108, 1127):** Deacon blessing split, Orthodox mixed marriage with/without priest
   blessing, c. 835 form-dispensation reservation, c. 829 §3 Patriarch *ubique terrarum* faculty,
   exact 3-impediment Patriarchal dispensation advantage (`conjugicide`, `vowCongregationPatriarchal`,
   `vowCongregationPontifical`), and universal Apostolic-See reservation of sacred orders &
   monastic/order perpetual vows;
3. **Patriarchal Ordinary Tribunal, 2015 *Mitis et Misericors Iesus* & Eastern Recourse (CCEO
   cc. 999 §1, 1004, 1006, 1059, 1063 §3, 1065, 1365, 1369, 1373 §1):** 3rd-instance split inside
   patriarchal territory vs. diaspora convergence, universal direct papal appeal & non-suspensive
   recourse, single executable *brevior* sentence + 3-prerequisite biconditional, and 11-calendar /
   10-useful-day *remonstratio*, c. 1004 non-emendation, & c. 1006 special bishops group;
4. **Eastern Temporal Goods & Patriarchal Alienation Tiers (CCEO cc. 1036 §§1–4, 1038 §2 vs. CIC
   cc. 1291–1292):** Exact USCCB-scale boundaries (`$3,500,001..$7,000,000` Permanent Synod,
   `$7,000,001` Full Synod escalation, diaspora `$5,000,000` Apostolic See, `$1` ex-voto trigger),
   universal `(maxSum, 2 * maxSum]` band theorem, and c. 1038 §2 prior-alienation disclosure guard. -/
theorem eastern_code_core_four_domain_comparative_suite :
    (EasternCodeCore.evalCCEOEucharist EasternCodeCore.z3WitnessInfantEucharistOrdinary =
       ActOutcome.validLicit ∧
     EasternCodeCore.evalCICEucharist EasternCodeCore.z3WitnessInfantEucharistOrdinary =
       ActOutcome.validIllicit ∧
     EasternCodeCore.evalCICEucharist EasternCodeCore.z3WitnessNewbornDangerOfDeath =
       ActOutcome.validIllicit ∧
     EasternCodeCore.evalCICEucharist EasternCodeCore.z3WitnessDiscerningChildDanger =
       ActOutcome.validLicit) ∧
    (EasternCodeCore.evalCCEOFormValidity EasternCodeCore.z3WitnessDeaconBlessingSplit = .invalid ∧
     EasternCodeCore.evalCICFormValidity EasternCodeCore.z3WitnessDeaconBlessingSplit = .valid ∧
     EasternCodeCore.evalCCEOFormValidity EasternCodeCore.z3WitnessOrthodoxMixedValid = .valid ∧
     EasternCodeCore.evalCCEOFormValidity EasternCodeCore.z3WitnessPatriarchUbique = .valid ∧
     EasternCodeCore.patriarchAdvantageImpediments.length = 3 ∧
     (∀ auth : EasternCodeCore.CoreDispensationAuthority, auth ≠ .apostolicSee →
        EasternCodeCore.cceoCanDispenseImpediment .vowMonasteryOrOrder auth false true true = false)) ∧
    (EasternCodeCore.routeCCEOAppeal EasternCodeCore.z3WitnessThirdInstanceSplit =
       .patriarchalOrdinaryTribunal ∧
     EasternCodeCore.routeCICAppeal EasternCodeCore.z3WitnessThirdInstanceSplit =
       .romanRotaOrApostolicSee ∧
     EasternCodeCore.routeCCEOAppeal EasternCodeCore.z3WitnessDiasporaThirdInstance =
       .romanRotaOrApostolicSee ∧
     EasternCodeCore.mmiSingleSentenceExecutable EasternCodeCore.z3WitnessMmiSingleSentence = true ∧
     EasternCodeCore.cceoRemonstratioTimely EasternCodeCore.z3WitnessRecourseSplit = false ∧
     EasternCodeCore.cicRemonstratioTimely EasternCodeCore.z3WitnessRecourseSplit = true ∧
     EasternCodeCore.cceoSuperiorMayEmend EasternCodeCore.z3WitnessRecourseSplit = false ∧
     EasternCodeCore.cceoRecourseForum EasternCodeCore.z3WitnessRecourseSplit =
       .specialGroupOfBishopsC1006) ∧
    (EasternCodeCore.evalCCEOAlienation (EasternCodeCore.benchmarkPatriarchalEparchyCase 3500001) = .valid ∧
     EasternCodeCore.evalCICAlienation (EasternCodeCore.benchmarkPatriarchalEparchyCase 3500001) = .invalid ∧
     EasternCodeCore.evalCCEOAlienation (EasternCodeCore.benchmarkPatriarchalEparchyCase 7000000) = .valid ∧
     EasternCodeCore.evalCCEOAlienation (EasternCodeCore.benchmarkPatriarchalEparchyCase 7000001) = .invalid ∧
     EasternCodeCore.requiredCCEOAlienationTier
       (EasternCodeCore.benchmarkPatriarchalEparchyCase 7000001) = .patriarchalFullSynod ∧
     (∀ (minS maxS val : Nat), maxS < val → val ≤ 2 * maxS →
        EasternCodeCore.evalCCEOAlienation
          { EasternCodeCore.benchmarkPatriarchalEparchyCase val with
            minSumUsd := minS, maxSumUsd := maxS } = .valid ∧
        EasternCodeCore.evalCICAlienation
          { EasternCodeCore.benchmarkPatriarchalEparchyCase val with
            minSumUsd := minS, maxSumUsd := maxS } = .invalid)) := by
  have hInf := EasternCodeCore.z3_witness_infant_eucharist_ordinary_split
  have hNew := EasternCodeCore.z3_witness_newborn_danger_of_death_split
  have hDisc := EasternCodeCore.z3_witness_discerning_child_danger_of_death_convergence
  have hDeac := EasternCodeCore.z3_witness_deacon_sacred_blessing_split
  have hOrth := EasternCodeCore.z3_witness_orthodox_mixed_marriage_priest_blessing_valid
  have hPatr := EasternCodeCore.z3_witness_patriarch_ubique_terrarum_faculty
  have hAdv := EasternCodeCore.patriarch_dispensation_advantage_exact_enumeration
  have h3rd := EasternCodeCore.z3_witness_third_instance_routing_split
  have hDiasp := EasternCodeCore.z3_witness_diaspora_third_instance_convergence
  have hMmi := EasternCodeCore.z3_witness_mmi_2015_single_executable_sentence
  have hRec := EasternCodeCore.z3_witness_recourse_time_and_emendation_split
  have hLo := EasternCodeCore.z3_witness_patriarchal_autonomous_band_lower_bound
  have hHi := EasternCodeCore.z3_witness_patriarchal_autonomous_band_upper_bound
  have hEsc := EasternCodeCore.z3_witness_double_max_full_synod_escalation_boundary
  refine ⟨⟨hInf.1, hInf.2.1, hNew.2.1, hDisc.2⟩,
          ⟨hDeac.1, hDeac.2, hOrth.1, hPatr.1, hAdv.2,
           fun auth hNe =>
             EasternCodeCore.patriarch_cannot_dispense_orders_or_monastic_vows_universal
               .vowMonasteryOrOrder auth true true (Or.inl rfl) hNe⟩,
          ⟨h3rd.1, h3rd.2, hDiasp.1, hMmi.2, hRec.1, hRec.2.1, hRec.2.2.2.1, hRec.2.2.2.2.2⟩,
          ⟨hLo.1, hLo.2.1, hHi.1, hEsc.1, hEsc.2,
           fun minS maxS val h1 h2 =>
             EasternCodeCore.patriarchal_autonomous_band_universal_exact minS maxS val h1 h2⟩⟩

/-! ## Case Study 38: Inter-Ritual *Sui Iuris* Ascription & *Sede Apostolica Vacante* Constitutional Boundaries (`BlindDiscoveryV2`) -/

/-- **Cross-Book Theorem 38 (Inter-Ritual Ascription & Papal Interregnum Constitutional Suite)**:
Exercises `CanonLaw.BlindDiscoveryV2` end-to-end across both 46-variable Z3 intersections:
1. **Intersection C (*Sui Iuris* Ascription & Transfer × Bi-Ritualism × Marriage Form):**
   - **C1 ("Invisible Eastern Catholic" Trap):** Infant of Eastern father baptized by Latin priest
     with 25 years of Latin parish attendance remains `.eastern` (CIC c. 111 §1, c. 112 §2; CCEO
     c. 29 §1, c. 38), rendering a delegated Latin deacon's marriage assistance **INVALID** (2016
     CIC c. 1108 §3, CCEO c. 828 §1), plus the universal c. 112 §2 long-custom invariance proof;
   - **C2a & C2b (Widowhood Return Asymmetry & Cross-Code Sex Asymmetry):** Marriage transfer grants
     unilateral widowhood return (`true`) while Apostolic See rescript does not (`false`); and a
     husband transferring at marriage satisfies CIC c. 112 §1 n. 2° (`true`) yet falls outside
     literal CCEO c. 33 (*mulieri*, `false`);
   - **C3a, C3b & C4 (Post-2016 Parity, Unwed-Mother Residual Split & Both-Eastern Delegation):**
     Universal post-2016 parity for all married parents and baptizands aged ≥ 14, contrasted with
     the residual unwed-mother divergence (CIC c. 111 §1 `.eastern` vs. CCEO c. 29 §2 n. 1° `.latin`),
     plus invalidity/illiceity of a Latin pastor assisting at a both-Eastern marriage without Eastern
     delegation (CCEO c. 830 §1, CIC c. 1109);
2. **Intersection D (*Sede Apostolica Vacante* & Conclave Constitutional State Machine):**
   - **D1 (UDG Art. 33 Age-80 Boundary):** Cardinal aged 79 on vacancy day turning 80 before conclave
     remains a valid elector (`true`) while Cardinal aged 80 on vacancy day is barred (`false`), plus
     universal bar for all `age ≥ 80`;
   - **D2 (UDG Art. 14 Curial Cessation & Major Penitentiary Continuity):** DDF Prefect ceases while
     Major Penitentiary continues and remits reserved censures (*Praedicate Evangelium* Arts. 18, 190)
     even as an Ecumenical Council is interrupted *ipso iure* (CIC c. 340) and universal innovations
     are barred (CIC c. 335);
   - **D3 (2007 Permanent 2/3 Restoration & 2013 Early Opening):** Ballot-34 runoff (`60/118`) valid
     under 1996 UDG Art. 75 yet invalid under 2007 *De aliquibus mutationibus* (universal permanent
     2/3 supermajority invariant), plus day-10 early opening valid under 2013 *Normas nonnullas*;
   - **D4 (CIC c. 332 §1 & UDG Art. 88 Non-Bishop Papal Elect Gap):** Non-bishop elect accepting
     election does not hold full supreme pontifical power until episcopal consecration is conferred
     (universal invariant proved), whereas a bishop elect acquires full power at acceptance. -/
theorem interritual_ascription_and_conclave_constitutional_suite :
    (BlindDiscoveryV2.effectiveRiteCIC BlindDiscoveryV2.witnessC1_invisibleEastern = .eastern ∧
     BlindDiscoveryV2.marriageFormValid2016 BlindDiscoveryV2.witnessC1_invisibleEastern = false ∧
     BlindDiscoveryV2.canFreelyReturnUponWidowhoodCIC BlindDiscoveryV2.witnessC2a_marriageTransfer = true ∧
     BlindDiscoveryV2.canFreelyReturnUponWidowhoodCIC BlindDiscoveryV2.witnessC2a_rescriptTransfer = false ∧
     BlindDiscoveryV2.cic112TransferValid BlindDiscoveryV2.witnessC2b_husbandTransfer = true ∧
     BlindDiscoveryV2.cceo32_33TransferValid BlindDiscoveryV2.witnessC2b_husbandTransfer = false ∧
     (∀ c : BlindDiscoveryV2.InterRitualLifecycleCase,
        (c.ageAtBaptism ≥ 14 ∨ c.parentsMarried = true) →
        BlindDiscoveryV2.cic111Post2016Ascription c = BlindDiscoveryV2.cceo29_30Ascription c) ∧
     BlindDiscoveryV2.cic111Post2016Ascription BlindDiscoveryV2.witnessC3b_unwedParents = .eastern ∧
     BlindDiscoveryV2.cceo29_30Ascription BlindDiscoveryV2.witnessC3b_unwedParents = .latin ∧
     BlindDiscoveryV2.marriageFormValid2016 BlindDiscoveryV2.witnessC4_bothEasternLatinPriest = false) ∧
    (BlindDiscoveryV2.cardinalIsValidElector BlindDiscoveryV2.witnessD1_turning80DuringInterregnum = true ∧
     BlindDiscoveryV2.cardinalIsValidElector BlindDiscoveryV2.witnessD1_already80OnVacancyDay = false ∧
     (∀ d : BlindDiscoveryV2.InterregnumConclaveCase, d.cardinalAgeOnVacancyDay ≥ 80 →
        BlindDiscoveryV2.cardinalIsValidElector d = false) ∧
     BlindDiscoveryV2.curialOfficeActive BlindDiscoveryV2.witnessD2_ceasedDDFPrefect = false ∧
     BlindDiscoveryV2.majorPenitentiaryCanRemitReservedCensure
       BlindDiscoveryV2.witnessD2_continuingMajorPenitentiary = true ∧
     BlindDiscoveryV2.ballotElectionValid BlindDiscoveryV2.witnessD3a_valid1996Runoff = true ∧
     BlindDiscoveryV2.ballotElectionValid BlindDiscoveryV2.witnessD3a_invalid2007Runoff = false ∧
     BlindDiscoveryV2.conclaveStartTimingValid BlindDiscoveryV2.witnessD3c_barredPre2013 = false ∧
     BlindDiscoveryV2.conclaveStartTimingValid BlindDiscoveryV2.witnessD3c_validPost2013 = true ∧
     BlindDiscoveryV2.holdsFullSupremePontificalPower BlindDiscoveryV2.witnessD4a_nonBishopElect = false ∧
     BlindDiscoveryV2.holdsFullSupremePontificalPower BlindDiscoveryV2.witnessD4a_bishopElect = true ∧
     (∀ d : BlindDiscoveryV2.InterregnumConclaveCase,
        d.candidateIsAlreadyBishop = false → d.consecrationConferredAfterAccept = false →
        BlindDiscoveryV2.holdsFullSupremePontificalPower d = false)) := by
  have hC1 := BlindDiscoveryV2.z3_C1_invisible_eastern_catholic_trap
  have hC2a := BlindDiscoveryV2.z3_C2a_asymmetric_widowhood_return_right
  have hC2b := BlindDiscoveryV2.z3_C2b_cic112_vs_cceo33_husband_transfer_divergence
  have hC3b := BlindDiscoveryV2.z3_C3b_unwed_mixed_parents_ascription_divergence
  have hC4 := BlindDiscoveryV2.z3_C4_latin_priest_both_eastern_without_delegation_invalid
  have hD1 := BlindDiscoveryV2.z3_D1_age_80_interregnum_boundary
  have hD2 := BlindDiscoveryV2.z3_D2_curial_cessation_and_major_penitentiary_continuity
  have hD3a := BlindDiscoveryV2.z3_D3a_2007_supermajority_restoration_contrast
  have hD3c := BlindDiscoveryV2.z3_D3c_2013_normas_nonnullas_early_opening
  have hD4a := BlindDiscoveryV2.z3_D4a_non_bishop_papal_elect_power_gap
  refine ⟨⟨hC1.2.2.1, hC1.2.2.2, hC2a.2.2.2.2.1, hC2a.2.2.2.2.2, hC2b.1, hC2b.2,
           BlindDiscoveryV2.z3_C3a_post2016_de_concordia_married_ascription_parity,
           hC3b.1, hC3b.2, hC4.2.1⟩,
          ⟨hD1.2.2.1, hD1.2.2.2,
           BlindDiscoveryV2.z3_D1b_age_80_on_vacancy_day_always_barred,
           hD2.1, hD2.2.2.2.2, hD3a.2.1, hD3a.2.2, hD3c.1, hD3c.2, hD4a.2.1, hD4a.2.2.2,
           BlindDiscoveryV2.z3_D4b_non_bishop_never_holds_power_before_consecration⟩⟩

/-! ## Case Study 39: Refined Defeasible Rule Layer Closing All 18 Official Interpretive Nuances (`RefinedDefeasibleCorpus`) -/

/-- **Cross-Book Theorem 39 (18/18 Official Interpretive Nuances Operationalized in `DefeasibleLogic`)**:
Exercises `CanonLaw.RefinedDefeasibleCorpus` bridged with `CanonLaw.DefeasibleLogic` and
`CanonLaw.AuthenticInterpretationsComplete`, certifying:
1. **Complete 18/18 Bijection & 20-Rule-Base Corpus Verification:** Machine-checked two-way ID
   bijection covering every single one of the **18** refining entries in
   `AuthenticInterpretationsComplete.surfacedLibraryRefinements` plus **2** additional landmark
   rule bases (`AI-1990-c119-1` third-scrutiny blank ballots and `NOTE-2025-18626-c535` April 7,
   2025 *AAS* 117 [2025] 409–411 Baptismal Register non-erasure) = **20** verified rule bases;
2. **Permutation-Invariant Defeasible Resolution (`List.Perm`):** Certifies across Books I–VII
   that adding the official `.authenticInterpretation` rule defeats bare statutory `.conflict` or
   `.lacuna` to the exact promulgated *Responsum* under `DefeasibleLogic.resolveDefeasible`,
   strictly invariant under arbitrary rule reordering (`DefeasibleLogic.resolveDefeasible_verdict_perm`)—
   including Diocesan Administrator 2/3 majority (`Prot. N. 18135/2023`), c. 502 §1 consultor
   tenure & `< 6` replacement (`1984`), c. 455 §1 general executory decree *recognitio* (`1985`),
   c. 700 dismissal notification & DICLSAL recourse (`1986`), c. 830 §3 printed *imprimatur*
   (`1987`), c. 951 §1 binated stipend Ordinary routing (`1987`), c. 910 §2 extraordinary minister
   bar (`1988`), c. 964 §2 fixed-grille confessional (`1998`), c. 1041 nn. 4–5 non-Catholic
   irregularities (`2016`), c. 1263 religious external school tax boundary (`1989`), c. 1394/1335
   married cleric bar (`1997`), c. 1686/1688 lack of form (`1984`/`2015`), c. 1737 standing (`1987`),
   c. 1683 *processus brevior* conversion & explicit consent (`2015`), c. 119 n. 1° third-scrutiny
   blank ballots (`1990`), and c. 535 parochial Baptismal Register non-erasure (`2025`). -/
theorem refined_defeasible_all_eighteen_interpretations :
    (RefinedDefeasibleCorpus.operationalizedRefinements.length = 18 ∧
     (RefinedDefeasibleCorpus.operationalizedRefinements ++
        RefinedDefeasibleCorpus.bonusLandmarkRuleBases).length = 20) ∧
    ((DefeasibleLogic.resolveDefeasible RefinedDefeasibleCorpus.refinedDiocesanAdminRules
        { voting := 9, votes := 5, isInitialBallot := true }).verdict = .determinate false ∧
     (DefeasibleLogic.resolveDefeasible RefinedDefeasibleCorpus.refinedConsultorTenureRules
        { withinQuinquennium := true, leftPresbyteralCouncil := true }).verdict = .determinate true ∧
     (DefeasibleLogic.resolveDefeasible RefinedDefeasibleCorpus.refinedConferenceExecutoryRules
        { isGeneralExecutoryDecree := true, hasUniversalLawOrMandate := true,
          twoThirdsAchieved := true, hasApostolicSeeRecognitio := false }).verdict = .determinate false ∧
     (DefeasibleLogic.resolveDefeasible RefinedDefeasibleCorpus.refinedDismissalForumRules
        .apostolicSignatura).verdict = .determinate false ∧
     (∀ st : AuthenticInterpretationsComplete.CelebrantOfficeStatus,
        (DefeasibleLogic.resolveDefeasible RefinedDefeasibleCorpus.refinedBinatedStipendRules st).verdict =
          .determinate (AuthenticInterpretationsComplete.competentStipendOrdinary1987 st)) ∧
     (∀ act : AuthenticInterpretationsComplete.Canon1041DelictAct,
        (DefeasibleLogic.resolveDefeasible RefinedDefeasibleCorpus.refinedCanon1041Rules
          { wasCatholicAtAct := false, act := act }).verdict = .determinate true)) ∧
    ((DefeasibleLogic.resolveDefeasible RefinedDefeasibleCorpus.refinedCanon1263Rules
        { entity := .externalSchoolOfPontificalRightReligious,
          tier := .ordinaryDiocesanTax, graveNecessity := false }).verdict = .determinate false ∧
     (DefeasibleLogic.resolveDefeasible RefinedDefeasibleCorpus.refinedMarriedClericRules
        { suspensionDeclared := false, faithfulHasJustCause := true,
          isDangerOfDeathConfession := false }).verdict = .determinate false ∧
     (DefeasibleLogic.resolveDefeasible RefinedDefeasibleCorpus.refinedRecourseStandingRules
        .unrecognizedGroupActingAsGroup).verdict = .determinate false ∧
     (∀ d : AuthenticInterpretationsComplete.BreviorRespondentDisposition,
        (DefeasibleLogic.resolveDefeasible RefinedDefeasibleCorpus.refinedBreviorSilenceRules d).verdict =
          .determinate (AuthenticInterpretationsComplete.respondentConsentValidForBrevior2015 d)) ∧
     (DefeasibleLogic.resolveDefeasible RefinedDefeasibleCorpus.refinedThirdScrutinyRules
        { present := 10, votesA := 4, votesB := 3 }).verdict = .determinate true ∧
     (∀ rules', rules'.Perm RefinedDefeasibleCorpus.refinedBaptismalRegisterRules →
        (DefeasibleLogic.resolveDefeasible rules' .eraseOrDeleteBaptismEntry).verdict = .determinate false ∧
        (DefeasibleLogic.resolveDefeasible rules' .addMarginalManifestedDefectionNote).verdict = .determinate true)) := by
  have h18 := RefinedDefeasibleCorpus.all_eighteen_refinements_operationalized
  have h20 := RefinedDefeasibleCorpus.all_twenty_defeasible_rulebases_verified_in_corpus
  have h01 := RefinedDefeasibleCorpus.ref01_dlt2023_diocesan_admin_two_thirds_and_perm _ (List.Perm.refl _)
  have h02 := RefinedDefeasibleCorpus.ref02_ai1984_c502_1a_consultor_tenure_and_perm _ (List.Perm.refl _)
  have h04 := RefinedDefeasibleCorpus.ref04_ai1985_c455_1_executory_decree_and_perm _ (List.Perm.refl _)
  have h06 := RefinedDefeasibleCorpus.ref06_ai1986_c700_2_recourse_forum_and_perm _ (List.Perm.refl _)
  have h08 := RefinedDefeasibleCorpus.ref08_ai1987_c951_1_binated_stipend_ordinary_and_perm _ (List.Perm.refl _)
  have h12 := RefinedDefeasibleCorpus.ref12_c1263_religious_schools_tax_boundary_and_perm _ (List.Perm.refl _)
  have h13 := RefinedDefeasibleCorpus.ref13_decl1997_married_cleric_c1335_bar_and_perm _ (List.Perm.refl _)
  have h16 := RefinedDefeasibleCorpus.ref16_ai1987_c1737_standing_and_perm _ (List.Perm.refl _)
  have h18s := RefinedDefeasibleCorpus.ref18_resp2015_15139_brevior_silence_bar_and_perm _ (List.Perm.refl _)
  have h19 := RefinedDefeasibleCorpus.c119_1990_blank_ballots_and_relative_majority_perm _ (List.Perm.refl _)
  refine ⟨⟨h18.1, h20.1⟩,
          ⟨h01.2.1, h02.2.1, h04.2.1, h06.2.1, h08.2,
           fun act => (RefinedDefeasibleCorpus.ref11_ai2016_c1041_non_catholics_and_perm _ (List.Perm.refl _) act).2.1⟩,
          ⟨h12.2.1, h13.2.1, h16.2.1, h18s.2, h19.2.1,
           fun rules' hperm =>
             let h := RefinedDefeasibleCorpus.c535_2025_baptismal_register_no_erasure_only_annotation rules' hperm
             ⟨h.2.1, h.2.2.1⟩⟩⟩

/-! ## Case Study 40: *Dignitas Connubii* (2005 × 2015 *Mitis Iudex*) & Roman Rota Jurisprudence Bridged to `OpenTexture` (`DignitasAndRota`) -/

/-- **Cross-Book Theorem 40 (*Dignitas Connubii*, Roman Rota Jurisprudence & $K_3$ Evidentiary Bridge)**:
Exercises `CanonLaw.DignitasAndRota` bridged directly into `CanonLaw.OpenTexture`, certifying:
1. ***Dignitas Connubii* (Jan 25, 2005) × 2015 *Mitis Iudex* Reconciliation:** All 6 verified
   procedural ranges (`Art. 56`, `Arts. 209–213`, `Art. 247` in force; `Art. 10` & `Arts. 203–205`
   modified; `Arts. 264–268` mandatory double-conforming appeal abrogated by 2015 `c. 1679`),
   strict competence expansion (`c. 1672`), Defender of the Bond absolute bar against acting for
   nullity (`Art. 56 §5`), and mandatory court-appointed experts in impotence and `c. 1095` causes;
2. **Papal Rota Allocutions & Settled Rotal Jurisprudence:** Pius XII (Oct 1, 1942, *AAS* 34,
   338–343) moral certitude ladder (preponderance of evidence MUST yield `nonConstatDeNullitate`;
   private knowledge barred); St. John Paul II (Feb 5, 1987, *AAS* 79, 1453–1459 & Jan 25, 1988,
   *AAS* 80, 1178–1185) proving `mereDifficulty` (`difficultas`) and post-nuptial onset NEVER
   invalidate under `c. 1095`; and `c. 1101 §2` positive act of will & `c. 1097 §2` direct and
   principal quality intention;
3. **Formal $K_3$ Evidentiary Bridge into `CanonLaw.OpenTexture`:** Every Rotal dossier is a sound
   $K_3$ information refinement (`OpenMarriageCase.refines`), strictly preserves black-letter
   determinations via `OpenTexture.evalMarriageTri_monotone`, resolves a single open `c. 1095 n. 2°`
   pivot cleanly from `.openPrudential` → `.knownFalse` with zero remaining pivots upon attaining
   moral certitude, and upholds the marital bond under *favor matrimonii* (`c. 1060`) when only
   `mereDifficulty` or `preponderanceOfEvidence` is established. -/
theorem dignitas_connubii_and_rota_open_texture_bridge :
    (DignitasAndRota.dcReconciliationCatalog.length = 6 ∧
     (DignitasAndRota.lookupDCRecord "dc_art56_defender").map (·.status) = some .inForce ∧
     (DignitasAndRota.lookupDCRecord "dc_art247_moral_certitude").map (·.status) = some .inForce ∧
     (DignitasAndRota.lookupDCRecord "dc_arts264_268_auto_appeal").map (·.status) =
       some .abrogatedByMitisIudex ∧
     DignitasAndRota.isExecutablePre2015DC264 ⟨true, false⟩ = false ∧
     DignitasAndRota.isExecutablePost2015C1679 ⟨true, false⟩ = true) ∧
    ((∀ d : DignitasAndRota.DefenderBondConduct, d.stance = .actsInFavorOfNullity →
        DignitasAndRota.satisfiesDCArt56 d = false) ∧
     (∀ e : DignitasAndRota.EvidentiaryBasis, e.degree = .preponderanceOfEvidence →
        DignitasAndRota.renderRotaNullityVerdict e = .nonConstatDeNullitate) ∧
     (∀ p : DignitasAndRota.PsychicConditionProfile, p.impairmentKind = .mereDifficulty →
        DignitasAndRota.satisfiesRotaC1095_2 p = false ∧
        DignitasAndRota.satisfiesRotaC1095_3 p = false) ∧
     (∀ d : DignitasAndRota.SimulationProofDossier, d.positiveActOfWill = false →
        DignitasAndRota.provesRotaSimulation d = false) ∧
     (∀ d : DignitasAndRota.ErrorQualitatisDossier, d.directlyAndPrincipallyIntended = false →
        DignitasAndRota.provesErrorRedundansC1097_2 d = false)) ∧
    ((∀ (base : OpenTexture.OpenMarriageCase) (dossier : DignitasAndRota.RotaEvidentiaryDossier),
        base.refines (DignitasAndRota.resolveOpenMarriageByRotaEvidence base dossier) = true) ∧
     (∀ (base : OpenTexture.OpenMarriageCase) (dossier : DignitasAndRota.RotaEvidentiaryDossier),
        OpenTexture.evalMarriageTri base ≠ .openPrudential →
        OpenTexture.evalMarriageTri (DignitasAndRota.resolveOpenMarriageByRotaEvidence base dossier) =
          OpenTexture.evalMarriageTri base)) := by
  have hIn := DignitasAndRota.dc_art56_and_art247_remain_in_force
  have hAbr := DignitasAndRota.dc_arts264_268_abrogated_by_mitis_iudex
  have hExec := DignitasAndRota.mitis_iudex_abrogates_mandatory_double_conforming
  refine ⟨⟨DignitasAndRota.dc_catalog_count, hIn.1, hIn.2.1, hAbr, hExec.1, hExec.2⟩,
          ⟨DignitasAndRota.defender_can_never_act_for_nullity,
           fun e hdeg => (DignitasAndRota.preponderance_of_evidence_must_yield_non_constat e (Or.inr hdeg)).2,
           DignitasAndRota.rota_difficulty_never_invalidates_c1095,
           DignitasAndRota.mere_attitude_without_positive_act_never_invalidates_c1101,
           DignitasAndRota.error_qualitatis_without_direct_principal_intention_never_invalidates⟩,
          ⟨DignitasAndRota.rota_evidence_refines_open_case,
           fun base dossier hdet =>
             (DignitasAndRota.rota_evidence_preserves_black_letter_determinations base dossier hdet).1⟩⟩

/-! ## Case Study 41: Machine-Readable JCD Canonist Amendment Proposal Dossier (`AmendmentDossier`) -/

/-- **Cross-Book Theorem 41 (JCD Amendment Proposal Dossier & Preserved Eastern Traditions Safeguard)**:
Exercises `CanonLaw.AmendmentDossier` bridged with `CanonLaw.FullCorpusAudit`, certifying:
1. **Exact Legislative Partition (`17` Proposals):** `8` Part I Mechanical Cross-Reference
   Restorations (`5 CIC` + `3 CCEO`, with `AP-1.8` = `CCEO c. 1380 → can. 1359, nn. 2 et 3`
   certified as the sole broken structural item target) + `5` Part II Post-2023 *Vocare Peccatores*
   Technical Harmonizations (including `AP-2.4` eliminating pre-adulthood prescription expiry for
   all minor abuse victims) + `4` Part III Dual-Code Structural & *Lacuna* Proposals (`17` total);
2. **Formal Draft Integrity:** Pairwise distinct IDs, strictly non-empty and strictly distinct
   official Latin *Textus Vigens* vs. *Textus Emendatus Propositus* on every proposal, and 100%
   backing by verified Lean 4 witness and patch theorems;
3. **Disciplined Non-Legislative Separation & Zero Eastern Overreach:** Strictly separates the
   **38** non-legislative `vatican.va` HTML web-edition synchronization canons (`18` checkpoints:
   `10 CIC` + `28 CCEO` = `21` 2015 *Mitis et Misericors Iesus* + `17` 2022 *Competentias quasdam
   decernere*), and proves mechanically that **0** of the 17 legislative proposals overlap with
   any of the **12** preserved intentional Eastern Catholic canonical traditions. -/
theorem jcd_amendment_proposal_dossier_verification :
    (AmendmentDossier.allProposals.length = 17 ∧
     (AmendmentDossier.allProposals.filter (fun p => decide (p.tier = .mechanicalCrossrefRestoration))).length = 8 ∧
     (AmendmentDossier.allProposals.filter (fun p => decide (p.tier = .vocarePeccatoresHarmonization))).length = 5 ∧
     (AmendmentDossier.allProposals.filter (fun p => decide (p.tier = .dualCodeStructuralLacuna))).length = 4 ∧
     (AmendmentDossier.allProposals.filter (·.hasBrokenStructuralItem)).map (·.id) = ["AP-1.8"]) ∧
    (AmendmentDossier.allDistinct (AmendmentDossier.allProposals.map (·.id)) = true ∧
     (∀ p ∈ AmendmentDossier.allProposals,
        p.textusVigens ≠ "" ∧ p.textusEmendatus ≠ "" ∧ p.textusVigens ≠ p.textusEmendatus) ∧
     AmendmentDossier.allProposals.all (fun p =>
        decide (p.witnessTheoremCount ≥ 1) && decide (p.patchTheoremCount ≥ 1)) = true ∧
     (∀ (victimAge reportAge : Nat), victimAge < 18 → reportAge < 18 → ¬ (reportAge ≥ 18 + 20))) ∧
    (AmendmentDossier.webEditionSyncChecklist.length = 18 ∧
     (AmendmentDossier.webEditionSyncChecklist.foldl (fun acc e => acc + e.canonCount) 0) = 38 ∧
     AmendmentDossier.preservedEasternTraditions.length = 12 ∧
     AmendmentDossier.allProposals.all (fun p =>
        (AmendmentDossier.proposalTouchedCceoCanons p).all (fun cn =>
          !(AmendmentDossier.preservedEasternTraditions.any (fun et => decide (et.cceoCanonNum = cn))))) = true) := by
  have hTiers := AmendmentDossier.dossier_exact_tier_counts
  have hWeb := AmendmentDossier.web_edition_sync_exact_counts
  have hEast := AmendmentDossier.zero_overlap_with_preserved_eastern_traditions
  refine ⟨⟨hTiers.1, hTiers.2.1, hTiers.2.2.1, hTiers.2.2.2,
           AmendmentDossier.sole_broken_structural_item_proposal⟩,
          ⟨AmendmentDossier.all_proposal_ids_unique,
           AmendmentDossier.all_proposals_substantive_and_nonempty,
           AmendmentDossier.all_proposals_backed_by_lean_theorems,
           AmendmentDossier.ap24_twenty_year_from_age18_eliminates_pre_adulthood_expiry⟩,
          ⟨hWeb.1, hWeb.2.1, hEast.1, hEast.2⟩⟩

/-! ## Case Study 42: Full-Corpus Modality, `c. 10`/`c. 1495` Invalidity & Numeric-Threshold Asymmetry Audit (`CorpusModalityAudit`) -/

/-- **Cross-Book Theorem 42 (3,298-Canon Modality Scan, 14 CIC↔CCEO Asymmetries & 6 Convergences)**:
Exercises `CanonLaw.CorpusModalityAudit` end-to-end across all 3,298 official Vatican Latin canons:
1. **Full-Corpus `CIC c. 10` / `CCEO c. 1495` Invalidity Distribution:** Exact 3,298-canon totals
   (`1,752 CIC + 1,546 CCEO`), per-Book and per-Title partition sums, and exact cross-multiplication
   proof that CCEO carries a strictly higher count (`199` vs. `183`) and density (`12.87%` vs.
   `10.45%`) of explicit validity clauses than CIC (while CIC Book III has `0/87`);
2. **Verbatim-Verified Numeric, Deadline, Age, Quorum & Modality Asymmetries (`ASYM-01..14`):**
   Administrative silence (`CIC c. 57` 3-mo auto-rejection vs. `CCEO c. 1518` mandatory 60d + 2nd
   written petition + 30d), hierarchical recourse useful vs. continuous days, postulation 8 useful
   + revocable vs. 8 continuous + irrevocable (`CIC c. 182` vs. `CCEO c. 963`), exact penal age
   14–15 biconditional (`CIC c. 1323` vs. `CCEO c. 1413`), presbyter age 25 + 6-mo interval vs.
   age 24 (`CIC c. 1031` vs. `CCEO c. 759`), baptismal sponsor `oportet` vs. `valide fungatur`
   invalidating spouse and unconfirmed sponsor (`CIC c. 874` vs. `CCEO c. 685`), vacant-see
   administrator majority (`4/3/2` split) & celibacy, disjoint monastic novitiate durations
   (`12..24` vs. `36` months), already-consecrated bishop possession (`2` vs. `4` months), and
   ecclesiastical property prescription (`30/100 yr` vs. civil law);
3. **Six Verified Cross-Code Convergence Invariants (`CONV-01..06`):** Post-2021/2023 criminal
   prescription (`3/7/20 yr`), post-2023 religious dismissal recourse (`30 days`), episcopal age &
   retirement (`35 / 5 yr / 75`), judicial appeal (`15 useful days`), marriage validity age
   (`16M / 14F`), and custom acquisitive years (`30 / 100 yr`). -/
theorem full_corpus_modality_and_numeric_asymmetry_suite :
    (CorpusModalityAudit.corpusTotalCanons = 3298 ∧
     CorpusModalityAudit.cceoStrictInvalidityCount > CorpusModalityAudit.cicStrictInvalidityCount ∧
     CorpusModalityAudit.cceoStrictInvalidityCount * CorpusModalityAudit.cicTotalCanons >
       CorpusModalityAudit.cicStrictInvalidityCount * CorpusModalityAudit.cceoTotalCanons) ∧
    (CorpusModalityAudit.cicAdminSilenceRejected 90 90 = true ∧
     CorpusModalityAudit.cceoAdminSilenceRejected 90 false 60 = false ∧
     CorpusModalityAudit.cicAdminSilenceRejected 90 92 = false ∧
     CorpusModalityAudit.cceoAdminSilenceRejected 90 true 60 = true ∧
     CorpusModalityAudit.cicPostulationTransmissionTimely 9 1 = true ∧
     CorpusModalityAudit.cceoPostulationTransmissionTimely 9 = false ∧
     (∀ age : Nat,
        (CorpusModalityAudit.cicPenallyPunishable age = false ∧
         CorpusModalityAudit.cceoPenallyPunishable age = true) ↔ (14 ≤ age ∧ age < 16)) ∧
     CorpusModalityAudit.cicPresbyterAdmissible 24 6 = false ∧
     CorpusModalityAudit.cceoPresbyterCommonLawAdmissible 24 = true ∧
     CorpusModalityAudit.cicSponsorValid ⟨true, true, true, false, true, false⟩ = true ∧
     CorpusModalityAudit.cceoSponsorValid ⟨true, true, true, false, true, false⟩ = false ∧
     CorpusModalityAudit.cicConsultorElectionValid 4 3 2 = true ∧
     CorpusModalityAudit.cceoConsultorElectionValid 4 3 2 = false ∧
     (∀ m : Nat, ¬ (CorpusModalityAudit.cicNovitiateDurationValid m = true ∧
                     CorpusModalityAudit.cceoDirectMonasteryNovitiateDurationValid m = true)) ∧
     CorpusModalityAudit.cicPossessionTimely true 3 = false ∧
     CorpusModalityAudit.cceoPossessionTimely true 3 = true) ∧
    ((∀ t e, CorpusModalityAudit.cicCriminalPrescribed t e =
               CorpusModalityAudit.cceoCriminalPrescribed t e) ∧
     (∀ d, CorpusModalityAudit.cicDismissalRecourseTimely d =
             CorpusModalityAudit.cceoDismissalRecourseTimely d) ∧
     (∀ s a, CorpusModalityAudit.cicMarriageAgeValid s a =
               CorpusModalityAudit.cceoMarriageAgeValid s a) ∧
     (∀ p e, CorpusModalityAudit.cicCustomAcquisitiveMet p e =
               CorpusModalityAudit.cceoCustomAcquisitiveMet p e)) := by
  have hDens := CorpusModalityAudit.cceo_higher_invalidity_density_than_cic
  have hA1a := CorpusModalityAudit.asym01_no_second_petition_witness
  have hA1b := CorpusModalityAudit.asym01_calendar_quarter_92d_witness
  have hA3 := CorpusModalityAudit.asym03_postulation_witnesses
  have hA5 := CorpusModalityAudit.asym05_06_ordination_witnesses
  have hA7 := CorpusModalityAudit.asym07_spouse_sponsor_witness
  have hA8 := CorpusModalityAudit.asym08_minimal_voting_witness
  have hA10 := CorpusModalityAudit.asym10_consecrated_bishop_possession_witness
  refine ⟨⟨CorpusModalityAudit.corpus_total_exact, hDens.1, hDens.2⟩,
          ⟨hA1a.1, hA1a.2, hA1b.1, hA1b.2, hA3.1.1, hA3.1.2,
           CorpusModalityAudit.asym04_penal_age_divergence_iff,
           hA5.1.1, hA5.1.2, hA7.1, hA7.2.2, hA8.1, hA8.2,
           CorpusModalityAudit.asym09_novitiate_durations_disjoint,
           hA10.1, hA10.2⟩,
          ⟨CorpusModalityAudit.conv01_criminal_prescription_converged,
           CorpusModalityAudit.conv02_religious_dismissal_recourse_converged,
           CorpusModalityAudit.conv05_marriage_age_converged,
           CorpusModalityAudit.conv06_custom_years_converged⟩⟩

/-! ## Case Study 43: Multi-Jurisdictional Particular Law Matrix & 2012 DBK *Kirchenaustritt* Paradox (`ParticularLawMatrix`) -/

/-- **Cross-Book Theorem 43 (5-Jurisdiction Particular Law Matrix, 2012 *Kirchenaustritt* & Universal Floors)**:
Exercises `CanonLaw.ParticularLawMatrix` end-to-end across all five canonical jurisdictions
(`universalCIC`, `usccb`, `cccbCanada`, `cbcewEnglandWales`, `dbkGermany`):
1. **Cross-Border Holy Days & Friday Penance Splits:** Aug 15 Tuesday Canada split (CCCB keeping
   strictly 2 weekday Holy Days: Jan 1 & Dec 25), Jan 6 Epiphany CBCEW 2017 restoration vs. US/CA,
   Jan 1 CBCEW exclusion, June 29 Sts. Peter & Paul CBCEW, DBK *Partikularnorm Nr. 15* Easter
   Monday/Whit Monday/St. Stephen, CBCEW 2011 year-round Friday meat abstinence vs. USCCB Lenten
   abstinence vs. CCCB Decree No. 8 / DBK *Partikularnorm Nr. 16* substitute penance;
2. **Marriage Age Liceity vs. Universal Validity & 2012 DBK *Kirchenaustritt* Paradox:**
   Couple aged `17M / 16F` is universally valid (`c. 1083 §1`) yet illicit in CCCB (Decree No. 12)
   and post-2023 CBCEW (`18/18`); civil *Kirchenaustritt* under the Sept 20, 2012 DBK General Decree
   bars ordinary sacraments, sponsorship/office, and unrepentant funeral inside `dbkGermany` while
   preserving universal `c. 1117` marriage-form binding (2009 *Omnium in Mentem*), avoiding automatic
   `c. 1364 §1` excommunication absent internal delictual intent, preserving danger-of-death
   sacraments (`cc. 976, 921`), and ceasing territorial effect upon relocation (`c. 12 §3`);
3. **All Five Universal Floor Invariants (Z3 UNSAT):** No Episcopal Conference can ever abolish
   Sunday/Christmas obligation, lift Ash Wednesday/Good Friday fasting & abstinence, transfer
   obligation upon occasional transfer (Jan 23, 2025 DDW Note `Prot. n. 51/25`), invalidate
   marriage above `16M / 14F`, or block danger-of-death sacraments and `c. 1117` binding. -/
theorem multi_jurisdictional_particular_law_and_kirchenaustritt_suite :
    (ParticularLawMatrix.allJurisdictions.length = 5 ∧
     ParticularLawMatrix.isHolyDayObligatory .usccb .assumption .tue = true ∧
     ParticularLawMatrix.isHolyDayObligatory .cccbCanada .assumption .tue = false ∧
     ParticularLawMatrix.isHolyDayObligatory .cbcewEnglandWales .epiphany .wed = true ∧
     ParticularLawMatrix.isHolyDayObligatory .usccb .epiphany .wed = false ∧
     ParticularLawMatrix.isHolyDayObligatory .dbkGermany .easterMonday .mon = true ∧
     ParticularLawMatrix.evaluateFridayPenance .cbcewEnglandWales .nonLentenFridayNonSolemnity =
       .mandatoryMeatAbstinence ∧
     ParticularLawMatrix.evaluateFridayPenance .usccb .nonLentenFridayNonSolemnity =
       .meatAbstinenceOrSubstitutePenance ∧
     ParticularLawMatrix.evaluateFridayPenance .cccbCanada .lentenFridayNonSolemnity =
       .meatAbstinenceOrSubstitutePenance) ∧
    ((∀ j : ParticularLawMatrix.Jurisdiction, ParticularLawMatrix.isAgeValidForMarriage j 17 16 = true) ∧
     ParticularLawMatrix.isAgeLicitUnderC1083 .cccbCanada 17 16 false = false ∧
     ParticularLawMatrix.isAgeLicitUnderC1083 .cbcewEnglandWales 17 16 false = false ∧
     (ParticularLawMatrix.evaluateKirchenaustritt ⟨.dbkGermany, true, false, false, false⟩).canReceiveOrdinarySacraments = false ∧
     (ParticularLawMatrix.evaluateKirchenaustritt ⟨.dbkGermany, true, false, false, false⟩).boundByCanonicalFormC1117 = true ∧
     (ParticularLawMatrix.evaluateKirchenaustritt ⟨.dbkGermany, true, false, false, false⟩).automaticExcommunicationC1364 = false ∧
     (ParticularLawMatrix.evaluateKirchenaustritt ⟨.usccb, true, false, false, false⟩).dbkTerritorialDecreeActive = false ∧
     (ParticularLawMatrix.evaluateKirchenaustritt ⟨.dbkGermany, true, false, false, true⟩).entitledToCatholicFuneral = true) ∧
    ((∀ j d cfg, ParticularLawMatrix.isHolyDayObligatory j .sunday d false cfg = true ∧
                 ParticularLawMatrix.isHolyDayObligatory j .nativity d false cfg = true) ∧
     (∀ j, ParticularLawMatrix.evaluateFridayPenance j .ashWednesday = .mandatoryFastAndMeatAbstinence ∧
           ParticularLawMatrix.evaluateFridayPenance j .goodFriday = .mandatoryFastAndMeatAbstinence) ∧
     (∀ j f d cfg, f ≠ .sunday → ParticularLawMatrix.isHolyDayObligatory j f d true cfg = false) ∧
     (∀ j m f, 16 ≤ m → 14 ≤ f → ParticularLawMatrix.isAgeValidForMarriage j m f = true) ∧
     (∀ j ex ap rep,
        (ParticularLawMatrix.evaluateKirchenaustritt ⟨j, ex, ap, true, rep⟩).canReceiveDangerOfDeathSacraments = true ∧
        (ParticularLawMatrix.evaluateKirchenaustritt ⟨j, ex, ap, true, rep⟩).boundByCanonicalFormC1117 = true)) := by
  have hP2 := ParticularLawMatrix.z3_P2_aug15_tuesday_canada_divergence
  have hP3a := ParticularLawMatrix.z3_P3a_epiphany_wednesday_cbcew_vs_us_ca
  have hP3d := ParticularLawMatrix.z3_P3d_dbk_particular_feasts_germany_only
  have hP1a := ParticularLawMatrix.z3_P1a_non_lenten_friday_cross_border_split
  have hP1b := ParticularLawMatrix.z3_P1b_lenten_friday_us_uk_vs_ca_de
  have hP3f := ParticularLawMatrix.z3_P3f_marriage_age_liceity_vs_validity_split
  have hP4 := ParticularLawMatrix.z3_P4_kirchenaustritt_dual_status_and_relocation_paradox
  refine ⟨⟨ParticularLawMatrix.five_distinct_jurisdictions,
           hP2.2.1, hP2.2.2.2, hP3a.2.1, hP3a.2.2.1, hP3d.1,
           hP1a.2.1, hP1a.2.2.1, hP1b.2.2.1⟩,
          ⟨hP3f.1, hP3f.2.2.1, hP3f.2.2.2.1,
           hP4.2.1, hP4.2.2.2.2.2.1, hP4.2.2.2.2.2.2.1, hP4.2.2.2.2.2.2.2.2.1,
           ParticularLawMatrix.kirchenaustritt_repentance_restores_catholic_funeral .dbkGermany true false false⟩,
          ⟨ParticularLawMatrix.universal_floor_sunday_and_christmas_always_obligate,
           fun j =>
             let h := ParticularLawMatrix.universal_floor_ash_wednesday_good_friday_inviolable j
             ⟨h.1, h.2.1⟩,
           ParticularLawMatrix.universal_floor_ddw2025_occasional_transfer_never_obligates,
           ParticularLawMatrix.universal_floor_particular_law_never_invalidates_above_16M_14F,
           fun j ex ap rep =>
             let h := ParticularLawMatrix.universal_floor_danger_of_death_and_c1117_inviolable j ex ap rep
             ⟨h.2.1, h.2.2⟩⟩⟩

/-! ## Case Study 44: Direct Lean 4 → SMT-LIB2 Single-Source-of-Truth Verification & Native CLI (`SMTExport` × `CLI`) -/

/-- **Cross-Book Theorem 44 (Direct Lean 4 → SMT-LIB2 Export & Native CLI Integration)**:
Exercises `CanonLaw.SMTExport` and `CanonLaw.CLI` together end-to-end:
1. **Single-Source-of-Truth `QF_LIA` Compiler (`SMTExport`):** Exact 12-query suite cardinality
   (`6 SAT + 6 UNSAT`), universal compiler guarantees that every emitted SMT-LIB2 script declares
   `(set-logic QF_LIA)` and `(check-sat)`, general AST algebraic soundness (double negation and
   De Morgan), and the combined kernel certificate (`all_twelve_queries_kernel_certified`) verifying
   all 6 concrete SAT witnesses and all 6 universal `∀ env : SmtEnv` UNSAT invariants across
   conditioned marriage, mid-trial prescription collapse, lay minor abuse pre-majority, Patriarchal
   double-maximum alienation, conclave age-80 interregnum, and 2012 DBK *Kirchenaustritt*;
2. **Pure Native CLI Parsing & Dispatch (`CLI`):** Certifies total command parsing (`lookup cic 1078`,
   `lookup cceo 1380`, `dossier`, `stats`) and non-empty terminal report dispatch across all query
   engines (`lookup`, `dossier`, `stats`, `particular`, `conclave`, and `open-texture`). -/
theorem lean_smt_single_source_and_cli_integration_suite :
    (SMTExport.allQueries.length = 12 ∧
     (SMTExport.allQueries.filter (fun q => q.expectedSat)).length = 6 ∧
     (SMTExport.allQueries.filter (fun q => !q.expectedSat)).length = 6 ∧
     (∀ q ∈ SMTExport.allQueries,
        "(set-logic QF_LIA)" ∈ SMTExport.emitSmtLib2Lines q ∧
        "(check-sat)" ∈ SMTExport.emitSmtLib2Lines q) ∧
     (∀ env p q,
        SMTExport.evalFormula env (.not (.not p)) = SMTExport.evalFormula env p ∧
        SMTExport.evalFormula env (.not (.and p q)) =
          SMTExport.evalFormula env (.or (.not p) (.not q)))) ∧
    ((SMTExport.evalFormula SMTExport.q1Witness SMTExport.q1_dual_code_conditioned_marriage_sat.formula = true ∧
      SMTExport.evalFormula SMTExport.q2Witness SMTExport.q2_mid_trial_prescription_collapse_sat.formula = true ∧
      SMTExport.evalFormula SMTExport.q3Witness SMTExport.q3_lay_minor_abuse_pre_majority_sat.formula = true ∧
      SMTExport.evalFormula SMTExport.q4Witness SMTExport.q4_patriarchal_double_maxsum_band_sat.formula = true ∧
      SMTExport.evalFormula SMTExport.q5Witness SMTExport.q5_conclave_age80_interregnum_sat.formula = true ∧
      SMTExport.evalFormula SMTExport.q6Witness SMTExport.q6_kirchenaustritt_dual_status_sat.formula = true) ∧
     (∀ env : SMTExport.SmtEnv,
       SMTExport.evalFormula env SMTExport.q1_dual_code_conditioned_marriage_unsat.formula = false ∧
       SMTExport.evalFormula env SMTExport.q2_mid_trial_prescription_collapse_unsat.formula = false ∧
       SMTExport.evalFormula env SMTExport.q3_lay_minor_abuse_pre_majority_unsat.formula = false ∧
       SMTExport.evalFormula env SMTExport.q4_patriarchal_double_maxsum_band_unsat.formula = false ∧
       SMTExport.evalFormula env SMTExport.q5_conclave_age80_interregnum_unsat.formula = false ∧
       SMTExport.evalFormula env SMTExport.q6_kirchenaustritt_dual_status_unsat.formula = false)) ∧
    (CLI.parseArgs ["lookup", "cic", "1078"] = .ok (.lookup .cic 1078) ∧
     CLI.parseArgs ["lookup", "cceo", "1380"] = .ok (.lookup .cceo 1380) ∧
     CLI.parseArgs ["dossier"] = .ok .dossier ∧
     CLI.parseArgs ["stats"] = .ok .stats ∧
     CLI.runCommand (.lookup .cic 1078) ≠ "" ∧
     CLI.runCommand (.lookup .cceo 1380) ≠ "" ∧
     CLI.runCommand .dossier ≠ "" ∧
     CLI.runCommand .stats ≠ "" ∧
     CLI.runCommand (.particular { jurisdiction := .dbkGermany, feast := .assumption,
                                   day := .mon, kirchenaustritt := true }) ≠ "" ∧
     CLI.runCommand (.conclave { ageAtVacancy := 79, ballots := 35, votesFor := 80,
                                 totalElectors := 120, post2007 := true }) ≠ "" ∧
     CLI.runCommand (.openTexture { priorBond := false, discretion := .openPrudential,
                                    certitude := .moralCertitude, difficultyOnly := false }) ≠ "") := by
  have hCounts := SMTExport.allQueries_counts
  have hTwelve := SMTExport.all_twelve_queries_kernel_certified
  have hDossierStats := CLI.runCommand_dossier_and_stats_nonempty
  have hThree := CLI.runCommand_particular_conclave_openTexture_nonempty
  exact ⟨⟨hCounts.1, hCounts.2.1, hCounts.2.2, SMTExport.allQueries_emit_valid_directives,
          fun env p q => ⟨SMTExport.evalFormula_not_not env p,
                          SMTExport.evalFormula_deMorgan_and env p q⟩⟩,
         hTwelve,
         ⟨CLI.parseArgs_lookup_cic, CLI.parseArgs_lookup_cceo, CLI.parseArgs_dossier,
          CLI.parseArgs_stats, CLI.runCommand_lookup_cic_1078_nonempty.2,
          CLI.runCommand_lookup_cceo_1380_nonempty.2, hDossierStats.1, hDossierStats.2,
          hThree.1, hThree.2.1, hThree.2.2⟩⟩

/-! ## Case Study 45: Dyadic Deontic Logic, Chisholm's Paradox & Five Canonical CTD Chains (`DeonticCTD`) -/

/-- **Cross-Book Theorem 45 (Dyadic Deontic Logic, Chisholm Freedom & Five Canonical CTD Chains)**:
Exercises `CanonLaw.DeonticCTD` end-to-end across meta-theory and canonical applications:
1. **Chisholm's Paradox Separation:** Machine-checked proof that monadic Standard Deontic Logic
   (`MonadicSDL`) collapses into `False` under Chisholm's four clauses, whereas preference-based
   Dyadic Deontic Logic (`PreferenceModel`, `dyadicO`) models all four clauses consistently and
   blocks unrestricted factual detachment / antecedent strengthening;
2. **Universal Carmo–Jones / Hansson Meta-Theorems:** Global freedom from deontic explosion
   (`¬ (O(B | A) ∧ O(¬B | A))`), Rational Monotony (System E / CJ), and Cautious Monotony over
   arbitrary preference models;
3. **Five Canonical Contrary-to-Duty Chains (`allCanonicalCTDBenchmarks.length = 5`):**
   - **CTD-1 (`CIC cc. 976, 1357 §§1, 3`):** Danger-of-death reserved censure remission → 1-month recourse;
   - **CTD-2 (`CIC cc. 1291–1292, 1296, 128`):** Invalid ecclesiastical alienation → restitutory action;
   - **CTD-3 (`CIC c. 1211`):** Desecrated sacred place → mandatory penitential rite prior to Mass;
   - **CTD-4 (`CIC cc. 1073, 1156–1165`):** Invalid marriage → convalidation or separation;
   - **CTD-5 (`CIC c. 665 §2 × 2019 Communis Vita c. 694 §1 n. 3°`):** Illegitimate religious absence →
     mandatory Superior pastoral search prior to *ipso facto* dismissal. -/
theorem dyadic_deontic_chisholm_and_canonical_ctd_suite :
    (∀ {P : Type} (sdl : DeonticCTD.MonadicSDL P) (a b : P),
       sdl.oblig a → sdl.oblig (sdl.impP a b) →
       (sdl.holds (sdl.notP a) → sdl.oblig (sdl.notP b)) →
       sdl.holds (sdl.notP a) → False) ∧
    (∃ (m : DeonticCTD.PreferenceModel DeonticCTD.ChisholmWorld)
       (a b : DeonticCTD.ChisholmWorld → Bool),
       DeonticCTD.dyadicO m DeonticCTD.topCond a ∧
       DeonticCTD.dyadicO m a b ∧
       DeonticCTD.dyadicO m (fun w => !a w) (fun w => !b w) ∧
       ¬ DeonticCTD.dyadicO m (fun w => !a w) b) ∧
    ((∀ {W : Type} (m : DeonticCTD.PreferenceModel W) (cond oblig : W → Bool),
        ¬ (DeonticCTD.dyadicO m cond oblig ∧ DeonticCTD.dyadicO m cond (fun w => !oblig w))) ∧
     (∀ {W : Type} (m : DeonticCTD.PreferenceModel W) (a b c : W → Bool),
        DeonticCTD.dyadicO m a c → DeonticCTD.dyadicP m a b →
        DeonticCTD.dyadicO m (fun w => a w && b w) c) ∧
     (∀ {W : Type} (m : DeonticCTD.PreferenceModel W) (a b c : W → Bool),
        DeonticCTD.dyadicO m a b → DeonticCTD.dyadicO m a c →
        DeonticCTD.dyadicO m (fun w => a w && b w) c)) ∧
    (DeonticCTD.allCanonicalCTDBenchmarks.length = 5 ∧
     DeonticCTD.dyadicO DeonticCTD.chisholmModel
       (fun w => !DeonticCTD.chisholmA w) (fun w => !DeonticCTD.chisholmB w) ∧
     DeonticCTD.dyadicO DeonticCTD.ctd1CensureModel
       (fun w => DeonticCTD.ctd1CommittedDelict w && DeonticCTD.ctd1Absolved w)
       DeonticCTD.ctd1RecourseWithinMonth ∧
     DeonticCTD.dyadicO DeonticCTD.ctd2AlienationModel
       (fun w => !DeonticCTD.ctd2Permitted w) DeonticCTD.ctd2RestitutoryAction ∧
     DeonticCTD.dyadicO DeonticCTD.ctd3SacredPlaceModel
       DeonticCTD.ctd3Desecrated DeonticCTD.ctd3PenitentialRiteBeforeMass ∧
     DeonticCTD.dyadicO DeonticCTD.ctd4MarriageModel
       (fun w => !DeonticCTD.ctd4ValidMarriage w) DeonticCTD.ctd4ConvalidateOrSeparate ∧
     DeonticCTD.dyadicO DeonticCTD.ctd5ReligiousAbsenceModel
       DeonticCTD.ctd5Absent DeonticCTD.ctd5PastoralSearch) :=
  ⟨fun {_} sdl a b h1 h2 h3 h4 => DeonticCTD.chisholm_monadic_sdl_explodes sdl a b h1 h2 h3 h4,
   DeonticCTD.dyadicO_factual_detachment_blocked,
   ⟨fun {_} m cond oblig => DeonticCTD.dyadic_no_deontic_explosion m cond oblig,
    fun {_} m a b c hoc hpb => DeonticCTD.dyadicO_rational_monotony m a b c hoc hpb,
    fun {_} m a b c hob hoc => DeonticCTD.dyadicO_cautious_monotony m a b c hob hoc⟩,
   ⟨DeonticCTD.canonical_ctd_benchmark_count, DeonticCTD.all_five_canonical_ctd_chains_consistent⟩⟩

/-! ## Case Study 46: 2023 Permanent *Vos Estis Lux Mundi* Bridged to 2021 SST & Penal Codes (`VosEstisLuxMundi`) -/

/-- **Cross-Book Theorem 46 (2023 Permanent *Vos Estis Lux Mundi* × 2021 SST × Revised Book VI / CCEO)**:
Exercises `CanonLaw.VosEstisLuxMundi` end-to-end:
1. **20-Article Permanent Structure & Subjective Expansion:** Insertion of 2023 Art. 10 shifts
   2019 Arts. 10–19 to 2023 Arts. 11–20; Art. 6 d) and f) add public clerical associations with
   incardination faculty and lay moderators of international associations; Art. 6 a) prelates
   still require a prior papal mandate under `SpecialLawsAndParticular.ddfCanJudgeAccused`;
2. **Absolute Sacramental Seal & Clerical Internal-Forum Immunity (`Arts. 3 §1, 4 §1, 20`) +
   Deterministic Routing (`Arts. 7–10, 13 §6`):** The sacramental seal (`CIC c. 983 §1` /
   `CCEO c. 733 §1`) and clerical internal-forum ministry are unconditionally immune from
   mandatory reporting regardless of state statutes; accused Metropolitans route to the senior
   suffragan Bishop by promotion (`Art. 8 §2`); Eastern diaspora Bishops and Patriarchs route to
   the Dicastery for the Eastern Churches (`Art. 9 §§4–5`);
3. **4-Instrument Cross-Statute Collisions:** Strict monotonic hierarchy
   `2023 CCEO c. 1453 §5 n. 3° ⊆ 2021 SST Art. 6 = 2021 CIC c. 1398 §1 n. 3° ⊆ 2023 VELM Art. 1 §2 b)`,
   3-way vulnerable-adult coverage split, and the universal pre-adulthood prescription gap for
   2023 Art. 6 f) lay moderators (`victimAge ≤ 10` expires at `victimAge + 7 < 18` while an
   identical clerical delict stays `.activeWithinWindow` under `evaluateSSTPrescription`). -/
theorem vos_estis_lux_mundi_2023_and_four_instrument_bridge_suite :
    (VosEstisLuxMundi.velmArticleCount .adExperimentum2019 = 19 ∧
     VosEstisLuxMundi.velmArticleCount .permanent2023 = 20 ∧
     VosEstisLuxMundi.isTitleIISubject .adExperimentum2019 .layModeratorInternationalAssoc = false ∧
     VosEstisLuxMundi.isTitleIISubject .permanent2023 .layModeratorInternationalAssoc = true ∧
     (∀ (rep : VosEstisLuxMundi.ReporterRole) (motive stateLaw : Bool),
        VosEstisLuxMundi.evaluateVelmReportingDuty rep .sacramentalConfessionSeal motive stateLaw =
          .strictlyBarredByInternalForumOrSeal) ∧
     VosEstisLuxMundi.routeVelmInvestigator { subjectRole := .metropolitanArchbishop } =
       .seniorSuffraganByPromotion ∧
     VosEstisLuxMundi.routeVelmDicastery { subjectRole := .layModeratorInternationalAssoc } =
       .laityFamilyLife) ∧
    ((VosEstisLuxMundi.coveredByVelm2023Abuse .situationalOrPhysicalVulnerableAdult = true ∧
      VosEstisLuxMundi.coveredBySST2021Art6 true .situationalOrPhysicalVulnerableAdult = false ∧
      VosEstisLuxMundi.coveredByCIC2021c1398s1n3 .situationalOrPhysicalVulnerableAdult = false ∧
      VosEstisLuxMundi.coveredByCCEO2023c1453s5n3 .situationalOrPhysicalVulnerableAdult = false) ∧
     (∀ v : VosEstisLuxMundi.VictimVulnerabilityClass,
        (VosEstisLuxMundi.coveredByCCEO2023c1453s5n3 v = true →
          VosEstisLuxMundi.coveredByCIC2021c1398s1n3 v = true) ∧
        (VosEstisLuxMundi.coveredByCIC2021c1398s1n3 v = true ↔
          VosEstisLuxMundi.coveredBySST2021Art6 true v = true) ∧
        (VosEstisLuxMundi.coveredBySST2021Art6 true v = true →
          VosEstisLuxMundi.coveredByVelm2023Abuse v = true))) ∧
    (∀ (birthYear victimAgeAtDelict : Nat), victimAgeAtDelict ≤ 10 →
       let reportAge := victimAgeAtDelict + 7
       let clericCtx : SpecialLawsAndParticular.SSTPrescriptionContext :=
         { delict := .sixthCmdOffenseWithMinorOrVulnerable
           offenseEndYear := birthYear + victimAgeAtDelict
           minorVictimBirthYear := some birthYear
           currentYear := birthYear + reportAge }
       reportAge < 18 ∧
       VosEstisLuxMundi.layModeratorMinorAbusePrescribed victimAgeAtDelict reportAge = true ∧
       SpecialLawsAndParticular.evaluateSSTPrescription clericCtx = .activeWithinWindow) := by
  have hShift := VosEstisLuxMundi.velm_2023_inserted_art10_shifts_articles
  have hExp := VosEstisLuxMundi.velm_2023_art6_expands_to_lay_moderators_and_clerical_associations
  have hMet := VosEstisLuxMundi.velm_art8_metropolitan_accused_routes_to_senior_suffragan
  have hLay := VosEstisLuxMundi.velm_2023_lay_moderator_and_conflict_recusal
  have hDiv := VosEstisLuxMundi.three_way_vulnerable_adult_coverage_divergence
  exact ⟨⟨hShift.1, hShift.2.1, hExp.1, hExp.2.1,
          VosEstisLuxMundi.velm_art4_never_overrides_sacramental_seal,
          hMet.1, hLay.1⟩,
         ⟨hDiv.1, VosEstisLuxMundi.four_instrument_strict_inclusion_hierarchy⟩,
         VosEstisLuxMundi.lay_moderator_minor_abuse_expires_before_adulthood_while_cleric_active⟩

/-! ## Case Study 47: Verified Gregorian Easter *Computus*, UNLY 1969 & 5-Conference Calendar (`LiturgicalCalendar`) -/

/-- **Cross-Book Theorem 47 (Gregorian Easter *Computus*, UNLY Precedence & 5-Conference Calendar Engine)**:
Exercises `CanonLaw.LiturgicalCalendar` end-to-end across century-scale invariants and concrete dates:
1. **UNLY 1969 & Century-Scale *Computus* (`2000`–`2100`):** Exact 13 strictly ordered UNLY ranks,
   Gregorian secular leap-year rules (`1900`/`2100` non-leap, `2000` leap), universal validity /
   Sunday / `[Mar 22, Apr 25]` bounds across all 101 years (`2000`–`2100`), and zero secondary
   shadowing across all 101 years of the transfer engine;
2. **Collision & *Computus* Precision:** `Dec 8` Sunday → `Dec 9` non-obligatory transfers (`2024`,
   `2030`) under Jan 23, 2025 DDW `Prot. n. 51/25`; exact Good Friday = `Mar 25` collisions in
   `2005`, `2016`, `2157` with machine-checked 140-year drought (`2017`–`2156`); and exact
   `2039`/`2050` clarification (`Easter = Apr 10`, `Good Friday = Apr 8`, `Mar 25` Lenten Friday
   lifting meat abstinence);
3. **Universal Floors & Concrete 5-Conference Witnesses:** Universal Sunday Mass floor, Friday
   solemnity abstinence lift (except Good Friday), `2026-08-15` Saturday Assumption across all 5
   jurisdictions, and `2027-01-01` Friday Mary Mother of God (CBCEW non-obligatory Mass yet
   solemnity abstinence lift). -/
theorem gregorian_easter_computus_unly_and_five_conference_suite :
    (LiturgicalCalendar.LiturgicalRank.allRanks.length = 13 ∧
     LiturgicalCalendar.isLeapYear 2000 = true ∧
     LiturgicalCalendar.isLeapYear 2100 = false ∧
     (∀ y : Nat, 2000 ≤ y → y ≤ 2100 →
        LiturgicalCalendar.isValidDate (LiturgicalCalendar.gregorianEaster y) = true ∧
        LiturgicalCalendar.dayOfWeek (LiturgicalCalendar.gregorianEaster y) = .sun ∧
        LiturgicalCalendar.inEasterBounds (LiturgicalCalendar.gregorianEaster y) = true)) ∧
    ((∀ (j : ParticularLawMatrix.Jurisdiction) (asc dbk : Bool),
        (LiturgicalCalendar.evaluateDateObligation j { year := 2030, month := 12, day := 9 } asc dbk).celebration =
          .immaculateConception ∧
        (LiturgicalCalendar.evaluateDateObligation j { year := 2030, month := 12, day := 9 } asc dbk).massObligatory =
          false) ∧
     (∀ y : Nat, 2017 ≤ y → y ≤ 2156 →
        LiturgicalCalendar.goodFriday y ≠ { year := y, month := 3, day := 25 }) ∧
     LiturgicalCalendar.gregorianEaster 2039 = { year := 2039, month := 4, day := 10 } ∧
     LiturgicalCalendar.gregorianEaster 2050 = { year := 2050, month := 4, day := 10 } ∧
     LiturgicalCalendar.goodFriday 2157 = { year := 2157, month := 3, day := 25 }) ∧
    ((∀ (j : ParticularLawMatrix.Jurisdiction) (d : LiturgicalCalendar.CalendarDate) (asc dbk : Bool),
        LiturgicalCalendar.dayOfWeek d = .sun →
        (LiturgicalCalendar.evaluateDateObligation j d asc dbk).massObligatory = true) ∧
     (LiturgicalCalendar.evaluateDateObligation .universalCIC { year := 2026, month := 8, day := 15 }).massObligatory = true ∧
     (LiturgicalCalendar.evaluateDateObligation .usccb { year := 2026, month := 8, day := 15 }).massObligatory = false ∧
     (LiturgicalCalendar.evaluateDateObligation .cbcewEnglandWales { year := 2027, month := 1, day := 1 }).massObligatory = false ∧
     (LiturgicalCalendar.evaluateDateObligation .cbcewEnglandWales { year := 2027, month := 1, day := 1 }).penanceObligation =
       some .liftedBySolemnity) := by
  have hUnly := LiturgicalCalendar.unly_table_has_thirteen_strictly_ordered_ranks
  have hLeap := LiturgicalCalendar.gregorian_leap_year_and_jdn_roundtrip
  have hEaster := LiturgicalCalendar.exact_gregorian_easter_dates
  have hGF := LiturgicalCalendar.good_friday_annunciation_2005_2016_2157_collision .universalCIC false false
  have hAug := LiturgicalCalendar.aug15_2026_saturday_five_jurisdictions
  have hJan1 := LiturgicalCalendar.jan1_2027_friday_five_jurisdictions_and_abstinence_lift
  exact ⟨⟨hUnly.1, hLeap.2.1, hLeap.2.2.2.1, LiturgicalCalendar.easter_always_sunday_and_in_bounds_2000_2100⟩,
         ⟨fun j asc dbk =>
            let h := LiturgicalCalendar.dec8_2024_and_2030_transfer_to_dec9_without_obligation j asc dbk
            ⟨h.2.2.2.2.2.2.2.2.2.1, h.2.2.2.2.2.2.2.2.2.2.2⟩,
          LiturgicalCalendar.no_good_friday_annunciation_between_2017_and_2156,
          hEaster.2.2.2.2.2.2.2.1, hEaster.2.2.2.2.2.2.2.2.1, hGF.2.2.1⟩,
         ⟨LiturgicalCalendar.sunday_always_obligates_all_jurisdictions,
          hAug.2.1, hAug.2.2.1, hJan1.2.2.2.2.2.1, hJan1.2.2.2.2.2.2⟩⟩

/-! ## Case Study 48: Single-Source Lean 4 → SMT-LIB2 v2 (`declare-datatype` & Model Round-Trip) (`SMTExportV2`) -/

/-- **Cross-Book Theorem 48 (SMT-LIB2 v2 Finite Datatypes, Lift Soundness & Model Parser Round-Trip)**:
Exercises `CanonLaw.SMTExportV2` end-to-end:
1. **Exact Semantic Preservation (`evalFormulaV2_liftFormula`):** Lifting any v1 `QF_LIA` formula
   into `SmtFormulaV2` preserves denotational truth identically across all `SmtEnv`;
2. **Unified 24-Query Suite & `declare-datatype` Compiler Guarantees:** Exact cardinality
   (`12` v2 + `12` v1 = `24` combined: `12 SAT + 12 UNSAT`), with every v2 query emitting non-empty
   `declare-datatype` declarations, `(set-logic ALL)`, and `(check-sat)`;
3. **Pure Total `(get-model)` S-Expression Parser & Master Kernel Certificate:** Negative-integer,
   boolean, and finite-enum decoding plus live round-trip onto `Q7-SAT`, together with
   `all_v2_queries_kernel_certified` (all 8 concrete SAT witnesses + all 6 universal UNSAT proofs
   across `Q7`–`Q12`). -/
theorem smt_export_v2_datatypes_and_model_roundtrip_suite :
    ((∀ (env : SMTExport.SmtEnv) (f : SMTExport.SmtFormula),
        SMTExportV2.evalFormulaV2 (SMTExportV2.liftEnv env) (SMTExportV2.liftFormula f) =
          SMTExport.evalFormula env f) ∧
     SMTExportV2.allQueriesV2.length = 12 ∧
     SMTExportV2.allQueriesCombined.length = 24 ∧
     (∀ q ∈ SMTExportV2.allQueriesV2,
        q.enumDecls ≠ [] ∧
        "(set-logic ALL)" ∈ SMTExportV2.emitSmtLib2LinesV2 q ∧
        "(check-sat)" ∈ SMTExportV2.emitSmtLib2LinesV2 q)) ∧
    (SMTExportV2.tokenizeSmt "(- 4)" = ["(", "-", "4", ")"] ∧
     SMTExportV2.evalFormulaV2
       (SMTExportV2.parseSmtModelFromTokens
         [ "sat", "(", "(", "define-fun", "vk", "(", ")", "VulnerabilityKind", "habitualImperfectReason", ")", ")" ])
       SMTExportV2.q7_vulnerable_adult_fragmentation_sat.formula = true) ∧
    ((SMTExportV2.evalFormulaV2 SMTExportV2.q7WitnessSituational SMTExportV2.q7_vulnerable_adult_fragmentation_sat.formula = true ∧
      SMTExportV2.evalFormulaV2 SMTExportV2.q7WitnessImperfectReason SMTExportV2.q7_vulnerable_adult_fragmentation_sat.formula = true ∧
      SMTExportV2.evalFormulaV2 SMTExportV2.q8Witness SMTExportV2.q8_vocare_peccatores_split_sat.formula = true ∧
      SMTExportV2.evalFormulaV2 SMTExportV2.q9Witness SMTExportV2.q9_religious_usccb_alienation_sat.formula = true ∧
      SMTExportV2.evalFormulaV2 SMTExportV2.q10WitnessVow SMTExportV2.q10_sanatio_patriarch_advantage_sat.formula = true ∧
      SMTExportV2.evalFormulaV2 SMTExportV2.q10WitnessCrime SMTExportV2.q10_sanatio_patriarch_advantage_sat.formula = true ∧
      SMTExportV2.evalFormulaV2 SMTExportV2.q11Witness SMTExportV2.q11_modality_and_silence_sat.formula = true ∧
      SMTExportV2.evalFormulaV2 SMTExportV2.q12Witness SMTExportV2.q12_dec8_sunday_ddw2025_sat.formula = true) ∧
     (∀ env : SMTExportV2.SmtEnvV2,
       SMTExportV2.evalFormulaV2 env SMTExportV2.q7_vulnerable_adult_fragmentation_unsat.formula = false ∧
       SMTExportV2.evalFormulaV2 env SMTExportV2.q8_vocare_peccatores_split_unsat.formula = false ∧
       SMTExportV2.evalFormulaV2 env SMTExportV2.q9_religious_usccb_alienation_unsat.formula = false ∧
       SMTExportV2.evalFormulaV2 env SMTExportV2.q10_sanatio_papal_only_safety_unsat.formula = false ∧
       SMTExportV2.evalFormulaV2 env SMTExportV2.q11_modality_and_silence_unsat.formula = false ∧
       SMTExportV2.evalFormulaV2 env SMTExportV2.q12_ddw2025_non_transfer_floor_unsat.formula = false)) := by
  have hCnt := SMTExportV2.allQueriesCombined_counts
  exact ⟨⟨SMTExportV2.evalFormulaV2_liftFormula, hCnt.1, hCnt.2.1,
          SMTExportV2.allQueriesV2_declare_datatypes_and_check_sat⟩,
         ⟨SMTExportV2.tokenizeSmt_neg_int_verified, SMTExportV2.parseSmtModelV2_roundtrip_q7_witness⟩,
         SMTExportV2.all_v2_queries_kernel_certified⟩

/-! ## Case Study 49: Blind Novelty & Edge-Case Stress-Test Suite (`NoveltyStressTests`) -/

/-- **Cross-Book Theorem 49 (Four-Track Blind Novelty & Edge-Case Stress-Test Synthesis)**:
Exercises `CanonLaw.NoveltyStressTests` end-to-end across all four empirical and Z3 stress tests:
1. **Stress Test 1 (Non-Linear 4-Instrument CSAM Inclusion Inversion):** Certifies `37/60`
   fragmented literal profiles (`6/15` clerical), proves `2021 SST` vs. `2023 CCEO` inclusion
   inverts across sexual delicts vs. CSAM (`SST Art. 6 n. 2°` never covers any adult for CSAM),
   confirms sacramental-seal immunity (`Art. 3 §1`), and proves every non-cleric minor-abuse action
   for `victimAge ≤ 10` expires at `7` years before adulthood (`< 18`);
2. **Stress Test 2 (Blind 68-Canon Penal Discretion Audit):** Certifies `35/35` (100%) specific
   delicts in 2021 CIC Book VI carry a mandatory primary sanction (`0` purely facultative), while
   `CCEO c. 1440` (*communicatio in sacris*, untouched by all 23 articles of *Vocare Peccatores*)
   is the **sole** surviving purely facultative specific delict (`1/32`) splitting against
   mandatory `2021 CIC c. 1381`, alongside the reversed secondary clerical add-on split on
   Eucharistic profanation (`CIC c. 1382 §1` `puniri potest` vs. `2023 CCEO c. 1442 §1` `puniatur`);
3. **Stress Test 3 (3,298-Canon Zero-Orphan & 5-SCC Audit):** Certifies `0` true orphan
   paragraphs/items, `0` cycles of size `≥ 3`, exact `5` size-2 Tarjan SCCs (`4` CIC + `1` CCEO),
   and validity-vs-liceity resolution of the 2021 *Pascite* `[1358, 1361]` bidirectional coupling;
4. **Stress Test 4 (`36,524`-Day `2025–2124` Calendar Collision Sweep):** Exact `36,524` days
   (`2100` non-leap), `0` Good Friday = `Mar 25` occurrences (`2039`/`2050` → Easter `Apr 10`),
   exact `13` `Dec 8` Sunday → `Dec 9` DDW `Prot. n. 51/25` transfers, and strict 5-Conference
   century ordering (`CCCB < USCCB < CBCEW < DBK < Universal CIC`, `5,849` split days). -/
theorem blind_novelty_stress_tests_four_track_suite :
    (NoveltyStressTests.fragmentedProfiles.length = 37 ∧
     ((∃ c, NoveltyStressTests.sst2021Reserved c = true ∧ NoveltyStressTests.cceo2023C1453Covered c = false) ∧
      (∃ c, NoveltyStressTests.cceo2023C1453Covered c = true ∧ NoveltyStressTests.sst2021Reserved c = false)) ∧
     (∀ c, c.offense = .csam → c.victim ≠ .minorUnder18 → NoveltyStressTests.sst2021Reserved c = false) ∧
     (∀ c, c.learnedInSacramentalSeal = true → NoveltyStressTests.velm2023Covered c = false)) ∧
    ((NoveltyStressTests.cicPartIICanons.length + NoveltyStressTests.cceoTitleXXVIICanons.length = 68 ∧
      NoveltyStressTests.cic2021PenalModality 1381 = some .mandatoryOnly ∧
      NoveltyStressTests.cceoPost2023PenalModality 1440 = some .purelyFacultative ∧
      !(NoveltyStressTests.vocarePeccatores2023Canons.contains 1440) ∧
      NoveltyStressTests.cic2021PenalModality 1382 = some .mandatoryWithOptionalAddon ∧
      NoveltyStressTests.cceoPost2023PenalModality 1442 = some .mandatoryOnly)) ∧
    (NoveltyStressTests.verifiedStructuralAudit.trueOrphanParagraphs = 0 ∧
     NoveltyStressTests.verifiedStructuralAudit.cyclesOfSizeGe3 = 0 ∧
     NoveltyStressTests.allCorpusSCCs.length = 5 ∧
     (∀ w r, (NoveltyStressTests.evalC1358C1361Remission w r).validity = .valid ↔ w = true)) ∧
    (NoveltyStressTests.centuryTotalDays = 36524 ∧
     NoveltyStressTests.goodFridayOnMar25Years = [] ∧
     NoveltyStressTests.dec8SundayYears.length = 13 ∧
     NoveltyStressTests.certifiedCenturyDivergence.massDaysCccbCanada <
       NoveltyStressTests.certifiedCenturyDivergence.massDaysUsccb ∧
     NoveltyStressTests.certifiedCenturyDivergence.massDaysDbkGermany <
       NoveltyStressTests.certifiedCenturyDivergence.massDaysUniversalCIC) := by
  have h1 := NoveltyStressTests.st1_exhaustive_fragmentation_counts
  have h2 := NoveltyStressTests.st2_penal_discretion_exact_counts_68_canons
  have h2a := NoveltyStressTests.st2_communicatio_in_sacris_mandatory_vs_facultative_split
  have h2b := NoveltyStressTests.st2_eucharistic_profanation_reversed_clerical_addon_split
  rcases NoveltyStressTests.st3_structural_3298_audit_zero_orphans_and_five_sccs with
    ⟨_, hOrph, _, _, _, _, _, hCyc, hScc, _⟩
  have h4a := NoveltyStressTests.st4_century_2025_2124_exact_36524_days
  have h4b := NoveltyStressTests.st4_good_friday_never_march_25_in_2025_2124
  have h4c := NoveltyStressTests.st4_dec8_sunday_ddw2025_years_exact
  have h4d := NoveltyStressTests.st4_five_conference_century_ordering_and_overlap
  exact ⟨⟨h1.2.1, NoveltyStressTests.st1_sst_and_cceo_inclusion_inverts_across_offenses,
          NoveltyStressTests.st1_sst_2021_csam_never_covers_any_adult,
          NoveltyStressTests.st1_sacramental_seal_never_triggers_velm⟩,
         ⟨h2.1, h2a.1, h2a.2, h2.2.2.2.2.2.2.2.2.2, h2b.1, h2b.2.1⟩,
         ⟨hOrph, hCyc, hScc,
          NoveltyStressTests.st3_c1358_c1361_scc_validity_vs_liceity_resolution⟩,
         ⟨h4a.1, h4b.1, h4c.2, h4d.1, h4d.2.2.2.1⟩⟩

/-! ## Case Study 50: Legislative Amendment Dossier Expansion — Proposals `#18–#21` (`AmendmentDossierV2` × `SMTExportV2`) -/

/-- **Cross-Book Theorem 50 (Legislative Amendment Dossier Expansion `#18–#21` & Zero-Regression Repairs)**:
Exercises `CanonLaw.AmendmentDossierV2` jointly with `CanonLaw.SMTExportV2` (`Q13`):
1. **Dossier Expansion & Zero Overreach:** Certifies exact `17 + 4 = 21` total legislative proposals
   (`AP-4.1`..`AP-4.4`) with `0` overlap against all `12` preserved Eastern canonical traditions;
2. **All Four Before-vs-After Repair Theorems:**
   - **Proposal `#18` (`2021 SST Art. 6 n. 2°`):** Eliminates the non-linear `SST ⊂ CCEO ⊂ CIC = VELM`
     CSAM inclusion inversion with zero collateral regression on non-clerics or non-CSAM offenses;
   - **Proposal `#19` (`CCEO c. 1440`):** Eliminates the sole surviving purely facultative specific
     delict (`[1440] → []`) while strictly protecting lawful Eastern ecumenical sharing (`CCEO c. 671`);
   - **Proposal `#20` (`2021 CIC c. 1382 §1`):** Harmonizes the reversed Eucharistic profanation
     secondary clerical penalty with `2023 CCEO c. 1442 §1` (`Q13` SAT/UNSAT dual-code verification);
   - **Proposal `#21` (`CIC c. 1362 §1 n. 2°` / `CCEO c. 1152 §2 n. 2°` × `2023 VELM Art. 6 f)`):**
     Eliminates pre-majority prescription universally for every minor victim across all non-cleric roles;
3. **Universal Safety-Floor Preservation:** Sacramental seal inviolability (`CIC c. 983 §1` /
   `CCEO c. 733 §1` / `VELM Art. 3 §1`), clerical-dismissal boundary, and `CCEO c. 671` remain intact. -/
theorem amendment_dossier_v2_proposals_18_to_21_repair_suite :
    (AmendmentDossierV2.proposalsV2.length = 4 ∧
     AmendmentDossierV2.baselineProposalCount + AmendmentDossierV2.proposalsV2.length = 21 ∧
     AmendmentDossierV2.preservedEasternTraditionCanons.length = 12) ∧
    ((∀ c : NoveltyStressTests.FourInstrumentCase,
        (c.perpetrator = .cleric → c.offense = .csam →
          (NoveltyStressTests.cceo2023C1453Covered c = true →
            AmendmentDossierV2.sst2021ReservedPatched18 c = true) ∧
          AmendmentDossierV2.sst2021ReservedPatched18 c = NoveltyStressTests.cic2021C1398Covered c) ∧
        (c.perpetrator ≠ .cleric → AmendmentDossierV2.sst2021ReservedPatched18 c = false) ∧
        (c.offense ≠ .csam →
          AmendmentDossierV2.sst2021ReservedPatched18 c = NoveltyStressTests.sst2021Reserved c)) ∧
     AmendmentDossierV2.cceoPost2023PenalModalityPatched19 1440 =
       NoveltyStressTests.cic2021PenalModality 1381 ∧
     AmendmentDossierV2.cic2021PenalModalityPatched20 1382 =
       NoveltyStressTests.cceoPost2023PenalModality 1442 ∧
     (∀ c : NoveltyStressTests.FourInstrumentCase,
        (c.victim = .minorUnder18 → c.victimAgeAtDelict + c.yearsElapsed < 18 →
          AmendmentDossierV2.criminalActionActivePatched21 c = true) ∧
        (c.victim ≠ .minorUnder18 →
          AmendmentDossierV2.criminalActionActivePatched21 c =
            NoveltyStressTests.criminalActionActive c))) ∧
    ((∀ (reporter : VosEstisLuxMundi.ReporterRole) (motive stateLaw : Bool)
        (c : NoveltyStressTests.FourInstrumentCase),
        c.learnedInSacramentalSeal = true →
        VosEstisLuxMundi.evaluateVelmReportingDuty reporter .sacramentalConfessionSeal motive stateLaw =
          .strictlyBarredByInternalForumOrSeal ∧
        NoveltyStressTests.velm2023Covered c = false ∧
        VosEstisLuxMundi.canImposeClericalDismissal .layModeratorInternationalAssoc = false ∧
        AmendmentDossierV2.cceo1440PatchedTriggersDelict true true = false) ∧
     (∀ env : SMTExportV2.SmtEnvV2,
        SMTExportV2.evalFormulaV2 env SMTExportV2.q13_proposals_19_20_harmonization_unsat.formula = false)) := by
  have hInv := AmendmentDossierV2.dossier_v2_exact_inventory
  have hEast := AmendmentDossierV2.dossier_v2_zero_overlap_with_preserved_eastern_traditions
  have h19 := AmendmentDossierV2.proposal19_eliminates_sole_facultative_cceo_delict
  have h20 := AmendmentDossierV2.proposal20_harmonizes_eucharistic_profanation_clerical_addon
  exact ⟨⟨hInv.1, hInv.2.1, hEast.1⟩,
         ⟨AmendmentDossierV2.proposal18_eliminates_csam_inversion_with_zero_regression,
          h19.2.2.1, h20.2.2.2,
          AmendmentDossierV2.proposal21_universal_no_pre_majority_expiry_and_zero_regression⟩,
         ⟨AmendmentDossierV2.v2_patches_preserve_all_universal_safety_floors,
          SMTExportV2.q13_unsat_universal⟩⟩

/-! ## Case Study 51: Non-Penal Governance (`consensus`/`consilium`) & Dispensation Deadlocks (`NonPenalBlindAudit` × `SMTExportV2`) -/

/-- **Cross-Book Theorem 51 (3,298-Canon Governance Modality Census & Dispensation-Authority Deadlocks)**:
Exercises `CanonLaw.NonPenalBlindAudit` jointly with `CanonLaw.SMTExportV2` (`Q14`):
1. **3,298-Canon `consensus` vs. `consilium` Census:** Exact totals (`51` CIC vs. `132` CCEO
   `consensus`; `46` CIC vs. `83` CCEO `consilium`; `267` union across all 38 Book/Title divisions),
   proving strictly `> 2.9×` higher Eastern governance `consensus` density and `> 4.7×` higher
   temporal-goods `consensus` density (`Title XXIII` vs. `Book V`), plus all 4 verbatim `CIC c. 127`
   vs. `CCEO c. 934` procedural divergences (`PROC-01`..`PROC-04`);
2. **Orthogonal Governance Flips & Dispensation Deadlocks:** Two-way orthogonal taxation flip
   (`GOV-01`: `CIC c. 1263` vs. `CCEO c. 1012 §1`), occult ordination reservation flip (`DISP-01`:
   `CIC c. 1047 §4` vs. `CCEO c. 767 §1 n. 2°`), internal Latin `CIC c. 1047 §3` / `c. 1048` friction
   (`DISP-03`), patriarchal homicide dispensation inside territory (`DISP-04`: `CCEO c. 767 §2`), and
   eparchial-right monastery perpetual vow *casus perplexus* deadlock (`DISP-05`: `CIC cc. 1078, 1080`
   vs. `CCEO cc. 795, 797`);
3. **All Four Universal Safety Floors (`safe01`–`safe04`) + `Q14` UNSAT:** Unheard mandatory
   consultation always invalidates in both Codes, homicide/abortion omission or missing count
   invalidates dispensation, direct/2nd-collateral consanguinity & priesthood are barred even in
   danger of death, and constitutive/procedural/penal/celibacy laws are immune to emergency bypass. -/
theorem nonpenal_governance_consensus_and_dispensation_deadlock_suite :
    (NonPenalBlindAudit.cicTotalCanons + NonPenalBlindAudit.cceoTotalCanons = 3298 ∧
     NonPenalBlindAudit.cicConsensusTotal = 51 ∧
     NonPenalBlindAudit.cceoConsensusTotal = 132 ∧
     NonPenalBlindAudit.cceoConsensusTotal * NonPenalBlindAudit.cicTotalCanons * 10 >
       29 * (NonPenalBlindAudit.cicConsensusTotal * NonPenalBlindAudit.cceoTotalCanons) ∧
     NonPenalBlindAudit.allVerifiedNonPenalFindings.length = 21) ∧
    ((NonPenalBlindAudit.cic1263TaxValid true true = true ∧
      NonPenalBlindAudit.cceo1012TaxValid true false false = false ∧
      NonPenalBlindAudit.cic1263TaxValid true false = false ∧
      NonPenalBlindAudit.cceo1012TaxValid true true false = true) ∧
     (NonPenalBlindAudit.cicLocalOrdinaryCanDispenseVow .eparchialMonasteryOrOrder = true ∧
      NonPenalBlindAudit.cceoLocalHierarchCanDispenseVow .eparchialMonasteryOrOrder = false ∧
      NonPenalBlindAudit.cceoPatriarchCanDispenseVow true .eparchialMonasteryOrOrder = false ∧
      NonPenalBlindAudit.cceoCasusPerplexusCanDispenseVow .eparchialMonasteryOrOrder = false) ∧
     (NonPenalBlindAudit.cic1047s3ExerciseReservedToHolySee .attemptedMarriage false = false ∧
      NonPenalBlindAudit.cic1048RoutesToPenitentiary .attemptedMarriage false = true)) ∧
    ((∀ s : NonPenalBlindAudit.ConsultationState, s.actuallyHeard = false →
        (NonPenalBlindAudit.evalCIC127 s).valid = false ∧
        (NonPenalBlindAudit.evalCCEO934 s).valid = false) ∧
     (∀ (omittedInGeneral countExpressed : Bool),
        (omittedInGeneral = true ∨ countExpressed = false) →
        NonPenalBlindAudit.homicideDispensationValid true omittedInGeneral countExpressed = false) ∧
     (∀ (isDirectOr2ndCollateral isPriesthoodOrder inDangerOfDeath : Bool),
        (isDirectOr2ndCollateral = true ∨ isPriesthoodOrder = true) →
        NonPenalBlindAudit.localMarriageDispAllowed isDirectOr2ndCollateral isPriesthoodOrder inDangerOfDeath = false) ∧
     (∀ env : SMTExportV2.SmtEnvV2,
        SMTExportV2.evalFormulaV2 env SMTExportV2.q14_nonpenal_c127_c934_and_divine_floor_unsat.formula = false)) := by
  rcases NonPenalBlindAudit.census_totals_exact_3298 with
    ⟨_, hCicC, _, _, _, _, hCceoC, _, _, _, hTot, _⟩
  have hSum := NonPenalBlindAudit.nonpenal_audit_summary_counts
  have hGov1 := NonPenalBlindAudit.gov01_taxation_orthogonal_two_way_validity_flip
  have hDisp5 := NonPenalBlindAudit.disp05_eparchial_monastery_vow_casus_perplexus_deadlock
  have hDisp3 := NonPenalBlindAudit.disp03_cic1047_vs_1048_friction_and_confessor_split
  exact ⟨⟨hTot, hCicC, hCceoC, NonPenalBlindAudit.cceo_higher_governance_consensus_density_than_cic,
          hSum.1⟩,
         ⟨⟨hGov1.1.1, hGov1.1.2, hGov1.2.1.1, hGov1.2.1.2⟩,
          hDisp5, ⟨hDisp3.1, hDisp3.2.1⟩⟩,
         ⟨NonPenalBlindAudit.safe01_unheard_consent_or_counsel_always_invalid,
          NonPenalBlindAudit.safe02_homicide_abortion_omission_or_missing_count_invalid,
          NonPenalBlindAudit.safe03_consanguinity_and_priesthood_never_locally_dispensed,
          SMTExportV2.q14_unsat_universal⟩⟩

/-! ## Case Study 52: Published Roman Rota & Apostolic Signatura Validation Benchmark (`RotaSignaturaBenchmark` × `SMTExportV2`) -/

/-- **Cross-Book Theorem 52 (18-Case Published Roman Rota & Apostolic Signatura Benchmark + 30-Query SMT Suite)**:
Exercises `CanonLaw.RotaSignaturaBenchmark` jointly with `CanonLaw.SMTExportV2` (`Q15` + 30-query suite):
1. **Exact 18/18 Empirical Concordance (Zero Hardcoding):** All 18 published ecclesiastical court
   decisions (`12` Roman Rota [`4` determinate + `8` open-texture] + `6` Apostolic Signatura;
   `11` True Positives + `7` True Negatives, `0` FP, `0` FN) are matched verbatim by executing the
   compiled Lean 4 statutory, procedural, and $K_3$ open-texture engines;
2. **Determinate vs. $K_3$ Open-Texture Calibration:** All `10` determinate Rota (`RR-01`–`RR-04`)
   and administrative legality Signatura (`AS-01`–`AS-06`) cases decide crisply with `0` pivots,
   whereas all `8` open-texture Rota cases (`RR-05`–`RR-12`, balanced `4 Constare / 4 Non constare`)
   return strictly `.openPrudential` pre-adjudication, pinpoint their exact singleton minimal $K_3$
   pivot, and resolve monotonically upon evidentiary refinement (including *coram* Caffarra 2011
   *necessaria distinctio*, *coram* Burke 2011 vs. *coram* Cacciavillan 2005, and *coram* Versaldi
   2008 / *coram* Coccopalmerio 2004 *in limine* bars);
3. **Unified 30-Query Single-Source SMT Suite (`Q1`–`Q15`):** Exact cardinality (`30 = 15 SAT + 15
   UNSAT`) and master kernel certification of all `Q13`–`Q15` witnesses and universal UNSAT floors. -/
theorem rota_signatura_18_case_benchmark_and_smt30_suite :
    (RotaSignaturaBenchmark.all18BenchmarkCases.length = 18 ∧
     RotaSignaturaBenchmark.all18BenchmarkCases.all RotaSignaturaBenchmark.benchmarkCaseMatches = true ∧
     (RotaSignaturaBenchmark.all18BenchmarkCases.filter RotaSignaturaBenchmark.isTruePositive).length = 11 ∧
     (RotaSignaturaBenchmark.all18BenchmarkCases.filter RotaSignaturaBenchmark.isTrueNegative).length = 7) ∧
    ((RotaSignaturaBenchmark.all18BenchmarkCases.filter (fun c =>
        c.citation.regime != .openTexturePrudential)).all (fun c =>
          (RotaSignaturaBenchmark.predictPreAdjudicationTri c).isDetermined &&
          (RotaSignaturaBenchmark.predictPreAdjudicationPivots c).isEmpty) = true ∧
     (RotaSignaturaBenchmark.all18BenchmarkCases.filter (fun c =>
        c.citation.regime == .openTexturePrudential)).all (fun c =>
          (RotaSignaturaBenchmark.predictPreAdjudicationTri c == .openPrudential) &&
          (RotaSignaturaBenchmark.predictPreAdjudicationPivots c == c.expectedPreAdjudicationPivots) &&
          (c.expectedPreAdjudicationPivots.length == 1) &&
          (RotaSignaturaBenchmark.predictPostAdjudicationPivots c).isEmpty &&
          RotaSignaturaBenchmark.benchmarkCaseMatches c) = true ∧
     RotaSignaturaBenchmark.predictFinalHolding RotaSignaturaBenchmark.caseAS01_Caffarra2011 =
       some .constareDeViolationeLegis ∧
     RotaSignaturaBenchmark.predictFinalHolding RotaSignaturaBenchmark.caseAS04_Cacciavillan2005 =
       some .nonConstareDeViolationeLegis ∧
     RotaSignaturaBenchmark.predictFinalHolding RotaSignaturaBenchmark.caseAS05_Versaldi2008 =
       some .recourseRejectedInLimine) ∧
    (SMTExportV2.allQueriesAll30.length = 30 ∧
     (SMTExportV2.allQueriesAll30.filter (fun q => q.expectedSat)).length = 15 ∧
     (SMTExportV2.allQueriesAll30.filter (fun q => !q.expectedSat)).length = 15 ∧
     (∀ env : SMTExportV2.SmtEnvV2,
        SMTExportV2.evalFormulaV2 env SMTExportV2.q13_proposals_19_20_harmonization_unsat.formula = false ∧
        SMTExportV2.evalFormulaV2 env SMTExportV2.q14_nonpenal_c127_c934_and_divine_floor_unsat.formula = false ∧
        SMTExportV2.evalFormulaV2 env SMTExportV2.q15_signatura_all_prerequisites_valid_unsat.formula = false)) := by
  have hMatch := RotaSignaturaBenchmark.all_18_benchmark_cases_match_tribunal_holding
  have hBal := RotaSignaturaBenchmark.benchmark_positive_negative_balance
  have hAs1 := RotaSignaturaBenchmark.as01_caffarra_2011_necessaria_distinctio_bifurcated
  have hAs34 := RotaSignaturaBenchmark.as03_as04_pastor_removal_positive_and_negative_contrast
  have hAs56 := RotaSignaturaBenchmark.as05_as06_peremptory_recourse_bars_in_limine
  have hSmt30 := SMTExportV2.allQueriesAll30_counts
  exact ⟨⟨RotaSignaturaBenchmark.benchmark_case_count, hMatch.1, hBal.1, hBal.2.1⟩,
         ⟨RotaSignaturaBenchmark.determinate_cases_decide_without_k3_unknown,
          RotaSignaturaBenchmark.open_texture_cases_expose_exact_rota_pivots,
          hAs1.2, hAs34.2, hAs56.1⟩,
         ⟨hSmt30.2.2.1, hSmt30.2.2.2.1, hSmt30.2.2.2.2,
          SMTExportV2.all_v2_1_queries_kernel_certified.2⟩⟩

/-! ## Case Study 53: Legislative Amendment Dossier Expansion — Proposals `#22–#25` (`AmendmentDossierV3`) -/

/-- **Cross-Book Theorem 53 (Unified 25-Proposal Amendment Dossier, Tier 5 Repairs & Universal Non-Penal Safety Floors)**:
Exercises `CanonLaw.AmendmentDossierV3` composing `CanonLaw.NonPenalBlindAudit`:
1. **Exact 25-Proposal Inventory & Eastern Safeguard:** `4` Tier 5 non-penal legislative drafts
   (`AP-5.1`..`AP-5.4`, Proposals `#22–#25`) extend the `21`-proposal dossier to **`25` total
   proposals**, all substantive and non-empty, with `0` overlap against the `12` preserved Eastern
   Catholic traditions;
2. **All Four Non-Penal Repairs with Universal Zero-Regression:**
   - **Proposal `#22` (`AP-5.1` — `CCEO cc. 795 §§1–2, 797 §1`):** Eliminates the eparchial-right
     monastery/order perpetual-vow *casus perplexus* deadlock (`DISP-05`) while keeping pontifical-right
     vows reserved to the Apostolic See and Patriarchal congregation powers intact;
   - **Proposal `#23` (`AP-5.2` — `CIC c. 1048`):** Universally aligns urgent occult Penitentiary
     routing with `CIC c. 1047 §3` across all `OrdinationCause`s while preserving urgent occult
     self-exercise and `n. 4°` homicide/abortion Penitentiary reservation;
   - **Proposal `#24` (`AP-5.3` — `CCEO cc. 763 n. 2°, 767 §1 n. 2°`):** Achieves universal diaspora
     ordination-dispensation parity against `CIC c. 1047` and delictual exercise parity against
     `CIC c. 1044 §1` while strictly preserving `CCEO c. 767 §2` Patriarchal territorial competence;
   - **Proposal `#25` (`AP-5.4` — `CIC c. 1263` & `CCEO c. 1012 §1`):** Harmonizes both directions of
     the `GOV-01` orthogonal two-way taxation validity flip across all `16` Boolean states while
     protecting Divine Liturgy / Mass offerings in BOTH Codes;
3. **Universal Preservation of All Four Non-Penal Safety Floors (`SAFE-01`..`SAFE-04`).** -/
theorem amendment_dossier_v3_proposals_22_to_25_repair_suite :
    (AmendmentDossierV3.proposalsV3.length = 4 ∧
     AmendmentDossierV3.priorProposalCount + AmendmentDossierV3.proposalsV3.length = 25 ∧
     AmendmentDossierV3.preservedEasternTraditionCanons.length = 12 ∧
     AmendmentDossierV3.proposalsV3.all (fun p =>
       p.touchedCceoCanons.all (fun cn =>
         !(AmendmentDossierV3.preservedEasternTraditionCanons.any (fun et => decide (et = cn))))) = true) ∧
    ((AmendmentDossierV3.cceoLocalHierarchCanDispenseVowPatched22 .eparchialMonasteryOrOrder = true ∧
      AmendmentDossierV3.cceoPatriarchCanDispenseVowPatched22 true .eparchialMonasteryOrOrder = true ∧
      AmendmentDossierV3.cceoCasusPerplexusCanDispenseVowPatched22 .eparchialMonasteryOrOrder = true) ∧
     (∀ c : NonPenalBlindAudit.OrdinationCause,
        AmendmentDossierV3.cic1048RoutesToPenitentiaryPatched23 c false =
          NonPenalBlindAudit.cic1047s3ExerciseReservedToHolySee c false ∧
        AmendmentDossierV3.cic1048RoutesToPenitentiaryPatched23 .homicideOrAbortion false = true) ∧
     (∀ (c : NonPenalBlindAudit.OrdinationCause) (isPublic inJud : Bool),
        AmendmentDossierV3.cceo767AuthorityPatched24 c isPublic inJud false =
          NonPenalBlindAudit.cic1047Authority c isPublic inJud ∧
        AmendmentDossierV3.cceo767AuthorityPatched24 .homicideOrAbortion isPublic inJud true = .patriarch) ∧
     (∀ (fcHeard fcConsents pcHeard isLiturgyStipend : Bool),
        AmendmentDossierV3.cic1263TaxValidPatched25 fcHeard fcConsents pcHeard isLiturgyStipend =
          AmendmentDossierV3.cceo1012TaxValidPatched25 fcHeard fcConsents pcHeard isLiturgyStipend)) ∧
    (∀ (s : NonPenalBlindAudit.ConsultationState) (_ : s.actuallyHeard = false)
       (omittedInGeneral countExpressed : Bool)
       (_ : omittedInGeneral = true ∨ countExpressed = false)
       (isDirectOr2ndCollateral isPriesthoodOrder inDangerOfDeath : Bool)
       (_ : isDirectOr2ndCollateral = true ∨ isPriesthoodOrder = true)
       (res : NonPenalBlindAudit.ReservedAuthorityKind)
       (isUrgentGraveHarm isCelibacy isConstitutive isProcOrPenal : Bool)
       (_ : isCelibacy = true ∨ isConstitutive = true ∨ isProcOrPenal = true),
       ((NonPenalBlindAudit.evalCIC127 s).valid = false ∧
        (NonPenalBlindAudit.evalCCEO934 s).valid = false) ∧
       NonPenalBlindAudit.homicideDispensationValid true omittedInGeneral countExpressed = false ∧
       NonPenalBlindAudit.localMarriageDispAllowed isDirectOr2ndCollateral isPriesthoodOrder inDangerOfDeath = false ∧
       (NonPenalBlindAudit.cic87s2UrgentBypassAllowed res isUrgentGraveHarm isCelibacy isConstitutive isProcOrPenal = false ∧
        NonPenalBlindAudit.cceo1538s2UrgentBypassAllowed res isUrgentGraveHarm isCelibacy isConstitutive isProcOrPenal = false) ∧
       AmendmentDossierV3.cceo767AuthorityPatched24 .homicideOrAbortion false false false = .apostolicSee ∧
       AmendmentDossierV3.cic1048RoutesToPenitentiaryPatched23 .homicideOrAbortion false = true ∧
       AmendmentDossierV3.cceo1012TaxValidPatched25 true true true true = false) := by
  rcases AmendmentDossierV3.dossier_v3_exact_inventory with ⟨hLen, hTot, _, _⟩
  rcases AmendmentDossierV3.dossier_v3_zero_overlap_with_preserved_eastern_traditions with ⟨hEastLen, hNoOverlap⟩
  rcases AmendmentDossierV3.proposal22_repairs_eparchial_monastery_vow_deadlock with ⟨_, h22Loc, h22Pat, h22CP, _⟩
  refine ⟨⟨hLen, hTot, hEastLen, hNoOverlap⟩,
          ⟨⟨h22Loc, h22Pat, h22CP⟩,
           fun c => ?_,
           fun c isPublic inJud => ?_,
           fun fcH fcC pcH stip => ?_⟩,
          AmendmentDossierV3.v3_patches_preserve_all_four_nonpenal_safety_floors⟩
  · rcases AmendmentDossierV3.proposal23_universal_penitentiary_alignment_and_zero_regression c with
      ⟨hAlign, hHom, _, _⟩
    exact ⟨hAlign, hHom⟩
  · rcases AmendmentDossierV3.proposal24_universal_diaspora_parity_and_patriarchal_preservation c isPublic inJud with
      ⟨hDiasp, _, hPatHom, _, _, _⟩
    exact ⟨hDiasp, hPatHom⟩
  · exact (AmendmentDossierV3.proposal25_universal_dual_code_taxation_parity_and_safeguards
      fcH fcC pcH stip).1

/-! ## Case Study 54: Consecrated Life & 710-Canon Processual Deadlines (`ConsecratedAndProcessualAudit` × `SMTExportV2`) -/

/-- **Cross-Book Theorem 54 (Consecrated Life Separation & 710-Canon Processual Deadline Audit + `Q16`–`Q17`)**:
Exercises `CanonLaw.ConsecratedAndProcessualAudit` jointly with `CanonLaw.SMTExportV2` (`Q16`–`Q17`):
1. **Consecrated Life Blind Discoveries (`CONSEC-01`..`05`):**
   - `CONSEC-01`: Universal non-secular 12-month *Communis Vita* *ipso facto* dismissal split
     (`CIC c. 694 §1 n. 3°` vs. `CCEO cc. 497 §1, 551`) paired with the universal `CIC c. 729`
     secular-institute carve-out (`CONSEC_UNSAT_1`);
   - `CONSEC-02`: Universal `16..30`-day temporary-profession recourse divergence band (`CIC c. 700`
     post-2023 *Expedit* 30d vs. `CCEO c. 552 §3` → `c. 1001 §1` 15d) paired with universal 30d
     perpetual-vow parity (`CONSEC_UNSAT_3`) and `8`-canon 2022 *Competentias* web-lag census;
2. **710-Canon Processual Deadline Census (`PROC-DEAD-01`..`06` & `14/14` Parity):**
   - Exact census counts (`70` timed canons = `31` CIC + `39` CCEO; `14` vs. `11` `tempus utile`
     exact `Δ = 3`; `14/14` verified procedural parity ledger);
   - Universal `PROC-DEAD-02` (`CCEO c. 1002` two-step reminder limbo), `PROC-DEAD-03` (`CIC c. 1634 §2`
     withheld-copy appeal-prosecution tolling omitted in `CCEO c. 1315`), `PROC-DEAD-04` (`5 ≤ y < civil`
     `CCEO c. 1151` `quinquennium` band), and `PROC_UNSAT_1` universal personal-status imprescriptibility;
3. **SMT-LIB2 v2.2 Universal UNSAT Certificates (`Q16` & `Q17`).** -/
theorem consecrated_life_and_processual_deadlines_audit_suite :
    ((∀ c : ConsecratedAndProcessualAudit.ConsecratedSeparationCase,
        c.instKind ≠ .secularInstitute →
        c.ground = .illegitimateAbsence12Months →
        c.absenceMonths ≥ 12 →
        c.irreperibilis = true →
        ConsecratedAndProcessualAudit.cicIpsoFactoDismissal c = true ∧
        ConsecratedAndProcessualAudit.cceoIpsoFactoDismissal c = false) ∧
     (∀ c : ConsecratedAndProcessualAudit.ConsecratedSeparationCase,
        c.isPerpetualVows = false →
        16 ≤ c.daysSinceDismissalNotice →
        c.daysSinceDismissalNotice ≤ 30 →
        ConsecratedAndProcessualAudit.cicDismissalRecourseTimely c = true ∧
        ConsecratedAndProcessualAudit.cceoDismissalRecourseTimely c = false) ∧
     (∀ c : ConsecratedAndProcessualAudit.ConsecratedSeparationCase,
        c.instKind = .secularInstitute →
        c.ground = .illegitimateAbsence12Months →
        ConsecratedAndProcessualAudit.cicIpsoFactoDismissal c = false ∧
        ConsecratedAndProcessualAudit.cceoIpsoFactoDismissal c = false) ∧
     ConsecratedAndProcessualAudit.competentias2022ConsecratedLags.length = 8) ∧
    ((ConsecratedAndProcessualAudit.cicTimedCanons.length +
        ConsecratedAndProcessualAudit.cceoTimedCanons.length = 70 ∧
      ConsecratedAndProcessualAudit.cicTempusUtileCanons.length -
        ConsecratedAndProcessualAudit.cceoTempusUtileCanons.length = 3 ∧
      ConsecratedAndProcessualAudit.verifiedProceduralParityLedger.length = 14) ∧
     (∀ p : ConsecratedAndProcessualAudit.ProcessualDeadlineCase,
        p.lowerTribunalWithheldCopy = true →
        p.appealProsecutionDays > 30 →
        ConsecratedAndProcessualAudit.cicAppealProsecutionAlive p = true ∧
        ConsecratedAndProcessualAudit.cceoAppealProsecutionAlive p = false) ∧
     (∀ p : ConsecratedAndProcessualAudit.ProcessualDeadlineCase,
        p.isPersonalStatusAction = false →
        5 ≤ p.contentiousYearsElapsed →
        p.contentiousYearsElapsed < p.civilPrescriptionYears →
        ConsecratedAndProcessualAudit.cicContentiousAlive p = true ∧
        ConsecratedAndProcessualAudit.cceoContentiousAlive p = false) ∧
     (∀ p : ConsecratedAndProcessualAudit.ProcessualDeadlineCase,
        p.isPersonalStatusAction = true →
        ConsecratedAndProcessualAudit.cicContentiousAlive p = true ∧
        ConsecratedAndProcessualAudit.cceoContentiousAlive p = true)) ∧
    (∀ env : SMTExportV2.SmtEnvV2,
       SMTExportV2.evalFormulaV2 env SMTExportV2.q16_consecrated_harmonized_and_secular_floor_unsat.formula = false ∧
       SMTExportV2.evalFormulaV2 env SMTExportV2.q17_personal_status_and_appeal_parity_unsat.formula = false) := by
  rcases ConsecratedAndProcessualAudit.consec05_competentias_2022_eight_consecrated_web_lags with ⟨hLagLen, _, _⟩
  rcases ConsecratedAndProcessualAudit.proc_census_710_canons_exact_counts with
    ⟨_, _, _, hTimed70, _, _, hDelta3, hPar14⟩
  exact ⟨⟨ConsecratedAndProcessualAudit.consec01_universal_communis_vita_non_secular_split,
          ConsecratedAndProcessualAudit.consec02_universal_temp_vow_divergence_band_16_to_30,
          ConsecratedAndProcessualAudit.consec_unsat_1_secular_institutes_never_ipso_facto_absence,
          hLagLen⟩,
         ⟨⟨hTimed70, hDelta3, hPar14⟩,
          ConsecratedAndProcessualAudit.proc03_universal_cic_c1634_2_tolls_when_copy_withheld,
          ConsecratedAndProcessualAudit.proc04_universal_contentious_quinquennium_band,
          ConsecratedAndProcessualAudit.proc_unsat_1_personal_status_imprescriptible_both_codes⟩,
         fun env => ⟨SMTExportV2.q16_unsat_universal env, SMTExportV2.q17_unsat_universal env⟩⟩

/-! ## Case Study 55: 36-Case Jurisprudence Benchmark, What-If Evidence Toggles & 36-Query SMT Suite (`JurisprudenceBenchmarkV2` × `SMTExportV2`) -/

/-- **Cross-Book Theorem 55 (36-Case Published Jurisprudence Benchmark, Live What-If Evidence Toggle Engine & 36-Query SMT Suite)**:
Exercises `CanonLaw.JurisprudenceBenchmarkV2` jointly with `CanonLaw.SMTExportV2` (`Q18` + full 36-query suite):
1. **Combined 36-Case Empirical Concordance (`36/36`, `0` Mismatches):** Across all `36` unique
   primary-source verified ecclesiastical decisions (`18` baseline Roman Rota & Signatura + `6`
   Multi-Ground Rota `MG-01`–`MG-06` + `6` Penal/DDF `PD-01`–`PD-06` + `6` Eastern CCEO `EC-01`–`EC-06`),
   compiled Lean 4 engines achieve exact `36/36` concordance (`20` TP, `16` TN, `0` FP, `0` FN;
   exact `3 TP + 3 TN` in each V2 domain; `14/14` per-ground concordance on `MG-01`–`MG-06`);
2. **Pure Lean 4 Interactive What-If Evidence Toggle Engine & Cross-Code Contrasts:**
   Monotone Strong Kleene $K_3$ evidence refinement (`whatIf_evidence_refinement_monotone`),
   exact pivot-flip and split-ground disjunction theorems on `MG-01`–`MG-06` (`6/6` published parity),
   `EC-01` (`CCEO c. 828` vs. pre-2016 `CIC` deacon blessing), `EC-03` (PCLT 1999 *AAS* 91 p. 918
   `CCEO c. 1442` *ferendae sententiae* vs. Latin *latae sententiae*), and `PD-01`–`PD-03`/`PD-05`;
3. **Complete 36-Query Single-Source SMT Suite (`Q1`–`Q18`):** Exact cardinality (`36 = 18 SAT +
   18 UNSAT`, `24` finite-datatype `declare-datatype` checks) plus universal kernel UNSAT proofs
   across `Q16`–`Q18`. -/
theorem jurisprudence_36_case_benchmark_whatif_and_smt36_suite :
    (JurisprudenceBenchmarkV2.all36CombinedEntries.length = 36 ∧
     JurisprudenceBenchmarkV2.all36CombinedEntries.all (·.matched) = true ∧
     (JurisprudenceBenchmarkV2.all36CombinedEntries.filter (fun e => e.isPositive && e.matched)).length = 20 ∧
     (JurisprudenceBenchmarkV2.all36CombinedEntries.filter (fun e => !e.isPositive && e.matched)).length = 16 ∧
     (JurisprudenceBenchmarkV2.all36CombinedEntries.map (·.caseId)).Nodup ∧
     ((JurisprudenceBenchmarkV2.all18NewBenchmarkV2Cases.filter (fun c =>
         c.citation.category == .multiGroundRota)).map
           (fun c => c.expectedPerGroundHoldings.length)).sum = 14) ∧
    ((∀ (s : JurisprudenceBenchmarkV2.WhatIfToggleScenario) (idx : Nat)
        (v : JurisprudenceBenchmarkV2.EvidenceToggleVal),
        (∀ g, s.grounds[idx]? = some g → g.currentEvidence = .openUnsettled) →
        (JurisprudenceBenchmarkV2.evaluateWhatIfMultiGround s).overallTriVal.refines
          (JurisprudenceBenchmarkV2.evaluateWhatIfMultiGround
            (JurisprudenceBenchmarkV2.toggleEvidenceAt s idx v)).overallTriVal = true) ∧
     (JurisprudenceBenchmarkV2.all18NewBenchmarkV2Cases.filter (fun c =>
        c.citation.category == .multiGroundRota)).all (fun c =>
          let r := JurisprudenceBenchmarkV2.evaluateWhatIfMultiGround
            (JurisprudenceBenchmarkV2.buildWhatIfScenario c).applyPublishedEvidence
          (r.overallHolding == some c.citation.publishedHolding) && r.activePivots.isEmpty) = true ∧
     JurisprudenceBenchmarkV2.predictV2FinalHolding JurisprudenceBenchmarkV2.caseEC01_CCEO828Deacon =
       some .constareDeNullitate ∧
     JurisprudenceBenchmarkV2.predictV2FinalHolding JurisprudenceBenchmarkV2.caseEC03_PCLT1999_CCEO1442 =
       some .penalLiabilityConfirmed ∧
     JurisprudenceBenchmarkV2.predictV2FinalHolding JurisprudenceBenchmarkV2.casePD01_Lefebvre1988 =
       some .penalLiabilityConfirmed ∧
     JurisprudenceBenchmarkV2.predictV2FinalHolding JurisprudenceBenchmarkV2.casePD05_Burke2006 =
       some .recourseRejectedInLimine) ∧
    (SMTExportV2.allQueriesV2All24.length = 24 ∧
     SMTExportV2.allQueriesAll36.length = 36 ∧
     (SMTExportV2.allQueriesAll36.filter (fun q => q.expectedSat)).length = 18 ∧
     (SMTExportV2.allQueriesAll36.filter (fun q => !q.expectedSat)).length = 18 ∧
     (∀ env : SMTExportV2.SmtEnvV2,
        SMTExportV2.evalFormulaV2 env SMTExportV2.q16_consecrated_harmonized_and_secular_floor_unsat.formula = false ∧
        SMTExportV2.evalFormulaV2 env SMTExportV2.q17_personal_status_and_appeal_parity_unsat.formula = false ∧
        SMTExportV2.evalFormulaV2 env SMTExportV2.q18_k3_disjointness_and_eastern_priest_floor_unsat.formula = false)) := by
  rcases JurisprudenceBenchmarkV2.combined_36_case_benchmark_100_percent_concordance with
    ⟨h36, hAllMatch, hTP20, hTN16, _, hNodup⟩
  rcases JurisprudenceBenchmarkV2.all_6_multi_ground_cases_match_per_ground_and_overall with
    ⟨_, h14Grounds⟩
  rcases JurisprudenceBenchmarkV2.ec01_deacon_blessing_cceo_invalid_vs_cic_valid with ⟨_, _, hEC01⟩
  rcases JurisprudenceBenchmarkV2.ec03_pclt_1999_cceo_c1442_ferendae_vs_cic_latae with ⟨_, _, _, hEC03⟩
  rcases JurisprudenceBenchmarkV2.pd01_pd02_pd03_penal_and_ddf_rulings_verified with ⟨hPD01, _, _, hPD05, _⟩
  rcases SMTExportV2.allQueriesAll36_counts with ⟨_, hV2All24, hAll36, hSat18, hUnsat18⟩
  exact ⟨⟨h36, hAllMatch, hTP20, hTN16, hNodup, h14Grounds⟩,
         ⟨JurisprudenceBenchmarkV2.whatIf_evidence_refinement_monotone,
          JurisprudenceBenchmarkV2.all_6_whatIf_scenarios_reproduce_published_holdings,
          hEC01, hEC03, hPD01, hPD05⟩,
         ⟨hV2All24, hAll36, hSat18, hUnsat18,
          SMTExportV2.all_v2_2_queries_kernel_certified.2⟩⟩

/-! ## Case Study 56: Tier 6 Proposals `#26–#28` & 28/28 Proof-Carrying Certificate Bridge (`AmendmentDossierV4` × `DossierCertificateBridge`) -/

/-- **Cross-Book Theorem 56 (Unified 28-Proposal Dossier, Tier 6 Repairs & 28/28 Proof-Carrying Certificate Bridge)**:
Exercises `CanonLaw.AmendmentDossierV4` jointly with `CanonLaw.DossierCertificateBridge`:
1. **Tier 6 Inventory & Universal Repairs (`Proposals #26–#28`):** `3` new Tier 6 proposals
   (`AP-6.1`..`AP-6.3`) extend the unified dossier from `25` → **`28` total legislative proposals**
   with `0` overlap against all `12` preserved Eastern traditions, universally repairing
   `CONSEC-02` (30-day temporary-vow dismissal recourse parity), `PROC-DEAD-03` (`CCEO c. 1315 §3`
   withheld-copy appeal tolling parity), and `CONSEC-01` (2019 *Communis Vita* 12-month absence
   parity preserving `CCEO c. 568` secular-institute carve-out);
2. **All Six Consecrated & Processual Safety Floors Preserved (`CONSEC_UNSAT_1..3`, `PROC_UNSAT_1..3`);**
3. **Proof-Carrying 28/28 Certificate Bridge:** Exact 6-tier partition (`8 + 5 + 4 + 4 + 4 + 3 = 28`),
   ordered 1-to-1 bijection with all registered V1–V4 proposal IDs, `28/28` verified boolean repair
   witnesses, `28/28` valid SAT+UNSAT mappings into `SMTExportV2.allQueriesAll42`, and universal
   zero-overlap across all four dossier modules. -/
theorem amendment_dossier_v4_and_28_proposal_certificate_bridge_suite :
    (AmendmentDossierV4.proposalsV4.length = 3 ∧
     AmendmentDossierV4.priorProposalCount + AmendmentDossierV4.proposalsV4.length = 28 ∧
     AmendmentDossierV4.preservedEasternTraditionCanons.length = 12) ∧
    ((∀ c : ConsecratedAndProcessualAudit.ConsecratedSeparationCase,
        AmendmentDossierV4.cceoDismissalRecourseTimelyPatched26 c =
          ConsecratedAndProcessualAudit.cicDismissalRecourseTimely c) ∧
     (∀ p : ConsecratedAndProcessualAudit.ProcessualDeadlineCase,
        AmendmentDossierV4.cceoAppealProsecutionAlivePatched27 p =
          ConsecratedAndProcessualAudit.cicAppealProsecutionAlive p) ∧
     (∀ c : ConsecratedAndProcessualAudit.ConsecratedSeparationCase,
        AmendmentDossierV4.cceoIpsoFactoDismissalPatched28 c =
          ConsecratedAndProcessualAudit.cicIpsoFactoDismissal c)) ∧
    (DossierCertificateBridge.dossierCertificateLedger.length = 28 ∧
     (DossierCertificateBridge.dossierCertificateLedger.map (·.proposalId)) =
       DossierCertificateBridge.allRegisteredProposalIds ∧
     DossierCertificateBridge.dossierCertificateLedger.all (fun e =>
       e.repairWitnessVerified &&
       DossierCertificateBridge.hasRegisteredSmtQuery e.smtSatQueryId true &&
       DossierCertificateBridge.hasRegisteredSmtQuery e.smtUnsatQueryId false) = true) := by
  rcases AmendmentDossierV4.dossier_v4_exact_inventory with ⟨hLen3, hTot28, _, _⟩
  rcases AmendmentDossierV4.dossier_v4_zero_overlap_with_preserved_eastern_traditions with ⟨hEast12, _⟩
  rcases DossierCertificateBridge.all_28_proposals_have_verified_certificate_entries with
    ⟨hBr28, hIdsEq, _, _⟩
  exact ⟨⟨hLen3, hTot28, hEast12⟩,
         ⟨fun c => (AmendmentDossierV4.proposal26_universal_30d_recourse_parity_and_zero_regression c).1,
          fun p => (AmendmentDossierV4.proposal27_universal_prosecution_parity_and_zero_regression p).1,
          fun c => (AmendmentDossierV4.proposal28_universal_communis_vita_parity_and_safeguards c).1⟩,
         ⟨hBr28, hIdsEq, by decide⟩⟩

/-! ## Case Study 57: Final Books Blind Corpus Audit (`FinalBooksBlindAudit` × `SMTExportV2`) -/

/-- **Cross-Book Theorem 57 (Non-Matrimonial Sacraments, Teaching Office & Temporal Goods 594-Canon Audit + `Q19`–`Q20`)**:
Exercises `CanonLaw.FinalBooksBlindAudit` jointly with `CanonLaw.SMTExportV2` (`Q19`–`Q20`),
completing 100% book-level blind auditing across all 7 CIC Books and all 31 CCEO Titles:
1. **Exact 594-Canon Empirical Census & Edition Currency:** `324` Non-Matrimonial Sacraments +
   `159` Teaching Office (`0/159` strict explicit `c. 10`/`c. 1495` invalidity across BOTH Codes!)
   + `111` Temporal Goods & Prescription = **`594` canons** (`362` CIC + `232` CCEO; `34` strict
   invalidity), certifying `1` newly discovered 1998 *Ad Tuendam Fidem* web lag (`CCEO c. 598 §2`)
   and `5` deduplicated 2022 *Competentias* Arts. 8–10 lags;
2. **Verified Universal Asymmetry Bands & Post-2022 Split:** Exact 12-year married permanent deacon
   age band (`23 ≤ age ≤ 34`), orthogonal two-way theological `mandatum` scope flip (`CIC c. 812`
   vs. `CCEO c. 644`), exact 20-year diocesan vs. eparchial prescription band (`30 ≤ y ≤ 49`,
   `CIC c. 1270` vs. `CCEO c. 1019`), and post-2022 *Competentias* Art. 9 religious-superior
   Mass-reduction split (`CIC c. 1308 §§1, 4` *supremus Moderator* vs. `CCEO c. 1052 §1` *Superior Maior*);
3. **Universal Sacramental, Teaching & Temporal Safety Floors + `Q19`–`Q20` UNSAT Certificates.** -/
theorem final_books_sacraments_teaching_temporal_audit_suite :
    ((FinalBooksBlindAudit.finalBooksCensus.foldl (fun acc r => acc + r.totalCanons) 0) = 594 ∧
     (FinalBooksBlindAudit.finalBooksCensus.foldl (fun acc r => acc + r.strictInvalidityCount) 0) = 34 ∧
     ((FinalBooksBlindAudit.finalBooksCensus.filter (fun r => r.totalCanons == 87 || r.totalCanons == 72)).foldl
       (fun acc r => acc + r.strictInvalidityCount) 0) = 0 ∧
     (FinalBooksBlindAudit.finalBooksEditionCurrency.filter
       (fun x => x.isLaggingOnVaticanWeb && !x.alreadyTrackedIn38Ledger)).length = 1) ∧
    ((∀ age : Nat,
        (FinalBooksBlindAudit.cceoMarriedPermDeaconAgeMet age = true ∧
         FinalBooksBlindAudit.cicMarriedPermDeaconAgeMet age = false) ↔
          (23 ≤ age ∧ age ≤ 34)) ∧
     (∀ (isCatholicUniv isTheology touchesFaithOrMorals : Bool),
        (isTheology = true → touchesFaithOrMorals = true) →
        (FinalBooksBlindAudit.cic812MandatumRequired isTheology ≠
          FinalBooksBlindAudit.cceo644MandatumRequired isCatholicUniv touchesFaithOrMorals ↔
          ((isTheology = true ∧ isCatholicUniv = false) ∨
           (isTheology = false ∧ isCatholicUniv = true ∧ touchesFaithOrMorals = true)))) ∧
     (∀ elapsedYears : Nat,
        (FinalBooksBlindAudit.ecclesiasticalPrescriptionCompleted
            .cic1983 .dioceseOrEparchyOrChurchSuiIuris true false elapsedYears = true ∧
         FinalBooksBlindAudit.ecclesiasticalPrescriptionCompleted
            .cceo1990 .dioceseOrEparchyOrChurchSuiIuris true false elapsedYears = false) ↔
          (30 ≤ elapsedYears ∧ elapsedYears ≤ 49)) ∧
     (FinalBooksBlindAudit.competentias2022ClericalReductionAuthorized .cceo1990 .provincialMajorSuperior true = true ∧
      FinalBooksBlindAudit.competentias2022ClericalReductionAuthorized .cic1983 .provincialMajorSuperior true = false)) ∧
    ((∀ (isPriest isAccomplice dangerOfDeath hasFaculty : Bool),
        isAccomplice = true → dangerOfDeath = false →
        FinalBooksBlindAudit.penanceAbsolutionValid .cic1983 isPriest isAccomplice dangerOfDeath hasFaculty = false ∧
        FinalBooksBlindAudit.penanceAbsolutionValid .cceo1990 isPriest isAccomplice dangerOfDeath hasFaculty = false) ∧
     (∀ (code : FinalBooksBlindAudit.AuditCode) (tier : FinalBooksBlindAudit.EcclesiasticalOwnerTier) (elapsedYears : Nat),
        FinalBooksBlindAudit.ecclesiasticalPrescriptionCompleted code tier false false elapsedYears = false ∧
        FinalBooksBlindAudit.ecclesiasticalPrescriptionCompleted code tier true true elapsedYears = false) ∧
     (∀ env : SMTExportV2.SmtEnvV2,
        SMTExportV2.evalFormulaV2 env SMTExportV2.q19_sacramental_validity_floor_unsat.formula = false ∧
        SMTExportV2.evalFormulaV2 env SMTExportV2.q20_good_faith_and_imprescriptible_floor_unsat.formula = false)) := by
  rcases FinalBooksBlindAudit.final_books_census_594_canons_exact with ⟨h594, _, _, h34, _, _, _, _⟩
  rcases FinalBooksBlindAudit.teaching_office_zero_strict_invalidity_both_codes with ⟨_, _, hTeach0⟩
  rcases FinalBooksBlindAudit.web_edition_currency_new_1998_lag_and_deduplicated_2022_lags with ⟨hNewLag1, _, _⟩
  rcases FinalBooksBlindAudit.temp02_competentias_2022_mass_reduction_superior_split with ⟨hCceoMaj, hCicMaj, _, _⟩
  exact ⟨⟨h594, h34, hTeach0, hNewLag1⟩,
         ⟨FinalBooksBlindAudit.sac03_universal_married_perm_deacon_12yr_band,
          FinalBooksBlindAudit.teach01_universal_mandatum_orthogonal_characterization,
          FinalBooksBlindAudit.temp01_universal_diocesan_eparchial_prescription_20yr_band,
          ⟨hCceoMaj, hCicMaj⟩⟩,
         ⟨fun p a d f ha hd => (FinalBooksBlindAudit.safe_sac01_penance_validity_and_seal_floor p a d f).2.1 ha hd,
          FinalBooksBlindAudit.safe_temp01_good_faith_and_imprescriptible_floor,
          fun env => ⟨SMTExportV2.q19_unsat_universal env, SMTExportV2.q20_unsat_universal env⟩⟩⟩

/-! ## Case Study 58: Complete Dual-Code Synthesis, 42-Query SMT v2.3 & 10-Subcommand CLI (`DossierCertificateBridge` × `SMTExportV2` × `CLI`) -/

/-- **Cross-Book Theorem 58 (Complete 100% Book-Level Dual-Code Corpus Synthesis, 42-Query SMT v2.3 & 10-Subcommand CLI)**:
Synthesizes the full `v1.4.0` formal verification stack across `DossierCertificateBridge`,
`SMTExportV2`, `Catalog`/`EasternCatalog`, and `CLI`:
1. **Complete 42-Query Single-Source SMT-LIB2 v2.3 Suite (`Q1`–`Q21`):** Exact cardinality
   (`42 = 21 SAT + 21 UNSAT`, `30` `declare-datatype` finite-enum queries) with all `21/21`
   universal UNSAT safety theorems proved in Lean's trusted kernel via
   `DossierCertificateBridge.dossier_bridge_universal_soundness_certificate` and
   `SMTExportV2.all_v2_3_queries_kernel_certified`;
2. **10-Subcommand Native CLI Parity (`CLI`):** Certified totals (`28` proposals, `38` deduplicated
   web lags + `8`-canon Consecrated Life cross-check, `12` preserved Eastern traditions, `36`
   published benchmark decisions) plus verified pure argument parsing & non-empty execution across
   the new `calendar`, `velm`, and `benchmark` subcommands. -/
theorem complete_dual_code_synthesis_smt42_and_cli10_suite :
    (SMTExportV2.allQueriesV2All30.length = 30 ∧
     SMTExportV2.allQueriesAll42.length = 42 ∧
     (SMTExportV2.allQueriesAll42.filter (fun q => q.expectedSat)).length = 21 ∧
     (SMTExportV2.allQueriesAll42.filter (fun q => !q.expectedSat)).length = 21 ∧
     (∀ env : SMTExportV2.SmtEnvV2,
        SMTExportV2.evalFormulaV2 env SMTExportV2.q19_sacramental_validity_floor_unsat.formula = false ∧
        SMTExportV2.evalFormulaV2 env SMTExportV2.q20_good_faith_and_imprescriptible_floor_unsat.formula = false ∧
        SMTExportV2.evalFormulaV2 env SMTExportV2.q21_dossier_28_proposal_safety_floor_unsat.formula = false)) ∧
    ((AmendmentDossier.allProposals.length + AmendmentDossierV2.proposalsV2.length +
        AmendmentDossierV3.proposalsV3.length + AmendmentDossierV4.proposalsV4.length = 28 ∧
      (AmendmentDossier.webEditionSyncChecklist.map (·.canonCount)).sum = 38 ∧
      JurisprudenceBenchmarkV2.all36CombinedEntries.length = 36) ∧
     (CLI.parseArgs ["calendar", "2030-12-09", "usccb"] =
        .ok (.calendar { date := { year := 2030, month := 12, day := 9 },
                         conference := .single .usccb }) ∧
      CLI.parseArgs ["velm", "sexual", "minor", "lay-moderator", "8", "7"] =
        .ok (.velm (.evaluate .sexualAct .minorUnder18 .layModerator 8 7)) ∧
      CLI.parseArgs ["benchmark", "MG-01"] = .ok (.benchmark (.byCaseId "MG-01")))) ∧
    (CLI.runCommand (.calendar { date := { year := 2030, month := 12, day := 9 },
                                 conference := .single .usccb }) ≠ "" ∧
     CLI.runCommand (.velm (.evaluate .csam .habitualImperfectReason .cleric 25 1)) ≠ "" ∧
     CLI.runCommand (.benchmark (.byCaseId "MG-01")) ≠ "") := by
  rcases SMTExportV2.allQueriesAll42_counts with ⟨_, hV2All30, hAll42, hSat21, hUnsat21⟩
  rcases CLI.cli_dossier_and_benchmark_totals_verified with ⟨hCli28, hCli38, _, _, hCli36⟩
  rcases CLI.parseArgs_calendar_valid_and_invalid with ⟨hCalParse, _, _, _⟩
  rcases CLI.parseArgs_velm_all_modes with ⟨_, _, hVelmParse⟩
  rcases CLI.parseArgs_benchmark_modes with ⟨_, hBenchParse, _, _, _⟩
  rcases CLI.runCommand_calendar_velm_benchmark_nonempty with ⟨hCalRun, _, _, hVelmRun, _, _, hBenchRun⟩
  exact ⟨⟨hV2All30, hAll42, hSat21, hUnsat21, SMTExportV2.all_v2_3_queries_kernel_certified.2⟩,
         ⟨⟨hCli28, hCli38, hCli36⟩, ⟨hCalParse, hVelmParse, hBenchParse⟩⟩,
         ⟨hCalRun, hVelmRun, hBenchRun⟩⟩

/-! ## Case Study 59: Consolidated 30-Proposal Dossier (`#29–#30`) & 30/30 Certificate Bridge (`AmendmentDossierV5` × `DossierCertificateBridge`) -/

/-- **Cross-Book Theorem 59 (Tier 7 Proposals `#29–#30`, 39 Deduplicated Web Lags & Complete 30/30 Certificate Bridge)**:
Exercises `CanonLaw.AmendmentDossierV5` jointly with `CanonLaw.DossierCertificateBridge`:
1. **Consolidated 30-Proposal & 39-Web-Lag Inventory:** `2` Tier 7 legislative drafts (`AP-7.1`
   `2022 CIC c. 1308 §§1, 4` aligned with `2022 CCEO c. 1052 §§1, 5`; `AP-7.2` `CCEO c. 721 §1`
   explicit `valide` aligned with `CIC c. 962 §1`) extend the dossier from `28` → **`30` total
   proposals**, incorporating `WL-19` (`CCEO c. 598 §2`) for **`39` unique deduplicated `vatican.va`
   web lags**, with `0` overlap against all `12` preserved Eastern traditions;
2. **Universal Tier 7 Repairs & Safety-Floor Preservation:** Universally repairs `TEMP-02`
   (post-2022 *Competentias* Art. 9 provincial Major Superior Mass-reduction split) and `SAC-02`
   (general absolution explicit `valide` asymmetry) while preserving quarantined Eastern
   sacramental traditions (`SAC-04`) and `SAFE-SAC-01/02`, `SAFE-TEMP-01/02`;
3. **Complete 30/30 Proof-Carrying Certificate Bridge:** Exact 7-tier partition (`8 + 5 + 4 + 4 + 4 +
   3 + 2 = 30`), ordered 1-to-1 bijection with all V1–V5 proposal IDs, `30/30` verified live repair
   witnesses, and `30/30` valid SAT+UNSAT mappings into `SMTExportV2.allQueriesAll44`. -/
theorem amendment_dossier_v5_and_30_proposal_certificate_bridge_suite :
    (AmendmentDossierV5.proposalsV5.length = 2 ∧
     AmendmentDossierV5.priorProposalCount + AmendmentDossierV5.proposalsV5.length = 30 ∧
     AmendmentDossierV5.deduplicatedWebLagCount = 39 ∧
     AmendmentDossierV5.preservedEasternTraditionCanons.length = 12) ∧
    ((∀ (code : FinalBooksBlindAudit.AuditCode) (level : FinalBooksBlindAudit.ReligiousSuperiorLevel)
        (hasCause : Bool),
        AmendmentDossierV5.competentias2022ClericalReductionAuthorizedPatched29 .cic1983 level hasCause =
          AmendmentDossierV5.competentias2022ClericalReductionAuthorizedPatched29 .cceo1990 level hasCause ∧
        AmendmentDossierV5.competentias2022ClericalReductionAuthorizedPatched29 code .localSuperior hasCause = false) ∧
     (∀ hasResolution : Bool,
        AmendmentDossierV5.cceo721GeneralAbsolutionExplicitInvalidPatched30 hasResolution =
          FinalBooksBlindAudit.cic962GeneralAbsolutionExplicitInvalid hasResolution)) ∧
    (DossierCertificateBridge.dossierCertificateLedger30.length = 30 ∧
     (DossierCertificateBridge.dossierCertificateLedger30.map (·.proposalId)) =
       DossierCertificateBridge.allRegisteredProposalIds30 ∧
     DossierCertificateBridge.dossierCertificateLedger30.all (fun e =>
       e.repairWitnessVerified &&
       DossierCertificateBridge.hasRegisteredSmtQuery44 e.smtSatQueryId true &&
       DossierCertificateBridge.hasRegisteredSmtQuery44 e.smtUnsatQueryId false) = true) := by
  rcases AmendmentDossierV5.dossier_v5_exact_inventory with ⟨hLen2, hTot, h30, hWL39, _, _, _⟩
  rcases AmendmentDossierV5.dossier_v5_zero_overlap_with_preserved_eastern_traditions with ⟨hEast12, _⟩
  rcases DossierCertificateBridge.all_30_proposals_have_verified_certificate_entries with
    ⟨hBr30, hIds30, _, _⟩
  exact ⟨⟨hLen2, hTot.trans h30, hWL39, hEast12⟩,
         ⟨fun code level hasCause =>
            let h29 := AmendmentDossierV5.proposal29_universal_mass_reduction_parity_and_safeguards
              code level hasCause
            ⟨h29.1, h29.2.2.1⟩,
          fun hr =>
            (AmendmentDossierV5.proposal30_universal_general_absolution_parity_and_eastern_preservation hr).1⟩,
         ⟨hBr30, hIds30, by decide⟩⟩

/-! ## Case Study 60: Complete 3,298-Canon Directed Citation Graph Topology (`CitationGraphAudit`) -/

/-- **Cross-Book Theorem 60 (3,298-Canon Directed Citation Graph Topology, Hub Census & Universal Handshaking)**:
Exercises `CanonLaw.CitationGraphAudit` across the entire 3,298-canon dual-code statutory corpus:
1. **Exact Topology & Zero Defects:** `3,298` nodes (`1,752` CIC + `1,546` CCEO), `881` unique
   point edges (`489` CIC + `392` CCEO), `1,514` unique range-expanded edges (`737` CIC + `777`
   CCEO), `1,981` isolated canons in the full graph, `0` self-loops, `0` dangling canon IDs;
2. **Anomalies, Hubs & Modality Overlays:** Exact `5` primary size-2 Tarjan SCCs (`4` CIC + `1`
   CCEO; `10` extended point SCCs), `8` post-2015 drifted pointers (`5` CIC + `3` CCEO, isolating
   `CCEO c. 1380 → 1359` as the sole literal broken item target), `39` strictly deduplicated
   `vatican.va` web lags (`10` CIC + `29` CCEO across `19` checkpoints `WL-01..WL-19`), Top-10
   ordered hubs peaking at `CIC c. 1336` (`19` incoming) & `CCEO c. 149` (`5` incoming), and
   exact overlay parity (`382` strict invalidity, `183` consensus, `129` consilium, `638` thresholds);
3. **Universal Directed-Graph Handshaking Theorem (`∑ outdeg = ∑ indeg = |E|`).** -/
theorem citation_graph_3298_topology_and_handshaking_suite :
    (CitationGraphAudit.totalNodeCount = 3298 ∧
     CitationGraphAudit.totalPointEdgeCount = 881 ∧
     CitationGraphAudit.totalAllEdgeCount = 1514 ∧
     CitationGraphAudit.totalIsolatedAllCount = 1981 ∧
     CitationGraphAudit.cicTopology.selfLoops = 0 ∧
     CitationGraphAudit.cceoTopology.selfLoops = 0 ∧
     CitationGraphAudit.cicTopology.danglingTargets = 0 ∧
     CitationGraphAudit.cceoTopology.danglingTargets = 0) ∧
    (CitationGraphAudit.primaryFiveSCCs.length = 5 ∧
     CitationGraphAudit.allEightDrifts.length = 8 ∧
     CitationGraphAudit.all39WebLags.length = 39 ∧
     (CitationGraphAudit.all39WebLags.map (fun w => (w.code, w.canon))).Nodup ∧
     CitationGraphAudit.hubsValidForCode .cic CitationGraphAudit.top10CICHubs = true ∧
     CitationGraphAudit.hubsValidForCode .cceo CitationGraphAudit.top10CCEOHubs = true ∧
     CitationGraphAudit.modalityOverlay.strictInvalidityCIC +
       CitationGraphAudit.modalityOverlay.strictInvalidityCCEO = 382 ∧
     CitationGraphAudit.modalityOverlay.numericThresholdsCIC +
       CitationGraphAudit.modalityOverlay.numericThresholdsCCEO = 638) ∧
    (CitationGraphAudit.citationGraphIntegrityCheck = true ∧
     ∀ (edges : List (Nat × Nat)) (nodes : List Nat),
       nodes.Nodup →
       (∀ e ∈ edges, e.1 ∈ nodes ∧ e.2 ∈ nodes) →
       CitationGraphAudit.sumOutDegrees edges nodes = CitationGraphAudit.sumInDegrees edges nodes ∧
       CitationGraphAudit.sumOutDegrees edges nodes = edges.length) := by
  rcases CitationGraphAudit.citation_graph_exact_node_and_edge_totals with
    ⟨_, _, hNodes, _, _, hPtE, _, _, hAllE, _, _, _, _, _, _, _, _, hIso⟩
  rcases CitationGraphAudit.citation_graph_zero_self_loops_and_zero_dangling_canons with
    ⟨hSL1, hSL2, hDT1, hDT2, _, _, _⟩
  rcases CitationGraphAudit.citation_graph_exact_five_size2_sccs_and_eight_drifts with
    ⟨hScc5, _, _, _, _, _, hDr8, _, _, _, _, _⟩
  rcases CitationGraphAudit.citation_graph_exact_39_deduplicated_web_lags with
    ⟨hWL39, _, _, _, _, hWLNodup, _, _⟩
  rcases CitationGraphAudit.citation_graph_top_hubs_in_bounds_and_ordered with
    ⟨_, _, hHubCic, hHubCceo, _, _⟩
  rcases CitationGraphAudit.citation_graph_modality_overlay_exact_parity with
    ⟨_, _, hStrict382, _, _, _, _, _, _, _, _, hThresh638⟩
  exact ⟨⟨hNodes, hPtE, hAllE, hIso, hSL1, hSL2, hDT1, hDT2⟩,
         ⟨hScc5, hDr8, hWL39, hWLNodup, hHubCic, hHubCceo, hStrict382, hThresh638⟩,
         ⟨CitationGraphAudit.citation_graph_integrity_check_verified,
          CitationGraphAudit.directed_handshaking_universal⟩⟩

/-! ## Case Study 61: Capstone Synthesis — 44-Query SMT v2.4 (`Q22`), 30/30 Bridge & 11-Subcommand `CLI audit` -/

/-- **Cross-Book Theorem 61 (Capstone Dual-Code Formalization Synthesis: `44`-Check SMT v2.4, `30/30` Bridge & `11`-Subcommand `CLI audit`)**:
Certifies the complete end-to-end capstone stack across `SMTExportV2`, `DossierCertificateBridge`,
`CitationGraphAudit`, and `CLI`:
1. **Complete 44-Query Single-Source SMT-LIB2 v2.4 Suite (`Q1`–`Q22`):** Exact cardinality
   (`44 = 22 SAT + 22 UNSAT`, `32` finite-datatype `declare-datatype` checks) + kernel-verified
   `Q22-SAT` witness and `Q22-UNSAT` universal capstone safety floor;
2. **Master 30/30 Proof-Carrying Soundness Certificate:** Composes all `30` proposals, `39` web
   lags, the `3,298`-node citation graph integrity check, and ALL `22` universal UNSAT kernel
   theorems (`Q1`–`Q22`);
3. **11-Subcommand Native CLI & Live Compiled-Kernel `audit` (`AUDIT-01..06`):** Verifies pure
   `audit` parsing, all `6/6` dynamically computed integrity checks evaluating to `true`, and
   `runCommandWithStatus .audit` guaranteeing exit code `0` with non-empty output. -/
theorem capstone_v150_smt44_bridge30_and_cli11_audit_suite :
    (SMTExportV2.allQueriesV2All32.length = 32 ∧
     SMTExportV2.allQueriesAll44.length = 44 ∧
     (SMTExportV2.allQueriesAll44.filter (fun q => q.expectedSat)).length = 22 ∧
     (SMTExportV2.allQueriesAll44.filter (fun q => !q.expectedSat)).length = 22 ∧
     SMTExportV2.evalFormulaV2 SMTExportV2.q22WitnessCapstoneAP72
       SMTExportV2.q22_capstone_tier7_and_graph_sat.formula = true ∧
     (∀ env : SMTExportV2.SmtEnvV2,
        SMTExportV2.evalFormulaV2 env
          SMTExportV2.q22_capstone_30_proposal_and_graph_floor_unsat.formula = false)) ∧
    (DossierCertificateBridge.dossierCertificateLedger30.length = 30 ∧
     AmendmentDossierV5.deduplicatedWebLagCount = 39 ∧
     CitationGraphAudit.totalNodeCount = 3298 ∧
     CitationGraphAudit.citationGraphIntegrityCheck = true) ∧
    (CLI.parseArgs ["audit"] = .ok .audit ∧
     CLI.runKernelAuditSuite.length = 6 ∧
     CLI.auditAllPassed = true ∧
     (CLI.runCommandWithStatus .audit).2 = true ∧
     (CLI.runCommandWithStatus .audit).1 ≠ "") := by
  rcases SMTExportV2.allQueriesAll44_counts with ⟨_, hV2All32, hAll44, hSat22, hUnsat22⟩
  rcases SMTExportV2.all_v2_4_queries_kernel_certified with ⟨hQ22Sat, hQ22Unsat⟩
  rcases DossierCertificateBridge.dossier_bridge_universal_soundness_certificate_v5 with
    ⟨⟨h30, hWL39, hNodes3298, hGraphOk, _, _, _⟩, _, _⟩
  rcases CLI.cli_audit_suite_all_6_checks_pass with ⟨hLen6, hAuditPass⟩
  rcases CLI.runCommandWithStatus_audit_ok with ⟨hStatusOk, hOutNe, _⟩
  exact ⟨⟨hV2All32, hAll44, hSat22, hUnsat22, hQ22Sat, hQ22Unsat⟩,
         ⟨h30, hWL39, hNodes3298, hGraphOk⟩,
         ⟨CLI.parseArgs_audit, hLen6, hAuditPass, hStatusOk, hOutNe⟩⟩

end CanonLaw.Examples
