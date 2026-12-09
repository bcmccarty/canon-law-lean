/**
 * Faithful TypeScript mirrors + live Lean 4 #eval snippet generators + step-by-step
 * derivation traces for:
 * - CanonLaw.SpecialLawsAndParticular (2021 SST, 2022 Praedicate Evangelium, Universal vs. USCCB Particular Law)
 * - CanonLaw.TemporalStateMachine (Multi-step Labeled Transition System, unbounded trace invariants & lifecycle traces)
 */
import type { ClericalState, DerivationStep } from './canonicalLogic'
import { clericalRank, isCleric } from './canonicalLogic'

// ══════════════════════════════════════════════════════════════════════════════
// 1. PARTICULAR LAW (UNIVERSAL vs. USCCB), 2021 SST & 2022 PRAEDICATE EVANGELIUM
//    Mirrors CanonLaw/SpecialLawsAndParticular.lean
// ══════════════════════════════════════════════════════════════════════════════

export type ParticularLawProfileKey =
  | 'universalBaseline'
  | 'usccbSundayAscension'
  | 'usccbThursdayAscension'
  | 'cccbCanada'
  | 'cbcewEnglandWales'
  | 'dbkGermany'
  | 'dbkGermanyRegional'

export type HolyDayFeastKey =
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

export type DayOfWeekKey = 'sun' | 'mon' | 'tue' | 'wed' | 'thu' | 'fri' | 'sat'

export type PenitentialDayKey =
  | 'nonLentenFriday'
  | 'lentenFriday'
  | 'ashWednesday'
  | 'goodFriday'

export type PenanceObligationKey =
  | 'liftedBySolemnity'
  | 'meatAbstinenceOrSubstitutePenance'
  | 'mandatoryMeatAbstinence'
  | 'mandatoryFastAndMeatAbstinence'

export type AlienationProfileKey =
  | 'usccbStandardDiocese'
  | 'usccbLargeDiocese'
  | 'usccbSubordinatePJP'

export type AlienationTierKey =
  | 'belowMinimumLocalAdmin'
  | 'diocesanBishopWithCouncils'
  | 'holySeePermissionRequired'

export type GraviorDelictKey =
  | 'apostasyHeresyOrSchism'
  | 'sacrilegiousDesecrationOfSpecies'
  | 'simulatedCelebrationOfEucharist'
  | 'prohibitedConcelebrationWithNonCatholics'
  | 'sacrilegiousConsecrationOfSpecies'
  | 'absolutionOfAccomplice'
  | 'attemptedAbsolutionOrProhibitedConfession'
  | 'solicitationInConfession'
  | 'directViolationOfSacramentalSeal'
  | 'indirectViolationOfSacramentalSeal'
  | 'technicalRecordingOrDivulgingOfConfession'
  | 'attemptedOrdinationOfWoman'
  | 'sixthCmdOffenseWithMinorOrVulnerable'
  | 'clericalCSAMOfMinorsUnder18'

export type AccusedRankKey =
  | 'layOrSimpleCleric'
  | 'bishopOrApostolicLegate'
  | 'patriarchOrCardinal'

export type CurialMatterKey =
  | 'gravioraDelictaOrDoctrine'
  | 'liturgyAndSacramentalDiscipline'
  | 'diocesanBishopAppointmentOrDiocese'
  | 'secularClergyOrSeminaries'
  | 'consecratedLifeOrReligiousDismissal'
  | 'authenticStatutoryInterpretation'
  | 'internalForumReservedCensureOrIndulgence'
  | 'administrativeRecourseLegality'
  | 'marriageNullityAppealOrSuperRato'

export interface ParticularLawSimInput {
  profile: ParticularLawProfileKey
  feast: HolyDayFeastKey
  dayOfWeek: DayOfWeekKey
  occasionallyTransferred: boolean
  penitentialDay: PenitentialDayKey
  isSolemnity: boolean
  alienationProfile: AlienationProfileKey
  priorYearIncomeUSD: number
  assetValueUSD: number
  isExVotoOrPrecious: boolean
  sstDelict: GraviorDelictKey
  offenseEndYear: number
  hasMinorVictimBirthYear: boolean
  minorVictimBirthYear: number
  currentYear: number
  ddfDerogatedPrescription: boolean
  accusedRank: AccusedRankKey
  hasPapalMandateForJudge: boolean
  curialMatter: CurialMatterKey
  // 5-Jurisdiction Marriage Minimum Age (c. 1083 §§1–2)
  marriageMaleAge: number
  marriageFemaleAge: number
  marriageHasOrdinaryDispensation: boolean
  // 2012 DBK Kirchenaustritt General Decree × 2009 Omnium in Mentem
  declaredCivilKirchenaustritt: boolean
  internalApostasyHeresySchismIntent: boolean
  kirchenaustrittDangerOfDeath: boolean
  kirchenaustrittRepentanceBeforeDeath: boolean
}

export interface ParticularLawSimResult {
  holyDayObligatory: boolean
  universalHolyDayObligatory: boolean
  holyDayLabel: string
  holyDayDetail?: string
  holyDayCanon: string
  penanceObligation: PenanceObligationKey
  penanceLabel: string
  penanceDetail?: string
  marriageAgeValid: boolean
  marriageAgeLicit: boolean
  marriageAgeLabel: string
  marriageAgeDetail: string
  kirchenaustrittDecreeActive: boolean
  kirchenaustrittOrdinarySacraments: boolean
  kirchenaustrittBoundC1117: boolean
  kirchenaustrittAutoExcomm: boolean
  kirchenaustrittFuneral: boolean
  kirchenaustrittLabel: string
  kirchenaustrittDetail: string
  alienationTier: AlienationTierKey
  alienationLabel: string
  alienationDetail: string
  minSumUSD: number
  maxSumUSD: number
  sstStatus: 'activeWithinWindow' | 'activeByDDFDerogation' | 'prescribed'
  sstLabel: string
  sstDetail: string
  sstCanon: string
  sstFirstInstance: 'Local Ordinary (appeal to DDF)' | 'DDF reserved'
  ddfJudgePermitted: boolean
  curialDicasteryLabel: string
  curialDicasteryDetail: string
  curialArticle: string
  derivation: DerivationStep[]
  leanSnippet: string
}

export const HOLY_DAY_OPTIONS: { key: HolyDayFeastKey; label: string; dateHint: string }[] = [
  { key: 'maryMotherOfGod', label: 'Mary, Mother of God', dateHint: 'Jan 1' },
  { key: 'epiphany', label: 'Epiphany of the Lord', dateHint: 'Jan 6' },
  { key: 'saintJoseph', label: 'St. Joseph', dateHint: 'Mar 19' },
  { key: 'easterMonday', label: 'Easter Monday (Ostermontag)', dateHint: 'DBK Nr. 15' },
  { key: 'ascension', label: 'Ascension of the Lord', dateHint: '40th day of Easter' },
  { key: 'whitMonday', label: 'Whit Monday (Pfingstmontag)', dateHint: 'DBK Nr. 15' },
  { key: 'corpusChristi', label: 'Corpus Christi', dateHint: 'Body & Blood of Christ' },
  { key: 'saintsPeterAndPaul', label: 'Ss. Peter and Paul', dateHint: 'Jun 29' },
  { key: 'assumption', label: 'Assumption of the BVM', dateHint: 'Aug 15' },
  { key: 'allSaints', label: 'All Saints', dateHint: 'Nov 1' },
  { key: 'immaculateConception', label: 'Immaculate Conception', dateHint: 'Dec 8' },
  { key: 'nativity', label: 'Nativity of the Lord', dateHint: 'Dec 25' },
  { key: 'saintStephenDec26', label: 'St. Stephen (2. Weihnachtstag)', dateHint: 'Dec 26 · DBK Nr. 15' },
]

export const DAY_OF_WEEK_OPTIONS: { key: DayOfWeekKey; label: string }[] = [
  { key: 'sun', label: 'Sunday' },
  { key: 'mon', label: 'Monday' },
  { key: 'tue', label: 'Tuesday' },
  { key: 'wed', label: 'Wednesday' },
  { key: 'thu', label: 'Thursday' },
  { key: 'fri', label: 'Friday' },
  { key: 'sat', label: 'Saturday' },
]

export const SST_DELICT_META: Record<
  GraviorDelictKey,
  { label: string; article: number; categoryLabel: string; localFirstInstance: boolean }
> = {
  apostasyHeresyOrSchism: {
    label: 'Apostasy, heresy, or schism',
    article: 2,
    categoryLabel: 'Art. 2 (Faith)',
    localFirstInstance: true,
  },
  sacrilegiousDesecrationOfSpecies: {
    label: 'Desecration / sacrilegious retention of Sacred Species',
    article: 3,
    categoryLabel: 'Art. 3 (Eucharist)',
    localFirstInstance: false,
  },
  simulatedCelebrationOfEucharist: {
    label: 'Simulated Eucharistic celebration by non-priest',
    article: 3,
    categoryLabel: 'Art. 3 (Eucharist)',
    localFirstInstance: false,
  },
  prohibitedConcelebrationWithNonCatholics: {
    label: 'Prohibited concelebration with non-Catholic ministers',
    article: 3,
    categoryLabel: 'Art. 3 (Eucharist)',
    localFirstInstance: false,
  },
  sacrilegiousConsecrationOfSpecies: {
    label: 'Consecration of one/both species for sacrilegious purpose',
    article: 3,
    categoryLabel: 'Art. 3 (Eucharist)',
    localFirstInstance: false,
  },
  absolutionOfAccomplice: {
    label: 'Absolution of an accomplice in a 6th-commandment sin',
    article: 4,
    categoryLabel: 'Art. 4 (Penance)',
    localFirstInstance: false,
  },
  attemptedAbsolutionOrProhibitedConfession: {
    label: 'Attempted sacramental absolution / prohibited hearing',
    article: 4,
    categoryLabel: 'Art. 4 (Penance)',
    localFirstInstance: false,
  },
  solicitationInConfession: {
    label: 'Solicitation to sin against 6th commandment in confession',
    article: 4,
    categoryLabel: 'Art. 4 (Penance)',
    localFirstInstance: false,
  },
  directViolationOfSacramentalSeal: {
    label: 'Direct violation of the sacramental seal',
    article: 4,
    categoryLabel: 'Art. 4 (Penance)',
    localFirstInstance: false,
  },
  indirectViolationOfSacramentalSeal: {
    label: 'Indirect violation of the sacramental seal',
    article: 4,
    categoryLabel: 'Art. 4 (Penance)',
    localFirstInstance: false,
  },
  technicalRecordingOrDivulgingOfConfession: {
    label: 'Technical recording or malicious divulging of confession',
    article: 4,
    categoryLabel: 'Art. 4 (Penance)',
    localFirstInstance: false,
  },
  attemptedOrdinationOfWoman: {
    label: 'Attempted sacred ordination of a woman',
    article: 5,
    categoryLabel: 'Art. 5 (Holy Orders)',
    localFirstInstance: false,
  },
  sixthCmdOffenseWithMinorOrVulnerable: {
    label: '6th-commandment delict with minor (<18) or vulnerable person',
    article: 6,
    categoryLabel: 'Art. 6 (Morals)',
    localFirstInstance: false,
  },
  clericalCSAMOfMinorsUnder18: {
    label: 'Acquisition, possession, or distribution of CSAM (<18)',
    article: 6,
    categoryLabel: 'Art. 6 (Morals)',
    localFirstInstance: false,
  },
}

