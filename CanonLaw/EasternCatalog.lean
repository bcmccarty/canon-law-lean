import CanonLaw.Basic

/-!
# Complete 1,546-Canon Eastern Code Coverage Registry (`CanonLaw.EasternCatalog`)

Machine-checked zero-gap, non-overlapping partition of the entire **1990 Code of
Canons of the Eastern Churches** (*Codex Canonum Ecclesiarum Orientalium*, CCEO,
**Preliminary Canons + Titles I–XXX, Canons 1–1546**, incorporating the 2015
*Mitis et Misericors Iesus* reform of cc. 1357–1377, the 2016 *De Concordia inter
Codices* harmonization, and the 2023 *Vocare Peccatores* penal reform of c. 1152
and 22 canons of Title XXVII).

Together with `CanonLaw.Catalog` (1,752 canons of the 1983 Latin *Codex Iuris
Canonici*, CIC), this completes a machine-checked **3,298-canon dual-code
universal canon law registry** (`1,752 + 1,546 = 3,298`).

## Primary-Source Verification
Every single Title, Chapter, and Article canon range (`1..1546`) is extracted
directly from the official Vatican Latin *Editio Typica* texts cached in
`tools/corpus_data/cceo_part{1,2,3}_la.html` (including documenting the Vatican
HTML table-of-contents typo that wrote `410–571` for Title XII even though
promulgated Canon 572 stands at the close of Title XII, Chapter IV).

## Honest Four-Way Coverage Taxonomy (`EasternCoverageKind`)
- `formalizedDualCode mod` — substantive CCEO-specific decision logic, comparative
  divergence rules, or SMT-verified theorems formalized in `mod`.
- `formalizedEmpiricalAudit mod` — empirical Latin-corpus cross-reference,
  statutory-anchor, or edition-currency audit verified in `mod` (including the 3
  confirmed unpatched 2015 *Mitis et Misericors Iesus* pointer drifts in
  CCEO cc. 1084 §1 n. 2°, 1320 §1, and 1380).
- `parallelToCICOnly` — canons whose core substantive rules parallel Latin CIC
  subsystems already formalized in our CIC modules, without separate Eastern-only
  evaluators yet.
- `pastoralOrParticularLaw` — pastoral exhortations, theological norms, or canons
  delegated to the particular law (*ius particulare*) of each Eastern Church
  *sui iuris*, Patriarchal Synods, or monastic typika.

## Machine-Checked Completeness Theorems
All completeness, contiguity, uniqueness, per-Title span, and dual-code total
theorems are proved constructively via `isContiguousPartition` with ZERO `sorry`,
ZERO `admit`, ZERO custom axioms, and ZERO `native_decide`:
- `cceo_catalog_starts_at_one` and `cceo_catalog_ends_at_1546`
- `cceo_catalog_contiguous_and_wellFormed`
- `all_1546_cceo_canons_covered`
- `cceo_lookup_unique` & `cceo_index_unique`
- `lookupCCEOCanon_spec` & `lookupCCEOCanon_none_of_out_of_range`
- `totalCCEOCanons_eq_1546` & `totalDualCodeCanons_eq_3298`
- `cceo_title_spans_exact` & `cceo_title_canons_all_covered`
- `every_eastern_module_referenced`
- `cceo_four_way_breakdown_eq_1546` & `cceo_exact_coverage_counts`
-/

namespace CanonLaw.EasternCatalog

open CanonLaw

/-! ## Official 1990 CCEO Titles (Preliminary Canons + Titles I–XXX) -/

/-- Preliminary Canons plus all 30 official Titles of the 1990 Code of Canons of
the Eastern Churches (*Codex Canonum Ecclesiarum Orientalium*, CCEO). -/
inductive CCEOTitle where
  | preliminaryCanons
  | titleI
  | titleII
  | titleIII
  | titleIV
  | titleV
  | titleVI
  | titleVII
  | titleVIII
  | titleIX
  | titleX
  | titleXI
  | titleXII
  | titleXIII
  | titleXIV
  | titleXV
  | titleXVI
  | titleXVII
  | titleXVIII
  | titleXIX
  | titleXX
  | titleXXI
  | titleXXII
  | titleXXIII
  | titleXXIV
  | titleXXV
  | titleXXVI
  | titleXXVII
  | titleXXVIII
  | titleXXIX
  | titleXXX
  deriving DecidableEq, Repr, BEq

namespace CCEOTitle

/-- Complete ordered list of Preliminary Canons + Titles I–XXX (31 entries). -/
def all : List CCEOTitle :=
  [ .preliminaryCanons
  , .titleI, .titleII, .titleIII, .titleIV, .titleV
  , .titleVI, .titleVII, .titleVIII, .titleIX, .titleX
  , .titleXI, .titleXII, .titleXIII, .titleXIV, .titleXV
  , .titleXVI, .titleXVII, .titleXVIII, .titleXIX, .titleXX
  , .titleXXI, .titleXXII, .titleXXIII, .titleXXIV, .titleXXV
  , .titleXXVI, .titleXXVII, .titleXXVIII, .titleXXIX, .titleXXX
  ]

/-- Title number (`0` for Preliminary Canons, `1` through `30` for Titles I–XXX). -/
def number : CCEOTitle → Nat
  | .preliminaryCanons => 0
  | .titleI => 1
  | .titleII => 2
  | .titleIII => 3
  | .titleIV => 4
  | .titleV => 5
  | .titleVI => 6
  | .titleVII => 7
  | .titleVIII => 8
  | .titleIX => 9
  | .titleX => 10
  | .titleXI => 11
  | .titleXII => 12
  | .titleXIII => 13
  | .titleXIV => 14
  | .titleXV => 15
  | .titleXVI => 16
  | .titleXVII => 17
  | .titleXVIII => 18
  | .titleXIX => 19
  | .titleXX => 20
  | .titleXXI => 21
  | .titleXXII => 22
  | .titleXXIII => 23
  | .titleXXIV => 24
  | .titleXXV => 25
  | .titleXXVI => 26
  | .titleXXVII => 27
  | .titleXXVIII => 28
  | .titleXXIX => 29
  | .titleXXX => 30

/-- Official promulgated Latin title of each CCEO Title (from Vatican *Editio Typica*). -/
def latinTitle : CCEOTitle → String
  | .preliminaryCanons => "Canones Praeliminares"
  | .titleI => "De Christifidelibus Eorumque Omnium Iuribus et Obligationibus"
  | .titleII => "De Ecclesiis Sui Iuris et de Ritibus"
  | .titleIII => "De Suprema Ecclesiae Auctoritate"
  | .titleIV => "De Ecclesiis Patriarchalibus"
  | .titleV => "De Ecclesiis Archiepiscopalibus Maioribus"
  | .titleVI => "De Ecclesiis Metropolitanis Ceterisque Ecclesiis Sui Iuris"
  | .titleVII => "De Eparchiis et de Episcopis"
  | .titleVIII => "De Exarchiis et de Exarchis"
  | .titleIX => "De Conventibus Hierarcharum Plurium Ecclesiarum Sui Iuris"
  | .titleX => "De Clericis"
  | .titleXI => "De Laicis"
  | .titleXII => "De Monachis Ceterisque Religiosis et de Sodalibus Aliorum Institutorum Vitae Consecratae"
  | .titleXIII => "De Christifidelium Consociationibus"
  | .titleXIV => "De Evangelizatione Gentium"
  | .titleXV => "De Magisterio Ecclesiastico"
  | .titleXVI => "De Cultu Divino et Praesertim de Sacramentis"
  | .titleXVII => "De Baptizatis Acatholicis ad Plenam Communionem cum Ecclesia Catholica Convenientibus"
  | .titleXVIII => "De Oecumenismo seu de Christianorum Unitate Fovenda"
  | .titleXIX => "De Personis et de Actibus Iuridicis"
  | .titleXX => "De Officiis"
  | .titleXXI => "De Potestate Regiminis"
  | .titleXXII => "De Recursibus Adversus Decreta Administrativa"
  | .titleXXIII => "De Bonis Ecclesiae Temporalibus"
  | .titleXXIV => "De Iudiciis in Genere"
  | .titleXXV => "De Iudicio Contentioso"
  | .titleXXVI => "De Quibusdam Processibus Specialibus"
  | .titleXXVII => "De Sanctionibus Poenalibus in Ecclesia"
  | .titleXXVIII => "De Procedura in Poenis Irrogandis"
  | .titleXXIX => "De Lege, de Consuetudine et de Actibus Administrativis"
  | .titleXXX => "De Praescriptione et de Temporis Supputatione"

/-- Official English title of each CCEO Title. -/
def englishTitle : CCEOTitle → String
  | .preliminaryCanons => "Preliminary Canons"
  | .titleI => "Title I: The Christian Faithful and All Their Rights and Obligations"
  | .titleII => "Title II: Churches Sui Iuris and Rites"
  | .titleIII => "Title III: The Supreme Authority of the Church"
  | .titleIV => "Title IV: Patriarchal Churches"
  | .titleV => "Title V: Major Archiepiscopal Churches"
  | .titleVI => "Title VI: Metropolitan Churches and Other Churches Sui Iuris"
  | .titleVII => "Title VII: Eparchies and Bishops"
  | .titleVIII => "Title VIII: Exarchies and Exarchs"
  | .titleIX => "Title IX: Assemblies of Hierarchs of Several Churches Sui Iuris"
  | .titleX => "Title X: Clerics"
  | .titleXI => "Title XI: Lay Persons"
  | .titleXII => "Title XII: Monks and Other Religious and Members of Other Institutes of Consecrated Life"
  | .titleXIII => "Title XIII: Associations of the Christian Faithful"
  | .titleXIV => "Title XIV: Evangelization of Nations"
  | .titleXV => "Title XV: Ecclesiastical Magisterium"
  | .titleXVI => "Title XVI: Divine Worship and Especially the Sacraments"
  | .titleXVII => "Title XVII: Baptized Non-Catholics Coming into Full Communion with the Catholic Church"
  | .titleXVIII => "Title XVIII: Ecumenism or Fostering the Unity of Christians"
  | .titleXIX => "Title XIX: Persons and Juridic Acts"
  | .titleXX => "Title XX: Offices"
  | .titleXXI => "Title XXI: The Power of Governance"
  | .titleXXII => "Title XXII: Recourse Against Administrative Decrees"
  | .titleXXIII => "Title XXIII: The Temporal Goods of the Church"
  | .titleXXIV => "Title XXIV: Trials in General"
  | .titleXXV => "Title XXV: The Contentious Trial"
  | .titleXXVI => "Title XXVI: Certain Special Processes"
  | .titleXXVII => "Title XXVII: Penal Sanctions in the Church"
  | .titleXXVIII => "Title XXVIII: The Procedure in Imposing Penalties"
  | .titleXXIX => "Title XXIX: Law, Custom, and Administrative Acts"
  | .titleXXX => "Title XXX: Prescription and the Computation of Time"

