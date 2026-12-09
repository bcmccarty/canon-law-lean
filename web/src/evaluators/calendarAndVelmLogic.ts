/**
 * Faithful 1:1 TypeScript mirrors + compilable Lean 4 #eval snippet generators +
 * step-by-step derivation traces for:
 * - CanonLaw.LiturgicalCalendar (Gregorian Easter computus, UNLY 1969 Ranks I.1–III.13,
 *   automatic solemnity transfers, DDW Prot. n. 51/25, and 5-Conference date evaluator)
 * - CanonLaw.VosEstisLuxMundi (March 25, 2023 permanent 20-article VELM, Art. 3/4 seal
 *   immunity, Art. 6 f) lay moderators, Art. 7–13 routing, and 4-instrument collisions)
 */
import type { DerivationStep } from './canonicalLogic'
import type { DayOfWeekKey, PenanceObligationKey } from './particularAndTemporalLogic'

// ══════════════════════════════════════════════════════════════════════════════
// 1. GREGORIAN LITURGICAL CALENDAR & 5-CONFERENCE DATE EVALUATOR
//    Mirrors CanonLaw/LiturgicalCalendar.lean & CanonLaw/ParticularLawMatrix.lean
// ══════════════════════════════════════════════════════════════════════════════

export type MatrixJurisdictionKey =
  | 'universalCIC'
  | 'usccb'
  | 'cccbCanada'
  | 'cbcewEnglandWales'
  | 'dbkGermany'

export type MatrixLiturgicalFeastKey =
  | 'sunday'
  | 'nativity'
  | 'epiphany'
  | 'ascension'
  | 'corpusChristi'
  | 'maryMotherOfGod'
  | 'immaculateConception'
  | 'assumption'
  | 'saintJoseph'
  | 'saintsPeterAndPaul'
  | 'allSaints'
  | 'easterMonday'
  | 'whitMonday'
  | 'saintStephenDec26'

export type LiturgicalRankKey =
  | 'I_1_easterTriduum'
  | 'I_2_primaryFeastsAndPrivilegedSeasons'
  | 'I_3_generalSolemnitiesAndAllSouls'
  | 'I_4_properSolemnities'
  | 'II_5_feastsOfTheLord'
  | 'II_6_sundaysChristmasAndOrdinaryTime'
  | 'II_7_generalFeastsOfBVMAndSaints'
  | 'II_8_properFeasts'
  | 'II_9_privilegedWeekdays'
  | 'III_10_generalObligatoryMemorials'
  | 'III_11_properObligatoryMemorials'
  | 'III_12_optionalMemorials'
  | 'III_13_ordinaryWeekdays'

export type LiturgicalCelebrationKey =
  | 'easterSunday'
  | 'holyThursday'
  | 'goodFriday'
  | 'holySaturday'
  | 'palmSunday'
  | 'weekdayOfHolyWeek'
  | 'easterMonday'
  | 'easterOctaveDay'
  | 'ashWednesday'
  | 'ascensionThursday'
  | 'pentecost'
  | 'whitMonday'
  | 'sundayOfAdvent1'
  | 'sundayOfAdvent2'
  | 'sundayOfAdvent3'
  | 'sundayOfAdvent4'
  | 'sundayOfLent'
  | 'sundayOfEaster'
  | 'nativity'
  | 'epiphany'
  | 'maryMotherOfGod'
  | 'saintJoseph'
  | 'annunciation'
  | 'trinitySunday'
  | 'corpusChristiThursday'
  | 'sacredHeart'
  | 'nativityOfJohnBaptist'
  | 'saintsPeterAndPaul'
  | 'assumption'
  | 'allSaints'
  | 'christTheKing'
  | 'immaculateConception'
  | 'allSouls'
  | 'saintStephenDec26'
  | 'sundayOrdinaryOrChristmas'
  | 'privilegedWeekday'
  | 'ordinaryWeekday'

export type MatrixPenitentialDayKey =
  | 'ashWednesday'
  | 'goodFriday'
  | 'lentenFridayNonSolemnity'
  | 'lentenFridaySolemnity'
  | 'nonLentenFridayNonSolemnity'
  | 'nonLentenFridaySolemnity'

export interface CalendarDateJS {
  year: number
  month: number
  day: number
}

export interface GregorianCalendarSimInput {
  dateISO: string // YYYY-MM-DD
  jurisdiction: MatrixJurisdictionKey
  ascensionThursdayProvince: boolean
  dbkRegionalLander: boolean
}

export interface ConferenceDateComparisonRow {
  jurisdiction: MatrixJurisdictionKey
  shortName: string
  massObligatory: boolean
  penanceObligation: PenanceObligationKey | null
  penanceShort: string
}

export interface GregorianCalendarSimResult {
  validDate: boolean
  date: CalendarDateJS
  dateFormatted: string
  dayOfWeek: DayOfWeekKey
  dayOfWeekLabel: string
  easterDate: CalendarDateJS
  easterFormatted: string
  celebration: LiturgicalCelebrationKey
  celebrationLabel: string
  rank: LiturgicalRankKey
  rankLabel: string
  isSolemnity: boolean
  transferredFrom: CalendarDateJS | null
  occasionallyTransferred: boolean
  holyDayFeast: MatrixLiturgicalFeastKey | null
  massObligatory: boolean
  massLabel: string
  massDetail: string
  penitentialDay: MatrixPenitentialDayKey | null
  penanceObligation: PenanceObligationKey | null
  penanceLabel: string
  penanceDetail: string
  conferenceComparison: ConferenceDateComparisonRow[]
  conferencesDivergeMass: boolean
  conferencesDivergePenance: boolean
  derivation: DerivationStep[]
  leanSnippet: string
}

export const CALENDAR_JURISDICTION_LABELS: Record<MatrixJurisdictionKey, { name: string; short: string }> = {
  universalCIC: { name: 'Universal 1983 CIC Baseline', short: 'Universal CIC' },
  usccb: { name: 'USCCB (United States)', short: 'USCCB' },
  cccbCanada: { name: 'CCCB (Canada)', short: 'CCCB Canada' },
  cbcewEnglandWales: { name: 'CBCEW (England & Wales)', short: 'CBCEW' },
  dbkGermany: { name: 'DBK (Germany)', short: 'DBK Germany' },
}

export const DAY_OF_WEEK_LABELS: Record<DayOfWeekKey, string> = {
  sun: 'Sunday',
  mon: 'Monday',
  tue: 'Tuesday',
  wed: 'Wednesday',
  thu: 'Thursday',
  fri: 'Friday',
  sat: 'Saturday',
}

export const RANK_LABELS: Record<LiturgicalRankKey, string> = {
  I_1_easterTriduum: 'Rank I.1 — Easter Triduum',
  I_2_primaryFeastsAndPrivilegedSeasons: 'Rank I.2 — Primary Feast / Privileged Season',
  I_3_generalSolemnitiesAndAllSouls: 'Rank I.3 — General Calendar Solemnity / All Souls',
  I_4_properSolemnities: 'Rank I.4 — Proper Solemnity',
  II_5_feastsOfTheLord: 'Rank II.5 — Feast of the Lord',
  II_6_sundaysChristmasAndOrdinaryTime: 'Rank II.6 — Sunday of Ordinary / Christmas Time',
  II_7_generalFeastsOfBVMAndSaints: 'Rank II.7 — General Feast',
  II_8_properFeasts: 'Rank II.8 — Proper Feast',
  II_9_privilegedWeekdays: 'Rank II.9 — Privileged Weekday',
  III_10_generalObligatoryMemorials: 'Rank III.10 — Obligatory Memorial',
  III_11_properObligatoryMemorials: 'Rank III.11 — Proper Obligatory Memorial',
  III_12_optionalMemorials: 'Rank III.12 — Optional Memorial',
  III_13_ordinaryWeekdays: 'Rank III.13 — Ordinary Weekday',
}