export const CURIAL_MATTER_META: Record<
  CurialMatterKey,
  {
    matterLabel: string
    dicasteryLean: string
    dicasteryName: string
    article: string
    isJustice: boolean
  }
> = {
  gravioraDelictaOrDoctrine: {
    matterLabel: 'Graviora delicta or doctrinal examination',
    dicasteryLean: 'ddf',
    dicasteryName: 'Dicastery for the Doctrine of the Faith',
    article: 'PE Art. 76',
    isJustice: false,
  },
  liturgyAndSacramentalDiscipline: {
    matterLabel: 'Liturgical books & sacramental discipline',
    dicasteryLean: 'divineWorship',
    dicasteryName: 'Dicastery for Divine Worship',
    article: 'PE Art. 88',
    isJustice: false,
  },
  diocesanBishopAppointmentOrDiocese: {
    matterLabel: 'Appointment of Latin diocesan bishops & ad limina',
    dicasteryLean: 'bishops',
    dicasteryName: 'Dicastery for Bishops',
    article: 'PE Art. 105',
    isJustice: false,
  },
  secularClergyOrSeminaries: {
    matterLabel: 'Secular clergy discipline, seminaries & temporal goods',
    dicasteryLean: 'clergy',
    dicasteryName: 'Dicastery for the Clergy',
    article: 'PE Art. 113',
    isJustice: false,
  },
  consecratedLifeOrReligiousDismissal: {
    matterLabel: 'Consecrated life & religious dismissal recourse',
    dicasteryLean: 'consecratedLife',
    dicasteryName: 'Dicastery for Consecrated Life',
    article: 'PE Art. 121',
    isJustice: false,
  },
  authenticStatutoryInterpretation: {
    matterLabel: 'Authentic interpretation of universal laws',
    dicasteryLean: 'legislativeTexts',
    dicasteryName: 'Dicastery for Legislative Texts',
    article: 'PE Art. 176',
    isJustice: false,
  },
  internalForumReservedCensureOrIndulgence: {
    matterLabel: 'Internal-forum reserved censures & indulgences',
    dicasteryLean: 'apostolicPenitentiary',
    dicasteryName: 'Apostolic Penitentiary',
    article: 'PE Art. 190',
    isJustice: true,
  },
  administrativeRecourseLegality: {
    matterLabel: 'Contentious-administrative recourse (violation of law)',
    dicasteryLean: 'apostolicSignatura',
    dicasteryName: 'Apostolic Signatura',
    article: 'PE Art. 197',
    isJustice: true,
  },
  marriageNullityAppealOrSuperRato: {
    matterLabel: 'Marriage nullity appeal or super rato',
    dicasteryLean: 'romanRota',
    dicasteryName: 'Roman Rota',
    article: 'PE Art. 200',
    isJustice: true,
  },
}

function toMatrixJurisdiction(profile: ParticularLawProfileKey): string {
  if (profile === 'universalBaseline') return 'universalCIC'
  if (profile === 'usccbSundayAscension' || profile === 'usccbThursdayAscension') return 'usccb'
  if (profile === 'cccbCanada') return 'cccbCanada'
  if (profile === 'cbcewEnglandWales') return 'cbcewEnglandWales'
  return 'dbkGermany'
}

