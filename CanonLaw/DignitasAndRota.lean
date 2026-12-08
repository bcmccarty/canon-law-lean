import CanonLaw.Basic
import CanonLaw.OpenTexture

/-!
# *Dignitas Connubii* (2005, Reconciled with 2015 *Mitis Iudex*) & Landmark Roman Rota Jurisprudence (`CanonLaw.DignitasAndRota`)

Machine-checked Lean 4 formalization bridging statutory matrimonial law to real
ecclesiastical tribunal practice under:
1. The Pontifical Council for Legislative Texts Instruction ***Dignitas Connubii***
   (January 25, 2005), explicitly reconciled article-by-article with Pope Francis's
   *Motu Proprio* ***Mitis Iudex Dominus Iesus*** (August 15, 2015; effective
   December 8, 2015);
2. Landmark **Papal Allocutions to the Tribunal of the Roman Rota** and settled
   Rotal jurisprudence:
   - **Pope Pius XII**, Allocution to the Roman Rota, October 1, 1942
     (*AAS* 34 [1942], pp. 338–343) on **moral certitude** (*certitudo moralis*),
     codified in *Dignitas Connubii* Art. 247 §§1–5 and CIC c. 1608;
   - **Pope St. John Paul II**, Allocutions to the Roman Rota, February 5, 1987
     (*AAS* 79 [1987], pp. 1453–1459) and January 25, 1988
     (*AAS* 80 [1988], pp. 1178–1185) on **Canon 1095 psychic incapacity vs.
     mere difficulty** (*incapacitas* vs. *difficultas*) and the active role of
     the Defender of the Bond (*DC* Arts. 56, 203–213);
   - Settled Rotal jurisprudence on **simulation** (c. 1101 §2: *actus positivus
     voluntatis*, proportionate *causa simulandi*, extrajudicial confession,
     corroborating circumstances) and **qualitative error** (c. 1097 §2:
     *error qualitatis directe et principaliter intentae*);
3. A **formal evidentiary bridge into `CanonLaw.OpenTexture`** proving that
   every Rotal evidentiary resolution of open-textured matrimonial grounds is a
   sound Strong Kleene ($K_3$) information refinement (`OpenMarriageCase.refines`),
   strictly preserves every black-letter determination via
   `OpenTexture.evalMarriageTri_monotone`, and resolves single-pivot open cases
   to zero-pivot nullity verdicts once moral certitude is attained.
-/

namespace CanonLaw.DignitasAndRota

open CanonLaw
open CanonLaw.OpenTexture

/-! ## Section 1: *Dignitas Connubii* (2005) Reconciled with 2015 *Mitis Iudex Dominus Iesus* -/

/-- Post-2015 legal status of an article of the Instruction *Dignitas Connubii*
(Jan 25, 2005) following Pope Francis's *Motu Proprio* *Mitis Iudex Dominus
Iesus* (Aug 15, 2015, effective Dec 8, 2015). -/
inductive DCArticleStatus where
  /-- Remains in full force without textual conflict with 2015 *Mitis Iudex*. -/
  | inForce
  /-- Substantive norm remains operative, with procedural scope or statutory
  canon pointer modified/harmonized by 2015 *Mitis Iudex*. -/
  | modifiedByMitisIudex
  /-- Abrogated by 2015 *Mitis Iudex* (e.g., mandatory *ex officio* appeal and
  double-conforming sentence requirement replaced by single executable sentence
  under 2015 c. 1679). -/
  | abrogatedByMitisIudex
  deriving DecidableEq, Repr, BEq

/-- Structured reconciliation entry mapping a *Dignitas Connubii* article range
to its pre-2015 and post-2015 CIC anchor canons and operative status. -/
structure DCArticleRecord where
  id : String
  articleRange : String
  topic : String
  pre2015CICRef : String
  post2015CICRef : String
  status : DCArticleStatus
  reconciliationNote : String
  deriving DecidableEq, Repr, BEq

/-- Verified reconciliation table of key *Dignitas Connubii* (2005) procedural
articles against 2015 *Mitis Iudex Dominus Iesus*. -/
def dcReconciliationCatalog : List DCArticleRecord :=
  [ { id := "dc_art10_competence"
    , articleRange := "DC Art. 10 §1 nn. 1°–4°"
    , topic := "First-instance tribunal competence titles"
    , pre2015CICRef := "CIC (1983) c. 1673 nn. 1°–4°"
    , post2015CICRef := "CIC (2015 Mitis Iudex) c. 1672 nn. 1°–3°"
    , status := .modifiedByMitisIudex
    , reconciliationNote :=
        "2015 c. 1672 removed the pre-2015 same-conference and respondent Judicial Vicar " ++
        "consent barriers, giving equal independent competence to place of celebration, " ++
        "domicile/quasi-domicile of either or both parties, and place of most proofs."
    }
  , { id := "dc_art56_defender"
    , articleRange := "DC Art. 56 §§1–6"
    , topic := "Defender of the Bond mandatory participation and active duty"
    , pre2015CICRef := "CIC cc. 1432–1433"
    , post2015CICRef := "CIC cc. 1432–1433"
    , status := .inForce
    , reconciliationNote :=
        "Remains fully in force: mandatory presence (§1), active arguments for the bond (§3), " ++
        "scrutiny of c. 1095 experts for Christian anthropology (§4), and absolute bar against " ++
        "acting in favor of nullity (§5)."
    }
  , { id := "dc_arts203_205_experts"
    , articleRange := "DC Arts. 203–205"
    , topic := "Mandatory court-appointed experts in impotence and c. 1095 cases"
    , pre2015CICRef := "CIC (1983) c. 1680"
    , post2015CICRef := "CIC (2015 Mitis Iudex) c. 1678 §3"
    , status := .modifiedByMitisIudex
    , reconciliationNote :=
        "Statutory pointer shifted from pre-2015 c. 1680 to 2015 c. 1678 §3; mandatory use of " ++
        "experts (unless evidently useless) and Christian anthropology requirement (Art. 205 §2) " ++
        "remain substantively operative."
    }
  , { id := "dc_arts209_213_expert_inquiry"
    , articleRange := "DC Arts. 209–213"
    , topic := "Structured c. 1095 expert questions and private party experts"
    , pre2015CICRef := "CIC cc. 1095, 1574–1581"
    , post2015CICRef := "CIC cc. 1095, 1574–1581, 1678 §3"
    , status := .inForce
    , reconciliationNote :=
        "Remains in force: mandates structured clinical questions on antecedent anomaly, " ++
        "severity, origin, and impact on c. 1095 nn. 1°–3° (Art. 209) while reserving legal " ++
        "judgment strictly to the judge; admits approved private experts (Art. 213)."
    }
  , { id := "dc_art247_moral_certitude"
    , articleRange := "DC Art. 247 §§1–5"
    , topic := "Moral certitude standard vs. preponderance of proofs"
    , pre2015CICRef := "CIC c. 1608 §§1–4"
    , post2015CICRef := "CIC c. 1608 §§1–4"
    , status := .inForce
    , reconciliationNote :=
        "Remains fully in force, codifying Pius XII's Oct 1, 1942 Rota Allocution (AAS 34, " ++
        "338–343): preponderance of evidence is insufficient (§2); prudent positive doubt must " ++
        "be excluded from acts and proofs (§§2–3), else non constat de nullitate (§5)."
    }
  , { id := "dc_arts264_268_auto_appeal"
    , articleRange := "DC Arts. 264–268"
    , topic := "Mandatory ex officio transmission and double-conforming sentence"
    , pre2015CICRef := "CIC (1983) c. 1682 §§1–2, c. 1684 §1"
    , post2015CICRef := "CIC (2015 Mitis Iudex) c. 1679 (cf. c. 1680 for voluntary appeals)"
    , status := .abrogatedByMitisIudex
    , reconciliationNote :=
        "Mandatory ex officio appellate transmission within 20 days (Art. 264) and mandatory " ++
        "double-conforming ratification (Art. 265) were abrogated by 2015 c. 1679, under which " ++
        "an unappealed first-instance affirmative sentence becomes directly executable; " ++
        "voluntary appellate review is now governed by 2015 c. 1680."
    }
  ]

