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
import CanonLaw.Examples

/-!
# Lean 4 Formalization of the Complete 1983 Code of Canon Law (*Codex Iuris Canonici*)

Root library module aggregating all **58 Lean 4 submodules (59 library files,
complemented by 2 native executable entrypoints `MainSMT.lean` and `MainCLI.lean`
= 61 `.lean` files total)** spanning all seven Books (Canons 1–1752) of the 1983
Code of Canon Law, the complete zero-gap 1,546-canon partition of its Eastern
counterpart the 1990 *Codex Canonum Ecclesiarum Orientalium* (CCEO, Preliminary
Canons + Titles I–XXX = 3,298 dual-code canons), surrounding universal and
multi-conference particular legislation (including the permanent 2023 20-article
*Vos Estis Lux Mundi* and a verified Gregorian Easter *computus* & UNLY 1969
liturgical precedence engine), the complete official corpus of Authentic
Interpretations (1984–2025) operationalized in permutation-invariant defeasible
logic, preference-based Dyadic Deontic Logic resolving Chisholm's Paradox across
five canonical Contrary-to-Duty chains, *Dignitas Connubii* (2005) and Roman Rota,
Penal/DDF, Eastern & Apostolic Signatura jurisprudence empirically validated
against 36 published ecclesiastical decisions bridged into 3-valued open-texture
sensitivity analysis and an interactive What-If Evidence Toggle engine, multi-step
temporal state machines, direct single-source-of-truth Lean 4 → SMT-LIB2 (`QF_LIA`
and `declare-datatype` finite enums with live Z3 `(get-model)` runtime verification
inside Lean across 44 native checks) and Z3-backed kernel-checked proof certificates,
an 11-subcommand pure native command-line interface (`canon-cli`, including
compiled-kernel `audit`), verbatim Latin *Editio Typica* anchors, a complete
3,298-canon directed citation-graph topology & hub census, empirical modality/discretion,
non-penal governance (`consensus`/`consilium`) & dispensation-deadlock,
consecrated-life & 710-canon processual-deadline, final-books (non-matrimonial
Sacraments, Teaching Office & Temporal Goods — completing 100% book-level blind
auditing across all 7 CIC Books and all 31 CCEO Titles), and blind edge-case
stress-test audits, post-2023 *Vocare Peccatores* differential verification, deep
Eastern-code comparative subsystems, multi-book atomic SMT discovery certificates,
a consolidated 30-proposal / 39-unique-web-lag machine-readable JCD canonist
amendment proposal dossier, and a proof-carrying 30/30 proposal certificate bridge
(incorporating 1942 Pius XII & 1987–1988 St. John Paul II Rota Allocutions, 1969
*Universal Norms on the Liturgical Year* [UNLY], 1996 *Universi Dominici Gregis*,
1998 *Ad Tuendam Fidem*, 2005 *Dignitas Connubii*, 2007 *De aliquibus mutationibus*,
2009 *Omnium in Mentem*, 2012 DBK *Kirchenaustritt* General Decree, 2013 *Normas
nonnullas*, 2015 *Mitis Iudex Dominus Iesus* & *Mitis et Misericors Iesus*, 2016
*De Concordia inter Codices*, 2019 *Communis Vita*, 2021 revised Book VI *Pascite
Gregem Dei* & revised *Sacramentorum Sanctitatis Tutela*, 2022 *Competentias
quasdam decernere*, *Recognitum Librum VI* & *Praedicate Evangelium*, 2023
*Expedit ut iura*, *Vocare Peccatores* & permanent *Vos Estis Lux Mundi*, all 30
official *AAS* Authentic Interpretation *dubia* [1984–2016] and 13 official DLT
Normative Clarifications [1997–2025, through April 7, 2025 *AAS* 117 (2025)
409–411], USCCB / CCCB / CBCEW / DBK Complementary Norms, CICLSAL alienation
thresholds, and the Jan 23, 2025 Dicastery for Divine Worship Note `Prot. n. 51/25`):

- `CanonLaw.Basic` — Shared canonical foundations (`Person`, `BaptismStatus`,
  `ClericalState`, `AuthorityLevel`, `LawOrigin`, `ActOutcome`, `KinshipRelation`,
  Roman-method consanguinity, and affinity).
- `CanonLaw.GeneralNorms` — **Book I: General Norms (Part I)** (cc. 1–16, 23–99,
  108–110, 124–128, 145–163, 184–203: laws, custom, rescripts, privileges,
  dispensations, physical persons/age/kinship, juridic acts, offices, prescription,
  and computation of time).
- `CanonLaw.GovernanceAndElections` — **Book I: General Norms (Part II)** (cc. 17–22,
  100–107, 111–123, 129–144, 164–183: strict interpretation, *lacuna legis* penal
  exclusion, civil-law canonization, domicile/quasi-domicile, 2016 *De Concordia*
  *sui iuris* ascription, juridic persons & c. 119 collegial voting, governance
  subdelegation & c. 144 *Ecclesia supplet*, canonical elections & 2/3 postulation).
