/**
 * Faithful TypeScript mirrors + live Lean 4 #eval snippet generators for:
 * - CanonLaw.OpenTexture (Strong Kleene K3 bilattice, classical-completion soundness,
 *   minimal decision-pivot sensitivity engine, and statutory doubt tie-breakers)
 * - CanonLaw.DefeasibleLogic (Catala-style Defeasible / Default-Logic meta-interpreter
 *   implementing CIC Book I cc. 16 §2, 18, 20, 24 §1, 85–86, 1290 with 4 rule bases)
 */
import type { DerivationStep } from './canonicalLogic'

// ══════════════════════════════════════════════════════════════════════════════
// 1. OPEN-TEXTURE STRONG KLEENE (K3) BILATTICE & MINIMAL DECISION PIVOTS
//    Mirrors CanonLaw/OpenTexture.lean 1:1
// ══════════════════════════════════════════════════════════════════════════════

export type TriVal = 'knownFalse' | 'openPrudential' | 'knownTrue'
export type OpenTextureDomainKey = 'marriage' | 'penal' | 'alienation'

export function ofBoolTri(b: boolean): TriVal {
  return b ? 'knownTrue' : 'knownFalse'
}

export function kNot(v: TriVal): TriVal {
  if (v === 'knownTrue') return 'knownFalse'
  if (v === 'knownFalse') return 'knownTrue'
  return 'openPrudential'
}

export function kAnd(a: TriVal, b: TriVal): TriVal {
  if (a === 'knownFalse' || b === 'knownFalse') return 'knownFalse'
  if (a === 'knownTrue' && b === 'knownTrue') return 'knownTrue'
  return 'openPrudential'
}

export function resolveInFavorOfValidity(v: TriVal): boolean {
  return v !== 'knownFalse'
}

export function resolveRequiringMoralCertitude(v: TriVal): boolean {
  return v === 'knownTrue'
}

export type CertitudeDegreeKey =
  | 'mereProbability'
  | 'preponderanceOfEvidence'
  | 'moralCertitude'
  | 'absoluteCertitude'

export type PsychicImpairmentKindKey =
  | 'noAnomaly'
  | 'mereDifficulty'
  | 'trueIncapacity'

export type ExcludedEssentialElementKey =
  | 'none'
  | 'totalMarriage'
  | 'bonumProlis'
  | 'bonumFidei'
  | 'bonumSacramenti'
  | 'bonumConiugum'

export interface RotaEvidenceInput {
  enabled: boolean
  certitudeDegree: CertitudeDegreeKey
  derivedFromActsAndProofs: boolean
  excludesPrudentPositiveDoubt: boolean
  abstractPossibilityOfContraryRemains: boolean
  antecedentToWedding: boolean
  gravePsychicAnomaly: boolean
  impairmentKind: PsychicImpairmentKindKey
  affectsCriticalDiscretion: boolean
  preventsAssumingEssentialObligations: boolean
  courtExpertEmployed: boolean
  adheresToChristianAnthropology: boolean
  answeredArt209Questions: boolean
  evidentlyUselessFromCircumstances: boolean
  positiveActOfWill: boolean
  excludedEssentialElement: ExcludedEssentialElementKey
  hasCausaSimulandi: boolean
  hasExtrajudicialConfession: boolean
  hasCorroboratingCircumstances: boolean
  extrinsicAndGraveFear: boolean
  compelledToChooseMarriage: boolean
}

export interface OpenMarriageInput {
  hasPriorBond: boolean
  hasPerpetualImpotence: boolean
  hasUndispensedConsanguinity: boolean
  formSatisfied: boolean
  lackOfDiscretion: TriVal
  psychicIncapacity: TriVal
  graveFear: TriVal
  simulation: TriVal
  rota?: RotaEvidenceInput
}

export interface OpenPenalInput {
  isCatholic: boolean
  age: number
  isLataeDelict: boolean
  hasDolus: TriVal
  actedUnderGraveFear: TriVal
  imperfectUseOfReason: TriVal
}

export interface OpenAlienationInput {
  isPublicStablePatrimony: boolean
  assetValue: number
  minSum: number
  maxSum: number
  isExVotoOrPreciousArt: boolean
  hasDiocesanBishopPermission: boolean
  hasFinanceCouncilConsent: boolean
  hasCollegeOfConsultorsConsent: boolean
  hasHolySeePermission: boolean
  disclosedPriorDivisibleParts: boolean
  hasJustCause: TriVal
  hasWrittenExpertAppraisal: TriVal
}

export interface OpenTextureSimInput {
  subDomain: OpenTextureDomainKey
  marriage: OpenMarriageInput
  penal: OpenPenalInput
  alienation: OpenAlienationInput
}

export interface PivotItem {
  leanCtor: string
  label: string
  canon: string
  isCompleteHinge: boolean
}

export interface OpenTextureSimResult {
  primaryVerdict: TriVal
  secondaryVerdict?: TriVal // For Alienation: primary = Validity, secondary = Liceity
  baseVerdict?: TriVal // Pre-Rota K3 verdict when Dignitas Connubii dossier is enabled
  basePivots?: PivotItem[]
  rotaApplied?: boolean
  rotaMoralCertitude?: boolean
  rotaExpertNormsOk?: boolean
  pivots: PivotItem[]
  validityPivots?: PivotItem[] // Always [] for Alienation (Theorem C1)
  favorIurisOutcome: boolean
  moralCertitudeOutcome: boolean
  plainSummary: string
  derivation: DerivationStep[]
  leanSnippet: string
}

function refineTri(current: TriVal, evidence: TriVal): TriVal {
  return current === 'openPrudential' ? evidence : current
}

function evalRotaDossier(r: RotaEvidenceInput) {
  const moralCert =
    r.derivedFromActsAndProofs &&
    r.excludesPrudentPositiveDoubt &&
    (r.certitudeDegree === 'moralCertitude' || r.certitudeDegree === 'absoluteCertitude')
  const expertNormsOk =
    r.evidentlyUselessFromCircumstances ||
    (r.courtExpertEmployed && r.adheresToChristianAnthropology && r.answeredArt209Questions)
  const sat1095_2 =
    r.antecedentToWedding &&
    r.gravePsychicAnomaly &&
    r.impairmentKind === 'trueIncapacity' &&
    r.affectsCriticalDiscretion
  const sat1095_3 =
    r.antecedentToWedding &&
    r.gravePsychicAnomaly &&
    r.impairmentKind === 'trueIncapacity' &&
    r.preventsAssumingEssentialObligations
  const c1095_2Tri: TriVal =
    expertNormsOk && moralCert && sat1095_2 ? 'knownTrue' : 'openPrudential'
  const c1095_3Tri: TriVal =
    expertNormsOk && moralCert && sat1095_3 ? 'knownTrue' : 'openPrudential'
  const fearTri: TriVal =
    r.extrinsicAndGraveFear && r.compelledToChooseMarriage && moralCert
      ? 'knownTrue'
      : 'openPrudential'
  const provesSim =
    r.positiveActOfWill &&
    r.excludedEssentialElement !== 'none' &&
    r.hasCausaSimulandi &&
    (r.hasExtrajudicialConfession || r.hasCorroboratingCircumstances) &&
    moralCert
  const simTri: TriVal = provesSim ? 'knownTrue' : 'openPrudential'
  return {
    moralCert,
    expertNormsOk,
    sat1095_2,
    sat1095_3,
    provesSim,
    c1095_2Tri,
    c1095_3Tri,
    fearTri,
    simTri,
  }
}

