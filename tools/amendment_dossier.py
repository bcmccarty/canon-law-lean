#!/opt/homebrew/bin/python3
"""
Unified Single-Source Deterministic Generator for the Machine-Readable JCD Canonist
Amendment Proposal Dossier (30 Legislative Proposals Across 7 Tiers).

Emits bit-for-bit reproducible outputs (zero timestamps, fixed canonical ordering):
  1. dossier/amendment_proposals.json  (schema_version 1.5.0, 30 proposals, 39 web lags)
  2. dossier/AMENDMENT_PROPOSALS.md    (full 30-proposal Latin/English dossier)

This generator verifies—and NEVER overwrites—the five Lean 4 certificate modules
(`CanonLaw/AmendmentDossier.lean`, `CanonLaw/AmendmentDossierV2.lean`,
`CanonLaw/AmendmentDossierV3.lean`, `CanonLaw/AmendmentDossierV4.lean`, and
`CanonLaw/AmendmentDossierV5.lean`). Before writing any artifact, it cross-checks
100% of cited Lean witness, patch, and safety-floor theorems against the actual
Lean modules in `CanonLaw/` and reads the live deduplicated `vatican.va` edition-lag
ledger (39 unique canons across 19 checkpoints) directly from
`tools/crossref_audit_report.json` and `tools/sacraments_teaching_temporal_report.json`.
"""

import hashlib
import json
import os
import re
from typing import Any, Dict, List


REPO_ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DOSSIER_DIR = os.path.join(REPO_ROOT, "dossier")
CANONLAW_DIR = os.path.join(REPO_ROOT, "CanonLaw")
TOOLS_DIR = os.path.join(REPO_ROOT, "tools")


# =============================================================================
# LEGISLATIVE AMENDMENT PROPOSALS (30 PROPOSALS ACROSS 7 TIERS)
# Every Textus Vigens verified verbatim against official Vatican Latin texts.
# =============================================================================