function evalHolyDayForProfile(
  profile: ParticularLawProfileKey,
  feast: HolyDayFeastKey,
  day: DayOfWeekKey,
  occasionallyTransferred: boolean
): boolean {
  if (occasionallyTransferred) return false
  const isSatOrMon = day === 'sat' || day === 'mon'
  if (profile === 'universalBaseline') {
    return feast !== 'easterMonday' && feast !== 'whitMonday' && feast !== 'saintStephenDec26'
  }
  if (profile === 'usccbSundayAscension' || profile === 'usccbThursdayAscension') {
    const ascToSun = profile === 'usccbSundayAscension'
    switch (feast) {
      case 'nativity':
      case 'immaculateConception':
        return true
      case 'epiphany':
      case 'corpusChristi':
        return day === 'sun'
      case 'ascension':
        return ascToSun ? day === 'sun' : day === 'thu'
      case 'maryMotherOfGod':
      case 'assumption':
      case 'allSaints':
        return !isSatOrMon
      default:
        return false
    }
  }
  if (profile === 'cccbCanada') {
    switch (feast) {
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
  }
  if (profile === 'cbcewEnglandWales') {
    switch (feast) {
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
  }
  // dbkGermany | dbkGermanyRegional (Partikularnorm Nr. 15)
  const regional = profile === 'dbkGermanyRegional'
  switch (feast) {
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
      return regional
    default:
      return false
  }
}

function formatUSD(n: number): string {
  return '$' + Math.max(0, Math.floor(n)).toLocaleString('en-US')
}

export function evaluateParticularLawSim(input: ParticularLawSimInput): ParticularLawSimResult {
  const derivation: DerivationStep[] = []
  const feastMeta = HOLY_DAY_OPTIONS.find((f) => f.key === input.feast)!
  const dayMeta = DAY_OF_WEEK_OPTIONS.find((d) => d.key === input.dayOfWeek)!
  const matrixJur = toMatrixJurisdiction(input.profile)
  const usccbAscSun = input.profile !== 'usccbThursdayAscension'
  const dbkRegional = input.profile === 'dbkGermanyRegional'

  // 1. Holy Days of Obligation (5 Jurisdictions — ParticularLawMatrix)
  const holyDayObligatory = evalHolyDayForProfile(
    input.profile,
    input.feast,
    input.dayOfWeek,
    input.occasionallyTransferred
  )
  const universalHolyDayObligatory = evalHolyDayForProfile(
    'universalBaseline',
    input.feast,
    input.dayOfWeek,
    input.occasionallyTransferred
  )

  let holyDayDetail: string | undefined
  let holyDayCanon = 'c. 1246 §§1–2'
  if (input.occasionallyTransferred) {
    holyDayDetail = 'transferred feast (DDW Prot. n. 51/25)'
    holyDayCanon = 'DDW Prot. n. 51/25'
    derivation.push({
      status: 'EXEMPT',
      canon: 'DDW Prot. n. 51/25',
      rule: 'ParticularLawMatrix.isHolyDayObligatory (occasional transfer)',
      detail: `Per the Jan 23, 2025 Dicastery for Divine Worship Note (Prot. n. 51/25), when ${feastMeta.label} is occasionally transferred liturgically, Mass obligation NEVER transfers to the day ad quem in any of the 5 jurisdictions.`,
      theorem: 'universal_floor_ddw2025_occasional_transfer_never_obligates',
      module: 'ParticularLawMatrix',
    })
  } else if (input.profile === 'universalBaseline') {
    holyDayDetail = holyDayObligatory ? 'universal c. 1246 §1' : 'DBK particular feast only'
    derivation.push({
      status: holyDayObligatory ? 'PASS' : 'EXEMPT',
      canon: 'c. 1246 §1',
      rule: 'isHolyDayObligatory .universalCIC',
      detail: holyDayObligatory
        ? `${feastMeta.label} (${feastMeta.dateHint}) on ${dayMeta.label} is one of the 10 universal Holy Days of Obligation and binds on every day of the week.`
        : `${feastMeta.label} is a German particular feast (DBK Partikularnorm Nr. 15) and is non-obligatory under universal c. 1246 §1.`,
      theorem: holyDayObligatory
        ? 'universal_floor_sunday_and_christmas_always_obligate'
        : 'z3_P3d_dbk_particular_feasts_germany_only',
      module: 'ParticularLawMatrix',
    })
  } else if (input.profile === 'cccbCanada') {
    holyDayCanon = 'c. 1246 §2 (CCCB)'
    holyDayDetail = holyDayObligatory
      ? input.feast === 'nativity' || input.feast === 'maryMotherOfGod'
        ? 'sole 2 CCCB weekday obligations'
        : 'celebrated on Sunday'
      : 'abrogated / moved to Sunday in Canada'
    derivation.push({
      status: holyDayObligatory ? 'PASS' : 'EXEMPT',
      canon: 'c. 1246 §2 (CCCB)',
      rule: 'isHolyDayObligatory .cccbCanada',
      detail: holyDayObligatory
        ? `${feastMeta.label} on ${dayMeta.label} obligates in CCCB Canada (Canada retains only Jan 1 & Dec 25 as weekday Holy Days, moving Epiphany, Ascension, and Corpus Christi to Sunday).`
        : `${feastMeta.label} on ${dayMeta.label} is NOT obligatory in CCCB Canada (only Jan 1 Mary Mother of God & Dec 25 Nativity obligate on weekdays).`,
      theorem:
        input.feast === 'assumption'
          ? 'z3_P2_aug15_tuesday_canada_divergence'
          : 'cccb_canada_only_two_weekday_holy_days',
      module: 'ParticularLawMatrix',
    })
  } else if (input.profile === 'cbcewEnglandWales') {
    holyDayCanon = 'c. 1246 §2 (CBCEW 2017)'
    const cbcewTransferable =
      input.feast === 'epiphany' ||
      input.feast === 'saintsPeterAndPaul' ||
      input.feast === 'assumption' ||
      input.feast === 'allSaints'
    holyDayDetail = holyDayObligatory
      ? 'CBCEW 2017 restored obligation'
      : cbcewTransferable && (input.dayOfWeek === 'sat' || input.dayOfWeek === 'mon')
        ? 'transferred to Sunday on Sat/Mon'
        : 'non-obligatory in England & Wales'
    derivation.push({
      status: holyDayObligatory ? 'PASS' : 'EXEMPT',
      canon: 'c. 1246 §2 (CBCEW 2017)',
      rule: 'isHolyDayObligatory .cbcewEnglandWales',
      detail: holyDayObligatory
        ? `${feastMeta.label} on ${dayMeta.label} is obligatory in England & Wales (including the 2017 restoration of Epiphany Jan 6 and Ascension Thursday, plus Sts. Peter & Paul Jun 29, Assumption, All Saints, and Christmas).`
        : `${feastMeta.label} on ${dayMeta.label} is not obligatory on this day in CBCEW (Jan 1 & Dec 8 are non-obligatory; Jan 6, Jun 29, Aug 15, and Nov 1 transfer to Sunday when falling on Sat/Mon).`,
      theorem:
        input.feast === 'epiphany'
          ? 'z3_P3a_epiphany_wednesday_cbcew_vs_us_ca'
          : input.feast === 'maryMotherOfGod'
            ? 'z3_P3b_jan1_tuesday_cbcew_exclusion'
            : input.feast === 'saintsPeterAndPaul'
              ? 'z3_P3c_peter_paul_wednesday_cbcew_only_conference'
              : 'z3_P3e_aug15_monday_us_cbcew_non_obligatory',
      module: 'ParticularLawMatrix',
    })
  } else if (input.profile === 'dbkGermany' || input.profile === 'dbkGermanyRegional') {
    holyDayCanon = 'DBK Partikularnorm Nr. 15'
    holyDayDetail = holyDayObligatory
      ? dbkRegional
        ? 'DBK nationwide / regional Land feast'
        : 'DBK nationwide feast'
      : 'non-obligatory in this German Land'
    derivation.push({
      status: holyDayObligatory ? 'PASS' : 'EXEMPT',
      canon: 'DBK Partikularnorm Nr. 15',
      rule: 'isHolyDayObligatory .dbkGermany',
      detail: holyDayObligatory
        ? `${feastMeta.label} on ${dayMeta.label} obligates under DBK Partikularnorm Nr. 15 (nationwide: Dec 25, Dec 26 St. Stephen, Jan 1, Easter Monday, Ascension Thu, Whit Monday; plus regional Länder feasts when active).`
        : `${feastMeta.label} on ${dayMeta.label} is not obligatory under this DBK regional configuration.`,
      theorem: 'z3_P3d_dbk_particular_feasts_germany_only',
      module: 'ParticularLawMatrix',
    })
  } else {
    const isSatMonAbrogated =
      (input.feast === 'maryMotherOfGod' ||
        input.feast === 'assumption' ||
        input.feast === 'allSaints') &&
      (input.dayOfWeek === 'sat' || input.dayOfWeek === 'mon')

    if (input.feast === 'immaculateConception' || input.feast === 'nativity') {
      holyDayDetail = 'never abrogated on proper date'
      derivation.push({
        status: 'PASS',
        canon: 'c. 1246 §2 (USCCB)',
        rule: 'isHolyDayObligatory .usccb proper date',
        detail: `${feastMeta.label} (${feastMeta.dateHint}) celebrated on its proper ${dayMeta.label} NEVER loses Mass obligation under the 1991 USCCB norm, even on Saturday or Monday.`,
        theorem: 'usccb_immaculate_conception_and_nativity_never_abrogated',
        module: 'SpecialLawsAndParticular',
      })
    } else if (isSatMonAbrogated) {
      holyDayDetail = 'abrogated Sat/Mon (Universal: obligatory)'
      derivation.push({
        status: 'EXEMPT',
        canon: 'c. 1246 §2 (USCCB)',
        rule: 'USCCB 1991 Sat/Mon precept abrogation',
        detail: `Under the 1991 USCCB Complementary Norm, ${feastMeta.label} (${feastMeta.dateHint}) falling on ${dayMeta.label} has its Mass precept abrogated (whereas universal c. 1246 §1 obligates).`,
        theorem: 'z3_P3e_aug15_monday_us_cbcew_non_obligatory',
        module: 'ParticularLawMatrix',
      })
    } else if (input.feast === 'ascension') {
      holyDayDetail =
        input.profile === 'usccbThursdayAscension'
          ? '5 Ascension Thursday provinces'
          : 'transferred to 7th Sunday of Easter'
      derivation.push({
        status: holyDayObligatory ? 'PASS' : 'EXEMPT',
        canon: 'c. 1246 §2 (USCCB)',
        rule: 'USCCB province Ascension norm',
        detail:
          input.profile === 'usccbThursdayAscension'
            ? `In the 5 U.S. provinces retaining Ascension Thursday (Boston, Hartford, New York, Omaha, Philadelphia), Ascension obligates on Thursday (on ${dayMeta.label}: ${holyDayObligatory ? 'obligatory' : 'not obligatory'}).`
            : `In U.S. provinces transferring Ascension to the 7th Sunday of Easter, Ascension obligates on Sunday (on ${dayMeta.label}: ${holyDayObligatory ? 'obligatory' : 'not obligatory'}).`,
        theorem: 'usccb_ascension_province_divergence',
        module: 'SpecialLawsAndParticular',
      })
    } else if (!holyDayObligatory) {
      holyDayDetail = 'suppressed/transferred in USCCB'
      derivation.push({
        status: 'EXEMPT',
        canon: 'c. 1246 §2 (USCCB)',
        rule: 'Universal vs. USCCB holy day divergence',
        detail: `${feastMeta.label} on ${dayMeta.label} is suppressed or transferred to Sunday under USCCB particular law.`,
        theorem: 'z3_P3a_epiphany_wednesday_cbcew_vs_us_ca',
        module: 'ParticularLawMatrix',
      })
    } else {
      holyDayDetail = 'obligatory in both USCCB & universal law'
      derivation.push({
        status: 'PASS',
        canon: 'c. 1246 §§1–2',
        rule: 'isHolyDayObligatory',
        detail: `${feastMeta.label} (${feastMeta.dateHint}) falling on ${dayMeta.label} is obligatory under both USCCB complementary norms and universal law.`,
        theorem: 'z3_P2_aug15_tuesday_canada_divergence',
        module: 'ParticularLawMatrix',
      })
    }
  }

  // 2. Friday Penance across all 5 Jurisdictions (ParticularLawMatrix.evaluateFridayPenance)
  let penanceObligation: PenanceObligationKey
  let leanMatrixPenDay: string
  if (input.penitentialDay === 'ashWednesday') {
    penanceObligation = 'mandatoryFastAndMeatAbstinence'
    leanMatrixPenDay = '.ashWednesday'
  } else if (input.penitentialDay === 'goodFriday') {
    penanceObligation = 'mandatoryFastAndMeatAbstinence'
    leanMatrixPenDay = '.goodFriday'
  } else if (input.penitentialDay === 'lentenFriday') {
    leanMatrixPenDay = input.isSolemnity ? '.lentenFridaySolemnity' : '.lentenFridayNonSolemnity'
    if (input.isSolemnity) {
      penanceObligation = 'liftedBySolemnity'
    } else if (matrixJur === 'cccbCanada' || matrixJur === 'dbkGermany') {
      penanceObligation = 'meatAbstinenceOrSubstitutePenance'
    } else {
      penanceObligation = 'mandatoryMeatAbstinence'
    }
  } else {
    leanMatrixPenDay = input.isSolemnity ? '.nonLentenFridaySolemnity' : '.nonLentenFridayNonSolemnity'
    if (input.isSolemnity) {
      penanceObligation = 'liftedBySolemnity'
    } else if (matrixJur === 'universalCIC' || matrixJur === 'cbcewEnglandWales') {
      penanceObligation = 'mandatoryMeatAbstinence'
    } else {
      penanceObligation = 'meatAbstinenceOrSubstitutePenance'
    }
  }

  const penanceLabel =
    penanceObligation === 'mandatoryFastAndMeatAbstinence'
      ? 'Fast & abstinence'
      : penanceObligation === 'mandatoryMeatAbstinence'
        ? 'Mandatory abstinence'
        : penanceObligation === 'meatAbstinenceOrSubstitutePenance'
          ? 'Substitute permitted'
          : 'Lifted by solemnity'
  const penanceDetail =
    penanceObligation === 'meatAbstinenceOrSubstitutePenance'
      ? matrixJur === 'cccbCanada'
        ? 'CCCB Decree No. 8 (charity/piety substitute)'
        : matrixJur === 'dbkGermany'
          ? 'DBK Partikularnorm Nr. 16 (Freitagsopfer)'
          : 'USCCB 1966 norm (Universal & CBCEW: meat abstinence)'
      : penanceObligation === 'mandatoryMeatAbstinence'
        ? matrixJur === 'cbcewEnglandWales'
          ? 'CBCEW 2011 year-round meat abstinence restoration'
          : 'mandatory meat abstinence (no substitution)'
        : penanceObligation === 'mandatoryFastAndMeatAbstinence'
          ? 'universal floor: ages 18–59 fast; 14+ abstain'
          : 'Friday solemnity exemption (c. 1251)'

  derivation.push({
    status:
      penanceObligation === 'liftedBySolemnity'
        ? 'EXEMPT'
        : penanceObligation === 'meatAbstinenceOrSubstitutePenance'
          ? 'NOTE'
          : 'PASS',
    canon: 'cc. 1250–1253',
    rule: 'ParticularLawMatrix.evaluateFridayPenance',
    detail:
      penanceObligation === 'mandatoryFastAndMeatAbstinence' || penanceObligation === 'liftedBySolemnity'
        ? 'Universal inviolable floor across all 5 jurisdictions: Ash Wednesday & Good Friday mandate fast + abstinence; Friday solemnities lift abstinence (c. 1251).'
        : input.penitentialDay === 'lentenFriday'
          ? `Lenten Friday cross-border rule: Universal CIC, USCCB, and CBCEW mandate meat abstinence; CCCB (Decree No. 8) and DBK (Partikularnorm Nr. 16) permit substitute acts of charity/piety.`
          : `Non-Lenten Friday cross-border rule: Universal CIC and CBCEW (Sept 16, 2011 restoration) mandate year-round meat abstinence, while USCCB, CCCB, and DBK permit substitute penance.`,
    theorem:
      penanceObligation === 'mandatoryFastAndMeatAbstinence' || penanceObligation === 'liftedBySolemnity'
        ? 'universal_floor_ash_wednesday_good_friday_inviolable'
        : input.penitentialDay === 'lentenFriday'
          ? 'z3_P1b_lenten_friday_us_uk_vs_ca_de'
          : 'z3_P1a_non_lenten_friday_cross_border_split',
    module: 'ParticularLawMatrix',
  })

  // 3. Marriage Minimum Age: Universal Validity Floor (16M/14F) vs. Conference Liceity (c. 1083 §§1–2)
  const mAge = Math.max(0, Math.floor(input.marriageMaleAge))
  const fAge = Math.max(0, Math.floor(input.marriageFemaleAge))
  const marriageAgeValid = mAge >= 16 && fAge >= 14
  const minLiceityM = matrixJur === 'cccbCanada' || matrixJur === 'cbcewEnglandWales' ? 18 : 16
  const minLiceityF = matrixJur === 'cccbCanada' || matrixJur === 'cbcewEnglandWales' ? 18 : 14
  const marriageAgeLicit =
    marriageAgeValid &&
    (input.marriageHasOrdinaryDispensation || (mAge >= minLiceityM && fAge >= minLiceityF))
  const marriageAgeLabel = !marriageAgeValid
    ? 'Invalid (< 16M/14F)'
    : marriageAgeLicit
      ? 'Valid & Licit'
      : 'Valid, Illicit'
  const marriageAgeDetail = !marriageAgeValid
    ? 'diriment universal age impediment (c. 1083 §1)'
    : marriageAgeLicit
      ? `meets ${minLiceityM}M/${minLiceityF}F c. 1083 threshold${input.marriageHasOrdinaryDispensation ? ' (or dispensed)' : ''}`
      : `universal validity holds (≥16M/14F); below ${minLiceityM}M/${minLiceityF}F conference liceity floor`

  derivation.push({
    status: !marriageAgeValid ? 'FAIL' : marriageAgeLicit ? 'PASS' : 'ILLICIT',
    canon: 'CIC c. 1083 §§1–2',
    rule: 'isAgeValidForMarriage / isAgeLicitUnderC1083',
    detail: `Ages ${mAge}M / ${fAge}F in ${matrixJur}: validity is universally fixed at 16M/14F (c. 1083 §1 — ${marriageAgeValid ? 'VALID' : 'INVALID'}); CCCB Decree No. 12 and post-2023 CBCEW set 18M/18F strictly for liceity (c. 1083 §2 — ${marriageAgeLicit ? 'LICIT' : 'ILLICIT without Ordinary dispensation'}).`,
    theorem:
      marriageAgeValid && !marriageAgeLicit
        ? 'z3_P3f_marriage_age_liceity_vs_validity_split'
        : 'universal_floor_particular_law_never_invalidates_above_16M_14F',
    module: 'ParticularLawMatrix',
  })

  // 4. 2012 DBK Kirchenaustritt General Decree × 2009 Omnium in Mentem
  const kirchenaustrittDecreeActive = matrixJur === 'dbkGermany' && input.declaredCivilKirchenaustritt
  const kirchenaustrittOrdinarySacraments = input.kirchenaustrittDangerOfDeath || !kirchenaustrittDecreeActive
  const kirchenaustrittSponsorOffice = !kirchenaustrittDecreeActive
  const kirchenaustrittFuneral = !kirchenaustrittDecreeActive || input.kirchenaustrittRepentanceBeforeDeath
  const kirchenaustrittBoundC1117 = true
  const kirchenaustrittAutoExcomm = input.internalApostasyHeresySchismIntent

  const kirchenaustrittLabel = !input.declaredCivilKirchenaustritt
    ? 'No declaration'
    : kirchenaustrittDecreeActive
      ? input.kirchenaustrittDangerOfDeath
        ? 'Danger of death override'
        : 'DBK restrictions active'
      : 'Decree territorial only'
  const kirchenaustrittDetail = !input.declaredCivilKirchenaustritt
    ? 'c. 1117 binds universally'
    : kirchenaustrittDecreeActive
      ? `${kirchenaustrittOrdinarySacraments ? 'emergency absolution/Viaticum allowed' : 'ordinary sacraments/sponsors barred'} · c. 1117 binds · ${kirchenaustrittAutoExcomm ? 'c. 1364 excomm.' : 'no auto c. 1364 excomm.'}`
      : `relocated outside DBK (c. 12 §3) · c. 1117 form still binds`

  if (input.declaredCivilKirchenaustritt || matrixJur === 'dbkGermany') {
    derivation.push({
      status: kirchenaustrittDecreeActive && !input.kirchenaustrittDangerOfDeath ? 'SHIELDED' : 'PASS',
      canon: 'DBK 2012 Decree; 2009 Omnium in Mentem; cc. 12 §3, 1117',
      rule: 'ParticularLawMatrix.evaluateKirchenaustritt',
      detail: input.declaredCivilKirchenaustritt
        ? kirchenaustrittDecreeActive
          ? `Civil Kirchenaustritt inside DBK Germany (Sept 20, 2012 Decree, recognitio Aug 28, 2012): ordinary Penance/Eucharist/Confirmation/Anointing ${kirchenaustrittOrdinarySacraments ? 'permitted (danger of death, cc. 976/921)' : 'barred'}, sponsorship/office ${kirchenaustrittSponsorOffice ? 'allowed' : 'barred'}, Catholic funeral ${kirchenaustrittFuneral ? 'entitled (repentance shown)' : 'barred (c. 1184 §1 n. 1°)'}, yet c. 1117 canonical marriage form STILL binds universally and c. 1364 automatic excommunication is ${kirchenaustrittAutoExcomm ? 'incurred (internal intent)' : 'NOT incurred absent internal apostasy/heresy/schism'}.`
          : `Relocated outside DBK territory (${matrixJur}): the 2012 DBK territorial decree does NOT apply ipso facto (c. 12 §3), yet post-2009 Omnium in Mentem the person remains 100% bound by c. 1117 canonical form.`
        : 'No civil Kirchenaustritt declared; ordinary sacramental access and universal c. 1117 obligations apply.',
      theorem: input.kirchenaustrittDangerOfDeath
        ? 'universal_floor_danger_of_death_and_c1117_inviolable'
        : input.kirchenaustrittRepentanceBeforeDeath && kirchenaustrittDecreeActive
          ? 'kirchenaustritt_repentance_restores_catholic_funeral'
          : 'z3_P4_kirchenaustritt_dual_status_and_relocation_paradox',
      module: 'ParticularLawMatrix',
    })
  }

  // 3. Alienation Thresholds (c. 1292 §§1–2 + 2010 USCCB Norms)
  const income = Math.max(0, Math.floor(input.priorYearIncomeUSD))
  const assetVal = Math.max(0, Math.floor(input.assetValueUSD))
  const minSumUSD =
    input.alienationProfile === 'usccbLargeDiocese'
      ? 750_000
      : input.alienationProfile === 'usccbStandardDiocese'
        ? 250_000
        : Math.max(25_000, Math.floor(income / 10))
  const maxSumUSD = input.alienationProfile === 'usccbLargeDiocese' ? 7_500_000 : 3_500_000

  let alienationTier: AlienationTierKey
  if (input.isExVotoOrPrecious || assetVal > maxSumUSD) {
    alienationTier = 'holySeePermissionRequired'
  } else if (assetVal >= minSumUSD) {
    alienationTier = 'diocesanBishopWithCouncils'
  } else {
    alienationTier = 'belowMinimumLocalAdmin'
  }

  const alienationLabel =
    alienationTier === 'holySeePermissionRequired'
      ? 'Holy See required'
      : alienationTier === 'diocesanBishopWithCouncils'
        ? 'Bishop & Councils'
        : 'Below minimum'
  const alienationDetail = input.isExVotoOrPrecious
    ? 'ex-voto / precious item (universal floor)'
    : `limits ${formatUSD(minSumUSD)}–${formatUSD(maxSumUSD)}`

  const leanAlienProfile =
    input.alienationProfile === 'usccbLargeDiocese'
      ? '.usccbLargeDiocese'
      : input.alienationProfile === 'usccbStandardDiocese'
        ? '.usccbStandardDiocese'
        : `(.usccbSubordinatePJP ${income})`

  derivation.push({
    status:
      alienationTier === 'holySeePermissionRequired'
        ? 'FAIL'
        : alienationTier === 'diocesanBishopWithCouncils'
          ? 'NOTE'
          : 'PASS',
    canon: input.isExVotoOrPrecious ? 'c. 1292 §2' : 'c. 1292 §§1–2 (USCCB)',
    rule: 'requiredAlienationApproval',
    detail: input.isExVotoOrPrecious
      ? `An ex-voto gift or precious artistic/historical object ALWAYS requires Holy See permission for validity under universal c. 1292 §2, regardless of value (${formatUSD(assetVal)}) or diocesan tier.`
      : `${formatUSD(assetVal)} against profile thresholds [${formatUSD(minSumUSD)}, ${formatUSD(maxSumUSD)}] requires: ${alienationLabel}.`,
    theorem: input.isExVotoOrPrecious
      ? 'ex_voto_or_precious_always_requires_holy_see'
      : input.alienationProfile === 'usccbSubordinatePJP'
        ? 'usccb_subordinate_pjp_minimum_scaling'
        : 'usccb_population_tier_alienation_divergence',
    module: 'SpecialLawsAndParticular',
  })

  // 4. 2021 SST Graviora Delicta & Art. 8 Prescription
  const delictMeta = SST_DELICT_META[input.sstDelict]
  const sstStartYear =
    input.sstDelict === 'sixthCmdOffenseWithMinorOrVulnerable' && input.hasMinorVictimBirthYear
      ? Math.max(input.offenseEndYear, input.minorVictimBirthYear + 18)
      : input.offenseEndYear
  const sstExpiryYear = sstStartYear + 20
  let sstStatus: 'activeWithinWindow' | 'activeByDDFDerogation' | 'prescribed'
  if (input.currentYear < sstExpiryYear) {
    sstStatus = 'activeWithinWindow'
  } else if (input.ddfDerogatedPrescription) {
    sstStatus = 'activeByDDFDerogation'
  } else {
    sstStatus = 'prescribed'
  }
  const ddfJudgePermitted =
    input.accusedRank === 'layOrSimpleCleric' ? true : input.hasPapalMandateForJudge

  const sstFirstInstance = delictMeta.localFirstInstance
    ? 'Local Ordinary (appeal to DDF)'
    : 'DDF reserved'
  const sstLabel =
    sstStatus === 'activeWithinWindow'
      ? 'Active'
      : sstStatus === 'activeByDDFDerogation'
        ? 'DDF derogated'
        : 'Prescribed'
  const sstDetail =
    sstStatus === 'activeWithinWindow'
      ? `until ${sstExpiryYear}; ${sstFirstInstance}`
      : sstStatus === 'activeByDDFDerogation'
        ? `past ${sstExpiryYear}, kept open by DDF (Art. 8 §3)`
        : `expired ${sstExpiryYear}; ${sstFirstInstance}`

  derivation.push({
    status:
      sstStatus === 'prescribed'
        ? 'FAIL'
        : sstStatus === 'activeByDDFDerogation'
          ? 'DISPENSED'
          : 'PASS',
    canon: `2021 SST Art. ${delictMeta.article}, Art. 8`,
    rule: 'evaluateSSTPrescription',
    detail: `20-year SST clock starts in ${sstStartYear} (expires ${sstExpiryYear}); evaluated in ${input.currentYear} ⇒ ${sstLabel}. First-instance competence: ${sstFirstInstance}.`,
    theorem:
      sstStatus === 'activeByDDFDerogation'
        ? 'sst_art8_ddf_derogation_never_prescribed'
        : input.sstDelict === 'sixthCmdOffenseWithMinorOrVulnerable' && input.hasMinorVictimBirthYear
          ? 'sst_art8_minor_abuse_active_before_victim_age_38'
          : 'sst_art2_local_ordinary_first_instance_iff',
    module: 'SpecialLawsAndParticular',
  })

  if (!ddfJudgePermitted) {
    derivation.push({
      status: 'FAIL',
      canon: '2021 SST Art. 1 §2',
      rule: 'ddfCanJudgeAccused',
      detail:
        'Under SST Art. 1 §2 and PE Art. 76, the DDF cannot judge a Bishop, Apostolic Legate, Patriarch, or Cardinal without a prior mandate of the Roman Pontiff.',
      theorem: 'sst_art1_high_prelates_require_papal_mandate',
      module: 'SpecialLawsAndParticular',
    })
  }

  // 5. 2022 Praedicate Evangelium Curial Routing
  const curiaMeta = CURIAL_MATTER_META[input.curialMatter]
  derivation.push({
    status: 'PASS',
    canon: curiaMeta.article,
    rule: 'routeCurialCase',
    detail: `${curiaMeta.matterLabel} routes to the ${curiaMeta.dicasteryName} (${curiaMeta.article}${curiaMeta.isJustice ? '; Institution of Justice' : ''}).`,
    theorem: 'pe_core_curial_routing_verified',
    module: 'SpecialLawsAndParticular',
  })

  const minorBirthExpr =
    input.sstDelict === 'sixthCmdOffenseWithMinorOrVulnerable' && input.hasMinorVictimBirthYear
      ? `some ${input.minorVictimBirthYear}`
      : 'none'

  const leanSnippet = `import CanonLaw.ParticularLawMatrix
import CanonLaw.SpecialLawsAndParticular

#eval
  let cfg : CanonLaw.ParticularLawMatrix.RegionalCalendarConfig :=
    { usccbAscensionOnSunday := ${usccbAscSun}, dbkRegionalFeastsActive := ${dbkRegional} }
  let kp : CanonLaw.ParticularLawMatrix.KirchenaustrittProfile :=
    { jurisdiction := .${matrixJur}
      declaredCivilKirchenaustritt := ${input.declaredCivilKirchenaustritt}
      internalApostasyHeresySchismIntent := ${input.internalApostasyHeresySchismIntent}
      inDangerOfDeath := ${input.kirchenaustrittDangerOfDeath}
      showedRepentanceBeforeDeath := ${input.kirchenaustrittRepentanceBeforeDeath} }
  let kRes := CanonLaw.ParticularLawMatrix.evaluateKirchenaustritt kp
  ( CanonLaw.ParticularLawMatrix.isHolyDayObligatory .${matrixJur} .${input.feast} .${input.dayOfWeek} ${input.occasionallyTransferred} cfg,
    CanonLaw.ParticularLawMatrix.evaluateFridayPenance .${matrixJur} ${leanMatrixPenDay},
    CanonLaw.ParticularLawMatrix.isAgeValidForMarriage .${matrixJur} ${mAge} ${fAge},
    CanonLaw.ParticularLawMatrix.isAgeLicitUnderC1083 .${matrixJur} ${mAge} ${fAge} ${input.marriageHasOrdinaryDispensation},
    kRes.dbkTerritorialDecreeActive,
    kRes.canReceiveOrdinarySacraments,
    kRes.boundByCanonicalFormC1117,
    CanonLaw.SpecialLawsAndParticular.requiredAlienationApproval ${leanAlienProfile} ${assetVal} ${input.isExVotoOrPrecious},
    CanonLaw.SpecialLawsAndParticular.evaluateSSTPrescription { delict := .${input.sstDelict}, offenseEndYear := ${input.offenseEndYear}, minorVictimBirthYear := ${minorBirthExpr}, currentYear := ${input.currentYear}, ddfDerogatedPrescription := ${input.ddfDerogatedPrescription} },
    CanonLaw.SpecialLawsAndParticular.routeCurialCase .${input.curialMatter} )
-- ⇒ (${holyDayObligatory}, .${penanceObligation}, ${marriageAgeValid}, ${marriageAgeLicit}, ${kirchenaustrittDecreeActive}, ${kirchenaustrittOrdinarySacraments}, ${kirchenaustrittBoundC1117}, .${alienationTier}, .${sstStatus}, .${curiaMeta.dicasteryLean})`

  return {
    holyDayObligatory,
    universalHolyDayObligatory,
    holyDayLabel: holyDayObligatory ? 'Obligatory' : 'Not obligatory',
    holyDayDetail,
    holyDayCanon,
    penanceObligation,
    penanceLabel,
    penanceDetail,
    marriageAgeValid,
    marriageAgeLicit,
    marriageAgeLabel,
    marriageAgeDetail,
    kirchenaustrittDecreeActive,
    kirchenaustrittOrdinarySacraments,
    kirchenaustrittBoundC1117,
    kirchenaustrittAutoExcomm,
    kirchenaustrittFuneral,
    kirchenaustrittLabel,
    kirchenaustrittDetail,
    alienationTier,
    alienationLabel,
    alienationDetail,
    minSumUSD,
    maxSumUSD,
    sstStatus,
    sstLabel,
    sstDetail,
    sstCanon: `2021 SST Art. ${delictMeta.article}, Art. 8`,
    sstFirstInstance,
    ddfJudgePermitted,
    curialDicasteryLabel: curiaMeta.dicasteryName,
    curialDicasteryDetail: curiaMeta.isJustice ? 'Institution of Justice' : curiaMeta.matterLabel,
    curialArticle: curiaMeta.article,
    derivation,
    leanSnippet,
  }
}

// ══════════════════════════════════════════════════════════════════════════════
// 2. TEMPORAL STATE MACHINE & MULTI-STEP LIFECYCLE SIMULATOR
//    Mirrors CanonLaw/TemporalStateMachine.lean 1:1
// ══════════════════════════════════════════════════════════════════════════════

export type DelictWindowTSM =
  | { kind: 'threeYr' }
  | { kind: 'sevenYr' }
  | { kind: 'twentyYrMinor'; victimAgeAtDelict: number }

export type MarriageStatusTSM =
  | 'unmarried'
  | 'validUnconsummated'
  | 'ratumEtConsummatum'
  | 'dissolvedByDeath'
  | 'dissolvedNonConsummated'
  | 'declaredNull'

export type SeeGovernanceStateTSM =
  | { kind: 'occupied' }
  | { kind: 'vacant'; yearsVacant: number; hasAdmin: boolean }

export interface CanonicalWorldTSM {
  year: number
  baptized: boolean
  confirmed: boolean
  clericalGrade: ClericalState
  inClericalState: boolean
  celibacyDispensedByPope: boolean
  marriageStatus: MarriageStatusTSM
  hasPendingNullitySentence: boolean
  canReopenWithNewGraveProofs: boolean
  seeStatus: SeeGovernanceStateTSM
  pendingBreviorPetition: boolean
  breviorSentencePronounced: boolean
  delictCommitted: DelictWindowTSM | null
  delictCommitYear: number
  lawPenaltyLevel: number
  minLawPenaltyLevel: number
  citationYear: number | null
  trialActive: boolean
  ddfDerogated: boolean
  prescribed: boolean
  inDangerOfDeath: boolean
  underReservedExcommunication: boolean
  pendingRecourseAfterRemission: boolean
}

export type CanonicalEventTSM =
  | { kind: 'advanceYears'; n: number }
  | { kind: 'receiveBaptism' }
  | { kind: 'receiveConfirmation' }
  | { kind: 'receiveOrdination'; grade: ClericalState }
  | { kind: 'contractValidMarriage'; consummated: boolean }
  | { kind: 'consummateMarriage' }
  | { kind: 'spouseDies' }
  | { kind: 'papalDissolveNonConsummated' }
  | { kind: 'declareMarriageNull' }
  | { kind: 'reopenNovaPropositio'; hasNewGraveProofs: boolean }
  | { kind: 'dismissFromClericalState' }
  | { kind: 'grantPapalCelibacyDispensation' }
  | { kind: 'seeFallsVacant' }
  | { kind: 'electDiocesanAdmin' }
  | { kind: 'installNewBishop' }
  | { kind: 'fileJointBreviorPetition' }
  | { kind: 'attemptBreviorSentence' }
  | { kind: 'commitDelict'; window: DelictWindowTSM; penaltySeverity: number }
  | { kind: 'amendPenalLaw'; newSeverity: number }
  | { kind: 'issueCitation' }
  | { kind: 'grantDDFDerogation' }
  | { kind: 'incurReservedExcommunication' }
  | { kind: 'enterDangerOfDeath' }
  | { kind: 'priestAbsolveInDangerOfDeath' }

export const INITIAL_WORLD_TSM: CanonicalWorldTSM = {
  year: 0,
  baptized: false,
  confirmed: false,
  clericalGrade: 'lay',
  inClericalState: false,
  celibacyDispensedByPope: false,
  marriageStatus: 'unmarried',
  hasPendingNullitySentence: false,
  canReopenWithNewGraveProofs: false,
  seeStatus: { kind: 'occupied' },
  pendingBreviorPetition: false,
  breviorSentencePronounced: false,
  delictCommitted: null,
  delictCommitYear: 0,
  lawPenaltyLevel: 0,
  minLawPenaltyLevel: 0,
  citationYear: null,
  trialActive: false,
  ddfDerogated: false,
  prescribed: false,
  inDangerOfDeath: false,
  underReservedExcommunication: false,
  pendingRecourseAfterRemission: false,
}

function delictBaseYears(dw: DelictWindowTSM): number {
  if (dw.kind === 'threeYr') return 3
  if (dw.kind === 'sevenYr') return 7
  return 20
}

function delictClockStartYear(commitYear: number, dw: DelictWindowTSM): number {
  if (dw.kind === 'twentyYrMinor') {
    return commitYear + Math.max(0, 18 - dw.victimAgeAtDelict)
  }
  return commitYear
}

export function computePrescribedTSM(
  delict: DelictWindowTSM | null,
  commitYear: number,
  citationYr: number | null,
  ddfDerogated: boolean,
  currentYear: number
): boolean {
  if (ddfDerogated) return false
  if (!delict) return false
  const startYr = delictClockStartYear(commitYear, delict)
  const rawElapsed = Math.max(0, currentYear - startYr)
  const suspCredit =
    citationYr === null
      ? 0
      : Math.min(3, Math.max(0, currentYear - Math.max(startYr, citationYr)))
  return Math.max(0, rawElapsed - suspCredit) >= delictBaseYears(delict)
}

export function isActionPrescribedNowTSM(w: CanonicalWorldTSM): boolean {
  return computePrescribedTSM(
    w.delictCommitted,
    w.delictCommitYear,
    w.citationYear,
    w.ddfDerogated,
    w.year
  )
}

export function canContractValidMarriageNowTSM(w: CanonicalWorldTSM): boolean {
  return (
    w.marriageStatus !== 'validUnconsummated' &&
    w.marriageStatus !== 'ratumEtConsummatum' &&
    (!isCleric(w.clericalGrade) || w.celibacyDispensedByPope)
  )
}

export function canPronounceBreviorNowTSM(w: CanonicalWorldTSM): boolean {
  return w.seeStatus.kind === 'occupied' && w.pendingBreviorPetition
}

export function canRemitReservedCensureNowTSM(w: CanonicalWorldTSM): boolean {
  return w.underReservedExcommunication && w.inDangerOfDeath
}

export function canReopenNullityCaseNowTSM(
  w: CanonicalWorldTSM,
  hasNewGraveProofs: boolean
): boolean {
  return w.hasPendingNullitySentence && w.canReopenWithNewGraveProofs && hasNewGraveProofs
}

export function stepTSM(w: CanonicalWorldTSM, ev: CanonicalEventTSM): CanonicalWorldTSM {
  switch (ev.kind) {
    case 'advanceYears': {
      const newYear = w.year + Math.max(0, Math.floor(ev.n))
      const newSee: SeeGovernanceStateTSM =
        w.seeStatus.kind === 'occupied'
          ? { kind: 'occupied' }
          : {
              kind: 'vacant',
              yearsVacant: w.seeStatus.yearsVacant + Math.max(0, Math.floor(ev.n)),
              hasAdmin: w.seeStatus.hasAdmin,
            }
      return {
        ...w,
        year: newYear,
        seeStatus: newSee,
        prescribed: computePrescribedTSM(
          w.delictCommitted,
          w.delictCommitYear,
          w.citationYear,
          w.ddfDerogated,
          newYear
        ),
      }
    }
    case 'receiveBaptism':
      return { ...w, baptized: true }
    case 'receiveConfirmation':
      return w.baptized ? { ...w, confirmed: true } : w
    case 'receiveOrdination':
      if (w.baptized && clericalRank(w.clericalGrade) < clericalRank(ev.grade)) {
        return {
          ...w,
          clericalGrade: ev.grade,
          inClericalState: true,
          celibacyDispensedByPope: false,
        }
      }
      return w
    case 'contractValidMarriage':
      if (canContractValidMarriageNowTSM(w)) {
        return {
          ...w,
          marriageStatus:
            w.baptized && ev.consummated ? 'ratumEtConsummatum' : 'validUnconsummated',
        }
      }
      return w
    case 'consummateMarriage':
      return w.marriageStatus === 'validUnconsummated' && w.baptized
        ? { ...w, marriageStatus: 'ratumEtConsummatum' }
        : w
    case 'spouseDies':
      return w.marriageStatus === 'validUnconsummated' ||
        w.marriageStatus === 'ratumEtConsummatum'
        ? { ...w, marriageStatus: 'dissolvedByDeath' }
        : w
    case 'papalDissolveNonConsummated':
      return w.marriageStatus === 'validUnconsummated'
        ? { ...w, marriageStatus: 'dissolvedNonConsummated' }
        : w
    case 'declareMarriageNull':
      if (w.marriageStatus === 'ratumEtConsummatum') return w
      return {
        ...w,
        marriageStatus: 'declaredNull',
        hasPendingNullitySentence: true,
        canReopenWithNewGraveProofs: true,
      }
    case 'reopenNovaPropositio':
      return canReopenNullityCaseNowTSM(w, ev.hasNewGraveProofs)
        ? { ...w, hasPendingNullitySentence: true, canReopenWithNewGraveProofs: true }
        : w
    case 'dismissFromClericalState':
      return isCleric(w.clericalGrade) ? { ...w, inClericalState: false } : w
    case 'grantPapalCelibacyDispensation':
      return isCleric(w.clericalGrade) ? { ...w, celibacyDispensedByPope: true } : w
    case 'seeFallsVacant':
      return { ...w, seeStatus: { kind: 'vacant', yearsVacant: 0, hasAdmin: false } }
    case 'electDiocesanAdmin':
      return w.seeStatus.kind === 'vacant'
        ? { ...w, seeStatus: { kind: 'vacant', yearsVacant: w.seeStatus.yearsVacant, hasAdmin: true } }
        : w
    case 'installNewBishop':
      return { ...w, seeStatus: { kind: 'occupied' } }
    case 'fileJointBreviorPetition':
      return { ...w, pendingBreviorPetition: true, breviorSentencePronounced: false }
    case 'attemptBreviorSentence':
      if (canPronounceBreviorNowTSM(w)) {
        return {
          ...w,
          pendingBreviorPetition: false,
          breviorSentencePronounced: true,
          marriageStatus:
            w.marriageStatus === 'ratumEtConsummatum' ? 'ratumEtConsummatum' : 'declaredNull',
          hasPendingNullitySentence: true,
          canReopenWithNewGraveProofs: true,
        }
      }
      return w
    case 'commitDelict': {
      const sev = Math.max(0, Math.floor(ev.penaltySeverity))
      return {
        ...w,
        delictCommitted: ev.window,
        delictCommitYear: w.year,
        lawPenaltyLevel: sev,
        minLawPenaltyLevel: sev,
        citationYear: null,
        trialActive: false,
        ddfDerogated: false,
        prescribed: computePrescribedTSM(ev.window, w.year, null, false, w.year),
      }
    }
    case 'amendPenalLaw': {
      const sev = Math.max(0, Math.floor(ev.newSeverity))
      return {
        ...w,
        lawPenaltyLevel: sev,
        minLawPenaltyLevel: Math.min(w.minLawPenaltyLevel, sev),
      }
    }
    case 'issueCitation':
      if (w.delictCommitted !== null && w.citationYear === null && !isActionPrescribedNowTSM(w)) {
        return {
          ...w,
          citationYear: w.year,
          trialActive: true,
          prescribed: computePrescribedTSM(
            w.delictCommitted,
            w.delictCommitYear,
            w.year,
            w.ddfDerogated,
            w.year
          ),
        }
      }
      return w
    case 'grantDDFDerogation':
      return { ...w, ddfDerogated: true, prescribed: false }
    case 'incurReservedExcommunication':
      return { ...w, underReservedExcommunication: true }
    case 'enterDangerOfDeath':
      return { ...w, inDangerOfDeath: true }
    case 'priestAbsolveInDangerOfDeath':
      if (canRemitReservedCensureNowTSM(w)) {
        return {
          ...w,
          underReservedExcommunication: false,
          pendingRecourseAfterRemission: true,
        }
      }
      return w
  }
}

export function formatEventLabel(ev: CanonicalEventTSM): string {
  switch (ev.kind) {
    case 'advanceYears':
      return `Advance ${ev.n} ${ev.n === 1 ? 'year' : 'years'}`
    case 'receiveBaptism':
      return 'Receive Baptism'
    case 'receiveConfirmation':
      return 'Receive Confirmation'
    case 'receiveOrdination':
      return `Ordain ${ev.grade}`
    case 'contractValidMarriage':
      return ev.consummated ? 'Contract consummated marriage' : 'Contract unconsummated marriage'
    case 'consummateMarriage':
      return 'Consummate marriage'
    case 'spouseDies':
      return 'Spouse dies'
    case 'papalDissolveNonConsummated':
      return 'Papal dissolution (super rato)'
    case 'declareMarriageNull':
      return 'Declare marriage null'
    case 'reopenNovaPropositio':
      return 'Reopen nullity (nova propositio)'
    case 'dismissFromClericalState':
      return 'Dismiss from clerical state'
    case 'grantPapalCelibacyDispensation':
      return 'Grant papal celibacy dispensation'
    case 'seeFallsVacant':
      return 'See falls vacant'
    case 'electDiocesanAdmin':
      return 'Elect Diocesan Administrator'
    case 'installNewBishop':
      return 'Install new Diocesan Bishop'
    case 'fileJointBreviorPetition':
      return 'File joint brevior petition'
    case 'attemptBreviorSentence':
      return 'Attempt brevior sentence'
    case 'commitDelict':
      return ev.window.kind === 'threeYr'
        ? `Commit 3-yr delict (sev. ${ev.penaltySeverity})`
        : ev.window.kind === 'sevenYr'
          ? `Commit 7-yr delict (sev. ${ev.penaltySeverity})`
          : `Commit minor delict (victim age ${ev.window.victimAgeAtDelict}, sev. ${ev.penaltySeverity})`
    case 'amendPenalLaw':
      return `Amend penal law (sev. ${ev.newSeverity})`
    case 'issueCitation':
      return 'Issue judicial citation'
    case 'grantDDFDerogation':
      return 'Grant DDF prescription derogation'
    case 'incurReservedExcommunication':
      return 'Incur reserved excommunication'
    case 'enterDangerOfDeath':
      return 'Enter danger of death'
    case 'priestAbsolveInDangerOfDeath':
      return 'Priest absolves in danger of death'
  }
}

export function eventToLeanExpr(ev: CanonicalEventTSM): string {
  switch (ev.kind) {
    case 'advanceYears':
      return `.advanceYears ${Math.max(0, Math.floor(ev.n))}`
    case 'receiveBaptism':
      return '.receiveBaptism'
    case 'receiveConfirmation':
      return '.receiveConfirmation'
    case 'receiveOrdination':
      return `.receiveOrdination .${ev.grade}`
    case 'contractValidMarriage':
      return `.contractValidMarriage ${ev.consummated}`
    case 'consummateMarriage':
      return '.consummateMarriage'
    case 'spouseDies':
      return '.spouseDies'
    case 'papalDissolveNonConsummated':
      return '.papalDissolveNonConsummated'
    case 'declareMarriageNull':
      return '.declareMarriageNull'
    case 'reopenNovaPropositio':
      return `.reopenNovaPropositio ${ev.hasNewGraveProofs}`
    case 'dismissFromClericalState':
      return '.dismissFromClericalState'
    case 'grantPapalCelibacyDispensation':
      return '.grantPapalCelibacyDispensation'
    case 'seeFallsVacant':
      return '.seeFallsVacant'
    case 'electDiocesanAdmin':
      return '.electDiocesanAdmin'
    case 'installNewBishop':
      return '.installNewBishop'
    case 'fileJointBreviorPetition':
      return '.fileJointBreviorPetition'
    case 'attemptBreviorSentence':
      return '.attemptBreviorSentence'
    case 'commitDelict': {
      const wExpr =
        ev.window.kind === 'threeYr'
          ? '.threeYr'
          : ev.window.kind === 'sevenYr'
            ? '.sevenYr'
            : `(.twentyYrMinor ${ev.window.victimAgeAtDelict})`
      return `.commitDelict ${wExpr} ${Math.max(0, Math.floor(ev.penaltySeverity))}`
    }
    case 'amendPenalLaw':
      return `.amendPenalLaw ${Math.max(0, Math.floor(ev.newSeverity))}`
    case 'issueCitation':
      return '.issueCitation'
    case 'grantDDFDerogation':
      return '.grantDDFDerogation'
    case 'incurReservedExcommunication':
      return '.incurReservedExcommunication'
    case 'enterDangerOfDeath':
      return '.enterDangerOfDeath'
    case 'priestAbsolveInDangerOfDeath':
      return '.priestAbsolveInDangerOfDeath'
  }
}

export interface TimelineSimResult {
  world: CanonicalWorldTSM
  canContractMarriage: boolean
  canPronounceBrevior: boolean
  isPrescribed: boolean
  effectiveMaxPenalty: number
  canRemitCensure: boolean
  derivation: DerivationStep[]
  leanSnippet: string
}

export function evaluateTimelineSim(events: CanonicalEventTSM[]): TimelineSimResult {
  let w: CanonicalWorldTSM = { ...INITIAL_WORLD_TSM }
  const derivation: DerivationStep[] = [
    {
      status: 'NOTE',
      canon: 'Year 0',
      rule: 'initialWorld',
      detail: 'Unbaptized unmarried layperson in an occupied diocese, no delict or censure.',
      theorem: 'runTrace_nil',
      module: 'TemporalStateMachine',
    },
  ]

  events.forEach((ev, idx) => {
    const prev = w
    const next = stepTSM(prev, ev)
    const stepPrefix = `Step ${idx + 1} · Yr ${next.year}`

    switch (ev.kind) {
      case 'receiveBaptism':
        derivation.push({
          status: 'PASS',
          canon: `${stepPrefix} · c. 845 §1`,
          rule: 'receiveBaptism',
          detail: 'Valid Baptism conferred; indelible character permanently imprinted across all subsequent traces.',
          theorem: 'baptism_irreversible_for_all_traces',
          module: 'TemporalStateMachine',
        })
        break
      case 'receiveConfirmation':
        derivation.push({
          status: prev.baptized ? 'PASS' : 'FAIL',
          canon: `${stepPrefix} · cc. 845 §1, 889 §1`,
          rule: 'receiveConfirmation',
          detail: prev.baptized
            ? 'Valid Confirmation conferred; character irreversible.'
            : 'Blocked: valid Baptism is the prerequisite gateway (c. 842 §1).',
          theorem: 'confirmation_irreversible_for_all_traces',
          module: 'TemporalStateMachine',
        })
        break
      case 'receiveOrdination': {
        const succeeded = prev.baptized && clericalRank(prev.clericalGrade) < clericalRank(ev.grade)
        derivation.push({
          status: succeeded ? 'PASS' : 'FAIL',
          canon: `${stepPrefix} · cc. 290, 1024`,
          rule: `receiveOrdination .${ev.grade}`,
          detail: succeeded
            ? `Valid ordination to ${ev.grade}: indelible character imprinted; clerical state active and celibacy obligation attaches.`
            : 'Blocked: requires prior Baptism and a strictly higher sacred order grade.',
          theorem: 'ordination_grade_monotone_for_all_traces',
          module: 'TemporalStateMachine',
        })
        break
      }
      case 'dismissFromClericalState':
        derivation.push({
          status: isCleric(prev.clericalGrade) ? 'SHIELDED' : 'NOTE',
          canon: `${stepPrefix} · cc. 290–292`,
          rule: 'dismissFromClericalState',
          detail: isCleric(prev.clericalGrade)
            ? `Clerical state lost (inClericalState = false), yet ${next.clericalGrade} ordination remains indelible (c. 290) and celibacy remains undispensed (c. 291) — marriage still barred under c. 1087.`
            : 'No effect: subject is not an ordained cleric.',
          theorem: 'trace_dismissed_priest_marriage_trap',
          module: 'TemporalStateMachine',
        })
        break
      case 'grantPapalCelibacyDispensation':
        derivation.push({
          status: isCleric(prev.clericalGrade) ? 'DISPENSED' : 'NOTE',
          canon: `${stepPrefix} · c. 291`,
          rule: 'grantPapalCelibacyDispensation',
          detail: isCleric(prev.clericalGrade)
            ? `Roman Pontiff dispenses clerical celibacy: marriage capacity unlocked while indelible ${next.clericalGrade} character remains unchanged.`
            : 'No effect: subject has no clerical celibacy obligation.',
          theorem: 'trace_dismissed_priest_marriage_trap',
          module: 'TemporalStateMachine',
        })
        break
      case 'contractValidMarriage': {
        const ok = canContractValidMarriageNowTSM(prev)
        derivation.push({
          status: ok ? 'PASS' : 'FAIL',
          canon: `${stepPrefix} · cc. 1085, 1087, 1141`,
          rule: `contractValidMarriage ${ev.consummated}`,
          detail: ok
            ? `Marriage contracted ⇒ ${next.marriageStatus === 'ratumEtConsummatum' ? 'ratum et consummatum (indissoluble except by death, c. 1141)' : 'valid unconsummated bond'}.`
            : `Blocked: ${isCleric(prev.clericalGrade) && !prev.celibacyDispensedByPope ? 'undispensed sacred orders / celibacy (cc. 291, 1087)' : 'prior undissolved marriage bond (c. 1085)'}.`,
          theorem:
            next.marriageStatus === 'ratumEtConsummatum'
              ? 'ratum_et_consummatum_indissoluble_for_all_non_death_traces'
              : 'trace_dismissed_priest_marriage_trap',
          module: 'TemporalStateMachine',
        })
        break
      }
      case 'consummateMarriage': {
        const ok = prev.marriageStatus === 'validUnconsummated' && prev.baptized
        derivation.push({
          status: ok ? 'PASS' : 'NOTE',
          canon: `${stepPrefix} · cc. 1061 §1, 1141`,
          rule: 'consummateMarriage',
          detail: ok
            ? 'Valid baptized marriage consummated ⇒ ratum et consummatum (now indissoluble by any human power).'
            : 'No state change (requires an existing valid unconsummated baptized marriage).',
          theorem: 'ratum_et_consummatum_indissoluble_for_all_non_death_traces',
          module: 'TemporalStateMachine',
        })
        break
      }
      case 'papalDissolveNonConsummated': {
        const ok = prev.marriageStatus === 'validUnconsummated'
        derivation.push({
          status: ok ? 'DISPENSED' : 'FAIL',
          canon: `${stepPrefix} · cc. 1141–1142`,
          rule: 'papalDissolveNonConsummated',
          detail: ok
            ? 'Roman Pontiff dissolves non-consummated marriage super rato (c. 1142).'
            : prev.marriageStatus === 'ratumEtConsummatum'
              ? 'Blocked by c. 1141 invariant: even the Roman Pontiff cannot dissolve a ratum et consummatum marriage.'
              : 'No unconsummated marriage bond present to dissolve.',
          theorem: 'ratum_et_consummatum_indissoluble_for_all_non_death_traces',
          module: 'TemporalStateMachine',
        })
        break
      }
      case 'spouseDies': {
        const ok =
          prev.marriageStatus === 'validUnconsummated' ||
          prev.marriageStatus === 'ratumEtConsummatum'
        derivation.push({
          status: ok ? 'NOTE' : 'NOTE',
          canon: `${stepPrefix} · c. 1141`,
          rule: 'spouseDies',
          detail: ok
            ? 'Natural death of spouse dissolves the marriage bond (sole cause dissolving ratum et consummatum).'
            : 'No active marriage bond to dissolve.',
          theorem: 'ratum_et_consummatum_indissoluble_for_all_non_death_traces',
          module: 'TemporalStateMachine',
        })
        break
      }
      case 'declareMarriageNull': {
        const blocked = prev.marriageStatus === 'ratumEtConsummatum'
        derivation.push({
          status: blocked ? 'FAIL' : 'PASS',
          canon: `${stepPrefix} · cc. 1643–1644`,
          rule: 'declareMarriageNull',
          detail: blocked
            ? 'Blocked: an objectively valid ratum et consummatum bond cannot be declared null.'
            : 'Nullity sentence pronounced; status of persons never passes into res iudicata and remains permanently reopenable with new grave proofs.',
          theorem: 'declared_null_always_reopenable_after_any_trace',
          module: 'TemporalStateMachine',
        })
        break
      }
      case 'reopenNovaPropositio': {
        const ok = canReopenNullityCaseNowTSM(prev, ev.hasNewGraveProofs)
        derivation.push({
          status: ok ? 'PASS' : 'FAIL',
          canon: `${stepPrefix} · cc. 1643–1644`,
          rule: `reopenNovaPropositio ${ev.hasNewGraveProofs}`,
          detail: ok
            ? 'Case reopened upon new and grave proofs (status-of-persons liveness holds across arbitrary subsequent traces).'
            : 'No prior nullity sentence present to reopen (or new grave proofs absent).',
          theorem: 'status_of_persons_always_reopenable_for_all_traces',
          module: 'TemporalStateMachine',
        })
        break
      }
      case 'seeFallsVacant':
        derivation.push({
          status: 'SHIELDED',
          canon: `${stepPrefix} · c. 416`,
          rule: 'seeFallsVacant',
          detail: 'Episcopal see falls vacant (sede vacante, nihil innovetur — c. 428 §1).',
          theorem: 'trace_vacancy_brevior_deadlock',
          module: 'TemporalStateMachine',
        })
        break
      case 'electDiocesanAdmin':
        derivation.push({
          status: prev.seeStatus.kind === 'vacant' ? 'NOTE' : 'FAIL',
          canon: `${stepPrefix} · cc. 421, 427 §1`,
          rule: 'electDiocesanAdmin',
          detail:
            prev.seeStatus.kind === 'vacant'
              ? 'Diocesan Administrator elected: governs sede vacante but lacks personal episcopal competence for processus brevior (c. 1687 §1).'
              : 'No effect: see is currently occupied.',
          theorem: 'trace_vacancy_brevior_deadlock',
          module: 'TemporalStateMachine',
        })
        break
      case 'installNewBishop':
        derivation.push({
          status: 'PASS',
          canon: `${stepPrefix} · c. 382`,
          rule: 'installNewBishop',
          detail: 'New Diocesan Bishop takes canonical possession; see is occupied and c. 1687 §1 competence is restored.',
          theorem: 'trace_vacancy_brevior_deadlock',
          module: 'TemporalStateMachine',
        })
        break
      case 'fileJointBreviorPetition':
        derivation.push({
          status: 'NOTE',
          canon: `${stepPrefix} · c. 1683`,
          rule: 'fileJointBreviorPetition',
          detail:
            next.seeStatus.kind === 'occupied'
              ? 'Joint manifestly null processus brevior petition filed before occupied see.'
              : 'Joint petition filed during sede vacante — local competence deadlock until a Diocesan Bishop takes possession.',
          theorem: 'model_checker_discovers_vacancy_brevior_deadlock',
          module: 'TemporalStateMachine',
        })
        break
      case 'attemptBreviorSentence': {
        const ok = canPronounceBreviorNowTSM(prev)
        derivation.push({
          status: ok ? 'PASS' : 'FAIL',
          canon: `${stepPrefix} · c. 1687 §1`,
          rule: 'attemptBreviorSentence',
          detail: ok
            ? 'Diocesan Bishop pronounces affirmative processus brevior sentence.'
            : prev.seeStatus.kind === 'vacant'
              ? 'Blocked: sede vacante deadlock — Diocesan Administrator cannot pronounce a c. 1687 §1 sentence.'
              : 'Blocked: no pending joint processus brevior petition.',
          theorem: 'trace_vacancy_brevior_deadlock',
          module: 'TemporalStateMachine',
        })
        break
      }
      case 'commitDelict':
        derivation.push({
          status: 'NOTE',
          canon: `${stepPrefix} · 2021 c. 1362`,
          rule: `commitDelict (${ev.window.kind}, sev. ${ev.penaltySeverity})`,
          detail: `Delict recorded at year ${next.year} with initial severity ${ev.penaltySeverity} and ${delictBaseYears(ev.window)}-year base prescription (clock start year ${delictClockStartYear(next.year, ev.window)}).`,
          theorem:
            ev.window.kind === 'twentyYrMinor'
              ? 'trace_twentyYr_minor_clock_starts_at_age_18'
              : 'trace_midTrial_prescription_collapse',
          module: 'TemporalStateMachine',
        })
        break
      case 'amendPenalLaw':
        derivation.push({
          status: next.minLawPenaltyLevel < prev.minLawPenaltyLevel ? 'SHIELDED' : 'NOTE',
          canon: `${stepPrefix} · c. 1313 §1`,
          rule: `amendPenalLaw ${ev.newSeverity}`,
          detail: `Statutory severity amended to ${ev.newSeverity}; under c. 1313 §1 (lex mitior), effectiveMaxPenalty stays monotonically bounded at ${next.minLawPenaltyLevel}.`,
          theorem: 'lex_mitior_monotone_for_all_traces',
          module: 'TemporalStateMachine',
        })
        break
      case 'issueCitation': {
        const ok =
          prev.delictCommitted !== null &&
          prev.citationYear === null &&
          !isActionPrescribedNowTSM(prev)
        derivation.push({
          status: ok ? 'PASS' : 'FAIL',
          canon: `${stepPrefix} · 2021 c. 1362 §3`,
          rule: 'issueCitation',
          detail: ok
            ? `Timely judicial citation issued at year ${next.year}; penal trial active with at most 3 years of prescription suspension.`
            : 'Citation ineffective: either no delict exists, already cited, or action is already prescribed.',
          theorem: 'trace_midTrial_prescription_collapse',
          module: 'TemporalStateMachine',
        })
        break
      }
      case 'advanceYears': {
        const becamePrescribed = !isActionPrescribedNowTSM(prev) && isActionPrescribedNowTSM(next)
        derivation.push({
          status: becamePrescribed ? 'FAIL' : 'NOTE',
          canon: `${stepPrefix} · 2021 c. 1362`,
          rule: `advanceYears ${ev.n}`,
          detail: becamePrescribed
            ? `Clock advances to year ${next.year}: ${next.trialActive ? '3-year c. 1362 §3 suspension exhausted — criminal action PRESCRIBED MID-TRIAL!' : 'statutory prescription window expired.'}`
            : `Canonical clock advances to year ${next.year}${next.seeStatus.kind === 'vacant' ? ` (see vacant ${next.seeStatus.yearsVacant} yrs)` : ''}.`,
          theorem: becamePrescribed
            ? 'trace_midTrial_prescription_collapse'
            : 'year_monotone_for_all_traces',
          module: 'TemporalStateMachine',
        })
        break
      }
      case 'grantDDFDerogation':
        derivation.push({
          status: 'DISPENSED',
          canon: `${stepPrefix} · 2021 SST Art. 8 §3`,
          rule: 'grantDDFDerogation',
          detail: 'DDF derogates from criminal prescription; criminal action restored to active.',
          theorem: 'trace_midTrial_prescription_collapse',
          module: 'TemporalStateMachine',
        })
        break
      case 'incurReservedExcommunication':
        derivation.push({
          status: 'FAIL',
          canon: `${stepPrefix} · c. 1331`,
          rule: 'incurReservedExcommunication',
          detail: 'Subject incurs an Apostolic-See-reserved latae sententiae excommunication.',
          theorem: 'trace_danger_of_death_remission_recourse',
          module: 'TemporalStateMachine',
        })
        break
      case 'enterDangerOfDeath':
        derivation.push({
          status: 'NOTE',
          canon: `${stepPrefix} · c. 976`,
          rule: 'enterDangerOfDeath',
          detail: 'Subject enters urgent danger of death: any priest now has universal faculty to remit reserved censures.',
          theorem: 'trace_danger_of_death_remission_recourse',
          module: 'TemporalStateMachine',
        })
        break
      case 'priestAbsolveInDangerOfDeath': {
        const ok = canRemitReservedCensureNowTSM(prev)
        derivation.push({
          status: ok ? 'REMIT' : 'FAIL',
          canon: `${stepPrefix} · cc. 976, 1357 §3`,
          rule: 'priestAbsolveInDangerOfDeath',
          detail: ok
            ? 'Priest validly remits reserved excommunication in danger of death; mandatory 1-month recourse upon recovery activated (c. 1357 §3).'
            : prev.underReservedExcommunication
              ? 'Blocked: outside danger of death, an ordinary priest cannot remit an Apostolic-See-reserved excommunication.'
              : 'No reserved excommunication currently bound.',
          theorem: 'trace_danger_of_death_remission_recourse',
          module: 'TemporalStateMachine',
        })
        break
      }
    }

    w = next
  })

  const canContractMarriage = canContractValidMarriageNowTSM(w)
  const canPronounceBrevior = canPronounceBreviorNowTSM(w)
  const isPrescribed = isActionPrescribedNowTSM(w)
  const effectiveMaxPenalty = w.minLawPenaltyLevel
  const canRemitCensure = canRemitReservedCensureNowTSM(w)

  const listExpr =
    events.length === 0 ? '[]' : `[\n  ${events.map(eventToLeanExpr).join(',\n  ')}\n]`

  const leanSnippet = `import CanonLaw.TemporalStateMachine
open CanonLaw.TemporalStateMachine

def simTrace : List CanonicalEvent := ${listExpr}

#eval let w := runTrace initialWorld simTrace
  (w.year, w.clericalGrade, w.inClericalState, canContractValidMarriageNow w, canPronounceBreviorNow w, isActionPrescribedNow w, effectiveMaxPenalty w)
-- ⇒ (${w.year}, CanonLaw.ClericalState.${w.clericalGrade}, ${w.inClericalState}, ${canContractMarriage}, ${canPronounceBrevior}, ${isPrescribed}, ${effectiveMaxPenalty})`

  return {
    world: w,
    canContractMarriage,
    canPronounceBrevior,
    isPrescribed,
    effectiveMaxPenalty,
    canRemitCensure,
    derivation,
    leanSnippet,
  }
}