/-- Official promulgated opening canon number of each CCEO Title. -/
def startCanon : CCEOTitle → Nat
  | .preliminaryCanons => 1
  | .titleI => 7
  | .titleII => 27
  | .titleIII => 42
  | .titleIV => 55
  | .titleV => 151
  | .titleVI => 155
  | .titleVII => 177
  | .titleVIII => 311
  | .titleIX => 322
  | .titleX => 323
  | .titleXI => 399
  | .titleXII => 410
  | .titleXIII => 573
  | .titleXIV => 584
  | .titleXV => 595
  | .titleXVI => 667
  | .titleXVII => 896
  | .titleXVIII => 902
  | .titleXIX => 909
  | .titleXX => 936
  | .titleXXI => 979
  | .titleXXII => 996
  | .titleXXIII => 1007
  | .titleXXIV => 1055
  | .titleXXV => 1185
  | .titleXXVI => 1357
  | .titleXXVII => 1401
  | .titleXXVIII => 1468
  | .titleXXIX => 1488
  | .titleXXX => 1540

/-- Official promulgated closing canon number of each CCEO Title. -/
def endCanon : CCEOTitle → Nat
  | .preliminaryCanons => 6
  | .titleI => 26
  | .titleII => 41
  | .titleIII => 54
  | .titleIV => 150
  | .titleV => 154
  | .titleVI => 176
  | .titleVII => 310
  | .titleVIII => 321
  | .titleIX => 322
  | .titleX => 398
  | .titleXI => 409
  | .titleXII => 572
  | .titleXIII => 583
  | .titleXIV => 594
  | .titleXV => 666
  | .titleXVI => 895
  | .titleXVII => 901
  | .titleXVIII => 908
  | .titleXIX => 935
  | .titleXX => 978
  | .titleXXI => 995
  | .titleXXII => 1006
  | .titleXXIII => 1054
  | .titleXXIV => 1184
  | .titleXXV => 1356
  | .titleXXVI => 1400
  | .titleXXVII => 1467
  | .titleXXVIII => 1487
  | .titleXXIX => 1539
  | .titleXXX => 1546

/-- Official number of canons in each CCEO Title (inclusive). -/
def officialCanonCount (t : CCEOTitle) : Nat :=
  t.endCanon - t.startCanon + 1

theorem all_length_eq_31 : CCEOTitle.all.length = 31 := rfl

theorem officialCanonCount_sum_eq_1546 :
    (CCEOTitle.all.map CCEOTitle.officialCanonCount).sum = 1546 := rfl

end CCEOTitle

/-! ## Coverage Classification & Section Structure -/

/-- Honest four-way formalization coverage classification for CCEO sections. -/
inductive EasternCoverageKind where
  /-- Substantive CCEO-specific decision rules, comparative divergences, or
  SMT-replayed theorems formally verified in `mod`. -/
  | formalizedDualCode (mod : String)
  /-- Empirical Latin-corpus cross-reference audit, edition-currency check, or
  verbatim statutory anchor formalized in `mod`. -/
  | formalizedEmpiricalAudit (mod : String)
  /-- Substantive norms structurally parallel to Latin 1983 CIC counterparts
  already formalized in our CIC modules, without dedicated CCEO evaluators yet. -/
  | parallelToCICOnly
  /-- Pastoral exhortations, theological descriptions, or norms delegated to the
  particular law (*ius particulare*) of Eastern Churches *sui iuris*. -/
  | pastoralOrParticularLaw
  deriving DecidableEq, Repr, BEq

namespace EasternCoverageKind

def isFormalizedDualCode : EasternCoverageKind → Bool
  | .formalizedDualCode _ => true
  | _ => false

def isFormalizedEmpiricalAudit : EasternCoverageKind → Bool
  | .formalizedEmpiricalAudit _ => true
  | _ => false

/-- Returns `true` iff the section is directly formalized or empirically audited
in a CCEO-covering Lean module (`formalizedDualCode` or `formalizedEmpiricalAudit`). -/
def isDirectlyFormalized : EasternCoverageKind → Bool
  | .formalizedDualCode _ => true
  | .formalizedEmpiricalAudit _ => true
  | .parallelToCICOnly => false
  | .pastoralOrParticularLaw => false

def isParallelToCICOnly : EasternCoverageKind → Bool
  | .parallelToCICOnly => true
  | _ => false

def isPastoralOrParticularLaw : EasternCoverageKind → Bool
  | .pastoralOrParticularLaw => true
  | _ => false

def referencesModule (k : EasternCoverageKind) (m : String) : Bool :=
  match k with
  | .formalizedDualCode mod => decide (mod = m)
  | .formalizedEmpiricalAudit mod => decide (mod = m)
  | .parallelToCICOnly => false
  | .pastoralOrParticularLaw => false

end EasternCoverageKind

/-- Canonical list of the 8 CCEO-covering Lean 4 modules in `CanonLaw`. -/
def easternCoveringModules : List String :=
  [ "CrossCodeHunter"
  , "EasternCodeDivergences"
  , "VocarePeccatoresAudit"
  , "MultiBookBlindHunter"
  , "FullCorpusAudit"
  , "EasternCodeCore"
  , "BlindDiscoveryV2"
  , "LatinAnchors"
  ]

/-- A single official Title, Chapter, or Article entry in the 1,546-canon CCEO catalog. -/
structure CCEOSection where
  title : CCEOTitle
  startCanon : Nat
  endCanon : Nat
  heading : String
  coverage : EasternCoverageKind
  note : String
  deriving DecidableEq, Repr, BEq

namespace CCEOSection

/-- Number of canons spanned by `s` (inclusive). -/
def canonCount (s : CCEOSection) : Nat :=
  s.endCanon - s.startCanon + 1

/-- Decidable check whether canon number `c` falls within `[s.startCanon, s.endCanon]`. -/
def contains (s : CCEOSection) (c : Nat) : Bool :=
  decide (s.startCanon ≤ c ∧ c ≤ s.endCanon)

/-- Structural validity: non-empty range lying strictly inside its declared `CCEOTitle`. -/
def isWellFormed (s : CCEOSection) : Bool :=
  decide (s.startCanon ≤ s.endCanon ∧
          s.title.startCanon ≤ s.startCanon ∧
          s.endCanon ≤ s.title.endCanon)

def isFormalizedDualCode (s : CCEOSection) : Bool := s.coverage.isFormalizedDualCode
def isFormalizedEmpiricalAudit (s : CCEOSection) : Bool := s.coverage.isFormalizedEmpiricalAudit
def isDirectlyFormalized (s : CCEOSection) : Bool := s.coverage.isDirectlyFormalized
def isParallelToCICOnly (s : CCEOSection) : Bool := s.coverage.isParallelToCICOnly
def isPastoralOrParticularLaw (s : CCEOSection) : Bool := s.coverage.isPastoralOrParticularLaw
def referencesModule (s : CCEOSection) (m : String) : Bool := s.coverage.referencesModule m

end CCEOSection

/-! ## Official 1990 CCEO 1,546-Canon Partition (`cceoCatalog`) -/

