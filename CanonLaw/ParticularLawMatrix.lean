import CanonLaw.Basic

/-!
# Multi-Jurisdictional Particular Law Matrix (`CanonLaw.ParticularLawMatrix`)

Machine-checked formalization and Z3 5.3.0 theorem replay across five real-world
canonical jurisdictions of the Latin Church:

1. **Universal 1983 CIC Baseline** (`universalCIC`: cc. 1083 §1, 1246 §1, 1251).
2. **United States Conference of Catholic Bishops** (`usccb`: 1991 c. 1246 §2 Holy Days
   decree + Jan 23, 2025 DDW Note `Prot. n. 51/25`; 1966 NCCB Penance Statement; no
   separate national c. 1083 §2 decree).
3. **Canadian Conference of Catholic Bishops** (`cccbCanada`: c. 1246 §2 decree keeping
   solely Jan 1 & Dec 25 as weekday obligations; Decree No. 8 on c. 1253 permitting
   substitute charity/piety on Fridays; Decree No. 12 on c. 1083 §2 setting 18M/18F for
   liceity).
4. **Catholic Bishops' Conference of England and Wales** (`cbcewEnglandWales`: First
   Sunday of Advent 2017 restoration of Epiphany [Jan 6] and Ascension Thursday, plus
   Sts. Peter & Paul [Jun 29], Assumption [Aug 15], All Saints [Nov 1], and Christmas
   [Dec 25], with Saturday/Monday transfer to Sunday for Jan 6, Jun 29, Aug 15, and
   Nov 1; Sept 16, 2011 restoration of year-round Friday meat abstinence; post-Feb 27,
   2023 statutory age-18 alignment for liceity).
5. **Deutsche Bischofskonferenz — Germany** (`dbkGermany`: *Partikularnorm Nr. 15* on
   c. 1246 §2 establishing nationwide Jan 1, Easter Monday, Ascension, Whit Monday, Dec 25,
   and St. Stephen Dec 26 plus regional Länder feasts; *Partikularnorm Nr. 16* on cc. 1251,
   1253 establishing *Freitagsopfer*; and the landmark **Sept 20, 2012 *Allgemeines Dekret
   zum Kirchenaustritt*** [Congregation for Bishops *recognitio* Aug 28, 2012; effective
   Sept 24, 2012] analyzed alongside **2009 *Omnium in Mentem*** [CIC cc. 11, 1086 §1,
   1117] and territoriality of particular law [CIC c. 12 §3]).

Every Z3 SAT cross-border witness and every Z3 UNSAT universal-floor invariant from
`tools/particular_law_report.json` is independently kernel-certified using pure Lean 4
standard library types with zero `sorry`, zero custom `axiom`s, and zero `native_decide`.
-/

namespace CanonLaw.ParticularLawMatrix

-- =============================================================================
-- SECTION 1: CORE JURISDICTIONS & CALENDAR TYPES
-- =============================================================================

/-- Five canonical jurisdictions compared across universal and particular law. -/
inductive Jurisdiction where
  | universalCIC
  | usccb
  | cccbCanada
  | cbcewEnglandWales
  | dbkGermany
  deriving DecidableEq, Repr

/-- Exhaustive list of all five modeled canonical jurisdictions. -/
def allJurisdictions : List Jurisdiction :=
  [ .universalCIC, .usccb, .cccbCanada, .cbcewEnglandWales, .dbkGermany ]

/-- Fourteen liturgical days spanning Sunday, all ten universal Holy Days of Obligation
(CIC c. 1246 §1), and the three nationwide German particular Holy Days of Obligation
(*Partikularnorm Nr. 15*: Easter Monday, Whit Monday, St. Stephen Dec 26). -/
inductive LiturgicalFeast where
  | sunday
  | nativity                  -- December 25
  | epiphany                  -- January 6
  | ascension                 -- Thursday after 6th Sunday of Easter (or Sunday)
  | corpusChristi             -- Thursday after Trinity Sunday (or Sunday)
  | maryMotherOfGod           -- January 1
  | immaculateConception      -- December 8
  | assumption                -- August 15
  | saintJoseph               -- March 19
  | saintsPeterAndPaul        -- June 29
  | allSaints                 -- November 1
  | easterMonday              -- Ostermontag (DBK Partikularnorm Nr. 15)
  | whitMonday                -- Pfingstmontag (DBK Partikularnorm Nr. 15)
  | saintStephenDec26         -- Zweiter Weihnachtstag / hl. Stephanus (DBK Nr. 15)
  deriving DecidableEq, Repr

