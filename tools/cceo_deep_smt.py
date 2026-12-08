#!/usr/bin/env python3
"""
Deep CCEO 1990 Core Comparative Z3 SMT Synthesis Engine
=======================================================

Encodes independent, atomic statutory clauses from the **1990 Code of Canons of
the Eastern Churches** (*Codex Canonum Ecclesiarum Orientalium*, CCEO, including
the 2015 Motu Proprio *Mitis et Misericors Iesus*) alongside the **1983 Latin
Code of Canon Law** (*Codex Iuris Canonici*, CIC, including the 2016 *De
Concordia Inter Codices*) directly into Z3 SMT constraints, then synthesizes
concrete comparative witnesses, exact arithmetic boundaries (via Z3 `Optimize`),
exhaustive blocking-clause enumerations, and universal UNSAT safety invariants
across four core institutional domains:

  Module 1 (11 symbolic variables):
    Unified Sacraments of Initiation & Infant Holy Communion
    (CCEO cc. 675 §2, 694-697, 710 vs. CIC cc. 849, 882-883, 913 §§1-2)

  Module 2 (18 symbolic variables):
    Eastern Marriage Form, Faculties & Patriarchal Dispensation Scope
    (CCEO cc. 152, 504-505, 795 §§1-3, 796 §1, 801-808, 828-835 vs.
     CIC cc. 1078 §§1-3, 1079 §1, 1084-1091, 1108 §§1-3, 1112, 1116-1117, 1127 §§1-2)

  Module 3 (17 symbolic variables):
    Patriarchal Ordinary Tribunal, 2015 Mitis et Misericors Iesus &
    Eastern Hierarchical Recourse
    (CCEO cc. 78 §2, 996-1006, 1059, 1063-1065, 1365, 1369-1373, 1544 vs.
     CIC cc. 57, 201, 1417, 1444, 1732-1739)

  Module 4 (15 symbolic variables):
    Eastern Temporal Goods & Patriarchal Alienation Tiers
    (CCEO cc. 152, 1035-1038 vs. CIC cc. 1291-1292)

Emits deterministic, machine-readable synthesis statistics and extracted Z3
witnesses to:
  tools/cceo_deep_report.json

All synthesized witnesses, exact USD boundary values, and universal invariants
are independently re-checked inside Lean 4's trusted kernel in
`CanonLaw/EasternCodeCore.lean`.
"""

from __future__ import annotations

import json
import pathlib
import time
from typing import Any

import z3


REPO_ROOT = pathlib.Path(__file__).resolve().parent.parent
REPORT_PATH = REPO_ROOT / "tools" / "cceo_deep_report.json"

# Deterministic benchmark thresholds matching USCCB small-diocese scale (USD)
BENCHMARK_MIN_USD = 25_000
BENCHMARK_MAX_USD = 3_500_000


def bval(m: z3.ModelRef, e: z3.ExprRef) -> bool:
    return bool(z3.is_true(m.eval(e, model_completion=True)))


def ival(m: z3.ModelRef, e: z3.ExprRef) -> int:
    return int(m.eval(e, model_completion=True).as_long())


# =============================================================================
# MODULE 1: Unified Sacraments of Initiation & Infant Holy Communion (11 vars)
# =============================================================================

def run_module_1_initiation() -> dict[str, Any]:
    t0 = time.perf_counter()

    # 11 independent symbolic variables
    age_years = z3.Int("m1_age_years")
    baptized = z3.Bool("m1_baptized")
    chrismated = z3.Bool("m1_chrismated")
    in_danger_of_death = z3.Bool("m1_in_danger_of_death")
    has_sufficient_knowledge_prep = z3.Bool("m1_has_sufficient_knowledge_prep")
    can_discern_body_of_christ = z3.Bool("m1_can_discern_body_of_christ")
    can_receive_reverently = z3.Bool("m1_can_receive_reverently")
    minister_is_eastern_presbyter = z3.Bool("m1_minister_is_eastern_presbyter")
    minister_is_bishop = z3.Bool("m1_minister_is_bishop")
    latin_presbyter_has_faculty = z3.Bool("m1_latin_presbyter_has_faculty")
    liturgical_cautions_observed = z3.Bool("m1_liturgical_cautions_observed")

    domain = [
        age_years >= 0,
        age_years <= 100,
        # Natural cognitive monotonicity constraints:
        # Full CIC c. 913 §1 catechetical preparation implies ability to discern
        # Christ's Body and receive reverently, and requires age of reason (>= 7).
        z3.Implies(has_sufficient_knowledge_prep, can_discern_body_of_christ),
        z3.Implies(has_sufficient_knowledge_prep, can_receive_reverently),
        z3.Implies(age_years < 7, z3.Not(has_sufficient_knowledge_prep)),
        # A newborn / infant under 1 year cannot yet cognitively distinguish
        # ordinary food from the Body of Christ (relevant to CIC c. 913 §2).
        z3.Implies(age_years == 0, z3.Not(can_discern_body_of_christ)),
        z3.Implies(age_years == 0, z3.Not(can_receive_reverently)),
    ]

    # Atomic statutory encodings:
    # CCEO c. 675 §2 / CIC c. 849: Baptism actually received is necessary for valid reception
    eucharist_valid_cceo = baptized
    eucharist_valid_cic = baptized

    # CCEO c. 694, c. 696 §§1-2: Chrismation validity
    chrismation_valid_cceo = z3.And(
        baptized,
        z3.Or(minister_is_eastern_presbyter, minister_is_bishop, latin_presbyter_has_faculty),
    )
    # CIC c. 882, c. 883 n. 3°: Confirmation validity by Latin minister
    confirmation_valid_cic = z3.And(
        baptized,
        z3.Or(minister_is_bishop, latin_presbyter_has_faculty, in_danger_of_death),
    )

    # CCEO cc. 697, 710: Infant Holy Communion after Baptism + Chrismation
    # with liturgical cautions observed (NO age-of-reason prerequisite!)
    eucharist_licit_cceo = z3.And(
        eucharist_valid_cceo,
        chrismated,
        liturgical_cautions_observed,
    )

    # CIC c. 913 §§1-2:
    # §1 outside danger of death: sufficient knowledge & careful preparation
    # §2 in danger of death: able to distinguish Body of Christ from ordinary food
    #    and receive Communion reverently
    eucharist_licit_cic = z3.And(
        eucharist_valid_cic,
        z3.If(
            in_danger_of_death,
            z3.And(can_discern_body_of_christ, can_receive_reverently),
            has_sufficient_knowledge_prep,
        ),
    )

    def extract_m1(m: z3.ModelRef) -> dict[str, Any]:
        return {
            "age_years": ival(m, age_years),
            "baptized": bval(m, baptized),
            "chrismated": bval(m, chrismated),
            "in_danger_of_death": bval(m, in_danger_of_death),
            "has_sufficient_knowledge_prep": bval(m, has_sufficient_knowledge_prep),
            "can_discern_body_of_christ": bval(m, can_discern_body_of_christ),
            "can_receive_reverently": bval(m, can_receive_reverently),
            "minister_is_eastern_presbyter": bval(m, minister_is_eastern_presbyter),
            "minister_is_bishop": bval(m, minister_is_bishop),
            "latin_presbyter_has_faculty": bval(m, latin_presbyter_has_faculty),
            "liturgical_cautions_observed": bval(m, liturgical_cautions_observed),
            "outcomes": {
                "cceo_eucharist_valid": bval(m, eucharist_valid_cceo),
                "cceo_eucharist_licit": bval(m, eucharist_licit_cceo),
                "cic_eucharist_valid": bval(m, eucharist_valid_cic),
                "cic_eucharist_licit": bval(m, eucharist_licit_cic),
                "cceo_chrismation_valid": bval(m, chrismation_valid_cceo),
                "cic_confirmation_valid": bval(m, confirmation_valid_cic),
            },
        }

    findings: dict[str, Any] = {}

    # Q1.1: Infant Eucharist split outside danger of death (minimize age_years)
    opt1 = z3.Optimize()
    opt1.add(domain)
    opt1.add(
        z3.Not(in_danger_of_death),
        eucharist_valid_cceo,
        eucharist_licit_cceo,
        eucharist_valid_cic,
        z3.Not(eucharist_licit_cic),
        minister_is_eastern_presbyter,
        z3.Not(minister_is_bishop),
        z3.Not(latin_presbyter_has_faculty),
    )
    opt1.minimize(age_years)
    assert opt1.check() == z3.sat
    findings["M1_infant_eucharist_ordinary_split"] = {
        "z3_status": "sat",
        "canons": ["CCEO c. 697", "CCEO c. 710", "CIC c. 913 §1"],
        "description": (
            "A baptized, chrismated infant (age 0) outside danger of death receives "
            "the Divine Eucharist validly and licitly under CCEO cc. 697, 710, "
            "whereas under CIC c. 913 §1 admission is strictly illicit for lack "
            "of sufficient knowledge and careful preparation (while ontologically "
            "valid by Baptism under CIC c. 849)."
        ),
        "witness": extract_m1(opt1.model()),
    }

    # Q1.2: Danger-of-death newborn infant STILL splits CCEO c. 710 vs CIC c. 913 §2
    opt2 = z3.Optimize()
    opt2.add(domain)
    opt2.add(
        in_danger_of_death,
        eucharist_licit_cceo,
        z3.Not(eucharist_licit_cic),
        minister_is_eastern_presbyter,
        z3.Not(minister_is_bishop),
        z3.Not(latin_presbyter_has_faculty),
    )
    opt2.minimize(age_years)
    assert opt2.check() == z3.sat
    findings["M1_danger_of_death_newborn_split"] = {
        "z3_status": "sat",
        "canons": ["CCEO c. 710", "CIC c. 913 §2"],
        "description": (
            "Even in danger of death, a newborn infant (age 0) who cannot yet "
            "distinguish the Body of Christ from ordinary food remains inadmissible "
            "under CIC c. 913 §2, while remaining fully admissible under CCEO c. 710."
        ),
        "witness": extract_m1(opt2.model()),
    }

    # Q1.3: Danger-of-death convergence for young child (< 7) who CAN discern (CIC c. 913 §2)
    opt3 = z3.Optimize()
    opt3.add(domain)
    opt3.add(
        age_years < 7,
        age_years >= 4,
        in_danger_of_death,
        eucharist_licit_cceo,
        eucharist_licit_cic,
        minister_is_eastern_presbyter,
        z3.Not(minister_is_bishop),
        z3.Not(latin_presbyter_has_faculty),
    )
    opt3.minimize(age_years)
    assert opt3.check() == z3.sat
    findings["M1_danger_of_death_discerning_child_convergence"] = {
        "z3_status": "sat",
        "canons": ["CCEO c. 710", "CIC c. 913 §2"],
        "description": (
            "In danger of death, a baptized and chrismated young child below age 7 "
            "(lacking CIC c. 913 §1 catechetical preparation) who can distinguish "
            "the Body of Christ from ordinary food and receive reverently is "
            "validly and licitly admitted to Holy Communion in BOTH Codes."
        ),
        "witness": extract_m1(opt3.model()),
    }

    # Q1.4: UNSAT safety invariant — unbaptized person can never validly receive Eucharist
    s_unsat = z3.Solver()
    s_unsat.add(domain)
    s_unsat.add(z3.Not(baptized), z3.Or(eucharist_valid_cceo, eucharist_valid_cic, chrismation_valid_cceo, confirmation_valid_cic))
    assert s_unsat.check() == z3.unsat
    findings["M1_baptism_gateway_universal_unsat"] = {
        "z3_status": "unsat",
        "canons": ["CCEO c. 675 §2", "CIC c. 849"],
        "property": "UNSAT: No unbaptized person can validly receive Chrismation/Confirmation or Holy Eucharist in either CCEO or CIC.",
    }

    elapsed_ms = round((time.perf_counter() - t0) * 1000.0, 2)
    return {
        "name": "Module 1: Unified Sacraments of Initiation & Infant Holy Communion",
        "symbolic_variable_count": 11,
        "elapsed_ms": elapsed_ms,
        "findings": findings,
    }


