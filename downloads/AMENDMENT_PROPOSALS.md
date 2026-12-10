# JCD Canonist Amendment Proposal Dossier

## Machine-Verified Legislative Drafts for the 1983 *Codex Iuris Canonici* (CIC) and 1990 *Codex Canonum Ecclesiarum Orientalium* (CCEO)

> **Scope & Methodological Discipline:** Every proposal below is grounded in (1) verbatim official Vatican Latin primary texts (`vatican.va`, *Acta Apostolicae Sedis*), (2) machine-verified counterexample witnesses from Z3 5.3.0 SMT solving and full 3,298-canon citation-graph analysis, and (3) kernel-checked Lean 4 proofs (`CanonLaw.AmendmentDossier`, `V2`, `V3`, `V4`, `V5`, and sibling audit modules). Authentic Eastern Catholic canonical traditions are explicitly excluded from legislative harmonization and itemized in Section V; `vatican.va` HTML publication lags are strictly separated as non-legislative editorial maintenance in Part IV.

### Executive Summary Matrix

| Category | Count | Nature of Action | Kernel Certificate Module |
| :--- | ---: | :--- | :--- |
| **Part I — Mechanical Cross-Reference Restorations** | **8** (5 CIC, 3 CCEO) | Surgical pointer restoration (2015 marriage reforms) | `CanonLaw.FullCorpusAudit` |
| **Part II — Post-2023 *Vocare Peccatores* Harmonizations** | **5** | Safeguarding, age-16 parity, prescription & tolling repair | `CanonLaw.VocarePeccatoresAudit`, `CanonLaw.AmendmentAuditor` |
| **Part III — Dual-Code Structural & *Lacuna* Proposals** | **4** | Gender reciprocity, *Ecclesia supplet*, *sede vacante* routing | `CanonLaw.CrossCodeHunter`, `CanonLaw.LacunaHunter`, `CanonLaw.BlindDiscoveryV2` |
| **Tier 4 — Cross-Instrument Safeguarding & Penal Discretion (`#18–#21`)** | **4** | 2021 SST CSAM parity, CCEO c. 1440, CIC c. 1382 §1, VELM Art. 6 f) clock | `CanonLaw.AmendmentDossierV2`, `CanonLaw.NoveltyStressTests`, `CanonLaw.VosEstisLuxMundi` |
| **Tier 5 — Non-Penal Governance & Dispensation Harmonization (`#22–#25`)** | **4** | Eparchial monastery vow *casus perplexus*, CIC c. 1048, CCEO cc. 763/767, taxation flip | `CanonLaw.AmendmentDossierV3`, `CanonLaw.NonPenalBlindAudit` |
| **Tier 6 — Consecrated Life & Processual Harmonization (`#26–#28`)** | **3** | 2023 *Expedit* temporary-vow 30d recourse, CCEO c. 1315 §3 tolling, 2019 *Communis Vita* | `CanonLaw.AmendmentDossierV4`, `CanonLaw.ConsecratedAndProcessualAudit` |
| **Tier 7 — Sacraments & Temporal Goods Final Harmonization (`#29–#30`)** | **2** | 2022 *Competentias* Art. 9 superior parity (CIC c. 1308), CCEO c. 721 §1 explicit `valide` | `CanonLaw.AmendmentDossierV5`, `CanonLaw.FinalBooksBlindAudit` |
| **Total Legislative Amendment Proposals** | **30** | Formal legislative drafts (`Textus Vigens` -> `Textus Emendatus`) | `CanonLaw.AmendmentDossier`, `V2`, `V3`, `V4`, `V5` |
| **Part IV — `vatican.va` Web Edition Sync Checklist** | **39 unique canons** (19 checkpoints) | **Non-legislative** HTML publishing maintenance only (incl. `WL-19` `CCEO c. 598 §2`) | `CanonLaw.FullCorpusAudit`, `ConsecratedAndProcessualAudit`, `FinalBooksBlindAudit` |
| **Section V — Preserved Eastern Traditions Excluded** | **12** | Explicitly protected against over-harmonization (0 overlap) | `CanonLaw.AmendmentDossier`, `V2`, `V3`, `V4`, `V5` |

---

## Part I — Mechanical Cross-Reference Restoration (8 Confirmed Unpatched 2015 Drifts)

Minimal surgical pointer repairs for the 5 CIC Book VII canons and 3 CCEO canons left pointing to pre-2015 targets after Mitis Iudex Dominus Iesus and Mitis et Misericors Iesus, including the sole dangling structural item pointer (CCEO c. 1380).

### AP-1.1 — `CIC c. 1425 §1, 1° b)`: Restore Documentary-Process Pointer in Collegiate Tribunal Reservation

- **Code:** `CIC` | **Origin:** Mitis Iudex Dominus Iesus (Aug 15, 2015; effective Dec 8, 2015)
- **Affected Reference:** `CIC c. 1425 §1, 1° b)`: `cann. 1686 et 1688` -> `cann. 1688 et 1690`

**Textus Vigens (Official Latin):**

> Can. 1425 — § 1. Reprobata contraria consuetudine, tribunali collegiali trium iudicum reservantur: 1° causae contentiosae: a) de vinculo sacrae ordinationis; b) de vinculo matrimonii, firmis praescriptis cann. 1686 et 1688;

**Textus Emendatus Propositus:**

> Can. 1425 — § 1. Reprobata contraria consuetudine, tribunali collegiali trium iudicum reservantur: 1° causae contentiosae: a) de vinculo sacrae ordinationis; b) de vinculo matrimonii, firmis praescriptis cann. 1688 et 1690;

**Canonical Rationale:** In 1983, cc. 1686 and 1688 were the single-judge first- and second-instance canons of the documentary marriage nullity process, carving an exception out of the three-judge collegiate tribunal rule of c. 1425 §1, 1° b). Mitis Iudex renumbered the documentary process to cc. 1688–1690 (and placed the processus brevior proof session in c. 1686) without updating c. 1425. Updating 'cann. 1686 et 1688' to 'cann. 1688 et 1690' restores exact statutory alignment; the Dicastery for Legislative Texts may optionally consider an accompanying reference to c. 1683 (processus brevior coram Episcopo) and c. 1673 §4.

- **Lean 4 Witness Theorem(s):** `CanonLaw.FullCorpusAudit.cic_2015_mitis_iudex_exact_five_drifted_canons`, `CanonLaw.FullCorpusAudit.confirmed_unpatched_drifts_exact_count`
- **Lean 4 Patch / Invariant Theorem(s):** `CanonLaw.FullCorpusAudit.all_confirmed_unpatched_drifts_are_from_2015_marriage_reforms`
- **Zero-Regression Verification:** Purely technical re-indexing of stale procedural pointers; alters zero substantive tribunal competencies established by Mitis Iudex.

### AP-1.2 — `CIC c. 1639 §1`: Restore New-Ground-on-Appeal Exception Pointer

- **Code:** `CIC` | **Origin:** Mitis Iudex Dominus Iesus (Aug 15, 2015; effective Dec 8, 2015)
- **Affected Reference:** `CIC c. 1639 §1`: `can. 1683` -> `can. 1680, § 4`

**Textus Vigens (Official Latin):**

> Can. 1639 — § 1. Salvo praescripto can. 1683, in gradu appellationis non potest admitti nova petendi causa, ne per modum quidem utilis cumulationis; ideoque litis contestatio in eo tantum versari potest, ut prior sententia vel confirmetur vel reformetur sive ex toto sive ex parte.

**Textus Emendatus Propositus:**

> Can. 1639 — § 1. Salvo praescripto can. 1680, § 4, in gradu appellationis non potest admitti nova petendi causa, ne per modum quidem utilis cumulationis; ideoque litis contestatio in eo tantum versari potest, ut prior sententia vel confirmetur vel reformetur sive ex toto sive ex parte.

**Canonical Rationale:** Pre-2015 c. 1683 authorized an appellate tribunal in marriage nullity cases to admit a new ground of nullity tamquam in prima instantia. Mitis Iudex moved that exact provision verbatim into c. 1680 §4 while repurposing c. 1683 for processus brevior competence, leaving c. 1639 §1 pointing to an unrelated canon.

- **Lean 4 Witness Theorem(s):** `CanonLaw.FullCorpusAudit.cic_2015_mitis_iudex_exact_five_drifted_canons`, `CanonLaw.FullCorpusAudit.confirmed_unpatched_drifts_exact_count`
- **Lean 4 Patch / Invariant Theorem(s):** `CanonLaw.FullCorpusAudit.all_2015_marriage_reform_incoming_pointers_drifted`
- **Zero-Regression Verification:** Restores the exact statutory referent of the appellate nova petendi causa exception without modifying ordinary appellate practice.

### AP-1.3 — `CIC c. 1693 §2`: Restore Second-Instance Separation-of-Spouses Appeal Pointer

- **Code:** `CIC` | **Origin:** Mitis Iudex Dominus Iesus (Aug 15, 2015; effective Dec 8, 2015)
- **Affected Reference:** `CIC c. 1693 §2`: `can. 1682, § 2` -> `can. 1680, § 2`

**Textus Vigens (Official Latin):**

> Can. 1693 — § 2. Si processus contentiosus ordinarius adhibitus sit et appellatio proponatur, tribunal secundi gradus ad normam can. 1682, § 2 procedat, servatis servandis.

**Textus Emendatus Propositus:**

> Can. 1693 — § 2. Si processus contentiosus ordinarius adhibitus sit et appellatio proponatur, tribunal secundi gradus ad normam can. 1680, § 2 procedat, servatis servandis.

**Canonical Rationale:** In cases of separation of spouses tried by the ordinary contentious process, c. 1693 §2 formerly cross-referenced pre-2015 c. 1682 §2 (appellate decree confirmation vs. admission to ordinary examination). Mitis Iudex replaced c. 1682 §2 with parochial register notification and moved the second-instance appellate procedure to c. 1680 §2.

- **Lean 4 Witness Theorem(s):** `CanonLaw.FullCorpusAudit.cic_2015_mitis_iudex_exact_five_drifted_canons`, `CanonLaw.FullCorpusAudit.confirmed_unpatched_drifts_exact_count`
- **Lean 4 Patch / Invariant Theorem(s):** `CanonLaw.FullCorpusAudit.all_2015_marriage_reform_incoming_pointers_drifted`
- **Zero-Regression Verification:** Re-links second-instance spousal separation appeals to the actual post-2015 appellate tribunal norm (c. 1680 §2).

### AP-1.4 — `CIC c. 1694`: Restore Territorial Competence Pointer for Separation of Spouses

- **Code:** `CIC` | **Origin:** Mitis Iudex Dominus Iesus (Aug 15, 2015; effective Dec 8, 2015)
- **Affected Reference:** `CIC c. 1694`: `can. 1673` -> `can. 1672`

**Textus Vigens (Official Latin):**

> Can. 1694 — Quod attinet ad tribunalis competentiam, serventur praescripta can. 1673.

**Textus Emendatus Propositus:**

> Can. 1694 — Quod attinet ad tribunalis competentiam, serventur praescripta can. 1672.

**Canonical Rationale:** Pre-2015 c. 1673 enumerated the titles of territorial competence in matrimonial causes; Mitis Iudex consolidated those titles into c. 1672 (1° place of celebration, 2° domicile/quasi-domicile of either or both parties, 3° place where most proofs are collected) and reassigned c. 1673 to tribunal constitution. Updating c. 1694 from 'can. 1673' to 'can. 1672' restores the intended forum-of-competence pointer.

- **Lean 4 Witness Theorem(s):** `CanonLaw.FullCorpusAudit.cic_2015_mitis_iudex_exact_five_drifted_canons`, `CanonLaw.FullCorpusAudit.confirmed_unpatched_drifts_exact_count`
- **Lean 4 Patch / Invariant Theorem(s):** `CanonLaw.FullCorpusAudit.all_2015_marriage_reform_incoming_pointers_drifted`
- **Zero-Regression Verification:** Restores territorial competence rules for spousal separation causes without altering any nullity forum title.

### AP-1.5 — `CIC c. 1700 §1`: Restore Super Rato Suspension Pointer in Non-Consummated Marriage Instruction

- **Code:** `CIC` | **Origin:** Mitis Iudex Dominus Iesus (Aug 15, 2015; effective Dec 8, 2015)
- **Affected Reference:** `CIC c. 1700 §1`: `can. 1681` -> `can. 1678, § 4`

**Textus Vigens (Official Latin):**

> Can. 1700 — § 1. Firmo praescripto can. 1681, horum processuum instructionem committat Episcopus, stabiliter vel in singulis casibus, tribunali suae vel alienae dioecesis aut idoneo sacerdoti.

**Textus Emendatus Propositus:**

> Can. 1700 — § 1. Firmo praescripto can. 1678, § 4, horum processuum instructionem committat Episcopus, stabiliter vel in singulis casibus, tribunali suae vel alienae dioecesis aut idoneo sacerdoti.

**Canonical Rationale:** Pre-2015 c. 1681 permitted a tribunal discovering a very probable doubt of non-consummation during a nullity trial to suspend the nullity cause and complete instruction for a papal dispensation super rato. Mitis Iudex relocated that norm to c. 1678 §4 while reusing c. 1681 for nova causae propositio.

