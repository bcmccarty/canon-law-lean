export interface SafetyAudit {
  sorryCount: number
  admitCount: number
  customAxiomCount: number
  nativeDecideCount: number
  unsafeCount: number
  partialCount: number
}

export interface VerificationReport {
  status: string
  verifiedAt: string
  toolchain: string
  dependencies: string
  publicTheorems?: number
  lakeBuild: {
    command: string
    summary?: string
    exitCode: number
    warnings: number
    errors: number
  }
  nativeExecutables?: {
    files: number
    lines: number
    executables: {
      name: string
      file: string
      lines: number
      summary: string
    }[]
  }
  safetyAudit: SafetyAudit
  collectAxioms: {
    constantsAudited: number
    compiledThmInfo?: number
    standardAxioms: string[]
    customAxiomsDetected: string[]
    perModuleConstants?: Record<string, number>
    notes: string
  }
  auditHighlights: string[]
}

export type CoverageKind =
  | 'formalizedLogic'
  | 'formalizedBoundary'
  | 'pastoralOrExhortatory'
  | 'particularLawDelegated'

export interface CatalogSectionEntry {
  bookKey: string
  bookNumber: number
  bookNumeral: string
  bookLabel: string
  startCanon: number
  endCanon: number
  canonCount: number
  title: string
  coverageKind: CoverageKind
  module: string | null
  note: string
}

export interface CatalogBookBreakdown {
  bookKey: string
  number: number
  numeral: string
  label: string
  englishTitle: string
  latinTitle: string
  startCanon: number
  endCanon: number
  sectionCount: number
  totalCanons: number
  formalizedLogic: number
  formalizedBoundary: number
  formalizedTotal: number
  pastoralOrExhortatory: number
  particularLawDelegated: number
  pastoralOrDelegatedTotal: number
  formalizedPct: number
}

export interface CatalogData {
  totals: {
    sectionCount: number
    totalCanons: number
    formalizedLogic: number
    formalizedBoundary: number
    formalizedTotal: number
    pastoralOrExhortatory: number
    particularLawDelegated: number
    pastoralOrDelegatedTotal: number
    formalizedPct: number
  }
  byBook: CatalogBookBreakdown[]
  sections: CatalogSectionEntry[]
}

export interface ModuleCounts {
  total: number
  theorem: number
  def: number
  inductive: number
  structure: number
}

export interface CanonModule {
  module: string
  fileName: string
  order: number
  bookKey: string
  bookNumeral: string
  bookLabel: string
  latinTitle: string
  englishTitle: string
  canonRange: string
  summary: string
  highlights: string[]
  lineCount: number
  counts: ModuleCounts
  declarationCount: number
  safety: SafetyAudit
  moduleDoc: string
  sections: string[]
  canonNumbers: number[]
}

export type DeclKind = 'theorem' | 'def' | 'inductive' | 'structure' | 'abbrev'

export interface CanonDeclaration {
  id: string
  module: string
  name: string
  shortName: string
  qualifiedName: string
  namespace: string
  kind: DeclKind
  rawKind: string
  section: string | null
  subsection: string | null
  startLine: number
  docStartLine: number
  endLine: number
  doc: string
  signature: string
  source: string
  canonRefs: string[]
  canonNumbers: number[]
}

export interface CaseStudyTheorem {
  id: string
  name: string
  qualifiedName: string
  startLine: number
  endLine: number
  doc: string
  signature: string
  source: string
  canonRefs: string[]
}

export interface CaseStudy {
  index: number
  rawTitle: string
  title: string
  books: string[]
  canonRefs: string[]
  canonNumbers: number[]
  theoremCount: number
  theoremIds: string[]
  theorems: CaseStudyTheorem[]
}

export interface SmtUnsatProof {
  name: string
  result: string
  description: string
}

export interface SmtQueryEntry {
  id: string
  slug: string
  title: string
  canons: string[]
  symbolic_domain: string
  sat_status: string
  patch_status: string
  checks: number
  sat_count: number
  unsat_count: number
  elapsed_ms?: number
  witnesses: Record<string, unknown>[]
  unsat_proofs: SmtUnsatProof[]
  lean_replay_theorems: string[]
}

export interface SmtReport {
  solver: string
  z3_version: string
  lean_certificate_module: string
  lean_certificate_path: string
  total_queries: number
  total_smt_checks: number
  total_sat_witnesses: number
  total_unsat_proofs: number
  total_elapsed_ms?: number
  queries: SmtQueryEntry[]
}

export interface LatinEnactmentEntry {
  id: string
  latinTitle: string
  issuer: string
  kind: 'apostolicConstitution' | 'motuProprio' | 'dicasterialNote' | string
  promulgatedDate: string
  effectiveDate: string
  promulgatedYear: number
  modifiedCodes: string[]
  keyCanonsAffected: string[]
  summary: string
}

export interface LatinAnchorEntry {
  canon: number
  paragraph: string
  code: string
  bookNumber: number | null
  latinIncipit: string
  effectiveYear: number
  amendedBy: string | null
  leanModule: string
  keyPredicate: string
}

