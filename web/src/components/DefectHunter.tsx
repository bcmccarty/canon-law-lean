import React, { useState, useMemo } from 'react'
import type { CanonDataset } from '../types/canon'
import { LeanCodeBlock, InlineRichText } from '../utils/leanHighlight'
import { DefeasibleResolverView } from './DefeasibleResolverView'
import { SmtAndLatinView } from './SmtAndLatinView'
import { EmpiricalAuditView } from './EmpiricalAuditView'
import { CompleteInterpretationsSection } from './CompleteInterpretationsSection'
import { DraftAmendmentsView } from './DraftAmendmentsView'

interface DefectHunterProps {
  data: CanonDataset
  onJumpToTheorem: (theoremName: string, moduleName?: string) => void
}

type AnalysisMode =
  | 'currentLaw'
  | 'empiricalAudit'
  | 'draftAmendments'
  | 'interpretations'
  | 'defeasible'
  | 'smtLatin'
  | 'historical'
type AnalysisCategory =
  | 'all'
  | 'crossCode'
  | 'lacuna'
  | 'temporalTrap'
  | 'asymmetry'

type TriageFilter =
  | 'all'
  | 'settledByAuthenticInterpretation'
  | 'settledByCurialPraxis'
  | 'openStatutoryLacuna'
  | 'crossCodeDivergence'

interface TheoremLink {
  name: string
  module:
    | 'CrossCodeHunter'
    | 'LacunaHunter'
    | 'AmendmentAuditor'
    | 'AuthenticInterpretations'
    | 'EasternCodeDivergences'
}

interface AuthenticInterpCard {
  id: string
  date: string
  citation: string
  canons: string
  authority: string
  bindingForce: 'authenticPerModumLegis' | 'curialClarificationOrAllocution'
  title: string
  dubium: string
  ruling: string
  theorems: TheoremLink[]
  leanEval: string
}

interface TriageRowEntry {
  topicLean: string
  label: string
  status: Exclude<TriageFilter, 'all'>
  canons: string
  settledBy: string | null
  rationale: string
}

interface HistoricalAmendmentEntry {
  id: string
  title: string
  promulgation: string
  canons: string
  beforeLabel: string
  afterLabel: string
  beforeStatus: string
  afterStatus: string
  beforeSummary: string
  afterSummary: string
  latinQuote: string
  latinRef: string
  theorems: TheoremLink[]
  leanEvalBefore: string
  leanEvalAfter: string
}

interface StatutoryFindingEntry {
  id: string
  category: Exclude<AnalysisCategory, 'all'>
  classification:
    | 'Cross-code divergence'
    | 'Statutory lacuna'
    | 'Temporal boundary'
    | 'Cross-book interaction'
    | 'Statutory asymmetry'
  title: string
  canons: string
  scopeNote: string
  latinQuote: string
  witnessSummary: string
  unpatchedStatus: string
  patchedStatus: string
  patchToggleLabel: string
  patchEditText: string
  zeroRegressionSummary: string
  witnessTheorems: TheoremLink[]
  patchTheorems: TheoremLink[]
  leanEvalUnpatched: string
  leanEvalPatched: string
}

interface RenumberingTarget {
  canon: number
  topic: string
  callers: {
    sourceBook: string
    sourceCanon: string
    targetCanon: string
    intendedTopic: string
    label: string
  }[]
}

const HISTORICAL_AMENDMENTS: HistoricalAmendmentEntry[] = [
  {
    id: 'recognitum_2022',
    title: 'Book II c. 695 §1 Cross-Reference Drift after Revised Book VI',
    promulgation: 'Recognitum Librum VI (26 April 2022)',
    canons: 'Book II c. 695 §1; Book VI cc. 1395, 1397, 1398',
    beforeLabel: 'Pre-amendment text (2021 Pascite Gregem Dei, prior to 2022 revision)',
    afterLabel: 'Post-amendment text (Recognitum Librum VI)',
    beforeStatus: '3 broken cross-references',
    afterStatus: 'Consistent',
    beforeSummary:
      'Following the 2021 revision of Book VI (Pascite Gregem Dei), which relocated procured abortion to c. 1397 §2 and clerical abuse of minors to c. 1398 §1, Book II c. 695 §1 on mandatory dismissal of religious pointed to three mismatched provisions: c. 1397 split, c. 1398 redirected from abortion to minor abuse, and c. 1395 §2 narrowed to public offenses.',
    afterSummary:
      'Recognitum Librum VI (26 April 2022) updated Book II c. 695 §1 to align with the 2021 Book VI numbering; `auditCrossRefs` returns `[]` across both the post-2022 and current snapshots.',
    latinQuote:
      'Sodalis dimitti debet ob delicta de quibus in cann. 1395, 1397 et 1398, nisi in delictis, de quibus in cann. 1395 §§ 2–3, et 1398 § 1, Superior maior censeat...',
    latinRef: 'CIC Book II c. 695 §1 (Recognitum Librum VI, 2022)',
    theorems: [
      { name: 'calibration_2021_catches_recognitum_librum_VI_bug', module: 'AmendmentAuditor' },
      { name: 'calibration_2022_and_2026_clean', module: 'AmendmentAuditor' },
      { name: 'pre2021_c1371_doctrinal_pointer_drifts_in_2021', module: 'AmendmentAuditor' },
    ],
    leanEvalBefore: `import CanonLaw.AmendmentAuditor
open CanonLaw.AmendmentAuditor

#eval (auditCrossRefs .v2021_postPascite_preRecognitum).length
-- ⇒ 3
#eval (auditCrossRefs .v2021_postPascite_preRecognitum).map (·.ref.label)`,
    leanEvalAfter: `import CanonLaw.AmendmentAuditor
open CanonLaw.AmendmentAuditor

#eval (auditCrossRefs .v2022_postRecognitum).length
-- ⇒ 0
#eval auditCrossRefs .v2026_current
-- ⇒ []`,
  },
  {
    id: 'de_concordia_2016',
    title: 'Mixed-Rite Marriage Assistance and Baptismal Ascription',
    promulgation: 'De concordia inter Codices (31 May 2016)',
    canons: 'CIC cc. 111 §1, 1108 §§1, 3; CCEO cc. 29 §1, 828 §§1–2',
    beforeLabel: 'Pre-amendment text (prior to 2016 harmonization)',
    afterLabel: 'Post-amendment text (De concordia inter Codices)',
    beforeStatus: '27 cross-code conflicts',
    afterStatus: 'Harmonized',
    beforeSummary:
      'Independent encoding of pre-2016 CIC c. 1108 §1 against CCEO c. 828 §§1–2 produces divergent validity outcomes for mixed-rite marriages assisted by a Latin deacon (valid in CIC, invalid in CCEO for lack of priestly sacred blessing), along with divergent infant baptism ascription between pre-2016 CIC c. 111 §1 and CCEO c. 29 §1.',
    afterSummary:
      'De concordia inter Codices Art. 1 (c. 111) and Art. 6 (c. 1108 §3, Solus sacerdos valide assistit) eliminate all 27 pre-2016 conflicts (`huntDeConcordiaConflicts .v2016_deConcordia = []`).',
    latinQuote:
      'Solus sacerdos valide assistit matrimonio inter partes orientales vel inter partem latinam et partem orientalem sive catholicam sive non catholicam.',
    latinRef: 'CIC c. 1108 §3 (De concordia inter Codices, Art. 6); cf. CCEO c. 828 §§1–2',
    theorems: [
      { name: 'calibrationA_rediscovers_pre2016_deacon_conflict', module: 'CrossCodeHunter' },
      { name: 'calibrationA_rediscovers_pre2016_mixedRite_ascription_conflict', module: 'CrossCodeHunter' },
      { name: 'calibrationA_deConcordia2016_eliminates_all_conflicts', module: 'CrossCodeHunter' },
    ],
    leanEvalBefore: `import CanonLaw.CrossCodeHunter
open CanonLaw.CrossCodeHunter

#eval (huntDeConcordiaConflicts .v2009_omniumInMentem).length
-- ⇒ 27
#eval (cic1108_formValid .v2009_omniumInMentem ⟨.latinCatholic, .easternCatholic, .delegatedDeacon⟩,
       cceo828_formValid ⟨.latinCatholic, .easternCatholic, .delegatedDeacon⟩)
-- ⇒ (CanonLaw.Validity.valid, CanonLaw.Validity.invalid)`,
    leanEvalAfter: `import CanonLaw.CrossCodeHunter
open CanonLaw.CrossCodeHunter

#eval (huntDeConcordiaConflicts .v2016_deConcordia).length
-- ⇒ 0
#eval (cic1108_formValid .v2016_deConcordia ⟨.latinCatholic, .easternCatholic, .delegatedDeacon⟩,
       cceo828_formValid ⟨.latinCatholic, .easternCatholic, .delegatedDeacon⟩)
-- ⇒ (CanonLaw.Validity.invalid, CanonLaw.Validity.invalid)`,
  },
  {
    id: 'omnium_in_mentem_2009',
    title: 'Formal Defection Clause in Matrimonial Subjection',
    promulgation: 'Omnium in mentem (26 October 2009)',
    canons: 'CIC cc. 11, 1086 §1, 1091 §2, 1117, 1124',
    beforeLabel: 'Pre-amendment text (1983 original CIC)',
    afterLabel: 'Post-amendment text (Omnium in mentem)',
    beforeStatus: '12 subjection asymmetries',
    afterStatus: 'Coherent with c. 11',
    beforeSummary:
      'Under the original 1983 text containing "actu formali ab ea defecerit" in cc. 1086 §1, 1117, and 1124 (without a corresponding exception in c. 11), a formally defected Catholic marrying an unbaptized first cousin civilly was exempt from canonical form (c. 1117) and disparity of cult (c. 1086 §1) while remaining bound by c. 11 and fourth-degree consanguinity (c. 1091 §2).',
    afterSummary:
      'Omnium in mentem excised the formal-defection clause from cc. 1086 §1, 1117, and 1124, restoring uniform subjection under c. 11 (`huntDefectionAsymmetry .v2009_omniumInMentem = []`).',
    latinQuote:
      'Auferenda proinde decernimus in eodem Codice verba: "neque actu formali ab ea defecerit" canonis 1117, "nec actu formali ab ea defecerit" canonis 1086 § 1, et "quaeque nec ab ea actu formali defecerit" canonis 1124.',
    latinRef: 'Omnium in mentem (26 October 2009), Arts. 3–5',
    theorems: [
      { name: 'calibrationB_rediscovers_pre2009_defection_asymmetry', module: 'CrossCodeHunter' },
      { name: 'calibrationB_omniumInMentem2009_eliminates_all_asymmetries', module: 'CrossCodeHunter' },
      { name: 'calibrationB_post2009_c11_c1117_coherence', module: 'CrossCodeHunter' },
    ],
    leanEvalBefore: `import CanonLaw.CrossCodeHunter
open CanonLaw.CrossCodeHunter

#eval (huntDefectionAsymmetry .v1983_original).length
-- ⇒ 12`,
    leanEvalAfter: `import CanonLaw.CrossCodeHunter
open CanonLaw.CrossCodeHunter

#eval (huntDefectionAsymmetry .v2009_omniumInMentem).length
-- ⇒ 0`,
  },
  {
    id: 'expedit_ut_iura_2023',
    title: 'Suspensive Recourse Deadline for Dismissed Religious',
    promulgation: 'Expedit ut iura (2 April 2023)',
    canons: 'CIC c. 700; CCEO c. 501 §2; CIC c. 1737 §2',
    beforeLabel: 'Pre-amendment text (CIC c. 700 ten-day deadline)',
    afterLabel: 'Post-amendment text (Expedit ut iura thirty-day deadline in both Codes)',
    beforeStatus: 'Days 11–15 uniquely time-barred',
    afterStatus: 'Equalized at 30 days',
    beforeSummary:
      'Prior to May 7, 2023, a dismissed Latin religious had 10 days (CIC c. 700) to lodge suspensive recourse, whereas an Eastern religious had 15 days (CCEO c. 501 §2) and general administrative recourse granted 15 useful days (CIC c. 1737 §2), leaving days 11 through 15 uniquely time-barred for Latin religious.',
    afterSummary:
      'Expedit ut iura Art. 1 amended CIC c. 700 (10 to 30 days) and Art. 2 amended CCEO c. 501 §2 (15 to 30 days), eliminating the historical gap between religious institutes in the two Codes while leaving the intra-code 30-day versus 15-day difference with CIC c. 1737 §2 examined under Current Law.',
    latinQuote:
      'Art. 1: In can. 700 CIC verba "decem dierum" substituuntur verbis "triginta dierum"... Art. 2: In can. 501 § 2 CCEO verba "quindecim dierum" substituuntur verbis "triginta dierum".',
    latinRef: 'Expedit ut iura (2 April 2023), Arts. 1–2',
    theorems: [
      { name: 'calibration_pre2023_rediscovers_latin_religious_disadvantage', module: 'LacunaHunter' },
      { name: 'calibration_post2023_clears_historical_religious_window_gap', module: 'LacunaHunter' },
    ],
    leanEvalBefore: `import CanonLaw.LacunaHunter
open CanonLaw.LacunaHunter

#eval (huntLatinReligiousDisadvantage .pre2023).map (·.day)
-- ⇒ [11, 12, 13, 14, 15]`,
    leanEvalAfter: `import CanonLaw.LacunaHunter
open CanonLaw.LacunaHunter

#eval huntLatinReligiousDisadvantage .post2023_expeditUtIura
-- ⇒ []
#eval huntCrossCodeReligiousWindowGap .post2023_expeditUtIura
-- ⇒ []`,
  },
]

