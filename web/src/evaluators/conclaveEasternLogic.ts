/**
 * Faithful TypeScript mirrors + live Lean 4 #eval snippet generators for:
 * - Mode A: Papal Interregnum & Conclave Constitutional State Machine
 *   (CanonLaw.BlindDiscoveryV2 — Universi Dominici Gregis 1996 + 2007/2013 + CIC cc. 332–340, 359)
 * - Mode B: Eastern Patriarchal Autonomy vs. Latin Code
 *   (CanonLaw.EasternCodeCore — CCEO cc. 710, 1036, 1059, 1063, 1065 vs. CIC cc. 913, 1292, 1417, 1444)
 */
import type { DerivationStep } from './canonicalLogic'

export type ConclaveEasternSubMode = 'conclave' | 'eastern'

// ══════════════════════════════════════════════════════════════════════════════
// MODE A: PAPAL INTERREGNUM & CONCLAVE (CanonLaw.BlindDiscoveryV2)
// ══════════════════════════════════════════════════════════════════════════════

export type CurialInterregnumOfficeKey =
  | 'ddfPrefect'
  | 'bishopsPrefect'
  | 'clergyPrefect'
  | 'signaturaPrefect'
  | 'camerlengo'
  | 'majorPenitentiary'
  | 'vicarGeneralOfRome'

export type ConclaveRegimeKey =
  | 'udg1996'
  | 'post2007_benedictXVI'
  | 'post2013_normasNonnullas'

export const CURIAL_OFFICE_META: Record<
  CurialInterregnumOfficeKey,
  { label: string; continuesSedeVacante: boolean }
> = {
  ddfPrefect: { label: 'Prefect, Dicastery for the Doctrine of the Faith', continuesSedeVacante: false },
  bishopsPrefect: { label: 'Prefect, Dicastery for Bishops', continuesSedeVacante: false },
  clergyPrefect: { label: 'Prefect, Dicastery for the Clergy', continuesSedeVacante: false },
  signaturaPrefect: { label: 'Prefect, Supreme Tribunal of the Apostolic Signatura', continuesSedeVacante: false },
  camerlengo: { label: 'Camerlengo of Holy Roman Church', continuesSedeVacante: true },
  majorPenitentiary: { label: 'Major Penitentiary (Apostolic Penitentiary)', continuesSedeVacante: true },
  vicarGeneralOfRome: { label: 'Cardinal Vicar General for the Diocese of Rome', continuesSedeVacante: true },
}

export const CONCLAVE_REGIME_META: Record<
  ConclaveRegimeKey,
  { label: string; shortLabel: string; citation: string }
> = {
  udg1996: {
    label: '1996 Universi Dominici Gregis (original Art. 75)',
    shortLabel: '1996 UDG',
    citation: 'UDG (1996) Arts. 37, 62, 75',
  },
  post2007_benedictXVI: {
    label: '2007 De aliquibus mutationibus (permanent 2/3)',
    shortLabel: '2007 Benedict XVI',
    citation: 'De aliquibus mutationibus (2007)',
  },
  post2013_normasNonnullas: {
    label: '2013 Normas nonnullas (permanent 2/3 + early opening)',
    shortLabel: '2013 Normas nonnullas',
    citation: 'Normas nonnullas (2013) Art. 37',
  },
}

export interface ConclaveSimInput {
  apostolicSeeVacant: boolean
  ecumenicalCouncilInSession: boolean
  curialOffice: CurialInterregnumOfficeKey
  attemptingPapalInnovation: boolean
  penitentHasReservedCensure: boolean
  internalForumPenitentiaryReq: boolean
  cardinalAgeOnVacancyDay: number
  daysVacancyToConclave: number
  cardinalTurns80BeforeConclave: boolean
  allElectorsPresent: boolean
  conclaveRegime: ConclaveRegimeKey
  cardinalLostElectoralRight: boolean
  ballotNumber: number
  electorsPresent: number
  runoffActive: boolean
  runoffCandidatesWhoAreElectors: number
  votedForSimpleMajorityMode: boolean
  topCandidateVotes: number
  candidateIsBaptizedMale: boolean
  candidateIsAlreadyBishop: boolean
  candidateAcceptedElection: boolean
  consecrationConferredAfterAccept: boolean
}

export interface ConclaveSimResult {
  cardinalAgeAtConclaveOpen: number
  cardinalIsValidElector: boolean
  conclaveStartTimingValid: boolean
  curialOfficeActive: boolean
  ecumenicalCouncilInterruptedIpsoIure: boolean
  papalInnovationPermitted: boolean
  majorPenitentiaryCanRemitReservedCensure: boolean
  activeVotingElectors: number
  requiredTwoThirdsVotes: number
  ballotElectionValid: boolean
  holdsFullSupremePontificalPower: boolean
  plainSummary: string
  derivation: DerivationStep[]
  leanSnippet: string
}

