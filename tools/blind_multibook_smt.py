#!/usr/bin/env python3
"""
Blind Four-Book Atomic Z3 Discovery Hunter
==========================================

Encodes independent, atomic statutory clauses from the 1983 Latin Code of Canon
Law (CIC, including the 2021 revised Book VI *Pascite Gregem Dei*) and the 1990
Code of Canons of the Eastern Churches (CCEO) directly into Z3 SMT constraints
without hand-smoothing cross-book or cross-code tensions, then runs open-ended
blind meta-invariant queries across two high-complexity multi-actor domains:

  Intersection A (28 symbolic variables):
    Book II Religious Institutes Temporal Goods (cc. 634-640)
    x Book V Alienation & Administration (cc. 1291-1298)
    x Book VI Illegal Alienation (2021 c. 1376 §§1-2, c. 1321)
    x Book VII Hierarchical Recourse (cc. 1732-1739)

  Intersection B (26 symbolic variables):
    Book IV Marriage Sanatio in Radice (cc. 1161-1165)
    x Diriment Impediments (cc. 1083-1094)
    x Book I Ecclesia Supplet (c. 144) & Lay Delegation (c. 1112)
    x Matrimonial Consent (cc. 1095-1103)
    x CCEO Radical Sanation & Eastern Impediments (cc. 795, 806, 809, 811, 826, 848-852)

Emits machine-readable discovery statistics and extracted Z3 witnesses to:
  tools/multibook_report.json

All extracted Z3 witnesses and universal invariants are independently
re-checked inside Lean 4's trusted kernel in `CanonLaw/MultiBookBlindHunter.lean`.
"""

from __future__ import annotations

import json
import pathlib
import time
from typing import Any

import z3


REPO_ROOT = pathlib.Path(__file__).resolve().parent.parent
REPORT_PATH = REPO_ROOT / "tools" / "multibook_report.json"


def bval(m: z3.ModelRef, e: z3.ExprRef) -> bool:
    return bool(z3.is_true(m.eval(e, model_completion=True)))


def ival(m: z3.ModelRef, e: z3.ExprRef) -> int:
    return int(m.eval(e, model_completion=True).as_long())


# =============================================================================
# INTERSECTION A: Religious Temporal Goods (Book II) x Book V x Book VI x Book VII
# =============================================================================

INSTITUTE_KINDS = [
    "pontificalRight",            # 0: Religious institute of pontifical right (c. 638 §3)
    "diocesanRight",              # 1: Religious institute of diocesan right (c. 638 §§3-4)
    "monasterySuiIuris615",       # 2: Autonomous monastery under c. 615 (c. 638 §§3-4)
    "diocesanPublicJuridicPerson" # 3: Diocesan juridic person subject to bishop (c. 1292 §1)
]
SEE_STATUSES = ["occupied", "vacant"]
CULPABILITIES = ["none", "slightCulpa", "graveCulpa", "dolus"]

# Official USCCB (c. 1292 §1) and CICLSAL (c. 638 §3) USD thresholds
USCCB_MIN_USD = 25_000
USCCB_MAX_SMALL_DIOCESE = 3_500_000     # < 500,000 Catholics
USCCB_MAX_LARGE_DIOCESE = 7_500_000     # >= 500,000 Catholics
CICLSAL_MAX_SMALL_DIOCESE = 5_705_000   # < 500,000 Catholics
CICLSAL_MAX_LARGE_DIOCESE = 11_408_000  # >= 500,000 Catholics


