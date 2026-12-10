import React, { useMemo, useState, useEffect, useRef } from 'react'
import type { CanonDataset, CanonDeclaration } from '../types/canon'
import { LeanCodeBlock, InlineRichText, FormattedDocText } from '../utils/leanHighlight'

interface ReferenceIndexProps {
  data: CanonDataset
  selectedModule: string
  onSelectModule: (mod: string) => void
  searchQuery: string
  onSearchChange: (q: string) => void
  focusTrigger: number
  autoExpandName: string | null
}

const KIND_COLOR: Record<string, string> = {
  theorem: 'var(--accent)',
  def: 'var(--syn-type)',
  abbrev: 'var(--syn-type)',
  inductive: 'var(--syn-ctor)',
  structure: 'var(--pass)',
}

const IndexRow: React.FC<{
  decl: CanonDeclaration
  expanded: boolean
  onToggle: () => void
  onCanonClick: (canonNum: string) => void
}> = ({ decl, expanded, onToggle, onCanonClick }) => {
  const [copied, setCopied] = useState(false)
  const firstDocLine = decl.doc ? decl.doc.split('\n').find((l) => l.trim().length > 0) ?? '' : ''

  const handleCopy = (e: React.MouseEvent) => {
    e.stopPropagation()
    navigator.clipboard?.writeText(decl.source)
    setCopied(true)
    setTimeout(() => setCopied(false), 1400)
  }

  return (
    <div className="border-b" style={{ borderColor: 'var(--rule)' }}>
      <button
        type="button"
        onClick={onToggle}
        className="grid w-full cursor-pointer grid-cols-[16px_80px_1fr_auto] items-baseline gap-x-2.5 px-3.5 py-2 text-left transition-colors"
        style={{
          backgroundColor: expanded ? 'var(--bg-inputs)' : 'transparent',
        }}
        onMouseEnter={(e) => {
          if (!expanded) e.currentTarget.style.backgroundColor = 'var(--bg-hover)'
        }}
        onMouseLeave={(e) => {
          if (!expanded) e.currentTarget.style.backgroundColor = 'transparent'
        }}
      >
        <span className="font-mono-code text-[12px]" style={{ color: 'var(--ink-muted)' }}>
          {expanded ? '▾' : '▸'}
        </span>

        <span
          className="font-mono-code whitespace-nowrap text-[12.5px] font-bold"
          style={{ color: KIND_COLOR[decl.kind] ?? 'var(--ink-secondary)' }}
        >
          {decl.kind}
        </span>

        <div className="min-w-0">
          <div className="flex flex-wrap items-baseline gap-x-2.5">
            <span
              className="font-mono-code break-all text-[13.5px] font-bold"
              style={{ color: 'var(--ink)' }}
            >
              {decl.shortName}
            </span>
            {decl.canonRefs.length > 0 && (
              <span className="font-mono-code text-[12px]" style={{ color: 'var(--accent)' }}>
                {decl.canonRefs.slice(0, 4).join(' · ')}
              </span>
            )}
          </div>
          {!expanded && (
            <div
              className="mt-0.5 truncate text-[14px]"
              style={{ color: 'var(--ink-secondary)' }}
            >
              {firstDocLine ? <InlineRichText text={firstDocLine} /> : decl.signature.split('\n')[0]}
            </div>
          )}
        </div>

        <span
          className="hidden shrink-0 font-mono-code text-[12px] sm:inline"
          style={{ color: 'var(--ink-muted)' }}
        >
          {decl.module}.lean:{decl.startLine}
        </span>
      </button>

      {expanded && (
        <div
          className="border-t px-4 py-3 sm:pl-10"
          style={{
            backgroundColor: 'var(--bg-subtle)',
            borderColor: 'var(--rule)',
          }}
        >
          <div className="mb-2 flex flex-wrap items-center justify-between gap-2 text-[13px]">
            <div className="font-mono-code break-all text-[12.5px]" style={{ color: 'var(--ink-muted)' }}>
              {decl.qualifiedName} · CanonLaw/{decl.module}.lean:L{decl.startLine}–{decl.endLine}
              {decl.section && (
                <>
                  {' · '}
                  <InlineRichText text={decl.section} />
                </>
              )}
            </div>
            <div className="flex flex-wrap items-center gap-3">
              {decl.canonRefs.slice(0, 6).map((ref) => {
                const m = ref.match(/(\d{1,4})/)
                return (
                  <button
                    key={ref}
                    type="button"
                    onClick={() => m && onCanonClick(m[1])}
                    className="font-mono-code text-[12px] underline"
                    style={{ color: 'var(--accent)' }}
                  >
                    {ref}
                  </button>
                )
              })}
              <button type="button" onClick={handleCopy} className="btn-90s font-mono-code text-[12px]">
                {copied ? '✓ Copied' : 'Copy Lean'}
              </button>
            </div>
          </div>

          {decl.doc && (
            <div
              className="mb-2.5 text-[15px] leading-relaxed"
              style={{ color: 'var(--ink-secondary)' }}
            >
              <FormattedDocText text={decl.doc} />
            </div>
          )}

          <LeanCodeBlock code={decl.source} startLine={decl.startLine} />
        </div>
      )}
    </div>
  )
}

