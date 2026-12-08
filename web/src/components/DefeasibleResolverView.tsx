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
                  {t} ↗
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
    </div>
  )
}
