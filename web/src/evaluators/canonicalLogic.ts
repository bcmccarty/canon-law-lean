/**
 * Faithful TypeScript mirrors + live Lean 4 #eval snippet generators + rule-by-rule
 * formal derivation traces for all 7 domains of the Codex Iuris Canonici formalization:
 * - CanonLaw.Marriage (Book IV, Title VII, cc. 1055–1165)
 * - CanonLaw.MarriageRemedies (Book IV, Title VII, cc. 1141–1165 — Dissolution & Sanation)
 * - CanonLaw.Sacraments (Book IV, Part I, cc. 840–1054)
 * - CanonLaw.Penal & PenalProcedureAndDelicts (2021 revised Book VI, cc. 1311–1399 + c. 976 + c. 1362)
 * - CanonLaw.GovernanceAndElections (Book I, cc. 119, 137, 144, 180–183 — Delegation, Ecclesia Supplet & Voting)
 * - CanonLaw.TemporalGoods (Book V, cc. 1254–1310)
 * - CanonLaw.Processes (Book VII, cc. 1400–1752 incl. 2015 Mitis Iudex)
 */

export type Sex = 'male' | 'female'
export type BaptismStatus =
  | 'unbaptized'
  | 'baptizedCatholic'
  | 'baptizedNonCatholic'
  | 'receivedIntoCatholicChurch'
export type ClericalState = 'lay' | 'deacon' | 'priest' | 'bishop'
export type AuthorityLevel =
  | 'anyPriest'
  | 'delegatedPriest'
  | 'pastor'
  | 'localOrdinary'
  | 'diocesanBishop'
  | 'apostolicSee'
export type LawOrigin = 'divineNatural' | 'divinePositive' | 'merelyEcclesiastical'
export type Validity = 'valid' | 'invalid'
export type Liceity = 'licit' | 'illicit'
export type KinshipLine = 'direct' | 'collateral'

export type TraceStatus =
  | 'PASS'
  | 'FAIL'
  | 'ILLICIT'
  | 'DISPENSED'
  | 'SHIELDED'
  | 'EXEMPT'
  | 'REMIT'
  | 'NOTE'

export interface DerivationStep {
  status: TraceStatus
  canon: string
  rule: string
  detail: string
  theorem?: string
  module?: string
}

export interface ActOutcome {
  validity: Validity
  liceity: Liceity
}

export interface Person {
  sex: Sex
  age: number
  baptism: BaptismStatus
  hasUseOfReason: boolean
  clericalState: ClericalState
  hasPerpetualPontificalVow: boolean
  inDangerOfDeath: boolean
  underExcommunication: boolean
  suspended: boolean
}

export const isBaptized = (b: BaptismStatus) => b !== 'unbaptized'
export const isCatholic = (b: BaptismStatus) =>
  b === 'baptizedCatholic' || b === 'receivedIntoCatholicChurch'
export const isCleric = (c: ClericalState) => c !== 'lay'
export const isPriestOrBishop = (c: ClericalState) => c === 'priest' || c === 'bishop'
export const isBishop = (c: ClericalState) => c === 'bishop'
export const clericalRank = (c: ClericalState) =>
  c === 'lay' ? 0 : c === 'deacon' ? 1 : c === 'priest' ? 2 : 3
export const authorityRank = (a: AuthorityLevel) =>
  a === 'anyPriest'
    ? 0
    : a === 'delegatedPriest'
      ? 1
      : a === 'pastor'
        ? 2
        : a === 'localOrdinary'
          ? 3
          : a === 'diocesanBishop'
            ? 4
            : 5
export const isLocalOrdinaryOrHigher = (a: AuthorityLevel) => authorityRank(a) >= 3
export const isCensured = (p: Person) => p.underExcommunication || p.suspended
export const sacramentalOutcome = (valid: boolean, licit: boolean): ActOutcome =>
  valid
    ? { validity: 'valid', liceity: licit ? 'licit' : 'illicit' }
    : { validity: 'invalid', liceity: 'illicit' }

function leanPerson(name: string, id: number, p: Person): string {
  return `def ${name} : Person :=
  { id := ${id}, sex := .${p.sex}, age := ${p.age}, baptism := .${p.baptism},
    hasUseOfReason := ${p.hasUseOfReason}, clericalState := .${p.clericalState},
    hasPerpetualPontificalVow := ${p.hasPerpetualPontificalVow}, inDangerOfDeath := ${p.inDangerOfDeath},
    underExcommunication := ${p.underExcommunication}, suspended := ${p.suspended} }`
}

// ============================================================================
// 1. BOOK IV: MATRIMONY (CanonLaw/Marriage.lean, cc. 1055–1165)
// ============================================================================

export type DispensationContext =
  | 'ordinary'
  | 'dangerOfDeath'
  | 'dangerOfDeathOrdinaryUnreachable'
  | 'dangerOfDeathOccultConfessor'
  | 'urgentOmniaParataPublic'
  | 'urgentOmniaParataOccult'

export type ConsentDefectKey =
  | 'lackOfUseOfReason'
  | 'graveDefectOfDiscretion'
  | 'incapacityToAssumeObligations'
  | 'ignoranceOfMarriage'
  | 'errorOfPerson'
  | 'errorOfQualityDirectlyIntended'
  | 'fraud'
  | 'errorDeterminingWill'
  | 'simulationTotal'
  | 'simulationExcludingIndissolubility'
  | 'simulationExcludingProcreation'
  | 'forceOrGraveFear'

export type ConditionMode =
  | 'none'
  | 'future'
  | 'pastPresentTrueAuthorized'
  | 'pastPresentTrueUnauthorized'
  | 'pastPresentFalse'

export type CelebrationFormKind =
  | 'ordinaryCanonical'
  | 'extraordinaryBeforeWitnesses'
  | 'easternNonCatholicSacredMinister'
  | 'publicNonCanonical'
  | 'privateWithoutPublicForm'

export interface ActiveImpedimentInfo {
  key: string
  leanExpr: string
  label: string
  canon: string
  origin: LawOrigin
  neverDispensable: boolean
  reservedToApostolicSee: boolean
  reserved1078_2_1: boolean
  isPresbyterateOrHigher: boolean
  dispensationAttempted: boolean
  dispensationValid: boolean
  dispensationNote: string
}

export interface MarriageSimInput {
  party1: Person
  party2: Person
  hasAntecedentPerpetualImpotence: boolean
  isSterile: boolean
  hasPriorValidBond: boolean
  hasPerpetualDiocesanVow: boolean
  isAbductedOrDetained: boolean
  crime: 'none' | 'individualConjugicide' | 'mutualCooperation'
  consanguinity: { enabled: boolean; line: KinshipLine; degree: number }
  affinity: { enabled: boolean; priorMarriageValid: boolean; line: KinshipLine; degree: number }
  hasPublicProprietyFirstDegreeDirect: boolean
  legalRelationship: { enabled: boolean; line: KinshipLine; degree: number }
  consentDefects: ConsentDefectKey[]
  condition: ConditionMode
  formKind: CelebrationFormKind
  competentAssistant: boolean
  witnessCount: number
  competentUnreachable: boolean
  foreseenOneMonth: boolean
  otherClericCalledIfAvailable: boolean
  sacredMinisterPresent: boolean
  formDispensationEnabled: boolean
  formDispensationAuthority: AuthorityLevel
  formDispensationContext: DispensationContext
  hasMixedMarriagePermission: boolean
  belowConferenceLicitAge: boolean
  urgentOmniaParata: boolean
  dispensingAuthority: AuthorityLevel
  dispensationContext: DispensationContext
  dispenseAttemptedKeys: string[]
  disparityConditionsFulfilled: boolean
}

export interface MarriageSimResult {
  outcome: ActOutcome
  isSacramental: boolean
  involvesCatholic: boolean
  boundByCanonicalForm: boolean
  canonicalFormSatisfied: boolean
  formDispensationValid: boolean
  activeImpediments: ActiveImpedimentInfo[]
  derivation: DerivationStep[]
  leanSnippet: string
}

const CONSENT_DEFECT_META: Record<
  ConsentDefectKey,
  { label: string; canon: string; leanCtor: string }
> = {
  lackOfUseOfReason: {
    label: 'Lack of sufficient use of reason',
    canon: 'c. 1095 n. 1°',
    leanCtor: '.lackOfUseOfReason',
  },
  graveDefectOfDiscretion: {
    label: 'Grave defect of discretion of judgment',
    canon: 'c. 1095 n. 2°',
    leanCtor: '.graveDefectOfDiscretion',
  },
  incapacityToAssumeObligations: {
    label: 'Psychic incapacity to assume essential obligations',
    canon: 'c. 1095 n. 3°',
    leanCtor: '.incapacityToAssumeObligations',
  },
  ignoranceOfMarriage: {
    label: 'Ignorance of nature of marriage',
    canon: 'c. 1096 §1',
    leanCtor: '.ignoranceOfMarriage',
  },
  errorOfPerson: {
    label: 'Error concerning the person',
    canon: 'c. 1097 §1',
    leanCtor: '.errorOfPerson',
  },
  errorOfQualityDirectlyIntended: {
    label: 'Error of directly & principally intended quality',
    canon: 'c. 1097 §2',
    leanCtor: '.errorOfQualityDirectlyIntended',
  },
  fraud: { label: 'Fraud (dolus) gravely disturbing conjugal life', canon: 'c. 1098', leanCtor: '.fraud' },
  errorDeterminingWill: {
    label: 'Error on unity/indissolubility/sacramentality determining will',
    canon: 'c. 1099',
    leanCtor: '.errorDeterminingWill',
  },
  simulationTotal: {
    label: 'Total simulation excluding marriage itself',
    canon: 'c. 1101 §2',
    leanCtor: '.simulation .total',
  },
  simulationExcludingIndissolubility: {
    label: 'Partial simulation excluding indissolubility',
    canon: 'c. 1101 §2',
    leanCtor: '.simulation .excludingIndissolubility',
  },
  simulationExcludingProcreation: {
    label: 'Partial simulation excluding procreation',
    canon: 'c. 1101 §2',
    leanCtor: '.simulation .excludingProcreation',
  },
  forceOrGraveFear: {
    label: 'Force or grave fear imposed from without',
    canon: 'c. 1103',
    leanCtor: '.forceOrGraveFear',
  },
}

function leanDispCtx(ctx: DispensationContext): string {
  switch (ctx) {
    case 'ordinary':
      return '.ordinary'
    case 'dangerOfDeath':
      return '.dangerOfDeath'
    case 'dangerOfDeathOrdinaryUnreachable':
      return '.dangerOfDeathOrdinaryUnreachable'
    case 'dangerOfDeathOccultConfessor':
      return '.dangerOfDeathOccultConfessor'
    case 'urgentOmniaParataPublic':
      return '.urgentOmniaParata false'
    case 'urgentOmniaParataOccult':
      return '.urgentOmniaParata true'
  }
}

export function canDispenseImpedimentSim(
  auth: AuthorityLevel,
  imp: Pick<
    ActiveImpedimentInfo,
    'neverDispensable' | 'reservedToApostolicSee' | 'reserved1078_2_1' | 'isPresbyterateOrHigher'
  >,
  ctx: DispensationContext,
  anyDangerOfDeath: boolean,
  urgentOmniaParata: boolean
): { valid: boolean; reason: string; theorem: string } {
  if (imp.neverDispensable) {
    return {
      valid: false,
      reason: 'Never dispensable by any authority (divine/natural law or c. 1078 §3).',
      theorem: 'neverDispensable_cannot_be_dispensed',
    }
  }
  const ctxHolds =
    ctx === 'ordinary'
      ? true
      : ctx === 'dangerOfDeath' ||
          ctx === 'dangerOfDeathOrdinaryUnreachable' ||
          ctx === 'dangerOfDeathOccultConfessor'
        ? anyDangerOfDeath
        : urgentOmniaParata

  if (!ctxHolds) {
    return {
      valid: false,
      reason: ctx.startsWith('dangerOfDeath')
        ? 'Factual precondition fails: neither party is in danger of death (c. 1079).'
        : 'Factual precondition fails: urgent omnia parata condition does not hold (c. 1080 §1).',
      theorem: 'valid_iff_no_invalidity_grounds',
    }
  }

  if (auth === 'apostolicSee') {
    return {
      valid: true,
      reason: 'Validly dispensed by the Apostolic See (c. 1078).',
      theorem: 'apostolicSee_can_dispense_reserved',
    }
  }

  switch (ctx) {
    case 'ordinary':
      if (!isLocalOrdinaryOrHigher(auth)) {
        return {
          valid: false,
          reason: 'Ordinary dispensation requires at least Local Ordinary (c. 1078 §1).',
          theorem: 'canDispenseImpediment_monotone',
        }
      }
      if (imp.reservedToApostolicSee) {
        return {
          valid: false,
          reason: 'Reserved to the Apostolic See in ordinary circumstances (c. 1078 §2).',
          theorem: 'nonPapal_cannot_ordinarily_dispense_reserved',
        }
      }
      return {
        valid: true,
        reason: 'Validly dispensed by Local Ordinary under c. 1078 §1.',
        theorem: 'romanConsanguinity_first_cousins_dispensable',
      }
    case 'dangerOfDeath':
      if (!isLocalOrdinaryOrHigher(auth)) {
        return {
          valid: false,
          reason: 'c. 1079 §1 faculty belongs to the Local Ordinary.',
          theorem: 'danger_of_death_localOrdinary_expanded_faculties',
        }
      }
      if (imp.isPresbyterateOrHigher) {
        return {
          valid: false,
          reason: 'Presbyterate/Episcopate excluded from non-papal dispensation even in danger of death (c. 1079 §1).',
          theorem: 'danger_of_death_localOrdinary_cannot_dispense_presbyterate',
        }
      }
      return {
        valid: true,
        reason: 'Validly dispensed in danger of death by Local Ordinary (c. 1079 §1).',
        theorem: 'danger_of_death_localOrdinary_dispenses_except_presbyterate',
      }
    case 'dangerOfDeathOrdinaryUnreachable':
    case 'dangerOfDeathOccultConfessor':
      if (imp.isPresbyterateOrHigher) {
        return {
          valid: false,
          reason: 'Presbyterate/Episcopate excluded from non-papal c. 1079 §§1–3 faculties.',
          theorem: 'danger_of_death_nonPapal_cannot_dispense_presbyterate',
        }
      }
      return {
        valid: true,
        reason: 'Validly dispensed under emergency c. 1079 §§2–3 danger-of-death faculty.',
        theorem: 'danger_of_death_unreachable_ministers_dispense',
      }
    case 'urgentOmniaParataPublic':
      if (!isLocalOrdinaryOrHigher(auth)) {
        return {
          valid: false,
          reason: 'Public omnia parata requires Local Ordinary (c. 1080 §1).',
          theorem: 'omnia_parata_scope',
        }
      }
      if (imp.reserved1078_2_1) {
        return {
          valid: false,
          reason: 'c. 1078 §2 n. 1° impediments (orders/pontifical vow) excluded from c. 1080 §1.',
          theorem: 'omnia_parata_scope',
        }
      }
      return {
        valid: true,
        reason: 'Validly dispensed in urgent omnia parata (c. 1080 §1).',
        theorem: 'omnia_parata_scope',
      }
    case 'urgentOmniaParataOccult':
      if (imp.reserved1078_2_1) {
        return {
          valid: false,
          reason: 'c. 1078 §2 n. 1° impediments excluded from c. 1080 §1.',
          theorem: 'omnia_parata_scope',
        }
      }
      return {
        valid: true,
        reason: 'Validly dispensed for occult impediment in urgent omnia parata (c. 1080 §1).',
        theorem: 'omnia_parata_scope',
      }
  }
}