PROPOSALS: List[Dict[str, Any]] = [
    # -------------------------------------------------------------------------
    # TIER 1: MECHANICAL CROSS-REFERENCE RESTORATION (8 CONFIRMED 2015 DRIFTS)
    # -------------------------------------------------------------------------
    {
        "id": "AP-1.1",
        "tier": "tier1_mechanical_crossref",
        "tier_label": "Part I — Mechanical Cross-Reference Restoration",
        "code": "CIC",
        "canon_ref": "CIC c. 1425 §1, 1° b)",
        "primary_canon_num": 1425,
        "secondary_canon_nums": [],
        "title": "Restore Documentary-Process Pointer in Collegiate Tribunal Reservation",
        "defect_kind": "unpatched_2015_mitis_iudex_crossref_drift",
        "origin_reform": "Mitis Iudex Dominus Iesus (Aug 15, 2015; effective Dec 8, 2015)",
        "affected_crossrefs": [
            {
                "source": "CIC c. 1425 §1, 1° b)",
                "stale_target": "cann. 1686 et 1688",
                "restored_target": "cann. 1688 et 1690",
                "broken_structural_item": False,
                "drift_effect": "c. 1686 now governs the 15-day processus brevior proof-collection session rather than the first-instance documentary process (now c. 1688); second-instance documentary review moved from c. 1688 to c. 1690.",
            }
        ],
        "textus_vigens": (
            "Can. 1425 — § 1. Reprobata contraria consuetudine, tribunali collegiali trium "
            "iudicum reservantur: 1° causae contentiosae: a) de vinculo sacrae ordinationis; "
            "b) de vinculo matrimonii, firmis praescriptis cann. 1686 et 1688;"
        ),
        "textus_emendatus": (
            "Can. 1425 — § 1. Reprobata contraria consuetudine, tribunali collegiali trium "
            "iudicum reservantur: 1° causae contentiosae: a) de vinculo sacrae ordinationis; "
            "b) de vinculo matrimonii, firmis praescriptis cann. 1688 et 1690;"
        ),
        "jcd_rationale": (
            "In 1983, cc. 1686 and 1688 were the single-judge first- and second-instance canons "
            "of the documentary marriage nullity process, carving an exception out of the "
            "three-judge collegiate tribunal rule of c. 1425 §1, 1° b). Mitis Iudex renumbered "
            "the documentary process to cc. 1688–1690 (and placed the processus brevior proof "
            "session in c. 1686) without updating c. 1425. Updating 'cann. 1686 et 1688' to "
            "'cann. 1688 et 1690' restores exact statutory alignment; the Dicastery for Legislative "
            "Texts may optionally consider an accompanying reference to c. 1683 (processus brevior "
            "coram Episcopo) and c. 1673 §4."
        ),
        "witness_theorems": [
            {"module": "CanonLaw.FullCorpusAudit", "name": "cic_2015_mitis_iudex_exact_five_drifted_canons"},
            {"module": "CanonLaw.FullCorpusAudit", "name": "confirmed_unpatched_drifts_exact_count"},
        ],
        "patch_theorems": [
            {"module": "CanonLaw.FullCorpusAudit", "name": "all_confirmed_unpatched_drifts_are_from_2015_marriage_reforms"},
        ],
        "zero_regression_note": "Purely technical re-indexing of stale procedural pointers; alters zero substantive tribunal competencies established by Mitis Iudex.",
    },
    {
        "id": "AP-1.2",
        "tier": "tier1_mechanical_crossref",
        "tier_label": "Part I — Mechanical Cross-Reference Restoration",
        "code": "CIC",
        "canon_ref": "CIC c. 1639 §1",
        "primary_canon_num": 1639,
        "secondary_canon_nums": [],
        "title": "Restore New-Ground-on-Appeal Exception Pointer",
        "defect_kind": "unpatched_2015_mitis_iudex_crossref_drift",
        "origin_reform": "Mitis Iudex Dominus Iesus (Aug 15, 2015; effective Dec 8, 2015)",
        "affected_crossrefs": [
            {
                "source": "CIC c. 1639 §1",
                "stale_target": "can. 1683",
                "restored_target": "can. 1680, § 4",
                "broken_structural_item": False,
                "drift_effect": "c. 1683 now states the Diocesan Bishop's competence to judge the processus brevior rather than the appellate tribunal's power to admit a new caput nullitatis as at first instance (now c. 1680 §4).",
            }
        ],
        "textus_vigens": (
            "Can. 1639 — § 1. Salvo praescripto can. 1683, in gradu appellationis non potest "
            "admitti nova petendi causa, ne per modum quidem utilis cumulationis; ideoque litis "
            "contestatio in eo tantum versari potest, ut prior sententia vel confirmetur vel "
            "reformetur sive ex toto sive ex parte."
        ),
        "textus_emendatus": (
            "Can. 1639 — § 1. Salvo praescripto can. 1680, § 4, in gradu appellationis non potest "
            "admitti nova petendi causa, ne per modum quidem utilis cumulationis; ideoque litis "
            "contestatio in eo tantum versari potest, ut prior sententia vel confirmetur vel "
            "reformetur sive ex toto sive ex parte."
        ),
        "jcd_rationale": (
            "Pre-2015 c. 1683 authorized an appellate tribunal in marriage nullity cases to admit "
            "a new ground of nullity tamquam in prima instantia. Mitis Iudex moved that exact "
            "provision verbatim into c. 1680 §4 while repurposing c. 1683 for processus brevior "
            "competence, leaving c. 1639 §1 pointing to an unrelated canon."
        ),
        "witness_theorems": [
            {"module": "CanonLaw.FullCorpusAudit", "name": "cic_2015_mitis_iudex_exact_five_drifted_canons"},
            {"module": "CanonLaw.FullCorpusAudit", "name": "confirmed_unpatched_drifts_exact_count"},
        ],
        "patch_theorems": [
            {"module": "CanonLaw.FullCorpusAudit", "name": "all_2015_marriage_reform_incoming_pointers_drifted"},
        ],
        "zero_regression_note": "Restores the exact statutory referent of the appellate nova petendi causa exception without modifying ordinary appellate practice.",
    },
    {
        "id": "AP-1.3",
        "tier": "tier1_mechanical_crossref",
        "tier_label": "Part I — Mechanical Cross-Reference Restoration",
        "code": "CIC",
        "canon_ref": "CIC c. 1693 §2",
        "primary_canon_num": 1693,
        "secondary_canon_nums": [],
        "title": "Restore Second-Instance Separation-of-Spouses Appeal Pointer",
        "defect_kind": "unpatched_2015_mitis_iudex_crossref_drift",
        "origin_reform": "Mitis Iudex Dominus Iesus (Aug 15, 2015; effective Dec 8, 2015)",
        "affected_crossrefs": [
            {
                "source": "CIC c. 1693 §2",
                "stale_target": "can. 1682, § 2",
                "restored_target": "can. 1680, § 2",
                "broken_structural_item": False,
                "drift_effect": "c. 1682 §2 now directs the Judicial Vicar to notify the parish of baptism and marriage to record an executed nullity sentence, rather than setting the appellate ratification/ordinary-exam procedure (now c. 1680 §2).",
            }
        ],
        "textus_vigens": (
            "Can. 1693 — § 2. Si processus contentiosus ordinarius adhibitus sit et appellatio "
            "proponatur, tribunal secundi gradus ad normam can. 1682, § 2 procedat, servatis "
            "servandis."
        ),
        "textus_emendatus": (
            "Can. 1693 — § 2. Si processus contentiosus ordinarius adhibitus sit et appellatio "
            "proponatur, tribunal secundi gradus ad normam can. 1680, § 2 procedat, servatis "
            "servandis."
        ),
        "jcd_rationale": (
            "In cases of separation of spouses tried by the ordinary contentious process, c. 1693 "
            "§2 formerly cross-referenced pre-2015 c. 1682 §2 (appellate decree confirmation vs. "
            "admission to ordinary examination). Mitis Iudex replaced c. 1682 §2 with parochial "
            "register notification and moved the second-instance appellate procedure to c. 1680 §2."
        ),
        "witness_theorems": [
            {"module": "CanonLaw.FullCorpusAudit", "name": "cic_2015_mitis_iudex_exact_five_drifted_canons"},
            {"module": "CanonLaw.FullCorpusAudit", "name": "confirmed_unpatched_drifts_exact_count"},
        ],
        "patch_theorems": [
            {"module": "CanonLaw.FullCorpusAudit", "name": "all_2015_marriage_reform_incoming_pointers_drifted"},
        ],
        "zero_regression_note": "Re-links second-instance spousal separation appeals to the actual post-2015 appellate tribunal norm (c. 1680 §2).",
    },
    {
        "id": "AP-1.4",
        "tier": "tier1_mechanical_crossref",
        "tier_label": "Part I — Mechanical Cross-Reference Restoration",
        "code": "CIC",
        "canon_ref": "CIC c. 1694",
        "primary_canon_num": 1694,
        "secondary_canon_nums": [],
        "title": "Restore Territorial Competence Pointer for Separation of Spouses",
        "defect_kind": "unpatched_2015_mitis_iudex_crossref_drift",
        "origin_reform": "Mitis Iudex Dominus Iesus (Aug 15, 2015; effective Dec 8, 2015)",
        "affected_crossrefs": [
            {
                "source": "CIC c. 1694",
                "stale_target": "can. 1673",
                "restored_target": "can. 1672",
                "broken_structural_item": False,
                "drift_effect": "c. 1673 now governs the Diocesan Bishop as judge and tribunal constitution; territorial forum titles shifted one canon backward to c. 1672.",
            }
        ],
        "textus_vigens": (
            "Can. 1694 — Quod attinet ad tribunalis competentiam, serventur praescripta can. 1673."
        ),
        "textus_emendatus": (
            "Can. 1694 — Quod attinet ad tribunalis competentiam, serventur praescripta can. 1672."
        ),
        "jcd_rationale": (
            "Pre-2015 c. 1673 enumerated the titles of territorial competence in matrimonial "
            "causes; Mitis Iudex consolidated those titles into c. 1672 (1° place of celebration, "
            "2° domicile/quasi-domicile of either or both parties, 3° place where most proofs "
            "are collected) and reassigned c. 1673 to tribunal constitution. Updating c. 1694 "
            "from 'can. 1673' to 'can. 1672' restores the intended forum-of-competence pointer."
        ),
        "witness_theorems": [
            {"module": "CanonLaw.FullCorpusAudit", "name": "cic_2015_mitis_iudex_exact_five_drifted_canons"},
            {"module": "CanonLaw.FullCorpusAudit", "name": "confirmed_unpatched_drifts_exact_count"},
        ],
        "patch_theorems": [
            {"module": "CanonLaw.FullCorpusAudit", "name": "all_2015_marriage_reform_incoming_pointers_drifted"},
        ],
        "zero_regression_note": "Restores territorial competence rules for spousal separation causes without altering any nullity forum title.",
    },
    {
        "id": "AP-1.5",
        "tier": "tier1_mechanical_crossref",
        "tier_label": "Part I — Mechanical Cross-Reference Restoration",
        "code": "CIC",
        "canon_ref": "CIC c. 1700 §1",
        "primary_canon_num": 1700,
        "secondary_canon_nums": [],
        "title": "Restore Super Rato Suspension Pointer in Non-Consummated Marriage Instruction",
        "defect_kind": "unpatched_2015_mitis_iudex_crossref_drift",
        "origin_reform": "Mitis Iudex Dominus Iesus (Aug 15, 2015; effective Dec 8, 2015)",
        "affected_crossrefs": [
            {
                "source": "CIC c. 1700 §1",
                "stale_target": "can. 1681",
                "restored_target": "can. 1678, § 4",
                "broken_structural_item": False,
                "drift_effect": "c. 1681 now governs nova causae propositio at third instance, whereas suspension of a nullity trial to instruct a super rato dispensation moved to c. 1678 §4.",
            }
        ],
        "textus_vigens": (
            "Can. 1700 — § 1. Firmo praescripto can. 1681, horum processuum instructionem "
            "committat Episcopus, stabiliter vel in singulis casibus, tribunali suae vel alienae "
            "dioecesis aut idoneo sacerdoti."
        ),
        "textus_emendatus": (
            "Can. 1700 — § 1. Firmo praescripto can. 1678, § 4, horum processuum instructionem "
            "committat Episcopus, stabiliter vel in singulis casibus, tribunali suae vel alienae "
            "dioecesis aut idoneo sacerdoti."
        ),
        "jcd_rationale": (
            "Pre-2015 c. 1681 permitted a tribunal discovering a very probable doubt of "
            "non-consummation during a nullity trial to suspend the nullity cause and complete "
            "instruction for a papal dispensation super rato. Mitis Iudex relocated that norm "
            "to c. 1678 §4 while reusing c. 1681 for nova causae propositio."
        ),
        "witness_theorems": [
            {"module": "CanonLaw.FullCorpusAudit", "name": "cic_2015_mitis_iudex_exact_five_drifted_canons"},
            {"module": "CanonLaw.FullCorpusAudit", "name": "confirmed_unpatched_drifts_exact_count"},
        ],
        "patch_theorems": [
            {"module": "CanonLaw.FullCorpusAudit", "name": "all_2015_marriage_reform_incoming_pointers_drifted"},
        ],
        "zero_regression_note": "Restores the exact cross-reference linking super rato instruction to suspended nullity proceedings.",
    },
    {
        "id": "AP-1.6",
        "tier": "tier1_mechanical_crossref",
        "tier_label": "Part I — Mechanical Cross-Reference Restoration",
        "code": "CCEO",
        "canon_ref": "CCEO c. 1084 §1, 2°",
        "primary_canon_num": 1084,
        "secondary_canon_nums": [],
        "title": "Restore Eastern Documentary-Process Pointer in Collegiate Tribunal Reservation",
        "defect_kind": "unpatched_2015_mitis_et_misericors_crossref_drift",
        "origin_reform": "Mitis et Misericors Iesus (Aug 15, 2015; effective Dec 8, 2015)",
        "affected_crossrefs": [
            {
                "source": "CCEO c. 1084 §1, 2°",
                "stale_target": "cann. 1372 - 1374",
                "restored_target": "cann. 1374 - 1376",
                "broken_structural_item": False,
                "drift_effect": "CCEO cc. 1372–1373 now govern the processus brevior proof session and Eparchial Bishop sentence; the documentary process shifted to cc. 1374–1376.",
            }
        ],
        "textus_vigens": (
            "Can. 1084 - § 1. Tribunali collegiali trium iudicum reservantur: 1° causae de "
            "vinculo sacrae ordinationis; 2° causae de vinculo matrimonii firmis cann. 1372 - 1374;"
        ),
        "textus_emendatus": (
            "Can. 1084 - § 1. Tribunali collegiali trium iudicum reservantur: 1° causae de "
            "vinculo sacrae ordinationis; 2° causae de vinculo matrimonii firmis cann. 1374 - 1376;"
        ),
        "jcd_rationale": (
            "Mirroring CIC c. 1425 §1, 1° b), CCEO c. 1084 §1, 2° preserved the 1990 pointer "
            "to the documentary marriage process ('cann. 1372 - 1374'). Mitis et Misericors Iesus "
            "shifted the documentary process to cc. 1374–1376 while assigning cc. 1372–1373 to "
            "the processus brevior. Updating to 'cann. 1374 - 1376' restores statutory coherence "
            "(with optional reference to c. 1369 for the processus brevior coram Episcopo)."
        ),
        "witness_theorems": [
            {"module": "CanonLaw.FullCorpusAudit", "name": "cceo_2015_mmi_exact_three_drifted_canons"},
            {"module": "CanonLaw.FullCorpusAudit", "name": "confirmed_unpatched_drifts_exact_count"},
        ],
        "patch_theorems": [
            {"module": "CanonLaw.FullCorpusAudit", "name": "all_confirmed_unpatched_drifts_are_from_2015_marriage_reforms"},
        ],
        "zero_regression_note": "Purely mechanical Eastern cross-reference repair; preserves all Eastern patriarchal and eparchial tribunal structures.",
    },
    {
        "id": "AP-1.7",
        "tier": "tier1_mechanical_crossref",
        "tier_label": "Part I — Mechanical Cross-Reference Restoration",
        "code": "CCEO",
        "canon_ref": "CCEO c. 1320 §1",
        "primary_canon_num": 1320,
        "secondary_canon_nums": [],
        "title": "Restore Eastern New-Ground-on-Appeal Exception Pointer",
        "defect_kind": "unpatched_2015_mitis_et_misericors_crossref_drift",
        "origin_reform": "Mitis et Misericors Iesus (Aug 15, 2015; effective Dec 8, 2015)",
        "affected_crossrefs": [
            {
                "source": "CCEO c. 1320 §1",
                "stale_target": "can. 1369",
                "restored_target": "can. 1366, § 4",
                "broken_structural_item": False,
                "drift_effect": "CCEO c. 1369 now defines Eparchial Bishop competence for the processus brevior rather than admitting a new nullity ground on appeal (now c. 1366 §4).",
            }
        ],
        "textus_vigens": (
            "Can. 1320 - § 1. Salvo can. 1369 in gradu appellationis non potest admitti nova "
            "petendi causa, ne per modum quidem utilis cumulationis; ideoque litis contestatio "
            "in eo tantum versari potest, ut prior sententia vel confirmetur vel reformetur "
            "sive ex toto sive ex parte."
        ),
        "textus_emendatus": (
            "Can. 1320 - § 1. Salvo can. 1366, § 4 in gradu appellationis non potest admitti nova "
            "petendi causa, ne per modum quidem utilis cumulationis; ideoque litis contestatio "
            "in eo tantum versari potest, ut prior sententia vel confirmetur vel reformetur "
            "sive ex toto sive ex parte."
        ),
        "jcd_rationale": (
            "Exact Eastern counterpart of CIC c. 1639 §1 (AP-1.2). Pre-2015 CCEO c. 1369 "
            "governed admission of a new nullity ground at appeal; Mitis et Misericors Iesus "
            "moved that norm to c. 1366 §4 and repurposed c. 1369 for the processus brevior."
        ),
        "witness_theorems": [
            {"module": "CanonLaw.FullCorpusAudit", "name": "cceo_2015_mmi_exact_three_drifted_canons"},
            {"module": "CanonLaw.FullCorpusAudit", "name": "confirmed_unpatched_drifts_exact_count"},
        ],
        "patch_theorems": [
            {"module": "CanonLaw.FullCorpusAudit", "name": "all_2015_marriage_reform_incoming_pointers_drifted"},
        ],
        "zero_regression_note": "Restores the exact appellate exception pointer in CCEO Title XXV without altering Eastern appellate competence.",
    },
    {
        "id": "AP-1.8",
        "tier": "tier1_mechanical_crossref",
        "tier_label": "Part I — Mechanical Cross-Reference Restoration",
        "code": "CCEO",
        "canon_ref": "CCEO c. 1380",
        "primary_canon_num": 1380,
        "secondary_canon_nums": [],
        "title": "Repair Sole Broken Structural Item Pointer in Both Codes (CCEO c. 1380 -> can. 1359, nn. 2 et 3)",
        "defect_kind": "broken_structural_item_pointer_2015_mmi",
        "origin_reform": "Mitis et Misericors Iesus (Aug 15, 2015; effective Dec 8, 2015)",
        "affected_crossrefs": [
            {
                "source": "CCEO c. 1380",
                "stale_target": "can. 1359, nn. 2 et 3",
                "restored_target": "can. 1358",
                "broken_structural_item": True,
                "drift_effect": "Post-2015 CCEO c. 1359 governs tribunal constitution in §§ 1–5 and contains ZERO numbered items (nn.), making 'can. 1359, nn. 2 et 3' a syntactically dangling pointer; territorial competence moved to c. 1358.",
            }
        ],
        "textus_vigens": (
            "Can. 1380 - Quod attinet ad tribunalis competentiam, servetur can. 1359, nn. 2 et 3."
        ),
        "textus_emendatus": (
            "Can. 1380 - Quod attinet ad tribunalis competentiam, servetur can. 1358."
        ),
        "jcd_rationale": (
            "Across all 3,298 canons of CIC and CCEO audited by our full-corpus graph scanner, "
            "CCEO c. 1380 is the SOLE canon containing a literally nonexistent structural item "
            "target: pre-2015 c. 1359 listed four numbered titles of territorial competence "
            "(nn. 1°–4°), whereas Mitis et Misericors Iesus moved territorial competence into "
            "c. 1358 (nn. 1°–3°, paralleling CIC c. 1672) and replaced c. 1359 with five "
            "unnumbered-item paragraphs (§§ 1–5) on tribunal constitution. Pointing c. 1380 to "
            "'can. 1358' repairs the dangling reference and matches CIC c. 1694 (AP-1.4)."
        ),
        "witness_theorems": [
            {"module": "CanonLaw.FullCorpusAudit", "name": "cceo_1380_sole_broken_structural_item_pointer"},
            {"module": "CanonLaw.FullCorpusAudit", "name": "cceo_2015_mmi_exact_three_drifted_canons"},
            {"module": "CanonLaw.FullCorpusAudit", "name": "detector_a_structural_target_audit"},
        ],
        "patch_theorems": [
            {"module": "CanonLaw.FullCorpusAudit", "name": "all_confirmed_unpatched_drifts_are_from_2015_marriage_reforms"},
        ],
        "zero_regression_note": "Eliminates the only syntactically dangling canon-item citation in the entire 3,298-canon universal Catholic corpus.",
    },
    # -------------------------------------------------------------------------
    # TIER 2: POST-2023 VOCARE PECCATORES TECHNICAL HARMONIZATION DRAFTS (5)
    # -------------------------------------------------------------------------
    {
        "id": "AP-2.1",
        "tier": "tier2_vocare_harmonization",
        "tier_label": "Part II — Post-2023 Vocare Peccatores Technical Harmonization Drafts",
        "code": "CCEO",
        "canon_ref": "CCEO c. 1453 §5 n. 3°",
        "primary_canon_num": 1453,
        "secondary_canon_nums": [],
        "title": "Align Vulnerable-Adult Cognitive Threshold in Pornographic-Images Delict with CIC c. 1398 §1 n. 3°",
        "defect_kind": "post_2023_vocare_peccatores_textual_gap",
        "origin_reform": "Vocare Peccatores Art. 16 (Mar 20, 2023; effective Jun 29, 2023)",
        "affected_crossrefs": [
            {
                "source": "CCEO c. 1453 §5 n. 3°",
                "stale_target": "personarum quae habitualiter usum rationis carent",
                "restored_target": "personarum quae habitualiter usum imperfectum rationis habent vel quibus ius parem tutelam agnoscit",
                "broken_structural_item": False,
                "drift_effect": "Unlike nn. 1°–2°, n. 3° contains no 'vel cui ius parem tutelam agnoscit' clause, and CCEO omits any general penal clause (CIC c. 1399), leaving pornographic images of adults with habitual imperfect (non-absent) use of reason outside literal CCEO c. 1453 §5 n. 3°.",
            }
        ],
        "textus_vigens": (
            "Can. 1453 - § 5. ... 3º qui contra bonos mores sibi comparat, detinet, exhibet vel "
            "divulgat, quovis modo et quolibet instrumento, imagines pornographicas minorum vel "
            "personarum quae habitualiter usum rationis carent."
        ),
        "textus_emendatus": (
            "Can. 1453 - § 5. ... 3º qui contra bonos mores sibi comparat, detinet, exhibet vel "
            "divulgat, quovis modo et quolibet instrumento, imagines pornographicas minorum vel "
            "personarum quae habitualiter usum imperfectum rationis habent vel quibus ius parem "
            "tutelam agnoscit."
        ),
        "jcd_rationale": (
            "2021 CIC c. 1398 §1 nn. 1°–3° adopted the broadened safeguarding threshold "
            "'habitualiter usum imperfectum rationis habet/habent' (matching 2021 SST Art. 6), "
            "extending protection to adults with moderate cognitive impairment. Art. 16 of Vocare "
            "Peccatores reverted to the narrower total-incapacity formula 'habitualiter usu "
            "rationis caret / usum rationis carent'. In nn. 1°–2° the catch-all 'vel cui ius "
            "parem tutelam agnoscit' mitigates the discrepancy, but n. 3° omits that clause "
            "entirely—and because CCEO deliberately preserves strict penal legality (no CIC c. 1399 "
            "general clause), an Eastern tribunal faces a literal statutory gap. Harmonizing n. 3° "
            "(and conformably nn. 1°–2°) closes the safeguarding gap while fully preserving "
            "Eastern ferendae sententiae procedure."
        ),
        "witness_theorems": [
            {"module": "CanonLaw.VocarePeccatoresAudit", "name": "z3_replay_diff5_csam_imperfect_reason_gap"},
            {"module": "CanonLaw.VocarePeccatoresAudit", "name": "harmonized_delict_scope_divergence_iff"},
        ],
        "patch_theorems": [
            {"module": "CanonLaw.VocarePeccatoresAudit", "name": "harmonized_delict_scope_counts"},
        ],
        "zero_regression_note": "Strictly expands vulnerable-adult safeguarding to match 2021 CIC c. 1398 §1 n. 3° and SST Art. 6 without altering Eastern ferendae sententiae mode or c. 1408.",
    },
    {
        "id": "AP-2.2",
        "tier": "tier2_vocare_harmonization",
        "tier_label": "Part II — Post-2023 Vocare Peccatores Technical Harmonization Drafts",
        "code": "CCEO",
        "canon_ref": "CCEO c. 1413 §§1–2",
        "primary_canon_num": 1413,
        "secondary_canon_nums": [],
        "title": "Align Penal Exemption Minimum Age (14 -> 16) with CIC c. 1323 n. 1°",
        "defect_kind": "unamended_cceo_penal_age_exemption_gap",
        "origin_reform": "Vocare Peccatores (Mar 20, 2023 — omitted c. 1413 from its 23 amended canons)",
        "affected_crossrefs": [
            {
                "source": "CCEO c. 1413 §§1–2",
                "stale_target": "decimum quartum aetatis annum (age 14)",
                "restored_target": "sextum decimum aetatis annum (age 16)",
                "broken_structural_item": False,
                "drift_effect": "Z3 exhaustively proves over all ages that 14- and 15-year-old Catholics are 100% exempt from all penalties in CIC (c. 1323 n. 1°) yet canonically punishable in post-2023 CCEO (c. 1413 §§1–2).",
            }
        ],
        "textus_vigens": (
            "Can. 1413 - § 1. Nulli poenae est obnoxius, qui decimum quartum aetatis annum non "
            "explevit. § 2. Qui vero intra decimum quartum et duodevicesimum aetatis annum "
            "delictum commisit, puniri potest tantummodo poenis, quae privationem alicuius boni "
            "non includunt, nisi Episcopus eparchialis vel iudex in casibus specialibus aliter "
            "melius consuli posse censet eiusdem emendationi."
        ),
        "textus_emendatus": (
            "Can. 1413 - § 1. Nulli poenae est obnoxius, qui sextum decimum aetatis annum non "
            "explevit. § 2. Qui vero intra sextum decimum et duodevicesimum aetatis annum "
            "delictum commisit, puniri potest tantummodo poenis, quae privationem alicuius boni "
            "non includunt, nisi Episcopus eparchialis vel iudex in casibus specialibus aliter "
            "melius consuli posse censet eiusdem emendationi."
        ),
        "jcd_rationale": (
            "Vocare Peccatores amended 22 canons of Title XXVII and c. 1152, leaving c. 1413 "
            "unamended. As a result, a 14- or 15-year-old Eastern Catholic remains canonically "
            "punishable while a Latin Catholic of the exact same age committing the identical "
            "external violation is completely exempt under CIC c. 1323 n. 1°. Raising the lower "
            "threshold in c. 1413 §§1–2 from 14 to 16 eliminates this arbitrary rite-based disparity "
            "in juvenile penal liability while retaining Eastern pastoral discretion in §2 for "
            "16- and 17-year-olds."
        ),
        "witness_theorems": [
            {"module": "CanonLaw.VocarePeccatoresAudit", "name": "cceo_1413_not_amended"},
            {"module": "CanonLaw.VocarePeccatoresAudit", "name": "z3_replay_diff2_age_exemption_14_15"},
            {"module": "CanonLaw.VocarePeccatoresAudit", "name": "age_exemption_gap_iff_14_or_15"},
        ],
        "patch_theorems": [
            {"module": "CanonLaw.LacunaHunter", "name": "patch3_clears_age_asymmetries_zero_regressions"},
        ],
        "zero_regression_note": "Harmonizes minimum age of penal responsibility without touching any sacramental age norm (e.g., CCEO c. 710 infant Communion) or Eastern c. 1413 §2 reformative penalties for ages 16–17.",
    },
    {
        "id": "AP-2.3",
        "tier": "tier2_vocare_harmonization",
        "tier_label": "Part II — Post-2023 Vocare Peccatores Technical Harmonization Drafts",
        "code": "CIC",
        "canon_ref": "CIC c. 1362 §1 n. 2° (and c. 1398 §2)",
        "primary_canon_num": 1362,
        "secondary_canon_nums": [1383, 1393, 1398],
        "title": "Resolve the Three [36, 84)-Month Prescription Omissions Relative to 2023 CCEO c. 1152 §2",
        "defect_kind": "post_2023_prescription_list_asymmetry",
        "origin_reform": "Pascite Gregem Dei (2021) vs. Vocare Peccatores Art. 23 (2023)",
        "affected_crossrefs": [
            {
                "source": "CIC c. 1362 §1 n. 2°",
                "stale_target": "cann. 1376, 1377, 1378, 1393, § 1, 1394, 1395, 1397, 1398, § 2",
                "restored_target": "cann. 1376, 1377, 1378, 1383, 1393, 1394, 1395, 1397, 1398, § 2 (with c. 1398 §2 also referencing c. 1395 §2)",
                "broken_structural_item": False,
                "drift_effect": "In CIC 2021, c. 1393 §2 (other economic delicts), c. 1383 (Mass-stipend trafficking), and lay public adult sexual delicts (omitted from c. 1398 §2) prescribe in 36 months, whereas their exact 2023 CCEO counterparts (cc. 1466 §2, 1449 §1 n. 3°, 1453 §7) prescribe in 84 months.",
            }
        ],
        "textus_vigens": (
            "Can. 1362 - § 1. ... 1º de delictis Congregationi pro Doctrina Fidei reservatis, "
            "quae normis specialibus subiciuntur; 2º firmo praescripto n. 1, de actione ob delicta "
            "de quibus in cann. 1376, 1377, 1378, 1393, § 1, 1394, 1395, 1397, 1398, § 2, quae "
            "septennio praescribitur, vel de ea ob delicta de quibus in can. 1398, § 1, quae "
            "viginti annorum spatio praescribitur;"
        ),
        "textus_emendatus": (
            "Can. 1362 - § 1. ... 1º de delictis Dicasterio pro Doctrina Fidei reservatis, "
            "quae normis specialibus subiciuntur; 2º firmo praescripto n. 1, de actione ob delicta "
            "de quibus in cann. 1376, 1377, 1378, 1383, 1393, 1394, 1395, 1397, 1398, § 2, quae "
            "septennio praescribitur, vel de ea ob delicta de quibus in can. 1398, § 1, quae "
            "viginti annorum spatio praescribitur; [atque in can. 1398, § 2 pro 'in can. 1395, § 3' "
            "legatur 'in can. 1395, §§ 2-3']."
        ),
        "jcd_rationale": (
            "Exhaustive Z3 differential auditing across 18 delict classes proves that 2021 CIC "
            "c. 1362 §1 n. 2° and 2023 CCEO c. 1152 §2 n. 2° diverge on exactly three delicts "
            "across the entire 36-to-83-month window: (1) CIC restricted '1393, § 1' while CCEO "
            "cited all of '1466' (including newly added §2 economic delicts); (2) CCEO Art. 15 "
            "folded stipend trafficking into c. 1449 §1 n. 3° (7 yr) while CIC left Mass-stipend "
            "trafficking in c. 1383 (3 yr); and (3) CCEO c. 1453 §7 covered '§§ 3-5' (including "
            "public sexual delicts by lay office-holders, 7 yr) while CIC c. 1398 §2 omitted "
            "c. 1395 §2. Updating CIC c. 1362 §1 n. 2° (and conformably n. 1° 'Dicasterio' per "
            "Praedicate Evangelium, plus c. 1398 §2) achieves exact 7-year parity across both codes."
        ),
        "witness_theorems": [
            {"module": "CanonLaw.VocarePeccatoresAudit", "name": "prescription_divergence_exact_characterization"},
            {"module": "CanonLaw.VocarePeccatoresAudit", "name": "z3_replay_diff1_economic_delict_1393s2_vs_1466s2"},
            {"module": "CanonLaw.VocarePeccatoresAudit", "name": "z3_replay_diff1_stipend_profit_1383_vs_1449s1n3"},
            {"module": "CanonLaw.VocarePeccatoresAudit", "name": "z3_replay_diff1_lay_public_sexual_1398s2_vs_1453s7"},
            {"module": "CanonLaw.VocarePeccatoresAudit", "name": "prescription_asymmetry_universal_window"},
        ],
        "patch_theorems": [
            {"module": "CanonLaw.VocarePeccatoresAudit", "name": "prescription_divergent_delict_count"},
        ],
        "zero_regression_note": "Brings CIC into parity with the newer 2023 CCEO financial and safeguarding prescription windows without reducing any existing term.",
    },
    {
        "id": "AP-2.4",
        "tier": "tier2_vocare_harmonization",
        "tier_label": "Part II — Post-2023 Vocare Peccatores Technical Harmonization Drafts",
        "code": "BOTH",
        "canon_ref": "CIC c. 1362 §§1–2 (c. 1398 §2) & CCEO c. 1152 §§2, 4 (c. 1453 §7)",
        "primary_canon_num": 1398,
        "secondary_canon_nums": [1362, 1152, 1453],
        "title": "Align Lay/Religious Minor-Abuse Prescription to 20 Years Running From Victim Age 18",
        "defect_kind": "shared_post_2023_pre_adulthood_prescription_expiry",
        "origin_reform": "Shared structural gap in Pascite Gregem Dei (2021) & Vocare Peccatores (2023)",
        "affected_crossrefs": [
            {
                "source": "CIC c. 1362 §§1–2 & CCEO c. 1152 §§2, 4",
                "stale_target": "7-year prescription from date of delict for c. 1398 §2 / c. 1453 §7 minor abuse",
                "restored_target": "20-year prescription running from victim's 18th birthday for all minor-abuse delicts regardless of offender's clerical or lay/religious office-holder status",
                "broken_structural_item": False,
                "drift_effect": "Because SST Art. 6 & Art. 8 §2 apply only to clerics, a child aged <= 10 abused by a lay ecclesiastical office-holder or non-clerical religious sees the penal action prescribe before reaching age 18 in BOTH codes (e.g., age 8 -> expires at age 15).",
            }
        ],
        "textus_vigens": (
            "CIC c. 1362 § 2: Praescriptio, nisi aliud in lege statuatur, decurrit ex die quo "
            "delictum patratum est, vel, si delictum sit permanens vel habituale, ex die quo "
            "cessavit. [CCEO c. 1152 § 4: Nisi aliud iure cautum sit, praescriptio decurrit ex "
            "die, quo delictum patratum est, vel, si delictum est permanens vel habituale, ex "
            "die, quo cessavit.]"
        ),
        "textus_emendatus": (
            "CIC c. 1362 § 2 (addatur in fine) / CCEO c. 1152 § 4 (addatur in fine): In delictis "
            "contra sextum Decalogi praeceptum [castitatem] cum minore commissis, de quibus in "
            "can. 1398, §§ 1-2 [CCEO can. 1453, §§ 5 et 7], actio criminalis [poenalis] viginti "
            "annorum spatio praescribitur, quae praescriptio decurrit ex die, quo minor decimum "
            "octavum aetatis annum explevit."
        ),
        "jcd_rationale": (
            "While cleric-on-minor abuse benefits from a 20-year prescription running from the "
            "victim's 18th birthday under SST Art. 8 §2 (and 20-year statutory period in CIC "
            "c. 1362 §1 n. 2° / CCEO c. 1152 §2 n. 2°), non-clerical religious and lay "
            "ecclesiastical office-holders (CIC c. 1398 §2; CCEO c. 1453 §7) fall outside SST "
            "Art. 6 and receive only 7 years running from the date of the delict. Our Lean proof "
            "demonstrates universally that for every victim aged 10 or younger, the canonical "
            "action expires before legal adulthood in both codes. Extending the 20-year age-18 "
            "clock to both paragraphs closes this grave safeguarding asymmetry."
        ),
        "witness_theorems": [
            {"module": "CanonLaw.VocarePeccatoresAudit", "name": "z3_replay_diff1_shared_lay_minor_abuse_pre_adulthood_expiry"},
            {"module": "CanonLaw.VocarePeccatoresAudit", "name": "lay_minor_abuse_expires_before_adulthood_for_young_victims"},
        ],
        "patch_theorems": [
            {"module": "CanonLaw.AmendmentDossier", "name": "ap24_twenty_year_from_age18_eliminates_pre_adulthood_expiry"},
        ],
        "zero_regression_note": "Strictly harmonizes minor-victim protection across clerical and lay/religious ecclesiastical office-holders without weakening SST Art. 8 §2.",
    },
    {
        "id": "AP-2.5",
        "tier": "tier2_vocare_harmonization",
        "tier_label": "Part II — Post-2023 Vocare Peccatores Technical Harmonization Drafts",
        "code": "BOTH",
        "canon_ref": "CIC c. 1362 §3 & CCEO c. 1152 §3",
        "primary_canon_num": 1362,
        "secondary_canon_nums": [1152],
        "title": "Toll Active Penal Litigation Until Definitive Sentence While Retaining 3-Year Inactivity Limit",
        "defect_kind": "shared_post_2023_mid_trial_prescription_expiry_trap",
        "origin_reform": "Introduced in Pascite Gregem Dei (2021) and copied verbatim into Vocare Peccatores Art. 23 (2023)",
        "affected_crossrefs": [
            {
                "source": "CIC c. 1362 §3 & CCEO c. 1152 §3",
                "stale_target": "suspenditur per tres annos, quo termino elapso ... rursus currit tempus",
                "restored_target": "suspenditur donec sententia definitiva vel decretum extra iudicium feratur, nisi processus per tres annos continuos sine actu processuali intermissus sit",
                "broken_structural_item": False,
                "drift_effect": "Even when a penal action is timely cited and actively prosecuted without delay, a complex trial exceeding 36 months automatically restarts the clock and extinguishes the criminal action mid-trial (e.g., 3-yr delict cited at month 30 collapses at month 42 of a 48-month trial).",
            }
        ],
        "textus_vigens": (
            "CIC c. 1362 § 3 [CCEO c. 1152 § 3]: Reo ad normam can. 1723 [1474] citato vel modo "
            "praeviso in can. 1507, § 3 [1190 § 3], certiore facto de exhibitione accusationis "
            "libelli iuxta can. 1721, § 1 [1472 § 1], praescriptio actionis criminalis [poenalis] "
            "suspenditur per tres annos, quo termino elapso vel interrupta suspensione, cessationis "
            "processus poenalis causa, rursus currit tempus, quod adiungitur ad illud iam "
            "decursum pro praescriptione."
        ),
        "textus_emendatus": (
            "CIC c. 1362 § 3 [CCEO c. 1152 § 3]: Reo ad normam can. 1723 [1474] citato vel modo "
            "praeviso in can. 1507, § 3 [1190 § 3], certiore facto de exhibitione accusationis "
            "libelli iuxta can. 1721, § 1 [1472 § 1], praescriptio actionis criminalis [poenalis] "
            "suspenditur donec sententia definitiva vel decretum extra iudicium feratur; si tamen "
            "processus poenalis per tres annos continuos sine ullo actu processuali intermissus "
            "sit vel cessaverit, rursus currit tempus, quod adiungitur ad illud iam decursum pro "
            "praescriptione."
        ),
        "jcd_rationale": (
            "Both 2021 CIC c. 1362 §3 and 2023 CCEO c. 1152 §3 cap prescription suspension at a "
            "fixed 3-year ceiling regardless of whether the tribunal is actively trying the cause "
            "or a defendant is filing dilatory appeals. Z3 Optimize proves the minimum mid-trial "
            "collapse duration is 4 years (for a 3-year delict cited in year 2.5 or 3). Replacing "
            "the rigid 3-year trial cap with full active-litigation tolling—while preserving a "
            "3-year continuous-inactivity trigger against abandoned or moribund dockets—is proved "
            "in Lean to eliminate 100% of active mid-trial collapses while still prescribing "
            "untimely filings and genuinely abandoned proceedings."
        ),
        "witness_theorems": [
            {"module": "CanonLaw.AmendmentAuditor", "name": "live_2026_mid_trial_expiry_traps_discovered"},
            {"module": "CanonLaw.AmendmentAuditor", "name": "concrete_mid_trial_expiry_witnesses"},
            {"module": "CanonLaw.SMTCertificates", "name": "q3_min_mid_trial_collapse_duration_is_four"},
            {"module": "CanonLaw.VocarePeccatoresAudit", "name": "z3_replay_diff1_shared_mid_trial_expiry"},
        ],
        "patch_theorems": [
            {"module": "CanonLaw.AmendmentAuditor", "name": "patch_eliminates_all_active_trial_expiry_traps"},
            {"module": "CanonLaw.AmendmentAuditor", "name": "untimely_filing_still_prescribed_under_patch"},
            {"module": "CanonLaw.AmendmentAuditor", "name": "abandoned_tribunal_inactivity_still_prescribes_under_patch"},
            {"module": "CanonLaw.SMTCertificates", "name": "q3_active_tolling_patch_eliminates_all_mid_trial_expiry"},
            {"module": "CanonLaw.VocarePeccatoresAudit", "name": "full_active_trial_suspension_eliminates_mid_trial_expiry"},
        ],
        "zero_regression_note": "Kernel-verified zero regressions: untimely pre-citation filings and 3-year abandoned dockets still extinguish identically.",
    },
    # -------------------------------------------------------------------------
    # TIER 3: DUAL-CODE STRUCTURAL & LACUNA PROPOSALS (4 PROPOSALS)
    # -------------------------------------------------------------------------
    {
        "id": "AP-3.1",
        "tier": "tier3_dual_code_structural",
        "tier_label": "Part III — Dual-Code Structural & Lacuna Proposals",
        "code": "CIC",
        "canon_ref": "CIC c. 1089",
        "primary_canon_num": 1089,
        "secondary_canon_nums": [806],
        "title": "Symmetrize Abduction Diriment Impediment Gender Scope (Matching CCEO c. 806)",
        "defect_kind": "inter_code_matrimonial_validity_collision",
        "origin_reform": "Asymmetry between 1983 CIC c. 1089 and 1990 CCEO c. 806",
        "affected_crossrefs": [
            {
                "source": "CIC c. 1089 vs. CCEO c. 806",
                "stale_target": "Inter virum et mulierem abductam ... nisi postea mulier a raptore separata",
                "restored_target": "Cum persona abducta ... nisi postea persona ab abducente vel retinente separata",
                "broken_structural_item": False,
                "drift_effect": "In a mixed Latin-Eastern marriage where a woman abducts a man intuitu matrimonii, the impediment does not trigger under literal CIC c. 1089 (which names only mulierem abductam) yet dirimently invalidates the marriage under gender-neutral CCEO c. 806 (persona abducta).",
            }
        ],
        "textus_vigens": (
            "Can. 1089 — Inter virum et mulierem abductam vel saltem retentam intuitu matrimonii "
            "cum ea contrahendi, nullum matrimonium consistere potest, nisi postea mulier a "
            "raptore separata et in loco tuto ac libero constituta, matrimonium sponte eligat."
        ),
        "textus_emendatus": (
            "Can. 1089 — Cum persona abducta vel saltem retenta intuitu matrimonii cum ea "
            "contrahendi, nullum matrimonium consistere potest, nisi postea persona ab abducente "
            "vel retinente separata et in loco tuto ac libero constituta, matrimonium sponte eligat."
        ),
        "jcd_rationale": (
            "Both codes protect freedom of matrimonial consent from coercion through abduction "
            "or forcible detention. CCEO c. 806 already employs the gender-neutral formula "
            "'Cum persona abducta vel saltem retenta', whereas CIC c. 1089 retains the historical "
            "asymmetry 'Inter virum et mulierem abductam'. Adopting CCEO c. 806's wording in CIC "
            "c. 1089 eliminates one of the four Z3-discovered mixed-rite marriage validity "
            "collisions without encroaching on any Eastern-only impediment."
        ),
        "witness_theorems": [
            {"module": "CanonLaw.CrossCodeHunter", "name": "live_conflict4_abduction_gender_discovered"},
            {"module": "CanonLaw.SMTCertificates", "name": "q1_all_four_z3_witnesses_diverge"},
        ],
        "patch_theorems": [
            {"module": "CanonLaw.CrossCodeHunter", "name": "targeted_single_patches_resolve_their_witnesses"},
            {"module": "CanonLaw.CrossCodeHunter", "name": "zero_regression_divine_law_invariants"},
            {"module": "CanonLaw.SMTCertificates", "name": "q1_harmonization_patch_eliminates_all_conflicts"},
        ],
        "zero_regression_note": "Strictly aligns CIC with the broader protection of consent already enacted in CCEO c. 806; preserves all divine-law matrimonial invariants.",
    },
    {
        "id": "AP-3.2",
        "tier": "tier3_dual_code_structural",
        "tier_label": "Part III — Dual-Code Structural & Lacuna Proposals",
        "code": "CCEO",
        "canon_ref": "CCEO c. 33",
        "primary_canon_num": 33,
        "secondary_canon_nums": [112],
        "title": "Harmonize Spousal Ritual-Transfer Gender Symmetry with CIC c. 112 §1 n. 2°",
        "defect_kind": "inter_code_ritual_ascription_asymmetry",
        "origin_reform": "Unaligned by De Concordia inter Codices (2016) between CIC c. 112 §1 n. 2° and CCEO c. 33",
        "affected_crossrefs": [
            {
                "source": "CCEO c. 33 vs. CIC c. 112 §1 n. 2°",
                "stale_target": "Integrum est mulieri ad Ecclesiam sui iuris viri transire",
                "restored_target": "Integrum est coniugi ad Ecclesiam sui iuris alterius coniugis transire",
                "broken_structural_item": False,
                "drift_effect": "CIC c. 112 §1 n. 2° grants either spouse ('coniux') free transfer upon marriage and free return upon dissolution; CCEO c. 33 grants that right only to the wife ('mulieri') transferring to the husband's Church, forcing an Eastern husband transferring to his Latin wife's Church to seek an Apostolic See rescript (and losing unilateral widowhood return rights).",
            }
        ],
        "textus_vigens": (
            "Can. 33 - Integrum est mulieri ad Ecclesiam sui iuris viri transire in matrimonio "
            "celebrando vel eo durante; matrimonio autem soluto libere potest ad pristinam "
            "Ecclesiam sui iuris redire."
        ),
        "textus_emendatus": (
            "Can. 33 - Integrum est coniugi ad Ecclesiam sui iuris alterius coniugis transire in "
            "matrimonio celebrando vel eo durante; matrimonio autem soluto libere potest ad "
            "pristinam Ecclesiam sui iuris redire."
        ),
        "jcd_rationale": (
            "While De Concordia inter Codices (2016) harmonized infant baptismal ascription "
            "(CIC c. 111 / CCEO cc. 29–30), it left CCEO c. 33 restricted to 'mulieri ... viri'. "
            "Z3 blind discovery identifies an active two-fold asymmetry: an Eastern Catholic "
            "husband marrying a Latin wife cannot exercise the statutory marriage-time transfer "
            "right that CIC c. 112 §1 n. 2° grants to 'coniux', and a spouse transferring via "
            "rescript rather than statutory marital transfer forfeits unilateral return upon "
            "widowhood. Replacing 'mulieri ... viri' with 'coniugi ... alterius coniugis' achieves "
            "clean spousal reciprocity across both codes."
        ),
        "witness_theorems": [
            {"module": "CanonLaw.BlindDiscoveryV2", "name": "z3_C2b_cic112_vs_cceo33_husband_transfer_divergence"},
            {"module": "CanonLaw.BlindDiscoveryV2", "name": "z3_C2a_asymmetric_widowhood_return_right"},
            {"module": "CanonLaw.BlindDiscoveryV2", "name": "rescript_transfer_never_grants_unilateral_widowhood_return"},
        ],
        "patch_theorems": [
            {"module": "CanonLaw.BlindDiscoveryV2", "name": "z3_C3a_post2016_de_concordia_married_ascription_parity"},
        ],
        "zero_regression_note": "Preserves CCEO c. 31 protection against improper inducement to change Churches and c. 112 §2 non-transfer by long liturgical custom.",
    },
    {
        "id": "AP-3.3",
        "tier": "tier3_dual_code_structural",
        "tier_label": "Part III — Dual-Code Structural & Lacuna Proposals",
        "code": "CIC",
        "canon_ref": "CIC c. 144 §2",
        "primary_canon_num": 144,
        "secondary_canon_nums": [1112, 1108],
        "title": "Clarify Ecclesia Supplet Scope Regarding Canon 1112 Lay Marriage Delegation",
        "defect_kind": "statutory_lacuna_ecclesia_supplet_lay_delegation",
        "origin_reform": "Omission of c. 1112 §1 from CIC c. 144 §2's exhaustive faculty enumeration",
        "affected_crossrefs": [
            {
                "source": "CIC c. 144 §2 -> c. 1112 §1",
                "stale_target": "cann. 882, 883, 966, et 1111, § 1",
                "restored_target": "cann. 882, 883, 966, 1111, § 1, et 1112, § 1, firmo praescripto can. 1108, § 3",
                "broken_structural_item": False,
                "drift_effect": "In common error or positive and probable doubt, c. 144 §2 explicitly supplies the marriage-assistance faculty for priests/deacons under c. 1111 §1, but omits c. 1112 §1 (lay delegation where priests and deacons are lacking), creating acute legal uncertainty over marriage validity.",
            }
        ],
        "textus_vigens": (
            "Can. 144 — § 2. Eadem norma applicatur facultatibus de quibus in cann. 882, 883, "
            "966, et 1111, § 1."
        ),
        "textus_emendatus": (
            "Can. 144 — § 2. Eadem norma applicatur facultatibus de quibus in cann. 882, 883, "
            "966, 1111, § 1, et 1112, § 1, firmo praescripto can. 1108, § 3."
        ),
        "jcd_rationale": (
            "Canon 144 §2 enumerates four specific non-jurisdictional faculties supplied by the "
            "Church in common error or positive and probable doubt (cc. 882, 883, 966, and 1111 §1) "
            "while omitting c. 1112 §1 (lay persons delegated by the Diocesan Bishop with Holy See "
            "permission where priests and deacons are absent). Although jurists debate analogical "
            "extension under c. 19, leaving marital validity dependent on doctrinal analogy creates "
            "avoidable nullity exposure (and diverges sharply in mixed-rite contexts where c. 1108 "
            "§3 reserves assistance to a priest). Adding 'et 1112, § 1, firmo praescripto can. "
            "1108, § 3' settles the lacuna expressly while respecting Eastern priestly blessing."
        ),
        "witness_theorems": [
            {"module": "CanonLaw.LacunaHunter", "name": "hunter1_discovers_can1112_lay_delegation_lacuna"},
            {"module": "CanonLaw.LacunaHunter", "name": "hunter1_cleric_supplied_while_lay_witness_omitted"},
            {"module": "CanonLaw.MultiBookBlindHunter", "name": "certB3_mixed_rite_ecclesia_supplet_vs_sanatio_split"},
        ],
        "patch_theorems": [
            {"module": "CanonLaw.LacunaHunter", "name": "patch1_clears_can144_lacuna_zero_regressions"},
            {"module": "CanonLaw.LacunaHunter", "name": "hunter1_judicial_power_never_supplied"},
        ],
        "zero_regression_note": "Preserves the strict c. 144 §1 exclusion of judicial power and expressly safeguards c. 1108 §3 (Solus sacerdos for Eastern Catholics).",
    },
    {
        "id": "AP-3.4",
        "tier": "tier3_dual_code_structural",
        "tier_label": "Part III — Dual-Code Structural & Lacuna Proposals",
        "code": "CIC",
        "canon_ref": "CIC c. 1687 §1",
        "primary_canon_num": 1687,
        "secondary_canon_nums": [427, 428, 1683],
        "title": "Establish Explicit Sede Vacante Routing for Processus Brevior Sentences",
        "defect_kind": "statutory_lacuna_sede_vacante_brevior_deadlock",
        "origin_reform": "Mitis Iudex Dominus Iesus (2015) — c. 1683/1687 §1 exclusive Episcopus dioecesanus reservation",
        "affected_crossrefs": [
            {
                "source": "CIC c. 1687 §1 (with cc. 427–428, 1683)",
                "stale_target": "Episcopus dioecesanus ... sententiam ferat (silent on sede vacante)",
                "restored_target": "Explicit sede vacante transmission to the Metropolitan (or neighboring Diocesan Bishop per c. 1687 §3) when no Diocesan Bishop or Coadjutor is in office",
                "broken_structural_item": False,
                "drift_effect": "Because a Diocesan Administrator who is a presbyter cannot render the reserved episcopal sentence in a processus brevior (PCLT 2015 clarification), a prolonged sede vacante stalls instructed briefer-process cases indefinitely unless rerouted.",
            }
        ],
        "textus_vigens": (
            "Can. 1687 § 1. Actis receptis, Episcopus dioecesanus, collatis consiliis cum "
            "instructore et assessore, perpensisque animadversionibus defensoris vinculi et, "
            "si quae habeantur, defensionibus partium, si moralem certitudinem de matrimonii "
            "nullitate adipiscitur, sententiam ferat. Secus causam ad ordinarium tramitem remittat."
        ),
        "textus_emendatus": (
            "Can. 1687 § 1. Actis receptis, Episcopus dioecesanus, collatis consiliis cum "
            "instructore et assessore, perpensisque animadversionibus defensoris vinculi et, "
            "si quae habeantur, defensionibus partium, si moralem certitudinem de matrimonii "
            "nullitate adipiscitur, sententiam ferat. Secus causam ad ordinarium tramitem "
            "remittat. Sede vero vacante, si Episcopus dioecesanus desit, Administrator "
            "dioecesanus acta ad Metropolitam vel, si de ipsa sede metropolitana agatur, ad "
            "Episcopum dioecesanum viciniorem ad normam § 3 pro sententia ferenda transmittat."
        ),
        "jcd_rationale": (
            "Mitis Iudex (c. 1683 and c. 1687 §1) reserves judgment in the processus brevior "
            "exclusively to the Diocesan Bishop as head and shepherd of the particular Church, "
            "which the Pontifical Council for Legislative Texts confirmed excludes a presbyteral "
            "Diocesan Administrator during sede vacante. When a diocese lacks a Coadjutor and "
            "experiences a multi-year vacancy, already-instructed briefer-process cases face a "
            "procedural deadlock. Codifying transmission of the acts to the Metropolitan (or "
            "senior suffragan / neighboring bishop per §3) preserves the episcopal character "
            "of the sentence while preventing indefinite denial of justice."
        ),
        "witness_theorems": [
            {"module": "CanonLaw.LacunaHunter", "name": "hunter2_discovers_sede_vacante_brevior_deadlock"},
            {"module": "CanonLaw.LacunaHunter", "name": "hunter2_reachable_prolonged_vacancy_deadlock"},
        ],
        "patch_theorems": [
            {"module": "CanonLaw.LacunaHunter", "name": "patch2_clears_brevior_deadlock_zero_regressions"},
            {"module": "CanonLaw.LacunaHunter", "name": "hunter2_coadjutor_prevents_deadlock"},
        ],
        "zero_regression_note": "Strictly preserves the rule that only a consecrated Diocesan Bishop renders a processus brevior sentence; zero expansion of presbyteral administrator authority.",
    },
    # -------------------------------------------------------------------------
    # TIER 4: CROSS-INSTRUMENT SAFEGUARDING & PENAL DISCRETION (4 PROPOSALS)
    # Proposals #18–#21 certified in CanonLaw.AmendmentDossierV2
    # -------------------------------------------------------------------------
    {
        "id": "AP-4.1",
        "proposal_number": 18,
        "tier": "tier4_cross_instrument_safeguarding_discretion",
        "tier_label": "Tier 4 — Cross-Instrument Safeguarding & Penal Discretion Harmonization",
        "code": "SST",
        "canon_ref": "2021 SST Art. 6 n. 2° (Normae de delictis)",
        "primary_canon_num": 6,
        "secondary_canon_nums": [1398, 1453],
        "title": "Close Non-Linear CSAM Inclusion Inversion by Extending DDF Reservation to Adults Habitually Having Imperfect Use of Reason",
        "defect_kind": "four_instrument_csam_inclusion_inversion",
        "origin_reform": "2021 SST Normae de delictis (Oct 11, 2021) vs. 2021 CIC c. 1398 §1 n. 3°, 2023 CCEO c. 1453 §5 n. 3° & 2023 VELM Art. 1 §1 a) ***",
        "affected_crossrefs": [
            {
                "source": "2021 SST Art. 6 n. 2°",
                "stale_target": "libidinis vel lucri causa, imaginum pornographicarum minorum infra aetatem duodeviginti annorum",
                "restored_target": "contra bonos mores, imaginum pornographicarum minorum infra aetatem duodeviginti annorum vel personarum quae habitualiter rationis usum imperfectum habent",
                "broken_structural_item": False,
                "drift_effect": "Produces a non-linear cross-instrument inclusion inversion (SST ⊂ CCEO ⊂ CIC = VELM on CSAM vs. CCEO ⊂ SST = CIC ⊂ VELM on sexual delicts): clerical CSAM involving adults who habitually have imperfect—or even totally absent—use of reason falls outside DDF reservation under 2021 SST Art. 6 n. 2°.",
            }
        ],
        "textus_vigens": (
            "Art. 6 ... 2° comparatio, detentio, exhibitio vel divulgatio, libidinis vel lucri causa, "
            "imaginum pornographicarum minorum infra aetatem duodeviginti annorum quovis modo et "
            "quolibet instrumento a clerico patrata."
        ),
        "textus_emendatus": (
            "Art. 6 ... 2° comparatio, detentio, exhibitio vel divulgatio, contra bonos mores, "
            "imaginum pornographicarum minorum infra aetatem duodeviginti annorum vel personarum "
            "quae habitualiter rationis usum imperfectum habent, quovis modo et quolibet instrumento "
            "a clerico patrata."
        ),
        "jcd_rationale": (
            "While 2021 SST Art. 6 n. 1° expressly extends DDF reservation for sixth-commandment "
            "sexual delicts to adults who habitually have an imperfect use of reason ('vel cum eo, "
            "qui habitualiter rationis usum imperfectum habet'), n. 2° (pornographic images) "
            "remained restricted solely to minors under age eighteen ('minorum infra aetatem "
            "duodeviginti annorum'). As a result, clerical CSAM involving adults with habitual "
            "imperfect—or even totally absent—use of reason is covered by 2021 CIC c. 1398 §1 n. 3° "
            "and 2023 VELM Art. 1 §1 a) *** (and, for total lack of reason, 2023 CCEO c. 1453 §5 "
            "n. 3°), yet escapes DDF reservation and SST Art. 8 §3 prescription derogation. Adding "
            "'vel personarum quae habitualiter rationis usum imperfectum habent' (and aligning "
            "'libidinis vel lucri causa' to 'contra bonos mores') restores monotonic coherence across "
            "all four papal safeguarding instruments."
        ),
        "witness_theorems": [
            {"module": "CanonLaw.NoveltyStressTests", "name": "st1_witness_csam_habitual_imperfect_four_way_inversion"},
            {"module": "CanonLaw.NoveltyStressTests", "name": "st1_witness_csam_total_lack_sst_exclusion"},
            {"module": "CanonLaw.NoveltyStressTests", "name": "st1_sst_and_cceo_inclusion_inverts_across_offenses"},
            {"module": "CanonLaw.NoveltyStressTests", "name": "st1_sst_2021_csam_never_covers_any_adult"},
        ],
        "patch_theorems": [
            {"module": "CanonLaw.AmendmentDossierV2", "name": "proposal18_repairs_csam_habitual_imperfect_and_total_lack"},
            {"module": "CanonLaw.AmendmentDossierV2", "name": "proposal18_eliminates_csam_inversion_with_zero_regression"},
        ],
        "zero_regression_note": "Strictly preserves cleric-only DDF reservation (SST Art. 1 §1), prior papal mandate for prelates (Art. 1 §2), sacramental seal inviolability (CIC c. 983 §1 / CCEO c. 733 §1), and leaves all non-CSAM delicts invariant.",
    },
    {
        "id": "AP-4.2",
        "proposal_number": 19,
        "tier": "tier4_cross_instrument_safeguarding_discretion",
        "tier_label": "Tier 4 — Cross-Instrument Safeguarding & Penal Discretion Harmonization",
        "code": "CCEO",
        "canon_ref": "CCEO c. 1440",
        "primary_canon_num": 1440,
        "secondary_canon_nums": [671],
        "title": "Harmonize Sole Surviving Purely Facultative Specific Delict (Communicatio in Sacris) While Preserving CCEO c. 671",
        "defect_kind": "sole_surviving_facultative_specific_delict_post_2023",
        "origin_reform": "1990 CCEO c. 1440 (unamended by 2023 Vocare Peccatores) vs. 2021 CIC c. 1381 (Pascite Gregem Dei)",
        "affected_crossrefs": [
            {
                "source": "CCEO c. 1440 vs. 2021 CIC c. 1381",
                "stale_target": "congrua poena puniri potest",
                "restored_target": "firmo praescripto can. 671, congrua poena puniatur",
                "broken_structural_item": False,
                "drift_effect": "Across all 68 post-reform delict canons (36 CIC + 32 CCEO), CCEO c. 1440 is the sole specific delict retaining purely facultative primary phrasing ('puniri potest') against mandatory 2021 CIC c. 1381 ('puniatur').",
            }
        ],
        "textus_vigens": (
            "Can. 1440 - Qui normas iuris de communicatione in sacris violat, congrua poena puniri potest."
        ),
        "textus_emendatus": (
            "Can. 1440 - Qui normas iuris de communicatione in sacris violat, firmo praescripto "
            "can. 671, congrua poena puniatur."
        ),
        "jcd_rationale": (
            "Full-corpus empirical scanning of all 36 canons of 2021 CIC Book VI Part II "
            "(cc. 1364–1399) and all 32 canons of post-2023 CCEO Title XXVII (cc. 1436–1467) proves "
            "that 35/35 specific CIC delicts and 31/32 CCEO delicts carry a mandatory primary "
            "sanction ('puniatur' / 'incurrit' / 'deponatur'), leaving CCEO c. 1440 as the lone "
            "surviving purely facultative specific delict after Vocare Peccatores. Updating 'puniri "
            "potest' to 'firmo praescripto can. 671, congrua poena puniatur' aligns mandatory penal "
            "drafting with CIC c. 1381 while expressly protecting all Eastern ecumenical pastoral "
            "sharing provisions of CCEO c. 671 §§2–5 and preserving CCEO c. 1408 (ferendae "
            "sententiae) and c. 1409 §1 (judicial moderation)."
        ),
        "witness_theorems": [
            {"module": "CanonLaw.NoveltyStressTests", "name": "st2_penal_discretion_exact_counts_68_canons"},
            {"module": "CanonLaw.NoveltyStressTests", "name": "st2_communicatio_in_sacris_mandatory_vs_facultative_split"},
        ],
        "patch_theorems": [
            {"module": "CanonLaw.AmendmentDossierV2", "name": "proposal19_eliminates_sole_facultative_cceo_delict"},
            {"module": "CanonLaw.AmendmentDossierV2", "name": "proposal19_preserves_cceo_c671_and_other_canons"},
        ],
        "zero_regression_note": "Expressly safeguards lawful Eastern ecumenical sacramental sharing (CCEO c. 671 §§2–5), preserves ferendae sententiae discipline (CCEO c. 1408) and judicial moderation (c. 1409 §1), and leaves all other 31 CCEO Title XXVII canons untouched.",
    },
    {
        "id": "AP-4.3",
        "proposal_number": 20,
        "tier": "tier4_cross_instrument_safeguarding_discretion",
        "tier_label": "Tier 4 — Cross-Instrument Safeguarding & Penal Discretion Harmonization",
        "code": "CIC",
        "canon_ref": "2021 CIC c. 1382 §1",
        "primary_canon_num": 1382,
        "secondary_canon_nums": [1442],
        "title": "Align Secondary Clerical Sanction on Eucharistic Profanation with Mandatory 2023 CCEO c. 1442 §1",
        "defect_kind": "reversed_secondary_clerical_discretion_split",
        "origin_reform": "2021 CIC c. 1382 §1 (Pascite Gregem Dei) vs. 2023 CCEO c. 1442 §1 (Vocare Peccatores Art. 12)",
        "affected_crossrefs": [
            {
                "source": "2021 CIC c. 1382 §1 vs. 2023 CCEO c. 1442 §1",
                "stale_target": "clericus praeterea alia poena, non exclusa dimissione e statu clericali, puniri potest",
                "restored_target": "clericus praeterea, pro delicti gravitate, alia poena, non exclusa dimissione e statu clericali, puniatur",
                "broken_structural_item": False,
                "drift_effect": "Reverses the expected reform pattern: for a cleric who profanes consecrated Eucharistic species, 2023 CCEO c. 1442 §1 mandates additional clerical penalties under 'puniatur', whereas 2021 CIC c. 1382 §1 retains facultative 'puniri potest' (even while c. 1382 §2 uses mandatory 'pro gravitate delicti puniatur').",
            }
        ],
        "textus_vigens": (
            "Can. 1382 - § 1. Qui species consecratas abicit aut in sacrilegum finem abducit vel "
            "retinet, in excommunicationem latae sententiae Sedi Apostolicae reservatam incurrit; "
            "clericus praeterea alia poena, non exclusa dimissione e statu clericali, puniri potest."
        ),
        "textus_emendatus": (
            "Can. 1382 - § 1. Qui species consecratas abicit aut in sacrilegum finem abducit vel "
            "retinet, in excommunicationem latae sententiae Sedi Apostolicae reservatam incurrit; "
            "clericus praeterea, pro delicti gravitate, alia poena, non exclusa dimissione e statu "
            "clericali, puniatur."
        ),
        "jcd_rationale": (
            "In 2023, Art. 12 of Vocare Peccatores drafted CCEO c. 1442 §1 with a single mandatory "
            "governing verb ('excommunicatione maiore puniatur et, si clericus est, etiam aliis "
            "poenis non exclusa depositione'), whereas 2021 CIC c. 1382 §1 retained pre-2021 "
            "facultative 'puniri potest' for the secondary clerical sanction—contrasting both with "
            "2023 CCEO c. 1442 §1 and with CIC c. 1382 §2 ('pro gravitate delicti puniatur'). "
            "Replacing 'puniri potest' with 'pro delicti gravitate ... puniatur' harmonizes clerical "
            "accountability for Eucharistic desecration across both Codes while leaving c. 1344 "
            "judicial moderation fully intact."
        ),
        "witness_theorems": [
            {"module": "CanonLaw.NoveltyStressTests", "name": "st2_eucharistic_profanation_reversed_clerical_addon_split"},
            {"module": "CanonLaw.NoveltyStressTests", "name": "st2_penal_discretion_exact_counts_68_canons"},
        ],
        "patch_theorems": [
            {"module": "CanonLaw.AmendmentDossierV2", "name": "proposal20_harmonizes_eucharistic_profanation_clerical_addon"},
            {"module": "CanonLaw.AmendmentDossierV2", "name": "proposal20_leaves_other_cic_canons_unchanged"},
        ],
        "zero_regression_note": "Preserves Apostolic-See-reserved latae sententiae excommunication (c. 1382 §1), judicial proportionality (c. 1344), and leaves all other 35 CIC Book VI Part II canons completely unchanged.",
    },
    {
        "id": "AP-4.4",
        "proposal_number": 21,
        "tier": "tier4_cross_instrument_safeguarding_discretion",
        "tier_label": "Tier 4 — Cross-Instrument Safeguarding & Penal Discretion Harmonization",
        "code": "BOTH",
        "canon_ref": "2021 CIC c. 1362 §1 n. 2° & 2023 CCEO c. 1152 §2 n. 2° (bridged to 2023 VELM Art. 6 f) & SST Art. 8 §2)",
        "primary_canon_num": 1362,
        "secondary_canon_nums": [1152, 1398, 1453],
        "title": "Close 2023 VELM Art. 6 f) Lay-Moderator & Non-Cleric Minor-Abuse Pre-Majority Prescription Trap",
        "defect_kind": "velm_2023_lay_moderator_pre_majority_prescription_trap",
        "origin_reform": "2023 Permanent Vos Estis Lux Mundi Art. 6 f) (Mar 25, 2023) colliding with 2021 CIC c. 1362 §1 n. 2° & 2023 CCEO c. 1152 §2 n. 2°",
        "affected_crossrefs": [
            {
                "source": "CIC c. 1362 §1 n. 2° & CCEO c. 1152 §2 n. 2° (× 2023 VELM Art. 6 f) & SST Art. 8 §2)",
                "stale_target": "c. 1398 §2 / c. 1453 §7 minor abuse under 7-year delict-date prescription (plus SST Art. 8 §2 stale pointer 'can. 1152 § 3 CCEO')",
                "restored_target": "20-year prescription running from victim's 18th birthday for all minor-abuse actions under c. 1398 §2 / c. 1453 §7 including 2023 VELM Art. 6 f) lay moderators (and SST Art. 8 §2 updated to 'can. 1152 § 4 CCEO')",
                "broken_structural_item": False,
                "drift_effect": "Z3 Optimize proves that for every minor victim aged <= 10 abused by a 2023 VELM Art. 6 f) lay moderator or non-cleric religious (maximum witness: age 10 + 7 yr = 17 < 18), the penal action expires before legal adulthood while an identical clerical delict remains active until age 38.",
            }
        ],
        "textus_vigens": (
            "CIC c. 1362 § 1 n. 2°: firmo praescripto n. 1, de actione ob delicta de quibus in cann. "
            "1376, 1377, 1378, 1393, § 1, 1394, 1395, 1397, 1398, § 2, quae septennio praescribitur, "
            "vel de ea ob delicta de quibus in can. 1398, § 1, quae viginti annorum spatio "
            "praescribitur; [CCEO c. 1152 § 2 n. 2°: ... de actione ob delicta, de quibus in cann. "
            "1449, 1450, 1451 et 1453 §§ 1-4 et 6-7, 1463, 1464, 1466, quae praescriptione "
            "exstinguitur septennio vel de ea ob delicta de quibus in can. 1453 § 5, quae viginti "
            "annorum spatio praescribitur;]"
        ),
        "textus_emendatus": (
            "CIC c. 1362 § 1 n. 2°: firmo praescripto n. 1, de actione ob delicta de quibus in cann. "
            "1376, 1377, 1378, 1393, § 1, 1394, 1395, 1397 necnon in can. 1398, § 2 quoad delicta "
            "cum adultis, quae septennio praescribitur; de actione vero ob delicta de quibus in "
            "can. 1398, § 1 atque in can. 1398, § 2 cum minore commissa—inclusis Moderatoribus laicis "
            "de quibus in Litteris Apostolicis 'Vos estis lux mundi' art. 6, f)—quae viginti annorum "
            "spatio praescribitur, decurrente a die quo minor duodevicesimum aetatis annum explevit; "
            "[CCEO c. 1152 § 2 n. 2°: mutatis mutandis pro can. 1453, § 7 quoad delicta cum minore "
            "commissa, atque in Normis SST art. 8, § 2 pro 'can. 1152 § 3 CCEO' legatur 'can. 1152 § 4 CCEO']."
        ),
        "jcd_rationale": (
            "On March 25, 2023, permanent Vos Estis Lux Mundi Art. 6 f) expanded Title II "
            "accountability to lay faithful serving as Moderators of international associations of "
            "the faithful recognized or erected by the Apostolic See. Yet because 2021 SST Art. 6 "
            "and Art. 8 §2 govern clerics exclusively, substantiated minor abuse by a VELM Art. 6 f) "
            "lay moderator (or non-clerical religious) falls into CIC c. 1398 §2 / CCEO c. 1453 §7 "
            "with a 7-year clock running from the date of the delict. Z3 optimization proves the "
            "exact boundary: for every victim aged 10 or younger (witness: age 10 -> expires at "
            "age 17 < 18), criminal action prescribes prior to legal majority. Amending CIC c. 1362 "
            "§1 n. 2° and CCEO c. 1152 §2 n. 2° directly (complementing AP-2.4 and updating SST "
            "Art. 8 §2's shifted 'can. 1152 § 3 CCEO' citation to '§ 4' post-Vocare Art. 23) "
            "guarantees every minor victim the same 20-year-from-age-18 window regardless of whether "
            "the institutional leader is ordained or lay."
        ),
        "witness_theorems": [
            {"module": "CanonLaw.NoveltyStressTests", "name": "st1_witness_lay_moderator_pre_majority_prescription_trap"},
            {"module": "CanonLaw.NoveltyStressTests", "name": "st1_noncleric_seven_year_clock_expires_before_18"},
            {"module": "CanonLaw.VosEstisLuxMundi", "name": "velm_2023_lay_moderator_accountability_and_prescription_gap"},
            {"module": "CanonLaw.VosEstisLuxMundi", "name": "lay_moderator_minor_abuse_expires_before_adulthood_while_cleric_active"},
        ],
        "patch_theorems": [
            {"module": "CanonLaw.AmendmentDossierV2", "name": "proposal21_repairs_lay_moderator_max_pre18_witness"},
            {"module": "CanonLaw.AmendmentDossierV2", "name": "proposal21_universal_no_pre_majority_expiry_and_zero_regression"},
        ],
        "zero_regression_note": "Preserves absolute sacramental seal inviolability (VELM Art. 3 §1 / CIC c. 983 §1 / CCEO c. 733 §1), preserves clerical-only dismissal boundaries, and leaves adult-delict prescription windows strictly invariant.",
    },
    # -------------------------------------------------------------------------
    # TIER 5: NON-PENAL GOVERNANCE & DISPENSATION HARMONIZATION (4 PROPOSALS)
    # Proposals #22–#25 certified in CanonLaw.AmendmentDossierV3
    # -------------------------------------------------------------------------
    {
        "id": "AP-5.1",
        "proposal_number": 22,
        "tier": "tier5_nonpenal_governance_dispensation",
        "tier_label": "Tier 5 — Non-Penal Governance & Dispensation Harmonization",
        "code": "CCEO",
        "canon_ref": "CCEO cc. 795 §§1–2, 797 §1",
        "primary_canon_num": 795,
        "secondary_canon_nums": [797],
        "title": "Close Eparchial-Right Monastery and Order Perpetual-Vow Casus Perplexus Deadlock",
        "defect_kind": "eparchial_monastery_vow_casus_perplexus_deadlock",
        "origin_reform": "1990 CCEO cc. 795 §1 n. 2°, 795 §2, 797 §1 vs. 1983 CIC cc. 1078 §§1–2, 1080 §1",
        "affected_crossrefs": [
            {
                "source": "CCEO cc. 795 §1 n. 2°, 795 §2, 797 §1",
                "stale_target": "nisi agitur de congregationibus iuris eparchialis (barring eparchial-right monasteries and orders across ordinary, Patriarchal, and casus perplexus channels)",
                "restored_target": "nisi agitur de institutis religiosis iuris eparchialis (unlocking ordinary local, Patriarchal, and casus perplexus dispensation while keeping pontifical-right vows reserved)",
                "broken_structural_item": False,
                "drift_effect": "While CIC cc. 1078 §2 n. 1° and 1080 §1 reserve only pontifical-right religious vows, CCEO c. 795 §1 n. 2° carves out solely eparchial congregations—deadlocking an eparchial-right monastery or order perpetual vow across Local Hierarch, Patriarch (c. 795 §2), and casus perplexus (c. 797 §1).",
            }
        ],
        "textus_vigens": (
            "Can. 795 - § 1. ... 2° voti publici perpetui castitatis in instituto religioso emissi, "
            "nisi agitur de congregationibus iuris eparchialis; ... § 2. Dispensatio ab his "
            "impedimentis reservatur Sedi Apostolicae; Patriarcha vero dispensare potest ab "
            "impedimentis coniugicidii et voti publici perpetui castitatis in congregationibus "
            "cuiusvis condicionis iuridicae emissi. [Can. 797 - § 1. ... potestatem dispensandi "
            "ab omnibus impedimentis, eis exceptis, de quibus in can. 795, § 1, nn. 1 et 2, habent "
            "Hierarcha loci et, dummodo casus sit occultus, omnes, de quibus in can. 796, § 2, "
            "servatis condicionibus ibidem praescriptis.]"
        ),
        "textus_emendatus": (
            "Can. 795 - § 1. ... 2° voti publici perpetui castitatis in instituto religioso emissi, "
            "nisi agitur de institutis religiosis iuris eparchialis; ... § 2. Dispensatio ab his "
            "impedimentis reservatur Sedi Apostolicae; Patriarcha vero dispensare potest ab "
            "impedimentis coniugicidii et voti publici perpetui castitatis in institutis religiosis "
            "iuris eparchialis necnon in congregationibus cuiusvis condicionis iuridicae emissi. "
            "[Can. 797 - § 1. ... potestatem dispensandi ab omnibus impedimentis, eis exceptis, "
            "de quibus in can. 795, § 1, nn. 1 et 2—salva exceptione ibidem statuta pro institutis "
            "religiosis iuris eparchialis—habent Hierarcha loci et, dummodo casus sit occultus, "
            "omnes, de quibus in can. 796, § 2, servatis condicionibus ibidem praescriptis.]"
        ),
        "jcd_rationale": (
            "Under CIC c. 1078 §2 n. 1° and c. 1080 §1, only a public perpetual vow of chastity "
            "professed in a religious institute of pontifical right is reserved to the Apostolic See; "
            "diocesan-right vows (whether monastic, order, or congregational) remain dispensable by "
            "the Local Ordinary both ordinarily and in casus perplexus. By contrast, CCEO c. 795 §1 "
            "n. 2° carved out exclusively 'congregationibus iuris eparchialis', while c. 795 §2 "
            "limited Patriarchal dispensation to congregations and c. 797 §1 excluded all c. 795 §1 "
            "nn. 1–2 vows. Consequently, a perpetual vow in an eparchial-right monastery or order is "
            "deadlocked into Apostolic-See-only reservation even when wedding preparations are complete "
            "and grave harm threatens. Replacing 'congregationibus iuris eparchialis' with 'institutis "
            "religiosis iuris eparchialis' eliminates DISP-05 across all three channels while leaving "
            "pontifical-right vows, Patriarchal congregation authority, and sacred-order / direct-line "
            "consanguinity bars untouched."
        ),
        "witness_theorems": [
            {"module": "CanonLaw.NonPenalBlindAudit", "name": "disp05_eparchial_monastery_vow_casus_perplexus_deadlock"},
        ],
        "patch_theorems": [
            {"module": "CanonLaw.AmendmentDossierV3", "name": "proposal22_repairs_eparchial_monastery_vow_deadlock"},
            {"module": "CanonLaw.AmendmentDossierV3", "name": "proposal22_universal_zero_regression_and_pontifical_reservation"},
        ],
        "zero_regression_note": "Strictly preserves Apostolic See reservation over pontifical-right monasteries/orders, preserves Patriarchal authority over patriarchal and pontifical congregations, and leaves sacred-order and consanguinity bars (CCEO cc. 795 §3, 796 §1) completely invariant.",
    },
    {
        "id": "AP-5.2",
        "proposal_number": 23,
        "tier": "tier5_nonpenal_governance_dispensation",
        "tier_label": "Tier 5 — Non-Penal Governance & Dispensation Harmonization",
        "code": "CIC",
        "canon_ref": "CIC c. 1048 (aligned with CIC c. 1047 §§3–4)",
        "primary_canon_num": 1048,
        "secondary_canon_nums": [1047, 1041],
        "title": "Eliminate Internal CIC cc. 1047 §3 / 1048 Drafting Contradiction on Occult Attempted Marriage",
        "defect_kind": "internal_cic_c1047_vs_c1048_penitentiary_routing_friction",
        "origin_reform": "1983 CIC codification redaction discrepancy between c. 1047 §3 and c. 1048",
        "affected_crossrefs": [
            {
                "source": "CIC c. 1048 vs. CIC c. 1047 §§3–4",
                "stale_target": "de irregularitatibus agatur de quibus in can. 1041, nn. 3 et 4, Paenitentiaria",
                "restored_target": "de irregularitate agatur de qua in can. 1041, n. 4, Paenitentiaria",
                "broken_structural_item": False,
                "drift_effect": "CIC c. 1047 §3 reserves c. 1041 n. 3° (attempted marriage) exercise irregularities to the Apostolic See 'in casibus publicis tantum' (assigning occult n. 3° to the Ordinary under §4), yet c. 1048 still routes occult 'nn. 3 et 4' to the Apostolic Penitentiary.",
            }
        ],
        "textus_vigens": (
            "Can. 1048 — In casibus occultis urgentioribus, si adiri nequeat Ordinarius aut cum de "
            "irregularitatibus agatur de quibus in can. 1041, nn. 3 et 4, Paenitentiaria, et si "
            "periculum immineat gravis damni aut infamiae, potest qui irregularitate ab ordine "
            "exercendo impeditur eundem exercere, firmo tamen manente onere quam primum recurrendi "
            "ad Ordinarium aut Paenitentiariam, reticito nomine et per confessarium."
        ),
        "textus_emendatus": (
            "Can. 1048 — In casibus occultis urgentioribus, si adiri nequeat Ordinarius aut cum de "
            "irregularitate agatur de qua in can. 1041, n. 4, Paenitentiaria, et si periculum "
            "immineat gravis damni aut infamiae, potest qui irregularitate ab ordine exercendo "
            "impeditur eundem exercere, firmo tamen manente onere quam primum recurrendi ad "
            "Ordinarium aut Paenitentiariam, reticito nomine et per confessarium."
        ),
        "jcd_rationale": (
            "During the 1983 CIC drafting revisions, c. 1047 §3 restricted Apostolic See reservation "
            "of the exercise-of-orders irregularity for attempted marriage (c. 1041 n. 3°) to public "
            "cases only ('in casibus publicis tantum'), leaving occult n. 3° cases within the "
            "Ordinary's competence under c. 1047 §4 while keeping voluntary homicide and procured "
            "abortion (n. 4°) reserved even in occult cases. However, c. 1048 retained the earlier "
            "draft's 'nn. 3 et 4' pointer to the Apostolic Penitentiary, generating a direct intra-code "
            "routing contradiction (DISP-03). Narrowing the Penitentiary clause in c. 1048 to "
            "'de irregularitate ... de qua in can. 1041, n. 4' brings c. 1048 into 100% alignment "
            "with c. 1047 §§3–4 across all six causes while preserving the urgent occult self-exercise "
            "safety rule and mandatory recourse obligation."
        ),
        "witness_theorems": [
            {"module": "CanonLaw.NonPenalBlindAudit", "name": "disp03_cic1047_vs_1048_friction_and_confessor_split"},
        ],
        "patch_theorems": [
            {"module": "CanonLaw.AmendmentDossierV3", "name": "proposal23_repairs_cic1047_vs_1048_occult_attempted_marriage_friction"},
            {"module": "CanonLaw.AmendmentDossierV3", "name": "proposal23_universal_penitentiary_alignment_and_zero_regression"},
        ],
        "zero_regression_note": "Strictly preserves Apostolic Penitentiary reservation over occult voluntary homicide and abortion (c. 1041 n. 4°), preserves urgent occult exercise protection against grave harm or infamy, and leaves c. 1049 homicide-omission invalidity rules untouched.",
    },
    {
        "id": "AP-5.3",
        "proposal_number": 24,
        "tier": "tier5_nonpenal_governance_dispensation",
        "tier_label": "Tier 5 — Non-Penal Governance & Dispensation Harmonization",
        "code": "CCEO",
        "canon_ref": "CCEO cc. 763 n. 2°, 767 §1 n. 2° (preserving c. 767 §2)",
        "primary_canon_num": 767,
        "secondary_canon_nums": [763],
        "title": "Align Occult Apostasy/Heresy/Schism and Attempted-Marriage Ordination Impediments with CIC While Preserving CCEO c. 767 §2",
        "defect_kind": "occult_ordination_reservation_and_exercise_asymmetry",
        "origin_reform": "1990 CCEO cc. 763 n. 2°, 767 §1 n. 2° vs. 1983 CIC cc. 1044 §1 n. 2°, 1047 §§2–4",
        "affected_crossrefs": [
            {
                "source": "CCEO cc. 763 n. 2°, 767 §1 n. 2°",
                "stale_target": "unqualified nn. 2 - 6 (c. 763) and nn. 2 - 4 (c. 767 §1) without 'si delictum est publicum' on nn. 2–3",
                "restored_target": "publicity qualification on n. 2° (c. 763) and nn. 2–3 (c. 767 §1), keeping n. 4° reserved even when occult and c. 767 §2 unchanged",
                "broken_structural_item": False,
                "drift_effect": "Without a public/occult distinction on nn. 2–3, occult apostasy/heresy/schism impedes exercise in CCEO (DISP-02) unlike CIC c. 1044 §1 n. 2°, and Eastern diaspora Eparchial Bishops must escalate occult nn. 2–3 cases to the Apostolic See (DISP-01) while neighboring Latin Ordinaries dispense locally under CIC c. 1047 §4.",
            }
        ],
        "textus_vigens": (
            "Can. 763 - Ab exercendis ordinibus sacris est impeditus: ... 2° qui delicta vel actus "
            "commisit, de quibus in can. 762, § 1, nn. 2 - 6; ... [Can. 767 - § 1. Episcopus "
            "eparchialis vel Hierarcha instituti vitae consecratae potest sibi subditos dispensare "
            "ab impedimentis suscipiendi vel exercendi ordines sacros sequentibus exceptis: 1° si "
            "factum, quo impedimentum innititur, ad forum iudiciale deductum est; 2° ab impedimentis, "
            "de quibus in can. 762, § 1, nn. 2 - 4.]"
        ),
        "textus_emendatus": (
            "Can. 763 - Ab exercendis ordinibus sacris est impeditus: ... 2° qui delictum commisit, "
            "de quo in can. 762, § 1, n. 2, si delictum est publicum, necnon qui delicta vel actus "
            "commisit, de quibus in can. 762, § 1, nn. 3 - 6; ... [Can. 767 - § 1. ... 2° ab "
            "impedimentis, de quibus in can. 762, § 1, nn. 2 et 3, si delictum est publicum, atque "
            "de quo in eodem canone, § 1, n. 4, etiam in casibus occultis. (§ 2 immutata manet.)]"
        ),
        "jcd_rationale": (
            "Under CIC c. 1044 §1 n. 2° and c. 1047 §§2–4, occult apostasy, heresy, or schism does "
            "not create an exercise irregularity, and both occult n. 2° and occult attempted marriage "
            "(n. 3°) are dispensable locally by the Ordinary. Because CCEO c. 763 n. 2° and c. 767 "
            "§1 n. 2° omitted the 'si delictum est publicum' qualification, Eastern clerics face an "
            "occult exercise impediment (DISP-02) and Eastern Eparchial Bishops outside patriarchal "
            "territory must escalate occult nn. 2–3 dispensations to the Apostolic See (DISP-01). "
            "Inserting the publicity threshold into cc. 763 n. 2° and 767 §1 n. 2° achieves universal "
            "24/24 diaspora parity with CIC c. 1047 while leaving CCEO c. 767 §2 completely untouched, "
            "strictly preserving Patriarchal dispensation authority inside patriarchal territory over "
            "public nn. 2–3, voluntary homicide/abortion (public or occult), and judicial-forum cases."
        ),
        "witness_theorems": [
            {"module": "CanonLaw.NonPenalBlindAudit", "name": "disp01_occult_ordination_reservation_flip"},
            {"module": "CanonLaw.NonPenalBlindAudit", "name": "disp02_occult_apostasy_exercise_asymmetry"},
        ],
        "patch_theorems": [
            {"module": "CanonLaw.AmendmentDossierV3", "name": "proposal24_repairs_occult_ordination_reservation_and_exercise_asymmetry"},
            {"module": "CanonLaw.AmendmentDossierV3", "name": "proposal24_universal_diaspora_parity_and_patriarchal_preservation"},
        ],
        "zero_regression_note": "Strictly preserves CCEO c. 767 §2 Patriarchal territorial dispensation power (including over homicide/abortion and judicial-forum facts), preserves CCEO c. 767 §3 confessor urgent dispensation, and leaves CCEO c. 768 homicide-omission invalidity invariant.",
    },
    {
        "id": "AP-5.4",
        "proposal_number": 25,
        "tier": "tier5_nonpenal_governance_dispensation",
        "tier_label": "Tier 5 — Non-Penal Governance & Dispensation Harmonization",
        "code": "BOTH",
        "canon_ref": "CIC c. 1263 & CCEO c. 1012 §1",
        "primary_canon_num": 1263,
        "secondary_canon_nums": [1012],
        "title": "Harmonize Orthogonal Two-Way Diocesan/Eparchial Taxation Validity Flip While Preserving Stipend Immunity and CCEO c. 934",
        "defect_kind": "orthogonal_two_way_taxation_validity_flip",
        "origin_reform": "1983 CIC c. 1263 (consultative dual councils) vs. 1990 CCEO c. 1012 §1 (binding finance consent, omitting presbyteral council)",
        "affected_crossrefs": [
            {
                "source": "CIC c. 1263 & CCEO c. 1012 §1",
                "stale_target": "CIC 'auditis' dual councils without Mass-stipend bar vs. CCEO 'de consensu' finance council alone without presbyteral council",
                "restored_target": "Binding finance-council consent ('de consensu consilii a rebus oeconomicis'), mandatory presbyteral-council hearing ('audito consilio presbyterali'), and categorical Mass / Divine Liturgy stipend immunity in BOTH Codes",
                "broken_structural_item": False,
                "drift_effect": "Produces a complete two-way orthogonal validity flip (GOV-01): a finance-council veto invalidates an eparchial tax in CCEO while remaining valid in CIC, whereas omitting the presbyteral council invalidates a diocesan tax in CIC while remaining valid in CCEO.",
            }
        ],
        "textus_vigens": (
            "CIC c. 1263: Ius est Episcopo dioecesano, auditis consilio a rebus oeconomicis et "
            "consilio presbyterali, pro dioecesis necessitatibus, personis iuridicis publicis suo "
            "regimini subiectis moderatum tributum, earum redditibus proportionatum, imponendi; ... "
            "[CCEO c. 1012 § 1: Ius est Episcopo eparchiali, quatenus hoc necessarium est ad bonum "
            "eparchiae, de consensu consilii a rebus oeconomicis imponendi personis iuridicis sibi "
            "subditis tributa uniuscuiusque personae reditibus proportionata; nullum vero tributum "
            "imponi potest super oblationibus receptis occasione celebrationis Divinae Liturgiae.]"
        ),
        "textus_emendatus": (
            "CIC c. 1263: Ius est Episcopo dioecesano, de consensu consilii a rebus oeconomicis et "
            "audito consilio presbyterali, pro dioecesis necessitatibus, personis iuridicis publicis "
            "suo regimini subiectis moderatum tributum, earum redditibus proportionatum, imponendi; "
            "nullum vero tributum imponi potest super stipibus occasione celebrationis Missae "
            "oblatis; ... [CCEO c. 1012 § 1: Ius est Episcopo eparchiali, quatenus hoc necessarium "
            "est ad bonum eparchiae, de consensu consilii a rebus oeconomicis et audito consilio "
            "presbyterali, imponendi personis iuridicis sibi subditis tributa uniuscuiusque personae "
            "reditibus proportionata; nullum vero tributum imponi potest super oblationibus receptis "
            "occasione celebrationis Divinae Liturgiae.]"
        ),
        "jcd_rationale": (
            "Comparative SMT auditing of non-penal governance validity rules proves that CIC c. 1263 "
            "and CCEO c. 1012 §1 flip validity in BOTH directions (GOV-01): CIC requires only "
            "consultation ('auditis') of both the finance council and presbyteral council, whereas "
            "CCEO requires binding consent ('de consensu') of the finance council and protects Divine "
            "Liturgy offerings yet omits the presbyteral council entirely. Harmonizing both canons "
            "upward to adopt the strongest safeguard of each Code—binding finance-council consent, "
            "mandatory presbyteral-council consultation, and categorical immunity of Eucharistic "
            "offerings—eliminates both directions of the validity flip across all 16 Boolean states, "
            "leaves CCEO c. 1012 §2 (particular-law governance of physical-person taxation) intact, "
            "and preserves all Eastern synodal consultation protections of CCEO c. 934."
        ),
        "witness_theorems": [
            {"module": "CanonLaw.NonPenalBlindAudit", "name": "gov01_taxation_orthogonal_two_way_validity_flip"},
        ],
        "patch_theorems": [
            {"module": "CanonLaw.AmendmentDossierV3", "name": "proposal25_repairs_taxation_orthogonal_two_way_validity_flip"},
            {"module": "CanonLaw.AmendmentDossierV3", "name": "proposal25_universal_dual_code_taxation_parity_and_safeguards"},
        ],
        "zero_regression_note": "Strictly preserves CCEO c. 1012 §1 Divine Liturgy offering immunity (extended reciprocally to Latin Mass stipends), preserves CCEO c. 1012 §2 particular-law autonomy, and leaves CCEO c. 934 synodal consultation safeguards and all four non-penal safety floors (SAFE-01 through SAFE-04) intact.",
    },
    # -------------------------------------------------------------------------
    # TIER 6: CONSECRATED LIFE & PROCESSUAL HARMONIZATION (3 PROPOSALS)
    # Proposals #26–#28 certified in CanonLaw.AmendmentDossierV4
    # -------------------------------------------------------------------------
    {
        "id": "AP-6.1",
        "proposal_number": 26,
        "tier": "tier6_consecrated_processual",
        "tier_label": "Tier 6 — Consecrated Life & Processual Harmonization",
        "code": "CCEO",
        "canon_ref": "CCEO c. 552 §3 (governing CCEO cc. 499, 562 §3)",
        "primary_canon_num": 552,
        "secondary_canon_nums": [499, 562],
        "title": "Close 2023 Expedit ut Iura Temporary-Vow Dismissal Recourse Split (15 Days -> 30 Days)",
        "defect_kind": "expedit_ut_iura_temporary_vow_recourse_split",
        "origin_reform": "Expedit ut iura (Apr 2, 2023) amending CIC c. 700 & CCEO c. 501 §2 while leaving CCEO c. 552 §3 unamended",
        "affected_crossrefs": [
            {
                "source": "CCEO c. 552 §3 (incorporated by cc. 499, 562 §3)",
                "stale_target": "silent on time limit (defaulting to CCEO c. 1001 §1's 15-day window instead of c. 501 §2's 30-day window)",
                "restored_target": "explicit 30-day suspensive recourse deadline ('intra triginta dies a recepta notificatione') with mandatory notice of recourse right, matching CIC c. 700 & CCEO c. 501 §2",
                "broken_structural_item": False,
                "drift_effect": "While 2023 Expedit ut iura harmonized dismissal recourse at 30 days for CIC c. 700 (all professed) and CCEO c. 501 §2 / c. 553 (perpetually professed), temporarily professed Eastern religious governed by CCEO c. 552 §3 default to CCEO c. 1001 §1's 15-day limit—barring recourse across days 16..30.",
            }
        ],
        "textus_vigens": (
            "Can. 552 - § 3. Recursus contra decretum dimissionis effectum suspensivum habet. "
            "[cf. Can. 499: ... secundum can. 552, §§ 2 et 3 ...; Can. 562 - § 3: ... sodalis "
            "temporarie cooptatus vero dimittitur ad normam can. 552.]"
        ),
        "textus_emendatus": (
            "Can. 552 - § 3. Sodalis adversus decretum dimissionis intra triginta dies a recepta "
            "notificatione recursum cum effectu suspensivo interponere potest; decretum vero, ut "
            "valeat, ius recurrendi indicare debet. [Quae norma viget etiam pro cann. 499 et 562, § 3.]"
        ),
        "jcd_rationale": (
            "On April 2, 2023, the motu proprio Expedit ut iura extended dismissal recourse from 10 "
            "and 15 days to a uniform 30-day suspensive period in CIC c. 700 (applying to both "
            "temporarily and perpetually professed religious) and CCEO c. 501 §2 (incorporated into "
            "orders/congregations by c. 553 and societies by c. 562 §3 for perpetually professed "
            "members). However, temporarily professed Eastern religious remain governed by CCEO "
            "c. 552 §3 (incorporated by c. 499 for monasteries and c. 562 §3 for societies), which "
            "specifies no deadline and therefore defaults to the 15-day rule of CCEO c. 1001 §1. "
            "Z3 optimization isolates the exact divergence band: days 16..30. Codifying the 30-day "
            "suspensive recourse period and mandatory notice clause directly in CCEO c. 552 §3 "
            "achieves universal 30-day parity across both Codes while leaving CCEO c. 501 §2's "
            "perpetual-vow judicial trial right and c. 547 §3 mental-incapacity bar intact."
        ),
        "witness_theorems": [
            {"module": "CanonLaw.ConsecratedAndProcessualAudit", "name": "consec02_witness_expedit_temp_vow_30d_vs_15d_split"},
            {"module": "CanonLaw.ConsecratedAndProcessualAudit", "name": "consec02_universal_temp_vow_divergence_band_16_to_30"},
        ],
        "patch_theorems": [
            {"module": "CanonLaw.AmendmentDossierV4", "name": "proposal26_repairs_temp_vow_expedit_days_16_to_30"},
            {"module": "CanonLaw.AmendmentDossierV4", "name": "proposal26_universal_30d_recourse_parity_and_zero_regression"},
        ],
        "zero_regression_note": "Preserves 30-day perpetual-vow parity (CCEO c. 501 §2 / c. 553), preserves the Eastern perpetual-vow judicial penal trial option (c. 501 §2), and preserves temporary-vow mental-incapacity protection (c. 547 §3).",
    },
    {
        "id": "AP-6.2",
        "proposal_number": 27,
        "tier": "tier6_consecrated_processual",
        "tier_label": "Tier 6 — Consecrated Life & Processual Harmonization",
        "code": "CCEO",
        "canon_ref": "CCEO c. 1315 (adding § 3)",
        "primary_canon_num": 1315,
        "secondary_canon_nums": [],
        "title": "Insert Express Withheld-Sentence-Copy Appeal Prosecution Tolling Clause Matching CIC c. 1634 §2",
        "defect_kind": "cceo_appeal_prosecution_withheld_copy_tolling_omission",
        "origin_reform": "1990 CCEO c. 1315 omitting 1983 CIC c. 1634 §2 ('interim termini non decurrunt')",
        "affected_crossrefs": [
            {
                "source": "CCEO c. 1315 vs. CIC c. 1634 §2",
                "stale_target": "CCEO c. 1315 §§1–2 omits any statutory tolling clause when the lower tribunal withholds the sentence copy",
                "restored_target": "CCEO c. 1315 §3 ('Quod si pars exemplar impugnatae sententiae intra utile tempus a tribunali a quo obtinere nequeat, interim termini non decurrunt ...')",
                "broken_structural_item": False,
                "drift_effect": "While CIC c. 1634 §2 expressly suspends the 1-month appeal prosecution period when the lower tribunal fails to furnish the sentence copy, CCEO c. 1315 copied only §§1 and 3—exposing Eastern appellants to peremptory forfeiture on day 31 despite tribunal delay.",
            }
        ],
        "textus_vigens": (
            "Can. 1315 - § 1. Ad prosequendam appellationem requiritur et sufficit, ut pars "
            "ministerium iudicis superioris invocet ad impugnatae sententiae emendationem adiuncto "
            "exemplari huius sententiae et indicatis appellationis rationibus. § 2. Interea iudex, "
            "a quo sententia lata est, debet actorum exemplar fide facta a notario de eius "
            "authenticitate ad tribunal superius mittere; si acta scripta sunt lingua tribunali "
            "appellationis ignota, vertantur in aliam eidem tribunali cognitam cautelis adhibitis, "
            "ut de fideli versione constet."
        ),
        "textus_emendatus": (
            "Can. 1315 - § 1. Ad prosequendam appellationem requiritur et sufficit, ut pars "
            "ministerium iudicis superioris invocet ad impugnatae sententiae emendationem adiuncto "
            "exemplari huius sententiae et indicatis appellationis rationibus. § 2. Interea iudex, "
            "a quo sententia lata est, debet actorum exemplar fide facta a notario de eius "
            "authenticitate ad tribunal superius mittere; si acta scripta sunt lingua tribunali "
            "appellationis ignota, vertantur in aliam eidem tribunali cognitam cautelis adhibitis, "
            "ut de fideli versione constet. § 3. Quod si pars exemplar impugnatae sententiae intra "
            "utile tempus a tribunali a quo obtinere nequeat, interim termini non decurrunt, et "
            "impedimentum significandum est iudici appellationis, qui iudicem a quo praecepto "
            "obstringat officio suo quam primum satisfaciendi."
        ),
        "jcd_rationale": (
            "Automated 710-canon processual auditing isolated exact delta = 3 in tempus utile "
            "clauses across CIC Book VII (14 canons) and CCEO (11 canons): alongside the "
            "well-known administrative recourse differences (CIC cc. 1734, 1737 vs. CCEO cc. 999, "
            "1001), CCEO c. 1315 omitted CIC c. 1634 §2's express statutory tolling rule when the "
            "tribunal a quo fails to deliver a copy of the impugned sentence within the 1-month "
            "prosecution window. Appending the exact CIC c. 1634 §2 safeguard as a new § 3 "
            "(leaving existing § 1 and § 2—including § 2's Eastern language-translation authenticity "
            "norm—unnumbered and untouched) eliminates day-31 forfeiture with zero pointer drift."
        ),
        "witness_theorems": [
            {"module": "CanonLaw.ConsecratedAndProcessualAudit", "name": "proc03_witness_appeal_prosecution_tolling_omission_c1315"},
            {"module": "CanonLaw.ConsecratedAndProcessualAudit", "name": "proc03_universal_cic_c1634_2_tolls_when_copy_withheld"},
        ],
        "patch_theorems": [
            {"module": "CanonLaw.AmendmentDossierV4", "name": "proposal27_repairs_appeal_prosecution_withheld_copy_tolling"},
            {"module": "CanonLaw.AmendmentDossierV4", "name": "proposal27_universal_prosecution_parity_and_zero_regression"},
        ],
        "zero_regression_note": "Strictly preserves the 1-month prosecution peremptory bar whenever the sentence copy is timely furnished, preserves existing c. 1315 §2 numbering and translation-authenticity rules, and leaves 15-useful-day appeal interposition (c. 1311 §1) untouched.",
    },
    {
        "id": "AP-6.3",
        "proposal_number": 28,
        "tier": "tier6_consecrated_processual",
        "tier_label": "Tier 6 — Consecrated Life & Processual Harmonization",
        "code": "CCEO",
        "canon_ref": "CCEO cc. 497 §§1, 3, 551",
        "primary_canon_num": 497,
        "secondary_canon_nums": [551],
        "title": "Harmonize 2019 Communis Vita 12-Month Illegitimate-Absence Dismissal Ground Into CCEO While Safeguarding Secular Institutes and Eastern Monastic Traditions",
        "defect_kind": "communis_vita_2019_unilateral_latin_scope_split",
        "origin_reform": "Communis Vita (Mar 19, 2019) amending CIC cc. 694 §1 n. 3° & 729 without a parallel CCEO amendment",
        "affected_crossrefs": [
            {
                "source": "CCEO cc. 497 §§1, 3, 551 vs. CIC cc. 694 §1 n. 3°, 729",
                "stale_target": "CCEO c. 497 §1 lists only nn. 1°–2° (omitting 12-month continuous illegitimate absence + irreperibility)",
                "restored_target": "CCEO c. 497 §1 n. 3° & §3 (with immediate-authority confirmation and express c. 568 secular-institute carve-out in c. 551)",
                "broken_structural_item": False,
                "drift_effect": "2019 Communis Vita added 12 continuous months of illegitimate absence + irreperibility to CIC c. 694 §1 n. 3° (excluding secular institutes via c. 729), leaving Eastern monasteries, orders, and congregations without an equivalent ipso iure mechanism for irreperible absent members.",
            }
        ],
        "textus_vigens": (
            "Can. 497 - § 1. Ipso iure dimissus a monasterio habendus est sodalis qui: 1° fidem "
            "catholicam publice abiecit; 2° matrimonium celebravit vel etiam civiliter tantum "
            "attentavit. § 2. His in casibus Superior monasterii sui iuris consulto suo consilio "
            "sine mora collectis probationibus declarationem facti emittat, ut iuridice constet de "
            "dimissione, atque quam primum de re auctoritatem, cui monasterium immediate subiectum "
            "est, certiorem faciat. [Can. 551 - Quae de dimissione vel de eiectione in cann. 497 et "
            "498 praescribuntur, valent etiam de sodalibus ordinum vel congregationum; ...]"
        ),
        "textus_emendatus": (
            "Can. 497 - § 1. Ipso iure dimissus a monasterio habendus est sodalis qui: 1° fidem "
            "catholicam publice abiecit; 2° matrimonium celebravit vel etiam civiliter tantum "
            "attentavit; 3° a monasterio illegitime absens fuerit duodecim continuos menses, prae "
            "oculis habita eiusdem sodalis irreperibilitate. § 2. His in casibus Superior "
            "monasterii sui iuris consulto suo consilio sine mora collectis probationibus "
            "declarationem facti emittat, ut iuridice constet de dimissione, atque quam primum de "
            "re auctoritatem, cui monasterium immediate subiectum est, certiorem faciat. § 3. In "
            "casu de quo in § 1, n. 3, talis declaratio, ut iuridice constet, ab auctoritate, cui "
            "monasterium immediate subiectum est, confirmari debet, salvis praescriptis cann. 491, "
            "493 et 547, § 3. [Can. 551 - Quae de dimissione vel de eiectione in cann. 497 et 498 "
            "praescribuntur, valent etiam de sodalibus ordinum vel congregationum, exclusis "
            "institutis saecularibus de quibus in can. 568; in casu can. 497, § 1, n. 3 declaratio "
            "confirmari debet ab auctoritate, cui ordo vel congregatio immediate subiectus est.]"
        ),
        "jcd_rationale": (
            "In 2019, the motu proprio Communis Vita resolved a major pastoral difficulty for Latin "
            "religious institutes by adding CIC c. 694 §1 n. 3° (12 continuous months of illegitimate "
            "absence with irreperibility, confirmed by the Holy See or Diocesan Bishop per §3) while "
            "expressly excluding secular institutes under c. 729. No parallel enactment was issued "
            "for CCEO cc. 497 §1 and 551, leaving Eastern monasteries and religious institutes "
            "unable to resolve prolonged untraceable absences without a full formal dismissal "
            "proceeding. Adopting n. 3° with confirmation by the immediate Eastern authority "
            "(Eparchial Bishop, Patriarch, or Apostolic See per cc. 435–438, 505), expressly excluding "
            "secular institutes (c. 568), and preserving cc. 491, 493, and 547 §3 achieves full "
            "dual-code parity while honoring Eastern hierarchical autonomy and monastic traditions."
        ),
        "witness_theorems": [
            {"module": "CanonLaw.ConsecratedAndProcessualAudit", "name": "consec01_witness_communis_vita_12mo_split"},
            {"module": "CanonLaw.ConsecratedAndProcessualAudit", "name": "consec01_universal_communis_vita_non_secular_split"},
        ],
        "patch_theorems": [
            {"module": "CanonLaw.AmendmentDossierV4", "name": "proposal28_repairs_communis_vita_12mo_absence_split"},
            {"module": "CanonLaw.AmendmentDossierV4", "name": "proposal28_universal_communis_vita_parity_and_safeguards"},
        ],
        "zero_regression_note": "Strictly excludes secular institutes (CCEO c. 568, matching CIC c. 729), preserves immediate Eastern authority confirmation (Eparchial Bishop / Patriarch / Apostolic See), preserves Eastern monastic traditions (CCEO cc. 491, 493), and preserves mental-incapacity protection (CCEO c. 547 §3).",
    },
    # -------------------------------------------------------------------------
    # TIER 7: SACRAMENTS & TEMPORAL GOODS FINAL HARMONIZATION (2 PROPOSALS)
    # Proposals #29–#30 certified in CanonLaw.AmendmentDossierV5
    # -------------------------------------------------------------------------
    {
        "id": "AP-7.1",
        "proposal_number": 29,
        "tier": "tier7_sacraments_temporal_final",
        "tier_label": "Tier 7 — Sacraments & Temporal Goods Final Harmonization",
        "code": "CIC",
        "canon_ref": "2022 CIC c. 1308 §§1, 4 (aligned with 2022 CCEO c. 1052 §§1, 5)",
        "primary_canon_num": 1308,
        "secondary_canon_nums": [1052],
        "title": "Harmonize Post-2022 Competentias Art. 9 Clerical Religious Superior Mass-Reduction Competence With Anti-Subdelegation Guard",
        "defect_kind": "post_2022_competentias_art9_religious_superior_split",
        "origin_reform": "Competentias quasdam decernere Art. 9 (Feb 11, 2022) revising CIC c. 1308 §§1, 4 vs. CCEO c. 1052 §§1, 5",
        "affected_crossrefs": [
            {
                "source": "2022 CIC c. 1308 §§1, 4 vs. 2022 CCEO c. 1052 §§1, 5",
                "stale_target": "supremo Moderatori instituti vitae consecratae vel societatis vitae apostolicae clericalium (barring provincial Major Superiors)",
                "restored_target": "Superiori maiori instituti vitae consecratae vel societatis vitae apostolicae clericalium, omni subdelegatione exclusa (matching 2022 CCEO c. 1052 §§1, 5)",
                "broken_structural_item": False,
                "drift_effect": "Following 2022 Competentias quasdam decernere Art. 9, a provincial Major Superior of an Eastern clerical institute may reduce Divine Liturgy obligations (2022 CCEO c. 1052 §1), whereas a Latin provincial Major Superior cannot reduce Mass obligations (2022 CIC c. 1308 §§1, 4 restricts reduction to the Supreme Moderator alone).",
            }
        ],
        "textus_vigens": (
            "Can. 1308 — § 1. Reductio onerum Missarum, ex iusta tantum et necessaria causa "
            "facienda, reservatur Episcopo dioecesano et supremo Moderatori instituti vitae "
            "consecratae vel societatis vitae apostolicae clericalium. ... § 4. Iisdem "
            "facultatibus, de quibus in §§ 2 et 3, gaudet supremus Moderator instituti vitae "
            "consecratae vel societatis vitae apostolicae clericalium."
        ),
        "textus_emendatus": (
            "Can. 1308 — § 1. Reductio onerum Missarum, ex iusta tantum et necessaria causa "
            "facienda, reservatur Episcopo dioecesano et Superiori maiori instituti vitae "
            "consecratae vel societatis vitae apostolicae clericalium, omni subdelegatione "
            "exclusa. ... § 4. Iisdem facultatibus, de quibus in §§ 2 et 3, gaudet Superior "
            "maior instituti vitae consecratae vel societatis vitae apostolicae clericalium, "
            "omni subdelegatione exclusa."
        ),
        "jcd_rationale": (
            "Article 9 of the 2022 motu proprio Competentias quasdam decernere decentralized the "
            "reduction of Mass and Divine Liturgy obligations from the Apostolic See to local "
            "bishops and religious superiors across both Codes. Yet the twin promulgated texts "
            "diverged on superior rank (TEMP-02): 2022 CIC c. 1308 §§1, 4 empowered strictly the "
            "'supremus Moderator' (excluding provincial Major Superiors of large international "
            "clerical institutes), whereas 2022 CCEO c. 1052 §1 empowered any 'Superior Maior' "
            "paired with c. 1052 §5's explicit anti-subdelegation guard ('omni subdelegatione "
            "exclusa'). Harmonizing CIC c. 1308 §§1, 4 to 'Superiori maiori ..., omni "
            "subdelegatione exclusa' removes the post-2022 decentralization asymmetry while "
            "preserving Diocesan Bishop authority, the mandatory 'ex iusta tantum et necessaria "
            "causa' requirement, local-superior exclusion, and the imprescriptibility of Mass "
            "obligations (CIC c. 199 n. 5° / CCEO c. 1542 n. 5°)."
        ),
        "witness_theorems": [
            {"module": "CanonLaw.FinalBooksBlindAudit", "name": "temp02_competentias_2022_mass_reduction_superior_split"},
        ],
        "patch_theorems": [
            {"module": "CanonLaw.AmendmentDossierV5", "name": "proposal29_repairs_competentias_2022_superior_split"},
            {"module": "CanonLaw.AmendmentDossierV5", "name": "proposal29_universal_mass_reduction_parity_and_safeguards"},
        ],
        "zero_regression_note": "Strictly preserves Diocesan/Eparchial Bishop reduction authority, preserves local-superior exclusion and mandatory 'ex iusta tantum et necessaria causa', adopts CCEO c. 1052 §5's anti-subdelegation guard, and leaves SAFE-TEMP-01/02 completely invariant.",
    },
    {
        "id": "AP-7.2",
        "proposal_number": 30,
        "tier": "tier7_sacraments_temporal_final",
        "tier_label": "Tier 7 — Sacraments & Temporal Goods Final Harmonization",
        "code": "CCEO",
        "canon_ref": "CCEO c. 721 §1 (aligned with CIC c. 962 §1 & CCEO c. 1495)",
        "primary_canon_num": 721,
        "secondary_canon_nums": [1495],
        "title": "Insert Express Validity Term ('valide') in CCEO c. 721 §1 General Absolution Prerequisite Matching CIC c. 962 §1",
        "defect_kind": "general_absolution_explicit_valide_omission_c1495",
        "origin_reform": "1990 CCEO c. 721 §1 ('frui possit') vs. 1983 CIC c. 962 §1 ('valide fruatur')",
        "affected_crossrefs": [
            {
                "source": "CCEO c. 721 §1 vs. CIC c. 962 §1",
                "stale_target": "absolutione una simul pluribus data frui possit (omitting express 'valide' required by CCEO c. 1495)",
                "restored_target": "absolutione una simul pluribus data valide frui possit (matching CIC c. 962 §1 'valide fruatur')",
                "broken_structural_item": False,
                "drift_effect": "Because CCEO c. 1495 (like CIC c. 10) construes invalidating laws strictly to canons that expressly state nullity or incapacity, omitting 'valide' from CCEO c. 721 §1 creates an explicit-invalidity asymmetry against CIC c. 962 §1 for general absolution lacking a resolution to confess grave sins individually.",
            }
        ],
        "textus_vigens": (
            "Can. 721 - § 1. Ut christifidelis sacramentali absolutione una simul pluribus data "
            "frui possit, requiritur non solum, ut sit rite dispositus, sed etiam ut simul sibi "
            "proponat singillatim debito tempore confiteri peccata gravia, quae in praesens ita "
            "confiteri non potest."
        ),
        "textus_emendatus": (
            "Can. 721 - § 1. Ut christifidelis sacramentali absolutione una simul pluribus data "
            "valide frui possit, requiritur non solum, ut sit rite dispositus, sed etiam ut simul "
            "sibi proponat singillatim debito tempore confiteri peccata gravia, quae in praesens "
            "ita confiteri non potest."
        ),
        "jcd_rationale": (
            "Both Codes teach identically that valid reception of general sacramental absolution "
            "requires both proper disposition and the resolution to confess grave sins individually "
            "in due time. Yet while CIC c. 962 §1 expresses that condition with the explicit c. 10 "
            "invalidating adverb ('valide fruatur'), CCEO c. 721 §1 wrote only 'frui possit', "
            "omitting the express validity marker required by CCEO c. 1495 (SAC-02). Inserting the "
            "single word 'valide' ('valide frui possit') restores exact statutory validity parity "
            "with CIC c. 962 §1 without touching any authentic Eastern sacramental tradition "
            "(SAC-04: priest-only ordinary Baptism c. 677 §1, Eastern presbyteral Chrismation "
            "cc. 694–696, ordinary priestly blessing of the Oil of the Sick c. 741, reserved sins "
            "cc. 727–729, and personal-law Eucharistic fast c. 713 §2)."
        ),
        "witness_theorems": [
            {"module": "CanonLaw.FinalBooksBlindAudit", "name": "sac02_penance_general_absolution_and_worldwide_liceity_split"},
        ],
        "patch_theorems": [
            {"module": "CanonLaw.AmendmentDossierV5", "name": "proposal30_repairs_general_absolution_valide_omission"},
            {"module": "CanonLaw.AmendmentDossierV5", "name": "proposal30_universal_general_absolution_parity_and_eastern_preservation"},
        ],
        "zero_regression_note": "Strictly preserves all quarantined Eastern sacramental traditions (SAC-04: CCEO cc. 677 §1, 694–696, 713 §2, 727–729, 738, 741), all 12 preserved Eastern traditions (0 overlap), and universal Penance/Anointing/Orders validity floors (SAFE-SAC-01/02).",
    },
]