export interface LatinCorpusData {
  enactments: LatinEnactmentEntry[]
  anchors: LatinAnchorEntry[]
}

export interface CrossrefHubEntry {
  canon: number
  division: string
  point_in_degree: number
  all_in_degree: number
}

export interface CrossrefGraphStats {
  code: string
  canons_parsed: number
  unique_point_edges: number
  unique_all_edges_incl_ranges: number
  broken_paragraph_targets: Record<string, unknown>[]
  broken_item_targets: Record<string, unknown>[]
  top_15_hubs: CrossrefHubEntry[]
  nontrivial_sccs: number[][]
}

export interface CrossrefIncomingEntry {
  id: string
  code: 'CIC' | 'CCEO' | string
  amended_zone: string
  source_canon: number
  source_ref: string
  cited_target: string
  expected_post_amendment_target: string
  actual_current_target_topic: string
  broken_structural_item: boolean
  triage:
    | 'confirmed_unpatched_statutory_drift'
    | 'historical_drift_subsequently_patched'
    | 'verified_intact_or_range_citation'
    | string
  verified_verbatim_excerpt: string
}

export interface CrossrefEditionCheckpoint {
  code: 'CIC' | 'CCEO' | string
  enactment_year: number
  enactment: string
  canon_scope: string
  canon_count: number
  is_current_on_vatican_va: boolean
  triage: string
  evidence_note: string
}

export interface CrossrefAuditReport {
  summary: {
    total_canons_parsed: number
    cic_canons_parsed: number
    cceo_canons_parsed: number
    confirmed_unpatched_statutory_drifts: number
    confirmed_unpatched_drifts_cic: number
    confirmed_unpatched_drifts_cceo: number
    historical_drifts_subsequently_patched: number
    verified_intact_penal_incoming_pointers: number
    confirmed_vatican_web_edition_lag_canons: number
    confirmed_vatican_web_edition_lag_cic: number
    confirmed_vatican_web_edition_lag_cceo: number
    elapsed_ms?: number
  }
  cic_graph: CrossrefGraphStats
  cceo_graph: CrossrefGraphStats
  detector_b_incoming_audit: {
    total_external_source_canons_audited: number
    zone_counts: Record<string, number>
    entries: CrossrefIncomingEntry[]
  }
  detector_c_edition_currency: {
    total_checkpoints: number
    current_checkpoints: number
    lagging_checkpoints: number
    lagging_cic_canons: number
    lagging_cceo_canons: number
    total_lagging_canons: number
    checkpoints: CrossrefEditionCheckpoint[]
  }
}

export type VocareClassification =
  | 'technicalHarmonizationGap'
  | 'sharedPost2023Defect'
  | 'intentionalEasternTradition'

export interface VocareWitnessEntry {
  id: string
  classification: VocareClassification
  label: string
  cic_canons: string
  cceo_canons: string
  model: Record<string, unknown>
  explanation: string
}

export interface VocareDimensionEntry {
  id: string
  slug: string
  title: string
  canons: string[]
  symbolic_domain: string
  exhaustive_blocking_status: string
  checks: number
  sat_count: number
  unsat_count: number
  elapsed_ms?: number
  witnesses: VocareWitnessEntry[]
}

export interface VocareReport {
  solver: string
  z3_version: string
  audit_target: string
  vocare_peccatores_signed: string
  vocare_peccatores_effective: string
  vocare_peccatores_amended_canon_count: number
  vocare_peccatores_amended_canons: number[]
  lean_certificate_module: string
  lean_certificate_path: string
  total_dimensions: number
  total_smt_checks: number
  total_sat_checks: number
  total_unsat_proofs: number
  total_witnesses: number
  classification_summary: Record<VocareClassification, number>
  total_elapsed_ms?: number
  dimensions: VocareDimensionEntry[]
}

export interface MultibookUsdBand {
  z3_status: string
  min_split_usd: number
  max_split_usd: number
  band_width_usd: number
  diocesan_entity_chain: string
  pontifical_right_chain: string
  diocesan_right_chain: string
}

export interface MultibookReport {
  z3_version: string
  total_symbolic_variables: number
  total_elapsed_ms?: number
  lean_certificate_module: string
  intersections: {
    intersection_A: {
      name: string
      symbolic_variable_count: number
      elapsed_ms?: number
      findings: {
        A1_civil_valid_canonical_null_criminal_gap: {
          query_class: string
          z3_status: string
          description: string
        }
        A1_culpability_boundary_verified: {
          z3_status: string
          property: string
        }
        A2_valid_yet_criminally_punished_c1298_c1376: {
          query_class: string
          z3_status: string
          description: string
        }
        A3_sede_vacante_double_veto_and_recourse_trap: {
          query_class: string
          z3_status: string
          description: string
        }
        A4_same_diocese_three_way_usd_threshold_split: {
          query_class: string
          description: string
          bands: {
            small_diocese_under_500k: MultibookUsdBand
            large_diocese_500k_plus: MultibookUsdBand
          }
        }
      }
    }
    intersection_B: {
      name: string
      symbolic_variable_count: number
      elapsed_ms?: number
      findings: {
        B1_ceased_divine_impediment_and_patriarchal_sanation_split: {
          query_class: string
          z3_status: string
          description: string
          non_papal_ceased_divine_unsat: string
          patriarch_over_diocesan_bishop_defects: {
            defect: string
            latin_diocesan_bishop_cic_valid: boolean
            eastern_patriarch_cceo_valid: boolean
          }[]
        }
        B2_retroactivity_boundary_window_gap: {
          query_class: string
          z3_status: string
          description: string
        }
        B3_mixed_rite_ecclesia_supplet_vs_sanatio_split: {
          query_class: string
          z3_status: string
          description: string
        }
        B4_universal_sanatio_invariants_unsat: {
          query_class: string
          checks: Record<string, string>
        }
      }
    }
  }
}