# =============================================================================
# MODULE 2: Eastern Marriage Form & Patriarchal Dispensation Scope (18 vars)
# =============================================================================

PARTY_STATUSES = [
    "easternCatholic",            # 0
    "latinCatholic",              # 1
    "easternNonCatholicOrthodox", # 2
    "otherNonCatholic",           # 3
]

MINISTER_KINDS = [
    "catholicPriestWithBlessing",    # 0
    "catholicPriestWithoutBlessing", # 1
    "catholicDeacon",                # 2
    "delegatedLayPerson",            # 3
    "orthodoxPriestWithBlessing",    # 4
    "witnessesOnly",                 # 5
]

FACULTY_KINDS = [
    "none",                              # 0
    "localTerritorialOwnChurch",         # 1 (CCEO c. 829 §1 / CIC c. 1109)
    "localTerritorialOtherEasternNoDel", # 2 (non-subjects of different Eastern Church)
    "personalSubject",                   # 3 (CCEO c. 829 §2)
    "patriarchUbiqueOwnChurch",          # 4 (CCEO c. 829 §3)
    "delegatedPriest",                   # 5 (CCEO c. 830 / CIC c. 1111)
]

DISPENSATION_AUTHORITIES = [
    "none",                     # 0
    "localHierarchOrOrdinary",  # 1
    "patriarchOrMajorArchbp",   # 2
    "apostolicSee",             # 3
]

IMPEDIMENT_KINDS = [
    "age",                          # 0
    "disparityOfCult",              # 1
    "abduction",                    # 2
    "consanguinityCollateral3rd4th",# 3
    "affinityDirect",               # 4
    "publicPropriety",              # 5
    "adoption",                     # 6
    "conjugicide",                  # 7  (CCEO c. 807 / CIC c. 1090)
    "vowCongregationEparchial",     # 8  (CCEO c. 795 §1 n. 2° / c. 505 §2 n. 3°)
    "vowCongregationPatriarchal",   # 9  (CCEO c. 795 §2 / c. 505 §2 n. 2°)
    "vowCongregationPontifical",    # 10 (CCEO c. 795 §2 / CIC c. 1078 §2 n. 1°)
    "vowMonasteryOrOrder",          # 11 (CCEO cc. 433, 504 §1, 795 §2)
    "sacredOrderDeacon",            # 12 (CCEO c. 804 / CIC c. 1087)
    "sacredOrderPresbyter",         # 13 (CCEO c. 804, c. 796 §1 / CIC c. 1087, c. 1079 §1)
    "impotence",                    # 14 (divine/natural law: CCEO c. 801 / CIC c. 1084)
    "priorBond",                    # 15 (divine law: CCEO c. 802 / CIC c. 1085)
    "consanguinityDirect",          # 16 (CCEO c. 795 §3 / CIC c. 1078 §3)
    "consanguinityCollateral2nd",   # 17 (CCEO c. 795 §3 / CIC c. 1078 §3)
]


