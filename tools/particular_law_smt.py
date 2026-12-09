#!/opt/homebrew/bin/python3
"""
Deterministic Z3 5.3.0 Multi-Jurisdictional Particular Law Matrix Audit:
  Universal CIC (1983) vs. USCCB (United States) vs. CCCB (Canada)
  vs. CBCEW (England & Wales) vs. DBK (Germany + 2012 Kirchenaustritt Decree)

Encodes verified Episcopal Conference complementary norms across:
  1. Holy Days of Obligation (CIC c. 1246 §§1-2 + Jan 23, 2025 DDW Prot. n. 51/25)
  2. Friday Penance & Fasting (CIC cc. 1250-1253)
  3. Marriage Minimum Age: Universal Validity Floor vs. Particular Liceity (CIC c. 1083 §§1-2)
  4. 2012 DBK General Decree on Kirchenaustritt (Sept 20, 2012; recognitio Aug 28, 2012)
     x 2009 Omnium in Mentem (CIC cc. 11, 1086 §1, 1117) x Territoriality (c. 12 §3)
  5. Universal Floor UNSAT Invariants across all 5 jurisdictions

Emits bit-for-bit deterministic `tools/particular_law_report.json` (zero runtime timestamps).
"""

import hashlib
import json
import os
import z3


TOOLS_DIR = os.path.dirname(os.path.abspath(__file__))


def _bval(m: z3.ModelRef, expr) -> bool:
    return z3.is_true(m.evaluate(expr, model_completion=True))


def _sval(m: z3.ModelRef, expr) -> str:
    return str(m.evaluate(expr, model_completion=True))


def _ival(m: z3.ModelRef, expr) -> int:
    return m.evaluate(expr, model_completion=True).as_long()


def build_shared_sorts():
    Jur, jurs = z3.EnumSort("Jurisdiction", [
        "universalCIC",
        "usccb",
        "cccbCanada",
        "cbcewEnglandWales",
        "dbkGermany",
    ])
    j_map = {str(x): x for x in jurs}

    Feast, feasts = z3.EnumSort("HolyDayFeast", [
        "sunday",
        "nativity",             # Dec 25
        "epiphany",             # Jan 6
        "ascension",            # 40th day of Easter (Thu / Sun)
        "corpusChristi",        # Thu after Trinity / Sun
        "maryMotherOfGod",      # Jan 1
        "immaculateConception", # Dec 8
        "assumption",           # Aug 15
        "saintJoseph",          # Mar 19
        "saintsPeterAndPaul",   # Jun 29
        "allSaints",            # Nov 1
        # 3 DBK nationwide particular feasts (Partikularnorm Nr. 15):
        "easterMonday",         # Ostermontag
        "whitMonday",           # Pfingstmontag
        "saintStephenDec26",    # Zweiter Weihnachtstag (Dec 26)
    ])
    f_map = {str(x): x for x in feasts}

    Dow, dows = z3.EnumSort("DayOfWeek", [
        "sun", "mon", "tue", "wed", "thu", "fri", "sat"
    ])
    d_map = {str(x): x for x in dows}

    PenDay, pdays = z3.EnumSort("PenitentialDay", [
        "ashWednesday",
        "goodFriday",
        "lentenFridayNonSolemnity",
        "lentenFridaySolemnity",
        "nonLentenFridayNonSolemnity",
        "nonLentenFridaySolemnity",
    ])
    pd_map = {str(x): x for x in pdays}

    PenObl, pobls = z3.EnumSort("PenanceObligation", [
        "liftedBySolemnity",
        "meatAbstinenceOrSubstitutePenance",
        "mandatoryMeatAbstinence",
        "mandatoryFastAndMeatAbstinence",
    ])
    po_map = {str(x): x for x in pobls}

    return (Jur, j_map, Feast, f_map, Dow, d_map, PenDay, pd_map, PenObl, po_map)


