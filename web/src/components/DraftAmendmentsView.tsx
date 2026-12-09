import React, { useMemo, useState } from 'react'
import type { CanonDataset, DossierProposalEntry } from '../types/canon'
import { LeanCodeBlock } from '../utils/leanHighlight'

interface DraftAmendmentsViewProps {
  data: CanonDataset
  onJumpToTheorem: (theoremName: string, moduleName?: string) => void
}

type TierFilter =
  | 'all'
  | 'tier1_mechanical_crossref'
  | 'tier2_vocare_harmonization'
  | 'tier3_dual_code_structural'
  | 'tier4_cross_instrument_safeguarding_discretion'
  | 'tier5_nonpenal_governance_dispensation'

const TIER_META: Record<
  Exclude<TierFilter, 'all'>,
  { part: string; buttonLabel: string; sectionTitle: string; shortTag: string }
> = {
  tier1_mechanical_crossref: {
    part: 'Part I',
    buttonLabel: 'Mechanical Cross-References',
    sectionTitle: 'Part I — Mechanical Cross-Reference Restorations',
    shortTag: 'PART I · CROSS-REF',
  },
  tier2_vocare_harmonization: {
    part: 'Part II',
    buttonLabel: 'Vocare Peccatores Harmonizations',
    sectionTitle: 'Part II — Post-2023 Vocare Peccatores Harmonizations',
    shortTag: 'PART II · PENAL',
  },
  tier3_dual_code_structural: {
    part: 'Part III',
    buttonLabel: 'Dual-Code Structural Proposals',
    sectionTitle: 'Part III — Dual-Code Structural & Lacuna Proposals',
    shortTag: 'PART III · STRUCTURAL',
  },
  tier4_cross_instrument_safeguarding_discretion: {
    part: 'Part IV',
    buttonLabel: 'Safeguarding & Discretion',
    sectionTitle: 'Part IV — Cross-Instrument Safeguarding & Penal Discretion Harmonization',
    shortTag: 'PART IV · SAFEGUARDING',
  },
  tier5_nonpenal_governance_dispensation: {
    part: 'Part V',
    buttonLabel: 'Non-Penal Governance & Dispensation',
    sectionTitle: 'Part V — Non-Penal Governance & Dispensation Harmonization',
    shortTag: 'PART V · NON-PENAL',
  },
}

const stripCanonLawPrefix = (mod: string) => mod.replace(/^CanonLaw\./, '')

const splitFullTheoremRef = (fullRef: string): { module: string; name: string } => {
  const cleaned = stripCanonLawPrefix(fullRef)
  const dot = cleaned.indexOf('.')
  if (dot === -1) return { module: 'AmendmentDossier', name: cleaned }
  return { module: cleaned.slice(0, dot), name: cleaned.slice(dot + 1) }
}

