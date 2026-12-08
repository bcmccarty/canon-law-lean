import CanonLaw.Basic

/-!
# Book I: Governance, Juridic Persons, Interpretation & Elections (`CanonLaw.GovernanceAndElections`)

Formalization of the remaining rule-bearing subsystems of Book I (*Normae Generales*)
of the 1983 Code of Canon Law (*Codex Iuris Canonici*, CIC), incorporating the 2016
*Motu Proprio* *De Concordia inter Codices* amendments to cc. 111–112:

- **Section 1 — Legal Interpretation, *Lacuna Legis* & Civil Law Canonization (cc. 17–22)**:
  Strict interpretation for penal laws, rights-restricting laws, and exceptions (c. 18);
  the four *lacuna legis* remedies and the absolute penal exclusion (c. 19);
  canonization of civil law bounded by divine law and express canonical provisions (c. 22).
- **Section 2 — Domicile, Quasi-Domicile & *Sui Iuris* Church Ascription (cc. 100–107, 111–112)**:
  `incola`/`advena`/`peregrinus`/`vagus` classification (c. 100); domicile (5 years or permanent
  intent, c. 102 §1) and quasi-domicile (3 months or 3-month intent, c. 102 §2); minor &
  emancipated domicile rules (c. 105); 2016 *De Concordia* baptismal ascription (c. 111 §§1–3,
  infant vs. age ≥ 14 free choice) and formal transfer rules (c. 112 §§1–3).
- **Section 3 — Juridic Persons & Collegial Voting (cc. 113–123)**:
  Minimum 3 physical persons for an aggregate of persons (c. 115 §2); public vs. private
  juridic persons (c. 116); perpetual nature & 100-year inactivity extinction (c. 120 §1);
  collegial voting under c. 119 nn. 1°–3° (quorum, absolute majority, 3rd-ballot relative
  majority & senior-by-age tie-breaker, presiding officer tie-breaker on other matters, and
  unanimity when a matter affects all as individuals).
- **Section 4 — Power of Governance, Subdelegation & *Ecclesia Supplet* (cc. 129–144)**:
  Ordinary (proper/vicarious) vs. delegated power (c. 131); habitual faculties (c. 132);
  mandate limits (c. 133 §1); complete c. 137 §§1–4 subdelegation matrix; *Ecclesia supplet*
  under c. 144 §§1–2 for executive governance (external/internal forum) and Confirmation,
  Penance, and Marriage assistance faculties.
- **Section 5 — Canonical Elections & Postulation (cc. 164–183)**:
  Voter incapacity (c. 171), free/secret/certain/unconditional votes (c. 172), overlooking
  more than 1/3 of electors (c. 166 §3), vote count exceeding electors present (c. 173 §3),
  simony (cc. 149 §3, 172), and postulation requiring a dispensable impediment, ≥ 2/3
  supermajority, 8-useful-day submission, and competent authority admission (cc. 180–183).
-/

namespace CanonLaw.GovernanceAndElections

open CanonLaw

/-! ## Section 1: Legal Interpretation, *Lacuna Legis* & Civil Law Canonization (cc. 17–22) -/

/-- Canonical classification of a law for selecting the rule of interpretation (c. 18). -/
inductive LawInterpretationKind where
  /-- Law establishing a canonical penalty (c. 18). -/
  | establishesPenalty
  /-- Law restricting the free exercise of rights (c. 18). -/
  | restrictsFreeExerciseOfRights
  /-- Law containing an exception from the law (c. 18). -/
  | containsExceptionFromLaw
  /-- Ordinary disciplinary or favoring law outside the three strict-interpretation categories. -/
  | ordinaryNorm
  deriving DecidableEq, Repr, BEq

/-- Hermeneutical mode mandated by Book I, Title I (cc. 17–18). -/
inductive InterpretationMode where
  /-- Strict interpretation (*strictae subsunt interpretationi*, c. 18). -/
  | strict
  /-- Standard proper-meaning / broad interpretation (c. 17). -/
  | ordinary
  deriving DecidableEq, Repr, BEq

/-- Determines the canonical interpretation mode required under c. 18. -/
def requiredInterpretationMode : LawInterpretationKind → InterpretationMode
  | .establishesPenalty => .strict
  | .restrictsFreeExerciseOfRights => .strict
  | .containsExceptionFromLaw => .strict
  | .ordinaryNorm => .ordinary

/-- **c. 18**: Laws establishing penalties, restricting free exercise of rights, or containing
exceptions from the law are all strictly subject to strict interpretation. -/
theorem canon18_strict_interpretation_iff (k : LawInterpretationKind) :
    requiredInterpretationMode k = .strict ↔ k ≠ .ordinaryNorm := by
  cases k <;> simp [requiredInterpretationMode]

/-- **c. 18**: Penal laws are always subject to strict interpretation. -/
theorem penal_laws_strict_interpretation :
    requiredInterpretationMode .establishesPenalty = .strict := rfl

/-- **c. 18**: Laws restricting the free exercise of rights are subject to strict interpretation. -/
theorem rights_restricting_laws_strict_interpretation :
    requiredInterpretationMode .restrictsFreeExerciseOfRights = .strict := rfl

/-- **c. 18**: Laws containing an exception from the law are subject to strict interpretation. -/
theorem exception_laws_strict_interpretation :
    requiredInterpretationMode .containsExceptionFromLaw = .strict := rfl

/-- The four subsidiary legal sources enumerated by c. 19 to supply a *lacuna legis*. -/
inductive LacunaSource where
  /-- Laws issued in similar matters (*leges latae in similibus*, c. 19). -/
  | parallelLaws
  /-- General principles of law applied with canonical equity (c. 19). -/
  | generalPrinciplesWithCanonicalEquity
  /-- Jurisprudence and practice of the Roman Curia (c. 19). -/
  | romanCuriaJurisprudence
  /-- Common and constant opinion of learned persons (c. 19). -/
  | commonOpinionOfLearned
  deriving DecidableEq, Repr, BEq

/-- Context for resolving a potential legal gap (*lacuna legis*) under c. 19. -/
structure LacunaCase where
  /-- True iff an express prescript of universal or particular law governs the matter. -/
  hasExpressLaw : Bool
  /-- True iff a legitimate custom governs the matter. -/
  hasApprovedCustom : Bool
  /-- True iff the case is a penal matter (excluded from c. 19 analogy). -/
  isPenalMatter : Bool
  /-- Optional c. 19 subsidiary source available to resolve the gap. -/
  subsidiarySource : Option LacunaSource
  deriving DecidableEq, Repr, BEq

/-- Outcome of evaluating a potential *lacuna legis* under c. 19. -/
inductive LacunaResolution where
  /-- Resolved directly by existing express statutory law or approved custom. -/
  | governedByExistingNorm
  /-- Resolved by a legitimate c. 19 subsidiary source. -/
  | resolvedBySubsidiarySource (source : LacunaSource)
  /-- Penal matter lacking express law/custom: c. 19 analogy is strictly prohibited. -/
  | penalAnalogyForbidden
  /-- Non-penal gap with no subsidiary source supplied. -/
  | unresolved
  deriving DecidableEq, Repr, BEq

/-- Evaluates how a case is resolved under c. 19. -/
def resolveLacuna (lc : LacunaCase) : LacunaResolution :=
  if lc.hasExpressLaw || lc.hasApprovedCustom then
    .governedByExistingNorm
  else if lc.isPenalMatter then
    .penalAnalogyForbidden
  else
    match lc.subsidiarySource with
    | some src => .resolvedBySubsidiarySource src
    | none => .unresolved

/-- **c. 19 (Penal Exclusion / *Nulla Poena Sine Lege*)**: A penal matter lacking express
law or custom can NEVER be resolved via *lacuna legis* analogy or subsidiary sources. -/
theorem penal_lacuna_never_resolved_by_analogy (lc : LacunaCase)
    (hnlaw : lc.hasExpressLaw = false)
    (hncust : lc.hasApprovedCustom = false)
    (hpenal : lc.isPenalMatter = true) :
    resolveLacuna lc = .penalAnalogyForbidden := by
  simp [resolveLacuna, hnlaw, hncust, hpenal]

/-- **c. 19**: No penal *lacuna* can ever produce `resolvedBySubsidiarySource`. -/
theorem penal_matter_never_uses_lacuna_source (lc : LacunaCase) (src : LacunaSource)
    (hpenal : lc.isPenalMatter = true) :
    resolveLacuna lc ≠ .resolvedBySubsidiarySource src := by
  unfold resolveLacuna
  cases lc.hasExpressLaw <;> cases lc.hasApprovedCustom <;> simp [hpenal]

/-- **c. 19**: A non-penal gap lacking express law and custom is resolved using any of
the four enumerated c. 19 subsidiary sources. -/
theorem non_penal_lacuna_resolved_by_subsidiary_source (lc : LacunaCase) (src : LacunaSource)
    (hnlaw : lc.hasExpressLaw = false)
    (hncust : lc.hasApprovedCustom = false)
    (hnonpenal : lc.isPenalMatter = false)
    (hsrc : lc.subsidiarySource = some src) :
    resolveLacuna lc = .resolvedBySubsidiarySource src := by
  simp [resolveLacuna, hnlaw, hncust, hnonpenal, hsrc]

