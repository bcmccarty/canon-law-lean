import CanonLaw.Basic
import CanonLaw.NonPenalBlindAudit

/-!
# Legislative Amendment Dossier Expansion: Proposals #22–#25 (`CanonLaw.AmendmentDossierV3`)

Kernel-checked formalization of four non-penal governance and dispensation legislative
amendment proposals (`AP-5.1` through `AP-5.4`, extending the 21-proposal dossier in
`CanonLaw.AmendmentDossier` and `CanonLaw.AmendmentDossierV2` to **25 total legislative
proposals**) addressing verified cross-code and intra-code defects certified in
`CanonLaw.NonPenalBlindAudit`:

- **Proposal #22 (`AP-5.1` — `CCEO cc. 795 §§1–2, 797 §1`):** Closes the eparchial-right
  monastery/order perpetual-vow *casus perplexus* deadlock (`DISP-05`), enabling local
  hierarch, Patriarchal, and *casus perplexus* dispensation of perpetual vows professed in
  eparchial-right religious institutes while keeping pontifical-right vows reserved.
- **Proposal #23 (`AP-5.2` — `CIC cc. 1047 §3, 1048`):** Eliminates the internal Latin
  Code drafting friction (`DISP-03`) between `c. 1047 §3` (reserving `c. 1041 n. 3°`
  exercise irregularities to the Apostolic See in *public* cases only) and `c. 1048`
  (which routed *occult* `n. 3°` cases to the Apostolic Penitentiary), while preserving the
  urgent occult exercise safety rule and Penitentiary competence over occult `n. 4°`.
- **Proposal #24 (`AP-5.3` — `CCEO cc. 763 n. 2°, 767 §1 n. 2°`):** Aligns occult
  apostasy/heresy/schism (`n. 2°`) and occult attempted-marriage (`n. 3°`) ordination
  impediment reservation and exercise scope with `CIC cc. 1044 §1 n. 2°, 1047 §§2–4`
  (`DISP-01`, `DISP-02`), while strictly preserving `CCEO c. 767 §2` Patriarchal
  dispensation competence inside patriarchal territory (`DISP-04`).
- **Proposal #25 (`AP-5.4` — `CIC c. 1263` & `CCEO c. 1012 §1`):** Harmonizes the
  orthogonal two-way diocesan/eparchial taxation validity flip (`GOV-01`) by requiring
  binding finance-council consent and mandatory presbyteral-council consultation in both
  Codes, while strictly preserving `CCEO c. 1012 §1` Divine Liturgy offering immunity
  (extended reciprocally to Latin Mass offerings) and `CCEO c. 934` synodal governance.

Every theorem uses pure Lean 4 standard library types with zero `sorry`, zero custom
`axiom`s, and zero `native_decide`.
-/

namespace CanonLaw.AmendmentDossierV3

open CanonLaw
open CanonLaw.NonPenalBlindAudit