# =============================================================================
# PRESERVED INTENTIONAL EASTERN TRADITIONS (EXPLICIT NON-AMENDMENT EXCLUSIONS)
# Ensures zero overreach against authentic Eastern Catholic ecclesiology.
# =============================================================================

PRESERVED_EASTERN_TRADITIONS: List[Dict[str, Any]] = [
    {
        "id": "ET-01",
        "cceo_canon_num": 1408,
        "canon_ref": "CCEO c. 1408",
        "title": "Absence of Latae Sententiae Penalties (Ferendae Sententiae Only)",
        "rationale": "Foundational Eastern canonical principle that no canonical penalty binds prior to judicial sentence or administrative decree; intentionally retained by Vocare Peccatores.",
        "lean_theorem": "CanonLaw.VocarePeccatoresAudit.z3_replay_diff3_zero_latae_sententiae",
    },
    {
        "id": "ET-02",
        "cceo_canon_num": 1431,
        "canon_ref": "CCEO cc. 1431, 1434",
        "title": "Minor vs. Major Excommunication Architecture (Without Latin Interdict)",
        "rationale": "Ancient Eastern penitential distinction between minor excommunication (deprivation of Divine Eucharist) and major excommunication.",
        "lean_theorem": "CanonLaw.VocarePeccatoresAudit.z3_replay_diff4_minor_excomm_vs_interdict",
    },
    {
        "id": "ET-03",
        "cceo_canon_num": 1423,
        "canon_ref": "CCEO c. 1423 §1",
        "title": "Three-Tier Patriarchal / Major Archiepiscopal Synodal Reservation",
        "rationale": "Reflects patriarchal synodal governance of Churches sui iuris between Eparchial Bishop and Apostolic See.",
        "lean_theorem": "CanonLaw.VocarePeccatoresAudit.z3_replay_diff4_patriarchal_synod_reservation",
    },
    {
        "id": "ET-04",
        "cceo_canon_num": 1402,
        "canon_ref": "CCEO cc. 1402 §3, 1409 §2",
        "title": "Stricter Judicial-Trial Preference & Extrajudicial Decree Penalty Ceiling",
        "rationale": "Deliberate Eastern procedural safeguard requiring full penal trials for major excommunication, suspension > 1 year, and office/title privation; re-affirmed in Vocare Peccatores Arts. 1 & 4.",
        "lean_theorem": "CanonLaw.VocarePeccatoresAudit.z3_replay_diff3_extrajudicial_decree_ceiling",
    },
    {
        "id": "ET-05",
        "cceo_canon_num": 1403,
        "canon_ref": "CCEO c. 1403 §§1–2",
        "title": "Hierarch Pre-Trial Abstention Upon Spontaneous External Confession",
        "rationale": "Distinctive Eastern pastoral mercy allowing a Hierarch (after hearing the Promoter of Justice) to abstain from penal prosecution upon unaccused spontaneous repentance and repair.",
        "lean_theorem": "CanonLaw.VocarePeccatoresAudit.z3_replay_diff3_pre_trial_spontaneous_abstention",
    },
    {
        "id": "ET-06",
        "cceo_canon_num": 1410,
        "canon_ref": "CCEO c. 1410",
        "title": "Deposed Married Cleric Family Social Security & Healthcare Guarantee",
        "rationale": "Reflects authentic Eastern discipline of married presbyters and deacons; newly expanded by Vocare Peccatores Art. 5.",
        "lean_theorem": "CanonLaw.VocarePeccatoresAudit.z3_replay_diff5_married_cleric_family_protection",
    },
    {
        "id": "ET-07",
        "cceo_canon_num": 1415,
        "canon_ref": "CCEO c. 1415",
        "title": "Prudential Judicial Abstention on Mitigating Circumstances",
        "rationale": "Eastern reliance on canonical doctrine and judicial oikonomia to abstain completely from penalty when better reform is foreseen.",
        "lean_theorem": "CanonLaw.VocarePeccatoresAudit.z3_replay_diff2_mitigation_abstention",
    },
    {
        "id": "ET-08",
        "cceo_canon_num": 1467,
        "canon_ref": "CCEO Title XXVII (No CIC c. 1399 Equivalent)",
        "title": "Strict Penal Legality (Nulla Poena Sine Lege) Without General Penal Clause",
        "rationale": "CCEO intentionally omits any Eastern equivalent to CIC c. 1399, requiring an express statutory delict or prior penal precept (c. 1406 §2).",
        "lean_theorem": "CanonLaw.VocarePeccatoresAudit.z3_replay_diff5_strict_legality_no_c1399",
    },
    {
        "id": "ET-09",
        "cceo_canon_num": 710,
        "canon_ref": "CCEO c. 710",
        "title": "Infant Admission to the Divine Eucharist Immediately After Baptism & Chrismation",
        "rationale": "Unbroken Eastern liturgical unity of Christian initiation (contrasting with Latin age-of-reason discipline in CIC c. 913).",
        "lean_theorem": "CanonLaw.EasternCodeCore.cceo_infant_eucharist_no_age_prerequisite",
    },
    {
        "id": "ET-10",
        "cceo_canon_num": 1063,
        "canon_ref": "CCEO c. 1063",
        "title": "Patriarchal Ordinary Tribunal Third-Instance Judicial Autonomy",
        "rationale": "Eastern patriarchal synodal appellate autonomy inside patriarchal territory.",
        "lean_theorem": "CanonLaw.EasternCodeCore.third_instance_inside_patriarchal_territory_universal",
    },
    {
        "id": "ET-11",
        "cceo_canon_num": 1036,
        "canon_ref": "CCEO c. 1036 §3",
        "title": "Patriarchal Double-Maximum-Sum Temporal Goods Alienation Competence",
        "rationale": "Distinctive Eastern patriarchal patrimony competence up to double the Synodal maximum sum before Apostolic See recourse.",
        "lean_theorem": "CanonLaw.EasternCodeCore.patriarchal_autonomous_band_universal_exact",
    },
    {
        "id": "ET-12",
        "cceo_canon_num": 811,
        "canon_ref": "CCEO cc. 809 §1, 811 §1, 826",
        "title": "Eastern-Specific Matrimonial Impediments & Unconditional Consent Discipline",
        "rationale": "Second-degree collateral affinity (c. 809 §1), spiritual relationship (c. 811 §1), and categorical prohibition of conditioned marriage (c. 826) express authentic Eastern theology (handled via inter-ritual pastoral coordination, not unilateral abolition).",
        "lean_theorem": "CanonLaw.CrossCodeHunter.huntLiveCrossCodeConflicts_exact_count",
    },
]