export const ReferenceIndex: React.FC<ReferenceIndexProps> = ({
  data,
  selectedModule,
  onSelectModule,
  searchQuery,
  onSearchChange,
  focusTrigger,
  autoExpandName,
}) => {
  const [kindFilter, setKindFilter] = useState<'all' | 'theorem' | 'def' | 'structure' | 'inductive'>('all')
  const [expandedId, setExpandedId] = useState<string | null>(null)
  const [visibleLimit, setVisibleLimit] = useState(60)
  const inputRef = useRef<HTMLInputElement>(null)

  useEffect(() => {
    if (focusTrigger > 0) {
      inputRef.current?.focus()
      inputRef.current?.select()
    }
  }, [focusTrigger])

  const filtered = useMemo(() => {
    const q = searchQuery.trim().toLowerCase()
    const numMatch = q.match(/^(?:cc?\.?\s*)?(\d{1,4})$/)
    const parsedCanon = numMatch ? parseInt(numMatch[1], 10) : null

    return data.declarations.filter((d) => {
      if (selectedModule !== 'ALL' && d.module !== selectedModule) return false
      if (kindFilter !== 'all') {
        if (kindFilter === 'def') {
          if (d.kind !== 'def' && d.kind !== 'abbrev') return false
        } else if (d.kind !== kindFilter) {
          return false
        }
      }
      if (!q) return true
      if (parsedCanon !== null && d.canonNumbers.includes(parsedCanon)) return true
      return (
        d.name.toLowerCase().includes(q) ||
        d.qualifiedName.toLowerCase().includes(q) ||
        d.doc.toLowerCase().includes(q) ||
        (d.section && d.section.toLowerCase().includes(q)) ||
        d.canonRefs.some((r) => r.toLowerCase().includes(q)) ||
        d.signature.toLowerCase().includes(q)
      )
    })
  }, [data.declarations, selectedModule, kindFilter, searchQuery])

  useEffect(() => {
    if (autoExpandName) {
      const exact = filtered.find(
        (d) => d.name === autoExpandName || d.qualifiedName === autoExpandName
      )
      if (exact) {
        setExpandedId(exact.id)
        return
      }
    }
    if (filtered.length === 1) {
      setExpandedId(filtered[0].id)
    }
  }, [autoExpandName, filtered])

  useEffect(() => {
    setVisibleLimit(60)
  }, [selectedModule, searchQuery, kindFilter])

  const activeMod = selectedModule !== 'ALL' ? data.modules.find((m) => m.module === selectedModule) : null

  return (
    <div className="mx-auto grid max-w-[1440px] grid-cols-1 lg:grid-cols-[300px_1fr]">
      {/* Sticky flat Table of Contents */}
      <aside
        className="min-w-0 border-b lg:sticky lg:top-[44px] lg:h-[calc(100vh-44px)] lg:overflow-y-auto lg:border-b-0 lg:border-r"
        style={{ borderColor: 'var(--rule)', backgroundColor: 'var(--bg-subtle)' }}
      >
        <div
          className="border-b px-3.5 py-2 text-[14px] font-bold"
          style={{ borderColor: 'var(--rule)', color: 'var(--ink)' }}
        >
          Contents
        </div>

        <div className="divide-y" style={{ borderColor: 'var(--rule)' }}>
          <button
            type="button"
            onClick={() => onSelectModule('ALL')}
            className="flex w-full items-baseline justify-between px-3.5 py-2 text-left text-[14.5px]"
            style={{
              backgroundColor: selectedModule === 'ALL' ? 'var(--bg)' : 'transparent',
              color: selectedModule === 'ALL' ? 'var(--accent)' : 'var(--ink)',
              fontWeight: selectedModule === 'ALL' ? 700 : 400,
              borderLeft: selectedModule === 'ALL' ? '2px solid var(--accent)' : '2px solid transparent',
            }}
          >
            <span>All Books</span>
            <span className="font-mono-code text-[12px]" style={{ color: 'var(--ink-muted)' }}>
              {data.stats.totalTheorems}
            </span>
          </button>

          {data.modules.map((m) => {
            const active = selectedModule === m.module
            return (
              <button
                key={m.module}
                type="button"
                onClick={() => onSelectModule(m.module)}
                className="flex w-full items-baseline justify-between gap-2 px-3.5 py-1.5 text-left text-[14.5px]"
                style={{
                  backgroundColor: active ? 'var(--bg)' : 'transparent',
                  color: active ? 'var(--accent)' : 'var(--ink)',
                  fontWeight: active ? 700 : 400,
                  borderLeft: active ? '2px solid var(--accent)' : '2px solid transparent',
                }}
              >
                <span className="flex min-w-0 items-baseline gap-2.5">
                  <span
                    className="font-mono-code w-[96px] shrink-0 whitespace-nowrap text-[12px]"
                    style={{ color: 'var(--ink-muted)' }}
                  >
                    {m.bookNumeral}
                  </span>
                  <span className="truncate">{m.englishTitle}</span>
                </span>
                <span className="font-mono-code shrink-0 text-[12px]" style={{ color: 'var(--ink-muted)' }}>
                  {m.counts.theorem}
                </span>
              </button>
            )
          })}
        </div>
      </aside>

      {/* Main Declaration Index */}
      <section className="min-w-0">
        {/* Tight single-row filter bar */}
        <div
          className="flex flex-wrap items-center justify-between gap-2 border-b px-3.5 py-2"
          style={{ borderColor: 'var(--rule)', backgroundColor: 'var(--bg)' }}
        >
          <div className="flex min-w-[220px] flex-1 items-center gap-2">
            <input
              ref={inputRef}
              type="text"
              value={searchQuery}
              onChange={(e) => onSearchChange(e.target.value)}
              placeholder="Filter by canon (1078, 1324, 1404), identifier, or text..."
              className="acad-input font-mono-code w-full max-w-lg"
            />
            {searchQuery && (
              <button
                type="button"
                onClick={() => onSearchChange('')}
                className="text-[13.5px] underline"
                style={{ color: 'var(--ink-muted)' }}
              >
                clear
              </button>
            )}
          </div>

          <div className="flex flex-wrap items-center gap-3">
            <div className="flex items-center gap-2.5 font-mono-code">
              {(['all', 'theorem', 'def', 'structure', 'inductive'] as const).map((k) => {
                const active = kindFilter === k
                return (
                  <button
                    key={k}
                    type="button"
                    onClick={() => setKindFilter(k)}
                    className="pb-0.5 text-[12.5px]"
                    style={{
                      color: active ? 'var(--accent)' : 'var(--ink-secondary)',
                      fontWeight: active ? 700 : 400,
                      borderBottom: active ? '1.5px solid var(--accent)' : '1.5px solid transparent',
                    }}
                  >
                    {k}
                  </button>
                )
              })}
            </div>

            <span className="font-mono-code text-[12.5px]" style={{ color: 'var(--ink-muted)' }}>
              {filtered.length} / {data.declarations.length}
            </span>
          </div>
        </div>

        {/* Selected module header line */}
        {activeMod && (
          <div
            className="flex flex-wrap items-baseline justify-between gap-2 border-b px-3.5 py-2 text-[15px]"
            style={{ borderColor: 'var(--rule)', backgroundColor: 'var(--bg-subtle)' }}
          >
            <div>
              <span className="font-bold" style={{ color: 'var(--ink)' }}>
                {activeMod.bookLabel} — {activeMod.englishTitle}
              </span>{' '}
              <span className="italic" style={{ color: 'var(--ink-secondary)' }}>
                ({activeMod.latinTitle})
              </span>{' '}
              <span className="font-mono-code text-[12.5px]" style={{ color: 'var(--accent)' }}>
                {activeMod.canonRange}
              </span>
            </div>
            <div className="font-mono-code text-[12px]" style={{ color: 'var(--ink-muted)' }}>
              {activeMod.fileName}
            </div>
          </div>
        )}

        {/* Dense hairline-delimited index rows */}
        {filtered.length === 0 ? (
          <div className="px-4 py-10 text-center text-[15px]" style={{ color: 'var(--ink-muted)' }}>
            No declarations match <code className="font-mono-code text-[13px]">"{searchQuery}"</code>
            {selectedModule !== 'ALL' && (
              <>
                {' '}in <code className="font-mono-code text-[13px]">{selectedModule}.lean</code>.{' '}
                <button
                  type="button"
                  onClick={() => onSelectModule('ALL')}
                  className="underline"
                  style={{ color: 'var(--accent)' }}
                >
                  Search all books
                </button>
              </>
            )}
          </div>
        ) : (
          <div>
            {filtered.slice(0, visibleLimit).map((decl) => (
              <IndexRow
                key={decl.id}
                decl={decl}
                expanded={expandedId === decl.id}
                onToggle={() => setExpandedId((cur) => (cur === decl.id ? null : decl.id))}
                onCanonClick={(num) => {
                  onSelectModule('ALL')
                  onSearchChange(num)
                }}
              />
            ))}

            {filtered.length > visibleLimit && (
              <div className="border-b px-4 py-3 text-center" style={{ borderColor: 'var(--rule)' }}>
                <button
                  type="button"
                  onClick={() => setVisibleLimit((v) => v + 80)}
                  className="btn-90s"
                >
                  Show more ({filtered.length - visibleLimit} remaining)
                </button>
              </div>
            )}
          </div>
        )}
      </section>
    </div>
  )
}