export const CELEBRATION_LABELS: Record<LiturgicalCelebrationKey, string> = {
  easterSunday: 'Easter Sunday of the Resurrection of the Lord',
  holyThursday: 'Holy Thursday (Lord’s Supper)',
  goodFriday: 'Good Friday of the Passion of the Lord',
  holySaturday: 'Holy Saturday',
  palmSunday: 'Palm Sunday of the Passion of the Lord',
  weekdayOfHolyWeek: 'Weekday of Holy Week',
  easterMonday: 'Monday within the Octave of Easter (Ostermontag)',
  easterOctaveDay: 'Day within the Octave of Easter (UNLY n. 24 Solemnity)',
  ashWednesday: 'Ash Wednesday',
  ascensionThursday: 'Solemnity of the Ascension of the Lord',
  pentecost: 'Solemnity of Pentecost',
  whitMonday: 'Whit Monday (BVM Mother of the Church / Pfingstmontag)',
  sundayOfAdvent1: 'First Sunday of Advent',
  sundayOfAdvent2: 'Second Sunday of Advent',
  sundayOfAdvent3: 'Third Sunday of Advent (Gaudete)',
  sundayOfAdvent4: 'Fourth Sunday of Advent',
  sundayOfLent: 'Sunday of Lent',
  sundayOfEaster: 'Sunday of Easter',
  nativity: 'Solemnity of the Nativity of the Lord (Christmas)',
  epiphany: 'Solemnity of the Epiphany of the Lord',
  maryMotherOfGod: 'Solemnity of Mary, the Holy Mother of God',
  saintJoseph: 'Solemnity of St. Joseph, Spouse of the BVM',
  annunciation: 'Solemnity of the Annunciation of the Lord',
  trinitySunday: 'Solemnity of the Most Holy Trinity',
  corpusChristiThursday: 'Solemnity of the Most Holy Body and Blood of Christ (Corpus Christi)',
  sacredHeart: 'Solemnity of the Most Sacred Heart of Jesus',
  nativityOfJohnBaptist: 'Solemnity of the Nativity of St. John the Baptist',
  saintsPeterAndPaul: 'Solemnity of Sts. Peter and Paul, Apostles',
  assumption: 'Solemnity of the Assumption of the BVM',
  allSaints: 'Solemnity of All Saints',
  christTheKing: 'Solemnity of Our Lord Jesus Christ, King of the Universe',
  immaculateConception: 'Solemnity of the Immaculate Conception of the BVM',
  allSouls: 'Commemoration of All the Faithful Departed (All Souls)',
  saintStephenDec26: 'Feast of St. Stephen, First Martyr (Zweiter Weihnachtstag)',
  sundayOrdinaryOrChristmas: 'Sunday of Ordinary or Christmas Time',
  privilegedWeekday: 'Privileged Weekday (Lent / Late Advent / Christmas Octave)',
  ordinaryWeekday: 'Ordinary Weekday (Feria)',
}

const MONTH_ABBR = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec']

export function formatCalendarDate(d: CalendarDateJS): string {
  const mName = MONTH_ABBR[d.month - 1] ?? `M${d.month}`
  return `${mName} ${d.day}, ${d.year}`
}

export function formatCalendarDateISO(d: CalendarDateJS): string {
  const y = String(d.year).padStart(4, '0')
  const m = String(d.month).padStart(2, '0')
  const day = String(d.day).padStart(2, '0')
  return `${y}-${m}-${day}`
}

export function parseISODate(raw: string): CalendarDateJS | null {
  const m = raw.trim().match(/^(\d{4})-(\d{1,2})-(\d{1,2})$/)
  if (!m) return null
  const year = parseInt(m[1], 10)
  const month = parseInt(m[2], 10)
  const day = parseInt(m[3], 10)
  const d: CalendarDateJS = { year, month, day }
  return isValidDateJS(d) ? d : null
}

function dateEq(a: CalendarDateJS, b: CalendarDateJS): boolean {
  return a.year === b.year && a.month === b.month && a.day === b.day
}

export function isLeapYearJS(year: number): boolean {
  return (year % 4 === 0 && year % 100 !== 0) || year % 400 === 0
}

export function daysInMonthJS(year: number, month: number): number {
  switch (month) {
    case 1:
    case 3:
    case 5:
    case 7:
    case 8:
    case 10:
    case 12:
      return 31
    case 4:
    case 6:
    case 9:
    case 11:
      return 30
    case 2:
      return isLeapYearJS(year) ? 29 : 28
    default:
      return 0
  }
}

export function isValidDateJS(d: CalendarDateJS): boolean {
  return (
    Number.isInteger(d.year) &&
    d.year >= 1583 &&
    d.year <= 9999 &&
    Number.isInteger(d.month) &&
    d.month >= 1 &&
    d.month <= 12 &&
    Number.isInteger(d.day) &&
    d.day >= 1 &&
    d.day <= daysInMonthJS(d.year, d.month)
  )
}

export function dateToJDNJS(d: CalendarDateJS): number {
  const a = Math.floor((14 - d.month) / 12)
  const y2 = d.year + 4800 - a
  const m2 = d.month + 12 * a - 3
  const pos =
    d.day +
    Math.floor((153 * m2 + 2) / 5) +
    365 * y2 +
    Math.floor(y2 / 4) +
    Math.floor(y2 / 400)
  const neg = Math.floor(y2 / 100) + 32045
  return pos - neg
}

export function jdnToDateJS(j: number): CalendarDateJS {
  const a = j + 32044
  const b = Math.floor((4 * a + 3) / 146097)
  const c = a - Math.floor((146097 * b) / 4)
  const d = Math.floor((4 * c + 3) / 1461)
  const e = c - Math.floor((1461 * d) / 4)
  const m = Math.floor((5 * e + 2) / 153)
  const day = e - Math.floor((153 * m + 2) / 5) + 1
  const month = m + 3 - 12 * Math.floor(m / 10)
  const year = 100 * b + d + Math.floor(m / 10) - 4800
  return { year, month, day }
}

export function addDaysJS(d: CalendarDateJS, offset: number): CalendarDateJS {
  return jdnToDateJS(dateToJDNJS(d) + offset)
}

export function dayOfWeekNumJS(d: CalendarDateJS): number {
  return (dateToJDNJS(d) + 1) % 7
}

export function dayOfWeekJS(d: CalendarDateJS): DayOfWeekKey {
  switch (dayOfWeekNumJS(d)) {
    case 0:
      return 'sun'
    case 1:
      return 'mon'
    case 2:
      return 'tue'
    case 3:
      return 'wed'
    case 4:
      return 'thu'
    case 5:
      return 'fri'
    default:
      return 'sat'
  }
}

function dateLE(a: CalendarDateJS, b: CalendarDateJS): boolean {
  return dateToJDNJS(a) <= dateToJDNJS(b)
}

function dateLT(a: CalendarDateJS, b: CalendarDateJS): boolean {
  return dateToJDNJS(a) < dateToJDNJS(b)
}

export function gregorianEasterJS(year: number): CalendarDateJS {
  const a = year % 19
  const b = Math.floor(year / 100)
  const c = year % 100
  const d = Math.floor(b / 4)
  const e = b % 4
  const f = Math.floor((b + 8) / 25)
  const g = Math.floor((b + 1 - f) / 3)
  const h = (19 * a + b + 15 - d - g) % 30
  const i = Math.floor(c / 4)
  const k = c % 4
  const l = (32 + 2 * e + 2 * i - h - k) % 7
  const m = Math.floor((a + 11 * h + 22 * l) / 451)
  const n = h + l + 114 - 7 * m
  const month = Math.floor(n / 31)
  const day = (n % 31) + 1
  return { year, month, day }
}

function firstSundayOfAdventJS(year: number): CalendarDateJS {
  const dec25: CalendarDateJS = { year, month: 12, day: 25 }
  const w = dayOfWeekNumJS(dec25)
  const offset = w === 0 ? -28 : -(21 + w)
  return addDaysJS(dec25, offset)
}

function isInLentJS(d: CalendarDateJS): boolean {
  const easter = gregorianEasterJS(d.year)
  return dateLE(addDaysJS(easter, -46), d) && dateLE(d, addDaysJS(easter, -3))
}

function isInHolyWeekJS(d: CalendarDateJS): boolean {
  const easter = gregorianEasterJS(d.year)
  return dateLE(addDaysJS(easter, -7), d) && dateLE(d, addDaysJS(easter, -1))
}

function isInEasterOctaveJS(d: CalendarDateJS): boolean {
  const easter = gregorianEasterJS(d.year)
  return dateLE(easter, d) && dateLE(d, addDaysJS(easter, 7))
}

function isInChristmasOctaveJS(d: CalendarDateJS): boolean {
  return d.month === 12 && d.day >= 26 && d.day <= 31
}

function isSundayOfLentJS(d: CalendarDateJS): boolean {
  const easter = gregorianEasterJS(d.year)
  return dayOfWeekJS(d) === 'sun' && dateLT(addDaysJS(easter, -46), d) && dateLE(d, addDaysJS(easter, -7))
}

function isSundayOfEasterJS(d: CalendarDateJS): boolean {
  const easter = gregorianEasterJS(d.year)
  return dayOfWeekJS(d) === 'sun' && dateLT(easter, d) && dateLE(d, addDaysJS(easter, 49))
}

export function observedImmaculateConceptionDateJS(year: number): CalendarDateJS {
  const dec8: CalendarDateJS = { year, month: 12, day: 8 }
  return dayOfWeekJS(dec8) === 'sun' ? { year, month: 12, day: 9 } : dec8
}

export function observedSaintJosephDateJS(year: number): CalendarDateJS {
  const mar19: CalendarDateJS = { year, month: 3, day: 19 }
  if (isInHolyWeekJS(mar19)) return addDaysJS(addDaysJS(gregorianEasterJS(year), -7), -1)
  if (dayOfWeekJS(mar19) === 'sun') return { year, month: 3, day: 20 }
  return mar19
}

export function observedAnnunciationDateJS(year: number): CalendarDateJS {
  const mar25: CalendarDateJS = { year, month: 3, day: 25 }
  if (isInHolyWeekJS(mar25) || isInEasterOctaveJS(mar25)) return addDaysJS(gregorianEasterJS(year), 8)
  if (dayOfWeekJS(mar25) === 'sun') return { year, month: 3, day: 26 }
  return mar25
}