/-- Context for the canonization of civil law under c. 22. -/
structure CivilLawCanonizationContext where
  /-- True iff canon law expressly yields/remits the matter to civil law (c. 22). -/
  canonLawYieldsToCivilLaw : Bool
  /-- True iff the civil law provision is contrary to divine natural or positive law (c. 22). -/
  contraryToDivineLaw : Bool
  /-- True iff canon law itself provides otherwise (c. 22). -/
  canonLawProvidesOtherwise : Bool
  deriving DecidableEq, Repr, BEq

/-- Evaluates whether a civil law rule is canonized with canonical effect under c. 22. -/
def civilLawAppliesCanonically (ctx : CivilLawCanonizationContext) : Bool :=
  ctx.canonLawYieldsToCivilLaw && !ctx.contraryToDivineLaw && !ctx.canonLawProvidesOtherwise

/-- **c. 22**: Civil law contrary to divine law is NEVER observed in canon law, even where
canon law generally yields to civil legislation. -/
theorem civil_law_contrary_to_divine_never_canonized (ctx : CivilLawCanonizationContext)
    (hdiv : ctx.contraryToDivineLaw = true) :
    civilLawAppliesCanonically ctx = false := by
  simp [civilLawAppliesCanonically, hdiv]

/-- **c. 22**: Where canon law expressly provides otherwise, civil law does not override it. -/
theorem canon_law_override_supersedes_civil_law (ctx : CivilLawCanonizationContext)
    (hover : ctx.canonLawProvidesOtherwise = true) :
    civilLawAppliesCanonically ctx = false := by
  simp [civilLawAppliesCanonically, hover]

/-- **c. 22**: Civil law applies with canonical effects iff canon law yields to it, it is
not contrary to divine law, and canon law does not provide otherwise. -/
theorem civil_law_canonized_iff (ctx : CivilLawCanonizationContext) :
    civilLawAppliesCanonically ctx = true ↔
      ctx.canonLawYieldsToCivilLaw = true ∧
      ctx.contraryToDivineLaw = false ∧
      ctx.canonLawProvidesOtherwise = false := by
  simp [civilLawAppliesCanonically, and_assoc]

/-! ## Section 2: Domicile, Quasi-Domicile & *Sui Iuris* Church Ascription (cc. 100–107, 111–112) -/

/-- Canonical personal status with respect to geographical residence (c. 100). -/
inductive ResidenceStatus where
  /-- Resident (*incola*): in the place where the person has a domicile (c. 100). -/
  | incola
  /-- Temporary resident (*advena*): in the place where the person has a quasi-domicile (c. 100). -/
  | advena
  /-- Traveler (*peregrinus*): outside a domicile or quasi-domicile still retained (c. 100). -/
  | peregrinus
  /-- Transient (*vagus*): has neither a domicile nor a quasi-domicile anywhere (c. 100). -/
  | vagus
  deriving DecidableEq, Repr, BEq

/-- Factual location and domicile record of a person at a given place (c. 100). -/
structure ResidenceContext where
  hasDomicileHere : Bool
  hasQuasiDomicileHere : Bool
  retainsDomicileOrQuasiDomicileElsewhere : Bool
  deriving DecidableEq, Repr, BEq

/-- Classifies a person as `incola`, `advena`, `peregrinus`, or `vagus` under c. 100. -/
def classifyResidenceStatus (ctx : ResidenceContext) : ResidenceStatus :=
  if ctx.hasDomicileHere then
    .incola
  else if ctx.hasQuasiDomicileHere then
    .advena
  else if ctx.retainsDomicileOrQuasiDomicileElsewhere then
    .peregrinus
  else
    .vagus

/-- **c. 100**: A person is a *vagus* (transient) iff they have no domicile or quasi-domicile
either here or elsewhere. -/
theorem vagus_iff_no_domicile_anywhere (ctx : ResidenceContext) :
    classifyResidenceStatus ctx = .vagus ↔
      ctx.hasDomicileHere = false ∧
      ctx.hasQuasiDomicileHere = false ∧
      ctx.retainsDomicileOrQuasiDomicileElsewhere = false := by
  unfold classifyResidenceStatus
  cases ctx.hasDomicileHere <;> cases ctx.hasQuasiDomicileHere <;>
    cases ctx.retainsDomicileOrQuasiDomicileElsewhere <;> simp

/-- **c. 100**: A person physically outside a retained domicile/quasi-domicile (with none in
the present place) is classified as a *peregrinus* (traveler). -/
theorem peregrinus_outside_retained_domicile (ctx : ResidenceContext)
    (hnd : ctx.hasDomicileHere = false)
    (hnq : ctx.hasQuasiDomicileHere = false)
    (hret : ctx.retainsDomicileOrQuasiDomicileElsewhere = true) :
    classifyResidenceStatus ctx = .peregrinus := by
  simp [classifyResidenceStatus, hnd, hnq, hret]

/-- Factual elements for acquiring canonical domicile or quasi-domicile (c. 102 §§1–2). -/
structure DomicileAcquisitionContext where
  /-- Actual physical residence within the territory of a parish or diocese. -/
  residesInTerritory : Bool
  /-- Intention of remaining permanently unless called away (c. 102 §1). -/
  intendsPermanentStay : Bool
  /-- Intention of remaining for at least three months unless called away (c. 102 §2). -/
  intendsThreeMonthStay : Bool
  /-- Complete years of protracted residence (c. 102 §1: ≥ 5 acquires domicile). -/
  completeYearsResided : Nat
  /-- Complete months of protracted residence (c. 102 §2: ≥ 3 acquires quasi-domicile). -/
  completeMonthsResided : Nat
  deriving DecidableEq, Repr, BEq

/-- **c. 102 §1**: Domicile is acquired by residence joined with intention of remaining
permanently OR protracted for five complete years. -/
def acquiresDomicile (ctx : DomicileAcquisitionContext) : Bool :=
  ctx.residesInTerritory && (ctx.intendsPermanentStay || decide (ctx.completeYearsResided ≥ 5))

/-- **c. 102 §2**: Quasi-domicile is acquired by residence joined with intention of remaining
at least three months OR protracted for three complete months. -/
def acquiresQuasiDomicile (ctx : DomicileAcquisitionContext) : Bool :=
  ctx.residesInTerritory && (ctx.intendsThreeMonthStay || decide (ctx.completeMonthsResided ≥ 3))

/-- **c. 102 §1**: Five complete years of actual residence acquires domicile even without
subjective permanent intention. -/
theorem five_complete_years_acquires_domicile (ctx : DomicileAcquisitionContext)
    (hres : ctx.residesInTerritory = true) (h5 : ctx.completeYearsResided ≥ 5) :
    acquiresDomicile ctx = true := by
  simp [acquiresDomicile, hres, h5]

/-- **c. 102 §1**: Without permanent intention, fewer than 5 years of residence does not
acquire domicile. -/
theorem under_five_years_without_permanent_intent_no_domicile (ctx : DomicileAcquisitionContext)
    (hnint : ctx.intendsPermanentStay = false) (hlt : ctx.completeYearsResided < 5) :
    acquiresDomicile ctx = false := by
  have hnot5 : ¬ (ctx.completeYearsResided ≥ 5) := by omega
  unfold acquiresDomicile
  cases ctx.residesInTerritory <;> simp [hnint, hnot5]

/-- **c. 102 §2**: Three complete months of actual residence acquires quasi-domicile even
without prior intention. -/
theorem three_complete_months_acquires_quasiDomicile (ctx : DomicileAcquisitionContext)
    (hres : ctx.residesInTerritory = true) (h3 : ctx.completeMonthsResided ≥ 3) :
    acquiresQuasiDomicile ctx = true := by
  simp [acquiresQuasiDomicile, hres, h3]

/-- **c. 102 §2**: Without 3-month intention, fewer than 3 months does not acquire quasi-domicile. -/
theorem under_three_months_without_intent_no_quasiDomicile (ctx : DomicileAcquisitionContext)
    (hnint : ctx.intendsThreeMonthStay = false) (hlt : ctx.completeMonthsResided < 3) :
    acquiresQuasiDomicile ctx = false := by
  have hnot3 : ¬ (ctx.completeMonthsResided ≥ 3) := by omega
  unfold acquiresQuasiDomicile
  cases ctx.residesInTerritory <;> simp [hnint, hnot3]

/-- **c. 105 §§1–2**: Evaluates whether `p` can acquire an independent *domicile* of their own:
- A ward under legal guardianship/curatorship for a reason other than minority retains the
  guardian's domicile (c. 105 §2).
- Otherwise, a major (`age ≥ 18`) OR a minor legitimately emancipated according to civil law
  can acquire a personal domicile (c. 105 §1). -/
def canAcquireOwnDomicile (p : Person) (civillyEmancipated : Bool)
    (underNonMinorGuardianship : Bool) : Bool :=
  !underNonMinorGuardianship && (p.isMajor || civillyEmancipated)

/-- **c. 105 §§1–2**: Evaluates whether `p` can acquire an independent *quasi-domicile*:
a minor past infancy (`age ≥ 7`, i.e., `!p.isInfant`) not under non-minor guardianship
can acquire a quasi-domicile of his or her own (c. 105 §1). -/
def canAcquireOwnQuasiDomicile (p : Person) (underNonMinorGuardianship : Bool) : Bool :=
  !underNonMinorGuardianship && !p.isInfant