- **Lean 4 Witness Theorem(s):** `CanonLaw.FullCorpusAudit.cic_2015_mitis_iudex_exact_five_drifted_canons`, `CanonLaw.FullCorpusAudit.confirmed_unpatched_drifts_exact_count`
- **Lean 4 Patch / Invariant Theorem(s):** `CanonLaw.FullCorpusAudit.all_2015_marriage_reform_incoming_pointers_drifted`
- **Zero-Regression Verification:** Restores the exact cross-reference linking super rato instruction to suspended nullity proceedings.

### AP-1.6 — `CCEO c. 1084 §1, 2°`: Restore Eastern Documentary-Process Pointer in Collegiate Tribunal Reservation

- **Code:** `CCEO` | **Origin:** Mitis et Misericors Iesus (Aug 15, 2015; effective Dec 8, 2015)
- **Affected Reference:** `CCEO c. 1084 §1, 2°`: `cann. 1372 - 1374` -> `cann. 1374 - 1376`

**Textus Vigens (Official Latin):**

> Can. 1084 - § 1. Tribunali collegiali trium iudicum reservantur: 1° causae de vinculo sacrae ordinationis; 2° causae de vinculo matrimonii firmis cann. 1372 - 1374;

**Textus Emendatus Propositus:**

> Can. 1084 - § 1. Tribunali collegiali trium iudicum reservantur: 1° causae de vinculo sacrae ordinationis; 2° causae de vinculo matrimonii firmis cann. 1374 - 1376;

**Canonical Rationale:** Mirroring CIC c. 1425 §1, 1° b), CCEO c. 1084 §1, 2° preserved the 1990 pointer to the documentary marriage process ('cann. 1372 - 1374'). Mitis et Misericors Iesus shifted the documentary process to cc. 1374–1376 while assigning cc. 1372–1373 to the processus brevior. Updating to 'cann. 1374 - 1376' restores statutory coherence (with optional reference to c. 1369 for the processus brevior coram Episcopo).

- **Lean 4 Witness Theorem(s):** `CanonLaw.FullCorpusAudit.cceo_2015_mmi_exact_three_drifted_canons`, `CanonLaw.FullCorpusAudit.confirmed_unpatched_drifts_exact_count`
- **Lean 4 Patch / Invariant Theorem(s):** `CanonLaw.FullCorpusAudit.all_confirmed_unpatched_drifts_are_from_2015_marriage_reforms`
- **Zero-Regression Verification:** Purely mechanical Eastern cross-reference repair; preserves all Eastern patriarchal and eparchial tribunal structures.

### AP-1.7 — `CCEO c. 1320 §1`: Restore Eastern New-Ground-on-Appeal Exception Pointer

- **Code:** `CCEO` | **Origin:** Mitis et Misericors Iesus (Aug 15, 2015; effective Dec 8, 2015)
- **Affected Reference:** `CCEO c. 1320 §1`: `can. 1369` -> `can. 1366, § 4`

**Textus Vigens (Official Latin):**

> Can. 1320 - § 1. Salvo can. 1369 in gradu appellationis non potest admitti nova petendi causa, ne per modum quidem utilis cumulationis; ideoque litis contestatio in eo tantum versari potest, ut prior sententia vel confirmetur vel reformetur sive ex toto sive ex parte.

**Textus Emendatus Propositus:**

> Can. 1320 - § 1. Salvo can. 1366, § 4 in gradu appellationis non potest admitti nova petendi causa, ne per modum quidem utilis cumulationis; ideoque litis contestatio in eo tantum versari potest, ut prior sententia vel confirmetur vel reformetur sive ex toto sive ex parte.

**Canonical Rationale:** Exact Eastern counterpart of CIC c. 1639 §1 (AP-1.2). Pre-2015 CCEO c. 1369 governed admission of a new nullity ground at appeal; Mitis et Misericors Iesus moved that norm to c. 1366 §4 and repurposed c. 1369 for the processus brevior.

- **Lean 4 Witness Theorem(s):** `CanonLaw.FullCorpusAudit.cceo_2015_mmi_exact_three_drifted_canons`, `CanonLaw.FullCorpusAudit.confirmed_unpatched_drifts_exact_count`
- **Lean 4 Patch / Invariant Theorem(s):** `CanonLaw.FullCorpusAudit.all_2015_marriage_reform_incoming_pointers_drifted`
- **Zero-Regression Verification:** Restores the exact appellate exception pointer in CCEO Title XXV without altering Eastern appellate competence.

### AP-1.8 — `CCEO c. 1380`: Repair Sole Broken Structural Item Pointer in Both Codes (CCEO c. 1380 -> can. 1359, nn. 2 et 3)

- **Code:** `CCEO` | **Origin:** Mitis et Misericors Iesus (Aug 15, 2015; effective Dec 8, 2015)
- **Affected Reference:** `CCEO c. 1380`: `can. 1359, nn. 2 et 3` -> `can. 1358` **[BROKEN STRUCTURAL ITEM TARGET]**

**Textus Vigens (Official Latin):**

> Can. 1380 - Quod attinet ad tribunalis competentiam, servetur can. 1359, nn. 2 et 3.

**Textus Emendatus Propositus:**

> Can. 1380 - Quod attinet ad tribunalis competentiam, servetur can. 1358.

**Canonical Rationale:** Across all 3,298 canons of CIC and CCEO audited by our full-corpus graph scanner, CCEO c. 1380 is the SOLE canon containing a literally nonexistent structural item target: pre-2015 c. 1359 listed four numbered titles of territorial competence (nn. 1°–4°), whereas Mitis et Misericors Iesus moved territorial competence into c. 1358 (nn. 1°–3°, paralleling CIC c. 1672) and replaced c. 1359 with five unnumbered-item paragraphs (§§ 1–5) on tribunal constitution. Pointing c. 1380 to 'can. 1358' repairs the dangling reference and matches CIC c. 1694 (AP-1.4).

- **Lean 4 Witness Theorem(s):** `CanonLaw.FullCorpusAudit.cceo_1380_sole_broken_structural_item_pointer`, `CanonLaw.FullCorpusAudit.cceo_2015_mmi_exact_three_drifted_canons`, `CanonLaw.FullCorpusAudit.detector_a_structural_target_audit`
- **Lean 4 Patch / Invariant Theorem(s):** `CanonLaw.FullCorpusAudit.all_confirmed_unpatched_drifts_are_from_2015_marriage_reforms`
- **Zero-Regression Verification:** Eliminates the only syntactically dangling canon-item citation in the entire 3,298-canon universal Catholic corpus.

---

## Part II — Post-2023 Vocare Peccatores Technical Harmonization Drafts (5 Proposals)

Targeted safeguarding, juvenile-exemption, and prescription repairs for residual technical discrepancies and shared structural defects between 2021 CIC Book VI and 2023 CCEO Title XXVII / c. 1152.

### AP-2.1 — `CCEO c. 1453 §5 n. 3°`: Align Vulnerable-Adult Cognitive Threshold in Pornographic-Images Delict with CIC c. 1398 §1 n. 3°

- **Code:** `CCEO` | **Origin:** Vocare Peccatores Art. 16 (Mar 20, 2023; effective Jun 29, 2023)
- **Affected Reference:** `CCEO c. 1453 §5 n. 3°`: `personarum quae habitualiter usum rationis carent` -> `personarum quae habitualiter usum imperfectum rationis habent vel quibus ius parem tutelam agnoscit`

**Textus Vigens (Official Latin):**

> Can. 1453 - § 5. ... 3º qui contra bonos mores sibi comparat, detinet, exhibet vel divulgat, quovis modo et quolibet instrumento, imagines pornographicas minorum vel personarum quae habitualiter usum rationis carent.

**Textus Emendatus Propositus:**

> Can. 1453 - § 5. ... 3º qui contra bonos mores sibi comparat, detinet, exhibet vel divulgat, quovis modo et quolibet instrumento, imagines pornographicas minorum vel personarum quae habitualiter usum imperfectum rationis habent vel quibus ius parem tutelam agnoscit.

**Canonical Rationale:** 2021 CIC c. 1398 §1 nn. 1°–3° adopted the broadened safeguarding threshold 'habitualiter usum imperfectum rationis habet/habent' (matching 2021 SST Art. 6), extending protection to adults with moderate cognitive impairment. Art. 16 of Vocare Peccatores reverted to the narrower total-incapacity formula 'habitualiter usu rationis caret / usum rationis carent'. In nn. 1°–2° the catch-all 'vel cui ius parem tutelam agnoscit' mitigates the discrepancy, but n. 3° omits that clause entirely—and because CCEO deliberately preserves strict penal legality (no CIC c. 1399 general clause), an Eastern tribunal faces a literal statutory gap. Harmonizing n. 3° (and conformably nn. 1°–2°) closes the safeguarding gap while fully preserving Eastern ferendae sententiae procedure.

- **Lean 4 Witness Theorem(s):** `CanonLaw.VocarePeccatoresAudit.z3_replay_diff5_csam_imperfect_reason_gap`, `CanonLaw.VocarePeccatoresAudit.harmonized_delict_scope_divergence_iff`
- **Lean 4 Patch / Invariant Theorem(s):** `CanonLaw.VocarePeccatoresAudit.harmonized_delict_scope_counts`
- **Zero-Regression Verification:** Strictly expands vulnerable-adult safeguarding to match 2021 CIC c. 1398 §1 n. 3° and SST Art. 6 without altering Eastern ferendae sententiae mode or c. 1408.

### AP-2.2 — `CCEO c. 1413 §§1–2`: Align Penal Exemption Minimum Age (14 -> 16) with CIC c. 1323 n. 1°

- **Code:** `CCEO` | **Origin:** Vocare Peccatores (Mar 20, 2023 — omitted c. 1413 from its 23 amended canons)
- **Affected Reference:** `CCEO c. 1413 §§1–2`: `decimum quartum aetatis annum (age 14)` -> `sextum decimum aetatis annum (age 16)`

**Textus Vigens (Official Latin):**

> Can. 1413 - § 1. Nulli poenae est obnoxius, qui decimum quartum aetatis annum non explevit. § 2. Qui vero intra decimum quartum et duodevicesimum aetatis annum delictum commisit, puniri potest tantummodo poenis, quae privationem alicuius boni non includunt, nisi Episcopus eparchialis vel iudex in casibus specialibus aliter melius consuli posse censet eiusdem emendationi.

**Textus Emendatus Propositus:**

> Can. 1413 - § 1. Nulli poenae est obnoxius, qui sextum decimum aetatis annum non explevit. § 2. Qui vero intra sextum decimum et duodevicesimum aetatis annum delictum commisit, puniri potest tantummodo poenis, quae privationem alicuius boni non includunt, nisi Episcopus eparchialis vel iudex in casibus specialibus aliter melius consuli posse censet eiusdem emendationi.

**Canonical Rationale:** Vocare Peccatores amended 22 canons of Title XXVII and c. 1152, leaving c. 1413 unamended. As a result, a 14- or 15-year-old Eastern Catholic remains canonically punishable while a Latin Catholic of the exact same age committing the identical external violation is completely exempt under CIC c. 1323 n. 1°. Raising the lower threshold in c. 1413 §§1–2 from 14 to 16 eliminates this arbitrary rite-based disparity in juvenile penal liability while retaining Eastern pastoral discretion in §2 for 16- and 17-year-olds.

- **Lean 4 Witness Theorem(s):** `CanonLaw.VocarePeccatoresAudit.cceo_1413_not_amended`, `CanonLaw.VocarePeccatoresAudit.z3_replay_diff2_age_exemption_14_15`, `CanonLaw.VocarePeccatoresAudit.age_exemption_gap_iff_14_or_15`
- **Lean 4 Patch / Invariant Theorem(s):** `CanonLaw.LacunaHunter.patch3_clears_age_asymmetries_zero_regressions`
- **Zero-Regression Verification:** Harmonizes minimum age of penal responsibility without touching any sacramental age norm (e.g., CCEO c. 710 infant Communion) or Eastern c. 1413 §2 reformative penalties for ages 16–17.

### AP-2.3 — `CIC c. 1362 §1 n. 2° (and c. 1398 §2)`: Resolve the Three [36, 84)-Month Prescription Omissions Relative to 2023 CCEO c. 1152 §2

- **Code:** `CIC` | **Origin:** Pascite Gregem Dei (2021) vs. Vocare Peccatores Art. 23 (2023)
- **Affected Reference:** `CIC c. 1362 §1 n. 2°`: `cann. 1376, 1377, 1378, 1393, § 1, 1394, 1395, 1397, 1398, § 2` -> `cann. 1376, 1377, 1378, 1383, 1393, 1394, 1395, 1397, 1398, § 2 (with c. 1398 §2 also referencing c. 1395 §2)`

**Textus Vigens (Official Latin):**

> Can. 1362 - § 1. ... 1º de delictis Congregationi pro Doctrina Fidei reservatis, quae normis specialibus subiciuntur; 2º firmo praescripto n. 1, de actione ob delicta de quibus in cann. 1376, 1377, 1378, 1393, § 1, 1394, 1395, 1397, 1398, § 2, quae septennio praescribitur, vel de ea ob delicta de quibus in can. 1398, § 1, quae viginti annorum spatio praescribitur;

**Textus Emendatus Propositus:**

