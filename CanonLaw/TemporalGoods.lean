import CanonLaw.Basic

/-!
# Book V: The Temporal Goods of the Church (`CanonLaw.TemporalGoods`)

Formalization of Book V (*De bonis Ecclesiae temporalibus*, cc. 1254–1310) of the
1983 Code of Canon Law (*Codex Iuris Canonici*, CIC), incorporating Book I c. 127
collegial advice/consent rules, Book I cc. 108–109 kinship definitions, and noting
the 2022 *motu proprio* *Competentias quasdam decernere* amendments to cc. 1308 and 1310:

- **Section 1: Juridic Persons & Ecclesiastical Goods (cc. 1254–1258, 1273)** —
  Proper purposes of temporal goods (c. 1254 §2), distinction between public and
  private juridic persons (c. 1257 §§1–2), ecclesiastical-good scope, and the supreme
  stewardship of the Roman Pontiff (c. 1273).
- **Section 2: Administration of Ecclesiastical Goods (cc. 1273–1289; c. 127 §§1–2)** —
  Collegial absolute-majority consent vs. obligatory consultation (c. 127 §§1–2),
  Diocesan Bishop acts of ordinary, greater-importance, and extraordinary
  administration (c. 1277), subordinate administrators exceeding ordinary
  administration without prior written faculty from the Ordinary (c. 1281 §1),
  and juridic person liability and recourse (c. 1281 §3).
- **Section 3: Alienation of Ecclesiastical Goods & Contracts (cc. 1290–1298)** —
  Episcopal Conference `minSum`/`maxSum` thresholds, stable patrimony (c. 1291),
  patrimony-worsening transactions (c. 1295), Diocesan Bishop + Finance Council +
  College of Consultors + interested parties consent (c. 1292 §1), Holy See
  permission for sums exceeding `maxSum`, *ex-voto* gifts, or artistically/historically
  precious assets (c. 1292 §2), divisible-asset anti-evasion disclosure rule
  (c. 1292 §3), liceity requirements of just cause and written expert appraisal
  (c. 1293 §§1–2, c. 1292 §4, c. 1294 §1), personal/real restitutory action for
  canonically invalid yet civilly valid alienations (c. 1296), and the conflict-of-interest
  self-dealing and 4th-degree consanguinity/affinity prohibition (c. 1298).
- **Section 4: Pious Wills & Pious Foundations (cc. 1299–1310)** —
  Capacity to dispose *inter vivos* or *mortis causa* (c. 1299), faithful execution
  of donor's will (c. 1300), nullity of clauses restricting the Ordinary's vigilance
  (c. 1301 §3), reduction of Mass obligations under 1983 CIC c. 1308 §§1–4 and the
  2022 *Competentias quasdam decernere* revision, and equitable reduction, moderation,
  or commutation of other pious causes under c. 1310.
- **Section 6: Acquisition of Goods, Offerings, Taxation & Temporal Prescription (cc. 1259–1272)** —
  Ordinary and extraordinary diocesan taxation (c. 1263), special collections and
  the mendicant religious distinction (c. 1265 §§1–2), voluntary offering presumptions,
  refusal/acceptance restrictions, and designated-purpose binding (c. 1267 §§1–3),
  sacred-object prescription rules (c. 1269), and 100-year / 30-year prescription
  periods for ecclesiastical property (c. 1270).
- **Section 7: Clergy Sustenance, Social Security & Inter-Diocesan Funds (cc. 1274–1275)** —
  Diocesan clergy support institute (c. 1274 §1), Episcopal Conference social
  security institute (c. 1274 §2), diocesan common fund and poorer-diocese solidarity
  (c. 1274 §3), federated/associative fulfillment (c. 1274 §4), civil recognition
  (c. 1274 §5), and inter-diocesan agreed norms (c. 1275).
- **Section 8: *Canonizatio Legis Civilis*, Patrimonial Worsening & Leasing (cc. 1290, 1295, 1297)** —
  Canonization of territorial civil contract law subject to divine law, contrary
  canon law, and c. 1547 witness proof (c. 1290); full inheritance of cc. 1291–1294
  alienation safeguards by any transaction worsening patrimonial condition such as
  mortgages, long-term debt, guarantees, or encumbrances (c. 1295); and Episcopal
  Conference leasing norms integrated with c. 1298 kinship bars (c. 1297).

All definitions use pure Lean 4 standard library types with zero external dependencies.
-/

namespace CanonLaw.TemporalGoods

open CanonLaw

/-! ## Section 1: Juridic Persons & Ecclesiastical Goods (cc. 1254–1258, 1273) -/

/-- Proper purposes for which the Catholic Church has the innate right to acquire,
retain, administer, and alienate temporal goods (c. 1254 §§1–2). -/
inductive EcclesiasticalPurpose where
  /-- Ordering of divine worship (c. 1254 §2). -/
  | divineWorship
  /-- Providing decent support for the clergy and other ministers (c. 1254 §2). -/
  | supportOfClergyAndMinisters
  /-- Carrying out works of the sacred apostolate (c. 1254 §2). -/
  | sacredApostolate
  /-- Carrying out works of charity, especially toward the needy (c. 1254 §2). -/
  | charityTowardNeedy
  deriving DecidableEq, Repr, BEq

/-- Classification of a juridic person capable of owning temporal goods
(cc. 1255–1258, 1292 §1). -/
inductive JuridicPersonKind where
  /-- The universal Church (cc. 1255, 1257 §1). -/
  | universalChurch
  /-- The Apostolic See (cc. 1255, 1257 §1). -/
  | apostolicSee
  /-- A diocese or other public juridic person subject to the diocesan bishop
  (cc. 1257 §1, 1276 §1, 1292 §1). -/
  | publicDiocesanOrSubject
  /-- A public juridic person not subject to the diocesan bishop, whose own
  statutes determine the competent authority for alienation (cc. 1257 §1, 1292 §1). -/
  | publicNonSubject
  /-- A private juridic person whose temporal goods are governed by its own
  statutes rather than Book V unless expressly provided (c. 1257 §2). -/
  | privateJuridicPerson
  deriving DecidableEq, Repr, BEq

namespace JuridicPersonKind

/-- Returns `true` iff the juridic person is a public juridic person (or the
universal Church / Apostolic See), whose temporal goods constitute
*ecclesiastical goods* (*bona ecclesiastica*) under c. 1257 §1 and c. 1258. -/
def isPublic : JuridicPersonKind → Bool
  | .universalChurch => true
  | .apostolicSee => true
  | .publicDiocesanOrSubject => true
  | .publicNonSubject => true
  | .privateJuridicPerson => false

/-- Returns `true` iff the juridic person is a diocese or a public juridic
person subject to the diocesan bishop (cc. 1276 §1, 1292 §1). -/
def isSubjectToDiocesanBishop : JuridicPersonKind → Bool
  | .publicDiocesanOrSubject => true
  | .universalChurch => false
  | .apostolicSee => false
  | .publicNonSubject => false
  | .privateJuridicPerson => false

theorem isSubjectToDiocesanBishop_implies_isPublic (k : JuridicPersonKind) :
    k.isSubjectToDiocesanBishop = true → k.isPublic = true := by
  cases k <;> simp [isSubjectToDiocesanBishop, isPublic]

end JuridicPersonKind

/-- Nature of a temporal asset relevant to c. 1292 §2 special alienation protections. -/
inductive AssetNature where
  /-- Ordinary temporal asset with no special votive or artistic/historical status. -/
  | ordinaryAsset
  /-- Thing given to the Church by vow (*ex voto*, c. 1292 §2). -/
  | exVotoGift
  /-- Object precious for artistic or historical reasons (c. 1292 §2). -/
  | preciousArtisticOrHistorical
  deriving DecidableEq, Repr, BEq

namespace AssetNature

/-- Returns `true` iff the asset enjoys special c. 1292 §2 protection requiring
Holy See permission for valid alienation regardless of monetary value. -/
def hasSpecialCanon1292Protection : AssetNature → Bool
  | .ordinaryAsset => false
  | .exVotoGift => true
  | .preciousArtisticOrHistorical => true

end AssetNature

/-- A temporal good owned by a juridic person (cc. 1255–1257, 1291–1292, 1298). -/
structure TemporalGood where
  /-- Juridic person that legitimately owns the asset (c. 1256). -/
  owner : JuridicPersonKind
  /-- Monetary valuation of the asset in regional currency units (cc. 1291–1292). -/
  value : Nat
  /-- True iff lawfully designated as part of the stable patrimony (c. 1291). -/
  isStablePatrimony : Bool
  /-- Whether the asset is ordinary, an *ex-voto* gift, or artistically/historically
  precious (c. 1292 §2). -/
  nature : AssetNature := .ordinaryAsset
  /-- True iff the asset is of minimal/little value (*res minimi momenti*, c. 1298). -/
  isMinimalValue : Bool := false
  /-- True iff a canon or statute expressly subjects a private juridic person's
  good to Book V provisions (*nisi aliud expresse caveatur*, c. 1257 §2). -/
  expresslySubjectedToBookV : Bool := false
  deriving DecidableEq, Repr, BEq

namespace TemporalGood

/-- Under c. 1257 §1, ONLY temporal goods belonging to the universal Church,
the Apostolic See, or other public juridic persons are *ecclesiastical goods*. -/
def isEcclesiasticalGood (g : TemporalGood) : Bool :=
  g.owner.isPublic

/-- Under c. 1257 §§1–2, ecclesiastical goods are governed by Book V and their
own statutes, whereas temporal goods of a private juridic person are governed by
their own statutes and NOT by Book V unless expressly provided. -/
def governedByBookV (g : TemporalGood) : Bool :=
  g.isEcclesiasticalGood || g.expresslySubjectedToBookV

end TemporalGood

/-- Under c. 1257 §1, temporal goods of a private juridic person are NEVER
ecclesiastical goods (*bona ecclesiastica*). -/
theorem private_juridic_person_goods_not_ecclesiastical (g : TemporalGood)
    (hpriv : g.owner = .privateJuridicPerson) :
    g.isEcclesiasticalGood = false := by
  simp [TemporalGood.isEcclesiasticalGood, hpriv, JuridicPersonKind.isPublic]

/-- Under c. 1257 §2, temporal goods of a private juridic person are NOT governed
by Book V unless other provision is expressly made. -/
theorem private_juridic_person_not_governed_by_bookV (g : TemporalGood)
    (hpriv : g.owner = .privateJuridicPerson)
    (hnoexp : g.expresslySubjectedToBookV = false) :
    g.governedByBookV = false := by
  simp [TemporalGood.governedByBookV, TemporalGood.isEcclesiasticalGood,
    hpriv, hnoexp, JuridicPersonKind.isPublic]

/-- Under c. 1257 §1, goods of any public juridic person (universal Church,
Apostolic See, diocesan/subject, or non-subject public juridic person) are
ecclesiastical goods and governed by Book V. -/
theorem public_juridic_person_governed_by_bookV (g : TemporalGood)
    (hpub : g.owner.isPublic = true) :
    g.isEcclesiasticalGood = true ∧ g.governedByBookV = true := by
  simp [TemporalGood.isEcclesiasticalGood, TemporalGood.governedByBookV, hpub]

/-- Under c. 1273, the Roman Pontiff (`AuthorityLevel.apostolicSee`) is the
supreme administrator and steward of all ecclesiastical goods, standing at or
above every other ecclesiastical authority. -/
theorem roman_pontiff_supreme_administrator (a : AuthorityLevel) :
    AuthorityLevel.apostolicSee.atLeast a = true := by
  rw [AuthorityLevel.atLeast_iff_le]
  exact AuthorityLevel.le_apostolicSee a

/-! ## Section 2: Administration of Ecclesiastical Goods (cc. 1273–1289; c. 127 §§1–2) -/

/-- Record of consultation (*consilium*) or consent (*consensus*) of a collegial
body such as the diocesan finance council or college of consultors
(cc. 127 §§1–2, 166, 1277, 1280). -/
structure CollegeVote where
  /-- True iff the college or group was properly convened per c. 166 (c. 127 §1). -/
  properlyConvened : Bool
  /-- True iff particular or proper law dispensed with formal convocation for
  seeking advice only (c. 127 §1; never dispenses convocation for consent). -/
  convocationDispensedForAdvice : Bool := false
  /-- Number of members present at the meeting. -/
  presentCount : Nat
  /-- Number of members voting in favor. -/
  votesInFavor : Nat
  /-- True iff the advice of all members was sought (c. 127 §1). -/
  allAdviceSought : Bool
  /-- True iff the unanimous or majority opinion of the group opposed the act
  (c. 127 §2 n. 2°). -/
  unanimousOrMajorityOpposed : Bool := false
  /-- True iff the superior possesses an overriding reason to act contrary to
  opposed advice (c. 127 §2 n. 2°). -/
  hasOverridingReason : Bool := false
  deriving DecidableEq, Repr, BEq

namespace CollegeVote

/-- Under c. 127 §1, valid collegial *consent* requires proper convocation and
an absolute majority (strictly more than half) of those present. -/
def hasValidConsent (v : CollegeVote) : Bool :=
  v.properlyConvened &&
    decide (v.presentCount > 0) &&
    decide (v.votesInFavor ≤ v.presentCount) &&
    decide (2 * v.votesInFavor > v.presentCount)

/-- Under c. 127 §1, valid collegial *advice* requires convocation (unless
particular or proper law provides otherwise for advice) and that the advice of
all be sought. -/
def hasValidAdvice (v : CollegeVote) : Bool :=
  (v.properlyConvened || v.convocationDispensedForAdvice) && v.allAdviceSought

/-- Under c. 127 §2 n. 2°, when only advice is required, a superior should not
act contrary to a unanimous or majority vote without an overriding reason
(affects liceity, not validity). -/
def adviceFollowedOrOverriddenLicitly (v : CollegeVote) : Bool :=
  !(v.unanimousOrMajorityOpposed && !v.hasOverridingReason)

/-- Convenience constructor for a properly convened college granting unanimous consent. -/
def unanimousConsent (n : Nat) : CollegeVote :=
  { properlyConvened := true
    presentCount := n
    votesInFavor := n
    allAdviceSought := true }

/-- Convenience constructor for a college properly heard that gave favorable advice. -/
def favorableAdvice (n : Nat) : CollegeVote :=
  { properlyConvened := true
    presentCount := n
    votesInFavor := n
    allAdviceSought := true }

/-- Convenience constructor for a college that was never consulted or convened. -/
def notConsulted : CollegeVote :=
  { properlyConvened := false
    presentCount := 0
    votesInFavor := 0
    allAdviceSought := false }

end CollegeVote

/-- Under c. 127 §1, collegial consent is NEVER valid without proper convocation
(even if particular law dispenses convocation for mere advice). -/
theorem consent_requires_proper_convocation (v : CollegeVote)
    (hnc : v.properlyConvened = false) :
    v.hasValidConsent = false := by
  simp [CollegeVote.hasValidConsent, hnc]

/-- Under c. 127 §1, an exact 50% tie vote (`2 * votesInFavor = presentCount`)
does NOT constitute an absolute majority and fails to grant valid consent. -/
theorem tie_vote_fails_absolute_majority (v : CollegeVote)
    (htie : 2 * v.votesInFavor = v.presentCount) :
    v.hasValidConsent = false := by
  have hnotgt : ¬ (2 * v.votesInFavor > v.presentCount) := by omega
  simp [CollegeVote.hasValidConsent, hnotgt]

/-- Valid collegial consent under c. 127 §1 always entails at least one affirmative vote. -/
theorem validConsent_implies_at_least_one_vote (v : CollegeVote)
    (h : v.hasValidConsent = true) :
    v.votesInFavor ≥ 1 := by
  unfold CollegeVote.hasValidConsent at h
  simp only [Bool.and_eq_true, decide_eq_true_eq] at h
  omega

/-- A non-empty properly convened college voting unanimously grants valid consent (c. 127 §1). -/
theorem unanimousConsent_valid (n : Nat) (hn : n > 0) :
    (CollegeVote.unanimousConsent n).hasValidConsent = true := by
  simp [CollegeVote.hasValidConsent, CollegeVote.unanimousConsent]
  omega

/-- Categories of administrative acts placed by the Diocesan Bishop (c. 1277). -/
inductive DiocesanAdminActKind where
  /-- Routine act of ordinary diocesan administration. -/
  | ordinary
  /-- Act of greater importance in light of the economic condition of the diocese:
  requires *hearing* the finance council and college of consultors (c. 1277). -/
  | greaterImportance
  /-- Act of extraordinary administration (universal law, foundation charter, or
  Episcopal Conference definition): requires *consent* of both the finance council
  and the college of consultors (c. 1277). -/
  | extraordinary
  deriving DecidableEq, Repr, BEq

/-- An act of diocesan administration placed by the Diocesan Bishop (c. 1277). -/
structure DiocesanAdminAct where
  kind : DiocesanAdminActKind
  financeCouncil : CollegeVote
  collegeOfConsultors : CollegeVote
  deriving DecidableEq, Repr, BEq

/-- Evaluates the canonical validity and liceity of an administrative act placed
by the Diocesan Bishop under c. 1277 and c. 127 §§1–2:
- **Ordinary**: valid and licit.
- **Greater importance**: must *hear* both the finance council and the college of
  consultors for validity (c. 1277 + c. 127 §1); acting contrary to opposed advice
  without an overriding reason is valid yet illicit (c. 127 §2 n. 2°).
- **Extraordinary**: must obtain *consent* of both the finance council and the
  college of consultors for validity (c. 1277 + c. 127 §1). -/
def evaluateDiocesanAdminAct (act : DiocesanAdminAct) : ActOutcome :=
  match act.kind with
  | .ordinary => ActOutcome.validLicit
  | .greaterImportance =>
    if !(act.financeCouncil.hasValidAdvice && act.collegeOfConsultors.hasValidAdvice) then
      ActOutcome.invalidIllicit
    else if act.financeCouncil.adviceFollowedOrOverriddenLicitly &&
            act.collegeOfConsultors.adviceFollowedOrOverriddenLicitly then
      ActOutcome.validLicit
    else
      ActOutcome.validIllicit
  | .extraordinary =>
    if act.financeCouncil.hasValidConsent && act.collegeOfConsultors.hasValidConsent then
      ActOutcome.validLicit
    else
      ActOutcome.invalidIllicit

/-- Under c. 1277 and c. 127 §1, an act of extraordinary diocesan administration
without valid consent of the Finance Council is INVALID. -/
theorem diocesan_extraordinary_missing_finance_consent_invalid (act : DiocesanAdminAct)
    (hext : act.kind = .extraordinary)
    (hno : act.financeCouncil.hasValidConsent = false) :
    evaluateDiocesanAdminAct act = ActOutcome.invalidIllicit := by
  simp [evaluateDiocesanAdminAct, hext, hno]

/-- Under c. 1277 and c. 127 §1, an act of extraordinary diocesan administration
without valid consent of the College of Consultors is INVALID. -/
theorem diocesan_extraordinary_missing_consultors_consent_invalid (act : DiocesanAdminAct)
    (hext : act.kind = .extraordinary)
    (hno : act.collegeOfConsultors.hasValidConsent = false) :
    evaluateDiocesanAdminAct act = ActOutcome.invalidIllicit := by
  simp [evaluateDiocesanAdminAct, hext, hno]

/-- Under c. 1277 and c. 127 §1, an act of extraordinary diocesan administration
with valid consent of BOTH the Finance Council and the College of Consultors is
valid and licit. -/
theorem diocesan_extraordinary_with_both_consents_valid (act : DiocesanAdminAct)
    (hext : act.kind = .extraordinary)
    (hfc : act.financeCouncil.hasValidConsent = true)
    (hcc : act.collegeOfConsultors.hasValidConsent = true) :
    evaluateDiocesanAdminAct act = ActOutcome.validLicit := by
  simp [evaluateDiocesanAdminAct, hext, hfc, hcc]

/-- Under c. 1277 and c. 127 §1, failing to hear either the Finance Council or the
College of Consultors renders a diocesan act of greater importance INVALID. -/
theorem diocesan_greater_importance_without_hearing_invalid (act : DiocesanAdminAct)
    (hgi : act.kind = .greaterImportance)
    (hno : act.financeCouncil.hasValidAdvice = false ∨
           act.collegeOfConsultors.hasValidAdvice = false) :
    evaluateDiocesanAdminAct act = ActOutcome.invalidIllicit := by
  rcases hno with hfc | hcc
  · simp [evaluateDiocesanAdminAct, hgi, hfc]
  · simp [evaluateDiocesanAdminAct, hgi, hcc]

