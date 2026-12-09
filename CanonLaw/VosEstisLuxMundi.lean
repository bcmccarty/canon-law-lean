import CanonLaw.Basic
import CanonLaw.SpecialLawsAndParticular

/-!
# 2023 Permanent *Vos Estis Lux Mundi* Bridged to 2021 SST & Revised Penal Codes (`CanonLaw.VosEstisLuxMundi`)

Machine-checked formalization of Pope Francis's permanent Apostolic Letter issued
*Motu Proprio* ***Vos Estis Lux Mundi*** (signed March 25, 2023; effective April 30, 2023;
20 articles, permanently replacing and abrogating the May 7, 2019 *ad experimentum* text
of 19 articles), formally bridged to:

- **2021 *Sacramentorum Sanctitatis Tutela*** (`CanonLaw.SpecialLawsAndParticular`: SST
  Arts. 1 §2, 6, 8 §§1–3),
- **2022 *Praedicate Evangelium*** (`CanonLaw.SpecialLawsAndParticular`: Roman Curia
  Dicastery competence routing),
- **2021 Revised CIC Book VI** (*Pascite gregem Dei*: cc. 1362, 1398 §§1–2), and
- **2023 Revised CCEO Title XXVII & c. 1152** (*Vocare peccatores*: cc. 1152, 1453 §§5, 7).

## Key Verified 2023 Permanent Reforms Captured

1. **20-Article Structure (Art. 10 Insertion):** The 2023 permanent text inserted a new
   **Art. 10** (*Procedure applicable to Supreme Moderators of Institutes of Consecrated Life
   and Societies of Apostolic Life* in Rome or suburbicarian dioceses), shifting former
   2019 Arts. 10–19 to **2023 Arts. 11–20** (`velm_2023_inserted_art10_shifts_articles`).
2. **Substantive Scope & `"Vulnerable Adult"` (`Art. 1 §§1–2`):** Expressly changed 2019's
   *"vulnerable person"* to ***"vulnerable adult"*** (*adultus vulnerabilis*, Art. 1 §2 b):
   *"quisquis in condicione infirmitatis vel corporis animaeve defectus vel libertate personali
   ita fraudetur, ut, etiam forte, facultas eius intellegendi vel volendi vel quoquo modo
   offensioni obstandi re coërceatur"*), while aligning Art. 1 §1 a) `***` (pornographic
   images) with minors and persons who habitually have imperfect use of reason.
3. **Expanded Subjective Scope (`Art. 6 d), f)`):** Extended Title II accountability to
   leaders of public clerical associations with the faculty of incardination (`Art. 6 d)`)
   and **lay faithful who are or were Moderators of international associations of the faithful
   recognized or erected by the Apostolic See** (`Art. 6 f)`), adding the **Dicastery for
   the Laity, the Family and Life** to **Art. 7 §1**.
4. **Mandatory Reporting & Absolute Internal-Forum / Sacramental Seal Immunity
   (`Arts. 3 §1, 4 §§1–3, 20`):** Obliges clerics and members of ICV/SAL to report promptly,
   expressly carving out information learned by a cleric during ministry in the internal
   forum (`Art. 3 §1`) and preserving the absolute inviolability of the sacramental seal
   (`CIC c. 983 §1`, `CCEO c. 733 §1`), while protecting reporters from retaliation (`Art. 4 §2`)
   and preserving civil reporting obligations (`Art. 20`).
5. **Metropolitan Recusal, Eastern Routing & Timelines (`Arts. 8–18`):** Deterministic
   routing for accused Metropolitans or vacant Metropolitan sees to the senior suffragan
   Bishop by promotion (`Art. 8 §2`), Papal Legates to the Secretariat of State (`Art. 8 §3`),
   Eastern Patriarchs and diaspora Bishops to the Dicastery for the Eastern Churches (`Art. 9 §§4–5`),
   30-day Dicastery instruction deadline (`Art. 11 §2`, *intra triginta dies*), and the 2023
   shift from rigid 90-day / 30-day investigation intervals (2019 Arts. 14 §1, 12 §9) to
   Dicastery-instructed timelines (`2023 Arts. 15 §1, 13 §9`).
6. **Four-Instrument Cross-Statute Collisions:** Proves both the **3-way vulnerable-adult
   coverage fragmentation** across `2023 VELM × 2021 SST × 2021 CIC × 2023 CCEO` and the
   **2023 lay-moderator accountability & pre-adulthood prescription gap**.

All definitions and proofs use pure Lean 4 standard library types with zero `sorry`, zero
custom `axiom`s, and zero `native_decide`.
-/

namespace CanonLaw.VosEstisLuxMundi

open CanonLaw
open CanonLaw.SpecialLawsAndParticular

-- =============================================================================
-- SECTION 1: 2023 PERMANENT VELM EDITION METADATA, OFFENSES & SUBJECTIVE SCOPE
-- =============================================================================

/-- Distinguishes the abrogated May 7, 2019 *ad experimentum* edition (19 articles) from
the permanent March 25, 2023 edition (20 articles, effective April 30, 2023). -/
inductive VelmEdition where
  | adExperimentum2019
  | permanent2023
  deriving DecidableEq, Repr

/-- Exact promulgated article count of each VELM edition. -/
def velmArticleCount : VelmEdition → Nat
  | .adExperimentum2019 => 19
  | .permanent2023      => 20