> Can. 1362 - § 1. ... 1º de delictis Dicasterio pro Doctrina Fidei reservatis, quae normis specialibus subiciuntur; 2º firmo praescripto n. 1, de actione ob delicta de quibus in cann. 1376, 1377, 1378, 1383, 1393, 1394, 1395, 1397, 1398, § 2, quae septennio praescribitur, vel de ea ob delicta de quibus in can. 1398, § 1, quae viginti annorum spatio praescribitur; [atque in can. 1398, § 2 pro 'in can. 1395, § 3' legatur 'in can. 1395, §§ 2-3'].

**Canonical Rationale:** Exhaustive Z3 differential auditing across 18 delict classes proves that 2021 CIC c. 1362 §1 n. 2° and 2023 CCEO c. 1152 §2 n. 2° diverge on exactly three delicts across the entire 36-to-83-month window: (1) CIC restricted '1393, § 1' while CCEO cited all of '1466' (including newly added §2 economic delicts); (2) CCEO Art. 15 folded stipend trafficking into c. 1449 §1 n. 3° (7 yr) while CIC left Mass-stipend trafficking in c. 1383 (3 yr); and (3) CCEO c. 1453 §7 covered '§§ 3-5' (including public sexual delicts by lay office-holders, 7 yr) while CIC c. 1398 §2 omitted c. 1395 §2. Updating CIC c. 1362 §1 n. 2° (and conformably n. 1° 'Dicasterio' per Praedicate Evangelium, plus c. 1398 §2) achieves exact 7-year parity across both codes.

- **Lean 4 Witness Theorem(s):** `CanonLaw.VocarePeccatoresAudit.prescription_divergence_exact_characterization`, `CanonLaw.VocarePeccatoresAudit.z3_replay_diff1_economic_delict_1393s2_vs_1466s2`, `CanonLaw.VocarePeccatoresAudit.z3_replay_diff1_stipend_profit_1383_vs_1449s1n3`, `CanonLaw.VocarePeccatoresAudit.z3_replay_diff1_lay_public_sexual_1398s2_vs_1453s7`, `CanonLaw.VocarePeccatoresAudit.prescription_asymmetry_universal_window`
- **Lean 4 Patch / Invariant Theorem(s):** `CanonLaw.VocarePeccatoresAudit.prescription_divergent_delict_count`
- **Zero-Regression Verification:** Brings CIC into parity with the newer 2023 CCEO financial and safeguarding prescription windows without reducing any existing term.

### AP-2.4 — `CIC c. 1362 §§1–2 (c. 1398 §2) & CCEO c. 1152 §§2, 4 (c. 1453 §7)`: Align Lay/Religious Minor-Abuse Prescription to 20 Years Running From Victim Age 18

- **Code:** `BOTH` | **Origin:** Shared structural gap in Pascite Gregem Dei (2021) & Vocare Peccatores (2023)
- **Affected Reference:** `CIC c. 1362 §§1–2 & CCEO c. 1152 §§2, 4`: `7-year prescription from date of delict for c. 1398 §2 / c. 1453 §7 minor abuse` -> `20-year prescription running from victim's 18th birthday for all minor-abuse delicts regardless of offender's clerical or lay/religious office-holder status`

**Textus Vigens (Official Latin):**

> CIC c. 1362 § 2: Praescriptio, nisi aliud in lege statuatur, decurrit ex die quo delictum patratum est, vel, si delictum sit permanens vel habituale, ex die quo cessavit. [CCEO c. 1152 § 4: Nisi aliud iure cautum sit, praescriptio decurrit ex die, quo delictum patratum est, vel, si delictum est permanens vel habituale, ex die, quo cessavit.]

**Textus Emendatus Propositus:**

> CIC c. 1362 § 2 (addatur in fine) / CCEO c. 1152 § 4 (addatur in fine): In delictis contra sextum Decalogi praeceptum [castitatem] cum minore commissis, de quibus in can. 1398, §§ 1-2 [CCEO can. 1453, §§ 5 et 7], actio criminalis [poenalis] viginti annorum spatio praescribitur, quae praescriptio decurrit ex die, quo minor decimum octavum aetatis annum explevit.

**Canonical Rationale:** While cleric-on-minor abuse benefits from a 20-year prescription running from the victim's 18th birthday under SST Art. 8 §2 (and 20-year statutory period in CIC c. 1362 §1 n. 2° / CCEO c. 1152 §2 n. 2°), non-clerical religious and lay ecclesiastical office-holders (CIC c. 1398 §2; CCEO c. 1453 §7) fall outside SST Art. 6 and receive only 7 years running from the date of the delict. Our Lean proof demonstrates universally that for every victim aged 10 or younger, the canonical action expires before legal adulthood in both codes. Extending the 20-year age-18 clock to both paragraphs closes this grave safeguarding asymmetry.

- **Lean 4 Witness Theorem(s):** `CanonLaw.VocarePeccatoresAudit.z3_replay_diff1_shared_lay_minor_abuse_pre_adulthood_expiry`, `CanonLaw.VocarePeccatoresAudit.lay_minor_abuse_expires_before_adulthood_for_young_victims`
- **Lean 4 Patch / Invariant Theorem(s):** `CanonLaw.AmendmentDossier.ap24_twenty_year_from_age18_eliminates_pre_adulthood_expiry`
- **Zero-Regression Verification:** Strictly harmonizes minor-victim protection across clerical and lay/religious ecclesiastical office-holders without weakening SST Art. 8 §2.

### AP-2.5 — `CIC c. 1362 §3 & CCEO c. 1152 §3`: Toll Active Penal Litigation Until Definitive Sentence While Retaining 3-Year Inactivity Limit

- **Code:** `BOTH` | **Origin:** Introduced in Pascite Gregem Dei (2021) and copied verbatim into Vocare Peccatores Art. 23 (2023)
- **Affected Reference:** `CIC c. 1362 §3 & CCEO c. 1152 §3`: `suspenditur per tres annos, quo termino elapso ... rursus currit tempus` -> `suspenditur donec sententia definitiva vel decretum extra iudicium feratur, nisi processus per tres annos continuos sine actu processuali intermissus sit`

**Textus Vigens (Official Latin):**

> CIC c. 1362 § 3 [CCEO c. 1152 § 3]: Reo ad normam can. 1723 [1474] citato vel modo praeviso in can. 1507, § 3 [1190 § 3], certiore facto de exhibitione accusationis libelli iuxta can. 1721, § 1 [1472 § 1], praescriptio actionis criminalis [poenalis] suspenditur per tres annos, quo termino elapso vel interrupta suspensione, cessationis processus poenalis causa, rursus currit tempus, quod adiungitur ad illud iam decursum pro praescriptione.

**Textus Emendatus Propositus:**

> CIC c. 1362 § 3 [CCEO c. 1152 § 3]: Reo ad normam can. 1723 [1474] citato vel modo praeviso in can. 1507, § 3 [1190 § 3], certiore facto de exhibitione accusationis libelli iuxta can. 1721, § 1 [1472 § 1], praescriptio actionis criminalis [poenalis] suspenditur donec sententia definitiva vel decretum extra iudicium feratur; si tamen processus poenalis per tres annos continuos sine ullo actu processuali intermissus sit vel cessaverit, rursus currit tempus, quod adiungitur ad illud iam decursum pro praescriptione.

**Canonical Rationale:** Both 2021 CIC c. 1362 §3 and 2023 CCEO c. 1152 §3 cap prescription suspension at a fixed 3-year ceiling regardless of whether the tribunal is actively trying the cause or a defendant is filing dilatory appeals. Z3 Optimize proves the minimum mid-trial collapse duration is 4 years (for a 3-year delict cited in year 2.5 or 3). Replacing the rigid 3-year trial cap with full active-litigation tolling—while preserving a 3-year continuous-inactivity trigger against abandoned or moribund dockets—is proved in Lean to eliminate 100% of active mid-trial collapses while still prescribing untimely filings and genuinely abandoned proceedings.

- **Lean 4 Witness Theorem(s):** `CanonLaw.AmendmentAuditor.live_2026_mid_trial_expiry_traps_discovered`, `CanonLaw.AmendmentAuditor.concrete_mid_trial_expiry_witnesses`, `CanonLaw.SMTCertificates.q3_min_mid_trial_collapse_duration_is_four`, `CanonLaw.VocarePeccatoresAudit.z3_replay_diff1_shared_mid_trial_expiry`
- **Lean 4 Patch / Invariant Theorem(s):** `CanonLaw.AmendmentAuditor.patch_eliminates_all_active_trial_expiry_traps`, `CanonLaw.AmendmentAuditor.untimely_filing_still_prescribed_under_patch`, `CanonLaw.AmendmentAuditor.abandoned_tribunal_inactivity_still_prescribes_under_patch`, `CanonLaw.SMTCertificates.q3_active_tolling_patch_eliminates_all_mid_trial_expiry`, `CanonLaw.VocarePeccatoresAudit.full_active_trial_suspension_eliminates_mid_trial_expiry`
- **Zero-Regression Verification:** Kernel-verified zero regressions: untimely pre-citation filings and 3-year abandoned dockets still extinguish identically.

---

## Part III — Dual-Code Structural & Lacuna Proposals (4 Proposals)

Focused inter-ritual reciprocity and procedural clarity drafts resolving verified CIC/CCEO validity collisions and Book I/VII statutory lacunae.

### AP-3.1 — `CIC c. 1089`: Symmetrize Abduction Diriment Impediment Gender Scope (Matching CCEO c. 806)

- **Code:** `CIC` | **Origin:** Asymmetry between 1983 CIC c. 1089 and 1990 CCEO c. 806
- **Affected Reference:** `CIC c. 1089 vs. CCEO c. 806`: `Inter virum et mulierem abductam ... nisi postea mulier a raptore separata` -> `Cum persona abducta ... nisi postea persona ab abducente vel retinente separata`

**Textus Vigens (Official Latin):**

> Can. 1089 — Inter virum et mulierem abductam vel saltem retentam intuitu matrimonii cum ea contrahendi, nullum matrimonium consistere potest, nisi postea mulier a raptore separata et in loco tuto ac libero constituta, matrimonium sponte eligat.

**Textus Emendatus Propositus:**

> Can. 1089 — Cum persona abducta vel saltem retenta intuitu matrimonii cum ea contrahendi, nullum matrimonium consistere potest, nisi postea persona ab abducente vel retinente separata et in loco tuto ac libero constituta, matrimonium sponte eligat.

**Canonical Rationale:** Both codes protect freedom of matrimonial consent from coercion through abduction or forcible detention. CCEO c. 806 already employs the gender-neutral formula 'Cum persona abducta vel saltem retenta', whereas CIC c. 1089 retains the historical asymmetry 'Inter virum et mulierem abductam'. Adopting CCEO c. 806's wording in CIC c. 1089 eliminates one of the four Z3-discovered mixed-rite marriage validity collisions without encroaching on any Eastern-only impediment.

- **Lean 4 Witness Theorem(s):** `CanonLaw.CrossCodeHunter.live_conflict4_abduction_gender_discovered`, `CanonLaw.SMTCertificates.q1_all_four_z3_witnesses_diverge`
- **Lean 4 Patch / Invariant Theorem(s):** `CanonLaw.CrossCodeHunter.targeted_single_patches_resolve_their_witnesses`, `CanonLaw.CrossCodeHunter.zero_regression_divine_law_invariants`, `CanonLaw.SMTCertificates.q1_harmonization_patch_eliminates_all_conflicts`
- **Zero-Regression Verification:** Strictly aligns CIC with the broader protection of consent already enacted in CCEO c. 806; preserves all divine-law matrimonial invariants.

### AP-3.2 — `CCEO c. 33`: Harmonize Spousal Ritual-Transfer Gender Symmetry with CIC c. 112 §1 n. 2°

- **Code:** `CCEO` | **Origin:** Unaligned by De Concordia inter Codices (2016) between CIC c. 112 §1 n. 2° and CCEO c. 33
- **Affected Reference:** `CCEO c. 33 vs. CIC c. 112 §1 n. 2°`: `Integrum est mulieri ad Ecclesiam sui iuris viri transire` -> `Integrum est coniugi ad Ecclesiam sui iuris alterius coniugis transire`

**Textus Vigens (Official Latin):**

> Can. 33 - Integrum est mulieri ad Ecclesiam sui iuris viri transire in matrimonio celebrando vel eo durante; matrimonio autem soluto libere potest ad pristinam Ecclesiam sui iuris redire.

**Textus Emendatus Propositus:**

> Can. 33 - Integrum est coniugi ad Ecclesiam sui iuris alterius coniugis transire in matrimonio celebrando vel eo durante; matrimonio autem soluto libere potest ad pristinam Ecclesiam sui iuris redire.

**Canonical Rationale:** While De Concordia inter Codices (2016) harmonized infant baptismal ascription (CIC c. 111 / CCEO cc. 29–30), it left CCEO c. 33 restricted to 'mulieri ... viri'. Z3 blind discovery identifies an active two-fold asymmetry: an Eastern Catholic husband marrying a Latin wife cannot exercise the statutory marriage-time transfer right that CIC c. 112 §1 n. 2° grants to 'coniux', and a spouse transferring via rescript rather than statutory marital transfer forfeits unilateral return upon widowhood. Replacing 'mulieri ... viri' with 'coniugi ... alterius coniugis' achieves clean spousal reciprocity across both codes.