export function evaluateConclaveSim(d: ConclaveSimInput): ConclaveSimResult {
  const ageAtOpen = d.cardinalTurns80BeforeConclave ? 80 : d.cardinalAgeOnVacancyDay
  const validElector = d.cardinalAgeOnVacancyDay < 80 && !d.cardinalLostElectoralRight

  const standardWindow = d.daysVacancyToConclave >= 15 && d.daysVacancyToConclave <= 20
  const startTimingValid =
    d.conclaveRegime === 'post2013_normasNonnullas'
      ? standardWindow || (d.allElectorsPresent && d.daysVacancyToConclave < 15)
      : standardWindow

  const officeActive = d.apostolicSeeVacant
    ? d.curialOffice === 'camerlengo' ||
      d.curialOffice === 'majorPenitentiary' ||
      d.curialOffice === 'vicarGeneralOfRome'
    : true

  const councilInterrupted = d.apostolicSeeVacant && d.ecumenicalCouncilInSession
  const innovationPermitted = !d.apostolicSeeVacant || !d.attemptingPapalInnovation
  const penitentiaryRemits =
    d.curialOffice === 'majorPenitentiary' &&
    officeActive &&
    d.penitentHasReservedCensure &&
    d.internalForumPenitentiaryReq

  const activeElectors = d.runoffActive
    ? Math.max(0, d.electorsPresent - d.runoffCandidatesWhoAreElectors)
    : d.electorsPresent

  const twoThirds = 3 * d.topCandidateVotes >= 2 * activeElectors
  const simpleMaj = 2 * d.topCandidateVotes > activeElectors
  const requiredTwoThirdsVotes = activeElectors > 0 ? Math.ceil((2 * activeElectors) / 3) : 0

  const ballotValid =
    activeElectors > 0 &&
    d.topCandidateVotes <= activeElectors &&
    (d.conclaveRegime === 'udg1996' && d.ballotNumber > 33 && d.votedForSimpleMajorityMode
      ? simpleMaj
      : twoThirds)

  const holdsPower =
    ballotValid &&
    d.candidateIsBaptizedMale &&
    d.candidateAcceptedElection &&
    (d.candidateIsAlreadyBishop || d.consecrationConferredAfterAccept)

  const officeMeta = CURIAL_OFFICE_META[d.curialOffice]
  const regimeMeta = CONCLAVE_REGIME_META[d.conclaveRegime]

  const derivation: DerivationStep[] = [
    {
      rule: 'Electoral Age Cutoff (Vacancy Day)',
      canon: 'UDG Art. 33',
      status: validElector ? 'PASS' : 'FAIL',
      detail: validElector
        ? d.cardinalTurns80BeforeConclave
          ? `Cardinal was ${d.cardinalAgeOnVacancyDay} on vacancy day and turns 80 before the Conclave opens (age ${ageAtOpen} at opening): remains a valid elector because UDG Art. 33 fixes the 80th-year boundary on the day the Apostolic See falls vacant.`
          : `Cardinal is ${d.cardinalAgeOnVacancyDay} on vacancy day (< 80) and retains active voice: valid elector.`
        : d.cardinalLostElectoralRight
          ? 'Cardinal has lost active electoral right: barred from voting in Conclave.'
          : `Cardinal already completed 80th year on vacancy day (age ${d.cardinalAgeOnVacancyDay} ≥ 80): strictly barred from electoral voice under UDG Art. 33.`,
      theorem:
        d.cardinalAgeOnVacancyDay >= 80
          ? 'z3_D1b_age_80_on_vacancy_day_always_barred'
          : 'z3_D1_age_80_interregnum_boundary',
      module: 'BlindDiscoveryV2',
    },
    {
      rule: 'Conclave Opening Window',
      canon: d.conclaveRegime === 'post2013_normasNonnullas' ? '2013 Normas nonnullas Art. 37' : 'UDG Art. 37',
      status: startTimingValid ? 'PASS' : 'FAIL',
      detail: startTimingValid
        ? d.daysVacancyToConclave < 15
          ? `Day ${d.daysVacancyToConclave} opening valid under 2013 Normas nonnullas because all Cardinal electors are present.`
          : `Day ${d.daysVacancyToConclave} falls within the statutory 15–20 day post-vacancy window.`
        : d.daysVacancyToConclave < 15
          ? `Day ${d.daysVacancyToConclave} is before the 15-day waiting floor (${d.conclaveRegime === 'post2013_normasNonnullas' ? 'not all electors are present yet' : 'pre-2013 UDG Art. 37 does not permit early opening'}).`
          : `Day ${d.daysVacancyToConclave} exceeds the statutory 20-day opening ceiling under UDG Art. 37.`,
      theorem: 'z3_D3c_2013_normas_nonnullas_early_opening',
      module: 'BlindDiscoveryV2',
    },
    {
      rule: 'Curial Office & Interregnum Continuity',
      canon: 'UDG Art. 14; Praedicate Evangelium Arts. 18, 190',
      status: officeActive ? 'PASS' : 'FAIL',
      detail: d.apostolicSeeVacant
        ? officeActive
          ? `${officeMeta.label} continues uninterrupted during sede apostolica vacante by statutory exception (UDG Art. 14).${penitentiaryRemits ? ' Internal-forum remission of Apostolic-See-reserved latae sententiae censure is validly exercisable.' : ''}`
          : `${officeMeta.label} ceases ordinary office automatically upon papal vacancy (UDG Art. 14).`
        : `Apostolic See is full: ${officeMeta.label} exercises ordinary curial authority.`,
      theorem: 'curial_cessation_partition_sede_vacante',
      module: 'BlindDiscoveryV2',
    },
    {
      rule: 'Council Suspension & Nihil Innovetur Guard',
      canon: 'CIC cc. 335, 340, 359',
      status: !innovationPermitted ? 'FAIL' : councilInterrupted ? 'SHIELDED' : 'PASS',
      detail: `${councilInterrupted ? 'Ecumenical Council in session is interrupted ipso iure upon vacancy (c. 340).' : 'No Ecumenical Council interruption triggered.'} ${!innovationPermitted ? 'Universal governance innovation is strictly barred sede vacante (cc. 335, 359).' : 'No unlawful sede vacante universal innovation attempted.'}`,
      theorem: 'z3_D2_curial_cessation_and_major_penitentiary_continuity',
      module: 'BlindDiscoveryV2',
    },
    {
      rule: `Ballot Quorum & Supermajority (${regimeMeta.shortLabel})`,
      canon: regimeMeta.citation,
      status: ballotValid ? 'PASS' : 'FAIL',
      detail:
        activeElectors === 0
          ? 'Zero active voting electors remain.'
          : d.topCandidateVotes > activeElectors
            ? `Invalid tally: ${d.topCandidateVotes} votes exceeds ${activeElectors} active voters.`
            : d.conclaveRegime === 'udg1996' && d.ballotNumber > 33 && d.votedForSimpleMajorityMode
              ? `Ballot #${d.ballotNumber} under 1996 UDG Art. 75 simple-majority runoff (${activeElectors} active voters${d.runoffActive ? `, excluding ${d.runoffCandidatesWhoAreElectors} runoff candidate(s)` : ''}): ${d.topCandidateVotes}/${activeElectors} ${ballotValid ? 'exceeds absolute majority (> 50%)' : 'falls short of absolute majority'}.`
              : `Ballot #${d.ballotNumber} (${activeElectors} active voters${d.runoffActive ? `, excluding ${d.runoffCandidatesWhoAreElectors} runoff candidate(s)` : ''}): requires permanent 2/3 supermajority (≥ ${requiredTwoThirdsVotes}/${activeElectors}); top candidate received ${d.topCandidateVotes} (${ballotValid ? 'meets 2/3 threshold' : 'insufficient — 2007 law bars simple-majority election'}).`,
      theorem:
        d.conclaveRegime === 'udg1996'
          ? 'z3_D3a_2007_supermajority_restoration_contrast'
          : 'z3_D3b_post2007_permanent_two_thirds_invariant',
      module: 'BlindDiscoveryV2',
    },
    {
      rule: 'Acquisition of Supreme Pontifical Power',
      canon: 'CIC c. 332 §1; UDG Art. 88',
      status: holdsPower ? 'PASS' : ballotValid && d.candidateAcceptedElection ? 'SHIELDED' : 'FAIL',
      detail: holdsPower
        ? d.candidateIsAlreadyBishop
          ? 'Validly elected baptized male who is already a bishop acquires full and supreme pontifical power at the instant of acceptance (c. 332 §1).'
          : 'Validly elected non-bishop has accepted election and received episcopal consecration: now holds full and supreme pontifical power (c. 332 §1, UDG Art. 88).'
        : !ballotValid
          ? 'No valid election on this ballot; supreme pontifical power is not conferred.'
          : !d.candidateIsBaptizedMale
            ? 'Candidate lacks baptismal/male capacity for episcopal ordination (c. 332 §1, c. 1024).'
            : !d.candidateAcceptedElection
              ? 'Validly elected candidate has not yet accepted election (c. 332 §1).'
              : 'Non-bishop papal elect has accepted election, yet does NOT hold full supreme pontifical power until episcopal consecration is conferred immediately by the Dean (c. 332 §1, UDG Art. 88).',
      theorem:
        !d.candidateIsAlreadyBishop && !d.consecrationConferredAfterAccept
          ? 'z3_D4b_non_bishop_never_holds_power_before_consecration'
          : 'z3_D4a_non_bishop_papal_elect_power_gap',
      module: 'BlindDiscoveryV2',
    },
  ]

  const plainSummary = holdsPower
    ? `Valid papal election on ballot #${d.ballotNumber} (${d.topCandidateVotes}/${activeElectors} active voters) with full supreme pontifical power vested under CIC c. 332 §1; ${officeMeta.label} is ${officeActive ? 'active' : 'ceased'} and Cardinal (age ${d.cardinalAgeOnVacancyDay} on vacancy day) is ${validElector ? 'a valid elector' : 'ineligible'}.`
    : ballotValid && d.candidateIsBaptizedMale && d.candidateAcceptedElection && !d.candidateIsAlreadyBishop
      ? `Ballot #${d.ballotNumber} validly elected a non-bishop who accepted, yet CIC c. 332 §1 & UDG Art. 88 withhold full supreme pontifical power until episcopal consecration is conferred.`
      : `Conclave constitutional check (${regimeMeta.shortLabel}): ${validElector ? 'valid elector' : 'barred elector'} (vacancy age ${d.cardinalAgeOnVacancyDay}), opening day ${d.daysVacancyToConclave} (${startTimingValid ? 'valid' : 'invalid'}), ${officeMeta.label} ${officeActive ? 'active' : 'ceased'}, ballot #${d.ballotNumber} (${d.topCandidateVotes}/${activeElectors} active) ${ballotValid ? 'elects' : 'does not elect'}.`

  const b = (v: boolean) => (v ? 'true' : 'false')
  const leanSnippet = `import CanonLaw.BlindDiscoveryV2
open CanonLaw.BlindDiscoveryV2

#eval
  let d : InterregnumConclaveCase :=
    { apostolicSeeVacant := ${b(d.apostolicSeeVacant)}
      ecumenicalCouncilInSession := ${b(d.ecumenicalCouncilInSession)}
      curialOffice := .${d.curialOffice}
      attemptingPapalInnovation := ${b(d.attemptingPapalInnovation)}
      penitentHasReservedCensure := ${b(d.penitentHasReservedCensure)}
      internalForumPenitentiaryReq := ${b(d.internalForumPenitentiaryReq)}
      cardinalAgeOnVacancyDay := ${Math.max(0, Math.floor(d.cardinalAgeOnVacancyDay))}
      daysVacancyToConclave := ${Math.max(0, Math.floor(d.daysVacancyToConclave))}
      cardinalTurns80BeforeConclave := ${b(d.cardinalTurns80BeforeConclave)}
      allElectorsPresent := ${b(d.allElectorsPresent)}
      conclaveRegime := .${d.conclaveRegime}
      cardinalLostElectoralRight := ${b(d.cardinalLostElectoralRight)}
      ballotNumber := ${Math.max(1, Math.floor(d.ballotNumber))}
      electorsPresent := ${Math.max(0, Math.floor(d.electorsPresent))}
      runoffActive := ${b(d.runoffActive)}
      runoffCandidatesWhoAreElectors := ${Math.max(0, Math.floor(d.runoffCandidatesWhoAreElectors))}
      votedForSimpleMajorityMode := ${b(d.votedForSimpleMajorityMode)}
      topCandidateVotes := ${Math.max(0, Math.floor(d.topCandidateVotes))}
      candidateIsBaptizedMale := ${b(d.candidateIsBaptizedMale)}
      candidateIsAlreadyBishop := ${b(d.candidateIsAlreadyBishop)}
      candidateAcceptedElection := ${b(d.candidateAcceptedElection)}
      consecrationConferredAfterAccept := ${b(d.consecrationConferredAfterAccept)} }
  ( cardinalIsValidElector d,
    conclaveStartTimingValid d,
    curialOfficeActive d,
    majorPenitentiaryCanRemitReservedCensure d,
    activeVotingElectors d,
    ballotElectionValid d,
    holdsFullSupremePontificalPower d )
-- ⇒ (${b(validElector)}, ${b(startTimingValid)}, ${b(officeActive)}, ${b(penitentiaryRemits)}, ${activeElectors}, ${b(ballotValid)}, ${b(holdsPower)})`

  return {
    cardinalAgeAtConclaveOpen: ageAtOpen,
    cardinalIsValidElector: validElector,
    conclaveStartTimingValid: startTimingValid,
    curialOfficeActive: officeActive,
    ecumenicalCouncilInterruptedIpsoIure: councilInterrupted,
    papalInnovationPermitted: innovationPermitted,
    majorPenitentiaryCanRemitReservedCensure: penitentiaryRemits,
    activeVotingElectors: activeElectors,
    requiredTwoThirdsVotes,
    ballotElectionValid: ballotValid,
    holdsFullSupremePontificalPower: holdsPower,
    plainSummary,
    derivation,
    leanSnippet,
  }
}

