import CanonLaw.Basic

/-!
# Book VI Extended: Penal Lawmaking, Accomplices, Censure Effects, Prescription & Remaining Particular Delicts (`CanonLaw.PenalProcedureAndDelicts`)

Formalization of the remaining subsystems of the **2021 Revised Book VI** of the
1983 Code of Canon Law (*Codex Iuris Canonici*, *Pascite Gregem Dei*, promulgated
May 23, 2021; effective December 8, 2021), complementing `CanonLaw.Penal`:

1. **Penal Lawmaking, *Lex Mitior*, Precepts & Restrictions (cc. 1313–1320):**
   - *Lex mitior* upon change of penal law (c. 1313 §1) and immediate lapse when a
     later law removes a law or penalty (c. 1313 §2).
   - Particular legislator barred from establishing dismissal from the clerical state
     (c. 1317).
   - Strict limits on *latae sententiae* penalties and censures / excommunication (c. 1318).
   - Penal precept barred from establishing perpetual expiatory penalties (c. 1319 §1)
     and required thorough consideration (c. 1319 §2).
   - Local Ordinary's penal authority over religious only in matters subject to him (c. 1320).
2. **Aggravating Circumstances, Attempted Delicts & Accomplices (cc. 1326–1329):**
   - All 4 mandatory aggravating grounds of 2021 c. 1326 §1 nn. 1°–4°, additional
     penalties on *latae sententiae* (§2), and discretionary becoming obligatory (§3).
   - Attempted / frustrated delicts (c. 1328 §§1–2): not bound by consummated penalty
     unless expressly provided (§1); spontaneous desistance vs. grave scandal/damage (§2).
   - Accomplices / co-delinquents (c. 1329 §§1–2): *ferendae sententiae* equal or lesser
     penalties (§1); unnamed accomplices incur *latae sententiae* ONLY IF the delict
     could not have been committed without their assistance AND the penalty can affect
     them (§2).
3. **Exact Effects of Censures — Undeclared vs. Imposed/Declared (cc. 1331–1335):**
   - Excommunication (c. 1331 §§1–2): undeclared renders governance/liturgy/office acts
     *valid yet illicit*; once imposed or declared, acts of governance are **INVALID**
     (§2 n. 2°), acquiring dignities/offices is **INVALID** (§2 n. 4°), and the offender
     must be repelled from liturgical ministries (§2 n. 1°).
   - Interdict (c. 1332 §§1–2): bars liturgy and sacraments like c. 1331 §1 nn. 1°–4°,
     but does **NOT** restrict or invalidate acts of governance or office-holding.
   - Suspension (c. 1333 §§1–3): affects **clerics only** (§1); invalidates acts of
     governance ONLY after a sentence/decree if expressly established (§2).
   - Suspension of prohibitions (c. 1335 §2): lifted in danger of death (even for
     declared censures) and upon a faithful's just-cause request (for undeclared
     *latae sententiae* censures only).
4. **Prescription (Statute of Limitations) of Criminal Actions (2021 c. 1362 §§1–3):**
   - Standard **3 years** (c. 1362 §1).
   - **7 years** (2021 c. 1362 §1 n. 2°): exact 8 listed canons — cc. 1376, 1377, 1378,
     1393 §1, 1394, 1395, 1397, 1398 §2.
   - **20 years** for c. 1398 §1 (abuse of minors/vulnerable persons), computed from the
     day the minor completes age **18** (c. 1362 §1 n. 2°, §2 & *SST* Art. 8 §2).
   - DDF special norms and derogation (c. 1362 §1 n. 1°); suspension of prescription for
     up to **3 years** upon judicial summons (c. 1723) or extrajudicial notification
     (c. 1720 n. 1°) under c. 1362 §3.
5. **Remaining 2021 Book VI Particular Delicts (cc. 1366–1395) & Book V → Book VI Bridge:**
   - Verified 2021 canon numbers (with pre-2021 renumbering notes):
     c. 1366 (appeal from Pope to Council; pre-2021 c. 1372),
     c. 1367 (parents handing children to non-Catholic religion; pre-2021 c. 1366),
     c. 1368 (public blasphemy / harming morals; pre-2021 c. 1369),
     c. 1369 (profanation of sacred object; pre-2021 c. 1376),
     c. 1371 §3 (perjury before ecclesiastical authority; pre-2021 c. 1368),
     c. 1376 §§1–2 (theft, unlawful alienation without required permission [Book V → Book VI
       bridge; pre-2021 c. 1377], and grave negligence in administering ecclesiastical goods),
     c. 1377 §1 (bribery in ecclesiastical office; pre-2021 c. 1386),
     c. 1379 §1 nn. 1°–2° (simulation of Eucharist / Penance: *latae sententiae* interdict,
       plus *latae sententiae* suspension for a cleric; pre-2021 c. 1378 §2),
     c. 1380 (simony in sacraments),
     c. 1385 (solicitation in confession; pre-2021 c. 1387),
     c. 1386 §3 (recording/divulging confession by technical means; newly codified 2021),
     c. 1390 §1 (false denunciation of solicitation: *latae sententiae* interdict + cleric
       suspension),
     c. 1393 §1 (cleric/religious unlawful trade or business),
     c. 1394 §§1–2 (cleric attempting marriage: *latae sententiae* suspension; non-clerical
       perpetual religious attempting marriage: *latae sententiae* interdict),
     c. 1395 §§1–3 (clerical concubinage, public or coerced 6th commandment offense).
-/

namespace CanonLaw.PenalProcedureAndDelicts

open CanonLaw

/-! ## Section 1: Penal Lawmaking, *Lex Mitior*, Precepts & Restrictions (cc. 1313–1320) -/

/-- Local mode of incurring a penalty (c. 1314). -/
inductive IncurrenceMode where
  | ferendaeSententiae
  | lataeSententiae
  deriving DecidableEq, Repr, BEq

/-- Abstract specification of a penal provision for comparing severity under c. 1313
(*lex mitior*) and validating legislative/precept enactments under cc. 1315–1319. -/
structure PenalProvision where
  /-- Whether the act remains punishable at all (`false` = abolished / decriminalized). -/
  punishable : Bool
  /-- Mode of incurrence (c. 1314). -/
  mode : IncurrenceMode
  /-- Ordinal severity rank (`0` = none, larger = harsher). -/
  severityRank : Nat
  /-- Whether the penalty is a perpetual expiatory penalty (barred in precepts, c. 1319 §1). -/
  isPerpetualExpiatory : Bool := false
  /-- Whether the penalty is dismissal from the clerical state (barred for lower legislators
  under c. 1317 and in precepts under c. 1319 §1). -/
  isDismissalFromClericalState : Bool := false
  /-- Whether the penalty is a censure (c. 1318: greatest moderation, special gravity). -/
  isCensure : Bool := false
  /-- Whether the penalty is excommunication (c. 1318: highest moderation). -/
  isExcommunication : Bool := false
  deriving DecidableEq, Repr, BEq

namespace PenalProvision

/-- Effective numerical harshness used for *lex mitior* comparison (c. 1313 §§1–2):
an abolished provision has harshness `0`; otherwise `2 * (severityRank + 1)` plus `1`
if *latae sententiae* (since automatic incurrence is strictly more burdensome than
*ferendae sententiae* at equal severity). -/
def harshnessScore (p : PenalProvision) : Nat :=
  if !p.punishable then
    0
  else
    2 * (p.severityRank + 1) + (match p.mode with | .ferendaeSententiae => 0 | .lataeSententiae => 1)

/-- Returns `true` iff `p1` is strictly more favorable to the offender than `p2` (c. 1313 §1). -/
def isMoreFavorableThan (p1 p2 : PenalProvision) : Bool :=
  decide (p1.harshnessScore < p2.harshnessScore)

theorem abolished_has_zero_harshness (p : PenalProvision) (h : p.punishable = false) :
    p.harshnessScore = 0 := by
  simp [harshnessScore, h]

theorem punishable_has_positive_harshness (p : PenalProvision) (h : p.punishable = true) :
    0 < p.harshnessScore := by
  unfold harshnessScore
  cases p.mode <;> simp [h] <;> omega

end PenalProvision

/-- **Canon 1313 §§1–2 (*Lex Mitior*)**: Given the penal law in force at the commission
of a delict (`atCommission`) and a subsequent law (`laterLaw`), selects the law to apply:
- If `laterLaw` abolishes the law or penalty (`laterLaw.punishable = false`), the penalty
  immediately lapses and `laterLaw` applies (c. 1313 §2).
- Otherwise, if `laterLaw` is more favorable to the offender, `laterLaw` applies; if
  `laterLaw` is harsher or equal, `atCommission` applies (c. 1313 §1). -/
def applicableLawAfterChange (atCommission laterLaw : PenalProvision) : PenalProvision :=
  if !laterLaw.punishable then
    laterLaw
  else if laterLaw.isMoreFavorableThan atCommission then
    laterLaw
  else
    atCommission

/-- Returns `true` iff the penalty immediately lapses because the later law removed the
law or at least the penalty (c. 1313 §2). -/
def penaltyLapsesOnChange (atCommission laterLaw : PenalProvision) : Bool :=
  !(applicableLawAfterChange atCommission laterLaw).punishable

/-- **Canon 1313 §1 (*Lex Mitior* Lower Bound — Never Harsher Than Commission Law)**:
A subsequent change of law can NEVER subject an offender to a harsher penalty than the
law in force when the delict was committed. -/
theorem lex_mitior_never_harsher_than_commission (atComm later : PenalProvision) :
    (applicableLawAfterChange atComm later).harshnessScore ≤ atComm.harshnessScore := by
  unfold applicableLawAfterChange
  by_cases hAbol : later.punishable = false
  · simp [hAbol, PenalProvision.abolished_has_zero_harshness later hAbol]
  · simp only [Bool.not_eq_false] at hAbol
    simp only [hAbol, Bool.not_true, Bool.false_eq_true, ↓reduceIte]
    by_cases hFav : later.isMoreFavorableThan atComm = true
    · simp only [hFav, ↓reduceIte]
      simp only [PenalProvision.isMoreFavorableThan, decide_eq_true_eq] at hFav
      exact Nat.le_of_lt hFav
    · simp [hFav]

/-- **Canon 1313 §1 (*Lex Mitior* Lower Bound — Never Harsher Than Later Law)**:
Nor is the offender subjected to a harsher penalty than the new law if the new law is milder. -/
theorem lex_mitior_never_harsher_than_later (atComm later : PenalProvision) :
    (applicableLawAfterChange atComm later).harshnessScore ≤ later.harshnessScore := by
  unfold applicableLawAfterChange
  by_cases hAbol : later.punishable = false
  · simp [hAbol]
  · simp only [Bool.not_eq_false] at hAbol
    simp only [hAbol, Bool.not_true, Bool.false_eq_true, ↓reduceIte]
    by_cases hFav : later.isMoreFavorableThan atComm = true
    · simp [hFav]
    · simp only [hFav, Bool.false_eq_true, ↓reduceIte]
      simp only [PenalProvision.isMoreFavorableThan, decide_eq_true_eq] at hFav
      exact Nat.le_of_not_lt hFav

