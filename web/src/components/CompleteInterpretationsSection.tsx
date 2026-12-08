import React, { useMemo, useState } from 'react'
import type { CanonDataset, OfficialInterpretationRecord } from '../types/canon'

interface CompleteInterpretationsSectionProps {
  data: CanonDataset
  onJumpToTheorem: (theoremName: string, moduleName?: string) => void
}

type CorpusFilter = 'all' | 'aas' | 'clarifications' | 'refinements'

const INSTRUMENT_META: Record<
  string,
  { tag: string; tone: 'pass' | 'warn' | 'fail' | 'neutral' }
> = {
  authenticPerModumLegis: { tag: 'AAS PER MODUM LEGIS', tone: 'pass' },
  officialDeclaration: { tag: 'DECLARATION (ART. 177)', tone: 'warn' },
  explanatoryNote: { tag: 'EXPLANATORY NOTE', tone: 'warn' },
  particularResponse: { tag: 'PARTICULAR RESPONSE', tone: 'neutral' },
  papalAllocution: { tag: 'PAPAL ALLOCUTION', tone: 'pass' },
}

const CROSSCHECK_META: Record<
  string,
  { tag: string; tone: 'pass' | 'warn' | 'fail' | 'neutral' }
> = {
  alignedWithExistingModule: { tag: 'ALIGNED', tone: 'pass' },
  refinesExistingModule: { tag: 'REFINES MODULE', tone: 'warn' },
  extendsNewCanonicalProvision: { tag: 'NEW PROVISION', tone: 'neutral' },
  supersededByPapalLegislation: { tag: 'SUPERSEDED', tone: 'fail' },
}

