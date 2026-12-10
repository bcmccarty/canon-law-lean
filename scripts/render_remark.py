#!/usr/bin/env python3
"""Render docs/remark.html and docs/remark.pdf: a crisp 4-page plain-English
academic remark on the v1.5.0 Lean 4 & Z3 formalization of the 1983 Code of
Canon Law (CIC) and 1990 Eastern Code (CCEO).

Pure Python 3 standard library + headless Google Chrome for PDF printing.

Usage:
    python3 scripts/render_remark.py [--pdf]
"""

from __future__ import annotations

import argparse
import os
import re
import subprocess
import sys

REPO_ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT_HTML = os.path.join(REPO_ROOT, "docs", "remark.html")
OUT_PDF = os.path.join(REPO_ROOT, "docs", "remark.pdf")

CHROME_CANDIDATES = [
    "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome",
    "/Applications/Chromium.app/Contents/MacOS/Chromium",
    "google-chrome",
    "chromium",
]

HTML_DOCUMENT = """<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <link rel="icon" type="image/svg+xml" href="../favicon.svg">
  <title>A Remark on the Machine-Checked Formalization of the 1983 Code of Canon Law and 1990 Eastern Code in Lean 4</title>
  <style>
    @page {
      size: letter;
      margin: 0.72in 0.78in;
      @bottom-center {
        content: counter(page);
        font-family: "Times New Roman", Times, Georgia, serif;
        font-size: 9.5pt;
        color: #333333;
      }
    }

    * {
      box-sizing: border-box;
    }

    html, body {
      margin: 0;
      padding: 0;
      background: #ffffff;
      color: #111111;
      font-family: "Times New Roman", Times, Georgia, serif;
      font-size: 9.8pt;
      line-height: 1.36;
      -webkit-font-smoothing: antialiased;
    }

    main {
      width: 100%;
    }

    @media screen {
      main {
        max-width: 6.94in;
        margin: 0.6in auto 0.85in auto;
        padding: 0 18px;
      }
    }

    header.doc-header {
      text-align: center;
      margin: 0 0 10.5pt 0;
      padding-bottom: 7.5pt;
      border-bottom: 1.5px solid #111111;
    }

    header.doc-header h1 {
      margin: 0 0 4.5pt 0;
      font-size: 13.8pt;
      font-weight: 700;
      line-height: 1.2;
      letter-spacing: -0.01em;
      color: #111111;
    }

    header.doc-header p {
      text-align: center;
      hyphens: none;
    }

    header.doc-header .subtitle {
      margin: 0 0 3.5pt 0;
      font-size: 9.4pt;
      color: #222222;
    }

    header.doc-header .meta-links {
      margin: 0;
      font-size: 8.4pt;
      line-height: 1.38;
      color: #333333;
    }

    a {
      color: #111111;
      text-decoration: underline;
      text-decoration-thickness: 0.6px;
      text-underline-offset: 1.5px;
    }

    h2 {
      margin: 10pt 0 4pt 0;
      font-size: 10.6pt;
      font-weight: 700;
      line-height: 1.24;
      color: #111111;
      break-after: avoid;
      page-break-after: avoid;
    }

    h2 .sec-num {
      display: inline-block;
      min-width: 15pt;
    }

    p {
      margin: 0 0 5.2pt 0;
      text-align: justify;
      hyphens: auto;
    }

    p.lead-note {
      margin-bottom: 5.5pt;
    }

    code, pre {
      font-family: "Courier New", Courier, Menlo, monospace;
    }

    code {
      font-size: 8.3pt;
      color: #111111;
    }

    pre.cmd-block {
      margin: 5pt 0 6.5pt 0;
      padding: 6pt 8pt;
      border-top: 0.75px solid #111111;
      border-bottom: 0.75px solid #111111;
      background: #ffffff;
      font-size: 7.75pt;
      line-height: 1.42;
      white-space: pre;
      overflow-x: auto;
      -webkit-overflow-scrolling: touch;
      max-width: 100%;
      break-inside: avoid;
      page-break-inside: avoid;
    }

    @media print {
      pre.cmd-block {
        overflow-x: hidden;
      }
    }

    table.booktabs {
      width: 100%;
      border-collapse: collapse;
      margin: 5pt 0 7pt 0;
      border-top: 1.5px solid #111111;
      border-bottom: 1.5px solid #111111;
      font-size: 8.35pt;
      line-height: 1.25;
      break-inside: avoid;
      page-break-inside: avoid;
    }

    table.booktabs caption {
      caption-side: top;
      text-align: left;
      font-size: 8.5pt;
      margin: 0 0 3pt 0;
      color: #222222;
    }

    table.booktabs thead tr {
      border-bottom: 0.75px solid #111111;
    }

    table.booktabs th {
      text-align: left;
      font-weight: 700;
      padding: 3pt 4.5pt;
      vertical-align: bottom;
    }

    table.booktabs td {
      padding: 2.7pt 4.5pt;
      vertical-align: top;
      text-align: left;
    }

    table.booktabs tr {
      break-inside: avoid;
      page-break-inside: avoid;
    }

    table.booktabs tr.subrule td {
      border-top: 0.5px solid #cccccc;
    }

    ol.findings {
      margin: 4.5pt 0 5.5pt 0;
      padding-left: 15pt;
    }

    ol.findings li {
      margin: 0 0 4.6pt 0;
      text-align: justify;
      hyphens: auto;
      break-inside: avoid;
      page-break-inside: avoid;
    }

    ol.findings li strong.item-head {
      font-weight: 700;
    }

    ul.plain-list {
      margin: 4pt 0 6pt 0;
      padding-left: 14pt;
    }

    ul.plain-list li {
      margin: 0 0 3pt 0;
      text-align: left;
      hyphens: none;
      font-size: 9.1pt;
      line-height: 1.32;
    }

    .disclaimer {
      margin-top: 6pt;
      padding-top: 5pt;
      border-top: 0.75px solid #888888;
      font-size: 8.45pt;
      line-height: 1.31;
      color: #333333;
      text-align: justify;
    }

    .math-k {
      font-style: italic;
    }
  </style>
</head>
<body>
<main>

  <header class="doc-header">
    <h1>A Remark on the Machine-Checked Formalization of the 1983 Code of Canon Law and 1990 Eastern Code in Lean 4</h1>
    <p class="subtitle">Release v1.5.0 &middot; December 2026</p>
    <p class="meta-links">
      Interactive Explorer: <a href="https://bcmccarty.github.io/canon-law-lean/">https://bcmccarty.github.io/canon-law-lean/</a>
      &middot; Source: <a href="https://github.com/bcmccarty/canon-law-lean">https://github.com/bcmccarty/canon-law-lean</a><br>
      Full 31-Page Paper: <a href="https://bcmccarty.github.io/canon-law-lean/downloads/paper.pdf">https://bcmccarty.github.io/canon-law-lean/downloads/paper.pdf</a>
    </p>
  </header>

  <h2><span class="sec-num">1.</span>Overview &amp; Scale</h2>
  <p class="lead-note">
    The Catholic Church is governed worldwide by two parallel statutory codes: the 1983 <em>Codex Iuris Canonici</em> (CIC, 1,752 canons) for the Latin Church and the 1990 <em>Codex Canonum Ecclesiarum Orientalium</em> (CCEO, 1,546 canons) for the twenty-three Eastern Catholic Churches <em>sui iuris</em>, together comprising <strong>3,298 universal canons</strong>, supplemented by papal reforms from 1998 through 2025. Because statutes drafted across forty years interact across books&mdash;marriage validity affects penal liability, prescription interacts with Vatican safeguarding decrees, and liturgical transfers shift Sunday obligations&mdash;subtle drafting contradictions and broken cross-references easily escape manual review.
  </p>
  <p>
    We encoded the statutory architecture of both codes, together with major post-promulgation reforms (<em>Ad Tuendam Fidem</em> 1998, <em>Omnium in Mentem</em> 2009, <em>Mitis Iudex</em> &amp; <em>Mitis et Misericors Iesus</em> 2015, <em>De Concordia</em> 2016, <em>Communis Vita</em> 2019, <em>Pascite Gregem Dei</em> &amp; revised <em>Sacramentorum Sanctitatis Tutela</em> [SST] 2021, <em>Praedicate Evangelium</em> &amp; <em>Competentias quasdam decernere</em> 2022, permanent <em>Vos Estis Lux Mundi</em> [VELM], <em>Vocare Peccatores</em> &amp; <em>Expedit ut iura</em> 2023, and the Jan. 23, 2025 DDW Note Prot. n. 51/25), in <strong>Lean 4</strong> (<code>leanprover/lean4:v4.35.0</code>), a proof assistant whose kernel rejects any argument with a missing step. We paired Lean with the <strong>Z3 5.3.0</strong> solver to search systematically for edge cases, drafting conflicts, and statutory deadlocks, then replayed every counterexample and universal safety theorem inside Lean&rsquo;s trusted kernel.
  </p>

  <table class="booktabs">
    <caption><strong>Table 1.</strong> Verified artifact inventory for Release v1.5.0 (pure Lean 4 standard library, zero Mathlib or external Lean packages).</caption>
    <thead>
      <tr>
        <th style="width: 24%;">Verification Dimension</th>
        <th style="width: 40%;">Audited v1.5.0 Value</th>
        <th style="width: 36%;">Mechanism / Source</th>
      </tr>
    </thead>
    <tbody>
      <tr>
        <td>Lean 4 Codebase</td>
        <td><strong>61</strong> <code>.lean</code> files (59 library + 2 executables), <strong>69,687</strong> lines</td>
        <td><code>lake clean &amp;&amp; lake build</code> (61 + 81 jobs, 0 warnings)</td>
      </tr>
      <tr class="subrule">
        <td>Machine-Checked Proofs</td>
        <td><strong>2,240</strong> theorems (2,217 public, 23 private); <strong>61</strong> case studies</td>
        <td>0 <code>sorry</code>, 0 <code>admit</code>, 0 custom axioms</td>
      </tr>
      <tr class="subrule">
        <td>Kernel Axiom Audit</td>
        <td><strong>38,407</strong> compiled constants (13,473 <code>thmInfo</code>), 0 bad</td>
        <td><code>Lean.collectAxioms</code>: <code>[propext, Classical.choice, Quot.sound]</code></td>
      </tr>
      <tr class="subrule">
        <td>Dual-Code Partition</td>
        <td><strong>3,298 / 3,298</strong> canons (1,752 CIC + 1,546 CCEO), zero gaps</td>
        <td><code>Catalog.lean</code>, <code>EasternCatalog.lean</code>, 100% book audit</td>
      </tr>
      <tr class="subrule">
        <td>Single-Source Lean &rarr; Z3</td>
        <td><strong>44 / 44</strong> checks PASS; <strong>22 / 22</strong> live Z3 models verified in Lean</td>
        <td><code>lake exe canon-smt</code> + 22 universal UNSAT kernel proofs</td>
      </tr>
      <tr class="subrule">
        <td>Compiled CLI &amp; Harness</td>
        <td><strong>11</strong> CLI subcommands (incl. 6/6 kernel <code>audit</code>); <strong>14 / 14</strong> scripts</td>
        <td><code>lake exe canon-cli</code>; <code>./scripts/reproduce_all.sh</code></td>
      </tr>
    </tbody>
  </table>

  <p>
    Two engineering choices keep verification honest. First, the Lean codebase uses zero external dependencies&mdash;not even Mathlib&mdash;so all 61 files build cleanly from scratch with zero warnings. Second, to eliminate the &ldquo;translation gap&rdquo; between a proof assistant and an external solver, our native executable <code>canon-smt</code> compiles all 44 queries directly from Lean&rsquo;s own syntax trees to SMT-LIB2, runs Z3, parses all 22 live Z3 <code>(get-model)</code> outputs inside Lean, and evaluates each model to <code>true</code> at runtime alongside 22 universal kernel proofs that patched or safe rules admit no counterexample.
  </p>

  <h2><span class="sec-num">2.</span>Where Logic Stops (and 36/36 Court Validation)</h2>
  <p>
    Law is not arithmetic, and canon law least of all. Some canonical norms are crisp black-letter rules: minimum ages, fixed appeal deadlines, or explicit invalidating clauses under CIC c. 10 and CCEO c. 1495 (a law invalidates an act only when it expressly says so). Other norms deliberately invoke open-textured human judgments&mdash;<em>grave fear</em> (c. 1103), <em>grave defect of discretion of judgment</em> (c. 1095 n. 2&deg;), <em>just cause</em> for alienating property (c. 1293 &sect;1), or judicial <em>moral certitude</em> (c. 1608). A formal system that pretended to compute a bishop&rsquo;s prudence or a judge&rsquo;s weighing of witness credibility would be false.
  </p>
  <p>
    We draw an explicit mathematical boundary using Strong Kleene three-valued logic (<span class="math-k">K</span><sub>3</sub>: <code>knownFalse</code>, <code>openPrudential</code>, <code>knownTrue</code>) paired with a minimal decision-pivot engine (<code>OpenTexture.lean</code>, <code>DignitasAndRota.lean</code>). Whenever black-letter statutes already settle a case, the engine decides crisply with zero pivots. Whenever an outcome hinges on unweighed prudential evidence, it refuses to guess, returns <code>openPrudential</code>, and identifies the exact smallest set of factual questions that would flip the ruling. We prove formally that settled verdicts are invariant under every completion of unsettled facts, alongside a permutation-invariant defeasible interpreter over all 43 Authentic Interpretations (1984&ndash;2025) and preference-based Dyadic Deontic Logic (<code>DeonticCTD.lean</code>) for contrary-to-duty obligations.
  </p>
  <p>
    To verify our engines against real adjudication without hardcoding verdicts, we built a <strong>36-case validation benchmark</strong> of primary-source verified published decisions (<code>RotaSignaturaBenchmark.lean</code>, <code>JurisprudenceBenchmarkV2.lean</code>): 12 single-ground Roman Rota marriage sentences (RR-01..12), 6 multi-ground cumulative Rota sentences (MG-01..06, including split-ground rulings <em>coram</em> Agostino De Angelis, June 25, 2009, <em>RRDec</em> 101, p. 106, and <em>coram</em> Eduardo Davino, June 25, 1993, <em>RRDec</em> 85, pp. 486&ndash;494), 6 Penal/Dicastery rulings (PD-01..06), 6 Eastern CCEO decisions (EC-01..06, incl. the 1999 Authentic Interpretation on CCEO c. 1442, <em>AAS</em> 91, p. 918), and 6 administrative Apostolic Signatura decrees (AS-01..06). Dynamic execution yields <strong>36/36 (100%) exact concordance</strong> (<strong>20 true positives, 16 true negatives, 0 FP, 0 FN</strong>), 14/14 per-ground agreement on multi-ground cases, and a pure Lean What-If Evidence Toggle engine (6/6 parity) letting readers toggle individual facts live in the browser and watch pivots and rulings update in lockstep with Lean.
  </p>

  <h2><span class="sec-num">3.</span>What the Compiler Actually Found</h2>
  <p>
    Automated Z3 audits and citation-graph scans across all 3,298 official Vatican Latin canons (completing 100% book-level blind auditing across all 7 CIC Books and all 31 CCEO Titles) uncovered concrete drafting bugs, cross-code inversions, and broken official references verifiable directly from the published Latin texts. Table 2 summarizes the six headline discoveries, explained below in plain English.
  </p>

  <table class="booktabs">
    <caption><strong>Table 2.</strong> Six headline empirical findings verified against official Vatican Latin texts, synthesized by Z3 5.3.0, and certified in Lean 4.</caption>
    <thead>
      <tr>
        <th style="width: 23%;">Finding</th>
        <th style="width: 22%;">Primary Canons / Scope</th>
        <th style="width: 40%;">Verified Statutory Defect or Structural Divergence</th>
        <th style="width: 15%;">Formal Repair</th>
      </tr>
    </thead>
    <tbody>
      <tr>
        <td>1. CSAM Inclusion Inversion</td>
        <td>2021 SST Art. 6 n. 2&deg;; VELM; CIC 1398; CCEO 1453</td>
        <td>SST restricts DDF CSAM reservation strictly to minors &lt;18, flipping CCEO &sub; SST = CIC &sub; VELM to SST &sub; CCEO &sub; CIC = VELM (37/60 profiles fragmented).</td>
        <td>Proposal #18 (<code>Q7</code>)</td>
      </tr>
      <tr class="subrule">
        <td>2. Lay-Leader Prescription Trap</td>
        <td>2023 VELM Art. 6 f); CIC c. 1362; CCEO c. 1152</td>
        <td>Lay moderators follow a 7-yr delict-date clock vs. age-38 clerical clock: abusing an 8-yr-old expires at victim age 15 (hits all victims &le;10).</td>
        <td>Proposal #21 (<code>Q3</code>)</td>
      </tr>
      <tr class="subrule">
        <td>3. Sole Optional Specific Crime</td>
        <td>68 penal canons (CCEO c. 1440; CIC 1382 vs. CCEO 1442)</td>
        <td>CCEO c. 1440 (<em>communicatio in sacris</em>) is the lone optional specific delict (35/35 CIC &amp; 31/32 CCEO mandatory); Eucharist clerical add-on reversed.</td>
        <td>Proposals #19&ndash;#20 (<code>Q13</code>)</td>
      </tr>
      <tr class="subrule">
        <td>4. Broken Links &amp; 39 Web Lags</td>
        <td>3,298-canon graph (881/1,514 edges); CCEO 1380, 598 &sect;2</td>
        <td>8 post-2015 drifted pointers (sole broken item target: CCEO c. 1380 &rarr; c. 1359 nn. 2&ndash;3); 39 stale <code>vatican.va</code> pages incl. 1998 CCEO c. 598 &sect;2.</td>
        <td>Proposals #1&ndash;#8; <code>WL-01..19</code></td>
      </tr>
      <tr class="subrule">
        <td>5. Backwards Tax &amp; Synodal Density</td>
        <td>3,298-canon census; CIC 1263 vs. CCEO 1012 &sect;1; CCEO 795</td>
        <td>CCEO embeds 2.933&times; higher binding <em>consensus</em> density (4.75&times; temporal goods); tax validity flips both ways; monastery vow <em>casus perplexus</em> deadlock.</td>
        <td>Proposals #22, #25 (<code>Q14</code>)</td>
      </tr>
      <tr class="subrule">
        <td>6. Paperwork Traps &amp; 100-Yr Calendar</td>
        <td>CCEO 552 &sect;3, 1315, 1019; CIC 1308; 2025&ndash;2124 sweep</td>
        <td>15d vs. 30d temp-vow appeal split; missing withheld-copy appeal pause; 20-yr (30..49) prescription band; 5,849/36,524 (16.01%) conference split days.</td>
        <td>Proposals #26&ndash;#29 (<code>Q12, Q16&ndash;17, Q20</code>)</td>
      </tr>
    </tbody>
  </table>

  <ol class="findings">
    <li>
      <strong class="item-head">Upside-Down CSAM Inclusion Inversion.</strong> Four Vatican instruments govern sexual abuse and child sexual abuse material (CSAM): 2023 permanent <em>Vos Estis Lux Mundi</em>, 2021 revised SST, 2021 CIC c. 1398, and 2023 CCEO c. 1453. For contact sexual offenses, their victim scopes nest cleanly from narrowest to broadest (CCEO &sub; SST = CIC &sub; VELM). For CSAM, however, 2021 SST Art. 6 n. 2&deg; covers only minors under 18, flipping the hierarchy to SST &sub; CCEO &sub; CIC = VELM. A cleric who acquires pornographic images of an adult who habitually lacks the use of reason commits a canonical crime under both codes and VELM, yet falls <em>outside</em> Dicastery for the Doctrine of the Faith reservation under SST (37/60 literal profiles fragmented).
    </li>
    <li>
      <strong class="item-head">Pre-Adulthood Prescription Trap for Lay Leaders.</strong> Permanent 2023 VELM added Art. 6 f) to bring lay moderators of international associations under Vatican accountability alongside bishops, yet canonical prescription periods were never synchronized. Clerics abusing a minor remain prosecutable under SST Art. 8 &sect;2 until twenty years after the victim turns 18 (victim age 38), whereas non-clerics remain under the seven-year delict-date clock of CIC c. 1362 &sect;1 n. 2&deg; / CCEO c. 1152 &sect;2 n. 2&deg;. If a lay moderator abuses an 8-year-old child, prosecution expires at victim age 15&mdash;three years before adulthood. Our proof shows this trap hits every victim aged 10 or younger.
    </li>
    <li>
      <strong class="item-head">The Single Forgotten Optional Crime Out of 68.</strong> The 2021 Book VI reform and 2023 Eastern <em>Vocare Peccatores</em> replaced permissive wording (&ldquo;may be punished&rdquo;) with mandatory duties (&ldquo;is to be punished&rdquo;). Across all 68 delict canons (36 CIC incl. c. 1399, 32 CCEO), 35/35 Latin and 31/32 Eastern specific delicts are now mandatory, leaving exactly one orphan: CCEO c. 1440 (prohibited <em>communicatio in sacris</em>), which still reads <em>puniri potest</em> (&ldquo;may be punished&rdquo;) against mandatory CIC c. 1381 (<em>puniatur</em>). Conversely, on Eucharistic profanation, extra clerical penalties swap strictness: optional in Latin CIC c. 1382 &sect;1, mandatory in Eastern CCEO c. 1442 &sect;1.
    </li>
    <li>
      <strong class="item-head">Literal Broken Links &amp; 39 Live <code>vatican.va</code> Web Lags.</strong> Parsing every cross-reference across all 3,298 canons yields a directed graph with <strong>881 point edges</strong> (489 CIC, 392 CCEO) and <strong>1,514 range-expanded edges</strong> (737 CIC, 777 CCEO), universal degree handshaking, zero self-loops, zero nonexistent canon IDs, 1,981 isolated canons (1,055 CIC, 926 CCEO), five primary size-2 mutual-reference cycles (Tarjan SCCs), and top hubs CIC c. 1336 (expiatory penalties, 19 incoming links) and CCEO cc. 149, 1283 (5 each). The scan isolated <strong>8 unpatched post-2015 drifts</strong> pointing to superseded marriage-trial numbers&mdash;led by CCEO c. 1380 &rarr; can. 1359, nn. 2 et 3, the sole literal broken structural target in universal canon law (post-2015 CCEO c. 1359 has paragraphs &sect;&sect;1&ndash;5 and zero numbered items nn.). Separately, <strong>39 unique canons</strong> across 19 checkpoints (<code>WL-01..WL-19</code>) still display pre-amendment Latin on live <code>vatican.va</code> pages, including a lag missing since May 1998: CCEO c. 598 &sect;2 (promulgated by 1998 <em>Ad Tuendam Fidem</em>) is completely absent from the official Latin Eastern Code HTML.
    </li>
    <li>
      <strong class="item-head">Two-Way Backwards Tax Rule &amp; Measuring Synodal Governance.</strong> Counting every institutional requirement for binding consent (<em>consensus</em>) and consultation (<em>consilium</em>) across all 3,298 canons quantifies Eastern synodality directly: the CCEO embeds <strong>2.933&times; higher binding <em>consensus</em> density</strong> overall (132/1,546 vs. 51/1,752 canons) and <strong>4.75&times; higher density</strong> in temporal goods (12/48 vs. 3/57). On diocesan/eparchial taxes, the two codes flip validity in <em>both</em> directions: CIC c. 1263 requires mandatory consultation (non-binding advice) of both finance and presbyteral councils, whereas CCEO c. 1012 &sect;1 requires binding finance-council consent alone&mdash;so the same procedural record is valid in one rite and invalid in the other. A parallel search also uncovered a last-minute wedding deadlock (<em>casus perplexus</em>): CCEO cc. 795 &sect;2, 797 &sect;1 mention only &ldquo;congregations,&rdquo; leaving perpetual vows in eparchial-right monasteries or orders without explicit urgent dispensing authority.
    </li>
    <li>
      <strong class="item-head">Hidden Paperwork Traps &amp; 100-Year Liturgical Calendar.</strong> Audits of Consecrated Life (47 canons), Book VII/CCEO procedural deadlines (710 canons), and the final unscanned books (594 canons across Sacraments, Teaching Office, and Temporal Goods) confirmed 14/14 core trial-deadline parity and <strong>0/159</strong> Teaching Office invalidating clauses in either code, while uncovering four practical traps: (a) 2023 <em>Expedit ut iura</em> extended dismissal appeals to 30 days in CIC c. 700 and perpetually professed CCEO c. 501 &sect;2, yet temporarily professed CCEO c. 552 &sect;3 omitted that cross-reference and defaulted to 15 days (exact split: days 16&ndash;30); (b) CIC c. 1634 &sect;2 pauses the 1-month appeal clock when a tribunal withholds the sentence copy, whereas CCEO c. 1315 omits any pause (day-31 forfeiture); (c) church property prescription splits across an exact 20-year band (years 30&ndash;49: 30 yr in Latin CIC c. 1270 vs. 50 yr for an Eastern eparchy in CCEO c. 1019), 2022 <em>Competentias</em> Art. 9 restricted Mass-obligation reductions to a Supreme Moderator in CIC c. 1308 &sect;&sect;1, 4 vs. any Major Superior in CCEO c. 1052 &sect;&sect;1, 5, and university <em>mandatum</em> rules flip orthogonally between CIC c. 812 and CCEO c. 644; and (d) over all 36,524 days of 2025&ndash;2124, our pure Lean Easter <em>computus</em> finds <strong>5,849 days (16.01%)</strong> splitting Mass or abstinence obligations across five bishops&rsquo; conferences (Universal CIC, USCCB, Canada, England &amp; Wales, Germany), with zero Good Friday / March 25 collisions across 2017&ndash;2156.
    </li>
  </ol>

  <h2><span class="sec-num">4.</span>30 Verbatim Latin Fixes &amp; Preserving Eastern Pluralism</h2>
  <p>
    A recurring temptation in automated legal auditing is treating every divergence between two codes as a defect. In Catholic canon law, drafting bugs are not theology: Vatican II&rsquo;s <em>Orientalium Ecclesiarum</em> safeguards the authentic discipline of the Eastern Churches. Our formalization therefore enforces a machine-checked boundary between accidental drafting drift (broken paragraph targets, inverted CSAM jurisdiction, a 15-day temporary-vow appeal omission, or a 7-year lay-moderator loophole) and deliberate Eastern traditions.
  </p>
  <p>
    Our consolidated JCD Amendment Proposal Dossier compiles exactly <strong>30 minimal verbatim Latin drafts</strong> (<code>AP-1.1</code>&ndash;<code>AP-7.2</code>, <em>Textus Vigens &rarr; Textus Emendatus</em>, 148/148 verified live Lean refs) across seven tiers: 8 post-2015 pointer drifts (#1&ndash;#8), 5 <em>Vocare Peccatores</em> gaps (#9&ndash;#13), 4 dual-code fixes (#14&ndash;#17), 4 safeguarding/discretion repairs (#18&ndash;#21), 4 non-penal governance/dispensation repairs (#22&ndash;#25), 3 consecrated-life/processual repairs (#26&ndash;#28), and 2 final sacraments/temporal-goods repairs (#29&ndash;#30: 2022 CIC c. 1308 &sect;&sect;1, 4 and explicit <em>valide</em> in CCEO c. 721 &sect;1). In <code>DossierCertificateBridge.lean</code>, an ordered <strong>30/30 proof-carrying ledger</strong> maps every proposal to its Lean repair theorem and verified <code>Q1&ndash;Q22</code> Z3 query pair, certifying simultaneously: (i) <strong>zero overlap</strong> with all <strong>12 preserved Eastern traditions</strong> (zero <em>latae sententiae</em> penalties CCEO c. 1408, infant Communion c. 710, Patriarchal Tribunal autonomy c. 1063, double-maximum alienation c. 1036 &sect;3, married-clergy family protection c. 1410, and strict penal legality without a Latin c. 1399 general clause) and <code>SAC-04</code> Eastern sacramental customs (presbyteral Chrismation c. 694, priest-blessed Anointing oil c. 741), and (ii) <strong>zero regression</strong> on universal safety floors, including the inviolable sacramental seal (CIC c. 983 &sect;1 / CCEO c. 733 &sect;1), danger-of-death absolution, and divine-law indefeasibility.
  </p>

  <h2><span class="sec-num">5.</span>Independent Verification &amp; Resources</h2>
  <p>
    Every count, witness, citation-graph edge, and proof in this note reproduces offline on any machine with Lean 4 (<code>elan</code>) and Z3 5.3.0. The master harness re-runs all 14 Python/Z3/graph scripts with SHA-256 verification, builds all 61 Lean files with zero warnings, executes all 44 live Lean &rarr; Z3 checks and all 11 CLI subcommands, and audits all 38,407 compiled constants via <code>Lean.collectAxioms</code>:
  </p>

<pre class="cmd-block">git clone https://github.com/bcmccarty/canon-law-lean.git &amp;&amp; cd canon-law-lean
./scripts/reproduce_all.sh --clean             # 14/14 scripts, build, 44/44 SMT, 11/11 CLI
lake build                                     # Compile 59 library modules (61 jobs, 0 warn)
lake exe canon-smt                             # Lean -&gt; SMT-LIB2 (44/44 PASS, 22/22 models)
lake exe canon-cli audit                       # Compiled-kernel self-audit (6/6 checks)
lake exe canon-cli calendar 2030-12-09 usccb   # DDW Prot. n. 51/25 transfer check</pre>

  <ul class="plain-list">
    <li><strong>Interactive Web Explorer:</strong> <a href="https://bcmccarty.github.io/canon-law-lean/">https://bcmccarty.github.io/canon-law-lean/</a> (3,298-canon citation graph, calculators &amp; What-If toggles)</li>
    <li><strong>Full 31-Page Technical Paper:</strong> <a href="https://bcmccarty.github.io/canon-law-lean/downloads/paper.pdf">https://bcmccarty.github.io/canon-law-lean/downloads/paper.pdf</a> &middot; <a href="https://bcmccarty.github.io/canon-law-lean/downloads/paper.html">Standalone HTML</a></li>
    <li><strong>30-Proposal Verbatim Latin Dossier &amp; Review Brief:</strong> <a href="https://bcmccarty.github.io/canon-law-lean/downloads/AMENDMENT_PROPOSALS.md">AMENDMENT_PROPOSALS.md</a> &middot; <a href="https://bcmccarty.github.io/canon-law-lean/downloads/REVIEW_BRIEF.md">REVIEW_BRIEF.md</a></li>
    <li><strong>Source Code, Z3 Scripts &amp; arXiv Bundle:</strong> <a href="https://github.com/bcmccarty/canon-law-lean">https://github.com/bcmccarty/canon-law-lean</a></li>
  </ul>

  <p class="disclaimer">
    <strong>Scope &amp; Non-Substitution Note.</strong> This project is an academic formal specification and automated statutory audit of selected universal and particular norms of Catholic canon law. It is not ecclesiastical tribunal jurisprudence, pastoral governance, or canonical legal counsel, and cannot substitute for the authentic interpretation of the Legislator or the Dicastery for Legislative Texts (CIC c. 16 &sect;1), the moral certitude of a competent tribunal (c. 1608), or the pastoral prudence of an Ordinary or qualified canonist.
  </p>

</main>
</body>
</html>
"""