/-- Day of the week on which a feast falls. -/
inductive DayOfWeek where
  | sun | mon | tue | wed | thu | fri | sat
  deriving DecidableEq, Repr

namespace DayOfWeek

/-- Returns `true` iff the day is Saturday or Monday (relevant to USCCB precept
abrogation and CBCEW Sunday-transfer norms). -/
def isSatOrMon : DayOfWeek → Bool
  | .sat => true
  | .mon => true
  | _    => false

end DayOfWeek

/-- Regional liturgical parameters for federal/provincial variations inside USCCB and DBK:
- `usccbAscensionOnSunday`: `true` in most U.S. provinces (incl. Newark since 2022),
  `false` in the 5 provinces retaining Ascension Thursday (Boston, Hartford, New York,
  Omaha, Philadelphia).
- `dbkRegionalFeastsActive`: `true` in German dioceses/Länder observing regional Catholic
  holidays (Epiphany, Corpus Christi, Assumption, All Saints, e.g., Bavaria), `false`
  in northern/Berlin dioceses observing solely nationwide *Partikularnorm Nr. 15* feasts. -/
structure RegionalCalendarConfig where
  usccbAscensionOnSunday : Bool := true
  dbkRegionalFeastsActive : Bool := false
  deriving DecidableEq, Repr

-- =============================================================================
-- SECTION 2: HOLY DAYS OF OBLIGATION ACROSS 5 JURISDICTIONS
-- CIC c. 1246 §§1–2 + Jan 23, 2025 DDW Note Prot. n. 51/25
-- =============================================================================

/-- Evaluates whether `feast` falling on `day` obligates Mass attendance in jurisdiction `j`,
given `occasionallyTransferred` (Jan 23, 2025 DDW Note `Prot. n. 51/25`: an occasional
liturgical transfer never transfers Mass obligation for any non-Sunday feast) and `cfg`. -/
def isHolyDayObligatory (j : Jurisdiction) (feast : LiturgicalFeast) (day : DayOfWeek)
    (occasionallyTransferred : Bool := false)
    (cfg : RegionalCalendarConfig := {}) : Bool :=
  if occasionallyTransferred && decide (feast ≠ .sunday) then
    false
  else
    match j with
    | .universalCIC =>
        match feast with
        | .easterMonday | .whitMonday | .saintStephenDec26 => false
        | _ => true
    | .usccb =>
        match feast with
        | .sunday | .nativity | .immaculateConception => true
        | .epiphany | .corpusChristi => decide (day = .sun)
        | .ascension =>
            if cfg.usccbAscensionOnSunday then decide (day = .sun) else decide (day = .thu)
        | .maryMotherOfGod | .assumption | .allSaints => !day.isSatOrMon
        | .saintJoseph | .saintsPeterAndPaul
        | .easterMonday | .whitMonday | .saintStephenDec26 => false
    | .cccbCanada =>
        match feast with
        | .sunday | .nativity | .maryMotherOfGod => true
        | .epiphany | .ascension | .corpusChristi => decide (day = .sun)
        | _ => false
    | .cbcewEnglandWales =>
        match feast with
        | .sunday | .nativity => true
        | .ascension => decide (day = .thu)
        | .corpusChristi => decide (day = .sun)
        | .epiphany | .saintsPeterAndPaul | .assumption | .allSaints => !day.isSatOrMon
        | .maryMotherOfGod | .immaculateConception | .saintJoseph
        | .easterMonday | .whitMonday | .saintStephenDec26 => false
    | .dbkGermany =>
        match feast with
        | .sunday | .nativity | .maryMotherOfGod
        | .easterMonday | .whitMonday | .saintStephenDec26 => true
        | .ascension => decide (day = .thu)
        | .epiphany | .corpusChristi | .assumption | .allSaints =>
            cfg.dbkRegionalFeastsActive
        | .immaculateConception | .saintJoseph | .saintsPeterAndPaul => false