/-- Complete, contiguous, non-overlapping partition of the 1990 Code of Canons of
the Eastern Churches from Canon 1 through Canon 1546 across Preliminary Canons
and all 30 Titles. -/
def cceoCatalog : List CCEOSection :=
  [ -- ==========================================================================
    -- CANONES PRAELIMINARES (Cann. 1–6)
    -- ==========================================================================
    { title := .preliminaryCanons, startCanon := 1, endCanon := 6
      heading := "Canones Praeliminares (Scope of CCEO, Liturgical Laws, Conventions & Abrogation)"
      coverage := .formalizedEmpiricalAudit "LatinAnchors"
      note := "Eastern Catholic scope (c. 1), ancient tradition, liturgical laws, and 1990–2025 legislative timeline anchored verbatim in LatinAnchors & FullCorpusAudit." }

    -- ==========================================================================
    -- TITULUS I: DE CHRISTIFIDELIBUS (Cann. 7–26)
    -- ==========================================================================
  , { title := .titleI, startCanon := 7, endCanon := 26
      heading := "Title I: The Christian Faithful and All Their Rights and Obligations"
      coverage := .pastoralOrParticularLaw
      note := "Baptismal constitution of the faithful (c. 7) and general ecclesial rights/obligations parallel to CIC cc. 204–223." }

    -- ==========================================================================
    -- TITULUS II: DE ECCLESIIS SUI IURIS ET DE RITIBUS (Cann. 27–41)
    -- ==========================================================================
  , { title := .titleII, startCanon := 27, endCanon := 28
      heading := "Title II, Introductory Canons: Churches Sui Iuris & Five Eastern Ritual Traditions"
      coverage := .pastoralOrParticularLaw
      note := "Definition of a Church sui iuris (c. 27) and the Alexandrian, Antiochene, Armenian, Chaldean, and Constantinopolitan traditions (c. 28)." }
  , { title := .titleII, startCanon := 29, endCanon := 38
      heading := "Title II, Ch. I: Ascription to a Church Sui Iuris & Rite Transfer (2016 De Concordia)"
      coverage := .formalizedDualCode "BlindDiscoveryV2"
      note := "Infant ascription (c. 29 §1), age-14 choice (c. 30), rite transfer & marriage return right (cc. 32–33), invisible-Eastern trap (BlindDiscoveryV2 & CrossCodeHunter)." }
  , { title := .titleII, startCanon := 39, endCanon := 41
      heading := "Title II, Ch. II: The Preservation of Rites"
      coverage := .pastoralOrParticularLaw
      note := "Preservation of Eastern liturgical, theological, spiritual, and disciplinary heritage (cc. 39–41)." }

    -- ==========================================================================
    -- TITULUS III: DE SUPREMA ECCLESIAE AUCTORITATE (Cann. 42–54)
    -- ==========================================================================
  , { title := .titleIII, startCanon := 42, endCanon := 42
      heading := "Title III, Introductory Canon: Petrine Primacy and Episcopal Collegiality"
      coverage := .parallelToCICOnly
      note := "Constitutional union of the Roman Pontiff and College of Bishops (parallel to CIC c. 330)." }
  , { title := .titleIII, startCanon := 43, endCanon := 48
      heading := "Title III, Ch. I: The Roman Pontiff"
      coverage := .formalizedDualCode "EasternCodeDivergences"
      note := "Supreme, full, immediate, universal ordinary papal power and non-appealability (cc. 43–45; compared against CIC c. 331 in EasternCodeDivergences)." }
  , { title := .titleIII, startCanon := 49, endCanon := 54
      heading := "Title III, Ch. II: The College of Bishops & Ecumenical Council"
      coverage := .parallelToCICOnly
      note := "College of Bishops with its head and Ecumenical Council confirmation (cc. 49–54, parallel to CIC cc. 336–341)." }

    -- ==========================================================================
    -- TITULUS IV: DE ECCLESIIS PATRIARCHALIBUS (Cann. 55–150)
    -- ==========================================================================
  , { title := .titleIV, startCanon := 55, endCanon := 62
      heading := "Title IV, Introductory Canons: Nature & Precedence of Patriarchal Churches"
      coverage := .pastoralOrParticularLaw
      note := "Ancient patriarchal institution recognized by the first Ecumenical Councils and patriarchal precedence (cc. 55–62)." }
  , { title := .titleIV, startCanon := 63, endCanon := 77
      heading := "Title IV, Ch. I: The Election of Patriarchs & Ecclesiastical Communion"
      coverage := .formalizedDualCode "EasternCodeDivergences"
      note := "Canonical election of the Patriarch by the Patriarchal Synod (c. 63) and mandatory request for ecclesiastical communion from the Pope (c. 76)." }
  , { title := .titleIV, startCanon := 78, endCanon := 101
      heading := "Title IV, Ch. II: Rights and Obligations of Patriarchs"
      coverage := .pastoralOrParticularLaw
      note := "Patriarchal executive/vigilance governance over eparchies and faithful governed with particular law (cc. 78–101)." }
  , { title := .titleIV, startCanon := 102, endCanon := 113
      heading := "Title IV, Ch. III: The Synod of Bishops of the Patriarchal Church"
      coverage := .formalizedDualCode "EasternCodeDivergences"
      note := "Exclusive patriarchal legislative, tribunal, and episcopal-election competence (c. 110 §§1–3; contrasted with Latin Episcopal Conferences CIC c. 455)." }
  , { title := .titleIV, startCanon := 114, endCanon := 125
      heading := "Title IV, Ch. IV: The Patriarchal Curia (Permanent Synod & Patriarchal Officers)"
      coverage := .pastoralOrParticularLaw
      note := "Permanent Synod (cc. 115–120), patriarchal finance officer, chancellor, and curial commissions (bridged to c. 1036 in EasternCodeCore)." }
  , { title := .titleIV, startCanon := 126, endCanon := 132
      heading := "Title IV, Ch. V: Vacant or Impeded Patriarchal See"
      coverage := .pastoralOrParticularLaw
      note := "Interim patriarchal administration by senior bishop and prohibition of innovation during vacancy (cc. 126–132)." }
  , { title := .titleIV, startCanon := 133, endCanon := 139
      heading := "Title IV, Ch. VI: Metropolitans of the Patriarchal Church"
      coverage := .pastoralOrParticularLaw
      note := "Provincial metropolitans within patriarchal territory and metropolitan synods (cc. 133–139)." }
  , { title := .titleIV, startCanon := 140, endCanon := 145
      heading := "Title IV, Ch. VII: The Patriarchal Assembly"
      coverage := .pastoralOrParticularLaw
      note := "Consultative assembly of the entire Patriarchal Church convoked at least every five years (cc. 140–145)." }
  , { title := .titleIV, startCanon := 146, endCanon := 150
      heading := "Title IV, Ch. VIII: Territory of the Patriarchal Church & Power Outside Territory"
      coverage := .pastoralOrParticularLaw
      note := "Territorial boundaries of patriarchal jurisdiction and diaspora liturgical/disciplinary rules (cc. 146–150)." }

    -- ==========================================================================
    -- TITULUS V: DE ECCLESIIS ARCHIEPISCOPALIBUS MAIORIBUS (Cann. 151–154)
    -- ==========================================================================
  , { title := .titleV, startCanon := 151, endCanon := 154
      heading := "Title V: Major Archiepiscopal Churches"
      coverage := .pastoralOrParticularLaw
      note := "Major Archbishops equated in law to Patriarchs except for papal confirmation of election (cc. 151–154)." }

    -- ==========================================================================
    -- TITULUS VI: DE ECCLESIIS METROPOLITANIS CETERISQUE ECCLESIIS SUI IURIS (Cann. 155–176)
    -- ==========================================================================
  , { title := .titleVI, startCanon := 155, endCanon := 173
      heading := "Title VI, Ch. I: Metropolitan Churches Sui Iuris"
      coverage := .pastoralOrParticularLaw
      note := "Metropolitan sui iuris appointed by the Roman Pontiff and Council of Hierarchs (cc. 155–173)." }
  , { title := .titleVI, startCanon := 174, endCanon := 176
      heading := "Title VI, Ch. II: Other Churches Sui Iuris"
      coverage := .pastoralOrParticularLaw
      note := "Smaller Churches sui iuris directly dependent on the Apostolic See (cc. 174–176)." }

    -- ==========================================================================
    -- TITULUS VII: DE EPARCHIIS ET DE EPISCOPIS (Cann. 177–310)
    -- ==========================================================================
  , { title := .titleVII, startCanon := 177, endCanon := 234
      heading := "Title VII, Ch. I: Eparchial, Coadjutor & Auxiliary Bishops (Celibacy & Election)"
      coverage := .formalizedDualCode "EasternCodeDivergences"
      note := "Universal episcopal celibacy invariant (c. 180 n. 3°) and patriarchal synodal election of bishops inside territory (c. 181 §§1–2); eparchial governance & vacant see." }
  , { title := .titleVII, startCanon := 235, endCanon := 278
      heading := "Title VII, Ch. II: Organs Assisting the Eparchial Bishop (Assembly, Curia, Councils)"
      coverage := .pastoralOrParticularLaw
      note := "Eparchial assembly, protosyncellus, syncelli, finance council, presbyteral council, and college of eparchial consultors (cc. 235–278)." }
  , { title := .titleVII, startCanon := 279, endCanon := 303
      heading := "Title VII, Ch. III: Parishes, Pastors, and Parochial Vicars"
      coverage := .parallelToCICOnly
      note := "Parochial constitution, presbyteral pastor qualifications, stability, and parochial vicars (cc. 279–303, parallel to CIC cc. 515–552)." }
  , { title := .titleVII, startCanon := 304, endCanon := 310
      heading := "Title VII, Ch. IV: Rectors of Churches"
      coverage := .pastoralOrParticularLaw
      note := "Appointment and liturgical duties of non-parochial church rectors (cc. 304–310)." }

    -- ==========================================================================
    -- TITULUS VIII: DE EXARCHIIS ET DE EXARCHIS (Cann. 311–321)
    -- ==========================================================================
  , { title := .titleVIII, startCanon := 311, endCanon := 321
      heading := "Title VIII: Exarchies and Exarchs"
      coverage := .pastoralOrParticularLaw
      note := "Apostolic, patriarchal, and archiepiscopal exarchies governed under special and particular law (cc. 311–321)." }

    -- ==========================================================================
    -- TITULUS IX: DE CONVENTIBUS HIERARCHARUM PLURIUM ECCLESIARUM SUI IURIS (Can. 322)
    -- ==========================================================================
  , { title := .titleIX, startCanon := 322, endCanon := 322
      heading := "Title IX: Assemblies of Hierarchs of Several Churches Sui Iuris"
      coverage := .pastoralOrParticularLaw
      note := "Inter-ritual assemblies of Catholic hierarchs with statutes approved by the Apostolic See (c. 322)." }

    -- ==========================================================================
    -- TITULUS X: DE CLERICIS (Cann. 323–398)
    -- ==========================================================================
  , { title := .titleX, startCanon := 323, endCanon := 327
      heading := "Title X, Introductory Canons: Sacred Ministers & Minor Orders"
      coverage := .pastoralOrParticularLaw
      note := "Clerical grades (bishops, presbyters, deacons) and Eastern minor ministers governed by particular law (cc. 323–327)." }
  , { title := .titleX, startCanon := 328, endCanon := 356
      heading := "Title X, Ch. I: Formation of Clerics (Seminaries)"
      coverage := .pastoralOrParticularLaw
      note := "Seminary formation governed by the particular formation charter of each Church sui iuris (cc. 328–356)." }
  , { title := .titleX, startCanon := 357, endCanon := 366
      heading := "Title X, Ch. II: Enrollment (Ascription) of Clerics in an Eparchy"
      coverage := .parallelToCICOnly
      note := "Mandatory clerical enrollment barring acephalous clerics and transfer rules (cc. 357–366, parallel to CIC cc. 265–272)." }
  , { title := .titleX, startCanon := 367, endCanon := 393
      heading := "Title X, Ch. III: Rights and Obligations of Clerics (Married Priesthood c. 373)"
      coverage := .formalizedDualCode "EasternCodeDivergences"
      note := "Eastern recognition of married clergy in particular law alongside celibacy esteem (c. 373; contrasted with CIC c. 277 §1 in EasternCodeDivergences)." }
  , { title := .titleX, startCanon := 394, endCanon := 398
      heading := "Title X, Ch. IV: Loss of the Clerical State"
      coverage := .parallelToCICOnly
      note := "Indelibility of valid ordination, loss modes, papal celibacy dispensation, and readmission (cc. 394–398, parallel to CIC cc. 290–293)." }

    -- ==========================================================================
    -- TITULUS XI: DE LAICIS (Cann. 399–409)
    -- ==========================================================================
  , { title := .titleXI, startCanon := 399, endCanon := 409
      heading := "Title XI: Lay Persons"
      coverage := .pastoralOrParticularLaw
      note := "Secular vocation, apostolate, and ecclesial cooperation of the Eastern lay faithful (cc. 399–409)." }

    -- ==========================================================================
    -- TITULUS XII: DE MONACHIS CETERISQUE RELIGIOSIS (Cann. 410–572)
    -- ==========================================================================
  , { title := .titleXII, startCanon := 410, endCanon := 432
      heading := "Title XII, Ch. I, Art. I: General Norms on Monks and Other Religious"
      coverage := .pastoralOrParticularLaw
      note := "Eastern religious life foundations, dependence on hierarchs, and internal autonomy (cc. 410–432)." }
  , { title := .titleXII, startCanon := 433, endCanon := 503
      heading := "Title XII, Ch. I, Art. II: Monasteries (Sui Iuris, Stauropegial, Novitiate & Dismissal)"
      coverage := .pastoralOrParticularLaw
      note := "Distinctively Eastern monastic law (monasteries sui iuris, stauropegial monasteries, monastic profession, typika, cc. 433–503)." }
  , { title := .titleXII, startCanon := 504, endCanon := 553
      heading := "Title XII, Ch. I, Art. III: Orders and Congregations"
      coverage := .pastoralOrParticularLaw
      note := "Governance, novitiate, profession, exclaustration, and dismissal in Eastern orders and congregations (cc. 504–553)." }
  , { title := .titleXII, startCanon := 554, endCanon := 562
      heading := "Title XII, Ch. II: Societies of Common Life in the Manner of Religious"
      coverage := .pastoralOrParticularLaw
      note := "Distinctively Eastern societies bound by sacred bonds other than religious vows (cc. 554–562)." }
  , { title := .titleXII, startCanon := 563, endCanon := 569
      heading := "Title XII, Ch. III: Secular Institutes"
      coverage := .pastoralOrParticularLaw
      note := "Eastern secular institutes governed by statutes and particular law (cc. 563–569)." }
  , { title := .titleXII, startCanon := 570, endCanon := 572
      heading := "Title XII, Ch. IV: Other Forms of Consecrated Life & Societies of Apostolic Life"
      coverage := .pastoralOrParticularLaw
      note := "Ascetics, consecrated virgins/widows (c. 570), new forms (c. 571), and Societies of Apostolic Life (c. 572 — note Vatican HTML TOC omits c. 572 via typo '410-571')." }

    -- ==========================================================================
    -- TITULUS XIII: DE CHRISTIFIDELIUM CONSOCIATIONIBUS (Cann. 573–583)
    -- ==========================================================================
  , { title := .titleXIII, startCanon := 573, endCanon := 583
      heading := "Title XIII: Associations of the Christian Faithful"
      coverage := .parallelToCICOnly
      note := "Public and private associations of the faithful (cc. 573–583, parallel to CIC cc. 298–329)." }

    -- ==========================================================================
    -- TITULUS XIV: DE EVANGELIZATIONE GENTIUM (Cann. 584–594)
    -- ==========================================================================
  , { title := .titleXIV, startCanon := 584, endCanon := 594
      heading := "Title XIV: Evangelization of Nations"
      coverage := .pastoralOrParticularLaw
      note := "Missionary mandate, non-coercion in faith (c. 586), and catechumenate governed by particular law (cc. 584–594)." }

    -- ==========================================================================
    -- TITULUS XV: DE MAGISTERIO ECCLESIASTICO (Cann. 595–666)
    -- ==========================================================================
  , { title := .titleXV, startCanon := 595, endCanon := 606
      heading := "Title XV, Ch. I: The Teaching Function of the Church in General"
      coverage := .parallelToCICOnly
      note := "Infallibility and magisterial assent tiers (cc. 597–600, parallel to CIC cc. 749–754)." }
  , { title := .titleXV, startCanon := 607, endCanon := 626
      heading := "Title XV, Ch. II: The Ministry of the Word of God (Preaching & Catechesis)"
      coverage := .parallelToCICOnly
      note := "Preaching faculties, homily reservation (c. 614 §4), and catechetical instruction (cc. 607–626, parallel to CIC cc. 756–780)." }
  , { title := .titleXV, startCanon := 627, endCanon := 650
      heading := "Title XV, Ch. III: Catholic Education (Schools & Universities)"
      coverage := .parallelToCICOnly
      note := "Parental duty, Catholic schools, and universities/theological mandatum (cc. 627–650, parallel to CIC cc. 793–821)." }
  , { title := .titleXV, startCanon := 651, endCanon := 666
      heading := "Title XV, Ch. IV: Social Communications and Books in Particular"
      coverage := .parallelToCICOnly
      note := "Approvals for Scripture, liturgical books, catechisms, and ecclesiastical censors (cc. 651–666, parallel to CIC cc. 822–832)." }

    -- ==========================================================================
    -- TITULUS XVI: DE CULTU DIVINO ET PRAESERTIM DE SACRAMENTIS (Cann. 667–895)
    -- ==========================================================================
  , { title := .titleXVI, startCanon := 667, endCanon := 674
      heading := "Title XVI, Introductory Canons: General Norms on Sacraments & Communicatio in Sacris"
      coverage := .parallelToCICOnly
      note := "Sacramental deposit, non-repeatability of Baptism/Chrismation/Orders (c. 672), and communicatio in sacris (c. 671, parallel to CIC cc. 840–848)." }
  , { title := .titleXVI, startCanon := 675, endCanon := 691
      heading := "Title XVI, Ch. I: Baptism"
      coverage := .parallelToCICOnly
      note := "Water, Trinitarian formula, emergency Baptism (c. 677 §2), and sponsors (cc. 684–685, parallel to CIC cc. 849–878)." }
  , { title := .titleXVI, startCanon := 692, endCanon := 697
      heading := "Title XVI, Ch. II: Chrismation with Holy Myron"
      coverage := .formalizedDualCode "EasternCodeDivergences"
      note := "Presbyter as ordinary minister of Chrismation jointly with infant Baptism, valid even for Latin faithful (cc. 694–696; EasternCodeDivergences & EasternCodeCore)." }
  , { title := .titleXVI, startCanon := 698, endCanon := 717
      heading := "Title XVI, Ch. III: The Divine Eucharist (Infant Communion c. 710)"
      coverage := .formalizedDualCode "EasternCodeCore"
      note := "Unified Eastern initiation with Infant Holy Communion (c. 710 vs. CIC c. 913 §1 age-of-reason requirement; Z3-verified in EasternCodeCore)." }
  , { title := .titleXVI, startCanon := 718, endCanon := 736
      heading := "Title XVI, Ch. IV: The Sacrament of Penance (Absolution Reservations c. 728)"
      coverage := .formalizedDualCode "VocarePeccatoresAudit"
      note := "Penance faculties, danger of death (c. 725), accomplice bar (c. 730), and Apostolic-See / Patriarchal sin reservations (c. 728, audited in VocarePeccatoresAudit)." }
  , { title := .titleXVI, startCanon := 737, endCanon := 742
      heading := "Title XVI, Ch. V: The Anointing of the Sick"
      coverage := .parallelToCICOnly
      note := "Priest minister, blessed oil, and seriously ill faithful (cc. 737–742, parallel to CIC cc. 998–1007)." }
  , { title := .titleXVI, startCanon := 743, endCanon := 775
      heading := "Title XVI, Ch. VI: Sacred Ordination (Married Presbyterate c. 758 §3)"
      coverage := .formalizedDualCode "EasternCodeDivergences"
      note := "Bishop minister, baptized male subject (c. 754), and particular-law admissibility of married candidates to diaconate & presbyterate (c. 758 §3)." }
  , { title := .titleXVI, startCanon := 776, endCanon := 782
      heading := "Title XVI, Ch. VII, Introductory Canons: Nature & Sacramentality of Marriage"
      coverage := .parallelToCICOnly
      note := "Matrimonial covenant and sacramentality between the baptized (cc. 776–782, parallel to CIC cc. 1055–1062)." }
  , { title := .titleXVI, startCanon := 783, endCanon := 789
      heading := "Title XVI, Ch. VII, Art. I: Pastoral Care & Marriage Prerequisites"
      coverage := .pastoralOrParticularLaw
      note := "Premarital pastoral instruction and pre-nuptial investigation governed by particular law (cc. 783–789)." }
  , { title := .titleXVI, startCanon := 790, endCanon := 799
      heading := "Title XVI, Ch. VII, Art. II: Diriment Impediments in General (Patriarchal Dispensation c. 795)"
      coverage := .formalizedDualCode "EasternCodeCore"
      note := "Patriarchal dispensation scope (c. 795 §§1–2: congregational perpetual vow & crime vs. CIC c. 1078 §2 Apostolic-See reservation; Z3-verified in EasternCodeCore & MultiBookBlindHunter)." }
  , { title := .titleXVI, startCanon := 800, endCanon := 812
      heading := "Title XVI, Ch. VII, Art. III: Specific Diriment Impediments (Abduction, Collateral Affinity & Spiritual Relationship)"
      coverage := .formalizedDualCode "CrossCodeHunter"
      note := "Three live CIC↔CCEO marriage divergences: gender-neutral abduction (c. 806), 2nd-degree collateral affinity (c. 809 §1), and spiritual relationship (c. 811 §1)." }
  , { title := .titleXVI, startCanon := 813, endCanon := 816
      heading := "Title XVI, Ch. VII, Art. IV: Mixed Marriages"
      coverage := .parallelToCICOnly
      note := "Permission and guarantees for mixed marriages (cc. 813–816, parallel to CIC cc. 1124–1129)." }
  , { title := .titleXVI, startCanon := 817, endCanon := 827
      heading := "Title XVI, Ch. VII, Art. V: Matrimonial Consent (Conditioned Marriage Invalidation c. 826)"
      coverage := .formalizedDualCode "CrossCodeHunter"
      note := "Live CIC↔CCEO divergence: CCEO c. 826 invalidates ALL conditioned marriages (past, present, or future), contrasting with CIC c. 1102 §2." }
  , { title := .titleXVI, startCanon := 828, endCanon := 842
      heading := "Title XVI, Ch. VII, Art. VI: Form of Celebration of Marriage (Ritus Sacer c. 828)"
      coverage := .formalizedDualCode "CrossCodeHunter"
      note := "Mandatory priestly sacred blessing (ritus sacer) for validity (c. 828 §§1–2), faculties (c. 829), extraordinary form (c. 832), mixed form (c. 834; CrossCodeHunter, EasternCodeCore & BlindDiscoveryV2)." }
  , { title := .titleXVI, startCanon := 843, endCanon := 852
      heading := "Title XVI, Ch. VII, Art. VII: Convalidation & Sanatio in Radice (cc. 848–852)"
      coverage := .formalizedDualCode "MultiBookBlindHunter"
      note := "Simple convalidation (cc. 843–847) and radical sanation competence & natural-law boundaries (cc. 848–852; Z3-audited in MultiBookBlindHunter)." }
  , { title := .titleXVI, startCanon := 853, endCanon := 866
      heading := "Title XVI, Ch. VII, Art. VIII: Dissolution of the Bond & Separation of Spouses"
      coverage := .parallelToCICOnly
      note := "Ratum et consummatum indissolubility (c. 853), non-consummation, Pauline privilege, and separation (cc. 853–866, parallel to CIC cc. 1141–1155)." }
  , { title := .titleXVI, startCanon := 867, endCanon := 895
      heading := "Title XVI, Ch. VIII: Sacramentals, Sacred Places & Times, Veneration of Saints, Vows & Oaths"
      coverage := .parallelToCICOnly
      note := "Sacramentals, churches, cemeteries, feast/penance days, funerals, vows, and oaths (cc. 867–895, parallel to CIC cc. 1166–1253)." }

    -- ==========================================================================
    -- TITULUS XVII: DE BAPTIZATIS ACATHOLICIS AD PLENAM COMMUNIONEM (Cann. 896–901)
    -- ==========================================================================
  , { title := .titleXVII, startCanon := 896, endCanon := 901
      heading := "Title XVII: Baptized Non-Catholics Coming into Full Communion with the Catholic Church"
      coverage := .pastoralOrParticularLaw
      note := "Reception procedures for Eastern Orthodox and other baptized Christians entering full Catholic communion (cc. 896–901)." }

    -- ==========================================================================
    -- TITULUS XVIII: DE OECUMENISMO (Cann. 902–908)
    -- ==========================================================================
  , { title := .titleXVIII, startCanon := 902, endCanon := 908
      heading := "Title XVIII: Ecumenism or Fostering the Unity of Christians"
      coverage := .pastoralOrParticularLaw
      note := "Ecumenical dialogue, commissions, and pastoral promotion of Christian unity (cc. 902–908)." }

    -- ==========================================================================
    -- TITULUS XIX: DE PERSONIS ET DE ACTIBUS IURIDICIS (Cann. 909–935)
    -- ==========================================================================
  , { title := .titleXIX, startCanon := 909, endCanon := 930
      heading := "Title XIX, Ch. I: Physical and Juridic Persons (Age, Domicile, Consanguinity & Collegial Acts)"
      coverage := .parallelToCICOnly
      note := "Majority/infancy (c. 909), domicile (cc. 911–917), Roman consanguinity/affinity (cc. 918–919), juridic persons & voting (cc. 920–930, parallel to CIC cc. 96–123)." }
  , { title := .titleXIX, startCanon := 931, endCanon := 935
      heading := "Title XIX, Ch. II: Juridic Acts"
      coverage := .parallelToCICOnly
      note := "Capacity, essentials, force, fear/fraud, error, and collegiate counsel/consent (cc. 931–935, parallel to CIC cc. 124–128)." }

    -- ==========================================================================
    -- TITULUS XX: DE OFFICIIS (Cann. 936–978)
    -- ==========================================================================
  , { title := .titleXX, startCanon := 936, endCanon := 937
      heading := "Title XX, Introductory Canons: Ecclesiastical Office"
      coverage := .parallelToCICOnly
      note := "Definition and establishment of ecclesiastical offices (cc. 936–937, parallel to CIC c. 145)." }
  , { title := .titleXX, startCanon := 938, endCanon := 964
      heading := "Title XX, Ch. I: Canonical Provision of Offices (Elections & Postulation)"
      coverage := .parallelToCICOnly
      note := "Canonical provision, simony nullity (c. 946), elections, and 2/3 postulation (cc. 938–964, parallel to CIC cc. 146–183)." }
  , { title := .titleXX, startCanon := 965, endCanon := 978
      heading := "Title XX, Ch. II: Loss of Office (Resignation, Transfer, Removal & Privation)"
      coverage := .parallelToCICOnly
      note := "Modes of loss, resignation nullity for fear/fraud/error/simony (c. 968), and 3-month lapse (cc. 965–978, parallel to CIC cc. 184–196)." }

    -- ==========================================================================
    -- TITULUS XXI: DE POTESTATE REGIMINIS (Cann. 979–995)
    -- ==========================================================================
  , { title := .titleXXI, startCanon := 979, endCanon := 995
      heading := "Title XXI: The Power of Governance (Delegation, Subdelegation & Ecclesia Supplet)"
      coverage := .parallelToCICOnly
      note := "Ordinary/delegated power, subdelegation, and Ecclesia supplet (c. 994, parallel to CIC cc. 129–144)." }

    -- ==========================================================================
    -- TITULUS XXII: DE RECURSIBUS ADVERSUS DECRETA ADMINISTRATIVA (Cann. 996–1006)
    -- ==========================================================================
  , { title := .titleXXII, startCanon := 996, endCanon := 1006
      heading := "Title XXII: Recourse Against Administrative Decrees"
      coverage := .formalizedDualCode "EasternCodeCore"
      note := "Eastern hierarchical recourse: 10-day remonstratio (c. 999), 15-day recourse (c. 1001), and Patriarchal recourse competence (EasternCodeCore)." }

    -- ==========================================================================
    -- TITULUS XXIII: DE BONIS ECCLESIAE TEMPORALIBUS (Cann. 1007–1054)
    -- ==========================================================================
  , { title := .titleXXIII, startCanon := 1007, endCanon := 1009
      heading := "Title XXIII, Introductory Canons: Ecclesiastical Temporal Goods"
      coverage := .formalizedDualCode "EasternCodeCore"
      note := "Innate right of the Church to temporal goods and juridic-person ownership framework (cc. 1007–1009; EasternCodeCore)." }
  , { title := .titleXXIII, startCanon := 1010, endCanon := 1021
      heading := "Title XXIII, Ch. I: Acquisition of Temporal Goods"
      coverage := .parallelToCICOnly
      note := "Offerings, eparchial taxation, collections, and prescription of ecclesiastical goods (cc. 1010–1021, parallel to CIC cc. 1259–1272)." }
  , { title := .titleXXIII, startCanon := 1022, endCanon := 1033
      heading := "Title XXIII, Ch. II: Administration of Ecclesiastical Goods"
      coverage := .parallelToCICOnly
      note := "Eparchial vigilance, clergy funds, finance council, and extraordinary administration (cc. 1022–1033, parallel to CIC cc. 1273–1289)." }
  , { title := .titleXXIII, startCanon := 1034, endCanon := 1042
      heading := "Title XXIII, Ch. III: Contracts & Especially Alienation (Patriarchal 2× MaxSum Tier c. 1036)"
      coverage := .formalizedDualCode "EasternCodeCore"
      note := "Patriarch + Permanent Synod autonomous alienation approval up to DOUBLE maxSum before Holy See consent (c. 1036 §§1–4 vs. CIC c. 1292 §2; Z3-verified in EasternCodeCore)." }
  , { title := .titleXXIII, startCanon := 1043, endCanon := 1054
      heading := "Title XXIII, Ch. IV: Pious Wills and Pious Foundations"
      coverage := .parallelToCICOnly
      note := "Execution of donor's will and reduction/commutation of pious obligations (cc. 1043–1054, parallel to CIC cc. 1299–1310)." }

    -- ==========================================================================
    -- TITULUS XXIV: DE IUDICIIS IN GENERE (Cann. 1055–1184)
    -- ==========================================================================
  , { title := .titleXXIV, startCanon := 1055, endCanon := 1057
      heading := "Title XXIV, Introductory Canons: Object of Trials & Causes of Saints"
      coverage := .pastoralOrParticularLaw
      note := "Object of judicial trials and special papal law for beatification/canonization causes (cc. 1055–1057)." }
  , { title := .titleXXIV, startCanon := 1058, endCanon := 1085
      heading := "Title XXIV, Ch. I: Competent Forum & Patriarchal Ordinary Tribunal (cc. 1059, 1063, 1084)"
      coverage := .formalizedDualCode "EasternCodeCore"
      note := "Prima Sedes (c. 1058), direct papal appeal (c. 1059), Patriarchal Ordinary Tribunal 2nd/3rd instance (c. 1063 vs. CIC c. 1444 Rota), plus unpatched c. 1084 §1 n. 2° drift audited in FullCorpusAudit." }
  , { title := .titleXXIV, startCanon := 1086, endCanon := 1102
      heading := "Title XXIV, Ch. II: Officers of Tribunals (Judicial Vicar, Promoter & Defender)"
      coverage := .formalizedEmpiricalAudit "FullCorpusAudit"
      note := "Tribunal officers, judicial vicar, promoter of justice, and defender of the bond cross-reference-audited in FullCorpusAudit (parallel to CIC cc. 1420–1437)." }
  , { title := .titleXXIV, startCanon := 1103, endCanon := 1116
      heading := "Title XXIV, Ch. III: Obligations of Judges and Tribunal Officers (Recusal & Multi-Instance Bar)"
      coverage := .parallelToCICOnly
      note := "Multi-instance judge bar (c. 1105) and kinship/conflict recusal (c. 1106, parallel to CIC cc. 1446–1457)." }
  , { title := .titleXXIV, startCanon := 1117, endCanon := 1123
      heading := "Title XXIV, Ch. IV: Order of Adjudication"
      coverage := .pastoralOrParticularLaw
      note := "Docket ordering and handling of prejudicial or incidental exceptions (cc. 1117–1123)." }
  , { title := .titleXXIV, startCanon := 1124, endCanon := 1128
      heading := "Title XXIV, Ch. V: Time Limits, Delays, and Place of Trial"
      coverage := .pastoralOrParticularLaw
      note := "Fatalia legis, judicial time extensions, and tribunal venue (cc. 1124–1128)." }
  , { title := .titleXXIV, startCanon := 1129, endCanon := 1133
      heading := "Title XXIV, Ch. VI: Persons Admitted to Court & Custody of Acts"
      coverage := .pastoralOrParticularLaw
      note := "Courtroom discipline and authentication/preservation of judicial acts (cc. 1129–1133)." }
  , { title := .titleXXIV, startCanon := 1134, endCanon := 1138
      heading := "Title XXIV, Ch. VII: Petitioner and Respondent"
      coverage := .pastoralOrParticularLaw
      note := "Judicial standing of baptized/unbaptized parties and guardians for minors (cc. 1134–1138)." }
  , { title := .titleXXIV, startCanon := 1139, endCanon := 1148
      heading := "Title XXIV, Ch. VIII: Procurators for Litigation and Advocates"
      coverage := .pastoralOrParticularLaw
      note := "Appointment, qualifications, and discipline of canonical procurators and advocates (cc. 1139–1148)." }
  , { title := .titleXXIV, startCanon := 1149, endCanon := 1163
      heading := "Title XXIV, Ch. IX: Actions and Exceptions (2023 Vocare Peccatores Criminal Prescription c. 1152)"
      coverage := .formalizedDualCode "VocarePeccatoresAudit"
      note := "2023 Vocare Peccatores Art. 23 criminal prescription matrix (c. 1152 §§2–4: 3/5/7/20-year windows & age-18 clock; Z3-audited vs. CIC c. 1362 in VocarePeccatoresAudit)." }
  , { title := .titleXXIV, startCanon := 1164, endCanon := 1184
      heading := "Title XXIV, Ch. X: Methods of Avoiding Trials (Settlement & Arbitration)"
      coverage := .pastoralOrParticularLaw
      note := "Reconciliation, transaction/compromise, and arbitration procedures (cc. 1164–1184)." }

    -- ==========================================================================
    -- TITULUS XXV: DE IUDICIO CONTENTIOSO (Cann. 1185–1356)
    -- ==========================================================================
  , { title := .titleXXV, startCanon := 1185, endCanon := 1189
      heading := "Title XXV, Ch. I, Art. I: Introductory Libellus of Litigation"
      coverage := .parallelToCICOnly
      note := "Nemo iudex sine actore and libellus admission/rejection (cc. 1185–1189, parallel to CIC cc. 1501–1506)." }
  , { title := .titleXXV, startCanon := 1190, endCanon := 1194
      heading := "Title XXV, Ch. I, Art. II: Citation & Notification of Judicial Acts"
      coverage := .pastoralOrParticularLaw
      note := "Service of citation and procedural effects of lawful summons (cc. 1190–1194)." }
  , { title := .titleXXV, startCanon := 1195, endCanon := 1198
      heading := "Title XXV, Ch. I, Art. III: Joinder of the Issue (Litis Contestatio)"
      coverage := .pastoralOrParticularLaw
      note := "Determination of the formula of the doubt and joinder effects (cc. 1195–1198)." }
  , { title := .titleXXV, startCanon := 1199, endCanon := 1206
      heading := "Title XXV, Ch. I, Art. IV: Suspension, Abatement & Renunciation of Trial"
      coverage := .pastoralOrParticularLaw
      note := "Procedural interruption, six-month abatement, and renunciation (cc. 1199–1206)." }
  , { title := .titleXXV, startCanon := 1207, endCanon := 1266
      heading := "Title XXV, Ch. I, Art. V: Proofs (Witnesses, Confessional Seal Incapacity & Experts)"
      coverage := .parallelToCICOnly
      note := "Burden of proof (c. 1207), absolute priest confession witness bar (c. 1231 §2 n. 2°), single witness (c. 1254), and experts (cc. 1255–1262, parallel to CIC cc. 1526–1586)." }
  , { title := .titleXXV, startCanon := 1267, endCanon := 1280
      heading := "Title XXV, Ch. I, Art. VI: Incidental Cases"
      coverage := .pastoralOrParticularLaw
      note := "Incidental questions, absent parties, and third-party intervention (cc. 1267–1280)." }
  , { title := .titleXXV, startCanon := 1281, endCanon := 1289
      heading := "Title XXV, Ch. I, Art. VII: Publication of Acts, Conclusion & Discussion"
      coverage := .parallelToCICOnly
      note := "Mandatory publication of acts under pain of nullity (c. 1281 §1, parallel to CIC cc. 1598–1606)." }
  , { title := .titleXXV, startCanon := 1290, endCanon := 1301
      heading := "Title XXV, Ch. I, Art. VIII: Pronouncements of the Judge (Moral Certitude)"
      coverage := .parallelToCICOnly
      note := "Moral certitude ex actis et probatis (c. 1291, parallel to CIC cc. 1607–1618)." }
  , { title := .titleXXV, startCanon := 1302, endCanon := 1321
      heading := "Title XXV, Ch. I, Art. IX: Challenge of Sentence (Nullity & Appeal — c. 1320 §1 Drift)"
      coverage := .formalizedEmpiricalAudit "FullCorpusAudit"
      note := "Complaint of nullity & appeal (parallel to CIC cc. 1619–1640); contains confirmed unpatched 2015 Mitis et Misericors pointer drift CCEO c. 1320 §1 → c. 1369 (now c. 1366 §4) verified in FullCorpusAudit." }
  , { title := .titleXXV, startCanon := 1322, endCanon := 1333
      heading := "Title XXV, Ch. I, Art. X: Res Iudicata, Restitutio in Integrum & Third-Party Opposition"
      coverage := .parallelToCICOnly
      note := "Status-of-persons never res iudicata (c. 1324) and restitutio in integrum (cc. 1326–1329, parallel to CIC cc. 1641–1648)." }
  , { title := .titleXXV, startCanon := 1334, endCanon := 1336
      heading := "Title XXV, Ch. I, Art. XI: Gratuitous Legal Assistance & Judicial Expenses"
      coverage := .pastoralOrParticularLaw
      note := "Fee waivers for the indigent and allocation of court expenses (cc. 1334–1336)." }
  , { title := .titleXXV, startCanon := 1337, endCanon := 1342
      heading := "Title XXV, Ch. I, Art. XII: Execution of the Sentence"
      coverage := .pastoralOrParticularLaw
      note := "Executory decree and administrative enforcement of definitive judgments (cc. 1337–1342)." }
  , { title := .titleXXV, startCanon := 1343, endCanon := 1356
      heading := "Title XXV, Ch. II: The Summary Contentious Trial"
      coverage := .parallelToCICOnly
      note := "Accelerated oral/summary trial excluded for marriage nullity cases (cc. 1343–1356, parallel to CIC cc. 1656–1670)." }

    -- ==========================================================================
    -- TITULUS XXVI: DE QUIBUSDAM PROCESSIBUS SPECIALIBUS (Cann. 1357–1400)
    -- ==========================================================================
  , { title := .titleXXVI, startCanon := 1357, endCanon := 1377
      heading := "Title XXVI, Ch. I, Art. I: Marriage Nullity Processes (2015 Mitis et Misericors Iesus)"
      coverage := .formalizedDualCode "EasternCodeCore"
      note := "2015 Mitis et Misericors Iesus reform: single executable sentence (c. 1365), Eparchial Bishop processus brevior (cc. 1369–1373), and competent forums (EasternCodeCore)." }
  , { title := .titleXXVI, startCanon := 1378, endCanon := 1382
      heading := "Title XXVI, Ch. I, Art. II: Cases of Separation of Spouses (c. 1380 Broken-Item Drift)"
      coverage := .formalizedEmpiricalAudit "FullCorpusAudit"
      note := "Separation procedure; contains confirmed unpatched broken-item drift CCEO c. 1380 → c. 1359 nn. 2–3 (now c. 1358; 2015 c. 1359 has zero nn. items) verified in FullCorpusAudit." }
  , { title := .titleXXVI, startCanon := 1383, endCanon := 1383
      heading := "Title XXVI, Ch. I, Art. III: Process in the Presumed Death of a Spouse"
      coverage := .parallelToCICOnly
      note := "Eparchial Bishop's declaration of presumed death upon moral certitude (c. 1383, parallel to CIC c. 1707)." }
  , { title := .titleXXVI, startCanon := 1384, endCanon := 1384
      heading := "Title XXVI, Ch. I, Art. IV: Non-Consummated & Favor-of-Faith Dissolution Procedure"
      coverage := .parallelToCICOnly
      note := "Special Apostolic See procedure for ratum non consummatum and favor-of-faith dissolution (c. 1384, parallel to CIC cc. 1697–1706)." }
  , { title := .titleXXVI, startCanon := 1385, endCanon := 1387
      heading := "Title XXVI, Ch. II: Cases for Declaring the Nullity of Sacred Ordination"
      coverage := .parallelToCICOnly
      note := "Standing and procedure for declarations of nullity of sacred ordination (cc. 1385–1387, parallel to CIC cc. 1708–1712)." }
  , { title := .titleXXVI, startCanon := 1388, endCanon := 1400
      heading := "Title XXVI, Ch. III: Procedure in the Removal or Transfer of Pastors"
      coverage := .parallelToCICOnly
      note := "Two-pastor consultation, 15-day invitation, acts inspection, and transfer safeguards (cc. 1388–1400, parallel to CIC cc. 1740–1752)." }

    -- ==========================================================================
    -- TITULUS XXVII: DE SANCTIONIBUS POENALIBUS IN ECCLESIA (Cann. 1401–1467)
    -- ==========================================================================
  , { title := .titleXXVII, startCanon := 1401, endCanon := 1435
      heading := "Title XXVII, Ch. I: Delicts and Penalties in General (Zero Latae Sententiae & 2023 Vocare Peccatores)"
      coverage := .formalizedDualCode "VocarePeccatoresAudit"
      note := "Zero latae sententiae penalties (c. 1408), age-14 exemption (c. 1413 vs. CIC age 16), major/minor excommunication, and 2023 Vocare Peccatores reforms (VocarePeccatoresAudit & EasternCodeDivergences)." }
  , { title := .titleXXVII, startCanon := 1436, endCanon := 1467
      heading := "Title XXVII, Ch. II: Penalties for Individual Delicts (2023 Vocare Peccatores)"
      coverage := .formalizedDualCode "VocarePeccatoresAudit"
      note := "Complete 2023 Vocare Peccatores catalog of Eastern delicts (cc. 1436–1467) differentially Z3-audited against 2021 CIC Book VI in VocarePeccatoresAudit & EasternCodeDivergences." }

    -- ==========================================================================
    -- TITULUS XXVIII: DE PROCEDURA IN POENIS IRROGANDIS (Cann. 1468–1487)
    -- ==========================================================================
  , { title := .titleXXVIII, startCanon := 1468, endCanon := 1485
      heading := "Title XXVIII, Ch. I: The Penal Trial"
      coverage := .formalizedEmpiricalAudit "FullCorpusAudit"
      note := "Preliminary investigation, penal trial, right of defense, and damage repair cross-reference-audited in FullCorpusAudit (parallel to CIC cc. 1717–1731)." }
  , { title := .titleXXVIII, startCanon := 1486, endCanon := 1487
      heading := "Title XXVIII, Ch. II: Imposition of Penalties by Extrajudicial Decree"
      coverage := .formalizedEmpiricalAudit "FullCorpusAudit"
      note := "Validity requirements for extrajudicial penal decrees and recourse (cc. 1486–1487, cross-reference-audited in FullCorpusAudit; ceiling c. 1402 §3 in VocarePeccatoresAudit)." }

    -- ==========================================================================
    -- TITULUS XXIX: DE LEGE, DE CONSUETUDINE ET DE ACTIBUS ADMINISTRATIVIS (Cann. 1488–1539)
    -- ==========================================================================
  , { title := .titleXXIX, startCanon := 1488, endCanon := 1505
      heading := "Title XXIX, Ch. I: Ecclesiastical Laws (Promulgation, Interpretation & Lacuna Legis)"
      coverage := .parallelToCICOnly
      note := "Promulgation, subjection (c. 1490), invalidating laws (c. 1495), strict interpretation (c. 1500), and lacuna legis (c. 1501, parallel to CIC cc. 7–22)." }
  , { title := .titleXXIX, startCanon := 1506, endCanon := 1509
      heading := "Title XXIX, Ch. II: Custom"
      coverage := .parallelToCICOnly
      note := "Divine-law bar, reprobated custom, 30-year & centenary/immemorial custom (cc. 1506–1509, parallel to CIC cc. 23–28)." }
  , { title := .titleXXIX, startCanon := 1510, endCanon := 1539
      heading := "Title XXIX, Ch. III: Administrative Acts (Decrees, Rescripts, Privileges & Dispensations)"
      coverage := .parallelToCICOnly
      note := "Singular decrees, rescripts, privileges, and dispensations (cc. 1510–1539, parallel to CIC cc. 35–93)." }

    -- ==========================================================================
    -- TITULUS XXX: DE PRAESCRIPTIONE ET DE TEMPORIS SUPPUTATIONE (Cann. 1540–1546)
    -- ==========================================================================
  , { title := .titleXXX, startCanon := 1540, endCanon := 1542
      heading := "Title XXX, Ch. I: Prescription"
      coverage := .parallelToCICOnly
      note := "Good faith and non-prescriptible rights/obligations (cc. 1540–1542, parallel to CIC cc. 197–199)." }
  , { title := .titleXXX, startCanon := 1543, endCanon := 1546
      heading := "Title XXX, Ch. II: Computation of Time"
      coverage := .parallelToCICOnly
      note := "Continuous vs. useful time, canonical units, and dies a quo rules (cc. 1543–1546, parallel to CIC cc. 200–203)." }
  ]