def _verify_all_lean_theorems() -> Dict[str, int]:
    """Strictly assert that EVERY cited witness, patch, Eastern-tradition, web-lag, and
    certificate-module theorem exists as a declared theorem in its named `CanonLaw/*.lean`
    module (read-only verification; never overwrites any `.lean` file)."""
    module_theorems: Dict[str, set] = {}
    for fname in sorted(os.listdir(CANONLAW_DIR)):
        if not fname.endswith(".lean"):
            continue
        mod = "CanonLaw." + fname[:-5]
        with open(os.path.join(CANONLAW_DIR, fname), encoding="utf-8") as f:
            src = f.read()
        module_theorems[mod] = set(re.findall(r"^(?:theorem|lemma)\s+([A-Za-z0-9_]+)", src, re.M))

    checked_refs = 0
    for p in PROPOSALS:
        for group in ("witness_theorems", "patch_theorems"):
            for ref in p[group]:
                mod = ref["module"]
                name = ref["name"]
                assert mod in module_theorems, f"Missing Lean module {mod} referenced by {p['id']}"
                assert name in module_theorems[mod], (
                    f"Missing theorem {mod}.{name} referenced by {p['id']}!"
                )
                checked_refs += 1

    verified_et = 0
    for et in PRESERVED_EASTERN_TRADITIONS:
        full = et["lean_theorem"]
        mod, name = full.rsplit(".", 1)
        assert mod in module_theorems, f"Missing Eastern tradition module {mod}"
        assert name in module_theorems[mod], f"Missing Eastern tradition theorem {full}"
        verified_et += 1

    # Also verify FullCorpusAudit, ConsecratedAndProcessualAudit, & FinalBooksBlindAudit web-lag theorems and V1-V5 certificates
    assert "vatican_web_edition_lag_exact_counts" in module_theorems["CanonLaw.FullCorpusAudit"]
    assert "consec05_competentias_2022_eight_consecrated_web_lags" in module_theorems[
        "CanonLaw.ConsecratedAndProcessualAudit"
    ]
    assert "web_edition_currency_new_1998_lag_and_deduplicated_2022_lags" in module_theorems[
        "CanonLaw.FinalBooksBlindAudit"
    ]
    assert "teach03_deacon_homily_and_ad_tuendam_fidem_lag" in module_theorems[
        "CanonLaw.FinalBooksBlindAudit"
    ]
    for mod, thm in (
        ("CanonLaw.AmendmentDossier", "dossier_exact_tier_counts"),
        ("CanonLaw.AmendmentDossier", "zero_overlap_with_preserved_eastern_traditions"),
        ("CanonLaw.AmendmentDossierV2", "dossier_v2_exact_inventory"),
        ("CanonLaw.AmendmentDossierV2", "dossier_v2_zero_overlap_with_preserved_eastern_traditions"),
        ("CanonLaw.AmendmentDossierV2", "v2_patches_preserve_all_universal_safety_floors"),
        ("CanonLaw.AmendmentDossierV3", "dossier_v3_exact_inventory"),
        ("CanonLaw.AmendmentDossierV3", "dossier_v3_all_substantive_and_nonempty"),
        ("CanonLaw.AmendmentDossierV3", "dossier_v3_zero_overlap_with_preserved_eastern_traditions"),
        ("CanonLaw.AmendmentDossierV3", "v3_patches_preserve_all_four_nonpenal_safety_floors"),
        ("CanonLaw.AmendmentDossierV4", "dossier_v4_exact_inventory"),
        ("CanonLaw.AmendmentDossierV4", "dossier_v4_all_substantive_and_nonempty"),
        ("CanonLaw.AmendmentDossierV4", "dossier_v4_zero_overlap_with_preserved_eastern_traditions"),
        ("CanonLaw.AmendmentDossierV4", "v4_patches_preserve_all_six_consecrated_and_processual_safety_floors"),
        ("CanonLaw.AmendmentDossierV5", "dossier_v5_exact_inventory"),
        ("CanonLaw.AmendmentDossierV5", "dossier_v5_all_substantive_and_nonempty"),
        ("CanonLaw.AmendmentDossierV5", "dossier_v5_zero_overlap_with_preserved_eastern_traditions"),
        ("CanonLaw.AmendmentDossierV5", "v5_patches_preserve_sac04_and_all_sacramental_temporal_safety_floors"),
    ):
        assert mod in module_theorems and thm in module_theorems[mod], (
            f"Missing certificate theorem {mod}.{thm}!"
        )

    return {
        "proposal_theorem_refs_verified": checked_refs,
        "preserved_eastern_refs_verified": verified_et,
    }


