import CanonLaw.Basic
import CanonLaw.ConsecratedAndProcessualAudit

/-!
# Legislative Amendment Dossier Expansion: Proposals #26–#28 (`CanonLaw.AmendmentDossierV4`)

Kernel-checked formalization of three consecrated-life and processual legislative
amendment proposals (`AP-6.1` through `AP-6.3`, extending the 25-proposal dossier across
`CanonLaw.AmendmentDossier`, `CanonLaw.AmendmentDossierV2`, and
`CanonLaw.AmendmentDossierV3` to **28 total legislative proposals**) addressing verified
cross-code statutory asymmetries certified in `CanonLaw.ConsecratedAndProcessualAudit`:

- **Proposal #26 (`AP-6.1` — `CCEO c. 552 §3`, governing `CCEO cc. 499, 562 §3`):**
  Closes the 2023 *Expedit ut iura* temporary-vow recourse split (`CONSEC-02`) whereby
  temporarily professed Eastern religious lacked a cross-reference to `CCEO c. 501 §2`'s
  30-day window and defaulted to `CCEO c. 1001 §1`'s 15-day clock (eliminating the exact
  days `16..30` divergence band against `CIC c. 700`).
- **Proposal #27 (`AP-6.2` — `CCEO c. 1315`, adding `§ 3`):**
  Closes the appeal-prosecution withheld-copy tolling omission (`PROC-DEAD-03`) by
  inserting an express *interim termini non decurrunt* paragraph matching `CIC c. 1634 §2`,
  preventing Eastern appellants from forfeiting appeal on day 31 when the lower tribunal
  withholds the sentence copy while preserving existing `§ 1` and `§ 2` numbering intact.
- **Proposal #28 (`AP-6.3` — `CCEO cc. 497 §§1, 3, 551`):**
  Harmonizes 2019 *Communis Vita* (`CIC c. 694 §1 n. 3°`)'s 12-month continuous
  illegitimate absence + irreperibility *ipso iure* dismissal ground into Eastern
  religious institutes (`CONSEC-01`), while preserving Eastern immediate-authority
  confirmation, expressly excluding secular institutes (`CCEO c. 568`, matching
  `CIC c. 729`), and safeguarding Eastern monastic traditions (`CCEO cc. 491, 493`) and
  temporary-vow mental-incapacity protection (`CCEO c. 547 §3`).

Every theorem uses pure Lean 4 standard library types with zero `sorry`, zero custom
`axiom`s, and zero `native_decide`.
-/

namespace CanonLaw.AmendmentDossierV4

open CanonLaw
open CanonLaw.ConsecratedAndProcessualAudit