export function evaluateMarriageSim(mc: MarriageSimInput): MarriageSimResult {
  const p1 = mc.party1
  const p2 = mc.party2
  const p1Cath = isCatholic(p1.baptism)
  const p2Cath = isCatholic(p2.baptism)
  const p1Bap = isBaptized(p1.baptism)
  const p2Bap = isBaptized(p2.baptism)
  const cath = p1Cath || p2Cath
  const anyDanger = p1.inDangerOfDeath || p2.inDangerOfDeath
  const isMixed = (p1Cath && !p2Cath && p2Bap) || (p2Cath && !p1Cath && p1Bap)
  const hasDisparity = (p1Cath && !p2Bap) || (p2Cath && !p1Bap)
  const meetsAge = (p: Person) => (p.sex === 'male' ? p.age >= 16 : p.age >= 14)

  const derivation: DerivationStep[] = []

  // Step 1: Subjection scope (cc. 11, 1059)
  derivation.push({
    status: 'NOTE',
    canon: 'cc. 11, 1059',
    rule: 'Ecclesiastical law scope',
    detail: cath
      ? 'At least one party is Catholic: both divine/natural law and Catholic ecclesiastical marriage norms apply.'
      : 'Neither party is Catholic: merely ecclesiastical impediments and canonical form do NOT bind; divine/natural law alone applies.',
    theorem: cath
      ? 'valid_iff_no_invalidity_grounds'
      : 'two_non_catholics_not_bound_by_merely_ecclesiastical_impediments',
    module: 'Marriage',
  })

  // Step 2: Sex complementarity (c. 1055 §1)
  let invalidCount = 0
  let illicitCount = 0

  if (p1.sex === p2.sex) {
    invalidCount++
    derivation.push({
      status: 'FAIL',
      canon: 'cc. 1055 §1, 1057 §2',
      rule: 'sameSexAttempt',
      detail: 'Parties are not a man and a woman.',
      theorem: 'same_sex_attempt_invalid',
      module: 'Marriage',
    })
  } else {
    derivation.push({
      status: 'PASS',
      canon: 'c. 1055 §1',
      rule: 'Parties (man & woman)',
      detail: 'Contracting parties are one man and one woman.',
      theorem: 'same_sex_attempt_invalid',
      module: 'Marriage',
    })
  }

  // Collect active impediments
  const rawImps: Omit<
    ActiveImpedimentInfo,
    'dispensationAttempted' | 'dispensationValid' | 'dispensationNote'
  >[] = []

  if (cath && (!meetsAge(p1) || !meetsAge(p2))) {
    rawImps.push({
      key: 'age',
      leanExpr: '.age',
      label: 'Nonage (man < 16 or woman < 14)',
      canon: 'c. 1083 §1',
      origin: 'merelyEcclesiastical',
      neverDispensable: false,
      reservedToApostolicSee: false,
      reserved1078_2_1: false,
      isPresbyterateOrHigher: false,
    })
  }
  if (mc.hasAntecedentPerpetualImpotence) {
    rawImps.push({
      key: 'impotence',
      leanExpr: '.impotence',
      label: 'Antecedent & perpetual impotence',
      canon: 'c. 1084 §1',
      origin: 'divineNatural',
      neverDispensable: true,
      reservedToApostolicSee: false,
      reserved1078_2_1: false,
      isPresbyterateOrHigher: false,
    })
  }
  if (mc.hasPriorValidBond) {
    rawImps.push({
      key: 'priorBond',
      leanExpr: '.priorBond',
      label: 'Prior valid marriage bond (ligamen)',
      canon: 'c. 1085 §1',
      origin: 'divineNatural',
      neverDispensable: true,
      reservedToApostolicSee: false,
      reserved1078_2_1: false,
      isPresbyterateOrHigher: false,
    })
  }
  if (hasDisparity) {
    rawImps.push({
      key: 'disparityOfCult',
      leanExpr: '.disparityOfCult',
      label: 'Disparity of cult (Catholic & unbaptized)',
      canon: 'c. 1086 §1',
      origin: 'merelyEcclesiastical',
      neverDispensable: false,
      reservedToApostolicSee: false,
      reserved1078_2_1: false,
      isPresbyterateOrHigher: false,
    })
  }
  if (cath) {
    const orders = new Set<ClericalState>()
    if (p1.clericalState !== 'lay') orders.add(p1.clericalState)
    if (p2.clericalState !== 'lay') orders.add(p2.clericalState)
    for (const ord of orders) {
      const leanOrd = ord === 'deacon' ? '.diaconate' : ord === 'priest' ? '.presbyterate' : '.episcopate'
      rawImps.push({
        key: `sacredOrders_${ord}`,
        leanExpr: `.sacredOrders ${leanOrd}`,
        label: `Sacred orders (${ord})`,
        canon: 'c. 1087',
        origin: 'merelyEcclesiastical',
        neverDispensable: false,
        reservedToApostolicSee: true,
        reserved1078_2_1: true,
        isPresbyterateOrHigher: ord === 'priest' || ord === 'bishop',
      })
    }
  }
  if (cath && (p1.hasPerpetualPontificalVow || p2.hasPerpetualPontificalVow)) {
    rawImps.push({
      key: 'vow_pontifical',
      leanExpr: '.perpetualVowOfChastity true',
      label: 'Public perpetual vow of chastity (pontifical right)',
      canon: 'c. 1088',
      origin: 'merelyEcclesiastical',
      neverDispensable: false,
      reservedToApostolicSee: true,
      reserved1078_2_1: true,
      isPresbyterateOrHigher: false,
    })
  }
  if (cath && mc.hasPerpetualDiocesanVow) {
    rawImps.push({
      key: 'vow_diocesan',
      leanExpr: '.perpetualVowOfChastity false',
      label: 'Public perpetual vow of chastity (diocesan right)',
      canon: 'c. 1088',
      origin: 'merelyEcclesiastical',
      neverDispensable: false,
      reservedToApostolicSee: false,
      reserved1078_2_1: false,
      isPresbyterateOrHigher: false,
    })
  }
  if (cath && mc.isAbductedOrDetained) {
    rawImps.push({
      key: 'abduction',
      leanExpr: '.abduction',
      label: 'Abduction or detention of woman',
      canon: 'c. 1089',
      origin: 'merelyEcclesiastical',
      neverDispensable: false,
      reservedToApostolicSee: false,
      reserved1078_2_1: false,
      isPresbyterateOrHigher: false,
    })
  }
  if (cath && mc.crime !== 'none') {
    rawImps.push({
      key: 'crime',
      leanExpr: `.crime .${mc.crime}`,
      label: `Crime (${mc.crime})`,
      canon: 'c. 1090',
      origin: 'merelyEcclesiastical',
      neverDispensable: false,
      reservedToApostolicSee: true,
      reserved1078_2_1: false,
      isPresbyterateOrHigher: false,
    })
  }
  if (mc.consanguinity.enabled) {
    const { line, degree } = mc.consanguinity
    const inBounds = line === 'direct' ? degree >= 1 : degree >= 2 && degree <= 4
    if (inBounds) {
      const neverDisp = line === 'direct' || (line === 'collateral' && degree === 2)
      if (neverDisp || cath) {
        rawImps.push({
          key: `consanguinity_${line}_${degree}`,
          leanExpr: `.consanguinity ⟨.${line}, ${degree}⟩`,
          label: `Consanguinity (${line}, degree ${degree})`,
          canon: neverDisp ? 'cc. 1091, 1078 §3' : 'c. 1091 §2',
          origin: line === 'direct' ? 'divineNatural' : 'merelyEcclesiastical',
          neverDispensable: neverDisp,
          reservedToApostolicSee: false,
          reserved1078_2_1: false,
          isPresbyterateOrHigher: false,
        })
      }
    }
  }
  if (
    cath &&
    mc.affinity.enabled &&
    mc.affinity.priorMarriageValid &&
    mc.affinity.line === 'direct' &&
    mc.affinity.degree >= 1
  ) {
    rawImps.push({
      key: `affinity_direct_${mc.affinity.degree}`,
      leanExpr: `.affinity ${mc.affinity.degree}`,
      label: `Affinity (direct line, degree ${mc.affinity.degree})`,
      canon: 'cc. 109, 1092',
      origin: 'merelyEcclesiastical',
      neverDispensable: false,
      reservedToApostolicSee: false,
      reserved1078_2_1: false,
      isPresbyterateOrHigher: false,
    })
  }
  if (cath && mc.hasPublicProprietyFirstDegreeDirect) {
    rawImps.push({
      key: 'publicPropriety',
      leanExpr: '.publicPropriety',
      label: 'Public propriety (1st degree direct line)',
      canon: 'c. 1093',
      origin: 'merelyEcclesiastical',
      neverDispensable: false,
      reservedToApostolicSee: false,
      reserved1078_2_1: false,
      isPresbyterateOrHigher: false,
    })
  }
  if (cath && mc.legalRelationship.enabled) {
    const { line, degree } = mc.legalRelationship
    if ((line === 'direct' && degree >= 1) || (line === 'collateral' && degree === 2)) {
      rawImps.push({
        key: `legalRelationship_${line}_${degree}`,
        leanExpr: `.legalRelationship ⟨.${line}, ${degree}⟩`,
        label: `Legal relationship / adoption (${line}, degree ${degree})`,
        canon: 'c. 1094',
        origin: 'merelyEcclesiastical',
        neverDispensable: false,
        reservedToApostolicSee: false,
        reserved1078_2_1: false,
        isPresbyterateOrHigher: false,
      })
    }
  }

  const activeImpediments: ActiveImpedimentInfo[] = rawImps.map((imp) => {
    const attempted = mc.dispenseAttemptedKeys.includes(imp.key)
    if (!attempted) {
      invalidCount++
      derivation.push({
        status: 'FAIL',
        canon: `${imp.canon}, c. 1073`,
        rule: `undispensedImpediment (${imp.label})`,
        detail: imp.neverDispensable
          ? 'Active never-dispensable impediment invalidates marriage.'
          : 'Active diriment impediment without dispensation invalidates marriage.',
        theorem:
          imp.key === 'priorBond'
            ? 'priorBond_invalidates_regardless_of_dispensations'
            : imp.key === 'consanguinity_collateral_2'
              ? 'sibling_consanguinity_invalidates_regardless_of_dispensations'
              : imp.key === 'disparityOfCult'
                ? 'disparity_of_cult_without_dispensation_invalid'
                : imp.key === 'age'
                  ? 'underage_male_invalidates_without_dispensation'
                  : 'undispensed_impediment_invalidates',
        module: 'Marriage',
      })
      return {
        ...imp,
        dispensationAttempted: false,
        dispensationValid: false,
        dispensationNote: imp.neverDispensable ? 'Never dispensable' : 'Not dispensed',
      }
    }
    const res = canDispenseImpedimentSim(
      mc.dispensingAuthority,
      imp,
      mc.dispensationContext,
      anyDanger,
      mc.urgentOmniaParata
    )
    if (res.valid) {
      derivation.push({
        status: 'DISPENSED',
        canon: `${imp.canon}, cc. 1078–1080`,
        rule: `dispensed (${imp.label})`,
        detail: res.reason,
        theorem: res.theorem,
        module: 'Marriage',
      })
    } else {
      invalidCount++
      derivation.push({
        status: 'FAIL',
        canon: `${imp.canon}, cc. 1078–1080`,
        rule: `invalidDispensation (${imp.label})`,
        detail: res.reason,
        theorem: res.theorem,
        module: 'Marriage',
      })
    }
    return {
      ...imp,
      dispensationAttempted: true,
      dispensationValid: res.valid,
      dispensationNote: res.reason,
    }
  })

  if (activeImpediments.length === 0) {
    derivation.push({
      status: 'PASS',
      canon: 'cc. 1073, 1083–1094',
      rule: 'activeImpediments = []',
      detail: 'No binding diriment impediments present.',
      theorem: 'valid_marriage_has_all_impediments_dispensed',
      module: 'Marriage',
    })
  }

  if (mc.isSterile) {
    derivation.push({
      status: 'NOTE',
      canon: 'c. 1084 §3',
      rule: 'isSterile = true',
      detail: 'Sterility neither prohibits nor invalidates marriage (absent c. 1098 fraud).',
      theorem: 'sterility_does_not_affect_evaluation',
      module: 'Marriage',
    })
  }

  // Consent defects & conditions
  const allConsentDefects = new Set<ConsentDefectKey>(mc.consentDefects)
  if (!p1.hasUseOfReason || !p2.hasUseOfReason) allConsentDefects.add('lackOfUseOfReason')
  if (allConsentDefects.size === 0 && mc.condition !== 'future' && mc.condition !== 'pastPresentFalse') {
    derivation.push({
      status: 'PASS',
      canon: 'cc. 1057, 1095–1103',
      rule: 'activeConsentDefects = []',
      detail: 'No invalidating defects or incapacities of matrimonial consent.',
      theorem: 'consent_defect_precision_boundaries',
      module: 'Marriage',
    })
  } else {
    for (const cd of allConsentDefects) {
      invalidCount++
      const meta = CONSENT_DEFECT_META[cd]
      derivation.push({
        status: 'FAIL',
        canon: meta.canon,
        rule: `consentDefect (${meta.leanCtor})`,
        detail: `${meta.label}; no human power can supply consent (c. 1057 §1).`,
        theorem:
          cd === 'lackOfUseOfReason'
            ? 'lack_of_use_of_reason_invalidates'
            : 'consent_defect_invalidates_regardless_of_dispensations',
        module: 'Marriage',
      })
    }
    if (mc.condition === 'future') {
      invalidCount++
      derivation.push({
        status: 'FAIL',
        canon: 'c. 1102 §1',
        rule: 'futureCondition',
        detail: 'Marriage subject to a condition about the future is always invalid.',
        theorem: 'future_condition_invalidates_regardless_of_dispensations',
        module: 'Marriage',
      })
    } else if (mc.condition === 'pastPresentFalse') {
      invalidCount++
      derivation.push({
        status: 'FAIL',
        canon: 'c. 1102 §2',
        rule: 'unfulfilledPastOrPresentCondition',
        detail: 'Past/present condition does not hold in fact; consent is invalid.',
        theorem: 'unfulfilled_past_present_condition_invalidates',
        module: 'Marriage',
      })
    }
  }

  // Canonical form
  const boundByForm = cath
  const isPublicForm =
    (mc.formKind === 'ordinaryCanonical' && (mc.competentAssistant || mc.witnessCount >= 2)) ||
    (mc.formKind === 'extraordinaryBeforeWitnesses' && mc.witnessCount >= 2) ||
    (mc.formKind === 'easternNonCatholicSacredMinister' && mc.sacredMinisterPresent) ||
    mc.formKind === 'publicNonCanonical'

  let formDispValid = false
  if (boundByForm && mc.formDispensationEnabled) {
    if (mc.formDispensationAuthority === 'apostolicSee') {
      formDispValid = true
    } else {
      const isMixedOrDisparity = p1Cath !== p2Cath
      if (mc.formDispensationContext === 'ordinary') {
        formDispValid =
          isMixedOrDisparity && isLocalOrdinaryOrHigher(mc.formDispensationAuthority) && isPublicForm
      } else if (mc.formDispensationContext === 'dangerOfDeath') {
        formDispValid = anyDanger && isLocalOrdinaryOrHigher(mc.formDispensationAuthority)
      } else if (mc.formDispensationContext === 'dangerOfDeathOrdinaryUnreachable') {
        formDispValid = anyDanger
      }
    }
  }

  let canonicalFormSatisfied = true
  if (boundByForm && !formDispValid) {
    switch (mc.formKind) {
      case 'ordinaryCanonical':
        canonicalFormSatisfied = mc.competentAssistant && mc.witnessCount >= 2
        break
      case 'extraordinaryBeforeWitnesses':
        canonicalFormSatisfied =
          mc.competentUnreachable && mc.witnessCount >= 2 && (anyDanger || mc.foreseenOneMonth)
        break
      case 'easternNonCatholicSacredMinister':
        canonicalFormSatisfied = isMixed && mc.sacredMinisterPresent
        break
      case 'publicNonCanonical':
      case 'privateWithoutPublicForm':
        canonicalFormSatisfied = false
        break
    }
  }

  if (!boundByForm) {
    derivation.push({
      status: 'PASS',
      canon: 'c. 1117',
      rule: 'boundByCanonicalForm = false',
      detail: 'Two non-Catholics are not bound by Catholic canonical form.',
      theorem: 'two_non_catholics_not_bound_by_form',
      module: 'Marriage',
    })
  } else if (formDispValid) {
    derivation.push({
      status: 'DISPENSED',
      canon: 'cc. 1079, 1127 §2',
      rule: 'isValidFormDispensation = true',
      detail: 'Canonical form validly dispensed.',
      theorem: 'form_dispensation_ordinary_localOrdinary_boundary',
      module: 'Marriage',
    })
  } else if (canonicalFormSatisfied) {
    derivation.push({
      status: 'PASS',
      canon:
        mc.formKind === 'extraordinaryBeforeWitnesses'
          ? 'c. 1116 §1'
          : mc.formKind === 'easternNonCatholicSacredMinister'
            ? 'c. 1127 §1'
            : 'c. 1108 §1',
      rule: 'satisfiesCanonicalForm = true',
      detail: `Form requirement satisfied (${mc.formKind}).`,
      theorem:
        mc.formKind === 'extraordinaryBeforeWitnesses'
          ? 'extraordinary_form_valid_in_danger_of_death'
          : mc.formKind === 'easternNonCatholicSacredMinister'
            ? 'eastern_non_catholic_sacred_minister_form_rules'
            : 'valid_iff_no_invalidity_grounds',
      module: 'Marriage',
    })
  } else {
    invalidCount++
    derivation.push({
      status: 'FAIL',
      canon: 'cc. 1108, 1117, 1127',
      rule: 'lackOfCanonicalForm',
      detail: 'Required canonical form neither observed nor validly dispensed.',
      theorem: 'catholic_public_noncanonical_without_dispensation_invalid',
      module: 'Marriage',
    })
  }

  // Illiceity grounds
  if (cath && mc.belowConferenceLicitAge) {
    illicitCount++
    derivation.push({
      status: 'ILLICIT',
      canon: 'c. 1083 §2',
      rule: 'belowConferenceLicitAge',
      detail: 'Below Episcopal Conference licit age threshold (valid if ≥ 16/14, yet illicit).',
      theorem: 'valid_iff_no_invalidity_grounds',
      module: 'Marriage',
    })
  }
  const dispCult = activeImpediments.find((i) => i.key === 'disparityOfCult')
  if (dispCult && dispCult.dispensationValid && !mc.disparityConditionsFulfilled) {
    illicitCount++
    derivation.push({
      status: 'ILLICIT',
      canon: 'cc. 1086 §2, 1125–1126',
      rule: 'missingDisparityGuarantees',
      detail: 'Disparity of cult dispensed without required promises/guarantees.',
      theorem: 'valid_iff_no_invalidity_grounds',
      module: 'Marriage',
    })
  }
  if (cath && mc.condition === 'pastPresentTrueUnauthorized') {
    illicitCount++
    derivation.push({
      status: 'ILLICIT',
      canon: 'c. 1102 §3',
      rule: 'unauthorizedPastOrPresentCondition',
      detail: 'Fulfilled past/present condition placed without Local Ordinary written permission.',
      theorem: 'valid_iff_no_invalidity_grounds',
      module: 'Marriage',
    })
  }
  if (
    boundByForm &&
    !formDispValid &&
    mc.formKind === 'extraordinaryBeforeWitnesses' &&
    mc.competentUnreachable &&
    mc.witnessCount >= 2 &&
    (anyDanger || mc.foreseenOneMonth) &&
    !mc.otherClericCalledIfAvailable
  ) {
    illicitCount++
    derivation.push({
      status: 'ILLICIT',
      canon: 'c. 1116 §2',
      rule: 'availableClericNotCalled',
      detail: 'Another available priest/deacon was not summoned in extraordinary form.',
      theorem: 'extraordinary_form_valid_in_danger_of_death',
      module: 'Marriage',
    })
  }
  if (isMixed && !mc.hasMixedMarriagePermission) {
    illicitCount++
    derivation.push({
      status: 'ILLICIT',
      canon: 'c. 1124',
      rule: 'missingMixedMarriagePermission',
      detail: 'Mixed marriage between Catholic and baptized non-Catholic without permission (valid yet illicit).',
      theorem: 'unimpeded_mixed_marriage_without_permission_valid_yet_illicit',
      module: 'Marriage',
    })
  }
  if (isMixed && !formDispValid && mc.formKind === 'easternNonCatholicSacredMinister' && mc.sacredMinisterPresent) {
    illicitCount++
    derivation.push({
      status: 'ILLICIT',
      canon: 'c. 1127 §1',
      rule: 'easternRiteFormLiceityOnly',
      detail: 'Latin Catholic & Eastern non-Catholic before sacred minister: valid, canonical form for liceity only.',
      theorem: 'eastern_non_catholic_sacred_minister_form_rules',
      module: 'Marriage',
    })
  }

  const valid = invalidCount === 0
  const outcome: ActOutcome = valid
    ? { validity: 'valid', liceity: illicitCount === 0 ? 'licit' : 'illicit' }
    : { validity: 'invalid', liceity: 'illicit' }
  const isSacramental = valid && p1Bap && p2Bap

  derivation.push({
    status: isSacramental ? 'PASS' : 'NOTE',
    canon: 'c. 1055 §2',
    rule: `isSacramental = ${isSacramental}`,
    detail: isSacramental
      ? 'Valid matrimonial contract between two baptized persons is ipso facto a sacrament.'
      : valid
        ? 'Valid natural marriage bond (non-sacramental because at least one party is unbaptized).'
        : 'Invalid marriage cannot be sacramental.',
    theorem: isSacramental
      ? 'valid_marriage_between_baptized_is_sacrament'
      : 'invalid_marriage_not_sacramental',
    module: 'Marriage',
  })

  // Generate live copyable Lean 4 #eval snippet matching exact current inputs
  const formExpr =
    mc.formKind === 'ordinaryCanonical'
      ? `.ordinaryCanonical ${mc.competentAssistant} ${mc.witnessCount}`
      : mc.formKind === 'extraordinaryBeforeWitnesses'
        ? `.extraordinaryBeforeWitnesses ${mc.competentUnreachable} ${mc.foreseenOneMonth} ${mc.witnessCount} ${mc.otherClericCalledIfAvailable}`
        : mc.formKind === 'easternNonCatholicSacredMinister'
          ? `.easternNonCatholicSacredMinister ${mc.sacredMinisterPresent}`
          : `.${mc.formKind}`

  const dispEntries = activeImpediments
    .filter((i) => i.dispensationAttempted)
    .map(
      (i) =>
        `{ impediment := ${i.leanExpr}, authority := .${mc.dispensingAuthority}, context := ${leanDispCtx(mc.dispensationContext)}${
          i.key === 'disparityOfCult' ? `, disparityConditionsFulfilled := ${mc.disparityConditionsFulfilled}` : ''
        } }`
    )

  const extraFields: string[] = []
  if (mc.hasAntecedentPerpetualImpotence) extraFields.push('hasAntecedentPerpetualImpotence := true')
  if (mc.isSterile) extraFields.push('isSterile := true')
  if (mc.hasPriorValidBond) extraFields.push('hasPriorValidBond := true')
  if (mc.hasPerpetualDiocesanVow) extraFields.push('hasPerpetualDiocesanVow := true')
  if (mc.isAbductedOrDetained) extraFields.push('isAbductedOrDetained := true')
  if (mc.crime !== 'none') extraFields.push(`crime := some .${mc.crime}`)
  if (mc.consanguinity.enabled)
    extraFields.push(`consanguinity := some ⟨.${mc.consanguinity.line}, ${mc.consanguinity.degree}⟩`)
  if (mc.affinity.enabled)
    extraFields.push(
      `affinity := some ⟨${mc.affinity.priorMarriageValid}, ⟨.${mc.affinity.line}, ${mc.affinity.degree}⟩⟩`
    )
  if (mc.hasPublicProprietyFirstDegreeDirect) extraFields.push('hasPublicProprietyFirstDegreeDirect := true')
  if (mc.legalRelationship.enabled)
    extraFields.push(`legalRelationship := some ⟨.${mc.legalRelationship.line}, ${mc.legalRelationship.degree}⟩`)
  if (mc.urgentOmniaParata) extraFields.push('urgentOmniaParata := true')
  if (dispEntries.length > 0) extraFields.push(`dispensations := [${dispEntries.join(', ')}]`)
  if (mc.consentDefects.length > 0)
    extraFields.push(`consentDefects := [${mc.consentDefects.map((k) => CONSENT_DEFECT_META[k].leanCtor).join(', ')}]`)
  if (mc.condition === 'future') extraFields.push('conditions := [.future]')
  else if (mc.condition === 'pastPresentTrueAuthorized') extraFields.push('conditions := [.pastOrPresent true true]')
  else if (mc.condition === 'pastPresentTrueUnauthorized') extraFields.push('conditions := [.pastOrPresent true false]')
  else if (mc.condition === 'pastPresentFalse') extraFields.push('conditions := [.pastOrPresent false false]')
  extraFields.push(`form := ${formExpr}`)
  if (mc.formDispensationEnabled) {
    extraFields.push(
      `formDispensation := some { authority := .${mc.formDispensationAuthority}, context := ${leanDispCtx(mc.formDispensationContext)} }`
    )
  }
  if (!mc.hasMixedMarriagePermission) extraFields.push('hasMixedMarriagePermission := false')
  if (mc.belowConferenceLicitAge) extraFields.push('belowConferenceLicitAge := true')

  const leanSnippet = `import CanonLaw.Marriage
open CanonLaw CanonLaw.Marriage

${leanPerson('party1', 1, p1)}

${leanPerson('party2', 2, p2)}

#eval evaluateMarriage {
  party1 := party1,
  party2 := party2,
  ${extraFields.join(',\n  ')}
}
-- ⇒ { outcome := ⟨.${outcome.validity}, .${outcome.liceity}⟩, isSacramental := ${isSacramental} }`

  return {
    outcome,
    isSacramental,
    involvesCatholic: cath,
    boundByCanonicalForm: boundByForm,
    canonicalFormSatisfied,
    formDispensationValid: formDispValid,
    activeImpediments,
    derivation,
    leanSnippet,
  }
}

// ============================================================================
// 2. BOOK IV: SACRAMENTS (CanonLaw/Sacraments.lean, cc. 840–1054)
// ============================================================================

export type SacramentKey =
  | 'baptism'
  | 'confirmation'
  | 'eucharist'
  | 'penance'
  | 'anointingOfTheSick'
  | 'holyOrders'
  | 'matrimony'

export type OrderGrade = 'diaconate' | 'presbyterate' | 'episcopate'

export interface SacramentSimInput {
  sacrament: SacramentKey
  minister: Person
  recipient: Person
  usesTrueWater: boolean
  usesTrinitarianFormula: boolean
  inCaseOfNecessity: boolean
  designatedWhenOrdinaryAbsent: boolean
  properPreparationOrConsent: boolean
  recipientAlreadyConfirmed: boolean
  ministerHasSpecialFaculty: boolean
  usesConsecratedChrism: boolean
  usesPrescribedFormula: boolean
  recipientSuitablyDisposed: boolean
  usesWheatBread: boolean
  usesNaturalGrapeWine: boolean
  usesUnleavenedBread: boolean
  mixesWaterWithWine: boolean
  usesConsecratoryForm: boolean
  recipientProperlyDisposed: boolean
  ministerHasConfessionFaculty: boolean
  ministerLaicized: boolean
  isAccompliceInSixthCommandment: boolean
  usesAbsolutionForm: boolean
  penitentContriteAndDisposed: boolean
  inDangerFromSicknessOrOldAge: boolean
  usesBlessedOil: boolean
  hasPastoralRightOrConsent: boolean
  targetGrade: OrderGrade
  impositionOfHands: boolean
  consecratoryPrayer: boolean
  hasPontificalMandate: boolean
  hasCoConsecratorsOrDispensation: boolean
  hasDimissorialOrProperBishop: boolean
  meetsAgeAndCanonicalRequirements: boolean
  spouseBaptized: boolean
  validNaturalContract: boolean
  canonicalLiceityObserved: boolean
  ministerHasRightIntention: boolean
  undeclaredCensureWithJustRequest: boolean
}