def lookupDCRecord (targetId : String) : Option DCArticleRecord :=
  dcReconciliationCatalog.find? (fun r => decide (r.id = targetId))

theorem dc_catalog_count : dcReconciliationCatalog.length = 6 := rfl

theorem dc_art56_and_art247_remain_in_force :
    (lookupDCRecord "dc_art56_defender").map (·.status) = some .inForce ∧
    (lookupDCRecord "dc_art247_moral_certitude").map (·.status) = some .inForce ∧
    (lookupDCRecord "dc_arts209_213_expert_inquiry").map (·.status) = some .inForce := by
  decide

theorem dc_arts264_268_abrogated_by_mitis_iudex :
    (lookupDCRecord "dc_arts264_268_auto_appeal").map (·.status) =
      some .abrogatedByMitisIudex := by
  decide

theorem dc_art10_and_arts203_205_modified_by_mitis_iudex :
    (lookupDCRecord "dc_art10_competence").map (·.status) = some .modifiedByMitisIudex ∧
    (lookupDCRecord "dc_arts203_205_experts").map (·.status) = some .modifiedByMitisIudex := by
  decide

/-! ### 1.1 Tribunal Competence: `DC Art. 10 §1` (2005) vs. `c. 1672` (2015 *Mitis Iudex*) -/

/-- First-instance forum title in marriage nullity causes (`DC Art. 10 §1 nn. 1°–4°`
and 2015 *Mitis Iudex* `c. 1672 nn. 1°–3°`). -/
inductive MatrimonialForumTitle where
  | placeOfCelebration
  | respondentDomicileOrQuasiDomicile
  | petitionerDomicileOrQuasiDomicile
  | placeOfMostProofs
  deriving DecidableEq, Repr, BEq

/-- Context for evaluating first-instance tribunal competence pre- vs. post-2015. -/
structure TribunalCompetenceRequest where
  title : MatrimonialForumTitle
  /-- Pre-2015 `DC Art. 10 §1 n. 3°`: both parties live in territory of the
  same Episcopal Conference. -/
  sameEpiscopalConference : Bool
  /-- Pre-2015 `DC Art. 10 §1 nn. 3°–4°`: Judicial Vicar of respondent's
  domicile granted consent after consulting respondent. -/
  respondentJudicialVicarConsents : Bool
  deriving DecidableEq, Repr, BEq

/-- Pre-2015 competence under *Dignitas Connubii* Art. 10 §1 nn. 1°–4° (and
original 1983 CIC c. 1673). -/
def isCompetentUnderDCArt10Pre2015 (r : TribunalCompetenceRequest) : Bool :=
  match r.title with
  | .placeOfCelebration => true
  | .respondentDomicileOrQuasiDomicile => true
  | .petitionerDomicileOrQuasiDomicile =>
    r.sameEpiscopalConference && r.respondentJudicialVicarConsents
  | .placeOfMostProofs =>
    r.respondentJudicialVicarConsents

/-- Post-2015 competence under *Mitis Iudex Dominus Iesus* `c. 1672 nn. 1°–3°`:
place of celebration, domicile/quasi-domicile of EITHER or both parties, and
place where in fact most proofs must be collected are all equally competent
without conference or respondent Judicial Vicar consent gates. -/
def isCompetentUnderMitisIudexC1672 (_r : TribunalCompetenceRequest) : Bool :=
  true

/-- **Competence Monotonicity (`DC Art. 10` → 2015 `c. 1672`)**: Every tribunal
competent under pre-2015 `DC Art. 10` remains competent under 2015 `c. 1672`,
and 2015 `c. 1672` strictly expands competence to cross-conference petitioner
domiciles and proof forums without respondent Judicial Vicar consent! -/
theorem mitis_iudex_strictly_expands_dc_art10_competence :
    (∀ r : TribunalCompetenceRequest,
      isCompetentUnderDCArt10Pre2015 r = true →
      isCompetentUnderMitisIudexC1672 r = true) ∧
    (∃ r : TribunalCompetenceRequest,
      isCompetentUnderDCArt10Pre2015 r = false ∧
      isCompetentUnderMitisIudexC1672 r = true) := by
  refine ⟨fun _ _ => rfl, ?_⟩
  exact ⟨⟨.petitionerDomicileOrQuasiDomicile, false, false⟩, rfl, rfl⟩

/-! ### 1.2 Defender of the Bond Active Obligation (`DC Art. 56 §§1–6`, `cc. 1432–1433`) -/

/-- Posture taken by the Defender of the Bond in a marriage nullity trial
(`DC Art. 56 §§3, 5`). -/
inductive DefenderStance where
  /-- Proposes proofs, responses, and exceptions favoring the marital bond
  (`DC Art. 56 §3`). -/
  | proposesArgumentsForBond
  /-- Having nothing reasonably to propose against nullity, defers to the
  justice of the tribunal (`DC Art. 56 §5`). -/
  | defersToJusticeOfTribunal
  /-- Acts affirmatively in favor of nullity (strictly prohibited by `DC Art. 56 §5`). -/
  | actsInFavorOfNullity
  deriving DecidableEq, Repr, BEq

/-- Procedural compliance record for the Defender of the Bond under `DC Art. 56 §§1–5`. -/
structure DefenderBondConduct where
  /-- `DC Art. 56 §§1–2`, `c. 1433`: Participated from beginning and throughout trial. -/
  participatedInTrial : Bool
  /-- Whether the cause involves a Canon 1095 psychic incapacity ground. -/
  isC1095Cause : Bool
  /-- `DC Art. 56 §4`: Verified questions put to experts, Christian anthropology,
  and scientific method in c. 1095 causes. -/
  scrutinizedC1095Experts : Bool
  stance : DefenderStance
  deriving DecidableEq, Repr, BEq

/-- Evaluates whether Defender of the Bond conduct satisfies `DC Art. 56 §§1–5`. -/
def satisfiesDCArt56 (d : DefenderBondConduct) : Bool :=
  d.participatedInTrial &&
  (!d.isC1095Cause || d.scrutinizedC1095Experts) &&
  decide (d.stance ≠ .actsInFavorOfNullity)