/-- **c. 105 §1**: An infant (`age < 7`) can acquire neither an independent quasi-domicile
nor (absent emancipation) an independent domicile. -/
theorem infant_cannot_acquire_own_quasiDomicile (p : Person) (hinf : p.isInfant = true)
    (hguard : Bool) :
    canAcquireOwnQuasiDomicile p hguard = false := by
  unfold canAcquireOwnQuasiDomicile
  cases hguard <;> simp [hinf]

/-- **c. 105 §1**: A non-infant minor (`7 ≤ age < 18`, not emancipated, not under non-minor
guardianship) can acquire an independent quasi-domicile, though not an independent domicile. -/
theorem non_infant_unemancipated_minor_quasiDomicile_only (p : Person)
    (hge7 : p.age ≥ 7) (hlt18 : p.age < 18) :
    canAcquireOwnQuasiDomicile p false = true ∧
    canAcquireOwnDomicile p false false = false := by
  have hnot7 : ¬ (p.age < 7) := by omega
  have hnot18 : ¬ (p.age ≥ 18) := by omega
  simp [canAcquireOwnQuasiDomicile, canAcquireOwnDomicile, Person.isInfant, Person.isMajor,
    hnot7, hnot18]

/-- **c. 105 §1**: A civilly emancipated minor (not under non-minor guardianship) can acquire
an independent domicile. -/
theorem emancipated_minor_can_acquire_own_domicile (p : Person) :
    canAcquireOwnDomicile p true false = true := by
  simp [canAcquireOwnDomicile]

/-- **c. 105 §2**: A person legitimately placed under guardianship/curatorship for a reason
other than minority cannot acquire an independent domicile or quasi-domicile. -/
theorem ward_under_guardianship_keeps_guardian_domicile (p : Person) (emanc : Bool) :
    canAcquireOwnDomicile p emanc true = false ∧
    canAcquireOwnQuasiDomicile p true = false :=
  ⟨rfl, rfl⟩

/-! ### *Sui Iuris* Church Ascription & Transfer (cc. 111–112, 2016 *De Concordia inter Codices*) -/

/-- Autonomous Catholic ritual Church (*Ecclesia sui iuris*, cc. 111–112). -/
inductive SuiIurisChurch where
  | latin
  | eastern (ritualId : Nat)
  deriving DecidableEq, Repr, BEq

/-- Context for determining ascription to a Church *sui iuris* upon Catholic Baptism under
c. 111 §§1–3 as revised by Pope Francis's 2016 *Motu Proprio* *De Concordia inter Codices*. -/
structure BaptismAscriptionContext where
  /-- Age of the person to be baptized (c. 111 §3: completion of 14th year gives free choice). -/
  candidateAge : Nat
  /-- Church *sui iuris* chosen by the candidate when `candidateAge ≥ 14` (c. 111 §3). -/
  candidateChoice : SuiIurisChurch
  /-- Father's Catholic Church *sui iuris* (`none` if father is not Catholic). -/
  fatherChurch : Option SuiIurisChurch
  /-- Mother's Catholic Church *sui iuris* (`none` if mother is not Catholic). -/
  motherChurch : Option SuiIurisChurch
  /-- Mutually agreed Church *sui iuris* when Catholic parents belong to different Churches (c. 111 §1). -/
  parentsMutualAgreement : Option SuiIurisChurch
  /-- Church of baptism ministered when neither parent is Catholic (fallback). -/
  baptizingChurch : SuiIurisChurch
  deriving DecidableEq, Repr, BEq

/-- Evaluates the Church *sui iuris* to which a baptized Catholic is ascribed under c. 111
(2016 *De Concordia inter Codices*):
- **§3**: Anyone who has completed age 14 freely chooses the Latin Church or another Church *sui iuris*.
- **§2**: If only one parent is Catholic, an infant/child (< 14) is ascribed to that Catholic parent's Church.
- **§1**: If both parents are Catholic:
  * If both belong to the same Church, ascribed to that Church;
  * If they belong to different Churches and mutually agree, ascribed to their agreed Church;
  * If there is no mutual agreement, ascribed to the **father's** Church *sui iuris*. -/
def ascribedChurchAtBaptism (ctx : BaptismAscriptionContext) : SuiIurisChurch :=
  if ctx.candidateAge ≥ 14 then
    ctx.candidateChoice
  else
    match ctx.fatherChurch, ctx.motherChurch with
    | some fc, some mc =>
      if fc == mc then
        fc
      else
        match ctx.parentsMutualAgreement with
        | some agreed => agreed
        | none => fc
    | some fc, none => fc
    | none, some mc => mc
    | none, none => ctx.baptizingChurch

/-- **c. 111 §3 (2016 *De Concordia*)**: Anyone who has completed the 14th year of age freely
chooses their Church *sui iuris* at baptism, overriding parental ascription. -/
theorem age_fourteen_free_choice_ascription (ctx : BaptismAscriptionContext)
    (h14 : ctx.candidateAge ≥ 14) :
    ascribedChurchAtBaptism ctx = ctx.candidateChoice := by
  simp [ascribedChurchAtBaptism, h14]

/-- **c. 111 §2 (2016 *De Concordia*)**: When only the mother is Catholic, a child under 14
is ascribed to the mother's Church *sui iuris*. -/
theorem single_catholic_mother_ascription (ctx : BaptismAscriptionContext)
    (hlt14 : ctx.candidateAge < 14)
    (hf : ctx.fatherChurch = none) (hm : ctx.motherChurch = some ch) :
    ascribedChurchAtBaptism ctx = ch := by
  have hnot14 : ¬ (ctx.candidateAge ≥ 14) := by omega
  simp [ascribedChurchAtBaptism, hnot14, hf, hm]

/-- **c. 111 §1 (2016 *De Concordia*)**: When Catholic parents belong to different Churches
*sui iuris* and have no mutual agreement, a child under 14 is ascribed to the father's Church. -/
theorem mixed_catholic_parents_no_agreement_follows_father (ctx : BaptismAscriptionContext)
    (hlt14 : ctx.candidateAge < 14)
    (hf : ctx.fatherChurch = some fc) (hm : ctx.motherChurch = some mc)
    (hnoagree : ctx.parentsMutualAgreement = none) :
    ascribedChurchAtBaptism ctx = fc := by
  have hnot14 : ¬ (ctx.candidateAge ≥ 14) := by omega
  unfold ascribedChurchAtBaptism
  simp only [hnot14, ↓reduceIte, hf, hm, hnoagree]
  cases hbeq : (fc == mc) <;> rfl

/-- Legitimate grounds for transferring to another Church *sui iuris* after baptism (c. 112 §1,
2016 *De Concordia*). -/
inductive SuiIurisTransferGround where
  /-- c. 112 §1 n. 1°: Permission obtained from the Apostolic See. -/
  | apostolicSeePermission
  /-- c. 112 §1 n. 2°: Spouse declaring transfer to the other spouse's Church at/during marriage
  (or freely returning to the Latin Church once the marriage has ended). -/
  | spousalDeclarationOrReturnAfterDissolution
  /-- c. 112 §1 n. 3°: Child under 14 following transfer of parents (or Catholic parent in a mixed marriage). -/
  | minorUnderFourteenFollowingParents (childAge : Nat)
  /-- c. 112 §1 n. 3°: Child who transferred under age 14 returning freely to the Latin Church upon reaching 14. -/
  | returnToLatinAtAgeFourteen (personAge : Nat) (targetChurch : SuiIurisChurch)
  /-- c. 112 §2: Long-standing custom/habit of receiving sacraments in another Church *sui iuris*
  (NEVER effects a transfer!). -/
  | mereSacramentalCustom
  deriving DecidableEq, Repr, BEq

/-- Context for evaluating a transfer to another Church *sui iuris* under c. 112 §§1–3. -/
structure SuiIurisTransferContext where
  ground : SuiIurisTransferGround
  /-- c. 112 §3: Formal declaration before local ordinary, proper pastor, or delegated priest
  with two witnesses (or Apostolic See dispensation from this form). -/
  formalDeclarationWithTwoWitnesses : Bool
  deriving DecidableEq, Repr, BEq

/-- Evaluates whether a transfer of ascription to another Church *sui iuris* is valid (c. 112). -/
def evaluateSuiIurisTransfer (ctx : SuiIurisTransferContext) : Validity :=
  if !ctx.formalDeclarationWithTwoWitnesses then
    .invalid
  else
    match ctx.ground with
    | .apostolicSeePermission => .valid
    | .spousalDeclarationOrReturnAfterDissolution => .valid
    | .minorUnderFourteenFollowingParents age => if age < 14 then .valid else .invalid
    | .returnToLatinAtAgeFourteen age target =>
      if age ≥ 14 && target == .latin then .valid else .invalid
    | .mereSacramentalCustom => .invalid

/-- **c. 112 §2**: Even a long-standing custom of receiving sacraments according to the rite
of another Church *sui iuris* NEVER carries with it ascription to that Church. -/
theorem sacramental_custom_never_transfers_ascription (ctx : SuiIurisTransferContext)
    (h : ctx.ground = .mereSacramentalCustom) :
    evaluateSuiIurisTransfer ctx = .invalid := by
  unfold evaluateSuiIurisTransfer
  cases ctx.formalDeclarationWithTwoWitnesses <;> simp [h]

