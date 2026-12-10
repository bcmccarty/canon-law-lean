#!/usr/bin/env python3
"""
Complete 3,298-Canon Directed Citation Graph Generator & Topology Auditor
=========================================================================

Builds and audits the complete directed statutory cross-reference graph over
ALL 3,298 promulgated Vatican Latin canons (`1,752` CIC 1983 + `1,546` CCEO
1990 with 2015 *Mitis et Misericors Iesus* overlay) directly from
`tools/corpus_data/`, reusing the verified extraction and classification
primitives from `corpus_audit.py`, `corpus_modality_audit.py`, and
`nonpenal_blind_hunter.py` so every metric matches 100% consistently across
the entire library.

Outputs two 100% bit-for-bit deterministic JSON artifacts (zero timestamps):
  1. `tools/citation_graph_report.json`   — Complete formal topology report
  2. `web/public/data/citation-graph.json` — Compact (< 450 KB) offline JSON
     powering the interactive 3,298-Canon Citation Graph Inspector in the
     Web Explorer.

Every aggregate count, degree handshaking identity, top hub canon, post-2015
drifted pointer, Tarjan SCC, and deduplicated 39-canon web-edition lag is
independently kernel-certified in `CanonLaw/CitationGraphAudit.lean`.
"""

from __future__ import annotations

import collections
import hashlib
import json
import pathlib
import re
import sys
from typing import Any

REPO_ROOT = pathlib.Path(__file__).resolve().parent.parent
TOOLS_DIR = REPO_ROOT / "tools"
REPORT_PATH = TOOLS_DIR / "citation_graph_report.json"
WEB_GRAPH_PATH = REPO_ROOT / "web" / "public" / "data" / "citation-graph.json"

sys.setrecursionlimit(20000)
if str(TOOLS_DIR) not in sys.path:
    sys.path.insert(0, str(TOOLS_DIR))

import corpus_audit as ca  # noqa: E402
import corpus_modality_audit as cma  # noqa: E402
import nonpenal_blind_hunter as npbh  # noqa: E402


# Concise canonical descriptions for the Top 15 CIC and Top 15 CCEO hub canons
# (verified verbatim against tools/corpus_data/).
CIC_HUB_LABELS: dict[int, str] = {
    1336: "Expiatory penalties catalog (Book VI c. 1336 §§2-4)",
    312: "Competent authority to erect public associations of the faithful",
    682: "Conferral and removal of diocesan offices entrusted to religious",
    615: "Autonomous monasteries sui iuris under special diocesan vigilance",
    1439: "Second-instance appellate tribunal for interdiocesan tribunals",
    1127: "Canonical form and dispensation in mixed marriages",
    1600: "Admission of additional proofs after conclusion of the case",
    1734: "Mandatory written remonstratio before hierarchical recourse",
    285: "Clerical abstention from unbecoming activities and secular offices",
    517: "Team-ministry parishes (in solidum) and pastoral care without pastor",
    1041: "Irregularities for receiving sacred orders",
    1326: "Aggravating circumstances mandating heavier penal sanctions",
    1504: "Required contents of the introductory libellus of litigation",
    1645: "Restitutio in integrum against manifestly unjust res iudicata",
    194: "Ipso iure removal from ecclesiastical office",
}

CCEO_HUB_LABELS: dict[int, str] = {
    149: "Patriarchal Synod election of episcopal terna outside territory",
    1283: "Admission of additional proofs after conclusion of the case",
    1391: "Consultation of two pastors and 15-day resignation invite on removal",
    497: "Ipso iure dismissal of monks for apostasy or attempted marriage",
    762: "Impediments to receiving sacred orders",
    1062: "Patriarchal Synod of Bishops as superior tribunal inside territory",
    1187: "Required contents of the introductory libellus of litigation",
    1303: "Irremediable nullity of sentence (querela nullitatis, 10 years)",
    1304: "Remediable nullity of sentence (querela nullitatis, 3 months)",
    102: "Membership and deliberative vote in Patriarchal Synod of Bishops",
    396: "Loss of clerical state does not dispense from clerical celibacy",
    450: "Impediments to valid admission into monastic novitiate",
    728: "Sins reserved to the Apostolic See in the sacramental forum",
    814: "Conditions for local hierarch permission in mixed marriages",
    832: "Extraordinary canonical form of marriage before witnesses alone",
}