/-! ## Executable Lookup & Summary Helpers -/

/-- Looks up the unique `CCEOSection` governing CCEO canon number `c` (returns `none`
iff `c = 0 ∨ c > 1546`). -/
def lookupCCEOCanon (c : Nat) : Option CCEOSection :=
  cceoCatalog.find? (·.contains c)

/-- Returns `true` iff CCEO canon `c` falls inside a directly formalized or empirically
audited section (`formalizedDualCode` or `formalizedEmpiricalAudit`). -/
def isDirectlyFormalizedCCEOCanon (c : Nat) : Bool :=
  match lookupCCEOCanon c with
  | some s => s.isDirectlyFormalized
  | none => false

/-- All catalog sections belonging to `CCEOTitle` `t`. -/
def sectionsInTitle (t : CCEOTitle) : List CCEOSection :=
  cceoCatalog.filter (fun s => decide (s.title = t))

/-- Total number of canons in `cceoCatalog` belonging to Title `t`. -/
def countCanonsInTitle (t : CCEOTitle) : Nat :=
  ((sectionsInTitle t).map CCEOSection.canonCount).sum

/-- Number of directly formalized/audited canons belonging to Title `t`. -/
def countDirectlyFormalizedInTitle (t : CCEOTitle) : Nat :=
  (((sectionsInTitle t).filter CCEOSection.isDirectlyFormalized).map CCEOSection.canonCount).sum

