import React, { useMemo, useState } from 'react'
import { LeanCodeBlock } from '../utils/leanHighlight'

interface ComparativeCalculatorProps {
  onJumpToTheorem: (theoremName: string, moduleName?: string) => void
}

type OwnerTier = 'apostolicSee' | 'dioceseOrEparchyOrChurchSuiIuris' | 'parishOrOtherPublicJuridicPerson'
type SuperiorLevel = 'supremeModerator' | 'provincialMajorSuperior' | 'localSuperior'

const OWNER_TIER_LABELS: Record<OwnerTier, string> = {
  apostolicSee: 'Apostolic See immovable / precious property (100 yr both Codes)',
  dioceseOrEparchyOrChurchSuiIuris: 'Diocese / Eparchy / Church sui iuris (30 yr CIC vs. 50 yr CCEO)',
  parishOrOtherPublicJuridicPerson: 'Parish / other public juridic person (30 yr both Codes)',
}

const SUPERIOR_LEVEL_LABELS: Record<SuperiorLevel, string> = {
  supremeModerator: 'Supreme Moderator (supremus Moderator)',
  provincialMajorSuperior: 'Provincial / Regional Major Superior (Superior maior)',
  localSuperior: 'Local house superior (not Major Superior)',
}

function statutoryPrescriptionYears(code: 'cic1983' | 'cceo1990', tier: OwnerTier): number {
  if (tier === 'apostolicSee') return 100
  if (tier === 'dioceseOrEparchyOrChurchSuiIuris') return code === 'cic1983' ? 30 : 50
  return 30
}

function ecclesiasticalPrescriptionCompleted(
  code: 'cic1983' | 'cceo1990',
  tier: OwnerTier,
  continuousGoodFaith: boolean,
  isImprescriptibleCategory: boolean,
  elapsedYears: number
): boolean {
  return (
    continuousGoodFaith &&
    !isImprescriptibleCategory &&
    elapsedYears >= statutoryPrescriptionYears(code, tier)
  )
}

function competentias2022ClericalReductionAuthorized(
  code: 'cic1983' | 'cceo1990',
  level: SuperiorLevel,
  hasJustNecessaryCause: boolean
): boolean {
  if (!hasJustNecessaryCause) return false
  if (level === 'supremeModerator') return true
  if (level === 'provincialMajorSuperior') return code === 'cceo1990'
  return false
}

function competentias2022ClericalReductionAuthorizedPatched29(
  level: SuperiorLevel,
  hasJustNecessaryCause: boolean
): boolean {
  if (!hasJustNecessaryCause) return false
  return level === 'supremeModerator' || level === 'provincialMajorSuperior'
}