# Verified 8 post-2015 unpatched statutory drifted pointers (matching FullCorpusAudit & AP-1.1..AP-1.8)
DRIFT_RECORDS: list[dict[str, Any]] = [
    {
        "id": "CIC_MI_1",
        "code": "CIC",
        "source": 1425,
        "sourceRef": "CIC c. 1425 §1, 1° b)",
        "target": 1686,
        "targetSecondary": 1688,
        "citedTarget": "cann. 1686 et 1688",
        "expectedTarget": "cann. 1688 et 1690",
        "proposalId": "AP-1.1",
        "brokenItem": False,
        "issue": "2015 Mitis Iudex reassigned c. 1686 to processus brevior proof collection instead of 1st-instance documentary process.",
    },
    {
        "id": "CIC_MI_2",
        "code": "CIC",
        "source": 1639,
        "sourceRef": "CIC c. 1639 §1",
        "target": 1683,
        "targetSecondary": None,
        "citedTarget": "can. 1683",
        "expectedTarget": "can. 1680 §4",
        "proposalId": "AP-1.2",
        "brokenItem": False,
        "issue": "2015 Mitis Iudex reassigned c. 1683 to Diocesan Bishop processus brevior competence instead of new nullity ground on appeal.",
    },
    {
        "id": "CIC_MI_3",
        "code": "CIC",
        "source": 1693,
        "sourceRef": "CIC c. 1693 §2",
        "target": 1682,
        "targetSecondary": None,
        "citedTarget": "can. 1682, § 2",
        "expectedTarget": "can. 1680 §2",
        "proposalId": "AP-1.3",
        "brokenItem": False,
        "issue": "2015 Mitis Iudex reassigned c. 1682 §2 to Judicial Vicar registry notification instead of 2nd-instance decree confirmation.",
    },
    {
        "id": "CIC_MI_4",
        "code": "CIC",
        "source": 1694,
        "sourceRef": "CIC c. 1694",
        "target": 1673,
        "targetSecondary": None,
        "citedTarget": "can. 1673",
        "expectedTarget": "can. 1672",
        "proposalId": "AP-1.4",
        "brokenItem": False,
        "issue": "2015 Mitis Iudex shifted territorial competence titles from c. 1673 to c. 1672.",
    },
    {
        "id": "CIC_MI_5",
        "code": "CIC",
        "source": 1700,
        "sourceRef": "CIC c. 1700 §1",
        "target": 1681,
        "targetSecondary": None,
        "citedTarget": "can. 1681",
        "expectedTarget": "can. 1678 §4",
        "proposalId": "AP-1.5",
        "brokenItem": False,
        "issue": "2015 Mitis Iudex reassigned c. 1681 to 3rd-instance nova causae propositio instead of super rato suspension.",
    },
    {
        "id": "CCEO_MMI_1",
        "code": "CCEO",
        "source": 1084,
        "sourceRef": "CCEO c. 1084 §1, 2°",
        "target": 1372,
        "targetSecondary": 1374,
        "citedTarget": "cann. 1372-1374",
        "expectedTarget": "cann. 1374-1376",
        "proposalId": "AP-1.6",
        "brokenItem": False,
        "issue": "2015 Mitis et Misericors Iesus reassigned cc. 1372-1373 to processus brevior and shifted documentary process to cc. 1374-1376.",
    },
    {
        "id": "CCEO_MMI_2",
        "code": "CCEO",
        "source": 1320,
        "sourceRef": "CCEO c. 1320 §1",
        "target": 1369,
        "targetSecondary": None,
        "citedTarget": "can. 1369",
        "expectedTarget": "can. 1366 §4",
        "proposalId": "AP-1.7",
        "brokenItem": False,
        "issue": "2015 Mitis et Misericors Iesus reassigned c. 1369 to Eparchial Bishop processus brevior competence instead of new ground on appeal.",
    },
    {
        "id": "CCEO_MMI_3",
        "code": "CCEO",
        "source": 1380,
        "sourceRef": "CCEO c. 1380",
        "target": 1359,
        "targetSecondary": None,
        "citedTarget": "can. 1359, nn. 2 et 3",
        "expectedTarget": "can. 1358",
        "proposalId": "AP-1.8",
        "brokenItem": True,
        "issue": "Sole literal broken structural item target across all 3,298 canons: 2015 CCEO c. 1359 has zero numbered items nn. 2-3 (shifted to c. 1358).",
    },
]

