import CanonLaw.Basic
import CanonLaw.DefeasibleLogic
import CanonLaw.AuthenticInterpretationsComplete

/-!
# Refined Defeasible Rule Layer Closing All 18 Official Interpretive Nuances (`CanonLaw.RefinedDefeasibleCorpus`)

Operationalizes all **18 official 1984–2025 Authentic Interpretations and Normative
Clarifications** identified by `CanonLaw.AuthenticInterpretationsComplete.surfacedLibraryRefinements`
as refining existing library modules—plus two additional landmark rulings (June 28, 1990
c. 119 n. 1° third-scrutiny blank ballots, *AAS* 82 [1990] 845; and April 7, 2025 c. 535
parochial Baptismal Register non-erasure, *AAS* 117 [2025] 409–411, `Prot. N. 18626/2025`)—
directly inside our permutation-invariant **Defeasible Meta-Interpreter**
(`CanonLaw.DefeasibleLogic.resolveDefeasible`).

## Formal Architecture
For every single operationalized ruling (all **18/18** refining entries in
`surfacedLibraryRefinements`, plus the **2** landmark bonus rule bases = **20 rule bases**):
1. **Baseline Rule Base (`baseline*Rules`)**: Encodes the bare pre-interpretation statutory
   reading(s) of the 1983 *Codex Iuris Canonici* (or post-2015 *Mitis Iudex* text),
   mechanically demonstrating the exact `.conflict` or `.lacuna` that motivated the formal
   *dubium*.
2. **Refined Rule Base (`refined*Rules`)**: Appends the verified official interpretive rule
   (`code := .authenticInterp`, `tier := .authenticInterpretation`, c. 16 §2 / *Praedicate
   Evangelium* artt. 176–177), proving inside Lean 4's kernel that `resolveDefeasible`
   deterministically resolves the ambiguity to the exact promulgated *Responsum*.
3. **Order / Permutation Invariance (`List.Perm`)**: Every rule base is paired with a
   machine-checked theorem instantiating `DefeasibleLogic.resolveDefeasible_verdict_perm`,
   proving that arbitrarily reordering the rules NEVER changes the canonical verdict.
4. **Exact 18/18 Coverage Bijection**: Theorem `all_eighteen_refinements_operationalized`
   proves a constructive two-way bijection between `operationalizedRefinements` and
   `AuthenticInterpretationsComplete.surfacedLibraryRefinements`.
-/

namespace CanonLaw.RefinedDefeasibleCorpus

open CanonLaw
open CanonLaw.DefeasibleLogic
open CanonLaw.AuthenticInterpretationsComplete

/-! ## Section 1: Generic Defeasible Refinement Lifting Helper -/