/-- **`DC Art. 56 §5`**: The Defender of the Bond can NEVER act in favor of the
nullity of marriage. -/
theorem defender_can_never_act_for_nullity (d : DefenderBondConduct)
    (h : d.stance = .actsInFavorOfNullity) :
    satisfiesDCArt56 d = false := by
  simp [satisfiesDCArt56, h]

/-- **`DC Art. 56 §5`**: When no reasonable objection against nullity exists,
deferring to the justice of the tribunal IS lawful (provided participation and
any c. 1095 expert scrutiny occurred). -/
theorem defender_may_defer_to_justice_of_tribunal (d : DefenderBondConduct)
    (hpart : d.participatedInTrial = true)
    (hexp : d.isC1095Cause = false ∨ d.scrutinizedC1095Experts = true)
    (hst : d.stance = .defersToJusticeOfTribunal) :
    satisfiesDCArt56 d = true := by
  rcases hexp with h | h <;> simp [satisfiesDCArt56, hpart, h, hst]

/-- **`DC Art. 56 §4`**: In c. 1095 psychic incapacity cases, failure of the
Defender to scrutinize the expert inquiry violates `DC Art. 56 §4`. -/
theorem defender_must_scrutinize_c1095_experts (d : DefenderBondConduct)
    (hc : d.isC1095Cause = true)
    (hno : d.scrutinizedC1095Experts = false) :
    satisfiesDCArt56 d = false := by
  simp [satisfiesDCArt56, hc, hno]

/-! ### 1.3 Mandatory Court-Appointed Experts (`DC Arts. 203–213` & 2015 `c. 1678 §3`) -/

/-- Ground category determining mandatory expert assistance (`DC Art. 203 §1`
and 2015 `c. 1678 §3`). -/
inductive NullityGroundCategory where
  | impotence_c1084
  | psychicIncapacity_c1095
  | simulation_c1101
  | graveFear_c1103
  | errorQualitatis_c1097
  | dirimentImpedimentOther
  deriving DecidableEq, Repr, BEq

/-- Procedural record for expert appointment and inquiry under `DC Arts. 203–213`
and 2015 `c. 1678 §3`. -/
structure ExpertInquiryRecord where
  ground : NullityGroundCategory
  /-- `DC Art. 203 §1` / `c. 1678 §3`: Whether an expert is manifestly/evidently
  useless given the circumstances. -/
  evidentlyUselessFromCircumstances : Bool
  /-- Court-appointed expert actually employed. -/
  courtExpertEmployed : Bool
  /-- `DC Art. 205 §2`: Expert adheres to principles of Christian anthropology
  (required in c. 1095 causes). -/
  adheresToChristianAnthropology : Bool
  /-- `DC Art. 209`: Expert answered structured clinical questions (antecedent
  anomaly, severity, origin, cognitive/volitional impact) without usurping the
  judge's legal role. -/
  answeredArt209Questions : Bool
  /-- `DC Art. 213`: Whether a party-designated private expert was also admitted. -/
  privateExpertAdmittedByJudge : Bool
  deriving DecidableEq, Repr, BEq

/-- Returns `true` iff `DC Art. 203 §1` / 2015 `c. 1678 §3` mandates the judge
to employ one or more experts (unless evidently useless). -/
def requiresMandatoryExpert : NullityGroundCategory → Bool
  | .impotence_c1084 => true
  | .psychicIncapacity_c1095 => true
  | _ => false

/-- Evaluates compliance with `DC Arts. 203–209` and 2015 `c. 1678 §3`. -/
def satisfiesDCExpertNorms (e : ExpertInquiryRecord) : Bool :=
  if !requiresMandatoryExpert e.ground || e.evidentlyUselessFromCircumstances then
    true
  else
    e.courtExpertEmployed &&
    match e.ground with
    | .psychicIncapacity_c1095 =>
      e.adheresToChristianAnthropology && e.answeredArt209Questions
    | _ => true

/-- **`DC Art. 203 §1` & 2015 `c. 1678 §3`**: In impotence or c. 1095 psychic
incapacity causes (unless evidently useless), omitting a court-appointed expert
violates mandatory tribunal procedure. -/
theorem c1095_and_impotence_require_court_expert (e : ExpertInquiryRecord)
    (hg : e.ground = .impotence_c1084 ∨ e.ground = .psychicIncapacity_c1095)
    (huse : e.evidentlyUselessFromCircumstances = false)
    (hno : e.courtExpertEmployed = false) :
    satisfiesDCExpertNorms e = false := by
  rcases hg with h | h <;>
    simp [satisfiesDCExpertNorms, requiresMandatoryExpert, h, huse, hno]

/-- **`DC Arts. 205 §2 & 209`**: In c. 1095 cases (where an expert is not
evidently useless), compliance requires both Christian anthropology and
structured Art. 209 clinical questions. -/
theorem c1095_expert_requires_christian_anthropology_and_art209 (e : ExpertInquiryRecord)
    (hg : e.ground = .psychicIncapacity_c1095)
    (huse : e.evidentlyUselessFromCircumstances = false)
    (hsat : satisfiesDCExpertNorms e = true) :
    e.courtExpertEmployed = true ∧
    e.adheresToChristianAnthropology = true ∧
    e.answeredArt209Questions = true := by
  simp [satisfiesDCExpertNorms, requiresMandatoryExpert, hg, huse] at hsat
  exact ⟨hsat.1, hsat.2.1, hsat.2.2⟩

/-! ### 1.4 Abrogation of Automatic Double-Conforming Appeal (`DC Arts. 264–268` → 2015 `c. 1679`) -/

/-- Execution state of a first-instance affirmative marriage nullity sentence. -/
structure FirstInstanceAffirmativeExecution where
  appealPeriodLapsedWithoutAppeal : Bool
  secondInstanceConfirmedNullity : Bool
  deriving DecidableEq, Repr, BEq

/-- Pre-2015 executability under `DC Arts. 264–265` (old `c. 1682` / `c. 1684 §1`):
mandatory *ex officio* appellate transmission and second-instance confirmation
were strictly required before parties could contract a new marriage. -/
def isExecutablePre2015DC264 (s : FirstInstanceAffirmativeExecution) : Bool :=
  s.secondInstanceConfirmedNullity

/-- Post-2015 executability under *Mitis Iudex* `c. 1679`: a single affirmative
sentence becomes executable once the time for appeal passes without appeal
(or upon second-instance confirmation if appealed). -/
def isExecutablePost2015C1679 (s : FirstInstanceAffirmativeExecution) : Bool :=
  s.appealPeriodLapsedWithoutAppeal || s.secondInstanceConfirmedNullity

/-- **`DC Arts. 264–265` Abrogated by 2015 `c. 1679`**: An unappealed
first-instance affirmative sentence was NOT executable under *Dignitas Connubii*
Arts. 264–265, but IS directly executable under 2015 *Mitis Iudex* c. 1679. -/
theorem mitis_iudex_abrogates_mandatory_double_conforming :
    isExecutablePre2015DC264 ⟨true, false⟩ = false ∧
    isExecutablePost2015C1679 ⟨true, false⟩ = true := by
  decide

/-! ## Section 2: Landmark Roman Rota & Papal Allocution Jurisprudence -/