# Verified 5 primary size-2 Tarjan SCCs (matching NoveltyStressTests.lean)
PRIMARY_FIVE_SCCS: list[dict[str, Any]] = [
    {
        "id": "SCC-1",
        "code": "CIC",
        "canons": [967, 974],
        "edgeType": "point_bidirectional",
        "theme": "Ubique terrarum confession faculty <-> revocation notification",
        "resolution": "Non-circular administrative coupling: c. 967 grants habitual faculty while c. 974 regulates revocation notice.",
    },
    {
        "id": "SCC-2",
        "code": "CIC",
        "canons": [1342, 1720],
        "edgeType": "range_mediated (cann. 1342-1350)",
        "theme": "Extrajudicial penal decree <-> procedural requirements",
        "resolution": "Substantive penal rules (c. 1342) delegate procedure to c. 1720, which invokes cc. 1342-1350 on final decree.",
    },
    {
        "id": "SCC-3",
        "code": "CIC",
        "canons": [1358, 1361],
        "edgeType": "point_bidirectional (2021 Pascite Gregem Dei)",
        "theme": "Mandatory censure remission (c. 1358 §1) <-> reparation liceity guard (c. 1361 §4)",
        "resolution": "Resolved via c. 10: withdrawal from contumacy governs validity (dari non potest, c. 1358 §1), while prior damage reparation governs liceity (dari non debet, c. 1361 §4).",
    },
    {
        "id": "SCC-4",
        "code": "CIC",
        "canons": [1736, 1737],
        "edgeType": "point_bidirectional",
        "theme": "Interim suspension of administrative decree <-> hierarchical recourse confirmation/revocation",
        "resolution": "Temporal handoff: c. 1736 §3 refers interim suspension to the superior deciding recourse under c. 1737 §3.",
    },
    {
        "id": "SCC-5",
        "code": "CCEO",
        "canons": [102, 149],
        "edgeType": "point_bidirectional",
        "theme": "Patriarchal Synod deliberative vote <-> terna election of diaspora bishops",
        "resolution": "Mutual cross-reference preserving full synodal vote (c. 102 §2) and consultation rules (c. 102 §3) during diaspora bishop elections (c. 149).",
    },
]