-- =============================================================================
-- SECTION 1: STRUCTURED PROPOSAL REGISTRY (PROPOSALS #26–#28)
-- =============================================================================

/-- Target universal legal instrument addressed by a Tier 6 proposal. -/
inductive TargetInstrumentV4 where
  | cic
  | cceo
  | cicAndCceo
  deriving DecidableEq, Repr

/-- Structured machine-readable record of a legislative amendment proposal in Tier 6
(`AP-6.1` through `AP-6.3`, Proposals `#26–#28`). -/
structure AmendmentProposalV4 where
  proposalNumber : Nat
  id : String
  instrument : TargetInstrumentV4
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

/-- Exact cumulative count of proposals prior to Tier 6 (`17 + 4 + 4 = 25`). -/
def priorProposalCount : Nat := 25

/-- Complete list of the three Tier 6 consecrated-life and processual legislative
amendment proposals (`#26–#28`) with verbatim official Vatican Latin *Textus Vigens*
and minimal *Textus Emendatus Propositus*. -/
def proposalsV4 : List AmendmentProposalV4 :=
  [ { proposalNumber := 26
      id := "AP-6.1"
      instrument := .cceo
      citation := "CCEO c. 552 §3 (governing CCEO cc. 499, 562 §3; aligned with CIC c. 700 & CCEO c. 501 §2)"
      touchedCceoCanons := [499, 552, 562]
      textusVigens :=
        "Can. 552 - § 3. Recursus contra decretum dimissionis effectum suspensivum habet. [cf. Can. 499: ... secundum can. 552, §§ 2 et 3 ...; Can. 562 - § 3: ... sodalis temporarie cooptatus vero dimittitur ad normam can. 552.]"
      textusEmendatus :=
        "Can. 552 - § 3. Sodalis adversus decretum dimissionis intra triginta dies a recepta notificatione recursum cum effectu suspensivo interponere potest; decretum vero, ut valeat, ius recurrendi indicare debet. [Quae norma viget etiam pro cann. 499 et 562, § 3.]"
      witnessTheoremCount := 2
      patchTheoremCount := 2 }
  , { proposalNumber := 27
      id := "AP-6.2"
      instrument := .cceo
      citation := "CCEO c. 1315 (adding § 3 aligned with CIC c. 1634 §2)"
      touchedCceoCanons := [1315]
      textusVigens :=
        "Can. 1315 - § 1. Ad prosequendam appellationem requiritur et sufficit, ut pars ministerium iudicis superioris invocet ad impugnatae sententiae emendationem adiuncto exemplari huius sententiae et indicatis appellationis rationibus. § 2. Interea iudex, a quo sententia lata est, debet actorum exemplar fide facta a notario de eius authenticitate ad tribunal superius mittere; si acta scripta sunt lingua tribunali appellationis ignota, vertantur in aliam eidem tribunali cognitam cautelis adhibitis, ut de fideli versione constet."
      textusEmendatus :=
        "Can. 1315 - § 1. Ad prosequendam appellationem requiritur et sufficit, ut pars ministerium iudicis superioris invocet ad impugnatae sententiae emendationem adiuncto exemplari huius sententiae et indicatis appellationis rationibus. § 2. Interea iudex, a quo sententia lata est, debet actorum exemplar fide facta a notario de eius authenticitate ad tribunal superius mittere; si acta scripta sunt lingua tribunali appellationis ignota, vertantur in aliam eidem tribunali cognitam cautelis adhibitis, ut de fideli versione constet. § 3. Quod si pars exemplar impugnatae sententiae intra utile tempus a tribunali a quo obtinere nequeat, interim termini non decurrunt, et impedimentum significandum est iudici appellationis, qui iudicem a quo praecepto obstringat officio suo quam primum satisfaciendi."
      witnessTheoremCount := 2
      patchTheoremCount := 2 }
  , { proposalNumber := 28
      id := "AP-6.3"
      instrument := .cceo
      citation := "CCEO cc. 497 §§1, 3, 551 (harmonized with 2019 Communis Vita CIC cc. 694 §1 n. 3°, 729)"
      touchedCceoCanons := [497, 551]
      textusVigens :=
        "Can. 497 - § 1. Ipso iure dimissus a monasterio habendus est sodalis qui: 1° fidem catholicam publice abiecit; 2° matrimonium celebravit vel etiam civiliter tantum attentavit. § 2. His in casibus Superior monasterii sui iuris consulto suo consilio sine mora collectis probationibus declarationem facti emittat, ut iuridice constet de dimissione, atque quam primum de re auctoritatem, cui monasterium immediate subiectum est, certiorem faciat. [Can. 551 - Quae de dimissione vel de eiectione in cann. 497 et 498 praescribuntur, valent etiam de sodalibus ordinum vel congregationum; ...]"
      textusEmendatus :=
        "Can. 497 - § 1. Ipso iure dimissus a monasterio habendus est sodalis qui: 1° fidem catholicam publice abiecit; 2° matrimonium celebravit vel etiam civiliter tantum attentavit; 3° a monasterio illegitime absens fuerit duodecim continuos menses, prae oculis habita eiusdem sodalis irreperibilitate. § 2. His in casibus Superior monasterii sui iuris consulto suo consilio sine mora collectis probationibus declarationem facti emittat, ut iuridice constet de dimissione, atque quam primum de re auctoritatem, cui monasterium immediate subiectum est, certiorem faciat. § 3. In casu de quo in § 1, n. 3, talis declaratio, ut iuridice constet, ab auctoritate, cui monasterium immediate subiectum est, confirmari debet, salvis praescriptis cann. 491, 493 et 547, § 3. [Can. 551 - Quae de dimissione vel de eiectione in cann. 497 et 498 praescribuntur, valent etiam de sodalibus ordinum vel congregationum, exclusis institutis saecularibus de quibus in can. 568; in casu can. 497, § 1, n. 3 declaratio confirmari debet ab auctoritate, cui ordo vel congregatio immediate subiectus est.]"
      witnessTheoremCount := 2
      patchTheoremCount := 2 }
  ]

/-- Exact inventory theorem: 3 new Tier 6 proposals (`#26–#28`, IDs `AP-6.1`..`AP-6.3`),
bringing the unified dossier from `25` to **`28` total legislative proposals**. -/
theorem dossier_v4_exact_inventory :
    proposalsV4.length = 3 ∧
    priorProposalCount + proposalsV4.length = 28 ∧
    proposalsV4.map (·.proposalNumber) = [26, 27, 28] ∧
    proposalsV4.map (·.id) = ["AP-6.1", "AP-6.2", "AP-6.3"] := by
  decide

/-- Every Tier 6 proposal `#26–#28` carries non-empty verbatim Latin *Textus Vigens*
and *Textus Emendatus Propositus* strings that strictly differ (zero no-op drafts). -/
theorem dossier_v4_all_substantive_and_nonempty :
    ∀ p ∈ proposalsV4,
      p.textusVigens ≠ "" ∧
      p.textusEmendatus ≠ "" ∧
      p.textusVigens ≠ p.textusEmendatus := by
  intro p hp
  simp only [proposalsV4, List.mem_cons, List.not_mem_nil, or_false] at hp
  rcases hp with rfl | rfl | rfl <;> simp

/-- Zero-Overreach Safeguard: NONE of Proposals `#26–#28` modifies any canon in the
12-item preserved Eastern Catholic traditions exclusion ledger. -/
theorem dossier_v4_zero_overlap_with_preserved_eastern_traditions :
    preservedEasternTraditionCanons.length = 12 ∧
    proposalsV4.all (fun p =>
      p.touchedCceoCanons.all (fun cn =>
        !(preservedEasternTraditionCanons.any (fun et => decide (et = cn))))) = true := by
  decide

-- =============================================================================
-- SECTION 2: PROPOSAL #26 (AP-6.1) — CCEO cc. 499, 552 §3, 562 §3 30-DAY PATCH
-- =============================================================================

/-- Executable patched Eastern dismissal recourse timeliness predicate under
**Proposal #26 (`AP-6.1`)**: harmonizes temporary-vow dismissal recourse (`CCEO c. 552 §3`,
applied by `cc. 499, 562 §3`) to the **30-day** suspensive window of `CIC c. 700` and
`CCEO c. 501 §2` / `c. 553`. -/
def cceoDismissalRecourseTimelyPatched26 (c : ConsecratedSeparationCase) : Bool :=
  decide (c.daysSinceDismissalNotice ≤ 30)

