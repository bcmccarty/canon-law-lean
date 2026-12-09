import CanonLaw.Basic
import CanonLaw.SpecialLawsAndParticular
import CanonLaw.ParticularLawMatrix

/-!
# Gregorian Liturgical Calendar, Easter *Computus*, and Precedence Engine (`CanonLaw.LiturgicalCalendar`)

Pure Lean 4 formalization of the Catholic liturgical calendar, Gregorian date arithmetic,
Easter *computus*, the 1969 *Universal Norms on the Liturgical Year and the General Roman
Calendar* (UNLY) Table of Liturgical Days, automatic solemnity transfer rules, and exact
calendar-date obligation evaluation across five Latin canonical jurisdictions.

## Architectural Scope

1. **Gregorian Date Arithmetic & Julian Day Numbers (Pure `Nat` Kernel Arithmetic):**
   - `CalendarDate`, Gregorian leap-year rules (`isLeapYear`), `daysInMonth`, `isValidDate`,
     `dateToJDN` / `jdnToDate` (Fliegel–Van Flandern / Richards Gregorian formulas in
     underflow-free `Nat` arithmetic for all AD dates), `addDays`, and exact `dayOfWeek`.
2. **Gregorian Easter *Computus* & Movable Feasts:**
   - Meeus/Jones/Butcher Gregorian Easter algorithm (`gregorianEaster`, valid for all
     Gregorian years `year ≥ 1583`), deriving Ash Wednesday (`-46`), Palm Sunday (`-7`),
     Holy Thursday (`-3`), Good Friday (`-2`), Holy Saturday (`-1`), Easter Monday (`+1`),
     Easter Friday (`+5`), Ascension Thursday (`+39`), Pentecost (`+49`), Whit Monday (`+50`),
     Trinity Sunday (`+56`), Corpus Christi Thursday (`+60`), Sacred Heart (`+68`),
     First & Second Sundays of Advent, and Christ the King, together with season predicates
     (`isInLent`, `isInHolyWeek`, `isInEasterOctave`, `isInChristmasOctave`).
3. **UNLY 1969 Table of Liturgical Days (nn. 59–61) & Automatic Transfer Engine:**
   - All 13 liturgical precedence ranks (`I.1` Easter Triduum through `III.13` Ordinary
     Weekdays), with strict total precedence ordering and UNLY n. 24 Easter Octave solemnity
     status.
   - Automatic collision resolution and transfer calculations:
     * **Immaculate Conception (`Dec 8`)** colliding with the 2nd Sunday of Advent →
       transferred to **Monday, Dec 9** (`occasionallyTransferred = true`, triggering the
       Jan 23, 2025 Dicastery for Divine Worship Note `Prot. n. 51/25` non-transfer of Mass
       obligation across all jurisdictions).
     * **St. Joseph (`Mar 19`)** colliding with a Sunday of Lent → **Monday, Mar 20**;
       colliding with **Holy Week** (Palm Sunday through Holy Saturday, per CDW *Notitiae* 42
       [2006] 96) → anticipated to the **Saturday before Palm Sunday** (`palmSunday - 1`).
     * **Annunciation (`Mar 25`)** colliding with a Sunday of Lent → **Monday, Mar 26**;
       colliding with **Holy Week or the Easter Octave** (e.g., `2005`, `2016`, `2024`,
       `2027`, `2029`, `2035`, `2157`) → transferred to the **Monday after the 2nd Sunday of
       Easter** (`gregorianEaster + 8`).
     * **June Solemnity Precedence (UNLY Table n. 3):** Movable Solemnities of the Lord
       (Sacred Heart, Corpus Christi Thursday) take precedence over fixed Solemnities of
       Saints (Nativity of St. John the Baptist on `Jun 24`, Sts. Peter & Paul on `Jun 29`).
4. **Calendar-Exact 5-Conference Obligation & Penance Evaluator:**
   - `evaluateDateObligation` maps any Gregorian date and jurisdiction (`universalCIC`,
     `usccb`, `cccbCanada`, `cbcewEnglandWales`, `dbkGermany`, with U.S. provincial Ascension
     and German Länder parameters) directly onto Mass obligation (`CIC c. 1246`, particular
     norms, and Jan 23, 2025 DDW `Prot. n. 51/25`) and penitential abstinence/fasting rules
     (`CIC cc. 1250–1253`, including UNLY n. 24 Easter Friday and solemnity lifts on Fridays
     except Good Friday).
5. **Machine-Checked Century-Scale *Computus*, Transfer & Divergence Proofs:**
   - Every theorem is kernel-checked with pure Lean 4 standard library primitives: zero
     `sorry`, zero `admit`, zero custom `axiom`s, and zero `native_decide`.
-/

namespace CanonLaw.LiturgicalCalendar

open CanonLaw.ParticularLawMatrix

-- =============================================================================
-- SECTION 1: GREGORIAN DATE ARITHMETIC & JULIAN DAY NUMBERS
-- =============================================================================

/-- A calendar date in the proleptic/reformed Gregorian calendar (`year ≥ 1`). -/
structure CalendarDate where
  year : Nat
  month : Nat
  day : Nat
  deriving DecidableEq, Repr

/-- Gregorian leap-year rule (intercalary bull *Inter gravissimas*, 1582): divisible by 4,
except century years not divisible by 400. -/
def isLeapYear (year : Nat) : Bool :=
  (decide (year % 4 = 0) && decide (year % 100 ≠ 0)) || decide (year % 400 = 0)

/-- Number of calendar days in `(year, month)` (`0` if `month` is outside `1..12`). -/
def daysInMonth (year month : Nat) : Nat :=
  match month with
  | 1 | 3 | 5 | 7 | 8 | 10 | 12 => 31
  | 4 | 6 | 9 | 11 => 30
  | 2 => if isLeapYear year then 29 else 28
  | _ => 0

/-- Returns `true` iff `d` is a valid Gregorian calendar date (`year ≥ 1`, `1 ≤ month ≤ 12`,
`1 ≤ day ≤ daysInMonth d.year d.month`). -/
def isValidDate (d : CalendarDate) : Bool :=
  decide (1 ≤ d.year) &&
  decide (1 ≤ d.month) &&
  decide (d.month ≤ 12) &&
  decide (1 ≤ d.day) &&
  decide (d.day ≤ daysInMonth d.year d.month)

/-- Converts a Gregorian calendar date (`year ≥ 1`, `1 ≤ month ≤ 12`) to its astronomical
Julian Day Number (JDN) using the Fliegel–Van Flandern / Richards formula in pure
underflow-free `Nat` arithmetic. -/
def dateToJDN (d : CalendarDate) : Nat :=
  let a := (14 - d.month) / 12
  let y2 := d.year + 4800 - a
  let m2 := d.month + 12 * a - 3
  let pos := d.day + (153 * m2 + 2) / 5 + 365 * y2 + y2 / 4 + y2 / 400
  let neg := y2 / 100 + 32045
  pos - neg

/-- Inverse conversion from a Gregorian Julian Day Number (`j ≥ 1721426`, i.e., AD `0001-01-01`
and later) back to a `CalendarDate` in pure underflow-free `Nat` arithmetic. -/
def jdnToDate (j : Nat) : CalendarDate :=
  let a := j + 32044
  let b := (4 * a + 3) / 146097
  let c := a - (146097 * b) / 4
  let d := (4 * c + 3) / 1461
  let e := c - (1461 * d) / 4
  let m := (5 * e + 2) / 153
  let day := e - (153 * m + 2) / 5 + 1
  let month := m + 3 - 12 * (m / 10)
  let year := 100 * b + d + m / 10 - 4800
  { year := year, month := month, day := day }

/-- Shifts a Gregorian calendar date by a signed integer number of days. -/
def addDays (d : CalendarDate) (offset : Int) : CalendarDate :=
  let j : Int := (dateToJDN d : Int) + offset
  jdnToDate j.toNat

/-- Day-of-week index (`0 = Sun, 1 = Mon, 2 = Tue, 3 = Wed, 4 = Thu, 5 = Fri, 6 = Sat`)
derived directly from the Julian Day Number (`JDN 0` = Monday, so `(JDN + 1) % 7` yields
`0` for Sunday). -/
def dayOfWeekNum (d : CalendarDate) : Nat :=
  (dateToJDN d + 1) % 7

/-- Exact Gregorian day of the week, returning `ParticularLawMatrix.DayOfWeek`. -/
def dayOfWeek (d : CalendarDate) : DayOfWeek :=
  match dayOfWeekNum d with
  | 0 => .sun
  | 1 => .mon
  | 2 => .tue
  | 3 => .wed
  | 4 => .thu
  | 5 => .fri
  | _ => .sat

/-- Strict JDN-based chronological comparison (`d₁ ≤ d₂`). -/
def dateLE (d₁ d₂ : CalendarDate) : Bool :=
  decide (dateToJDN d₁ ≤ dateToJDN d₂)

/-- Strict JDN-based chronological comparison (`d₁ < d₂`). -/
def dateLT (d₁ d₂ : CalendarDate) : Bool :=
  decide (dateToJDN d₁ < dateToJDN d₂)

-- =============================================================================
-- SECTION 2: GREGORIAN EASTER COMPUTUS & MOVABLE FEASTS
-- =============================================================================

/-- Meeus/Jones/Butcher Gregorian Easter *computus* (valid for every Gregorian year
`year ≥ 1583`) in pure underflow-free `Nat` arithmetic. -/
def gregorianEaster (year : Nat) : CalendarDate :=
  let a := year % 19
  let b := year / 100
  let c := year % 100
  let d := b / 4
  let e := b % 4
  let f := (b + 8) / 25
  let g := (b + 1 - f) / 3
  let h := (19 * a + b + 15 - d - g) % 30
  let i := c / 4
  let k := c % 4
  let l := (32 + 2 * e + 2 * i - h - k) % 7
  let m := (a + 11 * h + 22 * l) / 451
  let n := h + l + 114 - 7 * m
  let month := n / 31
  let day := (n % 31) + 1
  { year := year, month := month, day := day }

/-- Checks that `d` lies within the canonical Gregorian Easter bounds: March 22 through
April 25 inclusive (`[Mar 22, Apr 25]`). -/
def inEasterBounds (d : CalendarDate) : Bool :=
  (decide (d.month = 3) && decide (22 ≤ d.day) && decide (d.day ≤ 31)) ||
  (decide (d.month = 4) && decide (1 ≤ d.day) && decide (d.day ≤ 25))

/-- Ash Wednesday: 46 days before Easter Sunday (beginning of Lent, UNLY n. 28). -/
def ashWednesday (year : Nat) : CalendarDate :=
  addDays (gregorianEaster year) (-46)

/-- Palm Sunday of the Passion of the Lord: 7 days before Easter Sunday. -/
def palmSunday (year : Nat) : CalendarDate :=
  addDays (gregorianEaster year) (-7)