def run_module_2_marriage() -> dict[str, Any]:
    t0 = time.perf_counter()

    # Part 2A: Marriage Form & Faculties (12 symbolic variables)
    party_a = z3.Int("m2_party_a")
    party_b = z3.Int("m2_party_b")
    minister = z3.Int("m2_minister")
    faculty = z3.Int("m2_faculty")
    two_witnesses = z3.Bool("m2_two_witnesses")
    inside_territory = z3.Bool("m2_inside_territory")
    extraordinary_conds = z3.Bool("m2_extraordinary_conds")
    form_disp_auth = z3.Int("m2_form_disp_auth")
    public_form_observed = z3.Bool("m2_public_form_observed")
    grave_cause_for_disp = z3.Bool("m2_grave_cause_for_disp")
    gravissima_causa = z3.Bool("m2_gravissima_causa")
    form_danger_of_death = z3.Bool("m2_form_danger_of_death")

    # Part 2B: Impediment Dispensation Scope (6 symbolic variables)
    imp = z3.Int("m2_impediment")
    disp_auth = z3.Int("m2_disp_auth")
    disp_danger_of_death = z3.Bool("m2_disp_danger_of_death")
    is_patriarchal_or_major_arch = z3.Bool("m2_is_patriarchal_or_major_arch")
    party_ascribed_to_patriarch = z3.Bool("m2_party_ascribed_to_patriarch")
    impediment_is_occult = z3.Bool("m2_impediment_is_occult")

    # Total = 18 symbolic variables
    dom_2a = [
        party_a >= 0, party_a <= 3,
        party_b >= 0, party_b <= 3,
        minister >= 0, minister <= 5,
        faculty >= 0, faculty <= 5,
        form_disp_auth >= 0, form_disp_auth <= 3,
        z3.Implies(gravissima_causa, grave_cause_for_disp),
    ]

    dom_2b = [
        imp >= 0, imp <= 17,
        disp_auth >= 1, disp_auth <= 3,
    ]

    # --- Atomic Form Encodings ---
    either_catholic = z3.Or(party_a == 0, party_a == 1, party_b == 0, party_b == 1)
    either_eastern_catholic = z3.Or(party_a == 0, party_b == 0)
    both_latin_catholic = z3.And(party_a == 1, party_b == 1)
    mixed_with_orthodox = z3.Or(
        z3.And(z3.Or(party_a == 0, party_a == 1), party_b == 2),
        z3.And(party_a == 2, z3.Or(party_b == 0, party_b == 1)),
    )
    mixed_with_other_noncath = z3.Or(
        z3.And(z3.Or(party_a == 0, party_a == 1), party_b == 3),
        z3.And(party_a == 3, z3.Or(party_b == 0, party_b == 1)),
    )

    # CCEO c. 829 §§1-3: valid faculty of Catholic priest
    cceo_faculty_valid = z3.Or(
        z3.And(faculty == 1, inside_territory), # c. 829 §1 local territorial own Church/subject
        z3.And(faculty == 3),                   # c. 829 §2 personal subject within jurisdiction
        z3.And(faculty == 4, either_eastern_catholic), # c. 829 §3 Patriarch ubique terrarum
        z3.And(faculty == 5, inside_territory), # c. 830 delegated priest inside territory
    )

    # CCEO c. 828 §§1-2: ordinary Eastern form requires priest assisting AND blessing + 2 witnesses + valid faculty
    cceo_ordinary_form_valid = z3.And(
        minister == 0,
        cceo_faculty_valid,
        two_witnesses,
    )
    # CCEO c. 832 §1: extraordinary form before two witnesses
    cceo_extraordinary_valid = z3.And(extraordinary_conds, two_witnesses)
    # CCEO c. 835 / c. 796 §1: valid dispensation from Eastern form
    cceo_form_disp_valid = z3.Or(
        z3.And(form_disp_auth == 3, public_form_observed),                        # Apostolic See (c. 835)
        z3.And(form_disp_auth == 2, gravissima_causa, public_form_observed),      # Patriarch for gravissima causa (c. 835)
        z3.And(form_disp_auth == 1, form_danger_of_death),                        # Local Hierarch in danger of death (c. 796 §1)
    )
    # CCEO c. 834 §§1-2 overall form validity
    cceo_form_valid = z3.If(
        z3.Not(either_catholic),
        z3.BoolVal(True), # c. 834 §1: non-Catholics not bound
        z3.If(
            mixed_with_orthodox,
            # c. 834 §2: sacred blessing of a priest (Catholic or Orthodox) required for validity (unless extraordinary/dispensed)
            z3.Or(
                minister == 0,
                minister == 4,
                cceo_extraordinary_valid,
                cceo_form_disp_valid,
            ),
            z3.Or(
                cceo_ordinary_form_valid,
                cceo_extraordinary_valid,
                cceo_form_disp_valid,
            ),
        ),
    )

    # CIC c. 1108 §§1-3 (including 2016 De Concordia §3), c. 1112, c. 1116, c. 1117, c. 1127 §§1-2
    cic_faculty_valid = z3.Or(
        z3.And(faculty == 1, inside_territory),
        z3.And(faculty == 3),
        z3.And(faculty == 5, inside_territory),
    )
    # Post-2016 CIC c. 1108 §3: priest required whenever an Eastern party (Catholic or Orthodox) is involved;
    # for Latin-Latin (or Latin + Western non-Catholic), deacon (c. 1108 §1) or delegated lay (c. 1112) suffices.
    cic_minister_allowed = z3.If(
        z3.Or(either_eastern_catholic, mixed_with_orthodox),
        z3.Or(minister == 0, minister == 1),
        z3.Or(minister == 0, minister == 1, minister == 2, minister == 3),
    )
    cic_ordinary_form_valid = z3.And(cic_minister_allowed, cic_faculty_valid, two_witnesses)
    cic_extraordinary_valid = z3.And(extraordinary_conds, two_witnesses)
    # CIC c. 1127 §2: Local Ordinary may dispense from form in mixed marriage for grave difficulties (salva publica forma)
    cic_form_disp_valid = z3.Or(
        z3.And(form_disp_auth == 3, public_form_observed),
        z3.And(form_disp_auth == 1, mixed_with_other_noncath, grave_cause_for_disp, public_form_observed),
        z3.And(form_disp_auth == 1, form_danger_of_death),
    )
    cic_form_valid = z3.If(
        z3.Not(either_catholic),
        z3.BoolVal(True),
        z3.If(
            mixed_with_orthodox,
            # CIC c. 1127 §1: intervention of a priest required for validity
            z3.Or(minister == 0, minister == 1, minister == 4, cic_extraordinary_valid, cic_form_disp_valid),
            z3.Or(cic_ordinary_form_valid, cic_extraordinary_valid, cic_form_disp_valid),
        ),
    )

    # --- Atomic Dispensation Scope Encodings (CCEO c. 795-796 vs CIC c. 1078-1079) ---
    is_never_dispensable = z3.Or(imp == 14, imp == 15, imp == 16, imp == 17)
    is_ordinary_eccl = z3.And(imp >= 0, imp <= 6)

    # CCEO c. 795 §§1-3, c. 796 §1, c. 152
    cceo_can_dispense = z3.And(
        z3.Not(is_never_dispensable),
        z3.If(
            disp_danger_of_death,
            # c. 796 §1: Local Hierarch (and higher) dispenses all ecclesiastical except presbyterate
            z3.If(disp_auth == 3, z3.BoolVal(True), imp != 13),
            z3.Or(
                # Apostolic See dispenses all ecclesiastical impediments
                disp_auth == 3,
                # Patriarch / Major Archbishop (c. 795 §2, c. 152):
                # ordinary ecclesiastical + conjugicide (7) + congregation vows of ANY right (8, 9, 10)
                # NOT monastery/order vows (11), NOT sacred orders (12, 13)
                z3.And(
                    disp_auth == 2,
                    is_patriarchal_or_major_arch,
                    party_ascribed_to_patriarch,
                    z3.Or(is_ordinary_eccl, imp == 7, imp == 8, imp == 9, imp == 10),
                ),
                # Local Hierarch (c. 795 §1): ordinary ecclesiastical + eparchial-right congregation vow (8)
                z3.And(
                    disp_auth == 1,
                    z3.Or(is_ordinary_eccl, imp == 8),
                ),
            ),
        ),
    )

    # CIC c. 1078 §§1-3, c. 1079 §1 (Latin Diocesan Bishop / Local Ordinary vs Apostolic See)
    # Note: In CIC, diocesan-right institutes (= eparchial equivalent, 8) are dispensable by Local Ordinary;
    # pontifical-right vows (10, 11), sacred orders (12, 13), and crimen/conjugicide (7) are Apostolic-See reserved!
    cic_can_dispense = z3.And(
        z3.Not(is_never_dispensable),
        z3.If(
            disp_danger_of_death,
            z3.If(disp_auth == 3, z3.BoolVal(True), imp != 13),
            z3.Or(
                disp_auth == 3,
                # Latin Local Ordinary / Diocesan Bishop (c. 1078 §§1-2):
                # No Patriarchal intermediate tier in CIC -> authority 1 or 2 acts as Local Ordinary
                z3.And(
                    z3.Or(disp_auth == 1, disp_auth == 2),
                    z3.Or(is_ordinary_eccl, imp == 8),
                ),
            ),
        ),
    )

    def extract_2a(m: z3.ModelRef) -> dict[str, Any]:
        return {
            "party_a": PARTY_STATUSES[ival(m, party_a)],
            "party_b": PARTY_STATUSES[ival(m, party_b)],
            "minister": MINISTER_KINDS[ival(m, minister)],
            "faculty": FACULTY_KINDS[ival(m, faculty)],
            "two_witnesses": bval(m, two_witnesses),
            "inside_territory": bval(m, inside_territory),
            "extraordinary_conditions": bval(m, extraordinary_conds),
            "form_dispensation_authority": DISPENSATION_AUTHORITIES[ival(m, form_disp_auth)],
            "public_form_observed": bval(m, public_form_observed),
            "grave_cause": bval(m, grave_cause_for_disp),
            "gravissima_causa": bval(m, gravissima_causa),
            "danger_of_death": bval(m, form_danger_of_death),
            "outcomes": {
                "cceo_form_valid": bval(m, cceo_form_valid),
                "cic_form_valid": bval(m, cic_form_valid),
            },
        }

    findings: dict[str, Any] = {}

    # Q2.1: Deacon assistance split (CCEO c. 828 §§1-2 vs CIC c. 1108 §1)
    s1 = z3.Solver()
    s1.add(dom_2a)
    s1.add(
        party_a == 1, party_b == 1, # Latin-Latin under CIC vs Eastern requirement
        minister == 2,              # Catholic deacon
        faculty == 1,
        inside_territory,
        two_witnesses,
        z3.Not(extraordinary_conds),
        form_disp_auth == 0,
        z3.Not(cceo_form_valid),
        cic_form_valid,
    )
    assert s1.check() == z3.sat
    findings["M2_deacon_sacred_blessing_split"] = {
        "z3_status": "sat",
        "canons": ["CCEO c. 828 §§1-2", "CIC c. 1108 §§1, 3"],
        "description": (
            "A Catholic deacon with valid territorial faculty assisting before two "
            "witnesses satisfies Latin canonical form (CIC c. 1108 §1), but FAILS "
            "Eastern canonical form (CCEO c. 828 §§1-2), which requires the sacred "
            "rite defined as the intervention of a priest assisting and blessing."
        ),
        "witness": extract_2a(s1.model()),
    }

    # Q2.2: Orthodox mixed marriage valid before Orthodox priest (CCEO c. 834 §2 / CIC c. 1127 §1)
    s2 = z3.Solver()
    s2.add(dom_2a)
    s2.add(
        party_a == 0, party_b == 2, # Eastern Catholic + Eastern Non-Catholic (Orthodox)
        minister == 4,              # Orthodox priest with sacred blessing
        faculty == 0,
        two_witnesses,
        z3.Not(extraordinary_conds),
        form_disp_auth == 0,
        cceo_form_valid,
        cic_form_valid,
    )
    assert s2.check() == z3.sat
    findings["M2_orthodox_mixed_marriage_priest_blessing_valid"] = {
        "z3_status": "sat",
        "canons": ["CCEO c. 834 §2", "CIC c. 1127 §1"],
        "description": (
            "An Eastern Catholic marrying an Eastern non-Catholic (Orthodox) "
            "party before an Orthodox priest imparting the sacred blessing is "
            "VALID (though illicit absent permission) in BOTH Codes, whereas a "
            "ceremony without a priest's blessing is invalid."
        ),
        "witness": extract_2a(s2.model()),
    }

    # Q2.2b: Orthodox mixed marriage WITHOUT priest blessing (civil/deacon) INVALID in BOTH Codes
    s2b = z3.Solver()
    s2b.add(dom_2a)
    s2b.add(
        party_a == 0, party_b == 2, # Eastern Catholic + Eastern Non-Catholic (Orthodox)
        minister == 5,              # Witnesses / civil ceremony only (no priest blessing)
        faculty == 0,
        two_witnesses,
        z3.Not(extraordinary_conds),
        form_disp_auth == 0,
        z3.Not(cceo_form_valid),
        z3.Not(cic_form_valid),
    )
    assert s2b.check() == z3.sat
    findings["M2_orthodox_mixed_marriage_without_priest_invalid"] = {
        "z3_status": "sat",
        "canons": ["CCEO c. 834 §2", "CIC c. 1127 §1"],
        "description": (
            "An Eastern Catholic marrying an Orthodox party without a priest's "
            "sacred blessing (e.g., civil ceremony without extraordinary form or "
            "dispensation) is INVALID in both CCEO c. 834 §2 and CIC c. 1127 §1."
        ),
        "witness": extract_2a(s2b.model()),
    }

    # Q2.3: Form dispensation asymmetry (CCEO c. 835 vs CIC c. 1127 §2)
    s3 = z3.Solver()
    s3.add(dom_2a)
    s3.add(
        party_a == 0, party_b == 3, # Eastern Catholic + Western non-Catholic
        minister == 5,              # Civil / non-Catholic non-priest ceremony
        faculty == 0,
        two_witnesses,
        z3.Not(extraordinary_conds),
        z3.Not(form_danger_of_death),
        form_disp_auth == 1,        # Local Hierarch / Local Ordinary
        grave_cause_for_disp,
        public_form_observed,
        z3.Not(cceo_form_valid),
        cic_form_valid,
    )
    assert s3.check() == z3.sat
    findings["M2_form_dispensation_reservation_split"] = {
        "z3_status": "sat",
        "canons": ["CCEO c. 835", "CIC c. 1127 §2"],
        "description": (
            "Outside danger of death, a Local Ordinary can dispense a mixed "
            "marriage with a Western non-Catholic from canonical form under CIC "
            "c. 1127 §2 (preserving a public form), whereas CCEO c. 835 reserves "
            "dispensation from Eastern canonical form strictly to the Apostolic "
            "See or the Patriarch (only for a gravissima causa)."
        ),
        "witness": extract_2a(s3.model()),
    }

    # Q2.4: Worldwide Patriarchal faculty (CCEO c. 829 §3)
    s4 = z3.Solver()
    s4.add(dom_2a)
    s4.add(
        party_a == 0, party_b == 0,
        minister == 0,
        faculty == 4,               # Patriarch ubique terrarum
        z3.Not(inside_territory),   # OUTSIDE patriarchal territory
        two_witnesses,
        z3.Not(extraordinary_conds),
        form_disp_auth == 0,
        cceo_form_valid,
    )
    assert s4.check() == z3.sat
    findings["M2_patriarch_ubique_terrarum_faculty"] = {
        "z3_status": "sat",
        "canons": ["CCEO c. 829 §3"],
        "description": (
            "By ipso iure faculty under CCEO c. 829 §3, a Patriarch validly "
            "blesses a marriage personally anywhere in the world (even outside "
            "patriarchal territory) whenever at least one party is ascribed to "
            "his Church sui iuris."
        ),
        "witness": extract_2a(s4.model()),
    }

    # Q2.5: UNSAT safety — Eastern ordinary form (outside c. 832 / c. 835 / c. 796 §1) ALWAYS requires priest blessing
    s5 = z3.Solver()
    s5.add(dom_2a)
    s5.add(
        either_catholic,
        z3.Not(extraordinary_conds),
        form_disp_auth == 0,
        cceo_form_valid,
        minister != 0,
        minister != 4,
    )
    assert s5.check() == z3.unsat
    findings["M2_eastern_priest_blessing_universal_unsat"] = {
        "z3_status": "unsat",
        "canons": ["CCEO c. 828 §§1-2", "CCEO c. 834 §§1-2"],
        "property": (
            "UNSAT: Outside extraordinary form (c. 832) and valid dispensation "
            "(c. 835 / c. 796 §1), no marriage bound by CCEO c. 834 §1 is valid "
            "without a priest's sacred blessing."
        ),
    }

    # Q2.6: Exhaustive blocking-clause enumeration of Patriarchal dispensation advantage
    # (CCEO c. 795 §2, c. 152 vs CIC c. 1078 §§1-2)
    s6 = z3.Solver()
    s6.add(dom_2b)
    s6.add(
        disp_auth == 2,
        is_patriarchal_or_major_arch,
        party_ascribed_to_patriarch,
        z3.Not(disp_danger_of_death),
        cceo_can_dispense,
        z3.Not(cic_can_dispense),
    )
    patriarch_advantage_impediments: list[str] = []
    while s6.check() == z3.sat:
        m = s6.model()
        k = ival(m, imp)
        patriarch_advantage_impediments.append(IMPEDIMENT_KINDS[k])
        s6.add(imp != k)
    patriarch_advantage_impediments.sort()
    findings["M2_patriarchal_dispensation_advantage_enumerated"] = {
        "z3_status": "sat_exhausted",
        "canons": ["CCEO c. 152", "CCEO c. 505 §2", "CCEO c. 795 §§1-2", "CCEO c. 807", "CIC c. 1078 §2"],
        "count": len(patriarch_advantage_impediments),
        "impediments": patriarch_advantage_impediments,
        "description": (
            "Complete blocking-clause enumeration of all diriment impediments "
            "outside danger of death dispensable by a Patriarch/Major Archbishop "
            "under CCEO c. 795 §2 (c. 152) yet NOT dispensable by a Latin "
            "Diocesan Bishop/Local Ordinary under CIC c. 1078 §2 (nor by an "
            "Eastern Local Hierarch under CCEO c. 795 §1): conjugicide (c. 807), "
            "perpetual public vow in a pontifical-right congregation, and "
            "perpetual public vow in a patriarchal-right congregation."
        ),
    }

    # Q2.7: UNSAT — Sacred orders & Monastery/Order vows remain Apostolic-See reserved even for Patriarch
    s7 = z3.Solver()
    s7.add(dom_2b)
    s7.add(
        z3.Not(disp_danger_of_death),
        disp_auth != 3, # Local Hierarch or Patriarch
        z3.Or(imp == 11, imp == 12, imp == 13), # monastery/order vow, deacon, presbyter
        cceo_can_dispense,
    )
    assert s7.check() == z3.unsat
    findings["M2_patriarch_cannot_dispense_orders_or_monastic_vows_unsat"] = {
        "z3_status": "unsat",
        "canons": ["CCEO cc. 433, 504 §1, 795 §2, 804-805"],
        "property": (
            "UNSAT: Outside danger of death, neither a Local Hierarch nor a "
            "Patriarch/Major Archbishop can dispense sacred orders (diaconate or "
            "presbyterate) or perpetual public vows of chastity in a monastery or order."
        ),
    }

    # Q2.8: UNSAT — Divine/natural law & c. 795 §3 / c. 1078 §3 never dispensable by ANY authority
    s8 = z3.Solver()
    s8.add(dom_2b)
    s8.add(is_never_dispensable, z3.Or(cceo_can_dispense, cic_can_dispense))
    assert s8.check() == z3.unsat
    findings["M2_never_dispensable_impediments_universal_unsat"] = {
        "z3_status": "unsat",
        "canons": ["CCEO c. 795 §3", "CCEO cc. 801-802, 808", "CIC c. 1078 §3", "CIC cc. 1084-1085, 1091"],
        "property": (
            "UNSAT: No authority (including the Apostolic See, even in danger of "
            "death) can dispense impotence, prior bond, direct-line consanguinity, "
            "or 2nd-degree collateral consanguinity in either Code."
        ),
    }

    # Q2.9: UNSAT — Danger of death (CCEO c. 796 §1 / CIC c. 1079 §1): presbyterate still reserved
    s9 = z3.Solver()
    s9.add(dom_2b)
    s9.add(
        disp_danger_of_death,
        disp_auth != 3,
        imp == 13, # sacredOrderPresbyter
        z3.Or(cceo_can_dispense, cic_can_dispense),
    )
    assert s9.check() == z3.unsat
    findings["M2_danger_of_death_presbyterate_reserved_unsat"] = {
        "z3_status": "unsat",
        "canons": ["CCEO c. 796 §1", "CIC c. 1079 §1"],
        "property": (
            "UNSAT: Even in urgent danger of death, neither a Local Hierarch nor "
            "a Local Ordinary (nor a Patriarch under c. 796 §1) can dispense the "
            "sacred order of the presbyterate."
        ),
    }

    elapsed_ms = round((time.perf_counter() - t0) * 1000.0, 2)
    return {
        "name": "Module 2: Eastern Marriage Form, Faculties & Patriarchal Dispensation Scope",
        "symbolic_variable_count": 18,
        "elapsed_ms": elapsed_ms,
        "findings": findings,
    }