- `CanonLaw.PeopleOfGod` — **Book II: The People of God (Part I)** (cc. 204–207,
  265–272, 290–293, 330–341, 368–430, 515–552, 573–606, 641–661: faithful, clerical
  incardination & loss of clerical state, supreme authority of Pope & College of
  Bishops, particular churches, *sede impedita*/*sede vacante*, parishes/pastors,
  and novitiate/religious profession).
- `CanonLaw.CuriaAndConsecratedLife` — **Book II: The People of God (Part II)**
  (cc. 273–289, 298–329, 342–359, 431–514, 553–572, 607–616, 684–746: clerical
  obligations & c. 288 permanent-deacon scope, public/private associations & c. 316,
  Synod of Bishops, College of Cardinals < 80, Particular Councils, Episcopal
  Conferences 2/3 + *recognitio*, Diocesan Curia & *sede vacante* council split,
  religious houses, 1983/2022 exclaustration, 2019/2022/2023 dismissal reforms,
  secular institutes, and societies of apostolic life).
- `CanonLaw.TeachingOffice` — **Book III: The Teaching Function of the Church**
  (cc. 747–833: 4-tier magisterial assent ladder incl. *Ad Tuendam Fidem*, doctrinal
  deviations, preaching & homily reservation, missionary activity & catechumenate,
  Catholic schools & universities, *mandatum*, social communications, censor *nihil
  obstat*/*imprimatur* & religious publishing, and Profession of Faith).
- `CanonLaw.Sacraments` — **Book IV, Part I: The Seven Sacraments**
  (cc. 840–1054, plus cc. 290, 1055, 1335 §2: validity vs. liceity across all
  seven sacraments).
- `CanonLaw.Marriage` — **Book IV, Part I, Title VII: Matrimonial Law**
  (cc. 1055–1140, incl. *Omnium in Mentem*: all 12 diriment impediments,
  dispensation boundaries, consent defects, and canonical form).
- `CanonLaw.MarriageRemedies` — **Book IV, Part I Remedies, Privileges & Discipline**
  (cc. 872–874, 892–893, 945–958, 992–997, 1141–1165: *ratum et consummatum*
  indissolubility, non-consummated/Pauline/Petrine dissolution, separation & 6-month
  tacit condonation, simple convalidation & *sanatio in radice*, sacramental
  sponsors, Mass offerings/stipends, and indulgences).
- `CanonLaw.SacredTimesAndPlaces` — **Book IV, Parts II–III: Other Acts of
  Divine Worship, Sacred Places & Sacred Times** (cc. 1166–1253: sacramentals,
  exorcism, Liturgy of the Hours, funerals, vows & oaths, churches/oratories/chapels/
  shrines/altars/cemeteries, universal Holy Days, and fasting/abstinence ladder).
- `CanonLaw.TemporalGoods` — **Book V: The Temporal Goods of the Church**
  (cc. 1254–1310: ecclesiastical goods, offerings/diocesan taxation/collections/
  prescription, clergy sustenance funds, collegial administration, *canonizatio legis
  civilis*, alienation thresholds/consents/patrimonial worsening/leasing/nepotism
  bar, and pious wills/foundations).
- `CanonLaw.Penal` — **Book VI: Penal Sanctions in the Church (Part I)** (2021
  revised *Pascite Gregem Dei*, cc. 1311–1312, 1321–1325, 1336–1340, 1354–1361,
  1364–1365, 1370–1371, 1378–1379 §3, 1382, 1384, 1386–1388, 1397–1399 + c. 976:
  imputability, c. 1323 exemptions, c. 1324 §3 shield, core delicts, and remission).
- `CanonLaw.PenalProcedureAndDelicts` — **Book VI: Penal Sanctions (Part II)**
  (2021 revised *Pascite Gregem Dei*, cc. 1313–1320, 1326–1335, 1362–1363,
  1366–1395: *lex mitior*, penal precepts, aggravating factors, attempt & necessary
  accomplices, declared vs. undeclared censure effects, 3/7/20-year prescription,
  remaining 2021 particular delicts, and Book V → Book VI c. 1376 bridge).
- `CanonLaw.Processes` — **Book VII: Processes (Part I)** (cc. 1404–1445, 1607–1627,
  1641–1644, 1671–1712, 1732–1739, incl. 2015 *Mitis Iudex*: *Prima Sedes*,
  collegiate tribunals, Defender of the Bond, moral certitude, sentence nullity,
  *res iudicata*, *processus brevior*, documentary process, and hierarchical recourse).
- `CanonLaw.TrialsAndProcedures` — **Book VII: Processes (Part II)** (cc. 1446–1606,
  1628–1670, 1717–1731, 1740–1752 + c. 1342 §2, 2015 *Mitis Iudex* cc. 1678 §3,
  1691 §2: judge recusal & multi-instance bar, absolute confessional seal witness
  incapacity, single witness, experts, publication of acts, appeals, *restitutio in
  integrum*, oral process nullity for marriage, penal trial vs. extrajudicial decree
  limits, pastor removal/transfer, and c. 1752 *Salus animarum suprema lex*).
