import React, { useMemo, useState } from 'react'
import type {
  CanonDataset,
  VocareClassification,
  VocareWitnessEntry,
} from '../types/canon'
import { LeanCodeBlock } from '../utils/leanHighlight'
import { RotaSignaturaBenchmarkView } from './RotaSignaturaBenchmarkView'

interface EmpiricalAuditViewProps {
  data: CanonDataset
  onJumpToTheorem: (theoremName: string, moduleName?: string) => void
}

type VocareFilter = 'all' | VocareClassification

const VOCARE_CLASS_META: Record<
  VocareClassification,
  { tag: string; tone: 'warn' | 'fail' | 'neutral' }
> = {
  technicalHarmonizationGap: { tag: 'HARMONIZATION GAP', tone: 'warn' },
  sharedPost2023Defect: { tag: 'SHARED DEFECT', tone: 'fail' },
  intentionalEasternTradition: { tag: 'EASTERN TRADITION', tone: 'neutral' },
}

const VOCARE_DIMENSION_SHORT: Record<string, string> = {
  DIFF1: 'Dim. 1 · Prescription',
  DIFF2: 'Dim. 2 · Age & Imputability',
  DIFF3: 'Dim. 3 · Imposition & Decrees',
  DIFF4: 'Dim. 4 · Censures & Remission',
  DIFF5: 'Dim. 5 · Delict Scope',
}

/** Exact 1:1 mapping from each Vocare Peccatores finding ID to its verified Lean 4 theorem. */
const VOCARE_THEOREM_MAP: Record<string, string> = {
  diff1_lay_public_sexual_1398s2_vs_1453s7: 'z3_replay_diff1_lay_public_sexual_1398s2_vs_1453s7',
  diff1_stipend_profit_1383_vs_1449s1n3: 'z3_replay_diff1_stipend_profit_1383_vs_1449s1n3',
  diff1_economic_delict_1393s2_vs_1466s2: 'z3_replay_diff1_economic_delict_1393s2_vs_1466s2',
  diff1_shared_mid_trial_suspension_cap: 'z3_replay_diff1_shared_mid_trial_expiry',
  diff1_shared_lay_minor_abuse_pre_adulthood_expiry:
    'z3_replay_diff1_shared_lay_minor_abuse_pre_adulthood_expiry',
  diff2_age_exemption_gap_14_15: 'age_exemption_gap_iff_14_or_15',
  diff2_general_culpa_imputability_1321s3_vs_1414s2: 'adult_culpability_divergence_iff',
  diff2_presumption_imputability_vs_dolus_1321s4_vs_1414s3:
    'z3_replay_diff2_presumption_divergence',
  diff2_mitigation_judicial_abstention_1324_vs_1415: 'z3_replay_diff2_mitigation_abstention',
  diff3_zero_latae_sententiae_1314_vs_1408: 'z3_replay_diff3_zero_latae_sententiae',
  diff3_extrajudicial_decree_ceiling_1342s2_vs_1402s3:
    'z3_replay_diff3_extrajudicial_decree_ceiling',
  diff3_cleric_marriage_mandatory_deposition_1394s1_vs_1453s2:
    'z3_replay_diff3_cleric_marriage_inversion',
  diff3_pre_trial_spontaneous_confession_abstention_1341_vs_1403:
    'z3_replay_diff3_pre_trial_spontaneous_abstention',
  diff4_minor_excomm_vs_interdict_1332_vs_1431: 'z3_replay_diff4_minor_excomm_vs_interdict',
  diff4_patriarchal_synod_reservation_1355_vs_1423:
    'z3_replay_diff4_patriarchal_synod_reservation',
  diff4_apostolic_reservation_asymmetry_1442s1_1459s1_vs_1459s3:
    'z3_replay_diff4_apostolic_reservation_asymmetry',
  diff5_confession_divulgation_non_media_1386s3_vs_1456s3:
    'z3_replay_diff5_confession_protection_cceo_broader',
  diff5_religious_concubinage_1394s2_vs_1453s6: 'z3_replay_diff5_c1453_broader_than_cic',
  diff5_negligent_office_scandal_1378s2_vs_1464s2:
    'z3_replay_diff5_negligent_office_scandal_gap',
  diff5_lay_public_sexual_scope_1398s2_vs_1453s7: 'z3_replay_diff5_c1453_broader_than_cic',
  diff5_attempt_obtain_confession_info_1386s2_vs_1456s2:
    'z3_replay_diff5_confession_protection_cceo_broader',
  diff5_general_penal_clause_1399_vs_cceo_strict_legality:
    'z3_replay_diff5_strict_legality_no_c1399',
  diff5_csam_imperfect_reason_1398s1n3_vs_1453s5n3: 'z3_replay_diff5_csam_imperfect_reason_gap',
  diff5_married_deposed_cleric_family_support_1350s2_vs_1410:
    'z3_replay_diff5_married_cleric_family_protection',
}

/** Inserts zero-width break opportunities after underscores and dots in Lean identifiers. */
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

function fmtUsd(amount: number): string {
  return `$${amount.toLocaleString('en-US')}`
}

const ASYM_THEOREMS: Record<string, string[]> = {
  'ASYM-01': ['asym01_no_second_petition_witness', 'asym01_cceo_requires_second_petition'],
  'ASYM-02': ['asym02_hierarchical_recourse_witnesses'],
  'ASYM-03': ['asym03_postulation_witnesses'],
  'ASYM-04': ['asym04_penal_age_divergence_iff'],
  'ASYM-05': ['asym05_06_ordination_witnesses'],
  'ASYM-06': ['asym05_06_ordination_witnesses'],
  'ASYM-07': ['asym07_spouse_sponsor_witness', 'asym07_unconfirmed_sponsor_witness'],
  'ASYM-08': ['asym08_minimal_voting_witness', 'asym08_celibacy_validity_witness'],
  'ASYM-09': ['asym09_novitiate_durations_disjoint'],
  'ASYM-10': ['asym10_consecrated_bishop_possession_witness'],
  'ASYM-11': ['asym11_property_prescription_witnesses'],
  'ASYM-12': ['asym12_marriage_impediment_witnesses'],
  'ASYM-13': ['asym13_conditional_and_proxy_witnesses'],
  'ASYM-14': ['asym14_form_and_abduction_witnesses'],
}

const CONV_THEOREMS: Record<string, string> = {
  'CONV-01': 'conv01_criminal_prescription_converged',
  'CONV-02': 'conv02_religious_dismissal_recourse_converged',
  'CONV-03': 'conv03_episcopal_thresholds_converged',
  'CONV-04': 'conv04_judicial_appeal_useful_days_converged',
  'CONV-05': 'conv05_marriage_age_converged',
  'CONV-06': 'conv06_custom_years_converged',
}