export type EasternCoverageKind =
  | 'formalizedDualCode'
  | 'formalizedEmpiricalAudit'
  | 'parallelToCICOnly'
  | 'pastoralOrParticularLaw'

export interface EasternCatalogSectionEntry {
  titleKey: string
  titleNumber: number
  titleNumeral: string
  titleLabel: string
  startCanon: number
  endCanon: number
  canonCount: number
  heading: string
  coverageKind: EasternCoverageKind
  module: string | null
  note: string
}

export interface EasternCatalogTitleBreakdown {
  titleKey: string
  number: number
  numeral: string
  label: string
  latinTitle: string
  englishTitle: string
  startCanon: number
  endCanon: number
  sectionCount: number
  totalCanons: number
  formalizedDualCode: number
  formalizedEmpiricalAudit: number
  directlyFormalizedTotal: number
  parallelToCICOnly: number
  pastoralOrParticularLaw: number
  directlyFormalizedPct: number
}

export interface EasternCatalogData {
  totals: {
    titleCount: number
    sectionCount: number
    totalCanons: number
    formalizedDualCode: number
    formalizedEmpiricalAudit: number
    directlyFormalizedTotal: number
    parallelToCICOnly: number
    pastoralOrParticularLaw: number
    directlyFormalizedPct: number
  }
  byTitle: EasternCatalogTitleBreakdown[]
  sections: EasternCatalogSectionEntry[]
}

export type OfficialInstrumentKind =
  | 'authenticPerModumLegis'
  | 'officialDeclaration'
  | 'explanatoryNote'
  | 'particularResponse'
  | 'papalAllocution'

export type OfficialCrossCheckKind =
  | 'alignedWithExistingModule'
  | 'refinesExistingModule'
  | 'extendsNewCanonicalProvision'
  | 'supersededByPapalLegislation'

export interface OfficialInterpretationRecord {
  id: string
  year: number
  month: number
  day: number
  dateIso: string
  dateKey: number
  plenaryOrSessionDate: string
  approvalOrIssueDate: string
  officialCitation: string
  isAAS: boolean
  instrumentKind: OfficialInstrumentKind | string
  bookTag: string
  bookNumber: number
  bookNumeral: string
  canons: string
  dubiumSummary: string
  responsum: string
  rulingSummary: string
  crossCheckKind: OfficialCrossCheckKind | string
  crossCheckTarget: string
  crossCheckNuance: string | null
}

export interface AuthenticInterpretationsCompleteData {
  totals: {
    totalInstruments: number
    aasDubiaCount: number
    curialClarificationsCount: number
    publishedInAASCount: number
    crossCheckCounts: Record<OfficialCrossCheckKind, number>
  }
  entries: OfficialInterpretationRecord[]
}

export interface CceoDeepFinding {
  z3_status: string
  canons: string[]
  description?: string
  property?: string
  count?: number
  impediments?: string[]
  synthesized_band_min_usd?: number
  synthesized_band_max_usd?: number
}

export interface CceoDeepReport {
  z3_version: string
  total_symbolic_variables: number
  total_queries: number
  sat_witness_queries: number
  unsat_invariant_proofs: number
  total_elapsed_ms?: number
  lean_kernel_module: string
  modules: Record<
    string,
    {
      name: string
      symbolic_variable_count: number
      elapsed_ms?: number
      findings: Record<string, CceoDeepFinding>
    }
  >
}

export interface BlindV2Finding {
  query_class: string
  z3_status: string
  canons: string[]
  description?: string
  property?: string
}

export interface BlindV2Report {
  z3_version: string
  total_symbolic_variables: number
  total_queries: number
  sat_witnesses: number
  unsat_invariants: number
  lean_certificate_module: string
  intersections: {
    intersection_C: {
      name: string
      symbolic_variable_count: number
      findings: Record<string, BlindV2Finding>
    }
    intersection_D: {
      name: string
      symbolic_variable_count: number
      findings: Record<string, BlindV2Finding>
    }
  }
}

export interface DossierTheoremRef {
  module: string
  name: string
}

export interface DossierAffectedCrossref {
  source: string
  stale_target: string
  restored_target: string
  broken_structural_item: boolean
  drift_effect: string
}