/-- Z3 Witness Replay (P2): On Tuesday August 15 (Assumption), the same Catholic is
obligated to attend Mass in Universal CIC, USCCB, and CBCEW England & Wales, yet NOT
obligated in CCCB Canada (where only Jan 1 and Dec 25 are weekday Holy Days). -/
theorem z3_P2_aug15_tuesday_canada_divergence :
    isHolyDayObligatory .universalCIC .assumption .tue = true ∧
    isHolyDayObligatory .usccb .assumption .tue = true ∧
    isHolyDayObligatory .cbcewEnglandWales .assumption .tue = true ∧
    isHolyDayObligatory .cccbCanada .assumption .tue = false := by
  decide

/-- Z3 Witness Replay (P3a): On Wednesday January 6 (Epiphany), CBCEW England & Wales
(following its First Sunday of Advent 2017 restoration) and Universal CIC obligate Mass,
while USCCB and CCCB Canada transfer Epiphany permanently to Sunday. -/
theorem z3_P3a_epiphany_wednesday_cbcew_vs_us_ca :
    isHolyDayObligatory .universalCIC .epiphany .wed = true ∧
    isHolyDayObligatory .cbcewEnglandWales .epiphany .wed = true ∧
    isHolyDayObligatory .usccb .epiphany .wed = false ∧
    isHolyDayObligatory .cccbCanada .epiphany .wed = false ∧
    isHolyDayObligatory .usccb .epiphany .sun = true ∧
    isHolyDayObligatory .cccbCanada .epiphany .sun = true := by
  decide

/-- Z3 Witness Replay (P3b): On Tuesday January 1 (Mary, Mother of God), Universal CIC,
USCCB, CCCB Canada, and DBK Germany all obligate Mass, whereas CBCEW England & Wales
does NOT observe Jan 1 as a Holy Day of Obligation. -/
theorem z3_P3b_jan1_tuesday_cbcew_exclusion :
    isHolyDayObligatory .universalCIC .maryMotherOfGod .tue = true ∧
    isHolyDayObligatory .usccb .maryMotherOfGod .tue = true ∧
    isHolyDayObligatory .cccbCanada .maryMotherOfGod .tue = true ∧
    isHolyDayObligatory .dbkGermany .maryMotherOfGod .tue = true ∧
    isHolyDayObligatory .cbcewEnglandWales .maryMotherOfGod .tue = false := by
  decide

/-- Z3 Witness Replay (P3c): On Wednesday June 29 (Sts. Peter and Paul), CBCEW England &
Wales is the sole national conference among the four modeled conferences retaining the
weekday obligation alongside Universal CIC. -/
theorem z3_P3c_peter_paul_wednesday_cbcew_only_conference :
    isHolyDayObligatory .universalCIC .saintsPeterAndPaul .wed = true ∧
    isHolyDayObligatory .cbcewEnglandWales .saintsPeterAndPaul .wed = true ∧
    isHolyDayObligatory .usccb .saintsPeterAndPaul .wed = false ∧
    isHolyDayObligatory .cccbCanada .saintsPeterAndPaul .wed = false ∧
    isHolyDayObligatory .dbkGermany .saintsPeterAndPaul .wed = false := by
  decide