export interface LiturgicalDayResolutionJS {
  celebration: LiturgicalCelebrationKey
  rank: LiturgicalRankKey
  isSolemnity: boolean
  transferredFrom: CalendarDateJS | null
  occasionallyTransferred: boolean
  holyDayFeast: MatrixLiturgicalFeastKey | null
}

export function resolveLiturgicalDayJS(d: CalendarDateJS): LiturgicalDayResolutionJS {
  const y = d.year
  const dow = dayOfWeekJS(d)
  const easter = gregorianEasterJS(y)
  const advent1 = firstSundayOfAdventJS(y)

  if (dateEq(d, easter)) {
    return { celebration: 'easterSunday', rank: 'I_1_easterTriduum', isSolemnity: true, transferredFrom: null, occasionallyTransferred: false, holyDayFeast: 'sunday' }
  }
  if (dateEq(d, addDaysJS(easter, -3))) {
    return { celebration: 'holyThursday', rank: 'I_1_easterTriduum', isSolemnity: false, transferredFrom: null, occasionallyTransferred: false, holyDayFeast: null }
  }
  if (dateEq(d, addDaysJS(easter, -2))) {
    return { celebration: 'goodFriday', rank: 'I_1_easterTriduum', isSolemnity: false, transferredFrom: null, occasionallyTransferred: false, holyDayFeast: null }
  }
  if (dateEq(d, addDaysJS(easter, -1))) {
    return { celebration: 'holySaturday', rank: 'I_1_easterTriduum', isSolemnity: false, transferredFrom: null, occasionallyTransferred: false, holyDayFeast: null }
  }
  if (dateEq(d, { year: y, month: 12, day: 25 })) {
    return { celebration: 'nativity', rank: 'I_2_primaryFeastsAndPrivilegedSeasons', isSolemnity: true, transferredFrom: null, occasionallyTransferred: false, holyDayFeast: 'nativity' }
  }
  if (dateEq(d, { year: y, month: 1, day: 6 })) {
    return { celebration: 'epiphany', rank: 'I_2_primaryFeastsAndPrivilegedSeasons', isSolemnity: true, transferredFrom: null, occasionallyTransferred: false, holyDayFeast: 'epiphany' }
  }
  if (dateEq(d, addDaysJS(easter, 39))) {
    return { celebration: 'ascensionThursday', rank: 'I_2_primaryFeastsAndPrivilegedSeasons', isSolemnity: true, transferredFrom: null, occasionallyTransferred: false, holyDayFeast: 'ascension' }
  }
  if (dateEq(d, addDaysJS(easter, 49))) {
    return { celebration: 'pentecost', rank: 'I_2_primaryFeastsAndPrivilegedSeasons', isSolemnity: true, transferredFrom: null, occasionallyTransferred: false, holyDayFeast: 'sunday' }
  }
  if (dateEq(d, addDaysJS(easter, -46))) {
    return { celebration: 'ashWednesday', rank: 'I_2_primaryFeastsAndPrivilegedSeasons', isSolemnity: false, transferredFrom: null, occasionallyTransferred: false, holyDayFeast: null }
  }
  if (dateEq(d, addDaysJS(easter, -7))) {
    return { celebration: 'palmSunday', rank: 'I_2_primaryFeastsAndPrivilegedSeasons', isSolemnity: false, transferredFrom: null, occasionallyTransferred: false, holyDayFeast: 'sunday' }
  }
  if (isInHolyWeekJS(d)) {
    return { celebration: 'weekdayOfHolyWeek', rank: 'I_2_primaryFeastsAndPrivilegedSeasons', isSolemnity: false, transferredFrom: null, occasionallyTransferred: false, holyDayFeast: null }
  }
  if (dateEq(d, addDaysJS(easter, 1))) {
    return { celebration: 'easterMonday', rank: 'I_2_primaryFeastsAndPrivilegedSeasons', isSolemnity: true, transferredFrom: null, occasionallyTransferred: false, holyDayFeast: 'easterMonday' }
  }
  if (isInEasterOctaveJS(d)) {
    if (dow === 'sun') {
      return { celebration: 'sundayOfEaster', rank: 'I_2_primaryFeastsAndPrivilegedSeasons', isSolemnity: true, transferredFrom: null, occasionallyTransferred: false, holyDayFeast: 'sunday' }
    }
    return { celebration: 'easterOctaveDay', rank: 'I_2_primaryFeastsAndPrivilegedSeasons', isSolemnity: true, transferredFrom: null, occasionallyTransferred: false, holyDayFeast: null }
  }
  if (dateEq(d, advent1)) {
    return { celebration: 'sundayOfAdvent1', rank: 'I_2_primaryFeastsAndPrivilegedSeasons', isSolemnity: false, transferredFrom: null, occasionallyTransferred: false, holyDayFeast: 'sunday' }
  }
  if (dateEq(d, addDaysJS(advent1, 7))) {
    return { celebration: 'sundayOfAdvent2', rank: 'I_2_primaryFeastsAndPrivilegedSeasons', isSolemnity: false, transferredFrom: null, occasionallyTransferred: false, holyDayFeast: 'sunday' }
  }
  if (dateEq(d, addDaysJS(advent1, 14))) {
    return { celebration: 'sundayOfAdvent3', rank: 'I_2_primaryFeastsAndPrivilegedSeasons', isSolemnity: false, transferredFrom: null, occasionallyTransferred: false, holyDayFeast: 'sunday' }
  }
  if (dateEq(d, addDaysJS(advent1, 21))) {
    return { celebration: 'sundayOfAdvent4', rank: 'I_2_primaryFeastsAndPrivilegedSeasons', isSolemnity: false, transferredFrom: null, occasionallyTransferred: false, holyDayFeast: 'sunday' }
  }
  if (isSundayOfLentJS(d)) {
    return { celebration: 'sundayOfLent', rank: 'I_2_primaryFeastsAndPrivilegedSeasons', isSolemnity: false, transferredFrom: null, occasionallyTransferred: false, holyDayFeast: 'sunday' }
  }
  if (isSundayOfEasterJS(d)) {
    return { celebration: 'sundayOfEaster', rank: 'I_2_primaryFeastsAndPrivilegedSeasons', isSolemnity: false, transferredFrom: null, occasionallyTransferred: false, holyDayFeast: 'sunday' }
  }
  if (dateEq(d, addDaysJS(easter, 56))) {
    return { celebration: 'trinitySunday', rank: 'I_3_generalSolemnitiesAndAllSouls', isSolemnity: true, transferredFrom: null, occasionallyTransferred: false, holyDayFeast: 'sunday' }
  }
  if (dateEq(d, addDaysJS(easter, 60))) {
    return { celebration: 'corpusChristiThursday', rank: 'I_3_generalSolemnitiesAndAllSouls', isSolemnity: true, transferredFrom: null, occasionallyTransferred: false, holyDayFeast: 'corpusChristi' }
  }
  if (dateEq(d, addDaysJS(easter, 68))) {
    return { celebration: 'sacredHeart', rank: 'I_3_generalSolemnitiesAndAllSouls', isSolemnity: true, transferredFrom: null, occasionallyTransferred: false, holyDayFeast: null }
  }
  if (dateEq(d, addDaysJS(advent1, -7))) {
    return { celebration: 'christTheKing', rank: 'I_3_generalSolemnitiesAndAllSouls', isSolemnity: true, transferredFrom: null, occasionallyTransferred: false, holyDayFeast: 'sunday' }
  }
  if (dateEq(d, observedAnnunciationDateJS(y))) {
    const proper: CalendarDateJS = { year: y, month: 3, day: 25 }
    const moved = !dateEq(d, proper)
    return { celebration: 'annunciation', rank: 'I_3_generalSolemnitiesAndAllSouls', isSolemnity: true, transferredFrom: moved ? proper : null, occasionallyTransferred: moved, holyDayFeast: null }
  }
  if (dateEq(d, { year: y, month: 1, day: 1 })) {
    return { celebration: 'maryMotherOfGod', rank: 'I_3_generalSolemnitiesAndAllSouls', isSolemnity: true, transferredFrom: null, occasionallyTransferred: false, holyDayFeast: 'maryMotherOfGod' }
  }
  if (dateEq(d, observedSaintJosephDateJS(y))) {
    const proper: CalendarDateJS = { year: y, month: 3, day: 19 }
    const moved = !dateEq(d, proper)
    return { celebration: 'saintJoseph', rank: 'I_3_generalSolemnitiesAndAllSouls', isSolemnity: true, transferredFrom: moved ? proper : null, occasionallyTransferred: moved, holyDayFeast: 'saintJoseph' }
  }
  if (dateEq(d, { year: y, month: 6, day: 24 })) {
    return { celebration: 'nativityOfJohnBaptist', rank: 'I_3_generalSolemnitiesAndAllSouls', isSolemnity: true, transferredFrom: null, occasionallyTransferred: false, holyDayFeast: dow === 'sun' ? 'sunday' : null }
  }
  if (dateEq(d, { year: y, month: 6, day: 29 })) {
    return { celebration: 'saintsPeterAndPaul', rank: 'I_3_generalSolemnitiesAndAllSouls', isSolemnity: true, transferredFrom: null, occasionallyTransferred: false, holyDayFeast: 'saintsPeterAndPaul' }
  }
  if (dateEq(d, { year: y, month: 8, day: 15 })) {
    return { celebration: 'assumption', rank: 'I_3_generalSolemnitiesAndAllSouls', isSolemnity: true, transferredFrom: null, occasionallyTransferred: false, holyDayFeast: 'assumption' }
  }
  if (dateEq(d, { year: y, month: 11, day: 1 })) {
    return { celebration: 'allSaints', rank: 'I_3_generalSolemnitiesAndAllSouls', isSolemnity: true, transferredFrom: null, occasionallyTransferred: false, holyDayFeast: 'allSaints' }
  }
  if (dateEq(d, { year: y, month: 11, day: 2 })) {
    return { celebration: 'allSouls', rank: 'I_3_generalSolemnitiesAndAllSouls', isSolemnity: false, transferredFrom: null, occasionallyTransferred: false, holyDayFeast: dow === 'sun' ? 'sunday' : null }
  }
  if (dateEq(d, observedImmaculateConceptionDateJS(y))) {
    const proper: CalendarDateJS = { year: y, month: 12, day: 8 }
    const moved = !dateEq(d, proper)
    return { celebration: 'immaculateConception', rank: 'I_3_generalSolemnitiesAndAllSouls', isSolemnity: true, transferredFrom: moved ? proper : null, occasionallyTransferred: moved, holyDayFeast: 'immaculateConception' }
  }
  if (dow === 'sun') {
    return { celebration: 'sundayOrdinaryOrChristmas', rank: 'II_6_sundaysChristmasAndOrdinaryTime', isSolemnity: false, transferredFrom: null, occasionallyTransferred: false, holyDayFeast: 'sunday' }
  }
  if (dateEq(d, { year: y, month: 12, day: 26 })) {
    return { celebration: 'saintStephenDec26', rank: 'II_7_generalFeastsOfBVMAndSaints', isSolemnity: false, transferredFrom: null, occasionallyTransferred: false, holyDayFeast: 'saintStephenDec26' }
  }
  if (dateEq(d, addDaysJS(easter, 50))) {
    return { celebration: 'whitMonday', rank: 'III_10_generalObligatoryMemorials', isSolemnity: false, transferredFrom: null, occasionallyTransferred: false, holyDayFeast: 'whitMonday' }
  }
  if (isInLentJS(d) || isInChristmasOctaveJS(d) || (d.month === 12 && d.day >= 17 && d.day <= 24)) {
    return { celebration: 'privilegedWeekday', rank: 'II_9_privilegedWeekdays', isSolemnity: false, transferredFrom: null, occasionallyTransferred: false, holyDayFeast: null }
  }
  return { celebration: 'ordinaryWeekday', rank: 'III_13_ordinaryWeekdays', isSolemnity: false, transferredFrom: null, occasionallyTransferred: false, holyDayFeast: null }
}