function evalMarriageTri(c: OpenMarriageInput): TriVal {
  const blackLetter = ofBoolTri(
    !c.hasPriorBond && !c.hasPerpetualImpotence && !c.hasUndispensedConsanguinity && c.formSatisfied
  )
  const consent = kAnd(
    kNot(c.lackOfDiscretion),
    kAnd(kNot(c.psychicIncapacity), kAnd(kNot(c.graveFear), kNot(c.simulation)))
  )
  return kAnd(blackLetter, consent)
}

function evalLataeTri(c: OpenPenalInput): TriVal {
  const blackLetter = ofBoolTri(c.isCatholic && c.age >= 18 && c.isLataeDelict)
  const judicial = kAnd(
    c.hasDolus,
    kAnd(kNot(c.actedUnderGraveFear), kNot(c.imperfectUseOfReason))
  )
  return kAnd(blackLetter, judicial)
}

function alienationRequiresControls(c: OpenAlienationInput): boolean {
  return c.isPublicStablePatrimony && (c.assetValue >= c.minSum || c.isExVotoOrPreciousArt)
}

function evalAlienationValidityTri(c: OpenAlienationInput): TriVal {
  if (!alienationRequiresControls(c)) return 'knownTrue'
  const needsHolySee = c.assetValue > c.maxSum || c.isExVotoOrPreciousArt
  return ofBoolTri(
    c.disclosedPriorDivisibleParts &&
      c.hasDiocesanBishopPermission &&
      c.hasFinanceCouncilConsent &&
      c.hasCollegeOfConsultorsConsent &&
      (!needsHolySee || c.hasHolySeePermission)
  )
}

function evalAlienationLiceityTri(c: OpenAlienationInput): TriVal {
  if (!alienationRequiresControls(c)) return 'knownTrue'
  return kAnd(
    evalAlienationValidityTri(c),
    kAnd(c.hasJustCause, c.hasWrittenExpertAppraisal)
  )
}