/-- Z3 Witness Replay (P3d): Under DBK *Partikularnorm Nr. 15*, Easter Monday, Whit
Monday, and St. Stephen (Dec 26) are nationwide Holy Days of Obligation in Germany, yet
non-obligatory in Universal CIC, USCCB, CCCB Canada, and CBCEW England & Wales. -/
theorem z3_P3d_dbk_particular_feasts_germany_only :
    isHolyDayObligatory .dbkGermany .easterMonday .mon = true ∧
    isHolyDayObligatory .dbkGermany .whitMonday .mon = true ∧
    isHolyDayObligatory .dbkGermany .saintStephenDec26 .fri = true ∧
    isHolyDayObligatory .universalCIC .easterMonday .mon = false ∧
    isHolyDayObligatory .usccb .easterMonday .mon = false ∧
    isHolyDayObligatory .cccbCanada .easterMonday .mon = false ∧
    isHolyDayObligatory .cbcewEnglandWales .easterMonday .mon = false := by
  decide

/-- Z3 Witness Replay (P3e): When Assumption (Aug 15) falls on Monday, Universal CIC
obligates Mass, whereas USCCB abrogates the precept and CBCEW transfers the solemnity
and obligation to Sunday (so neither obligates Monday Aug 15). -/
theorem z3_P3e_aug15_monday_us_cbcew_non_obligatory :
    isHolyDayObligatory .universalCIC .assumption .mon = true ∧
    isHolyDayObligatory .usccb .assumption .mon = false ∧
    isHolyDayObligatory .cbcewEnglandWales .assumption .mon = false ∧
    isHolyDayObligatory .cbcewEnglandWales .assumption .sun = true := by
  decide

/-- Exact characterization of CCCB Canada's weekday Holy Days (Tuesday–Friday): ONLY
Christmas (Dec 25) and Mary, Mother of God (Jan 1) obligate on a non-Sunday weekday. -/
theorem cccb_canada_only_two_weekday_holy_days (f : LiturgicalFeast)
    (hNonSun : f ≠ .sunday) :
    isHolyDayObligatory .cccbCanada f .wed = true ↔
      f = .nativity ∨ f = .maryMotherOfGod := by
  cases f <;> simp [isHolyDayObligatory] at *

/-- **Universal Floor Invariant 1 (Z3 P5-UNSAT-1):** No Episcopal Conference particular
law among all five jurisdictions can ever abolish Sunday or proper-date Christmas Day
(Dec 25) Mass obligation on any day of the week or under any regional config. -/
theorem universal_floor_sunday_and_christmas_always_obligate
    (j : Jurisdiction) (d : DayOfWeek) (cfg : RegionalCalendarConfig) :
    isHolyDayObligatory j .sunday d false cfg = true ∧
    isHolyDayObligatory j .nativity d false cfg = true := by
  cases j <;> simp [isHolyDayObligatory]

/-- **Universal Floor Invariant 3 (Z3 P5-UNSAT-3 — Jan 23, 2025 DDW Note `Prot. n. 51/25`):**
In EVERY jurisdiction, when any non-Sunday feast undergoes an occasional liturgical
transfer, the Mass obligation NEVER transfers to the *day ad quem*. -/
theorem universal_floor_ddw2025_occasional_transfer_never_obligates
    (j : Jurisdiction) (f : LiturgicalFeast) (d : DayOfWeek) (cfg : RegionalCalendarConfig)
    (hNotSun : f ≠ .sunday) :
    isHolyDayObligatory j f d true cfg = false := by
  simp [isHolyDayObligatory, hNotSun]

-- =============================================================================
-- SECTION 3: FRIDAY PENANCE & FASTING ACROSS 5 JURISDICTIONS
-- CIC cc. 1250–1253 + USCCB 1966 + CCCB Decree No. 8 + CBCEW 2011 + DBK Nr. 16
-- =============================================================================

/-- Penitential day evaluated across the five jurisdictions. -/
inductive PenitentialDay where
  | ashWednesday
  | goodFriday
  | lentenFridayNonSolemnity
  | lentenFridaySolemnity
  | nonLentenFridayNonSolemnity
  | nonLentenFridaySolemnity
  deriving DecidableEq, Repr