export interface SacramentSimResult {
  outcome: ActOutcome
  imprintsCharacter: boolean
  isRepeatable: boolean
  derivation: DerivationStep[]
  leanSnippet: string
}

export function evaluateSacramentSim(s: SacramentSimInput): SacramentSimResult {
  const m = s.minister
  const r = s.recipient
  const rBap = isBaptized(r.baptism)
  const mCens = isCensured(m)
  const censureBlocked = mCens && !r.inDangerOfDeath && !s.undeclaredCensureWithJustRequest
  const imprintsCharacter =
    s.sacrament === 'baptism' || s.sacrament === 'confirmation' || s.sacrament === 'holyOrders'

  const derivation: DerivationStep[] = []
  let valid = true
  let licit = true
  let evalCall = ''

  const addCheck = (
    isValidityCheck: boolean,
    passed: boolean,
    canon: string,
    rule: string,
    detail: string,
    theorem: string
  ) => {
    if (isValidityCheck && !passed) valid = false
    if (!isValidityCheck && !passed) licit = false
    derivation.push({
      status: passed ? 'PASS' : isValidityCheck ? 'FAIL' : 'ILLICIT',
      canon,
      rule,
      detail,
      theorem,
      module: 'Sacraments',
    })
  }

  switch (s.sacrament) {
    case 'baptism': {
      addCheck(true, !rBap, 'cc. 845 §1, 864', '!recipient.isBaptized', rBap ? 'Already baptized (indelible character).' : 'Subject unbaptized.', 'baptism_cannot_be_repeated')
      addCheck(true, s.usesTrueWater, 'c. 849', 'usesTrueWater', s.usesTrueWater ? 'True natural water.' : 'Invalid matter (no true water).', 'baptism_without_water_invalid')
      addCheck(true, s.usesTrinitarianFormula, 'c. 849', 'usesTrinitarianFormula', s.usesTrinitarianFormula ? 'Trinitarian formula.' : 'Invalid form.', 'baptism_without_trinitarian_form_invalid')
      addCheck(true, s.ministerHasRightIntention, 'cc. 849, 861 §2', 'ministerHasRightIntention', s.ministerHasRightIntention ? 'Intends what Church does.' : 'Lacks sacramental intention.', 'baptism_valid_requires_essentials')
      const emergency = s.inCaseOfNecessity || r.inDangerOfDeath
      addCheck(
        false,
        emergency || isCleric(m.clericalState) || s.designatedWhenOrdinaryAbsent,
        'c. 861 §§1–2',
        'ministerLiceity',
        emergency ? 'Necessity / danger of death: any person baptizes licitly.' : isCleric(m.clericalState) ? 'Ordinary clerical minister.' : 'Lay baptism outside necessity is valid yet illicit.',
        emergency ? 'emergency_baptism_by_unbaptized_layperson_valid_and_licit' : 'lay_baptism_outside_necessity_valid_yet_illicit'
      )
      addCheck(false, emergency || !censureBlocked, 'c. 1335', '!ministerProhibitedByCensure', emergency || !censureBlocked ? 'No active censure prohibition.' : 'Minister impeded by censure.', 'ministerProhibitedByCensure_of_danger')
      evalCall = `#eval evaluateBaptism {
  minister := minister, recipient := recipient,
  usesTrueWater := ${s.usesTrueWater}, usesTrinitarianFormula := ${s.usesTrinitarianFormula},
  ministerHasRightIntention := ${s.ministerHasRightIntention}, inCaseOfNecessity := ${s.inCaseOfNecessity},
  designatedWhenOrdinaryAbsent := ${s.designatedWhenOrdinaryAbsent}, properPreparationOrConsent := ${s.properPreparationOrConsent}
}`
      break
    }

    case 'confirmation': {
      const competent =
        isBishop(m.clericalState) ||
        (isPriestOrBishop(m.clericalState) && (s.ministerHasSpecialFaculty || r.inDangerOfDeath))
      addCheck(true, rBap, 'cc. 842 §1, 889 §1', 'recipient.isBaptized', rBap ? 'Baptism gateway satisfied.' : 'Unbaptized cannot validly receive Confirmation.', 'baptism_gateway_for_other_sacraments')
      addCheck(true, !s.recipientAlreadyConfirmed, 'c. 845 §1', '!recipientAlreadyConfirmed', s.recipientAlreadyConfirmed ? 'Indelible character already imprinted.' : 'Not previously confirmed.', 'confirmation_cannot_be_repeated')
      addCheck(true, competent, 'cc. 882–883', 'competentMinister', competent ? 'Competent bishop or facultied/danger-of-death presbyter.' : 'Minister lacks Confirmation competence.', r.inDangerOfDeath ? 'confirmation_any_priest_in_danger_of_death_valid_and_licit' : 'confirmation_priest_without_faculty_outside_danger_invalid')
      addCheck(true, s.usesConsecratedChrism && s.usesPrescribedFormula && s.ministerHasRightIntention, 'c. 880', 'matterFormIntention', 'Consecrated chrism, prescribed formula, and right intention.', 'confirmation_lay_or_deacon_invalid')
      addCheck(false, r.inDangerOfDeath || (!censureBlocked && s.recipientSuitablyDisposed), 'cc. 889 §2, 1335', 'confirmationLiceity', r.inDangerOfDeath ? 'Danger of death overrides censure/preparation.' : 'Minister uncensured and recipient suitably disposed.', 'confirmation_any_priest_in_danger_of_death_valid_and_licit')
      evalCall = `#eval evaluateConfirmation {
  minister := minister, recipient := recipient,
  recipientAlreadyConfirmed := ${s.recipientAlreadyConfirmed}, ministerHasSpecialFaculty := ${s.ministerHasSpecialFaculty},
  usesConsecratedChrism := ${s.usesConsecratedChrism}, usesPrescribedFormula := ${s.usesPrescribedFormula},
  ministerHasRightIntention := ${s.ministerHasRightIntention}, recipientSuitablyDisposed := ${s.recipientSuitablyDisposed}
}`
      break
    }

    case 'eucharist': {
      addCheck(true, isPriestOrBishop(m.clericalState), 'c. 900 §1', 'minister.isPriestOrBishop', isPriestOrBishop(m.clericalState) ? 'Validly ordained priest or bishop.' : 'Only priest/bishop can confect Eucharist.', 'mass_requires_priest_or_bishop')
      addCheck(true, s.usesWheatBread && s.usesNaturalGrapeWine, 'c. 924 §§2–3', 'wheatBread ∧ naturalGrapeWine', s.usesWheatBread && s.usesNaturalGrapeWine ? 'Valid Eucharistic species.' : 'Invalid matter (must be wheat bread & natural grape wine).', 'mass_requires_wheat_bread_and_grape_wine')
      addCheck(true, s.usesConsecratoryForm && s.ministerHasRightIntention, 'c. 900', 'form ∧ rightIntention', 'Words of institution and right intention.', 'mass_non_priest_invalid')
      addCheck(true, rBap, 'cc. 842 §1, 912', 'recipient.isBaptized', rBap ? 'Baptized recipient.' : 'Unbaptized cannot validly receive.', 'unbaptized_cannot_validly_receive_other_sacraments')
      addCheck(false, !censureBlocked, 'cc. 900 §2, 1335 §2', '!ministerProhibitedByCensure', !censureBlocked ? (mCens ? 'Censure suspended under c. 1335 §2 just request / danger.' : 'Celebrant free from censure.') : 'Suspended/excommunicated priest confects VALIDLY yet ILLICITLY.', s.undeclaredCensureWithJustRequest ? 'mass_by_undeclared_censured_priest_on_just_request_valid_and_licit' : 'mass_by_suspended_priest_valid_yet_illicit')
      addCheck(false, s.usesUnleavenedBread, 'c. 926', 'usesUnleavenedBread', s.usesUnleavenedBread ? 'Unleavened wheat bread (Latin rite).' : 'Leavened wheat bread is valid yet illicit in Latin rite.', 'mass_leavened_wheat_bread_valid_yet_illicit')
      addCheck(false, s.mixesWaterWithWine, 'c. 924 §1', 'mixesWaterWithWine', s.mixesWaterWithWine ? 'Water mixed with wine.' : 'Omitting water is valid yet illicit.', 'mass_without_water_in_wine_valid_yet_illicit')
      evalCall = `#eval evaluateEucharist {
  minister := minister, recipient := recipient,
  usesWheatBread := ${s.usesWheatBread}, usesNaturalGrapeWine := ${s.usesNaturalGrapeWine},
  usesUnleavenedBread := ${s.usesUnleavenedBread}, mixesWaterWithWine := ${s.mixesWaterWithWine},
  usesConsecratoryForm := ${s.usesConsecratoryForm}, ministerHasRightIntention := ${s.ministerHasRightIntention},
  recipientProperlyDisposed := ${s.recipientProperlyDisposed}, undeclaredCensureWithJustRequest := ${s.undeclaredCensureWithJustRequest}
}`
      break
    }

    case 'penance': {
      const hasFac = r.inDangerOfDeath || (s.ministerHasConfessionFaculty && !s.ministerLaicized && !s.isAccompliceInSixthCommandment)
      addCheck(true, rBap, 'c. 842 §1', 'recipient.isBaptized', rBap ? 'Penitent baptized.' : 'Unbaptized cannot receive Penance.', 'baptism_gateway_for_other_sacraments')
      addCheck(true, isPriestOrBishop(m.clericalState), 'cc. 965, 290', 'minister.isPriestOrBishop', isPriestOrBishop(m.clericalState) ? 'Validly ordained priest/bishop (indelible c. 290).' : 'Non-priest cannot absolve.', 'penance_requires_priest_minister')
      addCheck(
        true,
        hasFac,
        r.inDangerOfDeath ? 'c. 976' : s.isAccompliceInSixthCommandment ? 'c. 977' : 'c. 966 §1',
        'hasRequiredFaculty',
        r.inDangerOfDeath
          ? 'Danger of death (c. 976): universal faculty supplied to ANY priest (even laicized, censured, or accomplice).'
          : s.isAccompliceInSixthCommandment
            ? 'Absolution of 6th-commandment accomplice is INVALID outside danger of death (c. 977).'
            : s.ministerLaicized
              ? 'Laicized priest lacks faculties outside danger of death (c. 292).'
              : s.ministerHasConfessionFaculty
                ? 'Active confession faculty.'
                : 'Lacks confession faculty (c. 966 §1).',
        r.inDangerOfDeath
          ? s.isAccompliceInSixthCommandment
            ? 'absolution_accomplice_in_danger_of_death_valid_and_licit'
            : 'absolution_censured_no_faculty_in_danger_valid_and_licit'
          : s.isAccompliceInSixthCommandment
            ? 'absolution_accomplice_outside_danger_invalid'
            : 'absolution_without_faculty_outside_danger_invalid'
      )
      addCheck(true, s.usesAbsolutionForm && s.ministerHasRightIntention && s.penitentContriteAndDisposed, 'cc. 959, 987', 'form ∧ intention ∧ contrition', 'Absolution form, right intention, and contrite penitent.', 'absolution_in_danger_of_death_valid_and_licit')
      addCheck(false, r.inDangerOfDeath || !censureBlocked, 'cc. 976, 1335 §2', 'penanceLiceity', r.inDangerOfDeath ? 'Valid AND licit in danger of death (c. 976).' : !censureBlocked ? 'No active censure prohibition.' : 'Confessor impeded by censure outside danger of death.', r.inDangerOfDeath ? 'absolution_in_danger_of_death_valid_and_licit' : 'absolution_by_undeclared_censured_priest_on_just_request_valid_and_licit')
      evalCall = `#eval evaluatePenance {
  minister := minister, recipient := recipient,
  ministerHasFaculty := ${s.ministerHasConfessionFaculty}, ministerLaicized := ${s.ministerLaicized},
  isAccompliceInSixthCommandment := ${s.isAccompliceInSixthCommandment}, usesAbsolutionForm := ${s.usesAbsolutionForm},
  ministerHasRightIntention := ${s.ministerHasRightIntention}, penitentContriteAndDisposed := ${s.penitentContriteAndDisposed},
  undeclaredCensureWithJustRequest := ${s.undeclaredCensureWithJustRequest}
}`
      break
    }

    case 'anointingOfTheSick': {
      addCheck(true, rBap, 'cc. 842 §1, 1004 §1', 'recipient.isBaptized', rBap ? 'Recipient baptized.' : 'Unbaptized cannot validly receive.', 'anointing_requires_baptized_reason_and_sickness_danger')
      addCheck(true, r.hasUseOfReason, 'c. 1004 §1', 'recipient.hasUseOfReason', r.hasUseOfReason ? 'Has attained use of reason.' : 'Infants/persons lacking use of reason cannot validly receive.', 'anointing_without_use_of_reason_invalid')
      addCheck(true, s.inDangerFromSicknessOrOldAge, 'c. 1004 §1', 'inDangerFromSicknessOrOldAge', s.inDangerFromSicknessOrOldAge ? 'In danger due to sickness or old age.' : 'Requires danger from sickness or old age.', 'anointing_without_sickness_danger_invalid')
      addCheck(true, isPriestOrBishop(m.clericalState), 'c. 1003 §1', 'minister.isPriestOrBishop', isPriestOrBishop(m.clericalState) ? 'Priest or bishop minister.' : 'Non-priest cannot validly anoint.', 'anointing_non_priest_invalid')
      addCheck(true, s.usesBlessedOil && s.usesPrescribedFormula && s.ministerHasRightIntention, 'cc. 998–1000', 'oil ∧ form ∧ intention', 'Blessed oil, prescribed formula, and right intention.', 'anointing_valid_and_licit')
      addCheck(false, r.inDangerOfDeath || (!censureBlocked && s.hasPastoralRightOrConsent), 'cc. 1003 §2, 1335', 'anointingLiceity', 'Uncensured priest with pastoral care/consent (or danger of death / c. 1335 §2).', 'anointing_by_undeclared_censured_priest_on_just_request_valid_and_licit')
      evalCall = `#eval evaluateAnointing {
  minister := minister, recipient := recipient,
  inDangerFromSicknessOrOldAge := ${s.inDangerFromSicknessOrOldAge}, usesBlessedOil := ${s.usesBlessedOil},
  usesPrescribedFormula := ${s.usesPrescribedFormula}, ministerHasRightIntention := ${s.ministerHasRightIntention},
  hasPastoralRightOrConsent := ${s.hasPastoralRightOrConsent}, undeclaredCensureWithJustRequest := ${s.undeclaredCensureWithJustRequest}
}`
      break
    }

    case 'holyOrders': {
      const targetRank = s.targetGrade === 'diaconate' ? 1 : s.targetGrade === 'presbyterate' ? 2 : 3
      const alreadyHas = targetRank <= clericalRank(r.clericalState)
      addCheck(true, isBishop(m.clericalState), 'c. 1012', 'minister.isBishop', isBishop(m.clericalState) ? 'Consecrated bishop minister.' : 'Only a consecrated bishop validly ordains.', 'holyOrders_non_bishop_minister_invalid')
      addCheck(true, rBap && r.sex === 'male', 'c. 1024', 'recipient.isBaptized ∧ sex = .male', rBap && r.sex === 'male' ? 'Baptized male candidate.' : 'Requires baptized male recipient.', r.sex !== 'male' ? 'holyOrders_female_recipient_invalid' : 'holyOrders_unbaptized_recipient_invalid')
      addCheck(true, !alreadyHas, 'c. 845 §1', '!targetGrade.alreadyReceived', !alreadyHas ? `Valid upward progression (${r.clericalState} → ${s.targetGrade}).` : `Indelible character: cannot repeat same or lower grade (${r.clericalState} → ${s.targetGrade}).`, alreadyHas ? 'holyOrders_same_or_lower_grade_invalid' : 'holyOrders_higher_grade_progression_valid')
      addCheck(true, s.impositionOfHands && s.consecratoryPrayer && s.ministerHasRightIntention, 'c. 1009 §2', 'imposition ∧ prayer ∧ intention', 'Imposition of hands, consecratory prayer, right intention.', 'holyOrders_valid_invariants')
      if (s.targetGrade === 'episcopate') {
        addCheck(false, s.hasPontificalMandate, 'c. 1013 · c. 1387', 'hasPontificalMandate', s.hasPontificalMandate ? 'Pontifical mandate held.' : 'Missing pontifical mandate: VALID yet GRAVELY ILLICIT (+ c. 1387 reserved excommunication!).', 'episcopal_consecration_without_mandate_valid_yet_illicit')
        addCheck(false, s.hasCoConsecratorsOrDispensation && r.clericalState === 'priest', 'cc. 1014, 378', 'coConsecrators ∧ isPriest', 'At least 2 co-consecrators / dispensation and presbyter candidate.', 'episcopal_consecration_without_coconsecrators_valid_yet_illicit')
      } else {
        addCheck(false, s.hasDimissorialOrProperBishop, 'c. 1015 · c. 1388 §1', 'hasDimissorialOrProperBishop', s.hasDimissorialOrProperBishop ? 'Proper bishop or dimissorial letters.' : 'Missing dimissorials: valid yet illicit (+ c. 1388 §1 suspension).', 'diaconate_or_presbyterate_without_dimissorials_valid_yet_illicit')
      }
      addCheck(false, !mCens && s.meetsAgeAndCanonicalRequirements, 'cc. 1025–1052', '!censured ∧ qualifications', 'Minister uncensured and candidate meets canonical qualifications.', 'episcopal_consecration_with_mandate_valid_and_licit')
      evalCall = `#eval evaluateHolyOrders {
  minister := minister, recipient := recipient, targetGrade := .${s.targetGrade},
  impositionOfHands := ${s.impositionOfHands}, consecratoryPrayer := ${s.consecratoryPrayer},
  ministerHasRightIntention := ${s.ministerHasRightIntention}, hasPontificalMandate := ${s.hasPontificalMandate},
  hasCoConsecratorsOrDispensation := ${s.hasCoConsecratorsOrDispensation},
  hasDimissorialOrProperBishop := ${s.hasDimissorialOrProperBishop},
  meetsAgeAndCanonicalRequirements := ${s.meetsAgeAndCanonicalRequirements}
}`
      break
    }

    case 'matrimony': {
      addCheck(true, rBap && s.spouseBaptized, 'c. 1055 §2', 'recipient.isBaptized ∧ spouse.isBaptized', rBap && s.spouseBaptized ? 'Both spouses validly baptized.' : 'Sacramental Matrimony requires BOTH spouses to be baptized.', 'matrimony_sacrament_requires_both_baptized')
      addCheck(true, s.validNaturalContract, 'c. 1055 §1', 'validNaturalContract', s.validNaturalContract ? 'Underlying matrimonial contract valid.' : 'Invalid natural contract cannot be sacramental.', 'matrimony_sacrament_requires_both_baptized')
      addCheck(false, s.canonicalLiceityObserved, 'c. 1124', 'canonicalLiceityObserved', 'Liceity permissions observed.', 'matrimony_sacrament_requires_both_baptized')
      evalCall = `#eval evaluateMatrimonySacrament {
  recipient := recipient,
  spouse := { recipient with id := 2, baptism := .${s.spouseBaptized ? 'baptizedCatholic' : 'unbaptized'} },
  validNaturalContract := ${s.validNaturalContract},
  canonicalLiceityObserved := ${s.canonicalLiceityObserved}
}`
      break
    }
  }

  const outcome = sacramentalOutcome(valid, licit)
  const leanSnippet = `import CanonLaw.Sacraments
open CanonLaw

${leanPerson('minister', 1, m)}

${leanPerson('recipient', 2, r)}

${evalCall}
-- ⇒ ⟨.${outcome.validity}, .${outcome.liceity}⟩`

  return { outcome, imprintsCharacter, isRepeatable: !imprintsCharacter, derivation, leanSnippet }
}

// ============================================================================
// 3. 2021 BOOK VI: PENAL & REMISSION (CanonLaw/Penal.lean, cc. 1311–1399)
// ============================================================================

export type Imputability = 'dolus' | 'culpa' | 'none'

export interface DelictSpec {
  key: string
  leanCtor: string
  canon: string
  label: string
  mode: 'lataeSententiae' | 'ferendaeSententiae'
  penaltyLabel: string
  censureKind: 'excommunication' | 'interdict' | 'suspension' | null
  reservedToApostolicSee: boolean
  punishesCulpa: boolean
  intrinsicallyEvilOrHarmfulToSouls: boolean
  pre2021Note?: string
}

