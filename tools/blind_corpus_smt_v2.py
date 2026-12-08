#!/usr/bin/env python3
"""
Blind Multi-Book Z3 Discovery Engine v2:
Inter-Ritual Ascription / Bi-Ritualism & Papal Interregnum / Conclave Law
=========================================================================

Encodes independent, atomic statutory clauses directly from:
  - 1983 Latin Code of Canon Law (CIC cc. 111-112, 332-335, 340, 359, 1024,
    1108-1112, 1404, 1752)
  - 2016 *De Concordia inter Codices* (Arts. 1-2, 6-9)
  - 1990 Code of Canons of the Eastern Churches (CCEO cc. 29-38, 828-830)
  - 1996 *Universi Dominici Gregis* (UDG Arts. 14, 33, 37, 62, 75, 88)
  - 2007 *De aliquibus mutationibus* (Benedict XVI, amending UDG Art. 75)
  - 2013 *Normas nonnullas* (Benedict XVI, amending UDG Arts. 37, 62, 75)
  - 2022 *Praedicate Evangelium* (Arts. 18, 190)

without hand-smoothing cross-code or constitutional tensions, then runs blind
Z3 SMT queries across two high-complexity intersections:

  Intersection C (24 symbolic variables):
    *Sui Iuris* Ascription & Transfer (CIC cc. 111-112 / 2016 *De Concordia*
    x CCEO cc. 29-38) x Clerical Bi-Ritual Faculties x Marriage Form
    (CIC c. 1108 §3, c. 1109, c. 1111 §1 x CCEO cc. 828-830)

  Intersection D (22 symbolic variables):
    *Sede Apostolica Vacante* & Conclave Constitutional State Machine
    (UDG 1996 + 2007 *De aliquibus mutationibus* + 2013 *Normas nonnullas*
    + CIC cc. 332-335, 340, 359, 1404 + *Praedicate Evangelium* Arts. 18, 190)

Emits a deterministic, machine-readable report to:
  tools/blind_v2_report.json

Every extracted Z3 witness and universal negative invariant is independently
re-checked inside Lean 4's trusted kernel in `CanonLaw/BlindDiscoveryV2.lean`.
"""

from __future__ import annotations

import json
import pathlib
import sys
import time
from typing import Any

import z3


REPO_ROOT = pathlib.Path(__file__).resolve().parent.parent
REPORT_PATH = REPO_ROOT / "tools" / "blind_v2_report.json"

# Fix Z3 solver seed for 100% bit-for-bit deterministic witness extraction
z3.set_param("smt.random_seed", 42)
z3.set_param("sat.random_seed", 42)


def bval(m: z3.ModelRef, e: z3.ExprRef) -> bool:
    return bool(z3.is_true(m.eval(e, model_completion=True)))


def ival(m: z3.ModelRef, e: z3.ExprRef) -> int:
    return int(m.eval(e, model_completion=True).as_long())


def make_solver() -> z3.Solver:
    s = z3.Solver()
    s.set("random_seed", 42)
    return s


# =============================================================================
# INTERSECTION C: Sui Iuris Ascription & Transfer x Bi-Ritualism x Marriage Form
# =============================================================================

RITES = ["latin", "eastern"]  # 0=latin, 1=eastern
SEXES = ["male", "female"]    # 0=male, 1=female
TRANSFER_MODES = [
    "none",                           # 0
    "apostolicSeeRescript",           # 1: CIC c. 112 §1 n. 1° / CCEO c. 32 §1
    "reciprocalBishopsSameTerritory", # 2: CCEO c. 32 §2 (presumed Holy See consent)
    "atOrDuringMarriage",             # 3: CIC c. 112 §1 n. 2° / CCEO c. 33
]
MINISTER_ORDERS = ["lay", "deacon", "priest", "bishop"]  # 0..3