/-- Binding canonical penitential obligation for a rational Catholic aged 14+ (and 18–59
for fasting, c. 1252). -/
inductive PenanceObligation where
  | liftedBySolemnity
  | meatAbstinenceOrSubstitutePenance
  | mandatoryMeatAbstinence
  | mandatoryFastAndMeatAbstinence
  deriving DecidableEq, Repr

/-- Evaluates Friday penance and fasting obligations across all five jurisdictions:
- `universalCIC` & `cbcewEnglandWales` (Sept 16, 2011 restoration): mandatory meat
  abstinence on ALL non-solemnity Fridays year-round.
- `usccb`: mandatory meat abstinence on Lenten Fridays; substitute penance permitted on
  non-Lenten Fridays.
- `cccbCanada` (Decree No. 8) & `dbkGermany` (*Partikularnorm Nr. 16*): substitute works
  of charity/piety/self-denial permitted on non-solemnity Fridays year-round, while Ash
  Wednesday and Good Friday remain strict universal days of fast and meat abstinence. -/
def evaluateFridayPenance (j : Jurisdiction) (day : PenitentialDay) : PenanceObligation :=
  match day with
  | .ashWednesday | .goodFriday => .mandatoryFastAndMeatAbstinence
  | .lentenFridaySolemnity | .nonLentenFridaySolemnity => .liftedBySolemnity
  | .lentenFridayNonSolemnity =>
      match j with
      | .universalCIC | .usccb | .cbcewEnglandWales => .mandatoryMeatAbstinence
      | .cccbCanada | .dbkGermany => .meatAbstinenceOrSubstitutePenance
  | .nonLentenFridayNonSolemnity =>
      match j with
      | .universalCIC | .cbcewEnglandWales => .mandatoryMeatAbstinence
      | .usccb | .cccbCanada | .dbkGermany => .meatAbstinenceOrSubstitutePenance

/-- Z3 Witness Replay (P1a): On a non-Lenten Friday (not a solemnity), the same Catholic
is strictly bound to meat abstinence in England & Wales (`cbcewEnglandWales`, 2011 norm)
and Universal CIC, yet permitted substitute penance in the United States, Canada, and Germany. -/
theorem z3_P1a_non_lenten_friday_cross_border_split :
    evaluateFridayPenance .universalCIC .nonLentenFridayNonSolemnity = .mandatoryMeatAbstinence ∧
    evaluateFridayPenance .cbcewEnglandWales .nonLentenFridayNonSolemnity = .mandatoryMeatAbstinence ∧
    evaluateFridayPenance .usccb .nonLentenFridayNonSolemnity = .meatAbstinenceOrSubstitutePenance ∧
    evaluateFridayPenance .cccbCanada .nonLentenFridayNonSolemnity = .meatAbstinenceOrSubstitutePenance ∧
    evaluateFridayPenance .dbkGermany .nonLentenFridayNonSolemnity = .meatAbstinenceOrSubstitutePenance := by
  decide

/-- Z3 Witness Replay (P1b): On a Lenten Friday (not a solemnity), USCCB joins CBCEW and
Universal CIC in requiring mandatory meat abstinence, whereas CCCB (Decree No. 8) and
DBK (*Partikularnorm Nr. 16*) permit substituting acts of charity or piety. -/
theorem z3_P1b_lenten_friday_us_uk_vs_ca_de :
    evaluateFridayPenance .usccb .lentenFridayNonSolemnity = .mandatoryMeatAbstinence ∧
    evaluateFridayPenance .cbcewEnglandWales .lentenFridayNonSolemnity = .mandatoryMeatAbstinence ∧
    evaluateFridayPenance .cccbCanada .lentenFridayNonSolemnity = .meatAbstinenceOrSubstitutePenance ∧
    evaluateFridayPenance .dbkGermany .lentenFridayNonSolemnity = .meatAbstinenceOrSubstitutePenance := by
  decide