class IntersectionAModel:
    """28 independent symbolic variables encoding Book II/V/VI/VII alienation rules."""

    def __init__(self, prefix: str = "a") -> None:
        p = f"{prefix}_" if prefix else ""
        # 1. Juridic person & diocesan context (5 vars)
        self.inst_kind = z3.Int(f"{p}inst_kind")                   # 0..3
        self.diocese_large = z3.Bool(f"{p}diocese_large")          # >= 500k Catholics
        self.see_status = z3.Int(f"{p}see_status")                 # 0=occupied, 1=vacant
        self.has_dioc_admin = z3.Bool(f"{p}has_dioc_admin")        # c. 421 / c. 427
        self.nihil_innovetur_applies = z3.Bool(f"{p}nihil_innovetur_applies")  # c. 428 §1

        # 2. Asset & transaction characteristics (10 vars)
        self.asset_value = z3.Int(f"{p}asset_value")               # USD >= 0
        self.stable_patrimony = z3.Bool(f"{p}stable_patrimony")    # c. 1291
        self.is_ex_voto = z3.Bool(f"{p}is_ex_voto")                # c. 638 §3, c. 1292 §2
        self.is_precious = z3.Bool(f"{p}is_precious")              # c. 638 §3, c. 1292 §2
        self.is_divisible = z3.Bool(f"{p}is_divisible")            # c. 1292 §3
        self.had_prior_partial = z3.Bool(f"{p}had_prior_partial")  # c. 1292 §3
        self.disclosed_prior = z3.Bool(f"{p}disclosed_prior")      # c. 1292 §3
        self.buyer_is_admin = z3.Bool(f"{p}buyer_is_admin")        # c. 1298
        self.buyer_kinship_deg = z3.Int(f"{p}buyer_kinship_deg")   # 0=unrelated, 1..8
        self.negligible_value = z3.Bool(f"{p}negligible_value")    # c. 1298

        # 3. Consents, permissions & civil status (9 vars)
        self.has_c1298_written_perm = z3.Bool(f"{p}has_c1298_written_perm")
        self.has_major_sup_perm = z3.Bool(f"{p}has_major_sup_perm")
        self.has_rel_council_consent = z3.Bool(f"{p}has_rel_council_consent")
        self.has_local_ord_consent = z3.Bool(f"{p}has_local_ord_consent")
        self.has_dioc_bishop_perm = z3.Bool(f"{p}has_dioc_bishop_perm")
        self.has_fin_council_consent = z3.Bool(f"{p}has_fin_council_consent")
        self.has_consultors_consent = z3.Bool(f"{p}has_consultors_consent")
        self.has_holy_see_perm = z3.Bool(f"{p}has_holy_see_perm")
        self.civil_valid = z3.Bool(f"{p}civil_valid")              # c. 1296

        # 4. Book VI c. 1376 & Book VII cc. 1734/1737 (4 vars)
        self.culpability = z3.Int(f"{p}culpability")               # 0..3
        self.days_remonstratio = z3.Int(f"{p}days_remonstratio")   # 0..60
        self.days_recourse = z3.Int(f"{p}days_recourse")           # 0..60
        self.decree_by_bishop = z3.Bool(f"{p}decree_by_bishop")    # c. 1734 §3 n. 1°

        self.all_vars = [
            self.inst_kind, self.diocese_large, self.see_status,
            self.has_dioc_admin, self.nihil_innovetur_applies,
            self.asset_value, self.stable_patrimony, self.is_ex_voto,
            self.is_precious, self.is_divisible, self.had_prior_partial,
            self.disclosed_prior, self.buyer_is_admin, self.buyer_kinship_deg,
            self.negligible_value, self.has_c1298_written_perm,
            self.has_major_sup_perm, self.has_rel_council_consent,
            self.has_local_ord_consent, self.has_dioc_bishop_perm,
            self.has_fin_council_consent, self.has_consultors_consent,
            self.has_holy_see_perm, self.civil_valid, self.culpability,
            self.days_remonstratio, self.days_recourse, self.decree_by_bishop,
        ]

    def domain_constraints(self) -> list[z3.ExprRef]:
        return [
            self.inst_kind >= 0, self.inst_kind <= 3,
            self.see_status >= 0, self.see_status <= 1,
            self.asset_value >= 0, self.asset_value <= 50_000_000,
            self.buyer_kinship_deg >= 0, self.buyer_kinship_deg <= 8,
            self.culpability >= 0, self.culpability <= 3,
            self.days_remonstratio >= 0, self.days_remonstratio <= 60,
            self.days_recourse >= 0, self.days_recourse <= 60,
            # Negligible value cannot hold if above USCCB minimum
            z3.Implies(self.asset_value > USCCB_MIN_USD, z3.Not(self.negligible_value)),
            # Vacant see cannot have a sitting diocesan bishop granting permission
            z3.Implies(self.see_status == 1, z3.Not(self.has_dioc_bishop_perm)),
            # During vacant see, c. 428 §1 nihil innovetur blocks major permanent consent
            z3.Implies(
                z3.And(self.see_status == 1, self.nihil_innovetur_applies),
                z3.Not(self.has_local_ord_consent),
            ),
            # If no diocesan administrator during vacancy, no local ordinary consent either
            z3.Implies(
                z3.And(self.see_status == 1, z3.Not(self.has_dioc_admin)),
                z3.Not(self.has_local_ord_consent),
            ),
        ]

    # --- Atomic Statutory Clauses (Independent per Canon) ---

    def is_religious(self) -> z3.ExprRef:
        return self.inst_kind <= 2

    def needs_c638_4_local_ordinary_consent(self) -> z3.ExprRef:
        """Book II c. 638 §4: Diocesan-right institutes & c. 615 sui iuris monasteries."""
        return z3.And(
            self.stable_patrimony,
            z3.Or(self.inst_kind == 1, self.inst_kind == 2),
        )

    def religious_max_sum(self) -> z3.ExprRef:
        """Book II c. 638 §3: Holy See (CICLSAL) regional maximum for religious."""
        return z3.If(self.diocese_large, CICLSAL_MAX_LARGE_DIOCESE, CICLSAL_MAX_SMALL_DIOCESE)

    def diocesan_max_sum(self) -> z3.ExprRef:
        """Book V c. 1292 §1: Episcopal Conference (USCCB) maximum for diocesan entities."""
        return z3.If(self.diocese_large, USCCB_MAX_LARGE_DIOCESE, USCCB_MAX_SMALL_DIOCESE)

    def requires_holy_see(self) -> z3.ExprRef:
        """c. 638 §3 (religious) vs. c. 1292 §2 (diocesan): ex-voto, precious, or > max sum."""
        exceeds_max = z3.If(
            self.is_religious(),
            self.asset_value > self.religious_max_sum(),
            self.asset_value > self.diocesan_max_sum(),
        )
        return z3.And(
            self.stable_patrimony,
            z3.Or(self.is_ex_voto, self.is_precious, exceeds_max),
        )

    def c1292_3_divisible_disclosure_ok(self) -> z3.ExprRef:
        """Book V c. 1292 §3: Omitting prior partial alienations of a divisible asset
        renders the permission INVALID ('secus licentia irrita est')."""
        return z3.Implies(
            z3.And(self.is_divisible, self.had_prior_partial),
            self.disclosed_prior,
        )

    def canonical_alienation_valid(self) -> z3.ExprRef:
        """Combined validity from Book II c. 638 §§3-4 and Book V cc. 1291-1292."""
        # Non-stable patrimony is outside c. 1291 alienation validity rules
        rel_valid = z3.And(
            self.has_major_sup_perm,
            self.has_rel_council_consent,
            z3.Implies(self.needs_c638_4_local_ordinary_consent(), self.has_local_ord_consent),
            z3.Implies(self.requires_holy_see(), self.has_holy_see_perm),
            self.c1292_3_divisible_disclosure_ok(),
        )
        dioc_needs_perm = z3.Or(
            self.asset_value > USCCB_MIN_USD, self.is_ex_voto, self.is_precious
        )
        dioc_valid = z3.Implies(
            dioc_needs_perm,
            z3.And(
                self.has_dioc_bishop_perm,
                self.has_fin_council_consent,
                self.has_consultors_consent,
                z3.Implies(self.requires_holy_see(), self.has_holy_see_perm),
                self.c1292_3_divisible_disclosure_ok(),
            ),
        )
        return z3.Implies(
            self.stable_patrimony,
            z3.If(self.is_religious(), rel_valid, dioc_valid),
        )

    def c1298_nepotism_violated(self) -> z3.ExprRef:
        """Book V c. 1298: Sale/lease to administrator or relative <= 4th degree
        without special written permission (prohibitive/liceity norm under c. 10)."""
        related_within_4 = z3.And(self.buyer_kinship_deg >= 1, self.buyer_kinship_deg <= 4)
        return z3.And(
            z3.Not(self.negligible_value),
            z3.Or(self.buyer_is_admin, related_within_4),
            z3.Not(self.has_c1298_written_perm),
        )

    def canonical_alienation_licit(self) -> z3.ExprRef:
        return z3.And(self.canonical_alienation_valid(), z3.Not(self.c1298_nepotism_violated()))

    def c1376_1_dolus_penalty(self) -> z3.ExprRef:
        """2021 Book VI c. 1376 §1 n. 2° (read with c. 1321 §2): mandatory penalties
        of c. 1336 §§2-4 when violating ANY validity OR liceity requirement with DOLUS."""
        any_violation = z3.Or(
            z3.Not(self.canonical_alienation_valid()),
            self.c1298_nepotism_violated(),
        )
        return z3.And(any_violation, self.culpability == 3)

    def c1376_2_grave_culpa_penalty(self) -> z3.ExprRef:
        """2021 Book VI c. 1376 §2 n. 1°: just penalty (up to deprivation of office)
        when committing the §1 n. 2° violation through GRAVE personal culpability."""
        any_violation = z3.Or(
            z3.Not(self.canonical_alienation_valid()),
            self.c1298_nepotism_violated(),
        )
        return z3.And(any_violation, self.culpability == 2)

    def any_c1376_criminal_sanction(self) -> z3.ExprRef:
        return z3.Or(self.c1376_1_dolus_penalty(), self.c1376_2_grave_culpa_penalty())

    def c1734_remonstratio_timely(self) -> z3.ExprRef:
        """Book VII c. 1734 §§2-3: 10 useful days mandatory for bishop's decree;
        exempt if subordinate authority (c. 1734 §3 n. 1°)."""
        return z3.Implies(self.decree_by_bishop, self.days_remonstratio <= 10)

    def c1737_recourse_admissible(self) -> z3.ExprRef:
        """Book VII cc. 1734, 1737 §2: requires timely remonstratio + 15-day recourse."""
        return z3.And(self.c1734_remonstratio_timely(), self.days_recourse <= 15)

    def extract(self, m: z3.ModelRef) -> dict[str, Any]:
        return {
            "institute_kind": INSTITUTE_KINDS[ival(m, self.inst_kind)],
            "diocese_large_500k_plus": bval(m, self.diocese_large),
            "see_status": SEE_STATUSES[ival(m, self.see_status)],
            "has_diocesan_administrator": bval(m, self.has_dioc_admin),
            "nihil_innovetur_applies": bval(m, self.nihil_innovetur_applies),
            "asset_value_usd": ival(m, self.asset_value),
            "stable_patrimony": bval(m, self.stable_patrimony),
            "is_ex_voto": bval(m, self.is_ex_voto),
            "is_precious": bval(m, self.is_precious),
            "is_divisible": bval(m, self.is_divisible),
            "had_prior_partial_alienation": bval(m, self.had_prior_partial),
            "disclosed_prior_alienations": bval(m, self.disclosed_prior),
            "buyer_is_administrator": bval(m, self.buyer_is_admin),
            "buyer_kinship_degree": ival(m, self.buyer_kinship_deg),
            "negligible_value": bval(m, self.negligible_value),
            "has_c1298_written_perm": bval(m, self.has_c1298_written_perm),
            "has_major_superior_perm": bval(m, self.has_major_sup_perm),
            "has_religious_council_consent": bval(m, self.has_rel_council_consent),
            "has_local_ordinary_written_consent": bval(m, self.has_local_ord_consent),
            "has_diocesan_bishop_perm": bval(m, self.has_dioc_bishop_perm),
            "has_finance_council_consent": bval(m, self.has_fin_council_consent),
            "has_consultors_consent": bval(m, self.has_consultors_consent),
            "has_holy_see_perm": bval(m, self.has_holy_see_perm),
            "civil_contract_valid": bval(m, self.civil_valid),
            "culpability": CULPABILITIES[ival(m, self.culpability)],
            "days_to_remonstratio": ival(m, self.days_remonstratio),
            "days_to_recourse": ival(m, self.days_recourse),
            "decree_by_bishop": bval(m, self.decree_by_bishop),
            "outcomes": {
                "canonical_valid": bval(m, self.canonical_alienation_valid()),
                "canonical_licit": bval(m, self.canonical_alienation_licit()),
                "c1298_nepotism_violated": bval(m, self.c1298_nepotism_violated()),
                "requires_holy_see": bval(m, self.requires_holy_see()),
                "needs_c638_4_consent": bval(m, self.needs_c638_4_local_ordinary_consent()),
                "c1376_1_dolus_penalty": bval(m, self.c1376_1_dolus_penalty()),
                "c1376_2_grave_culpa_penalty": bval(m, self.c1376_2_grave_culpa_penalty()),
                "any_c1376_criminal_sanction": bval(m, self.any_c1376_criminal_sanction()),
                "c1737_recourse_admissible": bval(m, self.c1737_recourse_admissible()),
            },
        }