const CURRENT_LAW_FINDINGS: StatutoryFindingEntry[] = [
  // ── GROUP 1: CIC 1983 & CCEO 1990 DIVERGENCES ─────────────────────────────
  {
    id: 'live_conditioned_marriage',
    category: 'crossCode',
    classification: 'Cross-code divergence',
    title: 'Conditioned Marriage (Fulfilled Past or Present Condition)',
    canons: 'CIC c. 1102 §2; CCEO c. 826',
    scopeNote: 'State space: 576 canonical marriage configurations; witness `witnessConditionedMarriage`',
    latinQuote:
      'CIC c. 1102 §2: "Matrimonium sub condicione de praeterito vel de praesenti initum est validum vel non, prout id quod condicioni subest, exsistit vel non." — CCEO c. 826: "Matrimonium sub condicione valide celebrari non potest."',
    witnessSummary:
      'In `witnessConditionedMarriage`, unimpeded spouses attach a fulfilled past or present condition (`.pastOrPresentTrue`). CIC c. 1102 §2 rules the marriage valid; CCEO c. 826 rules every conditioned marriage invalid.',
    unpatchedStatus: 'Divergence (CIC valid; CCEO invalid)',
    patchedStatus: 'Harmonized',
    patchToggleLabel: 'Apply harmonization amendment (.harmonizeConditionsToCCEO826)',
    patchEditText:
      'Align CIC c. 1102 §§1–2 with CCEO c. 826 so no marriage may be validly contracted under any condition (or symmetrically align CCEO c. 826 with CIC c. 1102 §2 via `.harmonizeConditionsToCIC1102`).',
    zeroRegressionSummary:
      'Verified across all 81 amendment combinations: divine and natural law barriers (c. 1084 impotence, c. 1085 prior bond, c. 1091 direct and sibling consanguinity), future or unfulfilled conditions, and unconditional marriages remain invariant.',
    witnessTheorems: [{ name: 'live_conflict1_conditioned_marriage_discovered', module: 'CrossCodeHunter' }],
    patchTheorems: [
      { name: 'targeted_single_patches_resolve_their_witnesses', module: 'CrossCodeHunter' },
      { name: 'zero_regression_divine_law_invariants', module: 'CrossCodeHunter' },
    ],
    leanEvalUnpatched: `import CanonLaw.CrossCodeHunter
open CanonLaw.CrossCodeHunter

#eval (evalCICPatched .none witnessConditionedMarriage,
       evalCCEOPatched .none witnessConditionedMarriage)
-- ⇒ (CanonLaw.Validity.valid, CanonLaw.Validity.invalid)`,
    leanEvalPatched: `import CanonLaw.CrossCodeHunter
open CanonLaw.CrossCodeHunter

#eval (evalCICPatched .harmonizeConditionsToCCEO826 witnessConditionedMarriage,
       evalCCEOPatched .harmonizeConditionsToCCEO826 witnessConditionedMarriage)
-- ⇒ (CanonLaw.Validity.invalid, CanonLaw.Validity.invalid)
#eval (huntLiveCrossCodeConflictsPatched .fullHarmonizationBalanced).length
-- ⇒ 0`,
  },
  {
    id: 'live_collateral_affinity',
    category: 'crossCode',
    classification: 'Cross-code divergence',
    title: 'Second-Degree Collateral Affinity (Deceased Spouse’s Sibling)',
    canons: 'CIC c. 1092; CCEO c. 809 §1',
    scopeNote: 'State space: 576 configurations; witness `witnessCollateralAffinity`',
    latinQuote:
      'CIC c. 1092: "Affinitas in linea recta matrimonium dirimit in quolibet gradu." — CCEO c. 809 §1: "Affinitas matrimonium dirimit in quolibet gradu lineae rectae et in secundo gradu lineae collateralis."',
    witnessSummary:
      'In `witnessCollateralAffinity`, a widower marries his deceased wife’s sister (`.collateralSecondDegree`). CIC c. 1092 establishes no impediment (valid); CCEO c. 809 §1 establishes a diriment impediment (invalid absent dispensation).',
    unpatchedStatus: 'Divergence (CIC valid; CCEO invalid)',
    patchedStatus: 'Harmonized',
    patchToggleLabel: 'Apply harmonization amendment (.alignCollateralAffinityToCIC)',
    patchEditText:
      'Align CCEO c. 809 §1 with CIC c. 1092, restricting diriment affinity to the direct line in any degree.',
    zeroRegressionSummary:
      'Direct-line affinity remains invalidating in both Codes (`zero_regression_shared_invariants_and_clean_marriage`) and all divine-law invariants remain preserved.',
    witnessTheorems: [{ name: 'live_conflict2_collateral_affinity_discovered', module: 'CrossCodeHunter' }],
    patchTheorems: [
      { name: 'targeted_single_patches_resolve_their_witnesses', module: 'CrossCodeHunter' },
      { name: 'zero_regression_shared_invariants_and_clean_marriage', module: 'CrossCodeHunter' },
    ],
    leanEvalUnpatched: `import CanonLaw.CrossCodeHunter
open CanonLaw.CrossCodeHunter

#eval (evalCICPatched .none witnessCollateralAffinity,
       evalCCEOPatched .none witnessCollateralAffinity)
-- ⇒ (CanonLaw.Validity.valid, CanonLaw.Validity.invalid)`,
    leanEvalPatched: `import CanonLaw.CrossCodeHunter
open CanonLaw.CrossCodeHunter

#eval (evalCICPatched .alignCollateralAffinityToCIC witnessCollateralAffinity,
       evalCCEOPatched .alignCollateralAffinityToCIC witnessCollateralAffinity)
-- ⇒ (CanonLaw.Validity.valid, CanonLaw.Validity.valid)`,
  },
  {
    id: 'live_spiritual_relationship',
    category: 'crossCode',
    classification: 'Cross-code divergence',
    title: 'Spiritual Relationship Arising from Baptismal Sponsorship',
    canons: 'CIC 1983 (abrogated); CCEO c. 811 §1',
    scopeNote: 'State space: 576 configurations; witness `witnessSpiritualRelationship`',
    latinQuote:
      'CCEO c. 811 §1: "Ex baptismo oritur inter patrinum et baptizatum eiusque parentes cognatio spiritualis, quae matrimonium dirimit." (Abrogated in the 1983 Latin Code.)',
    witnessSummary:
      'In `witnessSpiritualRelationship`, a baptismal sponsor marries the baptized person or a parent (`hasSpiritualRelationship := true`). Valid under CIC 1983; diriment impediment under CCEO c. 811 §1.',
    unpatchedStatus: 'Divergence (CIC valid; CCEO invalid)',
    patchedStatus: 'Harmonized',
    patchToggleLabel: 'Apply harmonization amendment (.alignSpiritualRelationshipToCIC)',
    patchEditText:
      'Align CCEO c. 811 §1 with CIC 1983 by abrogating spiritual relationship as a universal diriment impediment (or establishing uniform scope across both Codes).',
    zeroRegressionSummary:
      'All divine-law and shared ecclesiastical impediments remain invariant (`zero_regression_divine_law_invariants`).',
    witnessTheorems: [{ name: 'live_conflict3_spiritual_relationship_discovered', module: 'CrossCodeHunter' }],
    patchTheorems: [
      { name: 'targeted_single_patches_resolve_their_witnesses', module: 'CrossCodeHunter' },
      { name: 'zero_regression_divine_law_invariants', module: 'CrossCodeHunter' },
    ],
    leanEvalUnpatched: `import CanonLaw.CrossCodeHunter
open CanonLaw.CrossCodeHunter

#eval (evalCICPatched .none witnessSpiritualRelationship,
       evalCCEOPatched .none witnessSpiritualRelationship)
-- ⇒ (CanonLaw.Validity.valid, CanonLaw.Validity.invalid)`,
    leanEvalPatched: `import CanonLaw.CrossCodeHunter
open CanonLaw.CrossCodeHunter

#eval (evalCICPatched .alignSpiritualRelationshipToCIC witnessSpiritualRelationship,
       evalCCEOPatched .alignSpiritualRelationshipToCIC witnessSpiritualRelationship)
-- ⇒ (CanonLaw.Validity.valid, CanonLaw.Validity.valid)`,
  },
  {
    id: 'live_abduction_gender',
    category: 'crossCode',
    classification: 'Cross-code divergence',
    title: 'Abduction Impediment Gender Scope (mulierem raptam vs. personam abductam)',
    canons: 'CIC c. 1089; CCEO c. 806',
    scopeNote: 'State space: 576 configurations; witness `witnessAbductionGenderScope`',
    latinQuote:
      'CIC c. 1089: "Inter virum et mulierem raptam vel saltem detentam..." — CCEO c. 806: "Cum persona abducta vel saltem retenta intuitu matrimonii cum ea celebrandi matrimonium valide celebrari non potest..."',
    witnessSummary:
      'In `witnessAbductionGenderScope`, a woman abducts or detains a man intending marriage (`abduction := .womanAbductsMan`). The literal Latin text of CIC c. 1089 specifies only an abducted woman (mulierem raptam), whereas CCEO c. 806 protects any abducted person (personam abductam).',
    unpatchedStatus: 'Divergence (CIC valid; CCEO invalid)',
    patchedStatus: 'Harmonized',
    patchToggleLabel: 'Apply harmonization amendment (.makeAbductionGenderNeutral)',
    patchEditText:
      'Amend CIC c. 1089 from "mulierem raptam" to "personam abductam" (matching CCEO c. 806), closing the textual asymmetry while retaining full protection for abducted women.',
    zeroRegressionSummary:
      'Abduction of a woman remains strictly invalidating (`zero_regression_shared_invariants_and_clean_marriage`), and the complete harmonization package yields `huntLiveCrossCodeConflictsPatched .fullHarmonizationBalanced = []`.',
    witnessTheorems: [{ name: 'live_conflict4_abduction_gender_discovered', module: 'CrossCodeHunter' }],
    patchTheorems: [
      { name: 'targeted_single_patches_resolve_their_witnesses', module: 'CrossCodeHunter' },
      { name: 'flagship_patches_eliminate_all_conflicts', module: 'CrossCodeHunter' },
    ],
    leanEvalUnpatched: `import CanonLaw.CrossCodeHunter
open CanonLaw.CrossCodeHunter

#eval (evalCICPatched .none witnessAbductionGenderScope,
       evalCCEOPatched .none witnessAbductionGenderScope)
-- ⇒ (CanonLaw.Validity.valid, CanonLaw.Validity.invalid)`,
    leanEvalPatched: `import CanonLaw.CrossCodeHunter
open CanonLaw.CrossCodeHunter

#eval (evalCICPatched .makeAbductionGenderNeutral witnessAbductionGenderScope,
       evalCCEOPatched .makeAbductionGenderNeutral witnessAbductionGenderScope)
-- ⇒ (CanonLaw.Validity.invalid, CanonLaw.Validity.invalid)
#eval (huntLiveCrossCodeConflictsPatched .fullHarmonizationToCCEO).length
-- ⇒ 0`,
  },
  {
    id: 'eastern_zero_latae_sententiae',
    category: 'crossCode',
    classification: 'Cross-code divergence',
    title: 'Penal Architecture: Automatic Latae Sententiae Excommunication vs. Universal Ferendae Sententiae',
    canons: 'CIC 2021 cc. 1314, 1364 §1, 1382 §1, 1386 §1, 1387, 1397 §2; CCEO cc. 1408, 1436, 1442, 1450 §2, 1456 §1, 1459 §1',
    scopeNote: 'All 5 shared grave delicts (`huntPenalDivergences` = 5)',
    latinQuote:
      'CCEO c. 1408: "Poena reum non obligat nisi postquam sententia vel decreto irrogata est, salvo iure Romani Pontificis vel Concilii Oecumenici aliter statuendi." — CIC 2021 c. 1314: "...est autem latae sententiae, ita ut in eam incurratur ipso facto commissi delicti..."',
    witnessSummary:
      'Across all five shared grave delicts (heresy/apostasy/schism, procured abortion, direct seal violation, episcopal consecration without mandate, and Eucharistic desecration), a Latin offender incurs excommunication automatically before any sentence (`cicPenalAutomatic d false = true`), whereas CCEO c. 1408 abolished all latae sententiae penalties (`cceoPenalAutomatic d false = false`).',
    unpatchedStatus: 'Divergence (CIC automatic; CCEO none)',
    patchedStatus: 'Post-sentence convergence',
    patchToggleLabel: 'Compare after formal judicial sentence or decree (sentenceOrDecreeIssued := true)',
    patchEditText:
      'Once a competent judge or hierarch imposes the penalty by judicial sentence or administrative decree, both the Latin Code and the Eastern Code uniformly bind the offender (`same_delict_automatic_for_latin_not_for_eastern`).',
    zeroRegressionSummary:
      'Universal Eastern invariant `cceo_never_imposes_latae_sententiae` holds across all five shared grave delicts, even following the 2023 penal revisions (*Vocare Peccatores*).',
    witnessTheorems: [
      { name: 'cceo_never_imposes_latae_sententiae', module: 'EasternCodeDivergences' },
      { name: 'same_delict_automatic_for_latin_not_for_eastern', module: 'EasternCodeDivergences' },
    ],
    patchTheorems: [
      { name: 'huntStructuralCrossCodeDivergences_exact_counts', module: 'EasternCodeDivergences' },
    ],
    leanEvalUnpatched: `import CanonLaw.EasternCodeDivergences
open CanonLaw.EasternCodeDivergences

#eval (cicPenalAutomatic .procuredAbortion false, cceoPenalAutomatic .procuredAbortion false)
-- ⇒ (true, false)
#eval huntPenalDivergences.length
-- ⇒ 5`,
    leanEvalPatched: `import CanonLaw.EasternCodeDivergences
open CanonLaw.EasternCodeDivergences

#eval (cicPenalAutomatic .procuredAbortion true, cceoPenalAutomatic .procuredAbortion true)
-- ⇒ (true, true)`,
  },
  {
    id: 'eastern_presbyter_chrismation',
    category: 'crossCode',
    classification: 'Cross-code divergence',
    title: 'Sacraments of Initiation: Presbyter as Ordinary Minister of Infant Chrismation',
    canons: 'CIC cc. 882–883; CCEO cc. 694–696',
    scopeNote: 'Exhaustive 32-state Chrismation sweep (`huntChrismationDivergences` = 2)',
    latinQuote:
      'CCEO c. 694: "Secundum traditionem Ecclesiarum orientalium chrismatio sancti myri administratur a presbytero sive una cum baptismo sive separatim." — CCEO c. 696 §1: "Omnes presbyteri Ecclesiarum orientalium hoc sacramentum valide administrare possunt... omnibus christifidelibus cuiusvis Ecclesiae sui iuris etiam Ecclesiae latinae."',
    witnessSummary:
      'Outside danger of death and without special episcopal delegation, a presbyter administering Confirmation/Chrismation jointly with infant Baptism acts validly and licitly within his Church sui iuris under CCEO cc. 694–695 (and validly yet illicitly across Churches under CCEO c. 696 §§1, 3), whereas a Latin presbyter acts invalidly under CIC c. 882.',
    unpatchedStatus: 'Divergence (CIC invalid; CCEO valid)',
    patchedStatus: 'Danger-of-death & bishop parity',
    patchToggleLabel: 'Inspect danger-of-death & episcopal parity boundary (CIC c. 883 n. 3°)',
    patchEditText:
      'In danger of death (CIC c. 883 n. 3° ↔ CCEO cc. 694–696) or whenever a bishop is the minister, both Codes converge identically on `validLicit` (`chrismation_danger_of_death_parity`, `chrismation_bishop_parity`).',
    zeroRegressionSummary:
      'Proved in `chrismation_divergences_never_in_danger_or_by_bishop`: every divergence in the 32-state sweep occurs strictly for a presbyter acting outside danger of death without special faculty.',
    witnessTheorems: [
      { name: 'priest_infant_chrismation_valid_in_cceo_invalid_in_cic', module: 'EasternCodeDivergences' },
      { name: 'eastern_priest_chrismating_other_rite_infant_valid_yet_illicit', module: 'EasternCodeDivergences' },
    ],
    patchTheorems: [
      { name: 'chrismation_danger_of_death_parity', module: 'EasternCodeDivergences' },
      { name: 'chrismation_divergences_never_in_danger_or_by_bishop', module: 'EasternCodeDivergences' },
    ],
    leanEvalUnpatched: `import CanonLaw.EasternCodeDivergences
open CanonLaw.EasternCodeDivergences

#eval (evalCICConfirmation ⟨.presbyter, .infantAtBaptism, false, false, true⟩,
       evalCCEOChrismation ⟨.presbyter, .infantAtBaptism, false, false, true⟩)
-- ⇒ ({ validity := CanonLaw.Validity.invalid, liceity := CanonLaw.Liceity.illicit }, { validity := CanonLaw.Validity.valid, liceity := CanonLaw.Liceity.licit })`,
    leanEvalPatched: `import CanonLaw.EasternCodeDivergences
open CanonLaw.EasternCodeDivergences

#eval (evalCICConfirmation ⟨.presbyter, .infantAtBaptism, true, false, true⟩,
       evalCCEOChrismation ⟨.presbyter, .infantAtBaptism, true, false, true⟩)
-- ⇒ ({ validity := CanonLaw.Validity.valid, liceity := CanonLaw.Liceity.licit }, { validity := CanonLaw.Validity.valid, liceity := CanonLaw.Liceity.licit })`,
  },
  {
    id: 'eastern_married_priesthood',
    category: 'crossCode',
    classification: 'Cross-code divergence',
    title: 'Clerical Celibacy & Married Priesthood vs. Universal Episcopal Celibacy',
    canons: 'CIC cc. 277 §1, 378 §1, 1042 n. 1°; CCEO cc. 180 n. 3°, 373, 758 §3',
    scopeNote: 'Exhaustive 16-state ordination sweep (`huntOrdinationDivergences` = 3)',
    latinQuote:
      'CCEO c. 373: "...item status clericorum matrimonio iunctorum praxi Ecclesiae primaevae et Ecclesiarum orientalium per saecula sancitus in honore habendus est." — CCEO c. 180 n. 3°: "Ut quis idoneus ad episcopatum habeatur, requiritur, ut sit: ... 3° vinculo matrimonii non ligatus."',
    witnessSummary:
      'In CIC c. 1042 n. 1°, a married man faces a simple impediment to transitional diaconate and presbyteral ordination (with an express exception only for the permanent diaconate), whereas CCEO cc. 373 and 758 §3 permit married men to be ordained to the diaconate and presbyterate according to the particular law of their Church sui iuris.',
    unpatchedStatus: 'Divergence (CIC barred; CCEO permitted)',
    patchedStatus: 'Universal episcopal celibacy',
    patchToggleLabel: 'Inspect shared universal invariant: episcopal celibacy (CCEO c. 180 n. 3°)',
    patchEditText:
      'Both Codes universally admit married men to the permanent diaconate (when permitted by Eastern particular law) and strictly reserve the episcopate to celibates (`episcopate_celibacy_invariant_in_both_codes`).',
    zeroRegressionSummary:
      'Proved in `ordination_divergences_never_include_episcopate`: zero divergence ever arises for episcopal ordination across all 16 marital-state and particular-law combinations.',
    witnessTheorems: [
      { name: 'married_man_presbyterate_divergence', module: 'EasternCodeDivergences' },
      { name: 'married_man_permanent_diaconate_parity', module: 'EasternCodeDivergences' },
    ],
    patchTheorems: [
      { name: 'episcopate_celibacy_invariant_in_both_codes', module: 'EasternCodeDivergences' },
      { name: 'ordination_divergences_never_include_episcopate', module: 'EasternCodeDivergences' },
    ],
    leanEvalUnpatched: `import CanonLaw.EasternCodeDivergences
open CanonLaw.EasternCodeDivergences

#eval (cicAllowsOrdinationByMaritalState ⟨.married, .presbyterate, true⟩,
       cceoAllowsOrdinationByMaritalState ⟨.married, .presbyterate, true⟩)
-- ⇒ (false, true)`,
    leanEvalPatched: `import CanonLaw.EasternCodeDivergences
open CanonLaw.EasternCodeDivergences

#eval (cicAllowsOrdinationByMaritalState ⟨.married, .episcopate, true⟩,
       cceoAllowsOrdinationByMaritalState ⟨.married, .episcopate, true⟩)
-- ⇒ (false, false)`,
  },
  {
    id: 'eastern_patriarchal_synod',
    category: 'crossCode',
    classification: 'Cross-code divergence',
    title: 'Supra-Diocesan Governance: Patriarchal Synod vs. Latin Episcopal Conference',
    canons: 'CIC cc. 331, 377 §1, 455 §§1–2; CCEO cc. 43, 63, 76, 110 §§1–2, 181 §§1–2',
    scopeNote: 'Exhaustive 8-action governance sweep (`huntGovernanceDivergences` = 4)',
    latinQuote:
      'CCEO c. 110 §1: "Synodo Episcoporum Ecclesiae patriarchalis exclusive competit leges ferre pro tota Ecclesia patriarchali..." — CCEO c. 181 §1: "Episcopi intra fines territorii Ecclesiae patriarchalis... nominantur per electionem canonicam..."',
    witnessSummary:
      'The Synod of Bishops of an Eastern Patriarchal Church holds four powers absent from a Latin Episcopal Conference: electing its Patriarch (c. 63), electing bishops within patriarchal territory (c. 181 §1), promulgating general laws directly (c. 110 §1), and acting as a superior tribunal (c. 110 §2). A Latin Episcopal Conference requires a two-thirds vote plus Apostolic See recognitio (c. 455 §2) and cannot elect bishops (c. 377 §1).',
    unpatchedStatus: '4 competence divergences',
    patchedStatus: 'Shared papal primacy & diaspora rule',
    patchToggleLabel: 'Inspect shared invariants: papal primacy (c. 43 / c. 331) & diaspora bishops',
    patchEditText:
      'Both Codes uphold the Roman Pontiff’s supreme, full, immediate, universal ordinary power and mandatory ecclesiastical communion (CCEO cc. 43, 76 ↔ CIC c. 331), and reserve episcopal appointment outside patriarchal territory / diaspora to the Pope (CCEO c. 181 §2 ↔ CIC c. 377 §1).',
    zeroRegressionSummary:
      'Proved in `epConference_competence_subset_patriarchalSynod`, `diaspora_bishops_appointed_by_pope_in_both_codes`, and `both_codes_require_papal_communion_and_primacy`.',
    witnessTheorems: [
      { name: 'patriarchal_synod_vs_episcopal_conference_competence', module: 'EasternCodeDivergences' },
      { name: 'epConference_competence_subset_patriarchalSynod', module: 'EasternCodeDivergences' },
    ],
    patchTheorems: [
      { name: 'diaspora_bishops_appointed_by_pope_in_both_codes', module: 'EasternCodeDivergences' },
      { name: 'both_codes_require_papal_communion_and_primacy', module: 'EasternCodeDivergences' },
    ],
    leanEvalUnpatched: `import CanonLaw.EasternCodeDivergences
open CanonLaw.EasternCodeDivergences

#eval (latinEpiscopalConferenceCompetent .electBishopInsideTerritory,
       patriarchalSynodCompetent .electBishopInsideTerritory)
-- ⇒ (false, true)
#eval huntStructuralCrossCodeDivergences.length
-- ⇒ 14`,
    leanEvalPatched: `import CanonLaw.EasternCodeDivergences
open CanonLaw.EasternCodeDivergences

#eval (latinEpiscopalConferenceCompetent .electBishopOutsideTerritory,
       patriarchalSynodCompetent .electBishopOutsideTerritory,
       patriarchalSynodCompetent .overrideRomanPontiffPrimacy)
-- ⇒ (false, false, false)`,
  },

  // ── GROUP 2: STATUTORY LACUNAE & COMPETENCE ───────────────────────────────
  {
    id: 'live_c144_c1112_lacuna',
    category: 'lacuna',
    classification: 'Statutory lacuna',
    title: 'Omission of Lay Marriage Delegation (c. 1112) from Ecclesia Supplet Enumeration',
    canons: 'CIC Book I c. 144 §2; Book IV cc. 1111 §1, 1112 §1',
    scopeNote: 'State space: 35 pairs of act kind and supply trigger',
    latinQuote:
      'CIC c. 144 §2: "Eadem norma applicatur facultatibus de quibus in cann. 882, 883, 966, et 1111, § 1."',
    witnessSummary:
      'Across all four c. 144 triggers (`commonErrorOfFact`, `commonErrorOfLaw`, `positiveProbableDoubtOfLaw`, `positiveProbableDoubtOfFact`), clerical marriage delegation under c. 1111 §1 is supplied by c. 144 §2, whereas lay delegation under c. 1112 §1 is omitted from the literal enumeration.',
    unpatchedStatus: 'Unresolved lacuna',
    patchedStatus: 'Resolved',
    patchToggleLabel: 'Apply statutory amendment (addCan1112ToCan144_2)',
    patchEditText:
      'Amend CIC c. 144 §2 to include c. 1112 §1 explicitly: "de quibus in cann. 882, 883, 966, 1111, § 1, et 1112, § 1".',
    zeroRegressionSummary:
      'Reduces `huntCan144LacunaePatched` to `[]` while preserving non-supply of judicial power (`c144_patchedSupplies ... .judicialPowerAct _ = false`) and requiring a statutory c. 144 trigger (`patch1_clears_can144_lacuna_zero_regressions`).',
    witnessTheorems: [
      { name: 'hunter1_discovers_can1112_lay_delegation_lacuna', module: 'LacunaHunter' },
      { name: 'hunter1_cleric_supplied_while_lay_witness_omitted', module: 'LacunaHunter' },
    ],
    patchTheorems: [
      { name: 'patch1_clears_can144_lacuna_zero_regressions', module: 'LacunaHunter' },
    ],
    leanEvalUnpatched: `import CanonLaw.LacunaHunter
open CanonLaw.LacunaHunter

#eval (huntCan144Lacunae).length
-- ⇒ 4
#eval (c144_literalSupplies .clericMarriageDelegationCan1111 .commonErrorOfFact,
       c144_literalSupplies .layMarriageDelegationCan1112 .commonErrorOfFact)
-- ⇒ (true, false)`,
    leanEvalPatched: `import CanonLaw.LacunaHunter
open CanonLaw.LacunaHunter

#eval (huntCan144LacunaePatched { unpatched2026 with addCan1112ToCan144_2 := true }).length
-- ⇒ 0
#eval c144_patchedSupplies { unpatched2026 with addCan1112ToCan144_2 := true } .judicialPowerAct .commonErrorOfFact
-- ⇒ false`,
  },
  {
    id: 'live_sede_vacante_brevior',
    category: 'lacuna',
    classification: 'Statutory lacuna',
    title: 'Local Competence Deadlock for Processus Brevior During Sede Vacante',
    canons: 'CIC Book II cc. 409, 427 §1, 428 §1; Book VII cc. 1683, 1687 §1',
    scopeNote: 'Governance transition state machine across 16 see-status and office configurations',
    latinQuote:
      'CIC c. 1687 §1: "Receptis actis, Episcopus dioecesanus... si moralem certitudinem de matrimonii nullitate adeptus fuerit, sententiam ferat."',
    witnessSummary:
      'When a diocese becomes impeded or vacant (reachable from `.occupied` via `bishopDeathOrResignation` and `electDiocesanAdmin`) without a Coadjutor Bishop or episcopal Apostolic Administrator, spouses may submit an admissible joint petition under c. 1683 yet no local authority holds competence under c. 1687 §1.',
    unpatchedStatus: 'Local competence deadlock',
    patchedStatus: 'Resolved',
    patchToggleLabel: 'Apply statutory amendment (addMetropolitanSedeVacanteBrevior)',
    patchEditText:
      'Provide subsidiary competence in CIC c. 1687 §1 granting the Metropolitan (or designated neighboring Diocesan Bishop) authority to decide processus brevior during sede vacante or sede impedita absent a Coadjutor or episcopal Apostolic Administrator.',
    zeroRegressionSummary:
      'Clears all three local deadlocks (`huntProcessusBreviorDeadlocksPatched → []`) while preserving c. 428 §1 sede vacante nihil innovetur and excluding non-episcopal Diocesan Administrators (`patch2_clears_brevior_deadlock_zero_regressions`).',
    witnessTheorems: [
      { name: 'hunter2_discovers_sede_vacante_brevior_deadlock', module: 'LacunaHunter' },
      { name: 'hunter2_reachable_prolonged_vacancy_deadlock', module: 'LacunaHunter' },
    ],
    patchTheorems: [
      { name: 'patch2_clears_brevior_deadlock_zero_regressions', module: 'LacunaHunter' },
    ],
    leanEvalUnpatched: `import CanonLaw.LacunaHunter
open CanonLaw.LacunaHunter

#eval (huntProcessusBreviorDeadlocks).length
-- ⇒ 3`,
    leanEvalPatched: `import CanonLaw.LacunaHunter
open CanonLaw.LacunaHunter

#eval (huntProcessusBreviorDeadlocksPatched { unpatched2026 with addMetropolitanSedeVacanteBrevior := true }).length
-- ⇒ 0
#eval c1687_1_canPronounceBrieferSentence .diocesanAdministrator
-- ⇒ false`,
  },

  // ── GROUP 3: TEMPORAL & CROSS-BOOK INTERACTIONS ───────────────────────────
  {
    id: 'live_c1362_mid_trial_trap',
    category: 'temporalTrap',
    classification: 'Temporal boundary',
    title: 'Mid-Trial Expiration of Criminal Prescription Under the Three-Year Suspension Cap',
    canons: '2021 CIC Book VI c. 1362 §§1–3 (Pascite Gregem Dei)',
    scopeNote: 'Temporal state machine over 90 reachable timely-filed criminal trajectories',
    latinQuote:
      '2021 CIC c. 1362 §3: "Reo citato ad normam can. 1723, vel eidem notificata procedura de qua in can. 1720 n. 1, praescriptio actionis criminalis suspenditur per tres annos; quo termino elapso... rursus currit tempus."',
    witnessSummary:
      'Because c. 1362 §3 caps procedural suspension upon citation at three years—after which prescription resumes running—a timely-filed penal trial and appeal exceeding the remaining base window plus three years expires before definitive sentence across all three statutory windows (3-year, 7-year, and 20-year c. 1398 §1 absent DDF derogation).',
    unpatchedStatus: 'Mid-trial expiry reachable',
    patchedStatus: 'Resolved',
    patchToggleLabel: 'Apply statutory amendment (PatchTollingUntilDefinitiveSentence)',
    patchEditText:
      'Amend c. 1362 §3 so timely judicial citation or extrajudicial notification tolls prescription continuously until definitive sentence, resuming only upon three years of unexcused tribunal inactivity.',
    zeroRegressionSummary:
      'Proved for all timely active trials of arbitrary duration (`patch_eliminates_all_active_trial_expiry_traps`), while untimely filings remain barred (`untimely_filing_still_prescribed_under_patch`) and abandoned proceedings still prescribe (`abandoned_tribunal_inactivity_still_prescribes_under_patch`).',
    witnessTheorems: [
      { name: 'live_2026_mid_trial_expiry_traps_discovered', module: 'AmendmentAuditor' },
      { name: 'concrete_mid_trial_expiry_witnesses', module: 'AmendmentAuditor' },
    ],
    patchTheorems: [
      { name: 'patch_eliminates_all_grid_expiry_traps', module: 'AmendmentAuditor' },
      { name: 'untimely_filing_still_prescribed_under_patch', module: 'AmendmentAuditor' },
    ],
    leanEvalUnpatched: `import CanonLaw.AmendmentAuditor
open CanonLaw.AmendmentAuditor

#eval (huntMidTrialExpiryTraps).length
-- ⇒ 17`,
    leanEvalPatched: `import CanonLaw.AmendmentAuditor
open CanonLaw.AmendmentAuditor

#eval (huntMidTrialExpiryTrapsPatched).length
-- ⇒ 0`,
  },
  {
    id: 'live_dismissed_cleric_celibacy',
    category: 'temporalTrap',
    classification: 'Cross-book interaction',
    title: 'Loss of the Clerical State Without Dispensation from Celibacy',
    canons: 'CIC Book II cc. 290, 291, 292; Book IV c. 1087',
    scopeNote: 'Exhaustive 16-state clerical-status and ordination grid',
    latinQuote:
      'CIC c. 291: "Praeter casus de quibus in can. 290, n. 1, amissio status clericalis non secumfert dispensationem ab obligatione caelibatus, quae ab uno Romano Pontifice conceditur."',
    witnessSummary:
      'A validly ordained cleric dismissed penally (c. 290 n. 2°) or by rescript (c. 290 n. 3°) without a separate papal dispensation from celibacy loses all clerical rights and status under Book II c. 292 while still contracting an invalid marriage under Book IV c. 1087.',
    unpatchedStatus: 'Unresolved celibacy barrier',
    patchedStatus: 'Dispensed (indelibility preserved)',
    patchToggleLabel: 'Apply papal celibacy dispensation (c. 291)',
    patchEditText:
      'Grant the separate Roman Pontiff dispensation from celibacy under c. 291 (or require explicit written canonical notice on dismissal decrees that c. 1087 continues to bind).',
    zeroRegressionSummary:
      'Proved in `papal_celibacy_dispensation_resolves_trap_preserving_indelibility`: papal celibacy dispensation removes the c. 1087 matrimonial impediment (`c1087_canValidlyMarry = true`) while preserving ontological indelibility of valid ordination (`c290_hasValidSacredOrder = true`).',
    witnessTheorems: [
      { name: 'hunterA_dismissed_cleric_celibacy_trap_exact', module: 'AmendmentAuditor' },
      { name: 'c290_invalid_ordination_not_a_trap', module: 'AmendmentAuditor' },
    ],
    patchTheorems: [
      { name: 'papal_celibacy_dispensation_resolves_trap_preserving_indelibility', module: 'AmendmentAuditor' },
    ],
    leanEvalUnpatched: `import CanonLaw.AmendmentAuditor
open CanonLaw.AmendmentAuditor

#eval (huntDismissedClericCelibacyTraps).length
-- ⇒ 2
#eval isDismissedClericCelibacyTrap ⟨true, .penalDismissal_c290_2, false⟩
-- ⇒ true`,
    leanEvalPatched: `import CanonLaw.AmendmentAuditor
open CanonLaw.AmendmentAuditor

#eval isDismissedClericCelibacyTrap ⟨true, .penalDismissal_c290_2, true⟩
-- ⇒ false
#eval (c290_hasValidSacredOrder ⟨true, .penalDismissal_c290_2, true⟩,
       c1087_canValidlyMarry ⟨true, .penalDismissal_c290_2, true⟩)
-- ⇒ (true, true)`,
  },
  {
    id: 'live_accomplice_latae_split',
    category: 'temporalTrap',
    classification: 'Cross-book interaction',
    title: 'Divergent Latae Sententiae Liability Between Shielded Principal and Necessary Accomplice',
    canons: '2021 CIC Book VI cc. 1323, 1324 §3, 1329 §2',
    scopeNote: 'Exhaustive 144-state principal and accomplice liability matrix',
    latinQuote:
      '2021 CIC c. 1329 §2: "Poenis latae sententiae delicto adnexis subiciuntur complices qui in lege vel praecepto non nominantur, si sine eorum opera delictum patratum non esset..."',
    witnessSummary:
      'In ten configurations (for example, a minor or gravely coerced principal procuring an abortion with an adult sine qua non accomplice), the principal incurs no latae sententiae censure under c. 1323 n. 1° or c. 1324 §3 while the necessary adult accomplice incurs latae sententiae excommunication under c. 1329 §2.',
    unpatchedStatus: 'Asymmetric incurrence',
    patchedStatus: 'Boundary verified',
    patchToggleLabel: 'Inspect non-necessary / minor accomplice boundary',
    patchEditText:
      'Under c. 1329 §2, culpability and mitigating shields are evaluated personally for each participant rather than vicariously. The exact biconditional is proved in `accomplice_asymmetry_split_iff`.',
    zeroRegressionSummary:
      'Proved in `non_necessary_accomplice_never_splits` and `minor_accomplice_never_splits`: removing sine qua non necessity or lowering the accomplice’s age below 18 eliminates asymmetric latae sententiae incurrence.',
    witnessTheorems: [
      { name: 'hunterB_accomplice_asymmetry_sweep', module: 'AmendmentAuditor' },
      { name: 'coerced_or_minor_abortion_necessary_adult_accomplice_split', module: 'AmendmentAuditor' },
    ],
    patchTheorems: [
      { name: 'accomplice_asymmetry_split_iff', module: 'AmendmentAuditor' },
      { name: 'non_necessary_accomplice_never_splits', module: 'AmendmentAuditor' },
    ],
    leanEvalUnpatched: `import CanonLaw.AmendmentAuditor
open CanonLaw.AmendmentAuditor

#eval (huntAccompliceAsymmetrySplits).length
-- ⇒ 10`,
    leanEvalPatched: `import CanonLaw.AmendmentAuditor
open CanonLaw.AmendmentAuditor

#eval isPrincipalShieldedAccompliceExcommunicated
  { delict := .procuredAbortion_c1397_2
    principal := { age := 17, underGraveFear := false }
    accomplice := { age := 30, underGraveFear := false }
    accompliceNecessary := false }
-- ⇒ false`,
  },

  // ── GROUP 4: THRESHOLD & RECOURSE ASYMMETRIES ─────────────────────────────
  {
    id: 'live_recourse_30_vs_15',
    category: 'asymmetry',
    classification: 'Statutory asymmetry',
    title: 'Administrative Recourse Deadlines (CIC c. 700 vs. c. 1737 §2) and CCEO Judicial Option',
    canons: '2023 CIC c. 700; CIC c. 1737 §2; CCEO c. 501 §2',
    scopeNote: 'Day-by-day recourse window evaluation across days 1 through 35',
    latinQuote:
      'CIC c. 700 (2023 Expedit ut iura): thirty days for suspensive recourse without prior remonstratio — vs. CIC c. 1737 §2: "intra peremptorium terminum quindecim dierum utilium" (fifteen useful days for pastor removal or extrajudicial penal decrees).',
    witnessSummary:
      'While Expedit ut iura equalized CIC c. 700 and CCEO c. 501 §2 at 30 days, general hierarchical recourse under CIC c. 1737 §2 remained 15 useful days (diverging across days 16 through 30), and CCEO c. 501 §2 retains an optional judicial process absent from CIC c. 700.',
    unpatchedStatus: 'Deadline asymmetry (Days 16–30)',
    patchedStatus: 'Aligned',
    patchToggleLabel: 'Apply statutory amendment (alignGeneralRecourseToThirtyDays)',
    patchEditText:
      'Align CIC c. 1737 §2 from 15 useful days to 30 useful days for severe administrative decrees, matching the 30-day standard introduced by Expedit ut iura.',
    zeroRegressionSummary:
      'Clears all 15 asymmetric days (`huntDismissalVsGeneralRecourseAsymmetryPatched → []`) while preserving c. 1732 non-appealability of decrees of the Roman Pontiff or an Ecumenical Council (`patch4_clears_recourse_gap_zero_regressions`).',
    witnessTheorems: [
      { name: 'live2026_post2023_general_recourse_asymmetry', module: 'LacunaHunter' },
      { name: 'live2026_cceo501_judicial_option_absent_in_cic700', module: 'LacunaHunter' },
    ],
    patchTheorems: [
      { name: 'patch4_clears_recourse_gap_zero_regressions', module: 'LacunaHunter' },
    ],
    leanEvalUnpatched: `import CanonLaw.LacunaHunter
open CanonLaw.LacunaHunter

#eval (huntDismissalVsGeneralRecourseAsymmetry .post2023_expeditUtIura).length
-- ⇒ 15
#eval (cic700_allowsJudicialElection, cceo501_allowsJudicialElection)
-- ⇒ (false, true)`,
    leanEvalPatched: `import CanonLaw.LacunaHunter
open CanonLaw.LacunaHunter

#eval (huntDismissalVsGeneralRecourseAsymmetryPatched { unpatched2026 with alignGeneralRecourseToThirtyDays := true } .post2023_expeditUtIura).length
-- ⇒ 0
#eval cic1732_allowsRecourseAgainstSupremeAuthority
-- ⇒ false`,
  },
  {
    id: 'live_age_threshold_sweep',
    category: 'asymmetry',
    classification: 'Statutory asymmetry',
    title: 'Cross-Book Age Thresholds: Matrimonial Capacity Without Penal Liability at Ages 14–15',
    canons: 'CIC cc. 97, 1083 §1, 1323 n. 1°, 1324 §3, 1478 §3',
    scopeNote: 'Exhaustive threshold sweep across sexes and ages 0 through 25',
    latinQuote:
      'CIC c. 1083 §1: "Vir ante decimum sextum aetatis annum completum, mulier ante decimum quartum item completum, matrimonium validum inire non possunt." — c. 1323 n. 1°: "qui decimum sextum aetatis annum nondum explevit".',
    witnessSummary:
      'Evaluating all 52 (sex, age) pairs isolates sex-asymmetric marriage capacity at ages 14 and 15 (`[14, 15]`), where a female may validly contract marriage (c. 1083 §1) and stand independently in a marriage trial (c. 1478 §3) while remaining wholly exempt from Book VI penal sanctions (c. 1323 n. 1°).',
    unpatchedStatus: 'Threshold asymmetry (Ages 14–15)',
    patchedStatus: 'Aligned',
    patchToggleLabel: 'Apply statutory amendment (equalizeMarriageAgeToSixteen)',
    patchEditText:
      'Amend CIC c. 1083 §1 to establish 16 completed years as the universal minimum age for valid marriage for both men and women, aligning with c. 1323 n. 1°.',
    zeroRegressionSummary:
      'Clears both `huntSexAsymmetricMarriageAgesPatched` and `huntMarriageCapableYetPenallyImmunePatched` to `[]` while keeping c. 1323 n. 1° under-16 penal exemption intact (`patch3_clears_age_asymmetries_zero_regressions`).',
    witnessTheorems: [
      { name: 'hunter3_sex_asymmetry_exact', module: 'LacunaHunter' },
      { name: 'hunter3_female_14_15_marries_litigates_yet_penally_immune', module: 'LacunaHunter' },
    ],
    patchTheorems: [
      { name: 'patch3_clears_age_asymmetries_zero_regressions', module: 'LacunaHunter' },
    ],
    leanEvalUnpatched: `import CanonLaw.LacunaHunter
open CanonLaw.LacunaHunter

#eval huntSexAsymmetricMarriageAges
-- ⇒ [14, 15]
#eval huntMarriageCapableYetPenallyImmune
-- ⇒ [(CanonLaw.Sex.female, 14), (CanonLaw.Sex.female, 15)]`,
    leanEvalPatched: `import CanonLaw.LacunaHunter
open CanonLaw.LacunaHunter

#eval huntSexAsymmetricMarriageAgesPatched { unpatched2026 with equalizeMarriageAgeToSixteen := true }
-- ⇒ []
#eval huntMarriageCapableYetPenallyImmunePatched { unpatched2026 with equalizeMarriageAgeToSixteen := true }
-- ⇒ []`,
  },
  {
    id: 'live_omnia_parata_inversion',
    category: 'asymmetry',
    classification: 'Statutory asymmetry',
    title: 'Dispensation Scope Inversion in Urgent Omnia Parata Cases',
    canons: 'CIC Book IV cc. 1078 §2, 1079 §1, 1080 §1, 1087, 1088, 1090',
    scopeNote: 'Exhaustive 484-tuple dispensation matrix across authorities, contexts, and impediments',
    latinQuote:
      'CIC c. 1080 §1: "...Ordinarius loci et... possunt dispensare ab omnibus impedimentis iuris ecclesiastici, iis exceptis de quibus in can. 1078, § 2, n. 1."',
    witnessSummary:
      'Because c. 1080 §1 excludes only c. 1078 §2 n. 1° (sacred orders and pontifical vows), in urgent omnia parata circumstances a Local Ordinary may dispense public crimen (c. 1090, reserved to the Apostolic See under c. 1078 §2 n. 2°) yet cannot dispense diaconate (c. 1087) or pontifical vow (c. 1088)—whereas in danger of death (c. 1079 §1) he dispenses all three.',
    unpatchedStatus: 'Scope inversion',
    patchedStatus: 'Aligned',
    patchToggleLabel: 'Apply statutory amendment (alignOmniaParataExclusionsToAllCan1078_2)',
    patchEditText:
      'Amend CIC c. 1080 §1 to exclude all of c. 1078 §2 (both n. 1° and n. 2° crimen) uniformly from local omnia parata dispensation, leaving danger-of-death c. 1079 §1 unchanged.',
    zeroRegressionSummary:
      'Clears all 15 scope inversions (`huntOmniaParataReservedInversionsPatched → []`) while preserving c. 1079 §1 danger-of-death faculties, non-dispensability of presbyterate, and divine-law barriers (`patch5_clears_omnia_parata_inversion_zero_regressions`).',
    witnessTheorems: [
      { name: 'hunter4_discovers_omnia_parata_crimen_inversion', module: 'LacunaHunter' },
      { name: 'hunter4_omnia_parata_form_and_public_splits', module: 'LacunaHunter' },
    ],
    patchTheorems: [
      { name: 'patch5_clears_omnia_parata_inversion_zero_regressions', module: 'LacunaHunter' },
      { name: 'full_patch_set_clears_all_live_hunters_with_zero_regressions', module: 'LacunaHunter' },
    ],
    leanEvalUnpatched: `import CanonLaw.LacunaHunter
open CanonLaw.LacunaHunter

#eval (huntOmniaParataReservedInversions).length
-- ⇒ 15
#eval (c1080_omniaParataCanDispense .localOrdinary true (.crimeCan1090 false),
       c1080_omniaParataCanDispense .localOrdinary true (.diaconateCan1087 false))
-- ⇒ (true, false)`,
    leanEvalPatched: `import CanonLaw.LacunaHunter
open CanonLaw.LacunaHunter

#eval (huntOmniaParataReservedInversionsPatched { unpatched2026 with alignOmniaParataExclusionsToAllCan1078_2 := true }).length
-- ⇒ 0
#eval c1079_dangerOfDeathCanDispense .localOrdinary true (.diaconateCan1087 false)
-- ⇒ true`,
  },
]

