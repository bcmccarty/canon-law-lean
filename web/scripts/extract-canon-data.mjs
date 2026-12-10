#!/usr/bin/env node
/**
 * Build-time Lean 4 source & 1,752-Canon Catalog extractor for Codex Iuris Canonici.
 * Parses ../lean-toolchain, ../CanonLaw.lean, all ../CanonLaw/*.lean modules,
 * and ../CanonLaw/Catalog.lean's canonCatalog into src/data/canonData.json.
 */
import fs from 'node:fs'
import path from 'node:path'
import { fileURLToPath } from 'node:url'

const __filename = fileURLToPath(import.meta.url)
const __dirname = path.dirname(__filename)
const WEB_DIR = path.resolve(__dirname, '..')
const REPO_DIR = path.resolve(WEB_DIR, '..')
const CANON_DIR = path.join(REPO_DIR, 'CanonLaw')
const OUTPUT_PATH = path.join(WEB_DIR, 'src', 'data', 'canonData.json')
const VERIFICATION_PATH = path.join(WEB_DIR, 'src', 'data', 'verification.json')
const SMT_REPORT_PATH = path.join(REPO_DIR, 'tools', 'smt_report.json')
const CROSSREF_AUDIT_REPORT_PATH = path.join(REPO_DIR, 'tools', 'crossref_audit_report.json')
const VOCARE_REPORT_PATH = path.join(REPO_DIR, 'tools', 'vocare_report.json')
const MULTIBOOK_REPORT_PATH = path.join(REPO_DIR, 'tools', 'multibook_report.json')
const CCEO_DEEP_REPORT_PATH = path.join(REPO_DIR, 'tools', 'cceo_deep_report.json')
const BLIND_V2_REPORT_PATH = path.join(REPO_DIR, 'tools', 'blind_v2_report.json')
const AMENDMENT_DOSSIER_PATH = path.join(REPO_DIR, 'dossier', 'amendment_proposals.json')
const MODALITY_AUDIT_REPORT_PATH = path.join(REPO_DIR, 'tools', 'modality_audit_report.json')
const PARTICULAR_LAW_REPORT_PATH = path.join(REPO_DIR, 'tools', 'particular_law_report.json')
const LEAN_SMT_EXPORT_REPORT_PATH = path.join(REPO_DIR, 'tools', 'lean_smt_export_report.json')
const NOVELTY_STRESS_REPORT_PATH = path.join(REPO_DIR, 'tools', 'novelty_stress_report.json')
const NONPENAL_BLIND_REPORT_PATH = path.join(REPO_DIR, 'tools', 'nonpenal_blind_report.json')
const CONSECRATED_PROCESSUAL_REPORT_PATH = path.join(REPO_DIR, 'tools', 'consecrated_processual_report.json')
const FINAL_BOOKS_AUDIT_REPORT_PATH = path.join(REPO_DIR, 'tools', 'sacraments_teaching_temporal_report.json')
const CITATION_GRAPH_REPORT_PATH = path.join(REPO_DIR, 'tools', 'citation_graph_report.json')
const CORPUS_DATA_DIR = path.join(REPO_DIR, 'tools', 'corpus_data')
const LATIN_CORPUS_OUT_PATH = path.join(WEB_DIR, 'public', 'data', 'latin-corpus.json')

