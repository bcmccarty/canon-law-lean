import CanonLaw.Basic

/-!
# Surrounding Universal Corpus & Parameterized Particular Law (`CanonLaw.SpecialLawsAndParticular`)

Formalization of three pillars surrounding and parameterizing the 1983 Code of Canon Law:

1. ***Sacramentorum Sanctitatis Tutela* (2021 Revised *Normae de Gravioribus Delictis*,
   *Rescriptum ex Audientia* of Oct 11, 2021; effective Dec 8, 2021 — SST):**
   - All 5 substantive categories of *delicta graviora* (SST Arts. 2–6):
     * **Art. 2** (Faith: apostasy, heresy, schism — Ordinary competent in 1st instance &
       for external-forum remission of *latae sententiae* excommunication, with right of
       appeal/recourse to the DDF)
     * **Art. 3** (Eucharist: sacrilegious desecration/retention, non-priest simulation,
       concelebration with ministers lacking apostolic succession, sacrilegious consecration)
     * **Art. 4** (Penance: absolution of accomplice, attempted absolution / prohibited
       hearing of confession, solicitation, direct/indirect violation of sacramental seal,
       technical recording/divulging of confession)
     * **Art. 5** (Holy Orders: attempted sacred ordination of a woman)
     * **Art. 6** (Morals: clerical 6th-commandment offense with minor < 18 or habitual
       imperfect use of reason — where ignorance/error of age NEVER excuses or mitigates! —
       and clerical acquisition/possession/exhibition/distribution of CSAM of minors < 18)
   - **Art. 1 §2**: Prior mandate of the Roman Pontiff required for DDF to judge Cardinals,
     Patriarchs, Apostolic Legates, or Bishops.
   - **Art. 8 §§1–3**: 20-year prescription (running from minor's 18th birthday for Art. 6 n. 1°)
     + DDF right to derogate from prescription in individual cases.
   - **Arts. 16–20 & Art. 26** (updating 2010 Arts. 19–21): Judicial penal trial vs.
     extrajudicial decree (**Art. 19 §2**: with prior DDF mandate, perpetual expiatory penalties
     MAY be imposed extrajudicially — an express exception to general CIC c. 1342 §2!) vs.
     direct referral to the Roman Pontiff (**Art. 26**: manifestly evident dismissal +
     celibacy dispensation, preserving the accused's right of defense!).

2. ***Praedicate Evangelium* (2022 Apostolic Constitution on the Roman Curia,
   promulgated Mar 19, 2022; effective Jun 5, 2022 — PE):**
   - Competence routing across 9 core curial institutions (PE Arts. 76, 88, 105, 113, 121,
     176, 190, 197, 200): DDF, Divine Worship, Bishops, Clergy, Consecrated Life,
     Legislative Texts (authentic interpretation approved *in forma specifica* by the Pope),
     Apostolic Penitentiary (internal forum & indulgences), Apostolic Signatura
     (contentious-administrative legality recourse), and Roman Rota (marriage nullity
     appeals, *super rato*, ordination nullity).
   - **PE Principle II.5 & Art. 15 Governance Reform**: Any member of the faithful — including
     lay men and lay women — may preside over or serve as a member of a Roman Curia Dicastery
     exercising vicarious governance power by papal canonical mission, contrasted against
     diocesan offices strictly reserved to priests under CIC Book II (c. 478 §1 Vicar General,
     c. 521 §1 Pastor, c. 378 §1 Diocesan Bishop).

3. **Parameterized Particular Law (`ParticularLawProfile`: Universal Baseline vs. USCCB):**
   - **Holy Days of Obligation (CIC c. 1246 §§1–2 + 1991 USCCB Complementary Norm + Jan 23,
     2025 Dicastery for Divine Worship Note `Prot. n. 51/25`):** All 10 universal feasts vs.
     USCCB's 6 feasts with Saturday/Monday abrogation for Jan 1, Aug 15, and Nov 1 ONLY —
     proving Dec 8 (Immaculate Conception) and Dec 25 (Nativity) NEVER lose obligation on
     Saturday or Monday when celebrated on their proper date, while in an occasional
     liturgical transfer (e.g., Dec 8 falling on the 2nd Sunday of Advent and transferred to
     Monday Dec 9), the Mass obligation does NOT transfer to the *day ad quem* per the
     Jan 23, 2025 DDW Note `Prot. n. 51/25` (superseding the Sept 4, 2024 DLT letter).
   - **Friday Penance (CIC cc. 1250–1253 + USCCB Complementary Norm / 1966 Pastoral Statement):**
     Universal year-round Friday meat abstinence (except solemnities) vs. USCCB permitting
     substitute penance/charity on non-Lenten Fridays while keeping Lenten Friday meat
     abstinence strictly mandatory.
   - **Alienation Thresholds (CIC c. 1292 §§1–2 + USCCB 2010 Complementary Norms):**
     Population-tiered diocesan limits (`$750k/$7.5M` for Catholic pop ≥ 500,000 vs.
     `$250k/$3.5M` for < 500,000; subordinate public juridic persons `max $25k (10% income)` /
     `$3.5M`), proving how the same asset value triggers Holy See permission in one diocese
     and local diocesan competence in another, while ex-voto/precious items always require
     Holy See permission universally (c. 1292 §2).
-/

namespace CanonLaw.SpecialLawsAndParticular

open CanonLaw

/-! ## Section 1: *Sacramentorum Sanctitatis Tutela* (2021 Revised *Normae de Gravioribus Delictis*) -/

/-- Substantive categories of *delicta graviora* under 2021 revised *Sacramentorum
Sanctitatis Tutela* (Arts. 2–6). -/
inductive SSTCategory where
  /-- SST Art. 2: Delicts against the Faith. -/
  | againstFaith_Art2
  /-- SST Art. 3: Delicts against the Most Holy Eucharist. -/
  | againstEucharist_Art3
  /-- SST Art. 4: Delicts against the Sacrament of Penance. -/
  | againstPenance_Art4
  /-- SST Art. 5: Delict against Holy Orders. -/
  | againstHolyOrders_Art5
  /-- SST Art. 6: Delicts against Morals (minors / vulnerable persons / CSAM). -/
  | againstMorals_Art6
  deriving DecidableEq, Repr, BEq

/-- Concrete *delicta graviora* enumerated across Arts. 2–6 of 2021 revised SST. -/
inductive GraviorDelict where
  -- Art. 2 (Against the Faith)
  | apostasyHeresyOrSchism
  -- Art. 3 (Against the Most Holy Eucharist)
  | sacrilegiousDesecrationOfSpecies
  | simulatedCelebrationOfEucharist
  | prohibitedConcelebrationWithNonCatholics
  | sacrilegiousConsecrationOfSpecies
  -- Art. 4 (Against the Sacrament of Penance)
  | absolutionOfAccomplice
  | attemptedAbsolutionOrProhibitedConfession
  | solicitationInConfession
  | directViolationOfSacramentalSeal
  | indirectViolationOfSacramentalSeal
  | technicalRecordingOrDivulgingOfConfession
  -- Art. 5 (Against Holy Orders)
  | attemptedOrdinationOfWoman
  -- Art. 6 (Against Morals)
  | sixthCmdOffenseWithMinorOrVulnerable
  | clericalCSAMOfMinorsUnder18
  deriving DecidableEq, Repr, BEq

namespace GraviorDelict

/-- SST article category of each *gravior delict*. -/
def category : GraviorDelict → SSTCategory
  | .apostasyHeresyOrSchism => .againstFaith_Art2
  | .sacrilegiousDesecrationOfSpecies => .againstEucharist_Art3
  | .simulatedCelebrationOfEucharist => .againstEucharist_Art3
  | .prohibitedConcelebrationWithNonCatholics => .againstEucharist_Art3
  | .sacrilegiousConsecrationOfSpecies => .againstEucharist_Art3
  | .absolutionOfAccomplice => .againstPenance_Art4
  | .attemptedAbsolutionOrProhibitedConfession => .againstPenance_Art4
  | .solicitationInConfession => .againstPenance_Art4
  | .directViolationOfSacramentalSeal => .againstPenance_Art4
  | .indirectViolationOfSacramentalSeal => .againstPenance_Art4
  | .technicalRecordingOrDivulgingOfConfession => .againstPenance_Art4
  | .attemptedOrdinationOfWoman => .againstHolyOrders_Art5
  | .sixthCmdOffenseWithMinorOrVulnerable => .againstMorals_Art6
  | .clericalCSAMOfMinorsUnder18 => .againstMorals_Art6

/-- Exact 2021 SST article number (Arts. 2–6). -/
def sstArticleNumber (d : GraviorDelict) : Nat :=
  match d.category with
  | .againstFaith_Art2 => 2
  | .againstEucharist_Art3 => 3
  | .againstPenance_Art4 => 4
  | .againstHolyOrders_Art5 => 5
  | .againstMorals_Art6 => 6

/-- Under **SST Art. 2 §§2–3**, for delicts against the Faith (apostasy, heresy, schism),
the Diocesan Bishop / Ordinary is competent in the FIRST INSTANCE (both to try/decree and
to remit the *latae sententiae* excommunication in the external forum), with right of
appeal or recourse to the DDF. All Arts. 3–6 delicts are reserved to the DDF in first
instance (SST Art. 1 §1, Arts. 3–6). -/
def localOrdinaryCompetentInFirstInstance (d : GraviorDelict) : Bool :=
  decide (d.category = .againstFaith_Art2)

/-- Under **SST Art. 6 n. 1°**, ignorance or error on the part of the cleric regarding the
age of the minor does NOT constitute an extenuating or exempting circumstance! -/
def ignoranceOfVictimAgeExcusesOrMitigates (d : GraviorDelict) : Bool :=
  decide (d ≠ .sixthCmdOffenseWithMinorOrVulnerable)

end GraviorDelict

/-- Ecclesiastical rank of the accused for **SST Art. 1 §2** / **PE Art. 76** papal-mandate
competence check. -/
inductive AccusedRank where
  | layOrSimpleCleric
  | bishopOrApostolicLegate
  | patriarchOrCardinal
  deriving DecidableEq, Repr, BEq

/-- Under **SST Art. 1 §2** (and **PE Art. 76**), the DDF may judge Cardinals, Patriarchs,
Legates of the Apostolic See, and Bishops ONLY with a prior mandate of the Roman Pontiff. -/
def ddfCanJudgeAccused (rank : AccusedRank) (hasPapalMandate : Bool) : Bool :=
  match rank with
  | .layOrSimpleCleric => true
  | .bishopOrApostolicLegate => hasPapalMandate
  | .patriarchOrCardinal => hasPapalMandate

/-- Context for evaluating SST **Art. 8 §§1–3** prescription of criminal action. -/
structure SSTPrescriptionContext where
  delict : GraviorDelict
  /-- Year the delict was committed (or ceased if habitual/enduring, Art. 8 §2 / c. 1362 §2). -/
  offenseEndYear : Nat
  /-- For Art. 6 n. 1° (minor victim), the victim's birth year: prescription begins ONLY on
  the day the minor reaches age 18 (`birthYear + 18`, SST Art. 8 §2). -/
  minorVictimBirthYear : Option Nat := none
  /-- Current year of evaluation. -/
  currentYear : Nat
  /-- SST Art. 8 §3: Whether the DDF has exercised its right to derogate from prescription
  in this individual case. -/
  ddfDerogatedPrescription : Bool := false
  deriving DecidableEq, Repr, BEq

/-- Prescription outcome under 2021 SST Art. 8 §§1–3. -/
inductive SSTPrescriptionStatus where
  /-- Within the 20-year statutory window (Art. 8 §§1–2). -/
  | activeWithinWindow
  /-- Beyond 20 years, but kept open by DDF individual derogation (Art. 8 §3). -/
  | activeByDDFDerogation
  /-- Extinguished by 20-year prescription absent DDF derogation (Art. 8 §1). -/
  | prescribed
  deriving DecidableEq, Repr, BEq

/-- Clock start year under **SST Art. 8 §2**: for Art. 6 n. 1° minor abuse, runs from the
day the minor reaches age 18 (`max offenseEndYear (birthYear + 18)`); otherwise from
`offenseEndYear`. -/
def sstPrescriptionStartYear (ctx : SSTPrescriptionContext) : Nat :=
  match ctx.delict, ctx.minorVictimBirthYear with
  | .sixthCmdOffenseWithMinorOrVulnerable, some b => max ctx.offenseEndYear (b + 18)
  | _, _ => ctx.offenseEndYear

/-- Evaluates **SST Art. 8 §§1–3** prescription (20-year window + Art. 8 §3 DDF derogation). -/
def evaluateSSTPrescription (ctx : SSTPrescriptionContext) : SSTPrescriptionStatus :=
  if ctx.currentYear < sstPrescriptionStartYear ctx + 20 then
    .activeWithinWindow
  else if ctx.ddfDerogatedPrescription then
    .activeByDDFDerogation
  else
    .prescribed

/-- Procedural tracks for adjudicating a *gravior delict* under 2021 SST Arts. 16–20 & 26
(corresponding to 2010 SST Arts. 19–21). -/
inductive SSTProceduralTrack where
  /-- Ordinary judicial penal trial before DDF or delegated tribunal (2021 SST Arts. 16–18). -/
  | judicialPenalTrial
  /-- Extrajudicial penal process by decree under CIC c. 1720 / CCEO c. 1486
  (2021 SST Arts. 19–20). -/
  | extrajudicialDecree
  /-- Direct referral to the decision of the Roman Pontiff for dismissal/deposition from
  the clerical state + celibacy dispensation (2021 SST Art. 26; 2010 Art. 21 §2 n. 2°). -/
  | directPapalReferral
  deriving DecidableEq, Repr, BEq

/-- Context for validating an SST procedural track (2021 SST Arts. 16–20, 26). -/
structure SSTProcedureContext where
  delict : GraviorDelict
  track : SSTProceduralTrack
  /-- Whether a perpetual expiatory penalty (e.g., dismissal from clerical state) is sought. -/
  seeksPerpetualPenalty : Bool
  /-- Whether DDF granted a prior mandate authorizing extrajudicial imposition of perpetual
  penalties (2021 SST Art. 19 §2). -/
  hasDDFMandateForExtrajudicialPerpetual : Bool := false
  /-- Whether commission of the delict is manifestly evident (2021 SST Art. 26). -/
  delictManifestlyEvident : Bool := false
  /-- Whether the accused was granted the opportunity to defend himself (2021 SST Art. 20, Art. 26). -/
  accusedGivenRightOfDefense : Bool := true
  deriving DecidableEq, Repr, BEq

/-- Evaluates whether an SST procedural track is canonically valid under 2021 SST
Arts. 16–20 & Art. 26 (contrasted with general CIC c. 1342 §2, which ordinarily bars
extrajudicial perpetual penalties absent DDF's Art. 19 §2 mandate!). -/
def isValidSSTProcedure (ctx : SSTProcedureContext) : Bool :=
  if !ctx.accusedGivenRightOfDefense then
    false
  else
    match ctx.track with
    | .judicialPenalTrial => true
    | .extrajudicialDecree =>
        !ctx.seeksPerpetualPenalty || ctx.hasDDFMandateForExtrajudicialPerpetual
    | .directPapalReferral =>
        ctx.delictManifestlyEvident

/-- **SST Art. 2 vs. Arts. 3–6 Competence Theorem**:
Diocesan Bishops / Ordinaries are competent in the first instance for Art. 2 delicts
against the Faith (with appeal/recourse to DDF), whereas ALL Arts. 3–6 delicts are
reserved to the DDF in the first instance. -/
theorem sst_art2_local_ordinary_first_instance_iff (d : GraviorDelict) :
    d.localOrdinaryCompetentInFirstInstance = true ↔ d = .apostasyHeresyOrSchism := by
  cases d <;> simp [GraviorDelict.localOrdinaryCompetentInFirstInstance, GraviorDelict.category]

/-- **SST Art. 1 §2 Papal Mandate Theorem**:
The DDF cannot judge a Bishop, Legate, Patriarch, or Cardinal without a prior papal mandate. -/
theorem sst_art1_high_prelates_require_papal_mandate (rank : AccusedRank)
    (hHigh : rank ≠ .layOrSimpleCleric) :
    ddfCanJudgeAccused rank false = false := by
  cases rank <;> simp [ddfCanJudgeAccused] at hHigh ⊢

/-- **SST Art. 6 n. 1° Strict Age-Ignorance Rule**:
Clerical ignorance or error regarding the minor victim's age NEVER excuses or mitigates
an Art. 6 n. 1° delict. -/
theorem sst_art6_ignorance_of_age_never_excuses :
    GraviorDelict.sixthCmdOffenseWithMinorOrVulnerable.ignoranceOfVictimAgeExcusesOrMitigates = false := rfl

/-- **SST Art. 8 §§1–2 (20-Year Prescription From Victim Age 18)**:
For an Art. 6 n. 1° minor-abuse delict, prescription NEVER expires before the victim's
38th birthday (`currentYear < birthYear + 38`), even without DDF derogation! -/
theorem sst_art8_minor_abuse_active_before_victim_age_38 (ctx : SSTPrescriptionContext) (b : Nat)
    (hDelict : ctx.delict = .sixthCmdOffenseWithMinorOrVulnerable)
    (hBirth : ctx.minorVictimBirthYear = some b)
    (hUnder38 : ctx.currentYear < b + 38) :
    evaluateSSTPrescription ctx = .activeWithinWindow := by
  have hStart : b + 18 ≤ sstPrescriptionStartYear ctx := by
    simp only [sstPrescriptionStartYear, hDelict, hBirth]
    omega
  have hLt : ctx.currentYear < sstPrescriptionStartYear ctx + 20 := by omega
  simp [evaluateSSTPrescription, hLt]

/-- **SST Art. 8 §3 (DDF Derogation Always Keeps Action Active)**:
Whenever the DDF derogates from prescription in an individual reserved case, the action
is NEVER extinguished by prescription regardless of elapsed years. -/
theorem sst_art8_ddf_derogation_never_prescribed (ctx : SSTPrescriptionContext)
    (hDerog : ctx.ddfDerogatedPrescription = true) :
    evaluateSSTPrescription ctx ≠ .prescribed := by
  unfold evaluateSSTPrescription
  split <;> decide

/-- **SST Substantive Completeness (Arts. 2–6)**:
All five substantive categories of 2021 SST (Faith Art. 2, Eucharist Art. 3, Penance Art. 4,
Holy Orders Art. 5, Morals Art. 6) are inhabited in `GraviorDelict`. -/
theorem sst_all_five_categories_inhabited (cat : SSTCategory) :
    ∃ d : GraviorDelict, d.category = cat := by
  cases cat with
  | againstFaith_Art2 => exact ⟨.apostasyHeresyOrSchism, rfl⟩
  | againstEucharist_Art3 => exact ⟨.sacrilegiousDesecrationOfSpecies, rfl⟩
  | againstPenance_Art4 => exact ⟨.absolutionOfAccomplice, rfl⟩
  | againstHolyOrders_Art5 => exact ⟨.attemptedOrdinationOfWoman, rfl⟩
  | againstMorals_Art6 => exact ⟨.sixthCmdOffenseWithMinorOrVulnerable, rfl⟩

/-- **SST Art. 19 §2 (Extrajudicial Perpetual Penalty Requires Prior DDF Mandate)**:
Under 2021 SST Art. 19 §2, imposing a perpetual penalty (such as clerical dismissal) via
extrajudicial decree is valid IF AND ONLY IF the accused has the right of defense AND
the DDF issued a prior mandate (providing a controlled statutory exception to CIC c. 1342 §2!). -/
theorem sst_art19_extrajudicial_perpetual_iff (ctx : SSTProcedureContext)
    (hTrack : ctx.track = .extrajudicialDecree)
    (hPerp : ctx.seeksPerpetualPenalty = true) :
    isValidSSTProcedure ctx = true ↔
      ctx.accusedGivenRightOfDefense = true ∧
      ctx.hasDDFMandateForExtrajudicialPerpetual = true := by
  unfold isValidSSTProcedure
  cases ctx.accusedGivenRightOfDefense <;>
    simp [hTrack, hPerp]

/-- **SST Art. 26 (Direct Papal Referral Requires Both Manifest Evidence & Right of Defense)**:
Even for manifestly evident *graviora delicta* presented directly to the Roman Pontiff for
clerical dismissal, stripping the accused's right of defense invalidates the referral! -/
theorem sst_art26_papal_referral_requires_manifest_and_defense (ctx : SSTProcedureContext)
    (hTrack : ctx.track = .directPapalReferral) :
    isValidSSTProcedure ctx = true ↔
      ctx.accusedGivenRightOfDefense = true ∧
      ctx.delictManifestlyEvident = true := by
  unfold isValidSSTProcedure
  cases ctx.accusedGivenRightOfDefense <;>
    simp [hTrack]

/-! ## Section 2: *Praedicate Evangelium* (2022 Roman Curia Constitution) -/

/-- Core Roman Curia Dicasteries and Institutions of Justice under **2022 *Praedicate
Evangelium*** (effective June 5, 2022). -/
inductive CuriaDicastery where
  /-- PE Arts. 69–78 (Art. 76 Disciplinary Section): Dicastery for the Doctrine of the Faith. -/
  | ddf
  /-- PE Arts. 88–97: Dicastery for Divine Worship and the Discipline of the Sacraments. -/
  | divineWorship
  /-- PE Arts. 105–112: Dicastery for Bishops. -/
  | bishops
  /-- PE Arts. 113–120: Dicastery for the Clergy. -/
  | clergy
  /-- PE Arts. 121–127: Dicastery for Institutes of Consecrated Life and Societies of Apostolic Life. -/
  | consecratedLife
  /-- PE Arts. 175–182 (Art. 176): Dicastery for Legislative Texts. -/
  | legislativeTexts
  /-- PE Arts. 190–193 (Art. 190): Apostolic Penitentiary (internal forum & indulgences). -/
  | apostolicPenitentiary
  /-- PE Arts. 194–199 (Art. 197): Supreme Tribunal of the Apostolic Signatura. -/
  | apostolicSignatura
  /-- PE Arts. 200–204 (Art. 200): Tribunal of the Roman Rota. -/
  | romanRota
  deriving DecidableEq, Repr, BEq

namespace CuriaDicastery

/-- Primary establishing article in 2022 *Praedicate Evangelium*. -/
def peArticleNumber : CuriaDicastery → Nat
  | .ddf => 76
  | .divineWorship => 88
  | .bishops => 105
  | .clergy => 113
  | .consecratedLife => 121
  | .legislativeTexts => 176
  | .apostolicPenitentiary => 190
  | .apostolicSignatura => 197
  | .romanRota => 200

/-- Returns `true` iff this curial body is one of the three Institutions of Justice
(PE Arts. 189–204: Apostolic Penitentiary, Apostolic Signatura, Roman Rota). -/
def isInstitutionOfJustice : CuriaDicastery → Bool
  | .apostolicPenitentiary => true
  | .apostolicSignatura => true
  | .romanRota => true
  | _ => false

end CuriaDicastery

/-- Canonical matters routed to the Roman Curia under 2022 *Praedicate Evangelium*. -/
inductive CurialMatter where
  /-- *Graviora delicta* (SST Arts. 2–6) or doctrinal fidelity examination (PE Arts. 69, 76). -/
  | gravioraDelictaOrDoctrine
  /-- Liturgical books, liturgical translations, sacramental discipline (PE Art. 88). -/
  | liturgyAndSacramentalDiscipline
  /-- Appointment of Latin diocesan bishops, *ad limina* visits, particular churches (PE Art. 105). -/
  | diocesanBishopAppointmentOrDiocese
  /-- Secular clergy discipline, seminaries, parish/temporal goods governance (PE Art. 113). -/
  | secularClergyOrSeminaries
  /-- Religious institutes, secular institutes, societies of apostolic life (PE Art. 121). -/
  | consecratedLifeOrReligiousDismissal
  /-- Authentic interpretation of universal Church laws (PE Art. 176 — requires papal
  approval *in forma specifica*). -/
  | authenticStatutoryInterpretation
  /-- Internal-forum reserved *latae sententiae* censures, occult impediments, indulgences
  (PE Art. 190). -/
  | internalForumReservedCensureOrIndulgence
  /-- Contentious-administrative recourse alleging violation of law against a Dicastery
  or Secretariat of State decree (PE Art. 197). -/
  | administrativeRecourseLegality
  /-- Marriage nullity appeal (3rd/2nd instance), *super rato et non consummato*, or nullity
  of sacred ordination (PE Art. 200). -/
  | marriageNullityAppealOrSuperRato
  deriving DecidableEq, Repr, BEq

/-- Routes any canonical matter to its exact competent curial institution under
2022 *Praedicate Evangelium*. -/
def routeCurialCase : CurialMatter → CuriaDicastery
  | .gravioraDelictaOrDoctrine => .ddf
  | .liturgyAndSacramentalDiscipline => .divineWorship
  | .diocesanBishopAppointmentOrDiocese => .bishops
  | .secularClergyOrSeminaries => .clergy
  | .consecratedLifeOrReligiousDismissal => .consecratedLife
  | .authenticStatutoryInterpretation => .legislativeTexts
  | .internalForumReservedCensureOrIndulgence => .apostolicPenitentiary
  | .administrativeRecourseLegality => .apostolicSignatura
  | .marriageNullityAppealOrSuperRato => .romanRota

/-- **PE Routing Verification Theorem (Arts. 76, 176, 190, 197, 200)**:
Machine-checked routing of the 5 flagship jurisdictional matters under *Praedicate Evangelium*. -/
theorem pe_core_curial_routing_verified :
    routeCurialCase .gravioraDelictaOrDoctrine = .ddf ∧
    routeCurialCase .authenticStatutoryInterpretation = .legislativeTexts ∧
    routeCurialCase .internalForumReservedCensureOrIndulgence = .apostolicPenitentiary ∧
    routeCurialCase .administrativeRecourseLegality = .apostolicSignatura ∧
    routeCurialCase .marriageNullityAppealOrSuperRato = .romanRota ∧
    (routeCurialCase .internalForumReservedCensureOrIndulgence).isInstitutionOfJustice = true ∧
    (routeCurialCase .administrativeRecourseLegality).isInstitutionOfJustice = true ∧
    (routeCurialCase .marriageNullityAppealOrSuperRato).isInstitutionOfJustice = true := by
  decide

/-- **PE Complete Curial Surjectivity Theorem**:
Every one of the 9 Roman Curia Dicasteries and Institutions of Justice has an explicit
canonical matter routed to it under `routeCurialCase`. -/
theorem pe_all_nine_curial_bodies_reachable (d : CuriaDicastery) :
    ∃ m : CurialMatter, routeCurialCase m = d := by
  cases d with
  | ddf => exact ⟨.gravioraDelictaOrDoctrine, rfl⟩
  | divineWorship => exact ⟨.liturgyAndSacramentalDiscipline, rfl⟩
  | bishops => exact ⟨.diocesanBishopAppointmentOrDiocese, rfl⟩
  | clergy => exact ⟨.secularClergyOrSeminaries, rfl⟩
  | consecratedLife => exact ⟨.consecratedLifeOrReligiousDismissal, rfl⟩
  | legislativeTexts => exact ⟨.authenticStatutoryInterpretation, rfl⟩
  | apostolicPenitentiary => exact ⟨.internalForumReservedCensureOrIndulgence, rfl⟩
  | apostolicSignatura => exact ⟨.administrativeRecourseLegality, rfl⟩
  | romanRota => exact ⟨.marriageNullityAppealOrSuperRato, rfl⟩

/-- **PE Art. 176 (Authentic Interpretation Requires Papal Approval *In Forma Specifica*)**:
An interpretation drafted by the Dicastery for Legislative Texts obtains binding force of
authentic interpretation ONLY when approved *in forma specifica* by the Roman Pontiff. -/
def isBindingAuthenticInterpretation (draftedByDLT : Bool)
    (approvedInFormaSpecificaByPope : Bool) : Bool :=
  draftedByDLT && approvedInFormaSpecificaByPope

theorem pe_art176_authentic_interpretation_requires_papal_approval (drafted : Bool) :
    isBindingAuthenticInterpretation drafted false = false := by
  simp [isBindingAuthenticInterpretation]

/-! ### PE Principle II.5 & Art. 15 Governance Reform vs. CIC Book II Clerical Offices -/

/-- Ecclesiastical governance office compared across 2022 *Praedicate Evangelium* and
1983 CIC Book II. -/
inductive GovernanceOfficeKind where
  /-- Roman Curia Dicastery Prefect / President (PE II.5 — vicarious papal governance;
  any baptized Catholic faithful including lay men & women eligible by papal appointment!). -/
  | romanCuriaDicasteryHead
  /-- Roman Curia Dicastery Member (PE Art. 15 — Cardinals, Bishops, priests, deacons,
  consecrated persons, and lay faithful!). -/
  | romanCuriaDicasteryMember
  /-- Diocesan Vicar General or Episcopal Vicar (CIC c. 478 §1 — MUST be a priest, age ≥ 30!). -/
  | diocesanVicarGeneral_c478
  /-- Parish Pastor (CIC c. 521 §1 — MUST be in the sacred order of the presbyterate!). -/
  | parishPastor_c521
  /-- Diocesan Bishop (CIC c. 378 §1 — MUST be a priest for ≥ 5 years, age ≥ 35!). -/
  | diocesanBishop_c378
  deriving DecidableEq, Repr, BEq

/-- Evaluates eligibility of `p : Person` for `office` given papal/episcopal appointment:
- Under **PE Principle II.5 & Art. 15**, lay Catholic men and women ARE eligible to head
  or serve on a Roman Curia Dicastery (provided papal appointment and use of reason/majority).
- Under **CIC cc. 378 §1, 478 §1, 521 §1**, diocesan offices requiring full care of souls
  or ordinary vicarious episcopal governance strictly require presbyteral/episcopal orders! -/
def eligibleForGovernanceOffice (p : Person) (office : GovernanceOfficeKind)
    (appointedByCompetentAuthority : Bool) : Bool :=
  if !p.isCatholic || !p.hasUseOfReason || !appointedByCompetentAuthority then
    false
  else
    match office with
    | .romanCuriaDicasteryHead => p.isMajor
    | .romanCuriaDicasteryMember => p.isMajor
    | .diocesanVicarGeneral_c478 => p.isPriestOrBishop && decide (30 ≤ p.age)
    | .parishPastor_c521 => p.isPriestOrBishop
    | .diocesanBishop_c378 => p.isPriestOrBishop && decide (35 ≤ p.age)

/-- **PE Principle II.5 & Art. 15 Reform Theorem (Lay Faithful Eligible for Roman Curia Leadership)**:
Any adult baptized Catholic layperson (male OR female!) with use of reason appointed by the
Roman Pontiff is eligible to head or serve as a member of a Roman Curia Dicastery under
2022 *Praedicate Evangelium*, yet remains ineligible for CIC Book II priestly diocesan
offices (Vicar General c. 478 §1, Pastor c. 521 §1, Diocesan Bishop c. 378 §1)! -/
theorem pe_II5_lay_faithful_eligible_for_curia_but_not_diocesan_priestly_offices (p : Person)
    (hCath : p.isCatholic = true)
    (hReason : p.hasUseOfReason = true)
    (hMajor : p.isMajor = true)
    (hLay : p.clericalState = .lay) :
    eligibleForGovernanceOffice p .romanCuriaDicasteryHead true = true ∧
    eligibleForGovernanceOffice p .romanCuriaDicasteryMember true = true ∧
    eligibleForGovernanceOffice p .diocesanVicarGeneral_c478 true = false ∧
    eligibleForGovernanceOffice p .parishPastor_c521 true = false ∧
    eligibleForGovernanceOffice p .diocesanBishop_c378 true = false := by
  have hNotPriest : p.isPriestOrBishop = false := by
    simp [Person.isPriestOrBishop, hLay, ClericalState.isPriestOrBishop]
  simp [eligibleForGovernanceOffice, hCath, hReason, hMajor, hNotPriest]

/-- **PE II.5 Gender Neutrality for Curial Leadership**:
Both lay women (`sex = .female`) and lay men (`sex = .male`) have identical eligibility for
Roman Curia Dicastery leadership under PE Principle II.5 & Art. 15. -/
theorem pe_II5_curial_leadership_sex_invariant (p : Person) (s : Sex) (app : Bool) :
    eligibleForGovernanceOffice { p with sex := s } .romanCuriaDicasteryHead app =
    eligibleForGovernanceOffice p .romanCuriaDicasteryHead app := by
  simp [eligibleForGovernanceOffice, Person.isCatholic, Person.isMajor]

/-! ## Section 3: Parameterized Particular Law (Universal Baseline vs. USCCB) -/

/-- Parameterized particular-law jurisdiction profile contrasting the Universal 1983 CIC
baseline against the United States Conference of Catholic Bishops (USCCB) complementary norms. -/
inductive ParticularLawProfile where
  /-- Universal 1983 CIC baseline (cc. 1246 §1, 1251, 1292). -/
  | universalBaseline
  /-- USCCB complementary norms (1991 c. 1246 §2 Holy Days decree + Jan 23, 2025 DDW Note
  `Prot. n. 51/25`; 1966/1983 c. 1253 Friday Penance norm; 2010 c. 1292 §1 alienation limits).
  `ascensionTransferredToSunday = true` in most U.S. ecclesiastical provinces (including
  Newark since 2022; `false` in the 5 provinces retaining Ascension Thursday: Boston,
  Hartford, New York, Omaha, and Philadelphia). -/
  | usccb (ascensionTransferredToSunday : Bool := true)
  deriving DecidableEq, Repr, BEq

/-! ### 3A. Holy Days of Obligation (CIC c. 1246 §§1–2 + USCCB 1991 + Jan 23, 2025 DDW `Prot. n. 51/25`) -/

/-- All ten universal Holy Days of Obligation enumerated in CIC **c. 1246 §1**. -/
inductive HolyDayFeast where
  | nativity                  -- December 25
  | epiphany                  -- January 6
  | ascension                 -- Ascension of the Lord (40th day of Easter)
  | corpusChristi             -- Most Holy Body and Blood of Christ
  | maryMotherOfGod           -- January 1
  | immaculateConception      -- December 8
  | assumption                -- August 15
  | saintJoseph               -- March 19
  | saintsPeterAndPaul        -- June 29
  | allSaints                 -- November 1
  deriving DecidableEq, Repr, BEq

/-- Day of the week on which a Holy Day of Obligation falls (relevant to the 1991 USCCB
Saturday/Monday precept-abrogation norm). -/
inductive DayOfWeek where
  | sun | mon | tue | wed | thu | fri | sat
  deriving DecidableEq, Repr, BEq

namespace DayOfWeek

def isSaturdayOrMonday : DayOfWeek → Bool
  | .sat => true
  | .mon => true
  | _ => false

end DayOfWeek

/-- Determines whether `feast` falling on `day` carries a binding canonical obligation to
attend Mass under `profile` (CIC c. 1246 §§1–2 + 1991 USCCB Complementary Norm + Jan 23,
2025 Dicastery for Divine Worship Note `Prot. n. 51/25`, superseding the Sept 4, 2024 DLT
letter):
- When `occasionallyTransferred = true` (e.g., Dec 8 falling on the 2nd Sunday of Advent
  and liturgically transferred to Monday Dec 9), the obligation to attend Mass does NOT
  transfer to the *day ad quem* under either universal or USCCB norms (`Prot. n. 51/25`).
- When `occasionallyTransferred = false` (celebrated on its proper calendar date), all 10
  feasts bind universally, while USCCB applies its 6-feast rule with Saturday/Monday
  abrogation strictly limited to Jan 1, Aug 15, and Nov 1 (never Dec 8 or Dec 25). -/
def isHolyDayObligatory (profile : ParticularLawProfile) (feast : HolyDayFeast)
    (day : DayOfWeek) (occasionallyTransferred : Bool := false) : Bool :=
  if occasionallyTransferred then
    false
  else
    match profile with
    | .universalBaseline => true
    | .usccb ascensionToSunday =>
        match feast with
        -- Suppressed as weekday obligation or transferred to Sunday in the U.S.:
        | .epiphany => decide (day = .sun)
        | .corpusChristi => decide (day = .sun)
        | .saintJoseph => false
        | .saintsPeterAndPaul => false
        -- Ascension: Sunday in most U.S. provinces (incl. Newark since 2022); Thursday in 5 provinces:
        | .ascension =>
            if ascensionToSunday then decide (day = .sun) else decide (day = .thu)
        -- 1991 USCCB norm: obligation abrogated when Jan 1, Aug 15, or Nov 1 falls on Sat or Mon:
        | .maryMotherOfGod | .assumption | .allSaints =>
            !day.isSaturdayOrMonday
        -- Dec 8 (Immaculate Conception) & Dec 25 (Nativity): NEVER abrogated on Sat/Mon
        -- when celebrated on their proper calendar date:
        | .immaculateConception => true
        | .nativity => true

/-- **Universal Baseline Theorem (CIC c. 1246 §1)**:
When celebrated on its proper date (`occasionallyTransferred = false`), EVERY one of the
10 universal Holy Days of Obligation binds on EVERY day of the week. -/
theorem universal_all_ten_holy_days_always_obligate (f : HolyDayFeast) (d : DayOfWeek) :
    isHolyDayObligatory .universalBaseline f d false = true := rfl

/-- **Jan 23, 2025 Dicastery for Divine Worship Note (`Prot. n. 51/25`, superseding Sept 4,
2024 DLT letter)**:
In the event of an occasional liturgical transfer of a holy day of obligation (such as
Dec 8 falling on the 2nd Sunday of Advent and transferring to Monday Dec 9), the obligation
to attend Mass does NOT transfer to the *day ad quem*, under BOTH universal and USCCB norms. -/
theorem occasional_transfer_does_not_transfer_obligation (p : ParticularLawProfile)
    (f : HolyDayFeast) (d : DayOfWeek) :
    isHolyDayObligatory p f d true = false := rfl

/-- **USCCB 1991 Complementary Norm (Saturday/Monday Abrogation Scope)**:
In the United States, Jan 1 (Mary, Mother of God), Aug 15 (Assumption), and Nov 1
(All Saints) lose their Mass obligation when falling on a Saturday or Monday, yet remain
obligatory on Tuesday through Friday (and Sunday). -/
theorem usccb_abrogates_jan1_aug15_nov1_on_sat_mon (asc : Bool)
    (f : HolyDayFeast)
    (hFeast : f = .maryMotherOfGod ∨ f = .assumption ∨ f = .allSaints) :
    isHolyDayObligatory (.usccb asc) f .sat false = false ∧
    isHolyDayObligatory (.usccb asc) f .mon false = false ∧
    isHolyDayObligatory (.usccb asc) f .wed false = true := by
  rcases hFeast with rfl | rfl | rfl <;> exact ⟨rfl, rfl, rfl⟩

/-- **USCCB Ecclesiastical Province Ascension Divergence (c. 1246 §2)**:
In the 5 U.S. provinces retaining Ascension Thursday (Boston, Hartford, New York, Omaha,
Philadelphia: `ascensionTransferredToSunday = false`), Ascension obligates on Thursday;
in all other U.S. provinces (including Newark since May 2022: `ascensionTransferredToSunday
= true`), it transfers to the 7th Sunday of Easter. -/
theorem usccb_ascension_province_divergence :
    isHolyDayObligatory (.usccb false) .ascension .thu = true ∧
    isHolyDayObligatory (.usccb true) .ascension .thu = false ∧
    isHolyDayObligatory (.usccb true) .ascension .sun = true := by
  decide

/-- **USCCB Invariant — Dec 8 (Immaculate Conception) & Dec 25 (Nativity) NEVER Abrogated
on Their Proper Dates**:
When celebrated on their proper calendar dates (`occasionallyTransferred = false`), Dec 8
and Dec 25 NEVER lose their obligation under USCCB norms, even on Saturday or Monday! -/
theorem usccb_immaculate_conception_and_nativity_never_abrogated (asc : Bool)
    (d : DayOfWeek) :
    isHolyDayObligatory (.usccb asc) .immaculateConception d false = true ∧
    isHolyDayObligatory (.usccb asc) .nativity d false = true := by
  exact ⟨rfl, rfl⟩

/-- **Dec 8 Proper Monday vs. Occasionally Transferred Monday Dec 9 Contrast
(1991 USCCB Norm × Jan 23, 2025 DDW `Prot. n. 51/25`)**:
1. When Dec 8 itself falls on a Monday (`occasionallyTransferred = false`), the obligation
   REMAINS binding in the U.S. (unlike Jan 1, Aug 15, or Nov 1 on a Monday).
2. When Dec 8 falls on the 2nd Sunday of Advent and is occasionally transferred to Monday
   Dec 9 (`occasionallyTransferred = true`), the obligation does NOT transfer to Monday
   Dec 9 per DDW `Prot. n. 51/25` (Jan 23, 2025, superseding the Sept 4, 2024 DLT letter). -/
theorem usccb_dec8_proper_monday_vs_transferred_monday (asc : Bool) :
    isHolyDayObligatory (.usccb asc) .immaculateConception .mon false = true ∧
    isHolyDayObligatory (.usccb asc) .immaculateConception .mon true = false :=
  ⟨rfl, rfl⟩

/-- **Universal vs. USCCB Particular-Law Divergence Witness (c. 1246 §§1–2)**:
On the exact same calendar day (e.g., Assumption Aug 15 on a Saturday, or St. Joseph Mar 19
on a Wednesday), the universal baseline obligates Mass while USCCB particular law does not. -/
theorem universal_vs_usccb_holy_day_divergence :
    isHolyDayObligatory .universalBaseline .assumption .sat = true ∧
    isHolyDayObligatory (.usccb true) .assumption .sat = false ∧
    isHolyDayObligatory .universalBaseline .saintJoseph .wed = true ∧
    isHolyDayObligatory (.usccb true) .saintJoseph .wed = false := by
  decide

/-! ### 3B. Friday Penance (CIC cc. 1250–1253 + USCCB Complementary Norm) -/

/-- Type of penitential day for evaluating Friday abstinence & fasting rules (cc. 1250–1253). -/
inductive PenitentialDay where
  | ashWednesday
  | goodFriday
  | lentenFriday (isSolemnity : Bool)
  | nonLentenFriday (isSolemnity : Bool)
  deriving DecidableEq, Repr, BEq

/-- Canonical penitential obligation applicable to a rational Catholic aged 14+ (or 18–59
for fasting, c. 1252) on a given penitential day. -/
inductive PenanceObligation where
  /-- Solemnity falling on a Friday lifts Friday abstinence (c. 1251). -/
  | liftedBySolemnity
  /-- Meat abstinence recommended, but another form of penance/charity/piety may be
  substituted (USCCB c. 1253 norm outside Lent). -/
  | meatAbstinenceOrSubstitutePenance
  /-- Strict mandatory abstinence from meat; substitution NOT allowed (c. 1251; USCCB Lent). -/
  | mandatoryMeatAbstinence
  /-- Strict mandatory fasting AND abstinence from meat (Ash Wednesday & Good Friday, c. 1251). -/
  | mandatoryFastAndMeatAbstinence
  deriving DecidableEq, Repr, BEq

/-- Evaluates the canonical penitential obligation for `day` under `profile` (cc. 1251, 1253). -/
def evaluateFridayPenance (profile : ParticularLawProfile) (day : PenitentialDay) :
    PenanceObligation :=
  match day with
  | .ashWednesday => .mandatoryFastAndMeatAbstinence
  | .goodFriday => .mandatoryFastAndMeatAbstinence
  | .lentenFriday true => .liftedBySolemnity
  | .lentenFriday false => .mandatoryMeatAbstinence
  | .nonLentenFriday true => .liftedBySolemnity
  | .nonLentenFriday false =>
      match profile with
      | .universalBaseline => .mandatoryMeatAbstinence
      | .usccb _ => .meatAbstinenceOrSubstitutePenance

/-- **Shared Lenten Floor Theorem (cc. 1251, 1253)**:
In BOTH Universal Law and USCCB Particular Law, Lenten Fridays (unless a solemnity) strictly
require mandatory meat abstinence (substitution is NOT permitted), and Ash Wednesday / Good
Friday strictly require both fasting and meat abstinence. -/
theorem lenten_fridays_mandatory_meat_abstinence_in_all_profiles (p : ParticularLawProfile) :
    evaluateFridayPenance p (.lentenFriday false) = .mandatoryMeatAbstinence ∧
    evaluateFridayPenance p .ashWednesday = .mandatoryFastAndMeatAbstinence ∧
    evaluateFridayPenance p .goodFriday = .mandatoryFastAndMeatAbstinence := by
  cases p <;> exact ⟨rfl, rfl, rfl⟩

/-- **Universal vs. USCCB Non-Lenten Friday Divergence (cc. 1251, 1253)**:
On an ordinary non-Lenten Friday (not a solemnity), Universal Law mandates meat abstinence
while USCCB Particular Law permits substituting another form of penance or charity. -/
theorem universal_vs_usccb_non_lenten_friday_divergence (asc : Bool) :
    evaluateFridayPenance .universalBaseline (.nonLentenFriday false) = .mandatoryMeatAbstinence ∧
    evaluateFridayPenance (.usccb asc) (.nonLentenFriday false) = .meatAbstinenceOrSubstitutePenance :=
  ⟨rfl, rfl⟩

/-- **Solemnity Exemption Invariant (c. 1251)**:
A solemnity falling on ANY Friday (Lenten or non-Lenten) lifts Friday abstinence under both
Universal Law and USCCB Particular Law. -/
theorem solemnity_lifts_friday_abstinence_in_all_profiles (p : ParticularLawProfile) :
    evaluateFridayPenance p (.lentenFriday true) = .liftedBySolemnity ∧
    evaluateFridayPenance p (.nonLentenFriday true) = .liftedBySolemnity := by
  cases p <;> exact ⟨rfl, rfl⟩

/-! ### 3C. Parameterized Alienation Thresholds (CIC c. 1292 §§1–2 + USCCB 2010 Complementary Norms) -/

/-- Population-tiered and Conference-parameterized alienation threshold profile under
CIC **c. 1292 §1** (incorporating the USCCB 2010 Complementary Norms recognized by the
Congregation for Bishops effective April 5, 2010). -/
inductive AlienationThresholdProfile where
  /-- USCCB Diocese with Catholic population ≥ 500,000: `min = $750,000`, `max = $7,500,000`. -/
  | usccbLargeDiocese
  /-- USCCB Diocese with Catholic population < 500,000: `min = $250,000`, `max = $3,500,000`. -/
  | usccbStandardDiocese
  /-- USCCB Subordinate Public Juridic Person (e.g., parish) subject to Diocesan Bishop:
  `min = max $25,000 (10% of prior year's ordinary income)`, `max = $3,500,000`. -/
  | usccbSubordinatePJP (priorYearOrdinaryIncomeUSD : Nat)
  /-- Generic Episcopal Conference threshold pair (`minSumUSD ≤ maxSumUSD`). -/
  | conferenceCustom (minSumUSD maxSumUSD : Nat)
  deriving DecidableEq, Repr, BEq

namespace AlienationThresholdProfile

/-- Minimum alienation threshold (`minSum`) in USD under c. 1292 §1. -/
def minSumUSD : AlienationThresholdProfile → Nat
  | .usccbLargeDiocese => 750000
  | .usccbStandardDiocese => 250000
  | .usccbSubordinatePJP income => max 25000 (income / 10)
  | .conferenceCustom lo _ => lo

/-- Maximum alienation threshold (`maxSum`) in USD under c. 1292 §1–2. -/
def maxSumUSD : AlienationThresholdProfile → Nat
  | .usccbLargeDiocese => 7500000
  | .usccbStandardDiocese => 3500000
  | .usccbSubordinatePJP _ => 3500000
  | .conferenceCustom _ hi => hi

end AlienationThresholdProfile

/-- Required ecclesiastical authorization level for alienating ecclesiastical goods
(CIC c. 1292 §§1–2). -/
inductive AlienationApprovalTier where
  /-- Below `minSum` (and not ex-voto/precious): ordinary administration / particular statutes. -/
  | belowMinimumLocalAdmin
  /-- Between `minSum` and `maxSum` inclusive: Diocesan Bishop + Finance Council + College
  of Consultors + interested parties (c. 1292 §1). -/
  | diocesanBishopWithCouncils
  /-- Exceeds `maxSum`, OR asset is an ex-voto gift / precious artistic or historical object:
  Holy See permission REQUIRED for validity in addition to local consents (c. 1292 §2). -/
  | holySeePermissionRequired
  deriving DecidableEq, Repr, BEq

/-- Evaluates required canonical approval tier for an alienation of `assetValueUSD` under
particular-law `profile` (CIC c. 1292 §§1–2). -/
def requiredAlienationApproval (profile : AlienationThresholdProfile)
    (assetValueUSD : Nat) (isExVotoOrPrecious : Bool := false) : AlienationApprovalTier :=
  if isExVotoOrPrecious || decide (profile.maxSumUSD < assetValueUSD) then
    .holySeePermissionRequired
  else if decide (profile.minSumUSD ≤ assetValueUSD) then
    .diocesanBishopWithCouncils
  else
    .belowMinimumLocalAdmin

/-- **USCCB Population-Tier Competence Divergence Theorem (c. 1292 §§1–2)**:
For the EXACT SAME **$5,000,000** diocesan real-estate alienation:
- In a USCCB diocese with < 500,000 Catholics (`max = $3,500,000`), **Holy See permission
  is REQUIRED for validity**!
- In a USCCB diocese with ≥ 500,000 Catholics (`max = $7,500,000`), it stays within
  **Diocesan Bishop + Finance Council + College of Consultors** competence!
Similarly, a **$500,000** transaction triggers Diocesan Bishop + Councils in a < 500k
diocese (`min = $250,000`), yet lies below the `$750,000` minimum in a ≥ 500k diocese! -/
theorem usccb_population_tier_alienation_divergence :
    requiredAlienationApproval .usccbStandardDiocese 5000000 = .holySeePermissionRequired ∧
    requiredAlienationApproval .usccbLargeDiocese 5000000 = .diocesanBishopWithCouncils ∧
    requiredAlienationApproval .usccbStandardDiocese 500000 = .diocesanBishopWithCouncils ∧
    requiredAlienationApproval .usccbLargeDiocese 500000 = .belowMinimumLocalAdmin := by
  decide

/-- **Universal c. 1292 §2 Floor Invariant (Ex-Voto & Precious Objects Never Overridden)**:
Regardless of any Episcopal Conference or diocesan population threshold (even for a $100
asset!), an ex-voto gift or precious artistic/historical object ALWAYS requires Holy See
permission under universal law c. 1292 §2. -/
theorem ex_voto_or_precious_always_requires_holy_see (profile : AlienationThresholdProfile)
    (val : Nat) :
    requiredAlienationApproval profile val true = .holySeePermissionRequired := by
  simp [requiredAlienationApproval]

/-- **USCCB Subordinate Public Juridic Person (Parish) 10%-or-$25k Minimum Threshold Theorem**:
For a U.S. parish with $100,000 prior-year ordinary income, the minimum floor is $25,000
(since 10% = $10,000 < $25,000); for a parish with $1,000,000 income, the minimum floor
scales to $100,000 (10% > $25,000)! -/
theorem usccb_subordinate_pjp_minimum_scaling :
    (AlienationThresholdProfile.usccbSubordinatePJP 100000).minSumUSD = 25000 ∧
    (AlienationThresholdProfile.usccbSubordinatePJP 1000000).minSumUSD = 100000 ∧
    requiredAlienationApproval (.usccbSubordinatePJP 100000) 50000 = .diocesanBishopWithCouncils ∧
    requiredAlienationApproval (.usccbSubordinatePJP 1000000) 50000 = .belowMinimumLocalAdmin := by
  decide

/-- **Monotonicity of Alienation Approval Across Increasing Asset Values**:
Whenever an asset is NOT ex-voto/precious and its value exceeds `maxSumUSD`, Holy See
permission is required for every higher asset value as well. -/
theorem alienation_above_max_monotone (profile : AlienationThresholdProfile) (v1 v2 : Nat)
    (hGt : profile.maxSumUSD < v1) (hLe : v1 ≤ v2) :
    requiredAlienationApproval profile v2 false = .holySeePermissionRequired := by
  have hGt2 : profile.maxSumUSD < v2 := Nat.lt_of_lt_of_le hGt hLe
  simp [requiredAlienationApproval, hGt2]

end CanonLaw.SpecialLawsAndParticular