const RENUMBERING_TARGETS: RenumberingTarget[] = [
  {
    canon: 1364,
    topic: 'Apostasy, heresy, or schism (latae sententiae excommunication)',
    callers: [
      {
        sourceBook: 'Book III',
        sourceCanon: 'c. 750 §1',
        targetCanon: 'c. 1364 §1',
        intendedTopic: 'heresyApostasySchism',
        label: 'Book III c. 750 §1 → Book VI c. 1364 §1 (heresy)',
      },
    ],
  },
  {
    canon: 1376,
    topic: 'Unlawful alienation or grave maladministration of ecclesiastical goods',
    callers: [
      {
        sourceBook: 'Book V',
        sourceCanon: 'c. 1292',
        targetCanon: 'c. 1376 §1',
        intendedTopic: 'unlawfulAlienationOfGoods',
        label: 'Book V c. 1292 → 2021 Book VI c. 1376 §1 (unlawful alienation)',
      },
    ],
  },
  {
    canon: 1384,
    topic: 'Absolution of an accomplice in a sin against the 6th commandment',
    callers: [
      {
        sourceBook: 'Book IV',
        sourceCanon: 'c. 977',
        targetCanon: 'c. 1384',
        intendedTopic: 'absolutionOfAccomplice',
        label: 'Book IV c. 977 → 2021 Book VI c. 1384 (absolution of accomplice)',
      },
    ],
  },
  {
    canon: 1386,
    topic: 'Direct or indirect violation of the sacramental seal of confession',
    callers: [
      {
        sourceBook: 'Book VII',
        sourceCanon: 'c. 1550 §2 n. 2°',
        targetCanon: 'c. 1386 §1',
        intendedTopic: 'violationOfSacramentalSeal',
        label: 'Book VII c. 1550 §2 n. 2° → 2021 Book VI c. 1386 §1 (sacramental seal)',
      },
    ],
  },
  {
    canon: 1387,
    topic: 'Episcopal consecration without pontifical mandate',
    callers: [
      {
        sourceBook: 'Book IV',
        sourceCanon: 'c. 1013',
        targetCanon: 'c. 1387',
        intendedTopic: 'episcopalConsecrationWithoutMandate',
        label: 'Book IV c. 1013 → 2021 Book VI c. 1387 (consecration without mandate)',
      },
    ],
  },
  {
    canon: 1397,
    topic: 'Homicide, abduction, mutilation (§1) and procured abortion (§2)',
    callers: [
      {
        sourceBook: 'Book II',
        sourceCanon: 'c. 695 §1',
        targetCanon: 'c. 1397 §1',
        intendedTopic: 'homicideAbductionMutilation',
        label: 'c. 695 §1 → c. 1397 §1 (homicide/abduction/mutilation)',
      },
      {
        sourceBook: 'Book II',
        sourceCanon: 'c. 695 §1',
        targetCanon: 'c. 1397 §2',
        intendedTopic: 'procuredAbortion',
        label: 'c. 695 §1 → c. 1397 §2 (procured abortion)',
      },
    ],
  },
  {
    canon: 1398,
    topic: 'Clerical offense against the 6th commandment with minor or vulnerable person',
    callers: [
      {
        sourceBook: 'Book II',
        sourceCanon: 'c. 695 §1',
        targetCanon: 'c. 1398 §1',
        intendedTopic: 'clericalSixthCmdWithMinorOrVulnerable',
        label: 'c. 695 §1 nisi → c. 1398 §1 (6th commandment offense with minor/vulnerable)',
      },
    ],
  },
]