export function evaluateOpenTextureSim(input: OpenTextureSimInput): OpenTextureSimResult {
  const derivation: DerivationStep[] = []

  if (input.subDomain === 'marriage') {
    const baseCase = input.marriage
    const rota = baseCase.rota
    const rotaActive = !!rota?.enabled
    const rotaEval = rotaActive && rota ? evalRotaDossier(rota) : null

    const c: OpenMarriageInput =
      rotaActive && rotaEval
        ? {
            ...baseCase,
            lackOfDiscretion: refineTri(baseCase.lackOfDiscretion, rotaEval.c1095_2Tri),
            psychicIncapacity: refineTri(baseCase.psychicIncapacity, rotaEval.c1095_3Tri),
            graveFear: refineTri(baseCase.graveFear, rotaEval.fearTri),
            simulation: refineTri(baseCase.simulation, rotaEval.simTri),
          }
        : baseCase

    const baseRes = evalMarriageTri(baseCase)
    const res = evalMarriageTri(c)
    const factors: {
      key: keyof Pick<OpenMarriageInput, 'lackOfDiscretion' | 'psychicIncapacity' | 'graveFear' | 'simulation'>
      leanCtor: string
      label: string
      canon: string
    }[] = [
      { key: 'lackOfDiscretion', leanCtor: 'lackOfDiscretion_c1095_2', label: 'Lack of discretion (c. 1095 n. 2°)', canon: 'c. 1095 n. 2°' },
      { key: 'psychicIncapacity', leanCtor: 'psychicIncapacity_c1095_3', label: 'Psychic incapacity (c. 1095 n. 3°)', canon: 'c. 1095 n. 3°' },
      { key: 'graveFear', leanCtor: 'graveFear_c1103', label: 'Force or grave fear (c. 1103)', canon: 'c. 1103' },
      { key: 'simulation', leanCtor: 'simulation_c1101_2', label: 'Simulation (c. 1101 §2)', canon: 'c. 1101 §2' },
    ]

    const computePivots = (mc: OpenMarriageInput, v: TriVal): PivotItem[] => {
      const out: PivotItem[] = []
      if (v === 'openPrudential') {
        for (const f of factors) {
          if (mc[f.key] === 'openPrudential') {
            const vTrue = evalMarriageTri({ ...mc, [f.key]: 'knownTrue' })
            const vFalse = evalMarriageTri({ ...mc, [f.key]: 'knownFalse' })
            if (vTrue !== vFalse) {
              out.push({
                leanCtor: f.leanCtor,
                label: f.label,
                canon: f.canon,
                isCompleteHinge: vTrue !== 'openPrudential' && vFalse !== 'openPrudential',
              })
            }
          }
        }
      }
      return out
    }

    const basePivots = computePivots(baseCase, baseRes)
    const pivots = computePivots(c, res)

    const blackLetterFailed =
      c.hasPriorBond || c.hasPerpetualImpotence || c.hasUndispensedConsanguinity || !c.formSatisfied
    derivation.push({
      status: blackLetterFailed ? 'FAIL' : 'PASS',
      canon: 'cc. 1084–1117',
      rule: 'Black-letter objective validity floor',
      detail: blackLetterFailed
        ? 'An objective black-letter ground fails (prior bond, impotence, consanguinity, or missing canonical form): K₃ absorption strictly fixes validity to Known False with ZERO judicial pivots regardless of all open-textured facts or Rota dossiers.'
        : 'All black-letter objective impediments and canonical form hold; validity now depends strictly on K₃ consent evaluation.',
      theorem: rotaActive
        ? 'rota_evidence_preserves_black_letter_determinations'
        : 'black_letter_impediment_overrides_all_open_texture',
      module: rotaActive ? 'DignitasAndRota' : 'OpenTexture',
    })

    if (rotaActive && rota && rotaEval) {
      const refinedFromOpen = baseRes === 'openPrudential' && res !== 'openPrudential'
      derivation.push({
        status: rotaEval.moralCert ? 'PASS' : 'SHIELDED',
        canon: 'DC Art. 247 §§1–5; Pius XII (1942)',
        rule: 'attainsCanonicalMoralCertitude',
        detail: rotaEval.moralCert
          ? `Canonical moral certitude attained (${rota.certitudeDegree}, derived ex actis et probatis, excluding prudent positive doubt; abstract possibility of contrary does not defeat certitude per Pius XII Oct 1, 1942 AAS 34, 338–343).`
          : `Moral certitude NOT attained (${rota.certitudeDegree}${!rota.derivedFromActsAndProofs ? '; not from acts/proofs' : ''}${!rota.excludesPrudentPositiveDoubt ? '; prudent doubt remains' : ''}): mere preponderance of evidence or private knowledge must yield non constat de nullitate (DC Art. 247 §§2–3, 5).`,
        theorem: rotaEval.moralCert
          ? 'absolute_certitude_not_required_for_nullity'
          : !rota.derivedFromActsAndProofs
            ? 'private_knowledge_cannot_ground_affirmative_sentence'
            : 'preponderance_of_evidence_must_yield_non_constat',
        module: 'DignitasAndRota',
      })

      const isDifficulty = rota.impairmentKind === 'mereDifficulty'
      derivation.push({
        status: refinedFromOpen ? 'FAIL' : isDifficulty ? 'SHIELDED' : 'NOTE',
        canon: 'DC Arts. 203–209; JPII (1987/1988); c. 1101 §2',
        rule: 'resolveOpenMarriageByRotaEvidence',
        detail: refinedFromOpen
          ? `Rotal evidentiary dossier cleanly refined K₃ validity from openPrudential (${basePivots.length} pivot${basePivots.length === 1 ? '' : 's'}) to ${res} (0 remaining pivots) via monotone Strong Kleene information refinement.`
          : baseRes !== 'openPrudential'
            ? `Base case was already determined (${baseRes}); by rota_evidence_preserves_black_letter_determinations, the Rotal dossier preserves the verdict unchanged with 0 pivots.`
            : isDifficulty
              ? 'JPII 1987/1988 Rota rule: mere psychological difficulty (difficultas) NEVER invalidates under c. 1095; pivot remains openPrudential and c. 1060 favor matrimonii upholds the bond.'
              : !rotaEval.expertNormsOk && (baseCase.lackOfDiscretion === 'openPrudential' || baseCase.psychicIncapacity === 'openPrudential')
                ? 'Mandatory c. 1095 court-appointed expert norms (DC Arts. 203–209, Christian anthropology, Art. 209 questions, 2015 c. 1678 §3) not satisfied; c. 1095 pivot remains openPrudential.'
                : !rota.positiveActOfWill && baseCase.simulation === 'openPrudential'
                  ? 'c. 1101 §2 requires a positive act of the will (actus positivus voluntatis); mere attitude or preponderance without moral certitude leaves simulation openPrudential.'
                  : 'Dossier did not establish a ground with canonical moral certitude; open pivot(s) remain openPrudential and c. 1060 favor matrimonii upholds the bond.',
        theorem: refinedFromOpen
          ? baseCase.simulation === 'openPrudential' && rotaEval.simTri === 'knownTrue'
            ? 'rota_simulation_preponderance_vs_moral_certitude_bridge'
            : 'rota_moral_certitude_resolves_c1095_pivot'
          : isDifficulty
            ? 'rota_difficulty_leaves_c1095_open_and_favor_upholds_bond'
            : !rotaEval.expertNormsOk
              ? 'c1095_expert_requires_christian_anthropology_and_art209'
              : !rota.positiveActOfWill && baseCase.simulation === 'openPrudential'
                ? 'mere_attitude_without_positive_act_never_invalidates_c1101'
                : 'rota_evidence_eval_refines',
        module: 'DignitasAndRota',
      })
    }

    for (const f of factors) {
      const val = c[f.key]
      const isPiv = pivots.find((p) => p.leanCtor === f.leanCtor)
      derivation.push({
        status: val === 'knownTrue' ? 'FAIL' : val === 'knownFalse' ? 'PASS' : isPiv ? 'SHIELDED' : 'NOTE',
        canon: f.canon,
        rule: f.leanCtor,
        detail:
          val === 'knownTrue'
            ? rotaActive && baseCase[f.key] === 'openPrudential'
              ? 'Resolved to knownTrue by verified Dignitas Connubii / Roman Rota evidentiary dossier: unilaterally determines matrimonial invalidity (knownFalse) and moots all remaining open pivots.'
              : 'Confirmed defect (knownTrue): unilaterally determines matrimonial invalidity and moots all remaining open-textured inquiries.'
            : val === 'knownFalse'
              ? 'Ruled out (knownFalse): poses no obstacle to validity.'
              : isPiv
                ? isPiv.isCompleteHinge
                  ? 'Active SOLE COMPLETE HINGE: deciding this single open-textured fact strictly determines validity in both directions.'
                  : 'Active one-sided veto pivot: confirming this defect unilaterally determines invalidity (knownFalse).'
                : 'Open prudential, but MOOTED (non-pivot): fixing this factor leaves the determined K₃ verdict unchanged.',
        theorem:
          val === 'knownTrue'
            ? 'confirmed_simulation_moots_all_other_open_defects'
            : isPiv?.isCompleteHinge
              ? 'single_open_discretion_exact_pivot'
              : isPiv
                ? 'two_open_defects_both_veto_pivots'
                : 'marriage_non_pivot_invariant',
        module: 'OpenTexture',
      })
    }

    const favor = resolveInFavorOfValidity(res)
    const cert = resolveRequiringMoralCertitude(res)
    derivation.push({
      status: res === 'openPrudential' ? 'NOTE' : 'PASS',
      canon: 'cc. 1060, 1608 §4',
      rule: 'Statutory doubt tie-breakers',
      detail:
        res === 'openPrudential'
          ? 'In doubt (openPrudential), favor matrimonii (c. 1060) upholds validity (true) while moral certitude (c. 1608 §4) blocks an affirmative nullity declaration (false).'
          : `Determined K₃ outcome (${res}): both favor matrimonii (c. 1060) and moral certitude (c. 1608 §4) agree identically (${favor}).`,
      theorem: 'statutory_tieBreakers_agree_on_determined_and_diverge_on_open',
      module: 'OpenTexture',
    })

    const leanSnippet =
      rotaActive && rota
        ? `import CanonLaw.DignitasAndRota
open CanonLaw.OpenTexture
open CanonLaw.DignitasAndRota

#eval
  let openCase : OpenMarriageCase :=
    { hasPriorBond := ${baseCase.hasPriorBond}
      hasPerpetualImpotence := ${baseCase.hasPerpetualImpotence}
      hasUndispensedConsanguinity := ${baseCase.hasUndispensedConsanguinity}
      formSatisfied := ${baseCase.formSatisfied}
      lackOfDiscretion := .${baseCase.lackOfDiscretion}
      psychicIncapacity := .${baseCase.psychicIncapacity}
      graveFear := .${baseCase.graveFear}
      simulation := .${baseCase.simulation} }
  let cert : EvidentiaryBasis :=
    { degree := .${rota.certitudeDegree}
      derivedFromActsAndProofs := ${rota.derivedFromActsAndProofs}
      excludesPrudentPositiveDoubt := ${rota.excludesPrudentPositiveDoubt}
      abstractPossibilityOfContraryRemains := ${rota.abstractPossibilityOfContraryRemains} }
  let dossier : RotaEvidentiaryDossier :=
    { psychicDossier := some
        { profile :=
            { antecedentToWedding := ${rota.antecedentToWedding}
              gravePsychicAnomaly := ${rota.gravePsychicAnomaly}
              impairmentKind := .${rota.impairmentKind}
              affectsCriticalDiscretion := ${rota.affectsCriticalDiscretion}
              preventsAssumingEssentialObligations := ${rota.preventsAssumingEssentialObligations} }
          expertInquiry :=
            { ground := .psychicIncapacity_c1095
              evidentlyUselessFromCircumstances := ${rota.evidentlyUselessFromCircumstances}
              courtExpertEmployed := ${rota.courtExpertEmployed}
              adheresToChristianAnthropology := ${rota.adheresToChristianAnthropology}
              answeredArt209Questions := ${rota.answeredArt209Questions}
              privateExpertAdmittedByJudge := false }
          certitude := cert }
      fearDossier := some
        { extrinsicAndGrave := ${rota.extrinsicAndGraveFear}
          compelledToChooseMarriage := ${rota.compelledToChooseMarriage}
          certitude := cert }
      simulationDossier := some
        { positiveActOfWill := ${rota.positiveActOfWill}
          hasCausaSimulandi := ${rota.hasCausaSimulandi}
          hasExtrajudicialConfession := ${rota.hasExtrajudicialConfession}
          hasCorroboratingCircumstances := ${rota.hasCorroboratingCircumstances}
          excludedEssentialElement := ${rota.excludedEssentialElement === 'none' ? 'none' : `some .${rota.excludedEssentialElement}`}
          certitude := cert } }
  let resolved := resolveOpenMarriageByRotaEvidence openCase dossier
  (evalMarriageTri openCase, evalMarriageTri resolved, marriagePivots resolved)
-- ⇒ (CanonLaw.OpenTexture.TriVal.${baseRes}, CanonLaw.OpenTexture.TriVal.${res}, [${pivots.map((p) => `CanonLaw.OpenTexture.MarriageOpenFactor.${p.leanCtor}`).join(', ')}])`
        : `import CanonLaw.OpenTexture
open CanonLaw.OpenTexture

def openCase : OpenMarriageCase := {
  hasPriorBond := ${c.hasPriorBond},
  hasPerpetualImpotence := ${c.hasPerpetualImpotence},
  hasUndispensedConsanguinity := ${c.hasUndispensedConsanguinity},
  formSatisfied := ${c.formSatisfied},
  lackOfDiscretion := .${c.lackOfDiscretion},
  psychicIncapacity := .${c.psychicIncapacity},
  graveFear := .${c.graveFear},
  simulation := .${c.simulation}
}

#eval (evalMarriageTri openCase, marriagePivots openCase)
-- ⇒ (CanonLaw.OpenTexture.TriVal.${res}, [${pivots.map((p) => `CanonLaw.OpenTexture.MarriageOpenFactor.${p.leanCtor}`).join(', ')}])`

    const plainSummary = rotaActive
      ? res === 'knownFalse' && baseRes === 'openPrudential'
        ? `Rotal evidentiary dossier under Dignitas Connubii resolved K₃ validity from openPrudential (${basePivots.length} pivot${basePivots.length === 1 ? '' : 's'}) to Determined Invalid (knownFalse) with 0 remaining pivots.`
        : res === 'openPrudential'
          ? `Rotal evidentiary dossier did not attain canonical nullity proof (certitude: ${rota?.certitudeDegree}, c. 1095 kind: ${rota?.impairmentKind}); K₃ remains openPrudential with ${pivots.length} ${pivots.length === 1 ? 'pivot' : 'pivots'} and c. 1060 favor matrimonii upholds the bond (non constat de nullitate).`
          : `Black-letter determination (${res}) is strictly preserved under Dignitas Connubii / Roman Rota K₃ refinement with zero pivots.`
      : res === 'knownFalse'
        ? 'Strictly determined INVALID under Strong Kleene K₃ with zero remaining judicial pivots: every classical completion of any remaining open-textured facts yields invalidity.'
        : res === 'knownTrue'
          ? 'Strictly determined VALID under Strong Kleene K₃: all black-letter grounds hold and every open-textured consent defect is ruled out.'
          : `Open prudential judgment with ${pivots.length} minimal decision ${pivots.length === 1 ? 'pivot' : 'pivots'}: ${pivots.map((p) => p.label).join(', ')}. Under c. 1060 favor matrimonii, the marriage enjoys the favor of law until nullity is proved with moral certitude (c. 1608 §4).`

    return {
      primaryVerdict: res,
      baseVerdict: rotaActive ? baseRes : undefined,
      basePivots: rotaActive ? basePivots : undefined,
      rotaApplied: rotaActive,
      rotaMoralCertitude: rotaEval?.moralCert,
      rotaExpertNormsOk: rotaEval?.expertNormsOk,
      pivots,
      favorIurisOutcome: favor,
      moralCertitudeOutcome: cert,
      plainSummary,
      derivation,
      leanSnippet,
    }
  }

  if (input.subDomain === 'penal') {
    const c = input.penal
    const res = evalLataeTri(c)
    const factors: {
      key: keyof Pick<OpenPenalInput, 'hasDolus' | 'actedUnderGraveFear' | 'imperfectUseOfReason'>
      leanCtor: string
      label: string
      canon: string
    }[] = [
      { key: 'hasDolus', leanCtor: 'dolus_c1321_2', label: 'Deliberate dolus (c. 1321 §2)', canon: 'c. 1321 §2' },
      { key: 'actedUnderGraveFear', leanCtor: 'graveFear_c1324_1_5', label: 'Grave fear (c. 1324 §1 n. 5°)', canon: 'c. 1324 §1 n. 5°' },
      { key: 'imperfectUseOfReason', leanCtor: 'imperfectUseOfReason_c1324_1_1', label: 'Imperfect use of reason (c. 1324 §1 n. 1°)', canon: 'c. 1324 §1 n. 1°' },
    ]

    const pivots: PivotItem[] = []
    if (res === 'openPrudential') {
      for (const f of factors) {
        if (c[f.key] === 'openPrudential') {
          const vTrue = evalLataeTri({ ...c, [f.key]: 'knownTrue' })
          const vFalse = evalLataeTri({ ...c, [f.key]: 'knownFalse' })
          if (vTrue !== vFalse) {
            pivots.push({
              leanCtor: f.leanCtor,
              label: f.label,
              canon: f.canon,
              isCompleteHinge: vTrue !== 'openPrudential' && vFalse !== 'openPrudential',
            })
          }
        }
      }
    }

    const blackLetterBlocked = !c.isCatholic || c.age < 18 || !c.isLataeDelict
    derivation.push({
      status: blackLetterBlocked ? 'EXEMPT' : 'PASS',
      canon: c.age < 18 ? 'cc. 1323 n. 1°, 1324 §3' : 'cc. 11, 1314',
      rule: 'Black-letter penal subjection & age-18 shield',
      detail: !c.isCatholic
        ? 'Non-Catholic (c. 11): strictly immune to ecclesiastical latae sententiae (knownFalse) with ZERO judicial pivots.'
        : c.age < 18
          ? `Minor aged ${c.age} (< 18): strictly shielded from latae sententiae (cc. 1323 n. 1°, 1324 §1 n. 4° & §3) with ZERO judicial pivots regardless of open dolus, grave fear, or use of reason.`
          : !c.isLataeDelict
            ? 'Delict is not latae sententiae: automatic incurrence is strictly knownFalse with zero pivots.'
            : `Adult Catholic (age ${c.age}) committing a latae sententiae delict; incurrence now turns on K₃ judicial imputability and shields.`,
      theorem: !c.isCatholic
        ? 'non_catholic_strictly_blocks_latae_despite_open_texture'
        : c.age < 18
          ? 'minor_under_18_strictly_blocks_latae_despite_open_texture'
          : 'evalLataeTri_classical_sound',
      module: 'OpenTexture',
    })

    for (const f of factors) {
      const val = c[f.key]
      const isPiv = pivots.find((p) => p.leanCtor === f.leanCtor)
      const blocks = (f.key === 'hasDolus' && val === 'knownFalse') || (f.key !== 'hasDolus' && val === 'knownTrue')
      derivation.push({
        status: blocks ? 'EXEMPT' : val === 'openPrudential' ? (isPiv ? 'SHIELDED' : 'NOTE') : 'PASS',
        canon: f.canon,
        rule: f.leanCtor,
        detail: blocks
          ? 'Strictly blocks automatic latae sententiae incurrence (knownFalse) and moots all remaining open-textured factors.'
          : val !== 'openPrudential'
            ? `Settled (${val}): does not block incurrence.`
            : isPiv
              ? isPiv.isCompleteHinge
                ? 'Active SOLE COMPLETE HINGE: deciding this judicial fact strictly determines whether latae sententiae is incurred.'
                : 'Active sensitivity pivot: resolving this factor against incurrence unilaterally shields the offender.'
              : 'Open prudential, but MOOTED (non-pivot) by black-letter age/subjection or another settled barrier.',
        theorem:
          f.key === 'hasDolus' && val === 'knownFalse'
            ? 'no_dolus_moots_fear_and_reason'
            : isPiv?.isCompleteHinge && f.key === 'actedUnderGraveFear'
              ? 'adult_disputed_grave_fear_is_exact_pivot'
              : 'penal_non_pivot_invariant',
        module: 'OpenTexture',
      })
    }

    const leanSnippet = `import CanonLaw.OpenTexture
open CanonLaw.OpenTexture

def openPenal : OpenPenalCase := {
  isCatholic := ${c.isCatholic},
  age := ${Math.max(0, Math.floor(c.age))},
  isLataeDelict := ${c.isLataeDelict},
  hasDolus := .${c.hasDolus},
  actedUnderGraveFear := .${c.actedUnderGraveFear},
  imperfectUseOfReason := .${c.imperfectUseOfReason}
}

#eval (evalLataeTri openPenal, penalPivots openPenal)
-- ⇒ (CanonLaw.OpenTexture.TriVal.${res}, [${pivots.map((p) => `CanonLaw.OpenTexture.PenalOpenFactor.${p.leanCtor}`).join(', ')}])`

    const plainSummary =
      res === 'knownFalse'
        ? 'Latae sententiae incurrence is strictly BLOCKED (Known False) with zero remaining judicial pivots — immune to all open-textured completions.'
        : res === 'knownTrue'
          ? 'Latae sententiae penalty is strictly INCURRED (Known True): adult Catholic with confirmed dolus and no mitigating shield.'
          : `Open prudential penal boundary with ${pivots.length} minimal decision ${pivots.length === 1 ? 'pivot' : 'pivots'}: ${pivots.map((p) => p.label).join(', ')}. Under c. 1321 §1 / c. 1608 §4, penal conviction requires moral certitude.`

    return {
      primaryVerdict: res,
      pivots,
      favorIurisOutcome: resolveInFavorOfValidity(res),
      moralCertitudeOutcome: resolveRequiringMoralCertitude(res),
      plainSummary,
      derivation,
      leanSnippet,
    }
  }

  // Domain C: Book V Alienation Validity vs. Open-Textured Liceity
  const c = input.alienation
  const valRes = evalAlienationValidityTri(c)
  const licRes = evalAlienationLiceityTri(c)
  const factors: {
    key: keyof Pick<OpenAlienationInput, 'hasJustCause' | 'hasWrittenExpertAppraisal'>
    leanCtor: string
    label: string
    canon: string
  }[] = [
    { key: 'hasJustCause', leanCtor: 'justCause_c1293_1_1', label: 'Just cause (c. 1293 §1 n. 1°)', canon: 'c. 1293 §1 n. 1°' },
    { key: 'hasWrittenExpertAppraisal', leanCtor: 'writtenExpertAppraisal_c1293_1_2', label: 'Written expert appraisal (c. 1293 §1 n. 2°)', canon: 'c. 1293 §1 n. 2°' },
  ]

  const licPivots: PivotItem[] = []
  if (licRes === 'openPrudential') {
    for (const f of factors) {
      if (c[f.key] === 'openPrudential') {
        const vTrue = evalAlienationLiceityTri({ ...c, [f.key]: 'knownTrue' })
        const vFalse = evalAlienationLiceityTri({ ...c, [f.key]: 'knownFalse' })
        if (vTrue !== vFalse) {
          licPivots.push({
            leanCtor: f.leanCtor,
            label: f.label,
            canon: f.canon,
            isCompleteHinge: vTrue !== 'openPrudential' && vFalse !== 'openPrudential',
          })
        }
      }
    }
  }

  derivation.push({
    status: valRes === 'knownTrue' ? 'PASS' : 'FAIL',
    canon: 'cc. 1291–1292',
    rule: 'evalAlienationValidityTri (100% immune to open texture)',
    detail:
      valRes === 'knownTrue'
        ? 'Black-letter validity is strictly DETERMINED VALID (knownTrue) with ZERO validity pivots, completely independent of open-textured c. 1293 just cause or expert appraisal.'
        : 'Black-letter validity strictly FAILS (knownFalse): missing required c. 1292 consent, Holy See permission, or prior-parts disclosure also moots open-textured liceity.',
    theorem:
      valRes === 'knownTrue'
        ? 'alienation_validity_immune_to_open_texture'
        : 'invalid_alienation_moots_liceity_open_texture',
    module: 'OpenTexture',
  })

  for (const f of factors) {
    const val = c[f.key]
    const isPiv = licPivots.find((p) => p.leanCtor === f.leanCtor)
    derivation.push({
      status: val === 'knownFalse' ? 'ILLICIT' : val === 'knownTrue' ? 'PASS' : isPiv ? 'SHIELDED' : 'NOTE',
      canon: f.canon,
      rule: f.leanCtor,
      detail:
        val === 'knownTrue'
          ? 'Confirmed (knownTrue): satisfies this c. 1293 §1 liceity formality.'
          : val === 'knownFalse'
            ? 'Absent (knownFalse): renders the alienation illicit (without affecting c. 1292 validity).'
            : isPiv
              ? isPiv.isCompleteHinge
                ? 'Active SOLE COMPLETE HINGE for liceity (while validity remains strictly settled true with 0 pivots!).'
                : 'Active liceity pivot: absence renders the alienation illicit.'
              : 'Open prudential, but MOOTED because canonical controls do not apply or validity already failed.',
      theorem:
        isPiv?.isCompleteHinge && f.key === 'hasJustCause'
          ? 'valid_alienation_open_justCause_exact_liceity_pivot'
          : 'alienation_liceity_non_pivot_invariant',
      module: 'OpenTexture',
    })
  }

  const leanSnippet = `import CanonLaw.OpenTexture
open CanonLaw.OpenTexture

def openAlien : OpenAlienationCase := {
  isPublicStablePatrimony := ${c.isPublicStablePatrimony},
  assetValue := ${Math.max(0, Math.floor(c.assetValue))},
  minSum := ${Math.max(0, Math.floor(c.minSum))},
  maxSum := ${Math.max(0, Math.floor(c.maxSum))},
  isExVotoOrPreciousArt := ${c.isExVotoOrPreciousArt},
  hasDiocesanBishopPermission := ${c.hasDiocesanBishopPermission},
  hasFinanceCouncilConsent := ${c.hasFinanceCouncilConsent},
  hasCollegeOfConsultorsConsent := ${c.hasCollegeOfConsultorsConsent},
  hasHolySeePermission := ${c.hasHolySeePermission},
  disclosedPriorDivisibleParts := ${c.disclosedPriorDivisibleParts},
  hasJustCause := .${c.hasJustCause},
  hasWrittenExpertAppraisal := .${c.hasWrittenExpertAppraisal}
}

#eval (evalAlienationValidityTri openAlien, alienationValidityPivots openAlien,
       evalAlienationLiceityTri openAlien, alienationLiceityPivots openAlien)
-- ⇒ (CanonLaw.OpenTexture.TriVal.${valRes}, [], CanonLaw.OpenTexture.TriVal.${licRes}, [${licPivots.map((p) => `CanonLaw.OpenTexture.AlienationOpenFactor.${p.leanCtor}`).join(', ')}])`

  const plainSummary =
    valRes === 'knownFalse'
      ? 'Alienation is strictly INVALID (Known False) under black-letter c. 1292, mooting all open-textured c. 1293 liceity questions (0 validity pivots, 0 liceity pivots).'
      : licRes === 'openPrudential'
        ? `Validity is strictly DETERMINED VALID (0 validity pivots) under c. 1292 — 100% immune to open texture — while liceity under c. 1293 §1 remains Open Prudential with ${licPivots.length} ${licPivots.length === 1 ? 'pivot' : 'pivots'}: ${licPivots.map((p) => p.label).join(', ')}.`
        : licRes === 'knownTrue'
          ? 'Both validity (c. 1292) and liceity (c. 1293 §1) are strictly DETERMINED TRUE with zero remaining pivots.'
          : 'Alienation is strictly VALID (c. 1292) yet strictly ILLICIT (c. 1293 §1), with zero open-textured pivots.'

  return {
    primaryVerdict: valRes,
    secondaryVerdict: licRes,
    pivots: licPivots,
    validityPivots: [],
    favorIurisOutcome: resolveInFavorOfValidity(licRes),
    moralCertitudeOutcome: resolveRequiringMoralCertitude(licRes),
    plainSummary,
    derivation,
    leanSnippet,
  }
}