/-- Maps key procedural articles from the 2019 *ad experimentum* numbering to the 2023
permanent numbering after insertion of new **Art. 10** (Supreme Moderators in Rome or
suburbicarian dioceses). -/
def velm2023ArticleNumber (art2019 : Nat) : Nat :=
  if art2019 ≥ 10 then art2019 + 1 else art2019

/-- Insertion of 2023 Art. 10 incremented the total article count from 19 to 20 and
shifted Dicastery instructions (`10 → 11`), investigation conduct (`12 → 13`), qualified
lay participation (`13 → 14`), investigation duration (`14 → 15`), transmission of acts
(`17 → 18`), and state-law compliance (`19 → 20`). -/
theorem velm_2023_inserted_art10_shifts_articles :
    velmArticleCount .adExperimentum2019 = 19 ∧
    velmArticleCount .permanent2023 = 20 ∧
    velm2023ArticleNumber 10 = 11 ∧
    velm2023ArticleNumber 12 = 13 ∧
    velm2023ArticleNumber 13 = 14 ∧
    velm2023ArticleNumber 14 = 15 ∧
    velm2023ArticleNumber 17 = 18 ∧
    velm2023ArticleNumber 19 = 20 := by
  decide

/-- The five report-triggering conducts enumerated in **2023 VELM Art. 1 §1 a)–b)**. -/
inductive VelmOffenseKind where
  /-- Art. 1 §1 a) `*`: sixth-commandment delict via violence, threat, abuse of authority,
  or forcing someone to perform or submit to sexual acts. -/
  | coercedSexualDelict_Art1a1
  /-- Art. 1 §1 a) `**`: sixth-commandment delict with a minor, a person habitually having
  imperfect use of reason, or a vulnerable adult. -/
  | sexualDelictWithMinorOrVulnerable_Art1a2
  /-- Art. 1 §1 a) `***`: immoral acquisition, possession, exhibition, or distribution of
  pornographic images of minors or persons who habitually have imperfect use of reason. -/
  | pornographicImages_Art1a3
  /-- Art. 1 §1 a) `****`: recruitment or inducement of a minor, a person habitually having
  imperfect use of reason, or a vulnerable adult to pose or participate in pornographic
  exhibitions (real or simulated). -/
  | pornographicInducement_Art1a4
  /-- Art. 1 §1 b): actions or omissions by an Art. 6 subject intended to interfere with
  or avoid civil or canonical (administrative or penal) investigations into Art. 1 §1 a). -/
  | coverUpOrInterference_Art1b
  deriving DecidableEq, Repr

/-- Cognitive and situational vulnerability classifications across the four universal
papal safeguarding instruments (`2023 VELM`, `2021 SST`, `2021 CIC`, `2023 CCEO`). -/
inductive VictimVulnerabilityClass where
  /-- Any person under the age of 18 (VELM Art. 1 §2 a); SST Art. 6; CIC c. 1398 §1; CCEO c. 1453 §5). -/
  | minorUnder18
  /-- Adult who habitually lacks the use of reason totally (*habitualiter usu rationis caret*,
  CCEO c. 1453 §5 n. 3°). -/
  | habitualTotalLackOfReason
  /-- Adult who habitually has an *imperfect* (non-absent) use of reason (*habitualiter usum
  imperfectum rationis habet*, 2021 SST Art. 6, 2021 CIC c. 1398 §1, 2023 VELM Art. 1 §2 a)). -/
  | habitualImperfectUseOfReason
  /-- Adult with unimpaired habitual use of reason who is in a state of infirmity, physical
  or mental deficiency, or deprivation of personal liberty that limits capacity to understand,
  want, or resist even occasionally (*adultus vulnerabilis*, 2023 VELM Art. 1 §2 b)). -/
  | situationalOrPhysicalVulnerableAdult
  /-- Adult without habitual cognitive impairment or situational vulnerability. -/
  | unimpairedAdult
  deriving DecidableEq, Repr

/-- Exhaustive list of all five vulnerability classes. -/
def allVulnerabilityClasses : List VictimVulnerabilityClass :=
  [ .minorUnder18, .habitualTotalLackOfReason, .habitualImperfectUseOfReason,
    .situationalOrPhysicalVulnerableAdult, .unimpairedAdult ]

/-- Ecclesiastical office or status of the person reported under **2023 VELM Art. 1 §1 & Art. 6 a)–f)**. -/
inductive VelmSubjectRole where
  | cardinal                                -- Art. 6 a)
  | patriarchOrMajorArchbishop              -- Art. 6 a) & Art. 9 §5
  | metropolitanArchbishop                  -- Art. 6 a) & Art. 8 §2
  | diocesanOrEparchialBishop               -- Art. 6 a) & Art. 8 §1 / Art. 9 §§1, 4
  | papalLegate                             -- Art. 6 a) & Art. 8 §3
  | pastoralHeadParticularChurchOrOrdinariate -- Art. 6 b) (durante munere)
  | prelatePersonalPrelature                -- Art. 6 c) (durante munere)
  | leaderPublicClericalAssocIncardination  -- Art. 6 d) (new 2023, durante munere)
  | supremeModeratorConsecrated             -- Art. 6 e) & Art. 10 (durante munere)
  | layModeratorInternationalAssoc          -- Art. 6 f) (new 2023, durante munere)
  | ordinaryClericOrReligious               -- Title I Art. 1 §1 only (NOT Title II Art. 6)
  deriving DecidableEq, Repr

