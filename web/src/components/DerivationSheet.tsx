import React, { useState } from 'react'
import type { DerivationStep, TraceStatus } from '../evaluators/canonicalLogic'
import { LeanCodeBlock } from '../utils/leanHighlight'

export interface VerdictCell {
  label: string
  value: string
  detail?: string
  tags?: { label: string; tone: 'pass' | 'fail' | 'warn' | 'neutral' }[]
  canon?: string
  tone: 'pass' | 'fail' | 'warn' | 'neutral'
}

interface DerivationSheetProps {
  verdicts: VerdictCell[]
  plainSummary: string
  derivation: DerivationStep[]
  leanSnippet: string
  onJumpToTheorem: (theoremName: string, moduleName?: string) => void
}

const STATUS_TONE: Record<TraceStatus, 'pass' | 'fail' | 'warn' | 'neutral'> = {
  PASS: 'pass',
  DISPENSED: 'pass',
  REMIT: 'pass',
  FAIL: 'fail',
  ILLICIT: 'warn',
  SHIELDED: 'warn',
  EXEMPT: 'neutral',
  NOTE: 'neutral',
}

export const DerivationSheet: React.FC<DerivationSheetProps> = ({
  verdicts,
  plainSummary,
  derivation,
  leanSnippet,
  onJumpToTheorem,
}) => {
  const [copied, setCopied] = useState(false)
  const [leanOpen, setLeanOpen] = useState(true)

  const copySnippet = (e: React.MouseEvent) => {
    e.stopPropagation()
    navigator.clipboard?.writeText(leanSnippet)
    setCopied(true)
    setTimeout(() => setCopied(false), 1500)
  }

  return (
    <div className="flex flex-col" style={{ backgroundColor: 'var(--bg)' }}>
      {/* Right-Pane Header */}
      <div
        className="flex items-baseline justify-between border-b px-5 py-2.5"
        style={{ borderColor: 'var(--rule)', backgroundColor: 'var(--bg)' }}
      >
        <h2 className="text-[16px] font-bold" style={{ color: 'var(--ink)' }}>
          Ruling &amp; Derivation
        </h2>
        <span className="text-[13px] italic" style={{ color: 'var(--ink-muted)' }}>
          Updates live as you change inputs
        </span>
      </div>

      {/* 1. LaTeX booktabs / Cornell LII Definition Table (Pure Plain White, Zero Pastel Washes) */}
      <div
        className="border-b px-5 py-5"
        style={{ borderColor: 'var(--rule)', backgroundColor: 'var(--bg)' }}
      >
        <table
          className="w-full border-collapse text-[15px]"
          style={{
            borderTop: '2px solid var(--ink)',
            borderBottom: '2px solid var(--ink)',
            backgroundColor: 'var(--bg)',
          }}
        >
          <thead>
            <tr style={{ borderBottom: '1px solid var(--ink)' }}>
              <th
                className="w-[30%] py-1.5 pr-3 text-left text-[13px] font-bold"
                style={{ color: 'var(--ink-secondary)' }}
              >
                Determination
              </th>
              <th
                className="py-1.5 pr-3 text-left text-[13px] font-bold"
                style={{ color: 'var(--ink-secondary)' }}
              >
                Ruling
              </th>
              <th
                className="whitespace-nowrap py-1.5 text-right text-[13px] font-bold"
                style={{ color: 'var(--ink-secondary)' }}
              >
                Canon
              </th>
            </tr>
          </thead>
          <tbody>
            {verdicts.map((v, idx) => {
              const isLast = idx === verdicts.length - 1
              return (
                <tr
                  key={v.label}
                  style={{
                    borderBottom: isLast ? undefined : '1px solid var(--rule-subtle)',
                  }}
                >
                  <th
                    scope="row"
                    className="py-2 pr-3 text-left align-middle font-normal"
                    style={{ color: 'var(--ink-secondary)' }}
                  >
                    {v.label}
                  </th>
                  <td className="py-2 pr-3 text-left align-middle">
                    {v.tags && v.tags.length > 0 ? (
                      <div className="flex flex-wrap items-center gap-1.5">
                        {v.tags.map((t) => (
                          <span key={t.label} className={`rect-tag rect-tag-${t.tone}`}>
                            {t.label}
                          </span>
                        ))}
                        {v.detail && (
                          <span
                            className="ml-1 text-[14px] leading-snug"
                            style={{ color: 'var(--ink-secondary)' }}
                          >
                            {v.detail}
                          </span>
                        )}
                      </div>
                    ) : (
                      <div className="flex flex-wrap items-center gap-x-2.5 gap-y-1">
                        <span className={`ruling-pill ruling-pill-${v.tone}`}>
                          {v.value}
                        </span>
                        {v.detail && (
                          <span
                            className="text-[14.5px] leading-snug"
                            style={{ color: 'var(--ink-secondary)' }}
                          >
                            {v.detail}
                          </span>
                        )}
                      </div>
                    )}
                  </td>
                  <td
                    className="whitespace-nowrap py-2 text-right align-middle font-mono-code text-[12.5px]"
                    style={{ color: 'var(--ink-muted)' }}
                  >
                    {v.canon ?? '—'}
                  </td>
                </tr>
              )
            })}
          </tbody>
        </table>

        {/* Plain-English Ruling Summary & Actionable Hint (Pure Ink, No Pastel Box) */}
        <p
          className="mt-4 border-l-2 pl-3 text-[15px] leading-snug"
          style={{
            borderColor: 'var(--rule)',
            color: 'var(--ink-secondary)',
          }}
        >
          {plainSummary}
        </p>
      </div>

      {/* 2. Canon-by-Canon Derivation Trace */}
      <div className="border-b px-5 py-5" style={{ borderColor: 'var(--rule)' }}>
        <div className="mb-3 flex items-baseline justify-between gap-2">
          <h3 className="text-[15px] font-bold" style={{ color: 'var(--ink)' }}>
            ⊢ Canon-by-Canon Derivation
          </h3>
          <span className="text-[13px] italic" style={{ color: 'var(--ink-muted)' }}>
            Click any underlined theorem to inspect its Lean proof
          </span>
        </div>

        <div className="border-t" style={{ borderColor: 'var(--rule)' }}>
          {derivation.map((step, i) => (
            <div
              key={i}
              className="grid grid-cols-[106px_1fr] items-start gap-x-3 border-b py-2.5 sm:grid-cols-[108px_144px_1fr]"
              style={{ borderColor: 'var(--rule)' }}
            >
              <div>
                <span className={`rect-tag rect-tag-${STATUS_TONE[step.status]}`}>
                  {step.status}
                </span>
              </div>

              <div className="font-mono-code pt-0.5 text-[12.5px]" style={{ color: 'var(--accent)' }}>
                {step.canon}
              </div>

              <div className="col-span-2 mt-1 sm:col-span-1 sm:mt-0">
                <div className="flex flex-wrap items-baseline justify-between gap-x-2">
                  <span className="font-mono-code text-[13px] font-bold" style={{ color: 'var(--ink)' }}>
                    {step.rule}
                  </span>
                  {step.theorem && (
                    <button
                      type="button"
                      onClick={() => onJumpToTheorem(step.theorem!, step.module)}
                      className="cursor-pointer font-mono-code text-[12px] underline"
                      style={{ color: 'var(--accent)' }}
                    >
                      {step.theorem} ↗
                    </button>
                  )}
                </div>
                <div className="mt-0.5 text-[14.5px] leading-snug" style={{ color: 'var(--ink-secondary)' }}>
                  {step.detail}
                </div>
              </div>
            </div>
          ))}
        </div>
      </div>

      {/* 3. Live Copyable Lean 4 Expression (#eval) */}
      <div className="px-5 py-5">
        <details
          open={leanOpen}
          onToggle={(e) => setLeanOpen(e.currentTarget.open)}
          className="details-90s"
        >
          <summary>
            <span>
              {leanOpen ? '▾' : '▸'} Lean 4 Expression (<code className="font-mono-code text-[13px] font-normal">#eval</code>)
            </span>
            <button type="button" onClick={copySnippet} className="btn-90s font-mono-code text-[12px]">
              {copied ? '✓ Copied' : 'Copy Lean'}
            </button>
          </summary>
          <div className="p-2.5">
            <LeanCodeBlock code={leanSnippet} startLine={1} showLineNumbers={false} />
          </div>
        </details>
      </div>
    </div>
  )
}