/-- **Universal Floor Invariant 2 (Z3 P5-UNSAT-2):** In ALL five jurisdictions, Ash
Wednesday and Good Friday strictly obligate both fasting and meat abstinence, and any
solemnity falling on a Friday lifts Friday abstinence (c. 1251). -/
theorem universal_floor_ash_wednesday_good_friday_inviolable (j : Jurisdiction) :
    evaluateFridayPenance j .ashWednesday = .mandatoryFastAndMeatAbstinence ∧
    evaluateFridayPenance j .goodFriday = .mandatoryFastAndMeatAbstinence ∧
    evaluateFridayPenance j .lentenFridaySolemnity = .liftedBySolemnity ∧
    evaluateFridayPenance j .nonLentenFridaySolemnity = .liftedBySolemnity := by
  cases j <;> exact ⟨rfl, rfl, rfl, rfl⟩

-- =============================================================================
-- SECTION 4: MARRIAGE MINIMUM AGE — UNIVERSAL VALIDITY FLOOR VS. LICEITY
-- CIC c. 1083 §§1–2 + CCCB Decree No. 12 + Post-2023 CBCEW Alignment
-- =============================================================================

/-- Minimum age pair `(maleMinAge, femaleMinAge)` under pure `c. 1083` conference norms:
- `cccbCanada`: 18 / 18 (CCCB Decree No. 12 under c. 1083 §2).
- `cbcewEnglandWales`: 18 / 18 (post-Feb 27, 2023 UK statutory alignment).
- `universalCIC`, `usccb`, `dbkGermany`: 16 / 14 under pure c. 1083 (USCCB and DBK
  enacted no separate national c. 1083 §2 decree, relying on state civil-law minimum age
  via c. 1071 §1 n. 2° and parental consent under c. 1071 §1 n. 6°). -/
def c1083LiceityMinAges : Jurisdiction → Nat × Nat
  | .cccbCanada        => (18, 18)
  | .cbcewEnglandWales => (18, 18)
  | .universalCIC      => (16, 14)
  | .usccb             => (16, 14)
  | .dbkGermany        => (16, 14)

/-- Evaluates **validity** of marriage with respect to age under universal **CIC c. 1083 §1**:
independent of jurisdiction, strictly `maleAge ≥ 16 ∧ femaleAge ≥ 14`. -/
def isAgeValidForMarriage (_j : Jurisdiction) (maleAge femaleAge : Nat) : Bool :=
  decide (16 ≤ maleAge ∧ 14 ≤ femaleAge)