const MODULE_META = {
  Basic: {
    order: 0,
    bookKey: 'core',
    bookNumeral: 'Prol.',
    bookLabel: 'Shared Core',
    latinTitle: 'Fundamenta Communia',
    englishTitle: 'Shared Canonical Foundations',
    canonRange: 'Shared Types · cc. 11, 96–109, 124, 134',
    summary:
      'Shared physical person model, clerical states, authority hierarchy, divine vs. merely ecclesiastical law origin, ActOutcome (validity vs. liceity), Roman-method consanguinity, and affinity.',
    highlights: ['Person & BaptismStatus', 'AuthorityLevel lattice', 'Validity vs. Liceity', 'Roman Consanguinity'],
  },
  GeneralNorms: {
    order: 1,
    bookKey: 'book1',
    bookNumeral: 'I · A',
    bookLabel: 'Book I',
    latinTitle: 'De Normis Generalibus',
    englishTitle: 'General Norms',
    canonRange: 'cc. 1–99, 124–128, 145–203',
    summary:
      'Subjection to ecclesiastical laws, custom, singular administrative acts, rescripts, dispensations, age thresholds, verified relational & executable kinship pedigree, juridic acts, ecclesiastical offices, prescription, and computation of time.',
    highlights: ['c. 11 Subjection', 'cc. 85–90 Dispensations', 'cc. 108–109 Pedigree', 'cc. 124–126 Juridic Acts', 'c. 199 Prescription'],
  },
  GovernanceAndElections: {
    order: 2,
    bookKey: 'book1_gov',
    bookNumeral: 'I · B',
    bookLabel: 'Book I',
    latinTitle: 'De Potestate Regiminis et Electionibus',
    englishTitle: 'Governance, Delegation & Elections',
    canonRange: 'cc. 17–22, 100–123, 129–144, 164–183',
    summary:
      'Strict interpretation and lacuna legis (excluding penal laws, c. 19), domicile and 2016 De Concordia sui iuris ascription (cc. 100–112), collegial voting (c. 119), subdelegation (c. 137), Ecclesia supplet (c. 144), and canonical elections & 2/3 postulation (cc. 164–183).',
    highlights: ['c. 19 Lacuna Legis', 'c. 119 Collegial Voting', 'c. 137 Subdelegation', 'c. 144 Ecclesia Supplet', 'c. 181 Postulation'],
  },
  PeopleOfGod: {
    order: 3,
    bookKey: 'book2',
    bookNumeral: 'II · A',
    bookLabel: 'Book II',
    latinTitle: 'De Populo Dei',
    englishTitle: 'The People of God',
    canonRange: 'cc. 204–430, 515–658',
    summary:
      'Christ’s faithful, incardination and loss of the clerical state (indelible ordination & papal-only celibacy dispensation), Supreme Authority, Ecumenical Councils, vacant and impeded sees (sede vacante nihil innovetur), parishes, and consecrated life admission.',
    highlights: ['c. 290 Indelible Orders', 'c. 333 §3 Prima Sedes', 'c. 341 §1 Council Confirmation', 'c. 428 §1 Sede Vacante'],
  },
  CuriaAndConsecratedLife: {
    order: 4,
    bookKey: 'book2_curia',
    bookNumeral: 'II · B',
    bookLabel: 'Book II',
    latinTitle: 'De Curia Dioecesana et Vita Consecrata',
    englishTitle: 'Curia, Conferences & Consecrated Life',
    canonRange: 'cc. 285–289, 349–367, 431–514, 659–746',
    summary:
      'Clerical incompatibilities & permanent deacon rules, College of Cardinals & conclave age < 80, Episcopal Conferences (2/3 + recognitio, c. 455), Diocesan Curia & presbyteral council sede vacante cessation, and 2019–2023 consecrated life reforms (cc. 686, 694, 695, 700).',
    highlights: ['c. 359 Conclave < 80', 'c. 455 Conference 2/3', 'c. 694 Communis Vita', 'c. 700 30-Day Recourse'],
  },
  TeachingOffice: {
    order: 5,
    bookKey: 'book3',
    bookNumeral: 'III',
    bookLabel: 'Book III',
    latinTitle: 'De Ecclesiae Munere Docendi',
    englishTitle: 'The Teaching Function',
    canonRange: 'cc. 747–833',
    summary:
      'Four-tier magisterial assent ladder (including 1998 Ad Tuendam Fidem c. 750 §2), manifest infallibility presumption, doctrinal deviations, homily reservation, Catholic schools & universities, mandatum, book censorship / imprimatur, and profession of faith.',
    highlights: ['c. 749 §3 Manifest Infallibility', 'c. 750 §§1–2 Assent Ladder', 'c. 767 §1 Homily', 'cc. 803–833 Schools & Imprimatur'],
  },
  Sacraments: {
    order: 6,
    bookKey: 'book4_sacraments',
    bookNumeral: 'IV · I',
    bookLabel: 'Book IV (Sacraments)',
    latinTitle: 'De Sacramentis',
    englishTitle: 'The Seven Sacraments',
    canonRange: 'cc. 840–1055',
    summary:
      'Validity and liceity evaluators across all seven sacraments: Baptism as gateway, indelible character non-repeatability, Eucharist confecting, danger-of-death absolution (c. 976), Anointing, Holy Orders (c. 1013 pontifical mandate), and sacramental Matrimony.',
    highlights: ['c. 845 §1 Indelible Character', 'c. 900 Suspended Priest Mass', 'c. 976 Danger of Death', 'c. 1013 Episcopal Mandate'],
  },
  Marriage: {
    order: 7,
    bookKey: 'book4_marriage',
    bookNumeral: 'IV · VII',
    bookLabel: 'Book IV (Marriage)',
    latinTitle: 'De Matrimonio',
    englishTitle: 'Matrimonial Law',
    canonRange: 'cc. 1055–1140',
    summary:
      'Complete decidable matrimonial evaluator covering all 12 diriment impediments, 2009 Omnium in Mentem amendments, ordinary/urgent/danger-of-death dispensation faculties, all consent defects & conditions, canonical form, and sacramentality.',
    highlights: ['12 Diriment Impediments', 'cc. 1078–1080 Dispensations', 'cc. 1095–1103 Consent', 'cc. 1108–1129 Canonical Form'],
  },
  MarriageRemedies: {
    order: 8,
    bookKey: 'book4_remedies',
    bookNumeral: 'IV · Rem',
    bookLabel: 'Book IV (Remedies)',
    latinTitle: 'De Dissolutione et Convalidatione',
    englishTitle: 'Dissolution, Sanation & Remedies',
    canonRange: 'cc. 872–997, 1141–1165',
    summary:
      'Ratum et consummatum indissolubility (c. 1141), papal non-consummated dissolution (c. 1142), Pauline & Petrine Privileges, separation with bond remaining (cc. 1152–1153), simple convalidation & sanatio in radice (cc. 1156–1165), sponsors, Mass stipends, and indulgences.',
    highlights: ['c. 1141 Indissolubility', 'cc. 1142–1147 Privileges', 'cc. 1161–1165 Sanatio in Radice', 'c. 874 Sponsors & c. 951 Stipends'],
  },
  SacredTimesAndPlaces: {
    order: 9,
    bookKey: 'book4_worship',
    bookNumeral: 'IV · II–III',
    bookLabel: 'Book IV (Worship & Times)',
    latinTitle: 'De Locis et Temporibus Sacris',
    englishTitle: 'Worship, Sacred Places & Times',
    canonRange: 'cc. 1166–1253',
    summary:
      'Sacramentals and major exorcism authorization (c. 1172), ecclesiastical funerals (c. 1184), vows & 1983 ipso iure nullity of extorted oaths (cc. 1191, 1200 §2), churches, altars, sanctuaries, cemeteries, all 10 Holy Days of Obligation, and c. 1252 fasting & abstinence.',
    highlights: ['c. 1172 Exorcism', 'cc. 1191/1200 Vow & Oath', 'cc. 1238–1242 Altars & Burial', 'c. 1252 Fasting & Abstinence'],
  },
  TemporalGoods: {
    order: 10,
    bookKey: 'book5',
    bookNumeral: 'V',
    bookLabel: 'Book V',
    latinTitle: 'De Bonis Ecclesiae Temporalibus',
    englishTitle: 'Temporal Goods of the Church',
    canonRange: 'cc. 1254–1310',
    summary:
      'Public vs. private juridic person goods, diocesan taxation & acquisition/prescription (cc. 1259–1272), administration, alienation thresholds (minSum/maxSum, ex-voto, precious, divisible disclosure), civil-law override (c. 1290), c. 1298 kinship bar, and pious foundations.',
    highlights: ['c. 1257 Public vs. Private', 'c. 1270 100/30-Yr Prescription', 'c. 1292 §§1–3 Alienation', 'c. 1298 Kinship Bar'],
  },
  Penal: {
    order: 11,
    bookKey: 'book6',
    bookNumeral: 'VI · A',
    bookLabel: 'Book VI (Penal Core)',
    latinTitle: 'De Sanctionibus Poenalibus',
    englishTitle: 'Penal Sanctions (2021 Revision)',
    canonRange: 'cc. 1311–1399',
    summary:
      '2021 revised Book VI (Pascite Gregem Dei): imputability (dolus vs. culpa), c. 1323 exemptions, c. 1324 §3 latae sententiae shield, core particular delicts under 2021 numbering (incl. c. 1365 & c. 1398 §1), and censure remission with c. 976 danger-of-death override.',
    highlights: ['c. 1321 Dolus & Culpa', 'c. 1323 Exemptions', 'c. 1324 §3 Latae Shield', 'cc. 1354–1358 Remission'],
  },
  PenalProcedureAndDelicts: {
    order: 12,
    bookKey: 'book6_proc',
    bookNumeral: 'VI · B',
    bookLabel: 'Book VI (Prescription & Delicts)',
    latinTitle: 'De Praescriptione et Delictis',
    englishTitle: 'Criminal Prescription & Delicts',
    canonRange: 'cc. 1313–1335, 1362, 1366–1395',
    summary:
      'Lex mitior (c. 1313), aggravating factors (c. 1326), attempt (c. 1328), accomplice liability (c. 1329 §2), undeclared vs. declared censure effects (cc. 1331–1335), 2021 c. 1362 3/7/20-year criminal prescription, and remaining 2021 delicts (cc. 1366–1395).',
    highlights: ['c. 1313 Lex Mitior', 'c. 1331 Declared Excommunication', 'c. 1362 3/7/20-Yr Prescription', 'c. 1376 Illegal Alienation'],
  },
  Processes: {
    order: 13,
    bookKey: 'book7',
    bookNumeral: 'VII · A',
    bookLabel: 'Book VII (Tribunals & Mitis Iudex)',
    latinTitle: 'De Processibus',
    englishTitle: 'Processes & 2015 Mitis Iudex',
    canonRange: 'cc. 1400–1739',
    summary:
      'Competent forum and Prima Sedes a nemine iudicatur (c. 1404), collegiate benches and Defender of the Bond, moral certitude, irremediable vs. remediable nullity, status-of-persons never res iudicata (c. 1643), 2015 Mitis Iudex processus brevior, and hierarchical recourse.',
    highlights: ['c. 1404 Prima Sedes', 'c. 1433 Defender of Bond', 'c. 1643 Never Res Iudicata', 'cc. 1679–1687 Mitis Iudex'],
  },
  TrialsAndProcedures: {
    order: 14,
    bookKey: 'book7_trials',
    bookNumeral: 'VII · B',
    bookLabel: 'Book VII (Trials & Removal)',
    latinTitle: 'De Iudiciis et Amotione Parochorum',
    englishTitle: 'Trials, Proofs & Pastor Removal',
    canonRange: 'cc. 1446–1752',
    summary:
      'Judge recusal (cc. 1447–1448), witness incapacity incl. absolute priest confession bar even with penitent consent (c. 1550 §2 n. 2°), oral contentious process ban for marriage (c. 1691 §2), extrajudicial penal ban on perpetual penalties (c. 1342 §2), pastor removal/transfer, and c. 1752 Salus animarum.',
    highlights: ['c. 1550 §2 Confession Seal Bar', 'c. 1342 §2 Perpetual Penalty Ban', 'cc. 1742–1745 Pastor Removal', 'c. 1752 Salus Animarum'],
  },
  Catalog: {
    order: 15,
    bookKey: 'catalog',
    bookNumeral: '1–1752',
    bookLabel: 'Canon Coverage',
    latinTitle: 'Index Completus Canonum',
    englishTitle: 'Canon Coverage Registry',
    canonRange: 'cc. 1–1752',
    summary:
      'Constructively verified zero-gap, non-overlapping partition of every official Title and Chapter of the 1983 Code from Canon 1 through Canon 1752 across Books I–VII.',
    highlights: ['Contiguous Partition', 'all_1752_canons_covered', 'canon_lookup_unique', 'Books I–VII'],
  },
  CrossCodeHunter: {
    order: 16,
    bookKey: 'analysis',
    bookNumeral: 'An. · I',
    bookLabel: 'Statutory Analysis',
    latinTitle: 'Concordia inter Codices',
    englishTitle: 'CIC & CCEO Divergences',
    canonRange: 'CIC 1983 & CCEO 1990',
    summary:
      'Independent per-canon clause encodings and exhaustive finite-state verification of historical 2009 and 2016 amendments, current CIC–CCEO matrimonial divergences, and zero-regression harmonization amendments.',
    highlights: ['2016 De Concordia', '2009 Omnium in Mentem', 'CIC–CCEO Divergences', 'Harmonization Proofs'],
  },
  LacunaHunter: {
    order: 17,
    bookKey: 'analysis',
    bookNumeral: 'An. · II',
    bookLabel: 'Statutory Analysis',
    latinTitle: 'De Lacunis et Asymmetriis',
    englishTitle: 'Lacunae & Competence',
    canonRange: 'cc. 144, 427–428, 700, 1078–1083, 1687, 1737',
    summary:
      'Exhaustive finite-state analysis of 2023 Expedit ut iura recourse windows, Book I c. 144 §2 lay marriage delegation omission, sede vacante processus brevior competence, age thresholds, and cc. 1078–1080 dispensation scope.',
    highlights: ['2023 Expedit ut iura', 'c. 144 §2 & c. 1112', 'Sede Vacante & Brevior', 'cc. 1078–1080 Scope'],
  },
  AmendmentAuditor: {
    order: 18,
    bookKey: 'analysis',
    bookNumeral: 'An. · III',
    bookLabel: 'Statutory Analysis',
    latinTitle: 'Auditio Emendationum',
    englishTitle: 'Amendment & Temporal Audit',
    canonRange: 'cc. 290–292, 695, 1087, 1323–1329, 1362',
    summary:
      'Versioned cross-reference dependency verification for 2021–2022 Book VI amendments, renumbering impact analysis, c. 1362 §3 mid-trial prescription expiry state machine, dismissed-cleric celibacy, and accomplice liability.',
    highlights: ['2022 Recognitum Librum VI', 'Cross-Reference Graph', 'c. 1362 §3 Tolling', 'cc. 290, 1087 & 1329'],
  },
  AuthenticInterpretations: {
    order: 19,
    bookKey: 'interpretations',
    bookNumeral: 'Auth. Int.',
    bookLabel: 'Authentic Interpretations',
    latinTitle: 'Interpretationes Authenticae',
    englishTitle: 'Authentic Interpretations & Triage',
    canonRange: 'AAS 1984–2017 · cc. 16, 127, 230, 767, 917, 1103, 1382, 1687',
    summary:
      'Official post-1983 Authentic Interpretations (AAS 1984–1999) and 2015–2017 Mitis Iudex clarifications paired with a 15-topic formal gap-triage engine separating settled interpretations from open statutory lacunae.',
    highlights: ['c. 917 Iterum (1984)', 'c. 127 Superior Vote (1985)', 'c. 767 Homily (1987)', '15-Topic Gap Triage'],
  },
  TemporalStateMachine: {
    order: 20,
    bookKey: 'temporal',
    bookNumeral: 'Temporal',
    bookLabel: 'Temporal State Machine',
    latinTitle: 'Systema Transitionum Temporale',
    englishTitle: 'Temporal Lifecycles & Model Checker',
    canonRange: 'Multi-Step Traces · cc. 290, 845, 1141, 1313, 1362, 1643, 1687',
    summary:
      'Labeled transition system modeling multi-step canonical lifecycles with unbounded trace-induction invariants, a sound and complete bounded trace model checker, and verified multi-step lifecycle witnesses.',
    highlights: ['Unbounded Trace Induction', 'Bounded Model Checker', 'Sacramental Indelibility', 'Lex Mitior Monotonicity'],
  },
  SpecialLawsAndParticular: {
    order: 21,
    bookKey: 'special_law',
    bookNumeral: 'Spec. Law',
    bookLabel: 'Special & Particular Law',
    latinTitle: 'Leges Speciales et Ius Particulare',
    englishTitle: 'SST, Praedicate Evangelium & USCCB',
    canonRange: '2021 SST · 2022 PE · cc. 1246, 1251, 1292 (USCCB)',
    summary:
      '2021 Sacramentorum Sanctitatis Tutela (Arts. 1–8, 16–20, 26), 2022 Praedicate Evangelium curial routing and lay governance reform, and Universal vs. USCCB Particular Law for Holy Days (incl. Jan 23, 2025 DDW Prot. n. 51/25), Friday Penance, and c. 1292 alienation tiers.',
    highlights: ['2021 SST Art. 8 & 19', '2022 Praedicate Evangelium', 'USCCB Holy Days & DDW 51/25', 'USCCB Alienation Tiers'],
  },
  EasternCodeDivergences: {
    order: 22,
    bookKey: 'eastern_comp',
    bookNumeral: 'CCEO Comp.',
    bookLabel: 'Comparative Eastern Law',
    latinTitle: 'Differentiae Inter CIC et CCEO',
    englishTitle: 'CIC & CCEO Structural Divergences',
    canonRange: 'CIC 1983/2021 & CCEO 1990 (Penal, Chrismation, Orders, Synod)',
    summary:
      'Independent per-code encoders and exhaustive 61-state comparative sweep contrasting CIC 1983/2021 against CCEO 1990 across latae sententiae penalties, Chrismation minister, married priesthood, and Patriarchal Synod governance.',
    highlights: ['CCEO c. 1408 Zero Latae', 'CCEO c. 694 Chrismation', 'CCEO c. 373 Married Clergy', 'Patriarchal Synod'],
  },
  DefeasibleLogic: {
    order: 23,
    bookKey: 'formal_theory',
    bookNumeral: 'Defeas.',
    bookLabel: 'Formal Theory & Verification',
    latinTitle: 'Logica Defeasibilis Canonica',
    englishTitle: 'Defeasible & Default-Logic Meta-Interpreter',
    canonRange: 'cc. 16 §2, 18, 20, 24 §1, 85–86, 1290',
    summary:
      'General Catala-style defeasible meta-interpreter implementing divine-law supremacy, autonomous-code separation, authentic interpretation precedence, same-code lex specialis/lex posterior, and List.Perm order invariance.',
    highlights: ['Divine Indefeasibility', 'List.Perm Invariance', 'Determinate / Conflict / Lacuna', '4 Canonical Rule Bases'],
  },
  OpenTexture: {
    order: 24,
    bookKey: 'formal_theory',
    bookNumeral: 'Open Tex.',
    bookLabel: 'Formal Theory & Verification',
    latinTitle: 'Textura Aperta et Aequitas',
    englishTitle: 'Open-Texture K3 Bilattice & Pivots',
    canonRange: 'cc. 90, 1060, 1084–1103, 1291–1293, 1321–1324, 1608',
    summary:
      'Strong Kleene 3-valued bilattice modeling open-textured prudential judgments with classical-completion soundness, minimal decision-pivot sensitivity analysis, and statutory doubt tie-breakers.',
    highlights: ['Strong Kleene K3 Bilattice', 'Classical Soundness', 'Minimal Decision Pivots', 'Favor Iuris vs. Certitude'],
  },
  SMTCertificates: {
    order: 25,
    bookKey: 'formal_theory',
    bookNumeral: 'SMT Cert.',
    bookLabel: 'Formal Theory & Verification',
    latinTitle: 'Testimonia SMT et Lean 4',
    englishTitle: 'Z3 SMT Synthesis & Lean Certificates',
    canonRange: '6 Multi-Canon SMT Queries · CIC & CCEO',
    summary:
      'Kernel-checked Lean 4 proof certificates independently replaying concrete counterexample witnesses, minimality bounds, and patched soundness proofs synthesized by Z3 5.3.0.',
    highlights: ['120B+ State Marriage Sweep', 'Z3 Optimize 4-Yr Minimum', 'UNSAT Patch Proofs', 'Kernel Replay Certificates'],
  },
  LatinAnchors: {
    order: 26,
    bookKey: 'formal_theory',
    bookNumeral: 'Latin Anc.',
    bookLabel: 'Formal Theory & Verification',
    latinTitle: 'Editio Typica et Historia Legum',
    englishTitle: 'Verbatim Latin Anchors & Timeline CI',
    canonRange: '1983–2025 · 12 Enactments · 54 Canons',
    summary:
      'Verbatim official Latin Editio Typica statutory anchor table across all seven Books and CCEO 1990 paired with a chronologically verified 1983–2025 legislative amendment timeline.',
    highlights: ['12 Enactments (1983–2025)', '54 Verbatim Latin Canons', 'Referential Integrity', 'Amendment-Window CI'],
  },
  FullCorpusAudit: {
    order: 27,
    bookKey: 'empirical_audits',
    bookNumeral: 'Corp. Aud.',
    bookLabel: 'Empirical Audits',
    latinTitle: 'Recensio Totius Corporis',
    englishTitle: 'Full-Corpus Citation Audit',
    canonRange: '3,298 Official Canons · CIC 1983 & CCEO 1990',
    summary:
      'Blind full-corpus citation graph and edition-currency audit across all 3,298 official Vatican Latin canons (1,752 CIC + 1,546 CCEO), certifying 8 confirmed unpatched 2015 matrimonial-process statutory drifts (including CCEO c. 1380 → c. 1359 nn. 2–3), 0 unpatched external penal drifts, 39 deduplicated vatican.va web lags (38 post-2015/2022 + 1998 CCEO c. 598 §2), and Top-15 load-bearing hubs.',
    highlights: ['3,298-Canon Graph', '8 Confirmed 2015 Drifts', 'CCEO c. 1380 Broken Item', '39 vatican.va Web Lags'],
  },
  VocarePeccatoresAudit: {
    order: 28,
    bookKey: 'empirical_audits',
    bookNumeral: 'Vocare',
    bookLabel: 'Empirical Audits',
    latinTitle: 'Vocare Peccatores et Pascite',
    englishTitle: 'Vocare Peccatores Penal Audit',
    canonRange: '2023 CCEO (23 Canons) vs. 2021 CIC Book VI',
    summary:
      'Differential Z3 5.3.0 and Lean 4 audit of Pope Francis’s 2023 motu proprio Vocare peccatores (23 amended CCEO canons) against 2021 CIC Book VI (Pascite gregem Dei), certifying 24 findings (14 technical harmonization gaps, 2 shared post-2023 defects, and 8 intentional Eastern traditions).',
    highlights: ['23 Amended CCEO Canons', '14 Harmonization Gaps', '2 Shared Post-2023 Defects', '8 Eastern Traditions'],
  },
  MultiBookBlindHunter: {
    order: 29,
    bookKey: 'empirical_audits',
    bookNumeral: 'Multi-Bk.',
    bookLabel: 'Empirical Audits',
    latinTitle: 'Investigationes Multilibri',
    englishTitle: 'Multi-Book Alienation & Sanatio',
    canonRange: 'Books II, IV, V, VI, VII & CCEO (54 Vars)',
    summary:
      'Kernel-checked Lean 4 certificates over 54 atomic Z3 symbolic variables spanning Religious Temporal Goods × Book V × 2021 c. 1376 × Book VII recourse (including exact three-way USCCB/CICLSAL USD split bands) and dual-code CIC × CCEO sanatio in radice.',
    highlights: ['c. 1292 §3 / c. 1298 Duality', 'USCCB vs. CICLSAL Split Bands', 'Ceased Divine Papal Reserve', 'Patriarch vs. Bishop Iff'],
  },
  AuthenticInterpretationsComplete: {
    order: 30,
    bookKey: 'interpretations_complete',
    bookNumeral: 'Auth. All',
    bookLabel: 'Authentic Interpretations',
    latinTitle: 'Corpus Integrum Interpretationum',
    englishTitle: 'Complete Authentic Interpretations',
    canonRange: '1984–2025 · 30 AAS Dubia & 13 Clarifications',
    summary:
      'Exhaustive primary-source registry of all 30 officially promulgated per modum legis AAS Authentic Interpretation dubia (28 decrees, 1984–2016) plus 13 official Praedicate Evangelium art. 177 Normative Clarifications & Papal Allocution (1997–2025, through AAS 117 [2025] 409–411), with 16 executable evaluators and library cross-check partition.',
    highlights: ['All 30 AAS Dubia (1984–2016)', '13 Art. 177 Clarifications', 'All 7 CIC Books', '16 Executable Evaluators'],
  },
  EasternCatalog: {
    order: 31,
    bookKey: 'eastern_catalog',
    bookNumeral: 'CCEO Cat.',
    bookLabel: 'Eastern Code Coverage',
    latinTitle: 'Index Completus CCEO',
    englishTitle: 'CCEO 1,546-Canon Registry',
    canonRange: 'CCEO cc. 1–1546 · 31 Titles · 114 Sections',
    summary:
      'Constructively verified zero-gap, non-overlapping partition of the entire 1990 Code of Canons of the Eastern Churches across Preliminary Canons and Titles I–XXX (114 sections, 1,546 canons), bridged with Catalog.lean for a complete 3,298-canon dual-code universal registry.',
    highlights: ['31 Official CCEO Titles', 'all_1546_cceo_canons_covered', '3,298 Dual-Code Total', '4-Way Honest Coverage'],
  },
  EasternCodeCore: {
    order: 32,
    bookKey: 'eastern_core',
    bookNumeral: 'CCEO Core',
    bookLabel: 'Eastern Code Core',
    latinTitle: 'Institutiones CCEO Praecipuae',
    englishTitle: 'CCEO Sacraments, Tribunals & Goods',
    canonRange: 'CCEO cc. 675–895, 996–1065, 1036, 1357–1377',
    summary:
      'Deep comparative formalization and Z3 5.3.0 replay across unified initiation & infant Holy Communion (c. 710), Eastern marriage form & Patriarchal dispensations (c. 795 §2), Patriarchal Ordinary Tribunal 3rd-instance autonomy (c. 1063 §3) & 2015 Mitis et Misericors Iesus, and Patriarchal 2× maxSum alienation tiers (c. 1036 §§2–4).',
    highlights: ['c. 710 Infant Eucharist', 'c. 795 §2 Patriarchal Scope', 'c. 1063 Patriarchal Tribunal', 'c. 1036 2× MaxSum Band'],
  },
  BlindDiscoveryV2: {
    order: 33,
    bookKey: 'empirical_audits',
    bookNumeral: 'Blind V2',
    bookLabel: 'Empirical Audits',
    latinTitle: 'Ritus Sui Iuris et Sede Vacante',
    englishTitle: 'Inter-Ritual & Interregnum Z3',
    canonRange: 'CIC cc. 111–112, 332–340 · CCEO cc. 29–38 · UDG',
    summary:
      'Kernel-checked Z3 5.3.0 certificates over 46 symbolic variables covering sui iuris ascription, rite transfer & bi-ritual marriage form (invisible Eastern Catholic trap, widowhood return asymmetry, unwed-mother divergence) and Sede Apostolica Vacante / Conclave constitutional boundaries (UDG Art. 33 age-80, Major Penitentiary continuity, 2007 2/3 supermajority, non-bishop elect).',
    highlights: ['Invisible Eastern Catholic Trap', 'UDG Art. 33 Age-80 Boundary', 'Major Penitentiary Continuity', '2007 Permanent 2/3 Rule'],
  },
  RefinedDefeasibleCorpus: {
    order: 34,
    bookKey: 'refined_defeasible',
    bookNumeral: 'Ref. Def.',
    bookLabel: 'Refined Defeasible Rules',
    latinTitle: 'Corpus Defeasibile Emendatum',
    englishTitle: '18 AI Defeasible Refinements',
    canonRange: '20 Rule Bases · 18/18 AI Refinements · List.Perm',
    summary:
      'Operationalizes all 18 library-refining official Authentic Interpretations & Normative Clarifications (plus 1990 c. 119 blank ballots & 2025 c. 535 Baptismal Register non-erasure) directly inside DefeasibleLogic.resolveDefeasible with List.Perm order-invariance proofs.',
    highlights: ['18/18 AI Refinements Closed', '20 Defeasible Rule Bases', 'List.Perm Order Invariance', '2025 c. 535 Register Rule'],
  },
  DignitasAndRota: {
    order: 35,
    bookKey: 'tribunal_jurisprudence',
    bookNumeral: 'Dignitas',
    bookLabel: 'Tribunal Jurisprudence',
    latinTitle: 'Dignitas Connubii et Rota',
    englishTitle: 'Dignitas Connubii & Rota',
    canonRange: 'DC 2005 × 2015 MIDI · Pius XII & JPII Rota · K3 Bridge',
    summary:
      '2005 Dignitas Connubii reconciled with 2015 Mitis Iudex (Arts. 10, 56, 203–213, 247, 264–268), Pius XII moral certitude & St. John Paul II c. 1095 incapacity vs. mere difficulty Rota allocutions, simulation & error redundans, bridged formally into OpenTexture K3 refinement.',
    highlights: ['DC 2005 × 2015 MIDI Status', 'Pius XII Moral Certitude', 'JPII c. 1095 vs. Difficulty', 'K3 Evidentiary Bridge'],
  },
  AmendmentDossier: {
    order: 36,
    bookKey: 'legislative_dossier',
    bookNumeral: 'Dossier',
    bookLabel: 'Legislative Dossier',
    latinTitle: 'Proposita Emendationum',
    englishTitle: 'Canonist Amendment Dossier',
    canonRange: '17 Legislative Drafts · 38 Web Sync · 12 Eastern Preserved',
    summary:
      'Peer-review-ready JCD Canonist Amendment Proposal Dossier certifying 17 verbatim Latin Textus Vigens → Textus Emendatus drafts (8 mechanical 2015 pointer restorations, 5 Vocare Peccatores harmonizations, 4 dual-code structural proposals), 38 non-legislative vatican.va web sync entries, and 12 preserved Eastern traditions with zero overlap.',
    highlights: ['17 Verbatim Latin Drafts', 'Zero Overlap w/ Eastern Law', '81/81 Theorem Links Verified', '38 Web-Sync Checklist'],
  },
  CorpusModalityAudit: {
    order: 37,
    bookKey: 'empirical_audits',
    bookNumeral: 'Modality',
    bookLabel: 'Empirical Audits',
    latinTitle: 'Auditio Modalitatis et Numerorum',
    englishTitle: '3,298-Canon Modality & Numeric Audit',
    canonRange: 'CIC c. 10 & CCEO c. 1495 · 14 Asymmetries · 6 Convergences',
    summary:
      'Blind full-corpus scan across all 3,298 official Vatican Latin canons (1,752 CIC + 1,546 CCEO) certifying 382 strict explicit-invalidity canons (183 CIC [10.45%] vs. 199 CCEO [12.87%]; Book III 0/87), 638 numeric/deadline threshold canons, 14 Z3-synthesized CIC-CCEO statutory asymmetries, and 6 converged cross-code invariants.',
    highlights: ['382 Explicit-Invalidity Canons', 'CIC Book III 0/87 Pure Liceity', '14 Z3 CIC-CCEO Asymmetries', '6 Converged Equivalences'],
  },
  ParticularLawMatrix: {
    order: 38,
    bookKey: 'special_laws',
    bookNumeral: 'Part. Law',
    bookLabel: 'Particular Law Matrix',
    latinTitle: 'Matrix Iuris Particularis',
    englishTitle: '5-Conference Particular Law Matrix',
    canonRange: 'Universal · USCCB · CCCB · CBCEW · DBK · 2012 Kirchenaustritt',
    summary:
      'Five-jurisdiction comparative formalization (Universal CIC, USCCB, CCCB Canada, CBCEW England & Wales, DBK Germany) with 10 Z3 SAT cross-border witnesses and 5 Z3 UNSAT universal-floor invariants spanning Holy Days, Friday penance, c. 1083 marriage age liceity vs. validity, and the 2012 DBK Kirchenaustritt General Decree.',
    highlights: ['5 Canonical Jurisdictions', '2012 DBK Kirchenaustritt Decree', 'CCCB 2-Day & CBCEW 2017 Norms', '5 Universal-Floor Invariants'],
  },
  SMTExport: {
    order: 39,
    bookKey: 'formal_theory',
    bookNumeral: 'SMT Exp.',
    bookLabel: 'Direct SMT Compiler',
    latinTitle: 'Compilatio Directa SMT-LIB2',
    englishTitle: 'Lean 4 → SMT-LIB2 Compiler',
    canonRange: 'Single-Source QF_LIA AST · 12 Native Z3 Checks · canon-smt',
    summary:
      'Deeply embedded QF_LIA legal expression AST inside Lean 4 that both evaluates in the kernel and compiles directly to SMT-LIB2 2.6 piped into Z3 5.3.0 via lake exe canon-smt, closing the Python/Lean dual-encoding gap across 6 SAT/UNSAT canonical query pairs.',
    highlights: ['Single-Source QF_LIA AST', '12/12 Native Z3 Checks', 'Universal ∀ env UNSAT Proofs', 'lake exe canon-smt'],
  },
  DeonticCTD: {
    order: 40,
    bookKey: 'formal_theory',
    bookNumeral: 'Deontic',
    bookLabel: 'Dyadic Deontic Logic',
    latinTitle: 'Logica Deontica Dyadica',
    englishTitle: 'Dyadic Deontic & CTD Chains',
    canonRange: 'Chisholm Paradox · Carmo–Jones / Hansson · 5 Canonical CTDs',
    summary:
      'Preference-based Dyadic Deontic Logic (PreferenceModel, computable dyadicOBool/dyadicPBool, Rational & Cautious Monotony) proving monadic SDL Chisholm explosion vs. dyadic consistency and certifying 5 canonical Contrary-to-Duty chains (cc. 976/1357, 1291–1296, 1211, 1073/1156–1165, 665/694).',
    highlights: ['Monadic SDL Explosion Proof', 'Chisholm-Free Dyadic Model', '5 Canonical CTD Chains', 'Rational & Cautious Monotony'],
  },
  CLI: {
    order: 41,
    bookKey: 'formal_theory',
    bookNumeral: 'CLI',
    bookLabel: 'Native Terminal CLI',
    latinTitle: 'Interfacies Terminalis',
    englishTitle: 'Native Lean 4 CLI (canon-cli)',
    canonRange: '11 Subcommands · 3,298 Canons · Kernel Audit, Calendar, VELM & Dossier',
    summary:
      'Pure, total argument parser and terminal report dispatcher powering lake exe canon-cli across 11 commands (help, lookup over all 3,298 CIC/CCEO canons, dossier [30 proposals / 39 lags], conclave, 5-jurisdiction particular law, Rota K3 open-texture, Gregorian liturgical calendar, 2023 Vos Estis Lux Mundi, 36-case jurisprudence benchmark, live 6-check compiled-kernel audit, and corpus stats).',
    highlights: ['lake exe canon-cli', '11 Pure Verified Subcommands', 'Live 6/6 Kernel Audit', 'Zero External Dependencies'],
  },
  VosEstisLuxMundi: {
    order: 42,
    bookKey: 'special_laws',
    bookNumeral: 'Vos Estis',
    bookLabel: '2023 Vos Estis Lux Mundi',
    latinTitle: 'Vos Estis Lux Mundi (2023)',
    englishTitle: '2023 Vos Estis Lux Mundi',
    canonRange: '2023 VELM Arts. 1–20 × 2021 SST × CIC c. 1398 × CCEO c. 1453',
    summary:
      'March 25, 2023 permanent Motu Proprio Vos Estis Lux Mundi (20 articles, Art. 10 insertion shifting Arts. 11–20): adultus vulnerabilis scope, Art. 6 f) lay moderators, absolute Art. 3/4 internal-forum and sacramental seal immunity, Metropolitan recusal routing, and 4-instrument coverage collisions.',
    highlights: ['2023 20-Article Structure', 'Absolute Seal Immunity (Art. 4)', 'Art. 6 f) Lay Moderator Gap', '4-Instrument Vulnerability Matrix'],
  },
  LiturgicalCalendar: {
    order: 43,
    bookKey: 'special_laws',
    bookNumeral: 'Calendar',
    bookLabel: 'Gregorian Liturgical Calendar',
    latinTitle: 'Calendarium Liturgicum Gregorianum',
    englishTitle: 'Gregorian Liturgical Calendar',
    canonRange: 'Computus · UNLY I.1–III.13 · DDW Prot. n. 51/25 · 5 Conferences',
    summary:
      'Pure Lean 4 Gregorian date arithmetic, Meeus/Jones/Butcher Easter computus (verified 2000–2100), UNLY 1969 Table of Liturgical Days (13 ranks), automatic solemnity transfer engine (Dec 8, Mar 19, Mar 25, June Lord solemnities), and calendar-exact 5-Conference Mass and penance evaluator.',
    highlights: ['Meeus/Jones/Butcher Computus', 'UNLY 13-Rank Transfer Engine', 'Jan 23, 2025 DDW Prot. n. 51/25', '5-Conference Date Evaluator'],
  },
  SMTExportV2: {
    order: 44,
    bookKey: 'formal_theory',
    bookNumeral: 'SMT v2',
    bookLabel: 'SMT-LIB2 v2.4 (Datatypes)',
    latinTitle: 'Compilatio SMT-LIB2 cum Typis',
    englishTitle: 'SMT-LIB2 v2.4 (Datatypes & Parser)',
    canonRange: 'declare-datatype AST · 44 Native Checks · Live Z3 Model Verification',
    summary:
      'Extends CanonLaw.SMTExport with SMT-LIB2 2.6 finite algebraic datatypes (declare-datatype), 16 dual-code/multi-book SAT/UNSAT pairs (Q7–Q22 -> 44 total native checks), and a pure total Lean 4 S-expression parser verifying all 22 live Z3 5.3.0 (get-model) outputs in evalFormula.',
    highlights: ['declare-datatype SMT-LIB2 2.6', '44/44 Native Z3 Checks', '22/22 Live Model Verification', 'Pure Lean S-Expr Parser'],
  },
  NoveltyStressTests: {
    order: 45,
    bookKey: 'empirical_audit',
    bookNumeral: 'Stress',
    bookLabel: 'Blind Novelty Stress Tests',
    latinTitle: 'Probationes Criticae Corporis',
    englishTitle: 'Blind Novelty Stress Tests',
    canonRange: 'CSAM Inversion · 68-Delict Modality · 3,298 SCCs · 36,524-Day Sweep',
    summary:
      'Four blind empirical and Z3 stress tests kernel-certified in Lean 4: 4-instrument CSAM inclusion inversion (SST ⊂ CCEO ⊂ CIC = VELM), sole surviving facultative CCEO c. 1440 vs. mandatory CIC c. 1381 (and reversed c. 1382/1442), 3,298-canon zero-orphan / 5-SCC audit, and 2025–2124 36,524-day century sweep.',
    highlights: ['CSAM Inclusion Inversion', 'Sole Facultative CCEO c. 1440', '0 Orphans & 5 Corpus SCCs', '36,524-Day Century Sweep'],
  },
  AmendmentDossierV2: {
    order: 46,
    bookKey: 'empirical_audit',
    bookNumeral: 'Dossier v2',
    bookLabel: 'Amendment Dossier v2',
    latinTitle: 'Emendationes Legislativae II',
    englishTitle: 'Amendment Dossier Tier 4',
    canonRange: 'Proposals #18–#21 · SST Art. 6 · CCEO c. 1440 · CIC c. 1382 · c. 1362/1152',
    summary:
      'Formalizes and proves zero-regression repair theorems for Proposals #18–#21 (extending the JCD dossier from 17 to 21 drafts): closing the CSAM inclusion inversion, harmonizing CCEO c. 1440 & CIC c. 1382 §1, and closing the 2023 VELM Art. 6 f) lay-moderator pre-majority prescription trap.',
    highlights: ['Proposals #18–#21 (21 Total)', 'Before-vs-After Repair Proofs', 'Zero Eastern Tradition Overlap', 'Universal Safety Floors'],
  },
  NonPenalBlindAudit: {
    order: 47,
    bookKey: 'empirical_audit',
    bookNumeral: 'Non-Penal',
    bookLabel: 'Non-Penal Governance & Dispensation',
    latinTitle: 'Auditus Consensuum et Dispensationum',
    englishTitle: 'Non-Penal Governance & Dispensation',
    canonRange: '3,298-Canon c. 127/934 Census · 8 Gov Flips · 17 Z3 Dispensation Checks',
    summary:
      'Full 3,298-canon governance consensus/consilium census (CCEO 2.933× consensus density, 4.75× temporal-goods density), 5 verbatim c. 127/c. 934 procedural contrasts, 8 matched governance comparisons (incl. GOV-01 two-way taxation flip), and 17/17 Z3 dispensation/irregularity deadlock checks.',
    highlights: ['3,298-Canon Governance Census', 'GOV-01 Two-Way Taxation Flip', 'DISP-05 Monastery Vow Deadlock', '17/17 Z3 Non-Penal Checks'],
  },
  RotaSignaturaBenchmark: {
    order: 48,
    bookKey: 'formal_theory',
    bookNumeral: 'Rota Bench',
    bookLabel: 'Rota & Signatura Benchmark',
    latinTitle: 'Iurisprudentia Rotale et Signaturae',
    englishTitle: 'Rota & Signatura Benchmark',
    canonRange: '12 Published Roman Rota + 6 Apostolic Signatura Decisions · 18/18 Match',
    summary:
      'Empirical validation benchmark executing compiled Lean 4 statutory, administrative, and Kleene K3 open-texture engines against 18 primary-source-verified Roman Rota and Apostolic Signatura decisions (11 TP + 7 TN, 100% concordance, 0-pivot determinate vs. singleton-pivot open-texture calibration).',
    highlights: ['18/18 Published Decisions', '12 Roman Rota + 6 Signatura', '11 TP / 7 TN · 0 FP / 0 FN', 'Determinate vs. K3 Calibration'],
  },
  AmendmentDossierV3: {
    order: 49,
    bookKey: 'empirical_audit',
    bookNumeral: 'Dossier v3',
    bookLabel: 'Amendment Dossier v3',
    latinTitle: 'Emendationes Legislativae III',
    englishTitle: 'Amendment Dossier Tier 5',
    canonRange: 'Proposals #22–#25 · CCEO cc. 795/797, 763/767 · CIC cc. 1048, 1263/1012',
    summary:
      'Formalizes and proves zero-regression repair theorems for Tier 5 Non-Penal Proposals #22–#25 (extending the unified JCD dossier from 21 to 25 drafts): closing DISP-05, harmonizing CIC c. 1048, aligning CCEO cc. 763/767 diaspora parity while preserving Patriarchal c. 767 §2, and resolving GOV-01 taxation flip.',
    highlights: ['Proposals #22–#25 (25 Total)', 'DISP-05 & GOV-01 Repair Proofs', 'Zero Eastern Tradition Overlap', 'All 4 Non-Penal Safety Floors'],
  },
  ConsecratedAndProcessualAudit: {
    order: 50,
    bookKey: 'empirical_audit',
    bookNumeral: 'Consec./Proc.',
    bookLabel: 'Consecrated Life & Processual Audit',
    latinTitle: 'Auditus Vitae Consecratae et Terminorum',
    englishTitle: 'Consecrated Life & Processual Deadlines',
    canonRange: '47 Consecrated Canons + 710 Book VII/CCEO Timed Canons · 28 Z3 Vars',
    summary:
      'Kernel-certified third-wave blind audit covering 47 Consecrated Life canons (2019 Communis Vita, 2022 Competentias 8 web lags, 2023 Expedit temporary-vow 16–30d split) and 710 Book VII/CCEO procedural canons (70 timed canons, 14 vs. 11 tempus utile Δ=3, CIC c. 1634 §2 withheld-copy tolling omitted in CCEO c. 1315, CCEO c. 1151 5-yr quinquennium, 14/14 verified parity ledger).',
    highlights: ['2023 Expedit Temp-Vow Split', '710-Canon Deadline Census', 'CCEO c. 1315 Tolling Omission', '14/14 Procedural Parity Ledger'],
  },
  JurisprudenceBenchmarkV2: {
    order: 51,
    bookKey: 'formal_theory',
    bookNumeral: 'Bench v2',
    bookLabel: '36-Case Jurisprudence & What-If',
    latinTitle: 'Iurisprudentia Comparata XXXVI',
    englishTitle: '36-Case Jurisprudence Benchmark & What-If',
    canonRange: '36 Published Decisions (18 Baseline + 6 Multi-Ground + 6 Penal/DDF + 6 CCEO)',
    summary:
      'Scales the verified published jurisprudence benchmark from 18 to 36 real decisions (36/36 = 100%, 20 TP + 16 TN, 0 FP/FN) across Multi-Ground cumulative Roman Rota trials (MG-01..06), Penal/CDF-DDF/Signatura rulings (PD-01..06), and Eastern CCEO rulings (EC-01..06), plus a pure Lean 4 What-If Evidence Toggle engine with monotone K3 pivot-flip theorems.',
    highlights: ['36/36 (100%) Concordance', 'Multi-Ground Split Disjunction', 'Pure Lean 4 What-If Toggle', 'Penal/DDF & Eastern CCEO'],
  },
  AmendmentDossierV4: {
    order: 52,
    bookKey: 'empirical_audit',
    bookNumeral: 'Dossier v4',
    bookLabel: 'Amendment Dossier v4',
    latinTitle: 'Emendationes Legislativae IV',
    englishTitle: 'Amendment Dossier Tier 6',
    canonRange: 'Proposals #26–#28 · CCEO cc. 552 §3, 1315 §3, 497/551',
    summary:
      'Formalizes and proves zero-regression repair theorems for Tier 6 Consecrated Life & Processual Proposals #26–#28 (extending the unified JCD dossier from 25 to 28 drafts): closing the 2023 Expedit temporary-vow 16–30d recourse split, adding withheld-copy appeal-prosecution tolling to CCEO c. 1315, and harmonizing the 2019 Communis Vita 12-month absence split while excluding secular institutes and preserving 12 Eastern traditions.',
    highlights: ['Proposals #26–#28 (28 Total)', 'Zero-Regression Repair Proofs', 'Zero Eastern Tradition Overlap', 'All 6 Safety Floors Preserved'],
  },
  FinalBooksBlindAudit: {
    order: 53,
    bookKey: 'empirical_audit',
    bookNumeral: 'Final Books',
    bookLabel: 'Sacraments, Teaching & Temporal Audit',
    latinTitle: 'Auditus Sacramentorum, Magisterii et Bonorum',
    englishTitle: 'Sacraments, Teaching Office & Temporal Goods Audit',
    canonRange: '594 Canons (324 Sacr. · 159 Teach. · 111 Temp.) · 15 Z3 Checks · 100% Book Coverage',
    summary:
      'Completes 100% book-level blind corpus auditing across all 7 CIC Books and 31 CCEO Titles (594 canons): certifying 0/159 strict invalidity across both Teaching Office divisions, the orthogonal two-way mandatum flip (CIC c. 812 vs. CCEO c. 644), the 20-yr diocesan vs. eparchial prescription band (30..49), the post-2022 Competentias Art. 9 religious-superior split, the 12-yr married permanent deacon band (23..34), and the newly detected 1998 Ad Tuendam Fidem web lag on CCEO c. 598 §2.',
    highlights: ['594-Canon Final-Books Census', '0/159 Teaching Office Invalidity', '20-Yr Prescription & Mandatum Flip', '1998 CCEO c. 598 §2 Web Lag'],
  },
  DossierCertificateBridge: {
    order: 54,
    bookKey: 'legislative_dossier',
    bookNumeral: 'Cert Bridge',
    bookLabel: 'Proof-Carrying Certificate Bridge',
    latinTitle: 'Pons Testimoniorum Propositorum',
    englishTitle: '30-Proposal Proof-Carrying Certificate Bridge',
    canonRange: '30/30 Proposals (#1–#30) × 44/44 canon-smt Checks × 3,298-Canon Graph',
    summary:
      'Constructively unifies all 30 legislative amendment proposals across AmendmentDossier V1–V5 (AP-1.1 through AP-7.2) with their verified Lean 4 kernel repair theorems, executable boolean repair witnesses, registered native canon-smt SAT/UNSAT query pairs (Q1–Q22), and the 3,298-canon CitationGraphAudit integrity check, certifying 30/30 coverage and zero overlap with all 12 preserved Eastern traditions.',
    highlights: ['30/30 Certificate Ledger', 'Mapped to 44/44 canon-smt', 'Zero Eastern Overlap (V1–V5)', 'Universal Soundness Certificate'],
  },
  AmendmentDossierV5: {
    order: 55,
    bookKey: 'empirical_audit',
    bookNumeral: 'Dossier v5',
    bookLabel: 'Amendment Dossier v5',
    latinTitle: 'Emendationes Legislativae V',
    englishTitle: 'Amendment Dossier Tier 7',
    canonRange: 'Proposals #29–#30 (30 Total) · 2022 CIC c. 1308 & CCEO c. 721 · 39 Web Lags',
    summary:
      'Formalizes and proves zero-regression repair theorems for final Tier 7 Sacraments & Temporal Goods Proposals #29–#30 (extending the consolidated JCD dossier to 30 drafts and 39 deduplicated vatican.va web lags): harmonizing the post-2022 Competentias Art. 9 Mass-reduction superior split (CIC c. 1308 §§1, 4 ↔ CCEO c. 1052 §§1, 5) and inserting explicit valide in CCEO c. 721 §1 (matching CIC c. 962 §1 & CCEO c. 1495) while preserving SAC-04 Eastern traditions and all universal safety floors.',
    highlights: ['Proposals #29–#30 (30 Total)', '39 Deduplicated Web Lags', 'Zero Eastern Tradition Overlap', 'SAC-04 & Safety Floors Preserved'],
  },
  CitationGraphAudit: {
    order: 56,
    bookKey: 'empirical_audit',
    bookNumeral: 'Cite Graph',
    bookLabel: '3,298-Canon Citation Graph',
    latinTitle: 'Graphus Citationum Totius Corporis',
    englishTitle: '3,298-Canon Directed Citation Graph Audit',
    canonRange: '3,298 Nodes · 881 Point / 1,514 All Edges · Top Hubs · 5 SCCs · 8 Drifts · 39 Lags',
    summary:
      'Constructive kernel verification of the complete directed cross-reference graph across all 3,298 canons (1,752 CIC + 1,546 CCEO), proving exact point/all edge totals, universal directed handshaking (∑out = ∑in = |E|), zero self-loops and zero dangling canon IDs, Top-10 CIC & CCEO citation hubs (CIC c. 1336 [19 in], CCEO cc. 149/1283 [5 in]), 8 post-2015 drifts, 5 size-2 Tarjan SCCs, 39 deduplicated web lags, and exact modality overlay parity.',
    highlights: ['3,298 Nodes · 0 Self-Loops', '881 Point / 1,514 All Edges', 'Universal Handshaking Proof', 'Top Hubs, 5 SCCs & 39 Lags'],
  },
  Examples: {
    order: 57,
    bookKey: 'examples',
    bookNumeral: 'Ex.',
    bookLabel: 'Case Studies',
    latinTitle: 'Quaestiones Disputatae',
    englishTitle: 'Cross-Book Case Studies',
    canonRange: 'Books I–VII, CCEO, VELM, Calendar, SMT v2.4, Citation Graph & 30/30 Bridge',
    summary:
      'Machine-checked canonical scenarios bridging all seven Books of the 1983 Code, authentic interpretations, special laws, temporal traces, defeasible logic, open texture, Dignitas Connubii & Rota jurisprudence, SMT certificates, deep Eastern Code institutions, interregnum boundaries, consolidated 30-proposal dossier (#1–#30) with 30/30 proof-carrying certificate bridge, 3,298-canon directed citation graph topology, modality audit, particular law matrix, direct SMT-LIB2 v2.4 export (44/44), Dyadic Deontic CTD chains, 2023 Vos Estis Lux Mundi, Gregorian Calendar computus, blind stress tests, non-penal governance/dispensation audit, Consecrated Life & Processual deadline audit, 36-case jurisprudence benchmark + What-If toggles, 100% book-level Final Books audit, and 11-subcommand CLI audit.',
    highlights: ['61 Cross-Book Scenarios', 'Proposals #29–#30 & 30/30 Bridge', '3,298-Canon Citation Graph', 'SMT v2.4 44/44 & CLI 11/11'],
  },
}