/-- **c. 112 §3 (2016 *De Concordia*)**: Every transfer to another Church *sui iuris* requires
formal declaration before the local ordinary/pastor/delegated priest and two witnesses. -/
theorem transfer_requires_formal_declaration_two_witnesses (ctx : SuiIurisTransferContext)
    (hnoform : ctx.formalDeclarationWithTwoWitnesses = false) :
    evaluateSuiIurisTransfer ctx = .invalid := by
  simp [evaluateSuiIurisTransfer, hnoform]

/-- **c. 112 §1 n. 3° (2016 *De Concordia*)**: A child transferred under age 14 may validly
return to the Latin Church upon completing the 14th year of age (with formal declaration). -/
theorem transferred_child_may_return_to_latin_at_fourteen (age : Nat) (h14 : age ≥ 14) :
    evaluateSuiIurisTransfer ⟨.returnToLatinAtAgeFourteen age .latin, true⟩ = .valid := by
  have hlat : (SuiIurisChurch.latin == SuiIurisChurch.latin) = true := rfl
  simp [evaluateSuiIurisTransfer, h14, hlat]

/-! ## Section 3: Juridic Persons & Collegial Voting (cc. 113–123) -/

/-- Public vs. private canonical status of a juridic person (c. 116). -/
inductive JuridicPersonStatusKind where
  /-- Constituted by competent ecclesiastical authority; acts *in nomine Ecclesiae* (c. 116 §1). -/
  | publicPerson
  /-- Constituted by private initiative/special decree; does not act *in nomine Ecclesiae* (c. 116 §2). -/
  | privatePerson
  deriving DecidableEq, Repr, BEq

/-- Returns `true` iff the juridic person acts in the name of the Church (c. 116 §1). -/
def JuridicPersonStatusKind.actsInNameOfChurch : JuridicPersonStatusKind → Bool
  | .publicPerson => true
  | .privatePerson => false

/-- Structural kind of a juridic person (c. 115 §§1–3). -/
inductive JuridicPersonStructure where
  /-- Aggregate of persons (*universitas personarum*, c. 115 §2: requires ≥ 3 physical persons). -/
  | aggregateOfPersons (memberCount : Nat) (isCollegial : Bool)
  /-- Aggregate of things (*universitas rerum*, autonomous foundation, c. 115 §3). -/
  | aggregateOfThings
  deriving DecidableEq, Repr, BEq

/-- **c. 115 §2**: An aggregate of persons cannot be constituted unless it consists of at
least three physical persons. -/
def canConstituteJuridicPerson : JuridicPersonStructure → Bool
  | .aggregateOfPersons n _ => decide (n ≥ 3)
  | .aggregateOfThings => true

/-- **c. 115 §2**: Fewer than three physical persons can NEVER constitute an aggregate of persons. -/
theorem aggregate_of_persons_requires_three_members (n : Nat) (col : Bool) (hlt : n < 3) :
    canConstituteJuridicPerson (.aggregateOfPersons n col) = false := by
  have hnot3 : ¬ (n ≥ 3) := by omega
  simp [canConstituteJuridicPerson, hnot3]

/-- **c. 115 §2**: Three or more physical persons satisfy the minimum member threshold. -/
theorem aggregate_of_persons_three_or_more_sufficient (n : Nat) (col : Bool) (hge : n ≥ 3) :
    canConstituteJuridicPerson (.aggregateOfPersons n col) = true := by
  simp [canConstituteJuridicPerson, hge]

/-- Persistence state of a juridic person (c. 120 §1). -/
structure JuridicPersonPersistenceContext where
  statusKind : JuridicPersonStatusKind
  /-- Legitimately suppressed by competent authority (c. 120 §1). -/
  suppressedByAuthority : Bool
  /-- Continuous years during which the juridic person has ceased to act (c. 120 §1: ≥ 100 extinguishes). -/
  inactiveYears : Nat
  /-- For a private juridic person: dissolved according to statutes or foundation ceased (c. 120 §1). -/
  dissolvedByStatutesOrFoundationCeased : Bool
  deriving DecidableEq, Repr, BEq

/-- Evaluates whether a juridic person remains canonically existent under c. 120 §1. -/
def isJuridicPersonActive (ctx : JuridicPersonPersistenceContext) : Bool :=
  if ctx.suppressedByAuthority then
    false
  else if ctx.inactiveYears ≥ 100 then
    false
  else if ctx.statusKind == .privatePerson && ctx.dissolvedByStatutesOrFoundationCeased then
    false
  else
    true

/-- **c. 120 §1**: A juridic person is perpetual by nature: absent legitimate suppression,
100 years of inactivity, or (for a private juridic person) statutory dissolution, it endures. -/
theorem juridic_person_perpetual_by_nature (ctx : JuridicPersonPersistenceContext)
    (hnsup : ctx.suppressedByAuthority = false)
    (hact : ctx.inactiveYears < 100)
    (hndis : ctx.dissolvedByStatutesOrFoundationCeased = false) :
    isJuridicPersonActive ctx = true := by
  have hnot100 : ¬ (ctx.inactiveYears ≥ 100) := by omega
  simp [isJuridicPersonActive, hnsup, hnot100, hndis]

/-- **c. 120 §1**: A juridic person is extinguished if it has ceased to act for 100 years. -/
theorem juridic_person_extinguished_after_hundred_years (ctx : JuridicPersonPersistenceContext)
    (h100 : ctx.inactiveYears ≥ 100) :
    isJuridicPersonActive ctx = false := by
  unfold isJuridicPersonActive
  cases ctx.suppressedByAuthority <;> simp [h100]

/-! ### Collegial Acts & Voting Rules (c. 119 nn. 1°–3°) -/

/-- **c. 119 nn. 1°–2°**: Quorum requires a strict majority of those who must be summoned
to be present (`present ≤ summoned` and `2 * present > summoned`). -/
def hasCollegialQuorum (summoned present : Nat) : Bool :=
  decide (present ≤ summoned ∧ 2 * present > summoned)

/-- **c. 119 nn. 1°–2°**: Absolute majority of those present (`votes ≤ present` and
`2 * votes > present`). -/
def hasAbsoluteMajority (present votes : Nat) : Bool :=
  decide (votes ≤ present ∧ 2 * votes > present)

/-- Ballot state for a collegial election under c. 119 n. 1°. -/
structure CollegialElectionBallot where
  /-- 1-indexed scrutiny number (`1`, `2`, or `≥ 3`). -/
  ballotNumber : Nat
  summoned : Nat
  present : Nat
  /-- Votes received by the leading candidate (or candidate A in a 3rd-ballot runoff). -/
  topVotes : Nat
  /-- Votes received by the second candidate (candidate B in a 3rd-ballot runoff). -/
  runnerUpVotes : Nat
  /-- True iff the leading candidate (candidate A) is senior by age in a 3rd-ballot tie. -/
  topCandidateSeniorByAge : Bool
  deriving DecidableEq, Repr, BEq

/-- Outcome of a single collegial election scrutiny under c. 119 n. 1°. -/
inductive CollegialElectionOutcome where
  /-- Quorum not met: majority of summoned electors not present. -/
  | noQuorum
  /-- Leading candidate elected (absolute majority on ballots 1–2, or relative majority on ballot 3). -/
  | electedTop
  /-- Runner-up won on a 3rd-ballot runoff (had strictly more votes). -/
  | electedRunnerUp
  /-- Tie on 3rd scrutiny broken in favor of the candidate senior by age (c. 119 n. 1°). -/
  | electedSeniorByAgeOnTie (topIsWinner : Bool)
  /-- Ballots 1–2 without an absolute majority: proceed to next scrutiny. -/
  | inconclusiveNextBallot
  deriving DecidableEq, Repr, BEq

/-- Evaluates a collegial election ballot under c. 119 n. 1°:
- Requires quorum (`hasCollegialQuorum summoned present`).
- On scrutinies 1 and 2 (`ballotNumber < 3`): requires absolute majority of those present.
- On the 3rd scrutiny (`ballotNumber ≥ 3`, runoff between top two candidates): relative
  majority elects; if still tied (`topVotes = runnerUpVotes`), the candidate **senior by age**
  is deemed elected! -/
def evaluateCollegialElection (b : CollegialElectionBallot) : CollegialElectionOutcome :=
  if !hasCollegialQuorum b.summoned b.present then
    .noQuorum
  else if b.ballotNumber < 3 then
    if hasAbsoluteMajority b.present b.topVotes then
      .electedTop
    else
      .inconclusiveNextBallot
  else
    if b.topVotes > b.runnerUpVotes then
      .electedTop
    else if b.runnerUpVotes > b.topVotes then
      .electedRunnerUp
    else
      .electedSeniorByAgeOnTie b.topCandidateSeniorByAge

/-- **c. 119 n. 1°**: Without a majority of those summoned present, no collegial election
ballot can elect a candidate. -/
theorem collegial_election_requires_quorum (b : CollegialElectionBallot)
    (hnoq : hasCollegialQuorum b.summoned b.present = false) :
    evaluateCollegialElection b = .noQuorum := by
  simp [evaluateCollegialElection, hnoq]