/-! ### 2.1 Moral Certitude Standard (Pius XII, Oct 1, 1942, *AAS* 34, 338–343; `DC Art. 247`; `cc. 1060, 1608`) -/

/-- Epistemic degrees of judicial certainty distinguished by Pope Pius XII's
Allocution to the Roman Rota (October 1, 1942, *AAS* 34 [1942], pp. 338–343)
and codified in *Dignitas Connubii* Art. 247 §§1–2. -/
inductive CertitudeDegree where
  /-- Mere probability or conjecture (leaves well-founded fear of error). -/
  | mereProbability
  /-- Preponderance of proofs and indications (explicitly insufficient under
  `DC Art. 247 §2`!). -/
  | preponderanceOfEvidence
  /-- **Moral certitude** (*certitudo moralis*): excludes every prudent,
  positive doubt of error in law or fact, even though a mere abstract
  possibility of the contrary remains (`DC Art. 247 §2`, Pius XII 1942). -/
  | moralCertitude
  /-- Absolute mathematical/metaphysical certitude excluding even the abstract
  possibility of the contrary (NOT required by canon law, `DC Art. 247 §2`). -/
  | absoluteCertitude
  deriving DecidableEq, Repr, BEq

namespace CertitudeDegree

def rank : CertitudeDegree → Nat
  | .mereProbability => 0
  | .preponderanceOfEvidence => 1
  | .moralCertitude => 2
  | .absoluteCertitude => 3

instance : LE CertitudeDegree where
  le a b := a.rank ≤ b.rank

instance : LT CertitudeDegree where
  lt a b := a.rank < b.rank

instance (a b : CertitudeDegree) : Decidable (a ≤ b) :=
  inferInstanceAs (Decidable (a.rank ≤ b.rank))

instance (a b : CertitudeDegree) : Decidable (a < b) :=
  inferInstanceAs (Decidable (a.rank < b.rank))

theorem strict_certitude_ladder :
    CertitudeDegree.mereProbability < CertitudeDegree.preponderanceOfEvidence ∧
    CertitudeDegree.preponderanceOfEvidence < CertitudeDegree.moralCertitude ∧
    CertitudeDegree.moralCertitude < CertitudeDegree.absoluteCertitude := by
  decide

end CertitudeDegree

/-- Evidentiary basis in the mind of the ecclesiastical judge under
Pius XII (1942, *AAS* 34, 338–343), `DC Art. 247 §§1–5`, and `c. 1608`. -/
structure EvidentiaryBasis where
  degree : CertitudeDegree
  /-- `DC Art. 247 §3` & `c. 1608 §2`: Derived strictly from the judicial acts
  and proofs (*ex actis et probatis*), never from private knowledge. -/
  derivedFromActsAndProofs : Bool
  /-- `DC Art. 247 §2`: Every prudent positive doubt of error in law or fact
  is excluded. -/
  excludesPrudentPositiveDoubt : Bool
  /-- `DC Art. 247 §2`: A mere abstract possibility of the contrary may remain
  without defeating moral certitude. -/
  abstractPossibilityOfContraryRemains : Bool
  deriving DecidableEq, Repr, BEq

/-- Judicial sentence in a matrimonial nullity trial (`DC Art. 247 §§1, 5`;
`cc. 1060, 1608 §4`). -/
inductive RotaNullityVerdict where
  /-- Affirmative sentence: nullity of the marriage IS proved with moral certitude. -/
  | constatDeNullitate
  /-- Negative sentence: nullity is NOT proved (*favor matrimonii* upholds bond). -/
  | nonConstatDeNullitate
  deriving DecidableEq, Repr, BEq

/-- Evaluates whether an `EvidentiaryBasis` attains canonical moral certitude
under Pius XII (Oct 1, 1942, *AAS* 34, 338–343), `DC Art. 247 §§1–3`, and `c. 1608`. -/
def attainsCanonicalMoralCertitude (e : EvidentiaryBasis) : Bool :=
  e.derivedFromActsAndProofs &&
  e.excludesPrudentPositiveDoubt &&
  decide (CertitudeDegree.moralCertitude ≤ e.degree)

/-- Renders the Rotal nullity verdict under `DC Art. 247 §§1, 5`, `c. 1060`,
and `c. 1608 §§1, 4`. -/
def renderRotaNullityVerdict (e : EvidentiaryBasis) : RotaNullityVerdict :=
  if attainsCanonicalMoralCertitude e then
    .constatDeNullitate
  else
    .nonConstatDeNullitate

/-- **Pius XII (Oct 1, 1942, *AAS* 34, 338–343) & `DC Art. 247 §2`**:
`absoluteCertitude` is NOT required — `moralCertitude` derived from the acts
and proofs excluding prudent positive doubt suffices for `constatDeNullitate`
EVEN WHEN an abstract possibility of the contrary remains! -/
theorem absolute_certitude_not_required_for_nullity (e : EvidentiaryBasis)
    (hdeg : e.degree = .moralCertitude)
    (hacts : e.derivedFromActsAndProofs = true)
    (hdoubt : e.excludesPrudentPositiveDoubt = true)
    (habst : e.abstractPossibilityOfContraryRemains = true) :
    renderRotaNullityVerdict e = .constatDeNullitate := by
  have _ := habst
  have hle : CertitudeDegree.moralCertitude ≤ CertitudeDegree.moralCertitude := by decide
  simp [renderRotaNullityVerdict, attainsCanonicalMoralCertitude, hdeg, hacts, hdoubt, hle]

/-- **`DC Art. 247 §§2, 5` & `cc. 1060, 1608 §4`**: A mere preponderance of
evidence (or mere probability) NEVER suffices for an affirmative nullity
sentence — it MUST yield `nonConstatDeNullitate` under *favor matrimonii*! -/
theorem preponderance_of_evidence_must_yield_non_constat (e : EvidentiaryBasis)
    (hdeg : e.degree = .mereProbability ∨ e.degree = .preponderanceOfEvidence) :
    attainsCanonicalMoralCertitude e = false ∧
    renderRotaNullityVerdict e = .nonConstatDeNullitate := by
  rcases hdeg with h | h
  · have hnot : ¬(CertitudeDegree.moralCertitude ≤ CertitudeDegree.mereProbability) := by decide
    simp [attainsCanonicalMoralCertitude, renderRotaNullityVerdict, h, hnot]
  · have hnot : ¬(CertitudeDegree.moralCertitude ≤ CertitudeDegree.preponderanceOfEvidence) := by decide
    simp [attainsCanonicalMoralCertitude, renderRotaNullityVerdict, h, hnot]

/-- **`DC Art. 247 §§1–3` & `c. 1608 §§1–2`**: Any affirmative nullity sentence
(`constatDeNullitate`) strictly requires at least `moralCertitude`, derivation
from the judicial acts and proofs, and exclusion of prudent positive doubt. -/
theorem moral_certitude_strictly_required_for_affirmative (e : EvidentiaryBasis)
    (haff : renderRotaNullityVerdict e = .constatDeNullitate) :
    CertitudeDegree.moralCertitude ≤ e.degree ∧
    e.derivedFromActsAndProofs = true ∧
    e.excludesPrudentPositiveDoubt = true := by
  unfold renderRotaNullityVerdict at haff
  cases hc : attainsCanonicalMoralCertitude e
  · simp [hc] at haff
  · simp [attainsCanonicalMoralCertitude] at hc
    exact ⟨hc.2, hc.1.1, hc.1.2⟩