/-- Generic permutation-invariance lifting theorem: whenever a refined rule base
deterministically resolves state `s` to `.determinate v`, EVERY arbitrary permutation
`rules'` of `rules` yields the exact same verdict `.determinate v`. -/
theorem refined_verdict_perm_invariant {S O : Type} [DecidableEq O]
    {rules rules' : List (DefeasibleRule S O)} {s : S} {v : O}
    (hdet : (resolveDefeasible rules s).verdict = .determinate v)
    (hperm : rules'.Perm rules) :
    (resolveDefeasible rules' s).verdict = .determinate v :=
  (resolveDefeasible_verdict_perm hperm s).trans hdet

/-! ## Section 2: Book I & Diocesan Governance Refinements
(`RESP-2023-18135-c119-502`, `AI-1984-c502-1a`, `AI-1984-c502-1b`, `AI-1985-c455-1`) -/

/-! ### 2.1 Refinement 1 — `RESP-2023-18135-c119-502` (Nov 8, 2023, DLT Prot. N. 18135/2023)
Diocesan Administrator Initial-Ballot 2/3 Majority (`c. 119 n. 1° × c. 421 §1`) -/

/-- State for evaluating an initial-ballot election of a Diocesan Administrator. -/
structure DiocesanAdminElectionState where
  voting : Nat
  votes : Nat
  isInitialBallot : Bool
  deriving DecidableEq, Repr, BEq

def r_c119_generalAbsMajority : DefeasibleRule DiocesanAdminElectionState Bool :=
  { id := "CIC-1983-c119-1-abs"
    canon := "c. 119 n. 1°"
    code := .cic1983
    tier := .universalEcclesiastical
    promulgationYear := 1983
    strictInterpretation := false
    explicitOverrides := []
    condition := fun s => s.isInitialBallot && decide (s.voting > 0 ∧ s.votes ≤ s.voting ∧ 2 * s.votes > s.voting)
    conclusion := true }

def r_as238_twoThirdsNeed : DefeasibleRule DiocesanAdminElectionState Bool :=
  { id := "AS-2004-n238-two-thirds"
    canon := "Apostolorum Successores n. 238"
    code := .cic1983
    tier := .universalEcclesiastical
    promulgationYear := 2004
    strictInterpretation := false
    explicitOverrides := []
    condition := fun s => s.isInitialBallot && decide (s.voting > 0 ∧ s.votes ≤ s.voting ∧ 3 * s.votes < 2 * s.voting)
    conclusion := false }

def r_dlt2023_c119_subsidiary_reject : DefeasibleRule DiocesanAdminElectionState Bool :=
  { id := "RESP-2023-18135-c119-502-reject"
    canon := "DLT Prot. N. 18135/2023 (c. 119 × AS n. 238)"
    code := .authenticInterp
    tier := .authenticInterpretation
    promulgationYear := 2023
    strictInterpretation := false
    explicitOverrides := ["CIC-1983-c119-1-abs"]
    condition := fun s => s.isInitialBallot && decide (s.voting > 0 ∧ s.votes ≤ s.voting ∧ 3 * s.votes < 2 * s.voting)
    conclusion := false }

def r_dlt2023_c119_subsidiary_elect : DefeasibleRule DiocesanAdminElectionState Bool :=
  { id := "RESP-2023-18135-c119-502-elect"
    canon := "DLT Prot. N. 18135/2023 (c. 119 × AS n. 238)"
    code := .authenticInterp
    tier := .authenticInterpretation
    promulgationYear := 2023
    strictInterpretation := false
    explicitOverrides := []
    condition := fun s => s.isInitialBallot && decide (s.voting > 0 ∧ s.votes ≤ s.voting ∧ 3 * s.votes ≥ 2 * s.voting)
    conclusion := true }

def baselineDiocesanAdminRules : List (DefeasibleRule DiocesanAdminElectionState Bool) :=
  [r_c119_generalAbsMajority]

def refinedDiocesanAdminRules : List (DefeasibleRule DiocesanAdminElectionState Bool) :=
  [r_c119_generalAbsMajority, r_as238_twoThirdsNeed,
   r_dlt2023_c119_subsidiary_reject, r_dlt2023_c119_subsidiary_elect]

/-- Witness: 5 of 9 consultors (`> 50%`, `< 2/3`) passed under bare c. 119, yet is defeated
to `.determinate false` by DLT `Prot. N. 18135/2023`, while 6 of 9 elects (`.determinate true`),
invariant under arbitrary rule permutations. -/
theorem ref01_dlt2023_diocesan_admin_two_thirds_and_perm
    (rules' : List (DefeasibleRule DiocesanAdminElectionState Bool))
    (hperm : rules'.Perm refinedDiocesanAdminRules) :
    let s5 : DiocesanAdminElectionState := { voting := 9, votes := 5, isInitialBallot := true }
    let s6 : DiocesanAdminElectionState := { voting := 9, votes := 6, isInitialBallot := true }
    (resolveDefeasible baselineDiocesanAdminRules s5).verdict = .determinate true ∧
    (resolveDefeasible refinedDiocesanAdminRules s5).verdict = .determinate false ∧
    (resolveDefeasible rules' s5).verdict = .determinate false ∧
    (resolveDefeasible rules' s6).verdict = .determinate true := by
  dsimp only
  have h5 : (resolveDefeasible refinedDiocesanAdminRules
      { voting := 9, votes := 5, isInitialBallot := true }).verdict = .determinate false := by decide
  have h6 : (resolveDefeasible refinedDiocesanAdminRules
      { voting := 9, votes := 6, isInitialBallot := true }).verdict = .determinate true := by decide
  exact ⟨by decide, h5, refined_verdict_perm_invariant h5 hperm,
    refined_verdict_perm_invariant h6 hperm⟩

/-! ### 2.2 Refinement 2 — `AI-1984-c502-1a` (July 11, 1984, *AAS* 76 [1984] 746–747)
College of Consultors Tenure After Leaving Presbyteral Council (`c. 502 §1`, dubium a) -/

structure ConsultorTenureState where
  withinQuinquennium : Bool
  leftPresbyteralCouncil : Bool
  deriving DecidableEq, Repr, BEq

def r_c502_membershipOrigin : DefeasibleRule ConsultorTenureState Bool :=
  { id := "CIC-1983-c502-1-origin"
    canon := "c. 502 §1 (ex membris consilii presbyteralis)"
    code := .cic1983
    tier := .universalEcclesiastical
    promulgationYear := 1983
    strictInterpretation := false
    explicitOverrides := []
    condition := fun s => s.withinQuinquennium && s.leftPresbyteralCouncil
    conclusion := false }

def r_c502_fixedTerm : DefeasibleRule ConsultorTenureState Bool :=
  { id := "CIC-1983-c502-1-quinquennium"
    canon := "c. 502 §1 (ad quinquennium)"
    code := .cic1983
    tier := .universalEcclesiastical
    promulgationYear := 1983
    strictInterpretation := false
    explicitOverrides := []
    condition := fun s => s.withinQuinquennium
    conclusion := true }

def r_ai1984_c502_1a : DefeasibleRule ConsultorTenureState Bool :=
  { id := "AI-1984-c502-1a"
    canon := "AI 11 July 1984, AAS 76 (1984) 746-747 (c. 502 §1 a)"
    code := .authenticInterp
    tier := .authenticInterpretation
    promulgationYear := 1984
    strictInterpretation := false
    explicitOverrides := ["CIC-1983-c502-1-origin"]
    condition := fun s => s.withinQuinquennium
    conclusion := true }

def baselineConsultorTenureRules : List (DefeasibleRule ConsultorTenureState Bool) :=
  [r_c502_membershipOrigin, r_c502_fixedTerm]

def refinedConsultorTenureRules : List (DefeasibleRule ConsultorTenureState Bool) :=
  [r_c502_membershipOrigin, r_c502_fixedTerm, r_ai1984_c502_1a]

/-- Bare c. 502 §1 produces `.conflict` when a consultor leaves the Presbyteral Council
mid-term; adding `AI-1984-c502-1a` resolves deterministically and permutation-invariantly
to `.determinate true` (consultor remains in office). -/
theorem ref02_ai1984_c502_1a_consultor_tenure_and_perm
    (rules' : List (DefeasibleRule ConsultorTenureState Bool))
    (hperm : rules'.Perm refinedConsultorTenureRules) :
    let s : ConsultorTenureState := { withinQuinquennium := true, leftPresbyteralCouncil := true }
    (resolveDefeasible baselineConsultorTenureRules s).verdict = .conflict ∧
    (resolveDefeasible refinedConsultorTenureRules s).verdict = .determinate true ∧
    (resolveDefeasible rules' s).verdict = .determinate true := by
  dsimp only
  have hdet : (resolveDefeasible refinedConsultorTenureRules
      { withinQuinquennium := true, leftPresbyteralCouncil := true }).verdict = .determinate true := by decide
  exact ⟨by decide, hdet, refined_verdict_perm_invariant hdet hperm⟩

/-! ### 2.3 Refinement 3 — `AI-1984-c502-1b` (July 11, 1984, *AAS* 76 [1984] 746–747)
Consultor Mid-Term Replacement Obligation (`c. 502 §1`, dubium b) -/

structure ConsultorReplacementState where
  consultorDepartedMidTerm : Bool
  remainingConsultors : Nat
  deriving DecidableEq, Repr, BEq

def r_c502_replaceAlways : DefeasibleRule ConsultorReplacementState Bool :=
  { id := "CIC-1983-c502-1-replace-all"
    canon := "c. 502 §1 (full-complement reading)"
    code := .cic1983
    tier := .universalEcclesiastical
    promulgationYear := 1983
    strictInterpretation := false
    explicitOverrides := []
    condition := fun s => s.consultorDepartedMidTerm
    conclusion := true }

def r_c502_noMandatoryReplace : DefeasibleRule ConsultorReplacementState Bool :=
  { id := "CIC-1983-c502-1-no-replace"
    canon := "c. 502 §1 (discretionary-appointment reading)"
    code := .cic1983
    tier := .universalEcclesiastical
    promulgationYear := 1983
    strictInterpretation := false
    explicitOverrides := []
    condition := fun s => s.consultorDepartedMidTerm && decide (s.remainingConsultors ≥ 6)
    conclusion := false }

def r_ai1984_c502_1b_ge6 : DefeasibleRule ConsultorReplacementState Bool :=
  { id := "AI-1984-c502-1b-ge6"
    canon := "AI 11 July 1984, AAS 76 (1984) 746-747 (c. 502 §1 b)"
    code := .authenticInterp
    tier := .authenticInterpretation
    promulgationYear := 1984
    strictInterpretation := false
    explicitOverrides := ["CIC-1983-c502-1-replace-all"]
    condition := fun s => s.consultorDepartedMidTerm && decide (s.remainingConsultors ≥ 6)
    conclusion := false }

def r_ai1984_c502_1b_lt6 : DefeasibleRule ConsultorReplacementState Bool :=
  { id := "AI-1984-c502-1b-lt6"
    canon := "AI 11 July 1984, AAS 76 (1984) 746-747 (c. 502 §1 b, ad mentem)"
    code := .authenticInterp
    tier := .authenticInterpretation
    promulgationYear := 1984
    strictInterpretation := false
    explicitOverrides := []
    condition := fun s => s.consultorDepartedMidTerm && decide (s.remainingConsultors < 6)
    conclusion := true }

def baselineConsultorReplacementRules : List (DefeasibleRule ConsultorReplacementState Bool) :=
  [r_c502_replaceAlways, r_c502_noMandatoryReplace]

def refinedConsultorReplacementRules : List (DefeasibleRule ConsultorReplacementState Bool) :=
  [r_c502_replaceAlways, r_c502_noMandatoryReplace, r_ai1984_c502_1b_ge6, r_ai1984_c502_1b_lt6]

/-- Bare c. 502 §1 yields `.conflict` when a consultor departs leaving 6 remaining;
`AI-1984-c502-1b` resolves `remaining = 6` to `.determinate false` and `remaining = 5` to
`.determinate true`, permutation-invariantly. -/
theorem ref03_ai1984_c502_1b_replacement_threshold_and_perm
    (rules' : List (DefeasibleRule ConsultorReplacementState Bool))
    (hperm : rules'.Perm refinedConsultorReplacementRules) :
    let s6 : ConsultorReplacementState := { consultorDepartedMidTerm := true, remainingConsultors := 6 }
    let s5 : ConsultorReplacementState := { consultorDepartedMidTerm := true, remainingConsultors := 5 }
    (resolveDefeasible baselineConsultorReplacementRules s6).verdict = .conflict ∧
    (resolveDefeasible refinedConsultorReplacementRules s6).verdict = .determinate false ∧
    (resolveDefeasible rules' s6).verdict = .determinate false ∧
    (resolveDefeasible rules' s5).verdict = .determinate true := by
  dsimp only
  have h6 : (resolveDefeasible refinedConsultorReplacementRules
      { consultorDepartedMidTerm := true, remainingConsultors := 6 }).verdict = .determinate false := by decide
  have h5 : (resolveDefeasible refinedConsultorReplacementRules
      { consultorDepartedMidTerm := true, remainingConsultors := 5 }).verdict = .determinate true := by decide
  exact ⟨by decide, h6, refined_verdict_perm_invariant h6 hperm,
    refined_verdict_perm_invariant h5 hperm⟩

/-! ### 2.4 Refinement 4 — `AI-1985-c455-1` (July 5, 1985, *AAS* 77 [1985] 771)
Episcopal Conference General Executory Decrees (`c. 455 §1 × cc. 31–33`) -/

structure ConferenceExecutoryState where
  isGeneralExecutoryDecree : Bool
  hasUniversalLawOrMandate : Bool
  twoThirdsAchieved : Bool
  hasApostolicSeeRecognitio : Bool
  deriving DecidableEq, Repr, BEq

def r_cc31_33_executoryNoRecognitio : DefeasibleRule ConferenceExecutoryState Bool :=
  { id := "CIC-1983-cc31-33-executory"
    canon := "cc. 31-33 (executive power reading)"
    code := .cic1983
    tier := .universalEcclesiastical
    promulgationYear := 1983
    strictInterpretation := false
    explicitOverrides := []
    condition := fun s => s.isGeneralExecutoryDecree && s.twoThirdsAchieved && !s.hasApostolicSeeRecognitio
    conclusion := true }

def r_c455_strictRecognitio : DefeasibleRule ConferenceExecutoryState Bool :=
  { id := "CIC-1983-c455-2-recognitio"
    canon := "c. 455 §§1-2 (general decree prerequisites)"
    code := .cic1983
    tier := .universalEcclesiastical
    promulgationYear := 1983
    strictInterpretation := false
    explicitOverrides := []
    condition := fun s => s.isGeneralExecutoryDecree &&
      (!s.hasUniversalLawOrMandate || !s.twoThirdsAchieved || !s.hasApostolicSeeRecognitio)
    conclusion := false }

def r_ai1985_c455_1_bar : DefeasibleRule ConferenceExecutoryState Bool :=
  { id := "AI-1985-c455-1-bar"
    canon := "AI 5 July 1985, AAS 77 (1985) 771 (c. 455 §1 × cc. 31-33)"
    code := .authenticInterp
    tier := .authenticInterpretation
    promulgationYear := 1985
    strictInterpretation := false
    explicitOverrides := ["CIC-1983-cc31-33-executory"]
    condition := fun s => s.isGeneralExecutoryDecree &&
      (!s.hasUniversalLawOrMandate || !s.twoThirdsAchieved || !s.hasApostolicSeeRecognitio)
    conclusion := false }

def baselineConferenceExecutoryRules : List (DefeasibleRule ConferenceExecutoryState Bool) :=
  [r_cc31_33_executoryNoRecognitio, r_c455_strictRecognitio]

def refinedConferenceExecutoryRules : List (DefeasibleRule ConferenceExecutoryState Bool) :=
  [r_cc31_33_executoryNoRecognitio, r_c455_strictRecognitio, r_ai1985_c455_1_bar]

/-- Bare cc. 31–33 vs. c. 455 yields `.conflict` for an Episcopal Conference general executory
decree lacking *recognitio*; `AI-1985-c455-1` resolves to `.determinate false`, permutation-invariantly. -/
theorem ref04_ai1985_c455_1_executory_decree_and_perm
    (rules' : List (DefeasibleRule ConferenceExecutoryState Bool))
    (hperm : rules'.Perm refinedConferenceExecutoryRules) :
    let s : ConferenceExecutoryState :=
      { isGeneralExecutoryDecree := true, hasUniversalLawOrMandate := true,
        twoThirdsAchieved := true, hasApostolicSeeRecognitio := false }
    (resolveDefeasible baselineConferenceExecutoryRules s).verdict = .conflict ∧
    (resolveDefeasible refinedConferenceExecutoryRules s).verdict = .determinate false ∧
    (resolveDefeasible rules' s).verdict = .determinate false := by
  dsimp only
  have hdet : (resolveDefeasible refinedConferenceExecutoryRules
      { isGeneralExecutoryDecree := true, hasUniversalLawOrMandate := true,
        twoThirdsAchieved := true, hasApostolicSeeRecognitio := false }).verdict = .determinate false := by decide
  exact ⟨by decide, hdet, refined_verdict_perm_invariant hdet hperm⟩

/-! ## Section 3: Consecrated Life Dismissal Refinements (`AI-1986-c700-1`, `AI-1986-c700-2`) -/

/-! ### 3.1 Refinement 5 — `AI-1986-c700-1` (May 17, 1986, *AAS* 78 [1986] 1323–1324)
Post-Confirmation-Only Notification of Religious Dismissal Decree (`c. 700`, dubium I) -/

structure DismissalNotifyState where
  issuedBySupremeModerator : Bool
  confirmedByHolySee : Bool
  deriving DecidableEq, Repr, BEq

def r_c700_preConfirmNotify : DefeasibleRule DismissalNotifyState Bool :=
  { id := "CIC-1983-c700-pre-notify"
    canon := "c. 700 (pre-confirmation notice reading)"
    code := .cic1983
    tier := .universalEcclesiastical
    promulgationYear := 1983
    strictInterpretation := false
    explicitOverrides := []
    condition := fun s => s.issuedBySupremeModerator && !s.confirmedByHolySee
    conclusion := true }

def r_c700_postConfirmOnly : DefeasibleRule DismissalNotifyState Bool :=
  { id := "CIC-1983-c700-post-only"
    canon := "c. 700 (decree lacks force until confirmed)"
    code := .cic1983
    tier := .universalEcclesiastical
    promulgationYear := 1983
    strictInterpretation := false
    explicitOverrides := []
    condition := fun s => s.issuedBySupremeModerator && !s.confirmedByHolySee
    conclusion := false }

def r_ai1986_c700_1_bar : DefeasibleRule DismissalNotifyState Bool :=
  { id := "AI-1986-c700-1-bar"
    canon := "AI 17 May 1986, AAS 78 (1986) 1323-1324 (c. 700 I)"
    code := .authenticInterp
    tier := .authenticInterpretation
    promulgationYear := 1986
    strictInterpretation := false
    explicitOverrides := ["CIC-1983-c700-pre-notify"]
    condition := fun s => s.issuedBySupremeModerator && !s.confirmedByHolySee
    conclusion := false }

def r_ai1986_c700_1_allow : DefeasibleRule DismissalNotifyState Bool :=
  { id := "AI-1986-c700-1-allow"
    canon := "AI 17 May 1986, AAS 78 (1986) 1323-1324 (c. 700 I)"
    code := .authenticInterp
    tier := .authenticInterpretation
    promulgationYear := 1986
    strictInterpretation := false
    explicitOverrides := []
    condition := fun s => s.issuedBySupremeModerator && s.confirmedByHolySee
    conclusion := true }

def baselineDismissalNotifyRules : List (DefeasibleRule DismissalNotifyState Bool) :=
  [r_c700_preConfirmNotify, r_c700_postConfirmOnly]

def refinedDismissalNotifyRules : List (DefeasibleRule DismissalNotifyState Bool) :=
  [r_c700_preConfirmNotify, r_c700_postConfirmOnly, r_ai1986_c700_1_bar, r_ai1986_c700_1_allow]

theorem ref05_ai1986_c700_1_post_confirmation_notify_and_perm
    (rules' : List (DefeasibleRule DismissalNotifyState Bool))
    (hperm : rules'.Perm refinedDismissalNotifyRules) :
    let sPre : DismissalNotifyState := { issuedBySupremeModerator := true, confirmedByHolySee := false }
    let sPost : DismissalNotifyState := { issuedBySupremeModerator := true, confirmedByHolySee := true }
    (resolveDefeasible baselineDismissalNotifyRules sPre).verdict = .conflict ∧
    (resolveDefeasible refinedDismissalNotifyRules sPre).verdict = .determinate false ∧
    (resolveDefeasible rules' sPre).verdict = .determinate false ∧
    (resolveDefeasible rules' sPost).verdict = .determinate true := by
  dsimp only
  have hPre : (resolveDefeasible refinedDismissalNotifyRules
      { issuedBySupremeModerator := true, confirmedByHolySee := false }).verdict = .determinate false := by decide
  have hPost : (resolveDefeasible refinedDismissalNotifyRules
      { issuedBySupremeModerator := true, confirmedByHolySee := true }).verdict = .determinate true := by decide
  exact ⟨by decide, hPre, refined_verdict_perm_invariant hPre hperm,
    refined_verdict_perm_invariant hPost hperm⟩

/-! ### 3.2 Refinement 6 — `AI-1986-c700-2` (May 17, 1986, *AAS* 78 [1986] 1323–1324)
Competent Forum for Suspensive Dismissal Recourse (`c. 700`, dubium II) -/

def r_c700_signaturaReading : DefeasibleRule DismissalRecourseForum Bool :=
  { id := "CIC-1983-c700-signatura"
    canon := "c. 700 × c. 1445 §2 (Signatura reading)"
    code := .cic1983
    tier := .universalEcclesiastical
    promulgationYear := 1983
    strictInterpretation := false
    explicitOverrides := []
    condition := fun f => f == .apostolicSignatura
    conclusion := true }

def r_c700_dicasteryReading : DefeasibleRule DismissalRecourseForum Bool :=
  { id := "CIC-1983-c700-diclsal"
    canon := "c. 700 (competent confirming congregation reading)"
    code := .cic1983
    tier := .universalEcclesiastical
    promulgationYear := 1983
    strictInterpretation := false
    explicitOverrides := []
    condition := fun f => f == .apostolicSignatura
    conclusion := false }

def r_ai1986_c700_2_diclsal : DefeasibleRule DismissalRecourseForum Bool :=
  { id := "AI-1986-c700-2-diclsal"
    canon := "AI 17 May 1986, AAS 78 (1986) 1323-1324 (c. 700 II)"
    code := .authenticInterp
    tier := .authenticInterpretation
    promulgationYear := 1986
    strictInterpretation := false
    explicitOverrides := []
    condition := fun f => f == .dicasteryForConsecratedLife
    conclusion := true }

def r_ai1986_c700_2_noSignatura : DefeasibleRule DismissalRecourseForum Bool :=
  { id := "AI-1986-c700-2-no-signatura"
    canon := "AI 17 May 1986, AAS 78 (1986) 1323-1324 (c. 700 II)"
    code := .authenticInterp
    tier := .authenticInterpretation
    promulgationYear := 1986
    strictInterpretation := false
    explicitOverrides := ["CIC-1983-c700-signatura"]
    condition := fun f => f == .apostolicSignatura
    conclusion := false }

def baselineDismissalForumRules : List (DefeasibleRule DismissalRecourseForum Bool) :=
  [r_c700_signaturaReading, r_c700_dicasteryReading]

def refinedDismissalForumRules : List (DefeasibleRule DismissalRecourseForum Bool) :=
  [r_c700_signaturaReading, r_c700_dicasteryReading,
   r_ai1986_c700_2_diclsal, r_ai1986_c700_2_noSignatura]

theorem ref06_ai1986_c700_2_recourse_forum_and_perm
    (rules' : List (DefeasibleRule DismissalRecourseForum Bool))
    (hperm : rules'.Perm refinedDismissalForumRules) :
    (resolveDefeasible baselineDismissalForumRules .apostolicSignatura).verdict = .conflict ∧
    (resolveDefeasible refinedDismissalForumRules .apostolicSignatura).verdict = .determinate false ∧
    (resolveDefeasible rules' .apostolicSignatura).verdict = .determinate false ∧
    (resolveDefeasible rules' .dicasteryForConsecratedLife).verdict = .determinate true := by
  have hSig : (resolveDefeasible refinedDismissalForumRules .apostolicSignatura).verdict = .determinate false := by decide
  have hDic : (resolveDefeasible refinedDismissalForumRules .dicasteryForConsecratedLife).verdict = .determinate true := by decide
  exact ⟨by decide, hSig, refined_verdict_perm_invariant hSig hperm,
    refined_verdict_perm_invariant hDic hperm⟩

/-! ## Section 4: Book III Teaching Office Refinement (`AI-1987-c830-3`) -/

/-! ### 4.1 Refinement 7 — `AI-1987-c830-3` (June 20, 1987, *AAS* 79 [1987] 1249)
Mandatory Printed *Imprimatur* Disclosure in Published Books (`c. 830 §3`) -/

def r_c830_unprintedGrantSuffices : DefeasibleRule PublishedImprimaturNotice Bool :=
  { id := "CIC-1983-c830-3-grant-only"
    canon := "c. 830 §3 (grant-only reading)"
    code := .cic1983
    tier := .universalEcclesiastical
    promulgationYear := 1983
    strictInterpretation := false
    explicitOverrides := []
    condition := fun n => n.hasValidLocalOrdinaryGrant
    conclusion := true }

def r_c830_printedNoticeRequired : DefeasibleRule PublishedImprimaturNotice Bool :=
  { id := "CIC-1983-c830-3-print-reading"
    canon := "c. 830 §3 (printed-notice reading)"
    code := .cic1983
    tier := .universalEcclesiastical
    promulgationYear := 1983
    strictInterpretation := false
    explicitOverrides := []
    condition := fun n => n.hasValidLocalOrdinaryGrant && !satisfiesPrintedImprimatur1987 n
    conclusion := false }

def r_ai1987_c830_3_fail : DefeasibleRule PublishedImprimaturNotice Bool :=
  { id := "AI-1987-c830-3-fail"
    canon := "AI 20 June 1987, AAS 79 (1987) 1249 (c. 830 §3)"
    code := .authenticInterp
    tier := .authenticInterpretation
    promulgationYear := 1987
    strictInterpretation := false
    explicitOverrides := ["CIC-1983-c830-3-grant-only"]
    condition := fun n => !satisfiesPrintedImprimatur1987 n
    conclusion := false }

def r_ai1987_c830_3_pass : DefeasibleRule PublishedImprimaturNotice Bool :=
  { id := "AI-1987-c830-3-pass"
    canon := "AI 20 June 1987, AAS 79 (1987) 1249 (c. 830 §3)"
    code := .authenticInterp
    tier := .authenticInterpretation
    promulgationYear := 1987
    strictInterpretation := false
    explicitOverrides := []
    condition := fun n => satisfiesPrintedImprimatur1987 n
    conclusion := true }

def baselineImprimaturPrintRules : List (DefeasibleRule PublishedImprimaturNotice Bool) :=
  [r_c830_unprintedGrantSuffices, r_c830_printedNoticeRequired]

def refinedImprimaturPrintRules : List (DefeasibleRule PublishedImprimaturNotice Bool) :=
  [r_c830_unprintedGrantSuffices, r_c830_printedNoticeRequired,
   r_ai1987_c830_3_fail, r_ai1987_c830_3_pass]

theorem ref07_ai1987_c830_3_printed_imprimatur_and_perm
    (rules' : List (DefeasibleRule PublishedImprimaturNotice Bool))
    (hperm : rules'.Perm refinedImprimaturPrintRules) :
    let nOmit : PublishedImprimaturNotice :=
      { hasValidLocalOrdinaryGrant := true, printedInPublishedBook := false,
        statesGrantorName := false, statesDateOfGrant := false, statesPlaceOfGrant := false }
    let nFull : PublishedImprimaturNotice :=
      { hasValidLocalOrdinaryGrant := true, printedInPublishedBook := true,
        statesGrantorName := true, statesDateOfGrant := true, statesPlaceOfGrant := true }
    (resolveDefeasible baselineImprimaturPrintRules nOmit).verdict = .conflict ∧
    (resolveDefeasible refinedImprimaturPrintRules nOmit).verdict = .determinate false ∧
    (resolveDefeasible rules' nOmit).verdict = .determinate false ∧
    (resolveDefeasible rules' nFull).verdict = .determinate true := by
  dsimp only
  have hOmit : (resolveDefeasible refinedImprimaturPrintRules
      { hasValidLocalOrdinaryGrant := true, printedInPublishedBook := false,
        statesGrantorName := false, statesDateOfGrant := false, statesPlaceOfGrant := false }).verdict = .determinate false := by decide
  have hFull : (resolveDefeasible refinedImprimaturPrintRules
      { hasValidLocalOrdinaryGrant := true, printedInPublishedBook := true,
        statesGrantorName := true, statesDateOfGrant := true, statesPlaceOfGrant := true }).verdict = .determinate true := by decide
  exact ⟨by decide, hOmit, refined_verdict_perm_invariant hOmit hperm,
    refined_verdict_perm_invariant hFull hperm⟩

/-! ## Section 5: Book IV Sacraments & Mass Stipend Refinements
(`AI-1987-c951-1`, `AI-1988-c910-2`, `AI-1998-c964-2`, `AI-2016-c1041-4-5`) -/

/-! ### 5.1 Refinement 8 — `AI-1987-c951-1` (April 23, 1987, *AAS* 79 [1987] 1132)
Competent Ordinary for Surplus Binated Mass Offerings (`c. 951 §1`) -/

def r_c951_territorialLocalOrdinary : DefeasibleRule CelebrantOfficeStatus StipendCompetentOrdinary :=
  { id := "CIC-1983-c951-1-local"
    canon := "c. 951 §1 (territorial Local Ordinary reading)"
    code := .cic1983
    tier := .universalEcclesiastical
    promulgationYear := 1983
    strictInterpretation := false
    explicitOverrides := []
    condition := fun _ => true
    conclusion := .localOrdinary }

def r_c951_personalReligiousOrdinary : DefeasibleRule CelebrantOfficeStatus StipendCompetentOrdinary :=
  { id := "CIC-1983-c951-1-religious"
    canon := "c. 951 §1 × c. 134 §1 (religious Ordinary reading)"
    code := .cic1983
    tier := .universalEcclesiastical
    promulgationYear := 1983
    strictInterpretation := false
    explicitOverrides := []
    condition := fun st => st == .nonParishReligiousPriest
    conclusion := .properReligiousOrdinary }

def r_ai1987_c951_localForPastors : DefeasibleRule CelebrantOfficeStatus StipendCompetentOrdinary :=
  { id := "AI-1987-c951-1-pastors"
    canon := "AI 23 April 1987, AAS 79 (1987) 1132 (c. 951 §1, pastors/vicars)"
    code := .authenticInterp
    tier := .authenticInterpretation
    promulgationYear := 1987
    strictInterpretation := false
    explicitOverrides := []
    condition := fun st => match st with | .pastor _ | .parochialVicar _ => true | _ => false
    conclusion := .localOrdinary }

def r_ai1987_c951_properReligious : DefeasibleRule CelebrantOfficeStatus StipendCompetentOrdinary :=
  { id := "AI-1987-c951-1-proper-religious"
    canon := "AI 23 April 1987, AAS 79 (1987) 1132 (c. 951 §1, religious)"
    code := .authenticInterp
    tier := .authenticInterpretation
    promulgationYear := 1987
    strictInterpretation := false
    explicitOverrides := ["CIC-1983-c951-1-local"]
    condition := fun st => st == .nonParishReligiousPriest
    conclusion := .properReligiousOrdinary }

def r_ai1987_c951_properDiocesan : DefeasibleRule CelebrantOfficeStatus StipendCompetentOrdinary :=
  { id := "AI-1987-c951-1-proper-diocesan"
    canon := "AI 23 April 1987, AAS 79 (1987) 1132 (c. 951 §1, secular)"
    code := .authenticInterp
    tier := .authenticInterpretation
    promulgationYear := 1987
    strictInterpretation := false
    explicitOverrides := ["CIC-1983-c951-1-local"]
    condition := fun st => st == .nonParishDiocesanPriest
    conclusion := .properDiocesanOrdinary }

def baselineBinatedStipendRules : List (DefeasibleRule CelebrantOfficeStatus StipendCompetentOrdinary) :=
  [r_c951_territorialLocalOrdinary, r_c951_personalReligiousOrdinary]

def refinedBinatedStipendRules : List (DefeasibleRule CelebrantOfficeStatus StipendCompetentOrdinary) :=
  [r_c951_territorialLocalOrdinary, r_c951_personalReligiousOrdinary,
   r_ai1987_c951_localForPastors, r_ai1987_c951_properReligious, r_ai1987_c951_properDiocesan]

/-- **April 23, 1987 AI (*AAS* 79 [1987] 1132)**: Bare c. 951 §1 yields `.conflict` for a
non-parish religious priest celebrating a binated Mass; adding the 1987 AI resolves EVERY
`CelebrantOfficeStatus` deterministically to `competentStipendOrdinary1987 st`, invariant
under arbitrary rule permutation. -/
theorem ref08_ai1987_c951_1_binated_stipend_ordinary_and_perm
    (rules' : List (DefeasibleRule CelebrantOfficeStatus StipendCompetentOrdinary))
    (hperm : rules'.Perm refinedBinatedStipendRules) :
    (resolveDefeasible baselineBinatedStipendRules .nonParishReligiousPriest).verdict = .conflict ∧
    (∀ st : CelebrantOfficeStatus,
      (resolveDefeasible rules' st).verdict = .determinate (competentStipendOrdinary1987 st)) := by
  refine ⟨by decide, ?_⟩
  intro st
  have hdet : (resolveDefeasible refinedBinatedStipendRules st).verdict =
      .determinate (competentStipendOrdinary1987 st) := by
    cases st with
    | pastor r => cases r <;> decide
    | parochialVicar r => cases r <;> decide
    | nonParishReligiousPriest => decide
    | nonParishDiocesanPriest => decide
  exact refined_verdict_perm_invariant hdet hperm

/-! ### 5.2 Refinement 9 — `AI-1988-c910-2` (June 1, 1988, *AAS* 80 [1988] 1373)
Extraordinary Minister Barred When Unimpeded Ordinary Ministers Present (`c. 910 §2 × c. 230 §3`) -/

structure ExtraordinaryMinisterState where
  isDeputed : Bool
  unimpededOrdinaryPresentInChurch : Bool
  ordinaryParticipatingInCelebration : Bool
  extraordinaryNeedExists : Bool
  deriving DecidableEq, Repr, BEq

def r_c910_deputedAssists : DefeasibleRule ExtraordinaryMinisterState Bool :=
  { id := "CIC-1983-c910-2-assist"
    canon := "c. 910 §2 (broad-assistance reading)"
    code := .cic1983
    tier := .universalEcclesiastical
    promulgationYear := 1983
    strictInterpretation := false
    explicitOverrides := []
    condition := fun s => s.isDeputed && s.extraordinaryNeedExists && !s.ordinaryParticipatingInCelebration
    conclusion := true }

def r_c230_strictSubsidiarity : DefeasibleRule ExtraordinaryMinisterState Bool :=
  { id := "CIC-1983-c230-3-subsidiary"
    canon := "c. 230 §3 (ubi ministrorum copia desit)"
    code := .cic1983
    tier := .universalEcclesiastical
    promulgationYear := 1983
    strictInterpretation := false
    explicitOverrides := []
    condition := fun s => s.unimpededOrdinaryPresentInChurch
    conclusion := false }

def r_ai1988_c910_2_bar : DefeasibleRule ExtraordinaryMinisterState Bool :=
  { id := "AI-1988-c910-2-bar"
    canon := "AI 1 June 1988, AAS 80 (1988) 1373 (c. 910 §2 × c. 230 §3)"
    code := .authenticInterp
    tier := .authenticInterpretation
    promulgationYear := 1988
    strictInterpretation := false
    explicitOverrides := ["CIC-1983-c910-2-assist"]
    condition := fun s => s.unimpededOrdinaryPresentInChurch
    conclusion := false }

def baselineExtraordinaryMinisterRules : List (DefeasibleRule ExtraordinaryMinisterState Bool) :=
  [r_c910_deputedAssists, r_c230_strictSubsidiarity]

def refinedExtraordinaryMinisterRules : List (DefeasibleRule ExtraordinaryMinisterState Bool) :=
  [r_c910_deputedAssists, r_c230_strictSubsidiarity, r_ai1988_c910_2_bar]

theorem ref09_ai1988_c910_2_extraordinary_minister_bar_and_perm
    (rules' : List (DefeasibleRule ExtraordinaryMinisterState Bool))
    (hperm : rules'.Perm refinedExtraordinaryMinisterRules) :
    let s : ExtraordinaryMinisterState :=
      { isDeputed := true, unimpededOrdinaryPresentInChurch := true,
        ordinaryParticipatingInCelebration := false, extraordinaryNeedExists := true }
    (resolveDefeasible baselineExtraordinaryMinisterRules s).verdict = .conflict ∧
    (resolveDefeasible refinedExtraordinaryMinisterRules s).verdict = .determinate false ∧
    (resolveDefeasible rules' s).verdict = .determinate false := by
  dsimp only
  have hdet : (resolveDefeasible refinedExtraordinaryMinisterRules
      { isDeputed := true, unimpededOrdinaryPresentInChurch := true,
        ordinaryParticipatingInCelebration := false, extraordinaryNeedExists := true }).verdict = .determinate false := by decide
  exact ⟨by decide, hdet, refined_verdict_perm_invariant hdet hperm⟩

/-! ### 5.3 Refinement 10 — `AI-1998-c964-2` (July 7, 1998, *AAS* 90 [1998] 711)
Confessor's Legitimate Requirement of Fixed-Grille Confessional (`c. 964 §2`) -/

structure ConfessionalGrilleState where
  hasJustCause : Bool
  isCaseOfNecessity : Bool
  penitentRequestsFaceToFace : Bool
  deriving DecidableEq, Repr, BEq

def r_c964_penitentPreference : DefeasibleRule ConfessionalGrilleState Bool :=
  { id := "CIC-1983-c964-2-penitent-choice"
    canon := "c. 964 §2 (penitent-choice reading)"
    code := .cic1983
    tier := .universalEcclesiastical
    promulgationYear := 1983
    strictInterpretation := false
    explicitOverrides := []
    condition := fun s => s.penitentRequestsFaceToFace
    conclusion := false }

def r_c964_grilleSafeguard : DefeasibleRule ConfessionalGrilleState Bool :=
  { id := "CIC-1983-c964-2-grille"
    canon := "c. 964 §2 (fixed-grille safeguard)"
    code := .cic1983
    tier := .universalEcclesiastical
    promulgationYear := 1983
    strictInterpretation := false
    explicitOverrides := []
    condition := fun s => s.hasJustCause && !s.isCaseOfNecessity
    conclusion := true }

def r_ai1998_c964_2 : DefeasibleRule ConfessionalGrilleState Bool :=
  { id := "AI-1998-c964-2"
    canon := "AI 7 July 1998, AAS 90 (1998) 711 (c. 964 §2)"
    code := .authenticInterp
    tier := .authenticInterpretation
    promulgationYear := 1998
    strictInterpretation := false
    explicitOverrides := ["CIC-1983-c964-2-penitent-choice"]
    condition := fun s => s.hasJustCause && !s.isCaseOfNecessity
    conclusion := true }

def baselineConfessionalGrilleRules : List (DefeasibleRule ConfessionalGrilleState Bool) :=
  [r_c964_penitentPreference, r_c964_grilleSafeguard]

def refinedConfessionalGrilleRules : List (DefeasibleRule ConfessionalGrilleState Bool) :=
  [r_c964_penitentPreference, r_c964_grilleSafeguard, r_ai1998_c964_2]

theorem ref10_ai1998_c964_2_fixed_grille_and_perm
    (rules' : List (DefeasibleRule ConfessionalGrilleState Bool))
    (hperm : rules'.Perm refinedConfessionalGrilleRules) :
    let s : ConfessionalGrilleState :=
      { hasJustCause := true, isCaseOfNecessity := false, penitentRequestsFaceToFace := true }
    (resolveDefeasible baselineConfessionalGrilleRules s).verdict = .conflict ∧
    (resolveDefeasible refinedConfessionalGrilleRules s).verdict = .determinate true ∧
    (resolveDefeasible rules' s).verdict = .determinate true := by
  dsimp only
  have hdet : (resolveDefeasible refinedConfessionalGrilleRules
      { hasJustCause := true, isCaseOfNecessity := false, penitentRequestsFaceToFace := true }).verdict = .determinate true := by decide
  exact ⟨by decide, hdet, refined_verdict_perm_invariant hdet hperm⟩

/-! ### 5.4 Refinement 11 — `AI-2016-c1041-4-5` (May 31, 2016, *AAS* 108 [2016] 707)
Ordination Irregularities `c. 1041 nn. 4–5` Binding Non-Catholics (`c. 1041 × c. 11`) -/

structure Canon1041CandidateState where
  wasCatholicAtAct : Bool
  act : Canon1041DelictAct
  deriving DecidableEq, Repr, BEq

def r_c11_ecclesiasticalCatholicsOnly : DefeasibleRule Canon1041CandidateState Bool :=
  { id := "CIC-1983-c11-catholics-only"
    canon := "c. 11 (merely ecclesiastical laws bind Catholics only)"
    code := .cic1983
    tier := .universalEcclesiastical
    promulgationYear := 1983
    strictInterpretation := false
    explicitOverrides := []
    condition := fun s => !s.wasCatholicAtAct
    conclusion := false }

def r_c1041_universalSuitability : DefeasibleRule Canon1041CandidateState Bool :=
  { id := "CIC-1983-c1041-4-5-suitability"
    canon := "c. 1041 nn. 4-5 (objective irregularity for sacred orders)"
    code := .cic1983
    tier := .universalEcclesiastical
    promulgationYear := 1983
    strictInterpretation := false
    explicitOverrides := []
    condition := fun _ => true
    conclusion := true }

def r_ai2016_c1041_4_5 : DefeasibleRule Canon1041CandidateState Bool :=
  { id := "AI-2016-c1041-4-5"
    canon := "AI 31 May 2016, AAS 108 (2016) 707 (c. 1041 nn. 4-5)"
    code := .authenticInterp
    tier := .authenticInterpretation
    promulgationYear := 2016
    strictInterpretation := false
    explicitOverrides := ["CIC-1983-c11-catholics-only"]
    condition := fun _ => true
    conclusion := true }

def baselineCanon1041Rules : List (DefeasibleRule Canon1041CandidateState Bool) :=
  [r_c11_ecclesiasticalCatholicsOnly, r_c1041_universalSuitability]

def refinedCanon1041Rules : List (DefeasibleRule Canon1041CandidateState Bool) :=
  [r_c11_ecclesiasticalCatholicsOnly, r_c1041_universalSuitability, r_ai2016_c1041_4_5]

/-- **May 31, 2016 AI (*AAS* 108 [2016] 707)**: For ALL four acts in c. 1041 nn. 4–5
committed while non-Catholic, bare c. 11 vs. c. 1041 yields `.conflict`, whereas adding
`AI-2016-c1041-4-5` resolves deterministically and permutation-invariantly to `.determinate true`. -/
theorem ref11_ai2016_c1041_non_catholics_and_perm
    (rules' : List (DefeasibleRule Canon1041CandidateState Bool))
    (hperm : rules'.Perm refinedCanon1041Rules) (act : Canon1041DelictAct) :
    let s : Canon1041CandidateState := { wasCatholicAtAct := false, act := act }
    (resolveDefeasible baselineCanon1041Rules s).verdict = .conflict ∧
    (resolveDefeasible refinedCanon1041Rules s).verdict = .determinate true ∧
    (resolveDefeasible rules' s).verdict = .determinate true := by
  dsimp only
  have hbase : (resolveDefeasible baselineCanon1041Rules
      { wasCatholicAtAct := false, act := act }).verdict = .conflict := by
    cases act <;> decide
  have hdet : (resolveDefeasible refinedCanon1041Rules
      { wasCatholicAtAct := false, act := act }).verdict = .determinate true := by
    cases act <;> decide
  exact ⟨hbase, hdet, refined_verdict_perm_invariant hdet hperm⟩

/-! ## Section 6: Book V Temporal Goods Refinement (`AI-1989-c1263`) -/

/-! ### 6.1 Refinement 12 — `AI-1989-c1263` (May 20, 1989, *AAS* 81 [1989] 991)
Ordinary Diocesan Tax Exemption of External Schools of Pontifical-Right Religious (`c. 1263`) -/

structure DiocesanTaxQuery where
  entity : DiocesanTaxEntityKind
  tier : TaxLevyTier
  graveNecessity : Bool
  deriving DecidableEq, Repr, BEq

def r_c678_apostolicSubjectionTax : DefeasibleRule DiocesanTaxQuery Bool :=
  { id := "CIC-1983-c678-c1263-tax"
    canon := "c. 1263 × c. 678 §1 (apostolic-works oversight reading)"
    code := .cic1983
    tier := .universalEcclesiastical
    promulgationYear := 1983
    strictInterpretation := false
    explicitOverrides := []
    condition := fun q => q.entity == .externalSchoolOfPontificalRightReligious && q.tier == .ordinaryDiocesanTax
    conclusion := true }

def r_c586_pontificalAutonomy : DefeasibleRule DiocesanTaxQuery Bool :=
  { id := "CIC-1983-c586-c1263-exempt"
    canon := "c. 1263 × c. 586 (pontifical-right autonomy reading)"
    code := .cic1983
    tier := .universalEcclesiastical
    promulgationYear := 1983
    strictInterpretation := false
    explicitOverrides := []
    condition := fun q => q.entity == .externalSchoolOfPontificalRightReligious && q.tier == .ordinaryDiocesanTax
    conclusion := false }

def r_ai1989_c1263_ordinaryExempt : DefeasibleRule DiocesanTaxQuery Bool :=
  { id := "AI-1989-c1263-exempt"
    canon := "AI 20 May 1989, AAS 81 (1989) 991 (c. 1263)"
    code := .authenticInterp
    tier := .authenticInterpretation
    promulgationYear := 1989
    strictInterpretation := false
    explicitOverrides := ["CIC-1983-c678-c1263-tax"]
    condition := fun q => q.entity == .externalSchoolOfPontificalRightReligious && q.tier == .ordinaryDiocesanTax
    conclusion := false }

def r_c1263_extraordinaryGrave : DefeasibleRule DiocesanTaxQuery Bool :=
  { id := "CIC-1983-c1263-extraordinary"
    canon := "c. 1263 sent. 2 (extraordinary tax in grave necessity)"
    code := .cic1983
    tier := .universalEcclesiastical
    promulgationYear := 1983
    strictInterpretation := false
    explicitOverrides := []
    condition := fun q => q.tier == .extraordinaryGraveNecessityTax && q.graveNecessity
    conclusion := true }

def baselineCanon1263Rules : List (DefeasibleRule DiocesanTaxQuery Bool) :=
  [r_c678_apostolicSubjectionTax, r_c586_pontificalAutonomy, r_c1263_extraordinaryGrave]

def refinedCanon1263Rules : List (DefeasibleRule DiocesanTaxQuery Bool) :=
  [r_c678_apostolicSubjectionTax, r_c586_pontificalAutonomy,
   r_c1263_extraordinaryGrave, r_ai1989_c1263_ordinaryExempt]

/-- **May 20, 1989 AI (*AAS* 81 [1989] 991)**: External schools of pontifical-right religious
institutes trigger `.conflict` under bare c. 1263 × c. 678 vs. c. 586; adding `AI-1989-c1263`
deterministically and permutation-invariantly exempts them from ordinary tax (`.determinate false`)
while preserving extraordinary grave-necessity taxation (`.determinate true`). -/
theorem ref12_c1263_religious_schools_tax_boundary_and_perm
    (rules' : List (DefeasibleRule DiocesanTaxQuery Bool))
    (hperm : rules'.Perm refinedCanon1263Rules) :
    let qOrd : DiocesanTaxQuery :=
      { entity := .externalSchoolOfPontificalRightReligious,
        tier := .ordinaryDiocesanTax, graveNecessity := false }
    let qExt : DiocesanTaxQuery :=
      { entity := .externalSchoolOfPontificalRightReligious,
        tier := .extraordinaryGraveNecessityTax, graveNecessity := true }
    (resolveDefeasible baselineCanon1263Rules qOrd).verdict = .conflict ∧
    (resolveDefeasible refinedCanon1263Rules qOrd).verdict = .determinate false ∧
    (resolveDefeasible rules' qOrd).verdict = .determinate false ∧
    (resolveDefeasible rules' qExt).verdict = .determinate true := by
  dsimp only
  have hOrd : (resolveDefeasible refinedCanon1263Rules
      { entity := .externalSchoolOfPontificalRightReligious,
        tier := .ordinaryDiocesanTax, graveNecessity := false }).verdict = .determinate false := by decide
  have hExt : (resolveDefeasible refinedCanon1263Rules
      { entity := .externalSchoolOfPontificalRightReligious,
        tier := .extraordinaryGraveNecessityTax, graveNecessity := true }).verdict = .determinate true := by decide
  exact ⟨by decide, hOrd, refined_verdict_perm_invariant hOrd hperm,
    refined_verdict_perm_invariant hExt hperm⟩

/-! ## Section 7: Book VI Penal Refinement (`DECL-1997-c1394-1335`) -/

/-! ### 7.1 Refinement 13 — `DECL-1997-c1394-1335` (May 19, 1997, *Communicationes* 29 [1997] 17–18)
Inapplicability of c. 1335 "Just Cause" Requests to a Cleric Who Attempted Marriage -/

structure MarriedClericRequestState where
  suspensionDeclared : Bool
  faithfulHasJustCause : Bool
  isDangerOfDeathConfession : Bool
  deriving DecidableEq, Repr, BEq

def r_c1335_undeclaredJustCause : DefeasibleRule MarriedClericRequestState Bool :=
  { id := "CIC-1983-c1335-2-just-cause"
    canon := "c. 1335 §2 (undeclared censure suspended on faithful's just-cause request)"
    code := .cic1983
    tier := .universalEcclesiastical
    promulgationYear := 1983
    strictInterpretation := false
    explicitOverrides := []
    condition := fun s => !s.suspensionDeclared && s.faithfulHasJustCause
    conclusion := true }

def r_c1044_perpetualIrregularity : DefeasibleRule MarriedClericRequestState Bool :=
  { id := "CIC-1983-c1044-1-3-irregularity"
    canon := "c. 1044 §1 n. 3° (perpetual irregularity to exercise orders)"
    code := .cic1983
    tier := .universalEcclesiastical
    promulgationYear := 1983
    strictInterpretation := false
    explicitOverrides := []
    condition := fun s => !s.isDangerOfDeathConfession
    conclusion := false }

def r_decl1997_bar : DefeasibleRule MarriedClericRequestState Bool :=
  { id := "DECL-1997-c1394-1335-bar"
    canon := "PCLT Decl. 19 May 1997, Communicationes 29 (1997) 17-18"
    code := .authenticInterp
    tier := .authenticInterpretation
    promulgationYear := 1997
    strictInterpretation := false
    explicitOverrides := ["CIC-1983-c1335-2-just-cause"]
    condition := fun s => !s.isDangerOfDeathConfession
    conclusion := false }

def r_decl1997_c976DangerOfDeath : DefeasibleRule MarriedClericRequestState Bool :=
  { id := "DECL-1997-c976-danger"
    canon := "c. 976 (absolution in danger of death)"
    code := .authenticInterp
    tier := .authenticInterpretation
    promulgationYear := 1997
    strictInterpretation := false
    explicitOverrides := []
    condition := fun s => s.isDangerOfDeathConfession
    conclusion := true }

def baselineMarriedClericRules : List (DefeasibleRule MarriedClericRequestState Bool) :=
  [r_c1335_undeclaredJustCause, r_c1044_perpetualIrregularity]

def refinedMarriedClericRules : List (DefeasibleRule MarriedClericRequestState Bool) :=
  [r_c1335_undeclaredJustCause, r_c1044_perpetualIrregularity,
   r_decl1997_bar, r_decl1997_c976DangerOfDeath]

theorem ref13_decl1997_married_cleric_c1335_bar_and_perm
    (rules' : List (DefeasibleRule MarriedClericRequestState Bool))
    (hperm : rules'.Perm refinedMarriedClericRules) :
    let sOrd : MarriedClericRequestState :=
      { suspensionDeclared := false, faithfulHasJustCause := true, isDangerOfDeathConfession := false }
    let sDeath : MarriedClericRequestState :=
      { suspensionDeclared := true, faithfulHasJustCause := true, isDangerOfDeathConfession := true }
    (resolveDefeasible baselineMarriedClericRules sOrd).verdict = .conflict ∧
    (resolveDefeasible refinedMarriedClericRules sOrd).verdict = .determinate false ∧
    (resolveDefeasible rules' sOrd).verdict = .determinate false ∧
    (resolveDefeasible rules' sDeath).verdict = .determinate true := by
  dsimp only
  have hOrd : (resolveDefeasible refinedMarriedClericRules
      { suspensionDeclared := false, faithfulHasJustCause := true, isDangerOfDeathConfession := false }).verdict = .determinate false := by decide
  have hDeath : (resolveDefeasible refinedMarriedClericRules
      { suspensionDeclared := true, faithfulHasJustCause := true, isDangerOfDeathConfession := true }).verdict = .determinate true := by decide
  exact ⟨by decide, hOrd, refined_verdict_perm_invariant hOrd hperm,
    refined_verdict_perm_invariant hDeath hperm⟩

/-! ## Section 8: Book VII Procedural & *Mitis Iudex* Refinements
(`AI-1984-c1686`, `RESP-2015-15182-c1688`, `AI-1987-c1737`, `RESP-2015-15138-c1683`, `RESP-2015-15139-c1683`) -/

/-! ### 8.1 & 8.2 Refinements 14 & 15 — `AI-1984-c1686` (July 11, 1984, *AAS* 76 [1984] 746–747)
& `RESP-2015-15182-c1688` (Nov 18, 2015, PCLT Prot. N. 15182/2015)
Lack-of-Form Free State Investigation vs. Documentary Trial (`c. 1686 → 2015 c. 1688`) -/

structure LackOfFormQuery where
  boundToCanonicalForm : Bool
  attemptedCivilOrNonCatholic : Bool
  post2015MitisIudex : Bool
  deriving DecidableEq, Repr, BEq

def r_c1686_judicialDocTrial : DefeasibleRule LackOfFormQuery Bool :=
  { id := "CIC-1983-c1686-doc-trial"
    canon := "c. 1686 / 2015 c. 1688 (judicial documentary process reading)"
    code := .cic1983
    tier := .universalEcclesiastical
    promulgationYear := 1983
    strictInterpretation := false
    explicitOverrides := []
    condition := fun q => q.boundToCanonicalForm && q.attemptedCivilOrNonCatholic
    conclusion := true }

def r_cc1066_premaritalAdmin : DefeasibleRule LackOfFormQuery Bool :=
  { id := "CIC-1983-cc1066-1067-admin"
    canon := "cc. 1066-1067 (administrative premarital investigation reading)"
    code := .cic1983
    tier := .universalEcclesiastical
    promulgationYear := 1983
    strictInterpretation := false
    explicitOverrides := []
    condition := fun q => q.boundToCanonicalForm && q.attemptedCivilOrNonCatholic
    conclusion := false }

def r_ai1984_c1686_noDocTrial : DefeasibleRule LackOfFormQuery Bool :=
  { id := "AI-1984-c1686-no-doc"
    canon := "AI 11 July 1984, AAS 76 (1984) 746-747 (c. 1686)"
    code := .authenticInterp
    tier := .authenticInterpretation
    promulgationYear := 1984
    strictInterpretation := false
    explicitOverrides := ["CIC-1983-c1686-doc-trial"]
    condition := fun q => q.boundToCanonicalForm && q.attemptedCivilOrNonCatholic && !q.post2015MitisIudex
    conclusion := false }

def r_resp2015_15182_c1688_continuity : DefeasibleRule LackOfFormQuery Bool :=
  { id := "RESP-2015-15182-c1688"
    canon := "PCLT Prot. N. 15182/2015 (c. 1688 continuity of 1984 AI)"
    code := .authenticInterp
    tier := .authenticInterpretation
    promulgationYear := 2015
    strictInterpretation := false
    explicitOverrides := ["CIC-1983-c1686-doc-trial"]
    condition := fun q => q.boundToCanonicalForm && q.attemptedCivilOrNonCatholic && q.post2015MitisIudex
    conclusion := false }

def baselineLackOfFormRules : List (DefeasibleRule LackOfFormQuery Bool) :=
  [r_c1686_judicialDocTrial, r_cc1066_premaritalAdmin]

def refinedLackOfForm1984Rules : List (DefeasibleRule LackOfFormQuery Bool) :=
  [r_c1686_judicialDocTrial, r_cc1066_premaritalAdmin, r_ai1984_c1686_noDocTrial]

def refinedLackOfForm2015Rules : List (DefeasibleRule LackOfFormQuery Bool) :=
  [r_c1686_judicialDocTrial, r_cc1066_premaritalAdmin,
   r_ai1984_c1686_noDocTrial, r_resp2015_15182_c1688_continuity]

theorem ref14_ai1984_c1686_lack_of_form_and_perm
    (rules' : List (DefeasibleRule LackOfFormQuery Bool))
    (hperm : rules'.Perm refinedLackOfForm1984Rules) :
    let q : LackOfFormQuery :=
      { boundToCanonicalForm := true, attemptedCivilOrNonCatholic := true, post2015MitisIudex := false }
    (resolveDefeasible baselineLackOfFormRules q).verdict = .conflict ∧
    (resolveDefeasible refinedLackOfForm1984Rules q).verdict = .determinate false ∧
    (resolveDefeasible rules' q).verdict = .determinate false := by
  dsimp only
  have hdet : (resolveDefeasible refinedLackOfForm1984Rules
      { boundToCanonicalForm := true, attemptedCivilOrNonCatholic := true, post2015MitisIudex := false }).verdict = .determinate false := by decide
  exact ⟨by decide, hdet, refined_verdict_perm_invariant hdet hperm⟩

theorem ref15_resp2015_15182_c1688_continuity_and_perm
    (rules' : List (DefeasibleRule LackOfFormQuery Bool))
    (hperm : rules'.Perm refinedLackOfForm2015Rules) :
    let q : LackOfFormQuery :=
      { boundToCanonicalForm := true, attemptedCivilOrNonCatholic := true, post2015MitisIudex := true }
    (resolveDefeasible refinedLackOfForm1984Rules q).verdict = .conflict ∧
    (resolveDefeasible refinedLackOfForm2015Rules q).verdict = .determinate false ∧
    (resolveDefeasible rules' q).verdict = .determinate false := by
  dsimp only
  have hdet : (resolveDefeasible refinedLackOfForm2015Rules
      { boundToCanonicalForm := true, attemptedCivilOrNonCatholic := true, post2015MitisIudex := true }).verdict = .determinate false := by decide
  exact ⟨by decide, hdet, refined_verdict_perm_invariant hdet hperm⟩

/-! ### 8.3 Refinement 16 — `AI-1987-c1737` (June 20, 1987, *AAS* 80 [1988] 1818)
Active Standing of Unrecognized Groups vs. Aggrieved Individuals (`c. 1737 × c. 299 §3`) -/

def r_c1737_broadGroupStanding : DefeasibleRule RecoursePetitionerClass Bool :=
  { id := "CIC-1983-c1737-broad-group"
    canon := "c. 1737 §1 (broad-standing reading)"
    code := .cic1983
    tier := .universalEcclesiastical
    promulgationYear := 1983
    strictInterpretation := false
    explicitOverrides := []
    condition := fun p => p == .unrecognizedGroupActingAsGroup
    conclusion := true }

def r_c299_noUnrecognizedGroup : DefeasibleRule RecoursePetitionerClass Bool :=
  { id := "CIC-1983-c299-3-no-group"
    canon := "c. 299 §3 (unrecognized private association bar)"
    code := .cic1983
    tier := .universalEcclesiastical
    promulgationYear := 1983
    strictInterpretation := false
    explicitOverrides := []
    condition := fun p => p == .unrecognizedGroupActingAsGroup
    conclusion := false }

def r_ai1987_c1737_noGroup : DefeasibleRule RecoursePetitionerClass Bool :=
  { id := "AI-1987-c1737-no-group"
    canon := "AI 20 June 1987, AAS 80 (1988) 1818 (c. 1737 qua coetus)"
    code := .authenticInterp
    tier := .authenticInterpretation
    promulgationYear := 1987
    strictInterpretation := false
    explicitOverrides := ["CIC-1983-c1737-broad-group"]
    condition := fun p => p == .unrecognizedGroupActingAsGroup
    conclusion := false }

def r_ai1987_c1737_aggrievedIndiv : DefeasibleRule RecoursePetitionerClass Bool :=
  { id := "AI-1987-c1737-indiv"
    canon := "AI 20 June 1987, AAS 80 (1988) 1818 (c. 1737 qua singuli)"
    code := .authenticInterp
    tier := .authenticInterpretation
    promulgationYear := 1987
    strictInterpretation := false
    explicitOverrides := []
    condition := fun p => match p with
      | .recognizedJuridicPerson => true
      | .individualFaithfulSinglyOrJointly true => true
      | _ => false
    conclusion := true }

def baselineRecourseStandingRules : List (DefeasibleRule RecoursePetitionerClass Bool) :=
  [r_c1737_broadGroupStanding, r_c299_noUnrecognizedGroup]

def refinedRecourseStandingRules : List (DefeasibleRule RecoursePetitionerClass Bool) :=
  [r_c1737_broadGroupStanding, r_c299_noUnrecognizedGroup,
   r_ai1987_c1737_noGroup, r_ai1987_c1737_aggrievedIndiv]

theorem ref16_ai1987_c1737_standing_and_perm
    (rules' : List (DefeasibleRule RecoursePetitionerClass Bool))
    (hperm : rules'.Perm refinedRecourseStandingRules) :
    (resolveDefeasible baselineRecourseStandingRules .unrecognizedGroupActingAsGroup).verdict = .conflict ∧
    (resolveDefeasible refinedRecourseStandingRules .unrecognizedGroupActingAsGroup).verdict = .determinate false ∧
    (resolveDefeasible rules' .unrecognizedGroupActingAsGroup).verdict = .determinate false ∧
    (resolveDefeasible rules' (.individualFaithfulSinglyOrJointly true)).verdict = .determinate true := by
  have hGrp : (resolveDefeasible refinedRecourseStandingRules .unrecognizedGroupActingAsGroup).verdict = .determinate false := by decide
  have hInd : (resolveDefeasible refinedRecourseStandingRules (.individualFaithfulSinglyOrJointly true)).verdict = .determinate true := by decide
  exact ⟨by decide, hGrp, refined_verdict_perm_invariant hGrp hperm,
    refined_verdict_perm_invariant hInd hperm⟩

/-! ### 8.4 Refinement 17 — `RESP-2015-15138-c1683` (Oct 1, 2015, PCLT Prot. N. 15138/2015)
Conversion of Ordinary Trial to *Processus Brevior* & Unknown-Whereabouts Bar (`cc. 1683, 1678 §4`) -/

structure BreviorConversionState where
  startedAsOrdinaryTrial : Bool
  bothPartiesExplicitlyConsent : Bool
  respondentWhereaboutsUnknown : Bool
  deriving DecidableEq, Repr, BEq

def r_midi_c1683_noTextualConversion : DefeasibleRule BreviorConversionState Bool :=
  { id := "MIDI-2015-c1683-no-conv"
    canon := "2015 c. 1683 (no explicit mid-trial conversion text)"
    code := .cic1983
    tier := .universalEcclesiastical
    promulgationYear := 2015
    strictInterpretation := false
    explicitOverrides := []
    condition := fun s => s.startedAsOrdinaryTrial && !s.bothPartiesExplicitlyConsent
    conclusion := false }

def r_resp2015_15138_allowConv : DefeasibleRule BreviorConversionState Bool :=
  { id := "RESP-2015-15138-allow"
    canon := "PCLT Prot. N. 15138/2015 (conversion analogous to c. 1678 §4)"
    code := .authenticInterp
    tier := .authenticInterpretation
    promulgationYear := 2015
    strictInterpretation := false
    explicitOverrides := []
    condition := fun s => s.startedAsOrdinaryTrial && s.bothPartiesExplicitlyConsent && !s.respondentWhereaboutsUnknown
    conclusion := true }

def r_resp2015_15138_unknownBar : DefeasibleRule BreviorConversionState Bool :=
  { id := "RESP-2015-15138-unknown-bar"
    canon := "PCLT Prot. N. 15138/2015 (unknown whereabouts bar)"
    code := .authenticInterp
    tier := .authenticInterpretation
    promulgationYear := 2015
    strictInterpretation := false
    explicitOverrides := []
    condition := fun s => s.respondentWhereaboutsUnknown
    conclusion := false }

def baselineBreviorConversionRules : List (DefeasibleRule BreviorConversionState Bool) :=
  [r_midi_c1683_noTextualConversion]

def refinedBreviorConversionRules : List (DefeasibleRule BreviorConversionState Bool) :=
  [r_midi_c1683_noTextualConversion, r_resp2015_15138_allowConv, r_resp2015_15138_unknownBar]

/-- Without `Prot. N. 15138/2015`, mid-trial conversion with explicit joint consent produces
a statutory `.lacuna`; adding `Prot. N. 15138/2015` resolves known-whereabouts conversion to
`.determinate true` and unknown respondent whereabouts to `.determinate false`, permutation-invariantly. -/
theorem ref17_resp2015_15138_brevior_conversion_and_perm
    (rules' : List (DefeasibleRule BreviorConversionState Bool))
    (hperm : rules'.Perm refinedBreviorConversionRules) :
    let sConv : BreviorConversionState :=
      { startedAsOrdinaryTrial := true, bothPartiesExplicitlyConsent := true, respondentWhereaboutsUnknown := false }
    let sUnk : BreviorConversionState :=
      { startedAsOrdinaryTrial := true, bothPartiesExplicitlyConsent := false, respondentWhereaboutsUnknown := true }
    (resolveDefeasible baselineBreviorConversionRules sConv).verdict = .lacuna ∧
    (resolveDefeasible refinedBreviorConversionRules sConv).verdict = .determinate true ∧
    (resolveDefeasible rules' sConv).verdict = .determinate true ∧
    (resolveDefeasible rules' sUnk).verdict = .determinate false := by
  dsimp only
  have hConv : (resolveDefeasible refinedBreviorConversionRules
      { startedAsOrdinaryTrial := true, bothPartiesExplicitlyConsent := true, respondentWhereaboutsUnknown := false }).verdict = .determinate true := by decide
  have hUnk : (resolveDefeasible refinedBreviorConversionRules
      { startedAsOrdinaryTrial := true, bothPartiesExplicitlyConsent := false, respondentWhereaboutsUnknown := true }).verdict = .determinate false := by decide
  exact ⟨by decide, hConv, refined_verdict_perm_invariant hConv hperm,
    refined_verdict_perm_invariant hUnk hperm⟩

/-! ### 8.5 Refinement 18 — `RESP-2015-15139-c1683` (Oct 1, 2015, PCLT Prot. N. 15139/2015)
Respondent Silence Cannot Be Presumed as Consent in *Processus Brevior* (`c. 1683 × MIDI Art. 11 §2`) -/

def r_midi_art11_presumeSilence : DefeasibleRule BreviorRespondentDisposition Bool :=
  { id := "MIDI-2015-art11-2-silence"
    canon := "MIDI Procedural Rules art. 11 §2 (ordinary-process silence presumption)"
    code := .cic1983
    tier := .universalEcclesiastical
    promulgationYear := 2015
    strictInterpretation := false
    explicitOverrides := []
    condition := fun d => d == .silentOrNonResponsive
    conclusion := true }

def r_midi_c1683_strictConsent : DefeasibleRule BreviorRespondentDisposition Bool :=
  { id := "MIDI-2015-c1683-consent"
    canon := "c. 1683 (explicit joint consent prerequisite)"
    code := .cic1983
    tier := .universalEcclesiastical
    promulgationYear := 2015
    strictInterpretation := false
    explicitOverrides := []
    condition := fun d => d != .explicitUnequivocalConsent
    conclusion := false }

def r_resp2015_15139_barSilence : DefeasibleRule BreviorRespondentDisposition Bool :=
  { id := "RESP-2015-15139-bar"
    canon := "PCLT Prot. N. 15139/2015 (c. 1683 conditio sine qua non)"
    code := .authenticInterp
    tier := .authenticInterpretation
    promulgationYear := 2015
    strictInterpretation := false
    explicitOverrides := ["MIDI-2015-art11-2-silence"]
    condition := fun d => d != .explicitUnequivocalConsent
    conclusion := false }

def r_resp2015_15139_allowExplicit : DefeasibleRule BreviorRespondentDisposition Bool :=
  { id := "RESP-2015-15139-allow"
    canon := "PCLT Prot. N. 15139/2015 (explicit unequivocal consent)"
    code := .authenticInterp
    tier := .authenticInterpretation
    promulgationYear := 2015
    strictInterpretation := false
    explicitOverrides := []
    condition := fun d => d == .explicitUnequivocalConsent
    conclusion := true }

def baselineBreviorSilenceRules : List (DefeasibleRule BreviorRespondentDisposition Bool) :=
  [r_midi_art11_presumeSilence, r_midi_c1683_strictConsent]

def refinedBreviorSilenceRules : List (DefeasibleRule BreviorRespondentDisposition Bool) :=
  [r_midi_art11_presumeSilence, r_midi_c1683_strictConsent,
   r_resp2015_15139_barSilence, r_resp2015_15139_allowExplicit]

theorem ref18_resp2015_15139_brevior_silence_bar_and_perm
    (rules' : List (DefeasibleRule BreviorRespondentDisposition Bool))
    (hperm : rules'.Perm refinedBreviorSilenceRules) :
    (resolveDefeasible baselineBreviorSilenceRules .silentOrNonResponsive).verdict = .conflict ∧
    (∀ d : BreviorRespondentDisposition,
      (resolveDefeasible rules' d).verdict = .determinate (respondentConsentValidForBrevior2015 d)) := by
  refine ⟨by decide, ?_⟩
  intro d
  have hdet : (resolveDefeasible refinedBreviorSilenceRules d).verdict =
      .determinate (respondentConsentValidForBrevior2015 d) := by
    cases d <;> decide
  exact refined_verdict_perm_invariant hdet hperm

/-! ## Section 9: Additional Landmark Defeasible Rule Bases
(`AI-1990-c119-1` Third-Scrutiny Blank Ballots & `NOTE-2025-18626-c535` Baptismal Register Non-Erasure) -/

/-! ### 9.1 Landmark Rule Base 19 — `AI-1990-c119-1` (June 28, 1990, *AAS* 82 [1990] 845)
Third-Scrutiny Relative Majority with Blank Ballots (`c. 119 n. 1°`) -/

structure ThirdScrutinyBallotState where
  present : Nat
  votesA : Nat
  votesB : Nat
  deriving DecidableEq, Repr, BEq

def r_c119_absOfPresentOnThird : DefeasibleRule ThirdScrutinyBallotState Bool :=
  { id := "CIC-1983-c119-1-abs-third"
    canon := "c. 119 n. 1° (strict absolute-majority-of-present reading)"
    code := .cic1983
    tier := .universalEcclesiastical
    promulgationYear := 1983
    strictInterpretation := false
    explicitOverrides := []
    condition := fun s => decide (s.votesA > s.votesB ∧ 2 * s.votesA ≤ s.present)
    conclusion := false }

def r_c119_relRunoffReading : DefeasibleRule ThirdScrutinyBallotState Bool :=
  { id := "CIC-1983-c119-1-rel-third"
    canon := "c. 119 n. 1° (relative-majority runoff reading)"
    code := .cic1983
    tier := .universalEcclesiastical
    promulgationYear := 1983
    strictInterpretation := false
    explicitOverrides := []
    condition := fun s => decide (s.votesA > s.votesB)
    conclusion := true }

def r_ai1990_c119_1_relSuffices : DefeasibleRule ThirdScrutinyBallotState Bool :=
  { id := "AI-1990-c119-1"
    canon := "AI 28 June 1990, AAS 82 (1990) 845 (c. 119 n. 1°)"
    code := .authenticInterp
    tier := .authenticInterpretation
    promulgationYear := 1990
    strictInterpretation := false
    explicitOverrides := ["CIC-1983-c119-1-abs-third"]
    condition := fun s => decide (s.votesA > s.votesB)
    conclusion := true }

def baselineThirdScrutinyRules : List (DefeasibleRule ThirdScrutinyBallotState Bool) :=
  [r_c119_absOfPresentOnThird, r_c119_relRunoffReading]

def refinedThirdScrutinyRules : List (DefeasibleRule ThirdScrutinyBallotState Bool) :=
  [r_c119_absOfPresentOnThird, r_c119_relRunoffReading, r_ai1990_c119_1_relSuffices]

/-- **June 28, 1990 AI (*AAS* 82 [1990] 845)**: With 10 electors present, 4 votes for A,
3 for B, and 3 blank ballots (`2 * 4 ≤ 10`), bare c. 119 n. 1° yields `.conflict`, whereas
adding `AI-1990-c119-1` elects A deterministically (`.determinate true`), invariant under
arbitrary rule permutation. -/
theorem c119_1990_blank_ballots_and_relative_majority_perm
    (rules' : List (DefeasibleRule ThirdScrutinyBallotState Bool))
    (hperm : rules'.Perm refinedThirdScrutinyRules) :
    let s : ThirdScrutinyBallotState := { present := 10, votesA := 4, votesB := 3 }
    (resolveDefeasible baselineThirdScrutinyRules s).verdict = .conflict ∧
    (resolveDefeasible refinedThirdScrutinyRules s).verdict = .determinate true ∧
    (resolveDefeasible rules' s).verdict = .determinate true := by
  dsimp only
  have hdet : (resolveDefeasible refinedThirdScrutinyRules
      { present := 10, votesA := 4, votesB := 3 }).verdict = .determinate true := by decide
  exact ⟨by decide, hdet, refined_verdict_perm_invariant hdet hperm⟩

/-! ### 9.2 Landmark Rule Base 20 — `NOTE-2025-18626-c535` (April 7, 2025, *AAS* 117 [2025] 409–411)
Parochial Baptismal Register Non-Erasure vs. Marginal Annotation (`c. 535`, `Prot. N. 18626/2025`) -/

def r_c535_mandatoryRecordOnly : DefeasibleRule BaptismalRegisterOperation Bool :=
  { id := "CIC-1983-c535-record"
    canon := "c. 535 §§1-2 (silent on post-departure erasure requests)"
    code := .cic1983
    tier := .universalEcclesiastical
    promulgationYear := 1983
    strictInterpretation := false
    explicitOverrides := []
    condition := fun op => op == .addMandatorySacramentalOrStatusAnnotation
    conclusion := true }

def r_note2025_c535_barErasure : DefeasibleRule BaptismalRegisterOperation Bool :=
  { id := "NOTE-2025-18626-c535-no-erasure"
    canon := "DLT Note 7 April 2025, AAS 117 (2025) 409-411, Prot. N. 18626/2025"
    code := .authenticInterp
    tier := .authenticInterpretation
    promulgationYear := 2025
    strictInterpretation := false
    explicitOverrides := []
    condition := fun op => op == .eraseOrDeleteBaptismEntry
    conclusion := false }

def r_note2025_c535_allowAnnotation : DefeasibleRule BaptismalRegisterOperation Bool :=
  { id := "NOTE-2025-18626-c535-annotate"
    canon := "DLT Note 7 April 2025, AAS 117 (2025) 409-411, Prot. N. 18626/2025"
    code := .authenticInterp
    tier := .authenticInterpretation
    promulgationYear := 2025
    strictInterpretation := false
    explicitOverrides := []
    condition := fun op => op != .eraseOrDeleteBaptismEntry
    conclusion := true }

def baselineBaptismalRegisterRules : List (DefeasibleRule BaptismalRegisterOperation Bool) :=
  [r_c535_mandatoryRecordOnly]

def refinedBaptismalRegisterRules : List (DefeasibleRule BaptismalRegisterOperation Bool) :=
  [r_c535_mandatoryRecordOnly, r_note2025_c535_barErasure, r_note2025_c535_allowAnnotation]

/-- **April 7, 2025 DLT Explanatory Note (*AAS* 117 [2025] 409–411, `Prot. N. 18626/2025`)**:
Bare c. 535 exhibits a statutory `.lacuna` on erasure and marginal defection-note requests;
adding the 2025 Explanatory Note resolves EVERY `BaptismalRegisterOperation` deterministically
and permutation-invariantly—barring erasure (`.determinate false`) while permitting marginal
annotation and transcription-error correction (`.determinate true`). -/
theorem c535_2025_baptismal_register_no_erasure_only_annotation
    (rules' : List (DefeasibleRule BaptismalRegisterOperation Bool))
    (hperm : rules'.Perm refinedBaptismalRegisterRules) :
    (resolveDefeasible baselineBaptismalRegisterRules .eraseOrDeleteBaptismEntry).verdict = .lacuna ∧
    (resolveDefeasible rules' .eraseOrDeleteBaptismEntry).verdict = .determinate false ∧
    (resolveDefeasible rules' .addMarginalManifestedDefectionNote).verdict = .determinate true ∧
    (∀ op : BaptismalRegisterOperation,
      (resolveDefeasible rules' op).verdict = .determinate (isPermittedBaptismalRegisterOp2025 op)) := by
  have hAll : ∀ op : BaptismalRegisterOperation,
      (resolveDefeasible refinedBaptismalRegisterRules op).verdict =
      .determinate (isPermittedBaptismalRegisterOp2025 op) := by
    intro op
    cases op <;> decide
  refine ⟨by decide,
    refined_verdict_perm_invariant (hAll .eraseOrDeleteBaptismEntry) hperm,
    refined_verdict_perm_invariant (hAll .addMarginalManifestedDefectionNote) hperm,
    fun op => refined_verdict_perm_invariant (hAll op) hperm⟩

/-! ## Section 10: Master 18/18 Operationalization Registry & Soundness Theorems -/

/-- Structured certification record linking each of the **18** official refining entries
in `AuthenticInterpretationsComplete.surfacedLibraryRefinements` to its operationalized
`DefeasibleLogic.resolveDefeasible` rule base and permutation-invariance theorem. -/
structure OperationalizedRefinementRecord where
  entryId : String
  targetModule : String
  ruleBaseName : String
  theoremName : String
  deriving DecidableEq, Repr, BEq

/-- Complete **18/18** operationalization manifest matching every single entry in
`CanonLaw.AuthenticInterpretationsComplete.surfacedLibraryRefinements`. -/
def operationalizedRefinements : List OperationalizedRefinementRecord :=
  [ { entryId := "AI-1984-c502-1a"
      targetModule := "CuriaAndConsecratedLife.lean"
      ruleBaseName := "refinedConsultorTenureRules"
      theoremName := "ref02_ai1984_c502_1a_consultor_tenure_and_perm" }
  , { entryId := "AI-1984-c502-1b"
      targetModule := "CuriaAndConsecratedLife.lean"
      ruleBaseName := "refinedConsultorReplacementRules"
      theoremName := "ref03_ai1984_c502_1b_replacement_threshold_and_perm" }
  , { entryId := "AI-1984-c1686"
      targetModule := "Processes.lean"
      ruleBaseName := "refinedLackOfForm1984Rules"
      theoremName := "ref14_ai1984_c1686_lack_of_form_and_perm" }
  , { entryId := "AI-1985-c455-1"
      targetModule := "CuriaAndConsecratedLife.lean"
      ruleBaseName := "refinedConferenceExecutoryRules"
      theoremName := "ref04_ai1985_c455_1_executory_decree_and_perm" }
  , { entryId := "AI-1986-c700-1"
      targetModule := "CuriaAndConsecratedLife.lean"
      ruleBaseName := "refinedDismissalNotifyRules"
      theoremName := "ref05_ai1986_c700_1_post_confirmation_notify_and_perm" }
  , { entryId := "AI-1986-c700-2"
      targetModule := "CuriaAndConsecratedLife.lean"
      ruleBaseName := "refinedDismissalForumRules"
      theoremName := "ref06_ai1986_c700_2_recourse_forum_and_perm" }
  , { entryId := "AI-1987-c951-1"
      targetModule := "MarriageRemedies.lean"
      ruleBaseName := "refinedBinatedStipendRules"
      theoremName := "ref08_ai1987_c951_1_binated_stipend_ordinary_and_perm" }
  , { entryId := "AI-1987-c830-3"
      targetModule := "TeachingOffice.lean"
      ruleBaseName := "refinedImprimaturPrintRules"
      theoremName := "ref07_ai1987_c830_3_printed_imprimatur_and_perm" }
  , { entryId := "AI-1987-c1737"
      targetModule := "Processes.lean"
      ruleBaseName := "refinedRecourseStandingRules"
      theoremName := "ref16_ai1987_c1737_standing_and_perm" }
  , { entryId := "AI-1988-c910-2"
      targetModule := "Sacraments.lean"
      ruleBaseName := "refinedExtraordinaryMinisterRules"
      theoremName := "ref09_ai1988_c910_2_extraordinary_minister_bar_and_perm" }
  , { entryId := "AI-1989-c1263"
      targetModule := "TemporalGoods.lean"
      ruleBaseName := "refinedCanon1263Rules"
      theoremName := "ref12_c1263_religious_schools_tax_boundary_and_perm" }
  , { entryId := "AI-1998-c964-2"
      targetModule := "Sacraments.lean"
      ruleBaseName := "refinedConfessionalGrilleRules"
      theoremName := "ref10_ai1998_c964_2_fixed_grille_and_perm" }
  , { entryId := "AI-2016-c1041-4-5"
      targetModule := "Sacraments.lean"
      ruleBaseName := "refinedCanon1041Rules"
      theoremName := "ref11_ai2016_c1041_non_catholics_and_perm" }
  , { entryId := "DECL-1997-c1394-1335"
      targetModule := "Penal.lean"
      ruleBaseName := "refinedMarriedClericRules"
      theoremName := "ref13_decl1997_married_cleric_c1335_bar_and_perm" }
  , { entryId := "RESP-2015-15138-c1683"
      targetModule := "Processes.lean"
      ruleBaseName := "refinedBreviorConversionRules"
      theoremName := "ref17_resp2015_15138_brevior_conversion_and_perm" }
  , { entryId := "RESP-2015-15139-c1683"
      targetModule := "Processes.lean"
      ruleBaseName := "refinedBreviorSilenceRules"
      theoremName := "ref18_resp2015_15139_brevior_silence_bar_and_perm" }
  , { entryId := "RESP-2015-15182-c1688"
      targetModule := "Processes.lean"
      ruleBaseName := "refinedLackOfForm2015Rules"
      theoremName := "ref15_resp2015_15182_c1688_continuity_and_perm" }
  , { entryId := "RESP-2023-18135-c119-502"
      targetModule := "GovernanceAndElections.lean"
      ruleBaseName := "refinedDiocesanAdminRules"
      theoremName := "ref01_dlt2023_diocesan_admin_two_thirds_and_perm" }
  ]

/-- Two additional landmark defeasible rule bases operationalized in Section 9
(`AI-1990-c119-1` and `NOTE-2025-18626-c535`), verified to appear in the complete
43-instrument corpus. -/
def bonusLandmarkRuleBases : List OperationalizedRefinementRecord :=
  [ { entryId := "AI-1990-c119-1"
      targetModule := "GovernanceAndElections.lean"
      ruleBaseName := "refinedThirdScrutinyRules"
      theoremName := "c119_1990_blank_ballots_and_relative_majority_perm" }
  , { entryId := "NOTE-2025-18626-c535"
      targetModule := "PeopleOfGod.lean"
      ruleBaseName := "refinedBaptismalRegisterRules"
      theoremName := "c535_2025_baptismal_register_no_erasure_only_annotation" }
  ]

/-- **Master 18/18 Operationalization Bijection Theorem**: Proves constructively that:
1. Exactly 18 refinement records are operationalized;
2. Every single one of the 18 entries in `AuthenticInterpretationsComplete.surfacedLibraryRefinements`
   is covered by an operationalized `resolveDefeasible` rule base;
3. Every record in `operationalizedRefinements` matches an exact entry in `surfacedLibraryRefinements`;
4. All 18 operationalized IDs are pairwise distinct. -/
theorem all_eighteen_refinements_operationalized :
    operationalizedRefinements.length = 18 ∧
    surfacedLibraryRefinements.all (fun e =>
      operationalizedRefinements.any (fun r => r.entryId == e.id)) = true ∧
    operationalizedRefinements.all (fun r =>
      surfacedLibraryRefinements.any (fun e => e.id == r.entryId)) = true ∧
    hasNoDuplicateIds (operationalizedRefinements.map (fun r => r.entryId)) = true := by
  decide

/-- Confirms all 20 total operationalized rule bases (18 library refinements + 2 landmark
rule bases) link to pairwise distinct, verified entries in `completeOfficialInterpretations`. -/
theorem all_twenty_defeasible_rulebases_verified_in_corpus :
    (operationalizedRefinements ++ bonusLandmarkRuleBases).length = 20 ∧
    (operationalizedRefinements ++ bonusLandmarkRuleBases).all (fun r =>
      completeOfficialInterpretations.any (fun e => e.id == r.entryId)) = true ∧
    hasNoDuplicateIds ((operationalizedRefinements ++ bonusLandmarkRuleBases).map (fun r => r.entryId)) = true := by
  decide

end CanonLaw.RefinedDefeasibleCorpus