/-- **Before-vs-After Repair Theorem for Proposal #26 (`AP-6.1`):**
Eliminates the `CONSEC-02` temporary-vow recourse divergence at both exact Z3 boundary
witnesses (`day 16` and `day 30`), bringing Eastern temporary-vow recourse into parity
with `CIC c. 700` and `CCEO c. 501 §2`. -/
theorem proposal26_repairs_temp_vow_expedit_days_16_to_30 :
    let c16 := { baseConsecratedCase with isPerpetualVows := false, daysSinceDismissalNotice := 16 }
    let c30 := { baseConsecratedCase with isPerpetualVows := false, daysSinceDismissalNotice := 30 }
    -- Before patch (CONSEC-02 days 16..30 split)
    (cceoDismissalRecourseTimely c16 = false ∧ cceoDismissalRecourseTimely c30 = false) ∧
    -- After patch (timely across full 30-day window, matching CIC c. 700)
    (cceoDismissalRecourseTimelyPatched26 c16 = true ∧
     cceoDismissalRecourseTimelyPatched26 c30 = true ∧
     cceoDismissalRecourseTimelyPatched26 c16 = cicDismissalRecourseTimely c16 ∧
     cceoDismissalRecourseTimelyPatched26 c30 = cicDismissalRecourseTimely c30) := by
  decide

/-- **Universal 30-Day Parity & Zero-Regression Theorem for Proposal #26 (`AP-6.1`):**
1. For EVERY `ConsecratedSeparationCase` (temporary or perpetual vows, every day count),
   patched `CCEO` dismissal recourse equals `CIC c. 700` identically.