const FORMAL_MODULE_MAP = {
  basic: 'Basic',
  generalNorms: 'GeneralNorms',
  governanceAndElections: 'GovernanceAndElections',
  peopleOfGod: 'PeopleOfGod',
  curiaAndConsecratedLife: 'CuriaAndConsecratedLife',
  teachingOffice: 'TeachingOffice',
  sacraments: 'Sacraments',
  marriage: 'Marriage',
  marriageRemedies: 'MarriageRemedies',
  sacredTimesAndPlaces: 'SacredTimesAndPlaces',
  temporalGoods: 'TemporalGoods',
  penal: 'Penal',
  penalProcedureAndDelicts: 'PenalProcedureAndDelicts',
  processes: 'Processes',
  trialsAndProcedures: 'TrialsAndProcedures',
}

const BOOK_META = {
  bookI: { number: 1, numeral: 'I', label: 'Book I', englishTitle: 'General Norms', latinTitle: 'De Normis Generalibus', startCanon: 1, endCanon: 203 },
  bookII: { number: 2, numeral: 'II', label: 'Book II', englishTitle: 'The People of God', latinTitle: 'De Populo Dei', startCanon: 204, endCanon: 746 },
  bookIII: { number: 3, numeral: 'III', label: 'Book III', englishTitle: 'The Teaching Function of the Church', latinTitle: 'De Ecclesiae Munere Docendi', startCanon: 747, endCanon: 833 },
  bookIV: { number: 4, numeral: 'IV', label: 'Book IV', englishTitle: 'The Sanctifying Function of the Church', latinTitle: 'De Ecclesiae Munere Sanctificandi', startCanon: 834, endCanon: 1253 },
  bookV: { number: 5, numeral: 'V', label: 'Book V', englishTitle: 'The Temporal Goods of the Church', latinTitle: 'De Bonis Ecclesiae Temporalibus', startCanon: 1254, endCanon: 1310 },
  bookVI: { number: 6, numeral: 'VI', label: 'Book VI', englishTitle: 'Penal Sanctions in the Church (2021)', latinTitle: 'De Sanctionibus Poenalibus in Ecclesia', startCanon: 1311, endCanon: 1399 },
  bookVII: { number: 7, numeral: 'VII', label: 'Book VII', englishTitle: 'Processes', latinTitle: 'De Processibus', startCanon: 1400, endCanon: 1752 },
}

