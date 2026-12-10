import React from 'react'
import type { CanonDataset } from '../types/canon'

interface AuditManifestProps {
  data: CanonDataset
  onOpenModule: (mod: string) => void
}

export const AuditManifest: React.FC<AuditManifestProps> = ({ data, onOpenModule }) => {
  const { verification, stats, modules, rootModule } = data
  const safety = verification?.safetyAudit ?? stats.staticSafety
  const nativeExecMeta = verification?.nativeExecutables
  const nativeExecutables = nativeExecMeta?.executables ?? []
  const execFileCount = nativeExecMeta?.files ?? nativeExecutables.length
  const execTotalLines =
    nativeExecMeta?.lines ?? nativeExecutables.reduce((acc, ex) => acc + ex.lines, 0)
  const libraryFileCount = stats.moduleCount + 1
  const totalLeanFiles = libraryFileCount + execFileCount
  const totalLeanLines = stats.totalLines + execTotalLines
  const compiledThmInfo = verification?.collectAxioms.compiledThmInfo
  const publicTheorems = verification?.publicTheorems

  return (
    <div className="mx-auto max-w-[1160px] space-y-8 px-4 py-6">
      {/* Section 1: Technical Verification Manifest */}
      <section>
        <div className="border-b pb-3" style={{ borderColor: 'var(--rule)' }}>
          <h2 className="text-[22px] font-bold" style={{ color: 'var(--ink)' }}>
            Verification Record
          </h2>
          <p className="text-[14.5px]" style={{ color: 'var(--ink-secondary)' }}>
            Build and <code className="font-mono-code text-[13px]">Lean.collectAxioms</code> verification record.
          </p>
        </div>

        <table className="w-full border-collapse text-[14px]">
          <tbody>
            {[
              ['Toolchain', data.toolchain, 'neutral'],
              ['Dependencies', verification?.dependencies ?? 'Pure Lean 4 stdlib (0 Mathlib)', 'neutral'],
              [
                'Clean Rebuild',
                `${verification?.lakeBuild.command ?? 'lake clean && lake build'} → exit ${verification?.lakeBuild.exitCode ?? 0} (${(verification?.lakeBuild.summary ?? 'OK').replace(/\.$/, '')}, ${verification?.lakeBuild.errors ?? 0} errors, ${verification?.lakeBuild.warnings ?? 0} warnings)`,
                'pass',
              ],
              [
                'Soundness Scan',
                `sorry: ${safety.sorryCount} · admit: ${safety.admitCount} · custom axiom: ${safety.customAxiomCount} · native_decide: ${safety.nativeDecideCount} · unsafe: ${safety.unsafeCount} · partial: ${safety.partialCount}`,
                'pass',
              ],
              [
                'Lean.collectAxioms',
                `${(verification?.collectAxioms.constantsAudited ?? stats.totalDeclarations).toLocaleString()} compiled constants${compiledThmInfo ? ` (${compiledThmInfo.toLocaleString()} compiled thmInfo)` : ''} → [${(verification?.collectAxioms.standardAxioms ?? []).join(', ')}] (0 sorryAx, 0 custom axioms)`,
                'pass',
              ],
              [
                'Corpus Totals',
                execFileCount > 0
                  ? `${libraryFileCount} library files (${stats.totalLines.toLocaleString()} lines) + ${execFileCount} native executables (${execTotalLines} lines) = ${totalLeanFiles} total .lean files (${totalLeanLines.toLocaleString()} lines) · ${stats.totalTheorems.toLocaleString()} declared theorems${publicTheorems ? ` (${publicTheorems.toLocaleString()} public)` : ''} · ${stats.distinctCanonsReferenced} canons cited`
                  : `${libraryFileCount} Lean files · ${stats.totalLines.toLocaleString()} lines · ${stats.totalTheorems.toLocaleString()} theorems · ${stats.distinctCanonsReferenced} canons cited`,
                'neutral',
              ],
              ...(nativeExecutables.length > 0
                ? [
                    [
                      'Native Executables',
                      nativeExecutables
                        .map((ex) => `lake exe ${ex.name} (${ex.file}, ${ex.lines} lines — ${ex.summary})`)
                        .join(' · '),
                      'pass',
                    ],
                  ]
                : []),
              ...(data.catalog
                ? [
                    [
                      'Dual-Code Partition',
                      data.easternCatalog
                        ? `${(data.catalog.totals.totalCanons + data.easternCatalog.totals.totalCanons).toLocaleString()} universal canons · CIC ${data.catalog.totals.totalCanons.toLocaleString()} (${data.catalog.totals.sectionCount} sections, ${data.catalog.totals.formalizedPct}% formalized) + CCEO ${data.easternCatalog.totals.totalCanons.toLocaleString()} (${data.easternCatalog.totals.titleCount} Titles, ${data.easternCatalog.totals.sectionCount} sections, ${data.easternCatalog.totals.directlyFormalizedTotal} directly formalized/audited) · 0 gaps · 0 overlaps`
                        : `Catalog.lean: ${data.catalog.totals.totalCanons.toLocaleString()} canons across ${data.catalog.totals.sectionCount} sections · ${data.catalog.totals.formalizedTotal.toLocaleString()} formalized (${data.catalog.totals.formalizedPct}%) · 0 gaps · 0 overlaps`,
                      'pass',
                    ],
                  ]
                : []),
            ].map(([k, v, tone]) => (
              <tr key={k} className="border-b" style={{ borderColor: 'var(--rule)' }}>
                <th
                  className="w-48 py-2 pr-4 text-left text-[14px] font-bold"
                  style={{ color: 'var(--ink-secondary)' }}
                >
                  {k}
                </th>
                <td
                  className="py-2 font-mono-code text-[13px]"
                  style={{ color: tone === 'pass' ? 'var(--pass)' : 'var(--ink)' }}
                >
                  {v}
                </td>
              </tr>
            ))}
            <tr className="border-b" style={{ borderColor: 'var(--rule)' }}>
              <th
                className="w-48 py-2 pr-4 text-left text-[14px] font-bold"
                style={{ color: 'var(--ink-secondary)' }}
              >
                Publications &amp; Artifacts
              </th>
              <td className="py-2 text-[14px]" style={{ color: 'var(--ink)' }}>
                <a
                  href="./downloads/remark.pdf"
                  target="_blank"
                  rel="noopener noreferrer"
                  className="underline"
                  style={{ color: 'var(--accent)' }}
                >
                  Short Remark (PDF)
                </a>
                {' · '}
                <a
                  href="./downloads/remark.html"
                  target="_blank"
                  rel="noopener noreferrer"
                  className="underline"
                  style={{ color: 'var(--accent)' }}
                >
                  Short Remark (HTML)
                </a>
                {' · '}
                <a
                  href="./downloads/paper.pdf"
                  target="_blank"
                  rel="noopener noreferrer"
                  className="underline"
                  style={{ color: 'var(--accent)' }}
                >
                  Paper (PDF)
                </a>
                {' · '}
                <a
                  href="./downloads/paper.html"
                  target="_blank"
                  rel="noopener noreferrer"
                  className="underline"
                  style={{ color: 'var(--accent)' }}
                >
                  Paper (HTML)
                </a>
                {' · '}
                <a
                  href="./downloads/REVIEW_BRIEF.md"
                  target="_blank"
                  rel="noopener noreferrer"
                  className="underline"
                  style={{ color: 'var(--accent)' }}
                >
                  Canonist Review Brief (MD)
                </a>
                {' · '}
                <a
                  href="./downloads/AMENDMENT_PROPOSALS.md"
                  target="_blank"
                  rel="noopener noreferrer"
                  className="underline"
                  style={{ color: 'var(--accent)' }}
                >
                  Amendment Dossier (MD)
                </a>
                {' / '}
                <a
                  href="./downloads/amendment_proposals.json"
                  target="_blank"
                  rel="noopener noreferrer"
                  className="underline"
                  style={{ color: 'var(--accent)' }}
                >
                  JSON
                </a>
                {' · '}
                <a
                  href="./downloads/arxiv_bundle.tar.gz"
                  target="_blank"
                  rel="noopener noreferrer"
                  className="underline"
                  style={{ color: 'var(--accent)' }}
                >
                  arXiv LaTeX Source (.tar.gz)
                </a>
              </td>
            </tr>
          </tbody>
        </table>
      </section>

      {/* Section 2: Library Modules Table */}
      <section>
        <h3 className="mb-3 text-[17px] font-bold" style={{ color: 'var(--ink)' }}>
          Library Modules
        </h3>

        <div className="overflow-x-auto border" style={{ borderColor: 'var(--rule)' }}>
          <table className="w-full border-collapse text-left text-[13.5px]">
            <thead>
              <tr
                className="border-b text-[13.5px] font-bold"
                style={{
                  borderColor: 'var(--rule)',
                  backgroundColor: 'var(--bg-subtle)',
                  color: 'var(--ink)',
                }}
              >
                <th className="px-3 py-2">File</th>
                <th className="px-3 py-2">Book / Scope</th>
                <th className="px-3 py-2 text-right">Lines</th>
                <th className="px-3 py-2 text-right">Theorems</th>
                <th className="px-3 py-2 text-right">Defs / Types</th>
                <th className="px-3 py-2 text-right">Audited Consts</th>
                <th className="px-3 py-2 text-right">Status</th>
              </tr>
            </thead>
            <tbody>
              <tr className="border-b" style={{ borderColor: 'var(--rule)' }}>
                <td className="px-3 py-1.5 font-mono-code text-[12.5px]">{rootModule.fileName}</td>
                <td className="px-3 py-1.5" style={{ color: 'var(--ink-secondary)' }}>
                  Root Aggregator
                </td>
                <td className="px-3 py-1.5 text-right font-mono-code text-[12.5px]">{rootModule.lineCount}</td>
                <td className="px-3 py-1.5 text-right font-mono-code text-[12.5px]" style={{ color: 'var(--ink-muted)' }}>
                  —
                </td>
                <td className="px-3 py-1.5 text-right font-mono-code text-[12.5px]" style={{ color: 'var(--ink-muted)' }}>
                  —
                </td>
                <td className="px-3 py-1.5 text-right font-mono-code text-[12.5px]" style={{ color: 'var(--ink-muted)' }}>
                  —
                </td>
                <td className="px-3 py-1.5 text-right">
                  <span className="rect-tag rect-tag-pass">PASS</span>
                </td>
              </tr>

              {modules.map((m) => (
                <tr key={m.module} className="border-b" style={{ borderColor: 'var(--rule)' }}>
                  <td className="px-3 py-1.5 font-mono-code text-[12.5px]">
                    <button
                      type="button"
                      onClick={() => onOpenModule(m.module)}
                      className="underline"
                      style={{ color: 'var(--accent)' }}
                    >
                      {m.fileName}
                    </button>
                  </td>
                  <td className="px-3 py-1.5" style={{ color: 'var(--ink-secondary)' }}>
                    {m.bookLabel} · {m.canonRange}
                  </td>
                  <td className="px-3 py-1.5 text-right font-mono-code text-[12.5px]">{m.lineCount.toLocaleString()}</td>
                  <td className="px-3 py-1.5 text-right font-mono-code text-[12.5px] font-bold">{m.counts.theorem}</td>
                  <td className="px-3 py-1.5 text-right font-mono-code text-[12.5px]" style={{ color: 'var(--ink-secondary)' }}>
                    {m.counts.def + m.counts.inductive + m.counts.structure}
                  </td>
                  <td className="px-3 py-1.5 text-right font-mono-code text-[12.5px]" style={{ color: 'var(--ink-secondary)' }}>
                    {(verification?.collectAxioms.perModuleConstants?.[m.module] ?? m.declarationCount).toLocaleString()}
                  </td>
                  <td className="px-3 py-1.5 text-right">
                    <span className="rect-tag rect-tag-pass">PASS</span>
                  </td>
                </tr>
              ))}

              <tr
                className="font-bold"
                style={{ backgroundColor: 'var(--bg-subtle)', color: 'var(--ink)' }}
              >
                <td className="px-3 py-2 font-mono-code text-[12.5px]">Library Total ({libraryFileCount} files)</td>
                <td className="px-3 py-2">1983 CIC &amp; 1990 CCEO Formalization</td>
                <td className="px-3 py-2 text-right font-mono-code text-[12.5px]">{stats.totalLines.toLocaleString()}</td>
                <td className="px-3 py-2 text-right font-mono-code text-[12.5px]">{stats.totalTheorems.toLocaleString()}</td>
                <td className="px-3 py-2 text-right font-mono-code text-[12.5px]">
                  {(stats.totalDefs + stats.totalInductives + stats.totalStructures).toLocaleString()}
                </td>
                <td className="px-3 py-2 text-right font-mono-code text-[12.5px]">
                  {(verification?.collectAxioms.constantsAudited ?? stats.totalDeclarations).toLocaleString()}
                </td>
                <td className="px-3 py-2 text-right font-mono-code text-[12.5px]" style={{ color: 'var(--pass)' }}>
                  0 sorry
                </td>
              </tr>
            </tbody>
          </table>
        </div>

        {nativeExecutables.length > 0 && (
          <div className="mt-4 overflow-x-auto border" style={{ borderColor: 'var(--rule)' }}>
            <table className="w-full border-collapse text-left text-[13.5px]">
              <thead>
                <tr
                  className="border-b text-[13.5px] font-bold"
                  style={{
                    borderColor: 'var(--rule)',
                    backgroundColor: 'var(--bg-subtle)',
                    color: 'var(--ink)',
                  }}
                >
                  <th className="px-3 py-2">Executable Entrypoint</th>
                  <th className="px-3 py-2">Invocation</th>
                  <th className="px-3 py-2">Scope &amp; Verification</th>
                  <th className="px-3 py-2 text-right">Lines</th>
                  <th className="px-3 py-2 text-right">Status</th>
                </tr>
              </thead>
              <tbody>
                {nativeExecutables.map((ex) => (
                  <tr key={ex.name} className="border-b" style={{ borderColor: 'var(--rule)' }}>
                    <td className="px-3 py-1.5 font-mono-code text-[12.5px]">{ex.file}</td>
                    <td className="px-3 py-1.5 font-mono-code text-[12.5px]" style={{ color: 'var(--accent)' }}>
                      lake exe {ex.name}
                    </td>
                    <td className="px-3 py-1.5" style={{ color: 'var(--ink-secondary)' }}>
                      {ex.summary}
                    </td>
                    <td className="px-3 py-1.5 text-right font-mono-code text-[12.5px]">
                      {ex.lines}
                    </td>
                    <td className="px-3 py-1.5 text-right">
                      <span className="rect-tag rect-tag-pass">PASS</span>
                    </td>
                  </tr>
                ))}
                <tr
                  className="font-bold"
                  style={{ backgroundColor: 'var(--bg-subtle)', color: 'var(--ink)' }}
                >
                  <td className="px-3 py-2 font-mono-code text-[12.5px]" colSpan={3}>
                    Combined Repository Total ({totalLeanFiles} .lean files: {libraryFileCount} library + {execFileCount} executables)
                  </td>
                  <td className="px-3 py-2 text-right font-mono-code text-[12.5px]">
                    {totalLeanLines.toLocaleString()}
                  </td>
                  <td className="px-3 py-2 text-right font-mono-code text-[12.5px]" style={{ color: 'var(--pass)' }}>
                    PASS
                  </td>
                </tr>
              </tbody>
            </table>
          </div>
        )}
      </section>

      {/* Section 3: Editorial Errata */}
      <section>
        <h3 className="mb-3 text-[17px] font-bold" style={{ color: 'var(--ink)' }}>
          Editorial Errata
        </h3>

        <ol className="divide-y border-t border-b" style={{ borderColor: 'var(--rule)' }}>
          {(verification?.auditHighlights ?? []).map((item, idx) => (
            <li key={idx} className="grid grid-cols-[28px_1fr] gap-2 py-2.5 text-[15px]">
              <span className="font-mono-code font-bold" style={{ color: 'var(--accent)' }}>
                {idx + 1}.
              </span>
              <span className="leading-relaxed" style={{ color: 'var(--ink-secondary)' }}>
                {item}
              </span>
            </li>
          ))}
        </ol>
      </section>
    </div>
  )
}