# =============================================================================
# MODULE 3: Patriarchal Tribunals, 2015 MMI & Eastern Recourse (16 vars)
# =============================================================================

CHURCH_STRUCTURES = [
    "patriarchalOrMajorArchiepiscopal", # 0
    "metropolitanOrOtherEastern",       # 1
    "latinChurch",                      # 2
]

APPEAL_FORUMS = [
    "eparchialOrDiocesanFirstInstance", # 0
    "metropolitanSecondInstance",       # 1
    "patriarchalOrdinaryTribunal",      # 2 (CCEO c. 1063 §3)
    "romanRotaOrApostolicSee",          # 3 (CCEO c. 1065 / CIC c. 1444 §1 n. 2°)
    "romanPontiffDirect",               # 4 (CCEO c. 1059 §1 / CIC c. 1417 §1)
]


def run_module_3_processes() -> dict[str, Any]:
    t0 = time.perf_counter()

    # Part 3A: Appellate Routing & Papal Primacy (8 vars)
    church_struct = z3.Int("m3_church_struct")
    inside_patr_terr = z3.Bool("m3_inside_patr_terr")
    has_metropolitan_province = z3.Bool("m3_has_metropolitan_province")
    instance_level = z3.Int("m3_instance_level")
    party_invokes_pope = z3.Bool("m3_party_invokes_pope")
    pope_advocated_case = z3.Bool("m3_pope_advocated_case")
    is_formal_appeal = z3.Bool("m3_is_formal_appeal")
    is_res_iudicata = z3.Bool("m3_is_res_iudicata")

    # Part 3B: 2015 Mitis et Misericors Iesus (4 vars)
    both_spouses_consent = z3.Bool("m3_both_spouses_consent")
    manifest_nullity = z3.Bool("m3_manifest_nullity")
    bishop_moral_certitude = z3.Bool("m3_bishop_moral_certitude")
    appeal_filed_in_time = z3.Bool("m3_appeal_filed_in_time")

    # Part 3C: Hierarchical Recourse (5 vars)
    cal_days_remonstratio = z3.Int("m3_cal_days_remonstratio")
    useful_days_remonstratio = z3.Int("m3_useful_days_remonstratio")
    superior_seeks_emend = z3.Bool("m3_superior_seeks_emend")
    part_law_emend = z3.Bool("m3_part_law_emend")
    author_is_patriarch = z3.Bool("m3_author_is_patriarch")

    # Total = 17 symbolic variables
    dom = [
        church_struct >= 0, church_struct <= 2,
        instance_level >= 1, instance_level <= 4,
        cal_days_remonstratio >= 0, cal_days_remonstratio <= 30,
        useful_days_remonstratio >= 0, useful_days_remonstratio <= cal_days_remonstratio,
    ]

    # --- Atomic 3rd-Instance Routing (CCEO cc. 1059, 1063 §3, 1064 §1, 1065 vs CIC cc. 1417, 1444) ---
    cceo_forum = z3.If(
        party_invokes_pope,
        z3.IntVal(4), # CCEO c. 1059 §1: Roman Pontiff direct
        z3.If(
            instance_level == 1,
            z3.IntVal(0),
            z3.If(
                instance_level == 2,
                z3.If(
                    z3.And(church_struct == 0, inside_patr_terr, z3.Not(has_metropolitan_province)),
                    z3.IntVal(2), # CCEO c. 1063 §3: Patriarchal Ordinary Tribunal where no province erected
                    z3.IntVal(1), # CCEO c. 1064 §1: Metropolitan 2nd-instance tribunal
                ),
                # instance_level >= 3:
                z3.If(
                    z3.And(church_struct == 0, inside_patr_terr),
                    z3.IntVal(2), # CCEO c. 1063 §3: Patriarchal Ordinary Tribunal (rotating panels!)
                    z3.IntVal(3), # CCEO c. 1065: Apostolic See / Roman Rota
                ),
            ),
        ),
    )

    cic_forum = z3.If(
        party_invokes_pope,
        z3.IntVal(4), # CIC c. 1417 §1: Roman Pontiff direct
        z3.If(
            instance_level == 1,
            z3.IntVal(0),
            z3.If(
                instance_level == 2,
                z3.IntVal(1), # Metropolitan / 2nd-instance tribunal (CIC c. 1438)
                z3.IntVal(3), # CIC c. 1444 §1 n. 2°: Roman Rota in 3rd & further instance
            ),
        ),
    )

    # CCEO c. 1059 §2 / CIC c. 1417 §2: lower judge's jurisdiction suspended ONLY on formal appeal or papal advocation
    lower_judge_suspended_cceo = z3.And(party_invokes_pope, z3.Or(is_formal_appeal, pope_advocated_case))
    lower_judge_suspended_cic = z3.And(party_invokes_pope, z3.Or(is_formal_appeal, pope_advocated_case))

    # --- 2015 Mitis et Misericors Iesus (CCEO cc. 1365, 1369, 1373 §1) ---
    mmi_brevior_admissible = z3.And(both_spouses_consent, manifest_nullity)
    mmi_brevior_affirmative_sentence = z3.And(mmi_brevior_admissible, bishop_moral_certitude)
    mmi_must_remit_ordinary = z3.And(mmi_brevior_admissible, z3.Not(bishop_moral_certitude))
    mmi_single_sentence_executable = z3.And(mmi_brevior_affirmative_sentence, z3.Not(appeal_filed_in_time))

    # --- Hierarchical Recourse (CCEO cc. 999, 1004, 1006 vs CIC cc. 1734, 1739) ---
    cceo_remonstratio_timely = cal_days_remonstratio <= 10   # CCEO c. 999 §1: 10 continuous days
    cic_remonstratio_timely = useful_days_remonstratio <= 10 # CIC c. 1734 §2: 10 useful days
    cceo_can_emend = z3.Implies(superior_seeks_emend, part_law_emend) # CCEO c. 1004: non vero emendare nisi iure particulari
    cic_can_emend = z3.BoolVal(True)                         # CIC c. 1739: emendare permitted

    findings: dict[str, Any] = {}

    # Q3.1: 3rd-Instance Appeal Routing Split (Patriarchal Ordinary Tribunal vs Roman Rota)
    s1 = z3.Solver()
    s1.add(dom)
    s1.add(
        church_struct == 0,
        inside_patr_terr,
        instance_level == 3,
        z3.Not(party_invokes_pope),
        z3.Not(is_res_iudicata),
        cceo_forum == 2,
        cic_forum == 3,
    )
    assert s1.check() == z3.sat
    m1 = s1.model()
    findings["M3_third_instance_routing_split"] = {
        "z3_status": "sat",
        "canons": ["CCEO c. 1063 §3", "CCEO c. 1065", "CIC c. 1444 §1 n. 2°"],
        "description": (
            "Inside patriarchal territory, a 3rd-instance appeal is adjudicated "
            "autonomously by the Patriarchal Ordinary Tribunal via rotating panels "
            "of judges (CCEO c. 1063 §3), whereas in the Latin Church a 3rd-instance "
            "appeal goes to the Roman Rota (CIC c. 1444 §1 n. 2°)."
        ),
        "witness": {
            "church_structure": CHURCH_STRUCTURES[ival(m1, church_struct)],
            "inside_patriarchal_territory": bval(m1, inside_patr_terr),
            "instance_level": ival(m1, instance_level),
            "party_invokes_roman_pontiff": bval(m1, party_invokes_pope),
            "cceo_forum": APPEAL_FORUMS[ival(m1, cceo_forum)],
            "cic_forum": APPEAL_FORUMS[ival(m1, cic_forum)],
        },
    }

    # Q3.2: Outside Patriarchal Territory (Diaspora) 3rd-Instance Convergence (CCEO c. 1065 <-> CIC c. 1444)
    s2 = z3.Solver()
    s2.add(dom)
    s2.add(
        church_struct == 0,
        z3.Not(inside_patr_terr),
        instance_level == 3,
        z3.Not(party_invokes_pope),
        cceo_forum == cic_forum,
        cceo_forum == 3,
    )
    assert s2.check() == z3.sat
    m2 = s2.model()
    findings["M3_diaspora_third_instance_convergence"] = {
        "z3_status": "sat",
        "canons": ["CCEO c. 78 §2", "CCEO c. 1065", "CIC c. 1444 §1 n. 2°"],
        "description": (
            "Outside the territorial boundaries of the Patriarchal Church "
            "(diaspora eparchies), CCEO c. 1065 routes 3rd-instance appeals to "
            "the Apostolic See (Roman Rota), converging with CIC c. 1444 §1 n. 2°."
        ),
        "witness": {
            "church_structure": CHURCH_STRUCTURES[ival(m2, church_struct)],
            "inside_patriarchal_territory": bval(m2, inside_patr_terr),
            "instance_level": ival(m2, instance_level),
            "cceo_forum": APPEAL_FORUMS[ival(m2, cceo_forum)],
            "cic_forum": APPEAL_FORUMS[ival(m2, cic_forum)],
        },
    }

    # Q3.3: UNSAT — Universal papal appeal right preserved in BOTH Codes at every instance
    s3 = z3.Solver()
    s3.add(dom)
    s3.add(party_invokes_pope, z3.Or(cceo_forum != 4, cic_forum != 4))
    assert s3.check() == z3.unsat
    findings["M3_papal_primacy_universal_unsat"] = {
        "z3_status": "unsat",
        "canons": ["CCEO c. 1059 §1", "CIC c. 1417 §1"],
        "property": (
            "UNSAT: At every judicial instance and regardless of patriarchal "
            "territory, any faithful's right to defer their cause directly to the "
            "Roman Pontiff is universally preserved in both CCEO and CIC."
        ),
    }

    # Q3.4: UNSAT — Non-appellate papal recourse without advocation never suspends lower judge
    s4 = z3.Solver()
    s4.add(dom)
    s4.add(
        party_invokes_pope,
        z3.Not(is_formal_appeal),
        z3.Not(pope_advocated_case),
        z3.Or(lower_judge_suspended_cceo, lower_judge_suspended_cic),
    )
    assert s4.check() == z3.unsat
    findings["M3_non_suspensive_papal_recourse_unsat"] = {
        "z3_status": "unsat",
        "canons": ["CCEO c. 1059 §2", "CIC c. 1417 §2"],
        "property": (
            "UNSAT: Outside formal appeal, recourse to the Roman Pontiff without "
            "express papal advocation never suspends the lower judge's jurisdiction."
        ),
    }

    # Q3.5: 2015 Mitis et Misericors Iesus single executable sentence & processus brevior safety
    s5 = z3.Solver()
    s5.add(dom)
    s5.add(mmi_single_sentence_executable)
    assert s5.check() == z3.sat
    m5 = s5.model()
    findings["M3_mmi_2015_single_executable_sentence"] = {
        "z3_status": "sat",
        "canons": ["CCEO c. 1365 (MMI 2015)", "CCEO c. 1369", "CCEO c. 1373 §1"],
        "description": (
            "Under the 2015 Motu Proprio Mitis et Misericors Iesus, an Eparchial "
            "Bishop's affirmative processus brevior nullity sentence (joint/consented "
            "petition + manifest nullity + moral certitude) becomes executable as a "
            "single sentence once appeal terms lapse without appeal (CCEO c. 1365)."
        ),
        "witness": {
            "both_spouses_consent": bval(m5, both_spouses_consent),
            "manifest_nullity": bval(m5, manifest_nullity),
            "bishop_moral_certitude": bval(m5, bishop_moral_certitude),
            "appeal_filed_in_time": bval(m5, appeal_filed_in_time),
            "executable_single_sentence": bval(m5, mmi_single_sentence_executable),
        },
    }

    # Q3.6: UNSAT — Processus brevior without moral certitude or statutory prerequisites can never yield affirmative sentence
    s6 = z3.Solver()
    s6.add(dom)
    s6.add(
        z3.Or(
            z3.And(z3.Not(both_spouses_consent), mmi_brevior_affirmative_sentence),
            z3.And(z3.Not(manifest_nullity), mmi_brevior_affirmative_sentence),
            z3.And(z3.Not(bishop_moral_certitude), mmi_brevior_affirmative_sentence),
            z3.And(mmi_brevior_admissible, z3.Not(bishop_moral_certitude), z3.Not(mmi_must_remit_ordinary)),
        )
    )
    assert s6.check() == z3.unsat
    findings["M3_mmi_2015_brevior_safety_unsat"] = {
        "z3_status": "unsat",
        "canons": ["CCEO c. 1369", "CCEO c. 1373 §1"],
        "property": (
            "UNSAT: An Eparchial Bishop can never issue an affirmative processus "
            "brevior nullity sentence lacking spousal consent, manifest nullity, "
            "or moral certitude; lacking moral certitude, remission to the ordinary "
            "process is mandatory."
        ),
    }

    # Q3.7: Hierarchical Recourse time-computation & emendation-power splits (CCEO cc. 999, 1004 vs CIC cc. 1734, 1739)
    opt7 = z3.Optimize()
    opt7.add(dom)
    opt7.add(
        z3.Not(cceo_remonstratio_timely),
        cic_remonstratio_timely,
        superior_seeks_emend,
        z3.Not(part_law_emend),
        z3.Not(cceo_can_emend),
        cic_can_emend,
        author_is_patriarch,
    )
    opt7.minimize(cal_days_remonstratio)
    opt7.maximize(useful_days_remonstratio)
    assert opt7.check() == z3.sat
    m7 = opt7.model()
    findings["M3_recourse_time_and_emendation_split"] = {
        "z3_status": "sat",
        "canons": ["CCEO cc. 999 §1, 1004, 1006, 1544", "CIC cc. 201 §2, 1734 §2, 1739"],
        "description": (
            "At 11 calendar days (10 useful days), a remonstratio is timely under "
            "CIC c. 1734 §2 (10 useful days) yet time-barred under CCEO c. 999 §1 "
            "(10 continuous days). Furthermore, absent particular law, an Eastern "
            "superior deciding recourse cannot emend the decree (CCEO c. 1004: "
            "'non vero emendare'), whereas a Latin superior may emend (CIC c. 1739)."
        ),
        "witness": {
            "calendar_days_remonstratio": ival(m7, cal_days_remonstratio),
            "useful_days_remonstratio": ival(m7, useful_days_remonstratio),
            "cceo_remonstratio_timely": bval(m7, cceo_remonstratio_timely),
            "cic_remonstratio_timely": bval(m7, cic_remonstratio_timely),
            "superior_seeks_emendation": bval(m7, superior_seeks_emend),
            "particular_law_grants_emendation": bval(m7, part_law_emend),
            "cceo_can_emend": bval(m7, cceo_can_emend),
            "cic_can_emend": bval(m7, cic_can_emend),
            "decree_author_is_patriarch_c1006": bval(m7, author_is_patriarch),
        },
    }

    elapsed_ms = round((time.perf_counter() - t0) * 1000.0, 2)
    return {
        "name": "Module 3: Patriarchal Ordinary Tribunal, 2015 Mitis et Misericors Iesus & Eastern Recourse",
        "symbolic_variable_count": 17,
        "elapsed_ms": elapsed_ms,
        "findings": findings,
    }