/-- **c. 119 n. 1°**: On ballots 1 and 2, a mere plurality (≤ half of those present) is
inconclusive and cannot elect. -/
theorem collegial_election_early_ballots_require_absolute_majority (b : CollegialElectionBallot)
    (hq : hasCollegialQuorum b.summoned b.present = true)
    (hearly : b.ballotNumber < 3)
    (hnomaj : 2 * b.topVotes ≤ b.present) :
    evaluateCollegialElection b = .inconclusiveNextBallot := by
  have hnot : hasAbsoluteMajority b.present b.topVotes = false := by
    unfold hasAbsoluteMajority
    apply decide_eq_false
    omega
  simp [evaluateCollegialElection, hq, hearly, hnot]

/-- **c. 119 n. 1°**: On the 3rd scrutiny runoff, a relative majority elects even if it is
not an absolute majority of all present (e.g., due to abstentions/blank ballots). -/
theorem collegial_election_third_ballot_relative_majority (b : CollegialElectionBallot)
    (hq : hasCollegialQuorum b.summoned b.present = true)
    (hthird : b.ballotNumber ≥ 3)
    (hrel : b.topVotes > b.runnerUpVotes) :
    evaluateCollegialElection b = .electedTop := by
  have hnotlt : ¬ (b.ballotNumber < 3) := by omega
  simp [evaluateCollegialElection, hq, hnotlt, hrel]

/-- **c. 119 n. 1°**: A tie on the 3rd scrutiny is broken automatically in favor of the
candidate senior by age. -/
theorem collegial_election_third_ballot_tie_senior_by_age (b : CollegialElectionBallot)
    (hq : hasCollegialQuorum b.summoned b.present = true)
    (hthird : b.ballotNumber ≥ 3)
    (htie : b.topVotes = b.runnerUpVotes) :
    evaluateCollegialElection b = .electedSeniorByAgeOnTie b.topCandidateSeniorByAge := by
  have hnotlt : ¬ (b.ballotNumber < 3) := by omega
  have hnotgt : ¬ (b.topVotes > b.runnerUpVotes) := by omega
  have hnotgt2 : ¬ (b.runnerUpVotes > b.topVotes) := by omega
  simp [evaluateCollegialElection, hq, hnotlt, hnotgt, hnotgt2]

/-- Ballot state for non-electoral collegial decisions under c. 119 n. 2°. -/
structure CollegialMatterBallot where
  /-- 1-indexed scrutiny number (`≥ 2` enables presiding officer tie-breaker on equality). -/
  ballotNumber : Nat
  summoned : Nat
  present : Nat
  votesFor : Nat
  votesAgainst : Nat
  /-- True iff the presiding officer casts a tie-breaking vote in favor (c. 119 n. 2°). -/
  presidingOfficerBreaksTieInFavor : Bool
  deriving DecidableEq, Repr, BEq

/-- Outcome of a non-electoral collegial vote under c. 119 n. 2°. -/
inductive CollegialMatterOutcome where
  | noQuorum
  | approved
  | rejectedOrInconclusive
  deriving DecidableEq, Repr, BEq

/-- Evaluates a non-electoral collegial act under c. 119 n. 2°:
- Requires quorum (`hasCollegialQuorum`).
- Absolute majority of those present approves.
- If after two scrutinies (`ballotNumber ≥ 2`) votes are equal (`votesFor = votesAgainst`
  with `votesFor > 0`), the presiding officer can break the tie with a casting vote. -/
def evaluateCollegialOtherMatter (b : CollegialMatterBallot) : CollegialMatterOutcome :=
  if !hasCollegialQuorum b.summoned b.present then
    .noQuorum
  else if hasAbsoluteMajority b.present b.votesFor then
    .approved
  else if b.ballotNumber ≥ 2 && b.votesFor == b.votesAgainst && b.votesFor > 0 &&
      b.presidingOfficerBreaksTieInFavor then
    .approved
  else
    .rejectedOrInconclusive

/-- **c. 119 n. 2°**: After two scrutinies with equal votes, the presiding officer breaks
the tie with a casting vote. -/
theorem collegial_other_matter_presiding_breaks_tie_after_two_scrutinies
    (b : CollegialMatterBallot)
    (hq : hasCollegialQuorum b.summoned b.present = true)
    (h2 : b.ballotNumber ≥ 2)
    (htie : b.votesFor = b.votesAgainst)
    (hpos : b.votesFor > 0)
    (hpres : b.presidingOfficerBreaksTieInFavor = true) :
    evaluateCollegialOtherMatter b = .approved := by
  have hbeq : (b.votesFor == b.votesAgainst) = true := by simp [htie]
  unfold evaluateCollegialOtherMatter
  cases hm : hasAbsoluteMajority b.present b.votesFor <;>
    simp [hq, h2, hbeq, hpos, hpres]

/-- **c. 119 n. 2°**: On the first scrutiny (`ballotNumber = 1`), the presiding officer
cannot break a tie; a second scrutiny is required first. -/
theorem collegial_other_matter_no_tie_break_on_first_ballot
    (b : CollegialMatterBallot)
    (hq : hasCollegialQuorum b.summoned b.present = true)
    (h1 : b.ballotNumber = 1)
    (hnomaj : 2 * b.votesFor ≤ b.present) :
    evaluateCollegialOtherMatter b = .rejectedOrInconclusive := by
  have hnot : hasAbsoluteMajority b.present b.votesFor = false := by
    unfold hasAbsoluteMajority
    apply decide_eq_false
    omega
  simp [evaluateCollegialOtherMatter, hq, hnot, h1]

/-- **c. 119 n. 3° (*Quod omnes uti singulos tangit*)**: What affects all as individuals
must be approved by ALL (`approvingCount = totalAffected`). -/
def approvesMatterAffectingAllAsIndividuals (totalAffected approvingCount : Nat) : Bool :=
  decide (approvingCount = totalAffected)

/-- **c. 119 n. 3°**: Even a single dissenting individual (`approvingCount < totalAffected`)
blocks a collegial act that affects all members as individuals. -/
theorem single_dissent_blocks_matter_affecting_all_as_individuals
    (totalAffected approvingCount : Nat) (hlt : approvingCount < totalAffected) :
    approvesMatterAffectingAllAsIndividuals totalAffected approvingCount = false := by
  have hne : approvingCount ≠ totalAffected := by omega
  simp [approvesMatterAffectingAllAsIndividuals, hne]

/-- **c. 119 n. 3°**: Unanimous approval (`approvingCount = totalAffected`) satisfies the rule. -/
theorem unanimous_approval_passes_canon119_3 (n : Nat) :
    approvesMatterAffectingAllAsIndividuals n n = true := by
  simp [approvesMatterAffectingAllAsIndividuals]

/-! ## Section 4: Power of Governance, Subdelegation & *Ecclesia Supplet* (cc. 129–144) -/

/-- Canonical source/title of power of governance (c. 131 §§1–2). -/
inductive GovernancePowerKind where
  /-- Attached to an office by law and exercised in one's own name (c. 131 §2). -/
  | ordinaryProper
  /-- Attached to an office by law and exercised in another's name (c. 131 §2). -/
  | ordinaryVicarious
  /-- Granted directly to a person, not through an office (c. 131 §1). -/
  | delegated
  deriving DecidableEq, Repr, BEq

/-- True iff the power of governance is ordinary (attached to an office by law, c. 131 §1). -/
def GovernancePowerKind.isOrdinary : GovernancePowerKind → Bool
  | .ordinaryProper => true
  | .ordinaryVicarious => true
  | .delegated => false

/-- Threefold distinction of the power of governance (c. 135 §1). -/
inductive PowerBranch where
  | legislative
  | executive
  | judicial
  deriving DecidableEq, Repr, BEq

/-- Scope of delegated executive power (c. 137 §§1–3). -/
inductive DelegationScope where
  /-- Delegated for a single act or determinate acts (*ad actum*, c. 137 §1, §3). -/
  | singleAct
  /-- Delegated for all cases / a universality of cases (*ad universitatem casuum*, c. 137 §1, §3). -/
  | allCases
  deriving DecidableEq, Repr, BEq

/-- Habitual faculty lifecycle record (c. 132 §§1–2). -/
structure HabitualFaculty where
  grantedToOrdinary : Bool
  grantorAuthorityCeased : Bool
  expresslyRestrictedToGrantorTenure : Bool
  deriving DecidableEq, Repr, BEq

/-- **c. 132 §2**: Unless expressly provided otherwise, a habitual faculty granted to an
Ordinary does NOT cease when the right of the Ordinary who granted it ceases, and passes
to any Ordinary succeeding in governance. -/
def HabitualFaculty.remainsActive (hf : HabitualFaculty) : Bool :=
  if !hf.grantorAuthorityCeased then
    true
  else
    hf.grantedToOrdinary && !hf.expresslyRestrictedToGrantorTenure

/-- **c. 132 §2**: A habitual faculty granted to an Ordinary survives the cessation of the
grantor's office unless expressly restricted. -/
theorem habitual_faculty_of_ordinary_survives_grantor_cessation (hf : HabitualFaculty)
    (hord : hf.grantedToOrdinary = true)
    (hnres : hf.expresslyRestrictedToGrantorTenure = false) :
    hf.remainsActive = true := by
  unfold HabitualFaculty.remainsActive
  cases hf.grantorAuthorityCeased <;> simp [hord, hnres]

