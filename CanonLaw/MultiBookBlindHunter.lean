import CanonLaw.Basic

/-!
# Multi-Book Atomic SMT Discovery Certificates (`CanonLaw.MultiBookBlindHunter`)

Kernel-checked Lean 4 formalization and independent proof certificates for the
multi-actor canonical interactions explored via the Z3 SMT discovery script
`tools/blind_multibook_smt.py` (report in `tools/multibook_report.json`).

In this architecture, Z3 acts strictly as an untrusted counterexample oracle over
54 independent atomic symbolic variables; every concrete witness and every
universal negative invariant is independently verified inside Lean 4's trusted
kernel with pure standard-library proofs.

## Intersections Formalized
1. **Intersection A — Religious Temporal Goods (Book II cc. 634–640) × Alienation
   (Book V cc. 1291–1298) × Illegal Alienation (2021 Book VI c. 1376 §§1–2) ×
   Hierarchical Recourse (Book VII cc. 1732–1739):**
   - Civilly valid (c. 1296), canonically invalid (c. 1292 §3 divisible omission
     or missing c. 638 §4 consent), yet criminally unpunished under slight
     culpability (2021 c. 1376 §§1–2).
   - Inverse duality: canonically valid (c. 10), illicit under c. 1298 (4th-degree
     relative without special written permission), yet criminally punished under
     2021 c. 1376 §1 n. 2° (*ad validitatem vel ad liceitatem imposito*).
   - *Sede vacante* double-veto stall for diocesan-right institutes and c. 615
     *sui iuris* monasteries (c. 638 §4 × c. 428 §1 *nihil innovetur*) contrasted
     against unblocked pontifical-right institutes, plus the 10-day *remonstratio*
     trap (c. 1734 §2) inside the 15-day recourse deadline (c. 1737 §2).
   - Exact three-way USCCB vs. CICLSAL USD approval-chain split bands within the
     same diocese (`$3,500,001..$5,705,000` in dioceses < 500k Catholics;
     `$7,500,001..$11,408,000` in dioceses ≥ 500k Catholics).
2. **Intersection B — Marriage *Sanatio in Radice* (CIC cc. 1161–1165) × Diriment
   Impediments (cc. 1083–1094) × *Ecclesia Supplet* (c. 144) & Lay Delegation
   (c. 1112) × Consent (cc. 1095–1103) × CCEO (cc. 795, 809, 811, 826, 848–852):**
   - Ceased divine/natural-law impediment reservation strictly to the Apostolic See
     in both CIC c. 1165 §2 (*quod iam cessavit*) and CCEO c. 852 (*impedimenti
     iuris divini iam cessati*), contrasted against the exact two reserved
     impediments where an Eastern Patriarch CAN grant *sanatio in radice* (CCEO
     c. 852 + c. 795 §2) while a Latin Diocesan Bishop CANNOT (CIC c. 1165 §2 +
     c. 1078 §2): public perpetual vow of chastity and crime (conjugicide).
   - Exact retroactivity boundary gap `[T1, T2)` when consent was absent at
     wedding `T1` and given at `T2 > T1` (CIC c. 1162 §2 / CCEO c. 851 §2).
   - Mixed-rite *ecclesia supplet* vs. *sanatio in radice* split on defective lay
     delegation (c. 1112 omitted from literal c. 144 §2) compounded with an
     Eastern-only impediment (CCEO c. 809 §1 / c. 811 §1 / c. 826).

Pure Lean 4 standard library; zero `sorry`, zero `admit`, zero custom axioms,
zero `native_decide`/`unsafe`/`partial`, zero warnings.
-/

namespace CanonLaw.MultiBookBlindHunter

open CanonLaw

/-! ## Intersection A: Book II Religious Temporal Goods × Book V × Book VI c. 1376 × Book VII -/

/-- Category of ecclesiastical juridic person alienating temporal goods
(Book II cc. 589, 615, 638 §§3–4; Book V c. 1292 §1). -/
inductive AlienatingEntityKind where
  /-- Religious institute of pontifical right (c. 638 §3 only). -/
  | pontificalRight
  /-- Religious institute of diocesan right (c. 638 §§3–4: requires Local Ordinary consent). -/
  | diocesanRight
  /-- Autonomous monastery under c. 615 (c. 638 §§3–4: requires Local Ordinary consent). -/
  | monasterySuiIuris615
  /-- Diocesan public juridic person subject to the diocesan bishop (c. 1292 §1). -/
  | diocesanPublicJuridicPerson
  deriving DecidableEq, Repr, BEq

/-- Status of the episcopal see (Book II cc. 416, 427, 428 §1). -/
inductive EpiscopalSeeStatus where
  | occupied
  | vacant
  deriving DecidableEq, Repr, BEq

/-- Administrator culpability grade for 2021 Book VI c. 1376 §§1–2 and c. 1321. -/
inductive AlienationCulpability where
  | none
  | slightCulpa
  | graveCulpa
  | dolus
  deriving DecidableEq, Repr, BEq

/-- Official USCCB (c. 1292 §1) and CICLSAL (c. 638 §3) USD thresholds. -/
def usccbMinUsd : Nat := 25000
def usccbMaxSmallDioceseUsd : Nat := 3500000
def usccbMaxLargeDioceseUsd : Nat := 7500000
def ciclsalMaxSmallDioceseUsd : Nat := 5705000
def ciclsalMaxLargeDioceseUsd : Nat := 11408000