/-- Returns `true` iff `role` falls within **Title II (Art. 6)** of the given VELM edition.
In 2023 permanent VELM, `leaderPublicClericalAssocIncardination` (`Art. 6 d)`) and
`layModeratorInternationalAssoc` (`Art. 6 f)`) were expressly added to Title II. -/
def isTitleIISubject (ed : VelmEdition) (role : VelmSubjectRole) : Bool :=
  match role with
  | .ordinaryClericOrReligious => false
  | .leaderPublicClericalAssocIncardination =>
      match ed with
      | .adExperimentum2019 => false
      | .permanent2023 => true
  | .layModeratorInternationalAssoc =>
      match ed with
      | .adExperimentum2019 => false
      | .permanent2023 => true
  | _ => true

/-- Returns `true` iff `role` is a cleric eligible for clerical penal sanctions under
`2021 SST Art. 6`, `CIC c. 1398 §1`, or `CCEO c. 1453 §5` (noting that Supreme Moderators
may be lay religious, and `Art. 6 f)` Moderators are expressly lay faithful). -/
def isClericalRole : VelmSubjectRole → Bool
  | .layModeratorInternationalAssoc => false
  | .supremeModeratorConsecrated    => false -- May be a non-clerical religious superior
  | _                               => true

/-- Maps a VELM subject role to its **2021 SST Art. 1 §2** (`SpecialLawsAndParticular.AccusedRank`)
tier to check whether a prior papal mandate is required for DDF judicial competence. -/
def toSSTAccusedRank : VelmSubjectRole → AccusedRank
  | .cardinal | .patriarchOrMajorArchbishop => .patriarchOrCardinal
  | .metropolitanArchbishop | .diocesanOrEparchialBishop | .papalLegate => .bishopOrApostolicLegate
  | _ => .layOrSimpleCleric

/-- **2023 Permanent VELM Art. 6 Expansion Theorem:** Lay moderators of international
associations of the faithful (`Art. 6 f)`) and leaders of public clerical associations
with incardination faculty (`Art. 6 d)`) were newly added to Title II accountability in
2023 (absent from the 2019 *ad experimentum* text). -/
theorem velm_2023_art6_expands_to_lay_moderators_and_clerical_associations :
    isTitleIISubject .adExperimentum2019 .layModeratorInternationalAssoc = false ∧
    isTitleIISubject .permanent2023 .layModeratorInternationalAssoc = true ∧
    isTitleIISubject .adExperimentum2019 .leaderPublicClericalAssocIncardination = false ∧
    isTitleIISubject .permanent2023 .leaderPublicClericalAssocIncardination = true ∧
    isTitleIISubject .permanent2023 .ordinaryClericOrReligious = false := by
  decide

/-- **Bridge to 2021 SST Art. 1 §2:** Every Cardinal, Patriarch, Metropolitan, Bishop, or
Papal Legate subject to Title II VELM (`Art. 6 a)`) cannot be judged by the DDF without
a prior mandate of the Roman Pontiff (`SpecialLawsAndParticular.ddfCanJudgeAccused`). -/
theorem velm_art6a_prelates_require_papal_mandate_for_ddf_judgment (r : VelmSubjectRole)
    (hPrelate : r = .cardinal ∨ r = .patriarchOrMajorArchbishop ∨
                r = .metropolitanArchbishop ∨ r = .diocesanOrEparchialBishop ∨
                r = .papalLegate) :
    ddfCanJudgeAccused (toSSTAccusedRank r) false = false := by
  rcases hPrelate with rfl | rfl | rfl | rfl | rfl <;> decide

-- =============================================================================
-- SECTION 2: MANDATORY REPORTING, SACRAMENTAL SEAL IMMUNITY & ANTI-RETALIATION
-- 2023 VELM Arts. 3, 4, 5 & 20 (× CIC c. 983 §1 / CCEO c. 733 §1)
-- =============================================================================

/-- Ecclesiastical status of the person possessing knowledge of an Art. 1 act. -/
inductive ReporterRole where
  | cleric
  | consecratedOrSALMember
  | layOfficeHolder
  | layFaithful
  | victimOrRepresentative
  deriving DecidableEq, Repr

/-- Forum and channel through which the person learned of the alleged Art. 1 conduct. -/
inductive KnowledgeSource where
  /-- Learned inside sacramental Confession (absolute inviolability: CIC c. 983 §1, CCEO c. 733 §1). -/
  | sacramentalConfessionSeal
  /-- Learned by a cleric during exercise of ministry in the non-sacramental internal forum
  (expressly excluded from the mandatory reporting duty in 2023 VELM Art. 3 §1). -/
  | nonSacramentalInternalForumMinistry
  /-- Learned in the external forum (direct observation, administrative files, or external report). -/
  | externalForum
  deriving DecidableEq, Repr

/-- Canonical reporting status under **2023 VELM Arts. 3 §§1–2 & 4 §1**. -/
inductive ReportingDutyStatus where
  /-- Strictly barred from disclosing (sacramental seal or clerical internal-forum ministry). -/
  | strictlyBarredByInternalForumOrSeal
  /-- Prompt canonical reporting is strictly mandatory (`Art. 3 §1`). -/
  | mandatoryReportRequired
  /-- Reporting is canonically permitted and encouraged (`Art. 3 §2`), not mandatory under Art. 3 §1. -/
  | permissiveReportAllowed
  /-- Insufficient basis (no well-founded motive to believe an Art. 1 act occurred). -/
  | noReportingTrigger
  deriving DecidableEq, Repr