/-- Context for evaluating whether a delegate acts validly within mandate limits (c. 133 §1). -/
structure DelegatedMandateExecution where
  exceedsMatterLimits : Bool
  exceedsPersonLimits : Bool
  deriving DecidableEq, Repr, BEq

/-- **c. 133 §1**: A delegate who exceeds the limits of the mandate with respect to either
matters or persons acts invalidly (*nihil agit*). -/
def evaluateDelegatedExecution (exec : DelegatedMandateExecution) : Validity :=
  if exec.exceedsMatterLimits || exec.exceedsPersonLimits then .invalid else .valid

theorem delegate_exceeding_mandate_acts_invalidly (exec : DelegatedMandateExecution)
    (h : exec.exceedsMatterLimits = true ∨ exec.exceedsPersonLimits = true) :
    evaluateDelegatedExecution exec = .invalid := by
  rcases h with h | h <;> simp [evaluateDelegatedExecution, h]

/-- Request to subdelegate executive power of governance under c. 137 §§2–4. -/
structure SubdelegationRequest where
  /-- Authority that originally delegated the executive power (Apostolic See vs. lower ordinary). -/
  originalDelegator : AuthorityLevel
  /-- Scope of the power received by the current delegate (`allCases` vs. `singleAct`). -/
  receivedScope : DelegationScope
  /-- Scope of the proposed subdelegation (`allCases` vs. `singleAct`). -/
  requestedSubdelegationScope : DelegationScope
  /-- True iff the current holder already received the power by *subdelegation* (c. 137 §4). -/
  alreadySubdelegated : Bool
  /-- True iff the delegate was chosen for personal qualifications (*industria personae*, c. 137 §2). -/
  chosenForPersonalQualifications : Bool
  /-- True iff subdelegation was expressly forbidden by the delegator (c. 137 §2). -/
  subdelegationForbidden : Bool
  /-- True iff the delegator expressly granted permission to subdelegate (c. 137 §§3–4). -/
  expresslyPermittedByDelegator : Bool
  deriving DecidableEq, Repr, BEq

/-- Evaluates whether subdelegation is canonically valid under **c. 137 §§2–4**:
- If expressly forbidden, invalid.
- **§4**: Subdelegated power CANNOT be subdelegated again unless expressly granted by the delegator.
- **§2**: Power delegated by the **Apostolic See** can be subdelegated (for single act or all cases)
  unless the delegate was chosen for personal qualifications (*industria personae*) or it was forbidden.
- **§3**: Power delegated by a **lower authority** having ordinary power:
  * If delegated for **all cases**, may be subdelegated ONLY for **individual cases** (`singleAct`)
    (unless expressly permitted for all cases);
  * If delegated for a **single/determinate act**, CANNOT be subdelegated unless expressly granted. -/
def canSubdelegate (req : SubdelegationRequest) : Bool :=
  if req.subdelegationForbidden then
    false
  else if req.alreadySubdelegated then
    req.expresslyPermittedByDelegator
  else if req.originalDelegator == .apostolicSee then
    !req.chosenForPersonalQualifications
  else
    match req.receivedScope, req.requestedSubdelegationScope with
    | .allCases, .singleAct => true
    | .allCases, .allCases => req.expresslyPermittedByDelegator
    | .singleAct, _ => req.expresslyPermittedByDelegator

/-- **c. 137 §2**: Power delegated by the Apostolic See can be subdelegated (for either a
single act or all cases) when not already subdelegated, not forbidden, and not granted
*industria personae*. -/
theorem apostolic_see_delegation_freely_subdelegable (req : SubdelegationRequest)
    (hsee : req.originalDelegator = .apostolicSee)
    (hnforb : req.subdelegationForbidden = false)
    (hnsub : req.alreadySubdelegated = false)
    (hnpers : req.chosenForPersonalQualifications = false) :
    canSubdelegate req = true := by
  have hseeBool : (req.originalDelegator == .apostolicSee) = true := by rw [hsee]; rfl
  simp [canSubdelegate, hnforb, hnsub, hseeBool, hnpers]

/-- **c. 137 §2**: Even Apostolic See delegation cannot be subdelegated if the delegate was
chosen for personal qualifications (*industria personae*) or subdelegation was forbidden. -/
theorem apostolic_see_personal_or_forbidden_not_subdelegable (req : SubdelegationRequest)
    (hsee : req.originalDelegator = .apostolicSee)
    (hnsub : req.alreadySubdelegated = false)
    (hblock : req.chosenForPersonalQualifications = true ∨ req.subdelegationForbidden = true) :
    canSubdelegate req = false := by
  have hseeBool : (req.originalDelegator == .apostolicSee) = true := by rw [hsee]; rfl
  rcases hblock with hp | hf
  · unfold canSubdelegate
    cases req.subdelegationForbidden <;> simp [hnsub, hseeBool, hp]
  · simp [canSubdelegate, hf]

/-- **c. 137 §3**: Power delegated by a lower ordinary for a universality of cases (`allCases`)
may be subdelegated for an individual case (`singleAct`), but NOT for all cases without
express permission. -/
theorem lower_ordinary_allCases_subdelegable_only_for_singleAct (req : SubdelegationRequest)
    (hnotsee : req.originalDelegator ≠ .apostolicSee)
    (hnforb : req.subdelegationForbidden = false)
    (hnsub : req.alreadySubdelegated = false)
    (hall : req.receivedScope = .allCases)
    (hnexp : req.expresslyPermittedByDelegator = false) :
    canSubdelegate { req with requestedSubdelegationScope := .singleAct } = true ∧
    canSubdelegate { req with requestedSubdelegationScope := .allCases } = false := by
  have hseeBool : (req.originalDelegator == .apostolicSee) = false := by
    cases hd : req.originalDelegator
    · exact absurd hd hnotsee
    · rfl
    · rfl
    · rfl
    · rfl
    · rfl
  simp [canSubdelegate, hnforb, hnsub, hseeBool, hall, hnexp]

/-- **c. 137 §3**: Power delegated by a lower authority for a single or determinate act
CANNOT be subdelegated without express permission of the delegator. -/
theorem lower_ordinary_singleAct_cannot_subdelegate_without_express_grant (req : SubdelegationRequest)
    (hnotsee : req.originalDelegator ≠ .apostolicSee)
    (hsingle : req.receivedScope = .singleAct)
    (hnexp : req.expresslyPermittedByDelegator = false) :
    canSubdelegate req = false := by
  have hseeBool : (req.originalDelegator == .apostolicSee) = false := by
    cases hd : req.originalDelegator
    · exact absurd hd hnotsee
    · rfl
    · rfl
    · rfl
    · rfl
    · rfl
  unfold canSubdelegate
  cases req.subdelegationForbidden
  · cases req.alreadySubdelegated
    · simp [hseeBool, hsingle, hnexp]
    · simp [hnexp]
  · rfl

/-- **c. 137 §4**: No subdelegated power can be subdelegated again (*subdelegata potestas non
potest subdelegari*) unless expressly granted by the original delegator. -/
theorem subdelegated_power_cannot_be_resubdelegated_without_express_grant (req : SubdelegationRequest)
    (hsub : req.alreadySubdelegated = true)
    (hnexp : req.expresslyPermittedByDelegator = false) :
    canSubdelegate req = false := by
  unfold canSubdelegate
  cases req.subdelegationForbidden <;> simp [hsub, hnexp]

/-! ### *Ecclesia Supplet* (c. 144 §§1–2) -/

/-- Canonical triggering ground for *Ecclesia supplet* under c. 144 §1. -/
inductive SupplyGround where
  /-- Neither common error nor positive and probable doubt is present. -/
  | none
  /-- Common error of fact (*error communis facti*, c. 144 §1). -/
  | commonErrorOfFact
  /-- Common error of law (*error communis iuris*, c. 144 §1). -/
  | commonErrorOfLaw
  /-- Positive and probable doubt of law (*dubium positivum et probabile iuris*, c. 144 §1). -/
  | positiveProbableDoubtOfLaw
  /-- Positive and probable doubt of fact (*dubium positivum et probabile facti*, c. 144 §1). -/
  | positiveProbableDoubtOfFact
  deriving DecidableEq, Repr, BEq

/-- True iff the ground triggers *Ecclesia supplet* under c. 144 §1. -/
def SupplyGround.triggersSupply : SupplyGround → Bool
  | .none => false
  | .commonErrorOfFact => true
  | .commonErrorOfLaw => true
  | .positiveProbableDoubtOfLaw => true
  | .positiveProbableDoubtOfFact => true

/-- Governance power or sacramental faculty for which *Ecclesia supplet* is evaluated (c. 144 §§1–2). -/
inductive SuppliedTarget where
  /-- Executive power of governance in the external or internal forum (c. 144 §1). -/
  | executiveGovernance (externalForum : Bool)
  /-- Legislative power (NOT supplied by c. 144 §1). -/
  | legislativePower
  /-- Judicial power (NOT supplied by c. 144 §1). -/
  | judicialPower
  /-- Faculty to administer Confirmation (cc. 882, 883 — supplied per c. 144 §2). -/
  | confirmationFaculty
  /-- Faculty to hear confessions / absolve in Penance (c. 966 — supplied per c. 144 §2). -/
  | penanceFaculty
  /-- Delegated faculty to assist at Marriage (c. 1111 §1 — supplied per c. 144 §2). -/
  | marriageAssistanceFaculty
  deriving DecidableEq, Repr, BEq