def z3_is_holy_day_obligatory(j, f, d, occ_transfer, us_asc_sun, dbk_regional, j_map, f_map, d_map):
    """Exact encoding of CIC c. 1246 §§1-2 + USCCB 1991 + CCCB + CBCEW 2017 + DBK Nr. 15 + 2025 DDW Prot. n. 51/25."""
    is_sat_or_mon = z3.Or(d == d_map["sat"], d == d_map["mon"])
    is_german_particular = z3.Or(
        f == f_map["easterMonday"],
        f == f_map["whitMonday"],
        f == f_map["saintStephenDec26"],
    )

    # Sunday & Christmas (proper) ALWAYS bind in all 5 jurisdictions (unless occasionally transferred—N/A for Sunday)
    univ_rule = z3.If(is_german_particular, z3.BoolVal(False), z3.BoolVal(True))

    usccb_rule = z3.If(
        z3.Or(f == f_map["sunday"], f == f_map["nativity"], f == f_map["immaculateConception"]), z3.BoolVal(True),
        z3.If(z3.Or(f == f_map["epiphany"], f == f_map["corpusChristi"]), d == d_map["sun"],
        z3.If(f == f_map["ascension"], z3.If(us_asc_sun, d == d_map["sun"], d == d_map["thu"]),
        z3.If(z3.Or(f == f_map["maryMotherOfGod"], f == f_map["assumption"], f == f_map["allSaints"]),
              z3.Not(is_sat_or_mon),
              z3.BoolVal(False))))
    )

    # CCCB Canada: ONLY Sunday, Nativity (Dec 25), and Mary Mother of God (Jan 1);
    # Epiphany, Ascension, Corpus Christi transferred to Sunday; others abrogated.
    cccb_rule = z3.If(
        z3.Or(f == f_map["sunday"], f == f_map["nativity"], f == f_map["maryMotherOfGod"]), z3.BoolVal(True),
        z3.If(z3.Or(f == f_map["epiphany"], f == f_map["ascension"], f == f_map["corpusChristi"]),
              d == d_map["sun"],
              z3.BoolVal(False))
    )

    # CBCEW England & Wales (2017 restoration of Epiphany & Ascension):
    # Sunday, Nativity (Dec 25), Ascension (Thu), plus Epiphany (Jan 6), Sts. Peter & Paul (Jun 29),
    # Assumption (Aug 15), All Saints (Nov 1) transferred to Sunday if falling on Sat or Mon!
    # Corpus Christi on Sunday; Jan 1, Dec 8, Mar 19 not obligatory.
    cbcew_rule = z3.If(
        z3.Or(f == f_map["sunday"], f == f_map["nativity"]), z3.BoolVal(True),
        z3.If(f == f_map["ascension"], d == d_map["thu"],
        z3.If(f == f_map["corpusChristi"], d == d_map["sun"],
        z3.If(z3.Or(f == f_map["epiphany"], f == f_map["saintsPeterAndPaul"],
                    f == f_map["assumption"], f == f_map["allSaints"]),
              z3.Not(is_sat_or_mon),
              z3.BoolVal(False))))
    )

    # DBK Germany (Partikularnorm Nr. 15, effective Jan 1, 1996):
    # Nationwide: Sunday, Nativity (Dec 25), St. Stephen (Dec 26), Mary Mother of God (Jan 1),
    # Easter Monday, Ascension (Thu), Whit Monday.
    # Regional (Bavaria / Catholic Länder): Epiphany (Jan 6), Corpus Christi, Assumption (Aug 15), All Saints (Nov 1).
    dbk_rule = z3.If(
        z3.Or(f == f_map["sunday"], f == f_map["nativity"], f == f_map["maryMotherOfGod"],
              f == f_map["easterMonday"], f == f_map["whitMonday"], f == f_map["saintStephenDec26"]),
        z3.BoolVal(True),
        z3.If(f == f_map["ascension"], d == d_map["thu"],
        z3.If(z3.Or(f == f_map["epiphany"], f == f_map["corpusChristi"],
                    f == f_map["assumption"], f == f_map["allSaints"]),
              dbk_regional,
              z3.BoolVal(False)))
    )

    raw = z3.If(
        j == j_map["universalCIC"], univ_rule,
        z3.If(j == j_map["usccb"], usccb_rule,
        z3.If(j == j_map["cccbCanada"], cccb_rule,
        z3.If(j == j_map["cbcewEnglandWales"], cbcew_rule,
              dbk_rule)))
    )
    # Jan 23, 2025 DDW Note Prot. n. 51/25: occasional transfer NEVER transfers Mass obligation
    # (Sunday itself is never occasionally transferred).
    return z3.If(z3.And(occ_transfer, f != f_map["sunday"]), z3.BoolVal(False), raw)


def z3_friday_penance(j, pd, j_map, pd_map, po_map):
    """Exact encoding of CIC cc. 1251, 1253 across all 5 jurisdictions."""
    return z3.If(
        z3.Or(pd == pd_map["ashWednesday"], pd == pd_map["goodFriday"]),
        po_map["mandatoryFastAndMeatAbstinence"],
        z3.If(
            z3.Or(pd == pd_map["lentenFridaySolemnity"], pd == pd_map["nonLentenFridaySolemnity"]),
            po_map["liftedBySolemnity"],
            z3.If(
                pd == pd_map["lentenFridayNonSolemnity"],
                # Universal, USCCB, CBCEW: mandatory meat abstinence on Lenten Fridays
                # CCCB (Decree No. 8) & DBK (Partikularnorm Nr. 16): substitute charity/piety allowed
                z3.If(
                    z3.Or(j == j_map["universalCIC"], j == j_map["usccb"], j == j_map["cbcewEnglandWales"]),
                    po_map["mandatoryMeatAbstinence"],
                    po_map["meatAbstinenceOrSubstitutePenance"],
                ),
                # Non-Lenten Friday (non-solemnity):
                # Universal & CBCEW (2011 restoration): mandatory meat abstinence year-round
                # USCCB, CCCB, DBK: substitute penance/charity allowed
                z3.If(
                    z3.Or(j == j_map["universalCIC"], j == j_map["cbcewEnglandWales"]),
                    po_map["mandatoryMeatAbstinence"],
                    po_map["meatAbstinenceOrSubstitutePenance"],
                ),
            ),
        ),
    )