def run_intersection_a() -> dict[str, Any]:
    t0 = time.perf_counter()
    findings: dict[str, Any] = {}

    # -------------------------------------------------------------------------
    # Blind Query A1: civil_valid_canonical_null_criminal_gap
    # Find a transaction valid in civil law (c. 1296), INVALID in canon law
    # (cc. 638/1292), yet escaping ALL 2021 Book VI c. 1376 §§1-2 sanctions!
    # Minimize asset_value subject to exceeding USCCB min so it's concrete.
    # -------------------------------------------------------------------------
    opt1 = z3.Optimize()
    a1 = IntersectionAModel("a1")
    opt1.add(a1.domain_constraints())
    opt1.add(
        a1.civil_valid,
        z3.Not(a1.canonical_alienation_valid()),
        z3.Not(a1.any_c1376_criminal_sanction()),
        # Require non-trivial religious alienation with superior+council+holySee present
        # to highlight subtle c. 1292 §3 / c. 638 §4 failure under slightCulpa
        a1.inst_kind == 1,           # diocesanRight
        a1.stable_patrimony,
        a1.asset_value >= 100_000,
        a1.has_major_sup_perm,
        a1.has_rel_council_consent,
        a1.has_local_ord_consent,
        a1.has_holy_see_perm,
        a1.culpability == 1,         # slightCulpa
    )
    opt1.minimize(a1.asset_value)
    res1 = opt1.check()
    assert res1 == z3.sat, f"A1 unexpected: {res1}"
    m1 = opt1.model()
    findings["A1_civil_valid_canonical_null_criminal_gap"] = {
        "query_class": "civil_valid_canonical_null_criminal_gap",
        "z3_status": str(res1),
        "description": (
            "Alienation of divisible stable patrimony by a diocesan-right religious institute "
            "with Major Superior, Council, Local Ordinary (c. 638 §4), AND Holy See permissions "
            "is rendered canonically INVALID by an omitted prior-partial-alienation disclosure "
            "(c. 1292 §3: 'secus licentia irrita est'), remains VALID under civil law (c. 1296), "
            "yet escapes ALL 2021 Book VI c. 1376 §§1-2 criminal sanctions under slight culpability."
        ),
        "witness": a1.extract(m1),
    }

    # Also prove via Z3 UNSAT the exact culpability threshold:
    # No transaction with dolus (3) or graveCulpa (2) that is canonically invalid can escape c. 1376!
    s_culp = z3.Solver()
    ac = IntersectionAModel("ac")
    s_culp.add(ac.domain_constraints())
    s_culp.add(
        z3.Not(ac.canonical_alienation_valid()),
        z3.Or(ac.culpability == 2, ac.culpability == 3),
        z3.Not(ac.any_c1376_criminal_sanction()),
    )
    culp_unsat = s_culp.check()
    assert culp_unsat == z3.unsat
    findings["A1_culpability_boundary_verified"] = {
        "z3_status": str(culp_unsat),
        "property": "UNSAT: Any canonically invalid alienation with dolus or graveCulpa ALWAYS incurs c. 1376.",
    }

    # -------------------------------------------------------------------------
    # Blind Query A2: inverse_duality — canonically VALID yet CRIMINALLY PUNISHED!
    # Valid under cc. 638/1292, illicit under c. 1298 (4th-deg relative),
    # yet punished under 2021 c. 1376 §1 n. 2° ('vel ad liceitatem imposito')!
    # -------------------------------------------------------------------------
    opt2 = z3.Optimize()
    a2 = IntersectionAModel("a2")
    opt2.add(a2.domain_constraints())
    opt2.add(
        a2.canonical_alienation_valid(),
        z3.Not(a2.canonical_alienation_licit()),
        a2.c1376_1_dolus_penalty(),
        a2.stable_patrimony,
        a2.asset_value >= 50_000,
        a2.inst_kind == 0,       # pontificalRight
        z3.Not(a2.buyer_is_admin),
    )
    opt2.minimize(a2.asset_value)
    opt2.maximize(a2.buyer_kinship_deg)
    res2 = opt2.check()
    assert res2 == z3.sat
    m2 = opt2.model()
    findings["A2_valid_yet_criminally_punished_c1298_c1376"] = {
        "query_class": "canonical_valid_yet_criminal_sanction",
        "z3_status": str(res2),
        "description": (
            "Sale of stable patrimony to an administrator's 4th-degree relative (first cousin) "
            "without c. 1298 special written permission is canonically VALID (c. 10: c. 1298 is "
            "prohibitive, not expressly invalidating), ILLICIT, and still incurs mandatory "
            "2021 c. 1376 §1 n. 2° penalties because c. 1376 expressly penalizes violations of "
            "requirements 'ad validitatem vel ad liceitatem imposito'."
        ),
        "witness": a2.extract(m2),
    }

    # -------------------------------------------------------------------------
    # Blind Query A3: sede_vacante_double_veto_and_recourse_trap
    # During sede vacante (c. 428 §1 nihil innovetur), a diocesan-right institute
    # or c. 615 sui iuris monastery with Major Superior + Council consent is STALLED
    # by c. 638 §4, whereas an identical pontifical-right institute in the SAME
    # vacant diocese proceeds VALIDLY — plus the 10-day c. 1734 remonstratio trap
    # inside the 15-day c. 1737 window!
    # -------------------------------------------------------------------------
    opt3 = z3.Optimize()
    a_dioc = IntersectionAModel("sv_dioc")
    a_pont = IntersectionAModel("sv_pont")
    opt3.add(a_dioc.domain_constraints())
    opt3.add(a_pont.domain_constraints())
    opt3.add(
        # Exact same vacant diocese, same asset, same religious approvals, same recourse days
        a_dioc.diocese_large == a_pont.diocese_large,
        a_dioc.see_status == 1,
        a_pont.see_status == 1,
        a_dioc.has_dioc_admin == True,
        a_pont.has_dioc_admin == True,
        a_dioc.nihil_innovetur_applies == True,
        a_pont.nihil_innovetur_applies == True,
        a_dioc.asset_value == a_pont.asset_value,
        a_dioc.asset_value >= 500_000,
        a_dioc.stable_patrimony == True,
        a_pont.stable_patrimony == True,
        a_dioc.is_ex_voto == False,
        a_pont.is_ex_voto == False,
        a_dioc.is_precious == False,
        a_pont.is_precious == False,
        a_dioc.is_divisible == False,
        a_pont.is_divisible == False,
        a_dioc.has_major_sup_perm == True,
        a_pont.has_major_sup_perm == True,
        a_dioc.has_rel_council_consent == True,
        a_pont.has_rel_council_consent == True,
        a_dioc.has_holy_see_perm == False,
        a_pont.has_holy_see_perm == False,
        a_dioc.inst_kind == 2,   # monasterySuiIuris615 (also holds for diocesanRight=1)
        a_pont.inst_kind == 0,   # pontificalRight
        # Divergence: pontifical-right is VALID while c. 615 monastery is STALLED (INVALID)
        a_pont.canonical_alienation_valid(),
        z3.Not(a_dioc.canonical_alienation_valid()),
        # Also synthesize the 10-day remonstratio trap inside the 15-day recourse window
        a_dioc.decree_by_bishop == True,
        a_dioc.days_recourse <= 15,
        z3.Not(a_dioc.c1737_recourse_admissible()),
        a_dioc.days_remonstratio == a_dioc.days_recourse,
    )
    opt3.minimize(a_dioc.asset_value)
    opt3.minimize(a_dioc.days_remonstratio)
    res3 = opt3.check()
    assert res3 == z3.sat
    m3 = opt3.model()
    findings["A3_sede_vacante_double_veto_and_recourse_trap"] = {
        "query_class": "deontic_deadlock_and_competence_split",
        "z3_status": str(res3),
        "description": (
            "During sede vacante under c. 428 §1 ('nihil innovetur'), a c. 615 autonomous "
            "monastery (or diocesan-right institute) holding full internal Major Superior "
            "and Council approval is blocked by c. 638 §4's Local Ordinary written-consent "
            "requirement, while a pontifical-right institute in the exact same vacant diocese "
            "alienates the exact same asset validly. Moreover, filing recourse on day 11 "
            "(inside the 15-day c. 1737 §2 deadline) without prior 10-day c. 1734 §2 "
            "remonstratio renders recourse procedurally inadmissible."
        ),
        "monastery_stalled_witness": a_dioc.extract(m3),
        "pontifical_unblocked_witness": a_pont.extract(m3),
    }

    # -------------------------------------------------------------------------
    # Blind Query A4: same_diocese_three_way_usd_threshold_split
    # Use Z3 Optimize() to find the EXACT minimal USD value in the SAME USCCB
    # diocese (<500k and >=500k) where diocesan entity, pontifical-right, and
    # diocesan-right institutes face 3 strictly different approval chains!
    # -------------------------------------------------------------------------
    split_results = {}
    for label, large_flag in [("small_diocese_under_500k", False), ("large_diocese_500k_plus", True)]:
        opt4 = z3.Optimize()
        d_ent = IntersectionAModel("t_dioc")
        r_pont = IntersectionAModel("t_pont")
        r_dioc = IntersectionAModel("t_rdioc")
        for mod in (d_ent, r_pont, r_dioc):
            opt4.add(mod.domain_constraints())
            opt4.add(
                mod.diocese_large == large_flag,
                mod.see_status == 0,
                mod.stable_patrimony == True,
                mod.is_ex_voto == False,
                mod.is_precious == False,
                mod.is_divisible == False,
                mod.negligible_value == False,
            )
        opt4.add(
            d_ent.inst_kind == 3,
            r_pont.inst_kind == 0,
            r_dioc.inst_kind == 1,
            d_ent.asset_value == r_pont.asset_value,
            r_pont.asset_value == r_dioc.asset_value,
            # Three-way split condition:
            # 1) Diocesan entity REQUIRES Holy See (> USCCB max)
            d_ent.requires_holy_see(),
            # 2) Pontifical-right does NOT require Holy See AND does NOT need c. 638 §4 Local Ordinary
            z3.Not(r_pont.requires_holy_see()),
            z3.Not(r_pont.needs_c638_4_local_ordinary_consent()),
            # 3) Diocesan-right does NOT require Holy See YET DOES require c. 638 §4 Local Ordinary!
            z3.Not(r_dioc.requires_holy_see()),
            r_dioc.needs_c638_4_local_ordinary_consent(),
        )
        opt4.minimize(d_ent.asset_value)
        res_min = opt4.check()
        assert res_min == z3.sat
        min_usd = ival(opt4.model(), d_ent.asset_value)

        # Also find exact maximal USD value in that three-way split band
        opt4_max = z3.Optimize()
        for c in opt4.assertions():
            opt4_max.add(c)
        opt4_max.maximize(d_ent.asset_value)
        assert opt4_max.check() == z3.sat
        max_usd = ival(opt4_max.model(), d_ent.asset_value)

        split_results[label] = {
            "z3_status": "sat",
            "min_split_usd": min_usd,
            "max_split_usd": max_usd,
            "band_width_usd": max_usd - min_usd + 1,
            "diocesan_entity_chain": "Diocesan Bishop + Finance Council + College of Consultors + Holy See (c. 1292 §§1-2)",
            "pontifical_right_chain": "Major Superior + Religious Council ONLY (c. 638 §3, below CICLSAL cap)",
            "diocesan_right_chain": "Major Superior + Religious Council + Local Ordinary written consent (c. 638 §§3-4, below CICLSAL cap)",
        }

    findings["A4_same_diocese_three_way_usd_threshold_split"] = {
        "query_class": "cross_book_competence_split",
        "description": (
            "In the exact same USCCB diocese, because religious institutes use CICLSAL "
            "maximum sums (c. 638 §3: $5,705,000 / $11,408,000) while diocesan entities "
            "use USCCB maximum sums (c. 1292 §1: $3,500,000 / $7,500,000), Z3 Optimize() "
            "synthesizes exact USD bands where three Catholic entities alienating identical "
            "property face three strictly distinct canonical approval chains."
        ),
        "bands": split_results,
    }

    elapsed_ms = round((time.perf_counter() - t0) * 1000, 2)
    return {
        "name": "Intersection A: Book II Religious Temporal Goods x Book V Alienation x Book VI c. 1376 x Book VII Recourse",
        "symbolic_variable_count": len(a1.all_vars),
        "elapsed_ms": elapsed_ms,
        "findings": findings,
    }