/-- Evaluates whether the Church supplies the missing power or faculty under **c. 144 §§1–2**. -/
def ecclesiaSupplet (ground : SupplyGround) (target : SuppliedTarget) : Bool :=
  if !ground.triggersSupply then
    false
  else
    match target with
    | .executiveGovernance _ => true
    | .confirmationFaculty => true
    | .penanceFaculty => true
    | .marriageAssistanceFaculty => true
    | .legislativePower => false
    | .judicialPower => false

/-- **c. 144 §1**: In common error (fact or law) or positive and probable doubt (law or fact),
the Church supplies executive power of governance for BOTH the external and internal forum. -/
theorem ecclesia_supplet_executive_both_fora (ground : SupplyGround) (h : ground ≠ .none) :
    ecclesiaSupplet ground (.executiveGovernance true) = true ∧
    ecclesiaSupplet ground (.executiveGovernance false) = true := by
  cases ground
  · exact absurd rfl h
  · exact ⟨rfl, rfl⟩
  · exact ⟨rfl, rfl⟩
  · exact ⟨rfl, rfl⟩
  · exact ⟨rfl, rfl⟩

/-- **c. 144 §2**: Under common error or positive and probable doubt, the Church supplies the
faculties for Confirmation (cc. 882–883), Penance (c. 966), and Marriage assistance (c. 1111 §1). -/
theorem ecclesia_supplet_sacramental_faculties (ground : SupplyGround) (h : ground ≠ .none) :
    ecclesiaSupplet ground .confirmationFaculty = true ∧
    ecclesiaSupplet ground .penanceFaculty = true ∧
    ecclesiaSupplet ground .marriageAssistanceFaculty = true := by
  cases ground
  · exact absurd rfl h
  · exact ⟨rfl, rfl, rfl⟩
  · exact ⟨rfl, rfl, rfl⟩
  · exact ⟨rfl, rfl, rfl⟩
  · exact ⟨rfl, rfl, rfl⟩

/-- **c. 144 §1**: *Ecclesia supplet* applies specifically to executive power and c. 144 §2
faculties, and does NOT supply legislative or judicial power. -/
theorem ecclesia_supplet_does_not_supply_legislative_or_judicial (ground : SupplyGround) :
    ecclesiaSupplet ground .legislativePower = false ∧
    ecclesiaSupplet ground .judicialPower = false := by
  cases ground <;> exact ⟨rfl, rfl⟩

/-- **c. 144**: Absent both common error and positive/probable doubt, the Church does not supply. -/
theorem ecclesia_supplet_requires_ground (target : SuppliedTarget) :
    ecclesiaSupplet .none target = false := rfl

/-! ## Section 5: Canonical Elections & Postulation (cc. 164–183) -/

/-- Grounds rendering a person legally incapable of voting in a canonical election (c. 171 §1). -/
inductive VoterIncapacityGround where
  /-- c. 171 §1 n. 1°: Incapable of a human act (lacks use of reason). -/
  | incapableOfHumanAct
  /-- c. 171 §1 n. 2°: Lacks active voice. -/
  | lacksActiveVoice
  /-- c. 171 §1 n. 3°: Under an imposed or declared penalty of excommunication. -/
  | imposedOrDeclaredExcommunication
  /-- c. 171 §1 n. 4°: Notoriously defected from communion with the Church. -/
  | notoriousDefectionFromCommunion
  deriving DecidableEq, Repr, BEq

/-- Context for evaluating an individual ballot cast in a canonical election (cc. 171–172). -/
structure SingleVoteContext where
  /-- Optional c. 171 §1 incapacity of the voter. -/
  voterIncapacity : Option VoterIncapacityGround
  /-- c. 172 §1 n. 1°: Vote is free (not coerced directly/indirectly by grave fear or deceit). -/
  isFree : Bool
  /-- c. 172 §1 n. 2°: Vote is secret. -/
  isSecret : Bool
  /-- c. 172 §1 n. 2°: Vote is certain, absolute, and determinate. -/
  isCertainAndDeterminate : Bool
  /-- c. 172 §2: True iff conditions were attached before election (treated as non-existent!). -/
  hasAttachedCondition : Bool
  deriving DecidableEq, Repr, BEq

/-- Evaluates the validity of a single vote under cc. 171–172.
Notice c. 172 §2: conditions attached to a vote before an election are considered non-existent
and do NOT invalidate an otherwise valid vote. -/
def evaluateSingleVote (v : SingleVoteContext) : Validity :=
  if v.voterIncapacity.isSome then
    .invalid
  else if !v.isFree || !v.isSecret || !v.isCertainAndDeterminate then
    .invalid
  else
    .valid

/-- **c. 171 §1**: Any vote cast by an incapable voter (any of the 4 c. 171 §1 grounds) is null. -/
theorem incapable_voter_vote_null (v : SingleVoteContext) (g : VoterIncapacityGround)
    (h : v.voterIncapacity = some g) :
    evaluateSingleVote v = .invalid := by
  simp [evaluateSingleVote, h]

/-- **c. 172 §1**: A vote that is unfree (coerced by grave fear/deceit), not secret, or
uncertain/indeterminate is invalid. -/
theorem defective_vote_invalid (v : SingleVoteContext)
    (h : v.isFree = false ∨ v.isSecret = false ∨ v.isCertainAndDeterminate = false) :
    evaluateSingleVote v = .invalid := by
  unfold evaluateSingleVote
  cases v.voterIncapacity
  · rcases h with h | h | h <;> simp [h]
  · rfl

/-- **c. 172 §2**: Conditions attached to a vote prior to an election are considered
non-existent and do not invalidate an otherwise valid vote. -/
theorem attached_condition_considered_nonexistent (v : SingleVoteContext)
    (hcap : v.voterIncapacity = none)
    (hfree : v.isFree = true) (hsec : v.isSecret = true) (hcert : v.isCertainAndDeterminate = true) :
    evaluateSingleVote v = .valid := by
  simp [evaluateSingleVote, hcap, hfree, hsec, hcert]

/-- **c. 171 §2**: Admission of an incapable voter invalidates only that voter's ballot; the
election remains valid if subtracting those null votes still leaves the elected candidate
with an absolute majority of the remaining valid electors. -/
def electionSurvivesIncapableVotes (presentVotes invalidVotesAdmitted candidateVotes : Nat) : Bool :=
  decide (invalidVotesAdmitted ≤ candidateVotes ∧
          invalidVotesAdmitted ≤ presentVotes ∧
          2 * (candidateVotes - invalidVotesAdmitted) > (presentVotes - invalidVotesAdmitted))

/-- **c. 171 §2**: If a candidate retains a strict majority after subtracting an admitted
incapable vote, the election stands valid. -/
theorem canon171_2_election_stands_if_majority_survives
    (present invalid cand : Nat)
    (h1 : invalid ≤ cand) (h2 : invalid ≤ present)
    (hmaj : 2 * (cand - invalid) > present - invalid) :
    electionSurvivesIncapableVotes present invalid cand = true := by
  simp [electionSurvivesIncapableVotes, h1, h2, hmaj]

/-- Complete canonical election record (cc. 119 n. 1°, 149 §3, 166 §3, 172, 173 §3). -/
structure ElectionContext where
  /-- Total electors having a right to be summoned (c. 166). -/
  totalSummoned : Nat
  /-- Number of electors who were overlooked in convocation (c. 166 §3). -/
  overlookedVoters : Nat
  /-- True iff all overlooked electors actually attended anyway (c. 166 §3 exception). -/
  allOverlookedAttended : Bool
  /-- Electors actually present and participating (c. 173 §3). -/
  votersPresent : Nat
  /-- Total ballots/votes counted in the scrutiny (c. 173 §3). -/
  ballotsCast : Nat
  /-- True iff the election was tainted by simony (cc. 149 §3, 172). -/
  simony : Bool
  /-- True iff votes satisfied c. 172 §1 (free, secret, certain, determinate). -/
  votesValidUnderCanon172 : Bool
  /-- Collegial ballot numbers (c. 119 n. 1°). -/
  ballotNumber : Nat
  topVotes : Nat
  runnerUpVotes : Nat
  topCandidateSeniorByAge : Bool
  deriving DecidableEq, Repr, BEq

/-- Structured outcome of evaluating a canonical election (cc. 164–179). -/
inductive ElectionResult where
  /-- c. 166 §3: More than 1/3 of electors overlooked (and not all attended) → null *ipso iure*. -/
  | nullOverOneThirdOverlooked
  /-- c. 173 §3: Number of ballots cast exceeds number of electors present → voting act is null. -/
  | nullVotesExceedElectors
  /-- c. 149 §3 / c. 172: Simony invalidates provision by election *ipso iure*. -/
  | nullSimony
  /-- c. 172 §1: Votes lacked freedom, secrecy, or determinacy. -/
  | nullDefectiveVotes
  /-- Procedurally valid scrutiny evaluated under c. 119 n. 1°. -/
  | scrutinized (outcome : CollegialElectionOutcome)
  deriving DecidableEq, Repr, BEq