/-- Total canons across the entire `cceoCatalog`. -/
def totalCCEOCanons : Nat :=
  (cceoCatalog.map CCEOSection.canonCount).sum

/-- Official canon count of the 1983 Latin *Codex Iuris Canonici* (proved in
`CanonLaw.Catalog.totalCatalogCanons_eq_1752`). -/
def cicOfficialCanonTotal : Nat := 1752

/-- Combined dual-code total across the 1983 CIC and 1990 CCEO. -/
def totalDualCodeCanons : Nat :=
  cicOfficialCanonTotal + totalCCEOCanons

/-- Total CCEO canons in `formalizedDualCode` sections. -/
def totalDualCodeFormalizedCanons : Nat :=
  ((cceoCatalog.filter CCEOSection.isFormalizedDualCode).map CCEOSection.canonCount).sum

/-- Total CCEO canons in `formalizedEmpiricalAudit` sections. -/
def totalEmpiricalAuditCanons : Nat :=
  ((cceoCatalog.filter CCEOSection.isFormalizedEmpiricalAudit).map CCEOSection.canonCount).sum

/-- Total CCEO canons directly formalized or empirically audited (`formalizedDualCode` +
`formalizedEmpiricalAudit`). -/
def totalDirectlyFormalizedCCEOCanons : Nat :=
  ((cceoCatalog.filter CCEOSection.isDirectlyFormalized).map CCEOSection.canonCount).sum