CONSECRATED_LIFE_WEB_LAG_IDS = {
    "WL-06", "WL-07", "WL-08", "WL-12", "WL-13", "WL-14", "WL-15", "WL-16"
}
FINAL_BOOKS_COMPETENTIAS_WEB_LAG_IDS = {
    "WL-09", "WL-10", "WL-11", "WL-17", "WL-18"
}


def _load_web_edition_lags() -> List[Dict[str, Any]]:
    """Read the 19 verified deduplicated vatican.va web edition lag checkpoints (39 unique
    canons: 10 CIC + 29 CCEO) directly from tools/crossref_audit_report.json (38 baseline
    canons across WL-01..WL-18) plus tools/sacraments_teaching_temporal_report.json (1 newly
    discovered 1998 Ad Tuendam Fidem Art. 3 lag on CCEO c. 598 §2 as WL-19), annotating
    independently re-confirmed subsets with zero double-counting."""
    report_path = os.path.join(TOOLS_DIR, "crossref_audit_report.json")
    with open(report_path, encoding="utf-8") as f:
        cr = json.load(f)

    final_books_path = os.path.join(TOOLS_DIR, "sacraments_teaching_temporal_report.json")
    with open(final_books_path, encoding="utf-8") as f:
        fb = json.load(f)

    lags = []
    seen_scopes = set()
    idx = 1
    for cp in cr["detector_c_edition_currency"]["checkpoints"]:
        if not cp.get("is_current_on_vatican_va", True):
            wl_id = f"WL-{idx:02d}"
            scope_key = (cp["code"], cp["canon_scope"])
            assert scope_key not in seen_scopes, f"Duplicate web lag scope {scope_key}!"
            seen_scopes.add(scope_key)
            entry: Dict[str, Any] = {
                "id": wl_id,
                "code": cp["code"],
                "enactment_year": cp["enactment_year"],
                "enactment": cp["enactment"],
                "canon_scope": cp["canon_scope"],
                "canon_count": cp["canon_count"],
                "maintenance_category": "vatican_web_publishing_sync_only",
                "evidence_note": cp["evidence_note"],
            }
            if wl_id in CONSECRATED_LIFE_WEB_LAG_IDS:
                entry["consecrated_life_cross_check_theorem"] = (
                    "CanonLaw.ConsecratedAndProcessualAudit.consec05_competentias_2022_eight_consecrated_web_lags"
                )
            if wl_id in FINAL_BOOKS_COMPETENTIAS_WEB_LAG_IDS:
                entry["final_books_cross_check_theorem"] = (
                    "CanonLaw.FinalBooksBlindAudit.web_edition_currency_new_1998_lag_and_deduplicated_2022_lags"
                )
            lags.append(entry)
            idx += 1

    # Fold newly discovered non-duplicate lags from FinalBooksBlindAudit (WL-19: CCEO c. 598 §2)
    new_lags = fb["web_edition_currency"]["newly_discovered_non_duplicate_lags"]
    assert len(new_lags) == 1, f"Expected 1 newly discovered non-duplicate lag, got {len(new_lags)}"
    for nl in new_lags:
        wl_id = f"WL-{idx:02d}"
        canon_scope = f"CCEO c. {nl['canon']} §2" if nl["code"] == "CCEO" and nl["canon"] == 598 else f"{nl['code']} c. {nl['canon']}"
        scope_key = (nl["code"], canon_scope)
        assert scope_key not in seen_scopes, f"Duplicate newly discovered web lag {scope_key}!"
        seen_scopes.add(scope_key)
        lags.append({
            "id": wl_id,
            "code": nl["code"],
            "enactment_year": 1998,
            "enactment": "Ad Tuendam Fidem (Art. 3)",
            "canon_scope": canon_scope,
            "canon_count": 1,
            "maintenance_category": "vatican_web_publishing_sync_only",
            "evidence_note": (
                "cceo_part2_la.html completely omits CCEO c. 598 §2 ('Firmiter etiam amplectenda "
                "ac retinenda sunt...') added by 1998 Ad Tuendam Fidem Art. 3 (missing since May 1998 while "
                "CIC c. 750 §2 and CCEO c. 1436 §2 were updated)"
            ),
            "source_lag_id": nl["id"],
            "final_books_cross_check_theorem": (
                "CanonLaw.FinalBooksBlindAudit.web_edition_currency_new_1998_lag_and_deduplicated_2022_lags"
            ),
        })
        idx += 1

    total_canons = sum(x["canon_count"] for x in lags)
    cic_canons = sum(x["canon_count"] for x in lags if x["code"] == "CIC")
    cceo_canons = sum(x["canon_count"] for x in lags if x["code"] == "CCEO")
    consec_subset = sum(x["canon_count"] for x in lags if x["id"] in CONSECRATED_LIFE_WEB_LAG_IDS)
    fb_subset = sum(x["canon_count"] for x in lags if x["id"] in FINAL_BOOKS_COMPETENTIAS_WEB_LAG_IDS)
    assert len(lags) == 19, f"Expected 19 lagging checkpoints, got {len(lags)}"
    assert total_canons == 39, f"Expected 39 deduplicated lagging canons, got {total_canons}"
    assert cic_canons == 10 and cceo_canons == 29
    assert consec_subset == 8, f"Expected 8 Consecrated Life cross-checked canons, got {consec_subset}"
    assert fb_subset == 5, f"Expected 5 Final Books deduplicated 2022 canons, got {fb_subset}"
    return lags