- **Lean 4 Witness Theorem(s):** `CanonLaw.BlindDiscoveryV2.z3_C2b_cic112_vs_cceo33_husband_transfer_divergence`, `CanonLaw.BlindDiscoveryV2.z3_C2a_asymmetric_widowhood_return_right`, `CanonLaw.BlindDiscoveryV2.rescript_transfer_never_grants_unilateral_widowhood_return`
- **Lean 4 Patch / Invariant Theorem(s):** `CanonLaw.BlindDiscoveryV2.z3_C3a_post2016_de_concordia_married_ascription_parity`
- **Zero-Regression Verification:** Preserves CCEO c. 31 protection against improper inducement to change Churches and c. 112 §2 non-transfer by long liturgical custom.

### AP-3.3 — `CIC c. 144 §2`: Clarify Ecclesia Supplet Scope Regarding Canon 1112 Lay Marriage Delegation

- **Code:** `CIC` | **Origin:** Omission of c. 1112 §1 from CIC c. 144 §2's exhaustive faculty enumeration
- **Affected Reference:** `CIC c. 144 §2 -> c. 1112 §1`: `cann. 882, 883, 966, et 1111, § 1` -> `cann. 882, 883, 966, 1111, § 1, et 1112, § 1, firmo praescripto can. 1108, § 3`

**Textus Vigens (Official Latin):**

> Can. 144 — § 2. Eadem norma applicatur facultatibus de quibus in cann. 882, 883, 966, et 1111, § 1.

**Textus Emendatus Propositus:**

> Can. 144 — § 2. Eadem norma applicatur facultatibus de quibus in cann. 882, 883, 966, 1111, § 1, et 1112, § 1, firmo praescripto can. 1108, § 3.

**Canonical Rationale:** Canon 144 §2 enumerates four specific non-jurisdictional faculties supplied by the Church in common error or positive and probable doubt (cc. 882, 883, 966, and 1111 §1) while omitting c. 1112 §1 (lay persons delegated by the Diocesan Bishop with Holy See permission where priests and deacons are absent). Although jurists debate analogical extension under c. 19, leaving marital validity dependent on doctrinal analogy creates avoidable nullity exposure (and diverges sharply in mixed-rite contexts where c. 1108 §3 reserves assistance to a priest). Adding 'et 1112, § 1, firmo praescripto can. 1108, § 3' settles the lacuna expressly while respecting Eastern priestly blessing.

- **Lean 4 Witness Theorem(s):** `CanonLaw.LacunaHunter.hunter1_discovers_can1112_lay_delegation_lacuna`, `CanonLaw.LacunaHunter.hunter1_cleric_supplied_while_lay_witness_omitted`, `CanonLaw.MultiBookBlindHunter.certB3_mixed_rite_ecclesia_supplet_vs_sanatio_split`
- **Lean 4 Patch / Invariant Theorem(s):** `CanonLaw.LacunaHunter.patch1_clears_can144_lacuna_zero_regressions`, `CanonLaw.LacunaHunter.hunter1_judicial_power_never_supplied`
- **Zero-Regression Verification:** Preserves the strict c. 144 §1 exclusion of judicial power and expressly safeguards c. 1108 §3 (Solus sacerdos for Eastern Catholics).

### AP-3.4 — `CIC c. 1687 §1`: Establish Explicit Sede Vacante Routing for Processus Brevior Sentences

- **Code:** `CIC` | **Origin:** Mitis Iudex Dominus Iesus (2015) — c. 1683/1687 §1 exclusive Episcopus dioecesanus reservation
- **Affected Reference:** `CIC c. 1687 §1 (with cc. 427–428, 1683)`: `Episcopus dioecesanus ... sententiam ferat (silent on sede vacante)` -> `Explicit sede vacante transmission to the Metropolitan (or neighboring Diocesan Bishop per c. 1687 §3) when no Diocesan Bishop or Coadjutor is in office`

**Textus Vigens (Official Latin):**

> Can. 1687 § 1. Actis receptis, Episcopus dioecesanus, collatis consiliis cum instructore et assessore, perpensisque animadversionibus defensoris vinculi et, si quae habeantur, defensionibus partium, si moralem certitudinem de matrimonii nullitate adipiscitur, sententiam ferat. Secus causam ad ordinarium tramitem remittat.

**Textus Emendatus Propositus:**

> Can. 1687 § 1. Actis receptis, Episcopus dioecesanus, collatis consiliis cum instructore et assessore, perpensisque animadversionibus defensoris vinculi et, si quae habeantur, defensionibus partium, si moralem certitudinem de matrimonii nullitate adipiscitur, sententiam ferat. Secus causam ad ordinarium tramitem remittat. Sede vero vacante, si Episcopus dioecesanus desit, Administrator dioecesanus acta ad Metropolitam vel, si de ipsa sede metropolitana agatur, ad Episcopum dioecesanum viciniorem ad normam § 3 pro sententia ferenda transmittat.

**Canonical Rationale:** Mitis Iudex (c. 1683 and c. 1687 §1) reserves judgment in the processus brevior exclusively to the Diocesan Bishop as head and shepherd of the particular Church, which the Pontifical Council for Legislative Texts confirmed excludes a presbyteral Diocesan Administrator during sede vacante. When a diocese lacks a Coadjutor and experiences a multi-year vacancy, already-instructed briefer-process cases face a procedural deadlock. Codifying transmission of the acts to the Metropolitan (or senior suffragan / neighboring bishop per §3) preserves the episcopal character of the sentence while preventing indefinite denial of justice.

- **Lean 4 Witness Theorem(s):** `CanonLaw.LacunaHunter.hunter2_discovers_sede_vacante_brevior_deadlock`, `CanonLaw.LacunaHunter.hunter2_reachable_prolonged_vacancy_deadlock`
- **Lean 4 Patch / Invariant Theorem(s):** `CanonLaw.LacunaHunter.patch2_clears_brevior_deadlock_zero_regressions`, `CanonLaw.LacunaHunter.hunter2_coadjutor_prevents_deadlock`
- **Zero-Regression Verification:** Strictly preserves the rule that only a consecrated Diocesan Bishop renders a processus brevior sentence; zero expansion of presbyteral administrator authority.

---

## Tier 4 (Proposals #18–#21) — Cross-Instrument Safeguarding & Penal Discretion Harmonization (4 Proposals)

Verbatim legislative drafts resolving the 4-instrument CSAM inclusion inversion (2021 SST Art. 6 n. 2°), the sole surviving purely facultative specific delict across both Codes (CCEO c. 1440), the reversed Eucharistic profanation secondary clerical discretion split (CIC c. 1382 §1), and the 2023 VELM Art. 6 f) lay-moderator pre-majority prescription trap.

### AP-4.1 (Proposal #18) — `2021 SST Art. 6 n. 2° (Normae de delictis)`: Close Non-Linear CSAM Inclusion Inversion by Extending DDF Reservation to Adults Habitually Having Imperfect Use of Reason

- **Code:** `SST` | **Origin:** 2021 SST Normae de delictis (Oct 11, 2021) vs. 2021 CIC c. 1398 §1 n. 3°, 2023 CCEO c. 1453 §5 n. 3° & 2023 VELM Art. 1 §1 a) ***
- **Affected Reference:** `2021 SST Art. 6 n. 2°`: `libidinis vel lucri causa, imaginum pornographicarum minorum infra aetatem duodeviginti annorum` -> `contra bonos mores, imaginum pornographicarum minorum infra aetatem duodeviginti annorum vel personarum quae habitualiter rationis usum imperfectum habent`

**Textus Vigens (Official Latin):**

> Art. 6 ... 2° comparatio, detentio, exhibitio vel divulgatio, libidinis vel lucri causa, imaginum pornographicarum minorum infra aetatem duodeviginti annorum quovis modo et quolibet instrumento a clerico patrata.

**Textus Emendatus Propositus:**

> Art. 6 ... 2° comparatio, detentio, exhibitio vel divulgatio, contra bonos mores, imaginum pornographicarum minorum infra aetatem duodeviginti annorum vel personarum quae habitualiter rationis usum imperfectum habent, quovis modo et quolibet instrumento a clerico patrata.

**Canonical Rationale:** While 2021 SST Art. 6 n. 1° expressly extends DDF reservation for sixth-commandment sexual delicts to adults who habitually have an imperfect use of reason ('vel cum eo, qui habitualiter rationis usum imperfectum habet'), n. 2° (pornographic images) remained restricted solely to minors under age eighteen ('minorum infra aetatem duodeviginti annorum'). As a result, clerical CSAM involving adults with habitual imperfect—or even totally absent—use of reason is covered by 2021 CIC c. 1398 §1 n. 3° and 2023 VELM Art. 1 §1 a) *** (and, for total lack of reason, 2023 CCEO c. 1453 §5 n. 3°), yet escapes DDF reservation and SST Art. 8 §3 prescription derogation. Adding 'vel personarum quae habitualiter rationis usum imperfectum habent' (and aligning 'libidinis vel lucri causa' to 'contra bonos mores') restores monotonic coherence across all four papal safeguarding instruments.

- **Lean 4 Witness Theorem(s):** `CanonLaw.NoveltyStressTests.st1_witness_csam_habitual_imperfect_four_way_inversion`, `CanonLaw.NoveltyStressTests.st1_witness_csam_total_lack_sst_exclusion`, `CanonLaw.NoveltyStressTests.st1_sst_and_cceo_inclusion_inverts_across_offenses`, `CanonLaw.NoveltyStressTests.st1_sst_2021_csam_never_covers_any_adult`
- **Lean 4 Patch / Invariant Theorem(s):** `CanonLaw.AmendmentDossierV2.proposal18_repairs_csam_habitual_imperfect_and_total_lack`, `CanonLaw.AmendmentDossierV2.proposal18_eliminates_csam_inversion_with_zero_regression`
- **Zero-Regression Verification:** Strictly preserves cleric-only DDF reservation (SST Art. 1 §1), prior papal mandate for prelates (Art. 1 §2), sacramental seal inviolability (CIC c. 983 §1 / CCEO c. 733 §1), and leaves all non-CSAM delicts invariant.

### AP-4.2 (Proposal #19) — `CCEO c. 1440`: Harmonize Sole Surviving Purely Facultative Specific Delict (Communicatio in Sacris) While Preserving CCEO c. 671

- **Code:** `CCEO` | **Origin:** 1990 CCEO c. 1440 (unamended by 2023 Vocare Peccatores) vs. 2021 CIC c. 1381 (Pascite Gregem Dei)
- **Affected Reference:** `CCEO c. 1440 vs. 2021 CIC c. 1381`: `congrua poena puniri potest` -> `firmo praescripto can. 671, congrua poena puniatur`

**Textus Vigens (Official Latin):**

> Can. 1440 - Qui normas iuris de communicatione in sacris violat, congrua poena puniri potest.

**Textus Emendatus Propositus:**

> Can. 1440 - Qui normas iuris de communicatione in sacris violat, firmo praescripto can. 671, congrua poena puniatur.

**Canonical Rationale:** Full-corpus empirical scanning of all 36 canons of 2021 CIC Book VI Part II (cc. 1364–1399) and all 32 canons of post-2023 CCEO Title XXVII (cc. 1436–1467) proves that 35/35 specific CIC delicts and 31/32 CCEO delicts carry a mandatory primary sanction ('puniatur' / 'incurrit' / 'deponatur'), leaving CCEO c. 1440 as the lone surviving purely facultative specific delict after Vocare Peccatores. Updating 'puniri potest' to 'firmo praescripto can. 671, congrua poena puniatur' aligns mandatory penal drafting with CIC c. 1381 while expressly protecting all Eastern ecumenical pastoral sharing provisions of CCEO c. 671 §§2–5 and preserving CCEO c. 1408 (ferendae sententiae) and c. 1409 §1 (judicial moderation).

- **Lean 4 Witness Theorem(s):** `CanonLaw.NoveltyStressTests.st2_penal_discretion_exact_counts_68_canons`, `CanonLaw.NoveltyStressTests.st2_communicatio_in_sacris_mandatory_vs_facultative_split`
- **Lean 4 Patch / Invariant Theorem(s):** `CanonLaw.AmendmentDossierV2.proposal19_eliminates_sole_facultative_cceo_delict`, `CanonLaw.AmendmentDossierV2.proposal19_preserves_cceo_c671_and_other_canons`
- **Zero-Regression Verification:** Expressly safeguards lawful Eastern ecumenical sacramental sharing (CCEO c. 671 §§2–5), preserves ferendae sententiae discipline (CCEO c. 1408) and judicial moderation (c. 1409 §1), and leaves all other 31 CCEO Title XXVII canons untouched.

### AP-4.3 (Proposal #20) — `2021 CIC c. 1382 §1`: Align Secondary Clerical Sanction on Eucharistic Profanation with Mandatory 2023 CCEO c. 1442 §1

- **Code:** `CIC` | **Origin:** 2021 CIC c. 1382 §1 (Pascite Gregem Dei) vs. 2023 CCEO c. 1442 §1 (Vocare Peccatores Art. 12)
- **Affected Reference:** `2021 CIC c. 1382 §1 vs. 2023 CCEO c. 1442 §1`: `clericus praeterea alia poena, non exclusa dimissione e statu clericali, puniri potest` -> `clericus praeterea, pro delicti gravitate, alia poena, non exclusa dimissione e statu clericali, puniatur`