# =============================================================================
# INTERSECTION B: Marriage Sanatio in Radice (CIC cc. 1161-1165) x Impediments
#   x Ecclesia Supplet (c. 144) x Consent (cc. 1095-1103) x CCEO (cc. 795, 848-852)
# =============================================================================

SANATION_DEFECTS = [
    "none",                         # 0
    "ecclesiasticalUnreserved",     # 1: e.g. age, disparity of cult, 4th-deg consanguinity
    "reservedSacredOrders",         # 2: CIC c. 1078 §2 n. 1° / CCEO c. 795 §2 (Apostolic See in BOTH)
    "reservedPontificalVow",        # 3: CIC c. 1078 §2 n. 1° (Pope) vs. CCEO c. 795 §2 (Patriarch!)
    "reservedCrime",                # 4: CIC c. 1078 §2 n. 2° (Pope) vs. CCEO c. 795 §2 (Patriarch!)
    "divineImpedimentStillActive",  # 5: e.g. living prior spouse (CIC c. 1163 §2 / CCEO c. 850 §2)
    "divineImpedimentCeased",       # 6: e.g. prior spouse died (CIC c. 1165 §2 / CCEO c. 852: POPE ONLY!)
    "formDefectOrdinary",           # 7: lack of canonical form
    "layDelegateCommonError1112",   # 8: defective lay delegation under c. 1112 (omitted from c. 144 §2!)
    "easternOnlyDispensableCCEO",   # 9: CCEO c. 809 §1 (2nd-deg collateral affinity) or c. 811 §1 (spiritual rel.)
    "easternOnlyConditionCCEO826",  # 10: CCEO c. 826 (true past/present condition: valid in CIC, invalid in CCEO!)
    "consentAbsentInitiallyThenGiven", # 11: CIC c. 1162 §2 / CCEO c. 851 §2 (retroacts ONLY to T2!)
    "consentNeverGiven",            # 12: CIC c. 1162 §1 / CCEO c. 851 §1 (NEVER sanable!)
]