export const BOOK6_DELICTS: DelictSpec[] = [
  {
    key: 'apostasyHeresyOrSchism',
    leanCtor: '.apostasyHeresyOrSchism',
    canon: 'c. 1364 §1',
    label: 'Apostasy, Heresy, or Schism',
    mode: 'lataeSententiae',
    penaltyLabel: 'Latae sententiae Excommunication (unreserved)',
    censureKind: 'excommunication',
    reservedToApostolicSee: false,
    punishesCulpa: false,
    intrinsicallyEvilOrHarmfulToSouls: true,
  },
  {
    key: 'obstinateRejectionOfDefinitiveDoctrine',
    leanCtor: '.obstinateRejectionOfDefinitiveDoctrine',
    canon: 'c. 1365',
    label: 'Obstinate Rejection of c. 750 §2 (Definitive Tenenda) / c. 752',
    mode: 'ferendaeSententiae',
    penaltyLabel: 'Ferendae sententiae Deprivation / Censure (NOT latae heresy)',
    censureKind: null,
    reservedToApostolicSee: false,
    punishesCulpa: false,
    intrinsicallyEvilOrHarmfulToSouls: true,
    pre2021Note: 'pre-2021 c. 1371 n. 1°',
  },
  {
    key: 'physicalForceAgainstRomanPontiff',
    leanCtor: '.physicalForceAgainstRomanPontiff',
    canon: 'c. 1370 §1',
    label: 'Physical Force Against the Roman Pontiff',
    mode: 'lataeSententiae',
    penaltyLabel: 'Latae sententiae Excommunication (reserved to Apostolic See)',
    censureKind: 'excommunication',
    reservedToApostolicSee: true,
    punishesCulpa: false,
    intrinsicallyEvilOrHarmfulToSouls: true,
  },
  {
    key: 'physicalForceAgainstBishop',
    leanCtor: '.physicalForceAgainstBishop',
    canon: 'c. 1370 §2',
    label: 'Physical Force Against a Bishop',
    mode: 'lataeSententiae',
    penaltyLabel: 'Latae sententiae Interdict (unreserved)',
    censureKind: 'interdict',
    reservedToApostolicSee: false,
    punishesCulpa: false,
    intrinsicallyEvilOrHarmfulToSouls: true,
  },
  {
    key: 'persistentDisobedienceAfterWarning',
    leanCtor: '.persistentDisobedienceAfterWarning',
    canon: 'c. 1371 §1',
    label: 'Persistent Disobedience to Lawful Command After Warning',
    mode: 'ferendaeSententiae',
    penaltyLabel: 'Ferendae sententiae Censure or Deprivation',
    censureKind: null,
    reservedToApostolicSee: false,
    punishesCulpa: false,
    intrinsicallyEvilOrHarmfulToSouls: false,
    pre2021Note: 'pre-2021 c. 1371 n. 2°',
  },
  {
    key: 'negligentAbuseOfEcclesiasticalOffice',
    leanCtor: '.negligentAbuseOfEcclesiasticalOffice',
    canon: 'c. 1378 §2',
    label: 'Culpably Negligent Abuse/Omission of Ecclesiastical Office',
    mode: 'ferendaeSententiae',
    penaltyLabel: 'Ferendae sententiae Expiatory Penalty (expressly punishes culpa)',
    censureKind: null,
    reservedToApostolicSee: false,
    punishesCulpa: true,
    intrinsicallyEvilOrHarmfulToSouls: false,
  },
  {
    key: 'attemptedOrdinationOfWoman',
    leanCtor: '.attemptedOrdinationOfWoman',
    canon: 'c. 1379 §3',
    label: 'Attempted Ordination of a Woman',
    mode: 'lataeSententiae',
    penaltyLabel: 'Latae sententiae Excommunication (reserved to Apostolic See)',
    censureKind: 'excommunication',
    reservedToApostolicSee: true,
    punishesCulpa: false,
    intrinsicallyEvilOrHarmfulToSouls: true,
  },
  {
    key: 'desecrationOfConsecratedSpecies',
    leanCtor: '.desecrationOfConsecratedSpecies',
    canon: 'c. 1382 §1',
    label: 'Desecration / Sacrilegious Retention of Consecrated Species',
    mode: 'lataeSententiae',
    penaltyLabel: 'Latae sententiae Excommunication (reserved to Apostolic See)',
    censureKind: 'excommunication',
    reservedToApostolicSee: true,
    punishesCulpa: false,
    intrinsicallyEvilOrHarmfulToSouls: true,
    pre2021Note: 'pre-2021 c. 1367',
  },
  {
    key: 'absolutionOfAccomplice',
    leanCtor: '.absolutionOfAccomplice',
    canon: 'c. 1384',
    label: 'Absolution of Accomplice in Sin Against 6th Commandment (c. 977)',
    mode: 'lataeSententiae',
    penaltyLabel: 'Latae sententiae Excommunication (reserved to Apostolic See)',
    censureKind: 'excommunication',
    reservedToApostolicSee: true,
    punishesCulpa: false,
    intrinsicallyEvilOrHarmfulToSouls: true,
    pre2021Note: 'pre-2021 c. 1378 §1',
  },
  {
    key: 'directViolationOfSacramentalSeal',
    leanCtor: '.directViolationOfSacramentalSeal',
    canon: 'c. 1386 §1',
    label: 'Direct Violation of the Sacramental Seal',
    mode: 'lataeSententiae',
    penaltyLabel: 'Latae sententiae Excommunication (reserved to Apostolic See)',
    censureKind: 'excommunication',
    reservedToApostolicSee: true,
    punishesCulpa: false,
    intrinsicallyEvilOrHarmfulToSouls: true,
    pre2021Note: 'pre-2021 c. 1388 §1',
  },
  {
    key: 'indirectViolationOfSacramentalSeal',
    leanCtor: '.indirectViolationOfSacramentalSeal',
    canon: 'c. 1386 §1 (2nd cl.)',
    label: 'Indirect Violation of the Sacramental Seal',
    mode: 'ferendaeSententiae',
    penaltyLabel: 'Ferendae sententiae Penalty According to Gravity',
    censureKind: null,
    reservedToApostolicSee: false,
    punishesCulpa: false,
    intrinsicallyEvilOrHarmfulToSouls: true,
  },
  {
    key: 'consecrationOfBishopWithoutMandate',
    leanCtor: '.consecrationOfBishopWithoutMandate',
    canon: 'c. 1387',
    label: 'Episcopal Consecration Without Pontifical Mandate',
    mode: 'lataeSententiae',
    penaltyLabel: 'Latae sententiae Excommunication (reserved to Apostolic See)',
    censureKind: 'excommunication',
    reservedToApostolicSee: true,
    punishesCulpa: false,
    intrinsicallyEvilOrHarmfulToSouls: true,
    pre2021Note: 'pre-2021 c. 1382',
  },
  {
    key: 'receivingOrdinationWithoutDimissorials',
    leanCtor: '.receivingOrdinationWithoutDimissorials',
    canon: 'c. 1388 §1',
    label: 'Receiving Sacred Ordination Without Dimissorial Letters',
    mode: 'lataeSententiae',
    penaltyLabel: 'Latae sententiae Suspension (unreserved)',
    censureKind: 'suspension',
    reservedToApostolicSee: false,
    punishesCulpa: false,
    intrinsicallyEvilOrHarmfulToSouls: false,
    pre2021Note: 'pre-2021 c. 1383',
  },
  {
    key: 'homicideOrGraveWounding',
    leanCtor: '.homicideOrGraveWounding',
    canon: 'c. 1397 §1',
    label: 'Homicide, Abduction, Mutilation, or Grave Wounding',
    mode: 'ferendaeSententiae',
    penaltyLabel: 'Ferendae sententiae Expiatory Penalty (c. 1336 §§2–4)',
    censureKind: null,
    reservedToApostolicSee: false,
    punishesCulpa: false,
    intrinsicallyEvilOrHarmfulToSouls: true,
  },
  {
    key: 'procuredAbortion',
    leanCtor: '.procuredAbortion',
    canon: 'c. 1397 §2',
    label: 'Procured Abortion',
    mode: 'lataeSententiae',
    penaltyLabel: 'Latae sententiae Excommunication (unreserved)',
    censureKind: 'excommunication',
    reservedToApostolicSee: false,
    punishesCulpa: false,
    intrinsicallyEvilOrHarmfulToSouls: true,
    pre2021Note: 'pre-2021 c. 1398',
  },
  {
    key: 'offenseAgainstSixthCommandmentWithMinor',
    leanCtor: '.offenseAgainstSixthCommandmentWithMinor',
    canon: 'c. 1398 §1',
    label: 'Delict Against 6th Commandment With Minor / Vulnerable Person',
    mode: 'ferendaeSententiae',
    penaltyLabel: 'Ferendae sententiae Deprivation of Office / Dismissal from Clerical State',
    censureKind: null,
    reservedToApostolicSee: false,
    punishesCulpa: false,
    intrinsicallyEvilOrHarmfulToSouls: true,
  },
]

export const EXEMPTING_FACTORS = [
  { key: 'nonCulpableIgnorance', label: 'Non-culpable ignorance of law', canon: 'c. 1323 n. 2°' },
  { key: 'physicalForceOrAccident', label: 'Physical force or unforeseen accident', canon: 'c. 1323 n. 3°' },
  { key: 'graveFearOrNecessity', label: 'Grave fear / necessity (downgraded if evil)', canon: 'c. 1323 n. 4°' },
  { key: 'legitimateSelfDefense', label: 'Lawful self-defense w/ moderation', canon: 'c. 1323 n. 5°' },
  { key: 'nonCulpablePutativeExcuse', label: 'Non-culpable putative excuse', canon: 'c. 1323 n. 7°' },
] as const

export const MITIGATING_FACTORS = [
  { key: 'imperfectUseOfReason', label: 'Imperfect use of reason', canon: 'c. 1324 §1 n. 1°' },
  { key: 'culpableDrunkennessOrDisturbance', label: 'Culpable drunkenness / disturbance', canon: 'c. 1324 §1 n. 2°' },
  { key: 'heatOfPassion', label: 'Serious heat of passion', canon: 'c. 1324 §1 n. 3°' },
  { key: 'excessiveSelfDefense', label: 'Excessive self-defense', canon: 'c. 1324 §1 n. 6°' },
  { key: 'graveUnjustProvocation', label: 'Grave unjust provocation', canon: 'c. 1324 §1 n. 7°' },
  { key: 'nonCulpableIgnoranceOfPenalty', label: 'Non-culpable ignorance of penalty', canon: 'c. 1324 §1 n. 9°' },
  { key: 'diminishedGraveImputability', label: 'Diminished grave imputability', canon: 'c. 1324 §1 n. 10°' },
] as const

export type SevenYearCanonKey =
  | 'c1376'
  | 'c1377'
  | 'c1378'
  | 'c1393_1'
  | 'c1394'
  | 'c1395'
  | 'c1397'
  | 'c1398_2'

export type PrescriptionCategoryKey =
  | 'standardThreeYear'
  | 'sevenYear'
  | 'twentyYearMinorAbuse'
  | 'ddfSpecialNorms'

export const SEVEN_YEAR_CANONS: { key: SevenYearCanonKey; label: string }[] = [
  { key: 'c1376', label: 'c. 1376 — Illegal alienation / theft of Church goods' },
  { key: 'c1377', label: 'c. 1377 — Bribery in ecclesiastical office' },
  { key: 'c1378', label: 'c. 1378 — Abuse or negligent omission of office' },
  { key: 'c1393_1', label: 'c. 1393 §1 — Clerical / religious unlawful trading' },
  { key: 'c1394', label: 'c. 1394 — Attempted marriage by cleric / religious' },
  { key: 'c1395', label: 'c. 1395 — Clerical concubinage / coerced 6th cmdt.' },
  { key: 'c1397', label: 'c. 1397 — Homicide, abduction, wounding, abortion' },
  { key: 'c1398_2', label: 'c. 1398 §2 — Non-clerical religious / lay office minor abuse' },
]

export interface PenalSimInput {
  isCatholicOffender: boolean
  age: number
  hasUseOfReason: boolean
  deliberatelySoughtImpairment: boolean
  delictKey: string
  imputability: Imputability
  exemptingFactors: string[]
  mitigatingFactors: string[]
  censureStatus: 'undeclaredLataeSententiae' | 'declaredOrImposed'
  remittingAuthority: AuthorityLevel
  ministerIsPriestOrBishop: boolean
  ministerIsBishop: boolean
  inSacramentalForum: boolean
  hasConfessionFaculty: boolean
  penitentInDangerOfDeath: boolean
  urgentGraveBurden: boolean
  hasSpecialApostolicFaculty: boolean
  withdrewFromContumacy: boolean
  // 2021 c. 1362 Criminal Action Prescription (CanonLaw.PenalProcedureAndDelicts)
  prescriptionCategory: PrescriptionCategoryKey
  sevenYearCanon: SevenYearCanonKey
  offenseEndYear: number
  hasMinorVictimBirthYear: boolean
  minorVictimBirthYear: number
  currentYear: number
  citedOrExtraJudicialNotified: boolean
  proceduralSuspensionYears: number
  ddfDerogatedPrescription: boolean
}

export interface PenalSimResult {
  delict: DelictSpec
  outcomeKind:
    | 'noPenalty_notCatholic'
    | 'noPenalty_imputability'
    | 'noPenalty_exempt1323'
    | 'lataeSententiaeShielded'
    | 'mitigatedFerendaeSententiae'
    | 'imposableFerendaeSententiae'
    | 'incurredLataeSententiae'
  headline: string
  remission: {
    outcome: 'cannotRemit' | 'remittedNoRecourse' | 'remittedWithRecourseRequired'
    headline: string
    canon: string
  }
  prescription: {
    isPrescribed: boolean
    windowYears: number
    startYear: number
    suspensionBonusYears: number
    expiryYear: number
    derogatedByDDF: boolean
    headline: string
    canon: string
  }
  derivation: DerivationStep[]
  leanSnippet: string
}

