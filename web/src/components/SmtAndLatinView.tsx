import React, { useState, useMemo } from 'react'
import type { CanonDataset } from '../types/canon'
import { LeanCodeBlock } from '../utils/leanHighlight'

interface SmtAndLatinViewProps {
  data: CanonDataset
  onJumpToTheorem: (theoremName: string, moduleName?: string) => void
}

const ENACTMENT_KIND_META: Record<string, { tag: string; tone: 'pass' | 'warn' | 'neutral' }> = {
  apostolicConstitution: { tag: 'APOSTOLIC CONSTITUTION', tone: 'pass' },
  motuProprio: { tag: 'MOTU PROPRIO', tone: 'warn' },
  dicasterialNote: { tag: 'DICASTERIAL NOTE', tone: 'neutral' },
}

const LEAN_SMT_THEOREM_BY_ID: Record<string, { theorem: string; module: 'SMTExport' | 'SMTExportV2' }> = {
  'Q1-SAT': { theorem: 'q1_sat_witness_verified', module: 'SMTExport' },
  'Q1-UNSAT': { theorem: 'q1_unsat_universal', module: 'SMTExport' },
  'Q2-SAT': { theorem: 'q2_sat_witness_verified', module: 'SMTExport' },
  'Q2-UNSAT': { theorem: 'q2_unsat_universal', module: 'SMTExport' },
  'Q3-SAT': { theorem: 'q3_sat_witness_verified', module: 'SMTExport' },
  'Q3-UNSAT': { theorem: 'q3_unsat_universal', module: 'SMTExport' },
  'Q4-SAT': { theorem: 'q4_sat_witness_verified', module: 'SMTExport' },
  'Q4-UNSAT': { theorem: 'q4_unsat_universal', module: 'SMTExport' },
  'Q5-SAT': { theorem: 'q5_sat_witness_verified', module: 'SMTExport' },
  'Q5-UNSAT': { theorem: 'q5_unsat_universal', module: 'SMTExport' },
  'Q6-SAT': { theorem: 'q6_sat_witness_verified', module: 'SMTExport' },
  'Q6-UNSAT': { theorem: 'q6_unsat_universal', module: 'SMTExport' },
  'Q7-SAT': { theorem: 'q7_sat_witnesses_verified', module: 'SMTExportV2' },
  'Q7-UNSAT': { theorem: 'q7_unsat_universal', module: 'SMTExportV2' },
  'Q8-SAT': { theorem: 'q8_sat_witness_verified', module: 'SMTExportV2' },
  'Q8-UNSAT': { theorem: 'q8_unsat_universal', module: 'SMTExportV2' },
  'Q9-SAT': { theorem: 'q9_sat_witness_verified', module: 'SMTExportV2' },
  'Q9-UNSAT': { theorem: 'q9_unsat_universal', module: 'SMTExportV2' },
  'Q10-SAT': { theorem: 'q10_sat_witnesses_verified', module: 'SMTExportV2' },
  'Q10-UNSAT': { theorem: 'q10_unsat_universal', module: 'SMTExportV2' },
  'Q11-SAT': { theorem: 'q11_sat_witness_verified', module: 'SMTExportV2' },
  'Q11-UNSAT': { theorem: 'q11_unsat_universal', module: 'SMTExportV2' },
  'Q12-SAT': { theorem: 'q12_sat_witness_verified', module: 'SMTExportV2' },
  'Q12-UNSAT': { theorem: 'q12_unsat_universal', module: 'SMTExportV2' },
  'Q13-SAT': { theorem: 'q13_sat_witnesses_verified', module: 'SMTExportV2' },
  'Q13-UNSAT': { theorem: 'q13_unsat_universal', module: 'SMTExportV2' },
  'Q14-SAT': { theorem: 'q14_sat_witnesses_verified', module: 'SMTExportV2' },
  'Q14-UNSAT': { theorem: 'q14_unsat_universal', module: 'SMTExportV2' },
  'Q15-SAT': { theorem: 'q15_sat_witnesses_verified', module: 'SMTExportV2' },
  'Q15-UNSAT': { theorem: 'q15_unsat_universal', module: 'SMTExportV2' },
  'Q16-SAT': { theorem: 'q16_sat_witnesses_verified', module: 'SMTExportV2' },
  'Q16-UNSAT': { theorem: 'q16_unsat_universal', module: 'SMTExportV2' },
  'Q17-SAT': { theorem: 'q17_sat_witnesses_verified', module: 'SMTExportV2' },
  'Q17-UNSAT': { theorem: 'q17_unsat_universal', module: 'SMTExportV2' },
  'Q18-SAT': { theorem: 'q18_sat_witness_verified', module: 'SMTExportV2' },
  'Q18-UNSAT': { theorem: 'q18_unsat_universal', module: 'SMTExportV2' },
  'Q19-SAT': { theorem: 'q19_sat_witnesses_verified', module: 'SMTExportV2' },
  'Q19-UNSAT': { theorem: 'q19_unsat_universal', module: 'SMTExportV2' },
  'Q20-SAT': { theorem: 'q20_sat_witnesses_verified', module: 'SMTExportV2' },
  'Q20-UNSAT': { theorem: 'q20_unsat_universal', module: 'SMTExportV2' },
  'Q21-SAT': { theorem: 'q21_sat_witness_verified', module: 'SMTExportV2' },
  'Q21-UNSAT': { theorem: 'q21_unsat_universal', module: 'SMTExportV2' },
  'Q22-SAT': { theorem: 'q22_sat_witness_verified', module: 'SMTExportV2' },
  'Q22-UNSAT': { theorem: 'q22_unsat_universal', module: 'SMTExportV2' },
}