// ══════════════════════════════════════════════════════════════════════════════
// 2. DEFEASIBLE & DEFAULT-LOGIC CANONICAL META-INTERPRETER
//    Mirrors CanonLaw/DefeasibleLogic.lean 1:1
// ══════════════════════════════════════════════════════════════════════════════

export type CodeSystemKey =
  | 'cic1983'
  | 'cceo1990'
  | 'specialUniversal'
  | 'authenticInterp'
  | 'particularLaw'

export type NormTierKey =
  | 'divineNatural'
  | 'divinePositive'
  | 'authenticInterpretation'
  | 'lexSpecialis'
  | 'universalEcclesiastical'
  | 'particularEcclesiastical'

export interface DefeasibleRuleJS {
  id: string
  leanName: string
  canon: string
  label: string
  code: CodeSystemKey
  tier: NormTierKey
  promulgationYear: number
  strictInterpretation: boolean
  explicitOverrides: string[]
  conclusion: boolean
  conclusionText: string
  activeByDefault: boolean
}

export interface DefeasibleRuleBaseSpec {
  id: 'homily' | 'ecclesiaSupplet' | 'conditionedMarriage' | 'transferredFeast'
  title: string
  shortLabel: string
  canons: string
  question: string
  stateTypeName: string
  stateExpr: string
  stateDescription: string
  rules: DefeasibleRuleJS[]
  theorems: string[]
}