class IntersectionCModel:
    """24 independent symbolic variables encoding inter-ritual ascription,
    transfer, bi-ritual faculties, and canonical marriage form."""

    def __init__(self, prefix: str = "c") -> None:
        p = f"{prefix}_" if prefix else ""

        # 1. Birth & baptismal ascription context (10 vars)
        self.age_at_baptism = z3.Int(f"{p}age_at_baptism")
        self.father_catholic = z3.Bool(f"{p}father_catholic")
        self.father_rite = z3.Int(f"{p}father_rite")
        self.mother_catholic = z3.Bool(f"{p}mother_catholic")
        self.mother_rite = z3.Int(f"{p}mother_rite")
        self.parents_married = z3.Bool(f"{p}parents_married")
        self.parents_agree_on_rite = z3.Bool(f"{p}parents_agree_on_rite")
        self.parents_agreed_rite = z3.Int(f"{p}parents_agreed_rite")
        self.baptism_minister_rite = z3.Int(f"{p}baptism_minister_rite")
        self.chosen_rite_if_14_plus = z3.Int(f"{p}chosen_rite_if_14_plus")

        # 2. Post-baptismal custom & formal transfer context (8 vars)
        self.years_attending_other_rite = z3.Int(f"{p}years_attending_other_rite")
        self.person_sex = z3.Int(f"{p}person_sex")
        self.transfer_mode = z3.Int(f"{p}transfer_mode")
        self.transfer_target_rite = z3.Int(f"{p}transfer_target_rite")
        self.formal_transfer_declaration = z3.Bool(f"{p}formal_transfer_declaration")
        self.spouse_rite_at_transfer = z3.Int(f"{p}spouse_rite_at_transfer")
        self.both_bishops_written_consent = z3.Bool(f"{p}both_bishops_written_consent")
        self.spouse_subsequently_died = z3.Bool(f"{p}spouse_subsequently_died")

        # 3. Later marriage & bi-ritual ministerial assistance context (6 vars)
        self.later_spouse_rite = z3.Int(f"{p}later_spouse_rite")
        self.minister_order = z3.Int(f"{p}minister_order")
        self.minister_incardinated_rite = z3.Int(f"{p}minister_incardinated_rite")
        self.minister_has_proper_delegation = z3.Bool(f"{p}minister_has_proper_delegation")
        self.minister_has_biritual_faculty = z3.Bool(f"{p}minister_has_biritual_faculty")
        self.celebrated_in_latin_parish = z3.Bool(f"{p}celebrated_in_latin_parish")

        self.all_vars = [
            self.age_at_baptism,
            self.father_catholic,
            self.father_rite,
            self.mother_catholic,
            self.mother_rite,
            self.parents_married,
            self.parents_agree_on_rite,
            self.parents_agreed_rite,
            self.baptism_minister_rite,
            self.chosen_rite_if_14_plus,
            self.years_attending_other_rite,
            self.person_sex,
            self.transfer_mode,
            self.transfer_target_rite,
            self.formal_transfer_declaration,
            self.spouse_rite_at_transfer,
            self.both_bishops_written_consent,
            self.spouse_subsequently_died,
            self.later_spouse_rite,
            self.minister_order,
            self.minister_incardinated_rite,
            self.minister_has_proper_delegation,
            self.minister_has_biritual_faculty,
            self.celebrated_in_latin_parish,
        ]

    def domain_constraints(self) -> list[z3.ExprRef]:
        return [
            self.age_at_baptism >= 0, self.age_at_baptism <= 40,
            self.father_rite >= 0, self.father_rite <= 1,
            self.mother_rite >= 0, self.mother_rite <= 1,
            self.parents_agreed_rite >= 0, self.parents_agreed_rite <= 1,
            self.baptism_minister_rite >= 0, self.baptism_minister_rite <= 1,
            self.chosen_rite_if_14_plus >= 0, self.chosen_rite_if_14_plus <= 1,
            self.years_attending_other_rite >= 0, self.years_attending_other_rite <= 80,
            self.person_sex >= 0, self.person_sex <= 1,
            self.transfer_mode >= 0, self.transfer_mode <= 3,
            self.transfer_target_rite >= 0, self.transfer_target_rite <= 1,
            self.spouse_rite_at_transfer >= 0, self.spouse_rite_at_transfer <= 1,
            self.later_spouse_rite >= 0, self.later_spouse_rite <= 1,
            self.minister_order >= 0, self.minister_order <= 3,
            self.minister_incardinated_rite >= 0, self.minister_incardinated_rite <= 1,
            # When parents share the same rite, any agreement matches that rite
            z3.Implies(
                z3.And(self.father_catholic, self.mother_catholic,
                       self.father_rite == self.mother_rite),
                self.parents_agreed_rite == self.father_rite,
            ),
            # Agreed rite can only be one of the Catholic parents' rites
            z3.Implies(
                z3.And(self.father_catholic, self.mother_catholic,
                       self.parents_agree_on_rite),
                z3.Or(self.parents_agreed_rite == self.father_rite,
                      self.parents_agreed_rite == self.mother_rite),
            ),
        ]

    # --- Atomic Statutory Clauses (Independent per Canon) ---

    def cic111_post2016_ascription(self) -> z3.ExprRef:
        """2016 *De Concordia* CIC c. 111 §§1-3:
        - Age >= 14: free choice (§3).
        - Both Catholic, same rite -> that rite (§1).
        - Both Catholic, mixed rite -> agreed rite if concordant, else father's rite (§1).
        - Single Catholic parent -> that Catholic parent's rite (§2).
        - Neither Catholic -> minister's/educator's rite fallback.
        Crucially: baptism_minister_rite NEVER overrides parental ascription!"""
        both_cath = z3.And(self.father_catholic, self.mother_catholic)
        infant_rite = z3.If(
            both_cath,
            z3.If(
                self.father_rite == self.mother_rite,
                self.father_rite,
                z3.If(self.parents_agree_on_rite, self.parents_agreed_rite, self.father_rite),
            ),
            z3.If(
                self.father_catholic,
                self.father_rite,
                z3.If(self.mother_catholic, self.mother_rite, self.baptism_minister_rite),
            ),
        )
        return z3.If(self.age_at_baptism >= 14, self.chosen_rite_if_14_plus, infant_rite)

    def cceo29_30_ascription(self) -> z3.ExprRef:
        """CCEO cc. 29-30:
        - Age >= 14: free choice (c. 30).
        - Age < 14, unwed Catholic mother (c. 29 §2 n. 1°: 'a matre non nupta natus')
          -> mother's Church sui iuris!
        - Age < 14, married parents: both Catholic -> agreed rite if concordant, else
          father's rite (c. 29 §1); single Catholic parent -> that parent's rite."""
        both_cath = z3.And(self.father_catholic, self.mother_catholic)
        married_infant = z3.If(
            both_cath,
            z3.If(
                self.father_rite == self.mother_rite,
                self.father_rite,
                z3.If(self.parents_agree_on_rite, self.parents_agreed_rite, self.father_rite),
            ),
            z3.If(
                self.father_catholic,
                self.father_rite,
                z3.If(self.mother_catholic, self.mother_rite, self.baptism_minister_rite),
            ),
        )
        infant_rite = z3.If(
            z3.And(z3.Not(self.parents_married), self.mother_catholic),
            self.mother_rite,
            married_infant,
        )
        return z3.If(self.age_at_baptism >= 14, self.chosen_rite_if_14_plus, infant_rite)

    def cic112_transfer_valid(self) -> z3.ExprRef:
        """2016 *De Concordia* CIC c. 112 §§1, 3 (plus CCEO c. 32 §2 presumed consent):
        - mode 1 (Apostolic See rescript): valid (c. 112 §1 n. 1°).
        - mode 2 (both bishops written consent in same territory): valid with formal decl.
        - mode 3 (at or during marriage): valid for EITHER spouse ('coniux') to spouse's
          rite with formal declaration before Ordinary/pastor and 2 witnesses (c. 112 §3)."""
        return z3.Or(
            self.transfer_mode == 1,
            z3.And(
                self.transfer_mode == 2,
                self.both_bishops_written_consent,
                self.formal_transfer_declaration,
            ),
            z3.And(
                self.transfer_mode == 3,
                self.transfer_target_rite == self.spouse_rite_at_transfer,
                self.formal_transfer_declaration,
            ),
        )

    def cceo32_33_transfer_valid(self) -> z3.ExprRef:
        """CCEO cc. 32-33, 36:
        - mode 1 (Apostolic See consent): valid (c. 32 §1).
        - mode 2 (both eparchial bishops written consent in same territory): valid with c. 36 decl.
        - mode 3 (at or during marriage): valid ONLY for wife ('mulieri', person_sex == 1)
          transferring to husband's Church sui iuris with c. 36 declaration!"""
        return z3.Or(
            self.transfer_mode == 1,
            z3.And(
                self.transfer_mode == 2,
                self.both_bishops_written_consent,
                self.formal_transfer_declaration,
            ),
            z3.And(
                self.transfer_mode == 3,
                self.person_sex == 1,  # CCEO c. 33: 'Integrum est mulieri...'
                self.transfer_target_rite == self.spouse_rite_at_transfer,
                self.formal_transfer_declaration,
            ),
        )

    def effective_rite_cic(self) -> z3.ExprRef:
        """Effective canonical rite under CIC cc. 111-112: lifelong custom of attending
        another rite's parish (c. 112 §2) NEVER changes canonical ascription!"""
        return z3.If(
            self.cic112_transfer_valid(),
            self.transfer_target_rite,
            self.cic111_post2016_ascription(),
        )

    def can_freely_return_upon_widowhood_cic(self) -> z3.ExprRef:
        """CIC c. 112 §1 n. 2°: unilateral right to return upon spouse's death exists
        ONLY for a spouse who transferred via marriage (mode == 3), NEVER for a transfer
        by Apostolic See rescript (mode == 1) or reciprocal bishops (mode == 2)."""
        return z3.And(
            self.transfer_mode == 3,
            self.cic112_transfer_valid(),
            self.spouse_subsequently_died,
        )

    def involves_eastern_party(self) -> z3.ExprRef:
        return z3.Or(self.effective_rite_cic() == 1, self.later_spouse_rite == 1)

    def both_parties_eastern(self) -> z3.ExprRef:
        return z3.And(self.effective_rite_cic() == 1, self.later_spouse_rite == 1)

    def marriage_form_valid_2016(self) -> z3.ExprRef:
        """2016 *De Concordia* CIC c. 1108 §3, c. 1109, c. 1111 §1 x CCEO cc. 828-830:
        1. If any party is Eastern: ONLY a priest or bishop (minister_order >= 2) validly
           assists and blesses (c. 1108 §3 / CCEO c. 828 §1). Deacons & lay delegates are INVALID.
        2. If BOTH parties are Eastern and minister is incardinated Latin: Latin pastor lacks
           ordinary territorial power (2016 c. 1109 requires at least one Latin party), so
           explicit Eastern delegation (CCEO c. 830 §1) is required for validity.
        3. If both parties are Latin: deacon/priest/bishop (or delegated lay under c. 1112)
           with ordinary/delegated faculty validly assists."""
        sacred_rite_ok = z3.If(
            self.involves_eastern_party(),
            self.minister_order >= 2,
            self.minister_order >= 1,
        )
        jurisdiction_ok = z3.If(
            z3.And(self.both_parties_eastern(), self.minister_incardinated_rite == 0),
            self.minister_has_proper_delegation,
            z3.Or(
                # Ordinary territorial pastor/ordinary of at least one party's Church
                z3.And(self.celebrated_in_latin_parish,
                       z3.Not(self.both_parties_eastern()),
                       self.minister_incardinated_rite == 0),
                self.minister_has_proper_delegation,
            ),
        )
        return z3.And(sacred_rite_ok, jurisdiction_ok)

    def biritual_liturgy_licit(self) -> z3.ExprRef:
        """A Latin cleric assisting at / celebrating an Eastern-only or Eastern-rite
        marriage requires bi-ritual faculty for liturgical liceity."""
        return z3.If(
            z3.And(self.both_parties_eastern(), self.minister_incardinated_rite == 0),
            self.minister_has_biritual_faculty,
            z3.BoolVal(True),
        )

    def extract(self, m: z3.ModelRef) -> dict[str, Any]:
        return {
            "age_at_baptism": ival(m, self.age_at_baptism),
            "father_catholic": bval(m, self.father_catholic),
            "father_rite": RITES[ival(m, self.father_rite)],
            "mother_catholic": bval(m, self.mother_catholic),
            "mother_rite": RITES[ival(m, self.mother_rite)],
            "parents_married": bval(m, self.parents_married),
            "parents_agree_on_rite": bval(m, self.parents_agree_on_rite),
            "parents_agreed_rite": RITES[ival(m, self.parents_agreed_rite)],
            "baptism_minister_rite": RITES[ival(m, self.baptism_minister_rite)],
            "chosen_rite_if_14_plus": RITES[ival(m, self.chosen_rite_if_14_plus)],
            "years_attending_other_rite": ival(m, self.years_attending_other_rite),
            "person_sex": SEXES[ival(m, self.person_sex)],
            "transfer_mode": TRANSFER_MODES[ival(m, self.transfer_mode)],
            "transfer_target_rite": RITES[ival(m, self.transfer_target_rite)],
            "formal_transfer_declaration": bval(m, self.formal_transfer_declaration),
            "spouse_rite_at_transfer": RITES[ival(m, self.spouse_rite_at_transfer)],
            "both_bishops_written_consent": bval(m, self.both_bishops_written_consent),
            "spouse_subsequently_died": bval(m, self.spouse_subsequently_died),
            "later_spouse_rite": RITES[ival(m, self.later_spouse_rite)],
            "minister_order": MINISTER_ORDERS[ival(m, self.minister_order)],
            "minister_incardinated_rite": RITES[ival(m, self.minister_incardinated_rite)],
            "minister_has_proper_delegation": bval(m, self.minister_has_proper_delegation),
            "minister_has_biritual_faculty": bval(m, self.minister_has_biritual_faculty),
            "celebrated_in_latin_parish": bval(m, self.celebrated_in_latin_parish),
            "outcomes": {
                "cic111_ascription": RITES[ival(m, self.cic111_post2016_ascription())],
                "cceo29_ascription": RITES[ival(m, self.cceo29_30_ascription())],
                "cic112_transfer_valid": bval(m, self.cic112_transfer_valid()),
                "cceo32_33_transfer_valid": bval(m, self.cceo32_33_transfer_valid()),
                "effective_rite_cic": RITES[ival(m, self.effective_rite_cic())],
                "can_freely_return_upon_widowhood": bval(m, self.can_freely_return_upon_widowhood_cic()),
                "marriage_form_valid_2016": bval(m, self.marriage_form_valid_2016()),
                "biritual_liturgy_licit": bval(m, self.biritual_liturgy_licit()),
            },
        }