/-- Total CCEO canons classified as `parallelToCICOnly`. -/
def totalParallelToCICCanons : Nat :=
  ((cceoCatalog.filter CCEOSection.isParallelToCICOnly).map CCEOSection.canonCount).sum

/-- Total CCEO canons classified as `pastoralOrParticularLaw`. -/
def totalPastoralOrParticularLawCanons : Nat :=
  ((cceoCatalog.filter CCEOSection.isPastoralOrParticularLaw).map CCEOSection.canonCount).sum

/-! ## Constructive Contiguous-Partition Infrastructure -/

/-- Decidable check that `xs` forms a strictly contiguous, well-formed,
title-consistent, non-overlapping partition of the closed integer interval `[lo, hi]`. -/
def isContiguousPartition (lo hi : Nat) : List CCEOSection → Bool
  | [] => decide (lo = hi + 1)
  | s :: rest =>
      decide (s.startCanon = lo) &&
      decide (s.startCanon ≤ s.endCanon) &&
      decide (s.title.startCanon ≤ s.startCanon) &&
      decide (s.endCanon ≤ s.title.endCanon) &&
      isContiguousPartition (s.endCanon + 1) hi rest

/-- In any contiguous partition of `[lo, hi]`, the lower cursor never exceeds `hi + 1`. -/
theorem isContiguousPartition_lo_le_hi_succ {lo hi : Nat} {xs : List CCEOSection}
    (hPart : isContiguousPartition lo hi xs = true) :
    lo ≤ hi + 1 := by
  induction xs generalizing lo with
  | nil =>
    simp only [isContiguousPartition, decide_eq_true_eq] at hPart
    omega
  | cons x rest ih =>
    simp only [isContiguousPartition, Bool.and_eq_true, decide_eq_true_eq] at hPart
    rcases hPart with ⟨⟨⟨⟨hStart, hLe⟩, _⟩, _⟩, hRest⟩
    have hSub := ih hRest
    omega

