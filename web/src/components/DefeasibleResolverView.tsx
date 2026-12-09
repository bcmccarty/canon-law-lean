import React, { useState, useMemo } from 'react'
import { LeanCodeBlock } from '../utils/leanHighlight'
import {
  DEFEASIBLE_RULE_BASES,
  resolveDefeasibleJS,
  type DefeasibleRuleBaseSpec,
  type DefeasibleRuleJS,
} from '../evaluators/frontierLogic'

interface DefeasibleResolverViewProps {
  onJumpToTheorem: (theoremName: string, moduleName?: string) => void
}

type SuppliedFacultyKey =
  | 'layMarriageC1112'
  | 'clericMarriageC1111'
  | 'confirmationC882'
  | 'penanceC966'

const TIER_LABEL: Record<DefeasibleRuleJS['tier'], string> = {
  divineNatural: 'Divine Natural',
  divinePositive: 'Divine Positive',
  authenticInterpretation: 'Authentic Interp.',
  lexSpecialis: 'Lex Specialis',
  universalEcclesiastical: 'Universal Eccl.',
  particularEcclesiastical: 'Particular Eccl.',
}

const CODE_LABEL: Record<DefeasibleRuleJS['code'], string> = {
  cic1983: 'CIC 1983',
  cceo1990: 'CCEO 1990',
  specialUniversal: 'Special Universal',
  authenticInterp: 'Authentic Interp.',
  particularLaw: 'Particular Law',
}

interface CanonicalCTDRow {
  id: string
  canons: string
  primaryDuty: string
  ctdTrigger: string
  ctdObligation: string
  note: string
  theoremName: string
}

const CANONICAL_CTD_ROWS: CanonicalCTDRow[] = [
  {
    id: 'CTD-1',
    canons: 'CIC cc. 976, 1357 §§1, 3',
    primaryDuty: 'O(¬Delict | ⊤)',
    ctdTrigger: 'Delict ∧ AbsolvedInDangerOfDeath',
    ctdObligation: 'O(RecourseWithin1Month | Delict ∧ Absolved)',
    note: 'Reserved censure remitted in danger of death or urgent case triggers mandatory 1-month recourse sub poena reincidentiae; unabsolved delict does not trigger premature recourse.',
    theoremName: 'ctd1_censure_danger_of_death_recourse_consistent',
  },
  {
    id: 'CTD-2',
    canons: 'CIC cc. 1291–1292, 1296, 128',
    primaryDuty: 'O(PermittedAlienation | ⊤)',
    ctdTrigger: '¬PermittedAlienation',
    ctdObligation: 'O(RestitutoryAction | ¬PermittedAlienation)',
    note: 'Ecclesiastical property alienated without required canonical formalities yet civilly valid activates the competent authority’s duty to pursue restitutory action.',
    theoremName: 'ctd2_invalid_alienation_restitution_consistent',
  },
  {
    id: 'CTD-3',
    canons: 'CIC c. 1211',
    primaryDuty: 'O(¬Desecrated | ⊤)',
    ctdTrigger: 'Desecrated',
    ctdObligation: 'O(PenitentialRiteBeforeMass | Desecrated)',
    note: 'Violated sacred place simultaneously prohibits unrepaired worship F(WorshipWithoutRepair | Desecrated) and mandates a penitential rite before resuming Mass.',
    theoremName: 'ctd3_desecrated_church_penitential_repair_consistent',
  },
  {
    id: 'CTD-4',
    canons: 'CIC cc. 1073, 1156–1165',
    primaryDuty: 'O(ValidMarriage | ⊤)',
    ctdTrigger: '¬ValidMarriage',
    ctdObligation: 'O(ConvalidateOrSeparate | ¬ValidMarriage)',
    note: 'Discovered marital invalidity triggers the contrary-to-duty obligation to pursue simple convalidation, sanatio in radice, or separation/continence.',
    theoremName: 'ctd4_invalid_marriage_convalidation_consistent',
  },
  {
    id: 'CTD-5',
    canons: 'CIC c. 665 §2 × 2019 Communis Vita c. 694 §1 n. 3°',
    primaryDuty: 'O(CommonLife | ⊤)',
    ctdTrigger: 'IllegitimateAbsence',
    ctdObligation: 'O(SuperiorPastoralSearch | IllegitimateAbsence)',
    note: 'Illegitimate absence from a religious house binds Superiors to seek out and assist the member before 12-month ipso facto dismissal.',
    theoremName: 'ctd5_religious_absence_pastoral_search_consistent',
  },
]

