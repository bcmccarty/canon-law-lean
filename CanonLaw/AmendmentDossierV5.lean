import CanonLaw.Basic
import CanonLaw.FinalBooksBlindAudit

/-!
# Legislative Amendment Dossier Expansion: Proposals #29–#30 (`CanonLaw.AmendmentDossierV5`)

Kernel-checked formalization of the two final Tier 7 Sacraments and Temporal Goods
legislative amendment proposals (`AP-7.1` and `AP-7.2`, extending the consolidated
28-proposal dossier across `CanonLaw.AmendmentDossier`, `V2`, `V3`, and `V4` to
**30 total legislative proposals**, paired with **39 deduplicated `vatican.va`
web-edition lags** across 19 checkpoints including newly detected `WL-19`
`CCEO c. 598 §2`) addressing verified defects certified in
`CanonLaw.FinalBooksBlindAudit`:

- **Proposal #29 (`AP-7.1` — `2022 CIC c. 1308 §§1, 4` aligned with `2022 CCEO c. 1052 §§1, 5`):**
  Harmonizes **`TEMP-02`**, the post-2022 *Competentias quasdam decernere* Art. 9
  residual religious-superior Mass-reduction asymmetry where `2022 CIC c. 1308 §§1, 4`
  restricts clerical religious Mass-obligation reductions solely to the *supremus
  Moderator* while `2022 CCEO c. 1052 §1` empowers any *Superior Maior* (with `§ 5`
  *omni subdelegatione exclusa*). Extends `CIC c. 1308 §§1, 4` to *Superiori maiori*
  with an express anti-subdelegation guard while strictly preserving diocesan/eparchial
  bishop competence, the `ex iusta tantum et necessaria causa` threshold, local-superior
  exclusion, and `SAFE-TEMP-01/02`.
- **Proposal #30 (`AP-7.2` — `CCEO c. 721 §1` aligned with `CIC c. 962 §1`):**
  Harmonizes **`SAC-02`** by inserting the single express `c. 1495` validity term
  `valide` into `CCEO c. 721 §1` (*ut christifidelis sacramentali absolutione una simul
  pluribus data valide frui possit*), aligning explicit statutory invalidity of general
  absolution lacking resolution to confess grave sins individually with `CIC c. 962 §1`
  (*valide fruatur*), while strictly preserving all quarantined Eastern sacramental
  traditions (`SAC-04`: priest-only ordinary Baptism, Eastern presbyteral Chrismation,
  ordinary priestly blessing of the Oil of the Sick, reserved sins, and personal-law
  Eucharistic fast) and universal floors `SAFE-SAC-01/02`.

Every theorem uses pure Lean 4 standard library types with zero `sorry`, zero custom
`axiom`s, and zero `native_decide`.
-/

namespace CanonLaw.AmendmentDossierV5

open CanonLaw
open CanonLaw.FinalBooksBlindAudit