export function evaluatePenalSim(input: PenalSimInput): PenalSimResult {
  const delict = BOOK6_DELICTS.find((d) => d.key === input.delictKey) ?? BOOK6_DELICTS[0]
  const derivation: DerivationStep[] = []
  const exemptions: string[] = []
  const mitigations: string[] = []

  // Step 1: c. 11 Catholic subjection
  derivation.push({
    status: input.isCatholicOffender ? 'PASS' : 'EXEMPT',
    canon: 'c. 11',
    rule: `offender.isCatholic = ${input.isCatholicOffender}`,
    detail: input.isCatholicOffender
      ? 'Subject to ecclesiastical penal law.'
      : 'Non-Catholics are not bound by merely ecclesiastical penal laws.',
    theorem: 'nonCatholic_not_penalized',
    module: 'Penal',
  })

  // Step 2: c. 1321 imputability
  const impSuffices =
    input.imputability === 'dolus' || (input.imputability === 'culpa' && delict.punishesCulpa)
  derivation.push({
    status: impSuffices ? 'PASS' : 'EXEMPT',
    canon: 'c. 1321 §§2–3',
    rule: `Imputability.sufficesFor (.${input.imputability}) ${delict.punishesCulpa}`,
    detail: impSuffices
      ? input.imputability === 'dolus'
        ? 'Grave dolus satisfies subjective imputability.'
        : 'Express culpa provision satisfied (c. 1378 §2).'
      : input.imputability === 'none'
        ? 'No grave imputability: no penalty incurred.'
        : `${delict.canon} does not expressly punish culpa; dolus required.`,
    theorem:
      input.imputability === 'culpa' && delict.punishesCulpa
        ? 'negligent_office_abuse_punishable_under_culpa'
        : 'absent_dolus_or_express_culpa_no_penalty',
    module: 'Penal',
  })

  // Step 3: c. 1323 Exemptions
  if (input.age < 16) {
    exemptions.push('age < 16 (c. 1323 n. 1°)')
    derivation.push({
      status: 'EXEMPT',
      canon: 'c. 1323 n. 1°',
      rule: `offender.age (${input.age}) < 16`,
      detail: 'Complete statutory exemption from any penalty.',
      theorem: 'under_sixteen_never_penalized',
      module: 'Penal',
    })
  }
  if (!input.hasUseOfReason) {
    if (input.deliberatelySoughtImpairment) {
      derivation.push({
        status: 'FAIL',
        canon: 'c. 1326 §1 n. 4°',
        rule: 'deliberatelySoughtImpairment = true',
        detail: 'Deliberately sought impairment overrides c. 1323 n. 6° lack-of-reason defense.',
        theorem: 'deliberate_impairment_overrides_reason_and_drunkenness_defenses',
        module: 'Penal',
      })
    } else if (!input.mitigatingFactors.includes('culpableDrunkennessOrDisturbance')) {
      exemptions.push('lack of use of reason (c. 1323 n. 6°)')
      derivation.push({
        status: 'EXEMPT',
        canon: 'c. 1323 n. 6°',
        rule: '!hasUseOfReason',
        detail: 'Complete exemption for lack of use of reason.',
        theorem: 'lack_of_use_of_reason_never_penalized',
        module: 'Penal',
      })
    }
  }
  for (const ef of input.exemptingFactors) {
    if (ef === 'graveFearOrNecessity') {
      if (!delict.intrinsicallyEvilOrHarmfulToSouls) {
        exemptions.push('grave fear on non-evil delict (c. 1323 n. 4°)')
        derivation.push({
          status: 'EXEMPT',
          canon: 'c. 1323 n. 4°',
          rule: 'graveFearOrNecessity (non-evil act)',
          detail: 'Administrative/disciplinary delict: grave fear completely exempts.',
          theorem: 'grave_fear_exempts_non_evil_delict',
          module: 'Penal',
        })
      } else {
        mitigations.push('grave fear downgraded to c. 1324 §1 n. 5°')
        derivation.push({
          status: 'SHIELDED',
          canon: 'c. 1323 n. 4° → c. 1324 §1 n. 5°',
          rule: 'graveFearOrNecessity (intrinsically evil proviso)',
          detail: 'Act is intrinsically evil / harms souls: downgraded from exemption to mitigation (still shields latae sententiae!).',
          theorem: 'grave_fear_always_blocks_latae_sententiae',
          module: 'Penal',
        })
      }
    } else {
      const meta = EXEMPTING_FACTORS.find((x) => x.key === ef)
      if (meta) {
        exemptions.push(meta.canon)
        derivation.push({
          status: 'EXEMPT',
          canon: meta.canon,
          rule: ef,
          detail: `${meta.label}: unconditional complete exemption.`,
          theorem: 'unconditional_exemption_prevents_penalty',
          module: 'Penal',
        })
      }
    }
  }

  // Step 4: c. 1324 §1 Mitigations
  if (input.age >= 16 && input.age < 18) {
    mitigations.push('minor 16–17 (c. 1324 §1 n. 4°)')
    derivation.push({
      status: 'SHIELDED',
      canon: 'c. 1324 §1 n. 4°, §3',
      rule: `16 ≤ offender.age (${input.age}) < 18`,
      detail: 'Minor who completed 16th year: shielded from any latae sententiae penalty.',
      theorem: 'minor_never_incurs_latae_sententiae',
      module: 'Penal',
    })
  }
  for (const mf of input.mitigatingFactors) {
    if (mf === 'culpableDrunkennessOrDisturbance' && input.deliberatelySoughtImpairment) {
      derivation.push({
        status: 'FAIL',
        canon: 'c. 1326 §1 n. 4°',
        rule: 'deliberatelySoughtImpairment overrides c. 1324 §1 n. 2°',
        detail: 'Deliberately sought drunkenness does not mitigate.',
        theorem: 'deliberate_impairment_overrides_reason_and_drunkenness_defenses',
        module: 'Penal',
      })
      continue
    }
    const meta = MITIGATING_FACTORS.find((x) => x.key === mf)
    if (meta) {
      mitigations.push(meta.canon)
      derivation.push({
        status: 'SHIELDED',
        canon: `${meta.canon}, c. 1324 §3`,
        rule: mf,
        detail: `${meta.label}: triggers c. 1324 §3 latae sententiae shield / ferendae diminution.`,
        theorem: 'mitigating_factor_blocks_latae_sententiae_all',
        module: 'Penal',
      })
    }
  }

  // Determine final penalty evaluation
  let outcomeKind: PenalSimResult['outcomeKind']
  let headline = ''
  if (!input.isCatholicOffender) {
    outcomeKind = 'noPenalty_notCatholic'
    headline = 'noPenalty .notBoundByEcclesiasticalLaw'
  } else if (!impSuffices) {
    outcomeKind = 'noPenalty_imputability'
    headline = 'noPenalty .lacksRequiredImputability'
  } else if (exemptions.length > 0) {
    outcomeKind = 'noPenalty_exempt1323'
    headline = 'noPenalty .exemptUnderCanon1323'
  } else if (mitigations.length > 0) {
    if (delict.mode === 'lataeSententiae') {
      outcomeKind = 'lataeSententiaeShielded'
      headline = 'lataeSententiaeShielded (c. 1324 §3)'
    } else {
      outcomeKind = 'mitigatedFerendaeSententiae'
      headline = 'mitigatedFerendaeSententiae (c. 1324 §1)'
    }
  } else if (delict.mode === 'lataeSententiae') {
    outcomeKind = 'incurredLataeSententiae'
    headline = `incurredLataeSententiae · ${delict.penaltyLabel}`
    derivation.push({
      status: 'FAIL',
      canon: `${delict.canon}, c. 1314`,
      rule: 'evaluatePenalty',
      detail: `Incurred ipso facto: ${delict.penaltyLabel}.`,
      theorem:
        delict.key === 'consecrationOfBishopWithoutMandate'
          ? 'consecration_without_mandate_incurs_reserved_excommunication'
          : delict.key === 'apostasyHeresyOrSchism'
            ? 'canon1364_heresy_incurs_latae_sententiae_excommunication'
            : 'procured_abortion_incurs_unreserved_excommunication',
      module: 'Penal',
    })
  } else {
    outcomeKind = 'imposableFerendaeSententiae'
    headline = `imposableFerendaeSententiae · ${delict.penaltyLabel}`
    derivation.push({
      status: 'ILLICIT',
      canon: `${delict.canon}, c. 1314`,
      rule: 'evaluatePenalty',
      detail: `Not incurred automatically; imposable by judge/superior: ${delict.penaltyLabel}.`,
      theorem:
        delict.key === 'obstinateRejectionOfDefinitiveDoctrine'
          ? 'heresy_vs_definitive_tenenda_rejection_contrast'
          : delict.key === 'offenseAgainstSixthCommandmentWithMinor'
            ? 'canon1398_cleric_offense_with_minor_deprivation_and_dismissal_eligible'
            : 'canon1371_persistent_disobedience_ferendae',
      module: 'Penal',
    })
  }

  // Step 5: Censure Remission (cc. 1354–1358, c. 976)
  const reserved = delict.reservedToApostolicSee
  const censureKind = delict.censureKind ?? 'excommunication'
  let remOutcome: PenalSimResult['remission']['outcome'] = 'cannotRemit'
  let remHeadline = 'cannotRemit'
  let remCanon = 'cc. 1354–1358'
  let remTheorem = 'below_apostolic_see_cannot_ordinarily_remit_reserved'

  if (!input.withdrewFromContumacy) {
    remHeadline = 'cannotRemit (contumacy not withdrawn)'
    remCanon = 'c. 1358 §1'
    remTheorem = 'no_remission_without_withdrawal_from_contumacy'
  } else if (input.remittingAuthority === 'apostolicSee') {
    remOutcome = 'remittedNoRecourse'
    remHeadline = 'remittedNoRecourse (Apostolic See)'
    remCanon = 'cc. 1354–1355'
    remTheorem = 'apostolic_see_can_remit_any_censure'
  } else if (
    input.hasSpecialApostolicFaculty &&
    (isLocalOrdinaryOrHigher(input.remittingAuthority) ||
      (input.inSacramentalForum && input.ministerIsPriestOrBishop))
  ) {
    remOutcome = 'remittedNoRecourse'
    remHeadline = 'remittedNoRecourse (Special Apostolic Faculty)'
    remCanon = 'c. 1354 §§2–3'
    remTheorem = 'apostolic_see_can_remit_any_censure'
  } else if (!reserved && isLocalOrdinaryOrHigher(input.remittingAuthority)) {
    remOutcome = 'remittedNoRecourse'
    remHeadline = 'remittedNoRecourse (Local Ordinary)'
    remCanon = 'c. 1355 §§1–2'
    remTheorem = 'local_ordinary_can_remit_unreserved_censure'
  } else if (
    !reserved &&
    input.censureStatus === 'undeclaredLataeSententiae' &&
    input.inSacramentalForum &&
    input.ministerIsBishop
  ) {
    remOutcome = 'remittedNoRecourse'
    remHeadline = 'remittedNoRecourse (Bishop in Confession)'
    remCanon = 'c. 1355 §2 n. 3°'
    remTheorem = 'local_ordinary_can_remit_unreserved_censure'
  } else if (input.penitentInDangerOfDeath && input.inSacramentalForum && input.ministerIsPriestOrBishop) {
    if (reserved || input.censureStatus === 'declaredOrImposed') {
      remOutcome = 'remittedWithRecourseRequired'
      remHeadline = 'remittedWithRecourseRequired (c. 976 + c. 1357 §3)'
      remCanon = 'cc. 976, 1357 §3'
      remTheorem = 'danger_of_death_reserved_requires_recourse'
    } else {
      remOutcome = 'remittedNoRecourse'
      remHeadline = 'remittedNoRecourse (c. 976 Danger of Death)'
      remCanon = 'c. 976'
      remTheorem = 'danger_of_death_any_priest_can_remit_any_censure'
    }
  } else if (
    input.urgentGraveBurden &&
    input.inSacramentalForum &&
    input.ministerIsPriestOrBishop &&
    input.hasConfessionFaculty &&
    input.censureStatus === 'undeclaredLataeSententiae' &&
    (censureKind === 'excommunication' || censureKind === 'interdict')
  ) {
    remOutcome = 'remittedWithRecourseRequired'
    remHeadline = 'remittedWithRecourseRequired (1-month recourse, c. 1357)'
    remCanon = 'c. 1357 §§1–2'
    remTheorem = 'confessor_urgent_remission_reserved_excommunication'
  } else {
    remHeadline = reserved
      ? 'cannotRemit (reserved to Apostolic See)'
      : 'cannotRemit (incompetent / missing forum conditions)'
    remCanon = reserved ? 'c. 1354 §3' : 'cc. 1355–1357'
    remTheorem = !input.ministerIsPriestOrBishop && input.penitentInDangerOfDeath
      ? 'non_priest_cannot_remit_in_danger_of_death'
      : 'local_ordinary_cannot_ordinarily_remit_reserved_censure'
  }

  derivation.push({
    status: remOutcome === 'cannotRemit' ? 'FAIL' : remOutcome === 'remittedWithRecourseRequired' ? 'REMIT' : 'PASS',
    canon: remCanon,
    rule: `evaluateCensureRemission → .${remOutcome}`,
    detail: remHeadline,
    theorem: remTheorem,
    module: 'Penal',
  })

  // Step 6: 2021 Revised c. 1362 Criminal Action Prescription (CanonLaw.PenalProcedureAndDelicts)
  const prescWindow =
    input.prescriptionCategory === 'standardThreeYear'
      ? 3
      : input.prescriptionCategory === 'sevenYear'
        ? 7
        : 20
  const prescDerogableByDDF =
    input.prescriptionCategory === 'twentyYearMinorAbuse' ||
    input.prescriptionCategory === 'ddfSpecialNorms'
  const prescStartYear =
    input.prescriptionCategory === 'twentyYearMinorAbuse' && input.hasMinorVictimBirthYear
      ? Math.max(input.offenseEndYear, input.minorVictimBirthYear + 18)
      : input.offenseEndYear
  const prescSuspensionBonus = input.citedOrExtraJudicialNotified
    ? Math.min(Math.max(0, input.proceduralSuspensionYears), 3)
    : 0
  const prescExpiryYear = prescStartYear + prescWindow + prescSuspensionBonus
  const prescDerogated = input.ddfDerogatedPrescription && prescDerogableByDDF
  const isPrescribed = prescDerogated ? false : prescExpiryYear <= input.currentYear

  let prescHeadline = ''
  let prescCanon = '2021 c. 1362 §§1–3'
  let prescTheorem = 'prescription_windows_strictly_ordered'
  if (prescDerogated) {
    prescHeadline = 'open (DDF derogated from prescription)'
    prescCanon = 'c. 1362 §1 n. 1°, SST Art. 8 §3'
    prescTheorem = 'ddf_derogation_prevents_prescription'
  } else if (input.prescriptionCategory === 'twentyYearMinorAbuse') {
    prescCanon = '2021 c. 1362 §1 n. 2° & §2 (c. 1398 §1)'
    prescHeadline = isPrescribed
      ? `prescribed (20-yr clock from ${prescStartYear} expired in ${prescExpiryYear})`
      : `open until ${prescExpiryYear} (20-yr clock starts at ${prescStartYear}${input.hasMinorVictimBirthYear ? `, victim age 18` : ''}${prescSuspensionBonus > 0 ? ` + ${prescSuspensionBonus}y susp.` : ''})`
    prescTheorem =
      input.hasMinorVictimBirthYear && input.currentYear < input.minorVictimBirthYear + 38
        ? 'canon1398_not_prescribed_before_victim_age_38'
        : 'canon1398_age_ten_victim_still_open_at_25_years'
  } else if (input.prescriptionCategory === 'sevenYear') {
    prescCanon = `2021 c. 1362 §1 n. 2° (${input.sevenYearCanon.replace('_', ' §')})`
    prescHeadline = isPrescribed
      ? `prescribed (7-yr clock expired in ${prescExpiryYear})`
      : `open until ${prescExpiryYear} (7-yr window${prescSuspensionBonus > 0 ? ` + ${prescSuspensionBonus}y susp.` : ''})`
    prescTheorem =
      prescSuspensionBonus > 0 && prescStartYear + prescWindow <= input.currentYear && !isPrescribed
        ? 'citation_suspends_prescription_up_to_three_years'
        : 'seven_year_delict_boundary'
  } else if (input.prescriptionCategory === 'ddfSpecialNorms') {
    prescCanon = '2021 c. 1362 §1 n. 1° (DDF SST)'
    prescHeadline = isPrescribed
      ? `prescribed (20-yr DDF window expired in ${prescExpiryYear}; derogable by DDF)`
      : `open until ${prescExpiryYear} (20-yr DDF window${prescSuspensionBonus > 0 ? ` + ${prescSuspensionBonus}y susp.` : ''})`
    prescTheorem = 'prescription_windows_strictly_ordered'
  } else {
    prescCanon = '2021 c. 1362 §1 (default 3-yr)'
    prescHeadline = isPrescribed
      ? `prescribed (3-yr clock expired in ${prescExpiryYear})`
      : `open until ${prescExpiryYear} (3-yr window${prescSuspensionBonus > 0 ? ` + ${prescSuspensionBonus}y susp.` : ''})`
    prescTheorem =
      prescSuspensionBonus > 0 && prescStartYear + prescWindow <= input.currentYear && !isPrescribed
        ? 'citation_suspends_prescription_up_to_three_years'
        : 'standard_delict_three_year_boundary'
  }

  derivation.push({
    status: isPrescribed ? 'FAIL' : prescDerogated ? 'REMIT' : 'PASS',
    canon: prescCanon,
    rule: `CriminalActionClock.isPrescribed → ${isPrescribed}`,
    detail: prescHeadline,
    theorem: prescTheorem,
    module: 'PenalProcedureAndDelicts',
  })

  const prescCatLean =
    input.prescriptionCategory === 'standardThreeYear'
      ? '.standardThreeYear'
      : input.prescriptionCategory === 'sevenYear'
        ? `.sevenYear .${input.sevenYearCanon}`
        : input.prescriptionCategory === 'twentyYearMinorAbuse'
          ? '.twentyYearMinorAbuse'
          : '.ddfSpecialNorms'

  const victimBirthLean =
    input.prescriptionCategory === 'twentyYearMinorAbuse' && input.hasMinorVictimBirthYear
      ? `some ${input.minorVictimBirthYear}`
      : 'none'

  const penaltyLeanResult =
    outcomeKind === 'noPenalty_notCatholic'
      ? '.noPenalty .notBoundByEcclesiasticalLaw'
      : outcomeKind === 'noPenalty_imputability'
        ? '.noPenalty .lacksRequiredImputability'
        : outcomeKind === 'noPenalty_exempt1323'
          ? '.noPenalty .exemptUnderCanon1323'
          : outcomeKind === 'lataeSententiaeShielded'
            ? '.lataeSententiaeShielded (...)'
            : outcomeKind === 'mitigatedFerendaeSententiae'
              ? '.mitigatedFerendaeSententiae (...)'
              : outcomeKind === 'incurredLataeSententiae'
                ? '.incurredLataeSententiae (...)'
                : '.imposableFerendaeSententiae (...)'

  const leanSnippet = `import CanonLaw.Penal
import CanonLaw.PenalProcedureAndDelicts
open CanonLaw

def offender : Person :=
  { id := 1, sex := .male, age := ${input.age}, baptism := .${input.isCatholicOffender ? 'baptizedCatholic' : 'unbaptized'},
    hasUseOfReason := ${input.hasUseOfReason}, clericalState := .lay, hasPerpetualPontificalVow := false,
    inDangerOfDeath := ${input.penitentInDangerOfDeath}, underExcommunication := false, suspended := false }

#eval evaluatePenalty {
  offender := offender,
  delict := ${delict.leanCtor},
  imputability := .${input.imputability},
  exemptingFactors := [${input.exemptingFactors.map((e) => `.${e}`).join(', ')}],
  mitigatingFactors := [${input.mitigatingFactors.map((m) => `.${m}`).join(', ')}],
  deliberatelySoughtImpairment := ${input.deliberatelySoughtImpairment}
}
-- ⇒ ${penaltyLeanResult}

#eval evaluateCensureRemission {
  censure := { kind := .${censureKind}, reservation := .${reserved ? 'reservedToApostolicSee' : 'unreserved'}, status := .${input.censureStatus} },
  authority := .${input.remittingAuthority},
  minister := { offender with id := 2, clericalState := .${input.ministerIsBishop ? 'bishop' : input.ministerIsPriestOrBishop ? 'priest' : 'lay'} },
  penitent := offender,
  inSacramentalForum := ${input.inSacramentalForum}, hasConfessionFaculty := ${input.hasConfessionFaculty},
  urgentGraveBurden := ${input.urgentGraveBurden}, hasSpecialApostolicFaculty := ${input.hasSpecialApostolicFaculty},
  withdrewFromContumacy := ${input.withdrewFromContumacy}
}
-- ⇒ .${remOutcome}

#eval CanonLaw.PenalProcedureAndDelicts.CriminalActionClock.isPrescribed {
  category := ${prescCatLean},
  offenseEndYear := ${input.offenseEndYear},
  minorVictimBirthYear := ${victimBirthLean},
  currentYear := ${input.currentYear},
  citedOrExtraJudicialNotified := ${input.citedOrExtraJudicialNotified},
  proceduralSuspensionYears := ${input.proceduralSuspensionYears},
  ddfDerogatedPrescription := ${input.ddfDerogatedPrescription}
}
-- ⇒ ${isPrescribed}`

  return {
    delict,
    outcomeKind,
    headline,
    remission: { outcome: remOutcome, headline: remHeadline, canon: remCanon },
    prescription: {
      isPrescribed,
      windowYears: prescWindow,
      startYear: prescStartYear,
      suspensionBonusYears: prescSuspensionBonus,
      expiryYear: prescExpiryYear,
      derogatedByDDF: prescDerogated,
      headline: prescHeadline,
      canon: prescCanon,
    },
    derivation,
    leanSnippet,
  }
}

// ============================================================================
// 4. BOOK V: TEMPORAL GOODS ALIENATION (CanonLaw/TemporalGoods.lean)
// ============================================================================

export interface AlienationSimInput {
  isPublicJuridicPerson: boolean
  isStablePatrimony: boolean
  assetValue: number
  minSum: number
  maxSum: number
  assetNature: 'ordinaryAsset' | 'exVotoGift' | 'preciousArtisticOrHistorical'
  isDivisibleAsset: boolean
  hasPreviouslyAlienatedParts: boolean
  previousAlienatedValue: number
  priorAlienatedPartsDisclosed: boolean
  hasDiocesanBishopPermission: boolean
  hasFinanceCouncilConsent: boolean
  hasCollegeOfConsultorsConsent: boolean
  hasInterestedPartiesConsent: boolean
  hasHolySeePermission: boolean
  hasJustCause: boolean
  hasWrittenExpertAppraisal: boolean
  buyerRelation: 'unrelated' | 'administratorSelf' | 'directKinship' | 'collateralKinship'
  buyerKinshipDegree: number
  isMinimalValueAsset: boolean
  hasSpecialWrittenPermission1298: boolean
}

export interface AlienationSimResult {
  outcome: ActOutcome
  selfDealingOutcome: ActOutcome
  governedByBookV: boolean
  requiresHolySee: boolean
  effectiveValue: number
  kinshipBarTriggered: boolean
  derivation: DerivationStep[]
  leanSnippet: string
}

export function evaluateAlienationSim(a: AlienationSimInput): AlienationSimResult {
  const derivation: DerivationStep[] = []
  const effectiveValue =
    a.isDivisibleAsset && a.hasPreviouslyAlienatedParts
      ? a.assetValue + a.previousAlienatedValue
      : a.assetValue

  if (!a.isPublicJuridicPerson) {
    derivation.push({
      status: 'EXEMPT',
      canon: 'c. 1257 §§1–2',
      rule: 'good.isEcclesiasticalGood = false',
      detail: 'Private juridic person goods are governed by their own statutes, not Book V c. 1292.',
      theorem: 'private_juridic_person_exempt_from_c1292',
      module: 'TemporalGoods',
    })
    const leanSnippet = `import CanonLaw.TemporalGoods
open CanonLaw CanonLaw.TemporalGoods

#eval evaluateAlienation {
  good := { owner := .privateJuridicPerson, value := ${a.assetValue}, isStablePatrimony := ${a.isStablePatrimony}, nature := .${a.assetNature} },
  thresholds := { minSum := ${a.minSum}, maxSum := ${Math.max(a.minSum, a.maxSum)} },
  permissions := {}
}
-- ⇒ ActOutcome.validLicit`
    return {
      outcome: { validity: 'valid', liceity: 'licit' },
      selfDealingOutcome: { validity: 'valid', liceity: 'licit' },
      governedByBookV: false,
      requiresHolySee: false,
      effectiveValue,
      kinshipBarTriggered: false,
      derivation,
      leanSnippet,
    }
  }

  derivation.push({
    status: 'PASS',
    canon: 'c. 1257 §1',
    rule: 'good.isEcclesiasticalGood = true',
    detail: 'Public juridic person asset is an ecclesiastical good governed by Book V.',
    theorem: 'public_juridic_person_governed_by_bookV',
    module: 'TemporalGoods',
  })

  const requiresHolySee =
    a.assetNature === 'exVotoGift' ||
    a.assetNature === 'preciousArtisticOrHistorical' ||
    (a.isStablePatrimony && effectiveValue > a.maxSum)
  const requiresLocal = (a.isStablePatrimony && effectiveValue > a.minSum) || requiresHolySee

  let valid = true
  let licit = true

  if (requiresLocal) {
    const checkVal = (ok: boolean, canon: string, rule: string, detail: string, theorem: string) => {
      if (!ok) valid = false
      derivation.push({ status: ok ? 'PASS' : 'FAIL', canon, rule, detail, theorem, module: 'TemporalGoods' })
    }
    checkVal(a.hasDiocesanBishopPermission, 'c. 1292 §1', 'diocesanBishopPermission', a.hasDiocesanBishopPermission ? 'Diocesan Bishop permission obtained.' : 'Missing Diocesan Bishop permission.', 'missing_diocesan_bishop_permission_invalidates_c1292')
    checkVal(a.hasFinanceCouncilConsent, 'cc. 1292 §1, 127 §1', 'financeCouncilConsent', a.hasFinanceCouncilConsent ? 'Finance Council consent obtained.' : 'Missing mandatory Finance Council consent.', 'missing_finance_council_consent_invalidates_c1292')
    checkVal(a.hasCollegeOfConsultorsConsent, 'cc. 1292 §1, 127 §1', 'collegeOfConsultorsConsent', a.hasCollegeOfConsultorsConsent ? 'College of Consultors consent obtained.' : 'Missing mandatory College of Consultors consent.', 'missing_consultors_consent_invalidates_c1292')
    checkVal(a.hasInterestedPartiesConsent, 'c. 1292 §1', 'interestedPartiesConsent', a.hasInterestedPartiesConsent ? 'Interested parties consent obtained.' : 'Missing interested parties consent.', 'missing_interested_parties_consent_invalidates_c1292')

    if (a.isDivisibleAsset && a.hasPreviouslyAlienatedParts) {
      checkVal(
        a.priorAlienatedPartsDisclosed,
        'c. 1292 §3',
        'previouslyAlienatedPartsDisclosed',
        a.priorAlienatedPartsDisclosed
          ? `Prior alienated parts (${a.previousAlienatedValue.toLocaleString()}) disclosed; cumulative value ${effectiveValue.toLocaleString()}.`
          : 'Undisclosed prior alienated parts invalidate permission (secus licentia irrita est).',
        a.priorAlienatedPartsDisclosed
          ? 'divisible_cumulative_value_triggers_holy_see'
          : 'undisclosed_prior_divisible_invalidates_alienation'
      )
    }

    if (requiresHolySee) {
      checkVal(
        a.hasHolySeePermission,
        'c. 1292 §2',
        'holySeePermission',
        a.hasHolySeePermission
          ? 'Holy See permission obtained.'
          : a.assetNature === 'exVotoGift'
            ? 'Ex-voto gift ALWAYS requires Holy See permission.'
            : a.assetNature === 'preciousArtisticOrHistorical'
              ? 'Precious artistic/historical asset ALWAYS requires Holy See permission.'
              : `Effective value (${effectiveValue.toLocaleString()}) exceeds maxSum (${a.maxSum.toLocaleString()}): Holy See permission required.`,
        a.assetNature === 'exVotoGift'
          ? 'ex_voto_without_holy_see_always_invalid'
          : a.assetNature === 'preciousArtisticOrHistorical'
            ? 'precious_asset_without_holy_see_always_invalid'
            : 'exceeding_maxSum_without_holy_see_invalid'
      )
    }

    // c. 1293 liceity
    if (!a.hasJustCause || !a.hasWrittenExpertAppraisal) {
      licit = false
      derivation.push({
        status: 'ILLICIT',
        canon: 'c. 1293 §1 nn. 1°–2°',
        rule: 'justCause ∧ hasWrittenExpertAppraisal',
        detail: 'Missing just cause and/or written expert appraisal renders alienation valid yet illicit (if c. 1292 permissions hold).',
        theorem: 'alienation_valid_yet_illicit_without_just_cause_or_appraisal',
        module: 'TemporalGoods',
      })
    } else {
      derivation.push({
        status: 'PASS',
        canon: 'c. 1293 §1',
        rule: 'justCause ∧ hasWrittenExpertAppraisal',
        detail: 'Just cause and written expert appraisal satisfied.',
        theorem: 'diocesan_between_thresholds_fully_valid_licit',
        module: 'TemporalGoods',
      })
    }
  } else {
    derivation.push({
      status: 'PASS',
      canon: 'cc. 1291–1292',
      rule: 'requiresLocalAlienationPermission = false',
      detail: 'Below minSum (or not stable patrimony) and neither ex-voto nor precious.',
      theorem: 'non_stable_ordinary_asset_not_subject_to_c1292',
      module: 'TemporalGoods',
    })
  }

  // c. 1298 Self-Dealing & Kinship check (aligned with TemporalGoods.withinCanon1298Kinship)
  const within4th =
    a.buyerRelation === 'administratorSelf' ||
    (a.buyerRelation === 'directKinship' && a.buyerKinshipDegree >= 1) ||
    (a.buyerRelation === 'collateralKinship' && a.buyerKinshipDegree <= 4)
  const kinshipBarTriggered = within4th && !a.isMinimalValueAsset
  const selfDealingPermitted = !kinshipBarTriggered || a.hasSpecialWrittenPermission1298
  const selfDealingOutcome: ActOutcome = selfDealingPermitted
    ? { validity: 'valid', liceity: 'licit' }
    : { validity: 'valid', liceity: 'illicit' }

  derivation.push({
    status: selfDealingPermitted ? 'PASS' : 'ILLICIT',
    canon: 'c. 1298',
    rule: `isPermittedUnderCanon1298 = ${selfDealingPermitted}`,
    detail: !within4th
      ? a.buyerRelation === 'collateralKinship'
        ? `Collateral degree ${a.buyerKinshipDegree} exceeds 4th-degree kinship limit.`
        : 'Unrelated counterparty.'
      : a.isMinimalValueAsset
        ? 'Minimal-value asset exception applies.'
        : a.hasSpecialWrittenPermission1298
          ? 'Cleared by special written permission of competent authority.'
          : 'Prohibited sale/lease to administrator or relative within 4th degree of consanguinity/affinity without special written permission.',
    theorem:
      a.buyerRelation === 'administratorSelf'
        ? 'canon1298_blocks_self_administrator'
        : a.buyerRelation === 'directKinship'
          ? 'canon1298_blocks_direct_line_consanguinity'
          : a.buyerRelation === 'collateralKinship' && a.buyerKinshipDegree > 4
            ? 'canon1298_allows_collateral_consanguinity_beyond_four'
            : a.isMinimalValueAsset
              ? 'canon1298_allows_minimal_value_asset'
              : a.hasSpecialWrittenPermission1298
                ? 'canon1298_allows_with_special_written_permission'
                : 'canon1298_blocks_collateral_consanguinity_le_four',
    module: 'TemporalGoods',
  })

  if (!valid) {
    derivation.push({
      status: 'NOTE',
      canon: 'c. 1296',
      rule: 'evaluateCanon1296',
      detail: 'Canonically invalid alienation (even if civilly valid) gives grounds for personal/real restitutory action.',
      theorem: 'canon1296_grounds_when_canonically_invalid_and_civilly_valid',
      module: 'TemporalGoods',
    })
  }

  const outcome = sacramentalOutcome(valid, licit)
  const counterpartyExpr =
    a.buyerRelation === 'unrelated'
      ? '.unrelated'
      : a.buyerRelation === 'administratorSelf'
        ? '.selfAdministrator'
        : a.buyerRelation === 'directKinship'
          ? `.consanguinity ⟨.direct, ${a.buyerKinshipDegree}⟩`
          : `.consanguinity ⟨.collateral, ${a.buyerKinshipDegree}⟩`

  const leanSnippet = `import CanonLaw.TemporalGoods
open CanonLaw CanonLaw.TemporalGoods

def asset : TemporalGood :=
  { owner := .publicDiocesanOrSubject, value := ${a.assetValue},
    isStablePatrimony := ${a.isStablePatrimony}, nature := .${a.assetNature},
    isMinimalValue := ${a.isMinimalValueAsset} }

#eval evaluateAlienation {
  good := asset,
  thresholds := { minSum := ${a.minSum}, maxSum := ${Math.max(a.minSum, a.maxSum)} },
  permissions := {
    diocesanBishopPermission := ${a.hasDiocesanBishopPermission},
    financeCouncilConsent := ${a.hasFinanceCouncilConsent},
    collegeOfConsultorsConsent := ${a.hasCollegeOfConsultorsConsent},
    interestedPartiesConsent := ${a.hasInterestedPartiesConsent},
    holySeePermission := ${a.hasHolySeePermission}
  },
  divisible := {
    isDivisible := ${a.isDivisibleAsset},
    hasPreviouslyAlienatedParts := ${a.hasPreviouslyAlienatedParts},
    previousAlienatedValue := ${a.previousAlienatedValue},
    previouslyAlienatedPartsDisclosed := ${a.priorAlienatedPartsDisclosed}
  },
  justCause := ${a.hasJustCause ? 'some .evidentUtility' : 'none'},
  hasWrittenExpertAppraisal := ${a.hasWrittenExpertAppraisal}
}
-- ⇒ ⟨.${outcome.validity}, .${outcome.liceity}⟩

#eval evaluateSelfDealing {
  good := asset, txKind := .sale,
  counterparty := ${counterpartyExpr},
  hasSpecialWrittenPermission := ${a.hasSpecialWrittenPermission1298}
}
-- ⇒ ⟨.${selfDealingOutcome.validity}, .${selfDealingOutcome.liceity}⟩`

  return {
    outcome,
    selfDealingOutcome,
    governedByBookV: true,
    requiresHolySee,
    effectiveValue,
    kinshipBarTriggered,
    derivation,
    leanSnippet,
  }
}

