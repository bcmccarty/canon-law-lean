import React, { useMemo, useState } from 'react'
import { LeanCodeBlock } from '../utils/leanHighlight'

interface RotaSignaturaBenchmarkViewProps {
  onJumpToTheorem: (theoremName: string, moduleName?: string) => void
  compactHeader?: boolean
}

type BenchmarkFilter =
  | 'all'
  | 'romanRota'
  | 'multiGround'
  | 'penalAndDDF'
  | 'easternCCEO'
  | 'apostolicSignatura'
  | 'tp'
  | 'tn'

type DomainGroup =
  | 'singleGroundRota'
  | 'apostolicSignatura'
  | 'multiGroundRota'
  | 'penalAndDDF'
  | 'easternCCEO'

type EvidenceToggleVal = 'proven' | 'openUnsettled' | 'refuted'

interface PublishedDecisionEntry {
  caseId: string
  domainGroup: DomainGroup
  domainBadge: string
  authority: string
  coram: string
  date: string
  protocolOrDiocese: string
  ground: string
  publishedSource: string
  regime: 'determinateStatutory' | 'openTexturePrudential' | 'multiGroundDisjunctive' | 'penalAdjudication' | 'easternCCEO' | 'administrativeLegality'
  pivotTrace: string
  actualHolding: string
  confusionClass: 'TP' | 'TN'
  ratioSummary: string
  leanModule: 'RotaSignaturaBenchmark' | 'JurisprudenceBenchmarkV2'
  primaryTheorem: string
  caseRecordDef: string
}

interface WhatIfGroundItem {
  leanKind: string
  shortLabel: string
  label: string
  isDeterminateStatutory: boolean
  publishedEvidence: EvidenceToggleVal
}

interface WhatIfScenarioDef {
  caseId: string
  caseDef: string
  coram: string
  shortName: string
  date: string
  publishedSummary: string
  grounds: WhatIfGroundItem[]
}

const WHAT_IF_SCENARIOS: WhatIfScenarioDef[] = [
  {
    caseId: 'MG-01',
    caseDef: 'caseMG01_DeAngelis2009',
    coram: 'Agostino De Angelis',
    shortName: 'De Angelis',
    date: '2009-06-25',
    publishedSummary: 'Split (dumtaxat): c. 1103 Constare + c. 1095 n. 2° Non constare → Marriage Null',
    grounds: [
      {
        leanKind: 'graveFear_c1103',
        shortLabel: 'c. 1103 Grave Fear',
        label: 'c. 1103 — Force and grave fear (vis et metus)',
        isDeterminateStatutory: false,
        publishedEvidence: 'proven',
      },
      {
        leanKind: 'lackOfDiscretion_c1095_2',
        shortLabel: 'c. 1095 n. 2° Discretion',
        label: 'c. 1095 n. 2° — Grave defect of discretion of judgment',
        isDeterminateStatutory: false,
        publishedEvidence: 'refuted',
      },
    ],
  },
  {
    caseId: 'MG-02',
    caseDef: 'caseMG02_Davino1993',
    coram: 'Eduardo Davino',
    shortName: 'Davino',
    date: '1993-06-25',
    publishedSummary: 'Split: Total simulation Non constare + bonum sacramenti Constare → Marriage Null',
    grounds: [
      {
        leanKind: 'totalSimulation_c1101_2',
        shortLabel: 'c. 1101 §2 Total Sim.',
        label: 'c. 1101 §2 — Total simulation of marriage',
        isDeterminateStatutory: false,
        publishedEvidence: 'refuted',
      },
      {
        leanKind: 'exclBonumSacramenti_c1101_2',
        shortLabel: 'c. 1101 §2 Indissolubility',
        label: 'c. 1101 §2 — Exclusion of indissolubility (bonum sacramenti)',
        isDeterminateStatutory: false,
        publishedEvidence: 'proven',
      },
    ],
  },
  {
    caseId: 'MG-03',
    caseDef: 'caseMG03_Caberletti2006',
    coram: 'Giordano Caberletti',
    shortName: 'Caberletti',
    date: '2006-02-09',
    publishedSummary: 'Double affirmative: c. 1095 n. 2° Constare + c. 1095 n. 3° Constare → Marriage Null',
    grounds: [
      {
        leanKind: 'lackOfDiscretion_c1095_2',
        shortLabel: 'c. 1095 n. 2° Discretion',
        label: 'c. 1095 n. 2° — Grave defect of discretion of judgment',
        isDeterminateStatutory: false,
        publishedEvidence: 'proven',
      },
      {
        leanKind: 'psychicIncapacity_c1095_3',
        shortLabel: 'c. 1095 n. 3° Incapacity',
        label: 'c. 1095 n. 3° — Psychic incapacity to assume obligations',
        isDeterminateStatutory: false,
        publishedEvidence: 'proven',
      },
    ],
  },
  {
    caseId: 'MG-04',
    caseDef: 'caseMG04_Defilippi2009',
    coram: 'Giovanni Battista Defilippi',
    shortName: 'Defilippi',
    date: '2009-02-26',
    publishedSummary: 'All-negative 3-ground ruling → Non constare de nullitate (Validity Stands)',
    grounds: [
      {
        leanKind: 'psychicIncapacity_c1095_3',
        shortLabel: 'c. 1095 n. 3° Incapacity',
        label: 'c. 1095 n. 3° — Psychic incapacity to assume obligations',
        isDeterminateStatutory: false,
        publishedEvidence: 'refuted',
      },
      {
        leanKind: 'exclBonumSacramenti_c1101_2',
        shortLabel: 'c. 1101 §2 Indissolubility',
        label: 'c. 1101 §2 — Exclusion of indissolubility (bonum sacramenti)',
        isDeterminateStatutory: false,
        publishedEvidence: 'refuted',
      },
      {
        leanKind: 'exclBonumConiugum_c1101_2',
        shortLabel: 'c. 1101 §2 Bonum Coniugum',
        label: 'c. 1101 §2 — Exclusion of good of spouses (bonum coniugum)',
        isDeterminateStatutory: false,
        publishedEvidence: 'refuted',
      },
    ],
  },
  {
    caseId: 'MG-05',
    caseDef: 'caseMG05_Erlebach2012',
    coram: 'Grzegorz Erlebach',
    shortName: 'Erlebach',
    date: '2012-10-04',
    publishedSummary: 'All-negative 2-ground ruling (c. 1098 + c. 1102 §1) → Non constare de nullitate',
    grounds: [
      {
        leanKind: 'dolusFraud_c1098',
        shortLabel: 'c. 1098 Dolus',
        label: 'c. 1098 — Deceitful fraud (dolus)',
        isDeterminateStatutory: false,
        publishedEvidence: 'refuted',
      },
      {
        leanKind: 'futureCondition_c1102_1',
        shortLabel: 'c. 1102 §1 Future Cond.',
        label: 'c. 1102 §1 — Future condition (condicio de futuro)',
        isDeterminateStatutory: true,
        publishedEvidence: 'refuted',
      },
    ],
  },
  {
    caseId: 'MG-06',
    caseDef: 'caseMG06_Stankiewicz2002',
    coram: 'Antoni Stankiewicz',
    shortName: 'Stankiewicz',
    date: '2002-04-25',
    publishedSummary: 'Negativa ad omnia capita (3 simulation grounds) → Non constare de nullitate',
    grounds: [
      {
        leanKind: 'exclBonumProlis_c1101_2',
        shortLabel: 'c. 1101 §2 Bonum Prolis',
        label: 'c. 1101 §2 — Exclusion of offspring (bonum prolis)',
        isDeterminateStatutory: false,
        publishedEvidence: 'refuted',
      },
      {
        leanKind: 'exclBonumFidei_c1101_2',
        shortLabel: 'c. 1101 §2 Bonum Fidei',
        label: 'c. 1101 §2 — Exclusion of fidelity (bonum fidei)',
        isDeterminateStatutory: false,
        publishedEvidence: 'refuted',
      },
      {
        leanKind: 'exclBonumSacramenti_c1101_2',
        shortLabel: 'c. 1101 §2 Indissolubility',
        label: 'c. 1101 §2 — Exclusion of indissolubility (bonum sacramenti)',
        isDeterminateStatutory: false,
        publishedEvidence: 'refuted',
      },
    ],
  },
]

function evaluateWhatIfScenario(
  scenario: WhatIfScenarioDef,
  states: EvidenceToggleVal[]
): {
  overallTriVal: 'knownFalse' | 'knownTrue' | 'openPrudential'
  overallHoldingLabel: string
  overallHoldingLean: string
  overallTone: 'fail' | 'pass' | 'warn'
  activePivots: WhatIfGroundItem[]
  matchesPublished: boolean
} {
  const anyProven = states.some((s) => s === 'proven')
  const allRefuted = states.every((s) => s === 'refuted')
  const overallTriVal = anyProven ? 'knownFalse' : allRefuted ? 'knownTrue' : 'openPrudential'
  const activePivots = anyProven
    ? []
    : scenario.grounds.filter((_, idx) => states[idx] === 'openUnsettled')

  const overallHoldingLabel =
    overallTriVal === 'knownFalse'
      ? 'Constare de nullitate (Marriage Null)'
      : overallTriVal === 'knownTrue'
        ? 'Non constare de nullitate (Validity Stands)'
        : 'Open Prudential (Evidentiary Adjudication Pending)'

  const overallHoldingLean =
    overallTriVal === 'knownFalse'
      ? 'some .constareDeNullitate'
      : overallTriVal === 'knownTrue'
        ? 'some .nonConstareDeNullitate'
        : 'none'

  const overallTone =
    overallTriVal === 'knownFalse'
      ? 'fail'
      : overallTriVal === 'knownTrue'
        ? 'pass'
        : 'warn'

  const matchesPublished = scenario.grounds.every((g, idx) => states[idx] === g.publishedEvidence)

  return {
    overallTriVal,
    overallHoldingLabel,
    overallHoldingLean,
    overallTone,
    activePivots,
    matchesPublished,
  }
}

