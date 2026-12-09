# Peer-Review Executive Brief: Machine-Checked Formalization & Empirical Audit of Universal Catholic Canon Law

**Audience:** JCD Canonists, Faculties of Canon Law, Ecclesiastical Tribunals, and Computational-Law / Formal-Methods Referees (ICAIL, JURIX, CPP)
**Primary Corpus:** 1983 *Codex Iuris Canonici* (CIC, 1,752 canons) & 1990 *Codex Canonum Ecclesiarum Orientalium* (CCEO, 1,546 canons) — **3,298 universal canons** (through 2025 legislation)
**Verification Stack:** Lean 4 (`v4.35.0`, pure standard library, zero external dependencies) + Z3 (`5.3.0`, bit-for-bit deterministic certificate synthesis)

---

## 1. Executive Overview & Verified Metrics

This project provides the first kernel-checked, full-corpus formalization and automated statutory audit spanning **all seven Books of the 1983 Latin Code (CIC)** and **all thirty Titles of the 1990 Eastern Code (CCEO)**, incorporating major post-promulgation papal reforms (*Ad Tuendam Fidem* 1998, *Omnium in Mentem* 2009, *Mitis Iudex Dominus Iesus* & *Mitis et Misericors Iesus* 2015, *De Concordia inter Codices* 2016, *Communis Vita* 2019, *Pascite Gregem Dei* 2021, *Competentias quasdam decernere* & *Recognitum Librum VI* 2022, *Vocare Peccatores* & *Expedit ut iura* 2023, and the Jan. 23, 2025 DDW Note `Prot. n. 51/25`), the complete **1984–2025 Authentic Interpretations corpus** (30 papal-approved *AAS* *dubia* + 13 official normative clarifications), ***Dignitas Connubii* & Roman Rota jurisprudence**, and **five Episcopal Conference particular-law regimes**.

| Verification Dimension | Certified Metric | Authoritative Artifact |
| :--- | :--- | :--- |
| **Lean 4 Library Scale** | **41 files** (40 submodules + root `CanonLaw.lean`), **51,271 lines**, pure stdlib | `CanonLaw.lean` |
| **Machine-Checked Proofs** | **1,822 declared theorems** (1,811 public, 11 private); **43 cross-book case studies** (`§1–§43`) | `CanonLaw/Examples.lean` |
| **Exhaustive Axiom Audit** | **30,992 compiled constants** (**10,881 `thmInfo`**); strictly `[Quot.sound, Classical.choice, propext]` | `Lean.collectAxioms` (`BAD_AXIOM_COUNT = 0`) |
| **Soundness Hygiene** | **0** `sorry`, **0** `admit`, **0** custom axioms, **0** `native_decide`/`unsafe`/`partial`, **0** warnings | `lake clean && lake build` (43 jobs, exit `0`) |
| **Dual-Code Canon Coverage** | **3,298 / 3,298 canons** constructively partitioned with zero gaps and zero overlaps | `Catalog.lean` (1,752 CIC), `EasternCatalog.lean` (1,546 CCEO) |
| **CIC 1983 Honest Breakdown** | **1,534** directly modeled (1,420 logic + 114 boundary) / **218** pastoral or delegated (`138` sections) | `CanonLaw.Catalog.exact_coverage_counts` |
| **CCEO 1990 Honest Breakdown** | **487** directly formalized/audited (419 dual-code + 68 empirical) / **541** parallel-to-CIC / **518** *ius particulare* (`31` Titles, `114` sections) | `CanonLaw.EasternCatalog.cceo_exact_coverage_counts` |
| **Reproducible SMT / Corpus Pipelines** | **9 / 9** deterministic Python + Z3 `5.3.0` scripts (verified identical SHA-256 across reruns) | `./scripts/reproduce_all.sh` |

---

## 2. Top Empirically Confirmed Statutory Findings

Every statutory finding below was discovered or verified directly against the official Vatican Latin *Editio Typica* HTML corpus (`tools/corpus_data/`) and promulgated *Acta Apostolicae Sedis* / *motu proprio* texts, synthesized as concrete Z3 `5.3.0` witnesses, and replayed inside the Lean 4 kernel without unverified assumptions.