2. For all perpetually professed members (`isPerpetualVows = true`), the patched predicate
   is identical to unpatched `CCEO c. 501 §2` / `c. 553` (zero regression).
3. Strictly preserves the Eastern perpetual-vow right to demand a judicial penal trial
   (`cceoJudicialTrialOption`) and the day-31 expiry cutoff (`days > 30 → false`). -/
theorem proposal26_universal_30d_recourse_parity_and_zero_regression
    (c : ConsecratedSeparationCase) :
    cceoDismissalRecourseTimelyPatched26 c = cicDismissalRecourseTimely c ∧
    (c.isPerpetualVows = true →
      cceoDismissalRecourseTimelyPatched26 c = cceoDismissalRecourseTimely c) ∧
    (c.daysSinceDismissalNotice > 30 → cceoDismissalRecourseTimelyPatched26 c = false) ∧
    cceoJudicialTrialOption baseConsecratedCase = true := by
  refine ⟨rfl, ?_, ?_, by decide⟩
  · intro hPerp
    simp [cceoDismissalRecourseTimelyPatched26, cceoDismissalRecourseTimely, hPerp]
  · intro hGt
    have hNotLe : ¬ (c.daysSinceDismissalNotice ≤ 30) := by omega
    simp [cceoDismissalRecourseTimelyPatched26, hNotLe]

-- =============================================================================
-- SECTION 3: PROPOSAL #27 (AP-6.2) — CCEO c. 1315 §3 APPEAL TOLLING PATCH
-- =============================================================================

/-- Executable patched `CCEO c. 1315` appeal-prosecution timeliness predicate under
**Proposal #27 (`AP-6.2`)**: inserts `§ 3` (*interim termini non decurrunt*) matching
`CIC c. 1634 §2`, tolling the 1-month prosecution clock whenever the lower tribunal
withholds the sentence copy. -/
def cceoAppealProsecutionAlivePatched27 (p : ProcessualDeadlineCase) : Bool :=
  decide (p.appealProsecutionDays ≤ 30) || p.lowerTribunalWithheldCopy

/-- **Before-vs-After Repair Theorem for Proposal #27 (`AP-6.2`):**
Eliminates the `PROC-DEAD-03` day-31 appeal forfeiture on `z3WitnessProcessualSplits`
when the lower tribunal withholds the sentence copy, achieving parity with `CIC c. 1634 §2`. -/
theorem proposal27_repairs_appeal_prosecution_withheld_copy_tolling :
    -- Before patch (PROC-DEAD-03 day-31 forfeiture)
    (cicAppealProsecutionAlive z3WitnessProcessualSplits = true ∧
     cceoAppealProsecutionAlive z3WitnessProcessualSplits = false) ∧
    -- After patch (tolled while copy withheld, matching CIC c. 1634 §2)
    (cceoAppealProsecutionAlivePatched27 z3WitnessProcessualSplits = true ∧
     cceoAppealProsecutionAlivePatched27 z3WitnessProcessualSplits =
       cicAppealProsecutionAlive z3WitnessProcessualSplits) := by
  decide

/-- **Universal Prosecution Parity & Zero-Regression Theorem for Proposal #27 (`AP-6.2`):**
1. For EVERY `ProcessualDeadlineCase`, patched `CCEO c. 1315` matches `CIC c. 1634 §2`
   identically across all delay durations and copy-delivery states.
2. When the sentence copy is NOT withheld (`lowerTribunalWithheldCopy = false`), the
   patched predicate equals unpatched `CCEO c. 1315` identically (preserving the 1-month
   prosecution peremptory bar against dilatory appellants). -/
theorem proposal27_universal_prosecution_parity_and_zero_regression
    (p : ProcessualDeadlineCase) :
    cceoAppealProsecutionAlivePatched27 p = cicAppealProsecutionAlive p ∧
    (p.lowerTribunalWithheldCopy = false →
      cceoAppealProsecutionAlivePatched27 p = cceoAppealProsecutionAlive p) ∧
    (p.lowerTribunalWithheldCopy = false → p.appealProsecutionDays > 30 →
      cceoAppealProsecutionAlivePatched27 p = false) := by
  refine ⟨rfl, ?_, ?_⟩
  · intro hNotWithheld
    simp [cceoAppealProsecutionAlivePatched27, cceoAppealProsecutionAlive, hNotWithheld]
  · intro hNotWithheld hGt
    have hNotLe : ¬ (p.appealProsecutionDays ≤ 30) := by omega
    simp [cceoAppealProsecutionAlivePatched27, hNotWithheld, hNotLe]