const CATEGORY_SECTIONS: { id: Exclude<AnalysisCategory, 'all'>; title: string; subtitle: string }[] = [
  {
    id: 'crossCode',
    title: 'CIC 1983 & CCEO 1990 Divergences',
    subtitle: 'Independent per-canon evaluation of matrimonial, penal, sacramental, clerical, and synodal norms across the Latin and Eastern Codes.',
  },
  {
    id: 'lacuna',
    title: 'Statutory Lacunae & Competence',
    subtitle: 'Literal statutory omissions and local jurisdictional gaps across Books I, II, IV, and VII.',
  },
  {
    id: 'temporalTrap',
    title: 'Temporal & Cross-Book Interactions',
    subtitle: 'Multi-step criminal prescription limits and cross-book clerical and penal interactions.',
  },
  {
    id: 'asymmetry',
    title: 'Threshold & Recourse Asymmetries',
    subtitle: 'Administrative recourse deadlines, age-threshold boundaries, and emergency dispensation scope.',
  },
]

const AUTHENTIC_INTERPRETATIONS: AuthenticInterpCard[] = [
  {
    id: 'ai1984_c917',
    date: 'July 11, 1984 (response June 26, 1984)',
    citation: 'AAS 76 (1984) 746',
    canons: 'c. 917 (saving c. 921 §2)',
    authority: 'Pontifical Commission for the Authentic Interpretation of the CIC',
    bindingForce: 'authenticPerModumLegis',
    title: 'Twice-Daily Reception of Holy Communion (iterum)',
    dubium:
      "Whether 'iterum' in c. 917 means a second time only or as many times as one participates in Mass on the same day.",
    ruling:
      'Altera tantum vice: at most a second time on the same day, within a Eucharistic celebration in which the recipient participates (saving c. 921 §2 viaticum).',
    theorems: [
      { name: 'eucharist_third_reception_illicit_without_viaticum', module: 'AuthenticInterpretations' },
      { name: 'eucharist_second_reception_requires_mass_without_viaticum', module: 'AuthenticInterpretations' },
      { name: 'eucharist_viaticum_always_licit', module: 'AuthenticInterpretations' },
    ],
    leanEval: `import CanonLaw.AuthenticInterpretations
open CanonLaw.AuthenticInterpretations

#eval (evaluateEucharistReceptionCount 2 true false,
       evaluateEucharistReceptionCount 3 true false,
       evaluateEucharistReceptionCount 3 false true)`,
  },
  {
    id: 'ai1985_c127',
    date: 'May 14, 1985 (approved July 5, 1985)',
    citation: 'AAS 77 (1985) 771',
    canons: 'c. 127 §1 & §2 n. 2°',
    authority: 'Pontifical Commission for the Authentic Interpretation of the CIC',
    bindingForce: 'authenticPerModumLegis',
    title: 'Superior Excluded from Voting or Breaking a Tie for Consent',
    dubium:
      'Whether a Superior who needs the consent of a college or group under c. 127 §1 may vote with the group, at least to break a tie.',
    ruling:
      'Negative: the Superior does not vote with the college/group and cannot cast a tie-breaking vote to manufacture valid consent; a strict majority of the voting members is required.',
    theorems: [
      { name: 'superior_cannot_break_tie_for_consent_1985', module: 'AuthenticInterpretations' },
      { name: 'superior_consent_requires_strict_member_majority', module: 'AuthenticInterpretations' },
      { name: 'superior_tie_break_contrast_pre_vs_post_1985', module: 'AuthenticInterpretations' },
    ],
    leanEval: `import CanonLaw.AuthenticInterpretations
open CanonLaw.AuthenticInterpretations

#eval (evaluateSuperiorConsentVote 4 4 true, evaluateSuperiorConsentVote 5 4 false)
-- ⇒ (CanonLaw.Validity.invalid, CanonLaw.Validity.valid)`,
  },
  {
    id: 'ai1987_c1103',
    date: 'April 23, 1987',
    citation: 'AAS 79 (1987) 1132',
    canons: 'c. 1103 (× c. 11)',
    authority: 'Pontifical Commission for the Authentic Interpretation of the CIC',
    bindingForce: 'authenticPerModumLegis',
    title: 'Force and Grave Fear Applies to Non-Catholic Marriages',
    dubium:
      'Whether the defect of matrimonial consent from force or grave fear under c. 1103 applies also to marriages of non-Catholics despite c. 11.',
    ruling:
      'Affirmative: force and grave fear under c. 1103 invalidates marriages of non-Catholics as well.',
    theorems: [{ name: 'canon1103_binds_non_catholics_1987', module: 'AuthenticInterpretations' }],
    leanEval: `import CanonLaw.AuthenticInterpretations
open CanonLaw.AuthenticInterpretations

#eval doesCanon1103BindNonCatholics true
-- ⇒ true`,
  },
  {
    id: 'ai1987_c767',
    date: 'May 26, 1987 (approved June 20, 1987)',
    citation: 'AAS 79 (1987) 1249',
    canons: 'c. 767 §1 (× c. 87 §1)',
    authority: 'Pontifical Commission for the Authentic Interpretation of the CIC',
    bindingForce: 'authenticPerModumLegis',
    title: 'Diocesan Bishop Cannot Dispense Reservation of the Homily',
    dubium:
      'Whether a Diocesan Bishop can invoke Book I c. 87 §1 to dispense from Book III c. 767 §1 and permit a layperson to preach the homily at Mass.',
    ruling:
      'Negative: a Diocesan Bishop cannot dispense from c. 767 §1 reserving the liturgical homily to a priest or deacon.',
    theorems: [{ name: 'bishop_cannot_dispense_lay_homily_1987', module: 'AuthenticInterpretations' }],
    leanEval: `import CanonLaw.AuthenticInterpretations
open CanonLaw.AuthenticInterpretations

#eval canBishopDispenseLayHomily true
-- ⇒ false`,
  },
  {
    id: 'ai1988_c1398',
    date: 'May 23, 1988 (response January 19, 1988)',
    citation: 'AAS 80 (1988) 1818',
    canons: '1983 c. 1398 / 2021 Book VI c. 1397 §2',
    authority: 'Pontifical Commission for the Authentic Interpretation of the CIC',
    bindingForce: 'authenticPerModumLegis',
    title: 'Scope of Canonical Abortion from the Moment of Conception',
    dubium:
      "Whether 'abortus' means solely expulsion of an immature fetus, or also killing of a fetus by any means from conception.",
    ruling:
      'Encompasses killing a fetus in whatever way and at whatever time from the moment of conception.',
    theorems: [{ name: 'abortion_from_conception_by_any_means_1988', module: 'AuthenticInterpretations' }],
    leanEval: `import CanonLaw.AuthenticInterpretations
open CanonLaw.AuthenticInterpretations

#eval constitutesCanonicalAbortion .killingFetusInWombFromConception true
-- ⇒ true`,
  },
  {
    id: 'ai1992_c230',
    date: 'July 11, 1992 (published June 1994)',
    citation: 'AAS 86 (1994) 541–542 (CDWDS letter March 15, 1994)',
    canons: 'c. 230 §2',
    authority: 'Pontifical Council for Legislative Texts',
    bindingForce: 'authenticPerModumLegis',
    title: 'Lay Service at the Altar Open to Both Men and Women',
    dubium:
      'Whether liturgical functions accessible to laypersons under c. 230 §2 include service at the altar by women.',
    ruling:
      'Affirmative, in accordance with instructions issued by the Apostolic See and permission of the Diocesan Bishop.',
    theorems: [{ name: 'lay_altar_service_open_to_both_sexes_with_bishop_1992', module: 'AuthenticInterpretations' }],
    leanEval: `import CanonLaw.AuthenticInterpretations
open CanonLaw.AuthenticInterpretations

#eval (mayLayServeAtAltar .female true true, mayLayServeAtAltar .male true true)
-- ⇒ (true, true)`,
  },
  {
    id: 'ai1999_c1367',
    date: 'July 3, 1999 (plenary June 4, 1999)',
    citation: 'AAS 91 (1999) 918',
    canons: '1983 c. 1367 / 2021 Book VI c. 1382 §1 (CCEO c. 1442)',
    authority: 'Pontifical Council for Legislative Texts',
    bindingForce: 'authenticPerModumLegis',
    title: 'Scope of Abicere in Eucharistic Desecration',
    dubium:
      "Whether 'abicere' regarding consecrated Eucharistic species means solely physically throwing them away.",
    ruling:
      'Negative: includes any voluntarily and gravely contemptuous action (profanation or scorn) toward the Sacred Species; accidental dropping without contempt is never desecration.',
    theorems: [
      { name: 'profanation_without_throwing_still_desecration_1999', module: 'AuthenticInterpretations' },
      { name: 'accidental_dropping_never_desecration', module: 'AuthenticInterpretations' },
    ],
    leanEval: `import CanonLaw.AuthenticInterpretations
open CanonLaw.AuthenticInterpretations

#eval (constitutesEucharistDesecration .graveContemptuousProfanationWithoutThrowing true,
       constitutesEucharistDesecration .accidentalDroppingWithoutContempt true)
-- ⇒ (true, false)`,
  },
  {
    id: 'clar2015_c1687_3',
    date: 'November 18, 2015',
    citation: 'PCLT Prot. N. 15155/2015',
    canons: 'c. 1687 §3 (Mitis Iudex Dominus Iesus)',
    authority: 'Pontifical Council for Legislative Texts',
    bindingForce: 'curialClarificationOrAllocution',
    title: 'Antiquiorem Suffraganeum in Metropolitan Brevior Appeals',
    dubium:
      "Whether 'antiquiorem suffraganeum' for appeals from a Metropolitan's processus brevior sentence designates the oldest bishop by age, date of promotion, or oldest see.",
    ruling:
      'Designates the Bishop of the oldest suffragan see in the ecclesiastical province for stability and legal certainty.',
    theorems: [{ name: 'metropolitan_brevior_appeal_oldest_see_2015', module: 'AuthenticInterpretations' }],
    leanEval: `import CanonLaw.AuthenticInterpretations
open CanonLaw.AuthenticInterpretations

#eval isValidMetropolitanBreviorAppealCriterion .oldestSuffraganSee
-- ⇒ true`,
  },
  {
    id: 'clar2017_c1687_1',
    date: 'November 25, 2017',
    citation: 'Pope Francis, Address to the Roman Rota Course on Mitis Iudex',
    canons: 'cc. 1683, 1687 §1 (× c. 427 §1)',
    authority: 'Roman Pontiff',
    bindingForce: 'curialClarificationOrAllocution',
    title: 'Diocesan Administrator Barred from Processus Brevior Sentence',
    dubium:
      'Whether a Diocesan Administrator governing sede vacante (c. 427 §1) may pronounce a processus brevior sentence under c. 1687 §1.',
    ruling:
      'Negative: judicial competence in the processus brevior belongs personally and exclusively to the Diocesan Bishop; a Diocesan Administrator cannot pronounce a brevior sentence.',
    theorems: [
      { name: 'diocesan_administrator_cannot_pronounce_brevior_sentence', module: 'AuthenticInterpretations' },
      { name: 'only_diocesan_bishop_can_pronounce_brevior_sentence', module: 'AuthenticInterpretations' },
    ],
    leanEval: `import CanonLaw.AuthenticInterpretations
open CanonLaw.AuthenticInterpretations

#eval (canPronounceBreviorSentence .diocesanAdministrator, canPronounceBreviorSentence .diocesanBishop)
-- ⇒ (false, true)`,
  },
]

