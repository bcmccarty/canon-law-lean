# Codex Iuris Canonici (1983) & Codex Canonum Ecclesiarum Orientalium (1990) in Lean 4

Machine-checked formalization (`v1.2.0`) of the complete **1983 Code of Canon Law (*Codex Iuris Canonici*, CIC)** and comparative **1990 *Codex Canonum Ecclesiarum Orientalium* (CCEO)** in pure Lean 4 (`leanprover/lean4:v4.35.0`, zero external or Mathlib dependencies), featuring a single-source Lean 4 → SMT-LIB2 v2.1 compiler with `declare-datatype` enums and live Z3 `(get-model)` runtime verification (`canon-smt`, **30/30** checks), an **18-case published Roman Rota & Apostolic Signatura validation benchmark** (`18/18` concordance), preference-based Dyadic Deontic Logic (`DeonticCTD`), 2023 permanent *Vos Estis Lux Mundi* bridged to 2021 SST & Book VI, pure Lean 4 Gregorian Easter *Computus* & UNLY 1969 calendar engine, a native terminal CLI (`canon-cli`), the complete 1984–2025 Authentic Interpretations corpus in defeasible logic, *Dignitas Connubii* & Roman Rota jurisprudence bridged to $K_3$ open texture, **Z3 5.3.0** empirical audits across all **3,298** official Vatican Latin canons (including non-penal `consensus`/`consilium` governance & dispensation deadlocks), blind cross-statute stress tests, and a **21-proposal** JCD Canonist Amendment Proposal Dossier.