- `CanonLaw.Catalog` — **Zero-Gap 1,752-Canon Coverage Registry** (machine-checked
  contiguous, non-overlapping partition of Canons 1–1752 across all 7 Books and
  15 domain modules).
- `CanonLaw.CrossCodeHunter` — **Cross-Code Contradiction & Historical Calibration
  Analyzer** (independent atomic clauses for CIC 1983 vs. CCEO 1990, automated
  rediscovery of 2009 *Omnium in Mentem* and 2016 *De Concordia* defects, four
  active matrimonial/form divergences across 576 states, and verified zero-regression
  patches).
- `CanonLaw.LacunaHunter` — **Statutory Lacuna, Competence Deadlock & Threshold
  Asymmetry Analyzer** (2023 *Expedit ut iura* calibration & intra-code recourse
  asymmetry, c. 144 §2 × c. 1112 lay delegation lacuna, *sede vacante* × *processus
  brevior* deadlock, 52-state age sweep, cc. 1078–1080 *omnia parata* inversion,
  and verified zero-regression patches).
- `CanonLaw.AmendmentAuditor` — **Cross-Reference Drift Auditor & Temporal Penal
  Analyzer** (automated rediscovery of the 2021→2022 *Recognitum Librum VI*
  c. 695 §1 cross-reference drift, Book VI renumbering regression simulator, 2021
  c. 1362 §3 mid-trial prescription expiry analysis + tolling patch, Book II/IV
  dismissed-cleric celibacy trap, and c. 1324 §3 × c. 1329 §2 accomplice split).
- `CanonLaw.AuthenticInterpretations` — **Authentic Interpretations (*Per Modum
  Legis*) & Statutory Gap-Triage** (1984–2017 landmark PCLT/DLT authentic
  interpretations with *AAS* citations covering cc. 127 §1, 230 §2, 767 §1, 917,
  1103, 1382 §1, 1397 §2, plus *Mitis Iudex* c. 1687 clarifications and a formal
  15-topic Gap-Triage engine separating settled interpretations from open lacunae).
- `CanonLaw.TemporalStateMachine` — **Multi-Step Canonical Lifecycles, Unbounded
  Trace Invariants & Bounded Model Checking** (canonical world transition system,
  inductive safety/liveness proofs over arbitrary event traces of unbounded length,
  sound & complete bounded trace explorer, and shortest-witness counterexample
  discovery across penal, sacramental, matrimonial, and governance lifecycles).
- `CanonLaw.SpecialLawsAndParticular` — **Surrounding Universal Corpus &
  Parameterized Particular Law** (2021 revised *Sacramentorum Sanctitatis Tutela*
  Arts. 1–6, 8, 16–20, 26; 2022 *Praedicate Evangelium* curial routing & Principle
  II.5 / Art. 15 lay curial governance; and Universal vs. USCCB Particular Law
  covering Holy Days + Jan 23, 2025 DDW Note `Prot. n. 51/25`, Friday Penance, and
  USCCB 2010 population-tiered c. 1292 §1 alienation thresholds).
- `CanonLaw.EasternCodeDivergences` — **Comparative Latin & Eastern Canon Law
  Beyond Marriage (CIC 1983 × CCEO 1990)** (non-matrimonial structural comparison
  across penal law [zero *latae sententiae* in CCEO c. 1408, including 2023 *Vocare
  Peccatores*], Chrismation/Confirmation minister, clerical celibacy & married
  priesthood vs. universal episcopal celibacy, Patriarchal Synod vs. Latin Episcopal
  Conference & shared papal primacy, plus an exhaustive 61-state / 14-divergence sweep).
- `CanonLaw.DefeasibleLogic` — **Defeasible & Default-Logic Canonical Meta-Interpreter**
  (general Catala-style normative precedence engine implementing CIC cc. 16 §2, 18, 20,
  24 §1, 85–86 with divine-law indefeasibility, autonomous-code separation, exact
  `List.Perm` order-invariance proofs, and four verified canonical rule bases).
- `CanonLaw.OpenTexture` — **Open-Texture Strong Kleene ($K_3$) Bilattice & Minimal
  Decision-Pivot Sensitivity Engine** (Fitting's 3-valued bilattice, classical-completion
  soundness, generic `SensitivityModel` non-pivot invariance proofs across Matrimony,
  Book VI Penal, and Book V Alienation, plus statutory doubt tie-breakers cc. 90 §2,
  1060, 1608 §4).
- `CanonLaw.SMTCertificates` — **SMT-Synthesized Counterexamples & Kernel-Checked Proof
  Certificates** (auto-generated by `tools/smt_hunter.py` with Z3 5.3.0 across 6
  multi-canon queries; Lean 4's trusted kernel independently certifies every Z3 witness,
  exhaustiveness bound, exact minimality bound, and unbounded legislative patch invariant).