/-- Every section in a contiguous partition of `[lo, hi]` lies inside `[lo, hi]` and is
well-formed within its declared `CCEOTitle`. -/
theorem isContiguousPartition_mem_bounds {lo hi : Nat} {xs : List CCEOSection}
    (hPart : isContiguousPartition lo hi xs = true) :
    ∀ s ∈ xs,
      lo ≤ s.startCanon ∧
      s.startCanon ≤ s.endCanon ∧
      s.endCanon ≤ hi ∧
      s.isWellFormed = true := by
  induction xs generalizing lo with
  | nil =>
    intro s hMem
    cases hMem
  | cons x rest ih =>
    simp only [isContiguousPartition, Bool.and_eq_true, decide_eq_true_eq] at hPart
    rcases hPart with ⟨⟨⟨⟨hStart, hLe⟩, hTitleLo⟩, hTitleHi⟩, hRest⟩
    have hLoLe := isContiguousPartition_lo_le_hi_succ hRest
    intro s hMem
    rcases List.mem_cons.mp hMem with rfl | hInRest
    · refine ⟨by omega, hLe, by omega, ?_⟩
      simp [CCEOSection.isWellFormed, hLe, hTitleLo, hTitleHi]
    · have ⟨h1, h2, h3, h4⟩ := ih hRest s hInRest
      exact ⟨by omega, h2, h3, h4⟩

/-- **Constructive Interval Coverage**: Any contiguous partition of `[lo, hi]` covers
every natural number `c` with `lo ≤ c ≤ hi` (proved by structural induction on the list,
without enumerating `c`). -/
theorem isContiguousPartition_covers {lo hi : Nat} {xs : List CCEOSection}
    (hPart : isContiguousPartition lo hi xs = true) :
    ∀ c : Nat, lo ≤ c → c ≤ hi → ∃ s ∈ xs, s.startCanon ≤ c ∧ c ≤ s.endCanon := by
  induction xs generalizing lo with
  | nil =>
    simp only [isContiguousPartition, decide_eq_true_eq] at hPart
    intro c hLo hHi
    omega
  | cons x rest ih =>
    simp only [isContiguousPartition, Bool.and_eq_true, decide_eq_true_eq] at hPart
    rcases hPart with ⟨⟨⟨⟨hStart, _⟩, _⟩, _⟩, hRest⟩
    intro c hLo hHi
    by_cases hLe : c ≤ x.endCanon
    · exact ⟨x, List.mem_cons_self, by omega, hLe⟩
    · have ⟨s, hMem, h1, h2⟩ := ih hRest c (by omega) hHi
      exact ⟨s, List.mem_cons_of_mem x hMem, h1, h2⟩

/-- **Constructive Non-Overlap (Membership Uniqueness)**: In any contiguous partition,
no two distinct sections can overlap on the same canon number `c`. -/
theorem isContiguousPartition_unique {lo hi : Nat} {xs : List CCEOSection}
    (hPart : isContiguousPartition lo hi xs = true) :
    ∀ s1 ∈ xs, ∀ s2 ∈ xs, ∀ c : Nat,
      s1.startCanon ≤ c → c ≤ s1.endCanon →
      s2.startCanon ≤ c → c ≤ s2.endCanon →
      s1 = s2 := by
  induction xs generalizing lo with
  | nil =>
    intro s1 hMem
    cases hMem
  | cons x rest ih =>
    simp only [isContiguousPartition, Bool.and_eq_true, decide_eq_true_eq] at hPart
    rcases hPart with ⟨⟨⟨⟨_, _⟩, _⟩, _⟩, hRest⟩
    intro s1 h1 s2 h2 c hs1a hs1b hs2a hs2b
    rcases List.mem_cons.mp h1 with rfl | h1Rest
    · rcases List.mem_cons.mp h2 with rfl | h2Rest
      · rfl
      · have ⟨hGe, _, _, _⟩ := isContiguousPartition_mem_bounds hRest s2 h2Rest
        omega
    · rcases List.mem_cons.mp h2 with rfl | h2Rest
      · have ⟨hGe, _, _, _⟩ := isContiguousPartition_mem_bounds hRest s1 h1Rest
        omega
      · exact ih hRest s1 h1Rest s2 h2Rest c hs1a hs1b hs2a hs2b