/-- **Canon 1313 §1 (*Lex Mitior* Exact Characterization)**:
The resulting harshness is always `min atComm.harshnessScore later.harshnessScore`. -/
theorem lex_mitior_eq_min_harshness (atComm later : PenalProvision) :
    (applicableLawAfterChange atComm later).harshnessScore =
      min atComm.harshnessScore later.harshnessScore := by
  have h1 := lex_mitior_never_harsher_than_commission atComm later
  have h2 := lex_mitior_never_harsher_than_later atComm later
  unfold applicableLawAfterChange at h1 h2 ⊢
  by_cases hAbol : later.punishable = false
  · simp [hAbol, PenalProvision.abolished_has_zero_harshness later hAbol]
  · simp only [Bool.not_eq_false] at hAbol
    simp only [hAbol, Bool.not_true, Bool.false_eq_true, ↓reduceIte] at h1 h2 ⊢
    by_cases hFav : later.isMoreFavorableThan atComm = true
    · simp only [hFav, ↓reduceIte]
      simp only [PenalProvision.isMoreFavorableThan, decide_eq_true_eq] at hFav
      omega
    · simp only [hFav, Bool.false_eq_true, ↓reduceIte]
      simp only [PenalProvision.isMoreFavorableThan, decide_eq_true_eq] at hFav
      omega

/-- **Canon 1313 §1 (No Retroactive Aggravation)**:
If a later law increases the severity of a punishable offense, the milder law in force
at commission remains applicable. -/
theorem lex_mitior_blocks_retroactive_aggravation (atComm later : PenalProvision)
    (hLaterPun : later.punishable = true)
    (hHarsher : atComm.harshnessScore ≤ later.harshnessScore) :
    applicableLawAfterChange atComm later = atComm := by
  have hNotFav : later.isMoreFavorableThan atComm = false := by
    simp only [PenalProvision.isMoreFavorableThan, decide_eq_false_iff_not]
    omega
  simp [applicableLawAfterChange, hLaterPun, hNotFav]

/-- **Canon 1313 §1 (*Ferendae Sententiae* Preferred Over *Latae Sententiae* at Equal Severity)**:
When a later law changes a penalty of equal severity from *latae sententiae* to
*ferendae sententiae*, the later (more favorable) law applies. -/
theorem lex_mitior_prefers_ferendae_over_latae_at_equal_severity (rank : Nat)
    (atComm later : PenalProvision)
    (hP1 : atComm.punishable = true) (hP2 : later.punishable = true)
    (hR1 : atComm.severityRank = rank) (hR2 : later.severityRank = rank)
    (hM1 : atComm.mode = .lataeSententiae) (hM2 : later.mode = .ferendaeSententiae) :
    applicableLawAfterChange atComm later = later := by
  have hFav : later.isMoreFavorableThan atComm = true := by
    simp only [PenalProvision.isMoreFavorableThan, PenalProvision.harshnessScore,
      hP1, hP2, hR1, hR2, hM1, hM2, Bool.not_true, Bool.false_eq_true, ↓reduceIte,
      decide_eq_true_eq]
    omega
  simp [applicableLawAfterChange, hP2, hFav]

/-- **Canon 1313 §2 (Immediate Lapse Upon Abolition)**:
If a later law removes the law or at least the penalty (`laterLaw.punishable = false`),
the penalty immediately lapses regardless of how harsh the earlier law was. -/
theorem later_law_abolishing_penalty_causes_immediate_lapse (atComm later : PenalProvision)
    (hAbol : later.punishable = false) :
    penaltyLapsesOnChange atComm later = true := by
  simp [penaltyLapsesOnChange, applicableLawAfterChange, hAbol]

/-- Kind of penal legal instrument (cc. 1315–1319). -/
inductive PenalInstrumentKind where
  /-- Universal penal law enacted by the supreme legislator (Apostolic See / Ecumenical Council). -/
  | universalLaw
  /-- Particular penal law enacted by a lower legislator (e.g., Diocesan Bishop, c. 1315). -/
  | particularLaw
  /-- Singular penal precept issued by executive governance power in the external forum (c. 1319). -/
  | penalPrecept
  deriving DecidableEq, Repr, BEq

/-- Proposal to establish a penalty via law or penal precept (cc. 1315–1319). -/
structure PenalEnactmentProposal where
  instrument : PenalInstrumentKind
  authority : AuthorityLevel
  penalty : PenalProvision
  /-- c. 1317: Penalty is truly necessary to provide more suitably for ecclesiastical discipline. -/
  trulyNecessaryForDiscipline : Bool
  /-- c. 1318: For *latae sententiae*, delict is outstanding/malicious and either more grave by
  reason of scandal or cannot be effectively punished by *ferendae sententiae* penalties. -/
  meetsLataeSententiaeThreshold : Bool
  /-- c. 1318: For censures (especially excommunication), offense is of special gravity. -/
  offenseOfSpecialGravity : Bool
  /-- c. 1319 §2: Matter has been thoroughly considered before issuing a penal precept. -/
  matterThoroughlyConsidered : Bool
  /-- c. 1319 §1: Penalty threatened by precept is a determined penalty. -/
  isDeterminedPenalty : Bool := true
  deriving DecidableEq, Repr, BEq

/-- Evaluates validity and liceity of establishing a penal law or penal precept
under 2021 revised Book VI cc. 1315–1319:
- **Validity barriers**:
  * Universal law requires `apostolicSee`; particular law requires `diocesanBishop` or higher;
    penal precept requires `localOrdinary` or higher (external-forum executive power, c. 1319 §1).
  * A particular legislator CANNOT validly establish dismissal from the clerical state (c. 1317).
  * A penal precept CANNOT validly establish perpetual expiatory penalties (including
    dismissal from the clerical state) and must threaten a determined penalty (c. 1319 §1).
- **Liceity barriers** (cc. 1317–1319 §2):
  * Must be truly necessary for ecclesiastical discipline (c. 1317).
  * *Latae sententiae* penalties require `meetsLataeSententiaeThreshold` (c. 1318).
  * Censures (especially excommunication) require `offenseOfSpecialGravity` (c. 1318).
  * Penal precepts require `matterThoroughlyConsidered` (c. 1319 §2). -/
def evaluatePenalEnactment (prop : PenalEnactmentProposal) : ActOutcome :=
  let competent :=
    match prop.instrument with
    | .universalLaw => decide (prop.authority = .apostolicSee)
    | .particularLaw => prop.authority.atLeast .diocesanBishop
    | .penalPrecept => prop.authority.isLocalOrdinaryOrHigher
  let respectsValidityLimits :=
    match prop.instrument with
    | .universalLaw => true
    | .particularLaw => !prop.penalty.isDismissalFromClericalState
    | .penalPrecept =>
        prop.isDeterminedPenalty &&
        !prop.penalty.isPerpetualExpiatory &&
        !prop.penalty.isDismissalFromClericalState
  let valid := competent && respectsValidityLimits
  if !valid then
    ActOutcome.invalidIllicit
  else
    let licitLatae :=
      match prop.penalty.mode with
      | .ferendaeSententiae => true
      | .lataeSententiae => prop.meetsLataeSententiaeThreshold
    let licitCensure :=
      (!prop.penalty.isCensure && !prop.penalty.isExcommunication) || prop.offenseOfSpecialGravity
    let licitPrecept :=
      match prop.instrument with
      | .penalPrecept => prop.matterThoroughlyConsidered
      | _ => true
    if prop.trulyNecessaryForDiscipline && licitLatae && licitCensure && licitPrecept then
      ActOutcome.validLicit
    else
      ActOutcome.validIllicit