# =============================================================================
# MODULE 4: Eastern Temporal Goods & Patriarchal Alienation Tiers (15 vars)
# =============================================================================

OWNER_KINDS = [
    "eparchyGoods",            # 0 (CCEO c. 1036 §1 n. 1° / §2 n. 1°)
    "subjectJuridicPerson",    # 1 (CCEO c. 1036 §1 n. 2° / §2 n. 2°)
    "nonSubjectJuridicPerson", # 2 (CCEO c. 1036 §1 n. 3° / §2 n. 3°)
]


def run_module_4_temporal_goods() -> dict[str, Any]:
    t0 = time.perf_counter()

    # 15 independent symbolic variables
    min_sum = z3.Int("m4_min_sum")
    max_sum = z3.Int("m4_max_sum")
    asset_val = z3.Int("m4_asset_val")
    stable_patrimony = z3.Bool("m4_stable_patrimony")
    is_precious = z3.Bool("m4_is_precious")
    is_ex_voto = z3.Bool("m4_is_ex_voto")
    in_patriarchal_church = z3.Bool("m4_in_patriarchal_church")
    inside_patr_terr = z3.Bool("m4_inside_patr_terr")
    owner_kind = z3.Int("m4_owner_kind")
    had_prior_alienations = z3.Bool("m4_had_prior_alienations")
    expressed_prior = z3.Bool("m4_expressed_prior")
    has_eparchial_consents = z3.Bool("m4_has_eparchial_consents")
    has_patr_perm_synod = z3.Bool("m4_has_patr_perm_synod")
    has_patr_full_synod = z3.Bool("m4_has_patr_full_synod")
    has_apostolic_see = z3.Bool("m4_has_apostolic_see")

    base_dom = [
        min_sum > 0,
        max_sum > min_sum,
        asset_val >= 0,
        owner_kind >= 0,
        owner_kind <= 2,
    ]

    # CCEO c. 1038 §2: consent deemed non-given if prior alienations omitted
    disclosure_ok = z3.Implies(had_prior_alienations, expressed_prior)
    special_asset = z3.Or(is_precious, is_ex_voto)
    patr_territorial = z3.And(in_patriarchal_church, inside_patr_terr)

    # Atomic CCEO c. 1035-1038 validity rules (for stable patrimony):
    # Inside patriarchal territory:
    #   Tier 0: asset_val < min_sum and not special_asset -> no higher alienation consent needed
    #   Tier 1 (c. 1036 §1): min_sum <= asset_val <= max_sum and not special_asset -> eparchial consents
    #   Tier 2 (c. 1036 §2): max_sum < asset_val <= 2*max_sum and not special_asset ->
    #       Patriarch + Permanent Synod (or Full Synod, or Apostolic See) + eparchial bishop if subject
    #   Tier 3 (c. 1036 §3): asset_val > 2*max_sum or special_asset ->
    #       Patriarch + Full Synod of Bishops of Patriarchal Church (Permanent Synod alone INSUFFICIENT!)
    # Outside patriarchal territory / non-patriarchal Eastern Church (c. 1036 §4):
    #   asset_val > max_sum or special_asset -> Apostolic See consent REQUIRED
    cceo_tier_consent_ok = z3.If(
        z3.Not(stable_patrimony),
        z3.BoolVal(True),
        z3.If(
            patr_territorial,
            z3.If(
                z3.Or(asset_val > 2 * max_sum, special_asset),
                # c. 1036 §3: Patriarch with consent of FULL Synod of Bishops (plus eparchial bishop if subject)
                z3.And(
                    z3.Or(has_patr_full_synod, has_apostolic_see),
                    z3.Implies(owner_kind == 1, has_eparchial_consents),
                ),
                z3.If(
                    asset_val > max_sum,
                    # c. 1036 §2: Patriarch with consent of Permanent Synod (up to DOUBLE maxSum!)
                    z3.And(
                        z3.Or(has_patr_perm_synod, has_patr_full_synod, has_apostolic_see),
                        z3.Implies(owner_kind == 1, has_eparchial_consents),
                    ),
                    z3.If(
                        asset_val >= min_sum,
                        # c. 1036 §1: Eparchial consents
                        has_eparchial_consents,
                        z3.BoolVal(True),
                    ),
                ),
            ),
            # c. 1036 §4: "In ceteris casibus" (outside patriarchal territory or non-patriarchal Church)
            z3.If(
                z3.Or(asset_val > max_sum, special_asset),
                z3.And(has_apostolic_see, z3.Implies(owner_kind != 2, has_eparchial_consents)),
                z3.If(
                    asset_val >= min_sum,
                    has_eparchial_consents,
                    z3.BoolVal(True),
                ),
            ),
        ),
    )
    cceo_alienation_valid = z3.And(disclosure_ok, cceo_tier_consent_ok)

    # Atomic CIC c. 1291-1292 validity rules (for diocesan / subject stable patrimony):
    cic_tier_consent_ok = z3.If(
        z3.Not(stable_patrimony),
        z3.BoolVal(True),
        z3.If(
            z3.Or(asset_val > max_sum, special_asset),
            # CIC c. 1292 §2: Holy See license REQUIRED above max_sum or for precious/ex-voto
            z3.And(has_apostolic_see, has_eparchial_consents),
            z3.If(
                asset_val >= min_sum,
                has_eparchial_consents,
                z3.BoolVal(True),
            ),
        ),
    )
    cic_alienation_valid = z3.And(disclosure_ok, cic_tier_consent_ok)

    def extract_m4(m: z3.ModelRef) -> dict[str, Any]:
        return {
            "min_sum_usd": ival(m, min_sum),
            "max_sum_usd": ival(m, max_sum),
            "double_max_sum_usd": 2 * ival(m, max_sum),
            "asset_value_usd": ival(m, asset_val),
            "stable_patrimony": bval(m, stable_patrimony),
            "is_precious": bval(m, is_precious),
            "is_ex_voto": bval(m, is_ex_voto),
            "in_patriarchal_church": bval(m, in_patriarchal_church),
            "inside_patriarchal_territory": bval(m, inside_patr_terr),
            "owner_kind": OWNER_KINDS[ival(m, owner_kind)],
            "had_prior_alienations": bval(m, had_prior_alienations),
            "expressed_prior_alienations": bval(m, expressed_prior),
            "has_eparchial_consents": bval(m, has_eparchial_consents),
            "has_patriarch_permanent_synod": bval(m, has_patr_perm_synod),
            "has_patriarch_full_synod": bval(m, has_patr_full_synod),
            "has_apostolic_see_consent": bval(m, has_apostolic_see),
            "outcomes": {
                "cceo_alienation_valid": bval(m, cceo_alienation_valid),
                "cic_alienation_valid": bval(m, cic_alienation_valid),
            },
        }

    findings: dict[str, Any] = {}

    # Q4.1: Exact Z3 Optimize() synthesis of autonomous Patriarch+Permanent Synod USD band (maxSum, 2*maxSum]
    band_constraints = [
        min_sum == BENCHMARK_MIN_USD,
        max_sum == BENCHMARK_MAX_USD,
        stable_patrimony,
        z3.Not(is_precious),
        z3.Not(is_ex_voto),
        in_patriarchal_church,
        inside_patr_terr,
        owner_kind == 0,
        z3.Not(had_prior_alienations),
        has_eparchial_consents,
        has_patr_perm_synod,
        z3.Not(has_patr_full_synod),
        z3.Not(has_apostolic_see),
        cceo_alienation_valid,
        z3.Not(cic_alienation_valid),
    ]

    opt_lo = z3.Optimize()
    opt_lo.add(base_dom + band_constraints)
    opt_lo.minimize(asset_val)
    assert opt_lo.check() == z3.sat
    lo_witness = extract_m4(opt_lo.model())

    opt_hi = z3.Optimize()
    opt_hi.add(base_dom + band_constraints)
    opt_hi.maximize(asset_val)
    assert opt_hi.check() == z3.sat
    hi_witness = extract_m4(opt_hi.model())

    findings["M4_patriarchal_double_max_autonomous_band"] = {
        "z3_status": "sat_optimized",
        "canons": ["CCEO c. 1036 §2", "CIC c. 1292 §2"],
        "benchmark_min_usd": BENCHMARK_MIN_USD,
        "benchmark_max_usd": BENCHMARK_MAX_USD,
        "synthesized_band_min_usd": lo_witness["asset_value_usd"],
        "synthesized_band_max_usd": hi_witness["asset_value_usd"],
        "band_width_usd": hi_witness["asset_value_usd"] - lo_witness["asset_value_usd"] + 1,
        "description": (
            "Z3 Optimize synthesizes the exact USD band (maxSum, 2*maxSum] = "
            "[$3,500,001, $7,000,000] where an Eastern Patriarch with Permanent "
            "Synod consent validly alienates eparchial property inside patriarchal "
            "territory without Full Synod or Apostolic See consent (CCEO c. 1036 §2), "
            "while a Latin Diocesan Bishop without Holy See license acts invalidly "
            "(CIC c. 1292 §2)."
        ),
        "lower_boundary_witness": lo_witness,
        "upper_boundary_witness": hi_witness,
    }

    # Q4.2: Exact Z3 Optimize() Tier-3 escalation boundary (2*maxSum + 1 -> Full Synod required, CCEO c. 1036 §3)
    opt_t3 = z3.Optimize()
    opt_t3.add(base_dom)
    opt_t3.add(
        min_sum == BENCHMARK_MIN_USD,
        max_sum == BENCHMARK_MAX_USD,
        stable_patrimony,
        z3.Not(is_precious),
        z3.Not(is_ex_voto),
        in_patriarchal_church,
        inside_patr_terr,
        owner_kind == 0,
        z3.Not(had_prior_alienations),
        has_eparchial_consents,
        has_patr_perm_synod,
        z3.Not(has_patr_full_synod),
        z3.Not(has_apostolic_see),
        z3.Not(cceo_alienation_valid),
    )
    opt_t3.minimize(asset_val)
    assert opt_t3.check() == z3.sat
    findings["M4_double_max_full_synod_escalation_boundary"] = {
        "z3_status": "sat_optimized",
        "canons": ["CCEO c. 1036 §3", "CCEO c. 1037 n. 3°"],
        "description": (
            "At exactly 2*maxSum + 1 ($7,000,001), Permanent Synod consent becomes "
            "insufficient inside patriarchal territory: CCEO c. 1036 §3 requires "
            "the Patriarch to obtain the consent of the full Synod of Bishops of "
            "the Patriarchal Church (still without requiring Apostolic See consent)."
        ),
        "witness": extract_m4(opt_t3.model()),
    }

    # Q4.2b: Above double maxSum ($7,000,001) WITH Full Synod is VALID inside patriarchal territory (CCEO c. 1036 §3)
    # yet INVALID under CIC c. 1292 §2 without Apostolic See license
    s_t3v = z3.Solver()
    s_t3v.add(base_dom)
    s_t3v.add(
        min_sum == BENCHMARK_MIN_USD,
        max_sum == BENCHMARK_MAX_USD,
        asset_val == 2 * BENCHMARK_MAX_USD + 1,
        stable_patrimony,
        z3.Not(is_precious),
        z3.Not(is_ex_voto),
        in_patriarchal_church,
        inside_patr_terr,
        owner_kind == 0,
        z3.Not(had_prior_alienations),
        has_eparchial_consents,
        has_patr_perm_synod,
        has_patr_full_synod,
        z3.Not(has_apostolic_see),
        cceo_alienation_valid,
        z3.Not(cic_alienation_valid),
    )
    assert s_t3v.check() == z3.sat
    findings["M4_above_double_full_synod_valid_vs_cic_holy_see"] = {
        "z3_status": "sat",
        "canons": ["CCEO c. 1036 §3", "CIC c. 1292 §2"],
        "description": (
            "At $7,000,001 (above 2*maxSum), inside patriarchal territory, "
            "Patriarch + full Synod of Bishops consent validly authorizes "
            "alienation without Apostolic See consent (CCEO c. 1036 §3), whereas "
            "CIC c. 1292 §2 requires Holy See license."
        ),
        "witness": extract_m4(s_t3v.model()),
    }

    # Q4.3: Diaspora collapse (CCEO c. 1036 §4 vs §2) at $5,000,000
    s_diasp = z3.Solver()
    s_diasp.add(base_dom)
    s_diasp.add(
        min_sum == BENCHMARK_MIN_USD,
        max_sum == BENCHMARK_MAX_USD,
        asset_val == 5_000_000,
        stable_patrimony,
        z3.Not(is_precious),
        z3.Not(is_ex_voto),
        in_patriarchal_church,
        z3.Not(inside_patr_terr), # OUTSIDE patriarchal territory
        owner_kind == 0,
        z3.Not(had_prior_alienations),
        has_eparchial_consents,
        has_patr_perm_synod,
        has_patr_full_synod,
        z3.Not(has_apostolic_see),
        z3.Not(cceo_alienation_valid),
        z3.Not(cic_alienation_valid),
    )
    assert s_diasp.check() == z3.sat
    findings["M4_diaspora_c1036_4_holy_see_required"] = {
        "z3_status": "sat",
        "canons": ["CCEO c. 1036 §4", "CIC c. 1292 §2"],
        "description": (
            "For an Eastern Patriarchal Church eparchy outside patriarchal "
            "territory, alienating $5,000,000 of stable patrimony (within "
            "(maxSum, 2*maxSum]) is INVALID even with both Permanent Synod and "
            "Full Synod consent absent Apostolic See consent (CCEO c. 1036 §4)."
        ),
        "witness": extract_m4(s_diasp.model()),
    }

    # Q4.4: Precious / ex-voto sub-threshold trigger (even at $1!)
    opt_ex = z3.Optimize()
    opt_ex.add(base_dom)
    opt_ex.add(
        min_sum == BENCHMARK_MIN_USD,
        max_sum == BENCHMARK_MAX_USD,
        asset_val >= 1,
        stable_patrimony,
        is_ex_voto,
        z3.Not(is_precious),
        in_patriarchal_church,
        inside_patr_terr,
        owner_kind == 0,
        z3.Not(had_prior_alienations),
        has_eparchial_consents,
        has_patr_perm_synod,
        z3.Not(has_patr_full_synod),
        z3.Not(has_apostolic_see),
        z3.Not(cceo_alienation_valid),
        z3.Not(cic_alienation_valid),
    )
    opt_ex.minimize(asset_val)
    assert opt_ex.check() == z3.sat
    findings["M4_ex_voto_sub_threshold_trigger"] = {
        "z3_status": "sat_optimized",
        "canons": ["CCEO c. 1036 §§3-4", "CIC c. 1292 §2"],
        "description": (
            "Even for an ex-voto item valued at $1 (far below minSum), Permanent "
            "Synod consent is insufficient inside patriarchal territory (requiring "
            "the full Synod of Bishops under CCEO c. 1036 §3), while outside "
            "patriarchal territory and in CIC Apostolic See consent is mandatory."
        ),
        "witness": extract_m4(opt_ex.model()),
    }

    # Q4.5: Universal UNSAT #1 — For ALL arbitrary 0 < min_sum < max_sum, inside patriarchal territory,
    # > 2*max_sum or precious/ex-voto ALWAYS requires Full Synod (or Apostolic See) (CCEO c. 1036 §3)
    s_u1 = z3.Solver()
    s_u1.add(base_dom)
    s_u1.add(
        stable_patrimony,
        patr_territorial,
        z3.Or(asset_val > 2 * max_sum, special_asset),
        z3.Not(has_patr_full_synod),
        z3.Not(has_apostolic_see),
        cceo_alienation_valid,
    )
    assert s_u1.check() == z3.unsat
    findings["M4_inside_territory_above_double_or_precious_full_synod_unsat"] = {
        "z3_status": "unsat",
        "canons": ["CCEO c. 1036 §3"],
        "property": (
            "UNSAT (all 0 < minSum < maxSum): Inside patriarchal territory, "
            "alienation exceeding 2*maxSum or involving precious/ex-voto goods "
            "can never be valid without Full Synod of Bishops (or Apostolic See) consent."
        ),
    }

    # Q4.6: Universal UNSAT #2 — For ALL arbitrary 0 < min_sum < max_sum, outside patriarchal territory
    # (or non-patriarchal Church), > max_sum or precious/ex-voto ALWAYS requires Apostolic See (CCEO c. 1036 §4)
    s_u2 = z3.Solver()
    s_u2.add(base_dom)
    s_u2.add(
        stable_patrimony,
        z3.Not(patr_territorial),
        z3.Or(asset_val > max_sum, special_asset),
        z3.Not(has_apostolic_see),
        cceo_alienation_valid,
    )
    assert s_u2.check() == z3.unsat
    findings["M4_outside_territory_holy_see_mandatory_unsat"] = {
        "z3_status": "unsat",
        "canons": ["CCEO c. 1036 §4"],
        "property": (
            "UNSAT (all 0 < minSum < maxSum): Outside patriarchal territory (or "
            "in non-patriarchal Eastern Churches sui iuris), alienation exceeding "
            "maxSum or involving precious/ex-voto goods can never be valid without "
            "Apostolic See consent."
        ),
    }

    # Q4.7: Universal UNSAT #3 — Omitting prior alienations always invalidates consent (CCEO c. 1038 §2)
    s_u3 = z3.Solver()
    s_u3.add(base_dom)
    s_u3.add(had_prior_alienations, z3.Not(expressed_prior), cceo_alienation_valid)
    assert s_u3.check() == z3.unsat
    findings["M4_c1038_2_prior_alienation_disclosure_unsat"] = {
        "z3_status": "unsat",
        "canons": ["CCEO c. 1038 §2"],
        "property": (
            "UNSAT: Failure to express prior alienations when petitioning consent "
            "renders every advice, consent, or confirmation invalid (pro non datis)."
        ),
    }

    elapsed_ms = round((time.perf_counter() - t0) * 1000.0, 2)
    return {
        "name": "Module 4: Eastern Temporal Goods & Patriarchal Alienation Tiers",
        "symbolic_variable_count": 15,
        "elapsed_ms": elapsed_ms,
        "findings": findings,
    }


