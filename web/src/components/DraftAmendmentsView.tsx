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
  | 'tier6_consecrated_processual'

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
  tier6_consecrated_processual: {
    part: 'Part VI',
    buttonLabel: 'Consecrated & Processual',
    sectionTitle: 'Part VI — Consecrated Life & Processual Harmonization',
    shortTag: 'PART VI · CONSECRATED',
  },
}

const BRIDGE_TIER_TAG: Record<string, string> = {
  tier1MechanicalCrossref: 'TIER 1 · CROSS-REF',
  tier2VocareHarmonization: 'TIER 2 · PENAL',
  tier3DualCodeStructural: 'TIER 3 · STRUCTURAL',
  tier4SafeguardingDiscretion: 'TIER 4 · SAFEGUARDING',
  tier5NonPenalGovernance: 'TIER 5 · NON-PENAL',
  tier6ConsecratedProcessual: 'TIER 6 · CONSECRATED',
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
      'tier6_consecrated_processual',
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
  const certBridge = data.dossierCertificateBridge ?? null
  const finalBooksNewLags =
    data.finalBooksAuditReport?.web_edition_currency.newly_discovered_non_duplicate_lags ?? []

  const dossierLeanSnippet = `import CanonLaw.AmendmentDossier
import CanonLaw.AmendmentDossierV2
import CanonLaw.AmendmentDossierV3
import CanonLaw.AmendmentDossierV4
import CanonLaw.DossierCertificateBridge

#check @CanonLaw.AmendmentDossier.dossier_exact_tier_counts
#check @CanonLaw.AmendmentDossier.web_edition_sync_exact_counts
#check @CanonLaw.AmendmentDossierV2.dossier_v2_exact_inventory
#check @CanonLaw.AmendmentDossierV3.dossier_v3_exact_inventory
#check @CanonLaw.AmendmentDossierV4.dossier_v4_exact_inventory
#check @CanonLaw.AmendmentDossierV4.v4_patches_preserve_all_six_consecrated_and_processual_safety_floors
#check @CanonLaw.DossierCertificateBridge.all_28_proposals_have_verified_certificate_entries
#check @CanonLaw.DossierCertificateBridge.all_28_proposals_mapped_to_valid_smt_query_ids
#check @CanonLaw.DossierCertificateBridge.all_28_proposals_zero_overlap_with_12_eastern_traditions
#check @CanonLaw.DossierCertificateBridge.dossier_bridge_universal_soundness_certificate

#eval (CanonLaw.AmendmentDossier.allProposals.length +
       CanonLaw.AmendmentDossierV2.proposalsV2.length +
       CanonLaw.AmendmentDossierV3.proposalsV3.length +
       CanonLaw.AmendmentDossierV4.proposalsV4.length,
       CanonLaw.AmendmentDossier.preservedEasternTraditions.length,
       CanonLaw.AmendmentDossier.webEditionSyncChecklist.length)
-- ⇒ (28, 12, 18)`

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
                  {dossier.summary.tier1_mechanical_crossref_count} Mechanical Cross-Ref ({dossier.summary.tier1_cic_count} CIC + {dossier.summary.tier1_cceo_count} CCEO) · {dossier.summary.tier2_vocare_harmonization_count} Vocare Peccatores · {dossier.summary.tier3_dual_code_structural_count} Dual-Code Structural · {dossier.summary.tier4_cross_instrument_safeguarding_discretion_count ?? 4} Safeguarding &amp; Discretion · {dossier.summary.tier5_nonpenal_governance_dispensation_count ?? 4} Non-Penal Governance · {dossier.summary.tier6_consecrated_processual_count ?? 3} Consecrated &amp; Processual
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
                      onClick={() => onJumpToTheorem('dossier_v4_exact_inventory', 'AmendmentDossierV4')}
                      className="font-mono-code text-[12px] underline"
                      style={{ color: 'var(--accent)' }}
                    >
                      dossier_v4_exact_inventory{'\u00A0'}↗
                    </button>
                    <button
                      type="button"
                      onClick={() =>
                        onJumpToTheorem(
                          'v4_patches_preserve_all_six_consecrated_and_processual_safety_floors',
                          'AmendmentDossierV4'
                        )
                      }
                      className="font-mono-code text-[12px] underline"
                      style={{ color: 'var(--pass)' }}
                    >
                      v4_patches_preserve_all_six_consecrated_and_processual_safety_floors{'\u00A0'}↗
                    </button>
                  </div>
                </td>
              </tr>
              {certBridge && (
                <tr style={{ borderBottom: '1px solid var(--rule)' }}>
                  <td className="py-2 pr-4 font-bold" style={{ color: 'var(--ink)' }}>
                    Proof-Carrying Certificate Bridge
                  </td>
                  <td className="py-2 pr-4 whitespace-nowrap font-mono-code font-bold" style={{ color: 'var(--pass)' }}>
                    {certBridge.totalEntries}/{dossier.summary.total_legislative_proposals} linked
                  </td>
                  <td className="py-2 pr-4" style={{ color: 'var(--ink-secondary)' }}>
                    Every proposal (AP-1.1 through AP-6.3) constructively linked to a verified Lean 4 repair theorem, executable witness, and registered native <code className="font-mono-code text-[12px]">canon-smt</code> SAT/UNSAT pair (Q1–Q21)
                  </td>
                  <td className="py-2">
                    <div className="flex flex-col items-start gap-1">
                      <button
                        type="button"
                        onClick={() =>
                          onJumpToTheorem(
                            'all_28_proposals_have_verified_certificate_entries',
                            'DossierCertificateBridge'
                          )
                        }
                        className="font-mono-code text-[12px] underline"
                        style={{ color: 'var(--pass)' }}
                      >
                        all_28_proposals_have_verified_certificate_entries{'\u00A0'}↗
                      </button>
                      <button
                        type="button"
                        onClick={() =>
                          onJumpToTheorem(
                            'dossier_bridge_universal_soundness_certificate',
                            'DossierCertificateBridge'
                          )
                        }
                        className="font-mono-code text-[12px] underline"
                        style={{ color: 'var(--pass)' }}
                      >
                        dossier_bridge_universal_soundness_certificate{'\u00A0'}↗
                      </button>
                    </div>
                  </td>
                </tr>
              )}
              <tr style={{ borderBottom: '1px solid var(--rule)' }}>
                <td className="py-2 pr-4 font-bold" style={{ color: 'var(--ink)' }}>
                  Non-Legislative Web Sync Checklist
                </td>
                <td className="py-2 pr-4 whitespace-nowrap font-mono-code font-bold" style={{ color: 'var(--ink)' }}>
                  {dossier.summary.vatican_web_edition_lag_total_canons} canons
                </td>
                <td className="py-2 pr-4" style={{ color: 'var(--ink-secondary)' }}>
                  {dossier.summary.vatican_web_edition_lag_checkpoints} deduplicated 2015/2022 checkpoints ({dossier.summary.vatican_web_edition_lag_cic_canons} CIC + {dossier.summary.vatican_web_edition_lag_cceo_canons} CCEO already promulgated in AAS; HTML update only){finalBooksNewLags.length > 0 ? `; plus ${finalBooksNewLags.length} newly detected 1998 Ad Tuendam Fidem lag (CCEO c. 598 §2) in FinalBooksBlindAudit = ${dossier.summary.vatican_web_edition_lag_total_canons + finalBooksNewLags.length} distinct observed lags` : ''}
                </td>
                <td className="py-2">
                  <div className="flex flex-col items-start gap-1">
                    <button
                      type="button"
                      onClick={() => onJumpToTheorem('web_edition_sync_exact_counts', 'AmendmentDossier')}
                      className="font-mono-code text-[12px] underline"
                      style={{ color: 'var(--accent)' }}
                    >
                      web_edition_sync_exact_counts{'\u00A0'}↗
                    </button>
                    {finalBooksNewLags.length > 0 && (
                      <button
                        type="button"
                        onClick={() =>
                          onJumpToTheorem(
                            'web_edition_currency_new_1998_lag_and_deduplicated_2022_lags',
                            'FinalBooksBlindAudit'
                          )
                        }
                        className="font-mono-code text-[12px] underline"
                        style={{ color: 'var(--accent)' }}
                      >
                        web_edition_currency_new_1998_lag_and_deduplicated_2022_lags{'\u00A0'}↗
                      </button>
                    )}
                  </div>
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
                  Authentic Eastern Catholic patrimonial disciplines explicitly protected from legislative homogenization (0 overlap across all {dossier.summary.total_legislative_proposals} drafts in V1–V4)
                </td>
                <td className="py-2">
                  <div className="flex flex-col items-start gap-1">
                    <button
                      type="button"
                      onClick={() =>
                        onJumpToTheorem(
                          'all_28_proposals_zero_overlap_with_12_eastern_traditions',
                          'DossierCertificateBridge'
                        )
                      }
                      className="font-mono-code text-[12px] underline"
                      style={{ color: 'var(--pass)' }}
                    >
                      all_28_proposals_zero_overlap_with_12_eastern_traditions{'\u00A0'}↗
                    </button>
                    <button
                      type="button"
                      onClick={() =>
                        onJumpToTheorem(
                          'dossier_v4_zero_overlap_with_preserved_eastern_traditions',
                          'AmendmentDossierV4'
                        )
                      }
                      className="font-mono-code text-[12px] underline"
                      style={{ color: 'var(--pass)' }}
                    >
                      dossier_v4_zero_overlap_with_preserved_eastern_traditions{'\u00A0'}↗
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
              [
                'tier6_consecrated_processual',
                TIER_META.tier6_consecrated_processual.buttonLabel,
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

      {/* Collapsible Part VII: Proof-Carrying 28/28 Certificate Bridge */}
      {certBridge && (
        <details className="details-90s" open>
          <summary>
            <span className="details-caret flex flex-wrap items-center gap-2">
              <span className="font-bold">
                Part VII — Proof-Carrying Certificate Coverage Ledger
              </span>
              <span className="rect-tag rect-tag-pass">28 / 28 VERIFIED</span>
            </span>
            <span className="font-mono-code text-[12px]" style={{ color: 'var(--ink-muted)' }}>
              {certBridge.totalEntries} proposals × 42 native canon-smt checks
            </span>
          </summary>

          <div className="space-y-3 p-4">
            <p className="text-[14px] leading-relaxed" style={{ color: 'var(--ink-secondary)' }}>
              Constructively certified in{' '}
              <code className="font-mono-code text-[12.5px]">CanonLaw/DossierCertificateBridge.lean</code>:
              every single amendment draft (<code className="font-mono-code text-[12px]">AP-1.1</code> through{' '}
              <code className="font-mono-code text-[12px]">AP-6.3</code>) carries an executable boolean repair witness,
              a verified Lean 4 kernel repair theorem, and a registered native{' '}
              <code className="font-mono-code text-[12px]">canon-smt</code> SAT/UNSAT query pair across{' '}
              <code className="font-mono-code text-[12px]">Q1–Q21</code>.
            </p>

            <div className="flex flex-wrap items-center gap-x-4 gap-y-1 text-[13px]">
              <span className="font-bold" style={{ color: 'var(--ink-secondary)' }}>
                Master bridge certificates:
              </span>
              {(
                [
                  'dossier_tier_counts_exact',
                  'all_28_proposals_have_verified_certificate_entries',
                  'all_28_proposals_mapped_to_valid_smt_query_ids',
                  'all_28_proposals_zero_overlap_with_12_eastern_traditions',
                  'dossier_bridge_universal_soundness_certificate',
                ] as const
              ).map((thm) => (
                <button
                  key={thm}
                  type="button"
                  onClick={() => onJumpToTheorem(thm, 'DossierCertificateBridge')}
                  className="font-mono-code text-[12px] underline"
                  style={{ color: 'var(--pass)' }}
                >
                  {renderBreakableIdent(thm)}
                  {'\u00A0'}↗
                </button>
              ))}
            </div>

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
                  <tr
                    style={{
                      borderBottom: '1px solid var(--ink)',
                      color: 'var(--ink-secondary)',
                    }}
                  >
                    <th className="w-[10%] py-1.5 pr-2 font-bold">Draft</th>
                    <th className="w-[17%] py-1.5 pr-2 font-bold">Tier</th>
                    <th className="w-[24%] py-1.5 pr-3 font-bold">Target Canon(s)</th>
                    <th className="w-[16%] py-1.5 pr-2 font-bold">SMT Query Pair</th>
                    <th className="w-[33%] py-1.5 font-bold">Verified Lean Repair Theorem</th>
                  </tr>
                </thead>
                <tbody>
                  {certBridge.entries.map((entry, idx) => {
                    const thmRef = splitFullTheoremRef(entry.leanRepairTheorem)
                    return (
                      <tr
                        key={entry.proposalId}
                        style={{
                          borderBottom:
                            idx < certBridge.entries.length - 1
                              ? '1px solid var(--rule-subtle)'
                              : undefined,
                        }}
                      >
                        <td
                          className="whitespace-nowrap py-1.5 pr-2 align-top font-mono-code text-[12px] font-bold"
                          style={{ color: 'var(--accent)' }}
                        >
                          #{entry.proposalNumber} · {entry.proposalId}
                        </td>
                        <td className="py-1.5 pr-2 align-top">
                          <span className="rect-tag rect-tag-neutral">
                            {BRIDGE_TIER_TAG[entry.tier] ?? entry.tier}
                          </span>
                        </td>
                        <td
                          className="py-1.5 pr-3 align-top font-mono-code text-[11.5px]"
                          style={{ color: 'var(--ink)' }}
                        >
                          {entry.targetCanons}
                        </td>
                        <td className="whitespace-nowrap py-1.5 pr-2 align-top font-mono-code text-[11.5px]">
                          <span style={{ color: 'var(--warn)' }}>{entry.smtSatQueryId}</span>
                          {' / '}
                          <span style={{ color: 'var(--pass)' }}>{entry.smtUnsatQueryId}</span>
                        </td>
                        <td className="py-1.5 align-top">
                          <button
                            type="button"
                            onClick={() => onJumpToTheorem(thmRef.name, thmRef.module)}
                            className="cursor-pointer break-words text-left font-mono-code text-[11.5px] leading-snug underline [overflow-wrap:anywhere]"
                            style={{ color: 'var(--pass)' }}
                          >
                            {thmRef.module}.<wbr />
                            {renderBreakableIdent(thmRef.name)}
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
      )}

      {/* Collapsible Part VIII: Non-Legislative Vatican Web Edition Synchronization Checklist */}
      <details className="details-90s">
        <summary>
          <span className="details-caret flex flex-wrap items-center gap-2">
            <span className="font-bold">
              Part VIII — Official vatican.va Latin Web Edition Synchronization Checklist
            </span>
            <span className="rect-tag rect-tag-neutral">NON-LEGISLATIVE WEB SYNC</span>
          </span>
          <span className="font-mono-code text-[12px]" style={{ color: 'var(--ink-muted)' }}>
            {webSync.total_lagging_canons} deduplicated canons · {webSync.total_checkpoints} checkpoints
            {finalBooksNewLags.length > 0 ? ` (+${finalBooksNewLags.length} 1998 lag)` : ''}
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

          {finalBooksNewLags.length > 0 && (
            <div
              className="border p-3 text-[13.5px] leading-relaxed"
              style={{ borderColor: 'var(--rule)', backgroundColor: 'var(--bg-subtle)' }}
            >
              <strong style={{ color: 'var(--ink)' }}>
                Additional Non-Duplicate Historical Web Lag Detected in Final-Books Audit:{' '}
              </strong>
              {finalBooksNewLags.map((lag) => (
                <span key={lag.id} style={{ color: 'var(--ink-secondary)' }}>
                  <span className="font-mono-code text-[12px] font-bold" style={{ color: 'var(--accent)' }}>
                    {lag.id} ({lag.code} c. {lag.canon} §2)
                  </span>{' '}
                  — {lag.summary}{' '}
                </span>
              ))}
              Counting this 1998 omission alongside the {webSync.total_lagging_canons} deduplicated 2015/2022 canons
              above yields{' '}
              <strong>{webSync.total_lagging_canons + finalBooksNewLags.length} distinct observed web lags</strong>{' '}
              across the full 3,298-canon audit (
              <button
                type="button"
                onClick={() =>
                  onJumpToTheorem(
                    'web_edition_currency_new_1998_lag_and_deduplicated_2022_lags',
                    'FinalBooksBlindAudit'
                  )
                }
                className="font-mono-code text-[12px] underline"
                style={{ color: 'var(--accent)' }}
              >
                web_edition_currency_new_1998_lag_and_deduplicated_2022_lags{'\u00A0'}↗
              </button>
              ).
            </div>
          )}
        </div>
      </details>

      {/* Collapsible Part IX: Preserved Eastern Traditions Exclusion Ledger */}
      <details className="details-90s">
        <summary>
          <span className="details-caret flex flex-wrap items-center gap-2">
            <span className="font-bold">
              Part IX — Preserved Intentional Eastern Traditions Exclusion Ledger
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
            <code className="font-mono-code text-[12.5px]">#eval</code> — CanonLaw.AmendmentDossier, V2–V4 &amp; DossierCertificateBridge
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