SANATION_AUTHORITIES = [
    "localOrdinaryNonBishop",  # 0: Vicar General / Diocesan Administrator
    "diocesanBishop",          # 1: Latin Diocesan Bishop (CIC c. 1165 §2)
    "eparchialBishopCCEO",     # 2: Eastern Eparchial Bishop (CCEO c. 852)
    "patriarchCCEO",           # 3: Eastern Patriarch (CCEO c. 852 + c. 795 §2)
    "apostolicSee",            # 4: Roman Pontiff / Apostolic See (CIC c. 1165 §1 / CCEO c. 852)
]

COUPLE_RITES = ["latin", "eastern", "mixedLatinEastern"]


class IntersectionBModel:
    """26 independent symbolic variables encoding CIC cc. 144, 1078, 1083-1112, 1161-1165
    and CCEO cc. 795, 806, 809, 811, 826, 848-852."""

    def __init__(self, prefix: str = "b") -> None:
        p = f"{prefix}_" if prefix else ""
        # 1. Couple, rite & timeline (6 vars)
        self.rite = z3.Int(f"{p}rite")                             # 0..2
        self.wedding_year = z3.Int(f"{p}wedding_year")             # T1
        self.consent_year = z3.Int(f"{p}consent_year")             # T2
        self.child_birth_year = z3.Int(f"{p}child_birth_year")     # Tc
        self.sanation_year = z3.Int(f"{p}sanation_year")           # T3
        self.spouse_died_year = z3.Int(f"{p}spouse_died_year")     # For ceased prior bond

        # 2. Nullity defect & compound Eastern impediment profile (8 vars)
        self.defect = z3.Int(f"{p}defect")                         # 0..12
        self.natural_consent_perseveres = z3.Bool(f"{p}natural_consent_perseveres")
        self.consent_given_at_t1 = z3.Bool(f"{p}consent_given_at_t1")
        self.consent_revoked_later = z3.Bool(f"{p}consent_revoked_later")
        self.common_error = z3.Bool(f"{p}common_error")            # c. 144 §1
        self.probable_doubt = z3.Bool(f"{p}probable_doubt")        # c. 144 §1
        self.compound_eastern_dispensable = z3.Bool(f"{p}compound_eastern_dispensable")
        self.compound_eastern_cceo826_cond = z3.Bool(f"{p}compound_eastern_cceo826_cond")

        # 3. Competence, liceity & procedure (12 vars)
        self.authority = z3.Int(f"{p}authority")                   # 0..4
        self.renewal_of_consent = z3.Bool(f"{p}renewal_of_consent")
        self.both_parties_aware = z3.Bool(f"{p}both_parties_aware")
        self.grave_cause = z3.Bool(f"{p}grave_cause")
        self.probable_perseverance = z3.Bool(f"{p}probable_perseverance")
        self.is_mixed_religion = z3.Bool(f"{p}is_mixed_religion")
        self.c1125_c814_fulfilled = z3.Bool(f"{p}c1125_c814_fulfilled")
        self.prior_bond_exists_at_t1 = z3.Bool(f"{p}prior_bond_exists_at_t1")
        self.prior_bond_ceased_before_t3 = z3.Bool(f"{p}prior_bond_ceased_before_t3")
        self.sacred_order_is_presbyterate = z3.Bool(f"{p}sacred_order_is_presbyterate")
        self.in_danger_of_death = z3.Bool(f"{p}in_danger_of_death")
        self.express_retroactivity_override = z3.Bool(f"{p}express_retroactivity_override")

        self.all_vars = [
            self.rite, self.wedding_year, self.consent_year, self.child_birth_year,
            self.sanation_year, self.spouse_died_year, self.defect,
            self.natural_consent_perseveres, self.consent_given_at_t1,
            self.consent_revoked_later, self.common_error, self.probable_doubt,
            self.compound_eastern_dispensable, self.compound_eastern_cceo826_cond,
            self.authority, self.renewal_of_consent, self.both_parties_aware,
            self.grave_cause, self.probable_perseverance, self.is_mixed_religion,
            self.c1125_c814_fulfilled, self.prior_bond_exists_at_t1,
            self.prior_bond_ceased_before_t3, self.sacred_order_is_presbyterate,
            self.in_danger_of_death, self.express_retroactivity_override,
        ]

    def domain_constraints(self) -> list[z3.ExprRef]:
        return [
            self.rite >= 0, self.rite <= 2,
            self.defect >= 0, self.defect <= 12,
            self.authority >= 0, self.authority <= 4,
            self.wedding_year >= 2000, self.wedding_year <= 2030,
            self.consent_year >= self.wedding_year, self.consent_year <= 2035,
            self.sanation_year >= self.consent_year, self.sanation_year <= 2040,
            self.child_birth_year >= self.wedding_year, self.child_birth_year <= self.sanation_year,
            self.spouse_died_year >= self.wedding_year, self.spouse_died_year <= 2040,
            # Coherence between defect enum and consent/bond predicates
            z3.Implies(self.defect == 12, z3.Not(self.natural_consent_perseveres)),
            z3.Implies(self.consent_revoked_later, z3.Not(self.natural_consent_perseveres)),
            z3.Implies(
                self.defect == 11,
                z3.And(z3.Not(self.consent_given_at_t1), self.consent_year > self.wedding_year),
            ),
            z3.Implies(
                z3.And(self.defect != 11, self.defect != 12),
                z3.And(self.consent_given_at_t1, self.consent_year == self.wedding_year),
            ),
            z3.Implies(
                self.defect == 5,
                z3.And(self.prior_bond_exists_at_t1, z3.Not(self.prior_bond_ceased_before_t3)),
            ),
            z3.Implies(
                self.defect == 6,
                z3.And(
                    self.prior_bond_exists_at_t1,
                    self.prior_bond_ceased_before_t3,
                    self.spouse_died_year < self.sanation_year,
                ),
            ),
        ]

    # --- Atomic Statutory Clauses (Independent per Canon) ---

    def ecclesia_supplet_cures_defect(self) -> z3.ExprRef:
        """Book I c. 144 §2 literally enumerates cc. 882, 966, 1111 §1 — omitting c. 1112
        lay marriage delegation even under common error or positive probable doubt!"""
        # Only c. 1111 clerical delegation defect (not modelled as defect 8) would be supplied;
        # defect 8 (layDelegateCommonError1112) is explicitly NOT supplied by literal c. 144 §2.
        return z3.BoolVal(False)

    def consent_present_for_sanation(self) -> z3.ExprRef:
        """CIC cc. 1162 §1, 1163 §1 / CCEO cc. 850 §1, 851 §1."""
        return z3.And(
            self.natural_consent_perseveres,
            z3.Not(self.consent_revoked_later),
            self.defect != 12,
        )

    def divine_impediment_still_active(self) -> z3.ExprRef:
        return self.defect == 5

    def cic_sanatio_valid(self) -> z3.ExprRef:
        """Independent CIC 1983 cc. 1161-1165 radical sanation validity."""
        # Under CIC alone, eastern-only defects (9, 10) are not even CIC invalidities;
        # CIC c. 1165 §§1-2 competence:
        #   - Apostolic See (4): ALL sanable defects (except active divine impediment & lacking consent)
        #   - Diocesan Bishop (1): ONLY unreserved ecclesiastical (1), form defects (7, 8),
        #     and consent-absent-then-given (11) (plus no-CIC-defect cases 0, 9, 10).
        #     STRICTLY BARRED from reserved impediments (2, 3, 4) AND ceased divine impediments (6)!
        #   - Local Ordinary non-bishop (0), Eparchial Bishop (2), Patriarch (3): not CIC competent.
        bishop_can_cic = z3.Or(
            self.defect == 0,
            self.defect == 1,
            self.defect == 7,
            self.defect == 8,
            self.defect == 9,
            self.defect == 10,
            self.defect == 11,
        )
        competent = z3.Or(
            self.authority == 4,
            z3.And(self.authority == 1, bishop_can_cic),
        )
        return z3.And(
            self.consent_present_for_sanation(),
            z3.Not(self.divine_impediment_still_active()),
            competent,
        )

    def cceo_sanatio_valid(self) -> z3.ExprRef:
        """Independent CCEO 1990 cc. 848-852 & c. 795 §§1-2 radical sanation validity.
        Key Eastern rules:
        - CCEO c. 850 §2: NEVER valid while divine impediment is still active (5).
        - CCEO c. 852: Ceased divine impediment (6) & sacred orders (2) are STRICTLY
          reserved to the Apostolic See (4) ('duntaxat ab Apostolica Sede').
        - CCEO c. 852 + c. 795 §2: Patriarch (3) CAN dispense & hence sanate
          perpetual vow of chastity (3) and crime/conjugicide (4)!
        - CCEO c. 852 + c. 795 §1: Eparchial Bishop (2) & Patriarch (3) can sanate
          unreserved ecclesiastical (1), form defects (7, 8), Eastern dispensable
          impediments (9: c. 809/811), and consent-given-later (11).
        - CCEO c. 826: An unrevoked condition (10 or compound_eastern_cceo826_cond)
          cannot be dispensed/sanated by a non-papal authority (nor by a Latin bishop)!
        - A Latin Diocesan Bishop (1) lacks Eastern authority to dispense Eastern-only
          CCEO impediments (9, 10, or compound Eastern impediments)!
        """
        # CCEO c. 826 condition blocks non-papal sanation (indeed CCEO c. 826 invalidates
        # all conditioned marriages as a consent/validity bar unless condition is withdrawn)
        has_cceo826_cond = z3.Or(self.defect == 10, self.compound_eastern_cceo826_cond)
        has_eastern_disp = z3.Or(self.defect == 9, self.compound_eastern_dispensable)

        eparchial_ok = z3.And(
            z3.Or(
                self.defect == 0,
                self.defect == 1,
                self.defect == 7,
                self.defect == 8,
                self.defect == 9,
                self.defect == 11,
            ),
            z3.Not(has_cceo826_cond),
        )
        patriarch_ok = z3.And(
            z3.Or(
                eparchial_ok,
                self.defect == 3,   # CCEO c. 795 §2: Patriarch dispenses perpetual vow!
                self.defect == 4,   # CCEO c. 795 §2: Patriarch dispenses conjugicide/crime!
            ),
            z3.Not(has_cceo826_cond),
        )
        # Latin Diocesan Bishop cannot sanate Eastern-only impediments or CCEO c. 826 conditions
        latin_bishop_in_mixed = z3.And(
            self.rite == 2,
            self.authority == 1,
            z3.Not(has_eastern_disp),
            z3.Not(has_cceo826_cond),
            z3.Or(self.defect == 0, self.defect == 1, self.defect == 7, self.defect == 8, self.defect == 11),
        )
        competent = z3.Or(
            z3.And(self.authority == 4, z3.Not(has_cceo826_cond)),
            z3.And(self.authority == 3, patriarch_ok),
            z3.And(self.authority == 2, eparchial_ok),
            latin_bishop_in_mixed,
        )
        return z3.And(
            self.consent_present_for_sanation(),
            z3.Not(self.divine_impediment_still_active()),
            competent,
        )

    def retroactive_start_year(self) -> z3.ExprRef:
        """CIC c. 1161 §2 & c. 1162 §2 / CCEO c. 848 §2 & c. 851 §2:
        Retroacts to T1 (wedding_year) if consent was given at T1;
        ONLY to T2 (consent_year) if consent was absent at T1 and given later."""
        return z3.If(self.defect == 11, self.consent_year, self.wedding_year)

    def child_born_in_unretroacted_gap(self) -> z3.ExprRef:
        """True iff child was born during [T1, T2) after wedding yet before retroactive anchor."""
        return z3.And(
            self.child_birth_year >= self.wedding_year,
            self.child_birth_year < self.retroactive_start_year(),
        )

    def extract(self, m: z3.ModelRef) -> dict[str, Any]:
        return {
            "rite": COUPLE_RITES[ival(m, self.rite)],
            "defect": SANATION_DEFECTS[ival(m, self.defect)],
            "authority": SANATION_AUTHORITIES[ival(m, self.authority)],
            "wedding_year_T1": ival(m, self.wedding_year),
            "consent_year_T2": ival(m, self.consent_year),
            "child_birth_year_Tc": ival(m, self.child_birth_year),
            "sanation_year_T3": ival(m, self.sanation_year),
            "spouse_died_year": ival(m, self.spouse_died_year),
            "natural_consent_perseveres": bval(m, self.natural_consent_perseveres),
            "common_error": bval(m, self.common_error),
            "compound_eastern_dispensable": bval(m, self.compound_eastern_dispensable),
            "compound_eastern_cceo826_cond": bval(m, self.compound_eastern_cceo826_cond),
            "renewal_of_consent": bval(m, self.renewal_of_consent),
            "outcomes": {
                "ecclesia_supplet_cures": bval(m, self.ecclesia_supplet_cures_defect()),
                "cic_sanatio_valid": bval(m, self.cic_sanatio_valid()),
                "cceo_sanatio_valid": bval(m, self.cceo_sanatio_valid()),
                "retroactive_start_year": ival(m, self.retroactive_start_year()),
                "child_in_unretroacted_gap": bval(m, self.child_born_in_unretroacted_gap()),
            },
        }


