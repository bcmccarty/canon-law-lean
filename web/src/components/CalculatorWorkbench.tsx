import React, { useState, useMemo } from 'react'
import type { CalculatorDomain } from '../types/canon'
import { DerivationSheet, type VerdictCell } from './DerivationSheet'
import { RotaSignaturaBenchmarkView } from './RotaSignaturaBenchmarkView'
import {
  SacramentsTeachingComparativeEvaluator,
  TemporalComparativeEvaluator,
} from './ComparativeCalculators'
import {
  BOOK6_DELICTS,
  EXEMPTING_FACTORS,
  MITIGATING_FACTORS,
  SEVEN_YEAR_CANONS,
  evaluateMarriageSim,
  evaluateRemediesSim,
  evaluateSacramentSim,
  evaluatePenalSim,
  evaluateGovernanceSim,
  evaluateAlienationSim,
  evaluateProcessesSim,
  type Person,
  type BaptismStatus,
  type ClericalState,
  type AuthorityLevel,
  type DispensationContext,
  type ConsentDefectKey,
  type CelebrationFormKind,
  type ConditionMode,
  type MarriageSimInput,
  type DissolutionMechanismKey,
  type SanationImpedimentKey,
  type SanationConsentHistoryKey,
  type RemediesSimInput,
  type SacramentKey,
  type OrderGrade,
  type SacramentSimInput,
  type Imputability,
  type PrescriptionCategoryKey,
  type SevenYearCanonKey,
  type PenalSimInput,
  type DelegationScopeKey,
  type SupplyGroundKey,
  type SuppliedTargetKey,
  type GovernanceSimInput,
  type AlienationSimInput,
  type ProcessesSimInput,
} from '../evaluators/canonicalLogic'
import {
  HOLY_DAY_OPTIONS,
  DAY_OF_WEEK_OPTIONS,
  SST_DELICT_META,
  CURIAL_MATTER_META,
  evaluateParticularLawSim,
  evaluateTimelineSim,
  formatEventLabel,
  eventToLeanExpr,
  type ParticularLawProfileKey,
  type HolyDayFeastKey,
  type DayOfWeekKey,
  type PenitentialDayKey,
  type AlienationProfileKey,
  type GraviorDelictKey,
  type AccusedRankKey,
  type CurialMatterKey,
  type ParticularLawSimInput,
  type CanonicalEventTSM,
} from '../evaluators/particularAndTemporalLogic'
import {
  evaluateOpenTextureSim,
  type TriVal,
  type OpenTextureDomainKey,
  type OpenTextureSimInput,
  type CertitudeDegreeKey,
  type PsychicImpairmentKindKey,
  type ExcludedEssentialElementKey,
  type RotaEvidenceInput,
} from '../evaluators/frontierLogic'
import {
  CURIAL_OFFICE_META,
  CONCLAVE_REGIME_META,
  FORUM_LABEL,
  TIER_LABEL,
  evaluateConclaveSim,
  evaluateEasternAutonomySim,
  type ConclaveEasternSubMode,
  type CurialInterregnumOfficeKey,
  type ConclaveRegimeKey,
  type ChurchStructureKey,
  type AlienationOwnerKindKey,
  type ConclaveEasternSimInput,
} from '../evaluators/conclaveEasternLogic'
import {
  CALENDAR_JURISDICTION_LABELS,
  evaluateGregorianCalendarSim,
  evaluateVelmSim,
  formatCalendarDate,
  type MatrixJurisdictionKey,
  type GregorianCalendarSimInput,
  type VelmEditionKey,
  type VelmOffenseKindKey,
  type VictimVulnerabilityKey,
  type VelmSubjectRoleKey,
  type ReporterRoleKey,
  type KnowledgeSourceKey,
  type VelmSimInput,
} from '../evaluators/calendarAndVelmLogic'

type ParticularSubMode = 'conferences' | 'calendar' | 'velm'

const INIT_GREGORIAN_CAL: GregorianCalendarSimInput = {
  dateISO: '2030-12-09',
  jurisdiction: 'usccb',
  ascensionThursdayProvince: false,
  dbkRegionalLander: false,
}

const GREGORIAN_CALENDAR_EXAMPLES: {
  id: string
  label: string
  build: () => GregorianCalendarSimInput
}[] = [
  {
    id: 'cal_dec9_2030',
    label: 'Dec 9, 2030 Transfer',
    build: () => ({
      dateISO: '2030-12-09',
      jurisdiction: 'usccb',
      ascensionThursdayProvince: false,
      dbkRegionalLander: false,
    }),
  },
  {
    id: 'cal_mar25_2029',
    label: 'Apr 9, 2029 Leap',
    build: () => ({
      dateISO: '2029-04-09',
      jurisdiction: 'universalCIC',
      ascensionThursdayProvince: false,
      dbkRegionalLander: false,
    }),
  },
  {
    id: 'cal_mar25_2016',
    label: 'Mar 25, 2016 Good Friday',
    build: () => ({
      dateISO: '2016-03-25',
      jurisdiction: 'universalCIC',
      ascensionThursdayProvince: false,
      dbkRegionalLander: false,
    }),
  },
  {
    id: 'cal_aug15_2026',
    label: 'Aug 15, 2026 Sat Assumption',
    build: () => ({
      dateISO: '2026-08-15',
      jurisdiction: 'usccb',
      ascensionThursdayProvince: false,
      dbkRegionalLander: false,
    }),
  },
  {
    id: 'cal_jun24_2038',
    label: 'Jun 24, 2038 Corpus Christi',
    build: () => ({
      dateISO: '2038-06-24',
      jurisdiction: 'universalCIC',
      ascensionThursdayProvince: false,
      dbkRegionalLander: false,
    }),
  },
  {
    id: 'cal_jan1_2027',
    label: 'Jan 1, 2027 Fri Solemnity',
    build: () => ({
      dateISO: '2027-01-01',
      jurisdiction: 'cbcewEnglandWales',
      ascensionThursdayProvince: false,
      dbkRegionalLander: false,
    }),
  },
  {
    id: 'cal_mar25_2039',
    label: 'Mar 25, 2039 Lenten Fri',
    build: () => ({
      dateISO: '2039-03-25',
      jurisdiction: 'usccb',
      ascensionThursdayProvince: false,
      dbkRegionalLander: false,
    }),
  },
]

const INIT_VELM: VelmSimInput = {
  edition: 'permanent2023',
  offense: 'sexualDelictWithMinorOrVulnerable_Art1a2',
  vulnerability: 'minorUnder18',
  subjectRole: 'layModeratorInternationalAssoc',
  reporterRole: 'cleric',
  knowledgeSource: 'externalForum',
  hasWellFoundedMotive: true,
  stateLawRequiresReporting: false,
  isEasternChurch: false,
  isPatriarchalOrMajorArchiepiscopal: false,
  insideOwnChurchTerritory: true,
  metropolitanSeeVacant: false,
  immediatelySubjectToHolySee: false,
  inRomeOrSuburbicarianDiocese: false,
  inMissionTerritory: false,
  isDDFReservedDelict: false,
  metropolitanHasConflictOfInterest: false,
  elapsedDays: 100,
  instructedLimitDays: 120,
  extensionGrantedByDicastery: false,
  victimAgeAtDelict: 8,
  victimAgeAtReport: 15,
}

const VELM_EXAMPLES: {
  id: string
  label: string
  build: () => VelmSimInput
}[] = [
  {
    id: 'velm_lay_mod',
    label: 'Art. 6 f) Lay Moderator Trap',
    build: () => ({ ...INIT_VELM }),
  },
  {
    id: 'velm_vuln_split',
    label: 'Situational Vulnerable Adult',
    build: () => ({
      ...INIT_VELM,
      subjectRole: 'diocesanOrEparchialBishop',
      vulnerability: 'situationalOrPhysicalVulnerableAdult',
      victimAgeAtDelict: 30,
      victimAgeAtReport: 31,
    }),
  },
  {
    id: 'velm_csam_inv',
    label: 'CSAM Inclusion Inversion',
    build: () => ({
      ...INIT_VELM,
      offense: 'pornographicImages_Art1a3',
      subjectRole: 'diocesanOrEparchialBishop',
      vulnerability: 'habitualTotalLackOfReason',
      victimAgeAtDelict: 25,
      victimAgeAtReport: 26,
    }),
  },
  {
    id: 'velm_seal',
    label: 'Sacramental Seal Immunity',
    build: () => ({
      ...INIT_VELM,
      subjectRole: 'diocesanOrEparchialBishop',
      knowledgeSource: 'sacramentalConfessionSeal',
      stateLawRequiresReporting: true,
    }),
  },
  {
    id: 'velm_metro_recusal',
    label: 'Accused Metropolitan Recusal',
    build: () => ({
      ...INIT_VELM,
      subjectRole: 'metropolitanArchbishop',
      offense: 'coverUpOrInterference_Art1b',
    }),
  },
]

interface CalculatorWorkbenchProps {
  domain: CalculatorDomain
  onDomainChange: (d: CalculatorDomain) => void
  onJumpToTheorem: (theoremName: string, moduleName?: string) => void
}

const DOMAINS: { id: CalculatorDomain; label: string }[] = [
  { id: 'matrimony', label: 'Matrimony' },
  { id: 'remedies', label: 'Dissolution & Sanation' },
  { id: 'sacraments', label: 'Sacraments' },
  { id: 'penal', label: 'Penal & Prescription' },
  { id: 'governance', label: 'Governance & Voting' },
  { id: 'alienation', label: 'Temporal Goods' },
  { id: 'processes', label: 'Processes' },
  { id: 'particularLaw', label: 'Particular Law & SST' },
  { id: 'timeline', label: 'Timeline' },
  { id: 'openTexture', label: 'Open Texture' },
  { id: 'conclaveEastern', label: 'Conclave & Eastern' },
]

// ── Initial Defaults ─────────────────────────────────────────────────────────

const BASE_MALE: Person = {
  sex: 'male',
  age: 26,
  baptism: 'baptizedCatholic',
  hasUseOfReason: true,
  clericalState: 'lay',
  hasPerpetualPontificalVow: false,
  inDangerOfDeath: false,
  underExcommunication: false,
  suspended: false,
}

const BASE_FEMALE: Person = {
  sex: 'female',
  age: 24,
  baptism: 'baptizedCatholic',
  hasUseOfReason: true,
  clericalState: 'lay',
  hasPerpetualPontificalVow: false,
  inDangerOfDeath: false,
  underExcommunication: false,
  suspended: false,
}

const INIT_MARRIAGE: MarriageSimInput = {
  party1: BASE_MALE,
  party2: BASE_FEMALE,
  hasAntecedentPerpetualImpotence: false,
  isSterile: false,
  hasPriorValidBond: false,
  hasPerpetualDiocesanVow: false,
  isAbductedOrDetained: false,
  crime: 'none',
  consanguinity: { enabled: true, line: 'collateral', degree: 4 },
  affinity: { enabled: false, priorMarriageValid: true, line: 'direct', degree: 1 },
  hasPublicProprietyFirstDegreeDirect: false,
  legalRelationship: { enabled: false, line: 'direct', degree: 1 },
  consentDefects: [],
  condition: 'none',
  formKind: 'ordinaryCanonical',
  competentAssistant: true,
  witnessCount: 2,
  competentUnreachable: true,
  foreseenOneMonth: false,
  otherClericCalledIfAvailable: true,
  sacredMinisterPresent: true,
  formDispensationEnabled: false,
  formDispensationAuthority: 'localOrdinary',
  formDispensationContext: 'ordinary',
  hasMixedMarriagePermission: true,
  belowConferenceLicitAge: false,
  urgentOmniaParata: false,
  dispensingAuthority: 'localOrdinary',
  dispensationContext: 'ordinary',
  dispenseAttemptedKeys: [],
  disparityConditionsFulfilled: true,
}

const INIT_SACRAMENT: SacramentSimInput = {
  sacrament: 'holyOrders',
  minister: { ...BASE_MALE, age: 55, clericalState: 'bishop' },
  recipient: { ...BASE_MALE, age: 40, clericalState: 'priest' },
  usesTrueWater: true,
  usesTrinitarianFormula: true,
  inCaseOfNecessity: false,
  designatedWhenOrdinaryAbsent: false,
  properPreparationOrConsent: true,
  recipientAlreadyConfirmed: false,
  ministerHasSpecialFaculty: false,
  usesConsecratedChrism: true,
  usesPrescribedFormula: true,
  recipientSuitablyDisposed: true,
  usesWheatBread: true,
  usesNaturalGrapeWine: true,
  usesUnleavenedBread: true,
  mixesWaterWithWine: true,
  usesConsecratoryForm: true,
  recipientProperlyDisposed: true,
  ministerHasConfessionFaculty: true,
  ministerLaicized: false,
  isAccompliceInSixthCommandment: false,
  usesAbsolutionForm: true,
  penitentContriteAndDisposed: true,
  inDangerFromSicknessOrOldAge: true,
  usesBlessedOil: true,
  hasPastoralRightOrConsent: true,
  targetGrade: 'episcopate',
  impositionOfHands: true,
  consecratoryPrayer: true,
  hasPontificalMandate: false,
  hasCoConsecratorsOrDispensation: true,
  hasDimissorialOrProperBishop: true,
  meetsAgeAndCanonicalRequirements: true,
  spouseBaptized: true,
  validNaturalContract: true,
  canonicalLiceityObserved: true,
  ministerHasRightIntention: true,
  undeclaredCensureWithJustRequest: false,
}

const INIT_REMEDIES: RemediesSimInput = {
  party1Baptized: true,
  party2Baptized: false,
  bothUnbaptizedAtMarriage: true,
  consummated: true,
  consummatedAfterBothBaptized: false,
  spouseDeceased: false,
  mechanism: 'paulinePrivilege',
  dissolutionAuthority: 'apostolicSee',
  hasJustCause: true,
  atLeastOnePartyRequests: true,
  otherPartyWilling: false,
  unbaptizedPartyDeparts: true,
  baptizedGaveJustCauseAfterBaptism: false,
  interpellationsDoneNegativelyOrDispensed: true,
  newValidMarriageContracted: true,
  receivedBaptismInCatholicChurch: true,
  hardshipToRemainWithFirst: true,
  newMarriageInCanonicalForm: true,
  cohabitationImpossibleByCaptivityOrPersecution: true,
  inFavorOfFaith: true,
  sanationAuthority: 'diocesanBishop',
  sanationImpediment: 'ecclesiasticalUnreserved',
  consentHistory: 'givenAtCelebrationAndPerseveres',
  probablePerseveranceInConjugalLife: true,
  isMixedMarriage: false,
  canon1125ConditionsFulfilled: true,
  renewalOfConsentGiven: false,
}

const INIT_GOVERNANCE: GovernanceSimInput = {
  originalDelegator: 'diocesanBishop',
  receivedScope: 'allCases',
  requestedSubdelegationScope: 'allCases',
  alreadySubdelegated: false,
  chosenForPersonalQualifications: false,
  subdelegationForbidden: false,
  expresslyPermittedByDelegator: false,
  supplyGround: 'commonErrorOfFact',
  suppliedTarget: 'marriageAssistanceFaculty',
  votingMode: 'election',
  ballotNumber: 3,
  summoned: 9,
  present: 7,
  topVotes: 3,
  runnerUpVotes: 3,
  topCandidateSeniorByAge: true,
  totalValidVotes: 9,
  votesForCandidate: 5,
  impedimentDispensable: true,
  impedimentCustomarilyDispensed: true,
  expressesPostulationIntent: true,
  sentWithinEightUsefulDays: true,
  admittedByCompetentAuthority: true,
}

const INIT_PENAL: PenalSimInput = {
  isCatholicOffender: true,
  age: 26,
  hasUseOfReason: true,
  deliberatelySoughtImpairment: false,
  delictKey: 'procuredAbortion',
  imputability: 'dolus',
  exemptingFactors: ['graveFearOrNecessity'],
  mitigatingFactors: [],
  censureStatus: 'undeclaredLataeSententiae',
  remittingAuthority: 'anyPriest',
  ministerIsPriestOrBishop: true,
  ministerIsBishop: false,
  inSacramentalForum: true,
  hasConfessionFaculty: false,
  penitentInDangerOfDeath: true,
  urgentGraveBurden: false,
  hasSpecialApostolicFaculty: false,
  withdrewFromContumacy: true,
  prescriptionCategory: 'sevenYear',
  sevenYearCanon: 'c1397',
  offenseEndYear: 2020,
  hasMinorVictimBirthYear: false,
  minorVictimBirthYear: 2000,
  currentYear: 2026,
  citedOrExtraJudicialNotified: false,
  proceduralSuspensionYears: 0,
  ddfDerogatedPrescription: false,
}

const INIT_ALIENATION: AlienationSimInput = {
  isPublicJuridicPerson: true,
  isStablePatrimony: true,
  assetValue: 6_500_000,
  minSum: 250_000,
  maxSum: 5_000_000,
  assetNature: 'ordinaryAsset',
  isDivisibleAsset: false,
  hasPreviouslyAlienatedParts: false,
  previousAlienatedValue: 0,
  priorAlienatedPartsDisclosed: true,
  hasDiocesanBishopPermission: true,
  hasFinanceCouncilConsent: true,
  hasCollegeOfConsultorsConsent: true,
  hasInterestedPartiesConsent: true,
  hasHolySeePermission: false,
  hasJustCause: true,
  hasWrittenExpertAppraisal: true,
  buyerRelation: 'collateralKinship',
  buyerKinshipDegree: 4,
  isMinimalValueAsset: false,
  hasSpecialWrittenPermission1298: false,
}

const INIT_PROCESSES: ProcessesSimInput = {
  processTrack: 'processusBrevior',
  bothSpousesConsent: true,
  nullityIsManifest: true,
  decidingAuthority: 'diocesanBishop',
  defenderOfBondCitedOrIntervened: true,
  moralCertitudeAttained: true,
  appealFiledInTime: false,
  usefulDaysSincePublication: 20,
  respondentStatus: 'romanPontiff',
  tribunalTier: 'romanRota',
  decreeAuthor: 'diocesanBishop',
  remonstratioDays: 8,
  recourseDays: 12,
}

const INIT_PARTICULAR_LAW: ParticularLawSimInput = {
  profile: 'usccbSundayAscension',
  feast: 'assumption',
  dayOfWeek: 'sat',
  occasionallyTransferred: false,
  penitentialDay: 'nonLentenFriday',
  isSolemnity: false,
  alienationProfile: 'usccbStandardDiocese',
  priorYearIncomeUSD: 1_000_000,
  assetValueUSD: 5_000_000,
  isExVotoOrPrecious: false,
  sstDelict: 'sixthCmdOffenseWithMinorOrVulnerable',
  offenseEndYear: 2005,
  hasMinorVictimBirthYear: true,
  minorVictimBirthYear: 1995,
  currentYear: 2032,
  ddfDerogatedPrescription: false,
  accusedRank: 'layOrSimpleCleric',
  hasPapalMandateForJudge: false,
  curialMatter: 'gravioraDelictaOrDoctrine',
  marriageMaleAge: 17,
  marriageFemaleAge: 16,
  marriageHasOrdinaryDispensation: false,
  declaredCivilKirchenaustritt: false,
  internalApostasyHeresySchismIntent: false,
  kirchenaustrittDangerOfDeath: false,
  kirchenaustrittRepentanceBeforeDeath: false,
}

const INIT_ROTA_EVIDENCE: RotaEvidenceInput = {
  enabled: false,
  certitudeDegree: 'moralCertitude',
  derivedFromActsAndProofs: true,
  excludesPrudentPositiveDoubt: true,
  abstractPossibilityOfContraryRemains: true,
  antecedentToWedding: true,
  gravePsychicAnomaly: true,
  impairmentKind: 'trueIncapacity',
  affectsCriticalDiscretion: true,
  preventsAssumingEssentialObligations: false,
  courtExpertEmployed: true,
  adheresToChristianAnthropology: true,
  answeredArt209Questions: true,
  evidentlyUselessFromCircumstances: false,
  positiveActOfWill: false,
  excludedEssentialElement: 'bonumSacramenti',
  hasCausaSimulandi: true,
  hasExtrajudicialConfession: true,
  hasCorroboratingCircumstances: true,
  extrinsicAndGraveFear: false,
  compelledToChooseMarriage: false,
}

const INIT_TIMELINE: CanonicalEventTSM[] = [
  { kind: 'receiveBaptism' },
  { kind: 'receiveOrdination', grade: 'priest' },
  { kind: 'dismissFromClericalState' },
]

const INIT_OPEN_TEXTURE: OpenTextureSimInput = {
  subDomain: 'marriage',
  marriage: {
    hasPriorBond: false,
    hasPerpetualImpotence: false,
    hasUndispensedConsanguinity: false,
    formSatisfied: true,
    lackOfDiscretion: 'openPrudential',
    psychicIncapacity: 'knownFalse',
    graveFear: 'knownFalse',
    simulation: 'knownFalse',
    rota: INIT_ROTA_EVIDENCE,
  },
  penal: {
    isCatholic: true,
    age: 26,
    isLataeDelict: true,
    hasDolus: 'knownTrue',
    actedUnderGraveFear: 'openPrudential',
    imperfectUseOfReason: 'knownFalse',
  },
  alienation: {
    isPublicStablePatrimony: true,
    assetValue: 1_500_000,
    minSum: 250_000,
    maxSum: 3_500_000,
    isExVotoOrPreciousArt: false,
    hasDiocesanBishopPermission: true,
    hasFinanceCouncilConsent: true,
    hasCollegeOfConsultorsConsent: true,
    hasHolySeePermission: false,
    disclosedPriorDivisibleParts: true,
    hasJustCause: 'openPrudential',
    hasWrittenExpertAppraisal: 'knownTrue',
  },
}

const INIT_CONCLAVE_EASTERN: ConclaveEasternSimInput = {
  subMode: 'conclave',
  conclave: {
    apostolicSeeVacant: true,
    ecumenicalCouncilInSession: false,
    curialOffice: 'majorPenitentiary',
    attemptingPapalInnovation: false,
    penitentHasReservedCensure: true,
    internalForumPenitentiaryReq: true,
    cardinalAgeOnVacancyDay: 79,
    daysVacancyToConclave: 10,
    cardinalTurns80BeforeConclave: true,
    allElectorsPresent: true,
    conclaveRegime: 'post2013_normasNonnullas',
    cardinalLostElectoralRight: false,
    ballotNumber: 34,
    electorsPresent: 120,
    runoffActive: true,
    runoffCandidatesWhoAreElectors: 2,
    votedForSimpleMajorityMode: true,
    topCandidateVotes: 60,
    candidateIsBaptizedMale: true,
    candidateIsAlreadyBishop: true,
    candidateAcceptedElection: true,
    consecrationConferredAfterAccept: false,
  },
  eastern: {
    ageYears: 0,
    baptized: true,
    chrismated: true,
    inDangerOfDeath: false,
    hasSufficientKnowledgePrep: false,
    canDiscernBodyOfChrist: false,
    canReceiveReverently: false,
    ministerIsEasternPresbyter: true,
    ministerIsBishop: false,
    latinPresbyterHasFaculty: false,
    liturgicalCautionsObserved: true,
    churchStructure: 'patriarchalOrMajorArchiepiscopal',
    insidePatriarchalTerritory: true,
    hasMetropolitanProvince: true,
    instanceLevel: 3,
    partyInvokesRomanPontiff: false,
    popeAdvocatedCase: false,
    isFormalAppeal: true,
    minSumUsd: 25_000,
    maxSumUsd: 3_500_000,
    assetValueUsd: 5_000_000,
    stablePatrimony: true,
    isPrecious: false,
    isExVoto: false,
    inPatriarchalChurch: true,
    ownerKind: 'eparchyGoods',
    hadPriorAlienations: false,
    expressedPriorAlienations: false,
    hasEparchialConsents: true,
    hasPatriarchPermanentSynod: true,
    hasPatriarchFullSynod: false,
    hasApostolicSeeConsent: false,
  },
}

// ── Visible One-Click Example Scenarios ──────────────────────────────────────

const MARRIAGE_EXAMPLES: { id: string; label: string; build: () => MarriageSimInput }[] = [
  { id: 'cousins', label: 'First cousins', build: () => ({ ...INIT_MARRIAGE }) },
  {
    id: 'siblings',
    label: 'Siblings',
    build: () => ({
      ...INIT_MARRIAGE,
      consanguinity: { enabled: true, line: 'collateral', degree: 2 },
      party1: { ...BASE_MALE, inDangerOfDeath: true },
      dispensingAuthority: 'apostolicSee',
      dispensationContext: 'dangerOfDeath',
      dispenseAttemptedKeys: ['consanguinity_collateral_2'],
    }),
  },
  {
    id: 'priest_danger',
    label: 'Priest in danger of death',
    build: () => ({
      ...INIT_MARRIAGE,
      consanguinity: { enabled: false, line: 'collateral', degree: 4 },
      party1: { ...BASE_MALE, clericalState: 'priest', inDangerOfDeath: true },
      dispensingAuthority: 'localOrdinary',
      dispensationContext: 'dangerOfDeath',
      dispenseAttemptedKeys: ['sacredOrders_priest'],
    }),
  },
  {
    id: 'non_catholics',
    label: 'Two non-Catholics',
    build: () => ({
      ...INIT_MARRIAGE,
      party1: { ...BASE_MALE, age: 15, baptism: 'baptizedNonCatholic' },
      party2: { ...BASE_FEMALE, baptism: 'baptizedNonCatholic' },
      consanguinity: { enabled: true, line: 'collateral', degree: 4 },
      formKind: 'publicNonCanonical',
    }),
  },
  {
    id: 'disparity',
    label: 'Disparity of cult',
    build: () => ({
      ...INIT_MARRIAGE,
      consanguinity: { enabled: false, line: 'collateral', degree: 4 },
      party2: { ...BASE_FEMALE, baptism: 'unbaptized' },
      dispenseAttemptedKeys: ['disparityOfCult'],
    }),
  },
]

const SACRAMENT_EXAMPLES: { id: string; label: string; build: () => SacramentSimInput }[] = [
  { id: 'mandate', label: 'Episcopal consecration without mandate', build: () => ({ ...INIT_SACRAMENT }) },
  {
    id: 'suspended_mass',
    label: 'Suspended priest Mass',
    build: () => ({
      ...INIT_SACRAMENT,
      sacrament: 'eucharist',
      minister: { ...BASE_MALE, age: 45, clericalState: 'priest', suspended: true },
      recipient: { ...BASE_FEMALE },
    }),
  },
  {
    id: 'emergency_baptism',
    label: 'Emergency lay Baptism',
    build: () => ({
      ...INIT_SACRAMENT,
      sacrament: 'baptism',
      minister: { ...BASE_MALE, baptism: 'unbaptized', clericalState: 'lay' },
      recipient: { ...BASE_FEMALE, age: 0, baptism: 'unbaptized', inDangerOfDeath: true },
      inCaseOfNecessity: true,
    }),
  },
  {
    id: 'dying_absolution',
    label: 'Absolution in danger of death',
    build: () => ({
      ...INIT_SACRAMENT,
      sacrament: 'penance',
      minister: { ...BASE_MALE, clericalState: 'priest', suspended: true, underExcommunication: true },
      recipient: { ...BASE_FEMALE, inDangerOfDeath: true },
      ministerHasConfessionFaculty: false,
      ministerLaicized: true,
    }),
  },
  {
    id: 'accomplice',
    label: 'Absolution of accomplice',
    build: () => ({
      ...INIT_SACRAMENT,
      sacrament: 'penance',
      minister: { ...BASE_MALE, clericalState: 'priest' },
      recipient: { ...BASE_FEMALE, inDangerOfDeath: false },
      ministerHasConfessionFaculty: true,
      isAccompliceInSixthCommandment: true,
    }),
  },
]

const REMEDIES_EXAMPLES: { id: string; label: string; build: () => RemediesSimInput }[] = [
  { id: 'pauline', label: 'Pauline privilege', build: () => ({ ...INIT_REMEDIES }) },
  {
    id: 'ratum_cons',
    label: 'Ratum et consummatum',
    build: () => ({
      ...INIT_REMEDIES,
      party1Baptized: true,
      party2Baptized: true,
      bothUnbaptizedAtMarriage: false,
      consummated: true,
      consummatedAfterBothBaptized: true,
      spouseDeceased: false,
      mechanism: 'nonConsummatedPapal',
      dissolutionAuthority: 'apostolicSee',
    }),
  },
  {
    id: 'non_consummated',
    label: 'Non-consummated papal',
    build: () => ({
      ...INIT_REMEDIES,
      party1Baptized: true,
      party2Baptized: true,
      bothUnbaptizedAtMarriage: false,
      consummated: false,
      consummatedAfterBothBaptized: false,
      mechanism: 'nonConsummatedPapal',
      dissolutionAuthority: 'apostolicSee',
      hasJustCause: true,
      atLeastOnePartyRequests: true,
      otherPartyWilling: false,
    }),
  },
  {
    id: 'petrine',
    label: 'Petrine privilege',
    build: () => ({
      ...INIT_REMEDIES,
      party1Baptized: true,
      party2Baptized: false,
      bothUnbaptizedAtMarriage: false,
      consummated: true,
      consummatedAfterBothBaptized: false,
      mechanism: 'petrinePrivilege',
      dissolutionAuthority: 'apostolicSee',
      inFavorOfFaith: true,
    }),
  },
  {
    id: 'sanatio_ceased_divine',
    label: 'Sanatio: ceased divine impediment',
    build: () => ({
      ...INIT_REMEDIES,
      sanationAuthority: 'diocesanBishop',
      sanationImpediment: 'divineOrNaturalCeased',
      consentHistory: 'givenAtCelebrationAndPerseveres',
      renewalOfConsentGiven: false,
    }),
  },
  {
    id: 'sanatio_revoked',
    label: 'Sanatio: revoked consent',
    build: () => ({
      ...INIT_REMEDIES,
      sanationAuthority: 'apostolicSee',
      sanationImpediment: 'none',
      consentHistory: 'lackingOrRevoked',
      renewalOfConsentGiven: false,
    }),
  },
]

const GOVERNANCE_EXAMPLES: { id: string; label: string; build: () => GovernanceSimInput }[] = [
  { id: 'tie_and_subdel', label: 'Third-ballot tie & subdelegation', build: () => ({ ...INIT_GOVERNANCE }) },
  {
    id: 'industria',
    label: 'Apostolic See industria personae',
    build: () => ({
      ...INIT_GOVERNANCE,
      originalDelegator: 'apostolicSee',
      receivedScope: 'allCases',
      requestedSubdelegationScope: 'singleAct',
      chosenForPersonalQualifications: true,
    }),
  },
  {
    id: 'resubdelegate',
    label: 'Re-subdelegation bar',
    build: () => ({
      ...INIT_GOVERNANCE,
      originalDelegator: 'apostolicSee',
      alreadySubdelegated: true,
      expresslyPermittedByDelegator: false,
    }),
  },
  {
    id: 'supplet_judicial',
    label: 'Ecclesia supplet on judicial power',
    build: () => ({
      ...INIT_GOVERNANCE,
      supplyGround: 'commonErrorOfFact',
      suppliedTarget: 'judicialPower',
    }),
  },
  {
    id: 'postulation_5_9',
    label: 'Postulation below two-thirds',
    build: () => ({
      ...INIT_GOVERNANCE,
      votingMode: 'postulation',
      totalValidVotes: 9,
      votesForCandidate: 5,
    }),
  },
  {
    id: 'postulation_late',
    label: 'Postulation late transmission',
    build: () => ({
      ...INIT_GOVERNANCE,
      votingMode: 'postulation',
      totalValidVotes: 9,
      votesForCandidate: 6,
      sentWithinEightUsefulDays: false,
    }),
  },
]

const PENAL_EXAMPLES: { id: string; label: string; build: () => PenalSimInput }[] = [
  { id: 'grave_fear', label: 'Grave fear on abortion', build: () => ({ ...INIT_PENAL }) },
  { id: 'minor17', label: '17-year-old minor', build: () => ({ ...INIT_PENAL, age: 17, exemptingFactors: [] }) },
  {
    id: 'minor15',
    label: '15-year-old minor',
    build: () => ({ ...INIT_PENAL, age: 15, delictKey: 'apostasyHeresyOrSchism', exemptingFactors: [] }),
  },
  {
    id: 'consecration',
    label: 'Consecration without mandate',
    build: () => ({
      ...INIT_PENAL,
      age: 55,
      delictKey: 'consecrationOfBishopWithoutMandate',
      exemptingFactors: [],
      penitentInDangerOfDeath: true,
      prescriptionCategory: 'standardThreeYear',
    }),
  },
  {
    id: 'c1398_clock',
    label: 'Minor abuse 20-year prescription',
    build: () => ({
      ...INIT_PENAL,
      age: 42,
      delictKey: 'offenseAgainstSixthCommandmentWithMinor',
      exemptingFactors: [],
      prescriptionCategory: 'twentyYearMinorAbuse',
      offenseEndYear: 2005,
      hasMinorVictimBirthYear: true,
      minorVictimBirthYear: 1995,
      currentYear: 2030,
      citedOrExtraJudicialNotified: false,
      proceduralSuspensionYears: 0,
      ddfDerogatedPrescription: false,
    }),
  },
  {
    id: 'c1376_7yr',
    label: 'Unlawful alienation 7-year prescription',
    build: () => ({
      ...INIT_PENAL,
      age: 48,
      delictKey: 'obstinateRejectionOfDefinitiveDoctrine',
      exemptingFactors: [],
      prescriptionCategory: 'sevenYear',
      sevenYearCanon: 'c1376',
      offenseEndYear: 2020,
      currentYear: 2026,
      citedOrExtraJudicialNotified: false,
      proceduralSuspensionYears: 0,
      ddfDerogatedPrescription: false,
    }),
  },
]