const PUBLISHED_DECISIONS: PublishedDecisionEntry[] = [
  // ── 12 Single-Ground Roman Rota Decisions (RR-01..RR-12) ──
  {
    caseId: 'RR-01',
    domainGroup: 'singleGroundRota',
    domainBadge: 'ROMAN ROTA',
    authority: 'Apostolic Tribunal of the Roman Rota',
    coram: 'Aurelio Sabattani',
    date: '1965-02-09',
    protocolOrDiocese: 'Nullitatis matrimonii (defectus formae)',
    ground: 'CIC c. 1108 §1 (1917 c. 1094) — Defect of canonical form (incapacity of qualified witness)',
    publishedSource: 'Ius Canonicum 6/11 (1966), pp. 267–279; Decisiones ineditae (1955–1965)',
    regime: 'determinateStatutory',
    pivotTrace: '0 pivots (short-circuits K₃ to knownFalse)',
    actualHolding: 'Constare de nullitate',
    confusionClass: 'TP',
    ratioSummary:
      'Qualified witness lacking mental capacity to comprehend consent fails c. 1108 §1 presence ad validitatem.',
    leanModule: 'RotaSignaturaBenchmark',
    primaryTheorem: 'black_letter_rota_cases_short_circuit_core_k3',
    caseRecordDef: 'caseRR01_Sabattani1965',
  },
  {
    caseId: 'RR-02',
    domainGroup: 'singleGroundRota',
    domainBadge: 'ROMAN ROTA',
    authority: 'Apostolic Tribunal of the Roman Rota',
    coram: 'Bolesław Filipiak',
    date: '1966-01-26',
    protocolOrDiocese: 'Nullitatis matrimonii (ligamen)',
    ground: 'CIC c. 1085 §1 (1917 c. 1069) — Diriment impediment of prior bond (ligamen)',
    publishedSource: 'Sacrae Romanae Rotae Decisiones (SRRDec), Vol. 58 (1966), pp. 46–47, n. 2',
    regime: 'determinateStatutory',
    pivotTrace: '0 pivots (short-circuits K₃ to knownFalse)',
    actualHolding: 'Constare de nullitate',
    confusionClass: 'TP',
    ratioSummary:
      'Subsisting prior valid marriage bond invalidates any subsequent attempted marriage by divine law without dispensation.',
    leanModule: 'RotaSignaturaBenchmark',
    primaryTheorem: 'black_letter_rota_cases_short_circuit_core_k3',
    caseRecordDef: 'caseRR02_Filipiak1966',
  },
  {
    caseId: 'RR-03',
    domainGroup: 'singleGroundRota',
    domainBadge: 'ROMAN ROTA',
    authority: 'Apostolic Tribunal of the Roman Rota',
    coram: 'Giovanni Battista Defilippi',
    date: '2003-12-16',
    protocolOrDiocese: 'Bononiensis (Bologna)',
    ground: 'CIC c. 1084 §1 — Antecedent and perpetual impotence (impotentia coeundi)',
    publishedSource: 'Romanae Rotae Decisiones (RRDec), Vol. 95 (2003), pp. 783–805',
    regime: 'determinateStatutory',
    pivotTrace: '0 pivots (short-circuits K₃ to knownFalse)',
    actualHolding: 'Constare de nullitate',
    confusionClass: 'TP',
    ratioSummary:
      'Antecedent and perpetual impotence to perform the conjugal act invalidates marriage by its very nature under c. 1084 §1.',
    leanModule: 'RotaSignaturaBenchmark',
    primaryTheorem: 'black_letter_rota_cases_short_circuit_core_k3',
    caseRecordDef: 'caseRR03_Defilippi2003',
  },
  {
    caseId: 'RR-04',
    domainGroup: 'singleGroundRota',
    domainBadge: 'ROMAN ROTA',
    authority: 'Apostolic Tribunal of the Roman Rota',
    coram: 'Ioannes George Alwan',
    date: '2008-04-18',
    protocolOrDiocese: 'Nullitatis matrimonii (condicio de futuro)',
    ground: 'CIC c. 1102 §1 — Consent subject to a future condition (condicio de futuro)',
    publishedSource: 'Romanae Rotae Decisiones (RRDec), Vol. 100 (2008, pub. 2016), pp. 126–136',
    regime: 'determinateStatutory',
    pivotTrace: '0 pivots (determinate knownFalse)',
    actualHolding: 'Constare de nullitate',
    confusionClass: 'TP',
    ratioSummary:
      'A marriage subject to a genuine future condition cannot be contracted validly under c. 1102 §1.',
    leanModule: 'RotaSignaturaBenchmark',
    primaryTheorem: 'determinate_cases_decide_without_k3_unknown',
    caseRecordDef: 'caseRR04_Alwan2008',
  },
  {
    caseId: 'RR-05',
    domainGroup: 'singleGroundRota',
    domainBadge: 'ROMAN ROTA',
    authority: 'Apostolic Tribunal of the Roman Rota',
    coram: 'Grzegorz Erlebach',
    date: '2015-07-28',
    protocolOrDiocese: 'Nullitatis matrimonii (c. 1095 n. 1°)',
    ground: 'CIC c. 1095 n. 1° — Lack of sufficient use of reason',
    publishedSource: 'Ius Matrimoniale, Vol. 29, no. 1 (2018), pp. 83–108 (W. Góralski)',
    regime: 'openTexturePrudential',
    pivotTrace: 'openPrudential → [c. 1095 n. 1°] → 0 pivots',
    actualHolding: 'Non constare de nullitate',
    confusionClass: 'TN',
    ratioSummary:
      'Hospitalized groom’s grave physical illness did not extinguish sufficient use of reason at consent; validity upheld.',
    leanModule: 'RotaSignaturaBenchmark',
    primaryTheorem: 'open_texture_cases_expose_exact_rota_pivots',
    caseRecordDef: 'caseRR05_Erlebach2015',
  },
  {
    caseId: 'RR-06',
    domainGroup: 'singleGroundRota',
    domainBadge: 'ROMAN ROTA',
    authority: 'Apostolic Tribunal of the Roman Rota',
    coram: 'Grzegorz Erlebach',
    date: '2016-07-21',
    protocolOrDiocese: 'Nullitatis matrimonii (c. 1095 n. 2°)',
    ground: 'CIC c. 1095 n. 2° — Grave defect of discretion of judgment',
    publishedSource: 'Ius Matrimoniale, Vol. 28, no. 2 (2017), pp. 115–130 (W. Góralski)',
    regime: 'openTexturePrudential',
    pivotTrace: 'openPrudential → [c. 1095 n. 2°] → 0 pivots',
    actualHolding: 'Constare de nullitate',
    confusionClass: 'TP',
    ratioSummary:
      'Antecedent grave psychic anomaly substantially impaired critical-evaluative discretion regarding essential marital duties.',
    leanModule: 'RotaSignaturaBenchmark',
    primaryTheorem: 'core_five_open_rota_cases_verified_directly_in_open_texture',
    caseRecordDef: 'caseRR06_Erlebach2016',
  },
  {
    caseId: 'RR-07',
    domainGroup: 'singleGroundRota',
    domainBadge: 'ROMAN ROTA',
    authority: 'Apostolic Tribunal of the Roman Rota',
    coram: 'Grzegorz Erlebach',
    date: '2006-11-23',
    protocolOrDiocese: 'Nullitatis matrimonii (c. 1095 n. 3°, 3rd instance)',
    ground: 'CIC c. 1095 n. 3° — Psychic incapacity to assume essential obligations',
    publishedSource: 'Ius Matrimoniale, Vol. 16 (22) (2011), pp. 177–189',
    regime: 'openTexturePrudential',
    pivotTrace: 'openPrudential → [c. 1095 n. 3°] → 0 pivots',
    actualHolding: 'Constare de nullitate',
    confusionClass: 'TP',
    ratioSummary:
      'Confirmed antecedent grave psychic incapacity preventing assumption of essential marital obligations with moral certitude.',
    leanModule: 'RotaSignaturaBenchmark',
    primaryTheorem: 'core_five_open_rota_cases_verified_directly_in_open_texture',
    caseRecordDef: 'caseRR07_Erlebach2006',
  },
  {
    caseId: 'RR-08',
    domainGroup: 'singleGroundRota',
    domainBadge: 'ROMAN ROTA',
    authority: 'Apostolic Tribunal of the Roman Rota',
    coram: 'Antoni Stankiewicz',
    date: '2010-07-27',
    protocolOrDiocese: 'Nullitatis matrimonii (difficultas vs. incapacitas)',
    ground: 'CIC c. 1095 n. 3° — Mere difficulty vs. true canonical incapacity (JPII 1987/1988)',
    publishedSource: 'Romanae Rotae Decisiones (RRDec), Vol. 102 (2010), p. 331, n. 7',
    regime: 'openTexturePrudential',
    pivotTrace: 'openPrudential → [c. 1095 n. 3°] → 0 pivots',
    actualHolding: 'Non constare de nullitate',
    confusionClass: 'TN',
    ratioSummary:
      'Mere psychological difficulty does not meet the c. 1095 n. 3° true incapacity threshold; favor matrimonii (c. 1060) stands.',
    leanModule: 'RotaSignaturaBenchmark',
    primaryTheorem: 'rr08_stankiewicz_2010_mere_difficulty_reproduces_non_constare',
    caseRecordDef: 'caseRR08_Stankiewicz2010',
  },
  {
    caseId: 'RR-09',
    domainGroup: 'singleGroundRota',
    domainBadge: 'ROMAN ROTA',
    authority: 'Apostolic Tribunal of the Roman Rota',
    coram: 'Giordano Caberletti',
    date: '1998-10-30',
    protocolOrDiocese: 'Nullitatis matrimonii (error qualitatis)',
    ground: 'CIC c. 1097 §2 — Error concerning a quality of the person',
    publishedSource: 'Romanae Rotae Decisiones (RRDec), Vol. 90 (1998), pp. 703 ff.',
    regime: 'openTexturePrudential',
    pivotTrace: 'openPrudential → [c. 1097 §2] → 0 pivots',
    actualHolding: 'Non constare de nullitate',
    confusionClass: 'TN',
    ratioSummary:
      'Error regarding a personal quality fails to invalidate marriage under c. 1097 §2 unless directly and principally intended.',
    leanModule: 'RotaSignaturaBenchmark',
    primaryTheorem: 'rr09_caberletti_1998_error_quality_reproduces_non_constare',
    caseRecordDef: 'caseRR09_Caberletti1998',
  },
  {
    caseId: 'RR-10',
    domainGroup: 'singleGroundRota',
    domainBadge: 'ROMAN ROTA',
    authority: 'Apostolic Tribunal of the Roman Rota',
    coram: 'Grzegorz Erlebach',
    date: '2002-01-31',
    protocolOrDiocese: 'Spiren. (Speyer)',
    ground: 'CIC c. 1098 × c. 9 — Error induced by fraud (dolus) and non-retroactivity',
    publishedSource: 'Ius Ecclesiae, Vol. 19, no. 1 (2007), pp. 99–136 (comm. H. Franceschi)',
    regime: 'openTexturePrudential',
    pivotTrace: 'openPrudential → [c. 1098] → 0 pivots',
    actualHolding: 'Non constare de nullitate',
    confusionClass: 'TN',
    ratioSummary:
      'Canon 1098 dolus is non-retroactive (c. 9) for marriages celebrated prior to 27 November 1983; nullity not established.',
    leanModule: 'RotaSignaturaBenchmark',
    primaryTheorem: 'rr10_erlebach_2002_dolus_non_retroactivity_reproduces_non_constare',
    caseRecordDef: 'caseRR10_Erlebach2002',
  },
  {
    caseId: 'RR-11',
    domainGroup: 'singleGroundRota',
    domainBadge: 'ROMAN ROTA',
    authority: 'Apostolic Tribunal of the Roman Rota',
    coram: 'Antoni Stankiewicz',
    date: '1991-04-25',
    protocolOrDiocese: 'Nullitatis matrimonii (exclusio boni sacramenti)',
    ground: 'CIC c. 1101 §2 (with c. 1099) — Partial simulation excluding indissolubility',
    publishedSource: 'Romanae Rotae Decisiones (RRDec), Vol. 83 (1991), pp. 280–290',
    regime: 'openTexturePrudential',
    pivotTrace: 'openPrudential → [c. 1101 §2] → 0 pivots',
    actualHolding: 'Constare de nullitate',
    confusionClass: 'TP',
    ratioSummary:
      'Deeply rooted erroneous conviction passed into a positive act of will excluding bonum sacramenti, invalidating consent.',
    leanModule: 'RotaSignaturaBenchmark',
    primaryTheorem: 'core_five_open_rota_cases_verified_directly_in_open_texture',
    caseRecordDef: 'caseRR11_Stankiewicz1991',
  },
  {
    caseId: 'RR-12',
    domainGroup: 'singleGroundRota',
    domainBadge: 'ROMAN ROTA',
    authority: 'Apostolic Tribunal of the Roman Rota',
    coram: 'Grzegorz Erlebach',
    date: '2007-12-13',
    protocolOrDiocese: 'Nullitatis matrimonii (vis et metus, 3rd instance)',
    ground: 'CIC c. 1103 — Force and grave fear (vis et metus / timor reverentialis)',
    publishedSource: 'The Canonist, Vol. 6, no. 1 (2015), pp. 101–113; CLA 116 (2016/2)',
    regime: 'openTexturePrudential',
    pivotTrace: 'openPrudential → [c. 1103] → 0 pivots',
    actualHolding: 'Constare de nullitate',
    confusionClass: 'TP',
    ratioSummary:
      'Extrinsic grave reverential fear compelling marriage as sole escape invalidated consent under c. 1103.',
    leanModule: 'RotaSignaturaBenchmark',
    primaryTheorem: 'core_five_open_rota_cases_verified_directly_in_open_texture',
    caseRecordDef: 'caseRR12_Erlebach2007',
  },

  // ── 6 Multi-Ground Cumulative Roman Rota Decisions (MG-01..MG-06) ──
  {
    caseId: 'MG-01',
    domainGroup: 'multiGroundRota',
    domainBadge: 'MULTI-GROUND',
    authority: 'Apostolic Tribunal of the Roman Rota',
    coram: 'Agostino De Angelis',
    date: '2009-06-25',
    protocolOrDiocese: 'Panormitana (Palermo) (split: c. 1103 + c. 1095 n. 2°)',
    ground: 'CIC c. 1103 vis et metus (Constare) + CIC c. 1095 n. 2° discretion (Non constare)',
    publishedSource: 'RRDec Vol. 101 (2009), p. 106 (n. 26); Diritto e Religioni XI/1 (2016), pp. 629–638',
    regime: 'multiGroundDisjunctive',
    pivotTrace: '2 grounds → split [Proven, Refuted] → 0 pivots',
    actualHolding: 'Constare de nullitate (dumtaxat c. 1103)',
    confusionClass: 'TP',
    ratioSummary:
      'Split multi-ground ruling (dumtaxat): declared null solely on extrinsic grave fear (c. 1103), rejecting co-alleged lack of discretion (c. 1095 n. 2°).',
    leanModule: 'JurisprudenceBenchmarkV2',
    primaryTheorem: 'whatIf_multi_ground_split_disjunction_theorem',
    caseRecordDef: 'caseMG01_DeAngelis2009',
  },
  {
    caseId: 'MG-02',
    domainGroup: 'multiGroundRota',
    domainBadge: 'MULTI-GROUND',
    authority: 'Apostolic Tribunal of the Roman Rota',
    coram: 'Eduardo Davino',
    date: '1993-06-25',
    protocolOrDiocese: 'Nullitatis matrimonii (split: total sim. vs. bonum sacramenti)',
    ground: 'CIC c. 1101 §2 total simulation (Non constare) + bonum sacramenti (Constare)',
    publishedSource: 'Romanae Rotae Decisiones (RRDec), Vol. 85 (1993), pp. 486–494',
    regime: 'multiGroundDisjunctive',
    pivotTrace: '2 grounds → split [Refuted, Proven] → 0 pivots',
    actualHolding: 'Constare de nullitate (bonum sacramenti)',
    confusionClass: 'TP',
    ratioSummary:
      'Split multi-ground ruling: evidence fell short of total simulation yet established positive exclusion of indissolubility.',
    leanModule: 'JurisprudenceBenchmarkV2',
    primaryTheorem: 'whatIf_multi_ground_split_disjunction_theorem',
    caseRecordDef: 'caseMG02_Davino1993',
  },
  {
    caseId: 'MG-03',
    domainGroup: 'multiGroundRota',
    domainBadge: 'MULTI-GROUND',
    authority: 'Apostolic Tribunal of the Roman Rota',
    coram: 'Giordano Caberletti',
    date: '2006-02-09',
    protocolOrDiocese: 'Reg. Triveneti seu Vicentina (3rd instance)',
    ground: 'CIC c. 1095 n. 2° (Constare) + CIC c. 1095 n. 3° (Constare)',
    publishedSource: 'Ius Matrimoniale, Vol. 16 (22) (2011), pp. 191–210 (W. Góralski)',
    regime: 'multiGroundDisjunctive',
    pivotTrace: '2 grounds → [Proven, Proven] → 0 pivots',
    actualHolding: 'Constare de nullitate (both grounds)',
    confusionClass: 'TP',
    ratioSummary:
      'Double-affirmative third-instance ruling establishing both grave defect of discretion and psychic incapacity to assume obligations.',
    leanModule: 'JurisprudenceBenchmarkV2',
    primaryTheorem: 'whatIf_toggle_flips_verdict_and_clears_pivot',
    caseRecordDef: 'caseMG03_Caberletti2006',
  },
  {
    caseId: 'MG-04',
    domainGroup: 'multiGroundRota',
    domainBadge: 'MULTI-GROUND',
    authority: 'Apostolic Tribunal of the Roman Rota',
    coram: 'Giovanni Battista Defilippi',
    date: '2009-02-26',
    protocolOrDiocese: 'Nullitatis matrimonii (3 cumulative grounds)',
    ground: 'CIC c. 1095 n. 3° + c. 1101 §2 bonum sacramenti + bonum coniugum (all Non constare)',
    publishedSource: 'Ius Matrimoniale, Vol. 25, no. 3 (2014), pp. 45–55 (W. Góralski)',
    regime: 'multiGroundDisjunctive',
    pivotTrace: '3 grounds → [Refuted ×3] → 0 pivots',
    actualHolding: 'Non constare de nullitate',
    confusionClass: 'TN',
    ratioSummary:
      'All-negative three-ground sentence upholding validity where neither psychic incapacity nor simulation was proven.',
    leanModule: 'JurisprudenceBenchmarkV2',
    primaryTheorem: 'whatIf_all_refuted_yields_non_constare',
    caseRecordDef: 'caseMG04_Defilippi2009',
  },
  {
    caseId: 'MG-05',
    domainGroup: 'multiGroundRota',
    domainBadge: 'MULTI-GROUND',
    authority: 'Apostolic Tribunal of the Roman Rota',
    coram: 'Grzegorz Erlebach',
    date: '2012-10-04',
    protocolOrDiocese: 'Panormitana (Palermo), Prot. No. 129/2012',
    ground: 'CIC c. 1098 dolus (Non constare) + CIC c. 1102 §1 future condition (Non constare)',
    publishedSource: 'Ius Matrimoniale, Vol. 25, no. 3 (2014), pp. 91–105 (W. Góralski)',
    regime: 'multiGroundDisjunctive',
    pivotTrace: '2 grounds → [Refuted, Refuted] → 0 pivots',
    actualHolding: 'Non constare de nullitate',
    confusionClass: 'TN',
    ratioSummary:
      'All-negative two-ground ruling: neither malicious deceitful induction (c. 1098) nor a genuine future condition (c. 1102 §1) was proven.',
    leanModule: 'JurisprudenceBenchmarkV2',
    primaryTheorem: 'all_6_multi_ground_cases_match_per_ground_and_overall',
    caseRecordDef: 'caseMG05_Erlebach2012',
  },
  {
    caseId: 'MG-06',
    domainGroup: 'multiGroundRota',
    domainBadge: 'MULTI-GROUND',
    authority: 'Apostolic Tribunal of the Roman Rota',
    coram: 'Antoni Stankiewicz',
    date: '2002-04-25',
    protocolOrDiocese: 'Panormitana (Palermo)',
    ground: 'CIC c. 1101 §2 bonum prolis + bonum fidei + bonum sacramenti (negativa ad omnia capita)',
    publishedSource: 'Romanae Rotae Decisiones (RRDec), Vol. 94 (2002), pp. 277–291',
    regime: 'multiGroundDisjunctive',
    pivotTrace: '3 grounds → [Refuted ×3] → 0 pivots',
    actualHolding: 'Non constare de nullitate',
    confusionClass: 'TN',
    ratioSummary:
      'Negativa ad omnia capita: record failed to prove a positive act of will excluding offspring, fidelity, or indissolubility.',
    leanModule: 'JurisprudenceBenchmarkV2',
    primaryTheorem: 'whatIf_all_refuted_yields_non_constare',
    caseRecordDef: 'caseMG06_Stankiewicz2002',
  },

  // ── 6 Penal / CDF-DDF / Administrative-Penal Decisions (PD-01..PD-06) ──
  {
    caseId: 'PD-01',
    domainGroup: 'penalAndDDF',
    domainBadge: 'PENAL / DDF',
    authority: 'Congregation for Bishops',
    coram: 'Bernardin Gantin',
    date: '1988-07-01',
    protocolOrDiocese: 'Decretum Dominus Marcellus Lefebvre',
    ground: 'CIC 1983 c. 1382 (2021 c. 1387) & c. 1364 §1 — Episcopal consecration without pontifical mandate',
    publishedSource: 'L’Osservatore Romano (3 Jul 1988), p. 1; EV 11, pp. 390–393 (conf. Ecclesia Dei, AAS 80, pp. 1495–1498)',
    regime: 'penalAdjudication',
    pivotTrace: '0 pivots (latae sententiae reserved)',
    actualHolding: 'Penal liability confirmed',
    confusionClass: 'TP',
    ratioSummary:
      'Declared latae sententiae excommunication reserved to the Apostolic See incurred ipso facto by episcopal consecration without mandate.',
    leanModule: 'JurisprudenceBenchmarkV2',
    primaryTheorem: 'pd01_pd02_pd03_penal_and_ddf_rulings_verified',
    caseRecordDef: 'casePD01_Lefebvre1988',
  },
  {
    caseId: 'PD-02',
    domainGroup: 'penalAndDDF',
    domainBadge: 'PENAL / DDF',
    authority: 'Congregation for the Doctrine of the Faith',
    coram: 'Joseph Ratzinger',
    date: '2002-12-21',
    protocolOrDiocese: 'Recursus quarundam excommunicatarum mulierum reicitur',
    ground: 'CIC cc. 1024, 1347, 1331 §1 (SST Art. 5 / 2021 c. 1379 §3) — Attempted ordination of women',
    publishedSource: 'Acta Apostolicae Sedis (AAS), Vol. 95 (2003), pp. 271–273',
    regime: 'penalAdjudication',
    pivotTrace: '0 pivots (Apostolic See / DDF reserved)',
    actualHolding: 'Penal liability confirmed',
    confusionClass: 'TP',
    ratioSummary:
      'Rejected administrative recourse and confirmed excommunication reserved to the Apostolic See / DDF for attempted priestly ordination of women.',
    leanModule: 'JurisprudenceBenchmarkV2',
    primaryTheorem: 'pd01_pd02_pd03_penal_and_ddf_rulings_verified',
    caseRecordDef: 'casePD02_CDF2002',
  },
  {
    caseId: 'PD-03',
    domainGroup: 'penalAndDDF',
    domainBadge: 'PENAL / DDF',
    authority: 'Supreme Tribunal of the Apostolic Signatura',
    coram: 'Antoni Stankiewicz',
    date: '2019-01-26',
    protocolOrDiocese: 'Prot. N. 52041/16 CA (Exercitii ministerii sacerdotalis)',
    ground: 'CIC c. 1348 & c. 1342 §2 — Punitive administrative restrictions barred without verified delict',
    publishedSource: 'Ius Canonicum 63/125 (2023), pp. 381–400; Ministerium Iustitiae III, pp. 385–412',
    regime: 'penalAdjudication',
    pivotTrace: '0 pivots (c. 1342 §2 perpetual bar)',
    actualHolding: 'Violatio legis (in decernendo)',
    confusionClass: 'TP',
    ratioSummary:
      'Expiatory-like perpetual ministerial restrictions cannot be imposed by administrative decree absent verified penal guilt.',
    leanModule: 'JurisprudenceBenchmarkV2',
    primaryTheorem: 'pd01_pd02_pd03_penal_and_ddf_rulings_verified',
    caseRecordDef: 'casePD03_Stankiewicz2019',
  },
  {
    caseId: 'PD-04',
    domainGroup: 'penalAndDDF',
    domainBadge: 'PENAL / DDF',
    authority: 'Supreme Tribunal of the Apostolic Signatura',
    coram: 'Aurelio Sabattani',
    date: '1986-04-26',
    protocolOrDiocese: 'Prot. N. 17083/85 CA (Dimissionis)',
    ground: 'CIC cc. 695–699, 1720 — Administrative/penal dismissal observing canonical warnings and defense',
    publishedSource: 'Monitor Ecclesiasticus 111 (1986), pp. 381–387; Ministerium Iustitiae, pp. 140–157',
    regime: 'penalAdjudication',
    pivotTrace: '0 pivots (c. 1720 defense observed)',
    actualHolding: 'Non constare de violatione legis',
    confusionClass: 'TN',
    ratioSummary:
      'Canonical warnings, contestation of cause, and right of defense were duly observed before confirming dismissal.',
    leanModule: 'JurisprudenceBenchmarkV2',
    primaryTheorem: 'all_18_v2_cases_match_tribunal_holding',
    caseRecordDef: 'casePD04_Sabattani1986',
  },
  {
    caseId: 'PD-05',
    domainGroup: 'penalAndDDF',
    domainBadge: 'PENAL / DDF',
    authority: 'Supreme Tribunal of the Apostolic Signatura',
    coram: 'Raymond L. Burke',
    date: '2006-12-02',
    protocolOrDiocese: 'Prot. N. 37163/05 CA (Dimissionis)',
    ground: 'CIC cc. 695–700 — Extrajudicial religious dismissal; Congressus non-admission ob fundamenti carentiam',
    publishedSource: 'The Jurist 73/1 (2013), pp. 222–227; Ministerium Iustitiae II, pp. 451–459',
    regime: 'penalAdjudication',
    pivotTrace: '0 pivots (Congressus threshold review)',
    actualHolding: 'Recourse rejected in limine',
    confusionClass: 'TN',
    ratioSummary:
      'Recursus non admittitur ob fundamenti carentiam: extrajudicial dismissal under cc. 695–700 satisfied statutory defense safeguards.',
    leanModule: 'JurisprudenceBenchmarkV2',
    primaryTheorem: 'pd01_pd02_pd03_penal_and_ddf_rulings_verified',
    caseRecordDef: 'casePD05_Burke2006',
  },
  {
    caseId: 'PD-06',
    domainGroup: 'penalAndDDF',
    domainBadge: 'PENAL / DDF',
    authority: 'Supreme Tribunal of the Apostolic Signatura',
    coram: 'Secretary of the Apostolic Signatura',
    date: '2013-07-11',
    protocolOrDiocese: 'Prot. N. 47709/A/13 CA (Suspensionis)',
    ground: 'CIC c. 1333, c. 57, c. 1737 §2 — Censure of suspension; peremptory recourse deadline elapsed',
    publishedSource: 'The Jurist 76 (2016), pp. 268–270; Ministerium Iustitiae II, pp. 705–708',
    regime: 'penalAdjudication',
    pivotTrace: '0 pivots (peremptory recourse bar)',
    actualHolding: 'Recourse rejected in limine',
    confusionClass: 'TN',
    ratioSummary:
      'Recursus in limine reicitur ob terminos elapsos: expired peremptory deadline after c. 57 silence barred review of suspension.',
    leanModule: 'JurisprudenceBenchmarkV2',
    primaryTheorem: 'all_18_v2_cases_match_tribunal_holding',
    caseRecordDef: 'casePD06_Secretary2013',
  },

  // ── 6 Eastern CCEO Decisions (EC-01..EC-06) ──
  {
    caseId: 'EC-01',
    domainGroup: 'easternCCEO',
    domainBadge: 'EASTERN CCEO',
    authority: 'Congregation for the Oriental Churches / Apostolic See',
    coram: 'Achille Silvestrini / Pope Francis',
    date: '1996-01-06',
    protocolOrDiocese: 'Prot. N. 433/73 (§§81–82); De concordia (2016-05-31)',
    ground: 'CCEO c. 828 §§1–2 (post-2016 CIC c. 1108 §3) — Sacred-rite priest blessing required ad validitatem',
    publishedSource: 'Instruction for Applying Liturgical Prescriptions of CCEO (1996), §§81–82; AAS 108 (2016), p. 605',
    regime: 'easternCCEO',
    pivotTrace: '0 pivots (Eastern form validity rule)',
    actualHolding: 'Constare de nullitate',
    confusionClass: 'TP',
    ratioSummary:
      'Deacons lack faculty to impart the sacred nuptial blessing required ad validitatem under CCEO c. 828; deacon-assisted Eastern marriage is invalid.',
    leanModule: 'JurisprudenceBenchmarkV2',
    primaryTheorem: 'ec01_deacon_blessing_cceo_invalid_vs_cic_valid',
    caseRecordDef: 'caseEC01_CCEO828Deacon',
  },
  {
    caseId: 'EC-02',
    domainGroup: 'easternCCEO',
    domainBadge: 'EASTERN CCEO',
    authority: 'Supreme Tribunal of the Apostolic Signatura',
    coram: 'Antoni Stankiewicz',
    date: '2017-02-23',
    protocolOrDiocese: 'Prot. N. 49637/14 CA (c. Congr. pro Ecclesiis Orientalibus)',
    ground: 'CCEO cc. 190, 199 §1, 932 §2, 1008 §2, 1034–1041 — Eastern patrimonial agreements and alienation consents',
    publishedSource: 'Attività della Segnatura Apostolica 2017 (iuscangreg.it Signatura index)',
    regime: 'easternCCEO',
    pivotTrace: '0 pivots (CCEO c. 1036 synodal consent)',
    actualHolding: 'Violatio legis (in decernendo)',
    confusionClass: 'TP',
    ratioSummary:
      'Contested Eastern patrimonial convention violated CCEO cc. 1035–1038 alienation consent and synodal requirements.',
    leanModule: 'JurisprudenceBenchmarkV2',
    primaryTheorem: 'all_18_v2_cases_match_tribunal_holding',
    caseRecordDef: 'caseEC02_Stankiewicz2017',
  },
  {
    caseId: 'EC-03',
    domainGroup: 'easternCCEO',
    domainBadge: 'EASTERN CCEO',
    authority: 'Pontifical Council for Legislative Texts (Papal Approval)',
    coram: 'Julián Herranz / Bruno Bertagna',
    date: '1999-07-03',
    protocolOrDiocese: 'Responsio ad propositum dubium (4 Jun / 3 Jul 1999)',
    ground: 'CCEO c. 1442 × c. 1408 (parallel CIC c. 1367 / 2021 c. 1382 §1) — Desecration of Sacred Species',
    publishedSource: 'Acta Apostolicae Sedis (AAS), Vol. 91 (1999), p. 918',
    regime: 'easternCCEO',
    pivotTrace: '0 pivots (ferendae sententiae c. 1408)',
    actualHolding: 'Penal liability confirmed',
    confusionClass: 'TP',
    ratioSummary:
      'Negative et ad mentem: abicere in CCEO c. 1442 covers any voluntary, gravely contemptuous act against the Sacred Species (ferendae sententiae under c. 1408).',
    leanModule: 'JurisprudenceBenchmarkV2',
    primaryTheorem: 'ec03_pclt_1999_cceo_c1442_ferendae_vs_cic_latae',
    caseRecordDef: 'caseEC03_PCLT1999_CCEO1442',
  },
  {
    caseId: 'EC-04',
    domainGroup: 'easternCCEO',
    domainBadge: 'EASTERN CCEO',
    authority: 'PCLT / Congr. for the Oriental Churches',
    coram: 'Francesco Coccopalmerio / Leonardo Sandri',
    date: '2014-06-14',
    protocolOrDiocese: 'Communicationes 43 (2011) 315–316; Prot. N. 141/2012',
    ground: 'CCEO c. 1 × cc. 29–38 (ritual transfer) & CCEO c. 758 §3 (Eastern married clergy)',
    publishedSource: 'Communicationes 43 (2011), pp. 315–316; AAS 106 (2014), pp. 496–499',
    regime: 'easternCCEO',
    pivotTrace: '0 pivots (ritual transfer & clergy discipline)',
    actualHolding: 'Non constare de violatione legis',
    confusionClass: 'TN',
    ratioSummary:
      'Upheld reciprocal inter-ecclesial ritual transfer with Apostolic See permission (CCEO cc. 1, 29–38) and Eastern married presbyteral discipline (c. 758 §3).',
    leanModule: 'JurisprudenceBenchmarkV2',
    primaryTheorem: 'all_18_v2_cases_match_tribunal_holding',
    caseRecordDef: 'caseEC04_PCLT2011_Oriental2014',
  },
  {
    caseId: 'EC-05',
    domainGroup: 'easternCCEO',
    domainBadge: 'EASTERN CCEO',
    authority: 'Supreme Tribunal of the Apostolic Signatura',
    coram: 'Eduardo Davino',
    date: '1996-02-10',
    protocolOrDiocese: 'Prot. N. 25055/94 CA (Congr. pro Ecclesiis Orientalibus)',
    ground: 'CCEO cc. 996–1006 — Eastern hierarchical recourse against religious house transfer',
    publishedSource: 'iuscangreg.it Signatura index (Sententia definitiva, 10 Feb 1996, Prot. N. 25055/94 CA)',
    regime: 'easternCCEO',
    pivotTrace: '0 pivots (timely CCEO recourse upheld)',
    actualHolding: 'Non constare de violatione legis',
    confusionClass: 'TN',
    ratioSummary:
      'Non constare de violatione legis vel in procedendo vel in decernendo: timely Eastern recourse examined on merits and transfer upheld.',
    leanModule: 'JurisprudenceBenchmarkV2',
    primaryTheorem: 'all_18_v2_cases_match_tribunal_holding',
    caseRecordDef: 'caseEC05_Davino1996',
  },
  {
    caseId: 'EC-06',
    domainGroup: 'easternCCEO',
    domainBadge: 'EASTERN CCEO',
    authority: 'Supreme Tribunal of the Apostolic Signatura',
    coram: 'Secretary of the Apostolic Signatura',
    date: '2013-10-18',
    protocolOrDiocese: 'Prot. N. 48213/13 CA (Amotionis ab officio cancellarii)',
    ground: 'CCEO cc. 999 §1, 1001 §1, 1544 §1 — Peremptory continuous-day recourse bar in limine',
    publishedSource: 'iuscangreg.it Signatura index (Decretum Secretarii, 18 Oct 2013, Prot. N. 48213/13 CA)',
    regime: 'easternCCEO',
    pivotTrace: '0 pivots (CCEO continuous-day bar)',
    actualHolding: 'Recourse rejected in limine',
    confusionClass: 'TN',
    ratioSummary:
      'Recursum in limine reicitur: Eastern administrative recourse against removal from chancellor office barred at threshold for elapsed continuous-day limits.',
    leanModule: 'JurisprudenceBenchmarkV2',
    primaryTheorem: 'all_18_v2_cases_match_tribunal_holding',
    caseRecordDef: 'caseEC06_Secretary2013Eastern',
  },

  // ── 6 Baseline Apostolic Signatura Administrative Recourse Decisions (AS-01..AS-06) ──
  {
    caseId: 'AS-01',
    domainGroup: 'apostolicSignatura',
    domainBadge: 'SIGNATURA',
    authority: 'Supreme Tribunal of the Apostolic Signatura',
    coram: 'Carlo Caffarra',
    date: '2011-05-21',
    protocolOrDiocese: 'Prot. N. 41719/08 CA (c. Congr. pro Clericis)',
    ground: 'CIC c. 515 §2 vs. c. 1222 §2 — Parish suppression (upheld) vs. church relegation lacking grave cause',
    publishedSource: 'The Jurist 73 (2013), pp. 597–643; Apollinaris 85 (2012), pp. 414–426; Ministerium Iustitiae II',
    regime: 'administrativeLegality',
    pivotTrace: '0 pivots (bifurcated legality review)',
    actualHolding: 'Violatio legis (in decernendo)',
    confusionClass: 'TP',
    ratioSummary:
      'Necessaria distinctio: parish suppression (c. 515 §2) was lawful, but church relegation (c. 1222 §2) failed for lack of distinct grave cause.',
    leanModule: 'RotaSignaturaBenchmark',
    primaryTheorem: 'as01_caffarra_2011_necessaria_distinctio_bifurcated',
    caseRecordDef: 'caseAS01_Caffarra2011',
  },
  {
    caseId: 'AS-02',
    domainGroup: 'apostolicSignatura',
    domainBadge: 'SIGNATURA',
    authority: 'Supreme Tribunal of the Apostolic Signatura',
    coram: 'Vincenzo Fagiolo',
    date: '1992-06-20',
    protocolOrDiocese: 'Prot. N. 22036/90 CA (Suppressionis paroeciae)',
    ground: 'CIC c. 127 §1 & §2 n. 2° × c. 515 §2 — Mandatory prior consultation of presbyteral council',
    publishedSource: 'Monitor Ecclesiasticus 135 (2020), pp. 57–68; Ministerium Iustitiae III, pp. 467–489',
    regime: 'administrativeLegality',
    pivotTrace: '0 pivots (procedural legality check)',
    actualHolding: 'Violatio legis (in procedendo)',
    confusionClass: 'TP',
    ratioSummary:
      'Announcing parish suppression prior to genuinely consulting the presbyteral council violates c. 127 and c. 515 §2.',
    leanModule: 'RotaSignaturaBenchmark',
    primaryTheorem: 'as02_fagiolo_1992_can127_consultation_violation',
    caseRecordDef: 'caseAS02_Fagiolo1992',
  },
  {
    caseId: 'AS-03',
    domainGroup: 'apostolicSignatura',
    domainBadge: 'SIGNATURA',
    authority: 'Supreme Tribunal of the Apostolic Signatura',
    coram: 'Raymond L. Burke',
    date: '2011-11-16',
    protocolOrDiocese: 'Prot. N. 44136/10 CA (Amotionis a paroecia)',
    ground: 'CIC cc. 1740–1747, esp. c. 1745 n. 1° — Pastor removal lacking inspection of acts and defense',
    publishedSource: 'Ius Communionis 7 (2019), pp. 361–371; Ministerium Iustitiae III, pp. 235–246',
    regime: 'administrativeLegality',
    pivotTrace: '0 pivots (procedural legality check)',
    actualHolding: 'Violatio legis (in decernendo)',
    confusionClass: 'TP',
    ratioSummary:
      'Congregation erroneously confirmed pastor removal despite failure to invite inspection of the acts and written defense (c. 1745 n. 1°).',
    leanModule: 'RotaSignaturaBenchmark',
    primaryTheorem: 'as03_as04_pastor_removal_positive_and_negative_contrast',
    caseRecordDef: 'caseAS03_Burke2011',
  },
  {
    caseId: 'AS-04',
    domainGroup: 'apostolicSignatura',
    domainBadge: 'SIGNATURA',
    authority: 'Supreme Tribunal of the Apostolic Signatura',
    coram: 'Agostino Cacciavillan',
    date: '2005-04-30',
    protocolOrDiocese: 'Prot. N. 34723/03 CA (c. Congr. pro Clericis)',
    ground: 'CIC cc. 1739, 1740–1745 — Pastor removal with statutory consultation and defense observed',
    publishedSource: 'J. Fürnkranz, Effizienz der Verwaltung und Rechtsschutz im Verfahren (2014), pp. 351–366',
    regime: 'administrativeLegality',
    pivotTrace: '0 pivots (procedural legality check)',
    actualHolding: 'Non constare de violatione legis',
    confusionClass: 'TN',
    ratioSummary:
      'Statutory cause (c. 1741) and cc. 1742–1745 consultation of two stable pastors and defense safeguards were duly respected.',
    leanModule: 'RotaSignaturaBenchmark',
    primaryTheorem: 'as03_as04_pastor_removal_positive_and_negative_contrast',
    caseRecordDef: 'caseAS04_Cacciavillan2005',
  },
  {
    caseId: 'AS-05',
    domainGroup: 'apostolicSignatura',
    domainBadge: 'SIGNATURA',
    authority: 'Supreme Tribunal of the Apostolic Signatura',
    coram: 'Giuseppe Versaldi',
    date: '2008-02-29',
    protocolOrDiocese: 'Prot. N. 37574/05 CA (Decretum definitivum)',
    ground: 'CIC c. 1734 §§1–2 — Mandatory prior written remonstratio within 10 useful days',
    publishedSource: 'L’attività della Santa Sede 2008, p. 614 (iuscangreg.it Signatura index)',
    regime: 'administrativeLegality',
    pivotTrace: '0 pivots (threshold admissibility bar)',
    actualHolding: 'Recourse rejected in limine',
    confusionClass: 'TN',
    ratioSummary:
      'Omission of mandatory prior written remonstratio to the decree’s author (c. 1734) bars hierarchical recourse in limine.',
    leanModule: 'RotaSignaturaBenchmark',
    primaryTheorem: 'as05_as06_peremptory_recourse_bars_in_limine',
    caseRecordDef: 'caseAS05_Versaldi2008',
  },
  {
    caseId: 'AS-06',
    domainGroup: 'apostolicSignatura',
    domainBadge: 'SIGNATURA',
    authority: 'Supreme Tribunal of the Apostolic Signatura',
    coram: 'Francesco Coccopalmerio',
    date: '2004-07-03',
    protocolOrDiocese: 'Prot. N. 32943/01 CA (Decretum definitivum)',
    ground: 'CIC c. 1737 §2 — Peremptory 15-useful-day hierarchical recourse time limit',
    publishedSource: 'L’attività della Santa Sede 2004, p. 784 (iuscangreg.it Signatura index)',
    regime: 'administrativeLegality',
    pivotTrace: '0 pivots (threshold admissibility bar)',
    actualHolding: 'Recourse rejected in limine',
    confusionClass: 'TN',
    ratioSummary:
      'Recourse filed after peremptory 15-useful-day window elapsed (terminis peremptoriis elapsis) precluded examination of the merits.',
    leanModule: 'RotaSignaturaBenchmark',
    primaryTheorem: 'as05_as06_peremptory_recourse_bars_in_limine',
    caseRecordDef: 'caseAS06_Coccopalmerio2004',
  },
]