/-- Evaluates the canonical validity and result of an election under cc. 119 n. 1°, 149 §3,
166 §3, 172, and 173 §3. -/
def evaluateElection (e : ElectionContext) : ElectionResult :=
  if 3 * e.overlookedVoters > e.totalSummoned && !e.allOverlookedAttended then
    .nullOverOneThirdOverlooked
  else if e.ballotsCast > e.votersPresent then
    .nullVotesExceedElectors
  else if e.simony then
    .nullSimony
  else if !e.votesValidUnderCanon172 then
    .nullDefectiveVotes
  else
    .scrutinized (evaluateCollegialElection {
      ballotNumber := e.ballotNumber
      summoned := e.totalSummoned
      present := e.votersPresent
      topVotes := e.topVotes
      runnerUpVotes := e.runnerUpVotes
      topCandidateSeniorByAge := e.topCandidateSeniorByAge
    })

/-- **c. 166 §3**: If more than one-third of the electors were overlooked (and did not all
attend), the election is null *ipso iure*. -/
theorem election_null_if_over_one_third_overlooked (e : ElectionContext)
    (hover : 3 * e.overlookedVoters > e.totalSummoned)
    (hnatt : e.allOverlookedAttended = false) :
    evaluateElection e = .nullOverOneThirdOverlooked := by
  simp [evaluateElection, hover, hnatt]

/-- **c. 173 §3**: If the number of ballots cast exceeds the number of electors present,
the act of voting is null (when not already null under c. 166 §3). -/
theorem election_null_if_ballots_exceed_voters (e : ElectionContext)
    (hnover : ¬ (3 * e.overlookedVoters > e.totalSummoned) ∨ e.allOverlookedAttended = true)
    (hexceed : e.ballotsCast > e.votersPresent) :
    evaluateElection e = .nullVotesExceedElectors := by
  have hcond : (decide (3 * e.overlookedVoters > e.totalSummoned) && !e.allOverlookedAttended) = false := by
    rcases hnover with h | h <;> simp [h]
  unfold evaluateElection
  simp [hcond, hexceed]

/-- **cc. 149 §3, 172**: An election tainted by simony never produces a valid `scrutinized` result. -/
theorem election_simony_never_valid (e : ElectionContext) (out : CollegialElectionOutcome)
    (hsim : e.simony = true) :
    evaluateElection e ≠ .scrutinized out := by
  unfold evaluateElection
  split
  · intro h; cases h
  · split
    · intro h; cases h
    · intro h; cases h

/-! ### Canonical Postulation (cc. 180–183) -/

/-- Context for evaluating canonical postulation of an impeded candidate (cc. 180–183). -/
structure PostulationContext where
  /-- Total valid votes cast in the scrutiny (`totalValidVotes > 0`). -/
  totalValidVotes : Nat
  /-- Votes cast explicitly for postulating the candidate (c. 181 §1). -/
  votesForCandidate : Nat
  /-- c. 180 §1: Impediment is canonically dispensable. -/
  impedimentDispensable : Bool
  /-- c. 180 §1: Dispensation from this impediment is customarily granted. -/
  impedimentCustomarilyDispensed : Bool
  /-- c. 181 §2: Ballots express postulation ("I postulate" or "I elect or postulate"). -/
  expressesPostulationIntent : Bool
  /-- c. 182 §§1–2: Sent by presiding officer to competent authority within 8 useful days. -/
  sentWithinEightUsefulDays : Bool
  /-- c. 182 §§3–4: Competent authority has granted dispensation and admitted the postulation. -/
  admittedByCompetentAuthority : Bool
  deriving DecidableEq, Repr, BEq

/-- Structured outcome of evaluating a postulation under cc. 180–183. -/
inductive PostulationOutcome where
  /-- c. 180 §1: Candidate's impediment is not dispensable or not customarily dispensed. -/
  | invalidImpedimentNotPostulable
  /-- c. 181 §1: Failed to achieve the mandatory ≥ 2/3 supermajority (`3 * votes ≥ 2 * total`). -/
  | invalidInsufficientSupermajority
  /-- c. 181 §2: Ballots did not express postulation. -/
  | invalidNoPostulationIntent
  /-- c. 182 §2: Not transmitted within 8 useful days → null *ipso iure*. -/
  | invalidLateSubmission
  /-- c. 182 §3: Validly postulated and submitted, but authority has not admitted it (no right acquired). -/
  | notAdmittedNoRightAcquired
  /-- cc. 180–183: Validly postulated with ≥ 2/3 votes, timely submitted, and admitted by authority. -/
  | validAndAdmitted
  deriving DecidableEq, Repr, BEq

/-- Exact integer check for the c. 181 §1 two-thirds supermajority threshold:
`totalValidVotes > 0 ∧ 3 * votesForCandidate ≥ 2 * totalValidVotes`. -/
def meetsTwoThirdsSupermajority (totalValidVotes votesForCandidate : Nat) : Bool :=
  decide (totalValidVotes > 0 ∧ votesForCandidate ≤ totalValidVotes ∧
          3 * votesForCandidate ≥ 2 * totalValidVotes)

/-- Evaluates a canonical postulation under cc. 180–183. -/
def evaluatePostulation (p : PostulationContext) : PostulationOutcome :=
  if !p.impedimentDispensable || !p.impedimentCustomarilyDispensed then
    .invalidImpedimentNotPostulable
  else if !p.expressesPostulationIntent then
    .invalidNoPostulationIntent
  else if !meetsTwoThirdsSupermajority p.totalValidVotes p.votesForCandidate then
    .invalidInsufficientSupermajority
  else if !p.sentWithinEightUsefulDays then
    .invalidLateSubmission
  else if !p.admittedByCompetentAuthority then
    .notAdmittedNoRightAcquired
  else
    .validAndAdmitted

/-- **c. 180 §1**: Postulation is impossible when the impediment is undispensable or not
customarily dispensed. -/
theorem postulation_requires_dispensable_impediment (p : PostulationContext)
    (h : p.impedimentDispensable = false ∨ p.impedimentCustomarilyDispensed = false) :
    evaluatePostulation p = .invalidImpedimentNotPostulable := by
  rcases h with h | h <;> simp [evaluatePostulation, h]

/-- **c. 181 §1**: Any vote share strictly below two-thirds (`3 * votes < 2 * total`) can
NEVER effect a valid postulation. -/
theorem postulation_below_two_thirds_never_valid (p : PostulationContext)
    (hbelow : 3 * p.votesForCandidate < 2 * p.totalValidVotes) :
    evaluatePostulation p ≠ .validAndAdmitted := by
  have hnot23 : meetsTwoThirdsSupermajority p.totalValidVotes p.votesForCandidate = false := by
    unfold meetsTwoThirdsSupermajority
    apply decide_eq_false
    omega
  unfold evaluatePostulation
  split
  · decide
  · split
    · decide
    · simp [hnot23]

/-- **c. 182 §2**: A postulation not transmitted to the competent authority within eight
useful days is invalid *ipso iure* and never becomes `validAndAdmitted`. -/
theorem postulation_late_submission_invalid (p : PostulationContext)
    (hlate : p.sentWithinEightUsefulDays = false) :
    evaluatePostulation p ≠ .validAndAdmitted := by
  unfold evaluatePostulation
  split
  · decide
  · split
    · decide
    · split
      · decide
      · simp [hlate]

/-- **c. 182 §3**: Postulation alone confers no right on the candidate unless admitted by
the competent authority. -/
theorem postulation_requires_authority_admission (p : PostulationContext)
    (hnadm : p.admittedByCompetentAuthority = false) :
    evaluatePostulation p ≠ .validAndAdmitted := by
  unfold evaluatePostulation
  split
  · decide
  · split
    · decide
    · split
      · decide
      · split
        · decide
        · simp [hnadm]

/-- **cc. 180–183**: When all statutory requirements hold — dispensable/customarily dispensed
impediment, postulation intent, ≥ 2/3 supermajority, timely submission within 8 useful days,
and admission by competent authority — postulation takes valid canonical effect. -/
theorem postulation_valid_when_all_requirements_met (p : PostulationContext)
    (hdisp : p.impedimentDispensable = true)
    (hcust : p.impedimentCustomarilyDispensed = true)
    (hint : p.expressesPostulationIntent = true)
    (hpos : p.totalValidVotes > 0)
    (hle : p.votesForCandidate ≤ p.totalValidVotes)
    (h23 : 3 * p.votesForCandidate ≥ 2 * p.totalValidVotes)
    (h8d : p.sentWithinEightUsefulDays = true)
    (hadm : p.admittedByCompetentAuthority = true) :
    evaluatePostulation p = .validAndAdmitted := by
  have hmaj : meetsTwoThirdsSupermajority p.totalValidVotes p.votesForCandidate = true := by
    simp [meetsTwoThirdsSupermajority, hpos, hle, h23]
  simp [evaluatePostulation, hdisp, hcust, hint, hmaj, h8d, hadm]

/-- **c. 181 §1 (Exact Supermajority Boundary)**: For 9 electors, 6 votes (2/3) satisfies
postulation while 5 votes (5/9 < 2/3, though an absolute majority!) fails postulation. -/
theorem postulation_two_thirds_boundary_nine_voters :
    meetsTwoThirdsSupermajority 9 6 = true ∧
    meetsTwoThirdsSupermajority 9 5 = false ∧
    hasAbsoluteMajority 9 5 = true := by
  decide

end CanonLaw.GovernanceAndElections