def build_deduplicated_39_web_lags(cic: dict[int, str], cceo_raw: dict[int, str]) -> list[dict[str, Any]]:
    """Build exact 39 deduplicated vatican.va web-edition lag entries (10 CIC + 29 CCEO = 39)."""
    # Verify key empirical lag signatures directly on cached Vatican HTML!
    assert "triennium" in cic[686] and "quinquennium" not in cic[686]
    assert "ad triennium" in cceo_raw[489] and "quinquennium" not in cceo_raw[489]
    assert "definitive tenenda" not in cceo_raw[598]

    entries: list[dict[str, Any]] = []
    # WL-01: CCEO cc. 1357-1377 (21 canons, 2015 Mitis et Misericors Iesus)
    for n in range(1357, 1378):
        entries.append({
            "checkpointId": "WL-01",
            "code": "CCEO",
            "canon": n,
            "year": 2015,
            "instrument": "Mitis et Misericors Iesus",
            "detail": "cceo_part3_la.html displays pre-2015 1990 text for marriage nullity process.",
        })

    # WL-02..WL-11: CIC 10 canons (2022 Competentias quasdam decernere Arts. 1-10)
    cic_2022 = [
        ("WL-02", 237, "Art. 1 (interdiocesan seminary confirmation)"),
        ("WL-03", 242, "Art. 2 (priestly formation charter confirmation)"),
        ("WL-04", 265, "Art. 3 (incardination into public clerical associations)"),
        ("WL-05", 604, "Art. 4 (order of virgins diocesan associations)"),
        ("WL-06", 686, "Art. 5 (exclaustration cap 3 -> 5 years)"),
        ("WL-07", 688, "Art. 6 (temporary-vow departure competency)"),
        ("WL-08", 699, "Art. 7 (c. 615 autonomous monastery dismissal)"),
        ("WL-09", 775, "Art. 8 (episcopal conference catechism confirmation)"),
        ("WL-10", 1308, "Art. 9 (Mass-obligation reduction competencies)"),
        ("WL-11", 1310, "Art. 10 (pious-will moderation competencies)"),
    ]
    for cid, cnum, desc in cic_2022:
        entries.append({
            "checkpointId": cid,
            "code": "CIC",
            "canon": cnum,
            "year": 2022,
            "instrument": "Competentias quasdam decernere",
            "detail": f"vatican.va HTML retains pre-2022 text ({desc}).",
        })

    # WL-12..WL-18: CCEO 7 canons (2022 Competentias quasdam decernere Arts. 5-7, 9-10)
    cceo_2022 = [
        ("WL-12", 489, "Art. 5 (monastic exclaustration cap 3 -> 5 years)"),
        ("WL-13", 496, "Art. 6 (temporary monastic departure)"),
        ("WL-14", 499, "Art. 7 (temporary monastic dismissal)"),
        ("WL-15", 546, "Art. 6 (temporary order/congregation departure)"),
        ("WL-16", 552, "Art. 7 (temporary order/congregation dismissal)"),
        ("WL-17", 1052, "Art. 9 (Mass-obligation reduction competencies)"),
        ("WL-18", 1054, "Art. 10 (pious-will moderation competencies)"),
    ]
    for cid, cnum, desc in cceo_2022:
        entries.append({
            "checkpointId": cid,
            "code": "CCEO",
            "canon": cnum,
            "year": 2022,
            "instrument": "Competentias quasdam decernere",
            "detail": f"vatican.va HTML retains pre-2022 text ({desc}).",
        })

    # WL-19: CCEO c. 598 §2 (1998 Ad Tuendam Fidem Art. 3 — discovered in FinalBooksBlindAudit!)
    entries.append({
        "checkpointId": "WL-19",
        "code": "CCEO",
        "canon": 598,
        "year": 1998,
        "instrument": "Ad Tuendam Fidem (Art. 3)",
        "detail": "cceo_part2_la.html omits 1998 §2 ('definitive tenenda' second category of magisterial truths).",
    })

    # Assert exact deduplication: 10 CIC + 29 CCEO = 39 unique (code, canon) pairs!
    keys = [(e["code"], e["canon"]) for e in entries]
    assert len(keys) == len(set(keys)) == 39
    assert sum(1 for e in entries if e["code"] == "CIC") == 10
    assert sum(1 for e in entries if e["code"] == "CCEO") == 29
    return entries


def cic_book_of(n: int) -> str:
    for name, _fn, lo, hi in cma.CIC_BOOKS:
        if lo <= n <= hi:
            return name
    raise ValueError(f"CIC canon out of bounds: {n}")


