import React, { useEffect, useMemo, useState } from 'react'
import type {
  CanonDataset,
  CanonDeclaration,
  CitationGraphWebAsset,
  CoverageKind,
  EasternCoverageKind,
  FullLatinCanonEntry,
  FullLatinCorpusAsset,
} from '../types/canon'

let cachedLatinCorpusPromise: Promise<FullLatinCorpusAsset> | null = null
let cachedCitationGraphPromise: Promise<CitationGraphWebAsset> | null = null

function loadFullLatinCorpus(): Promise<FullLatinCorpusAsset> {
  if (!cachedLatinCorpusPromise) {
    cachedLatinCorpusPromise = fetch('./data/latin-corpus.json').then((res) => {
      if (!res.ok) {
        throw new Error(`HTTP ${res.status} loading ./data/latin-corpus.json`)
      }
      return res.json() as Promise<FullLatinCorpusAsset>
    })
  }
  return cachedLatinCorpusPromise
}

function loadCitationGraph(): Promise<CitationGraphWebAsset> {
  if (!cachedCitationGraphPromise) {
    cachedCitationGraphPromise = fetch('./data/citation-graph.json').then((res) => {
      if (!res.ok) {
        throw new Error(`HTTP ${res.status} loading ./data/citation-graph.json`)
      }
      return res.json() as Promise<CitationGraphWebAsset>
    })
  }
  return cachedCitationGraphPromise
}

type GraphInspectorTab = 'hubs' | 'drifts' | 'sccs' | 'webLags'

const GRAPH_TAG_META: Record<string, { label: string; tone: 'fail' | 'warn' | 'neutral' }> = {
  consensus: { label: 'CONSENSUS REQUIRED', tone: 'warn' },
  consilium: { label: 'CONSILIUM REQUIRED', tone: 'neutral' },
  threshold: { label: 'NUMERIC THRESHOLD', tone: 'neutral' },
  drift: { label: 'POST-2015 DRIFT', tone: 'fail' },
  scc: { label: 'TARJAN SCC', tone: 'warn' },
  'web-lag': { label: 'VATICAN.VA WEB LAG', tone: 'fail' },
}

interface CatalogLookupProps {
  data: CanonDataset
  onOpenModule: (mod: string) => void
  onSearchCanon: (canonNum: number) => void
  onJumpToTheorem?: (theoremName: string, moduleName?: string) => void
}

type CodeSelection = 'cic' | 'cceo'

const CIC_COVERAGE_META: Record<
  CoverageKind,
  { tag: string; label: string; tone: 'pass' | 'fail' | 'warn' | 'neutral'; formalized: boolean }
> = {
  formalizedLogic: {
    tag: 'FORMALIZED LOGIC',
    label: 'Formalized Executable Logic & Theorems',
    tone: 'pass',
    formalized: true,
  },
  formalizedBoundary: {
    tag: 'FORMALIZED BOUNDARY',
    label: 'Formalized Normative Boundary / Structural Scope',
    tone: 'warn',
    formalized: true,
  },
  pastoralOrExhortatory: {
    tag: 'PASTORAL',
    label: 'Pastoral / Exhortatory / Theological (No Decidable Rule)',
    tone: 'neutral',
    formalized: false,
  },
  particularLawDelegated: {
    tag: 'PARTICULAR LAW',
    label: 'Delegated to Particular Law / Conference / Statutes',
    tone: 'warn',
    formalized: false,
  },
}

const CCEO_COVERAGE_META: Record<
  EasternCoverageKind,
  { tag: string; label: string; tone: 'pass' | 'fail' | 'warn' | 'neutral'; direct: boolean }
> = {
  formalizedDualCode: {
    tag: 'DUAL-CODE LOGIC',
    label: 'Substantive CCEO Decision Logic, Divergences & Z3 Replay',
    tone: 'pass',
    direct: true,
  },
  formalizedEmpiricalAudit: {
    tag: 'EMPIRICAL AUDIT',
    label: 'Empirical Full-Corpus Cross-Reference & Verbatim Latin Audit',
    tone: 'warn',
    direct: true,
  },
  parallelToCICOnly: {
    tag: 'PARALLEL TO CIC',
    label: 'Substantive Norms Parallel to Formalized 1983 CIC Modules',
    tone: 'neutral',
    direct: false,
  },
  pastoralOrParticularLaw: {
    tag: 'PASTORAL / PART. LAW',
    label: 'Pastoral Exhortation or Delegated to Eastern Ius Particulare',
    tone: 'neutral',
    direct: false,
  },
}

const QUICK_CIC_CANONS: number[] = [10, 144, 1078, 1141, 1336, 1358, 1362, 1550, 1752]
const QUICK_CCEO_CANONS: number[] = [29, 149, 598, 694, 710, 795, 828, 1036, 1063, 1380, 1453, 1495]

const INCOMING_PREVIEW_LIMIT = 16

const EASTERN_PRIORITY_MODULES = new Set([
  'EasternChurches',
  'EasternCatalog',
  'EasternPatriarchal',
  'FullCorpusAudit',
  'AmendmentDossier',
  'ParticularLaw',
  'LatinAnchors',
  'Examples',
])

interface VerbatimLatinReaderProps {
  code: CodeSelection
  canonNum: number
  entry: FullLatinCanonEntry | null
  loading: boolean
  error: string | null
  graphAsset: CitationGraphWebAsset | null
  onSelectCanon: (target: number) => void
}