/-- Complete 28-field multi-book record for an alienation transaction spanning
Book II (cc. 634–640, 427–428), Book V (cc. 1291–1298), Book VI (2021 c. 1376),
and Book VII (cc. 1734, 1737). -/
structure MultiBookAlienationCase where
  entityKind : AlienatingEntityKind
  dioceseLarge500kPlus : Bool := false
  seeStatus : EpiscopalSeeStatus := .occupied
  hasDiocesanAdministrator : Bool := false
  nihilInnoveturApplies : Bool := false
  assetValueUsd : Nat
  isStablePatrimony : Bool := true
  isExVoto : Bool := false
  isPreciousArtHist : Bool := false
  isDivisible : Bool := false
  hadPriorPartialAlienation : Bool := false
  disclosedPriorAlienations : Bool := true
  buyerIsAdministrator : Bool := false
  /-- `0` = unrelated; `1..4` = within 4th degree of consanguinity/affinity (c. 1298). -/
  buyerKinshipDegree : Nat := 0
  isNegligibleValue : Bool := false
  hasC1298SpecialWrittenPerm : Bool := false
  hasMajorSuperiorPerm : Bool := false
  hasReligiousCouncilConsent : Bool := false
  hasLocalOrdinaryWrittenConsent : Bool := false
  hasDiocesanBishopPerm : Bool := false
  hasFinanceCouncilConsent : Bool := false
  hasConsultorsConsent : Bool := false
  hasHolySeePerm : Bool := false
  civilContractValid : Bool := true
  culpability : AlienationCulpability := .none
  daysToRemonstratio : Nat := 0
  daysToRecourse : Nat := 0
  decreeIssuedByBishop : Bool := false
  deriving DecidableEq, Repr, BEq

namespace MultiBookAlienationCase

def isReligious (c : MultiBookAlienationCase) : Bool :=
  match c.entityKind with
  | .diocesanPublicJuridicPerson => false
  | _ => true

/-- Book II c. 638 §4 (*Pro monasteriis sui iuris, de quibus in can. 615, et
institutis iuris dioecesani accedat necesse est consensus Ordinarii loci in
scriptis praestitus*). -/
def needsC638_4LocalOrdinaryConsent (c : MultiBookAlienationCase) : Bool :=
  c.isStablePatrimony &&
  match c.entityKind with
  | .diocesanRight | .monasterySuiIuris615 => true
  | _ => false

/-- Maximum threshold before Holy See permission is required:
CICLSAL regional cap for religious (c. 638 §3) vs. USCCB cap for diocesan entities (c. 1292 §1). -/
def holySeeMaxThresholdUsd (c : MultiBookAlienationCase) : Nat :=
  if c.isReligious then
    if c.dioceseLarge500kPlus then ciclsalMaxLargeDioceseUsd else ciclsalMaxSmallDioceseUsd
  else
    if c.dioceseLarge500kPlus then usccbMaxLargeDioceseUsd else usccbMaxSmallDioceseUsd

/-- Whether Holy See permission is required (c. 638 §3 / c. 1292 §2). -/
def requiresHolySee (c : MultiBookAlienationCase) : Bool :=
  c.isStablePatrimony &&
  (c.isExVoto || c.isPreciousArtHist || decide (c.assetValueUsd > c.holySeeMaxThresholdUsd))

/-- Book V c. 1292 §3 (*Si res alienanda sit divisibilis, in petenda licentia
pro alienatione exprimi debent partes antea alienatae; secus licentia irrita est*). -/
def c1292_3DivisibleDisclosureOk (c : MultiBookAlienationCase) : Bool :=
  !(c.isDivisible && c.hadPriorPartialAlienation) || c.disclosedPriorAlienations

/-- Effective Local Ordinary written consent accounting for *sede vacante*
(Book II cc. 427–428 §1 *nihil innovetur*). -/
def effectiveLocalOrdinaryConsent (c : MultiBookAlienationCase) : Bool :=
  match c.seeStatus with
  | .occupied => c.hasLocalOrdinaryWrittenConsent
  | .vacant =>
    if !c.hasDiocesanAdministrator || c.nihilInnoveturApplies then
      false
    else
      c.hasLocalOrdinaryWrittenConsent

/-- Effective sitting Diocesan Bishop permission (absent during *sede vacante*). -/
def effectiveDiocesanBishopPerm (c : MultiBookAlienationCase) : Bool :=
  match c.seeStatus with
  | .occupied => c.hasDiocesanBishopPerm
  | .vacant => false

/-- Canonical validity of the alienation under independent Book II c. 638 §§3–4
and Book V cc. 1291–1292 clauses. -/
def canonicalAlienationValid (c : MultiBookAlienationCase) : Bool :=
  if !c.isStablePatrimony then
    true
  else if c.isReligious then
    c.hasMajorSuperiorPerm &&
    c.hasReligiousCouncilConsent &&
    (!c.needsC638_4LocalOrdinaryConsent || c.effectiveLocalOrdinaryConsent) &&
    (!c.requiresHolySee || c.hasHolySeePerm) &&
    c.c1292_3DivisibleDisclosureOk
  else
    let needsPerm :=
      decide (c.assetValueUsd > usccbMinUsd) || c.isExVoto || c.isPreciousArtHist
    if !needsPerm then
      true
    else
      c.effectiveDiocesanBishopPerm &&
      c.hasFinanceCouncilConsent &&
      c.hasConsultorsConsent &&
      (!c.requiresHolySee || c.hasHolySeePerm) &&
      c.c1292_3DivisibleDisclosureOk