**Textus Vigens (Official Latin):**

> Can. 1382 - § 1. Qui species consecratas abicit aut in sacrilegum finem abducit vel retinet, in excommunicationem latae sententiae Sedi Apostolicae reservatam incurrit; clericus praeterea alia poena, non exclusa dimissione e statu clericali, puniri potest.

**Textus Emendatus Propositus:**

> Can. 1382 - § 1. Qui species consecratas abicit aut in sacrilegum finem abducit vel retinet, in excommunicationem latae sententiae Sedi Apostolicae reservatam incurrit; clericus praeterea, pro delicti gravitate, alia poena, non exclusa dimissione e statu clericali, puniatur.

**Canonical Rationale:** In 2023, Art. 12 of Vocare Peccatores drafted CCEO c. 1442 §1 with a single mandatory governing verb ('excommunicatione maiore puniatur et, si clericus est, etiam aliis poenis non exclusa depositione'), whereas 2021 CIC c. 1382 §1 retained pre-2021 facultative 'puniri potest' for the secondary clerical sanction—contrasting both with 2023 CCEO c. 1442 §1 and with CIC c. 1382 §2 ('pro gravitate delicti puniatur'). Replacing 'puniri potest' with 'pro delicti gravitate ... puniatur' harmonizes clerical accountability for Eucharistic desecration across both Codes while leaving c. 1344 judicial moderation fully intact.

- **Lean 4 Witness Theorem(s):** `CanonLaw.NoveltyStressTests.st2_eucharistic_profanation_reversed_clerical_addon_split`, `CanonLaw.NoveltyStressTests.st2_penal_discretion_exact_counts_68_canons`
- **Lean 4 Patch / Invariant Theorem(s):** `CanonLaw.AmendmentDossierV2.proposal20_harmonizes_eucharistic_profanation_clerical_addon`, `CanonLaw.AmendmentDossierV2.proposal20_leaves_other_cic_canons_unchanged`
- **Zero-Regression Verification:** Preserves Apostolic-See-reserved latae sententiae excommunication (c. 1382 §1), judicial proportionality (c. 1344), and leaves all other 35 CIC Book VI Part II canons completely unchanged.

### AP-4.4 (Proposal #21) — `2021 CIC c. 1362 §1 n. 2° & 2023 CCEO c. 1152 §2 n. 2° (bridged to 2023 VELM Art. 6 f) & SST Art. 8 §2)`: Close 2023 VELM Art. 6 f) Lay-Moderator & Non-Cleric Minor-Abuse Pre-Majority Prescription Trap

- **Code:** `BOTH` | **Origin:** 2023 Permanent Vos Estis Lux Mundi Art. 6 f) (Mar 25, 2023) colliding with 2021 CIC c. 1362 §1 n. 2° & 2023 CCEO c. 1152 §2 n. 2°
- **Affected Reference:** `CIC c. 1362 §1 n. 2° & CCEO c. 1152 §2 n. 2° (× 2023 VELM Art. 6 f) & SST Art. 8 §2)`: `c. 1398 §2 / c. 1453 §7 minor abuse under 7-year delict-date prescription (plus SST Art. 8 §2 stale pointer 'can. 1152 § 3 CCEO')` -> `20-year prescription running from victim's 18th birthday for all minor-abuse actions under c. 1398 §2 / c. 1453 §7 including 2023 VELM Art. 6 f) lay moderators (and SST Art. 8 §2 updated to 'can. 1152 § 4 CCEO')`

**Textus Vigens (Official Latin):**

> CIC c. 1362 § 1 n. 2°: firmo praescripto n. 1, de actione ob delicta de quibus in cann. 1376, 1377, 1378, 1393, § 1, 1394, 1395, 1397, 1398, § 2, quae septennio praescribitur, vel de ea ob delicta de quibus in can. 1398, § 1, quae viginti annorum spatio praescribitur; [CCEO c. 1152 § 2 n. 2°: ... de actione ob delicta, de quibus in cann. 1449, 1450, 1451 et 1453 §§ 1-4 et 6-7, 1463, 1464, 1466, quae praescriptione exstinguitur septennio vel de ea ob delicta de quibus in can. 1453 § 5, quae viginti annorum spatio praescribitur;]

**Textus Emendatus Propositus:**

> CIC c. 1362 § 1 n. 2°: firmo praescripto n. 1, de actione ob delicta de quibus in cann. 1376, 1377, 1378, 1393, § 1, 1394, 1395, 1397 necnon in can. 1398, § 2 quoad delicta cum adultis, quae septennio praescribitur; de actione vero ob delicta de quibus in can. 1398, § 1 atque in can. 1398, § 2 cum minore commissa—inclusis Moderatoribus laicis de quibus in Litteris Apostolicis 'Vos estis lux mundi' art. 6, f)—quae viginti annorum spatio praescribitur, decurrente a die quo minor duodevicesimum aetatis annum explevit; [CCEO c. 1152 § 2 n. 2°: mutatis mutandis pro can. 1453, § 7 quoad delicta cum minore commissa, atque in Normis SST art. 8, § 2 pro 'can. 1152 § 3 CCEO' legatur 'can. 1152 § 4 CCEO'].