const TIER_RANK: Record<NormTierKey, number> = {
  particularEcclesiastical: 0,
  universalEcclesiastical: 1,
  lexSpecialis: 2,
  authenticInterpretation: 3,
  divinePositive: 4,
  divineNatural: 5,
}

export function isDivineTier(t: NormTierKey): boolean {
  return t === 'divineNatural' || t === 'divinePositive'
}

export function defeatsRule(r1: DefeasibleRuleJS, r2: DefeasibleRuleJS): { defeats: boolean; reason: string } {
  if (isDivineTier(r2.tier)) return { defeats: false, reason: 'Divine law is indefeasible' }
  if (isDivineTier(r1.tier)) return { defeats: true, reason: 'Divine law supremacy (cc. 24 §1, 85–86)' }
  if (r1.id !== r2.id && r1.explicitOverrides.includes(r2.id)) {
    return { defeats: true, reason: 'Explicit statutory override (cc. 16 §2, 20)' }
  }
  if (
    r1.tier === 'authenticInterpretation' &&
    r1.code === 'authenticInterp' &&
    r2.tier !== 'authenticInterpretation'
  ) {
    return { defeats: true, reason: 'Authentic Interpretation supremacy (c. 16 §2)' }
  }
  if (r1.code === r2.code) {
    if (TIER_RANK[r1.tier] > TIER_RANK[r2.tier]) {
      return { defeats: true, reason: 'Same-code lex specialis (c. 20)' }
    }
    if (r1.tier === r2.tier && r1.promulgationYear > r2.promulgationYear) {
      return {
        defeats: true,
        reason: `Same-code lex posterior (${r1.promulgationYear} > ${r2.promulgationYear}, c. 20)`,
      }
    }
  }
  return { defeats: false, reason: '' }
}