/-- Evaluates the canonical reporting duty under **2023 VELM Art. 3 §§1–2** (strictly bounded
by `CIC c. 983 §1`, `CCEO c. 733 §1`, and the 2023 Art. 3 §1 internal-forum exception). -/
def evaluateVelmReportingDuty (reporter : ReporterRole) (source : KnowledgeSource)
    (hasWellFoundedMotive : Bool) (_stateLawRequiresReporting : Bool) : ReportingDutyStatus :=
  match source with
  | .sacramentalConfessionSeal => .strictlyBarredByInternalForumOrSeal
  | .nonSacramentalInternalForumMinistry =>
      match reporter with
      | .cleric => .strictlyBarredByInternalForumOrSeal
      | _ =>
          if !hasWellFoundedMotive then .noReportingTrigger
          else match reporter with
               | .consecratedOrSALMember => .mandatoryReportRequired
               | _ => .permissiveReportAllowed
  | .externalForum =>
      if !hasWellFoundedMotive then .noReportingTrigger
      else
        match reporter with
        | .cleric | .consecratedOrSALMember => .mandatoryReportRequired
        | .layOfficeHolder | .layFaithful | .victimOrRepresentative => .permissiveReportAllowed

/-- **Absolute Sacramental Seal Immunity Theorem (2023 VELM Art. 3 §1 / Art. 4 §1 × CIC c. 983 §1 × CCEO c. 733 §1):**
No combination of reporter role, well-founded motive, or civil state reporting statute
(`Art. 20`) can EVER override the absolute inviolability of the sacramental seal. -/
theorem velm_art4_never_overrides_sacramental_seal
    (reporter : ReporterRole) (motive stateLaw : Bool) :
    evaluateVelmReportingDuty reporter .sacramentalConfessionSeal motive stateLaw =
      .strictlyBarredByInternalForumOrSeal := by
  rfl

/-- **2023 Art. 3 §1 Clerical Internal-Forum Protection Theorem:**
A cleric learning information during the exercise of ministry in the internal forum
(sacramental or non-sacramental) is expressly excluded from the Art. 3 §1 reporting duty. -/
theorem velm_2023_art3_protects_clerical_internal_forum
    (motive stateLaw : Bool) :
    evaluateVelmReportingDuty .cleric .nonSacramentalInternalForumMinistry motive stateLaw =
      .strictlyBarredByInternalForumOrSeal := by
  rfl

/-- **Mandatory External-Forum Reporting Theorem (2023 VELM Art. 3 §§1–2):**
In the external forum with well-founded motives, clerics and members of Institutes of
Consecrated Life / Societies of Apostolic Life are strictly obliged to report promptly,
whereas lay faithful (especially lay office-holders) are canonically permitted to report
without violating office confidentiality (`Art. 4 §1`). -/
theorem velm_art3_mandatory_vs_permissive_reporting (stateLaw : Bool) :
    evaluateVelmReportingDuty .cleric .externalForum true stateLaw = .mandatoryReportRequired ∧
    evaluateVelmReportingDuty .consecratedOrSALMember .externalForum true stateLaw = .mandatoryReportRequired ∧
    evaluateVelmReportingDuty .layOfficeHolder .externalForum true stateLaw = .permissiveReportAllowed ∧
    evaluateVelmReportingDuty .layFaithful .externalForum true stateLaw = .permissiveReportAllowed := by
  exact ⟨rfl, rfl, rfl, rfl⟩

/-- **Anti-Retaliation & Anti-Silence Protection (2023 VELM Art. 4 §§1–3 & Art. 20):**
1. Submitting a good-faith Art. 3 report NEVER constitutes a violation of office
   confidentiality (`Art. 4 §1`).
2. Prejudice, retaliation, or discrimination against a reporter is prohibited and may
   itself constitute Art. 1 §1 b) cover-up (`Art. 4 §2`).
3. No silence obligation may be imposed on complainants or witnesses regarding the
   contents of their report (`Art. 4 §3`), without prejudice to civil reporting laws (`Art. 20`). -/
def velmReportViolatesOfficeConfidentiality : Bool := false
def velmSilenceOrderPermittedOnComplainantOrWitness : Bool := false
def velmRetaliationCanConstituteCoverUp (retaliatoryActByArt6Subject : Bool) : Bool :=
  retaliatoryActByArt6Subject

theorem velm_art4_reporter_protections_verified :
    velmReportViolatesOfficeConfidentiality = false ∧
    velmSilenceOrderPermittedOnComplainantOrWitness = false ∧
    velmRetaliationCanConstituteCoverUp true = true := by
  decide

-- =============================================================================
-- SECTION 3: TITLE II INVESTIGATOR RECUSAL, DICASTERY ROUTING & TIMELINES
-- 2023 VELM Arts. 7–19 (× 2022 Praedicate Evangelium)
-- =============================================================================