### A. Eight Unpatched 2015 Cross-Reference Drifts & the Sole Broken Structural Item Pointer (`CanonLaw.FullCorpusAudit`)
Scanning all **3,298** official Latin canons extracted **1,514** expanded cross-reference edges (`737` CIC, `777` CCEO; `881` unique point citations). While **zero** unpatched external drifts occur into 2021 *Pascite Gregem Dei* or 2023 *Vocare Peccatores*, exactly **8 promulgated canons** retain stale pointers into the renumbered 2015 matrimonial-nullity chapters:
- **5 in CIC Book VII** (post-*Mitis Iudex*): `c. 1425 §1, 1° b)` (`cann. 1686 et 1688` → `1688, 1690`), `c. 1639 §1` (`c. 1683` → `c. 1680 §4`), `c. 1693 §2` (`c. 1682 §2` → `c. 1680 §2`), `c. 1694` (`c. 1673` → `c. 1672`), and `c. 1700 §1` (`c. 1681` → `c. 1678 §4`).
- **3 in CCEO Titles XXIV–XXVI** (post-*Mitis et Misericors Iesus*): `c. 1084 §1, 2°` (`cann. 1372–1374` → `1374–1376`), `c. 1320 §1` (`c. 1369` → `c. 1366 §4`), and **`CCEO c. 1380` (`can. 1359, nn. 2 et 3` → `can. 1358`)** — the **sole syntactically broken structural item pointer across both Codes**, as promulgated 2015 `CCEO c. 1359` contains five unnumbered-item paragraphs (`§§1–5`) with zero `nn.` items.
- Strictly separated as non-legislative publishing maintenance: **38 canons** across **18 checkpoints** (`10` CIC, `28` CCEO) where live `vatican.va` HTML files still display pre-2015 (*Mitis et Misericors*, 21 canons) or pre-2022 (*Competentias quasdam decernere*, 17 canons) wording.