export function isMatrixHolyDayObligatoryJS(
  j: MatrixJurisdictionKey,
  feast: MatrixLiturgicalFeastKey,
  day: DayOfWeekKey,
  occasionallyTransferred: boolean,
  usccbAscensionOnSunday: boolean,
  dbkRegionalFeastsActive: boolean
): boolean {
  if (occasionallyTransferred && feast !== 'sunday') return false
  const isSatOrMon = day === 'sat' || day === 'mon'
  switch (j) {
    case 'universalCIC':
      return feast !== 'easterMonday' && feast !== 'whitMonday' && feast !== 'saintStephenDec26'
    case 'usccb':
      switch (feast) {
        case 'sunday':
        case 'nativity':
        case 'immaculateConception':
          return true
        case 'epiphany':
        case 'corpusChristi':
          return day === 'sun'
        case 'ascension':
          return usccbAscensionOnSunday ? day === 'sun' : day === 'thu'
        case 'maryMotherOfGod':
        case 'assumption':
        case 'allSaints':
          return !isSatOrMon
        default:
          return false
      }
    case 'cccbCanada':
      switch (feast) {
        case 'sunday':
        case 'nativity':
        case 'maryMotherOfGod':
          return true
        case 'epiphany':
        case 'ascension':
        case 'corpusChristi':
          return day === 'sun'
        default:
          return false
      }
    case 'cbcewEnglandWales':
      switch (feast) {
        case 'sunday':
        case 'nativity':
          return true
        case 'ascension':
          return day === 'thu'
        case 'corpusChristi':
          return day === 'sun'
        case 'epiphany':
        case 'saintsPeterAndPaul':
        case 'assumption':
        case 'allSaints':
          return !isSatOrMon
        default:
          return false
      }
    case 'dbkGermany':
      switch (feast) {
        case 'sunday':
        case 'nativity':
        case 'maryMotherOfGod':
        case 'easterMonday':
        case 'whitMonday':
        case 'saintStephenDec26':
          return true
        case 'ascension':
          return day === 'thu'
        case 'epiphany':
        case 'corpusChristi':
        case 'assumption':
        case 'allSaints':
          return dbkRegionalFeastsActive
        default:
          return false
      }
  }
}

export function evaluateMatrixFridayPenanceJS(
  j: MatrixJurisdictionKey,
  day: MatrixPenitentialDayKey
): PenanceObligationKey {
  if (day === 'ashWednesday' || day === 'goodFriday') return 'mandatoryFastAndMeatAbstinence'
  if (day === 'lentenFridaySolemnity' || day === 'nonLentenFridaySolemnity') return 'liftedBySolemnity'
  if (day === 'lentenFridayNonSolemnity') {
    return j === 'universalCIC' || j === 'usccb' || j === 'cbcewEnglandWales'
      ? 'mandatoryMeatAbstinence'
      : 'meatAbstinenceOrSubstitutePenance'
  }
  return j === 'universalCIC' || j === 'cbcewEnglandWales'
    ? 'mandatoryMeatAbstinence'
    : 'meatAbstinenceOrSubstitutePenance'
}

function penanceShortLabel(p: PenanceObligationKey | null): string {
  switch (p) {
    case 'mandatoryFastAndMeatAbstinence':
      return 'Fast & meat abstinence'
    case 'mandatoryMeatAbstinence':
      return 'Mandatory meat abstinence'
    case 'meatAbstinenceOrSubstitutePenance':
      return 'Abstinence or substitute'
    case 'liftedBySolemnity':
      return 'Lifted by solemnity (c. 1251)'
    default:
      return 'None (non-penitential day)'
  }
}

export function evaluateDateObligationCoreJS(
  j: MatrixJurisdictionKey,
  d: CalendarDateJS,
  ascensionThursdayProvince: boolean,
  dbkRegionalLander: boolean
) {
  const dow = dayOfWeekJS(d)
  const res = resolveLiturgicalDayJS(d)
  const usccbAscensionOnSunday = !ascensionThursdayProvince
  const massObligatory =
    dow === 'sun'
      ? isMatrixHolyDayObligatoryJS(j, 'sunday', 'sun', false, usccbAscensionOnSunday, dbkRegionalLander)
      : res.holyDayFeast
        ? isMatrixHolyDayObligatoryJS(
            j,
            res.holyDayFeast,
            dow,
            res.occasionallyTransferred,
            usccbAscensionOnSunday,
            dbkRegionalLander
          )
        : false

  const easter = gregorianEasterJS(d.year)
  let penDay: MatrixPenitentialDayKey | null = null
  if (dateEq(d, addDaysJS(easter, -46))) {
    penDay = 'ashWednesday'
  } else if (dateEq(d, addDaysJS(easter, -2))) {
    penDay = 'goodFriday'
  } else if (dow === 'fri') {
    if (isInLentJS(d)) {
      penDay = res.isSolemnity ? 'lentenFridaySolemnity' : 'lentenFridayNonSolemnity'
    } else {
      penDay = res.isSolemnity ? 'nonLentenFridaySolemnity' : 'nonLentenFridayNonSolemnity'
    }
  }
  const penObl = penDay ? evaluateMatrixFridayPenanceJS(j, penDay) : null

  return {
    dow,
    res,
    massObligatory,
    penDay,
    penObl,
  }
}