export interface DossierProposalEntry {
  id: string
  tier: 'tier1_mechanical_crossref' | 'tier2_vocare_harmonization' | 'tier3_dual_code_structural' | string
  tier_label: string
  code: string
  canon_ref: string
  primary_canon_num: number
  secondary_canon_nums: number[]
  title: string
  defect_kind: string
  origin_reform: string
  affected_crossrefs: DossierAffectedCrossref[]
  textus_vigens: string
  textus_emendatus: string
  jcd_rationale: string
  witness_theorems: DossierTheoremRef[]
  patch_theorems: DossierTheoremRef[]
  zero_regression_note: string
}

export interface DossierPreservedEasternEntry {
  id: string
  cceo_canon_num: number
  canon_ref: string
  title: string
  rationale: string
  lean_theorem: string
}

export interface DossierWebSyncCheckpoint {
  id: string
  code: string
  enactment_year: number
  enactment: string
  canon_scope: string
  canon_count: number
  maintenance_category: string
  evidence_note: string
}

export interface AmendmentDossierData {
  schema_version: string
  title: string
  prepared_for: string
  lean_certificate_module: string
  lean_certificate_path: string
  markdown_dossier_path: string
  summary: {
    total_legislative_proposals: number
    tier1_mechanical_crossref_count: number
    tier1_cic_count: number
    tier1_cceo_count: number
    tier2_vocare_harmonization_count: number
    tier3_dual_code_structural_count: number
    tier4_cross_instrument_safeguarding_discretion_count?: number
    tier5_nonpenal_governance_dispensation_count?: number
    tier6_consecrated_processual_count?: number
    tier7_sacraments_temporal_final_count?: number
    preserved_eastern_traditions_excluded: number
    vatican_web_edition_lag_checkpoints: number
    vatican_web_edition_lag_total_canons: number
    vatican_web_edition_lag_cic_canons: number
    vatican_web_edition_lag_cceo_canons: number
    vatican_web_edition_lag_consecrated_subset_canons?: number
    vatican_web_edition_lag_final_books_competentias_subset_canons?: number
    vatican_web_edition_lag_ad_tuendam_fidem_1998_canons?: number
    verified_lean_theorem_refs: number
  }
  tiers: {
    id: string
    part: string
    title: string
    description: string
  }[]
  proposals: DossierProposalEntry[]
  preserved_eastern_traditions: DossierPreservedEasternEntry[]
  vatican_web_edition_sync_checklist: {
    maintenance_notice: string
    total_checkpoints: number
    total_lagging_canons: number
    cic_lagging_canons: number
    cceo_lagging_canons: number
    lean_verification_theorem: string
    checkpoints: DossierWebSyncCheckpoint[]
  }
}

export interface ModalityDivisionRow {
  division: string
  start_canon: number
  end_canon: number
  total_canons: number
  strict_invalidity_canons: number
  strict_invalidity_pct: number
  broad_invalidity_canons: number
  by_stem?: Record<string, number>
}

export interface ModalityAsymmetryEntry {
  id: string
  title: string
  category: string
  cic_ref: string
  cceo_ref: string
  cic_latin_anchor: string
  cceo_latin_anchor: string
  z3_status: string
  witnesses: Record<string, unknown>
  summary: string
}

export interface ModalityConvergenceEntry {
  id: string
  title: string
  cic_ref: string
  cceo_ref: string
  z3_status: string
  shared_thresholds: Record<string, unknown>
}

export interface ModalityAuditReport {
  schema_version: string
  z3_version: string
  corpus: {
    cic_canons: number
    cceo_canons: number
    total_canons: number
    cceo_overlay_applied: string
    cic_books_count: number
    cceo_divisions_count: number
  }
  modality_audit: {
    combined_strict_invalidity_canons: number
    combined_strict_invalidity_pct: number
    combined_broad_invalidity_canons: number
    cic: {
      total_canons: number
      strict_invalidity_count: number
      strict_invalidity_pct: number
      broad_invalidity_count: number
      broad_invalidity_pct: number
      by_stem: Record<string, number>
      by_division: ModalityDivisionRow[]
    }
    cceo: {
      total_canons: number
      strict_invalidity_count: number
      strict_invalidity_pct: number
      broad_invalidity_count: number
      broad_invalidity_pct: number
      by_stem: Record<string, number>
      by_division: ModalityDivisionRow[]
    }
  }
  threshold_audit: {
    combined_threshold_canons: number
    combined_threshold_pct: number
    cic: {
      total_canons: number
      any_threshold_count: number
      any_threshold_pct: number
      by_category: Record<string, number>
    }
    cceo: {
      total_canons: number
      any_threshold_count: number
      any_threshold_pct: number
      by_category: Record<string, number>
    }
  }
  z3_comparative_audit: {
    seed: number
    asymmetries_synthesized: number
    convergences_proved_unsat: number
    asymmetries: ModalityAsymmetryEntry[]
    convergences: ModalityConvergenceEntry[]
  }
}

export interface ParticularLawJurisdictionEntry {
  id: string
  name: string
  authority: string
  weekday_holy_days_count?: number
  weekday_holy_days_count_nationwide?: number
  weekday_holy_days_count_regional_max?: number
  friday_penance_lenten: string
  friday_penance_non_lenten: string
  c1083_liceity_age: string
}

export interface ParticularLawSatWitness {
  id: string
  domain: string
  title: string
  canons: string[]
  model: Record<string, unknown>
  lean_theorem: string
}