const ALIENATION_EXAMPLES: { id: string; label: string; build: () => AlienationSimInput }[] = [
  { id: 'above_max', label: 'Above maximum sum & related buyer', build: () => ({ ...INIT_ALIENATION }) },
  {
    id: 'ex_voto',
    label: 'Low-value ex-voto',
    build: () => ({
      ...INIT_ALIENATION,
      assetValue: 10_000,
      assetNature: 'exVotoGift',
      hasHolySeePermission: false,
      buyerRelation: 'unrelated',
    }),
  },
  {
    id: 'divisible',
    label: 'Undisclosed divisible sale',
    build: () => ({
      ...INIT_ALIENATION,
      assetValue: 2_000_000,
      isDivisibleAsset: true,
      hasPreviouslyAlienatedParts: true,
      previousAlienatedValue: 3_500_000,
      priorAlienatedPartsDisclosed: false,
      buyerRelation: 'unrelated',
    }),
  },
  {
    id: 'no_appraisal',
    label: 'Missing expert appraisal',
    build: () => ({
      ...INIT_ALIENATION,
      assetValue: 1_200_000,
      hasWrittenExpertAppraisal: false,
      buyerRelation: 'unrelated',
    }),
  },
  {
    id: 'private_jp',
    label: 'Private juridic person',
    build: () => ({ ...INIT_ALIENATION, isPublicJuridicPerson: false }),
  },
]

const PROCESSES_EXAMPLES: { id: string; label: string; build: () => ProcessesSimInput }[] = [
  { id: 'brevior', label: 'Processus brevior & Prima Sedes', build: () => ({ ...INIT_PROCESSES }) },
  {
    id: 'remit',
    label: 'Brevior lacking moral certitude',
    build: () => ({ ...INIT_PROCESSES, moralCertitudeAttained: false }),
  },
  {
    id: 'unilateral',
    label: 'Brevior unilateral petition',
    build: () => ({ ...INIT_PROCESSES, bothSpousesConsent: false }),
  },
  {
    id: 'ordinary',
    label: 'Ordinary first affirmative',
    build: () => ({
      ...INIT_PROCESSES,
      processTrack: 'ordinary',
      decidingAuthority: 'collegiateTribunal',
      usefulDaysSincePublication: 20,
      appealFiledInTime: false,
      respondentStatus: 'ordinarySubject',
      tribunalTier: 'firstInstance',
    }),
  },
  {
    id: 'defender',
    label: 'Uncited Defender of the Bond',
    build: () => ({ ...INIT_PROCESSES, defenderOfBondCitedOrIntervened: false }),
  },
]

const PARTICULAR_LAW_EXAMPLES: {
  id: string
  label: string
  build: () => ParticularLawSimInput
}[] = [
  { id: 'assumption_sat', label: 'Assumption Sat (USCCB)', build: () => ({ ...INIT_PARTICULAR_LAW }) },
  {
    id: 'cccb_aug15_tue',
    label: 'Aug 15 Tue & 17M/16F (CCCB)',
    build: () => ({
      ...INIT_PARTICULAR_LAW,
      profile: 'cccbCanada',
      feast: 'assumption',
      dayOfWeek: 'tue',
      occasionallyTransferred: false,
      penitentialDay: 'lentenFriday',
      marriageMaleAge: 17,
      marriageFemaleAge: 16,
      marriageHasOrdinaryDispensation: false,
    }),
  },
  {
    id: 'cbcew_epiphany_fri',
    label: 'Epiphany & Fri (CBCEW)',
    build: () => ({
      ...INIT_PARTICULAR_LAW,
      profile: 'cbcewEnglandWales',
      feast: 'epiphany',
      dayOfWeek: 'wed',
      occasionallyTransferred: false,
      penitentialDay: 'nonLentenFriday',
      isSolemnity: false,
      marriageMaleAge: 17,
      marriageFemaleAge: 16,
    }),
  },
  {
    id: 'dbk_kirchenaustritt',
    label: '2012 DBK Kirchenaustritt',
    build: () => ({
      ...INIT_PARTICULAR_LAW,
      profile: 'dbkGermany',
      feast: 'easterMonday',
      dayOfWeek: 'mon',
      occasionallyTransferred: false,
      penitentialDay: 'lentenFriday',
      declaredCivilKirchenaustritt: true,
      internalApostasyHeresySchismIntent: false,
      kirchenaustrittDangerOfDeath: false,
      kirchenaustrittRepentanceBeforeDeath: false,
    }),
  },
  {
    id: 'dec8_transfer',
    label: 'Dec 8 transfer (DDW 51/25)',
    build: () => ({
      ...INIT_PARTICULAR_LAW,
      feast: 'immaculateConception',
      dayOfWeek: 'mon',
      occasionallyTransferred: true,
    }),
  },
  {
    id: 'sst_derog_signatura',
    label: 'SST derogation & Signatura',
    build: () => ({
      ...INIT_PARTICULAR_LAW,
      offenseEndYear: 1985,
      minorVictimBirthYear: 1975,
      currentYear: 2026,
      ddfDerogatedPrescription: true,
      curialMatter: 'administrativeRecourseLegality',
    }),
  },
]

const TIMELINE_EXAMPLES: { id: string; label: string; build: () => CanonicalEventTSM[] }[] = [
  {
    id: 'dismissed_priest',
    label: 'Dismissed priest celibacy trap',
    build: () => [
      { kind: 'receiveBaptism' },
      { kind: 'receiveOrdination', grade: 'priest' },
      { kind: 'dismissFromClericalState' },
    ],
  },
  {
    id: 'midtrial_collapse',
    label: 'Mid-trial prescription collapse',
    build: () => [
      { kind: 'commitDelict', window: { kind: 'threeYr' }, penaltySeverity: 2 },
      { kind: 'advanceYears', n: 2 },
      { kind: 'issueCitation' },
      { kind: 'advanceYears', n: 5 },
    ],
  },
  {
    id: 'vacancy_brevior',
    label: 'Sede vacante brevior deadlock',
    build: () => [
      { kind: 'seeFallsVacant' },
      { kind: 'electDiocesanAdmin' },
      { kind: 'fileJointBreviorPetition' },
      { kind: 'attemptBreviorSentence' },
    ],
  },
  {
    id: 'danger_remission',
    label: 'Danger-of-death remission & recourse',
    build: () => [
      { kind: 'incurReservedExcommunication' },
      { kind: 'enterDangerOfDeath' },
      { kind: 'priestAbsolveInDangerOfDeath' },
    ],
  },
  {
    id: 'ratum_lex_mitior',
    label: 'Ratum et consummatum & Lex mitior',
    build: () => [
      { kind: 'receiveBaptism' },
      { kind: 'contractValidMarriage', consummated: true },
      { kind: 'papalDissolveNonConsummated' },
      { kind: 'commitDelict', window: { kind: 'sevenYr' }, penaltySeverity: 5 },
      { kind: 'amendPenalLaw', newSeverity: 9 },
      { kind: 'amendPenalLaw', newSeverity: 2 },
    ],
  },
]

const OPEN_TEXTURE_EXAMPLES: { id: string; label: string; build: () => OpenTextureSimInput }[] = [
  {
    id: 'ot_marriage_single_pivot',
    label: 'Matrimony: sole c. 1095 n. 2° pivot',
    build: () => ({ ...INIT_OPEN_TEXTURE }),
  },
  {
    id: 'ot_marriage_prior_bond',
    label: 'Matrimony: prior bond overrides open texture',
    build: () => ({
      ...INIT_OPEN_TEXTURE,
      subDomain: 'marriage',
      marriage: {
        hasPriorBond: true,
        hasPerpetualImpotence: false,
        hasUndispensedConsanguinity: false,
        formSatisfied: true,
        lackOfDiscretion: 'openPrudential',
        psychicIncapacity: 'openPrudential',
        graveFear: 'openPrudential',
        simulation: 'openPrudential',
      },
    }),
  },
  {
    id: 'ot_marriage_two_pivots',
    label: 'Matrimony: two open veto pivots',
    build: () => ({
      ...INIT_OPEN_TEXTURE,
      subDomain: 'marriage',
      marriage: {
        ...INIT_OPEN_TEXTURE.marriage,
        lackOfDiscretion: 'openPrudential',
        graveFear: 'openPrudential',
      },
    }),
  },
  {
    id: 'ot_penal_minor',
    label: 'Penal: minor < 18 blocks latae despite open texture',
    build: () => ({
      ...INIT_OPEN_TEXTURE,
      subDomain: 'penal',
      penal: {
        isCatholic: true,
        age: 17,
        isLataeDelict: true,
        hasDolus: 'openPrudential',
        actedUnderGraveFear: 'openPrudential',
        imperfectUseOfReason: 'openPrudential',
      },
    }),
  },
  {
    id: 'ot_penal_fear_pivot',
    label: 'Penal: adult disputed grave fear pivot',
    build: () => ({
      ...INIT_OPEN_TEXTURE,
      subDomain: 'penal',
    }),
  },
  {
    id: 'ot_alienation_open_cause',
    label: 'Alienation: settled validity, open just cause',
    build: () => ({
      ...INIT_OPEN_TEXTURE,
      subDomain: 'alienation',
    }),
  },
  {
    id: 'ot_rota_c1095',
    label: 'Rota: c. 1095 incapacity',
    build: () => ({
      ...INIT_OPEN_TEXTURE,
      subDomain: 'marriage',
      marriage: {
        ...INIT_OPEN_TEXTURE.marriage,
        lackOfDiscretion: 'openPrudential',
        rota: {
          ...INIT_ROTA_EVIDENCE,
          enabled: true,
          certitudeDegree: 'moralCertitude',
          impairmentKind: 'trueIncapacity',
          affectsCriticalDiscretion: true,
        },
      },
    }),
  },
  {
    id: 'ot_rota_difficulty',
    label: 'Rota: JPII mere difficulty',
    build: () => ({
      ...INIT_OPEN_TEXTURE,
      subDomain: 'marriage',
      marriage: {
        ...INIT_OPEN_TEXTURE.marriage,
        lackOfDiscretion: 'openPrudential',
        rota: {
          ...INIT_ROTA_EVIDENCE,
          enabled: true,
          certitudeDegree: 'moralCertitude',
          impairmentKind: 'mereDifficulty',
          affectsCriticalDiscretion: true,
        },
      },
    }),
  },
  {
    id: 'ot_rota_preponderance',
    label: 'Rota: c. 1101 preponderance',
    build: () => ({
      ...INIT_OPEN_TEXTURE,
      subDomain: 'marriage',
      marriage: {
        ...INIT_OPEN_TEXTURE.marriage,
        lackOfDiscretion: 'knownFalse',
        simulation: 'openPrudential',
        rota: {
          ...INIT_ROTA_EVIDENCE,
          enabled: true,
          certitudeDegree: 'preponderanceOfEvidence',
          positiveActOfWill: true,
          excludedEssentialElement: 'bonumSacramenti',
          hasCausaSimulandi: true,
          hasExtrajudicialConfession: true,
        },
      },
    }),
  },
]

const CONCLAVE_EASTERN_EXAMPLES: {
  id: string
  label: string
  build: () => ConclaveEasternSimInput
}[] = [
  {
    id: 'ce_age80',
    label: 'Age 79→80 boundary',
    build: () => ({
      ...INIT_CONCLAVE_EASTERN,
      subMode: 'conclave',
      conclave: {
        ...INIT_CONCLAVE_EASTERN.conclave,
        cardinalAgeOnVacancyDay: 79,
        cardinalTurns80BeforeConclave: true,
        daysVacancyToConclave: 10,
        allElectorsPresent: true,
        conclaveRegime: 'post2013_normasNonnullas',
        ballotNumber: 5,
        runoffActive: false,
        runoffCandidatesWhoAreElectors: 0,
        topCandidateVotes: 85,
      },
    }),
  },
  {
    id: 'ce_penitentiary',
    label: 'Major Penitentiary',
    build: () => ({
      ...INIT_CONCLAVE_EASTERN,
      subMode: 'conclave',
      conclave: {
        ...INIT_CONCLAVE_EASTERN.conclave,
        apostolicSeeVacant: true,
        ecumenicalCouncilInSession: true,
        curialOffice: 'majorPenitentiary',
        attemptingPapalInnovation: true,
        penitentHasReservedCensure: true,
        internalForumPenitentiaryReq: true,
        daysVacancyToConclave: 16,
        ballotNumber: 2,
        runoffActive: false,
        runoffCandidatesWhoAreElectors: 0,
        topCandidateVotes: 55,
      },
    }),
  },
  {
    id: 'ce_runoff_2007',
    label: '2007 runoff 60/118',
    build: () => ({
      ...INIT_CONCLAVE_EASTERN,
      subMode: 'conclave',
      conclave: {
        ...INIT_CONCLAVE_EASTERN.conclave,
        conclaveRegime: 'post2007_benedictXVI',
        daysVacancyToConclave: 15,
        ballotNumber: 34,
        electorsPresent: 120,
        runoffActive: true,
        runoffCandidatesWhoAreElectors: 2,
        votedForSimpleMajorityMode: true,
        topCandidateVotes: 60,
      },
    }),
  },
  {
    id: 'ce_nonbishop',
    label: 'Non-bishop elect',
    build: () => ({
      ...INIT_CONCLAVE_EASTERN,
      subMode: 'conclave',
      conclave: {
        ...INIT_CONCLAVE_EASTERN.conclave,
        conclaveRegime: 'post2013_normasNonnullas',
        daysVacancyToConclave: 15,
        ballotNumber: 5,
        electorsPresent: 120,
        runoffActive: false,
        runoffCandidatesWhoAreElectors: 0,
        topCandidateVotes: 85,
        candidateIsBaptizedMale: true,
        candidateIsAlreadyBishop: false,
        candidateAcceptedElection: true,
        consecrationConferredAfterAccept: false,
      },
    }),
  },
  {
    id: 'ce_eastern_split',
    label: 'Patriarchal autonomy',
    build: () => ({
      ...INIT_CONCLAVE_EASTERN,
      subMode: 'eastern',
    }),
  },
  {
    id: 'ce_eastern_diaspora',
    label: 'Diaspora convergence',
    build: () => ({
      ...INIT_CONCLAVE_EASTERN,
      subMode: 'eastern',
      eastern: {
        ...INIT_CONCLAVE_EASTERN.eastern,
        insidePatriarchalTerritory: false,
        hasPatriarchFullSynod: true,
        hasApostolicSeeConsent: false,
      },
    }),
  },
  {
    id: 'ce_eastern_fullsynod',
    label: '$7M+ Full Synod',
    build: () => ({
      ...INIT_CONCLAVE_EASTERN,
      subMode: 'eastern',
      eastern: {
        ...INIT_CONCLAVE_EASTERN.eastern,
        assetValueUsd: 7_000_001,
        hasPatriarchFullSynod: true,
        hasApostolicSeeConsent: false,
      },
    }),
  },
]

// ── Clean Plain-English Form Row Helpers ─────────────────────────────────────

const InputRow: React.FC<{ label: string; children: React.ReactNode }> = ({ label, children }) => (
  <div className="flex flex-wrap items-center justify-between gap-2 py-1 text-[14.5px]">
    <span style={{ color: 'var(--ink)' }}>{label}</span>
    <div className="shrink-0">{children}</div>
  </div>
)

const CheckRow: React.FC<{
  checked: boolean
  onChange: (checked: boolean) => void
  label: string
}> = ({ checked, onChange, label }) => (
  <label className="check-row text-[14.5px]">
    <input type="checkbox" checked={checked} onChange={(e) => onChange(e.target.checked)} />
    <span style={{ fontWeight: checked ? 700 : 400, color: 'var(--ink)' }}>{label}</span>
  </label>
)

// ── Main Calculator Workbench ────────────────────────────────────────────────