function stripLeanCommentsAndStrings(src) {
  let out = ''
  let i = 0
  const n = src.length
  let blockDepth = 0
  let inLineComment = false
  let inString = false
  while (i < n) {
    const ch = src[i]
    const next = src[i + 1]
    if (inLineComment) {
      if (ch === '\n') {
        inLineComment = false
        out += '\n'
      }
      i++
      continue
    }
    if (blockDepth > 0) {
      if (ch === '/' && next === '-') {
        blockDepth++
        i += 2
      } else if (ch === '-' && next === '/') {
        blockDepth--
        i += 2
      } else {
        if (ch === '\n') out += '\n'
        i++
      }
      continue
    }
    if (inString) {
      if (ch === '\\') {
        i += 2
      } else if (ch === '"') {
        inString = false
        i++
      } else {
        if (ch === '\n') out += '\n'
        i++
      }
      continue
    }
    if (ch === '-' && next === '-') {
      inLineComment = true
      i += 2
      continue
    }
    if (ch === '/' && next === '-') {
      blockDepth = 1
      i += 2
      continue
    }
    if (ch === '"') {
      inString = true
      out += '""'
      i++
      continue
    }
    out += ch
    i++
  }
  return out
}

function scanSafety(src) {
  const clean = stripLeanCommentsAndStrings(src)
  const countRegex = (re) => (clean.match(re) || []).length
  return {
    sorryCount: countRegex(/\bsorry\b/g),
    admitCount: countRegex(/\badmit\b/g),
    customAxiomCount: countRegex(/^\s*(?:private\s+|protected\s+)?axiom\b/gm),
    nativeDecideCount: countRegex(/\bnative_decide\b/g),
    unsafeCount: countRegex(/\bunsafe\b/g),
    partialCount: countRegex(/^\s*(?:private\s+|protected\s+)?partial\s+def\b/gm),
  }
}