export interface DefeasibleResolution {
  kind: 'lacuna' | 'determinate' | 'conflict'
  outcome?: boolean
  winningRules: DefeasibleRuleJS[]
  defeatedAudit: { defeated: DefeasibleRuleJS; defeatedBy: DefeasibleRuleJS; reason: string }[]
  competingRules: DefeasibleRuleJS[]
  leanSnippet: string
}

export const DEFEASIBLE_RULE_BASES: DefeasibleRuleBaseSpec[] = [
  {
    id: 'homily',
    title: 'Lay Homily Dispensation (c. 87 §1 × c. 767 §1 + 1987 AI)',
    shortLabel: 'Homily Dispensation (c. 87 × c. 767)',
    canons: 'Book I c. 87 §1; Book III c. 767 §1; AI May 26, 1987 (AAS 79, 1249)',
    question: 'May a Diocesan Bishop invoke c. 87 §1 to dispense c. 767 §1 and permit a layperson to preach the homily at Mass?',
    stateTypeName: 'HomilyDispensationState',
    stateExpr: '⟨true, true⟩',
    stateDescription: 'bishopAttemptsDispensation := true, preacherIsLayperson := true',
    rules: [
      {
        id: 'cic_c87_1',
        leanName: 'rule_c87_1_bishopDispensation',
        canon: 'c. 87 §1',
        label: 'Diocesan Bishop dispenses universal disciplinary laws for spiritual good',
        code: 'cic1983',
        tier: 'universalEcclesiastical',
        promulgationYear: 1983,
        strictInterpretation: false,
        explicitOverrides: [],
        conclusion: true,
        conclusionText: 'Permitted (true)',
        activeByDefault: true,
      },
      {
        id: 'cic_c767_1',
        leanName: 'rule_c767_1_homilyReserved',
        canon: 'c. 767 §1',
        label: 'Liturgical homily at Mass is reserved to a priest or deacon',
        code: 'cic1983',
        tier: 'universalEcclesiastical',
        promulgationYear: 1983,
        strictInterpretation: true,
        explicitOverrides: [],
        conclusion: false,
        conclusionText: 'Barred (false)',
        activeByDefault: true,
      },
      {
        id: 'ai_1987_c767',
        leanName: 'rule_ai1987_c767_noDispensation',
        canon: 'AI May 26, 1987 (AAS 79, 1249)',
        label: 'Authentic Interpretation: Diocesan Bishop cannot dispense c. 767 §1',
        code: 'authenticInterp',
        tier: 'authenticInterpretation',
        promulgationYear: 1987,
        strictInterpretation: false,
        explicitOverrides: ['cic_c87_1'],
        conclusion: false,
        conclusionText: 'Barred (false)',
        activeByDefault: false,
      },
    ],
    theorems: [
      'homily_without_1987_ai_yields_conflict',
      'homily_with_1987_ai_resolves_determinate_false',
      'resolveDefeasible_verdict_perm',
    ],
  },
  {
    id: 'ecclesiaSupplet',
    title: 'Ecclesia Supplet Enumeration (c. 144 §2 × cc. 1111 §1, 1112)',
    shortLabel: 'Ecclesia Supplet (c. 144 §2 × c. 1112)',
    canons: 'Book I c. 144 §2; Book IV cc. 882–883, 966, 1111 §1, 1112',
    question: 'Does literal Book I c. 144 §2 supply missing marriage-assistance faculty for a delegated lay witness (c. 1112)?',
    stateTypeName: 'EcclesiaSuppletState',
    stateExpr: '⟨.layMarriageC1112, true⟩',
    stateDescription: 'facultyCase := .layMarriageC1112, hasCommonErrorOrProbableDoubt := true (toggle cleric rule vs. lay state)',
    rules: [
      {
        id: 'cic_c144_2_c1111',
        leanName: 'rule_c144_2_clericMarriage',
        canon: 'c. 144 §2 (c. 1111 §1)',
        label: 'Ecclesia supplet applies expressly to cleric marriage delegation (c. 1111 §1)',
        code: 'cic1983',
        tier: 'universalEcclesiastical',
        promulgationYear: 1983,
        strictInterpretation: false,
        explicitOverrides: [],
        conclusion: true,
        conclusionText: 'Supplied (true)',
        activeByDefault: false,
      },
      {
        id: 'cic_c144_2_c882',
        leanName: 'rule_c144_2_confirmation',
        canon: 'c. 144 §2 (cc. 882–883)',
        label: 'Ecclesia supplet applies expressly to Confirmation faculties (cc. 882–883)',
        code: 'cic1983',
        tier: 'universalEcclesiastical',
        promulgationYear: 1983,
        strictInterpretation: false,
        explicitOverrides: [],
        conclusion: true,
        conclusionText: 'Supplied (true)',
        activeByDefault: false,
      },
      {
        id: 'cic_c144_2_c966',
        leanName: 'rule_c144_2_penance',
        canon: 'c. 144 §2 (c. 966)',
        label: 'Ecclesia supplet applies expressly to Confession faculties (c. 966)',
        code: 'cic1983',
        tier: 'universalEcclesiastical',
        promulgationYear: 1983,
        strictInterpretation: false,
        explicitOverrides: [],
        conclusion: true,
        conclusionText: 'Supplied (true)',
        activeByDefault: false,
      },
    ],
    theorems: [
      'ecclesia_supplet_lay_marriage_yields_lacuna',
      'ecclesia_supplet_cleric_marriage_determinate_true',
      'lacuna_iff_no_undefeated_rules',
    ],
  },
  {
    id: 'conditionedMarriage',
    title: 'Dual-Code Conditioned Marriage (CIC c. 1102 §2 × CCEO c. 826 + Divine c. 1085)',
    shortLabel: 'Dual-Code Marriage (CIC × CCEO + Divine)',
    canons: 'CIC c. 1102 §2; CCEO c. 826; Divine Natural Law c. 1085 / CCEO c. 802',
    question: 'Is a marriage contracted under a fulfilled past or present condition valid across autonomous CIC 1983 and CCEO 1990 norms?',
    stateTypeName: 'ConditionedMarriageState',
    stateExpr: '⟨true, true, false⟩',
    stateDescription: 'hasPastOrPresentCondition := true, conditionFulfilled := true (toggle c. 1085 prior bond)',
    rules: [
      {
        id: 'cic_c1102_2',
        leanName: 'rule_cic_c1102_2_pastConditionValid',
        canon: 'CIC c. 1102 §2',
        label: 'Fulfilled past or present condition yields valid marriage in CIC 1983',
        code: 'cic1983',
        tier: 'universalEcclesiastical',
        promulgationYear: 1983,
        strictInterpretation: false,
        explicitOverrides: [],
        conclusion: true,
        conclusionText: 'Valid (true)',
        activeByDefault: true,
      },
      {
        id: 'cceo_c826',
        leanName: 'rule_cceo_c826_anyConditionInvalid',
        canon: 'CCEO c. 826',
        label: 'Any conditioned marriage is invalid in CCEO 1990 (autonomous Eastern code)',
        code: 'cceo1990',
        tier: 'universalEcclesiastical',
        promulgationYear: 1990,
        strictInterpretation: true,
        explicitOverrides: [],
        conclusion: false,
        conclusionText: 'Invalid (false)',
        activeByDefault: true,
      },
      {
        id: 'divine_c1085',
        leanName: 'rule_divine_c1085_priorBondInvalid',
        canon: 'CIC c. 1085 / CCEO c. 802 (Divine Law)',
        label: 'Prior valid marriage bond (ligamen) invalidates by divine natural law',
        code: 'cic1983',
        tier: 'divineNatural',
        promulgationYear: 1983,
        strictInterpretation: false,
        explicitOverrides: [],
        conclusion: false,
        conclusionText: 'Invalid (false)',
        activeByDefault: false,
      },
    ],
    theorems: [
      'dual_code_conditioned_marriage_yields_conflict',
      'divine_prior_bond_overrides_both_codes',
      'cross_code_ecclesiastical_rules_never_auto_defeat',
      'divine_rule_never_defeated_by_ecclesiastical',
    ],
  },
  {
    id: 'transferredFeast',
    title: 'Lex Posterior on Transferred Holy Days (2024 DLT × Jan 23, 2025 DDW Prot. n. 51/25)',
    shortLabel: 'Transferred Feast (2024 DLT × 2025 DDW)',
    canons: 'CIC c. 20 (Lex Posterior); Sept 4, 2024 DLT Letter; Jan 23, 2025 DDW Prot. n. 51/25',
    question: 'When a Holy Day of Obligation coincides with Sunday and transfers to Monday (e.g. Dec 8 → Dec 9), does the Mass obligation transfer?',
    stateTypeName: 'TransferredFeastState',
    stateExpr: '⟨true, true⟩',
    stateDescription: 'coincidesWithHigherSunday := true, feastTransferredToWeekday := true',
    rules: [
      {
        id: 'dlt_2024_sept4',
        leanName: 'rule_dlt_2024_obligationTransfers',
        canon: 'DLT Letter Sept 4, 2024',
        label: 'Sept 4, 2024 DLT letter: obligation transfers with transferred solemnity',
        code: 'specialUniversal',
        tier: 'lexSpecialis',
        promulgationYear: 2024,
        strictInterpretation: false,
        explicitOverrides: [],
        conclusion: true,
        conclusionText: 'Obligation transfers (true)',
        activeByDefault: true,
      },
      {
        id: 'ddw_2025_prot_51_25',
        leanName: 'rule_ddw_2025_note51_25_noTransfer',
        canon: 'DDW Note Jan 23, 2025 (Prot. n. 51/25)',
        label: 'Jan 23, 2025 DDW Note: occasional transfer does NOT transfer Mass obligation',
        code: 'specialUniversal',
        tier: 'lexSpecialis',
        promulgationYear: 2025,
        strictInterpretation: false,
        explicitOverrides: [],
        conclusion: false,
        conclusionText: 'Does not transfer (false)',
        activeByDefault: true,
      },
    ],
    theorems: [
      'transferred_feast_2024_dlt_alone_true',
      'transferred_feast_2025_ddw_overrides_by_lex_posterior',
      'same_code_lex_posterior',
    ],
  },
]