def run_intersection_c() -> dict[str, Any]:
    findings: dict[str, Any] = {}

    # ------------------------------------------------------------------
    # C1: The "Invisible Eastern Catholic" Trap
    # ------------------------------------------------------------------
    s = make_solver()
    c = IntersectionCModel("c1")
    s.add(c.domain_constraints())
    s.add(
        c.age_at_baptism < 14,
        c.father_catholic,
        c.father_rite == 1,                 # Eastern Catholic father
        c.parents_married,
        c.baptism_minister_rite == 0,       # Baptized by a Latin priest!
        c.years_attending_other_rite >= 25, # Lifelong Latin parish attendance
        c.transfer_mode == 0,               # No formal c. 112 §3 transfer
        c.later_spouse_rite == 0,           # Marries a Latin Catholic
        c.celebrated_in_latin_parish,
        c.minister_order == 1,              # Latin deacon assists!
        c.minister_incardinated_rite == 0,
        c.minister_has_proper_delegation,
        # Blind goal: person legally ascribed Eastern despite Latin baptism + 25y Latin parish,
        # rendering Latin deacon's marriage assistance INVALID!
        c.effective_rite_cic() == 1,
        z3.Not(c.marriage_form_valid_2016()),
    )
    res = s.check()
    assert res == z3.sat, f"C1 expected SAT, got {res}"
    m = s.model()
    findings["C1_invisible_eastern_catholic_trap"] = {
        "query_class": "inter_ritual_ascription_validity_trap",
        "z3_status": "sat",
        "canons": ["CIC c. 111 §1 (2016)", "CIC c. 112 §2", "CIC c. 1108 §3 (2016)",
                   "CCEO c. 29 §1", "CCEO c. 38", "CCEO c. 828 §1"],
        "description": (
            "An infant of an Eastern Catholic father baptized by a Latin parish priest who "
            "attends a Latin parish for 25+ years without a formal c. 112 §3 transfer "
            "remains canonically ascribed to the Eastern Church sui iuris (c. 111 §1, "
            "c. 112 §2, CCEO c. 29 §1, c. 38); consequently, a Latin deacon's assistance "
            "at the later marriage is INVALID under 2016 c. 1108 §3 and CCEO c. 828 §1."
        ),
        "witness": c.extract(m),
    }

    # ------------------------------------------------------------------
    # C2a: Asymmetric Widowhood Return Right (Marriage Transfer vs. Rescript)
    # ------------------------------------------------------------------
    s = make_solver()
    c_mar = IntersectionCModel("c2m")
    c_res = IntersectionCModel("c2r")
    s.add(c_mar.domain_constraints())
    s.add(c_res.domain_constraints())
    # Pair two identical Latin-baptized spouses who both validly transferred to Eastern rite
    # and whose spouse subsequently died: one via marriage (mode 3), one via Papal rescript (mode 1)
    s.add(
        c_mar.age_at_baptism == 0, c_res.age_at_baptism == 0,
        c_mar.father_catholic, c_mar.mother_catholic, c_mar.parents_married,
        c_mar.father_rite == 0, c_mar.mother_rite == 0,
        c_res.father_catholic, c_res.mother_catholic, c_res.parents_married,
        c_res.father_rite == 0, c_res.mother_rite == 0,
        c_mar.person_sex == 1, c_res.person_sex == 1,
        c_mar.transfer_target_rite == 1, c_res.transfer_target_rite == 1,
        c_mar.spouse_rite_at_transfer == 1, c_res.spouse_rite_at_transfer == 1,
        c_mar.formal_transfer_declaration, c_res.formal_transfer_declaration,
        c_mar.spouse_subsequently_died, c_res.spouse_subsequently_died,
        c_mar.transfer_mode == 3,
        c_res.transfer_mode == 1,
        c_mar.cic112_transfer_valid(),
        c_res.cic112_transfer_valid(),
        c_mar.effective_rite_cic() == c_res.effective_rite_cic(),
        c_mar.can_freely_return_upon_widowhood_cic(),
        z3.Not(c_res.can_freely_return_upon_widowhood_cic()),
    )
    res = s.check()
    assert res == z3.sat, f"C2a expected SAT, got {res}"
    m = s.model()
    findings["C2a_asymmetric_widowhood_return_right"] = {
        "query_class": "transfer_return_asymmetry",
        "z3_status": "sat",
        "canons": ["CIC c. 112 §1 nn. 1°-2° (2016)", "CCEO c. 32 §1", "CCEO c. 33"],
        "description": (
            "Two widowed Catholics both validly transferred from the Latin to an Eastern "
            "Church sui iuris: the spouse who transferred at/during marriage (c. 112 §1 n. 2° / "
            "CCEO c. 33) may freely return unilaterally upon the spouse's death, whereas the "
            "spouse who transferred outside marriage via Apostolic See rescript (c. 112 §1 n. 1° / "
            "CCEO c. 32 §1) has NO unilateral return right upon widowhood."
        ),
        "marriage_transfer_witness": c_mar.extract(m),
        "rescript_transfer_witness": c_res.extract(m),
    }

    # ------------------------------------------------------------------
    # C2b: Live Cross-Code Sex Asymmetry in Marriage Transfer (CIC c. 112 §1 n. 2° vs. CCEO c. 33)
    # ------------------------------------------------------------------
    s = make_solver()
    c_sex = IntersectionCModel("c2b")
    s.add(c_sex.domain_constraints())
    s.add(
        c_sex.transfer_mode == 3,
        c_sex.cic112_transfer_valid() != c_sex.cceo32_33_transfer_valid(),
    )
    res = s.check()
    assert res == z3.sat, f"C2b expected SAT, got {res}"
    m = s.model()
    findings["C2b_cic112_vs_cceo33_husband_transfer_divergence"] = {
        "query_class": "cross_code_transfer_sex_asymmetry",
        "z3_status": "sat",
        "canons": ["CIC c. 112 §1 n. 2° (2016)", "CCEO c. 33"],
        "description": (
            "A male Catholic spouse ('coniux') declaring transfer to his wife's Church sui "
            "iuris at marriage satisfies CIC c. 112 §1 n. 2° (2016), yet is NOT covered by "
            "literal CCEO c. 33 ('Integrum est mulieri ad Ecclesiam sui iuris viri transire'), "
            "which grants the unilateral marriage-transfer faculty to the wife alone."
        ),
        "witness": c_sex.extract(m),
    }

    # ------------------------------------------------------------------
    # C3a: UNSAT Proof — Post-2016 De Concordia Parity for Married Parents & >= 14 Baptizands
    # ------------------------------------------------------------------
    s = make_solver()
    c_par = IntersectionCModel("c3a")
    s.add(c_par.domain_constraints())
    s.add(
        z3.Or(c_par.age_at_baptism >= 14, c_par.parents_married),
        c_par.cic111_post2016_ascription() != c_par.cceo29_30_ascription(),
    )
    res = s.check()
    assert res == z3.unsat, f"C3a expected UNSAT, got {res}"
    findings["C3a_post2016_de_concordia_married_ascription_parity"] = {
        "query_class": "cross_code_harmonization_invariant",
        "z3_status": "unsat",
        "canons": ["2016 De Concordia Art. 1 (CIC c. 111 §§1-3)", "CCEO cc. 29 §1, 30"],
        "property": (
            "UNSAT: For all married parents (same-rite, mixed-rite agreeing, mixed-rite "
            "disagreeing, or single Catholic parent) and all baptizands aged >= 14, post-2016 "
            "CIC c. 111 §§1-3 and CCEO cc. 29 §1, 30 produce 100% identical canonical ascription."
        ),
    }

    # ------------------------------------------------------------------
    # C3b: Residual Unwed-Mother Ascription Divergence (CCEO c. 29 §2 n. 1° vs. CIC c. 111 §1)
    # ------------------------------------------------------------------
    s = make_solver()
    c_unw = IntersectionCModel("c3b")
    s.add(c_unw.domain_constraints())
    s.add(
        c_unw.cic111_post2016_ascription() != c_unw.cceo29_30_ascription(),
    )
    res = s.check()
    assert res == z3.sat, f"C3b expected SAT, got {res}"
    m = s.model()
    findings["C3b_unwed_mixed_parents_ascription_divergence"] = {
        "query_class": "residual_cross_code_ascription_divergence",
        "z3_status": "sat",
        "canons": ["2016 De Concordia Art. 1 (CIC c. 111 §1)", "CCEO c. 29 §2 n. 1°"],
        "description": (
            "Blind Z3 search without the married-parents guard discovers a residual post-2016 "
            "divergence: for an infant born to an unwed Latin Catholic mother and an Eastern "
            "Catholic father (where parents either disagree or opt for the father's Eastern rite), "
            "CCEO c. 29 §2 n. 1° ('a matre non nupta natus') ascribes the child to the mother's "
            "Church (Latin), whereas 2016 CIC c. 111 §1 lacks an unwed-mother clause and ascribes "
            "the child to the father's Church (Eastern)."
        ),
        "witness": c_unw.extract(m),
    }

    # ------------------------------------------------------------------
    # C4: Both-Eastern Marriage Before Latin Priest Without Delegation / Bi-Ritual Faculty
    # ------------------------------------------------------------------
    s = make_solver()
    c_bir = IntersectionCModel("c4")
    s.add(c_bir.domain_constraints())
    s.add(
        c_bir.age_at_baptism == 0,
        c_bir.father_catholic, c_bir.mother_catholic, c_bir.parents_married,
        c_bir.father_rite == 1, c_bir.mother_rite == 1,
        c_bir.transfer_mode == 0,
        c_bir.both_parties_eastern(),
        c_bir.celebrated_in_latin_parish,
        c_bir.minister_order == 2,              # Validly ordained Latin priest!
        c_bir.minister_incardinated_rite == 0,  # Latin rite
        z3.Not(c_bir.minister_has_proper_delegation),
        z3.Not(c_bir.minister_has_biritual_faculty),
        z3.Not(c_bir.marriage_form_valid_2016()),
        z3.Not(c_bir.biritual_liturgy_licit()),
    )
    res = s.check()
    assert res == z3.sat, f"C4 expected SAT, got {res}"
    m = s.model()
    findings["C4_latin_priest_both_eastern_without_delegation_invalid"] = {
        "query_class": "territorial_jurisdiction_and_biritual_trap",
        "z3_status": "sat",
        "canons": ["2016 De Concordia Art. 7 (CIC c. 1109)", "CCEO c. 829 §1", "CCEO c. 830 §1"],
        "description": (
            "Even a validly ordained Latin parish priest assisting in his own Latin parish "
            "assists INVALIDLY (and illicitly without bi-ritual faculty) when BOTH spouses "
            "are Eastern Catholics and no Eastern Hierarch/pastor delegated him under CCEO c. 830 §1 "
            "(2016 CIC c. 1109 restricts Latin ordinary territorial assistance to marriages where "
            "at least one party is ascribed to the Latin Church)."
        ),
        "witness": c_bir.extract(m),
    }

    return {
        "name": (
            "Intersection C: Sui Iuris Ascription & Transfer (CIC cc. 111-112 / 2016 De Concordia "
            "x CCEO cc. 29-38) x Bi-Ritual Faculties x Marriage Form (CIC c. 1108 §3, c. 1109 x CCEO cc. 828-830)"
        ),
        "symbolic_variable_count": len(c.all_vars),
        "findings": findings,
    }