- `CanonLaw.LatinAnchors` — **Verbatim Latin *Editio Typica* Statutory Anchors &
  1983–2025 Legislative Timeline CI** (12 chronologically verified enactments from
  1983 *Sacrae Disciplinae Leges* through Jan 23, 2025 DDW Note `Prot. n. 51/25`,
  54 verbatim Latin *Editio Typica* anchors spanning all 7 Books + CCEO, and universal
  amendment-window verification theorems).
- `CanonLaw.FullCorpusAudit` — **Empirical Full-Corpus Cross-Reference & Edition-Currency
  Audit** (blind parse of all 3,298 official Vatican Latin canons [1,752 CIC + 1,546 CCEO],
  directed citation graph, Top-15 blast-radius hubs & SCC cycles, 8 confirmed unpatched
  2015 matrimonial-nullity statutory drifts incl. `CCEO c. 1380 → c. 1359, nn. 2 et 3`,
  zero unpatched external penal pointer drifts, and 38 `vatican.va` web edition lags).
- `CanonLaw.VocarePeccatoresAudit` — **Differential Penal Audit: 2023 *Vocare Peccatores*
  (CCEO) vs. 2021 *Pascite Gregem Dei* (CIC Book VI)** (Z3 5.3.0 differential verification
  over all 23 amended CCEO canons and 2021 CIC Book VI, certifying 24 findings partitioned
  into 14 residual technical harmonization gaps, 2 shared post-2023 defects, and 8
  intentional Eastern canonical traditions).
- `CanonLaw.MultiBookBlindHunter` — **Multi-Book Atomic SMT Discovery Certificates**
  (Z3 5.3.0 54-variable atomic discovery across Religious Temporal Goods / Books II–V–VI–VII
  [c. 1292 §3 / c. 1376 culpability boundary, c. 1298 inverse duality, *sede vacante* c. 638 §4
  stall, 10-day *remonstratio* trap, three-way USCCB/CICLSAL USD split bands] and dual-code
  *Sanatio in Radice* [ceased divine impediments, Patriarch vs. Diocesan Bishop biconditional,
  c. 1162 §2 retroactivity gap, mixed-rite c. 1112 split, and 4 safety invariants]).
- `CanonLaw.AuthenticInterpretationsComplete` — **Complete Official Authentic Interpretations
  Corpus (1984–2025) & Library Cross-Check** (all 30 officially promulgated *per modum legis*
  *AAS* Authentic Interpretation *dubia* across all 28 decrees [1984–2016] plus 13 official
  *Praedicate Evangelium* art. 177 Normative Clarifications & Papal Allocution [1997–2025,
  including April 7, 2025 *AAS* 117 (2025) 409–411 on c. 535 Baptismal Registers] = 43
  chronologically verified instruments covering all 7 CIC Books, 16 executable evaluators,
  and an exact four-way library cross-check partition surfacing 18 refinements).
- `CanonLaw.EasternCatalog` — **Zero-Gap 1,546-Canon CCEO Registry & 3,298-Canon Dual-Code
  Partition** (machine-checked contiguous, non-overlapping partition of Canons 1–1546 of the
  1990 *Codex Canonum Ecclesiarum Orientalium* across all 31 official Titles and 114 sections,
  referencing all 8 CCEO-covering modules with an exact four-way coverage breakdown and
  combined 3,298-canon universal Catholic canon law registry).
- `CanonLaw.EasternCodeCore` — **Deep CCEO 1990 Core Formalization & Z3 Comparative Replay**
  (Z3 5.3.0 61-variable / 29-query synthesis and Lean 4 kernel proofs across unified Eastern
  initiation & infant Holy Communion [CCEO cc. 697, 710 vs. CIC c. 913], Eastern marriage form
  & Patriarchal impediment dispensation scope [cc. 795, 828–835], Patriarchal Ordinary Tribunal
  [cc. 1059, 1063 §3, 1065], 2015 *Mitis et Misericors Iesus* [cc. 1365, 1369–1373], Eastern
  hierarchical recourse [cc. 999–1006], and Patriarchal alienation tiers including the exact
  `(maxSum, 2 * maxSum]` double-maximum band [cc. 1036 §§1–4, 1038 §2]).
- `CanonLaw.BlindDiscoveryV2` — **Inter-Ritual Ascription & Papal Interregnum SMT Certificates**
  (Z3 5.3.0 46-variable / 14-query blind discovery and Lean 4 kernel proofs across *sui iuris*
  ascription/transfer × bi-ritualism × marriage form [2016 *De Concordia* CIC cc. 111–112,
  1108 §3, 1109 vs. CCEO cc. 29–38, 828–830: invisible-Eastern trap, widowhood return asymmetry,
  c. 112 vs. c. 33 sex asymmetry, post-2016 parity vs. unwed-mother divergence] and *sede
  apostolica vacante* / conclave constitutional law [*Universi Dominici Gregis* 1996 + 2007
  *De aliquibus mutationibus* + 2013 *Normas nonnullas* + CIC cc. 332–335, 340 + *Praedicate
  Evangelium* Arts. 18, 190]).