export function resolveDefeasibleJS(
  spec: DefeasibleRuleBaseSpec,
  activeRuleList: DefeasibleRuleJS[]
): DefeasibleResolution {
  const undefeated: DefeasibleRuleJS[] = []
  const defeatedAudit: { defeated: DefeasibleRuleJS; defeatedBy: DefeasibleRuleJS; reason: string }[] = []

  for (const r of activeRuleList) {
    let defeater: { by: DefeasibleRuleJS; reason: string } | null = null
    for (const rOther of activeRuleList) {
      const check = defeatsRule(rOther, r)
      if (check.defeats) {
        defeater = { by: rOther, reason: check.reason }
        break
      }
    }
    if (defeater) {
      defeatedAudit.push({ defeated: r, defeatedBy: defeater.by, reason: defeater.reason })
    } else {
      undefeated.push(r)
    }
  }

  let kind: 'lacuna' | 'determinate' | 'conflict'
  let outcome: boolean | undefined
  if (undefeated.length === 0) {
    kind = 'lacuna'
  } else {
    const first = undefeated[0].conclusion
    const allAgree = undefeated.every((u) => u.conclusion === first)
    if (allAgree) {
      kind = 'determinate'
      outcome = first
    } else {
      kind = 'conflict'
    }
  }

  // Generate exact compilable Lean 4 #eval snippet matching DefeasibleLogic.lean!
  let stateExpr = spec.stateExpr
  let ruleListExpr =
    activeRuleList.length === 0
      ? `([] : List (DefeasibleRule ${spec.stateTypeName} Bool))`
      : `[${activeRuleList.map((r) => r.leanName).join(', ')}]`
  if (spec.id === 'ecclesiaSupplet') {
    if (activeRuleList.length === 0) {
      stateExpr = '⟨.layMarriageC1112, true⟩'
      ruleListExpr = 'ecclesiaSuppletRuleBase'
    } else if (activeRuleList[0].id === 'cic_c144_2_c1111') {
      stateExpr = '⟨.clericMarriageC1111, true⟩'
    } else if (activeRuleList[0].id === 'cic_c144_2_c882') {
      stateExpr = '⟨.confirmationC882, true⟩'
    } else {
      stateExpr = '⟨.penanceC966, true⟩'
    }
  } else if (spec.id === 'conditionedMarriage') {
    const hasDivine = activeRuleList.some((r) => r.id === 'divine_c1085')
    stateExpr = `⟨true, true, ${hasDivine}⟩`
  }

  const expectedComment =
    kind === 'lacuna'
      ? 'CanonLaw.DefeasibleLogic.ResolutionResult.lacuna'
      : kind === 'determinate'
        ? `CanonLaw.DefeasibleLogic.ResolutionResult.determinate ${outcome} [${undefeated.map((u) => `"${u.id}"`).join(', ')}] [${defeatedAudit.map((d) => `"${d.defeated.id}"`).join(', ')}]`
        : `CanonLaw.DefeasibleLogic.ResolutionResult.conflict [${undefeated.map((u) => `("${u.id}", "${u.canon}", ${u.conclusion})`).join(', ')}]`

  const leanSnippet = `import CanonLaw.DefeasibleLogic
open CanonLaw.DefeasibleLogic

#eval resolveDefeasible ${ruleListExpr} ${stateExpr}
-- ⇒ ${expectedComment}`

  return {
    kind,
    outcome,
    winningRules: undefeated,
    defeatedAudit,
    competingRules: kind === 'conflict' ? undefeated : [],
    leanSnippet,
  }
}