/-- All seven competent Dicasteries enumerated in **2023 VELM Art. 7 §1** (aligned with
2022 *Praedicate Evangelium*), plus the Secretariat of State for Papal Legates (`Art. 8 §3`). -/
inductive VelmCompetentDicastery where
  | ddf                  -- Delicts reserved to DDF by norms in force (SST Arts. 2–6)
  | easternChurches      -- Eastern Catholic Churches (Art. 7 §1, Art. 9 §§3–5)
  | bishops              -- Latin Bishops in ordinary territories
  | evangelization       -- Bishops in mission territories (PE Art. 53)
  | clergy               -- Clerical associations / Personal Prelatures (Art. 6 c)–d))
  | consecratedLife      -- Supreme Moderators of ICV / SAL / monasteries sui iuris (Art. 6 e), Art. 10)
  | laityFamilyLife      -- NEW 2023: Lay Moderators of international associations (Art. 6 f))
  | secretariatOfState   -- Papal Legates (Art. 8 §3)
  deriving DecidableEq, Repr

/-- Maps core VELM Dicasteries directly into `SpecialLawsAndParticular.CuriaDicastery`
(confirming structural interoperability with our 2022 *Praedicate Evangelium* formalization). -/
def toPECuriaDicastery : VelmCompetentDicastery → Option CuriaDicastery
  | .ddf             => some .ddf
  | .bishops         => some .bishops
  | .clergy          => some .clergy
  | .consecratedLife => some .consecratedLife
  | _                => none

/-- Authority charged with receiving and conducting a Title II VELM investigation
(**2023 VELM Arts. 8–10, 12–13**). -/
inductive VelmInvestigatingAuthority where
  | metropolitanOfProvince       -- Art. 8 §1
  | seniorSuffraganByPromotion   -- Art. 8 §2 (accused is Metropolitan OR Metropolitan See vacant)
  | patriarchOrMajorArchbishop   -- Art. 9 §§1–2 (Eastern Bishop/Metropolitan inside territory)
  | easternMetropolitanSuiIuris  -- Art. 9 §1 (Metropolitan Church sui iuris inside territory)
  | dicasteryAppointedPerson     -- Art. 12 §1 / Art. 13 §6 (recusal for conflict of interest)
  | holySeeDirectDicastery       -- Art. 8 §2 (immediately subject), Art. 9 §§4–5 (Eastern diaspora/Patriarch), Art. 10 (Rome/suburbicarian Supreme Moderators)
  | secretariatOfStateDirect     -- Art. 8 §3 (Papal Legate)
  | localOrdinaryTitleI          -- Art. 2 §3 / Art. 3 §1 (non-Art. 6 ordinary cleric/religious)
  deriving DecidableEq, Repr

/-- Complete jurisdictional context for routing a Title II report under **2023 VELM Arts. 7–13**. -/
structure VelmRoutingContext where
  subjectRole : VelmSubjectRole
  isEasternChurch : Bool := false
  isPatriarchalOrMajorArchiepiscopal : Bool := false
  insideOwnChurchTerritory : Bool := true
  metropolitanSeeVacant : Bool := false
  immediatelySubjectToHolySee : Bool := false
  inRomeOrSuburbicarianDiocese : Bool := false
  inMissionTerritory : Bool := false
  isDDFReservedDelict : Bool := false
  metropolitanHasConflictOfInterest : Bool := false
  deriving DecidableEq, Repr

/-- Deterministic investigator routing under **2023 VELM Arts. 8, 9, 10, 12 & 13 §6**. -/
def routeVelmInvestigator (ctx : VelmRoutingContext) : VelmInvestigatingAuthority :=
  match ctx.subjectRole with
  | .ordinaryClericOrReligious => .localOrdinaryTitleI
  | .papalLegate => .secretariatOfStateDirect
  | .patriarchOrMajorArchbishop => .holySeeDirectDicastery
  | .supremeModeratorConsecrated =>
      if ctx.inRomeOrSuburbicarianDiocese then .holySeeDirectDicastery
      else if ctx.metropolitanHasConflictOfInterest then .dicasteryAppointedPerson
      else if ctx.metropolitanSeeVacant then .seniorSuffraganByPromotion
      else .metropolitanOfProvince
  | _ =>
      if ctx.isEasternChurch then
        if !ctx.insideOwnChurchTerritory then
          .holySeeDirectDicastery -- Art. 9 §4: diaspora Bishop/Metropolitan -> Dicastery for Eastern Churches
        else if ctx.isPatriarchalOrMajorArchiepiscopal then
          .patriarchOrMajorArchbishop -- Art. 9 §§1–2
        else if ctx.subjectRole = .metropolitanArchbishop then
          .holySeeDirectDicastery -- Art. 9 §5: Metropolitan of a Church sui iuris -> Dicastery for Eastern Churches
        else
          .easternMetropolitanSuiIuris -- Art. 9 §1
      else
        -- Latin Church (Art. 8 §§1–2 & Art. 13 §6)
        if ctx.immediatelySubjectToHolySee then
          .holySeeDirectDicastery
        else if ctx.metropolitanHasConflictOfInterest then
          .dicasteryAppointedPerson
        else if ctx.subjectRole = .metropolitanArchbishop || ctx.metropolitanSeeVacant then
          .seniorSuffraganByPromotion
        else
          .metropolitanOfProvince

/-- Deterministic Dicastery routing under **2023 VELM Art. 7 §1 & Art. 8 §3**. -/
def routeVelmDicastery (ctx : VelmRoutingContext) : VelmCompetentDicastery :=
  match ctx.subjectRole with
  | .papalLegate => .secretariatOfState
  | _ =>
      if ctx.isDDFReservedDelict then .ddf
      else if ctx.isEasternChurch then .easternChurches
      else
        match ctx.subjectRole with
        | .layModeratorInternationalAssoc => .laityFamilyLife
        | .supremeModeratorConsecrated => .consecratedLife
        | .prelatePersonalPrelature | .leaderPublicClericalAssocIncardination => .clergy
        | _ => if ctx.inMissionTerritory then .evangelization else .bishops