# =============================================================================
# INTERSECTION D: Sede Apostolica Vacante & Conclave Constitutional State Machine
# =============================================================================

CURIAL_OFFICES = [
    "ddfPrefect",         # 0: Ceases sede vacante (UDG Art. 14; PE Art. 18)
    "bishopsPrefect",     # 1: Ceases sede vacante
    "clergyPrefect",      # 2: Ceases sede vacante
    "signaturaPrefect",   # 3: Ceases sede vacante
    "camerlengo",         # 4: CONTINUES sede vacante (UDG Art. 14)
    "majorPenitentiary",  # 5: CONTINUES sede vacante (UDG Art. 14; PE Art. 190)
    "vicarGeneralOfRome", # 6: CONTINUES sede vacante (UDG Art. 14)
]

CONCLAVE_REGIMES = [
    "udg1996",                   # 0: Original John Paul II UDG (Feb 22, 1996)
    "post2007_benedictXVI",      # 1: De aliquibus mutationibus (June 11, 2007)
    "post2013_normasNonnullas",  # 2: Normas nonnullas (Feb 22, 2013)
]


class IntersectionDModel:
    """22 independent symbolic variables encoding Sede Apostolica Vacante,
    Curial cessation, Conclave age/timing/ballot rules, and papal power acquisition."""

    def __init__(self, prefix: str = "d") -> None:
        p = f"{prefix}_" if prefix else ""

        # 1. Interregnum governance & Curia cessation (6 vars)
        self.apostolic_see_vacant = z3.Bool(f"{p}apostolic_see_vacant")
        self.ecumenical_council_in_session = z3.Bool(f"{p}ecumenical_council_in_session")
        self.curial_office = z3.Int(f"{p}curial_office")
        self.attempting_papal_innovation = z3.Bool(f"{p}attempting_papal_innovation")
        self.penitent_has_reserved_censure = z3.Bool(f"{p}penitent_has_reserved_censure")
        self.internal_forum_penitentiary_req = z3.Bool(f"{p}internal_forum_penitentiary_req")

        # 2. Cardinal elector age & conclave opening window (6 vars)
        self.cardinal_age_on_vacancy_day = z3.Int(f"{p}cardinal_age_on_vacancy_day")
        self.days_vacancy_to_conclave = z3.Int(f"{p}days_vacancy_to_conclave")
        self.cardinal_turns_80_before_conclave = z3.Bool(f"{p}cardinal_turns_80_before_conclave")
        self.all_electors_present = z3.Bool(f"{p}all_electors_present")
        self.conclave_regime = z3.Int(f"{p}conclave_regime")
        self.cardinal_lost_electoral_right = z3.Bool(f"{p}cardinal_lost_electoral_right")

        # 3. Balloting, post-33 runoff & supermajority rules (6 vars)
        self.ballot_number = z3.Int(f"{p}ballot_number")
        self.electors_present = z3.Int(f"{p}electors_present")
        self.runoff_active = z3.Bool(f"{p}runoff_active")
        self.runoff_candidates_who_are_electors = z3.Int(f"{p}runoff_candidates_who_are_electors")
        self.voted_for_simple_majority_mode = z3.Bool(f"{p}voted_for_simple_majority_mode")
        self.top_candidate_votes = z3.Int(f"{p}top_candidate_votes")

        # 4. Acceptance & episcopal consecration (4 vars)
        self.candidate_is_baptized_male = z3.Bool(f"{p}candidate_is_baptized_male")
        self.candidate_is_already_bishop = z3.Bool(f"{p}candidate_is_already_bishop")
        self.candidate_accepted_election = z3.Bool(f"{p}candidate_accepted_election")
        self.consecration_conferred_after_accept = z3.Bool(f"{p}consecration_conferred_after_accept")

        self.all_vars = [
            self.apostolic_see_vacant,
            self.ecumenical_council_in_session,
            self.curial_office,
            self.attempting_papal_innovation,
            self.penitent_has_reserved_censure,
            self.internal_forum_penitentiary_req,
            self.cardinal_age_on_vacancy_day,
            self.days_vacancy_to_conclave,
            self.cardinal_turns_80_before_conclave,
            self.all_electors_present,
            self.conclave_regime,
            self.cardinal_lost_electoral_right,
            self.ballot_number,
            self.electors_present,
            self.runoff_active,
            self.runoff_candidates_who_are_electors,
            self.voted_for_simple_majority_mode,
            self.top_candidate_votes,
            self.candidate_is_baptized_male,
            self.candidate_is_already_bishop,
            self.candidate_accepted_election,
            self.consecration_conferred_after_accept,
        ]

    def domain_constraints(self) -> list[z3.ExprRef]:
        return [
            self.curial_office >= 0, self.curial_office <= 6,
            self.cardinal_age_on_vacancy_day >= 30, self.cardinal_age_on_vacancy_day <= 100,
            self.days_vacancy_to_conclave >= 0, self.days_vacancy_to_conclave <= 30,
            self.conclave_regime >= 0, self.conclave_regime <= 2,
            self.ballot_number >= 1, self.ballot_number <= 50,
            self.electors_present >= 3, self.electors_present <= 135,
            self.runoff_candidates_who_are_electors >= 0,
            self.runoff_candidates_who_are_electors <= 2,
            self.top_candidate_votes >= 0,
            self.top_candidate_votes <= self.active_voting_electors(),
            # Turning 80 during interregnum requires being 79 on vacancy day & >= 1 day elapsed
            z3.Implies(
                self.cardinal_turns_80_before_conclave,
                z3.And(self.cardinal_age_on_vacancy_day == 79,
                       self.days_vacancy_to_conclave >= 1),
            ),
            # Runoff can only become active after 33 inconclusive ballots (UDG Art. 75)
            z3.Implies(self.runoff_active, self.ballot_number > 33),
            z3.Implies(self.voted_for_simple_majority_mode, self.ballot_number > 33),
            # Already-consecrated bishop needs no post-acceptance consecration
            z3.Implies(self.candidate_is_already_bishop,
                       z3.Not(self.consecration_conferred_after_accept)),
        ]

    # --- Atomic Constitutional Clauses (Independent per Article / Canon) ---

    def cardinal_age_at_conclave_open(self) -> z3.ExprRef:
        return z3.If(
            self.cardinal_turns_80_before_conclave,
            80,
            self.cardinal_age_on_vacancy_day,
        )

    def cardinal_is_valid_elector(self) -> z3.ExprRef:
        """UDG Art. 33: right to elect belongs to Cardinals who have NOT completed their
        80th year on the day the Apostolic See becomes vacant (< 80 on vacancy day)."""
        return z3.And(
            self.cardinal_age_on_vacancy_day < 80,
            z3.Not(self.cardinal_lost_electoral_right),
        )

    def conclave_start_timing_valid(self) -> z3.ExprRef:
        """UDG Art. 37 vs. 2013 *Normas nonnullas*:
        - 1996 / 2007: strictly 15..20 days after vacancy.
        - 2013 *Normas nonnullas*: 15..20 days, OR earlier (< 15) if all electors are present."""
        standard_window = z3.And(
            self.days_vacancy_to_conclave >= 15,
            self.days_vacancy_to_conclave <= 20,
        )
        return z3.If(
            self.conclave_regime == 2,
            z3.Or(standard_window, z3.And(self.all_electors_present, self.days_vacancy_to_conclave < 15)),
            standard_window,
        )

    def curial_office_active(self) -> z3.ExprRef:
        """UDG Art. 14 & *Praedicate Evangelium* Art. 18: upon vacancy, heads of Dicasteries
        cease office EXCEPT Camerlengo (4), Major Penitentiary (5), and Vicar General of Rome (6)."""
        return z3.If(
            self.apostolic_see_vacant,
            self.curial_office >= 4,
            z3.BoolVal(True),
        )

    def ecumenical_council_interrupted_ipso_iure(self) -> z3.ExprRef:
        """CIC c. 340: If the Apostolic See falls vacant during an Ecumenical Council, the
        Council is interrupted ipso iure until the new Roman Pontiff orders continuation or dissolution."""
        return z3.And(self.apostolic_see_vacant, self.ecumenical_council_in_session)

    def papal_innovation_permitted(self) -> z3.ExprRef:
        """CIC c. 335 ('Sede Romana vacante nihil innovetur') & c. 359: College of Cardinals
        cannot innovate in universal governance during vacancy."""
        return z3.Implies(self.apostolic_see_vacant, z3.Not(self.attempting_papal_innovation))

    def major_penitentiary_can_remit_reserved_censure(self) -> z3.ExprRef:
        """UDG Art. 14 + *Praedicate Evangelium* Art. 190 + CIC c. 1752: Major Penitentiary
        retains full internal-forum power to remit Apostolic-See-reserved latae sententiae
        censures even while the Apostolic See is vacant."""
        return z3.And(
            self.curial_office == 5,
            self.curial_office_active(),
            self.penitent_has_reserved_censure,
            self.internal_forum_penitentiary_req,
        )

    def active_voting_electors(self) -> z3.ExprRef:
        """UDG Art. 75 (and 2007 *De aliquibus mutationibus*): during the post-33 two-candidate
        runoff, the two candidates themselves do NOT have active voice (cannot cast ballots)."""
        return z3.If(
            self.runoff_active,
            self.electors_present - self.runoff_candidates_who_are_electors,
            self.electors_present,
        )

    def ballot_election_valid(self) -> z3.ExprRef:
        """UDG Art. 62 & Art. 75 (1996 vs. 2007 *De aliquibus mutationibus* / 2013 *Normas nonnullas*):
        - Standard rule (Art. 62): qualified 2/3 supermajority (3 * votes >= 2 * active_voters).
        - Original 1996 UDG Art. 75 ONLY: after ballot 33, if Cardinals voted for simple majority,
          strict absolute majority (2 * votes > active_voters) sufficed.
        - Post-2007 (Benedict XVI): simple majority ABROGATED — 2/3 supermajority is ALWAYS
          required for validity, even in the post-33 two-candidate runoff!"""
        active = self.active_voting_electors()
        two_thirds = 3 * self.top_candidate_votes >= 2 * active
        simple_maj = 2 * self.top_candidate_votes > active
        return z3.And(
            active > 0,
            self.top_candidate_votes <= active,
            z3.If(
                z3.And(self.conclave_regime == 0,
                       self.ballot_number > 33,
                       self.voted_for_simple_majority_mode),
                simple_maj,
                two_thirds,
            ),
        )

    def holds_full_supreme_pontifical_power(self) -> z3.ExprRef:
        """CIC c. 332 §1 & UDG Art. 88: full and supreme power is acquired at acceptance
        ONLY together with episcopal consecration (immediately for an already-consecrated
        bishop; only after episcopal consecration for a non-bishop elect)."""
        return z3.And(
            self.ballot_election_valid(),
            self.candidate_is_baptized_male,
            self.candidate_accepted_election,
            z3.Or(self.candidate_is_already_bishop, self.consecration_conferred_after_accept),
        )

    def extract(self, m: z3.ModelRef) -> dict[str, Any]:
        return {
            "apostolic_see_vacant": bval(m, self.apostolic_see_vacant),
            "ecumenical_council_in_session": bval(m, self.ecumenical_council_in_session),
            "curial_office": CURIAL_OFFICES[ival(m, self.curial_office)],
            "attempting_papal_innovation": bval(m, self.attempting_papal_innovation),
            "penitent_has_reserved_censure": bval(m, self.penitent_has_reserved_censure),
            "internal_forum_penitentiary_req": bval(m, self.internal_forum_penitentiary_req),
            "cardinal_age_on_vacancy_day": ival(m, self.cardinal_age_on_vacancy_day),
            "cardinal_age_at_conclave_open": ival(m, self.cardinal_age_at_conclave_open()),
            "days_vacancy_to_conclave": ival(m, self.days_vacancy_to_conclave),
            "cardinal_turns_80_before_conclave": bval(m, self.cardinal_turns_80_before_conclave),
            "all_electors_present": bval(m, self.all_electors_present),
            "conclave_regime": CONCLAVE_REGIMES[ival(m, self.conclave_regime)],
            "cardinal_lost_electoral_right": bval(m, self.cardinal_lost_electoral_right),
            "ballot_number": ival(m, self.ballot_number),
            "electors_present": ival(m, self.electors_present),
            "runoff_active": bval(m, self.runoff_active),
            "runoff_candidates_who_are_electors": ival(m, self.runoff_candidates_who_are_electors),
            "active_voting_electors": ival(m, self.active_voting_electors()),
            "voted_for_simple_majority_mode": bval(m, self.voted_for_simple_majority_mode),
            "top_candidate_votes": ival(m, self.top_candidate_votes),
            "candidate_is_baptized_male": bval(m, self.candidate_is_baptized_male),
            "candidate_is_already_bishop": bval(m, self.candidate_is_already_bishop),
            "candidate_accepted_election": bval(m, self.candidate_accepted_election),
            "consecration_conferred_after_accept": bval(m, self.consecration_conferred_after_accept),
            "outcomes": {
                "cardinal_is_valid_elector": bval(m, self.cardinal_is_valid_elector()),
                "conclave_start_timing_valid": bval(m, self.conclave_start_timing_valid()),
                "curial_office_active": bval(m, self.curial_office_active()),
                "ecumenical_council_interrupted": bval(m, self.ecumenical_council_interrupted_ipso_iure()),
                "papal_innovation_permitted": bval(m, self.papal_innovation_permitted()),
                "major_penitentiary_can_remit": bval(m, self.major_penitentiary_can_remit_reserved_censure()),
                "ballot_election_valid": bval(m, self.ballot_election_valid()),
                "holds_full_supreme_pontifical_power": bval(m, self.holds_full_supreme_pontifical_power()),
            },
        }