def _check_invariants(web_lags: List[Dict[str, Any]]) -> None:
    """Enforce strict JCD dossier invariants prior to emitting outputs."""
    ids = [p["id"] for p in PROPOSALS]
    assert len(ids) == len(set(ids)), "Duplicate proposal IDs!"
    assert len(PROPOSALS) == 30, f"Expected 30 proposals, got {len(PROPOSALS)}"

    t1 = [p for p in PROPOSALS if p["tier"] == "tier1_mechanical_crossref"]
    t2 = [p for p in PROPOSALS if p["tier"] == "tier2_vocare_harmonization"]
    t3 = [p for p in PROPOSALS if p["tier"] == "tier3_dual_code_structural"]
    t4 = [p for p in PROPOSALS if p["tier"] == "tier4_cross_instrument_safeguarding_discretion"]
    t5 = [p for p in PROPOSALS if p["tier"] == "tier5_nonpenal_governance_dispensation"]
    t6 = [p for p in PROPOSALS if p["tier"] == "tier6_consecrated_processual"]
    t7 = [p for p in PROPOSALS if p["tier"] == "tier7_sacraments_temporal_final"]
    assert (
        len(t1) == 8
        and len(t2) == 5
        and len(t3) == 4
        and len(t4) == 4
        and len(t5) == 4
        and len(t6) == 3
        and len(t7) == 2
    )

    et_canons = {et["cceo_canon_num"] for et in PRESERVED_EASTERN_TRADITIONS}
    for p in PROPOSALS:
        assert p["textus_vigens"].strip() != "", f"Empty textus_vigens in {p['id']}"
        assert p["textus_emendatus"].strip() != "", f"Empty textus_emendatus in {p['id']}"
        assert p["textus_vigens"] != p["textus_emendatus"], f"No-op amendment in {p['id']}"
        assert len(p["witness_theorems"]) >= 1, f"Missing witness theorem in {p['id']}"
        assert len(p["patch_theorems"]) >= 1, f"Missing patch theorem in {p['id']}"
        # Ensure ZERO legislative proposal targets a preserved Eastern tradition canon!
        if p["code"] in ("CCEO", "BOTH"):
            touched = [p["primary_canon_num"]] + p["secondary_canon_nums"]
            for cn in touched:
                assert cn not in et_canons, (
                    f"Proposal {p['id']} overlaps preserved Eastern tradition CCEO c. {cn}!"
                )
    assert sum(x["canon_count"] for x in web_lags) == 39