def find_chrome() -> str:
    for cand in CHROME_CANDIDATES:
        if os.path.isabs(cand):
            if os.path.isfile(cand) and os.access(cand, os.X_OK):
                return cand
        else:
            from shutil import which
            found = which(cand)
            if found:
                return found
    raise FileNotFoundError("Google Chrome / Chromium binary not found for PDF printing.")


def audit_html(html: str) -> None:
    if "netlify.app" in html.lower():
        raise ValueError("Forbidden netlify.app URL found in remark HTML!")
    prose = re.sub(r"<(style|script|pre|code)\b[^>]*>.*?</\1>", "", html, flags=re.S)
    prose_text = re.sub(r"<[^>]+>", " ", prose)
    jargon = re.findall(r"\b(?:phase|rung|sprint|batch|wave|dent)\b", prose_text, re.I)
    if jargon:
        raise ValueError(f"Internal jargon found in remark HTML: {jargon}")


def compile_pdf(html_path: str, pdf_path: str) -> int:
    chrome = find_chrome()
    cmd = [
        chrome,
        "--headless=new",
        "--disable-gpu",
        "--no-sandbox",
        "--no-pdf-header-footer",
        f"--print-to-pdf={pdf_path}",
        f"file://{html_path}",
    ]
    res = subprocess.run(cmd, capture_output=True, text=True)
    if res.returncode != 0 or not os.path.isfile(pdf_path):
        raise RuntimeError(f"Chrome PDF print failed (rc={res.returncode}): {res.stderr}")
    pdf_bytes = open(pdf_path, "rb").read()
    if not pdf_bytes.startswith(b"%PDF-1.4"):
        raise RuntimeError(f"Unexpected PDF header: {pdf_bytes[:16]!r}")
    pages = len(re.findall(rb"/Type\s*/Page\b", pdf_bytes))
    return pages


def main() -> int:
    parser = argparse.ArgumentParser(description="Render 4-page docs/remark.html and docs/remark.pdf")
    parser.add_argument("--pdf", action="store_true", help="Also compile docs/remark.pdf via headless Chrome")
    args = parser.parse_args()

    audit_html(HTML_DOCUMENT)
    os.makedirs(os.path.dirname(OUT_HTML), exist_ok=True)
    with open(OUT_HTML, "w", encoding="utf-8", newline="\n") as f:
        f.write(HTML_DOCUMENT)
    html_size = os.path.getsize(OUT_HTML)
    print(f"Rendered {os.path.relpath(OUT_HTML, REPO_ROOT)} ({html_size:,} bytes)")

    if args.pdf:
        pages = compile_pdf(OUT_HTML, OUT_PDF)
        pdf_size = os.path.getsize(OUT_PDF)
        print(f"Compiled {os.path.relpath(OUT_PDF, REPO_ROOT)} ({pdf_size:,} bytes, {pages} pages)")
        if pages != 4:
            print(f"WARNING: Expected exactly 4 pages, got {pages} pages!", file=sys.stderr)
            return 1
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