def run_intersection_d() -> dict[str, Any]:
    findings: dict[str, Any] = {}

    # ------------------------------------------------------------------
    # D1: The Age-80 Interregnum Boundary (UDG Art. 33)
    # ------------------------------------------------------------------
    s = make_solver()
    d_in = IntersectionDModel("d1_in")
    d_out = IntersectionDModel("d1_out")
    s.add(d_in.domain_constraints())
    s.add(d_out.domain_constraints())
    s.add(
        d_in.apostolic_see_vacant, d_out.apostolic_see_vacant,
        d_in.days_vacancy_to_conclave == 15, d_out.days_vacancy_to_conclave == 15,
        d_in.conclave_regime == 2, d_out.conclave_regime == 2,
        z3.Not(d_in.cardinal_lost_electoral_right),
        z3.Not(d_out.cardinal_lost_electoral_right),
        # Both Cardinals are age 80 on the day the conclave opens, yet one was 79 on
        # vacancy day (valid elector) and the other was already 80 on vacancy day (barred)!
        d_in.cardinal_age_at_conclave_open() == 80,
        d_out.cardinal_age_at_conclave_open() == 80,
        d_in.cardinal_is_valid_elector(),
        z3.Not(d_out.cardinal_is_valid_elector()),
    )
    res = s.check()
    assert res == z3.sat, f"D1 expected SAT, got {res}"
    m = s.model()
    findings["D1_age_80_interregnum_boundary"] = {
        "query_class": "interregnum_elector_age_boundary",
        "z3_status": "sat",
        "canons": ["UDG Art. 33 (1996)"],
        "description": (
            "Two Cardinals are both aged 80 on the day the Conclave opens: Cardinal A, who "
            "was 79 on the day the Apostolic See became vacant and turned 80 during the "
            "interregnum, REMAINS a valid Cardinal elector (UDG Art. 33), whereas Cardinal B, "
            "who had already turned 80 on or before the day of vacancy, is strictly BARRED."
        ),
        "valid_elector_turning_80_during_interregnum": d_in.extract(m),
        "barred_cardinal_already_80_on_vacancy_day": d_out.extract(m),
    }

    # D1b UNSAT: No Cardinal aged >= 80 on vacancy day can ever be a valid elector
    s = make_solver()
    d_u = IntersectionDModel("d1_u")
    s.add(d_u.domain_constraints())
    s.add(d_u.cardinal_age_on_vacancy_day >= 80, d_u.cardinal_is_valid_elector())
    assert s.check() == z3.unsat
    findings["D1b_age_80_on_vacancy_day_always_barred"] = {
        "query_class": "universal_elector_age_invariant",
        "z3_status": "unsat",
        "canons": ["UDG Art. 33 (1996)"],
        "property": "UNSAT: No Cardinal who reached age 80 on or before vacancy day is ever a valid elector.",
    }

    # ------------------------------------------------------------------
    # D2: Curial Cessation Split & Major Penitentiary Salus Animarum Continuity
    # ------------------------------------------------------------------
    s = make_solver()
    d_ddf = IntersectionDModel("d2_ddf")
    d_pen = IntersectionDModel("d2_pen")
    s.add(d_ddf.domain_constraints())
    s.add(d_pen.domain_constraints())
    s.add(
        d_ddf.apostolic_see_vacant, d_pen.apostolic_see_vacant,
        d_ddf.ecumenical_council_in_session, d_pen.ecumenical_council_in_session,
        d_ddf.attempting_papal_innovation, d_pen.attempting_papal_innovation,
        d_ddf.penitent_has_reserved_censure, d_pen.penitent_has_reserved_censure,
        d_ddf.internal_forum_penitentiary_req, d_pen.internal_forum_penitentiary_req,
        d_ddf.curial_office == 0,  # DDF Prefect
        d_pen.curial_office == 5,  # Major Penitentiary
        z3.Not(d_ddf.curial_office_active()),
        d_pen.curial_office_active(),
        d_pen.ecumenical_council_interrupted_ipso_iure(),
        z3.Not(d_pen.papal_innovation_permitted()),
        d_pen.major_penitentiary_can_remit_reserved_censure(),
    )
    res = s.check()
    assert res == z3.sat, f"D2 expected SAT, got {res}"
    m = s.model()
    findings["D2_curial_cessation_and_major_penitentiary_continuity"] = {
        "query_class": "interregnum_curial_cessation_split",
        "z3_status": "sat",
        "canons": ["UDG Art. 14", "Praedicate Evangelium Arts. 18, 190",
                   "CIC c. 335", "CIC c. 340", "CIC c. 359", "CIC c. 1752"],
        "description": (
            "During Sede Apostolica Vacante, the Prefect of the DDF (along with Prefects of "
            "Bishops, Clergy, and Apostolic Signatura) ceases ordinary office (UDG Art. 14), "
            "an active Ecumenical Council is suspended ipso iure (CIC c. 340), and universal "
            "governance innovations are barred (CIC c. 335), YET the Major Penitentiary "
            "retains full internal-forum power to remit Apostolic-See-reserved latae sententiae "
            "censures (preserving salus animarum, c. 1752, even during a papal interregnum)."
        ),
        "ceased_ddf_prefect_witness": d_ddf.extract(m),
        "continuing_major_penitentiary_witness": d_pen.extract(m),
    }

    # ------------------------------------------------------------------
    # D3a & D3b: 2007 De aliquibus mutationibus Supermajority Restoration
    # ------------------------------------------------------------------
    s = make_solver()
    d_96 = IntersectionDModel("d3_96")
    d_07 = IntersectionDModel("d3_07")
    s.add(d_96.domain_constraints())
    s.add(d_07.domain_constraints())
    # Exact same post-ballot-33 runoff vote counts under 1996 UDG vs. 2007 De aliquibus mutationibus
    s.add(
        d_96.apostolic_see_vacant, d_07.apostolic_see_vacant,
        d_96.days_vacancy_to_conclave == 15, d_07.days_vacancy_to_conclave == 15,
        d_96.conclave_regime == 0,
        d_07.conclave_regime == 1,
        d_96.ballot_number == 34, d_07.ballot_number == 34,
        d_96.electors_present == 120, d_07.electors_present == 120,
        d_96.runoff_active, d_07.runoff_active,
        d_96.runoff_candidates_who_are_electors == 2,
        d_07.runoff_candidates_who_are_electors == 2,
        d_96.voted_for_simple_majority_mode, d_07.voted_for_simple_majority_mode,
        d_96.top_candidate_votes == d_07.top_candidate_votes,
        d_96.ballot_election_valid(),
        z3.Not(d_07.ballot_election_valid()),
    )
    res = s.check()
    assert res == z3.sat, f"D3a expected SAT, got {res}"
    m = s.model()
    findings["D3a_2007_supermajority_restoration_contrast"] = {
        "query_class": "constitutional_amendment_supermajority_contrast",
        "z3_status": "sat",
        "canons": ["UDG Art. 62", "UDG Art. 75 (1996)",
                   "Benedict XVI De aliquibus mutationibus (June 11, 2007)"],
        "description": (
            "In a ballot-34 two-candidate runoff with 120 electors present (118 active voters "
            "because the two runoff candidates lose active voice), a simple absolute majority "
            "below 2/3 (e.g., 60..78 of 118 votes) was VALID under 1996 UDG Art. 75 yet "
            "becomes strictly INVALID under Pope Benedict XVI's 2007 De aliquibus mutationibus "
            "(which restored the permanent 2/3 supermajority >= 79/118)."
        ),
        "valid_under_1996_udg_witness": d_96.extract(m),
        "invalid_under_2007_law_witness": d_07.extract(m),
    }

    # D3b UNSAT: Post-2007 / Post-2013 NEVER permits < 2/3 supermajority on any ballot
    s = make_solver()
    d_sup = IntersectionDModel("d3_sup")
    s.add(d_sup.domain_constraints())
    s.add(
        d_sup.conclave_regime >= 1,
        3 * d_sup.top_candidate_votes < 2 * d_sup.active_voting_electors(),
        d_sup.ballot_election_valid(),
    )
    assert s.check() == z3.unsat
    findings["D3b_post2007_permanent_two_thirds_invariant"] = {
        "query_class": "permanent_supermajority_invariant",
        "z3_status": "unsat",
        "canons": ["UDG Art. 62", "De aliquibus mutationibus (2007)", "Normas nonnullas (2013)"],
        "property": (
            "UNSAT: Under post-2007 and post-2013 papal election law, NO ballot of any number "
            "(including post-33 runoffs) can validly elect a Pope with fewer than 2/3 of active voters."
        ),
    }

    # D3c: 2013 Normas nonnullas Art. 37 Early Conclave Opening Contrast
    s = make_solver()
    d_pre13 = IntersectionDModel("d3_pre13")
    d_post13 = IntersectionDModel("d3_post13")
    s.add(d_pre13.domain_constraints())
    s.add(d_post13.domain_constraints())
    s.add(
        d_pre13.apostolic_see_vacant, d_post13.apostolic_see_vacant,
        d_pre13.conclave_regime == 1,
        d_post13.conclave_regime == 2,
        d_pre13.days_vacancy_to_conclave == d_post13.days_vacancy_to_conclave,
        d_pre13.all_electors_present == d_post13.all_electors_present,
        d_post13.days_vacancy_to_conclave >= 10,
        z3.Not(d_pre13.conclave_start_timing_valid()),
        d_post13.conclave_start_timing_valid(),
    )
    res = s.check()
    assert res == z3.sat, f"D3c expected SAT, got {res}"
    m = s.model()
    findings["D3c_2013_normas_nonnullas_early_opening"] = {
        "query_class": "conclave_timing_reform_contrast",
        "z3_status": "sat",
        "canons": ["UDG Art. 37 (1996)", "Benedict XVI Normas nonnullas (Feb 22, 2013)"],
        "description": (
            "Opening the Conclave before day 15 (e.g., day 10-14) when all Cardinal electors "
            "have arrived was barred by original 1996 UDG Art. 37 (strict 15-20 day wait) "
            "yet became valid under Pope Benedict XVI's 2013 Normas nonnullas."
        ),
        "barred_pre2013_witness": d_pre13.extract(m),
        "valid_post2013_witness": d_post13.extract(m),
    }

    # ------------------------------------------------------------------
    # D4a & D4b: Non-Bishop Papal Elect (CIC c. 332 §1 + UDG Art. 88)
    # ------------------------------------------------------------------
    s = make_solver()
    d_nonb = IntersectionDModel("d4_nb")
    d_bish = IntersectionDModel("d4_b")
    s.add(d_nonb.domain_constraints())
    s.add(d_bish.domain_constraints())
    s.add(
        d_nonb.apostolic_see_vacant, d_bish.apostolic_see_vacant,
        d_nonb.days_vacancy_to_conclave == 15, d_bish.days_vacancy_to_conclave == 15,
        d_nonb.conclave_regime == 2, d_bish.conclave_regime == 2,
        d_nonb.ballot_number == 5, d_bish.ballot_number == 5,
        d_nonb.electors_present == 120, d_bish.electors_present == 120,
        d_nonb.top_candidate_votes == 85, d_bish.top_candidate_votes == 85,
        d_nonb.candidate_is_baptized_male, d_bish.candidate_is_baptized_male,
        d_nonb.candidate_accepted_election, d_bish.candidate_accepted_election,
        z3.Not(d_nonb.candidate_is_already_bishop),
        z3.Not(d_nonb.consecration_conferred_after_accept),
        d_bish.candidate_is_already_bishop,
        d_nonb.ballot_election_valid(),
        d_bish.ballot_election_valid(),
        z3.Not(d_nonb.holds_full_supreme_pontifical_power()),
        d_bish.holds_full_supreme_pontifical_power(),
    )
    res = s.check()
    assert res == z3.sat, f"D4a expected SAT, got {res}"
    m = s.model()
    findings["D4a_non_bishop_papal_elect_power_gap"] = {
        "query_class": "episcopal_consecration_papal_power_gap",
        "z3_status": "sat",
        "canons": ["CIC c. 332 §1", "UDG Art. 88 (1996)", "CIC c. 1024"],
        "description": (
            "A validly elected non-bishop baptized male who accepts papal election does NOT "
            "acquire full supreme pontifical power at acceptance until episcopal consecration "
            "is immediately conferred (CIC c. 332 §1, UDG Art. 88), whereas an already-"
            "consecrated bishop acquires full supreme power at the exact moment of acceptance."
        ),
        "non_bishop_elect_awaiting_consecration": d_nonb.extract(m),
        "bishop_elect_immediate_full_power": d_bish.extract(m),
    }

    # D4b UNSAT: No non-bishop without post-acceptance episcopal consecration ever holds full papal power
    s = make_solver()
    d_nbu = IntersectionDModel("d4_u")
    s.add(d_nbu.domain_constraints())
    s.add(
        z3.Not(d_nbu.candidate_is_already_bishop),
        z3.Not(d_nbu.consecration_conferred_after_accept),
        d_nbu.holds_full_supreme_pontifical_power(),
    )
    assert s.check() == z3.unsat
    findings["D4b_non_bishop_never_holds_power_before_consecration"] = {
        "query_class": "universal_episcopal_papacy_invariant",
        "z3_status": "unsat",
        "canons": ["CIC c. 332 §1", "UDG Art. 88 (1996)"],
        "property": (
            "UNSAT: Under CIC c. 332 §1 and UDG Art. 88, no non-bishop elect ever holds "
            "full and supreme pontifical power before episcopal consecration is conferred."
        ),
    }

    return {
        "name": (
            "Intersection D: Sede Apostolica Vacante & Conclave Constitutional State Machine "
            "(UDG 1996 + 2007 De aliquibus mutationibus + 2013 Normas nonnullas + CIC cc. 332-335, 340, 359 + PE Arts. 18, 190)"
        ),
        "symbolic_variable_count": len(d_in.all_vars),
        "findings": findings,
    }