def _build_json_payload(web_lags: List[Dict[str, Any]], thm_stats: Dict[str, int]) -> Dict[str, Any]:
    return {
        "schema_version": "1.5.0",
        "title": "JCD Canonist Amendment Proposal Dossier: CIC (1983/2021) & CCEO (1990/2023)",
        "prepared_for": "Dicastery for Legislative Texts & Canonical Scholarship Peer Review",
        "lean_certificate_module": "CanonLaw.AmendmentDossier",
        "lean_certificate_path": "CanonLaw/AmendmentDossier.lean",
        "lean_certificate_module_v2": "CanonLaw.AmendmentDossierV2",
        "lean_certificate_path_v2": "CanonLaw/AmendmentDossierV2.lean",
        "lean_certificate_module_v3": "CanonLaw.AmendmentDossierV3",
        "lean_certificate_path_v3": "CanonLaw/AmendmentDossierV3.lean",
        "lean_certificate_module_v4": "CanonLaw.AmendmentDossierV4",
        "lean_certificate_path_v4": "CanonLaw/AmendmentDossierV4.lean",
        "lean_certificate_module_v5": "CanonLaw.AmendmentDossierV5",
        "lean_certificate_path_v5": "CanonLaw/AmendmentDossierV5.lean",
        "markdown_dossier_path": "dossier/AMENDMENT_PROPOSALS.md",
        "summary": {
            "total_legislative_proposals": len(PROPOSALS),
            "tier1_mechanical_crossref_count": sum(1 for p in PROPOSALS if p["tier"] == "tier1_mechanical_crossref"),
            "tier1_cic_count": sum(1 for p in PROPOSALS if p["tier"] == "tier1_mechanical_crossref" and p["code"] == "CIC"),
            "tier1_cceo_count": sum(1 for p in PROPOSALS if p["tier"] == "tier1_mechanical_crossref" and p["code"] == "CCEO"),
            "tier2_vocare_harmonization_count": sum(1 for p in PROPOSALS if p["tier"] == "tier2_vocare_harmonization"),
            "tier3_dual_code_structural_count": sum(1 for p in PROPOSALS if p["tier"] == "tier3_dual_code_structural"),
            "tier4_cross_instrument_safeguarding_discretion_count": sum(1 for p in PROPOSALS if p["tier"] == "tier4_cross_instrument_safeguarding_discretion"),
            "tier5_nonpenal_governance_dispensation_count": sum(1 for p in PROPOSALS if p["tier"] == "tier5_nonpenal_governance_dispensation"),
            "tier6_consecrated_processual_count": sum(1 for p in PROPOSALS if p["tier"] == "tier6_consecrated_processual"),
            "tier7_sacraments_temporal_final_count": sum(1 for p in PROPOSALS if p["tier"] == "tier7_sacraments_temporal_final"),
            "preserved_eastern_traditions_excluded": len(PRESERVED_EASTERN_TRADITIONS),
            "vatican_web_edition_lag_checkpoints": len(web_lags),
            "vatican_web_edition_lag_total_canons": sum(x["canon_count"] for x in web_lags),
            "vatican_web_edition_lag_cic_canons": sum(x["canon_count"] for x in web_lags if x["code"] == "CIC"),
            "vatican_web_edition_lag_cceo_canons": sum(x["canon_count"] for x in web_lags if x["code"] == "CCEO"),
            "vatican_web_edition_lag_consecrated_subset_canons": sum(
                x["canon_count"] for x in web_lags if x["id"] in CONSECRATED_LIFE_WEB_LAG_IDS
            ),
            "vatican_web_edition_lag_final_books_competentias_subset_canons": sum(
                x["canon_count"] for x in web_lags if x["id"] in FINAL_BOOKS_COMPETENTIAS_WEB_LAG_IDS
            ),
            "vatican_web_edition_lag_ad_tuendam_fidem_1998_canons": sum(
                x["canon_count"] for x in web_lags if x["enactment_year"] == 1998
            ),
            "verified_lean_theorem_refs": thm_stats["proposal_theorem_refs_verified"],
        },
        "tiers": [
            {
                "id": "tier1_mechanical_crossref",
                "part": "Part I",
                "title": "Mechanical Cross-Reference Restoration (8 Confirmed Unpatched 2015 Drifts)",
                "description": (
                    "Minimal surgical pointer repairs for the 5 CIC Book VII canons and 3 CCEO canons "
                    "left pointing to pre-2015 targets after Mitis Iudex Dominus Iesus and Mitis et "
                    "Misericors Iesus, including the sole dangling structural item pointer (CCEO c. 1380)."
                ),
            },
            {
                "id": "tier2_vocare_harmonization",
                "part": "Part II",
                "title": "Post-2023 Vocare Peccatores Technical Harmonization Drafts (5 Proposals)",
                "description": (
                    "Targeted safeguarding, juvenile-exemption, and prescription repairs for residual "
                    "technical discrepancies and shared structural defects between 2021 CIC Book VI "
                    "and 2023 CCEO Title XXVII / c. 1152."
                ),
            },
            {
                "id": "tier3_dual_code_structural",
                "part": "Part III",
                "title": "Dual-Code Structural & Lacuna Proposals (4 Proposals)",
                "description": (
                    "Focused inter-ritual reciprocity and procedural clarity drafts resolving verified "
                    "CIC/CCEO validity collisions and Book I/VII statutory lacunae."
                ),
            },
            {
                "id": "tier4_cross_instrument_safeguarding_discretion",
                "part": "Tier 4 (Proposals #18–#21)",
                "title": "Cross-Instrument Safeguarding & Penal Discretion Harmonization (4 Proposals)",
                "description": (
                    "Verbatim legislative drafts resolving the 4-instrument CSAM inclusion inversion "
                    "(2021 SST Art. 6 n. 2°), the sole surviving purely facultative specific delict "
                    "across both Codes (CCEO c. 1440), the reversed Eucharistic profanation secondary "
                    "clerical discretion split (CIC c. 1382 §1), and the 2023 VELM Art. 6 f) "
                    "lay-moderator pre-majority prescription trap."
                ),
            },
            {
                "id": "tier5_nonpenal_governance_dispensation",
                "part": "Tier 5 (Proposals #22–#25)",
                "title": "Non-Penal Governance & Dispensation Harmonization (4 Proposals)",
                "description": (
                    "Verbatim legislative drafts resolving four verified non-penal cross-code and "
                    "intra-code defects certified in CanonLaw.NonPenalBlindAudit: the eparchial-right "
                    "monastery/order perpetual-vow casus perplexus deadlock (CCEO cc. 795, 797), "
                    "the internal Latin Code friction between CIC cc. 1047 §3 and 1048 on occult "
                    "attempted marriage, the occult ordination impediment reservation and exercise "
                    "asymmetry (CCEO cc. 763, 767, preserving c. 767 §2 Patriarchal territorial power), "
                    "and the orthogonal two-way diocesan/eparchial taxation validity flip (CIC c. 1263 "
                    "& CCEO c. 1012 §1, preserving Divine Liturgy offering immunity and CCEO c. 934)."
                ),
            },
            {
                "id": "tier6_consecrated_processual",
                "part": "Tier 6 (Proposals #26–#28)",
                "title": "Consecrated Life & Processual Harmonization (3 Proposals)",
                "description": (
                    "Verbatim legislative drafts resolving three verified cross-code statutory "
                    "asymmetries certified in CanonLaw.ConsecratedAndProcessualAudit: the 2023 "
                    "Expedit ut iura temporary-vow dismissal recourse split (CCEO c. 552 §3, days "
                    "16..30), the appeal-prosecution withheld-copy tolling omission (CCEO c. 1315 "
                    "§3 matching CIC c. 1634 §2), and the 2019 Communis Vita 12-month illegitimate-"
                    "absence dismissal split (CCEO cc. 497 §§1, 3, 551, expressly excluding secular "
                    "institutes and safeguarding Eastern monastic traditions and CCEO c. 547 §3)."
                ),
            },
            {
                "id": "tier7_sacraments_temporal_final",
                "part": "Tier 7 (Proposals #29–#30)",
                "title": "Sacraments & Temporal Goods Final Harmonization (2 Proposals)",
                "description": (
                    "Verbatim legislative drafts resolving two final verified defects certified in "
                    "CanonLaw.FinalBooksBlindAudit: the post-2022 Competentias quasdam decernere "
                    "Art. 9 religious-superior Mass-reduction split (2022 CIC c. 1308 §§1, 4 aligned "
                    "with 2022 CCEO c. 1052 §§1, 5, adding omni subdelegatione exclusa) and the "
                    "CCEO c. 721 §1 explicit 'valide' omission on general absolution (aligned with "
                    "CIC c. 962 §1 while strictly preserving all quarantined Eastern sacramental "
                    "traditions in SAC-04 and SAFE-SAC-01/02 / SAFE-TEMP-01/02)."
                ),
            },
        ],
        "proposals": PROPOSALS,
        "preserved_eastern_traditions": PRESERVED_EASTERN_TRADITIONS,
        "vatican_web_edition_sync_checklist": {
            "maintenance_notice": (
                "STRICTLY NON-LEGISLATIVE WEB-PUBLISHING MAINTENANCE: All 39 unique canons below "
                "are already validly promulgated and in force in the Acta Apostolicae Sedis (1998 "
                "Ad Tuendam Fidem Art. 3; 2015 Mitis et Misericors Iesus; 2022 Competentias quasdam "
                "decernere). Only the HTML Latin text files published on vatican.va have not yet "
                "been synchronized with the promulgated motu proprio texts. The 8 Consecrated Life "
                "canons (WL-06..WL-08, WL-12..WL-16) and 5 Teaching/Temporal Goods canons "
                "(WL-09..WL-11, WL-17..WL-18) are strictly deduplicated within the 39-canon total, "
                "alongside newly detected WL-19 (CCEO c. 598 §2, 1998 Ad Tuendam Fidem Art. 3)."
            ),
            "total_checkpoints": len(web_lags),
            "total_lagging_canons": sum(x["canon_count"] for x in web_lags),
            "cic_lagging_canons": sum(x["canon_count"] for x in web_lags if x["code"] == "CIC"),
            "cceo_lagging_canons": sum(x["canon_count"] for x in web_lags if x["code"] == "CCEO"),
            "consecrated_life_subset_canons": sum(
                x["canon_count"] for x in web_lags if x["id"] in CONSECRATED_LIFE_WEB_LAG_IDS
            ),
            "consecrated_life_subset_ids": sorted(CONSECRATED_LIFE_WEB_LAG_IDS),
            "final_books_competentias_subset_canons": sum(
                x["canon_count"] for x in web_lags if x["id"] in FINAL_BOOKS_COMPETENTIAS_WEB_LAG_IDS
            ),
            "final_books_competentias_subset_ids": sorted(FINAL_BOOKS_COMPETENTIAS_WEB_LAG_IDS),
            "newly_folded_ad_tuendam_fidem_ids": ["WL-19"],
            "lean_verification_theorem": "CanonLaw.FullCorpusAudit.vatican_web_edition_lag_exact_counts",
            "consecrated_life_cross_check_theorem": (
                "CanonLaw.ConsecratedAndProcessualAudit.consec05_competentias_2022_eight_consecrated_web_lags"
            ),
            "final_books_cross_check_theorem": (
                "CanonLaw.FinalBooksBlindAudit.web_edition_currency_new_1998_lag_and_deduplicated_2022_lags"
            ),
            "checkpoints": web_lags,
        },
    }