const ENTRY_THEOREM_MAP: Record<string, { name: string; module: string }> = {
  'AI-1984-c502-1a': { name: 'consultors_1984_tenure_and_minimum_threshold', module: 'AuthenticInterpretationsComplete' },
  'AI-1984-c502-1b': { name: 'consultors_1984_tenure_and_minimum_threshold', module: 'AuthenticInterpretationsComplete' },
  'AI-1984-c917': { name: 'eucharist_third_reception_illicit_without_viaticum', module: 'AuthenticInterpretations' },
  'AI-1984-c1686': { name: 'procedural_and_register_clarifications_sound', module: 'AuthenticInterpretationsComplete' },
  'AI-1985-c87-1': { name: 'bishop_cannot_dispense_two_catholics_form_1985', module: 'AuthenticInterpretationsComplete' },
  'AI-1985-c127-1': { name: 'superior_cannot_break_tie_for_consent_1985', module: 'AuthenticInterpretations' },
  'AI-1985-c455-1': { name: 'conference_executory_decree_requires_recognitio_and_two_thirds_1985', module: 'AuthenticInterpretationsComplete' },
  'AI-1986-c1673-3': { name: 'procedural_and_register_clarifications_sound', module: 'AuthenticInterpretationsComplete' },
  'AI-1986-c700-1': { name: 'canon700_1986_notification_and_recourse_forum', module: 'AuthenticInterpretationsComplete' },
  'AI-1986-c700-2': { name: 'canon700_1986_notification_and_recourse_forum', module: 'AuthenticInterpretationsComplete' },
  'AI-1986-c705-707': { name: 'religious_bishop_vs_rota_auditor_contrast_1986_1988', module: 'AuthenticInterpretationsComplete' },
  'AI-1986-c1522-1525': { name: 'procedural_and_register_clarifications_sound', module: 'AuthenticInterpretationsComplete' },
  'AI-1987-c951-1': { name: 'binated_stipend_ordinary_three_way_split_1987', module: 'AuthenticInterpretationsComplete' },
  'AI-1987-c1103': { name: 'canon1103_binds_non_catholics_1987', module: 'AuthenticInterpretations' },
  'AI-1987-c684-3': { name: 'canon684_3_covers_temporary_vow_religious_1987', module: 'AuthenticInterpretationsComplete' },
  'AI-1987-c767-1': { name: 'bishop_cannot_dispense_lay_homily_1987', module: 'AuthenticInterpretations' },
  'AI-1987-c830-3': { name: 'imprimatur_omitting_printed_notice_fails_1987', module: 'AuthenticInterpretationsComplete' },
  'AI-1987-c1737': { name: 'procedural_and_register_clarifications_sound', module: 'AuthenticInterpretationsComplete' },
  'AI-1988-c434-452': { name: 'episcopal_governance_ais_1988_1989_1991', module: 'AuthenticInterpretationsComplete' },
  'AI-1988-c705-707-rota': { name: 'religious_bishop_vs_rota_auditor_contrast_1986_1988', module: 'AuthenticInterpretationsComplete' },
  'AI-1988-c1398': { name: 'abortion_from_conception_by_any_means_1988', module: 'AuthenticInterpretations' },
  'AI-1988-c910-2': { name: 'extraordinary_minister_barred_when_unimpeded_ordinary_present_1988', module: 'AuthenticInterpretationsComplete' },
  'AI-1989-c509-1': { name: 'episcopal_governance_ais_1988_1989_1991', module: 'AuthenticInterpretationsComplete' },
  'AI-1989-c1263': { name: 'pontifical_religious_external_school_exempt_from_ordinary_tax_1989', module: 'AuthenticInterpretationsComplete' },
  'AI-1990-c119-1': { name: 'third_scrutiny_blank_ballots_contrast_1990', module: 'AuthenticInterpretationsComplete' },
  'AI-1991-c346-402': { name: 'episcopal_governance_ais_1988_1989_1991', module: 'AuthenticInterpretationsComplete' },
  'AI-1992-c230-2': { name: 'lay_altar_service_open_to_both_sexes_with_bishop_1992', module: 'AuthenticInterpretations' },
  'DECL-1997-c1394-1335': { name: 'married_cleric_c1335_just_cause_bar_1997', module: 'AuthenticInterpretationsComplete' },
  'NOTE-1997-c526': { name: 'complete_exact_book_distribution', module: 'AuthenticInterpretationsComplete' },
  'AI-1998-c964-2': { name: 'confessor_may_require_fixed_grille_despite_request_1998', module: 'AuthenticInterpretationsComplete' },
  'AI-1999-c1367': { name: 'profanation_without_throwing_still_desecration_1999', module: 'AuthenticInterpretations' },
  'DECL-2000-c915': { name: 'complete_exact_book_distribution', module: 'AuthenticInterpretationsComplete' },
  'NOTE-2005-c1681': { name: 'cross_check_partition_exact', module: 'AuthenticInterpretationsComplete' },
  'DECL-2006-defection': { name: 'cross_check_partition_exact', module: 'AuthenticInterpretationsComplete' },
  'DECL-2011-c1382': { name: 'complete_exact_book_distribution', module: 'AuthenticInterpretationsComplete' },
  'RESP-2015-15138-c1683': { name: 'brevior_consent_valid_iff_explicit_2015', module: 'AuthenticInterpretationsComplete' },
  'RESP-2015-15139-c1683': { name: 'brevior_consent_valid_iff_explicit_2015', module: 'AuthenticInterpretationsComplete' },
  'RESP-2015-15155-c1687-3': { name: 'metropolitan_brevior_appeal_oldest_see_2015', module: 'AuthenticInterpretations' },
  'RESP-2015-15182-c1688': { name: 'procedural_and_register_clarifications_sound', module: 'AuthenticInterpretationsComplete' },
  'AI-2016-c1041-4-5': { name: 'canon1041_4_5_binds_non_catholics_2016', module: 'AuthenticInterpretationsComplete' },
  'ALLOC-2017-c1687-1': { name: 'diocesan_administrator_cannot_pronounce_brevior_sentence', module: 'AuthenticInterpretations' },
  'RESP-2023-18135-c119-502': { name: 'diocesan_admin_election_requires_two_thirds_2023', module: 'AuthenticInterpretationsComplete' },
  'NOTE-2025-18626-c535': { name: 'baptismal_register_permitted_iff_not_erasure_2025', module: 'AuthenticInterpretationsComplete' },
}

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