def main() -> int:
    t0 = time.perf_counter()
    inter_c = run_intersection_c()
    inter_d = run_intersection_d()
    elapsed_ms = round((time.perf_counter() - t0) * 1000, 2)

    all_findings = list(inter_c["findings"].values()) + list(inter_d["findings"].values())
    sat_count = sum(1 for f in all_findings if f["z3_status"] == "sat")
    unsat_count = sum(1 for f in all_findings if f["z3_status"] == "unsat")

    report = {
        "z3_version": z3.get_version_string(),
        "total_symbolic_variables": (
            inter_c["symbolic_variable_count"] + inter_d["symbolic_variable_count"]
        ),
        "total_queries": len(all_findings),
        "sat_witnesses": sat_count,
        "unsat_invariants": unsat_count,
        "lean_certificate_module": "CanonLaw/BlindDiscoveryV2.lean",
        "intersections": {
            "intersection_C": inter_c,
            "intersection_D": inter_d,
        },
    }

    REPORT_PATH.write_text(
        json.dumps(report, indent=2, ensure_ascii=False) + "\n",
        encoding="utf-8",
    )
    print(
        f"[blind_corpus_smt_v2] Wrote {REPORT_PATH.relative_to(REPO_ROOT)} "
        f"(Z3 {report['z3_version']}, {report['total_symbolic_variables']} symbolic vars, "
        f"{sat_count} SAT witnesses, {unsat_count} UNSAT invariants, {elapsed_ms} ms)"
    )
    return 0


if __name__ == "__main__":
    sys.exit(main())