**Canonical Rationale:** On March 25, 2023, permanent Vos Estis Lux Mundi Art. 6 f) expanded Title II accountability to lay faithful serving as Moderators of international associations of the faithful recognized or erected by the Apostolic See. Yet because 2021 SST Art. 6 and Art. 8 §2 govern clerics exclusively, substantiated minor abuse by a VELM Art. 6 f) lay moderator (or non-clerical religious) falls into CIC c. 1398 §2 / CCEO c. 1453 §7 with a 7-year clock running from the date of the delict. Z3 optimization proves the exact boundary: for every victim aged 10 or younger (witness: age 10 -> expires at age 17 < 18), criminal action prescribes prior to legal majority. Amending CIC c. 1362 §1 n. 2° and CCEO c. 1152 §2 n. 2° directly (complementing AP-2.4 and updating SST Art. 8 §2's shifted 'can. 1152 § 3 CCEO' citation to '§ 4' post-Vocare Art. 23) guarantees every minor victim the same 20-year-from-age-18 window regardless of whether the institutional leader is ordained or lay.

- **Lean 4 Witness Theorem(s):** `CanonLaw.NoveltyStressTests.st1_witness_lay_moderator_pre_majority_prescription_trap`, `CanonLaw.NoveltyStressTests.st1_noncleric_seven_year_clock_expires_before_18`, `CanonLaw.VosEstisLuxMundi.velm_2023_lay_moderator_accountability_and_prescription_gap`, `CanonLaw.VosEstisLuxMundi.lay_moderator_minor_abuse_expires_before_adulthood_while_cleric_active`
- **Lean 4 Patch / Invariant Theorem(s):** `CanonLaw.AmendmentDossierV2.proposal21_repairs_lay_moderator_max_pre18_witness`, `CanonLaw.AmendmentDossierV2.proposal21_universal_no_pre_majority_expiry_and_zero_regression`
- **Zero-Regression Verification:** Preserves absolute sacramental seal inviolability (VELM Art. 3 §1 / CIC c. 983 §1 / CCEO c. 733 §1), preserves clerical-only dismissal boundaries, and leaves adult-delict prescription windows strictly invariant.

---

## Tier 5 (Proposals #22–#25) — Non-Penal Governance & Dispensation Harmonization (4 Proposals)

Verbatim legislative drafts resolving four verified non-penal cross-code and intra-code defects certified in CanonLaw.NonPenalBlindAudit: the eparchial-right monastery/order perpetual-vow casus perplexus deadlock (CCEO cc. 795, 797), the internal Latin Code friction between CIC cc. 1047 §3 and 1048 on occult attempted marriage, the occult ordination impediment reservation and exercise asymmetry (CCEO cc. 763, 767, preserving c. 767 §2 Patriarchal territorial power), and the orthogonal two-way diocesan/eparchial taxation validity flip (CIC c. 1263 & CCEO c. 1012 §1, preserving Divine Liturgy offering immunity and CCEO c. 934).

### AP-5.1 (Proposal #22) — `CCEO cc. 795 §§1–2, 797 §1`: Close Eparchial-Right Monastery and Order Perpetual-Vow Casus Perplexus Deadlock

- **Code:** `CCEO` | **Origin:** 1990 CCEO cc. 795 §1 n. 2°, 795 §2, 797 §1 vs. 1983 CIC cc. 1078 §§1–2, 1080 §1
- **Affected Reference:** `CCEO cc. 795 §1 n. 2°, 795 §2, 797 §1`: `nisi agitur de congregationibus iuris eparchialis (barring eparchial-right monasteries and orders across ordinary, Patriarchal, and casus perplexus channels)` -> `nisi agitur de institutis religiosis iuris eparchialis (unlocking ordinary local, Patriarchal, and casus perplexus dispensation while keeping pontifical-right vows reserved)`

**Textus Vigens (Official Latin):**

> Can. 795 - § 1. ... 2° voti publici perpetui castitatis in instituto religioso emissi, nisi agitur de congregationibus iuris eparchialis; ... § 2. Dispensatio ab his impedimentis reservatur Sedi Apostolicae; Patriarcha vero dispensare potest ab impedimentis coniugicidii et voti publici perpetui castitatis in congregationibus cuiusvis condicionis iuridicae emissi. [Can. 797 - § 1. ... potestatem dispensandi ab omnibus impedimentis, eis exceptis, de quibus in can. 795, § 1, nn. 1 et 2, habent Hierarcha loci et, dummodo casus sit occultus, omnes, de quibus in can. 796, § 2, servatis condicionibus ibidem praescriptis.]

**Textus Emendatus Propositus:**

> Can. 795 - § 1. ... 2° voti publici perpetui castitatis in instituto religioso emissi, nisi agitur de institutis religiosis iuris eparchialis; ... § 2. Dispensatio ab his impedimentis reservatur Sedi Apostolicae; Patriarcha vero dispensare potest ab impedimentis coniugicidii et voti publici perpetui castitatis in institutis religiosis iuris eparchialis necnon in congregationibus cuiusvis condicionis iuridicae emissi. [Can. 797 - § 1. ... potestatem dispensandi ab omnibus impedimentis, eis exceptis, de quibus in can. 795, § 1, nn. 1 et 2—salva exceptione ibidem statuta pro institutis religiosis iuris eparchialis—habent Hierarcha loci et, dummodo casus sit occultus, omnes, de quibus in can. 796, § 2, servatis condicionibus ibidem praescriptis.]

**Canonical Rationale:** Under CIC c. 1078 §2 n. 1° and c. 1080 §1, only a public perpetual vow of chastity professed in a religious institute of pontifical right is reserved to the Apostolic See; diocesan-right vows (whether monastic, order, or congregational) remain dispensable by the Local Ordinary both ordinarily and in casus perplexus. By contrast, CCEO c. 795 §1 n. 2° carved out exclusively 'congregationibus iuris eparchialis', while c. 795 §2 limited Patriarchal dispensation to congregations and c. 797 §1 excluded all c. 795 §1 nn. 1–2 vows. Consequently, a perpetual vow in an eparchial-right monastery or order is deadlocked into Apostolic-See-only reservation even when wedding preparations are complete and grave harm threatens. Replacing 'congregationibus iuris eparchialis' with 'institutis religiosis iuris eparchialis' eliminates DISP-05 across all three channels while leaving pontifical-right vows, Patriarchal congregation authority, and sacred-order / direct-line consanguinity bars untouched.

- **Lean 4 Witness Theorem(s):** `CanonLaw.NonPenalBlindAudit.disp05_eparchial_monastery_vow_casus_perplexus_deadlock`
- **Lean 4 Patch / Invariant Theorem(s):** `CanonLaw.AmendmentDossierV3.proposal22_repairs_eparchial_monastery_vow_deadlock`, `CanonLaw.AmendmentDossierV3.proposal22_universal_zero_regression_and_pontifical_reservation`
- **Zero-Regression Verification:** Strictly preserves Apostolic See reservation over pontifical-right monasteries/orders, preserves Patriarchal authority over patriarchal and pontifical congregations, and leaves sacred-order and consanguinity bars (CCEO cc. 795 §3, 796 §1) completely invariant.

### AP-5.2 (Proposal #23) — `CIC c. 1048 (aligned with CIC c. 1047 §§3–4)`: Eliminate Internal CIC cc. 1047 §3 / 1048 Drafting Contradiction on Occult Attempted Marriage

- **Code:** `CIC` | **Origin:** 1983 CIC codification redaction discrepancy between c. 1047 §3 and c. 1048
- **Affected Reference:** `CIC c. 1048 vs. CIC c. 1047 §§3–4`: `de irregularitatibus agatur de quibus in can. 1041, nn. 3 et 4, Paenitentiaria` -> `de irregularitate agatur de qua in can. 1041, n. 4, Paenitentiaria`

**Textus Vigens (Official Latin):**

> Can. 1048 — In casibus occultis urgentioribus, si adiri nequeat Ordinarius aut cum de irregularitatibus agatur de quibus in can. 1041, nn. 3 et 4, Paenitentiaria, et si periculum immineat gravis damni aut infamiae, potest qui irregularitate ab ordine exercendo impeditur eundem exercere, firmo tamen manente onere quam primum recurrendi ad Ordinarium aut Paenitentiariam, reticito nomine et per confessarium.

**Textus Emendatus Propositus:**

> Can. 1048 — In casibus occultis urgentioribus, si adiri nequeat Ordinarius aut cum de irregularitate agatur de qua in can. 1041, n. 4, Paenitentiaria, et si periculum immineat gravis damni aut infamiae, potest qui irregularitate ab ordine exercendo impeditur eundem exercere, firmo tamen manente onere quam primum recurrendi ad Ordinarium aut Paenitentiariam, reticito nomine et per confessarium.

**Canonical Rationale:** During the 1983 CIC drafting revisions, c. 1047 §3 restricted Apostolic See reservation of the exercise-of-orders irregularity for attempted marriage (c. 1041 n. 3°) to public cases only ('in casibus publicis tantum'), leaving occult n. 3° cases within the Ordinary's competence under c. 1047 §4 while keeping voluntary homicide and procured abortion (n. 4°) reserved even in occult cases. However, c. 1048 retained the earlier draft's 'nn. 3 et 4' pointer to the Apostolic Penitentiary, generating a direct intra-code routing contradiction (DISP-03). Narrowing the Penitentiary clause in c. 1048 to 'de irregularitate ... de qua in can. 1041, n. 4' brings c. 1048 into 100% alignment with c. 1047 §§3–4 across all six causes while preserving the urgent occult self-exercise safety rule and mandatory recourse obligation.

- **Lean 4 Witness Theorem(s):** `CanonLaw.NonPenalBlindAudit.disp03_cic1047_vs_1048_friction_and_confessor_split`
- **Lean 4 Patch / Invariant Theorem(s):** `CanonLaw.AmendmentDossierV3.proposal23_repairs_cic1047_vs_1048_occult_attempted_marriage_friction`, `CanonLaw.AmendmentDossierV3.proposal23_universal_penitentiary_alignment_and_zero_regression`
- **Zero-Regression Verification:** Strictly preserves Apostolic Penitentiary reservation over occult voluntary homicide and abortion (c. 1041 n. 4°), preserves urgent occult exercise protection against grave harm or infamy, and leaves c. 1049 homicide-omission invalidity rules untouched.

### AP-5.3 (Proposal #24) — `CCEO cc. 763 n. 2°, 767 §1 n. 2° (preserving c. 767 §2)`: Align Occult Apostasy/Heresy/Schism and Attempted-Marriage Ordination Impediments with CIC While Preserving CCEO c. 767 §2

- **Code:** `CCEO` | **Origin:** 1990 CCEO cc. 763 n. 2°, 767 §1 n. 2° vs. 1983 CIC cc. 1044 §1 n. 2°, 1047 §§2–4
- **Affected Reference:** `CCEO cc. 763 n. 2°, 767 §1 n. 2°`: `unqualified nn. 2 - 6 (c. 763) and nn. 2 - 4 (c. 767 §1) without 'si delictum est publicum' on nn. 2–3` -> `publicity qualification on n. 2° (c. 763) and nn. 2–3 (c. 767 §1), keeping n. 4° reserved even when occult and c. 767 §2 unchanged`

**Textus Vigens (Official Latin):**

> Can. 763 - Ab exercendis ordinibus sacris est impeditus: ... 2° qui delicta vel actus commisit, de quibus in can. 762, § 1, nn. 2 - 6; ... [Can. 767 - § 1. Episcopus eparchialis vel Hierarcha instituti vitae consecratae potest sibi subditos dispensare ab impedimentis suscipiendi vel exercendi ordines sacros sequentibus exceptis: 1° si factum, quo impedimentum innititur, ad forum iudiciale deductum est; 2° ab impedimentis, de quibus in can. 762, § 1, nn. 2 - 4.]

**Textus Emendatus Propositus:**

> Can. 763 - Ab exercendis ordinibus sacris est impeditus: ... 2° qui delictum commisit, de quo in can. 762, § 1, n. 2, si delictum est publicum, necnon qui delicta vel actus commisit, de quibus in can. 762, § 1, nn. 3 - 6; ... [Can. 767 - § 1. ... 2° ab impedimentis, de quibus in can. 762, § 1, nn. 2 et 3, si delictum est publicum, atque de quo in eodem canone, § 1, n. 4, etiam in casibus occultis. (§ 2 immutata manet.)]

**Canonical Rationale:** Under CIC c. 1044 §1 n. 2° and c. 1047 §§2–4, occult apostasy, heresy, or schism does not create an exercise irregularity, and both occult n. 2° and occult attempted marriage (n. 3°) are dispensable locally by the Ordinary. Because CCEO c. 763 n. 2° and c. 767 §1 n. 2° omitted the 'si delictum est publicum' qualification, Eastern clerics face an occult exercise impediment (DISP-02) and Eastern Eparchial Bishops outside patriarchal territory must escalate occult nn. 2–3 dispensations to the Apostolic See (DISP-01). Inserting the publicity threshold into cc. 763 n. 2° and 767 §1 n. 2° achieves universal 24/24 diaspora parity with CIC c. 1047 while leaving CCEO c. 767 §2 completely untouched, strictly preserving Patriarchal dispensation authority inside patriarchal territory over public nn. 2–3, voluntary homicide/abortion (public or occult), and judicial-forum cases.

- **Lean 4 Witness Theorem(s):** `CanonLaw.NonPenalBlindAudit.disp01_occult_ordination_reservation_flip`, `CanonLaw.NonPenalBlindAudit.disp02_occult_apostasy_exercise_asymmetry`
- **Lean 4 Patch / Invariant Theorem(s):** `CanonLaw.AmendmentDossierV3.proposal24_repairs_occult_ordination_reservation_and_exercise_asymmetry`, `CanonLaw.AmendmentDossierV3.proposal24_universal_diaspora_parity_and_patriarchal_preservation`
- **Zero-Regression Verification:** Strictly preserves CCEO c. 767 §2 Patriarchal territorial dispensation power (including over homicide/abortion and judicial-forum facts), preserves CCEO c. 767 §3 confessor urgent dispensation, and leaves CCEO c. 768 homicide-omission invalidity invariant.

### AP-5.4 (Proposal #25) — `CIC c. 1263 & CCEO c. 1012 §1`: Harmonize Orthogonal Two-Way Diocesan/Eparchial Taxation Validity Flip While Preserving Stipend Immunity and CCEO c. 934

- **Code:** `BOTH` | **Origin:** 1983 CIC c. 1263 (consultative dual councils) vs. 1990 CCEO c. 1012 §1 (binding finance consent, omitting presbyteral council)
- **Affected Reference:** `CIC c. 1263 & CCEO c. 1012 §1`: `CIC 'auditis' dual councils without Mass-stipend bar vs. CCEO 'de consensu' finance council alone without presbyteral council` -> `Binding finance-council consent ('de consensu consilii a rebus oeconomicis'), mandatory presbyteral-council hearing ('audito consilio presbyterali'), and categorical Mass / Divine Liturgy stipend immunity in BOTH Codes`

**Textus Vigens (Official Latin):**

> CIC c. 1263: Ius est Episcopo dioecesano, auditis consilio a rebus oeconomicis et consilio presbyterali, pro dioecesis necessitatibus, personis iuridicis publicis suo regimini subiectis moderatum tributum, earum redditibus proportionatum, imponendi; ... [CCEO c. 1012 § 1: Ius est Episcopo eparchiali, quatenus hoc necessarium est ad bonum eparchiae, de consensu consilii a rebus oeconomicis imponendi personis iuridicis sibi subditis tributa uniuscuiusque personae reditibus proportionata; nullum vero tributum imponi potest super oblationibus receptis occasione celebrationis Divinae Liturgiae.]

**Textus Emendatus Propositus:**

> CIC c. 1263: Ius est Episcopo dioecesano, de consensu consilii a rebus oeconomicis et audito consilio presbyterali, pro dioecesis necessitatibus, personis iuridicis publicis suo regimini subiectis moderatum tributum, earum redditibus proportionatum, imponendi; nullum vero tributum imponi potest super stipibus occasione celebrationis Missae oblatis; ... [CCEO c. 1012 § 1: Ius est Episcopo eparchiali, quatenus hoc necessarium est ad bonum eparchiae, de consensu consilii a rebus oeconomicis et audito consilio presbyterali, imponendi personis iuridicis sibi subditis tributa uniuscuiusque personae reditibus proportionata; nullum vero tributum imponi potest super oblationibus receptis occasione celebrationis Divinae Liturgiae.]

**Canonical Rationale:** Comparative SMT auditing of non-penal governance validity rules proves that CIC c. 1263 and CCEO c. 1012 §1 flip validity in BOTH directions (GOV-01): CIC requires only consultation ('auditis') of both the finance council and presbyteral council, whereas CCEO requires binding consent ('de consensu') of the finance council and protects Divine Liturgy offerings yet omits the presbyteral council entirely. Harmonizing both canons upward to adopt the strongest safeguard of each Code—binding finance-council consent, mandatory presbyteral-council consultation, and categorical immunity of Eucharistic offerings—eliminates both directions of the validity flip across all 16 Boolean states, leaves CCEO c. 1012 §2 (particular-law governance of physical-person taxation) intact, and preserves all Eastern synodal consultation protections of CCEO c. 934.

- **Lean 4 Witness Theorem(s):** `CanonLaw.NonPenalBlindAudit.gov01_taxation_orthogonal_two_way_validity_flip`
- **Lean 4 Patch / Invariant Theorem(s):** `CanonLaw.AmendmentDossierV3.proposal25_repairs_taxation_orthogonal_two_way_validity_flip`, `CanonLaw.AmendmentDossierV3.proposal25_universal_dual_code_taxation_parity_and_safeguards`
- **Zero-Regression Verification:** Strictly preserves CCEO c. 1012 §1 Divine Liturgy offering immunity (extended reciprocally to Latin Mass stipends), preserves CCEO c. 1012 §2 particular-law autonomy, and leaves CCEO c. 934 synodal consultation safeguards and all four non-penal safety floors (SAFE-01 through SAFE-04) intact.

---

## Tier 6 (Proposals #26–#28) — Consecrated Life & Processual Harmonization (3 Proposals)

Verbatim legislative drafts resolving three verified cross-code statutory asymmetries certified in CanonLaw.ConsecratedAndProcessualAudit: the 2023 Expedit ut iura temporary-vow dismissal recourse split (CCEO c. 552 §3, days 16..30), the appeal-prosecution withheld-copy tolling omission (CCEO c. 1315 §3 matching CIC c. 1634 §2), and the 2019 Communis Vita 12-month illegitimate-absence dismissal split (CCEO cc. 497 §§1, 3, 551, expressly excluding secular institutes and safeguarding Eastern monastic traditions and CCEO c. 547 §3).

### AP-6.1 (Proposal #26) — `CCEO c. 552 §3 (governing CCEO cc. 499, 562 §3)`: Close 2023 Expedit ut Iura Temporary-Vow Dismissal Recourse Split (15 Days -> 30 Days)

- **Code:** `CCEO` | **Origin:** Expedit ut iura (Apr 2, 2023) amending CIC c. 700 & CCEO c. 501 §2 while leaving CCEO c. 552 §3 unamended
- **Affected Reference:** `CCEO c. 552 §3 (incorporated by cc. 499, 562 §3)`: `silent on time limit (defaulting to CCEO c. 1001 §1's 15-day window instead of c. 501 §2's 30-day window)` -> `explicit 30-day suspensive recourse deadline ('intra triginta dies a recepta notificatione') with mandatory notice of recourse right, matching CIC c. 700 & CCEO c. 501 §2`

**Textus Vigens (Official Latin):**

> Can. 552 - § 3. Recursus contra decretum dimissionis effectum suspensivum habet. [cf. Can. 499: ... secundum can. 552, §§ 2 et 3 ...; Can. 562 - § 3: ... sodalis temporarie cooptatus vero dimittitur ad normam can. 552.]

**Textus Emendatus Propositus:**

> Can. 552 - § 3. Sodalis adversus decretum dimissionis intra triginta dies a recepta notificatione recursum cum effectu suspensivo interponere potest; decretum vero, ut valeat, ius recurrendi indicare debet. [Quae norma viget etiam pro cann. 499 et 562, § 3.]

**Canonical Rationale:** On April 2, 2023, the motu proprio Expedit ut iura extended dismissal recourse from 10 and 15 days to a uniform 30-day suspensive period in CIC c. 700 (applying to both temporarily and perpetually professed religious) and CCEO c. 501 §2 (incorporated into orders/congregations by c. 553 and societies by c. 562 §3 for perpetually professed members). However, temporarily professed Eastern religious remain governed by CCEO c. 552 §3 (incorporated by c. 499 for monasteries and c. 562 §3 for societies), which specifies no deadline and therefore defaults to the 15-day rule of CCEO c. 1001 §1. Z3 optimization isolates the exact divergence band: days 16..30. Codifying the 30-day suspensive recourse period and mandatory notice clause directly in CCEO c. 552 §3 achieves universal 30-day parity across both Codes while leaving CCEO c. 501 §2's perpetual-vow judicial trial right and c. 547 §3 mental-incapacity bar intact.

- **Lean 4 Witness Theorem(s):** `CanonLaw.ConsecratedAndProcessualAudit.consec02_witness_expedit_temp_vow_30d_vs_15d_split`, `CanonLaw.ConsecratedAndProcessualAudit.consec02_universal_temp_vow_divergence_band_16_to_30`
- **Lean 4 Patch / Invariant Theorem(s):** `CanonLaw.AmendmentDossierV4.proposal26_repairs_temp_vow_expedit_days_16_to_30`, `CanonLaw.AmendmentDossierV4.proposal26_universal_30d_recourse_parity_and_zero_regression`
- **Zero-Regression Verification:** Preserves 30-day perpetual-vow parity (CCEO c. 501 §2 / c. 553), preserves the Eastern perpetual-vow judicial penal trial option (c. 501 §2), and preserves temporary-vow mental-incapacity protection (c. 547 §3).

### AP-6.2 (Proposal #27) — `CCEO c. 1315 (adding § 3)`: Insert Express Withheld-Sentence-Copy Appeal Prosecution Tolling Clause Matching CIC c. 1634 §2

- **Code:** `CCEO` | **Origin:** 1990 CCEO c. 1315 omitting 1983 CIC c. 1634 §2 ('interim termini non decurrunt')
- **Affected Reference:** `CCEO c. 1315 vs. CIC c. 1634 §2`: `CCEO c. 1315 §§1–2 omits any statutory tolling clause when the lower tribunal withholds the sentence copy` -> `CCEO c. 1315 §3 ('Quod si pars exemplar impugnatae sententiae intra utile tempus a tribunali a quo obtinere nequeat, interim termini non decurrunt ...')`

**Textus Vigens (Official Latin):**

> Can. 1315 - § 1. Ad prosequendam appellationem requiritur et sufficit, ut pars ministerium iudicis superioris invocet ad impugnatae sententiae emendationem adiuncto exemplari huius sententiae et indicatis appellationis rationibus. § 2. Interea iudex, a quo sententia lata est, debet actorum exemplar fide facta a notario de eius authenticitate ad tribunal superius mittere; si acta scripta sunt lingua tribunali appellationis ignota, vertantur in aliam eidem tribunali cognitam cautelis adhibitis, ut de fideli versione constet.

**Textus Emendatus Propositus:**

> Can. 1315 - § 1. Ad prosequendam appellationem requiritur et sufficit, ut pars ministerium iudicis superioris invocet ad impugnatae sententiae emendationem adiuncto exemplari huius sententiae et indicatis appellationis rationibus. § 2. Interea iudex, a quo sententia lata est, debet actorum exemplar fide facta a notario de eius authenticitate ad tribunal superius mittere; si acta scripta sunt lingua tribunali appellationis ignota, vertantur in aliam eidem tribunali cognitam cautelis adhibitis, ut de fideli versione constet. § 3. Quod si pars exemplar impugnatae sententiae intra utile tempus a tribunali a quo obtinere nequeat, interim termini non decurrunt, et impedimentum significandum est iudici appellationis, qui iudicem a quo praecepto obstringat officio suo quam primum satisfaciendi.

**Canonical Rationale:** Automated 710-canon processual auditing isolated exact delta = 3 in tempus utile clauses across CIC Book VII (14 canons) and CCEO (11 canons): alongside the well-known administrative recourse differences (CIC cc. 1734, 1737 vs. CCEO cc. 999, 1001), CCEO c. 1315 omitted CIC c. 1634 §2's express statutory tolling rule when the tribunal a quo fails to deliver a copy of the impugned sentence within the 1-month prosecution window. Appending the exact CIC c. 1634 §2 safeguard as a new § 3 (leaving existing § 1 and § 2—including § 2's Eastern language-translation authenticity norm—unnumbered and untouched) eliminates day-31 forfeiture with zero pointer drift.