export const CalculatorWorkbench: React.FC<CalculatorWorkbenchProps> = ({
  domain,
  onDomainChange,
  onJumpToTheorem,
}) => {
  const [marriage, setMarriage] = useState<MarriageSimInput>(INIT_MARRIAGE)
  const [remedies, setRemedies] = useState<RemediesSimInput>(INIT_REMEDIES)
  const [sacrament, setSacrament] = useState<SacramentSimInput>(INIT_SACRAMENT)
  const [penal, setPenal] = useState<PenalSimInput>(INIT_PENAL)
  const [governance, setGovernance] = useState<GovernanceSimInput>(INIT_GOVERNANCE)
  const [alienation, setAlienation] = useState<AlienationSimInput>(INIT_ALIENATION)
  const [processes, setProcesses] = useState<ProcessesSimInput>(INIT_PROCESSES)
  const [particularLaw, setParticularLaw] = useState<ParticularLawSimInput>(INIT_PARTICULAR_LAW)
  const [particularSubMode, setParticularSubMode] = useState<ParticularSubMode>('conferences')
  const [gregorianCal, setGregorianCal] = useState<GregorianCalendarSimInput>(INIT_GREGORIAN_CAL)
  const [velm, setVelm] = useState<VelmSimInput>(INIT_VELM)
  const [timelineEvents, setTimelineEvents] = useState<CanonicalEventTSM[]>(INIT_TIMELINE)
  const [openTexture, setOpenTexture] = useState<OpenTextureSimInput>(INIT_OPEN_TEXTURE)
  const [openTextureViewMode, setOpenTextureViewMode] = useState<'evaluator' | 'benchmark'>('evaluator')
  const [sacramentsViewMode, setSacramentsViewMode] = useState<'lab' | 'comparative'>('lab')
  const [alienationViewMode, setAlienationViewMode] = useState<'alienation' | 'comparative'>('alienation')
  const [conclaveEastern, setConclaveEastern] =
    useState<ConclaveEasternSimInput>(INIT_CONCLAVE_EASTERN)
  const [activeExample, setActiveExample] = useState<string>('cousins')

  // Progressive disclosure state (auto-opened when a preset activates secondary options)
  const [otherImpsOpen, setOtherImpsOpen] = useState<boolean>(false)
  const [consentOpen, setConsentOpen] = useState<boolean>(false)
  const [penalFactorsOpen, setPenalFactorsOpen] = useState<boolean>(true)
  const [penalRemissionOpen, setPenalRemissionOpen] = useState<boolean>(false)
  const [penalPrescriptionOpen, setPenalPrescriptionOpen] = useState<boolean>(true)
  const [alienAdvancedOpen, setAlienAdvancedOpen] = useState<boolean>(false)

  const marriageRes = useMemo(() => evaluateMarriageSim(marriage), [marriage])
  const remediesRes = useMemo(() => evaluateRemediesSim(remedies), [remedies])
  const sacramentRes = useMemo(() => evaluateSacramentSim(sacrament), [sacrament])
  const penalRes = useMemo(() => evaluatePenalSim(penal), [penal])
  const governanceRes = useMemo(() => evaluateGovernanceSim(governance), [governance])
  const alienationRes = useMemo(() => evaluateAlienationSim(alienation), [alienation])
  const processesRes = useMemo(() => evaluateProcessesSim(processes), [processes])
  const particularLawRes = useMemo(() => evaluateParticularLawSim(particularLaw), [particularLaw])
  const gregorianCalRes = useMemo(() => evaluateGregorianCalendarSim(gregorianCal), [gregorianCal])
  const velmRes = useMemo(() => evaluateVelmSim(velm), [velm])
  const timelineRes = useMemo(() => evaluateTimelineSim(timelineEvents), [timelineEvents])
  const openTextureRes = useMemo(() => evaluateOpenTextureSim(openTexture), [openTexture])
  const conclaveRes = useMemo(
    () => evaluateConclaveSim(conclaveEastern.conclave),
    [conclaveEastern.conclave]
  )
  const easternRes = useMemo(
    () => evaluateEasternAutonomySim(conclaveEastern.eastern),
    [conclaveEastern.eastern]
  )

  const otherImpActiveCount =
    (marriage.party1.clericalState !== 'lay' ? 1 : 0) +
    (marriage.party2.clericalState !== 'lay' ? 1 : 0) +
    (marriage.party1.hasPerpetualPontificalVow || marriage.party2.hasPerpetualPontificalVow ? 1 : 0) +
    (marriage.hasPerpetualDiocesanVow ? 1 : 0) +
    (marriage.isAbductedOrDetained ? 1 : 0) +
    (marriage.crime !== 'none' ? 1 : 0) +
    (marriage.affinity.enabled ? 1 : 0) +
    (marriage.hasPublicProprietyFirstDegreeDirect ? 1 : 0) +
    (marriage.legalRelationship.enabled ? 1 : 0)

  const consentActiveCount =
    marriage.consentDefects.length +
    (marriage.condition !== 'none' ? 1 : 0) +
    (!marriage.party1.hasUseOfReason || !marriage.party2.hasUseOfReason ? 1 : 0)

  const penalFactorsCount = penal.exemptingFactors.length + penal.mitigatingFactors.length

  const applyExample = (id: string) => {
    setActiveExample(id)
    if (domain === 'matrimony') {
      const ex = MARRIAGE_EXAMPLES.find((e) => e.id === id)
      if (ex) {
        const next = ex.build()
        setMarriage(next)
        const hasOther =
          next.party1.clericalState !== 'lay' ||
          next.party2.clericalState !== 'lay' ||
          next.party1.hasPerpetualPontificalVow ||
          next.party2.hasPerpetualPontificalVow ||
          next.hasPerpetualDiocesanVow ||
          next.isAbductedOrDetained ||
          next.crime !== 'none' ||
          next.affinity.enabled ||
          next.hasPublicProprietyFirstDegreeDirect ||
          next.legalRelationship.enabled
        setOtherImpsOpen(hasOther)
        setConsentOpen(next.consentDefects.length > 0 || next.condition !== 'none')
      }
    } else if (domain === 'remedies') {
      const ex = REMEDIES_EXAMPLES.find((e) => e.id === id)
      if (ex) setRemedies(ex.build())
    } else if (domain === 'sacraments') {
      const ex = SACRAMENT_EXAMPLES.find((e) => e.id === id)
      if (ex) setSacrament(ex.build())
    } else if (domain === 'penal') {
      const ex = PENAL_EXAMPLES.find((e) => e.id === id)
      if (ex) {
        const next = ex.build()
        setPenal(next)
        if (next.exemptingFactors.length > 0 || next.mitigatingFactors.length > 0) {
          setPenalFactorsOpen(true)
        }
        if (id === 'c1398_clock' || id === 'c1376_7yr') {
          setPenalPrescriptionOpen(true)
        }
      }
    } else if (domain === 'governance') {
      const ex = GOVERNANCE_EXAMPLES.find((e) => e.id === id)
      if (ex) setGovernance(ex.build())
    } else if (domain === 'alienation') {
      const ex = ALIENATION_EXAMPLES.find((e) => e.id === id)
      if (ex) {
        const next = ex.build()
        setAlienation(next)
        setAlienAdvancedOpen(next.isDivisibleAsset || !next.hasJustCause || !next.hasWrittenExpertAppraisal)
      }
    } else if (domain === 'processes') {
      const ex = PROCESSES_EXAMPLES.find((e) => e.id === id)
      if (ex) setProcesses(ex.build())
    } else if (domain === 'particularLaw') {
      if (particularSubMode === 'calendar') {
        const ex = GREGORIAN_CALENDAR_EXAMPLES.find((e) => e.id === id)
        if (ex) setGregorianCal(ex.build())
      } else if (particularSubMode === 'velm') {
        const ex = VELM_EXAMPLES.find((e) => e.id === id)
        if (ex) setVelm(ex.build())
      } else {
        const ex = PARTICULAR_LAW_EXAMPLES.find((e) => e.id === id)
        if (ex) setParticularLaw(ex.build())
      }
    } else if (domain === 'timeline') {
      const ex = TIMELINE_EXAMPLES.find((e) => e.id === id)
      if (ex) setTimelineEvents(ex.build())
    } else if (domain === 'openTexture') {
      const ex = OPEN_TEXTURE_EXAMPLES.find((e) => e.id === id)
      if (ex) setOpenTexture(ex.build())
    } else {
      const ex = CONCLAVE_EASTERN_EXAMPLES.find((e) => e.id === id)
      if (ex) setConclaveEastern(ex.build())
    }
  }

  const handleReset = () => {
    setActiveExample('')
    if (domain === 'matrimony') {
      setMarriage(INIT_MARRIAGE)
      setOtherImpsOpen(false)
      setConsentOpen(false)
    }
    if (domain === 'remedies') setRemedies(INIT_REMEDIES)
    if (domain === 'sacraments') setSacrament(INIT_SACRAMENT)
    if (domain === 'penal') setPenal(INIT_PENAL)
    if (domain === 'governance') setGovernance(INIT_GOVERNANCE)
    if (domain === 'alienation') {
      setAlienation(INIT_ALIENATION)
      setAlienAdvancedOpen(false)
    }
    if (domain === 'processes') setProcesses(INIT_PROCESSES)
    if (domain === 'particularLaw') {
      if (particularSubMode === 'calendar') setGregorianCal(INIT_GREGORIAN_CAL)
      else if (particularSubMode === 'velm') setVelm(INIT_VELM)
      else setParticularLaw(INIT_PARTICULAR_LAW)
    }
    if (domain === 'timeline') setTimelineEvents(INIT_TIMELINE)
    if (domain === 'openTexture') setOpenTexture(INIT_OPEN_TEXTURE)
    if (domain === 'conclaveEastern') setConclaveEastern(INIT_CONCLAVE_EASTERN)
  }

  const domainExamples =
    domain === 'matrimony'
      ? MARRIAGE_EXAMPLES
      : domain === 'remedies'
        ? REMEDIES_EXAMPLES
        : domain === 'sacraments'
          ? SACRAMENT_EXAMPLES
          : domain === 'penal'
            ? PENAL_EXAMPLES
            : domain === 'governance'
              ? GOVERNANCE_EXAMPLES
              : domain === 'alienation'
                ? ALIENATION_EXAMPLES
                : domain === 'processes'
                  ? PROCESSES_EXAMPLES
                  : domain === 'particularLaw'
                    ? particularSubMode === 'calendar'
                      ? GREGORIAN_CALENDAR_EXAMPLES
                      : particularSubMode === 'velm'
                        ? VELM_EXAMPLES
                        : PARTICULAR_LAW_EXAMPLES
                    : domain === 'timeline'
                      ? TIMELINE_EXAMPLES
                      : domain === 'openTexture'
                        ? OPEN_TEXTURE_EXAMPLES
                        : CONCLAVE_EASTERN_EXAMPLES

  // Split compound ruling strings ("Status — qualifier" or "Status (qualifier)") so pillbox text stays tight
  const splitRuling = (raw: string): { value: string; detail?: string } => {
    const dashIdx = raw.indexOf(' — ')
    if (dashIdx !== -1) {
      return { value: raw.slice(0, dashIdx), detail: raw.slice(dashIdx + 3) }
    }
    const parenMatch = raw.match(/^([^(;]+?)\s*\(([^)]+)\)(?:;\s*(.+))?$/)
    if (parenMatch) {
      const value = parenMatch[1].trim()
      const detail = parenMatch[3] ? `${parenMatch[2]}; ${parenMatch[3]}` : parenMatch[2]
      return { value, detail }
    }
    const semiIdx = raw.indexOf('; ')
    if (semiIdx !== -1) {
      return { value: raw.slice(0, semiIdx), detail: raw.slice(semiIdx + 2) }
    }
    return { value: raw }
  }

  // Build domain-specific verdict table rows + plain-English ruling hint + derivation + Lean snippet
  let verdicts: VerdictCell[] = []
  let plainSummary = ''
  let derivation = marriageRes.derivation
  let leanSnippet = marriageRes.leanSnippet

  if (domain === 'matrimony') {
    verdicts = [
      {
        label: 'Validity',
        value: marriageRes.outcome.validity === 'valid' ? 'Valid' : 'Invalid',
        canon: 'cc. 1055–1165',
        tone: marriageRes.outcome.validity === 'valid' ? 'pass' : 'fail',
      },
      {
        label: 'Liceity',
        value: marriageRes.outcome.liceity === 'licit' ? 'Licit' : 'Illicit',
        canon: 'cc. 1071, 1124',
        tone:
          marriageRes.outcome.validity === 'invalid'
            ? 'fail'
            : marriageRes.outcome.liceity === 'licit'
              ? 'pass'
              : 'warn',
      },
      {
        label: 'Sacramentality',
        value:
          marriageRes.outcome.validity === 'invalid'
            ? 'Not sacramental'
            : marriageRes.isSacramental
              ? 'Sacramental'
              : 'Natural',
        detail:
          marriageRes.outcome.validity === 'invalid'
            ? 'invalid marriage'
            : marriageRes.isSacramental
              ? undefined
              : 'non-sacramental',
        canon: 'c. 1055 §2',
        tone: marriageRes.outcome.validity === 'valid' && marriageRes.isSacramental ? 'pass' : 'neutral',
      },
      {
        label: 'Canonical Form',
        value: marriageRes.boundByCanonicalForm ? 'Bound' : 'Exempt',
        detail: marriageRes.boundByCanonicalForm ? 'canonical form required' : 'not bound by form',
        canon: 'c. 1117',
        tone: 'neutral',
      },
    ]

    const undisp = marriageRes.activeImpediments.filter((i) => !i.dispensationValid)
    const firstFail = marriageRes.derivation.find((d) => d.status === 'FAIL')
    const firstIllicit = marriageRes.derivation.find((d) => d.status === 'ILLICIT')
    if (marriageRes.outcome.validity === 'valid') {
      if (marriageRes.outcome.liceity === 'licit') {
        plainSummary = marriageRes.isSacramental
          ? 'Valid, licit, and sacramental marriage: all impediments are absent or validly dispensed, consent is intact, and canonical form is satisfied. Toggle an impediment, consent defect, or non-canonical form on the left to test invalidation.'
          : 'Valid and licit natural marriage (non-sacramental per c. 1055 §2 because at least one spouse is unbaptized). Change both parties to baptized on the left to observe sacramentality.'
      } else {
        plainSummary = `Valid yet illicit marriage: ${firstIllicit?.detail ?? 'a liceity norm is unmet'} (${firstIllicit?.canon ?? 'Book IV'}). Satisfy that condition on the left to make the marriage licit.`
      }
    } else if (undisp.length > 0 && !undisp[0].neverDispensable) {
      plainSummary = `Invalid: ${undisp[0].label} (${undisp[0].canon}) is active and not validly dispensed. Check "Dispense …" under Dispensation on the left with a competent authority (${undisp[0].reservedToApostolicSee ? 'Apostolic See' : 'Local Ordinary'}) to test validity.`
    } else if (undisp.length > 0 && undisp[0].neverDispensable) {
      plainSummary = `Invalid and undispensable: ${undisp[0].label} (${undisp[0].canon}) cannot be dispensed by any authority—not even the Apostolic See in danger of death. Remove the impediment on the left to test a valid case.`
    } else {
      plainSummary = `Invalid marriage: ${firstFail?.detail ?? 'an essential requirement is missing'} (${firstFail?.canon ?? 'Book IV'}). Adjust the corresponding control on the left to resolve this ground.`
    }
    derivation = marriageRes.derivation
    leanSnippet = marriageRes.leanSnippet
  } else if (domain === 'remedies') {
    const diss = splitRuling(remediesRes.dissolutionLabel)
    const san = splitRuling(remediesRes.sanationLabel)
    verdicts = [
      {
        label: 'Bond Classification',
        value: remediesRes.isRatumEtConsummatum
          ? 'Ratum et consummatum'
          : remediesRes.isRatified
            ? 'Ratified'
            : 'Natural',
        detail: remediesRes.isRatumEtConsummatum
          ? undefined
          : remediesRes.isRatified
            ? 'not consummated'
            : 'non-sacramental',
        canon: 'cc. 1061 §1, 1141',
        tone: remediesRes.isRatumEtConsummatum ? 'warn' : 'neutral',
      },
      {
        label: 'Dissolution',
        value: diss.value,
        detail: diss.detail,
        canon: remediesRes.dissolutionCanon,
        tone: remediesRes.canDissolve ? 'pass' : 'fail',
      },
      {
        label: 'Radical Sanation',
        value: san.value,
        detail: san.detail,
        canon: remediesRes.sanationCanon,
        tone:
          remediesRes.sanationOutcome.validity === 'invalid'
            ? 'fail'
            : remediesRes.sanationOutcome.liceity === 'licit'
              ? 'pass'
              : 'warn',
      },
    ]
    plainSummary = remediesRes.isRatumEtConsummatum
      ? remediesRes.canDissolve
        ? 'Ratum et consummatum marriage dissolved solely by the natural death of a spouse (c. 1141). Switch mechanism to any human power to verify absolute indissolubility.'
        : 'Ratum et consummatum bond cannot be dissolved by any human power—not even the Roman Pontiff (c. 1141). Only natural death dissolves this bond.'
      : remediesRes.canDissolve
        ? `Dissolution holds: ${remediesRes.dissolutionLabel}. Radical sanation: ${remediesRes.sanationLabel}. Adjust baptism, consummation, authority, or consent history on the left to test boundaries.`
        : `Dissolution barred: ${remediesRes.dissolutionLabel}. Radical sanation: ${remediesRes.sanationLabel}. Change the mechanism preconditions or authority on the left to satisfy the canon.`
    derivation = remediesRes.derivation
    leanSnippet = remediesRes.leanSnippet
  } else if (domain === 'sacraments') {
    verdicts = [
      {
        label: 'Validity',
        value: sacramentRes.outcome.validity === 'valid' ? 'Valid' : 'Invalid',
        canon: 'c. 841',
        tone: sacramentRes.outcome.validity === 'valid' ? 'pass' : 'fail',
      },
      {
        label: 'Liceity',
        value: sacramentRes.outcome.liceity === 'licit' ? 'Licit' : 'Illicit',
        canon: 'cc. 840–1055',
        tone:
          sacramentRes.outcome.validity === 'invalid'
            ? 'fail'
            : sacramentRes.outcome.liceity === 'licit'
              ? 'pass'
              : 'warn',
      },
      {
        label: 'Sacramental Character',
        value: sacramentRes.imprintsCharacter ? 'Indelible' : 'Repeatable',
        detail: sacramentRes.imprintsCharacter ? 'non-repeatable' : undefined,
        canon: 'c. 845 §1',
        tone: 'neutral',
      },
    ]
    const firstFail = sacramentRes.derivation.find((d) => d.status === 'FAIL')
    const firstIllicit = sacramentRes.derivation.find((d) => d.status === 'ILLICIT')
    if (sacramentRes.outcome.validity === 'valid' && sacramentRes.outcome.liceity === 'licit') {
      plainSummary = `Valid and licit celebration of ${sacrament.sacrament}: all validity and liceity norms hold. Toggle a censure, mandate, or matter/form option on the left to test valid-yet-illicit or invalid outcomes.`
    } else if (sacramentRes.outcome.validity === 'valid') {
      plainSummary = `Valid yet illicit: the sacrament truly takes effect, but ${firstIllicit?.detail ?? 'a disciplinary norm was violated'} (${firstIllicit?.canon ?? 'Book IV'}). Adjust that option on the left to make it licit.`
    } else {
      plainSummary = `Invalid sacrament: ${firstFail?.detail ?? 'an essential element is absent'} (${firstFail?.canon ?? 'Book IV'}). Change the minister, recipient, or matter/form on the left to satisfy validity.`
    }
    derivation = sacramentRes.derivation
    leanSnippet = sacramentRes.leanSnippet
  } else if (domain === 'penal') {
    verdicts = [
      {
        label: 'Penalty',
        value:
          penalRes.outcomeKind === 'incurredLataeSententiae'
            ? 'Incurred'
            : penalRes.outcomeKind === 'lataeSententiaeShielded'
              ? 'Shielded'
              : penalRes.outcomeKind.startsWith('noPenalty')
                ? 'No penalty'
                : penalRes.outcomeKind === 'mitigatedFerendaeSententiae'
                  ? 'Mitigated'
                  : 'Imposable',
        detail:
          penalRes.outcomeKind === 'incurredLataeSententiae'
            ? 'latae sententiae'
            : penalRes.outcomeKind === 'lataeSententiaeShielded'
              ? 'latae sententiae blocked'
              : penalRes.outcomeKind.startsWith('noPenalty')
                ? undefined
                : 'ferendae sententiae',
        canon:
          penalRes.outcomeKind === 'lataeSententiaeShielded'
            ? `${penalRes.delict.canon}; c. 1324 §3`
            : penalRes.delict.canon,
        tone:
          penalRes.outcomeKind === 'incurredLataeSententiae'
            ? 'fail'
            : penalRes.outcomeKind.startsWith('noPenalty')
              ? 'pass'
              : 'warn',
      },
      {
        label: 'Censure Remission',
        value:
          penalRes.remission.outcome === 'remittedNoRecourse'
            ? 'Remitted'
            : penalRes.remission.outcome === 'remittedWithRecourseRequired'
              ? 'Remitted'
              : 'Cannot remit',
        detail:
          penalRes.remission.outcome === 'remittedNoRecourse'
            ? 'no recourse required'
            : penalRes.remission.outcome === 'remittedWithRecourseRequired'
              ? 'recourse required'
              : undefined,
        canon: penalRes.remission.canon,
        tone:
          penalRes.remission.outcome === 'remittedNoRecourse'
            ? 'pass'
            : penalRes.remission.outcome === 'remittedWithRecourseRequired'
              ? 'warn'
              : 'fail',
      },
      {
        label: 'Criminal Prescription',
        value: penalRes.prescription.isPrescribed ? 'Prescribed' : 'Open',
        detail: penalRes.prescription.isPrescribed
          ? `expired ${penalRes.prescription.expiryYear}`
          : penalRes.prescription.derogatedByDDF
            ? 'DDF derogation'
            : `until ${penalRes.prescription.expiryYear}`,
        canon: '2021 c. 1362',
        tone: penalRes.prescription.isPrescribed
          ? 'fail'
          : penalRes.prescription.derogatedByDDF
            ? 'warn'
            : 'pass',
      },
    ]
    if (penalRes.outcomeKind === 'lataeSententiaeShielded') {
      plainSummary = `Latae sententiae shielded (c. 1324 §3): a mitigating circumstance prevents automatic excommunication/interdict/suspension for ${penalRes.delict.canon}. Criminal prescription (2021 c. 1362): ${penalRes.prescription.headline}.`
    } else if (penalRes.outcomeKind === 'incurredLataeSententiae') {
      plainSummary = `Incurred automatically (latae sententiae): ${penalRes.delict.penaltyLabel} (${penalRes.delict.canon}). Criminal prescription (2021 c. 1362): ${penalRes.prescription.headline}.`
    } else if (penalRes.outcomeKind.startsWith('noPenalty')) {
      plainSummary = `No canonical penalty is incurred (${penalRes.headline}). Criminal prescription (2021 c. 1362): ${penalRes.prescription.headline}.`
    } else {
      plainSummary = `Ferendae sententiae penalty (${penalRes.delict.canon}): not incurred automatically, but imposable by a judge or superior. Criminal prescription (2021 c. 1362): ${penalRes.prescription.headline}.`
    }
    derivation = penalRes.derivation
    leanSnippet = penalRes.leanSnippet
  } else if (domain === 'governance') {
    const sub = splitRuling(governanceRes.subdelegationLabel)
    const sup = splitRuling(governanceRes.supplyLabel)
    const vot = splitRuling(governanceRes.votingLabel)
    verdicts = [
      {
        label: 'Subdelegation',
        value: sub.value,
        detail: sub.detail,
        canon: governanceRes.subdelegationCanon,
        tone: governanceRes.canSubdelegate ? 'pass' : 'fail',
      },
      {
        label: 'Ecclesia Supplet',
        value: sup.value,
        detail: sup.detail,
        canon: governanceRes.supplyCanon,
        tone: governanceRes.churchSupplies ? 'pass' : 'fail',
      },
      {
        label: governance.votingMode === 'election' ? 'Collegial Election' : 'Canonical Postulation',
        value: vot.value,
        detail: vot.detail,
        canon: governanceRes.votingCanon,
        tone: governanceRes.votingPositive ? 'pass' : governanceRes.votingWarn ? 'warn' : 'fail',
      },
    ]
    plainSummary = `Subdelegation: ${governanceRes.subdelegationLabel}. Ecclesia supplet: ${governanceRes.supplyLabel}. ${governance.votingMode === 'election' ? 'Collegial election' : 'Postulation'}: ${governanceRes.votingLabel}. Adjust delegator, supplied target, ballot counts, or postulation supermajority on the left to test boundaries.`
    derivation = governanceRes.derivation
    leanSnippet = governanceRes.leanSnippet
  } else if (domain === 'alienation') {
    verdicts = [
      {
        label: 'Alienation',
        value:
          alienationRes.outcome.validity === 'invalid'
            ? 'Invalid'
            : alienationRes.outcome.liceity === 'licit'
              ? 'Valid & licit'
              : 'Valid yet illicit',
        detail: alienationRes.outcome.validity === 'invalid' ? 'and illicit' : undefined,
        canon: 'cc. 1291–1293',
        tone:
          alienationRes.outcome.validity === 'invalid'
            ? 'fail'
            : alienationRes.outcome.liceity === 'licit'
              ? 'pass'
              : 'warn',
      },
      {
        label: 'Holy See Permission',
        value: alienationRes.requiresHolySee ? 'Required' : 'Not required',
        canon: 'c. 1292 §2',
        tone: alienationRes.requiresHolySee && !alienation.hasHolySeePermission ? 'fail' : 'neutral',
      },
      {
        label: 'Self-Dealing & Kinship',
        value: alienationRes.selfDealingOutcome.liceity === 'licit' ? 'Permitted' : 'Prohibited',
        detail:
          alienationRes.selfDealingOutcome.liceity === 'licit'
            ? undefined
            : 'without written permission',
        canon: 'c. 1298',
        tone: alienationRes.selfDealingOutcome.liceity === 'licit' ? 'pass' : 'warn',
      },
    ]
    const firstFail = alienationRes.derivation.find((d) => d.status === 'FAIL')
    if (!alienationRes.governedByBookV) {
      plainSummary = 'Private juridic person goods are exempt from Book V alienation rules (c. 1257 §2). Check "Public juridic person" on the left to evaluate ecclesiastical goods.'
    } else if (alienationRes.outcome.validity === 'invalid') {
      plainSummary = `Invalid alienation: ${firstFail?.detail ?? 'a required consent/permission is missing'} (${firstFail?.canon ?? 'c. 1292'}). Grant the missing permission or lower the asset value below maxSum on the left to make it valid.`
    } else if (alienationRes.outcome.liceity === 'illicit') {
      plainSummary = 'Valid yet illicit alienation: all c. 1292 validity permissions hold, but just cause or written expert appraisal is missing (c. 1293 §1). Check both under Divisible Asset & Liceity on the left.'
    } else if (alienationRes.selfDealingOutcome.liceity === 'illicit') {
      plainSummary = 'Alienation permissions are valid and licit, but sale/lease to this related buyer is prohibited under c. 1298 without special written permission. Check "Special written permission (c. 1298)" or set degree > 4 on the left.'
    } else {
      plainSummary = 'Valid and licit ecclesiastical alienation with no c. 1298 kinship bar. Raise the value above maxSum, mark as ex-voto, or uncheck Finance Council consent on the left to test invalidation.'
    }
    derivation = alienationRes.derivation
    leanSnippet = alienationRes.leanSnippet
  } else if (domain === 'processes') {
    const mit = splitRuling(processesRes.mitisLabel)
    const frm = splitRuling(processesRes.forumLabel)
    const rec = splitRuling(processesRes.recourseLabel)
    verdicts = [
      {
        label: 'Nullity Process',
        value: mit.value,
        detail: mit.detail,
        canon: processesRes.mitisCanon,
        tone:
          processesRes.mitisStatus === 'affirmativeExecutable'
            ? 'pass'
            : processesRes.mitisStatus === 'remitToOrdinary' || processesRes.mitisStatus === 'pendingAppeal'
              ? 'warn'
              : 'fail',
      },
      {
        label: 'Competent Forum',
        value: frm.value,
        detail: frm.detail,
        canon: processesRes.forumCanon,
        tone: processesRes.forumCompetent ? 'pass' : 'fail',
      },
      {
        label: 'Hierarchical Recourse',
        value: rec.value,
        detail: rec.detail,
        canon: processesRes.recourseCanon,
        tone: processesRes.recourseAdmissible ? 'pass' : 'fail',
      },
    ]
    plainSummary =
      processesRes.mitisStatus === 'affirmativeExecutable'
        ? `Marriage nullity sentence is executable (${processesRes.mitisLabel}), while never passing into res iudicata (c. 1643). Uncheck moral certitude or Defender of the Bond on the left to test remission to ordinary process or act nullity.`
        : `Marriage nullity status: ${processesRes.mitisLabel}. Adjust the track, deciding judge, moral certitude, or Defender of the Bond on the left to test how 2015 Mitis Iudex rules respond.`
    derivation = processesRes.derivation
    leanSnippet = processesRes.leanSnippet
  } else if (domain === 'particularLaw') {
    if (particularSubMode === 'calendar') {
      const confListSummary = gregorianCalRes.conferenceComparison
        .map((c) => `${c.shortName}: ${c.massObligatory ? 'Obligatory' : 'Not obligatory'}`)
        .join(' · ')
      verdicts = [
        {
          label: 'Gregorian Date',
          value: gregorianCalRes.validDate
            ? `${gregorianCalRes.dateFormatted} (${gregorianCalRes.dayOfWeekLabel})`
            : 'Invalid Gregorian date (fallback 2030-12-09)',
          detail: `Easter Sunday ${gregorianCalRes.date.year}: ${gregorianCalRes.easterFormatted} (Meeus/Jones/Butcher computus).`,
          canon: 'Gregorian Computus',
          tone: gregorianCalRes.validDate ? 'neutral' : 'fail',
        },
        {
          label: 'Liturgical Celebration',
          value: gregorianCalRes.celebrationLabel,
          detail: gregorianCalRes.transferredFrom
            ? `Occasionally transferred from ${formatCalendarDate(gregorianCalRes.transferredFrom)} (UNLY n. 60).`
            : gregorianCalRes.isSolemnity
              ? 'Carries Solemnity rank (eligible for c. 1251 Friday abstinence lift).'
              : 'Celebrated on proper liturgical day.',
          canon: 'UNLY nn. 59–61',
          tone: gregorianCalRes.occasionallyTransferred ? 'warn' : 'neutral',
        },
        {
          label: 'UNLY Precedence',
          value: gregorianCalRes.rankLabel,
          canon: 'UNLY Table I–III',
          tone: 'neutral',
        },
        {
          label: `Mass Obligation (${CALENDAR_JURISDICTION_LABELS[gregorianCal.jurisdiction].short})`,
          value: gregorianCalRes.massLabel,
          detail: gregorianCalRes.massDetail,
          canon: gregorianCalRes.occasionallyTransferred ? 'DDW Prot. n. 51/25' : 'CIC c. 1246 §§1–2',
          tone: gregorianCalRes.massObligatory
            ? 'pass'
            : gregorianCalRes.occasionallyTransferred
              ? 'warn'
              : 'neutral',
        },
        {
          label: 'Friday Penance / Fast',
          value: gregorianCalRes.penanceLabel,
          detail: gregorianCalRes.penanceDetail,
          canon: 'CIC cc. 1250–1253',
          tone:
            gregorianCalRes.penanceObligation === 'liftedBySolemnity'
              ? 'neutral'
              : gregorianCalRes.penanceObligation === 'meatAbstinenceOrSubstitutePenance'
                ? 'warn'
                : gregorianCalRes.penanceObligation
                  ? 'pass'
                  : 'neutral',
        },
        {
          label: '5-Conference Mass Parity',
          value: gregorianCalRes.conferencesDivergeMass ? 'Cross-Border Split' : 'All 5 Conferences Agree',
          detail: confListSummary,
          canon: '5 Conferences',
          tone: gregorianCalRes.conferencesDivergeMass ? 'warn' : 'pass',
        },
      ]
      plainSummary = `${gregorianCalRes.dateFormatted} (${gregorianCalRes.dayOfWeekLabel}): ${gregorianCalRes.celebrationLabel}. Mass in ${CALENDAR_JURISDICTION_LABELS[gregorianCal.jurisdiction].short}: ${gregorianCalRes.massLabel}. Penance: ${gregorianCalRes.penanceLabel}.`
      derivation = gregorianCalRes.derivation
      leanSnippet = gregorianCalRes.leanSnippet
    } else if (particularSubMode === 'velm') {
      verdicts = [
        {
          label: 'Title II Accountability',
          value: velmRes.isTitleII ? `Title II Subject (${velmRes.articleCount} Arts.)` : 'Title I Ordinary Scope',
          detail: velmRes.requiresPapalMandateForDDF
            ? 'Prelate (Art. 6 a)): DDF judicial competence requires prior papal mandate (SST Art. 1 §2).'
            : velm.subjectRole === 'layModeratorInternationalAssoc'
              ? 'Added in March 25, 2023 permanent VELM Art. 6 f) (absent in 2019 ad experimentum text).'
              : 'Standard Title I/II accountability tier.',
          canon: velm.edition === 'permanent2023' ? '2023 VELM Arts. 6, 10' : '2019 VELM Art. 6',
          tone: velmRes.isTitleII ? 'pass' : 'neutral',
        },
        {
          label: 'Reporting Duty & Seal',
          value: velmRes.reportingLabel,
          detail: velmRes.reportingDetail,
          canon: '2023 VELM Arts. 3–4, 20',
          tone:
            velmRes.reportingDuty === 'strictlyBarredByInternalForumOrSeal'
              ? 'fail'
              : velmRes.reportingDuty === 'mandatoryReportRequired'
                ? 'pass'
                : 'neutral',
        },
        {
          label: 'Competent Investigator',
          value: velmRes.investigatorLabel,
          canon: '2023 VELM Arts. 8–13',
          tone:
            velmRes.investigator === 'seniorSuffraganByPromotion' ||
            velmRes.investigator === 'dicasteryAppointedPerson'
              ? 'warn'
              : 'neutral',
        },
        {
          label: 'Competent Dicastery',
          value: velmRes.dicasteryLabel,
          canon: 'VELM Art. 7 §1; PE',
          tone: 'neutral',
        },
        {
          label: '4-Instrument Coverage',
          value: velmRes.csamInversionActive
            ? 'Fragmented (CSAM Inclusion Inversion)'
            : velmRes.coverageFragmented
              ? 'Fragmented Across 4 Instruments'
              : velmRes.coveredVelm2023
                ? 'Uniformly Covered'
                : 'Outside All 4 Instruments',
          detail: velmRes.coverageSummary,
          canon: 'VELM × SST × CIC × CCEO',
          tone: velmRes.coverageFragmented ? 'warn' : velmRes.coveredVelm2023 ? 'pass' : 'neutral',
        },
        {
          label: 'Prescription & Sanctions',
          value: velmRes.prescriptionLabel,
          detail: `${velmRes.prescriptionDetail} Clerical dismissal eligible: ${velmRes.canDismissFromClericalState ? 'Yes' : 'No (lay/non-clerical role)'}.`,
          canon: velmRes.coveredSST2021 ? 'SST Art. 8 §2' : velmRes.isClerical ? 'CIC c. 1362 §1' : 'CIC c. 1398 §2; c. 1453 §7',
          tone: velmRes.prescriptionTone,
        },
        {
          label: 'Investigation Timeline',
          value: velmRes.timelineLabel,
          detail: velmRes.timelineDetail,
          canon: velm.edition === 'permanent2023' ? '2023 Arts. 11 §2, 15' : '2019 Arts. 10 §2, 14',
          tone: velmRes.timely ? 'pass' : 'fail',
        },
      ]
      plainSummary = `2023 VELM (${velmRes.articleCount} articles): ${velmRes.reportingLabel}. Investigator: ${velmRes.investigatorLabel}. Dicastery: ${velmRes.dicasteryLabel}. ${velmRes.coverageSummary}.`
      derivation = velmRes.derivation
      leanSnippet = velmRes.leanSnippet
    } else {
      verdicts = [
        {
          label: 'Holy Day Obligation',
          value: particularLawRes.holyDayLabel,
          detail: particularLawRes.holyDayDetail,
          canon: particularLawRes.holyDayCanon,
          tone: particularLawRes.holyDayObligatory ? 'pass' : 'neutral',
        },
        {
          label: 'Friday Penance',
          value: particularLawRes.penanceLabel,
          detail: particularLawRes.penanceDetail,
          canon: 'cc. 1250–1253',
          tone:
            particularLawRes.penanceObligation === 'liftedBySolemnity'
              ? 'neutral'
              : particularLawRes.penanceObligation === 'meatAbstinenceOrSubstitutePenance'
                ? 'warn'
                : 'pass',
        },
        {
          label: 'Marriage Age (c. 1083)',
          value: particularLawRes.marriageAgeLabel,
          detail: particularLawRes.marriageAgeDetail,
          canon: 'CIC c. 1083 §§1–2',
          tone: !particularLawRes.marriageAgeValid
            ? 'fail'
            : particularLawRes.marriageAgeLicit
              ? 'pass'
              : 'warn',
        },
        {
          label: '2012 DBK Kirchenaustritt',
          value: particularLawRes.kirchenaustrittLabel,
          detail: particularLawRes.kirchenaustrittDetail,
          canon: 'DBK 2012; c. 1117',
          tone: !particularLaw.declaredCivilKirchenaustritt
            ? 'neutral'
            : particularLawRes.kirchenaustrittDecreeActive && !particularLaw.kirchenaustrittDangerOfDeath
              ? 'warn'
              : 'pass',
        },
        {
          label: 'Alienation Tier',
          value: particularLawRes.alienationLabel,
          detail: particularLawRes.alienationDetail,
          canon: particularLaw.isExVotoOrPrecious ? 'c. 1292 §2' : 'c. 1292 §§1–2',
          tone:
            particularLawRes.alienationTier === 'holySeePermissionRequired'
              ? 'fail'
              : particularLawRes.alienationTier === 'diocesanBishopWithCouncils'
                ? 'warn'
                : 'pass',
        },
        {
          label: 'SST Prescription',
          value: particularLawRes.sstLabel,
          detail: particularLawRes.sstDetail,
          canon: particularLawRes.sstCanon,
          tone:
            particularLawRes.sstStatus === 'activeWithinWindow'
              ? 'pass'
              : particularLawRes.sstStatus === 'activeByDDFDerogation'
                ? 'warn'
                : 'fail',
        },
        {
          label: 'Curial Competence',
          value: particularLawRes.curialDicasteryLabel,
          detail: particularLawRes.curialDicasteryDetail,
          canon: particularLawRes.curialArticle,
          tone: 'neutral',
        },
      ]
      plainSummary = `Holy Day: ${particularLawRes.holyDayLabel}${particularLawRes.holyDayDetail ? ` (${particularLawRes.holyDayDetail})` : ''}. Penance: ${particularLawRes.penanceLabel}. Marriage Age: ${particularLawRes.marriageAgeLabel}. Kirchenaustritt: ${particularLawRes.kirchenaustrittLabel}. SST: ${particularLawRes.sstLabel}.`
      derivation = particularLawRes.derivation
      leanSnippet = particularLawRes.leanSnippet
    }
  } else {
    const w = timelineRes.world
    const clericalDetailParts: string[] = []
    if (w.baptized) clericalDetailParts.push('baptized')
    if (w.confirmed) clericalDetailParts.push('confirmed')
    if (w.clericalGrade !== 'lay') {
      clericalDetailParts.push(w.inClericalState ? 'in clerical state' : 'dismissed from clerical state')
      clericalDetailParts.push(w.celibacyDispensedByPope ? 'celibacy dispensed' : 'celibacy undispensed')
    }
    const marriageLabelMap: Record<typeof w.marriageStatus, string> = {
      unmarried: timelineRes.canContractMarriage ? 'Eligible' : 'Blocked',
      validUnconsummated: 'Valid unconsummated',
      ratumEtConsummatum: 'Ratum et consummatum',
      dissolvedByDeath: 'Dissolved by death',
      dissolvedNonConsummated: 'Dissolved super rato',
      declaredNull: 'Declared null',
    }
    const marriageDetail =
      w.marriageStatus === 'unmarried' && !timelineRes.canContractMarriage
        ? 'undispensed sacred order (cc. 291, 1087)'
        : w.marriageStatus === 'ratumEtConsummatum'
          ? 'indissoluble except by death (c. 1141)'
          : w.hasPendingNullitySentence
            ? 'always reopenable with new grave proofs (c. 1643)'
            : undefined

    const seeValue =
      w.breviorSentencePronounced
        ? 'Sentence pronounced'
        : w.seeStatus.kind === 'vacant' && w.pendingBreviorPetition
          ? 'Deadlocked'
          : timelineRes.canPronounceBrevior
            ? 'Competent'
            : w.seeStatus.kind === 'occupied'
              ? 'Occupied'
              : 'Sede vacante'
    const seeDetail =
      w.seeStatus.kind === 'vacant'
        ? `${w.seeStatus.hasAdmin ? 'Diocesan Administrator only' : 'no Administrator'}, ${w.seeStatus.yearsVacant} yrs vacant${w.pendingBreviorPetition ? '; brevior pending' : ''}`
        : w.pendingBreviorPetition
          ? 'Diocesan Bishop competent for pending brevior'
          : 'Diocesan Bishop in possession'

    const penalValue =
      w.delictCommitted === null
        ? 'No delict'
        : timelineRes.isPrescribed
          ? 'Prescribed'
          : w.ddfDerogated
            ? 'DDF derogated'
            : w.trialActive
              ? 'Trial active'
              : 'Open'
    const penalDetail =
      w.delictCommitted === null
        ? `year ${w.year}`
        : `year ${w.year}${w.trialActive && timelineRes.isPrescribed ? ' (mid-trial expiry)' : ''}; lex mitior ≤ ${timelineRes.effectiveMaxPenalty}`

    const censureValue = w.underReservedExcommunication
      ? 'Excommunicated'
      : w.pendingRecourseAfterRemission
        ? 'Recourse owed'
        : 'Clear'
    const censureDetail = w.underReservedExcommunication
      ? w.inDangerOfDeath
        ? 'in danger of death — any priest may remit (c. 976)'
        : 'Apostolic-See reserved'
      : w.pendingRecourseAfterRemission
        ? 'remitted in danger of death; 1-mo recourse (c. 1357 §3)'
        : w.inDangerOfDeath
          ? 'in danger of death'
          : undefined

    verdicts = [
      {
        label: 'Sacramental & Clerical',
        value:
          w.clericalGrade === 'lay'
            ? w.baptized
              ? 'Lay faithful'
              : 'Unbaptized'
            : w.clericalGrade[0].toUpperCase() + w.clericalGrade.slice(1),
        detail: clericalDetailParts.length > 0 ? clericalDetailParts.join(' · ') : undefined,
        canon: 'cc. 290–291, 845',
        tone:
          w.clericalGrade !== 'lay' && !w.inClericalState && !w.celibacyDispensedByPope
            ? 'warn'
            : w.baptized
              ? 'pass'
              : 'neutral',
      },
      {
        label: 'Marriage & Capacity',
        value: marriageLabelMap[w.marriageStatus],
        detail: marriageDetail,
        canon: 'cc. 1087, 1141, 1643',
        tone:
          !timelineRes.canContractMarriage && w.marriageStatus === 'unmarried'
            ? 'fail'
            : w.marriageStatus === 'ratumEtConsummatum'
              ? 'warn'
              : 'pass',
      },
      {
        label: 'See & Processus Brevior',
        value: seeValue,
        detail: seeDetail,
        canon: 'cc. 427–428, 1687 §1',
        tone:
          w.seeStatus.kind === 'vacant' && w.pendingBreviorPetition
            ? 'fail'
            : w.breviorSentencePronounced || timelineRes.canPronounceBrevior
              ? 'pass'
              : 'neutral',
      },
      {
        label: 'Penal & Prescription',
        value: penalValue,
        detail: penalDetail,
        canon: '2021 c. 1362; c. 1313',
        tone:
          timelineRes.isPrescribed
            ? 'fail'
            : w.ddfDerogated
              ? 'warn'
              : w.delictCommitted
                ? 'pass'
                : 'neutral',
      },
      {
        label: 'Censure & Recourse',
        value: censureValue,
        detail: censureDetail,
        canon: 'cc. 976, 1357 §3',
        tone: w.underReservedExcommunication
          ? 'fail'
          : w.pendingRecourseAfterRemission
            ? 'warn'
            : 'pass',
      },
    ]
    plainSummary = `Executed ${timelineEvents.length} canonical ${timelineEvents.length === 1 ? 'event' : 'events'} (current clock: year ${w.year}). Append events on the left to test sacramental indelibility, c. 1141 indissolubility, sede vacante brevior deadlocks, c. 1362 §3 mid-trial prescription collapse, or c. 1313 §1 lex mitior.`
    derivation = timelineRes.derivation
    leanSnippet = timelineRes.leanSnippet
  }
  if (domain === 'openTexture') {
    const triLabel = (v: TriVal, pos: string, neg: string) =>
      v === 'knownTrue' ? pos : v === 'knownFalse' ? neg : 'Open Prudential'
    const triTone = (v: TriVal, invert = false): 'pass' | 'fail' | 'warn' => {
      if (v === 'openPrudential') return 'warn'
      const positive = v === 'knownTrue'
      return (invert ? !positive : positive) ? 'pass' : 'fail'
    }
    const pivotTags =
      openTextureRes.pivots.length > 0
        ? openTextureRes.pivots.map((p) => ({
            label: `${p.label}${p.isCompleteHinge ? ' · HINGE' : ''}`,
            tone: 'warn' as const,
          }))
        : [
            {
              label:
                openTextureRes.rotaApplied && openTextureRes.baseVerdict === 'openPrudential'
                  ? 'NONE — ROTA DOSSIER DECIDES'
                  : 'NONE — BLACK-LETTER LAW DECIDES',
              tone: 'neutral' as const,
            },
          ]

    if (openTexture.subDomain === 'marriage') {
      verdicts = [
        {
          label: 'K₃ Matrimonial Validity',
          value: triLabel(openTextureRes.primaryVerdict, 'Determined Valid', 'Determined Invalid'),
          detail:
            openTextureRes.primaryVerdict === 'openPrudential'
              ? 'depends on judicial pivot(s)'
              : 'invariant across all classical completions',
          canon: 'cc. 1084–1103',
          tone: triTone(openTextureRes.primaryVerdict),
        },
        {
          label: 'Minimal Decision Pivots',
          value: '',
          tags: pivotTags,
          canon: 'SensitivityModel',
          tone: 'neutral',
        },
        {
          label: 'Statutory Tie-Breakers',
          value: openTextureRes.primaryVerdict === 'openPrudential' ? 'Favor Matrimonii' : 'Agreed',
          detail:
            openTextureRes.primaryVerdict === 'openPrudential'
              ? 'c. 1060 upholds valid (true); c. 1608 §4 blocks nullity (false)'
              : `both c. 1060 & c. 1608 §4 return ${openTextureRes.favorIurisOutcome}`,
          canon: 'cc. 1060, 1608 §4',
          tone: openTextureRes.primaryVerdict === 'openPrudential' ? 'warn' : 'pass',
        },
        ...(openTextureRes.rotaApplied
          ? [
              {
                label: 'Rota K₃ Refinement',
                value:
                  openTextureRes.baseVerdict === 'openPrudential' &&
                  openTextureRes.primaryVerdict === 'knownFalse'
                    ? 'Constat de Nullitate'
                    : openTextureRes.primaryVerdict === 'openPrudential'
                      ? 'Non Constat'
                      : 'Black-Letter Preserved',
                detail: `certitude: ${openTextureRes.rotaMoralCertitude ? 'moral certitude attained' : 'insufficient (DC Art. 247)'} · base: ${openTextureRes.baseVerdict} → ${openTextureRes.primaryVerdict}`,
                canon: 'DC Arts. 203–247; Rota',
                tone: (openTextureRes.baseVerdict === 'openPrudential' &&
                openTextureRes.primaryVerdict === 'knownFalse'
                  ? 'fail'
                  : openTextureRes.primaryVerdict === 'openPrudential'
                    ? 'warn'
                    : 'pass') as 'pass' | 'fail' | 'warn',
              },
            ]
          : []),
      ]
    } else if (openTexture.subDomain === 'penal') {
      verdicts = [
        {
          label: 'K₃ Latae Sententiae',
          value: triLabel(openTextureRes.primaryVerdict, 'Determined Incurred', 'Determined Blocked'),
          detail:
            openTextureRes.primaryVerdict === 'openPrudential'
              ? 'depends on judicial imputability pivot(s)'
              : 'invariant across all classical completions',
          canon: 'cc. 11, 1321–1324',
          tone: triTone(openTextureRes.primaryVerdict, true),
        },
        {
          label: 'Minimal Decision Pivots',
          value: '',
          tags: pivotTags,
          canon: 'SensitivityModel',
          tone: 'neutral',
        },
        {
          label: 'Moral Certitude Burden',
          value: openTextureRes.moralCertitudeOutcome ? 'Established' : 'Not Established',
          detail:
            openTextureRes.primaryVerdict === 'openPrudential'
              ? 'in doubt, penal liability resolves false (c. 1321 §1 / c. 1608 §4)'
              : 'determined by K₃ valuation',
          canon: 'cc. 1321 §1, 1608 §4',
          tone: openTextureRes.moralCertitudeOutcome ? 'fail' : 'pass',
        },
      ]
    } else {
      const lic = openTextureRes.secondaryVerdict ?? 'knownTrue'
      verdicts = [
        {
          label: 'K₃ Alienation Validity',
          value: triLabel(openTextureRes.primaryVerdict, 'Determined Valid', 'Determined Invalid'),
          detail: '0 validity pivots — 100% immune to open texture',
          canon: 'cc. 1291–1292',
          tone: triTone(openTextureRes.primaryVerdict),
        },
        {
          label: 'K₃ Alienation Liceity',
          value: triLabel(lic, 'Determined Licit', 'Determined Illicit'),
          detail: lic === 'openPrudential' ? 'pivots on c. 1293 §1 judgment' : 'fully determined',
          canon: 'c. 1293 §1',
          tone: triTone(lic),
        },
        {
          label: 'Minimal Liceity Pivots',
          value: '',
          tags: pivotTags,
          canon: 'c. 1293 §1 nn. 1°–2°',
          tone: 'neutral',
        },
      ]
    }
    plainSummary = openTextureRes.plainSummary
    derivation = openTextureRes.derivation
    leanSnippet = openTextureRes.leanSnippet
  }
  if (domain === 'conclaveEastern') {
    if (conclaveEastern.subMode === 'conclave') {
      const c = conclaveEastern.conclave
      verdicts = [
        {
          label: 'Elector Eligibility',
          value: conclaveRes.cardinalIsValidElector ? 'Valid Elector' : 'Barred',
          detail: `vacancy age ${c.cardinalAgeOnVacancyDay} · opening age ${conclaveRes.cardinalAgeAtConclaveOpen}`,
          canon: 'UDG Art. 33',
          tone: conclaveRes.cardinalIsValidElector ? 'pass' : 'fail',
        },
        {
          label: 'Conclave Opening',
          value: conclaveRes.conclaveStartTimingValid ? 'Valid Window' : 'Invalid Timing',
          detail: `day ${c.daysVacancyToConclave} · ${CONCLAVE_REGIME_META[c.conclaveRegime].shortLabel}`,
          canon: 'UDG Art. 37 / 2013',
          tone: conclaveRes.conclaveStartTimingValid ? 'pass' : 'fail',
        },
        {
          label: 'Curial Office',
          value: conclaveRes.curialOfficeActive ? 'Continues' : 'Ceased',
          detail: conclaveRes.majorPenitentiaryCanRemitReservedCensure
            ? 'internal-forum reserved censure remission active'
            : CURIAL_OFFICE_META[c.curialOffice].label,
          canon: 'UDG Art. 14; PE Art. 190',
          tone: conclaveRes.curialOfficeActive ? 'pass' : 'warn',
        },
        {
          label: 'Ballot Quorum',
          value: conclaveRes.ballotElectionValid ? 'Valid Election' : 'No Election',
          detail: `${c.topCandidateVotes}/${conclaveRes.activeVotingElectors} active voters (2/3 ≥ ${conclaveRes.requiredTwoThirdsVotes})`,
          canon: CONCLAVE_REGIME_META[c.conclaveRegime].citation,
          tone: conclaveRes.ballotElectionValid ? 'pass' : 'fail',
        },
        {
          label: 'Supreme Pontifical Power',
          value: conclaveRes.holdsFullSupremePontificalPower
            ? 'Full Power Vested'
            : conclaveRes.ballotElectionValid && c.candidateAcceptedElection && !c.candidateIsAlreadyBishop
              ? 'Awaiting Consecration'
              : 'Not Vested',
          detail:
            conclaveRes.ballotElectionValid && c.candidateAcceptedElection && !c.candidateIsAlreadyBishop && !c.consecrationConferredAfterAccept
              ? 'non-bishop elect requires episcopal consecration first'
              : undefined,
          canon: 'CIC c. 332 §1; UDG Art. 88',
          tone: conclaveRes.holdsFullSupremePontificalPower
            ? 'pass'
            : conclaveRes.ballotElectionValid && c.candidateAcceptedElection
              ? 'warn'
              : 'fail',
        },
      ]
      plainSummary = conclaveRes.plainSummary
      derivation = conclaveRes.derivation
      leanSnippet = conclaveRes.leanSnippet
    } else {
      const fmtEuch = (o: 'validLicit' | 'validIllicit' | 'invalidIllicit') =>
        o === 'validLicit' ? 'Valid & Licit' : o === 'validIllicit' ? 'Valid, Illicit' : 'Invalid'
      const euchSplit = easternRes.cceoEucharist !== easternRes.cicEucharist
      const forumSplit = easternRes.cceoForum !== easternRes.cicForum
      const alienSplit =
        easternRes.cceoAlienationValid !== easternRes.cicAlienationValid ||
        easternRes.cceoTier !== easternRes.cicTier

      verdicts = [
        {
          label: 'Holy Communion',
          value: fmtEuch(easternRes.cceoEucharist),
          detail: `CCEO: ${fmtEuch(easternRes.cceoEucharist)} · CIC: ${fmtEuch(easternRes.cicEucharist)}`,
          canon: 'CCEO c. 710 ↔ CIC c. 913',
          tone:
            easternRes.cceoEucharist === 'invalidIllicit'
              ? 'fail'
              : euchSplit
                ? 'warn'
                : 'pass',
        },
        {
          label: 'Appellate Forum',
          value: FORUM_LABEL[easternRes.cceoForum],
          detail: `CIC routes to: ${FORUM_LABEL[easternRes.cicForum]}`,
          canon: 'CCEO c. 1063 §3 ↔ CIC c. 1444',
          tone: forumSplit ? 'warn' : 'pass',
        },
        {
          label: 'Temporal Goods (CCEO)',
          value: easternRes.cceoAlienationValid ? 'Valid' : 'Invalid',
          detail: TIER_LABEL[easternRes.cceoTier],
          canon: 'CCEO cc. 1036, 1038 §2',
          tone: easternRes.cceoAlienationValid ? 'pass' : 'fail',
        },
        {
          label: 'Temporal Goods (CIC)',
          value: easternRes.cicAlienationValid ? 'Valid' : 'Invalid',
          detail: TIER_LABEL[easternRes.cicTier],
          canon: 'CIC cc. 1291–1292',
          tone: easternRes.cicAlienationValid ? 'pass' : 'fail',
        },
        {
          label: 'Cross-Code Status',
          value: '',
          tags: [
            {
              label: euchSplit ? 'EUCHARIST SPLIT' : 'EUCHARIST CONVERGES',
              tone: euchSplit ? 'warn' : 'pass',
            },
            {
              label: forumSplit ? 'PATRIARCHAL TRIBUNAL' : 'FORUM CONVERGES',
              tone: forumSplit ? 'warn' : 'pass',
            },
            {
              label: alienSplit ? '2X BAND AUTONOMY' : 'ALIENATION CONVERGES',
              tone: alienSplit ? 'warn' : 'pass',
            },
          ],
          canon: 'EasternCodeCore',
          tone: 'neutral',
        },
      ]
      plainSummary = easternRes.plainSummary
      derivation = easternRes.derivation
      leanSnippet = easternRes.leanSnippet
    }
  }

  return (
    <div className="mx-auto max-w-[1440px]">
      {/* Bar 1: 5 Calculator Domains (unmistakable interactive buttons) */}
      <div
        className="flex flex-wrap items-center gap-1.5 border-b px-4 py-2"
        style={{ borderColor: 'var(--rule)', backgroundColor: 'var(--bg-subtle)' }}
      >
        <span className="mr-1 text-[14px] font-bold" style={{ color: 'var(--ink-secondary)' }}>
          Calculator:
        </span>
        {DOMAINS.map((d) => {
          const active = domain === d.id
          return (
            <button
              key={d.id}
              type="button"
              onClick={() => {
                onDomainChange(d.id)
                setActiveExample('')
              }}
              className={`btn-90s ${active ? 'btn-90s-active' : ''}`}
            >
              {d.label}
            </button>
          )
        })}
      </div>

      {/* Bar 1b: Sacraments View Mode Switcher */}
      {domain === 'sacraments' && (
        <div
          className="flex flex-wrap items-center justify-between gap-2 border-b px-4 py-2"
          style={{ borderColor: 'var(--rule)', backgroundColor: 'var(--bg)' }}
        >
          <div className="flex flex-wrap items-center gap-1.5">
            <span className="mr-1 text-[14px] font-bold" style={{ color: 'var(--ink-secondary)' }}>
              Sacraments View:
            </span>
            <button
              type="button"
              onClick={() => setSacramentsViewMode('lab')}
              className={`btn-90s ${sacramentsViewMode === 'lab' ? 'btn-90s-active' : ''}`}
            >
              Seven Sacraments Lab
            </button>
            <button
              type="button"
              onClick={() => setSacramentsViewMode('comparative')}
              className={`btn-90s ${sacramentsViewMode === 'comparative' ? 'btn-90s-active' : ''}`}
            >
              CIC ↔ CCEO Sacraments &amp; Teaching Comparative
            </button>
          </div>
          <span className="font-mono-code text-[12px]" style={{ color: 'var(--ink-muted)' }}>
            {sacramentsViewMode === 'comparative'
              ? 'SAC-03 deacon band · SAC-02 valide split · SAC-01 baptism & sponsor · TEACH-01 mandatum flip'
              : 'Validity & liceity across all seven sacraments (cc. 840–1055)'}
          </span>
        </div>
      )}

      {/* Bar 1b: Temporal Goods View Mode Switcher */}
      {domain === 'alienation' && (
        <div
          className="flex flex-wrap items-center justify-between gap-2 border-b px-4 py-2"
          style={{ borderColor: 'var(--rule)', backgroundColor: 'var(--bg)' }}
        >
          <div className="flex flex-wrap items-center gap-1.5">
            <span className="mr-1 text-[14px] font-bold" style={{ color: 'var(--ink-secondary)' }}>
              Temporal Goods View:
            </span>
            <button
              type="button"
              onClick={() => setAlienationViewMode('alienation')}
              className={`btn-90s ${alienationViewMode === 'alienation' ? 'btn-90s-active' : ''}`}
            >
              Alienation &amp; Kinship
            </button>
            <button
              type="button"
              onClick={() => setAlienationViewMode('comparative')}
              className={`btn-90s ${alienationViewMode === 'comparative' ? 'btn-90s-active' : ''}`}
            >
              Prescription &amp; Mass Reduction · CIC ↔ CCEO
            </button>
          </div>
          <span className="font-mono-code text-[12px]" style={{ color: 'var(--ink-muted)' }}>
            {alienationViewMode === 'comparative'
              ? 'TEMP-01 20-yr prescription band (30..49 yr) · TEMP-02 2022 Competentias Art. 9 · SAFE-TEMP-01'
              : 'Alienation thresholds, consents & 4th-degree kinship bar (cc. 1291–1298)'}
          </span>
        </div>
      )}

      {/* Bar 1b: Open Texture View Mode Switcher (Live K3 Evaluator vs Published Rota & Signatura Benchmark) */}
      {domain === 'openTexture' && (
        <div
          className="flex flex-wrap items-center justify-between gap-2 border-b px-4 py-2"
          style={{ borderColor: 'var(--rule)', backgroundColor: 'var(--bg)' }}
        >
          <div className="flex flex-wrap items-center gap-1.5">
            <span className="mr-1 text-[14px] font-bold" style={{ color: 'var(--ink-secondary)' }}>
              Open Texture View:
            </span>
            <button
              type="button"
              onClick={() => setOpenTextureViewMode('evaluator')}
              className={`btn-90s ${openTextureViewMode === 'evaluator' ? 'btn-90s-active' : ''}`}
            >
              Live K₃ Evaluator
            </button>
            <button
              type="button"
              onClick={() => setOpenTextureViewMode('benchmark')}
              className={`btn-90s ${openTextureViewMode === 'benchmark' ? 'btn-90s-active' : ''}`}
            >
              Published Rota &amp; Signatura Benchmark
            </button>
          </div>
          <span className="font-mono-code text-[12px]" style={{ color: 'var(--ink-muted)' }}>
            {openTextureViewMode === 'benchmark'
              ? '36/36 verified decisions · Multi-Ground Rota What-If Toggle · Penal/DDF · Eastern CCEO · Signatura'
              : 'Strong Kleene K₃ bilattice + Dignitas Connubii Rota dossier'}
          </span>
        </div>
      )}

      {domain === 'openTexture' && openTextureViewMode === 'benchmark' ? (
        <div className="mx-auto max-w-[1160px] px-4 py-6">
          <RotaSignaturaBenchmarkView onJumpToTheorem={onJumpToTheorem} compactHeader />
        </div>
      ) : domain === 'sacraments' && sacramentsViewMode === 'comparative' ? (
        <SacramentsTeachingComparativeEvaluator onJumpToTheorem={onJumpToTheorem} />
      ) : domain === 'alienation' && alienationViewMode === 'comparative' ? (
        <TemporalComparativeEvaluator onJumpToTheorem={onJumpToTheorem} />
      ) : (
        <>
          {/* Bar 2: Visible One-Click Example Scenarios + Reset */}
          <div
            className="flex flex-wrap items-center justify-between gap-2 border-b px-4 py-2"
            style={{ borderColor: 'var(--rule-strong)', backgroundColor: 'var(--bg)' }}
          >
            <div className="flex flex-wrap items-center gap-1.5">
              <span className="mr-1 text-[14px] font-bold" style={{ color: 'var(--ink-secondary)' }}>
                Try an example:
              </span>
              {domainExamples.map((ex) => (
                <button
                  key={ex.id}
                  type="button"
                  onClick={() => applyExample(ex.id)}
                  className="btn-90s"
                  style={
                    activeExample === ex.id
                      ? { borderColor: 'var(--accent)', fontWeight: 700, color: 'var(--accent)' }
                      : undefined
                  }
                >
                  {ex.label}
                </button>
              ))}
            </div>

            <button type="button" onClick={handleReset} className="btn-90s">
              Reset defaults
            </button>
          </div>

          {/* Two-Pane Split: Left Tinted Inputs | Right Clean Sticky Ruling */}
          <div className="grid lg:grid-cols-[490px_1fr] xl:grid-cols-[530px_1fr]">
        {/* LEFT PANE: INPUTS */}
        <div
          className="border-b lg:border-b-0 lg:border-r"
          style={{ borderColor: 'var(--rule-strong)', backgroundColor: 'var(--bg-inputs)' }}
        >
          <div
            className="flex items-baseline justify-between border-b px-4 py-2.5"
            style={{ borderColor: 'var(--rule)', backgroundColor: 'var(--bg-inputs)' }}
          >
            <h2 className="text-[16px] font-bold" style={{ color: 'var(--ink)' }}>
              Inputs <span className="font-normal italic" style={{ color: 'var(--ink-secondary)' }}>(change case facts)</span>
            </h2>
          </div>

          <div className="flex flex-col gap-6 p-4 sm:p-5">
            {/* ─── DOMAIN 1: MATRIMONY ─── */}
            {domain === 'matrimony' && (
              <>
                <fieldset className="fieldset-90s">
                  <legend className="legend-90s">Parties (cc. 11, 1055, 1083, 1086)</legend>
                  <div className="grid grid-cols-2 gap-3">
                    {(['party1', 'party2'] as const).map((which, idx) => {
                      const p = marriage[which]
                      const upd = (patch: Partial<Person>) =>
                        setMarriage((prev) => ({ ...prev, [which]: { ...prev[which], ...patch } }))
                      return (
                        <div key={which} className="space-y-1.5 text-[14px]">
                          <div className="border-b pb-0.5 font-bold" style={{ borderColor: 'var(--rule)' }}>
                            Party {idx + 1}
                          </div>
                          <div className="grid grid-cols-2 gap-1.5">
                            <label className="block">
                              <span className="block text-[12.5px]" style={{ color: 'var(--ink-secondary)' }}>Sex</span>
                              <select
                                value={p.sex}
                                onChange={(e) => upd({ sex: e.target.value as 'male' | 'female' })}
                                className="acad-select w-full"
                              >
                                <option value="male">Male</option>
                                <option value="female">Female</option>
                              </select>
                            </label>
                            <label className="block">
                              <span className="block text-[12.5px]" style={{ color: 'var(--ink-secondary)' }}>Age (yrs)</span>
                              <input
                                type="number"
                                min={0}
                                max={100}
                                value={p.age}
                                onChange={(e) => upd({ age: Math.max(0, Number(e.target.value) || 0) })}
                                className="acad-input font-mono-code w-full"
                              />
                            </label>
                          </div>
                          <label className="block">
                            <span className="block text-[12.5px]" style={{ color: 'var(--ink-secondary)' }}>Baptismal status</span>
                            <select
                              value={p.baptism}
                              onChange={(e) => upd({ baptism: e.target.value as BaptismStatus })}
                              className="acad-select w-full"
                            >
                              <option value="baptizedCatholic">Baptized Catholic</option>
                              <option value="receivedIntoCatholicChurch">Received into Catholic Church</option>
                              <option value="baptizedNonCatholic">Baptized Non-Catholic</option>
                              <option value="unbaptized">Unbaptized</option>
                            </select>
                          </label>
                          <CheckRow
                            checked={p.inDangerOfDeath}
                            onChange={(v) => upd({ inDangerOfDeath: v })}
                            label="Danger of death (c. 1079)"
                          />
                        </div>
                      )
                    })}
                  </div>
                </fieldset>

                <fieldset className="fieldset-90s">
                  <legend className="legend-90s">Kinship &amp; Core Impediments (cc. 1084–1091)</legend>
                  <div className="space-y-1">
                    <InputRow label="Consanguinity / blood relation (c. 1091)">
                      <div className="flex items-center gap-1.5">
                        <input
                          type="checkbox"
                          checked={marriage.consanguinity.enabled}
                          onChange={(e) =>
                            setMarriage((p) => ({
                              ...p,
                              consanguinity: { ...p.consanguinity, enabled: e.target.checked },
                            }))
                          }
                        />
                        {marriage.consanguinity.enabled && (
                          <>
                            <select
                              value={marriage.consanguinity.line}
                              onChange={(e) =>
                                setMarriage((p) => ({
                                  ...p,
                                  consanguinity: {
                                    ...p.consanguinity,
                                    line: e.target.value as 'direct' | 'collateral',
                                    degree:
                                      e.target.value === 'collateral'
                                        ? Math.max(2, p.consanguinity.degree)
                                        : Math.max(1, p.consanguinity.degree),
                                  },
                                }))
                              }
                              className="acad-select"
                            >
                              <option value="direct">Direct line</option>
                              <option value="collateral">Collateral</option>
                            </select>
                            <input
                              type="number"
                              min={marriage.consanguinity.line === 'direct' ? 1 : 2}
                              max={6}
                              value={marriage.consanguinity.degree}
                              onChange={(e) =>
                                setMarriage((p) => ({
                                  ...p,
                                  consanguinity: { ...p.consanguinity, degree: Number(e.target.value) || 2 },
                                }))
                              }
                              className="acad-input font-mono-code w-14"
                              aria-label="Consanguinity degree"
                            />
                          </>
                        )}
                      </div>
                    </InputRow>
                    <CheckRow
                      checked={marriage.hasPriorValidBond}
                      onChange={(v) => setMarriage((p) => ({ ...p, hasPriorValidBond: v }))}
                      label="Prior valid marriage bond — ligamen (c. 1085)"
                    />
                    <CheckRow
                      checked={marriage.hasAntecedentPerpetualImpotence}
                      onChange={(v) => setMarriage((p) => ({ ...p, hasAntecedentPerpetualImpotence: v }))}
                      label="Antecedent perpetual impotence (c. 1084 §1)"
                    />
                    <CheckRow
                      checked={marriage.isSterile}
                      onChange={(v) => setMarriage((p) => ({ ...p, isSterile: v }))}
                      label="Sterility only — does not invalidate (c. 1084 §3)"
                    />
                  </div>
                </fieldset>

                <fieldset className="fieldset-90s">
                  <legend className="legend-90s">Dispensation (cc. 1078–1080)</legend>
                  <div className="space-y-1">
                    <InputRow label="Dispensing authority">
                      <select
                        value={marriage.dispensingAuthority}
                        onChange={(e) =>
                          setMarriage((p) => ({ ...p, dispensingAuthority: e.target.value as AuthorityLevel }))
                        }
                        className="acad-select"
                      >
                        <option value="anyPriest">Any priest / confessor</option>
                        <option value="pastor">Pastor</option>
                        <option value="localOrdinary">Local Ordinary</option>
                        <option value="diocesanBishop">Diocesan Bishop</option>
                        <option value="apostolicSee">Apostolic See</option>
                      </select>
                    </InputRow>
                    <InputRow label="Dispensation circumstance">
                      <select
                        value={marriage.dispensationContext}
                        onChange={(e) =>
                          setMarriage((p) => ({ ...p, dispensationContext: e.target.value as DispensationContext }))
                        }
                        className="acad-select max-w-[235px]"
                      >
                        <option value="ordinary">Ordinary (c. 1078)</option>
                        <option value="dangerOfDeath">Danger of death — Ordinary (c. 1079 §1)</option>
                        <option value="dangerOfDeathOrdinaryUnreachable">Danger of death — Ordinary unreachable (§2)</option>
                        <option value="dangerOfDeathOccultConfessor">Danger of death — occult confessor (§3)</option>
                        <option value="urgentOmniaParataPublic">Omnia parata — public (c. 1080)</option>
                        <option value="urgentOmniaParataOccult">Omnia parata — occult (c. 1080)</option>
                      </select>
                    </InputRow>
                    <CheckRow
                      checked={marriage.urgentOmniaParata}
                      onChange={(v) => setMarriage((p) => ({ ...p, urgentOmniaParata: v }))}
                      label='Urgent "everything prepared" — omnia parata (c. 1080)'
                    />

                    {marriageRes.activeImpediments.length > 0 && (
                      <div className="mt-1.5 border-t pt-1.5" style={{ borderColor: 'var(--rule)' }}>
                        <div className="mb-1 text-[13.5px] font-bold" style={{ color: 'var(--accent)' }}>
                          Grant dispensation for active impediment(s):
                        </div>
                        {marriageRes.activeImpediments.map((imp) => (
                          <CheckRow
                            key={imp.key}
                            checked={imp.dispensationAttempted}
                            onChange={() =>
                              setMarriage((p) => ({
                                ...p,
                                dispenseAttemptedKeys: p.dispenseAttemptedKeys.includes(imp.key)
                                  ? p.dispenseAttemptedKeys.filter((k) => k !== imp.key)
                                  : [...p.dispenseAttemptedKeys, imp.key],
                              }))
                            }
                            label={`Dispense ${imp.label} (${imp.canon})`}
                          />
                        ))}
                      </div>
                    )}
                  </div>
                </fieldset>

                <fieldset className="fieldset-90s">
                  <legend className="legend-90s">Canonical Form (cc. 1108–1129)</legend>
                  <div className="space-y-1">
                    <InputRow label="Form of celebration">
                      <select
                        value={marriage.formKind}
                        onChange={(e) => setMarriage((p) => ({ ...p, formKind: e.target.value as CelebrationFormKind }))}
                        className="acad-select max-w-[235px]"
                      >
                        <option value="ordinaryCanonical">Ordinary canonical form (c. 1108)</option>
                        <option value="extraordinaryBeforeWitnesses">Extraordinary before witnesses (c. 1116)</option>
                        <option value="easternNonCatholicSacredMinister">Eastern sacred minister (c. 1127 §1)</option>
                        <option value="publicNonCanonical">Civil / non-Catholic public ceremony</option>
                        <option value="privateWithoutPublicForm">Private exchange (no public form)</option>
                      </select>
                    </InputRow>

                    {marriage.formKind === 'ordinaryCanonical' && (
                      <InputRow label="Competent minister &amp; witnesses (c. 1108)">
                        <div className="flex items-center gap-2">
                          <label className="flex cursor-pointer items-center gap-1 text-[13.5px]">
                            <input
                              type="checkbox"
                              checked={marriage.competentAssistant}
                              onChange={(e) => setMarriage((p) => ({ ...p, competentAssistant: e.target.checked }))}
                            />
                            Competent
                          </label>
                          <input
                            type="number"
                            min={0}
                            max={10}
                            value={marriage.witnessCount}
                            onChange={(e) => setMarriage((p) => ({ ...p, witnessCount: Math.max(0, Number(e.target.value) || 0) }))}
                            className="acad-input font-mono-code w-14"
                            aria-label="Witness count"
                          />
                        </div>
                      </InputRow>
                    )}

                    {marriage.formKind === 'extraordinaryBeforeWitnesses' && (
                      <div className="space-y-1 border-t pt-1" style={{ borderColor: 'var(--rule)' }}>
                        <CheckRow
                          checked={marriage.competentUnreachable}
                          onChange={(v) => setMarriage((p) => ({ ...p, competentUnreachable: v }))}
                          label="Competent minister unreachable (c. 1116 §1)"
                        />
                        <CheckRow
                          checked={marriage.foreseenOneMonth}
                          onChange={(v) => setMarriage((p) => ({ ...p, foreseenOneMonth: v }))}
                          label="Prudently foreseen to last one month (§1 n. 2°)"
                        />
                        <CheckRow
                          checked={marriage.otherClericCalledIfAvailable}
                          onChange={(v) => setMarriage((p) => ({ ...p, otherClericCalledIfAvailable: v }))}
                          label="Other available priest/deacon called (§2)"
                        />
                        <InputRow label="Witness count (≥ 2)">
                          <input
                            type="number"
                            min={0}
                            max={10}
                            value={marriage.witnessCount}
                            onChange={(e) => setMarriage((p) => ({ ...p, witnessCount: Math.max(0, Number(e.target.value) || 0) }))}
                            className="acad-input font-mono-code w-14"
                          />
                        </InputRow>
                      </div>
                    )}

                    {marriage.formKind === 'easternNonCatholicSacredMinister' && (
                      <CheckRow
                        checked={marriage.sacredMinisterPresent}
                        onChange={(v) => setMarriage((p) => ({ ...p, sacredMinisterPresent: v }))}
                        label="Sacred minister present for blessing (c. 1127 §1)"
                      />
                    )}

                    <CheckRow
                      checked={marriage.formDispensationEnabled}
                      onChange={(v) => setMarriage((p) => ({ ...p, formDispensationEnabled: v }))}
                      label="Dispensation from canonical form granted (c. 1127 §2)"
                    />
                    {marriage.formDispensationEnabled && (
                      <div className="space-y-1 pl-5">
                        <InputRow label="Form dispensing authority">
                          <select
                            value={marriage.formDispensationAuthority}
                            onChange={(e) =>
                              setMarriage((p) => ({ ...p, formDispensationAuthority: e.target.value as AuthorityLevel }))
                            }
                            className="acad-select"
                          >
                            <option value="pastor">Pastor</option>
                            <option value="localOrdinary">Local Ordinary</option>
                            <option value="diocesanBishop">Diocesan Bishop</option>
                            <option value="apostolicSee">Apostolic See</option>
                          </select>
                        </InputRow>
                        <InputRow label="Form dispensation context">
                          <select
                            value={marriage.formDispensationContext}
                            onChange={(e) =>
                              setMarriage((p) => ({ ...p, formDispensationContext: e.target.value as DispensationContext }))
                            }
                            className="acad-select"
                          >
                            <option value="ordinary">Ordinary (c. 1127 §2)</option>
                            <option value="dangerOfDeath">Danger of death (c. 1079 §1)</option>
                            <option value="dangerOfDeathOrdinaryUnreachable">Danger — Ordinary unreachable (§2)</option>
                          </select>
                        </InputRow>
                      </div>
                    )}

                    <CheckRow
                      checked={marriage.hasMixedMarriagePermission}
                      onChange={(v) => setMarriage((p) => ({ ...p, hasMixedMarriagePermission: v }))}
                      label="Mixed marriage permission held (c. 1124 liceity)"
                    />
                  </div>
                </fieldset>

                {/* Progressive Disclosure 1: Other Impediments */}
                <details
                  className="details-90s"
                  open={otherImpsOpen}
                  onToggle={(e) => setOtherImpsOpen(e.currentTarget.open)}
                >
                  <summary>
                    <span>
                      {otherImpsOpen ? '▾' : '▸'} Other Impediments (Orders, Vows, Crime, Affinity, Adoption)
                    </span>
                    <span className="font-mono-code text-[12px]" style={{ color: otherImpActiveCount > 0 ? 'var(--accent)' : 'var(--ink-muted)' }}>
                      {otherImpActiveCount > 0 ? `${otherImpActiveCount} active` : 'none'}
                    </span>
                  </summary>
                  <div className="space-y-1.5 p-3">
                    <InputRow label="Party 1 sacred orders (c. 1087)">
                      <select
                        value={marriage.party1.clericalState}
                        onChange={(e) =>
                          setMarriage((p) => ({ ...p, party1: { ...p.party1, clericalState: e.target.value as ClericalState } }))
                        }
                        className="acad-select"
                      >
                        <option value="lay">Layperson</option>
                        <option value="deacon">Deacon</option>
                        <option value="priest">Priest</option>
                        <option value="bishop">Bishop</option>
                      </select>
                    </InputRow>
                    <InputRow label="Party 2 sacred orders (c. 1087)">
                      <select
                        value={marriage.party2.clericalState}
                        onChange={(e) =>
                          setMarriage((p) => ({ ...p, party2: { ...p.party2, clericalState: e.target.value as ClericalState } }))
                        }
                        className="acad-select"
                      >
                        <option value="lay">Layperson</option>
                        <option value="deacon">Deacon</option>
                        <option value="priest">Priest</option>
                        <option value="bishop">Bishop</option>
                      </select>
                    </InputRow>
                    <CheckRow
                      checked={marriage.party1.hasPerpetualPontificalVow}
                      onChange={(v) => setMarriage((p) => ({ ...p, party1: { ...p.party1, hasPerpetualPontificalVow: v } }))}
                      label="Public perpetual chastity vow — pontifical institute (c. 1088)"
                    />
                    <CheckRow
                      checked={marriage.hasPerpetualDiocesanVow}
                      onChange={(v) => setMarriage((p) => ({ ...p, hasPerpetualDiocesanVow: v }))}
                      label="Public perpetual chastity vow — diocesan institute (c. 1088)"
                    />
                    <CheckRow
                      checked={marriage.isAbductedOrDetained}
                      onChange={(v) => setMarriage((p) => ({ ...p, isAbductedOrDetained: v }))}
                      label="Abduction or detention of woman (c. 1089)"
                    />
                    <InputRow label="Impediment of crime — crimen (c. 1090)">
                      <select
                        value={marriage.crime}
                        onChange={(e) => setMarriage((p) => ({ ...p, crime: e.target.value as MarriageSimInput['crime'] }))}
                        className="acad-select"
                      >
                        <option value="none">None</option>
                        <option value="individualConjugicide">Individual conjugicide (§1)</option>
                        <option value="mutualCooperation">Mutual cooperation (§2)</option>
                      </select>
                    </InputRow>
                    <InputRow label="Affinity from prior marriage (cc. 109, 1092)">
                      <div className="flex items-center gap-1.5">
                        <input
                          type="checkbox"
                          checked={marriage.affinity.enabled}
                          onChange={(e) =>
                            setMarriage((p) => ({ ...p, affinity: { ...p.affinity, enabled: e.target.checked } }))
                          }
                        />
                        {marriage.affinity.enabled && (
                          <>
                            <label className="flex items-center gap-1 text-[13px]">
                              <input
                                type="checkbox"
                                checked={marriage.affinity.priorMarriageValid}
                                onChange={(e) =>
                                  setMarriage((p) => ({
                                    ...p,
                                    affinity: { ...p.affinity, priorMarriageValid: e.target.checked },
                                  }))
                                }
                              />
                              valid
                            </label>
                            <select
                              value={marriage.affinity.line}
                              onChange={(e) =>
                                setMarriage((p) => ({
                                  ...p,
                                  affinity: { ...p.affinity, line: e.target.value as 'direct' | 'collateral' },
                                }))
                              }
                              className="acad-select"
                            >
                              <option value="direct">Direct</option>
                              <option value="collateral">Collateral</option>
                            </select>
                            <input
                              type="number"
                              min={1}
                              max={4}
                              value={marriage.affinity.degree}
                              onChange={(e) =>
                                setMarriage((p) => ({
                                  ...p,
                                  affinity: { ...p.affinity, degree: Number(e.target.value) || 1 },
                                }))
                              }
                              className="acad-input font-mono-code w-12"
                            />
                          </>
                        )}
                      </div>
                    </InputRow>
                    <CheckRow
                      checked={marriage.hasPublicProprietyFirstDegreeDirect}
                      onChange={(v) => setMarriage((p) => ({ ...p, hasPublicProprietyFirstDegreeDirect: v }))}
                      label="Public propriety — 1st degree direct line (c. 1093)"
                    />
                    <InputRow label="Legal relationship / adoption (c. 1094)">
                      <div className="flex items-center gap-1.5">
                        <input
                          type="checkbox"
                          checked={marriage.legalRelationship.enabled}
                          onChange={(e) =>
                            setMarriage((p) => ({
                              ...p,
                              legalRelationship: { ...p.legalRelationship, enabled: e.target.checked },
                            }))
                          }
                        />
                        {marriage.legalRelationship.enabled && (
                          <>
                            <select
                              value={marriage.legalRelationship.line}
                              onChange={(e) =>
                                setMarriage((p) => ({
                                  ...p,
                                  legalRelationship: { ...p.legalRelationship, line: e.target.value as 'direct' | 'collateral' },
                                }))
                              }
                              className="acad-select"
                            >
                              <option value="direct">Direct</option>
                              <option value="collateral">Collateral</option>
                            </select>
                            <input
                              type="number"
                              min={1}
                              max={4}
                              value={marriage.legalRelationship.degree}
                              onChange={(e) =>
                                setMarriage((p) => ({
                                  ...p,
                                  legalRelationship: { ...p.legalRelationship, degree: Number(e.target.value) || 1 },
                                }))
                              }
                              className="acad-input font-mono-code w-12"
                            />
                          </>
                        )}
                      </div>
                    </InputRow>
                  </div>
                </details>

                {/* Progressive Disclosure 2: Consent Defects & Conditions */}
                <details
                  className="details-90s"
                  open={consentOpen}
                  onToggle={(e) => setConsentOpen(e.currentTarget.open)}
                >
                  <summary>
                    <span>{consentOpen ? '▾' : '▸'} Consent Defects &amp; Conditions (cc. 1095–1103)</span>
                    <span className="font-mono-code text-[12px]" style={{ color: consentActiveCount > 0 ? 'var(--accent)' : 'var(--ink-muted)' }}>
                      {consentActiveCount > 0 ? `${consentActiveCount} active` : 'none'}
                    </span>
                  </summary>
                  <div className="space-y-1 p-3">
                    <CheckRow
                      checked={!marriage.party1.hasUseOfReason}
                      onChange={(v) => setMarriage((p) => ({ ...p, party1: { ...p.party1, hasUseOfReason: !v } }))}
                      label="Lack of sufficient use of reason (c. 1095 n. 1°)"
                    />
                    {(
                      [
                        ['graveDefectOfDiscretion', 'Grave defect of discretion of judgment (c. 1095 n. 2°)'],
                        ['incapacityToAssumeObligations', 'Psychic incapacity to assume obligations (c. 1095 n. 3°)'],
                        ['errorOfPerson', 'Error concerning the person (c. 1097 §1)'],
                        ['fraud', 'Fraud / dolus gravely disturbing conjugal life (c. 1098)'],
                        ['simulationTotal', 'Total simulation excluding marriage (c. 1101 §2)'],
                        ['forceOrGraveFear', 'Force or grave fear imposed from without (c. 1103)'],
                      ] as [ConsentDefectKey, string][]
                    ).map(([k, lbl]) => (
                      <CheckRow
                        key={k}
                        checked={marriage.consentDefects.includes(k)}
                        onChange={() =>
                          setMarriage((p) => ({
                            ...p,
                            consentDefects: p.consentDefects.includes(k)
                              ? p.consentDefects.filter((x) => x !== k)
                              : [...p.consentDefects, k],
                          }))
                        }
                        label={lbl}
                      />
                    ))}
                    <InputRow label="Condition attached to consent (c. 1102)">
                      <select
                        value={marriage.condition}
                        onChange={(e) => setMarriage((p) => ({ ...p, condition: e.target.value as ConditionMode }))}
                        className="acad-select max-w-[235px]"
                      >
                        <option value="none">None</option>
                        <option value="future">Future condition (always invalid, §1)</option>
                        <option value="pastPresentTrueAuthorized">Past/present fulfilled + permission</option>
                        <option value="pastPresentTrueUnauthorized">Past/present fulfilled, no permission (§3)</option>
                        <option value="pastPresentFalse">Past/present unfulfilled (invalid, §2)</option>
                      </select>
                    </InputRow>
                  </div>
                </details>
              </>
            )}

            {/* ─── DOMAIN 2: DISSOLUTION & RADICAL SANATION (BOOK IV) ─── */}
            {domain === 'remedies' && (
              <>
                <fieldset className="fieldset-90s">
                  <legend className="legend-90s">Valid Marriage Bond Facts (cc. 1061, 1141)</legend>
                  <div className="space-y-0.5">
                    <CheckRow
                      checked={remedies.party1Baptized}
                      onChange={(v) =>
                        setRemedies((p) => ({
                          ...p,
                          party1Baptized: v,
                          consummatedAfterBothBaptized: v && p.party2Baptized ? p.consummatedAfterBothBaptized : false,
                        }))
                      }
                      label="Spouse 1 is currently baptized"
                    />
                    <CheckRow
                      checked={remedies.party2Baptized}
                      onChange={(v) =>
                        setRemedies((p) => ({
                          ...p,
                          party2Baptized: v,
                          consummatedAfterBothBaptized: p.party1Baptized && v ? p.consummatedAfterBothBaptized : false,
                        }))
                      }
                      label="Spouse 2 is currently baptized"
                    />
                    <CheckRow
                      checked={remedies.bothUnbaptizedAtMarriage}
                      onChange={(v) => setRemedies((p) => ({ ...p, bothUnbaptizedAtMarriage: v }))}
                      label="Both spouses were unbaptized at marriage (cc. 1143, 1148–1149)"
                    />
                    <CheckRow
                      checked={remedies.consummated}
                      onChange={(v) =>
                        setRemedies((p) => ({
                          ...p,
                          consummated: v,
                          consummatedAfterBothBaptized: v ? p.consummatedAfterBothBaptized : false,
                        }))
                      }
                      label="Marriage has been consummated (c. 1061 §1)"
                    />
                    <CheckRow
                      checked={remedies.consummatedAfterBothBaptized}
                      onChange={(v) =>
                        setRemedies((p) => ({
                          ...p,
                          consummatedAfterBothBaptized: v,
                          consummated: v ? true : p.consummated,
                        }))
                      }
                      label="Consummated AFTER both spouses were baptized (ratum et consummatum, c. 1141)"
                    />
                    <CheckRow
                      checked={remedies.spouseDeceased}
                      onChange={(v) => setRemedies((p) => ({ ...p, spouseDeceased: v }))}
                      label="At least one spouse is deceased (c. 1141)"
                    />
                  </div>
                </fieldset>

                <fieldset className="fieldset-90s">
                  <legend className="legend-90s">Dissolution Mechanism (cc. 1141–1150 &amp; Petrine)</legend>
                  <div className="space-y-1">
                    <InputRow label="Mechanism">
                      <select
                        value={remedies.mechanism}
                        onChange={(e) => setRemedies((p) => ({ ...p, mechanism: e.target.value as DissolutionMechanismKey }))}
                        className="acad-select"
                      >
                        <option value="death">Natural death of spouse (c. 1141)</option>
                        <option value="nonConsummatedPapal">Non-consummated papal dissolution (c. 1142)</option>
                        <option value="paulinePrivilege">Pauline privilege (cc. 1143–1144)</option>
                        <option value="polygamyPrivilege">Polygamy privilege (c. 1148)</option>
                        <option value="captivityOrPersecution">Captivity / persecution privilege (c. 1149)</option>
                        <option value="petrinePrivilege">Petrine privilege (in favorem fidei)</option>
                      </select>
                    </InputRow>

                    {(remedies.mechanism === 'nonConsummatedPapal' || remedies.mechanism === 'petrinePrivilege') && (
                      <InputRow label="Dissolving authority">
                        <select
                          value={remedies.dissolutionAuthority}
                          onChange={(e) => setRemedies((p) => ({ ...p, dissolutionAuthority: e.target.value as AuthorityLevel }))}
                          className="acad-select"
                        >
                          <option value="apostolicSee">Roman Pontiff / Apostolic See</option>
                          <option value="diocesanBishop">Diocesan Bishop</option>
                          <option value="localOrdinary">Local Ordinary</option>
                          <option value="pastor">Pastor</option>
                        </select>
                      </InputRow>
                    )}

                    {remedies.mechanism === 'nonConsummatedPapal' && (
                      <>
                        <CheckRow checked={remedies.hasJustCause} onChange={(v) => setRemedies((p) => ({ ...p, hasJustCause: v }))} label="Just cause established (c. 1142)" />
                        <CheckRow checked={remedies.atLeastOnePartyRequests} onChange={(v) => setRemedies((p) => ({ ...p, atLeastOnePartyRequests: v }))} label="At least one spouse petitions (c. 1142)" />
                        <CheckRow checked={remedies.otherPartyWilling} onChange={(v) => setRemedies((p) => ({ ...p, otherPartyWilling: v }))} label="Other spouse is willing (not required by c. 1142)" />
                      </>
                    )}

                    {remedies.mechanism === 'paulinePrivilege' && (
                      <>
                        <CheckRow checked={remedies.unbaptizedPartyDeparts} onChange={(v) => setRemedies((p) => ({ ...p, unbaptizedPartyDeparts: v }))} label="Unbaptized party departs (c. 1143 §2)" />
                        <CheckRow checked={remedies.baptizedGaveJustCauseAfterBaptism} onChange={(v) => setRemedies((p) => ({ ...p, baptizedGaveJustCauseAfterBaptism: v }))} label="Baptized party gave just cause after baptism (bars privilege)" />
                        <CheckRow checked={remedies.interpellationsDoneNegativelyOrDispensed} onChange={(v) => setRemedies((p) => ({ ...p, interpellationsDoneNegativelyOrDispensed: v }))} label="Interpellations done negatively or dispensed (c. 1144)" />
                        <CheckRow checked={remedies.newValidMarriageContracted} onChange={(v) => setRemedies((p) => ({ ...p, newValidMarriageContracted: v }))} label="New valid marriage contracted (dissolves ipso facto, c. 1143 §1)" />
                      </>
                    )}

                    {remedies.mechanism === 'polygamyPrivilege' && (
                      <>
                        <CheckRow checked={remedies.receivedBaptismInCatholicChurch} onChange={(v) => setRemedies((p) => ({ ...p, receivedBaptismInCatholicChurch: v }))} label="Received Baptism in the Catholic Church (c. 1148 §1)" />
                        <CheckRow checked={remedies.hardshipToRemainWithFirst} onChange={(v) => setRemedies((p) => ({ ...p, hardshipToRemainWithFirst: v }))} label="Hardship to remain with the first spouse (c. 1148 §1)" />
                        <CheckRow checked={remedies.newMarriageInCanonicalForm} onChange={(v) => setRemedies((p) => ({ ...p, newMarriageInCanonicalForm: v }))} label="Marriage with retained spouse in canonical form (c. 1148 §2)" />
                      </>
                    )}

                    {remedies.mechanism === 'captivityOrPersecution' && (
                      <>
                        <CheckRow checked={remedies.receivedBaptismInCatholicChurch} onChange={(v) => setRemedies((p) => ({ ...p, receivedBaptismInCatholicChurch: v }))} label="Received Baptism in the Catholic Church (c. 1149)" />
                        <CheckRow checked={remedies.cohabitationImpossibleByCaptivityOrPersecution} onChange={(v) => setRemedies((p) => ({ ...p, cohabitationImpossibleByCaptivityOrPersecution: v }))} label="Cohabitation impossible due to captivity or persecution (c. 1149)" />
                        <CheckRow checked={remedies.newValidMarriageContracted} onChange={(v) => setRemedies((p) => ({ ...p, newValidMarriageContracted: v }))} label="New valid marriage contracted (c. 1149)" />
                      </>
                    )}

                    {remedies.mechanism === 'petrinePrivilege' && (
                      <CheckRow checked={remedies.inFavorOfFaith} onChange={(v) => setRemedies((p) => ({ ...p, inFavorOfFaith: v }))} label="Granted in favor of the faith (in favorem fidei)" />
                    )}
                  </div>
                </fieldset>

                <fieldset className="fieldset-90s">
                  <legend className="legend-90s">Radical Sanation — Sanatio in Radice (cc. 1161–1165)</legend>
                  <div className="space-y-1">
                    <InputRow label="Granting authority (c. 1165)">
                      <select
                        value={remedies.sanationAuthority}
                        onChange={(e) => setRemedies((p) => ({ ...p, sanationAuthority: e.target.value as AuthorityLevel }))}
                        className="acad-select"
                      >
                        <option value="apostolicSee">Apostolic See (c. 1165 §1)</option>
                        <option value="diocesanBishop">Diocesan Bishop (c. 1165 §2)</option>
                        <option value="localOrdinary">Vicar General / mere Local Ordinary</option>
                        <option value="pastor">Pastor</option>
                      </select>
                    </InputRow>
                    <InputRow label="Impediment / defect kind (cc. 1163, 1165)">
                      <select
                        value={remedies.sanationImpediment}
                        onChange={(e) => setRemedies((p) => ({ ...p, sanationImpediment: e.target.value as SanationImpedimentKey }))}
                        className="acad-select"
                      >
                        <option value="none">None (e.g., defect of canonical form only)</option>
                        <option value="ecclesiasticalUnreserved">Unreserved ecclesiastical impediment</option>
                        <option value="ecclesiasticalReservedToApostolicSee">Reserved to Apostolic See (c. 1078 §2)</option>
                        <option value="divineOrNaturalCeased">Divine / natural law — already ceased (quod iam cessavit)</option>
                        <option value="divineOrNaturalPersisting">Divine / natural law — still persisting (c. 1163 §2)</option>
                      </select>
                    </InputRow>
                    <InputRow label="Natural consent history (cc. 1162–1163)">
                      <select
                        value={remedies.consentHistory}
                        onChange={(e) => setRemedies((p) => ({ ...p, consentHistory: e.target.value as SanationConsentHistoryKey }))}
                        className="acad-select"
                      >
                        <option value="givenAtCelebrationAndPerseveres">Given at celebration &amp; perseveres (retroactive to celebration)</option>
                        <option value="givenLaterAndPerseveres">Given later &amp; perseveres (from moment consent given)</option>
                        <option value="lackingOrRevoked">Lacking ab initio or revoked (sanation impossible)</option>
                      </select>
                    </InputRow>
                    <CheckRow checked={remedies.probablePerseveranceInConjugalLife} onChange={(v) => setRemedies((p) => ({ ...p, probablePerseveranceInConjugalLife: v }))} label="Probable that parties wish to persevere in conjugal life (c. 1161 §3)" />
                    <CheckRow checked={remedies.isMixedMarriage} onChange={(v) => setRemedies((p) => ({ ...p, isMixedMarriage: v }))} label="Mixed marriage (triggers c. 1125 conditions)" />
                    {remedies.isMixedMarriage && (
                      <div className="pl-5">
                        <CheckRow checked={remedies.canon1125ConditionsFulfilled} onChange={(v) => setRemedies((p) => ({ ...p, canon1125ConditionsFulfilled: v }))} label="c. 1125 mixed-marriage conditions fulfilled (c. 1165 §2)" />
                      </div>
                    )}
                    <CheckRow checked={remedies.renewalOfConsentGiven} onChange={(v) => setRemedies((p) => ({ ...p, renewalOfConsentGiven: v }))} label="Consent formally renewed (c. 1161 §1: NOT required for sanatio)" />
                  </div>
                </fieldset>
              </>
            )}


            {/* ─── DOMAIN 3: SACRAMENTS ─── */}
            {domain === 'sacraments' && (
              <>
                <fieldset className="fieldset-90s">
                  <legend className="legend-90s">Sacrament (cc. 840–1055)</legend>
                  <InputRow label="Select sacrament">
                    <select
                      value={sacrament.sacrament}
                      onChange={(e) => setSacrament((p) => ({ ...p, sacrament: e.target.value as SacramentKey }))}
                      className="acad-select"
                    >
                      <option value="baptism">Baptism (cc. 849–878)</option>
                      <option value="confirmation">Confirmation (cc. 879–896)</option>
                      <option value="eucharist">Most Holy Eucharist (cc. 897–958)</option>
                      <option value="penance">Penance / Confession (cc. 959–997)</option>
                      <option value="anointingOfTheSick">Anointing of the Sick (cc. 998–1007)</option>
                      <option value="holyOrders">Holy Orders (cc. 1008–1054)</option>
                      <option value="matrimony">Sacramental Matrimony (c. 1055)</option>
                    </select>
                  </InputRow>
                </fieldset>

                <fieldset className="fieldset-90s">
                  <legend className="legend-90s">Minister &amp; Recipient</legend>
                  <div className="space-y-1">
                    <InputRow label="Minister clerical state">
                      <select
                        value={sacrament.minister.clericalState}
                        onChange={(e) =>
                          setSacrament((p) => ({
                            ...p,
                            minister: { ...p.minister, clericalState: e.target.value as ClericalState },
                          }))
                        }
                        className="acad-select"
                      >
                        <option value="lay">Layperson</option>
                        <option value="deacon">Deacon</option>
                        <option value="priest">Priest</option>
                        <option value="bishop">Bishop</option>
                      </select>
                    </InputRow>
                    <CheckRow
                      checked={sacrament.minister.suspended}
                      onChange={(v) => setSacrament((p) => ({ ...p, minister: { ...p.minister, suspended: v } }))}
                      label="Minister under suspension (c. 1333)"
                    />
                    <CheckRow
                      checked={sacrament.minister.underExcommunication}
                      onChange={(v) => setSacrament((p) => ({ ...p, minister: { ...p.minister, underExcommunication: v } }))}
                      label="Minister under excommunication (c. 1331)"
                    />
                    <CheckRow
                      checked={sacrament.undeclaredCensureWithJustRequest}
                      onChange={(v) => setSacrament((p) => ({ ...p, undeclaredCensureWithJustRequest: v }))}
                      label="Undeclared censure + faithful's just-cause request (c. 1335 §2)"
                    />
                    <div className="my-1 border-t" style={{ borderColor: 'var(--rule)' }} />
                    <InputRow label="Recipient baptismal status (c. 842 §1)">
                      <select
                        value={sacrament.recipient.baptism}
                        onChange={(e) =>
                          setSacrament((p) => ({ ...p, recipient: { ...p.recipient, baptism: e.target.value as BaptismStatus } }))
                        }
                        className="acad-select"
                      >
                        <option value="baptizedCatholic">Baptized Catholic</option>
                        <option value="baptizedNonCatholic">Baptized Non-Catholic</option>
                        <option value="unbaptized">Unbaptized</option>
                      </select>
                    </InputRow>
                    <InputRow label="Recipient sex &amp; current order">
                      <div className="flex items-center gap-1.5">
                        <select
                          value={sacrament.recipient.sex}
                          onChange={(e) => setSacrament((p) => ({ ...p, recipient: { ...p.recipient, sex: e.target.value as 'male' | 'female' } }))}
                          className="acad-select"
                        >
                          <option value="male">Male</option>
                          <option value="female">Female</option>
                        </select>
                        <select
                          value={sacrament.recipient.clericalState}
                          onChange={(e) => setSacrament((p) => ({ ...p, recipient: { ...p.recipient, clericalState: e.target.value as ClericalState } }))}
                          className="acad-select"
                        >
                          <option value="lay">Layperson</option>
                          <option value="deacon">Deacon</option>
                          <option value="priest">Priest</option>
                          <option value="bishop">Bishop</option>
                        </select>
                      </div>
                    </InputRow>
                    <CheckRow
                      checked={sacrament.recipient.inDangerOfDeath}
                      onChange={(v) => setSacrament((p) => ({ ...p, recipient: { ...p.recipient, inDangerOfDeath: v } }))}
                      label="Recipient in danger of death (cc. 861, 883, 976, 1335)"
                    />
                    <CheckRow
                      checked={sacrament.recipient.hasUseOfReason}
                      onChange={(v) => setSacrament((p) => ({ ...p, recipient: { ...p.recipient, hasUseOfReason: v } }))}
                      label="Recipient has attained use of reason (c. 1004 §1)"
                    />
                  </div>
                </fieldset>

                <fieldset className="fieldset-90s">
                  <legend className="legend-90s">Matter, Form &amp; Faculties</legend>
                  <div className="space-y-1">
                    <CheckRow
                      checked={sacrament.ministerHasRightIntention}
                      onChange={(v) => setSacrament((p) => ({ ...p, ministerHasRightIntention: v }))}
                      label="Minister intends to do what the Church does"
                    />
                    {sacrament.sacrament === 'baptism' && (
                      <>
                        <CheckRow checked={sacrament.usesTrueWater} onChange={(v) => setSacrament((p) => ({ ...p, usesTrueWater: v }))} label="True natural water used (c. 849)" />
                        <CheckRow checked={sacrament.usesTrinitarianFormula} onChange={(v) => setSacrament((p) => ({ ...p, usesTrinitarianFormula: v }))} label="Trinitarian formula pronounced (c. 849)" />
                        <CheckRow checked={sacrament.inCaseOfNecessity} onChange={(v) => setSacrament((p) => ({ ...p, inCaseOfNecessity: v }))} label="Case of urgent necessity (c. 861 §2)" />
                      </>
                    )}
                    {sacrament.sacrament === 'confirmation' && (
                      <>
                        <CheckRow checked={sacrament.recipientAlreadyConfirmed} onChange={(v) => setSacrament((p) => ({ ...p, recipientAlreadyConfirmed: v }))} label="Recipient already confirmed (c. 845 §1)" />
                        <CheckRow checked={sacrament.ministerHasSpecialFaculty} onChange={(v) => setSacrament((p) => ({ ...p, ministerHasSpecialFaculty: v }))} label="Priest holds Confirmation faculty (cc. 882–883)" />
                        <CheckRow checked={sacrament.usesConsecratedChrism} onChange={(v) => setSacrament((p) => ({ ...p, usesConsecratedChrism: v }))} label="Consecrated chrism used (c. 880)" />
                      </>
                    )}
                    {sacrament.sacrament === 'eucharist' && (
                      <>
                        <CheckRow checked={sacrament.usesWheatBread} onChange={(v) => setSacrament((p) => ({ ...p, usesWheatBread: v }))} label="Pure wheat bread (c. 924 §2 — validity)" />
                        <CheckRow checked={sacrament.usesNaturalGrapeWine} onChange={(v) => setSacrament((p) => ({ ...p, usesNaturalGrapeWine: v }))} label="Natural grape wine (c. 924 §3 — validity)" />
                        <CheckRow checked={sacrament.usesUnleavenedBread} onChange={(v) => setSacrament((p) => ({ ...p, usesUnleavenedBread: v }))} label="Unleavened bread (c. 926 — Latin liceity)" />
                        <CheckRow checked={sacrament.mixesWaterWithWine} onChange={(v) => setSacrament((p) => ({ ...p, mixesWaterWithWine: v }))} label="Little water mixed with wine (c. 924 §1 — liceity)" />
                      </>
                    )}
                    {sacrament.sacrament === 'penance' && (
                      <>
                        <CheckRow checked={sacrament.ministerHasConfessionFaculty} onChange={(v) => setSacrament((p) => ({ ...p, ministerHasConfessionFaculty: v }))} label="Confessor holds active faculties (c. 966 §1)" />
                        <CheckRow checked={sacrament.ministerLaicized} onChange={(v) => setSacrament((p) => ({ ...p, ministerLaicized: v }))} label="Priest has lost clerical state / laicized (c. 290)" />
                        <CheckRow checked={sacrament.isAccompliceInSixthCommandment} onChange={(v) => setSacrament((p) => ({ ...p, isAccompliceInSixthCommandment: v }))} label="Penitent is accomplice in 6th-commandment sin (c. 977)" />
                        <CheckRow checked={sacrament.penitentContriteAndDisposed} onChange={(v) => setSacrament((p) => ({ ...p, penitentContriteAndDisposed: v }))} label="Penitent is contrite and resolved to amend (c. 987)" />
                      </>
                    )}
                    {sacrament.sacrament === 'anointingOfTheSick' && (
                      <>
                        <CheckRow checked={sacrament.inDangerFromSicknessOrOldAge} onChange={(v) => setSacrament((p) => ({ ...p, inDangerFromSicknessOrOldAge: v }))} label="In danger due to sickness or old age (c. 1004 §1)" />
                        <CheckRow checked={sacrament.usesBlessedOil} onChange={(v) => setSacrament((p) => ({ ...p, usesBlessedOil: v }))} label="Blessed oil of the sick used (cc. 998–999)" />
                        <CheckRow checked={sacrament.hasPastoralRightOrConsent} onChange={(v) => setSacrament((p) => ({ ...p, hasPastoralRightOrConsent: v }))} label="Pastoral care or presumed consent (c. 1003 §2)" />
                      </>
                    )}
                    {sacrament.sacrament === 'holyOrders' && (
                      <>
                        <InputRow label="Order grade being conferred (c. 1009 §1)">
                          <select
                            value={sacrament.targetGrade}
                            onChange={(e) => setSacrament((p) => ({ ...p, targetGrade: e.target.value as OrderGrade }))}
                            className="acad-select"
                          >
                            <option value="diaconate">Diaconate</option>
                            <option value="presbyterate">Presbyterate</option>
                            <option value="episcopate">Episcopate</option>
                          </select>
                        </InputRow>
                        <CheckRow
                          checked={sacrament.impositionOfHands && sacrament.consecratoryPrayer}
                          onChange={(v) => setSacrament((p) => ({ ...p, impositionOfHands: v, consecratoryPrayer: v }))}
                          label="Imposition of hands &amp; consecratory prayer (c. 1009 §2)"
                        />
                        {sacrament.targetGrade === 'episcopate' ? (
                          <>
                            <CheckRow checked={sacrament.hasPontificalMandate} onChange={(v) => setSacrament((p) => ({ ...p, hasPontificalMandate: v }))} label="Pontifical mandate held (c. 1013 — liceity)" />
                            <CheckRow checked={sacrament.hasCoConsecratorsOrDispensation} onChange={(v) => setSacrament((p) => ({ ...p, hasCoConsecratorsOrDispensation: v }))} label="Two co-consecrators or Apostolic dispensation (c. 1014)" />
                          </>
                        ) : (
                          <CheckRow checked={sacrament.hasDimissorialOrProperBishop} onChange={(v) => setSacrament((p) => ({ ...p, hasDimissorialOrProperBishop: v }))} label="Proper bishop or dimissorial letters (c. 1015)" />
                        )}
                      </>
                    )}
                    {sacrament.sacrament === 'matrimony' && (
                      <>
                        <CheckRow checked={sacrament.spouseBaptized} onChange={(v) => setSacrament((p) => ({ ...p, spouseBaptized: v }))} label="Second spouse is validly baptized (c. 1055 §2)" />
                        <CheckRow checked={sacrament.validNaturalContract} onChange={(v) => setSacrament((p) => ({ ...p, validNaturalContract: v }))} label="Underlying matrimonial contract is valid (c. 1055 §1)" />
                        <CheckRow checked={sacrament.canonicalLiceityObserved} onChange={(v) => setSacrament((p) => ({ ...p, canonicalLiceityObserved: v }))} label="Liceity requirements observed (c. 1124)" />
                      </>
                    )}
                  </div>
                </fieldset>
              </>
            )}


            {/* ─── DOMAIN 3: PENAL (2021 BOOK VI) ─── */}
            {domain === 'penal' && (
              <>
                <fieldset className="fieldset-90s">
                  <legend className="legend-90s">Offense &amp; Offender (2021 Book VI, cc. 1311–1399)</legend>
                  <div className="space-y-1.5">
                    <label className="block text-[14px]">
                      <span className="mb-0.5 block">Particular delict</span>
                      <select
                        value={penal.delictKey}
                        onChange={(e) => setPenal((p) => ({ ...p, delictKey: e.target.value }))}
                        className="acad-select w-full"
                      >
                        {BOOK6_DELICTS.map((d) => (
                          <option key={d.key} value={d.key}>
                            {d.canon} — {d.label}
                          </option>
                        ))}
                      </select>
                    </label>
                    <InputRow label="Subjective imputability (c. 1321 §§2–3)">
                      <select
                        value={penal.imputability}
                        onChange={(e) => setPenal((p) => ({ ...p, imputability: e.target.value as Imputability }))}
                        className="acad-select"
                      >
                        <option value="dolus">Dolus (deliberate violation)</option>
                        <option value="culpa">Culpa (culpable negligence)</option>
                        <option value="none">None (not gravely imputable)</option>
                      </select>
                    </InputRow>
                    <InputRow label="Offender age (years; <16 exempt, 16–17 shielded)">
                      <input
                        type="number"
                        min={0}
                        max={100}
                        value={penal.age}
                        onChange={(e) => setPenal((p) => ({ ...p, age: Math.max(0, Number(e.target.value) || 0) }))}
                        className="acad-input font-mono-code w-16"
                      />
                    </InputRow>
                    <CheckRow checked={penal.isCatholicOffender} onChange={(v) => setPenal((p) => ({ ...p, isCatholicOffender: v }))} label="Offender is Catholic (c. 11)" />
                    <CheckRow checked={penal.hasUseOfReason} onChange={(v) => setPenal((p) => ({ ...p, hasUseOfReason: v }))} label="Has use of reason (c. 1323 n. 6°)" />
                    <CheckRow checked={penal.deliberatelySoughtImpairment} onChange={(v) => setPenal((p) => ({ ...p, deliberatelySoughtImpairment: v }))} label="Impairment deliberately sought to commit/excuse offense (c. 1326 §1 n. 4°)" />
                  </div>
                </fieldset>

                <details
                  className="details-90s"
                  open={penalFactorsOpen}
                  onToggle={(e) => setPenalFactorsOpen(e.currentTarget.open)}
                >
                  <summary>
                    <span>{penalFactorsOpen ? '▾' : '▸'} Exemptions (c. 1323) &amp; Mitigating Factors (c. 1324 §1)</span>
                    <span className="font-mono-code text-[12px]" style={{ color: penalFactorsCount > 0 ? 'var(--accent)' : 'var(--ink-muted)' }}>
                      {penalFactorsCount > 0 ? `${penalFactorsCount} active` : 'none'}
                    </span>
                  </summary>
                  <div className="space-y-2 p-3">
                    <div>
                      <div className="mb-1 text-[13.5px] font-bold" style={{ color: 'var(--ink-secondary)' }}>
                        Complete exemptions (c. 1323)
                      </div>
                      {EXEMPTING_FACTORS.map((ef) => (
                        <CheckRow
                          key={ef.key}
                          checked={penal.exemptingFactors.includes(ef.key)}
                          onChange={() =>
                            setPenal((p) => ({
                              ...p,
                              exemptingFactors: p.exemptingFactors.includes(ef.key)
                                ? p.exemptingFactors.filter((x) => x !== ef.key)
                                : [...p.exemptingFactors, ef.key],
                            }))
                          }
                          label={`${ef.label} (${ef.canon})`}
                        />
                      ))}
                    </div>
                    <div className="border-t pt-2" style={{ borderColor: 'var(--rule)' }}>
                      <div className="mb-1 text-[13.5px] font-bold" style={{ color: 'var(--ink-secondary)' }}>
                        Mitigating factors — activate c. 1324 §3 shield
                      </div>
                      {MITIGATING_FACTORS.map((mf) => (
                        <CheckRow
                          key={mf.key}
                          checked={penal.mitigatingFactors.includes(mf.key)}
                          onChange={() =>
                            setPenal((p) => ({
                              ...p,
                              mitigatingFactors: p.mitigatingFactors.includes(mf.key)
                                ? p.mitigatingFactors.filter((x) => x !== mf.key)
                                : [...p.mitigatingFactors, mf.key],
                            }))
                          }
                          label={`${mf.label} (${mf.canon})`}
                        />
                      ))}
                    </div>
                  </div>
                </details>

                <details
                  className="details-90s"
                  open={penalRemissionOpen}
                  onToggle={(e) => setPenalRemissionOpen(e.currentTarget.open)}
                >
                  <summary>
                    <span>{penalRemissionOpen ? '▾' : '▸'} Censure Remission &amp; Danger of Death (cc. 1354–1358, 976)</span>
                  </summary>
                  <div className="space-y-1 p-3">
                    <InputRow label="Remitting authority">
                      <select
                        value={penal.remittingAuthority}
                        onChange={(e) => setPenal((p) => ({ ...p, remittingAuthority: e.target.value as AuthorityLevel }))}
                        className="acad-select"
                      >
                        <option value="anyPriest">Any priest / confessor</option>
                        <option value="pastor">Pastor</option>
                        <option value="localOrdinary">Local Ordinary</option>
                        <option value="diocesanBishop">Diocesan Bishop</option>
                        <option value="apostolicSee">Apostolic See</option>
                      </select>
                    </InputRow>
                    <InputRow label="Minister clerical state">
                      <select
                        value={penal.ministerIsBishop ? 'bishop' : penal.ministerIsPriestOrBishop ? 'priest' : 'lay'}
                        onChange={(e) => {
                          const v = e.target.value
                          setPenal((p) => ({
                            ...p,
                            ministerIsBishop: v === 'bishop',
                            ministerIsPriestOrBishop: v === 'priest' || v === 'bishop',
                          }))
                        }}
                        className="acad-select"
                      >
                        <option value="lay">Layperson</option>
                        <option value="priest">Priest</option>
                        <option value="bishop">Bishop (c. 1355 §2 n. 3°)</option>
                      </select>
                    </InputRow>
                    <InputRow label="Censure status">
                      <select
                        value={penal.censureStatus}
                        onChange={(e) => setPenal((p) => ({ ...p, censureStatus: e.target.value as PenalSimInput['censureStatus'] }))}
                        className="acad-select"
                      >
                        <option value="undeclaredLataeSententiae">Undeclared latae sententiae</option>
                        <option value="declaredOrImposed">Declared or imposed</option>
                      </select>
                    </InputRow>
                    <CheckRow checked={penal.penitentInDangerOfDeath} onChange={(v) => setPenal((p) => ({ ...p, penitentInDangerOfDeath: v }))} label="Penitent in danger of death (c. 976 override)" />
                    <CheckRow checked={penal.inSacramentalForum} onChange={(v) => setPenal((p) => ({ ...p, inSacramentalForum: v }))} label="Internal sacramental forum (confession)" />
                    <CheckRow checked={penal.hasConfessionFaculty} onChange={(v) => setPenal((p) => ({ ...p, hasConfessionFaculty: v }))} label="Confessor holds faculties" />
                    <CheckRow checked={penal.urgentGraveBurden} onChange={(v) => setPenal((p) => ({ ...p, urgentGraveBurden: v }))} label="Urgent grave burden to remain in sin (c. 1357 §1)" />
                    <CheckRow checked={penal.withdrewFromContumacy} onChange={(v) => setPenal((p) => ({ ...p, withdrewFromContumacy: v }))} label="Offender withdrew from contumacy (c. 1358 §1)" />
                    <CheckRow checked={penal.hasSpecialApostolicFaculty} onChange={(v) => setPenal((p) => ({ ...p, hasSpecialApostolicFaculty: v }))} label="Holds special Apostolic See faculty (c. 1354)" />
                  </div>
                </details>

                <details
                  className="details-90s"
                  open={penalPrescriptionOpen}
                  onToggle={(e) => setPenalPrescriptionOpen(e.currentTarget.open)}
                >
                  <summary>
                    <span>{penalPrescriptionOpen ? '▾' : '▸'} Criminal Action Prescription (2021 c. 1362 §§1–3)</span>
                    <span className="font-mono-code text-[12px]" style={{ color: penalRes.prescription.isPrescribed ? 'var(--accent)' : 'var(--pass)' }}>
                      {penalRes.prescription.isPrescribed ? 'prescribed' : `open (${penalRes.prescription.windowYears}y)`}
                    </span>
                  </summary>
                  <div className="space-y-1 p-3">
                    <InputRow label="Prescription category (2021 c. 1362 §1)">
                      <select
                        value={penal.prescriptionCategory}
                        onChange={(e) => setPenal((p) => ({ ...p, prescriptionCategory: e.target.value as PrescriptionCategoryKey }))}
                        className="acad-select"
                      >
                        <option value="standardThreeYear">Standard universal delict (3 years)</option>
                        <option value="sevenYear">Enumerated 7-year delict (c. 1362 §1 n. 2°)</option>
                        <option value="twentyYearMinorAbuse">c. 1398 §1 minor abuse (20 yrs from victim age 18)</option>
                        <option value="ddfSpecialNorms">DDF-reserved delict (20 yrs, SST derogable)</option>
                      </select>
                    </InputRow>
                    {penal.prescriptionCategory === 'sevenYear' && (
                      <label className="block text-[14px]">
                        <span className="mb-0.5 block">Enumerated 7-year canon</span>
                        <select
                          value={penal.sevenYearCanon}
                          onChange={(e) => setPenal((p) => ({ ...p, sevenYearCanon: e.target.value as SevenYearCanonKey }))}
                          className="acad-select w-full"
                        >
                          {SEVEN_YEAR_CANONS.map((sc) => (
                            <option key={sc.key} value={sc.key}>
                              {sc.label}
                            </option>
                          ))}
                        </select>
                      </label>
                    )}
                    <InputRow label="Year delict ceased / current evaluation year">
                      <div className="flex items-center gap-1.5">
                        <input
                          type="number"
                          min={1950}
                          max={2100}
                          value={penal.offenseEndYear}
                          onChange={(e) => setPenal((p) => ({ ...p, offenseEndYear: Number(e.target.value) || 2020 }))}
                          className="acad-input font-mono-code w-20"
                          aria-label="Year delict ended"
                        />
                        <span>→</span>
                        <input
                          type="number"
                          min={1950}
                          max={2100}
                          value={penal.currentYear}
                          onChange={(e) => setPenal((p) => ({ ...p, currentYear: Number(e.target.value) || 2026 }))}
                          className="acad-input font-mono-code w-20"
                          aria-label="Current evaluation year"
                        />
                      </div>
                    </InputRow>
                    {penal.prescriptionCategory === 'twentyYearMinorAbuse' && (
                      <>
                        <CheckRow
                          checked={penal.hasMinorVictimBirthYear}
                          onChange={(v) => setPenal((p) => ({ ...p, hasMinorVictimBirthYear: v }))}
                          label="Victim was a minor (clock begins at age 18, c. 1362 §2)"
                        />
                        {penal.hasMinorVictimBirthYear && (
                          <InputRow label="Minor victim birth year (age 18 in year + 18)">
                            <input
                              type="number"
                              min={1950}
                              max={2030}
                              value={penal.minorVictimBirthYear}
                              onChange={(e) => setPenal((p) => ({ ...p, minorVictimBirthYear: Number(e.target.value) || 1995 }))}
                              className="acad-input font-mono-code w-20"
                            />
                          </InputRow>
                        )}
                      </>
                    )}
                    <CheckRow
                      checked={penal.citedOrExtraJudicialNotified}
                      onChange={(v) => setPenal((p) => ({ ...p, citedOrExtraJudicialNotified: v }))}
                      label="Offender summoned (c. 1723) or notified (c. 1720 n. 1°) — up to 3-yr suspension"
                    />
                    {penal.citedOrExtraJudicialNotified && (
                      <InputRow label="Procedural suspension years (capped at 3, c. 1362 §3)">
                        <input
                          type="number"
                          min={0}
                          max={5}
                          value={penal.proceduralSuspensionYears}
                          onChange={(e) => setPenal((p) => ({ ...p, proceduralSuspensionYears: Math.max(0, Number(e.target.value) || 0) }))}
                          className="acad-input font-mono-code w-16"
                        />
                      </InputRow>
                    )}
                    {(penal.prescriptionCategory === 'twentyYearMinorAbuse' || penal.prescriptionCategory === 'ddfSpecialNorms') && (
                      <CheckRow
                        checked={penal.ddfDerogatedPrescription}
                        onChange={(v) => setPenal((p) => ({ ...p, ddfDerogatedPrescription: v }))}
                        label="Dicastery for the Doctrine of the Faith derogated from prescription (SST Art. 8 §3)"
                      />
                    )}
                  </div>
                </details>
              </>
            )}

            {/* ─── DOMAIN 5: DELEGATION, ECCLESIA SUPPLET & VOTING (BOOK I) ─── */}
            {domain === 'governance' && (
              <>
                <fieldset className="fieldset-90s">
                  <legend className="legend-90s">Subdelegation of Executive Power (c. 137 §§2–4)</legend>
                  <div className="space-y-1">
                    <InputRow label="Original delegator">
                      <select
                        value={governance.originalDelegator}
                        onChange={(e) => setGovernance((p) => ({ ...p, originalDelegator: e.target.value as AuthorityLevel }))}
                        className="acad-select"
                      >
                        <option value="apostolicSee">Apostolic See (c. 137 §2)</option>
                        <option value="diocesanBishop">Diocesan Bishop (lower ordinary, c. 137 §3)</option>
                        <option value="localOrdinary">Local Ordinary (lower ordinary, c. 137 §3)</option>
                        <option value="pastor">Pastor</option>
                      </select>
                    </InputRow>
                    <InputRow label="Received delegation scope">
                      <select
                        value={governance.receivedScope}
                        onChange={(e) => setGovernance((p) => ({ ...p, receivedScope: e.target.value as DelegationScopeKey }))}
                        className="acad-select"
                      >
                        <option value="allCases">All cases (ad universitatem casuum)</option>
                        <option value="singleAct">Single / determinate act (ad actum)</option>
                      </select>
                    </InputRow>
                    <InputRow label="Proposed subdelegation scope">
                      <select
                        value={governance.requestedSubdelegationScope}
                        onChange={(e) => setGovernance((p) => ({ ...p, requestedSubdelegationScope: e.target.value as DelegationScopeKey }))}
                        className="acad-select"
                      >
                        <option value="singleAct">Single / individual act</option>
                        <option value="allCases">All cases</option>
                      </select>
                    </InputRow>
                    <CheckRow checked={governance.alreadySubdelegated} onChange={(v) => setGovernance((p) => ({ ...p, alreadySubdelegated: v }))} label="Power was already subdelegated once (c. 137 §4 bar)" />
                    <CheckRow checked={governance.chosenForPersonalQualifications} onChange={(v) => setGovernance((p) => ({ ...p, chosenForPersonalQualifications: v }))} label="Chosen for personal qualifications (industria personae, c. 137 §2)" />
                    <CheckRow checked={governance.subdelegationForbidden} onChange={(v) => setGovernance((p) => ({ ...p, subdelegationForbidden: v }))} label="Subdelegation expressly forbidden by delegator" />
                    <CheckRow checked={governance.expresslyPermittedByDelegator} onChange={(v) => setGovernance((p) => ({ ...p, expresslyPermittedByDelegator: v }))} label="Subdelegation expressly permitted by original delegator" />
                  </div>
                </fieldset>

                <fieldset className="fieldset-90s">
                  <legend className="legend-90s">Ecclesia Supplet — Supplied Power &amp; Faculties (c. 144 §§1–2)</legend>
                  <div className="space-y-1">
                    <InputRow label="Supplying canonical ground (c. 144 §1)">
                      <select
                        value={governance.supplyGround}
                        onChange={(e) => setGovernance((p) => ({ ...p, supplyGround: e.target.value as SupplyGroundKey }))}
                        className="acad-select"
                      >
                        <option value="commonErrorOfFact">Common error of fact (error communis facti)</option>
                        <option value="commonErrorOfLaw">Common error of law (error communis iuris)</option>
                        <option value="positiveProbableDoubtOfLaw">Positive &amp; probable doubt of law</option>
                        <option value="positiveProbableDoubtOfFact">Positive &amp; probable doubt of fact</option>
                        <option value="none">None (neither common error nor probable doubt)</option>
                      </select>
                    </InputRow>
                    <InputRow label="Missing power or faculty">
                      <select
                        value={governance.suppliedTarget}
                        onChange={(e) => setGovernance((p) => ({ ...p, suppliedTarget: e.target.value as SuppliedTargetKey }))}
                        className="acad-select"
                      >
                        <option value="executiveExternal">Executive governance — external forum (c. 144 §1)</option>
                        <option value="executiveInternal">Executive governance — internal forum (c. 144 §1)</option>
                        <option value="marriageAssistanceFaculty">Marriage assistance faculty (c. 1111 §1 — c. 144 §2)</option>
                        <option value="penanceFaculty">Confession / Penance faculty (c. 966 — c. 144 §2)</option>
                        <option value="confirmationFaculty">Confirmation faculty (cc. 882–883 — c. 144 §2)</option>
                        <option value="legislativePower">Legislative power (excluded by c. 144 §1)</option>
                        <option value="judicialPower">Judicial power (excluded by c. 144 §1)</option>
                      </select>
                    </InputRow>
                  </div>
                </fieldset>

                <fieldset className="fieldset-90s">
                  <legend className="legend-90s">Collegial Election (c. 119 n. 1°) &amp; Postulation (cc. 180–183)</legend>
                  <div className="space-y-1">
                    <InputRow label="Collegial act mode">
                      <select
                        value={governance.votingMode}
                        onChange={(e) => setGovernance((p) => ({ ...p, votingMode: e.target.value as 'election' | 'postulation' }))}
                        className="acad-select"
                      >
                        <option value="election">Canonical election scrutiny (c. 119 n. 1°)</option>
                        <option value="postulation">Canonical postulation — 2/3 supermajority (cc. 180–183)</option>
                      </select>
                    </InputRow>

                    {governance.votingMode === 'election' ? (
                      <>
                        <InputRow label="Scrutiny / ballot number (1–2 abs. maj., 3+ runoff)">
                          <select
                            value={governance.ballotNumber}
                            onChange={(e) => setGovernance((p) => ({ ...p, ballotNumber: Number(e.target.value) }))}
                            className="acad-select"
                          >
                            <option value={1}>Ballot 1 (requires absolute majority)</option>
                            <option value={2}>Ballot 2 (requires absolute majority)</option>
                            <option value={3}>Ballot 3 (runoff — relative majority / age tie-break)</option>
                          </select>
                        </InputRow>
                        <InputRow label="Summoned electors / Present electors (quorum > 1/2)">
                          <div className="flex items-center gap-1.5">
                            <input
                              type="number"
                              min={1}
                              max={200}
                              value={governance.summoned}
                              onChange={(e) => setGovernance((p) => ({ ...p, summoned: Math.max(1, Number(e.target.value) || 1) }))}
                              className="acad-input font-mono-code w-16"
                              aria-label="Summoned electors"
                            />
                            <span>/</span>
                            <input
                              type="number"
                              min={0}
                              max={200}
                              value={governance.present}
                              onChange={(e) => setGovernance((p) => ({ ...p, present: Math.max(0, Number(e.target.value) || 0) }))}
                              className="acad-input font-mono-code w-16"
                              aria-label="Present electors"
                            />
                          </div>
                        </InputRow>
                        <InputRow label="Candidate A votes / Candidate B votes">
                          <div className="flex items-center gap-1.5">
                            <input
                              type="number"
                              min={0}
                              max={200}
                              value={governance.topVotes}
                              onChange={(e) => setGovernance((p) => ({ ...p, topVotes: Math.max(0, Number(e.target.value) || 0) }))}
                              className="acad-input font-mono-code w-16"
                              aria-label="Candidate A votes"
                            />
                            <span>/</span>
                            <input
                              type="number"
                              min={0}
                              max={200}
                              value={governance.runnerUpVotes}
                              onChange={(e) => setGovernance((p) => ({ ...p, runnerUpVotes: Math.max(0, Number(e.target.value) || 0) }))}
                              className="acad-input font-mono-code w-16"
                              aria-label="Candidate B votes"
                            />
                          </div>
                        </InputRow>
                        <CheckRow
                          checked={governance.topCandidateSeniorByAge}
                          onChange={(v) => setGovernance((p) => ({ ...p, topCandidateSeniorByAge: v }))}
                          label="Candidate A is senior by age (3rd-ballot tie-breaker, c. 119 n. 1°)"
                        />
                      </>
                    ) : (
                      <>
                        <InputRow label="Votes for candidate / Total valid votes (≥ 2/3)">
                          <div className="flex items-center gap-1.5">
                            <input
                              type="number"
                              min={0}
                              max={200}
                              value={governance.votesForCandidate}
                              onChange={(e) => setGovernance((p) => ({ ...p, votesForCandidate: Math.max(0, Number(e.target.value) || 0) }))}
                              className="acad-input font-mono-code w-16"
                              aria-label="Votes for postulated candidate"
                            />
                            <span>/</span>
                            <input
                              type="number"
                              min={1}
                              max={200}
                              value={governance.totalValidVotes}
                              onChange={(e) => setGovernance((p) => ({ ...p, totalValidVotes: Math.max(1, Number(e.target.value) || 1) }))}
                              className="acad-input font-mono-code w-16"
                              aria-label="Total valid votes"
                            />
                          </div>
                        </InputRow>
                        <CheckRow checked={governance.impedimentDispensable} onChange={(v) => setGovernance((p) => ({ ...p, impedimentDispensable: v }))} label="Canonical impediment is dispensable (c. 180 §1)" />
                        <CheckRow checked={governance.impedimentCustomarilyDispensed} onChange={(v) => setGovernance((p) => ({ ...p, impedimentCustomarilyDispensed: v }))} label="Impediment is customarily dispensed (c. 180 §1)" />
                        <CheckRow checked={governance.expressesPostulationIntent} onChange={(v) => setGovernance((p) => ({ ...p, expressesPostulationIntent: v }))} label="Ballots express postulation intent ('postulo', c. 181 §2)" />
                        <CheckRow checked={governance.sentWithinEightUsefulDays} onChange={(v) => setGovernance((p) => ({ ...p, sentWithinEightUsefulDays: v }))} label="Transmitted to competent authority within 8 useful days (c. 182 §2)" />
                        <CheckRow checked={governance.admittedByCompetentAuthority} onChange={(v) => setGovernance((p) => ({ ...p, admittedByCompetentAuthority: v }))} label="Admitted by competent authority (c. 182 §3)" />
                      </>
                    )}
                  </div>
                </fieldset>
              </>
            )}


            {/* ─── DOMAIN 4: ALIENATION (BOOK V) ─── */}
            {domain === 'alienation' && (
              <>
                <fieldset className="fieldset-90s">
                  <legend className="legend-90s">Asset &amp; Thresholds (cc. 1257, 1291–1292)</legend>
                  <div className="space-y-1">
                    <CheckRow checked={alienation.isPublicJuridicPerson} onChange={(v) => setAlienation((p) => ({ ...p, isPublicJuridicPerson: v }))} label="Owned by a public juridic person (c. 1257 §1)" />
                    <CheckRow checked={alienation.isStablePatrimony} onChange={(v) => setAlienation((p) => ({ ...p, isStablePatrimony: v }))} label="Part of stable patrimony (c. 1291)" />
                    <InputRow label="Nature of asset (c. 1292 §2)">
                      <select
                        value={alienation.assetNature}
                        onChange={(e) => setAlienation((p) => ({ ...p, assetNature: e.target.value as AlienationSimInput['assetNature'] }))}
                        className="acad-select"
                      >
                        <option value="ordinaryAsset">Ordinary temporal asset</option>
                        <option value="exVotoGift">Ex-voto gift (Holy See required)</option>
                        <option value="preciousArtisticOrHistorical">Artistic / historical (Holy See required)</option>
                      </select>
                    </InputRow>
                    <InputRow label="Asset valuation">
                      <input
                        type="number"
                        step={100000}
                        min={0}
                        value={alienation.assetValue}
                        onChange={(e) => setAlienation((p) => ({ ...p, assetValue: Math.max(0, Number(e.target.value) || 0) }))}
                        className="acad-input font-mono-code w-32"
                      />
                    </InputRow>
                    <InputRow label="Conference minimum / maximum sum">
                      <div className="flex items-center gap-1.5">
                        <input type="number" step={50000} min={0} value={alienation.minSum} onChange={(e) => setAlienation((p) => ({ ...p, minSum: Math.max(0, Number(e.target.value) || 0) }))} className="acad-input font-mono-code w-24" />
                        <span>/</span>
                        <input type="number" step={100000} min={0} value={alienation.maxSum} onChange={(e) => setAlienation((p) => ({ ...p, maxSum: Math.max(0, Number(e.target.value) || 0) }))} className="acad-input font-mono-code w-24" />
                      </div>
                    </InputRow>
                  </div>
                </fieldset>

                <fieldset className="fieldset-90s">
                  <legend className="legend-90s">Required Consents &amp; Permissions (c. 1292)</legend>
                  <div className="space-y-0.5">
                    <CheckRow checked={alienation.hasDiocesanBishopPermission} onChange={(v) => setAlienation((p) => ({ ...p, hasDiocesanBishopPermission: v }))} label="Diocesan Bishop permission (c. 1292 §1)" />
                    <CheckRow checked={alienation.hasFinanceCouncilConsent} onChange={(v) => setAlienation((p) => ({ ...p, hasFinanceCouncilConsent: v }))} label="Finance Council consent (cc. 1292 §1, 127 §1)" />
                    <CheckRow checked={alienation.hasCollegeOfConsultorsConsent} onChange={(v) => setAlienation((p) => ({ ...p, hasCollegeOfConsultorsConsent: v }))} label="College of Consultors consent (cc. 1292 §1, 127 §1)" />
                    <CheckRow checked={alienation.hasInterestedPartiesConsent} onChange={(v) => setAlienation((p) => ({ ...p, hasInterestedPartiesConsent: v }))} label="Consent of interested parties (c. 1292 §1)" />
                    <CheckRow checked={alienation.hasHolySeePermission} onChange={(v) => setAlienation((p) => ({ ...p, hasHolySeePermission: v }))} label="Holy See permission (c. 1292 §2)" />
                  </div>
                </fieldset>

                <fieldset className="fieldset-90s">
                  <legend className="legend-90s">Self-Dealing &amp; Kinship Bar (c. 1298)</legend>
                  <div className="space-y-1">
                    <InputRow label="Buyer / lessee relationship">
                      <div className="flex items-center gap-1.5">
                        <select
                          value={alienation.buyerRelation}
                          onChange={(e) => {
                            const nextRel = e.target.value as AlienationSimInput['buyerRelation']
                            setAlienation((p) => ({
                              ...p,
                              buyerRelation: nextRel,
                              buyerKinshipDegree:
                                nextRel === 'collateralKinship'
                                  ? Math.max(2, p.buyerKinshipDegree)
                                  : Math.max(1, p.buyerKinshipDegree),
                            }))
                          }}
                          className="acad-select"
                        >
                          <option value="unrelated">Unrelated third party</option>
                          <option value="administratorSelf">Administrator himself</option>
                          <option value="directKinship">Direct-line relative</option>
                          <option value="collateralKinship">Collateral relative</option>
                        </select>
                        {(alienation.buyerRelation === 'directKinship' || alienation.buyerRelation === 'collateralKinship') && (
                          <input
                            type="number"
                            min={alienation.buyerRelation === 'directKinship' ? 1 : 2}
                            max={6}
                            value={alienation.buyerKinshipDegree}
                            onChange={(e) => {
                              const minDeg = alienation.buyerRelation === 'directKinship' ? 1 : 2
                              setAlienation((p) => ({
                                ...p,
                                buyerKinshipDegree: Math.max(minDeg, Number(e.target.value) || minDeg),
                              }))
                            }}
                            className="acad-input font-mono-code w-14"
                            aria-label="Kinship degree"
                          />
                        )}
                      </div>
                    </InputRow>
                    <CheckRow checked={alienation.isMinimalValueAsset} onChange={(v) => setAlienation((p) => ({ ...p, isMinimalValueAsset: v }))} label="Asset is of minimal value (exception)" />
                    <CheckRow checked={alienation.hasSpecialWrittenPermission1298} onChange={(v) => setAlienation((p) => ({ ...p, hasSpecialWrittenPermission1298: v }))} label="Special written permission granted (c. 1298)" />
                  </div>
                </fieldset>

                <details
                  className="details-90s"
                  open={alienAdvancedOpen}
                  onToggle={(e) => setAlienAdvancedOpen(e.currentTarget.open)}
                >
                  <summary>
                    <span>{alienAdvancedOpen ? '▾' : '▸'} Divisible Asset (c. 1292 §3) &amp; Liceity Formalities (c. 1293)</span>
                  </summary>
                  <div className="space-y-1 p-3">
                    <CheckRow checked={alienation.hasJustCause} onChange={(v) => setAlienation((p) => ({ ...p, hasJustCause: v }))} label="Just cause present (c. 1293 §1 n. 1° — liceity)" />
                    <CheckRow checked={alienation.hasWrittenExpertAppraisal} onChange={(v) => setAlienation((p) => ({ ...p, hasWrittenExpertAppraisal: v }))} label="Written expert appraisal obtained (c. 1293 §1 n. 2° — liceity)" />
                    <CheckRow
                      checked={alienation.isDivisibleAsset}
                      onChange={(v) => setAlienation((p) => ({ ...p, isDivisibleAsset: v, hasPreviouslyAlienatedParts: v }))}
                      label="Divisible asset with previously alienated parts (c. 1292 §3)"
                    />
                    {alienation.isDivisibleAsset && (
                      <div className="space-y-1 pl-5">
                        <CheckRow checked={alienation.priorAlienatedPartsDisclosed} onChange={(v) => setAlienation((p) => ({ ...p, priorAlienatedPartsDisclosed: v }))} label="Prior alienated parts disclosed in request" />
                        <InputRow label="Value of prior alienated parts">
                          <input
                            type="number"
                            step={100000}
                            min={0}
                            value={alienation.previousAlienatedValue}
                            onChange={(e) => setAlienation((p) => ({ ...p, previousAlienatedValue: Math.max(0, Number(e.target.value) || 0) }))}
                            className="acad-input font-mono-code w-32"
                          />
                        </InputRow>
                      </div>
                    )}
                  </div>
                </details>
              </>
            )}

            {/* ─── DOMAIN 5: PROCESSES (BOOK VII + 2015 MITIS IUDEX) ─── */}
            {domain === 'processes' && (
              <>
                <fieldset className="fieldset-90s">
                  <legend className="legend-90s">2015 Mitis Iudex Marriage Nullity (cc. 1433, 1608, 1679–1687)</legend>
                  <div className="space-y-1">
                    <InputRow label="Procedural track">
                      <select
                        value={processes.processTrack}
                        onChange={(e) => setProcesses((p) => ({ ...p, processTrack: e.target.value as ProcessesSimInput['processTrack'] }))}
                        className="acad-select"
                      >
                        <option value="processusBrevior">Briefer process — processus brevior (cc. 1683–1687)</option>
                        <option value="ordinary">Ordinary nullity process (c. 1679)</option>
                      </select>
                    </InputRow>
                    <InputRow label="Deciding judge">
                      <select
                        value={processes.decidingAuthority}
                        onChange={(e) => setProcesses((p) => ({ ...p, decidingAuthority: e.target.value as ProcessesSimInput['decidingAuthority'] }))}
                        className="acad-select"
                      >
                        <option value="diocesanBishop">Diocesan Bishop (c. 1687 §1)</option>
                        <option value="judicialVicar">Judicial Vicar</option>
                        <option value="collegiateTribunal">Collegiate tribunal (3 judges)</option>
                        <option value="singleClericalJudge">Single clerical judge (c. 1673 §4)</option>
                      </select>
                    </InputRow>
                    <CheckRow checked={processes.defenderOfBondCitedOrIntervened} onChange={(v) => setProcesses((p) => ({ ...p, defenderOfBondCitedOrIntervened: v }))} label="Defender of the Bond cited / intervened (c. 1433)" />
                    <CheckRow checked={processes.moralCertitudeAttained} onChange={(v) => setProcesses((p) => ({ ...p, moralCertitudeAttained: v }))} label="Moral certitude attained ex actis et probatis (c. 1608)" />
                    {processes.processTrack === 'processusBrevior' && (
                      <>
                        <CheckRow checked={processes.bothSpousesConsent} onChange={(v) => setProcesses((p) => ({ ...p, bothSpousesConsent: v }))} label="Both spouses petition or consent (c. 1683 n. 1°)" />
                        <CheckRow checked={processes.nullityIsManifest} onChange={(v) => setProcesses((p) => ({ ...p, nullityIsManifest: v }))} label="Nullity is manifest from circumstances (c. 1683 n. 2°)" />
                      </>
                    )}
                    <CheckRow checked={processes.appealFiledInTime} onChange={(v) => setProcesses((p) => ({ ...p, appealFiledInTime: v }))} label="Timely appeal filed (suspends execution)" />
                    {processes.processTrack === 'ordinary' && (
                      <InputRow label="Useful days since publication (> 15)">
                        <input
                          type="number"
                          min={0}
                          max={90}
                          value={processes.usefulDaysSincePublication}
                          onChange={(e) => setProcesses((p) => ({ ...p, usefulDaysSincePublication: Number(e.target.value) || 0 }))}
                          className="acad-input font-mono-code w-16"
                        />
                      </InputRow>
                    )}
                  </div>
                </fieldset>

                <fieldset className="fieldset-90s">
                  <legend className="legend-90s">Competent Forum &amp; Prima Sedes (cc. 1404–1406)</legend>
                  <div className="space-y-1">
                    <InputRow label="Respondent / subject">
                      <select
                        value={processes.respondentStatus}
                        onChange={(e) => setProcesses((p) => ({ ...p, respondentStatus: e.target.value as ProcessesSimInput['respondentStatus'] }))}
                        className="acad-select"
                      >
                        <option value="romanPontiff">Roman Pontiff (c. 1404)</option>
                        <option value="cardinal">Cardinal (c. 1405 §1)</option>
                        <option value="headOfState">Head of State (c. 1405 §1)</option>
                        <option value="bishopPenal">Bishop — penal case (c. 1405 §1)</option>
                        <option value="bishopContentious">Bishop — contentious (c. 1405 §3 Rota)</option>
                        <option value="ordinarySubject">Ordinary member of faithful</option>
                      </select>
                    </InputRow>
                    <InputRow label="Tribunal tier">
                      <select
                        value={processes.tribunalTier}
                        onChange={(e) => setProcesses((p) => ({ ...p, tribunalTier: e.target.value as ProcessesSimInput['tribunalTier'] }))}
                        className="acad-select"
                      >
                        <option value="firstInstance">Diocesan First Instance</option>
                        <option value="secondInstanceAppellate">Metropolitan Appellate</option>
                        <option value="romanRota">Roman Rota</option>
                        <option value="romanPontiff">Roman Pontiff</option>
                      </select>
                    </InputRow>
                  </div>
                </fieldset>

                <fieldset className="fieldset-90s">
                  <legend className="legend-90s">Hierarchical Recourse (cc. 1732–1737)</legend>
                  <div className="space-y-1">
                    <InputRow label="Author of administrative decree">
                      <select
                        value={processes.decreeAuthor}
                        onChange={(e) => setProcesses((p) => ({ ...p, decreeAuthor: e.target.value as ProcessesSimInput['decreeAuthor'] }))}
                        className="acad-select"
                      >
                        <option value="diocesanBishop">Diocesan Bishop</option>
                        <option value="authoritySubjectToBishop">Subordinate authority (exempt §3 n. 1°)</option>
                        <option value="romanPontiff">Roman Pontiff (barred, c. 1732)</option>
                        <option value="ecumenicalCouncil">Ecumenical Council (barred, c. 1732)</option>
                      </select>
                    </InputRow>
                    <InputRow label="Remonstratio (≤ 10d) / Recourse (≤ 15d)">
                      <div className="flex items-center gap-1.5">
                        <input
                          type="number"
                          min={0}
                          max={45}
                          value={processes.remonstratioDays}
                          onChange={(e) => setProcesses((p) => ({ ...p, remonstratioDays: Number(e.target.value) || 0 }))}
                          className="acad-input font-mono-code w-14"
                          aria-label="Remonstratio useful days"
                        />
                        <span>/</span>
                        <input
                          type="number"
                          min={0}
                          max={45}
                          value={processes.recourseDays}
                          onChange={(e) => setProcesses((p) => ({ ...p, recourseDays: Number(e.target.value) || 0 }))}
                          className="acad-input font-mono-code w-14"
                          aria-label="Recourse useful days"
                        />
                      </div>
                    </InputRow>
                  </div>
                </fieldset>
              </>
            )}


            {/* ─── DOMAIN 8: PARTICULAR LAW, GREGORIAN CALENDAR & 2023 VELM ─── */}
            {domain === 'particularLaw' && (
              <>
                <fieldset className="fieldset-90s">
                  <legend className="legend-90s">Evaluator Module</legend>
                  <div className="flex flex-wrap gap-1.5">
                    {(
                      [
                        ['conferences', 'Conference Norms & SST'],
                        ['calendar', 'Gregorian Calendar'],
                        ['velm', '2023 Vos Estis Lux Mundi'],
                      ] as const
                    ).map(([mKey, mLabel]) => (
                      <button
                        key={mKey}
                        type="button"
                        onClick={() => {
                          setParticularSubMode(mKey)
                          setActiveExample('')
                        }}
                        className={`btn-90s ${particularSubMode === mKey ? 'btn-90s-active' : ''}`}
                      >
                        {mLabel}
                      </button>
                    ))}
                  </div>
                </fieldset>

                {particularSubMode === 'calendar' && (
                  <>
                    <fieldset className="fieldset-90s">
                      <legend className="legend-90s">Gregorian Date &amp; Easter Computus (UNLY 1969)</legend>
                      <div className="space-y-2">
                        <InputRow label="Calendar date (YYYY-MM-DD)">
                          <input
                            type="date"
                            value={gregorianCal.dateISO}
                            min="1583-01-01"
                            max="2200-12-31"
                            onChange={(e) => {
                              setActiveExample('')
                              setGregorianCal((c) => ({ ...c, dateISO: e.target.value }))
                            }}
                            className="acad-input font-mono-code w-40"
                            aria-label="Gregorian calendar date"
                          />
                        </InputRow>
                        <InputRow label="Primary jurisdiction">
                          <select
                            value={gregorianCal.jurisdiction}
                            onChange={(e) =>
                              setGregorianCal((c) => ({
                                ...c,
                                jurisdiction: e.target.value as MatrixJurisdictionKey,
                              }))
                            }
                            className="acad-select max-w-[240px]"
                          >
                            <option value="universalCIC">Universal 1983 CIC Baseline</option>
                            <option value="usccb">USCCB (United States)</option>
                            <option value="cccbCanada">CCCB (Canada)</option>
                            <option value="cbcewEnglandWales">CBCEW (England &amp; Wales)</option>
                            <option value="dbkGermany">DBK (Germany)</option>
                          </select>
                        </InputRow>
                        <CheckRow
                          checked={gregorianCal.ascensionThursdayProvince}
                          onChange={(v) =>
                            setGregorianCal((c) => ({ ...c, ascensionThursdayProvince: v }))
                          }
                          label="U.S. province retaining Ascension Thursday (Boston, Hartford, NY, Omaha, Philadelphia)"
                        />
                        <CheckRow
                          checked={gregorianCal.dbkRegionalLander}
                          onChange={(v) => setGregorianCal((c) => ({ ...c, dbkRegionalLander: v }))}
                          label="German regional Länder feasts active (Epiphany, Corpus Christi, Assumption, All Saints)"
                        />
                      </div>
                    </fieldset>
                  </>
                )}

                {particularSubMode === 'velm' && (
                  <>
                    <fieldset className="fieldset-90s">
                      <legend className="legend-90s">2023 Permanent Vos Estis Lux Mundi (Arts. 1 &amp; 6)</legend>
                      <div className="space-y-1.5">
                        <InputRow label="VELM edition">
                          <select
                            value={velm.edition}
                            onChange={(e) =>
                              setVelm((v) => ({ ...v, edition: e.target.value as VelmEditionKey }))
                            }
                            className="acad-select"
                          >
                            <option value="permanent2023">March 25, 2023 Permanent (20 Articles)</option>
                            <option value="adExperimentum2019">May 7, 2019 Ad Experimentum (19 Articles)</option>
                          </select>
                        </InputRow>
                        <label className="block text-[14px]">
                          <span className="mb-0.5 block">Accused office / status (Art. 6 a)–f))</span>
                          <select
                            value={velm.subjectRole}
                            onChange={(e) =>
                              setVelm((v) => ({ ...v, subjectRole: e.target.value as VelmSubjectRoleKey }))
                            }
                            className="acad-select w-full"
                          >
                            <option value="layModeratorInternationalAssoc">Lay Moderator of International Association (2023 Art. 6 f))</option>
                            <option value="diocesanOrEparchialBishop">Diocesan / Eparchial Bishop (Art. 6 a))</option>
                            <option value="metropolitanArchbishop">Metropolitan Archbishop (Art. 6 a) / Art. 8 §2)</option>
                            <option value="cardinal">Cardinal (Art. 6 a))</option>
                            <option value="patriarchOrMajorArchbishop">Eastern Patriarch / Major Archbishop (Art. 6 a) / Art. 9 §5)</option>
                            <option value="papalLegate">Papal Legate (Art. 6 a) / Art. 8 §3)</option>
                            <option value="supremeModeratorConsecrated">Supreme Moderator of ICV / SAL (Art. 6 e) / 2023 Art. 10)</option>
                            <option value="leaderPublicClericalAssocIncardination">Leader of Public Clerical Assoc. w/ Incardination (2023 Art. 6 d))</option>
                            <option value="prelatePersonalPrelature">Prelate of Personal Prelature (Art. 6 c))</option>
                            <option value="pastoralHeadParticularChurchOrOrdinariate">Pastoral Head of Particular Church / Ordinariate (Art. 6 b))</option>
                            <option value="ordinaryClericOrReligious">Ordinary Cleric or Religious (Title I Only)</option>
                          </select>
                        </label>
                        <label className="block text-[14px]">
                          <span className="mb-0.5 block">Alleged conduct (Art. 1 §1 a)–b))</span>
                          <select
                            value={velm.offense}
                            onChange={(e) =>
                              setVelm((v) => ({ ...v, offense: e.target.value as VelmOffenseKindKey }))
                            }
                            className="acad-select w-full"
                          >
                            <option value="sexualDelictWithMinorOrVulnerable_Art1a2">Art. 1 §1 a) ** — Sexual delict w/ minor or vulnerable adult</option>
                            <option value="pornographicImages_Art1a3">Art. 1 §1 a) *** — CSAM / pornographic images (CSAM inversion check)</option>
                            <option value="pornographicInducement_Art1a4">Art. 1 §1 a) **** — Pornographic recruitment / inducement</option>
                            <option value="coercedSexualDelict_Art1a1">Art. 1 §1 a) * — Violence, threat, or abuse of authority</option>
                            <option value="coverUpOrInterference_Art1b">Art. 1 §1 b) — Cover-up / interference w/ civil or canonical investigation</option>
                          </select>
                        </label>
                        <label className="block text-[14px]">
                          <span className="mb-0.5 block">Victim vulnerability category (4-instrument matrix)</span>
                          <select
                            value={velm.vulnerability}
                            onChange={(e) =>
                              setVelm((v) => ({ ...v, vulnerability: e.target.value as VictimVulnerabilityKey }))
                            }
                            className="acad-select w-full"
                          >
                            <option value="minorUnder18">Minor under age 18</option>
                            <option value="habitualTotalLackOfReason">Adult w/ habitual total lack of reason (CCEO c. 1453 §5)</option>
                            <option value="habitualImperfectUseOfReason">Adult w/ habitual imperfect use of reason (SST Art. 6 / CIC c. 1398)</option>
                            <option value="situationalOrPhysicalVulnerableAdult">Situational / physically infirm vulnerable adult (2023 VELM Art. 1 §2 b))</option>
                            <option value="unimpairedAdult">Unimpaired adult</option>
                          </select>
                        </label>
                        <InputRow label="Victim age at delict → at report">
                          <div className="flex items-center gap-1.5">
                            <input
                              type="number"
                              min={0}
                              max={90}
                              value={velm.victimAgeAtDelict}
                              onChange={(e) =>
                                setVelm((v) => ({ ...v, victimAgeAtDelict: Math.max(0, Number(e.target.value) || 0) }))
                              }
                              className="acad-input font-mono-code w-16"
                              aria-label="Victim age at delict"
                            />
                            <span>→</span>
                            <input
                              type="number"
                              min={0}
                              max={110}
                              value={velm.victimAgeAtReport}
                              onChange={(e) =>
                                setVelm((v) => ({ ...v, victimAgeAtReport: Math.max(0, Number(e.target.value) || 0) }))
                              }
                              className="acad-input font-mono-code w-16"
                              aria-label="Victim age at report"
                            />
                          </div>
                        </InputRow>
                      </div>
                    </fieldset>

                    <fieldset className="fieldset-90s">
                      <legend className="legend-90s">Reporting Duty, Seal Immunity &amp; Routing (Arts. 3–15)</legend>
                      <div className="space-y-1.5">
                        <InputRow label="Reporter role (Art. 3)">
                          <select
                            value={velm.reporterRole}
                            onChange={(e) =>
                              setVelm((v) => ({ ...v, reporterRole: e.target.value as ReporterRoleKey }))
                            }
                            className="acad-select"
                          >
                            <option value="cleric">Cleric (mandatory Art. 3 §1)</option>
                            <option value="consecratedOrSALMember">ICV / SAL Member (mandatory Art. 3 §1)</option>
                            <option value="layOfficeHolder">Lay Office-Holder (permissive Art. 3 §2)</option>
                            <option value="layFaithful">Lay Faithful (permissive Art. 3 §2)</option>
                            <option value="victimOrRepresentative">Victim or Representative</option>
                          </select>
                        </InputRow>
                        <InputRow label="Forum of knowledge">
                          <select
                            value={velm.knowledgeSource}
                            onChange={(e) =>
                              setVelm((v) => ({ ...v, knowledgeSource: e.target.value as KnowledgeSourceKey }))
                            }
                            className="acad-select max-w-[230px]"
                          >
                            <option value="externalForum">External forum</option>
                            <option value="sacramentalConfessionSeal">Sacramental Confession seal (c. 983 §1)</option>
                            <option value="nonSacramentalInternalForumMinistry">Non-sacramental internal-forum ministry (2023 Art. 3 §1)</option>
                          </select>
                        </InputRow>
                        <CheckRow
                          checked={velm.stateLawRequiresReporting}
                          onChange={(v) => setVelm((prev) => ({ ...prev, stateLawRequiresReporting: v }))}
                          label="Civil state law mandates reporting (Art. 20 — never overrides seal)"
                        />
                        <CheckRow
                          checked={velm.metropolitanSeeVacant}
                          onChange={(v) => setVelm((prev) => ({ ...prev, metropolitanSeeVacant: v }))}
                          label="Metropolitan See is vacant (routes to senior suffragan, Art. 8 §2)"
                        />
                        <CheckRow
                          checked={velm.metropolitanHasConflictOfInterest}
                          onChange={(v) => setVelm((prev) => ({ ...prev, metropolitanHasConflictOfInterest: v }))}
                          label="Metropolitan conflict of interest (Dicastery appoints investigator, Art. 13 §6)"
                        />
                        <CheckRow
                          checked={velm.isEasternChurch}
                          onChange={(v) => setVelm((prev) => ({ ...prev, isEasternChurch: v }))}
                          label="Eastern Catholic Church sui iuris (Art. 9)"
                        />
                        {velm.isEasternChurch && (
                          <>
                            <CheckRow
                              checked={velm.isPatriarchalOrMajorArchiepiscopal}
                              onChange={(v) => setVelm((prev) => ({ ...prev, isPatriarchalOrMajorArchiepiscopal: v }))}
                              label="Patriarchal or Major Archiepiscopal Church"
                            />
                            <CheckRow
                              checked={velm.insideOwnChurchTerritory}
                              onChange={(v) => setVelm((prev) => ({ ...prev, insideOwnChurchTerritory: v }))}
                              label="Inside proper patriarchal/church territory (uncheck for diaspora Art. 9 §4)"
                            />
                          </>
                        )}
                        <CheckRow
                          checked={velm.inRomeOrSuburbicarianDiocese}
                          onChange={(v) => setVelm((prev) => ({ ...prev, inRomeOrSuburbicarianDiocese: v }))}
                          label="Supreme Moderator resides in Rome / suburbicarian diocese (2023 Art. 10)"
                        />
                        <CheckRow
                          checked={velm.isDDFReservedDelict}
                          onChange={(v) => setVelm((prev) => ({ ...prev, isDDFReservedDelict: v }))}
                          label="DDF-reserved delict under SST Arts. 2–6 (routes Dicastery to DDF)"
                        />
                        <InputRow label="Elapsed days / Instructed limit">
                          <div className="flex items-center gap-1.5">
                            <input
                              type="number"
                              min={0}
                              max={365}
                              value={velm.elapsedDays}
                              onChange={(e) =>
                                setVelm((v) => ({ ...v, elapsedDays: Math.max(0, Number(e.target.value) || 0) }))
                              }
                              className="acad-input font-mono-code w-16"
                              aria-label="Investigation elapsed days"
                            />
                            <span>/</span>
                            <input
                              type="number"
                              min={1}
                              max={365}
                              value={velm.instructedLimitDays}
                              onChange={(e) =>
                                setVelm((v) => ({ ...v, instructedLimitDays: Math.max(1, Number(e.target.value) || 90) }))
                              }
                              className="acad-input font-mono-code w-16"
                              aria-label="Dicastery instructed limit days"
                            />
                          </div>
                        </InputRow>
                        <CheckRow
                          checked={velm.extensionGrantedByDicastery}
                          onChange={(v) => setVelm((prev) => ({ ...prev, extensionGrantedByDicastery: v }))}
                          label="Extension granted by Dicastery for just reasons (Art. 15 §2)"
                        />
                      </div>
                    </fieldset>
                  </>
                )}

                {particularSubMode === 'conferences' && (
                  <>
                    <fieldset className="fieldset-90s">
                      <legend className="legend-90s">Holy Days of Obligation (c. 1246; DDW Prot. n. 51/25)</legend>
                  <div className="space-y-1">
                    <InputRow label="Jurisdiction profile">
                      <select
                        value={particularLaw.profile}
                        onChange={(e) =>
                          setParticularLaw((p) => ({ ...p, profile: e.target.value as ParticularLawProfileKey }))
                        }
                        className="acad-select max-w-[250px]"
                      >
                        <option value="universalBaseline">Universal 1983 CIC baseline (c. 1246 §1)</option>
                        <option value="usccbSundayAscension">USCCB (United States — Sunday Ascension)</option>
                        <option value="usccbThursdayAscension">USCCB (United States — 5 Ascension Thu provinces)</option>
                        <option value="cccbCanada">CCCB (Canada — Jan 1 &amp; Dec 25 weekday only)</option>
                        <option value="cbcewEnglandWales">CBCEW (England &amp; Wales — 2017/2011 norms)</option>
                        <option value="dbkGermany">DBK (Germany — Nationwide Partikularnorm Nr. 15/16)</option>
                        <option value="dbkGermanyRegional">DBK (Germany — Regional Länder feasts active)</option>
                      </select>
                    </InputRow>
                    <InputRow label="Holy Day feast (c. 1246 §1)">
                      <select
                        value={particularLaw.feast}
                        onChange={(e) =>
                          setParticularLaw((p) => ({ ...p, feast: e.target.value as HolyDayFeastKey }))
                        }
                        className="acad-select max-w-[250px]"
                      >
                        {HOLY_DAY_OPTIONS.map((f) => (
                          <option key={f.key} value={f.key}>
                            {f.label} ({f.dateHint})
                          </option>
                        ))}
                      </select>
                    </InputRow>
                    <InputRow label="Day of the week">
                      <select
                        value={particularLaw.dayOfWeek}
                        onChange={(e) =>
                          setParticularLaw((p) => ({ ...p, dayOfWeek: e.target.value as DayOfWeekKey }))
                        }
                        className="acad-select"
                      >
                        {DAY_OF_WEEK_OPTIONS.map((d) => (
                          <option key={d.key} value={d.key}>
                            {d.label}
                          </option>
                        ))}
                      </select>
                    </InputRow>
                    <CheckRow
                      checked={particularLaw.occasionallyTransferred}
                      onChange={(v) => setParticularLaw((p) => ({ ...p, occasionallyTransferred: v }))}
                      label="Occasionally transferred liturgically (e.g. Dec 8 → Mon Dec 9; DDW Prot. n. 51/25)"
                    />
                  </div>
                </fieldset>

                <fieldset className="fieldset-90s">
                  <legend className="legend-90s">Friday Penance (cc. 1250–1253) &amp; USCCB Alienation Tiers</legend>
                  <div className="space-y-1">
                    <InputRow label="Penitential day">
                      <select
                        value={particularLaw.penitentialDay}
                        onChange={(e) =>
                          setParticularLaw((p) => ({ ...p, penitentialDay: e.target.value as PenitentialDayKey }))
                        }
                        className="acad-select"
                      >
                        <option value="nonLentenFriday">Non-Lenten Friday</option>
                        <option value="lentenFriday">Lenten Friday</option>
                        <option value="ashWednesday">Ash Wednesday</option>
                        <option value="goodFriday">Good Friday</option>
                      </select>
                    </InputRow>
                    {(particularLaw.penitentialDay === 'lentenFriday' ||
                      particularLaw.penitentialDay === 'nonLentenFriday') && (
                      <CheckRow
                        checked={particularLaw.isSolemnity}
                        onChange={(v) => setParticularLaw((p) => ({ ...p, isSolemnity: v }))}
                        label="Liturgical solemnity falls on this Friday (c. 1251)"
                      />
                    )}
                    <div className="my-1 border-t" style={{ borderColor: 'var(--rule)' }} />
                    <label className="block text-[14px]">
                      <span className="mb-0.5 block">USCCB diocese tier (2010 c. 1292 §1)</span>
                      <select
                        value={particularLaw.alienationProfile}
                        onChange={(e) =>
                          setParticularLaw((p) => ({ ...p, alienationProfile: e.target.value as AlienationProfileKey }))
                        }
                        className="acad-select w-full"
                      >
                        <option value="usccbStandardDiocese">Diocese &lt; 500k Catholics ($250k–$3.5M)</option>
                        <option value="usccbLargeDiocese">Diocese ≥ 500k Catholics ($750k–$7.5M)</option>
                        <option value="usccbSubordinatePJP">Subordinate PJP / Parish (max $25k or 10%)</option>
                      </select>
                    </label>
                    {particularLaw.alienationProfile === 'usccbSubordinatePJP' && (
                      <InputRow label="Prior-year ordinary income (USD)">
                        <input
                          type="number"
                          step={50000}
                          min={0}
                          value={particularLaw.priorYearIncomeUSD}
                          onChange={(e) =>
                            setParticularLaw((p) => ({ ...p, priorYearIncomeUSD: Math.max(0, Number(e.target.value) || 0) }))
                          }
                          className="acad-input font-mono-code w-32"
                        />
                      </InputRow>
                    )}
                    <InputRow label="Alienated asset value (USD)">
                      <input
                        type="number"
                        step={250000}
                        min={0}
                        value={particularLaw.assetValueUSD}
                        onChange={(e) =>
                          setParticularLaw((p) => ({ ...p, assetValueUSD: Math.max(0, Number(e.target.value) || 0) }))
                        }
                        className="acad-input font-mono-code w-32"
                      />
                    </InputRow>
                    <CheckRow
                      checked={particularLaw.isExVotoOrPrecious}
                      onChange={(v) => setParticularLaw((p) => ({ ...p, isExVotoOrPrecious: v }))}
                      label="Ex-voto gift or precious artistic/historical item (c. 1292 §2 floor)"
                    />
                  </div>
                </fieldset>

                <fieldset className="fieldset-90s">
                  <legend className="legend-90s">
                    Marriage Age (c. 1083 §§1–2) &amp; 2012 DBK Kirchenaustritt Decree
                  </legend>
                  <div className="space-y-1.5">
                    <InputRow label="Couple ages (Male / Female — universal validity 16M/14F)">
                      <div className="flex items-center gap-1.5">
                        <input
                          type="number"
                          min={12}
                          max={90}
                          value={particularLaw.marriageMaleAge}
                          onChange={(e) =>
                            setParticularLaw((p) => ({
                              ...p,
                              marriageMaleAge: Math.max(0, Number(e.target.value) || 0),
                            }))
                          }
                          className="acad-input font-mono-code w-16"
                          aria-label="Marriage male age"
                        />
                        <span>/</span>
                        <input
                          type="number"
                          min={12}
                          max={90}
                          value={particularLaw.marriageFemaleAge}
                          onChange={(e) =>
                            setParticularLaw((p) => ({
                              ...p,
                              marriageFemaleAge: Math.max(0, Number(e.target.value) || 0),
                            }))
                          }
                          className="acad-input font-mono-code w-16"
                          aria-label="Marriage female age"
                        />
                      </div>
                    </InputRow>
                    <CheckRow
                      checked={particularLaw.marriageHasOrdinaryDispensation}
                      onChange={(v) =>
                        setParticularLaw((p) => ({ ...p, marriageHasOrdinaryDispensation: v }))
                      }
                      label="Local Ordinary dispensation from higher conference liceity age (c. 1083 §2)"
                    />
                    <div className="my-1 border-t" style={{ borderColor: 'var(--rule)' }} />
                    <CheckRow
                      checked={particularLaw.declaredCivilKirchenaustritt}
                      onChange={(v) =>
                        setParticularLaw((p) => ({ ...p, declaredCivilKirchenaustritt: v }))
                      }
                      label="Declared civil Kirchenaustritt (2012 DBK General Decree)"
                    />
                    {particularLaw.declaredCivilKirchenaustritt && (
                      <>
                        <CheckRow
                          checked={particularLaw.internalApostasyHeresySchismIntent}
                          onChange={(v) =>
                            setParticularLaw((p) => ({
                              ...p,
                              internalApostasyHeresySchismIntent: v,
                            }))
                          }
                          label="Internal intent of apostasy, heresy, or schism (cc. 751, 1364 §1)"
                        />
                        <CheckRow
                          checked={particularLaw.kirchenaustrittDangerOfDeath}
                          onChange={(v) =>
                            setParticularLaw((p) => ({ ...p, kirchenaustrittDangerOfDeath: v }))
                          }
                          label="In danger of death — emergency absolution & Viaticum (cc. 976, 921)"
                        />
                        <CheckRow
                          checked={particularLaw.kirchenaustrittRepentanceBeforeDeath}
                          onChange={(v) =>
                            setParticularLaw((p) => ({
                              ...p,
                              kirchenaustrittRepentanceBeforeDeath: v,
                            }))
                          }
                          label="Showed sign of repentance before death (restores funeral, c. 1184)"
                        />
                      </>
                    )}
                  </div>
                </fieldset>

                <fieldset className="fieldset-90s">
                  <legend className="legend-90s">2021 Sacramentorum Sanctitatis Tutela (Arts. 1–8)</legend>
                  <div className="space-y-1">
                    <label className="block text-[14px]">
                      <span className="mb-0.5 block">Gravior delict (SST Arts. 2–6)</span>
                      <select
                        value={particularLaw.sstDelict}
                        onChange={(e) =>
                          setParticularLaw((p) => ({ ...p, sstDelict: e.target.value as GraviorDelictKey }))
                        }
                        className="acad-select w-full"
                      >
                        {(Object.keys(SST_DELICT_META) as GraviorDelictKey[]).map((k) => (
                          <option key={k} value={k}>
                            {SST_DELICT_META[k].categoryLabel} — {SST_DELICT_META[k].label}
                          </option>
                        ))}
                      </select>
                    </label>
                    <InputRow label="Offense end year → Evaluation year">
                      <div className="flex items-center gap-1.5">
                        <input
                          type="number"
                          min={1950}
                          max={2100}
                          value={particularLaw.offenseEndYear}
                          onChange={(e) =>
                            setParticularLaw((p) => ({ ...p, offenseEndYear: Number(e.target.value) || 2005 }))
                          }
                          className="acad-input font-mono-code w-20"
                          aria-label="SST offense end year"
                        />
                        <span>→</span>
                        <input
                          type="number"
                          min={1950}
                          max={2100}
                          value={particularLaw.currentYear}
                          onChange={(e) =>
                            setParticularLaw((p) => ({ ...p, currentYear: Number(e.target.value) || 2032 }))
                          }
                          className="acad-input font-mono-code w-20"
                          aria-label="SST current evaluation year"
                        />
                      </div>
                    </InputRow>
                    {particularLaw.sstDelict === 'sixthCmdOffenseWithMinorOrVulnerable' && (
                      <>
                        <CheckRow
                          checked={particularLaw.hasMinorVictimBirthYear}
                          onChange={(v) => setParticularLaw((p) => ({ ...p, hasMinorVictimBirthYear: v }))}
                          label="Minor victim (20-year clock begins at age 18, SST Art. 8 §2)"
                        />
                        {particularLaw.hasMinorVictimBirthYear && (
                          <InputRow label="Minor victim birth year">
                            <input
                              type="number"
                              min={1950}
                              max={2030}
                              value={particularLaw.minorVictimBirthYear}
                              onChange={(e) =>
                                setParticularLaw((p) => ({ ...p, minorVictimBirthYear: Number(e.target.value) || 1995 }))
                              }
                              className="acad-input font-mono-code w-20"
                            />
                          </InputRow>
                        )}
                      </>
                    )}
                    <CheckRow
                      checked={particularLaw.ddfDerogatedPrescription}
                      onChange={(v) => setParticularLaw((p) => ({ ...p, ddfDerogatedPrescription: v }))}
                      label="DDF derogated from prescription in this case (SST Art. 8 §3)"
                    />
                    <InputRow label="Accused rank (SST Art. 1 §2)">
                      <select
                        value={particularLaw.accusedRank}
                        onChange={(e) =>
                          setParticularLaw((p) => ({ ...p, accusedRank: e.target.value as AccusedRankKey }))
                        }
                        className="acad-select"
                      >
                        <option value="layOrSimpleCleric">Priest / deacon / layperson</option>
                        <option value="bishopOrApostolicLegate">Bishop or Apostolic Legate</option>
                        <option value="patriarchOrCardinal">Patriarch or Cardinal</option>
                      </select>
                    </InputRow>
                    {particularLaw.accusedRank !== 'layOrSimpleCleric' && (
                      <CheckRow
                        checked={particularLaw.hasPapalMandateForJudge}
                        onChange={(v) => setParticularLaw((p) => ({ ...p, hasPapalMandateForJudge: v }))}
                        label="Prior mandate of the Roman Pontiff held (SST Art. 1 §2)"
                      />
                    )}
                  </div>
                </fieldset>

                <fieldset className="fieldset-90s">
                  <legend className="legend-90s">2022 Praedicate Evangelium Curial Routing (Arts. 76–200)</legend>
                  <label className="block text-[14px]">
                    <span className="mb-0.5 block">Canonical matter to route</span>
                    <select
                      value={particularLaw.curialMatter}
                      onChange={(e) =>
                        setParticularLaw((p) => ({ ...p, curialMatter: e.target.value as CurialMatterKey }))
                      }
                      className="acad-select w-full"
                    >
                      {(Object.keys(CURIAL_MATTER_META) as CurialMatterKey[]).map((k) => (
                        <option key={k} value={k}>
                          {CURIAL_MATTER_META[k].matterLabel}
                        </option>
                      ))}
                    </select>
                  </label>
                </fieldset>
                  </>
                )}
              </>
            )}


            {/* ─── DOMAIN 9: TEMPORAL STATE MACHINE (TIMELINE) ─── */}
            {domain === 'timeline' && (
              <>
                <fieldset className="fieldset-90s">
                  <legend className="legend-90s">Active Event Trace</legend>
                  <div className="space-y-2">
                    {timelineEvents.length === 0 ? (
                      <p className="text-[14px] italic" style={{ color: 'var(--ink-muted)' }}>
                        Trace is empty (at initialWorld, year 0). Append events below or choose a classic scenario above.
                      </p>
                    ) : (
                      <ol className="divide-y border-t border-b" style={{ borderColor: 'var(--rule)' }}>
                        {timelineEvents.map((ev, idx) => (
                          <li
                            key={`${idx}-${ev.kind}`}
                            className="flex items-center justify-between gap-2 py-1.5 text-[14px]"
                          >
                            <div className="min-w-0">
                              <span className="font-mono-code mr-1.5 text-[12px] font-bold" style={{ color: 'var(--accent)' }}>
                                {idx + 1}.
                              </span>
                              <span style={{ color: 'var(--ink)' }}>{formatEventLabel(ev)}</span>
                              <span className="ml-1.5 font-mono-code text-[11.5px]" style={{ color: 'var(--ink-muted)' }}>
                                {eventToLeanExpr(ev)}
                              </span>
                            </div>
                            <button
                              type="button"
                              onClick={() => {
                                setActiveExample('')
                                setTimelineEvents((prev) => prev.filter((_, i) => i !== idx))
                              }}
                              className="btn-90s font-mono-code shrink-0 text-[11.5px]"
                              aria-label={`Remove step ${idx + 1}`}
                            >
                              ×
                            </button>
                          </li>
                        ))}
                      </ol>
                    )}
                    <div className="flex flex-wrap items-center gap-1.5 pt-1">
                      <button
                        type="button"
                        onClick={() => {
                          setActiveExample('')
                          setTimelineEvents((prev) => prev.slice(0, -1))
                        }}
                        disabled={timelineEvents.length === 0}
                        className="btn-90s"
                      >
                        Remove last
                      </button>
                      <button
                        type="button"
                        onClick={() => {
                          setActiveExample('')
                          setTimelineEvents([])
                        }}
                        disabled={timelineEvents.length === 0}
                        className="btn-90s"
                      >
                        Clear trace
                      </button>
                    </div>
                  </div>
                </fieldset>

                <fieldset className="fieldset-90s">
                  <legend className="legend-90s">Append Sacramental &amp; Matrimonial Events</legend>
                  <div className="flex flex-wrap gap-1.5">
                    {(
                      [
                        ['+ Baptism', { kind: 'receiveBaptism' }],
                        ['+ Confirmation', { kind: 'receiveConfirmation' }],
                        ['+ Ordain deacon', { kind: 'receiveOrdination', grade: 'deacon' }],
                        ['+ Ordain priest', { kind: 'receiveOrdination', grade: 'priest' }],
                        ['+ Dismiss from clerical state', { kind: 'dismissFromClericalState' }],
                        ['+ Papal celibacy dispensation', { kind: 'grantPapalCelibacyDispensation' }],
                        ['+ Consummated marriage', { kind: 'contractValidMarriage', consummated: true }],
                        ['+ Unconsummated marriage', { kind: 'contractValidMarriage', consummated: false }],
                        ['+ Papal super rato', { kind: 'papalDissolveNonConsummated' }],
                        ['+ Spouse dies', { kind: 'spouseDies' }],
                        ['+ Declare marriage null', { kind: 'declareMarriageNull' }],
                        ['+ Reopen (nova propositio)', { kind: 'reopenNovaPropositio', hasNewGraveProofs: true }],
                      ] as [string, CanonicalEventTSM][]
                    ).map(([label, ev]) => (
                      <button
                        key={label}
                        type="button"
                        onClick={() => {
                          setActiveExample('')
                          setTimelineEvents((prev) => [...prev, ev])
                        }}
                        className="btn-90s"
                      >
                        {label}
                      </button>
                    ))}
                  </div>
                </fieldset>

                <fieldset className="fieldset-90s">
                  <legend className="legend-90s">Append Governance &amp; Processus Brevior Events</legend>
                  <div className="flex flex-wrap gap-1.5">
                    {(
                      [
                        ['+ See falls vacant', { kind: 'seeFallsVacant' }],
                        ['+ Elect Diocesan Admin', { kind: 'electDiocesanAdmin' }],
                        ['+ Install new Bishop', { kind: 'installNewBishop' }],
                        ['+ File joint brevior petition', { kind: 'fileJointBreviorPetition' }],
                        ['+ Attempt brevior sentence', { kind: 'attemptBreviorSentence' }],
                      ] as [string, CanonicalEventTSM][]
                    ).map(([label, ev]) => (
                      <button
                        key={label}
                        type="button"
                        onClick={() => {
                          setActiveExample('')
                          setTimelineEvents((prev) => [...prev, ev])
                        }}
                        className="btn-90s"
                      >
                        {label}
                      </button>
                    ))}
                  </div>
                </fieldset>

                <fieldset className="fieldset-90s">
                  <legend className="legend-90s">Append Penal, Prescription &amp; Clock Events</legend>
                  <div className="flex flex-wrap gap-1.5">
                    {(
                      [
                        ['+ Advance 1 yr', { kind: 'advanceYears', n: 1 }],
                        ['+ Advance 2 yrs', { kind: 'advanceYears', n: 2 }],
                        ['+ Advance 5 yrs', { kind: 'advanceYears', n: 5 }],
                        ['+ Commit 3-yr delict', { kind: 'commitDelict', window: { kind: 'threeYr' }, penaltySeverity: 2 }],
                        ['+ Commit 7-yr delict', { kind: 'commitDelict', window: { kind: 'sevenYr' }, penaltySeverity: 5 }],
                        ['+ Commit minor delict (age 12)', { kind: 'commitDelict', window: { kind: 'twentyYrMinor', victimAgeAtDelict: 12 }, penaltySeverity: 4 }],
                        ['+ Issue citation', { kind: 'issueCitation' }],
                        ['+ Grant DDF derogation', { kind: 'grantDDFDerogation' }],
                        ['+ Amend law (sev. 9)', { kind: 'amendPenalLaw', newSeverity: 9 }],
                        ['+ Amend law (sev. 0)', { kind: 'amendPenalLaw', newSeverity: 0 }],
                        ['+ Incur reserved excomm.', { kind: 'incurReservedExcommunication' }],
                        ['+ Enter danger of death', { kind: 'enterDangerOfDeath' }],
                        ['+ Priest absolves in danger', { kind: 'priestAbsolveInDangerOfDeath' }],
                      ] as [string, CanonicalEventTSM][]
                    ).map(([label, ev]) => (
                      <button
                        key={label}
                        type="button"
                        onClick={() => {
                          setActiveExample('')
                          setTimelineEvents((prev) => [...prev, ev])
                        }}
                        className="btn-90s"
                      >
                        {label}
                      </button>
                    ))}
                  </div>
                </fieldset>
              </>
            )}

            {/* ─── DOMAIN 10: OPEN TEXTURE (STRONG KLEENE K3 BILATTICE & PIVOTS) ─── */}
            {domain === 'openTexture' && (
              <>
                <fieldset className="fieldset-90s">
                  <legend className="legend-90s">Canonical Open-Texture Domain</legend>
                  <div className="flex flex-wrap gap-1.5">
                    {(
                      [
                        ['marriage', 'Matrimony (cc. 1084–1103)'],
                        ['penal', 'Penal Latae Sententiae (cc. 1321–1324)'],
                        ['alienation', 'Book V Alienation (cc. 1291–1293)'],
                      ] as [OpenTextureDomainKey, string][]
                    ).map(([k, lbl]) => (
                      <button
                        key={k}
                        type="button"
                        onClick={() => {
                          setActiveExample('')
                          setOpenTexture((p) => ({ ...p, subDomain: k }))
                        }}
                        className={`btn-90s ${openTexture.subDomain === k ? 'btn-90s-active' : ''}`}
                      >
                        {lbl}
                      </button>
                    ))}
                  </div>
                </fieldset>

                {openTexture.subDomain === 'marriage' && (
                  <>
                    <fieldset className="fieldset-90s">
                      <legend className="legend-90s">Objective Black-Letter Facts (Bool)</legend>
                      <div className="space-y-1">
                        <CheckRow
                          checked={openTexture.marriage.hasPriorBond}
                          onChange={(v) =>
                            setOpenTexture((p) => ({ ...p, marriage: { ...p.marriage, hasPriorBond: v } }))
                          }
                          label="Prior valid marriage bond — ligamen (c. 1085)"
                        />
                        <CheckRow
                          checked={openTexture.marriage.hasPerpetualImpotence}
                          onChange={(v) =>
                            setOpenTexture((p) => ({ ...p, marriage: { ...p.marriage, hasPerpetualImpotence: v } }))
                          }
                          label="Antecedent perpetual impotence (c. 1084 §1)"
                        />
                        <CheckRow
                          checked={openTexture.marriage.hasUndispensedConsanguinity}
                          onChange={(v) =>
                            setOpenTexture((p) => ({
                              ...p,
                              marriage: { ...p.marriage, hasUndispensedConsanguinity: v },
                            }))
                          }
                          label="Undispensed diriment consanguinity (c. 1091)"
                        />
                        <CheckRow
                          checked={openTexture.marriage.formSatisfied}
                          onChange={(v) =>
                            setOpenTexture((p) => ({ ...p, marriage: { ...p.marriage, formSatisfied: v } }))
                          }
                          label="Canonical form satisfied or not required (cc. 1108, 1117)"
                        />
                      </div>
                    </fieldset>

                    <fieldset className="fieldset-90s">
                      <legend className="legend-90s">Open-Textured Judicial Facts (K₃ TriVal)</legend>
                      <div className="space-y-1.5">
                        {(
                          [
                            ['lackOfDiscretion', 'Grave defect of discretion (c. 1095 n. 2°)'],
                            ['psychicIncapacity', 'Psychic incapacity (c. 1095 n. 3°)'],
                            ['graveFear', 'Force or grave fear (c. 1103)'],
                            ['simulation', 'Simulation excluding marriage (c. 1101 §2)'],
                          ] as const
                        ).map(([field, lbl]) => (
                          <InputRow key={field} label={lbl}>
                            <select
                              value={openTexture.marriage[field]}
                              onChange={(e) =>
                                setOpenTexture((p) => ({
                                  ...p,
                                  marriage: { ...p.marriage, [field]: e.target.value as TriVal },
                                }))
                              }
                              className="acad-select"
                            >
                              <option value="knownFalse">Known False</option>
                              <option value="openPrudential">Open Prudential</option>
                              <option value="knownTrue">Known True</option>
                            </select>
                          </InputRow>
                        ))}
                      </div>
                    </fieldset>

                    <fieldset className="fieldset-90s">
                      <legend className="legend-90s">
                        Roman Rota Evidentiary Dossier — Dignitas Connubii
                      </legend>
                      <div className="space-y-1.5">
                        <CheckRow
                          checked={!!openTexture.marriage.rota?.enabled}
                          onChange={(v) =>
                            setOpenTexture((p) => ({
                              ...p,
                              marriage: {
                                ...p.marriage,
                                rota: { ...(p.marriage.rota ?? INIT_ROTA_EVIDENCE), enabled: v },
                              },
                            }))
                          }
                          label="Apply Roman Rota dossier (resolveOpenMarriageByRotaEvidence)"
                        />
                        {openTexture.marriage.rota?.enabled && (
                          <>
                            <InputRow label="Judicial certitude degree (DC Art. 247; Pius XII 1942)">
                              <select
                                value={openTexture.marriage.rota.certitudeDegree}
                                onChange={(e) =>
                                  setOpenTexture((p) => ({
                                    ...p,
                                    marriage: {
                                      ...p.marriage,
                                      rota: {
                                        ...(p.marriage.rota ?? INIT_ROTA_EVIDENCE),
                                        certitudeDegree: e.target.value as CertitudeDegreeKey,
                                      },
                                    },
                                  }))
                                }
                                className="acad-select"
                              >
                                <option value="mereProbability">Mere probability</option>
                                <option value="preponderanceOfEvidence">Preponderance of evidence</option>
                                <option value="moralCertitude">Moral certitude (required)</option>
                                <option value="absoluteCertitude">Absolute certitude</option>
                              </select>
                            </InputRow>
                            <CheckRow
                              checked={openTexture.marriage.rota.derivedFromActsAndProofs}
                              onChange={(v) =>
                                setOpenTexture((p) => ({
                                  ...p,
                                  marriage: {
                                    ...p.marriage,
                                    rota: {
                                      ...(p.marriage.rota ?? INIT_ROTA_EVIDENCE),
                                      derivedFromActsAndProofs: v,
                                    },
                                  },
                                }))
                              }
                              label="Derived ex actis et probatis (DC Art. 247 §3; c. 1608 §2)"
                            />
                            <CheckRow
                              checked={openTexture.marriage.rota.excludesPrudentPositiveDoubt}
                              onChange={(v) =>
                                setOpenTexture((p) => ({
                                  ...p,
                                  marriage: {
                                    ...p.marriage,
                                    rota: {
                                      ...(p.marriage.rota ?? INIT_ROTA_EVIDENCE),
                                      excludesPrudentPositiveDoubt: v,
                                    },
                                  },
                                }))
                              }
                              label="Excludes every prudent positive doubt of error (DC Art. 247 §2)"
                            />
                            <div className="my-1 border-t" style={{ borderColor: 'var(--rule)' }} />
                            <InputRow label="c. 1095 clinical threshold (JPII 1987/1988 Rota)">
                              <select
                                value={openTexture.marriage.rota.impairmentKind}
                                onChange={(e) =>
                                  setOpenTexture((p) => ({
                                    ...p,
                                    marriage: {
                                      ...p.marriage,
                                      rota: {
                                        ...(p.marriage.rota ?? INIT_ROTA_EVIDENCE),
                                        impairmentKind: e.target.value as PsychicImpairmentKindKey,
                                      },
                                    },
                                  }))
                                }
                                className="acad-select"
                              >
                                <option value="trueIncapacity">True canonical incapacity (incapacitas)</option>
                                <option value="mereDifficulty">Mere psychological difficulty (difficultas)</option>
                                <option value="noAnomaly">No psychic anomaly</option>
                              </select>
                            </InputRow>
                            <CheckRow
                              checked={
                                openTexture.marriage.rota.antecedentToWedding &&
                                openTexture.marriage.rota.gravePsychicAnomaly
                              }
                              onChange={(v) =>
                                setOpenTexture((p) => ({
                                  ...p,
                                  marriage: {
                                    ...p.marriage,
                                    rota: {
                                      ...(p.marriage.rota ?? INIT_ROTA_EVIDENCE),
                                      antecedentToWedding: v,
                                      gravePsychicAnomaly: v,
                                    },
                                  },
                                }))
                              }
                              label="Antecedent grave psychic anomaly at consent (DC Art. 209 §1)"
                            />
                            <CheckRow
                              checked={openTexture.marriage.rota.affectsCriticalDiscretion}
                              onChange={(v) =>
                                setOpenTexture((p) => ({
                                  ...p,
                                  marriage: {
                                    ...p.marriage,
                                    rota: {
                                      ...(p.marriage.rota ?? INIT_ROTA_EVIDENCE),
                                      affectsCriticalDiscretion: v,
                                    },
                                  },
                                }))
                              }
                              label="Gravely impairs critical discretion of judgment (c. 1095 n. 2°)"
                            />
                            <CheckRow
                              checked={openTexture.marriage.rota.preventsAssumingEssentialObligations}
                              onChange={(v) =>
                                setOpenTexture((p) => ({
                                  ...p,
                                  marriage: {
                                    ...p.marriage,
                                    rota: {
                                      ...(p.marriage.rota ?? INIT_ROTA_EVIDENCE),
                                      preventsAssumingEssentialObligations: v,
                                    },
                                  },
                                }))
                              }
                              label="Prevents assuming essential obligations (c. 1095 n. 3°)"
                            />
                            <CheckRow
                              checked={
                                openTexture.marriage.rota.courtExpertEmployed &&
                                openTexture.marriage.rota.adheresToChristianAnthropology &&
                                openTexture.marriage.rota.answeredArt209Questions
                              }
                              onChange={(v) =>
                                setOpenTexture((p) => ({
                                  ...p,
                                  marriage: {
                                    ...p.marriage,
                                    rota: {
                                      ...(p.marriage.rota ?? INIT_ROTA_EVIDENCE),
                                      courtExpertEmployed: v,
                                      adheresToChristianAnthropology: v,
                                      answeredArt209Questions: v,
                                    },
                                  },
                                }))
                              }
                              label="Court-appointed expert compliant (DC Arts. 203–209; c. 1678 §3)"
                            />
                            <div className="my-1 border-t" style={{ borderColor: 'var(--rule)' }} />
                            <CheckRow
                              checked={openTexture.marriage.rota.positiveActOfWill}
                              onChange={(v) =>
                                setOpenTexture((p) => ({
                                  ...p,
                                  marriage: {
                                    ...p.marriage,
                                    rota: {
                                      ...(p.marriage.rota ?? INIT_ROTA_EVIDENCE),
                                      positiveActOfWill: v,
                                    },
                                  },
                                }))
                              }
                              label="Positive act of will excluding marriage/element (c. 1101 §2)"
                            />
                            {openTexture.marriage.rota.positiveActOfWill && (
                              <InputRow label="Excluded essential element (c. 1101 §2)">
                                <select
                                  value={openTexture.marriage.rota.excludedEssentialElement}
                                  onChange={(e) =>
                                    setOpenTexture((p) => ({
                                      ...p,
                                      marriage: {
                                        ...p.marriage,
                                        rota: {
                                          ...(p.marriage.rota ?? INIT_ROTA_EVIDENCE),
                                          excludedEssentialElement: e.target
                                            .value as ExcludedEssentialElementKey,
                                        },
                                      },
                                    }))
                                  }
                                  className="acad-select"
                                >
                                  <option value="totalMarriage">Total simulation (matrimonium ipsum)</option>
                                  <option value="bonumProlis">Bonum prolis (offspring)</option>
                                  <option value="bonumFidei">Bonum fidei (fidelity / unity)</option>
                                  <option value="bonumSacramenti">Bonum sacramenti (indissolubility)</option>
                                  <option value="bonumConiugum">Bonum coniugum (good of spouses)</option>
                                  <option value="none">None specified</option>
                                </select>
                              </InputRow>
                            )}
                            <CheckRow
                              checked={
                                openTexture.marriage.rota.extrinsicAndGraveFear &&
                                openTexture.marriage.rota.compelledToChooseMarriage
                              }
                              onChange={(v) =>
                                setOpenTexture((p) => ({
                                  ...p,
                                  marriage: {
                                    ...p.marriage,
                                    rota: {
                                      ...(p.marriage.rota ?? INIT_ROTA_EVIDENCE),
                                      extrinsicAndGraveFear: v,
                                      compelledToChooseMarriage: v,
                                    },
                                  },
                                }))
                              }
                              label="Extrinsic grave fear compelling marriage (c. 1103)"
                            />
                          </>
                        )}
                      </div>
                    </fieldset>
                  </>
                )}

                {openTexture.subDomain === 'penal' && (
                  <>
                    <fieldset className="fieldset-90s">
                      <legend className="legend-90s">Objective Black-Letter Facts (cc. 11, 1314, 1323–1324)</legend>
                      <div className="space-y-1">
                        <CheckRow
                          checked={openTexture.penal.isCatholic}
                          onChange={(v) =>
                            setOpenTexture((p) => ({ ...p, penal: { ...p.penal, isCatholic: v } }))
                          }
                          label="Subject is Catholic (c. 11)"
                        />
                        <CheckRow
                          checked={openTexture.penal.isLataeDelict}
                          onChange={(v) =>
                            setOpenTexture((p) => ({ ...p, penal: { ...p.penal, isLataeDelict: v } }))
                          }
                          label="Committed delict carries latae sententiae penalty (c. 1314)"
                        />
                        <InputRow label="Offender age (years; < 18 strictly shielded)">
                          <input
                            type="number"
                            min={0}
                            max={100}
                            value={openTexture.penal.age}
                            onChange={(e) =>
                              setOpenTexture((p) => ({
                                ...p,
                                penal: { ...p.penal, age: Math.max(0, Number(e.target.value) || 0) },
                              }))
                            }
                            className="acad-input font-mono-code w-16"
                          />
                        </InputRow>
                      </div>
                    </fieldset>

                    <fieldset className="fieldset-90s">
                      <legend className="legend-90s">Open-Textured Judicial Facts (K₃ TriVal)</legend>
                      <div className="space-y-1.5">
                        {(
                          [
                            ['hasDolus', 'Deliberate dolus (c. 1321 §2)'],
                            ['actedUnderGraveFear', 'Compulsion of grave fear (c. 1324 §1 n. 5°)'],
                            ['imperfectUseOfReason', 'Imperfect use of reason (c. 1324 §1 n. 1°)'],
                          ] as const
                        ).map(([field, lbl]) => (
                          <InputRow key={field} label={lbl}>
                            <select
                              value={openTexture.penal[field]}
                              onChange={(e) =>
                                setOpenTexture((p) => ({
                                  ...p,
                                  penal: { ...p.penal, [field]: e.target.value as TriVal },
                                }))
                              }
                              className="acad-select"
                            >
                              <option value="knownFalse">Known False</option>
                              <option value="openPrudential">Open Prudential</option>
                              <option value="knownTrue">Known True</option>
                            </select>
                          </InputRow>
                        ))}
                      </div>
                    </fieldset>
                  </>
                )}

                {openTexture.subDomain === 'alienation' && (
                  <>
                    <fieldset className="fieldset-90s">
                      <legend className="legend-90s">Black-Letter Validity Controls (cc. 1291–1292)</legend>
                      <div className="space-y-1">
                        <CheckRow
                          checked={openTexture.alienation.isPublicStablePatrimony}
                          onChange={(v) =>
                            setOpenTexture((p) => ({
                              ...p,
                              alienation: { ...p.alienation, isPublicStablePatrimony: v },
                            }))
                          }
                          label="Public juridic person stable patrimony (cc. 1257 §1, 1291)"
                        />
                        <InputRow label="Asset value / max sum (USD)">
                          <div className="flex items-center gap-1.5">
                            <input
                              type="number"
                              step={250000}
                              min={0}
                              value={openTexture.alienation.assetValue}
                              onChange={(e) =>
                                setOpenTexture((p) => ({
                                  ...p,
                                  alienation: { ...p.alienation, assetValue: Math.max(0, Number(e.target.value) || 0) },
                                }))
                              }
                              className="acad-input font-mono-code w-28"
                              aria-label="Alienation asset value"
                            />
                            <span>/</span>
                            <input
                              type="number"
                              step={250000}
                              min={0}
                              value={openTexture.alienation.maxSum}
                              onChange={(e) =>
                                setOpenTexture((p) => ({
                                  ...p,
                                  alienation: { ...p.alienation, maxSum: Math.max(0, Number(e.target.value) || 0) },
                                }))
                              }
                              className="acad-input font-mono-code w-28"
                              aria-label="Alienation max sum"
                            />
                          </div>
                        </InputRow>
                        <CheckRow
                          checked={openTexture.alienation.isExVotoOrPreciousArt}
                          onChange={(v) =>
                            setOpenTexture((p) => ({
                              ...p,
                              alienation: { ...p.alienation, isExVotoOrPreciousArt: v },
                            }))
                          }
                          label="Ex-voto gift or precious artistic/historical item (c. 1292 §2)"
                        />
                        <CheckRow
                          checked={openTexture.alienation.hasDiocesanBishopPermission}
                          onChange={(v) =>
                            setOpenTexture((p) => ({
                              ...p,
                              alienation: { ...p.alienation, hasDiocesanBishopPermission: v },
                            }))
                          }
                          label="Diocesan Bishop permission held (c. 1292 §1)"
                        />
                        <CheckRow
                          checked={openTexture.alienation.hasFinanceCouncilConsent}
                          onChange={(v) =>
                            setOpenTexture((p) => ({
                              ...p,
                              alienation: { ...p.alienation, hasFinanceCouncilConsent: v },
                            }))
                          }
                          label="Finance Council consent held (c. 1292 §1)"
                        />
                        <CheckRow
                          checked={openTexture.alienation.hasCollegeOfConsultorsConsent}
                          onChange={(v) =>
                            setOpenTexture((p) => ({
                              ...p,
                              alienation: { ...p.alienation, hasCollegeOfConsultorsConsent: v },
                            }))
                          }
                          label="College of Consultors consent held (c. 1292 §1)"
                        />
                        <CheckRow
                          checked={openTexture.alienation.hasHolySeePermission}
                          onChange={(v) =>
                            setOpenTexture((p) => ({
                              ...p,
                              alienation: { ...p.alienation, hasHolySeePermission: v },
                            }))
                          }
                          label="Holy See permission held (c. 1292 §2)"
                        />
                        <CheckRow
                          checked={openTexture.alienation.disclosedPriorDivisibleParts}
                          onChange={(v) =>
                            setOpenTexture((p) => ({
                              ...p,
                              alienation: { ...p.alienation, disclosedPriorDivisibleParts: v },
                            }))
                          }
                          label="Prior alienated divisible parts disclosed (c. 1292 §3)"
                        />
                      </div>
                    </fieldset>

                    <fieldset className="fieldset-90s">
                      <legend className="legend-90s">Open-Textured Liceity Judgments (c. 1293 §1)</legend>
                      <div className="space-y-1.5">
                        <InputRow label="Just cause — urgent necessity / utility (c. 1293 §1 n. 1°)">
                          <select
                            value={openTexture.alienation.hasJustCause}
                            onChange={(e) =>
                              setOpenTexture((p) => ({
                                ...p,
                                alienation: { ...p.alienation, hasJustCause: e.target.value as TriVal },
                              }))
                            }
                            className="acad-select"
                          >
                            <option value="knownFalse">Known False</option>
                            <option value="openPrudential">Open Prudential</option>
                            <option value="knownTrue">Known True</option>
                          </select>
                        </InputRow>
                        <InputRow label="Written expert appraisal (c. 1293 §1 n. 2°)">
                          <select
                            value={openTexture.alienation.hasWrittenExpertAppraisal}
                            onChange={(e) =>
                              setOpenTexture((p) => ({
                                ...p,
                                alienation: { ...p.alienation, hasWrittenExpertAppraisal: e.target.value as TriVal },
                              }))
                            }
                            className="acad-select"
                          >
                            <option value="knownFalse">Known False</option>
                            <option value="openPrudential">Open Prudential</option>
                            <option value="knownTrue">Known True</option>
                          </select>
                        </InputRow>
                      </div>
                    </fieldset>
                  </>
                )}
              </>
            )}

            {/* ─── DOMAIN 11: CONCLAVE & EASTERN PATRIARCHAL AUTONOMY ─── */}
            {domain === 'conclaveEastern' && (
              <>
                <fieldset className="fieldset-90s">
                  <legend className="legend-90s">Constitutional Mode</legend>
                  <div className="flex flex-wrap gap-1.5">
                    {(
                      [
                        ['conclave', 'Papal Interregnum & Conclave'],
                        ['eastern', 'Eastern Patriarchal Autonomy'],
                      ] as [ConclaveEasternSubMode, string][]
                    ).map(([sub, lbl]) => (
                      <button
                        key={sub}
                        type="button"
                        onClick={() =>
                          setConclaveEastern((p) => ({ ...p, subMode: sub }))
                        }
                        className={`btn-90s ${conclaveEastern.subMode === sub ? 'btn-90s-active' : ''}`}
                      >
                        {lbl}
                      </button>
                    ))}
                  </div>
                </fieldset>

                {conclaveEastern.subMode === 'conclave' && (
                  <>
                    <fieldset className="fieldset-90s">
                      <legend className="legend-90s">
                        Sede Apostolica Vacante &amp; Curial Continuity (UDG Art. 14; CIC cc. 335, 340)
                      </legend>
                      <div className="space-y-1.5">
                        <CheckRow
                          checked={conclaveEastern.conclave.apostolicSeeVacant}
                          onChange={(v) =>
                            setConclaveEastern((p) => ({
                              ...p,
                              conclave: { ...p.conclave, apostolicSeeVacant: v },
                            }))
                          }
                          label="Apostolic See vacant (sede apostolica vacante)"
                        />
                        <InputRow label="Roman Curia office (UDG Art. 14)">
                          <select
                            value={conclaveEastern.conclave.curialOffice}
                            onChange={(e) =>
                              setConclaveEastern((p) => ({
                                ...p,
                                conclave: {
                                  ...p.conclave,
                                  curialOffice: e.target.value as CurialInterregnumOfficeKey,
                                },
                              }))
                            }
                            className="acad-select max-w-[260px]"
                          >
                            {(Object.keys(CURIAL_OFFICE_META) as CurialInterregnumOfficeKey[]).map((k) => (
                              <option key={k} value={k}>
                                {CURIAL_OFFICE_META[k].label}
                              </option>
                            ))}
                          </select>
                        </InputRow>
                        <CheckRow
                          checked={conclaveEastern.conclave.ecumenicalCouncilInSession}
                          onChange={(v) =>
                            setConclaveEastern((p) => ({
                              ...p,
                              conclave: { ...p.conclave, ecumenicalCouncilInSession: v },
                            }))
                          }
                          label="Ecumenical Council in session (interrupted ipso iure, c. 340)"
                        />
                        <CheckRow
                          checked={conclaveEastern.conclave.attemptingPapalInnovation}
                          onChange={(v) =>
                            setConclaveEastern((p) => ({
                              ...p,
                              conclave: { ...p.conclave, attemptingPapalInnovation: v },
                            }))
                          }
                          label="Attempting universal governance innovation (barred, c. 335)"
                        />
                        <CheckRow
                          checked={conclaveEastern.conclave.penitentHasReservedCensure}
                          onChange={(v) =>
                            setConclaveEastern((p) => ({
                              ...p,
                              conclave: { ...p.conclave, penitentHasReservedCensure: v },
                            }))
                          }
                          label="Penitent under Apostolic-See-reserved latae sententiae censure"
                        />
                        <CheckRow
                          checked={conclaveEastern.conclave.internalForumPenitentiaryReq}
                          onChange={(v) =>
                            setConclaveEastern((p) => ({
                              ...p,
                              conclave: { ...p.conclave, internalForumPenitentiaryReq: v },
                            }))
                          }
                          label="Internal-forum petition submitted to Apostolic Penitentiary"
                        />
                      </div>
                    </fieldset>

                    <fieldset className="fieldset-90s">
                      <legend className="legend-90s">
                        Elector Age Boundary &amp; Opening Window (UDG Arts. 33, 37; 2013 Normas nonnullas)
                      </legend>
                      <div className="space-y-1.5">
                        <InputRow label="Statutory conclave regime">
                          <select
                            value={conclaveEastern.conclave.conclaveRegime}
                            onChange={(e) =>
                              setConclaveEastern((p) => ({
                                ...p,
                                conclave: {
                                  ...p.conclave,
                                  conclaveRegime: e.target.value as ConclaveRegimeKey,
                                },
                              }))
                            }
                            className="acad-select max-w-[260px]"
                          >
                            {(Object.keys(CONCLAVE_REGIME_META) as ConclaveRegimeKey[]).map((k) => (
                              <option key={k} value={k}>
                                {CONCLAVE_REGIME_META[k].label}
                              </option>
                            ))}
                          </select>
                        </InputRow>
                        <InputRow label="Cardinal age on day See fell vacant (Art. 33)">
                          <input
                            type="number"
                            min={30}
                            max={100}
                            value={conclaveEastern.conclave.cardinalAgeOnVacancyDay}
                            onChange={(e) =>
                              setConclaveEastern((p) => ({
                                ...p,
                                conclave: {
                                  ...p.conclave,
                                  cardinalAgeOnVacancyDay: Math.max(0, Number(e.target.value) || 0),
                                },
                              }))
                            }
                            className="acad-input font-mono-code w-20"
                          />
                        </InputRow>
                        <CheckRow
                          checked={conclaveEastern.conclave.cardinalTurns80BeforeConclave}
                          onChange={(v) =>
                            setConclaveEastern((p) => ({
                              ...p,
                              conclave: { ...p.conclave, cardinalTurns80BeforeConclave: v },
                            }))
                          }
                          label="Cardinal turns 80 during interregnum before Conclave opens"
                        />
                        <CheckRow
                          checked={conclaveEastern.conclave.cardinalLostElectoralRight}
                          onChange={(v) =>
                            setConclaveEastern((p) => ({
                              ...p,
                              conclave: { ...p.conclave, cardinalLostElectoralRight: v },
                            }))
                          }
                          label="Cardinal lost active electoral voice"
                        />
                        <InputRow label="Days from vacancy to Conclave opening">
                          <input
                            type="number"
                            min={1}
                            max={30}
                            value={conclaveEastern.conclave.daysVacancyToConclave}
                            onChange={(e) =>
                              setConclaveEastern((p) => ({
                                ...p,
                                conclave: {
                                  ...p.conclave,
                                  daysVacancyToConclave: Math.max(1, Number(e.target.value) || 1),
                                },
                              }))
                            }
                            className="acad-input font-mono-code w-20"
                          />
                        </InputRow>
                        <CheckRow
                          checked={conclaveEastern.conclave.allElectorsPresent}
                          onChange={(v) =>
                            setConclaveEastern((p) => ({
                              ...p,
                              conclave: { ...p.conclave, allElectorsPresent: v },
                            }))
                          }
                          label="All Cardinal electors present in Rome (2013 Normas nonnullas)"
                        />
                      </div>
                    </fieldset>

                    <fieldset className="fieldset-90s">
                      <legend className="legend-90s">
                        Ballot Quorum &amp; Non-Bishop Elect (UDG Arts. 62, 75, 88; CIC c. 332 §1)
                      </legend>
                      <div className="space-y-1.5">
                        <InputRow label="Ballot number / Electors present / Top votes">
                          <div className="flex items-center gap-1.5">
                            <input
                              type="number"
                              min={1}
                              max={100}
                              value={conclaveEastern.conclave.ballotNumber}
                              onChange={(e) =>
                                setConclaveEastern((p) => ({
                                  ...p,
                                  conclave: { ...p.conclave, ballotNumber: Math.max(1, Number(e.target.value) || 1) },
                                }))
                              }
                              className="acad-input font-mono-code w-16"
                              aria-label="Ballot number"
                            />
                            <span>/</span>
                            <input
                              type="number"
                              min={1}
                              max={200}
                              value={conclaveEastern.conclave.electorsPresent}
                              onChange={(e) =>
                                setConclaveEastern((p) => ({
                                  ...p,
                                  conclave: { ...p.conclave, electorsPresent: Math.max(1, Number(e.target.value) || 1) },
                                }))
                              }
                              className="acad-input font-mono-code w-16"
                              aria-label="Electors present"
                            />
                            <span>/</span>
                            <input
                              type="number"
                              min={0}
                              max={200}
                              value={conclaveEastern.conclave.topCandidateVotes}
                              onChange={(e) =>
                                setConclaveEastern((p) => ({
                                  ...p,
                                  conclave: { ...p.conclave, topCandidateVotes: Math.max(0, Number(e.target.value) || 0) },
                                }))
                              }
                              className="acad-input font-mono-code w-16"
                              aria-label="Top candidate votes"
                            />
                          </div>
                        </InputRow>
                        <CheckRow
                          checked={conclaveEastern.conclave.runoffActive}
                          onChange={(v) =>
                            setConclaveEastern((p) => ({
                              ...p,
                              conclave: { ...p.conclave, runoffActive: v },
                            }))
                          }
                          label="Two-candidate runoff active (candidates lose active voice)"
                        />
                        {conclaveEastern.conclave.runoffActive && (
                          <InputRow label="Runoff candidates who are electors (excluded)">
                            <input
                              type="number"
                              min={0}
                              max={2}
                              value={conclaveEastern.conclave.runoffCandidatesWhoAreElectors}
                              onChange={(e) =>
                                setConclaveEastern((p) => ({
                                  ...p,
                                  conclave: {
                                    ...p.conclave,
                                    runoffCandidatesWhoAreElectors: Math.max(0, Math.min(2, Number(e.target.value) || 0)),
                                  },
                                }))
                              }
                              className="acad-input font-mono-code w-16"
                            />
                          </InputRow>
                        )}
                        <CheckRow
                          checked={conclaveEastern.conclave.votedForSimpleMajorityMode}
                          onChange={(v) =>
                            setConclaveEastern((p) => ({
                              ...p,
                              conclave: { ...p.conclave, votedForSimpleMajorityMode: v },
                            }))
                          }
                          label="Electors invoked 1996 Art. 75 simple-majority mode (>33 ballots)"
                        />
                        <CheckRow
                          checked={conclaveEastern.conclave.candidateIsBaptizedMale}
                          onChange={(v) =>
                            setConclaveEastern((p) => ({
                              ...p,
                              conclave: { ...p.conclave, candidateIsBaptizedMale: v },
                            }))
                          }
                          label="Candidate is a baptized Catholic male (c. 332 §1, c. 1024)"
                        />
                        <CheckRow
                          checked={conclaveEastern.conclave.candidateAcceptedElection}
                          onChange={(v) =>
                            setConclaveEastern((p) => ({
                              ...p,
                              conclave: { ...p.conclave, candidateAcceptedElection: v },
                            }))
                          }
                          label="Candidate accepted legitimate election (c. 332 §1)"
                        />
                        <CheckRow
                          checked={conclaveEastern.conclave.candidateIsAlreadyBishop}
                          onChange={(v) =>
                            setConclaveEastern((p) => ({
                              ...p,
                              conclave: { ...p.conclave, candidateIsAlreadyBishop: v },
                            }))
                          }
                          label="Candidate is already a consecrated Bishop"
                        />
                        {!conclaveEastern.conclave.candidateIsAlreadyBishop && (
                          <CheckRow
                            checked={conclaveEastern.conclave.consecrationConferredAfterAccept}
                            onChange={(v) =>
                              setConclaveEastern((p) => ({
                                ...p,
                                conclave: { ...p.conclave, consecrationConferredAfterAccept: v },
                              }))
                            }
                            label="Episcopal consecration conferred after acceptance (UDG Art. 88)"
                          />
                        )}
                      </div>
                    </fieldset>
                  </>
                )}

                {conclaveEastern.subMode === 'eastern' && (
                  <>
                    <fieldset className="fieldset-90s">
                      <legend className="legend-90s">
                        Infant Holy Communion &amp; Initiation (CCEO c. 710 ↔ CIC c. 913)
                      </legend>
                      <div className="space-y-1.5">
                        <InputRow label="Recipient age (years)">
                          <input
                            type="number"
                            min={0}
                            max={100}
                            value={conclaveEastern.eastern.ageYears}
                            onChange={(e) =>
                              setConclaveEastern((p) => ({
                                ...p,
                                eastern: { ...p.eastern, ageYears: Math.max(0, Number(e.target.value) || 0) },
                              }))
                            }
                            className="acad-input font-mono-code w-20"
                          />
                        </InputRow>
                        <CheckRow
                          checked={conclaveEastern.eastern.baptized}
                          onChange={(v) =>
                            setConclaveEastern((p) => ({ ...p, eastern: { ...p.eastern, baptized: v } }))
                          }
                          label="Validly baptized (CCEO c. 675 §2 ↔ CIC c. 849)"
                        />
                        <CheckRow
                          checked={conclaveEastern.eastern.chrismated}
                          onChange={(v) =>
                            setConclaveEastern((p) => ({ ...p, eastern: { ...p.eastern, chrismated: v } }))
                          }
                          label="Chrismated with Holy Myron (CCEO cc. 694–697)"
                        />
                        <CheckRow
                          checked={conclaveEastern.eastern.liturgicalCautionsObserved}
                          onChange={(v) =>
                            setConclaveEastern((p) => ({
                              ...p,
                              eastern: { ...p.eastern, liturgicalCautionsObserved: v },
                            }))
                          }
                          label="Liturgical book cautions observed (CCEO c. 710)"
                        />
                        <CheckRow
                          checked={conclaveEastern.eastern.inDangerOfDeath}
                          onChange={(v) =>
                            setConclaveEastern((p) => ({
                              ...p,
                              eastern: { ...p.eastern, inDangerOfDeath: v },
                            }))
                          }
                          label="In danger of death (CIC c. 913 §2)"
                        />
                        <CheckRow
                          checked={conclaveEastern.eastern.hasSufficientKnowledgePrep}
                          onChange={(v) =>
                            setConclaveEastern((p) => ({
                              ...p,
                              eastern: { ...p.eastern, hasSufficientKnowledgePrep: v },
                            }))
                          }
                          label="Sufficient knowledge & careful preparation (CIC c. 913 §1)"
                        />
                        <CheckRow
                          checked={conclaveEastern.eastern.canDiscernBodyOfChrist}
                          onChange={(v) =>
                            setConclaveEastern((p) => ({
                              ...p,
                              eastern: { ...p.eastern, canDiscernBodyOfChrist: v },
                            }))
                          }
                          label="Can distinguish Body of Christ from ordinary food (c. 913 §2)"
                        />
                        <CheckRow
                          checked={conclaveEastern.eastern.canReceiveReverently}
                          onChange={(v) =>
                            setConclaveEastern((p) => ({
                              ...p,
                              eastern: { ...p.eastern, canReceiveReverently: v },
                            }))
                          }
                          label="Can receive Holy Communion reverently (c. 913 §2)"
                        />
                      </div>
                    </fieldset>

                    <fieldset className="fieldset-90s">
                      <legend className="legend-90s">
                        Patriarchal Ordinary Tribunal &amp; Territory (CCEO cc. 1059, 1063 §3, 1065 ↔ CIC c. 1444)
                      </legend>
                      <div className="space-y-1.5">
                        <InputRow label="Church sui iuris governance tier">
                          <select
                            value={conclaveEastern.eastern.churchStructure}
                            onChange={(e) => {
                              const nextStruct = e.target.value as ChurchStructureKey
                              setConclaveEastern((p) => ({
                                ...p,
                                eastern: {
                                  ...p.eastern,
                                  churchStructure: nextStruct,
                                  inPatriarchalChurch: nextStruct === 'patriarchalOrMajorArchiepiscopal',
                                },
                              }))
                            }}
                            className="acad-select max-w-[250px]"
                          >
                            <option value="patriarchalOrMajorArchiepiscopal">
                              Patriarchal / Major Archiepiscopal (c. 152)
                            </option>
                            <option value="metropolitanOrOtherEastern">
                              Metropolitan / Other Eastern Church
                            </option>
                            <option value="latinChurch">Latin Church (CIC)</option>
                          </select>
                        </InputRow>
                        <CheckRow
                          checked={conclaveEastern.eastern.insidePatriarchalTerritory}
                          onChange={(v) =>
                            setConclaveEastern((p) => ({
                              ...p,
                              eastern: { ...p.eastern, insidePatriarchalTerritory: v },
                            }))
                          }
                          label="Inside patriarchal territory (uncheck for diaspora)"
                        />
                        <InputRow label="Judicial instance grade (1st / 2nd / 3rd+)">
                          <input
                            type="number"
                            min={1}
                            max={5}
                            value={conclaveEastern.eastern.instanceLevel}
                            onChange={(e) =>
                              setConclaveEastern((p) => ({
                                ...p,
                                eastern: { ...p.eastern, instanceLevel: Math.max(1, Number(e.target.value) || 1) },
                              }))
                            }
                            className="acad-input font-mono-code w-16"
                          />
                        </InputRow>
                        <CheckRow
                          checked={conclaveEastern.eastern.hasMetropolitanProvince}
                          onChange={(v) =>
                            setConclaveEastern((p) => ({
                              ...p,
                              eastern: { ...p.eastern, hasMetropolitanProvince: v },
                            }))
                          }
                          label="Metropolitan province erected (affects 2nd instance)"
                        />
                        <CheckRow
                          checked={conclaveEastern.eastern.partyInvokesRomanPontiff}
                          onChange={(v) =>
                            setConclaveEastern((p) => ({
                              ...p,
                              eastern: { ...p.eastern, partyInvokesRomanPontiff: v },
                            }))
                          }
                          label="Party invokes direct recourse to Roman Pontiff (c. 1059 §1 / c. 1417 §1)"
                        />
                      </div>
                    </fieldset>

                    <fieldset className="fieldset-90s">
                      <legend className="legend-90s">
                        Patriarchal 2× maxSum Alienation Band (CCEO cc. 1036 §§1–4, 1038 §2 ↔ CIC c. 1292)
                      </legend>
                      <div className="space-y-1.5">
                        <InputRow label="Asset value / Max sum (USD)">
                          <div className="flex items-center gap-1.5">
                            <input
                              type="number"
                              step={250000}
                              min={0}
                              value={conclaveEastern.eastern.assetValueUsd}
                              onChange={(e) =>
                                setConclaveEastern((p) => ({
                                  ...p,
                                  eastern: {
                                    ...p.eastern,
                                    assetValueUsd: Math.max(0, Number(e.target.value) || 0),
                                  },
                                }))
                              }
                              className="acad-input font-mono-code w-28"
                              aria-label="Eastern alienation asset value"
                            />
                            <span>/</span>
                            <input
                              type="number"
                              step={250000}
                              min={0}
                              value={conclaveEastern.eastern.maxSumUsd}
                              onChange={(e) =>
                                setConclaveEastern((p) => ({
                                  ...p,
                                  eastern: {
                                    ...p.eastern,
                                    maxSumUsd: Math.max(0, Number(e.target.value) || 0),
                                  },
                                }))
                              }
                              className="acad-input font-mono-code w-28"
                              aria-label="Eastern alienation maximum sum"
                            />
                          </div>
                        </InputRow>
                        <InputRow label="Owner category (CCEO c. 1036)">
                          <select
                            value={conclaveEastern.eastern.ownerKind}
                            onChange={(e) =>
                              setConclaveEastern((p) => ({
                                ...p,
                                eastern: {
                                  ...p.eastern,
                                  ownerKind: e.target.value as AlienationOwnerKindKey,
                                },
                              }))
                            }
                            className="acad-select"
                          >
                            <option value="eparchyGoods">Eparchy goods</option>
                            <option value="subjectJuridicPerson">Juridic person subject to Bishop</option>
                            <option value="nonSubjectJuridicPerson">Juridic person not subject to Bishop</option>
                          </select>
                        </InputRow>
                        <CheckRow
                          checked={conclaveEastern.eastern.isPrecious || conclaveEastern.eastern.isExVoto}
                          onChange={(v) =>
                            setConclaveEastern((p) => ({
                              ...p,
                              eastern: { ...p.eastern, isPrecious: v, isExVoto: false },
                            }))
                          }
                          label="Precious artistic/historical item or ex-voto gift (c. 1036 §3 / c. 1292 §2)"
                        />
                        <CheckRow
                          checked={conclaveEastern.eastern.hasEparchialConsents}
                          onChange={(v) =>
                            setConclaveEastern((p) => ({
                              ...p,
                              eastern: { ...p.eastern, hasEparchialConsents: v },
                            }))
                          }
                          label="Eparchial / Diocesan Bishop + Finance + Consultors consents held"
                        />
                        <CheckRow
                          checked={conclaveEastern.eastern.hasPatriarchPermanentSynod}
                          onChange={(v) =>
                            setConclaveEastern((p) => ({
                              ...p,
                              eastern: { ...p.eastern, hasPatriarchPermanentSynod: v },
                            }))
                          }
                          label="Patriarch + Permanent Synod consent held (CCEO c. 1036 §2)"
                        />
                        <CheckRow
                          checked={conclaveEastern.eastern.hasPatriarchFullSynod}
                          onChange={(v) =>
                            setConclaveEastern((p) => ({
                              ...p,
                              eastern: { ...p.eastern, hasPatriarchFullSynod: v },
                            }))
                          }
                          label="Patriarch + full Synod of Bishops consent held (CCEO c. 1036 §3)"
                        />
                        <CheckRow
                          checked={conclaveEastern.eastern.hasApostolicSeeConsent}
                          onChange={(v) =>
                            setConclaveEastern((p) => ({
                              ...p,
                              eastern: { ...p.eastern, hasApostolicSeeConsent: v },
                            }))
                          }
                          label="Apostolic See consent / license held (CCEO c. 1036 §4 / CIC c. 1292 §2)"
                        />
                        <CheckRow
                          checked={
                            conclaveEastern.eastern.hadPriorAlienations &&
                            !conclaveEastern.eastern.expressedPriorAlienations
                          }
                          onChange={(v) =>
                            setConclaveEastern((p) => ({
                              ...p,
                              eastern: {
                                ...p.eastern,
                                hadPriorAlienations: v,
                                expressedPriorAlienations: !v,
                              },
                            }))
                          }
                          label="Prior alienations omitted in consent request (invalidates both, c. 1038 §2)"
                        />
                      </div>
                    </fieldset>
                  </>
                )}
              </>
            )}
          </div>
        </div>

        {/* RIGHT PANE: STICKY RULING & FORMAL DERIVATION */}
        <div className="min-w-0 lg:sticky lg:top-[44px] lg:max-h-[calc(100vh-44px)] lg:self-start lg:overflow-y-auto">
          <DerivationSheet
            verdicts={verdicts}
            plainSummary={plainSummary}
            derivation={derivation}
            leanSnippet={leanSnippet}
            onJumpToTheorem={onJumpToTheorem}
          />
        </div>
      </div>
        </>
      )}
    </div>
  )
}