// ══════════════════════════════════════════════════════════════════════════════
// MODE B: EASTERN PATRIARCHAL AUTONOMY (CanonLaw.EasternCodeCore)
// ══════════════════════════════════════════════════════════════════════════════

export type ChurchStructureKey =
  | 'patriarchalOrMajorArchiepiscopal'
  | 'metropolitanOrOtherEastern'
  | 'latinChurch'

export type AlienationOwnerKindKey =
  | 'eparchyGoods'
  | 'subjectJuridicPerson'
  | 'nonSubjectJuridicPerson'

export type AppellateForumKey =
  | 'eparchialOrDiocesanFirstInstance'
  | 'metropolitanSecondInstance'
  | 'patriarchalOrdinaryTribunal'
  | 'romanRotaOrApostolicSee'
  | 'romanPontiffDirect'

export type AlienationTierKey =
  | 'belowMinimum'
  | 'eparchialOrdinary'
  | 'patriarchalPermanentSynod'
  | 'patriarchalFullSynod'
  | 'apostolicSeeRequired'

export type SimpleActOutcome = 'validLicit' | 'validIllicit' | 'invalidIllicit'

export const FORUM_LABEL: Record<AppellateForumKey, string> = {
  eparchialOrDiocesanFirstInstance: 'Eparchial / Diocesan 1st Instance',
  metropolitanSecondInstance: 'Metropolitan 2nd Instance',
  patriarchalOrdinaryTribunal: 'Patriarchal Ordinary Tribunal',
  romanRotaOrApostolicSee: 'Roman Rota / Apostolic See',
  romanPontiffDirect: 'Roman Pontiff Direct',
}