/-- Contrast of *consilium* vs. *consensus* (c. 1277 + c. 127 §2 n. 2°): once
the Diocesan Bishop has validly heard both the Finance Council and the College of
Consultors on an act of greater importance, the act remains VALID even if both
bodies opposed it (though illicit without an overriding reason). -/
theorem diocesan_greater_importance_valid_even_when_opposed (act : DiocesanAdminAct)
    (hgi : act.kind = .greaterImportance)
    (hfc : act.financeCouncil.hasValidAdvice = true)
    (hcc : act.collegeOfConsultors.hasValidAdvice = true) :
    (evaluateDiocesanAdminAct act).validity = .valid := by
  unfold evaluateDiocesanAdminAct
  rw [hgi, hfc, hcc]
  simp only [Bool.and_self, Bool.not_true, Bool.false_eq_true, ↓reduceIte]
  split <;> rfl

/-- Under c. 1277 and c. 127 §2 n. 2°, acting against the opposed advice of the
Finance Council on an act of greater importance without an overriding reason is
VALID yet ILLICIT. -/
theorem diocesan_greater_importance_opposed_without_reason_valid_illicit
    (act : DiocesanAdminAct)
    (hgi : act.kind = .greaterImportance)
    (hfc : act.financeCouncil.hasValidAdvice = true)
    (hcc : act.collegeOfConsultors.hasValidAdvice = true)
    (hopp : act.financeCouncil.unanimousOrMajorityOpposed = true)
    (hnor : act.financeCouncil.hasOverridingReason = false) :
    evaluateDiocesanAdminAct act = ActOutcome.validIllicit := by
  simp [evaluateDiocesanAdminAct, hgi, hfc, hcc,
    CollegeVote.adviceFollowedOrOverriddenLicitly, hopp, hnor]

/-- An administrative act placed by an administrator of a juridic person
(c. 1281 §§1–3). -/
structure AdministratorAct where
  /-- Temporal good being administered. -/
  good : TemporalGood
  /-- True iff the act exceeds the limits and manner of ordinary administration
  as defined by statutes or the diocesan bishop (c. 1281 §§1–2). -/
  exceedsOrdinaryAdministration : Bool
  /-- True iff the statutes of the juridic person expressly authorize the act
  (*firmo statutorum praescripto*, c. 1281 §1). -/
  authorizedByStatutes : Bool := false
  /-- True iff the administrator first obtained a written faculty from the
  Ordinary (c. 1281 §1). -/
  hasPriorWrittenFacultyFromOrdinary : Bool
  /-- True iff the act violates other non-invalidating administrative norms
  (c. 1281 §3 valid-yet-illicit case). -/
  violatesOtherAdministrativeNorms : Bool := false
  /-- True iff and to the extent that an invalid act redounded to the benefit of
  the juridic person (*in ipsius bonum cessit*, c. 1281 §3). -/
  enrichedJuridicPerson : Bool := false
  deriving DecidableEq, Repr, BEq

/-- Evaluates the canonical validity and liceity of an administrator's act
under c. 1281 §1 and c. 1257 §2. -/
def evaluateAdministratorAct (act : AdministratorAct) : ActOutcome :=
  if !act.good.isEcclesiasticalGood then
    ActOutcome.validLicit
  else if act.exceedsOrdinaryAdministration &&
          !act.authorizedByStatutes &&
          !act.hasPriorWrittenFacultyFromOrdinary then
    ActOutcome.invalidIllicit
  else if act.violatesOtherAdministrativeNorms then
    ActOutcome.validIllicit
  else
    ActOutcome.validLicit

/-- Liability of a public juridic person for acts of its administrators under c. 1281 §3. -/
inductive JuridicPersonLiability where
  /-- Act is valid and licit: the juridic person is bound normally. -/
  | boundNormally
  /-- Act is valid yet illicit: the juridic person IS bound, without prejudice
  to its right of action or recourse against the administrator who caused damage
  (c. 1281 §3). -/
  | boundWithRecourseAgainstAdmin
  /-- Act is invalid, yet enriched the juridic person: the juridic person is bound
  only insofar as it redounded to its benefit (c. 1281 §3). -/
  | boundOnlyToExtentOfBenefit
  /-- Act is invalid and did not enrich the juridic person: the juridic person
  is NOT bound to answer for it (c. 1281 §3). -/
  | notBound
  deriving DecidableEq, Repr, BEq

/-- Evaluates the juridic person's liability under c. 1281 §3. -/
def evaluateJuridicPersonLiability (act : AdministratorAct) : JuridicPersonLiability :=
  match evaluateAdministratorAct act with
  | ⟨.valid, .licit⟩ => .boundNormally
  | ⟨.valid, .illicit⟩ => .boundWithRecourseAgainstAdmin
  | ⟨.invalid, _⟩ =>
    if act.enrichedJuridicPerson then .boundOnlyToExtentOfBenefit else .notBound

/-- Under c. 1281 §1, administrators of ecclesiastical goods INVALIDLY place acts
exceeding the limits and manner of ordinary administration without prior written
faculty from the Ordinary (absent statutory authorization). -/
theorem admin_extraordinary_without_written_faculty_invalid (act : AdministratorAct)
    (hecc : act.good.isEcclesiasticalGood = true)
    (hext : act.exceedsOrdinaryAdministration = true)
    (hstat : act.authorizedByStatutes = false)
    (hnofac : act.hasPriorWrittenFacultyFromOrdinary = false) :
    evaluateAdministratorAct act = ActOutcome.invalidIllicit := by
  simp [evaluateAdministratorAct, hecc, hext, hstat, hnofac]

/-- Under c. 1281 §1, obtaining prior written faculty from the Ordinary enables
valid placement of an act exceeding ordinary administration. -/
theorem admin_extraordinary_with_written_faculty_valid (act : AdministratorAct)
    (hfac : act.hasPriorWrittenFacultyFromOrdinary = true) :
    (evaluateAdministratorAct act).validity = .valid := by
  unfold evaluateAdministratorAct
  cases hecc : act.good.isEcclesiasticalGood
  · rfl
  · cases hviol : act.violatesOtherAdministrativeNorms <;>
      simp [hfac, ActOutcome.validLicit, ActOutcome.validIllicit]

/-- Under c. 1281 §3, a public juridic person is NOT bound to answer for invalid
acts of its administrators that did not redound to its benefit. -/
theorem juridic_person_not_bound_for_invalid_nonbeneficial_act (act : AdministratorAct)
    (hinv : (evaluateAdministratorAct act).validity = .invalid)
    (hnoenr : act.enrichedJuridicPerson = false) :
    evaluateJuridicPersonLiability act = .notBound := by
  unfold evaluateJuridicPersonLiability
  cases hout : evaluateAdministratorAct act with
  | mk v l =>
    rw [hout] at hinv
    simp only at hinv
    subst hinv
    simp [hnoenr]

/-- Under c. 1281 §3, a public juridic person IS bound by valid-yet-illicit acts
of its administrators, while retaining a right of action/recourse against the
administrator who caused damage. -/
theorem juridic_person_bound_with_recourse_for_valid_illicit_act (act : AdministratorAct)
    (hres : evaluateAdministratorAct act = ActOutcome.validIllicit) :
    evaluateJuridicPersonLiability act = .boundWithRecourseAgainstAdmin := by
  simp [evaluateJuridicPersonLiability, hres, ActOutcome.validIllicit]

/-! ## Section 3: Alienation of Ecclesiastical Goods & Contracts (cc. 1290–1298) -/

/-- Minimum and maximum sums established by the Episcopal Conference for its
region under c. 1292 §§1–2, enforcing the canonical invariant `minSum ≤ maxSum`. -/
structure AlienationThresholds where
  /-- Regional minimum amount above which c. 1291/1292 §1 permission and c. 1293
  liceity formalities apply. -/
  minSum : Nat
  /-- Regional maximum amount above which Holy See permission is also required
  for valid alienation (c. 1292 §2). -/
  maxSum : Nat
  /-- Structural invariant: the minimum sum cannot exceed the maximum sum. -/
  min_le_max : minSum ≤ maxSum := by omega

instance : DecidableEq AlienationThresholds := fun a b =>
  match decEq a.minSum b.minSum, decEq a.maxSum b.maxSum with
  | isTrue h1, isTrue h2 =>
    isTrue (by cases a; cases b; simp only at h1 h2; subst h1; subst h2; rfl)
  | isFalse h1, _ => isFalse (fun h => h1 (congrArg AlienationThresholds.minSum h))
  | _, isFalse h2 => isFalse (fun h => h2 (congrArg AlienationThresholds.maxSum h))

instance : BEq AlienationThresholds where
  beq a b := a.minSum == b.minSum && a.maxSum == b.maxSum

instance : Repr AlienationThresholds where
  reprPrec t _ := s!"\{ minSum := {t.minSum}, maxSum := {t.maxSum} }"

/-- Kind of transaction governed by cc. 1291–1295. -/
inductive AlienationTransactionKind where
  /-- Direct alienation transferring ownership of stable patrimony (c. 1291). -/
  | outrightAlienation
  /-- Any transaction that can worsen the patrimonial condition of the juridic
  person, such as a heavy mortgage or encumbrance (c. 1295: subject to the exact
  same requirements of cc. 1291–1294). -/
  | patrimonyWorseningTransaction
  deriving DecidableEq, Repr, BEq

/-- Recognized just causes required for the licit alienation of goods exceeding
the minimum amount (c. 1293 §1 n. 1°). -/
inductive JustCause where
  /-- Urgent necessity (*urgens necessitas*). -/
  | urgentNecessity
  /-- Evident utility / advantage (*evidens utilitas*). -/
  | evidentUtility
  /-- Piety (*pietas*). -/
  | piety
  /-- Charity (*caritas*). -/
  | charity
  /-- Another grave pastoral reason (*alia gravis pastoralis ratio*). -/
  | gravePastoralReason
  deriving DecidableEq, Repr, BEq