export interface ParticularLawUnsatInvariant {
  id: string
  status: string
  statement: string
  lean_theorem: string
}

export interface ParticularLawMatrixReport {
  schema_version: string
  solver: string
  z3_version: string
  lean_certificate_module: string
  lean_certificate_path: string
  jurisdictions: ParticularLawJurisdictionEntry[]
  summary: {
    total_jurisdictions: number
    total_smt_checks: number
    total_sat_witnesses: number
    total_unsat_universal_invariants: number
  }
  sat_witnesses: ParticularLawSatWitness[]
  unsat_universal_invariants: ParticularLawUnsatInvariant[]
}

export interface LeanSmtExportQueryResult {
  id: string
  suite?: 'v1_qf_lia' | 'v2_declare_datatype' | string
  logic?: string
  title: string
  canons: string
  expected: 'sat' | 'unsat' | string
  actual: 'sat' | 'unsat' | string
  model_verified_in_lean?: boolean | null
  passed: boolean
  z3_exit_code: number
  enum_decls?: string[]
  int_vars: string[]
  bool_vars: string[]
  enum_vars?: string[]
  model_summary: string
  smtlib2: string
}

export interface LeanSmtExportReport {
  schema_version: string
  generator: string
  logic?: string
  logics?: string[]
  smt_random_seed: number
  z3_version: string
  total_queries: number
  v1_queries?: number
  v2_datatype_queries?: number
  passed_queries: number
  sat_queries: number
  sat_models_verified_in_lean?: number
  all_sat_models_verified_in_lean?: boolean
  unsat_queries: number
  all_passed: boolean
  results: LeanSmtExportQueryResult[]
}

export interface NoveltyStressReport {
  schema_version: string
  z3_version: string
  lean_kernel_module: string
  deterministic_output: boolean
  summary: {
    stress_test_1_z3_vars: number
    stress_test_1_fragmented_profiles_of_60: number
    stress_test_1_cleric_fragmented_profiles: number
    stress_test_2_delict_canons_audited: number
    stress_test_2_cic_purely_facultative_specific_delicts: number
    stress_test_2_cceo_purely_facultative_specific_delicts: number
    stress_test_3_canons_scanned: number
    stress_test_3_true_orphan_paragraphs: number
    stress_test_3_total_sccs_size_ge_2: number
    stress_test_4_calendar_days_swept: number
    stress_test_4_mass_split_days: number
    stress_test_4_abstinence_split_days: number
    stress_test_4_any_split_days: number
  }
  stress_tests: {
    stress_test_1_vulnerable_adult_cube: {
      name: string
      symbolic_variable_count: number
      total_offense_victim_perp_grid: number
      fragmented_profile_count: number
      cleric_only_fragmented_count: number
      cleric_only_fragmented_profiles: {
        offense_kind: string
        victim_kind: string
        perpetrator_role: string
        velm_2023: boolean
        sst_2021: boolean
        cic_2021: boolean
        cceo_2023: boolean
      }[]
      novel_findings: Record<
        string,
        {
          z3_status: string
          canons: string[]
          summary?: string
          property?: string
        }
      >
    }
    stress_test_2_penal_discretion_audit: {
      name: string
      total_delict_canons_audited: number
      vocare_peccatores_2023_amended_canons_count: number
      cic_2021_part_ii_1364_1399: {
        total_canons: number
        mandatory_primary_total: number
        mandatory_only_count: number
        mandatory_with_optional_addon_count: number
        purely_facultative_count: number
        purely_facultative_canons: number[]
      }
      cceo_post2023_title_xxvii_1436_1467: {
        total_canons: number
        mandatory_primary_total: number
        mandatory_only_count: number
        mandatory_with_optional_addon_count: number
        purely_facultative_count: number
        purely_facultative_canons: number[]
      }
      novel_findings: {
        T2_1_sole_surviving_facultative_specific_delict_cceo_c1440: {
          cic_canon: string
          cic_modality: string
          cic_verbatim: string
          cceo_canon: string
          cceo_modality: string
          cceo_verbatim: string
          summary: string
        }
        T2_2_reversed_clerical_addon_discretion_eucharistic_profanation: {
          cic_canon: string
          cic_secondary_modality: string
          cic_verbatim: string
          cceo_canon: string
          cceo_secondary_modality: string
          cceo_verbatim: string
          summary: string
        }
        T2_3_structural_delict_coverage_gaps: {
          cic_only_delicts: string[]
          cceo_only_delicts: string[]
        }
      }
    }
    stress_test_3_structural_corpus_stress: {
      name: string
      total_canons_scanned: number
      cic: {
        canons_scanned: number
        non_existent_canon_refs: number
        self_referential_loops: number
        confirmed_true_orphan_paragraphs: number
        confirmed_true_orphan_items: number
        explicit_range_citations_count: number
        cycles_of_size_ge_3: number
        rejected_html_false_positives: {
          source: number
          target: number
          ref: string
          classification: string
          reason: string
        }[]
      }
      cceo_with_2015_mmi: {
        canons_scanned: number
        non_existent_canon_refs: number
        self_referential_loops: number
        confirmed_true_orphan_paragraphs: number
        confirmed_true_orphan_items: number
        explicit_range_citations_count: number
        cycles_of_size_ge_3: number
      }
      total_explicit_ranges: number
      complete_scc_taxonomy: {
        code: string
        canons: number[]
        edge_type: string
        theme: string
        novel_note?: string
      }[]
      zero_defect_verdict: string
    }
    stress_test_4_century_calendar_sweep: {
      name: string
      start_date: string
      end_date: string
      total_years: number
      leap_years_in_window: number
      secular_non_leap_year_note: string
      total_calendar_days: number
      rare_collisions: {
        dec8_sunday_to_dec9_ddw2025_non_obligatory: { count: number; years: number[] }
        good_friday_on_march_25_in_2025_2124: {
          count: number
          years: number[]
          exact_2000_2200_occurrences: number[]
          novel_computus_note: string
        }
        annunciation_holy_week_or_octave_to_easter_plus_8: {
          total_count: number
          years: number[]
          easter_sunday_on_mar25_years: number[]
          holy_saturday_on_mar25_years: number[]
          palm_sunday_on_mar25_15day_max_leap_years: number[]
        }
        annunciation_lenten_sunday_to_mar26: { count: number; years: number[] }
        saint_joseph_mar19_holy_week_to_sat_before_palm: { count: number; years: number[] }
        saint_joseph_mar19_lenten_sunday_to_mar20: { count: number; years: number[] }
        easter_april_25_corpus_christi_john_baptist_collision: { count: number; years: number[] }
        sacred_heart_on_jun24_john_baptist: { count: number; years: number[] }
        sacred_heart_on_jun29_peter_paul: { count: number; years: number[] }
      }
      five_conference_century_divergence: {
        mass_obligation_days_per_jurisdiction: Record<string, number>
        days_with_mass_obligation_split: number
        days_with_friday_abstinence_split: number
        days_with_any_mass_or_abstinence_split: number
        solemnity_friday_abstinence_lifts_c1251: number
        lenten_solemnity_friday_lifts_c1251: number
      }
    }
  }
}