// ============================================================================
// 5. BOOK VII: PROCESSES & 2015 MITIS IUDEX (CanonLaw/Processes.lean)
// ============================================================================

export interface ProcessesSimInput {
  processTrack: 'ordinary' | 'processusBrevior'
  bothSpousesConsent: boolean
  nullityIsManifest: boolean
  decidingAuthority: 'diocesanBishop' | 'judicialVicar' | 'collegiateTribunal' | 'singleClericalJudge'
  defenderOfBondCitedOrIntervened: boolean
  moralCertitudeAttained: boolean
  appealFiledInTime: boolean
  usefulDaysSincePublication: number
  respondentStatus: 'ordinarySubject' | 'bishopContentious' | 'bishopPenal' | 'cardinal' | 'headOfState' | 'romanPontiff'
  tribunalTier: 'firstInstance' | 'secondInstanceAppellate' | 'romanRota' | 'romanPontiff'
  decreeAuthor: 'diocesanBishop' | 'authoritySubjectToBishop' | 'romanPontiff' | 'ecumenicalCouncil'
  remonstratioDays: number
  recourseDays: number
}

export interface ProcessesSimResult {
  mitisStatus:
    | 'affirmativeExecutable'
    | 'remitToOrdinary'
    | 'nonConstat'
    | 'invalidActs'
    | 'inadmissibleBrevior'
    | 'pendingAppeal'
  mitisLabel: string
  mitisCanon: string
  forumCompetent: boolean
  forumLabel: string
  forumCanon: string
  recourseAdmissible: boolean
  recourseLabel: string
  recourseCanon: string
  derivation: DerivationStep[]
  leanSnippet: string
}

export function evaluateProcessesSim(p: ProcessesSimInput): ProcessesSimResult {
  const derivation: DerivationStep[] = []
  let mitisStatus: ProcessesSimResult['mitisStatus'] = 'affirmativeExecutable'
  let mitisLabel = ''
  let mitisCanon = 'cc. 1683, 1687 §1'

  // 1. Marriage Nullity Process (cc. 1433, 1608, 1643, 1679, 1683–1687)
  if (!p.defenderOfBondCitedOrIntervened) {
    mitisStatus = 'invalidActs'
    mitisLabel = 'Invalid judicial acts (Defender omitted)'
    mitisCanon = 'cc. 1432–1433'
    derivation.push({
      status: 'FAIL',
      canon: 'cc. 1432–1433',
      rule: 'defenderOfBondParticipated = false',
      detail: 'Defender of the Bond neither cited nor intervened before sentence: judicial acts invalid.',
      theorem: 'uncited_uninvolved_defender_invalidates_marriage_nullity_acts',
      module: 'Processes',
    })
  } else if (p.processTrack === 'processusBrevior') {
    if (!p.bothSpousesConsent) {
      mitisStatus = 'inadmissibleBrevior'
      mitisLabel = 'Inadmissible for briefer process — use ordinary process'
      mitisCanon = 'c. 1683 n. 1°'
      derivation.push({
        status: 'FAIL',
        canon: 'c. 1683 n. 1°',
        rule: 'petitionMode = .unilateralWithoutConsent',
        detail: 'Processus brevior requires joint petition or consent of both spouses.',
        theorem: 'briefer_process_rejects_unilateral_petition',
        module: 'Processes',
      })
    } else if (!p.nullityIsManifest) {
      mitisStatus = 'inadmissibleBrevior'
      mitisLabel = 'Inadmissible for briefer process — use ordinary process'
      mitisCanon = 'c. 1683 n. 2°'
      derivation.push({
        status: 'FAIL',
        canon: 'c. 1683 n. 2°',
        rule: 'circumstancesRenderNullityManifest = false',
        detail: 'Circumstances must render nullity manifest without more accurate inquiry.',
        theorem: 'briefer_process_requires_manifest_nullity',
        module: 'Processes',
      })
    } else if (p.decidingAuthority !== 'diocesanBishop') {
      mitisStatus = 'invalidActs'
      mitisLabel = 'Incompetent judge (Diocesan Bishop only)'
      mitisCanon = 'c. 1687 §1'
      derivation.push({
        status: 'FAIL',
        canon: 'c. 1687 §1',
        rule: `judge = .${p.decidingAuthority} ≠ .diocesanBishop`,
        detail: 'Only the Diocesan Bishop himself is competent to decide processus brevior.',
        theorem: 'briefer_process_only_diocesan_bishop_competent',
        module: 'Processes',
      })
    } else if (!p.moralCertitudeAttained) {
      mitisStatus = 'remitToOrdinary'
      mitisLabel = 'Remit to ordinary process (no moral certitude)'
      mitisCanon = 'cc. 1608, 1687 §1'
      derivation.push({
        status: 'REMIT',
        canon: 'cc. 1608, 1687 §1',
        rule: 'proofs.hasMoralCertitude = false',
        detail: 'Without moral certitude, Diocesan Bishop does not pronounce negative sentence — MUST remit to ordinary process.',
        theorem: 'briefer_process_without_moral_certitude_remits_to_ordinary',
        module: 'Processes',
      })
    } else if (p.appealFiledInTime) {
      mitisStatus = 'pendingAppeal'
      mitisLabel = 'Appealed — execution suspended'
      mitisCanon = 'c. 1687 §3'
      derivation.push({
        status: 'ILLICIT',
        canon: 'c. 1687 §3',
        rule: 'appealFiled = true',
        detail: 'Timely appeal suspends execution pending Metropolitan / Roman Rota review.',
        theorem: 'appeal_suspends_first_affirmative_executability',
        module: 'Processes',
      })
    } else {
      mitisStatus = 'affirmativeExecutable'
      mitisLabel = 'Affirmative (processus brevior); executable'
      mitisCanon = 'cc. 1683, 1687 §1'
      derivation.push({
        status: 'PASS',
        canon: 'cc. 1683, 1687 §1',
        rule: 'evaluateBrieferProcess = .affirmativeNullitySentence',
        detail: 'Joint consent, manifest nullity, Defender intervened, Diocesan Bishop reached moral certitude.',
        theorem: 'briefer_process_affirmative_iff',
        module: 'Processes',
      })
    }
  } else {
    // Ordinary process
    if (!p.moralCertitudeAttained) {
      mitisStatus = 'nonConstat'
      mitisLabel = 'Non constat de nullitate (bond upheld)'
      mitisCanon = 'cc. 1608 §4, 1060'
      derivation.push({
        status: 'FAIL',
        canon: 'cc. 1608 §4, 1060',
        rule: 'hasMoralCertitude = false',
        detail: 'Absent moral certitude ex actis et probatis, judge must uphold favor of marriage.',
        theorem: 'marriage_nullity_doubt_upholds_bond',
        module: 'Processes',
      })
    } else if (p.appealFiledInTime || p.usefulDaysSincePublication <= 15) {
      mitisStatus = 'pendingAppeal'
      mitisLabel = p.appealFiledInTime ? 'Appealed — execution suspended' : 'Pending 15-day appeal window'
      mitisCanon = 'cc. 1630 §1, 1679'
      derivation.push({
        status: 'REMIT',
        canon: 'cc. 1630 §1, 1679–1680',
        rule: 'isExecutableUnderMitisIudex = false',
        detail: p.appealFiledInTime
          ? 'Timely appeal suspends executability.'
          : `Appeal window not yet elapsed (${p.usefulDaysSincePublication} ≤ 15 useful days).`,
        theorem: p.appealFiledInTime
          ? 'appeal_suspends_first_affirmative_executability'
          : 'first_affirmative_not_executable_during_appeal_window',
        module: 'Processes',
      })
    } else {
      mitisStatus = 'affirmativeExecutable'
      mitisLabel = 'First affirmative sentence; executable'
      mitisCanon = 'c. 1679 (Mitis Iudex)'
      derivation.push({
        status: 'PASS',
        canon: '2015 Mitis Iudex c. 1679',
        rule: 'isExecutableUnderMitisIudex = true',
        detail: 'Single unappealed affirmative sentence after 15 useful days is executable (abolishing mandatory double-conforming rule).',
        theorem: 'mitis_iudex_single_affirmative_executable_when_unappealed',
        module: 'Processes',
      })
    }
  }

  derivation.push({
    status: 'NOTE',
    canon: 'cc. 1643–1644',
    rule: 'passesIntoResIudicata = false',
    detail: 'Status-of-persons causes NEVER become res iudicata; always reopenable via nova propositio upon new grave proofs.',
    theorem: 'marriage_nullity_never_res_iudicata',
    module: 'Processes',
  })

  // 2. Competent Forum & Prima Sedes (cc. 1404–1406)
  let forumCompetent = false
  let forumLabel = ''
  let forumCanon = 'cc. 1404–1406'
  if (p.respondentStatus === 'romanPontiff') {
    forumCompetent = false
    forumLabel = 'Irremediably null — Prima Sedes'
    forumCanon = 'cc. 1404, 1406 §1'
    derivation.push({
      status: 'FAIL',
      canon: 'cc. 1404, 1406 §1',
      rule: 'Prima Sedes a nemine iudicatur',
      detail: 'The First See is judged by no one; acts are considered null (pro infectis habentur).',
      theorem: 'prima_sedes_judged_by_no_one',
      module: 'Processes',
    })
  } else if (
    p.respondentStatus === 'cardinal' ||
    p.respondentStatus === 'headOfState' ||
    p.respondentStatus === 'bishopPenal'
  ) {
    forumCompetent = p.tribunalTier === 'romanPontiff'
    forumLabel = forumCompetent ? 'Competent (papal reserved)' : 'Absolutely incompetent (papal reserved)'
    forumCanon = 'cc. 1405 §1, 1406 §1'
    derivation.push({
      status: forumCompetent ? 'PASS' : 'FAIL',
      canon: 'cc. 1405 §1, 1406 §1',
      rule: `evaluateCompetence .${p.tribunalTier} .${p.respondentStatus}`,
      detail: forumCompetent
        ? 'Reserved solely to the Roman Pontiff.'
        : 'Non-papal tribunal is absolutely incompetent on c. 1405 §1 papal-reserved cause.',
      theorem: 'papal_reserved_competent_iff_romanPontiff',
      module: 'Processes',
    })
  } else if (p.respondentStatus === 'bishopContentious') {
    forumCompetent = p.tribunalTier === 'romanRota' || p.tribunalTier === 'romanPontiff'
    forumLabel = forumCompetent ? 'Competent (Roman Rota / Pope)' : 'Absolutely incompetent (Rota reserved)'
    forumCanon = 'c. 1405 §3 n. 1°'
    derivation.push({
      status: forumCompetent ? 'PASS' : 'FAIL',
      canon: 'c. 1405 §3 n. 1°',
      rule: `evaluateCompetence .${p.tribunalTier} .bishopContentious`,
      detail: forumCompetent
        ? 'Roman Rota (or Roman Pontiff) is competent for contentious cases of bishops.'
        : 'Local tribunals are absolutely incompetent on c. 1405 §3 rotal-reserved cases.',
      theorem: 'bishop_penal_vs_contentious_rota_competence',
      module: 'Processes',
    })
  } else {
    forumCompetent = true
    forumLabel = 'Competent (ordinary forum)'
    forumCanon = 'cc. 1407–1419'
    derivation.push({
      status: 'PASS',
      canon: 'cc. 1407–1419',
      rule: `evaluateCompetence .${p.tribunalTier} (.ordinarySubject true)`,
      detail: 'Competent tribunal for ordinary physical/juridic person.',
      theorem: 'relative_incompetence_not_irremediable',
      module: 'Processes',
    })
  }

  // 3. Hierarchical Recourse (cc. 1732–1737)
  let recourseAdmissible = false
  let recourseLabel = ''
  let recourseCanon = 'cc. 1732–1737'
  const exemptRemonstratio = p.decreeAuthor === 'authoritySubjectToBishop'

  if (p.decreeAuthor === 'romanPontiff' || p.decreeAuthor === 'ecumenicalCouncil') {
    recourseAdmissible = false
    recourseLabel = 'Excluded — supreme authority'
    recourseCanon = 'cc. 333 §3, 1732'
    derivation.push({
      status: 'FAIL',
      canon: 'cc. 333 §3, 1732',
      rule: `author = .${p.decreeAuthor}`,
      detail: 'No hierarchical recourse against decrees of Roman Pontiff or Ecumenical Council.',
      theorem:
        p.decreeAuthor === 'romanPontiff'
          ? 'no_hierarchical_recourse_against_roman_pontiff'
          : 'no_hierarchical_recourse_against_ecumenical_council',
      module: 'Processes',
    })
  } else if (!exemptRemonstratio && p.remonstratioDays > 10) {
    recourseAdmissible = false
    recourseLabel = `Untimely remonstratio (${p.remonstratioDays}d > 10d)`
    recourseCanon = 'c. 1734 §2'
    derivation.push({
      status: 'FAIL',
      canon: 'c. 1734 §2',
      rule: `remonstratioUsefulDays (${p.remonstratioDays}) ≤ 10`,
      detail: 'Prior written remonstratio must be proposed within 10 useful days.',
      theorem: 'remonstratio_after_10_useful_days_bars_recourse',
      module: 'Processes',
    })
  } else if (p.recourseDays > 15) {
    recourseAdmissible = false
    recourseLabel = `Untimely recourse (${p.recourseDays}d > 15d)`
    recourseCanon = 'c. 1737 §2'
    derivation.push({
      status: 'FAIL',
      canon: 'c. 1737 §2',
      rule: `recourseUsefulDays (${p.recourseDays}) ≤ 15`,
      detail: 'Hierarchical recourse must be proposed within 15 useful days.',
      theorem: 'recourse_after_15_useful_days_inadmissible',
      module: 'Processes',
    })
  } else {
    recourseAdmissible = true
    recourseLabel = exemptRemonstratio
      ? 'Admissible (exempt from remonstratio)'
      : 'Admissible'
    recourseCanon = exemptRemonstratio ? 'cc. 1734 §3, 1737 §2' : 'cc. 1734 §2, 1737 §2'
    derivation.push({
      status: 'PASS',
      canon: exemptRemonstratio ? 'cc. 1734 §3 n. 1°, 1737 §2' : 'cc. 1734 §2, 1737 §2',
      rule: 'evaluateAdministrativeRecourse = .admissible',
      detail: exemptRemonstratio
        ? 'Recourse to bishop against subordinate decree is exempt from prior remonstratio.'
        : 'Timely remonstratio (≤ 10d) and hierarchical recourse (≤ 15d).',
      theorem: exemptRemonstratio
        ? 'recourse_against_subordinate_exempt_from_remonstratio'
        : 'diocesan_bishop_timely_recourse_admissible',
      module: 'Processes',
    })
  }

  const subjectExpr =
    p.respondentStatus === 'ordinarySubject' ? '.ordinarySubject true' : `.${p.respondentStatus}`

  const breviorLeanOut =
    !p.defenderOfBondCitedOrIntervened || !p.bothSpousesConsent || !p.nullityIsManifest
      ? '.inadmissibleUseOrdinaryProcess'
      : p.decidingAuthority !== 'diocesanBishop'
        ? '.incompetentJudge'
        : p.moralCertitudeAttained
          ? '.affirmativeNullitySentence'
          : '.remitToOrdinaryProcess'

  const ordinaryLeanOut =
    p.defenderOfBondCitedOrIntervened &&
    p.moralCertitudeAttained &&
    !p.appealFiledInTime &&
    p.usefulDaysSincePublication > 15

  const forumLeanOut =
    p.respondentStatus === 'romanPontiff'
      ? '.nonExistentPrimaSedes'
      : forumCompetent
        ? '.competent'
        : '.absolutelyIncompetent'

  const recourseLeanOut =
    p.decreeAuthor === 'romanPontiff' || p.decreeAuthor === 'ecumenicalCouncil'
      ? '.excludedSupremeAuthority'
      : !exemptRemonstratio && p.remonstratioDays > 10
        ? '.missingOrUntimelyRemonstratio'
        : p.recourseDays > 15
          ? '.untimelyRecourse'
          : '.admissible'

  const nullityEvalSnippet =
    p.processTrack === 'processusBrevior'
      ? `#eval evaluateBrieferProcess
  { petitionMode := .${p.bothSpousesConsent ? 'bothSpousesJointly' : 'unilateralWithoutConsent'},
    circumstancesRenderNullityManifest := ${p.nullityIsManifest},
    defenderOfBondParticipated := ${p.defenderOfBondCitedOrIntervened} }
  .${p.decidingAuthority}
  { derivedFromActsAndProofs := ${p.moralCertitudeAttained},
    excludesPrudentDoubt := ${p.moralCertitudeAttained},
    respectsLegalProofPrescripts := ${p.moralCertitudeAttained} }
-- ⇒ ${breviorLeanOut}`
      : `#eval isExecutableUnderMitisIudex {
  isFirstAffirmative := ${p.moralCertitudeAttained},
  nullitySeverity := .${p.defenderOfBondCitedOrIntervened ? 'none' : 'remediable'},
  usefulDaysSincePublication := ${p.usefulDaysSincePublication},
  appealFiled := ${p.appealFiledInTime},
  hasSecondConformingSentence := false
}
-- ⇒ ${ordinaryLeanOut}`

  const leanSnippet = `import CanonLaw.Processes
open CanonLaw CanonLaw.Processes

${nullityEvalSnippet}

#eval evaluateCompetence .${p.tribunalTier} (${subjectExpr})
-- ⇒ ${forumLeanOut}

#eval evaluateAdministrativeRecourse {
  author := .${p.decreeAuthor},
  isExternalForumSingularAct := true,
  exemption := .none,
  remonstratioInWriting := true,
  remonstratioUsefulDays := ${p.remonstratioDays},
  recourseUsefulDays := ${p.recourseDays}
}
-- ⇒ ${recourseLeanOut}`

  return {
    mitisStatus,
    mitisLabel,
    mitisCanon,
    forumCompetent,
    forumLabel,
    forumCanon,
    recourseAdmissible,
    recourseLabel,
    recourseCanon,
    derivation,
    leanSnippet,
  }
}