/-- **Metropolitan Recusal Determinacy Theorem (2023 VELM Art. 8 §2):**
Whenever a Latin report concerns the Metropolitan Archbishop himself OR the Metropolitan
See is vacant (and the circumscription is not immediately subject to the Holy See, nor
reassigned for conflict under Art. 13 §6), investigation routes deterministically to the
**senior suffragan Bishop by promotion**—never to the accused Metropolitan. -/
theorem velm_art8_metropolitan_accused_routes_to_senior_suffragan :
    routeVelmInvestigator { subjectRole := .metropolitanArchbishop } = .seniorSuffraganByPromotion ∧
    routeVelmInvestigator { subjectRole := .diocesanOrEparchialBishop, metropolitanSeeVacant := true } =
      .seniorSuffraganByPromotion ∧
    routeVelmInvestigator { subjectRole := .diocesanOrEparchialBishop } = .metropolitanOfProvince := by
  decide

/-- **Papal Legate & New 2023 Art. 10 Supreme Moderator Routing Theorem:**
- Reports concerning a Papal Legate route directly to the Secretariat of State (`Art. 8 §3`).
- Reports concerning a Supreme Moderator of a pontifical-right institute in Rome or a
  suburbicarian diocese route directly to the competent Dicastery (`2023 Art. 10`). -/
theorem velm_art8_3_and_art10_direct_routing :
    routeVelmInvestigator { subjectRole := .papalLegate } = .secretariatOfStateDirect ∧
    routeVelmDicastery { subjectRole := .papalLegate } = .secretariatOfState ∧
    routeVelmInvestigator { subjectRole := .supremeModeratorConsecrated, inRomeOrSuburbicarianDiocese := true } =
      .holySeeDirectDicastery ∧
    routeVelmDicastery { subjectRole := .supremeModeratorConsecrated } = .consecratedLife := by
  decide

/-- **Eastern Catholic Routing Theorem (2023 VELM Art. 9 §§1–5):**
- An Eastern Bishop inside patriarchal territory routes to the Patriarch + Dicastery for
  the Eastern Churches (`Art. 9 §§1, 3`).
- An Eastern Bishop in the diaspora (`insideOwnChurchTerritory = false`) or a Patriarch
  routes directly to the Dicastery for the Eastern Churches (`Art. 9 §§4–5`). -/
theorem velm_art9_eastern_patriarchal_and_diaspora_routing :
    routeVelmInvestigator { subjectRole := .diocesanOrEparchialBishop, isEasternChurch := true,
                            isPatriarchalOrMajorArchiepiscopal := true, insideOwnChurchTerritory := true } =
      .patriarchOrMajorArchbishop ∧
    routeVelmInvestigator { subjectRole := .diocesanOrEparchialBishop, isEasternChurch := true,
                            isPatriarchalOrMajorArchiepiscopal := true, insideOwnChurchTerritory := false } =
      .holySeeDirectDicastery ∧
    routeVelmInvestigator { subjectRole := .patriarchOrMajorArchbishop, isEasternChurch := true } =
      .holySeeDirectDicastery ∧
    routeVelmDicastery { subjectRole := .patriarchOrMajorArchbishop, isEasternChurch := true } =
      .easternChurches := by
  decide

/-- **2023 Art. 6 f) & Art. 7 §1 Lay Moderator Dicastery Routing Theorem:**
A report against a lay moderator of an international association of the faithful routes
to the **Dicastery for the Laity, the Family and Life** (unless a DDF-reserved delict is
involved), and conflict-of-interest recusal under **Art. 13 §6** transfers investigation
to a Dicastery-appointed investigator (`Art. 12 §1`). -/
theorem velm_2023_lay_moderator_and_conflict_recusal :
    routeVelmDicastery { subjectRole := .layModeratorInternationalAssoc } = .laityFamilyLife ∧
    routeVelmInvestigator { subjectRole := .diocesanOrEparchialBishop,
                            metropolitanHasConflictOfInterest := true } =
      .dicasteryAppointedPerson := by
  decide

/-- **Statutory Timelines & 2019→2023 Procedural Reform (`Arts. 11 §2, 13 §§7, 9, 14 §1, 15 §§1–2`):**
- **30 days** (`intra triginta dies`, `2023 Art. 11 §2`): Dicastery instruction deadline.
- **Investigation duration (`2023 Art. 15 §1` vs. `2019 Art. 14 §1`):** 2019 imposed a
  fixed 90-day statutory deadline (and 30-day periodic updates under `2019 Art. 12 §9`);
  2023 permanent `Art. 15 §1` & `Art. 13 §9` tie both the completion deadline and periodic
  status-report cadence directly to the Dicastery's Art. 11 §2 instructions (defaulting
  to 90 / 30 days when instructed, extendable for just reasons under `Art. 15 §2`). -/
def dicasteryInstructionDeadlineDays : Nat := 30