const TRIAGE_ROWS: TriageRowEntry[] = [
  {
    topicLean: 'c767_bishopLayHomilyDispensation',
    label: 'Diocesan Bishop dispensing lay homily',
    status: 'settledByAuthenticInterpretation',
    canons: 'c. 87 §1 × c. 767 §1',
    settledBy: 'AAS 79 (1987) 1249',
    rationale: 'Closed by May 26, 1987 Authentic Interpretation: Bishop cannot dispense from c. 767 §1.',
  },
  {
    topicLean: 'c917_twiceDailyEucharistLimit',
    label: 'Same-day repeated Communion limit (iterum)',
    status: 'settledByAuthenticInterpretation',
    canons: 'c. 917 × c. 921 §2',
    settledBy: 'AAS 76 (1984) 746',
    rationale: 'Closed by July 11, 1984 Authentic Interpretation: second time only, within Mass, saving viaticum.',
  },
  {
    topicLean: 'c127_superiorConsentTieBreak',
    label: 'Superior tie-breaking vote for collegial consent',
    status: 'settledByAuthenticInterpretation',
    canons: 'c. 127 §1 & §2 n. 2°',
    settledBy: 'AAS 77 (1985) 771',
    rationale: 'Closed by May 14, 1985 Authentic Interpretation: Superior does not vote and cannot break a tie.',
  },
  {
    topicLean: 'c1103_forceAndFearNonCatholics',
    label: 'Force & grave fear in non-Catholic marriages',
    status: 'settledByAuthenticInterpretation',
    canons: 'c. 11 × c. 1103',
    settledBy: 'AAS 79 (1987) 1132',
    rationale: 'Closed by April 23, 1987 Authentic Interpretation: c. 1103 binds non-Catholics as well.',
  },
  {
    topicLean: 'c1382_eucharistProfanationScope',
    label: 'Scope of abicere in Eucharistic desecration',
    status: 'settledByAuthenticInterpretation',
    canons: '1983 c. 1367 / 2021 c. 1382 §1',
    settledBy: 'AAS 91 (1999) 918',
    rationale: 'Closed by July 3, 1999 Authentic Interpretation: includes any voluntary grave contempt/profanation.',
  },
  {
    topicLean: 'c1397_abortionFromConceptionScope',
    label: 'Definition of canonical abortion (abortus)',
    status: 'settledByAuthenticInterpretation',
    canons: '1983 c. 1398 / 2021 c. 1397 §2',
    settledBy: 'AAS 80 (1988) 1818',
    rationale: 'Closed by May 23, 1988 Authentic Interpretation: killing fetus by any means from conception.',
  },
  {
    topicLean: 'c230_layFemaleAltarService',
    label: 'Lay service at the altar by women',
    status: 'settledByAuthenticInterpretation',
    canons: 'c. 230 §§1–2',
    settledBy: 'AAS 86 (1994) 541–542',
    rationale: 'Closed by July 11, 1992 Authentic Interpretation (1994 CDWDS letter): permitted with Bishop approval.',
  },
  {
    topicLean: 'c1687_1_diocesanAdminBreviorBar',
    label: 'Diocesan Administrator processus brevior competence',
    status: 'settledByCurialPraxis',
    canons: 'c. 427 §1 × cc. 1683, 1687 §1',
    settledBy: 'Rota Address (Nov 25, 2017)',
    rationale: 'Settled by Pope Francis’s 2017 Rota Address: competence belongs personally to the Diocesan Bishop.',
  },
  {
    topicLean: 'c1687_3_metropolitanBreviorAppealSee',
    label: 'Metropolitan brevior appeal (antiquiorem suffraganeum)',
    status: 'settledByCurialPraxis',
    canons: 'c. 1687 §3',
    settledBy: 'PCLT Prot. N. 15155/2015',
    rationale: 'Settled by Nov 18, 2015 PCLT clarification: designates Bishop of the oldest suffragan see.',
  },
  {
    topicLean: 'c144_2_layMarriageDelegationOmission',
    label: 'Omission of lay marriage delegation from Ecclesia supplet',
    status: 'openStatutoryLacuna',
    canons: 'c. 144 §2 × cc. 1111 §1, 1112',
    settledBy: null,
    rationale: 'Open statutory lacuna: c. 144 §2 lists c. 1111 §1 (cleric) while omitting c. 1112 (lay witness).',
  },
  {
    topicLean: 'c1362_3_midTrialPrescriptionExpiry',
    label: 'Mid-trial criminal prescription expiry after 3-yr cap',
    status: 'openStatutoryLacuna',
    canons: '2021 c. 1362 §§1, 3',
    settledBy: null,
    rationale: 'Open statutory tension: 3-year citation suspension cap allows action to expire mid-trial.',
  },
  {
    topicLean: 'sedeVacante_breviorPendingCaseRouting',
    label: 'Pending joint brevior routing during sede vacante',
    status: 'openStatutoryLacuna',
    canons: 'cc. 427–428 × cc. 1683–1687',
    settledBy: null,
    rationale: 'Open procedural lacuna: no statutory routing rule specifies transfer vs. stay pending a new Bishop.',
  },
  {
    topicLean: 'c1080_omniaParataCrimeVsDiaconateAsymmetry',
    label: 'Omnia parata crimen vs. diaconate/vow exclusion',
    status: 'openStatutoryLacuna',
    canons: 'cc. 1078 §2, 1079 §1, 1080 §1',
    settledBy: null,
    rationale: 'Open structural asymmetry: c. 1080 §1 permits dispensing crimen while excluding diaconate and pontifical vow.',
  },
  {
    topicLean: 'cic_vs_cceo_marriageFormAndImpediments',
    label: 'CIC vs. CCEO matrimonial form, conditions & impediments',
    status: 'crossCodeDivergence',
    canons: 'CIC cc. 1089–1108 × CCEO cc. 806–828',
    settledBy: null,
    rationale: 'Deliberate inter-ritual divergence across priestly blessing, conditional consent, and impediments.',
  },
  {
    topicLean: 'cic_vs_cceo_penalLataeSententiaeAndChrismation',
    label: 'CIC vs. CCEO penal architecture & Chrismation minister',
    status: 'crossCodeDivergence',
    canons: 'CIC cc. 882, 1314 × CCEO cc. 694, 1408',
    settledBy: null,
    rationale: 'Deliberate inter-ritual divergence: CCEO abolishes latae sententiae and makes presbyter ordinary minister of Chrismation.',
  },
]