export const TIER_LABEL: Record<AlienationTierKey, string> = {
  belowMinimum: 'Below Minimum Sum',
  eparchialOrdinary: 'Eparchial / Diocesan Consents',
  patriarchalPermanentSynod: 'Patriarch + Permanent Synod',
  patriarchalFullSynod: 'Patriarch + Full Synod of Bishops',
  apostolicSeeRequired: 'Apostolic See Consent Required',
}

export interface EasternAutonomySimInput {
  // 1. Initiation & Infant Holy Communion (CCEO c. 710 vs. CIC c. 913)
  ageYears: number
  baptized: boolean
  chrismated: boolean
  inDangerOfDeath: boolean
  hasSufficientKnowledgePrep: boolean
  canDiscernBodyOfChrist: boolean
  canReceiveReverently: boolean
  ministerIsEasternPresbyter: boolean
  ministerIsBishop: boolean
  latinPresbyterHasFaculty: boolean
  liturgicalCautionsObserved: boolean

  // 2. Patriarchal Ordinary Tribunal 3rd-Instance Autonomy (CCEO c. 1063 §3 vs. CIC c. 1444)
  churchStructure: ChurchStructureKey
  insidePatriarchalTerritory: boolean
  hasMetropolitanProvince: boolean
  instanceLevel: number
  partyInvokesRomanPontiff: boolean
  popeAdvocatedCase: boolean
  isFormalAppeal: boolean