/-- **`DC Art. 247 §3` & `c. 1608 §2`**: Private knowledge not grounded in the
acts and proofs cannot yield `constatDeNullitate`, even if the judge feels
`absoluteCertitude`. -/
theorem private_knowledge_cannot_ground_affirmative_sentence (e : EvidentiaryBasis)
    (hnoacts : e.derivedFromActsAndProofs = false) :
    renderRotaNullityVerdict e = .nonConstatDeNullitate := by
  simp [renderRotaNullityVerdict, attainsCanonicalMoralCertitude, hnoacts]

/-! ### 2.2 Canon 1095 Incapacity vs. Mere Difficulty (St. John Paul II, Feb 5, 1987 *AAS* 79, 1453–1459 & Jan 25, 1988 *AAS* 80, 1178–1185; `DC Art. 209`) -/

/-- Clinical-canonical threshold separating true incapacity (*incapacitas*) from
mere psychological difficulty (*difficultas*), articulated by Pope St. John Paul
II in his February 5, 1987 Allocution to the Roman Rota (*AAS* 79 [1987],
pp. 1453–1459, esp. n. 7, p. 1457) and January 25, 1988 (*AAS* 80 [1988],
pp. 1178–1185). -/
inductive PsychicImpairmentKind where
  | noAnomaly
  /-- Psychological immaturity, tension, or difficulty (*difficultas*): NEVER
  suffices to invalidate matrimonial consent under c. 1095! -/
  | mereDifficulty
  /-- True canonical incapacity (*incapacitas*) depriving the person of minimal
  critical discretion or capacity to assume essential marital obligations. -/
  | trueIncapacity
  deriving DecidableEq, Repr, BEq

/-- Clinical and canonical profile of a party's psychic condition evaluated under
`c. 1095 nn. 2°–3°`, `DC Art. 209`, and St. John Paul II's 1987–1988 Rota
Allocutions. -/
structure PsychicConditionProfile where
  /-- `DC Art. 209 §1`: Present antecedently at the moment of the wedding
  (post-nuptial onset alone does NOT establish antecedent nullity). -/
  antecedentToWedding : Bool
  /-- `DC Art. 209 §1` & JPII 1987 *AAS* 79, 1457: Grave psychic anomaly
  (habitual or transitory) at the time of consent. -/
  gravePsychicAnomaly : Bool
  /-- `trueIncapacity` vs. `mereDifficulty` (*incapacitas* vs. *difficultas*). -/
  impairmentKind : PsychicImpairmentKind
  /-- `c. 1095 n. 2°`: Gravely impairs critical/evaluative discretion of
  judgment concerning essential marital rights and duties. -/
  affectsCriticalDiscretion : Bool
  /-- `c. 1095 n. 3°`: Prevents assuming the essential obligations of marriage. -/
  preventsAssumingEssentialObligations : Bool
  deriving DecidableEq, Repr, BEq

/-- Evaluates whether a `PsychicConditionProfile` satisfies the substantive
Rotal criteria for **Canon 1095 n. 2°** (grave defect of discretion of judgment). -/
def satisfiesRotaC1095_2 (p : PsychicConditionProfile) : Bool :=
  p.antecedentToWedding &&
  p.gravePsychicAnomaly &&
  decide (p.impairmentKind = .trueIncapacity) &&
  p.affectsCriticalDiscretion

/-- Evaluates whether a `PsychicConditionProfile` satisfies the substantive
Rotal criteria for **Canon 1095 n. 3°** (incapacity to assume essential
obligations for causes of a psychic nature). -/
def satisfiesRotaC1095_3 (p : PsychicConditionProfile) : Bool :=
  p.antecedentToWedding &&
  p.gravePsychicAnomaly &&
  decide (p.impairmentKind = .trueIncapacity) &&
  p.preventsAssumingEssentialObligations

/-- **St. John Paul II (Feb 5, 1987, *AAS* 79, 1457; Jan 25, 1988, *AAS* 80,
1178–1185)**: Mere psychological difficulty (*difficultas*) NEVER invalidates
marriage under either c. 1095 n. 2° or c. 1095 n. 3°! -/
theorem rota_difficulty_never_invalidates_c1095 (p : PsychicConditionProfile)
    (hdiff : p.impairmentKind = .mereDifficulty) :
    satisfiesRotaC1095_2 p = false ∧ satisfiesRotaC1095_3 p = false := by
  simp [satisfiesRotaC1095_2, satisfiesRotaC1095_3, hdiff]

/-- **`DC Art. 209 §1` & `c. 1095`**: Post-nuptial onset alone (not antecedent
to the wedding) NEVER establishes canonical nullity under c. 1095 n. 2° or n. 3°. -/
theorem post_nuptial_onset_never_invalidates_c1095 (p : PsychicConditionProfile)
    (hpost : p.antecedentToWedding = false) :
    satisfiesRotaC1095_2 p = false ∧ satisfiesRotaC1095_3 p = false := by
  simp [satisfiesRotaC1095_2, satisfiesRotaC1095_3, hpost]

/-- **Distinction Between `c. 1095 n. 2°` and `c. 1095 n. 3°`**: Grave defect of
critical discretion (`n. 2°`) and psychic inability to assume essential
obligations (`n. 3°`) are canonically distinct grounds that can hold
independently. -/
theorem c1095_2_and_c1095_3_canonically_distinct :
    (∃ p : PsychicConditionProfile,
      satisfiesRotaC1095_2 p = true ∧ satisfiesRotaC1095_3 p = false) ∧
    (∃ p : PsychicConditionProfile,
      satisfiesRotaC1095_2 p = false ∧ satisfiesRotaC1095_3 p = true) := by
  constructor
  · exact ⟨⟨true, true, .trueIncapacity, true, false⟩, rfl, rfl⟩
  · exact ⟨⟨true, true, .trueIncapacity, false, true⟩, rfl, rfl⟩

/-! ### 2.3 Simulation (`c. 1101 §2`) & *Error Redundans* (`c. 1097 §2`) in Rotal Jurisprudence -/

/-- Object of positive exclusion in total or partial simulation under c. 1101 §2
and settled Rotal jurisprudence. -/
inductive ExcludedEssentialElement where
  /-- Total simulation: exclusion of marriage itself (*matrimonium ipsum*). -/
  | totalMarriage
  /-- Exclusion of the good of offspring (*bonum prolis*). -/
  | bonumProlis
  /-- Exclusion of the good of fidelity / unity (*bonum fidei*). -/
  | bonumFidei
  /-- Exclusion of the good of indissolubility (*bonum sacramenti*). -/
  | bonumSacramenti
  /-- Exclusion of the good of the spouses (*bonum coniugum*). -/
  | bonumConiugum
  deriving DecidableEq, Repr, BEq