### B. Post-2023 *Vocare Peccatores* Penal & Safeguarding Gaps (`CanonLaw.VocarePeccatoresAudit`, `CanonLaw.AmendmentAuditor`)
Differential Z3 + Lean 4 verification comparing 2023 *Vocare Peccatores* (23 amended CCEO canons) against 2021 *Pascite Gregem Dei* (CIC Book VI) isolated four substantive legislative anomalies:
1. **Vulnerable-Adult CSAM Cognitive Threshold Gap (`CCEO c. 1453 §5 n. 3°` vs. `CIC c. 1398 §1 n. 3°`):** Whereas 2021 `CIC c. 1398 §1 n. 3°` broadened protection to adults who habitually have an *imperfect* use of reason (`habitualiter usum imperfectum rationis habent`, matching 2021 *SST* Art. 6 §1), *Vocare Peccatores* Art. 16 reverted to total incapacity (`personarum quae habitualiter usum rationis carent`) and omitted the catch-all `vel cui ius parem tutelam agnoscit` in n. 3°. Because CCEO deliberately enforces strict penal legality (no `CIC c. 1399` general clause), this leaves a literal statutory gap.
2. **Shared Lay/Religious Minor-Abuse Pre-Adulthood Prescription Expiry (`CIC c. 1398 §2` & `CCEO c. 1453 §7`):** Non-clerical religious and lay ecclesiastical office-holders receive only a 7-year prescription running from the delict date (unlike clerics' 20-year clock from victim age 18 under *SST* Art. 8 §2). Lean proves universally that for every victim aged ≤ 10, canonical prosecution expires before legal adulthood in **both** Codes.
3. **Juvenile Exemption & Financial Prescription Splits:** Unamended `CCEO c. 1413` leaves ages 14–15 punishable in CCEO yet wholly exempt under `CIC c. 1323 n. 1°`; three delicts diverge across `[36, 84)` months between `CIC c. 1362 §1 n. 2°` and `CCEO c. 1152 §2` (`c. 1393 §2`, `c. 1383`, and `c. 1395 §2`).
4. **Mid-Trial Prescription Collapse (`CIC c. 1362 §3` & `CCEO c. 1152 §3`):** The fixed 3-year suspension cap upon judicial citation allows active penal trials to collapse mid-proceeding (Z3-minimal duration: 4 years); our kernel-checked active-litigation tolling patch eliminates 100% of active-trial collapses while preserving 3-year abandonment prescription.

### C. Blind 3,298-Canon Modality, `c. 10`/`c. 1495` Invalidity & Numeric/Deadline Asymmetries (`CanonLaw.CorpusModalityAudit`)
A blind full-corpus scan across all **3,298** official Latin canons (with the 2015 *Mitis et Misericors Iesus* overlay) established two quantitative baselines and synthesized **14 verbatim-verified CIC ↔ CCEO asymmetries (`ASYM-01..14`)** paired with **6 converged cross-code equivalences (`conv01..06`)**:
- **Explicit Invalidity (`CIC c. 10` / `CCEO c. 1495`):** **382 / 3,298 (11.58%)** strict explicit-invalidity canons — **183 / 1,752 (10.45%)** in CIC vs. **199 / 1,546 (12.87%)** in CCEO (kernel-proved strictly higher in CCEO by both count and density), while **CIC Book III (Teaching Function) has `0 / 87 (0.00%)`** explicit invalidating clauses.
- **Numeric, Temporal, Age, Quorum & Degree Thresholds:** **638 / 3,298 (19.35%)** threshold canons (`315` CIC + `323` CCEO). Highlighted Z3-synthesized asymmetries include:
  - *Administrative silence* (`CIC c. 57` single-stage 3-month auto-rejection vs. `CCEO c. 1518` 60-day + mandatory second written petition + 30-day clock);
  - *Hierarchical recourse & postulation time mode* (`CIC cc. 1734, 1737, 182` **useful** days + revocable postulation vs. `CCEO cc. 999, 1001, 963` **continuous** days + unconditionally irrevocable postulation);
  - *Baptismal sponsor modality* (`CIC c. 874` `oportet` liceity under `c. 10` vs. `CCEO c. 685` `valide fungatur` under `c. 1495`, explicitly invalidating a spouse `aut coniux` or unconfirmed sponsor);
  - *Vacant-see administrator election* (`CIC c. 421` absolute majority of present vs. `CCEO c. 221` `ad validitatem` absolute majority of *all* college members + `c. 227 §2` celibacy);
  - *Presbyteral ordination & monastic novitiate* (`CIC c. 1031` age 25 + 6-month diaconate interval vs. `CCEO c. 759` age 24 + no universal interval; `CIC c. 648` 12–24 month novitiate strictly disjoint from `CCEO c. 457` 36-month direct-perpetual monastic novitiate).

### D. Five-Jurisdiction Particular Law Matrix & 2012 DBK *Kirchenaustritt* Paradox (`CanonLaw.ParticularLawMatrix`)
Encoding **Universal CIC**, **USCCB**, **CCCB (Canada)**, **CBCEW (England & Wales)**, and **DBK (Germany)** in Z3 `5.3.0` and Lean 4 produced **10** concrete cross-border obligation divergences and **5** exhaustive `UNSAT` universal-floor invariants:
- **Cross-Border Divergences:** Weekday Holy Days range from `10` (Universal) and `6` (USCCB; CBCEW post-2017 Epiphany/Ascension restoration; DBK nationwide + up to `10` regional *Länder* feasts) down to strictly **`2`** in CCCB Canada (Jan. 1 & Dec. 25); Friday meat abstinence is mandatory year-round in Universal CIC and CBCEW (2011 restoration), Lent-only in USCCB, and substitutable under CCCB Decree No. 8 and DBK *Partikularnorm Nr. 16*.
- **2012 DBK *Kirchenaustritt* General Decree × 2009 *Omnium in Mentem*:** Inside DBK territory (Sept. 20, 2012 decree, Congregation for Bishops *recognitio* Aug. 28, 2012), civil withdrawal bars ordinary reception of Penance/Eucharist/Confirmation/Anointing, sponsorship, ecclesiastical offices, and unrepentant funerals (`c. 1184 §1 n. 1°`), **yet** post-2009 *Omnium in Mentem* the same individual remains universally bound by `CIC c. 1117` canonical marriage form, is **not** automatically excommunicated under `c. 1364 §1` without internal delictual intent (`c. 751`), retains danger-of-death absolution/Viaticum (`cc. 976, 921`), and exits territorial decree restrictions upon relocation (`c. 12 §3`).
- **Inviolable Universal Floors (Z3 `UNSAT` → Lean):** No Episcopal Conference may suppress Sunday or Christmas, waive Ash Wednesday/Good Friday fasting, obligate an occasionally transferred feast contrary to Jan. 23, 2025 DDW `Prot. n. 51/25`, invalidate a marriage above the universal `16M / 14F` validity floor (`c. 1083 §1`) via `c. 1083 §2` liceity decrees (`18M / 18F` in CCCB/CBCEW), or restrict danger-of-death sacraments.

---

## 3. Methodological Safeguards for Canonists & Legal Scholars

1. **Non-Reductive Open-Texture Jurisprudence:** Indeterminate canonical predicates (*grave fear*, *psychic incapacity*, *just and reasonable cause*, *moral certitude*) are modeled in Kleene three-valued logic ($K_3$, `CanonLaw.OpenTexture`) and bridged to *Dignitas Connubii* and Roman Rota jurisprudence (`CanonLaw.DignitasAndRota`: Pius XII 1942 *certitudo moralis*, John Paul II 1987–1988 *incapacitas* vs. *difficultas*, `c. 1101 §2` *actus positivus voluntatis*) so prudential judgment is explicitly surfaced rather than collapsed into mechanical booleans.
2. **Defeasible Meta-Interpretation:** All **20** interpretive rule bases (`CanonLaw.RefinedDefeasibleCorpus`) execute inside a permutation-invariant defeasible meta-interpreter (`CanonLaw.DefeasibleLogic`) enforcing the canonical hierarchy (`divineNatural > divinePositive > authenticInterpretation > universalCode > particularLaw`).
3. **Zero Over-Harmonization of Authentic Eastern Traditions:** Consistent with *Orientalium Ecclesiarum*, **12** intentional Eastern canonical institutions — including the abolition of *latae sententiae* penalties (`CCEO c. 1408`), infant Eucharist (`c. 710`), Patriarchal Ordinary Tribunal third-instance autonomy (`c. 1063`), Patriarchal double-`maxSum` alienation (`c. 1036 §3`), married-clergy family protection (`c. 1410`), and strict penal legality without `c. 1399` — are formally quarantined in a Non-Amendment Ledger proved disjoint (`0` overlap) from all **17** legislative proposals (`CanonLaw.AmendmentDossier`).

---

## 4. Reviewer Artifacts & Single-Command Reproduction

| Artifact | Purpose & Access |
| :--- | :--- |
| **Full Academic Paper** | [`docs/paper.pdf`](../docs/paper.pdf) (typeset PDF) · [`docs/paper.html`](../docs/paper.html) (HTML) · [`paper/main.tex`](../paper/main.tex) (LaTeX source) |
| **JCD Amendment Dossier** | [`dossier/AMENDMENT_PROPOSALS.md`](AMENDMENT_PROPOSALS.md) · [`dossier/amendment_proposals.json`](amendment_proposals.json) (17 formal `Textus Vigens → Textus Emendatus` drafts, 38 `vatican.va` web-lag checkpoints, 12 protected Eastern traditions) |
| **Interactive Explorer & Calculators** | [https://canon-law-lean-explorer.netlify.app](https://canon-law-lean-explorer.netlify.app) (live Lean `#eval` calculators, *Dignitas Connubii* / Rota $K_3$ dossier, 5-jurisdiction Particular Law & *Kirchenaustritt* evaluator, 3,298-canon modality/citation tables) |
| **Full Reproduction Pipeline** | Run `./scripts/reproduce_all.sh` from repository root to execute `lake clean && lake build`, exhaustive `Lean.collectAxioms` across all 41 files / 30,992 constants, and all 9 deterministic Python/Z3 `5.3.0` scripts with SHA-256 checks. |