  // 3. Patriarchal 2x maxSum Temporal Goods Alienation (CCEO c. 1036 §§1–4 vs. CIC c. 1292)
  minSumUsd: number
  maxSumUsd: number
  assetValueUsd: number
  stablePatrimony: boolean
  isPrecious: boolean
  isExVoto: boolean
  inPatriarchalChurch: boolean
  ownerKind: AlienationOwnerKindKey
  hadPriorAlienations: boolean
  expressedPriorAlienations: boolean
  hasEparchialConsents: boolean
  hasPatriarchPermanentSynod: boolean
  hasPatriarchFullSynod: boolean
  hasApostolicSeeConsent: boolean
}

export interface EasternAutonomySimResult {
  cceoChrismationValid: boolean
  cicConfirmationValid: boolean
  cceoEucharist: SimpleActOutcome
  cicEucharist: SimpleActOutcome
  cceoForum: AppellateForumKey
  cicForum: AppellateForumKey
  lowerJudgeSuspended: boolean
  cceoTier: AlienationTierKey
  cicTier: AlienationTierKey
  priorDisclosureOk: boolean
  cceoAlienationValid: boolean
  cicAlienationValid: boolean
  divergenceCount: number
  plainSummary: string
  derivation: DerivationStep[]
  leanSnippet: string
}

const fmtUsd = (n: number) => `$${Math.max(0, Math.floor(n)).toLocaleString('en-US')}`

const fmtOutcome = (o: SimpleActOutcome) =>
  o === 'validLicit' ? 'Valid & Licit' : o === 'validIllicit' ? 'Valid, Illicit' : 'Invalid'