/-- Book V c. 1298 nepotism/conflict-of-interest prohibition (prohibitive/liceity
norm under Book I c. 10, since c. 1298 does not expressly declare nullity). -/
def c1298NepotismViolated (c : MultiBookAlienationCase) : Bool :=
  !c.isNegligibleValue &&
  (c.buyerIsAdministrator || decide (1 ≤ c.buyerKinshipDegree ∧ c.buyerKinshipDegree ≤ 4)) &&
  !c.hasC1298SpecialWrittenPerm

/-- Canonical liceity (valid AND compliant with c. 1298). -/
def canonicalAlienationLicit (c : MultiBookAlienationCase) : Bool :=
  c.canonicalAlienationValid && !c.c1298NepotismViolated

/-- 2021 Book VI c. 1376 §1 n. 2° (read with c. 1321 §2): mandatory penalties of
c. 1336 §§2–4 when violating any validity OR liceity requirement with *dolus*. -/
def c1376_1DolusPenalty (c : MultiBookAlienationCase) : Bool :=
  (!c.canonicalAlienationValid || c.c1298NepotismViolated) &&
  decide (c.culpability = .dolus)

/-- 2021 Book VI c. 1376 §2 n. 1°: just penalty (up to deprivation of office)
when committing the §1 n. 2° alienation delict through *grave* personal culpability. -/
def c1376_2GraveCulpaPenalty (c : MultiBookAlienationCase) : Bool :=
  (!c.canonicalAlienationValid || c.c1298NepotismViolated) &&
  decide (c.culpability = .graveCulpa)

/-- Any Book VI c. 1376 §§1–2 criminal sanction applies. -/
def anyC1376CriminalSanction (c : MultiBookAlienationCase) : Bool :=
  c.c1376_1DolusPenalty || c.c1376_2GraveCulpaPenalty

/-- Book VII c. 1734 §§2–3: peremptory 10 useful days for *remonstratio* when the
decree was issued by a bishop (exempt if subordinate under c. 1734 §3 n. 1°). -/
def c1734RemonstratioTimely (c : MultiBookAlienationCase) : Bool :=
  !c.decreeIssuedByBishop || decide (c.daysToRemonstratio ≤ 10)

/-- Book VII cc. 1734, 1737 §2: hierarchical recourse admissible iff timely
*remonstratio* (where required) AND filed within 15 useful days. -/
def c1737RecourseAdmissible (c : MultiBookAlienationCase) : Bool :=
  c.c1734RemonstratioTimely && decide (c.daysToRecourse ≤ 15)

end MultiBookAlienationCase

/-! ### Intersection A — Z3-Synthesized Witnesses & Kernel-Checked Theorems -/

/-- Z3 Witness A1 (`tools/multibook_report.json`): Diocesan-right religious
institute alienating `$100,000` divisible stable patrimony with Major Superior,
Council, Local Ordinary (c. 638 §4), AND Holy See permissions, omitting c. 1292 §3
prior-partial disclosure under `slightCulpa`. -/
def witnessA1_civilValidCanonicalNullCriminalGap : MultiBookAlienationCase :=
  { entityKind := .diocesanRight
    assetValueUsd := 100000
    isStablePatrimony := true
    isDivisible := true
    hadPriorPartialAlienation := true
    disclosedPriorAlienations := false
    hasMajorSuperiorPerm := true
    hasReligiousCouncilConsent := true
    hasLocalOrdinaryWrittenConsent := true
    hasHolySeePerm := true
    civilContractValid := true
    culpability := .slightCulpa }

/-- Z3 Witness A2 (`tools/multibook_report.json`): Pontifical-right institute
selling `$50,000` stable patrimony to an administrator's 4th-degree relative
without c. 1298 special written permission, with `dolus`. -/
def witnessA2_validYetCriminallyPunished : MultiBookAlienationCase :=
  { entityKind := .pontificalRight
    assetValueUsd := 50000
    isStablePatrimony := true
    buyerKinshipDegree := 4
    hasC1298SpecialWrittenPerm := false
    hasMajorSuperiorPerm := true
    hasReligiousCouncilConsent := true
    civilContractValid := true
    culpability := .dolus }

/-- Z3 Witness A3a (`tools/multibook_report.json`): Autonomous c. 615 monastery
stalled during *sede vacante* under c. 428 §1 *nihil innovetur* + day-11
*remonstratio* trap inside the 15-day c. 1737 §2 recourse deadline. -/
def witnessA3_monasteryStalledSedeVacante : MultiBookAlienationCase :=
  { entityKind := .monasterySuiIuris615
    seeStatus := .vacant
    hasDiocesanAdministrator := true
    nihilInnoveturApplies := true
    assetValueUsd := 500000
    isStablePatrimony := true
    hasMajorSuperiorPerm := true
    hasReligiousCouncilConsent := true
    hasLocalOrdinaryWrittenConsent := false
    daysToRemonstratio := 11
    daysToRecourse := 11
    decreeIssuedByBishop := true }

/-- Z3 Witness A3b (`tools/multibook_report.json`): Pontifical-right institute in
the exact same vacant diocese with the exact same `$500,000` asset and approvals. -/
def witnessA3_pontificalUnblockedSedeVacante : MultiBookAlienationCase :=
  { witnessA3_monasteryStalledSedeVacante with
    entityKind := .pontificalRight }