export const TemporalComparativeEvaluator: React.FC<ComparativeCalculatorProps> = ({
  onJumpToTheorem,
}) => {
  const [ownerTier, setOwnerTier] = useState<OwnerTier>('dioceseOrEparchyOrChurchSuiIuris')
  const [elapsedYears, setElapsedYears] = useState<number>(30)
  const [continuousGoodFaith, setContinuousGoodFaith] = useState<boolean>(true)
  const [isImprescriptibleCategory, setIsImprescriptibleCategory] = useState<boolean>(false)

  const [superiorLevel, setSuperiorLevel] = useState<SuperiorLevel>('provincialMajorSuperior')
  const [hasJustNecessaryCause, setHasJustNecessaryCause] = useState<boolean>(true)
  const [previewProposal29, setPreviewProposal29] = useState<boolean>(false)
  const [copiedLean, setCopiedLean] = useState<boolean>(false)

  const cicYears = statutoryPrescriptionYears('cic1983', ownerTier)
  const cceoYears = statutoryPrescriptionYears('cceo1990', ownerTier)
  const cicPrescribed = ecclesiasticalPrescriptionCompleted(
    'cic1983',
    ownerTier,
    continuousGoodFaith,
    isImprescriptibleCategory,
    elapsedYears
  )
  const cceoPrescribed = ecclesiasticalPrescriptionCompleted(
    'cceo1990',
    ownerTier,
    continuousGoodFaith,
    isImprescriptibleCategory,
    elapsedYears
  )
  const prescriptionDiverges = cicPrescribed !== cceoPrescribed

  const cicReductionCurrent = competentias2022ClericalReductionAuthorized(
    'cic1983',
    superiorLevel,
    hasJustNecessaryCause
  )
  const cceoReductionCurrent = competentias2022ClericalReductionAuthorized(
    'cceo1990',
    superiorLevel,
    hasJustNecessaryCause
  )
  const cicReductionEffective = previewProposal29
    ? competentias2022ClericalReductionAuthorizedPatched29(superiorLevel, hasJustNecessaryCause)
    : cicReductionCurrent
  const reductionDiverges = cicReductionEffective !== cceoReductionCurrent

  const leanEvalSnippet = useMemo(() => {
    const gf = continuousGoodFaith ? 'true' : 'false'
    const imp = isImprescriptibleCategory ? 'true' : 'false'
    const cause = hasJustNecessaryCause ? 'true' : 'false'
    const rCicP = cicPrescribed ? 'true' : 'false'
    const rCceoP = cceoPrescribed ? 'true' : 'false'
    const rCicR = cicReductionCurrent ? 'true' : 'false'
    const rCceoR = cceoReductionCurrent ? 'true' : 'false'
    const rCicR29 = competentias2022ClericalReductionAuthorizedPatched29(
      superiorLevel,
      hasJustNecessaryCause
    )
      ? 'true'
      : 'false'

    return `import CanonLaw.FinalBooksBlindAudit
import CanonLaw.AmendmentDossierV5
open CanonLaw.FinalBooksBlindAudit CanonLaw.AmendmentDossierV5

#eval (ecclesiasticalPrescriptionCompleted .cic1983 .${ownerTier} ${gf} ${imp} ${elapsedYears},
       ecclesiasticalPrescriptionCompleted .cceo1990 .${ownerTier} ${gf} ${imp} ${elapsedYears},
       competentias2022ClericalReductionAuthorized .cic1983 .${superiorLevel} ${cause},
       competentias2022ClericalReductionAuthorized .cceo1990 .${superiorLevel} ${cause},
       competentias2022ClericalReductionAuthorizedPatched29 .cic1983 .${superiorLevel} ${cause})
-- ⇒ (${rCicP}, ${rCceoP}, ${rCicR}, ${rCceoR}, ${rCicR29})`
  }, [
    ownerTier,
    continuousGoodFaith,
    isImprescriptibleCategory,
    elapsedYears,
    superiorLevel,
    hasJustNecessaryCause,
    cicPrescribed,
    cceoPrescribed,
    cicReductionCurrent,
    cceoReductionCurrent,
  ])

  const applyPreset = (id: 'band30' | 'band49' | 'provincial' | 'imprescriptible') => {
    if (id === 'band30') {
      setOwnerTier('dioceseOrEparchyOrChurchSuiIuris')
      setElapsedYears(30)
      setContinuousGoodFaith(true)
      setIsImprescriptibleCategory(false)
      setSuperiorLevel('provincialMajorSuperior')
      setHasJustNecessaryCause(true)
      setPreviewProposal29(false)
    } else if (id === 'band49') {
      setOwnerTier('dioceseOrEparchyOrChurchSuiIuris')
      setElapsedYears(49)
      setContinuousGoodFaith(true)
      setIsImprescriptibleCategory(false)
    } else if (id === 'provincial') {
      setSuperiorLevel('provincialMajorSuperior')
      setHasJustNecessaryCause(true)
      setPreviewProposal29(false)
    } else {
      setOwnerTier('apostolicSee')
      setElapsedYears(100)
      setContinuousGoodFaith(true)
      setIsImprescriptibleCategory(true)
    }
  }

  return (
    <div className="mx-auto max-w-[1160px] space-y-6 px-4 py-6">
      {/* Preset Bar */}
      <div
        className="flex flex-wrap items-center justify-between gap-2 border p-2.5"
        style={{ borderColor: 'var(--rule)', backgroundColor: 'var(--bg-subtle)' }}
      >
        <div className="flex flex-wrap items-center gap-1.5">
          <span className="mr-1 text-[13.5px] font-bold" style={{ color: 'var(--ink-secondary)' }}>
            Try an example:
          </span>
          <button type="button" onClick={() => applyPreset('band30')} className="btn-90s">
            Year 30 Diocesan Split
          </button>
          <button type="button" onClick={() => applyPreset('band49')} className="btn-90s">
            Year 49 Upper Band Edge
          </button>
          <button type="button" onClick={() => applyPreset('provincial')} className="btn-90s">
            2022 Provincial Major Superior
          </button>
          <button type="button" onClick={() => applyPreset('imprescriptible')} className="btn-90s">
            Imprescriptible Mass Floor
          </button>
        </div>
        <span className="font-mono-code text-[12px]" style={{ color: 'var(--ink-muted)' }}>
          Mirrors CanonLaw/FinalBooksBlindAudit.lean &amp; AmendmentDossierV5.lean
        </span>
      </div>

      <div className="grid gap-6 lg:grid-cols-[minmax(0,1fr)_minmax(0,1.08fr)]">
        {/* LEFT COLUMN: INPUTS */}
        <div className="min-w-0 flex flex-col gap-6">
          <fieldset className="fieldset-90s" style={{ backgroundColor: 'var(--bg-inputs)' }}>
            <legend className="legend-90s">
              Ecclesiastical Property Prescription (CIC cc. 198–199, 1270 ↔ CCEO cc. 1541–1542, 1019)
            </legend>
            <div className="space-y-2.5 text-[14px]">
              <label className="block">
                <span className="mb-1 block font-bold" style={{ color: 'var(--ink)' }}>
                  Ecclesiastical owner tier
                </span>
                <select
                  value={ownerTier}
                  onChange={(e) => setOwnerTier(e.target.value as OwnerTier)}
                  className="acad-select w-full"
                >
                  {(Object.keys(OWNER_TIER_LABELS) as OwnerTier[]).map((k) => (
                    <option key={k} value={k}>
                      {OWNER_TIER_LABELS[k]}
                    </option>
                  ))}
                </select>
              </label>

              <div className="flex flex-wrap items-center justify-between gap-2">
                <label
                  htmlFor="temp-elapsed-years"
                  className="font-bold"
                  style={{ color: 'var(--ink)' }}
                >
                  Elapsed possession (years):
                </label>
                <div className="flex items-center gap-1.5">
                  <input
                    id="temp-elapsed-years"
                    type="number"
                    min={0}
                    max={200}
                    value={elapsedYears}
                    onChange={(e) => setElapsedYears(Math.max(0, Number(e.target.value) || 0))}
                    className="acad-input font-mono-code w-20"
                  />
                  {[29, 30, 49, 50, 100].map((yr) => (
                    <button
                      key={yr}
                      type="button"
                      onClick={() => setElapsedYears(yr)}
                      className={`btn-90s font-mono-code text-[12px] ${elapsedYears === yr ? 'btn-90s-active' : ''}`}
                    >
                      {yr}y
                    </button>
                  ))}
                </div>
              </div>

              <label className="check-row">
                <input
                  type="checkbox"
                  checked={continuousGoodFaith}
                  onChange={(e) => setContinuousGoodFaith(e.target.checked)}
                />
                <span>Continuous good faith throughout possession (CIC c. 198 / CCEO c. 1541)</span>
              </label>

              <label className="check-row">
                <input
                  type="checkbox"
                  checked={isImprescriptibleCategory}
                  onChange={(e) => setIsImprescriptibleCategory(e.target.checked)}
                />
                <span>
                  Imprescriptible category (e.g. Mass / Divine Liturgy obligations, CIC c. 199 / CCEO c. 1542)
                </span>
              </label>
            </div>
          </fieldset>

          <fieldset className="fieldset-90s" style={{ backgroundColor: 'var(--bg-inputs)' }}>
            <legend className="legend-90s">
              Post-2022 Competentias Art. 9 Mass / Liturgy Reduction (CIC c. 1308 ↔ CCEO c. 1052)
            </legend>
            <div className="space-y-2.5 text-[14px]">
              <label className="block">
                <span className="mb-1 block font-bold" style={{ color: 'var(--ink)' }}>
                  Clerical religious institute superior rank
                </span>
                <select
                  value={superiorLevel}
                  onChange={(e) => setSuperiorLevel(e.target.value as SuperiorLevel)}
                  className="acad-select w-full"
                >
                  {(Object.keys(SUPERIOR_LEVEL_LABELS) as SuperiorLevel[]).map((k) => (
                    <option key={k} value={k}>
                      {SUPERIOR_LEVEL_LABELS[k]}
                    </option>
                  ))}
                </select>
              </label>

              <label className="check-row">
                <input
                  type="checkbox"
                  checked={hasJustNecessaryCause}
                  onChange={(e) => setHasJustNecessaryCause(e.target.checked)}
                />
                <span>Just and necessary cause verified (ex iusta tantum et necessaria causa)</span>
              </label>

              <div
                className="border px-3 py-2"
                style={{ borderColor: 'var(--rule)', backgroundColor: 'var(--bg)' }}
              >
                <label className="check-row">
                  <input
                    type="checkbox"
                    checked={previewProposal29}
                    onChange={(e) => setPreviewProposal29(e.target.checked)}
                  />
                  <span
                    className="font-bold"
                    style={{ color: previewProposal29 ? 'var(--pass)' : 'var(--ink)' }}
                  >
                    Preview Proposal #29 (AP-7.1) harmonized CIC c. 1308 §§1, 4 draft
                  </span>
                </label>
              </div>
            </div>
          </fieldset>
        </div>

        {/* RIGHT COLUMN: LIVE SIDE-BY-SIDE RULING & LEAN #eval */}
        <div className="min-w-0 space-y-5">
          <div
            className="border p-4"
            style={{ borderColor: 'var(--ink)', backgroundColor: 'var(--bg)' }}
          >
            <div
              className="flex flex-wrap items-baseline justify-between gap-2 border-b pb-2"
              style={{ borderColor: 'var(--rule)' }}
            >
              <h3 className="text-[17px] font-bold" style={{ color: 'var(--ink)' }}>
                Side-by-Side CIC ↔ CCEO Ruling
              </h3>
              <span
                className={`ruling-pill ${
                  prescriptionDiverges || reductionDiverges ? 'ruling-pill-fail' : 'ruling-pill-pass'
                }`}
              >
                {prescriptionDiverges || reductionDiverges ? 'CROSS-CODE SPLIT' : 'DUAL-CODE PARITY'}
              </span>
            </div>

            <div className="mt-3 overflow-x-auto">
              <table
                className="w-full border-collapse text-left text-[13.5px]"
                style={{
                  borderTop: '2px solid var(--ink)',
                  borderBottom: '2px solid var(--ink)',
                  backgroundColor: 'var(--bg)',
                }}
              >
                <thead>
                  <tr style={{ borderBottom: '1px solid var(--ink)', color: 'var(--ink-secondary)' }}>
                    <th className="py-1.5 pr-3 font-bold">Canonical Rule</th>
                    <th className="py-1.5 pr-3 font-bold">CIC 1983</th>
                    <th className="py-1.5 pr-3 font-bold">CCEO 1990</th>
                    <th className="py-1.5 font-bold">Status</th>
                  </tr>
                </thead>
                <tbody>
                  <tr style={{ borderBottom: '1px solid var(--rule-subtle)' }}>
                    <td className="py-2 pr-3 align-top">
                      <div className="font-bold" style={{ color: 'var(--ink)' }}>
                        Property Prescription (TEMP-01)
                      </div>
                      <div className="font-mono-code text-[11.5px]" style={{ color: 'var(--ink-muted)' }}>
                        CIC c. 1270 ({cicYears} yr) vs. CCEO c. 1019 ({cceoYears} yr) · {elapsedYears} yr
                      </div>
                    </td>
                    <td className="py-2 pr-3 align-top">
                      <span className={`rect-tag ${cicPrescribed ? 'rect-tag-pass' : 'rect-tag-neutral'}`}>
                        {cicPrescribed ? 'PRESCRIBED' : 'BLOCKED'}
                      </span>
                    </td>
                    <td className="py-2 pr-3 align-top">
                      <span className={`rect-tag ${cceoPrescribed ? 'rect-tag-pass' : 'rect-tag-neutral'}`}>
                        {cceoPrescribed ? 'PRESCRIBED' : 'BLOCKED'}
                      </span>
                    </td>
                    <td className="py-2 align-top">
                      <span className={`rect-tag ${prescriptionDiverges ? 'rect-tag-fail' : 'rect-tag-pass'}`}>
                        {prescriptionDiverges ? '20-YR SPLIT' : 'CONVERGED'}
                      </span>
                    </td>
                  </tr>

                  <tr>
                    <td className="py-2 pr-3 align-top">
                      <div className="font-bold" style={{ color: 'var(--ink)' }}>
                        2022 Mass Reduction (TEMP-02)
                      </div>
                      <div className="font-mono-code text-[11.5px]" style={{ color: 'var(--ink-muted)' }}>
                        {previewProposal29
                          ? 'Patched CIC c. 1308 §§1, 4 (AP-7.1) vs. CCEO c. 1052 §§1, 5'
                          : '2022 CIC c. 1308 §§1, 4 vs. 2022 CCEO c. 1052 §§1, 5'}
                      </div>
                    </td>
                    <td className="py-2 pr-3 align-top">
                      <span
                        className={`rect-tag ${cicReductionEffective ? 'rect-tag-pass' : 'rect-tag-fail'}`}
                      >
                        {cicReductionEffective ? 'AUTHORIZED' : 'UNAUTHORIZED'}
                      </span>
                    </td>
                    <td className="py-2 pr-3 align-top">
                      <span
                        className={`rect-tag ${cceoReductionCurrent ? 'rect-tag-pass' : 'rect-tag-fail'}`}
                      >
                        {cceoReductionCurrent ? 'AUTHORIZED' : 'UNAUTHORIZED'}
                      </span>
                    </td>
                    <td className="py-2 align-top">
                      <span className={`rect-tag ${reductionDiverges ? 'rect-tag-fail' : 'rect-tag-pass'}`}>
                        {reductionDiverges
                          ? 'SUPERIOR SPLIT'
                          : previewProposal29 && cicReductionCurrent !== cceoReductionCurrent
                            ? 'PATCHED PARITY'
                            : 'CONVERGED'}
                      </span>
                    </td>
                  </tr>
                </tbody>
              </table>
            </div>

            <div className="mt-3 space-y-1.5 text-[13.5px] leading-relaxed" style={{ color: 'var(--ink-secondary)' }}>
              {!continuousGoodFaith && (
                <p>
                  <strong style={{ color: 'var(--pass)' }}>Universal Safety Floor (SAFE-TEMP-01): </strong>
                  Absence of continuous good faith invalidates prescription identically under CIC c. 198 and CCEO c. 1541 at any elapsed duration.
                </p>
              )}
              {isImprescriptibleCategory && (
                <p>
                  <strong style={{ color: 'var(--pass)' }}>Universal Safety Floor (SAFE-TEMP-01): </strong>
                  All 7 imprescriptible categories (including Mass and Divine Liturgy obligations) can never prescribe under CIC c. 199 or CCEO c. 1542.
                </p>
              )}
              {prescriptionDiverges && (
                <p>
                  <strong style={{ color: 'var(--accent)' }}>20-Year Diocesan vs. Eparchial Divergence (Years 30..49): </strong>
                  At year {elapsedYears}, diocesan property prescribes under CIC c. 1270 (30 yr), while eparchial property remains shielded under CCEO c. 1019 until year 50.
                </p>
              )}
              {reductionDiverges && (
                <p>
                  <strong style={{ color: 'var(--accent)' }}>Post-2022 Competentias Art. 9 Split: </strong>
                  A provincial Major Superior may reduce Divine Liturgy obligations under 2022 CCEO c. 1052 §1, whereas 2022 CIC c. 1308 §§1, 4 restrict religious reduction solely to the Supreme Moderator. Toggle Proposal #29 (AP-7.1) to preview harmonized parity.
                </p>
              )}
              {previewProposal29 && !reductionDiverges && cicReductionCurrent !== cceoReductionCurrent && (
                <p>
                  <strong style={{ color: 'var(--pass)' }}>Proposal #29 (AP-7.1) Applied: </strong>
                  Empowering any Major Superior (<em>omni subdelegatione exclusa</em>) eliminates the post-2022 provincial split while preserving local-superior exclusion and cause requirements.
                </p>
              )}
            </div>

            <div className="mt-3 flex flex-wrap items-center gap-x-4 gap-y-1 border-t pt-2.5 text-[12.5px]" style={{ borderColor: 'var(--rule)' }}>
              <span className="font-bold" style={{ color: 'var(--ink-secondary)' }}>
                Verified Lean theorems:
              </span>
              {(
                [
                  ['temp01_universal_diocesan_eparchial_prescription_20yr_band', 'FinalBooksBlindAudit'],
                  ['temp02_competentias_2022_mass_reduction_superior_split', 'FinalBooksBlindAudit'],
                  ['safe_temp01_good_faith_and_imprescriptible_floor', 'FinalBooksBlindAudit'],
                  ['proposal29_universal_mass_reduction_parity_and_safeguards', 'AmendmentDossierV5'],
                ] as const
              ).map(([thm, mod]) => (
                <button
                  key={thm}
                  type="button"
                  onClick={() => onJumpToTheorem(thm, mod)}
                  className="cursor-pointer font-mono-code text-[12px] underline"
                  style={{ color: 'var(--accent)' }}
                >
                  {thm}{'\u00A0'}↗
                </button>
              ))}
            </div>
          </div>

          <details className="details-90s" open>
            <summary>
              <span className="details-caret">
                Exact Lean 4 <code className="font-mono-code text-[12px]">#eval</code> Parity Check
              </span>
              <button
                type="button"
                onClick={(e) => {
                  e.preventDefault()
                  navigator.clipboard?.writeText(leanEvalSnippet)
                  setCopiedLean(true)
                  setTimeout(() => setCopiedLean(false), 1400)
                }}
                className="btn-90s font-mono-code text-[11.5px]"
              >
                {copiedLean ? '✓ Copied' : 'Copy Lean'}
              </button>
            </summary>
            <div className="p-2.5">
              <LeanCodeBlock code={leanEvalSnippet} />
            </div>
          </details>
        </div>
      </div>
    </div>
  )
}