function extractCanonCitations(text, expandRangeLimit = 20) {
  const labels = new Set()
  const numbers = new Set()
  if (!text) return { canonRefs: [], canonNumbers: [] }

  const regex =
    /\b(cc?\.)\s*(\d{1,4}(?:\s*[–-]\s*\d{1,4})?(?:\s*§§?\s*\d+(?:\s*[–-]\s*\d+)?(?:\s*nn?\.\s*\d+°?(?:\s*[–-]\s*\d+°?)?)?)?(?:,\s*\d{1,4}(?:\s*[–-]\s*\d{1,4})?(?:\s*§§?\s*\d+(?:\s*[–-]\s*\d+)?)?)*)/g

  let m
  while ((m = regex.exec(text)) !== null) {
    const prefix = m[1]
    const body = m[2].trim()
    const parts = body.split(/\s*,\s*/)
    for (const part of parts) {
      const cleaned = part.replace(/\s+/g, ' ').replace(/-/g, '–').trim()
      if (!cleaned) continue
      const numMatch = cleaned.match(/^(\d{1,4})(?:\s*–\s*(\d{1,4}))?/)
      if (!numMatch) continue
      const startNum = parseInt(numMatch[1], 10)
      if (startNum < 1 || startNum > 1752) continue
      const endNum = numMatch[2] ? parseInt(numMatch[2], 10) : null
      if (endNum && endNum >= startNum && endNum <= 1752) {
        labels.add(`cc. ${cleaned}`)
        numbers.add(startNum)
        numbers.add(endNum)
        if (endNum - startNum <= expandRangeLimit) {
          for (let k = startNum; k <= endNum; k++) numbers.add(k)
        }
      } else {
        labels.add(`${prefix === 'cc.' && cleaned.includes('–') ? 'cc.' : 'c.'} ${cleaned}`)
        numbers.add(startNum)
      }
    }
  }

  return {
    canonRefs: Array.from(labels).slice(0, 14),
    canonNumbers: Array.from(numbers).sort((a, b) => a - b),
  }
}

function cleanDocComment(raw) {
  return raw
    .replace(/^\/--/, '')
    .replace(/^\/-!/, '')
    .replace(/-\/$/, '')
    .split('\n')
    .map((l) => l.trimEnd())
    .join('\n')
    .trim()
}

/**
 * Parse CanonLaw/Catalog.lean's canonCatalog directly so there is zero drift.
 */