def run_intersection_b() -> dict[str, Any]:
    t0 = time.perf_counter()
    findings: dict[str, Any] = {}

    # -------------------------------------------------------------------------
    # Blind Query B1: ceased_divine_impediment_bar_and_patriarch_split
    # Part 1: Ceased divine-law impediment (prior spouse died!) — NO impediment
    # currently exists and consent perseveres, yet BOTH Latin Diocesan Bishop
    # (CIC c. 1165 §2 'quod iam cessavit') AND Eastern Patriarch/Eparchial Bishop
    # (CCEO c. 852 'impedimenti iuris divini iam cessati') are STRICTLY BARRED!
    # -------------------------------------------------------------------------
    s1 = z3.Solver()
    b1 = IntersectionBModel("b1")
    s1.add(b1.domain_constraints())
    s1.add(
        b1.defect == 6,  # divineImpedimentCeased
        b1.natural_consent_perseveres == True,
        b1.consent_revoked_later == False,
        b1.authority == 1,  # diocesanBishop
        z3.Not(b1.cic_sanatio_valid()),
        z3.Not(b1.cceo_sanatio_valid()),
    )
    assert s1.check() == z3.sat
    w_ceased_bishop = b1.extract(s1.model())

    # Verify via Z3 UNSAT that NO non-papal authority (0, 1, 2, 3) can EVER sanate
    # a ceased divine-law impediment in EITHER CIC or CCEO!
    s1_unsat = z3.Solver()
    b1u = IntersectionBModel("b1u")
    s1_unsat.add(b1u.domain_constraints())
    s1_unsat.add(
        b1u.defect == 6,
        b1u.authority != 4,
        z3.Or(b1u.cic_sanatio_valid(), b1u.cceo_sanatio_valid()),
    )
    r1_unsat = s1_unsat.check()
    assert r1_unsat == z3.unsat

    # Part 2 (Blind Cross-Code Competence Asymmetry):
    # Find impediments where Eastern Patriarch (CCEO c. 852 + c. 795 §2) CAN grant
    # sanatio in radice while Latin Diocesan Bishop (CIC c. 1165 §2 + c. 1078 §2) CANNOT!
    # Enumerate ALL such defect families via Z3 blocking clauses!
    s_pat = z3.Solver()
    bp_lat = IntersectionBModel("bp_lat")
    bp_eas = IntersectionBModel("bp_eas")
    s_pat.add(bp_lat.domain_constraints())
    s_pat.add(bp_eas.domain_constraints())
    s_pat.add(
        bp_lat.defect == bp_eas.defect,
        bp_lat.natural_consent_perseveres == True,
        bp_eas.natural_consent_perseveres == True,
        bp_lat.consent_revoked_later == False,
        bp_eas.consent_revoked_later == False,
        bp_eas.compound_eastern_cceo826_cond == False,
        bp_lat.authority == 1,   # Latin Diocesan Bishop
        bp_eas.authority == 3,   # Eastern Patriarch
        z3.Not(bp_lat.cic_sanatio_valid()),
        bp_eas.cceo_sanatio_valid(),
    )
    patriarch_advantage_defects = []
    while s_pat.check() == z3.sat:
        m = s_pat.model()
        d_idx = ival(m, bp_lat.defect)
        patriarch_advantage_defects.append({
            "defect": SANATION_DEFECTS[d_idx],
            "latin_diocesan_bishop_cic_valid": bval(m, bp_lat.cic_sanatio_valid()),
            "eastern_patriarch_cceo_valid": bval(m, bp_eas.cceo_sanatio_valid()),
        })
        s_pat.add(bp_lat.defect != d_idx)

    assert len(patriarch_advantage_defects) == 2  # reservedPontificalVow, reservedCrime!

    findings["B1_ceased_divine_impediment_and_patriarchal_sanation_split"] = {
        "query_class": "cross_book_competence_split",
        "z3_status": "sat + unsat_universal",
        "description": (
            "1) Even after a divine/natural-law impediment (e.g., prior valid bond) has "
            "completely ceased by the prior spouse's death and natural consent perseveres, "
            "BOTH CIC c. 1165 §2 ('quod iam cessavit') and CCEO c. 852 ('impedimenti iuris "
            "divini iam cessati') strictly bar every non-papal authority (verified UNSAT); "
            "only the Apostolic See can grant radical sanation. "
            "2) Exhaustive Z3 blocking enumeration isolates the exact 2 reserved impediments "
            "where an Eastern Patriarch CAN grant sanatio in radice (CCEO c. 852 + c. 795 §2) "
            "while a Latin Diocesan Bishop CANNOT (CIC c. 1165 §2 + c. 1078 §2): "
            "public perpetual vow of chastity and crime (conjugicide)."
        ),
        "ceased_divine_witness": w_ceased_bishop,
        "non_papal_ceased_divine_unsat": str(r1_unsat),
        "patriarch_over_diocesan_bishop_defects": patriarch_advantage_defects,
    }

    # -------------------------------------------------------------------------
    # Blind Query B2: retroactivity_boundary_paradox (CIC c. 1162 §2 / CCEO c. 851 §2)
    # Synthesize minimal temporal gap [T1, T2) where sanatio is VALID yet
    # retroactivity stops at T2 > T1, leaving a child born at Tc in [T1, T2)
    # outside standard c. 1161 §2 wedding-date retroactivity!
    # -------------------------------------------------------------------------
    opt_b2 = z3.Optimize()
    b2 = IntersectionBModel("b2")
    opt_b2.add(b2.domain_constraints())
    opt_b2.add(
        b2.cic_sanatio_valid(),
        b2.child_born_in_unretroacted_gap(),
        b2.authority == 1,  # diocesanBishop
        b2.rite == 0,       # latin
        b2.wedding_year == 2020,
    )
    opt_b2.minimize(b2.consent_year - b2.wedding_year)
    opt_b2.minimize(b2.sanation_year - b2.consent_year)
    res_b2 = opt_b2.check()
    assert res_b2 == z3.sat
    m_b2 = opt_b2.model()
    findings["B2_retroactivity_boundary_window_gap"] = {
        "query_class": "temporal_retroactivity_paradox",
        "z3_status": str(res_b2),
        "description": (
            "When natural consent was initially absent at wedding T1 (e.g., simulation or "
            "grave fear) and only truly given at T2 > T1, CIC c. 1162 §2 and CCEO c. 851 §2 "
            "permit valid radical sanation, but retroactivity is strictly capped at T2 rather "
            "than T1 (c. 1161 §2). Z3 Optimize() synthesizes the exact minimal 1-year gap "
            "[T1=2020, T2=2021) leaving Tc=2020 outside the retroactive window."
        ),
        "witness": b2.extract(m_b2),
    }

    # -------------------------------------------------------------------------
    # Blind Query B3: mixed_rite_ecclesia_supplet_vs_sanatio_split
    # Defective lay delegation under c. 1112 with common error:
    #   - Literal c. 144 §2 does NOT cure it.
    #   - For two Latins: Diocesan Bishop CAN cure via sanatio in radice (c. 1165 §2).
    #   - For mixed Latin-Eastern marriage ALSO bearing an Eastern-only impediment
    #     (CCEO c. 809/811 or c. 826): Latin Diocesan Bishop's sanatio satisfies CIC
    #     alone yet FAILS CCEO!
    # -------------------------------------------------------------------------
    s_b3 = z3.Solver()
    b_lat = IntersectionBModel("b3_lat")
    b_mix = IntersectionBModel("b3_mix")
    s_b3.add(b_lat.domain_constraints())
    s_b3.add(b_mix.domain_constraints())
    s_b3.add(
        b_lat.rite == 0,  # latin
        b_mix.rite == 2,  # mixedLatinEastern
        b_lat.defect == 8,  # layDelegateCommonError1112
        b_mix.defect == 8,  # layDelegateCommonError1112
        b_lat.common_error == True,
        b_mix.common_error == True,
        b_lat.natural_consent_perseveres == True,
        b_mix.natural_consent_perseveres == True,
        b_lat.consent_revoked_later == False,
        b_mix.consent_revoked_later == False,
        b_lat.authority == 1,  # diocesanBishop
        b_mix.authority == 1,  # diocesanBishop
        b_lat.compound_eastern_dispensable == False,
        b_lat.compound_eastern_cceo826_cond == False,
        # Mixed couple has compound Eastern-only impediment (CCEO c. 809/811 or c. 826)
        b_mix.compound_eastern_dispensable == True,
        b_mix.compound_eastern_cceo826_cond == False,
        # Exact split: neither cured by literal c. 144 §2; Latin cured by bishop sanatio;
        # mixed-rite splits CIC=valid vs CCEO=invalid!
        z3.Not(b_lat.ecclesia_supplet_cures_defect()),
        z3.Not(b_mix.ecclesia_supplet_cures_defect()),
        b_lat.cic_sanatio_valid(),
        b_mix.cic_sanatio_valid(),
        z3.Not(b_mix.cceo_sanatio_valid()),
    )
    assert s_b3.check() == z3.sat
    m_b3 = s_b3.model()
    findings["B3_mixed_rite_ecclesia_supplet_vs_sanatio_split"] = {
        "query_class": "mixed_rite_sanatio_divergence",
        "z3_status": "sat",
        "description": (
            "Defective lay marriage delegation under c. 1112 with common error falls outside "
            "literal c. 144 §2 ('ecclesia supplet'). For two Latin Catholics, the Diocesan "
            "Bishop validly cures the marriage via sanatio in radice (c. 1165 §2). For a "
            "mixed Latin-Eastern marriage also carrying an Eastern-only impediment (CCEO "
            "c. 809 §1 collateral affinity or c. 811 §1 spiritual relationship), the Latin "
            "Diocesan Bishop's sanatio cures the Latin defect yet leaves the marriage INVALID "
            "under CCEO c. 852!"
        ),
        "latin_couple_cured_witness": b_lat.extract(m_b3),
        "mixed_rite_split_witness": b_mix.extract(m_b3),
    }

    # -------------------------------------------------------------------------
    # Blind Query B4: Universal UNSAT safety checks across all 26 variables
    # -------------------------------------------------------------------------
    unsat_checks = {}
    for check_name, extra in [
        (
            "active_divine_impediment_never_sanable",
            lambda m: [m.defect == 5, z3.Or(m.cic_sanatio_valid(), m.cceo_sanatio_valid())],
        ),
        (
            "lacking_consent_never_sanable",
            lambda m: [
                z3.Not(m.natural_consent_perseveres),
                z3.Or(m.cic_sanatio_valid(), m.cceo_sanatio_valid()),
            ],
        ),
        (
            "sacred_orders_never_sanable_below_pope",
            lambda m: [
                m.defect == 2,
                m.authority != 4,
                z3.Or(m.cic_sanatio_valid(), m.cceo_sanatio_valid()),
            ],
        ),
        (
            "local_ordinary_non_bishop_never_sanates",
            lambda m: [
                m.authority == 0,
                z3.Or(m.cic_sanatio_valid(), m.cceo_sanatio_valid()),
            ],
        ),
    ]:
        su = z3.Solver()
        bu = IntersectionBModel(f"u_{check_name}")
        su.add(bu.domain_constraints())
        su.add(extra(bu))
        res_u = su.check()
        assert res_u == z3.unsat, f"Expected UNSAT for {check_name}, got {res_u}"
        unsat_checks[check_name] = str(res_u)

    findings["B4_universal_sanatio_invariants_unsat"] = {
        "query_class": "universal_unsat_verification",
        "checks": unsat_checks,
    }

    elapsed_ms = round((time.perf_counter() - t0) * 1000, 2)
    return {
        "name": "Intersection B: Sanatio in Radice (CIC cc. 1161-1165) x Impediments x c. 144 x Consent x CCEO (cc. 795, 848-852)",
        "symbolic_variable_count": len(b1.all_vars),
        "elapsed_ms": elapsed_ms,
        "findings": findings,
    }