const CTD_LEAN_CHECK_SNIPPET = `import CanonLaw.DeonticCTD
open CanonLaw.DeonticCTD

#check chisholm_monadic_sdl_explodes
#check chisholm_dyadic_consistent
#check dyadicO_factual_detachment_blocked
#check dyadicO_rational_monotony
#check dyadicO_cautious_monotony
#check all_five_canonical_ctd_chains_consistent`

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

export const DefeasibleResolverView: React.FC<DefeasibleResolverViewProps> = ({
  onJumpToTheorem,
}) => {
  const [selectedBaseId, setSelectedBaseId] = useState<DefeasibleRuleBaseSpec['id']>('homily')
  const [enabledByBase, setEnabledByBase] = useState<Record<string, Record<string, boolean>>>(() => {
    const init: Record<string, Record<string, boolean>> = {}
    for (const base of DEFEASIBLE_RULE_BASES) {
      init[base.id] = {}
      for (const r of base.rules) init[base.id][r.id] = r.activeByDefault
    }
    return init
  })
  const [suppletCase, setSuppletCase] = useState<SuppliedFacultyKey>('layMarriageC1112')
  const [reversedOrder, setReversedOrder] = useState<boolean>(false)
  const [copied, setCopied] = useState<boolean>(false)
  const [copiedCtd, setCopiedCtd] = useState<boolean>(false)

  const spec = useMemo(
    () => DEFEASIBLE_RULE_BASES.find((b) => b.id === selectedBaseId) ?? DEFEASIBLE_RULE_BASES[0],
    [selectedBaseId]
  )

  const orderedRules = useMemo(
    () => (reversedOrder ? [...spec.rules].reverse() : spec.rules),
    [spec, reversedOrder]
  )

  const activeRules = useMemo(() => {
    if (spec.id === 'ecclesiaSupplet') {
      const targetId =
        suppletCase === 'clericMarriageC1111'
          ? 'cic_c144_2_c1111'
          : suppletCase === 'confirmationC882'
            ? 'cic_c144_2_c882'
            : suppletCase === 'penanceC966'
              ? 'cic_c144_2_c966'
              : null
      if (!targetId) return []
      return orderedRules.filter((r) => r.id === targetId)
    }
    const flags = enabledByBase[spec.id] ?? {}
    return orderedRules.filter((r) => !!flags[r.id])
  }, [spec, orderedRules, enabledByBase, suppletCase])

  const resolution = useMemo(() => resolveDefeasibleJS(spec, activeRules), [spec, activeRules])

  const toggleRule = (ruleId: string) => {
    setEnabledByBase((prev) => ({
      ...prev,
      [spec.id]: {
        ...(prev[spec.id] ?? {}),
        [ruleId]: !prev[spec.id]?.[ruleId],
      },
    }))
  }

  const resetCurrentBase = () => {
    setReversedOrder(false)
    if (spec.id === 'ecclesiaSupplet') {
      setSuppletCase('layMarriageC1112')
      return
    }
    const next: Record<string, boolean> = {}
    for (const r of spec.rules) next[r.id] = r.activeByDefault
    setEnabledByBase((prev) => ({ ...prev, [spec.id]: next }))
  }

  const handleCopy = (e: React.MouseEvent) => {
    e.preventDefault()
    navigator.clipboard?.writeText(resolution.leanSnippet)
    setCopied(true)
    setTimeout(() => setCopied(false), 1400)
  }

  return (
    <div className="space-y-8">
      <section className="space-y-4">
        <div className="border-b pb-2" style={{ borderColor: 'var(--ink)' }}>
          <h3 className="text-[18px] font-bold" style={{ color: 'var(--ink)' }}>
            Defeasible &amp; Default-Logic Canonical Meta-Interpreter
          </h3>
          <p className="text-[14px]" style={{ color: 'var(--ink-secondary)' }}>
            Declarative rule resolution under Book I statutory meta-rules (cc. 16 §2, 18, 20, 24 §1, 85–86): divine-law indefeasibility, autonomous CIC–CCEO non-interference, authentic interpretation supremacy, same-code lex specialis/lex posterior, and proved permutation invariance.
          </p>
        </div>

        {/* Rule-Base Selector Strip */}
        <div className="flex flex-wrap items-center justify-between gap-2">
          <div className="flex flex-wrap items-center gap-1.5">
            <span className="mr-1 text-[14px] font-bold" style={{ color: 'var(--ink-secondary)' }}>
              Rule Base:
            </span>
            {DEFEASIBLE_RULE_BASES.map((base) => (
              <button
                key={base.id}
                type="button"
                onClick={() => {
                  setSelectedBaseId(base.id)
                  setReversedOrder(false)
                }}
                className={`btn-90s ${selectedBaseId === base.id ? 'btn-90s-active' : ''}`}
              >
                {base.shortLabel}
              </button>
            ))}
          </div>

          <div className="flex items-center gap-1.5">
            <button
              type="button"
              onClick={() => setReversedOrder((v) => !v)}
              className={`btn-90s ${reversedOrder ? 'btn-90s-active' : ''}`}
            >
              {reversedOrder ? 'Order: Reversed' : 'Reverse Rule Order'}
            </button>
            <button type="button" onClick={resetCurrentBase} className="btn-90s">
              Reset
            </button>
          </div>
        </div>

        <div className="grid gap-6 lg:grid-cols-[440px_1fr]">
          {/* Left: Rule Controls */}
          <fieldset className="fieldset-90s min-w-0" style={{ backgroundColor: 'var(--bg-inputs)' }}>
            <legend className="legend-90s">
              {spec.id === 'ecclesiaSupplet' ? 'Factual Case & Literal c. 144 §2 Rules' : 'Active Canonical Rules'}
            </legend>

            <div className="space-y-3">
              <p className="text-[14px] leading-snug" style={{ color: 'var(--ink-secondary)' }}>
                <strong style={{ color: 'var(--ink)' }}>Question: </strong>
                {spec.question}
              </p>

              {spec.id === 'ecclesiaSupplet' ? (
                <div className="space-y-2">
                  <label className="block text-[14px]">
                    <span className="mb-1 block font-bold" style={{ color: 'var(--ink)' }}>
                      Faculty evaluated under common error (c. 144 §2):
                    </span>
                    <select
                      value={suppletCase}
                      onChange={(e) => setSuppletCase(e.target.value as SuppliedFacultyKey)}
                      className="acad-select w-full"
                    >
                      <option value="layMarriageC1112">Delegated lay marriage witness (c. 1112 — omitted)</option>
                      <option value="clericMarriageC1111">Cleric marriage delegation (c. 1111 §1 — listed)</option>
                      <option value="confirmationC882">Confirmation faculty (cc. 882–883 — listed)</option>
                      <option value="penanceC966">Confession faculty (c. 966 — listed)</option>
                    </select>
                  </label>
                  <p className="text-[13.5px]" style={{ color: 'var(--ink-muted)' }}>
                    Rule base: <code className="font-mono-code text-[12px]">ecclesiaSuppletRuleBase</code> (cc. 882–883, 966, 1111 §1). Selecting c. 1112 triggers zero matching rules and returns a mechanical lacuna.
                  </p>
                </div>
              ) : (
                <div className="space-y-2">
                  {orderedRules.map((rule) => {
                    const checked = !!(enabledByBase[spec.id]?.[rule.id])
                    return (
                      <div
                        key={rule.id}
                        className="border p-2.5"
                        style={{ borderColor: 'var(--rule)', backgroundColor: 'var(--bg)' }}
                      >
                        <label className="check-row text-[14px]">
                          <input
                            type="checkbox"
                            checked={checked}
                            onChange={() => toggleRule(rule.id)}
                          />
                          <span className="font-bold" style={{ color: 'var(--ink)' }}>
                            {rule.canon}
                          </span>
                          <span className="ml-auto font-mono-code text-[11.5px]" style={{ color: 'var(--ink-muted)' }}>
                            {rule.promulgationYear}
                          </span>
                        </label>
                        <div className="mt-1 pl-5 text-[13.5px]" style={{ color: 'var(--ink-secondary)' }}>
                          {rule.label}
                        </div>
                        <div className="mt-1.5 flex flex-wrap items-center gap-1.5 pl-5">
                          <span className="rect-tag rect-tag-neutral">{CODE_LABEL[rule.code]}</span>
                          <span
                            className={`rect-tag ${
                              rule.tier === 'divineNatural' || rule.tier === 'divinePositive'
                                ? 'rect-tag-fail'
                                : rule.tier === 'authenticInterpretation'
                                  ? 'rect-tag-pass'
                                  : 'rect-tag-warn'
                            }`}
                          >
                            {TIER_LABEL[rule.tier]}
                          </span>
                          <span className="font-mono-code text-[12px]" style={{ color: 'var(--ink-muted)' }}>
                            ⇒ {rule.conclusionText}
                          </span>
                        </div>
                      </div>
                    )
                  })}
                </div>
              )}
            </div>
          </fieldset>

          {/* Right: Live Resolution Sheet (Booktabs + Audit Trail + Lean #eval) */}
          <div className="min-w-0 space-y-5 border p-5" style={{ borderColor: 'var(--rule-strong)', backgroundColor: 'var(--bg)' }}>
            <div>
              <h4 className="text-[17px] font-bold" style={{ color: 'var(--ink)' }}>
                {spec.title}
              </h4>
              <div className="mt-0.5 font-mono-code text-[12px]" style={{ color: 'var(--ink-muted)' }}>
                {spec.canons}
              </div>
            </div>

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
                  <th className="w-[30%] py-1.5 pr-3 text-left text-[13px] font-bold" style={{ color: 'var(--ink-secondary)' }}>
                    Determination
                  </th>
                  <th className="py-1.5 pr-3 text-left text-[13px] font-bold" style={{ color: 'var(--ink-secondary)' }}>
                    Resolution
                  </th>
                  <th className="whitespace-nowrap py-1.5 text-right text-[13px] font-bold" style={{ color: 'var(--ink-secondary)' }}>
                    Meta-Rule
                  </th>
                </tr>
              </thead>
              <tbody>
                <tr style={{ borderBottom: '1px solid var(--rule-subtle)' }}>
                  <th scope="row" className="py-2 pr-3 text-left font-normal" style={{ color: 'var(--ink-secondary)' }}>
                    Meta-Interpreter Status
                  </th>
                  <td className="py-2 pr-3">
                    <div className="flex flex-wrap items-center gap-x-2.5 gap-y-1">
                      <span
                        className={`ruling-pill ${
                          resolution.kind === 'determinate'
                            ? resolution.outcome
                              ? 'ruling-pill-pass'
                              : 'ruling-pill-warn'
                            : resolution.kind === 'conflict'
                              ? 'ruling-pill-fail'
                              : 'ruling-pill-neutral'
                        }`}
                      >
                        {resolution.kind === 'determinate'
                          ? `Determinate (${resolution.outcome})`
                          : resolution.kind === 'conflict'
                            ? 'Conflict'
                            : 'Lacuna'}
                      </span>
                      <span className="text-[14px]" style={{ color: 'var(--ink-secondary)' }}>
                        {resolution.kind === 'determinate'
                          ? resolution.winningRules[0]?.conclusionText
                          : resolution.kind === 'conflict'
                            ? 'undefeated rules disagree'
                            : 'no active rule fires (triggers c. 19)'}
                      </span>
                    </div>
                  </td>
                  <td className="whitespace-nowrap py-2 text-right font-mono-code text-[12px]" style={{ color: 'var(--ink-muted)' }}>
                    {resolution.kind === 'lacuna' ? 'c. 19' : 'cc. 16, 20'}
                  </td>
                </tr>

                <tr style={{ borderBottom: '1px solid var(--rule-subtle)' }}>
                  <th scope="row" className="py-2 pr-3 text-left font-normal" style={{ color: 'var(--ink-secondary)' }}>
                    Undefeated Rules
                  </th>
                  <td className="py-2 pr-3">
                    <div className="flex flex-wrap gap-1.5">
                      {resolution.winningRules.length > 0 ? (
                        resolution.winningRules.map((r) => (
                          <span
                            key={r.id}
                            className={`rect-tag ${resolution.kind === 'conflict' ? 'rect-tag-fail' : 'rect-tag-pass'}`}
                          >
                            {r.id}
                          </span>
                        ))
                      ) : (
                        <span className="rect-tag rect-tag-neutral">NONE</span>
                      )}
                    </div>
                  </td>
                  <td className="whitespace-nowrap py-2 text-right font-mono-code text-[12px]" style={{ color: 'var(--ink-muted)' }}>
                    {reversedOrder ? 'Permuted' : 'Canonical'}
                  </td>
                </tr>

                <tr>
                  <th scope="row" className="py-2 pr-3 text-left font-normal" style={{ color: 'var(--ink-secondary)' }}>
                    Defeated Audit Trail
                  </th>
                  <td className="py-2 pr-3 text-[14px]" style={{ color: 'var(--ink-secondary)' }}>
                    {resolution.defeatedAudit.length === 0 ? (
                      <span className="rect-tag rect-tag-neutral">NO RULES DEFEATED</span>
                    ) : (
                      <div className="space-y-1">
                        {resolution.defeatedAudit.map((d) => (
                          <div key={d.defeated.id} className="flex flex-wrap items-center gap-1.5">
                            <span className="rect-tag rect-tag-warn">{d.defeated.id}</span>
                            <span>defeated by</span>
                            <span className="rect-tag rect-tag-pass">{d.defeatedBy.id}</span>
                            <span className="text-[13px] italic">— {d.reason}</span>
                          </div>
                        ))}
                      </div>
                    )}
                  </td>
                  <td className="whitespace-nowrap py-2 text-right font-mono-code text-[12px]" style={{ color: 'var(--ink-muted)' }}>
                    List.Perm
                  </td>
                </tr>
              </tbody>
            </table>

            <div className="flex flex-wrap items-center gap-x-4 gap-y-1 text-[13px]">
              <span className="font-bold" style={{ color: 'var(--ink-secondary)' }}>
                Verified meta-theorems:
              </span>
              {spec.theorems.map((t) => (
                <button
                  key={t}
                  type="button"
                  onClick={() => onJumpToTheorem(t, 'DefeasibleLogic')}
                  className="font-mono-code text-[12.5px] underline"
                  style={{ color: 'var(--accent)' }}
                >
                  {t}{'\u00A0'}↗
                </button>
              ))}
            </div>

            <details className="details-90s" open>
              <summary>
                <span className="details-caret">
                  Lean 4 <code className="font-mono-code text-[12.5px]">#eval</code> (resolveDefeasible)
                </span>
                <button
                  type="button"
                  onClick={handleCopy}
                  className="btn-90s font-mono-code text-[11.5px]"
                >
                  {copied ? '✓ Copied' : 'Copy Lean'}
                </button>
              </summary>
              <div className="p-2.5">
                <LeanCodeBlock code={resolution.leanSnippet} />
              </div>
            </details>
          </div>
        </div>
      </section>
      {/* ═══════════════════════════════════════════════════════════════════ */}
      {/* SECTION 2: PREFERENCE-BASED DYADIC DEONTIC LOGIC & CTD CHAINS       */}
      {/* ═══════════════════════════════════════════════════════════════════ */}
      <section className="space-y-4">
        <div className="border-b pb-2" style={{ borderColor: 'var(--ink)' }}>
          <h3 className="text-[18px] font-bold" style={{ color: 'var(--ink)' }}>
            Dyadic Deontic Logic &amp; Chisholm-Free Contrary-to-Duty Chains
          </h3>
          <p className="text-[14px]" style={{ color: 'var(--ink-secondary)' }}>
            Constructive preference-based Dyadic Deontic Logic (Hansson 1969; Carmo–Jones 2002;
            LogiKEy benchmark) in{' '}
            <code className="font-mono-code text-[12.5px]">CanonLaw/DeonticCTD.lean</code>:
            evaluates conditional obligations{' '}
            <code className="font-mono-code text-[12.5px]">O(φ | ψ)</code> over the maximally
            ideal <code className="font-mono-code text-[12.5px]">ψ</code>-worlds, proving monadic
            Standard Deontic Logic explosion on Chisholm’s Paradox (1963) alongside dyadic
            consistency across five canonical Contrary-to-Duty obligations.
          </p>
        </div>

        {/* Chisholm Monadic vs Dyadic Contrast */}
        <div className="grid gap-6 md:grid-cols-2">
          <div
            className="min-w-0 space-y-2 border p-4"
            style={{ borderColor: 'var(--rule-strong)', backgroundColor: 'var(--bg)' }}
          >
            <div className="flex flex-wrap items-center justify-between gap-2">
              <h4 className="text-[15.5px] font-bold" style={{ color: 'var(--ink)' }}>
                Monadic Standard Deontic Logic (SDL)
              </h4>
              <span className="rect-tag rect-tag-fail">CHISHOLM EXPLOSION</span>
            </div>
            <p className="text-[14px] leading-snug" style={{ color: 'var(--ink-secondary)' }}>
              Given primary duty <code className="font-mono-code text-[12.5px]">O(A)</code>,
              complying duty <code className="font-mono-code text-[12.5px]">O(A → B)</code>,
              contrary-to-duty norm <code className="font-mono-code text-[12.5px]">¬A → O(¬B)</code>,
              and factual violation <code className="font-mono-code text-[12.5px]">¬A</code>,
              monadic SDL K-distribution derives{' '}
              <code className="font-mono-code text-[12.5px]">O(B) ∧ O(¬B)</code>, refuting the
              D-axiom consistency condition.
            </p>
            <div className="pt-1">
              <button
                type="button"
                onClick={() => onJumpToTheorem('chisholm_monadic_sdl_explodes', 'DeonticCTD')}
                className="cursor-pointer font-mono-code text-[12px] underline"
                style={{ color: 'var(--accent)' }}
              >
                chisholm_monadic_sdl_explodes{'\u00A0'}↗
              </button>
            </div>
          </div>

          <div
            className="min-w-0 space-y-2 border p-4"
            style={{ borderColor: 'var(--rule-strong)', backgroundColor: 'var(--bg)' }}
          >
            <div className="flex flex-wrap items-center justify-between gap-2">
              <h4 className="text-[15.5px] font-bold" style={{ color: 'var(--ink)' }}>
                Preference-Based Dyadic Semantics
              </h4>
              <span className="rect-tag rect-tag-pass">CONSISTENT · NO EXPLOSION</span>
            </div>
            <p className="text-[14px] leading-snug" style={{ color: 'var(--ink-secondary)' }}>
              Evaluating <code className="font-mono-code text-[12.5px]">O(A | ⊤)</code>,{' '}
              <code className="font-mono-code text-[12.5px]">O(B | A)</code>, and{' '}
              <code className="font-mono-code text-[12.5px]">O(¬B | ¬A)</code> over ranked
              preference worlds blocks unrestricted factual detachment (
              <code className="font-mono-code text-[12.5px]">¬O(B | ¬A)</code>) while preserving
              Rational Monotony and Cautious Monotony.
            </p>
            <div className="flex flex-wrap items-center gap-x-3 gap-y-1 pt-1">
              {[
                'chisholm_dyadic_consistent',
                'dyadicO_factual_detachment_blocked',
                'dyadicO_rational_monotony',
                'dyadicO_cautious_monotony',
                'dyadic_no_deontic_explosion',
              ].map((thm) => (
                <button
                  key={thm}
                  type="button"
                  onClick={() => onJumpToTheorem(thm, 'DeonticCTD')}
                  className="cursor-pointer font-mono-code text-[12px] underline"
                  style={{ color: 'var(--accent)' }}
                >
                  {thm}{'\u00A0'}↗
                </button>
              ))}
            </div>
          </div>
        </div>

        {/* Five Canonical CTD Chains Booktabs Table */}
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
                <th className="w-[8%] py-2 pr-2 font-bold">ID</th>
                <th className="w-[18%] py-2 pr-3 font-bold">Canons</th>
                <th className="w-[18%] py-2 pr-3 font-bold">Primary Duty</th>
                <th className="w-[33%] py-2 pr-3 font-bold">Trigger &amp; Contrary-to-Duty Obligation</th>
                <th className="w-[23%] py-2 font-bold">Lean 4 Proof</th>
              </tr>
            </thead>
            <tbody>
              {CANONICAL_CTD_ROWS.map((row, idx) => (
                <tr
                  key={row.id}
                  style={{
                    borderBottom:
                      idx === CANONICAL_CTD_ROWS.length - 1 ? undefined : '1px solid var(--rule-subtle)',
                  }}
                >
                  <td
                    className="whitespace-nowrap py-2.5 pr-2 align-top font-mono-code font-bold"
                    style={{ color: 'var(--accent)' }}
                  >
                    {row.id}
                  </td>
                  <td className="py-2.5 pr-3 align-top font-mono-code text-[12px]" style={{ color: 'var(--ink)' }}>
                    {row.canons}
                  </td>
                  <td className="py-2.5 pr-3 align-top font-mono-code text-[12px]" style={{ color: 'var(--ink-secondary)' }}>
                    {row.primaryDuty}
                  </td>
                  <td className="py-2.5 pr-3 align-top">
                    <div className="font-mono-code text-[12px]" style={{ color: 'var(--ink)' }}>
                      <span className="rect-tag rect-tag-warn mr-1.5">TRIGGER</span>
                      {row.ctdTrigger}
                    </div>
                    <div className="mt-1 font-mono-code text-[12px] font-bold" style={{ color: 'var(--pass)' }}>
                      ⇒ {row.ctdObligation}
                    </div>
                    <div className="mt-1 text-[13px] leading-snug" style={{ color: 'var(--ink-secondary)' }}>
                      {row.note}
                    </div>
                  </td>
                  <td className="py-2.5 align-top">
                    <button
                      type="button"
                      onClick={() => onJumpToTheorem(row.theoremName, 'DeonticCTD')}
                      className="cursor-pointer break-words text-left font-mono-code text-[11.5px] leading-snug underline [overflow-wrap:anywhere]"
                      style={{ color: 'var(--accent)' }}
                    >
                      {renderBreakableIdent(row.theoremName)}{'\u00A0'}↗
                    </button>
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>

        <div className="flex flex-wrap items-center gap-x-4 gap-y-1 text-[13px]">
          <span className="font-bold" style={{ color: 'var(--ink-secondary)' }}>
            Master benchmark theorems:
          </span>
          {[
            'all_five_canonical_ctd_chains_consistent',
            'canonical_ctd_benchmark_count',
          ].map((thm) => (
            <button
              key={thm}
              type="button"
              onClick={() => onJumpToTheorem(thm, 'DeonticCTD')}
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
              Lean 4 <code className="font-mono-code text-[12.5px]">#check</code> (Dyadic Deontic CTD Benchmarks)
            </span>
            <button
              type="button"
              onClick={(e) => {
                e.preventDefault()
                navigator.clipboard?.writeText(CTD_LEAN_CHECK_SNIPPET)
                setCopiedCtd(true)
                setTimeout(() => setCopiedCtd(false), 1400)
              }}
              className="btn-90s font-mono-code text-[11.5px]"
            >
              {copiedCtd ? '✓ Copied' : 'Copy Lean'}
            </button>
          </summary>
          <div className="p-2.5">
            <LeanCodeBlock code={CTD_LEAN_CHECK_SNIPPET} />
          </div>
        </details>
      </section>
    </div>
  )
}