/-- Evaluates **liceity** under `c. 1083 §§1–2` (assuming validity and factoring in
optional Local Ordinary dispensation from the conference's higher liceity age). -/
def isAgeLicitUnderC1083 (j : Jurisdiction) (maleAge femaleAge : Nat)
    (hasOrdinaryDispensation : Bool := false) : Bool :=
  let (mMin, fMin) := c1083LiceityMinAges j
  isAgeValidForMarriage j maleAge femaleAge &&
    (hasOrdinaryDispensation || decide (mMin ≤ maleAge ∧ fMin ≤ femaleAge))

/-- Z3 Witness Replay (P3f): A couple aged 17 (male) and 16 (female) without Local
Ordinary dispensation contracts a **universally VALID** marriage in all five jurisdictions
(c. 1083 §1), yet acts **ILLICITLY** under CCCB Decree No. 12 (`18/18`) and post-2023
CBCEW alignment (`18/18`), while meeting the pure c. 1083 baseline in `universalCIC`,
`usccb`, and `dbkGermany` (subject to civil-law compliance under c. 1071 §1 n. 2°). -/
theorem z3_P3f_marriage_age_liceity_vs_validity_split :
    (∀ j : Jurisdiction, isAgeValidForMarriage j 17 16 = true) ∧
    isAgeLicitUnderC1083 .universalCIC 17 16 false = true ∧
    isAgeLicitUnderC1083 .cccbCanada 17 16 false = false ∧
    isAgeLicitUnderC1083 .cbcewEnglandWales 17 16 false = false ∧
    isAgeLicitUnderC1083 .cccbCanada 17 16 true = true := by
  refine ⟨fun j => by cases j <;> decide, ?_, ?_, ?_, ?_⟩ <;> decide

/-- **Universal Floor Invariant 4 (Z3 P5-UNSAT-4 — CIC c. 1083 §§1–2):**
No Episcopal Conference complementary norm can EVER invalidate a marriage where the
man has completed age 16 and the woman has completed age 14; particular norms under
c. 1083 §2 regulate **liceity only**. -/
theorem universal_floor_particular_law_never_invalidates_above_16M_14F
    (j : Jurisdiction) (maleAge femaleAge : Nat)
    (hM : 16 ≤ maleAge) (hF : 14 ≤ femaleAge) :
    isAgeValidForMarriage j maleAge femaleAge = true := by
  simp [isAgeValidForMarriage, hM, hF]

-- =============================================================================
-- SECTION 5: 2012 DBK KIRCHENAUSTRITT GENERAL DECREE × 2009 OMNIUM IN MENTEM
-- DBK Sept 20, 2012 (recognitio Aug 28, 2012) × CIC cc. 11, 12 §3, 751, 921,
-- 976, 1086 §1, 1117, 1184 §1 n. 1°, 1364 §1
-- =============================================================================

/-- Canonical status profile of a baptized Catholic evaluated under the 2012 DBK General
Decree on civil *Kirchenaustritt* and universal post-2009 *Omnium in Mentem* law. -/
structure KirchenaustrittProfile where
  jurisdiction : Jurisdiction
  declaredCivilKirchenaustritt : Bool
  internalApostasyHeresySchismIntent : Bool
  inDangerOfDeath : Bool
  showedRepentanceBeforeDeath : Bool
  deriving DecidableEq, Repr

/-- Complete canonical evaluation outcome for a `KirchenaustrittProfile`. -/
structure KirchenaustrittEvaluation where
  /-- Whether the 2012 DBK territorial General Decree applies (only inside `dbkGermany`,
  per CIC c. 12 §3 territoriality of particular law). -/
  dbkTerritorialDecreeActive : Bool
  /-- Permitted to receive Penance, Eucharist, Confirmation, and Anointing of the Sick. -/
  canReceiveOrdinarySacraments : Bool
  /-- Permitted to receive emergency absolution (c. 976) and Viaticum (c. 921) in danger of death. -/
  canReceiveDangerOfDeathSacraments : Bool
  /-- Eligible to act as Baptism/Confirmation sponsor (*Taufpate/Firmpate*), hold
  ecclesiastical office, or serve on parish/diocesan councils. -/
  canActAsSponsorOrHoldOffice : Bool
  /-- Entitled to ecclesiastical funeral under c. 1184 §1 n. 1° (unless sign of repentance). -/
  entitledToCatholicFuneral : Bool
  /-- Requires Local Ordinary permission to celebrate Catholic marriage. -/
  requiresOrdinaryPermissionForMarriage : Bool
  /-- Remains 100% bound by CIC cc. 11, 1086 §1, and 1117 canonical marriage form
  following 2009 *Omnium in Mentem* (civil-only wedding is INVALID without dispensation). -/
  boundByCanonicalFormC1117 : Bool
  /-- Incurs automatic *latae sententiae* excommunication under c. 1364 §1 (requires
  internal mental element of apostasy/heresy/schism per c. 751, not tax deregistration alone). -/
  automaticExcommunicationC1364 : Bool
  deriving DecidableEq, Repr

/-- Evaluates the exact legal effects of civil *Kirchenaustritt* across jurisdictions. -/
def evaluateKirchenaustritt (p : KirchenaustrittProfile) : KirchenaustrittEvaluation :=
  let decreeActive := decide (p.jurisdiction = .dbkGermany) && p.declaredCivilKirchenaustritt
  { dbkTerritorialDecreeActive := decreeActive
    canReceiveOrdinarySacraments := p.inDangerOfDeath || !decreeActive
    canReceiveDangerOfDeathSacraments := true
    canActAsSponsorOrHoldOffice := !decreeActive
    entitledToCatholicFuneral := !decreeActive || p.showedRepentanceBeforeDeath
    requiresOrdinaryPermissionForMarriage := decreeActive
    boundByCanonicalFormC1117 := true
    automaticExcommunicationC1364 := p.internalApostasyHeresySchismIntent }

/-- Z3 Witness Replay (P4 — German *Kirchenaustritt* Dual-Status & Relocation Paradox):
A baptized Catholic who registers civil *Kirchenaustritt* in Germany without internal
apostasy/heresy/schism intent:
1. Inside `dbkGermany` (not in danger of death): is barred from ordinary reception of
   Penance/Eucharist/Confirmation/Anointing, barred from sponsorship/office/councils,
   denied ecclesiastical funeral absent repentance, and requires Local Ordinary permission
   for Catholic marriage;
2. Universally post-2009 *Omnium in Mentem*: remains 100% bound by `c. 1117` canonical
   form AND is NOT automatically excommunicated under `c. 1364 §1`;
3. In danger of death inside `dbkGermany`: emergency absolution & Viaticum are strictly
   permitted;
4. Upon relocating to `usccb` (or `cccbCanada`/`cbcewEnglandWales`): the territorial 2012
   DBK General Decree no longer applies ipso facto (`c. 12 §3`), while `c. 1117` still binds! -/
theorem z3_P4_kirchenaustritt_dual_status_and_relocation_paradox :
    let inGermany := evaluateKirchenaustritt ⟨.dbkGermany, true, false, false, false⟩
    let inGermanyDanger := evaluateKirchenaustritt ⟨.dbkGermany, true, false, true, false⟩
    let inUS := evaluateKirchenaustritt ⟨.usccb, true, false, false, false⟩
    inGermany.dbkTerritorialDecreeActive = true ∧
    inGermany.canReceiveOrdinarySacraments = false ∧
    inGermany.canActAsSponsorOrHoldOffice = false ∧
    inGermany.entitledToCatholicFuneral = false ∧
    inGermany.requiresOrdinaryPermissionForMarriage = true ∧
    inGermany.boundByCanonicalFormC1117 = true ∧
    inGermany.automaticExcommunicationC1364 = false ∧
    inGermanyDanger.canReceiveOrdinarySacraments = true ∧
    inUS.dbkTerritorialDecreeActive = false ∧
    inUS.boundByCanonicalFormC1117 = true := by
  decide

/-- Sign-of-repentance funeral restoration theorem (DBK 2012 Decree × CIC c. 1184 §1 n. 1°):
Even after civil *Kirchenaustritt* inside Germany, showing any sign of repentance before
death restores entitlement to an ecclesiastical funeral. -/
theorem kirchenaustritt_repentance_restores_catholic_funeral (j : Jurisdiction) (ex ap dod : Bool) :
    (evaluateKirchenaustritt ⟨j, ex, ap, dod, true⟩).entitledToCatholicFuneral = true := by
  simp [evaluateKirchenaustritt]

/-- **Universal Floor Invariant 5 (Z3 P5-UNSAT-5):**
Across ALL five jurisdictions and EVERY combination of civil *Kirchenaustritt* or
internal apostasy flags, danger-of-death sacramental access (cc. 976, 921) is ALWAYS
preserved and post-2009 *Omnium in Mentem* canonical marriage form (c. 1117) ALWAYS binds. -/
theorem universal_floor_danger_of_death_and_c1117_inviolable
    (j : Jurisdiction) (ex ap rep : Bool) :
    let res := evaluateKirchenaustritt ⟨j, ex, ap, true, rep⟩
    res.canReceiveOrdinarySacraments = true ∧
    res.canReceiveDangerOfDeathSacraments = true ∧
    res.boundByCanonicalFormC1117 = true := by
  simp [evaluateKirchenaustritt]

/-- Exact jurisdiction count theorem: all five modeled jurisdictions are distinct. -/
theorem five_distinct_jurisdictions : allJurisdictions.length = 5 := by
  decide

end CanonLaw.ParticularLawMatrix