def main() -> None:
    t_total = time.perf_counter()
    inter_a = run_intersection_a()
    inter_b = run_intersection_b()
    total_ms = round((time.perf_counter() - t_total) * 1000, 2)

    report = {
        "z3_version": z3.get_version_string(),
        "total_symbolic_variables": (
            inter_a["symbolic_variable_count"] + inter_b["symbolic_variable_count"]
        ),
        "total_elapsed_ms": total_ms,
        "intersections": {
            "intersection_A": inter_a,
            "intersection_B": inter_b,
        },
        "lean_certificate_module": "CanonLaw/MultiBookBlindHunter.lean",
    }

    REPORT_PATH.write_text(json.dumps(report, indent=2) + "\n", encoding="utf-8")
    print(f"Wrote {REPORT_PATH}")
    print(f"Z3 {report['z3_version']} | {report['total_symbolic_variables']} symbolic vars | {total_ms} ms")
    print("Intersection A findings:", list(inter_a["findings"].keys()))
    print("Intersection B findings:", list(inter_b["findings"].keys()))
    bands = inter_a["findings"]["A4_same_diocese_three_way_usd_threshold_split"]["bands"]
    for k, v in bands.items():
        print(f"  {k}: ${v['min_split_usd']:,} .. ${v['max_split_usd']:,}")
    print(
        "  B1 Patriarch > Diocesan Bishop defects:",
        [d["defect"] for d in inter_b["findings"]["B1_ceased_divine_impediment_and_patriarchal_sanation_split"]["patriarch_over_diocesan_bishop_defects"]],
    )
    b2w = inter_b["findings"]["B2_retroactivity_boundary_window_gap"]["witness"]
    print(
        f"  B2 Retroactivity gap: T1={b2w['wedding_year_T1']}, Tc={b2w['child_birth_year_Tc']}, "
        f"T2={b2w['consent_year_T2']}, T3={b2w['sanation_year_T3']}"
    )


if __name__ == "__main__":
    main()