/-- **Constructive Non-Overlap (Index Uniqueness)**: In any contiguous partition,
if sections at indices `i` and `j` both contain canon `c`, then `i = j`. -/
theorem isContiguousPartition_index_unique {lo hi : Nat} {xs : List CCEOSection}
    (hPart : isContiguousPartition lo hi xs = true) :
    ∀ (i j : Nat) (hi' : i < xs.length) (hj' : j < xs.length) (c : Nat),
      xs[i].startCanon ≤ c → c ≤ xs[i].endCanon →
      xs[j].startCanon ≤ c → c ≤ xs[j].endCanon →
      i = j := by
  induction xs generalizing lo with
  | nil =>
    intro i _ hi'
    cases hi'
  | cons x rest ih =>
    simp only [isContiguousPartition, Bool.and_eq_true, decide_eq_true_eq] at hPart
    rcases hPart with ⟨⟨⟨⟨_, _⟩, _⟩, _⟩, hRest⟩
    intro i j hi' hj' c hia hib hja hjb
    cases i with
    | zero =>
      cases j with
      | zero => rfl
      | succ j' =>
        have hMem : rest[j']'(Nat.lt_of_succ_lt_succ hj') ∈ rest := List.getElem_mem _
        have ⟨hGe, _, _, _⟩ := isContiguousPartition_mem_bounds hRest _ hMem
        simp only [List.getElem_cons_zero, List.getElem_cons_succ] at hib hja
        omega
    | succ i' =>
      cases j with
      | zero =>
        have hMem : rest[i']'(Nat.lt_of_succ_lt_succ hi') ∈ rest := List.getElem_mem _
        have ⟨hGe, _, _, _⟩ := isContiguousPartition_mem_bounds hRest _ hMem
        simp only [List.getElem_cons_zero, List.getElem_cons_succ] at hia hjb
        omega
      | succ j' =>
        simp only [List.getElem_cons_succ] at hia hib hja hjb
        have hEq := ih hRest i' j' (Nat.lt_of_succ_lt_succ hi') (Nat.lt_of_succ_lt_succ hj')
          c hia hib hja hjb
        exact congrArg Nat.succ hEq

/-- **Adjacent Contiguity**: Every consecutive pair `xs[i]`, `xs[i + 1]` in a contiguous
partition satisfies `xs[i].endCanon + 1 = xs[i + 1].startCanon`. -/
theorem isContiguousPartition_adjacent {lo hi : Nat} {xs : List CCEOSection}
    (hPart : isContiguousPartition lo hi xs = true) :
    ∀ (i : Nat) (h : i + 1 < xs.length),
      xs[i].endCanon + 1 = xs[i + 1].startCanon := by
  induction xs generalizing lo with
  | nil =>
    intro i h
    cases h
  | cons x rest ih =>
    simp only [isContiguousPartition, Bool.and_eq_true, decide_eq_true_eq] at hPart
    rcases hPart with ⟨⟨⟨⟨_, _⟩, _⟩, _⟩, hRest⟩
    intro i h
    cases i with
    | zero =>
      cases rest with
      | nil =>
        simp at h
      | cons y ys =>
        simp only [isContiguousPartition, Bool.and_eq_true, decide_eq_true_eq] at hRest
        simp only [List.getElem_cons_zero, List.getElem_cons_succ]
        exact hRest.1.1.1.1.symm
    | succ i' =>
      simp only [List.getElem_cons_succ]
      exact ih hRest i' (Nat.lt_of_succ_lt_succ h)

/-- **Executable `find?` Completeness**: In any contiguous partition of `[lo, hi]`,
`xs.find? (·.contains c)` returns `some s` for every `lo ≤ c ≤ hi`, and `none`
outside `[lo, hi]`. -/
theorem isContiguousPartition_find?_some {lo hi : Nat} {xs : List CCEOSection}
    (hPart : isContiguousPartition lo hi xs = true) :
    ∀ c : Nat, lo ≤ c → c ≤ hi →
      ∃ s, xs.find? (·.contains c) = some s ∧ s ∈ xs ∧ s.startCanon ≤ c ∧ c ≤ s.endCanon := by
  induction xs generalizing lo with
  | nil =>
    simp only [isContiguousPartition, decide_eq_true_eq] at hPart
    intro c hLo hHi
    omega
  | cons x rest ih =>
    simp only [isContiguousPartition, Bool.and_eq_true, decide_eq_true_eq] at hPart
    rcases hPart with ⟨⟨⟨⟨hStart, _⟩, _⟩, _⟩, hRest⟩
    intro c hLo hHi
    by_cases hLe : c ≤ x.endCanon
    · have hCont : x.contains c = true := by
        simp [CCEOSection.contains, hStart, hLo, hLe]
      refine ⟨x, ?_, List.mem_cons_self, by omega, hLe⟩
      simp [List.find?, hCont]
    · have hCont : x.contains c = false := by
        simp [CCEOSection.contains, hLe]
      have ⟨s, hFind, hMem, h1, h2⟩ := ih hRest c (by omega) hHi
      refine ⟨s, ?_, List.mem_cons_of_mem x hMem, h1, h2⟩
      simp [List.find?, hCont, hFind]

theorem isContiguousPartition_find?_none {lo hi : Nat} {xs : List CCEOSection}
    (hPart : isContiguousPartition lo hi xs = true) :
    ∀ c : Nat, (c < lo ∨ hi < c) → xs.find? (·.contains c) = none := by
  induction xs generalizing lo with
  | nil =>
    intro _ _
    rfl
  | cons x rest ih =>
    have hBounds := isContiguousPartition_mem_bounds hPart x List.mem_cons_self
    simp only [isContiguousPartition, Bool.and_eq_true, decide_eq_true_eq] at hPart
    rcases hPart with ⟨⟨⟨⟨hStart, hLe⟩, _⟩, _⟩, hRest⟩
    intro c hOut
    have hCont : x.contains c = false := by
      simp only [CCEOSection.contains, decide_eq_false_iff_not]
      omega
    have hRestOut : c < x.endCanon + 1 ∨ hi < c := by
      rcases hOut with hLt | hGt
      · left; omega
      · right; exact hGt
    simp [List.find?, hCont, ih hRest c hRestOut]

/-- **Constructive Sum Law**: The sum of `canonCount` across any contiguous partition
of `[lo, hi]` equals `hi + 1 - lo`. -/
theorem isContiguousPartition_sum_eq {lo hi : Nat} {xs : List CCEOSection}
    (hPart : isContiguousPartition lo hi xs = true) :
    (xs.map CCEOSection.canonCount).sum = hi + 1 - lo := by
  induction xs generalizing lo with
  | nil =>
    simp only [isContiguousPartition, decide_eq_true_eq] at hPart
    simp only [List.map_nil, List.sum_nil]
    omega
  | cons x rest ih =>
    have hBounds := isContiguousPartition_mem_bounds hPart x List.mem_cons_self
    simp only [isContiguousPartition, Bool.and_eq_true, decide_eq_true_eq] at hPart
    rcases hPart with ⟨⟨⟨⟨hStart, hLe⟩, _⟩, _⟩, hRest⟩
    have hTail := ih hRest
    simp only [List.map_cons, List.sum_cons, CCEOSection.canonCount]
    omega

/-! ## Machine-Checked 1,546-Canon CCEO Completeness & Dual-Code Theorems -/

/-- The CCEO catalog forms a verified contiguous, well-formed, title-consistent
partition of Canons 1 through 1546. -/
theorem cceo_catalog_isContiguousPartition :
    isContiguousPartition 1 1546 cceoCatalog = true := by
  decide

/-- The CCEO catalog starts at Canon 1. -/
theorem cceo_catalog_starts_at_one :
    (cceoCatalog.head?.map CCEOSection.startCanon) = some 1 := by
  decide

/-- The CCEO catalog ends at Canon 1546. -/
theorem cceo_catalog_ends_at_1546 :
    (cceoCatalog.getLast?.map CCEOSection.endCanon) = some 1546 := by
  decide

/-- **Well-Formedness & Contiguity Theorem**: Every section in `cceoCatalog` has
`startCanon ≤ endCanon` inside its declared `CCEOTitle`, and every consecutive pair
satisfies `s1.endCanon + 1 = s2.startCanon` with zero gaps and zero overlaps. -/
theorem cceo_catalog_contiguous_and_wellFormed :
    (∀ s ∈ cceoCatalog, s.startCanon ≤ s.endCanon ∧ s.isWellFormed = true) ∧
    (∀ (i : Nat) (h : i + 1 < cceoCatalog.length),
      cceoCatalog[i].endCanon + 1 = cceoCatalog[i + 1].startCanon) := by
  refine ⟨?_, isContiguousPartition_adjacent cceo_catalog_isContiguousPartition⟩
  intro s hMem
  have ⟨_, hLe, _, hWf⟩ := isContiguousPartition_mem_bounds cceo_catalog_isContiguousPartition s hMem
  exact ⟨hLe, hWf⟩

/-- **Complete 1,546-Canon CCEO Coverage Theorem**: Every single canon `c` of the
1990 Code of Canons of the Eastern Churches (`1 ≤ c ≤ 1546`) is covered by a section
in `cceoCatalog` (proved constructively from contiguity, without enumerating 1,546 cases). -/
theorem all_1546_cceo_canons_covered :
    ∀ c : Nat, 1 ≤ c → c ≤ 1546 →
      ∃ s ∈ cceoCatalog, s.startCanon ≤ c ∧ c ≤ s.endCanon :=
  isContiguousPartition_covers cceo_catalog_isContiguousPartition

/-- **Unique Coverage (Non-Overlap) Theorem**: No two distinct sections in `cceoCatalog`
can overlap on any canon number. -/
theorem cceo_lookup_unique :
    ∀ s1 ∈ cceoCatalog, ∀ s2 ∈ cceoCatalog, ∀ c : Nat,
      s1.startCanon ≤ c → c ≤ s1.endCanon →
      s2.startCanon ≤ c → c ≤ s2.endCanon →
      s1 = s2 :=
  isContiguousPartition_unique cceo_catalog_isContiguousPartition

/-- **Index-Level Uniqueness Theorem**: No two distinct positions in `cceoCatalog`
cover the same canon number. -/
theorem cceo_index_unique :
    ∀ (i j : Nat) (hi : i < cceoCatalog.length) (hj : j < cceoCatalog.length) (c : Nat),
      cceoCatalog[i].startCanon ≤ c → c ≤ cceoCatalog[i].endCanon →
      cceoCatalog[j].startCanon ≤ c → c ≤ cceoCatalog[j].endCanon →
      i = j :=
  isContiguousPartition_index_unique cceo_catalog_isContiguousPartition

/-- **Executable Lookup Completeness**: For every CCEO canon `1 ≤ c ≤ 1546`,
`lookupCCEOCanon c` returns the unique section containing `c`. -/
theorem lookupCCEOCanon_spec :
    ∀ c : Nat, 1 ≤ c → c ≤ 1546 →
      ∃ s, lookupCCEOCanon c = some s ∧ s ∈ cceoCatalog ∧ s.startCanon ≤ c ∧ c ≤ s.endCanon :=
  isContiguousPartition_find?_some cceo_catalog_isContiguousPartition

/-- **Out-of-Range Lookup Soundness**: `lookupCCEOCanon c = none` for `c = 0` or `c > 1546`. -/
theorem lookupCCEOCanon_none_of_out_of_range (c : Nat) (h : c = 0 ∨ c > 1546) :
    lookupCCEOCanon c = none := by
  apply isContiguousPartition_find?_none cceo_catalog_isContiguousPartition c
  omega

/-- **Exact Total CCEO Canon Count**: The sum of canons across `cceoCatalog` is 1,546. -/
theorem totalCCEOCanons_eq_1546 : totalCCEOCanons = 1546 := by
  have h := isContiguousPartition_sum_eq cceo_catalog_isContiguousPartition
  simpa [totalCCEOCanons] using h

/-- **Combined Dual-Code Canon Total**: The 1983 Latin CIC (1,752 canons) plus the
1990 Eastern CCEO (1,546 canons) yields an exact 3,298-canon dual-code registry. -/
theorem totalDualCodeCanons_eq_3298 : totalDualCodeCanons = 3298 := by
  simp [totalDualCodeCanons, cicOfficialCanonTotal, totalCCEOCanons_eq_1546]

/-- **Exact Title-by-Title Span Theorem**: Every single one of the 31 CCEO Titles
(Preliminary Canons + Titles I–XXX) forms a contiguous, well-formed, non-overlapping
partition of its exact official canon bounds, and its canon count matches the
promulgated Title count. -/
theorem cceo_title_spans_exact (t : CCEOTitle) :
    isContiguousPartition t.startCanon t.endCanon (sectionsInTitle t) = true ∧
    countCanonsInTitle t = t.officialCanonCount := by
  cases t <;> exact ⟨by decide, rfl⟩

/-- **Per-Title Constructive Coverage**: Every canon within any CCEO Title `t`'s
official range is covered by a section belonging to Title `t` in `cceoCatalog`. -/
theorem cceo_title_canons_all_covered (t : CCEOTitle) (c : Nat)
    (hLo : t.startCanon ≤ c) (hHi : c ≤ t.endCanon) :
    ∃ s ∈ sectionsInTitle t, s.startCanon ≤ c ∧ c ≤ s.endCanon :=
  isContiguousPartition_covers (cceo_title_spans_exact t).1 c hLo hHi

/-- **All Eight CCEO-Covering Modules Are Referenced**: Every module in
`easternCoveringModules` (`CrossCodeHunter`, `EasternCodeDivergences`,
`VocarePeccatoresAudit`, `MultiBookBlindHunter`, `FullCorpusAudit`,
`EasternCodeCore`, `BlindDiscoveryV2`, `LatinAnchors`) is actively referenced by
at least one section in `cceoCatalog`. -/
theorem every_eastern_module_referenced :
    ∀ m ∈ easternCoveringModules, ∃ s ∈ cceoCatalog, s.referencesModule m = true := by
  have hAll : easternCoveringModules.all
      (fun m => cceoCatalog.any (fun s => s.referencesModule m)) = true := by
    decide
  intro m hMem
  have hAny := List.all_eq_true.mp hAll m hMem
  exact List.any_eq_true.mp hAny

/-- **Four-Way Coverage Breakdown Summing to 1,546**:
`formalizedDualCode + formalizedEmpiricalAudit + parallelToCICOnly + pastoralOrParticularLaw = 1546`. -/
theorem cceo_four_way_breakdown_eq_1546 :
    totalDualCodeFormalizedCanons + totalEmpiricalAuditCanons = totalDirectlyFormalizedCCEOCanons ∧
    totalDirectlyFormalizedCCEOCanons + totalParallelToCICCanons +
      totalPastoralOrParticularLawCanons = 1546 :=
  ⟨rfl, rfl⟩

/-- **Certified Exact CCEO & Dual-Code Counts**: Machine-checked exact breakdown of
the 31 official Titles and 114 sections spanning all 1,546 canons of the 1990 CCEO
and the combined 3,298-canon dual-code universal corpus. -/
theorem cceo_exact_coverage_counts :
    CCEOTitle.all.length = 31 ∧
    cceoCatalog.length = 114 ∧
    totalCCEOCanons = 1546 ∧
    totalDualCodeCanons = 3298 ∧
    totalDualCodeFormalizedCanons = 419 ∧
    totalEmpiricalAuditCanons = 68 ∧
    totalDirectlyFormalizedCCEOCanons = 487 ∧
    totalParallelToCICCanons = 541 ∧
    totalPastoralOrParticularLawCanons = 518 :=
  ⟨rfl, rfl, totalCCEOCanons_eq_1546, totalDualCodeCanons_eq_3298, rfl, rfl, rfl, rfl, rfl⟩

end CanonLaw.EasternCatalog
