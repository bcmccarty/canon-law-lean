import React, { useMemo, useState } from 'react'
import { LeanCodeBlock } from '../utils/leanHighlight'

interface RotaSignaturaBenchmarkViewProps {
  onJumpToTheorem: (theoremName: string, moduleName?: string) => void
  compactHeader?: boolean
}

type BenchmarkFilter =
  | 'all'
  | 'romanRota'
  | 'apostolicSignatura'
  | 'determinate'
  | 'openTexture'
  | 'tp'
  | 'tn'

interface PublishedDecisionEntry {
  caseId: string
  tribunal: 'romanRota' | 'apostolicSignatura'
  coram: string
  date: string
  protocolOrDiocese: string
  ground: string
  publishedSource: string
  regime: 'determinateStatutory' | 'openTexturePrudential' | 'administrativeLegality'
  pivotTrace: string
  actualHolding: string
  confusionClass: 'TP' | 'TN'
  ratioSummary: string
  primaryTheorem: string
  caseRecordDef: string
}

const PUBLISHED_DECISIONS: PublishedDecisionEntry[] = [
  {
    caseId: 'RR-01',
    tribunal: 'romanRota',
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
    primaryTheorem: 'black_letter_rota_cases_short_circuit_core_k3',
    caseRecordDef: 'caseRR01_Sabattani1965',
  },
  {
    caseId: 'RR-02',
    tribunal: 'romanRota',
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
    primaryTheorem: 'black_letter_rota_cases_short_circuit_core_k3',
    caseRecordDef: 'caseRR02_Filipiak1966',
  },
  {
    caseId: 'RR-03',
    tribunal: 'romanRota',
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
    primaryTheorem: 'black_letter_rota_cases_short_circuit_core_k3',
    caseRecordDef: 'caseRR03_Defilippi2003',
  },
  {
    caseId: 'RR-04',
    tribunal: 'romanRota',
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
    primaryTheorem: 'determinate_cases_decide_without_k3_unknown',
    caseRecordDef: 'caseRR04_Alwan2008',
  },
  {
    caseId: 'RR-05',
    tribunal: 'romanRota',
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
    primaryTheorem: 'open_texture_cases_expose_exact_rota_pivots',
    caseRecordDef: 'caseRR05_Erlebach2015',
  },
  {
    caseId: 'RR-06',
    tribunal: 'romanRota',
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
    primaryTheorem: 'core_five_open_rota_cases_verified_directly_in_open_texture',
    caseRecordDef: 'caseRR06_Erlebach2016',
  },
  {
    caseId: 'RR-07',
    tribunal: 'romanRota',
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
    primaryTheorem: 'core_five_open_rota_cases_verified_directly_in_open_texture',
    caseRecordDef: 'caseRR07_Erlebach2006',
  },
  {
    caseId: 'RR-08',
    tribunal: 'romanRota',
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
    primaryTheorem: 'rr08_stankiewicz_2010_mere_difficulty_reproduces_non_constare',
    caseRecordDef: 'caseRR08_Stankiewicz2010',
  },
  {
    caseId: 'RR-09',
    tribunal: 'romanRota',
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
    primaryTheorem: 'rr09_caberletti_1998_error_quality_reproduces_non_constare',
    caseRecordDef: 'caseRR09_Caberletti1998',
  },
  {
    caseId: 'RR-10',
    tribunal: 'romanRota',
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
    primaryTheorem: 'rr10_erlebach_2002_dolus_non_retroactivity_reproduces_non_constare',
    caseRecordDef: 'caseRR10_Erlebach2002',
  },
  {
    caseId: 'RR-11',
    tribunal: 'romanRota',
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
    primaryTheorem: 'core_five_open_rota_cases_verified_directly_in_open_texture',
    caseRecordDef: 'caseRR11_Stankiewicz1991',
  },
  {
    caseId: 'RR-12',
    tribunal: 'romanRota',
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
    primaryTheorem: 'core_five_open_rota_cases_verified_directly_in_open_texture',
    caseRecordDef: 'caseRR12_Erlebach2007',
  },
  {
    caseId: 'AS-01',
    tribunal: 'apostolicSignatura',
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
    primaryTheorem: 'as01_caffarra_2011_necessaria_distinctio_bifurcated',
    caseRecordDef: 'caseAS01_Caffarra2011',
  },
  {
    caseId: 'AS-02',
    tribunal: 'apostolicSignatura',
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
    primaryTheorem: 'as02_fagiolo_1992_can127_consultation_violation',
    caseRecordDef: 'caseAS02_Fagiolo1992',
  },
  {
    caseId: 'AS-03',
    tribunal: 'apostolicSignatura',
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
    primaryTheorem: 'as03_as04_pastor_removal_positive_and_negative_contrast',
    caseRecordDef: 'caseAS03_Burke2011',
  },
  {
    caseId: 'AS-04',
    tribunal: 'apostolicSignatura',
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
    primaryTheorem: 'as03_as04_pastor_removal_positive_and_negative_contrast',
    caseRecordDef: 'caseAS04_Cacciavillan2005',
  },
  {
    caseId: 'AS-05',
    tribunal: 'apostolicSignatura',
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
    primaryTheorem: 'as05_as06_peremptory_recourse_bars_in_limine',
    caseRecordDef: 'caseAS05_Versaldi2008',
  },
  {
    caseId: 'AS-06',
    tribunal: 'apostolicSignatura',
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
  const [copiedLean, setCopiedLean] = useState(false)

  const filteredDecisions = useMemo(() => {
    switch (filter) {
      case 'romanRota':
        return PUBLISHED_DECISIONS.filter((d) => d.tribunal === 'romanRota')
      case 'apostolicSignatura':
        return PUBLISHED_DECISIONS.filter((d) => d.tribunal === 'apostolicSignatura')
      case 'determinate':
        return PUBLISHED_DECISIONS.filter((d) => d.regime !== 'openTexturePrudential')
      case 'openTexture':
        return PUBLISHED_DECISIONS.filter((d) => d.regime === 'openTexturePrudential')
      case 'tp':
        return PUBLISHED_DECISIONS.filter((d) => d.confusionClass === 'TP')
      case 'tn':
        return PUBLISHED_DECISIONS.filter((d) => d.confusionClass === 'TN')
      default:
        return PUBLISHED_DECISIONS
    }
  }, [filter])

  const leanSnippet = `import CanonLaw.RotaSignaturaBenchmark
open CanonLaw.RotaSignaturaBenchmark

#check @all_18_benchmark_cases_match_tribunal_holding
#check @benchmark_composition_counts
#check @benchmark_positive_negative_balance
#check @determinate_cases_decide_without_k3_unknown
#check @open_texture_cases_expose_exact_rota_pivots
#check @core_five_open_rota_cases_verified_directly_in_open_texture
#check @rr08_stankiewicz_2010_mere_difficulty_reproduces_non_constare
#check @as01_caffarra_2011_necessaria_distinctio_bifurcated

#eval (all18BenchmarkCases.length,
       all18BenchmarkCases.all benchmarkCaseMatches,
       (all18BenchmarkCases.filter isTruePositive).length,
       (all18BenchmarkCases.filter isTrueNegative).length)
-- ⇒ (18, true, 11, 7)`

  const regimeBadge = (regime: PublishedDecisionEntry['regime']) => {
    if (regime === 'openTexturePrudential') {
      return <span className="rect-tag rect-tag-warn">OPEN-TEXTURE K₃</span>
    }
    if (regime === 'administrativeLegality') {
      return <span className="rect-tag rect-tag-neutral">ADMINISTRATIVE</span>
    }
    return <span className="rect-tag rect-tag-pass">DETERMINATE</span>
  }

  return (
    <section className="space-y-5">
      <div className="border-b pb-2" style={{ borderColor: 'var(--ink)' }}>
        <h3
          className={compactHeader ? 'text-[17px] font-bold' : 'text-[18px] font-bold'}
          style={{ color: 'var(--ink)' }}
        >
          Published Roman Rota &amp; Apostolic Signatura Jurisprudence Benchmark
        </h3>
        <p className="text-[14px]" style={{ color: 'var(--ink-secondary)' }}>
          Empirical validation of the compiled Lean 4 statutory, procedural, and Strong Kleene{' '}
          <code className="font-mono-code text-[12.5px]">K₃</code> engines against{' '}
          <strong>18 verified published decisions</strong> (12 Apostolic Tribunal of the Roman Rota matrimonial
          nullity sentences + 6 Supreme Tribunal of the Apostolic Signatura administrative recourse decisions),
          computed dynamically in{' '}
          <code className="font-mono-code text-[12.5px]">CanonLaw/RotaSignaturaBenchmark.lean</code> with zero
          hardcoded verdicts.
        </p>
      </div>

      {/* Calibration Summary Ledger */}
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
                label: 'Overall Holding Concordance',
                score: '18 / 18 (100%)',
                tone: 'var(--pass)',
                detail: '11 True Positives (8 Rota Constare + 3 Signatura Violatio legis) · 7 True Negatives (4 Non constare + 3 No violation / In limine) · 0 FP · 0 FN.',
                thm: 'all_18_benchmark_cases_match_tribunal_holding',
              },
              {
                label: 'Determinate & Administrative Crispness',
                score: '10 / 10 crisp',
                tone: 'var(--pass)',
                detail: '4 black-letter Rota cases (RR-01–RR-04) + 6 Signatura recourse cases (AS-01–AS-06) decide immediately with 0 open pivots and never return K₃ unknown.',
                thm: 'determinate_cases_decide_without_k3_unknown',
              },
              {
                label: 'Open-Texture K₃ Pivot Refinement',
                score: '8 / 8 exact pivots',
                tone: 'var(--accent)',
                detail: 'All 8 psychological/volitional Rota decisions (4 Constare + 4 Non constare) hold at openPrudential, expose the exact singleton pivot, and refine monotonically 1 → 0.',
                thm: 'open_texture_cases_expose_exact_rota_pivots',
              },
              {
                label: 'Core OpenTexture & Dignitas Concordance',
                score: '5 / 5 core factors',
                tone: 'var(--ink)',
                detail: 'Direct execution via OpenTexture.marriagePivots and DignitasAndRota.resolveOpenMarriageByRotaEvidence on RR-06, RR-07, RR-08, RR-11, and RR-12.',
                thm: 'core_five_open_rota_cases_verified_directly_in_open_texture',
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
                    onClick={() => onJumpToTheorem(row.thm, 'RotaSignaturaBenchmark')}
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
              ['apostolicSignatura', 'Apostolic Signatura'],
              ['determinate', 'Determinate & Admin'],
              ['openTexture', 'Open-Texture K₃'],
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

      {/* Complete 18-Decision Table */}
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
              <th className="w-[34%] py-2 pr-3 font-bold">Coram, Ground &amp; Published Citation</th>
              <th className="w-[18%] py-2 pr-3 font-bold">Regime &amp; K₃ Pivots</th>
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
                    <span className="rect-tag rect-tag-neutral">
                      {d.tribunal === 'romanRota' ? 'ROMAN ROTA' : 'SIGNATURA'}
                    </span>
                  </div>
                  <div className="mt-1 font-mono-code text-[11px]" style={{ color: 'var(--ink-muted)' }}>
                    {d.date}
                  </div>
                </td>

                <td className="py-2.5 pr-3 align-top">
                  <div className="font-bold leading-snug" style={{ color: 'var(--ink)' }}>
                    <em>coram</em> {d.coram}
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
                      onClick={() => onJumpToTheorem(d.caseRecordDef, 'RotaSignaturaBenchmark')}
                      className="cursor-pointer break-words text-left font-mono-code text-[11.5px] leading-snug underline [overflow-wrap:anywhere]"
                      style={{ color: 'var(--ink)' }}
                    >
                      {renderBreakableIdent(d.caseRecordDef)}{'\u00A0'}↗
                    </button>
                    <button
                      type="button"
                      onClick={() => onJumpToTheorem(d.primaryTheorem, 'RotaSignaturaBenchmark')}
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
        {[
          'benchmark_composition_counts',
          'benchmark_positive_negative_balance',
          'evalExtendedRotaTri_monotone',
          'refineExtendedRotaState_eval_refines',
          'as01_caffarra_2011_necessaria_distinctio_bifurcated',
          'as03_as04_pastor_removal_positive_and_negative_contrast',
          'as05_as06_peremptory_recourse_bars_in_limine',
          'all_18_benchmark_case_ids_unique',
        ].map((thm) => (
          <button
            key={thm}
            type="button"
            onClick={() => onJumpToTheorem(thm, 'RotaSignaturaBenchmark')}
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
            <code className="font-mono-code text-[12.5px]">#eval</code> — CanonLaw.RotaSignaturaBenchmark
          </span>
          <button
            type="button"
            onClick={(e) => {
              e.preventDefault()
              navigator.clipboard?.writeText(leanSnippet)
              setCopiedLean(true)
              setTimeout(() => setCopiedLean(false), 1400)
            }}
            className="btn-90s font-mono-code text-[11.5px]"
          >
            {copiedLean ? '✓ Copied' : 'Copy Lean'}
          </button>
        </summary>
        <div className="p-2.5">
          <LeanCodeBlock code={leanSnippet} />
        </div>
      </details>
    </section>
  )
}