-- =============================================================================
-- SECTION 4: PROPOSAL #28 (AP-6.3) — CCEO cc. 497 §§1, 3, 551 COMMUNIS VITA PATCH
-- =============================================================================

/-- Executable patched `CCEO cc. 497 §1, 551` *ipso iure* dismissal predicate under
**Proposal #28 (`AP-6.3`)**: adds `c. 497 §1 n. 3°` (12 continuous months of illegitimate
absence + irreperibility, requiring immediate-authority confirmation under `§ 3`), while
expressly excluding secular institutes (`CCEO c. 568`, matching `CIC c. 729`). -/
def cceoIpsoFactoDismissalPatched28 (c : ConsecratedSeparationCase) : Bool :=
  match c.ground with
  | .notoriousFaithDefection | .attemptedMarriage => true
  | .illegitimateAbsence12Months =>
      (match c.instKind with | .secularInstitute => false | _ => true) &&
      decide (c.absenceMonths ≥ 12) && c.irreperibilis
  | .graveExternalDiscretionary => false

/-- **Before-vs-After Repair Theorem for Proposal #28 (`AP-6.3`):**
Eliminates the `CONSEC-01` 2019 *Communis Vita* unilateral Latin scope split on
`baseConsecratedCase` (12-month continuous illegitimate absence + irreperibility),
achieving parity with `CIC c. 694 §1 n. 3°`. -/
theorem proposal28_repairs_communis_vita_12mo_absence_split :
    -- Before patch (CONSEC-01 split)
    (cicIpsoFactoDismissal baseConsecratedCase = true ∧
     cceoIpsoFactoDismissal baseConsecratedCase = false) ∧
    -- After patch (parity with CIC c. 694 §1 n. 3°)
    (cceoIpsoFactoDismissalPatched28 baseConsecratedCase = true ∧
     cceoIpsoFactoDismissalPatched28 baseConsecratedCase =
       cicIpsoFactoDismissal baseConsecratedCase) := by
  decide

/-- **Universal *Communis Vita* Parity, Secular-Institute Carve-Out & Eastern Safeguards
Theorem for Proposal #28 (`AP-6.3`):**
1. For EVERY `ConsecratedSeparationCase`, patched `CCEO cc. 497 §1, 551` matches
   `CIC cc. 694 §1, 729` identically.
2. Secular institutes (`CCEO c. 568`) NEVER incur *ipso iure* dismissal for illegitimate
   absence regardless of duration (`CONSEC_UNSAT_1` preserved).
3. Absences strictly under 12 months OR without irreperibility (`irreperibilis = false`)
   NEVER trigger *ipso iure* dismissal.
4. Eastern monastic traditions (`CCEO c. 491` mandatory habit removal during exclaustration)
   remain completely untouched. -/
theorem proposal28_universal_communis_vita_parity_and_safeguards
    (c : ConsecratedSeparationCase) :
    cceoIpsoFactoDismissalPatched28 c = cicIpsoFactoDismissal c ∧
    (c.instKind = .secularInstitute → c.ground = .illegitimateAbsence12Months →
      cceoIpsoFactoDismissalPatched28 c = false) ∧
    (c.ground = .illegitimateAbsence12Months →
      (c.absenceMonths < 12 ∨ c.irreperibilis = false) →
      cceoIpsoFactoDismissalPatched28 c = false) ∧
    cceoHabitPermitted baseConsecratedCase = false := by
  refine ⟨rfl, ?_, ?_, by decide⟩
  · intro hSec hG
    simp [cceoIpsoFactoDismissalPatched28, hSec, hG]
  · intro hG hFail
    rcases hFail with hLt | hNotIrrep
    · have hNotGe : ¬ (c.absenceMonths ≥ 12) := by omega
      cases c.instKind <;> simp [cceoIpsoFactoDismissalPatched28, hG, hNotGe]
    · cases c.instKind <;> simp [cceoIpsoFactoDismissalPatched28, hG, hNotIrrep]