/-- Divisible-asset disclosure information for the c. 1292 §3 anti-evasion rule. -/
structure DivisibleAssetInfo where
  /-- True iff the asset to be alienated is divisible (c. 1292 §3). -/
  isDivisible : Bool := false
  /-- True iff parts of this divisible asset have been previously alienated. -/
  hasPreviouslyAlienatedParts : Bool := false
  /-- Monetary value of previously alienated parts of the same divisible asset
  (aggregated to prevent threshold-splitting evasion). -/
  previousAlienatedValue : Nat := 0
  /-- True iff the previously alienated parts were disclosed when requesting
  permission (c. 1292 §3: *"exprimi debent partes antea alienatae; secus licentia
  irrita est"*). -/
  previouslyAlienatedPartsDisclosed : Bool := true
  deriving DecidableEq, Repr, BEq

namespace DivisibleAssetInfo

/-- Under c. 1292 §3, if the asset is divisible and has previously alienated parts,
omitting disclosure of those prior parts renders the permission INVALID. -/
def permissionDisclosureValid (d : DivisibleAssetInfo) : Bool :=
  !(d.isDivisible && d.hasPreviouslyAlienatedParts && !d.previouslyAlienatedPartsDisclosed)

/-- Default info for an indivisible asset with no prior partial alienations. -/
def indivisible : DivisibleAssetInfo := {}

end DivisibleAssetInfo

/-- Permissions and consents obtained for a proposed alienation (c. 1292 §§1–2). -/
structure AlienationPermissions where
  /-- Permission of the Diocesan Bishop (c. 1292 §1). -/
  diocesanBishopPermission : Bool := false
  /-- Consent of the Diocesan Finance Council (c. 1292 §1 + c. 127 §1). -/
  financeCouncilConsent : Bool := false
  /-- Consent of the College of Consultors (c. 1292 §1 + c. 127 §1). -/
  collegeOfConsultorsConsent : Bool := false
  /-- Consent of interested parties (*eorum quorum interest*, c. 1292 §1). -/
  interestedPartiesConsent : Bool := false
  /-- Permission of the authority designated by the statutes of a public juridic
  person not subject to the diocesan bishop (c. 1292 §1). -/
  statutoryAuthorityPermission : Bool := false
  /-- Permission of the Holy See (c. 1292 §2). -/
  holySeePermission : Bool := false
  deriving DecidableEq, Repr, BEq

namespace AlienationPermissions

/-- Constructs `AlienationPermissions` by computing Finance Council and College of
Consultors consent directly from their `CollegeVote` records (c. 127 §1 + c. 1292 §1). -/
def fromCollegeVotes
    (diocesanBishopPermission : Bool)
    (financeCouncilVote : CollegeVote)
    (consultorsVote : CollegeVote)
    (interestedPartiesConsent : Bool)
    (statutoryAuthorityPermission : Bool := false)
    (holySeePermission : Bool := false) : AlienationPermissions :=
  { diocesanBishopPermission := diocesanBishopPermission
    financeCouncilConsent := financeCouncilVote.hasValidConsent
    collegeOfConsultorsConsent := consultorsVote.hasValidConsent
    interestedPartiesConsent := interestedPartiesConsent
    statutoryAuthorityPermission := statutoryAuthorityPermission
    holySeePermission := holySeePermission }

end AlienationPermissions

/-- Complete canonical record of a proposed alienation or patrimony-worsening
transaction (cc. 1291–1295). -/
structure AlienationRequest where
  /-- Temporal good proposed for alienation. -/
  good : TemporalGood
  /-- Outright alienation (c. 1291) or patrimony-worsening transaction (c. 1295). -/
  txKind : AlienationTransactionKind := .outrightAlienation
  /-- Episcopal Conference minimum and maximum sums (c. 1292 §§1–2). -/
  thresholds : AlienationThresholds
  /-- Permissions and consents obtained (c. 1292 §§1–2). -/
  permissions : AlienationPermissions
  /-- Divisible-asset anti-evasion disclosure record (c. 1292 §3). -/
  divisible : DivisibleAssetInfo := .indivisible
  /-- Just cause for alienation (c. 1293 §1 n. 1°; required for liceity above `minSum`). -/
  justCause : Option JustCause := none
  /-- Written appraisal by experts (c. 1293 §1 n. 2°; required for liceity above `minSum`). -/
  hasWrittenExpertAppraisal : Bool := false
  /-- Other precautions prescribed by legitimate authority observed (c. 1293 §2). -/
  legitimatePrecautionsObserved : Bool := true
  /-- Councils were thoroughly informed of the juridic person's economic state
  and previous alienations prior to consenting/advising (c. 1292 §4). -/
  councilsThoroughlyInformed : Bool := true
  /-- Asset not alienated below the written appraisal price absent extraordinary
  circumstances (c. 1294 §1). -/
  soldAtOrAboveAppraisalOrExtraordinaryCause : Bool := true
  deriving DecidableEq, Repr, BEq

/-- Effective monetary value evaluated against Episcopal Conference thresholds:
for a divisible asset with previously alienated parts, aggregates the value of
previously alienated parts with the current tranche to defeat threshold splitting
(c. 1292 §3). -/
def effectiveAlienationValue (req : AlienationRequest) : Nat :=
  if req.divisible.isDivisible && req.divisible.hasPreviouslyAlienatedParts then
    req.good.value + req.divisible.previousAlienatedValue
  else
    req.good.value

/-- Returns `true` iff c. 1291 / c. 1292 §1 (and c. 1295) requires permission of
the competent local/statutory authority: the good must be an ecclesiastical good
(public juridic person), constitute stable patrimony, and exceed `minSum`. -/
def requiresLocalAlienationPermission (req : AlienationRequest) : Bool :=
  req.good.isEcclesiasticalGood &&
    req.good.isStablePatrimony &&
    decide (effectiveAlienationValue req > req.thresholds.minSum)

/-- Returns `true` iff c. 1292 §2 ALSO requires permission of the Holy See for
valid alienation: the good is an ecclesiastical good AND either
1. it is stable patrimony whose effective value exceeds `maxSum`, OR
2. it is an *ex-voto* gift given to the Church, OR
3. it is precious for artistic or historical reasons. -/
def requiresHolySeeAlienationPermission (req : AlienationRequest) : Bool :=
  req.good.isEcclesiasticalGood &&
    ((req.good.isStablePatrimony && decide (effectiveAlienationValue req > req.thresholds.maxSum)) ||
     req.good.nature.hasSpecialCanon1292Protection)

/-- Checks whether the competent authority required by c. 1292 §1 has granted
valid permission and all required consents:
- For `publicDiocesanOrSubject`: Diocesan Bishop + Finance Council consent +
  College of Consultors consent + interested parties' consent.
- For `publicNonSubject`: authority designated by its own statutes.
- For `universalChurch` / `apostolicSee`: Holy See permission (c. 1273).
- For `privateJuridicPerson`: not subject to c. 1292. -/
def hasCompetentLocalPermission (req : AlienationRequest) : Bool :=
  match req.good.owner with
  | .universalChurch => req.permissions.holySeePermission
  | .apostolicSee => req.permissions.holySeePermission
  | .publicDiocesanOrSubject =>
    req.permissions.diocesanBishopPermission &&
      req.permissions.financeCouncilConsent &&
      req.permissions.collegeOfConsultorsConsent &&
      req.permissions.interestedPartiesConsent
  | .publicNonSubject => req.permissions.statutoryAuthorityPermission
  | .privateJuridicPerson => true

/-- Returns `true` iff all validity requirements of cc. 1291–1292 & 1295 hold. -/
def alienationIsCanonicallyValid (req : AlienationRequest) : Bool :=
  if !(requiresLocalAlienationPermission req || requiresHolySeeAlienationPermission req) then
    true
  else
    req.divisible.permissionDisclosureValid &&
      (!requiresLocalAlienationPermission req || hasCompetentLocalPermission req) &&
      (!requiresHolySeeAlienationPermission req || req.permissions.holySeePermission)

/-- Returns `true` iff the liceity requirements of c. 1292 §4, c. 1293 §§1–2,
and c. 1294 §1 are satisfied. -/
def alienationLiceitySatisfied (req : AlienationRequest) : Bool :=
  if !(requiresLocalAlienationPermission req || requiresHolySeeAlienationPermission req) then
    true
  else if decide (effectiveAlienationValue req > req.thresholds.minSum) then
    req.justCause.isSome &&
      req.hasWrittenExpertAppraisal &&
      req.legitimatePrecautionsObserved &&
      req.councilsThoroughlyInformed &&
      req.soldAtOrAboveAppraisalOrExtraordinaryCause
  else
    req.legitimatePrecautionsObserved &&
      req.soldAtOrAboveAppraisalOrExtraordinaryCause

/-- Evaluates the canonical validity and liceity of an alienation or
patrimony-worsening transaction under cc. 1291–1295 and c. 1257 §§1–2. -/
def evaluateAlienation (req : AlienationRequest) : ActOutcome :=
  if !req.good.isEcclesiasticalGood then
    ActOutcome.validLicit
  else if !alienationIsCanonicallyValid req then
    ActOutcome.invalidIllicit
  else if !alienationLiceitySatisfied req then
    ActOutcome.validIllicit
  else
    ActOutcome.validLicit

/-! ### Key Theorems on Alienation (cc. 1257, 1291–1295) -/

/-- Under c. 1257 §2 and c. 1291, temporal goods of a private juridic person are
NOT subject to the Book V c. 1292 alienation permission requirements. -/
theorem private_juridic_person_exempt_from_c1292 (req : AlienationRequest)
    (hpriv : req.good.owner = .privateJuridicPerson) :
    requiresLocalAlienationPermission req = false ∧
    requiresHolySeeAlienationPermission req = false ∧
    evaluateAlienation req = ActOutcome.validLicit := by
  have hnecc : req.good.isEcclesiasticalGood = false :=
    private_juridic_person_goods_not_ecclesiastical req.good hpriv
  simp [requiresLocalAlienationPermission, requiresHolySeeAlienationPermission,
    evaluateAlienation, hnecc]

/-- Under c. 1291, ordinary goods not assigned to stable patrimony (and not
*ex-voto* or artistically/historically precious) do not trigger c. 1292 alienation
permissions. -/
theorem non_stable_ordinary_asset_not_subject_to_c1292 (req : AlienationRequest)
    (hnst : req.good.isStablePatrimony = false)
    (hord : req.good.nature = .ordinaryAsset) :
    requiresLocalAlienationPermission req = false ∧
    requiresHolySeeAlienationPermission req = false := by
  simp [requiresLocalAlienationPermission, requiresHolySeeAlienationPermission,
    hnst, hord, AssetNature.hasSpecialCanon1292Protection]

/-- Because `minSum ≤ maxSum`, whenever stable patrimony exceeds `maxSum`, it
also exceeds `minSum`, so BOTH c. 1292 §1 local permission AND c. 1292 §2 Holy
See permission (*insuper*) are required. -/
theorem exceeding_maxSum_requires_both_local_and_holy_see (req : AlienationRequest)
    (hecc : req.good.isEcclesiasticalGood = true)
    (hst : req.good.isStablePatrimony = true)
    (hgt : effectiveAlienationValue req > req.thresholds.maxSum) :
    requiresLocalAlienationPermission req = true ∧
    requiresHolySeeAlienationPermission req = true := by
  have hmin : effectiveAlienationValue req > req.thresholds.minSum :=
    Nat.lt_of_le_of_lt req.thresholds.min_le_max hgt
  simp [requiresLocalAlienationPermission, requiresHolySeeAlienationPermission,
    hecc, hst, hgt, hmin]

/-- Under c. 1292 §1, for stable patrimony of a diocesan or subject public
juridic person exceeding `minSum`, missing Diocesan Bishop permission invalidates
the alienation. -/
theorem missing_diocesan_bishop_permission_invalidates_c1292 (req : AlienationRequest)
    (hown : req.good.owner = .publicDiocesanOrSubject)
    (hst : req.good.isStablePatrimony = true)
    (hgt : effectiveAlienationValue req > req.thresholds.minSum)
    (hno : req.permissions.diocesanBishopPermission = false) :
    evaluateAlienation req = ActOutcome.invalidIllicit := by
  have hecc : req.good.isEcclesiasticalGood = true := by
    simp [TemporalGood.isEcclesiasticalGood, hown, JuridicPersonKind.isPublic]
  have hloc : requiresLocalAlienationPermission req = true := by
    simp [requiresLocalAlienationPermission, hecc, hst, hgt]
  have hcomp : hasCompetentLocalPermission req = false := by
    simp [hasCompetentLocalPermission, hown, hno]
  simp [evaluateAlienation, alienationIsCanonicallyValid, hecc, hloc, hcomp]

/-- Under c. 1292 §1 and c. 127 §1, missing Finance Council consent invalidates
alienation of stable patrimony exceeding `minSum` for a diocesan/subject public
juridic person. -/
theorem missing_finance_council_consent_invalidates_c1292 (req : AlienationRequest)
    (hown : req.good.owner = .publicDiocesanOrSubject)
    (hst : req.good.isStablePatrimony = true)
    (hgt : effectiveAlienationValue req > req.thresholds.minSum)
    (hno : req.permissions.financeCouncilConsent = false) :
    evaluateAlienation req = ActOutcome.invalidIllicit := by
  have hecc : req.good.isEcclesiasticalGood = true := by
    simp [TemporalGood.isEcclesiasticalGood, hown, JuridicPersonKind.isPublic]
  have hloc : requiresLocalAlienationPermission req = true := by
    simp [requiresLocalAlienationPermission, hecc, hst, hgt]
  have hcomp : hasCompetentLocalPermission req = false := by
    simp [hasCompetentLocalPermission, hown, hno]
  simp [evaluateAlienation, alienationIsCanonicallyValid, hecc, hloc, hcomp]

/-- Under c. 1292 §1 and c. 127 §1, missing College of Consultors consent
invalidates alienation of stable patrimony exceeding `minSum` for a
diocesan/subject public juridic person. -/
theorem missing_consultors_consent_invalidates_c1292 (req : AlienationRequest)
    (hown : req.good.owner = .publicDiocesanOrSubject)
    (hst : req.good.isStablePatrimony = true)
    (hgt : effectiveAlienationValue req > req.thresholds.minSum)
    (hno : req.permissions.collegeOfConsultorsConsent = false) :
    evaluateAlienation req = ActOutcome.invalidIllicit := by
  have hecc : req.good.isEcclesiasticalGood = true := by
    simp [TemporalGood.isEcclesiasticalGood, hown, JuridicPersonKind.isPublic]
  have hloc : requiresLocalAlienationPermission req = true := by
    simp [requiresLocalAlienationPermission, hecc, hst, hgt]
  have hcomp : hasCompetentLocalPermission req = false := by
    simp [hasCompetentLocalPermission, hown, hno]
  simp [evaluateAlienation, alienationIsCanonicallyValid, hecc, hloc, hcomp]

/-- Under c. 1292 §1, missing consent of interested parties (*eorum quorum
interest*) invalidates alienation of stable patrimony exceeding `minSum` for a
diocesan/subject public juridic person. -/
theorem missing_interested_parties_consent_invalidates_c1292 (req : AlienationRequest)
    (hown : req.good.owner = .publicDiocesanOrSubject)
    (hst : req.good.isStablePatrimony = true)
    (hgt : effectiveAlienationValue req > req.thresholds.minSum)
    (hno : req.permissions.interestedPartiesConsent = false) :
    evaluateAlienation req = ActOutcome.invalidIllicit := by
  have hecc : req.good.isEcclesiasticalGood = true := by
    simp [TemporalGood.isEcclesiasticalGood, hown, JuridicPersonKind.isPublic]
  have hloc : requiresLocalAlienationPermission req = true := by
    simp [requiresLocalAlienationPermission, hecc, hst, hgt]
  have hcomp : hasCompetentLocalPermission req = false := by
    simp [hasCompetentLocalPermission, hown, hno]
  simp [evaluateAlienation, alienationIsCanonicallyValid, hecc, hloc, hcomp]

/-- Under c. 1292 §2, alienating stable patrimony whose value exceeds `maxSum`
WITHOUT permission of the Holy See is ALWAYS INVALID, even if all local consents
were obtained. -/
theorem exceeding_maxSum_without_holy_see_invalid (req : AlienationRequest)
    (hecc : req.good.isEcclesiasticalGood = true)
    (hst : req.good.isStablePatrimony = true)
    (hgt : effectiveAlienationValue req > req.thresholds.maxSum)
    (hnohs : req.permissions.holySeePermission = false) :
    evaluateAlienation req = ActOutcome.invalidIllicit := by
  have hhs : requiresHolySeeAlienationPermission req = true := by
    simp [requiresHolySeeAlienationPermission, hecc, hst, hgt]
  simp [evaluateAlienation, alienationIsCanonicallyValid, hecc, hhs, hnohs]

/-- Under c. 1292 §2, alienating an *ex-voto* gift given to the Church ALWAYS
requires Holy See permission for validity — even if its monetary value is below
`minSum` or `maxSum`. -/
theorem ex_voto_without_holy_see_always_invalid (req : AlienationRequest)
    (hecc : req.good.isEcclesiasticalGood = true)
    (hex : req.good.nature = .exVotoGift)
    (hnohs : req.permissions.holySeePermission = false) :
    requiresHolySeeAlienationPermission req = true ∧
    evaluateAlienation req = ActOutcome.invalidIllicit := by
  have hhs : requiresHolySeeAlienationPermission req = true := by
    simp [requiresHolySeeAlienationPermission, hecc, hex,
      AssetNature.hasSpecialCanon1292Protection]
  refine ⟨hhs, ?_⟩
  simp [evaluateAlienation, alienationIsCanonicallyValid, hecc, hhs, hnohs]

/-- Under c. 1292 §2, alienating an ecclesiastical asset precious for artistic or
historical reasons ALWAYS requires Holy See permission for validity — regardless
of monetary valuation. -/
theorem precious_asset_without_holy_see_always_invalid (req : AlienationRequest)
    (hecc : req.good.isEcclesiasticalGood = true)
    (hprec : req.good.nature = .preciousArtisticOrHistorical)
    (hnohs : req.permissions.holySeePermission = false) :
    requiresHolySeeAlienationPermission req = true ∧
    evaluateAlienation req = ActOutcome.invalidIllicit := by
  have hhs : requiresHolySeeAlienationPermission req = true := by
    simp [requiresHolySeeAlienationPermission, hecc, hprec,
      AssetNature.hasSpecialCanon1292Protection]
  refine ⟨hhs, ?_⟩
  simp [evaluateAlienation, alienationIsCanonicallyValid, hecc, hhs, hnohs]

/-- Under c. 1292 §3, failing to disclose previously alienated parts of a
divisible asset renders the obtained permission INVALID (*secus licentia irrita est*). -/
theorem undisclosed_prior_divisible_invalidates_permission (d : DivisibleAssetInfo)
    (hdiv : d.isDivisible = true)
    (hprev : d.hasPreviouslyAlienatedParts = true)
    (hnodisc : d.previouslyAlienatedPartsDisclosed = false) :
    d.permissionDisclosureValid = false := by
  simp [DivisibleAssetInfo.permissionDisclosureValid, hdiv, hprev, hnodisc]

/-- Under c. 1292 §3, whenever alienation requires canonical permission, omitting
disclosure of previously alienated parts of a divisible asset renders the
alienation INVALID even when every bishop, council, and Holy See permission was
nominally obtained. -/
theorem undisclosed_prior_divisible_invalidates_alienation (req : AlienationRequest)
    (hecc : req.good.isEcclesiasticalGood = true)
    (hreq : requiresLocalAlienationPermission req = true ∨
            requiresHolySeeAlienationPermission req = true)
    (hdiv : req.divisible.isDivisible = true)
    (hprev : req.divisible.hasPreviouslyAlienatedParts = true)
    (hnodisc : req.divisible.previouslyAlienatedPartsDisclosed = false) :
    evaluateAlienation req = ActOutcome.invalidIllicit := by
  have hdisc : req.divisible.permissionDisclosureValid = false :=
    undisclosed_prior_divisible_invalidates_permission req.divisible hdiv hprev hnodisc
  rcases hreq with hloc | hhs
  · simp [evaluateAlienation, alienationIsCanonicallyValid, hecc, hloc, hdisc]
  · simp [evaluateAlienation, alienationIsCanonicallyValid, hecc, hhs, hdisc]

/-- Divisible-asset anti-splitting theorem (c. 1292 §§2–3): even if a single
tranche's value is at or below `maxSum`, if previously alienated parts push the
cumulative value above `maxSum`, Holy See permission is still required for validity. -/
theorem divisible_cumulative_value_triggers_holy_see (req : AlienationRequest)
    (hecc : req.good.isEcclesiasticalGood = true)
    (hst : req.good.isStablePatrimony = true)
    (hdiv : req.divisible.isDivisible = true)
    (hprev : req.divisible.hasPreviouslyAlienatedParts = true)
    (hcum : req.good.value + req.divisible.previousAlienatedValue > req.thresholds.maxSum)
    (hnohs : req.permissions.holySeePermission = false) :
    requiresHolySeeAlienationPermission req = true ∧
    evaluateAlienation req = ActOutcome.invalidIllicit := by
  have heff : effectiveAlienationValue req = req.good.value + req.divisible.previousAlienatedValue := by
    simp [effectiveAlienationValue, hdiv, hprev]
  have hgt : effectiveAlienationValue req > req.thresholds.maxSum := by
    rw [heff]; exact hcum
  have hhs : requiresHolySeeAlienationPermission req = true := by
    simp [requiresHolySeeAlienationPermission, hecc, hst, hgt]
  exact ⟨hhs, exceeding_maxSum_without_holy_see_invalid req hecc hst hgt hnohs⟩

/-- Valid-yet-illicit alienation theorem (c. 1293 §1): when all canonical
permissions and disclosure rules of cc. 1291–1292 are satisfied for an alienation
exceeding `minSum`, omitting either a just cause (n. 1°) or a written expert
appraisal (n. 2°) leaves the alienation canonically VALID yet ILLICIT. -/
theorem alienation_valid_yet_illicit_without_just_cause_or_appraisal
    (req : AlienationRequest)
    (hecc : req.good.isEcclesiasticalGood = true)
    (hst : req.good.isStablePatrimony = true)
    (hgt : effectiveAlienationValue req > req.thresholds.minSum)
    (hval : alienationIsCanonicallyValid req = true)
    (hmissing : req.justCause = none ∨ req.hasWrittenExpertAppraisal = false) :
    evaluateAlienation req = ActOutcome.validIllicit := by
  have hloc : requiresLocalAlienationPermission req = true := by
    simp [requiresLocalAlienationPermission, hecc, hst, hgt]
  have hillic : alienationLiceitySatisfied req = false := by
    rcases hmissing with hnc | hna
    · simp [alienationLiceitySatisfied, hloc, hgt, hnc]
    · simp [alienationLiceitySatisfied, hloc, hgt, hna]
  simp [evaluateAlienation, hecc, hval, hillic]

/-- Full validity and liceity theorem (cc. 1291–1294): when a diocesan/subject
public juridic person alienates ordinary stable patrimony between `minSum` and
`maxSum` with all four c. 1292 §1 consents/permissions, valid disclosure, a just
cause, a written expert appraisal, thorough council information, precautions, and
appraisal price compliance, the alienation is fully VALID and LICIT. -/
theorem diocesan_between_thresholds_fully_valid_licit (req : AlienationRequest)
    (hown : req.good.owner = .publicDiocesanOrSubject)
    (hst : req.good.isStablePatrimony = true)
    (hord : req.good.nature = .ordinaryAsset)
    (hgt : effectiveAlienationValue req > req.thresholds.minSum)
    (hle : effectiveAlienationValue req ≤ req.thresholds.maxSum)
    (hdisc : req.divisible.permissionDisclosureValid = true)
    (hb : req.permissions.diocesanBishopPermission = true)
    (hfc : req.permissions.financeCouncilConsent = true)
    (hcc : req.permissions.collegeOfConsultorsConsent = true)
    (hip : req.permissions.interestedPartiesConsent = true)
    (hcause : req.justCause.isSome = true)
    (happ : req.hasWrittenExpertAppraisal = true)
    (hprec : req.legitimatePrecautionsObserved = true)
    (hinf : req.councilsThoroughlyInformed = true)
    (hprice : req.soldAtOrAboveAppraisalOrExtraordinaryCause = true) :
    evaluateAlienation req = ActOutcome.validLicit := by
  have hecc : req.good.isEcclesiasticalGood = true := by
    simp [TemporalGood.isEcclesiasticalGood, hown, JuridicPersonKind.isPublic]
  have hnotgt : ¬ (effectiveAlienationValue req > req.thresholds.maxSum) := by omega
  have hloc : requiresLocalAlienationPermission req = true := by
    simp [requiresLocalAlienationPermission, hecc, hst, hgt]
  have hnohs : requiresHolySeeAlienationPermission req = false := by
    simp [requiresHolySeeAlienationPermission, hecc, hst, hnotgt, hord,
      AssetNature.hasSpecialCanon1292Protection]
  have hcomp : hasCompetentLocalPermission req = true := by
    simp [hasCompetentLocalPermission, hown, hb, hfc, hcc, hip]
  have hval : alienationIsCanonicallyValid req = true := by
    simp [alienationIsCanonicallyValid, hloc, hnohs, hdisc, hcomp]
  have hlic : alienationLiceitySatisfied req = true := by
    simp [alienationLiceitySatisfied, hloc, hgt, hcause, happ, hprec, hinf, hprice]
  simp [evaluateAlienation, hecc, hval, hlic]

/-! ### Restitutory Action After Canonically Invalid Alienation (c. 1296) -/

/-- Canonical remedy assessment under c. 1296 when an alienation has occurred. -/
inductive RestitutoryActionAssessment where
  /-- Canonical formalities were respected; no c. 1296 restitutory action arises. -/
  | noActionNeeded
  /-- Alienated without canonical formalities yet valid in civil law: the
  competent authority has grounds to decide whether to institute a personal or
  real action (by whom and against whom) to vindicate Church rights (c. 1296). -/
  | personalOrRealActionAvailable
  /-- Invalid both canonically and civilly (title did not pass civilly under c. 1290). -/
  | invalidBothCanonicallyAndCivilly
  deriving DecidableEq, Repr, BEq

/-- Evaluates whether c. 1296 gives the competent authority grounds to institute
a personal or real restitutory action to vindicate the rights of the Church. -/
def evaluateCanon1296 (req : AlienationRequest) (civillyValid : Bool) :
    RestitutoryActionAssessment :=
  match (evaluateAlienation req).validity with
  | .valid => .noActionNeeded
  | .invalid =>
    if civillyValid then .personalOrRealActionAvailable
    else .invalidBothCanonicallyAndCivilly

/-- Boolean predicate for c. 1296: `true` iff the alienation lacked required
canonical formalities yet succeeded in civil law, grounding personal or real
restitutory action. -/
def hasGroundsForRestitutoryAction (req : AlienationRequest) (civillyValid : Bool) : Bool :=
  (evaluateAlienation req).validity == .invalid && civillyValid

/-- Under c. 1295, any transaction that can worsen the patrimonial condition of a
public juridic person is governed by the exact same canonical validity and
liceity rules as an outright alienation under cc. 1291–1294. -/
theorem canon1295_patrimony_worsening_same_rules_as_alienation (req : AlienationRequest) :
    evaluateAlienation { req with txKind := .patrimonyWorseningTransaction } =
    evaluateAlienation { req with txKind := .outrightAlienation } :=
  rfl

/-- Bridge theorem (c. 127 §1 + c. 1292 §1): if the Finance Council ends in an
exact 50% tie vote, building `AlienationPermissions.fromCollegeVotes` yields
no valid consent and invalidates a diocesan alienation exceeding `minSum`. -/
theorem collegeVote_tie_invalidates_c1292_alienation
    (req : AlienationRequest) (fcVote ccVote : CollegeVote)
    (dbPerm ipConsent statPerm hsPerm : Bool)
    (hown : req.good.owner = .publicDiocesanOrSubject)
    (hst : req.good.isStablePatrimony = true)
    (hgt : effectiveAlienationValue req > req.thresholds.minSum)
    (htie : 2 * fcVote.votesInFavor = fcVote.presentCount)
    (hperms : req.permissions =
      AlienationPermissions.fromCollegeVotes dbPerm fcVote ccVote ipConsent statPerm hsPerm) :
    evaluateAlienation req = ActOutcome.invalidIllicit := by
  have hnofc : req.permissions.financeCouncilConsent = false := by
    rw [hperms]
    exact tie_vote_fails_absolute_majority fcVote htie
  exact missing_finance_council_consent_invalidates_c1292 req hown hst hgt hnofc

/-- Under c. 1296, an alienation invalid for lack of canonical formalities yet
valid in civil law ALWAYS gives the competent authority grounds for a personal
or real restitutory action. -/
theorem canon1296_grounds_when_canonically_invalid_and_civilly_valid
    (req : AlienationRequest)
    (hinv : (evaluateAlienation req).validity = .invalid) :
    hasGroundsForRestitutoryAction req true = true ∧
    evaluateCanon1296 req true = .personalOrRealActionAvailable := by
  unfold hasGroundsForRestitutoryAction evaluateCanon1296
  rw [hinv]
  decide

/-- Under c. 1296, when canonical formalities for validity were satisfied, no
c. 1296 restitutory action arises. -/
theorem canon1296_no_action_when_canonically_valid
    (req : AlienationRequest) (civillyValid : Bool)
    (hval : (evaluateAlienation req).validity = .valid) :
    hasGroundsForRestitutoryAction req civillyValid = false ∧
    evaluateCanon1296 req civillyValid = .noActionNeeded := by
  unfold hasGroundsForRestitutoryAction evaluateCanon1296
  rw [hval]
  cases civillyValid <;> decide

/-! ### Self-Dealing & Kinship Prohibition (c. 1298; Book I cc. 108–109) -/

/-- Returns `true` iff a consanguinity or affinity relation (computed via Book I
cc. 108–109 `KinshipRelation`) falls within the conflict-of-interest boundary of
c. 1298: any degree in the direct line, or up to and including the 4th degree in
the collateral line (siblings = 2, aunt/uncle/niece/nephew = 3, first cousins = 4;
first cousins once removed = 5 and second cousins = 6 are outside the boundary). -/
def withinCanon1298Kinship (k : KinshipRelation) : Bool :=
  match k.line with
  | .direct => true
  | .collateral => decide (k.degree ≤ 4)

/-- Evaluates whether an affinity relation (`AffinityRelation` from Book I c. 109)
falls within the c. 1298 kinship bar. If the underlying marriage is invalid, no
canonical affinity arises (c. 109 §1), so it returns `false`. -/
def withinCanon1298Affinity (a : AffinityRelation) : Bool :=
  match a.toKinship with
  | some k => withinCanon1298Kinship k
  | none => false

/-- Relationship of a buyer or lessee to the administrator of the ecclesiastical
goods (c. 1298). -/
inductive CounterpartyRelation where
  /-- The administrator of the ecclesiastical goods themselves. -/
  | selfAdministrator
  /-- Blood relative of an administrator (consanguinity, c. 108 + c. 1298). -/
  | consanguinity (rel : KinshipRelation)
  /-- Relative by marriage of an administrator (affinity, c. 109 + c. 1298). -/
  | affinity (rel : AffinityRelation)
  /-- Unrelated third party. -/
  | unrelated
  deriving DecidableEq, Repr, BEq

namespace CounterpartyRelation

/-- Returns `true` iff the counterparty falls within the class of persons
restricted by c. 1298 (the administrator themselves, or relatives up to the 4th
degree of consanguinity or affinity). -/
def isRestrictedByCanon1298 : CounterpartyRelation → Bool
  | .selfAdministrator => true
  | .consanguinity k => withinCanon1298Kinship k
  | .affinity a => withinCanon1298Affinity a
  | .unrelated => false

/-- Constructs a `CounterpartyRelation` directly from person IDs and an optional
Book I consanguinity relation (such as from `romanConsanguinity` or a pedigree
evaluator). Identical IDs map to `.selfAdministrator`. -/
def fromPersonsAndConsanguinity (adminId counterpartyId : Nat)
    (consang : Option KinshipRelation) : CounterpartyRelation :=
  if adminId == counterpartyId then
    .selfAdministrator
  else
    match consang with
    | some k => .consanguinity k
    | none => .unrelated

end CounterpartyRelation

/-- Transaction type regulated by c. 1298 (sale or lease). -/
inductive SelfDealingTxKind where
  | sale
  | lease
  deriving DecidableEq, Repr, BEq

/-- A proposed sale or lease of temporal goods evaluated under c. 1298. -/
structure SelfDealingCase where
  /-- Temporal good proposed for sale or lease. -/
  good : TemporalGood
  /-- Whether the contract is a sale or a lease (c. 1298). -/
  txKind : SelfDealingTxKind
  /-- Relationship of the buyer/lessee to the administrator of the goods. -/
  counterparty : CounterpartyRelation
  /-- True iff special written permission of competent authority was obtained
  (*specialis competentis auctoritatis licentia scripto data*, c. 1298). -/
  hasSpecialWrittenPermission : Bool
  /-- True iff particular/diocesan law expressly attaches invalidity (c. 10) to
  unauthorized self-dealing transactions; `false` reflects universal law c. 1298,
  which uses prohibitory phrasing (*non sunt vendenda nec locanda*). -/
  particularLawInvalidates : Bool := false
  deriving DecidableEq, Repr, BEq

/-- Returns `true` iff the sale or lease is permitted by c. 1298 (i.e., NOT
blocked by the self-dealing / 4th-degree kinship prohibition). -/
def isPermittedUnderCanon1298 (c : SelfDealingCase) : Bool :=
  !(c.good.isEcclesiasticalGood &&
    !c.good.isMinimalValue &&
    c.counterparty.isRestrictedByCanon1298 &&
    !c.hasSpecialWrittenPermission)

/-- Evaluates the canonical outcome of a sale or lease under c. 1298 (in harmony
with Book I c. 10: universal c. 1298 is a prohibitory norm rendering violations
illicit, and invalid only if particular law expressly invalidates or independent
alienation validity norms of cc. 1291–1292 are breached). -/
def evaluateSelfDealing (c : SelfDealingCase) : ActOutcome :=
  if isPermittedUnderCanon1298 c then
    ActOutcome.validLicit
  else if c.particularLawInvalidates then
    ActOutcome.invalidIllicit
  else
    ActOutcome.validIllicit

/-- Under c. 1298, selling or leasing a non-minimal ecclesiastical good to the
administrator themselves without special written permission is BLOCKED (illicit). -/
theorem canon1298_blocks_self_administrator (c : SelfDealingCase)
    (hecc : c.good.isEcclesiasticalGood = true)
    (hnonmin : c.good.isMinimalValue = false)
    (hself : c.counterparty = .selfAdministrator)
    (hnoperm : c.hasSpecialWrittenPermission = false) :
    isPermittedUnderCanon1298 c = false ∧
    (evaluateSelfDealing c).liceity = .illicit := by
  have hblk : isPermittedUnderCanon1298 c = false := by
    simp [isPermittedUnderCanon1298, hecc, hnonmin, hself,
      CounterpartyRelation.isRestrictedByCanon1298, hnoperm]
  refine ⟨hblk, ?_⟩
  unfold evaluateSelfDealing
  rw [hblk]
  cases c.particularLawInvalidates <;> rfl

/-- Under c. 1298, selling or leasing a non-minimal ecclesiastical good to any
direct-line blood relative of the administrator without special written
permission is BLOCKED. -/
theorem canon1298_blocks_direct_line_consanguinity (c : SelfDealingCase) (deg : Nat)
    (hecc : c.good.isEcclesiasticalGood = true)
    (hnonmin : c.good.isMinimalValue = false)
    (hrel : c.counterparty = .consanguinity ⟨.direct, deg⟩)
    (hnoperm : c.hasSpecialWrittenPermission = false) :
    isPermittedUnderCanon1298 c = false ∧
    (evaluateSelfDealing c).liceity = .illicit := by
  have hblk : isPermittedUnderCanon1298 c = false := by
    simp [isPermittedUnderCanon1298, hecc, hnonmin, hrel,
      CounterpartyRelation.isRestrictedByCanon1298, withinCanon1298Kinship, hnoperm]
  refine ⟨hblk, ?_⟩
  unfold evaluateSelfDealing
  rw [hblk]
  cases c.particularLawInvalidates <;> rfl

/-- Under c. 1298, selling or leasing a non-minimal ecclesiastical good to a
collateral blood relative up to and including the 4th degree (siblings, aunts/uncles,
nieces/nephews, first cousins) without special written permission is BLOCKED. -/
theorem canon1298_blocks_collateral_consanguinity_le_four (c : SelfDealingCase) (deg : Nat)
    (hecc : c.good.isEcclesiasticalGood = true)
    (hnonmin : c.good.isMinimalValue = false)
    (hrel : c.counterparty = .consanguinity ⟨.collateral, deg⟩)
    (hdeg : deg ≤ 4)
    (hnoperm : c.hasSpecialWrittenPermission = false) :
    isPermittedUnderCanon1298 c = false ∧
    (evaluateSelfDealing c).liceity = .illicit := by
  have hblk : isPermittedUnderCanon1298 c = false := by
    simp [isPermittedUnderCanon1298, hecc, hnonmin, hrel,
      CounterpartyRelation.isRestrictedByCanon1298, withinCanon1298Kinship, hdeg, hnoperm]
  refine ⟨hblk, ?_⟩
  unfold evaluateSelfDealing
  rw [hblk]
  cases c.particularLawInvalidates <;> rfl

/-- Under c. 1298 and Book I c. 109, selling or leasing a non-minimal
ecclesiastical good to an affine (in-law from a valid marriage) in the direct
line or up to the 4th collateral degree without special written permission is
BLOCKED. -/
theorem canon1298_blocks_valid_affinity_within_fourth_degree
    (c : SelfDealingCase) (k : KinshipRelation)
    (hecc : c.good.isEcclesiasticalGood = true)
    (hnonmin : c.good.isMinimalValue = false)
    (hrel : c.counterparty = .affinity ⟨true, k⟩)
    (hkin : withinCanon1298Kinship k = true)
    (hnoperm : c.hasSpecialWrittenPermission = false) :
    isPermittedUnderCanon1298 c = false ∧
    (evaluateSelfDealing c).liceity = .illicit := by
  have hblk : isPermittedUnderCanon1298 c = false := by
    simp [isPermittedUnderCanon1298, hecc, hnonmin, hrel,
      CounterpartyRelation.isRestrictedByCanon1298, withinCanon1298Affinity,
      AffinityRelation.toKinship, hkin, hnoperm]
  refine ⟨hblk, ?_⟩
  unfold evaluateSelfDealing
  rw [hblk]
  cases c.particularLawInvalidates <;> rfl

/-- Under c. 1298, collateral blood relatives BEYOND the 4th degree (`degree ≥ 5`,
e.g. first cousins once removed or second cousins) are NOT barred by c. 1298. -/
theorem canon1298_allows_collateral_consanguinity_beyond_four
    (c : SelfDealingCase) (deg : Nat)
    (hrel : c.counterparty = .consanguinity ⟨.collateral, deg⟩)
    (hdeg : deg ≥ 5) :
    isPermittedUnderCanon1298 c = true ∧
    evaluateSelfDealing c = ActOutcome.validLicit := by
  have hnotle : ¬ (deg ≤ 4) := by omega
  have hallow : isPermittedUnderCanon1298 c = true := by
    simp [isPermittedUnderCanon1298, hrel, CounterpartyRelation.isRestrictedByCanon1298,
      withinCanon1298Kinship, hnotle]
  exact ⟨hallow, by simp [evaluateSelfDealing, hallow]⟩

/-- Under c. 1298 and Book I c. 109, collateral affines BEYOND the 4th degree
(`degree ≥ 5`) are NOT barred by c. 1298. -/
theorem canon1298_allows_collateral_affinity_beyond_four
    (c : SelfDealingCase) (mv : Bool) (deg : Nat)
    (hrel : c.counterparty = .affinity ⟨mv, ⟨.collateral, deg⟩⟩)
    (hdeg : deg ≥ 5) :
    isPermittedUnderCanon1298 c = true ∧
    evaluateSelfDealing c = ActOutcome.validLicit := by
  have hnotle : ¬ (deg ≤ 4) := by omega
  have hallow : isPermittedUnderCanon1298 c = true := by
    cases mv <;>
      simp [isPermittedUnderCanon1298, hrel, CounterpartyRelation.isRestrictedByCanon1298,
        withinCanon1298Affinity, AffinityRelation.toKinship, withinCanon1298Kinship, hnotle]
  exact ⟨hallow, by simp [evaluateSelfDealing, hallow]⟩

/-- Cross-book Book I c. 109 §1 + Book V c. 1298 bridge: an invalid marriage
generates NO canonical affinity, so c. 1298 affinity restrictions do not trigger. -/
theorem canon1298_invalid_marriage_creates_no_affinity_bar
    (c : SelfDealingCase) (k : KinshipRelation)
    (hrel : c.counterparty = .affinity ⟨false, k⟩) :
    isPermittedUnderCanon1298 c = true ∧
    evaluateSelfDealing c = ActOutcome.validLicit := by
  have hallow : isPermittedUnderCanon1298 c = true := by
    simp [isPermittedUnderCanon1298, hrel, CounterpartyRelation.isRestrictedByCanon1298,
      withinCanon1298Affinity, AffinityRelation.toKinship]
  exact ⟨hallow, by simp [evaluateSelfDealing, hallow]⟩

/-- Under c. 1298, assets of minimal value (*res minimi momenti*) are exempt
from the self-dealing / kinship prohibition. -/
theorem canon1298_allows_minimal_value_asset (c : SelfDealingCase)
    (hmin : c.good.isMinimalValue = true) :
    isPermittedUnderCanon1298 c = true ∧
    evaluateSelfDealing c = ActOutcome.validLicit := by
  have hallow : isPermittedUnderCanon1298 c = true := by
    simp [isPermittedUnderCanon1298, hmin]
  exact ⟨hallow, by simp [evaluateSelfDealing, hallow]⟩

/-- Under c. 1298, obtaining special written permission of competent authority
lifts the prohibition for administrators and their relatives. -/
theorem canon1298_allows_with_special_written_permission (c : SelfDealingCase)
    (hperm : c.hasSpecialWrittenPermission = true) :
    isPermittedUnderCanon1298 c = true ∧
    evaluateSelfDealing c = ActOutcome.validLicit := by
  have hallow : isPermittedUnderCanon1298 c = true := by
    simp [isPermittedUnderCanon1298, hperm]
  exact ⟨hallow, by simp [evaluateSelfDealing, hallow]⟩

/-- Under c. 1257 §2 and c. 1298, goods of a private juridic person are not
ecclesiastical goods and are not restricted by c. 1298. -/
theorem canon1298_exempts_private_juridic_person (c : SelfDealingCase)
    (hpriv : c.good.owner = .privateJuridicPerson) :
    isPermittedUnderCanon1298 c = true ∧
    evaluateSelfDealing c = ActOutcome.validLicit := by
  have hnecc : c.good.isEcclesiasticalGood = false :=
    private_juridic_person_goods_not_ecclesiastical c.good hpriv
  have hallow : isPermittedUnderCanon1298 c = true := by
    simp [isPermittedUnderCanon1298, hnecc]
  exact ⟨hallow, by simp [evaluateSelfDealing, hallow]⟩

/-- Direct bridge to Book I `romanConsanguinity` (c. 108 §§2–3): any two distinct
persons with generation distances `d1, d2` to a common ancestor fall within c. 1298
iff either one is a direct ancestor/descendant (`d1 = 0 ∨ d2 = 0`) or their
collateral degree `d1 + d2 ≤ 4`. -/
theorem romanConsanguinity_within_canon1298_iff (d1 d2 : Nat)
    (hne : ¬ (d1 = 0 ∧ d2 = 0)) :
    (match romanConsanguinity d1 d2 with
     | some k => withinCanon1298Kinship k
     | none => false) = true ↔ (d1 = 0 ∨ d2 = 0 ∨ d1 + d2 ≤ 4) := by
  cases d1 with
  | zero =>
    cases d2 with
    | zero => exact absurd ⟨rfl, rfl⟩ hne
    | succ n => simp [romanConsanguinity, withinCanon1298Kinship]
  | succ m =>
    cases d2 with
    | zero => simp [romanConsanguinity, withinCanon1298Kinship]
    | succ n =>
      simp [romanConsanguinity, withinCanon1298Kinship]

/-! ## Section 4: Pious Wills & Pious Foundations (cc. 1299–1310) -/

/-- Mode by which the faithful dispose of goods for pious causes (c. 1299 §1). -/
inductive DispositionMode where
  /-- Gift made during life (*actu inter vivos*). -/
  | interVivos
  /-- Testamentary disposition taking effect upon death (*actu mortis causa*). -/
  | mortisCausae
  deriving DecidableEq, Repr, BEq

/-- A pious will or disposition of the faithful (cc. 1299–1301). -/
structure PiousWill where
  mode : DispositionMode
  /-- Donor is able by natural law and canon law to dispose of their goods freely (c. 1299 §1). -/
  donorHasCapacity : Bool
  /-- The pious will has been legitimately accepted (c. 1300). -/
  legitimatelyAccepted : Bool
  /-- The donor's will is faithfully executed, including administration and
  distribution of goods (c. 1300). -/
  executedFaithfully : Bool
  /-- True iff the instrument contains a clause restricting the Ordinary's right
  of vigilance/execution (c. 1301 §3: any such clause is considered non-existent). -/
  containsAntiOrdinaryVigilanceClause : Bool := false
  deriving DecidableEq, Repr, BEq

/-- Under c. 1300, legitimately accepted pious wills of a capable donor impose a
strict obligation of most diligent faithful execution. -/
def PiousWill.obligatesFaithfulExecution (w : PiousWill) : Bool :=
  w.donorHasCapacity && w.legitimatelyAccepted

/-- Under c. 1301 §3, any clause contrary to the Ordinary's right as executor
and overseer of pious wills is considered non-existent (*pro non adiecta habeatur*). -/
def PiousWill.antiVigilanceClauseHasEffect (_ : PiousWill) : Bool :=
  false

/-- Evaluates the execution of a pious will under cc. 1299–1300. -/
def evaluatePiousWillExecution (w : PiousWill) : ActOutcome :=
  if !w.donorHasCapacity then
    ActOutcome.invalidIllicit
  else if w.legitimatelyAccepted && !w.executedFaithfully then
    ActOutcome.validIllicit
  else
    ActOutcome.validLicit

/-- Under c. 1300, failing to execute a legitimately accepted pious will of a
capable donor is canonically illicit. -/
theorem pious_will_unfaithful_execution_illicit (w : PiousWill)
    (hcap : w.donorHasCapacity = true)
    (hacc : w.legitimatelyAccepted = true)
    (hunf : w.executedFaithfully = false) :
    w.obligatesFaithfulExecution = true ∧
    evaluatePiousWillExecution w = ActOutcome.validIllicit := by
  simp [PiousWill.obligatesFaithfulExecution, evaluatePiousWillExecution, hcap, hacc, hunf]

/-- Under c. 1300, faithful execution of a legitimately accepted pious will is
valid and licit (regardless of any invalid anti-vigilance clause under c. 1301 §3). -/
theorem pious_will_faithful_execution_valid_licit (w : PiousWill)
    (hcap : w.donorHasCapacity = true)
    (hfaith : w.executedFaithfully = true) :
    evaluatePiousWillExecution w = ActOutcome.validLicit ∧
    w.antiVigilanceClauseHasEffect = false := by
  simp [evaluatePiousWillExecution, PiousWill.antiVigilanceClauseHasEffect, hcap, hfaith]

/-! ### Reduction of Mass Obligations (c. 1308: 1983 CIC & 2022 *Competentias quasdam decernere*) -/

/-- Request to reduce obligations of celebrating Masses (c. 1308). -/
structure MassReductionRequest where
  /-- Ecclesiastical authority attempting to reduce the Mass obligations. -/
  actingAuthority : AuthorityLevel
  /-- True iff a just and necessary cause exists (*nonnisi ob iustam et necessariam
  causam*, c. 1308 §1). -/
  hasJustAndNecessaryCause : Bool
  /-- True iff the charter/tables of foundation expressly grant reduction power
  to the Ordinary on account of diminished revenues (1983 CIC c. 1308 §2). -/
  foundationCharterGrantsOrdinary : Bool := false
  /-- True iff the case falls under c. 1308 §3 (1983) / §2 (2022): independently
  founded legacy Masses with diminished revenues and no obligor effectively
  compellable to increase the offering (Diocesan Bishop competent). -/
  independentLegacyDiminishedRevenue : Bool := false
  /-- True iff the case falls under c. 1308 §4 (1983) / §3 (2022): Masses binding
  an ecclesiastical institute whose revenue has become insufficient for its
  proper purpose (Diocesan Bishop competent). -/
  instituteRevenueInsufficient : Bool := false
  deriving DecidableEq, Repr, BEq

/-- Evaluates a Mass obligation reduction under the **1983 CIC c. 1308 §§1–4**:
- Always requires a just and necessary cause (c. 1308 §1).
- Reserved to the **Apostolic See** (c. 1308 §1), EXCEPT:
  - if expressly provided in the foundation tables/charter, the Ordinary
    (`localOrdinary` or higher) may reduce (c. 1308 §2);
  - for independently founded legacy Masses with diminished revenue and no
    compellable obligor (§3) or ecclesiastical institutes with insufficient revenue
    (§4), the Diocesan Bishop (or Apostolic See) is competent. -/
def evaluateMassReduction (req : MassReductionRequest) : ActOutcome :=
  if !req.hasJustAndNecessaryCause then
    ActOutcome.invalidIllicit
  else if req.actingAuthority == .apostolicSee then
    ActOutcome.validLicit
  else if req.foundationCharterGrantsOrdinary &&
          req.actingAuthority.isLocalOrdinaryOrHigher then
    ActOutcome.validLicit
  else if (req.independentLegacyDiminishedRevenue || req.instituteRevenueInsufficient) &&
          req.actingAuthority.atLeast .diocesanBishop then
    ActOutcome.validLicit
  else
    ActOutcome.invalidIllicit

/-- Evaluates a Mass obligation reduction under the **2022 *Competentias quasdam
decernere*** revision of c. 1308 §1, which decentralized general reduction power
(for a just and necessary cause) from the Apostolic See to the **Diocesan Bishop**
(and supreme moderators of clerical institutes/societies). -/
def evaluateMassReductionPost2022 (req : MassReductionRequest) : ActOutcome :=
  if !req.hasJustAndNecessaryCause then
    ActOutcome.invalidIllicit
  else if req.actingAuthority.atLeast .diocesanBishop then
    ActOutcome.validLicit
  else if req.foundationCharterGrantsOrdinary &&
          req.actingAuthority.isLocalOrdinaryOrHigher then
    ActOutcome.validLicit
  else
    ActOutcome.invalidIllicit

/-- Under 1983 CIC c. 1308 §1, reduction of Mass obligations is RESERVED to the
Apostolic See: absent an express grant in the foundation charter (or the §§3–4
diminished-revenue exceptions), NO authority below the Apostolic See (including a
Diocesan Bishop or Local Ordinary) can validly reduce Mass obligations. -/
theorem mass_reduction_reserved_to_apostolic_see (req : MassReductionRequest)
    (hnocharter : req.foundationCharterGrantsOrdinary = false)
    (hnoleg : req.independentLegacyDiminishedRevenue = false)
    (hnoinst : req.instituteRevenueInsufficient = false)
    (hnotap : req.actingAuthority ≠ .apostolicSee) :
    evaluateMassReduction req = ActOutcome.invalidIllicit := by
  have hbeq : (req.actingAuthority == .apostolicSee) = false := by
    cases ha : req.actingAuthority
    · exact absurd ha hnotap
    · rfl
    · rfl
    · rfl
    · rfl
    · rfl
  unfold evaluateMassReduction
  cases hcause : req.hasJustAndNecessaryCause <;>
    simp [hbeq, hnocharter, hnoleg, hnoinst]

/-- Under 1983 CIC c. 1308 §1, the Apostolic See validly reduces Mass obligations
whenever a just and necessary cause is present. -/
theorem mass_reduction_valid_by_apostolic_see (req : MassReductionRequest)
    (hap : req.actingAuthority = .apostolicSee)
    (hcause : req.hasJustAndNecessaryCause = true) :
    evaluateMassReduction req = ActOutcome.validLicit := by
  unfold evaluateMassReduction
  rw [hap, hcause]
  rfl

/-- Under 1983 CIC c. 1308 §2, if the foundation charter/tables expressly grant
reduction power to the Ordinary and a just and necessary cause exists, a Local
Ordinary (or higher) validly reduces the Mass obligations. -/
theorem mass_reduction_valid_by_ordinary_when_charter_grants (req : MassReductionRequest)
    (hcharter : req.foundationCharterGrantsOrdinary = true)
    (hord : req.actingAuthority.isLocalOrdinaryOrHigher = true)
    (hcause : req.hasJustAndNecessaryCause = true) :
    evaluateMassReduction req = ActOutcome.validLicit := by
  unfold evaluateMassReduction
  cases hap : (req.actingAuthority == .apostolicSee) <;>
    simp [hcause, hcharter, hord]

/-- Under BOTH the 1983 CIC and the 2022 *Competentias quasdam decernere* revision
of c. 1308 §1, a just and necessary cause is strictly required; without it, even
the Apostolic See / Diocesan Bishop fails the canon's precondition. -/
theorem mass_reduction_requires_just_and_necessary_cause (req : MassReductionRequest)
    (hnocause : req.hasJustAndNecessaryCause = false) :
    evaluateMassReduction req = ActOutcome.invalidIllicit ∧
    evaluateMassReductionPost2022 req = ActOutcome.invalidIllicit := by
  simp [evaluateMassReduction, evaluateMassReductionPost2022, hnocause]

/-- Historical decentralization theorem (1983 CIC vs. 2022 *Competentias quasdam
decernere*): for a general Mass-obligation reduction with just and necessary cause
(no charter clause or §§3–4 revenue exception), a Diocesan Bishop lacked competence
under the 1983 text (`invalidIllicit`) but gained direct competence under the 2022
revision (`validLicit`). -/
theorem mass_reduction_2022_decentralizes_to_diocesan_bishop :
    let req : MassReductionRequest :=
      { actingAuthority := .diocesanBishop
        hasJustAndNecessaryCause := true }
    evaluateMassReduction req = ActOutcome.invalidIllicit ∧
    evaluateMassReductionPost2022 req = ActOutcome.validLicit := by
  decide

/-! ### Reduction, Moderation, or Commutation of Other Pious Causes (c. 1310) -/

/-- Type of modification to a pious will or foundation under c. 1310. -/
inductive PiousModificationKind where
  | reduce
  | moderate
  | commute
  deriving DecidableEq, Repr, BEq

/-- Request to reduce, moderate, or commute pious wills/causes other than Mass
obligations (c. 1310). -/
structure PiousCauseModificationRequest where
  /-- Authority acting on the pious cause. -/
  actingAuthority : AuthorityLevel
  /-- Whether the act reduces, moderates, or commutes the obligation. -/
  kind : PiousModificationKind
  /-- True iff the obligations are Mass obligations (excluded from c. 1310 and
  governed strictly by c. 1308). -/
  isMassObligation : Bool := false
  /-- True iff a just and necessary cause exists (c. 1310 §1). -/
  hasJustAndNecessaryCause : Bool
  /-- True iff the founder expressly entrusted this power to the Ordinary
  (required for general moderation/commutation under original 1983 c. 1310 §1). -/
  founderExpresslyEntrustedOrdinary : Bool := false
  /-- True iff fulfillment became impossible through no fault of administrators
  (original 1983 c. 1310 §2 equitable reduction by Ordinary). -/
  impossibleWithoutAdminFault : Bool := false
  /-- True iff interested parties (*ii quorum interest*) were heard (c. 1310 + c. 127 §1). -/
  interestedPartiesHeard : Bool
  /-- True iff the Ordinary's finance council was heard (c. 1310 + c. 127 §1). -/
  financeCouncilHeard : Bool
  /-- True iff the founder's intention is preserved as much as possible (c. 1310). -/
  founderIntentionPreserved : Bool := true
  deriving DecidableEq, Repr, BEq

/-- Evaluates a reduction, moderation, or commutation of a non-Mass pious cause
under c. 1310 (hearing interested parties and finance council, for a just and
necessary cause, preserving founder's intention as much as possible — matching
current c. 1310 §1 post-*Competentias quasdam decernere* and the procedural
consultation requirements of c. 1310 §2 (1983)). -/
def evaluatePiousCauseModification (req : PiousCauseModificationRequest) : ActOutcome :=
  if req.isMassObligation || !req.hasJustAndNecessaryCause then
    ActOutcome.invalidIllicit
  else if req.actingAuthority == .apostolicSee then
    if req.founderIntentionPreserved then ActOutcome.validLicit else ActOutcome.validIllicit
  else if !req.actingAuthority.isLocalOrdinaryOrHigher then
    ActOutcome.invalidIllicit
  else if !(req.interestedPartiesHeard && req.financeCouncilHeard) then
    ActOutcome.invalidIllicit
  else if !req.founderIntentionPreserved then
    ActOutcome.validIllicit
  else
    ActOutcome.validLicit

/-- Evaluates a non-Mass pious cause modification under the **original 1983 CIC
c. 1310 §§1–3**, where an Ordinary could modify only if (a) the founder expressly
entrusted that power (§1), or (b) equitable reduction was needed due to
impossibility without administrator fault after hearing interested parties and the
finance council (§2); otherwise recourse had to be made to the Apostolic See (§3). -/
def evaluatePiousCauseModification1983 (req : PiousCauseModificationRequest) : ActOutcome :=
  if req.isMassObligation || !req.hasJustAndNecessaryCause then
    ActOutcome.invalidIllicit
  else if req.actingAuthority == .apostolicSee then
    if req.founderIntentionPreserved then ActOutcome.validLicit else ActOutcome.validIllicit
  else if !req.actingAuthority.isLocalOrdinaryOrHigher then
    ActOutcome.invalidIllicit
  else if req.founderExpresslyEntrustedOrdinary then
    if req.founderIntentionPreserved then ActOutcome.validLicit else ActOutcome.validIllicit
  else if req.kind == .reduce && req.impossibleWithoutAdminFault &&
          req.interestedPartiesHeard && req.financeCouncilHeard then
    if req.founderIntentionPreserved then ActOutcome.validLicit else ActOutcome.validIllicit
  else
    ActOutcome.invalidIllicit

/-- Under c. 1310, Mass obligations CANNOT be modified through c. 1310; they are
governed strictly by c. 1308. -/
theorem pious_modification_excludes_mass_obligations (req : PiousCauseModificationRequest)
    (hmass : req.isMassObligation = true) :
    evaluatePiousCauseModification req = ActOutcome.invalidIllicit ∧
    evaluatePiousCauseModification1983 req = ActOutcome.invalidIllicit := by
  simp [evaluatePiousCauseModification, evaluatePiousCauseModification1983, hmass]

/-- Under c. 1310, no modification of a pious will is valid without a just and
necessary cause. -/
theorem pious_modification_requires_just_and_necessary_cause
    (req : PiousCauseModificationRequest)
    (hnocause : req.hasJustAndNecessaryCause = false) :
    evaluatePiousCauseModification req = ActOutcome.invalidIllicit := by
  simp [evaluatePiousCauseModification, hnocause]

/-- Under c. 1310 and c. 127 §1, an Ordinary (below the Apostolic See) cannot
validly modify a pious cause without hearing BOTH interested parties AND the
finance council. -/
theorem pious_modification_ordinary_requires_hearing_parties_and_finance_council
    (req : PiousCauseModificationRequest)
    (hnotap : req.actingAuthority ≠ .apostolicSee)
    (hmiss : req.interestedPartiesHeard = false ∨ req.financeCouncilHeard = false) :
    evaluatePiousCauseModification req = ActOutcome.invalidIllicit := by
  have hbeq : (req.actingAuthority == .apostolicSee) = false := by
    cases ha : req.actingAuthority
    · exact absurd ha hnotap
    · rfl
    · rfl
    · rfl
    · rfl
    · rfl
  unfold evaluatePiousCauseModification
  rcases hmiss with hnp | hnf
  · cases h1 : req.isMassObligation <;>
    cases h2 : req.hasJustAndNecessaryCause <;>
    cases h3 : req.actingAuthority.isLocalOrdinaryOrHigher <;>
    simp [hbeq, hnp]
  · cases h1 : req.isMassObligation <;>
    cases h2 : req.hasJustAndNecessaryCause <;>
    cases h3 : req.actingAuthority.isLocalOrdinaryOrHigher <;>
    simp [hbeq, hnf]

/-- Under c. 1310, a pastor or priest below the level of Local Ordinary cannot
validly reduce, moderate, or commute pious wills. -/
theorem pious_modification_incompetent_below_ordinary (req : PiousCauseModificationRequest)
    (hlow : req.actingAuthority.isLocalOrdinaryOrHigher = false) :
    evaluatePiousCauseModification req = ActOutcome.invalidIllicit := by
  have hnotap : (req.actingAuthority == .apostolicSee) = false := by
    cases ha : req.actingAuthority
    · rw [ha] at hlow
      simp [AuthorityLevel.isLocalOrdinaryOrHigher, AuthorityLevel.atLeast,
        AuthorityLevel.rank] at hlow
    · rfl
    · rfl
    · rfl
    · rfl
    · rfl
  unfold evaluatePiousCauseModification
  cases req.isMassObligation <;> cases req.hasJustAndNecessaryCause <;>
    simp [hnotap, hlow]

/-- Under c. 1310, a Local Ordinary (or Diocesan Bishop) validly and licitly
modifies a non-Mass pious cause when there is a just and necessary cause, both
interested parties and the finance council have been heard, and the founder's
intention is preserved as much as possible. -/
theorem pious_modification_ordinary_valid_licit (req : PiousCauseModificationRequest)
    (hnomass : req.isMassObligation = false)
    (hcause : req.hasJustAndNecessaryCause = true)
    (hord : req.actingAuthority.isLocalOrdinaryOrHigher = true)
    (hparties : req.interestedPartiesHeard = true)
    (hfc : req.financeCouncilHeard = true)
    (hint : req.founderIntentionPreserved = true) :
    evaluatePiousCauseModification req = ActOutcome.validLicit := by
  unfold evaluatePiousCauseModification
  cases hap : (req.actingAuthority == .apostolicSee) <;>
    simp [hnomass, hcause, hord, hparties, hfc, hint]

/-- Under original 1983 CIC c. 1310 §§1–3, an Ordinary could NOT commute a pious
will absent an express grant from the founder (requiring recourse to the Apostolic
See under §3), whereas the 2022 *Competentias quasdam decernere* revision allows
the Ordinary to commute for a just and necessary cause after hearing interested
parties and the finance council. -/
theorem pious_commutation_1983_vs_2022_contrast :
    let req : PiousCauseModificationRequest :=
      { actingAuthority := .localOrdinary
        kind := .commute
        hasJustAndNecessaryCause := true
        founderExpresslyEntrustedOrdinary := false
        impossibleWithoutAdminFault := false
        interestedPartiesHeard := true
        financeCouncilHeard := true
        founderIntentionPreserved := true }
    evaluatePiousCauseModification1983 req = ActOutcome.invalidIllicit ∧
    evaluatePiousCauseModification req = ActOutcome.validLicit := by
  decide

/-! ## Section 5: Verified Book V Concrete Scenarios -/

/-- Representative regional Episcopal Conference thresholds (`minSum = 25_000`,
`maxSum = 5_000_000`). -/
def sampleConferenceThresholds : AlienationThresholds :=
  { minSum := 25_000
    maxSum := 5_000_000
    min_le_max := by decide }

/-- Scenario 1: Alienating a $2,000 *ex-voto* gold chalice (far below `minSum`)
without Holy See permission is STILL invalid under c. 1292 §2. -/
theorem scenario_low_value_ex_voto_invalid_without_holy_see :
    let req : AlienationRequest :=
      { good :=
          { owner := .publicDiocesanOrSubject
            value := 2_000
            isStablePatrimony := false
            nature := .exVotoGift }
        thresholds := sampleConferenceThresholds
        permissions :=
          { diocesanBishopPermission := true
            financeCouncilConsent := true
            collegeOfConsultorsConsent := true
            interestedPartiesConsent := true
            holySeePermission := false }
        justCause := some .urgentNecessity
        hasWrittenExpertAppraisal := true }
    evaluateAlienation req = ActOutcome.invalidIllicit := by
  decide

/-- Scenario 2: Alienating a $500,000 diocesan parcel with all four c. 1292 §1
consents/permissions, but WITHOUT a written expert appraisal (c. 1293 §1 n. 2°),
is canonically VALID yet ILLICIT. -/
theorem scenario_missing_appraisal_valid_yet_illicit :
    let req : AlienationRequest :=
      { good :=
          { owner := .publicDiocesanOrSubject
            value := 500_000
            isStablePatrimony := true }
        thresholds := sampleConferenceThresholds
        permissions :=
          { diocesanBishopPermission := true
            financeCouncilConsent := true
            collegeOfConsultorsConsent := true
            interestedPartiesConsent := true }
        justCause := some .evidentUtility
        hasWrittenExpertAppraisal := false }
    evaluateAlienation req = ActOutcome.validIllicit := by
  decide

/-- Scenario 3: Leasing parish real estate to the administrator's first cousin
(4th degree collateral consanguinity via `romanConsanguinity 2 2`) without special
written permission is BLOCKED under c. 1298, whereas leasing to a second cousin
(6th degree collateral via `romanConsanguinity 3 3`) is PERMITTED. -/
theorem scenario_first_cousin_blocked_second_cousin_allowed :
    let parishLand : TemporalGood :=
      { owner := .publicDiocesanOrSubject
        value := 200_000
        isStablePatrimony := true
        isMinimalValue := false }
    let firstCousinLease : SelfDealingCase :=
      { good := parishLand
        txKind := .lease
        counterparty := CounterpartyRelation.fromPersonsAndConsanguinity 10 20
          (romanConsanguinity 2 2)
        hasSpecialWrittenPermission := false }
    let secondCousinLease : SelfDealingCase :=
      { good := parishLand
        txKind := .lease
        counterparty := CounterpartyRelation.fromPersonsAndConsanguinity 10 30
          (romanConsanguinity 3 3)
        hasSpecialWrittenPermission := false }
    isPermittedUnderCanon1298 firstCousinLease = false ∧
    isPermittedUnderCanon1298 secondCousinLease = true := by
  decide

/-! ## Section 6: Acquisition of Goods, Offerings, Taxation & Prescription (cc. 1259–1272) -/

/-! ### Voluntary Offerings, Refusal, Acceptance & Purpose Binding (c. 1267 §§1–3) -/

/-- Presumed legal recipient of a voluntary offering given to a superior or
administrator of an ecclesiastical juridic person (c. 1267 §1). -/
inductive OfferingRecipientPresumption where
  /-- Presumed given to the juridic person itself (default under c. 1267 §1,
  even for a private juridic person). -/
  | presumedToJuridicPerson
  /-- Given personally to the superior/administrator because the contrary is
  clearly established (*nisi contrarium constet*, c. 1267 §1). -/
  | personalToAdministrator
  deriving DecidableEq, Repr, BEq

/-- Record of a voluntary offering given to superiors or administrators of an
ecclesiastical juridic person (c. 1267 §§1–3). -/
structure VoluntaryOffering where
  /-- Juridic person whose superior or administrator received the offering
  (public or private, c. 1267 §1). -/
  recipientOrg : JuridicPersonKind
  /-- True iff the contrary is clearly established (*nisi contrarium constet*,
  c. 1267 §1), rebutting the presumption of gift to the juridic person. -/
  contraryEstablished : Bool := false
  /-- True iff the offering is a matter of greater importance (*in rebus maioris
  momenti*, c. 1267 §2). -/
  ofGreaterImportance : Bool := false
  /-- True iff the offering is burdened by a modal obligation or condition
  (*onere modali vel condicione gravantur*, c. 1267 §2). -/
  burdenedByModalObligationOrCondition : Bool := false
  /-- True iff the faithful gave the offering for a definite specified purpose
  (*ad certum finem*, c. 1267 §3). -/
  hasDesignatedPurpose : Bool := false
  /-- True iff the offering is applied exclusively to that designated purpose
  (c. 1267 §3). -/
  appliedToDesignatedPurpose : Bool := true
  deriving DecidableEq, Repr, BEq

/-- Under c. 1267 §1, offerings given to superiors or administrators of ANY
ecclesiastical juridic person — even a private one (*etiam privatae*) — are
presumed given to the juridic person itself unless the contrary is established. -/
def presumedOwnerOfOffering (off : VoluntaryOffering) : OfferingRecipientPresumption :=
  if off.contraryEstablished then
    .personalToAdministrator
  else
    .presumedToJuridicPerson

/-- Request to refuse a voluntary offering made to a juridic person (c. 1267 §2). -/
structure OfferingRefusalCase where
  offering : VoluntaryOffering
  /-- True iff there is a just cause for refusing the offering (c. 1267 §2). -/
  hasJustCause : Bool
  /-- True iff permission of the Ordinary has been obtained (required for matters
  of greater importance concerning a public juridic person, c. 1267 §2). -/
  hasOrdinaryPermission : Bool
  deriving DecidableEq, Repr, BEq

/-- Returns `true` iff refusing the offering complies with c. 1267 §2:
for a public juridic person, an offering cannot be refused without a just cause
and, in matters of greater importance, permission of the Ordinary. -/
def isOfferingRefusalLawful (c : OfferingRefusalCase) : Bool :=
  if !c.offering.recipientOrg.isPublic then
    true
  else
    c.hasJustCause && (!c.offering.ofGreaterImportance || c.hasOrdinaryPermission)

/-- Evaluates the canonical outcome of refusing an offering under c. 1267 §2
(respecting c. 10: refusal contrary to c. 1267 §2 is illicit). -/
def evaluateOfferingRefusal (c : OfferingRefusalCase) : ActOutcome :=
  if isOfferingRefusalLawful c then ActOutcome.validLicit else ActOutcome.validIllicit

/-- Request to accept a voluntary offering burdened by a modal obligation or
condition (c. 1267 §2, saving c. 1295). -/
structure BurdenedOfferingAcceptanceCase where
  offering : VoluntaryOffering
  /-- Permission of the Ordinary to accept a burdened/conditional offering (c. 1267 §2). -/
  hasOrdinaryPermission : Bool
  /-- True iff the modal obligation or condition can worsen the patrimonial
  condition of the juridic person, triggering c. 1295 (cc. 1291–1294). -/
  worsensPatrimonialCondition : Bool := false
  /-- Whether the c. 1291–1294 alienation validity requirements (via c. 1295)
  have been satisfied when `worsensPatrimonialCondition = true`. -/
  canon1295FormalitiesValid : Bool := true
  deriving DecidableEq, Repr, BEq

/-- Evaluates accepting a voluntary offering burdened by a modal obligation or
condition under c. 1267 §2 and c. 1295:
- For a public juridic person, if accepting the burden worsens patrimonial
  condition and c. 1295 (cc. 1291–1294) formalities are missing, acceptance is
  INVALID (`invalidIllicit`).
- Otherwise, if burdened by a modal obligation or condition without permission
  of the Ordinary, acceptance is ILLICIT (`validIllicit`). -/
def evaluateBurdenedOfferingAcceptance (c : BurdenedOfferingAcceptanceCase) : ActOutcome :=
  if !c.offering.recipientOrg.isPublic then
    ActOutcome.validLicit
  else if c.offering.burdenedByModalObligationOrCondition &&
          c.worsensPatrimonialCondition &&
          !c.canon1295FormalitiesValid then
    ActOutcome.invalidIllicit
  else if c.offering.burdenedByModalObligationOrCondition && !c.hasOrdinaryPermission then
    ActOutcome.validIllicit
  else
    ActOutcome.validLicit

/-- Under c. 1267 §3, offerings given by the faithful for a definite purpose can
be applied ONLY for that same purpose. -/
def isOfferingApplicationLawful (off : VoluntaryOffering) : Bool :=
  !off.hasDesignatedPurpose || off.appliedToDesignatedPurpose

/-- Under c. 1267 §1, absent contrary proof, an offering given to a superior or
administrator of ANY ecclesiastical juridic person (including a private juridic
person!) is presumed given to the juridic person itself. -/
theorem canon1267_presumed_given_to_juridic_person_even_private (off : VoluntaryOffering)
    (hnocontrary : off.contraryEstablished = false) :
    presumedOwnerOfOffering off = .presumedToJuridicPerson := by
  simp [presumedOwnerOfOffering, hnocontrary]

/-- Under c. 1267 §2, a public juridic person CANNOT lawfully refuse an offering
of greater importance without permission of the Ordinary (even if it claims a
just cause). -/
theorem canon1267_public_greater_importance_refusal_requires_ordinary_permission
    (c : OfferingRefusalCase)
    (hpub : c.offering.recipientOrg.isPublic = true)
    (himp : c.offering.ofGreaterImportance = true)
    (hnoperm : c.hasOrdinaryPermission = false) :
    isOfferingRefusalLawful c = false ∧
    evaluateOfferingRefusal c = ActOutcome.validIllicit := by
  have hlaw : isOfferingRefusalLawful c = false := by
    simp [isOfferingRefusalLawful, hpub, himp, hnoperm]
  exact ⟨hlaw, by simp [evaluateOfferingRefusal, hlaw]⟩

/-- Under c. 1267 §2, a public juridic person CANNOT lawfully refuse any offering
without a just cause. -/
theorem canon1267_public_refusal_requires_just_cause (c : OfferingRefusalCase)
    (hpub : c.offering.recipientOrg.isPublic = true)
    (hnocause : c.hasJustCause = false) :
    isOfferingRefusalLawful c = false ∧
    evaluateOfferingRefusal c = ActOutcome.validIllicit := by
  have hlaw : isOfferingRefusalLawful c = false := by
    simp [isOfferingRefusalLawful, hpub, hnocause]
  exact ⟨hlaw, by simp [evaluateOfferingRefusal, hlaw]⟩

/-- Under c. 1267 §2 and c. 1295, accepting a burdened/conditional offering that
worsens a public juridic person's patrimony without c. 1295 formalities is INVALID;
even if it does not worsen patrimony, accepting it without the Ordinary's
permission is ILLICIT. -/
theorem canon1267_burdened_offering_requires_ordinary_and_c1295
    (c : BurdenedOfferingAcceptanceCase)
    (hpub : c.offering.recipientOrg.isPublic = true)
    (hburd : c.offering.burdenedByModalObligationOrCondition = true) :
    (c.worsensPatrimonialCondition = true → c.canon1295FormalitiesValid = false →
      evaluateBurdenedOfferingAcceptance c = ActOutcome.invalidIllicit) ∧
    (c.hasOrdinaryPermission = false →
      (evaluateBurdenedOfferingAcceptance c).liceity = .illicit) := by
  constructor
  · intro hw hnf
    simp [evaluateBurdenedOfferingAcceptance, hpub, hburd, hw, hnf]
  · intro hnop
    unfold evaluateBurdenedOfferingAcceptance
    cases hw : c.worsensPatrimonialCondition <;>
    cases hnf : c.canon1295FormalitiesValid <;>
      simp [hpub, hburd, hnop, ActOutcome.invalidIllicit, ActOutcome.validIllicit]

/-- Under c. 1267 §3, diverting an offering given for a definite purpose to a
different purpose is unlawful. -/
theorem canon1267_designated_purpose_binding (off : VoluntaryOffering)
    (hdes : off.hasDesignatedPurpose = true)
    (hdivert : off.appliedToDesignatedPurpose = false) :
    isOfferingApplicationLawful off = false := by
  simp [isOfferingApplicationLawful, hdes, hdivert]

/-! ### Diocesan Taxation: Ordinary & Extraordinary Taxes (c. 1263) -/

/-- Category of diocesan tax imposed by the Diocesan Bishop under c. 1263. -/
inductive DiocesanTaxKind where
  /-- Ordinary moderate tax for diocesan needs upon public juridic persons
  subject to the diocesan bishop's governance (c. 1263 sentence 1). -/
  | ordinary
  /-- Extraordinary moderate tax upon other physical and juridic persons,
  permitted ONLY in case of grave necessity (c. 1263 sentence 2). -/
  | extraordinary
  deriving DecidableEq, Repr, BEq

/-- Class of persons targeted by a diocesan tax under c. 1263. -/
inductive TaxTargetClass where
  /-- Public juridic persons subject to the diocesan bishop's governance
  (e.g., parishes, diocesan public institutes; c. 1263 sentence 1). -/
  | publicJuridicPersonSubjectToBishop
  /-- Other physical persons (e.g., individual lay faithful or clerics) or other
  juridic persons (private juridic persons, non-subject public juridic persons;
  c. 1263 sentence 2). -/
  | otherPhysicalOrJuridicPerson
  deriving DecidableEq, Repr, BEq

/-- A diocesan tax decree evaluated under c. 1263 and Book I c. 127 §§1–2. -/
structure DiocesanTaxDecree where
  /-- Authority issuing the tax decree (must be Diocesan Bishop or Apostolic See, c. 1263). -/
  actingAuthority : AuthorityLevel
  /-- Ordinary vs. extraordinary tax (c. 1263). -/
  kind : DiocesanTaxKind
  /-- Persons upon whom the tax is imposed (c. 1263). -/
  target : TaxTargetClass
  /-- Consultation of the diocesan Finance Council (c. 1263 + c. 127 §1). -/
  financeCouncilAdvice : CollegeVote
  /-- Consultation of the Presbyteral Council (c. 1263 + c. 127 §1). -/
  presbyteralCouncilAdvice : CollegeVote
  /-- True iff the tax is imposed for the needs of the diocese (c. 1263). -/
  forDiocesanNeeds : Bool
  /-- True iff the tax is moderate (*tributum moderatum*, c. 1263). -/
  isModerate : Bool
  /-- True iff the tax is proportionate to each subject's income
  (*proportione reddituum*, c. 1263). -/
  isProportionateToIncome : Bool
  /-- True iff a state of grave necessity exists (*in casu gravis necessitatis*,
  required for extraordinary tax on other physical/juridic persons, c. 1263). -/
  inGraveNecessity : Bool := false
  /-- True iff particular law or legitimate custom attributes greater taxing
  rights to the bishop (*salvis legibus et consuetudinibus particularibus*, c. 1263). -/
  grantedGreaterRightsByParticularLawOrCustom : Bool := false
  deriving DecidableEq, Repr, BEq

/-- Evaluates the canonical validity and liceity of a diocesan tax decree under
c. 1263 and Book I c. 127 §§1–2:
- Competence: requires Diocesan Bishop (or Apostolic See).
- Mandatory consultation (c. 1263 + c. 127 §1): Finance Council AND Presbyteral
  Council must BOTH be heard for validity.
- Scope & Grave Necessity (c. 1263):
  - Absent particular law/custom granting greater rights:
    - An `ordinary` tax CANNOT validly target `otherPhysicalOrJuridicPerson`.
    - An `extraordinary` tax on `otherPhysicalOrJuridicPerson` is valid ONLY in
      case of `inGraveNecessity = true`!
- Liceity: tax must be for diocesan needs, moderate, proportionate to income,
  and respect c. 127 §2 n. 2° (overriding reason if councils opposed). -/
def evaluateDiocesanTax (t : DiocesanTaxDecree) : ActOutcome :=
  if !t.actingAuthority.atLeast .diocesanBishop then
    ActOutcome.invalidIllicit
  else if !(t.financeCouncilAdvice.hasValidAdvice && t.presbyteralCouncilAdvice.hasValidAdvice) then
    ActOutcome.invalidIllicit
  else if t.target == .otherPhysicalOrJuridicPerson &&
          !t.grantedGreaterRightsByParticularLawOrCustom &&
          (t.kind == .ordinary || !t.inGraveNecessity) then
    ActOutcome.invalidIllicit
  else if !(t.forDiocesanNeeds && t.isModerate && t.isProportionateToIncome &&
            t.financeCouncilAdvice.adviceFollowedOrOverriddenLicitly &&
            t.presbyteralCouncilAdvice.adviceFollowedOrOverriddenLicitly) then
    ActOutcome.validIllicit
  else
    ActOutcome.validLicit

/-- Under c. 1263, an extraordinary diocesan tax imposed on physical persons
(e.g., lay faithful) or private/non-subject juridic persons WITHOUT grave
necessity (and absent greater rights under particular law/custom) is INVALID
and ILLICIT. -/
theorem canon1263_extraordinary_tax_without_grave_necessity_invalid (t : DiocesanTaxDecree)
    (htarg : t.target = .otherPhysicalOrJuridicPerson)
    (hnograve : t.inGraveNecessity = false)
    (hnopl : t.grantedGreaterRightsByParticularLawOrCustom = false) :
    evaluateDiocesanTax t = ActOutcome.invalidIllicit := by
  unfold evaluateDiocesanTax
  rw [htarg, hnograve, hnopl]
  cases t.actingAuthority.atLeast .diocesanBishop <;>
  cases t.financeCouncilAdvice.hasValidAdvice <;>
  cases t.presbyteralCouncilAdvice.hasValidAdvice <;>
  cases t.kind <;>
    rfl

/-- Under c. 1263, an ordinary diocesan tax cannot be validly imposed on physical
persons or private/non-subject juridic persons absent greater particular-law or
customary rights (even if grave necessity is asserted — that requires an
extraordinary tax!). -/
theorem canon1263_ordinary_tax_cannot_target_other_persons (t : DiocesanTaxDecree)
    (hord : t.kind = .ordinary)
    (htarg : t.target = .otherPhysicalOrJuridicPerson)
    (hnopl : t.grantedGreaterRightsByParticularLawOrCustom = false) :
    evaluateDiocesanTax t = ActOutcome.invalidIllicit := by
  unfold evaluateDiocesanTax
  rw [hord, htarg, hnopl]
  cases t.actingAuthority.atLeast .diocesanBishop <;>
  cases t.financeCouncilAdvice.hasValidAdvice <;>
  cases t.presbyteralCouncilAdvice.hasValidAdvice <;>
    rfl

/-- Under c. 1263 and Book I c. 127 §1, failing to hear EITHER the Finance Council
OR the Presbyteral Council invalidates any diocesan tax decree. -/
theorem canon1263_tax_requires_hearing_finance_and_presbyteral_councils
    (t : DiocesanTaxDecree)
    (hmiss : t.financeCouncilAdvice.hasValidAdvice = false ∨
             t.presbyteralCouncilAdvice.hasValidAdvice = false) :
    evaluateDiocesanTax t = ActOutcome.invalidIllicit := by
  unfold evaluateDiocesanTax
  rcases hmiss with hfc | hpc
  · cases t.actingAuthority.atLeast .diocesanBishop <;> simp [hfc]
  · cases t.actingAuthority.atLeast .diocesanBishop <;> simp [hpc]

/-- Under c. 1263, an authority below the Diocesan Bishop (e.g., pastor or local
ordinary without diocesan-bishop authority) cannot validly impose a diocesan tax. -/
theorem canon1263_tax_requires_diocesan_bishop (t : DiocesanTaxDecree)
    (hlow : t.actingAuthority.atLeast .diocesanBishop = false) :
    evaluateDiocesanTax t = ActOutcome.invalidIllicit := by
  simp [evaluateDiocesanTax, hlow]

/-- Under c. 1263, an ordinary moderate tax proportionate to income imposed by the
Diocesan Bishop on subject public juridic persons for diocesan needs, after
validly hearing both the Finance Council and Presbyteral Council (with advice
followed or licitly overridden), is fully VALID and LICIT. -/
theorem canon1263_ordinary_tax_on_subject_public_jp_valid_licit (t : DiocesanTaxDecree)
    (hbish : t.actingAuthority.atLeast .diocesanBishop = true)
    (hkind : t.kind = .ordinary)
    (htarg : t.target = .publicJuridicPersonSubjectToBishop)
    (hfc : t.financeCouncilAdvice.hasValidAdvice = true)
    (hpc : t.presbyteralCouncilAdvice.hasValidAdvice = true)
    (hfcLic : t.financeCouncilAdvice.adviceFollowedOrOverriddenLicitly = true)
    (hpcLic : t.presbyteralCouncilAdvice.adviceFollowedOrOverriddenLicitly = true)
    (hneed : t.forDiocesanNeeds = true)
    (hmod : t.isModerate = true)
    (hprop : t.isProportionateToIncome = true) :
    evaluateDiocesanTax t = ActOutcome.validLicit := by
  unfold evaluateDiocesanTax
  rw [hbish, hkind, htarg, hfc, hpc, hfcLic, hpcLic, hneed, hmod, hprop]
  rfl

/-- Under c. 1263, an extraordinary moderate tax proportionate to income on
other physical or juridic persons IS valid and licit when imposed by the Diocesan
Bishop in a genuine case of grave necessity after hearing both councils. -/
theorem canon1263_extraordinary_tax_in_grave_necessity_valid_licit (t : DiocesanTaxDecree)
    (hbish : t.actingAuthority.atLeast .diocesanBishop = true)
    (hkind : t.kind = .extraordinary)
    (htarg : t.target = .otherPhysicalOrJuridicPerson)
    (hgrave : t.inGraveNecessity = true)
    (hfc : t.financeCouncilAdvice.hasValidAdvice = true)
    (hpc : t.presbyteralCouncilAdvice.hasValidAdvice = true)
    (hfcLic : t.financeCouncilAdvice.adviceFollowedOrOverriddenLicitly = true)
    (hpcLic : t.presbyteralCouncilAdvice.adviceFollowedOrOverriddenLicitly = true)
    (hneed : t.forDiocesanNeeds = true)
    (hmod : t.isModerate = true)
    (hprop : t.isProportionateToIncome = true) :
    evaluateDiocesanTax t = ActOutcome.validLicit := by
  unfold evaluateDiocesanTax
  rw [hbish, hkind, htarg, hgrave, hfc, hpc, hfcLic, hpcLic, hneed, hmod, hprop]
  cases t.grantedGreaterRightsByParticularLawOrCustom <;> rfl

/-! ### Special Collections & Mendicant Religious Exception (c. 1265 §§1–2) -/

/-- Category of collector conducting a special collection for a pious or
ecclesiastical institute or purpose (c. 1265 §§1–2). -/
inductive CollectorKind where
  /-- Private physical person or private juridic person (c. 1265 §1). -/
  | privatePersonOrInstitute
  /-- Mendicant religious exercising their proper right to beg/collect
  (*salvo iure religiosorum mendicantium*, c. 1265 §1, subject to §2). -/
  | mendicantReligious
  /-- Public ecclesiastical juridic person (e.g., parish/diocese; outside the
  c. 1265 §1 prohibition on private persons, still bound by §2 conference norms). -/
  | publicEcclesiasticalJuridicPerson
  deriving DecidableEq, Repr, BEq

/-- Record of a special collection evaluated under c. 1265 §§1–2. -/
structure SpecialCollectionCase where
  collector : CollectorKind
  /-- Written permission of the collector's own Ordinary (c. 1265 §1). -/
  hasOwnOrdinaryWrittenPermission : Bool
  /-- Written permission of the local Ordinary where the collection takes place (c. 1265 §1). -/
  hasLocalOrdinaryWrittenPermission : Bool
  /-- Observance of norms established by the Episcopal Conference, which bind
  ALL collectors — including mendicant religious (c. 1265 §2). -/
  observesEpiscopalConferenceNorms : Bool := true
  deriving DecidableEq, Repr, BEq

/-- Returns `true` iff the special collection is permitted under c. 1265 §§1–2:
- Everyone (including mendicants) MUST observe Episcopal Conference norms (§2).
- Private physical or juridic persons (non-mendicant) additionally require the
  written permission of BOTH their own Ordinary AND the local Ordinary (§1). -/
def isSpecialCollectionPermitted (c : SpecialCollectionCase) : Bool :=
  c.observesEpiscopalConferenceNorms &&
    match c.collector with
    | .privatePersonOrInstitute =>
      c.hasOwnOrdinaryWrittenPermission && c.hasLocalOrdinaryWrittenPermission
    | .mendicantReligious => true
    | .publicEcclesiasticalJuridicPerson => true

/-- Evaluates a special collection under c. 1265 §§1–2 (prohibitory law *vetitum
est* per c. 10: unauthorized collections are illicit). -/
def evaluateSpecialCollection (c : SpecialCollectionCase) : ActOutcome :=
  if isSpecialCollectionPermitted c then ActOutcome.validLicit else ActOutcome.validIllicit

/-- Under c. 1265 §1, a private physical or juridic person is forbidden to conduct
a special collection without written permission of BOTH their own Ordinary AND
the local Ordinary. -/
theorem canon1265_private_collection_requires_both_written_permissions
    (c : SpecialCollectionCase)
    (hpriv : c.collector = .privatePersonOrInstitute)
    (hmiss : c.hasOwnOrdinaryWrittenPermission = false ∨
             c.hasLocalOrdinaryWrittenPermission = false) :
    isSpecialCollectionPermitted c = false ∧
    evaluateSpecialCollection c = ActOutcome.validIllicit := by
  have hblk : isSpecialCollectionPermitted c = false := by
    rcases hmiss with hown | hloc
    · simp [isSpecialCollectionPermitted, hpriv, hown]
    · simp [isSpecialCollectionPermitted, hpriv, hloc]
  exact ⟨hblk, by simp [evaluateSpecialCollection, hblk]⟩

/-- Under c. 1265 §1, mendicant religious are exempt from the dual written
permission bar (provided they observe Episcopal Conference norms under §2). -/
theorem canon1265_mendicant_exempt_from_dual_written_permission
    (c : SpecialCollectionCase)
    (hmend : c.collector = .mendicantReligious)
    (hconf : c.observesEpiscopalConferenceNorms = true) :
    isSpecialCollectionPermitted c = true ∧
    evaluateSpecialCollection c = ActOutcome.validLicit := by
  have hok : isSpecialCollectionPermitted c = true := by
    simp [isSpecialCollectionPermitted, hmend, hconf]
  exact ⟨hok, by simp [evaluateSpecialCollection, hok]⟩

/-- Under c. 1265 §2, Episcopal Conference norms on collections bind EVERYONE —
even mendicant religious. -/
theorem canon1265_episcopal_conference_norms_bind_even_mendicants
    (c : SpecialCollectionCase)
    (hviol : c.observesEpiscopalConferenceNorms = false) :
    isSpecialCollectionPermitted c = false ∧
    evaluateSpecialCollection c = ActOutcome.validIllicit := by
  have hblk : isSpecialCollectionPermitted c = false := by
    simp [isSpecialCollectionPermitted, hviol]
  exact ⟨hblk, by simp [evaluateSpecialCollection, hblk]⟩

/-! ### Prescription of Sacred Objects & Ecclesiastical Property (cc. 1268–1270) -/

/-- Acquirer category in a c. 1269 sacred-object prescription claim. -/
inductive PrescriptionAcquirer where
  | privatePerson
  | publicEcclesiasticalJuridicPerson
  deriving DecidableEq, Repr, BEq

/-- Sacred-object prescription & use case under c. 1269. -/
structure SacredObjectPrescriptionCase where
  /-- Current owner of the sacred object (private person vs. public juridic person). -/
  ownerIsPublicJuridicPerson : Bool
  /-- Party attempting to acquire the sacred object by prescription. -/
  acquirer : PrescriptionAcquirer
  /-- True iff the sacred object has lost its dedication or blessing (c. 1212 / c. 1269). -/
  lostDedicationOrBlessing : Bool := false
  /-- True iff the acquirer intends to put the sacred object to profane use (c. 1269). -/
  intendedProfaneUse : Bool := false
  deriving DecidableEq, Repr, BEq

/-- Under c. 1269, sacred objects owned by a public ecclesiastical juridic person
can ONLY be acquired through prescription by another public ecclesiastical
juridic person; privately owned sacred objects may be prescribed by private
persons. -/
def canAcquireSacredObjectByPrescription (c : SacredObjectPrescriptionCase) : Bool :=
  if c.ownerIsPublicJuridicPerson then
    c.acquirer == .publicEcclesiasticalJuridicPerson
  else
    true

/-- Under c. 1269, even when privately owned, sacred objects may NOT be employed
for profane uses unless they have lost their dedication or blessing. -/
def isSacredObjectUseLicit (c : SacredObjectPrescriptionCase) : Bool :=
  !c.intendedProfaneUse || c.lostDedicationOrBlessing

/-- Under c. 1270, statutory prescription period (in years) for immovable
property, precious movable objects, and personal/real rights and actions:
- Apostolic See: **100 years**
- Any other public ecclesiastical juridic person: **30 years**
(Private juridic person goods follow civil law under cc. 1257 §2, 197, 1268). -/
def requiredPrescriptionYearsCanon1270 : JuridicPersonKind → Option Nat
  | .apostolicSee => some 100
  | .universalChurch => some 100
  | .publicDiocesanOrSubject => some 30
  | .publicNonSubject => some 30
  | .privateJuridicPerson => none

/-- Evaluates whether `elapsedYears` of continuous good-faith possession
satisfies the c. 1270 temporal prescription window for a public juridic person's
immovable/precious property or rights. -/
def satisfiesCanon1270PrescriptionPeriod (owner : JuridicPersonKind)
    (continuousGoodFaith : Bool) (elapsedYears : Nat) : Bool :=
  match requiredPrescriptionYearsCanon1270 owner with
  | some reqYears => continuousGoodFaith && decide (elapsedYears ≥ reqYears)
  | none => false

/-- Under c. 1269, a private person can NEVER acquire a sacred object belonging
to a public ecclesiastical juridic person through prescription. -/
theorem canon1269_private_person_cannot_prescribe_public_sacred_object
    (c : SacredObjectPrescriptionCase)
    (hpub : c.ownerIsPublicJuridicPerson = true)
    (hpriv : c.acquirer = .privatePerson) :
    canAcquireSacredObjectByPrescription c = false := by
  unfold canAcquireSacredObjectByPrescription
  rw [hpub, hpriv]
  rfl

/-- Under c. 1269, a sacred object that has NOT lost its dedication or blessing
cannot licitly be put to profane use. -/
theorem canon1269_profane_use_of_dedicated_sacred_object_forbidden
    (c : SacredObjectPrescriptionCase)
    (hprof : c.intendedProfaneUse = true)
    (hded : c.lostDedicationOrBlessing = false) :
    isSacredObjectUseLicit c = false := by
  simp [isSacredObjectUseLicit, hprof, hded]

/-- Under c. 1270, property of the Apostolic See requires a full 100 years of
continuous good-faith possession to prescribe (99 years fails, 100 years suffices). -/
theorem canon1270_apostolic_see_prescription_100_years (years : Nat) :
    satisfiesCanon1270PrescriptionPeriod .apostolicSee true years = true ↔ years ≥ 100 := by
  simp [satisfiesCanon1270PrescriptionPeriod, requiredPrescriptionYearsCanon1270]

/-- Under c. 1270, property of another public ecclesiastical juridic person
(diocesan or non-subject) requires a full 30 years of continuous good-faith
possession to prescribe (29 years fails, 30 years suffices). -/
theorem canon1270_public_jp_prescription_30_years (years : Nat) :
    satisfiesCanon1270PrescriptionPeriod .publicDiocesanOrSubject true years = true ↔
      years ≥ 30 := by
  simp [satisfiesCanon1270PrescriptionPeriod, requiredPrescriptionYearsCanon1270]

/-! ## Section 7: Clergy Sustenance, Social Security & Inter-Diocesan Funds (cc. 1274–1275) -/

/-- Types of institutional funds mandated or authorized by c. 1274 §§1–3. -/
inductive DiocesanFundKind where
  /-- Special institute for the support of clerics serving the diocese (c. 1274 §1, c. 281). -/
  | clergySustenanceInstitute
  /-- Episcopal Conference institute for clergy social security where civil
  provision is not yet suitably arranged (c. 1274 §2). -/
  | clergySocialSecurityInstitute
  /-- Diocesan common fund to fulfill obligations to other Church workers, meet
  diocesan needs, and allow richer dioceses to assist poorer ones (c. 1274 §3). -/
  | diocesanCommonFund
  deriving DecidableEq, Repr, BEq

/-- Institutional provision of a diocese (and its Episcopal Conference) under
c. 1274 §§1–5. -/
structure DiocesanSustenanceCompliance where
  /-- Diocese maintains a special institute for clergy sustenance (c. 1274 §1). -/
  hasClergySustenanceInstitute : Bool
  /-- Alternative adequate provision for clergy sustenance exists (*nisi aliter
  eisdem provisum sit*, c. 1274 §1). -/
  clergyOtherwiseProvidedFor : Bool := false
  /-- Civil social security for clergy is already suitably arranged (c. 1274 §2). -/
  civilSocialSecurityAdequateForClergy : Bool
  /-- Episcopal Conference maintains a clergy social security institute (c. 1274 §2). -/
  hasConferenceSocialSecurityInstitute : Bool
  /-- Diocesan circumstances make a common fund necessary (*quatenus opus sit*, c. 1274 §3). -/
  commonFundNeeded : Bool
  /-- Diocese maintains a common fund for Church workers, diocesan needs, and
  solidarity with poorer dioceses (c. 1274 §3). -/
  hasDiocesanCommonFund : Bool
  /-- Purposes of §§2–3 are fulfilled via federation, cooperative endeavor, or
  inter-diocesan/conference-wide association (c. 1274 §4). -/
  fulfilledViaFederationOrAssociation : Bool := false
  /-- Institutes possess recognition in civil law (*si fieri potest*, c. 1274 §5). -/
  hasCivilLawRecognition : Bool := true
  deriving DecidableEq, Repr, BEq

namespace DiocesanSustenanceCompliance

/-- c. 1274 §1 compliance: special clergy sustenance institute exists unless
clerics serving the diocese are adequately provided for in another way. -/
def satisfiesClergySustenance (s : DiocesanSustenanceCompliance) : Bool :=
  s.hasClergySustenanceInstitute || s.clergyOtherwiseProvidedFor

/-- c. 1274 §2 & §4 compliance: where civil social provision for clergy is not
suitably arranged, a conference institute or federation/association provides
sufficient clergy social security. -/
def satisfiesSocialSecurity (s : DiocesanSustenanceCompliance) : Bool :=
  s.civilSocialSecurityAdequateForClergy ||
    s.hasConferenceSocialSecurityInstitute ||
    s.fulfilledViaFederationOrAssociation

/-- c. 1274 §3 & §4 compliance: insofar as necessary, a common fund (or
federated/associative equivalent) satisfies diocesan obligations and enables
richer dioceses to assist poorer ones. -/
def satisfiesCommonFund (s : DiocesanSustenanceCompliance) : Bool :=
  !s.commonFundNeeded ||
    s.hasDiocesanCommonFund ||
    s.fulfilledViaFederationOrAssociation

/-- Full canonical compliance with c. 1274 §§1–4. -/
def satisfiesAllCanon1274 (s : DiocesanSustenanceCompliance) : Bool :=
  s.satisfiesClergySustenance && s.satisfiesSocialSecurity && s.satisfiesCommonFund

end DiocesanSustenanceCompliance

/-- Administration of an aggregate of goods coming from different dioceses (c. 1275). -/
structure InterDiocesanFundAdministration where
  /-- True iff the aggregate of goods comes from multiple dioceses (c. 1275). -/
  fromMultipleDioceses : Bool
  /-- True iff administered according to norms appropriately agreed upon by the
  bishops concerned (*secundum normas ab Episcopis quorum interest opportune
  concordatas*, c. 1275). -/
  governedByBishopsAgreedNorms : Bool
  /-- True iff a single bishop attempts unilateral alteration contrary to agreed norms. -/
  unilateralDeparture : Bool := false
  deriving DecidableEq, Repr, BEq

/-- Under c. 1275, an aggregate of goods coming from different dioceses must be
administered according to the norms appropriately agreed upon by the bishops
concerned (not unilaterally altered by one bishop). -/
def isCanon1275AdministrationLawful (a : InterDiocesanFundAdministration) : Bool :=
  !a.fromMultipleDioceses || (a.governedByBishopsAgreedNorms && !a.unilateralDeparture)

/-- Under c. 1274 §1, if clerics serving a diocese are NOT otherwise provided for,
the diocese must establish a special institute for clergy support. -/
theorem canon1274_1_requires_clergy_institute_unless_otherwise_provided
    (s : DiocesanSustenanceCompliance)
    (hnoprov : s.clergyOtherwiseProvidedFor = false)
    (hnoinst : s.hasClergySustenanceInstitute = false) :
    s.satisfiesClergySustenance = false ∧ s.satisfiesAllCanon1274 = false := by
  simp [DiocesanSustenanceCompliance.satisfiesClergySustenance,
    DiocesanSustenanceCompliance.satisfiesAllCanon1274, hnoprov, hnoinst]

/-- Under c. 1274 §2, where civil social security for clergy is lacking, failure
to establish an Episcopal Conference social security institute (or §4 federation)
violates c. 1274. -/
theorem canon1274_2_requires_social_security_when_civil_lacking
    (s : DiocesanSustenanceCompliance)
    (hnociv : s.civilSocialSecurityAdequateForClergy = false)
    (hnoconf : s.hasConferenceSocialSecurityInstitute = false)
    (hnofed : s.fulfilledViaFederationOrAssociation = false) :
    s.satisfiesSocialSecurity = false ∧ s.satisfiesAllCanon1274 = false := by
  simp [DiocesanSustenanceCompliance.satisfiesSocialSecurity,
    DiocesanSustenanceCompliance.satisfiesAllCanon1274, hnociv, hnoconf, hnofed]

/-- Under c. 1274 §3, when diocesan circumstances make a common fund necessary,
omitting both a diocesan common fund and a §4 federated alternative violates c. 1274. -/
theorem canon1274_3_requires_common_fund_when_needed
    (s : DiocesanSustenanceCompliance)
    (hneed : s.commonFundNeeded = true)
    (hnofund : s.hasDiocesanCommonFund = false)
    (hnofed : s.fulfilledViaFederationOrAssociation = false) :
    s.satisfiesCommonFund = false ∧ s.satisfiesAllCanon1274 = false := by
  simp [DiocesanSustenanceCompliance.satisfiesCommonFund,
    DiocesanSustenanceCompliance.satisfiesAllCanon1274, hneed, hnofund, hnofed]

/-- Under c. 1274 §4, a federation, cooperative endeavor, or association across
dioceses or the conference territory suffices to fulfill both §2 (social security)
and §3 (common fund). -/
theorem canon1274_4_federation_fulfills_ss_and_common_fund
    (s : DiocesanSustenanceCompliance)
    (hfed : s.fulfilledViaFederationOrAssociation = true) :
    s.satisfiesSocialSecurity = true ∧ s.satisfiesCommonFund = true := by
  simp [DiocesanSustenanceCompliance.satisfiesSocialSecurity,
    DiocesanSustenanceCompliance.satisfiesCommonFund, hfed]

/-- Under c. 1275, an aggregate of goods coming from multiple dioceses cannot be
lawfully administered without norms agreed upon by the bishops concerned, nor
unilaterally departed from by one bishop. -/
theorem canon1275_interdiocesan_fund_requires_agreed_norms
    (a : InterDiocesanFundAdministration)
    (hmulti : a.fromMultipleDioceses = true)
    (hfail : a.governedByBishopsAgreedNorms = false ∨ a.unilateralDeparture = true) :
    isCanon1275AdministrationLawful a = false := by
  rcases hfail with hno | huni
  · simp [isCanon1275AdministrationLawful, hmulti, hno]
  · simp [isCanon1275AdministrationLawful, hmulti, huni]

/-! ## Section 8: *Canonizatio Legis Civilis*, Patrimonial Worsening & Leasing (cc. 1290, 1295, 1297) -/

/-! ### *Canonizatio Legis Civilis* for Contracts & Payments (c. 1290) -/

/-- A territorial civil law norm on contracts or payments evaluated for
canonization under c. 1290. -/
structure CivilContractCanonizationCase where
  /-- True iff the matter is subject to the Church's power of governance
  (*in rebus potestati regiminis Ecclesiae subiectis*, c. 1290). -/
  subjectToChurchGovernance : Bool := true
  /-- Whether the contract/payment is valid under territorial civil law. -/
  validInCivilLaw : Bool
  /-- True iff the civil law norm is contrary to divine law (*nisi iuri divino
  contraria sint*, c. 1290 exception 1). -/
  contraryToDivineLaw : Bool := false
  /-- True iff canon law provides otherwise (*aut aliud iure canonico caveatur*,
  c. 1290 exception 2 — e.g., cc. 1281 §1, 1291–1292, 1295). -/
  canonLawProvidesOtherwise : Bool := false
  /-- True iff the civil norm conflicts with c. 1547 (proof by witnesses is
  admitted in all cases under judge's direction; explicit c. 1290 saving clause
  *firmo praescripto can. 1547*). -/
  conflictsWithCanon1547WitnessProof : Bool := false
  /-- When canon law overrides civil law (`canonLawProvidesOtherwise` or
  `conflictsWithCanon1547WitnessProof`), whether the controlling canonical norm
  is satisfied. -/
  satisfiesCanonicalRule : Bool := false
  deriving DecidableEq, Repr, BEq

/-- Under c. 1290, territorial civil contract law is canonized with the same
canonical effects ONLY when the matter is subject to Church governance AND the
civil norm is neither contrary to divine law, nor overridden by canon law, nor
conflicting with c. 1547. -/
def isCivilContractLawCanonized (c : CivilContractCanonizationCase) : Bool :=
  c.subjectToChurchGovernance &&
    !c.contraryToDivineLaw &&
    !c.canonLawProvidesOtherwise &&
    !c.conflictsWithCanon1547WitnessProof

/-- Evaluates the canonical validity of a contract/payment under c. 1290:
- If contrary to divine law → ALWAYS INVALID (never canonized).
- If canon law provides otherwise (or c. 1547 applies) → canon law controls
  (`satisfiesCanonicalRule`), NOT civil law.
- Otherwise (civil law canonized) → territorial civil law controls (`validInCivilLaw`)
  with the exact same effects in canon law! -/
def evaluateCanon1290Contract (c : CivilContractCanonizationCase) : ActOutcome :=
  if !c.subjectToChurchGovernance then
    ActOutcome.validLicit
  else if c.contraryToDivineLaw then
    ActOutcome.invalidIllicit
  else if c.canonLawProvidesOtherwise || c.conflictsWithCanon1547WitnessProof then
    if c.satisfiesCanonicalRule then ActOutcome.validLicit else ActOutcome.invalidIllicit
  else
    if c.validInCivilLaw then ActOutcome.validLicit else ActOutcome.invalidIllicit

/-- Under c. 1290, civil contract law contrary to divine law is NEVER canonized
and renders the contract canonically INVALID even when valid in civil law. -/
theorem canon1290_divine_law_blocks_canonization (c : CivilContractCanonizationCase)
    (hgov : c.subjectToChurchGovernance = true)
    (hdiv : c.contraryToDivineLaw = true) :
    isCivilContractLawCanonized c = false ∧
    evaluateCanon1290Contract c = ActOutcome.invalidIllicit := by
  simp [isCivilContractLawCanonized, evaluateCanon1290Contract, hgov, hdiv]

/-- Under c. 1290, whenever canon law provides otherwise (e.g., cc. 1291–1292
alienation permissions or c. 1281 §1 written faculty), civil contract law is NOT
canonized; a civilly valid contract that fails the canonical norm is INVALID. -/
theorem canon1290_canon_law_override_blocks_canonization
    (c : CivilContractCanonizationCase)
    (hgov : c.subjectToChurchGovernance = true)
    (hover : c.canonLawProvidesOtherwise = true)
    (hfail : c.satisfiesCanonicalRule = false) :
    isCivilContractLawCanonized c = false ∧
    evaluateCanon1290Contract c = ActOutcome.invalidIllicit := by
  have hnc : isCivilContractLawCanonized c = false := by
    simp [isCivilContractLawCanonized, hover]
  refine ⟨hnc, ?_⟩
  unfold evaluateCanon1290Contract
  cases c.contraryToDivineLaw <;> simp [hgov, hover, hfail]

/-- Under c. 1290's explicit saving clause (*firmo praescripto can. 1547*), civil
evidentiary rules conflicting with canonical witness proof (c. 1547) are NOT
canonized. -/
theorem canon1290_saves_canon1547_witness_proof (c : CivilContractCanonizationCase)
    (h1547 : c.conflictsWithCanon1547WitnessProof = true) :
    isCivilContractLawCanonized c = false := by
  simp [isCivilContractLawCanonized, h1547]

/-- Under c. 1290, when a contract is subject to Church governance and the
territorial civil law is neither contrary to divine law nor overridden by canon
law (or c. 1547), civil law IS canonized and canonical validity coincides
exactly with civil validity. -/
theorem canon1290_canonizes_compatible_civil_law (c : CivilContractCanonizationCase)
    (hgov : c.subjectToChurchGovernance = true)
    (hnodiv : c.contraryToDivineLaw = false)
    (hnoover : c.canonLawProvidesOtherwise = false)
    (hno1547 : c.conflictsWithCanon1547WitnessProof = false) :
    isCivilContractLawCanonized c = true ∧
    ((evaluateCanon1290Contract c).validity = .valid ↔ c.validInCivilLaw = true) := by
  have hcan : isCivilContractLawCanonized c = true := by
    simp [isCivilContractLawCanonized, hgov, hnodiv, hnoover, hno1547]
  refine ⟨hcan, ?_⟩
  unfold evaluateCanon1290Contract
  rw [hgov, hnodiv, hnoover, hno1547]
  cases c.validInCivilLaw <;> simp [ActOutcome.validLicit, ActOutcome.invalidIllicit]

/-! ### Transactions Worsening Patrimonial Condition (c. 1295) -/

/-- Concrete categories of non-sale transactions that can worsen the patrimonial
condition of a public juridic person and therefore fall under c. 1295. -/
inductive PatrimonyWorseningKind where
  /-- Mortgaging ecclesiastical real estate. -/
  | mortgage
  /-- Contracting substantial long-term debt or bond obligations. -/
  | longTermDebt
  /-- Standing as guarantor or surety for a third party's obligation. -/
  | guaranteeOrSuretyship
  /-- Imposing a real encumbrance, lien, easement, or servitude on Church property. -/
  | realEncumbranceOrServitude
  /-- Accepting a heavily burdened or conditional offering (c. 1267 §2 → c. 1295). -/
  | burdenedOfferingAcceptance
  /-- Entering an onerous long-term lease jeopardizing stable patrimony (c. 1297 → c. 1295). -/
  | unfavorableLongTermLease
  deriving DecidableEq, Repr, BEq

/-- Complete canonical record of a transaction that can worsen the patrimonial
condition of a juridic person (c. 1295). -/
structure PatrimonyWorseningTx where
  /-- Type of patrimony-jeopardizing transaction (mortgage, debt, guarantee, etc.). -/
  worseningKind : PatrimonyWorseningKind
  /-- Temporal good / stable patrimony placed at risk. -/
  good : TemporalGood
  /-- Value of the financial exposure / encumbrance placing stable patrimony at risk. -/
  exposureValue : Nat
  /-- Episcopal Conference minimum and maximum sums (c. 1292 §§1–2). -/
  thresholds : AlienationThresholds
  /-- Permissions and consents obtained (c. 1292 §§1–2). -/
  permissions : AlienationPermissions
  /-- Divisible-asset anti-evasion disclosure record (c. 1292 §3). -/
  divisible : DivisibleAssetInfo := .indivisible
  /-- Just cause (c. 1293 §1 n. 1°). -/
  justCause : Option JustCause := none
  /-- Written expert appraisal (c. 1293 §1 n. 2°). -/
  hasWrittenExpertAppraisal : Bool := false
  /-- Other precautions prescribed by legitimate authority (c. 1293 §2). -/
  legitimatePrecautionsObserved : Bool := true
  /-- Thorough prior information given to consenting/advising councils (c. 1292 §4). -/
  councilsThoroughlyInformed : Bool := true
  /-- Price/terms compliance under c. 1294 §1. -/
  termsMeetAppraisalStandard : Bool := true
  deriving DecidableEq, Repr, BEq

/-- Projects a c. 1295 patrimony-worsening transaction into the exact c. 1291–1294
`AlienationRequest` evaluator, formalizing c. 1295's mandate that ALL cc. 1291–1294
requirements apply equally to any dealing that can worsen patrimonial condition. -/
def PatrimonyWorseningTx.toAlienationRequest (tx : PatrimonyWorseningTx) : AlienationRequest :=
  { good := { tx.good with value := tx.exposureValue }
    txKind := .patrimonyWorseningTransaction
    thresholds := tx.thresholds
    permissions := tx.permissions
    divisible := tx.divisible
    justCause := tx.justCause
    hasWrittenExpertAppraisal := tx.hasWrittenExpertAppraisal
    legitimatePrecautionsObserved := tx.legitimatePrecautionsObserved
    councilsThoroughlyInformed := tx.councilsThoroughlyInformed
    soldAtOrAboveAppraisalOrExtraordinaryCause := tx.termsMeetAppraisalStandard }

/-- Evaluates a c. 1295 patrimony-worsening transaction by applying the full
cc. 1291–1294 alienation framework. -/
def evaluatePatrimonyWorsening (tx : PatrimonyWorseningTx) : ActOutcome :=
  evaluateAlienation tx.toAlienationRequest

/-- Under c. 1295 + c. 1292 §1 + c. 127 §1, ANY transaction worsening the
patrimonial condition of a diocesan/subject public juridic person (mortgage,
long-term debt, guarantee/suretyship, encumbrance, etc.) whose exposure exceeds
`minSum` is INVALID without BOTH Finance Council consent AND College of Consultors
consent (and Diocesan Bishop permission + interested parties' consent). -/
theorem canon1295_inherits_c1292_finance_and_consultors_consent
    (tx : PatrimonyWorseningTx)
    (hown : tx.good.owner = .publicDiocesanOrSubject)
    (hst : tx.good.isStablePatrimony = true)
    (hgt : effectiveAlienationValue tx.toAlienationRequest > tx.thresholds.minSum)
    (hmiss : tx.permissions.diocesanBishopPermission = false ∨
             tx.permissions.financeCouncilConsent = false ∨
             tx.permissions.collegeOfConsultorsConsent = false ∨
             tx.permissions.interestedPartiesConsent = false) :
    evaluatePatrimonyWorsening tx = ActOutcome.invalidIllicit := by
  unfold evaluatePatrimonyWorsening
  rcases hmiss with hb | hfc | hcc | hip
  · exact missing_diocesan_bishop_permission_invalidates_c1292
      tx.toAlienationRequest hown hst hgt hb
  · exact missing_finance_council_consent_invalidates_c1292
      tx.toAlienationRequest hown hst hgt hfc
  · exact missing_consultors_consent_invalidates_c1292
      tx.toAlienationRequest hown hst hgt hcc
  · exact missing_interested_parties_consent_invalidates_c1292
      tx.toAlienationRequest hown hst hgt hip

/-- Under c. 1295 + c. 1292 §2, ANY transaction worsening the patrimonial
condition of a public juridic person (mortgage, debt, guarantee, etc.) whose
exposure exceeds `maxSum` requires Holy See permission for validity. -/
theorem canon1295_inherits_c1292_holy_see_above_maxSum
    (tx : PatrimonyWorseningTx)
    (hecc : tx.good.isEcclesiasticalGood = true)
    (hst : tx.good.isStablePatrimony = true)
    (hgt : effectiveAlienationValue tx.toAlienationRequest > tx.thresholds.maxSum)
    (hnohs : tx.permissions.holySeePermission = false) :
    requiresHolySeeAlienationPermission tx.toAlienationRequest = true ∧
    evaluatePatrimonyWorsening tx = ActOutcome.invalidIllicit := by
  have hecc' : tx.toAlienationRequest.good.isEcclesiasticalGood = true := hecc
  have hst' : tx.toAlienationRequest.good.isStablePatrimony = true := hst
  have hgt' : effectiveAlienationValue tx.toAlienationRequest >
      tx.toAlienationRequest.thresholds.maxSum := hgt
  have hhs : requiresHolySeeAlienationPermission tx.toAlienationRequest = true := by
    simp [requiresHolySeeAlienationPermission, hecc', hst', hgt']
  exact ⟨hhs, exceeding_maxSum_without_holy_see_invalid
    tx.toAlienationRequest hecc' hst' hgt' hnohs⟩

/-- Under c. 1295 + c. 1292 §3, undisclosed prior partial alienations/encumbrances
on a divisible asset invalidate permission for a patrimony-worsening transaction. -/
theorem canon1295_inherits_c1292_divisible_disclosure
    (tx : PatrimonyWorseningTx)
    (hecc : tx.good.isEcclesiasticalGood = true)
    (hreq : requiresLocalAlienationPermission tx.toAlienationRequest = true ∨
            requiresHolySeeAlienationPermission tx.toAlienationRequest = true)
    (hdiv : tx.divisible.isDivisible = true)
    (hprev : tx.divisible.hasPreviouslyAlienatedParts = true)
    (hnodisc : tx.divisible.previouslyAlienatedPartsDisclosed = false) :
    evaluatePatrimonyWorsening tx = ActOutcome.invalidIllicit :=
  undisclosed_prior_divisible_invalidates_alienation
    tx.toAlienationRequest hecc hreq hdiv hprev hnodisc

/-- Under c. 1295 + c. 1293 §1, a patrimony-worsening transaction exceeding
`minSum` with all required permissions but missing a just cause or written expert
appraisal is VALID yet ILLICIT. -/
theorem canon1295_inherits_c1293_liceity
    (tx : PatrimonyWorseningTx)
    (hecc : tx.good.isEcclesiasticalGood = true)
    (hst : tx.good.isStablePatrimony = true)
    (hgt : effectiveAlienationValue tx.toAlienationRequest > tx.thresholds.minSum)
    (hval : alienationIsCanonicallyValid tx.toAlienationRequest = true)
    (hmissing : tx.justCause = none ∨ tx.hasWrittenExpertAppraisal = false) :
    evaluatePatrimonyWorsening tx = ActOutcome.validIllicit :=
  alienation_valid_yet_illicit_without_just_cause_or_appraisal
    tx.toAlienationRequest hecc hst hgt hval hmissing

/-- Under c. 1257 §2 and c. 1291/1295, private juridic persons are exempt from
Book V's c. 1295 patrimony-worsening alienation formalities. -/
theorem canon1295_private_juridic_person_exempt (tx : PatrimonyWorseningTx)
    (hpriv : tx.good.owner = .privateJuridicPerson) :
    evaluatePatrimonyWorsening tx = ActOutcome.validLicit :=
  (private_juridic_person_exempt_from_c1292 tx.toAlienationRequest hpriv).2.2

/-! ### Leasing Ecclesiastical Goods (c. 1297, integrated with c. 1298) -/

/-- Regional norms established by the Episcopal Conference for leasing
ecclesiastical goods under c. 1297. -/
structure LeaseConferenceNorms where
  /-- Maximum lease duration (in years) permitted without competent authority permission. -/
  maxDurationYearsWithoutPermission : Nat
  /-- Maximum lease value / annual rent permitted without competent authority permission. -/
  maxLeaseValueWithoutPermission : Nat
  /-- True iff the regional Episcopal Conference / particular law expressly
  attaches invalidity (c. 10) to leases lacking required permission. -/
  missingPermissionInvalidates : Bool := true
  deriving DecidableEq, Repr, BEq

/-- A proposed lease of ecclesiastical goods evaluated under c. 1297 (and c. 1298
self-dealing/kinship rules). -/
structure EcclesiasticalLeaseCase where
  /-- Temporal good being leased. -/
  good : TemporalGood
  /-- Duration of the lease in years. -/
  durationYears : Nat
  /-- Total or annual lease valuation measured against conference norms. -/
  leaseValue : Nat
  /-- Regional Episcopal Conference leasing norms (c. 1297). -/
  conferenceNorms : LeaseConferenceNorms
  /-- True iff permission of competent ecclesiastical authority required by the
  Episcopal Conference norms was obtained (c. 1297). -/
  hasCompetentAuthorityPermission : Bool
  /-- Relationship of the lessee to the administrator (c. 1298). -/
  counterparty : CounterpartyRelation := .unrelated
  /-- Special written permission of competent authority under c. 1298 if lessee
  is an administrator or relative within 4th degree of consanguinity/affinity. -/
  hasCanon1298SpecialWrittenPermission : Bool := false
  /-- Whether particular law attaches invalidity to c. 1298 violations. -/
  c1298ParticularLawInvalidates : Bool := false
  deriving DecidableEq, Repr, BEq

/-- Returns `true` iff the Episcopal Conference leasing norms under c. 1297
require permission of competent ecclesiastical authority (duration exceeds
conference limit OR lease value exceeds conference limit, on an ecclesiastical good). -/
def requiresCanon1297LeasePermission (c : EcclesiasticalLeaseCase) : Bool :=
  c.good.isEcclesiasticalGood &&
    (decide (c.durationYears > c.conferenceNorms.maxDurationYearsWithoutPermission) ||
     decide (c.leaseValue > c.conferenceNorms.maxLeaseValueWithoutPermission))

/-- Evaluates a lease of ecclesiastical goods combining c. 1297 Episcopal
Conference norms and c. 1298 self-dealing/kinship bars (c. 1257 §2 exempts
private juridic persons; onerous leases jeopardizing stable patrimony also
invoke `evaluatePatrimonyWorsening` with `.unfavorableLongTermLease` under c. 1295). -/
def evaluateEcclesiasticalLease (c : EcclesiasticalLeaseCase) : ActOutcome :=
  if !c.good.isEcclesiasticalGood then
    ActOutcome.validLicit
  else
    let c1297Missing := requiresCanon1297LeasePermission c && !c.hasCompetentAuthorityPermission
    let c1298Outcome := evaluateSelfDealing
      { good := c.good
        txKind := .lease
        counterparty := c.counterparty
        hasSpecialWrittenPermission := c.hasCanon1298SpecialWrittenPermission
        particularLawInvalidates := c.c1298ParticularLawInvalidates }
    if (c1297Missing && c.conferenceNorms.missingPermissionInvalidates) ||
       c1298Outcome.validity == .invalid then
      ActOutcome.invalidIllicit
    else if c1297Missing || c1298Outcome.liceity == .illicit then
      ActOutcome.validIllicit
    else
      ActOutcome.validLicit

/-- Under c. 1297, leasing an ecclesiastical good for a duration exceeding the
Episcopal Conference's limit without competent authority permission is NOT licit
(and is INVALID when the conference norm expressly invalidates). -/
theorem canon1297_lease_exceeding_duration_requires_permission
    (c : EcclesiasticalLeaseCase)
    (hecc : c.good.isEcclesiasticalGood = true)
    (hdur : c.durationYears > c.conferenceNorms.maxDurationYearsWithoutPermission)
    (hnoperm : c.hasCompetentAuthorityPermission = false) :
    requiresCanon1297LeasePermission c = true ∧
    (evaluateEcclesiasticalLease c).liceity = .illicit ∧
    (c.conferenceNorms.missingPermissionInvalidates = true →
      evaluateEcclesiasticalLease c = ActOutcome.invalidIllicit) := by
  have hreq : requiresCanon1297LeasePermission c = true := by
    simp [requiresCanon1297LeasePermission, hecc, hdur]
  refine ⟨hreq, ?_, ?_⟩
  · unfold evaluateEcclesiasticalLease
    simp only [hecc, Bool.not_true, Bool.false_eq_true, ↓reduceIte, hreq, hnoperm,
      Bool.not_false, Bool.and_self]
    cases c.conferenceNorms.missingPermissionInvalidates <;>
    cases ((evaluateSelfDealing
      { good := c.good
        txKind := .lease
        counterparty := c.counterparty
        hasSpecialWrittenPermission := c.hasCanon1298SpecialWrittenPermission
        particularLawInvalidates := c.c1298ParticularLawInvalidates }).validity == .invalid) <;>
      rfl
  · intro hinv
    unfold evaluateEcclesiasticalLease
    simp only [hecc, Bool.not_true, Bool.false_eq_true, ↓reduceIte, hreq, hnoperm,
      Bool.not_false, Bool.and_self, hinv, Bool.true_or, ↓reduceIte]

/-- Under c. 1297, leasing an ecclesiastical good for a value exceeding the
Episcopal Conference's threshold without competent authority permission is NOT
licit (and INVALID when conference norms expressly invalidate). -/
theorem canon1297_lease_exceeding_value_requires_permission
    (c : EcclesiasticalLeaseCase)
    (hecc : c.good.isEcclesiasticalGood = true)
    (hval : c.leaseValue > c.conferenceNorms.maxLeaseValueWithoutPermission)
    (hnoperm : c.hasCompetentAuthorityPermission = false) :
    requiresCanon1297LeasePermission c = true ∧
    (c.conferenceNorms.missingPermissionInvalidates = true →
      evaluateEcclesiasticalLease c = ActOutcome.invalidIllicit) := by
  have hreq : requiresCanon1297LeasePermission c = true := by
    simp [requiresCanon1297LeasePermission, hecc, hval]
  refine ⟨hreq, ?_⟩
  intro hinv
  unfold evaluateEcclesiasticalLease
  simp only [hecc, Bool.not_true, Bool.false_eq_true, ↓reduceIte, hreq, hnoperm,
    Bool.not_false, Bool.and_self, hinv, Bool.true_or, ↓reduceIte]

/-- Cross-canon c. 1297 + c. 1298 bridge: even if a lease obtains general
c. 1297 competent authority permission (or stays within conference duration/value
limits), leasing a non-minimal ecclesiastical good to an administrator's relative
within the 4th degree of consanguinity/affinity WITHOUT c. 1298 special written
permission remains ILLICIT. -/
theorem canon1297_lease_still_enforces_canon1298_kinship_bar
    (c : EcclesiasticalLeaseCase)
    (hecc : c.good.isEcclesiasticalGood = true)
    (hnonmin : c.good.isMinimalValue = false)
    (hrest : c.counterparty.isRestrictedByCanon1298 = true)
    (hnosp : c.hasCanon1298SpecialWrittenPermission = false) :
    (evaluateEcclesiasticalLease c).liceity = .illicit := by
  have hblk : isPermittedUnderCanon1298
      { good := c.good
        txKind := .lease
        counterparty := c.counterparty
        hasSpecialWrittenPermission := c.hasCanon1298SpecialWrittenPermission
        particularLawInvalidates := c.c1298ParticularLawInvalidates } = false := by
    simp [isPermittedUnderCanon1298, hecc, hnonmin, hrest, hnosp]
  unfold evaluateEcclesiasticalLease
  simp only [hecc, Bool.not_true, Bool.false_eq_true, ↓reduceIte]
  unfold evaluateSelfDealing
  rw [hblk]
  cases c.c1298ParticularLawInvalidates <;>
  cases (requiresCanon1297LeasePermission c && !c.hasCompetentAuthorityPermission) <;>
  cases c.conferenceNorms.missingPermissionInvalidates <;>
    rfl

/-- Under c. 1257 §2 and c. 1297, private juridic persons are exempt from
Episcopal Conference leasing rules for ecclesiastical goods. -/
theorem canon1297_private_juridic_person_exempt (c : EcclesiasticalLeaseCase)
    (hpriv : c.good.owner = .privateJuridicPerson) :
    requiresCanon1297LeasePermission c = false ∧
    evaluateEcclesiasticalLease c = ActOutcome.validLicit := by
  have hnecc : c.good.isEcclesiasticalGood = false :=
    private_juridic_person_goods_not_ecclesiastical c.good hpriv
  simp [requiresCanon1297LeasePermission, evaluateEcclesiasticalLease, hnecc]

/-! ### Phase 3 Verified End-to-End Scenarios -/

/-- Scenario 4 (c. 1263): An extraordinary moderate diocesan tax imposed on lay
physical persons WITHOUT grave necessity is INVALID, whereas the same tax in
genuine grave necessity (after hearing Finance Council & Presbyteral Council)
is VALID and LICIT. -/
theorem scenario_canon1263_extraordinary_tax_grave_necessity_contrast :
    let baseDecree : DiocesanTaxDecree :=
      { actingAuthority := .diocesanBishop
        kind := .extraordinary
        target := .otherPhysicalOrJuridicPerson
        financeCouncilAdvice := CollegeVote.favorableAdvice 6
        presbyteralCouncilAdvice := CollegeVote.favorableAdvice 12
        forDiocesanNeeds := true
        isModerate := true
        isProportionateToIncome := true
        inGraveNecessity := false }
    evaluateDiocesanTax baseDecree = ActOutcome.invalidIllicit ∧
    evaluateDiocesanTax { baseDecree with inGraveNecessity := true } = ActOutcome.validLicit := by
  decide

/-- Scenario 5 (c. 1290 & c. 1295): A $6,000,000 mortgage on a diocesan parish
property (exceeding `maxSum = 5,000,000`) with all local consents but NO Holy See
permission is INVALID under c. 1295 + c. 1292 §2; and civil contract validity
cannot override that canonical nullity under c. 1290. -/
theorem scenario_canon1295_mortgage_exceeding_maxSum_and_c1290_override :
    let mortgageTx : PatrimonyWorseningTx :=
      { worseningKind := .mortgage
        good :=
          { owner := .publicDiocesanOrSubject
            value := 8_000_000
            isStablePatrimony := true }
        exposureValue := 6_000_000
        thresholds := sampleConferenceThresholds
        permissions :=
          { diocesanBishopPermission := true
            financeCouncilConsent := true
            collegeOfConsultorsConsent := true
            interestedPartiesConsent := true
            holySeePermission := false }
        justCause := some .urgentNecessity
        hasWrittenExpertAppraisal := true }
    let c1290Check : CivilContractCanonizationCase :=
      { subjectToChurchGovernance := true
        validInCivilLaw := true
        contraryToDivineLaw := false
        canonLawProvidesOtherwise := true
        satisfiesCanonicalRule := (evaluatePatrimonyWorsening mortgageTx).isValid }
    evaluatePatrimonyWorsening mortgageTx = ActOutcome.invalidIllicit ∧
    isCivilContractLawCanonized c1290Check = false ∧
    evaluateCanon1290Contract c1290Check = ActOutcome.invalidIllicit := by
  decide

end CanonLaw.TemporalGoods