/-- **Canon 1320 (Local Ordinary's Penal Jurisdiction Over Religious)**:
A Local Ordinary can constrain religious with penalties ONLY in matters in which they
are subject to him. -/
def ordinaryCanPenalizeReligious (authority : AuthorityLevel)
    (matterSubjectToOrdinary : Bool) : Bool :=
  authority.isLocalOrdinaryOrHigher && matterSubjectToOrdinary

/-- **Canon 1319 §1 (No Perpetual Expiatory Penalties by Penal Precept)**:
A penal precept can NEVER validly establish a perpetual expiatory penalty, even when
issued by a competent authority. -/
theorem penal_precept_cannot_establish_perpetual_expiatory (prop : PenalEnactmentProposal)
    (hPrecept : prop.instrument = .penalPrecept)
    (hPerp : prop.penalty.isPerpetualExpiatory = true) :
    evaluatePenalEnactment prop = ActOutcome.invalidIllicit := by
  simp [evaluatePenalEnactment, hPrecept, hPerp]

/-- **Canon 1319 §1 (No Dismissal From Clerical State by Penal Precept)**:
A penal precept can NEVER validly establish dismissal from the clerical state. -/
theorem penal_precept_cannot_establish_dismissal_from_clerical_state (prop : PenalEnactmentProposal)
    (hPrecept : prop.instrument = .penalPrecept)
    (hDism : prop.penalty.isDismissalFromClericalState = true) :
    evaluatePenalEnactment prop = ActOutcome.invalidIllicit := by
  simp [evaluatePenalEnactment, hPrecept, hDism]

/-- **Canon 1317 (Particular Legislator Cannot Establish Clerical Dismissal)**:
A lower / particular legislator (even a Diocesan Bishop) CANNOT establish dismissal from
the clerical state by particular law. -/
theorem particular_legislator_cannot_establish_clerical_dismissal (prop : PenalEnactmentProposal)
    (hPart : prop.instrument = .particularLaw)
    (hDism : prop.penalty.isDismissalFromClericalState = true) :
    evaluatePenalEnactment prop = ActOutcome.invalidIllicit := by
  simp [evaluatePenalEnactment, hPart, hDism]

/-- **Canon 1318 (*Latae Sententiae* Restriction)**:
Establishing a *latae sententiae* penalty without the exceptional gravity/scandal threshold
of c. 1318 is NEVER licit. -/
theorem latae_sententiae_without_grave_scandal_never_licit (prop : PenalEnactmentProposal)
    (hLatae : prop.penalty.mode = .lataeSententiae)
    (hNoThreshold : prop.meetsLataeSententiaeThreshold = false) :
    (evaluatePenalEnactment prop).liceity = .illicit := by
  unfold evaluatePenalEnactment
  cases prop.instrument <;>
    simp [hLatae, hNoThreshold, ActOutcome.invalidIllicit, ActOutcome.validIllicit] <;>
    split <;> rfl

/-- **Canon 1318 (Excommunication / Censure Greatest Moderation)**:
Establishing an excommunication without an offense of special gravity is NEVER licit. -/
theorem excommunication_without_special_gravity_never_licit (prop : PenalEnactmentProposal)
    (hExcomm : prop.penalty.isExcommunication = true)
    (hNoGravity : prop.offenseOfSpecialGravity = false) :
    (evaluatePenalEnactment prop).liceity = .illicit := by
  unfold evaluatePenalEnactment
  cases prop.instrument <;>
    simp [hExcomm, hNoGravity, ActOutcome.invalidIllicit, ActOutcome.validIllicit] <;>
    split <;> rfl

/-- **Canon 1319 §2 (Thorough Consideration Required for Penal Precept)**:
Issuing a penal precept without thorough consideration is NEVER licit. -/
theorem unconsidered_penal_precept_never_licit (prop : PenalEnactmentProposal)
    (hPrecept : prop.instrument = .penalPrecept)
    (hNotConsidered : prop.matterThoroughlyConsidered = false) :
    (evaluatePenalEnactment prop).liceity = .illicit := by
  unfold evaluatePenalEnactment
  simp [hPrecept, hNotConsidered, ActOutcome.invalidIllicit, ActOutcome.validIllicit]
  split <;> rfl

/-- **Canon 1320 (Boundary on Penalizing Religious)**:
A Local Ordinary cannot penalize religious in exempt matters not subject to his authority. -/
theorem local_ordinary_cannot_penalize_religious_outside_subject_matters
    (auth : AuthorityLevel) :
    ordinaryCanPenalizeReligious auth false = false := by
  simp [ordinaryCanPenalizeReligious]

/-! ## Section 2: Aggravating Factors, Attempted Delicts & Accomplices (cc. 1326–1329) -/

/-- All four mandatory aggravating circumstances of 2021 revised c. 1326 §1 nn. 1°–4°. -/
inductive AggravatingFactor where
  /-- c. 1326 §1 n. 1°: Continues to offend after condemnation or declaration of penalty,
  manifesting obstinate ill will. -/
  | recidivismAfterCondemnation
  /-- c. 1326 §1 n. 2°: Established in a position of dignity, or abused a position of
  authority or an office in order to commit the delict. -/
  | abuseOfDignityOrAuthority
  /-- c. 1326 §1 n. 3°: In a *culpa* delict, foresaw the event yet omitted precautions
  that any diligent person would have used. -/
  | culpableNegligenceDespiteForeseeability
  /-- c. 1326 §1 n. 4°: Committed the offense in drunkenness or mental disturbance
  deliberately sought to commit/excuse the offense, or through passion deliberately
  stimulated or nourished. -/
  | deliberateImpairmentOrStimulatedPassion
  deriving DecidableEq, Repr, BEq

/-- Legal effects of aggravating circumstances under 2021 revised c. 1326 §§1–3. -/
structure AggravationOutcome where
  /-- c. 1326 §1: Judge MUST inflict a more serious punishment than prescribed. -/
  mustInflictHeavierPenalty : Bool
  /-- c. 1326 §2: If the prescribed penalty is *latae sententiae*, another penalty or a
  penance may be added. -/
  mayAddPenaltyOrPenanceToLatae : Bool
  /-- c. 1326 §3: If the prescribed penalty was discretionary, it becomes obligatory. -/
  discretionaryBecomesObligatory : Bool
  deriving DecidableEq, Repr, BEq

/-- Evaluates c. 1326 §§1–3 aggravation effects given present aggravating factors,
penalty mode, and whether the base penalty was discretionary. -/
def evaluateAggravation (factors : List AggravatingFactor)
    (mode : IncurrenceMode) (basePenaltyDiscretionary : Bool) : AggravationOutcome :=
  if factors.isEmpty then
    ⟨false, false, false⟩
  else
    ⟨true, decide (mode = .lataeSententiae), basePenaltyDiscretionary⟩

/-- **Canon 1326 §1 (Mandatory Heavier Punishment)**:
Whenever ANY aggravating circumstance from c. 1326 §1 nn. 1°–4° is present, the judge
MUST inflict a more serious punishment than that prescribed by law or precept. -/
theorem aggravating_factor_mandates_heavier_penalty (factors : List AggravatingFactor)
    (a : AggravatingFactor) (hMem : a ∈ factors)
    (mode : IncurrenceMode) (disc : Bool) :
    (evaluateAggravation factors mode disc).mustInflictHeavierPenalty = true := by
  cases factors with
  | nil => simp at hMem
  | cons _ _ => rfl

/-- **Canon 1326 §2 (Additional Penalty or Penance on *Latae Sententiae*)**:
When an aggravating circumstance accompanies a *latae sententiae* delict, another penalty
or penance may be added. -/
theorem aggravating_factor_allows_additional_penalty_on_latae (factors : List AggravatingFactor)
    (a : AggravatingFactor) (hMem : a ∈ factors) (disc : Bool) :
    (evaluateAggravation factors .lataeSententiae disc).mayAddPenaltyOrPenanceToLatae = true := by
  cases factors with
  | nil => simp at hMem
  | cons _ _ => rfl

/-- **Canon 1326 §3 (Discretionary Penalty Becomes Obligatory)**:
Under any aggravating circumstance of c. 1326 §1, a discretionary penalty becomes obligatory. -/
theorem aggravating_factor_makes_discretionary_obligatory (factors : List AggravatingFactor)
    (a : AggravatingFactor) (hMem : a ∈ factors) (mode : IncurrenceMode) :
    (evaluateAggravation factors mode true).discretionaryBecomesObligatory = true := by
  cases factors with
  | nil => simp at hMem
  | cons _ _ => rfl

/-- **Canon 1326 (Absence of Aggravation)**: With no aggravating factors, no mandatory
escalation applies. -/
theorem no_aggravating_factors_no_escalation (mode : IncurrenceMode) (disc : Bool) :
    evaluateAggravation [] mode disc = ⟨false, false, false⟩ := rfl

/-- Context for evaluating an attempted or frustrated delict under c. 1328 §§1–2. -/
structure AttemptContext where
  /-- Whether the delict was actually completed / consummated. -/
  completed : Bool
  /-- Whether the law or precept expressly attaches the full penalty to an attempt (c. 1328 §1). -/
  lawExpresslyPunishesAttempt : Bool
  /-- Whether the acts or omissions by their nature lead to execution of the delict (c. 1328 §2). -/
  actsLeadToExecution : Bool
  /-- Whether the perpetrator spontaneously desisted from the initiated delict (c. 1328 §2). -/
  spontaneouslyDesisted : Bool
  /-- Whether scandal or other grave damage or danger resulted from the attempt (c. 1328 §2). -/
  scandalOrGraveDamageResulted : Bool
  deriving DecidableEq, Repr, BEq

/-- Legal outcome for an attempted or completed delict (c. 1328 §§1–2). -/
inductive AttemptOutcome where
  /-- Bound by the penalty prescribed for the completed delict (c. 1328 §1). -/
  | boundByConsummatedPenalty
  /-- Not bound by the consummated penalty, but punishable with a lesser just penalty
  because scandal or grave damage/danger ensued (c. 1328 §2). -/
  | subjectToLesserPenaltyForScandal
  /-- Not bound by the consummated penalty, but may be subjected to a penance or penal
  remedy (c. 1328 §2). -/
  | subjectToPenanceOrRemedy
  /-- Exempt from penalty, penance, and penal remedy (c. 1328 §§1–2). -/
  | noSanction
  deriving DecidableEq, Repr, BEq

/-- Evaluates penal liability for an attempted / frustrated delict under c. 1328 §§1–2. -/
def evaluateAttempt (ctx : AttemptContext) : AttemptOutcome :=
  if ctx.completed || ctx.lawExpresslyPunishesAttempt then
    .boundByConsummatedPenalty
  else if ctx.scandalOrGraveDamageResulted then
    .subjectToLesserPenaltyForScandal
  else if ctx.spontaneouslyDesisted then
    .noSanction
  else if ctx.actsLeadToExecution then
    .subjectToPenanceOrRemedy
  else
    .noSanction

/-- **Canon 1328 §1 (Attempt Not Bound by Consummated Penalty Unless Express)**:
One who does not complete a delict is NOT bound by the penalty prescribed for the
consummated delict unless the law or precept expressly provides otherwise. -/
theorem attempt_not_bound_by_consummated_penalty (ctx : AttemptContext)
    (hIncomplete : ctx.completed = false)
    (hNoExpress : ctx.lawExpresslyPunishesAttempt = false) :
    evaluateAttempt ctx ≠ .boundByConsummatedPenalty := by
  unfold evaluateAttempt
  cases ctx.scandalOrGraveDamageResulted <;>
  cases ctx.spontaneouslyDesisted <;>
  cases ctx.actsLeadToExecution <;>
    simp [hIncomplete, hNoExpress]

/-- **Canon 1328 §2 (Spontaneous Desistance Without Scandal or Grave Damage)**:
If the perpetrator spontaneously desists from an initiated delict and neither scandal
nor grave damage/danger ensued (and law does not expressly punish attempt), no sanction
or penal remedy is imposed. -/
theorem spontaneous_desistance_without_scandal_exempt (ctx : AttemptContext)
    (hIncomplete : ctx.completed = false)
    (hNoExpress : ctx.lawExpresslyPunishesAttempt = false)
    (hDesist : ctx.spontaneouslyDesisted = true)
    (hNoScandal : ctx.scandalOrGraveDamageResulted = false) :
    evaluateAttempt ctx = .noSanction := by
  simp [evaluateAttempt, hIncomplete, hNoExpress, hDesist, hNoScandal]

/-- **Canon 1328 §2 (Grave Scandal or Damage Warrants Lesser Penalty)**:
Even if an uncompleted delict caused scandal or grave damage (including after desistance),
the perpetrator receives a *lesser* penalty — still NOT the consummated penalty. -/
theorem attempt_with_grave_scandal_receives_lesser_penalty (ctx : AttemptContext)
    (hIncomplete : ctx.completed = false)
    (hNoExpress : ctx.lawExpresslyPunishesAttempt = false)
    (hScandal : ctx.scandalOrGraveDamageResulted = true) :
    evaluateAttempt ctx = .subjectToLesserPenaltyForScandal := by
  simp [evaluateAttempt, hIncomplete, hNoExpress, hScandal]

/-- **Canon 1328 §1 (Express Attempt Provision)**:
Where the law expressly punishes an attempt (e.g., attempted ordination of a woman under
c. 1379 §3 or attempted marriage by a cleric under c. 1394 §1), the full penalty applies. -/
theorem express_attempt_law_binds_full_penalty (ctx : AttemptContext)
    (hExpress : ctx.lawExpresslyPunishesAttempt = true) :
    evaluateAttempt ctx = .boundByConsummatedPenalty := by
  simp [evaluateAttempt, hExpress]

/-- Whether an accomplice is explicitly named in the penal law/precept or unnamed (c. 1329). -/
inductive AccompliceRole where
  /-- Expressly named in the penal law or precept (e.g., recipient of unauthorized episcopal
  consecration in c. 1387). -/
  | namedInLaw
  /-- Conspired with the principal perpetrator with common delinquent intent, but not
  expressly named in the law or precept (c. 1329 §§1–2). -/
  | unnamedCoConspirator
  deriving DecidableEq, Repr, BEq

/-- Context for evaluating accomplice / co-delinquent liability under c. 1329 §§1–2. -/
structure AccompliceContext where
  /-- The accomplice person (c. 11 subjection and clerical status for clerical penalties). -/
  accomplice : Person
  /-- Whether the accomplice is named in the law or unnamed. -/
  role : AccompliceRole
  /-- Mode of the penalty established for the principal perpetrator. -/
  mode : IncurrenceMode
  /-- Whether the penalty is of a nature that can affect clerics only (e.g., suspension
  c. 1333 §1 or dismissal from the clerical state c. 1336 §5). -/
  penaltyAffectsClericsOnly : Bool
  /-- Whether the accomplice conspired with common delinquent intent (c. 1329 §1). -/
  conspiredWithCommonIntent : Bool
  /-- Whether the delict could NOT have been committed without the accomplice's assistance
  (*sine qua non* necessary cooperation, c. 1329 §2). -/
  delictImpossibleWithoutAssistance : Bool
  deriving DecidableEq, Repr, BEq

/-- Outcome of accomplice penal liability evaluation under c. 1329 §§1–2. -/
inductive AccompliceOutcome where
  /-- Incurs the *latae sententiae* penalty attached to the delict (c. 1329 §2). -/
  | incursLataeSententiae
  /-- Does not incur a *latae sententiae* penalty, but may be punished with *ferendae
  sententiae* penalties of equal or lesser gravity (c. 1329 §§1–2). -/
  | subjectToFerendaeEqualOrLesser
  /-- Not subject to accomplice liability (not Catholic or lacked common conspiratorial intent). -/
  | notBoundAsAccomplice
  deriving DecidableEq, Repr, BEq

/-- Returns `true` iff a penalty of the given clerical restriction can legally affect `p`
(c. 11 subjection + c. 1329 §2 *"if the penalty is of such a nature as to be able to
affect them"*, e.g. suspension affects clerics only under c. 1333 §1). -/
def penaltyCanAffectPerson (p : Person) (clericsOnly : Bool) : Bool :=
  p.isCatholic && (!clericsOnly || p.isCleric)

/-- Evaluates accomplice liability under c. 1329 §§1–2. -/
def evaluateAccomplice (ctx : AccompliceContext) : AccompliceOutcome :=
  if !ctx.accomplice.isCatholic || !ctx.conspiredWithCommonIntent then
    .notBoundAsAccomplice
  else
    match ctx.mode with
    | .ferendaeSententiae => .subjectToFerendaeEqualOrLesser
    | .lataeSententiae =>
        let canAffect := penaltyCanAffectPerson ctx.accomplice ctx.penaltyAffectsClericsOnly
        match ctx.role with
        | .namedInLaw =>
            if canAffect then .incursLataeSententiae else .subjectToFerendaeEqualOrLesser
        | .unnamedCoConspirator =>
            if ctx.delictImpossibleWithoutAssistance && canAffect then
              .incursLataeSententiae
            else
              .subjectToFerendaeEqualOrLesser

/-- **Canon 1329 §2 (Exact Biconditional for Unnamed Accomplices on *Latae Sententiae*)**:
A Catholic unnamed co-conspirator incurs a *latae sententiae* penalty IF AND ONLY IF:
1. the delict could NOT have been committed without their assistance, AND
2. the penalty is of such a nature as to be able to affect them! -/
theorem unnamed_accomplice_latae_iff_necessary_and_affectable (ctx : AccompliceContext)
    (hCath : ctx.accomplice.isCatholic = true)
    (hIntent : ctx.conspiredWithCommonIntent = true)
    (hUnnamed : ctx.role = .unnamedCoConspirator)
    (hLatae : ctx.mode = .lataeSententiae) :
    evaluateAccomplice ctx = .incursLataeSententiae ↔
      ctx.delictImpossibleWithoutAssistance = true ∧
      penaltyCanAffectPerson ctx.accomplice ctx.penaltyAffectsClericsOnly = true := by
  simp [evaluateAccomplice, hCath, hIntent, hUnnamed, hLatae]

/-- **Canon 1329 §2 (Non-Necessary Unnamed Accomplice Never Incurs *Latae Sententiae*)**:
If the delict could still have been committed without an unnamed accomplice's assistance,
that accomplice NEVER incurs the *latae sententiae* penalty (at most *ferendae sententiae*). -/
theorem unnamed_non_necessary_accomplice_never_incurs_latae (ctx : AccompliceContext)
    (hUnnamed : ctx.role = .unnamedCoConspirator)
    (hNotNecessary : ctx.delictImpossibleWithoutAssistance = false) :
    evaluateAccomplice ctx ≠ .incursLataeSententiae := by
  unfold evaluateAccomplice
  cases ctx.accomplice.isCatholic <;>
  cases ctx.conspiredWithCommonIntent <;>
  cases ctx.mode <;>
    simp [hUnnamed, hNotNecessary]

/-- **Canon 1329 §2 + Canon 1333 §1 (Lay Accomplice Never Incurs Clerical *Latae Sententiae*)**:
Even when a lay accomplice's assistance was indispensable, a layperson CANNOT incur a
cleric-only *latae sententiae* penalty (such as suspension); at most a *ferendae sententiae*
penalty may be imposed. -/
theorem lay_accomplice_never_incurs_clerical_latae (ctx : AccompliceContext)
    (hLay : ctx.accomplice.isCleric = false)
    (hClericOnly : ctx.penaltyAffectsClericsOnly = true) :
    evaluateAccomplice ctx ≠ .incursLataeSententiae := by
  unfold evaluateAccomplice
  cases hc : ctx.accomplice.isCatholic <;>
  cases ctx.conspiredWithCommonIntent <;>
  cases ctx.mode <;>
  cases ctx.role <;>
    simp [penaltyCanAffectPerson, hc, hLay, hClericOnly]

/-- **Canon 1329 §1 (*Ferendae Sententiae* Accomplices)**:
Catholic co-conspirators in a *ferendae sententiae* delict are subject to equal or lesser
*ferendae sententiae* penalties. -/
theorem ferendae_accomplice_subject_to_equal_or_lesser (ctx : AccompliceContext)
    (hCath : ctx.accomplice.isCatholic = true)
    (hIntent : ctx.conspiredWithCommonIntent = true)
    (hFerendae : ctx.mode = .ferendaeSententiae) :
    evaluateAccomplice ctx = .subjectToFerendaeEqualOrLesser := by
  simp [evaluateAccomplice, hCath, hIntent, hFerendae]

/-! ## Section 3: Exact Effects of Censures — Undeclared vs. Imposed/Declared (cc. 1331–1335) -/

/-- The three canonical censures / medicinal penalties (cc. 1331–1333). -/
inductive CensureType where
  /-- c. 1331: Excommunication. -/
  | excommunication
  /-- c. 1332: Interdict. -/
  | interdict
  /-- c. 1333: Suspension (affects clerics only, c. 1333 §1). -/
  | suspension
  deriving DecidableEq, Repr, BEq

/-- Procedural declaration state of a censure (cc. 1331 §2, 1332 §2, 1333 §2, 1335 §2). -/
inductive CensureDeclarationState where
  /-- Undeclared *latae sententiae* censure. -/
  | undeclared
  /-- Imposed *ferendae sententiae* censure or formally declared *latae sententiae* censure. -/
  | imposedOrDeclared
  deriving DecidableEq, Repr, BEq

/-- Scope of a clerical suspension under c. 1333 §§1–2. -/
structure SuspensionScope where
  /-- Prohibits acts of the power of order (c. 1333 §1 n. 1°). -/
  prohibitsOrder : Bool := true
  /-- Prohibits acts of the power of governance (c. 1333 §1 n. 2°). -/
  prohibitsGovernance : Bool := true
  /-- Prohibits exercise of rights or functions attached to an office (c. 1333 §1 n. 3°). -/
  prohibitsOfficeRights : Bool := true
  /-- c. 1333 §2: Law or precept expressly established that after declaratory/condemnatory
  sentence, the suspended cleric CANNOT VALIDLY perform acts of governance. -/
  decreeInvalidatesGovernance : Bool := false
  deriving DecidableEq, Repr, BEq

/-- Active censure borne by a person (cc. 1331–1333). -/
structure ActiveCensure where
  kind : CensureType
  declaration : CensureDeclarationState
  suspensionScope : SuspensionScope := {}
  deriving DecidableEq, Repr, BEq

/-- Categories of ecclesiastical acts regulated by cc. 1331–1333. -/
inductive EcclesiasticalActKind where
  /-- Celebrating Eucharist/sacraments/sacramentals or active liturgical participation
  (c. 1331 §1 nn. 1°, 3°, 4°; c. 1332 §1). -/
  | liturgicalCelebrationOrMinistry
  /-- Receiving the sacraments (c. 1331 §1 n. 2°; c. 1332 §1). -/
  | receivingSacraments
  /-- Exercising ecclesiastical offices, duties, ministries, or functions (c. 1331 §1 n. 5°). -/
  | exercisingOfficeOrFunction
  /-- Performing acts of the power of governance (c. 1331 §1 n. 6°, §2 n. 2°; c. 1333 §2). -/
  | actOfGovernance
  /-- Acquiring ecclesiastical dignities, offices, or other functions (c. 1331 §2 n. 4°). -/
  | acquiringDignityOfficeOrFunction
  /-- Enjoying previously granted ecclesiastical privileges (c. 1331 §2 n. 3°). -/
  | enjoyingPrivileges
  deriving DecidableEq, Repr, BEq

/-- Context for evaluating the legal effect of a censure on a specific act (cc. 1331–1335). -/
structure CensureActContext where
  person : Person
  censure : ActiveCensure
  act : EcclesiasticalActKind
  /-- c. 1335 §2, 1st sentence: Act is necessary to care for faithful in danger of death. -/
  necessaryForFaithfulInDangerOfDeath : Bool := false
  /-- c. 1335 §2, 2nd sentence: One of the faithful requested a sacrament, sacramental, or
  act of governance for a just cause (suspends prohibition ONLY if undeclared!). -/
  requestedByFaithfulForJustCause : Bool := false
  deriving DecidableEq, Repr, BEq

/-- **Canon 1333 §1 & Canon 11 (Subject Capacity to Incur Censures)**:
Excommunication and interdict can bind any Catholic, whereas **suspension affects
CLERICS ONLY** (a layperson can NEVER validly incur suspension!). -/
def canIncurCensure (p : Person) (kind : CensureType) : Bool :=
  match kind with
  | .suspension => p.isCatholic && p.isCleric
  | .excommunication => p.isCatholic
  | .interdict => p.isCatholic

/-- **Canon 1335 §2 (Suspension of Censure Prohibitions)**:
When a censure prohibits celebrating sacraments/sacramentals or performing acts of
governance, that prohibition is suspended:
1. whenever necessary to care for the faithful in danger of death (even if declared!), OR
2. if the *latae sententiae* censure is UNDECLARED, whenever a member of the faithful
   requests a sacrament, sacramental, or act of governance for any just cause. -/
def prohibitionSuspendedByCanon1335 (ctx : CensureActContext) : Bool :=
  let coveredAct :=
    match ctx.act with
    | .liturgicalCelebrationOrMinistry => true
    | .actOfGovernance => true
    | _ => false
  coveredAct &&
    (ctx.necessaryForFaithfulInDangerOfDeath ||
      (decide (ctx.censure.declaration = .undeclared) && ctx.requestedByFaithfulForJustCause))

/-- Evaluates the exact canonical validity and liceity (`ActOutcome`) of an act performed
by a person under a censure (2021 revised Book VI cc. 1331–1335). -/
def evaluateActUnderCensure (ctx : CensureActContext) : ActOutcome :=
  if !canIncurCensure ctx.person ctx.censure.kind then
    ActOutcome.validLicit
  else if prohibitionSuspendedByCanon1335 ctx then
    ActOutcome.validLicit
  else
    match ctx.censure.kind with
    | .excommunication =>
        match ctx.censure.declaration, ctx.act with
        | .undeclared, .liturgicalCelebrationOrMinistry => ActOutcome.validIllicit
        | .undeclared, .receivingSacraments => ActOutcome.validIllicit
        | .undeclared, .exercisingOfficeOrFunction => ActOutcome.validIllicit
        | .undeclared, .actOfGovernance => ActOutcome.validIllicit
        | .undeclared, .acquiringDignityOfficeOrFunction => ActOutcome.validLicit
        | .undeclared, .enjoyingPrivileges => ActOutcome.validLicit
        | .imposedOrDeclared, .liturgicalCelebrationOrMinistry => ActOutcome.validIllicit
        | .imposedOrDeclared, .receivingSacraments => ActOutcome.validIllicit
        | .imposedOrDeclared, .exercisingOfficeOrFunction => ActOutcome.validIllicit
        | .imposedOrDeclared, .actOfGovernance => ActOutcome.invalidIllicit
        | .imposedOrDeclared, .acquiringDignityOfficeOrFunction => ActOutcome.invalidIllicit
        | .imposedOrDeclared, .enjoyingPrivileges => ActOutcome.validIllicit
    | .interdict =>
        match ctx.act with
        | .liturgicalCelebrationOrMinistry => ActOutcome.validIllicit
        | .receivingSacraments => ActOutcome.validIllicit
        | _ => ActOutcome.validLicit
    | .suspension =>
        match ctx.act with
        | .liturgicalCelebrationOrMinistry =>
            if ctx.censure.suspensionScope.prohibitsOrder then
              ActOutcome.validIllicit
            else
              ActOutcome.validLicit
        | .exercisingOfficeOrFunction =>
            if ctx.censure.suspensionScope.prohibitsOfficeRights then
              ActOutcome.validIllicit
            else
              ActOutcome.validLicit
        | .actOfGovernance =>
            if ctx.censure.suspensionScope.prohibitsGovernance then
              if ctx.censure.declaration = .imposedOrDeclared ∧
                  ctx.censure.suspensionScope.decreeInvalidatesGovernance = true then
                ActOutcome.invalidIllicit
              else
                ActOutcome.validIllicit
            else
              ActOutcome.validLicit
        | _ => ActOutcome.validLicit

/-- **Canon 1331 §2 n. 1° & Canon 1332 §2 (Mandatory Repulsion From Liturgical Action)**:
If an excommunication or interdict has been IMPOSED or DECLARED, the offender attempting
liturgical ministry MUST be repelled or the liturgical action ceased (unless grave cause
prevents or the prohibition is suspended under c. 1335 §2). -/
def mustBeRepelledFromLiturgy (ctx : CensureActContext) : Bool :=
  canIncurCensure ctx.person ctx.censure.kind &&
  !prohibitionSuspendedByCanon1335 ctx &&
  decide (ctx.act = .liturgicalCelebrationOrMinistry) &&
  decide (ctx.censure.declaration = .imposedOrDeclared) &&
  (decide (ctx.censure.kind = .excommunication) || decide (ctx.censure.kind = .interdict))

/-- **Canon 1333 §1 (Suspension Affects Clerics Only)**:
A layperson can NEVER incur suspension (`canIncurCensure p .suspension = false`). -/
theorem layperson_never_incurs_suspension (p : Person) (hLay : p.isCleric = false) :
    canIncurCensure p .suspension = false := by
  simp [canIncurCensure, hLay]

/-- **Canon 1333 §1 (Biconditional for Suspension Subject Capacity)**:
A person can incur suspension if and only if they are a baptized/received Catholic cleric. -/
theorem canIncurSuspension_iff_catholic_cleric (p : Person) :
    canIncurCensure p .suspension = true ↔ p.isCatholic = true ∧ p.isCleric = true := by
  simp [canIncurCensure]

/-- **Canon 1333 §1 (Layperson Unaffected by Purported Suspension)**:
A purported suspension has zero effect on any ecclesiastical act of a layperson. -/
theorem purported_suspension_has_no_effect_on_layperson (ctx : CensureActContext)
    (hLay : ctx.person.isCleric = false)
    (hSusp : ctx.censure.kind = .suspension) :
    evaluateActUnderCensure ctx = ActOutcome.validLicit := by
  simp [evaluateActUnderCensure, canIncurCensure, hSusp, hLay]

/-- **Canon 1331 §1 n. 6° (Undeclared Excommunication — Governance Valid Yet Illicit)**:
Outside c. 1335 §2 suspension of prohibitions, an undeclared excommunicated Catholic
performs acts of governance VALIDLY yet ILLICITLY (`ActOutcome.validIllicit`). -/
theorem undeclared_excommunication_governance_valid_yet_illicit (ctx : CensureActContext)
    (hCath : ctx.person.isCatholic = true)
    (hExcomm : ctx.censure.kind = .excommunication)
    (hUndec : ctx.censure.declaration = .undeclared)
    (hGov : ctx.act = .actOfGovernance)
    (hNotDanger : ctx.necessaryForFaithfulInDangerOfDeath = false)
    (hNoReq : ctx.requestedByFaithfulForJustCause = false) :
    evaluateActUnderCensure ctx = ActOutcome.validIllicit := by
  simp [evaluateActUnderCensure, canIncurCensure, prohibitionSuspendedByCanon1335,
    hCath, hExcomm, hUndec, hGov, hNotDanger, hNoReq]

/-- **Canon 1331 §2 n. 2° (Imposed/Declared Excommunication — Governance INVALID)**:
Once an excommunication is imposed or declared, outside danger of death (c. 1335 §2),
acts of governance attempted by the excommunicated Catholic are **INVALID**! -/
theorem declared_excommunication_governance_invalid (ctx : CensureActContext)
    (hCath : ctx.person.isCatholic = true)
    (hExcomm : ctx.censure.kind = .excommunication)
    (hDecl : ctx.censure.declaration = .imposedOrDeclared)
    (hGov : ctx.act = .actOfGovernance)
    (hNotDanger : ctx.necessaryForFaithfulInDangerOfDeath = false) :
    evaluateActUnderCensure ctx = ActOutcome.invalidIllicit := by
  simp [evaluateActUnderCensure, canIncurCensure, prohibitionSuspendedByCanon1335,
    hCath, hExcomm, hDecl, hGov, hNotDanger]

/-- **Canon 1331 §§1–2 Contrast (Undeclared vs. Declared Excommunication on Governance)**:
For the exact same Catholic person performing an act of governance outside danger of death
and without a c. 1335 §2 request: undeclared excommunication yields `validIllicit`, whereas
imposed/declared excommunication yields `invalidIllicit`. -/
theorem excommunication_governance_undeclared_vs_declared_contrast (p : Person)
    (hCath : p.isCatholic = true) :
    evaluateActUnderCensure {
      person := p
      censure := { kind := .excommunication, declaration := .undeclared }
      act := .actOfGovernance
    } = ActOutcome.validIllicit ∧
    evaluateActUnderCensure {
      person := p
      censure := { kind := .excommunication, declaration := .imposedOrDeclared }
      act := .actOfGovernance
    } = ActOutcome.invalidIllicit := by
  simp [evaluateActUnderCensure, canIncurCensure, prohibitionSuspendedByCanon1335, hCath]

/-- **Canon 1331 §2 n. 4° (Declared Excommunication Invalidates Office Acquisition)**:
An imposed or declared excommunicated person CANNOT validly acquire ecclesiastical
dignities, offices, or other functions. -/
theorem declared_excommunication_cannot_validly_acquire_office (ctx : CensureActContext)
    (hCath : ctx.person.isCatholic = true)
    (hExcomm : ctx.censure.kind = .excommunication)
    (hDecl : ctx.censure.declaration = .imposedOrDeclared)
    (hAcq : ctx.act = .acquiringDignityOfficeOrFunction) :
    evaluateActUnderCensure ctx = ActOutcome.invalidIllicit := by
  simp [evaluateActUnderCensure, canIncurCensure, prohibitionSuspendedByCanon1335,
    hCath, hExcomm, hDecl, hAcq]

/-- **Canon 1331 §2 n. 1° (Declared Excommunication Repelled From Liturgical Ministry)**:
An imposed or declared excommunicated Catholic attempting liturgical ministry outside
danger of death must be repelled. -/
theorem declared_excommunication_repelled_from_liturgy (ctx : CensureActContext)
    (hCath : ctx.person.isCatholic = true)
    (hExcomm : ctx.censure.kind = .excommunication)
    (hDecl : ctx.censure.declaration = .imposedOrDeclared)
    (hLit : ctx.act = .liturgicalCelebrationOrMinistry)
    (hNotDanger : ctx.necessaryForFaithfulInDangerOfDeath = false) :
    mustBeRepelledFromLiturgy ctx = true := by
  simp [mustBeRepelledFromLiturgy, canIncurCensure, prohibitionSuspendedByCanon1335,
    hCath, hExcomm, hDecl, hLit, hNotDanger]

/-- **Canon 1332 vs. Canon 1331 (Interdict Does NOT Restrict or Invalidate Governance)**:
Unlike excommunication, an interdict—even when imposed or declared—does NOT prohibit or
invalidate acts of governance or office-holding! -/
theorem interdict_preserves_governance (ctx : CensureActContext)
    (hInterdict : ctx.censure.kind = .interdict)
    (hGov : ctx.act = .actOfGovernance) :
    evaluateActUnderCensure ctx = ActOutcome.validLicit := by
  unfold evaluateActUnderCensure
  cases canIncurCensure ctx.person .interdict <;>
  cases prohibitionSuspendedByCanon1335 ctx <;>
    simp [hInterdict, hGov]

/-- **Canon 1332 §1 (Interdict Prohibits Liturgy & Sacraments)**:
Outside c. 1335 §2 suspension, an interdicted Catholic is barred from receiving the sacraments. -/
theorem interdict_prohibits_receiving_sacraments (ctx : CensureActContext)
    (hCath : ctx.person.isCatholic = true)
    (hInterdict : ctx.censure.kind = .interdict)
    (hRec : ctx.act = .receivingSacraments) :
    evaluateActUnderCensure ctx = ActOutcome.validIllicit := by
  simp [evaluateActUnderCensure, canIncurCensure, prohibitionSuspendedByCanon1335,
    hCath, hInterdict, hRec]

/-- **Canon 1333 §2 (Suspension Invalidates Governance Only When Decreed After Declaration)**:
A suspended cleric's act of governance outside c. 1335 §2 is invalid ONLY IF the suspension
is imposed/declared AND the law/decree expressly established invalidity; otherwise it is
valid yet illicit. -/
theorem declared_suspension_governance_invalid_iff_decreed (p : Person) (decreeInv : Bool)
    (hCath : p.isCatholic = true) (hCleric : p.isCleric = true) :
    evaluateActUnderCensure {
      person := p
      censure := {
        kind := .suspension
        declaration := .imposedOrDeclared
        suspensionScope := { prohibitsGovernance := true, decreeInvalidatesGovernance := decreeInv }
      }
      act := .actOfGovernance
    } = (if decreeInv then ActOutcome.invalidIllicit else ActOutcome.validIllicit) := by
  cases decreeInv <;>
    simp [evaluateActUnderCensure, canIncurCensure, prohibitionSuspendedByCanon1335, hCath, hCleric]

/-- **Canon 1335 §2, 1st Sentence (Danger of Death Suspends Even Declared Censure Prohibitions)**:
Whenever necessary to care for faithful in danger of death, even an imposed/declared
excommunication's prohibition on liturgy or governance is suspended (`ActOutcome.validLicit`). -/
theorem canon1335_danger_of_death_suspends_declared_censure (ctx : CensureActContext)
    (hDanger : ctx.necessaryForFaithfulInDangerOfDeath = true)
    (hCovered : ctx.act = .liturgicalCelebrationOrMinistry ∨ ctx.act = .actOfGovernance) :
    evaluateActUnderCensure ctx = ActOutcome.validLicit := by
  rcases hCovered with hLit | hGov
  · unfold evaluateActUnderCensure
    cases canIncurCensure ctx.person ctx.censure.kind <;>
      simp [prohibitionSuspendedByCanon1335, hDanger, hLit]
  · unfold evaluateActUnderCensure
    cases canIncurCensure ctx.person ctx.censure.kind <;>
      simp [prohibitionSuspendedByCanon1335, hDanger, hGov]

/-- **Canon 1335 §2, 2nd Sentence (Just-Cause Request Suspends Undeclared ONLY, Not Declared)**:
A faithful's just-cause request suspends the prohibition of an UNDECLARED censure on
governance/liturgy, but does NOT suspend an IMPOSED/DECLARED excommunication's invalidity
of governance outside danger of death! -/
theorem canon1335_just_request_undeclared_vs_declared (p : Person)
    (hCath : p.isCatholic = true) :
    evaluateActUnderCensure {
      person := p
      censure := { kind := .excommunication, declaration := .undeclared }
      act := .actOfGovernance
      necessaryForFaithfulInDangerOfDeath := false
      requestedByFaithfulForJustCause := true
    } = ActOutcome.validLicit ∧
    evaluateActUnderCensure {
      person := p
      censure := { kind := .excommunication, declaration := .imposedOrDeclared }
      act := .actOfGovernance
      necessaryForFaithfulInDangerOfDeath := false
      requestedByFaithfulForJustCause := true
    } = ActOutcome.invalidIllicit := by
  simp [evaluateActUnderCensure, canIncurCensure, prohibitionSuspendedByCanon1335, hCath]

/-! ## Section 4: Prescription (Statute of Limitations) of Criminal Actions (2021 c. 1362 §§1–3) -/

/-- Exact eight delicts enumerated in **2021 revised c. 1362 §1 n. 2°** carrying a
**seven-year** prescription window (*Pascite Gregem Dei*). -/
inductive SevenYearCanon where
  /-- c. 1376: Theft, unlawful alienation/administration, or grave negligence over Church goods. -/
  | c1376
  /-- c. 1377: Bribery / giving or accepting gifts for unlawful acts of ecclesiastical office. -/
  | c1377
  /-- c. 1378: Abuse or culpable negligent omission of ecclesiastical power, office, or function. -/
  | c1378
  /-- c. 1393 §1: Cleric or religious engaging in unlawful trading or business (cf. c. 286). -/
  | c1393_1
  /-- c. 1394: Cleric or non-clerical perpetual religious attempting marriage. -/
  | c1394
  /-- c. 1395: Clerical concubinage or public/coerced offense against the sixth commandment. -/
  | c1395
  /-- c. 1397: Homicide, abduction, detention, mutilation, grave wounding, or procured abortion. -/
  | c1397
  /-- c. 1398 §2: Non-clerical religious or lay office-holder offense against the sixth
  commandment with a minor or vulnerable person (or under c. 1395 §3). -/
  | c1398_2
  deriving DecidableEq, Repr, BEq

/-- Prescription category for a criminal action under 2021 revised c. 1362 §1. -/
inductive PrescriptionCategory where
  /-- c. 1362 §1 (default): **3 years**. -/
  | standardThreeYear
  /-- c. 1362 §1 n. 2° (1st clause): **7 years** for the 8 enumerated canons. -/
  | sevenYear (canon : SevenYearCanon)
  /-- c. 1362 §1 n. 2° (2nd clause) + *SST* Art. 8 §2: **20 years** for c. 1398 §1
  (clerical offense against the sixth commandment with a minor/vulnerable person),
  running from the day the minor completes age **18**. -/
  | twentyYearMinorAbuse
  /-- c. 1362 §1 n. 1°: Delicts reserved to the Dicastery for the Doctrine of the Faith
  (special *SST* norms; 20-year baseline, derogable by DDF). -/
  | ddfSpecialNorms
  /-- c. 1362 §1 n. 3°: Offenses not punished by universal law where particular law sets
  a custom prescription period. -/
  | particularLawCustom (years : Nat)
  deriving DecidableEq, Repr, BEq

namespace PrescriptionCategory

/-- Statutory prescription window in years under 2021 revised c. 1362 §1. -/
def windowYears : PrescriptionCategory → Nat
  | .standardThreeYear => 3
  | .sevenYear _ => 7
  | .twentyYearMinorAbuse => 20
  | .ddfSpecialNorms => 20
  | .particularLawCustom y => y

/-- Returns `true` iff the Dicastery for the Doctrine of the Faith can derogate from
prescription in an individual case (c. 1362 §1 n. 1°, *SST* Art. 8 §3). -/
def isDerogableByDDF : PrescriptionCategory → Bool
  | .twentyYearMinorAbuse => true
  | .ddfSpecialNorms => true
  | _ => false

end PrescriptionCategory

/-- State of a criminal action's prescription clock under 2021 revised c. 1362 §§1–3. -/
structure CriminalActionClock where
  category : PrescriptionCategory
  /-- Year the delict was committed, or (if enduring/habitual) the year it ceased (c. 1362 §2). -/
  offenseEndYear : Nat
  /-- Victim's birth year when the delict involves a minor under c. 1398 §1: the 20-year
  prescription clock does not begin before the victim completes the 18th year (`birthYear + 18`). -/
  minorVictimBirthYear : Option Nat := none
  /-- Year at which prescription is evaluated. -/
  currentYear : Nat
  /-- c. 1362 §3: Whether the offender was summoned (c. 1723) or notified of an extrajudicial
  penal procedure (c. 1720 n. 1°), suspending prescription for up to 3 years. -/
  citedOrExtraJudicialNotified : Bool := false
  /-- Number of years elapsed during the c. 1362 §3 procedural suspension (capped at 3 years). -/
  proceduralSuspensionYears : Nat := 0
  /-- c. 1362 §1 n. 1° / *SST* Art. 8 §3: Whether the DDF derogated from prescription. -/
  ddfDerogatedPrescription : Bool := false
  deriving DecidableEq, Repr, BEq

namespace CriminalActionClock

/-- Year from which prescription begins to run (c. 1362 §2 & *SST* Art. 8 §2):
- For c. 1398 §1 abuse of a minor (`minorVictimBirthYear = some b`), the clock starts no
  earlier than the day the minor completes age 18 (`max offenseEndYear (b + 18)`).
- Otherwise, from `offenseEndYear` (day committed, or day an enduring/habitual delict ceased). -/
def startYear (c : CriminalActionClock) : Nat :=
  match c.category, c.minorVictimBirthYear with
  | .twentyYearMinorAbuse, some birthYear => max c.offenseEndYear (birthYear + 18)
  | _, _ => c.offenseEndYear

/-- Years of prescription suspension granted by c. 1362 §3 upon judicial summons (c. 1723)
or extrajudicial notification (c. 1720 n. 1°), capped at 3 years. -/
def suspensionBonusYears (c : CriminalActionClock) : Nat :=
  if c.citedOrExtraJudicialNotified then min c.proceduralSuspensionYears 3 else 0

/-- Returns `true` iff the criminal action has been extinguished by prescription under
2021 revised c. 1362 §§1–3. -/
def isPrescribed (c : CriminalActionClock) : Bool :=
  if c.ddfDerogatedPrescription && c.category.isDerogableByDDF then
    false
  else
    decide (c.startYear + c.category.windowYears + c.suspensionBonusYears ≤ c.currentYear)

end CriminalActionClock

/-- **2021 Canon 1362 §1 (Strict Ordering of Universal Prescription Windows: 3 < 7 < 20)**:
Standard delicts (3 yr) < 7-year enumerated delicts (c. 1362 §1 n. 2°) < c. 1398 §1 minor
abuse delicts (20 yr). -/
theorem prescription_windows_strictly_ordered (s : SevenYearCanon) :
    PrescriptionCategory.standardThreeYear.windowYears <
      (PrescriptionCategory.sevenYear s).windowYears ∧
    (PrescriptionCategory.sevenYear s).windowYears <
      PrescriptionCategory.twentyYearMinorAbuse.windowYears := by
  simp [PrescriptionCategory.windowYears]

/-- **2021 Canon 1362 §1 (Standard 3-Year Prescription Boundary)**:
Without procedural suspension, a standard delict is NOT prescribed after 2 years, and IS
prescribed at 3 years. -/
theorem standard_delict_three_year_boundary (endYr : Nat) :
    (CriminalActionClock.mk .standardThreeYear endYr none (endYr + 2) false 0 false).isPrescribed = false ∧
    (CriminalActionClock.mk .standardThreeYear endYr none (endYr + 3) false 0 false).isPrescribed = true := by
  simp [CriminalActionClock.isPrescribed, CriminalActionClock.startYear,
    CriminalActionClock.suspensionBonusYears, PrescriptionCategory.windowYears,
    PrescriptionCategory.isDerogableByDDF]

/-- **2021 Canon 1362 §1 n. 2° (7-Year Prescription Boundary)**:
Every one of the 8 delicts listed in 2021 c. 1362 §1 n. 2° (including c. 1376 illegal
alienation and c. 1394/1395/1397/1398 §2) is NOT prescribed at 6 years, and IS prescribed
at 7 years absent procedural suspension. -/
theorem seven_year_delict_boundary (s : SevenYearCanon) (endYr : Nat) :
    (CriminalActionClock.mk (.sevenYear s) endYr none (endYr + 6) false 0 false).isPrescribed = false ∧
    (CriminalActionClock.mk (.sevenYear s) endYr none (endYr + 7) false 0 false).isPrescribed = true := by
  simp [CriminalActionClock.isPrescribed, CriminalActionClock.startYear,
    CriminalActionClock.suspensionBonusYears, PrescriptionCategory.windowYears,
    PrescriptionCategory.isDerogableByDDF]

/-- **2021 Canon 1362 §1 n. 2° & §2 (20-Year Clock for c. 1398 §1 Starts at Victim Age 18)**:
For clerical abuse of a minor (c. 1398 §1), whenever the current year is strictly before the
victim's 38th birthday (`currentYear < birthYear + 38`), the criminal action is NEVER
prescribed — even if more than 20 years have elapsed since the abuse of a young child! -/
theorem canon1398_not_prescribed_before_victim_age_38 (c : CriminalActionClock)
    (birthYr : Nat)
    (hCat : c.category = .twentyYearMinorAbuse)
    (hVictim : c.minorVictimBirthYear = some birthYr)
    (hUnder38 : c.currentYear < birthYr + 38) :
    c.isPrescribed = false := by
  unfold CriminalActionClock.isPrescribed
  cases hDerog : c.ddfDerogatedPrescription
  · simp only [Bool.false_and, Bool.false_eq_true, ↓reduceIte, decide_eq_false_iff_not]
    simp only [CriminalActionClock.startYear, PrescriptionCategory.windowYears, hCat, hVictim]
    omega
  · simp [hCat, PrescriptionCategory.isDerogableByDDF]

/-- **2021 Canon 1362 §1 n. 2° & §2 (Age-18 Clock Start Contrast)**:
If a 10-year-old child (born in year `b`) is abused in year `b + 10`, at year `b + 35`
(25 years after the offense, when the victim is 35), the c. 1398 §1 action is STILL NOT
prescribed; without suspension or DDF derogation, it prescribes at year `b + 38` (age 38). -/
theorem canon1398_age_ten_victim_still_open_at_25_years (b : Nat) :
    (CriminalActionClock.mk .twentyYearMinorAbuse (b + 10) (some b) (b + 35) false 0 false).isPrescribed = false ∧
    (CriminalActionClock.mk .twentyYearMinorAbuse (b + 10) (some b) (b + 38) false 0 false).isPrescribed = true := by
  simp only [CriminalActionClock.isPrescribed, CriminalActionClock.startYear,
    CriminalActionClock.suspensionBonusYears, PrescriptionCategory.windowYears,
    PrescriptionCategory.isDerogableByDDF, Bool.false_and, Bool.false_eq_true, ↓reduceIte,
    decide_eq_false_iff_not, decide_eq_true_eq]
  omega

/-- **2021 Canon 1362 §1 n. 1° (DDF Derogation Prevents Prescription)**:
For DDF-reserved delicts and c. 1398 §1, a DDF derogation prevents prescription regardless
of how many years have elapsed. -/
theorem ddf_derogation_prevents_prescription (c : CriminalActionClock)
    (hDerogable : c.category.isDerogableByDDF = true)
    (hDerog : c.ddfDerogatedPrescription = true) :
    c.isPrescribed = false := by
  simp [CriminalActionClock.isPrescribed, hDerogable, hDerog]

/-- **2021 Canon 1362 §3 (Procedural Suspension Upon Citation/Notification)**:
Summoning the offender under c. 1723 or notifying them under c. 1720 n. 1° suspends the
prescription clock for up to 3 years (extending a 3-year delict at year `endYr + 5` from
prescribed to non-prescribed when 3 years of procedural suspension apply). -/
theorem citation_suspends_prescription_up_to_three_years (endYr : Nat) :
    (CriminalActionClock.mk .standardThreeYear endYr none (endYr + 5) false 0 false).isPrescribed = true ∧
    (CriminalActionClock.mk .standardThreeYear endYr none (endYr + 5) true 3 false).isPrescribed = false ∧
    (CriminalActionClock.mk .standardThreeYear endYr none (endYr + 6) true 5 false).isPrescribed = true := by
  simp only [CriminalActionClock.isPrescribed, CriminalActionClock.startYear,
    CriminalActionClock.suspensionBonusYears, PrescriptionCategory.windowYears,
    PrescriptionCategory.isDerogableByDDF, Bool.false_and, Bool.false_eq_true, ↓reduceIte,
    decide_eq_false_iff_not, decide_eq_true_eq]
  omega

/-! ## Section 5: Remaining 2021 Book VI Particular Delicts (cc. 1366–1395) & Book V → Book VI Bridge -/

/-- Remaining particular delicts of **2021 Revised Book VI** (*Pascite Gregem Dei*,
Part II, cc. 1366–1395), completing Book VI coverage alongside `CanonLaw.Penal.Delict`. -/
inductive ExtendedDelict where
  /-- **2021 c. 1366** (pre-2021 c. 1372): Appealing from an act of the Roman Pontiff to
  an Ecumenical Council or the College of Bishops (*ferendae sententiae* censure). -/
  | appealFromPopeToCouncil
  /-- **2021 c. 1367** (pre-2021 c. 1366): Parents (or those taking their place) handing
  over children to be baptized or educated in a non-Catholic religion
  (*ferendae sententiae* censure or other just penalty). -/
  | nonCatholicUpbringingOfChildren
  /-- **2021 c. 1368** (pre-2021 c. 1369): Uttering blasphemy, gravely harming public
  morals, or exciting hatred/contempt for religion or the Church in public assembly,
  published writing, or social communication (*ferendae sententiae* just penalty). -/
  | publicBlasphemyOrHarmToMorals
  /-- **2021 c. 1369** (pre-2021 c. 1376): Profaning a movable or immovable sacred object
  (*ferendae sententiae* just penalty). -/
  | profanationOfSacredObject
  /-- **2021 c. 1371 §3** (pre-2021 c. 1368): Committing perjury in asserting or promising
  something before an ecclesiastical authority (*ferendae sententiae* just penalty). -/
  | perjuryBeforeEcclesiasticalAuthority
  /-- **2021 c. 1376 §1 n. 1°**: Stealing ecclesiastical goods or preventing their proceeds
  from being received (*ferendae sententiae* c. 1336 §§2–4 + obligation to repair harm;
  7-year prescription). -/
  | theftOfEcclesiasticalGoods
  /-- **2021 c. 1376 §1 n. 2°** (pre-2021 c. 1377; Book V → Book VI bridge): Alienating or
  administering ecclesiastical goods without prescribed consultation, consent, permission,
  or other legal requirement for validity/lawfulness (*ferendae sententiae* c. 1336 §§2–4,
  up to deprivation of office under §2 n. 1° + repair harm; 7-year prescription). -/
  | unlawfulAlienationOfEcclesiasticalGoods
  /-- **2021 c. 1376 §2 n. 2°**: Grave negligence (*culpa*) in administering ecclesiastical
  goods (*ferendae sententiae*, not excluding deprivation of office + repair harm;
  7-year prescription). -/
  | graveNegligenceInAdministeringGoods
  /-- **2021 c. 1377 §1** (pre-2021 c. 1386): Giving, promising, or accepting gifts so that
  an office-holder acts or omits unlawfully (*ferendae sententiae* c. 1336 §§2–4 + repair
  harm; 7-year prescription). -/
  | briberyInEcclesiasticalOffice
  /-- **2021 c. 1379 §1 n. 1°** (pre-2021 c. 1378 §2 n. 1°): Non-priest attempting the
  liturgical celebration of the Eucharistic Sacrifice (*latae sententiae* interdict;
  if a cleric, also *latae sententiae* suspension). -/
  | simulatedCelebrationOfEucharist
  /-- **2021 c. 1379 §1 n. 2°** (pre-2021 c. 1378 §2 n. 2°): Person unable to give valid
  absolution attempting to do so or hearing sacramental confession (*latae sententiae*
  interdict; if a cleric, also *latae sententiae* suspension). -/
  | simulatedSacramentalAbsolution
  /-- **2021 c. 1380**: Celebrating or receiving a sacrament through simony
  (*ferendae sententiae* interdict, suspension, or c. 1336 §§2–4). -/
  | simonyInSacraments
  /-- **2021 c. 1385** (pre-2021 c. 1387): Priest soliciting a penitent to a sin against
  the sixth commandment on the occasion or pretext of confession (*ferendae sententiae*
  suspension, prohibitions, deprivations; in more serious cases dismissal from clerical
  state; DDF *delictum gravius*). -/
  | solicitationInConfession
  /-- **2021 c. 1386 §3** (newly codified in 2021): Recording what is said in a real or
  simulated confession by technical instrument, or divulging it via social communication
  (*ferendae sententiae* according to gravity, up to dismissal from clerical state for
  a cleric). -/
  | recordingOrDivulgingConfession
  /-- **2021 c. 1390 §1**: Falsely denouncing a confessor to an ecclesiastical superior for
  the delict of solicitation (c. 1385) (*latae sententiae* interdict; if a cleric, also
  *latae sententiae* suspension). -/
  | falseDenunciationOfSolicitation
  /-- **2021 c. 1393 §1**: Cleric or religious engaging in trading or business contrary to
  the canons (*ferendae sententiae* c. 1336 §§2–4; 7-year prescription). -/
  | unlawfulClericalTradingOrBusiness
  /-- **2021 c. 1394 §1**: Cleric attempting marriage, even civilly (*latae sententiae*
  suspension; progressive deprivations / dismissal after warning; 7-year prescription). -/
  | clericAttemptingMarriage
  /-- **2021 c. 1394 §2**: Non-clerical religious in perpetual vows attempting marriage,
  even civilly (*latae sententiae* interdict; 7-year prescription). -/
  | perpetualReligiousAttemptingMarriage
  /-- **2021 c. 1395 §1**: Cleric living in concubinage or continuing in another scandalous
  external sin against the sixth commandment (*ferendae sententiae* suspension; progressive
  penalties up to dismissal; 7-year prescription). -/
  | clericalConcubinageOrScandalousSixthCmd
  /-- **2021 c. 1395 §3** (expanded in 2021): Cleric committing an offense against the sixth
  commandment by force, threats, or abuse of authority (*ferendae sententiae* just penalties,
  not excluding dismissal from the clerical state; 7-year prescription). -/
  | clericalCoercedSixthCmdOffense
  deriving DecidableEq, Repr, BEq

namespace ExtendedDelict

/-- Exact 2021 revised Book VI (*Pascite Gregem Dei*) canon number for each delict. -/
def canonNumber : ExtendedDelict → Nat
  | .appealFromPopeToCouncil => 1366
  | .nonCatholicUpbringingOfChildren => 1367
  | .publicBlasphemyOrHarmToMorals => 1368
  | .profanationOfSacredObject => 1369
  | .perjuryBeforeEcclesiasticalAuthority => 1371
  | .theftOfEcclesiasticalGoods => 1376
  | .unlawfulAlienationOfEcclesiasticalGoods => 1376
  | .graveNegligenceInAdministeringGoods => 1376
  | .briberyInEcclesiasticalOffice => 1377
  | .simulatedCelebrationOfEucharist => 1379
  | .simulatedSacramentalAbsolution => 1379
  | .simonyInSacraments => 1380
  | .solicitationInConfession => 1385
  | .recordingOrDivulgingConfession => 1386
  | .falseDenunciationOfSolicitation => 1390
  | .unlawfulClericalTradingOrBusiness => 1393
  | .clericAttemptingMarriage => 1394
  | .perpetualReligiousAttemptingMarriage => 1394
  | .clericalConcubinageOrScandalousSixthCmd => 1395
  | .clericalCoercedSixthCmdOffense => 1395

/-- Statutory mode of incurrence (c. 1314). -/
def penaltyMode : ExtendedDelict → IncurrenceMode
  | .simulatedCelebrationOfEucharist => .lataeSententiae
  | .simulatedSacramentalAbsolution => .lataeSententiae
  | .falseDenunciationOfSolicitation => .lataeSententiae
  | .clericAttemptingMarriage => .lataeSententiae
  | .perpetualReligiousAttemptingMarriage => .lataeSententiae
  | _ => .ferendaeSententiae

/-- Statutory prescription category under 2021 revised c. 1362 §1. -/
def prescriptionCategory : ExtendedDelict → PrescriptionCategory
  | .theftOfEcclesiasticalGoods => .sevenYear .c1376
  | .unlawfulAlienationOfEcclesiasticalGoods => .sevenYear .c1376
  | .graveNegligenceInAdministeringGoods => .sevenYear .c1376
  | .briberyInEcclesiasticalOffice => .sevenYear .c1377
  | .solicitationInConfession => .ddfSpecialNorms
  | .unlawfulClericalTradingOrBusiness => .sevenYear .c1393_1
  | .clericAttemptingMarriage => .sevenYear .c1394
  | .perpetualReligiousAttemptingMarriage => .sevenYear .c1394
  | .clericalConcubinageOrScandalousSixthCmd => .sevenYear .c1395
  | .clericalCoercedSixthCmdOffense => .sevenYear .c1395
  | _ => .standardThreeYear

/-- Returns `true` iff the delict expressly punishes *culpa* / grave negligence (c. 1321 §3). -/
def punishesCulpa : ExtendedDelict → Bool
  | .graveNegligenceInAdministeringGoods => true
  | _ => false

/-- Returns `true` iff 2021 revised Book VI requires repairing harm caused by the delict. -/
def carriesObligationToRepairHarm : ExtendedDelict → Bool
  | .theftOfEcclesiasticalGoods => true
  | .unlawfulAlienationOfEcclesiasticalGoods => true
  | .graveNegligenceInAdministeringGoods => true
  | .briberyInEcclesiasticalOffice => true
  | .falseDenunciationOfSolicitation => true
  | _ => false

/-- Returns `true` iff dismissal from the clerical state is authorized for a guilty cleric. -/
def allowsClericalDismissal : ExtendedDelict → Bool
  | .solicitationInConfession => true
  | .recordingOrDivulgingConfession => true
  | .clericAttemptingMarriage => true
  | .clericalConcubinageOrScandalousSixthCmd => true
  | .clericalCoercedSixthCmdOffense => true
  | _ => false

/-- Exact *latae sententiae* censures incurred by an adult, unimpeded, fully imputable
Catholic offender `p` for `d` (respecting c. 1333 §1 clerics-only suspension and
c. 1379 §1 / c. 1390 §1 / c. 1394 §§1–2 cleric vs. lay distinctions). -/
def lataeSententiaeCensuresFor (d : ExtendedDelict) (p : Person) : List CensureType :=
  if !p.isCatholic then
    []
  else
    match d with
    | .simulatedCelebrationOfEucharist =>
        if p.isCleric then [.interdict, .suspension] else [.interdict]
    | .simulatedSacramentalAbsolution =>
        if p.isCleric then [.interdict, .suspension] else [.interdict]
    | .falseDenunciationOfSolicitation =>
        if p.isCleric then [.interdict, .suspension] else [.interdict]
    | .clericAttemptingMarriage =>
        if p.isCleric then [.suspension] else []
    | .perpetualReligiousAttemptingMarriage =>
        if !p.isCleric && p.hasPerpetualPontificalVow then [.interdict] else []
    | _ => []

end ExtendedDelict

/-- **2021 Canon 1379 §1 (Simulated Eucharist/Penance — Lay Interdict vs. Cleric Interdict + Suspension)**:
For a Catholic simulating the Eucharist or sacramental absolution: a layperson incurs a
*latae sententiae* interdict (never suspension, c. 1333 §1), whereas a cleric (e.g., a
deacon attempting Mass or a priest lacking faculties attempting absolution) incurs BOTH a
*latae sententiae* interdict AND a *latae sententiae* suspension! -/
theorem canon1379_simulation_lay_vs_cleric (p : Person) (hCath : p.isCatholic = true) :
    (p.isCleric = false →
      ExtendedDelict.simulatedCelebrationOfEucharist.lataeSententiaeCensuresFor p = [.interdict] ∧
      ExtendedDelict.simulatedSacramentalAbsolution.lataeSententiaeCensuresFor p = [.interdict]) ∧
    (p.isCleric = true →
      ExtendedDelict.simulatedCelebrationOfEucharist.lataeSententiaeCensuresFor p = [.interdict, .suspension] ∧
      ExtendedDelict.simulatedSacramentalAbsolution.lataeSententiaeCensuresFor p = [.interdict, .suspension]) := by
  constructor
  · intro hLay
    simp [ExtendedDelict.lataeSententiaeCensuresFor, hCath, hLay]
  · intro hCleric
    simp [ExtendedDelict.lataeSententiaeCensuresFor, hCath, hCleric]

/-- **2021 Canon 1390 §1 (False Denunciation of Solicitation)**:
A Catholic falsely denouncing a confessor for solicitation incurs a *latae sententiae*
interdict, plus a *latae sententiae* suspension if a cleric, and carries an obligation
to make amends / repair harm (c. 1390 §3). -/
theorem canon1390_false_denunciation_dual_censure (p : Person) (hCath : p.isCatholic = true) :
    (p.isCleric = false →
      ExtendedDelict.falseDenunciationOfSolicitation.lataeSententiaeCensuresFor p = [.interdict]) ∧
    (p.isCleric = true →
      ExtendedDelict.falseDenunciationOfSolicitation.lataeSententiaeCensuresFor p = [.interdict, .suspension]) ∧
    ExtendedDelict.falseDenunciationOfSolicitation.carriesObligationToRepairHarm = true := by
  refine ⟨?_, ?_, rfl⟩
  · intro hLay; simp [ExtendedDelict.lataeSententiaeCensuresFor, hCath, hLay]
  · intro hCleric; simp [ExtendedDelict.lataeSententiaeCensuresFor, hCath, hCleric]

/-- **2021 Canon 1394 §§1–2 (Attempted Marriage — Cleric Suspension vs. Perpetual Religious Interdict)**:
A Catholic cleric attempting marriage (even civilly) incurs a *latae sententiae* suspension
(c. 1394 §1); a non-clerical perpetual religious attempting marriage incurs a *latae
sententiae* interdict (c. 1394 §2); and both carry a 7-year prescription window (c. 1362 §1 n. 2°). -/
theorem canon1394_attempted_marriage_cleric_vs_religious (cleric rel : Person)
    (hCathC : cleric.isCatholic = true) (hIsCleric : cleric.isCleric = true)
    (hCathR : rel.isCatholic = true) (hNotCleric : rel.isCleric = false)
    (hVow : rel.hasPerpetualPontificalVow = true) :
    ExtendedDelict.clericAttemptingMarriage.lataeSententiaeCensuresFor cleric = [.suspension] ∧
    ExtendedDelict.perpetualReligiousAttemptingMarriage.lataeSententiaeCensuresFor rel = [.interdict] ∧
    ExtendedDelict.clericAttemptingMarriage.prescriptionCategory.windowYears = 7 ∧
    ExtendedDelict.perpetualReligiousAttemptingMarriage.prescriptionCategory.windowYears = 7 := by
  simp [ExtendedDelict.lataeSententiaeCensuresFor, ExtendedDelict.prescriptionCategory,
    PrescriptionCategory.windowYears, hCathC, hIsCleric, hCathR, hNotCleric, hVow]

/-- **Suspension Clerics-Only Cross-Check Across All Extended Delicts (c. 1333 §1)**:
Across ALL 20 delicts in `ExtendedDelict`, a layperson NEVER receives `.suspension` in
`lataeSententiaeCensuresFor`. -/
theorem extended_delict_never_suspends_layperson (d : ExtendedDelict) (p : Person)
    (hLay : p.isCleric = false) :
    CensureType.suspension ∉ d.lataeSententiaeCensuresFor p := by
  cases hc : p.isCatholic <;> cases hv : p.hasPerpetualPontificalVow <;>
    cases d <;> simp [ExtendedDelict.lataeSententiaeCensuresFor, hc, hLay, hv]

/-- **2021 Book VI Renumbering Verification Theorem**:
Machine-checked witness of the exact 2021 revised canon numbers (*Pascite Gregem Dei*):
c. 1366 (appeal from Pope), c. 1367 (non-Catholic upbringing), c. 1368 (blasphemy/morals),
c. 1369 (sacred object profanation), c. 1371 (perjury §3), c. 1376 (illegal alienation),
c. 1379 (simulated Eucharist/Penance §1), c. 1380 (simony), c. 1385 (solicitation),
c. 1386 (recording confession §3), c. 1390 (false denunciation §1), c. 1394 (attempted
marriage), c. 1395 (concubinage / coerced 6th commandment offense). -/
theorem verified_2021_book6_canon_numbers :
    ExtendedDelict.appealFromPopeToCouncil.canonNumber = 1366 ∧
    ExtendedDelict.nonCatholicUpbringingOfChildren.canonNumber = 1367 ∧
    ExtendedDelict.publicBlasphemyOrHarmToMorals.canonNumber = 1368 ∧
    ExtendedDelict.profanationOfSacredObject.canonNumber = 1369 ∧
    ExtendedDelict.perjuryBeforeEcclesiasticalAuthority.canonNumber = 1371 ∧
    ExtendedDelict.unlawfulAlienationOfEcclesiasticalGoods.canonNumber = 1376 ∧
    ExtendedDelict.simulatedCelebrationOfEucharist.canonNumber = 1379 ∧
    ExtendedDelict.simonyInSacraments.canonNumber = 1380 ∧
    ExtendedDelict.solicitationInConfession.canonNumber = 1385 ∧
    ExtendedDelict.recordingOrDivulgingConfession.canonNumber = 1386 ∧
    ExtendedDelict.falseDenunciationOfSolicitation.canonNumber = 1390 ∧
    ExtendedDelict.clericAttemptingMarriage.canonNumber = 1394 ∧
    ExtendedDelict.clericalConcubinageOrScandalousSixthCmd.canonNumber = 1395 := by
  decide

/-! ### Book V → Book VI Bridge: Unlawful Alienation & Patrimonial Malfeasance (2021 c. 1376) -/

/-- Context bridging Book V temporal-goods violations (cc. 1257, 1277, 1281, 1291–1298)
into 2021 revised Book VI **c. 1376 §§1–2** penal consequences. -/
structure BookVAlienationDelictContext where
  /-- Administrator or actor performing the alienation/administrative act. -/
  actor : Person
  /-- Whether the goods are ecclesiastical goods belonging to a public juridic person
  (Book V c. 1257 §1). Private juridic person goods are not ecclesiastical goods (c. 1257 §2). -/
  isEcclesiasticalGood : Bool
  /-- Whether a Book V validity or lawfulness requirement (consultation, consent, permission,
  or c. 1298 authorization) was omitted (c. 1376 §1 n. 2°). -/
  lackedRequiredBookVPermissionOrConsent : Bool
  /-- Whether the actor acted with grave personal culpability (§2 n. 1°) or grave negligence
  in administration (§2 n. 2°). -/
  gravePersonalCulpabilityOrNegligence : Bool
  /-- Whether the actor is exempt from penalty (e.g., age < 16 or c. 1323 excuse). -/
  exemptUnderCanon1323 : Bool := false
  deriving DecidableEq, Repr, BEq

/-- Penal assessment for a Book V temporal-goods violation under 2021 Book VI c. 1376. -/
structure Canon1376Assessment where
  /-- Whether a c. 1376 penal sanction (*ferendae sententiae* c. 1336 §§2–4) is imposable. -/
  punishableUnderCanon1376 : Bool
  /-- Whether deprivation of office may be imposed under c. 1376 §2. -/
  deprivationOfOfficeImposable : Bool
  /-- Whether the statutory obligation to repair the financial harm applies (c. 1376 §§1–2). -/
  mustRepairHarm : Bool
  /-- Prescription period in years for the criminal action (2021 c. 1362 §1 n. 2° = 7 years). -/
  prescriptionYears : Nat
  deriving DecidableEq, Repr, BEq

/-- Evaluates 2021 revised Book VI **c. 1376 §§1–2** liability for a Book V alienation or
administration violation. -/
def evaluateBookVAlienationDelict (ctx : BookVAlienationDelictContext) : Canon1376Assessment :=
  let offenseOccurred :=
    ctx.isEcclesiasticalGood &&
    (ctx.lackedRequiredBookVPermissionOrConsent || ctx.gravePersonalCulpabilityOrNegligence)
  if !ctx.actor.isCatholic || ctx.exemptUnderCanon1323 || !offenseOccurred then
    ⟨false, false, false, 0⟩
  else
    ⟨true, ctx.gravePersonalCulpabilityOrNegligence, true,
      (PrescriptionCategory.sevenYear .c1376).windowYears⟩

/-- **Book V → Book VI Bridge Theorem (2021 c. 1376 §1 n. 2°, §2 & c. 1362 §1 n. 2°)**:
A Catholic administrator who alienates ecclesiastical goods of a public juridic person
without the Book V prescribed consent/permission (e.g., missing Finance Council/Consultors
consent under c. 1292 §1 or Holy See permission under c. 1292 §2) commits the delict of
2021 c. 1376:
1. Punishable with *ferendae sententiae* c. 1336 §§2–4 penalties + obligation to repair harm;
2. Subject to a **7-year** prescription window (c. 1362 §1 n. 2°);
3. If accompanied by grave personal culpability (c. 1376 §2 n. 1°), deprivation of office
   is additionally imposable! -/
theorem illegal_alienation_triggers_canon1376_and_seven_year_prescription
    (ctx : BookVAlienationDelictContext)
    (hCath : ctx.actor.isCatholic = true)
    (hNotExempt : ctx.exemptUnderCanon1323 = false)
    (hEcclGood : ctx.isEcclesiasticalGood = true)
    (hNoPerm : ctx.lackedRequiredBookVPermissionOrConsent = true) :
    (evaluateBookVAlienationDelict ctx).punishableUnderCanon1376 = true ∧
    (evaluateBookVAlienationDelict ctx).mustRepairHarm = true ∧
    (evaluateBookVAlienationDelict ctx).prescriptionYears = 7 ∧
    (ctx.gravePersonalCulpabilityOrNegligence = true →
      (evaluateBookVAlienationDelict ctx).deprivationOfOfficeImposable = true) := by
  simp [evaluateBookVAlienationDelict, PrescriptionCategory.windowYears,
    hCath, hNotExempt, hEcclGood, hNoPerm]

/-- **Book V c. 1257 §2 → Book VI c. 1376 Scope Boundary**:
Goods of a private juridic person (`isEcclesiasticalGood = false`) are NOT ecclesiastical
goods under c. 1257 §2, so alienating them does NOT constitute the delict of c. 1376. -/
theorem private_juridic_person_goods_not_subject_to_canon1376
    (ctx : BookVAlienationDelictContext)
    (hPrivate : ctx.isEcclesiasticalGood = false) :
    (evaluateBookVAlienationDelict ctx).punishableUnderCanon1376 = false := by
  simp [evaluateBookVAlienationDelict, hPrivate]

end CanonLaw.PenalProcedureAndDelicts