const renderBreakableIdent = (ident: string) => {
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

export const DraftAmendmentsView: React.FC<DraftAmendmentsViewProps> = ({
  data,
  onJumpToTheorem,
}) => {
  const dossier = data.amendmentDossier
  const [tierFilter, setTierFilter] = useState<TierFilter>('all')
  const [activeDrafts, setActiveDrafts] = useState<Record<string, boolean>>({})
  const [copiedEval, setCopiedEval] = useState(false)

  const proposals = dossier?.proposals ?? []

  const activeCount = useMemo(
    () => proposals.filter((p) => !!activeDrafts[p.id]).length,
    [proposals, activeDrafts]
  )

  const filteredProposals = useMemo(
    () =>
      tierFilter === 'all'
        ? proposals
        : proposals.filter((p) => p.tier === tierFilter),
    [proposals, tierFilter]
  )

  const groupedTiers = useMemo(() => {
    const order: Exclude<TierFilter, 'all'>[] = [
      'tier1_mechanical_crossref',
      'tier2_vocare_harmonization',
      'tier3_dual_code_structural',
      'tier4_cross_instrument_safeguarding_discretion',
      'tier5_nonpenal_governance_dispensation',
    ]
    return order
      .filter((t) => tierFilter === 'all' || tierFilter === t)
      .map((tierId) => ({
        tierId,
        meta: TIER_META[tierId],
        tierInfo: dossier?.tiers.find((t) => t.id === tierId),
        items: filteredProposals.filter((p) => p.tier === tierId),
      }))
      .filter((g) => g.items.length > 0)
  }, [dossier, tierFilter, filteredProposals])

  if (!dossier) {
    return (
      <div
        className="border p-5 text-[14.5px]"
        style={{ borderColor: 'var(--rule)', backgroundColor: 'var(--bg)' }}
      >
        Legislative amendment proposal dossier data is not loaded in this build.
      </div>
    )
  }

  const toggleDraft = (id: string, checked: boolean) =>
    setActiveDrafts((prev) => ({ ...prev, [id]: checked }))

  const applyAllVisible = () => {
    const next: Record<string, boolean> = { ...activeDrafts }
    for (const p of filteredProposals) next[p.id] = true
    setActiveDrafts(next)
  }

  const resetAll = () => setActiveDrafts({})

  const webSync = dossier.vatican_web_edition_sync_checklist
  const webSyncRef = splitFullTheoremRef(webSync.lean_verification_theorem)

  const dossierLeanSnippet = `import CanonLaw.AmendmentDossier
import CanonLaw.AmendmentDossierV2
import CanonLaw.AmendmentDossierV3

#check @CanonLaw.AmendmentDossier.dossier_exact_tier_counts
#check @CanonLaw.AmendmentDossier.zero_overlap_with_preserved_eastern_traditions
#check @CanonLaw.AmendmentDossier.web_edition_sync_exact_counts
#check @CanonLaw.AmendmentDossierV2.dossier_v2_exact_inventory
#check @CanonLaw.AmendmentDossierV2.v2_patches_preserve_all_universal_safety_floors
#check @CanonLaw.AmendmentDossierV3.dossier_v3_exact_inventory
#check @CanonLaw.AmendmentDossierV3.dossier_v3_zero_overlap_with_preserved_eastern_traditions
#check @CanonLaw.AmendmentDossierV3.v3_patches_preserve_all_four_nonpenal_safety_floors

#eval (CanonLaw.AmendmentDossier.allProposals.length +
       CanonLaw.AmendmentDossierV2.proposalsV2.length +
       CanonLaw.AmendmentDossierV3.proposalsV3.length,
       CanonLaw.AmendmentDossier.preservedEasternTraditions.length,
       CanonLaw.AmendmentDossier.webEditionSyncChecklist.length)
-- ⇒ (25, 12, 18)`

  const handleCopyLean = (e: React.MouseEvent) => {
    e.preventDefault()
    navigator.clipboard?.writeText(dossierLeanSnippet)
    setCopiedEval(true)
    setTimeout(() => setCopiedEval(false), 1600)
  }

  const renderProposalCard = (p: DossierProposalEntry) => {
    const isActive = !!activeDrafts[p.id]
    const hasBrokenItem = p.affected_crossrefs.some((c) => c.broken_structural_item)
    const tierMeta =
      TIER_META[p.tier as Exclude<TierFilter, 'all'>] ?? TIER_META.tier3_dual_code_structural

    return (
      <fieldset
        key={p.id}
        className="fieldset-90s"
        style={{ backgroundColor: 'var(--bg)' }}
      >
        <legend className="legend-90s">
          {p.id} — {p.canon_ref}
        </legend>

        <div className="space-y-3">
          {/* Header Row */}
          <div
            className="flex flex-wrap items-baseline justify-between gap-2 pb-2"
            style={{ borderBottom: '1px solid var(--rule)' }}
          >
            <div className="min-w-0 flex-1">
              <div className="flex flex-wrap items-center gap-2">
                <span className="text-[17px] font-bold" style={{ color: 'var(--ink)' }}>
                  {p.title}
                </span>
                <span className="rect-tag rect-tag-neutral">{p.code}</span>
                <span className="rect-tag rect-tag-neutral">{tierMeta.shortTag}</span>
                {hasBrokenItem && (
                  <span className="rect-tag rect-tag-fail">BROKEN ITEM TARGET</span>
                )}
              </div>
              <div
                className="mt-0.5 font-mono-code text-[12px]"
                style={{ color: 'var(--ink-muted)' }}
              >
                {p.canon_ref} · {p.origin_reform}
              </div>
            </div>

            <span
              className="shrink-0 font-mono-code text-[12.5px] font-bold uppercase tracking-wide"
              style={{ color: isActive ? 'var(--pass)' : 'var(--accent)' }}
            >
              {isActive ? 'Draft Active' : 'Current Law'}
            </span>
          </div>

          {/* Interactive Draft Toggle */}
          <div
            className="border px-3 py-2"
            style={{
              borderColor: 'var(--rule)',
              backgroundColor: 'var(--bg-inputs)',
            }}
          >
            <label className="check-row text-[14.5px]">
              <input
                type="checkbox"
                checked={isActive}
                onChange={(e) => toggleDraft(p.id, e.target.checked)}
              />
              <span
                className="font-bold"
                style={{ color: isActive ? 'var(--pass)' : 'var(--ink)' }}
              >
                Preview proposed statutory amendment (Textus Emendatus Propositus)
              </span>
            </label>
          </div>

          {/* Side-by-Side Verbatim Latin Comparison */}
          <div className="grid gap-4 md:grid-cols-2">
            <div
              className="min-w-0 border p-3"
              style={{
                borderColor: !isActive ? 'var(--accent)' : 'var(--rule)',
                backgroundColor: 'var(--bg)',
              }}
            >
              <div className="mb-1.5 flex items-center justify-between gap-2">
                <span
                  className="text-[13px] font-bold uppercase tracking-wide"
                  style={{ color: !isActive ? 'var(--accent)' : 'var(--ink-secondary)' }}
                >
                  Textus Vigens (Current Law)
                </span>
                {!isActive && <span className="rect-tag rect-tag-neutral">IN FORCE</span>}
              </div>
              <blockquote
                className="border-l-2 pl-3 text-[14px] italic leading-relaxed"
                style={{
                  borderColor: !isActive ? 'var(--accent)' : 'var(--rule)',
                  color: !isActive ? 'var(--ink)' : 'var(--ink-secondary)',
                }}
              >
                {p.textus_vigens}
              </blockquote>
            </div>

            <div
              className="min-w-0 border p-3"
              style={{
                borderColor: isActive ? 'var(--pass)' : 'var(--rule)',
                backgroundColor: 'var(--bg)',
              }}
            >
              <div className="mb-1.5 flex items-center justify-between gap-2">
                <span
                  className="text-[13px] font-bold uppercase tracking-wide"
                  style={{ color: isActive ? 'var(--pass)' : 'var(--ink-secondary)' }}
                >
                  Textus Emendatus Propositus (Draft)
                </span>
                {isActive && <span className="rect-tag rect-tag-pass">ACTIVE DRAFT</span>}
              </div>
              <blockquote
                className="border-l-2 pl-3 text-[14px] italic leading-relaxed"
                style={{
                  borderColor: isActive ? 'var(--pass)' : 'var(--rule)',
                  color: isActive ? 'var(--ink)' : 'var(--ink-secondary)',
                }}
              >
                {p.textus_emendatus}
              </blockquote>
            </div>
          </div>

          {/* Affected Cross-References & Statutory Delta */}
          {p.affected_crossrefs.length > 0 && (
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
                    style={{
                      borderBottom: '1px solid var(--ink)',
                      color: 'var(--ink-secondary)',
                    }}
                  >
                    <th className="py-1.5 pr-3 font-bold">Source</th>
                    <th className="py-1.5 pr-3 font-bold">Current Target</th>
                    <th className="py-1.5 pr-3 font-bold">Proposed Target</th>
                    <th className="py-1.5 font-bold">Legal Effect</th>
                  </tr>
                </thead>
                <tbody>
                  {p.affected_crossrefs.map((cr, idx) => (
                    <tr
                      key={`${p.id}-cr-${idx}`}
                      style={{
                        borderBottom:
                          idx < p.affected_crossrefs.length - 1
                            ? '1px solid var(--rule)'
                            : undefined,
                      }}
                    >
                      <td
                        className="py-2 pr-3 align-top font-mono-code text-[12.5px] font-bold"
                        style={{ color: 'var(--ink)' }}
                      >
                        {cr.source}
                      </td>
                      <td
                        className="py-2 pr-3 align-top font-mono-code text-[12.5px]"
                        style={{ color: 'var(--accent)' }}
                      >
                        {cr.stale_target}
                      </td>
                      <td
                        className="py-2 pr-3 align-top font-mono-code text-[12.5px] font-bold"
                        style={{ color: 'var(--pass)' }}
                      >
                        {cr.restored_target}
                      </td>
                      <td
                        className="py-2 align-top leading-relaxed"
                        style={{ color: 'var(--ink-secondary)' }}
                      >
                        {cr.drift_effect}
                      </td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
          )}

          {/* JCD Rationale & Zero-Regression Note */}
          <div className="space-y-1.5 text-[14.5px] leading-relaxed">
            <p style={{ color: 'var(--ink)' }}>
              <strong>Canonical Rationale: </strong>
              {p.jcd_rationale}
            </p>
            <p style={{ color: 'var(--ink-secondary)' }}>
              <strong style={{ color: 'var(--pass)' }}>Zero-Regression Safeguard: </strong>
              {p.zero_regression_note}
            </p>
          </div>

          {/* Clickable Lean 4 Witness & Patch Theorems */}
          <div className="flex flex-wrap items-center gap-x-4 gap-y-1.5 border-t pt-2.5 text-[13px]" style={{ borderColor: 'var(--rule)' }}>
            <span className="font-bold" style={{ color: 'var(--ink-secondary)' }}>
              Witness theorems:
            </span>
            {p.witness_theorems.map((t) => {
              const mod = stripCanonLawPrefix(t.module)
              return (
                <button
                  key={`${p.id}-w-${mod}-${t.name}`}
                  type="button"
                  onClick={() => onJumpToTheorem(t.name, mod)}
                  className="font-mono-code text-[12.5px] underline"
                  style={{ color: 'var(--accent)' }}
                >
                  {renderBreakableIdent(t.name)}
                  {'\u00A0'}↗
                </button>
              )
            })}
            <span className="font-bold" style={{ color: 'var(--ink-secondary)' }}>
              Patch &amp; invariant theorems:
            </span>
            {p.patch_theorems.map((t) => {
              const mod = stripCanonLawPrefix(t.module)
              return (
                <button
                  key={`${p.id}-p-${mod}-${t.name}`}
                  type="button"
                  onClick={() => onJumpToTheorem(t.name, mod)}
                  className="font-mono-code text-[12.5px] underline"
                  style={{ color: isActive ? 'var(--pass)' : 'var(--syn-type)' }}
                >
                  {renderBreakableIdent(t.name)}
                  {'\u00A0'}↗
                </button>
              )
            })}
          </div>
        </div>
      </fieldset>
    )
  }

  return (
    <div className="space-y-8">
      {/* Header & Summary Table */}
      <section className="space-y-4">
        <div className="border-b pb-2" style={{ borderColor: 'var(--ink)' }}>
          <h3 className="text-[19px] font-bold" style={{ color: 'var(--ink)' }}>
            Legislative Amendment Proposal Dossier
          </h3>
          <p className="text-[14.5px]" style={{ color: 'var(--ink-secondary)' }}>
            Formal legislative drafts for the 1983 Latin Code (CIC) and 1990 Eastern Code (CCEO) prepared for Dicastery for Legislative Texts review, strictly separated from non-legislative <code className="font-mono-code text-[13px]">vatican.va</code> web-edition synchronization lags and preserved Eastern Catholic traditions.
          </p>
          <p className="mt-1.5 text-[13.5px]" style={{ color: 'var(--ink-secondary)' }}>
            <strong style={{ color: 'var(--ink)' }}>Downloads: </strong>
            <a
              href="/downloads/AMENDMENT_PROPOSALS.md"
              target="_blank"
              rel="noopener noreferrer"
              className="underline"
              style={{ color: 'var(--accent)' }}
            >
              Amendment Dossier (MD)
            </a>
            {' · '}
            <a
              href="/downloads/amendment_proposals.json"
              target="_blank"
              rel="noopener noreferrer"
              className="underline"
              style={{ color: 'var(--accent)' }}
            >
              Machine-Readable Dossier (JSON)
            </a>
            {' · '}
            <a
              href="/downloads/REVIEW_BRIEF.md"
              target="_blank"
              rel="noopener noreferrer"
              className="underline"
              style={{ color: 'var(--accent)' }}
            >
              Canonist Review Brief (MD)
            </a>
            {' · '}
            <a
              href="/downloads/paper.pdf"
              target="_blank"
              rel="noopener noreferrer"
              className="underline"
              style={{ color: 'var(--accent)' }}
            >
              Paper (PDF)
            </a>
            {' · '}
            <a
              href="/downloads/paper.html"
              target="_blank"
              rel="noopener noreferrer"
              className="underline"
              style={{ color: 'var(--accent)' }}
            >
              Paper (HTML)
            </a>
            {' · '}
            <a
              href="/downloads/arxiv_bundle.tar.gz"
              target="_blank"
              rel="noopener noreferrer"
              className="underline"
              style={{ color: 'var(--accent)' }}
            >
              arXiv LaTeX Source (.tar.gz)
            </a>
          </p>
        </div>

        <div className="overflow-x-auto">
          <table
            className="w-full border-collapse text-left text-[14px]"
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
                <th className="py-2 pr-4 font-bold">Ledger Category</th>
                <th className="py-2 pr-4 font-bold">Count</th>
                <th className="py-2 pr-4 font-bold">Scope &amp; Composition</th>
                <th className="py-2 font-bold">Kernel Certificate</th>
              </tr>
            </thead>
            <tbody>
              <tr style={{ borderBottom: '1px solid var(--rule)' }}>
                <td className="py-2 pr-4 font-bold" style={{ color: 'var(--ink)' }}>
                  Legislative Amendment Proposals
                </td>
                <td className="py-2 pr-4 whitespace-nowrap font-mono-code font-bold" style={{ color: 'var(--accent)' }}>
                  {dossier.summary.total_legislative_proposals} drafts
                </td>
                <td className="py-2 pr-4" style={{ color: 'var(--ink-secondary)' }}>
                  {dossier.summary.tier1_mechanical_crossref_count} Mechanical Cross-Ref ({dossier.summary.tier1_cic_count} CIC + {dossier.summary.tier1_cceo_count} CCEO) · {dossier.summary.tier2_vocare_harmonization_count} Vocare Peccatores · {dossier.summary.tier3_dual_code_structural_count} Dual-Code Structural · {dossier.summary.tier4_cross_instrument_safeguarding_discretion_count ?? 4} Safeguarding &amp; Discretion · {dossier.summary.tier5_nonpenal_governance_dispensation_count ?? 4} Non-Penal Governance
                </td>
                <td className="py-2">
                  <div className="flex flex-col items-start gap-1">
                    <button
                      type="button"
                      onClick={() => onJumpToTheorem('dossier_exact_tier_counts', 'AmendmentDossier')}
                      className="font-mono-code text-[12px] underline"
                      style={{ color: 'var(--accent)' }}
                    >
                      dossier_exact_tier_counts{'\u00A0'}↗
                    </button>
                    <button
                      type="button"
                      onClick={() => onJumpToTheorem('dossier_v2_exact_inventory', 'AmendmentDossierV2')}
                      className="font-mono-code text-[12px] underline"
                      style={{ color: 'var(--accent)' }}
                    >
                      dossier_v2_exact_inventory{'\u00A0'}↗
                    </button>
                    <button
                      type="button"
                      onClick={() => onJumpToTheorem('dossier_v3_exact_inventory', 'AmendmentDossierV3')}
                      className="font-mono-code text-[12px] underline"
                      style={{ color: 'var(--accent)' }}
                    >
                      dossier_v3_exact_inventory{'\u00A0'}↗
                    </button>
                    <button
                      type="button"
                      onClick={() =>
                        onJumpToTheorem('v3_patches_preserve_all_four_nonpenal_safety_floors', 'AmendmentDossierV3')
                      }
                      className="font-mono-code text-[12px] underline"
                      style={{ color: 'var(--pass)' }}
                    >
                      v3_patches_preserve_all_four_nonpenal_safety_floors{'\u00A0'}↗
                    </button>
                  </div>
                </td>
              </tr>
              <tr style={{ borderBottom: '1px solid var(--rule)' }}>
                <td className="py-2 pr-4 font-bold" style={{ color: 'var(--ink)' }}>
                  Non-Legislative Web Sync Checklist
                </td>
                <td className="py-2 pr-4 whitespace-nowrap font-mono-code font-bold" style={{ color: 'var(--ink)' }}>
                  {dossier.summary.vatican_web_edition_lag_total_canons} canons
                </td>
                <td className="py-2 pr-4" style={{ color: 'var(--ink-secondary)' }}>
                  {dossier.summary.vatican_web_edition_lag_checkpoints} checkpoints ({dossier.summary.vatican_web_edition_lag_cic_canons} CIC + {dossier.summary.vatican_web_edition_lag_cceo_canons} CCEO already promulgated in AAS; HTML update only)
                </td>
                <td className="py-2">
                  <button
                    type="button"
                    onClick={() => onJumpToTheorem('web_edition_sync_exact_counts', 'AmendmentDossier')}
                    className="font-mono-code text-[12.5px] underline"
                    style={{ color: 'var(--accent)' }}
                  >
                    web_edition_sync_exact_counts{'\u00A0'}↗
                  </button>
                </td>
              </tr>
              <tr>
                <td className="py-2 pr-4 font-bold" style={{ color: 'var(--ink)' }}>
                  Preserved Eastern Traditions Exclusion
                </td>
                <td className="py-2 pr-4 whitespace-nowrap font-mono-code font-bold" style={{ color: 'var(--pass)' }}>
                  {dossier.summary.preserved_eastern_traditions_excluded} institutions
                </td>
                <td className="py-2 pr-4" style={{ color: 'var(--ink-secondary)' }}>
                  Authentic Eastern Catholic patrimonial disciplines explicitly protected from legislative homogenization (0 overlap with all {dossier.summary.total_legislative_proposals} drafts)
                </td>
                <td className="py-2">
                  <div className="flex flex-col items-start gap-1">
                    <button
                      type="button"
                      onClick={() =>
                        onJumpToTheorem('zero_overlap_with_preserved_eastern_traditions', 'AmendmentDossier')
                      }
                      className="font-mono-code text-[12px] underline"
                      style={{ color: 'var(--pass)' }}
                    >
                      zero_overlap_with_preserved_eastern_traditions{'\u00A0'}↗
                    </button>
                    <button
                      type="button"
                      onClick={() =>
                        onJumpToTheorem(
                          'dossier_v2_zero_overlap_with_preserved_eastern_traditions',
                          'AmendmentDossierV2'
                        )
                      }
                      className="font-mono-code text-[12px] underline"
                      style={{ color: 'var(--pass)' }}
                    >
                      dossier_v2_zero_overlap_with_preserved_eastern_traditions{'\u00A0'}↗
                    </button>
                    <button
                      type="button"
                      onClick={() =>
                        onJumpToTheorem(
                          'dossier_v3_zero_overlap_with_preserved_eastern_traditions',
                          'AmendmentDossierV3'
                        )
                      }
                      className="font-mono-code text-[12px] underline"
                      style={{ color: 'var(--pass)' }}
                    >
                      dossier_v3_zero_overlap_with_preserved_eastern_traditions{'\u00A0'}↗
                    </button>
                  </div>
                </td>
              </tr>
            </tbody>
          </table>
        </div>
      </section>

      {/* Tier Filter + Sandbox Controls */}
      <div
        className="flex flex-wrap items-center justify-between gap-2 border p-2.5"
        style={{ borderColor: 'var(--rule)', backgroundColor: 'var(--bg-subtle)' }}
      >
        <div className="flex flex-wrap items-center gap-1.5">
          <span className="mr-1 text-[14px] font-bold" style={{ color: 'var(--ink-secondary)' }}>
            Tier:
          </span>
          {(
            [
              ['all', 'All Proposals'],
              ['tier1_mechanical_crossref', TIER_META.tier1_mechanical_crossref.buttonLabel],
              ['tier2_vocare_harmonization', TIER_META.tier2_vocare_harmonization.buttonLabel],
              ['tier3_dual_code_structural', TIER_META.tier3_dual_code_structural.buttonLabel],
              [
                'tier4_cross_instrument_safeguarding_discretion',
                TIER_META.tier4_cross_instrument_safeguarding_discretion.buttonLabel,
              ],
              [
                'tier5_nonpenal_governance_dispensation',
                TIER_META.tier5_nonpenal_governance_dispensation.buttonLabel,
              ],
            ] as [TierFilter, string][]
          ).map(([id, label]) => (
            <button
              key={id}
              type="button"
              onClick={() => setTierFilter(id)}
              className={`btn-90s ${tierFilter === id ? 'btn-90s-active' : ''}`}
            >
              {label}
            </button>
          ))}
        </div>

        <div className="flex flex-wrap items-center gap-2">
          <span className="font-mono-code text-[12.5px]" style={{ color: 'var(--ink-secondary)' }}>
            {activeCount} of {proposals.length} active
          </span>
          <button type="button" onClick={applyAllVisible} className="btn-90s">
            Apply All Drafts
          </button>
          <button type="button" onClick={resetAll} className="btn-90s">
            Reset All Drafts
          </button>
        </div>
      </div>

      {/* Grouped Proposal Sections */}
      {groupedTiers.map((group) => (
        <section key={group.tierId} className="space-y-5">
          <div className="border-b pb-2" style={{ borderColor: 'var(--ink)' }}>
            <h4 className="text-[18px] font-bold" style={{ color: 'var(--ink)' }}>
              {group.meta.sectionTitle}
            </h4>
            {group.tierInfo && (
              <p className="text-[14px]" style={{ color: 'var(--ink-secondary)' }}>
                {group.tierInfo.description}
              </p>
            )}
          </div>

          <div className="flex flex-col gap-6">
            {group.items.map((p) => renderProposalCard(p))}
          </div>
        </section>
      ))}

      {/* Collapsible Part VI: Non-Legislative Vatican Web Edition Synchronization Checklist */}
      <details className="details-90s">
        <summary>
          <span className="details-caret flex flex-wrap items-center gap-2">
            <span className="font-bold">
              Part VI — Official vatican.va Latin Web Edition Synchronization Checklist
            </span>
            <span className="rect-tag rect-tag-neutral">NON-LEGISLATIVE WEB SYNC</span>
          </span>
          <span className="font-mono-code text-[12px]" style={{ color: 'var(--ink-muted)' }}>
            {webSync.total_lagging_canons} canons · {webSync.total_checkpoints} checkpoints
          </span>
        </summary>

        <div className="space-y-3 p-4">
          <p className="text-[14px] leading-relaxed" style={{ color: 'var(--ink-secondary)' }}>
            {webSync.maintenance_notice}
          </p>

          <div className="flex flex-wrap items-center gap-4 text-[13px]">
            <span className="font-bold" style={{ color: 'var(--ink-secondary)' }}>
              Verified counts:
            </span>
            <button
              type="button"
              onClick={() => onJumpToTheorem(webSyncRef.name, webSyncRef.module)}
              className="font-mono-code text-[12.5px] underline"
              style={{ color: 'var(--accent)' }}
            >
              {webSyncRef.name}
              {'\u00A0'}↗
            </button>
            <button
              type="button"
              onClick={() => onJumpToTheorem('web_edition_lags_only_2015_and_2022', 'AmendmentDossier')}
              className="font-mono-code text-[12.5px] underline"
              style={{ color: 'var(--accent)' }}
            >
              web_edition_lags_only_2015_and_2022{'\u00A0'}↗
            </button>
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
                  style={{
                    borderBottom: '1px solid var(--ink)',
                    color: 'var(--ink-secondary)',
                  }}
                >
                  <th className="py-1.5 pr-3 font-bold">ID</th>
                  <th className="py-1.5 pr-3 font-bold">Code</th>
                  <th className="py-1.5 pr-3 font-bold">Promulgated Enactment</th>
                  <th className="py-1.5 pr-3 font-bold">Canon Scope</th>
                  <th className="py-1.5 pr-3 text-right font-bold">Canons</th>
                  <th className="py-1.5 font-bold">Observed HTML Edition Lag</th>
                </tr>
              </thead>
              <tbody>
                {webSync.checkpoints.map((cp, idx) => (
                  <tr
                    key={cp.id}
                    style={{
                      borderBottom:
                        idx < webSync.checkpoints.length - 1 ? '1px solid var(--rule)' : undefined,
                    }}
                  >
                    <td className="py-1.5 pr-3 font-mono-code text-[12.5px] font-bold">
                      {cp.id}
                    </td>
                    <td className="py-1.5 pr-3">
                      <span className="rect-tag rect-tag-neutral">{cp.code}</span>
                    </td>
                    <td className="py-1.5 pr-3" style={{ color: 'var(--ink)' }}>
                      {cp.enactment} ({cp.enactment_year})
                    </td>
                    <td className="py-1.5 pr-3 font-mono-code text-[12.5px]">
                      {cp.canon_scope}
                    </td>
                    <td className="py-1.5 pr-3 text-right font-mono-code text-[12.5px] font-bold">
                      {cp.canon_count}
                    </td>
                    <td className="py-1.5" style={{ color: 'var(--ink-secondary)' }}>
                      {cp.evidence_note}
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        </div>
      </details>

      {/* Collapsible Part VII: Preserved Eastern Traditions Exclusion Ledger */}
      <details className="details-90s">
        <summary>
          <span className="details-caret flex flex-wrap items-center gap-2">
            <span className="font-bold">
              Part VII — Preserved Intentional Eastern Traditions Exclusion Ledger
            </span>
            <span className="rect-tag rect-tag-pass">ZERO OVERLAP VERIFIED</span>
          </span>
          <span className="font-mono-code text-[12px]" style={{ color: 'var(--ink-muted)' }}>
            {dossier.preserved_eastern_traditions.length} institutions
          </span>
        </summary>

        <div className="space-y-3 p-4">
          <p className="text-[14px] leading-relaxed" style={{ color: 'var(--ink-secondary)' }}>
            In accordance with Vatican II (<em>Orientalium Ecclesiarum</em>) and the constitutional autonomy of the Eastern Catholic Churches <em>sui iuris</em>, none of the {dossier.summary.total_legislative_proposals} legislative proposals above touches any of the {dossier.preserved_eastern_traditions.length} intentional Eastern patrimonial institutions catalogued below.
          </p>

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
                  style={{
                    borderBottom: '1px solid var(--ink)',
                    color: 'var(--ink-secondary)',
                  }}
                >
                  <th className="py-1.5 pr-3 font-bold">ID</th>
                  <th className="py-1.5 pr-3 font-bold">CCEO Reference</th>
                  <th className="py-1.5 pr-3 font-bold">Preserved Institution &amp; Rationale</th>
                  <th className="py-1.5 font-bold">Verified Lean Theorem</th>
                </tr>
              </thead>
              <tbody>
                {dossier.preserved_eastern_traditions.map((et, idx) => {
                  const ref = splitFullTheoremRef(et.lean_theorem)
                  return (
                    <tr
                      key={et.id}
                      style={{
                        borderBottom:
                          idx < dossier.preserved_eastern_traditions.length - 1
                            ? '1px solid var(--rule)'
                            : undefined,
                      }}
                    >
                      <td className="py-2 pr-3 align-top font-mono-code text-[12.5px] font-bold">
                        {et.id}
                      </td>
                      <td
                        className="py-2 pr-3 align-top font-mono-code text-[12.5px]"
                        style={{ color: 'var(--ink)' }}
                      >
                        {et.canon_ref}
                      </td>
                      <td className="py-2 pr-3 align-top">
                        <div className="font-bold" style={{ color: 'var(--ink)' }}>
                          {et.title}
                        </div>
                        <div className="mt-0.5 text-[13.5px]" style={{ color: 'var(--ink-secondary)' }}>
                          {et.rationale}
                        </div>
                      </td>
                      <td className="py-2 align-top">
                        <button
                          type="button"
                          onClick={() => onJumpToTheorem(ref.name, ref.module)}
                          className="font-mono-code text-[12px] underline"
                          style={{ color: 'var(--pass)' }}
                        >
                          {renderBreakableIdent(ref.name)}
                          {'\u00A0'}↗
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

      {/* Collapsible Lean 4 Kernel Verification Snippet */}
      <details className="details-90s">
        <summary>
          <span className="details-caret">
            Lean 4 <code className="font-mono-code text-[12.5px]">#check</code> &amp;{' '}
            <code className="font-mono-code text-[12.5px]">#eval</code> — CanonLaw.AmendmentDossier, V2 &amp; V3
          </span>
          <button
            type="button"
            onClick={handleCopyLean}
            className="btn-90s font-mono-code text-[11.5px]"
          >
            {copiedEval ? '✓ Copied' : 'Copy Lean'}
          </button>
        </summary>
        <div className="p-2.5">
          <LeanCodeBlock code={dossierLeanSnippet} />
        </div>
      </details>
    </div>
  )
}