export function evaluateEasternAutonomySim(e: EasternAutonomySimInput): EasternAutonomySimResult {
  // 1. Initiation & Eucharist
  const cceoChrismationValid =
    e.baptized && (e.ministerIsEasternPresbyter || e.ministerIsBishop || e.latinPresbyterHasFaculty)
  const cicConfirmationValid =
    e.baptized && (e.ministerIsBishop || e.latinPresbyterHasFaculty || e.inDangerOfDeath)

  const cceoEucharist: SimpleActOutcome = !e.baptized
    ? 'invalidIllicit'
    : e.chrismated && e.liturgicalCautionsObserved
      ? 'validLicit'
      : 'validIllicit'

  const cicEucharist: SimpleActOutcome = !e.baptized
    ? 'invalidIllicit'
    : e.inDangerOfDeath
      ? e.canDiscernBodyOfChrist && e.canReceiveReverently
        ? 'validLicit'
        : 'validIllicit'
      : e.hasSufficientKnowledgePrep
        ? 'validLicit'
        : 'validIllicit'

  // 2. Appeal Routing
  let cceoForum: AppellateForumKey
  if (e.partyInvokesRomanPontiff) {
    cceoForum = 'romanPontiffDirect'
  } else if (e.instanceLevel <= 1) {
    cceoForum = 'eparchialOrDiocesanFirstInstance'
  } else if (e.instanceLevel === 2) {
    cceoForum =
      e.churchStructure === 'patriarchalOrMajorArchiepiscopal' &&
      e.insidePatriarchalTerritory &&
      !e.hasMetropolitanProvince
        ? 'patriarchalOrdinaryTribunal'
        : 'metropolitanSecondInstance'
  } else {
    cceoForum =
      e.churchStructure === 'patriarchalOrMajorArchiepiscopal' && e.insidePatriarchalTerritory
        ? 'patriarchalOrdinaryTribunal'
        : 'romanRotaOrApostolicSee'
  }

  let cicForum: AppellateForumKey
  if (e.partyInvokesRomanPontiff) {
    cicForum = 'romanPontiffDirect'
  } else if (e.instanceLevel <= 1) {
    cicForum = 'eparchialOrDiocesanFirstInstance'
  } else if (e.instanceLevel === 2) {
    cicForum = 'metropolitanSecondInstance'
  } else {
    cicForum = 'romanRotaOrApostolicSee'
  }

  const lowerJudgeSuspended = e.partyInvokesRomanPontiff && (e.isFormalAppeal || e.popeAdvocatedCase)

  // 3. Temporal Goods Alienation
  let cceoTier: AlienationTierKey
  if (!e.stablePatrimony) {
    cceoTier = 'belowMinimum'
  } else if (e.inPatriarchalChurch && e.insidePatriarchalTerritory) {
    if (e.assetValueUsd > 2 * e.maxSumUsd || e.isPrecious || e.isExVoto) {
      cceoTier = 'patriarchalFullSynod'
    } else if (e.assetValueUsd > e.maxSumUsd) {
      cceoTier = 'patriarchalPermanentSynod'
    } else if (e.assetValueUsd >= e.minSumUsd) {
      cceoTier = 'eparchialOrdinary'
    } else {
      cceoTier = 'belowMinimum'
    }
  } else {
    if (e.assetValueUsd > e.maxSumUsd || e.isPrecious || e.isExVoto) {
      cceoTier = 'apostolicSeeRequired'
    } else if (e.assetValueUsd >= e.minSumUsd) {
      cceoTier = 'eparchialOrdinary'
    } else {
      cceoTier = 'belowMinimum'
    }
  }

  let cicTier: AlienationTierKey
  if (!e.stablePatrimony) {
    cicTier = 'belowMinimum'
  } else if (e.assetValueUsd > e.maxSumUsd || e.isPrecious || e.isExVoto) {
    cicTier = 'apostolicSeeRequired'
  } else if (e.assetValueUsd >= e.minSumUsd) {
    cicTier = 'eparchialOrdinary'
  } else {
    cicTier = 'belowMinimum'
  }

  const priorDisclosureOk = !e.hadPriorAlienations || e.expressedPriorAlienations
  const subjectOk = e.ownerKind === 'subjectJuridicPerson' ? e.hasEparchialConsents : true
  const nonSubjOrEparchialOk = e.ownerKind === 'nonSubjectJuridicPerson' ? true : e.hasEparchialConsents

  let cceoAlienationValid = false
  if (priorDisclosureOk) {
    if (cceoTier === 'belowMinimum') cceoAlienationValid = true
    else if (cceoTier === 'eparchialOrdinary') cceoAlienationValid = e.hasEparchialConsents
    else if (cceoTier === 'patriarchalPermanentSynod')
      cceoAlienationValid =
        (e.hasPatriarchPermanentSynod || e.hasPatriarchFullSynod || e.hasApostolicSeeConsent) && subjectOk
    else if (cceoTier === 'patriarchalFullSynod')
      cceoAlienationValid = (e.hasPatriarchFullSynod || e.hasApostolicSeeConsent) && subjectOk
    else cceoAlienationValid = e.hasApostolicSeeConsent && nonSubjOrEparchialOk
  }

  let cicAlienationValid = false
  if (priorDisclosureOk) {
    if (cicTier === 'belowMinimum') cicAlienationValid = true
    else if (cicTier === 'eparchialOrdinary') cicAlienationValid = e.hasEparchialConsents
    else if (cicTier === 'apostolicSeeRequired')
      cicAlienationValid = e.hasApostolicSeeConsent && e.hasEparchialConsents
  }

  const eucharistDiverges = cceoEucharist !== cicEucharist
  const forumDiverges = cceoForum !== cicForum
  const alienationDiverges = cceoAlienationValid !== cicAlienationValid || cceoTier !== cicTier
  const divergenceCount =
    (eucharistDiverges ? 1 : 0) + (forumDiverges ? 1 : 0) + (alienationDiverges ? 1 : 0)

  const derivation: DerivationStep[] = [
    {
      rule: 'Infant Holy Communion & Unified Initiation',
      canon: 'CCEO cc. 675 §2, 697, 710 ↔ CIC cc. 849, 913 §§1–2',
      status: !e.baptized ? 'FAIL' : eucharistDiverges ? 'SHIELDED' : 'PASS',
      detail: !e.baptized
        ? 'Unbaptized recipient: invalid in both Codes (universal Baptism gateway, CCEO c. 675 §2 ↔ CIC c. 849).'
        : `Recipient (age ${e.ageYears}) — CCEO: ${fmtOutcome(cceoEucharist)} (Chrismation ${cceoChrismationValid ? 'valid' : 'invalid'}) · CIC: ${fmtOutcome(cicEucharist)} (Confirmation ${cicConfirmationValid ? 'valid' : 'invalid'}). ${eucharistDiverges ? 'CCEO c. 710 admits baptized & chrismated infants without an age-of-reason prerequisite, whereas CIC c. 913 requires catechetical preparation (§1) or danger-of-death discernment (§2).' : 'Both Codes converge on Holy Communion admissibility for these facts.'}`,
      theorem: !e.baptized
        ? 'baptism_gateway_cceo_eucharist'
        : eucharistDiverges
          ? 'z3_witness_infant_eucharist_ordinary_split'
          : e.inDangerOfDeath
            ? 'z3_witness_discerning_child_danger_of_death_convergence'
            : 'cceo_infant_eucharist_no_age_prerequisite',
      module: 'EasternCodeCore',
    },
    {
      rule: 'Appellate Tribunal Routing & Papal Primacy',
      canon: 'CCEO cc. 1059 §§1–2, 1063 §3, 1065 ↔ CIC cc. 1417, 1444',
      status: e.partyInvokesRomanPontiff ? 'PASS' : forumDiverges ? 'SHIELDED' : 'PASS',
      detail: e.partyInvokesRomanPontiff
        ? `Direct recourse to the Roman Pontiff is unconditionally preserved in both Codes (CCEO c. 1059 §1 ↔ CIC c. 1417 §1). Lower judge jurisdiction is ${lowerJudgeSuspended ? 'suspended (formal appeal or papal advocation)' : 'NOT suspended (c. 1059 §2 / c. 1417 §2)'}.`
        : `Instance #${e.instanceLevel} (${e.insidePatriarchalTerritory ? 'inside patriarchal territory' : 'outside patriarchal territory / diaspora'}) — CCEO routes to ${FORUM_LABEL[cceoForum]}; CIC routes to ${FORUM_LABEL[cicForum]}.${forumDiverges ? ' Inside patriarchal territory, CCEO c. 1063 §3 keeps 3rd-and-further instances within rotating panels of the Patriarchal Ordinary Tribunal.' : ' Outside patriarchal territory (CCEO c. 1065), 3rd-instance appeals converge on the Roman Rota.'}`,
      theorem: e.partyInvokesRomanPontiff
        ? 'papal_primacy_universal_both_codes'
        : forumDiverges
          ? 'third_instance_inside_patriarchal_territory_universal'
          : 'z3_witness_diaspora_third_instance_convergence',
      module: 'EasternCodeCore',
    },
    {
      rule: 'Temporal Goods 2× maxSum Band & Prior Disclosure',
      canon: 'CCEO cc. 1036 §§1–4, 1038 §2 ↔ CIC cc. 1291–1292',
      status: !priorDisclosureOk
        ? 'FAIL'
        : cceoAlienationValid && !cicAlienationValid
          ? 'SHIELDED'
          : cceoAlienationValid
            ? 'PASS'
            : 'FAIL',
      detail: !priorDisclosureOk
        ? 'Omitted prior alienations invalidate consent in BOTH Codes (CCEO c. 1038 §2: pro non datis habentur ↔ CIC c. 1292 §3).'
        : `Asset ${fmtUsd(e.assetValueUsd)} (min ${fmtUsd(e.minSumUsd)}, max ${fmtUsd(e.maxSumUsd)}, 2× max ${fmtUsd(2 * e.maxSumUsd)}) — CCEO tier: ${TIER_LABEL[cceoTier]} (${cceoAlienationValid ? 'Valid' : 'Invalid'}) · CIC tier: ${TIER_LABEL[cicTier]} (${cicAlienationValid ? 'Valid' : 'Invalid'}). ${cceoTier === 'patriarchalPermanentSynod' ? 'Inside patriarchal territory, CCEO c. 1036 §2 grants Patriarch + Permanent Synod autonomy up to DOUBLE maxSum.' : cceoTier === 'patriarchalFullSynod' ? 'Above 2× maxSum (or precious/ex-voto) inside patriarchal territory, CCEO c. 1036 §3 escalates to Patriarch + full Synod of Bishops.' : !e.insidePatriarchalTerritory && e.assetValueUsd > e.maxSumUsd ? 'Outside patriarchal territory, CCEO c. 1036 §4 mandates Apostolic See consent above 1× maxSum.' : 'Thresholds applied.'}`,
      theorem: !priorDisclosureOk
        ? 'c1038_2_omitted_prior_alienations_always_invalid'
        : cceoTier === 'patriarchalPermanentSynod'
          ? 'patriarchal_autonomous_band_universal_exact'
          : cceoTier === 'patriarchalFullSynod'
            ? 'inside_territory_above_double_or_special_requires_full_synod_universal'
            : !e.insidePatriarchalTerritory && (e.assetValueUsd > e.maxSumUsd || e.isPrecious || e.isExVoto)
              ? 'outside_territory_above_max_or_special_requires_apostolic_see_universal'
              : 'eastern_core_four_domain_divergence_summary',
      module: 'EasternCodeCore',
    },
  ]

  const plainSummary =
    divergenceCount === 0
      ? `Both Codes converge across all three evaluated institutions (Initiation: ${fmtOutcome(cceoEucharist)}; Instance #${e.instanceLevel}: ${FORUM_LABEL[cceoForum]}; Alienation ${fmtUsd(e.assetValueUsd)}: ${cceoAlienationValid ? 'Valid' : 'Invalid'}).`
      : `Active CCEO vs. CIC institutional divergence on ${divergenceCount} of 3 axes — Initiation: CCEO ${fmtOutcome(cceoEucharist)} vs. CIC ${fmtOutcome(cicEucharist)}; Appeal #${e.instanceLevel}: ${FORUM_LABEL[cceoForum]} vs. ${FORUM_LABEL[cicForum]}; Alienation ${fmtUsd(e.assetValueUsd)}: CCEO ${cceoAlienationValid ? 'Valid' : 'Invalid'} (${TIER_LABEL[cceoTier]}) vs. CIC ${cicAlienationValid ? 'Valid' : 'Invalid'} (${TIER_LABEL[cicTier]}).`

  const b = (v: boolean) => (v ? 'true' : 'false')
  const actToLean = (o: SimpleActOutcome) =>
    o === 'validLicit'
      ? '{ validity := CanonLaw.Validity.valid, liceity := CanonLaw.Liceity.licit }'
      : o === 'validIllicit'
        ? '{ validity := CanonLaw.Validity.valid, liceity := CanonLaw.Liceity.illicit }'
        : '{ validity := CanonLaw.Validity.invalid, liceity := CanonLaw.Liceity.illicit }'

  const leanSnippet = `import CanonLaw.EasternCodeCore
open CanonLaw.EasternCodeCore

#eval
  let initCase : InitiationCase :=
    { ageYears := ${Math.max(0, Math.floor(e.ageYears))}
      baptized := ${b(e.baptized)}
      chrismated := ${b(e.chrismated)}
      inDangerOfDeath := ${b(e.inDangerOfDeath)}
      hasSufficientKnowledgePrep := ${b(e.hasSufficientKnowledgePrep)}
      canDiscernBodyOfChrist := ${b(e.canDiscernBodyOfChrist)}
      canReceiveReverently := ${b(e.canReceiveReverently)}
      ministerIsEasternPresbyter := ${b(e.ministerIsEasternPresbyter)}
      ministerIsBishop := ${b(e.ministerIsBishop)}
      latinPresbyterHasFaculty := ${b(e.latinPresbyterHasFaculty)}
      liturgicalCautionsObserved := ${b(e.liturgicalCautionsObserved)} }
  let appCase : AppealRoutingCase :=
    { churchStructure := .${e.churchStructure}
      insidePatriarchalTerritory := ${b(e.insidePatriarchalTerritory)}
      hasMetropolitanProvince := ${b(e.hasMetropolitanProvince)}
      instanceLevel := ${Math.max(1, Math.floor(e.instanceLevel))}
      partyInvokesRomanPontiff := ${b(e.partyInvokesRomanPontiff)}
      popeAdvocatedCase := ${b(e.popeAdvocatedCase)}
      isFormalAppeal := ${b(e.isFormalAppeal)} }
  let goodsCase : TemporalGoodsCase :=
    { minSumUsd := ${Math.max(0, Math.floor(e.minSumUsd))}
      maxSumUsd := ${Math.max(0, Math.floor(e.maxSumUsd))}
      assetValueUsd := ${Math.max(0, Math.floor(e.assetValueUsd))}
      stablePatrimony := ${b(e.stablePatrimony)}
      isPrecious := ${b(e.isPrecious)}
      isExVoto := ${b(e.isExVoto)}
      inPatriarchalChurch := ${b(e.inPatriarchalChurch)}
      insidePatriarchalTerritory := ${b(e.insidePatriarchalTerritory)}
      ownerKind := .${e.ownerKind}
      hadPriorAlienations := ${b(e.hadPriorAlienations)}
      expressedPriorAlienations := ${b(e.expressedPriorAlienations)}
      hasEparchialConsents := ${b(e.hasEparchialConsents)}
      hasPatriarchPermanentSynod := ${b(e.hasPatriarchPermanentSynod)}
      hasPatriarchFullSynod := ${b(e.hasPatriarchFullSynod)}
      hasApostolicSeeConsent := ${b(e.hasApostolicSeeConsent)} }
  ( evalCCEOEucharist initCase,
    evalCICEucharist initCase,
    routeCCEOAppeal appCase,
    routeCICAppeal appCase,
    requiredCCEOAlienationTier goodsCase,
    evalCCEOAlienation goodsCase,
    evalCICAlienation goodsCase )
-- ⇒ (${actToLean(cceoEucharist)}, ${actToLean(cicEucharist)}, .${cceoForum}, .${cicForum}, .${cceoTier}, .${cceoAlienationValid ? 'valid' : 'invalid'}, .${cicAlienationValid ? 'valid' : 'invalid'})`

  return {
    cceoChrismationValid,
    cicConfirmationValid,
    cceoEucharist,
    cicEucharist,
    cceoForum,
    cicForum,
    lowerJudgeSuspended,
    cceoTier,
    cicTier,
    priorDisclosureOk,
    cceoAlienationValid,
    cicAlienationValid,
    divergenceCount,
    plainSummary,
    derivation,
    leanSnippet,
  }
}

export interface ConclaveEasternSimInput {
  subMode: ConclaveEasternSubMode
  conclave: ConclaveSimInput
  eastern: EasternAutonomySimInput
}