// ============================================================================
// 6. BOOK IV: DISSOLUTION & RADICAL SANATION (CanonLaw/MarriageRemedies.lean)
// ============================================================================

export type DissolutionMechanismKey =
  | 'death'
  | 'nonConsummatedPapal'
  | 'paulinePrivilege'
  | 'polygamyPrivilege'
  | 'captivityOrPersecution'
  | 'petrinePrivilege'

export type SanationImpedimentKey =
  | 'none'
  | 'ecclesiasticalUnreserved'
  | 'ecclesiasticalReservedToApostolicSee'
  | 'divineOrNaturalPersisting'
  | 'divineOrNaturalCeased'

export type SanationConsentHistoryKey =
  | 'givenAtCelebrationAndPerseveres'
  | 'givenLaterAndPerseveres'
  | 'lackingOrRevoked'

export interface RemediesSimInput {
  // Valid marriage bond facts (cc. 1141–1150)
  party1Baptized: boolean
  party2Baptized: boolean
  bothUnbaptizedAtMarriage: boolean
  consummated: boolean
  consummatedAfterBothBaptized: boolean
  spouseDeceased: boolean
  // Proposed dissolution mechanism
  mechanism: DissolutionMechanismKey
  dissolutionAuthority: AuthorityLevel
  hasJustCause: boolean
  atLeastOnePartyRequests: boolean
  otherPartyWilling: boolean
  unbaptizedPartyDeparts: boolean
  baptizedGaveJustCauseAfterBaptism: boolean
  interpellationsDoneNegativelyOrDispensed: boolean
  newValidMarriageContracted: boolean
  receivedBaptismInCatholicChurch: boolean
  hardshipToRemainWithFirst: boolean
  newMarriageInCanonicalForm: boolean
  cohabitationImpossibleByCaptivityOrPersecution: boolean
  inFavorOfFaith: boolean
  // Radical sanation (sanatio in radice, cc. 1161–1165)
  sanationAuthority: AuthorityLevel
  sanationImpediment: SanationImpedimentKey
  consentHistory: SanationConsentHistoryKey
  probablePerseveranceInConjugalLife: boolean
  isMixedMarriage: boolean
  canon1125ConditionsFulfilled: boolean
  renewalOfConsentGiven: boolean
}

export interface RemediesSimResult {
  isRatified: boolean
  isRatumEtConsummatum: boolean
  canDissolve: boolean
  dissolutionLabel: string
  dissolutionCanon: string
  sanationOutcome: ActOutcome
  sanationRetroactivity: 'retroactiveToCelebration' | 'retroactiveToConsentGiven' | null
  sanationLabel: string
  sanationCanon: string
  derivation: DerivationStep[]
  leanSnippet: string
}

export function evaluateRemediesSim(r: RemediesSimInput): RemediesSimResult {
  const derivation: DerivationStep[] = []
  const isRatified = r.party1Baptized && r.party2Baptized
  const isRatumEtConsummatum = isRatified && r.consummatedAfterBothBaptized
  const isNonConsummated = !r.consummated

  // Step 1: Bond classification (c. 1061 §1 & c. 1141)
  derivation.push({
    status: isRatumEtConsummatum ? 'NOTE' : 'PASS',
    canon: 'cc. 1061 §1, 1141',
    rule: `isRatified = ${isRatified}, isRatumEtConsummatum = ${isRatumEtConsummatum}`,
    detail: isRatumEtConsummatum
      ? 'Marriage is ratum et consummatum: absolutely indissoluble by any human power and by any cause other than death.'
      : isRatified
        ? 'Marriage is ratified (sacramental) but NOT consummated after both were baptized.'
        : 'Non-sacramental (natural) valid marriage: at least one spouse is unbaptized.',
    theorem: isRatumEtConsummatum
      ? 'ratum_et_consummatum_indissoluble_by_any_human_power'
      : 'ratum_et_consummatum_dissolved_only_by_death',
    module: 'MarriageRemedies',
  })

  // Step 2: Dissolution evaluation (canDissolveBond)
  let canDissolve = false
  let dissolutionLabel = ''
  let dissolutionCanon = 'cc. 1141–1150'
  let mechanismLeanExpr = ''

  if (r.mechanism === 'death') {
    canDissolve = r.spouseDeceased
    mechanismLeanExpr = '.death'
    dissolutionLabel = canDissolve ? 'Dissolved by natural death' : 'Not dissolved (both spouses living)'
    dissolutionCanon = 'c. 1141'
    derivation.push({
      status: canDissolve ? 'PASS' : 'FAIL',
      canon: 'c. 1141',
      rule: `canDissolveBond bond .death → ${canDissolve}`,
      detail: canDissolve
        ? 'Natural death of a spouse dissolves every marriage bond, including ratum et consummatum.'
        : 'Death mechanism requires a spouse to be deceased (spouseDeceased = true).',
      theorem: 'ratum_et_consummatum_dissolved_only_by_death',
      module: 'MarriageRemedies',
    })
  } else if (r.mechanism === 'nonConsummatedPapal') {
    canDissolve =
      !isRatumEtConsummatum &&
      isNonConsummated &&
      (r.party1Baptized || r.party2Baptized) &&
      r.dissolutionAuthority === 'apostolicSee' &&
      r.hasJustCause &&
      r.atLeastOnePartyRequests
    mechanismLeanExpr = `.nonConsummatedPapal .${r.dissolutionAuthority} ${r.hasJustCause} ${r.atLeastOnePartyRequests} ${r.otherPartyWilling}`
    dissolutionLabel = canDissolve
      ? 'Dissoluble by the Roman Pontiff'
      : isRatumEtConsummatum || !isNonConsummated
        ? 'Barred — marriage is consummated'
        : r.dissolutionAuthority !== 'apostolicSee'
          ? 'Barred — reserved to the Roman Pontiff'
          : 'Barred — statutory precondition unmet'
    dissolutionCanon = isRatumEtConsummatum ? 'cc. 1141–1142' : 'c. 1142'
    derivation.push({
      status: canDissolve ? 'PASS' : 'FAIL',
      canon: 'c. 1142',
      rule: `canDissolveBond bond (.nonConsummatedPapal ...) → ${canDissolve}`,
      detail: canDissolve
        ? `Roman Pontiff validly dissolves non-consummated marriage for just cause${r.otherPartyWilling ? '' : ', even though the other spouse is unwilling'}.`
        : isRatumEtConsummatum
          ? 'Ratum et consummatum marriage cannot be dissolved by any human power (c. 1141).'
          : !isNonConsummated
            ? 'Marriage is consummated: c. 1142 applies strictly to non-consummated marriages.'
            : r.dissolutionAuthority !== 'apostolicSee'
              ? 'Only the Roman Pontiff (Apostolic See) can dissolve a non-consummated marriage.'
              : !(r.party1Baptized || r.party2Baptized)
                ? 'c. 1142 applies between baptized persons or between a baptized and an unbaptized person.'
                : 'Requires just cause and the request of at least one party.',
      theorem: isRatumEtConsummatum
        ? 'ratum_et_consummatum_indissoluble_by_any_human_power'
        : r.dissolutionAuthority !== 'apostolicSee'
          ? 'non_consummated_dissolution_papal_only'
          : 'non_consummated_papal_dissolution_even_if_other_unwilling',
      module: 'MarriageRemedies',
    })
  } else if (r.mechanism === 'paulinePrivilege') {
    const exactlyOneBaptized = r.party1Baptized !== r.party2Baptized
    canDissolve =
      !isRatumEtConsummatum &&
      r.bothUnbaptizedAtMarriage &&
      exactlyOneBaptized &&
      r.unbaptizedPartyDeparts &&
      !r.baptizedGaveJustCauseAfterBaptism &&
      r.interpellationsDoneNegativelyOrDispensed &&
      r.newValidMarriageContracted
    mechanismLeanExpr = `.paulinePrivilege ${r.unbaptizedPartyDeparts} ${r.baptizedGaveJustCauseAfterBaptism} ${r.interpellationsDoneNegativelyOrDispensed} ${r.newValidMarriageContracted}`
    dissolutionLabel = canDissolve
      ? 'Dissolved ipso facto (Pauline privilege)'
      : !r.newValidMarriageContracted
        ? 'Not yet dissolved — awaits new marriage'
        : 'Barred — Pauline precondition unmet'
    dissolutionCanon = !r.newValidMarriageContracted ? 'c. 1143 §1' : 'cc. 1143–1144'
    derivation.push({
      status: canDissolve ? 'PASS' : 'FAIL',
      canon: 'cc. 1143–1144',
      rule: `canDissolveBond bond (.paulinePrivilege ...) → ${canDissolve}`,
      detail: canDissolve
        ? 'Pauline privilege dissolves the prior non-sacramental bond ipso facto upon contracting the new valid marriage.'
        : isRatumEtConsummatum
          ? 'Ratum et consummatum marriage cannot be dissolved by Pauline privilege (c. 1141).'
          : !r.bothUnbaptizedAtMarriage
            ? 'Both spouses must have been unbaptized when the prior marriage was contracted (c. 1143 §1).'
            : !exactlyOneBaptized
              ? 'Exactly one spouse must now be baptized while the other remains unbaptized (c. 1143 §1).'
              : !r.unbaptizedPartyDeparts || r.baptizedGaveJustCauseAfterBaptism
                ? 'Unbaptized party must depart without just cause given after baptism (c. 1143 §2).'
                : !r.interpellationsDoneNegativelyOrDispensed
                  ? 'Interpellations must be carried out negatively or dispensed by the Local Ordinary (c. 1144).'
                  : 'Prior bond is dissolved ONLY at the moment a new valid marriage is contracted (c. 1143 §1).',
      theorem: isRatumEtConsummatum
        ? 'ratum_et_consummatum_indissoluble_by_any_human_power'
        : canDissolve
          ? 'pauline_privilege_dissolves_when_conditions_met'
          : !r.newValidMarriageContracted
            ? 'pauline_privilege_requires_new_marriage'
            : 'pauline_privilege_strict_preconditions',
      module: 'MarriageRemedies',
    })
  } else if (r.mechanism === 'polygamyPrivilege') {
    canDissolve =
      !isRatumEtConsummatum &&
      r.bothUnbaptizedAtMarriage &&
      !isRatified &&
      r.receivedBaptismInCatholicChurch &&
      r.hardshipToRemainWithFirst &&
      r.newMarriageInCanonicalForm
    mechanismLeanExpr = `.polygamyPrivilege ${r.receivedBaptismInCatholicChurch} ${r.hardshipToRemainWithFirst} ${r.newMarriageInCanonicalForm}`
    dissolutionLabel = canDissolve
      ? 'Dissolved under polygamy privilege'
      : 'Barred — polygamy privilege conditions unmet'
    dissolutionCanon = 'c. 1148 §§1–2'
    derivation.push({
      status: canDissolve ? 'PASS' : 'FAIL',
      canon: 'c. 1148 §§1–2',
      rule: `canDissolveBond bond (.polygamyPrivilege ...) → ${canDissolve}`,
      detail: canDissolve
        ? 'Convert baptized in the Catholic Church facing hardship with first spouse may retain one chosen spouse in canonical form, dismissing the others.'
        : isRatumEtConsummatum
          ? 'Ratum et consummatum marriage cannot be dissolved (c. 1141).'
          : 'Requires both unbaptized at marriage, non-ratified bond, Catholic baptism, hardship to remain with first spouse, and canonical form (c. 1148 §§1–2).',
      theorem: isRatumEtConsummatum
        ? 'ratum_et_consummatum_indissoluble_by_any_human_power'
        : 'ratum_et_consummatum_dissolved_only_by_death',
      module: 'MarriageRemedies',
    })
  } else if (r.mechanism === 'captivityOrPersecution') {
    canDissolve =
      !isRatumEtConsummatum &&
      r.bothUnbaptizedAtMarriage &&
      r.receivedBaptismInCatholicChurch &&
      r.cohabitationImpossibleByCaptivityOrPersecution &&
      r.newValidMarriageContracted
    mechanismLeanExpr = `.captivityOrPersecution ${r.receivedBaptismInCatholicChurch} ${r.cohabitationImpossibleByCaptivityOrPersecution} ${r.newValidMarriageContracted}`
    dissolutionLabel = canDissolve
      ? 'Dissolved under captivity/persecution privilege'
      : isRatumEtConsummatum
        ? 'Barred — ratum et consummatum'
        : 'Barred — captivity/persecution conditions unmet'
    dissolutionCanon = isRatumEtConsummatum ? 'cc. 1141, 1149' : 'c. 1149'
    derivation.push({
      status: canDissolve ? 'PASS' : 'FAIL',
      canon: 'c. 1149',
      rule: `canDissolveBond bond (.captivityOrPersecution ...) → ${canDissolve}`,
      detail: canDissolve
        ? 'Captivity/persecution privilege dissolves prior bond even if the separated spouse was meanwhile baptized, because consummation did not occur after both baptisms.'
        : isRatumEtConsummatum
          ? 'Without prejudice to c. 1141: consummation after both spouses are baptized bars c. 1149.'
          : 'Requires both unbaptized at marriage, Catholic baptism, impossibility of cohabitation from captivity/persecution, and new valid marriage.',
      theorem: isRatumEtConsummatum
        ? 'ratum_et_consummatum_indissoluble_by_any_human_power'
        : 'captivity_privilege_works_if_not_consummated_after_baptism',
      module: 'MarriageRemedies',
    })
  } else {
    // petrinePrivilege
    canDissolve =
      !isRatumEtConsummatum &&
      !isRatified &&
      r.dissolutionAuthority === 'apostolicSee' &&
      r.inFavorOfFaith
    mechanismLeanExpr = `.petrinePrivilege .${r.dissolutionAuthority} ${r.inFavorOfFaith}`
    dissolutionLabel = canDissolve
      ? 'Dissoluble (Petrine privilege)'
      : isRatified
        ? 'Barred — sacramental bond (ratum)'
        : r.dissolutionAuthority !== 'apostolicSee'
          ? 'Barred — reserved to Roman Pontiff'
          : 'Barred — not in favor of the faith'
    dissolutionCanon = 'in favorem fidei'
    derivation.push({
      status: canDissolve ? 'PASS' : 'FAIL',
      canon: 'Petrine Privilege (in favorem fidei)',
      rule: `canDissolveBond bond (.petrinePrivilege ...) → ${canDissolve}`,
      detail: canDissolve
        ? 'Roman Pontiff validly dissolves a non-sacramental (non-ratified) marriage bond in favor of the faith.'
        : isRatified
          ? 'Petrine privilege applies strictly to non-sacramental marriages; a ratified marriage between two baptized persons is outside its scope.'
          : r.dissolutionAuthority !== 'apostolicSee'
            ? 'Petrine privilege is reserved exclusively to the Roman Pontiff (Apostolic See).'
            : 'Must be granted in favor of the faith (in favorem fidei).',
      theorem: isRatumEtConsummatum
        ? 'ratum_et_consummatum_indissoluble_by_any_human_power'
        : 'petrine_privilege_papal_only_and_non_sacramental',
      module: 'MarriageRemedies',
    })
  }

  // Step 3: Radical Sanation (sanatio in radice, cc. 1161–1165)
  const sanImpLean =
    r.sanationImpediment === 'none'
      ? '.none'
      : r.sanationImpediment === 'ecclesiasticalUnreserved'
        ? '.ecclesiasticalUnreserved'
        : r.sanationImpediment === 'ecclesiasticalReservedToApostolicSee'
          ? '.ecclesiasticalReservedToApostolicSee'
          : r.sanationImpediment === 'divineOrNaturalPersisting'
            ? '.divineOrNatural false'
            : '.divineOrNatural true'

  const hasSanComp =
    r.sanationImpediment === 'divineOrNaturalPersisting'
      ? false
      : r.sanationImpediment === 'divineOrNaturalCeased' ||
          r.sanationImpediment === 'ecclesiasticalReservedToApostolicSee'
        ? r.sanationAuthority === 'apostolicSee'
        : r.sanationAuthority === 'apostolicSee' || r.sanationAuthority === 'diocesanBishop'

  let sanationOutcome: ActOutcome = { validity: 'invalid', liceity: 'illicit' }
  let sanationRetroactivity: RemediesSimResult['sanationRetroactivity'] = null
  let sanationLabel = ''
  let sanationCanon = 'cc. 1161–1165'

  if (r.consentHistory === 'lackingOrRevoked') {
    sanationLabel = 'Invalid — no persevering natural consent'
    sanationCanon = 'cc. 1162 §1, 1163 §1'
    derivation.push({
      status: 'FAIL',
      canon: 'cc. 1162 §1, 1163 §1',
      rule: 'consentHistory = .lackingOrRevoked',
      detail: 'Radical sanation is impossible if natural consent was lacking ab initio (and never later given) or revoked by either party—even by the Apostolic See.',
      theorem: 'sanatio_in_radice_impossible_without_persevering_consent',
      module: 'MarriageRemedies',
    })
  } else if (r.sanationImpediment === 'divineOrNaturalPersisting') {
    sanationLabel = 'Invalid — divine-law impediment persists'
    sanationCanon = 'c. 1163 §2'
    derivation.push({
      status: 'FAIL',
      canon: 'c. 1163 §2',
      rule: 'impediment = .divineOrNatural false',
      detail: 'An impediment of natural or divine positive law can NEVER be sanated while it still persists—not even by the Apostolic See.',
      theorem: 'sanatio_in_radice_impossible_while_divine_impediment_persists',
      module: 'MarriageRemedies',
    })
  } else if (!hasSanComp) {
    const belowBishop = authorityRank(r.sanationAuthority) < authorityRank('diocesanBishop')
    sanationLabel = belowBishop
      ? 'Invalid — authority below Diocesan Bishop'
      : 'Invalid — reserved to the Apostolic See'
    sanationCanon = belowBishop ? 'c. 1165 §2' : 'c. 1165 §§1–2'
    derivation.push({
      status: 'FAIL',
      canon: 'c. 1165 §§1–2',
      rule: `hasSanationCompetence .${r.sanationAuthority} (${sanImpLean}) = false`,
      detail: belowBishop
        ? 'Authorities below the Diocesan Bishop (including a Vicar General / mere Local Ordinary) lack ordinary competence to grant radical sanation.'
        : r.sanationImpediment === 'divineOrNaturalCeased'
          ? 'A Diocesan Bishop cannot grant radical sanation for a natural/divine-law impediment even AFTER it has ceased (quod iam cessavit); reserved strictly to the Apostolic See.'
          : 'Impediments reserved to the Apostolic See under c. 1078 §2 cannot be sanated by a Diocesan Bishop.',
      theorem: belowBishop
        ? 'sanatio_in_radice_below_diocesanBishop_incompetent'
        : 'sanatio_in_radice_diocesanBishop_vs_apostolicSee_boundary',
      module: 'MarriageRemedies',
    })
  } else {
    const licit =
      r.probablePerseveranceInConjugalLife && (!r.isMixedMarriage || r.canon1125ConditionsFulfilled)
    sanationOutcome = { validity: 'valid', liceity: licit ? 'licit' : 'illicit' }
    sanationRetroactivity =
      r.consentHistory === 'givenAtCelebrationAndPerseveres'
        ? 'retroactiveToCelebration'
        : 'retroactiveToConsentGiven'
    sanationLabel = `${licit ? 'Valid and licit' : 'Valid yet illicit'} (${
      sanationRetroactivity === 'retroactiveToCelebration' ? 'retroactive to celebration' : 'from later consent'
    })`
    sanationCanon =
      sanationRetroactivity === 'retroactiveToCelebration' ? 'cc. 1161 §2, 1165' : 'cc. 1162 §2, 1165'
    derivation.push({
      status: licit ? 'PASS' : 'ILLICIT',
      canon:
        sanationRetroactivity === 'retroactiveToCelebration'
          ? 'cc. 1161 §§1–3, 1165'
          : 'cc. 1161 §1, 1162 §2, 1165',
      rule: `evaluateRadicalSanation → valid / ${licit ? 'licit' : 'illicit'} (${sanationRetroactivity})`,
      detail: licit
        ? `Radical sanation validly granted WITHOUT requiring consent renewal (renewalOfConsentGiven = ${r.renewalOfConsentGiven}), retroactive to ${sanationRetroactivity === 'retroactiveToCelebration' ? 'celebration (c. 1161 §2)' : 'the later moment consent was given (c. 1162 §2)'}.`
        : 'Validly sanated, yet illicit: missing probable perseverance in conjugal life (c. 1161 §3) or c. 1125 mixed-marriage conditions (c. 1165 §2).',
      theorem:
        r.sanationImpediment === 'divineOrNaturalCeased' ||
        r.sanationImpediment === 'ecclesiasticalReservedToApostolicSee'
          ? 'sanatio_in_radice_diocesanBishop_vs_apostolicSee_boundary'
          : 'sanatio_in_radice_diocesanBishop_retroactivity',
      module: 'MarriageRemedies',
    })
    if (!r.renewalOfConsentGiven) {
      derivation.push({
        status: 'NOTE',
        canon: 'c. 1161 §1',
        rule: 'renewalOfConsentGiven = false',
        detail: 'Unlike simple convalidation (cc. 1156–1160), sanatio in radice operates without any renewal of consent.',
        theorem: 'sanatio_in_radice_independent_of_consent_renewal',
        module: 'MarriageRemedies',
      })
    }
  }

  const sanOutcomeLean =
    sanationOutcome.validity === 'invalid'
      ? 'ActOutcome.invalidIllicit'
      : sanationOutcome.liceity === 'licit'
        ? 'ActOutcome.validLicit'
        : 'ActOutcome.validIllicit'
  const sanRetroLean = sanationRetroactivity ? `some .${sanationRetroactivity}` : 'none'

  const leanSnippet = `import CanonLaw.MarriageRemedies
open CanonLaw CanonLaw.MarriageRemedies

def spouse1 : Person :=
  { id := 1, sex := .male, age := 30, baptism := .${r.party1Baptized ? 'baptizedCatholic' : 'unbaptized'},
    hasUseOfReason := true, clericalState := .lay, hasPerpetualPontificalVow := false,
    inDangerOfDeath := false, underExcommunication := false, suspended := false }

def spouse2 : Person :=
  { id := 2, sex := .female, age := 28, baptism := .${r.party2Baptized ? 'baptizedCatholic' : 'unbaptized'},
    hasUseOfReason := true, clericalState := .lay, hasPerpetualPontificalVow := false,
    inDangerOfDeath := false, underExcommunication := false, suspended := false }

def bond : ValidMarriageBond :=
  { party1 := spouse1, party2 := spouse2,
    consummatedAfterBothBaptized := ${r.consummatedAfterBothBaptized},
    consummated := ${r.consummated},
    bothUnbaptizedAtMarriage := ${r.bothUnbaptizedAtMarriage},
    spouseDeceased := ${r.spouseDeceased} }

#eval canDissolveBond bond (${mechanismLeanExpr})
-- ⇒ ${canDissolve}

#eval evaluateRadicalSanation {
  authority := .${r.sanationAuthority},
  impediment := ${sanImpLean},
  consentHistory := .${r.consentHistory},
  probablePerseveranceInConjugalLife := ${r.probablePerseveranceInConjugalLife},
  isMixedMarriage := ${r.isMixedMarriage},
  canon1125ConditionsFulfilled := ${r.canon1125ConditionsFulfilled},
  renewalOfConsentGiven := ${r.renewalOfConsentGiven}
}
-- ⇒ { outcome := ${sanOutcomeLean}, retroactivity := ${sanRetroLean} }`

  return {
    isRatified,
    isRatumEtConsummatum,
    canDissolve,
    dissolutionLabel,
    dissolutionCanon,
    sanationOutcome,
    sanationRetroactivity,
    sanationLabel,
    sanationCanon,
    derivation,
    leanSnippet,
  }
}