const VerbatimLatinReader: React.FC<VerbatimLatinReaderProps> = ({
  code,
  canonNum,
  entry,
  loading,
  error,
  graphAsset,
  onSelectCanon,
}) => {
  const [showAllIncoming, setShowAllIncoming] = useState(false)

  useEffect(() => {
    setShowAllIncoming(false)
  }, [code, canonNum])

  const codeUpper = code === 'cic' ? 'CIC' : 'CCEO'
  const nodeKey = `${codeUpper}:${canonNum}`
  const graphNode = graphAsset?.nodes?.[nodeKey] ?? null
  const matchingDrift =
    graphAsset?.drifts.find((d) => d.code === codeUpper && d.source === canonNum) ?? null
  const matchingScc =
    graphAsset?.sccs.find((s) => s.code === codeUpper && s.canons.includes(canonNum)) ?? null
  const matchingWebLag =
    graphAsset?.webLags.find((w) => w.code === codeUpper && w.canon === canonNum) ?? null

  const isMitisOverlay = code === 'cceo' && canonNum >= 1357 && canonNum <= 1377
  const outgoingList = graphNode?.out ?? entry?.out ?? []
  const incomingList = graphNode?.inc ?? entry?.inc ?? []
  const visibleIncoming = showAllIncoming
    ? incomingList
    : incomingList.slice(0, INCOMING_PREVIEW_LIMIT)
  const hiddenIncomingCount = Math.max(0, incomingList.length - visibleIncoming.length)
  const extraGraphTags = (graphNode?.tags ?? []).filter((t) => t !== 'invalidity')
  const hasInvalidity = Boolean(entry?.inv || graphNode?.tags.includes('invalidity'))

  return (
    <div
      id="canon-reader-card"
      className="mt-3 px-3.5 py-3"
      style={{
        borderTop: '2px solid var(--ink)',
        borderBottom: '2px solid var(--ink)',
        backgroundColor: 'var(--bg)',
      }}
    >
      <div
        className="flex flex-wrap items-center justify-between gap-2 border-b pb-1.5"
        style={{ borderColor: 'var(--rule-subtle)' }}
      >
        <div className="flex flex-wrap items-baseline gap-2">
          <span className="text-[13.5px] font-bold" style={{ color: 'var(--ink)' }}>
            Official Vatican Latin Text
          </span>
          <span className="font-mono-code text-[12px]" style={{ color: 'var(--ink-muted)' }}>
            {code === 'cic' ? `CIC 1983 · Can. ${canonNum}` : `CCEO 1990 · Can. ${canonNum}`}
          </span>
          {graphNode && (
            <span className="font-mono-code text-[11.5px]" style={{ color: 'var(--ink-muted)' }}>
              · {graphNode.book} · out {outgoingList.length} / in {incomingList.length}
            </span>
          )}
        </div>

        <div className="flex flex-wrap items-center gap-1.5">
          {hasInvalidity && (
            <span className="rect-tag rect-tag-fail">
              {code === 'cic' ? 'EXPLICIT INVALIDITY · CIC c. 10' : 'EXPLICIT INVALIDITY · CCEO c. 1495'}
            </span>
          )}
          {extraGraphTags.map((tag) => {
            const meta = GRAPH_TAG_META[tag]
            if (!meta) return null
            return (
              <span key={tag} className={`rect-tag rect-tag-${meta.tone}`}>
                {meta.label}
              </span>
            )
          })}
          {isMitisOverlay && (
            <span className="rect-tag rect-tag-warn">2015 MITIS ET MISERICORS OVERLAY</span>
          )}
        </div>
      </div>

      <div className="mt-2.5">
        {loading ? (
          <p className="text-[14.5px] italic" style={{ color: 'var(--ink-muted)' }}>
            Loading official Vatican Latin corpus (3,298 canons)…
          </p>
        ) : error ? (
          <p className="text-[14px]" style={{ color: 'var(--accent)' }}>
            Unable to load verbatim Latin corpus: {error}
          </p>
        ) : entry ? (
          <p
            className="text-[15.5px] italic leading-relaxed"
            style={{ color: 'var(--ink)' }}
          >
            Can. {canonNum} — {entry.t}
          </p>
        ) : (
          <p className="text-[14px] italic" style={{ color: 'var(--ink-muted)' }}>
            No official Latin entry found for canon {canonNum}.
          </p>
        )}
      </div>

      {/* Inline Structural Anomaly Callouts from /data/citation-graph.json */}
      {(matchingDrift || matchingScc || matchingWebLag) && (
        <div className="mt-2.5 space-y-2">
          {matchingDrift && (
            <div
              className="border px-3 py-2 text-[13px] leading-snug"
              style={{ borderColor: 'var(--accent)', backgroundColor: 'var(--bg-subtle)' }}
            >
              <div className="flex flex-wrap items-center gap-2">
                <span className="rect-tag rect-tag-fail">POST-2015 STATUTORY DRIFT</span>
                {matchingDrift.brokenItem && (
                  <span className="rect-tag rect-tag-fail">BROKEN STRUCTURAL ITEM</span>
                )}
                <span className="font-mono-code text-[12px] font-bold" style={{ color: 'var(--ink)' }}>
                  {matchingDrift.sourceRef}: cites {matchingDrift.citedTarget} → expected{' '}
                  {matchingDrift.expectedTarget} ({matchingDrift.proposalId})
                </span>
              </div>
              <p className="mt-1" style={{ color: 'var(--ink-secondary)' }}>
                {matchingDrift.issue}{' '}
                <button
                  type="button"
                  onClick={() => onSelectCanon(matchingDrift.target)}
                  className="cursor-pointer font-mono-code text-[12px] font-bold underline"
                  style={{ color: 'var(--accent)' }}
                >
                  Inspect drifted target c. {matchingDrift.target} →
                </button>
              </p>
            </div>
          )}

          {matchingScc && (
            <div
              className="border px-3 py-2 text-[13px] leading-snug"
              style={{ borderColor: 'var(--rule-strong)', backgroundColor: 'var(--bg-subtle)' }}
            >
              <div className="flex flex-wrap items-center gap-2">
                <span className="rect-tag rect-tag-warn">{matchingScc.id} · TARJAN SCC</span>
                <span className="font-bold" style={{ color: 'var(--ink)' }}>
                  {matchingScc.theme}
                </span>
              </div>
              <p className="mt-1" style={{ color: 'var(--ink-secondary)' }}>
                {matchingScc.resolution}{' '}
                {matchingScc.canons
                  .filter((c) => c !== canonNum)
                  .map((partner) => (
                    <button
                      key={partner}
                      type="button"
                      onClick={() => onSelectCanon(partner)}
                      className="cursor-pointer font-mono-code text-[12px] font-bold underline"
                      style={{ color: 'var(--accent)' }}
                    >
                      Inspect partner c. {partner} →
                    </button>
                  ))}
              </p>
            </div>
          )}

          {matchingWebLag && (
            <div
              className="border px-3 py-2 text-[13px] leading-snug"
              style={{ borderColor: 'var(--rule-strong)', backgroundColor: 'var(--bg-subtle)' }}
            >
              <div className="flex flex-wrap items-center gap-2">
                <span className="rect-tag rect-tag-fail">
                  {matchingWebLag.checkpointId} · VATICAN.VA WEB LAG
                </span>
                <span className="font-bold" style={{ color: 'var(--ink)' }}>
                  {matchingWebLag.year} {matchingWebLag.instrument}
                </span>
              </div>
              <p className="mt-1" style={{ color: 'var(--ink-secondary)' }}>
                {matchingWebLag.detail}
              </p>
            </div>
          )}
        </div>
      )}

      {(entry || graphNode) && (
        <div
          className="mt-2.5 space-y-2 border-t pt-2.5 text-[13px]"
          style={{ borderColor: 'var(--rule-subtle)' }}
        >
          <div className="flex flex-wrap items-center gap-1.5">
            <span className="font-bold" style={{ color: 'var(--ink-secondary)' }}>
              Cites · {outgoingList.length}:
            </span>
            {outgoingList.length > 0 ? (
              outgoingList.map((target) => (
                <button
                  key={target}
                  type="button"
                  onClick={() => onSelectCanon(target)}
                  className="btn-90s font-mono-code text-[11.5px]"
                >
                  c. {target}
                </button>
              ))
            ) : (
              <span className="font-mono-code text-[12px]" style={{ color: 'var(--ink-muted)' }}>
                none
              </span>
            )}
          </div>

          <div className="flex flex-wrap items-center gap-1.5">
            <span className="font-bold" style={{ color: 'var(--ink-secondary)' }}>
              Cited by · {incomingList.length}:
            </span>
            {incomingList.length > 0 ? (
              <>
                {visibleIncoming.map((src) => (
                  <button
                    key={src}
                    type="button"
                    onClick={() => onSelectCanon(src)}
                    className="btn-90s font-mono-code text-[11.5px]"
                  >
                    c. {src}
                  </button>
                ))}
                {hiddenIncomingCount > 0 && (
                  <button
                    type="button"
                    onClick={() => setShowAllIncoming(true)}
                    className="btn-90s ml-1 font-mono-code text-[11px]"
                  >
                    Show all {incomingList.length}
                  </button>
                )}
                {showAllIncoming && incomingList.length > INCOMING_PREVIEW_LIMIT && (
                  <button
                    type="button"
                    onClick={() => setShowAllIncoming(false)}
                    className="btn-90s ml-1 font-mono-code text-[11px]"
                  >
                    Show fewer
                  </button>
                )}
              </>
            ) : (
              <span className="font-mono-code text-[12px]" style={{ color: 'var(--ink-muted)' }}>
                none
              </span>
            )}
          </div>
        </div>
      )}
    </div>
  )
}

function parseCanonInput(raw: string): number | null {
  const m = raw.trim().match(/^(?:cc?\.?\s*)?(\d{1,4})$/i)
  if (!m) return null
  const n = parseInt(m[1], 10)
  return Number.isFinite(n) ? n : null
}

function formatRange(startCanon: number, endCanon: number): string {
  return startCanon === endCanon
    ? `c. ${startCanon}`
    : `cc. ${startCanon}–${endCanon}`
}