export const SacramentsTeachingComparativeEvaluator: React.FC<ComparativeCalculatorProps> = ({
  onJumpToTheorem,
}) => {
  // SAC-03: Holy Orders Prerequisites
  const [candidateAge, setCandidateAge] = useState<number>(28)
  const [diaconateIntervalMonths, setDiaconateIntervalMonths] = useState<number>(0)
  const [theologyStudyYears, setTheologyStudyYears] = useState<number>(4)

  // SAC-02: General Absolution & Worldwide Penance
  const [hasIndividualResolution, setHasIndividualResolution] = useState<boolean>(false)
  const [hasRectorPermission, setHasRectorPermission] = useState<boolean>(false)
  const [previewProposal30, setPreviewProposal30] = useState<boolean>(false)

  // SAC-01: Emergency Baptism & Orthodox Sponsor
  const [inNecessity, setInNecessity] = useState<boolean>(true)
  const [ministerIsBaptized, setMinisterIsBaptized] = useState<boolean>(false)
  const [ministerIsParent, setMinisterIsParent] = useState<boolean>(false)
  const [properIntent, setProperIntent] = useState<boolean>(true)
  const [sponsorIsOrthodox, setSponsorIsOrthodox] = useState<boolean>(true)
  const [hasCatholicCosponsor, setHasCatholicCosponsor] = useState<boolean>(true)

  // TEACH-01: Orthogonal University Mandatum Flip
  const [isCatholicUniv, setIsCatholicUniv] = useState<boolean>(false)
  const [isTheology, setIsTheology] = useState<boolean>(true)
  const [touchesFaithOrMorals, setTouchesFaithOrMorals] = useState<boolean>(true)

  const [copiedLean, setCopiedLean] = useState<boolean>(false)

  // Exact 1-to-1 mirrors of CanonLaw.FinalBooksBlindAudit & CanonLaw.AmendmentDossierV5
  const cicMarriedDeacon = candidateAge >= 35
  const cceoMarriedDeacon = candidateAge >= 23
  const cicPresbyter = candidateAge >= 25
  const cceoPresbyter = candidateAge >= 24
  const cicInterval = diaconateIntervalMonths >= 6
  const cceoInterval = true
  const cicStudy = theologyStudyYears >= 5
  const cceoStudy = theologyStudyYears >= 4

  const cicGenAbsExplicitInvalid = !hasIndividualResolution
  const cceoGenAbsExplicitCurrent = false
  const cceoGenAbsExplicitPatched30 = !hasIndividualResolution
  const cceoGenAbsEffective = previewProposal30
    ? cceoGenAbsExplicitPatched30
    : cceoGenAbsExplicitCurrent

  const cicWorldwideLicit = true
  const cceoWorldwideLicit = hasRectorPermission

  const cicEmergencyBaptism = inNecessity && properIntent
  const cceoEmergencyBaptism = inNecessity && properIntent && (ministerIsBaptized || ministerIsParent)
  const cicOrthodoxSponsor = false
  const cceoOrthodoxSponsor = sponsorIsOrthodox && hasCatholicCosponsor

  const cicMandatum = isTheology
  const cceoMandatum = isCatholicUniv && touchesFaithOrMorals

  const anySplit =
    cicMarriedDeacon !== cceoMarriedDeacon ||
    cicPresbyter !== cceoPresbyter ||
    cicInterval !== cceoInterval ||
    cicStudy !== cceoStudy ||
    cicGenAbsExplicitInvalid !== cceoGenAbsEffective ||
    cicWorldwideLicit !== cceoWorldwideLicit ||
    cicEmergencyBaptism !== cceoEmergencyBaptism ||
    cicOrthodoxSponsor !== cceoOrthodoxSponsor ||
    cicMandatum !== cceoMandatum

  const leanEvalSnippet = useMemo(() => {
    const b = (v: boolean) => (v ? 'true' : 'false')
    return `import CanonLaw.FinalBooksBlindAudit
import CanonLaw.AmendmentDossierV5
open CanonLaw.FinalBooksBlindAudit CanonLaw.AmendmentDossierV5

#eval (cicMarriedPermDeaconAgeMet ${candidateAge}, cceoMarriedPermDeaconAgeMet ${candidateAge},
       cic962GeneralAbsolutionExplicitInvalid ${b(hasIndividualResolution)},
       cceo721GeneralAbsolutionExplicitValideWord ${b(hasIndividualResolution)},
       cceo721GeneralAbsolutionExplicitInvalidPatched30 ${b(hasIndividualResolution)},
       cic861EmergencyMinisterAuthorized ${b(inNecessity)} ${b(properIntent)},
       cceo677EmergencyMinisterEnumerated ${b(inNecessity)} ${b(ministerIsBaptized)} ${b(ministerIsParent)} ${b(properIntent)},
       cic874CodalOrthodoxGodparent ${b(sponsorIsOrthodox)} ${b(hasCatholicCosponsor)},
       cceo685CodalOrthodoxGodparent ${b(sponsorIsOrthodox)} ${b(hasCatholicCosponsor)},
       cic812MandatumRequired ${b(isTheology)},
       cceo644MandatumRequired ${b(isCatholicUniv)} ${b(touchesFaithOrMorals)})
-- ⇒ (${b(cicMarriedDeacon)}, ${b(cceoMarriedDeacon)}, ${b(cicGenAbsExplicitInvalid)}, ${b(cceoGenAbsExplicitCurrent)}, ${b(cceoGenAbsExplicitPatched30)}, ${b(cicEmergencyBaptism)}, ${b(cceoEmergencyBaptism)}, ${b(cicOrthodoxSponsor)}, ${b(cceoOrthodoxSponsor)}, ${b(cicMandatum)}, ${b(cceoMandatum)})`
  }, [
    candidateAge,
    hasIndividualResolution,
    inNecessity,
    properIntent,
    ministerIsBaptized,
    ministerIsParent,
    sponsorIsOrthodox,
    hasCatholicCosponsor,
    isTheology,
    isCatholicUniv,
    touchesFaithOrMorals,
    cicMarriedDeacon,
    cceoMarriedDeacon,
    cicGenAbsExplicitInvalid,
    cceoGenAbsExplicitCurrent,
    cceoGenAbsExplicitPatched30,
    cicEmergencyBaptism,
    cceoEmergencyBaptism,
    cicOrthodoxSponsor,
    cceoOrthodoxSponsor,
    cicMandatum,
    cceoMandatum,
  ])

  const applyPreset = (id: 'deacon28' | 'genabs' | 'baptism' | 'mandatumCic' | 'mandatumCceo') => {
    if (id === 'deacon28') {
      setCandidateAge(28)
      setDiaconateIntervalMonths(0)
      setTheologyStudyYears(4)
    } else if (id === 'genabs') {
      setHasIndividualResolution(false)
      setHasRectorPermission(false)
      setPreviewProposal30(false)
    } else if (id === 'baptism') {
      setInNecessity(true)
      setMinisterIsBaptized(false)
      setMinisterIsParent(false)
      setProperIntent(true)
      setSponsorIsOrthodox(true)
      setHasCatholicCosponsor(true)
    } else if (id === 'mandatumCic') {
      setIsCatholicUniv(false)
      setIsTheology(true)
      setTouchesFaithOrMorals(true)
    } else {
      setIsCatholicUniv(true)
      setIsTheology(false)
      setTouchesFaithOrMorals(true)
    }
  }

  return (
    <div className="mx-auto max-w-[1160px] space-y-6 px-4 py-6">
      {/* Preset Bar */}
      <div
        className="flex flex-wrap items-center justify-between gap-2 border p-2.5"
        style={{ borderColor: 'var(--rule)', backgroundColor: 'var(--bg-subtle)' }}
      >
        <div className="flex flex-wrap items-center gap-1.5">
          <span className="mr-1 text-[13.5px] font-bold" style={{ color: 'var(--ink-secondary)' }}>
            Try an example:
          </span>
          <button type="button" onClick={() => applyPreset('deacon28')} className="btn-90s">
            Deacon Age 28 · SAC-03
          </button>
          <button type="button" onClick={() => applyPreset('genabs')} className="btn-90s">
            General Absolution · SAC-02
          </button>
          <button type="button" onClick={() => applyPreset('baptism')} className="btn-90s">
            Emergency Baptism · SAC-01
          </button>
          <button type="button" onClick={() => applyPreset('mandatumCic')} className="btn-90s">
            Secular Univ Theology · TEACH-01
          </button>
          <button type="button" onClick={() => applyPreset('mandatumCceo')} className="btn-90s">
            Catholic Univ Bioethics · TEACH-01
          </button>
        </div>
        <span className="font-mono-code text-[12px]" style={{ color: 'var(--ink-muted)' }}>
          Mirrors FinalBooksBlindAudit.lean &amp; AmendmentDossierV5.lean
        </span>
      </div>

      <div className="grid gap-6 lg:grid-cols-[minmax(0,1fr)_minmax(0,1.12fr)]">
        {/* LEFT COLUMN: INPUTS */}
        <div className="min-w-0 flex flex-col gap-6">
          {/* SAC-03 */}
          <fieldset className="fieldset-90s" style={{ backgroundColor: 'var(--bg-inputs)' }}>
            <legend className="legend-90s">
              Holy Orders Prerequisites (SAC-03 · CIC cc. 1031–1032 ↔ CCEO cc. 759–760)
            </legend>
            <div className="space-y-2 text-[14px]">
              <div className="flex flex-wrap items-center justify-between gap-2">
                <label htmlFor="sac-cand-age" className="font-bold" style={{ color: 'var(--ink)' }}>
                  Candidate age (years):
                </label>
                <div className="flex items-center gap-1.5">
                  <input
                    id="sac-cand-age"
                    type="number"
                    min={18}
                    max={80}
                    value={candidateAge}
                    onChange={(e) => setCandidateAge(Math.max(18, Number(e.target.value) || 18))}
                    className="acad-input font-mono-code w-16"
                  />
                  {[23, 24, 28, 34, 35].map((a) => (
                    <button
                      key={a}
                      type="button"
                      onClick={() => setCandidateAge(a)}
                      className={`btn-90s font-mono-code text-[12px] ${candidateAge === a ? 'btn-90s-active' : ''}`}
                    >
                      {a}
                    </button>
                  ))}
                </div>
              </div>

              <div className="flex flex-wrap items-center justify-between gap-2">
                <label htmlFor="sac-interval-mo" style={{ color: 'var(--ink)' }}>
                  Diaconate-to-presbyterate interval (months; CIC ≥ 6):
                </label>
                <input
                  id="sac-interval-mo"
                  type="number"
                  min={0}
                  max={36}
                  value={diaconateIntervalMonths}
                  onChange={(e) =>
                    setDiaconateIntervalMonths(Math.max(0, Number(e.target.value) || 0))
                  }
                  className="acad-input font-mono-code w-16"
                />
              </div>

              <div className="flex flex-wrap items-center justify-between gap-2">
                <label htmlFor="sac-study-yr" style={{ color: 'var(--ink)' }}>
                  Philosophical-theological study years (CCEO ≥ 4 / CIC ≥ 5):
                </label>
                <input
                  id="sac-study-yr"
                  type="number"
                  min={0}
                  max={10}
                  value={theologyStudyYears}
                  onChange={(e) => setTheologyStudyYears(Math.max(0, Number(e.target.value) || 0))}
                  className="acad-input font-mono-code w-16"
                />
              </div>
            </div>
          </fieldset>

          {/* SAC-02 */}
          <fieldset className="fieldset-90s" style={{ backgroundColor: 'var(--bg-inputs)' }}>
            <legend className="legend-90s">
              Penance: General Absolution &amp; Worldwide Faculties (SAC-02 · CIC cc. 962, 967 ↔ CCEO cc. 721, 722)
            </legend>
            <div className="space-y-1.5 text-[14px]">
              <label className="check-row">
                <input
                  type="checkbox"
                  checked={hasIndividualResolution}
                  onChange={(e) => setHasIndividualResolution(e.target.checked)}
                />
                <span>Penitent forms resolution to confess grave sins individually</span>
              </label>
              <label className="check-row">
                <input
                  type="checkbox"
                  checked={hasRectorPermission}
                  onChange={(e) => setHasRectorPermission(e.target.checked)}
                />
                <span>At least presumed permission of local church rector (CCEO c. 722 §4)</span>
              </label>
              <div
                className="mt-1 border px-3 py-2"
                style={{ borderColor: 'var(--rule)', backgroundColor: 'var(--bg)' }}
              >
                <label className="check-row">
                  <input
                    type="checkbox"
                    checked={previewProposal30}
                    onChange={(e) => setPreviewProposal30(e.target.checked)}
                  />
                  <span
                    className="font-bold"
                    style={{ color: previewProposal30 ? 'var(--pass)' : 'var(--ink)' }}
                  >
                    Preview Proposal #30 (AP-7.2) inserting explicit valide into CCEO c. 721 §1
                  </span>
                </label>
              </div>
            </div>
          </fieldset>

          {/* SAC-01 */}
          <fieldset className="fieldset-90s" style={{ backgroundColor: 'var(--bg-inputs)' }}>
            <legend className="legend-90s">
              Emergency Baptism &amp; Orthodox Sponsor (SAC-01 · CIC cc. 861, 874 ↔ CCEO cc. 677, 685)
            </legend>
            <div className="space-y-1 text-[14px]">
              <label className="check-row">
                <input
                  type="checkbox"
                  checked={inNecessity}
                  onChange={(e) => setInNecessity(e.target.checked)}
                />
                <span>Case of urgent necessity (in casu necessitatis)</span>
              </label>
              <label className="check-row">
                <input
                  type="checkbox"
                  checked={properIntent}
                  onChange={(e) => setProperIntent(e.target.checked)}
                />
                <span>Minister has proper intention (debita intentione)</span>
              </label>
              <label className="check-row">
                <input
                  type="checkbox"
                  checked={ministerIsBaptized}
                  onChange={(e) => setMinisterIsBaptized(e.target.checked)}
                />
                <span>Emergency minister is baptized (christifidelis)</span>
              </label>
              <label className="check-row">
                <input
                  type="checkbox"
                  checked={ministerIsParent}
                  onChange={(e) => setMinisterIsParent(e.target.checked)}
                />
                <span>Emergency minister is father or mother of recipient</span>
              </label>
              <div className="my-1.5 border-t" style={{ borderColor: 'var(--rule)' }} />
              <label className="check-row">
                <input
                  type="checkbox"
                  checked={sponsorIsOrthodox}
                  onChange={(e) => setSponsorIsOrthodox(e.target.checked)}
                />
                <span>Proposed sponsor is an Eastern Orthodox Christian</span>
              </label>
              <label className="check-row">
                <input
                  type="checkbox"
                  checked={hasCatholicCosponsor}
                  onChange={(e) => setHasCatholicCosponsor(e.target.checked)}
                />
                <span>Serves alongside a Catholic co-sponsor</span>
              </label>
            </div>
          </fieldset>

          {/* TEACH-01 */}
          <fieldset className="fieldset-90s" style={{ backgroundColor: 'var(--bg-inputs)' }}>
            <legend className="legend-90s">
              University Teaching Mandatum (TEACH-01 · CIC c. 812 ↔ CCEO c. 644)
            </legend>
            <div className="space-y-1 text-[14px]">
              <label className="check-row">
                <input
                  type="checkbox"
                  checked={isCatholicUniv}
                  onChange={(e) => setIsCatholicUniv(e.target.checked)}
                />
                <span>Institution is a Catholic university (in catholicis studiorum universitatibus)</span>
              </label>
              <label className="check-row">
                <input
                  type="checkbox"
                  checked={isTheology}
                  onChange={(e) => {
                    const next = e.target.checked
                    setIsTheology(next)
                    if (next) setTouchesFaithOrMorals(true)
                  }}
                />
                <span>Subject is a theological discipline (disciplinae theologicae)</span>
              </label>
              <label className="check-row">
                <input
                  type="checkbox"
                  checked={touchesFaithOrMorals}
                  onChange={(e) => setTouchesFaithOrMorals(e.target.checked)}
                />
                <span>Subject touches faith or morals (ad fidem et mores spectantes)</span>
              </label>
            </div>
          </fieldset>
        </div>

        {/* RIGHT COLUMN: LIVE MATRIX & LEAN #eval */}
        <div className="min-w-0 space-y-5">
          <div
            className="border p-4"
            style={{ borderColor: 'var(--ink)', backgroundColor: 'var(--bg)' }}
          >
            <div
              className="flex flex-wrap items-baseline justify-between gap-2 border-b pb-2"
              style={{ borderColor: 'var(--rule)' }}
            >
              <h3 className="text-[17px] font-bold" style={{ color: 'var(--ink)' }}>
                CIC ↔ CCEO Comparative Evaluation Matrix
              </h3>
              <span className={`ruling-pill ${anySplit ? 'ruling-pill-fail' : 'ruling-pill-pass'}`}>
                {anySplit ? 'DIVERGENCE DETECTED' : 'ALL CONVERGED'}
              </span>
            </div>

            <div className="mt-3 overflow-x-auto">
              <table
                className="w-full border-collapse text-left text-[13px]"
                style={{
                  borderTop: '2px solid var(--ink)',
                  borderBottom: '2px solid var(--ink)',
                  backgroundColor: 'var(--bg)',
                }}
              >
                <thead>
                  <tr style={{ borderBottom: '1px solid var(--ink)', color: 'var(--ink-secondary)' }}>
                    <th className="py-1.5 pr-2 font-bold">Comparative Rule</th>
                    <th className="py-1.5 pr-2 font-bold">CIC 1983</th>
                    <th className="py-1.5 pr-2 font-bold">CCEO 1990</th>
                    <th className="py-1.5 font-bold">Parity</th>
                  </tr>
                </thead>
                <tbody>
                  {[
                    {
                      id: 'SAC-03 · Married Perm. Deacon Age',
                      sub: `Age ${candidateAge} (CIC ≥ 35 vs. CCEO ≥ 23)`,
                      cic: cicMarriedDeacon ? 'ELIGIBLE' : 'BARRED',
                      cceo: cceoMarriedDeacon ? 'ELIGIBLE' : 'BARRED',
                      cicPass: cicMarriedDeacon,
                      cceoPass: cceoMarriedDeacon,
                      split: cicMarriedDeacon !== cceoMarriedDeacon,
                      splitTag: '12-YR BAND',
                    },
                    {
                      id: 'SAC-03 · Presbyterate / Interval / Study',
                      sub: `Presb. ${candidateAge} (25/24) · ${diaconateIntervalMonths}mo (6/0) · ${theologyStudyYears}y (5/4)`,
                      cic: cicPresbyter && cicInterval && cicStudy ? 'ALL MET' : 'UNMET',
                      cceo: cceoPresbyter && cceoInterval && cceoStudy ? 'ALL MET' : 'UNMET',
                      cicPass: cicPresbyter && cicInterval && cicStudy,
                      cceoPass: cceoPresbyter && cceoInterval && cceoStudy,
                      split:
                        cicPresbyter !== cceoPresbyter ||
                        cicInterval !== cceoInterval ||
                        cicStudy !== cceoStudy,
                      splitTag: 'PREREQ SPLIT',
                    },
                    {
                      id: 'SAC-02 · General Absolution Explicit Valide',
                      sub: previewProposal30
                        ? 'CIC c. 962 §1 vs. Patched CCEO c. 721 §1 (AP-7.2)'
                        : 'CIC c. 962 §1 (valide) vs. CCEO c. 721 §1 (omits valide)',
                      cic: cicGenAbsExplicitInvalid ? 'EXPLICIT INVALID' : 'NO DEFECT',
                      cceo: cceoGenAbsEffective ? 'EXPLICIT INVALID' : 'NO VALIDE CLAUSE',
                      cicPass: !cicGenAbsExplicitInvalid,
                      cceoPass: !cceoGenAbsEffective,
                      split: cicGenAbsExplicitInvalid !== cceoGenAbsEffective,
                      splitTag: 'VALIDE SPLIT',
                    },
                    {
                      id: 'SAC-02 · Worldwide Confession Liceity',
                      sub: 'CIC c. 967 §2 vs. CCEO c. 722 §4 (rector permission)',
                      cic: cicWorldwideLicit ? 'LICIT' : 'ILLICIT',
                      cceo: cceoWorldwideLicit ? 'LICIT' : 'ILLICIT',
                      cicPass: cicWorldwideLicit,
                      cceoPass: cceoWorldwideLicit,
                      split: cicWorldwideLicit !== cceoWorldwideLicit,
                      splitTag: 'LICEITY SPLIT',
                    },
                    {
                      id: 'SAC-01 · Emergency Baptism Enumeration',
                      sub: 'CIC c. 861 §2 (quilibet homo) vs. CCEO c. 677 §2',
                      cic: cicEmergencyBaptism ? 'AUTHORIZED' : 'NOT AUTH.',
                      cceo: cceoEmergencyBaptism ? 'ENUMERATED' : 'OMITTED',
                      cicPass: cicEmergencyBaptism,
                      cceoPass: cceoEmergencyBaptism,
                      split: cicEmergencyBaptism !== cceoEmergencyBaptism,
                      splitTag: 'MINISTER SPLIT',
                    },
                    {
                      id: 'SAC-01 · Eastern Orthodox Godparent',
                      sub: 'CIC c. 874 §2 (witness only) vs. CCEO c. 685 §3 (patrinus)',
                      cic: cicOrthodoxSponsor ? 'GODPARENT' : 'WITNESS ONLY',
                      cceo: cceoOrthodoxSponsor ? 'GODPARENT' : 'NOT ADMITTED',
                      cicPass: cicOrthodoxSponsor,
                      cceoPass: cceoOrthodoxSponsor,
                      split: cicOrthodoxSponsor !== cceoOrthodoxSponsor,
                      splitTag: 'SPONSOR SPLIT',
                    },
                    {
                      id: 'TEACH-01 · University Mandatum',
                      sub: 'CIC c. 812 (any univ / theology) vs. CCEO c. 644 (Cath. univ / faith-morals)',
                      cic: cicMandatum ? 'REQUIRED' : 'NOT REQ.',
                      cceo: cceoMandatum ? 'REQUIRED' : 'NOT REQ.',
                      cicPass: !cicMandatum,
                      cceoPass: !cceoMandatum,
                      split: cicMandatum !== cceoMandatum,
                      splitTag: cicMandatum ? 'CIC-ONLY FLIP' : 'CCEO-ONLY FLIP',
                    },
                  ].map((row, idx, arr) => (
                    <tr
                      key={row.id}
                      style={{
                        borderBottom: idx === arr.length - 1 ? undefined : '1px solid var(--rule-subtle)',
                      }}
                    >
                      <td className="py-2 pr-2 align-top">
                        <div className="font-bold" style={{ color: 'var(--ink)' }}>
                          {row.id}
                        </div>
                        <div className="font-mono-code text-[11px]" style={{ color: 'var(--ink-muted)' }}>
                          {row.sub}
                        </div>
                      </td>
                      <td className="whitespace-nowrap py-2 pr-2 align-top">
                        <span className={`rect-tag ${row.cicPass ? 'rect-tag-pass' : 'rect-tag-neutral'}`}>
                          {row.cic}
                        </span>
                      </td>
                      <td className="whitespace-nowrap py-2 pr-2 align-top">
                        <span className={`rect-tag ${row.cceoPass ? 'rect-tag-pass' : 'rect-tag-neutral'}`}>
                          {row.cceo}
                        </span>
                      </td>
                      <td className="whitespace-nowrap py-2 align-top">
                        <span className={`rect-tag ${row.split ? 'rect-tag-fail' : 'rect-tag-pass'}`}>
                          {row.split ? row.splitTag : 'PARITY'}
                        </span>
                      </td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>

            <div className="mt-3 flex flex-wrap items-center gap-x-4 gap-y-1 border-t pt-2.5 text-[12.5px]" style={{ borderColor: 'var(--rule)' }}>
              <span className="font-bold" style={{ color: 'var(--ink-secondary)' }}>
                Verified Lean theorems:
              </span>
              {(
                [
                  ['sac03_universal_married_perm_deacon_12yr_band', 'FinalBooksBlindAudit'],
                  ['sac02_penance_general_absolution_and_worldwide_liceity_split', 'FinalBooksBlindAudit'],
                  ['sac01_emergency_baptism_and_orthodox_sponsor_split', 'FinalBooksBlindAudit'],
                  ['teach01_universal_mandatum_orthogonal_characterization', 'FinalBooksBlindAudit'],
                  ['proposal30_universal_general_absolution_parity_and_eastern_preservation', 'AmendmentDossierV5'],
                ] as const
              ).map(([thm, mod]) => (
                <button
                  key={thm}
                  type="button"
                  onClick={() => onJumpToTheorem(thm, mod)}
                  className="cursor-pointer font-mono-code text-[12px] underline"
                  style={{ color: 'var(--accent)' }}
                >
                  {thm}{'\u00A0'}↗
                </button>
              ))}
            </div>
          </div>

          <details className="details-90s" open>
            <summary>
              <span className="details-caret">
                Exact Lean 4 <code className="font-mono-code text-[12px]">#eval</code> Parity Check
              </span>
              <button
                type="button"
                onClick={(e) => {
                  e.preventDefault()
                  navigator.clipboard?.writeText(leanEvalSnippet)
                  setCopiedLean(true)
                  setTimeout(() => setCopiedLean(false), 1400)
                }}
                className="btn-90s font-mono-code text-[11.5px]"
              >
                {copiedLean ? '✓ Copied' : 'Copy Lean'}
              </button>
            </summary>
            <div className="p-2.5">
              <LeanCodeBlock code={leanEvalSnippet} />
            </div>
          </details>
        </div>
      </div>
    </div>
  )
}