- **Interactive Web Explorer (3,298-Canon Latin Reader, Calendar Picker, VELM & 18-Case Benchmark):** [canon-law-lean-explorer.netlify.app](https://canon-law-lean-explorer.netlify.app)
- **Research Paper Manuscript:** [`paper/main.tex`](paper/main.tex) | Typeset HTML: [`docs/paper.html`](docs/paper.html) | Printable PDF: [`docs/paper.pdf`](docs/paper.pdf) | arXiv Source: [`paper/arxiv_bundle.tar.gz`](paper/arxiv_bundle.tar.gz)
- **Peer-Review Brief & Amendment Dossier:** [`dossier/REVIEW_BRIEF.md`](dossier/REVIEW_BRIEF.md) | [`dossier/AMENDMENT_PROPOSALS.md`](dossier/AMENDMENT_PROPOSALS.md) ([`dossier/amendment_proposals.json`](dossier/amendment_proposals.json))
- **One-Command Reproducibility & CI:** [`./scripts/reproduce_all.sh`](scripts/reproduce_all.sh) | [`.github/workflows/verify.yml`](.github/workflows/verify.yml)

---

## Verified Baseline Metrics (`v1.2.0`)

| Metric | Verified Value |
| :--- | :--- |
| Lean 4 Toolchain | `leanprover/lean4:v4.35.0` (pure Lean 4 stdlib, zero Mathlib) |
| Library Size | **51 Lean library files** (50 submodules + root `CanonLaw.lean`, **61,221 lines**) + **2 native executable entrypoints** (`MainSMT.lean` [363], `MainCLI.lean` [18], **381 lines**) = **53 `.lean` files (61,602 lines)** |
| Machine-Checked Theorems | **2,076 declared theorems** (**2,059 public** + 17 private helpers) |
| Exhaustive `Lean.collectAxioms` Audit | **35,635 compiled constants** (`12,499` compiled `thmInfo`), **0 disallowed axioms** |
| Kernel Axioms Used | Strictly `[propext, Classical.choice, Quot.sound]` |
| Static Soundness | **0** `sorry`, **0** `admit`, **0** custom `axiom`, **0** `unsafe`/`partial`/`native_decide`/`opaque` |
| Clean Rebuild (`lake clean && lake build`) | Exit `0`, **53 library jobs** + **31 executable jobs** (`canon-smt`, `canon-cli`), **0 errors**, **0 warnings** |
| Single-Source Lean → SMT-LIB2 v2.1 (`canon-smt`) | **30/30** checks (`12` `QF_LIA` + `18` `declare-datatype`), **15/15** live Z3 `(get-model)` outputs parsed & verified `true` in Lean at runtime + **15/15** universal UNSAT proofs |
| Published Tribunal Validation Benchmark | **18/18 (100%)** concordance across **12** Roman Rota (`RR-01..12`) & **6** Apostolic Signatura (`AS-01..06`) published decisions (`11` TP + `7` TN, `0` FP, `0` FN; `0`-pivot determinate adjudication + singleton $K_3$ pivot refinement) |
| Non-Penal Governance & Dispensation Audit | Complete 3,298-canon `consensus`/`consilium` census (`2.933×` `consensus` & `2.045×` `consilium` density higher in CCEO; `4.75×` in temporal goods), **5** `c. 127`/`c. 934` procedural contrasts, **5** technical validity flips (`3` Eastern synodal norms separated), **8** Z3 dispensation deadlocks + **4** universal safety floors |
| Dyadic Deontic Logic (`DeonticCTD.lean`) | **26** constructive theorems (Hansson / Carmo–Jones / LogiKEy meta-theory, monadic SDL Chisholm explosion vs. dyadic consistency, **5** canonical CTD chains) |
| 2023 Permanent *Vos Estis Lux Mundi* | All **20** promulgated articles (`Arts. 1–20`), non-linear 4-instrument CSAM inclusion inversion (`SST ⊂ CCEO ⊂ CIC = VELM`), and `Art. 6 f)` lay-moderator pre-majority prescription trap |
| Gregorian *Computus* & UNLY 1969 Calendar | Pure Lean 4 Easter *computus*, 13-rank UNLY transfer engine, 5-Conference date evaluator, and **100-year (`2025–2124`, `36,524`-day)** collision & divergence sweep (`5,849` split days, `16.01%`) |
| Native Terminal CLI (`lake exe canon-cli`) | **7** subcommands (`help`, `lookup`, `particular`, `conclave`, `open-texture`, `dossier`, `stats`) over all 3,298 canons |
| Dual-Code Statutory Coverage | **3,298 / 3,298** universal canons partitioned cleanly (**1,752 CIC** + **1,546 CCEO**) |
| Full-Corpus Modality & Numeric Scan | **382 / 3,298 (11.58%)** strict explicit-invalidity canons (`183` CIC / `199` CCEO; **0/87** in CIC Book III), **638 (19.35%)** threshold canons, **14** Z3-verified CIC↔CCEO asymmetries + **6** convergences |
| Blind Stress Tests (`NoveltyStressTests.lean`) | 4-instrument coverage cube (`37/60` fragmented), **68**-canon mandatory-vs-facultative penal scan (`CCEO c. 1440` sole surviving facultative specific delict), 3,298-canon zero-orphan / 5-SCC audit, and 100-yr calendar sweep |
| Multi-Jurisdictional Particular Law | **5** jurisdictions (Universal CIC, USCCB, CCCB Canada, CBCEW England & Wales, DBK Germany + 2012 *Kirchenaustritt* General Decree), **10** SAT cross-border witnesses + **5** UNSAT universal-floor invariants |
| Authentic Interpretations Corpus | **43** instruments (1984–2025: **30** *per modum legis* *AAS* *dubia* + **13** clarifications), **20** defeasible rule bases |
| Tribunal Jurisprudence | *Dignitas Connubii* (2005) reconciled with 2015 *Mitis Iudex* + Pius XII / John Paul II Rota jurisprudence bridged to $K_3$ `OpenTexture` |
| Amendment Proposal Dossier | **21** legislative drafts (`8` mechanical drifts + `5` *Vocare Peccatores* + `4` dual-code + **4** Tier 4 safeguarding/discretion `#18–#21`), **38** web lags, **12** preserved Eastern traditions (`101/101` Lean refs verified) |
| Cross-Book Case Studies | **52** integrated case studies (`§1–§52` in `CanonLaw/Examples.lean`) |
| Verbatim Latin Anchors | **54** official *Editio Typica* texts (`47 CIC + 7 CCEO`) across **12** enactments (1983–2025) |
| Deterministic Python/Z3 Audit Suite | **11/11** scripts + native `canon-smt` reproduced with bit-for-bit SHA-256 certificate verification |

---

## Complete 51-File Lean 4 Library (+ 2 Native Executable Entrypoints = 53 `.lean` Files)

### Books I–VII of the 1983 Code of Canon Law (15 Modules)

| Module | Scope | Lines | Declared Theorems [Public] | Audited Constants |
| :--- | :--- | ---: | ---: | ---: |
| [`CanonLaw/Basic.lean`](CanonLaw/Basic.lean) | Shared core types (`Person`, `BaptismStatus`, `ClericalState`, `AuthorityLevel`, `LawOrigin`, `ActOutcome`, `KinshipRelation`, Roman consanguinity & affinity) | 392 | 21 [21] | 503 |
| [`CanonLaw/GeneralNorms.lean`](CanonLaw/GeneralNorms.lean) | **Book I (Part I)** — cc. 1–16, 23–99, 108–110, 124–128, 145–163, 184–203: laws, custom, rescripts, privileges, dispensations, age/kinship, juridic acts, offices, prescription, computation of time | 2,050 | 114 [114] | 1,173 |
| [`CanonLaw/GovernanceAndElections.lean`](CanonLaw/GovernanceAndElections.lean) | **Book I (Part II)** — cc. 17–22, 100–107, 111–123, 129–144, 164–183: strict interpretation, *lacuna legis*, civil canonization, domicile, 2016 *De Concordia* ascription, c. 119 voting, subdelegation & c. 144 *Ecclesia supplet*, elections & 2/3 postulation | 1,336 | 62 [62] | 1,439 |
| [`CanonLaw/PeopleOfGod.lean`](CanonLaw/PeopleOfGod.lean) | **Book II (Part I)** — cc. 204–207, 265–272, 290–293, 330–341, 368–430, 515–552, 573–606, 641–661: incardination, indelible ordination & celibacy, supreme authority, *sede impedita*/*sede vacante*, pastors, novitiate & religious profession | 1,909 | 119 [119] | 1,732 |
| [`CanonLaw/CuriaAndConsecratedLife.lean`](CanonLaw/CuriaAndConsecratedLife.lean) | **Book II (Part II)** — cc. 273–289, 298–329, 342–359, 431–514, 553–572, 607–616, 684–746: clerical bars & c. 288 exemption, associations, Synod, Cardinals (`< 80`), Episcopal Conferences (2/3 + *recognitio*), Diocesan Curia & councils, exclaustration (1983 vs. 2022), dismissal (2019/2022/2023) | 1,461 | 87 [87] | 1,317 |
| [`CanonLaw/TeachingOffice.lean`](CanonLaw/TeachingOffice.lean) | **Book III** — cc. 747–833: 4-tier magisterial assent ladder (incl. 1998 *Ad Tuendam Fidem*), doctrinal deviations, homily reservation, missions, Catholic schools & universities, *mandatum*, censors & books, Profession of Faith | 1,399 | 68 [68] | 1,130 |
| [`CanonLaw/Sacraments.lean`](CanonLaw/Sacraments.lean) | **Book IV (Part I)** — cc. 840–1054 (+ cc. 290, 1055, 1335 §2): validity vs. liceity across all seven sacraments, indelible character, c. 976 danger of death, c. 1013 episcopal consecration | 1,458 | 78 [78] | 718 |
| [`CanonLaw/Marriage.lean`](CanonLaw/Marriage.lean) | **Book IV (Part I, Title VII)** — cc. 1055–1140 (incl. 2009 *Omnium in Mentem*): all 12 diriment impediments, c. 11/1059 non-Catholic scope, dispensation boundaries (cc. 1078–1080), consent defects, conditions, canonical form | 1,789 | 64 [64] | 970 |
| [`CanonLaw/MarriageRemedies.lean`](CanonLaw/MarriageRemedies.lean) | **Book IV (Part I Remedies & Discipline)** — cc. 872–874, 892–893, 945–958, 992–997, 1141–1165: *ratum et consummatum* indissolubility, non-consummated/Pauline/Petrine dissolution, separation, convalidation & *sanatio in radice*, sponsors, Mass offerings, indulgences | 1,157 | 40 [40] | 969 |
| [`CanonLaw/SacredTimesAndPlaces.lean`](CanonLaw/SacredTimesAndPlaces.lean) | **Book IV (Parts II–III)** — cc. 1166–1253: sacramentals, exorcism, Liturgy of the Hours, funerals, vows & oaths (1983 c. 1200 §2), churches/oratories/chapels/shrines/altars/cemeteries, 10 universal Holy Days, fasting & abstinence age partition | 1,544 | 85 [85] | 1,376 |
| [`CanonLaw/TemporalGoods.lean`](CanonLaw/TemporalGoods.lean) | **Book V** — cc. 1254–1310: ecclesiastical goods, offerings, taxation, collections, prescription, clergy sustenance funds, collegial administration, *canonizatio legis civilis*, alienation thresholds/consents/worsening/leasing/c. 1298 kinship bar, pious wills (1983 vs. 2022) | 2,901 | 103 [103] | 1,799 |
| [`CanonLaw/Penal.lean`](CanonLaw/Penal.lean) | **Book VI (Part I, 2021 *Pascite Gregem Dei*)** — cc. 1311–1312, 1321–1325, 1336–1340, 1354–1361, 1364–1365, 1370–1371, 1378–1379 §3, 1382, 1384, 1386–1388, 1397–1399 (+ c. 976): imputability, c. 1323 exemptions, c. 1324 §3 shield, core delicts, remission | 1,470 | 53 [53] | 937 |
| [`CanonLaw/PenalProcedureAndDelicts.lean`](CanonLaw/PenalProcedureAndDelicts.lean) | **Book VI (Part II, 2021 *Pascite Gregem Dei*)** — cc. 1313–1320, 1326–1335, 1362–1363, 1366–1395: *lex mitior*, penal precepts, aggravating factors, attempt & accomplices, declared vs. undeclared censures, 3/7/20-year prescription, Book V → c. 1376 bridge | 1,501 | 54 [54] | 1,066 |
| [`CanonLaw/Processes.lean`](CanonLaw/Processes.lean) | **Book VII (Part I, incl. 2015 *Mitis Iudex*)** — cc. 1404–1445, 1607–1627, 1641–1644, 1671–1712, 1732–1739: *Prima Sedes*, collegiate tribunals, Defender of the Bond, moral certitude, sentence nullity, *res iudicata*, *processus brevior*, documentary process, hierarchical recourse | 1,765 | 80 [80] | 1,432 |
| [`CanonLaw/TrialsAndProcedures.lean`](CanonLaw/TrialsAndProcedures.lean) | **Book VII (Part II)** — cc. 1446–1606, 1628–1670, 1717–1731, 1740–1752 (+ c. 1342 §2): judge recusal, absolute confessional-seal witness incapacity (c. 1550 §2 n. 2°), appeals, *restitutio in integrum*, oral-process nullity, penal trial safeguards, pastor removal/transfer, c. 1752 *Salus animarum* | 1,372 | 60 [60] | 1,284 |

### Comparative, Eastern Code, Tribunal Jurisprudence, Calendar & Special Law (14 Modules)

| Module | Scope | Lines | Declared Theorems [Public] | Audited Constants |
| :--- | :--- | ---: | ---: | ---: |
| [`CanonLaw/CrossCodeHunter.lean`](CanonLaw/CrossCodeHunter.lean) | Independent atomic clauses comparing CIC 1983 vs. CCEO 1990 across marriage impediments, conditions, and canonical form; historical calibration (*Omnium in Mentem*, *De Concordia*) and zero-regression patches | 1,125 | 25 [24] | 830 |
| [`CanonLaw/LacunaHunter.lean`](CanonLaw/LacunaHunter.lean) | Statutory lacunae, competence deadlocks, and threshold asymmetries (2023 *Expedit ut iura* recourse asymmetry, c. 144 §2 × c. 1112 lay delegation, *sede vacante* × *processus brevior*, cc. 1078–1080 *omnia parata*) | 1,152 | 24 [24] | 701 |
| [`CanonLaw/AmendmentAuditor.lean`](CanonLaw/AmendmentAuditor.lean) | Cross-reference drift auditor (rediscovering 2021–2022 c. 695 §1 drift), Book VI renumbering regression checks, 2021 c. 1362 §3 mid-trial prescription expiry & tolling, c. 1324 §3 × c. 1329 §2 accomplice split | 909 | 22 [21] | 492 |
| [`CanonLaw/AuthenticInterpretations.lean`](CanonLaw/AuthenticInterpretations.lean) | Landmark 1984–2017 PCLT/DLT Authentic Interpretations (*per modum legis*, c. 16 §2) with *AAS* citations and a 15-topic Gap-Triage classifier | 702 | 24 [24] | 511 |
| [`CanonLaw/AuthenticInterpretationsComplete.lean`](CanonLaw/AuthenticInterpretationsComplete.lean) | Complete verified 1984–2025 corpus of all **30** officially promulgated *per modum legis* *AAS* *dubia* (28 decrees, 1984–2016) + **13** official *Praedicate Evangelium* art. 177 Normative Clarifications & Papal Allocution (through April 7, 2025 *AAS* 117 [2025] 409–411 c. 535 Baptismal Register note), 16 executable evaluators, and 4-way library cross-check (`43` total) | 1,579 | 33 [33] | 1,058 |
| [`CanonLaw/RefinedDefeasibleCorpus.lean`](CanonLaw/RefinedDefeasibleCorpus.lean) | Operationalizes all **18/18** refining Authentic Interpretations plus **2** landmark rule bases (`AI-1990-c119-1` third-scrutiny blank ballots & April 7, 2025 c. 535 Baptismal Register note) = **20** `DefeasibleLogic.resolveDefeasible` rule bases with two-way ID bijection and universal `List.Perm` order-invariance proofs | 1,575 | 23 [23] | 556 |
| [`CanonLaw/DignitasAndRota.lean`](CanonLaw/DignitasAndRota.lean) | 2005 *Dignitas Connubii* reconciled across 6 verified article ranges with 2015 *Mitis Iudex*, Pius XII (1942 *AAS* 34) & St. John Paul II (1987 *AAS* 79, 1988 *AAS* 80) Papal Rota Allocutions, and `resolveOpenMarriageByRotaEvidence` bridged formally into $K_3$ `OpenTexture` | 984 | 30 [30] | 759 |
| [`CanonLaw/RotaSignaturaBenchmark.lean`](CanonLaw/RotaSignaturaBenchmark.lean) | Published jurisprudence validation benchmark across **18** real, primary-source verified decisions (**12** Roman Rota `RR-01..12` + **6** Apostolic Signatura `AS-01..06`): **18/18 (100%)** concordance (`11` TP + `7` TN, `0` FP, `0` FN), crisp `0`-pivot determinate/administrative adjudication, and singleton $K_3$ pivot refinement on all `8` open-texture Rota cases | 1,481 | 26 [26] | 706 |
| [`CanonLaw/SpecialLawsAndParticular.lean`](CanonLaw/SpecialLawsAndParticular.lean) | 2021 revised *Sacramentorum Sanctitatis Tutela*, 2022 *Praedicate Evangelium*, USCCB Complementary Norms (population-tiered c. 1292 thresholds, Friday penance, Holy Days), and Jan 23, 2025 DDW Note `Prot. n. 51/25` | 846 | 27 [27] | 813 |
| [`CanonLaw/ParticularLawMatrix.lean`](CanonLaw/ParticularLawMatrix.lean) | 5-jurisdiction comparative particular-law matrix & Z3 `5.3.0` replay (`tools/particular_law_smt.py`): Universal CIC, USCCB, CCCB Canada, CBCEW England & Wales, and DBK Germany (incl. Sept 20, 2012 *Kirchenaustritt* General Decree × 2009 *Omnium in Mentem* × c. 12 §3) — **10** SAT cross-border witnesses + **5** UNSAT universal-floor invariants | 480 | 18 [18] | 459 |
| [`CanonLaw/VosEstisLuxMundi.lean`](CanonLaw/VosEstisLuxMundi.lean) | March 25, 2023 permanent *Vos Estis Lux Mundi* (all **20** articles, eff. April 30, 2023): Art. 1 §2 b) *adultus vulnerabilis*, Art. 3 §1 internal-forum & sacramental seal carve-out, Art. 6 d)/f) clerical-association & lay-moderator expansion, Art. 8/10 Metropolitan & curial routing, and 4-instrument collision & lay-moderator prescription theorems | 633 | 16 [16] | 463 |
| [`CanonLaw/LiturgicalCalendar.lean`](CanonLaw/LiturgicalCalendar.lean) | Pure Lean 4 Gregorian date arithmetic & Meeus/Jones/Butcher Easter *computus*, UNLY 1969 13-rank Table of Liturgical Days, automatic transfer engine (`Dec 8 → Dec 9` DDW `Prot. n. 51/25`, Annunciation & St. Joseph collisions, `2017–2156` 140-yr Good Friday/Mar 25 drought), and calendar-exact 5-Conference obligation/penance evaluator | 1,457 | 37 [31] | 417 |
| [`CanonLaw/EasternCodeDivergences.lean`](CanonLaw/EasternCodeDivergences.lean) | Non-matrimonial CIC 1983 × CCEO 1990 structural divergences (zero *latae sententiae* in CCEO c. 1408, Chrismation minister, married presbyterate vs. universal episcopal celibacy, Patriarchal Synod vs. Episcopal Conference) | 750 | 19 [18] | 499 |
| [`CanonLaw/EasternCodeCore.lean`](CanonLaw/EasternCodeCore.lean) | Deep institutional CCEO formalization & Z3 `5.3.0` replay (`tools/cceo_deep_smt.py`): unified initiation & infant Communion (cc. 675 §2, 696–697, 710), *ubique terrarum* marriage & 3-impediment Patriarchal dispensation advantage (c. 795 §2), Patriarchal Ordinary Tribunal 3rd-instance autonomy vs. diaspora (cc. 1059, 1063 §3, 1065), and Patriarchal `(maxSum, 2 * maxSum]` alienation autonomy (c. 1036 §§1–4) | 1,517 | 45 [45] | 940 |

### Formal Legal Theory, Deontic Logic, Temporal Verification & SMT Compilation (8 Modules)

| Module | Scope | Lines | Declared Theorems [Public] | Audited Constants |
| :--- | :--- | ---: | ---: | ---: |
| [`CanonLaw/TemporalStateMachine.lean`](CanonLaw/TemporalStateMachine.lean) | Multi-step canonical world transition system, unbounded-trace safety/liveness invariants, and sound & complete bounded shortest-witness model checking | 906 | 31 [31] | 454 |
| [`CanonLaw/DefeasibleLogic.lean`](CanonLaw/DefeasibleLogic.lean) | General Catala-style Defeasible / Default-Logic Meta-Interpreter encoding CIC cc. 16 §2, 18, 20, 85–86 with exact `List.Perm` permutation invariance, divine-law indefeasibility, autonomous-code separation, and 4 canonical rule bases | 836 | 29 [28] | 405 |
| [`CanonLaw/DeonticCTD.lean`](CanonLaw/DeonticCTD.lean) | Preference-based Dyadic Deontic Logic (`PreferenceModel`, Limit Assumption, Hansson / Carmo–Jones / LogiKEy meta-theory: D-axiom, RM, Rational & Cautious Monotony), constructive proof of monadic SDL Chisholm explosion vs. dyadic consistency blocking factual detachment, and **5** real canonical Contrary-to-Duty chains (`cc. 976/1357 §3`, `cc. 1291–1296/128`, `c. 1211`, `cc. 1073/1156–1165`, `c. 665 §2 × 2019 Communis Vita c. 694 §1 n. 3°`) | 777 | 26 [26] | 371 |
| [`CanonLaw/OpenTexture.lean`](CanonLaw/OpenTexture.lean) | Strong Kleene ($K_3$) 3-valued bilattice (`TriVal`), classical-completion monotonicity soundness, generic `SensitivityModel` minimal decision-pivot engine, and statutory doubt tie-breakers across Matrimony, Book VI, and Book V | 1,454 | 82 [82] | 636 |
| [`CanonLaw/SMTCertificates.lean`](CanonLaw/SMTCertificates.lean) | Lean 4 kernel-checked replay certificates for all 6 multi-canon Z3 5.3.0 queries (`tools/smt_hunter.py`): SAT witnesses, exhaustiveness/minimality bounds, and unbounded `Nat` UNSAT patch proofs | 873 | 26 [26] | 777 |
| [`CanonLaw/SMTExport.lean`](CanonLaw/SMTExport.lean) | Single-source-of-truth deeply embedded `QF_LIA` AST, denotational evaluator, 11 algebraic laws, and pure Lean 4 → SMT-LIB2 2.6 compiler emitting **12** flagship canonical queries (`6` SAT + `6` universal `∀ env` UNSAT proofs) jointly verified by Lean's kernel and native Z3 (`canon-smt`) | 691 | 30 [30] | 496 |
| [`CanonLaw/SMTExportV2.lean`](CanonLaw/SMTExportV2.lean) | Extends `SMTExport` with finite algebraic-datatype (`declare-datatype`) enums, semantic-preserving v1 lift, pure total SMT-LIB2 `(get-model)` S-expression parser for live runtime Z3 model verification inside Lean, and **18** additional cross-statute queries (`Q7–Q15` → **30/30** total native checks) | 1,422 | 34 [34] | 728 |
| [`CanonLaw/LatinAnchors.lean`](CanonLaw/LatinAnchors.lean) | Verbatim Latin *Editio Typica* statutory anchor table (54 verified canons across Books I–VII + CCEO) and 1983–2025 legislative amendment timeline CI (12 chronologically strictly ordered enactments) | 1,126 | 36 [29] | 251 |

### Empirical Full-Corpus, Blind Multi-Book Audits, Stress Tests & Amendment Dossier (9 Modules)

| Module | Scope | Lines | Declared Theorems [Public] | Audited Constants |
| :--- | :--- | ---: | ---: | ---: |
| [`CanonLaw/FullCorpusAudit.lean`](CanonLaw/FullCorpusAudit.lean) | Machine-checked certificates for the blind 3,298-canon Vatican Latin citation graph (`tools/corpus_audit.py`): 8 confirmed unpatched 2015 statutory drifts, 38 `vatican.va` web edition lags, 0 external penal drifts, SCC cycles | 791 | 16 [16] | 289 |
| [`CanonLaw/VocarePeccatoresAudit.lean`](CanonLaw/VocarePeccatoresAudit.lean) | Differential formal audit of 2023 *Vocare Peccatores* (23 amended CCEO canons) vs. 2021 *Pascite Gregem Dei* (CIC Book VI): 24 certified findings (`14` technical gaps, `2` shared defects, `8` Eastern traditions) | 906 | 39 [39] | 715 |
| [`CanonLaw/MultiBookBlindHunter.lean`](CanonLaw/MultiBookBlindHunter.lean) | Lean 4 certificates for 54-variable Z3 multi-book discovery (`tools/blind_multibook_smt.py`): Religious Temporal Goods × Books V–VII (3-way USD split bands & c. 1292 §3 / c. 1298 duality) and CIC × CCEO *Sanatio in Radice* | 743 | 14 [14] | 550 |
| [`CanonLaw/BlindDiscoveryV2.lean`](CanonLaw/BlindDiscoveryV2.lean) | Lean 4 certificates for 46-variable Z3 blind discovery (`tools/blind_corpus_smt_v2.py`): *sui iuris* inter-ritual traps ("Invisible Eastern Catholic", c. 112 §1 n. 2° vs. CCEO c. 33 sex asymmetry, unwed-mother divergence) and *Universi Dominici Gregis* (1996/2007/2013) papal interregnum & conclave boundaries | 887 | 18 [18] | 338 |
| [`CanonLaw/AmendmentDossier.lean`](CanonLaw/AmendmentDossier.lean) | Kernel-checked registry for the baseline JCD Canonist Amendment Proposal Dossier (`tools/amendment_dossier.py`): **17** legislative drafts (`8` Part I + `5` Part II + `4` Part III), **38** non-legislative `vatican.va` web-lag canons, **12** preserved Eastern traditions, and `zero_overlap_with_preserved_eastern_traditions` | 404 | 11 [11] | 181 |
| [`CanonLaw/AmendmentDossierV2.lean`](CanonLaw/AmendmentDossierV2.lean) | Tier 4 legislative amendment expansion (**Proposals `#18–#21`**, `AP-4.1..4.4` → **21** total proposals): verbatim Latin repairs for `2021 SST Art. 6 n. 2°` (CSAM inversion), `CCEO c. 1440` (sole facultative specific delict, saving `c. 671`), `CIC c. 1382 §1` (clerical add-on), and `CIC c. 1362 §1 n. 2°`/`CCEO c. 1152 §2 n. 2°` (`2023 VELM Art. 6 f)` pre-majority trap) with formal before-vs-after zero-regression & safety-floor proofs | 390 | 12 [12] | 104 |
| [`CanonLaw/CorpusModalityAudit.lean`](CanonLaw/CorpusModalityAudit.lean) | Blind 3,298-canon Latin modality (`CIC c. 10` / `CCEO c. 1495` explicit invalidity: `382/3,298 [11.58%]`, `0/87` in CIC Book III) & numeric/deadline scan (`638/3,298 [19.35%]`) + Z3 `5.3.0` replay (`tools/corpus_modality_audit.py`): **14** verbatim-verified CIC↔CCEO asymmetries + **6** converged equivalence invariants | 539 | 34 [34] | 188 |
| [`CanonLaw/NoveltyStressTests.lean`](CanonLaw/NoveltyStressTests.lean) | Kernel-checked certificates for 4 blind stress tests (`tools/novelty_stress_hunter.py`): non-linear 4-instrument CSAM inclusion inversion (`SST ⊂ CCEO ⊂ CIC = VELM`, `37/60` fragmented), 68-canon mandatory-vs-facultative penal scan (`CCEO c. 1440` sole surviving facultative specific delict; `CIC c. 1382 §1` vs. `CCEO c. 1442 §1` add-on reversal), zero-orphan / 5-SCC 3,298-canon graph audit, and 100-yr (`2025–2124`, `36,524`-day) calendar sweep | 808 | 21 [21] | 443 |
| [`CanonLaw/NonPenalBlindAudit.lean`](CanonLaw/NonPenalBlindAudit.lean) | Second-wave non-penal blind corpus audit (`tools/nonpenal_blind_hunter.py`, `17/17` Z3 checks): 3,298-canon `consensus`/`consilium` governance census (`2.933×` `consensus` & `4.75×` temporal-goods `consensus` higher in CCEO), `5` `CIC cc. 50, 127` vs. `CCEO cc. 934, 1517` procedural contrasts, `5` technical validity flips (`GOV-01` taxation, `3` Eastern synodal norms segregated), `8` dispensation deadlocks (`DISP-01..08`), and `4` universal safety floors | 750 | 29 [29] | 517 |

### Dual-Code Catalogs, Terminal CLI, Cross-Book Integration & Root Aggregator (5 Library Files + 2 Native Executables)

| Module | Scope | Lines | Declared Theorems [Public] | Audited Constants |
| :--- | :--- | ---: | ---: | ---: |
| [`CanonLaw/Catalog.lean`](CanonLaw/Catalog.lean) | Machine-checked contiguous, zero-gap partition of all **1,752** canons of the 1983 CIC across Books I–VII and the 15 domain modules | 1,286 | 28 [28] | 330 |
| [`CanonLaw/EasternCatalog.lean`](CanonLaw/EasternCatalog.lean) | Machine-checked contiguous, zero-gap partition of all **1,546** canons of the 1990 CCEO across all **31 official Titles** (Preliminary + Titles I–XXX) and **114 sections** (`419` dual-code formalized + `68` empirical audit + `541` parallel to CIC + `518` pastoral/particular = `1,546`), bridged to `Catalog.lean` (`1,752 + 1,546 = 3,298`) | 1,395 | 27 [27] | 324 |
| [`CanonLaw/CLI.lean`](CanonLaw/CLI.lean) | Pure, total terminal CLI parser and report engine (`help`, `lookup`, `particular`, `conclave`, `open-texture`, `dossier`, `stats`) querying compiled Lean 4 evaluators across all 3,298 canons | 884 | 14 [14] | 389 |
| [`CanonLaw/Examples.lean`](CanonLaw/Examples.lean) | **52** end-to-end cross-book case studies (`§1–§52`) exercising every module across Books I–VII, CCEO comparisons, Authentic Interpretations, *Dignitas Connubii* & Rota jurisprudence, the 18-case Rota/Signatura benchmark, Dyadic Deontic CTD chains, 2023 *Vos Estis Lux Mundi*, Gregorian *Computus*, direct Lean → SMT-LIB2 v2.1 export, blind penal & non-penal stress tests, CLI dispatch, and all 21 Amendment Proposals | 4,284 | 62 [62] | 100 |
| [`CanonLaw.lean`](CanonLaw.lean) | Root aggregator importing all 50 library submodules | 375 | 0 [0] | 0 |

**Native Executable Entrypoints (`lakefile.toml`):**
- [`MainSMT.lean`](MainSMT.lean) (`363` lines, `[[lean_exe]] name = "canon-smt"`) — Compiles all **30** `SMTExport` + `SMTExportV2` (`QF_LIA` + `declare-datatype`) queries to SMT-LIB2, invokes `z3 -smt2 -in`, parses all **15** live Z3 `(get-model)` outputs and verifies `evalFormula` / `evalFormulaV2 == true` in Lean at runtime, and writes deterministic `tools/lean_smt_export_report.json`.
- [`MainCLI.lean`](MainCLI.lean) (`18` lines, `[[lean_exe]] name = "canon-cli"`) — Native terminal CLI entrypoint dispatching `CanonLaw.CLI`.

---

## Key Methodological Contributions

1. **Order-Invariant Defeasible Legal Meta-Interpreter & Operationalized Interpretations (`DefeasibleLogic.lean`, `RefinedDefeasibleCorpus.lean`):** Replaces ad hoc `if`/`else` precedence with a general defeasible resolution engine parameterized over arbitrary state `S` and outcome `O`, encoding CIC Book I meta-rules (cc. 16 §2, 18, 20, 85–86). Proves `resolveDefeasible_verdict_perm` (invariance under arbitrary `List.Perm` reordering of input canons), `divine_rule_never_defeated_by_ecclesiastical`, and `cross_code_ecclesiastical_rules_never_auto_defeat`, and operationalizes all **18/18** refining Authentic Interpretations plus **2** landmark bonus rule bases (`20` rule bases total) with machine-checked two-way ID bijection.
2. **Strong Kleene ($K_3$) Open-Texture Bilattice, Minimal Decision-Pivot Engine & Rota Jurisprudence (`OpenTexture.lean`, `DignitasAndRota.lean`):** Formalizes H.L.A. Hart's open texture for prudential canonical predicates (*grave defect of discretion of judgment* c. 1095 n. 2°, *grave fear* c. 1103 / c. 1323 n. 4°, *dolus* c. 1321, *just cause* c. 1293 §1) via a 3-valued bilattice (`knownFalse`, `openPrudential`, `knownTrue`) with information refinement (`⊑ₖ`) and truth (`≤ₜ`) partial orders. Proves classical-completion soundness (`determined_implies_invariant_under_all_completions`), `determined_implies_zero_pivots`, and `non_pivot_resolution_invariant`, and bridges 2005 *Dignitas Connubii* plus Pius XII (1942) and St. John Paul II (1987–1988) Papal Rota Allocutions directly into `OpenTexture` via `resolveOpenMarriageByRotaEvidence`.
3. **Single-Source Lean 4 → SMT-LIB2 v2.1 Compiler with Runtime Z3 Model Verification (`SMTExport.lean`, `SMTExportV2.lean`, `canon-smt`) & 11 Deterministic Scripts:** Eliminates both the Python/Lean dual-encoding gap and the runtime model-trust gap via deeply embedded `QF_LIA` + `declare-datatype` ASTs that simultaneously evaluate inside Lean 4's kernel and compile directly to SMT-LIB2 piped into Z3 (`lake exe canon-smt`, **30/30** checks verified + **15/15** live Z3 `(get-model)` outputs parsed & verified `true` in Lean + **15/15** universal `∀ env` UNSAT theorems), paired with **11** deterministic Python/Z3 audit and stress-test scripts across state spaces up to `120.69` billion configurations and unbounded integer arithmetic.
4. **LogiKEy-Benchmarked Dyadic Deontic Logic & Contrary-to-Duty Obligations (`DeonticCTD.lean`):** Formalizes Hansson / Carmo–Jones preference-based dyadic deontic semantics (`PreferenceModel`, Limit Assumption, computable `dyadicOBool`/`dyadicPBool`, Rational & Cautious Monotony), proves constructively that monadic Standard Deontic Logic explodes on Chisholm's Paradox (`chisholm_monadic_sdl_explodes`) while dyadic preference models remain consistent by blocking factual detachment (`chisholm_dyadic_consistent`, `dyadicO_factual_detachment_blocked`), and verifies **5** canonical Contrary-to-Duty chains (`all_five_canonical_ctd_chains_consistent`).
5. **Dual-Code 3,298-Canon Partition, Verbatim Latin Anchors, 18-Case Tribunal Benchmark & 21-Proposal JCD Dossier (`Catalog.lean`, `EasternCatalog.lean`, `LatinAnchors.lean`, `RotaSignaturaBenchmark.lean`, `AmendmentDossier.lean`, `AmendmentDossierV2.lean`):** Partitions all **3,298** canons of the Latin and Eastern Codes with machine-checked contiguity (`1,752 CIC + 1,546 CCEO`), anchors **54** core canons verbatim to official `vatican.va` *Editio Typica* texts across **12** chronologically ordered enactments (1983–2025), validates our formal evaluators against **18** published Roman Rota & Apostolic Signatura decisions (`18/18` concordance, `11 TP + 7 TN`), and compiles a peer-review-ready **21-proposal JCD Amendment Dossier** (`#1–#21`, `101/101` verified Lean theorem references) with kernel-checked `zero_overlap_with_preserved_eastern_traditions`.

---

## Summary of Empirical Findings

All empirical findings below are derived from cached official `vatican.va` Latin HTML sources in [`tools/corpus_data/`](tools/corpus_data/) and primary Vatican/DLT decrees, and independently certified in Lean 4:

1. **8 Confirmed Unpatched 2015 Statutory Drifts (`FullCorpusAudit.lean`, `AmendmentDossier.lean` Part I):**
   - **5 CIC Book VII drifts** pointing to pre-2015 numbering inside *Mitis Iudex Dominus Iesus* (`cc. 1671–1691`): `c. 1425 §1, 1° b) → cann. 1686 et 1688` (now `1688, 1690`), `c. 1639 §1 → can. 1683` (now `1680 §4`), `c. 1693 §2 → can. 1682, § 2` (now `1680 §2`), `c. 1694 → can. 1673` (now `1672`), and `c. 1700 §1 → can. 1681` (now `1678 §4`).
   - **3 CCEO drifts** pointing to pre-2015 numbering inside *Mitis et Misericors Iesus* (`cc. 1357–1377`): `c. 1084 §1, 2° → cann. 1372–1374` (now `1374–1376`), `c. 1320 §1 → can. 1369` (now `1366 §4`), and **`CCEO c. 1380 → can. 1359, nn. 2 et 3`** (now `1358`) — the **sole literal broken structural item target** across all 3,298 canons (promulgated 2015 `CCEO c. 1359` has `§§ 1–5` and zero numbered items `nn.`).
   - **Zero Unpatched External Penal Drifts:** `0` unpatched external pointers into 2021 *Pascite Gregem Dei* (the historical `CIC c. 695 §1` drift was patched by 2022 *Recognitum Librum VI*) and `0` into 2023 *Vocare Peccatores* (`8/8` intact).
2. **38 Confirmed `vatican.va` Official Latin Web Edition Lags (`FullCorpusAudit.lean`, `AmendmentDossier.lean` Part IV):**
   - All **21** canons of 2015 *Mitis et Misericors Iesus* (`CCEO cc. 1357–1377`) and **17** canons (`10 CIC + 7 CCEO`) of 2022 *Competentias quasdam decernere* still display pre-amendment Latin on live `vatican.va` code pages, strictly segregated as non-legislative web-publishing maintenance.
3. **24 Differential Findings: 2023 *Vocare Peccatores* (CCEO) vs. 2021 *Pascite Gregem Dei* (CIC Book VI) (`VocarePeccatoresAudit.lean`, `AmendmentDossier.lean` Part II):**
   - **14 technical harmonization gaps**, including: verbatim CSAM / vulnerable-adult divergence (`2021 CIC c. 1398 §1 n. 3°` covers `usum imperfectum rationis habent`, whereas `2023 CCEO c. 1453 §5 n. 3°` requires `usum rationis carent`, total lack of reason, with no Eastern general clause); unamended age-14 vs. age-16 exemption (`CCEO c. 1413` vs. `CIC c. 1323 n. 1°`); and three `[36, 84)`-month prescription gaps (`CIC c. 1393 §2` / `c. 1383` / `c. 1398 §2` vs. CCEO counterparts).
   - **2 shared post-2023 defects:** verbatim copy of `CIC c. 1362 §3`'s 3-year trial-suspension cap into `CCEO c. 1152 §3` (enabling 4-year mid-trial prescription collapse in both Codes), and 7-year delict-date prescription for non-clerical minor abuse (`CIC c. 1398 §2`, `CCEO c. 1453 §7`), expiring before victim age 18 for any victim aged `≤ 10`.
   - **8 intentional Eastern legal traditions** preserved intact (alongside `4` additional institutional traditions in the Dossier's `12` explicitly preserved Eastern traditions).
4. **54-Variable Multi-Book Atomic Z3 Findings (`MultiBookBlindHunter.lean`):**
   - **Intersection A (Religious Temporal Goods × Books V–VII):** Exact three-way USD split bands `$3,500,001..$5,705,000` (dioceses `< 500k` Catholics) and `$7,500,001..$11,408,000` (`≥ 500k` Catholics); inverse validity/criminality duality between `c. 1292 §3` and `c. 1298`; and *sede vacante* (`c. 428 §1` × `c. 638 §4`) & day-11 recourse (`c. 1734 §2` × `c. 1737 §2`) traps.
   - **Intersection B (CIC × CCEO *Sanatio in Radice*):** Papal-only reservation of ceased divine-law impediments in both Codes; exact 2-impediment Eastern Patriarch advantage over a Latin Diocesan Bishop (`reservedPontificalVow`, `reservedCrime`); and `[T1, T2)` retroactivity gap.
5. **61-Variable Deep CCEO Institutional Findings (`EasternCodeCore.lean`):**
   - Unified initiation & infant Holy Communion (`CCEO cc. 675 §2, 696 §1, 697, 710` vs. `CIC cc. 849, 882, 913 §§1–2`); exact 3-impediment Patriarchal dispensation advantage (`CCEO c. 795 §2`); Patriarchal Ordinary Tribunal 3rd-instance autonomy vs. diaspora (`CCEO cc. 1059, 1063 §3, 1065`); and the exact double-maximum autonomous alienation band `(maxSum, 2 * maxSum]` (`CCEO c. 1036 §§1–4`).
6. **46-Variable Inter-Ritual & Papal Interregnum Findings (`BlindDiscoveryV2.lean`):**
   - "Invisible Eastern Catholic" 25-year attendance trap (`CIC c. 112 §2` / `CCEO c. 35`), asymmetric widowhood return right, `CIC c. 112 §1 n. 2°` (*coniux*) vs. `CCEO c. 33` (*mulieri*) sex asymmetry, residual unwed-mother divergence (`CCEO c. 29 §2 n. 1°`), and *Universi Dominici Gregis* (1996 + 2007 + 2013) conclave & interregnum boundaries (Art. 33 age-80 cutoff, Art. 14 Major Penitentiary continuity, post-2007 permanent 2/3 supermajority, non-bishop papal elect consecration boundary).
7. **Full-Corpus 3,298-Canon Modality, `c. 10` Invalidity & Numeric Asymmetry Audit (`CorpusModalityAudit.lean`):**
   - **Strict Explicit Invalidity (`CIC c. 10` / `CCEO c. 1495`):** `382 / 3,298 (11.58%)` canons — `183 / 1,752 (10.45%)` in CIC (with **0/87 [0.00%]** in Book III Teaching Function) vs. `199 / 1,546 (12.87%)` in CCEO (kernel-proved strictly higher absolute count and density than CIC).
   - **Threshold Canons:** `638 / 3,298 (19.35%)` canons (`315` CIC + `323` CCEO) carrying explicit temporal, age, quorum, degree, or witness thresholds.
   - **14 Verbatim-Verified Z3-Synthesized CIC↔CCEO Asymmetries (`ASYM-01..14`) + 6 Converged Equivalences (`conv01`–`conv06`):** Including administrative silence (`CIC c. 57` 3-month auto-rejection vs. `CCEO c. 1518` 60-day + mandatory second written petition + 30-day clock), useful vs. continuous hierarchical recourse (`cc. 1734/1737` vs. `cc. 999/1001`) and postulation (`c. 182` vs. `c. 963`), presbyteral ordination age & interval (`25 + 6 mo` vs. `24`, `c. 1031` vs. `c. 759`), permanent diaconate age (`25/35` vs. `23`), baptismal sponsor `oportet` liceity vs. `valide fungatur` invalidating spouse (`aut coniux`) and unconfirmed sponsors (`c. 874` vs. `c. 685`), vacant-see administrator college majority & celibacy (`cc. 421/425` vs. `cc. 221/227`), disjoint monastic novitiate durations (`12..24` mo vs. `36` mo, `c. 648` vs. `c. 457`), and already-consecrated bishop possession (`2` vs. `4` months, `c. 382 §2` vs. `c. 188 §2`).
8. **5-Jurisdiction Particular Law Matrix & 2012 *Kirchenaustritt* Paradox (`ParticularLawMatrix.lean`):**
   - Compares **Universal CIC**, **USCCB**, **CCCB Canada** (strictly `2` weekday Holy Days; `18M/18F` liceity floor), **CBCEW England & Wales** (2011 year-round Friday meat abstinence; 2017 restoration of Epiphany & Ascension; `18M/18F` post-2023 liceity alignment), and **DBK Germany** (*Partikularnormen Nr. 15–16* + Sept 20, 2012 *Kirchenaustritt* General Decree).
   - Certifies **10** Z3 SAT cross-border witnesses — including the *Kirchenaustritt* dual-status & relocation paradox (`2012 DBK Decree` × `2009 Omnium in Mentem` `c. 1117` × `c. 12 §3`) — alongside **5** Z3 UNSAT universal-floor invariants (Sunday/Christmas, Ash Wednesday/Good Friday, Jan 23, 2025 DDW `Prot. n. 51/25` non-transfer, `16M/14F` validity floor, and danger-of-death sacraments + `c. 1117`).
9. **2023 Permanent *Vos Estis Lux Mundi* & Blind Cross-Statute Stress Tests (`VosEstisLuxMundi.lean`, `NoveltyStressTests.lean`, `LiturgicalCalendar.lean`):**
   - **Non-Linear 4-Instrument CSAM Inclusion Inversion (`2023 VELM` × `2021 SST` × `2021 CIC c. 1398` × `2023 CCEO c. 1453`):** Sexual delicts nest linearly (`CCEO ⊂ SST = CIC ⊂ VELM`), yet **CSAM inverts the order to `SST ⊂ CCEO ⊂ CIC = VELM`** because `2021 SST Art. 6 §1 n. 2°` restricts DDF-reserved CSAM strictly to minors `< 18` (`37/60` literal profiles fragmented). Any `2023 VELM Art. 6 f)` lay moderator abusing a minor aged `≤ 10` expires before adulthood under the 7-year delict-date clock while an identical clerical delict remains active until age `38`.
   - **Sole Surviving Facultative Specific Delict (`CCEO c. 1440`) & Reversed Clerical Add-On (`CIC c. 1382 §1` vs. `2023 CCEO c. 1442 §1`):** Across all **68** Latin delict canons (`36` CIC + `32` CCEO), `35/35` (100%) 2021 CIC specific delicts mandate a primary sanction, whereas **`CCEO c. 1440`** (prohibited *communicatio in sacris*, `puniri potest`) is the **sole** specific delict left purely facultative after 2023 *Vocare Peccatores* (splitting against mandatory `2021 CIC c. 1381`, `puniatur`); conversely, `2023 CCEO c. 1442 §1` mandates the secondary clerical Eucharistic-profanation penalty kept facultative in `2021 CIC c. 1382 §1`.
   - **Zero-Defect 3,298-Canon Structural Graph & 100-Year Gregorian Calendar Sweep (`2025–2124`, `36,524` Days):** Confirms `0` non-existent canon references, `0` self-loops, `0` true orphan paragraphs/items, `0` cycles of size `≥ 3`, and exact `5` size-2 Tarjan SCCs (`4` CIC + `1` CCEO). Across all `36,524` days of `2025–2124` (secular `2100` non-leap): `0` Good Friday / March 25 collisions (140-year drought `2017–2156`; `2039` and `2050` have Easter April 10, making Mar 25 a Lenten Friday solemnity lifting abstinence), `13` `Dec 8 → Dec 9` DDW `Prot. n. 51/25` transfers, `25` Annunciation Holy Week/Octave leaps (incl. `3` 15-day Palm Sunday leaps), `7` St. Joseph Holy Week anticipations, `1` unique `2038-06-24` Corpus Christi/St. John Baptist collision, and **`5,849` (16.01%)** 5-Conference obligation/abstinence split days.
10. **Second-Wave Non-Penal Governance (`consensus`/`consilium`) & Dispensation-Authority Audit (`NonPenalBlindAudit.lean`):**
    - **3,298-Canon Governance Density Census:** `51` CIC (`2.91%`) vs. `132` CCEO (`8.54%`) institutional `consensus` canons (**2.933×** higher CCEO density; **4.75×** higher in temporal goods: `12/48` Title XXIII vs. `3/57` Book V), `46` CIC (`2.63%`) vs. `83` CCEO (`5.37%`) `consilium` canons (**2.045×** higher CCEO density), `267` union.
    - **5 Procedural Contrasts (`CIC cc. 50, 127` vs. `CCEO cc. 934, 1517`) & 5 Technical Validity/Liceity Flips (3 Eastern Synodal Norms Segregated):** Led by `GOV-01` complete two-way orthogonal taxation flip (`CIC c. 1263` finance + presbyteral *consilium* vs. `CCEO c. 1012 §1` finance *consensus* only), `GOV-02` extraordinary administration (`c. 1277` vs. `c. 263 §4`), `GOV-03` finance-council appointment (`c. 492 §1` vs. `c. 263 §1`), `GOV-04` church building (`c. 1215 §2` vs. `c. 870`), and `GOV-05` below-`minSum` & indivisible alienation disclosure (`c. 1292 §§1, 3` vs. `cc. 1038 §2, 1039`).
    - **8 Z3 Dispensation/Irregularity Deadlocks (`DISP-01..08`, `17/17` Z3 checks):** Including `DISP-01` occult ordination reservation flip (`CIC c. 1047 §4` Ordinary vs. `CCEO c. 767 §§1–2` Patriarch / diaspora Holy See), `DISP-03` internal Latin `CIC c. 1047 §3` vs. `c. 1048` friction & confessor dispensing power split (`CCEO c. 767 §3`), `DISP-04` patriarchal territorial power over homicide/abortion (`CCEO c. 767 §2`), and `DISP-05` eparchial-right monastery perpetual vow *casus perplexus* deadlock (`CCEO cc. 795 §2, 797 §1`), alongside **4** universal UNSAT safety-floor invariants (`safe01`–`safe04`).
11. **18-Case Published Roman Rota & Apostolic Signatura Validation Benchmark (`RotaSignaturaBenchmark.lean`):**
    - Executes our formal statutory and $K_3$ open-texture engines against **12** published Roman Rota decisions (`RR-01..12`, 1965–2016) and **6** published Apostolic Signatura decrees (`AS-01..06`, 1992–2011), achieving **18/18 (100%)** concordance (`11 TP + 7 TN`, `0 FP`, `0 FN`) with `0`-pivot crisp evaluation on all `10` determinate/administrative cases and singleton minimal $K_3$ pivot refinement on all `8` open-texture Rota cases.

---

## Quick Start & Reproducibility

### Prerequisites

- **Lean 4 (`elan`):** Automatically installs `leanprover/lean4:v4.35.0` from [`lean-toolchain`](lean-toolchain).
- **Z3 CLI & Python `z3-solver`:** Tested with Z3 `5.3.0` (`brew install z3` or `apt-get install z3`, plus `pip install z3-solver`).
- **Google Chrome** *(optional, for re-rendering `docs/paper.pdf` via `scripts/render_paper_html.py --pdf`)*.
- **Node.js 20+** *(optional, for building the `web/` explorer locally)*.

### One-Command Full Verification

```bash
./scripts/reproduce_all.sh          # Re-run all 11 Z3 scripts, build + run canon-smt/canon-cli, static scan & collectAxioms
./scripts/reproduce_all.sh --clean  # Same, starting from `lake clean`
```

The script verifies:
1. All **11** Python/Z3 audit & generator scripts (`tools/smt_hunter.py`, `tools/corpus_audit.py`, `tools/vocare_peccatores_smt.py`, `tools/blind_multibook_smt.py`, `tools/cceo_deep_smt.py`, `tools/blind_corpus_smt_v2.py`, `tools/amendment_dossier.py`, `tools/corpus_modality_audit.py`, `tools/particular_law_smt.py`, `tools/novelty_stress_hunter.py`, `tools/nonpenal_blind_hunter.py`) execute cleanly offline against cached `tools/corpus_data/`, verify bit-for-bit SHA-256 determinism across regenerated Lean certificates & deterministic JSON reports (including `tools/nonpenal_blind_report.json`), and validate the full 21-proposal `dossier/amendment_proposals.json` (`AP-1.1..4.4`).
2. `lake build` and `lake build canon-smt canon-cli` compile all **51** Lean library files (`53` jobs) and **2** native executables (`31` jobs) with **0 errors and 0 warnings**.
3. `lake exe canon-smt` compiles all **30** `QF_LIA` + `declare-datatype` queries directly from `SMTExport` / `SMTExportV2`, verifies `30/30` in Z3 and `15/15` live Z3 `(get-model)` outputs inside Lean (`tools/lean_smt_export_report.json`), and `lake exe canon-cli` passes **7/7** subcommand smoke checks.
4. Static soundness scanning across all **53** `.lean` files (`61,602` lines) confirms **0** occurrences of `sorry`, `admit`, `axiom`, `unsafe`, `partial`, `implemented_by`, `extern`, `native_decide`, or `opaque`.
5. Exhaustive `Lean.collectAxioms` over every compiled `CanonLaw.*` constant confirms **`BAD_AXIOM_COUNT = 0`** across **35,635 compiled constants** (`12,499` `thmInfo`) and strictly standard Lean axioms `[propext, Classical.choice, Quot.sound]`.

### Native Lean 4 Executables (`canon-smt` & `canon-cli`)

```bash
# Single-source Lean 4 -> SMT-LIB2 v2.1 compiler & live Z3 runtime model verification (30/30 checks)
lake exe canon-smt

# Native terminal CLI over all 3,298 CIC/CCEO canons, Particular Law, Conclave, Rota K3 & Dossier
lake exe canon-cli lookup cic 1078
lake exe canon-cli lookup cceo 1380
lake exe canon-cli particular --jurisdiction germany --feast assumption --day monday --kirchenaustritt
lake exe canon-cli conclave --age-at-vacancy 79 --ballots 35 --votes-for 80 --total-electors 120 --post2007
lake exe canon-cli open-texture false open moral false
lake exe canon-cli dossier
lake exe canon-cli stats
```

### Rendering the Paper & Running the Web Explorer Locally

```bash
# Render paper/main.tex + paper/references.bib -> docs/paper.html & docs/paper.pdf
python3 scripts/render_paper_html.py --pdf

# Build and serve the interactive Web Explorer locally
cd web && npm install && npm run build && npm run dev
```

---

## Repository Layout

```text
canon-law-lean/
├── .github/workflows/verify.yml  # GitHub Actions CI running Lean 4 + Z3 + reproduce_all.sh
├── CanonLaw.lean                 # Root aggregator importing all 50 submodules
├── CanonLaw/                     # 50 Lean 4 formalization, deontic, calendar, VELM, benchmark, SMT, CLI & audit modules
├── MainSMT.lean                  # Native executable entrypoint (`lake exe canon-smt`, 30/30 checks)
├── MainCLI.lean                  # Native executable entrypoint (`lake exe canon-cli`, 7 subcommands)
├── tools/                        # 11 Z3 5.3.0 SMT, full-corpus, stress-test & dossier scripts + JSON reports
│   └── corpus_data/              # 18 cached official vatican.va Latin HTML source files
├── dossier/                      # Canonist Review Brief & 21-Proposal JCD Amendment Dossier (MD + JSON)
├── scripts/
│   ├── reproduce_all.sh          # One-command reproducible verification harness (11/11 scripts + Lean + exes)
│   └── render_paper_html.py      # LaTeX + BibTeX -> standalone HTML & headless-Chrome PDF renderer
├── paper/                        # LaTeX manuscript (main.tex, references.bib, arxiv_bundle.tar.gz)
├── docs/                         # Rendered standalone paper.html and printable paper.pdf
├── web/                          # Interactive TypeScript/React Explorer (Netlify, incl. 3,298-canon Latin reader)
├── lakefile.toml                 # Pure Lean 4 Lake build & executable configuration (zero deps)
└── lean-toolchain                # Pinned to leanprover/lean4:v4.35.0
```

---

## Scope & Non-Substitution Disclaimer

This repository is an **academic formal specification and automated statutory analysis** of selected norms of the 1983 *Codex Iuris Canonici*, the 1990 *Codex Canonum Ecclesiarum Orientalium*, and subsequent universal and particular legislation. It models explicit canonical rules, structural preconditions, and symbolic edge cases to verify logical consistency and detect statutory drift.

**It is NOT ecclesiastical tribunal jurisprudence, pastoral governance, or canonical legal counsel.** Formalized models cannot substitute for:
- The authentic interpretation of the Legislator or the Dicastery for Legislative Texts (c. 16 §1),
- The judicial moral certitude of a competent ecclesiastical tribunal evaluating concrete proofs and open-textured facts (c. 1608),
- The pastoral prudence and canonical equity of a Diocesan Bishop, Ordinary, or qualified canonist (*J.C.L.* / *J.C.D.*).