def investigationTimely (ed : VelmEdition) (elapsedDays instructedLimitDays : Nat)
    (extensionGrantedByDicastery : Bool) : Bool :=
  if extensionGrantedByDicastery then true
  else
    match ed with
    | .adExperimentum2019 => decide (elapsedDays ≤ 90)
    | .permanent2023      => decide (elapsedDays ≤ instructedLimitDays)

/-- Presumption of innocence (`2023 Art. 13 §7`, `Art. 5 §2`) and qualified lay cooperation
(`2023 Art. 14 §1` citing `CIC c. 228` and `CCEO c. 408`) are guaranteed unconditionally
throughout every Title II investigation. -/
def presumptionOfInnocenceAppliesDuringInvestigation : Bool := true
def qualifiedLayCooperationPermittedArt14 : Bool := true

theorem velm_timelines_and_art13_art14_safeguards :
    dicasteryInstructionDeadlineDays = 30 ∧
    investigationTimely .adExperimentum2019 90 120 false = true ∧
    investigationTimely .adExperimentum2019 100 120 false = false ∧
    investigationTimely .permanent2023 100 120 false = true ∧
    investigationTimely .permanent2023 150 90 true = true ∧
    presumptionOfInnocenceAppliesDuringInvestigation = true ∧
    qualifiedLayCooperationPermittedArt14 = true := by
  decide

-- =============================================================================
-- SECTION 4: FOUR-INSTRUMENT CROSS-STATUTE COLLISION ANALYSIS
-- 2023 VELM × 2021 SST × 2021 CIC Book VI × 2023 CCEO Vocare Peccatores
-- =============================================================================

/-- Coverage under **2023 VELM Art. 1 §1 a) `**` + §2 b)** (sexual delict reporting and
investigation): covers minors `< 18`, habitual total lack of reason, habitual imperfect
use of reason, AND situational/physical `vulnerable adults` (*adultus vulnerabilis*). -/
def coveredByVelm2023Abuse : VictimVulnerabilityClass → Bool
  | .unimpairedAdult => false
  | _                => true

/-- Coverage under **2021 SST Art. 6 §1** (DDF-reserved *gravior delict* for clerics):
covers minors `< 18` and persons who *habitually* have an imperfect use of reason—OMITS
situational or physically infirm vulnerable adults who retain unimpaired habitual reason. -/
def coveredBySST2021Art6 (actorIsCleric : Bool) (v : VictimVulnerabilityClass) : Bool :=
  if !actorIsCleric then false
  else
    match v with
    | .minorUnder18 | .habitualTotalLackOfReason | .habitualImperfectUseOfReason => true
    | .situationalOrPhysicalVulnerableAdult | .unimpairedAdult => false

/-- Literal statutory coverage under **2021 CIC c. 1398 §1 n. 3°** (pornographic images —
`personarum quae habitualiter usum imperfectum rationis habent`, without an equal-protection
catch-all in n. 3°). -/
def coveredByCIC2021c1398s1n3 : VictimVulnerabilityClass → Bool
  | .minorUnder18 | .habitualTotalLackOfReason | .habitualImperfectUseOfReason => true
  | .situationalOrPhysicalVulnerableAdult | .unimpairedAdult => false

/-- Literal statutory coverage under **2023 CCEO c. 1453 §5 n. 3°** (*Vocare peccatores*
Art. 16: `personarum quae habitualiter usum rationis carent`, requiring total lack of
reason and omitting any `vel cui ius parem tutelam agnoscit` catch-all in n. 3°). -/
def coveredByCCEO2023c1453s5n3 : VictimVulnerabilityClass → Bool
  | .minorUnder18 | .habitualTotalLackOfReason => true
  | .habitualImperfectUseOfReason
  | .situationalOrPhysicalVulnerableAdult
  | .unimpairedAdult => false

/-- **Collision A — 3-Way Vulnerable-Adult Statutory Coverage Fragmentation Theorem:**
1. A situational or physically infirm vulnerable adult (retaining unimpaired habitual use
   of reason) IS covered by **2023 VELM Art. 1 §2 b)** mandatory reporting and investigation,
   yet falls OUTSIDE **2021 SST Art. 6**, **2021 CIC c. 1398 §1 n. 3°**, and **2023 CCEO
   c. 1453 §5 n. 3°**!
2. An adult who habitually has an *imperfect* (non-absent) use of reason IS covered by
   **2023 VELM**, **2021 SST Art. 6**, and **2021 CIC c. 1398 §1 n. 3°**, yet falls OUTSIDE
   literal **2023 CCEO c. 1453 §5 n. 3°**! -/
theorem three_way_vulnerable_adult_coverage_divergence :
    (coveredByVelm2023Abuse .situationalOrPhysicalVulnerableAdult = true ∧
     coveredBySST2021Art6 true .situationalOrPhysicalVulnerableAdult = false ∧
     coveredByCIC2021c1398s1n3 .situationalOrPhysicalVulnerableAdult = false ∧
     coveredByCCEO2023c1453s5n3 .situationalOrPhysicalVulnerableAdult = false) ∧
    (coveredByVelm2023Abuse .habitualImperfectUseOfReason = true ∧
     coveredBySST2021Art6 true .habitualImperfectUseOfReason = true ∧
     coveredByCIC2021c1398s1n3 .habitualImperfectUseOfReason = true ∧
     coveredByCCEO2023c1453s5n3 .habitualImperfectUseOfReason = false) := by
  decide