/-- **Kernel Certificate A1 (Civil Valid, Canonical Invalid, Criminal Gap):**
Witness A1 is valid under civil law (c. 1296), strictly invalid under canon law
(c. 1292 §3), yet escapes ALL 2021 Book VI c. 1376 §§1–2 criminal sanctions under
slight culpability. -/
theorem certA1_civil_valid_canonical_null_criminal_gap :
    witnessA1_civilValidCanonicalNullCriminalGap.civilContractValid = true ∧
    witnessA1_civilValidCanonicalNullCriminalGap.canonicalAlienationValid = false ∧
    witnessA1_civilValidCanonicalNullCriminalGap.anyC1376CriminalSanction = false := by
  decide

/-- **Universal Culpability Threshold Theorem (2021 Book VI c. 1376 §§1–2):**
Any canonically invalid alienation committed with `dolus` or `graveCulpa` ALWAYS
incurs c. 1376 criminal sanction (confirming Z3's UNSAT proof), whereas `slightCulpa`
and `none` NEVER incur c. 1376 regardless of canonical nullity. -/
theorem intersectionA_culpability_threshold_exact (c : MultiBookAlienationCase) :
    (c.canonicalAlienationValid = false →
      (c.culpability = .dolus ∨ c.culpability = .graveCulpa) →
      c.anyC1376CriminalSanction = true) ∧
    ((c.culpability = .slightCulpa ∨ c.culpability = .none) →
      c.anyC1376CriminalSanction = false) := by
  constructor
  · intro hinv hculp
    rcases hculp with h | h <;>
      simp [MultiBookAlienationCase.anyC1376CriminalSanction,
        MultiBookAlienationCase.c1376_1DolusPenalty,
        MultiBookAlienationCase.c1376_2GraveCulpaPenalty, hinv, h]
  · intro hculp
    rcases hculp with h | h <;>
      simp [MultiBookAlienationCase.anyC1376CriminalSanction,
        MultiBookAlienationCase.c1376_1DolusPenalty,
        MultiBookAlienationCase.c1376_2GraveCulpaPenalty, h]

/-- **Universal c. 1292 §3 Divisible Disclosure Theorem:** Omitting prior partial
alienation disclosure on a divisible stable-patrimony asset invalidates the
permission for ANY religious institute regardless of Major Superior, Council,
Local Ordinary, or Holy See permissions. -/
theorem intersectionA_c1292_3_divisible_omission_invalidates_religious
    (c : MultiBookAlienationCase)
    (hrel : c.isReligious = true)
    (hstab : c.isStablePatrimony = true)
    (hdiv : c.isDivisible = true)
    (hprior : c.hadPriorPartialAlienation = true)
    (hnoDisc : c.disclosedPriorAlienations = false) :
    c.canonicalAlienationValid = false := by
  simp [MultiBookAlienationCase.canonicalAlienationValid,
    MultiBookAlienationCase.c1292_3DivisibleDisclosureOk,
    hrel, hstab, hdiv, hprior, hnoDisc]

/-- **Kernel Certificate A2 (Inverse Duality — Valid Yet Criminally Punished):**
Witness A2 is canonically VALID (c. 10), ILLICIT under c. 1298 (4th-degree relative
without special written permission), and STILL incurs mandatory 2021 c. 1376 §1 n. 2°
penalties (*ad validitatem vel ad liceitatem imposito*). -/
theorem certA2_valid_yet_criminally_punished :
    witnessA2_validYetCriminallyPunished.canonicalAlienationValid = true ∧
    witnessA2_validYetCriminallyPunished.canonicalAlienationLicit = false ∧
    witnessA2_validYetCriminallyPunished.c1298NepotismViolated = true ∧
    witnessA2_validYetCriminallyPunished.c1376_1DolusPenalty = true := by
  decide

/-- **Kernel Certificate A3 (*Sede Vacante* Double-Veto Stall & 10-Day Recourse Trap):**
In the exact same vacant diocese under c. 428 §1 *nihil innovetur*, the c. 615
autonomous monastery is stalled by c. 638 §4 (`valid = false`), the pontifical-right
institute alienates validly (`valid = true`), and day-11 recourse is barred by
c. 1734 §2's 10-day *remonstratio* rule despite falling inside c. 1737 §2's 15-day window. -/
theorem certA3_sede_vacante_double_veto_and_recourse_trap :
    witnessA3_monasteryStalledSedeVacante.canonicalAlienationValid = false ∧
    witnessA3_pontificalUnblockedSedeVacante.canonicalAlienationValid = true ∧
    witnessA3_monasteryStalledSedeVacante.daysToRecourse ≤ 15 ∧
    witnessA3_monasteryStalledSedeVacante.c1737RecourseAdmissible = false := by
  decide

/-- **Universal *Sede Vacante* c. 638 §4 vs. Pontifical-Right Asymmetry (Book II
cc. 428 §1, 638 §§3–4):** During *sede vacante* with c. 428 §1 *nihil innovetur*
active, any diocesan-right religious institute or c. 615 autonomous monastery
alienating stable patrimony is blocked (`canonicalAlienationValid = false`),
regardless of Major Superior, Council, and Holy See permissions. -/
theorem intersectionA_sede_vacante_blocks_c638_4_institutes
    (c : MultiBookAlienationCase)
    (hkind : c.entityKind = .diocesanRight ∨ c.entityKind = .monasterySuiIuris615)
    (hstab : c.isStablePatrimony = true)
    (hvac : c.seeStatus = .vacant)
    (hnihil : c.nihilInnoveturApplies = true) :
    c.canonicalAlienationValid = false := by
  rcases hkind with hk | hk <;>
    simp [MultiBookAlienationCase.canonicalAlienationValid,
      MultiBookAlienationCase.isReligious,
      MultiBookAlienationCase.needsC638_4LocalOrdinaryConsent,
      MultiBookAlienationCase.effectiveLocalOrdinaryConsent,
      hk, hstab, hvac, hnihil]

/-- **Universal 10-Day *Remonstratio* Trap (Book VII cc. 1734 §2, 1737 §2):**
Whenever a decree is issued by a bishop and *remonstratio* is not filed within
10 useful days (`daysToRemonstratio ≥ 11`), recourse is inadmissible even when
filed inside the 15-day c. 1737 §2 deadline. -/
theorem intersectionA_remonstratio_ten_day_trap (c : MultiBookAlienationCase)
    (hbish : c.decreeIssuedByBishop = true)
    (hgt : c.daysToRemonstratio ≥ 11) :
    c.c1734RemonstratioTimely = false ∧
    c.c1737RecourseAdmissible = false := by
  have hnotle : ¬ (c.daysToRemonstratio ≤ 10) := by omega
  simp [MultiBookAlienationCase.c1734RemonstratioTimely,
    MultiBookAlienationCase.c1737RecourseAdmissible, hbish, hnotle]

/-- **Universal Exact Three-Way USD Threshold Split Bands (Book II c. 638 §§3–4 ×
Book V c. 1292 §§1–2 × USCCB / CICLSAL):**
In the exact same USCCB diocese (non-ex-voto, non-precious stable patrimony of
value `v`), a diocesan entity requires Holy See permission while BOTH religious
institute types remain below the CICLSAL Holy See cap (with diocesan-right still
requiring c. 638 §4 Local Ordinary consent and pontifical-right requiring neither!)
**if and only if**:
- Small diocese (< 500k Catholics): `3,500,001 ≤ v ≤ 5,705,000`
- Large diocese (≥ 500k Catholics): `7,500,001 ≤ v ≤ 11,408,000`. -/
theorem intersectionA_three_way_usd_split_exact_bands (large : Bool) (v : Nat) :
    let dEnt : MultiBookAlienationCase :=
      { entityKind := .diocesanPublicJuridicPerson, dioceseLarge500kPlus := large, assetValueUsd := v }
    let rPont : MultiBookAlienationCase :=
      { entityKind := .pontificalRight, dioceseLarge500kPlus := large, assetValueUsd := v }
    let rDioc : MultiBookAlienationCase :=
      { entityKind := .diocesanRight, dioceseLarge500kPlus := large, assetValueUsd := v }
    (dEnt.requiresHolySee = true ∧
     rPont.requiresHolySee = false ∧ rPont.needsC638_4LocalOrdinaryConsent = false ∧
     rDioc.requiresHolySee = false ∧ rDioc.needsC638_4LocalOrdinaryConsent = true) ↔
    (if large then 7500001 ≤ v ∧ v ≤ 11408000 else 3500001 ≤ v ∧ v ≤ 5705000) := by
  dsimp only
  cases large <;>
    simp [MultiBookAlienationCase.requiresHolySee,
      MultiBookAlienationCase.holySeeMaxThresholdUsd,
      MultiBookAlienationCase.isReligious,
      MultiBookAlienationCase.needsC638_4LocalOrdinaryConsent,
      usccbMaxSmallDioceseUsd, usccbMaxLargeDioceseUsd,
      ciclsalMaxSmallDioceseUsd, ciclsalMaxLargeDioceseUsd] <;>
    omega

/-! ## Intersection B: Marriage *Sanatio in Radice* (CIC cc. 1161–1165) × Impediments
    × *Ecclesia Supplet* (c. 144) × Consent (cc. 1095–1103) × CCEO (cc. 795, 848–852) -/

/-- Nullity defect categories spanning CIC 1983 and CCEO 1990 for radical sanation. -/
inductive DualCodeSanationDefect where
  | none
  | ecclesiasticalUnreserved
  | reservedSacredOrders
  | reservedPontificalVow
  | reservedCrime
  | divineImpedimentStillActive
  | divineImpedimentCeased
  | formDefectOrdinary
  | layDelegateCommonError1112
  | easternOnlyDispensableCCEO
  | easternOnlyConditionCCEO826
  | consentAbsentInitiallyThenGiven
  | consentNeverGiven
  deriving DecidableEq, Repr, BEq

/-- Ecclesiastical authority attempting to grant *sanatio in radice*
(CIC c. 1165 §§1–2; CCEO c. 852). -/
inductive DualCodeSanationAuthority where
  | localOrdinaryNonBishop
  | diocesanBishop
  | eparchialBishopCCEO
  | patriarchCCEO
  | apostolicSee
  deriving DecidableEq, Repr, BEq

/-- Ritual profile of the couple across CIC 1983 and CCEO 1990. -/
inductive DualCodeCoupleRite where
  | latin
  | eastern
  | mixedLatinEastern
  deriving DecidableEq, Repr, BEq

/-- Complete 26-field dual-code *sanatio in radice* record mirroring
`IntersectionBModel` in `tools/blind_multibook_smt.py`. -/
structure DualCodeSanationCase where
  rite : DualCodeCoupleRite := .latin
  weddingYear : Nat := 2020
  consentYear : Nat := 2020
  childBirthYear : Nat := 2020
  sanationYear : Nat := 2021
  spouseDiedYear : Nat := 2020
  defect : DualCodeSanationDefect
  naturalConsentPerseveres : Bool := true
  consentGivenAtT1 : Bool := true
  consentRevokedLater : Bool := false
  commonError : Bool := false
  probableDoubt : Bool := false
  compoundEasternDispensable : Bool := false
  compoundEasternCCEO826Cond : Bool := false
  authority : DualCodeSanationAuthority
  renewalOfConsent : Bool := false
  bothPartiesAware : Bool := false
  graveCause : Bool := true
  probablePerseverance : Bool := true
  isMixedReligion : Bool := false
  c1125OrC814Fulfilled : Bool := true
  priorBondExistsAtT1 : Bool := false
  priorBondCeasedBeforeT3 : Bool := false
  sacredOrderIsPresbyterate : Bool := false
  inDangerOfDeath : Bool := false
  expressRetroactivityOverride : Bool := false
  deriving DecidableEq, Repr, BEq

namespace DualCodeSanationCase

/-- Book I c. 144 §2 literally enumerates cc. 882, 966, and 1111 §1 — omitting
c. 1112 lay marriage delegation even under common error or probable doubt. -/
def ecclesiaSuppletCures (_s : DualCodeSanationCase) : Bool :=
  false

/-- Natural matrimonial consent perseverance check (CIC cc. 1162 §1, 1163 §1;
CCEO cc. 850 §1, 851 §1). -/
def consentPresentForSanation (s : DualCodeSanationCase) : Bool :=
  s.naturalConsentPerseveres &&
  !s.consentRevokedLater &&
  decide (s.defect ≠ .consentNeverGiven)

/-- Active divine/natural-law impediment check (CIC c. 1163 §2; CCEO c. 850 §2). -/
def divineImpedimentStillActive (s : DualCodeSanationCase) : Bool :=
  decide (s.defect = .divineImpedimentStillActive)

/-- Independent **CIC 1983 cc. 1161–1165** radical sanation validity evaluator. -/
def cicSanatioValid (s : DualCodeSanationCase) : Bool :=
  let bishopCanCIC :=
    match s.defect with
    | .none | .ecclesiasticalUnreserved | .formDefectOrdinary
    | .layDelegateCommonError1112 | .easternOnlyDispensableCCEO
    | .easternOnlyConditionCCEO826 | .consentAbsentInitiallyThenGiven => true
    | _ => false
  let competent :=
    match s.authority with
    | .apostolicSee => true
    | .diocesanBishop => bishopCanCIC
    | _ => false
  s.consentPresentForSanation && !s.divineImpedimentStillActive && competent

/-- Independent **CCEO 1990 cc. 848–852 & c. 795 §§1–2** radical sanation validity
evaluator:
- Active divine impediment (`c. 850 §2`): NEVER valid.
- Ceased divine impediment (`c. 852`: *impedimenti iuris divini iam cessati*) and
  sacred orders (`c. 795 §2`): strictly reserved to the **Apostolic See**.
- Perpetual vow of chastity & crime/conjugicide (`c. 852 + c. 795 §2`): **Patriarch**
  and Apostolic See are competent; Eparchial Bishop & Latin Diocesan Bishop are not.
- CCEO c. 826 unrevoked condition: blocks sanation while condition persists.
- Latin Diocesan Bishop in a mixed marriage cannot dispense/sanate Eastern-only
  CCEO impediments (`c. 809 §1`, `c. 811 §1`, `c. 826`). -/
def cceoSanatioValid (s : DualCodeSanationCase) : Bool :=
  let hasCCEO826 := decide (s.defect = .easternOnlyConditionCCEO826) || s.compoundEasternCCEO826Cond
  let hasEasternDisp := decide (s.defect = .easternOnlyDispensableCCEO) || s.compoundEasternDispensable
  let eparchialDefectOk :=
    match s.defect with
    | .none | .ecclesiasticalUnreserved | .formDefectOrdinary
    | .layDelegateCommonError1112 | .easternOnlyDispensableCCEO
    | .consentAbsentInitiallyThenGiven => true
    | _ => false
  let patriarchDefectOk :=
    eparchialDefectOk ||
    decide (s.defect = .reservedPontificalVow) ||
    decide (s.defect = .reservedCrime)
  let latinMixedDefectOk :=
    match s.defect with
    | .none | .ecclesiasticalUnreserved | .formDefectOrdinary
    | .layDelegateCommonError1112 | .consentAbsentInitiallyThenGiven => true
    | _ => false
  let competent :=
    match s.authority with
    | .apostolicSee => !hasCCEO826
    | .patriarchCCEO => patriarchDefectOk && !hasCCEO826
    | .eparchialBishopCCEO => eparchialDefectOk && !hasCCEO826
    | .diocesanBishop =>
      decide (s.rite = .mixedLatinEastern) &&
      !hasEasternDisp && !hasCCEO826 && latinMixedDefectOk
    | .localOrdinaryNonBishop => false
  s.consentPresentForSanation && !s.divineImpedimentStillActive && competent

/-- Retroactive canonical start year (CIC cc. 1161 §2, 1162 §2; CCEO cc. 848 §2, 851 §2):
retroacts to `weddingYear` (`T1`) when consent existed at `T1`, but ONLY to
`consentYear` (`T2`) when consent was absent at `T1` and given later. -/
def retroactiveStartYear (s : DualCodeSanationCase) : Nat :=
  match s.defect with
  | .consentAbsentInitiallyThenGiven => s.consentYear
  | _ => s.weddingYear

/-- True iff `childBirthYear` falls in the un-retroacted canonical gap `[T1, T2)`. -/
def childInUnretroactedGap (s : DualCodeSanationCase) : Bool :=
  decide (s.weddingYear ≤ s.childBirthYear ∧ s.childBirthYear < s.retroactiveStartYear)

end DualCodeSanationCase

/-! ### Intersection B — Z3-Synthesized Witnesses & Kernel-Checked Universal Theorems -/

/-- Z3 Witness B1 (`tools/multibook_report.json`): Ceased divine-law impediment
(prior spouse died in 2000; sanation attempted by Latin Diocesan Bishop in 2001). -/
def witnessB1_ceasedDivineDiocesanBishopBarred : DualCodeSanationCase :=
  { rite := .latin
    weddingYear := 2000
    consentYear := 2000
    childBirthYear := 2000
    sanationYear := 2001
    spouseDiedYear := 2000
    defect := .divineImpedimentCeased
    authority := .diocesanBishop
    priorBondExistsAtT1 := true
    priorBondCeasedBeforeT3 := true }

/-- Z3 Witness B2 (`tools/multibook_report.json`): Minimal 1-year retroactivity gap
`[T1=2020, T2=2021)` with `Tc=2020` under CIC c. 1162 §2 / CCEO c. 851 §2. -/
def witnessB2_retroactivityWindowGap : DualCodeSanationCase :=
  { rite := .latin
    weddingYear := 2020
    consentYear := 2021
    childBirthYear := 2020
    sanationYear := 2021
    defect := .consentAbsentInitiallyThenGiven
    consentGivenAtT1 := false
    authority := .diocesanBishop }

/-- Z3 Witness B3a (`tools/multibook_report.json`): Two Latin Catholics with
defective c. 1112 lay delegation + common error cured by Diocesan Bishop *sanatio*. -/
def witnessB3_latinLayDelegateCured : DualCodeSanationCase :=
  { rite := .latin
    defect := .layDelegateCommonError1112
    commonError := true
    authority := .diocesanBishop }

/-- Z3 Witness B3b (`tools/multibook_report.json`): Mixed Latin–Eastern couple
with defective c. 1112 lay delegation + common error + compound Eastern-only
impediment (CCEO c. 809 §1 / c. 811 §1) splitting CIC vs. CCEO *sanatio*. -/
def witnessB3_mixedRiteLayDelegateSplit : DualCodeSanationCase :=
  { rite := .mixedLatinEastern
    defect := .layDelegateCommonError1112
    commonError := true
    compoundEasternDispensable := true
    authority := .diocesanBishop }

/-- **Kernel Certificate B1a (Ceased Divine Impediment Barred Below Pope):**
Even after the divine-law impediment has completely ceased and consent perseveres,
no authority below the Apostolic See (neither Latin Diocesan Bishop, Eastern
Eparchial Bishop, Eastern Patriarch, nor non-bishop Local Ordinary) can validly
grant *sanatio in radice* in EITHER CIC c. 1165 §2 (*quod iam cessavit*) or
CCEO c. 852 (*impedimenti iuris divini iam cessati*). -/
theorem intersectionB_ceased_divine_impediment_papal_only
    (s : DualCodeSanationCase)
    (hdef : s.defect = .divineImpedimentCeased)
    (hnotPope : s.authority ≠ .apostolicSee) :
    s.cicSanatioValid = false ∧ s.cceoSanatioValid = false := by
  cases hauth : s.authority with
  | apostolicSee => exact absurd hauth hnotPope
  | localOrdinaryNonBishop =>
    simp [DualCodeSanationCase.cicSanatioValid, DualCodeSanationCase.cceoSanatioValid, hauth]
  | diocesanBishop =>
    simp [DualCodeSanationCase.cicSanatioValid, DualCodeSanationCase.cceoSanatioValid, hdef, hauth]
  | eparchialBishopCCEO =>
    simp [DualCodeSanationCase.cicSanatioValid, DualCodeSanationCase.cceoSanatioValid, hdef, hauth]
  | patriarchCCEO =>
    simp [DualCodeSanationCase.cicSanatioValid, DualCodeSanationCase.cceoSanatioValid, hdef, hauth]

/-- Positive contrast for B1a: The Apostolic See CAN validly sanate the exact same
ceased divine-law impediment in BOTH Codes (absent CCEO c. 826 condition). -/
theorem certB1_apostolic_see_sanates_ceased_divine_impediment :
    witnessB1_ceasedDivineDiocesanBishopBarred.cicSanatioValid = false ∧
    witnessB1_ceasedDivineDiocesanBishopBarred.cceoSanatioValid = false ∧
    ({ witnessB1_ceasedDivineDiocesanBishopBarred with authority := .apostolicSee }).cicSanatioValid = true ∧
    ({ witnessB1_ceasedDivineDiocesanBishopBarred with authority := .apostolicSee }).cceoSanatioValid = true := by
  decide

/-- **Universal Patriarch vs. Latin Diocesan Bishop *Sanatio* Competence Biconditional
(CCEO c. 852 + c. 795 §2 vs. CIC c. 1165 §2 + c. 1078 §2):**
When natural consent perseveres and no CCEO c. 826 condition is present, an
Eastern Patriarch CAN validly grant *sanatio in radice* while a Latin Diocesan
Bishop CANNOT **if and only if** the defect is `reservedPontificalVow` (public
perpetual vow of chastity) OR `reservedCrime` (conjugicide) — independently
certifying Z3's exhaustive blocking-clause enumeration! -/
theorem intersectionB_patriarch_over_diocesan_bishop_exact_iff
    (d : DualCodeSanationDefect) :
    let sLat : DualCodeSanationCase :=
      { rite := .latin, defect := d, authority := .diocesanBishop }
    let sPat : DualCodeSanationCase :=
      { rite := .eastern, defect := d, authority := .patriarchCCEO }
    (sLat.cicSanatioValid = false ∧ sPat.cceoSanatioValid = true) ↔
    (d = .reservedPontificalVow ∨ d = .reservedCrime) := by
  dsimp only
  cases d <;> decide

/-- **Kernel Certificate B2 & Universal Retroactivity Gap Characterization
(CIC c. 1162 §2 / CCEO c. 851 §2):**
1. Witness B2 achieves valid *sanatio* with minimal 1-year un-retroacted gap
   `[T1=2020, T2=2021)` excluding `Tc=2020`.
2. Universally, `childInUnretroactedGap = true` occurs **if and only if**
   `defect = .consentAbsentInitiallyThenGiven ∧ weddingYear ≤ childBirthYear ∧
   childBirthYear < consentYear`. -/
theorem certB2_and_retroactivity_gap_iff (s : DualCodeSanationCase) :
    (witnessB2_retroactivityWindowGap.cicSanatioValid = true ∧
     witnessB2_retroactivityWindowGap.retroactiveStartYear = 2021 ∧
     witnessB2_retroactivityWindowGap.childInUnretroactedGap = true) ∧
    (s.childInUnretroactedGap = true ↔
      s.defect = .consentAbsentInitiallyThenGiven ∧
      s.weddingYear ≤ s.childBirthYear ∧
      s.childBirthYear < s.consentYear) := by
  constructor
  · decide
  · unfold DualCodeSanationCase.childInUnretroactedGap DualCodeSanationCase.retroactiveStartYear
    cases hdef : s.defect <;> simp <;> omega

/-- **Kernel Certificate B3 (Mixed-Rite *Ecclesia Supplet* vs. *Sanatio in Radice* Split):**
Defective lay delegation under c. 1112 with common error is NOT supplied by literal
c. 144 §2; for two Latin Catholics the Diocesan Bishop cures it via *sanatio in radice*,
whereas for a mixed Latin–Eastern marriage also carrying an Eastern-only impediment
(CCEO c. 809 §1 / c. 811 §1) the Latin Diocesan Bishop's *sanatio* satisfies CIC
alone yet leaves the marriage INVALID under CCEO c. 852. -/
theorem certB3_mixed_rite_ecclesia_supplet_vs_sanatio_split :
    witnessB3_latinLayDelegateCured.ecclesiaSuppletCures = false ∧
    witnessB3_latinLayDelegateCured.cicSanatioValid = true ∧
    witnessB3_mixedRiteLayDelegateSplit.ecclesiaSuppletCures = false ∧
    witnessB3_mixedRiteLayDelegateSplit.cicSanatioValid = true ∧
    witnessB3_mixedRiteLayDelegateSplit.cceoSanatioValid = false := by
  decide

/-- **Universal *Sanatio in Radice* Safety Invariants (Kernel Certification of
All 4 Z3 UNSAT Checks in Query B4):**
1. Active divine/natural-law impediment is NEVER sanable by any authority (CIC c. 1163 §2 / CCEO c. 850 §2).
2. Absent or revoked natural consent is NEVER sanable by any authority (CIC c. 1162 §1 / CCEO c. 851 §1).
3. Sacred orders impediment is NEVER sanable by any authority below the Apostolic See (CIC c. 1165 §2 / CCEO cc. 795 §2, 852).
4. A non-bishop Local Ordinary can NEVER ordinarily grant radical sanation in either Code. -/
theorem intersectionB_universal_sanatio_safety_invariants (s : DualCodeSanationCase) :
    (s.defect = .divineImpedimentStillActive →
      s.cicSanatioValid = false ∧ s.cceoSanatioValid = false) ∧
    (s.naturalConsentPerseveres = false →
      s.cicSanatioValid = false ∧ s.cceoSanatioValid = false) ∧
    (s.defect = .reservedSacredOrders → s.authority ≠ .apostolicSee →
      s.cicSanatioValid = false ∧ s.cceoSanatioValid = false) ∧
    (s.authority = .localOrdinaryNonBishop →
      s.cicSanatioValid = false ∧ s.cceoSanatioValid = false) := by
  refine ⟨?_, ?_, ?_, ?_⟩
  · intro h
    simp [DualCodeSanationCase.cicSanatioValid, DualCodeSanationCase.cceoSanatioValid,
      DualCodeSanationCase.divineImpedimentStillActive, h]
  · intro h
    simp [DualCodeSanationCase.cicSanatioValid, DualCodeSanationCase.cceoSanatioValid,
      DualCodeSanationCase.consentPresentForSanation, h]
  · intro hdef hne
    cases hauth : s.authority with
    | apostolicSee => exact absurd hauth hne
    | localOrdinaryNonBishop | diocesanBishop | eparchialBishopCCEO | patriarchCCEO =>
      simp [DualCodeSanationCase.cicSanatioValid, DualCodeSanationCase.cceoSanatioValid,
        hdef, hauth]
  · intro hauth
    simp [DualCodeSanationCase.cicSanatioValid, DualCodeSanationCase.cceoSanatioValid, hauth]

end CanonLaw.MultiBookBlindHunter