export interface NonPenalBlindReport {
  schema_version: string
  generator: string
  corpus_summary: {
    cic_canons: number
    cceo_canons: number
    total_canons: number
    cceo_overlay: string
    offline_deterministic: boolean
  }
  scan_a_governance_census: {
    CIC: {
      total_canons: number
      raw_consensus_count: number
      excluded_non_governance_consensus_count: number
      governance_consensus_count: number
      governance_consensus_pct: number
      governance_consilium_count: number
      governance_consilium_pct: number
      both_count: number
      union_count: number
      union_pct: number
      named_bodies: Record<string, { count: number }>
    }
    CCEO: {
      total_canons: number
      raw_consensus_count: number
      excluded_non_governance_consensus_count: number
      governance_consensus_count: number
      governance_consensus_pct: number
      governance_consilium_count: number
      governance_consilium_pct: number
      both_count: number
      union_count: number
      union_pct: number
      named_bodies: Record<string, { count: number }>
    }
    combined: {
      total_canons: number
      governance_consensus_total: number
      governance_consilium_total: number
      governance_union_total: number
      cceo_to_cic_consensus_density_ratio: number
      cceo_to_cic_consilium_density_ratio: number
    }
  }
  scan_a_procedural_and_governance_findings: {
    procedural_contrasts: {
      id: string
      title: string
      cic_ref: string
      cceo_ref: string
      classification: string
      summary: string
    }[]
    governance_comparisons: {
      id: string
      title: string
      cic_ref: string
      cceo_ref: string
      cic_modality: string
      cceo_modality: string
      classification: string
      lean_theorem: string
      summary: string
      z3_query?: string
    }[]
  }
  scan_b_z3_suite: {
    z3_version: string
    random_seed: number
    total_checks: number
    sat_checks: number
    unsat_checks: number
    all_passed: boolean
    checks: {
      id: string
      suite: string
      title: string
      canons: string
      expected: string
      actual: string
      passed: boolean
      lean_theorem: string
      note: string
    }[]
  }
  honest_zero_defect_verdicts: {
    id: string
    scope: string
    verdict: string
    detail: string
  }[]
}