export function evaluateGregorianCalendarSim(input: GregorianCalendarSimInput): GregorianCalendarSimResult {
  const parsed = parseISODate(input.dateISO)
  const d: CalendarDateJS = parsed ?? { year: 2030, month: 12, day: 9 }
  const validDate = parsed !== null

  const core = evaluateDateObligationCoreJS(
    input.jurisdiction,
    d,
    input.ascensionThursdayProvince,
    input.dbkRegionalLander
  )
  const easter = gregorianEasterJS(d.year)
  const allJuris: MatrixJurisdictionKey[] = [
    'universalCIC',
    'usccb',
    'cccbCanada',
    'cbcewEnglandWales',
    'dbkGermany',
  ]
  const conferenceComparison: ConferenceDateComparisonRow[] = allJuris.map((jur) => {
    const r = evaluateDateObligationCoreJS(
      jur,
      d,
      input.ascensionThursdayProvince,
      input.dbkRegionalLander
    )
    return {
      jurisdiction: jur,
      shortName: CALENDAR_JURISDICTION_LABELS[jur].short,
      massObligatory: r.massObligatory,
      penanceObligation: r.penObl,
      penanceShort: penanceShortLabel(r.penObl),
    }
  })

  const massSet = new Set(conferenceComparison.map((x) => x.massObligatory))
  const penSet = new Set(conferenceComparison.map((x) => x.penanceObligation ?? 'none'))
  const conferencesDivergeMass = massSet.size > 1
  const conferencesDivergePenance = penSet.size > 1

  const massLabel = core.massObligatory ? 'Obligatory Mass' : 'Not Obligatory'
  let massDetail = ''
  if (core.dow === 'sun') {
    massDetail = 'Every Sunday obligates Mass universally across all five jurisdictions (CIC c. 1246 §1).'
  } else if (core.res.occasionallyTransferred && core.res.transferredFrom) {
    massDetail = `Occasionally transferred from ${formatCalendarDate(core.res.transferredFrom)} — under Jan 23, 2025 DDW Note Prot. n. 51/25, Mass obligation NEVER transfers to the day ad quem.`
  } else if (core.massObligatory) {
    massDetail = `Binding Holy Day of Obligation in ${CALENDAR_JURISDICTION_LABELS[input.jurisdiction].short} on ${DAY_OF_WEEK_LABELS[core.dow]}.`
  } else if (core.res.holyDayFeast) {
    massDetail = `Non-obligatory on ${DAY_OF_WEEK_LABELS[core.dow]} under ${CALENDAR_JURISDICTION_LABELS[input.jurisdiction].short} particular norms (c. 1246 §2).`
  } else {
    massDetail = 'Not a Sunday or designated Holy Day of Obligation.'
  }

  const penanceLabel = penanceShortLabel(core.penObl)
  let penanceDetail = 'Non-penitential weekday or Sunday.'
  if (core.penDay === 'ashWednesday' || core.penDay === 'goodFriday') {
    penanceDetail = 'Universal law of fast (ages 18–59) and meat abstinence (ages 14+) across all five jurisdictions (c. 1252).'
  } else if (core.penObl === 'liftedBySolemnity') {
    penanceDetail =
      core.res.celebration === 'easterOctaveDay'
        ? 'Easter Friday carries Solemnity rank under UNLY n. 24, lifting Friday abstinence universally (c. 1251).'
        : 'Solemnity falling on a Friday automatically lifts Friday meat abstinence (CIC c. 1251).'
  } else if (core.penObl === 'mandatoryMeatAbstinence') {
    penanceDetail = `Mandatory Friday meat abstinence in ${CALENDAR_JURISDICTION_LABELS[input.jurisdiction].short} (cc. 1251, 1253).`
  } else if (core.penObl === 'meatAbstinenceOrSubstitutePenance') {
    penanceDetail = `Friday penance required; ${CALENDAR_JURISDICTION_LABELS[input.jurisdiction].short} permits substituting charity, piety, or self-denial (c. 1253).`
  }

  const derivation: DerivationStep[] = [
    {
      status: 'PASS',
      rule: `Gregorian Easter Computus (${d.year})`,
      canon: 'Meeus/Jones/Butcher',
      detail: `Easter Sunday ${d.year} falls on ${formatCalendarDate(easter)}; ${formatCalendarDate(d)} is a ${DAY_OF_WEEK_LABELS[core.dow]}.`,
      theorem: 'easter_always_sunday_and_in_bounds_2000_2100',
      module: 'LiturgicalCalendar',
    },
    {
      status: core.res.occasionallyTransferred ? 'NOTE' : 'PASS',
      rule: 'UNLY 1969 Table of Liturgical Days & Transfer Engine',
      canon: 'UNLY nn. 59–61',
      detail: `${CELEBRATION_LABELS[core.res.celebration]} (${RANK_LABELS[core.res.rank]})${
        core.res.transferredFrom
          ? ` — transferred from ${formatCalendarDate(core.res.transferredFrom)}`
          : ''
      }.`,
      theorem: core.res.occasionallyTransferred
        ? 'occasional_transfer_never_obligates_any_jurisdiction'
        : 'transfer_engine_sound_2000_2100',
      module: 'LiturgicalCalendar',
    },
    {
      status: core.massObligatory ? 'PASS' : 'NOTE',
      rule: `Mass Obligation (${CALENDAR_JURISDICTION_LABELS[input.jurisdiction].short})`,
      canon: core.res.occasionallyTransferred ? 'DDW Prot. n. 51/25' : 'CIC c. 1246 §§1–2',
      detail: massDetail,
      theorem:
        core.res.celebration === 'immaculateConception' && core.res.occasionallyTransferred
          ? 'dec8_2024_and_2030_transfer_to_dec9_without_obligation'
          : 'aug15_2026_saturday_five_jurisdictions',
      module: 'LiturgicalCalendar',
    },
    {
      status:
        core.penObl === 'liftedBySolemnity'
          ? 'EXEMPT'
          : core.penObl === 'mandatoryFastAndMeatAbstinence' || core.penObl === 'mandatoryMeatAbstinence'
            ? 'PASS'
            : 'NOTE',
      rule: 'Penitential Fasting & Friday Abstinence',
      canon: 'CIC cc. 1250–1253',
      detail: `${penanceLabel} — ${penanceDetail}`,
      theorem:
        core.penObl === 'liftedBySolemnity'
          ? 'solemnity_friday_lifts_abstinence_unless_good_friday'
          : 'ash_wednesday_always_fast_and_abstinence',
      module: 'LiturgicalCalendar',
    },
  ]

  const leanSnippet = `import CanonLaw.LiturgicalCalendar
open CanonLaw.LiturgicalCalendar CanonLaw.ParticularLawMatrix

#eval gregorianEaster ${d.year}
#eval evaluateDateObligation .${input.jurisdiction} { year := ${d.year}, month := ${d.month}, day := ${d.day} } ${input.ascensionThursdayProvince} ${input.dbkRegionalLander}`

  return {
    validDate,
    date: d,
    dateFormatted: formatCalendarDate(d),
    dayOfWeek: core.dow,
    dayOfWeekLabel: DAY_OF_WEEK_LABELS[core.dow],
    easterDate: easter,
    easterFormatted: formatCalendarDate(easter),
    celebration: core.res.celebration,
    celebrationLabel: CELEBRATION_LABELS[core.res.celebration],
    rank: core.res.rank,
    rankLabel: RANK_LABELS[core.res.rank],
    isSolemnity: core.res.isSolemnity,
    transferredFrom: core.res.transferredFrom,
    occasionallyTransferred: core.res.occasionallyTransferred,
    holyDayFeast: core.res.holyDayFeast,
    massObligatory: core.massObligatory,
    massLabel,
    massDetail,
    penitentialDay: core.penDay,
    penanceObligation: core.penObl,
    penanceLabel,
    penanceDetail,
    conferenceComparison,
    conferencesDivergeMass,
    conferencesDivergePenance,
    derivation,
    leanSnippet,
  }
}

// ══════════════════════════════════════════════════════════════════════════════
// 2. 2023 PERMANENT VOS ESTIS LUX MUNDI (VELM) & 4-INSTRUMENT COLLISION EVALUATOR
//    Mirrors CanonLaw/VosEstisLuxMundi.lean & CanonLaw/NoveltyStressTests.lean
// ══════════════════════════════════════════════════════════════════════════════

export type VelmEditionKey = 'permanent2023' | 'adExperimentum2019'

export type VelmOffenseKindKey =
  | 'coercedSexualDelict_Art1a1'
  | 'sexualDelictWithMinorOrVulnerable_Art1a2'
  | 'pornographicImages_Art1a3'
  | 'pornographicInducement_Art1a4'
  | 'coverUpOrInterference_Art1b'

export type VictimVulnerabilityKey =
  | 'minorUnder18'
  | 'habitualTotalLackOfReason'
  | 'habitualImperfectUseOfReason'
  | 'situationalOrPhysicalVulnerableAdult'
  | 'unimpairedAdult'

export type VelmSubjectRoleKey =
  | 'cardinal'
  | 'patriarchOrMajorArchbishop'
  | 'metropolitanArchbishop'
  | 'diocesanOrEparchialBishop'
  | 'papalLegate'
  | 'pastoralHeadParticularChurchOrOrdinariate'
  | 'prelatePersonalPrelature'
  | 'leaderPublicClericalAssocIncardination'
  | 'supremeModeratorConsecrated'
  | 'layModeratorInternationalAssoc'
  | 'ordinaryClericOrReligious'

export type ReporterRoleKey =
  | 'cleric'
  | 'consecratedOrSALMember'
  | 'layOfficeHolder'
  | 'layFaithful'
  | 'victimOrRepresentative'

export type KnowledgeSourceKey =
  | 'sacramentalConfessionSeal'
  | 'nonSacramentalInternalForumMinistry'
  | 'externalForum'

export type ReportingDutyStatusKey =
  | 'strictlyBarredByInternalForumOrSeal'
  | 'mandatoryReportRequired'
  | 'permissiveReportAllowed'
  | 'noReportingTrigger'

export type VelmInvestigatorKey =
  | 'metropolitanOfProvince'
  | 'seniorSuffraganByPromotion'
  | 'patriarchOrMajorArchbishop'
  | 'easternMetropolitanSuiIuris'
  | 'dicasteryAppointedPerson'
  | 'holySeeDirectDicastery'
  | 'secretariatOfStateDirect'
  | 'localOrdinaryTitleI'