/-- Holy Thursday (Thursday of the Lord's Supper): 3 days before Easter Sunday. -/
def holyThursday (year : Nat) : CalendarDate :=
  addDays (gregorianEaster year) (-3)

/-- Good Friday of the Passion of the Lord: 2 days before Easter Sunday. -/
def goodFriday (year : Nat) : CalendarDate :=
  addDays (gregorianEaster year) (-2)

/-- Holy Saturday: 1 day before Easter Sunday. -/
def holySaturday (year : Nat) : CalendarDate :=
  addDays (gregorianEaster year) (-1)

/-- Easter Monday (*Ostermontag*): 1 day after Easter Sunday. -/
def easterMonday (year : Nat) : CalendarDate :=
  addDays (gregorianEaster year) 1

/-- Friday in the Octave of Easter: 5 days after Easter Sunday (celebrated as a Solemnity of
the Lord under UNLY n. 24). -/
def easterFriday (year : Nat) : CalendarDate :=
  addDays (gregorianEaster year) 5

/-- Second Sunday of Easter (Octave Day of Easter): 7 days after Easter Sunday. -/
def secondSundayOfEaster (year : Nat) : CalendarDate :=
  addDays (gregorianEaster year) 7

/-- Monday after the Second Sunday of Easter: 8 days after Easter Sunday (the UNLY n. 60
transfer destination for the Annunciation when March 25 falls in Holy Week or the Easter
Octave). -/
def mondayAfterEasterOctave (year : Nat) : CalendarDate :=
  addDays (gregorianEaster year) 8

/-- Solemnity of the Ascension of the Lord (proper Thursday date): 39 days after Easter
Sunday (40th day of Easter). -/
def ascensionThursday (year : Nat) : CalendarDate :=
  addDays (gregorianEaster year) 39

/-- Solemnity of Pentecost: 49 days after Easter Sunday (50th day of Easter). -/
def pentecost (year : Nat) : CalendarDate :=
  addDays (gregorianEaster year) 49

/-- Whit Monday (*Pfingstmontag* / Obligatory Memorial of the BVM, Mother of the Church):
50 days after Easter Sunday. -/
def whitMonday (year : Nat) : CalendarDate :=
  addDays (gregorianEaster year) 50

/-- Solemnity of the Most Holy Trinity: 56 days after Easter Sunday (Sunday after Pentecost). -/
def trinitySunday (year : Nat) : CalendarDate :=
  addDays (gregorianEaster year) 56

/-- Solemnity of the Most Holy Body and Blood of Christ (Corpus Christi, proper Thursday
date): 60 days after Easter Sunday. -/
def corpusChristiThursday (year : Nat) : CalendarDate :=
  addDays (gregorianEaster year) 60

/-- Solemnity of the Most Sacred Heart of Jesus: 68 days after Easter Sunday (always the
Friday after the Second Sunday after Pentecost). -/
def sacredHeart (year : Nat) : CalendarDate :=
  addDays (gregorianEaster year) 68

/-- First Sunday of Advent: the 4th Sunday strictly preceding Christmas Day (December 25),
always falling between November 27 and December 3 inclusive (UNLY n. 40). -/
def firstSundayOfAdvent (year : Nat) : CalendarDate :=
  let dec25 : CalendarDate := { year := year, month := 12, day := 25 }
  let w := dayOfWeekNum dec25
  let offset : Int := if w = 0 then -28 else -((21 + w : Nat) : Int)
  addDays dec25 offset

/-- Second Sunday of Advent: 7 days after the First Sunday of Advent (always falling between
December 4 and December 10 inclusive). -/
def secondSundayOfAdvent (year : Nat) : CalendarDate :=
  addDays (firstSundayOfAdvent year) 7

/-- Third Sunday of Advent (*Gaudete* Sunday): 14 days after the First Sunday of Advent. -/
def thirdSundayOfAdvent (year : Nat) : CalendarDate :=
  addDays (firstSundayOfAdvent year) 14

/-- Fourth Sunday of Advent: 21 days after the First Sunday of Advent. -/
def fourthSundayOfAdvent (year : Nat) : CalendarDate :=
  addDays (firstSundayOfAdvent year) 21

/-- Solemnity of Our Lord Jesus Christ, King of the Universe: the last Sunday of Ordinary
Time, 7 days before the First Sunday of Advent. -/
def christTheKing (year : Nat) : CalendarDate :=
  addDays (firstSundayOfAdvent year) (-7)

/-- Returns `true` iff `d` falls within the Season of Lent: Ash Wednesday through Holy
Thursday inclusive (UNLY n. 28: Lent concludes before the Evening Mass of the Lord's
Supper). -/
def isInLent (d : CalendarDate) : Bool :=
  dateLE (ashWednesday d.year) d && dateLE d (holyThursday d.year)

/-- Returns `true` iff `d` falls within Holy Week: Palm Sunday through Holy Saturday
inclusive (UNLY n. 31). -/
def isInHolyWeek (d : CalendarDate) : Bool :=
  dateLE (palmSunday d.year) d && dateLE d (holySaturday d.year)

/-- Returns `true` iff `d` falls within the Octave of Easter: Easter Sunday through the
Second Sunday of Easter inclusive (UNLY n. 24). -/
def isInEasterOctave (d : CalendarDate) : Bool :=
  dateLE (gregorianEaster d.year) d && dateLE d (secondSundayOfEaster d.year)

/-- Returns `true` iff `d` falls on a day within the Octave of the Nativity (Dec 26–31). -/
def isInChristmasOctave (d : CalendarDate) : Bool :=
  decide (d.month = 12) && decide (26 ≤ d.day) && decide (d.day ≤ 31)

/-- Returns `true` iff `d` is a Sunday of Lent (1st Sunday of Lent through Palm Sunday). -/
def isSundayOfLent (d : CalendarDate) : Bool :=
  decide (dayOfWeek d = .sun) && dateLT (ashWednesday d.year) d && dateLE d (palmSunday d.year)

/-- Returns `true` iff `d` is a Sunday of Easter (2nd Sunday of Easter through Pentecost). -/
def isSundayOfEaster (d : CalendarDate) : Bool :=
  decide (dayOfWeek d = .sun) && dateLT (gregorianEaster d.year) d && dateLE d (pentecost d.year)

-- =============================================================================
-- SECTION 3: UNLY 1969 TABLE OF LITURGICAL DAYS (RANKS I.1–III.13, nn. 59–61)
--            & AUTOMATIC TRANSFER ENGINE
-- =============================================================================

/-- The 13 liturgical precedence ranks established by the *Universal Norms on the Liturgical
Year and the General Roman Calendar* (UNLY, 1969, Table of Liturgical Days, nn. 59–61). -/
inductive LiturgicalRank where
  /-- **I.1**: Easter Triduum of the Lord's Passion and Resurrection. -/
  | I_1_easterTriduum
  /-- **I.2**: Nativity, Epiphany, Ascension, Pentecost; Sundays of Advent, Lent, and Easter;
  Ash Wednesday; Weekdays of Holy Week (Mon–Thu); Days within the Octave of Easter. -/
  | I_2_primaryFeastsAndPrivilegedSeasons
  /-- **I.3**: Solemnities of the Lord, BVM, and Saints in the General Calendar;
  Commemoration of All the Faithful Departed (All Souls, Nov 2). -/
  | I_3_generalSolemnitiesAndAllSouls
  /-- **I.4**: Proper Solemnities (principal patron, church dedication/title, religious founder). -/
  | I_4_properSolemnities
  /-- **II.5**: Feasts of the Lord inscribed in the General Calendar. -/
  | II_5_feastsOfTheLord
  /-- **II.6**: Sundays of Christmas Time and Sundays in Ordinary Time. -/
  | II_6_sundaysChristmasAndOrdinaryTime
  /-- **II.7**: Feasts of the BVM and of the Saints in the General Calendar. -/
  | II_7_generalFeastsOfBVMAndSaints
  /-- **II.8**: Proper Feasts. -/
  | II_8_properFeasts
  /-- **II.9**: Weekdays of Advent (Dec 17–24), Days within the Octave of Christmas (Dec 26–31),
  and Weekdays of Lent (outside Holy Week). -/
  | II_9_privilegedWeekdays
  /-- **III.10**: Obligatory Memorials in the General Calendar. -/
  | III_10_generalObligatoryMemorials
  /-- **III.11**: Proper Obligatory Memorials. -/
  | III_11_properObligatoryMemorials
  /-- **III.12**: Optional Memorials. -/
  | III_12_optionalMemorials
  /-- **III.13**: Ordinary Weekdays of Advent (up to Dec 16), Christmas Time, Easter Time,
  and Ordinary Time. -/
  | III_13_ordinaryWeekdays
  deriving DecidableEq, Repr

namespace LiturgicalRank

/-- Exhaustive ordered list of all 13 UNLY Table of Liturgical Days ranks (`I.1`–`III.13`). -/
def allRanks : List LiturgicalRank :=
  [ .I_1_easterTriduum
  , .I_2_primaryFeastsAndPrivilegedSeasons
  , .I_3_generalSolemnitiesAndAllSouls
  , .I_4_properSolemnities
  , .II_5_feastsOfTheLord
  , .II_6_sundaysChristmasAndOrdinaryTime
  , .II_7_generalFeastsOfBVMAndSaints
  , .II_8_properFeasts
  , .II_9_privilegedWeekdays
  , .III_10_generalObligatoryMemorials
  , .III_11_properObligatoryMemorials
  , .III_12_optionalMemorials
  , .III_13_ordinaryWeekdays ]

/-- Exact numerical rank `1..13` in the UNLY 1969 Table of Liturgical Days (lower number =
higher liturgical precedence). -/
def rankNumber : LiturgicalRank → Nat
  | .I_1_easterTriduum => 1
  | .I_2_primaryFeastsAndPrivilegedSeasons => 2
  | .I_3_generalSolemnitiesAndAllSouls => 3
  | .I_4_properSolemnities => 4
  | .II_5_feastsOfTheLord => 5
  | .II_6_sundaysChristmasAndOrdinaryTime => 6
  | .II_7_generalFeastsOfBVMAndSaints => 7
  | .II_8_properFeasts => 8
  | .II_9_privilegedWeekdays => 9
  | .III_10_generalObligatoryMemorials => 10
  | .III_11_properObligatoryMemorials => 11
  | .III_12_optionalMemorials => 12
  | .III_13_ordinaryWeekdays => 13

/-- Major Roman-numeral group (`1` for Group I, `2` for Group II, `3` for Group III) in the
UNLY Table of Liturgical Days. -/
def tableGroup (r : LiturgicalRank) : Nat :=
  if r.rankNumber ≤ 4 then 1
  else if r.rankNumber ≤ 9 then 2
  else 3

/-- Returns `true` iff liturgical rank `a` strictly outranks `b` in the UNLY Table (n. 59). -/
def outranks (a b : LiturgicalRank) : Bool :=
  decide (a.rankNumber < b.rankNumber)

end LiturgicalRank

/-- Liturgical celebrations resolved by the General Roman Calendar precedence engine. -/
inductive LiturgicalCelebration where
  -- Easter Triduum & Paschal Cycle (I.1 & I.2)
  | easterSunday
  | holyThursday
  | goodFriday
  | holySaturday
  | palmSunday
  | weekdayOfHolyWeek
  | easterMonday
  | easterOctaveDay
  | ashWednesday
  | ascensionThursday
  | pentecost
  | whitMonday
  -- Privileged Sundays (I.2)
  | sundayOfAdvent (week : Nat)
  | sundayOfLent
  | sundayOfEaster
  -- General Calendar Solemnities (I.2 & I.3)
  | nativity
  | epiphany
  | maryMotherOfGod
  | saintJoseph
  | annunciation
  | trinitySunday
  | corpusChristiThursday
  | sacredHeart
  | nativityOfJohnBaptist
  | saintsPeterAndPaul
  | assumption
  | allSaints
  | christTheKing
  | immaculateConception
  -- Other notable calendar days
  | allSouls
  | saintStephenDec26
  | sundayOrdinaryOrChristmas
  | privilegedWeekday
  | ordinaryWeekday
  deriving DecidableEq, Repr

/-- Exact observed date of the **Solemnity of the Immaculate Conception** (proper date `Dec 8`):
if `Dec 8` falls on a Sunday (necessarily the 2nd Sunday of Advent, Rank `I.2`), it is
occasionally transferred to **Monday, Dec 9** (UNLY n. 60). -/
def observedImmaculateConceptionDate (year : Nat) : CalendarDate :=
  let dec8 : CalendarDate := { year := year, month := 12, day := 8 }
  if dayOfWeek dec8 = .sun then
    { year := year, month := 12, day := 9 }
  else
    dec8

/-- Exact observed date of the **Solemnity of St. Joseph** (proper date `Mar 19`):
1. If `Mar 19` falls during **Holy Week** (Palm Sunday through Holy Saturday), per the
   Congregation for Divine Worship directive (*Notitiae* 42 [2006] 96), it is anticipated to
   the **Saturday preceding Palm Sunday** (`palmSunday - 1`).
2. Else if `Mar 19` falls on a **Sunday of Lent**, per UNLY n. 60, it is transferred to
   **Monday, Mar 20**.
3. Otherwise it is celebrated on its proper date **March 19**. -/
def observedSaintJosephDate (year : Nat) : CalendarDate :=
  let mar19 : CalendarDate := { year := year, month := 3, day := 19 }
  if isInHolyWeek mar19 then
    addDays (palmSunday year) (-1)
  else if dayOfWeek mar19 = .sun then
    { year := year, month := 3, day := 20 }
  else
    mar19

/-- Exact observed date of the **Solemnity of the Annunciation of the Lord** (proper date
`Mar 25`):
1. If `Mar 25` falls during **Holy Week** or the **Octave of Easter** (Palm Sunday through
   the 2nd Sunday of Easter inclusive), per UNLY n. 60, it is transferred to the **Monday
   after the 2nd Sunday of Easter** (`gregorianEaster + 8`).
2. Else if `Mar 25` falls on a **Sunday of Lent**, per UNLY n. 60, it is transferred to
   **Monday, Mar 26**.
3. Otherwise it is celebrated on its proper date **March 25**. -/
def observedAnnunciationDate (year : Nat) : CalendarDate :=
  let mar25 : CalendarDate := { year := year, month := 3, day := 25 }
  if isInHolyWeek mar25 || isInEasterOctave mar25 then
    mondayAfterEasterOctave year
  else if dayOfWeek mar25 = .sun then
    { year := year, month := 3, day := 26 }
  else
    mar25

/-- Result of applying the UNLY 1969 Table of Liturgical Days and transfer engine to a
specific Gregorian calendar date `d`. -/
structure LiturgicalDayResolution where
  celebration : LiturgicalCelebration
  rank : LiturgicalRank
  /-- `true` iff this day carries solemnity rank for CIC c. 1251 Friday abstinence lifts
  (including all 8 days of the Easter Octave per UNLY n. 24, and excluding Good Friday and
  All Souls). -/
  isSolemnity : Bool
  /-- `some orig` iff the celebration on `d` was occasionally transferred or anticipated from
  its proper calendar date `orig` due to a precedence collision. -/
  transferredFrom : Option CalendarDate
  /-- `true` iff `transferredFrom.isSome` (activating Jan 23, 2025 DDW Note `Prot. n. 51/25`). -/
  occasionallyTransferred : Bool
  /-- Corresponding `ParticularLawMatrix.LiturgicalFeast` when applicable to Mass obligation. -/
  holyDayFeast : Option LiturgicalFeast
  deriving DecidableEq, Repr

/-- Resolves the winning liturgical celebration, UNLY 1969 precedence rank, solemnity status,
and transfer metadata for any Gregorian date `d`. -/
def resolveLiturgicalDay (d : CalendarDate) : LiturgicalDayResolution :=
  let y := d.year
  let dow := dayOfWeek d
  -- Group I.1: Easter Triduum
  if d = gregorianEaster y then
    { celebration := .easterSunday, rank := .I_1_easterTriduum, isSolemnity := true
    , transferredFrom := none, occasionallyTransferred := false, holyDayFeast := some .sunday }
  else if d = holyThursday y then
    { celebration := .holyThursday, rank := .I_1_easterTriduum, isSolemnity := false
    , transferredFrom := none, occasionallyTransferred := false, holyDayFeast := none }
  else if d = goodFriday y then
    { celebration := .goodFriday, rank := .I_1_easterTriduum, isSolemnity := false
    , transferredFrom := none, occasionallyTransferred := false, holyDayFeast := none }
  else if d = holySaturday y then
    { celebration := .holySaturday, rank := .I_1_easterTriduum, isSolemnity := false
    , transferredFrom := none, occasionallyTransferred := false, holyDayFeast := none }
  -- Group I.2: Primary Feasts, Privileged Seasons, Holy Week, Easter Octave
  else if d = { year := y, month := 12, day := 25 } then
    { celebration := .nativity, rank := .I_2_primaryFeastsAndPrivilegedSeasons, isSolemnity := true
    , transferredFrom := none, occasionallyTransferred := false, holyDayFeast := some .nativity }
  else if d = { year := y, month := 1, day := 6 } then
    { celebration := .epiphany, rank := .I_2_primaryFeastsAndPrivilegedSeasons, isSolemnity := true
    , transferredFrom := none, occasionallyTransferred := false, holyDayFeast := some .epiphany }
  else if d = ascensionThursday y then
    { celebration := .ascensionThursday, rank := .I_2_primaryFeastsAndPrivilegedSeasons
    , isSolemnity := true, transferredFrom := none, occasionallyTransferred := false
    , holyDayFeast := some .ascension }
  else if d = pentecost y then
    { celebration := .pentecost, rank := .I_2_primaryFeastsAndPrivilegedSeasons, isSolemnity := true
    , transferredFrom := none, occasionallyTransferred := false, holyDayFeast := some .sunday }
  else if d = ashWednesday y then
    { celebration := .ashWednesday, rank := .I_2_primaryFeastsAndPrivilegedSeasons
    , isSolemnity := false, transferredFrom := none, occasionallyTransferred := false
    , holyDayFeast := none }
  else if d = palmSunday y then
    { celebration := .palmSunday, rank := .I_2_primaryFeastsAndPrivilegedSeasons
    , isSolemnity := false, transferredFrom := none, occasionallyTransferred := false
    , holyDayFeast := some .sunday }
  else if isInHolyWeek d then
    { celebration := .weekdayOfHolyWeek, rank := .I_2_primaryFeastsAndPrivilegedSeasons
    , isSolemnity := false, transferredFrom := none, occasionallyTransferred := false
    , holyDayFeast := none }
  else if d = easterMonday y then
    { celebration := .easterMonday, rank := .I_2_primaryFeastsAndPrivilegedSeasons
    , isSolemnity := true, transferredFrom := none, occasionallyTransferred := false
    , holyDayFeast := some .easterMonday }
  else if isInEasterOctave d then
    if dow = .sun then
      { celebration := .sundayOfEaster, rank := .I_2_primaryFeastsAndPrivilegedSeasons
      , isSolemnity := true, transferredFrom := none, occasionallyTransferred := false
      , holyDayFeast := some .sunday }
    else
      -- UNLY n. 24: all 8 days of the Easter Octave are celebrated as Solemnities of the Lord
      { celebration := .easterOctaveDay, rank := .I_2_primaryFeastsAndPrivilegedSeasons
      , isSolemnity := true, transferredFrom := none, occasionallyTransferred := false
      , holyDayFeast := none }
  else if d = firstSundayOfAdvent y then
    { celebration := .sundayOfAdvent 1, rank := .I_2_primaryFeastsAndPrivilegedSeasons
    , isSolemnity := false, transferredFrom := none, occasionallyTransferred := false
    , holyDayFeast := some .sunday }
  else if d = secondSundayOfAdvent y then
    { celebration := .sundayOfAdvent 2, rank := .I_2_primaryFeastsAndPrivilegedSeasons
    , isSolemnity := false, transferredFrom := none, occasionallyTransferred := false
    , holyDayFeast := some .sunday }
  else if d = thirdSundayOfAdvent y then
    { celebration := .sundayOfAdvent 3, rank := .I_2_primaryFeastsAndPrivilegedSeasons
    , isSolemnity := false, transferredFrom := none, occasionallyTransferred := false
    , holyDayFeast := some .sunday }
  else if d = fourthSundayOfAdvent y then
    { celebration := .sundayOfAdvent 4, rank := .I_2_primaryFeastsAndPrivilegedSeasons
    , isSolemnity := false, transferredFrom := none, occasionallyTransferred := false
    , holyDayFeast := some .sunday }
  else if isSundayOfLent d then
    { celebration := .sundayOfLent, rank := .I_2_primaryFeastsAndPrivilegedSeasons
    , isSolemnity := false, transferredFrom := none, occasionallyTransferred := false
    , holyDayFeast := some .sunday }
  else if isSundayOfEaster d then
    { celebration := .sundayOfEaster, rank := .I_2_primaryFeastsAndPrivilegedSeasons
    , isSolemnity := false, transferredFrom := none, occasionallyTransferred := false
    , holyDayFeast := some .sunday }
  -- Group I.3: Solemnities of the Lord (take precedence over Solemnities of Saints on collision)
  else if d = trinitySunday y then
    { celebration := .trinitySunday, rank := .I_3_generalSolemnitiesAndAllSouls
    , isSolemnity := true, transferredFrom := none, occasionallyTransferred := false
    , holyDayFeast := some .sunday }
  else if d = corpusChristiThursday y then
    { celebration := .corpusChristiThursday, rank := .I_3_generalSolemnitiesAndAllSouls
    , isSolemnity := true, transferredFrom := none, occasionallyTransferred := false
    , holyDayFeast := some .corpusChristi }
  else if d = sacredHeart y then
    { celebration := .sacredHeart, rank := .I_3_generalSolemnitiesAndAllSouls
    , isSolemnity := true, transferredFrom := none, occasionallyTransferred := false
    , holyDayFeast := none }
  else if d = christTheKing y then
    { celebration := .christTheKing, rank := .I_3_generalSolemnitiesAndAllSouls
    , isSolemnity := true, transferredFrom := none, occasionallyTransferred := false
    , holyDayFeast := some .sunday }
  else if d = observedAnnunciationDate y then
    let proper : CalendarDate := { year := y, month := 3, day := 25 }
    let moved := decide (d ≠ proper)
    { celebration := .annunciation, rank := .I_3_generalSolemnitiesAndAllSouls
    , isSolemnity := true
    , transferredFrom := if moved then some proper else none
    , occasionallyTransferred := moved
    , holyDayFeast := none }
  -- Group I.3: General Solemnities of the BVM and Saints (and All Souls)
  else if d = { year := y, month := 1, day := 1 } then
    { celebration := .maryMotherOfGod, rank := .I_3_generalSolemnitiesAndAllSouls
    , isSolemnity := true, transferredFrom := none, occasionallyTransferred := false
    , holyDayFeast := some .maryMotherOfGod }
  else if d = observedSaintJosephDate y then
    let proper : CalendarDate := { year := y, month := 3, day := 19 }
    let moved := decide (d ≠ proper)
    { celebration := .saintJoseph, rank := .I_3_generalSolemnitiesAndAllSouls
    , isSolemnity := true
    , transferredFrom := if moved then some proper else none
    , occasionallyTransferred := moved
    , holyDayFeast := some .saintJoseph }
  else if d = { year := y, month := 6, day := 24 } then
    { celebration := .nativityOfJohnBaptist, rank := .I_3_generalSolemnitiesAndAllSouls
    , isSolemnity := true, transferredFrom := none, occasionallyTransferred := false
    , holyDayFeast := if dow = .sun then some .sunday else none }
  else if d = { year := y, month := 6, day := 29 } then
    { celebration := .saintsPeterAndPaul, rank := .I_3_generalSolemnitiesAndAllSouls
    , isSolemnity := true, transferredFrom := none, occasionallyTransferred := false
    , holyDayFeast := some .saintsPeterAndPaul }
  else if d = { year := y, month := 8, day := 15 } then
    { celebration := .assumption, rank := .I_3_generalSolemnitiesAndAllSouls
    , isSolemnity := true, transferredFrom := none, occasionallyTransferred := false
    , holyDayFeast := some .assumption }
  else if d = { year := y, month := 11, day := 1 } then
    { celebration := .allSaints, rank := .I_3_generalSolemnitiesAndAllSouls
    , isSolemnity := true, transferredFrom := none, occasionallyTransferred := false
    , holyDayFeast := some .allSaints }
  else if d = { year := y, month := 11, day := 2 } then
    { celebration := .allSouls, rank := .I_3_generalSolemnitiesAndAllSouls
    , isSolemnity := false, transferredFrom := none, occasionallyTransferred := false
    , holyDayFeast := if dow = .sun then some .sunday else none }
  else if d = observedImmaculateConceptionDate y then
    let proper : CalendarDate := { year := y, month := 12, day := 8 }
    let moved := decide (d ≠ proper)
    { celebration := .immaculateConception, rank := .I_3_generalSolemnitiesAndAllSouls
    , isSolemnity := true
    , transferredFrom := if moved then some proper else none
    , occasionallyTransferred := moved
    , holyDayFeast := some .immaculateConception }
  -- Group II.6: Sundays of Christmas Time and Ordinary Time
  else if dow = .sun then
    { celebration := .sundayOrdinaryOrChristmas, rank := .II_6_sundaysChristmasAndOrdinaryTime
    , isSolemnity := false, transferredFrom := none, occasionallyTransferred := false
    , holyDayFeast := some .sunday }
  -- Group II.7: Feast of St. Stephen (Dec 26; nationwide Holy Day in DBK Partikularnorm Nr. 15)
  else if d = { year := y, month := 12, day := 26 } then
    { celebration := .saintStephenDec26, rank := .II_7_generalFeastsOfBVMAndSaints
    , isSolemnity := false, transferredFrom := none, occasionallyTransferred := false
    , holyDayFeast := some .saintStephenDec26 }
  -- Group III.10: Whit Monday (BVM Mother of the Church; nationwide Holy Day in DBK Nr. 15)
  else if d = whitMonday y then
    { celebration := .whitMonday, rank := .III_10_generalObligatoryMemorials
    , isSolemnity := false, transferredFrom := none, occasionallyTransferred := false
    , holyDayFeast := some .whitMonday }
  -- Group II.9: Privileged Weekdays (Lent outside Holy Week, Dec 17–24, Christmas Octave)
  else if isInLent d || isInChristmasOctave d ||
          (decide (d.month = 12) && decide (17 ≤ d.day) && decide (d.day ≤ 24)) then
    { celebration := .privilegedWeekday, rank := .II_9_privilegedWeekdays
    , isSolemnity := false, transferredFrom := none, occasionallyTransferred := false
    , holyDayFeast := none }
  -- Group III.13: Ordinary Weekdays
  else
    { celebration := .ordinaryWeekday, rank := .III_13_ordinaryWeekdays
    , isSolemnity := false, transferredFrom := none, occasionallyTransferred := false
    , holyDayFeast := none }

-- =============================================================================
-- SECTION 4: CALENDAR-EXACT 5-CONFERENCE OBLIGATION & PENANCE EVALUATOR
-- =============================================================================

/-- Complete canonical obligation ruling for a specific Gregorian date `d` in jurisdiction `j`. -/
structure DateObligationRuling where
  date : CalendarDate
  jurisdiction : Jurisdiction
  dayOfWeek : DayOfWeek
  celebration : LiturgicalCelebration
  rank : LiturgicalRank
  isSolemnity : Bool
  transferredFrom : Option CalendarDate
  occasionallyTransferred : Bool
  holyDayFeast : Option LiturgicalFeast
  massObligatory : Bool
  penitentialDay : Option PenitentialDay
  penanceObligation : Option PenanceObligation
  deriving DecidableEq, Repr

/-- Evaluates Mass attendance obligation (`CIC c. 1246`, particular conference decrees, and
Jan 23, 2025 DDW Note `Prot. n. 51/25`) and penitential fasting/abstinence (`CIC cc. 1250–
1253` and conference norms) for ANY Gregorian calendar date `d` in jurisdiction `j`.

Parameters:
- `ascensionThursdayProvince`: `true` in the 5 U.S. ecclesiastical provinces retaining Ascension
  Thursday (Boston, Hartford, New York, Omaha, Philadelphia); `false` (default) in U.S.
  provinces transferring Ascension to the 7th Sunday of Easter.
- `dbkRegionalLander`: `true` in German dioceses/Länder observing regional Catholic holidays
  (Epiphany, Corpus Christi, Assumption, All Saints, e.g., Bavaria); `false` (default) in
  dioceses observing solely nationwide *Partikularnorm Nr. 15* feasts. -/
def evaluateDateObligation (j : Jurisdiction) (d : CalendarDate)
    (ascensionThursdayProvince : Bool := false)
    (dbkRegionalLander : Bool := false) : DateObligationRuling :=
  let dow := dayOfWeek d
  let res := resolveLiturgicalDay d
  let cfg : RegionalCalendarConfig :=
    { usccbAscensionOnSunday := !ascensionThursdayProvince
    , dbkRegionalFeastsActive := dbkRegionalLander }
  let massObligatory : Bool :=
    if dow = .sun then
      -- Every Sunday obligates Mass universally in all five jurisdictions (CIC c. 1246 §1)
      isHolyDayObligatory j .sunday .sun false cfg
    else
      match res.holyDayFeast with
      | some feast => isHolyDayObligatory j feast dow res.occasionallyTransferred cfg
      | none => false
  let penDay : Option PenitentialDay :=
    if d = ashWednesday d.year then
      some .ashWednesday
    else if d = goodFriday d.year then
      some .goodFriday
    else if dow = .fri then
      if isInLent d then
        if res.isSolemnity then some .lentenFridaySolemnity
        else some .lentenFridayNonSolemnity
      else
        if res.isSolemnity then some .nonLentenFridaySolemnity
        else some .nonLentenFridayNonSolemnity
    else
      none
  let penObl : Option PenanceObligation :=
    penDay.map (evaluateFridayPenance j)
  { date := d
  , jurisdiction := j
  , dayOfWeek := dow
  , celebration := res.celebration
  , rank := res.rank
  , isSolemnity := res.isSolemnity
  , transferredFrom := res.transferredFrom
  , occasionallyTransferred := res.occasionallyTransferred
  , holyDayFeast := res.holyDayFeast
  , massObligatory := massObligatory
  , penitentialDay := penDay
  , penanceObligation := penObl }

-- =============================================================================
-- SECTION 5: BOUNDED UNIVERSAL REFLECTION INFRASTRUCTURE
-- =============================================================================

/-- Pure boolean universal verifier over `[start, start + count)` for kernel-checked
multi-decade and century-scale calendar invariants (zero `native_decide`). -/
def checkYearRange (p : Nat → Bool) : Nat → Nat → Bool
  | _, 0 => true
  | start, n + 1 => p start && checkYearRange p (start + 1) n

/-- Soundness of `checkYearRange`: if `checkYearRange p start count = true`, then `p y = true`
for every integer `y` with `start ≤ y < start + count`. -/
theorem checkYearRange_sound (p : Nat → Bool) :
    ∀ (count start y : Nat),
      checkYearRange p start count = true →
      start ≤ y → y < start + count → p y = true := by
  intro count
  induction count with
  | zero =>
      intro start y _ hLo hHi
      omega
  | succ n ih =>
      intro start y hCheck hLo hHi
      simp only [checkYearRange, Bool.and_eq_true] at hCheck
      by_cases hEq : y = start
      · subst hEq
        exact hCheck.1
      · exact ih (start + 1) y hCheck.2 (by omega) (by omega)

-- =============================================================================
-- SECTION 6: MACHINE-CHECKED COMPUTUS, PRECEDENCE & COLLISION THEOREMS
-- =============================================================================

/-! ### 6A. UNLY 1969 Table of Liturgical Days Structural Invariants -/

/-- The UNLY 1969 Table of Liturgical Days contains exactly 13 distinct ranks (`I.1`–`III.13`),
numbered `1` through `13`, with `outranks` forming a strict total order. -/
theorem unly_table_has_thirteen_strictly_ordered_ranks :
    LiturgicalRank.allRanks.length = 13 ∧
    LiturgicalRank.allRanks.map LiturgicalRank.rankNumber =
      [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13] := by
  decide

/-- Strict order properties of UNLY liturgical precedence (`outranks`): irreflexive,
asymmetric, and transitive across all 13 ranks. -/
theorem unly_outranks_strict_order (a b c : LiturgicalRank) :
    LiturgicalRank.outranks a a = false ∧
    (LiturgicalRank.outranks a b = true → LiturgicalRank.outranks b a = false) ∧
    (LiturgicalRank.outranks a b = true → LiturgicalRank.outranks b c = true →
      LiturgicalRank.outranks a c = true) := by
  refine ⟨?_, ?_, ?_⟩
  · simp [LiturgicalRank.outranks]
  · intro h
    simp only [LiturgicalRank.outranks, decide_eq_true_eq, decide_eq_false_iff_not] at h ⊢
    omega
  · intro h1 h2
    simp only [LiturgicalRank.outranks, decide_eq_true_eq] at h1 h2 ⊢
    omega

/-- Privileged Sundays of Advent, Lent, and Easter (`I.2`) strictly outrank General Calendar
Solemnities (`I.3`), which in turn strictly outrank Sundays of Ordinary/Christmas Time (`II.6`)
and Christmas Octave weekdays (`II.9`). -/
theorem unly_key_precedence_relations :
    LiturgicalRank.outranks .I_1_easterTriduum .I_2_primaryFeastsAndPrivilegedSeasons = true ∧
    LiturgicalRank.outranks .I_2_primaryFeastsAndPrivilegedSeasons
      .I_3_generalSolemnitiesAndAllSouls = true ∧
    LiturgicalRank.outranks .I_3_generalSolemnitiesAndAllSouls
      .II_6_sundaysChristmasAndOrdinaryTime = true ∧
    LiturgicalRank.outranks .II_6_sundaysChristmasAndOrdinaryTime
      .II_9_privilegedWeekdays = true := by
  decide

/-! ### 6B. Gregorian Leap Years, JDN Round-Trip & Exact Easter *Computus* Dates -/

/-- Gregorian leap-year verification across century boundaries (`1900` non-leap, `2000` leap,
`2024` leap, `2100` non-leap) and exact JDN round-trip (`jdnToDate (dateToJDN d) = d`) across
Feb 28/29/Mar 1 transitions. -/
theorem gregorian_leap_year_and_jdn_roundtrip :
    isLeapYear 1900 = false ∧
    isLeapYear 2000 = true ∧
    isLeapYear 2024 = true ∧
    isLeapYear 2100 = false ∧
    isValidDate { year := 1900, month := 2, day := 29 } = false ∧
    isValidDate { year := 2000, month := 2, day := 29 } = true ∧
    isValidDate { year := 2100, month := 2, day := 29 } = false ∧
    addDays { year := 2000, month := 2, day := 28 } 1 = { year := 2000, month := 2, day := 29 } ∧
    addDays { year := 2100, month := 2, day := 28 } 1 = { year := 2100, month := 3, day := 1 } ∧
    jdnToDate (dateToJDN { year := 1583, month := 1, day := 1 }) =
      { year := 1583, month := 1, day := 1 } ∧
    jdnToDate (dateToJDN { year := 2024, month := 2, day := 29 }) =
      { year := 2024, month := 2, day := 29 } ∧
    jdnToDate (dateToJDN { year := 2157, month := 3, day := 27 }) =
      { year := 2157, month := 3, day := 27 } := by
  decide

/-- Exact verified Gregorian Easter Sunday dates across benchmark years (`2024`–`2030`,
`2039`, `2050`), plus extreme-bound and historic collision years (`2005`, `2008`, `2016`,
`2035`, `2038`, `2157`). -/
theorem exact_gregorian_easter_dates :
    gregorianEaster 2024 = { year := 2024, month := 3, day := 31 } ∧
    gregorianEaster 2025 = { year := 2025, month := 4, day := 20 } ∧
    gregorianEaster 2026 = { year := 2026, month := 4, day := 5 } ∧
    gregorianEaster 2027 = { year := 2027, month := 3, day := 28 } ∧
    gregorianEaster 2028 = { year := 2028, month := 4, day := 16 } ∧
    gregorianEaster 2029 = { year := 2029, month := 4, day := 1 } ∧
    gregorianEaster 2030 = { year := 2030, month := 4, day := 21 } ∧
    gregorianEaster 2039 = { year := 2039, month := 4, day := 10 } ∧
    gregorianEaster 2050 = { year := 2050, month := 4, day := 10 } ∧
    gregorianEaster 2005 = { year := 2005, month := 3, day := 27 } ∧
    gregorianEaster 2008 = { year := 2008, month := 3, day := 23 } ∧
    gregorianEaster 2016 = { year := 2016, month := 3, day := 27 } ∧
    gregorianEaster 2035 = { year := 2035, month := 3, day := 25 } ∧
    gregorianEaster 2038 = { year := 2038, month := 4, day := 25 } ∧
    gregorianEaster 2157 = { year := 2157, month := 3, day := 27 } := by
  decide

/-- Predicate checking that for year `y`, `gregorianEaster y` is a valid Gregorian date,
falls on Sunday, lies within `[Mar 22, Apr 25]`, and survives JDN round-trip. -/
private def easterSpec (y : Nat) : Bool :=
  let e := gregorianEaster y
  isValidDate e && decide (dayOfWeek e = .sun) && inEasterBounds e &&
  decide (jdnToDate (dateToJDN e) = e)

private theorem check_easterSpec_2000_2100 :
    checkYearRange easterSpec 2000 101 = true := by
  decide

/-- **Century-Scale *Computus* Theorem (`2000`–`2100`):** For EVERY year `y` from `2000`
through `2100` inclusive (101 consecutive years), `gregorianEaster y` is a valid Gregorian
date, falls on a Sunday, and lies within the canonical Easter bounds `[Mar 22, Apr 25]`. -/
theorem easter_always_sunday_and_in_bounds_2000_2100 (y : Nat)
    (hLo : 2000 ≤ y) (hHi : y ≤ 2100) :
    isValidDate (gregorianEaster y) = true ∧
    dayOfWeek (gregorianEaster y) = .sun ∧
    inEasterBounds (gregorianEaster y) = true := by
  have h := checkYearRange_sound easterSpec 101 2000 y check_easterSpec_2000_2100 hLo (by omega)
  simp only [easterSpec, Bool.and_eq_true, decide_eq_true_eq] at h
  exact ⟨h.1.1.1, h.1.1.2, h.1.2⟩

/-- Predicate verifying exact weekdays of all core movable feasts in year `y`. -/
private def movableWeekdaysSpec (y : Nat) : Bool :=
  decide (dayOfWeek (ashWednesday y) = .wed) &&
  decide (dayOfWeek (palmSunday y) = .sun) &&
  decide (dayOfWeek (goodFriday y) = .fri) &&
  decide (dayOfWeek (easterFriday y) = .fri) &&
  decide (dayOfWeek (ascensionThursday y) = .thu) &&
  decide (dayOfWeek (pentecost y) = .sun) &&
  decide (dayOfWeek (corpusChristiThursday y) = .thu) &&
  decide (dayOfWeek (sacredHeart y) = .fri) &&
  decide (dayOfWeek (firstSundayOfAdvent y) = .sun) &&
  decide (dayOfWeek (secondSundayOfAdvent y) = .sun)

private theorem check_movableWeekdays_2000_2100 :
    checkYearRange movableWeekdaysSpec 2000 101 = true := by
  decide

/-- **Century-Scale Movable-Feast Weekday Invariant (`2000`–`2100`):** Across all 101 years
`2000`–`2100`, Ash Wednesday is always Wednesday, Good Friday / Easter Friday / Sacred Heart
are always Friday, Ascension / Corpus Christi are always Thursday, and Palm Sunday /
Pentecost / First & Second Sundays of Advent are always Sunday. -/
theorem movable_feasts_exact_weekdays_2000_2100 (y : Nat)
    (hLo : 2000 ≤ y) (hHi : y ≤ 2100) :
    dayOfWeek (ashWednesday y) = .wed ∧
    dayOfWeek (palmSunday y) = .sun ∧
    dayOfWeek (goodFriday y) = .fri ∧
    dayOfWeek (easterFriday y) = .fri ∧
    dayOfWeek (ascensionThursday y) = .thu ∧
    dayOfWeek (pentecost y) = .sun ∧
    dayOfWeek (corpusChristiThursday y) = .thu ∧
    dayOfWeek (sacredHeart y) = .fri ∧
    dayOfWeek (firstSundayOfAdvent y) = .sun ∧
    dayOfWeek (secondSundayOfAdvent y) = .sun := by
  have h := checkYearRange_sound movableWeekdaysSpec 101 2000 y
    check_movableWeekdays_2000_2100 hLo (by omega)
  simp only [movableWeekdaysSpec, Bool.and_eq_true, decide_eq_true_eq] at h
  exact ⟨h.1.1.1.1.1.1.1.1.1, h.1.1.1.1.1.1.1.1.2, h.1.1.1.1.1.1.1.2,
         h.1.1.1.1.1.1.2, h.1.1.1.1.1.2, h.1.1.1.1.2, h.1.1.1.2, h.1.1.2, h.1.2, h.2⟩

/-! ### 6C. Automatic Transfer Engine Soundness & Multi-Decade Collision Theorems -/

/-- Predicate checking that for year `y`, Dec 8 is Sunday iff Dec 8 = 2nd Sunday of Advent,
AND all three automatically transferable solemnities (Immaculate Conception, St. Joseph,
Annunciation) always resolve cleanly to themselves on their observed dates with zero shadowing. -/
private def transferEngineSpec (y : Nat) : Bool :=
  let dec8 : CalendarDate := { year := y, month := 12, day := 8 }
  decide ((dayOfWeek dec8 = .sun) ↔ (dec8 = secondSundayOfAdvent y)) &&
  decide ((resolveLiturgicalDay (observedImmaculateConceptionDate y)).celebration =
    .immaculateConception) &&
  decide ((resolveLiturgicalDay (observedSaintJosephDate y)).celebration = .saintJoseph) &&
  decide ((resolveLiturgicalDay (observedAnnunciationDate y)).celebration = .annunciation)

private theorem check_transferEngine_2000_2100 :
    checkYearRange transferEngineSpec 2000 101 = true := by
  decide

/-- **Century-Scale Transfer Engine Soundness (`2000`–`2100`):** Across all 101 years from
`2000` through `2100`:
1. December 8 falls on a Sunday IF AND ONLY IF December 8 IS the 2nd Sunday of Advent.
2. Immaculate Conception, St. Joseph, and the Annunciation NEVER suffer secondary shadowing
   on their computed observed dates (every transfer lands on an unobstructed day). -/
theorem transfer_engine_sound_2000_2100 (y : Nat) (hLo : 2000 ≤ y) (hHi : y ≤ 2100) :
    (dayOfWeek { year := y, month := 12, day := 8 } = .sun ↔
      { year := y, month := 12, day := 8 } = secondSundayOfAdvent y) ∧
    (resolveLiturgicalDay (observedImmaculateConceptionDate y)).celebration =
      .immaculateConception ∧
    (resolveLiturgicalDay (observedSaintJosephDate y)).celebration = .saintJoseph ∧
    (resolveLiturgicalDay (observedAnnunciationDate y)).celebration = .annunciation := by
  have h := checkYearRange_sound transferEngineSpec 101 2000 y
    check_transferEngine_2000_2100 hLo (by omega)
  simp only [transferEngineSpec, Bool.and_eq_true, decide_eq_true_eq] at h
  exact ⟨h.1.1.1, h.1.1.2, h.1.2, h.2⟩

/-- **Dec 8, 2024 & Dec 8, 2030 Immaculate Conception Transfer Without Mass Obligation
(UNLY n. 60 × Jan 23, 2025 DDW Note `Prot. n. 51/25`):**
In both `2024` and `2030`, December 8 is the 2nd Sunday of Advent (Rank `I.2`, outranking
Rank `I.3`), transferring the Solemnity of the Immaculate Conception to Monday December 9
(`occasionallyTransferred = true`), where `massObligatory = false` across ALL five
jurisdictions and ALL regional settings. -/
theorem dec8_2024_and_2030_transfer_to_dec9_without_obligation
    (j : Jurisdiction) (asc dbk : Bool) :
    secondSundayOfAdvent 2024 = { year := 2024, month := 12, day := 8 } ∧
    secondSundayOfAdvent 2030 = { year := 2030, month := 12, day := 8 } ∧
    observedImmaculateConceptionDate 2024 = { year := 2024, month := 12, day := 9 } ∧
    observedImmaculateConceptionDate 2030 = { year := 2030, month := 12, day := 9 } ∧
    (evaluateDateObligation j { year := 2024, month := 12, day := 8 } asc dbk).celebration =
      .sundayOfAdvent 2 ∧
    (evaluateDateObligation j { year := 2024, month := 12, day := 8 } asc dbk).massObligatory =
      true ∧
    (evaluateDateObligation j { year := 2024, month := 12, day := 9 } asc dbk).celebration =
      .immaculateConception ∧
    (evaluateDateObligation j { year := 2024, month := 12, day := 9 } asc dbk).transferredFrom =
      some { year := 2024, month := 12, day := 8 } ∧
    (evaluateDateObligation j { year := 2024, month := 12, day := 9 } asc dbk).massObligatory =
      false ∧
    (evaluateDateObligation j { year := 2030, month := 12, day := 9 } asc dbk).celebration =
      .immaculateConception ∧
    (evaluateDateObligation j { year := 2030, month := 12, day := 9 } asc dbk).transferredFrom =
      some { year := 2030, month := 12, day := 8 } ∧
    (evaluateDateObligation j { year := 2030, month := 12, day := 9 } asc dbk).massObligatory =
      false := by
  cases j <;> cases asc <;> cases dbk <;> decide

/-- **USCCB Proper Monday Dec 8 (`2025-12-08`) vs. Transferred Monday Dec 9 (`2024-12-09`,
`2030-12-09`) Contrast:**
On Monday `2025-12-08`, the Immaculate Conception falls on its proper calendar date
(`occasionallyTransferred = false`, since the 2nd Sunday of Advent is `2025-12-07`), so
Mass attendance IS obligatory in the United States under the 1991 USCCB norm; whereas on
Monday `2024-12-09` and Monday `2030-12-09` (`occasionallyTransferred = true`), Mass
attendance is NOT obligatory under Jan 23, 2025 DDW Note `Prot. n. 51/25`. -/
theorem usccb_dec8_2025_proper_monday_vs_dec9_2024_2030_transferred :
    secondSundayOfAdvent 2025 = { year := 2025, month := 12, day := 7 } ∧
    dayOfWeek { year := 2025, month := 12, day := 8 } = .mon ∧
    (evaluateDateObligation .usccb { year := 2025, month := 12, day := 8 }).occasionallyTransferred =
      false ∧
    (evaluateDateObligation .usccb { year := 2025, month := 12, day := 8 }).massObligatory =
      true ∧
    (evaluateDateObligation .usccb { year := 2024, month := 12, day := 9 }).massObligatory =
      false ∧
    (evaluateDateObligation .usccb { year := 2030, month := 12, day := 9 }).massObligatory =
      false := by
  decide

/-- **Good Friday = March 25 Collision Theorem (`2005`, `2016`, `2157`):**
Whenever Easter Sunday falls on March 27 (as in `2005`, `2016`, and next in `2157`),
**Good Friday falls on March 25**:
1. March 25 resolves to Good Friday (Rank `I.1`, mandatory fast & meat abstinence across ALL
   five jurisdictions — NEVER lifted by the Annunciation!).
2. The Solemnity of the Annunciation transfers past Holy Week and the Easter Octave to the
   Monday after the 2nd Sunday of Easter (`April 4`). -/
theorem good_friday_annunciation_2005_2016_2157_collision
    (j : Jurisdiction) (asc dbk : Bool) :
    goodFriday 2005 = { year := 2005, month := 3, day := 25 } ∧
    goodFriday 2016 = { year := 2016, month := 3, day := 25 } ∧
    goodFriday 2157 = { year := 2157, month := 3, day := 25 } ∧
    observedAnnunciationDate 2005 = { year := 2005, month := 4, day := 4 } ∧
    observedAnnunciationDate 2016 = { year := 2016, month := 4, day := 4 } ∧
    observedAnnunciationDate 2157 = { year := 2157, month := 4, day := 4 } ∧
    (evaluateDateObligation j { year := 2016, month := 3, day := 25 } asc dbk).celebration =
      .goodFriday ∧
    (evaluateDateObligation j { year := 2016, month := 3, day := 25 } asc dbk).penanceObligation =
      some .mandatoryFastAndMeatAbstinence ∧
    (evaluateDateObligation j { year := 2016, month := 4, day := 4 } asc dbk).celebration =
      .annunciation ∧
    (evaluateDateObligation j { year := 2016, month := 4, day := 4 } asc dbk).transferredFrom =
      some { year := 2016, month := 3, day := 25 } := by
  cases j <;> cases asc <;> cases dbk <;> decide

private def notGoodFridayMar25 (y : Nat) : Bool :=
  decide (goodFriday y ≠ { year := y, month := 3, day := 25 })

private theorem check_no_goodFriday_mar25_2017_2156 :
    checkYearRange notGoodFridayMar25 2017 140 = true := by
  decide

/-- **The 140-Year Good Friday / March 25 Drought (`2017`–`2156`):**
After `2016-03-25`, Good Friday does NOT fall on March 25 in ANY year from `2017` through
`2156` inclusive (140 consecutive years), until Easter returns to March 27 in `2157`. -/
theorem no_good_friday_annunciation_between_2017_and_2156 (y : Nat)
    (hLo : 2017 ≤ y) (hHi : y ≤ 2156) :
    goodFriday y ≠ { year := y, month := 3, day := 25 } := by
  have h := checkYearRange_sound notGoodFridayMar25 140 2017 y
    check_no_goodFriday_mar25_2017_2156 hLo (by omega)
  simpa [notGoodFridayMar25] using h

/-- **Exact 2039 & 2050 Computus Clarification (March 25 = Lenten Friday, NOT Good Friday):**
In both `2039` and `2050`, Gregorian Easter falls on **April 10** and Good Friday falls on
**April 8**. Consequently, March 25 in both `2039` and `2050` is a **Lenten Friday** outside
Holy Week (16 days before Easter): the Annunciation is celebrated in place on March 25 (NOT
transferred) and **lifts Friday meat abstinence** across all five jurisdictions (CIC c. 1251),
while Good Friday (`April 8`) retains mandatory fasting and meat abstinence. -/
theorem annunciation_2039_and_2050_lenten_friday_lifts_abstinence
    (j : Jurisdiction) (asc dbk : Bool) :
    gregorianEaster 2039 = { year := 2039, month := 4, day := 10 } ∧
    goodFriday 2039 = { year := 2039, month := 4, day := 8 } ∧
    gregorianEaster 2050 = { year := 2050, month := 4, day := 10 } ∧
    goodFriday 2050 = { year := 2050, month := 4, day := 8 } ∧
    dayOfWeek { year := 2039, month := 3, day := 25 } = .fri ∧
    dayOfWeek { year := 2050, month := 3, day := 25 } = .fri ∧
    observedAnnunciationDate 2039 = { year := 2039, month := 3, day := 25 } ∧
    observedAnnunciationDate 2050 = { year := 2050, month := 3, day := 25 } ∧
    (evaluateDateObligation j { year := 2039, month := 3, day := 25 } asc dbk).celebration =
      .annunciation ∧
    (evaluateDateObligation j { year := 2039, month := 3, day := 25 } asc dbk).penanceObligation =
      some .liftedBySolemnity ∧
    (evaluateDateObligation j { year := 2050, month := 3, day := 25 } asc dbk).celebration =
      .annunciation ∧
    (evaluateDateObligation j { year := 2050, month := 3, day := 25 } asc dbk).penanceObligation =
      some .liftedBySolemnity ∧
    (evaluateDateObligation j { year := 2039, month := 4, day := 8 } asc dbk).penanceObligation =
      some .mandatoryFastAndMeatAbstinence ∧
    (evaluateDateObligation j { year := 2050, month := 4, day := 8 } asc dbk).penanceObligation =
      some .mandatoryFastAndMeatAbstinence := by
  cases j <;> cases asc <;> cases dbk <;> decide

/-- **Holy Week & Easter Sunday Annunciation Collisions (`2024`, `2027`, `2029`, `2035`):**
- `2024-03-25` (Monday of Holy Week) → transferred to Monday `2024-04-08`.
- `2027-03-25` (Holy Thursday) → transferred to Monday `2027-04-05`.
- `2029-03-25` (Palm Sunday) → transferred to Monday `2029-04-09`.
- `2035-03-25` (Easter Sunday itself!) → transferred to Monday `2035-04-02`. -/
theorem annunciation_holy_week_and_easter_transfers_2024_2027_2029_2035 :
    (resolveLiturgicalDay { year := 2024, month := 3, day := 25 }).celebration =
      .weekdayOfHolyWeek ∧
    observedAnnunciationDate 2024 = { year := 2024, month := 4, day := 8 } ∧
    (resolveLiturgicalDay { year := 2027, month := 3, day := 25 }).celebration =
      .holyThursday ∧
    observedAnnunciationDate 2027 = { year := 2027, month := 4, day := 5 } ∧
    (resolveLiturgicalDay { year := 2029, month := 3, day := 25 }).celebration =
      .palmSunday ∧
    observedAnnunciationDate 2029 = { year := 2029, month := 4, day := 9 } ∧
    (resolveLiturgicalDay { year := 2035, month := 3, day := 25 }).celebration =
      .easterSunday ∧
    observedAnnunciationDate 2035 = { year := 2035, month := 4, day := 2 } := by
  decide

/-- **St. Joseph Holy Week Anticipation (`2008`, `2035`, `2062`) & Lenten Sunday Transfer
(`2023`, `2028`):**
- When `Mar 19` falls in Holy Week (`2008` Wednesday of Holy Week, `2035` Monday of Holy Week,
  `2062` Palm Sunday), St. Joseph is anticipated to the Saturday before Palm Sunday
  (`2008-03-15`, `2035-03-17`, `2062-03-18`).
- When `Mar 19` falls on a non-Palm Sunday of Lent (`2023`, `2028`), St. Joseph transfers to
  Monday `Mar 20`.
- In every such occasional transfer, `massObligatory = false` even in `universalCIC` under
  Jan 23, 2025 DDW Note `Prot. n. 51/25`. -/
theorem saint_joseph_holy_week_anticipation_and_sunday_transfer :
    observedSaintJosephDate 2008 = { year := 2008, month := 3, day := 15 } ∧
    dayOfWeek { year := 2008, month := 3, day := 15 } = .sat ∧
    observedSaintJosephDate 2035 = { year := 2035, month := 3, day := 17 } ∧
    observedSaintJosephDate 2062 = { year := 2062, month := 3, day := 18 } ∧
    observedSaintJosephDate 2023 = { year := 2023, month := 3, day := 20 } ∧
    observedSaintJosephDate 2028 = { year := 2028, month := 3, day := 20 } ∧
    (evaluateDateObligation .universalCIC { year := 2008, month := 3, day := 15 }).massObligatory =
      false ∧
    (evaluateDateObligation .universalCIC { year := 2023, month := 3, day := 20 }).massObligatory =
      false ∧
    (evaluateDateObligation .universalCIC { year := 2027, month := 3, day := 19 }).massObligatory =
      true ∧
    (evaluateDateObligation .universalCIC { year := 2027, month := 3, day := 19 }).penanceObligation =
      some .liftedBySolemnity := by
  decide

/-- **UNLY Table n. 3 June Solemnity Precedence Collisions (`2022`, `2033`, `2038`):**
- In `2022` and `2033` (Easter April 17), the Solemnity of the Sacred Heart (`Easter + 68`)
  falls on `June 24` and takes precedence over the Nativity of St. John the Baptist.
- In `2038` (Easter April 25 — latest possible Gregorian Easter), Corpus Christi Thursday
  (`Easter + 60`) falls on `June 24` and takes precedence over the Nativity of St. John the
  Baptist. -/
theorem june_solemnity_lord_outranks_saint_2022_2033_2038 :
    sacredHeart 2022 = { year := 2022, month := 6, day := 24 } ∧
    (resolveLiturgicalDay { year := 2022, month := 6, day := 24 }).celebration = .sacredHeart ∧
    sacredHeart 2033 = { year := 2033, month := 6, day := 24 } ∧
    (resolveLiturgicalDay { year := 2033, month := 6, day := 24 }).celebration = .sacredHeart ∧
    corpusChristiThursday 2038 = { year := 2038, month := 6, day := 24 } ∧
    (resolveLiturgicalDay { year := 2038, month := 6, day := 24 }).celebration =
      .corpusChristiThursday := by
  decide

/-! ### 6D. Universal Canonical Floor Theorems on Calendar Dates -/

/-- **Solemnity-on-Friday Abstinence Lift & Good Friday Inviolability (CIC c. 1251):**
1. For ANY jurisdiction `j`, ANY calendar date `d` falling on Friday (other than Good Friday
   or Ash Wednesday), and ANY regional config: whenever `d` carries solemnity status
   (`(resolveLiturgicalDay d).isSolemnity = true`), Friday meat abstinence is lifted
   (`some .liftedBySolemnity`).
2. On Good Friday (`d = goodFriday d.year`), mandatory fasting and meat abstinence ALWAYS
   apply (`some .mandatoryFastAndMeatAbstinence`) in ALL five jurisdictions. -/
theorem solemnity_friday_lifts_abstinence_unless_good_friday
    (j : Jurisdiction) (d : CalendarDate) (asc dbk : Bool) :
    (dayOfWeek d = .fri → d ≠ goodFriday d.year → d ≠ ashWednesday d.year →
      (resolveLiturgicalDay d).isSolemnity = true →
      (evaluateDateObligation j d asc dbk).penanceObligation = some .liftedBySolemnity) ∧
    (d = goodFriday d.year →
      (evaluateDateObligation j d asc dbk).penanceObligation =
        some .mandatoryFastAndMeatAbstinence) := by
  constructor
  · intro hFri hNotGF hNotAW hSol
    simp only [evaluateDateObligation, hNotAW, hNotGF, hFri, hSol, ↓reduceIte]
    cases isInLent d <;> rfl
  · intro hGF
    simp only [evaluateDateObligation]
    split
    · rfl
    · rfl

/-- **Universal Ash Wednesday Inviolability (CIC c. 1251):** On Ash Wednesday, mandatory
fasting and meat abstinence ALWAYS apply across all five jurisdictions. -/
theorem ash_wednesday_always_fast_and_abstinence
    (j : Jurisdiction) (d : CalendarDate) (asc dbk : Bool)
    (hAW : d = ashWednesday d.year) :
    (evaluateDateObligation j d asc dbk).penanceObligation =
      some .mandatoryFastAndMeatAbstinence := by
  simp only [evaluateDateObligation]
  split
  · rfl
  · contradiction

private def dec25ResolvesNativitySpec (y : Nat) : Bool :=
  let d : CalendarDate := { year := y, month := 12, day := 25 }
  decide ((resolveLiturgicalDay d).celebration = .nativity) &&
  decide ((resolveLiturgicalDay d).holyDayFeast = some .nativity) &&
  decide ((resolveLiturgicalDay d).occasionallyTransferred = false)

private theorem check_dec25_2000_2100 :
    checkYearRange dec25ResolvesNativitySpec 2000 101 = true := by
  decide

/-- **Century-Scale Christmas Floor (`2000`–`2100`, CIC c. 1246 §1):** In EVERY year from
`2000` through `2100` inclusive, December 25 resolves to the Nativity of the Lord (never
transferred) and obligates Mass attendance across ALL five jurisdictions under EVERY
regional configuration. -/
theorem christmas_always_obligates_all_jurisdictions_2000_2100
    (j : Jurisdiction) (y : Nat) (asc dbk : Bool)
    (hLo : 2000 ≤ y) (hHi : y ≤ 2100) :
    (evaluateDateObligation j { year := y, month := 12, day := 25 } asc dbk).massObligatory =
      true := by
  have hCheck := checkYearRange_sound dec25ResolvesNativitySpec 101 2000 y
    check_dec25_2000_2100 hLo (by omega)
  simp only [dec25ResolvesNativitySpec, Bool.and_eq_true, decide_eq_true_eq] at hCheck
  simp only [evaluateDateObligation]
  split
  · exact (universal_floor_sunday_and_christmas_always_obligate j .sun
      { usccbAscensionOnSunday := !asc, dbkRegionalFeastsActive := dbk }).1
  · rw [hCheck.1.2, hCheck.2]
    exact (universal_floor_sunday_and_christmas_always_obligate j
      (dayOfWeek { year := y, month := 12, day := 25 })
      { usccbAscensionOnSunday := !asc, dbkRegionalFeastsActive := dbk }).2

/-- **Exhaustive 21st-Century Dec 8 Transfer Catalog (`2000`–`2100`):**
All 14 years in `2000`–`2100` where December 8 falls on the 2nd Sunday of Advent
(`2002, 2013, 2019, 2024, 2030, 2041, 2047, 2052, 2058, 2069, 2075, 2080, 2086, 2097`)
transfer the Immaculate Conception to Monday December 9 with `massObligatory = false` in
every jurisdiction under Jan 23, 2025 DDW Note `Prot. n. 51/25`. -/
theorem all_fourteen_dec8_transfers_2000_2100_non_obligatory :
    let years := [2002, 2013, 2019, 2024, 2030, 2041, 2047, 2052, 2058, 2069, 2075, 2080, 2086, 2097]
    years.length = 14 ∧
    years.all (fun y =>
      decide (secondSundayOfAdvent y = { year := y, month := 12, day := 8 }) &&
      decide (observedImmaculateConceptionDate y = { year := y, month := 12, day := 9 }) &&
      allJurisdictions.all (fun j =>
        !(evaluateDateObligation j { year := y, month := 12, day := 9 }).massObligatory)) = true := by
  decide

/-- **Century-Scale Corollary (`2000`–`2100`) — Solemnity Friday Lift Without Ash Wednesday
Side-Condition:** Because Ash Wednesday is proven to fall on Wednesday across `2000`–`2100`,
ANY Friday solemnity in `2000`–`2100` (other than Good Friday) automatically lifts Friday
abstinence in every jurisdiction. -/
theorem solemnity_friday_lifts_abstinence_2000_2100
    (j : Jurisdiction) (d : CalendarDate) (asc dbk : Bool)
    (hLo : 2000 ≤ d.year) (hHi : d.year ≤ 2100)
    (hFri : dayOfWeek d = .fri)
    (hNotGF : d ≠ goodFriday d.year)
    (hSol : (resolveLiturgicalDay d).isSolemnity = true) :
    (evaluateDateObligation j d asc dbk).penanceObligation = some .liftedBySolemnity := by
  have hNotAW : d ≠ ashWednesday d.year := by
    intro hEq
    have hWed := (movable_feasts_exact_weekdays_2000_2100 d.year hLo hHi).1
    rw [← hEq] at hWed
    rw [hFri] at hWed
    cases hWed
  exact (solemnity_friday_lifts_abstinence_unless_good_friday j d asc dbk).1
    hFri hNotGF hNotAW hSol

/-- **Universal Sunday Floor (CIC c. 1246 §1):** Every Sunday on the Gregorian calendar
obligates Mass attendance in ALL five jurisdictions under EVERY regional configuration. -/
theorem sunday_always_obligates_all_jurisdictions
    (j : Jurisdiction) (d : CalendarDate) (asc dbk : Bool)
    (hSun : dayOfWeek d = .sun) :
    (evaluateDateObligation j d asc dbk).massObligatory = true := by
  simp only [evaluateDateObligation, hSun, ↓reduceIte]
  exact (universal_floor_sunday_and_christmas_always_obligate j .sun
    { usccbAscensionOnSunday := !asc, dbkRegionalFeastsActive := dbk }).1

/-- **Universal DDW `Prot. n. 51/25` Floor on Calendar Dates:** For ANY non-Sunday calendar
date `d` whose liturgical celebration was occasionally transferred
(`occasionallyTransferred = true`), Mass attendance is NEVER obligatory in ANY of the five
jurisdictions. -/
theorem occasional_transfer_never_obligates_any_jurisdiction
    (j : Jurisdiction) (d : CalendarDate) (asc dbk : Bool)
    (hNotSun : dayOfWeek d ≠ .sun)
    (hMoved : (resolveLiturgicalDay d).occasionallyTransferred = true)
    (hFeastNotSun : (resolveLiturgicalDay d).holyDayFeast ≠ some .sunday) :
    (evaluateDateObligation j d asc dbk).massObligatory = false := by
  simp only [evaluateDateObligation, hNotSun, ↓reduceIte, hMoved]
  cases hF : (resolveLiturgicalDay d).holyDayFeast with
  | none => rfl
  | some feast =>
      have hNe : feast ≠ .sunday := by
        intro hEq
        subst hEq
        exact hFeastNotSun hF
      exact universal_floor_ddw2025_occasional_transfer_never_obligates j feast (dayOfWeek d)
        { usccbAscensionOnSunday := !asc, dbkRegionalFeastsActive := dbk } hNe

/-- **Sacred Heart & Easter Friday Century-Scale Abstinence Lifts (`2000`–`2100`):**
In EVERY year from `2000` through `2100` and EVERY jurisdiction, both the **Solemnity of the
Sacred Heart** (`Easter + 68`) and **Friday in the Octave of Easter** (`Easter + 5`, UNLY
n. 24) fall on Friday and automatically lift Friday meat abstinence (`some .liftedBySolemnity`). -/
private def sacredHeartAndEasterFridaySpec (y : Nat) : Bool :=
  let sh := sacredHeart y
  let ef := easterFriday y
  decide (sh ≠ goodFriday y) && decide ((resolveLiturgicalDay sh).isSolemnity = true) &&
  decide (ef ≠ goodFriday y) && decide ((resolveLiturgicalDay ef).isSolemnity = true)

private theorem check_sacredHeartAndEasterFriday_2000_2100 :
    checkYearRange sacredHeartAndEasterFridaySpec 2000 101 = true := by
  decide

theorem sacred_heart_and_easter_friday_lift_abstinence_2000_2100
    (j : Jurisdiction) (y : Nat) (asc dbk : Bool)
    (hLo : 2000 ≤ y) (hHi : y ≤ 2100) :
    (evaluateDateObligation j (sacredHeart y) asc dbk).penanceObligation =
      some .liftedBySolemnity ∧
    (evaluateDateObligation j (easterFriday y) asc dbk).penanceObligation =
      some .liftedBySolemnity := by
  have hCheck := checkYearRange_sound sacredHeartAndEasterFridaySpec 101 2000 y
    check_sacredHeartAndEasterFriday_2000_2100 hLo (by omega)
  simp only [sacredHeartAndEasterFridaySpec, Bool.and_eq_true, decide_eq_true_eq] at hCheck
  have hW := movable_feasts_exact_weekdays_2000_2100 y hLo hHi
  -- Both sacredHeart y and easterFriday y lie inside year y (March 27..June 29)
  have hYears : (sacredHeart y).year = y ∧ (easterFriday y).year = y := by
    have hYCheck : checkYearRange
        (fun yr => decide ((sacredHeart yr).year = yr) && decide ((easterFriday yr).year = yr))
        2000 101 = true := by
      decide
    have hYr := checkYearRange_sound
      (fun yr => decide ((sacredHeart yr).year = yr) && decide ((easterFriday yr).year = yr))
      101 2000 y hYCheck hLo (by omega)
    simp only [Bool.and_eq_true, decide_eq_true_eq] at hYr
    exact hYr
  constructor
  · apply solemnity_friday_lifts_abstinence_2000_2100 j (sacredHeart y) asc dbk
    · rw [hYears.1]; exact hLo
    · rw [hYears.1]; exact hHi
    · exact hW.2.2.2.2.2.2.2.1
    · rw [hYears.1]; exact hCheck.1.1.1
    · exact hCheck.1.1.2
  · apply solemnity_friday_lifts_abstinence_2000_2100 j (easterFriday y) asc dbk
    · rw [hYears.2]; exact hLo
    · rw [hYears.2]; exact hHi
    · exact hW.2.2.2.1
    · rw [hYears.2]; exact hCheck.1.2
    · exact hCheck.2

/-! ### 6E. Concrete 5-Conference Calendar Date-Divergence Theorems -/

/-- **August 15, 2026 (Saturday — Assumption of the BVM) Across All 5 Jurisdictions:**
On Saturday `2026-08-15`:
- `universalCIC`: obligatory (`true`).
- `usccb`: NOT obligatory (`false`, 1991 Saturday abrogation).
- `cccbCanada`: NOT obligatory (`false`, Canada retains only Jan 1 & Dec 25 on weekdays).
- `cbcewEnglandWales`: NOT obligatory (`false`, Saturday Assumption transferred to Sunday).
- `dbkGermany`: NOT obligatory nationwide (`false`), YET obligatory in Catholic Länder
  such as Bavaria (`dbkRegionalLander := true` → `true`). -/
theorem aug15_2026_saturday_five_jurisdictions :
    dayOfWeek { year := 2026, month := 8, day := 15 } = .sat ∧
    (evaluateDateObligation .universalCIC { year := 2026, month := 8, day := 15 }).massObligatory =
      true ∧
    (evaluateDateObligation .usccb { year := 2026, month := 8, day := 15 }).massObligatory =
      false ∧
    (evaluateDateObligation .cccbCanada { year := 2026, month := 8, day := 15 }).massObligatory =
      false ∧
    (evaluateDateObligation .cbcewEnglandWales
      { year := 2026, month := 8, day := 15 }).massObligatory = false ∧
    (evaluateDateObligation .dbkGermany
      { year := 2026, month := 8, day := 15 } false false).massObligatory = false ∧
    (evaluateDateObligation .dbkGermany
      { year := 2026, month := 8, day := 15 } false true).massObligatory = true := by
  decide

/-- **January 6, 2027 (Wednesday — Epiphany of the Lord) CBCEW vs. USCCB/CCCB Divergence:**
On Wednesday `2027-01-06`:
- `universalCIC` and `cbcewEnglandWales` (post-2017 restoration) obligate Mass (`true`).
- `usccb` and `cccbCanada` transfer Epiphany permanently to Sunday (`false` on Wednesday).
- `dbkGermany` obligates in regional Länder (`true`) and not nationwide (`false`). -/
theorem jan6_2027_epiphany_cbcew_vs_usccb_cccb :
    dayOfWeek { year := 2027, month := 1, day := 6 } = .wed ∧
    (evaluateDateObligation .universalCIC { year := 2027, month := 1, day := 6 }).massObligatory =
      true ∧
    (evaluateDateObligation .cbcewEnglandWales
      { year := 2027, month := 1, day := 6 }).massObligatory = true ∧
    (evaluateDateObligation .usccb { year := 2027, month := 1, day := 6 }).massObligatory =
      false ∧
    (evaluateDateObligation .cccbCanada { year := 2027, month := 1, day := 6 }).massObligatory =
      false ∧
    (evaluateDateObligation .dbkGermany
      { year := 2027, month := 1, day := 6 } false false).massObligatory = false ∧
    (evaluateDateObligation .dbkGermany
      { year := 2027, month := 1, day := 6 } false true).massObligatory = true := by
  decide

/-- **January 1, 2027 (Friday — Mary, Mother of God): Mass Obligation vs. Abstinence Lift:**
On Friday `2027-01-01`:
- Universal CIC, USCCB, CCCB Canada, and DBK Germany ALL obligate Mass (`true`).
- CBCEW England & Wales does NOT obligate Mass on January 1 (`false`), YET Friday meat
  abstinence IS STILL LIFTED (`some .liftedBySolemnity`) in England & Wales and in all other
  jurisdictions because Mary, Mother of God remains a Solemnity (CIC c. 1251)! -/
theorem jan1_2027_friday_five_jurisdictions_and_abstinence_lift :
    dayOfWeek { year := 2027, month := 1, day := 1 } = .fri ∧
    (evaluateDateObligation .universalCIC { year := 2027, month := 1, day := 1 }).massObligatory =
      true ∧
    (evaluateDateObligation .usccb { year := 2027, month := 1, day := 1 }).massObligatory =
      true ∧
    (evaluateDateObligation .cccbCanada { year := 2027, month := 1, day := 1 }).massObligatory =
      true ∧
    (evaluateDateObligation .dbkGermany { year := 2027, month := 1, day := 1 }).massObligatory =
      true ∧
    (evaluateDateObligation .cbcewEnglandWales
      { year := 2027, month := 1, day := 1 }).massObligatory = false ∧
    (evaluateDateObligation .cbcewEnglandWales
      { year := 2027, month := 1, day := 1 }).penanceObligation = some .liftedBySolemnity := by
  decide

/-- **Ascension Thursday `2026-05-14` Across All 5 Jurisdictions & U.S. Ecclesiastical
Provinces:**
In `2026` (Easter `April 5`), Ascension Thursday falls on `May 14`: obligatory in Universal
CIC, CBCEW England & Wales, DBK Germany, and the 5 U.S. Ascension-Thursday provinces
(`ascensionThursdayProvince := true`), while non-obligatory in CCCB Canada and the U.S.
Sunday-Ascension provinces (`ascensionThursdayProvince := false`). -/
theorem ascension_thursday_2026_five_jurisdictions_and_us_provinces :
    ascensionThursday 2026 = { year := 2026, month := 5, day := 14 } ∧
    dayOfWeek { year := 2026, month := 5, day := 14 } = .thu ∧
    (evaluateDateObligation .universalCIC { year := 2026, month := 5, day := 14 }).massObligatory =
      true ∧
    (evaluateDateObligation .cbcewEnglandWales
      { year := 2026, month := 5, day := 14 }).massObligatory = true ∧
    (evaluateDateObligation .dbkGermany { year := 2026, month := 5, day := 14 }).massObligatory =
      true ∧
    (evaluateDateObligation .usccb
      { year := 2026, month := 5, day := 14 } true).massObligatory = true ∧
    (evaluateDateObligation .usccb
      { year := 2026, month := 5, day := 14 } false).massObligatory = false ∧
    (evaluateDateObligation .cccbCanada { year := 2026, month := 5, day := 14 }).massObligatory =
      false := by
  decide

/-- **DBK *Partikularnorm Nr. 15* Nationwide German Holy Days in `2026`:**
On Easter Monday (`2026-04-06`), Whit Monday (`2026-05-25`), and St. Stephen (`2026-12-26`),
Mass attendance is obligatory in Germany (`dbkGermany`) even without regional Länder flags,
yet non-obligatory in Universal CIC, USCCB, CCCB Canada, and CBCEW England & Wales. -/
theorem dbk_particular_holy_days_2026_germany_only :
    easterMonday 2026 = { year := 2026, month := 4, day := 6 } ∧
    whitMonday 2026 = { year := 2026, month := 5, day := 25 } ∧
    (evaluateDateObligation .dbkGermany { year := 2026, month := 4, day := 6 }).massObligatory =
      true ∧
    (evaluateDateObligation .dbkGermany { year := 2026, month := 5, day := 25 }).massObligatory =
      true ∧
    (evaluateDateObligation .dbkGermany { year := 2026, month := 12, day := 26 }).massObligatory =
      true ∧
    (evaluateDateObligation .universalCIC { year := 2026, month := 4, day := 6 }).massObligatory =
      false ∧
    (evaluateDateObligation .usccb { year := 2026, month := 5, day := 25 }).massObligatory =
      false ∧
    (evaluateDateObligation .cbcewEnglandWales
      { year := 2026, month := 12, day := 26 }).massObligatory = false := by
  decide

/-- **Cross-Module Bridge (`LiturgicalCalendar` × `SpecialLawsAndParticular`):**
Confirms exact semantic agreement between `evaluateDateObligation` and
`CanonLaw.SpecialLawsAndParticular.isHolyDayObligatory` on concrete proper-date and
occasionally-transferred calendar witnesses for both Universal CIC and USCCB. -/
theorem bridge_with_special_laws_and_particular :
    (evaluateDateObligation .usccb { year := 2026, month := 8, day := 15 }).massObligatory =
      CanonLaw.SpecialLawsAndParticular.isHolyDayObligatory
        (.usccb true) .assumption .sat false ∧
    (evaluateDateObligation .universalCIC { year := 2026, month := 8, day := 15 }).massObligatory =
      CanonLaw.SpecialLawsAndParticular.isHolyDayObligatory
        .universalBaseline .assumption .sat false ∧
    (evaluateDateObligation .usccb { year := 2025, month := 12, day := 8 }).massObligatory =
      CanonLaw.SpecialLawsAndParticular.isHolyDayObligatory
        (.usccb true) .immaculateConception .mon false ∧
    (evaluateDateObligation .usccb { year := 2024, month := 12, day := 9 }).massObligatory =
      CanonLaw.SpecialLawsAndParticular.isHolyDayObligatory
        (.usccb true) .immaculateConception .mon true := by
  decide

end CanonLaw.LiturgicalCalendar