def _render_markdown(payload: Dict[str, Any]) -> str:
    s = payload["summary"]
    lines: List[str] = [
        "# JCD Canonist Amendment Proposal Dossier",
        "",
        "## Machine-Verified Legislative Drafts for the 1983 *Codex Iuris Canonici* (CIC) and 1990 *Codex Canonum Ecclesiarum Orientalium* (CCEO)",
        "",
        "> **Scope & Methodological Discipline:** Every proposal below is grounded in (1) verbatim official "
        "Vatican Latin primary texts (`vatican.va`, *Acta Apostolicae Sedis*), (2) machine-verified counterexample "
        "witnesses from Z3 5.3.0 SMT solving and full 3,298-canon citation-graph analysis, and (3) kernel-checked "
        "Lean 4 proofs (`CanonLaw.AmendmentDossier`, `V2`, `V3`, `V4`, `V5`, and sibling audit modules). Authentic "
        "Eastern Catholic canonical traditions are explicitly excluded from legislative harmonization and itemized "
        "in Section V; `vatican.va` HTML publication lags are strictly separated as non-legislative editorial "
        "maintenance in Part IV.",
        "",
        "### Executive Summary Matrix",
        "",
        "| Category | Count | Nature of Action | Kernel Certificate Module |",
        "| :--- | ---: | :--- | :--- |",
        f"| **Part I — Mechanical Cross-Reference Restorations** | **{s['tier1_mechanical_crossref_count']}** ({s['tier1_cic_count']} CIC, {s['tier1_cceo_count']} CCEO) | Surgical pointer restoration (2015 marriage reforms) | `CanonLaw.FullCorpusAudit` |",
        f"| **Part II — Post-2023 *Vocare Peccatores* Harmonizations** | **{s['tier2_vocare_harmonization_count']}** | Safeguarding, age-16 parity, prescription & tolling repair | `CanonLaw.VocarePeccatoresAudit`, `CanonLaw.AmendmentAuditor` |",
        f"| **Part III — Dual-Code Structural & *Lacuna* Proposals** | **{s['tier3_dual_code_structural_count']}** | Gender reciprocity, *Ecclesia supplet*, *sede vacante* routing | `CanonLaw.CrossCodeHunter`, `CanonLaw.LacunaHunter`, `CanonLaw.BlindDiscoveryV2` |",
        f"| **Tier 4 — Cross-Instrument Safeguarding & Penal Discretion (`#18–#21`)** | **{s['tier4_cross_instrument_safeguarding_discretion_count']}** | 2021 SST CSAM parity, CCEO c. 1440, CIC c. 1382 §1, VELM Art. 6 f) clock | `CanonLaw.AmendmentDossierV2`, `CanonLaw.NoveltyStressTests`, `CanonLaw.VosEstisLuxMundi` |",
        f"| **Tier 5 — Non-Penal Governance & Dispensation Harmonization (`#22–#25`)** | **{s['tier5_nonpenal_governance_dispensation_count']}** | Eparchial monastery vow *casus perplexus*, CIC c. 1048, CCEO cc. 763/767, taxation flip | `CanonLaw.AmendmentDossierV3`, `CanonLaw.NonPenalBlindAudit` |",
        f"| **Tier 6 — Consecrated Life & Processual Harmonization (`#26–#28`)** | **{s['tier6_consecrated_processual_count']}** | 2023 *Expedit* temporary-vow 30d recourse, CCEO c. 1315 §3 tolling, 2019 *Communis Vita* | `CanonLaw.AmendmentDossierV4`, `CanonLaw.ConsecratedAndProcessualAudit` |",
        f"| **Tier 7 — Sacraments & Temporal Goods Final Harmonization (`#29–#30`)** | **{s['tier7_sacraments_temporal_final_count']}** | 2022 *Competentias* Art. 9 superior parity (CIC c. 1308), CCEO c. 721 §1 explicit `valide` | `CanonLaw.AmendmentDossierV5`, `CanonLaw.FinalBooksBlindAudit` |",
        f"| **Total Legislative Amendment Proposals** | **{s['total_legislative_proposals']}** | Formal legislative drafts (`Textus Vigens` -> `Textus Emendatus`) | `CanonLaw.AmendmentDossier`, `V2`, `V3`, `V4`, `V5` |",
        f"| **Part IV — `vatican.va` Web Edition Sync Checklist** | **{s['vatican_web_edition_lag_total_canons']} unique canons** ({s['vatican_web_edition_lag_checkpoints']} checkpoints) | **Non-legislative** HTML publishing maintenance only (incl. `WL-19` `CCEO c. 598 §2`) | `CanonLaw.FullCorpusAudit`, `ConsecratedAndProcessualAudit`, `FinalBooksBlindAudit` |",
        f"| **Section V — Preserved Eastern Traditions Excluded** | **{s['preserved_eastern_traditions_excluded']}** | Explicitly protected against over-harmonization (0 overlap) | `CanonLaw.AmendmentDossier`, `V2`, `V3`, `V4`, `V5` |",
        "",
    ]

    for tier in payload["tiers"]:
        lines.append("---")
        lines.append("")
        lines.append(f"## {tier['part']} — {tier['title']}")
        lines.append("")
        lines.append(tier["description"])
        lines.append("")

        tier_props = [p for p in payload["proposals"] if p["tier"] == tier["id"]]
        for p in tier_props:
            num_tag = f" (Proposal #{p['proposal_number']})" if "proposal_number" in p else ""
            lines.append(f"### {p['id']}{num_tag} — `{p['canon_ref']}`: {p['title']}")
            lines.append("")
            lines.append(f"- **Code:** `{p['code']}` | **Origin:** {p['origin_reform']}")
            for cr in p["affected_crossrefs"]:
                broken_tag = " **[BROKEN STRUCTURAL ITEM TARGET]**" if cr["broken_structural_item"] else ""
                lines.append(
                    f"- **Affected Reference:** `{cr['source']}`: `{cr['stale_target']}` -> `{cr['restored_target']}`{broken_tag}"
                )
            lines.append("")
            lines.append("**Textus Vigens (Official Latin):**")
            lines.append("")
            lines.append(f"> {p['textus_vigens']}")
            lines.append("")
            lines.append("**Textus Emendatus Propositus:**")
            lines.append("")
            lines.append(f"> {p['textus_emendatus']}")
            lines.append("")
            lines.append(f"**Canonical Rationale:** {p['jcd_rationale']}")
            lines.append("")
            w_list = ", ".join(f"`{r['module']}.{r['name']}`" for r in p["witness_theorems"])
            p_list = ", ".join(f"`{r['module']}.{r['name']}`" for r in p["patch_theorems"])
            lines.append(f"- **Lean 4 Witness Theorem(s):** {w_list}")
            lines.append(f"- **Lean 4 Patch / Invariant Theorem(s):** {p_list}")
            lines.append(f"- **Zero-Regression Verification:** {p['zero_regression_note']}")
            lines.append("")

    # Part IV: Vatican.va Web Edition Sync Checklist
    sync = payload["vatican_web_edition_sync_checklist"]
    lines.extend([
        "---",
        "",
        f"## Part IV — `vatican.va` Official Latin Web Edition Synchronization Checklist ({sync['total_lagging_canons']} Unique Canons)",
        "",
        f"> **Editorial Notice:** {sync['maintenance_notice']}",
        "",
        f"Verified against live `vatican.va` Latin code files (`{sync['lean_verification_theorem']}` + "
        f"`{sync['final_books_cross_check_theorem']}`): **{sync['cic_lagging_canons']} CIC canons** + "
        f"**{sync['cceo_lagging_canons']} CCEO canons** = **{sync['total_lagging_canons']} unique canons** "
        f"across **{sync['total_checkpoints']} checkpoints** (strictly deduplicated: `WL-06..WL-08, "
        f"WL-12..WL-16` re-confirmed by `{sync['consecrated_life_cross_check_theorem']}`; "
        f"`WL-09..WL-11, WL-17..WL-18` re-confirmed and `WL-19` [`CCEO c. 598 §2`, 1998 *Ad Tuendam "
        f"Fidem* Art. 3] newly folded from `CanonLaw.FinalBooksBlindAudit`).",
        "",
        "| ID | Code | Promulgated Enactment | Year | Canon Scope | Canons | Observed Live `vatican.va` Lag |",
        "| :--- | :--- | :--- | ---: | :--- | ---: | :--- |",
    ])
    for cp in sync["checkpoints"]:
        notes = []
        if "consecrated_life_cross_check_theorem" in cp:
            notes.append("re-confirmed in Consecrated Life audit")
        if "final_books_cross_check_theorem" in cp:
            if cp["id"] == "WL-19":
                notes.append("newly detected in Final Books audit")
            else:
                notes.append("re-confirmed in Final Books audit")
        note_str = f" *({'; '.join(notes)})*" if notes else ""
        lines.append(
            f"| `{cp['id']}` | `{cp['code']}` | {cp['enactment']} | {cp['enactment_year']} | "
            f"`{cp['canon_scope']}` | {cp['canon_count']} | {cp['evidence_note']}{note_str} |"
        )
    lines.append("")

    # Section V: Preserved Eastern Traditions Exclusion Ledger
    lines.extend([
        "---",
        "",
        "## Section V — Explicit Non-Amendment Ledger: Preserved Intentional Eastern Canonical Traditions",
        "",
        "Consistent with Vatican II's *Orientalium Ecclesiarum* and the stated principles of the 1990 CCEO "
        "and 2023 *Vocare Peccatores*, the following twelve distinctive Eastern Catholic institutions are "
        "**intentionally excluded** from legislative harmonization. `CanonLaw.AmendmentDossier`, "
        "`CanonLaw.AmendmentDossierV2`, `CanonLaw.AmendmentDossierV3`, `CanonLaw.AmendmentDossierV4`, "
        "and `CanonLaw.AmendmentDossierV5` prove mechanically that zero proposals across all seven tiers "
        "(Proposals `#1–#30`) modify any canon below.",
        "",
        "| ID | CCEO Canon(s) | Preserved Eastern Institution | Verified Lean Reference |",
        "| :--- | :--- | :--- | :--- |",
    ])
    for et in payload["preserved_eastern_traditions"]:
        lines.append(
            f"| `{et['id']}` | `{et['canon_ref']}` | {et['title']} | `{et['lean_theorem']}` |"
        )
    lines.append("")
    return "\n".join(lines)


def _sha256_file(path: str) -> str:
    h = hashlib.sha256()
    with open(path, "rb") as f:
        h.update(f.read())
    return h.hexdigest()


def main() -> None:
    os.makedirs(DOSSIER_DIR, exist_ok=True)
    web_lags = _load_web_edition_lags()
    _check_invariants(web_lags)

    # Strictly verify 100% of ALL theorem refs across ALL Lean modules (read-only; NEVER overwrites .lean files)
    thm_stats = _verify_all_lean_theorems()
    payload = _build_json_payload(web_lags, thm_stats)

    json_path = os.path.join(DOSSIER_DIR, "amendment_proposals.json")
    md_path = os.path.join(DOSSIER_DIR, "AMENDMENT_PROPOSALS.md")

    with open(json_path, "w", encoding="utf-8", newline="\n") as f:
        json.dump(payload, f, indent=2, ensure_ascii=False)
        f.write("\n")

    with open(md_path, "w", encoding="utf-8", newline="\n") as f:
        f.write(_render_markdown(payload))

    s = payload["summary"]
    print("JCD Canonist Amendment Proposal Dossier (v1.5.0) generated deterministically:")
    print(
        f"  Proposals: {s['total_legislative_proposals']} "
        f"(Part I: {s['tier1_mechanical_crossref_count']} [{s['tier1_cic_count']} CIC + {s['tier1_cceo_count']} CCEO], "
        f"Part II: {s['tier2_vocare_harmonization_count']}, "
        f"Part III: {s['tier3_dual_code_structural_count']}, "
        f"Tier 4: {s['tier4_cross_instrument_safeguarding_discretion_count']}, "
        f"Tier 5: {s['tier5_nonpenal_governance_dispensation_count']}, "
        f"Tier 6: {s['tier6_consecrated_processual_count']}, "
        f"Tier 7: {s['tier7_sacraments_temporal_final_count']})"
    )
    print(
        f"  Part IV Web-Edition Sync (Non-Legislative): {s['vatican_web_edition_lag_total_canons']} unique canons "
        f"({s['vatican_web_edition_lag_cic_canons']} CIC + {s['vatican_web_edition_lag_cceo_canons']} CCEO "
        f"across {s['vatican_web_edition_lag_checkpoints']} checkpoints; incl. WL-19 CCEO c. 598 §2)"
    )
    print(f"  Preserved Eastern Traditions Excluded: {s['preserved_eastern_traditions_excluded']} (0 overlap)")
    print(
        f"  Verified Lean Theorem References: {s['verified_lean_theorem_refs']} proposal refs "
        f"+ {thm_stats['preserved_eastern_refs_verified']} Eastern tradition refs + 3 web-lag refs"
    )
    for p in (json_path, md_path):
        rel = os.path.relpath(p, REPO_ROOT)
        print(f"  SHA-256 {rel}: {_sha256_file(p)}")


if __name__ == "__main__":
    main()