// ============================================================================
// 7. BOOK I: DELEGATION, ECCLESIA SUPPLET & VOTING (GovernanceAndElections.lean)
// ============================================================================

export type DelegationScopeKey = 'singleAct' | 'allCases'
export type SupplyGroundKey =
  | 'none'
  | 'commonErrorOfFact'
  | 'commonErrorOfLaw'
  | 'positiveProbableDoubtOfLaw'
  | 'positiveProbableDoubtOfFact'
export type SuppliedTargetKey =
  | 'executiveExternal'
  | 'executiveInternal'
  | 'legislativePower'
  | 'judicialPower'
  | 'confirmationFaculty'
  | 'penanceFaculty'
  | 'marriageAssistanceFaculty'

export interface GovernanceSimInput {
  // Subdelegation (c. 137 §§2–4)
  originalDelegator: AuthorityLevel
  receivedScope: DelegationScopeKey
  requestedSubdelegationScope: DelegationScopeKey
  alreadySubdelegated: boolean
  chosenForPersonalQualifications: boolean
  subdelegationForbidden: boolean
  expresslyPermittedByDelegator: boolean
  // Ecclesia supplet (c. 144 §§1–2)
  supplyGround: SupplyGroundKey
  suppliedTarget: SuppliedTargetKey
  // Collegial Election (c. 119 n. 1°) vs. Postulation (cc. 180–183)
  votingMode: 'election' | 'postulation'
  ballotNumber: number
  summoned: number
  present: number
  topVotes: number
  runnerUpVotes: number
  topCandidateSeniorByAge: boolean
  // Postulation fields
  totalValidVotes: number
  votesForCandidate: number
  impedimentDispensable: boolean
  impedimentCustomarilyDispensed: boolean
  expressesPostulationIntent: boolean
  sentWithinEightUsefulDays: boolean
  admittedByCompetentAuthority: boolean
}

export interface GovernanceSimResult {
  canSubdelegate: boolean
  subdelegationLabel: string
  subdelegationCanon: string
  churchSupplies: boolean
  supplyLabel: string
  supplyCanon: string
  votingOutcomeCode: string
  votingLabel: string
  votingCanon: string
  votingPositive: boolean
  votingWarn: boolean
  derivation: DerivationStep[]
  leanSnippet: string
}

export function evaluateGovernanceSim(g: GovernanceSimInput): GovernanceSimResult {
  const derivation: DerivationStep[] = []

  // 1. Subdelegation (c. 137 §§2–4)
  let canSub = false
  let subLabel = ''
  let subCanon = 'c. 137 §§2–4'
  let subDetail = ''
  let subTheorem = 'apostolic_see_delegation_freely_subdelegable'

  if (g.subdelegationForbidden) {
    canSub = false
    subLabel = 'Barred — forbidden by delegator'
    subCanon = 'c. 137 §2'
    subDetail = 'Subdelegation was expressly forbidden by the delegator.'
    subTheorem =
      g.originalDelegator === 'apostolicSee'
        ? 'apostolic_see_personal_or_forbidden_not_subdelegable'
        : 'lower_ordinary_singleAct_cannot_subdelegate_without_express_grant'
  } else if (g.alreadySubdelegated) {
    canSub = g.expresslyPermittedByDelegator
    subCanon = 'c. 137 §4'
    subLabel = canSub ? 'Valid (express grant of delegator)' : 'Barred — already subdelegated'
    subDetail = canSub
      ? 'Re-subdelegation permitted only because expressly granted by the original delegator.'
      : 'Subdelegated power cannot be subdelegated again (subdelegata potestas non potest subdelegari) absent express grant.'
    subTheorem = 'subdelegated_power_cannot_be_resubdelegated_without_express_grant'
  } else if (g.originalDelegator === 'apostolicSee') {
    canSub = !g.chosenForPersonalQualifications
    subCanon = 'c. 137 §2'
    subLabel = canSub ? 'Valid (Apostolic See delegation)' : 'Barred — personal qualifications (industria personae)'
    subDetail = canSub
      ? 'Power delegated by the Apostolic See may be subdelegated for a single act or all cases unless personal qualifications (industria personae) or prohibition apply.'
      : 'Even Apostolic See delegation cannot be subdelegated when the delegate was chosen for personal qualifications (industria personae).'
    subTheorem = canSub
      ? 'apostolic_see_delegation_freely_subdelegable'
      : 'apostolic_see_personal_or_forbidden_not_subdelegable'
  } else if (g.receivedScope === 'allCases' && g.requestedSubdelegationScope === 'singleAct') {
    canSub = true
    subCanon = 'c. 137 §3'
    subLabel = 'Valid (single act from all-cases delegation)'
    subDetail = 'Power delegated by a lower ordinary for all cases may be subdelegated for individual acts.'
    subTheorem = 'lower_ordinary_allCases_subdelegable_only_for_singleAct'
  } else if (g.receivedScope === 'allCases' && g.requestedSubdelegationScope === 'allCases') {
    canSub = g.expresslyPermittedByDelegator
    subCanon = 'c. 137 §3'
    subLabel = canSub ? 'Valid (express grant for all cases)' : 'Barred — cannot subdelegate for all cases'
    subDetail = canSub
      ? 'Lower-ordinary all-cases delegation subdelegated for all cases with express permission.'
      : 'Power delegated by a lower ordinary for all cases may NOT be subdelegated for all cases without express permission.'
    subTheorem = 'lower_ordinary_allCases_subdelegable_only_for_singleAct'
  } else {
    canSub = g.expresslyPermittedByDelegator
    subCanon = 'c. 137 §3'
    subLabel = canSub ? 'Valid (express grant of delegator)' : 'Barred — single act not subdelegable'
    subDetail = canSub
      ? 'Single-act delegation from lower ordinary subdelegated with express permission of delegator.'
      : 'Power delegated by a lower authority for a single act CANNOT be subdelegated without express permission.'
    subTheorem = 'lower_ordinary_singleAct_cannot_subdelegate_without_express_grant'
  }

  derivation.push({
    status: canSub ? 'PASS' : 'FAIL',
    canon: subCanon,
    rule: `canSubdelegate req → ${canSub}`,
    detail: subDetail,
    theorem: subTheorem,
    module: 'GovernanceAndElections',
  })

  // 2. Ecclesia Supplet (c. 144 §§1–2)
  const targetLean =
    g.suppliedTarget === 'executiveExternal'
      ? '.executiveGovernance true'
      : g.suppliedTarget === 'executiveInternal'
        ? '.executiveGovernance false'
        : `.${g.suppliedTarget}`

  const hasGround = g.supplyGround !== 'none'
  const isSuppliableTarget =
    g.suppliedTarget !== 'legislativePower' && g.suppliedTarget !== 'judicialPower'
  const churchSupplies = hasGround && isSuppliableTarget

  let supplyLabel = ''
  let supplyCanon = 'c. 144 §§1–2'
  let supplyDetail = ''
  let supplyTheorem = 'ecclesia_supplet_executive_both_fora'

  if (!hasGround) {
    supplyLabel = 'Not supplied — no canonical ground'
    supplyCanon = 'c. 144 §1'
    supplyDetail = 'Absent common error (fact/law) and positive & probable doubt (law/fact), the Church does not supply power.'
    supplyTheorem = 'ecclesia_supplet_requires_ground'
  } else if (!isSuppliableTarget) {
    supplyLabel = `Not supplied — ${g.suppliedTarget === 'legislativePower' ? 'legislative' : 'judicial'} power excluded`
    supplyCanon = 'c. 144 §1'
    supplyDetail = 'Ecclesia supplet applies strictly to executive power of governance and c. 144 §2 faculties; it NEVER supplies legislative or judicial power.'
    supplyTheorem = 'ecclesia_supplet_does_not_supply_legislative_or_judicial'
  } else if (g.suppliedTarget === 'executiveExternal' || g.suppliedTarget === 'executiveInternal') {
    supplyLabel = `Supplied (${g.suppliedTarget === 'executiveExternal' ? 'external' : 'internal'} forum)`
    supplyCanon = 'c. 144 §1'
    supplyDetail = 'Church supplies executive power of governance in both external and internal fora under common error or positive and probable doubt.'
    supplyTheorem = 'ecclesia_supplet_executive_both_fora'
  } else {
    supplyLabel = 'Supplied (sacramental faculty)'
    supplyCanon = 'c. 144 §2'
    supplyDetail = 'Church supplies Confirmation, Penance confession, and delegated Marriage assistance faculties under c. 144 §2.'
    supplyTheorem = 'ecclesia_supplet_sacramental_faculties'
  }

  derivation.push({
    status: churchSupplies ? 'PASS' : 'FAIL',
    canon: supplyCanon,
    rule: `ecclesiaSupplet .${g.supplyGround} (${targetLean}) → ${churchSupplies}`,
    detail: supplyDetail,
    theorem: supplyTheorem,
    module: 'GovernanceAndElections',
  })

  // 3. Collegial Voting (c. 119 n. 1°) or Postulation (cc. 180–183)
  let votingOutcomeCode = ''
  let votingLabel = ''
  let votingCanon = 'c. 119 n. 1°'
  let votingPositive = false
  let votingWarn = false
  let votingLeanBlock = ''

  if (g.votingMode === 'election') {
    votingCanon = 'c. 119 n. 1°'
    const quorum = g.present <= g.summoned && 2 * g.present > g.summoned
    const absMaj = g.topVotes <= g.present && 2 * g.topVotes > g.present
    if (!quorum) {
      votingOutcomeCode = '.noQuorum'
      votingLabel = 'No quorum'
      derivation.push({
        status: 'FAIL',
        canon: 'c. 119 n. 1°',
        rule: `hasCollegialQuorum ${g.summoned} ${g.present} = false`,
        detail: `Quorum requires a strict majority of summoned electors present (${g.present} of ${g.summoned} does not satisfy 2 * present > summoned).`,
        theorem: 'collegial_election_requires_quorum',
        module: 'GovernanceAndElections',
      })
    } else if (g.ballotNumber < 3) {
      if (absMaj) {
        votingOutcomeCode = '.electedTop'
        votingLabel = `Elected (absolute majority, ballot ${g.ballotNumber})`
        votingPositive = true
        derivation.push({
          status: 'PASS',
          canon: 'c. 119 n. 1°',
          rule: `evaluateCollegialElection → .electedTop`,
          detail: `Quorum met (${g.present}/${g.summoned}) and leading candidate secured an absolute majority (${g.topVotes}/${g.present}) on scrutiny ${g.ballotNumber}.`,
          theorem: 'collegial_election_early_ballots_require_absolute_majority',
          module: 'GovernanceAndElections',
        })
      } else {
        votingOutcomeCode = '.inconclusiveNextBallot'
        votingLabel = `Inconclusive — proceed to next scrutiny (ballot ${g.ballotNumber})`
        votingWarn = true
        derivation.push({
          status: 'ILLICIT',
          canon: 'c. 119 n. 1°',
          rule: `evaluateCollegialElection → .inconclusiveNextBallot`,
          detail: `On ballots 1 and 2, a mere plurality (${g.topVotes}/${g.present} ≤ half) is inconclusive; proceed to the next scrutiny.`,
          theorem: 'collegial_election_early_ballots_require_absolute_majority',
          module: 'GovernanceAndElections',
        })
      }
    } else if (g.topVotes > g.runnerUpVotes) {
      votingOutcomeCode = '.electedTop'
      votingLabel = 'Elected Candidate A (3rd-ballot relative majority)'
      votingPositive = true
      derivation.push({
        status: 'PASS',
        canon: 'c. 119 n. 1°',
        rule: `evaluateCollegialElection → .electedTop`,
        detail: `On the 3rd scrutiny runoff, Candidate A wins by relative majority (${g.topVotes} vs. ${g.runnerUpVotes}), even if ≤ half of all present.`,
        theorem: 'collegial_election_third_ballot_relative_majority',
        module: 'GovernanceAndElections',
      })
    } else if (g.runnerUpVotes > g.topVotes) {
      votingOutcomeCode = '.electedRunnerUp'
      votingLabel = 'Elected Candidate B (3rd-ballot relative majority)'
      votingPositive = true
      derivation.push({
        status: 'PASS',
        canon: 'c. 119 n. 1°',
        rule: `evaluateCollegialElection → .electedRunnerUp`,
        detail: `On the 3rd scrutiny runoff, Candidate B wins by relative majority (${g.runnerUpVotes} vs. ${g.topVotes}).`,
        theorem: 'collegial_election_third_ballot_relative_majority',
        module: 'GovernanceAndElections',
      })
    } else {
      votingOutcomeCode = `.electedSeniorByAgeOnTie ${g.topCandidateSeniorByAge}`
      votingLabel = `Tie broken by seniority (${g.topCandidateSeniorByAge ? 'Candidate A' : 'Candidate B'})`
      votingPositive = true
      derivation.push({
        status: 'PASS',
        canon: 'c. 119 n. 1°',
        rule: `evaluateCollegialElection → .electedSeniorByAgeOnTie ${g.topCandidateSeniorByAge}`,
        detail: `Third-ballot tie (${g.topVotes}–${g.runnerUpVotes}) is automatically decided in favor of ${g.topCandidateSeniorByAge ? 'Candidate A' : 'Candidate B'} (senior by age).`,
        theorem: 'collegial_election_third_ballot_tie_senior_by_age',
        module: 'GovernanceAndElections',
      })
    }

    votingLeanBlock = `#eval evaluateCollegialElection {
  ballotNumber := ${g.ballotNumber},
  summoned := ${g.summoned},
  present := ${g.present},
  topVotes := ${g.topVotes},
  runnerUpVotes := ${g.runnerUpVotes},
  topCandidateSeniorByAge := ${g.topCandidateSeniorByAge}
}
-- ⇒ ${votingOutcomeCode}`
  } else {
    // Postulation (cc. 180–183)
    const meets23 =
      g.totalValidVotes > 0 &&
      g.votesForCandidate <= g.totalValidVotes &&
      3 * g.votesForCandidate >= 2 * g.totalValidVotes
    const hasAbsMaj = g.votesForCandidate <= g.totalValidVotes && 2 * g.votesForCandidate > g.totalValidVotes

    if (!g.impedimentDispensable || !g.impedimentCustomarilyDispensed) {
      votingOutcomeCode = '.invalidImpedimentNotPostulable'
      votingLabel = 'Invalid — impediment not postulable'
      votingCanon = 'c. 180 §1'
      derivation.push({
        status: 'FAIL',
        canon: 'c. 180 §1',
        rule: 'evaluatePostulation → .invalidImpedimentNotPostulable',
        detail: 'Postulation is impossible unless the canonical impediment is both dispensable and customarily dispensed.',
        theorem: 'postulation_requires_dispensable_impediment',
        module: 'GovernanceAndElections',
      })
    } else if (!g.expressesPostulationIntent) {
      votingOutcomeCode = '.invalidNoPostulationIntent'
      votingLabel = 'Invalid — no postulation intent'
      votingCanon = 'c. 181 §2'
      derivation.push({
        status: 'FAIL',
        canon: 'c. 181 §2',
        rule: 'evaluatePostulation → .invalidNoPostulationIntent',
        detail: 'Ballots must express the formula "I postulate" (postulo) or equivalent intent.',
        theorem: 'postulation_valid_when_all_requirements_met',
        module: 'GovernanceAndElections',
      })
    } else if (!meets23) {
      votingOutcomeCode = '.invalidInsufficientSupermajority'
      votingLabel = `Invalid — below 2/3 supermajority (${g.votesForCandidate}/${g.totalValidVotes})`
      votingCanon = 'c. 181 §1'
      derivation.push({
        status: 'FAIL',
        canon: 'c. 181 §1',
        rule: `meetsTwoThirdsSupermajority ${g.totalValidVotes} ${g.votesForCandidate} = false`,
        detail: `Postulation requires at least a 2/3 supermajority (${g.votesForCandidate}/${g.totalValidVotes} fails 3 * votes ≥ 2 * total${hasAbsMaj ? ', even though it is an absolute majority!' : ''}).`,
        theorem:
          g.totalValidVotes === 9 && g.votesForCandidate === 5
            ? 'postulation_two_thirds_boundary_nine_voters'
            : 'postulation_below_two_thirds_never_valid',
        module: 'GovernanceAndElections',
      })
    } else if (!g.sentWithinEightUsefulDays) {
      votingOutcomeCode = '.invalidLateSubmission'
      votingLabel = 'Invalid — late submission (> 8 useful days)'
      votingCanon = 'c. 182 §2'
      derivation.push({
        status: 'FAIL',
        canon: 'c. 182 §2',
        rule: 'evaluatePostulation → .invalidLateSubmission',
        detail: 'Postulation not transmitted to the competent authority within 8 useful days is invalid ipso iure.',
        theorem: 'postulation_late_submission_invalid',
        module: 'GovernanceAndElections',
      })
    } else if (!g.admittedByCompetentAuthority) {
      votingOutcomeCode = '.notAdmittedNoRightAcquired'
      votingLabel = 'Not admitted — no right acquired'
      votingCanon = 'c. 182 §3'
      votingWarn = true
      derivation.push({
        status: 'ILLICIT',
        canon: 'c. 182 §3',
        rule: 'evaluatePostulation → .notAdmittedNoRightAcquired',
        detail: 'Postulation itself confers no right on the candidate until admitted by the competent authority.',
        theorem: 'postulation_requires_authority_admission',
        module: 'GovernanceAndElections',
      })
    } else {
      votingOutcomeCode = '.validAndAdmitted'
      votingLabel = `Valid and admitted (${g.votesForCandidate}/${g.totalValidVotes} ≥ 2/3)`
      votingCanon = 'cc. 180–183'
      votingPositive = true
      derivation.push({
        status: 'PASS',
        canon: 'cc. 180–183',
        rule: 'evaluatePostulation → .validAndAdmitted',
        detail: `All postulation conditions satisfied (${g.votesForCandidate}/${g.totalValidVotes} ≥ 2/3, within 8 useful days, and admitted by competent authority).`,
        theorem:
          g.totalValidVotes === 9 && g.votesForCandidate === 6
            ? 'postulation_two_thirds_boundary_nine_voters'
            : 'postulation_valid_when_all_requirements_met',
        module: 'GovernanceAndElections',
      })
    }

    votingLeanBlock = `#eval evaluatePostulation {
  totalValidVotes := ${g.totalValidVotes},
  votesForCandidate := ${g.votesForCandidate},
  impedimentDispensable := ${g.impedimentDispensable},
  impedimentCustomarilyDispensed := ${g.impedimentCustomarilyDispensed},
  expressesPostulationIntent := ${g.expressesPostulationIntent},
  sentWithinEightUsefulDays := ${g.sentWithinEightUsefulDays},
  admittedByCompetentAuthority := ${g.admittedByCompetentAuthority}
}
-- ⇒ ${votingOutcomeCode}`
  }

  const leanSnippet = `import CanonLaw.GovernanceAndElections
open CanonLaw CanonLaw.GovernanceAndElections

#eval canSubdelegate {
  originalDelegator := .${g.originalDelegator},
  receivedScope := .${g.receivedScope},
  requestedSubdelegationScope := .${g.requestedSubdelegationScope},
  alreadySubdelegated := ${g.alreadySubdelegated},
  chosenForPersonalQualifications := ${g.chosenForPersonalQualifications},
  subdelegationForbidden := ${g.subdelegationForbidden},
  expresslyPermittedByDelegator := ${g.expresslyPermittedByDelegator}
}
-- ⇒ ${canSub}

#eval ecclesiaSupplet .${g.supplyGround} (${targetLean})
-- ⇒ ${churchSupplies}

${votingLeanBlock}`

  return {
    canSubdelegate: canSub,
    subdelegationLabel: subLabel,
    subdelegationCanon: subCanon,
    churchSupplies,
    supplyLabel,
    supplyCanon,
    votingOutcomeCode,
    votingLabel,
    votingCanon,
    votingPositive,
    votingWarn,
    derivation,
    leanSnippet,
  }
}