- **Lean 4 Witness Theorem(s):** `CanonLaw.ConsecratedAndProcessualAudit.proc03_witness_appeal_prosecution_tolling_omission_c1315`, `CanonLaw.ConsecratedAndProcessualAudit.proc03_universal_cic_c1634_2_tolls_when_copy_withheld`
- **Lean 4 Patch / Invariant Theorem(s):** `CanonLaw.AmendmentDossierV4.proposal27_repairs_appeal_prosecution_withheld_copy_tolling`, `CanonLaw.AmendmentDossierV4.proposal27_universal_prosecution_parity_and_zero_regression`
- **Zero-Regression Verification:** Strictly preserves the 1-month prosecution peremptory bar whenever the sentence copy is timely furnished, preserves existing c. 1315 §2 numbering and translation-authenticity rules, and leaves 15-useful-day appeal interposition (c. 1311 §1) untouched.

### AP-6.3 (Proposal #28) — `CCEO cc. 497 §§1, 3, 551`: Harmonize 2019 Communis Vita 12-Month Illegitimate-Absence Dismissal Ground Into CCEO While Safeguarding Secular Institutes and Eastern Monastic Traditions

- **Code:** `CCEO` | **Origin:** Communis Vita (Mar 19, 2019) amending CIC cc. 694 §1 n. 3° & 729 without a parallel CCEO amendment
- **Affected Reference:** `CCEO cc. 497 §§1, 3, 551 vs. CIC cc. 694 §1 n. 3°, 729`: `CCEO c. 497 §1 lists only nn. 1°–2° (omitting 12-month continuous illegitimate absence + irreperibility)` -> `CCEO c. 497 §1 n. 3° & §3 (with immediate-authority confirmation and express c. 568 secular-institute carve-out in c. 551)`

**Textus Vigens (Official Latin):**

> Can. 497 - § 1. Ipso iure dimissus a monasterio habendus est sodalis qui: 1° fidem catholicam publice abiecit; 2° matrimonium celebravit vel etiam civiliter tantum attentavit. § 2. His in casibus Superior monasterii sui iuris consulto suo consilio sine mora collectis probationibus declarationem facti emittat, ut iuridice constet de dimissione, atque quam primum de re auctoritatem, cui monasterium immediate subiectum est, certiorem faciat. [Can. 551 - Quae de dimissione vel de eiectione in cann. 497 et 498 praescribuntur, valent etiam de sodalibus ordinum vel congregationum; ...]

**Textus Emendatus Propositus:**

> Can. 497 - § 1. Ipso iure dimissus a monasterio habendus est sodalis qui: 1° fidem catholicam publice abiecit; 2° matrimonium celebravit vel etiam civiliter tantum attentavit; 3° a monasterio illegitime absens fuerit duodecim continuos menses, prae oculis habita eiusdem sodalis irreperibilitate. § 2. His in casibus Superior monasterii sui iuris consulto suo consilio sine mora collectis probationibus declarationem facti emittat, ut iuridice constet de dimissione, atque quam primum de re auctoritatem, cui monasterium immediate subiectum est, certiorem faciat. § 3. In casu de quo in § 1, n. 3, talis declaratio, ut iuridice constet, ab auctoritate, cui monasterium immediate subiectum est, confirmari debet, salvis praescriptis cann. 491, 493 et 547, § 3. [Can. 551 - Quae de dimissione vel de eiectione in cann. 497 et 498 praescribuntur, valent etiam de sodalibus ordinum vel congregationum, exclusis institutis saecularibus de quibus in can. 568; in casu can. 497, § 1, n. 3 declaratio confirmari debet ab auctoritate, cui ordo vel congregatio immediate subiectus est.]

**Canonical Rationale:** In 2019, the motu proprio Communis Vita resolved a major pastoral difficulty for Latin religious institutes by adding CIC c. 694 §1 n. 3° (12 continuous months of illegitimate absence with irreperibility, confirmed by the Holy See or Diocesan Bishop per §3) while expressly excluding secular institutes under c. 729. No parallel enactment was issued for CCEO cc. 497 §1 and 551, leaving Eastern monasteries and religious institutes unable to resolve prolonged untraceable absences without a full formal dismissal proceeding. Adopting n. 3° with confirmation by the immediate Eastern authority (Eparchial Bishop, Patriarch, or Apostolic See per cc. 435–438, 505), expressly excluding secular institutes (c. 568), and preserving cc. 491, 493, and 547 §3 achieves full dual-code parity while honoring Eastern hierarchical autonomy and monastic traditions.

- **Lean 4 Witness Theorem(s):** `CanonLaw.ConsecratedAndProcessualAudit.consec01_witness_communis_vita_12mo_split`, `CanonLaw.ConsecratedAndProcessualAudit.consec01_universal_communis_vita_non_secular_split`
- **Lean 4 Patch / Invariant Theorem(s):** `CanonLaw.AmendmentDossierV4.proposal28_repairs_communis_vita_12mo_absence_split`, `CanonLaw.AmendmentDossierV4.proposal28_universal_communis_vita_parity_and_safeguards`
- **Zero-Regression Verification:** Strictly excludes secular institutes (CCEO c. 568, matching CIC c. 729), preserves immediate Eastern authority confirmation (Eparchial Bishop / Patriarch / Apostolic See), preserves Eastern monastic traditions (CCEO cc. 491, 493), and preserves mental-incapacity protection (CCEO c. 547 §3).

---

## Tier 7 (Proposals #29–#30) — Sacraments & Temporal Goods Final Harmonization (2 Proposals)

Verbatim legislative drafts resolving two final verified defects certified in CanonLaw.FinalBooksBlindAudit: the post-2022 Competentias quasdam decernere Art. 9 religious-superior Mass-reduction split (2022 CIC c. 1308 §§1, 4 aligned with 2022 CCEO c. 1052 §§1, 5, adding omni subdelegatione exclusa) and the CCEO c. 721 §1 explicit 'valide' omission on general absolution (aligned with CIC c. 962 §1 while strictly preserving all quarantined Eastern sacramental traditions in SAC-04 and SAFE-SAC-01/02 / SAFE-TEMP-01/02).

### AP-7.1 (Proposal #29) — `2022 CIC c. 1308 §§1, 4 (aligned with 2022 CCEO c. 1052 §§1, 5)`: Harmonize Post-2022 Competentias Art. 9 Clerical Religious Superior Mass-Reduction Competence With Anti-Subdelegation Guard

- **Code:** `CIC` | **Origin:** Competentias quasdam decernere Art. 9 (Feb 11, 2022) revising CIC c. 1308 §§1, 4 vs. CCEO c. 1052 §§1, 5
- **Affected Reference:** `2022 CIC c. 1308 §§1, 4 vs. 2022 CCEO c. 1052 §§1, 5`: `supremo Moderatori instituti vitae consecratae vel societatis vitae apostolicae clericalium (barring provincial Major Superiors)` -> `Superiori maiori instituti vitae consecratae vel societatis vitae apostolicae clericalium, omni subdelegatione exclusa (matching 2022 CCEO c. 1052 §§1, 5)`

**Textus Vigens (Official Latin):**

> Can. 1308 — § 1. Reductio onerum Missarum, ex iusta tantum et necessaria causa facienda, reservatur Episcopo dioecesano et supremo Moderatori instituti vitae consecratae vel societatis vitae apostolicae clericalium. ... § 4. Iisdem facultatibus, de quibus in §§ 2 et 3, gaudet supremus Moderator instituti vitae consecratae vel societatis vitae apostolicae clericalium.

**Textus Emendatus Propositus:**

> Can. 1308 — § 1. Reductio onerum Missarum, ex iusta tantum et necessaria causa facienda, reservatur Episcopo dioecesano et Superiori maiori instituti vitae consecratae vel societatis vitae apostolicae clericalium, omni subdelegatione exclusa. ... § 4. Iisdem facultatibus, de quibus in §§ 2 et 3, gaudet Superior maior instituti vitae consecratae vel societatis vitae apostolicae clericalium, omni subdelegatione exclusa.

**Canonical Rationale:** Article 9 of the 2022 motu proprio Competentias quasdam decernere decentralized the reduction of Mass and Divine Liturgy obligations from the Apostolic See to local bishops and religious superiors across both Codes. Yet the twin promulgated texts diverged on superior rank (TEMP-02): 2022 CIC c. 1308 §§1, 4 empowered strictly the 'supremus Moderator' (excluding provincial Major Superiors of large international clerical institutes), whereas 2022 CCEO c. 1052 §1 empowered any 'Superior Maior' paired with c. 1052 §5's explicit anti-subdelegation guard ('omni subdelegatione exclusa'). Harmonizing CIC c. 1308 §§1, 4 to 'Superiori maiori ..., omni subdelegatione exclusa' removes the post-2022 decentralization asymmetry while preserving Diocesan Bishop authority, the mandatory 'ex iusta tantum et necessaria causa' requirement, local-superior exclusion, and the imprescriptibility of Mass obligations (CIC c. 199 n. 5° / CCEO c. 1542 n. 5°).

- **Lean 4 Witness Theorem(s):** `CanonLaw.FinalBooksBlindAudit.temp02_competentias_2022_mass_reduction_superior_split`
- **Lean 4 Patch / Invariant Theorem(s):** `CanonLaw.AmendmentDossierV5.proposal29_repairs_competentias_2022_superior_split`, `CanonLaw.AmendmentDossierV5.proposal29_universal_mass_reduction_parity_and_safeguards`
- **Zero-Regression Verification:** Strictly preserves Diocesan/Eparchial Bishop reduction authority, preserves local-superior exclusion and mandatory 'ex iusta tantum et necessaria causa', adopts CCEO c. 1052 §5's anti-subdelegation guard, and leaves SAFE-TEMP-01/02 completely invariant.