export type VelmDicasteryKey =
  | 'ddf'
  | 'easternChurches'
  | 'bishops'
  | 'evangelization'
  | 'clergy'
  | 'consecratedLife'
  | 'laityFamilyLife'
  | 'secretariatOfState'

export interface VelmSimInput {
  edition: VelmEditionKey
  offense: VelmOffenseKindKey
  vulnerability: VictimVulnerabilityKey
  subjectRole: VelmSubjectRoleKey
  reporterRole: ReporterRoleKey
  knowledgeSource: KnowledgeSourceKey
  hasWellFoundedMotive: boolean
  stateLawRequiresReporting: boolean
  isEasternChurch: boolean
  isPatriarchalOrMajorArchiepiscopal: boolean
  insideOwnChurchTerritory: boolean
  metropolitanSeeVacant: boolean
  immediatelySubjectToHolySee: boolean
  inRomeOrSuburbicarianDiocese: boolean
  inMissionTerritory: boolean
  isDDFReservedDelict: boolean
  metropolitanHasConflictOfInterest: boolean
  elapsedDays: number
  instructedLimitDays: number
  extensionGrantedByDicastery: boolean
  victimAgeAtDelict: number
  victimAgeAtReport: number
}

export interface VelmSimResult {
  articleCount: number
  isTitleII: boolean
  isClerical: boolean
  canDismissFromClericalState: boolean
  requiresPapalMandateForDDF: boolean
  reportingDuty: ReportingDutyStatusKey
  reportingLabel: string
  reportingDetail: string
  investigator: VelmInvestigatorKey
  investigatorLabel: string
  dicastery: VelmDicasteryKey
  dicasteryLabel: string
  timely: boolean
  timelineLabel: string
  timelineDetail: string
  // 4-Instrument coverage (both sexual-act and CSAM aware!)
  coveredVelm2023: boolean
  coveredSST2021: boolean
  coveredCIC2021: boolean
  coveredCCEO2023: boolean
  coverageFragmented: boolean
  csamInversionActive: boolean
  coverageSummary: string
  // Prescription gap for non-cleric Art. 6 f) lay moderators vs. clerics
  layModeratorPrescribed: boolean
  clericSSTActiveAtReportAge: boolean
  preMajorityTrapTriggered: boolean
  prescriptionTone: 'pass' | 'warn' | 'fail'
  prescriptionLabel: string
  prescriptionDetail: string
  derivation: DerivationStep[]
  leanSnippet: string
}

export const VELM_INVESTIGATOR_LABELS: Record<VelmInvestigatorKey, string> = {
  metropolitanOfProvince: 'Metropolitan Archbishop of the Province (Art. 8 §1)',
  seniorSuffraganByPromotion: 'Senior Suffragan Bishop by Promotion (Art. 8 §2 Recusal)',
  patriarchOrMajorArchbishop: 'Patriarch / Major Archbishop (Art. 9 §§1–2)',
  easternMetropolitanSuiIuris: 'Eastern Metropolitan of Church sui iuris (Art. 9 §1)',
  dicasteryAppointedPerson: 'Dicastery-Appointed Investigator (Art. 12 §1 / Art. 13 §6)',
  holySeeDirectDicastery: 'Competent Dicastery Directly (Art. 8 §2 / Art. 9 §§4–5 / 2023 Art. 10)',
  secretariatOfStateDirect: 'Secretariat of State Directly (Art. 8 §3)',
  localOrdinaryTitleI: 'Local Ordinary / Major Superior (Title I Art. 3 §1)',
}

export const VELM_DICASTERY_LABELS: Record<VelmDicasteryKey, string> = {
  ddf: 'Dicastery for the Doctrine of the Faith (DDF)',
  easternChurches: 'Dicastery for the Eastern Churches',
  bishops: 'Dicastery for Bishops',
  evangelization: 'Dicastery for Evangelization',
  clergy: 'Dicastery for the Clergy',
  consecratedLife: 'Dicastery for Institutes of Consecrated Life & SAL',
  laityFamilyLife: 'Dicastery for the Laity, the Family and Life (2023 Art. 7 §1)',
  secretariatOfState: 'Secretariat of State (Art. 8 §3)',
}

export function isTitleIISubjectJS(ed: VelmEditionKey, role: VelmSubjectRoleKey): boolean {
  if (role === 'ordinaryClericOrReligious') return false
  if (role === 'leaderPublicClericalAssocIncardination' || role === 'layModeratorInternationalAssoc') {
    return ed === 'permanent2023'
  }
  return true
}

export function isClericalRoleJS(role: VelmSubjectRoleKey): boolean {
  return role !== 'layModeratorInternationalAssoc' && role !== 'supremeModeratorConsecrated'
}

export function evaluateVelmReportingDutyJS(
  reporter: ReporterRoleKey,
  source: KnowledgeSourceKey,
  hasWellFoundedMotive: boolean
): ReportingDutyStatusKey {
  if (source === 'sacramentalConfessionSeal') return 'strictlyBarredByInternalForumOrSeal'
  if (source === 'nonSacramentalInternalForumMinistry') {
    if (reporter === 'cleric') return 'strictlyBarredByInternalForumOrSeal'
    if (!hasWellFoundedMotive) return 'noReportingTrigger'
    return reporter === 'consecratedOrSALMember'
      ? 'mandatoryReportRequired'
      : 'permissiveReportAllowed'
  }
  if (!hasWellFoundedMotive) return 'noReportingTrigger'
  if (reporter === 'cleric' || reporter === 'consecratedOrSALMember') {
    return 'mandatoryReportRequired'
  }
  return 'permissiveReportAllowed'
}

export function routeVelmInvestigatorJS(input: VelmSimInput): VelmInvestigatorKey {
  switch (input.subjectRole) {
    case 'ordinaryClericOrReligious':
      return 'localOrdinaryTitleI'
    case 'papalLegate':
      return 'secretariatOfStateDirect'
    case 'patriarchOrMajorArchbishop':
      return 'holySeeDirectDicastery'
    case 'supremeModeratorConsecrated':
      if (input.inRomeOrSuburbicarianDiocese) return 'holySeeDirectDicastery'
      if (input.metropolitanHasConflictOfInterest) return 'dicasteryAppointedPerson'
      if (input.metropolitanSeeVacant) return 'seniorSuffraganByPromotion'
      return 'metropolitanOfProvince'
    default:
      if (input.isEasternChurch) {
        if (!input.insideOwnChurchTerritory) return 'holySeeDirectDicastery'
        if (input.isPatriarchalOrMajorArchiepiscopal) return 'patriarchOrMajorArchbishop'
        if (input.subjectRole === 'metropolitanArchbishop') return 'holySeeDirectDicastery'
        return 'easternMetropolitanSuiIuris'
      }
      if (input.immediatelySubjectToHolySee) return 'holySeeDirectDicastery'
      if (input.metropolitanHasConflictOfInterest) return 'dicasteryAppointedPerson'
      if (input.subjectRole === 'metropolitanArchbishop' || input.metropolitanSeeVacant) {
        return 'seniorSuffraganByPromotion'
      }
      return 'metropolitanOfProvince'
  }
}

export function routeVelmDicasteryJS(input: VelmSimInput): VelmDicasteryKey {
  if (input.subjectRole === 'papalLegate') return 'secretariatOfState'
  if (input.isDDFReservedDelict) return 'ddf'
  if (input.isEasternChurch) return 'easternChurches'
  switch (input.subjectRole) {
    case 'layModeratorInternationalAssoc':
      return 'laityFamilyLife'
    case 'supremeModeratorConsecrated':
      return 'consecratedLife'
    case 'prelatePersonalPrelature':
    case 'leaderPublicClericalAssocIncardination':
      return 'clergy'
    default:
      return input.inMissionTerritory ? 'evangelization' : 'bishops'
  }
}

export function investigationTimelyJS(
  ed: VelmEditionKey,
  elapsedDays: number,
  instructedLimitDays: number,
  extensionGrantedByDicastery: boolean
): boolean {
  if (extensionGrantedByDicastery) return true
  return ed === 'adExperimentum2019'
    ? elapsedDays <= 90
    : elapsedDays <= instructedLimitDays
}