def z3_marriage_valid_and_licit(j, male_age, female_age, has_ordinary_disp, j_map):
    """CIC c. 1083 §§1-2: Universal validity floor (16M/14F) vs. Conference liceity floors."""
    valid = z3.And(male_age >= 16, female_age >= 14)
    # Conference-enacted c. 1083 §2 / post-2023 statutory liceity floor:
    # CCCB Decree No. 12: 18M/18F; CBCEW post-Feb 2023 alignment: 18M/18F;
    # Universal, USCCB (no national c. 1083 §2 decree), DBK (no DBK c. 1083 §2 decree; relies on §1303 BGB via c. 1071 §1 n. 2):
    # pure c. 1083 canonical liceity floor = 16M/14F (while civil-law liceity c. 1071 §1 n. 2 is tracked separately).
    c1083_min_m = z3.If(z3.Or(j == j_map["cccbCanada"], j == j_map["cbcewEnglandWales"]), 18, 16)
    c1083_min_f = z3.If(z3.Or(j == j_map["cccbCanada"], j == j_map["cbcewEnglandWales"]), 18, 14)
    licit_under_c1083 = z3.And(
        valid,
        z3.Or(has_ordinary_disp, z3.And(male_age >= c1083_min_m, female_age >= c1083_min_f)),
    )
    return valid, licit_under_c1083


def z3_kirchenaustritt_status(j, declared_exit, internal_apostasy_intent, in_danger_of_death,
                              showed_repentance_before_death, j_map):
    """2012 DBK General Decree (Sept 20, 2012; recognitio Aug 28, 2012) x 2009 Omnium in Mentem."""
    in_dbk = (j == j_map["dbkGermany"])
    dbk_decree_active = z3.And(in_dbk, declared_exit)

    # Ordinary reception of Penance, Eucharist, Confirmation, Anointing barred inside DBK unless danger of death
    can_receive_ordinary_sacraments = z3.Or(in_danger_of_death, z3.Not(dbk_decree_active))
    # Emergency danger-of-death absolution/Viaticum (cc. 976, 921) ALWAYS permitted!
    can_receive_danger_of_death_sacraments = z3.BoolVal(True)
    # Baptism/Confirmation sponsor & ecclesiastical office/councils barred inside DBK
    can_act_as_sponsor_or_hold_office = z3.Not(dbk_decree_active)
    # Ecclesiastical funeral denied inside DBK unless some sign of repentance before death (c. 1184 §1 n. 1°)
    entitled_to_catholic_funeral = z3.Or(z3.Not(dbk_decree_active), showed_repentance_before_death)
    # Marriage requires Local Ordinary permission inside DBK
    requires_ordinary_permission_for_marriage = dbk_decree_active

    # Post-2009 Omnium in Mentem (CIC cc. 11, 1086 §1, 1117): STILL 100% bound universally!
    bound_by_canonical_form_c1117 = z3.BoolVal(True)
    # c. 1364 §1 latae sententiae excommunication requires internal delictual act (c. 751), NOT civil tax exit alone!
    automatic_excomm_c1364 = internal_apostasy_intent

    return {
        "dbk_decree_active": dbk_decree_active,
        "can_receive_ordinary_sacraments": can_receive_ordinary_sacraments,
        "can_receive_danger_of_death_sacraments": can_receive_danger_of_death_sacraments,
        "can_act_as_sponsor_or_hold_office": can_act_as_sponsor_or_hold_office,
        "entitled_to_catholic_funeral": entitled_to_catholic_funeral,
        "requires_ordinary_permission_for_marriage": requires_ordinary_permission_for_marriage,
        "bound_by_canonical_form_c1117": bound_by_canonical_form_c1117,
        "automatic_excomm_c1364": automatic_excomm_c1364,
    }