### AP-7.2 (Proposal #30) — `CCEO c. 721 §1 (aligned with CIC c. 962 §1 & CCEO c. 1495)`: Insert Express Validity Term ('valide') in CCEO c. 721 §1 General Absolution Prerequisite Matching CIC c. 962 §1

- **Code:** `CCEO` | **Origin:** 1990 CCEO c. 721 §1 ('frui possit') vs. 1983 CIC c. 962 §1 ('valide fruatur')
- **Affected Reference:** `CCEO c. 721 §1 vs. CIC c. 962 §1`: `absolutione una simul pluribus data frui possit (omitting express 'valide' required by CCEO c. 1495)` -> `absolutione una simul pluribus data valide frui possit (matching CIC c. 962 §1 'valide fruatur')`

**Textus Vigens (Official Latin):**

> Can. 721 - § 1. Ut christifidelis sacramentali absolutione una simul pluribus data frui possit, requiritur non solum, ut sit rite dispositus, sed etiam ut simul sibi proponat singillatim debito tempore confiteri peccata gravia, quae in praesens ita confiteri non potest.

**Textus Emendatus Propositus:**

> Can. 721 - § 1. Ut christifidelis sacramentali absolutione una simul pluribus data valide frui possit, requiritur non solum, ut sit rite dispositus, sed etiam ut simul sibi proponat singillatim debito tempore confiteri peccata gravia, quae in praesens ita confiteri non potest.

**Canonical Rationale:** Both Codes teach identically that valid reception of general sacramental absolution requires both proper disposition and the resolution to confess grave sins individually in due time. Yet while CIC c. 962 §1 expresses that condition with the explicit c. 10 invalidating adverb ('valide fruatur'), CCEO c. 721 §1 wrote only 'frui possit', omitting the express validity marker required by CCEO c. 1495 (SAC-02). Inserting the single word 'valide' ('valide frui possit') restores exact statutory validity parity with CIC c. 962 §1 without touching any authentic Eastern sacramental tradition (SAC-04: priest-only ordinary Baptism c. 677 §1, Eastern presbyteral Chrismation cc. 694–696, ordinary priestly blessing of the Oil of the Sick c. 741, reserved sins cc. 727–729, and personal-law Eucharistic fast c. 713 §2).

- **Lean 4 Witness Theorem(s):** `CanonLaw.FinalBooksBlindAudit.sac02_penance_general_absolution_and_worldwide_liceity_split`
- **Lean 4 Patch / Invariant Theorem(s):** `CanonLaw.AmendmentDossierV5.proposal30_repairs_general_absolution_valide_omission`, `CanonLaw.AmendmentDossierV5.proposal30_universal_general_absolution_parity_and_eastern_preservation`
- **Zero-Regression Verification:** Strictly preserves all quarantined Eastern sacramental traditions (SAC-04: CCEO cc. 677 §1, 694–696, 713 §2, 727–729, 738, 741), all 12 preserved Eastern traditions (0 overlap), and universal Penance/Anointing/Orders validity floors (SAFE-SAC-01/02).

---

## Part IV — `vatican.va` Official Latin Web Edition Synchronization Checklist (39 Unique Canons)

> **Editorial Notice:** STRICTLY NON-LEGISLATIVE WEB-PUBLISHING MAINTENANCE: All 39 unique canons below are already validly promulgated and in force in the Acta Apostolicae Sedis (1998 Ad Tuendam Fidem Art. 3; 2015 Mitis et Misericors Iesus; 2022 Competentias quasdam decernere). Only the HTML Latin text files published on vatican.va have not yet been synchronized with the promulgated motu proprio texts. The 8 Consecrated Life canons (WL-06..WL-08, WL-12..WL-16) and 5 Teaching/Temporal Goods canons (WL-09..WL-11, WL-17..WL-18) are strictly deduplicated within the 39-canon total, alongside newly detected WL-19 (CCEO c. 598 §2, 1998 Ad Tuendam Fidem Art. 3).

Verified against live `vatican.va` Latin code files (`CanonLaw.FullCorpusAudit.vatican_web_edition_lag_exact_counts` + `CanonLaw.FinalBooksBlindAudit.web_edition_currency_new_1998_lag_and_deduplicated_2022_lags`): **10 CIC canons** + **29 CCEO canons** = **39 unique canons** across **19 checkpoints** (strictly deduplicated: `WL-06..WL-08, WL-12..WL-16` re-confirmed by `CanonLaw.ConsecratedAndProcessualAudit.consec05_competentias_2022_eight_consecrated_web_lags`; `WL-09..WL-11, WL-17..WL-18` re-confirmed and `WL-19` [`CCEO c. 598 §2`, 1998 *Ad Tuendam Fidem* Art. 3] newly folded from `CanonLaw.FinalBooksBlindAudit`).

| ID | Code | Promulgated Enactment | Year | Canon Scope | Canons | Observed Live `vatican.va` Lag |
| :--- | :--- | :--- | ---: | :--- | ---: | :--- |
| `WL-01` | `CCEO` | Mitis et Misericors Iesus | 2015 | `CCEO cc. 1357-1377` | 21 | cceo_part3_la.html still displays original 1990 pre-2015 text for all 21 canons! |
| `WL-02` | `CIC` | Competentias quasdam decernere (Art. 1) | 2022 | `c. 237 §2` | 1 | still displays approbatio instead of confirmatio |
| `WL-03` | `CIC` | Competentias quasdam decernere (Art. 2) | 2022 | `c. 242 §1` | 1 | still displays approbanda instead of confirmanda |
| `WL-04` | `CIC` | Competentias quasdam decernere (Art. 3) | 2022 | `c. 265` | 1 | still omits public clerical association with incardination faculty |
| `WL-05` | `CIC` | Competentias quasdam decernere (Art. 4) | 2022 | `c. 604 §3` | 1 | still omits newly added § 3 on associations of consecrated virgins |
| `WL-06` | `CIC` | Competentias quasdam decernere (Art. 5) | 2022 | `c. 686 §1` | 1 | still displays triennium instead of quinquennium (3 yr -> 5 yr) *(re-confirmed in Consecrated Life audit)* |
| `WL-07` | `CIC` | Competentias quasdam decernere (Art. 6) | 2022 | `c. 688 §2` | 1 | still retains diocesan-bishop confirmation requirement for temporary-vow departure *(re-confirmed in Consecrated Life audit)* |
| `WL-08` | `CIC` | Competentias quasdam decernere (Art. 7) | 2022 | `c. 699 §2` | 1 | still assigns autonomous-monastery dismissal to Episcopum dioecesanum *(re-confirmed in Consecrated Life audit)* |
| `WL-09` | `CIC` | Competentias quasdam decernere (Art. 8) | 2022 | `c. 775 §2` | 1 | still displays approbatione instead of confirmatione *(re-confirmed in Final Books audit)* |
| `WL-10` | `CIC` | Competentias quasdam decernere (Art. 9) | 2022 | `c. 1308 §1` | 1 | still reserves Mass-obligation reduction to Apostolic See instead of Diocesan Bishop *(re-confirmed in Final Books audit)* |
| `WL-11` | `CIC` | Competentias quasdam decernere (Art. 10) | 2022 | `c. 1310 §1` | 1 | still requires express founder grant for Ordinary modification of pious wills *(re-confirmed in Final Books audit)* |
| `WL-12` | `CCEO` | Competentias quasdam decernere (Art. 5) | 2022 | `CCEO c. 489 §2` | 1 | still displays triennium instead of quinquennium *(re-confirmed in Consecrated Life audit)* |
| `WL-13` | `CCEO` | Competentias quasdam decernere (Art. 6) | 2022 | `CCEO c. 496` | 1 | still retains abrogated § 2 *(re-confirmed in Consecrated Life audit)* |
| `WL-14` | `CCEO` | Competentias quasdam decernere (Art. 7) | 2022 | `CCEO c. 499` | 1 | still requires eparchial-bishop confirmation of temporary-vow dismissal *(re-confirmed in Consecrated Life audit)* |
| `WL-15` | `CCEO` | Competentias quasdam decernere (Art. 6) | 2022 | `CCEO c. 546 §2` | 1 | still requires eparchial-bishop confirmation for temporary-vow departure *(re-confirmed in Consecrated Life audit)* |
| `WL-16` | `CCEO` | Competentias quasdam decernere (Art. 7) | 2022 | `CCEO c. 552 §1` | 1 | still displays pre-2022 c. 552 §1 wording *(re-confirmed in Consecrated Life audit)* |
| `WL-17` | `CCEO` | Competentias quasdam decernere (Art. 9) | 2022 | `CCEO c. 1052 §1` | 1 | still reserves Divine Liturgy reduction to Apostolic See *(re-confirmed in Final Books audit)* |
| `WL-18` | `CCEO` | Competentias quasdam decernere (Art. 10) | 2022 | `CCEO c. 1054 §1` | 1 | still requires express founder grant for Hierarch modification of pious wills *(re-confirmed in Final Books audit)* |
| `WL-19` | `CCEO` | Ad Tuendam Fidem (Art. 3) | 1998 | `CCEO c. 598 §2` | 1 | cceo_part2_la.html completely omits CCEO c. 598 §2 ('Firmiter etiam amplectenda ac retinenda sunt...') added by 1998 Ad Tuendam Fidem Art. 3 (missing since May 1998 while CIC c. 750 §2 and CCEO c. 1436 §2 were updated) *(newly detected in Final Books audit)* |

---

## Section V — Explicit Non-Amendment Ledger: Preserved Intentional Eastern Canonical Traditions

Consistent with Vatican II's *Orientalium Ecclesiarum* and the stated principles of the 1990 CCEO and 2023 *Vocare Peccatores*, the following twelve distinctive Eastern Catholic institutions are **intentionally excluded** from legislative harmonization. `CanonLaw.AmendmentDossier`, `CanonLaw.AmendmentDossierV2`, `CanonLaw.AmendmentDossierV3`, `CanonLaw.AmendmentDossierV4`, and `CanonLaw.AmendmentDossierV5` prove mechanically that zero proposals across all seven tiers (Proposals `#1–#30`) modify any canon below.

| ID | CCEO Canon(s) | Preserved Eastern Institution | Verified Lean Reference |
| :--- | :--- | :--- | :--- |
| `ET-01` | `CCEO c. 1408` | Absence of Latae Sententiae Penalties (Ferendae Sententiae Only) | `CanonLaw.VocarePeccatoresAudit.z3_replay_diff3_zero_latae_sententiae` |
| `ET-02` | `CCEO cc. 1431, 1434` | Minor vs. Major Excommunication Architecture (Without Latin Interdict) | `CanonLaw.VocarePeccatoresAudit.z3_replay_diff4_minor_excomm_vs_interdict` |
| `ET-03` | `CCEO c. 1423 §1` | Three-Tier Patriarchal / Major Archiepiscopal Synodal Reservation | `CanonLaw.VocarePeccatoresAudit.z3_replay_diff4_patriarchal_synod_reservation` |
| `ET-04` | `CCEO cc. 1402 §3, 1409 §2` | Stricter Judicial-Trial Preference & Extrajudicial Decree Penalty Ceiling | `CanonLaw.VocarePeccatoresAudit.z3_replay_diff3_extrajudicial_decree_ceiling` |
| `ET-05` | `CCEO c. 1403 §§1–2` | Hierarch Pre-Trial Abstention Upon Spontaneous External Confession | `CanonLaw.VocarePeccatoresAudit.z3_replay_diff3_pre_trial_spontaneous_abstention` |
| `ET-06` | `CCEO c. 1410` | Deposed Married Cleric Family Social Security & Healthcare Guarantee | `CanonLaw.VocarePeccatoresAudit.z3_replay_diff5_married_cleric_family_protection` |
| `ET-07` | `CCEO c. 1415` | Prudential Judicial Abstention on Mitigating Circumstances | `CanonLaw.VocarePeccatoresAudit.z3_replay_diff2_mitigation_abstention` |
| `ET-08` | `CCEO Title XXVII (No CIC c. 1399 Equivalent)` | Strict Penal Legality (Nulla Poena Sine Lege) Without General Penal Clause | `CanonLaw.VocarePeccatoresAudit.z3_replay_diff5_strict_legality_no_c1399` |
| `ET-09` | `CCEO c. 710` | Infant Admission to the Divine Eucharist Immediately After Baptism & Chrismation | `CanonLaw.EasternCodeCore.cceo_infant_eucharist_no_age_prerequisite` |
| `ET-10` | `CCEO c. 1063` | Patriarchal Ordinary Tribunal Third-Instance Judicial Autonomy | `CanonLaw.EasternCodeCore.third_instance_inside_patriarchal_territory_universal` |
| `ET-11` | `CCEO c. 1036 §3` | Patriarchal Double-Maximum-Sum Temporal Goods Alienation Competence | `CanonLaw.EasternCodeCore.patriarchal_autonomous_band_universal_exact` |
| `ET-12` | `CCEO cc. 809 §1, 811 §1, 826` | Eastern-Specific Matrimonial Impediments & Unconditional Consent Discipline | `CanonLaw.CrossCodeHunter.huntLiveCrossCodeConflicts_exact_count` |