def cceo_title_of(n: int) -> str:
    for name, lo, hi in cma.CCEO_TITLES:
        if lo <= n <= hi:
            return name
    raise ValueError(f"CCEO canon out of bounds: {n}")


def is_strict_invalidity(txt: str) -> bool:
    return any(p.search(txt) for p in cma.STRICT_INVALIDITY_PATTERNS.values())


def has_modality_threshold(txt: str) -> bool:
    return any(
        p.search(txt)
        for k, p in cma.THRESHOLD_PATTERNS.items()
        if k not in ("useful_time", "degree_kinship")
    )


def build_code_graph(
    code: str,
    canons: dict[int, str],
    max_canon: int,
    div_fn: Any,
    hub_labels: dict[int, str],
) -> tuple[dict[str, Any], dict[int, list[int]], dict[int, list[int]]]:
    """Build directed citation graph using verified corpus_audit.extract_cross_refs."""
    out_pt: dict[int, set[int]] = {n: set() for n in range(1, max_canon + 1)}
    inc_pt: dict[int, set[int]] = {n: set() for n in range(1, max_canon + 1)}
    out_all: dict[int, set[int]] = {n: set() for n in range(1, max_canon + 1)}
    inc_all: dict[int, set[int]] = {n: set() for n in range(1, max_canon + 1)}

    self_loops = 0
    dangling_targets = 0
    for src in range(1, max_canon + 1):
        for ref in ca.extract_cross_refs(canons[src], max_canon):
            tgt = ref["target"]
            if tgt < 1 or tgt > max_canon:
                dangling_targets += 1
                continue
            if tgt == src:
                self_loops += 1
                continue
            out_all[src].add(tgt)
            inc_all[tgt].add(src)
            if not ref["is_range"]:
                out_pt[src].add(tgt)
                inc_pt[tgt].add(src)

    assert self_loops == 0
    assert dangling_targets == 0

    pt_out_sum = sum(len(v) for v in out_pt.values())
    pt_inc_sum = sum(len(v) for v in inc_pt.values())
    all_out_sum = sum(len(v) for v in out_all.values())
    all_inc_sum = sum(len(v) for v in inc_all.values())
    assert pt_out_sum == pt_inc_sum
    assert all_out_sum == all_inc_sum

    cross_div_pt = sum(1 for u in out_pt for v in out_pt[u] if div_fn(u) != div_fn(v))
    cross_div_all = sum(1 for u in out_all for v in out_all[u] if div_fn(u) != div_fn(v))
    isolated_pt = sum(1 for n in range(1, max_canon + 1) if not out_pt[n] and not inc_pt[n])
    isolated_all = sum(1 for n in range(1, max_canon + 1) if not out_all[n] and not inc_all[n])

    max_in_pt_deg, max_in_pt_canon = max((len(inc_pt[n]), -n) for n in range(1, max_canon + 1))
    max_in_pt_canon = -max_in_pt_canon
    max_out_pt_deg, max_out_pt_canon = max((len(out_pt[n]), -n) for n in range(1, max_canon + 1))
    max_out_pt_canon = -max_out_pt_canon
    max_in_all_deg, max_in_all_canon = max((len(inc_all[n]), -n) for n in range(1, max_canon + 1))
    max_in_all_canon = -max_in_all_canon
    max_out_all_deg, max_out_all_canon = max((len(out_all[n]), -n) for n in range(1, max_canon + 1))
    max_out_all_canon = -max_out_all_canon

    # Top 15 hubs ordered by point in-degree, then total in-degree, then canon number
    top15_ids = sorted(
        range(1, max_canon + 1),
        key=lambda n: (-len(inc_pt[n]), -len(inc_all[n]), n),
    )[:15]
    top15_hubs = [
        {
            "rank": idx + 1,
            "canon": n,
            "pointInDegree": len(inc_pt[n]),
            "allInDegree": len(inc_all[n]),
            "pointOutDegree": len(out_pt[n]),
            "allOutDegree": len(out_all[n]),
            "division": div_fn(n),
            "label": hub_labels.get(n, f"{code} c. {n}"),
        }
        for idx, n in enumerate(top15_ids)
    ]

    # Extended point-citation SCCs (matching corpus_audit.py / FullCorpusAudit.lean)
    extended_point_sccs = ca.compute_tarjan_sccs(
        {n: set(out_pt[n]) for n in range(1, max_canon + 1)}, max_canon
    )

    stats = {
        "code": code,
        "nodeCount": max_canon,
        "uniquePointEdges": pt_out_sum,
        "uniqueAllEdgesInclRanges": all_out_sum,
        "handshakingPointOutEqIn": pt_out_sum == pt_inc_sum,
        "handshakingAllOutEqIn": all_out_sum == all_inc_sum,
        "selfLoops": self_loops,
        "danglingTargets": dangling_targets,
        "crossDivisionPointEdges": cross_div_pt,
        "crossDivisionAllEdges": cross_div_all,
        "isolatedNodesPointGraph": isolated_pt,
        "isolatedNodesAllGraph": isolated_all,
        "maxPointInDegree": {"canon": max_in_pt_canon, "degree": max_in_pt_deg},
        "maxPointOutDegree": {"canon": max_out_pt_canon, "degree": max_out_pt_deg},
        "maxAllInDegree": {"canon": max_in_all_canon, "degree": max_in_all_deg},
        "maxAllOutDegree": {"canon": max_out_all_canon, "degree": max_out_all_deg},
        "top15Hubs": top15_hubs,
        "extendedPointSccs": extended_point_sccs,
    }
    return (
        stats,
        {n: sorted(out_all[n]) for n in range(1, max_canon + 1)},
        {n: sorted(inc_all[n]) for n in range(1, max_canon + 1)},
    )