export const CatalogLookup: React.FC<CatalogLookupProps> = ({
  data,
  onOpenModule,
  onSearchCanon,
  onJumpToTheorem,
}) => {
  const catalog = data.catalog
  const easternCatalog = data.easternCatalog ?? null

  const [code, setCode] = useState<CodeSelection>('cic')
  const [cicLookupInput, setCicLookupInput] = useState<string>('1141')
  const [cceoLookupInput, setCceoLookupInput] = useState<string>('710')
  const [latinCorpus, setLatinCorpus] = useState<FullLatinCorpusAsset | null>(null)
  const [latinLoading, setLatinLoading] = useState<boolean>(true)
  const [latinError, setLatinError] = useState<string | null>(null)
  const [citationGraph, setCitationGraph] = useState<CitationGraphWebAsset | null>(null)
  const [graphTab, setGraphTab] = useState<GraphInspectorTab>('hubs')

  useEffect(() => {
    let active = true
    loadFullLatinCorpus()
      .then((asset) => {
        if (active) {
          setLatinCorpus(asset)
          setLatinLoading(false)
        }
      })
      .catch((err: unknown) => {
        if (active) {
          setLatinError(err instanceof Error ? err.message : String(err))
          setLatinLoading(false)
        }
      })
    loadCitationGraph()
      .then((graph) => {
        if (active) setCitationGraph(graph)
      })
      .catch(() => {
        // Non-blocking fallback to latin-corpus.json out/inc arrays
      })
    return () => {
      active = false
    }
  }, [])

  const jumpToGraphCanon = (targetCode: CodeSelection, canonNum: number) => {
    setCode(targetCode)
    if (targetCode === 'cic') {
      setCicLookupInput(String(canonNum))
    } else {
      setCceoLookupInput(String(canonNum))
    }
    requestAnimationFrame(() => {
      const el = document.getElementById('canon-reader-card')
      if (el) el.scrollIntoView({ behavior: 'smooth', block: 'center' })
    })
  }

  const [bookFilter, setBookFilter] = useState<number>(0) // 0 = all
  const [cicCoverageFilter, setCicCoverageFilter] = useState<
    'all' | 'formalized' | 'nonFormalized' | CoverageKind
  >('all')
  const [cicTableQuery, setCicTableQuery] = useState<string>('')

  const [titleFilter, setTitleFilter] = useState<number>(-1) // -1 = all; 0 = Prelim; 1..30 = Title I..XXX
  const [cceoCoverageFilter, setCceoCoverageFilter] = useState<
    'all' | 'direct' | EasternCoverageKind
  >('all')
  const [cceoTableQuery, setCceoTableQuery] = useState<string>('')

  const parsedCicCanon = useMemo(() => parseCanonInput(cicLookupInput), [cicLookupInput])
  const parsedCceoCanon = useMemo(() => parseCanonInput(cceoLookupInput), [cceoLookupInput])

  const matchedCicSection = useMemo(() => {
    if (!catalog || parsedCicCanon === null || parsedCicCanon < 1 || parsedCicCanon > 1752) return null
    return (
      catalog.sections.find(
        (s) => parsedCicCanon >= s.startCanon && parsedCicCanon <= s.endCanon
      ) ?? null
    )
  }, [catalog, parsedCicCanon])

  const matchedCceoSection = useMemo(() => {
    if (!easternCatalog || parsedCceoCanon === null || parsedCceoCanon < 1 || parsedCceoCanon > 1546) {
      return null
    }
    return (
      easternCatalog.sections.find(
        (s) => parsedCceoCanon >= s.startCanon && parsedCceoCanon <= s.endCanon
      ) ?? null
    )
  }, [easternCatalog, parsedCceoCanon])

  const citingCicDecls = useMemo<CanonDeclaration[]>(() => {
    if (parsedCicCanon === null || parsedCicCanon < 1 || parsedCicCanon > 1752) return []
    const hits = data.declarations.filter((d) => d.canonNumbers.includes(parsedCicCanon))
    return [...hits].sort((a, b) => {
      const aThm = a.kind === 'theorem' ? 0 : 1
      const bThm = b.kind === 'theorem' ? 0 : 1
      return aThm - bThm
    })
  }, [data.declarations, parsedCicCanon])

  const citingCceoDecls = useMemo<CanonDeclaration[]>(() => {
    if (parsedCceoCanon === null || parsedCceoCanon < 1 || parsedCceoCanon > 1546) return []
    const hits = data.declarations.filter((d) => d.canonNumbers.includes(parsedCceoCanon))
    return [...hits].sort((a, b) => {
      const aEast = EASTERN_PRIORITY_MODULES.has(a.module) ? 0 : 1
      const bEast = EASTERN_PRIORITY_MODULES.has(b.module) ? 0 : 1
      if (aEast !== bEast) return aEast - bEast
      const aThm = a.kind === 'theorem' ? 0 : 1
      const bThm = b.kind === 'theorem' ? 0 : 1
      return aThm - bThm
    })
  }, [data.declarations, parsedCceoCanon])

  const citingCicDeclCount = citingCicDecls.length
  const citingCceoDeclCount = citingCceoDecls.length

  const currentCicLatin = useMemo<FullLatinCanonEntry | null>(() => {
    if (!latinCorpus || parsedCicCanon === null) return null
    return latinCorpus.cic[String(parsedCicCanon)] ?? null
  }, [latinCorpus, parsedCicCanon])

  const currentCceoLatin = useMemo<FullLatinCanonEntry | null>(() => {
    if (!latinCorpus || parsedCceoCanon === null) return null
    return latinCorpus.cceo[String(parsedCceoCanon)] ?? null
  }, [latinCorpus, parsedCceoCanon])

  const filteredCicSections = useMemo(() => {
    if (!catalog) return []
    const q = cicTableQuery.trim().toLowerCase()
    const qCanon = parseCanonInput(cicTableQuery)

    return catalog.sections.filter((s) => {
      if (bookFilter !== 0 && s.bookNumber !== bookFilter) return false
      if (cicCoverageFilter === 'formalized') {
        if (s.coverageKind !== 'formalizedLogic' && s.coverageKind !== 'formalizedBoundary') return false
      } else if (cicCoverageFilter === 'nonFormalized') {
        if (
          s.coverageKind !== 'pastoralOrExhortatory' &&
          s.coverageKind !== 'particularLawDelegated'
        ) {
          return false
        }
      } else if (cicCoverageFilter !== 'all' && s.coverageKind !== cicCoverageFilter) {
        return false
      }

      if (!q) return true
      if (qCanon !== null && qCanon >= s.startCanon && qCanon <= s.endCanon) return true
      return (
        s.title.toLowerCase().includes(q) ||
        s.note.toLowerCase().includes(q) ||
        (s.module && s.module.toLowerCase().includes(q)) ||
        s.bookNumeral.toLowerCase().includes(q) ||
        s.bookLabel.toLowerCase().includes(q)
      )
    })
  }, [catalog, bookFilter, cicCoverageFilter, cicTableQuery])

  const filteredCceoSections = useMemo(() => {
    if (!easternCatalog) return []
    const q = cceoTableQuery.trim().toLowerCase()
    const qCanon = parseCanonInput(cceoTableQuery)

    return easternCatalog.sections.filter((s) => {
      if (titleFilter !== -1 && s.titleNumber !== titleFilter) return false
      if (cceoCoverageFilter === 'direct') {
        if (
          s.coverageKind !== 'formalizedDualCode' &&
          s.coverageKind !== 'formalizedEmpiricalAudit'
        ) {
          return false
        }
      } else if (cceoCoverageFilter !== 'all' && s.coverageKind !== cceoCoverageFilter) {
        return false
      }

      if (!q) return true
      if (qCanon !== null && qCanon >= s.startCanon && qCanon <= s.endCanon) return true
      return (
        s.heading.toLowerCase().includes(q) ||
        s.note.toLowerCase().includes(q) ||
        (s.module && s.module.toLowerCase().includes(q)) ||
        s.titleNumeral.toLowerCase().includes(q) ||
        s.titleLabel.toLowerCase().includes(q)
      )
    })
  }, [easternCatalog, titleFilter, cceoCoverageFilter, cceoTableQuery])

  if (!catalog) {
    return (
      <div className="mx-auto max-w-[1160px] px-4 py-6 text-[15px]">
        Catalog data unavailable. Re-run <code className="font-mono-code">npm run extract</code>.
      </div>
    )
  }

  const cicTotals = catalog.totals
  const cceoTotals = easternCatalog?.totals ?? null
  const combinedTotal = cicTotals.totalCanons + (cceoTotals?.totalCanons ?? 0)

  return (
    <div className="mx-auto max-w-[1200px] space-y-8 px-4 py-6">
      {/* Header */}
      <div className="border-b pb-3" style={{ borderColor: 'var(--rule)' }}>
        <h2 className="text-[22px] font-bold" style={{ color: 'var(--ink)' }}>
          Dual-Code Canon Coverage &amp; Verbatim Latin Reader
        </h2>
        <p className="text-[14.5px]" style={{ color: 'var(--ink-secondary)' }}>
          Official Vatican Latin text, cross-reference graph, and machine-checked zero-gap
          partitions of all {combinedTotal.toLocaleString()} universal canons of the Catholic
          Church parsed directly from{' '}
          <button
            type="button"
            onClick={() => onOpenModule('Catalog')}
            className="cursor-pointer font-mono-code text-[13px] underline"
            style={{ color: 'var(--accent)' }}
          >
            CanonLaw/Catalog.lean
          </button>{' '}
          (1983 CIC, cc. 1–1752) and{' '}
          <button
            type="button"
            onClick={() => onOpenModule('EasternCatalog')}
            className="cursor-pointer font-mono-code text-[13px] underline"
            style={{ color: 'var(--accent)' }}
          >
            CanonLaw/EasternCatalog.lean
          </button>{' '}
          (1990 CCEO, cc. 1–1546, incorporating the 2015 <em>Mitis et Misericors Iesus</em>{' '}
          overlay on cc. 1357–1377).
        </p>
      </div>

      {/* Dual-Code Switcher Strip */}
      <div
        className="flex flex-wrap items-center justify-between gap-2 border p-2.5"
        style={{ borderColor: 'var(--rule)', backgroundColor: 'var(--bg-subtle)' }}
      >
        <div className="flex flex-wrap items-center gap-2">
          <span className="text-[14px] font-bold" style={{ color: 'var(--ink-secondary)' }}>
            Code:
          </span>
          <button
            type="button"
            onClick={() => setCode('cic')}
            className={`btn-90s ${code === 'cic' ? 'btn-90s-active' : ''}`}
          >
            Latin Code (CIC)
          </button>
          <button
            type="button"
            onClick={() => setCode('cceo')}
            className={`btn-90s ${code === 'cceo' ? 'btn-90s-active' : ''}`}
          >
            Eastern Code (CCEO)
          </button>
        </div>

        <span className="font-mono-code text-[12.5px]" style={{ color: 'var(--ink-muted)' }}>
          {code === 'cic'
            ? `1983 CIC · cc. 1–1752 · ${cicTotals.sectionCount} sections`
            : `1990 CCEO · cc. 1–1546 · ${cceoTotals?.titleCount ?? 31} Titles · ${cceoTotals?.sectionCount ?? 114} sections`}
        </span>
      </div>

      {/* ═══════════════════════════════════════════════════════════════════ */}
      {/* 3,298-CANON CITATION GRAPH QUICK-INSPECTOR                         */}
      {/* ═══════════════════════════════════════════════════════════════════ */}
      {citationGraph && (
        <fieldset className="fieldset-90s" style={{ backgroundColor: 'var(--bg)' }}>
          <legend className="legend-90s">
            3,298-Canon Directed Citation Graph Inspector
          </legend>

          <div className="space-y-3">
            <div className="flex flex-wrap items-center justify-between gap-2">
              <div className="flex flex-wrap items-center gap-1.5">
                <span className="mr-1 text-[13.5px] font-bold" style={{ color: 'var(--ink-secondary)' }}>
                  Graph Filter:
                </span>
                {(
                  [
                    ['hubs', 'Top Hub Canons'],
                    ['drifts', 'Post-2015 Drifts'],
                    ['sccs', 'Tarjan SCCs'],
                    ['webLags', 'Web-Edition Lags'],
                  ] as [GraphInspectorTab, string][]
                ).map(([tabId, label]) => (
                  <button
                    key={tabId}
                    type="button"
                    onClick={() => setGraphTab(tabId)}
                    className={`btn-90s ${graphTab === tabId ? 'btn-90s-active' : ''}`}
                  >
                    {label}
                  </button>
                ))}
              </div>

              <div className="flex flex-wrap items-center gap-2 font-mono-code text-[12px]" style={{ color: 'var(--ink-muted)' }}>
                <span>
                  {citationGraph.meta.totalNodes.toLocaleString()} nodes ·{' '}
                  {citationGraph.meta.totalPointEdges} point /{' '}
                  {citationGraph.meta.totalAllEdgesInclRanges.toLocaleString()} all edges ·{' '}
                  {citationGraph.meta.driftCount} drifts · {citationGraph.meta.primarySize2SccCount} SCCs ·{' '}
                  {citationGraph.meta.webLagTotal} lags
                </span>
                <button
                  type="button"
                  onClick={() => onOpenModule('CitationGraphAudit')}
                  className="cursor-pointer underline"
                  style={{ color: 'var(--accent)' }}
                >
                  CitationGraphAudit.lean{'\u00A0'}↗
                </button>
              </div>
            </div>

            {graphTab === 'hubs' && (
              <div className="grid gap-4 md:grid-cols-2">
                {(
                  [
                    ['cic', 'Top CIC Citation Hubs (1983 Code)', citationGraph.topHubs.cic],
                    ['cceo', 'Top CCEO Citation Hubs (1990 Code)', citationGraph.topHubs.cceo],
                  ] as const
                ).map(([hubCode, heading, list]) => (
                  <div key={hubCode} className="min-w-0 overflow-x-auto">
                    <div className="mb-1 text-[13.5px] font-bold" style={{ color: 'var(--ink)' }}>
                      {heading}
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
                          <th className="py-1 pr-2 font-bold">#</th>
                          <th className="py-1 pr-2 font-bold">Canon</th>
                          <th className="py-1 pr-2 font-bold">Subject</th>
                          <th className="py-1 text-right font-bold">In / Out</th>
                        </tr>
                      </thead>
                      <tbody>
                        {list.slice(0, 10).map((h, idx) => (
                          <tr
                            key={`${hubCode}-${h.canon}`}
                            style={{
                              borderBottom: idx < 9 ? '1px solid var(--rule-subtle)' : undefined,
                            }}
                          >
                            <td className="py-1 pr-2 font-mono-code text-[11.5px]" style={{ color: 'var(--ink-muted)' }}>
                              {h.rank}
                            </td>
                            <td className="whitespace-nowrap py-1 pr-2">
                              <button
                                type="button"
                                onClick={() => jumpToGraphCanon(hubCode, h.canon)}
                                className="cursor-pointer font-mono-code text-[12px] font-bold underline"
                                style={{ color: 'var(--accent)' }}
                              >
                                {hubCode.toUpperCase()} c. {h.canon}
                              </button>
                            </td>
                            <td className="py-1 pr-2 leading-snug" style={{ color: 'var(--ink-secondary)' }}>
                              {h.label}
                            </td>
                            <td className="whitespace-nowrap py-1 text-right font-mono-code text-[11.5px]">
                              {h.allInDegree} / {h.allOutDegree}
                            </td>
                          </tr>
                        ))}
                      </tbody>
                    </table>
                  </div>
                ))}
              </div>
            )}

            {graphTab === 'drifts' && (
              <div className="overflow-x-auto">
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
                      <th className="py-1.5 pr-2 font-bold">Source Canon</th>
                      <th className="py-1.5 pr-2 font-bold">Drifted Target</th>
                      <th className="py-1.5 pr-2 font-bold">Expected Target</th>
                      <th className="py-1.5 pr-2 font-bold">Proposal</th>
                      <th className="py-1.5 font-bold">Statutory Drift Diagnosis</th>
                    </tr>
                  </thead>
                  <tbody>
                    {citationGraph.drifts.map((d, idx) => {
                      const cCode: CodeSelection = d.code === 'CIC' ? 'cic' : 'cceo'
                      return (
                        <tr
                          key={d.id}
                          style={{
                            borderBottom:
                              idx < citationGraph.drifts.length - 1
                                ? '1px solid var(--rule-subtle)'
                                : undefined,
                          }}
                        >
                          <td className="whitespace-nowrap py-1.5 pr-2 align-top">
                            <button
                              type="button"
                              onClick={() => jumpToGraphCanon(cCode, d.source)}
                              className="cursor-pointer font-mono-code text-[12px] font-bold underline"
                              style={{ color: 'var(--accent)' }}
                            >
                              {d.sourceRef}
                            </button>
                            {d.brokenItem && (
                              <div className="mt-0.5">
                                <span className="rect-tag rect-tag-fail">BROKEN ITEM</span>
                              </div>
                            )}
                          </td>
                          <td className="whitespace-nowrap py-1.5 pr-2 align-top">
                            <button
                              type="button"
                              onClick={() => jumpToGraphCanon(cCode, d.target)}
                              className="cursor-pointer font-mono-code text-[12px] underline"
                              style={{ color: 'var(--accent)' }}
                            >
                              {d.citedTarget}
                            </button>
                          </td>
                          <td className="whitespace-nowrap py-1.5 pr-2 align-top font-mono-code text-[12px] font-bold" style={{ color: 'var(--pass)' }}>
                            {d.expectedTarget}
                          </td>
                          <td className="whitespace-nowrap py-1.5 pr-2 align-top font-mono-code text-[11.5px]">
                            {d.proposalId}
                          </td>
                          <td className="py-1.5 align-top leading-snug" style={{ color: 'var(--ink-secondary)' }}>
                            {d.issue}
                          </td>
                        </tr>
                      )
                    })}
                  </tbody>
                </table>
              </div>
            )}

            {graphTab === 'sccs' && (
              <div className="overflow-x-auto">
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
                      <th className="py-1.5 pr-2 font-bold">SCC</th>
                      <th className="py-1.5 pr-2 font-bold">Mutually Citing Canons</th>
                      <th className="py-1.5 pr-2 font-bold">Coupling Theme</th>
                      <th className="py-1.5 font-bold">Canonical Resolution</th>
                    </tr>
                  </thead>
                  <tbody>
                    {citationGraph.sccs.map((s, idx) => {
                      const cCode: CodeSelection = s.code === 'CIC' ? 'cic' : 'cceo'
                      return (
                        <tr
                          key={s.id}
                          style={{
                            borderBottom:
                              idx < citationGraph.sccs.length - 1
                                ? '1px solid var(--rule-subtle)'
                                : undefined,
                          }}
                        >
                          <td className="whitespace-nowrap py-1.5 pr-2 align-top font-mono-code text-[12px] font-bold" style={{ color: 'var(--accent)' }}>
                            {s.id} · {s.code}
                          </td>
                          <td className="whitespace-nowrap py-1.5 pr-2 align-top">
                            <div className="flex flex-wrap gap-1.5">
                              {s.canons.map((cn) => (
                                <button
                                  key={cn}
                                  type="button"
                                  onClick={() => jumpToGraphCanon(cCode, cn)}
                                  className="btn-90s font-mono-code text-[11.5px]"
                                >
                                  {s.code} c. {cn}
                                </button>
                              ))}
                            </div>
                          </td>
                          <td className="py-1.5 pr-2 align-top font-bold" style={{ color: 'var(--ink)' }}>
                            {s.theme}
                          </td>
                          <td className="py-1.5 align-top leading-snug" style={{ color: 'var(--ink-secondary)' }}>
                            {s.resolution}
                          </td>
                        </tr>
                      )
                    })}
                  </tbody>
                </table>
              </div>
            )}

            {graphTab === 'webLags' && (
              <div className="space-y-2">
                <p className="text-[13px]" style={{ color: 'var(--ink-secondary)' }}>
                  All {citationGraph.webLags.length} deduplicated live{' '}
                  <code className="font-mono-code text-[12px]">vatican.va</code> HTML edition lags across{' '}
                  {citationGraph.meta.webLagCheckpoints} checkpoints ({citationGraph.meta.webLagCic} CIC +{' '}
                  {citationGraph.meta.webLagCceo} CCEO, including 1998 <em>Ad Tuendam Fidem</em> WL-19 on CCEO c. 598 §2). Select any canon to open its verbatim text and graph node:
                </p>
                <div className="flex flex-wrap gap-1.5">
                  {citationGraph.webLags.map((w) => {
                    const cCode: CodeSelection = w.code === 'CIC' ? 'cic' : 'cceo'
                    const is1998 = w.checkpointId === 'WL-19'
                    return (
                      <button
                        key={`${w.code}-${w.canon}`}
                        type="button"
                        onClick={() => jumpToGraphCanon(cCode, w.canon)}
                        className="btn-90s font-mono-code text-[11.5px]"
                        style={is1998 ? { borderColor: 'var(--accent)', color: 'var(--accent)', fontWeight: 700 } : undefined}
                        title={`${w.checkpointId} · ${w.year} ${w.instrument}: ${w.detail}`}
                      >
                        {w.code} c. {w.canon} · {w.checkpointId}
                      </button>
                    )
                  })}
                </div>
              </div>
            )}
          </div>
        </fieldset>
      )}

      {/* ═══════════════════════════════════════════════════════════════════ */}
      {/* LATIN CODE (1983 CIC, CANONS 1–1752)                               */}
      {/* ═══════════════════════════════════════════════════════════════════ */}
      {code === 'cic' && (
        <>
          {/* Section 1: Direct CIC Canon Number Lookup */}
          <fieldset className="fieldset-90s" style={{ backgroundColor: 'var(--bg-inputs)' }}>
            <legend className="legend-90s">CIC 1983 Canon Lookup</legend>

            <div className="space-y-3">
              <div className="flex flex-wrap items-center gap-2.5">
                <label
                  htmlFor="canon-lookup-input"
                  className="text-[14.5px] font-bold"
                  style={{ color: 'var(--ink)' }}
                >
                  Canon number:
                </label>
                <input
                  id="canon-lookup-input"
                  type="text"
                  value={cicLookupInput}
                  onChange={(e) => setCicLookupInput(e.target.value)}
                  placeholder="e.g. 1141"
                  className="acad-input font-mono-code w-28"
                />
                <span className="text-[13.5px]" style={{ color: 'var(--ink-muted)' }}>
                  CIC 1983 Canons 1 through 1752.
                </span>
              </div>

              <div className="flex flex-wrap items-center gap-1.5">
                <span
                  className="mr-1 text-[13.5px] font-bold"
                  style={{ color: 'var(--ink-secondary)' }}
                >
                  Examples:
                </span>
                {QUICK_CIC_CANONS.map((num) => (
                  <button
                    key={num}
                    type="button"
                    onClick={() => setCicLookupInput(String(num))}
                    className={`btn-90s font-mono-code ${parsedCicCanon === num ? 'btn-90s-active' : ''}`}
                  >
                    c. {num}
                  </button>
                ))}
              </div>

              {parsedCicCanon !== null &&
              parsedCicCanon >= 1 &&
              parsedCicCanon <= 1752 &&
              matchedCicSection ? (
                <div
                  className="border p-3"
                  style={{ borderColor: 'var(--rule-strong)', backgroundColor: 'var(--bg)' }}
                >
                  <div
                    className="flex flex-wrap items-baseline justify-between gap-2 border-b pb-2"
                    style={{ borderColor: 'var(--rule)' }}
                  >
                    <div className="flex flex-wrap items-baseline gap-2.5">
                      <span className="text-[18px] font-bold" style={{ color: 'var(--ink)' }}>
                        CIC Canon {parsedCicCanon}
                      </span>
                      <span
                        className="font-mono-code text-[12.5px]"
                        style={{ color: 'var(--ink-secondary)' }}
                      >
                        {matchedCicSection.bookLabel} ·{' '}
                        {formatRange(matchedCicSection.startCanon, matchedCicSection.endCanon)}
                      </span>
                    </div>
                    <span
                      className={`rect-tag rect-tag-${CIC_COVERAGE_META[matchedCicSection.coverageKind].tone}`}
                    >
                      {CIC_COVERAGE_META[matchedCicSection.coverageKind].tag}
                    </span>
                  </div>

                  <VerbatimLatinReader
                    code="cic"
                    canonNum={parsedCicCanon}
                    entry={currentCicLatin}
                    loading={latinLoading}
                    error={latinError}
                    graphAsset={citationGraph}
                    onSelectCanon={(target) => setCicLookupInput(String(target))}
                  />

                  <div className="mt-3 space-y-1.5 text-[14.5px]">
                    <div>
                      <span className="font-bold" style={{ color: 'var(--ink)' }}>
                        Section:{' '}
                      </span>
                      <span style={{ color: 'var(--ink)' }}>{matchedCicSection.title}</span>
                      <span
                        className="ml-2 font-mono-code text-[12.5px]"
                        style={{ color: 'var(--ink-muted)' }}
                      >
                        {matchedCicSection.canonCount}{' '}
                        {matchedCicSection.canonCount === 1 ? 'canon' : 'canons'}
                      </span>
                    </div>
                    <div>
                      <span className="font-bold" style={{ color: 'var(--ink)' }}>
                        Classification:{' '}
                      </span>
                      <span style={{ color: 'var(--ink-secondary)' }}>
                        {CIC_COVERAGE_META[matchedCicSection.coverageKind].label}
                      </span>
                    </div>
                    <div>
                      <span className="font-bold" style={{ color: 'var(--ink)' }}>
                        Scope Note:{' '}
                      </span>
                      <span style={{ color: 'var(--ink-secondary)' }}>{matchedCicSection.note}</span>
                    </div>
                  </div>

                  <div
                    className="mt-3 space-y-2 border-t pt-2.5"
                    style={{ borderColor: 'var(--rule)' }}
                  >
                    <div className="flex flex-wrap items-center gap-2">
                      {matchedCicSection.module ? (
                        <button
                          type="button"
                          onClick={() => onOpenModule(matchedCicSection.module!)}
                          className="btn-90s"
                        >
                          Inspect CanonLaw/{matchedCicSection.module}.lean{'\u00A0'}↗
                        </button>
                      ) : (
                        <span
                          className="font-mono-code text-[12.5px]"
                          style={{ color: 'var(--ink-muted)' }}
                        >
                          Primary Lean module: none (
                          {matchedCicSection.coverageKind === 'pastoralOrExhortatory'
                            ? 'pastoral / theological canon'
                            : 'delegated to particular law'}
                          )
                        </span>
                      )}

                      {citingCicDeclCount > 0 && (
                        <button
                          type="button"
                          onClick={() => onSearchCanon(parsedCicCanon)}
                          className="btn-90s"
                        >
                          View {citingCicDeclCount} Lean{' '}
                          {citingCicDeclCount === 1 ? 'declaration' : 'declarations'} citing c.{' '}
                          {parsedCicCanon}{'\u00A0'}↗
                        </button>
                      )}
                    </div>

                    {onJumpToTheorem && citingCicDecls.length > 0 && (
                      <div className="flex flex-wrap items-baseline gap-x-3 gap-y-1 text-[12.5px]">
                        <span className="font-bold" style={{ color: 'var(--ink-secondary)' }}>
                          Linked Lean 4 declarations:
                        </span>
                        {citingCicDecls.slice(0, 6).map((d) => (
                          <button
                            key={d.id}
                            type="button"
                            onClick={() => onJumpToTheorem(d.shortName, d.module)}
                            className="cursor-pointer font-mono-code text-[12px] underline"
                            style={{ color: 'var(--accent)' }}
                          >
                            {d.module}.{d.shortName}{'\u00A0'}↗
                          </button>
                        ))}
                      </div>
                    )}
                  </div>
                </div>
              ) : (
                <div
                  className="border px-3 py-2 text-[14px]"
                  style={{
                    borderColor: 'var(--rule)',
                    backgroundColor: 'var(--bg)',
                    color: 'var(--accent)',
                  }}
                >
                  Out of range: the 1983 Latin Code of Canon Law contains canons 1 through 1752.
                </div>
              )}
            </div>
          </fieldset>

          {/* Section 2: Distribution by Book */}
          <section>
            <div className="mb-3 flex flex-wrap items-baseline justify-between gap-2">
              <h3 className="text-[17px] font-bold" style={{ color: 'var(--ink)' }}>
                Distribution by Book
              </h3>
              <span className="text-[13.5px]" style={{ color: 'var(--ink-muted)' }}>
                Select a Book row to filter the statutory sections below.
              </span>
            </div>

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
                  <tr
                    className="font-bold"
                    style={{
                      borderBottom: '1px solid var(--ink)',
                      color: 'var(--ink-secondary)',
                    }}
                  >
                    <th className="px-3 py-2">Book</th>
                    <th className="px-3 py-2">Canons</th>
                    <th className="px-3 py-2 text-right">Total</th>
                    <th className="px-3 py-2 text-right">Formalized Logic</th>
                    <th className="px-3 py-2 text-right">Boundary</th>
                    <th className="px-3 py-2 text-right">Pastoral</th>
                    <th className="px-3 py-2 text-right">Part. Law</th>
                    <th className="px-3 py-2 text-right">Formalized</th>
                  </tr>
                </thead>
                <tbody>
                  {catalog.byBook.map((b) => {
                    const selected = bookFilter === b.number
                    return (
                      <tr
                        key={b.number}
                        onClick={() => setBookFilter(selected ? 0 : b.number)}
                        className="cursor-pointer"
                        style={{
                          borderBottom: '1px solid var(--rule-subtle)',
                          backgroundColor: selected ? 'var(--bg-inputs)' : 'transparent',
                        }}
                      >
                        <td className="px-3 py-1.5">
                          <span
                            className="font-bold underline"
                            style={{ color: selected ? 'var(--accent)' : 'var(--ink)' }}
                          >
                            Book {b.numeral}
                          </span>
                          <span className="ml-2" style={{ color: 'var(--ink-secondary)' }}>
                            {b.englishTitle}
                          </span>
                        </td>
                        <td
                          className="px-3 py-1.5 font-mono-code text-[12.5px]"
                          style={{ color: 'var(--ink-secondary)' }}
                        >
                          cc. {b.startCanon}–{b.endCanon}
                        </td>
                        <td className="px-3 py-1.5 text-right font-mono-code text-[12.5px] font-bold">
                          {b.totalCanons}
                        </td>
                        <td
                          className="px-3 py-1.5 text-right font-mono-code text-[12.5px]"
                          style={{ color: 'var(--pass)' }}
                        >
                          {b.formalizedLogic}
                        </td>
                        <td
                          className="px-3 py-1.5 text-right font-mono-code text-[12.5px]"
                          style={{ color: 'var(--syn-type)' }}
                        >
                          {b.formalizedBoundary}
                        </td>
                        <td
                          className="px-3 py-1.5 text-right font-mono-code text-[12.5px]"
                          style={{ color: 'var(--ink-secondary)' }}
                        >
                          {b.pastoralOrExhortatory}
                        </td>
                        <td
                          className="px-3 py-1.5 text-right font-mono-code text-[12.5px]"
                          style={{ color: 'var(--warn)' }}
                        >
                          {b.particularLawDelegated}
                        </td>
                        <td
                          className="px-3 py-1.5 text-right font-mono-code text-[12.5px] font-bold"
                          style={{ color: 'var(--pass)' }}
                        >
                          {b.formalizedTotal}/{b.totalCanons} ({b.formalizedPct}%)
                        </td>
                      </tr>
                    )
                  })}
                  <tr
                    className="font-bold"
                    style={{ backgroundColor: 'var(--bg-subtle)', color: 'var(--ink)' }}
                  >
                    <td className="px-3 py-2">Total</td>
                    <td className="px-3 py-2 font-mono-code text-[12.5px]">cc. 1–1752</td>
                    <td className="px-3 py-2 text-right font-mono-code text-[12.5px]">
                      {cicTotals.totalCanons.toLocaleString()}
                    </td>
                    <td
                      className="px-3 py-2 text-right font-mono-code text-[12.5px]"
                      style={{ color: 'var(--pass)' }}
                    >
                      {cicTotals.formalizedLogic.toLocaleString()}
                    </td>
                    <td
                      className="px-3 py-2 text-right font-mono-code text-[12.5px]"
                      style={{ color: 'var(--syn-type)' }}
                    >
                      {cicTotals.formalizedBoundary}
                    </td>
                    <td className="px-3 py-2 text-right font-mono-code text-[12.5px]">
                      {cicTotals.pastoralOrExhortatory}
                    </td>
                    <td className="px-3 py-2 text-right font-mono-code text-[12.5px]">
                      {cicTotals.particularLawDelegated}
                    </td>
                    <td
                      className="px-3 py-2 text-right font-mono-code text-[12.5px]"
                      style={{ color: 'var(--pass)' }}
                    >
                      {cicTotals.formalizedTotal.toLocaleString()}/
                      {cicTotals.totalCanons.toLocaleString()} ({cicTotals.formalizedPct}%)
                    </td>
                  </tr>
                </tbody>
              </table>
            </div>
          </section>

          {/* Section 3: CIC Statutory Sections Table */}
          <section>
            <div className="mb-3 flex flex-wrap items-center justify-between gap-2">
              <h3 className="text-[17px] font-bold" style={{ color: 'var(--ink)' }}>
                CIC Statutory Sections
              </h3>
              <span className="font-mono-code text-[12.5px]" style={{ color: 'var(--ink-muted)' }}>
                {filteredCicSections.length} of {catalog.sections.length}
              </span>
            </div>

            <div
              className="mb-2 flex flex-wrap items-center gap-2 border p-2.5"
              style={{ borderColor: 'var(--rule)', backgroundColor: 'var(--bg-subtle)' }}
            >
              <select
                value={bookFilter}
                onChange={(e) => setBookFilter(Number(e.target.value))}
                className="acad-select"
                aria-label="Filter by Book"
              >
                <option value={0}>All Books</option>
                {catalog.byBook.map((b) => (
                  <option key={b.number} value={b.number}>
                    Book {b.numeral} — {b.englishTitle}
                  </option>
                ))}
              </select>

              <select
                value={cicCoverageFilter}
                onChange={(e) =>
                  setCicCoverageFilter(
                    e.target.value as 'all' | 'formalized' | 'nonFormalized' | CoverageKind
                  )
                }
                className="acad-select"
                aria-label="Filter by Coverage Classification"
              >
                <option value="all">All classifications</option>
                <option value="formalized">Formalized only</option>
                <option value="formalizedLogic">Formalized logic</option>
                <option value="formalizedBoundary">Formalized boundary</option>
                <option value="nonFormalized">Pastoral &amp; particular law</option>
                <option value="pastoralOrExhortatory">Pastoral / exhortatory</option>
                <option value="particularLawDelegated">Delegated to particular law</option>
              </select>

              <input
                type="text"
                value={cicTableQuery}
                onChange={(e) => setCicTableQuery(e.target.value)}
                placeholder="Filter sections by title, canon, module, or note..."
                className="acad-input font-mono-code min-w-[240px] flex-1"
              />

              {(bookFilter !== 0 || cicCoverageFilter !== 'all' || cicTableQuery) && (
                <button
                  type="button"
                  onClick={() => {
                    setBookFilter(0)
                    setCicCoverageFilter('all')
                    setCicTableQuery('')
                  }}
                  className="btn-90s"
                >
                  Reset Filters
                </button>
              )}
            </div>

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
                  <tr
                    className="font-bold"
                    style={{
                      borderBottom: '1px solid var(--ink)',
                      color: 'var(--ink-secondary)',
                    }}
                  >
                    <th className="w-[110px] px-2.5 py-2">Canons</th>
                    <th className="w-[56px] px-2.5 py-2 text-right">Count</th>
                    <th className="w-[58px] px-2.5 py-2">Book</th>
                    <th className="px-2.5 py-2">Title &amp; Scholarly Scope Note</th>
                    <th className="w-[184px] px-2.5 py-2">Coverage</th>
                    <th className="w-[180px] px-2.5 py-2">Primary Module</th>
                  </tr>
                </thead>
                <tbody>
                  {filteredCicSections.map((s, idx) => {
                    const meta = CIC_COVERAGE_META[s.coverageKind]
                    return (
                      <tr
                        key={`${s.startCanon}-${s.endCanon}`}
                        className="align-top"
                        style={{
                          borderBottom:
                            idx === filteredCicSections.length - 1
                              ? undefined
                              : '1px solid var(--rule-subtle)',
                        }}
                      >
                        <td className="whitespace-nowrap px-2.5 py-1.5 font-mono-code text-[12.5px] font-bold">
                          <button
                            type="button"
                            onClick={() => {
                              setCicLookupInput(String(s.startCanon))
                              window.scrollTo({ top: 0 })
                            }}
                            className="cursor-pointer underline"
                            style={{ color: 'var(--accent)' }}
                          >
                            {formatRange(s.startCanon, s.endCanon)}
                          </button>
                        </td>
                        <td
                          className="px-2.5 py-1.5 text-right font-mono-code text-[12.5px]"
                          style={{ color: 'var(--ink-secondary)' }}
                        >
                          {s.canonCount}
                        </td>
                        <td
                          className="whitespace-nowrap px-2.5 py-1.5 font-mono-code text-[12.5px]"
                          style={{ color: 'var(--ink-secondary)' }}
                        >
                          {s.bookNumeral}
                        </td>
                        <td className="px-2.5 py-1.5">
                          <div className="font-bold" style={{ color: 'var(--ink)' }}>
                            {s.title}
                          </div>
                          <div
                            className="text-[13.5px] leading-snug"
                            style={{ color: 'var(--ink-secondary)' }}
                          >
                            {s.note}
                          </div>
                        </td>
                        <td className="whitespace-nowrap px-2.5 py-1.5">
                          <span className={`rect-tag rect-tag-${meta.tone}`}>{meta.tag}</span>
                        </td>
                        <td className="whitespace-nowrap px-2.5 py-1.5 font-mono-code text-[12.5px]">
                          {s.module ? (
                            <button
                              type="button"
                              onClick={() => onOpenModule(s.module!)}
                              className="cursor-pointer underline"
                              style={{ color: 'var(--accent)' }}
                            >
                              {s.module}.lean
                            </button>
                          ) : (
                            <span style={{ color: 'var(--ink-muted)' }}>—</span>
                          )}
                        </td>
                      </tr>
                    )
                  })}
                </tbody>
              </table>
            </div>
          </section>
        </>
      )}

      {/* ═══════════════════════════════════════════════════════════════════ */}
      {/* EASTERN CODE (1990 CCEO, CANONS 1–1546)                            */}
      {/* ═══════════════════════════════════════════════════════════════════ */}
      {code === 'cceo' && easternCatalog && cceoTotals && (
        <>
          {/* Section 1: Direct CCEO Canon Number Lookup */}
          <fieldset className="fieldset-90s" style={{ backgroundColor: 'var(--bg-inputs)' }}>
            <legend className="legend-90s">CCEO 1990 Canon Lookup</legend>

            <div className="space-y-3">
              <div className="flex flex-wrap items-center gap-2.5">
                <label
                  htmlFor="cceo-lookup-input"
                  className="text-[14.5px] font-bold"
                  style={{ color: 'var(--ink)' }}
                >
                  CCEO canon number:
                </label>
                <input
                  id="cceo-lookup-input"
                  type="text"
                  value={cceoLookupInput}
                  onChange={(e) => setCceoLookupInput(e.target.value)}
                  placeholder="e.g. 710"
                  className="acad-input font-mono-code w-28"
                />
                <span className="text-[13.5px]" style={{ color: 'var(--ink-muted)' }}>
                  CCEO 1990 Canons 1 through 1546 (Preliminary Canons + Titles I–XXX).
                </span>
              </div>

              <div className="flex flex-wrap items-center gap-1.5">
                <span
                  className="mr-1 text-[13.5px] font-bold"
                  style={{ color: 'var(--ink-secondary)' }}
                >
                  Examples:
                </span>
                {QUICK_CCEO_CANONS.map((num) => (
                  <button
                    key={num}
                    type="button"
                    onClick={() => setCceoLookupInput(String(num))}
                    className={`btn-90s font-mono-code ${parsedCceoCanon === num ? 'btn-90s-active' : ''}`}
                  >
                    c. {num}
                  </button>
                ))}
              </div>

              {parsedCceoCanon !== null &&
              parsedCceoCanon >= 1 &&
              parsedCceoCanon <= 1546 &&
              matchedCceoSection ? (
                <div
                  className="border p-3"
                  style={{ borderColor: 'var(--rule-strong)', backgroundColor: 'var(--bg)' }}
                >
                  <div
                    className="flex flex-wrap items-baseline justify-between gap-2 border-b pb-2"
                    style={{ borderColor: 'var(--rule)' }}
                  >
                    <div className="flex flex-wrap items-baseline gap-2.5">
                      <span className="text-[18px] font-bold" style={{ color: 'var(--ink)' }}>
                        CCEO Canon {parsedCceoCanon}
                      </span>
                      <span
                        className="font-mono-code text-[12.5px]"
                        style={{ color: 'var(--ink-secondary)' }}
                      >
                        {matchedCceoSection.titleLabel} ·{' '}
                        {formatRange(matchedCceoSection.startCanon, matchedCceoSection.endCanon)}
                      </span>
                    </div>
                    <span
                      className={`rect-tag rect-tag-${CCEO_COVERAGE_META[matchedCceoSection.coverageKind].tone}`}
                    >
                      {CCEO_COVERAGE_META[matchedCceoSection.coverageKind].tag}
                    </span>
                  </div>

                  <VerbatimLatinReader
                    code="cceo"
                    canonNum={parsedCceoCanon}
                    entry={currentCceoLatin}
                    loading={latinLoading}
                    error={latinError}
                    graphAsset={citationGraph}
                    onSelectCanon={(target) => setCceoLookupInput(String(target))}
                  />

                  <div className="mt-3 space-y-1.5 text-[14.5px]">
                    <div>
                      <span className="font-bold" style={{ color: 'var(--ink)' }}>
                        Section:{' '}
                      </span>
                      <span style={{ color: 'var(--ink)' }}>{matchedCceoSection.heading}</span>
                      <span
                        className="ml-2 font-mono-code text-[12.5px]"
                        style={{ color: 'var(--ink-muted)' }}
                      >
                        {matchedCceoSection.canonCount}{' '}
                        {matchedCceoSection.canonCount === 1 ? 'canon' : 'canons'}
                      </span>
                    </div>
                    <div>
                      <span className="font-bold" style={{ color: 'var(--ink)' }}>
                        Classification:{' '}
                      </span>
                      <span style={{ color: 'var(--ink-secondary)' }}>
                        {CCEO_COVERAGE_META[matchedCceoSection.coverageKind].label}
                      </span>
                    </div>
                    <div>
                      <span className="font-bold" style={{ color: 'var(--ink)' }}>
                        Scope Note:{' '}
                      </span>
                      <span style={{ color: 'var(--ink-secondary)' }}>
                        {matchedCceoSection.note}
                      </span>
                    </div>
                  </div>

                  <div
                    className="mt-3 space-y-2 border-t pt-2.5"
                    style={{ borderColor: 'var(--rule)' }}
                  >
                    <div className="flex flex-wrap items-center gap-2">
                      {matchedCceoSection.module ? (
                        <button
                          type="button"
                          onClick={() => onOpenModule(matchedCceoSection.module!)}
                          className="btn-90s"
                        >
                          Inspect CanonLaw/{matchedCceoSection.module}.lean{'\u00A0'}↗
                        </button>
                      ) : (
                        <button
                          type="button"
                          onClick={() => onOpenModule('EasternCatalog')}
                          className="btn-90s"
                        >
                          Inspect CanonLaw/EasternCatalog.lean{'\u00A0'}↗
                        </button>
                      )}

                      {citingCceoDeclCount > 0 && (
                        <button
                          type="button"
                          onClick={() => onSearchCanon(parsedCceoCanon)}
                          className="btn-90s"
                        >
                          View {citingCceoDeclCount} Lean{' '}
                          {citingCceoDeclCount === 1 ? 'declaration' : 'declarations'} citing c.{' '}
                          {parsedCceoCanon}{'\u00A0'}↗
                        </button>
                      )}
                    </div>

                    {onJumpToTheorem && citingCceoDecls.length > 0 && (
                      <div className="flex flex-wrap items-baseline gap-x-3 gap-y-1 text-[12.5px]">
                        <span className="font-bold" style={{ color: 'var(--ink-secondary)' }}>
                          Linked Lean 4 declarations:
                        </span>
                        {citingCceoDecls.slice(0, 6).map((d) => (
                          <button
                            key={d.id}
                            type="button"
                            onClick={() => onJumpToTheorem(d.shortName, d.module)}
                            className="cursor-pointer font-mono-code text-[12px] underline"
                            style={{ color: 'var(--accent)' }}
                          >
                            {d.module}.{d.shortName}{'\u00A0'}↗
                          </button>
                        ))}
                      </div>
                    )}
                  </div>
                </div>
              ) : (
                <div
                  className="border px-3 py-2 text-[14px]"
                  style={{
                    borderColor: 'var(--rule)',
                    backgroundColor: 'var(--bg)',
                    color: 'var(--accent)',
                  }}
                >
                  Out of range: the 1990 Code of Canons of the Eastern Churches contains canons 1
                  through 1546.
                </div>
              )}
            </div>
          </fieldset>

          {/* Section 2: Distribution by Official CCEO Title (Preliminary Canons + Titles I–XXX) */}
          <section className="space-y-3">
            <div className="flex flex-wrap items-baseline justify-between gap-2">
              <h3 className="text-[17px] font-bold" style={{ color: 'var(--ink)' }}>
                Distribution by Official CCEO Title
              </h3>
              <span className="text-[13.5px]" style={{ color: 'var(--ink-muted)' }}>
                Select any Title row to filter the CCEO statutory sections below.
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
                  <tr
                    className="font-bold"
                    style={{
                      borderBottom: '1px solid var(--ink)',
                      color: 'var(--ink-secondary)',
                    }}
                  >
                    <th className="px-2.5 py-2">Title</th>
                    <th className="px-2.5 py-2">Canons</th>
                    <th className="px-2.5 py-2 text-right">Total</th>
                    <th className="px-2.5 py-2 text-right">Dual-Code</th>
                    <th className="px-2.5 py-2 text-right">Emp. Audit</th>
                    <th className="px-2.5 py-2 text-right">Parallel CIC</th>
                    <th className="px-2.5 py-2 text-right">Past. / Part.</th>
                    <th className="px-2.5 py-2 text-right">Direct</th>
                  </tr>
                </thead>
                <tbody>
                  {easternCatalog.byTitle.map((t) => {
                    const selected = titleFilter === t.number
                    return (
                      <tr
                        key={t.titleKey}
                        onClick={() => setTitleFilter(selected ? -1 : t.number)}
                        className="cursor-pointer"
                        style={{
                          borderBottom: '1px solid var(--rule-subtle)',
                          backgroundColor: selected ? 'var(--bg-inputs)' : 'transparent',
                        }}
                      >
                        <td className="px-2.5 py-1.5">
                          <span
                            className="font-bold underline"
                            style={{ color: selected ? 'var(--accent)' : 'var(--ink)' }}
                          >
                            {t.label}
                          </span>
                          <span className="ml-2" style={{ color: 'var(--ink-secondary)' }}>
                            {t.englishTitle.replace(/^Title\s+[IVX]+:\s*/, '')}
                          </span>
                        </td>
                        <td
                          className="whitespace-nowrap px-2.5 py-1.5 font-mono-code text-[12px]"
                          style={{ color: 'var(--ink-secondary)' }}
                        >
                          {formatRange(t.startCanon, t.endCanon)}
                        </td>
                        <td className="px-2.5 py-1.5 text-right font-mono-code text-[12px] font-bold">
                          {t.totalCanons}
                        </td>
                        <td
                          className="px-2.5 py-1.5 text-right font-mono-code text-[12px]"
                          style={{ color: t.formalizedDualCode > 0 ? 'var(--pass)' : 'var(--ink-muted)' }}
                        >
                          {t.formalizedDualCode}
                        </td>
                        <td
                          className="px-2.5 py-1.5 text-right font-mono-code text-[12px]"
                          style={{ color: t.formalizedEmpiricalAudit > 0 ? 'var(--warn)' : 'var(--ink-muted)' }}
                        >
                          {t.formalizedEmpiricalAudit}
                        </td>
                        <td
                          className="px-2.5 py-1.5 text-right font-mono-code text-[12px]"
                          style={{ color: 'var(--ink-secondary)' }}
                        >
                          {t.parallelToCICOnly}
                        </td>
                        <td
                          className="px-2.5 py-1.5 text-right font-mono-code text-[12px]"
                          style={{ color: 'var(--ink-muted)' }}
                        >
                          {t.pastoralOrParticularLaw}
                        </td>
                        <td
                          className="whitespace-nowrap px-2.5 py-1.5 text-right font-mono-code text-[12px] font-bold"
                          style={{ color: t.directlyFormalizedTotal > 0 ? 'var(--pass)' : 'var(--ink-muted)' }}
                        >
                          {t.directlyFormalizedTotal}/{t.totalCanons} ({t.directlyFormalizedPct}%)
                        </td>
                      </tr>
                    )
                  })}
                  <tr
                    className="font-bold"
                    style={{ backgroundColor: 'var(--bg-subtle)', color: 'var(--ink)' }}
                  >
                    <td className="px-2.5 py-2">Total — 1990 CCEO</td>
                    <td className="px-2.5 py-2 font-mono-code text-[12px]">cc. 1–1546</td>
                    <td className="px-2.5 py-2 text-right font-mono-code text-[12px]">
                      {cceoTotals.totalCanons.toLocaleString()}
                    </td>
                    <td
                      className="px-2.5 py-2 text-right font-mono-code text-[12px]"
                      style={{ color: 'var(--pass)' }}
                    >
                      {cceoTotals.formalizedDualCode}
                    </td>
                    <td
                      className="px-2.5 py-2 text-right font-mono-code text-[12px]"
                      style={{ color: 'var(--warn)' }}
                    >
                      {cceoTotals.formalizedEmpiricalAudit}
                    </td>
                    <td className="px-2.5 py-2 text-right font-mono-code text-[12px]">
                      {cceoTotals.parallelToCICOnly}
                    </td>
                    <td className="px-2.5 py-2 text-right font-mono-code text-[12px]">
                      {cceoTotals.pastoralOrParticularLaw}
                    </td>
                    <td
                      className="whitespace-nowrap px-2.5 py-2 text-right font-mono-code text-[12px]"
                      style={{ color: 'var(--pass)' }}
                    >
                      {cceoTotals.directlyFormalizedTotal}/{cceoTotals.totalCanons.toLocaleString()}{' '}
                      ({cceoTotals.directlyFormalizedPct}%)
                    </td>
                  </tr>
                </tbody>
              </table>
            </div>

            {onJumpToTheorem && (
              <div className="flex flex-wrap items-center gap-x-4 gap-y-1 text-[13px]">
                <span className="font-bold" style={{ color: 'var(--ink-secondary)' }}>
                  Verified partition theorems:
                </span>
                {[
                  'all_1546_cceo_canons_covered',
                  'totalCCEOCanons_eq_1546',
                  'totalDualCodeCanons_eq_3298',
                  'cceo_title_spans_exact',
                  'cceo_exact_coverage_counts',
                ].map((thm) => (
                  <button
                    key={thm}
                    type="button"
                    onClick={() => onJumpToTheorem(thm, 'EasternCatalog')}
                    className="cursor-pointer font-mono-code text-[12px] underline"
                    style={{ color: 'var(--accent)' }}
                  >
                    {thm}{'\u00A0'}↗
                  </button>
                ))}
              </div>
            )}
          </section>

          {/* Section 3: CCEO Statutory Sections Table */}
          <section>
            <div className="mb-3 flex flex-wrap items-center justify-between gap-2">
              <h3 className="text-[17px] font-bold" style={{ color: 'var(--ink)' }}>
                CCEO Statutory Sections
              </h3>
              <span className="font-mono-code text-[12.5px]" style={{ color: 'var(--ink-muted)' }}>
                {filteredCceoSections.length} of {easternCatalog.sections.length}
              </span>
            </div>

            <div
              className="mb-2 flex flex-wrap items-center gap-2 border p-2.5"
              style={{ borderColor: 'var(--rule)', backgroundColor: 'var(--bg-subtle)' }}
            >
              <select
                value={titleFilter}
                onChange={(e) => setTitleFilter(Number(e.target.value))}
                className="acad-select max-w-[300px]"
                aria-label="Filter by CCEO Title"
              >
                <option value={-1}>All Titles</option>
                {easternCatalog.byTitle.map((t) => (
                  <option key={t.titleKey} value={t.number}>
                    {t.label} — {t.englishTitle.replace(/^Title\s+[IVX]+:\s*/, '')}
                  </option>
                ))}
              </select>

              <select
                value={cceoCoverageFilter}
                onChange={(e) =>
                  setCceoCoverageFilter(
                    e.target.value as 'all' | 'direct' | EasternCoverageKind
                  )
                }
                className="acad-select"
                aria-label="Filter by CCEO Coverage Classification"
              >
                <option value="all">All classifications</option>
                <option value="direct">Directly formalized or audited</option>
                <option value="formalizedDualCode">Dual-code formalized</option>
                <option value="formalizedEmpiricalAudit">Empirical audit</option>
                <option value="parallelToCICOnly">Parallel to CIC only</option>
                <option value="pastoralOrParticularLaw">Pastoral &amp; particular law</option>
              </select>

              <input
                type="text"
                value={cceoTableQuery}
                onChange={(e) => setCceoTableQuery(e.target.value)}
                placeholder="Filter CCEO sections by title, canon, module, or note..."
                className="acad-input font-mono-code min-w-[240px] flex-1"
              />

              {(titleFilter !== -1 || cceoCoverageFilter !== 'all' || cceoTableQuery) && (
                <button
                  type="button"
                  onClick={() => {
                    setTitleFilter(-1)
                    setCceoCoverageFilter('all')
                    setCceoTableQuery('')
                  }}
                  className="btn-90s"
                >
                  Reset Filters
                </button>
              )}
            </div>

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
                  <tr
                    className="font-bold"
                    style={{
                      borderBottom: '1px solid var(--ink)',
                      color: 'var(--ink-secondary)',
                    }}
                  >
                    <th className="w-[110px] px-2.5 py-2">Canons</th>
                    <th className="w-[56px] px-2.5 py-2 text-right">Count</th>
                    <th className="w-[74px] px-2.5 py-2">Title</th>
                    <th className="px-2.5 py-2">Heading &amp; Scholarly Scope Note</th>
                    <th className="w-[184px] px-2.5 py-2">Coverage</th>
                    <th className="w-[190px] px-2.5 py-2">Primary Module</th>
                  </tr>
                </thead>
                <tbody>
                  {filteredCceoSections.map((s, idx) => {
                    const meta = CCEO_COVERAGE_META[s.coverageKind]
                    return (
                      <tr
                        key={`${s.startCanon}-${s.endCanon}`}
                        className="align-top"
                        style={{
                          borderBottom:
                            idx === filteredCceoSections.length - 1
                              ? undefined
                              : '1px solid var(--rule-subtle)',
                        }}
                      >
                        <td className="whitespace-nowrap px-2.5 py-1.5 font-mono-code text-[12.5px] font-bold">
                          <button
                            type="button"
                            onClick={() => {
                              setCceoLookupInput(String(s.startCanon))
                              window.scrollTo({ top: 0 })
                            }}
                            className="cursor-pointer underline"
                            style={{ color: 'var(--accent)' }}
                          >
                            {formatRange(s.startCanon, s.endCanon)}
                          </button>
                        </td>
                        <td
                          className="px-2.5 py-1.5 text-right font-mono-code text-[12.5px]"
                          style={{ color: 'var(--ink-secondary)' }}
                        >
                          {s.canonCount}
                        </td>
                        <td
                          className="whitespace-nowrap px-2.5 py-1.5 font-mono-code text-[12.5px]"
                          style={{ color: 'var(--ink-secondary)' }}
                        >
                          {s.titleNumeral}
                        </td>
                        <td className="px-2.5 py-1.5">
                          <div className="font-bold" style={{ color: 'var(--ink)' }}>
                            {s.heading}
                          </div>
                          <div
                            className="text-[13.5px] leading-snug"
                            style={{ color: 'var(--ink-secondary)' }}
                          >
                            {s.note}
                          </div>
                        </td>
                        <td className="whitespace-nowrap px-2.5 py-1.5">
                          <span className={`rect-tag rect-tag-${meta.tone}`}>{meta.tag}</span>
                        </td>
                        <td className="whitespace-nowrap px-2.5 py-1.5 font-mono-code text-[12.5px]">
                          {s.module ? (
                            <button
                              type="button"
                              onClick={() => onOpenModule(s.module!)}
                              className="cursor-pointer underline"
                              style={{ color: 'var(--accent)' }}
                            >
                              {s.module}.lean
                            </button>
                          ) : (
                            <span style={{ color: 'var(--ink-muted)' }}>—</span>
                          )}
                        </td>
                      </tr>
                    )
                  })}
                </tbody>
              </table>
            </div>
          </section>
        </>
      )}
    </div>
  )
}