export interface ConsecratedProcessualReport {
  schema_version: string
  z3_version: string
  lean_kernel_module: string
  deterministic_output: boolean
  summary: {
    total_z3_symbolic_variables: number
    consecrated_canons_inspected: number
    competentias_2022_consecrated_web_lags: number
    processual_and_recourse_canons_scanned: number
    explicit_timed_canons_total: number
    cic_tempus_utile_canons: number
    cceo_tempus_utile_canons: number
    verified_consecrated_findings: number
    verified_processual_findings: number
    verified_zero_defect_parity_items: number
    universal_unsat_safety_invariants: number
  }
  scans: {
    scan_a_consecrated_life: {
      name: string
      symbolic_variable_count: number
      cic_canons_inspected: number
      cceo_canons_inspected: number
      competentias_2022_vatican_web_lag_count: number
      competentias_2022_vatican_web_lags: {
        code: string
        canon: number
        amendment: string
        lagging_on_vatican_va: boolean
        evidence: string
      }[]
      findings: Record<
        string,
        {
          z3_status: string
          classification?: string
          canons: string[]
          divergence_band_days?: number[]
          summary?: string
          property?: string
        }
      >
    }
    scan_b_processual_deadlines: {
      name: string
      symbolic_variable_count: number
      total_canons_scanned: number
      cic_book_vii_canons: number
      cceo_proc_and_recourse_canons: number
      cic_explicit_timed_canons_count: number
      cceo_explicit_timed_canons_count: number
      cic_tempus_utile_canons_count: number
      cceo_tempus_utile_canons_count: number
      tempus_utile_delta_cic_minus_cceo: number
      verified_zero_defect_parity_count: number
      verified_zero_defect_parity_ledger: {
        id: string
        topic: string
        cic: string
        cceo: string
      }[]
      findings: Record<
        string,
        {
          z3_status: string
          classification?: string
          canons: string[]
          summary?: string
          property?: string
          safeguards?: { canon: string; rule: string }[]
        }
      >
    }
  }
}

export interface DossierCertBridgeEntry {
  proposalNumber: number
  proposalId: string
  tier: string
  targetCanons: string
  leanRepairTheorem: string
  smtSatQueryId: string
  smtUnsatQueryId: string
}

export interface DossierCertificateBridgeData {
  module: string
  totalEntries: number
  entries: DossierCertBridgeEntry[]
}

export interface FinalBooksCensusScope {
  code: string
  label: string
  total_canons: number
  strict_invalidity_count: number
  strict_invalidity_pct: number
  strict_invalidity_canons: number[]
  broad_invalidity_count: number
  liceity_marker_count: number
}

export interface FinalBooksCheckEntry {
  id: string
  kind: string
  classification: string
  title: string
  lean_theorem: string
  z3_result: string
  witness?: Record<string, unknown>
}

export interface FinalBooksAuditReport {
  schema_version: string
  z3_version: string
  seed: number
  summary: {
    total_scanned_canons: number
    cic_scanned_canons: number
    cceo_scanned_canons: number
    scan_a_sacraments_canons: number
    scan_b_teaching_canons: number
    scan_c_temporal_canons: number
    verbatim_latin_anchors_verified: number
    z3_total_checks: number
    z3_sat_checks: number
    z3_unsat_checks: number
    deduplicated_competentias_web_lags: number
    newly_discovered_web_lags: number
    lean_certificate_module: string
  }
  empirical_census: {
    combined_scanned_canons: number
    cic_scanned_canons: number
    cceo_scanned_canons: number
    combined_strict_invalidity_canons: number
    cic_strict_invalidity_canons: number
    cceo_strict_invalidity_canons: number
    scan_a_sacraments_total: number
    scan_b_teaching_total: number
    scan_c_temporal_total: number
    teaching_office_combined_strict_invalidity: number
    scopes: Record<string, FinalBooksCensusScope>
  }
  scan_a_sacraments: {
    anchors: { code: string; canon: number; verbatim_latin: string }[]
    checks: FinalBooksCheckEntry[]
  }
  scan_b_teaching_office: {
    anchors: { code: string; canon: number; verbatim_latin: string }[]
    checks: FinalBooksCheckEntry[]
  }
  scan_c_temporal_goods: {
    anchors: { code: string; canon: number; verbatim_latin: string }[]
    checks: FinalBooksCheckEntry[]
  }
  web_edition_currency: {
    confirmed_current_reforms_count: number
    confirmed_current_reforms: { code: string; canon: number; reform: string; is_current: boolean }[]
    deduplicated_competentias_2022_lags_count: number
    deduplicated_competentias_2022_lags: {
      code: string
      canon: number
      article: string
      existing_ledger_id: string
      cached_phrase: string
      promulgated_2022_phrase: string
      is_lagging: boolean
    }[]
    newly_discovered_non_duplicate_lags: {
      id: string
      code: string
      canon: number
      reform: string
      lag_years_as_of_2025: number
      source_file: string
      summary: string
      is_lagging: boolean
    }[]
  }
}

export interface CitationGraphHub {
  rank: number
  canon: number
  pointInDegree: number
  allInDegree: number
  pointOutDegree: number
  allOutDegree: number
  division: string
  label: string
}

export interface CitationGraphDrift {
  id: string
  code: 'CIC' | 'CCEO'
  source: number
  sourceRef: string
  target: number
  targetSecondary: number | null
  citedTarget: string
  expectedTarget: string
  proposalId: string
  brokenItem: boolean
  issue: string
}

export interface CitationGraphScc {
  id: string
  code: 'CIC' | 'CCEO'
  canons: number[]
  edgeType: string
  theme: string
  resolution: string
}

export interface CitationGraphWebLag {
  checkpointId: string
  code: 'CIC' | 'CCEO'
  canon: number
  year: number
  instrument: string
  detail: string
}

export interface CitationGraphNode {
  out: number[]
  inc: number[]
  book: string
  tags: string[]
}

