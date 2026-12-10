import React, { useState } from 'react'
import type { CanonDataset } from '../types/canon'
import { LeanCodeBlock, InlineRichText, FormattedDocText } from '../utils/leanHighlight'

interface CasesIndexProps {
  data: CanonDataset
  onJumpToTheorem: (theoremName: string, moduleName?: string) => void
}

export const CasesIndex: React.FC<CasesIndexProps> = ({ data, onJumpToTheorem }) => {
  const [openCase, setOpenCase] = useState<number | null>(1)

  return (
    <div className="mx-auto max-w-[1160px] space-y-4 px-4 py-6">
      <div className="border-b pb-3" style={{ borderColor: 'var(--rule)' }}>
        <h2 className="text-[22px] font-bold" style={{ color: 'var(--ink)' }}>
          Cross-Book Case Studies
        </h2>
        <p className="text-[14.5px]" style={{ color: 'var(--ink-secondary)' }}>
          Formalized cross-book scenarios in{' '}
          <code className="font-mono-code text-[13px]">CanonLaw/Examples.lean</code>.
        </p>
      </div>

      <div>
        {data.caseStudies.map((cs) => {
          const isOpen = openCase === cs.index
          return (
            <div key={cs.index} className="border-b" style={{ borderColor: 'var(--rule)' }}>
              <button
                type="button"
                onClick={() => setOpenCase(isOpen ? null : cs.index)}
                className="grid w-full grid-cols-[48px_1fr_auto] items-baseline gap-x-3 py-3 text-left transition-colors"
                style={{ backgroundColor: isOpen ? 'var(--bg-subtle)' : 'transparent' }}
              >
                <span className="font-mono-code pl-1 text-[13.5px] font-bold" style={{ color: 'var(--accent)' }}>
                  §{cs.index}
                </span>

                <div className="min-w-0">
                  <div className="text-[17px] font-bold leading-snug" style={{ color: 'var(--ink)' }}>
                    <InlineRichText text={cs.title} />
                  </div>
                  <div className="mt-0.5 flex flex-wrap items-center gap-x-3 gap-y-0.5 font-mono-code text-[12px]">
                    <span style={{ color: 'var(--ink-secondary)' }}>{cs.books.join(' + ')}</span>
                    <span style={{ color: 'var(--accent)' }}>{cs.canonRefs.slice(0, 6).join(' · ')}</span>
                  </div>
                </div>

                <span className="pr-2 font-mono-code text-[12.5px]" style={{ color: 'var(--ink-muted)' }}>
                  {cs.theoremCount} thm{cs.theoremCount === 1 ? '' : 's'} {isOpen ? '▾' : '▸'}
                </span>
              </button>

              {isOpen && (
                <div
                  className="min-w-0 space-y-5 border-t px-4 py-5 sm:px-5 sm:pl-14"
                  style={{ borderColor: 'var(--rule)', backgroundColor: 'var(--bg-subtle)' }}
                >
                  {cs.theorems.map((thm) => (
                    <div key={thm.id} className="min-w-0 space-y-2">
                      <div className="flex flex-wrap items-baseline justify-between gap-2">
                        <span
                          className="font-mono-code break-all text-[13.5px] font-bold"
                          style={{ color: 'var(--ink)' }}
                        >
                          theorem {thm.name}
                        </span>
                        <button
                          type="button"
                          onClick={() => onJumpToTheorem(thm.name, 'Examples')}
                          className="font-mono-code text-[12.5px] underline"
                          style={{ color: 'var(--accent)' }}
                        >
                          Examples.lean:L{thm.startLine}–{thm.endLine} ↗
                        </button>
                      </div>
                      {thm.doc && (
                        <div className="text-[15px]" style={{ color: 'var(--ink-secondary)' }}>
                          <FormattedDocText text={thm.doc} />
                        </div>
                      )}
                      <LeanCodeBlock code={thm.source} startLine={thm.startLine} />
                    </div>
                  ))}
                </div>
              )}
            </div>
          )
        })}
      </div>
    </div>
  )
}