export const CompleteInterpretationsSection: React.FC<CompleteInterpretationsSectionProps> = ({
  data,
  onJumpToTheorem,
}) => {
  const corpus = data.authenticInterpretationsComplete ?? null
  const [filter, setFilter] = useState<CorpusFilter>('all')
  const [bookFilter, setBookFilter] = useState<number>(0)
  const [query, setQuery] = useState<string>('')

  const filteredEntries = useMemo<OfficialInterpretationRecord[]>(() => {
    const entries = corpus?.entries ?? []
    const q = query.trim().toLowerCase()
    return entries.filter((e) => {
      if (filter === 'aas' && e.instrumentKind !== 'authenticPerModumLegis') return false
      if (filter === 'clarifications' && e.instrumentKind === 'authenticPerModumLegis') return false
      if (filter === 'refinements' && e.crossCheckKind !== 'refinesExistingModule') return false
      if (bookFilter !== 0 && e.bookNumber !== bookFilter) return false
      if (!q) return true
      return (
        e.id.toLowerCase().includes(q) ||
        e.officialCitation.toLowerCase().includes(q) ||
        e.canons.toLowerCase().includes(q) ||
        e.dubiumSummary.toLowerCase().includes(q) ||
        e.rulingSummary.toLowerCase().includes(q) ||
        e.crossCheckTarget.toLowerCase().includes(q) ||
        (e.crossCheckNuance && e.crossCheckNuance.toLowerCase().includes(q))
      )
    })
  }, [corpus, filter, bookFilter, query])

  if (!corpus) return null

  const { totals } = corpus

  return (
    <section className="space-y-4">
      <div className="border-b pb-2" style={{ borderColor: 'var(--ink)' }}>
        <h3 className="text-[18px] font-bold" style={{ color: 'var(--ink)' }}>
          Complete Official Authentic Interpretations &amp; Normative Clarifications Registry
        </h3>
        <p className="text-[14px]" style={{ color: 'var(--ink-secondary)' }}>
          Primary-source chronological registry parsed directly from{' '}
          <code className="font-mono-code text-[12.5px]">
            CanonLaw/AuthenticInterpretationsComplete.lean
          </code>
          : all {totals.aasDubiaCount} officially promulgated <em>per modum legis</em>{' '}
          <em>Acta Apostolicae Sedis</em> Authentic Interpretation <em>dubia</em> (28 decrees,
          1984–2016) across all seven Books of the 1983 CIC, together with{' '}
          {totals.curialClarificationsCount} official <em>Praedicate Evangelium</em> art. 177
          Normative Clarifications &amp; Papal Allocution (1997–2025, through April 7, 2025{' '}
          <em>AAS</em> 117 [2025] 409–411 on c. 535 Baptismal Registers). Cross-check partition:{' '}
          {totals.crossCheckCounts.alignedWithExistingModule} aligned ·{' '}
          {totals.crossCheckCounts.refinesExistingModule} module refinements ·{' '}
          {totals.crossCheckCounts.extendsNewCanonicalProvision} new provisions ·{' '}
          {totals.crossCheckCounts.supersededByPapalLegislation} superseded.
        </p>
      </div>

      {/* Filter strip — zero parenthetical counts in buttons */}
      <div
        className="space-y-2 border p-2.5"
        style={{ borderColor: 'var(--rule)', backgroundColor: 'var(--bg-subtle)' }}
      >
        <div className="flex flex-wrap items-center justify-between gap-2">
          <div className="flex flex-wrap items-center gap-1.5">
            <span className="mr-1 text-[14px] font-bold" style={{ color: 'var(--ink-secondary)' }}>
              Corpus:
            </span>
            {(
              [
                ['all', 'All Instruments'],
                ['aas', 'AAS Per Modum Legis'],
                ['clarifications', 'Art. 177 Clarifications'],
                ['refinements', 'Module Refinements'],
              ] as [CorpusFilter, string][]
            ).map(([key, label]) => (
              <button
                key={key}
                type="button"
                onClick={() => setFilter(key)}
                className={`btn-90s ${filter === key ? 'btn-90s-active' : ''}`}
              >
                {label}
              </button>
            ))}
          </div>
          <span className="font-mono-code text-[12.5px]" style={{ color: 'var(--ink-muted)' }}>
            {filteredEntries.length} of {corpus.entries.length}
          </span>
        </div>

        <div className="flex flex-wrap items-center gap-2">
          <select
            value={bookFilter}
            onChange={(e) => setBookFilter(Number(e.target.value))}
            className="acad-select"
            aria-label="Filter Authentic Interpretations by Book"
          >
            <option value={0}>All Books</option>
            <option value={1}>Book I — General Norms</option>
            <option value={2}>Book II — People of God</option>
            <option value={3}>Book III — Teaching Office</option>
            <option value={4}>Book IV — Sanctifying Office</option>
            <option value={5}>Book V — Temporal Goods</option>
            <option value={6}>Book VI — Penal Sanctions</option>
            <option value={7}>Book VII — Processes</option>
          </select>

          <input
            type="text"
            value={query}
            onChange={(e) => setQuery(e.target.value)}
            placeholder="Search canon, AAS citation, dubium, or ruling..."
            className="acad-input font-mono-code min-w-[240px] flex-1"
          />

          {(filter !== 'all' || bookFilter !== 0 || query) && (
            <button
              type="button"
              onClick={() => {
                setFilter('all')
                setBookFilter(0)
                setQuery('')
              }}
              className="btn-90s"
            >
              Reset Filters
            </button>
          )}
        </div>
      </div>

      {/* 2px Booktabs Registry Table */}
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
              <th className="w-[15%] py-2 pr-3 font-bold">Date &amp; Citation</th>
              <th className="w-[13%] py-2 pr-3 font-bold">Book &amp; Canons</th>
              <th className="w-[41%] py-2 pr-3 font-bold">Dubium &amp; Authoritative Ruling</th>
              <th className="w-[14%] py-2 pr-3 font-bold">Instrument &amp; Audit</th>
              <th className="w-[17%] py-2 font-bold">Lean Theorem</th>
            </tr>
          </thead>
          <tbody>
            {filteredEntries.map((entry, idx) => {
              const instMeta = INSTRUMENT_META[entry.instrumentKind] ?? {
                tag: entry.instrumentKind.toUpperCase(),
                tone: 'neutral' as const,
              }
              const ccMeta = CROSSCHECK_META[entry.crossCheckKind] ?? {
                tag: entry.crossCheckKind.toUpperCase(),
                tone: 'neutral' as const,
              }
              const thmLink = ENTRY_THEOREM_MAP[entry.id] ?? {
                name: 'complete_exact_book_distribution',
                module: 'AuthenticInterpretationsComplete',
              }

              return (
                <tr
                  key={entry.id}
                  style={{
                    borderBottom:
                      idx === filteredEntries.length - 1
                        ? undefined
                        : '1px solid var(--rule-subtle)',
                  }}
                >
                  <td className="py-2 pr-3 align-top">
                    <div
                      className="font-mono-code text-[12px] font-bold"
                      style={{ color: 'var(--ink)' }}
                    >
                      {entry.dateIso}
                    </div>
                    <div
                      className="mt-0.5 text-[12px] leading-snug"
                      style={{ color: 'var(--ink-secondary)' }}
                    >
                      {entry.officialCitation}
                    </div>
                  </td>
                  <td className="py-2 pr-3 align-top">
                    <div
                      className="font-mono-code text-[11px]"
                      style={{ color: 'var(--ink-muted)' }}
                    >
                      Book {entry.bookNumeral}
                    </div>
                    <div
                      className="mt-0.5 font-mono-code text-[11.5px] font-bold leading-snug"
                      style={{ color: 'var(--accent)' }}
                    >
                      {entry.canons}
                    </div>
                  </td>
                  <td className="py-2 pr-3 align-top">
                    <div className="leading-snug" style={{ color: 'var(--ink-secondary)' }}>
                      <strong style={{ color: 'var(--ink)' }}>Dubium:</strong>{' '}
                      {entry.dubiumSummary}
                    </div>
                    <div className="mt-1 leading-snug" style={{ color: 'var(--ink)' }}>
                      <strong style={{ color: 'var(--pass)' }}>Responsum:</strong>{' '}
                      {entry.rulingSummary}
                    </div>
                    {entry.crossCheckNuance && (
                      <div
                        className="mt-1 border-l-2 pl-2 text-[12px] leading-snug"
                        style={{ borderColor: 'var(--rule-strong)', color: 'var(--ink-secondary)' }}
                      >
                        <strong>{entry.crossCheckTarget}:</strong> {entry.crossCheckNuance}
                      </div>
                    )}
                  </td>
                  <td className="py-2 pr-3 align-top">
                    <div className="flex flex-col items-start gap-1">
                      <span className={`rect-tag rect-tag-${instMeta.tone}`}>{instMeta.tag}</span>
                      <span className={`rect-tag rect-tag-${ccMeta.tone}`}>{ccMeta.tag}</span>
                    </div>
                  </td>
                  <td className="py-2 align-top">
                    <button
                      type="button"
                      onClick={() => onJumpToTheorem(thmLink.name, thmLink.module)}
                      className="cursor-pointer break-words text-left font-mono-code text-[11px] leading-snug underline [overflow-wrap:anywhere]"
                      style={{ color: 'var(--accent)' }}
                    >
                      {renderBreakableIdent(thmLink.name)}{'\u00A0'}↗
                    </button>
                  </td>
                </tr>
              )
            })}
          </tbody>
        </table>
      </div>

      {/* Summary completeness theorem links */}
      <div className="flex flex-wrap items-center gap-x-4 gap-y-1 text-[13px]">
        <span className="font-bold" style={{ color: 'var(--ink-secondary)' }}>
          Verified corpus completeness theorems:
        </span>
        {[
          'all_interpretations_chronological',
          'all_aas_interpretations_per_modum_legis_and_aas',
          'all_seven_books_represented',
          'aas_exact_book_distribution',
          'complete_exact_book_distribution',
          'cross_check_partition_exact',
        ].map((thm) => (
          <button
            key={thm}
            type="button"
            onClick={() => onJumpToTheorem(thm, 'AuthenticInterpretationsComplete')}
            className="cursor-pointer font-mono-code text-[12px] underline"
            style={{ color: 'var(--accent)' }}
          >
            {thm}{'\u00A0'}↗
          </button>
        ))}
      </div>
    </section>
  )
}