- `CanonLaw.RefinedDefeasibleCorpus` — **Refined Defeasible Rule Layer Closing All 18 Official
  Interpretive Nuances** (operationalizes all 18/18 refining entries in
  `AuthenticInterpretationsComplete.surfacedLibraryRefinements` plus 2 additional landmark
  rulings [1990 c. 119 n. 1° blank ballots & April 7, 2025 *AAS* 117 (2025) 409–411 c. 535
  Baptismal Register non-erasure] inside `DefeasibleLogic.resolveDefeasible`, with machine-checked
  18/18 bijection and arbitrary `List.Perm` order-invariance proofs across all 20 rule bases).
- `CanonLaw.DignitasAndRota` — ***Dignitas Connubii* (2005, Reconciled with 2015 *Mitis Iudex*)
  & Landmark Roman Rota Jurisprudence Bridged to `OpenTexture`** (6-entry *Dignitas Connubii*
  reconciliation catalog, Defender of the Bond Art. 56 & mandatory experts Arts. 203–213, Pius
  XII 1942 *AAS* 34 moral certitude vs. preponderance, St. John Paul II 1987–1988 *AAS* 79–80
  c. 1095 *difficultas* vs. *incapacitas*, c. 1101 §2 simulation & c. 1097 §2 *error redundans*,
  and monotone Strong Kleene $K_3$ evidentiary refinement proofs into `CanonLaw.OpenTexture`).