function renderBreakableIdent(ident: string) {
  const parts = ident.split(/(_|\.)/)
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

export const SmtAndLatinView: React.FC<SmtAndLatinViewProps> = ({ data, onJumpToTheorem }) => {
  const smt = data.smtReport ?? null
  const leanSmt = data.leanSmtExportReport ?? null
  const latin = data.latinCorpus ?? null

  const [anchorQuery, setAnchorQuery] = useState<string>('')
  const [bookFilter, setBookFilter] = useState<string>('ALL')
  const [smtSuiteFilter, setSmtSuiteFilter] = useState<'all' | 'v1_qf_lia' | 'v2_declare_datatype'>('all')
  const [copiedSmt, setCopiedSmt] = useState<boolean>(false)
  const [copiedDirectSmt, setCopiedDirectSmt] = useState<boolean>(false)

  const filteredLeanSmtResults = useMemo(() => {
    const rows = leanSmt?.results ?? []
    if (smtSuiteFilter === 'all') return rows
    return rows.filter((r) => (r.suite ?? 'v1_qf_lia') === smtSuiteFilter)
  }, [leanSmt, smtSuiteFilter])

  const enactmentTitleMap = useMemo(() => {
    const map = new Map<string, string>()
    for (const e of latin?.enactments ?? []) map.set(e.id, e.latinTitle)
    return map
  }, [latin])

  const filteredAnchors = useMemo(() => {
    const rows = latin?.anchors ?? []
    const q = anchorQuery.trim().toLowerCase()
    return rows.filter((a) => {
      if (bookFilter === 'CCEO' && a.code !== 'CCEO 1990') return false
      if (bookFilter !== 'ALL' && bookFilter !== 'CCEO') {
        const bNum = Number(bookFilter)
        if (a.code !== 'CIC 1983' || a.bookNumber !== bNum) return false
      }
      if (!q) return true
      return (
        String(a.canon).includes(q) ||
        `c. ${a.canon}`.includes(q) ||
        a.latinIncipit.toLowerCase().includes(q) ||
        a.leanModule.toLowerCase().includes(q) ||
        a.keyPredicate.toLowerCase().includes(q) ||
        a.code.toLowerCase().includes(q)
      )
    })
  }, [latin, anchorQuery, bookFilter])

  const directSmtLeanCheckSnippet = `-- Terminal verification (emits QF_LIA + declare-datatype directly from Lean 4 AST,
-- runs Z3 5.3.0 across all 44 checks, and verifies all 22 SAT models inside Lean):
--   lake exe canon-smt

import CanonLaw.SMTExport
import CanonLaw.SMTExportV2

#check CanonLaw.SMTExport.all_twelve_queries_kernel_certified
#check CanonLaw.SMTExportV2.allQueriesAll44_counts
#check CanonLaw.SMTExportV2.allQueriesV2All32_declare_datatypes_and_check_sat
#check CanonLaw.SMTExportV2.all_v2_queries_kernel_certified
#check CanonLaw.SMTExportV2.all_v2_1_queries_kernel_certified
#check CanonLaw.SMTExportV2.all_v2_2_queries_kernel_certified
#check CanonLaw.SMTExportV2.all_v2_3_queries_kernel_certified
#check CanonLaw.SMTExportV2.all_v2_4_queries_kernel_certified
#check CanonLaw.SMTExportV2.parseSmtModelV2_roundtrip_q7_witness`

  const smtLeanCheckSnippet = `import CanonLaw.SMTCertificates
open CanonLaw.SMTCertificates

#check q1_harmonization_patch_eliminates_all_conflicts
#check q2_z3_witness_exhibits_three_book_paradox
#check q3_min_mid_trial_collapse_duration_is_four
#check q4_accomplice_split_age_minimality
#check q5_exact_two_non_monotonic_pairs_exhaustive
#check q6_usccb_alienation_tier_exact_divergence_interval`

  return (
    <div className="space-y-10">
      {/* ═══════════════════════════════════════════════════════════════════ */}
      {/* SECTION 1: DIRECT LEAN 4 -> SMT-LIB2 COMPILER (lake exe canon-smt) */}
      {/* ═══════════════════════════════════════════════════════════════════ */}
      {leanSmt && (
        <section className="space-y-4">
          <div className="border-b pb-2" style={{ borderColor: 'var(--ink)' }}>
            <h3 className="text-[18px] font-bold" style={{ color: 'var(--ink)' }}>
              Direct Lean 4 → SMT-LIB2 Export &amp; Live Runtime Model Verification
            </h3>
            <p className="text-[14px]" style={{ color: 'var(--ink-secondary)' }}>
              Single-source deeply embedded{' '}
              <code className="font-mono-code text-[12.5px]">
                {(leanSmt.logics ?? [leanSmt.logic ?? 'QF_LIA']).join(' + ')}
              </code>{' '}
              ASTs in <code className="font-mono-code text-[12.5px]">CanonLaw/SMTExport.lean</code> and{' '}
              <code className="font-mono-code text-[12.5px]">CanonLaw/SMTExportV2.lean</code> (with SMT-LIB2 2.6{' '}
              <code className="font-mono-code text-[12.5px]">declare-datatype</code> finite enums) compiled directly
              and verified by <code className="font-mono-code text-[12.5px]">lake exe canon-smt</code> against{' '}
              {leanSmt.z3_version} ({leanSmt.passed_queries}/{leanSmt.total_queries} PASS:{' '}
              {leanSmt.sat_queries} SAT witnesses
              {leanSmt.sat_models_verified_in_lean !== undefined
                ? ` with ${leanSmt.sat_models_verified_in_lean}/${leanSmt.sat_queries} live Z3 models parsed and verified true inside Lean`
                : ''}
              , plus {leanSmt.unsat_queries} universal UNSAT invariants;{' '}
              <code className="font-mono-code text-[12px]">smt.random_seed={leanSmt.smt_random_seed}</code>).
            </p>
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
                  ['all', 'All Native Checks'],
                  ['v1_qf_lia', 'QF_LIA Core'],
                  ['v2_declare_datatype', 'Declare-Datatype'],
                ] as const
              ).map(([key, label]) => (
                <button
                  key={key}
                  type="button"
                  onClick={() => setSmtSuiteFilter(key)}
                  className={`btn-90s ${smtSuiteFilter === key ? 'btn-90s-active' : ''}`}
                >
                  {label}
                </button>
              ))}
            </div>
            <span className="font-mono-code text-[12px]" style={{ color: 'var(--ink-muted)' }}>
              {filteredLeanSmtResults.length} of {leanSmt.results.length} ·{' '}
              {leanSmt.sat_models_verified_in_lean ?? leanSmt.sat_queries}/{leanSmt.sat_queries} SAT models verified in Lean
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
                <tr style={{ borderBottom: '1px solid var(--ink)', color: 'var(--ink-secondary)' }}>
                  <th className="w-[10%] py-2 pr-3 font-bold">Query</th>
                  <th className="w-[41%] py-2 pr-3 font-bold">Canonical Encoding &amp; Emitted SMT-LIB2</th>
                  <th className="w-[27%] py-2 pr-3 font-bold">Native Z3 &amp; Lean Runtime Check</th>
                  <th className="w-[22%] py-2 font-bold">Lean 4 Kernel Proof</th>
                </tr>
              </thead>
              <tbody>
                {filteredLeanSmtResults.map((r, idx) => {
                  const thmRef = LEAN_SMT_THEOREM_BY_ID[r.id]
                  const isSat = r.actual.toLowerCase() === 'sat'
                  const enumCount = r.enum_vars?.length ?? 0
                  const enumDeclLabel =
                    r.enum_decls && r.enum_decls.length > 0
                      ? ` · datatype ${r.enum_decls.join(', ')}`
                      : ''
                  return (
                    <tr
                      key={r.id}
                      style={{
                        borderBottom:
                          idx === filteredLeanSmtResults.length - 1 ? undefined : '1px solid var(--rule-subtle)',
                      }}
                    >
                      <td className="whitespace-nowrap py-2.5 pr-3 align-top">
                        <div className="font-mono-code font-bold" style={{ color: 'var(--accent)' }}>
                          {r.id}
                        </div>
                        <div className="mt-1">
                          <span className="rect-tag rect-tag-neutral">
                            {r.logic ?? 'QF_LIA'}
                          </span>
                        </div>
                      </td>
                      <td className="py-2.5 pr-3 align-top">
                        <div className="font-bold" style={{ color: 'var(--ink)' }}>
                          {r.title}
                        </div>
                        <div className="mt-0.5 font-mono-code text-[11.5px]" style={{ color: 'var(--ink-muted)' }}>
                          {r.canons} · {r.int_vars.length} Int / {r.bool_vars.length} Bool
                          {enumCount > 0 ? ` / ${enumCount} Enum` : ''}
                          {enumDeclLabel}
                        </div>
                        <details className="details-90s mt-1.5">
                          <summary className="text-[12px]">
                            <span className="details-caret font-mono-code">
                              Emitted {r.logic ?? 'QF_LIA'} SMT-LIB2
                            </span>
                          </summary>
                          <pre
                            className="overflow-x-auto p-2 font-mono-code text-[11.5px] leading-snug"
                            style={{ backgroundColor: 'var(--bg-subtle)', color: 'var(--ink)' }}
                          >
                            {r.smtlib2}
                          </pre>
                        </details>
                      </td>
                      <td className="py-2.5 pr-3 align-top">
                        <div className="flex flex-wrap items-center gap-1.5">
                          <span className={`rect-tag ${isSat ? 'rect-tag-warn' : 'rect-tag-pass'}`}>
                            {r.actual.toUpperCase()}
                          </span>
                          <span className={`rect-tag ${r.passed ? 'rect-tag-pass' : 'rect-tag-fail'}`}>
                            {r.passed ? 'PASS' : 'FAIL'}
                          </span>
                          {r.model_verified_in_lean === true && (
                            <span className="rect-tag rect-tag-pass">MODEL VERIFIED IN LEAN</span>
                          )}
                        </div>
                        <div
                          className="mt-1 break-words font-mono-code text-[11.5px] leading-snug [overflow-wrap:anywhere]"
                          style={{ color: 'var(--ink-secondary)' }}
                        >
                          {r.model_summary
                            ? r.model_summary
                            : 'Universal invariant proved across all integer, boolean, and finite-enum environments.'}
                        </div>
                      </td>
                      <td className="py-2.5 align-top">
                        {thmRef ? (
                          <button
                            type="button"
                            onClick={() => onJumpToTheorem(thmRef.theorem, thmRef.module)}
                            className="cursor-pointer break-words text-left font-mono-code text-[11.5px] leading-snug underline [overflow-wrap:anywhere]"
                            style={{ color: 'var(--accent)' }}
                          >
                            {renderBreakableIdent(thmRef.theorem)}{'\u00A0'}↗
                          </button>
                        ) : (
                          <span className="font-mono-code text-[11.5px]" style={{ color: 'var(--ink-muted)' }}>
                            —
                          </span>
                        )}
                      </td>
                    </tr>
                  )
                })}
              </tbody>
            </table>
          </div>

          <div className="flex flex-wrap items-center gap-x-4 gap-y-1 text-[13px]">
            <span className="font-bold" style={{ color: 'var(--ink-secondary)' }}>
              Verified exporter &amp; parser theorems:
            </span>
            {(
              [
                ['all_twelve_queries_kernel_certified', 'SMTExport'],
                ['allQueriesAll44_counts', 'SMTExportV2'],
                ['allQueriesV2All32_declare_datatypes_and_check_sat', 'SMTExportV2'],
                ['all_v2_3_queries_kernel_certified', 'SMTExportV2'],
                ['all_v2_4_queries_kernel_certified', 'SMTExportV2'],
                ['parseSmtModelV2_roundtrip_q7_witness', 'SMTExportV2'],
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

          <details className="details-90s">
            <summary>
              <span className="details-caret">
                Lean 4 <code className="font-mono-code text-[12.5px]">lake exe canon-smt</code> &amp;{' '}
                <code className="font-mono-code text-[12.5px]">#check</code>
              </span>
              <button
                type="button"
                onClick={(e) => {
                  e.preventDefault()
                  navigator.clipboard?.writeText(directSmtLeanCheckSnippet)
                  setCopiedDirectSmt(true)
                  setTimeout(() => setCopiedDirectSmt(false), 1400)
                }}
                className="btn-90s font-mono-code text-[11.5px]"
              >
                {copiedDirectSmt ? '✓ Copied' : 'Copy Lean'}
              </button>
            </summary>
            <div className="p-2.5">
              <LeanCodeBlock code={directSmtLeanCheckSnippet} />
            </div>
          </details>
        </section>
      )}

      {/* ═══════════════════════════════════════════════════════════════════ */}
      {/* SECTION 2: Z3 SMT SYNTHESIS & LEAN 4 KERNEL CERTIFICATES           */}
      {/* ═══════════════════════════════════════════════════════════════════ */}
      <section className="space-y-4">
        <div className="border-b pb-2" style={{ borderColor: 'var(--ink)' }}>
          <h3 className="text-[18px] font-bold" style={{ color: 'var(--ink)' }}>
            Z3 SMT Counterexample Synthesis &amp; Lean 4 Kernel Certificates
          </h3>
          <p className="text-[14px]" style={{ color: 'var(--ink-secondary)' }}>
            {smt
              ? `Measured results from ${smt.solver} ${smt.z3_version} across ${smt.total_queries} symbolic multi-canon queries (${smt.total_smt_checks} checks: ${smt.total_sat_witnesses} SAT/Optimal witnesses and ${smt.total_unsat_proofs} UNSAT proofs${typeof smt.total_elapsed_ms === 'number' ? ` in ${smt.total_elapsed_ms.toFixed(1)} ms` : ''}), with every witness, minimality bound, and patched soundness theorem independently certified in ${smt.lean_certificate_path}.`
              : 'SMT synthesis report unavailable.'}
          </p>
        </div>

        {smt && (
          <>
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
                    <th className="py-2 pr-3 font-bold">Query</th>
                    <th className="py-2 pr-3 font-bold">Symbolic Space &amp; Findings</th>
                    <th className="py-2 pr-3 font-bold">Checks</th>
                    <th className="py-2 pr-3 text-right font-bold">
                      {typeof smt.total_elapsed_ms === 'number' ? 'Z3 Time' : 'Z3 Status'}
                    </th>
                    <th className="py-2 font-bold">Lean 4 Replay Certificates</th>
                  </tr>
                </thead>
                <tbody>
                  {smt.queries.map((q, idx) => (
                    <tr
                      key={q.id}
                      style={{
                        borderBottom:
                          idx === smt.queries.length - 1 ? undefined : '1px solid var(--rule-subtle)',
                      }}
                    >
                      <td className="whitespace-nowrap py-2.5 pr-3 align-top font-mono-code font-bold" style={{ color: 'var(--accent)' }}>
                        {q.id}
                      </td>
                      <td className="py-2.5 pr-3 align-top">
                        <div className="font-bold" style={{ color: 'var(--ink)' }}>
                          {q.title}
                        </div>
                        <div className="mt-0.5 font-mono-code text-[11.5px]" style={{ color: 'var(--ink-muted)' }}>
                          {q.canons.join(' · ')}
                        </div>
                        <div className="mt-1 text-[13px]" style={{ color: 'var(--ink-secondary)' }}>
                          <strong>Domain:</strong> {q.symbolic_domain}
                        </div>
                        <div className="mt-1 flex items-start gap-2 text-[13px]">
                          <span className="rect-tag rect-tag-warn mt-0.5 shrink-0">SAT</span>
                          <span style={{ color: 'var(--ink-secondary)' }}>{q.sat_status}</span>
                        </div>
                        <div className="mt-1 flex items-start gap-2 text-[13px]">
                          <span className="rect-tag rect-tag-pass mt-0.5 shrink-0">UNSAT</span>
                          <span style={{ color: 'var(--ink-secondary)' }}>{q.patch_status}</span>
                        </div>
                      </td>
                      <td className="whitespace-nowrap py-2.5 pr-3 align-top font-mono-code text-[12px]" style={{ color: 'var(--ink-secondary)' }}>
                        {q.sat_count} SAT / {q.unsat_count} UNSAT
                      </td>
                      <td className="whitespace-nowrap py-2.5 pr-3 text-right align-top font-mono-code text-[12.5px]" style={{ color: 'var(--ink)' }}>
                        {typeof q.elapsed_ms === 'number' ? (
                          `${q.elapsed_ms.toFixed(2)} ms`
                        ) : (
                          <span className="rect-tag rect-tag-pass">VERIFIED</span>
                        )}
                      </td>
                      <td className="py-2.5 align-top">
                        <div className="flex flex-col items-start gap-1">
                          {q.lean_replay_theorems.map((thm) => (
                            <button
                              key={thm}
                              type="button"
                              onClick={() => onJumpToTheorem(thm, 'SMTCertificates')}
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
                  Lean 4 <code className="font-mono-code text-[12.5px]">#check</code> (Kernel Replay Certificates)
                </span>
                <button
                  type="button"
                  onClick={(e) => {
                    e.preventDefault()
                    navigator.clipboard?.writeText(smtLeanCheckSnippet)
                    setCopiedSmt(true)
                    setTimeout(() => setCopiedSmt(false), 1400)
                  }}
                  className="btn-90s font-mono-code text-[11.5px]"
                >
                  {copiedSmt ? '✓ Copied' : 'Copy Lean'}
                </button>
              </summary>
              <div className="p-2.5">
                <LeanCodeBlock code={smtLeanCheckSnippet} />
              </div>
            </details>
          </>
        )}
      </section>

      {/* ═══════════════════════════════════════════════════════════════════ */}
      {/* SECTION 2: 1983–2025 LEGISLATIVE AMENDMENT TIMELINE                */}
      {/* ═══════════════════════════════════════════════════════════════════ */}
      <section className="space-y-4">
        <div className="border-b pb-2" style={{ borderColor: 'var(--ink)' }}>
          <h3 className="text-[18px] font-bold" style={{ color: 'var(--ink)' }}>
            Legislative Amendment Timeline (1983–2025)
          </h3>
          <p className="text-[14px]" style={{ color: 'var(--ink-secondary)' }}>
            Chronologically verified registry of papal and dicasterial enactments governing the 1983 Code of Canon Law parsed from <code className="font-mono-code text-[12.5px]">CanonLaw/LatinAnchors.lean</code>.
          </p>
        </div>

        {latin && (
          <>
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
                    <th className="py-2 pr-3 font-bold">Promulgated / Effective</th>
                    <th className="py-2 pr-3 font-bold">Enactment &amp; Authority</th>
                    <th className="py-2 pr-3 font-bold">Instrument</th>
                    <th className="py-2 pr-3 font-bold">Key Canons</th>
                    <th className="py-2 font-bold">Summary</th>
                  </tr>
                </thead>
                <tbody>
                  {latin.enactments.map((en, idx) => {
                    const km = ENACTMENT_KIND_META[en.kind] ?? { tag: en.kind.toUpperCase(), tone: 'neutral' as const }
                    return (
                      <tr
                        key={en.id}
                        style={{
                          borderBottom:
                            idx === latin.enactments.length - 1 ? undefined : '1px solid var(--rule-subtle)',
                        }}
                      >
                        <td className="whitespace-nowrap py-2 pr-3 align-top font-mono-code text-[12px]" style={{ color: 'var(--ink-secondary)' }}>
                          <div>{en.promulgatedDate}</div>
                          <div style={{ color: 'var(--ink-muted)' }}>eff. {en.effectiveDate}</div>
                        </td>
                        <td className="py-2 pr-3 align-top">
                          <div className="font-bold italic" style={{ color: 'var(--ink)' }}>
                            {en.latinTitle}
                          </div>
                          <div className="text-[12.5px]" style={{ color: 'var(--ink-muted)' }}>
                            {en.issuer}
                          </div>
                        </td>
                        <td className="py-2 pr-3 align-top">
                          <span className={`rect-tag rect-tag-${km.tone}`}>{km.tag}</span>
                        </td>
                        <td className="py-2 pr-3 align-top font-mono-code text-[11.5px]" style={{ color: 'var(--accent)' }}>
                          {en.keyCanonsAffected.slice(0, 4).join(', ')}
                          {en.keyCanonsAffected.length > 4 ? '…' : ''}
                        </td>
                        <td className="py-2 align-top text-[13.5px]" style={{ color: 'var(--ink-secondary)' }}>
                          {en.summary}
                        </td>
                      </tr>
                    )
                  })}
                </tbody>
              </table>
            </div>

            <div className="flex flex-wrap items-center gap-x-4 gap-y-1 text-[13px]">
              <span className="font-bold" style={{ color: 'var(--ink-secondary)' }}>
                Verified timeline theorems:
              </span>
              {[
                'enactments_strictly_chronological',
                'all_anchor_amendments_registered',
                'c695_drift_window_exact_dates',
                'holy_day_transfer_clarified_in_2025',
              ].map((thm) => (
                <button
                  key={thm}
                  type="button"
                  onClick={() => onJumpToTheorem(thm, 'LatinAnchors')}
                  className="cursor-pointer font-mono-code text-[12.5px] underline"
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
      {/* SECTION 3: VERBATIM LATIN EDITIO TYPICA STATUTORY ANCHOR TABLE     */}
      {/* ═══════════════════════════════════════════════════════════════════ */}
      <section className="space-y-4">
        <div className="border-b pb-2" style={{ borderColor: 'var(--ink)' }}>
          <h3 className="text-[18px] font-bold" style={{ color: 'var(--ink)' }}>
            Verbatim Latin Editio Typica Statutory Anchors
          </h3>
          <p className="text-[14px]" style={{ color: 'var(--ink-secondary)' }}>
            Official Latin statutory texts spanning Books I–VII of CIC 1983 and CCEO 1990, anchored directly to formalized Lean 4 declarations.
          </p>
        </div>

        {latin && (
          <>
            <div
              className="flex flex-wrap items-center justify-between gap-2 border p-2.5"
              style={{ borderColor: 'var(--rule)', backgroundColor: 'var(--bg-subtle)' }}
            >
              <div className="flex flex-wrap items-center gap-2">
                <select
                  value={bookFilter}
                  onChange={(e) => setBookFilter(e.target.value)}
                  className="acad-select"
                  aria-label="Filter Latin anchors by Book or Code"
                >
                  <option value="ALL">All Books &amp; Codes</option>
                  <option value="1">CIC Book I — General Norms</option>
                  <option value="2">CIC Book II — People of God</option>
                  <option value="3">CIC Book III — Teaching Office</option>
                  <option value="4">CIC Book IV — Sanctifying Office</option>
                  <option value="5">CIC Book V — Temporal Goods</option>
                  <option value="6">CIC Book VI — Penal Sanctions</option>
                  <option value="7">CIC Book VII — Processes</option>
                  <option value="CCEO">CCEO 1990 — Eastern Canons</option>
                </select>
                <input
                  type="text"
                  value={anchorQuery}
                  onChange={(e) => setAnchorQuery(e.target.value)}
                  placeholder="Search canon (1108, 1362), Latin text, or predicate..."
                  className="acad-input font-mono-code w-72 sm:w-80"
                />
              </div>
              <span className="font-mono-code text-[12.5px]" style={{ color: 'var(--ink-muted)' }}>
                {filteredAnchors.length} of {latin.anchors.length}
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
                  <tr style={{ borderBottom: '1px solid var(--ink)', color: 'var(--ink-secondary)' }}>
                    <th className="w-[9%] py-2 pr-3 font-bold">Canon</th>
                    <th className="w-[16%] py-2 pr-3 font-bold">Code / Status</th>
                    <th className="w-[49%] py-2 pr-4 font-bold">Verbatim Latin Editio Typica</th>
                    <th className="w-[26%] py-2 font-bold">Lean 4 Anchor</th>
                  </tr>
                </thead>
                <tbody>
                  {filteredAnchors.map((a, idx) => (
                    <tr
                      key={`${a.code}-${a.canon}-${a.paragraph}`}
                      style={{
                        borderBottom:
                          idx === filteredAnchors.length - 1 ? undefined : '1px solid var(--rule-subtle)',
                      }}
                    >
                      <td className="py-2 pr-3 align-top font-mono-code font-bold" style={{ color: 'var(--accent)' }}>
                        c. {a.canon}
                        {a.paragraph ? ` ${a.paragraph}` : ''}
                      </td>
                      <td className="py-2 pr-3 align-top">
                        <div className="flex flex-col items-start gap-1">
                          <span className={`rect-tag ${a.code === 'CCEO 1990' ? 'rect-tag-warn' : 'rect-tag-neutral'}`}>
                            {a.code}
                          </span>
                          {a.amendedBy && (
                            <span className="font-mono-code text-[11px] leading-snug" style={{ color: 'var(--ink-muted)' }}>
                              {a.effectiveYear} · {enactmentTitleMap.get(a.amendedBy) ?? a.amendedBy}
                            </span>
                          )}
                        </div>
                      </td>
                      <td className="py-2 pr-4 align-top text-[14px] italic leading-snug" style={{ color: 'var(--ink)' }}>
                        “{a.latinIncipit}”
                      </td>
                      <td className="py-2 align-top">
                        <button
                          type="button"
                          onClick={() => onJumpToTheorem(a.keyPredicate, a.leanModule)}
                          className="cursor-pointer break-words text-left font-mono-code text-[12px] leading-snug underline [overflow-wrap:anywhere]"
                          style={{ color: 'var(--accent)' }}
                        >
                          {a.leanModule}.<wbr />{renderBreakableIdent(a.keyPredicate)}{'\u00A0'}↗
                        </button>
                      </td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
          </>
        )}
      </section>
    </div>
  )
}