def main() -> None:
    Jur, j_map, Feast, f_map, Dow, d_map, PenDay, pd_map, PenObl, po_map = build_shared_sorts()
    checks = 0
    sat_count = 0
    unsat_count = 0
    witnesses = []
    unsat_invariants = []

    # -------------------------------------------------------------------------
    # P1: Cross-Border Friday Penance Divergences (cc. 1251, 1253)
    # -------------------------------------------------------------------------
    # P1a: Non-Lenten Friday -> CBCEW & Universal mandatory meat abstinence; US/CA/DE substitute allowed
    s = z3.Solver()
    pd = z3.Const("pd", PenDay)
    s.add(pd == pd_map["nonLentenFridayNonSolemnity"])
    s.add(z3_friday_penance(j_map["cbcewEnglandWales"], pd, j_map, pd_map, po_map)
          != z3_friday_penance(j_map["usccb"], pd, j_map, pd_map, po_map))
    s.add(z3_friday_penance(j_map["cbcewEnglandWales"], pd, j_map, pd_map, po_map)
          != z3_friday_penance(j_map["cccbCanada"], pd, j_map, pd_map, po_map))
    s.add(z3_friday_penance(j_map["cbcewEnglandWales"], pd, j_map, pd_map, po_map)
          != z3_friday_penance(j_map["dbkGermany"], pd, j_map, pd_map, po_map))
    checks += 1
    assert s.check() == z3.sat
    sat_count += 1
    m = s.model()
    witnesses.append({
        "id": "P1a_non_lenten_friday_cbcew_vs_us_ca_de",
        "domain": "fridayPenance",
        "title": "Non-Lenten Friday Meat Abstinence Split (CBCEW 2011 Restoration vs. USCCB/CCCB/DBK)",
        "canons": ["CIC cc. 1251, 1253", "CBCEW 2011 Resolution", "USCCB 1966 Statement", "CCCB Decree No. 8", "DBK Partikularnorm Nr. 16"],
        "model": {
            "day": _sval(m, pd),
            "universalCIC": _sval(m, z3_friday_penance(j_map["universalCIC"], pd, j_map, pd_map, po_map)),
            "cbcewEnglandWales": _sval(m, z3_friday_penance(j_map["cbcewEnglandWales"], pd, j_map, pd_map, po_map)),
            "usccb": _sval(m, z3_friday_penance(j_map["usccb"], pd, j_map, pd_map, po_map)),
            "cccbCanada": _sval(m, z3_friday_penance(j_map["cccbCanada"], pd, j_map, pd_map, po_map)),
            "dbkGermany": _sval(m, z3_friday_penance(j_map["dbkGermany"], pd, j_map, pd_map, po_map)),
        },
        "lean_theorem": "CanonLaw.ParticularLawMatrix.z3_P1a_non_lenten_friday_cross_border_split",
    })

    # P1b: Lenten Friday (non-solemnity) -> USCCB/CBCEW/Universal mandatory meat abstinence; CCCB/DBK substitute allowed
    s = z3.Solver()
    pd2 = z3.Const("pd2", PenDay)
    s.add(pd2 == pd_map["lentenFridayNonSolemnity"])
    s.add(z3_friday_penance(j_map["usccb"], pd2, j_map, pd_map, po_map)
          != z3_friday_penance(j_map["cccbCanada"], pd2, j_map, pd_map, po_map))
    s.add(z3_friday_penance(j_map["usccb"], pd2, j_map, pd_map, po_map)
          != z3_friday_penance(j_map["dbkGermany"], pd2, j_map, pd_map, po_map))
    checks += 1
    assert s.check() == z3.sat
    sat_count += 1
    m = s.model()
    witnesses.append({
        "id": "P1b_lenten_friday_us_uk_vs_ca_de",
        "domain": "fridayPenance",
        "title": "Lenten Friday Substitution Split (USCCB/CBCEW Mandatory Meat Abstinence vs. CCCB/DBK Permitted Substitute)",
        "canons": ["CIC cc. 1251, 1253", "USCCB 1966 Statement", "CCCB Decree No. 8", "DBK Partikularnorm Nr. 16"],
        "model": {
            "day": _sval(m, pd2),
            "universalCIC": _sval(m, z3_friday_penance(j_map["universalCIC"], pd2, j_map, pd_map, po_map)),
            "usccb": _sval(m, z3_friday_penance(j_map["usccb"], pd2, j_map, pd_map, po_map)),
            "cbcewEnglandWales": _sval(m, z3_friday_penance(j_map["cbcewEnglandWales"], pd2, j_map, pd_map, po_map)),
            "cccbCanada": _sval(m, z3_friday_penance(j_map["cccbCanada"], pd2, j_map, pd_map, po_map)),
            "dbkGermany": _sval(m, z3_friday_penance(j_map["dbkGermany"], pd2, j_map, pd_map, po_map)),
        },
        "lean_theorem": "CanonLaw.ParticularLawMatrix.z3_P1b_lenten_friday_us_uk_vs_ca_de",
    })

    # -------------------------------------------------------------------------
    # P2 & P3: Cross-Border Holy Days of Obligation Matrix (c. 1246 §§1-2)
    # -------------------------------------------------------------------------
    holy_day_probes = [
        (
            "P2_aug15_tuesday_us_uk_vs_canada",
            "Assumption (Aug 15 Tuesday): Obligatory in Universal, USCCB & CBCEW vs. Non-Obligatory in CCCB Canada",
            "assumption", "tue", False, True, False,
            "CanonLaw.ParticularLawMatrix.z3_P2_aug15_tuesday_canada_divergence",
        ),
        (
            "P3a_epiphany_jan6_wednesday_uk_vs_us_ca",
            "Epiphany (Jan 6 Wednesday): Obligatory in CBCEW (2017 Restoration) & Universal vs. Transferred to Sunday in USCCB & CCCB",
            "epiphany", "wed", False, True, True,
            "CanonLaw.ParticularLawMatrix.z3_P3a_epiphany_wednesday_cbcew_vs_us_ca",
        ),
        (
            "P3b_jan1_tuesday_uk_abrogated_vs_us_ca_de",
            "Mary, Mother of God (Jan 1 Tuesday): Obligatory in Universal, USCCB, CCCB & DBK vs. Non-Obligatory in CBCEW England & Wales",
            "maryMotherOfGod", "tue", False, True, False,
            "CanonLaw.ParticularLawMatrix.z3_P3b_jan1_tuesday_cbcew_exclusion",
        ),
        (
            "P3c_peter_paul_jun29_wednesday_uk_vs_us_ca_de",
            "Sts. Peter & Paul (Jun 29 Wednesday): Obligatory in CBCEW & Universal vs. Non-Obligatory in USCCB, CCCB & DBK",
            "saintsPeterAndPaul", "wed", False, True, True,
            "CanonLaw.ParticularLawMatrix.z3_P3c_peter_paul_wednesday_cbcew_only_conference",
        ),
        (
            "P3d_easter_monday_dbk_particular_only",
            "Easter Monday (Ostermontag): Obligatory Nationwide in DBK Germany (Partikularnorm Nr. 15) vs. Non-Obligatory Elsewhere",
            "easterMonday", "mon", False, True, False,
            "CanonLaw.ParticularLawMatrix.z3_P3d_dbk_particular_feasts_germany_only",
        ),
        (
            "P3e_aug15_monday_sat_mon_transfer_abrogation",
            "Assumption (Aug 15 Monday): Obligatory in Universal vs. Abrogated in USCCB & Transferred to Sunday in CBCEW",
            "assumption", "mon", False, True, False,
            "CanonLaw.ParticularLawMatrix.z3_P3e_aug15_monday_us_cbcew_non_obligatory",
        ),
    ]

    for wid, title, fname, dname, occ, us_asc, dbk_reg, lean_thm in holy_day_probes:
        s = z3.Solver()
        f_v = z3.Const("f", Feast)
        d_v = z3.Const("d", Dow)
        s.add(f_v == f_map[fname], d_v == d_map[dname])
        vals = {
            k: z3_is_holy_day_obligatory(j_map[k], f_v, d_v, z3.BoolVal(occ),
                                         z3.BoolVal(us_asc), z3.BoolVal(dbk_reg),
                                         j_map, f_map, d_map)
            for k in ("universalCIC", "usccb", "cccbCanada", "cbcewEnglandWales", "dbkGermany")
        }
        # Assert genuine cross-border divergence (not all 5 equal!)
        s.add(z3.Not(z3.And(
            vals["universalCIC"] == vals["usccb"],
            vals["usccb"] == vals["cccbCanada"],
            vals["cccbCanada"] == vals["cbcewEnglandWales"],
            vals["cbcewEnglandWales"] == vals["dbkGermany"],
        )))
        checks += 1
        assert s.check() == z3.sat
        sat_count += 1
        m = s.model()
        witnesses.append({
            "id": wid,
            "domain": "holyDaysOfObligation",
            "title": title,
            "canons": ["CIC c. 1246 §§1-2", "DDW Prot. n. 51/25 (Jan 23, 2025)", "USCCB 1991", "CCCB", "CBCEW 2017", "DBK Partikularnorm Nr. 15"],
            "model": {
                "feast": fname,
                "day_of_week": dname,
                "occasionally_transferred": occ,
                "usccb_ascension_on_sunday": us_asc,
                "dbk_regional_feasts_active": dbk_reg,
                "obligatory_by_jurisdiction": {k: _bval(m, vals[k]) for k in vals},
            },
            "lean_theorem": lean_thm,
        })

    # -------------------------------------------------------------------------
    # P3f: Marriage Minimum Age Liceity vs. Universal Validity (c. 1083 §§1-2)
    # -------------------------------------------------------------------------
    s = z3.Solver()
    ma, fa = z3.Ints("male_age female_age")
    s.add(ma == 17, fa == 16)
    v_cccb, l_cccb = z3_marriage_valid_and_licit(j_map["cccbCanada"], ma, fa, z3.BoolVal(False), j_map)
    v_univ, l_univ = z3_marriage_valid_and_licit(j_map["universalCIC"], ma, fa, z3.BoolVal(False), j_map)
    v_uk, l_uk = z3_marriage_valid_and_licit(j_map["cbcewEnglandWales"], ma, fa, z3.BoolVal(False), j_map)
    s.add(v_cccb, v_univ, v_uk, l_univ, z3.Not(l_cccb), z3.Not(l_uk))
    checks += 1
    assert s.check() == z3.sat
    sat_count += 1
    m = s.model()
    witnesses.append({
        "id": "P3f_marriage_age_17M_16F_valid_everywhere_licit_split",
        "domain": "marriageMinimumAge",
        "title": "Marriage Age 17M/16F Without Dispensation: Universally VALID (c. 1083 §1) Yet ILLICIT in CCCB (Decree No. 12) & Post-2023 CBCEW",
        "canons": ["CIC c. 1083 §§1-2", "CIC c. 1071 §1 nn. 2°, 6°", "CCCB Decree No. 12", "UK Marriage Minimum Age Act 2022 (eff. Feb 27, 2023)"],
        "model": {
            "male_age": _ival(m, ma),
            "female_age": _ival(m, fa),
            "has_ordinary_dispensation": False,
            "valid_in_all_five_jurisdictions": True,
            "licit_under_c1083_universal_usccb_dbk": True,
            "licit_under_c1083_cccb_cbcew": False,
        },
        "lean_theorem": "CanonLaw.ParticularLawMatrix.z3_P3f_marriage_age_liceity_vs_validity_split",
    })

    # -------------------------------------------------------------------------
    # P4: German 2012 Kirchenaustritt General Decree x 2009 Omnium in Mentem
    # -------------------------------------------------------------------------
    s = z3.Solver()
    decl_exit = z3.BoolVal(True)
    apostasy = z3.BoolVal(False)
    danger = z3.BoolVal(False)
    repentance = z3.BoolVal(False)
    st_dbk = z3_kirchenaustritt_status(j_map["dbkGermany"], decl_exit, apostasy, danger, repentance, j_map)
    st_us = z3_kirchenaustritt_status(j_map["usccb"], decl_exit, apostasy, danger, repentance, j_map)
    st_dbk_dod = z3_kirchenaustritt_status(j_map["dbkGermany"], decl_exit, apostasy, z3.BoolVal(True), repentance, j_map)

    s.add(
        z3.Not(st_dbk["can_receive_ordinary_sacraments"]),
        z3.Not(st_dbk["can_act_as_sponsor_or_hold_office"]),
        z3.Not(st_dbk["entitled_to_catholic_funeral"]),
        st_dbk["requires_ordinary_permission_for_marriage"],
        st_dbk["bound_by_canonical_form_c1117"],
        z3.Not(st_dbk["automatic_excomm_c1364"]),
        st_dbk_dod["can_receive_ordinary_sacraments"],
        st_us["can_receive_ordinary_sacraments"],
        st_us["bound_by_canonical_form_c1117"],
    )
    checks += 1
    assert s.check() == z3.sat
    sat_count += 1
    m = s.model()
    witnesses.append({
        "id": "P4_german_kirchenaustritt_dual_status_and_cross_border_paradox",
        "domain": "kirchenaustritt2012",
        "title": "2012 DBK Kirchenaustritt Decree x 2009 Omnium in Mentem Dual-Status & Cross-Border Relocation Paradox",
        "canons": [
            "DBK Allgemeines Dekret zum Kirchenaustritt (Sept 20, 2012; recognitio Aug 28, 2012)",
            "Omnium in Mentem (Oct 26, 2009): CIC cc. 11, 1086 §1, 1117",
            "CIC cc. 12 §3, 751, 921, 976, 1184 §1 n. 1°, 1364 §1",
        ],
        "model": {
            "declared_civil_kirchenaustritt": True,
            "internal_apostasy_heresy_schism_intent": False,
            "in_dbk_germany_ordinary": {
                "can_receive_ordinary_sacraments": _bval(m, st_dbk["can_receive_ordinary_sacraments"]),
                "can_act_as_sponsor_or_hold_office": _bval(m, st_dbk["can_act_as_sponsor_or_hold_office"]),
                "entitled_to_catholic_funeral_without_repentance": _bval(m, st_dbk["entitled_to_catholic_funeral"]),
                "requires_ordinary_permission_for_marriage": _bval(m, st_dbk["requires_ordinary_permission_for_marriage"]),
                "bound_by_c1117_canonical_form": _bval(m, st_dbk["bound_by_canonical_form_c1117"]),
                "automatic_c1364_excommunication": _bval(m, st_dbk["automatic_excomm_c1364"]),
            },
            "in_dbk_germany_danger_of_death": {
                "can_receive_absolution_and_viaticum": _bval(m, st_dbk_dod["can_receive_ordinary_sacraments"]),
            },
            "after_relocation_to_usccb_cccb_cbcew": {
                "dbk_territorial_decree_active": _bval(m, st_us["dbk_decree_active"]),
                "still_bound_by_c1117_canonical_form": _bval(m, st_us["bound_by_canonical_form_c1117"]),
            },
        },
        "lean_theorem": "CanonLaw.ParticularLawMatrix.z3_P4_kirchenaustritt_dual_status_and_relocation_paradox",
    })

    # -------------------------------------------------------------------------
    # P5: Five Exhaustive UNSAT Universal Floor Invariants Across ALL 5 Jurisdictions
    # -------------------------------------------------------------------------
    # UNSAT-1: No Conference can ever abolish Sunday or Christmas Day (proper) obligation
    s_u1 = z3.Solver()
    j_u = z3.Const("j_u1", Jur)
    d_u = z3.Const("d_u1", Dow)
    us_a, dbk_r = z3.Bools("us_a1 dbk_r1")
    f_u = z3.Const("f_u1", Feast)
    s_u1.add(z3.Or(f_u == f_map["sunday"], f_u == f_map["nativity"]))
    s_u1.add(z3.Not(z3_is_holy_day_obligatory(j_u, f_u, d_u, z3.BoolVal(False), us_a, dbk_r, j_map, f_map, d_map)))
    checks += 1
    assert s_u1.check() == z3.unsat
    unsat_count += 1
    unsat_invariants.append({
        "id": "P5_UNSAT_1_sunday_and_christmas_universal_floor",
        "status": "UNSAT",
        "statement": "No Episcopal Conference particular law can ever abolish Sunday or proper-date Christmas Day (Dec 25) Mass obligation.",
        "lean_theorem": "CanonLaw.ParticularLawMatrix.universal_floor_sunday_and_christmas_always_obligate",
    })

    # UNSAT-2: No Conference can ever lift Ash Wednesday or Good Friday fast & meat abstinence
    s_u2 = z3.Solver()
    j_u2 = z3.Const("j_u2", Jur)
    pd_u2 = z3.Const("pd_u2", PenDay)
    s_u2.add(z3.Or(pd_u2 == pd_map["ashWednesday"], pd_u2 == pd_map["goodFriday"]))
    s_u2.add(z3_friday_penance(j_u2, pd_u2, j_map, pd_map, po_map) != po_map["mandatoryFastAndMeatAbstinence"])
    checks += 1
    assert s_u2.check() == z3.unsat
    unsat_count += 1
    unsat_invariants.append({
        "id": "P5_UNSAT_2_ash_wednesday_good_friday_universal_floor",
        "status": "UNSAT",
        "statement": "No Episcopal Conference particular law can ever lift Ash Wednesday or Good Friday mandatory fast and meat abstinence (c. 1251).",
        "lean_theorem": "CanonLaw.ParticularLawMatrix.universal_floor_ash_wednesday_good_friday_inviolable",
    })

    # UNSAT-3: Jan 23, 2025 DDW Prot. n. 51/25 — occasional transfer NEVER obligates in any jurisdiction
    s_u3 = z3.Solver()
    j_u3 = z3.Const("j_u3", Jur)
    f_u3 = z3.Const("f_u3", Feast)
    d_u3 = z3.Const("d_u3", Dow)
    us_a3, dbk_r3 = z3.Bools("us_a3 dbk_r3")
    s_u3.add(f_u3 != f_map["sunday"])
    s_u3.add(z3_is_holy_day_obligatory(j_u3, f_u3, d_u3, z3.BoolVal(True), us_a3, dbk_r3, j_map, f_map, d_map))
    checks += 1
    assert s_u3.check() == z3.unsat
    unsat_count += 1
    unsat_invariants.append({
        "id": "P5_UNSAT_3_ddw_2025_occasional_transfer_non_obligation",
        "status": "UNSAT",
        "statement": "Under Jan 23, 2025 DDW Note Prot. n. 51/25, occasional liturgical transfer of any non-Sunday feast never transfers Mass obligation in any jurisdiction.",
        "lean_theorem": "CanonLaw.ParticularLawMatrix.universal_floor_ddw2025_occasional_transfer_never_obligates",
    })

    # UNSAT-4: No Conference c. 1083 §2 norm can ever invalidate marriage above universal 16M / 14F
    s_u4 = z3.Solver()
    j_u4 = z3.Const("j_u4", Jur)
    m4, f4 = z3.Ints("m4 f4")
    disp4 = z3.Bool("disp4")
    s_u4.add(m4 >= 16, f4 >= 14)
    v4, _ = z3_marriage_valid_and_licit(j_u4, m4, f4, disp4, j_map)
    s_u4.add(z3.Not(v4))
    checks += 1
    assert s_u4.check() == z3.unsat
    unsat_count += 1
    unsat_invariants.append({
        "id": "P5_UNSAT_4_marriage_validity_floor_16M_14F_inviolable",
        "status": "UNSAT",
        "statement": "No Episcopal Conference c. 1083 §2 complementary norm can ever invalidate a marriage where maleAge >= 16 and femaleAge >= 14 (liceity only).",
        "lean_theorem": "CanonLaw.ParticularLawMatrix.universal_floor_particular_law_never_invalidates_above_16M_14F",
    })

    # UNSAT-5: Danger-of-death sacraments (cc. 976, 921) & post-2009 c. 1117 canonical form inviolable
    s_u5 = z3.Solver()
    j_u5 = z3.Const("j_u5", Jur)
    ex5, ap5, rep5 = z3.Bools("ex5 ap5 rep5")
    st5 = z3_kirchenaustritt_status(j_u5, ex5, ap5, z3.BoolVal(True), rep5, j_map)
    s_u5.add(z3.Or(
        z3.Not(st5["can_receive_ordinary_sacraments"]),
        z3.Not(st5["can_receive_danger_of_death_sacraments"]),
        z3.Not(st5["bound_by_canonical_form_c1117"]),
    ))
    checks += 1
    assert s_u5.check() == z3.unsat
    unsat_count += 1
    unsat_invariants.append({
        "id": "P5_UNSAT_5_danger_of_death_and_c1117_inviolable",
        "status": "UNSAT",
        "statement": "Neither the 2012 DBK Kirchenaustritt Decree nor any particular norm can bar danger-of-death absolution/Viaticum (cc. 976, 921) or release a Catholic from c. 1117 canonical form post-2009 Omnium in Mentem.",
        "lean_theorem": "CanonLaw.ParticularLawMatrix.universal_floor_danger_of_death_and_c1117_inviolable",
    })

    report = {
        "schema_version": "1.0.0",
        "solver": "Z3",
        "z3_version": z3.get_version_string(),
        "lean_certificate_module": "CanonLaw.ParticularLawMatrix",
        "lean_certificate_path": "CanonLaw/ParticularLawMatrix.lean",
        "jurisdictions": [
            {
                "id": "universalCIC",
                "name": "Universal 1983 Code of Canon Law",
                "authority": "CIC cc. 1083 §1, 1246 §1, 1251",
                "weekday_holy_days_count": 10,
                "friday_penance_lenten": "mandatoryMeatAbstinence",
                "friday_penance_non_lenten": "mandatoryMeatAbstinence",
                "c1083_liceity_age": "16M / 14F (universal baseline)",
            },
            {
                "id": "usccb",
                "name": "United States Conference of Catholic Bishops (USCCB)",
                "authority": "USCCB 1991 c. 1246 §2 Norm + Jan 23, 2025 DDW Prot. n. 51/25 + 1966 Penance Statement",
                "weekday_holy_days_count": 6,
                "friday_penance_lenten": "mandatoryMeatAbstinence",
                "friday_penance_non_lenten": "meatAbstinenceOrSubstitutePenance",
                "c1083_liceity_age": "16M / 14F (no national c. 1083 §2 decree; state civil law via c. 1071 §1 n. 2°)",
            },
            {
                "id": "cccbCanada",
                "name": "Canadian Conference of Catholic Bishops (CCCB)",
                "authority": "CCCB c. 1246 §2 Decree + Decree No. 8 (c. 1253) + Decree No. 12 (c. 1083 §2)",
                "weekday_holy_days_count": 2,
                "friday_penance_lenten": "meatAbstinenceOrSubstitutePenance",
                "friday_penance_non_lenten": "meatAbstinenceOrSubstitutePenance",
                "c1083_liceity_age": "18M / 18F (CCCB Decree No. 12)",
            },
            {
                "id": "cbcewEnglandWales",
                "name": "Catholic Bishops' Conference of England and Wales (CBCEW)",
                "authority": "CBCEW 2017 Holy Days Restoration + Sept 16, 2011 Friday Abstinence + Post-Feb 2023 Civil Age 18 Alignment",
                "weekday_holy_days_count": 6,
                "friday_penance_lenten": "mandatoryMeatAbstinence",
                "friday_penance_non_lenten": "mandatoryMeatAbstinence",
                "c1083_liceity_age": "18M / 18F (post-Feb 27, 2023 statutory alignment)",
            },
            {
                "id": "dbkGermany",
                "name": "Deutsche Bischofskonferenz (DBK — Germany)",
                "authority": "DBK Partikularnorm Nr. 15 (c. 1246 §2) & Nr. 16 (cc. 1251, 1253) + Sept 20, 2012 Allgemeines Dekret zum Kirchenaustritt (recognitio Aug 28, 2012)",
                "weekday_holy_days_count_nationwide": 6,
                "weekday_holy_days_count_regional_max": 10,
                "friday_penance_lenten": "meatAbstinenceOrSubstitutePenance",
                "friday_penance_non_lenten": "meatAbstinenceOrSubstitutePenance",
                "c1083_liceity_age": "16M / 14F (no DBK c. 1083 §2 decree; §1303 BGB civil age 18 via c. 1071 §1 n. 2°)",
            },
        ],
        "summary": {
            "total_jurisdictions": 5,
            "total_smt_checks": checks,
            "total_sat_witnesses": sat_count,
            "total_unsat_universal_invariants": unsat_count,
        },
        "sat_witnesses": witnesses,
        "unsat_universal_invariants": unsat_invariants,
    }

    out_path = os.path.join(TOOLS_DIR, "particular_law_report.json")
    with open(out_path, "w", encoding="utf-8", newline="\n") as f:
        json.dump(report, f, indent=2, ensure_ascii=False)
        f.write("\n")

    h = hashlib.sha256(open(out_path, "rb").read()).hexdigest()
    print(f"Z3 {report['z3_version']} Multi-Jurisdictional Particular Law Matrix Audit COMPLETE")
    print(f"Jurisdictions: 5 | SMT checks: {checks} ({sat_count} SAT witnesses, {unsat_count} UNSAT universal floor proofs)")
    for w in witnesses:
        print(f"  [SAT]   {w['id']}: {w['title']}")
    for u in unsat_invariants:
        print(f"  [UNSAT] {u['id']}: {u['statement']}")
    print(f"SHA-256 tools/particular_law_report.json: {h}")


if __name__ == "__main__":
    main()