-- =============================================================================
-- SECTION 1: STRUCTURED PROPOSAL REGISTRY (PROPOSALS #22–#25)
-- =============================================================================

/-- Target universal or dual-code legal instrument addressed by a Tier 5 proposal. -/
inductive TargetInstrumentV3 where
  | cic
  | cceo
  | cicAndCceo
  deriving DecidableEq, Repr

/-- Structured machine-readable record of a legislative amendment proposal in Tier 5
(`AP-5.1` through `AP-5.4`, Proposals `#22–#25`). -/
structure AmendmentProposalV3 where
  proposalNumber : Nat
  id : String
  instrument : TargetInstrumentV3
  citation : String
  touchedCceoCanons : List Nat
  textusVigens : String
  textusEmendatus : String
  witnessTheoremCount : Nat
  patchTheoremCount : Nat
  deriving DecidableEq, Repr

/-- The 12 preserved Eastern Catholic canonical traditions excluded from legislative
harmonization (matching `CanonLaw.AmendmentDossier.preservedEasternTraditions`). -/
def preservedEasternTraditionCanons : List Nat :=
  [ 1408, 1431, 1423, 1402, 1403, 1410, 1415, 1467, 710, 1063, 1036, 811 ]

/-- Exact cumulative count of proposals prior to Tier 5 (`17` baseline + `4` Tier 4 = `21`). -/
def priorProposalCount : Nat := 21

/-- Complete list of the four Tier 5 non-penal legislative amendment proposals (`#22–#25`)
with verbatim official Vatican Latin *Textus Vigens* and minimal *Textus Emendatus Propositus*. -/
def proposalsV3 : List AmendmentProposalV3 :=
  [ { proposalNumber := 22
      id := "AP-5.1"
      instrument := .cceo
      citation := "CCEO cc. 795 §§1–2, 797 §1 (aligned with CIC cc. 1078 §§1–2, 1080 §1)"
      touchedCceoCanons := [795, 797]
      textusVigens :=
        "Can. 795 - § 1. ... 2° voti publici perpetui castitatis in instituto religioso emissi, nisi agitur de congregationibus iuris eparchialis; ... § 2. Dispensatio ab his impedimentis reservatur Sedi Apostolicae; Patriarcha vero dispensare potest ab impedimentis coniugicidii et voti publici perpetui castitatis in congregationibus cuiusvis condicionis iuridicae emissi. [Can. 797 - § 1. ... potestatem dispensandi ab omnibus impedimentis, eis exceptis, de quibus in can. 795, § 1, nn. 1 et 2, habent Hierarcha loci et, dummodo casus sit occultus, omnes, de quibus in can. 796, § 2, servatis condicionibus ibidem praescriptis.]"
      textusEmendatus :=
        "Can. 795 - § 1. ... 2° voti publici perpetui castitatis in instituto religioso emissi, nisi agitur de institutis religiosis iuris eparchialis; ... § 2. Dispensatio ab his impedimentis reservatur Sedi Apostolicae; Patriarcha vero dispensare potest ab impedimentis coniugicidii et voti publici perpetui castitatis in institutis religiosis iuris eparchialis necnon in congregationibus cuiusvis condicionis iuridicae emissi. [Can. 797 - § 1. ... potestatem dispensandi ab omnibus impedimentis, eis exceptis, de quibus in can. 795, § 1, nn. 1 et 2—salva exceptione ibidem statuta pro institutis religiosis iuris eparchialis—habent Hierarcha loci et, dummodo casus sit occultus, omnes, de quibus in can. 796, § 2, servatis condicionibus ibidem praescriptis.]"
      witnessTheoremCount := 1
      patchTheoremCount := 2 }
  , { proposalNumber := 23
      id := "AP-5.2"
      instrument := .cic
      citation := "CIC c. 1048 (harmonized internally with CIC c. 1047 §§3–4)"
      touchedCceoCanons := []
      textusVigens :=
        "Can. 1048 — In casibus occultis urgentioribus, si adiri nequeat Ordinarius aut cum de irregularitatibus agatur de quibus in can. 1041, nn. 3 et 4, Paenitentiaria, et si periculum immineat gravis damni aut infamiae, potest qui irregularitate ab ordine exercendo impeditur eundem exercere, firmo tamen manente onere quam primum recurrendi ad Ordinarium aut Paenitentiariam, reticito nomine et per confessarium."
      textusEmendatus :=
        "Can. 1048 — In casibus occultis urgentioribus, si adiri nequeat Ordinarius aut cum de irregularitate agatur de qua in can. 1041, n. 4, Paenitentiaria, et si periculum immineat gravis damni aut infamiae, potest qui irregularitate ab ordine exercendo impeditur eundem exercere, firmo tamen manente onere quam primum recurrendi ad Ordinarium aut Paenitentiariam, reticito nomine et per confessarium."
      witnessTheoremCount := 1
      patchTheoremCount := 2 }
  , { proposalNumber := 24
      id := "AP-5.3"
      instrument := .cceo
      citation := "CCEO cc. 763 n. 2°, 767 §1 n. 2° (preserving CCEO c. 767 §2)"
      touchedCceoCanons := [763, 767]
      textusVigens :=
        "Can. 763 - Ab exercendis ordinibus sacris est impeditus: ... 2° qui delicta vel actus commisit, de quibus in can. 762, § 1, nn. 2 - 6; ... [Can. 767 - § 1. Episcopus eparchialis vel Hierarcha instituti vitae consecratae potest sibi subditos dispensare ab impedimentis suscipiendi vel exercendi ordines sacros sequentibus exceptis: 1° si factum, quo impedimentum innititur, ad forum iudiciale deductum est; 2° ab impedimentis, de quibus in can. 762, § 1, nn. 2 - 4.]"
      textusEmendatus :=
        "Can. 763 - Ab exercendis ordinibus sacris est impeditus: ... 2° qui delictum commisit, de quo in can. 762, § 1, n. 2, si delictum est publicum, necnon qui delicta vel actus commisit, de quibus in can. 762, § 1, nn. 3 - 6; ... [Can. 767 - § 1. ... 2° ab impedimentis, de quibus in can. 762, § 1, nn. 2 et 3, si delictum est publicum, atque de quo in eodem canone, § 1, n. 4, etiam in casibus occultis. (§ 2 immutata manet.)]"
      witnessTheoremCount := 2
      patchTheoremCount := 2 }
  , { proposalNumber := 25
      id := "AP-5.4"
      instrument := .cicAndCceo
      citation := "CIC c. 1263 & CCEO c. 1012 §1 (preserving CCEO c. 1012 §1 stipend immunity & c. 934)"
      touchedCceoCanons := [1012]
      textusVigens :=
        "CIC c. 1263: Ius est Episcopo dioecesano, auditis consilio a rebus oeconomicis et consilio presbyterali, pro dioecesis necessitatibus, personis iuridicis publicis suo regimini subiectis moderatum tributum, earum redditibus proportionatum, imponendi; ... [CCEO c. 1012 § 1: Ius est Episcopo eparchiali, quatenus hoc necessarium est ad bonum eparchiae, de consensu consilii a rebus oeconomicis imponendi personis iuridicis sibi subditis tributa uniuscuiusque personae reditibus proportionata; nullum vero tributum imponi potest super oblationibus receptis occasione celebrationis Divinae Liturgiae.]"
      textusEmendatus :=
        "CIC c. 1263: Ius est Episcopo dioecesano, de consensu consilii a rebus oeconomicis et audito consilio presbyterali, pro dioecesis necessitatibus, personis iuridicis publicis suo regimini subiectis moderatum tributum, earum redditibus proportionatum, imponendi; nullum vero tributum imponi potest super stipibus occasione celebrationis Missae oblatis; ... [CCEO c. 1012 § 1: Ius est Episcopo eparchiali, quatenus hoc necessarium est ad bonum eparchiae, de consensu consilii a rebus oeconomicis et audito consilio presbyterali, imponendi personis iuridicis sibi subditis tributa uniuscuiusque personae reditibus proportionata; nullum vero tributum imponi potest super oblationibus receptis occasione celebrationis Divinae Liturgiae.]"
      witnessTheoremCount := 1
      patchTheoremCount := 2 }
  ]

/-- Exact inventory theorem: 4 new Tier 5 proposals (`#22–#25`, IDs `AP-5.1`..`AP-5.4`),
bringing the unified dossier from `21` to **`25` total legislative proposals**. -/
theorem dossier_v3_exact_inventory :
    proposalsV3.length = 4 ∧
    priorProposalCount + proposalsV3.length = 25 ∧
    proposalsV3.map (·.proposalNumber) = [22, 23, 24, 25] ∧
    proposalsV3.map (·.id) = ["AP-5.1", "AP-5.2", "AP-5.3", "AP-5.4"] := by
  decide

/-- Every Tier 5 proposal `#22–#25` carries non-empty verbatim Latin *Textus Vigens*
and *Textus Emendatus Propositus* strings that strictly differ (zero no-op drafts). -/
theorem dossier_v3_all_substantive_and_nonempty :
    ∀ p ∈ proposalsV3,
      p.textusVigens ≠ "" ∧
      p.textusEmendatus ≠ "" ∧
      p.textusVigens ≠ p.textusEmendatus := by
  intro p hp
  simp only [proposalsV3, List.mem_cons, List.not_mem_nil, or_false] at hp
  rcases hp with rfl | rfl | rfl | rfl <;> simp

/-- Zero-Overreach Safeguard: NONE of Proposals `#22–#25` modifies any canon in the
12-item preserved Eastern Catholic traditions exclusion ledger. -/
theorem dossier_v3_zero_overlap_with_preserved_eastern_traditions :
    preservedEasternTraditionCanons.length = 12 ∧
    proposalsV3.all (fun p =>
      p.touchedCceoCanons.all (fun cn =>
        !(preservedEasternTraditionCanons.any (fun et => decide (et = cn))))) = true := by
  decide

-- =============================================================================
-- SECTION 2: PROPOSAL #22 (AP-5.1) — CCEO cc. 795, 797 EPARCHIAL VOW PATCH
-- =============================================================================

/-- Executable patched Local Hierarch ordinary vow-dispensation predicate under
**Proposal #22 (`AP-5.1`)**: unreserves perpetual vows professed in ANY eparchial-right
religious institute (`institutis religiosis iuris eparchialis`), including eparchial
monasteries and orders alongside eparchial congregations. -/
def cceoLocalHierarchCanDispenseVowPatched22 (k : VowInstituteKind) : Bool :=
  match k with
  | .diocesanOrEparchialCongregation | .eparchialMonasteryOrOrder => true
  | _ => false

/-- Executable patched Patriarchal vow-dispensation predicate under **Proposal #22
(`AP-5.1`)**: authorizes the Patriarch inside patriarchal territory to dispense perpetual
vows in eparchial-right religious institutes as well as congregations of any juridical
status, while strictly keeping pontifical-right monasteries/orders reserved to the
Apostolic See. -/
def cceoPatriarchCanDispenseVowPatched22 (inPatriarchalTerritory : Bool) (k : VowInstituteKind) : Bool :=
  inPatriarchalTerritory &&
  match k with
  | .diocesanOrEparchialCongregation
  | .eparchialMonasteryOrOrder
  | .patriarchalCongregation
  | .pontificalCongregation => true
  | .pontificalMonasteryOrOrder => false

/-- Executable patched *casus perplexus* vow-dispensation predicate (`CCEO c. 797 §1`)
under **Proposal #22 (`AP-5.1`)**: tracks `c. 795 §1 n. 2°`, unlocking local and occult
*casus perplexus* dispensation for eparchial-right monasteries/orders while preserving
reservation for patriarchal- and pontifical-right vows. -/
def cceoCasusPerplexusCanDispenseVowPatched22 (k : VowInstituteKind) : Bool :=
  match k with
  | .diocesanOrEparchialCongregation | .eparchialMonasteryOrOrder => true
  | _ => false

/-- **Before-vs-After Repair Theorem for Proposal #22 (`AP-5.1`):**
Eliminates the `DISP-05` deadlock on eparchial-right monastery/order perpetual vows across
ordinary Local Hierarch, Patriarchal, and *casus perplexus* channels, achieving parity
with `CIC cc. 1078 §1, 1080 §1`. -/
theorem proposal22_repairs_eparchial_monastery_vow_deadlock :
    -- Before patch (DISP-05 deadlock)
    (cceoLocalHierarchCanDispenseVow .eparchialMonasteryOrOrder = false ∧
     cceoPatriarchCanDispenseVow true .eparchialMonasteryOrOrder = false ∧
     cceoCasusPerplexusCanDispenseVow .eparchialMonasteryOrOrder = false) ∧
    -- After patch (deadlock eliminated, matching CIC local ordinary competence)
    (cceoLocalHierarchCanDispenseVowPatched22 .eparchialMonasteryOrOrder = true ∧
     cceoPatriarchCanDispenseVowPatched22 true .eparchialMonasteryOrOrder = true ∧
     cceoCasusPerplexusCanDispenseVowPatched22 .eparchialMonasteryOrOrder = true ∧
     cceoLocalHierarchCanDispenseVowPatched22 .eparchialMonasteryOrOrder =
       cicLocalOrdinaryCanDispenseVow .eparchialMonasteryOrOrder) := by
  decide

/-- **Universal Zero-Regression & Pontifical Reservation Theorem for Proposal #22 (`AP-5.1`):**
1. For EVERY institute kind other than `.eparchialMonasteryOrOrder`, all three patched
   predicates behave identically to unpatched `CCEO cc. 795, 797`.
2. Pontifical-right monasteries/orders remain strictly reserved to the Apostolic See across
   all three channels, and pontifical/patriarchal congregations remain strictly reserved
   from local ordinary and *casus perplexus* dispensation (while keeping Patriarchal power
   intact inside patriarchal territory). -/
theorem proposal22_universal_zero_regression_and_pontifical_reservation
    (inPat : Bool) (k : VowInstituteKind) :
    (k ≠ .eparchialMonasteryOrOrder →
      cceoLocalHierarchCanDispenseVowPatched22 k = cceoLocalHierarchCanDispenseVow k ∧
      cceoPatriarchCanDispenseVowPatched22 inPat k = cceoPatriarchCanDispenseVow inPat k ∧
      cceoCasusPerplexusCanDispenseVowPatched22 k = cceoCasusPerplexusCanDispenseVow k) ∧
    (cceoLocalHierarchCanDispenseVowPatched22 .pontificalMonasteryOrOrder = false ∧
     cceoPatriarchCanDispenseVowPatched22 inPat .pontificalMonasteryOrOrder = false ∧
     cceoCasusPerplexusCanDispenseVowPatched22 .pontificalMonasteryOrOrder = false) ∧
    (cceoLocalHierarchCanDispenseVowPatched22 .pontificalCongregation = false ∧
     cceoCasusPerplexusCanDispenseVowPatched22 .pontificalCongregation = false ∧
     cceoPatriarchCanDispenseVowPatched22 true .pontificalCongregation = true) := by
  cases k <;> cases inPat <;> decide

-- =============================================================================
-- SECTION 3: PROPOSAL #23 (AP-5.2) — CIC c. 1048 INTERNAL ALIGNMENT PATCH
-- =============================================================================

/-- Executable patched `CIC c. 1048` Penitentiary-routing predicate under **Proposal #23
(`AP-5.2`)**: routes urgent occult recourse to the Apostolic Penitentiary solely for
voluntary homicide/abortion (`c. 1041 n. 4°`), aligning `c. 1048` exactly with `c. 1047 §3`
(which reserves `n. 3°` to the Apostolic See in *public* cases only). -/
def cic1048RoutesToPenitentiaryPatched23 (c : OrdinationCause) (isPublic : Bool) : Bool :=
  !isPublic && (c == .homicideOrAbortion)

/-- Executable urgent-exercise safety predicate under patched `CIC c. 1048`: whenever a
case is occult, urgent with danger of grave harm or infamy, and the competent authority
(Ordinary or Penitentiary) cannot be reached, the cleric may exercise the received order
while bound to recur as soon as possible. -/
def cic1048UrgentExerciseAllowedPatched23
    (isPublic dangerOfGraveHarmOrInfamy authorityUnreachable : Bool) : Bool :=
  !isPublic && dangerOfGraveHarmOrInfamy && authorityUnreachable

/-- **Before-vs-After Repair Theorem for Proposal #23 (`AP-5.2`):**
Resolves the `DISP-03` internal drafting friction in the Latin Code: before patch,
`c. 1047 §3` denied Holy See reservation for occult attempted marriage (`n. 3°`) while
`c. 1048` routed it to the Apostolic Penitentiary; after patch, both canons agree (`false`),
directing occult `n. 3°` recourse cleanly to the Ordinary under `c. 1047 §4`. -/
theorem proposal23_repairs_cic1047_vs_1048_occult_attempted_marriage_friction :
    -- Before patch (internal CIC contradiction)
    (cic1047s3ExerciseReservedToHolySee .attemptedMarriage false = false ∧
     cic1048RoutesToPenitentiary .attemptedMarriage false = true) ∧
    -- After patch (exact internal alignment)
    (cic1048RoutesToPenitentiaryPatched23 .attemptedMarriage false = false ∧
     cic1048RoutesToPenitentiaryPatched23 .attemptedMarriage false =
       cic1047s3ExerciseReservedToHolySee .attemptedMarriage false) := by
  decide

/-- **Universal Penitentiary Alignment & Zero-Regression Theorem for Proposal #23 (`AP-5.2`):**
1. For EVERY `OrdinationCause`, occult Penitentiary routing under patched `CIC c. 1048`
   equals `CIC c. 1047 §3` Holy See occult reservation identically.
2. Occult voluntary homicide/abortion (`n. 4°`) remains strictly routed to the Apostolic
   Penitentiary; public cases never enter the urgent occult channel.
3. The urgent occult self-exercise safety rule remains unconditionally available when
   danger of grave harm or infamy threatens and the competent authority cannot be reached. -/
theorem proposal23_universal_penitentiary_alignment_and_zero_regression
    (c : OrdinationCause) :
    cic1048RoutesToPenitentiaryPatched23 c false =
      cic1047s3ExerciseReservedToHolySee c false ∧
    cic1048RoutesToPenitentiaryPatched23 .homicideOrAbortion false = true ∧
    cic1048RoutesToPenitentiaryPatched23 c true = false ∧
    cic1048UrgentExerciseAllowedPatched23 false true true = true := by
  cases c <;> decide

-- =============================================================================
-- SECTION 4: PROPOSAL #24 (AP-5.3) — CCEO cc. 763, 767 PUBLIC/OCCULT PATCH
-- =============================================================================

/-- Executable patched `CCEO c. 763` exercise-of-orders impediment predicate under
**Proposal #24 (`AP-5.3`)**: restricts apostasy/heresy/schism (`c. 762 §1 n. 2°`)
exercise impediments to *public* delicts (`si delictum est publicum`), matching
`CIC c. 1044 §1 n. 2°`. -/
def cceo763ExerciseImpededPatched24 (c : OrdinationCause) (isPublic : Bool) : Bool :=
  match c with
  | .apostasyHeresySchism => isPublic
  | _ => true

/-- Executable patched `CCEO c. 767 §§1–2` ordination-impediment dispensation authority
under **Proposal #24 (`AP-5.3`)**: restricts reservation of `nn. 2–3` to *public* delicts
(matching `CIC c. 1047 §§2–4`), keeps voluntary homicide/abortion (`n. 4°`) and judicial-forum
cases reserved even when occult, and strictly preserves `CCEO c. 767 §2` Patriarchal
dispensation competence inside patriarchal territory. -/
def cceo767AuthorityPatched24
    (c : OrdinationCause) (isPublic inJudicialForum inPatriarchalTerritory : Bool) :
    DispensingAuthority :=
  let reserved :=
    inJudicialForum ||
    match c with
    | .homicideOrAbortion => true
    | .apostasyHeresySchism | .attemptedMarriage => isPublic
    | _ => false
  if reserved then
    if inPatriarchalTerritory then .patriarch else .apostolicSee
  else .localOrdinaryOrEparch

/-- **Before-vs-After Repair Theorem for Proposal #24 (`AP-5.3`):**
Eliminates both `DISP-01` (occult diaspora reservation escalation for apostasy/heresy/schism
and attempted marriage) and `DISP-02` (occult apostasy/heresy/schism exercise impediment
asymmetry), achieving exact parity with `CIC cc. 1044 §1 n. 2°, 1047 §4`. -/
theorem proposal24_repairs_occult_ordination_reservation_and_exercise_asymmetry :
    -- Before patch (DISP-01 & DISP-02)
    (cceo767Authority .apostasyHeresySchism false false = .apostolicSee ∧
     cceo767Authority .attemptedMarriage false false = .apostolicSee ∧
     cceo763ExerciseImpeded .apostasyHeresySchism = true) ∧
    -- After patch (both eliminated, exact parity with CIC)
    (cceo767AuthorityPatched24 .apostasyHeresySchism false false false = .localOrdinaryOrEparch ∧
     cceo767AuthorityPatched24 .attemptedMarriage false false false = .localOrdinaryOrEparch ∧
     cceo763ExerciseImpededPatched24 .apostasyHeresySchism false = false ∧
     cceo763ExerciseImpededPatched24 .apostasyHeresySchism false =
       cic1044ExerciseIrregular .apostasyHeresySchism false) := by
  decide

/-- **Universal Diaspora Parity & Patriarchal Preservation Theorem for Proposal #24 (`AP-5.3`):**
1. **Universal Diaspora Parity:** Outside patriarchal territory (`inPat = false`), for EVERY
   ordination cause, publicity status, and forum status, patched `CCEO c. 767` matches
   `CIC c. 1047` identically (`24/24` states).
2. **Universal Delictual Exercise Parity:** For every delictual cause (`c ≠ .psychicInfirmity`),
   patched `CCEO c. 763` matches `CIC c. 1044 §1` identically.
3. **Strict Preservation of `CCEO c. 767 §2` (`DISP-04`):** Inside patriarchal territory,
   voluntary homicide/abortion (public or occult), judicial-forum cases, and public `nn. 2–3`
   delicts remain strictly reserved to the **Patriarch** (zero erosion of Eastern synodal
   patriarchal competence). -/
theorem proposal24_universal_diaspora_parity_and_patriarchal_preservation
    (c : OrdinationCause) (isPublic inJud : Bool) :
    cceo767AuthorityPatched24 c isPublic inJud false = cic1047Authority c isPublic inJud ∧
    (c ≠ .psychicInfirmity →
      cceo763ExerciseImpededPatched24 c isPublic = cic1044ExerciseIrregular c isPublic) ∧
    cceo767AuthorityPatched24 .homicideOrAbortion isPublic inJud true = .patriarch ∧
    cceo767AuthorityPatched24 c isPublic true true = .patriarch ∧
    cceo767AuthorityPatched24 .apostasyHeresySchism true inJud true = .patriarch ∧
    cceo767AuthorityPatched24 .attemptedMarriage true inJud true = .patriarch := by
  cases c <;> cases isPublic <;> cases inJud <;> decide

-- =============================================================================
-- SECTION 5: PROPOSAL #25 (AP-5.4) — CIC c. 1263 & CCEO c. 1012 §1 TAX PATCH
-- =============================================================================

/-- Executable patched `CIC c. 1263` diocesan taxation validity predicate under
**Proposal #25 (`AP-5.4`)**: requires binding finance-council consent (`de consensu`),
mandatory presbyteral-council consultation (`audito consilio presbyterali`), and adopts
`CCEO c. 1012 §1`'s categorical bar against taxing Mass offerings. -/
def cic1263TaxValidPatched25
    (fcHeard fcConsents pcHeard isLiturgyStipend : Bool) : Bool :=
  fcHeard && fcConsents && pcHeard && !isLiturgyStipend

/-- Executable patched `CCEO c. 1012 §1` eparchial taxation validity predicate under
**Proposal #25 (`AP-5.4`)**: retains binding finance-council consent (`de consensu`) and
Divine Liturgy offering immunity while adding mandatory consultation of the presbyteral
council (`et audito consilio presbyterali`). -/
def cceo1012TaxValidPatched25
    (fcHeard fcConsents pcHeard isLiturgyStipend : Bool) : Bool :=
  fcHeard && fcConsents && pcHeard && !isLiturgyStipend

/-- **Before-vs-After Repair Theorem for Proposal #25 (`AP-5.4`):**
Eliminates BOTH directions of the `GOV-01` orthogonal two-way taxation validity flip:
- Direction A (finance council votes NO, presbyteral council heard): invalid in BOTH Codes.
- Direction B (finance council consents, presbyteral council omitted): invalid in BOTH Codes.
- Full dual compliance (finance council consents, presbyteral council heard, non-stipend):
  valid in BOTH Codes; Divine Liturgy / Mass offerings remain strictly untaxable in BOTH. -/
theorem proposal25_repairs_taxation_orthogonal_two_way_validity_flip :
    -- Before patch (GOV-01 two-way orthogonal flip)
    (cic1263TaxValid true true = true ∧ cceo1012TaxValid true false false = false) ∧
    (cic1263TaxValid true false = false ∧ cceo1012TaxValid true true false = true) ∧
    -- After patch (both directions harmonized; full compliance valid; stipends protected)
    (cic1263TaxValidPatched25 true false true false = false ∧
     cceo1012TaxValidPatched25 true false true false = false) ∧
    (cic1263TaxValidPatched25 true true false false = false ∧
     cceo1012TaxValidPatched25 true true false false = false) ∧
    (cic1263TaxValidPatched25 true true true false = true ∧
     cceo1012TaxValidPatched25 true true true false = true) ∧
    (cic1263TaxValidPatched25 true true true true = false ∧
     cceo1012TaxValidPatched25 true true true true = false) := by
  decide

/-- **Universal Dual-Code Taxation Parity & Safeguard Theorem for Proposal #25 (`AP-5.4`):**
Across ALL `16` Boolean input combinations:
1. Patched `CIC c. 1263` and patched `CCEO c. 1012 §1` agree identically.
2. Omitting either council (`fcHeard = false` or `pcHeard = false`), lacking finance-council
   consent (`fcConsents = false`), or taxing Divine Liturgy / Mass offerings
   (`isLiturgyStipend = true`) ALWAYS renders the tax invalid in BOTH Codes. -/
theorem proposal25_universal_dual_code_taxation_parity_and_safeguards
    (fcHeard fcConsents pcHeard isLiturgyStipend : Bool) :
    cic1263TaxValidPatched25 fcHeard fcConsents pcHeard isLiturgyStipend =
      cceo1012TaxValidPatched25 fcHeard fcConsents pcHeard isLiturgyStipend ∧
    (fcHeard = false ∨ fcConsents = false ∨ pcHeard = false ∨ isLiturgyStipend = true →
      cic1263TaxValidPatched25 fcHeard fcConsents pcHeard isLiturgyStipend = false ∧
      cceo1012TaxValidPatched25 fcHeard fcConsents pcHeard isLiturgyStipend = false) := by
  cases fcHeard <;> cases fcConsents <;> cases pcHeard <;> cases isLiturgyStipend <;> decide

-- =============================================================================
-- SECTION 6: UNIVERSAL PRESERVATION OF ALL FOUR NON-PENAL SAFETY FLOORS
-- =============================================================================

/-- **Combined Universal Safety-Floor Theorem (`Proposals #22–#25`):**
All four Tier 5 legislative amendments strictly preserve all four universal non-penal
safety floors certified in `CanonLaw.NonPenalBlindAudit`:
1. **`SAFE-01` (`CIC c. 127` / `CCEO c. 934`):** Unheard consent or counsel ALWAYS
   invalidates the juridic act (and unheard taxation councils invalidate patched taxation
   in both Codes while leaving `CCEO c. 934` synodal duties completely unchanged).
2. **`SAFE-02` (`CIC c. 1049` / `CCEO c. 768`):** Omitting voluntary homicide/abortion in
   a general dispensation OR omitting the delict count ALWAYS invalidates the dispensation
   (and homicide/abortion remains strictly reserved from local ordinaries/eparchs under
   patched `CCEO c. 767` and routed to the Penitentiary under patched `CIC c. 1048`).
3. **`SAFE-03` (`CIC cc. 1078 §3, 1079 §1` / `CCEO cc. 795 §3, 796 §1`):** Direct-line /
   2nd-degree collateral consanguinity and the sacred order of priesthood are NEVER
   locally dispensable, even in danger of death.
4. **`SAFE-04` (`CIC cc. 86–87, 291` / `CCEO cc. 1537–1538, 396`):** Constitutive laws,
   procedural and penal laws, and clerical celibacy are universally immune to emergency
   dispensation bypass in BOTH Codes. -/
theorem v3_patches_preserve_all_four_nonpenal_safety_floors
    (s : ConsultationState) (hUnheard : s.actuallyHeard = false)
    (omittedInGeneral countExpressed : Bool)
    (hBadHom : omittedInGeneral = true ∨ countExpressed = false)
    (isDirectOr2ndCollateral isPriesthoodOrder inDangerOfDeath : Bool)
    (hBarMar : isDirectOr2ndCollateral = true ∨ isPriesthoodOrder = true)
    (res : ReservedAuthorityKind)
    (isUrgentGraveHarm isCelibacy isConstitutive isProcOrPenal : Bool)
    (hBarEmerg : isCelibacy = true ∨ isConstitutive = true ∨ isProcOrPenal = true) :
    ((evalCIC127 s).valid = false ∧ (evalCCEO934 s).valid = false) ∧
    homicideDispensationValid true omittedInGeneral countExpressed = false ∧
    localMarriageDispAllowed isDirectOr2ndCollateral isPriesthoodOrder inDangerOfDeath = false ∧
    (cic87s2UrgentBypassAllowed res isUrgentGraveHarm isCelibacy isConstitutive isProcOrPenal = false ∧
     cceo1538s2UrgentBypassAllowed res isUrgentGraveHarm isCelibacy isConstitutive isProcOrPenal = false) ∧
    cceo767AuthorityPatched24 .homicideOrAbortion false false false = .apostolicSee ∧
    cic1048RoutesToPenitentiaryPatched23 .homicideOrAbortion false = true ∧
    cceo1012TaxValidPatched25 true true true true = false := by
  exact ⟨safe01_unheard_consent_or_counsel_always_invalid s hUnheard,
         safe02_homicide_abortion_omission_or_missing_count_invalid
           omittedInGeneral countExpressed hBadHom,
         safe03_consanguinity_and_priesthood_never_locally_dispensed
           isDirectOr2ndCollateral isPriesthoodOrder inDangerOfDeath hBarMar,
         safe04_constitutive_procedural_penal_celibacy_emergency_bar
           res isUrgentGraveHarm isCelibacy isConstitutive isProcOrPenal hBarEmerg,
         rfl, rfl, rfl⟩

end CanonLaw.AmendmentDossierV3