/-- **Universal Monotonic Inclusion Hierarchy Across All 4 Papal Instruments:**
For EVERY `v : VictimVulnerabilityClass` (with clerical actor), literal coverage forms a
strictly nested chain:
`2023 CCEO c. 1453 §5 n. 3°  ⊆  2021 SST Art. 6 = 2021 CIC c. 1398 §1 n. 3°  ⊆  2023 VELM Art. 1 §2 b)`. -/
theorem four_instrument_strict_inclusion_hierarchy (v : VictimVulnerabilityClass) :
    (coveredByCCEO2023c1453s5n3 v = true → coveredByCIC2021c1398s1n3 v = true) ∧
    (coveredByCIC2021c1398s1n3 v = true ↔ coveredBySST2021Art6 true v = true) ∧
    (coveredBySST2021Art6 true v = true → coveredByVelm2023Abuse v = true) := by
  cases v <;> simp [coveredByCCEO2023c1453s5n3, coveredByCIC2021c1398s1n3,
    coveredBySST2021Art6, coveredByVelm2023Abuse]

/-- Evaluates whether a **lay moderator of an international association** (`2023 VELM
Art. 6 f)`) substantiated for abusing a minor is eligible for clerical dismissal
(`false` — lay faithful cannot be dismissed from the clerical state!), and whether the
penal action under **2021 CIC c. 1398 §2 (c. 1362 §1 n. 2°)** and **2023 CCEO c. 1453 §7
(c. 1152 §2 n. 2°)** has already prescribed (7 years running from delict date, NOT 20
years from victim age 18 because SST Art. 6 & Art. 8 §2 apply only to clerics!). -/
def canImposeClericalDismissal (r : VelmSubjectRole) : Bool :=
  isClericalRole r

def layModeratorMinorAbusePrescribed (victimAgeAtDelict victimAgeAtReport : Nat) : Bool :=
  decide (victimAgeAtReport ≥ victimAgeAtDelict + 7)

/-- **Collision B — 2023 VELM Art. 6 f) Lay Moderator Accountability & Prescription Gap
(Bridged Directly to `SpecialLawsAndParticular.evaluateSSTPrescription`):**
A lay moderator of an international association (newly brought under Title II in 2023
VELM Art. 6 f)) who abuses an 8-year-old minor:
1. IS subject to Title II VELM investigation (`isTitleIISubject = true`), routing to the
   Dicastery for the Laity, the Family and Life;
2. CANNOT receive clerical dismissal (`canImposeClericalDismissal = false`);
3. Falls OUTSIDE `2021 SST Art. 6` (`coveredBySST2021Art6 false .minorUnder18 = false`);
4. Sees the canonical penal action under BOTH `CIC c. 1398 §2` and `CCEO c. 1453 §7`
   expire at **victim age 15** (before legal adulthood `15 < 18`!), whereas an identical
   offense committed in the exact same year (`2018`, victim born `2010`) by a cleric
   remains `.activeWithinWindow` under `SpecialLawsAndParticular.evaluateSSTPrescription`
   at report year `2025` (victim age 15) and all the way to victim age 38 (`2048`)! -/
theorem velm_2023_lay_moderator_accountability_and_prescription_gap :
    let clericSSTCtx : SSTPrescriptionContext :=
      { delict := .sixthCmdOffenseWithMinorOrVulnerable
        offenseEndYear := 2018
        minorVictimBirthYear := some 2010
        currentYear := 2025 }
    isTitleIISubject .permanent2023 .layModeratorInternationalAssoc = true ∧
    routeVelmDicastery { subjectRole := .layModeratorInternationalAssoc } = .laityFamilyLife ∧
    canImposeClericalDismissal .layModeratorInternationalAssoc = false ∧
    coveredBySST2021Art6 (isClericalRole .layModeratorInternationalAssoc) .minorUnder18 = false ∧
    15 < 18 ∧
    layModeratorMinorAbusePrescribed 8 15 = true ∧
    evaluateSSTPrescription clericSSTCtx = .activeWithinWindow := by
  decide

/-- **Universal Pre-Adulthood Prescription Gap for 2023 Art. 6 f) Lay Moderators:**
For every child aged 10 or younger (`victimAge ≤ 10`) abused by a lay moderator of an
international association, the 7-year delict-date prescription under `CIC c. 1398 §2` /
`CCEO c. 1453 §7` expires strictly before victim age 18, while the identical delict by a
cleric remains `.activeWithinWindow` under `SST Art. 8 §2`. -/
theorem lay_moderator_minor_abuse_expires_before_adulthood_while_cleric_active
    (birthYear victimAgeAtDelict : Nat) (hYoung : victimAgeAtDelict ≤ 10) :
    let reportAge := victimAgeAtDelict + 7
    let clericCtx : SSTPrescriptionContext :=
      { delict := .sixthCmdOffenseWithMinorOrVulnerable
        offenseEndYear := birthYear + victimAgeAtDelict
        minorVictimBirthYear := some birthYear
        currentYear := birthYear + reportAge }
    reportAge < 18 ∧
    layModeratorMinorAbusePrescribed victimAgeAtDelict reportAge = true ∧
    evaluateSSTPrescription clericCtx = .activeWithinWindow := by
  refine ⟨by omega, by simp [layModeratorMinorAbusePrescribed], ?_⟩
  apply sst_art8_minor_abuse_active_before_victim_age_38 _ birthYear rfl rfl
  dsimp only
  omega

end CanonLaw.VosEstisLuxMundi