export interface CitationGraphMeta {
  schemaVersion: string
  leanKernelModule: string
  totalNodes: number
  cicNodes: number
  cceoNodes: number
  cicPointEdges: number
  cceoPointEdges: number
  totalPointEdges: number
  cicAllEdgesInclRanges: number
  cceoAllEdgesInclRanges: number
  totalAllEdgesInclRanges: number
  cicIsolatedAll: number
  cceoIsolatedAll: number
  totalIsolatedAll: number
  selfLoops: number
  danglingTargets: number
  driftCount: number
  primarySize2SccCount: number
  extendedPointSccCount: number
  webLagTotal: number
  webLagCic: number
  webLagCceo: number
  webLagCheckpoints: number
  modalityOverlay: {
    strictInvalidity: { cic: number; cceo: number; total: number }
    governanceConsensus: { cic: number; cceo: number; total: number }
    governanceConsilium: { cic: number; cceo: number; total: number }
    numericThresholds: { cic: number; cceo: number; total: number }
  }
}

export interface CitationGraphTopology {
  code: 'CIC' | 'CCEO'
  nodeCount: number
  uniquePointEdges: number
  uniqueAllEdgesInclRanges: number
  handshakingPointOutEqIn: boolean
  handshakingAllOutEqIn: boolean
  selfLoops: number
  danglingTargets: number
  crossDivisionPointEdges: number
  crossDivisionAllEdges: number
  isolatedNodesPointGraph: number
  isolatedNodesAllGraph: number
  maxPointInDegree: { canon: number; degree: number }
  maxPointOutDegree: { canon: number; degree: number }
  maxAllInDegree: { canon: number; degree: number }
  maxAllOutDegree: { canon: number; degree: number }
  top15Hubs: CitationGraphHub[]
  extendedPointSccs: number[][]
}

export interface CitationGraphReport {
  schema_version: string
  deterministic_output: boolean
  lean_kernel_module: string
  summary: CitationGraphMeta
  cic_topology: CitationGraphTopology
  cceo_topology: CitationGraphTopology
  drifts: CitationGraphDrift[]
  primary_size2_sccs: CitationGraphScc[]
  web_lags_39_deduplicated: CitationGraphWebLag[]
}

export interface CitationGraphWebAsset {
  meta: CitationGraphMeta
  drifts: CitationGraphDrift[]
  sccs: CitationGraphScc[]
  extendedPointSccs: { cic: number[][]; cceo: number[][] }
  webLags: CitationGraphWebLag[]
  topHubs: { cic: CitationGraphHub[]; cceo: CitationGraphHub[] }
  nodes: Record<string, CitationGraphNode>
}

export interface FullLatinCanonEntry {
  t: string
  inv: boolean
  out: number[]
  inc: number[]
}

export interface FullLatinCorpusAsset {
  generatedAt: string
  cicTotal: number
  cceoTotal: number
  cicStrictInvalidity: number
  cceoStrictInvalidity: number
  cceoOverlay: string
  cic: Record<string, FullLatinCanonEntry>
  cceo: Record<string, FullLatinCanonEntry>
}

export interface CanonDataset {
  generatedAt: string
  toolchain: string
  rootModule: {
    fileName: string
    lineCount: number
    imports: string[]
  }
  stats: {
    moduleCount: number
    bookCount: number
    totalLines: number
    moduleLines: number
    totalDeclarations: number
    totalTheorems: number
    totalDefs: number
    totalInductives: number
    totalStructures: number
    distinctCanonsReferenced: number
    staticSafety: SafetyAudit
  }
  verification: VerificationReport | null
  catalog: CatalogData | null
  easternCatalog?: EasternCatalogData | null
  authenticInterpretationsComplete?: AuthenticInterpretationsCompleteData | null
  smtReport?: SmtReport | null
  latinCorpus?: LatinCorpusData | null
  crossrefAuditReport?: CrossrefAuditReport | null
  vocareReport?: VocareReport | null
  multibookReport?: MultibookReport | null
  cceoDeepReport?: CceoDeepReport | null
  blindV2Report?: BlindV2Report | null
  amendmentDossier?: AmendmentDossierData | null
  modalityAuditReport?: ModalityAuditReport | null
  particularLawReport?: ParticularLawMatrixReport | null
  leanSmtExportReport?: LeanSmtExportReport | null
  noveltyStressReport?: NoveltyStressReport | null
  nonpenalBlindReport?: NonPenalBlindReport | null
  consecratedProcessualReport?: ConsecratedProcessualReport | null
  finalBooksAuditReport?: FinalBooksAuditReport | null
  citationGraphReport?: CitationGraphReport | null
  dossierCertificateBridge?: DossierCertificateBridgeData | null
  modules: CanonModule[]
  declarations: CanonDeclaration[]
  caseStudies: CaseStudy[]
}

export type MainTab = 'calculator' | 'canons' | 'analysis' | 'index' | 'cases' | 'audit'
export type CalculatorDomain =
  | 'matrimony'
  | 'remedies'
  | 'sacraments'
  | 'penal'
  | 'governance'
  | 'alienation'
  | 'processes'
  | 'particularLaw'
  | 'timeline'
  | 'openTexture'
  | 'conclaveEastern'