/-- Classical Rotal evidentiary dossier for proving simulation under `c. 1101 §2`
(overcoming the `c. 1101 §1` presumption of conformity between internal consent
and external words). -/
structure SimulationProofDossier where
  /-- **c. 1101 §2**: Concrete positive act of the will (*actus positivus
  voluntatis*), as opposed to mere vague error, mood, or habitual attitude. -/
  positiveActOfWill : Bool
  /-- Rotal proof element 1: Serious, proportionate motive to simulate
  (*causa simulandi*) outweighing the *causa contrahendi*. -/
  hasCausaSimulandi : Bool
  /-- Rotal proof element 2: Judicial or extrajudicial confession (especially
  *tempore non suspecto*). -/
  hasExtrajudicialConfession : Bool
  /-- Rotal proof element 3: Antecedent, concomitant, and subsequent
  corroborating circumstances. -/
  hasCorroboratingCircumstances : Bool
  /-- The specific marriage/essential element or property positively excluded. -/
  excludedEssentialElement : Option ExcludedEssentialElement
  /-- Judicial certitude attained from the acts and proofs (`DC Art. 247`). -/
  certitude : EvidentiaryBasis
  /-- Explicit judicial finding negating simulation with moral certitude. -/
  negatedByProof : Bool := false
  deriving DecidableEq, Repr, BEq

/-- Evaluates whether a Rotal simulation dossier establishes invalidity under
`c. 1101 §2` with moral certitude. -/
def provesRotaSimulation (d : SimulationProofDossier) : Bool :=
  d.positiveActOfWill &&
  d.excludedEssentialElement.isSome &&
  d.hasCausaSimulandi &&
  (d.hasExtrajudicialConfession || d.hasCorroboratingCircumstances) &&
  attainsCanonicalMoralCertitude d.certitude

/-- **Canon 1101 §2 & Rotal Jurisprudence**: Mere error, mentality, or vague
attitude WITHOUT a positive act of the will (*actus positivus voluntatis*)
NEVER invalidates marriage under c. 1101 §2! -/
theorem mere_attitude_without_positive_act_never_invalidates_c1101
    (d : SimulationProofDossier)
    (hnoact : d.positiveActOfWill = false) :
    provesRotaSimulation d = false := by
  simp [provesRotaSimulation, hnoact]

/-- **Rotal Proof Rigor (`c. 1101 §2` + `DC Art. 247`)**: Proving simulation
strictly requires an *actus positivus voluntatis*, a concrete excluded essential
element, a proportionate *causa simulandi*, corroboration/confession, and
canonical moral certitude. -/
theorem rota_simulation_proof_requirements (d : SimulationProofDossier)
    (h : provesRotaSimulation d = true) :
    d.positiveActOfWill = true ∧
    d.excludedEssentialElement.isSome = true ∧
    d.hasCausaSimulandi = true ∧
    attainsCanonicalMoralCertitude d.certitude = true := by
  simp [provesRotaSimulation] at h
  exact ⟨h.1.1.1.1, h.1.1.1.2, h.1.1.2, h.2⟩

/-- Rotal evidentiary dossier for **error regarding a quality of the person**
under **Canon 1097 §2** (*error redundans* / *qualitas directe et principaliter
intenta*). -/
structure ErrorQualitatisDossier where
  /-- Error actually existed concerning a quality of the other party. -/
  errorOccurred : Bool
  /-- **c. 1097 §2**: The quality was directly and principally intended
  (*directe et principaliter intenta*, i.e., *prae persona*). -/
  directlyAndPrincipallyIntended : Bool
  /-- Judicial certitude attained from the acts and proofs (`DC Art. 247`). -/
  certitude : EvidentiaryBasis
  deriving DecidableEq, Repr, BEq

/-- Evaluates whether an error of quality invalidates marriage under `c. 1097 §2`. -/
def provesErrorRedundansC1097_2 (d : ErrorQualitatisDossier) : Bool :=
  d.errorOccurred &&
  d.directlyAndPrincipallyIntended &&
  attainsCanonicalMoralCertitude d.certitude

/-- **Canon 1097 §2**: Error regarding a quality of a person—even if it was the
cause of the contract—does NOT invalidate marriage unless that quality was
directly and principally intended (*directe et principaliter intenta*). -/
theorem error_qualitatis_without_direct_principal_intention_never_invalidates
    (d : ErrorQualitatisDossier)
    (hnot : d.directlyAndPrincipallyIntended = false) :
    provesErrorRedundansC1097_2 d = false := by
  simp [provesErrorRedundansC1097_2, hnot]

theorem error_qualitatis_direct_and_principal_with_certitude_invalidates
    (d : ErrorQualitatisDossier)
    (herr : d.errorOccurred = true)
    (hdp : d.directlyAndPrincipallyIntended = true)
    (hcert : attainsCanonicalMoralCertitude d.certitude = true) :
    provesErrorRedundansC1097_2 d = true := by
  simp [provesErrorRedundansC1097_2, herr, hdp, hcert]

/-! ## Section 3: Formal Bridge into `CanonLaw.OpenTexture` ($K_3$ Evidentiary Resolution) -/

/-- Rotal evidentiary dossier for Canon 1095 psychic incapacity grounds
combining the clinical profile (`PsychicConditionProfile`), mandatory expert
compliance (`DC Arts. 203, 205 §2, 209`), and judicial certitude (`DC Art. 247`). -/
structure RotaPsychicDossier where
  profile : PsychicConditionProfile
  expertInquiry : ExpertInquiryRecord
  certitude : EvidentiaryBasis
  /-- Explicit judicial finding negating `c. 1095 n. 2°` with certitude. -/
  negatedC1095_2 : Bool := false
  /-- Explicit judicial finding negating `c. 1095 n. 3°` with certitude. -/
  negatedC1095_3 : Bool := false
  deriving DecidableEq, Repr, BEq

/-- Rotal evidentiary dossier for force or grave fear under **Canon 1103**. -/
structure RotaGraveFearDossier where
  /-- c. 1103: Force or grave fear inflicted from outside (*ab extrinseco*),
  even unintentionally. -/
  extrinsicAndGrave : Bool
  /-- c. 1103: To free oneself from the fear, the party is compelled to choose
  marriage. -/
  compelledToChooseMarriage : Bool
  certitude : EvidentiaryBasis
  negatedByProof : Bool := false
  deriving DecidableEq, Repr, BEq

/-- Complete Rotal evidentiary dossier across all 4 open-textured judicial
consent grounds modeled in `CanonLaw.OpenTexture.OpenMarriageCase`. -/
structure RotaEvidentiaryDossier where
  psychicDossier : Option RotaPsychicDossier := none
  fearDossier : Option RotaGraveFearDossier := none
  simulationDossier : Option SimulationProofDossier := none
  deriving DecidableEq, Repr, BEq

/-- Evaluates a Rotal psychic dossier into a $K_3$ `TriVal` for `c. 1095 n. 2°`
(`lackOfDiscretion`): returns `.knownTrue` ONLY when `DC Arts. 203–209` expert
norms, canonical moral certitude (`DC Art. 247`), and Rotal `c. 1095 n. 2°`
incapacity criteria (antecedent, grave anomaly, true incapacity—never mere
difficulty!) all hold. -/
def evalRotaC1095_2Tri : Option RotaPsychicDossier → TriVal
  | none => .openPrudential
  | some d =>
    if satisfiesDCExpertNorms d.expertInquiry &&
       attainsCanonicalMoralCertitude d.certitude &&
       satisfiesRotaC1095_2 d.profile then
      .knownTrue
    else if d.negatedC1095_2 then
      .knownFalse
    else
      .openPrudential