def main() -> None:
    t_start = time.perf_counter()

    m1 = run_module_1_initiation()
    m2 = run_module_2_marriage()
    m3 = run_module_3_processes()
    m4 = run_module_4_temporal_goods()

    total_elapsed_ms = round((time.perf_counter() - t_start) * 1000.0, 2)
    modules = {
        "module_1_initiation_eucharist": m1,
        "module_2_marriage_form_dispensation": m2,
        "module_3_processes_tribunals_recourse": m3,
        "module_4_temporal_goods_alienation": m4,
    }

    total_vars = sum(m["symbolic_variable_count"] for m in modules.values())
    all_findings = [f for m in modules.values() for f in m["findings"].values()]
    sat_count = sum(1 for f in all_findings if str(f["z3_status"]).startswith("sat"))
    unsat_count = sum(1 for f in all_findings if f["z3_status"] == "unsat")

    report = {
        "z3_version": z3.get_version_string(),
        "total_symbolic_variables": total_vars,
        "total_queries": len(all_findings),
        "sat_witness_queries": sat_count,
        "unsat_invariant_proofs": unsat_count,
        "total_elapsed_ms": total_elapsed_ms,
        "lean_kernel_module": "CanonLaw/EasternCodeCore.lean",
        "modules": modules,
    }

    REPORT_PATH.write_text(json.dumps(report, indent=2) + "\n", encoding="utf-8")

    print(
        f"[cceo_deep_smt] Z3 {report['z3_version']} | "
        f"{total_vars} symbolic vars | {sat_count} SAT witnesses + "
        f"{unsat_count} UNSAT invariants | {total_elapsed_ms:.2f} ms -> {REPORT_PATH}"
    )


if __name__ == "__main__":
    main()