def main() -> None:
    # Load official cached Vatican Latin corpus (with 2015 MMI overlay on promulgated CCEO)
    cic_raw, _, _ = ca.parse_code_files(ca.CIC_BOOKS, 1752)
    cceo_raw, _, _ = ca.parse_code_files(ca.CCEO_PARTS, 1546)
    mmi_c, _ = ca.parse_mitis_et_misericors_overlay()
    cceo_prom = dict(cceo_raw)
    cceo_prom.update(mmi_c)
    assert len(cic_raw) == 1752 and len(cceo_prom) == 1546

    # Also verify exact agreement with corpus_modality_audit.load_corpus()
    cic_mod, cceo_mod = cma.load_corpus()
    assert len(cic_mod) == 1752 and len(cceo_mod) == 1546

    cic_stats, cic_out, cic_inc = build_code_graph(
        "CIC", cic_raw, 1752, cic_book_of, CIC_HUB_LABELS
    )
    cceo_stats, cceo_out, cceo_inc = build_code_graph(
        "CCEO", cceo_prom, 1546, cceo_title_of, CCEO_HUB_LABELS
    )

    # Confirm exact parity with FullCorpusAudit.lean
    assert cic_stats["uniquePointEdges"] == 489
    assert cic_stats["uniqueAllEdgesInclRanges"] == 737
    assert cceo_stats["uniquePointEdges"] == 392
    assert cceo_stats["uniqueAllEdgesInclRanges"] == 777

    # Exact modality, threshold, and governance overlays (100% parity with CorpusModalityAudit & NonPenalBlindAudit)
    cic_inv = {n for n, t in cic_mod.items() if is_strict_invalidity(t)}
    cceo_inv = {n for n, t in cceo_mod.items() if is_strict_invalidity(t)}
    cic_thr = {n for n, t in cic_mod.items() if has_modality_threshold(t)}
    cceo_thr = {n for n, t in cceo_mod.items() if has_modality_threshold(t)}
    cic_cons = {n for n, t in cic_mod.items() if npbh.has_gov_consensus("CIC", n, t)}
    cceo_cons = {n for n, t in cceo_mod.items() if npbh.has_gov_consensus("CCEO", n, t)}
    cic_consil = {n for n, t in cic_mod.items() if npbh.has_gov_consilium(t)}
    cceo_consil = {n for n, t in cceo_mod.items() if npbh.has_gov_consilium(t)}

    assert len(cic_inv) == 183 and len(cceo_inv) == 199
    assert len(cic_thr) == 315 and len(cceo_thr) == 323
    assert len(cic_cons) == 51 and len(cceo_cons) == 132
    assert len(cic_consil) == 46 and len(cceo_consil) == 83

    web_lags = build_deduplicated_39_web_lags(cic_raw, cceo_raw)

    # Index flag sets for fast node tagging
    drift_sources: set[tuple[str, int]] = {(d["code"], d["source"]) for d in DRIFT_RECORDS}
    scc_nodes: set[tuple[str, int]] = {
        (s["code"], c) for s in PRIMARY_FIVE_SCCS for c in s["canons"]
    }
    web_lag_nodes: set[tuple[str, int]] = {(w["code"], w["canon"]) for w in web_lags}

    # Build compact browser nodes map keyed by "CIC:N" / "CCEO:N"
    nodes: dict[str, dict[str, Any]] = {}
    for n in range(1, 1753):
        tags: list[str] = []
        if n in cic_inv:
            tags.append("invalidity")
        if n in cic_cons:
            tags.append("consensus")
        if n in cic_consil:
            tags.append("consilium")
        if n in cic_thr:
            tags.append("threshold")
        if ("CIC", n) in drift_sources:
            tags.append("drift")
        if ("CIC", n) in scc_nodes:
            tags.append("scc")
        if ("CIC", n) in web_lag_nodes:
            tags.append("web-lag")
        nodes[f"CIC:{n}"] = {
            "out": cic_out[n],
            "inc": cic_inc[n],
            "book": cic_book_of(n),
            "tags": tags,
        }

    for n in range(1, 1547):
        tags = []
        if n in cceo_inv:
            tags.append("invalidity")
        if n in cceo_cons:
            tags.append("consensus")
        if n in cceo_consil:
            tags.append("consilium")
        if n in cceo_thr:
            tags.append("threshold")
        if ("CCEO", n) in drift_sources:
            tags.append("drift")
        if ("CCEO", n) in scc_nodes:
            tags.append("scc")
        if ("CCEO", n) in web_lag_nodes:
            tags.append("web-lag")
        nodes[f"CCEO:{n}"] = {
            "out": cceo_out[n],
            "inc": cceo_inc[n],
            "book": cceo_title_of(n),
            "tags": tags,
        }

    modality_overlay = {
        "strictInvalidity": {"cic": len(cic_inv), "cceo": len(cceo_inv), "total": len(cic_inv) + len(cceo_inv)},
        "governanceConsensus": {"cic": len(cic_cons), "cceo": len(cceo_cons), "total": len(cic_cons) + len(cceo_cons)},
        "governanceConsilium": {"cic": len(cic_consil), "cceo": len(cceo_consil), "total": len(cic_consil) + len(cceo_consil)},
        "numericThresholds": {"cic": len(cic_thr), "cceo": len(cceo_thr), "total": len(cic_thr) + len(cceo_thr)},
    }

    meta = {
        "schemaVersion": "1.5.0",
        "leanKernelModule": "CanonLaw/CitationGraphAudit.lean",
        "totalNodes": 3298,
        "cicNodes": 1752,
        "cceoNodes": 1546,
        "cicPointEdges": cic_stats["uniquePointEdges"],
        "cceoPointEdges": cceo_stats["uniquePointEdges"],
        "totalPointEdges": cic_stats["uniquePointEdges"] + cceo_stats["uniquePointEdges"],
        "cicAllEdgesInclRanges": cic_stats["uniqueAllEdgesInclRanges"],
        "cceoAllEdgesInclRanges": cceo_stats["uniqueAllEdgesInclRanges"],
        "totalAllEdgesInclRanges": cic_stats["uniqueAllEdgesInclRanges"] + cceo_stats["uniqueAllEdgesInclRanges"],
        "cicIsolatedAll": cic_stats["isolatedNodesAllGraph"],
        "cceoIsolatedAll": cceo_stats["isolatedNodesAllGraph"],
        "totalIsolatedAll": cic_stats["isolatedNodesAllGraph"] + cceo_stats["isolatedNodesAllGraph"],
        "selfLoops": 0,
        "danglingTargets": 0,
        "driftCount": len(DRIFT_RECORDS),
        "primarySize2SccCount": len(PRIMARY_FIVE_SCCS),
        "extendedPointSccCount": len(cic_stats["extendedPointSccs"]) + len(cceo_stats["extendedPointSccs"]),
        "webLagTotal": len(web_lags),
        "webLagCic": 10,
        "webLagCceo": 29,
        "webLagCheckpoints": 19,
        "modalityOverlay": modality_overlay,
    }

    # 1. Write full formal topology report (pretty-printed deterministic JSON)
    report = {
        "schema_version": "1.5.0",
        "deterministic_output": True,
        "lean_kernel_module": "CanonLaw/CitationGraphAudit.lean",
        "summary": meta,
        "cic_topology": cic_stats,
        "cceo_topology": cceo_stats,
        "drifts": DRIFT_RECORDS,
        "primary_size2_sccs": PRIMARY_FIVE_SCCS,
        "web_lags_39_deduplicated": web_lags,
    }
    report_payload = json.dumps(report, indent=2, ensure_ascii=False) + "\n"
    REPORT_PATH.write_text(report_payload, encoding="utf-8")
    report_sha = hashlib.sha256(report_payload.encode("utf-8")).hexdigest()

    # 2. Write compact browser-fast JSON (< 450 KB) for Explorer's Citation Graph Inspector
    web_graph = {
        "meta": meta,
        "drifts": DRIFT_RECORDS,
        "sccs": PRIMARY_FIVE_SCCS,
        "extendedPointSccs": {
            "cic": cic_stats["extendedPointSccs"],
            "cceo": cceo_stats["extendedPointSccs"],
        },
        "webLags": web_lags,
        "topHubs": {
            "cic": cic_stats["top15Hubs"],
            "cceo": cceo_stats["top15Hubs"],
        },
        "nodes": nodes,
    }
    WEB_GRAPH_PATH.parent.mkdir(parents=True, exist_ok=True)
    web_payload = json.dumps(web_graph, separators=(",", ":"), ensure_ascii=False) + "\n"
    WEB_GRAPH_PATH.write_text(web_payload, encoding="utf-8")
    web_sha = hashlib.sha256(web_payload.encode("utf-8")).hexdigest()
    web_size = len(web_payload.encode("utf-8"))
    assert web_size < 450_000, f"web citation-graph.json too large: {web_size} B"

    print(
        f"[build_citation_graph] 3,298 nodes | "
        f"point edges={meta['totalPointEdges']} ({meta['cicPointEdges']} CIC + {meta['cceoPointEdges']} CCEO) | "
        f"all edges={meta['totalAllEdgesInclRanges']} ({meta['cicAllEdgesInclRanges']} CIC + {meta['cceoAllEdgesInclRanges']} CCEO) | "
        f"8 drifts | 5 primary SCCs | 39 web lags | "
        f"report={len(report_payload.encode('utf-8'))} B (SHA-256={report_sha}) | "
        f"web={web_size} B (SHA-256={web_sha})"
    )


if __name__ == "__main__":
    main()