export function evaluateVelmSim(input: VelmSimInput): VelmSimResult {
  const articleCount = input.edition === 'permanent2023' ? 20 : 19
  const isTitleII = isTitleIISubjectJS(input.edition, input.subjectRole)
  const isClerical = isClericalRoleJS(input.subjectRole)
  const canDismissFromClericalState = isClerical
  const requiresPapalMandateForDDF =
    input.subjectRole === 'cardinal' ||
    input.subjectRole === 'patriarchOrMajorArchbishop' ||
    input.subjectRole === 'metropolitanArchbishop' ||
    input.subjectRole === 'diocesanOrEparchialBishop' ||
    input.subjectRole === 'papalLegate'

  const reportingDuty = evaluateVelmReportingDutyJS(
    input.reporterRole,
    input.knowledgeSource,
    input.hasWellFoundedMotive
  )
  let reportingLabel = ''
  let reportingDetail = ''
  if (reportingDuty === 'strictlyBarredByInternalForumOrSeal') {
    reportingLabel = 'Strictly Barred (Seal / Internal Forum)'
    reportingDetail =
      input.knowledgeSource === 'sacramentalConfessionSeal'
        ? 'Absolute inviolability of the sacramental seal (CIC c. 983 §1, CCEO c. 733 §1, 2023 VELM Art. 3 §1) — NEVER overridden by civil reporting statutes (Art. 20).'
        : '2023 VELM Art. 3 §1 expressly carves out information learned by a cleric during exercise of ministry in the non-sacramental internal forum.'
  } else if (reportingDuty === 'mandatoryReportRequired') {
    reportingLabel = 'Mandatory Prompt Report (Art. 3 §1)'
    reportingDetail =
      'Clerics and ICV/SAL members must report promptly without breaching office confidentiality (Art. 4 §1); retaliation may itself constitute Art. 1 §1 b) cover-up (Art. 4 §2).'
  } else if (reportingDuty === 'permissiveReportAllowed') {
    reportingLabel = 'Permitted & Protected (Art. 3 §2 / Art. 4)'
    reportingDetail =
      'Canonically permitted and encouraged; no silence obligation may be imposed on complainants or witnesses (Art. 4 §3).'
  } else {
    reportingLabel = 'No Trigger (No Well-Founded Motive)'
    reportingDetail = 'Art. 3 §1 requires well-founded motives to believe an Art. 1 act occurred.'
  }

  const investigator = routeVelmInvestigatorJS(input)
  const investigatorLabel = VELM_INVESTIGATOR_LABELS[investigator]
  const dicastery = routeVelmDicasteryJS(input)
  const dicasteryLabel = VELM_DICASTERY_LABELS[dicastery]

  const timely = investigationTimelyJS(
    input.edition,
    input.elapsedDays,
    input.instructedLimitDays,
    input.extensionGrantedByDicastery
  )
  const timelineLabel = timely ? 'Within Statutory Timeline' : 'Deadline Exceeded'
  const timelineDetail =
    input.edition === 'permanent2023'
      ? `2023 Art. 11 §2: 30-day Dicastery instruction deadline; Art. 15 §1–2 ties investigation duration to Dicastery instructions (${input.instructedLimitDays}d${input.extensionGrantedByDicastery ? ', extension granted' : ''}), replacing 2019's rigid 90-day cap.`
      : `2019 ad experimentum Art. 14 §1 enforced a rigid 90-day statutory cap (elapsed: ${input.elapsedDays}d${input.extensionGrantedByDicastery ? ', extension granted' : ''}).`

  // 4-Instrument Coverage (exact VosEstisLuxMundi.lean + NoveltyStressTests.lean CSAM inversion!)
  const isCSAM = input.offense === 'pornographicImages_Art1a3'
  const v = input.vulnerability
  let coveredVelm2023 = false
  let coveredSST2021 = false
  let coveredCIC2021 = false
  let coveredCCEO2023 = false

  if (isCSAM) {
    // 2023 VELM Art. 1 §1 a) iii & 2021 CIC c. 1398 §1 n. 3°: minors + habitual imperfect/total lack
    // 2023 CCEO c. 1453 §5 n. 3°: minors + habitual total lack of reason
    // 2021 SST Art. 6 §1 n. 2°: minors < 18 ONLY (cleric only) — NON-LINEAR INVERSION!
    coveredVelm2023 =
      v === 'minorUnder18' ||
      v === 'habitualTotalLackOfReason' ||
      v === 'habitualImperfectUseOfReason'
    coveredSST2021 = isClerical && v === 'minorUnder18'
    coveredCIC2021 =
      v === 'minorUnder18' ||
      v === 'habitualTotalLackOfReason' ||
      v === 'habitualImperfectUseOfReason'
    coveredCCEO2023 = v === 'minorUnder18' || v === 'habitualTotalLackOfReason'
  } else {
    // Mirrors VosEstisLuxMundi.lean Section 4 (coveredByVelm2023Abuse, coveredBySST2021Art6,
    // coveredByCIC2021c1398s1n3, coveredByCCEO2023c1453s5n3)
    coveredVelm2023 = v !== 'unimpairedAdult'
    coveredSST2021 =
      isClerical &&
      (v === 'minorUnder18' ||
        v === 'habitualTotalLackOfReason' ||
        v === 'habitualImperfectUseOfReason')
    coveredCIC2021 =
      v === 'minorUnder18' ||
      v === 'habitualTotalLackOfReason' ||
      v === 'habitualImperfectUseOfReason'
    coveredCCEO2023 = v === 'minorUnder18' || v === 'habitualTotalLackOfReason'
  }

  const covFlags = [coveredVelm2023, coveredSST2021, coveredCIC2021, coveredCCEO2023]
  const coverageFragmented = covFlags.some(Boolean) && covFlags.some((x) => !x)
  const csamInversionActive =
    isCSAM && isClerical && (v === 'habitualTotalLackOfReason' || v === 'habitualImperfectUseOfReason')

  const coverageSummary = `VELM 2023: ${coveredVelm2023 ? 'Yes' : 'No'} · SST 2021 (DDF): ${
    coveredSST2021 ? 'Yes' : 'No'
  } · CIC c. 1398: ${coveredCIC2021 ? 'Yes' : 'No'} · CCEO c. 1453: ${
    coveredCCEO2023 ? 'Yes' : 'No'
  }`

  const layModeratorPrescribed = input.victimAgeAtReport >= input.victimAgeAtDelict + 7
  const preMajorityTrapTriggered =
    !isClerical &&
    v === 'minorUnder18' &&
    input.victimAgeAtDelict <= 10 &&
    layModeratorPrescribed &&
    input.victimAgeAtReport < 18

  let clericSSTActiveAtReportAge = false
  let prescriptionTone: 'pass' | 'warn' | 'fail' = 'warn'
  let prescriptionLabel = ''
  let prescriptionDetail = ''

  if (coveredSST2021 && v === 'minorUnder18') {
    clericSSTActiveAtReportAge = input.victimAgeAtReport < 38
    prescriptionTone = clericSSTActiveAtReportAge ? 'pass' : 'fail'
    prescriptionLabel = clericSSTActiveAtReportAge
      ? 'Clerical SST Window Active (to Age 38)'
      : 'Clerical SST Window Prescribed (≥ Age 38)'
    prescriptionDetail =
      '2021 SST Art. 8 §2 grants clerics a 20-year DDF prescription window commencing at victim age 18 (expires at age 38; DDF may derogate under Art. 8 §3).'
  } else if (coveredSST2021 && v !== 'minorUnder18') {
    const sstAdultExpiryAge = input.victimAgeAtDelict + 20
    clericSSTActiveAtReportAge = input.victimAgeAtReport < sstAdultExpiryAge
    prescriptionTone = clericSSTActiveAtReportAge ? 'pass' : 'fail'
    prescriptionLabel = clericSSTActiveAtReportAge
      ? `Clerical SST 20-Year Clock Active (to Age ${sstAdultExpiryAge})`
      : `Clerical SST 20-Year Clock Prescribed (≥ Age ${sstAdultExpiryAge})`
    prescriptionDetail = `2021 SST Art. 8 §2 applies a 20-year DDF prescription window from the delict date for adult victims with habitual imperfect/total lack of reason (expires at victim age ${sstAdultExpiryAge}; DDF may derogate under Art. 8 §3).`
  } else if (isClerical && !coveredSST2021) {
    clericSSTActiveAtReportAge = false
    if (coveredCIC2021) {
      const localExpiryAge = input.victimAgeAtDelict + 20
      const localActive = input.victimAgeAtReport < localExpiryAge
      prescriptionTone = localActive ? 'warn' : 'fail'
      prescriptionLabel = localActive
        ? `Not DDF-Reserved (Local c. 1362 20-Yr Clock Active to Age ${localExpiryAge})`
        : `Not DDF-Reserved (Local c. 1362 20-Yr Clock Prescribed ≥ Age ${localExpiryAge})`
      prescriptionDetail = `Excluded from DDF reservation under 2021 SST Art. 6 §1 n. 2° (minors < 18 only); handled by local Ordinary under 2021 CIC c. 1398 §1 n. 3° with a 20-year delict-date clock under CIC c. 1362 §1 n. 2° (expires at victim age ${localExpiryAge}).`
    } else {
      prescriptionTone = 'warn'
      prescriptionLabel = 'Not DDF-Reserved (Ordinary Book VI / VELM Administrative Scope)'
      prescriptionDetail =
        'Not reserved to DDF under 2021 SST Art. 6 and outside literal CIC c. 1398 §1 / CCEO c. 1453 §5 mental-capacity prongs; handled via 2023 VELM Title II administrative investigation or ordinary Book VI norms (general 3-year or 7-year prescription under CIC c. 1362 §1 as applicable).'
    }
  } else {
    clericSSTActiveAtReportAge = input.victimAgeAtReport < 38
    prescriptionTone = preMajorityTrapTriggered ? 'fail' : 'warn'
    prescriptionLabel = preMajorityTrapTriggered
      ? 'Prescribed Before Victim Adulthood (< 18)'
      : layModeratorPrescribed
        ? '7-Year Delict Clock Prescribed'
        : '7-Year Delict Clock Active'
    prescriptionDetail = `Non-cleric (e.g., 2023 Art. 6 f) lay moderator) falls outside SST Art. 6/8 and cannot receive clerical dismissal; CIC c. 1398 §2 / CCEO c. 1453 §7 impose a 7-year delict-date clock (expires at victim age ${
      input.victimAgeAtDelict + 7
    }).`
  }

  const derivation: DerivationStep[] = [
    {
      status: isTitleII ? 'PASS' : 'NOTE',
      rule: `2023 Permanent VELM Scope (${articleCount} Articles)`,
      canon: input.edition === 'permanent2023' ? '2023 VELM Arts. 6, 10' : '2019 VELM Art. 6',
      detail: `${isTitleII ? 'Subject to Title II accountability' : 'Handled under Title I ordinary procedures'}; ${
        requiresPapalMandateForDDF
          ? 'DDF judicial competence requires prior papal mandate (SST Art. 1 §2).'
          : 'Not a prelate requiring prior papal mandate under SST Art. 1 §2.'
      }`,
      theorem: 'velm_2023_art6_expands_to_lay_moderators_and_clerical_associations',
      module: 'VosEstisLuxMundi',
    },
    {
      status:
        reportingDuty === 'strictlyBarredByInternalForumOrSeal'
          ? 'SHIELDED'
          : reportingDuty === 'mandatoryReportRequired'
            ? 'PASS'
            : 'NOTE',
      rule: 'Mandatory Reporting & Sacramental Seal Boundary',
      canon: '2023 VELM Arts. 3–4, 20; c. 983 §1',
      detail: `${reportingLabel} — ${reportingDetail}`,
      theorem:
        input.knowledgeSource === 'sacramentalConfessionSeal'
          ? 'velm_art4_never_overrides_sacramental_seal'
          : 'velm_art3_mandatory_vs_permissive_reporting',
      module: 'VosEstisLuxMundi',
    },
    {
      status: 'PASS',
      rule: 'Title II Investigator Recusal & Dicastery Routing',
      canon: '2023 VELM Arts. 7–13',
      detail: `Investigator: ${investigatorLabel}. Competent Dicastery: ${dicasteryLabel}.`,
      theorem:
        investigator === 'seniorSuffraganByPromotion'
          ? 'velm_art8_metropolitan_accused_routes_to_senior_suffragan'
          : input.isEasternChurch
            ? 'velm_art9_eastern_patriarchal_and_diaspora_routing'
            : 'velm_2023_lay_moderator_and_conflict_recusal',
      module: 'VosEstisLuxMundi',
    },
    {
      status: preMajorityTrapTriggered ? 'FAIL' : coverageFragmented ? 'NOTE' : 'PASS',
      rule: '4-Instrument Vulnerability Coverage & Prescription Bridge',
      canon: 'VELM × SST × CIC c. 1398 × CCEO c. 1453',
      detail: `${coverageSummary}${
        csamInversionActive
          ? ' — CSAM non-linear inversion active: 2021 SST Art. 6 §1 n. 2° restricts DDF CSAM strictly to minors < 18.'
          : ''
      }`,
      theorem: csamInversionActive
        ? 'st1_sst_and_cceo_inclusion_inverts_across_offenses'
        : preMajorityTrapTriggered
          ? 'lay_moderator_minor_abuse_expires_before_adulthood_while_cleric_active'
          : 'three_way_vulnerable_adult_coverage_divergence',
      module: csamInversionActive ? 'NoveltyStressTests' : 'VosEstisLuxMundi',
    },
  ]

  const stressVictimMap: Record<VictimVulnerabilityKey, string> = {
    minorUnder18: 'minorUnder18',
    habitualTotalLackOfReason: 'habitualTotalLackOfReason',
    habitualImperfectUseOfReason: 'habitualImperfectReason',
    situationalOrPhysicalVulnerableAdult: 'vulnerableAdultSituationalOrPhysical',
    unimpairedAdult: 'unimpairedAdult',
  }
  const stressPerp =
    input.subjectRole === 'layModeratorInternationalAssoc'
      ? 'layModeratorInternationalAssoc'
      : input.subjectRole === 'supremeModeratorConsecrated'
        ? 'consecratedReligiousNonCleric'
        : 'cleric'
  const yearsElapsed = Math.max(0, input.victimAgeAtReport - input.victimAgeAtDelict)

  const leanSnippet = isCSAM
    ? `import CanonLaw.VosEstisLuxMundi
import CanonLaw.NoveltyStressTests
open CanonLaw.VosEstisLuxMundi

def ctx : VelmRoutingContext :=
  { subjectRole := .${input.subjectRole}
  , isEasternChurch := ${input.isEasternChurch}
  , isPatriarchalOrMajorArchiepiscopal := ${input.isPatriarchalOrMajorArchiepiscopal}
  , insideOwnChurchTerritory := ${input.insideOwnChurchTerritory}
  , metropolitanSeeVacant := ${input.metropolitanSeeVacant}
  , immediatelySubjectToHolySee := ${input.immediatelySubjectToHolySee}
  , inRomeOrSuburbicarianDiocese := ${input.inRomeOrSuburbicarianDiocese}
  , inMissionTerritory := ${input.inMissionTerritory}
  , isDDFReservedDelict := ${input.isDDFReservedDelict}
  , metropolitanHasConflictOfInterest := ${input.metropolitanHasConflictOfInterest} }

def fc : CanonLaw.NoveltyStressTests.FourInstrumentCase :=
  { offense := .csam
  , victim := .${stressVictimMap[input.vulnerability]}
  , perpetrator := .${stressPerp}
  , victimAgeAtDelict := ${input.victimAgeAtDelict}
  , yearsElapsed := ${yearsElapsed}
  , equalProtectionClauseApplied := false
  , forceOrAbuseOfAuthority := false
  , duranteMunere := true
  , evadesInvestigation := false
  , learnedInSacramentalSeal := false }

#eval (isTitleIISubject .${input.edition} .${input.subjectRole},
       evaluateVelmReportingDuty .${input.reporterRole} .${input.knowledgeSource} ${input.hasWellFoundedMotive} ${input.stateLawRequiresReporting},
       routeVelmInvestigator ctx,
       routeVelmDicastery ctx,
       investigationTimely .${input.edition} ${input.elapsedDays} ${input.instructedLimitDays} ${input.extensionGrantedByDicastery},
       CanonLaw.NoveltyStressTests.velm2023Covered fc,
       CanonLaw.NoveltyStressTests.sst2021Reserved fc,
       CanonLaw.NoveltyStressTests.cic2021C1398Covered fc,
       CanonLaw.NoveltyStressTests.cceo2023C1453Covered fc)`
    : `import CanonLaw.VosEstisLuxMundi
open CanonLaw.VosEstisLuxMundi

def ctx : VelmRoutingContext :=
  { subjectRole := .${input.subjectRole}
  , isEasternChurch := ${input.isEasternChurch}
  , isPatriarchalOrMajorArchiepiscopal := ${input.isPatriarchalOrMajorArchiepiscopal}
  , insideOwnChurchTerritory := ${input.insideOwnChurchTerritory}
  , metropolitanSeeVacant := ${input.metropolitanSeeVacant}
  , immediatelySubjectToHolySee := ${input.immediatelySubjectToHolySee}
  , inRomeOrSuburbicarianDiocese := ${input.inRomeOrSuburbicarianDiocese}
  , inMissionTerritory := ${input.inMissionTerritory}
  , isDDFReservedDelict := ${input.isDDFReservedDelict}
  , metropolitanHasConflictOfInterest := ${input.metropolitanHasConflictOfInterest} }

#eval (isTitleIISubject .${input.edition} .${input.subjectRole},
       evaluateVelmReportingDuty .${input.reporterRole} .${input.knowledgeSource} ${input.hasWellFoundedMotive} ${input.stateLawRequiresReporting},
       routeVelmInvestigator ctx,
       routeVelmDicastery ctx,
       investigationTimely .${input.edition} ${input.elapsedDays} ${input.instructedLimitDays} ${input.extensionGrantedByDicastery},
       coveredByVelm2023Abuse .${input.vulnerability},
       coveredBySST2021Art6 (isClericalRole .${input.subjectRole}) .${input.vulnerability},
       coveredByCIC2021c1398s1n3 .${input.vulnerability},
       coveredByCCEO2023c1453s5n3 .${input.vulnerability})`

  return {
    articleCount,
    isTitleII,
    isClerical,
    canDismissFromClericalState,
    requiresPapalMandateForDDF,
    reportingDuty,
    reportingLabel,
    reportingDetail,
    investigator,
    investigatorLabel,
    dicastery,
    dicasteryLabel,
    timely,
    timelineLabel,
    timelineDetail,
    coveredVelm2023,
    coveredSST2021,
    coveredCIC2021,
    coveredCCEO2023,
    coverageFragmented,
    csamInversionActive,
    coverageSummary,
    layModeratorPrescribed,
    clericSSTActiveAtReportAge,
    preMajorityTrapTriggered,
    prescriptionTone,
    prescriptionLabel,
    prescriptionDetail,
    derivation,
    leanSnippet,
  }
}