export const EmpiricalAuditView: React.FC<EmpiricalAuditViewProps> = ({
  data,
  onJumpToTheorem,
}) => {
  const crossref = data.crossrefAuditReport ?? null
  const vocare = data.vocareReport ?? null
  const multibook = data.multibookReport ?? null
  const cceoDeep = data.cceoDeepReport ?? null
  const blindV2 = data.blindV2Report ?? null
  const modality = data.modalityAuditReport ?? null
  const particularMatrix = data.particularLawReport ?? null
  const stress = data.noveltyStressReport ?? null
  const nonpenal = data.nonpenalBlindReport ?? null
  const consecrated = data.consecratedProcessualReport ?? null
  const finalBooks = data.finalBooksAuditReport ?? null
  const citeGraph = data.citationGraphReport ?? null

  const [vocareFilter, setVocareFilter] = useState<VocareFilter>('all')
  const [nonpenalSuiteFilter, setNonpenalSuiteFilter] = useState<
    'all' | 'dispensation_deadlocks' | 'governance_flips' | 'universal_safety_floors'
  >('all')
  const [copiedCheck, setCopiedCheck] = useState<boolean>(false)

  const confirmedDrifts = useMemo(() => {
    const entries = crossref?.detector_b_incoming_audit.entries ?? []
    return entries.filter((e) => e.triage === 'confirmed_unpatched_statutory_drift')
  }, [crossref])

  const laggingCheckpoints = useMemo(() => {
    const cps = crossref?.detector_c_edition_currency.checkpoints ?? []
    return cps.filter((c) => !c.is_current_on_vatican_va)
  }, [crossref])

  const flatVocareFindings = useMemo(() => {
    const rows: { dimId: string; witness: VocareWitnessEntry }[] = []
    for (const dim of vocare?.dimensions ?? []) {
      for (const witness of dim.witnesses) {
        rows.push({ dimId: dim.id, witness })
      }
    }
    return rows
  }, [vocare])

  const filteredVocareFindings = useMemo(() => {
    if (vocareFilter === 'all') return flatVocareFindings
    return flatVocareFindings.filter((r) => r.witness.classification === vocareFilter)
  }, [flatVocareFindings, vocareFilter])

  const leanCheckSnippet = `import CanonLaw.FullCorpusAudit
import CanonLaw.VocarePeccatoresAudit
import CanonLaw.MultiBookBlindHunter
import CanonLaw.AuthenticInterpretationsComplete
import CanonLaw.EasternCatalog
import CanonLaw.EasternCodeCore
import CanonLaw.BlindDiscoveryV2
import CanonLaw.CorpusModalityAudit
import CanonLaw.ParticularLawMatrix
import CanonLaw.NonPenalBlindAudit
import CanonLaw.ConsecratedAndProcessualAudit
import CanonLaw.FinalBooksBlindAudit
import CanonLaw.CitationGraphAudit
import CanonLaw.DossierCertificateBridge
import CanonLaw.RotaSignaturaBenchmark
import CanonLaw.JurisprudenceBenchmarkV2

#check CanonLaw.FullCorpusAudit.confirmed_unpatched_drifts_exact_count
#check CanonLaw.FullCorpusAudit.cceo_1380_sole_broken_structural_item_pointer
#check CanonLaw.FullCorpusAudit.vatican_web_edition_lag_exact_counts
#check CanonLaw.VocarePeccatoresAudit.audit_ledger_exact_classification_counts
#check CanonLaw.VocarePeccatoresAudit.z3_replay_diff5_csam_imperfect_reason_gap
#check CanonLaw.VocarePeccatoresAudit.age_exemption_gap_iff_14_or_15
#check CanonLaw.MultiBookBlindHunter.intersectionA_three_way_usd_split_exact_bands
#check CanonLaw.MultiBookBlindHunter.intersectionB_patriarch_over_diocesan_bishop_exact_iff
#check CanonLaw.AuthenticInterpretationsComplete.complete_exact_book_distribution
#check CanonLaw.EasternCatalog.totalDualCodeCanons_eq_3298
#check CanonLaw.EasternCodeCore.patriarchal_autonomous_band_universal_exact
#check CanonLaw.BlindDiscoveryV2.z3_C1_invisible_eastern_catholic_trap
#check CanonLaw.BlindDiscoveryV2.z3_D1_age_80_interregnum_boundary
#check CanonLaw.BlindDiscoveryV2.z3_D3b_post2007_permanent_two_thirds_invariant
#check CanonLaw.CorpusModalityAudit.cceo_higher_invalidity_density_than_cic
#check CanonLaw.CorpusModalityAudit.asym09_novitiate_durations_disjoint
#check CanonLaw.ParticularLawMatrix.z3_P4_kirchenaustritt_dual_status_and_relocation_paradox
#check CanonLaw.ParticularLawMatrix.universal_floor_particular_law_never_invalidates_above_16M_14F
#check CanonLaw.NonPenalBlindAudit.census_totals_exact_3298
#check CanonLaw.NonPenalBlindAudit.gov01_taxation_orthogonal_two_way_validity_flip
#check CanonLaw.NonPenalBlindAudit.disp05_eparchial_monastery_vow_casus_perplexus_deadlock
#check CanonLaw.ConsecratedAndProcessualAudit.consecrated_and_processual_master_certificate
#check CanonLaw.FinalBooksBlindAudit.final_books_master_summary_certificate
#check CanonLaw.CitationGraphAudit.citation_graph_exact_node_and_edge_totals
#check CanonLaw.CitationGraphAudit.citation_graph_degree_handshaking_verified
#check CanonLaw.DossierCertificateBridge.dossier_bridge_universal_soundness_certificate_v5
#check CanonLaw.JurisprudenceBenchmarkV2.combined_36_case_benchmark_100_percent_concordance`

  const multibookRows = useMemo(() => {
    if (!multibook) return []
    const a = multibook.intersections.intersection_A.findings
    const b = multibook.intersections.intersection_B.findings
    const smallBand = a.A4_same_diocese_three_way_usd_threshold_split.bands.small_diocese_under_500k
    const largeBand = a.A4_same_diocese_three_way_usd_threshold_split.bands.large_diocese_500k_plus

    return [
      {
        id: 'A1',
        intersectionTag: 'INT. A · ALIENATION',
        intersectionTone: 'warn' as const,
        statusTag: 'SAT + UNSAT',
        statusTone: 'warn' as const,
        title: 'Civil-Valid, Canonically Invalid, Criminally Unpunished Alienation Gap',
        canons: 'CIC Book II c. 638 §4; Book V cc. 1292 §3, 1296; 2021 Book VI c. 1376 §§1–2',
        summary: a.A1_civil_valid_canonical_null_criminal_gap.description,
        extraNote: `Exact culpability boundary (${a.A1_culpability_boundary_verified.property})`,
        theorems: [
          'certA1_civil_valid_canonical_null_criminal_gap',
          'intersectionA_culpability_threshold_exact',
          'intersectionA_c1292_3_divisible_omission_invalidates_religious',
        ],
      },
      {
        id: 'A2',
        intersectionTag: 'INT. A · ALIENATION',
        intersectionTone: 'warn' as const,
        statusTag: 'SAT',
        statusTone: 'warn' as const,
        title: 'Inverse Duality: Canonically Valid Yet Criminally Penalized (c. 1298 vs. c. 1376)',
        canons: 'CIC Book I c. 10; Book V c. 1298; 2021 Book VI c. 1376 §1 n. 2°',
        summary: a.A2_valid_yet_criminally_punished_c1298_c1376.description,
        extraNote: null,
        theorems: ['certA2_valid_yet_criminally_punished'],
      },
      {
        id: 'A3',
        intersectionTag: 'INT. A · ALIENATION',
        intersectionTone: 'warn' as const,
        statusTag: 'SAT',
        statusTone: 'fail' as const,
        title: 'Sede Vacante Double-Veto Stall & Ten-Day Remonstratio Trap',
        canons: 'CIC Book II cc. 428 §1, 615, 638 §4; Book VII cc. 1734 §2, 1737 §2',
        summary: a.A3_sede_vacante_double_veto_and_recourse_trap.description,
        extraNote: null,
        theorems: [
          'certA3_sede_vacante_double_veto_and_recourse_trap',
          'intersectionA_sede_vacante_blocks_c638_4_institutes',
          'intersectionA_remonstratio_ten_day_trap',
        ],
      },
      {
        id: 'A4',
        intersectionTag: 'INT. A · ALIENATION',
        intersectionTone: 'warn' as const,
        statusTag: 'EXACT BANDS',
        statusTone: 'pass' as const,
        title: 'Same-Diocese Three-Way USCCB / CICLSAL USD Threshold Split Bands',
        canons: 'CIC Book II c. 638 §§3–4 (CICLSAL); Book V c. 1292 §§1–2 (USCCB)',
        summary: a.A4_same_diocese_three_way_usd_threshold_split.description,
        extraNote: `Small diocese (< 500k Catholics): ${fmtUsd(smallBand.min_split_usd)}..${fmtUsd(smallBand.max_split_usd)} · Large diocese (≥ 500k Catholics): ${fmtUsd(largeBand.min_split_usd)}..${fmtUsd(largeBand.max_split_usd)}. Diocesan entities require Holy See permission while pontifical-right (Major Superior + Council) and diocesan-right (plus Local Ordinary consent) institutes stay below CICLSAL caps.`,
        theorems: ['intersectionA_three_way_usd_split_exact_bands'],
      },
      {
        id: 'B1',
        intersectionTag: 'INT. B · SANATIO',
        intersectionTone: 'neutral' as const,
        statusTag: 'SAT + UNSAT',
        statusTone: 'warn' as const,
        title: 'Ceased Divine-Law Papal Reservation & Patriarch vs. Diocesan Bishop Biconditional',
        canons: 'CIC cc. 1078 §2, 1165 §2; CCEO cc. 795 §2, 852',
        summary: b.B1_ceased_divine_impediment_and_patriarchal_sanation_split.description,
        extraNote: `Exhaustive biconditional isolates exactly two reserved impediments where an Eastern Patriarch outstrips a Latin Diocesan Bishop: ${b.B1_ceased_divine_impediment_and_patriarchal_sanation_split.patriarch_over_diocesan_bishop_defects.map((d) => d.defect).join(' & ')}.`,
        theorems: [
          'intersectionB_ceased_divine_impediment_papal_only',
          'certB1_apostolic_see_sanates_ceased_divine_impediment',
          'intersectionB_patriarch_over_diocesan_bishop_exact_iff',
        ],
      },
      {
        id: 'B2',
        intersectionTag: 'INT. B · SANATIO',
        intersectionTone: 'neutral' as const,
        statusTag: 'SAT OPTIMAL',
        statusTone: 'warn' as const,
        title: 'Retroactivity Boundary Window Gap [T1, T2) Upon Delayed Natural Consent',
        canons: 'CIC cc. 1161 §2, 1162 §2; CCEO cc. 848 §2, 851 §2',
        summary: b.B2_retroactivity_boundary_window_gap.description,
        extraNote: null,
        theorems: ['certB2_and_retroactivity_gap_iff'],
      },
      {
        id: 'B3',
        intersectionTag: 'INT. B · SANATIO',
        intersectionTone: 'neutral' as const,
        statusTag: 'SAT',
        statusTone: 'fail' as const,
        title: 'Mixed-Rite Ecclesia Supplet vs. Sanatio in Radice Divergence on c. 1112 Lay Delegation',
        canons: 'CIC Book I c. 144 §2; Book IV cc. 1112, 1165 §2; CCEO cc. 809 §1, 811 §1, 852',
        summary: b.B3_mixed_rite_ecclesia_supplet_vs_sanatio_split.description,
        extraNote: null,
        theorems: ['certB3_mixed_rite_ecclesia_supplet_vs_sanatio_split'],
      },
      {
        id: 'B4',
        intersectionTag: 'INT. B · SANATIO',
        intersectionTone: 'neutral' as const,
        statusTag: '4 UNSAT',
        statusTone: 'pass' as const,
        title: 'Universal Dual-Code Sanatio in Radice Safety Invariants',
        canons: 'CIC cc. 1162 §1, 1163 §2, 1165 §2; CCEO cc. 795 §2, 850 §2, 851 §1, 852',
        summary:
          'Four universal safety invariants verified UNSAT in Z3 and kernel-proved in Lean 4 across all 26 symbolic fields: active divine/natural-law impediments, absent or revoked natural consent, sacred orders below the Apostolic See, and non-bishop Local Ordinaries can never validly effect radical sanation in either Code.',
        extraNote: null,
        theorems: ['intersectionB_universal_sanatio_safety_invariants'],
      },
    ]
  }, [multibook])

  const cceoDeepRows = useMemo(() => {
    if (!cceoDeep) return []
    const m1 = cceoDeep.modules.module_1_initiation_eucharist?.findings
    const m2 = cceoDeep.modules.module_2_marriage_form_dispensation?.findings
    const m3 = cceoDeep.modules.module_3_processes_tribunals_recourse?.findings
    const m4 = cceoDeep.modules.module_4_temporal_goods_alienation?.findings
    const band = m4?.M4_patriarchal_double_max_autonomous_band

    return [
      {
        id: 'M1',
        subsystemTag: 'INITIATION & EUCHARIST',
        subsystemTone: 'pass' as const,
        statusTag: '3 SAT / 1 UNSAT',
        statusTone: 'warn' as const,
        title: 'Unified Eastern Initiation & Infant Holy Communion vs. Latin Age-of-Reason Rule',
        canons: 'CCEO cc. 675 §2, 694–697, 710; CIC cc. 849, 882, 913 §§1–2',
        summary:
          m1?.M1_infant_eucharist_ordinary_split?.description ??
          'Baptized, chrismated infants receive Holy Communion validly and licitly under CCEO cc. 697, 710, whereas CIC c. 913 §1 requires sufficient knowledge and preparation.',
        extraNote: `${m1?.M1_danger_of_death_newborn_split?.description ?? ''} Baptism remains the universal ontological gateway in both Codes (UNSAT).`,
        theorems: [
          'z3_witness_infant_eucharist_ordinary_split',
          'z3_witness_newborn_danger_of_death_split',
          'baptism_gateway_cceo_eucharist',
        ],
      },
      {
        id: 'M2a',
        subsystemTag: 'MARRIAGE FORM',
        subsystemTone: 'neutral' as const,
        statusTag: '5 SAT / 1 UNSAT',
        statusTone: 'warn' as const,
        title: 'Priestly Sacred Blessing, Orthodox Mixed Marriages & Patriarchal Ubique Terrarum Faculty',
        canons: 'CCEO cc. 828 §§1–2, 829 §3, 832, 834 §§1–2, 835; CIC cc. 1108 §§1, 3, 1127 §§1–2',
        summary:
          m2?.M2_deacon_sacred_blessing_split?.description ??
          'CCEO c. 828 §§1–2 requires a priest imparting the sacred blessing for marriage validity, excluding deacon assistance.',
        extraNote:
          'Orthodox priest blessing validates mixed Eastern–Orthodox marriages in both Codes (CCEO c. 834 §2 ↔ CIC c. 1127 §1); form dispensation under CCEO c. 835 is reserved to the Apostolic See or Patriarch for a gravissima causa; Patriarch holds personal ubique terrarum faculty (c. 829 §3).',
        theorems: [
          'z3_witness_deacon_sacred_blessing_split',
          'z3_witness_orthodox_mixed_marriage_priest_blessing_valid',
          'z3_witness_form_dispensation_reservation_split',
          'z3_witness_patriarch_ubique_terrarum_faculty',
        ],
      },
      {
        id: 'M2b',
        subsystemTag: 'DISPENSATIONS',
        subsystemTone: 'neutral' as const,
        statusTag: 'EXACT 3 / 3 UNSAT',
        statusTone: 'pass' as const,
        title: 'Patriarchal Marriage Dispensation Advantage vs. Apostolic-See Reservations',
        canons: 'CCEO cc. 152, 433, 504 §1, 505 §2, 795 §§1–3, 796 §1, 804–807; CIC cc. 1078 §§2–3, 1079 §1',
        summary:
          m2?.M2_patriarchal_dispensation_advantage_enumerated?.description ??
          'Exhaustive Z3 blocking enumeration isolates the exact three impediments dispensable by a Patriarch/Major Archbishop under CCEO c. 795 §2 yet barred to a Latin Diocesan Bishop under CIC c. 1078 §2.',
        extraNote: `Exact 3 impediments: ${(m2?.M2_patriarchal_dispensation_advantage_enumerated?.impediments ?? ['conjugicide', 'vowCongregationPatriarchal', 'vowCongregationPontifical']).join(', ')}. Sacred orders and monastic/order perpetual vows remain strictly Apostolic-See reserved (UNSAT).`,
        theorems: [
          'patriarch_dispensation_advantage_exact_enumeration',
          'patriarch_cannot_dispense_orders_or_monastic_vows_universal',
          'danger_of_death_presbyterate_reserved_both_codes',
        ],
      },
      {
        id: 'M3a',
        subsystemTag: 'TRIBUNALS',
        subsystemTone: 'warn' as const,
        statusTag: '2 SAT / 2 UNSAT',
        statusTone: 'warn' as const,
        title: 'Patriarchal Ordinary Tribunal 3rd-Instance Autonomy vs. Roman Rota & Diaspora Convergence',
        canons: 'CCEO cc. 78 §2, 1059 §§1–2, 1063 §3, 1065; CIC cc. 1417 §§1–2, 1444 §1 n. 2°',
        summary:
          m3?.M3_third_instance_routing_split?.description ??
          'Inside patriarchal territory, the Patriarchal Ordinary Tribunal adjudicates 3rd-instance appeals via rotating judicial panels (CCEO c. 1063 §3), whereas Latin 3rd-instance appeals go to the Roman Rota (CIC c. 1444 §1 n. 2°).',
        extraNote: `${m3?.M3_diaspora_third_instance_convergence?.description ?? ''} Direct recourse to the Roman Pontiff remains universally preserved in both Codes (CCEO c. 1059 ↔ CIC c. 1417, UNSAT).`,
        theorems: [
          'z3_witness_third_instance_routing_split',
          'z3_witness_diaspora_third_instance_convergence',
          'papal_primacy_universal_both_codes',
        ],
      },
      {
        id: 'M3b',
        subsystemTag: 'MMI & RECOURSE',
        subsystemTone: 'warn' as const,
        statusTag: '2 SAT / 1 UNSAT',
        statusTone: 'warn' as const,
        title: '2015 Mitis et Misericors Iesus Processus Brevior & Eastern Hierarchical Recourse',
        canons: 'CCEO cc. 999 §1, 1004, 1006, 1365, 1369, 1373 §1; CIC cc. 1734 §2, 1739',
        summary:
          m3?.M3_recourse_time_and_emendation_split?.description ??
          'Continuous 10-day remonstratio (CCEO c. 999 §1) vs. 10 useful days (CIC c. 1734 §2), prohibition on superior emendation absent particular law (CCEO c. 1004), and special bishops group for Patriarchal decrees (c. 1006).',
        extraNote:
          m3?.M3_mmi_2015_single_executable_sentence?.description ??
          'Under 2015 Mitis et Misericors Iesus, an Eparchial Bishop’s unappealed processus brevior sentence becomes executable as a single sentence (c. 1365).',
        theorems: [
          'z3_witness_mmi_2015_single_executable_sentence',
          'mmi_brevior_affirmative_iff_all_three_prerequisites',
          'z3_witness_recourse_time_and_emendation_split',
        ],
      },
      {
        id: 'M4a',
        subsystemTag: 'TEMPORAL GOODS',
        subsystemTone: 'pass' as const,
        statusTag: 'SAT OPTIMIZED',
        statusTone: 'pass' as const,
        title: 'Patriarchal Double-Maximum Autonomous Alienation Band (maxSum, 2 × maxSum]',
        canons: 'CCEO c. 1036 §§1–2; CIC c. 1292 §§1–2',
        summary:
          band?.description ??
          'Z3 Optimize synthesizes the exact band (maxSum, 2*maxSum] where Patriarch + Permanent Synod authorize eparchial alienation autonomously inside patriarchal territory while a Latin Diocesan Bishop requires Holy See license.',
        extraNote: `USCCB benchmark scale: ${fmtUsd(band?.synthesized_band_min_usd ?? 3500001)}..${fmtUsd(band?.synthesized_band_max_usd ?? 7000000)} (proved symbolically for all 0 < minSum < maxSum in patriarchal_autonomous_band_universal_exact).`,
        theorems: [
          'z3_witness_patriarchal_autonomous_band_lower_bound',
          'z3_witness_patriarchal_autonomous_band_upper_bound',
          'patriarchal_autonomous_band_universal_exact',
        ],
      },
      {
        id: 'M4b',
        subsystemTag: 'TEMPORAL GOODS',
        subsystemTone: 'pass' as const,
        statusTag: '3 SAT / 3 UNSAT',
        statusTone: 'fail' as const,
        title: 'Full-Synod Escalation Above 2 × maxSum / Ex-Voto & Diaspora Apostolic-See Mandate',
        canons: 'CCEO cc. 1036 §§3–4, 1037 n. 3°, 1038 §2; CIC c. 1292 §2',
        summary:
          m4?.M4_double_max_full_synod_escalation_boundary?.description ??
          'Above 2*maxSum or for ex-voto/precious items inside patriarchal territory, CCEO c. 1036 §3 requires the full Synod of Bishops of the Patriarchal Church; outside patriarchal territory (diaspora), CCEO c. 1036 §4 mandates Apostolic See consent above maxSum.',
        extraNote: `${m4?.M4_diaspora_c1036_4_holy_see_required?.description ?? ''} Omitting prior partial alienations (CCEO c. 1038 §2) invalidates consent universally (UNSAT).`,
        theorems: [
          'z3_witness_double_max_full_synod_escalation_boundary',
          'z3_witness_diaspora_c1036_4_holy_see_required',
          'inside_territory_above_double_or_special_requires_full_synod_universal',
          'c1038_2_omitted_prior_alienations_always_invalid',
        ],
      },
    ]
  }, [cceoDeep])

  const blindV2Rows = useMemo(() => {
    if (!blindV2) return []
    const ic = blindV2.intersections.intersection_C.findings
    const id = blindV2.intersections.intersection_D.findings

    return [
      {
        id: 'C1',
        intersectionTag: 'INT. C · SUI IURIS',
        intersectionTone: 'warn' as const,
        statusTag: 'SAT',
        statusTone: 'fail' as const,
        title: 'Invisible Eastern Catholic 25-Year Latin Parish Attendance & Marriage Invalidity Trap',
        canons: 'CIC cc. 111 §1 (2016), 112 §2, 1108 §3; CCEO cc. 29 §1, 38, 828 §1',
        summary: ic.C1_invisible_eastern_catholic_trap?.description ?? '',
        extraNote:
          'Universal invariants proved: baptism minister’s rite and prolonged attendance in another rite never alter canonical sui iuris ascription without formal transfer.',
        theorems: [
          'z3_C1_invisible_eastern_catholic_trap',
          'can112_2_long_custom_never_changes_ascription',
          'baptism_minister_rite_never_changes_catholic_child_ascription',
        ],
      },
      {
        id: 'C2',
        intersectionTag: 'INT. C · SUI IURIS',
        intersectionTone: 'warn' as const,
        statusTag: '2 SAT',
        statusTone: 'warn' as const,
        title: 'Asymmetric Widowhood Return Right & CIC c. 112 §1 n. 2° vs. CCEO c. 33 Sex Asymmetry',
        canons: 'CIC c. 112 §1 nn. 1°–2° (2016); CCEO cc. 32 §1, 33',
        summary: ic.C2a_asymmetric_widowhood_return_right?.description ?? '',
        extraNote: ic.C2b_cic112_vs_cceo33_husband_transfer_divergence?.description ?? null,
        theorems: [
          'z3_C2a_asymmetric_widowhood_return_right',
          'rescript_transfer_never_grants_unilateral_widowhood_return',
          'z3_C2b_cic112_vs_cceo33_husband_transfer_divergence',
        ],
      },
      {
        id: 'C3',
        intersectionTag: 'INT. C · SUI IURIS',
        intersectionTone: 'warn' as const,
        statusTag: 'UNSAT + SAT',
        statusTone: 'warn' as const,
        title: 'Post-2016 Married-Parents Parity vs. Residual Unwed-Mother Ascription Divergence',
        canons: '2016 De Concordia Art. 1 (CIC c. 111 §§1–3); CCEO cc. 29 §§1–2, 30',
        summary: ic.C3b_unwed_mixed_parents_ascription_divergence?.description ?? '',
        extraNote: ic.C3a_post2016_de_concordia_married_ascription_parity?.property ?? null,
        theorems: [
          'z3_C3a_post2016_de_concordia_married_ascription_parity',
          'z3_C3b_unwed_mixed_parents_ascription_divergence',
        ],
      },
      {
        id: 'C4',
        intersectionTag: 'INT. C · SUI IURIS',
        intersectionTone: 'warn' as const,
        statusTag: 'SAT',
        statusTone: 'fail' as const,
        title: 'Latin Parish Priest Assisting at Both-Eastern Marriage Without Eastern Delegation',
        canons: '2016 De Concordia Art. 7 (CIC c. 1109); CCEO cc. 829 §1, 830 §1',
        summary: ic.C4_latin_priest_both_eastern_without_delegation_invalid?.description ?? '',
        extraNote: null,
        theorems: ['z3_C4_latin_priest_both_eastern_without_delegation_invalid'],
      },
      {
        id: 'D1',
        intersectionTag: 'INT. D · CONCLAVE',
        intersectionTone: 'neutral' as const,
        statusTag: 'SAT + UNSAT',
        statusTone: 'pass' as const,
        title: 'Universi Dominici Gregis Art. 33 Age-80 Interregnum Elector Boundary',
        canons: 'Universi Dominici Gregis Art. 33 (1996); CIC c. 359',
        summary: id.D1_age_80_interregnum_boundary?.description ?? '',
        extraNote: id.D1b_age_80_on_vacancy_day_always_barred?.property ?? null,
        theorems: [
          'z3_D1_age_80_interregnum_boundary',
          'z3_D1b_age_80_on_vacancy_day_always_barred',
        ],
      },
      {
        id: 'D2',
        intersectionTag: 'INT. D · CONCLAVE',
        intersectionTone: 'neutral' as const,
        statusTag: 'SAT',
        statusTone: 'pass' as const,
        title: 'Sede Apostolica Vacante Curial Cessation Split & Major Penitentiary Continuity',
        canons: 'UDG Art. 14; Praedicate Evangelium Arts. 18, 190; CIC cc. 335, 340, 1752',
        summary: id.D2_curial_cessation_and_major_penitentiary_continuity?.description ?? '',
        extraNote: null,
        theorems: [
          'z3_D2_curial_cessation_and_major_penitentiary_continuity',
          'curial_cessation_partition_sede_vacante',
        ],
      },
      {
        id: 'D3',
        intersectionTag: 'INT. D · CONCLAVE',
        intersectionTone: 'neutral' as const,
        statusTag: '2 SAT + UNSAT',
        statusTone: 'pass' as const,
        title: '2007 Permanent Two-Thirds Supermajority Restoration & 2013 Early Conclave Opening',
        canons: 'UDG Arts. 37, 62, 75; De aliquibus mutationibus (2007); Normas nonnullas (2013)',
        summary: id.D3a_2007_supermajority_restoration_contrast?.description ?? '',
        extraNote: `${id.D3b_post2007_permanent_two_thirds_invariant?.property ?? ''} ${id.D3c_2013_normas_nonnullas_early_opening?.description ?? ''}`,
        theorems: [
          'z3_D3a_2007_supermajority_restoration_contrast',
          'z3_D3b_post2007_permanent_two_thirds_invariant',
          'z3_D3c_2013_normas_nonnullas_early_opening',
        ],
      },
      {
        id: 'D4',
        intersectionTag: 'INT. D · CONCLAVE',
        intersectionTone: 'neutral' as const,
        statusTag: 'SAT + UNSAT',
        statusTone: 'warn' as const,
        title: 'Non-Bishop Papal Elect Immediate Consecration Prerequisite for Supreme Power',
        canons: 'CIC cc. 332 §1, 1024; Universi Dominici Gregis Art. 88 (1996)',
        summary: id.D4a_non_bishop_papal_elect_power_gap?.description ?? '',
        extraNote: id.D4b_non_bishop_never_holds_power_before_consecration?.property ?? null,
        theorems: [
          'z3_D4a_non_bishop_papal_elect_power_gap',
          'z3_D4b_non_bishop_never_holds_power_before_consecration',
        ],
      },
    ]
  }, [blindV2])

  return (
    <div className="space-y-10">
      {/* ═══════════════════════════════════════════════════════════════════ */}
      {/* SECTION 1: 3,298-CANON CITATION GRAPH & UNPATCHED STATUTORY DRIFTS */}
      {/* ═══════════════════════════════════════════════════════════════════ */}
      <section className="space-y-5">
        <div className="border-b pb-2" style={{ borderColor: 'var(--ink)' }}>
          <h3 className="text-[18px] font-bold" style={{ color: 'var(--ink)' }}>
            Full-Corpus Citation Graph &amp; Confirmed Unpatched Statutory Drifts
          </h3>
          <p className="text-[14px]" style={{ color: 'var(--ink-secondary)' }}>
            {crossref
              ? `Automated cross-reference and edition-currency scan across all ${crossref.summary.total_canons_parsed.toLocaleString()} official Vatican Latin canons (${crossref.summary.cic_canons_parsed.toLocaleString()} CIC 1983 + ${crossref.summary.cceo_canons_parsed.toLocaleString()} CCEO 1990), certifying ${crossref.summary.confirmed_unpatched_statutory_drifts} confirmed unpatched 2015 matrimonial-nullity statutory drifts (${crossref.summary.confirmed_unpatched_drifts_cic} CIC Book VII + ${crossref.summary.confirmed_unpatched_drifts_cceo} CCEO), zero unpatched external penal pointer drifts, and ${crossref.summary.confirmed_vatican_web_edition_lag_canons} live vatican.va Latin web edition lags in CanonLaw/FullCorpusAudit.lean.`
              : 'Full-corpus cross-reference audit report unavailable.'}
          </p>
        </div>

        {crossref && (
          <>
            {/* Table 1A: 8 Confirmed Unpatched Statutory Drifts */}
            <div className="space-y-2.5">
              <div className="text-[15px] font-bold" style={{ color: 'var(--ink)' }}>
                Confirmed Unpatched 2015 Matrimonial-Process Statutory Drifts
              </div>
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
                    <tr
                      style={{
                        borderBottom: '1px solid var(--ink)',
                        color: 'var(--ink-secondary)',
                      }}
                    >
                      <th className="w-[14%] py-2 pr-3 font-bold">Source Canon</th>
                      <th className="w-[33%] py-2 pr-3 font-bold">Promulgated Text Citation</th>
                      <th className="w-[14%] py-2 pr-3 font-bold">Current Target</th>
                      <th className="w-[16%] py-2 pr-3 font-bold">Status</th>
                      <th className="w-[23%] py-2 font-bold">Lean Theorem</th>
                    </tr>
                  </thead>
                  <tbody>
                    {confirmedDrifts.map((entry, idx) => {
                      const thmName = entry.broken_structural_item
                        ? 'cceo_1380_sole_broken_structural_item_pointer'
                        : entry.code === 'CIC'
                          ? 'cic_2015_mitis_iudex_exact_five_drifted_canons'
                          : 'cceo_2015_mmi_exact_three_drifted_canons'

                      return (
                        <tr
                          key={entry.id}
                          style={{
                            borderBottom:
                              idx === confirmedDrifts.length - 1
                                ? undefined
                                : '1px solid var(--rule-subtle)',
                          }}
                        >
                          <td className="py-2.5 pr-3 align-top">
                            <div
                              className="font-mono-code text-[12.5px] font-bold"
                              style={{ color: 'var(--accent)' }}
                            >
                              {entry.source_ref}
                            </div>
                            <div
                              className="mt-0.5 font-mono-code text-[11px]"
                              style={{ color: 'var(--ink-muted)' }}
                            >
                              {entry.code === 'CIC' ? '2015 Mitis Iudex' : '2015 Mitis et Misericors'}
                            </div>
                          </td>
                          <td className="py-2.5 pr-3 align-top">
                            <div
                              className="font-mono-code text-[12.5px] font-bold"
                              style={{ color: 'var(--ink)' }}
                            >
                              → {entry.cited_target}
                            </div>
                            <div
                              className="mt-0.5 text-[13px] leading-snug"
                              style={{ color: 'var(--ink-secondary)' }}
                            >
                              {entry.actual_current_target_topic}
                            </div>
                          </td>
                          <td
                            className="py-2.5 pr-3 align-top font-mono-code text-[12.5px] font-bold"
                            style={{ color: 'var(--pass)' }}
                          >
                            {entry.expected_post_amendment_target}
                          </td>
                          <td className="py-2.5 pr-3 align-top">
                            <div className="flex flex-col items-start gap-1">
                              <span className="rect-tag rect-tag-fail">UNPATCHED DRIFT</span>
                              {entry.broken_structural_item && (
                                <span className="rect-tag rect-tag-fail">BROKEN ITEM TARGET</span>
                              )}
                            </div>
                          </td>
                          <td className="py-2.5 align-top">
                            <button
                              type="button"
                              onClick={() => onJumpToTheorem(thmName, 'FullCorpusAudit')}
                              className="cursor-pointer break-words text-left font-mono-code text-[11.5px] leading-snug underline [overflow-wrap:anywhere]"
                              style={{ color: 'var(--accent)' }}
                            >
                              {renderBreakableIdent(thmName)}{'\u00A0'}↗
                            </button>
                          </td>
                        </tr>
                      )
                    })}
                  </tbody>
                </table>
              </div>
            </div>

            {/* Table 1B: 3,298-Canon Citation Graph & Penal Reform Summary */}
            <div className="space-y-2.5">
              <div className="text-[15px] font-bold" style={{ color: 'var(--ink)' }}>
                3,298-Canon Citation Graph, Load-Bearing Hubs &amp; Penal Reform Pointers
              </div>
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
                    <tr
                      style={{
                        borderBottom: '1px solid var(--ink)',
                        color: 'var(--ink-secondary)',
                      }}
                    >
                      <th className="w-[12%] py-2 pr-3 font-bold">Corpus</th>
                      <th className="w-[11%] py-2 pr-3 text-right font-bold">Canons</th>
                      <th className="w-[15%] py-2 pr-3 font-bold">Citation Edges</th>
                      <th className="w-[31%] py-2 pr-3 font-bold">Load-Bearing Hubs &amp; SCC Cycles</th>
                      <th className="w-[31%] py-2 font-bold">Incoming-Pointer &amp; Edition Audit</th>
                    </tr>
                  </thead>
                  <tbody>
                    <tr style={{ borderBottom: '1px solid var(--rule-subtle)' }}>
                      <td className="py-2.5 pr-3 align-top font-bold" style={{ color: 'var(--ink)' }}>
                        CIC 1983
                      </td>
                      <td className="py-2.5 pr-3 text-right align-top font-mono-code text-[12.5px]">
                        {crossref.cic_graph.canons_parsed.toLocaleString()}
                      </td>
                      <td
                        className="py-2.5 pr-3 align-top font-mono-code text-[12px]"
                        style={{ color: 'var(--ink-secondary)' }}
                      >
                        <div>{crossref.cic_graph.unique_point_edges} point</div>
                        <div style={{ color: 'var(--ink-muted)' }}>
                          {crossref.cic_graph.unique_all_edges_incl_ranges} incl. ranges
                        </div>
                      </td>
                      <td className="py-2.5 pr-3 align-top text-[13px]" style={{ color: 'var(--ink-secondary)' }}>
                        <div>
                          <strong style={{ color: 'var(--ink)' }}>#1 Hub:</strong>{' '}
                          <span className="font-mono-code text-[12px]" style={{ color: 'var(--accent)' }}>
                            c. {crossref.cic_graph.top_15_hubs[0]?.canon}
                          </span>{' '}
                          (in-degree {crossref.cic_graph.top_15_hubs[0]?.point_in_degree}), followed by{' '}
                          <span className="font-mono-code text-[12px]">c. 312</span> (9),{' '}
                          <span className="font-mono-code text-[12px]">cc. 615, 682</span> (6).
                        </div>
                        <div className="mt-1">
                          <strong style={{ color: 'var(--ink)' }}>
                            {crossref.cic_graph.nontrivial_sccs.length} SCC cycles:
                          </strong>{' '}
                          led by{' '}
                          <span className="font-mono-code text-[11.5px]">
                            [{crossref.cic_graph.nontrivial_sccs[0]?.join(', ')}]
                          </span>
                          .
                        </div>
                      </td>
                      <td className="py-2.5 align-top text-[13px]" style={{ color: 'var(--ink-secondary)' }}>
                        <div>
                          <strong style={{ color: 'var(--accent)' }}>
                            {crossref.summary.confirmed_unpatched_drifts_cic}
                          </strong>{' '}
                          unpatched 2015 <em>Mitis Iudex</em> drifts;{' '}
                          <strong style={{ color: 'var(--pass)' }}>0</strong> unpatched into 2021{' '}
                          <em>Pascite Gregem Dei</em> (c. 695 §1 patched by 2022 <em>Recognitum</em>; 4/4 intact).
                        </div>
                        <div className="mt-1">
                          0 broken § / 0 broken n. targets ·{' '}
                          <strong>{crossref.summary.confirmed_vatican_web_edition_lag_cic}</strong>{' '}
                          <span className="font-mono-code text-[12px]">vatican.va</span> web lags.
                        </div>
                      </td>
                    </tr>

                    <tr style={{ borderBottom: '1px solid var(--rule-subtle)' }}>
                      <td className="py-2.5 pr-3 align-top font-bold" style={{ color: 'var(--ink)' }}>
                        CCEO 1990
                      </td>
                      <td className="py-2.5 pr-3 text-right align-top font-mono-code text-[12.5px]">
                        {crossref.cceo_graph.canons_parsed.toLocaleString()}
                      </td>
                      <td
                        className="py-2.5 pr-3 align-top font-mono-code text-[12px]"
                        style={{ color: 'var(--ink-secondary)' }}
                      >
                        <div>{crossref.cceo_graph.unique_point_edges} point</div>
                        <div style={{ color: 'var(--ink-muted)' }}>
                          {crossref.cceo_graph.unique_all_edges_incl_ranges} incl. ranges
                        </div>
                      </td>
                      <td className="py-2.5 pr-3 align-top text-[13px]" style={{ color: 'var(--ink-secondary)' }}>
                        <div>
                          <strong style={{ color: 'var(--ink)' }}>Co-#1 Hubs:</strong>{' '}
                          <span className="font-mono-code text-[12px]" style={{ color: 'var(--accent)' }}>
                            cc. 149 &amp; 1283
                          </span>{' '}
                          (in-degree 5 each), followed by{' '}
                          <span className="font-mono-code text-[12px]">cc. 497, 762, 1062, 1187, 1391</span> (4).
                        </div>
                        <div className="mt-1">
                          <strong style={{ color: 'var(--ink)' }}>
                            {crossref.cceo_graph.nontrivial_sccs.length} SCC cycles:
                          </strong>{' '}
                          <span className="font-mono-code text-[11.5px]">
                            {crossref.cceo_graph.nontrivial_sccs.map((c) => `[${c.join(', ')}]`).join(', ')}
                          </span>
                          .
                        </div>
                      </td>
                      <td className="py-2.5 align-top text-[13px]" style={{ color: 'var(--ink-secondary)' }}>
                        <div>
                          <strong style={{ color: 'var(--accent)' }}>
                            {crossref.summary.confirmed_unpatched_drifts_cceo}
                          </strong>{' '}
                          unpatched 2015 <em>Mitis et Misericors</em> drifts;{' '}
                          <strong style={{ color: 'var(--pass)' }}>0</strong> unpatched into 2023{' '}
                          <em>Vocare Peccatores</em> (8/8 external pointers intact).
                        </div>
                        <div className="mt-1">
                          0 broken § / <strong style={{ color: 'var(--accent)' }}>2 broken n.</strong>{' '}
                          (c. 1380 → c. 1359 nn. 2–3) ·{' '}
                          <strong>{crossref.summary.confirmed_vatican_web_edition_lag_cceo}</strong>{' '}
                          <span className="font-mono-code text-[12px]">vatican.va</span> web lags.
                        </div>
                      </td>
                    </tr>

                    <tr style={{ backgroundColor: 'var(--bg-subtle)' }}>
                      <td className="py-2.5 pr-3 align-top font-bold" style={{ color: 'var(--ink)' }}>
                        Combined
                      </td>
                      <td className="py-2.5 pr-3 text-right align-top font-mono-code text-[12.5px] font-bold">
                        {crossref.summary.total_canons_parsed.toLocaleString()}
                      </td>
                      <td className="py-2.5 pr-3 align-top font-mono-code text-[12px] font-bold">
                        <div>
                          {(
                            crossref.cic_graph.unique_point_edges +
                            crossref.cceo_graph.unique_point_edges
                          ).toLocaleString()}{' '}
                          point
                        </div>
                        <div style={{ color: 'var(--ink-muted)' }}>
                          {(
                            crossref.cic_graph.unique_all_edges_incl_ranges +
                            crossref.cceo_graph.unique_all_edges_incl_ranges
                          ).toLocaleString()}{' '}
                          incl. ranges
                        </div>
                      </td>
                      <td className="py-2.5 pr-3 align-top text-[13px]" style={{ color: 'var(--ink)' }}>
                        <strong>
                          {crossref.cic_graph.nontrivial_sccs.length +
                            crossref.cceo_graph.nontrivial_sccs.length}{' '}
                          nontrivial SCC cycles
                        </strong>{' '}
                        across both Codes · 100% of official Latin canons parsed.
                      </td>
                      <td className="py-2.5 align-top text-[13px]" style={{ color: 'var(--ink)' }}>
                        <strong>{crossref.summary.confirmed_unpatched_statutory_drifts}</strong> unpatched
                        drifts · <strong>{crossref.summary.historical_drifts_subsequently_patched}</strong>{' '}
                        patched · <strong>{crossref.summary.verified_intact_penal_incoming_pointers}</strong>{' '}
                        intact penal pointers ·{' '}
                        <strong>{crossref.summary.confirmed_vatican_web_edition_lag_canons}</strong> web lags.
                      </td>
                    </tr>
                  </tbody>
                </table>
              </div>

              <div className="flex flex-wrap items-center gap-x-4 gap-y-1 text-[13px]">
                <span className="font-bold" style={{ color: 'var(--ink-secondary)' }}>
                  Verified graph &amp; drift theorems:
                </span>
                {[
                  'total_official_canons_parsed_eq_3298',
                  'confirmed_unpatched_drifts_exact_count',
                  'all_confirmed_unpatched_drifts_are_from_2015_marriage_reforms',
                  'zero_unpatched_drifts_into_2021_pascite_and_2023_vocare',
                  'blast_radius_hubs_and_citation_cycles_certified',
                  'cic_c1336_dominates_top15_hubs',
                ].map((thm) => (
                  <button
                    key={thm}
                    type="button"
                    onClick={() => onJumpToTheorem(thm, 'FullCorpusAudit')}
                    className="cursor-pointer font-mono-code text-[12px] underline"
                    style={{ color: 'var(--accent)' }}
                  >
                    {thm}{'\u00A0'}↗
                  </button>
                ))}
              </div>
            </div>

            {/* Collapsible Table: 38 Live vatican.va Latin Edition Lags */}
            <details className="details-90s">
              <summary>
                <span className="details-caret">
                  Official <code className="font-mono-code text-[12.5px]">vatican.va</code> Post-2015/2022
                  Latin Web Edition Lags — {crossref.detector_c_edition_currency.total_lagging_canons} Canons
                  Across {crossref.detector_c_edition_currency.lagging_checkpoints} Checkpoints (39 Total with
                  1998 CCEO c. 598 §2)
                </span>
                <span className="rect-tag rect-tag-warn">WEB EDITION LAG</span>
              </summary>
              <div className="space-y-3 p-3">
                <p className="text-[13.5px]" style={{ color: 'var(--ink-secondary)' }}>
                  Among {crossref.detector_c_edition_currency.total_checkpoints} post-2015/2022 enactment
                  checkpoints audited on official <code className="font-mono-code text-[12px]">vatican.va</code>{' '}
                  Latin pages, {crossref.detector_c_edition_currency.current_checkpoints} are verified
                  current (including 2015 <em>Mitis Iudex</em>, 2021 <em>Pascite Gregem Dei</em>, and
                  2023 <em>Vocare Peccatores</em>), while{' '}
                  <strong>{crossref.detector_c_edition_currency.total_lagging_canons} canons</strong> (
                  {crossref.detector_c_edition_currency.lagging_cic_canons} CIC +{' '}
                  {crossref.detector_c_edition_currency.lagging_cceo_canons} CCEO) still display
                  pre-amendment Latin text from 2015 <em>Mitis et Misericors Iesus</em> and 2022{' '}
                  <em>Competentias quasdam decernere</em> (together with the 1998 <em>Ad Tuendam Fidem</em>{' '}
                  omission on CCEO c. 598 §2 documented in Section 11, totaling{' '}
                  <strong>39 deduplicated web lags</strong> across 19 checkpoints).
                </p>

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
                      <tr
                        style={{
                          borderBottom: '1px solid var(--ink)',
                          color: 'var(--ink-secondary)',
                        }}
                      >
                        <th className="w-[10%] py-1.5 pr-2 font-bold">Code</th>
                        <th className="w-[30%] py-1.5 pr-3 font-bold">Enactment</th>
                        <th className="w-[17%] py-1.5 pr-3 font-bold">Canon Scope</th>
                        <th className="w-[8%] py-1.5 pr-3 text-right font-bold">Canons</th>
                        <th className="w-[35%] py-1.5 font-bold">Observed Live Text Lag</th>
                      </tr>
                    </thead>
                    <tbody>
                      {laggingCheckpoints.map((cp, idx) => (
                        <tr
                          key={`${cp.code}-${cp.canon_scope}-${idx}`}
                          style={{
                            borderBottom:
                              idx === laggingCheckpoints.length - 1
                                ? undefined
                                : '1px solid var(--rule-subtle)',
                          }}
                        >
                          <td className="py-1.5 pr-2 align-top">
                            <span
                              className={`rect-tag ${cp.code === 'CCEO' ? 'rect-tag-warn' : 'rect-tag-neutral'}`}
                            >
                              {cp.code}
                            </span>
                          </td>
                          <td className="py-1.5 pr-3 align-top" style={{ color: 'var(--ink)' }}>
                            <span className="font-mono-code text-[11.5px]" style={{ color: 'var(--ink-muted)' }}>
                              {cp.enactment_year}
                            </span>{' '}
                            <span className="italic">{cp.enactment}</span>
                          </td>
                          <td
                            className="py-1.5 pr-3 align-top font-mono-code text-[12px] font-bold"
                            style={{ color: 'var(--accent)' }}
                          >
                            {cp.canon_scope}
                          </td>
                          <td className="py-1.5 pr-3 text-right align-top font-mono-code text-[12px] font-bold">
                            {cp.canon_count}
                          </td>
                          <td
                            className="py-1.5 align-top text-[13px]"
                            style={{ color: 'var(--ink-secondary)' }}
                          >
                            {cp.evidence_note}
                          </td>
                        </tr>
                      ))}
                    </tbody>
                  </table>
                </div>

                <div className="flex flex-wrap items-center gap-x-4 gap-y-1 text-[13px]">
                  <span className="font-bold" style={{ color: 'var(--ink-secondary)' }}>
                    Verified edition-currency theorems:
                  </span>
                  {[
                    'vatican_web_edition_lag_exact_counts',
                    'vatican_web_lags_concentrated_in_2015_mmi_and_2022_competentias',
                  ].map((thm) => (
                    <button
                      key={thm}
                      type="button"
                      onClick={() => onJumpToTheorem(thm, 'FullCorpusAudit')}
                      className="cursor-pointer font-mono-code text-[12px] underline"
                      style={{ color: 'var(--accent)' }}
                    >
                      {thm}{'\u00A0'}↗
                    </button>
                  ))}
                </div>
              </div>
            </details>
          </>
        )}
      </section>

      {/* ═══════════════════════════════════════════════════════════════════ */}
      {/* SECTION 2: 2023 VOCARE PECCATORES VS. 2021 PASCITE GREGEM DEI      */}
      {/* ═══════════════════════════════════════════════════════════════════ */}
      <section className="space-y-4">
        <div className="border-b pb-2" style={{ borderColor: 'var(--ink)' }}>
          <h3 className="text-[18px] font-bold" style={{ color: 'var(--ink)' }}>
            2023 Vocare Peccatores vs. 2021 Pascite Gregem Dei Differential Audit
          </h3>
          <p className="text-[14px]" style={{ color: 'var(--ink-secondary)' }}>
            {vocare
              ? `Independent per-code Z3 ${vocare.z3_version} differential audit (${vocare.total_smt_checks} checks: ${vocare.total_sat_checks} SAT / ${vocare.total_unsat_proofs} UNSAT${typeof vocare.total_elapsed_ms === 'number' ? ` in ${vocare.total_elapsed_ms.toFixed(1)} ms` : ''}) comparing all ${vocare.vocare_peccatores_amended_canon_count} CCEO canons amended by Vocare peccatores (signed ${vocare.vocare_peccatores_signed}, effective ${vocare.vocare_peccatores_effective}) against 2021 revised CIC Book VI, certifying ${vocare.total_witnesses} findings (${vocare.classification_summary.technicalHarmonizationGap} technical harmonization gaps, ${vocare.classification_summary.sharedPost2023Defect} shared post-2023 defects, and ${vocare.classification_summary.intentionalEasternTradition} intentional Eastern traditions) in ${vocare.lean_certificate_path}.`
              : 'Vocare Peccatores differential audit report unavailable.'}
          </p>
        </div>

        {vocare && (
          <>
            {/* Filter bar — zero parenthetical counts in buttons */}
            <div
              className="flex flex-wrap items-center justify-between gap-2 border p-2.5"
              style={{ borderColor: 'var(--rule)', backgroundColor: 'var(--bg-subtle)' }}
            >
              <div className="flex flex-wrap items-center gap-1.5">
                <span className="mr-1 text-[14px] font-bold" style={{ color: 'var(--ink-secondary)' }}>
                  Classification:
                </span>
                {(
                  [
                    ['all', 'All'],
                    ['technicalHarmonizationGap', 'Technical Harmonization Gaps'],
                    ['sharedPost2023Defect', 'Shared Post-2023 Defects'],
                    ['intentionalEasternTradition', 'Intentional Eastern Traditions'],
                  ] as [VocareFilter, string][]
                ).map(([key, label]) => (
                  <button
                    key={key}
                    type="button"
                    onClick={() => setVocareFilter(key)}
                    className={`btn-90s ${vocareFilter === key ? 'btn-90s-active' : ''}`}
                  >
                    {label}
                  </button>
                ))}
              </div>
              <span className="font-mono-code text-[12.5px]" style={{ color: 'var(--ink-muted)' }}>
                {filteredVocareFindings.length} of {flatVocareFindings.length}
              </span>
            </div>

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
                  <tr
                    style={{
                      borderBottom: '1px solid var(--ink)',
                      color: 'var(--ink-secondary)',
                    }}
                  >
                    <th className="w-[37%] py-2 pr-3 font-bold">Finding &amp; Statutory Contrast</th>
                    <th className="w-[14%] py-2 pr-3 font-bold">CIC 2021</th>
                    <th className="w-[15%] py-2 pr-3 font-bold">CCEO 2023</th>
                    <th className="w-[15%] py-2 pr-3 font-bold">Classification</th>
                    <th className="w-[19%] py-2 font-bold">Lean Theorem</th>
                  </tr>
                </thead>
                <tbody>
                  {filteredVocareFindings.map(({ dimId, witness }, idx) => {
                    const clsMeta = VOCARE_CLASS_META[witness.classification]
                    const thmName =
                      VOCARE_THEOREM_MAP[witness.id] ?? 'audit_ledger_exact_classification_counts'

                    return (
                      <tr
                        key={witness.id}
                        style={{
                          borderBottom:
                            idx === filteredVocareFindings.length - 1
                              ? undefined
                              : '1px solid var(--rule-subtle)',
                        }}
                      >
                        <td className="py-2.5 pr-3 align-top">
                          <div
                            className="font-mono-code text-[11px]"
                            style={{ color: 'var(--ink-muted)' }}
                          >
                            {VOCARE_DIMENSION_SHORT[dimId] ?? dimId}
                          </div>
                          <div className="mt-0.5 font-bold leading-snug" style={{ color: 'var(--ink)' }}>
                            {witness.label}
                          </div>
                          <div
                            className="mt-1 text-[13px] leading-snug"
                            style={{ color: 'var(--ink-secondary)' }}
                          >
                            {witness.explanation}
                          </div>
                        </td>
                        <td
                          className="py-2.5 pr-3 align-top font-mono-code text-[11.5px] leading-snug"
                          style={{ color: 'var(--accent)' }}
                        >
                          {witness.cic_canons}
                        </td>
                        <td
                          className="py-2.5 pr-3 align-top font-mono-code text-[11.5px] leading-snug"
                          style={{ color: 'var(--ink)' }}
                        >
                          {witness.cceo_canons}
                        </td>
                        <td className="py-2.5 pr-3 align-top">
                          <span className={`rect-tag rect-tag-${clsMeta.tone}`}>{clsMeta.tag}</span>
                        </td>
                        <td className="py-2.5 align-top">
                          <button
                            type="button"
                            onClick={() => onJumpToTheorem(thmName, 'VocarePeccatoresAudit')}
                            className="cursor-pointer break-words text-left font-mono-code text-[11.5px] leading-snug underline [overflow-wrap:anywhere]"
                            style={{ color: 'var(--accent)' }}
                          >
                            {renderBreakableIdent(thmName)}{'\u00A0'}↗
                          </button>
                        </td>
                      </tr>
                    )
                  })}
                </tbody>
              </table>
            </div>

            <div className="flex flex-wrap items-center gap-x-4 gap-y-1 text-[13px]">
              <span className="font-bold" style={{ color: 'var(--ink-secondary)' }}>
                Verified summary &amp; universal theorems:
              </span>
              {[
                'vocare_amended_count',
                'cceo_1413_not_amended',
                'prescription_divergence_exact_characterization',
                'prescription_asymmetry_universal_window',
                'lay_minor_abuse_expires_before_adulthood_for_young_victims',
                'harmonized_delict_scope_divergence_iff',
                'audit_ledger_exact_classification_counts',
              ].map((thm) => (
                <button
                  key={thm}
                  type="button"
                  onClick={() => onJumpToTheorem(thm, 'VocarePeccatoresAudit')}
                  className="cursor-pointer font-mono-code text-[12px] underline"
                  style={{ color: 'var(--accent)' }}
                >
                  {thm}{'\u00A0'}↗
                </button>
              ))}
            </div>
          </>
        )}
      </section>

      {/* ═══════════════════════════════════════════════════════════════════ */}
      {/* SECTION 3: MULTI-BOOK ATOMIC Z3 FINDINGS                           */}
      {/* ═══════════════════════════════════════════════════════════════════ */}
      <section className="space-y-4">
        <div className="border-b pb-2" style={{ borderColor: 'var(--ink)' }}>
          <h3 className="text-[18px] font-bold" style={{ color: 'var(--ink)' }}>
            Multi-Book Atomic Z3 Findings
          </h3>
          <p className="text-[14px]" style={{ color: 'var(--ink-secondary)' }}>
            {multibook
              ? `Multi-actor Z3 ${multibook.z3_version} synthesis over ${multibook.total_symbolic_variables} independent atomic symbolic variables (${multibook.intersections.intersection_A.symbolic_variable_count} in Intersection A + ${multibook.intersections.intersection_B.symbolic_variable_count} in Intersection B${typeof multibook.total_elapsed_ms === 'number' ? `, solved in ${multibook.total_elapsed_ms.toFixed(1)} ms` : ''}), with every concrete witness, USD split band, and universal UNSAT safety invariant kernel-certified in ${multibook.lean_certificate_module}.`
              : 'Multi-book Z3 audit report unavailable.'}
          </p>
        </div>

        {multibook && (
          <>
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
                  <tr
                    style={{
                      borderBottom: '1px solid var(--ink)',
                      color: 'var(--ink-secondary)',
                    }}
                  >
                    <th className="w-[15%] py-2 pr-3 font-bold">Finding &amp; Scope</th>
                    <th className="w-[61%] py-2 pr-4 font-bold">Multi-Book Interaction &amp; Certified Bounds</th>
                    <th className="w-[24%] py-2 font-bold">Lean 4 Certificates</th>
                  </tr>
                </thead>
                <tbody>
                  {multibookRows.map((row, idx) => (
                    <tr
                      key={row.id}
                      style={{
                        borderBottom:
                          idx === multibookRows.length - 1
                            ? undefined
                            : '1px solid var(--rule-subtle)',
                      }}
                    >
                      <td className="py-2.5 pr-3 align-top">
                        <div
                          className="font-mono-code text-[13px] font-bold"
                          style={{ color: 'var(--accent)' }}
                        >
                          {row.id}
                        </div>
                        <div className="mt-1 flex flex-col items-start gap-1">
                          <span className={`rect-tag rect-tag-${row.intersectionTone}`}>
                            {row.intersectionTag}
                          </span>
                          <span className={`rect-tag rect-tag-${row.statusTone}`}>
                            {row.statusTag}
                          </span>
                        </div>
                      </td>
                      <td className="py-2.5 pr-4 align-top">
                        <div className="font-bold leading-snug" style={{ color: 'var(--ink)' }}>
                          {row.title}
                        </div>
                        <div
                          className="mt-0.5 font-mono-code text-[11.5px]"
                          style={{ color: 'var(--ink-muted)' }}
                        >
                          {row.canons}
                        </div>
                        <div
                          className="mt-1 text-[13px] leading-snug"
                          style={{ color: 'var(--ink-secondary)' }}
                        >
                          {row.summary}
                        </div>
                        {row.extraNote && (
                          <div
                            className="mt-1.5 border-l-2 pl-2.5 text-[13px] leading-snug"
                            style={{ borderColor: 'var(--rule-strong)', color: 'var(--ink)' }}
                          >
                            {row.extraNote}
                          </div>
                        )}
                      </td>
                      <td className="py-2.5 align-top">
                        <div className="flex flex-col items-start gap-1.5">
                          {row.theorems.map((thm) => (
                            <button
                              key={thm}
                              type="button"
                              onClick={() => onJumpToTheorem(thm, 'MultiBookBlindHunter')}
                              className="cursor-pointer break-words text-left font-mono-code text-[11.5px] leading-snug underline [overflow-wrap:anywhere]"
                              style={{ color: 'var(--accent)' }}
                            >
                              {renderBreakableIdent(thm)}{'\u00A0'}↗
                            </button>
                          ))}
                        </div>
                      </td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
          </>
        )}
      </section>

      {/* ═══════════════════════════════════════════════════════════════════ */}
      {/* SECTION 4: DEEP CCEO 1990 COMPARATIVE CORE & Z3 REPLAY             */}
      {/* ═══════════════════════════════════════════════════════════════════ */}
      <section className="space-y-4">
        <div className="border-b pb-2" style={{ borderColor: 'var(--ink)' }}>
          <h3 className="text-[18px] font-bold" style={{ color: 'var(--ink)' }}>
            Deep CCEO 1990 Institutional Core &amp; Z3 Comparative Replay
          </h3>
          <p className="text-[14px]" style={{ color: 'var(--ink-secondary)' }}>
            {cceoDeep
              ? `Comparative Z3 ${cceoDeep.z3_version} synthesis over ${cceoDeep.total_symbolic_variables} symbolic variables across ${cceoDeep.total_queries} queries (${cceoDeep.sat_witness_queries} SAT witnesses / Optimize bounds + ${cceoDeep.unsat_invariant_proofs} universal UNSAT proofs${typeof cceoDeep.total_elapsed_ms === 'number' ? ` in ${cceoDeep.total_elapsed_ms.toFixed(1)} ms` : ''}), independently certified across four Eastern institutional subsystems in ${cceoDeep.lean_kernel_module}.`
              : 'Deep CCEO comparative report unavailable.'}
          </p>
        </div>

        {cceoDeep && (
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
                <tr
                  style={{
                    borderBottom: '1px solid var(--ink)',
                    color: 'var(--ink-secondary)',
                  }}
                >
                  <th className="w-[17%] py-2 pr-3 font-bold">Subsystem &amp; Scope</th>
                  <th className="w-[59%] py-2 pr-4 font-bold">East–West Comparative Findings &amp; Bounds</th>
                  <th className="w-[24%] py-2 font-bold">Lean 4 Certificates</th>
                </tr>
              </thead>
              <tbody>
                {cceoDeepRows.map((row, idx) => (
                  <tr
                    key={row.id}
                    style={{
                      borderBottom:
                        idx === cceoDeepRows.length - 1
                          ? undefined
                          : '1px solid var(--rule-subtle)',
                    }}
                  >
                    <td className="py-2.5 pr-3 align-top">
                      <div
                        className="font-mono-code text-[13px] font-bold"
                        style={{ color: 'var(--accent)' }}
                      >
                        {row.id}
                      </div>
                      <div className="mt-1 flex flex-col items-start gap-1">
                        <span className={`rect-tag rect-tag-${row.subsystemTone}`}>
                          {row.subsystemTag}
                        </span>
                        <span className={`rect-tag rect-tag-${row.statusTone}`}>
                          {row.statusTag}
                        </span>
                      </div>
                    </td>
                    <td className="py-2.5 pr-4 align-top">
                      <div className="font-bold leading-snug" style={{ color: 'var(--ink)' }}>
                        {row.title}
                      </div>
                      <div
                        className="mt-0.5 font-mono-code text-[11.5px]"
                        style={{ color: 'var(--ink-muted)' }}
                      >
                        {row.canons}
                      </div>
                      <div
                        className="mt-1 text-[13px] leading-snug"
                        style={{ color: 'var(--ink-secondary)' }}
                      >
                        {row.summary}
                      </div>
                      {row.extraNote && (
                        <div
                          className="mt-1.5 border-l-2 pl-2.5 text-[13px] leading-snug"
                          style={{ borderColor: 'var(--rule-strong)', color: 'var(--ink)' }}
                        >
                          {row.extraNote}
                        </div>
                      )}
                    </td>
                    <td className="py-2.5 align-top">
                      <div className="flex flex-col items-start gap-1.5">
                        {row.theorems.map((thm) => (
                          <button
                            key={thm}
                            type="button"
                            onClick={() => onJumpToTheorem(thm, 'EasternCodeCore')}
                            className="cursor-pointer break-words text-left font-mono-code text-[11.5px] leading-snug underline [overflow-wrap:anywhere]"
                            style={{ color: 'var(--accent)' }}
                          >
                            {renderBreakableIdent(thm)}{'\u00A0'}↗
                          </button>
                        ))}
                      </div>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        )}
      </section>

      {/* ═══════════════════════════════════════════════════════════════════ */}
      {/* SECTION 5: INTER-RITUAL SUI IURIS & SEDE APOSTOLICA VACANTE Z3     */}
      {/* ═══════════════════════════════════════════════════════════════════ */}
      <section className="space-y-4">
        <div className="border-b pb-2" style={{ borderColor: 'var(--ink)' }}>
          <h3 className="text-[18px] font-bold" style={{ color: 'var(--ink)' }}>
            Inter-Ritual Sui Iuris &amp; Sede Apostolica Vacante / Conclave Z3 Discovery
          </h3>
          <p className="text-[14px]" style={{ color: 'var(--ink-secondary)' }}>
            {blindV2
              ? `Deterministic Z3 ${blindV2.z3_version} synthesis over ${blindV2.total_symbolic_variables} symbolic variables across ${blindV2.total_queries} queries (${blindV2.sat_witnesses} SAT witnesses + ${blindV2.unsat_invariants} universal UNSAT proofs), kernel-certified in ${blindV2.lean_certificate_module}.`
              : 'Inter-ritual and interregnum Z3 report unavailable.'}
          </p>
        </div>

        {blindV2 && (
          <>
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
                  <tr
                    style={{
                      borderBottom: '1px solid var(--ink)',
                      color: 'var(--ink-secondary)',
                    }}
                  >
                    <th className="w-[16%] py-2 pr-3 font-bold">Finding &amp; Scope</th>
                    <th className="w-[60%] py-2 pr-4 font-bold">Constitutional &amp; Inter-Ritual Finding</th>
                    <th className="w-[24%] py-2 font-bold">Lean 4 Certificates</th>
                  </tr>
                </thead>
                <tbody>
                  {blindV2Rows.map((row, idx) => (
                    <tr
                      key={row.id}
                      style={{
                        borderBottom:
                          idx === blindV2Rows.length - 1
                            ? undefined
                            : '1px solid var(--rule-subtle)',
                      }}
                    >
                      <td className="py-2.5 pr-3 align-top">
                        <div
                          className="font-mono-code text-[13px] font-bold"
                          style={{ color: 'var(--accent)' }}
                        >
                          {row.id}
                        </div>
                        <div className="mt-1 flex flex-col items-start gap-1">
                          <span className={`rect-tag rect-tag-${row.intersectionTone}`}>
                            {row.intersectionTag}
                          </span>
                          <span className={`rect-tag rect-tag-${row.statusTone}`}>
                            {row.statusTag}
                          </span>
                        </div>
                      </td>
                      <td className="py-2.5 pr-4 align-top">
                        <div className="font-bold leading-snug" style={{ color: 'var(--ink)' }}>
                          {row.title}
                        </div>
                        <div
                          className="mt-0.5 font-mono-code text-[11.5px]"
                          style={{ color: 'var(--ink-muted)' }}
                        >
                          {row.canons}
                        </div>
                        <div
                          className="mt-1 text-[13px] leading-snug"
                          style={{ color: 'var(--ink-secondary)' }}
                        >
                          {row.summary}
                        </div>
                        {row.extraNote && (
                          <div
                            className="mt-1.5 border-l-2 pl-2.5 text-[13px] leading-snug"
                            style={{ borderColor: 'var(--rule-strong)', color: 'var(--ink)' }}
                          >
                            {row.extraNote}
                          </div>
                        )}
                      </td>
                      <td className="py-2.5 align-top">
                        <div className="flex flex-col items-start gap-1.5">
                          {row.theorems.map((thm) => (
                            <button
                              key={thm}
                              type="button"
                              onClick={() => onJumpToTheorem(thm, 'BlindDiscoveryV2')}
                              className="cursor-pointer break-words text-left font-mono-code text-[11.5px] leading-snug underline [overflow-wrap:anywhere]"
                              style={{ color: 'var(--accent)' }}
                            >
                              {renderBreakableIdent(thm)}{'\u00A0'}↗
                            </button>
                          ))}
                        </div>
                      </td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>

            <details className="details-90s">
              <summary>
                <span className="details-caret">
                  Lean 4 <code className="font-mono-code text-[12.5px]">#check</code> — Empirical
                  Audit Kernel Certificates
                </span>
                <button
                  type="button"
                  onClick={(e) => {
                    e.preventDefault()
                    navigator.clipboard?.writeText(leanCheckSnippet)
                    setCopiedCheck(true)
                    setTimeout(() => setCopiedCheck(false), 1400)
                  }}
                  className="btn-90s font-mono-code text-[11.5px]"
                >
                  {copiedCheck ? '✓ Copied' : 'Copy Lean'}
                </button>
              </summary>
              <div className="p-2.5">
                <LeanCodeBlock code={leanCheckSnippet} />
              </div>
            </details>
          </>
        )}
      </section>

      {/* ═══════════════════════════════════════════════════════════════════ */}
      {/* SECTION 6: 3,298-CANON MODALITY & NUMERIC ASYMMETRY AUDIT          */}
      {/* ═══════════════════════════════════════════════════════════════════ */}
      {modality && (
        <section className="space-y-5">
          <div className="border-b pb-2" style={{ borderColor: 'var(--ink)' }}>
            <h3 className="text-[18px] font-bold" style={{ color: 'var(--ink)' }}>
              Full-Corpus Modality &amp; Numeric Threshold Asymmetry Audit
            </h3>
            <p className="text-[14px]" style={{ color: 'var(--ink-secondary)' }}>
              Blind extraction across all {modality.corpus.total_canons.toLocaleString()} official Vatican Latin canons ({modality.corpus.cic_canons.toLocaleString()} CIC + {modality.corpus.cceo_canons.toLocaleString()} CCEO with {modality.corpus.cceo_overlay_applied} overlay), certifying{' '}
              <strong>{modality.modality_audit.combined_strict_invalidity_canons}</strong> strict explicit-invalidity canons ({modality.modality_audit.combined_strict_invalidity_pct}% under CIC c. 10 / CCEO c. 1495),{' '}
              <strong>{modality.threshold_audit.combined_threshold_canons}</strong> structured numeric/deadline canons ({modality.threshold_audit.combined_threshold_pct}%),{' '}
              <strong>{modality.z3_comparative_audit.asymmetries_synthesized}</strong> Z3 {modality.z3_version} verbatim-verified CIC–CCEO statutory asymmetries, and{' '}
              <strong>{modality.z3_comparative_audit.convergences_proved_unsat}</strong> converged cross-code equivalence proofs in{' '}
              <code className="font-mono-code text-[12.5px]">CanonLaw/CorpusModalityAudit.lean</code>.
            </p>
          </div>

          {/* Summary Metrics Booktabs Table */}
          <div className="overflow-x-auto">
            <table
              className="w-full border-collapse text-left text-[13.5px]"
              style={{
                borderTop: '2px solid var(--ink)',
                borderBottom: '2px solid var(--ink)',
                backgroundColor: 'var(--bg)',
              }}
            >
              <thead>
                <tr style={{ borderBottom: '1px solid var(--ink)', color: 'var(--ink-secondary)' }}>
                  <th className="py-2 pr-3 font-bold">Code</th>
                  <th className="py-2 pr-3 text-right font-bold">Total Canons</th>
                  <th className="py-2 pr-3 text-right font-bold">Strict Invalidity (c. 10 / c. 1495)</th>
                  <th className="py-2 pr-3 text-right font-bold">Numeric / Deadline Canons</th>
                  <th className="py-2 font-bold">Key Structural Finding &amp; Certificate</th>
                </tr>
              </thead>
              <tbody>
                <tr style={{ borderBottom: '1px solid var(--rule-subtle)' }}>
                  <td className="py-2 pr-3 font-bold">CIC 1983 (Latin)</td>
                  <td className="py-2 pr-3 text-right font-mono-code">{modality.modality_audit.cic.total_canons.toLocaleString()}</td>
                  <td className="py-2 pr-3 text-right font-mono-code font-bold">
                    {modality.modality_audit.cic.strict_invalidity_count} ({modality.modality_audit.cic.strict_invalidity_pct}%)
                  </td>
                  <td className="py-2 pr-3 text-right font-mono-code">
                    {modality.threshold_audit.cic.any_threshold_count} ({modality.threshold_audit.cic.any_threshold_pct}%)
                  </td>
                  <td className="py-2" style={{ color: 'var(--ink-secondary)' }}>
                    Book III (Teaching Function) carries <strong>0 / 87 (0.00%)</strong> explicit invalidating clauses ·{' '}
                    <button
                      type="button"
                      onClick={() => onJumpToTheorem('cic_strict_invalidity_sum_exact', 'CorpusModalityAudit')}
                      className="cursor-pointer font-mono-code text-[12px] underline"
                      style={{ color: 'var(--accent)' }}
                    >
                      cic_strict_invalidity_sum_exact{'\u00A0'}↗
                    </button>
                  </td>
                </tr>
                <tr style={{ borderBottom: '1px solid var(--rule-subtle)' }}>
                  <td className="py-2 pr-3 font-bold">CCEO 1990 (Eastern)</td>
                  <td className="py-2 pr-3 text-right font-mono-code">{modality.modality_audit.cceo.total_canons.toLocaleString()}</td>
                  <td className="py-2 pr-3 text-right font-mono-code font-bold" style={{ color: 'var(--accent)' }}>
                    {modality.modality_audit.cceo.strict_invalidity_count} ({modality.modality_audit.cceo.strict_invalidity_pct}%)
                  </td>
                  <td className="py-2 pr-3 text-right font-mono-code">
                    {modality.threshold_audit.cceo.any_threshold_count} ({modality.threshold_audit.cceo.any_threshold_pct}%)
                  </td>
                  <td className="py-2" style={{ color: 'var(--ink-secondary)' }}>
                    Strictly higher absolute count &amp; density of validity clauses than CIC ·{' '}
                    <button
                      type="button"
                      onClick={() => onJumpToTheorem('cceo_higher_invalidity_density_than_cic', 'CorpusModalityAudit')}
                      className="cursor-pointer font-mono-code text-[12px] underline"
                      style={{ color: 'var(--accent)' }}
                    >
                      cceo_higher_invalidity_density_than_cic{'\u00A0'}↗
                    </button>
                  </td>
                </tr>
                <tr className="font-bold">
                  <td className="py-2 pr-3">Combined Corpus</td>
                  <td className="py-2 pr-3 text-right font-mono-code">{modality.corpus.total_canons.toLocaleString()}</td>
                  <td className="py-2 pr-3 text-right font-mono-code">
                    {modality.modality_audit.combined_strict_invalidity_canons} ({modality.modality_audit.combined_strict_invalidity_pct}%)
                  </td>
                  <td className="py-2 pr-3 text-right font-mono-code">
                    {modality.threshold_audit.combined_threshold_canons} ({modality.threshold_audit.combined_threshold_pct}%)
                  </td>
                  <td className="py-2 font-normal" style={{ color: 'var(--ink-secondary)' }}>
                    100% zero-gap partition verified across 7 CIC Books &amp; 31 CCEO Divisions ·{' '}
                    <button
                      type="button"
                      onClick={() => onJumpToTheorem('corpus_total_exact', 'CorpusModalityAudit')}
                      className="cursor-pointer font-mono-code text-[12px] underline"
                      style={{ color: 'var(--accent)' }}
                    >
                      corpus_total_exact{'\u00A0'}↗
                    </button>
                  </td>
                </tr>
              </tbody>
            </table>
          </div>

          {/* 14 Z3-Synthesized CIC <-> CCEO Statutory Asymmetries */}
          <div className="space-y-2.5">
            <div className="text-[15px] font-bold" style={{ color: 'var(--ink)' }}>
              Verbatim-Verified CIC ↔ CCEO Statutory Asymmetries
            </div>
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
                    <th className="w-[14%] py-2 pr-3 font-bold">ID &amp; Status</th>
                    <th className="w-[62%] py-2 pr-4 font-bold">Asymmetry &amp; Verbatim Latin Anchors</th>
                    <th className="w-[24%] py-2 font-bold">Lean 4 Certificates</th>
                  </tr>
                </thead>
                <tbody>
                  {modality.z3_comparative_audit.asymmetries.map((a, idx, arr) => {
                    const thms = ASYM_THEOREMS[a.id] ?? ['corpus_total_exact']
                    return (
                      <tr
                        key={a.id}
                        style={{
                          borderBottom:
                            idx === arr.length - 1 ? undefined : '1px solid var(--rule-subtle)',
                        }}
                      >
                        <td className="py-2.5 pr-3 align-top">
                          <div className="font-mono-code text-[12.5px] font-bold" style={{ color: 'var(--accent)' }}>
                            {a.id}
                          </div>
                          <div className="mt-1">
                            <span className="rect-tag rect-tag-warn">{a.z3_status}</span>
                          </div>
                        </td>
                        <td className="py-2.5 pr-4 align-top">
                          <div className="font-bold leading-snug" style={{ color: 'var(--ink)' }}>
                            {a.title}
                          </div>
                          <div className="mt-0.5 font-mono-code text-[11.5px]" style={{ color: 'var(--ink-muted)' }}>
                            {a.cic_ref} ↔ {a.cceo_ref}
                          </div>
                          <div className="mt-1 text-[13px] leading-snug" style={{ color: 'var(--ink-secondary)' }}>
                            {a.summary}
                          </div>
                          <div
                            className="mt-1.5 border-l-2 pl-2.5 text-[12.5px] italic leading-snug"
                            style={{ borderColor: 'var(--rule)', color: 'var(--ink-secondary)' }}
                          >
                            CIC: “{a.cic_latin_anchor}” · CCEO: “{a.cceo_latin_anchor}”
                          </div>
                        </td>
                        <td className="py-2.5 align-top">
                          <div className="flex flex-col items-start gap-1.5">
                            {thms.map((thm) => (
                              <button
                                key={`${a.id}-${thm}`}
                                type="button"
                                onClick={() => onJumpToTheorem(thm, 'CorpusModalityAudit')}
                                className="cursor-pointer break-words text-left font-mono-code text-[11.5px] leading-snug underline [overflow-wrap:anywhere]"
                                style={{ color: 'var(--accent)' }}
                              >
                                {renderBreakableIdent(thm)}{'\u00A0'}↗
                              </button>
                            ))}
                          </div>
                        </td>
                      </tr>
                    )
                  })}
                </tbody>
              </table>
            </div>
          </div>

          {/* Collapsible Per-Book Invalidity Breakdown & 6 Convergences */}
          <details className="details-90s">
            <summary>
              <span className="details-caret">
                Per-Book CIC Explicit Invalidity Distribution &amp; Verified Cross-Code Convergences
              </span>
              <span className="rect-tag rect-tag-pass">6 UNSAT EQUIVALENCES</span>
            </summary>
            <div className="space-y-4 p-3.5">
              <div className="overflow-x-auto">
                <table
                  className="w-full border-collapse text-left text-[13px]"
                  style={{
                    borderTop: '2px solid var(--ink)',
                    borderBottom: '2px solid var(--ink)',
                    backgroundColor: 'var(--bg)',
                  }}
                >
                  <thead>
                    <tr style={{ borderBottom: '1px solid var(--ink)', color: 'var(--ink-secondary)' }}>
                      <th className="py-1.5 pr-3 font-bold">CIC Division</th>
                      <th className="py-1.5 pr-3 font-bold">Canons</th>
                      <th className="py-1.5 pr-3 text-right font-bold">Total</th>
                      <th className="py-1.5 pr-3 text-right font-bold">Strict c. 10</th>
                      <th className="py-1.5 text-right font-bold">Density</th>
                    </tr>
                  </thead>
                  <tbody>
                    {modality.modality_audit.cic.by_division.map((row, idx, arr) => (
                      <tr
                        key={row.division}
                        style={{
                          borderBottom:
                            idx === arr.length - 1 ? undefined : '1px solid var(--rule-subtle)',
                        }}
                      >
                        <td className="py-1.5 pr-3 font-bold">{row.division}</td>
                        <td className="py-1.5 pr-3 font-mono-code text-[12px]">
                          cc. {row.start_canon}–{row.end_canon}
                        </td>
                        <td className="py-1.5 pr-3 text-right font-mono-code">{row.total_canons}</td>
                        <td className="py-1.5 pr-3 text-right font-mono-code font-bold">
                          {row.strict_invalidity_canons}
                        </td>
                        <td className="py-1.5 text-right font-mono-code">
                          {row.strict_invalidity_pct.toFixed(2)}%
                        </td>
                      </tr>
                    ))}
                  </tbody>
                </table>
              </div>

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
                      <th className="w-[14%] py-1.5 pr-3 font-bold">ID</th>
                      <th className="w-[58%] py-1.5 pr-3 font-bold">Converged Subsystem &amp; Canons</th>
                      <th className="w-[28%] py-1.5 font-bold">Lean Proof</th>
                    </tr>
                  </thead>
                  <tbody>
                    {modality.z3_comparative_audit.convergences.map((cv, idx, arr) => {
                      const thm = CONV_THEOREMS[cv.id] ?? 'corpus_total_exact'
                      return (
                        <tr
                          key={cv.id}
                          style={{
                            borderBottom:
                              idx === arr.length - 1 ? undefined : '1px solid var(--rule-subtle)',
                          }}
                        >
                          <td className="py-1.5 pr-3 font-mono-code font-bold" style={{ color: 'var(--pass)' }}>
                            {cv.id}
                          </td>
                          <td className="py-1.5 pr-3">
                            <span className="font-bold">{cv.title}</span>{' '}
                            <span className="font-mono-code text-[11.5px]" style={{ color: 'var(--ink-muted)' }}>
                              ({cv.cic_ref} ≡ {cv.cceo_ref})
                            </span>
                          </td>
                          <td className="py-1.5">
                            <button
                              type="button"
                              onClick={() => onJumpToTheorem(thm, 'CorpusModalityAudit')}
                              className="cursor-pointer break-words text-left font-mono-code text-[11.5px] underline [overflow-wrap:anywhere]"
                              style={{ color: 'var(--pass)' }}
                            >
                              {renderBreakableIdent(thm)}{'\u00A0'}↗
                            </button>
                          </td>
                        </tr>
                      )
                    })}
                  </tbody>
                </table>
              </div>
            </div>
          </details>
        </section>
      )}

      {/* ═══════════════════════════════════════════════════════════════════ */}
      {/* SECTION 7: 5-JURISDICTION PARTICULAR LAW CROSS-BORDER MATRIX       */}
      {/* ═══════════════════════════════════════════════════════════════════ */}
      {particularMatrix && (
        <section className="space-y-5">
          <div className="border-b pb-2" style={{ borderColor: 'var(--ink)' }}>
            <h3 className="text-[18px] font-bold" style={{ color: 'var(--ink)' }}>
              Five-Jurisdiction Particular Law Cross-Border Matrix &amp; 2012 DBK Kirchenaustritt Decree
            </h3>
            <p className="text-[14px]" style={{ color: 'var(--ink-secondary)' }}>
              Z3 {particularMatrix.z3_version} comparative verification across{' '}
              <strong>{particularMatrix.summary.total_jurisdictions}</strong> real-world canonical jurisdictions ({particularMatrix.summary.total_smt_checks} SMT checks: {particularMatrix.summary.total_sat_witnesses} SAT cross-border witnesses + {particularMatrix.summary.total_unsat_universal_invariants} UNSAT universal-floor invariants) certified in{' '}
              <code className="font-mono-code text-[12.5px]">{particularMatrix.lean_certificate_path}</code>.
            </p>
          </div>

          {/* 5-Jurisdiction Comparative Reference Table */}
          <div className="overflow-x-auto">
            <table
              className="w-full border-collapse text-left text-[13px]"
              style={{
                borderTop: '2px solid var(--ink)',
                borderBottom: '2px solid var(--ink)',
                backgroundColor: 'var(--bg)',
              }}
            >
              <thead>
                <tr style={{ borderBottom: '1px solid var(--ink)', color: 'var(--ink-secondary)' }}>
                  <th className="py-2 pr-3 font-bold">Jurisdiction</th>
                  <th className="py-2 pr-3 text-right font-bold">Weekday Holy Days</th>
                  <th className="py-2 pr-3 font-bold">Friday Penance (Lent / Ordinary)</th>
                  <th className="py-2 font-bold">c. 1083 Liceity Floor</th>
                </tr>
              </thead>
              <tbody>
                {particularMatrix.jurisdictions.map((j, idx, arr) => (
                  <tr
                    key={j.id}
                    style={{
                      borderBottom:
                        idx === arr.length - 1 ? undefined : '1px solid var(--rule-subtle)',
                    }}
                  >
                    <td className="py-2 pr-3 align-top">
                      <div className="font-bold" style={{ color: 'var(--ink)' }}>{j.name}</div>
                      <div className="mt-0.5 font-mono-code text-[11px]" style={{ color: 'var(--ink-muted)' }}>
                        {j.authority}
                      </div>
                    </td>
                    <td className="py-2 pr-3 text-right align-top font-mono-code font-bold whitespace-nowrap">
                      {j.weekday_holy_days_count !== undefined
                        ? `${j.weekday_holy_days_count}`
                        : `${j.weekday_holy_days_count_nationwide}–${j.weekday_holy_days_count_regional_max}`}
                    </td>
                    <td className="py-2 pr-3 align-top" style={{ color: 'var(--ink-secondary)' }}>
                      {j.friday_penance_lenten === 'mandatoryMeatAbstinence' ? 'Meat abstinence' : 'Substitute permitted'}{' '}
                      /{' '}
                      {j.friday_penance_non_lenten === 'mandatoryMeatAbstinence' ? 'Meat abstinence' : 'Substitute permitted'}
                    </td>
                    <td className="py-2 align-top" style={{ color: 'var(--ink-secondary)' }}>
                      {j.c1083_liceity_age}
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>

          {/* 10 SAT Cross-Border Witnesses + 5 UNSAT Universal Floors */}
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
                  <th className="w-[15%] py-2 pr-3 font-bold">Witness / Floor</th>
                  <th className="w-[59%] py-2 pr-4 font-bold">Cross-Border Divergence or Universal Floor</th>
                  <th className="w-[26%] py-2 font-bold">Lean 4 Certificate</th>
                </tr>
              </thead>
              <tbody>
                {particularMatrix.sat_witnesses.map((w) => {
                  const thm = w.lean_theorem.replace(/^CanonLaw\.ParticularLawMatrix\./, '')
                  return (
                    <tr key={w.id} style={{ borderBottom: '1px solid var(--rule-subtle)' }}>
                      <td className="py-2 pr-3 align-top">
                        <div className="font-mono-code text-[12px] font-bold" style={{ color: 'var(--accent)' }}>
                          {w.id.split('_')[0]}
                        </div>
                        <div className="mt-1">
                          <span className="rect-tag rect-tag-warn">SAT WITNESS</span>
                        </div>
                      </td>
                      <td className="py-2 pr-4 align-top">
                        <div className="font-bold leading-snug" style={{ color: 'var(--ink)' }}>
                          {w.title}
                        </div>
                        <div className="mt-0.5 font-mono-code text-[11px]" style={{ color: 'var(--ink-muted)' }}>
                          {w.canons.join(' · ')}
                        </div>
                      </td>
                      <td className="py-2 align-top">
                        <button
                          type="button"
                          onClick={() => onJumpToTheorem(thm, 'ParticularLawMatrix')}
                          className="cursor-pointer break-words text-left font-mono-code text-[11.5px] leading-snug underline [overflow-wrap:anywhere]"
                          style={{ color: 'var(--accent)' }}
                        >
                          {renderBreakableIdent(thm)}{'\u00A0'}↗
                        </button>
                      </td>
                    </tr>
                  )
                })}
                {particularMatrix.unsat_universal_invariants.map((u, idx, arr) => {
                  const thm = u.lean_theorem.replace(/^CanonLaw\.ParticularLawMatrix\./, '')
                  return (
                    <tr
                      key={u.id}
                      style={{
                        borderBottom:
                          idx === arr.length - 1 ? undefined : '1px solid var(--rule-subtle)',
                      }}
                    >
                      <td className="py-2 pr-3 align-top">
                        <div className="font-mono-code text-[12px] font-bold" style={{ color: 'var(--pass)' }}>
                          Floor {idx + 1}
                        </div>
                        <div className="mt-1">
                          <span className="rect-tag rect-tag-pass">UNSAT FLOOR</span>
                        </div>
                      </td>
                      <td className="py-2 pr-4 align-top text-[13px] leading-snug" style={{ color: 'var(--ink)' }}>
                        {u.statement}
                      </td>
                      <td className="py-2 align-top">
                        <button
                          type="button"
                          onClick={() => onJumpToTheorem(thm, 'ParticularLawMatrix')}
                          className="cursor-pointer break-words text-left font-mono-code text-[11.5px] leading-snug underline [overflow-wrap:anywhere]"
                          style={{ color: 'var(--pass)' }}
                        >
                          {renderBreakableIdent(thm)}{'\u00A0'}↗
                        </button>
                      </td>
                    </tr>
                  )
                })}
              </tbody>
            </table>
          </div>
        </section>
      )}

      {/* ═══════════════════════════════════════════════════════════════════ */}
      {/* SECTION 8: BLIND STRESS TESTS (CSAM INVERSION, 68-DELICT MODALITY, */}
      {/*            3,298-CANON STRUCTURAL GRAPH & 100-YEAR CALENDAR SWEEP) */}
      {/* ═══════════════════════════════════════════════════════════════════ */}
      {stress && (
        <section className="space-y-6">
          <div className="border-b pb-2" style={{ borderColor: 'var(--ink)' }}>
            <h3 className="text-[18px] font-bold" style={{ color: 'var(--ink)' }}>
              Blind Novelty &amp; Edge-Case Stress Tests
            </h3>
            <p className="text-[14px]" style={{ color: 'var(--ink-secondary)' }}>
              Four independent blind empirical and Z3 {stress.z3_version} stress tests across 4-instrument safeguarding
              law, all {stress.summary.stress_test_2_delict_canons_audited} CIC/CCEO delict canons, all{' '}
              {stress.summary.stress_test_3_canons_scanned.toLocaleString()} official Vatican Latin canons, and all{' '}
              {stress.summary.stress_test_4_calendar_days_swept.toLocaleString()} Gregorian calendar days of 2025–2124,
              independently certified in{' '}
              <code className="font-mono-code text-[12.5px]">{stress.lean_kernel_module}</code>.
            </p>
          </div>

          {/* 8A: 4-Instrument Vulnerable-Adult & CSAM Inclusion Inversion */}
          <div className="space-y-2.5">
            <div className="flex flex-wrap items-baseline justify-between gap-2">
              <h4 className="text-[15.5px] font-bold" style={{ color: 'var(--ink)' }}>
                1. Four-Instrument Vulnerable-Adult &amp; CSAM Inclusion Inversion (2023 VELM × 2021 SST × 2021 CIC × 2023 CCEO)
              </h4>
              <span className="font-mono-code text-[12px]" style={{ color: 'var(--ink-muted)' }}>
                {stress.summary.stress_test_1_fragmented_profiles_of_60}/60 profiles fragmented ·{' '}
                {stress.summary.stress_test_1_cleric_fragmented_profiles}/15 clerical
              </span>
            </div>
            <p className="text-[13.5px] leading-snug" style={{ color: 'var(--ink-secondary)' }}>
              While sexual delicts nest linearly (<code className="font-mono-code text-[12px]">CCEO ⊂ SST = CIC ⊂ VELM</code>),{' '}
              <strong>CSAM inverts the partial order</strong> (<code className="font-mono-code text-[12px]">SST ⊂ CCEO ⊂ CIC = VELM</code>)
              because 2021 SST Art. 6 n. 2° restricts DDF reservation strictly to minors under 18 (
              <em>minorum infra aetatem duodeviginti annorum</em>), omitting even adults with habitual total lack of reason.
              Separately, 2023 VELM Art. 6 f) lay moderators abusing minors aged ≤ 10 fall under a 7-year delict-date clock expiring
              before victim age 18 while clerical offenses stay active until age 38.
            </p>
            <div className="overflow-x-auto">
              <table
                className="w-full border-collapse text-left text-[13px]"
                style={{
                  borderTop: '2px solid var(--ink)',
                  borderBottom: '2px solid var(--ink)',
                  backgroundColor: 'var(--bg)',
                }}
              >
                <thead>
                  <tr style={{ borderBottom: '1px solid var(--ink)', color: 'var(--ink-secondary)' }}>
                    <th className="py-1.5 pr-3 font-bold">Offense (Clerical Actor)</th>
                    <th className="py-1.5 pr-3 font-bold">Victim Category</th>
                    <th className="py-1.5 pr-3 text-center font-bold">2023 VELM</th>
                    <th className="py-1.5 pr-3 text-center font-bold">2021 SST (DDF)</th>
                    <th className="py-1.5 pr-3 text-center font-bold">2021 CIC c. 1398</th>
                    <th className="py-1.5 text-center font-bold">2023 CCEO c. 1453</th>
                  </tr>
                </thead>
                <tbody>
                  {stress.stress_tests.stress_test_1_vulnerable_adult_cube.cleric_only_fragmented_profiles.map(
                    (row, idx, arr) => (
                      <tr
                        key={`${row.offense_kind}-${row.victim_kind}`}
                        style={{
                          borderBottom:
                            idx === arr.length - 1 ? undefined : '1px solid var(--rule-subtle)',
                        }}
                      >
                        <td className="py-1.5 pr-3 font-mono-code text-[12px] font-bold" style={{ color: 'var(--ink)' }}>
                          {row.offense_kind}
                        </td>
                        <td className="py-1.5 pr-3 font-mono-code text-[12px]" style={{ color: 'var(--ink-secondary)' }}>
                          {row.victim_kind}
                        </td>
                        {([row.velm_2023, row.sst_2021, row.cic_2021, row.cceo_2023] as const).map(
                          (flag, cIdx) => (
                            <td key={cIdx} className="py-1.5 pr-3 text-center">
                              <span className={`rect-tag ${flag ? 'rect-tag-pass' : 'rect-tag-fail'}`}>
                                {flag ? 'COVERED' : 'OMITTED'}
                              </span>
                            </td>
                          )
                        )}
                      </tr>
                    )
                  )}
                </tbody>
              </table>
            </div>
            <div className="flex flex-wrap items-center gap-x-4 gap-y-1 text-[12.5px]">
              <span className="font-bold" style={{ color: 'var(--ink-secondary)' }}>
                Lean 4 proofs:
              </span>
              {[
                'st1_sst_and_cceo_inclusion_inverts_across_offenses',
                'st1_witness_csam_habitual_imperfect_four_way_inversion',
                'st1_witness_csam_total_lack_sst_exclusion',
                'st1_witness_lay_moderator_pre_majority_prescription_trap',
                'st1_exhaustive_fragmentation_counts',
                'st1_sacramental_seal_never_triggers_velm',
              ].map((thm) => (
                <button
                  key={thm}
                  type="button"
                  onClick={() => onJumpToTheorem(thm, 'NoveltyStressTests')}
                  className="cursor-pointer font-mono-code text-[12px] underline"
                  style={{ color: 'var(--accent)' }}
                >
                  {thm}{'\u00A0'}↗
                </button>
              ))}
            </div>
          </div>

          {/* 8B: Mandatory vs Facultative Penal Discretion Across 68 Delict Canons */}
          <div className="space-y-2.5">
            <div className="flex flex-wrap items-baseline justify-between gap-2">
              <h4 className="text-[15.5px] font-bold" style={{ color: 'var(--ink)' }}>
                2. Mandatory vs. Facultative Penal Discretion Audit (68 Delict Canons: CIC Book VI × Post-2023 CCEO Title XXVII)
              </h4>
              <span className="font-mono-code text-[12px]" style={{ color: 'var(--ink-muted)' }}>
                CIC: 35/35 specific mandatory · CCEO: 31/32 mandatory · 1 sole facultative (c. 1440)
              </span>
            </div>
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
                    <th className="w-[16%] py-1.5 pr-3 font-bold">Finding</th>
                    <th className="w-[31%] py-1.5 pr-3 font-bold">2021 CIC Book VI Verbatim</th>
                    <th className="w-[31%] py-1.5 pr-3 font-bold">Post-2023 CCEO Title XXVII Verbatim</th>
                    <th className="w-[22%] py-1.5 font-bold">Lean 4 Proof</th>
                  </tr>
                </thead>
                <tbody>
                  {(() => {
                    const f = stress.stress_tests.stress_test_2_penal_discretion_audit.novel_findings
                    const rows = [
                      {
                        label: 'Sole Surviving Facultative Specific Delict',
                        tag: 'CCEO c. 1440',
                        cicHead: `${f.T2_1_sole_surviving_facultative_specific_delict_cceo_c1440.cic_canon} (${f.T2_1_sole_surviving_facultative_specific_delict_cceo_c1440.cic_modality})`,
                        cicLat: f.T2_1_sole_surviving_facultative_specific_delict_cceo_c1440.cic_verbatim,
                        cceoHead: `${f.T2_1_sole_surviving_facultative_specific_delict_cceo_c1440.cceo_canon} (${f.T2_1_sole_surviving_facultative_specific_delict_cceo_c1440.cceo_modality})`,
                        cceoLat: f.T2_1_sole_surviving_facultative_specific_delict_cceo_c1440.cceo_verbatim,
                        thm: 'st2_communicatio_in_sacris_mandatory_vs_facultative_split',
                      },
                      {
                        label: 'Reversed Eucharistic Profanation Clerical Add-On',
                        tag: 'REVERSED SPLIT',
                        cicHead: `${f.T2_2_reversed_clerical_addon_discretion_eucharistic_profanation.cic_canon} (${f.T2_2_reversed_clerical_addon_discretion_eucharistic_profanation.cic_secondary_modality})`,
                        cicLat: f.T2_2_reversed_clerical_addon_discretion_eucharistic_profanation.cic_verbatim,
                        cceoHead: `${f.T2_2_reversed_clerical_addon_discretion_eucharistic_profanation.cceo_canon} (${f.T2_2_reversed_clerical_addon_discretion_eucharistic_profanation.cceo_secondary_modality})`,
                        cceoLat: f.T2_2_reversed_clerical_addon_discretion_eucharistic_profanation.cceo_verbatim,
                        thm: 'st2_eucharistic_profanation_reversed_clerical_addon_split',
                      },
                    ]
                    return rows.map((r, idx) => (
                      <tr
                        key={r.tag}
                        style={{
                          borderBottom: idx === rows.length - 1 ? undefined : '1px solid var(--rule-subtle)',
                        }}
                      >
                        <td className="py-2 pr-3 align-top">
                          <div className="font-bold" style={{ color: 'var(--ink)' }}>{r.label}</div>
                          <div className="mt-1">
                            <span className="rect-tag rect-tag-warn">{r.tag}</span>
                          </div>
                        </td>
                        <td className="py-2 pr-3 align-top">
                          <div className="font-mono-code text-[11.5px] font-bold" style={{ color: 'var(--ink)' }}>
                            {r.cicHead}
                          </div>
                          <div className="mt-1 italic leading-snug" style={{ color: 'var(--ink-secondary)' }}>
                            “{r.cicLat}”
                          </div>
                        </td>
                        <td className="py-2 pr-3 align-top">
                          <div className="font-mono-code text-[11.5px] font-bold" style={{ color: 'var(--ink)' }}>
                            {r.cceoHead}
                          </div>
                          <div className="mt-1 italic leading-snug" style={{ color: 'var(--ink-secondary)' }}>
                            “{r.cceoLat}”
                          </div>
                        </td>
                        <td className="py-2 align-top">
                          <button
                            type="button"
                            onClick={() => onJumpToTheorem(r.thm, 'NoveltyStressTests')}
                            className="cursor-pointer break-words text-left font-mono-code text-[11.5px] leading-snug underline [overflow-wrap:anywhere]"
                            style={{ color: 'var(--accent)' }}
                          >
                            {renderBreakableIdent(r.thm)}{'\u00A0'}↗
                          </button>
                        </td>
                      </tr>
                    ))
                  })()}
                </tbody>
              </table>
            </div>
            <div className="flex flex-wrap items-center gap-x-4 gap-y-1 text-[12.5px]">
              <span className="font-bold" style={{ color: 'var(--ink-secondary)' }}>
                Census theorem:
              </span>
              <button
                type="button"
                onClick={() => onJumpToTheorem('st2_penal_discretion_exact_counts_68_canons', 'NoveltyStressTests')}
                className="cursor-pointer font-mono-code text-[12px] underline"
                style={{ color: 'var(--accent)' }}
              >
                st2_penal_discretion_exact_counts_68_canons{'\u00A0'}↗
              </button>
            </div>
          </div>

          {/* 8C: 3,298-Canon Structural Integrity & 5-SCC Census */}
          <div className="space-y-2.5">
            <div className="flex flex-wrap items-baseline justify-between gap-2">
              <h4 className="text-[15.5px] font-bold" style={{ color: 'var(--ink)' }}>
                3. Full 3,298-Canon Structural Graph, Orphan-Paragraph &amp; Tarjan SCC Audit
              </h4>
              <span className="rect-tag rect-tag-pass">ZERO TRUE ORPHANS · ZERO NEW DRIFTS · 5 SIZE-2 SCCS</span>
            </div>
            <p className="text-[13.5px] leading-snug" style={{ color: 'var(--ink-secondary)' }}>
              {stress.stress_tests.stress_test_3_structural_corpus_stress.zero_defect_verdict}
            </p>
            <div className="overflow-x-auto">
              <table
                className="w-full border-collapse text-left text-[13px]"
                style={{
                  borderTop: '2px solid var(--ink)',
                  borderBottom: '2px solid var(--ink)',
                  backgroundColor: 'var(--bg)',
                }}
              >
                <thead>
                  <tr style={{ borderBottom: '1px solid var(--ink)', color: 'var(--ink-secondary)' }}>
                    <th className="py-1.5 pr-3 font-bold">SCC Pair</th>
                    <th className="py-1.5 pr-3 font-bold">Coupling Type</th>
                    <th className="py-1.5 font-bold">Canonical Mechanism</th>
                  </tr>
                </thead>
                <tbody>
                  {stress.stress_tests.stress_test_3_structural_corpus_stress.complete_scc_taxonomy.map(
                    (scc, idx, arr) => (
                      <tr
                        key={`${scc.code}-${scc.canons.join('-')}`}
                        style={{
                          borderBottom: idx === arr.length - 1 ? undefined : '1px solid var(--rule-subtle)',
                        }}
                      >
                        <td className="whitespace-nowrap py-1.5 pr-3 font-mono-code font-bold" style={{ color: 'var(--accent)' }}>
                          {scc.code} [{scc.canons.join(', ')}]
                        </td>
                        <td className="py-1.5 pr-3 font-mono-code text-[12px]" style={{ color: 'var(--ink-secondary)' }}>
                          {scc.edge_type}
                        </td>
                        <td className="py-1.5" style={{ color: 'var(--ink)' }}>
                          {scc.theme}
                        </td>
                      </tr>
                    )
                  )}
                </tbody>
              </table>
            </div>
            <div className="flex flex-wrap items-center gap-x-4 gap-y-1 text-[12.5px]">
              <span className="font-bold" style={{ color: 'var(--ink-secondary)' }}>
                Lean 4 proofs:
              </span>
              {[
                'st3_structural_3298_audit_zero_orphans_and_five_sccs',
                'st3_c1358_c1361_scc_validity_vs_liceity_resolution',
              ].map((thm) => (
                <button
                  key={thm}
                  type="button"
                  onClick={() => onJumpToTheorem(thm, 'NoveltyStressTests')}
                  className="cursor-pointer font-mono-code text-[12px] underline"
                  style={{ color: 'var(--accent)' }}
                >
                  {thm}{'\u00A0'}↗
                </button>
              ))}
            </div>
          </div>

          {/* 8D: 100-Year Gregorian Liturgical-Canonical Sweep (2025-2124, 36,524 Days) */}
          <div className="space-y-2.5">
            <div className="flex flex-wrap items-baseline justify-between gap-2">
              <h4 className="text-[15.5px] font-bold" style={{ color: 'var(--ink)' }}>
                4. Century-Scale Gregorian Liturgical-Canonical Collision Sweep (2025–2124)
              </h4>
              <span className="font-mono-code text-[12px]" style={{ color: 'var(--ink-muted)' }}>
                {stress.stress_tests.stress_test_4_century_calendar_sweep.total_calendar_days.toLocaleString()} days (24 leap years; 2100 non-leap) ·{' '}
                {stress.summary.stress_test_4_any_split_days.toLocaleString()} divergence days (16.01%)
              </span>
            </div>
            <p className="text-[13.5px] leading-snug" style={{ color: 'var(--ink-secondary)' }}>
              {stress.stress_tests.stress_test_4_century_calendar_sweep.rare_collisions.good_friday_on_march_25_in_2025_2124.novel_computus_note}
            </p>
            <div className="grid gap-6 lg:grid-cols-2">
              <div className="min-w-0 overflow-x-auto">
                <table
                  className="w-full border-collapse text-left text-[13px]"
                  style={{
                    borderTop: '2px solid var(--ink)',
                    borderBottom: '2px solid var(--ink)',
                    backgroundColor: 'var(--bg)',
                  }}
                >
                  <thead>
                    <tr style={{ borderBottom: '1px solid var(--ink)', color: 'var(--ink-secondary)' }}>
                      <th className="py-1.5 pr-3 font-bold">Collision Event (2025–2124)</th>
                      <th className="py-1.5 pr-3 text-right font-bold">Count</th>
                      <th className="py-1.5 font-bold">Exact Years</th>
                    </tr>
                  </thead>
                  <tbody>
                    {(() => {
                      const rc = stress.stress_tests.stress_test_4_century_calendar_sweep.rare_collisions
                      const rows = [
                        {
                          label: 'Dec 8 Sun → Mon Dec 9 (DDW Prot. n. 51/25)',
                          count: rc.dec8_sunday_to_dec9_ddw2025_non_obligatory.count,
                          years: rc.dec8_sunday_to_dec9_ddw2025_non_obligatory.years.join(', '),
                        },
                        {
                          label: 'Good Friday = March 25 (141-yr drought 2016→2157)',
                          count: rc.good_friday_on_march_25_in_2025_2124.count,
                          years: 'None in 2025–2124 (2005, 2016, 2157, 2168)',
                        },
                        {
                          label: 'Annunciation Holy Week/Octave → Easter + 8',
                          count: rc.annunciation_holy_week_or_octave_to_easter_plus_8.total_count,
                          years: `Easter Mar 25: ${rc.annunciation_holy_week_or_octave_to_easter_plus_8.easter_sunday_on_mar25_years.join(', ')} · Palm Sun 15d max leap: ${rc.annunciation_holy_week_or_octave_to_easter_plus_8.palm_sunday_on_mar25_15day_max_leap_years.join(', ')}`,
                        },
                        {
                          label: 'St. Joseph (Mar 19) Holy Week → Sat pre-Palm',
                          count: rc.saint_joseph_mar19_holy_week_to_sat_before_palm.count,
                          years: rc.saint_joseph_mar19_holy_week_to_sat_before_palm.years.join(', '),
                        },
                        {
                          label: 'Easter Apr 25 (Corpus Christi = St. John Baptist)',
                          count: rc.easter_april_25_corpus_christi_john_baptist_collision.count,
                          years: rc.easter_april_25_corpus_christi_john_baptist_collision.years.join(', '),
                        },
                        {
                          label: 'Sacred Heart on Jun 24 / Jun 29',
                          count: rc.sacred_heart_on_jun24_john_baptist.count + rc.sacred_heart_on_jun29_peter_paul.count,
                          years: `Jun 24: ${rc.sacred_heart_on_jun24_john_baptist.years.join(', ')} · Jun 29: ${rc.sacred_heart_on_jun29_peter_paul.years.join(', ')}`,
                        },
                      ]
                      return rows.map((r, idx) => (
                        <tr
                          key={r.label}
                          style={{
                            borderBottom: idx === rows.length - 1 ? undefined : '1px solid var(--rule-subtle)',
                          }}
                        >
                          <td className="py-1.5 pr-3 font-bold" style={{ color: 'var(--ink)' }}>{r.label}</td>
                          <td className="py-1.5 pr-3 text-right font-mono-code font-bold">{r.count}</td>
                          <td className="py-1.5 font-mono-code text-[11.5px]" style={{ color: 'var(--ink-secondary)' }}>
                            {r.years}
                          </td>
                        </tr>
                      ))
                    })()}
                  </tbody>
                </table>
              </div>

              <div className="min-w-0 overflow-x-auto">
                <table
                  className="w-full border-collapse text-left text-[13px]"
                  style={{
                    borderTop: '2px solid var(--ink)',
                    borderBottom: '2px solid var(--ink)',
                    backgroundColor: 'var(--bg)',
                  }}
                >
                  <thead>
                    <tr style={{ borderBottom: '1px solid var(--ink)', color: 'var(--ink-secondary)' }}>
                      <th className="py-1.5 pr-3 font-bold">Conference (2025–2124)</th>
                      <th className="py-1.5 text-right font-bold">Obligatory Mass Days</th>
                    </tr>
                  </thead>
                  <tbody>
                    {(() => {
                      const div = stress.stress_tests.stress_test_4_century_calendar_sweep.five_conference_century_divergence
                      const m = div.mass_obligation_days_per_jurisdiction
                      const rows = [
                        ['CCCB Canada', m.cccbCanada],
                        ['USCCB (United States)', m.usccb],
                        ['CBCEW (England & Wales)', m.cbcewEnglandWales],
                        ['DBK (Germany, nationwide)', m.dbkGermany],
                        ['Universal 1983 CIC Baseline', m.universalCIC],
                      ] as const
                      return (
                        <>
                          {rows.map(([name, val]) => (
                            <tr key={name} style={{ borderBottom: '1px solid var(--rule-subtle)' }}>
                              <td className="py-1.5 pr-3 font-bold" style={{ color: 'var(--ink)' }}>{name}</td>
                              <td className="py-1.5 text-right font-mono-code font-bold">{val.toLocaleString()}</td>
                            </tr>
                          ))}
                          <tr style={{ backgroundColor: 'var(--bg-subtle)' }}>
                            <td className="py-1.5 pr-3 font-bold" style={{ color: 'var(--ink-secondary)' }}>
                              Cross-Border Split Days (Mass / Abstinence / Combined)
                            </td>
                            <td className="py-1.5 text-right font-mono-code font-bold" style={{ color: 'var(--accent)' }}>
                              {div.days_with_mass_obligation_split.toLocaleString()} / {div.days_with_friday_abstinence_split.toLocaleString()} / {div.days_with_any_mass_or_abstinence_split.toLocaleString()}
                            </td>
                          </tr>
                        </>
                      )
                    })()}
                  </tbody>
                </table>
              </div>
            </div>

            <div className="flex flex-wrap items-center gap-x-4 gap-y-1 text-[12.5px]">
              <span className="font-bold" style={{ color: 'var(--ink-secondary)' }}>
                Century &amp; master theorems:
              </span>
              {[
                'st4_century_2025_2124_exact_36524_days',
                'st4_good_friday_never_march_25_in_2025_2124',
                'st4_dec8_sunday_ddw2025_years_exact',
                'st4_annunciation_holy_week_octave_leaps_exact',
                'st4_five_conference_century_ordering_and_overlap',
                'novelty_stress_tests_master_certificate',
              ].map((thm) => (
                <button
                  key={thm}
                  type="button"
                  onClick={() => onJumpToTheorem(thm, 'NoveltyStressTests')}
                  className="cursor-pointer font-mono-code text-[12px] underline"
                  style={{ color: 'var(--accent)' }}
                >
                  {thm}{'\u00A0'}↗
                </button>
              ))}
            </div>
          </div>
        </section>
      )}

      {/* ═══════════════════════════════════════════════════════════════════ */}
      {/* SECTION 9: NON-PENAL GOVERNANCE (CONSENSUS/CONSILIUM) &            */}
      {/*            DISPENSATION-AUTHORITY DEADLOCK AUDIT                   */}
      {/* ═══════════════════════════════════════════════════════════════════ */}
      {nonpenal && (
        <section className="space-y-6">
          <div className="border-b pb-2" style={{ borderColor: 'var(--ink)' }}>
            <h3 className="text-[18px] font-bold" style={{ color: 'var(--ink)' }}>
              Non-Penal Governance (Consensus / Consilium) &amp; Dispensation-Authority Audit
            </h3>
            <p className="text-[14px]" style={{ color: 'var(--ink-secondary)' }}>
              Full 3,298-canon dual-code census of collegial governance modalities (
              <code className="font-mono-code text-[12.5px]">consensus</code> vs.{' '}
              <code className="font-mono-code text-[12.5px]">consilium</code>), 5 verbatim{' '}
              <code className="font-mono-code text-[12.5px]">CIC cc. 50, 127</code> vs.{' '}
              <code className="font-mono-code text-[12.5px]">CCEO cc. 934, 1517</code> procedural contrasts, 8
              matched governance comparisons, and {nonpenal.scan_b_z3_suite.total_checks}/
              {nonpenal.scan_b_z3_suite.total_checks} Z3 {nonpenal.scan_b_z3_suite.z3_version} dispensation &amp;
              governance checks ({nonpenal.scan_b_z3_suite.sat_checks} SAT +{' '}
              {nonpenal.scan_b_z3_suite.unsat_checks} UNSAT safety floors) independently certified in{' '}
              <code className="font-mono-code text-[12.5px]">CanonLaw/NonPenalBlindAudit.lean</code>.
            </p>
          </div>

          {/* 9A: 3,298-Canon Governance Census */}
          <div className="space-y-2.5">
            <div className="flex flex-wrap items-baseline justify-between gap-2">
              <h4 className="text-[15.5px] font-bold" style={{ color: 'var(--ink)' }}>
                1. 3,298-Canon Collegial Governance Modality Census
              </h4>
              <span className="font-mono-code text-[12px]" style={{ color: 'var(--ink-muted)' }}>
                CCEO/CIC density ratios: {nonpenal.scan_a_governance_census.combined.cceo_to_cic_consensus_density_ratio}×
                consensus · {nonpenal.scan_a_governance_census.combined.cceo_to_cic_consilium_density_ratio}× consilium ·
                4.75× temporal-goods consensus
              </span>
            </div>
            <div className="overflow-x-auto">
              <table
                className="w-full border-collapse text-left text-[13px]"
                style={{
                  borderTop: '2px solid var(--ink)',
                  borderBottom: '2px solid var(--ink)',
                  backgroundColor: 'var(--bg)',
                }}
              >
                <thead>
                  <tr style={{ borderBottom: '1px solid var(--ink)', color: 'var(--ink-secondary)' }}>
                    <th className="py-1.5 pr-3 font-bold">Corpus</th>
                    <th className="py-1.5 pr-3 text-right font-bold">Canons</th>
                    <th className="py-1.5 pr-3 text-right font-bold">Consensus</th>
                    <th className="py-1.5 pr-3 text-right font-bold">Consilium</th>
                    <th className="py-1.5 pr-3 text-right font-bold">Both</th>
                    <th className="py-1.5 text-right font-bold">Governance Union</th>
                  </tr>
                </thead>
                <tbody>
                  <tr style={{ borderBottom: '1px solid var(--rule-subtle)' }}>
                    <td className="py-1.5 pr-3 font-bold" style={{ color: 'var(--ink)' }}>
                      CIC 1983 (7 Books)
                    </td>
                    <td className="py-1.5 pr-3 text-right font-mono-code">
                      {nonpenal.scan_a_governance_census.CIC.total_canons.toLocaleString()}
                    </td>
                    <td className="py-1.5 pr-3 text-right font-mono-code">
                      {nonpenal.scan_a_governance_census.CIC.governance_consensus_count} (
                      {nonpenal.scan_a_governance_census.CIC.governance_consensus_pct.toFixed(2)}%)
                    </td>
                    <td className="py-1.5 pr-3 text-right font-mono-code">
                      {nonpenal.scan_a_governance_census.CIC.governance_consilium_count} (
                      {nonpenal.scan_a_governance_census.CIC.governance_consilium_pct.toFixed(2)}%)
                    </td>
                    <td className="py-1.5 pr-3 text-right font-mono-code">
                      {nonpenal.scan_a_governance_census.CIC.both_count}
                    </td>
                    <td className="py-1.5 text-right font-mono-code font-bold">
                      {nonpenal.scan_a_governance_census.CIC.union_count} (
                      {nonpenal.scan_a_governance_census.CIC.union_pct.toFixed(2)}%)
                    </td>
                  </tr>
                  <tr style={{ borderBottom: '1px solid var(--rule-subtle)' }}>
                    <td className="py-1.5 pr-3 font-bold" style={{ color: 'var(--ink)' }}>
                      CCEO 1990 (30 Titles + Prael.)
                    </td>
                    <td className="py-1.5 pr-3 text-right font-mono-code">
                      {nonpenal.scan_a_governance_census.CCEO.total_canons.toLocaleString()}
                    </td>
                    <td className="py-1.5 pr-3 text-right font-mono-code font-bold" style={{ color: 'var(--accent)' }}>
                      {nonpenal.scan_a_governance_census.CCEO.governance_consensus_count} (
                      {nonpenal.scan_a_governance_census.CCEO.governance_consensus_pct.toFixed(2)}%)
                    </td>
                    <td className="py-1.5 pr-3 text-right font-mono-code font-bold" style={{ color: 'var(--accent)' }}>
                      {nonpenal.scan_a_governance_census.CCEO.governance_consilium_count} (
                      {nonpenal.scan_a_governance_census.CCEO.governance_consilium_pct.toFixed(2)}%)
                    </td>
                    <td className="py-1.5 pr-3 text-right font-mono-code">
                      {nonpenal.scan_a_governance_census.CCEO.both_count}
                    </td>
                    <td className="py-1.5 text-right font-mono-code font-bold" style={{ color: 'var(--accent)' }}>
                      {nonpenal.scan_a_governance_census.CCEO.union_count} (
                      {nonpenal.scan_a_governance_census.CCEO.union_pct.toFixed(2)}%)
                    </td>
                  </tr>
                  <tr style={{ backgroundColor: 'var(--bg-subtle)' }}>
                    <td className="py-1.5 pr-3 font-bold" style={{ color: 'var(--ink)' }}>
                      Combined Dual-Code Corpus
                    </td>
                    <td className="py-1.5 pr-3 text-right font-mono-code font-bold">
                      {nonpenal.scan_a_governance_census.combined.total_canons.toLocaleString()}
                    </td>
                    <td className="py-1.5 pr-3 text-right font-mono-code font-bold">
                      {nonpenal.scan_a_governance_census.combined.governance_consensus_total}
                    </td>
                    <td className="py-1.5 pr-3 text-right font-mono-code font-bold">
                      {nonpenal.scan_a_governance_census.combined.governance_consilium_total}
                    </td>
                    <td className="py-1.5 pr-3 text-right font-mono-code font-bold">
                      {nonpenal.scan_a_governance_census.CIC.both_count +
                        nonpenal.scan_a_governance_census.CCEO.both_count}
                    </td>
                    <td className="py-1.5 text-right font-mono-code font-bold">
                      {nonpenal.scan_a_governance_census.combined.governance_union_total}
                    </td>
                  </tr>
                </tbody>
              </table>
            </div>
            <div className="flex flex-wrap items-center gap-x-4 gap-y-1 text-[12.5px]">
              <span className="font-bold" style={{ color: 'var(--ink-secondary)' }}>
                Census &amp; procedural proofs:
              </span>
              {[
                'census_totals_exact_3298',
                'all_38_divisions_satisfy_inclusion_exclusion',
                'cceo_higher_governance_consensus_density_than_cic',
                'cceo_temporal_goods_fourfold_consensus_density',
                'proc_c127_vs_c934_four_divergences_certified',
              ].map((thm) => (
                <button
                  key={thm}
                  type="button"
                  onClick={() => onJumpToTheorem(thm, 'NonPenalBlindAudit')}
                  className="cursor-pointer font-mono-code text-[12px] underline"
                  style={{ color: 'var(--accent)' }}
                >
                  {thm}{'\u00A0'}↗
                </button>
              ))}
            </div>

            {/* 5 Verbatim Procedural Contrasts */}
            <div className="overflow-x-auto pt-1">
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
                    <th className="w-[14%] py-1.5 pr-3 font-bold">Contrast</th>
                    <th className="w-[24%] py-1.5 pr-3 font-bold">CIC vs. CCEO Norms</th>
                    <th className="w-[62%] py-1.5 font-bold">Verbatim Procedural Distinction</th>
                  </tr>
                </thead>
                <tbody>
                  {nonpenal.scan_a_procedural_and_governance_findings.procedural_contrasts.map(
                    (pc, idx, arr) => (
                      <tr
                        key={pc.id}
                        style={{
                          borderBottom: idx === arr.length - 1 ? undefined : '1px solid var(--rule-subtle)',
                        }}
                      >
                        <td className="py-2 pr-3 align-top">
                          <div className="font-mono-code text-[12px] font-bold" style={{ color: 'var(--accent)' }}>
                            {pc.id}
                          </div>
                          <div className="mt-1">
                            <span
                              className={`rect-tag ${
                                pc.classification === 'procedural_safeguard_enhancement'
                                  ? 'rect-tag-pass'
                                  : 'rect-tag-neutral'
                              }`}
                            >
                              {pc.classification === 'procedural_safeguard_enhancement'
                                ? 'SAFEGUARD'
                                : 'DRAFTING SPLIT'}
                            </span>
                          </div>
                        </td>
                        <td className="py-2 pr-3 align-top font-mono-code text-[11.5px]" style={{ color: 'var(--ink)' }}>
                          <div>{pc.cic_ref}</div>
                          <div className="mt-0.5" style={{ color: 'var(--accent)' }}>
                            ↔ {pc.cceo_ref}
                          </div>
                        </td>
                        <td className="py-2 align-top">
                          <div className="font-bold" style={{ color: 'var(--ink)' }}>
                            {pc.title}
                          </div>
                          <div className="mt-0.5 leading-snug" style={{ color: 'var(--ink-secondary)' }}>
                            {pc.summary}
                          </div>
                        </td>
                      </tr>
                    )
                  )}
                </tbody>
              </table>
            </div>
          </div>

          {/* 9B: 8 Matched Dual-Code Governance Comparisons (GOV-01..GOV-08) */}
          <div className="space-y-2.5">
            <div className="flex flex-wrap items-baseline justify-between gap-2">
              <h4 className="text-[15.5px] font-bold" style={{ color: 'var(--ink)' }}>
                2. Matched Dual-Code Governance Validity/Liceity Flips &amp; Eastern Synodal Norms
              </h4>
              <span className="font-mono-code text-[12px]" style={{ color: 'var(--ink-muted)' }}>
                5 Technical Flips (GOV-01–05) · 3 Preserved Eastern Synodal Norms (GOV-06–08)
              </span>
            </div>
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
                    <th className="w-[13%] py-2 pr-3 font-bold">Finding</th>
                    <th className="w-[27%] py-2 pr-3 font-bold">CIC vs. CCEO Modality</th>
                    <th className="w-[38%] py-2 pr-3 font-bold">Canonical Effect</th>
                    <th className="w-[22%] py-2 font-bold">Lean 4 Proof</th>
                  </tr>
                </thead>
                <tbody>
                  {nonpenal.scan_a_procedural_and_governance_findings.governance_comparisons.map(
                    (g, idx, arr) => {
                      const isTechFlip = g.classification === 'technical_validity_liceity_flip'
                      return (
                        <tr
                          key={g.id}
                          style={{
                            borderBottom: idx === arr.length - 1 ? undefined : '1px solid var(--rule-subtle)',
                          }}
                        >
                          <td className="py-2 pr-3 align-top">
                            <div className="font-mono-code text-[12px] font-bold" style={{ color: 'var(--accent)' }}>
                              {g.id}
                            </div>
                            <div className="mt-1">
                              <span className={`rect-tag ${isTechFlip ? 'rect-tag-warn' : 'rect-tag-neutral'}`}>
                                {isTechFlip ? 'TECHNICAL FLIP' : 'EASTERN SYNODAL'}
                              </span>
                            </div>
                          </td>
                          <td className="py-2 pr-3 align-top text-[12.5px]">
                            <div>
                              <span className="font-mono-code text-[11.5px] font-bold" style={{ color: 'var(--ink)' }}>
                                {g.cic_ref}:
                              </span>{' '}
                              <span style={{ color: 'var(--ink-secondary)' }}>{g.cic_modality}</span>
                            </div>
                            <div className="mt-1">
                              <span className="font-mono-code text-[11.5px] font-bold" style={{ color: 'var(--accent)' }}>
                                {g.cceo_ref}:
                              </span>{' '}
                              <span style={{ color: 'var(--ink-secondary)' }}>{g.cceo_modality}</span>
                            </div>
                          </td>
                          <td className="py-2 pr-3 align-top">
                            <div className="font-bold leading-snug" style={{ color: 'var(--ink)' }}>
                              {g.title}
                            </div>
                            <div className="mt-0.5 text-[12.5px] leading-snug" style={{ color: 'var(--ink-secondary)' }}>
                              {g.summary}
                            </div>
                          </td>
                          <td className="py-2 align-top">
                            <button
                              type="button"
                              onClick={() => onJumpToTheorem(g.lean_theorem, 'NonPenalBlindAudit')}
                              className="cursor-pointer break-words text-left font-mono-code text-[11.5px] leading-snug underline [overflow-wrap:anywhere]"
                              style={{ color: 'var(--accent)' }}
                            >
                              {renderBreakableIdent(g.lean_theorem)}{'\u00A0'}↗
                            </button>
                          </td>
                        </tr>
                      )
                    }
                  )}
                </tbody>
              </table>
            </div>
          </div>

          {/* 9C: 17/17 Z3 Dispensation-Authority Deadlocks & Universal Safety Floors */}
          <div className="space-y-2.5">
            <div className="flex flex-wrap items-baseline justify-between gap-2">
              <h4 className="text-[15.5px] font-bold" style={{ color: 'var(--ink)' }}>
                3. Z3 Dispensation-Authority Deadlocks &amp; Universal Safety-Floor Verification
              </h4>
              <span className="font-mono-code text-[12px]" style={{ color: 'var(--ink-muted)' }}>
                {nonpenal.scan_b_z3_suite.total_checks}/{nonpenal.scan_b_z3_suite.total_checks} PASS ·{' '}
                {nonpenal.scan_b_z3_suite.sat_checks} SAT + {nonpenal.scan_b_z3_suite.unsat_checks} UNSAT
              </span>
            </div>

            <div
              className="flex flex-wrap items-center justify-between gap-2 border p-2.5"
              style={{ borderColor: 'var(--rule)', backgroundColor: 'var(--bg-subtle)' }}
            >
              <div className="flex flex-wrap items-center gap-1.5">
                <span className="mr-1 text-[13.5px] font-bold" style={{ color: 'var(--ink-secondary)' }}>
                  Suite:
                </span>
                {(
                  [
                    ['all', 'All Non-Penal Checks'],
                    ['dispensation_deadlocks', 'Dispensation Deadlocks'],
                    ['governance_flips', 'Governance Flips'],
                    ['universal_safety_floors', 'Universal Safety Floors'],
                  ] as const
                ).map(([key, label]) => (
                  <button
                    key={key}
                    type="button"
                    onClick={() => setNonpenalSuiteFilter(key)}
                    className={`btn-90s ${nonpenalSuiteFilter === key ? 'btn-90s-active' : ''}`}
                  >
                    {label}
                  </button>
                ))}
              </div>
              <span className="font-mono-code text-[12px]" style={{ color: 'var(--ink-muted)' }}>
                {
                  nonpenal.scan_b_z3_suite.checks.filter(
                    (c) => nonpenalSuiteFilter === 'all' || c.suite === nonpenalSuiteFilter
                  ).length
                }{' '}
                of {nonpenal.scan_b_z3_suite.checks.length}
              </span>
            </div>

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
                    <th className="w-[14%] py-2 pr-3 font-bold">Check</th>
                    <th className="w-[62%] py-2 pr-3 font-bold">Dispensation / Governance Property &amp; Witness</th>
                    <th className="w-[24%] py-2 font-bold">Lean 4 Certificate</th>
                  </tr>
                </thead>
                <tbody>
                  {nonpenal.scan_b_z3_suite.checks
                    .filter((c) => nonpenalSuiteFilter === 'all' || c.suite === nonpenalSuiteFilter)
                    .map((chk, idx, arr) => {
                      const isSat = chk.actual.toLowerCase() === 'sat'
                      return (
                        <tr
                          key={chk.id}
                          style={{
                            borderBottom: idx === arr.length - 1 ? undefined : '1px solid var(--rule-subtle)',
                          }}
                        >
                          <td className="py-2 pr-3 align-top">
                            <div
                              className="font-mono-code text-[12px] font-bold"
                              style={{ color: isSat ? 'var(--accent)' : 'var(--pass)' }}
                            >
                              {chk.id}
                            </div>
                            <div className="mt-1 flex flex-wrap gap-1">
                              <span className={`rect-tag ${isSat ? 'rect-tag-warn' : 'rect-tag-pass'}`}>
                                {chk.actual.toUpperCase()}
                              </span>
                              <span className="rect-tag rect-tag-pass">PASS</span>
                            </div>
                          </td>
                          <td className="py-2 pr-3 align-top">
                            <div className="font-bold leading-snug" style={{ color: 'var(--ink)' }}>
                              {chk.title}
                            </div>
                            <div className="mt-0.5 font-mono-code text-[11px]" style={{ color: 'var(--ink-muted)' }}>
                              {chk.canons}
                            </div>
                            <div className="mt-1 text-[12.5px] leading-snug" style={{ color: 'var(--ink-secondary)' }}>
                              {chk.note}
                            </div>
                          </td>
                          <td className="py-2 align-top">
                            <button
                              type="button"
                              onClick={() => onJumpToTheorem(chk.lean_theorem, 'NonPenalBlindAudit')}
                              className="cursor-pointer break-words text-left font-mono-code text-[11.5px] leading-snug underline [overflow-wrap:anywhere]"
                              style={{ color: isSat ? 'var(--accent)' : 'var(--pass)' }}
                            >
                              {renderBreakableIdent(chk.lean_theorem)}{'\u00A0'}↗
                            </button>
                          </td>
                        </tr>
                      )
                    })}
                </tbody>
              </table>
            </div>

            {/* Honest Zero-Defect Verdicts */}
            <div className="border p-3" style={{ borderColor: 'var(--rule)', backgroundColor: 'var(--bg-subtle)' }}>
              <div className="mb-1.5 flex flex-wrap items-center justify-between gap-2">
                <span className="text-[13.5px] font-bold" style={{ color: 'var(--ink)' }}>
                  Honest Zero-Defect &amp; Strict-Convergence Verdicts
                </span>
                <button
                  type="button"
                  onClick={() => onJumpToTheorem('nonpenal_audit_summary_counts', 'NonPenalBlindAudit')}
                  className="cursor-pointer font-mono-code text-[12px] underline"
                  style={{ color: 'var(--pass)' }}
                >
                  nonpenal_audit_summary_counts{'\u00A0'}↗
                </button>
              </div>
              <div className="space-y-1.5 text-[13px]">
                {nonpenal.honest_zero_defect_verdicts.map((z) => (
                  <div key={z.id} className="leading-snug" style={{ color: 'var(--ink-secondary)' }}>
                    <span className="rect-tag rect-tag-pass mr-2">{z.id}</span>
                    <strong style={{ color: 'var(--ink)' }}>{z.scope}:</strong> {z.detail}
                  </div>
                ))}
              </div>
            </div>
          </div>
        </section>
      )}

      {/* ═══════════════════════════════════════════════════════════════════ */}
      {/* SECTION 10: CONSECRATED LIFE & PROCESSUAL DEADLINES AUDIT          */}
      {/* ═══════════════════════════════════════════════════════════════════ */}
      {consecrated && (
        <section className="space-y-6">
          <div className="border-b pb-2" style={{ borderColor: 'var(--ink)' }}>
            <h3 className="text-[18px] font-bold" style={{ color: 'var(--ink)' }}>
              Consecrated Life &amp; Processual Deadlines Audit
            </h3>
            <p className="text-[14px]" style={{ color: 'var(--ink-secondary)' }}>
              Dual-code Z3 {consecrated.z3_version} audit ({consecrated.summary.total_z3_symbolic_variables} symbolic
              variables) spanning all{' '}
              <strong>{consecrated.summary.consecrated_canons_inspected} Consecrated Life separation canons</strong>{' '}
              (2019 <em>Communis Vita</em>, 2022 <em>Competentias quasdam decernere</em>, 2023 <em>Expedit ut iura</em>)
              and all{' '}
              <strong>{consecrated.summary.processual_and_recourse_canons_scanned} Book VII &amp; Eastern procedural canons</strong>{' '}
              ({consecrated.summary.explicit_timed_canons_total} explicit timed canons,{' '}
              {consecrated.summary.cic_tempus_utile_canons} CIC vs. {consecrated.summary.cceo_tempus_utile_canons} CCEO{' '}
              <em>tempus utile</em> canons, {consecrated.summary.verified_zero_defect_parity_items}/
              {consecrated.summary.verified_zero_defect_parity_items} verified procedural parity ledger) certified in{' '}
              <code className="font-mono-code text-[12.5px]">{consecrated.lean_kernel_module}</code>.
            </p>
          </div>

          {/* 10A: Consecrated Life Dismissal, Exclaustration & Separation */}
          <div className="space-y-2.5">
            <div className="flex flex-wrap items-baseline justify-between gap-2">
              <h4 className="text-[15.5px] font-bold" style={{ color: 'var(--ink)' }}>
                1. Consecrated Life Dismissal, Exclaustration &amp; Post-2019/2022/2023 Reforms
              </h4>
              <span className="font-mono-code text-[12px]" style={{ color: 'var(--ink-muted)' }}>
                {consecrated.scans.scan_a_consecrated_life.cic_canons_inspected} CIC +{' '}
                {consecrated.scans.scan_a_consecrated_life.cceo_canons_inspected} CCEO canons ·{' '}
                {consecrated.summary.competentias_2022_consecrated_web_lags} 2022 web lags
              </span>
            </div>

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
                    <th className="w-[15%] py-2 pr-3 font-bold">Finding</th>
                    <th className="w-[60%] py-2 pr-3 font-bold">Verified Statutory Asymmetry or Safety Floor</th>
                    <th className="w-[25%] py-2 font-bold">Lean 4 Certificate</th>
                  </tr>
                </thead>
                <tbody>
                  {[
                    {
                      id: 'CONSEC-01',
                      tag: 'STATUTORY SPLIT',
                      tone: 'warn' as const,
                      title: '2019 Communis Vita 12-Month Absence Ipso Facto Split (With Secular Carve-Out)',
                      canons: consecrated.scans.scan_a_consecrated_life.findings.CONSEC_01_communis_vita_12mo_ipso_facto_split?.canons.join(' · ') ?? '',
                      summary: consecrated.scans.scan_a_consecrated_life.findings.CONSEC_01_communis_vita_12mo_ipso_facto_split?.summary ?? '',
                      theorems: ['consec01_witness_communis_vita_12mo_split', 'consec01_universal_communis_vita_non_secular_split'],
                    },
                    {
                      id: 'CONSEC-02',
                      tag: '16–30D SPLIT',
                      tone: 'fail' as const,
                      title: '2023 Expedit ut iura Temporary-Vow Recourse Split (30d CIC c. 700 vs. 15d CCEO c. 552 §3 → c. 1001 §1)',
                      canons: consecrated.scans.scan_a_consecrated_life.findings.CONSEC_02_expedit_2023_temp_vow_30d_vs_15d_split?.canons.join(' · ') ?? '',
                      summary: consecrated.scans.scan_a_consecrated_life.findings.CONSEC_02_expedit_2023_temp_vow_30d_vs_15d_split?.summary ?? '',
                      theorems: ['consec02_witness_expedit_temp_vow_30d_vs_15d_split', 'consec02_universal_temp_vow_divergence_band_16_to_30'],
                    },
                    {
                      id: 'CONSEC-03',
                      tag: 'STRUCTURAL',
                      tone: 'neutral' as const,
                      title: '4-Member vs. 5-Member Dismissal Council Quorum & CCEO c. 501 §2 Judicial Penal Trial Option',
                      canons: consecrated.scans.scan_a_consecrated_life.findings.CONSEC_03_council_quorum_4_vs_5_and_judicial_trial?.canons.join(' · ') ?? '',
                      summary: consecrated.scans.scan_a_consecrated_life.findings.CONSEC_03_council_quorum_4_vs_5_and_judicial_trial?.summary ?? '',
                      theorems: ['consec03_witness_council_quorum_4_vs_5_and_judicial_trial'],
                    },
                    {
                      id: 'CONSEC-04',
                      tag: 'WEB LAG & TRADITION',
                      tone: 'neutral' as const,
                      title: '2022 Competentias Exclaustration 4–5 yr Web-Lag Band & Eastern Monastic Habit / Readmission Traditions',
                      canons: consecrated.scans.scan_a_consecrated_life.findings.CONSEC_04_exclaustration_web_lag_4_5yr_and_habit_tradition?.canons.join(' · ') ?? '',
                      summary: consecrated.scans.scan_a_consecrated_life.findings.CONSEC_04_exclaustration_web_lag_4_5yr_and_habit_tradition?.summary ?? '',
                      theorems: ['consec04_witness_exclaustration_web_lag_and_habit_tradition', 'consec05_competentias_2022_eight_consecrated_web_lags'],
                    },
                    {
                      id: 'CONSEC-SAFE',
                      tag: '3 UNSAT FLOORS',
                      tone: 'pass' as const,
                      title: 'Universal Consecrated-Life Safety Invariants & Perpetual-Vow 30-Day Parity',
                      canons: 'CIC cc. 689 §3, 700, 729 · CCEO cc. 501 §2, 547 §3, 553',
                      summary:
                        'Three universal UNSAT invariants verified: secular institutes are never subject to 12-month ipso facto absence dismissal (c. 729); mentally incapacitated temporary-vow members can never be dismissed in either Code; and perpetually professed religious enjoy 100% 30-day recourse parity post-2023 Expedit.',
                      theorems: [
                        'consec_unsat_1_secular_institutes_never_ipso_facto_absence',
                        'consec_unsat_2_insane_temp_vow_non_dismissible_both_codes',
                        'consec_unsat_3_perpetual_vow_expedit_30d_parity',
                      ],
                    },
                  ].map((row, idx, arr) => (
                    <tr
                      key={row.id}
                      style={{
                        borderBottom: idx === arr.length - 1 ? undefined : '1px solid var(--rule-subtle)',
                      }}
                    >
                      <td className="py-2 pr-3 align-top">
                        <div className="font-mono-code text-[12px] font-bold" style={{ color: row.tone === 'pass' ? 'var(--pass)' : 'var(--accent)' }}>
                          {row.id}
                        </div>
                        <div className="mt-1">
                          <span className={`rect-tag rect-tag-${row.tone}`}>{row.tag}</span>
                        </div>
                      </td>
                      <td className="py-2 pr-3 align-top">
                        <div className="font-bold leading-snug" style={{ color: 'var(--ink)' }}>
                          {row.title}
                        </div>
                        <div className="mt-0.5 font-mono-code text-[11px]" style={{ color: 'var(--ink-muted)' }}>
                          {row.canons}
                        </div>
                        <div className="mt-1 text-[12.5px] leading-snug" style={{ color: 'var(--ink-secondary)' }}>
                          {row.summary}
                        </div>
                      </td>
                      <td className="py-2 align-top">
                        <div className="flex flex-col items-start gap-1">
                          {row.theorems.map((thm) => (
                            <button
                              key={thm}
                              type="button"
                              onClick={() => onJumpToTheorem(thm, 'ConsecratedAndProcessualAudit')}
                              className="cursor-pointer break-words text-left font-mono-code text-[11.5px] leading-snug underline [overflow-wrap:anywhere]"
                              style={{ color: row.tone === 'pass' ? 'var(--pass)' : 'var(--accent)' }}
                            >
                              {renderBreakableIdent(thm)}{'\u00A0'}↗
                            </button>
                          ))}
                        </div>
                      </td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
          </div>

          {/* 10B: 710-Canon Book VII x CCEO Processual & Recourse Deadline Census */}
          <div className="space-y-2.5">
            <div className="flex flex-wrap items-baseline justify-between gap-2">
              <h4 className="text-[15.5px] font-bold" style={{ color: 'var(--ink)' }}>
                2. 710-Canon Book VII × CCEO Processual &amp; Administrative-Recourse Deadline Census
              </h4>
              <span className="font-mono-code text-[12px]" style={{ color: 'var(--ink-muted)' }}>
                {consecrated.scans.scan_b_processual_deadlines.cic_explicit_timed_canons_count} CIC +{' '}
                {consecrated.scans.scan_b_processual_deadlines.cceo_explicit_timed_canons_count} CCEO timed ·{' '}
                {consecrated.scans.scan_b_processual_deadlines.cic_tempus_utile_canons_count} vs.{' '}
                {consecrated.scans.scan_b_processual_deadlines.cceo_tempus_utile_canons_count} tempus utile (Δ=
                {consecrated.scans.scan_b_processual_deadlines.tempus_utile_delta_cic_minus_cceo})
              </span>
            </div>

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
                    <th className="w-[15%] py-2 pr-3 font-bold">Finding</th>
                    <th className="w-[60%] py-2 pr-3 font-bold">Procedural Deadline Asymmetry or Invariant</th>
                    <th className="w-[25%] py-2 font-bold">Lean 4 Certificate</th>
                  </tr>
                </thead>
                <tbody>
                  {[
                    {
                      id: 'PROC-DEAD-01',
                      tag: 'TEMPUS UTILE',
                      tone: 'warn' as const,
                      title: 'Administrative Recourse Useful Days (CIC cc. 1734 §2, 1737 §2) vs. Continuous Days (CCEO cc. 999 §1, 1001 §1)',
                      canons: consecrated.scans.scan_b_processual_deadlines.findings.PROC_DEAD_01_recourse_useful_vs_continuous_split?.canons.join(' · ') ?? '',
                      summary: consecrated.scans.scan_b_processual_deadlines.findings.PROC_DEAD_01_recourse_useful_vs_continuous_split?.summary ?? '',
                      theorems: ['proc01_witness_recourse_useful_vs_continuous_split', 'proc_unsat_3_recourse_coincides_when_unimpeded'],
                    },
                    {
                      id: 'PROC-DEAD-02',
                      tag: 'SILENCE RULE',
                      tone: 'warn' as const,
                      title: 'Automatic 90-Day Presumed Negative (CIC c. 57) vs. Two-Step 60d + Reminder + 30d Rule (CCEO c. 1002)',
                      canons: consecrated.scans.scan_b_processual_deadlines.findings.PROC_DEAD_02_superior_silence_two_step_reminder_split?.canons.join(' · ') ?? '',
                      summary: consecrated.scans.scan_b_processual_deadlines.findings.PROC_DEAD_02_superior_silence_two_step_reminder_split?.summary ?? '',
                      theorems: ['proc02_witness_superior_silence_two_step_reminder_split', 'proc02_universal_cceo_c1002_never_triggers_without_reminder'],
                    },
                    {
                      id: 'PROC-DEAD-03',
                      tag: 'TOLLING OMISSION',
                      tone: 'fail' as const,
                      title: 'Withheld Sentence Copy Appeal-Prosecution Tolling (CIC c. 1634 §2) Omitted in CCEO c. 1315',
                      canons: consecrated.scans.scan_b_processual_deadlines.findings.PROC_DEAD_03_appeal_prosecution_tolling_omission_cceo_c1315?.canons.join(' · ') ?? '',
                      summary: consecrated.scans.scan_b_processual_deadlines.findings.PROC_DEAD_03_appeal_prosecution_tolling_omission_cceo_c1315?.summary ?? '',
                      theorems: ['proc03_witness_appeal_prosecution_tolling_omission_c1315', 'proc03_universal_cic_c1634_2_tolls_when_copy_withheld'],
                    },
                    {
                      id: 'PROC-DEAD-04',
                      tag: '5-YR QUINQUENNIUM',
                      tone: 'warn' as const,
                      title: 'Universal 5-Year Contentious Prescription (CCEO c. 1151) vs. Canonized Civil Law (CIC cc. 1492 §1, 197)',
                      canons: consecrated.scans.scan_b_processual_deadlines.findings.PROC_DEAD_04_contentious_prescription_quinquennium_split?.canons.join(' · ') ?? '',
                      summary: consecrated.scans.scan_b_processual_deadlines.findings.PROC_DEAD_04_contentious_prescription_quinquennium_split?.summary ?? '',
                      theorems: ['proc04_witness_contentious_quinquennium_split', 'proc04_universal_contentious_quinquennium_band'],
                    },
                    {
                      id: 'PROC-DEAD-05',
                      tag: 'PEREMPTION',
                      tone: 'neutral' as const,
                      title: 'Particular-Law Peremption Override (CIC c. 1520) vs. Rigid 6-Month Abatement (CCEO c. 1201)',
                      canons: consecrated.scans.scan_b_processual_deadlines.findings.PROC_DEAD_05_peremption_particular_law_override_split?.canons.join(' · ') ?? '',
                      summary: consecrated.scans.scan_b_processual_deadlines.findings.PROC_DEAD_05_peremption_particular_law_override_split?.summary ?? '',
                      theorems: ['proc05_witness_peremption_particular_law_override_split'],
                    },
                    {
                      id: 'PROC-DEAD-06',
                      tag: 'EASTERN CODIFIED',
                      tone: 'neutral' as const,
                      title: 'CCEO-Exclusive Codified Safeguards (10d Maintenance Cap c. 1163 §2, 1-mo Attentatum c. 1279, Arbitration cc. 1178–1182)',
                      canons: 'CCEO cc. 1163 §2, 1178, 1181–1182, 1279',
                      summary:
                        'Intentional Eastern procedural elaborations: fixed 10-day cap on interim maintenance decrees, 1-month attentatum auto-sanation, and a complete codified canonical arbitration timeline absent from CIC Book VII.',
                      theorems: ['proc_census_710_canons_exact_counts'],
                    },
                    {
                      id: 'PROC-SAFE',
                      tag: 'UNSAT FLOORS',
                      tone: 'pass' as const,
                      title: 'Universal Personal-Status Imprescriptibility & 15-Useful-Day Appeal Interposition Parity',
                      canons: 'CIC cc. 1492 §1, 1630 §1 · CCEO cc. 1151, 1311 §1',
                      summary:
                        'Actions concerning personal status (including marriage nullity) never prescribe in either Code, and 15-useful-day appeal interposition is 100% identical across CIC and CCEO.',
                      theorems: [
                        'proc_unsat_1_personal_status_imprescriptible_both_codes',
                        'proc_unsat_2_appeal_interposition_15_useful_days_parity',
                        'consecrated_and_processual_master_certificate',
                      ],
                    },
                  ].map((row, idx, arr) => (
                    <tr
                      key={row.id}
                      style={{
                        borderBottom: idx === arr.length - 1 ? undefined : '1px solid var(--rule-subtle)',
                      }}
                    >
                      <td className="py-2 pr-3 align-top">
                        <div className="font-mono-code text-[12px] font-bold" style={{ color: row.tone === 'pass' ? 'var(--pass)' : 'var(--accent)' }}>
                          {row.id}
                        </div>
                        <div className="mt-1">
                          <span className={`rect-tag rect-tag-${row.tone}`}>{row.tag}</span>
                        </div>
                      </td>
                      <td className="py-2 pr-3 align-top">
                        <div className="font-bold leading-snug" style={{ color: 'var(--ink)' }}>
                          {row.title}
                        </div>
                        <div className="mt-0.5 font-mono-code text-[11px]" style={{ color: 'var(--ink-muted)' }}>
                          {row.canons}
                        </div>
                        <div className="mt-1 text-[12.5px] leading-snug" style={{ color: 'var(--ink-secondary)' }}>
                          {row.summary}
                        </div>
                      </td>
                      <td className="py-2 align-top">
                        <div className="flex flex-col items-start gap-1">
                          {row.theorems.map((thm) => (
                            <button
                              key={thm}
                              type="button"
                              onClick={() => onJumpToTheorem(thm, 'ConsecratedAndProcessualAudit')}
                              className="cursor-pointer break-words text-left font-mono-code text-[11.5px] leading-snug underline [overflow-wrap:anywhere]"
                              style={{ color: row.tone === 'pass' ? 'var(--pass)' : 'var(--accent)' }}
                            >
                              {renderBreakableIdent(thm)}{'\u00A0'}↗
                            </button>
                          ))}
                        </div>
                      </td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>

            {/* Collapsible 14/14 Honest Zero-Defect Procedural Parity Ledger */}
            <details className="details-90s">
              <summary>
                <span className="details-caret flex flex-wrap items-center gap-2">
                  <span className="font-bold">
                    Honest Zero-Defect Dual-Code Procedural Parity Ledger (CIC Book VII ↔ CCEO Titles XXIV–XXVI)
                  </span>
                  <span className="rect-tag rect-tag-pass">14 / 14 EXACT PARITY</span>
                </span>
                <span className="font-mono-code text-[12px]" style={{ color: 'var(--ink-muted)' }}>
                  100% numeric &amp; procedural match
                </span>
              </summary>
              <div className="overflow-x-auto p-3">
                <table
                  className="w-full border-collapse text-left text-[13px]"
                  style={{
                    borderTop: '2px solid var(--ink)',
                    borderBottom: '2px solid var(--ink)',
                    backgroundColor: 'var(--bg)',
                  }}
                >
                  <thead>
                    <tr style={{ borderBottom: '1px solid var(--ink)', color: 'var(--ink-secondary)' }}>
                      <th className="py-1.5 pr-3 font-bold">ID</th>
                      <th className="py-1.5 pr-3 font-bold">Verified Identical Procedural Deadline</th>
                      <th className="py-1.5 pr-3 font-bold">CIC Book VII</th>
                      <th className="py-1.5 font-bold">CCEO Parallel</th>
                    </tr>
                  </thead>
                  <tbody>
                    {consecrated.scans.scan_b_processual_deadlines.verified_zero_defect_parity_ledger.map(
                      (p, idx, arr) => (
                        <tr
                          key={p.id}
                          style={{
                            borderBottom: idx === arr.length - 1 ? undefined : '1px solid var(--rule-subtle)',
                          }}
                        >
                          <td className="whitespace-nowrap py-1.5 pr-3 font-mono-code text-[12px] font-bold" style={{ color: 'var(--pass)' }}>
                            {p.id}
                          </td>
                          <td className="py-1.5 pr-3" style={{ color: 'var(--ink)' }}>
                            {p.topic}
                          </td>
                          <td className="whitespace-nowrap py-1.5 pr-3 font-mono-code text-[12px]" style={{ color: 'var(--ink-secondary)' }}>
                            {p.cic}
                          </td>
                          <td className="whitespace-nowrap py-1.5 font-mono-code text-[12px]" style={{ color: 'var(--ink-secondary)' }}>
                            {p.cceo}
                          </td>
                        </tr>
                      )
                    )}
                  </tbody>
                </table>
              </div>
            </details>
          </div>
        </section>
      )}

      {/* ═══════════════════════════════════════════════════════════════════ */}
      {/* SECTION 11: SACRAMENTS, TEACHING OFFICE & TEMPORAL GOODS AUDIT     */}
      {/* ═══════════════════════════════════════════════════════════════════ */}
      {finalBooks && (
        <section className="space-y-5">
          <div className="border-b pb-2" style={{ borderColor: 'var(--ink)' }}>
            <h3 className="text-[18px] font-bold" style={{ color: 'var(--ink)' }}>
              Sacraments, Teaching Office &amp; Temporal Goods Audit
            </h3>
            <p className="text-[14px]" style={{ color: 'var(--ink-secondary)' }}>
              Completes <strong>100% book-level blind corpus auditing</strong> across all 7 CIC Books and 31 CCEO
              Titles: scanning <strong>{finalBooks.summary.total_scanned_canons} canons</strong> (
              {finalBooks.summary.scan_a_sacraments_canons} Non-Matrimonial Sacraments,{' '}
              {finalBooks.summary.scan_b_teaching_canons} Teaching Office, and{' '}
              {finalBooks.summary.scan_c_temporal_canons} Temporal Goods &amp; Prescription;{' '}
              {finalBooks.summary.cic_scanned_canons} CIC + {finalBooks.summary.cceo_scanned_canons} CCEO) with{' '}
              {finalBooks.summary.verbatim_latin_anchors_verified} verbatim Latin anchors and{' '}
              {finalBooks.summary.z3_total_checks}/{finalBooks.summary.z3_total_checks} Z3 {finalBooks.z3_version}{' '}
              checks ({finalBooks.summary.z3_sat_checks} SAT + {finalBooks.summary.z3_unsat_checks} universal UNSAT
              floors) certified in{' '}
              <code className="font-mono-code text-[12.5px]">{finalBooks.summary.lean_certificate_module}</code>.
            </p>
          </div>

          {/* 11A: 594-Canon Census & Web-Edition Currency */}
          <div className="space-y-2.5">
            <div className="flex flex-wrap items-baseline justify-between gap-2">
              <h4 className="text-[15.5px] font-bold" style={{ color: 'var(--ink)' }}>
                1. 594-Canon Statutory Modality Census &amp; Web-Edition Currency
              </h4>
              <span className="font-mono-code text-[12px]" style={{ color: 'var(--ink-muted)' }}>
                Teaching Office: {finalBooks.empirical_census.teaching_office_combined_strict_invalidity}/
                {finalBooks.empirical_census.scan_b_teaching_total} (0.00%) strict invalidity in both Codes
              </span>
            </div>

            <div className="overflow-x-auto">
              <table
                className="w-full border-collapse text-left text-[13px]"
                style={{
                  borderTop: '2px solid var(--ink)',
                  borderBottom: '2px solid var(--ink)',
                  backgroundColor: 'var(--bg)',
                }}
              >
                <thead>
                  <tr style={{ borderBottom: '1px solid var(--ink)', color: 'var(--ink-secondary)' }}>
                    <th className="py-2 pr-3 font-bold">Code</th>
                    <th className="py-2 pr-3 font-bold">Audited Division</th>
                    <th className="py-2 pr-3 text-right font-bold">Canons</th>
                    <th className="py-2 pr-3 text-right font-bold">Strict Invalidity</th>
                    <th className="py-2 pr-3 text-right font-bold">Rate</th>
                    <th className="py-2 text-right font-bold">Liceity Markers</th>
                  </tr>
                </thead>
                <tbody>
                  {(
                    [
                      'scan_a_cic_sacraments',
                      'scan_a_cceo_sacraments',
                      'scan_b_cic_teaching',
                      'scan_b_cceo_teaching',
                      'scan_c_cic_temporal',
                      'scan_c_cceo_temporal',
                    ] as const
                  ).map((key) => {
                    const sc = finalBooks.empirical_census.scopes[key]
                    if (!sc) return null
                    const isZeroTeaching = sc.strict_invalidity_count === 0
                    return (
                      <tr key={key} style={{ borderBottom: '1px solid var(--rule-subtle)' }}>
                        <td className="py-1.5 pr-3">
                          <span className="rect-tag rect-tag-neutral">{sc.code}</span>
                        </td>
                        <td className="py-1.5 pr-3 font-bold" style={{ color: 'var(--ink)' }}>
                          {sc.label}
                        </td>
                        <td className="py-1.5 pr-3 text-right font-mono-code text-[12.5px]">
                          {sc.total_canons}
                        </td>
                        <td
                          className="py-1.5 pr-3 text-right font-mono-code text-[12.5px] font-bold"
                          style={{ color: isZeroTeaching ? 'var(--pass)' : 'var(--ink)' }}
                        >
                          {sc.strict_invalidity_count}
                        </td>
                        <td
                          className="py-1.5 pr-3 text-right font-mono-code text-[12.5px]"
                          style={{ color: isZeroTeaching ? 'var(--pass)' : 'var(--ink-secondary)' }}
                        >
                          {sc.strict_invalidity_pct.toFixed(2)}%
                        </td>
                        <td
                          className="py-1.5 text-right font-mono-code text-[12.5px]"
                          style={{ color: 'var(--ink-secondary)' }}
                        >
                          {sc.liceity_marker_count}
                        </td>
                      </tr>
                    )
                  })}
                  <tr className="font-bold" style={{ backgroundColor: 'var(--bg-subtle)', color: 'var(--ink)' }}>
                    <td className="py-2 pr-3 font-mono-code text-[12px]">TOTAL</td>
                    <td className="py-2 pr-3">
                      Combined Final-Books Scope ({finalBooks.empirical_census.cic_scanned_canons} CIC +{' '}
                      {finalBooks.empirical_census.cceo_scanned_canons} CCEO)
                    </td>
                    <td className="py-2 pr-3 text-right font-mono-code text-[12.5px]">
                      {finalBooks.empirical_census.combined_scanned_canons}
                    </td>
                    <td className="py-2 pr-3 text-right font-mono-code text-[12.5px]">
                      {finalBooks.empirical_census.combined_strict_invalidity_canons}
                    </td>
                    <td className="py-2 pr-3 text-right font-mono-code text-[12.5px]">
                      {(
                        (finalBooks.empirical_census.combined_strict_invalidity_canons /
                          finalBooks.empirical_census.combined_scanned_canons) *
                        100
                      ).toFixed(2)}
                      %
                    </td>
                    <td className="py-2 text-right font-mono-code text-[12.5px]">—</td>
                  </tr>
                </tbody>
              </table>
            </div>

            <div
              className="border p-3 text-[13.5px] leading-relaxed"
              style={{ borderColor: 'var(--rule)', backgroundColor: 'var(--bg-subtle)' }}
            >
              <div className="flex flex-wrap items-center gap-2">
                <span className="rect-tag rect-tag-fail">WL-NEW-01 · 1998 LAG</span>
                <strong style={{ color: 'var(--ink)' }}>
                  Web-Edition Lag Missing Since May 1998 on CCEO c. 598 §2 (1998 <em>Ad Tuendam Fidem</em> Art. 3)
                </strong>
              </div>
              <p className="mt-1" style={{ color: 'var(--ink-secondary)' }}>
                {finalBooks.web_edition_currency.newly_discovered_non_duplicate_lags[0]?.summary} All{' '}
                {finalBooks.web_edition_currency.deduplicated_competentias_2022_lags_count} 2022{' '}
                <em>Competentias</em> Teaching/Temporal lags (
                {finalBooks.web_edition_currency.deduplicated_competentias_2022_lags
                  .map((l) => l.existing_ledger_id)
                  .join(', ')}
                ) are strictly deduplicated within the consolidated 39-canon web-sync checklist (38 post-2015/2022
                canons plus WL-19 CCEO c. 598 §2 across 19 checkpoints;{' '}
                {finalBooks.web_edition_currency.confirmed_current_reforms_count} post-1983 reforms verified
                current on CIC cc. 750, 838, 868 §3, 1009).
              </p>
              <div className="mt-2 flex flex-wrap items-center gap-x-4 gap-y-1 text-[12.5px]">
                {(
                  [
                    'final_books_census_594_canons_exact',
                    'teaching_office_zero_strict_invalidity_both_codes',
                    'web_edition_currency_new_1998_lag_and_deduplicated_2022_lags',
                  ] as const
                ).map((thm) => (
                  <button
                    key={thm}
                    type="button"
                    onClick={() => onJumpToTheorem(thm, 'FinalBooksBlindAudit')}
                    className="cursor-pointer font-mono-code text-[12px] underline"
                    style={{ color: 'var(--accent)' }}
                  >
                    {renderBreakableIdent(thm)}
                    {'\u00A0'}↗
                  </button>
                ))}
              </div>
            </div>
          </div>

          {/* 11B: Verified Sacraments, Teaching Office & Temporal Goods Findings */}
          <div className="space-y-2.5">
            <div className="flex flex-wrap items-baseline justify-between gap-2">
              <h4 className="text-[15.5px] font-bold" style={{ color: 'var(--ink)' }}>
                2. Verified Cross-Code Findings &amp; Universal Safety Floors
              </h4>
              <span className="font-mono-code text-[12px]" style={{ color: 'var(--ink-muted)' }}>
                {finalBooks.summary.z3_sat_checks} SAT witnesses · {finalBooks.summary.z3_unsat_checks} universal UNSAT
                floors · 22 Lean theorems
              </span>
            </div>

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
                    <th className="w-[15%] py-2 pr-3 font-bold">Finding</th>
                    <th className="w-[60%] py-2 pr-3 font-bold">Verified Statutory Asymmetry or Safety Floor</th>
                    <th className="w-[25%] py-2 font-bold">Lean 4 Certificate</th>
                  </tr>
                </thead>
                <tbody>
                  {[
                    {
                      id: 'SAC-01',
                      tag: 'SACRAMENTS',
                      tone: 'warn' as const,
                      title: 'Emergency Unbaptized Non-Parent Minister & Orthodox Baptismal Sponsor Split',
                      canons: 'CIC cc. 861 §2, 874 §2 · CCEO cc. 677 §2, 685 §3',
                      summary:
                        'In necessity, CIC c. 861 §2 permits any human with proper intent to baptize, whereas CCEO c. 677 §2 enumerates baptized faithful or parents; conversely, CCEO c. 685 §3 admits an Eastern Orthodox Christian as a full sponsor (patrinus) alongside a Catholic sponsor, whereas CIC c. 874 §2 restricts non-Catholics to witness (testis tantum).',
                      theorems: ['sac01_emergency_baptism_and_orthodox_sponsor_split'],
                    },
                    {
                      id: 'SAC-02',
                      tag: 'PENANCE',
                      tone: 'warn' as const,
                      title: 'General Absolution Explicit Validity & Worldwide Confession Rector-Permission Liceity',
                      canons: 'CIC cc. 962 §1, 967 §2 · CCEO cc. 721 §1, 722 §4',
                      summary:
                        'CIC c. 962 §1 explicitly marks resolution to confess grave sins individually as required for validity (valide fruatur), while CCEO c. 721 §1 omits valide; CCEO c. 722 §4 additionally requires at least presumed permission of the church rector for licit worldwide exercise of confession faculties.',
                      theorems: ['sac02_penance_general_absolution_and_worldwide_liceity_split'],
                    },
                    {
                      id: 'SAC-03',
                      tag: '12-YR BAND',
                      tone: 'fail' as const,
                      title: 'Holy Orders Prerequisites: 12-Year Married Permanent Deacon Band (Ages 23..34), Presbyterate 24 vs. 25, Interval & Study Split',
                      canons: 'CIC cc. 1031 §§1–2, 1032 §1 · CCEO cc. 759 §1, 760 §1',
                      summary:
                        'Married permanent deacon candidates aged 23 through 34 (12-year universal band) meet CCEO c. 759 §1 age requirements but fall below the Latin 35-year minimum (CIC c. 1031 §2); parallel statutory splits govern presbyteral age (24 vs. 25), diaconate-to-presbyterate interval (0 vs. 6 months), and theology study duration (4 vs. 5 years).',
                      theorems: [
                        'sac03_holy_orders_age_interval_and_formation_splits',
                        'sac03_universal_married_perm_deacon_12yr_band',
                      ],
                    },
                    {
                      id: 'SAC-04',
                      tag: 'EASTERN TRADITION',
                      tone: 'neutral' as const,
                      title: 'Quarantined Eastern Sacramental Traditions (Presbyteral Chrismation, Oil Blessing, Child Anointing, Reserved Sins)',
                      canons: 'CCEO cc. 694–696, 727–729, 738, 741 · CIC cc. 882, 999, 1004',
                      summary:
                        'Presbyteral Chrismation (valid even for Latin faithful per c. 696), priest-blessed oil of the sick outside necessity (c. 741), anointing of seriously ill children prior to age of reason (c. 738), and Eastern reserved sins (cc. 727–729) are preserved patrimonial institutions quarantined from harmonization.',
                      theorems: ['sac04_eastern_sacramental_traditions_quarantined'],
                    },
                    {
                      id: 'TEACH-01',
                      tag: 'ORTHOGONAL FLIP',
                      tone: 'fail' as const,
                      title: 'Orthogonal Two-Way Theological Mandatum Flip (CIC c. 812 vs. CCEO c. 644)',
                      canons: 'CIC c. 812 · CCEO c. 644',
                      summary:
                        'Strict orthogonal divergence in both directions: CIC c. 812 requires a mandatum for theological disciplines at any institute of higher studies (including non-Catholic universities), whereas CCEO c. 644 scopes to Catholic universities across all disciplines touching faith and morals (including non-theological ethics/philosophy) and expressly codifies revocation for grave cause.',
                      theorems: [
                        'teach01_mandatum_orthogonal_two_way_flip',
                        'teach01_universal_mandatum_orthogonal_characterization',
                      ],
                    },
                    {
                      id: 'TEACH-02',
                      tag: 'CENSORSHIP',
                      tone: 'warn' as const,
                      title: 'Cross-Eparchial Approval Non-Portability & Non-Liturgical Scripture Licensing Split',
                      canons: 'CIC cc. 824 §1, 825 §1 · CCEO cc. 655 §§1, 3, 663 §2',
                      summary:
                        'CCEO c. 663 §2 expressly bars using books approved by one local Hierarch in another eparchy without explicit consent of the second Hierarch, absent from CIC c. 824 §1; for non-liturgical Scripture editions, CCEO c. 655 §3 accepts single-bishop ecclesiastical license whereas CIC c. 825 §1 requires Apostolic See or Episcopal Conference approval.',
                      theorems: ['teach02_censorship_portability_and_scripture_split'],
                    },
                    {
                      id: 'TEACH-03',
                      tag: 'HOMILY & 1998 LAG',
                      tone: 'warn' as const,
                      title: 'Deacon Homily Particular-Law Gate & 1998 Ad Tuendam Fidem Web Lag (CCEO c. 598 §2)',
                      canons: 'CIC cc. 750 §2, 767 §1 · CCEO cc. 598 §2, 614 §4',
                      summary:
                        'Latin deacons hold an ordinary statutory right to preach the homily (CIC c. 767 §1), while Eastern deacons depend on particular law (CCEO c. 614 §4); audit also uncovered the omission of 1998 Ad Tuendam Fidem Art. 3 (CCEO c. 598 §2) missing on vatican.va since May 1998.',
                      theorems: ['teach03_deacon_homily_and_ad_tuendam_fidem_lag'],
                    },
                    {
                      id: 'TEMP-01',
                      tag: '20-YR BAND',
                      tone: 'fail' as const,
                      title: '20-Year Diocesan vs. Eparchial Property Prescription Divergence Band (Years 30..49)',
                      canons: 'CIC c. 1270 · CCEO c. 1019',
                      summary:
                        'Diocesan immovable and precious goods prescribe in 30 years under CIC c. 1270 (grouped with other public juridic persons), whereas eparchial and sui iuris Church property enjoys a 50-year statutory shield under CCEO c. 1019 — yielding an exact 20-year divergence band (elapsed years 30..49) universally characterized in Lean.',
                      theorems: [
                        'temp01_diocesan_vs_eparchial_prescription_20yr_band',
                        'temp01_universal_diocesan_eparchial_prescription_20yr_band',
                      ],
                    },
                    {
                      id: 'TEMP-02',
                      tag: '2022 REFORM SPLIT',
                      tone: 'warn' as const,
                      title: 'Post-2022 Competentias Art. 9 Split: Clerical Religious Mass/Liturgy Reduction Authority',
                      canons: 'CIC c. 1308 §§1, 4 (2022) · CCEO c. 1052 §§1, 5 (2022)',
                      summary:
                        'Although Competentias quasdam decernere Art. 9 simultaneously decentralized Mass/Divine Liturgy obligation reductions from the Apostolic See, CIC c. 1308 §§1, 4 restrict religious competence to the Supreme Moderator alone, whereas CCEO c. 1052 §1 empowers any Major Superior (including provincials) while §5 explicitly bars subdelegation.',
                      theorems: ['temp02_competentias_2022_mass_reduction_superior_split'],
                    },
                    {
                      id: 'TEMP-03',
                      tag: 'TEMPORAL GOODS',
                      tone: 'neutral' as const,
                      title: 'Non-Worsening Third-Party Ecclesiastical Leases & Pious Foundation Structural Splits',
                      canons: 'CIC cc. 1297, 1303, 1306 §1 · CCEO cc. 1048 §1, 1050',
                      summary:
                        'CIC c. 1297 mandates Episcopal Conference norms for leasing ecclesiastical goods regardless of patrimonial worsening (omitted in CCEO Title XXIII); CCEO c. 1048 §1 reserves erection of autonomous pious foundations to the eparchial bishop or higher authority, while CIC c. 1306 §1 explicitly mandates written recording even of oral foundations.',
                      theorems: ['temp03_leases_and_pious_foundation_asymmetries'],
                    },
                    {
                      id: 'SAFE-FINAL',
                      tag: '5 UNSAT FLOORS',
                      tone: 'pass' as const,
                      title: 'Universal Sacramental, Teaching Office & Temporal Goods Safety Floors',
                      canons: 'CIC cc. 198–199, 767, 817, 976–983, 1003, 1024, 1269–1270, 1298, 1304 · CCEO parallels',
                      summary:
                        'All five universal UNSAT invariants verified across both Codes: accomplice absolution invalidity, danger-of-death absolution, inviolable sacramental seal, priest-only Anointing and baptized-male Holy Orders validity; 0/159 Teaching Office strict invalidity, lay homily bar, and Apostolic See canonical-degree gate; continuous good-faith prescription, all 7 imprescriptible categories, 100-year Apostolic See prescription, sacred-thing bar, 4th-degree self-dealing bar, and written foundation acceptance validity.',
                      theorems: [
                        'safe_sac01_penance_validity_and_seal_floor',
                        'safe_sac02_anointing_and_holy_orders_validity_floor',
                        'safe_teach01_lay_homily_and_canonical_degree_floor',
                        'safe_temp01_good_faith_and_imprescriptible_floor',
                        'safe_temp02_apostolic_see_and_foundation_validity_floor',
                        'final_books_master_summary_certificate',
                      ],
                    },
                  ].map((row, idx, arr) => (
                    <tr
                      key={row.id}
                      style={{
                        borderBottom: idx === arr.length - 1 ? undefined : '1px solid var(--rule-subtle)',
                      }}
                    >
                      <td className="py-2 pr-3 align-top">
                        <div
                          className="font-mono-code text-[12px] font-bold"
                          style={{ color: row.tone === 'pass' ? 'var(--pass)' : 'var(--accent)' }}
                        >
                          {row.id}
                        </div>
                        <div className="mt-1">
                          <span className={`rect-tag rect-tag-${row.tone}`}>{row.tag}</span>
                        </div>
                      </td>
                      <td className="py-2 pr-3 align-top">
                        <div className="font-bold leading-snug" style={{ color: 'var(--ink)' }}>
                          {row.title}
                        </div>
                        <div className="mt-0.5 font-mono-code text-[11px]" style={{ color: 'var(--ink-muted)' }}>
                          {row.canons}
                        </div>
                        <div className="mt-1 text-[12.5px] leading-snug" style={{ color: 'var(--ink-secondary)' }}>
                          {row.summary}
                        </div>
                      </td>
                      <td className="py-2 align-top">
                        <div className="flex flex-col items-start gap-1">
                          {row.theorems.map((thm) => (
                            <button
                              key={thm}
                              type="button"
                              onClick={() => onJumpToTheorem(thm, 'FinalBooksBlindAudit')}
                              className="cursor-pointer break-words text-left font-mono-code text-[11.5px] leading-snug underline [overflow-wrap:anywhere]"
                              style={{ color: row.tone === 'pass' ? 'var(--pass)' : 'var(--accent)' }}
                            >
                              {renderBreakableIdent(thm)}
                              {'\u00A0'}↗
                            </button>
                          ))}
                        </div>
                      </td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
          </div>
        </section>
      )}

      {/* ═══════════════════════════════════════════════════════════════════ */}
      {/* SECTION 12: 3,298-CANON DIRECTED CITATION GRAPH TOPOLOGY & HUBS    */}
      {/* ═══════════════════════════════════════════════════════════════════ */}
      {citeGraph && (
        <section className="space-y-5">
          <div className="border-b pb-2" style={{ borderColor: 'var(--ink)' }}>
            <h3 className="text-[18px] font-bold" style={{ color: 'var(--ink)' }}>
              3,298-Canon Directed Citation Graph Topology &amp; Hub Census
            </h3>
            <p className="text-[14px]" style={{ color: 'var(--ink-secondary)' }}>
              Complete directed cross-reference topology across all{' '}
              <strong>{citeGraph.summary.totalNodes.toLocaleString()} canons</strong> (
              {citeGraph.summary.cicNodes.toLocaleString()} CIC +{' '}
              {citeGraph.summary.cceoNodes.toLocaleString()} CCEO):{' '}
              <strong>{citeGraph.summary.totalPointEdges} unique point edges</strong> (
              {citeGraph.summary.cicPointEdges} CIC + {citeGraph.summary.cceoPointEdges} CCEO) and{' '}
              <strong>{citeGraph.summary.totalAllEdgesInclRanges.toLocaleString()} range-expanded edges</strong> (
              {citeGraph.summary.cicAllEdgesInclRanges} CIC + {citeGraph.summary.cceoAllEdgesInclRanges} CCEO),
              universal directed handshaking (∑out = ∑in = |E|), {citeGraph.summary.selfLoops} self-loops,{' '}
              {citeGraph.summary.danglingTargets} dangling targets, {citeGraph.summary.driftCount} post-2015 drifts,{' '}
              {citeGraph.summary.primarySize2SccCount} size-2 Tarjan SCCs, and{' '}
              {citeGraph.summary.webLagTotal} deduplicated{' '}
              <code className="font-mono-code text-[12px]">vatican.va</code> web lags certified in{' '}
              <code className="font-mono-code text-[12.5px]">{citeGraph.lean_kernel_module}</code>.
            </p>
          </div>

          {/* 12A: Directed Topology & Handshaking Census Table */}
          <div className="space-y-2.5">
            <div className="flex flex-wrap items-baseline justify-between gap-2">
              <h4 className="text-[15.5px] font-bold" style={{ color: 'var(--ink)' }}>
                1. Dual-Code Graph Metrics, Degree Extremes &amp; Handshaking Invariant
              </h4>
              <span className="font-mono-code text-[12px]" style={{ color: 'var(--pass)' }}>
                Handshaking ∑out = ∑in = |E| verified · 0 self-loops · 0 dangling targets
              </span>
            </div>

            <div className="overflow-x-auto">
              <table
                className="w-full border-collapse text-left text-[13px]"
                style={{
                  borderTop: '2px solid var(--ink)',
                  borderBottom: '2px solid var(--ink)',
                  backgroundColor: 'var(--bg)',
                }}
              >
                <thead>
                  <tr style={{ borderBottom: '1px solid var(--ink)', color: 'var(--ink-secondary)' }}>
                    <th className="py-2 pr-3 font-bold">Graph Metric</th>
                    <th className="py-2 pr-3 text-right font-bold">CIC 1983</th>
                    <th className="py-2 pr-3 text-right font-bold">CCEO 1990</th>
                    <th className="py-2 text-right font-bold">Combined Corpus</th>
                  </tr>
                </thead>
                <tbody>
                  {[
                    [
                      'Canon Nodes',
                      citeGraph.cic_topology.nodeCount.toLocaleString(),
                      citeGraph.cceo_topology.nodeCount.toLocaleString(),
                      citeGraph.summary.totalNodes.toLocaleString(),
                    ],
                    [
                      'Unique Point Citation Edges',
                      citeGraph.cic_topology.uniquePointEdges.toLocaleString(),
                      citeGraph.cceo_topology.uniquePointEdges.toLocaleString(),
                      citeGraph.summary.totalPointEdges.toLocaleString(),
                    ],
                    [
                      'Unique All Edges (Range-Expanded)',
                      citeGraph.cic_topology.uniqueAllEdgesInclRanges.toLocaleString(),
                      citeGraph.cceo_topology.uniqueAllEdgesInclRanges.toLocaleString(),
                      citeGraph.summary.totalAllEdgesInclRanges.toLocaleString(),
                    ],
                    [
                      'Cross-Book / Cross-Title All Edges',
                      citeGraph.cic_topology.crossDivisionAllEdges.toLocaleString(),
                      citeGraph.cceo_topology.crossDivisionAllEdges.toLocaleString(),
                      (
                        citeGraph.cic_topology.crossDivisionAllEdges +
                        citeGraph.cceo_topology.crossDivisionAllEdges
                      ).toLocaleString(),
                    ],
                    [
                      'Isolated Canons (in = 0, out = 0, All Graph)',
                      citeGraph.cic_topology.isolatedNodesAllGraph.toLocaleString(),
                      citeGraph.cceo_topology.isolatedNodesAllGraph.toLocaleString(),
                      citeGraph.summary.totalIsolatedAll.toLocaleString(),
                    ],
                    [
                      'Max Point In-Degree Hub',
                      `c. ${citeGraph.cic_topology.maxPointInDegree.canon} (${citeGraph.cic_topology.maxPointInDegree.degree} in)`,
                      `c. ${citeGraph.cceo_topology.maxPointInDegree.canon} (${citeGraph.cceo_topology.maxPointInDegree.degree} in)`,
                      `CIC c. ${citeGraph.cic_topology.maxPointInDegree.canon} (${citeGraph.cic_topology.maxPointInDegree.degree})`,
                    ],
                    [
                      'Max All Out-Degree Hub',
                      `c. ${citeGraph.cic_topology.maxAllOutDegree.canon} (${citeGraph.cic_topology.maxAllOutDegree.degree} out)`,
                      `c. ${citeGraph.cceo_topology.maxAllOutDegree.canon} (${citeGraph.cceo_topology.maxAllOutDegree.degree} out)`,
                      `CCEO c. ${citeGraph.cceo_topology.maxAllOutDegree.canon} (${citeGraph.cceo_topology.maxAllOutDegree.degree})`,
                    ],
                    [
                      'Modality Overlay: Strict Invalidity / Consensus / Consilium / Thresholds',
                      `${citeGraph.summary.modalityOverlay.strictInvalidity.cic} / ${citeGraph.summary.modalityOverlay.governanceConsensus.cic} / ${citeGraph.summary.modalityOverlay.governanceConsilium.cic} / ${citeGraph.summary.modalityOverlay.numericThresholds.cic}`,
                      `${citeGraph.summary.modalityOverlay.strictInvalidity.cceo} / ${citeGraph.summary.modalityOverlay.governanceConsensus.cceo} / ${citeGraph.summary.modalityOverlay.governanceConsilium.cceo} / ${citeGraph.summary.modalityOverlay.numericThresholds.cceo}`,
                      `${citeGraph.summary.modalityOverlay.strictInvalidity.total} / ${citeGraph.summary.modalityOverlay.governanceConsensus.total} / ${citeGraph.summary.modalityOverlay.governanceConsilium.total} / ${citeGraph.summary.modalityOverlay.numericThresholds.total}`,
                    ],
                  ].map(([label, cicVal, cceoVal, totVal], idx, arr) => (
                    <tr
                      key={label}
                      style={{
                        borderBottom: idx === arr.length - 1 ? undefined : '1px solid var(--rule-subtle)',
                      }}
                    >
                      <td className="py-1.5 pr-3 font-bold" style={{ color: 'var(--ink)' }}>
                        {label}
                      </td>
                      <td className="py-1.5 pr-3 text-right font-mono-code text-[12.5px]">
                        {cicVal}
                      </td>
                      <td className="py-1.5 pr-3 text-right font-mono-code text-[12.5px]">
                        {cceoVal}
                      </td>
                      <td className="py-1.5 text-right font-mono-code text-[12.5px] font-bold">
                        {totVal}
                      </td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
          </div>

          {/* 12B: Top-10 Citation Hubs (Side-by-Side CIC & CCEO) */}
          <div className="space-y-2.5">
            <h4 className="text-[15.5px] font-bold" style={{ color: 'var(--ink)' }}>
              2. Top-10 Most-Cited Statutory Hubs in CIC 1983 and CCEO 1990
            </h4>

            <div className="grid gap-5 md:grid-cols-2">
              {(
                [
                  ['CIC 1983 Top-10 Hubs', 'CIC', citeGraph.cic_topology.top15Hubs.slice(0, 10)],
                  ['CCEO 1990 Top-10 Hubs', 'CCEO', citeGraph.cceo_topology.top15Hubs.slice(0, 10)],
                ] as const
              ).map(([title, codeLbl, hubs]) => (
                <div key={codeLbl} className="min-w-0 overflow-x-auto">
                  <div className="mb-1.5 text-[13.5px] font-bold" style={{ color: 'var(--ink)' }}>
                    {title}
                  </div>
                  <table
                    className="w-full border-collapse text-left text-[12.5px]"
                    style={{
                      borderTop: '2px solid var(--ink)',
                      borderBottom: '2px solid var(--ink)',
                      backgroundColor: 'var(--bg)',
                    }}
                  >
                    <thead>
                      <tr style={{ borderBottom: '1px solid var(--ink)', color: 'var(--ink-secondary)' }}>
                        <th className="py-1.5 pr-2 font-bold">#</th>
                        <th className="py-1.5 pr-2 font-bold">Canon</th>
                        <th className="py-1.5 pr-2 font-bold">Canonical Hub Subject</th>
                        <th className="py-1.5 text-right font-bold">In (Pt / All)</th>
                      </tr>
                    </thead>
                    <tbody>
                      {hubs.map((h, idx) => (
                        <tr
                          key={`${codeLbl}-${h.canon}`}
                          style={{
                            borderBottom:
                              idx < hubs.length - 1 ? '1px solid var(--rule-subtle)' : undefined,
                          }}
                        >
                          <td className="py-1.5 pr-2 font-mono-code text-[11.5px]" style={{ color: 'var(--ink-muted)' }}>
                            {h.rank}
                          </td>
                          <td className="whitespace-nowrap py-1.5 pr-2 font-mono-code text-[12px] font-bold" style={{ color: 'var(--accent)' }}>
                            c. {h.canon}
                          </td>
                          <td className="py-1.5 pr-2 leading-snug" style={{ color: 'var(--ink-secondary)' }}>
                            {h.label}
                          </td>
                          <td className="whitespace-nowrap py-1.5 text-right font-mono-code text-[11.5px] font-bold">
                            {h.pointInDegree} / {h.allInDegree}
                          </td>
                        </tr>
                      ))}
                    </tbody>
                  </table>
                </div>
              ))}
            </div>

            <div className="flex flex-wrap items-center gap-x-4 gap-y-1 pt-1 text-[12.5px]">
              <span className="font-bold" style={{ color: 'var(--ink-secondary)' }}>
                Verified graph topology theorems:
              </span>
              {(
                [
                  'citation_graph_exact_node_and_edge_totals',
                  'citation_graph_zero_self_loops_and_zero_dangling_canons',
                  'citation_graph_exact_five_size2_sccs_and_eight_drifts',
                  'citation_graph_exact_39_deduplicated_web_lags',
                  'citation_graph_top_hubs_in_bounds_and_ordered',
                  'citation_graph_degree_handshaking_verified',
                  'citation_graph_modality_overlay_exact_parity',
                  'citation_graph_integrity_check_verified',
                ] as const
              ).map((thm) => (
                <button
                  key={thm}
                  type="button"
                  onClick={() => onJumpToTheorem(thm, 'CitationGraphAudit')}
                  className="cursor-pointer font-mono-code text-[12px] underline"
                  style={{ color: 'var(--accent)' }}
                >
                  {renderBreakableIdent(thm)}
                  {'\u00A0'}↗
                </button>
              ))}
            </div>
          </div>
        </section>
      )}

      {/* ═══════════════════════════════════════════════════════════════════ */}
      {/* SECTION 13: PUBLISHED 36-CASE JURISPRUDENCE BENCHMARK & WHAT-IF    */}
      {/* ═══════════════════════════════════════════════════════════════════ */}
      <RotaSignaturaBenchmarkView onJumpToTheorem={onJumpToTheorem} />
    </div>
  )
}