function renderBreakableIdent(ident: string): React.ReactNode {
  const parts = ident.split(/([_.])/)
  return parts.map((part, idx) =>
    part === '_' || part === '.' ? (
      <React.Fragment key={idx}>
        {part}
        <wbr />
      </React.Fragment>
    ) : (
      <React.Fragment key={idx}>{part}</React.Fragment>
    )
  )
}

export const RotaSignaturaBenchmarkView: React.FC<RotaSignaturaBenchmarkViewProps> = ({
  onJumpToTheorem,
  compactHeader = false,
}) => {
  const [filter, setFilter] = useState<BenchmarkFilter>('all')
  const [selectedWhatIfId, setSelectedWhatIfId] = useState<string>('MG-01')
  const [whatIfStates, setWhatIfStates] = useState<Record<string, EvidenceToggleVal[]>>(() => {
    const init: Record<string, EvidenceToggleVal[]> = {}
    for (const sc of WHAT_IF_SCENARIOS) {
      init[sc.caseId] = sc.grounds.map((g) => g.publishedEvidence)
    }
    return init
  })
  const [copiedWhatIfLean, setCopiedWhatIfLean] = useState(false)
  const [copiedBenchLean, setCopiedBenchLean] = useState(false)

  const activeScenario = useMemo(
    () => WHAT_IF_SCENARIOS.find((s) => s.caseId === selectedWhatIfId) ?? WHAT_IF_SCENARIOS[0],
    [selectedWhatIfId]
  )

  const currentStates = whatIfStates[activeScenario.caseId] ?? activeScenario.grounds.map((g) => g.publishedEvidence)
  const whatIfEval = useMemo(
    () => evaluateWhatIfScenario(activeScenario, currentStates),
    [activeScenario, currentStates]
  )

  const setGroundEvidence = (idx: number, val: EvidenceToggleVal) => {
    setWhatIfStates((prev) => {
      const next = [...(prev[activeScenario.caseId] ?? activeScenario.grounds.map((g) => g.publishedEvidence))]
      next[idx] = val
      return { ...prev, [activeScenario.caseId]: next }
    })
  }

  const applyPublishedEvidence = () => {
    setWhatIfStates((prev) => ({
      ...prev,
      [activeScenario.caseId]: activeScenario.grounds.map((g) => g.publishedEvidence),
    }))
  }

  const resetAllOpen = () => {
    setWhatIfStates((prev) => ({
      ...prev,
      [activeScenario.caseId]: activeScenario.grounds.map(() => 'openUnsettled'),
    }))
  }

  const liveWhatIfLeanSnippet = useMemo(() => {
    const overrides = activeScenario.grounds
      .map((g, idx) => `    (.${g.leanKind}, .${currentStates[idx]})`)
      .join(',\n')
    const pivotLean =
      whatIfEval.activePivots.length === 0
        ? '[]'
        : `[${whatIfEval.activePivots.map((p) => `.${p.leanKind}`).join(', ')}]`
    return `import CanonLaw.JurisprudenceBenchmarkV2
open CanonLaw.JurisprudenceBenchmarkV2

#eval evaluateWhatIfWithOverrides (buildWhatIfScenario ${activeScenario.caseDef})
  [
${overrides}
  ]
-- ⇒ overallTriVal := .${whatIfEval.overallTriVal}, overallHolding := ${whatIfEval.overallHoldingLean}, activePivots := ${pivotLean}`
  }, [activeScenario, currentStates, whatIfEval])

  const filteredDecisions = useMemo(() => {
    switch (filter) {
      case 'romanRota':
        return PUBLISHED_DECISIONS.filter(
          (d) => d.domainGroup === 'singleGroundRota' || d.domainGroup === 'multiGroundRota'
        )
      case 'multiGround':
        return PUBLISHED_DECISIONS.filter((d) => d.domainGroup === 'multiGroundRota')
      case 'penalAndDDF':
        return PUBLISHED_DECISIONS.filter((d) => d.domainGroup === 'penalAndDDF')
      case 'easternCCEO':
        return PUBLISHED_DECISIONS.filter((d) => d.domainGroup === 'easternCCEO')
      case 'apostolicSignatura':
        return PUBLISHED_DECISIONS.filter((d) => d.domainGroup === 'apostolicSignatura')
      case 'tp':
        return PUBLISHED_DECISIONS.filter((d) => d.confusionClass === 'TP')
      case 'tn':
        return PUBLISHED_DECISIONS.filter((d) => d.confusionClass === 'TN')
      default:
        return PUBLISHED_DECISIONS
    }
  }, [filter])

  const benchmarkLeanSnippet = `import CanonLaw.RotaSignaturaBenchmark
import CanonLaw.JurisprudenceBenchmarkV2
open CanonLaw.JurisprudenceBenchmarkV2

#check @combined_36_case_benchmark_100_percent_concordance
#check @v2_case_count_and_category_counts
#check @v2_exact_tp_tn_balance
#check @all_6_multi_ground_cases_match_per_ground_and_overall
#check @whatIf_toggle_flips_verdict_and_clears_pivot
#check @whatIf_multi_ground_split_disjunction_theorem
#check @whatIf_all_refuted_yields_non_constare
#check @whatIf_evidence_refinement_monotone

#eval (all36CombinedEntries.length,
       all36CombinedEntries.all (·.matched),
       (all36CombinedEntries.filter (fun e => e.isPositive && e.matched)).length,
       (all36CombinedEntries.filter (fun e => !e.isPositive && e.matched)).length)
-- ⇒ (36, true, 20, 16)`

  const regimeBadge = (regime: PublishedDecisionEntry['regime']) => {
    switch (regime) {
      case 'openTexturePrudential':
        return <span className="rect-tag rect-tag-warn">OPEN-TEXTURE K₃</span>
      case 'multiGroundDisjunctive':
        return <span className="rect-tag rect-tag-warn">MULTI-GROUND K₃</span>
      case 'penalAdjudication':
        return <span className="rect-tag rect-tag-fail">PENAL / DDF</span>
      case 'easternCCEO':
        return <span className="rect-tag rect-tag-neutral">EASTERN CCEO</span>
      case 'administrativeLegality':
        return <span className="rect-tag rect-tag-neutral">ADMINISTRATIVE</span>
      default:
        return <span className="rect-tag rect-tag-pass">DETERMINATE</span>
    }
  }

  return (
    <section className="space-y-6">
      <div className="border-b pb-2" style={{ borderColor: 'var(--ink)' }}>
        <h3
          className={compactHeader ? 'text-[17px] font-bold' : 'text-[18px] font-bold'}
          style={{ color: 'var(--ink)' }}
        >
          Published Ecclesiastical Jurisprudence Benchmark &amp; What-If Evidence Toggle
        </h3>
        <p className="text-[14px]" style={{ color: 'var(--ink-secondary)' }}>
          Empirical validation of the compiled Lean 4 statutory, penal, Eastern, administrative, and Strong Kleene{' '}
          <code className="font-mono-code text-[12.5px]">K₃</code> engines against{' '}
          <strong>36 primary-source verified published decisions</strong> (12 single-ground Roman Rota + 6
          Multi-Ground Cumulative Roman Rota + 6 Penal/CDF-DDF/Signatura + 6 Eastern CCEO + 6 Apostolic Signatura),
          computed dynamically in{' '}
          <code className="font-mono-code text-[12.5px]">CanonLaw/RotaSignaturaBenchmark.lean</code> and{' '}
          <code className="font-mono-code text-[12.5px]">CanonLaw/JurisprudenceBenchmarkV2.lean</code> with zero
          hardcoded verdicts.
        </p>
      </div>

      {/* ═══════════════════════════════════════════════════════════════════ */}
      {/* INTERACTIVE WHAT-IF EVIDENCE TOGGLE PANEL (MG-01..MG-06)           */}
      {/* ═══════════════════════════════════════════════════════════════════ */}
      <fieldset className="fieldset-90s" style={{ backgroundColor: 'var(--bg)' }}>
        <legend className="legend-90s">
          Interactive What-If Evidence Toggle — Multi-Ground Roman Rota Disjunctive K₃ Engine
        </legend>

        <div className="space-y-4">
          <div className="flex flex-wrap items-center justify-between gap-2">
            <div className="flex flex-wrap items-center gap-1.5">
              <span className="mr-1 text-[13.5px] font-bold" style={{ color: 'var(--ink-secondary)' }}>
                Rota Case:
              </span>
              {WHAT_IF_SCENARIOS.map((sc) => (
                <button
                  key={sc.caseId}
                  type="button"
                  onClick={() => setSelectedWhatIfId(sc.caseId)}
                  className={`btn-90s ${selectedWhatIfId === sc.caseId ? 'btn-90s-active' : ''}`}
                >
                  {sc.caseId} · {sc.shortName}
                </button>
              ))}
            </div>
            <div className="flex flex-wrap items-center gap-1.5">
              <button type="button" onClick={applyPublishedEvidence} className="btn-90s">
                Apply Published Evidence
              </button>
              <button type="button" onClick={resetAllOpen} className="btn-90s">
                Reset All Open
              </button>
            </div>
          </div>

          <div
            className="border-t border-b py-2 text-[13.5px]"
            style={{ borderColor: 'var(--rule)', color: 'var(--ink-secondary)' }}
          >
            <strong style={{ color: 'var(--ink)' }}>
              {activeScenario.caseId} — <em>coram</em> {activeScenario.coram} ({activeScenario.date}):
            </strong>{' '}
            {activeScenario.publishedSummary}
          </div>

          <div className="grid gap-5 lg:grid-cols-[1.25fr_1fr]">
            {/* Left: Per-Ground Evidentiary Toggles */}
            <div className="min-w-0 space-y-2.5">
              {activeScenario.grounds.map((g, idx) => {
                const st = currentStates[idx]
                const statusText =
                  st === 'proven'
                    ? 'Constare (Defect Proven)'
                    : st === 'refuted'
                      ? 'Non constare (Negated)'
                      : 'Open Prudential (Pivot)'
                const statusTagClass =
                  st === 'proven'
                    ? 'rect-tag-fail'
                    : st === 'refuted'
                      ? 'rect-tag-pass'
                      : 'rect-tag-warn'
                return (
                  <div
                    key={`${activeScenario.caseId}-${g.leanKind}`}
                    className="border p-3"
                    style={{ borderColor: 'var(--rule)', backgroundColor: 'var(--bg-inputs)' }}
                  >
                    <div className="flex flex-wrap items-baseline justify-between gap-2">
                      <div className="font-bold text-[14px]" style={{ color: 'var(--ink)' }}>
                        {g.label}
                      </div>
                      <span className={`rect-tag ${statusTagClass}`}>{statusText}</span>
                    </div>
                    <div className="mt-2 flex flex-wrap items-center justify-between gap-2">
                      <div className="flex flex-wrap items-center gap-1.5">
                        {(
                          [
                            ['proven', 'Proven'],
                            ['openUnsettled', 'Open'],
                            ['refuted', 'Refuted'],
                          ] as [EvidenceToggleVal, string][]
                        ).map(([val, lbl]) => (
                          <button
                            key={val}
                            type="button"
                            onClick={() => setGroundEvidence(idx, val)}
                            className={`btn-90s ${st === val ? 'btn-90s-active' : ''}`}
                          >
                            {lbl}
                          </button>
                        ))}
                      </div>
                      <span className="font-mono-code text-[11.5px]" style={{ color: 'var(--ink-muted)' }}>
                        published: {g.publishedEvidence === 'proven' ? 'Proven' : 'Refuted'}
                      </span>
                    </div>
                  </div>
                )
              })}
            </div>

            {/* Right: Live Disjunctive K3 Verdict & Active Minimal Pivots */}
            <div
              className="min-w-0 border p-3.5 space-y-3"
              style={{ borderColor: 'var(--ink)', backgroundColor: 'var(--bg)' }}
            >
              <div className="flex items-baseline justify-between gap-2 border-b pb-1.5" style={{ borderColor: 'var(--rule)' }}>
                <span className="text-[13px] font-bold uppercase tracking-wide" style={{ color: 'var(--ink-secondary)' }}>
                  Live Disjunctive K₃ Ruling
                </span>
                <span className={`rect-tag ${whatIfEval.matchesPublished ? 'rect-tag-pass' : 'rect-tag-warn'}`}>
                  {whatIfEval.matchesPublished ? 'PUBLISHED RECORD' : 'WHAT-IF COUNTERFACTUAL'}
                </span>
              </div>

              <div>
                <div
                  className="text-[16px] font-bold"
                  style={{
                    color:
                      whatIfEval.overallTone === 'fail'
                        ? 'var(--accent)'
                        : whatIfEval.overallTone === 'pass'
                          ? 'var(--pass)'
                          : 'var(--warn)',
                  }}
                >
                  {whatIfEval.overallHoldingLabel}
                </div>
                <div className="mt-0.5 font-mono-code text-[12px]" style={{ color: 'var(--ink-muted)' }}>
                  overallTriVal = .{whatIfEval.overallTriVal} · overallHolding = {whatIfEval.overallHoldingLean}
                </div>
              </div>

              <div className="border-t pt-2.5" style={{ borderColor: 'var(--rule)' }}>
                <div className="text-[13px] font-bold" style={{ color: 'var(--ink-secondary)' }}>
                  Active Minimal Decision Pivots:
                </div>
                <div className="mt-1.5 flex flex-wrap gap-1.5">
                  {whatIfEval.activePivots.length === 0 ? (
                    <span className="rect-tag rect-tag-neutral">
                      {whatIfEval.overallTriVal === 'knownFalse'
                        ? 'NONE — PROVEN GROUND SHORT-CIRCUITS TO NULLITY'
                        : 'NONE — ALL GROUNDS REFUTED (VALIDITY STANDS)'}
                    </span>
                  ) : (
                    whatIfEval.activePivots.map((p) => (
                      <span key={p.leanKind} className="rect-tag rect-tag-warn">
                        PIVOT: {p.shortLabel}
                      </span>
                    ))
                  )}
                </div>
              </div>

              <div className="flex flex-wrap items-center gap-x-3 gap-y-1 border-t pt-2 text-[12px]" style={{ borderColor: 'var(--rule)' }}>
                <span className="font-bold" style={{ color: 'var(--ink-secondary)' }}>
                  Parity proofs:
                </span>
                {[
                  'whatIf_toggle_flips_verdict_and_clears_pivot',
                  'whatIf_multi_ground_split_disjunction_theorem',
                  'whatIf_evidence_refinement_monotone',
                ].map((thm) => (
                  <button
                    key={thm}
                    type="button"
                    onClick={() => onJumpToTheorem(thm, 'JurisprudenceBenchmarkV2')}
                    className="cursor-pointer font-mono-code text-[11.5px] underline"
                    style={{ color: 'var(--accent)' }}
                  >
                    {thm}{'\u00A0'}↗
                  </button>
                ))}
              </div>
            </div>
          </div>

          <details className="details-90s">
            <summary>
              <span className="details-caret">
                Live Lean 4 <code className="font-mono-code text-[12px]">#eval evaluateWhatIfWithOverrides</code>{' '}
                (exact 1-to-1 parity check)
              </span>
              <button
                type="button"
                onClick={(e) => {
                  e.preventDefault()
                  navigator.clipboard?.writeText(liveWhatIfLeanSnippet)
                  setCopiedWhatIfLean(true)
                  setTimeout(() => setCopiedWhatIfLean(false), 1400)
                }}
                className="btn-90s font-mono-code text-[11.5px]"
              >
                {copiedWhatIfLean ? '✓ Copied' : 'Copy Lean'}
              </button>
            </summary>
            <div className="p-2.5">
              <LeanCodeBlock code={liveWhatIfLeanSnippet} />
            </div>
          </details>
        </div>
      </fieldset>

      {/* ═══════════════════════════════════════════════════════════════════ */}
      {/* 36-CASE CALIBRATION SUMMARY LEDGER                                 */}
      {/* ═══════════════════════════════════════════════════════════════════ */}
      <div className="overflow-x-auto">
        <table
          className="w-full table-fixed border-collapse text-left text-[13.5px]"
          style={{
            borderTop: '2px solid var(--ink)',
            borderBottom: '2px solid var(--ink)',
            backgroundColor: 'var(--bg)',
          }}
        >
          <thead>
            <tr style={{ borderBottom: '1px solid var(--ink)', color: 'var(--ink-secondary)' }}>
              <th className="w-[24%] py-2 pr-3 font-bold">Calibration Dimension</th>
              <th className="w-[15%] py-2 pr-3 font-bold">Measured Score</th>
              <th className="w-[36%] py-2 pr-3 font-bold">Empirical Breakdown</th>
              <th className="w-[25%] py-2 font-bold">Lean 4 Kernel Proof</th>
            </tr>
          </thead>
          <tbody>
            {[
              {
                label: 'Combined Holding Concordance',
                score: '36 / 36 (100%)',
                tone: 'var(--pass)',
                detail:
                  '20 True Positives + 16 True Negatives · 0 False Positives · 0 False Negatives across all 5 adjudicatory domains (zero hardcoded verdicts).',
                thm: 'combined_36_case_benchmark_100_percent_concordance',
                mod: 'JurisprudenceBenchmarkV2' as const,
              },
              {
                label: 'Multi-Ground Cumulative Rota',
                score: '6 / 6 (14/14 grounds)',
                tone: 'var(--accent)',
                detail:
                  'MG-01..MG-06: 2 split-ground rulings (dumtaxat) + 1 double-affirmative + 3 all-negative cumulative rulings; exact disjunctive K₃ and per-ground parity.',
                thm: 'all_6_multi_ground_cases_match_per_ground_and_overall',
                mod: 'JurisprudenceBenchmarkV2' as const,
              },
              {
                label: 'Penal / DDF & Eastern CCEO',
                score: '12 / 12 exact',
                tone: 'var(--pass)',
                detail:
                  '6 Penal/CDF-DDF/Signatura decisions (3 TP + 3 TN, PD-01..PD-06) + 6 Eastern CCEO decisions (3 TP + 3 TN, EC-01..EC-06).',
                thm: 'v2_exact_tp_tn_balance',
                mod: 'JurisprudenceBenchmarkV2' as const,
              },
              {
                label: 'Single-Ground Rota & Signatura',
                score: '18 / 18 exact',
                tone: 'var(--ink)',
                detail:
                  '10 determinate/administrative cases at 0 pivots (RR-01–04, AS-01–06) + 8 open-texture Rota cases exposing singleton minimal K₃ pivots (RR-05–12).',
                thm: 'all_18_benchmark_cases_match_tribunal_holding',
                mod: 'RotaSignaturaBenchmark' as const,
              },
              {
                label: 'What-If Published Evidence Parity',
                score: '6 / 6 live parity',
                tone: 'var(--accent)',
                detail:
                  'Every multi-ground What-If scenario reproduces the published Rota holding with 0 remaining pivots and obeys monotone K₃ refinement.',
                thm: 'all_6_whatIf_scenarios_reproduce_published_holdings',
                mod: 'JurisprudenceBenchmarkV2' as const,
              },
            ].map((row, idx, arr) => (
              <tr
                key={row.label}
                style={{
                  borderBottom: idx === arr.length - 1 ? undefined : '1px solid var(--rule-subtle)',
                }}
              >
                <td className="py-2 pr-3 align-top font-bold" style={{ color: 'var(--ink)' }}>
                  {row.label}
                </td>
                <td
                  className="whitespace-nowrap py-2 pr-3 align-top font-mono-code text-[12.5px] font-bold"
                  style={{ color: row.tone }}
                >
                  {row.score}
                </td>
                <td className="py-2 pr-3 align-top text-[13px] leading-snug" style={{ color: 'var(--ink-secondary)' }}>
                  {row.detail}
                </td>
                <td className="py-2 align-top">
                  <button
                    type="button"
                    onClick={() => onJumpToTheorem(row.thm, row.mod)}
                    className="cursor-pointer break-words text-left font-mono-code text-[11.5px] leading-snug underline [overflow-wrap:anywhere]"
                    style={{ color: 'var(--accent)' }}
                  >
                    {renderBreakableIdent(row.thm)}{'\u00A0'}↗
                  </button>
                </td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>

      {/* Filter Bar (Zero parenthetical counts) */}
      <div
        className="flex flex-wrap items-center justify-between gap-2 border p-2.5"
        style={{ borderColor: 'var(--rule)', backgroundColor: 'var(--bg-subtle)' }}
      >
        <div className="flex flex-wrap items-center gap-1.5">
          <span className="mr-1 text-[13.5px] font-bold" style={{ color: 'var(--ink-secondary)' }}>
            Filter:
          </span>
          {(
            [
              ['all', 'All Decisions'],
              ['romanRota', 'Roman Rota'],
              ['multiGround', 'Multi-Ground'],
              ['penalAndDDF', 'Penal & DDF'],
              ['easternCCEO', 'Eastern CCEO'],
              ['apostolicSignatura', 'Apostolic Signatura'],
              ['tp', 'True Positives'],
              ['tn', 'True Negatives'],
            ] as [BenchmarkFilter, string][]
          ).map(([id, label]) => (
            <button
              key={id}
              type="button"
              onClick={() => setFilter(id)}
              className={`btn-90s ${filter === id ? 'btn-90s-active' : ''}`}
            >
              {label}
            </button>
          ))}
        </div>
        <span className="font-mono-code text-[12px]" style={{ color: 'var(--ink-muted)' }}>
          {filteredDecisions.length} of {PUBLISHED_DECISIONS.length} matched · 100% concordance
        </span>
      </div>

      {/* Complete 36-Decision Table */}
      <div className="overflow-x-auto">
        <table
          className="w-full table-fixed border-collapse text-left text-[13px]"
          style={{
            borderTop: '2px solid var(--ink)',
            borderBottom: '2px solid var(--ink)',
            backgroundColor: 'var(--bg)',
          }}
        >
          <thead>
            <tr style={{ borderBottom: '1px solid var(--ink)', color: 'var(--ink-secondary)' }}>
              <th className="w-[11%] py-2 pr-3 font-bold">Case &amp; Date</th>
              <th className="w-[34%] py-2 pr-3 font-bold">Authority, Ground &amp; Published Citation</th>
              <th className="w-[18%] py-2 pr-3 font-bold">Regime &amp; Pivots</th>
              <th className="w-[17%] py-2 pr-3 font-bold">Tribunal Holding</th>
              <th className="w-[20%] py-2 font-bold">Lean 4 Record &amp; Proof</th>
            </tr>
          </thead>
          <tbody>
            {filteredDecisions.map((d, idx) => (
              <tr
                key={d.caseId}
                style={{
                  borderBottom:
                    idx === filteredDecisions.length - 1 ? undefined : '1px solid var(--rule-subtle)',
                }}
              >
                <td className="py-2.5 pr-3 align-top">
                  <div className="font-mono-code text-[12.5px] font-bold" style={{ color: 'var(--accent)' }}>
                    {d.caseId}
                  </div>
                  <div className="mt-1">
                    <span className="rect-tag rect-tag-neutral">{d.domainBadge}</span>
                  </div>
                  <div className="mt-1 font-mono-code text-[11px]" style={{ color: 'var(--ink-muted)' }}>
                    {d.date}
                  </div>
                </td>

                <td className="py-2.5 pr-3 align-top">
                  <div className="font-bold leading-snug" style={{ color: 'var(--ink)' }}>
                    {d.domainGroup === 'singleGroundRota' || d.domainGroup === 'multiGroundRota' ? (
                      <>
                        <em>coram</em> {d.coram}
                      </>
                    ) : (
                      <>
                        {d.coram} <span className="font-normal" style={{ color: 'var(--ink-secondary)' }}>({d.authority})</span>
                      </>
                    )}
                  </div>
                  <div className="mt-0.5 font-mono-code text-[11.5px]" style={{ color: 'var(--accent)' }}>
                    {d.ground}
                  </div>
                  <div className="mt-1 text-[12.5px] leading-snug" style={{ color: 'var(--ink-secondary)' }}>
                    {d.ratioSummary}
                  </div>
                  <div className="mt-1 text-[11.5px] italic" style={{ color: 'var(--ink-muted)' }}>
                    {d.protocolOrDiocese} · {d.publishedSource}
                  </div>
                </td>

                <td className="py-2.5 pr-3 align-top">
                  <div>{regimeBadge(d.regime)}</div>
                  <div className="mt-1.5 font-mono-code text-[11.5px] leading-snug" style={{ color: 'var(--ink-secondary)' }}>
                    {d.pivotTrace}
                  </div>
                </td>

                <td className="py-2.5 pr-3 align-top">
                  <div className="font-bold italic leading-snug" style={{ color: 'var(--ink)' }}>
                    {d.actualHolding}
                  </div>
                  <div className="mt-1.5 flex flex-wrap gap-1">
                    <span className="rect-tag rect-tag-pass">
                      {d.confusionClass === 'TP' ? 'TRUE POSITIVE' : 'TRUE NEGATIVE'}
                    </span>
                    <span className="rect-tag rect-tag-pass">LEAN MATCH</span>
                  </div>
                </td>

                <td className="py-2.5 align-top">
                  <div className="flex flex-col items-start gap-1">
                    <button
                      type="button"
                      onClick={() => onJumpToTheorem(d.caseRecordDef, d.leanModule)}
                      className="cursor-pointer break-words text-left font-mono-code text-[11.5px] leading-snug underline [overflow-wrap:anywhere]"
                      style={{ color: 'var(--ink)' }}
                    >
                      {renderBreakableIdent(d.caseRecordDef)}{'\u00A0'}↗
                    </button>
                    <button
                      type="button"
                      onClick={() => onJumpToTheorem(d.primaryTheorem, d.leanModule)}
                      className="cursor-pointer break-words text-left font-mono-code text-[11.5px] leading-snug underline [overflow-wrap:anywhere]"
                      style={{ color: 'var(--accent)' }}
                    >
                      {renderBreakableIdent(d.primaryTheorem)}{'\u00A0'}↗
                    </button>
                  </div>
                </td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>

      {/* Master Theorems Strip */}
      <div className="flex flex-wrap items-center gap-x-4 gap-y-1 text-[12.5px]">
        <span className="font-bold" style={{ color: 'var(--ink-secondary)' }}>
          Benchmark certificates:
        </span>
        {(
          [
            ['combined_36_case_benchmark_100_percent_concordance', 'JurisprudenceBenchmarkV2'],
            ['evaluateMultiGroundRota_knownFalse_iff_exists_proven', 'JurisprudenceBenchmarkV2'],
            ['evaluateMultiGroundRota_knownTrue_iff_all_refuted', 'JurisprudenceBenchmarkV2'],
            ['ec01_deacon_blessing_cceo_invalid_vs_cic_valid', 'JurisprudenceBenchmarkV2'],
            ['ec03_pclt_1999_cceo_c1442_ferendae_vs_cic_latae', 'JurisprudenceBenchmarkV2'],
            ['pd01_pd02_pd03_penal_and_ddf_rulings_verified', 'JurisprudenceBenchmarkV2'],
            ['cceo_c826_vs_cic_c1102_past_fulfilled_condition_divergence', 'JurisprudenceBenchmarkV2'],
            ['all_18_benchmark_cases_match_tribunal_holding', 'RotaSignaturaBenchmark'],
          ] as const
        ).map(([thm, mod]) => (
          <button
            key={thm}
            type="button"
            onClick={() => onJumpToTheorem(thm, mod)}
            className="cursor-pointer font-mono-code text-[12px] underline"
            style={{ color: 'var(--accent)' }}
          >
            {thm}{'\u00A0'}↗
          </button>
        ))}
      </div>

      {/* Collapsible Compilable Lean 4 Snippet */}
      <details className="details-90s">
        <summary>
          <span className="details-caret">
            Lean 4 <code className="font-mono-code text-[12.5px]">#check</code> &amp;{' '}
            <code className="font-mono-code text-[12.5px]">#eval</code> — CanonLaw.JurisprudenceBenchmarkV2
          </span>
          <button
            type="button"
            onClick={(e) => {
              e.preventDefault()
              navigator.clipboard?.writeText(benchmarkLeanSnippet)
              setCopiedBenchLean(true)
              setTimeout(() => setCopiedBenchLean(false), 1400)
            }}
            className="btn-90s font-mono-code text-[11.5px]"
          >
            {copiedBenchLean ? '✓ Copied' : 'Copy Lean'}
          </button>
        </summary>
        <div className="p-2.5">
          <LeanCodeBlock code={benchmarkLeanSnippet} />
        </div>
      </details>
    </section>
  )
}