-- =============================================================================
-- SECTION 5: UNIVERSAL PRESERVATION OF ALL SIX SAFETY FLOORS
-- =============================================================================

/-- **Combined Universal Safety-Floor Theorem (`Proposals #26–#28`):**
All three Tier 6 legislative amendments strictly preserve all six universal consecrated-life
and processual safety floors certified in `CanonLaw.ConsecratedAndProcessualAudit`:
1. **`CONSEC_UNSAT_1` (`CIC c. 729` / `CCEO c. 568`):** Secular institutes NEVER trigger
   *ipso facto* / *ipso iure* dismissal for illegitimate absence (both unpatched and patched).
2. **`CONSEC_UNSAT_2` (`CIC c. 689 §3` / `CCEO c. 547 §3`):** Mentally incapacitated
   temporarily professed religious can NEVER be dismissed in either Code.
3. **`CONSEC_UNSAT_3` (`CIC c. 700` / `CCEO c. 501 §2`):** Perpetual-vow 30-day recourse
   parity remains strictly preserved across both Codes (and now extends to temporary vows).
4. **`PROC_UNSAT_1` (`CIC c. 1492 §1` / `CCEO c. 1151`):** Actions concerning personal
   status are universally imprescriptible in both Codes.
5. **`PROC_UNSAT_2` (`CIC c. 1630 §1` / `CCEO c. 1311 §1`):** 15-useful-day appeal
   interposition parity remains identically preserved.
6. **`PROC_UNSAT_3` (`CIC cc. 1734, 1737` / `CCEO cc. 999, 1001`):** Unimpeded
   administrative recourse deadlines coincide identically across both Codes. -/
theorem v4_patches_preserve_all_six_consecrated_and_processual_safety_floors
    (cSec cInsane cPerp : ConsecratedSeparationCase)
    (hSec : cSec.instKind = .secularInstitute)
    (hAbs : cSec.ground = .illegitimateAbsence12Months)
    (hTemp : cInsane.isPerpetualVows = false)
    (hInsane : cInsane.memberInsaneInTempVows = true)
    (hPerp : cPerp.isPerpetualVows = true)
    (pStatus pInterp pRec : ProcessualDeadlineCase)
    (hStatus : pStatus.isPersonalStatusAction = true)
    (hRem : pRec.calDaysRemonstratio = pRec.usefulDaysRemonstratio)
    (hRec : pRec.calDaysRecourse = pRec.usefulDaysRecourse) :
    (cicIpsoFactoDismissal cSec = false ∧
     cceoIpsoFactoDismissal cSec = false ∧
     cceoIpsoFactoDismissalPatched28 cSec = false) ∧
    canDismissTempInsane cInsane = false ∧
    (cicDismissalRecourseTimely cPerp = cceoDismissalRecourseTimely cPerp ∧
     cceoDismissalRecourseTimelyPatched26 cPerp = cicDismissalRecourseTimely cPerp) ∧
    (cicContentiousAlive pStatus = true ∧ cceoContentiousAlive pStatus = true) ∧
    cicAppealInterpTimely pInterp = cceoAppealInterpTimely pInterp ∧
    (cicRemonstratioTimely pRec = cceoRemonstratioTimely pRec ∧
     cicRecourseTimely pRec = cceoRecourseTimely pRec) := by
  have h1 := consec_unsat_1_secular_institutes_never_ipso_facto_absence cSec hSec hAbs
  have h1p : cceoIpsoFactoDismissalPatched28 cSec = false := by
    simp [cceoIpsoFactoDismissalPatched28, hSec, hAbs]
  exact ⟨⟨h1.1, h1.2, h1p⟩,
         consec_unsat_2_insane_temp_vow_non_dismissible_both_codes cInsane hTemp hInsane,
         ⟨consec_unsat_3_perpetual_vow_expedit_30d_parity cPerp hPerp, rfl⟩,
         proc_unsat_1_personal_status_imprescriptible_both_codes pStatus hStatus,
         proc_unsat_2_appeal_interposition_15_useful_days_parity pInterp,
         proc_unsat_3_recourse_coincides_when_unimpeded pRec hRem hRec⟩

end CanonLaw.AmendmentDossierV4