- `CanonLaw.AmendmentDossier` — **Machine-Readable JCD Canonist Amendment Proposal Dossier**
  (deterministically generated by `tools/amendment_dossier.py` in lockstep with
  `dossier/amendment_proposals.json` and `dossier/AMENDMENT_PROPOSALS.md`: 17 formal legislative
  drafts across 3 tiers [8 mechanical 2015 cross-reference restorations, 5 post-2023 *Vocare
  Peccatores* harmonizations, 4 dual-code structural/*lacuna* drafts], 38 strictly non-legislative
  `vatican.va` web-edition sync items, and a 12-item preserved Eastern traditions exclusion ledger
  with kernel-checked zero-overlap guarantee).
- `CanonLaw.CorpusModalityAudit` — **Full-Corpus Modality, Numeric Threshold & CIC–CCEO
  Asymmetry Certification** (deterministically generated by `tools/corpus_modality_audit.py`
  across all 3,298 official Vatican Latin canons: `CIC c. 10` / `CCEO c. 1495` strict explicit
  invalidity scan [183 CIC vs. 199 CCEO = 382, proving strictly higher Eastern validity density
  and 0/87 in CIC Book III], 638 numeric/temporal/age/quorum/degree threshold canons, 14
  verbatim-verified Z3-synthesized CIC↔CCEO asymmetries [incl. administrative silence 3 mo vs.
  60+30d re-petition, presbyter age 25 vs. 24, baptismal sponsor `valide fungatur` & spouse bar,
  vacant-see majority & celibacy, disjoint monastic novitiate durations 12–24 vs. 36 mo, bishop
  possession 2 vs. 4 mo], and 6 converged cross-code equivalence proofs).
- `CanonLaw.ParticularLawMatrix` — **Multi-Jurisdictional Particular Law Matrix** (Z3 5.3.0
  synthesis and Lean 4 kernel replay across five jurisdictions — Universal CIC, USCCB, CCCB
  Canada, CBCEW England & Wales, and DBK Germany — covering Holy Days of Obligation, Friday
  penance & fasting, c. 1083 §§1–2 marriage age liceity vs. universal 16M/14F validity floor,
  the Sept 20, 2012 DBK *Kirchenaustritt* General Decree × 2009 *Omnium in Mentem* dual-status
  & cross-border relocation paradox, and 5 universal-floor UNSAT invariants).
- `CanonLaw.SMTExport` — **Direct Lean 4 → SMT-LIB2 (`QF_LIA`) Single-Source-of-Truth Compiler**
  (deeply embedded `QF_LIA` AST, algebraic evaluation laws, pure SMT-LIB2 2.6 script emitter
  with universal directive proofs, and 6 canonical SAT/UNSAT query pairs [= 12 checks] whose
  exact Lean ASTs are both kernel-certified in Lean 4 and executed live by Z3 via the `canon-smt`
  executable `MainSMT.lean`, eliminating any manual Python-to-Lean transcription gap).
- `CanonLaw.DeonticCTD` — **Dyadic Deontic Logic & Canonical Contrary-to-Duty (CTD) Reasoning**
  (Hansson / Lewis / Carmo–Jones finite `PreferenceModel` semantics with Limit Assumption,
  computable evaluators, constructive permission/prohibition duality, universal consistency,
  Rational & Cautious Monotony, machine-checked proof of monadic SDL Chisholm collapse vs.
  dyadic consistency blocking factual detachment, and five canonical CTD chains spanning
  cc. 976/1357 §3, cc. 1291–1296/128, c. 1211, cc. 1073/1156–1165, and c. 665 §2 × 2019
  *Communis Vita* c. 694 §1 n. 3°).
- `CanonLaw.CLI` — **Native Command-Line Query Interface (`canon-cli`, 11 Subcommands)** (pure,
  total argument parser, structured terminal formatters, and kernel-checked parsing/dispatch
  theorems powering `MainCLI.lean` across dual-code canon lookup [1,752 CIC + 1,546 CCEO],
  5-jurisdiction particular law, conclave constitutional evaluation, 3-valued open-texture
  sensitivity, live Gregorian liturgical calendar & DDW 2025 non-transfer evaluation, 2023 VELM
  4-instrument diagnostics, 36-case published jurisprudence benchmark, the consolidated 30-proposal /
  39-web-lag JCD amendment dossier, compiled corpus statistics, and the self-contained 6-check
  compiled-kernel `audit` suite).
- `CanonLaw.VosEstisLuxMundi` — **2023 Permanent *Vos Estis Lux Mundi* (20 Articles) Bridged to
  2021 SST & Revised Penal Codes** (March 25, 2023 permanent text inserting Art. 10, *adultus
  vulnerabilis* Art. 1 §2 b), Art. 6 d)/f) public clerical associations & lay moderators of
  international associations, Art. 3 §1 / Art. 4 §1 absolute sacramental seal & clerical
  internal-forum immunity, Art. 8 §2 senior-suffragan recusal & Art. 9 Eastern routing,
  Dicastery-instructed timelines, 4-instrument vulnerable-adult inclusion hierarchy, and the
  lay-moderator pre-adulthood prescription gap).
- `CanonLaw.LiturgicalCalendar` — **Gregorian Easter *Computus*, UNLY 1969 Precedence &
  5-Conference Calendar Evaluator** (pure underflow-free `Nat` JDN arithmetic & Meeus/Jones/Butcher
  Easter *computus* verified across `2000`–`2100`, all 13 UNLY Table ranks, automatic transfer
  engine for Immaculate Conception / St. Joseph / Annunciation / June solemnities, 140-year
  Good Friday = March 25 drought [`2017`–`2156`] & exact `2039`/`2050` clarification, Jan 23, 2025
  DDW `Prot. n. 51/25` non-transfer enforcement, and 5-jurisdiction obligation/penance evaluation).
- `CanonLaw.SMTExportV2` — **Single-Source Lean 4 → SMT-LIB2 v2.4 (`declare-datatype` Enums &
  Runtime Z3 `(get-model)` Verification)** (finite algebraic datatypes `(declare-datatype ...)`,
  semantic-preserving lift from `SMTExport`, pure total S-expression `(get-model)` parser directly
  in Lean 4, and 16 high-complexity dual-code/multi-book pairs [`Q7`–`Q22`, `44` combined native
  checks] with live runtime Z3 model verification inside `MainSMT.lean` / `lake exe canon-smt`).
- `CanonLaw.NoveltyStressTests` — **Blind Novelty & Edge-Case Stress-Test Certification**
  (deterministically backed by `tools/novelty_stress_hunter.py` and `tools/novelty_stress_report.json`:
  non-linear 4-instrument CSAM inclusion inversion [`SST ⊂ CCEO ⊂ CIC = VELM` vs. sexual delicts
  `CCEO ⊂ SST = CIC ⊂ VELM`] & `37/60` fragmented profiles, blind 68-canon mandatory-vs-facultative
  penal discretion audit isolating `CCEO c. 1440` as the sole surviving purely facultative specific
  delict and `CIC c. 1382 §1` vs. `2023 CCEO c. 1442 §1` reversed add-on, 3,298-canon zero-orphan
  & 5 size-2 SCC audit incl. `[1358, 1361]`, and live `36,524`-day `2025–2124` 5-Conference sweep).
- `CanonLaw.AmendmentDossierV2` — **Legislative Amendment Dossier Expansion (Proposals `#18–#21`)**
  (verbatim official Latin *Textus Vigens* and *Textus Emendatus Propositus* drafts `AP-4.1`..`AP-4.4`
  extending `AmendmentDossier` from `17` → `21` legislative proposals: `2021 SST Art. 6 n. 2°` CSAM
  inversion repair, `CCEO c. 1440` mandatory alignment saving `c. 671`, `2021 CIC c. 1382 §1`
  clerical add-on parity, and `CIC c. 1362 §1 n. 2°` / `CCEO c. 1152 §2 n. 2°` × `2023 VELM Art. 6 f)`
  minor-abuse prescription reform, with zero-regression and universal safety-floor proofs).
- `CanonLaw.NonPenalBlindAudit` — **Second-Wave Non-Penal Governance (`consensus` vs. `consilium`)
  & Dispensation-Authority Deadlock Audit** (deterministically backed by `tools/nonpenal_blind_hunter.py`
  and `tools/nonpenal_blind_report.json` across all 3,298 official Vatican Latin canons: exact
  38-division governance census [`51` CIC vs. `132` CCEO `consensus`, `> 2.9×` higher Eastern
  density], `CIC c. 127` vs. `CCEO c. 934` procedural contrasts, `8` matched governance comparisons
  incl. `GOV-01` two-way orthogonal taxation flip, `8` Z3-synthesized dispensation/irregularity
  deadlocks incl. `DISP-03` internal `c. 1047 §3`/`c. 1048` friction & `DISP-05` eparchial monastery
  vow *casus perplexus* deadlock, and `4` universal UNSAT safety floors).
- `CanonLaw.RotaSignaturaBenchmark` — **Published Roman Rota & Apostolic Signatura Validation
  Benchmark (18 Real Ecclesiastical Court Decisions)** (empirically validates the compiled Lean 4
  statutory, procedural, and $K_3$ open-texture engines against `12` published Roman Rota nullity
  decisions [`4` determinate + `8` open-texture, balanced `4+4`] and `6` Apostolic Signatura
  administrative recourse decisions [balanced `3+3`], proving exact `18/18` concordance [`11` TP,
  `7` TN, `0` FP, `0` FN], crisp zero-pivot evaluation on determinate/administrative cases, and
  singleton minimal $K_3$ pivot exposure with monotone evidentiary refinement on open-texture cases).
- `CanonLaw.AmendmentDossierV3` — **Legislative Amendment Dossier Expansion (Proposals `#22–#25`)**
  (verbatim official Latin *Textus Vigens* and *Textus Emendatus Propositus* drafts `AP-5.1`..`AP-5.4`
  extending the unified JCD dossier in lockstep with `tools/amendment_dossier.py`,
  `dossier/amendment_proposals.json`, and `dossier/AMENDMENT_PROPOSALS.md` from `21` → `25`
  proposals: `CCEO cc. 795, 797` eparchial-right monastery perpetual-vow deadlock repair, `CIC c. 1048`
  alignment with `c. 1047 §3`, `CCEO cc. 763, 767` occult ordination parity preserving Patriarchal
  `c. 767 §2`, and `CIC c. 1263` × `CCEO c. 1012 §1` dual-code taxation harmonization, with universal
  zero-regression and safety-floor proofs).
- `CanonLaw.ConsecratedAndProcessualAudit` — **Third-Wave Blind Audit: Consecrated Life Dismissal
  & 710-Canon Processual Deadline Census** (deterministically backed by
  `tools/consecrated_processual_hunter.py` and `tools/consecrated_processual_report.json` across
  the cached Vatican Latin corpus: `47`-canon Consecrated Life audit certifying `CONSEC-01` 2019
  *Communis Vita* unilateral Latin 12-month absence & `c. 729` carve-out, `CONSEC-02` 2023 *Expedit*
  16–30d temporary-profession recourse split, `CONSEC-03` 4-vs-5 council quorum & `CCEO c. 501 §2`
  judicial trial option, `8` 2022 *Competentias* web-edition lags; plus `710`-canon Book VII × CCEO
  deadline census [`70` timed canons, `14` vs. `11` `tempus utile` exact `Δ = 3`, `14/14` verified
  parity ledger] certifying `PROC-DEAD-03` `CIC c. 1634 §2` withheld-copy appeal tolling omitted in
  `CCEO c. 1315` and `PROC-DEAD-04` `CCEO c. 1151` 5-year contentious `quinquennium`).
- `CanonLaw.JurisprudenceBenchmarkV2` — **Scaled Published Jurisprudence Benchmark (36 Decisions)
  & Pure Lean 4 Interactive What-If Evidence Toggle Engine** (extends `RotaSignaturaBenchmark` from
  `18` → `36` primary-source verified published decisions by adding `6` cumulative Multi-Ground Roman
  Rota sentences [`MG-01`–`MG-06`, `14/14` per-ground match], `6` Penal/CDF-DDF/Signatura decisions
  [`PD-01`–`PD-06`], and `6` Eastern `CCEO` decisions [`EC-01`–`EC-06`], proving `36/36` concordance
  [`20` TP, `16` TN, `0` FP, `0` FN; `3 TP + 3 TN` in every V2 domain] alongside a total Strong Kleene
  $K_3$ disjunctive What-If Evidence Toggle engine with monotone refinement and pivot-flip proofs).
- `CanonLaw.AmendmentDossierV4` — **Legislative Amendment Dossier Expansion (Proposals `#26–#28`)**
  (verbatim official Latin *Textus Vigens* and *Textus Emendatus Propositus* drafts `AP-6.1`..`AP-6.3`
  extending the unified JCD dossier in lockstep with `tools/amendment_dossier.py`,
  `dossier/amendment_proposals.json`, and `dossier/AMENDMENT_PROPOSALS.md` from `25` → `28`
  proposals alongside the deduplicated 38-canon `vatican.va` web-lag ledger: `CCEO c. 552 §3`
  [governing `cc. 499, 562 §3`] 30-day temporary-vow recourse parity, `CCEO c. 1315 §3` withheld-copy
  appeal tolling parity, and `CCEO cc. 497 §§1, 3, 551` 2019 *Communis Vita* 12-month absence
  harmonization preserving `c. 568` secular institutes and all six consecrated/processual floors).
- `CanonLaw.FinalBooksBlindAudit` — **Fourth-Wave Blind Corpus Audit: Non-Matrimonial Sacraments,
  Teaching Office & Temporal Goods (594 Canons)** (deterministically backed by
  `tools/sacraments_teaching_temporal_hunter.py` and `tools/sacraments_teaching_temporal_report.json`,
  completing 100% book-level blind corpus auditing across all 7 CIC Books and all 31 CCEO Titles:
  `324` Sacraments + `159` Teaching Office [`0/159` strict explicit invalidity across BOTH Codes]
  + `111` Temporal Goods & Prescription; newly discovered 1998 *Ad Tuendam Fidem* web-edition lag
  on `CCEO c. 598 §2` + `5` deduplicated 2022 *Competentias* lags; `12`-year married permanent deacon
  age band `23..34`, orthogonal two-way `mandatum` scope flip `CIC c. 812` vs. `CCEO c. 644`,
  `20`-year diocesan vs. eparchial prescription band `30..49`, post-2022 *Competentias* Art. 9
  Mass-reduction superior split, quarantined Eastern sacramental traditions, and universal safety floors).
- `CanonLaw.DossierCertificateBridge` — **Proof-Carrying 30-Proposal Dossier Certificate Bridge**
  (constructively maps all `30` legislative proposals `AP-1.1..AP-7.2` across `AmendmentDossier`
  V1–V5 in exact ordered 1-to-1 lockstep to their verified Lean 4 kernel repair theorems, live
  executable repair witnesses, and paired SAT/UNSAT queries in `SMTExportV2.allQueriesAll44`,
  proving `30/30` valid SMT mappings, `0` overlap with all `12` preserved Eastern traditions, and
  a master capstone soundness certificate composing `CitationGraphAudit` and all `22` universal
  kernel UNSAT proofs).
- `CanonLaw.AmendmentDossierV5` — **Consolidated Legislative Amendment Dossier Expansion (Proposals
  `#29–#30` & `39` Deduplicated Web Lags)** (verbatim official Vatican Latin *Textus Vigens* and
  *Textus Emendatus Propositus* drafts `AP-7.1` [`2022 CIC c. 1308 §§1, 4` aligned with `2022 CCEO
  c. 1052 §§1, 5`] and `AP-7.2` [`CCEO c. 721 §1` explicit `valide` aligned with `CIC c. 962 §1`]
  extending the consolidated dossier in lockstep with `tools/amendment_dossier.py`,
  `dossier/amendment_proposals.json`, and `dossier/AMENDMENT_PROPOSALS.md` from `28` → `30`
  proposals and folding `WL-19` `CCEO c. 598 §2` into `39` unique deduplicated web lags across `19`
  checkpoints, strictly preserving `SAC-04` and all universal sacramental/temporal safety floors).
- `CanonLaw.CitationGraphAudit` — **Complete 3,298-Canon Directed Citation Graph Topology & Hub
  Census** (deterministically backed by `tools/build_citation_graph.py`,
  `tools/citation_graph_report.json`, and `web/public/data/citation-graph.json`: exact `3,298`-node
  topology [`881` point / `1,514` range-expanded unique directed edges, `1,981` isolated canons,
  `0` self-loops, `0` dangling targets], universal directed-graph handshaking theorem
  `∑ outdeg = ∑ indeg = |E|`, ordered Top-10 CIC [`c. 1336`: 19 in] & CCEO [`c. 149`: 5 in] hubs,
  `8` post-2015 drifts, `5` primary size-2 Tarjan SCCs + `10` extended point SCCs, `39` strictly
  deduplicated web lags, and exact modality/governance/threshold overlay parity).
- `CanonLaw.Examples` — Cross-book canonical case studies and end-to-end
  integration theorems (61 case studies) spanning all seven Books of the 1983 CIC,
  the complete 1,752-canon CIC & 1,546-canon CCEO zero-gap catalogs (3,298 canons),
  surrounding universal & five-jurisdiction particular legislation (incl. 2023
  permanent *Vos Estis Lux Mundi* and verified Gregorian Easter *computus*), the
  complete 1984–2025 authentic interpretations corpus & 20-rule-base defeasible
  layer, dyadic deontic contrary-to-duty chains, *Dignitas Connubii* & Roman Rota,
  Penal/DDF, Eastern & Apostolic Signatura published jurisprudence validation (36
  decisions + live What-If Evidence Toggle engine), temporal state machines,
  comparative & deep Eastern canon law, open-texture sensitivity, direct Lean 4 →
  SMT-LIB2 v1/v2.4 single-source verification (`44` native checks) & SMT proof
  certificates, 11-subcommand pure native CLI dispatch (incl. compiled-kernel
  `audit`), verbatim Latin anchors, complete 3,298-canon directed citation-graph
  topology & hub census, 100% book-level empirical blind corpus audits across all
  Books & Titles, post-2023 penal differential verification, multi-book &
  constitutional interregnum discovery suites, the consolidated 30-proposal /
  39-web-lag JCD amendment dossier, and the 30/30 proof-carrying certificate bridge.
-/