const TRIAGE_STATUS_META: Record<
  Exclude<TriageFilter, 'all'>,
  { tag: string; tone: 'pass' | 'fail' | 'warn' | 'neutral' }
> = {
  settledByAuthenticInterpretation: { tag: 'AUTHENTIC INTERPRETATION', tone: 'pass' },
  settledByCurialPraxis: { tag: 'CURIAL PRAXIS', tone: 'neutral' },
  openStatutoryLacuna: { tag: 'OPEN LACUNA', tone: 'fail' },
  crossCodeDivergence: { tag: 'CROSS-CODE DIVERGENCE', tone: 'warn' },
}

const CLASSIFICATION_TONE: Record<
  StatutoryFindingEntry['classification'],
  'pass' | 'fail' | 'warn' | 'neutral'
> = {
  'Cross-code divergence': 'fail',
  'Statutory lacuna': 'fail',
  'Temporal boundary': 'warn',
  'Cross-book interaction': 'warn',
  'Statutory asymmetry': 'warn',
}

export const DefectHunter: React.FC<DefectHunterProps> = ({ data, onJumpToTheorem }) => {
  const [mode, setMode] = useState<AnalysisMode>('currentLaw')
  const [categoryFilter, setCategoryFilter] = useState<AnalysisCategory>('all')
  const [triageFilter, setTriageFilter] = useState<TriageFilter>('all')
  const [calibAfter, setCalibAfter] = useState<Record<string, boolean>>({})
  const [patchedIds, setPatchedIds] = useState<Record<string, boolean>>({})
  const [simCanon, setSimCanon] = useState<number>(1397)
  const [copiedKey, setCopiedKey] = useState<string | null>(null)

  const handleCopy = (key: string, code: string) => {
    navigator.clipboard?.writeText(code)
    setCopiedKey(key)
    setTimeout(() => setCopiedKey((cur) => (cur === key ? null : cur)), 1400)
  }

  const selectedRenumberTarget = useMemo(
    () => RENUMBERING_TARGETS.find((r) => r.canon === simCanon) ?? RENUMBERING_TARGETS[5],
    [simCanon]
  )

  const renumberLeanSnippet = useMemo(
    () => `import CanonLaw.AmendmentAuditor
open CanonLaw.AmendmentAuditor

#eval (simulateRenumberingCanon .v2026_current ${selectedRenumberTarget.canon}).length
-- ⇒ ${selectedRenumberTarget.callers.length}
#eval (simulateRenumberingCanon .v2026_current ${selectedRenumberTarget.canon}).map (·.ref.label)`,
    [selectedRenumberTarget]
  )

  return (
    <div className="mx-auto max-w-[1200px] space-y-6 px-4 py-6">
      {/* Page Heading */}
      <div className="border-b pb-3" style={{ borderColor: 'var(--rule)' }}>
        <h2 className="text-[22px] font-bold" style={{ color: 'var(--ink)' }}>
          Statutory Analysis
        </h2>
        <p className="text-[14.5px]" style={{ color: 'var(--ink-secondary)' }}>
          Independent per-canon clause encodings and exhaustive finite-state verification of cross-code divergences, statutory lacunae, temporal boundaries, and historical papal amendments.
        </p>
      </div>

      {/* Mode Toggle Strip */}
      <div
        className="flex flex-wrap items-center justify-between gap-2 border p-2.5"
        style={{ borderColor: 'var(--rule)', backgroundColor: 'var(--bg-subtle)' }}
      >
        <div className="flex flex-wrap items-center gap-2">
          <span className="text-[14px] font-bold" style={{ color: 'var(--ink-secondary)' }}>
            Scope:
          </span>
          <button
            type="button"
            onClick={() => setMode('currentLaw')}
            className={`btn-90s ${mode === 'currentLaw' ? 'btn-90s-active' : ''}`}
          >
            Current Law
          </button>
          <button
            type="button"
            onClick={() => setMode('empiricalAudit')}
            className={`btn-90s ${mode === 'empiricalAudit' ? 'btn-90s-active' : ''}`}
          >
            Empirical Audit
          </button>
          <button
            type="button"
            onClick={() => setMode('draftAmendments')}
            className={`btn-90s ${mode === 'draftAmendments' ? 'btn-90s-active' : ''}`}
          >
            Draft Amendments
          </button>
          <button
            type="button"
            onClick={() => setMode('interpretations')}
            className={`btn-90s ${mode === 'interpretations' ? 'btn-90s-active' : ''}`}
          >
            Authentic Interpretations
          </button>
          <button
            type="button"
            onClick={() => setMode('defeasible')}
            className={`btn-90s ${mode === 'defeasible' ? 'btn-90s-active' : ''}`}
          >
            Defeasible Logic
          </button>
          <button
            type="button"
            onClick={() => setMode('smtLatin')}
            className={`btn-90s ${mode === 'smtLatin' ? 'btn-90s-active' : ''}`}
          >
            SMT &amp; Latin Corpus
          </button>
          <button
            type="button"
            onClick={() => setMode('historical')}
            className={`btn-90s ${mode === 'historical' ? 'btn-90s-active' : ''}`}
          >
            Historical Amendments
          </button>
        </div>

        {mode === 'historical' ? (
          <div className="flex items-center gap-1.5">
            <button type="button" onClick={() => setCalibAfter({})} className="btn-90s">
              All Pre-Amendment
            </button>
            <button
              type="button"
              onClick={() => {
                const all: Record<string, boolean> = {}
                for (const c of HISTORICAL_AMENDMENTS) all[c.id] = true
                setCalibAfter(all)
              }}
              className="btn-90s"
            >
              All Post-Amendment
            </button>
          </div>
        ) : mode === 'currentLaw' ? (
          <div className="flex flex-wrap items-center gap-1.5">
            <button
              type="button"
              onClick={() => {
                const all: Record<string, boolean> = {}
                for (const f of CURRENT_LAW_FINDINGS) all[f.id] = true
                setPatchedIds(all)
              }}
              className="btn-90s"
            >
              Apply All Amendments
            </button>
            <button type="button" onClick={() => setPatchedIds({})} className="btn-90s">
              Reset to Current Law
            </button>
          </div>
        ) : null}
      </div>

      {/* ═══════════════════════════════════════════════════════════════════ */}
      {/* MODE 1: CURRENT LAW ANALYSIS, AMENDMENTS & CROSS-REFERENCE IMPACT  */}
      {/* ═══════════════════════════════════════════════════════════════════ */}
      {mode === 'currentLaw' && (
        <div className="space-y-8">
          {/* Category Filter Strip (No Parenthetical Counts) */}
          <div className="flex flex-wrap items-center gap-1.5">
            <span className="mr-1 text-[14px] font-bold" style={{ color: 'var(--ink-secondary)' }}>
              Category:
            </span>
            {(
              [
                ['all', 'All'],
                ['crossCode', 'CIC & CCEO Divergences'],
                ['lacuna', 'Statutory Lacunae & Competence'],
                ['temporalTrap', 'Temporal & Cross-Book Interactions'],
                ['asymmetry', 'Threshold & Recourse Asymmetries'],
              ] as [AnalysisCategory, string][]
            ).map(([cat, label]) => (
              <button
                key={cat}
                type="button"
                onClick={() => setCategoryFilter(cat)}
                className={`btn-90s ${categoryFilter === cat ? 'btn-90s-active' : ''}`}
              >
                {label}
              </button>
            ))}
          </div>

          {/* Grouped Findings */}
          {CATEGORY_SECTIONS.filter((sec) => categoryFilter === 'all' || categoryFilter === sec.id).map(
            (sec) => {
              const items = CURRENT_LAW_FINDINGS.filter((f) => f.category === sec.id)
              return (
                <section key={sec.id} className="space-y-5">
                  <div className="border-b pb-2" style={{ borderColor: 'var(--ink)' }}>
                    <h3 className="text-[18px] font-bold" style={{ color: 'var(--ink)' }}>
                      {sec.title}
                    </h3>
                    <p className="text-[14px]" style={{ color: 'var(--ink-secondary)' }}>
                      {sec.subtitle}
                    </p>
                  </div>

                  {items.map((f) => {
                    const isPatched = !!patchedIds[f.id]
                    const evalCode = isPatched ? f.leanEvalPatched : f.leanEvalUnpatched
                    const copyKey = `live-${f.id}-${isPatched ? 'patched' : 'raw'}`

                    return (
                      <article
                        key={f.id}
                        className="min-w-0 border p-4"
                        style={{
                          borderColor: 'var(--rule-strong)',
                          backgroundColor: 'var(--bg)',
                        }}
                      >
                        {/* Booktabs-style Header Row (Pure White, Ink-Only Status) */}
                        <div
                          className="flex flex-wrap items-baseline justify-between gap-2 pb-2"
                          style={{ borderBottom: '1px solid var(--rule)' }}
                        >
                          <div className="min-w-0 flex-1">
                            <div className="flex flex-wrap items-center gap-2">
                              <span className="text-[17px] font-bold" style={{ color: 'var(--ink)' }}>
                                {f.title}
                              </span>
                              <span className={`rect-tag rect-tag-${CLASSIFICATION_TONE[f.classification]}`}>
                                {f.classification}
                              </span>
                            </div>
                            <div className="mt-0.5 font-mono-code text-[12px]" style={{ color: 'var(--ink-muted)' }}>
                              {f.canons} · <InlineRichText text={f.scopeNote} />
                            </div>
                          </div>

                          <span
                            className="shrink-0 text-[14px] font-bold"
                            style={{
                              color: isPatched ? 'var(--pass)' : 'var(--accent)',
                            }}
                          >
                            {isPatched ? f.patchedStatus : f.unpatchedStatus}
                          </span>
                        </div>

                        {/* Verbatim Latin */}
                        <blockquote
                          className="mt-2.5 border-l-2 pl-3 text-[14px] italic"
                          style={{ borderColor: 'var(--rule)', color: 'var(--ink-secondary)' }}
                        >
                          {f.latinQuote}
                        </blockquote>

                        {/* Witness Summary */}
                        <div className="mt-2.5 text-[14.5px] leading-relaxed" style={{ color: 'var(--ink)' }}>
                          <strong>Counterexample witness: </strong>
                          <InlineRichText text={f.witnessSummary} />
                        </div>

                        {/* Interactive Amendment Toggle (Neutral Paper Surface Only, Zero Pastel Tint) */}
                        <div
                          className="mt-3 border p-2.5"
                          style={{
                            borderColor: 'var(--rule)',
                            backgroundColor: 'var(--bg-inputs)',
                          }}
                        >
                          <label className="check-row text-[14.5px]">
                            <input
                              type="checkbox"
                              checked={isPatched}
                              onChange={(e) =>
                                setPatchedIds((p) => ({ ...p, [f.id]: e.target.checked }))
                              }
                            />
                            <span className="font-bold" style={{ color: isPatched ? 'var(--pass)' : 'var(--ink)' }}>
                              {f.patchToggleLabel}
                            </span>
                          </label>

                          {isPatched && (
                            <div className="mt-2 space-y-1.5 border-t pt-2 text-[14px]" style={{ borderColor: 'var(--rule)' }}>
                              <div>
                                <strong style={{ color: 'var(--pass)' }}>Proposed Statutory Text: </strong>
                                <span style={{ color: 'var(--ink)' }}>
                                  <InlineRichText text={f.patchEditText} />
                                </span>
                              </div>
                              <div>
                                <strong style={{ color: 'var(--pass)' }}>Zero-Regression Proof: </strong>
                                <span style={{ color: 'var(--ink-secondary)' }}>
                                  <InlineRichText text={f.zeroRegressionSummary} />
                                </span>
                              </div>
                            </div>
                          )}
                        </div>

                        {/* Theorem Jump-Links */}
                        <div className="mt-2.5 flex flex-wrap items-center gap-x-4 gap-y-1 text-[13px]">
                          <span className="font-bold" style={{ color: 'var(--ink-secondary)' }}>
                            Witness theorems:
                          </span>
                          {f.witnessTheorems.map((t) => (
                            <button
                              key={t.name}
                              type="button"
                              onClick={() => onJumpToTheorem(t.name, t.module)}
                              className="font-mono-code break-all text-left text-[12.5px] underline"
                              style={{ color: 'var(--accent)' }}
                            >
                              {t.name} ↗
                            </button>
                          ))}
                          <span className="font-bold" style={{ color: 'var(--ink-secondary)' }}>
                            {isPatched ? 'Zero-regression theorems:' : 'Amendment & boundary theorems:'}
                          </span>
                          {f.patchTheorems.map((t) => (
                            <button
                              key={t.name}
                              type="button"
                              onClick={() => onJumpToTheorem(t.name, t.module)}
                              className="font-mono-code break-all text-left text-[12.5px] underline"
                              style={{ color: isPatched ? 'var(--pass)' : 'var(--syn-type)' }}
                            >
                              {t.name} ↗
                            </button>
                          ))}
                        </div>

                        {/* Collapsible Lean 4 #eval */}
                        <details className="details-90s mt-2.5" open={isPatched}>
                          <summary>
                            <span className="details-caret">
                              Lean 4 <code className="font-mono-code text-[12.5px]">#eval</code> ({isPatched ? 'Amended' : 'Current law'})
                            </span>
                            <button
                              type="button"
                              onClick={(e) => {
                                e.preventDefault()
                                handleCopy(copyKey, evalCode)
                              }}
                              className="btn-90s font-mono-code text-[11.5px]"
                            >
                              {copiedKey === copyKey ? '✓ Copied' : 'Copy Lean'}
                            </button>
                          </summary>
                          <div className="p-2.5">
                            <LeanCodeBlock code={evalCode} />
                          </div>
                        </details>
                      </article>
                    )
                  })}
                </section>
              )
            }
          )}

          {/* Cross-Reference Impact Simulator */}
          <fieldset className="fieldset-90s" style={{ backgroundColor: 'var(--bg-inputs)' }}>
            <legend className="legend-90s">Cross-Reference Impact</legend>

            <div className="space-y-3">
              <p className="text-[14.5px]" style={{ color: 'var(--ink-secondary)' }}>
                Select a Book VI canon to test the effect of renumbering it and inspect every cross-book reference in Books II–VII that breaks.
              </p>

              <div className="flex flex-wrap items-center gap-1.5">
                <span className="mr-1 text-[14px] font-bold" style={{ color: 'var(--ink)' }}>
                  Book VI canon:
                </span>
                {RENUMBERING_TARGETS.map((r) => (
                  <button
                    key={r.canon}
                    type="button"
                    onClick={() => setSimCanon(r.canon)}
                    className={`btn-90s font-mono-code ${simCanon === r.canon ? 'btn-90s-active' : ''}`}
                  >
                    c. {r.canon}
                  </button>
                ))}
              </div>

              <div
                className="border p-3"
                style={{ borderColor: 'var(--rule-strong)', backgroundColor: 'var(--bg)' }}
              >
                <div
                  className="mb-2 flex flex-wrap items-baseline justify-between gap-2 pb-1.5"
                  style={{ borderBottom: '1px solid var(--rule)' }}
                >
                  <div>
                    <span className="font-mono-code text-[14px] font-bold" style={{ color: 'var(--ink)' }}>
                      Book VI c. {selectedRenumberTarget.canon}
                    </span>
                    <span className="ml-2 text-[14px]" style={{ color: 'var(--ink-secondary)' }}>
                      — {selectedRenumberTarget.topic}
                    </span>
                  </div>
                  <span className="text-[13.5px] font-bold" style={{ color: 'var(--accent)' }}>
                    {selectedRenumberTarget.callers.length} broken cross-book{' '}
                    {selectedRenumberTarget.callers.length === 1 ? 'reference' : 'references'}
                  </span>
                </div>

                <div className="overflow-x-auto">
                  <table
                    className="w-full border-collapse text-left text-[13.5px]"
                    style={{
                      borderTop: '2px solid var(--ink)',
                      borderBottom: '2px solid var(--ink)',
                    }}
                  >
                    <thead>
                      <tr style={{ borderBottom: '1px solid var(--ink)', color: 'var(--ink-secondary)' }}>
                        <th className="px-2.5 py-1.5 font-bold">Caller Book</th>
                        <th className="px-2.5 py-1.5 font-bold">Caller Canon</th>
                        <th className="px-2.5 py-1.5 font-bold">Broken Target</th>
                        <th className="px-2.5 py-1.5 font-bold">Expected Topic</th>
                        <th className="px-2.5 py-1.5 font-bold">Dependency Description</th>
                      </tr>
                    </thead>
                    <tbody>
                      {selectedRenumberTarget.callers.map((c, idx) => (
                        <tr
                          key={`${c.sourceCanon}-${c.targetCanon}`}
                          style={{
                            borderBottom:
                              idx === selectedRenumberTarget.callers.length - 1
                                ? undefined
                                : '1px solid var(--rule-subtle)',
                          }}
                        >
                          <td className="whitespace-nowrap px-2.5 py-1.5 font-bold">{c.sourceBook}</td>
                          <td className="whitespace-nowrap px-2.5 py-1.5 font-mono-code text-[12.5px]" style={{ color: 'var(--accent)' }}>
                            {c.sourceCanon}
                          </td>
                          <td className="whitespace-nowrap px-2.5 py-1.5 font-mono-code text-[12.5px]">
                            {c.targetCanon} → none
                          </td>
                          <td className="whitespace-nowrap px-2.5 py-1.5 font-mono-code text-[12px]" style={{ color: 'var(--syn-type)' }}>
                            .{c.intendedTopic}
                          </td>
                          <td className="px-2.5 py-1.5" style={{ color: 'var(--ink-secondary)' }}>
                            {c.label}
                          </td>
                        </tr>
                      ))}
                    </tbody>
                  </table>
                </div>

                <div className="mt-2.5 flex flex-wrap items-center gap-x-4 gap-y-1 text-[13px]">
                  <span className="font-bold" style={{ color: 'var(--ink-secondary)' }}>
                    Verified theorems:
                  </span>
                  <button
                    type="button"
                    onClick={() => onJumpToTheorem('simulateRenumbering_detects_broken_caller', 'AmendmentAuditor')}
                    className="font-mono-code text-[12.5px] underline"
                    style={{ color: 'var(--accent)' }}
                  >
                    simulateRenumbering_detects_broken_caller ↗
                  </button>
                  <button
                    type="button"
                    onClick={() => onJumpToTheorem('future_renumbering_regression_witnesses', 'AmendmentAuditor')}
                    className="font-mono-code text-[12.5px] underline"
                    style={{ color: 'var(--accent)' }}
                  >
                    future_renumbering_regression_witnesses ↗
                  </button>
                </div>

                <details className="details-90s mt-2.5" open>
                  <summary>
                    <span className="details-caret">
                      Lean 4 <code className="font-mono-code text-[12.5px]">#eval</code> (simulateRenumberingCanon .v2026_current {selectedRenumberTarget.canon})
                    </span>
                    <button
                      type="button"
                      onClick={(e) => {
                        e.preventDefault()
                        handleCopy(`renum-${selectedRenumberTarget.canon}`, renumberLeanSnippet)
                      }}
                      className="btn-90s font-mono-code text-[11.5px]"
                    >
                      {copiedKey === `renum-${selectedRenumberTarget.canon}` ? '✓ Copied' : 'Copy Lean'}
                    </button>
                  </summary>
                  <div className="p-2.5">
                    <LeanCodeBlock code={renumberLeanSnippet} />
                  </div>
                </details>
              </div>
            </div>
          </fieldset>
        </div>
      )}

      {/* ═══════════════════════════════════════════════════════════════════ */}
      {/* MODE 1B: FULL-CORPUS EMPIRICAL AUDIT & MULTI-BOOK Z3 FINDINGS      */}
      {/* ═══════════════════════════════════════════════════════════════════ */}
      {mode === 'empiricalAudit' && (
        <EmpiricalAuditView data={data} onJumpToTheorem={onJumpToTheorem} />
      )}

      {/* ═══════════════════════════════════════════════════════════════════ */}
      {/* MODE 1C: LEGISLATIVE AMENDMENT PROPOSAL DOSSIER SANDBOX            */}
      {/* ═══════════════════════════════════════════════════════════════════ */}
      {mode === 'draftAmendments' && (
        <DraftAmendmentsView data={data} onJumpToTheorem={onJumpToTheorem} />
      )}

      {/* ═══════════════════════════════════════════════════════════════════ */}
      {/* MODE 2: AUTHENTIC INTERPRETATIONS & FORMAL GAP TRIAGE              */}
      {/* ═══════════════════════════════════════════════════════════════════ */}
      {mode === 'interpretations' && (
        <div className="space-y-10">
          {/* Complete 1984–2025 Official Authentic Interpretations & Clarifications Corpus */}
          <CompleteInterpretationsSection data={data} onJumpToTheorem={onJumpToTheorem} />

          {/* Formal Gap-Triage Table */}
          <section className="space-y-4">
            <div className="border-b pb-2" style={{ borderColor: 'var(--ink)' }}>
              <h3 className="text-[18px] font-bold" style={{ color: 'var(--ink)' }}>
                Statutory Gap-Triage Partition
              </h3>
              <p className="text-[14px]" style={{ color: 'var(--ink-secondary)' }}>
                Formal partition separating candidate cross-canon ambiguities already closed by official Authentic Interpretation or curial praxis from genuinely open statutory lacunae and deliberate CIC–CCEO divergences.
              </p>
            </div>

            <div className="flex flex-wrap items-center gap-1.5">
              <span className="mr-1 text-[14px] font-bold" style={{ color: 'var(--ink-secondary)' }}>
                Status:
              </span>
              {(
                [
                  ['all', 'All'],
                  ['settledByAuthenticInterpretation', 'Authentic Interpretations'],
                  ['settledByCurialPraxis', 'Curial Clarifications'],
                  ['openStatutoryLacuna', 'Open Statutory Lacunae'],
                  ['crossCodeDivergence', 'Cross-Code Divergences'],
                ] as [TriageFilter, string][]
              ).map(([st, lbl]) => (
                <button
                  key={st}
                  type="button"
                  onClick={() => setTriageFilter(st)}
                  className={`btn-90s ${triageFilter === st ? 'btn-90s-active' : ''}`}
                >
                  {lbl}
                </button>
              ))}
            </div>

            <div className="overflow-x-auto">
              <table
                className="w-full border-collapse text-left text-[14px]"
                style={{
                  borderTop: '2px solid var(--ink)',
                  borderBottom: '2px solid var(--ink)',
                  backgroundColor: 'var(--bg)',
                }}
              >
                <thead>
                  <tr style={{ borderBottom: '1px solid var(--ink)', color: 'var(--ink-secondary)' }}>
                    <th className="py-2 pr-3 font-bold">Topic</th>
                    <th className="py-2 pr-3 font-bold">Canons</th>
                    <th className="py-2 pr-3 font-bold">Classification</th>
                    <th className="py-2 pr-3 font-bold">Authoritative Citation</th>
                    <th className="py-2 font-bold">Rationale</th>
                  </tr>
                </thead>
                <tbody>
                  {TRIAGE_ROWS.filter((r) => triageFilter === 'all' || r.status === triageFilter).map(
                    (row, idx, arr) => {
                      const meta = TRIAGE_STATUS_META[row.status]
                      return (
                        <tr
                          key={row.topicLean}
                          style={{
                            borderBottom:
                              idx === arr.length - 1 ? undefined : '1px solid var(--rule-subtle)',
                          }}
                        >
                          <td className="py-2 pr-3 align-top font-bold" style={{ color: 'var(--ink)' }}>
                            {row.label}
                          </td>
                          <td
                            className="whitespace-nowrap py-2 pr-3 align-top font-mono-code text-[12px]"
                            style={{ color: 'var(--accent)' }}
                          >
                            {row.canons}
                          </td>
                          <td className="py-2 pr-3 align-top">
                            <span className={`rect-tag rect-tag-${meta.tone}`}>{meta.tag}</span>
                          </td>
                          <td
                            className="whitespace-nowrap py-2 pr-3 align-top font-mono-code text-[12px]"
                            style={{ color: 'var(--ink-secondary)' }}
                          >
                            {row.settledBy ?? '—'}
                          </td>
                          <td className="py-2 align-top text-[13.5px]" style={{ color: 'var(--ink-secondary)' }}>
                            {row.rationale}
                          </td>
                        </tr>
                      )
                    }
                  )}
                </tbody>
              </table>
            </div>

            <div className="flex flex-wrap items-center gap-x-4 gap-y-1 text-[13px]">
              <span className="font-bold" style={{ color: 'var(--ink-secondary)' }}>
                Verified triage theorems:
              </span>
              {[
                'triage_cleanly_separates_settled_from_open_lacunae',
                'all_settled_topics_cite_authentic_interpretation',
                'open_lacunae_have_no_settlement_citation',
                'triage_partition_counts_exact',
              ].map((thm) => (
                <button
                  key={thm}
                  type="button"
                  onClick={() => onJumpToTheorem(thm, 'AuthenticInterpretations')}
                  className="font-mono-code text-[12.5px] underline"
                  style={{ color: 'var(--accent)' }}
                >
                  {thm} ↗
                </button>
              ))}
            </div>

            <details className="details-90s">
              <summary>
                <span className="details-caret">
                  Lean 4 <code className="font-mono-code text-[12.5px]">#eval</code> (Gap-Triage Partition Counts)
                </span>
                <button
                  type="button"
                  onClick={(e) => {
                    e.preventDefault()
                    handleCopy(
                      'triage-counts',
                      `import CanonLaw.AuthenticInterpretations\nopen CanonLaw.AuthenticInterpretations\n\n#eval (settledByAuthenticInterpretationTopics.length, settledByCurialPraxisTopics.length, openStatutoryLacunaTopics.length, crossCodeDivergenceTopics.length)\n-- ⇒ (7, 2, 4, 2)`
                    )
                  }}
                  className="btn-90s font-mono-code text-[11.5px]"
                >
                  {copiedKey === 'triage-counts' ? '✓ Copied' : 'Copy Lean'}
                </button>
              </summary>
              <div className="p-2.5">
                <LeanCodeBlock
                  code={`import CanonLaw.AuthenticInterpretations
open CanonLaw.AuthenticInterpretations

#eval (settledByAuthenticInterpretationTopics.length,
       settledByCurialPraxisTopics.length,
       openStatutoryLacunaTopics.length,
       crossCodeDivergenceTopics.length)
-- ⇒ (7, 2, 4, 2)`}
                />
              </div>
            </details>
          </section>

          {/* Catalog of Official Authentic Interpretations & Curial Clarifications */}
          <section className="space-y-4">
            <div className="border-b pb-2" style={{ borderColor: 'var(--ink)' }}>
              <h3 className="text-[18px] font-bold" style={{ color: 'var(--ink)' }}>
                Official Authentic Interpretations &amp; Mitis Iudex Clarifications
              </h3>
              <p className="text-[14px]" style={{ color: 'var(--ink-secondary)' }}>
                Authoritative post-1983 responses published in the Acta Apostolicae Sedis (c. 16 §2) and Roman procedural clarifications formalized in CanonLaw/AuthenticInterpretations.lean.
              </p>
            </div>

            <div className="flex flex-col gap-6">
              {AUTHENTIC_INTERPRETATIONS.map((ai) => {
                const copyKey = `ai-${ai.id}`
                const isPerModum = ai.bindingForce === 'authenticPerModumLegis'
                return (
                  <fieldset
                    key={ai.id}
                    className="fieldset-90s"
                    style={{ backgroundColor: 'var(--bg)' }}
                  >
                    <legend className="legend-90s">
                      {ai.date} — {ai.citation}
                    </legend>
                    <div className="space-y-2.5">
                      <div
                        className="flex flex-wrap items-baseline justify-between gap-2 pb-2"
                        style={{ borderBottom: '1px solid var(--rule)' }}
                      >
                        <div className="min-w-0 flex-1">
                          <div className="flex flex-wrap items-center gap-2">
                            <span className="text-[17px] font-bold" style={{ color: 'var(--ink)' }}>
                              {ai.title}
                            </span>
                            <span
                              className={`rect-tag ${isPerModum ? 'rect-tag-pass' : 'rect-tag-neutral'}`}
                            >
                              {isPerModum ? 'PER MODUM LEGIS' : 'CURIAL CLARIFICATION'}
                            </span>
                          </div>
                          <div className="mt-0.5 font-mono-code text-[12px]" style={{ color: 'var(--ink-muted)' }}>
                            {ai.canons} · {ai.authority}
                          </div>
                        </div>
                      </div>

                      <div className="text-[14.5px] leading-relaxed" style={{ color: 'var(--ink-secondary)' }}>
                        <strong style={{ color: 'var(--ink)' }}>Dubium: </strong>
                        {ai.dubium}
                      </div>

                      <div className="text-[14.5px] leading-relaxed" style={{ color: 'var(--ink)' }}>
                        <strong style={{ color: 'var(--pass)' }}>Authoritative ruling: </strong>
                        {ai.ruling}
                      </div>

                      <div className="flex flex-wrap items-center gap-x-4 gap-y-1 text-[13px]">
                        <span className="font-bold" style={{ color: 'var(--ink-secondary)' }}>
                          Verified theorems:
                        </span>
                        {ai.theorems.map((t) => (
                          <button
                            key={t.name}
                            type="button"
                            onClick={() => onJumpToTheorem(t.name, t.module)}
                            className="font-mono-code text-[12.5px] underline"
                            style={{ color: 'var(--accent)' }}
                          >
                            {t.name} ↗
                          </button>
                        ))}
                      </div>

                      <details className="details-90s">
                        <summary>
                          <span className="details-caret">
                            Lean 4 <code className="font-mono-code text-[12.5px]">#eval</code>
                          </span>
                          <button
                            type="button"
                            onClick={(e) => {
                              e.preventDefault()
                              handleCopy(copyKey, ai.leanEval)
                            }}
                            className="btn-90s font-mono-code text-[11.5px]"
                          >
                            {copiedKey === copyKey ? '✓ Copied' : 'Copy Lean'}
                          </button>
                        </summary>
                        <div className="p-2.5">
                          <LeanCodeBlock code={ai.leanEval} />
                        </div>
                      </details>
                    </div>
                  </fieldset>
                )
              })}
            </div>
          </section>
        </div>
      )}

      {/* ═══════════════════════════════════════════════════════════════════ */}
      {/* MODE 3: DEFEASIBLE & DEFAULT-LOGIC META-INTERPRETER                */}
      {/* ═══════════════════════════════════════════════════════════════════ */}
      {mode === 'defeasible' && (
        <DefeasibleResolverView onJumpToTheorem={onJumpToTheorem} />
      )}

      {/* ═══════════════════════════════════════════════════════════════════ */}
      {/* MODE 4: Z3 SMT CERTIFICATES & VERBATIM LATIN CORPUS                */}
      {/* ═══════════════════════════════════════════════════════════════════ */}
      {mode === 'smtLatin' && (
        <SmtAndLatinView data={data} onJumpToTheorem={onJumpToTheorem} />
      )}

      {/* ═══════════════════════════════════════════════════════════════════ */}
      {/* MODE 5: HISTORICAL AMENDMENTS                                      */}
      {/* ═══════════════════════════════════════════════════════════════════ */}
      {mode === 'historical' && (
        <div className="flex flex-col gap-6">
          <p className="text-[14.5px]" style={{ color: 'var(--ink-secondary)' }}>
            Independent clause encodings evaluated against pre- and post-amendment texts for post-1983 papal reforms. Switch between pre-amendment and post-amendment texts to compare formal outcomes.
          </p>

          {HISTORICAL_AMENDMENTS.map((cal) => {
            const isAfter = !!calibAfter[cal.id]
            const evalCode = isAfter ? cal.leanEvalAfter : cal.leanEvalBefore
            const copyKey = `cal-${cal.id}-${isAfter ? 'after' : 'before'}`

            return (
              <fieldset
                key={cal.id}
                className="fieldset-90s"
                style={{ backgroundColor: 'var(--bg)' }}
              >
                <legend className="legend-90s">{cal.promulgation}</legend>

                <div className="space-y-3">
                  {/* Title + Pre/Post Toggle */}
                  <div className="flex flex-wrap items-start justify-between gap-3">
                    <div className="min-w-0 flex-1">
                      <h3 className="text-[17px] font-bold leading-snug" style={{ color: 'var(--ink)' }}>
                        {cal.title}
                      </h3>
                      <div className="mt-0.5 font-mono-code text-[12.5px]" style={{ color: 'var(--ink-muted)' }}>
                        {cal.canons}
                      </div>
                    </div>

                    <div className="flex shrink-0 flex-wrap items-center gap-1.5">
                      <button
                        type="button"
                        onClick={() => setCalibAfter((p) => ({ ...p, [cal.id]: false }))}
                        className={`btn-90s ${!isAfter ? 'btn-90s-active' : ''}`}
                      >
                        Pre-Amendment
                      </button>
                      <button
                        type="button"
                        onClick={() => setCalibAfter((p) => ({ ...p, [cal.id]: true }))}
                        className={`btn-90s ${isAfter ? 'btn-90s-active' : ''}`}
                      >
                        Post-Amendment
                      </button>
                    </div>
                  </div>

                  {/* Booktabs-style Status Row (Pure White, Horizontal Rules, Ink-Only Status) */}
                  <div
                    className="flex flex-wrap items-baseline justify-between gap-2 py-2"
                    style={{
                      borderTop: '2px solid var(--ink)',
                      borderBottom: '1px solid var(--rule-strong)',
                      backgroundColor: 'var(--bg)',
                    }}
                  >
                    <span className="text-[14.5px]" style={{ color: 'var(--ink-secondary)' }}>
                      {isAfter ? cal.afterLabel : cal.beforeLabel}
                    </span>
                    <span
                      className="text-[14.5px] font-bold"
                      style={{ color: isAfter ? 'var(--pass)' : 'var(--accent)' }}
                    >
                      {isAfter ? cal.afterStatus : cal.beforeStatus}
                    </span>
                  </div>

                  {/* Explanation */}
                  <p className="text-[14.5px] leading-relaxed" style={{ color: 'var(--ink)' }}>
                    <InlineRichText text={isAfter ? cal.afterSummary : cal.beforeSummary} />
                  </p>

                  {/* Verbatim Latin */}
                  <blockquote
                    className="border-l-2 pl-3 text-[14px] italic"
                    style={{ borderColor: 'var(--rule-strong)', color: 'var(--ink-secondary)' }}
                  >
                    “{cal.latinQuote}”
                    <div className="mt-0.5 not-italic font-mono-code text-[12px]" style={{ color: 'var(--ink-muted)' }}>
                      — {cal.latinRef}
                    </div>
                  </blockquote>

                  {/* Theorem Jump-Links */}
                  <div className="flex flex-wrap items-center gap-x-4 gap-y-1 text-[13px]">
                    <span className="font-bold" style={{ color: 'var(--ink-secondary)' }}>
                      Verified theorems:
                    </span>
                    {cal.theorems.map((t) => (
                      <button
                        key={t.name}
                        type="button"
                        onClick={() => onJumpToTheorem(t.name, t.module)}
                        className="font-mono-code text-[12.5px] underline"
                        style={{ color: 'var(--accent)' }}
                      >
                        {t.name} ↗
                      </button>
                    ))}
                  </div>

                  {/* Copyable Lean 4 #eval */}
                  <details className="details-90s" open>
                    <summary>
                      <span className="details-caret">
                        Lean 4 <code className="font-mono-code text-[12.5px]">#eval</code> ({isAfter ? 'Post-amendment' : 'Pre-amendment'})
                      </span>
                      <button
                        type="button"
                        onClick={(e) => {
                          e.preventDefault()
                          handleCopy(copyKey, evalCode)
                        }}
                        className="btn-90s font-mono-code text-[11.5px]"
                      >
                        {copiedKey === copyKey ? '✓ Copied' : 'Copy Lean'}
                      </button>
                    </summary>
                    <div className="p-2.5">
                      <LeanCodeBlock code={evalCode} />
                    </div>
                  </details>
                </div>
              </fieldset>
            )
          })}
        </div>
      )}
    </div>
  )
}