-- =============================================================================
-- SECTION 1: STRUCTURED PROPOSAL REGISTRY (PROPOSALS #29–#30 & 39 WEB LAGS)
-- =============================================================================

/-- Target universal legal instrument addressed by a Tier 7 proposal. -/
inductive TargetInstrumentV5 where
  | cic
  | cceo
  | cicAndCceo
  deriving DecidableEq, Repr

/-- Structured machine-readable record of a legislative amendment proposal in Tier 7
(`AP-7.1` and `AP-7.2`, Proposals `#29–#30`). -/
structure AmendmentProposalV5 where
  proposalNumber : Nat
  id : String
  instrument : TargetInstrumentV5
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

/-- Exact cumulative count of proposals prior to Tier 7 (`17 + 4 + 4 + 3 = 28`). -/
def priorProposalCount : Nat := 28

/-- Exact consolidated total legislative proposals across all seven tiers (`28 + 2 = 30`). -/
def totalProposalCount : Nat := 30

/-- Exact deduplicated count of live `vatican.va` web-edition lagging canons (`38` baseline
Part IV canons + `1` newly discovered 1998 *Ad Tuendam Fidem* Art. 3 lag on `CCEO c. 598 §2`
= **`39` unique canons across `19` checkpoints**: `10` CIC + `29` CCEO). -/
def deduplicatedWebLagCount : Nat := 39

/-- Complete list of the two Tier 7 Sacraments and Temporal Goods legislative amendment
proposals (`#29–#30`) with verbatim official Vatican Latin *Textus Vigens* and minimal
*Textus Emendatus Propositus*. -/
def proposalsV5 : List AmendmentProposalV5 :=
  [ { proposalNumber := 29
      id := "AP-7.1"
      instrument := .cic
      citation := "2022 CIC c. 1308 §§1, 4 (aligned with 2022 CCEO c. 1052 §§1, 5)"
      touchedCceoCanons := []
      textusVigens :=
        "Can. 1308 — § 1. Reductio onerum Missarum, ex iusta tantum et necessaria causa facienda, reservatur Episcopo dioecesano et supremo Moderatori instituti vitae consecratae vel societatis vitae apostolicae clericalium. ... § 4. Iisdem facultatibus, de quibus in §§ 2 et 3, gaudet supremus Moderator instituti vitae consecratae vel societatis vitae apostolicae clericalium."
      textusEmendatus :=
        "Can. 1308 — § 1. Reductio onerum Missarum, ex iusta tantum et necessaria causa facienda, reservatur Episcopo dioecesano et Superiori maiori instituti vitae consecratae vel societatis vitae apostolicae clericalium, omni subdelegatione exclusa. ... § 4. Iisdem facultatibus, de quibus in §§ 2 et 3, gaudet Superior maior instituti vitae consecratae vel societatis vitae apostolicae clericalium, omni subdelegatione exclusa."
      witnessTheoremCount := 1
      patchTheoremCount := 2 }
  , { proposalNumber := 30
      id := "AP-7.2"
      instrument := .cceo
      citation := "CCEO c. 721 §1 (aligned with CIC c. 962 §1 & CCEO c. 1495)"
      touchedCceoCanons := [721]
      textusVigens :=
        "Can. 721 - § 1. Ut christifidelis sacramentali absolutione una simul pluribus data frui possit, requiritur non solum, ut sit rite dispositus, sed etiam ut simul sibi proponat singillatim debito tempore confiteri peccata gravia, quae in praesens ita confiteri non potest."
      textusEmendatus :=
        "Can. 721 - § 1. Ut christifidelis sacramentali absolutione una simul pluribus data valide frui possit, requiritur non solum, ut sit rite dispositus, sed etiam ut simul sibi proponat singillatim debito tempore confiteri peccata gravia, quae in praesens ita confiteri non potest."
      witnessTheoremCount := 1
      patchTheoremCount := 2 }
  ]

/-- Exact inventory theorem: 2 new Tier 7 proposals (`#29–#30`, IDs `AP-7.1`..`AP-7.2`),
bringing the consolidated dossier from `28` to **`30` total legislative proposals** and
accounting for all **`39` deduplicated `vatican.va` web-edition lags** (`38 + 1` new
1998 *Ad Tuendam Fidem* Art. 3 lag `WL-19` on `CCEO c. 598 §2`). -/
theorem dossier_v5_exact_inventory :
    proposalsV5.length = 2 ∧
    priorProposalCount + proposalsV5.length = totalProposalCount ∧
    totalProposalCount = 30 ∧
    deduplicatedWebLagCount = 39 ∧
    38 + (finalBooksEditionCurrency.filter
      (fun x => x.isLaggingOnVaticanWeb && !x.alreadyTrackedIn38Ledger)).length =
      deduplicatedWebLagCount ∧
    proposalsV5.map (·.proposalNumber) = [29, 30] ∧
    proposalsV5.map (·.id) = ["AP-7.1", "AP-7.2"] := by
  decide

/-- Every Tier 7 proposal `#29–#30` carries non-empty verbatim Latin *Textus Vigens*
and *Textus Emendatus Propositus* strings that strictly differ (zero no-op drafts). -/
theorem dossier_v5_all_substantive_and_nonempty :
    ∀ p ∈ proposalsV5,
      p.textusVigens ≠ "" ∧
      p.textusEmendatus ≠ "" ∧
      p.textusVigens ≠ p.textusEmendatus := by
  intro p hp
  simp only [proposalsV5, List.mem_cons, List.not_mem_nil, or_false] at hp
  rcases hp with rfl | rfl <;> simp

/-- Zero-Overreach Safeguard: NONE of Proposals `#29–#30` modifies any canon in the
12-item preserved Eastern Catholic traditions exclusion ledger. -/
theorem dossier_v5_zero_overlap_with_preserved_eastern_traditions :
    preservedEasternTraditionCanons.length = 12 ∧
    proposalsV5.all (fun p =>
      p.touchedCceoCanons.all (fun cn =>
        !(preservedEasternTraditionCanons.any (fun et => decide (et = cn))))) = true := by
  decide

-- =============================================================================
-- SECTION 2: PROPOSAL #29 (AP-7.1) — 2022 CIC c. 1308 §§1, 4 SUPERIOR PATCH
-- =============================================================================

/-- Executable patched post-2022 *Competentias* Art. 9 Mass/Liturgy reduction competence
under **Proposal #29 (`AP-7.1`)**: aligns `2022 CIC c. 1308 §§1, 4` with `2022 CCEO
c. 1052 §§1, 5` by empowering any Major Superior (`Superiori maiori`, including provincial
major superiors, *omni subdelegatione exclusa*) of a clerical institute or society, while
strictly excluding local superiors and requiring a just and necessary cause. -/
def competentias2022ClericalReductionAuthorizedPatched29
    (_code : AuditCode) (level : ReligiousSuperiorLevel) (hasJustNecessaryCause : Bool) : Bool :=
  if !hasJustNecessaryCause then false
  else match level with
  | .supremeModerator | .provincialMajorSuperior => true
  | .localSuperior => false

/-- **Before-vs-After Repair Theorem for Proposal #29 (`AP-7.1`):**
Eliminates the `TEMP-02` residual post-2022 *Competentias* Art. 9 split for provincial
Major Superiors of clerical institutes, achieving exact parity between `2022 CIC c. 1308`
and `2022 CCEO c. 1052` while keeping Supreme Moderators authorized and local superiors
excluded. -/
theorem proposal29_repairs_competentias_2022_superior_split :
    -- Before patch (TEMP-02 residual post-2022 split)
    (competentias2022ClericalReductionAuthorized .cceo1990 .provincialMajorSuperior true = true ∧
     competentias2022ClericalReductionAuthorized .cic1983 .provincialMajorSuperior true = false) ∧
    -- After patch (exact dual-code parity for provincial Major Superiors & Supreme Moderators)
    (competentias2022ClericalReductionAuthorizedPatched29 .cic1983 .provincialMajorSuperior true = true ∧
     competentias2022ClericalReductionAuthorizedPatched29 .cceo1990 .provincialMajorSuperior true = true ∧
     competentias2022ClericalReductionAuthorizedPatched29 .cic1983 .supremeModerator true = true ∧
     competentias2022ClericalReductionAuthorizedPatched29 .cic1983 .localSuperior true = false) := by
  decide

/-- **Universal Dual-Code Mass-Reduction Parity & Safeguard Theorem for Proposal #29 (`AP-7.1`):**
Across ALL `AuditCode × ReligiousSuperiorLevel × Bool` states:
1. Patched `CIC c. 1308` and `CCEO c. 1052` agree identically.
2. `2022 CCEO c. 1052 §1` behavior is 100% preserved without regression.
3. Local superiors can NEVER reduce Mass/Divine Liturgy obligations, and reduction without
   a just and necessary cause (`hasJustNecessaryCause = false`) is ALWAYS unauthorized. -/
theorem proposal29_universal_mass_reduction_parity_and_safeguards
    (code : AuditCode) (level : ReligiousSuperiorLevel) (hasCause : Bool) :
    competentias2022ClericalReductionAuthorizedPatched29 .cic1983 level hasCause =
      competentias2022ClericalReductionAuthorizedPatched29 .cceo1990 level hasCause ∧
    competentias2022ClericalReductionAuthorizedPatched29 .cceo1990 level hasCause =
      competentias2022ClericalReductionAuthorized .cceo1990 level hasCause ∧
    competentias2022ClericalReductionAuthorizedPatched29 code .localSuperior hasCause = false ∧
    competentias2022ClericalReductionAuthorizedPatched29 code level false = false := by
  cases code <;> cases level <;> cases hasCause <;> decide

-- =============================================================================
-- SECTION 3: PROPOSAL #30 (AP-7.2) — CCEO c. 721 §1 EXPLICIT `valide` PATCH
-- =============================================================================

/-- Executable patched `CCEO c. 721 §1` explicit `c. 1495` invalidity predicate under
**Proposal #30 (`AP-7.2`)**: inserts explicit `valide` (*valide frui possit*), aligning
general absolution lacking resolution to confess grave sins individually with
`CIC c. 962 §1` (*valide fruatur*). -/
def cceo721GeneralAbsolutionExplicitInvalidPatched30 (hasResolution : Bool) : Bool :=
  !hasResolution

/-- **Before-vs-After Repair Theorem for Proposal #30 (`AP-7.2`):**
Eliminates the `SAC-02` explicit-invalidity wording asymmetry between `CIC c. 962 §1`
(`valide fruatur`) and `CCEO c. 721 §1` (`frui possit` → `valide frui possit`). -/
theorem proposal30_repairs_general_absolution_valide_omission :
    -- Before patch (SAC-02 wording split under CIC c. 10 / CCEO c. 1495)
    (cic962GeneralAbsolutionExplicitInvalid false = true ∧
     cceo721GeneralAbsolutionExplicitValideWord false = false) ∧
    -- After patch (explicit invalidity parity when resolution is absent)
    (cceo721GeneralAbsolutionExplicitInvalidPatched30 false = true ∧
     cceo721GeneralAbsolutionExplicitInvalidPatched30 false =
       cic962GeneralAbsolutionExplicitInvalid false ∧
     cceo721GeneralAbsolutionExplicitInvalidPatched30 true = false) := by
  decide

/-- **Universal General-Absolution Parity & Eastern-Tradition Preservation Theorem for
Proposal #30 (`AP-7.2`):**
1. For EVERY `hasResolution : Bool`, patched `CCEO c. 721 §1` matches `CIC c. 962 §1`
   identically.
2. Strictly preserves all quarantined authentic Eastern sacramental traditions (`SAC-04`:
   Eastern presbyteral Chrismation `CCEO cc. 694–696` and ordinary priestly blessing of
   the Oil of the Sick `CCEO c. 741`). -/
theorem proposal30_universal_general_absolution_parity_and_eastern_preservation
    (hasResolution : Bool) :
    cceo721GeneralAbsolutionExplicitInvalidPatched30 hasResolution =
      cic962GeneralAbsolutionExplicitInvalid hasResolution ∧
    cceoPresbyterChrismationValid true = true ∧
    cicPresbyterChrismationValid true false = false ∧
    cceoPresbyterOilBlessingLicit true = true ∧
    cicPresbyterOilBlessingLicit true false = false := by
  cases hasResolution <;> decide

-- =============================================================================
-- SECTION 4: UNIVERSAL PRESERVATION OF ALL SACRAMENTAL & TEMPORAL SAFETY FLOORS
-- =============================================================================

/-- **Combined Universal Safety-Floor Theorem (`Proposals #29–#30`):**
Both Tier 7 legislative amendments strictly preserve all quarantined Eastern sacramental
traditions (`SAC-04`) and all four universal sacramental and temporal safety floors
certified in `CanonLaw.FinalBooksBlindAudit`:
1. **`SAC-04` (`CCEO cc. 694–696, 741`):** Authentic Eastern presbyteral Chrismation and
   ordinary priestly oil blessing remain completely quarantined from harmonization.
2. **`SAFE-SAC-01` (`CIC cc. 966, 976, 977` ↔ `CCEO cc. 722, 725, 730`):** Accomplice
   absolution outside danger of death remains universally invalid; danger-of-death
   absolution by any priest remains universally valid across both Codes.
3. **`SAFE-SAC-02` (`CIC cc. 1003, 1012, 1024` ↔ `CCEO cc. 739, 744, 754`):** Anointing
   and Holy Orders core validity floors remain identically equivalent across both Codes.
4. **`SAFE-TEMP-01` (`CIC cc. 198–199` ↔ `CCEO cc. 1541–1542`):** Continuous good faith
   and 7-category imprescriptibility (including Mass / Divine Liturgy obligations) remain
   universally inviolable across all owner tiers and durations.
5. **`SAFE-TEMP-02` (`CIC cc. 1270, 1304 §1` ↔ `CCEO cc. 1019, 1048 §2`):** 100-year
   Apostolic See prescription, 30-year parish prescription, and written non-autonomous
   pious foundation acceptance validity remain identically equivalent across both Codes. -/
theorem v5_patches_preserve_sac04_and_all_sacramental_temporal_safety_floors
    (isPriest isAccomplice dangerOfDeath hasFaculty : Bool)
    (isPriestOrBishop isBishop recipBaptized recipMale : Bool)
    (code : AuditCode) (tier : EcclesiasticalOwnerTier) (elapsedYears : Nat)
    (continuousGoodFaith isImprescriptible writtenAuth : Bool) :
    -- SAC-04 quarantined Eastern sacramental traditions
    (cceoPresbyterChrismationValid true = true ∧
     cicPresbyterChrismationValid true false = false ∧
     cceoPresbyterOilBlessingLicit true = true ∧
     cicPresbyterOilBlessingLicit true false = false) ∧
    -- SAFE-SAC-01 penance validity & danger-of-death / accomplice floors
    (penanceAbsolutionValid .cic1983 isPriest isAccomplice dangerOfDeath hasFaculty =
      penanceAbsolutionValid .cceo1990 isPriest isAccomplice dangerOfDeath hasFaculty ∧
     (isAccomplice = true → dangerOfDeath = false →
       penanceAbsolutionValid .cic1983 isPriest isAccomplice dangerOfDeath hasFaculty = false ∧
       penanceAbsolutionValid .cceo1990 isPriest isAccomplice dangerOfDeath hasFaculty = false) ∧
     (isPriest = true → dangerOfDeath = true →
       penanceAbsolutionValid .cic1983 isPriest isAccomplice dangerOfDeath hasFaculty = true ∧
       penanceAbsolutionValid .cceo1990 isPriest isAccomplice dangerOfDeath hasFaculty = true)) ∧
    -- SAFE-SAC-02 anointing & holy orders validity floors
    (anointingValid .cic1983 isPriestOrBishop = anointingValid .cceo1990 isPriestOrBishop ∧
     holyOrdersValid .cic1983 isBishop recipBaptized recipMale =
       holyOrdersValid .cceo1990 isBishop recipBaptized recipMale) ∧
    -- SAFE-TEMP-01 continuous good faith & 7-category imprescriptibility
    (ecclesiasticalPrescriptionCompleted code tier false false elapsedYears = false ∧
     ecclesiasticalPrescriptionCompleted code tier true true elapsedYears = false) ∧
    -- SAFE-TEMP-02 100-yr Apostolic See, 30-yr parish & written foundation acceptance
    (ecclesiasticalPrescriptionCompleted .cic1983 .apostolicSee
       continuousGoodFaith isImprescriptible elapsedYears =
     ecclesiasticalPrescriptionCompleted .cceo1990 .apostolicSee
       continuousGoodFaith isImprescriptible elapsedYears ∧
     ecclesiasticalPrescriptionCompleted .cic1983 .parishOrOtherPublicJuridicPerson
       continuousGoodFaith isImprescriptible elapsedYears =
     ecclesiasticalPrescriptionCompleted .cceo1990 .parishOrOtherPublicJuridicPerson
       continuousGoodFaith isImprescriptible elapsedYears ∧
     piousFoundationAcceptanceValid .cic1983 writtenAuth =
       piousFoundationAcceptanceValid .cceo1990 writtenAuth) ∧
    -- Patched guards preserve local-superior bar and positive-resolution general absolution
    (competentias2022ClericalReductionAuthorizedPatched29 code .localSuperior true = false ∧
     cceo721GeneralAbsolutionExplicitInvalidPatched30 true = false) := by
  exact ⟨sac04_eastern_sacramental_traditions_quarantined,
         safe_sac01_penance_validity_and_seal_floor isPriest isAccomplice dangerOfDeath hasFaculty,
         safe_sac02_anointing_and_holy_orders_validity_floor
           isPriestOrBishop isBishop recipBaptized recipMale,
         safe_temp01_good_faith_and_imprescriptible_floor code tier elapsedYears,
         safe_temp02_apostolic_see_and_foundation_validity_floor
           continuousGoodFaith isImprescriptible writtenAuth elapsedYears,
         ⟨by cases code <;> rfl, rfl⟩⟩

end CanonLaw.AmendmentDossierV5