function parseCatalogFile(filePath) {
  if (!fs.existsSync(filePath)) return null
  const raw = fs.readFileSync(filePath, 'utf8')
  const startIdx = raw.indexOf('def canonCatalog : List CanonSection :=')
  if (startIdx === -1) return null
  const slice = raw.slice(startIdx)
  // Find end of list (closing `]` at column 2 before next comment/def)
  const endMatch = slice.match(/\n  \]\n/)
  const body = endMatch ? slice.slice(0, endMatch.index + 4) : slice

  const entryRegex =
    /\{\s*book\s*:=\s*\.(bookI|bookII|bookIII|bookIV|bookV|bookVI|bookVII)\s*,\s*startCanon\s*:=\s*(\d+)\s*,\s*endCanon\s*:=\s*(\d+)\s+title\s*:=\s*"((?:\\.|[^"\\])*)"\s+coverage\s*:=\s*\.(formalizedLogic|formalizedBoundary|pastoralOrExhortatory|particularLawDelegated)(?:\s+\.([A-Za-z0-9_]+))?\s+note\s*:=\s*"((?:\\.|[^"\\])*)"\s*\}/g

  const sections = []
  let m
  while ((m = entryRegex.exec(body)) !== null) {
    const bookKey = m[1]
    const startCanon = parseInt(m[2], 10)
    const endCanon = parseInt(m[3], 10)
    const title = m[4].replace(/\\"/g, '"')
    const coverageKind = m[5]
    const rawMod = m[6] || null
    const note = m[7].replace(/\\"/g, '"')
    const book = BOOK_META[bookKey]
    const moduleName = rawMod ? FORMAL_MODULE_MAP[rawMod] || rawMod : null

    sections.push({
      bookKey,
      bookNumber: book.number,
      bookNumeral: book.numeral,
      bookLabel: book.label,
      startCanon,
      endCanon,
      canonCount: endCanon - startCanon + 1,
      title,
      coverageKind,
      module: moduleName,
      note,
    })
  }

  const byBook = Object.entries(BOOK_META).map(([bookKey, b]) => {
    const entries = sections.filter((s) => s.bookKey === bookKey)
    const logic = entries.filter((s) => s.coverageKind === 'formalizedLogic').reduce((a, s) => a + s.canonCount, 0)
    const boundary = entries.filter((s) => s.coverageKind === 'formalizedBoundary').reduce((a, s) => a + s.canonCount, 0)
    const pastoral = entries.filter((s) => s.coverageKind === 'pastoralOrExhortatory').reduce((a, s) => a + s.canonCount, 0)
    const delegated = entries.filter((s) => s.coverageKind === 'particularLawDelegated').reduce((a, s) => a + s.canonCount, 0)
    const total = logic + boundary + pastoral + delegated
    const formalized = logic + boundary
    return {
      bookKey,
      ...b,
      sectionCount: entries.length,
      totalCanons: total,
      formalizedLogic: logic,
      formalizedBoundary: boundary,
      formalizedTotal: formalized,
      pastoralOrExhortatory: pastoral,
      particularLawDelegated: delegated,
      pastoralOrDelegatedTotal: pastoral + delegated,
      formalizedPct: total > 0 ? Number(((formalized / total) * 100).toFixed(1)) : 0,
    }
  })

  const totals = byBook.reduce(
    (acc, b) => ({
      sectionCount: acc.sectionCount + b.sectionCount,
      totalCanons: acc.totalCanons + b.totalCanons,
      formalizedLogic: acc.formalizedLogic + b.formalizedLogic,
      formalizedBoundary: acc.formalizedBoundary + b.formalizedBoundary,
      formalizedTotal: acc.formalizedTotal + b.formalizedTotal,
      pastoralOrExhortatory: acc.pastoralOrExhortatory + b.pastoralOrExhortatory,
      particularLawDelegated: acc.particularLawDelegated + b.particularLawDelegated,
      pastoralOrDelegatedTotal: acc.pastoralOrDelegatedTotal + b.pastoralOrDelegatedTotal,
    }),
    {
      sectionCount: 0,
      totalCanons: 0,
      formalizedLogic: 0,
      formalizedBoundary: 0,
      formalizedTotal: 0,
      pastoralOrExhortatory: 0,
      particularLawDelegated: 0,
      pastoralOrDelegatedTotal: 0,
    }
  )

  if (totals.totalCanons !== 1752) {
    throw new Error(`Expected 1752 canons in Catalog.lean, parsed ${totals.totalCanons} across ${sections.length} sections!`)
  }

  return {
    totals: {
      ...totals,
      formalizedPct: Number(((totals.formalizedTotal / totals.totalCanons) * 100).toFixed(2)),
    },
    byBook,
    sections,
  }
}

function parseLeanModule(moduleName, filePath) {
  const raw = fs.readFileSync(filePath, 'utf8')
  const lines = raw.split(/\r?\n/)
  const lineCount = raw.endsWith('\n') ? lines.length - 1 : lines.length
  const safety = scanSafety(raw)

  const events = []
  let i = 0
  let moduleDoc = ''
  let foundModuleDoc = false
  let inMutual = false

  while (i < lines.length) {
    const line = lines[i]
    const trimmed = line.trim()

    if (line.match(/^mutual\s*$/)) {
      inMutual = true
      i++
      continue
    }

    // Block doc comment /-! ... -/ or /-- ... -/ at column 0 (or indented inside mutual block)
    const docCandidate = inMutual ? trimmed : line
    if (docCandidate.startsWith('/-!') || docCandidate.startsWith('/--')) {
      const kind = docCandidate.startsWith('/-!') ? 'moddoc' : 'doc'
      const startLine = i + 1
      let buf = [line]
      let closed = trimmed.includes('-/') && trimmed.indexOf('-/') > 2
      while (!closed && i + 1 < lines.length) {
        i++
        buf.push(lines[i])
        if (lines[i].includes('-/')) closed = true
      }
      const endLine = i + 1
      const text = cleanDocComment(buf.join('\n'))
      if (kind === 'moddoc' && !foundModuleDoc && startLine <= 20) {
        moduleDoc = text
        foundModuleDoc = true
      } else {
        events.push({ type: kind, startLine, endLine, text })
      }
      i++
      continue
    }

    const nsMatch = line.match(/^namespace\s+([A-Za-z0-9_.]+)/)
    if (nsMatch) {
      events.push({ type: 'namespace', line: i + 1, name: nsMatch[1] })
      i++
      continue
    }
    const secMatch = line.match(/^section(?:\s+([A-Za-z0-9_.]+))?\s*$/)
    if (secMatch) {
      events.push({ type: 'section', line: i + 1, name: secMatch[1] || null })
      i++
      continue
    }
    const endMatch = line.match(/^end(?:\s+([A-Za-z0-9_.]+))?\s*$/)
    if (endMatch) {
      if (inMutual && !endMatch[1]) {
        inMutual = false
        events.push({ type: 'mutual_end', line: i + 1 })
      } else {
        events.push({ type: 'end', line: i + 1, name: endMatch[1] || null })
      }
      i++
      continue
    }

    const attrOnlyMatch = (inMutual ? trimmed : line).match(/^@\[[^\]]+\]\s*$/)
    if (attrOnlyMatch) {
      events.push({ type: 'attr', line: i + 1, text: trimmed })
      i++
      continue
    }

    const declMatch = (inMutual ? trimmed : line).match(
      /^(?:(@\[[^\]]+\])\s+)?(?:(private|protected|noncomputable)\s+)*(theorem|lemma|def|structure|inductive|abbrev)\s+([A-Za-z0-9_.'`]+)/
    )
    if (declMatch) {
      const attr = declMatch[1] || null
      const kind = declMatch[3]
      const name = declMatch[4]
      events.push({ type: 'decl', line: i + 1, kind, name, attr })
      i++
      continue
    }

    i++
  }

  const scopeStack = []
  let currentSection = ''
  let currentSubsection = ''
  let pendingDoc = null
  let pendingAttrLine = null
  const declarations = []
  const sections = []

  for (let idx = 0; idx < events.length; idx++) {
    const ev = events[idx]
    if (ev.type === 'moddoc') {
      pendingDoc = null
      pendingAttrLine = null
      const h2 = ev.text.match(/^##\s+([\s\S]+)$/)
      const h3 = ev.text.match(/^###\s+([\s\S]+)$/)
      if (h2) {
        const titleLines = h2[1].split('\n')
        const firstParagraph = []
        for (const tl of titleLines) {
          if (tl.trim() === '') break
          firstParagraph.push(tl.trim())
        }
        currentSection = firstParagraph.join(' ').replace(/\s+/g, ' ').trim()
        currentSubsection = ''
        sections.push({ title: currentSection, startLine: ev.startLine, doc: ev.text })
      } else if (h3) {
        const titleLines = h3[1].split('\n')
        const firstParagraph = []
        for (const tl of titleLines) {
          if (tl.trim() === '') break
          firstParagraph.push(tl.trim())
        }
        currentSubsection = firstParagraph.join(' ').replace(/\s+/g, ' ').trim()
      }
    } else if (ev.type === 'namespace') {
      pendingDoc = null
      pendingAttrLine = null
      scopeStack.push({ type: 'namespace', name: ev.name })
    } else if (ev.type === 'section') {
      pendingDoc = null
      pendingAttrLine = null
      scopeStack.push({ type: 'section', name: ev.name })
    } else if (ev.type === 'end') {
      pendingDoc = null
      pendingAttrLine = null
      if (scopeStack.length > 0) scopeStack.pop()
    } else if (ev.type === 'doc') {
      pendingDoc = ev
    } else if (ev.type === 'attr') {
      if (pendingAttrLine === null) pendingAttrLine = ev.line
    } else if (ev.type === 'decl') {
      const declLine = ev.line
      const blockStart = pendingDoc ? pendingDoc.startLine : pendingAttrLine ?? declLine

      let nextBoundary = lineCount + 1
      for (let j = idx + 1; j < events.length; j++) {
        const nextLine = events[j].startLine ?? events[j].line
        if (nextLine > declLine) {
          nextBoundary = nextLine
          break
        }
      }

      let endLine = nextBoundary - 1
      while (endLine > declLine && lines[endLine - 1].trim() === '') {
        endLine--
      }

      const sourceLines = lines.slice(declLine - 1, endLine)
      const source = sourceLines.join('\n')

      const sigLines = []
      for (const sl of sourceLines) {
        const assignIdx = sl.indexOf(':=')
        const whereMatch = sl.match(/\bwhere\s*$/)
        if (assignIdx !== -1) {
          const before = sl.slice(0, assignIdx).trimEnd()
          if (before) sigLines.push(before)
          break
        }
        if (whereMatch) {
          sigLines.push(sl.trimEnd())
          break
        }
        sigLines.push(sl)
        if (sigLines.length >= 8) break
      }
      const signature = sigLines.join('\n').trim()

      const docText = pendingDoc ? pendingDoc.text : ''
      const nsNames = scopeStack.filter((s) => s.type === 'namespace').map((s) => s.name)
      const nsPrefix = nsNames.join('.')
      const qualifiedName = nsPrefix ? `${nsPrefix}.${ev.name}` : ev.name
      const shortQualified =
        nsNames.length > 1 ? `${nsNames.slice(1).join('.')}.${ev.name}` : ev.name

      const { canonRefs, canonNumbers } = extractCanonCitations(
        `${currentSection} ${currentSubsection} ${docText}`,
        20
      )

      declarations.push({
        id: `${moduleName}::${qualifiedName}::${declLine}`,
        module: moduleName,
        name: ev.name,
        shortName: shortQualified,
        qualifiedName,
        namespace: nsPrefix,
        kind: ev.kind === 'lemma' ? 'theorem' : ev.kind,
        rawKind: ev.kind,
        section: currentSection || null,
        subsection: currentSubsection || null,
        startLine: declLine,
        docStartLine: blockStart,
        endLine,
        doc: docText,
        signature,
        source,
        canonRefs,
        canonNumbers,
      })

      pendingDoc = null
      pendingAttrLine = null
    }
  }

  const meta = MODULE_META[moduleName] || {
    order: 99,
    bookKey: moduleName.toLowerCase(),
    bookNumeral: 'App.',
    bookLabel: moduleName,
    latinTitle: moduleName,
    englishTitle: moduleName,
    canonRange: 'Additional Module',
    summary: moduleDoc.split('\n\n')[1] || '',
    highlights: [],
  }

  const counts = {
    total: declarations.length,
    theorem: declarations.filter((d) => d.kind === 'theorem').length,
    def: declarations.filter((d) => d.kind === 'def' || d.kind === 'abbrev').length,
    inductive: declarations.filter((d) => d.kind === 'inductive').length,
    structure: declarations.filter((d) => d.kind === 'structure').length,
  }

  const modCanons = extractCanonCitations(moduleDoc, 10)
  const allCanonNums = new Set(modCanons.canonNumbers)
  for (const d of declarations) {
    for (const c of d.canonNumbers) allCanonNums.add(c)
  }

  return {
    module: moduleName,
    fileName: `CanonLaw/${moduleName}.lean`,
    ...meta,
    lineCount,
    counts,
    safety,
    moduleDoc,
    sections: sections.map((s) => s.title),
    canonNumbers: Array.from(allCanonNums).sort((a, b) => a - b),
    declarations,
  }
}

function buildCaseStudies(examplesModule) {
  if (!examplesModule) return []
  const bySection = new Map()
  for (const decl of examplesModule.declarations) {
    const sec = decl.section || 'Cross-Book Integration'
    if (!bySection.has(sec)) {
      bySection.set(sec, {
        title: sec,
        declarations: [],
        theorems: [],
        canonRefs: new Set(),
        canonNumbers: new Set(),
      })
    }
    const entry = bySection.get(sec)
    entry.declarations.push(decl)
    if (decl.kind === 'theorem') entry.theorems.push(decl)
    for (const r of decl.canonRefs) entry.canonRefs.add(r)
    for (const n of decl.canonNumbers) entry.canonNumbers.add(n)
  }

  const bookPatterns = [
    { label: 'Book I', re: /\bBook\s+I\b(?![IV])/i },
    { label: 'Book II', re: /\bBook\s+II\b(?!I)/i },
    { label: 'Book III', re: /\bBook\s+III\b/i },
    { label: 'Book IV', re: /\bBook\s+IV\b/i },
    { label: 'Book V', re: /\bBook\s+V\b(?![I])/i },
    { label: 'Book VI', re: /\bBook\s+VI\b(?!I)/i },
    { label: 'Book VII', re: /\bBook\s+VII\b/i },
  ]

  let idx = 1
  return Array.from(bySection.values())
    .filter((s) => s.theorems.length > 0)
    .map((s) => {
      const combinedText = `${s.title} ${s.theorems.map((t) => t.doc).join(' ')}`
      const books = bookPatterns.filter((bp) => bp.re.test(combinedText)).map((bp) => bp.label)
      const cleanTitle = s.title
        .replace(/^Case\s+Study\s+\d+\s*:\s*/i, '')
        .replace(/^(?:Dent|Rung|Phase|Path)\s+\d+(?:\s*[–-]\s*\d+)?\s+/i, '')
        .trim()
      return {
        index: idx++,
        rawTitle: s.title,
        title: cleanTitle,
        books: books.length > 0 ? books : ['Cross-Book'],
        canonRefs: Array.from(s.canonRefs).slice(0, 10),
        canonNumbers: Array.from(s.canonNumbers).sort((a, b) => a - b),
        theoremCount: s.theorems.length,
        theoremIds: s.theorems.map((t) => t.id),
        theorems: s.theorems.map((t) => ({
          id: t.id,
          name: t.name,
          qualifiedName: t.qualifiedName,
          startLine: t.startLine,
          endLine: t.endLine,
          doc: t.doc,
          signature: t.signature,
          source: t.source,
          canonRefs: t.canonRefs,
        })),
      }
    })
}

function parseLatinAnchorsFile(filePath) {
  if (!fs.existsSync(filePath)) return null
  const src = fs.readFileSync(filePath, 'utf8')

  // Extract enactment string ID constants (def idFoo : String := "...")
  const idMap = new Map()
  for (const m of src.matchAll(/^def\s+(id[A-Za-z0-9_]+)\s*:\s*String\s*:=\s*"([^"]+)"/gm)) {
    idMap.set(m[1], m[2])
  }

  const fmtDate = (y, mo, d) =>
    `${String(y).padStart(4, '0')}-${String(mo).padStart(2, '0')}-${String(d).padStart(2, '0')}`

  const extractStringList = (block, field) => {
    const m = block.match(new RegExp(`${field}\\s*:=\\s*\\[([\\s\\S]*?)\\]`))
    if (!m) return []
    return Array.from(m[1].matchAll(/"([^"]*)"/g)).map((x) => x[1])
  }

  // 1. Parse legislativeTimeline
  const enactments = []
  const tlStart = src.indexOf('def legislativeTimeline : List LegislativeEnactment :=')
  const tlEnd = src.indexOf('def isStrictlyChronological', tlStart)
  if (tlStart !== -1 && tlEnd !== -1) {
    const tlSlice = src.slice(tlStart, tlEnd)
    for (const m of tlSlice.matchAll(/\{\s*id\s*:=\s*([A-Za-z0-9_"]+)([\s\S]*?)\}/g)) {
      const rawId = m[1].replace(/^"|"$/g, '')
      const id = idMap.get(rawId) ?? rawId
      const body = m[2]
      const latinTitle = body.match(/latinTitle\s*:=\s*"([^"]*)"/)?.[1] ?? ''
      const issuer = body.match(/issuer\s*:=\s*"([^"]*)"/)?.[1] ?? ''
      const kind = body.match(/kind\s*:=\s*\.([A-Za-z0-9_]+)/)?.[1] ?? 'motuProprio'
      const prom = body.match(/promulgated\s*:=\s*⟨(\d+),\s*(\d+),\s*(\d+)⟩/)
      const eff = body.match(/effective\s*:=\s*⟨(\d+),\s*(\d+),\s*(\d+)⟩/)
      const summary = body.match(/summary\s*:=\s*"([^"]*)"/)?.[1] ?? ''
      enactments.push({
        id,
        latinTitle,
        issuer,
        kind,
        promulgatedDate: prom ? fmtDate(prom[1], prom[2], prom[3]) : '',
        effectiveDate: eff ? fmtDate(eff[1], eff[2], eff[3]) : '',
        promulgatedYear: prom ? parseInt(prom[1], 10) : 1983,
        modifiedCodes: extractStringList(body, 'modifiedCodes'),
        keyCanonsAffected: extractStringList(body, 'keyCanonsAffected'),
        summary,
      })
    }
  }

  // 2. Parse latinCanonAnchors
  const anchors = []
  const ancStart = src.indexOf('def latinCanonAnchors : List LatinCanonAnchor :=')
  const ancEnd = src.indexOf('/-- ', ancStart + 40)
  const ancSlice = ancStart !== -1 ? src.slice(ancStart, ancEnd !== -1 ? ancEnd : undefined) : ''
  const cicBook = (c) => {
    if (c >= 1 && c <= 203) return 1
    if (c >= 204 && c <= 746) return 2
    if (c >= 747 && c <= 833) return 3
    if (c >= 834 && c <= 1253) return 4
    if (c >= 1254 && c <= 1310) return 5
    if (c >= 1311 && c <= 1399) return 6
    if (c >= 1400 && c <= 1752) return 7
    return null
  }
  for (const m of ancSlice.matchAll(/\{\s*canon\s*:=\s*(\d+)([\s\S]*?)\}/g)) {
    const canon = parseInt(m[1], 10)
    const body = m[2]
    const paragraph = body.match(/paragraph\s*:=\s*"([^"]*)"/)?.[1] ?? ''
    const code = body.match(/code\s*:=\s*"([^"]*)"/)?.[1] ?? 'CIC 1983'
    const latinIncipit = body.match(/latinIncipit\s*:=\s*"((?:[^"\\]|\\.)*)"/)?.[1]?.replace(/\\"/g, '"') ?? ''
    const effectiveYear = parseInt(body.match(/effectiveYear\s*:=\s*(\d+)/)?.[1] ?? '1983', 10)
    const amendedMatch = body.match(/amendedBy\s*:=\s*(none|some\s+([A-Za-z0-9_"]+))/)
    let amendedBy = null
    if (amendedMatch && amendedMatch[2]) {
      const rawKey = amendedMatch[2].replace(/^"|"$/g, '')
      amendedBy = idMap.get(rawKey) ?? rawKey
    }
    const leanModuleFull = body.match(/leanModule\s*:=\s*"([^"]*)"/)?.[1] ?? ''
    const leanModule = leanModuleFull.replace(/^CanonLaw\./, '')
    const keyPredicate = body.match(/keyPredicate\s*:=\s*"([^"]*)"/)?.[1] ?? ''
    anchors.push({
      canon,
      paragraph,
      code,
      bookNumber: code === 'CIC 1983' ? cicBook(canon) : null,
      latinIncipit,
      effectiveYear,
      amendedBy,
      leanModule,
      keyPredicate,
    })
  }

  return { enactments, anchors }
}

/**
 * Parse CanonLaw/EasternCatalog.lean directly so the 1,546-canon CCEO registry has zero drift.
 */
function parseEasternCatalogFile(filePath) {
  if (!fs.existsSync(filePath)) return null
  const raw = fs.readFileSync(filePath, 'utf8')

  const extractMap = (fnName, valueRegex) => {
    const start = raw.indexOf(`def ${fnName}`)
    if (start === -1) return new Map()
    const nextDef = raw.indexOf('\n/--', start + 20)
    const slice = raw.slice(start, nextDef !== -1 ? nextDef : start + 4000)
    const map = new Map()
    const re = new RegExp(`\\|\\s*\\.([A-Za-z0-9_]+)\\s*=>\\s*${valueRegex}`, 'g')
    let m
    while ((m = re.exec(slice)) !== null) {
      map.set(m[1], m[2])
    }
    return map
  }

  const numMap = extractMap('number : CCEOTitle', '(\\d+)')
  const latinMap = extractMap('latinTitle : CCEOTitle', '"((?:\\\\.|[^"\\\\])*)"')
  const englishMap = extractMap('englishTitle : CCEOTitle', '"((?:\\\\.|[^"\\\\])*)"')
  const startMap = extractMap('startCanon : CCEOTitle', '(\\d+)')
  const endMap = extractMap('endCanon : CCEOTitle', '(\\d+)')

  const titleKeys = Array.from(numMap.keys()).sort((a, b) => Number(numMap.get(a)) - Number(numMap.get(b)))
  const titleMeta = new Map()
  for (const key of titleKeys) {
    const number = Number(numMap.get(key))
    const numeral =
      number === 0
        ? 'Prelim.'
        : key.replace(/^title/, '')
    titleMeta.set(key, {
      titleKey: key,
      number,
      numeral,
      label: number === 0 ? 'Prelim.' : `Title ${numeral}`,
      latinTitle: (latinMap.get(key) || '').replace(/\\"/g, '"'),
      englishTitle: (englishMap.get(key) || '').replace(/\\"/g, '"'),
      startCanon: Number(startMap.get(key)),
      endCanon: Number(endMap.get(key)),
    })
  }

  const catStart = raw.indexOf('def cceoCatalog : List CCEOSection :=')
  if (catStart === -1) return null
  const catEnd = raw.indexOf('/-- Returns the unique', catStart)
  const body = raw.slice(catStart, catEnd !== -1 ? catEnd : undefined)

  const entryRegex =
    /\{\s*title\s*:=\s*\.([A-Za-z0-9_]+)\s*,\s*startCanon\s*:=\s*(\d+)\s*,\s*endCanon\s*:=\s*(\d+)\s+heading\s*:=\s*"((?:\\.|[^"\\])*)"\s+coverage\s*:=\s*\.(formalizedDualCode|formalizedEmpiricalAudit|parallelToCICOnly|pastoralOrParticularLaw)(?:\s+"((?:\\.|[^"\\])*)")?\s+note\s*:=\s*"((?:\\.|[^"\\])*)"\s*\}/g

  const sections = []
  let m
  while ((m = entryRegex.exec(body)) !== null) {
    const titleKey = m[1]
    const startCanon = parseInt(m[2], 10)
    const endCanon = parseInt(m[3], 10)
    const heading = m[4].replace(/\\"/g, '"')
    const coverageKind = m[5]
    const moduleName = m[6] ? m[6].replace(/\\"/g, '"') : null
    const note = m[7].replace(/\\"/g, '"')
    const tm = titleMeta.get(titleKey)
    sections.push({
      titleKey,
      titleNumber: tm?.number ?? 0,
      titleNumeral: tm?.numeral ?? titleKey,
      titleLabel: tm?.label ?? titleKey,
      startCanon,
      endCanon,
      canonCount: endCanon - startCanon + 1,
      heading,
      coverageKind,
      module: moduleName,
      note,
    })
  }

  const byTitle = titleKeys.map((key) => {
    const tm = titleMeta.get(key)
    const entries = sections.filter((s) => s.titleKey === key)
    const dualCode = entries.filter((s) => s.coverageKind === 'formalizedDualCode').reduce((a, s) => a + s.canonCount, 0)
    const empiricalAudit = entries.filter((s) => s.coverageKind === 'formalizedEmpiricalAudit').reduce((a, s) => a + s.canonCount, 0)
    const parallelToCIC = entries.filter((s) => s.coverageKind === 'parallelToCICOnly').reduce((a, s) => a + s.canonCount, 0)
    const pastoralOrParticular = entries.filter((s) => s.coverageKind === 'pastoralOrParticularLaw').reduce((a, s) => a + s.canonCount, 0)
    const total = dualCode + empiricalAudit + parallelToCIC + pastoralOrParticular
    const directlyFormalized = dualCode + empiricalAudit
    return {
      ...tm,
      sectionCount: entries.length,
      totalCanons: total,
      formalizedDualCode: dualCode,
      formalizedEmpiricalAudit: empiricalAudit,
      directlyFormalizedTotal: directlyFormalized,
      parallelToCICOnly: parallelToCIC,
      pastoralOrParticularLaw: pastoralOrParticular,
      directlyFormalizedPct: total > 0 ? Number(((directlyFormalized / total) * 100).toFixed(1)) : 0,
    }
  })

  const totals = byTitle.reduce(
    (acc, t) => ({
      titleCount: acc.titleCount + 1,
      sectionCount: acc.sectionCount + t.sectionCount,
      totalCanons: acc.totalCanons + t.totalCanons,
      formalizedDualCode: acc.formalizedDualCode + t.formalizedDualCode,
      formalizedEmpiricalAudit: acc.formalizedEmpiricalAudit + t.formalizedEmpiricalAudit,
      directlyFormalizedTotal: acc.directlyFormalizedTotal + t.directlyFormalizedTotal,
      parallelToCICOnly: acc.parallelToCICOnly + t.parallelToCICOnly,
      pastoralOrParticularLaw: acc.pastoralOrParticularLaw + t.pastoralOrParticularLaw,
    }),
    {
      titleCount: 0,
      sectionCount: 0,
      totalCanons: 0,
      formalizedDualCode: 0,
      formalizedEmpiricalAudit: 0,
      directlyFormalizedTotal: 0,
      parallelToCICOnly: 0,
      pastoralOrParticularLaw: 0,
    }
  )

  if (totals.totalCanons !== 1546) {
    throw new Error(`Expected 1546 CCEO canons in EasternCatalog.lean, parsed ${totals.totalCanons} across ${sections.length} sections!`)
  }

  return {
    totals: {
      ...totals,
      directlyFormalizedPct: Number(((totals.directlyFormalizedTotal / totals.totalCanons) * 100).toFixed(2)),
    },
    byTitle,
    sections,
  }
}

/**
 * Parse CanonLaw/AuthenticInterpretationsComplete.lean directly for all 43 official 1984-2025 instruments.
 */
function parseAuthenticInterpretationsCompleteFile(filePath) {
  if (!fs.existsSync(filePath)) return null
  const raw = fs.readFileSync(filePath, 'utf8')

  const parseListBlock = (defName, endMarker) => {
    const start = raw.indexOf(`def ${defName} : List OfficialInterpretationEntry :=`)
    if (start === -1) return []
    const end = raw.indexOf(endMarker, start + 30)
    const slice = raw.slice(start, end !== -1 ? end : undefined)
    const entries = []

    const blockRegex = /\{\s*id\s*:=\s*"([^"]+)"([\s\S]*?)\}/g
    let m
    while ((m = blockRegex.exec(slice)) !== null) {
      const id = m[1]
      const b = m[2]
      const year = parseInt(b.match(/year\s*:=\s*(\d+)/)?.[1] ?? '0', 10)
      const month = parseInt(b.match(/month\s*:=\s*(\d+)/)?.[1] ?? '0', 10)
      const day = parseInt(b.match(/day\s*:=\s*(\d+)/)?.[1] ?? '0', 10)
      const strField = (name) =>
        (b.match(new RegExp(`${name}\\s*:=\\s*"((?:\\\\.|[^"\\\\])*)"`))?.[1] ?? '').replace(/\\"/g, '"')
      const bookTag = b.match(/book\s*:=\s*\.(book[IV]+)/)?.[1] ?? 'bookI'
      const bookNumberMap = { bookI: 1, bookII: 2, bookIII: 3, bookIV: 4, bookV: 5, bookVI: 6, bookVII: 7 }
      const bookNumeralMap = { bookI: 'I', bookII: 'II', bookIII: 'III', bookIV: 'IV', bookV: 'V', bookVI: 'VI', bookVII: 'VII' }
      const instrumentKind = b.match(/instrumentKind\s*:=\s*\.([A-Za-z0-9_]+)/)?.[1] ?? 'authenticPerModumLegis'
      const responsum = b.match(/responsum\s*:=\s*\.([A-Za-z0-9_]+)/)?.[1] ?? 'affirmative'
      const isAAS = /citationSource\s*:=\s*\.(?:aas|aasWithProtocol)\b/.test(b)

      const ccMatch = b.match(/crossCheck\s*:=\s*\.([A-Za-z0-9_]+)\s+"((?:\\.|[^"\\])*)"(?:\s+"((?:\\.|[^"\\])*)")?/)
      const crossCheckKind = ccMatch?.[1] ?? 'alignedWithExistingModule'
      const crossCheckTarget = (ccMatch?.[2] ?? '').replace(/\\"/g, '"')
      const crossCheckNuance = ccMatch?.[3] ? ccMatch[3].replace(/\\"/g, '"') : null

      entries.push({
        id,
        year,
        month,
        day,
        dateIso: `${String(year).padStart(4, '0')}-${String(month).padStart(2, '0')}-${String(day).padStart(2, '0')}`,
        dateKey: year * 10000 + month * 100 + day,
        plenaryOrSessionDate: strField('plenaryOrSessionDate'),
        approvalOrIssueDate: strField('approvalOrIssueDate'),
        officialCitation: strField('officialCitation'),
        isAAS,
        instrumentKind,
        bookTag,
        bookNumber: bookNumberMap[bookTag] ?? 1,
        bookNumeral: bookNumeralMap[bookTag] ?? 'I',
        canons: strField('canons'),
        dubiumSummary: strField('dubiumSummary'),
        responsum,
        rulingSummary: strField('rulingSummary'),
        crossCheckKind,
        crossCheckTarget,
        crossCheckNuance,
      })
    }
    return entries
  }

  const aasEntries = parseListBlock('allAASAuthenticInterpretations', '/-! ## Section 3:')
  const curialEntries = parseListBlock('officialCurialClarifications', '/-- Inserts an entry into')
  const entries = [...aasEntries, ...curialEntries].sort((a, b) => a.dateKey - b.dateKey)

  if (aasEntries.length !== 30 || curialEntries.length !== 13 || entries.length !== 43) {
    throw new Error(
      `Expected 30 AAS + 13 Clarifications = 43 entries in AuthenticInterpretationsComplete.lean, parsed ${aasEntries.length} + ${curialEntries.length} = ${entries.length}`
    )
  }

  const crossCheckCounts = {
    alignedWithExistingModule: entries.filter((e) => e.crossCheckKind === 'alignedWithExistingModule').length,
    refinesExistingModule: entries.filter((e) => e.crossCheckKind === 'refinesExistingModule').length,
    extendsNewCanonicalProvision: entries.filter((e) => e.crossCheckKind === 'extendsNewCanonicalProvision').length,
    supersededByPapalLegislation: entries.filter((e) => e.crossCheckKind === 'supersededByPapalLegislation').length,
  }

  return {
    totals: {
      totalInstruments: entries.length,
      aasDubiaCount: aasEntries.length,
      curialClarificationsCount: curialEntries.length,
      publishedInAASCount: entries.filter((e) => e.isAAS).length,
      crossCheckCounts,
    },
    entries,
  }
}

function main() {
  const toolchain = fs.existsSync(path.join(REPO_DIR, 'lean-toolchain'))
    ? fs.readFileSync(path.join(REPO_DIR, 'lean-toolchain'), 'utf8').trim()
    : 'leanprover/lean4:v4.35.0'

  const rootFilePath = path.join(REPO_DIR, 'CanonLaw.lean')
  const rootContent = fs.existsSync(rootFilePath) ? fs.readFileSync(rootFilePath, 'utf8') : ''
  const rootImports = Array.from(rootContent.matchAll(/^import\s+([A-Za-z0-9_.]+)/gm)).map((m) => m[1])
  const rootLineCount = rootContent
    ? rootContent.split(/\r?\n/).length - (rootContent.endsWith('\n') ? 1 : 0)
    : 0

  const leanFiles = fs
    .readdirSync(CANON_DIR)
    .filter((f) => f.endsWith('.lean'))
    .map((f) => ({
      name: f.replace(/\.lean$/, ''),
      path: path.join(CANON_DIR, f),
    }))

  const modules = leanFiles
    .map(({ name, path: fp }) => parseLeanModule(name, fp))
    .sort((a, b) => a.order - b.order || a.module.localeCompare(b.module))

  const allDeclarations = modules.flatMap((m) => m.declarations)
  const totalLines = modules.reduce((acc, m) => acc + m.lineCount, 0) + rootLineCount
  const totalTheorems = modules.reduce((acc, m) => acc + m.counts.theorem, 0)
  const totalDefs = modules.reduce((acc, m) => acc + m.counts.def, 0)
  const totalInductives = modules.reduce((acc, m) => acc + m.counts.inductive, 0)
  const totalStructures = modules.reduce((acc, m) => acc + m.counts.structure, 0)

  const staticSafety = modules.reduce(
    (acc, m) => ({
      sorryCount: acc.sorryCount + m.safety.sorryCount,
      admitCount: acc.admitCount + m.safety.admitCount,
      customAxiomCount: acc.customAxiomCount + m.safety.customAxiomCount,
      nativeDecideCount: acc.nativeDecideCount + m.safety.nativeDecideCount,
      unsafeCount: acc.unsafeCount + m.safety.unsafeCount,
      partialCount: acc.partialCount + m.safety.partialCount,
    }),
    {
      sorryCount: 0,
      admitCount: 0,
      customAxiomCount: 0,
      nativeDecideCount: 0,
      unsafeCount: 0,
      partialCount: 0,
    }
  )

  const uniqueCanonNumbers = new Set()
  for (const m of modules) {
    for (const c of m.canonNumbers) uniqueCanonNumbers.add(c)
  }

  let verification = null
  if (fs.existsSync(VERIFICATION_PATH)) {
    verification = JSON.parse(fs.readFileSync(VERIFICATION_PATH, 'utf8'))
  }

  let smtReport = null
  if (fs.existsSync(SMT_REPORT_PATH)) {
    smtReport = JSON.parse(fs.readFileSync(SMT_REPORT_PATH, 'utf8'))
  }

  let crossrefAuditReport = null
  if (fs.existsSync(CROSSREF_AUDIT_REPORT_PATH)) {
    crossrefAuditReport = JSON.parse(fs.readFileSync(CROSSREF_AUDIT_REPORT_PATH, 'utf8'))
  }

  let vocareReport = null
  if (fs.existsSync(VOCARE_REPORT_PATH)) {
    vocareReport = JSON.parse(fs.readFileSync(VOCARE_REPORT_PATH, 'utf8'))
  }

  let multibookReport = null
  if (fs.existsSync(MULTIBOOK_REPORT_PATH)) {
    multibookReport = JSON.parse(fs.readFileSync(MULTIBOOK_REPORT_PATH, 'utf8'))
  }

  let cceoDeepReport = null
  if (fs.existsSync(CCEO_DEEP_REPORT_PATH)) {
    cceoDeepReport = JSON.parse(fs.readFileSync(CCEO_DEEP_REPORT_PATH, 'utf8'))
  }

  let blindV2Report = null
  if (fs.existsSync(BLIND_V2_REPORT_PATH)) {
    blindV2Report = JSON.parse(fs.readFileSync(BLIND_V2_REPORT_PATH, 'utf8'))
  }

  let amendmentDossier = null
  if (fs.existsSync(AMENDMENT_DOSSIER_PATH)) {
    amendmentDossier = JSON.parse(fs.readFileSync(AMENDMENT_DOSSIER_PATH, 'utf8'))
  }

  let modalityAuditReport = null
  if (fs.existsSync(MODALITY_AUDIT_REPORT_PATH)) {
    modalityAuditReport = JSON.parse(fs.readFileSync(MODALITY_AUDIT_REPORT_PATH, 'utf8'))
  }

  let particularLawReport = null
  if (fs.existsSync(PARTICULAR_LAW_REPORT_PATH)) {
    particularLawReport = JSON.parse(fs.readFileSync(PARTICULAR_LAW_REPORT_PATH, 'utf8'))
  }

  let leanSmtExportReport = null
  if (fs.existsSync(LEAN_SMT_EXPORT_REPORT_PATH)) {
    leanSmtExportReport = JSON.parse(fs.readFileSync(LEAN_SMT_EXPORT_REPORT_PATH, 'utf8'))
  }

  let noveltyStressReport = null
  if (fs.existsSync(NOVELTY_STRESS_REPORT_PATH)) {
    const rawNovelty = fs
      .readFileSync(NOVELTY_STRESS_REPORT_PATH, 'utf8')
      .replace(/2021 SST Art\. 6 §1/g, '2021 SST Art. 6')
    noveltyStressReport = JSON.parse(rawNovelty)
  }

  let nonpenalBlindReport = null
  if (fs.existsSync(NONPENAL_BLIND_REPORT_PATH)) {
    nonpenalBlindReport = JSON.parse(fs.readFileSync(NONPENAL_BLIND_REPORT_PATH, 'utf8'))
  }

  let consecratedProcessualReport = null
  if (fs.existsSync(CONSECRATED_PROCESSUAL_REPORT_PATH)) {
    consecratedProcessualReport = JSON.parse(fs.readFileSync(CONSECRATED_PROCESSUAL_REPORT_PATH, 'utf8'))
  }

  let finalBooksAuditReport = null
  if (fs.existsSync(FINAL_BOOKS_AUDIT_REPORT_PATH)) {
    finalBooksAuditReport = JSON.parse(fs.readFileSync(FINAL_BOOKS_AUDIT_REPORT_PATH, 'utf8'))
  }

  let citationGraphReport = null
  if (fs.existsSync(CITATION_GRAPH_REPORT_PATH)) {
    citationGraphReport = JSON.parse(fs.readFileSync(CITATION_GRAPH_REPORT_PATH, 'utf8'))
  }

  const dossierCertificateBridge = parseDossierCertificateBridgeFile(
    path.join(CANON_DIR, 'DossierCertificateBridge.lean')
  )

  const latinCorpusSummary = buildFullLatinCorpusAsset()

  const examplesModule = modules.find((m) => m.module === 'Examples')
  const caseStudies = buildCaseStudies(examplesModule)
  const catalog = parseCatalogFile(path.join(CANON_DIR, 'Catalog.lean'))
  const easternCatalog = parseEasternCatalogFile(path.join(CANON_DIR, 'EasternCatalog.lean'))
  const latinCorpus = parseLatinAnchorsFile(path.join(CANON_DIR, 'LatinAnchors.lean'))
  const authenticInterpretationsComplete = parseAuthenticInterpretationsCompleteFile(
    path.join(CANON_DIR, 'AuthenticInterpretationsComplete.lean')
  )

  const payload = {
    generatedAt: new Date().toISOString(),
    toolchain,
    rootModule: {
      fileName: 'CanonLaw.lean',
      lineCount: rootLineCount,
      imports: rootImports,
    },
    stats: {
      moduleCount: modules.length,
      bookCount: 7,
      totalLines,
      moduleLines: totalLines - rootLineCount,
      totalDeclarations: allDeclarations.length,
      totalTheorems,
      totalDefs,
      totalInductives,
      totalStructures,
      distinctCanonsReferenced: uniqueCanonNumbers.size,
      staticSafety,
    },
    verification,
    catalog,
    easternCatalog,
    authenticInterpretationsComplete,
    smtReport,
    latinCorpus,
    crossrefAuditReport,
    vocareReport,
    multibookReport,
    cceoDeepReport,
    blindV2Report,
    amendmentDossier,
    modalityAuditReport,
    particularLawReport,
    leanSmtExportReport,
    noveltyStressReport,
    nonpenalBlindReport,
    consecratedProcessualReport,
    finalBooksAuditReport,
    citationGraphReport,
    dossierCertificateBridge,
    modules: modules.map(({ declarations, ...rest }) => ({
      ...rest,
      declarationCount: declarations.length,
    })),
    declarations: allDeclarations,
    caseStudies,
  }

  fs.mkdirSync(path.dirname(OUTPUT_PATH), { recursive: true })
  fs.writeFileSync(OUTPUT_PATH, JSON.stringify(payload, null, 2), 'utf8')

  console.log(
    `[extract-canon-data] Extracted ${modules.length} modules (+1 root = ${modules.length + 1} files), ${totalLines} lines, ${totalTheorems} theorems, ${allDeclarations.length} decls, ${caseStudies.length} case studies, ${catalog?.totals.totalCanons ?? 0} CIC + ${easternCatalog?.totals.totalCanons ?? 0} CCEO = ${(catalog?.totals.totalCanons ?? 0) + (easternCatalog?.totals.totalCanons ?? 0)} canons, ${authenticInterpretationsComplete?.totals.totalInstruments ?? 0} official AIs, ${amendmentDossier?.summary?.total_legislative_proposals ?? 0} dossier proposals (${dossierCertificateBridge?.entries?.length ?? 0}/30 cert bridge) -> ${path.relative(WEB_DIR, OUTPUT_PATH)}`
  )
  if (latinCorpusSummary) {
    console.log(
      `[extract-canon-data] Emitted full verbatim Latin corpus (${latinCorpusSummary.cicTotal} CIC [${latinCorpusSummary.cicStrictInvalidity} c.10] + ${latinCorpusSummary.cceoTotal} CCEO [${latinCorpusSummary.cceoStrictInvalidity} c.1495] = ${latinCorpusSummary.cicTotal + latinCorpusSummary.cceoTotal} canons) -> ${path.relative(WEB_DIR, LATIN_CORPUS_OUT_PATH)}`
    )
  }
}

function parseDossierCertificateBridgeFile(filePath) {
  if (!fs.existsSync(filePath)) return null
  const text = fs.readFileSync(filePath, 'utf8')
  const blockPat = /\{\s*proposalNumber\s*:=\s*(\d+)\s+proposalId\s*:=\s*"([^"]+)"\s+tier\s*:=\s*\.([A-Za-z0-9_]+)\s+targetCanons\s*:=\s*"([^"]+)"\s+leanRepairTheorem\s*:=\s*"([^"]+)"[\s\S]*?smtSatQueryId\s*:=\s*"([^"]+)"\s+smtUnsatQueryId\s*:=\s*"([^"]+)"\s*\}/g
  const entries = []
  for (const m of text.matchAll(blockPat)) {
    entries.push({
      proposalNumber: parseInt(m[1], 10),
      proposalId: m[2],
      tier: m[3],
      targetCanons: m[4],
      leanRepairTheorem: m[5],
      smtSatQueryId: m[6],
      smtUnsatQueryId: m[7],
    })
  }
  entries.sort((a, b) => a.proposalNumber - b.proposalNumber)
  if (entries.length !== 30) {
    throw new Error(`Expected 30 entries in DossierCertificateBridge.lean, parsed ${entries.length}`)
  }
  return {
    module: 'CanonLaw.DossierCertificateBridge',
    totalEntries: entries.length,
    entries,
  }
}

function decodeHtmlEntities(s) {
  const named = {
    nbsp: ' ',
    amp: '&',
    lt: '<',
    gt: '>',
    quot: '"',
    apos: "'",
    rsquo: '’',
    lsquo: '‘',
    rdquo: '”',
    ldquo: '“',
    ndash: '–',
    mdash: '—',
    sect: '§',
    deg: '°',
    ordm: 'º',
    laquo: '«',
    raquo: '»',
    agrave: 'à',
    aacute: 'á',
    egrave: 'è',
    eacute: 'é',
    igrave: 'ì',
    iacute: 'í',
    ograve: 'ò',
    oacute: 'ó',
    ugrave: 'ù',
    uacute: 'ú',
    aelig: 'æ',
    AElig: 'Æ',
    oelig: 'œ',
    OElig: 'Œ',
    ccedil: 'ç',
    uuml: 'ü',
    ouml: 'ö',
    auml: 'ä',
  }
  return s.replace(/&(#x?[0-9a-fA-F]+|[a-zA-Z]+);/g, (full, ent) => {
    if (ent.startsWith('#x') || ent.startsWith('#X')) {
      const cp = parseInt(ent.slice(2), 16)
      return Number.isFinite(cp) ? String.fromCodePoint(cp) : full
    }
    if (ent.startsWith('#')) {
      const cp = parseInt(ent.slice(1), 10)
      return Number.isFinite(cp) ? String.fromCodePoint(cp) : full
    }
    return Object.prototype.hasOwnProperty.call(named, ent) ? named[ent] : full
  })
}

function htmlToCorpusText(raw) {
  let s = raw
  s = s.replace(/<(script|style)[^>]*>[\s\S]*?<\/\1>/gi, ' ')
  s = s.replace(/<sup>\s*[o°º]\s*<\/sup>/gi, '°')
  s = s.replace(/<sup[^>]*>[\s\S]*?<\/sup>/gi, ' ')
  s = s.replace(/<a[^>]*href="#_ftn[^"]*"[^>]*>[\s\S]*?<\/a>/gi, ' ')
  const ftnIdx = s.search(/<div[^>]+id=["']?ftn1["']?|<a[^>]+name=["']?_ftn1["']?/i)
  if (ftnIdx !== -1) s = s.slice(0, ftnIdx)
  s = s.replace(/<br\s*\/?>/gi, '\n')
  s = s.replace(/<\/(p|div|li|tr|h\d)>/gi, '\n')
  s = s.replace(/<[^>]+>/g, ' ')
  return decodeHtmlEntities(s).replace(/\u00a0/g, ' ')
}

function parseCorpusHtmlFiles(files, expectedMax) {
  const canons = {}
  const pat = /\bCan[.:]\s*(\d{1,4})\s*(?:[a-z]\s*)?(?:[:.—–-]+|(?=\s*§))/g
  for (const fname of files) {
    const fp = path.join(CORPUS_DATA_DIR, fname)
    if (!fs.existsSync(fp)) continue
    let txt = htmlToCorpusText(fs.readFileSync(fp, 'utf8'))
    const appIdx = txt.search(/\n\s*\(\s*:\s*Indica che il testo|\n\s*\*\s*\*\s*\*|\(\s*cann\.\s*1671-1691\s*\)\s*cf:/i)
    if (appIdx !== -1) txt = txt.slice(0, appIdx)
    const valid = []
    let lastNum = 0
    for (const m of txt.matchAll(pat)) {
      const n = parseInt(m[1], 10)
      if (n >= 1 && n <= expectedMax && n > lastNum && (lastNum === 0 || n <= lastNum + 5)) {
        valid.push({ n, start: m.index, end: m.index + m[0].length })
        lastNum = n
      }
    }
    for (let i = 0; i < valid.length; i++) {
      const { n, end } = valid[i]
      const nextStart = i + 1 < valid.length ? valid[i + 1].start : txt.length
      const slice = txt.slice(end, nextStart)
      const bodyRaw = slice.split(/\n\s*(?:LIBER|PARS|SECTIO|TITULUS|CAPUT|ART\.|ARTICULUS)\s+[IVXLCDM0-9]+/)[0]
      canons[n] = bodyRaw.replace(/\s+/g, ' ').trim()
    }
  }
  return canons
}

function parseMitisEtMisericorsOverlay() {
  const fp = path.join(CORPUS_DATA_DIR, 'mp_2015_mitis_et_misericors_la.html')
  if (!fs.existsSync(fp)) return {}
  const txt = htmlToCorpusText(fs.readFileSync(fp, 'utf8'))
  const sIdx = txt.indexOf('Can. 1357')
  const eIdx = txt.indexOf('Ratio procedendi', sIdx)
  if (sIdx === -1 || eIdx === -1) return {}
  const sub = txt.slice(sIdx, eIdx)
  const pat = /\bCan\.\s*(\d{4})\s*(?:[.:—–-]+|(?=\s*§))/g
  const ms = [...sub.matchAll(pat)]
  const norm = {}
  for (let i = 0; i < ms.length; i++) {
    const n = parseInt(ms[i][1], 10)
    const s = ms[i].index + ms[i][0].length
    const e = i + 1 < ms.length ? ms[i + 1].index : sub.length
    const bodyRaw = sub.slice(s, e).split(/\n\s*Art\.\s+\d+/)[0]
    norm[n] = bodyRaw.replace(/\s+/g, ' ').trim()
  }
  return norm
}

const STRICT_INVALIDITY_PATTERNS = [
  /\binvalid[a-z]*\b/i,
  /\birrit[a-z]*\b/i,
  /\bad\s+(?:[a-z]+\s+)?validitatem\b|\bad\s+valid(?:e|am|um|as|os)\b|\but\s+[^.;:]{0,65}?(?:\bvalide\b|\bvalid[a-z]+\s+sit\b)|\but\s+(?:(?:autem|vero|tamen|insuper|etiam|porro)\s+)?valea(?:t|nt)\b|\but\s+(?:[a-z]+\s+){0,3}[a-z]+(?<!re)(?<!ri)(?<!qui)(?<!frui)(?<!uti)(?<!loqui)(?<!sse)\s+valea(?:t|nt)\b/i,
  /\bsub\s+poena\s+nullitatis\b/i,
  /\bnullitat[a-z]*\b/i,
  /\b(?:ipso\s+(?:iure|facto)\s+)?null(?:us|a|um|i|ae|o)\b(?=\s+(?:est|sunt|sit|sint|esse|habend|matrimoni|actu|decret|sententi|suffragi|electi|postulati|valet|reddit))|\b(?:actu[ms]?|decret[a-z]*|sententi[a-z]*|matrimoni[a-z]*|electi[a-z]*|postulati[a-z]*|suffragi[a-z]*|provisi[a-z]*|dispensati[a-z]*|concessi[a-z]*|collatio|alienati[a-z]*|votu[ms]?|pactu[ms]?|renuntiati[a-z]*|translatio|amoti[a-z]*|dimissi[a-z]*)\s+(?:[\w,]+\s+){0,4}?(?:ipso\s+(?:iure|facto)\s+)?null(?:us|a|um|i|ae)\b|\bnull(?:us|a|um|i|ae)\s+(?:est|sunt|sit|sint|esse|habetur|habentur)\b|\bnullius\s+momenti\b/i,
  /\binhabil[a-z]*\b/i,
  /\bincapac[a-z]*\b/i,
  /\bvalide\b[^.;:]{0,80}\b(?:non\s+potest|non\s+possunt|nequit|nequeunt|non\s+valet|non\s+valent)\b|\b(?:non\s+potest|non\s+possunt|nequit|nequeunt|nec\s+[^.;:]{0,30}?possunt|nemini)\b[^.;:]{0,50}\bvalide\b|\bvalide\b[^.;:]{0,70}\b(?:tantum(?:modo)?|dumtaxat|solu[ms]|soli|solummodo|nonnisi|nisi)\b|\b(?:tantum(?:modo)?|dumtaxat|solu[ms]|soli|solummodo|nonnisi)\b[^.;:]{0,55}\bvalide\b|\bnon\s+valet\b|\bnon\s+valent\b|\bvalere\s+non\s+potest\b/i,
  /\bdirim(?:it|unt|ens|ent[a-z]*)\b/i,
]

function extractPointCrossRefs(body, selfNum, maxCanon) {
  const out = new Set()
  const hdrPat = /\b(?:cann?\.|canon(?:is|i|em|e|es|um|ibus))\s*(?=\d)/gi
  const tokPat = /\s*(?:§§\s*\d{1,2}\s*[-–—]\s*\d{1,2}|§§\s*\d{1,2}\s*(?:et|,)\s*\d{1,2}|§\s*\d{1,2}|nn?\.\s*\d{1,2}[°ºo]?\s*[-–—]\s*\d{1,2}[°ºo]?|nn\.\s*\d{1,2}[°ºo]?\s*(?:et|,)\s*\d{1,2}[°ºo]?|nn?\.\s*\d{1,2}[°ºo]?|(?<r1>\d{1,4})\s*[-–—]\s*(?<r2>\d{1,4})|(?<num>\d{1,4})|(?:,|et\b|ac\b|vel\b|atque\b))/iy
  for (const m of body.matchAll(hdrPat)) {
    let pos = m.index + m[0].length
    while (pos < body.length && pos - m.index < 160) {
      tokPat.lastIndex = pos
      const tm = tokPat.exec(body)
      if (!tm || tokPat.lastIndex === pos) break
      pos = tokPat.lastIndex
      if (tm.groups?.r1 && tm.groups?.r2) {
        const a = parseInt(tm.groups.r1, 10)
        const b = parseInt(tm.groups.r2, 10)
        if (a >= 1 && a <= b && b <= maxCanon && b - a <= 200) {
          for (let t = a; t <= b; t++) {
            if (t !== selfNum) out.add(t)
          }
        }
      } else if (tm.groups?.num) {
        const t = parseInt(tm.groups.num, 10)
        if (t >= 1 && t <= maxCanon && t !== selfNum) out.add(t)
      }
    }
  }
  return [...out].sort((a, b) => a - b)
}

function buildCodeLatinMap(rawMap, maxCanon) {
  const incMap = new Map()
  const result = {}
  let strictCount = 0
  for (let n = 1; n <= maxCanon; n++) {
    const t = rawMap[n] ?? ''
    const inv = STRICT_INVALIDITY_PATTERNS.some((re) => re.test(t))
    if (inv) strictCount++
    const out = extractPointCrossRefs(t, n, maxCanon)
    for (const target of out) {
      if (!incMap.has(target)) incMap.set(target, [])
      incMap.get(target).push(n)
    }
    result[String(n)] = { t, inv, out, inc: [] }
  }
  for (const [target, list] of incMap.entries()) {
    const entry = result[String(target)]
    if (entry) entry.inc = list.sort((a, b) => a - b)
  }
  return { map: result, strictCount }
}

function buildFullLatinCorpusAsset() {
  if (!fs.existsSync(CORPUS_DATA_DIR)) return null
  const cicFiles = [
    'cic_liberI_la.html',
    'cic_liberII_la.html',
    'cic_liberIII_la.html',
    'cic_liberIV_la.html',
    'cic_liberV_la.html',
    'cic_liberVI_la.html',
    'cic_liberVII_la.html',
  ]
  const cceoFiles = ['cceo_part1_la.html', 'cceo_part2_la.html', 'cceo_part3_la.html']
  const cicRaw = parseCorpusHtmlFiles(cicFiles, 1752)
  const cceoRaw = parseCorpusHtmlFiles(cceoFiles, 1546)
  Object.assign(cceoRaw, parseMitisEtMisericorsOverlay())

  const cicBuilt = buildCodeLatinMap(cicRaw, 1752)
  const cceoBuilt = buildCodeLatinMap(cceoRaw, 1546)

  const asset = {
    generatedAt: new Date().toISOString(),
    cicTotal: Object.keys(cicRaw).length,
    cceoTotal: Object.keys(cceoRaw).length,
    cicStrictInvalidity: cicBuilt.strictCount,
    cceoStrictInvalidity: cceoBuilt.strictCount,
    cceoOverlay: '2015 Mitis et Misericors Iesus (CCEO cc. 1357–1377)',
    cic: cicBuilt.map,
    cceo: cceoBuilt.map,
  }
  fs.mkdirSync(path.dirname(LATIN_CORPUS_OUT_PATH), { recursive: true })
  fs.writeFileSync(LATIN_CORPUS_OUT_PATH, JSON.stringify(asset), 'utf8')
  return {
    cicTotal: asset.cicTotal,
    cceoTotal: asset.cceoTotal,
    cicStrictInvalidity: asset.cicStrictInvalidity,
    cceoStrictInvalidity: asset.cceoStrictInvalidity,
  }
}

main()