/-- Evaluates a Rotal psychic dossier into a $K_3$ `TriVal` for `c. 1095 n. 3°`
(`psychicIncapacity`). -/
def evalRotaC1095_3Tri : Option RotaPsychicDossier → TriVal
  | none => .openPrudential
  | some d =>
    if satisfiesDCExpertNorms d.expertInquiry &&
       attainsCanonicalMoralCertitude d.certitude &&
       satisfiesRotaC1095_3 d.profile then
      .knownTrue
    else if d.negatedC1095_3 then
      .knownFalse
    else
      .openPrudential

/-- Evaluates a Rotal grave-fear dossier (`c. 1103`) into a $K_3$ `TriVal`. -/
def evalRotaGraveFearTri : Option RotaGraveFearDossier → TriVal
  | none => .openPrudential
  | some d =>
    if d.extrinsicAndGrave && d.compelledToChooseMarriage &&
       attainsCanonicalMoralCertitude d.certitude then
      .knownTrue
    else if d.negatedByProof then
      .knownFalse
    else
      .openPrudential

/-- Evaluates a Rotal simulation dossier (`c. 1101 §2`) into a $K_3$ `TriVal`. -/
def evalRotaSimulationTri : Option SimulationProofDossier → TriVal
  | none => .openPrudential
  | some d =>
    if provesRotaSimulation d then
      .knownTrue
    else if d.negatedByProof then
      .knownFalse
    else
      .openPrudential

/-- Monotone epistemic refinement helper: resolves an `.openPrudential` field
using Rotal evidentiary output while preserving any already-determined value. -/
def refineTri (current evidence : TriVal) : TriVal :=
  match current with
  | .openPrudential => evidence
  | .knownFalse => .knownFalse
  | .knownTrue => .knownTrue

theorem refines_refineTri (current evidence : TriVal) :
    current.refines (refineTri current evidence) = true := by
  cases current <;> simp [refineTri, TriVal.refines]

/-- **Formal Bridge (`DignitasAndRota` → `OpenTexture`)**: Resolves the
open-textured judicial fields of an `OpenMarriageCase` using a concrete
`RotaEvidentiaryDossier` under *Dignitas Connubii* and Rotal jurisprudence. -/
def resolveOpenMarriageByRotaEvidence (base : OpenMarriageCase)
    (dossier : RotaEvidentiaryDossier) : OpenMarriageCase :=
  { base with
    lackOfDiscretion :=
      refineTri base.lackOfDiscretion (evalRotaC1095_2Tri dossier.psychicDossier)
    psychicIncapacity :=
      refineTri base.psychicIncapacity (evalRotaC1095_3Tri dossier.psychicDossier)
    graveFear :=
      refineTri base.graveFear (evalRotaGraveFearTri dossier.fearDossier)
    simulation :=
      refineTri base.simulation (evalRotaSimulationTri dossier.simulationDossier)
  }

/-- **Bridge Theorem 1 (Sound $K_3$ Information Refinement)**: Every Rotal
evidentiary resolution is a valid Strong Kleene information refinement of the
starting `OpenMarriageCase`! -/
theorem rota_evidence_refines_open_case (base : OpenMarriageCase)
    (dossier : RotaEvidentiaryDossier) :
    base.refines (resolveOpenMarriageByRotaEvidence base dossier) = true := by
  simp [OpenMarriageCase.refines, resolveOpenMarriageByRotaEvidence, refines_refineTri]

/-- **Bridge Theorem 2 (Monotone Ruling Refinement via `OpenTexture.evalMarriageTri_monotone`)**:
Applying any Rotal evidentiary dossier monotonically refines `evalMarriageTri`. -/
theorem rota_evidence_eval_refines (base : OpenMarriageCase)
    (dossier : RotaEvidentiaryDossier) :
    (evalMarriageTri base).refines
      (evalMarriageTri (resolveOpenMarriageByRotaEvidence base dossier)) = true :=
  evalMarriageTri_monotone (rota_evidence_refines_open_case base dossier)

/-- **Bridge Theorem 3 (Black-Letter Determinations Are Invariant Under All Rota
Dossiers)**: Whenever black-letter law already determines `evalMarriageTri base`
(i.e., `≠ .openPrudential`), NO Rotal evidentiary dossier can ever flip the
ruling, and zero pivots remain! -/
theorem rota_evidence_preserves_black_letter_determinations
    (base : OpenMarriageCase) (dossier : RotaEvidentiaryDossier)
    (hdet : evalMarriageTri base ≠ .openPrudential) :
    evalMarriageTri (resolveOpenMarriageByRotaEvidence base dossier) =
      evalMarriageTri base ∧
    marriagePivots (resolveOpenMarriageByRotaEvidence base dossier) = [] := by
  have hdetBool : (evalMarriageTri base).isDetermined = true :=
    (TriVal.isDetermined_iff_ne_open _).mpr hdet
  have heq :
      evalMarriageTri (resolveOpenMarriageByRotaEvidence base dossier) =
      evalMarriageTri base :=
    TriVal.determined_maximal hdetBool (rota_evidence_eval_refines base dossier)
  refine ⟨heq, ?_⟩
  exact marriageModel.determined_implies_zero_pivots
    (resolveOpenMarriageByRotaEvidence base dossier)
    (by change evalMarriageTri _ ≠ .openPrudential; rw [heq]; exact hdet)

/-- **Bridge Theorem 4 (Moral Certitude on Antecedent Grave Incapacity Resolves
the Exact `c. 1095 n. 2°` Open Pivot to Nullity)**:
When objective black-letter elements hold, ONLY `lackOfDiscretion` is open
(pivot `[.lackOfDiscretion_c1095_2]`), and a verified Rotal psychic dossier
satisfies `DC Arts. 203–209` experts, `DC Art. 247` moral certitude, and
antecedent `trueIncapacity` affecting critical discretion, `evalMarriageTri`
resolves cleanly from `.openPrudential` → `.knownFalse` (nullity proved!) with
`marriagePivots = []`! -/
theorem rota_moral_certitude_resolves_c1095_pivot
    (base : OpenMarriageCase) (pd : RotaPsychicDossier)
    (hbond : base.hasPriorBond = false)
    (himp : base.hasPerpetualImpotence = false)
    (hcons : base.hasUndispensedConsanguinity = false)
    (hform : base.formSatisfied = true)
    (hdisc : base.lackOfDiscretion = .openPrudential)
    (hpsy : base.psychicIncapacity = .knownFalse)
    (hfear : base.graveFear = .knownFalse)
    (hsim : base.simulation = .knownFalse)
    (hexp : satisfiesDCExpertNorms pd.expertInquiry = true)
    (hcert : attainsCanonicalMoralCertitude pd.certitude = true)
    (h1095 : satisfiesRotaC1095_2 pd.profile = true) :
    let dossier : RotaEvidentiaryDossier := { psychicDossier := some pd }
    let resolved := resolveOpenMarriageByRotaEvidence base dossier
    evalMarriageTri base = .openPrudential ∧
    marriagePivots base = [.lackOfDiscretion_c1095_2] ∧
    evalMarriageTri resolved = .knownFalse ∧
    marriagePivots resolved = [] := by
  have hbase :=
    single_open_discretion_exact_pivot base hbond himp hcons hform hdisc hpsy hfear hsim
  have htr : evalRotaC1095_2Tri (some pd) = .knownTrue := by
    simp [evalRotaC1095_2Tri, hexp, hcert, h1095]
  have hres :
      evalMarriageTri (resolveOpenMarriageByRotaEvidence base { psychicDossier := some pd }) =
        .knownFalse := by
    simp [resolveOpenMarriageByRotaEvidence, evalMarriageTri,
      hbond, himp, hcons, hform, hdisc, hpsy, hfear, hsim, refineTri, htr,
      TriVal.ofBool, TriVal.kNot, TriVal.kAnd]
  refine ⟨hbase.1, hbase.2.1, hres, ?_⟩
  exact marriageModel.determined_implies_zero_pivots _
    (by change evalMarriageTri _ ≠ .openPrudential; rw [hres]; decide)

/-- **Bridge Theorem 5 (JPII 1987 *Difficultas* Leaves the `c. 1095` Pivot Open
and *Favor Matrimonii* Upholds the Bond)**:
If a Rotal psychic dossier documents ONLY `mereDifficulty` (not `trueIncapacity`,
without negating the ground), `evalMarriageTri` remains `.openPrudential`
(nullity is NOT proved) and `OpenTexture.resolveInFavorOfValidity` (`c. 1060` +
`DC Art. 247 §5`) upholds the marriage (*non constat de nullitate*)! -/
theorem rota_difficulty_leaves_c1095_open_and_favor_upholds_bond
    (base : OpenMarriageCase) (pd : RotaPsychicDossier)
    (hbond : base.hasPriorBond = false)
    (himp : base.hasPerpetualImpotence = false)
    (hcons : base.hasUndispensedConsanguinity = false)
    (hform : base.formSatisfied = true)
    (hdisc : base.lackOfDiscretion = .openPrudential)
    (hpsy : base.psychicIncapacity = .knownFalse)
    (hfear : base.graveFear = .knownFalse)
    (hsim : base.simulation = .knownFalse)
    (hdiff : pd.profile.impairmentKind = .mereDifficulty)
    (hnotneg : pd.negatedC1095_2 = false) :
    let resolved := resolveOpenMarriageByRotaEvidence base { psychicDossier := some pd }
    evalMarriageTri resolved = .openPrudential ∧
    resolveInFavorOfValidity (evalMarriageTri resolved) = true := by
  have hno1095 : satisfiesRotaC1095_2 pd.profile = false :=
    (rota_difficulty_never_invalidates_c1095 pd.profile hdiff).1
  have hopen : evalRotaC1095_2Tri (some pd) = .openPrudential := by
    simp [evalRotaC1095_2Tri, hno1095, hnotneg]
  have hres :
      evalMarriageTri (resolveOpenMarriageByRotaEvidence base { psychicDossier := some pd }) =
        .openPrudential := by
    simp [resolveOpenMarriageByRotaEvidence, evalMarriageTri,
      hbond, himp, hcons, hform, hdisc, hpsy, hfear, hsim, refineTri, hopen,
      TriVal.ofBool, TriVal.kNot, TriVal.kAnd]
  exact ⟨hres, by rw [hres]; rfl⟩

/-- **Bridge Theorem 6 (Pius XII 1942 Preponderance of Evidence Cannot Prove
Simulation; Moral Certitude With *Actus Positivus* Resolves the Pivot to Nullity)**:
Contrasts two Rotal simulation dossiers on the exact same single-pivot open
marriage case:
- Preponderance of evidence alone leaves `evalMarriageTri = .openPrudential`
  (bond upheld by *favor matrimonii* under `c. 1060` + `DC Art. 247 §5`);
- Moral certitude with *actus positivus voluntatis* (`c. 1101 §2`), proportionate
  *causa simulandi*, and corroboration resolves `evalMarriageTri` cleanly to
  `.knownFalse` with zero remaining pivots! -/
theorem rota_simulation_preponderance_vs_moral_certitude_bridge
    (base : OpenMarriageCase) (dWeak dStrong : SimulationProofDossier)
    (hbond : base.hasPriorBond = false)
    (himp : base.hasPerpetualImpotence = false)
    (hcons : base.hasUndispensedConsanguinity = false)
    (hform : base.formSatisfied = true)
    (hdisc : base.lackOfDiscretion = .knownFalse)
    (hpsy : base.psychicIncapacity = .knownFalse)
    (hfear : base.graveFear = .knownFalse)
    (hsim : base.simulation = .openPrudential)
    (hweakDeg : dWeak.certitude.degree = .preponderanceOfEvidence)
    (hweakNotNeg : dWeak.negatedByProof = false)
    (hstrongProves : provesRotaSimulation dStrong = true) :
    let resWeak := resolveOpenMarriageByRotaEvidence base { simulationDossier := some dWeak }
    let resStrong := resolveOpenMarriageByRotaEvidence base { simulationDossier := some dStrong }
    evalMarriageTri resWeak = .openPrudential ∧
    resolveInFavorOfValidity (evalMarriageTri resWeak) = true ∧
    evalMarriageTri resStrong = .knownFalse ∧
    marriagePivots resStrong = [] := by
  have hnoCert : attainsCanonicalMoralCertitude dWeak.certitude = false :=
    (preponderance_of_evidence_must_yield_non_constat dWeak.certitude (Or.inr hweakDeg)).1
  have hweakSim : provesRotaSimulation dWeak = false := by
    simp [provesRotaSimulation, hnoCert]
  have hweakTri : evalRotaSimulationTri (some dWeak) = .openPrudential := by
    simp [evalRotaSimulationTri, hweakSim, hweakNotNeg]
  have hstrongTri : evalRotaSimulationTri (some dStrong) = .knownTrue := by
    simp [evalRotaSimulationTri, hstrongProves]
  have hresW :
      evalMarriageTri (resolveOpenMarriageByRotaEvidence base { simulationDossier := some dWeak }) =
        .openPrudential := by
    simp [resolveOpenMarriageByRotaEvidence, evalMarriageTri,
      hbond, himp, hcons, hform, hdisc, hpsy, hfear, hsim, refineTri, hweakTri,
      TriVal.ofBool, TriVal.kNot, TriVal.kAnd]
  have hresS :
      evalMarriageTri (resolveOpenMarriageByRotaEvidence base { simulationDossier := some dStrong }) =
        .knownFalse := by
    simp [resolveOpenMarriageByRotaEvidence, evalMarriageTri,
      hbond, himp, hcons, hform, hdisc, hpsy, hfear, hsim, refineTri, hstrongTri,
      TriVal.ofBool, TriVal.kNot, TriVal.kAnd]
  refine ⟨hresW, by rw [hresW]; rfl, hresS, ?_⟩
  exact marriageModel.determined_implies_zero_pivots _
    (by change evalMarriageTri _ ≠ .openPrudential; rw [hresS]; decide)

end CanonLaw.DignitasAndRota
