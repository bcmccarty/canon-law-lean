import CanonLaw.Basic

/-!
# Book II (Part II): Curia, Supra-Diocesan Structures & Consecrated Life Governance (`CanonLaw.CuriaAndConsecratedLife`)

Machine-checked Lean 4 formalization of the remaining rule-bearing subsystems of
Book II of the 1983 Code of Canon Law (*Codex Iuris Canonici*, CIC, cc. 208–746),
incorporating the 1996 *Universi Dominici Gregis* (n. 33), 2019 *Communis Vita*
(c. 694 §1 n. 3° & §3), 2021 *Pascite Gregem Dei* / 2022 *Recognitum Librum VI*
(c. 695 §1), 2022 *Competentias quasdam decernere* (Art. 5, c. 686 §1), and
2023 *Expedit ut iura* (c. 700):

1. **Obligations of Clerics & Associations of the Faithful (cc. 208–289, 298–329)**:
   - Clerical celibacy & continence (c. 277 §1), bars on civil offices exercising public
     power (c. 285 §3), commerce/trade without permission (c. 286), active political party
     or labor union leadership (c. 287 §2), voluntary military service without Ordinary's
     permission (c. 289 §1), and the exact permanent-deacon exemption scope of c. 288.
   - Public associations (erected by competent authority, acting *nomine Ecclesiae*,
     holding ecclesiastical goods; cc. 301, 312–320) vs. private associations (private
     agreement, holding private goods; cc. 299, 310, 321–326), and the c. 316 §§1–2
     invalidating reception bar & mandatory dismissal for public rejection of faith,
     defection from communion, or imposed/declared excommunication.
2. **Supra-Diocesan & Diocesan Structures (cc. 342–367, 431–514, 553–572)**:
   - Synod of Bishops: consultative power only unless endowed by the Roman Pontiff with
     deliberative power plus papal ratification (c. 343).
   - College of Cardinals: three orders (episcopal, presbyteral, diaconal; c. 350 §1) and
     exclusion of Cardinals aged ≥ 80 from papal conclave voting (c. 359 / *Universi
     Dominici Gregis* n. 33).
   - Particular Councils (Plenary/Provincial, cc. 439–446): decrees cannot be promulgated
     without *recognitio* of the Apostolic See (c. 446).
   - Episcopal Conferences (cc. 447–459): general decrees binding only where universal law
     or special Apostolic mandate grants competence, enacted in plenary meeting by at least
     a 2/3 majority of ALL members with deliberative vote, reviewed (*recognitio*) by the
     Apostolic See, and legitimately promulgated (c. 455 §§1–2, §4).
   - Diocesan Curia & Councils (cc. 469–514, 553–555, 1420 §1): Vicar General & Episcopal
     Vicar qualifications (priest, age ≥ 30, degree/expertise, incompatible with canon
     penitentiary and 4th-degree blood relatives of bishop, distinct from Judicial Vicar
     in large dioceses; cc. 478, 1420 §1), cessation on *sede vacante* and suspension rule
     (c. 481 §§1–2), Finance Council 4th-degree consanguinity/affinity bar (c. 492 §§1, 3),
     and the *sede vacante* divergence between the Presbyteral Council (ceases, c. 501 §2)
     and the College of Consultors (survives and assumes its functions, c. 502 §§1–2).
3. **Consecrated Life Governance, Exclaustration, Dismissal & Societies (cc. 609–746)**:
   - Erection and suppression of religious houses (cc. 609 §§1–2, 616 §§1–4, incl.
     Apostolic See reservation for *sui iuris* monasteries of nuns and an institute's only
     house).
   - Exclaustration (c. 686 §§1–3): formalization and contrast of BOTH 1983 CIC (3-year
     Supreme Moderator cap) and 2022 *Competentias quasdam decernere* (5-year cap), plus
     Apostolic See reservation for cloistered nuns (c. 686 §2) and higher-authority
     reservation for imposed exclaustration (c. 686 §3).
   - Dismissal of Religious (cc. 694–700): *ipso facto* dismissal (c. 694 §§1–3, incl.
     2019 *Communis Vita* 12-month untraceable absence + confirmation), mandatory delict
     dismissal harmonized with 2021 Book VI & 2022 *Recognitum Librum VI* (c. 695 §§1–2),
     discretionary dismissal with two written warnings ≥ 15 days apart + defense + ≥ 4-member
     secret-ballot council (cc. 696–699), and c. 700 confirmation & suspensive recourse
     contrasting 1983 CIC (10 days) vs. 2023 *Expedit ut iura* (30 days without preliminary
     *remonstratio*).
   - Structural taxonomy of Religious Institutes (c. 607), Secular Institutes (cc. 710–711),
     and Societies of Apostolic Life (c. 731 §§1–2).
-/

namespace CanonLaw.CuriaAndConsecratedLife

open CanonLaw

/-! ## Shared Helpers -/

/-- Checks whether a kinship relation falls within the fourth degree inclusive
(any direct-line relation, or collateral line up to the 4th degree; used in cc. 478 §2,
492 §3, aligned with Book I c. 108). -/
def withinFourthDegree (k : KinshipRelation) : Bool :=
  match k.line with
  | .direct => decide (k.degree ≥ 1)
  | .collateral => decide (k.degree ≥ 2 ∧ k.degree ≤ 4)

/-! ## Section 1: Obligations of Clerics & Associations of the Faithful (cc. 208–289, 298–329) -/

/-- Clerical category distinguishing permanent deacons from transitional deacons, priests,
and bishops for the exact exemption scope of cc. 277 §1 and 288. -/
inductive ClericCategory where
  | bishop
  | priest
  | transitionalDeacon
  | permanentDeacon
  deriving DecidableEq, Repr, BEq

namespace ClericCategory

/-- Maps a `ClericCategory` to its underlying `ClericalState` in `CanonLaw.Basic`. -/
def toClericalState : ClericCategory → ClericalState
  | .bishop => .bishop
  | .priest => .priest
  | .transitionalDeacon => .deacon
  | .permanentDeacon => .deacon

end ClericCategory

/-- Canonical profile governing a cleric's secular-activity and celibacy obligations
(cc. 277 §1, 285–289). -/
structure ClericObligationProfile where
  category : ClericCategory
  /-- True iff a married man validly ordained to the permanent diaconate whose marriage
  still endures (cc. 277 §1, 1031 §2). -/
  marriedPermanentDeacon : Bool := false
  /-- Under c. 288, permanent deacons are exempt from cc. 284, 285 §§3–4, 286, and 287 §2
  UNLESS particular law establishes otherwise. -/
  particularLawBindsPermanentDeacon : Bool := false
  deriving DecidableEq, Repr, BEq

/-- Under c. 277 §1 (with c. 1031 §2), clerics are obliged to observe perfect and perpetual
continence for the sake of the kingdom of heaven and are bound to celibacy, with the
recognized discipline for married permanent deacons while their marriage endures. -/
def boundByClericalCelibacy (p : ClericObligationProfile) : Bool :=
  match p.category with
  | .permanentDeacon => !p.marriedPermanentDeacon
  | .bishop | .priest | .transitionalDeacon => true

theorem canon277_1_priest_bishop_transitional_bound_by_celibacy (p : ClericObligationProfile)
    (hnotperm : p.category ≠ .permanentDeacon) :
    boundByClericalCelibacy p = true := by
  cases h : p.category with
  | permanentDeacon => exact absurd h hnotperm
  | bishop | priest | transitionalDeacon => simp [boundByClericalCelibacy, h]

theorem canon277_1_unmarried_permanent_deacon_bound_by_celibacy :
    boundByClericalCelibacy ⟨.permanentDeacon, false, false⟩ = true := rfl

/-- Secular activities regulated for clerics by cc. 285 §3, 286, 287 §2, and 289 §1. -/
inductive SecularActivityKind where
  /-- c. 285 §3: Public offices entailing participation in the exercise of civil power. -/
  | civilOfficeWithPublicPower
  /-- c. 286: Conducting business or trade, personally or through others. -/
  | commerceOrTrade
  /-- c. 287 §2: Active role in political parties or governing labor unions. -/
  | activePoliticalPartyOrUnionLeadership
  /-- c. 289 §1: Volunteering for military service. -/
  | voluntaryMilitaryService
  deriving DecidableEq, Repr, BEq

/-- Context evaluating liceity of a cleric engaging in a secular activity (cc. 285–289). -/
structure SecularActivityContext where
  cleric : ClericObligationProfile
  activity : SecularActivityKind
  /-- Permission of legitimate ecclesiastical authority (c. 286) or proper Ordinary (c. 289 §1). -/
  hasCompetentPermission : Bool := false
  /-- Judgment of competent ecclesiastical authority that protection of Church rights or
  promotion of the common good requires the political/union role (c. 287 §2). -/
  churchRightsOrCommonGoodJudgment : Bool := false
  deriving DecidableEq, Repr, BEq

/-- Returns `true` iff the cleric enjoys the c. 288 permanent-deacon exemption from
cc. 285 §3, 286, and 287 §2. Note: c. 288 does NOT exempt from c. 289 §1 (military service). -/
def hasCanon288Exemption (p : ClericObligationProfile) : Bool :=
  (p.category == .permanentDeacon) && !p.particularLawBindsPermanentDeacon

/-- Evaluates whether a cleric's secular activity is canonically licit under cc. 285 §3,
286, 287 §2, 288, and 289 §1. -/
def evaluateClericSecularActivity (ctx : SecularActivityContext) : Liceity :=
  let exempt288 := hasCanon288Exemption ctx.cleric
  let licit :=
    match ctx.activity with
    | .civilOfficeWithPublicPower => exempt288
    | .commerceOrTrade => exempt288 || ctx.hasCompetentPermission
    | .activePoliticalPartyOrUnionLeadership =>
        exempt288 || ctx.churchRightsOrCommonGoodJudgment
    | .voluntaryMilitaryService => ctx.hasCompetentPermission
  if licit then .licit else .illicit

/-- **Canon 285 §3**: Bishops, priests, and transitional deacons are strictly forbidden to
assume public offices entailing participation in the exercise of civil power. -/
theorem canon285_3_cleric_barred_from_civil_public_office (ctx : SecularActivityContext)
    (hact : ctx.activity = .civilOfficeWithPublicPower)
    (hnotperm : ctx.cleric.category ≠ .permanentDeacon) :
    evaluateClericSecularActivity ctx = .illicit := by
  have hex : hasCanon288Exemption ctx.cleric = false := by
    unfold hasCanon288Exemption
    cases hc : ctx.cleric.category with
    | permanentDeacon => exact absurd hc hnotperm
    | bishop | priest | transitionalDeacon => rfl
  simp [evaluateClericSecularActivity, hact, hex]

/-- **Canon 286**: Clerics (outside the c. 288 permanent-deacon exemption) are prohibited
from conducting business or trade without permission of legitimate ecclesiastical authority. -/
theorem canon286_commerce_barred_without_permission (ctx : SecularActivityContext)
    (hact : ctx.activity = .commerceOrTrade)
    (hnoex : hasCanon288Exemption ctx.cleric = false)
    (hnoperm : ctx.hasCompetentPermission = false) :
    evaluateClericSecularActivity ctx = .illicit := by
  simp [evaluateClericSecularActivity, hact, hnoex, hnoperm]

theorem canon286_commerce_licit_with_permission (ctx : SecularActivityContext)
    (hact : ctx.activity = .commerceOrTrade)
    (hperm : ctx.hasCompetentPermission = true) :
    evaluateClericSecularActivity ctx = .licit := by
  simp [evaluateClericSecularActivity, hact, hperm]

/-- **Canon 287 §2**: Clerics (outside c. 288) are forbidden an active part in political
parties or governing labor unions absent competent ecclesiastical judgment of Church rights
or common good necessity. -/
theorem canon287_2_politics_barred_without_ecclesiastical_judgment (ctx : SecularActivityContext)
    (hact : ctx.activity = .activePoliticalPartyOrUnionLeadership)
    (hnoex : hasCanon288Exemption ctx.cleric = false)
    (hnojudg : ctx.churchRightsOrCommonGoodJudgment = false) :
    evaluateClericSecularActivity ctx = .illicit := by
  simp [evaluateClericSecularActivity, hact, hnoex, hnojudg]

theorem canon287_2_politics_permitted_with_ecclesiastical_judgment (ctx : SecularActivityContext)
    (hact : ctx.activity = .activePoliticalPartyOrUnionLeadership)
    (hjudg : ctx.churchRightsOrCommonGoodJudgment = true) :
    evaluateClericSecularActivity ctx = .licit := by
  simp [evaluateClericSecularActivity, hact, hjudg]

/-- **Canon 289 §1**: Clerics are forbidden to volunteer for military service without the
permission of their Ordinary—and c. 288 does NOT exempt permanent deacons from c. 289 §1. -/
theorem canon289_1_voluntary_military_barred_without_permission (ctx : SecularActivityContext)
    (hact : ctx.activity = .voluntaryMilitaryService)
    (hnoperm : ctx.hasCompetentPermission = false) :
    evaluateClericSecularActivity ctx = .illicit := by
  simp [evaluateClericSecularActivity, hact, hnoperm]

theorem canon289_1_voluntary_military_binds_permanent_deacons :
    evaluateClericSecularActivity
      ⟨⟨.permanentDeacon, true, false⟩, .voluntaryMilitaryService, false, false⟩ = .illicit := rfl

/-- **Canon 288**: Unless particular law establishes otherwise, permanent deacons are
exempt from the prohibitions of cc. 285 §3, 286, and 287 §2. -/
theorem canon288_permanent_deacon_exempt_from_civil_commerce_politics
    (act : SecularActivityKind) (hne : act ≠ .voluntaryMilitaryService)
    (married perm judg : Bool) :
    evaluateClericSecularActivity
      ⟨⟨.permanentDeacon, married, false⟩, act, perm, judg⟩ = .licit := by
  cases act with
  | voluntaryMilitaryService => exact absurd rfl hne
  | civilOfficeWithPublicPower => rfl
  | commerceOrTrade => rfl
  | activePoliticalPartyOrUnionLeadership => rfl

/-! ### Associations of the Christian Faithful (cc. 298–329) -/

/-- Juridical classification of an association of the Christian faithful (cc. 298–326). -/
inductive AssociationKind where
  /-- Public association erected by competent ecclesiastical authority (cc. 301 §1, 312). -/
  | publicAssociation
  /-- Private association constituted by private agreement among the faithful (cc. 299 §1,
  310, 321); may optionally acquire private juridic personality by formal decree (c. 322 §1). -/
  | privateAssociation (hasPrivateJuridicPersonality : Bool)
  deriving DecidableEq, Repr, BEq

/-- Property regime of an association's temporal goods (cc. 319 §1, 325 §1; cf. Book V c. 1257). -/
inductive AssociationGoodsRegime where
  | ecclesiasticalGoods
  | privateGoods
  deriving DecidableEq, Repr, BEq

/-- Constitutional attributes of an association of the faithful (cc. 301, 310, 312–326). -/
structure AssociationProfile where
  kind : AssociationKind
  erectedByCompetentAuthority : Bool
  actsInNameOfChurch : Bool
  goodsRegime : AssociationGoodsRegime
  deriving DecidableEq, Repr, BEq

/-- Canonical well-formedness invariant distinguishing public from private associations
(cc. 299, 301 §1, 310, 313, 319 §1, 325 §1). -/
def AssociationProfile.isCanonicallyWellFormed (a : AssociationProfile) : Bool :=
  match a.kind with
  | .publicAssociation =>
      a.erectedByCompetentAuthority &&
      a.actsInNameOfChurch &&
      (a.goodsRegime == .ecclesiasticalGoods)
  | .privateAssociation _ =>
      !a.actsInNameOfChurch &&
      (a.goodsRegime == .privateGoods)

theorem canon301_319_public_association_invariants (a : AssociationProfile)
    (hpub : a.kind = .publicAssociation)
    (hwf : a.isCanonicallyWellFormed = true) :
    a.erectedByCompetentAuthority = true ∧
    a.actsInNameOfChurch = true ∧
    a.goodsRegime = .ecclesiasticalGoods := by
  unfold AssociationProfile.isCanonicallyWellFormed at hwf
  rw [hpub] at hwf
  cases he : a.erectedByCompetentAuthority <;>
    cases ha : a.actsInNameOfChurch <;>
    cases hg : a.goodsRegime <;>
    simp_all <;> exact absurd hwf (by decide)

theorem canon310_325_private_association_invariants (a : AssociationProfile) (jp : Bool)
    (hpriv : a.kind = .privateAssociation jp)
    (hwf : a.isCanonicallyWellFormed = true) :
    a.actsInNameOfChurch = false ∧ a.goodsRegime = .privateGoods := by
  unfold AssociationProfile.isCanonicallyWellFormed at hwf
  rw [hpriv] at hwf
  cases ha : a.actsInNameOfChurch <;> cases hg : a.goodsRegime <;>
    simp_all <;> exact absurd hwf (by decide)

/-- Context for reception into or dismissal from a public association under c. 316 §§1–2. -/
structure PublicAssociationMembershipContext where
  person : Person
  /-- Publicly rejected the Catholic faith (c. 316 §1). -/
  publiclyRejectedCatholicFaith : Bool := false
  /-- Defected from ecclesiastical communion (c. 316 §1). -/
  defectedFromEcclesiasticalCommunion : Bool := false
  /-- Punished by an IMPOSED or DECLARED excommunication (c. 316 §1). -/
  excommunicationImposedOrDeclared : Bool := false
  deriving DecidableEq, Repr, BEq

/-- Returns `true` iff the person falls under one of the three bars of c. 316 §1. -/
def hasCanon316Bar (ctx : PublicAssociationMembershipContext) : Bool :=
  ctx.publiclyRejectedCatholicFaith ||
  ctx.defectedFromEcclesiasticalCommunion ||
  ctx.excommunicationImposedOrDeclared

/-- **Canon 316 §1**: Evaluates validity of reception into a public association.
One who has publicly rejected the Catholic faith, defected from ecclesiastical communion,
or been punished by an imposed or declared excommunication CANNOT be validly received. -/
def evaluatePublicAssociationReception (ctx : PublicAssociationMembershipContext) : Validity :=
  if ctx.person.isCatholic && !hasCanon316Bar ctx then .valid else .invalid

/-- **Canon 316 §2**: An already legitimately enrolled member of a public association who
falls into a c. 316 §1 case must be dismissed after being warned. -/
def mustDismissFromPublicAssociation (ctx : PublicAssociationMembershipContext)
    (priorWarningGiven : Bool) : Bool :=
  hasCanon316Bar ctx && priorWarningGiven

theorem canon316_1_public_rejection_of_faith_invalidates_reception
    (ctx : PublicAssociationMembershipContext)
    (hrej : ctx.publiclyRejectedCatholicFaith = true) :
    evaluatePublicAssociationReception ctx = .invalid := by
  simp [evaluatePublicAssociationReception, hasCanon316Bar, hrej]

theorem canon316_1_defection_from_communion_invalidates_reception
    (ctx : PublicAssociationMembershipContext)
    (hdef : ctx.defectedFromEcclesiasticalCommunion = true) :
    evaluatePublicAssociationReception ctx = .invalid := by
  simp [evaluatePublicAssociationReception, hasCanon316Bar, hdef]

theorem canon316_1_excommunication_invalidates_reception
    (ctx : PublicAssociationMembershipContext)
    (hexc : ctx.excommunicationImposedOrDeclared = true) :
    evaluatePublicAssociationReception ctx = .invalid := by
  simp [evaluatePublicAssociationReception, hasCanon316Bar, hexc]

theorem canon316_1_valid_reception_iff (ctx : PublicAssociationMembershipContext) :
    evaluatePublicAssociationReception ctx = .valid ↔
    ctx.person.isCatholic = true ∧
    ctx.publiclyRejectedCatholicFaith = false ∧
    ctx.defectedFromEcclesiasticalCommunion = false ∧
    ctx.excommunicationImposedOrDeclared = false := by
  unfold evaluatePublicAssociationReception hasCanon316Bar
  cases ctx.person.isCatholic <;>
    cases ctx.publiclyRejectedCatholicFaith <;>
    cases ctx.defectedFromEcclesiasticalCommunion <;>
    cases ctx.excommunicationImposedOrDeclared <;> decide

theorem canon316_2_member_dismissed_after_warning (ctx : PublicAssociationMembershipContext)
    (hbar : hasCanon316Bar ctx = true) :
    mustDismissFromPublicAssociation ctx true = true ∧
    mustDismissFromPublicAssociation ctx false = false := by
  simp [mustDismissFromPublicAssociation, hbar]

/-! ## Section 2: Supra-Diocesan & Diocesan Structures (cc. 342–367, 431–514, 553–572) -/

/-! ### Synod of Bishops (cc. 342–348) -/

/-- Power mode of a Synod of Bishops under c. 343. -/
inductive SynodPowerMode where
  /-- Default consultative vote: discusses questions and expresses wishes only (c. 343). -/
  | consultativeOnly
  /-- Special grant of deliberative power by the Roman Pontiff for specific cases (c. 343). -/
  | deliberativeGrantedByPope
  deriving DecidableEq, Repr, BEq

/-- Decision adopted by a Synod of Bishops evaluated for binding force (c. 343). -/
structure SynodDecision where
  powerMode : SynodPowerMode
  ratifiedByRomanPontiff : Bool
  deriving DecidableEq, Repr, BEq

/-- Under c. 343, a Synod of Bishops exercises consultative power ONLY and does not issue
binding decrees UNLESS the Roman Pontiff has endowed it with deliberative power AND
ratified its decisions. -/
def synodDecisionHasBindingForce (d : SynodDecision) : Bool :=
  (d.powerMode == .deliberativeGrantedByPope) && d.ratifiedByRomanPontiff

theorem canon343_synod_consultative_never_binding (ratified : Bool) :
    synodDecisionHasBindingForce ⟨.consultativeOnly, ratified⟩ = false := rfl

theorem canon343_synod_deliberative_requires_papal_ratification :
    synodDecisionHasBindingForce ⟨.deliberativeGrantedByPope, false⟩ = false := rfl

theorem canon343_synod_binding_iff (d : SynodDecision) :
    synodDecisionHasBindingForce d = true ↔
    d.powerMode = .deliberativeGrantedByPope ∧ d.ratifiedByRomanPontiff = true := by
  cases d with
  | mk m r => cases m <;> cases r <;> decide

/-! ### College of Cardinals & Conclave Elector Age Limit (cc. 349–359, *Universi Dominici Gregis* n. 33) -/

/-- The three orders of the College of Cardinals (c. 350 §1). -/
inductive CardinalOrder where
  | episcopal
  | presbyteral
  | diaconal
  deriving DecidableEq, Repr, BEq

def allCardinalOrders : List CardinalOrder :=
  [.episcopal, .presbyteral, .diaconal]

theorem canon350_1_three_cardinal_orders :
    allCardinalOrders.length = 3 := rfl

theorem canon350_1_all_orders_covered (o : CardinalOrder) :
    o ∈ allCardinalOrders := by
  cases o <;> simp [allCardinalOrders]

/-- Cardinal record for papal election eligibility (c. 359; *Universi Dominici Gregis* n. 33). -/
structure CardinalRecord where
  person : Person
  order : CardinalOrder
  /-- Age of the Cardinal on the day the Apostolic See becomes vacant. -/
  ageAtApostolicSeeVacancy : Nat
  deriving DecidableEq, Repr, BEq

/-- Under c. 359 and *Universi Dominici Gregis* n. 33, the right to elect the Roman Pontiff
belongs strictly to Cardinals who have NOT yet completed their 80th year (`age < 80`) on
the day the Apostolic See becomes vacant. -/
def isPapalElector (c : CardinalRecord) : Bool :=
  decide (c.ageAtApostolicSeeVacancy < 80)

theorem canon359_udg_cardinal_under_80_is_elector (c : CardinalRecord)
    (hlt : c.ageAtApostolicSeeVacancy < 80) :
    isPapalElector c = true := by
  simp [isPapalElector, hlt]

theorem canon359_udg_cardinal_80_or_over_excluded (c : CardinalRecord)
    (hge : c.ageAtApostolicSeeVacancy ≥ 80) :
    isPapalElector c = false := by
  have hnotlt : ¬ (c.ageAtApostolicSeeVacancy < 80) := by omega
  simp [isPapalElector, hnotlt]

theorem canon359_udg_elector_iff (c : CardinalRecord) :
    isPapalElector c = true ↔ c.ageAtApostolicSeeVacancy < 80 :=
  decide_eq_true_iff

/-! ### Particular Councils: Plenary & Provincial (cc. 439–446) -/

/-- The two species of Particular Councils (cc. 439–440). -/
inductive ParticularCouncilKind where
  | plenary
  | provincial
  deriving DecidableEq, Repr, BEq

/-- Decree adopted by a Plenary or Provincial Council (c. 446). -/
structure ParticularCouncilDecree where
  kind : ParticularCouncilKind
  passedByCouncil : Bool
  /-- Prior review (*recognitio*) of the acts and decrees by the Apostolic See (c. 446). -/
  hasApostolicSeeRecognitio : Bool
  legitimatelyPromulgated : Bool
  deriving DecidableEq, Repr, BEq

/-- Under c. 446, decrees defined by a particular council are NOT to be promulgated until
they have been reviewed (*recognitio*) by the Apostolic See. -/
def canPromulgateParticularCouncilDecree (d : ParticularCouncilDecree) : Bool :=
  d.passedByCouncil && d.hasApostolicSeeRecognitio

/-- Evaluates whether a particular council decree has obligatory force (c. 446). -/
def particularCouncilDecreeObliges (d : ParticularCouncilDecree) : Bool :=
  canPromulgateParticularCouncilDecree d && d.legitimatelyPromulgated

theorem canon446_no_promulgation_without_recognitio (d : ParticularCouncilDecree)
    (hnorec : d.hasApostolicSeeRecognitio = false) :
    canPromulgateParticularCouncilDecree d = false := by
  simp [canPromulgateParticularCouncilDecree, hnorec]

theorem canon446_no_obligation_without_recognitio (d : ParticularCouncilDecree)
    (hnorec : d.hasApostolicSeeRecognitio = false) :
    particularCouncilDecreeObliges d = false := by
  simp [particularCouncilDecreeObliges, canPromulgateParticularCouncilDecree, hnorec]

theorem canon446_obliges_iff (d : ParticularCouncilDecree) :
    particularCouncilDecreeObliges d = true ↔
    d.passedByCouncil = true ∧
    d.hasApostolicSeeRecognitio = true ∧
    d.legitimatelyPromulgated = true := by
  unfold particularCouncilDecreeObliges canPromulgateParticularCouncilDecree
  cases d.passedByCouncil <;> cases d.hasApostolicSeeRecognitio <;>
    cases d.legitimatelyPromulgated <;> decide

/-! ### Episcopal Conferences (cc. 447–459) -/

/-- Jurisdictional basis authorizing an Episcopal Conference to issue general decrees (c. 455 §1). -/
inductive ConferenceCompetenceBasis where
  /-- Explicitly prescribed by universal law (c. 455 §1). -/
  | prescribedByUniversalLaw
  /-- Established by a special mandate of the Apostolic See (c. 455 §1). -/
  | specialApostolicMandate
  /-- Neither universal law nor special mandate confers competence (c. 455 §4). -/
  | none
  deriving DecidableEq, Repr, BEq

/-- General decree of an Episcopal Conference evaluated under c. 455 §§1–4. -/
structure EpiscopalConferenceDecree where
  competence : ConferenceCompetenceBasis
  /-- Passed in a plenary meeting of the conference (c. 455 §2). -/
  inPlenaryMeeting : Bool
  /-- Total number of prelates belonging to the conference with a DELIBERATIVE vote (c. 455 §2). -/
  totalDeliberativeMembers : Nat
  /-- Number of deliberative votes cast in favor (must satisfy `3 * votesInFavor ≥ 2 * total`). -/
  votesInFavor : Nat
  /-- Review (*recognitio*) obtained from the Apostolic See (c. 455 §2). -/
  hasApostolicSeeRecognitio : Bool
  /-- Legitimate promulgation after *recognitio* (c. 455 §2). -/
  legitimatelyPromulgated : Bool
  /-- Under c. 455 §4, where neither universal law nor special mandate grants competence,
  the conference may act in the name of all bishops ONLY if each and every bishop gives
  unanimous consent. -/
  allBishopsUnanimouslyConsented : Bool := false
  deriving DecidableEq, Repr, BEq

namespace EpiscopalConferenceDecree

/-- Checks the strict two-thirds deliberative majority required by c. 455 §2 using exact
integer arithmetic: `totalDeliberativeMembers > 0 ∧ 3 * votesInFavor ≥ 2 * totalDeliberativeMembers`. -/
def hasTwoThirdsDeliberativeMajority (d : EpiscopalConferenceDecree) : Bool :=
  decide (d.totalDeliberativeMembers > 0 ∧ 3 * d.votesInFavor ≥ 2 * d.totalDeliberativeMembers)

/-- Evaluates whether a general decree was validly enacted by the Episcopal Conference
(c. 455 §§1–2): requires universal-law or special-mandate competence, plenary meeting, and
at least a 2/3 majority of ALL deliberative members. -/
def isValidlyEnacted (d : EpiscopalConferenceDecree) : Bool :=
  (d.competence != .none) &&
  d.inPlenaryMeeting &&
  d.hasTwoThirdsDeliberativeMajority

/-- Evaluates whether a general decree of an Episcopal Conference has binding force
(c. 455 §§1–2): must be validly enacted, have obtained *recognitio* of the Apostolic See,
and be legitimately promulgated. -/
def hasBindingForce (d : EpiscopalConferenceDecree) : Bool :=
  d.isValidlyEnacted &&
  d.hasApostolicSeeRecognitio &&
  d.legitimatelyPromulgated

/-- Under c. 455 §4, outside cases of universal-law or special-mandate competence, the
competence of each diocesan bishop remains intact, and the conference can act in the name
of all bishops ONLY if each and every bishop gives consent. -/
def canActWithoutMandateInNameOfAll (d : EpiscopalConferenceDecree) : Bool :=
  d.allBishopsUnanimouslyConsented

end EpiscopalConferenceDecree

/-- **Canon 455 §1**: Without universal-law prescription or a special mandate of the
Apostolic See, an Episcopal Conference CANNOT enact a binding general decree. -/
theorem canon455_1_no_general_decree_without_law_or_mandate (d : EpiscopalConferenceDecree)
    (hnocomp : d.competence = .none) :
    d.isValidlyEnacted = false ∧ d.hasBindingForce = false := by
  have hne : (ConferenceCompetenceBasis.none != ConferenceCompetenceBasis.none) = false := rfl
  simp [EpiscopalConferenceDecree.isValidlyEnacted,
    EpiscopalConferenceDecree.hasBindingForce, hnocomp, hne]

/-- **Canon 455 §2**: A vote falling strictly below two-thirds of all deliberative members
invalidates enactment and prevents binding force. -/
theorem canon455_2_fails_below_two_thirds_majority (d : EpiscopalConferenceDecree)
    (hlt : 3 * d.votesInFavor < 2 * d.totalDeliberativeMembers) :
    d.isValidlyEnacted = false ∧ d.hasBindingForce = false := by
  have hnot : ¬ (d.totalDeliberativeMembers > 0 ∧
      3 * d.votesInFavor ≥ 2 * d.totalDeliberativeMembers) := by omega
  simp [EpiscopalConferenceDecree.isValidlyEnacted,
    EpiscopalConferenceDecree.hasBindingForce,
    EpiscopalConferenceDecree.hasTwoThirdsDeliberativeMajority, hnot]

/-- **Canon 455 §2**: An Episcopal Conference general decree has NO binding force without
*recognitio* of the Apostolic See, even if validly passed by a 2/3 majority. -/
theorem canon455_2_no_binding_force_without_recognitio (d : EpiscopalConferenceDecree)
    (hnorec : d.hasApostolicSeeRecognitio = false) :
    d.hasBindingForce = false := by
  simp [EpiscopalConferenceDecree.hasBindingForce, hnorec]

/-- **Canon 455 §2**: An Episcopal Conference general decree has NO binding force until
legitimately promulgated. -/
theorem canon455_2_no_binding_force_without_promulgation (d : EpiscopalConferenceDecree)
    (hnoprom : d.legitimatelyPromulgated = false) :
    d.hasBindingForce = false := by
  simp [EpiscopalConferenceDecree.hasBindingForce, hnoprom]

/-- Concrete arithmetic threshold witness for c. 455 §2: out of 90 deliberative bishops,
59 votes fail (`3 * 59 = 177 < 180`), while 60 votes succeed (`3 * 60 = 180 ≥ 180`). -/
theorem canon455_2_two_thirds_boundary_90 :
    (EpiscopalConferenceDecree.mk .prescribedByUniversalLaw true 90 59 true true false).hasBindingForce = false ∧
    (EpiscopalConferenceDecree.mk .prescribedByUniversalLaw true 90 60 true true false).hasBindingForce = true := by
  decide

/-- Exact biconditional for binding force of an Episcopal Conference general decree (c. 455 §§1–2). -/
theorem canon455_2_binding_iff (d : EpiscopalConferenceDecree) :
    d.hasBindingForce = true ↔
    d.competence ≠ .none ∧
    d.inPlenaryMeeting = true ∧
    d.totalDeliberativeMembers > 0 ∧
    3 * d.votesInFavor ≥ 2 * d.totalDeliberativeMembers ∧
    d.hasApostolicSeeRecognitio = true ∧
    d.legitimatelyPromulgated = true := by
  have h1 : (ConferenceCompetenceBasis.prescribedByUniversalLaw != .none) = true := rfl
  have h2 : (ConferenceCompetenceBasis.specialApostolicMandate != .none) = true := rfl
  have h3 : (ConferenceCompetenceBasis.none != .none) = false := rfl
  unfold EpiscopalConferenceDecree.hasBindingForce EpiscopalConferenceDecree.isValidlyEnacted
    EpiscopalConferenceDecree.hasTwoThirdsDeliberativeMajority
  cases hc : d.competence <;>
    cases hp : d.inPlenaryMeeting <;>
    cases hr : d.hasApostolicSeeRecognitio <;>
    cases hpr : d.legitimatelyPromulgated <;>
    simp [h1, h2, h3]

/-- **Canon 455 §4**: Without unanimous consent of every bishop, an Episcopal Conference
cannot act in the name of all bishops outside its universal-law/mandated competence. -/
theorem canon455_4_no_unanimity_preserves_individual_bishop_competence
    (d : EpiscopalConferenceDecree) (hnounan : d.allBishopsUnanimouslyConsented = false) :
    d.canActWithoutMandateInNameOfAll = false := by
  simp [EpiscopalConferenceDecree.canActWithoutMandateInNameOfAll, hnounan]

/-! ### Diocesan Curia, Vicars & Diocesan Councils (cc. 469–514, 553–555, 1420 §1) -/

/-- Candidate for Vicar General or Episcopal Vicar (cc. 478 §§1–2, 479, 1420 §1). -/
structure VicarCandidate where
  person : Person
  /-- Doctorate or licentiate in canon law or theology, or at least truly expert (c. 478 §1). -/
  doctorateLicentiateOrExpert : Bool
  /-- Sound doctrine, integrity, prudence, and administrative experience (c. 478 §1). -/
  soundDoctrineAndPrudence : Bool := true
  /-- Incompatible with the office of canon penitentiary (c. 478 §2). -/
  isCanonPenitentiary : Bool := false
  /-- Blood relationship (consanguinity) to the diocesan bishop; barred up to 4th degree (c. 478 §2). -/
  bloodRelationToBishop : Option KinshipRelation := none
  /-- Whether candidate also holds the office of Judicial Vicar (c. 1420 §1). -/
  alsoJudicialVicar : Bool := false
  /-- Whether the small size of the diocese or limited number of cases justifies combining
  Vicar General and Judicial Vicar (c. 1420 §1). -/
  smallDioceseOrFewCases : Bool := false
  deriving DecidableEq, Repr, BEq

/-- Returns `true` iff `k` is a prohibited blood relationship up to the 4th degree (c. 478 §2). -/
def isBarredBloodRelative (k : Option KinshipRelation) : Bool :=
  match k with
  | some rel => withinFourthDegree rel
  | none => false

/-- Evaluates canonical eligibility for appointment as Vicar General or Episcopal Vicar
(cc. 478 §§1–2, 1420 §1).
Requires:
1. Priest (or bishop: `isPriestOrBishop`) who has completed 30 years of age (c. 478 §1).
2. Doctorate/licentiate in canon law or theology, or true expertise, plus sound doctrine
   and prudence (c. 478 §1).
3. Not canon penitentiary and NOT a blood relative of the diocesan bishop up to the 4th
   degree (c. 478 §2).
4. Distinct from the Judicial Vicar unless small diocese or limited number of cases
   justifies combining the offices (c. 1420 §1). -/
def isQualifiedForVicarOffice (c : VicarCandidate) : Bool :=
  c.person.isPriestOrBishop &&
  decide (c.person.age ≥ 30) &&
  c.doctorateLicentiateOrExpert &&
  c.soundDoctrineAndPrudence &&
  !c.isCanonPenitentiary &&
  !isBarredBloodRelative c.bloodRelationToBishop &&
  (!c.alsoJudicialVicar || c.smallDioceseOrFewCases)

theorem canon478_1_vicar_must_be_priest (c : VicarCandidate)
    (hnotpriest : c.person.isPriestOrBishop = false) :
    isQualifiedForVicarOffice c = false := by
  simp [isQualifiedForVicarOffice, hnotpriest]

theorem canon478_1_vicar_must_be_age_30 (c : VicarCandidate)
    (hage : c.person.age < 30) :
    isQualifiedForVicarOffice c = false := by
  have hnotge : ¬ (c.person.age ≥ 30) := by omega
  simp [isQualifiedForVicarOffice, hnotge]

theorem canon478_2_vicar_incompatible_with_canon_penitentiary (c : VicarCandidate)
    (hpen : c.isCanonPenitentiary = true) :
    isQualifiedForVicarOffice c = false := by
  simp [isQualifiedForVicarOffice, hpen]

theorem canon478_2_vicar_barred_for_fourth_degree_blood_relative (c : VicarCandidate)
    (rel : KinshipRelation) (hrel : c.bloodRelationToBishop = some rel)
    (hwithin : withinFourthDegree rel = true) :
    isQualifiedForVicarOffice c = false := by
  simp [isQualifiedForVicarOffice, isBarredBloodRelative, hrel, hwithin]

theorem canon1420_1_vicar_general_distinct_from_judicial_vicar_in_large_diocese
    (c : VicarCandidate) (hboth : c.alsoJudicialVicar = true)
    (hlarge : c.smallDioceseOrFewCases = false) :
    isQualifiedForVicarOffice c = false := by
  simp [isQualifiedForVicarOffice, hboth, hlarge]

/-- Operational status of a Vicar General or Episcopal Vicar's executive power (c. 481 §§1–2). -/
inductive VicarPowerStatus where
  | active
  | suspended
  | ceased
  deriving DecidableEq, Repr, BEq

/-- Evaluates the status of a Vicar General's or Episcopal Vicar's power under c. 481 §§1–2:
- Ceases on expiration of mandate, resignation, notified removal, OR vacancy of the
  episcopal see (*sede vacante*, c. 481 §1).
- When the diocesan bishop is suspended from office, the vicar's power is suspended UNLESS
  the vicar possesses the episcopal dignity (`vicarIsBishop = true`, c. 481 §2). -/
def vicarPowerStatus (seeVacant : Bool) (bishopSuspended : Bool) (vicarIsBishop : Bool)
    (mandateExpiredResignedOrRemoved : Bool) : VicarPowerStatus :=
  if seeVacant || mandateExpiredResignedOrRemoved then
    .ceased
  else if bishopSuspended && !vicarIsBishop then
    .suspended
  else
    .active

/-- **Canon 481 §1**: When the episcopal see falls vacant (*sede vacante*), the power of
the Vicar General and Episcopal Vicar immediately ceases. -/
theorem canon481_1_vicar_ceases_on_sede_vacante
    (bishopSuspended vicarIsBishop expired : Bool) :
    vicarPowerStatus true bishopSuspended vicarIsBishop expired = .ceased := rfl

/-- **Canon 481 §2**: If the diocesan bishop is suspended from office, a non-bishop Vicar
General's power is suspended, whereas a Vicar General who is a bishop retains active power. -/
theorem canon481_2_suspension_distinguishes_bishop_from_priest_vicar :
    vicarPowerStatus false true false false = .suspended ∧
    vicarPowerStatus false true true false = .active := ⟨rfl, rfl⟩

/-- Under c. 492 §§1, 3, the Diocesan Finance Council comprises at least 3 Christian faithful
and excludes anyone related to the diocesan bishop up to the 4th degree of consanguinity OR
affinity. -/
def isFinanceCouncilSizeValid (memberCount : Nat) : Bool :=
  decide (memberCount ≥ 3)

def isEligibleForFinanceCouncil (consang : Option KinshipRelation)
    (aff : Option AffinityRelation) : Bool :=
  let consangBar := isBarredBloodRelative consang
  let affBar :=
    match aff with
    | some a => isBarredBloodRelative a.toKinship
    | none => false
  !consangBar && !affBar

theorem canon492_1_finance_council_requires_three_members (n : Nat) (hlt : n < 3) :
    isFinanceCouncilSizeValid n = false := by
  have hnotge : ¬ (n ≥ 3) := by omega
  simp [isFinanceCouncilSizeValid, hnotge]

theorem canon492_3_valid_marriage_affinity_within_fourth_degree_bars_finance_council
    (consang : Option KinshipRelation) (k : KinshipRelation)
    (hwithin : withinFourthDegree k = true) :
    isEligibleForFinanceCouncil consang (some ⟨true, k⟩) = false := by
  simp [isEligibleForFinanceCouncil, isBarredBloodRelative, AffinityRelation.toKinship, hwithin]

/-- Cross-book link with Book I c. 109 §1: an invalid marriage creates NO canonical
affinity and therefore triggers no affinity disqualification under c. 492 §3. -/
theorem canon492_3_invalid_marriage_creates_no_affinity_bar (k : KinshipRelation) :
    isEligibleForFinanceCouncil none (some ⟨false, k⟩) = true := rfl

/-- Diocesan consultative/governance body assuming presbyteral-council functions (cc. 501–502). -/
inductive DiocesanCouncilActor where
  | presbyteralCouncil
  | collegeOfConsultors
  deriving DecidableEq, Repr, BEq

/-- Under c. 501 §2, when an episcopal see becomes vacant, the Presbyteral Council CEASES. -/
def isPresbyteralCouncilActive (seeVacant : Bool) : Bool :=
  !seeVacant

/-- Under c. 502 §§1–2, the College of Consultors (6 to 12 priests) DOES NOT CEASE when the
see falls vacant and fulfills the functions of the Presbyteral Council during *sede vacante*. -/
def isCollegeOfConsultorsActive (_seeVacant : Bool) : Bool :=
  true

def isValidCollegeOfConsultorsSize (memberCount : Nat) : Bool :=
  decide (6 ≤ memberCount ∧ memberCount ≤ 12)

def councilFulfillingPresbyteralFunctions (seeVacant : Bool) : DiocesanCouncilActor :=
  if seeVacant then .collegeOfConsultors else .presbyteralCouncil

theorem canon501_2_presbyteral_council_ceases_on_sede_vacante :
    isPresbyteralCouncilActive true = false := rfl

theorem canon502_2_college_of_consultors_survives_sede_vacante (seeVacant : Bool) :
    isCollegeOfConsultorsActive seeVacant = true := rfl

theorem canon501_502_consultors_assume_presbyteral_functions_on_vacancy :
    councilFulfillingPresbyteralFunctions true = .collegeOfConsultors ∧
    councilFulfillingPresbyteralFunctions false = .presbyteralCouncil := ⟨rfl, rfl⟩

theorem canon502_1_consultors_size_bounds (n : Nat) :
    isValidCollegeOfConsultorsSize n = true ↔ 6 ≤ n ∧ n ≤ 12 :=
  decide_eq_true_iff

/-- Under c. 553 §1, a Vicar Forane (dean / archpriest) must be a priest placed over a
vicariate forane. -/
def canBeVicarForane (p : Person) : Bool :=
  p.isPriestOrBishop

theorem canon553_1_vicar_forane_must_be_priest (p : Person) (hnotp : p.isPriestOrBishop = false) :
    canBeVicarForane p = false := by
  simp [canBeVicarForane, hnotp]

/-! ## Section 3: Consecrated Life Governance, Exclaustration, Dismissal & Societies (cc. 609–746) -/

/-- Juridical approval right of an institute of consecrated life (c. 589; mirrored locally
for self-contained Book II governance checks). -/
inductive InstituteApprovalRight where
  | pontificalRight
  | diocesanRight
  deriving DecidableEq, Repr, BEq

/-! ### Erection & Suppression of Religious Houses (cc. 609, 616) -/

/-- Species of religious house for erection (c. 609) and suppression (c. 616) competence. -/
inductive ReligiousHouseKind where
  | ordinaryHouse
  /-- The sole remaining house of a religious institute (c. 616 §2). -/
  | onlyHouseOfInstitute
  /-- Autonomous (*sui iuris*) monastery of cloistered nuns (cc. 609 §2, 616 §4). -/
  | suiIurisMonasteryOfNuns
  /-- Other *sui iuris* monastery (c. 616 §3). -/
  | otherSuiIurisMonastery
  deriving DecidableEq, Repr, BEq

/-- Context for erecting a religious house (c. 609 §§1–2). -/
structure HouseErectionContext where
  kind : ReligiousHouseKind
  competentInstituteAuthority : Bool
  /-- Prior written consent of the Diocesan Bishop is required for every house (c. 609 §1). -/
  diocesanBishopPriorWrittenConsent : Bool
  /-- Additional permission of the Apostolic See required to erect a monastery of nuns (c. 609 §2). -/
  apostolicSeePermission : Bool := false
  deriving DecidableEq, Repr, BEq

/-- Evaluates validity of erecting a religious house under c. 609 §§1–2. -/
def evaluateHouseErection (ctx : HouseErectionContext) : Validity :=
  let nunsPermissionOk :=
    match ctx.kind with
    | .suiIurisMonasteryOfNuns => ctx.apostolicSeePermission
    | _ => true
  if ctx.competentInstituteAuthority &&
      ctx.diocesanBishopPriorWrittenConsent &&
      nunsPermissionOk then
    .valid
  else
    .invalid

theorem canon609_1_erection_requires_bishop_written_consent (ctx : HouseErectionContext)
    (hnoconsent : ctx.diocesanBishopPriorWrittenConsent = false) :
    evaluateHouseErection ctx = .invalid := by
  simp [evaluateHouseErection, hnoconsent]

theorem canon609_2_nuns_monastery_erection_requires_apostolic_see_permission
    (ctx : HouseErectionContext)
    (hnuns : ctx.kind = .suiIurisMonasteryOfNuns)
    (hnoperm : ctx.apostolicSeePermission = false) :
    evaluateHouseErection ctx = .invalid := by
  simp [evaluateHouseErection, hnuns, hnoperm]

/-- Authority competent to suppress a religious house (c. 616 §§1–4). -/
inductive HouseSuppressionAuthority where
  | apostolicSee
  | supremeModeratorAfterBishopConsultation
  | generalChapterOrConstitutions
  deriving DecidableEq, Repr, BEq

/-- Determines the competent authority to suppress a religious house under c. 616 §§1–4:
- Ordinary house: Supreme Moderator after consulting the Diocesan Bishop (c. 616 §1).
- The ONLY house of an institute: reserved to the Apostolic See (c. 616 §2).
- *Sui iuris* monastery of nuns: reserved exclusively to the Apostolic See (c. 616 §4).
- Other *sui iuris* monastery: General Chapter unless constitutions provide otherwise (c. 616 §3). -/
def competentHouseSuppressionAuthority (kind : ReligiousHouseKind) : HouseSuppressionAuthority :=
  match kind with
  | .ordinaryHouse => .supremeModeratorAfterBishopConsultation
  | .onlyHouseOfInstitute => .apostolicSee
  | .suiIurisMonasteryOfNuns => .apostolicSee
  | .otherSuiIurisMonastery => .generalChapterOrConstitutions

theorem canon616_2_only_house_suppression_reserved_to_apostolic_see :
    competentHouseSuppressionAuthority .onlyHouseOfInstitute = .apostolicSee := rfl

theorem canon616_4_sui_iuris_nuns_monastery_suppression_reserved_to_apostolic_see :
    competentHouseSuppressionAuthority .suiIurisMonasteryOfNuns = .apostolicSee := rfl

/-! ### Exclaustration: 1983 CIC vs. 2022 *Competentias Quasdam Decernere* (c. 686 §§1–3) -/

/-- Authority granting exclaustration or confirming a dismissal decree (cc. 686, 694 §3, 700). -/
inductive ConsecratedHigherAuthority where
  | supremeModeratorWithCouncil
  | diocesanBishop
  | apostolicSee
  deriving DecidableEq, Repr, BEq

/-- Mode of exclaustration of a perpetually professed religious (c. 686 §§1, 3). -/
inductive ExclaustrationMode where
  /-- Voluntary indult requested by a perpetually professed religious for `years` years (c. 686 §1). -/
  | voluntary (years : Nat)
  /-- Imposed exclaustration for grave causes observing equity and charity (c. 686 §3). -/
  | imposed
  deriving DecidableEq, Repr, BEq

/-- Request to grant or impose exclaustration under c. 686 §§1–3. -/
structure ExclaustrationRequest where
  instituteRight : InstituteApprovalRight
  mode : ExclaustrationMode
  /-- Whether the member is perpetually professed (c. 686 §1). -/
  isPerpetuallyProfessed : Bool := true
  /-- Whether the member is a cloistered nun (c. 686 §2: solely reserved to Apostolic See). -/
  isCloisteredNun : Bool := false
  /-- Whether the member is a cleric (c. 686 §1: requires prior consent of receiving local ordinary). -/
  isCleric : Bool := false
  receivingLocalOrdinaryConsented : Bool := true
  grantingAuthority : ConsecratedHigherAuthority
  /-- Consent of the Supreme Moderator's council when the Supreme Moderator acts (c. 686 §1). -/
  councilConsented : Bool := true
  deriving DecidableEq, Repr, BEq

/-- Returns the external confirming/higher authority corresponding to an institute's right:
Apostolic See for pontifical right, Diocesan Bishop for diocesan right (cc. 686, 694 §3, 700). -/
def higherAuthorityForInstitute : InstituteApprovalRight → ConsecratedHigherAuthority
  | .pontificalRight => .apostolicSee
  | .diocesanRight => .diocesanBishop

/-- Parameterized exclaustration evaluator under c. 686 §§1–3, parameterized by the
Supreme Moderator's voluntary year cap (`maxModeratorYears`: `3` in 1983 CIC, extended to
`5` by 2022 *Competentias quasdam decernere* Art. 5). -/
def evaluateExclaustrationWithCap (maxModeratorYears : Nat) (req : ExclaustrationRequest) :
    Validity :=
  if !req.isPerpetuallyProfessed then
    .invalid
  else if req.isCloisteredNun then
    -- c. 686 §2: Exclaustration for nuns is reserved solely to the Apostolic See.
    if req.grantingAuthority == .apostolicSee then .valid else .invalid
  else
    let requiredHigher := higherAuthorityForInstitute req.instituteRight
    match req.mode with
    | .imposed =>
        -- c. 686 §3: Imposed exclaustration is reserved to Holy See (pontifical) or Bishop (diocesan).
        if req.grantingAuthority == requiredHigher then .valid else .invalid
    | .voluntary years =>
        let clericConsentOk := !req.isCleric || req.receivingLocalOrdinaryConsented
        if !clericConsentOk || years == 0 then
          .invalid
        else if req.grantingAuthority == requiredHigher then
          .valid
        else if req.grantingAuthority == .supremeModeratorWithCouncil &&
            req.councilConsented &&
            decide (years ≤ maxModeratorYears) then
          .valid
        else
          .invalid

/-- **1983 CIC c. 686 §1–3** exclaustration evaluator (Supreme Moderator cap = **3 years**). -/
def evaluateExclaustration1983 (req : ExclaustrationRequest) : Validity :=
  evaluateExclaustrationWithCap 3 req

/-- **Post-2022 c. 686 §1–3** exclaustration evaluator under *Competentias quasdam decernere*
Art. 5 (Supreme Moderator cap extended from 3 years to **5 years**). -/
def evaluateExclaustrationPost2022 (req : ExclaustrationRequest) : Validity :=
  evaluateExclaustrationWithCap 5 req

/-- **1983 CIC c. 686 §1**: A Supreme Moderator with council consent validly grants
voluntary exclaustration for up to 3 years (with receiving ordinary consent if clerical). -/
theorem canon686_1_1983_moderator_valid_up_to_three_years (right : InstituteApprovalRight)
    (years : Nat) (hpos : years > 0) (hle : years ≤ 3) :
    evaluateExclaustration1983
      ⟨right, .voluntary years, true, false, false, true, .supremeModeratorWithCouncil, true⟩ =
      .valid := by
  have hne0 : (years == 0) = false := by
    cases years with
    | zero => omega
    | succ _ => rfl
  have hself : (ConsecratedHigherAuthority.supremeModeratorWithCouncil ==
      .supremeModeratorWithCouncil) = true := rfl
  cases right <;>
    simp [evaluateExclaustration1983, evaluateExclaustrationWithCap, higherAuthorityForInstitute,
      hne0, hle, hself]

/-- **1983 CIC c. 686 §1**: Under the original 1983 Code, a Supreme Moderator CANNOT grant
voluntary exclaustration exceeding 3 years (reserved to Holy See / Diocesan Bishop). -/
theorem canon686_1_1983_moderator_barred_over_three_years (req : ExclaustrationRequest)
    (years : Nat) (hmode : req.mode = .voluntary years)
    (hmod : req.grantingAuthority = .supremeModeratorWithCouncil)
    (hgt : years > 3) :
    evaluateExclaustration1983 req = .invalid := by
  have hnotle : ¬ (years ≤ 3) := by omega
  have hne1 : (ConsecratedHigherAuthority.supremeModeratorWithCouncil == .apostolicSee) = false := rfl
  have hne2 : (ConsecratedHigherAuthority.supremeModeratorWithCouncil == .diocesanBishop) = false := rfl
  unfold evaluateExclaustration1983 evaluateExclaustrationWithCap
  cases req.isPerpetuallyProfessed <;> cases req.isCloisteredNun <;>
    cases req.instituteRight <;>
    simp [higherAuthorityForInstitute, hmode, hmod, hnotle, hne1, hne2]

/-- **2022 *Competentias quasdam decernere* (c. 686 §1)**: Under the 2022 reform, a Supreme
Moderator with council consent validly grants voluntary exclaustration for up to 5 years. -/
theorem canon686_1_2022_moderator_valid_up_to_five_years (right : InstituteApprovalRight)
    (years : Nat) (hpos : years > 0) (hle : years ≤ 5) :
    evaluateExclaustrationPost2022
      ⟨right, .voluntary years, true, false, false, true, .supremeModeratorWithCouncil, true⟩ =
      .valid := by
  have hne0 : (years == 0) = false := by
    cases years with
    | zero => omega
    | succ _ => rfl
  have hself : (ConsecratedHigherAuthority.supremeModeratorWithCouncil ==
      .supremeModeratorWithCouncil) = true := rfl
  cases right <;>
    simp [evaluateExclaustrationPost2022, evaluateExclaustrationWithCap,
      higherAuthorityForInstitute, hne0, hle, hself]

/-- **2022 *Competentias quasdam decernere* (c. 686 §1)**: Even after the 2022 reform, a
Supreme Moderator CANNOT grant voluntary exclaustration exceeding 5 years (still reserved
to the Holy See for pontifical right or Diocesan Bishop for diocesan right). -/
theorem canon686_1_2022_moderator_barred_over_five_years (req : ExclaustrationRequest)
    (years : Nat) (hmode : req.mode = .voluntary years)
    (hmod : req.grantingAuthority = .supremeModeratorWithCouncil)
    (hgt : years > 5) :
    evaluateExclaustrationPost2022 req = .invalid := by
  have hnotle : ¬ (years ≤ 5) := by omega
  have hne1 : (ConsecratedHigherAuthority.supremeModeratorWithCouncil == .apostolicSee) = false := rfl
  have hne2 : (ConsecratedHigherAuthority.supremeModeratorWithCouncil == .diocesanBishop) = false := rfl
  unfold evaluateExclaustrationPost2022 evaluateExclaustrationWithCap
  cases req.isPerpetuallyProfessed <;> cases req.isCloisteredNun <;>
    cases req.instituteRight <;>
    simp [higherAuthorityForInstitute, hmode, hmod, hnotle, hne1, hne2]

/-- **Canon 686 §1**: Voluntary exclaustration of a cleric requires prior consent of the
ordinary of the place in which he must reside. -/
theorem canon686_1_cleric_requires_receiving_ordinary_consent (cap : Nat)
    (req : ExclaustrationRequest) (years : Nat)
    (hmode : req.mode = .voluntary years)
    (hcleric : req.isCleric = true)
    (hnoconsent : req.receivingLocalOrdinaryConsented = false)
    (hnotnun : req.isCloisteredNun = false) :
    evaluateExclaustrationWithCap cap req = .invalid := by
  unfold evaluateExclaustrationWithCap
  cases req.isPerpetuallyProfessed <;> simp [hnotnun, hmode, hcleric, hnoconsent]

/-- **1983 vs. 2022 Exclaustration Contrast (c. 686 §1)**: For a 4- or 5-year voluntary
exclaustration granted by a Supreme Moderator, the 1983 Code requires higher-authority
reservation (invalid by moderator alone), whereas 2022 *Competentias quasdam decernere*
validly decentralizes competence to the Supreme Moderator with council consent. -/
theorem canon686_1_1983_vs_2022_contrast (right : InstituteApprovalRight)
    (years : Nat) (hgt : years > 3) (hle : years ≤ 5) :
    evaluateExclaustration1983
      ⟨right, .voluntary years, true, false, false, true, .supremeModeratorWithCouncil, true⟩ =
      .invalid ∧
    evaluateExclaustrationPost2022
      ⟨right, .voluntary years, true, false, false, true, .supremeModeratorWithCouncil, true⟩ =
      .valid := by
  exact ⟨canon686_1_1983_moderator_barred_over_three_years _ years rfl rfl hgt,
         canon686_1_2022_moderator_valid_up_to_five_years right years (by omega) hle⟩

/-- **Canon 686 §2**: Exclaustration for a cloistered nun is reserved solely to the
Apostolic See (under both 1983 and post-2022 law). -/
theorem canon686_2_cloistered_nun_reserved_to_apostolic_see (cap : Nat)
    (req : ExclaustrationRequest) (hnun : req.isCloisteredNun = true)
    (hnotpope : req.grantingAuthority ≠ .apostolicSee) :
    evaluateExclaustrationWithCap cap req = .invalid := by
  have hne : (req.grantingAuthority == .apostolicSee) = false := by
    cases h : req.grantingAuthority with
    | apostolicSee => exact absurd h hnotpope
    | _ => rfl
  unfold evaluateExclaustrationWithCap
  cases req.isPerpetuallyProfessed <;> simp [hnun, hne]

/-- **Canon 686 §3**: Imposed exclaustration can NEVER be decreed by the Supreme Moderator
alone—it is reserved to the Apostolic See (pontifical right) or Diocesan Bishop (diocesan right). -/
theorem canon686_3_imposed_exclaustration_never_by_moderator (cap : Nat)
    (req : ExclaustrationRequest) (himp : req.mode = .imposed)
    (hmod : req.grantingAuthority = .supremeModeratorWithCouncil) :
    evaluateExclaustrationWithCap cap req = .invalid := by
  have hne1 : (ConsecratedHigherAuthority.supremeModeratorWithCouncil == .apostolicSee) = false := rfl
  have hne2 : (ConsecratedHigherAuthority.supremeModeratorWithCouncil == .diocesanBishop) = false := rfl
  unfold evaluateExclaustrationWithCap
  cases req.isPerpetuallyProfessed <;> cases req.isCloisteredNun <;>
    cases req.instituteRight <;>
    simp [higherAuthorityForInstitute, himp, hmod, hne1, hne2]

theorem canon686_3_imposed_exclaustration_valid_by_competent_higher_authority (cap : Nat)
    (right : InstituteApprovalRight) :
    evaluateExclaustrationWithCap cap
      ⟨right, .imposed, true, false, false, true, higherAuthorityForInstitute right, true⟩ =
      .valid := by
  cases right <;> rfl

/-! ### Dismissal of Religious (cc. 694–700) -/

/-- Grounds for *ipso facto* dismissal of a religious under c. 694 §1 (including the 2019
*Motu Proprio Communis Vita* addition of c. 694 §1 n. 3°). -/
inductive IpsoFactoDismissalGround where
  /-- c. 694 §1 n. 1°: Notorious defection from the Catholic faith. -/
  | notoriousDefectionFromFaith
  /-- c. 694 §1 n. 2°: Contracted or attempted marriage, even if only civil. -/
  | contractedOrAttemptedMarriage (civilOnly : Bool)
  /-- c. 694 §1 n. 3° (2019 *Communis Vita*): Illegitimate absence from the religious house
  (c. 665 §2) for 12 continuous months, taking into account impossibility of locating the member. -/
  | illegitimateAbsence (continuousMonths : Nat) (unreachable : Bool)
  deriving DecidableEq, Repr, BEq

/-- Evaluates whether `ground` triggers *ipso facto* dismissal under c. 694 §1. -/
def triggersIpsoFactoDismissal : IpsoFactoDismissalGround → Bool
  | .notoriousDefectionFromFaith => true
  | .contractedOrAttemptedMarriage _ => true
  | .illegitimateAbsence months unreachable => decide (months ≥ 12) && unreachable

/-- Evaluates whether an *ipso facto* dismissal is juridically constituted under c. 694 §§2–3:
- Major superior with council must issue a declaration of fact after collecting proofs (c. 694 §2).
- Under **2019 *Communis Vita* c. 694 §3**, for illegitimate absence (n. 3°), that
  declaration MUST ALSO be confirmed by the Holy See (pontifical right) or Diocesan Bishop
  (diocesan right) to be juridically constituted. -/
def isIpsoFactoDismissalConstituted (ground : IpsoFactoDismissalGround)
    (right : InstituteApprovalRight)
    (councilDeclarationIssued : Bool)
    (confirmedBy : Option ConsecratedHigherAuthority) : Bool :=
  if !triggersIpsoFactoDismissal ground || !councilDeclarationIssued then
    false
  else
    match ground with
    | .illegitimateAbsence _ _ => confirmedBy == some (higherAuthorityForInstitute right)
    | _ => true

theorem canon694_1_notorious_defection_triggers_ipso_facto :
    triggersIpsoFactoDismissal .notoriousDefectionFromFaith = true := rfl

theorem canon694_1_civil_marriage_triggers_ipso_facto (civilOnly : Bool) :
    triggersIpsoFactoDismissal (.contractedOrAttemptedMarriage civilOnly) = true := rfl

/-- **2019 *Communis Vita* (c. 694 §1 n. 3°)**: Illegitimate absence for 12+ continuous
months with unreachability triggers *ipso facto* dismissal. -/
theorem canon694_1_communis_vita_12_months_unreachable_triggers_ipso_facto (m : Nat)
    (hge : m ≥ 12) :
    triggersIpsoFactoDismissal (.illegitimateAbsence m true) = true := by
  simp [triggersIpsoFactoDismissal, hge]

theorem canon694_1_absence_under_12_months_not_ipso_facto (m : Nat) (hlt : m < 12)
    (unreachable : Bool) :
    triggersIpsoFactoDismissal (.illegitimateAbsence m unreachable) = false := by
  have hnotge : ¬ (m ≥ 12) := by omega
  simp [triggersIpsoFactoDismissal, hnotge]

theorem canon694_1_reachable_absence_not_ipso_facto (m : Nat) :
    triggersIpsoFactoDismissal (.illegitimateAbsence m false) = false := by
  simp [triggersIpsoFactoDismissal]

/-- **2019 *Communis Vita* (c. 694 §3)**: Even after 12+ months of unreachable absence and
council declaration, *ipso facto* dismissal under n. 3° is NOT juridically constituted
without confirmation by the Holy See (pontifical right) or Diocesan Bishop (diocesan right). -/
theorem canon694_3_communis_vita_requires_confirmation (m : Nat)
    (right : InstituteApprovalRight) :
    isIpsoFactoDismissalConstituted (.illegitimateAbsence m true) right true none = false := by
  unfold isIpsoFactoDismissalConstituted
  cases triggersIpsoFactoDismissal (.illegitimateAbsence m true) <;> cases right <;> rfl

/-- Grave delicts triggering mandatory dismissal under **c. 695 §1** (harmonized with
2021 revised Book VI *Pascite Gregem Dei* and 2022 *Recognitum Librum VI*). -/
inductive Canon695Delict where
  /-- 2021 c. 1397 (homicide, kidnapping, mutilation, grave injury, procured abortion §2). -/
  | homicideAbortionOrGraveViolence_c1397
  /-- 2021 c. 1395 §1 (concubinage or continuing external sin against 6th commandment with scandal). -/
  | persistentConcubinage_c1395_1
  /-- 2021 c. 1395 §§2–3 (6th commandment delict with force, threats, abuse of authority, or publicly). -/
  | sixthCommandmentForceOrPublic_c1395_2_3
  /-- 2021 c. 1398 §1 (cleric delict against 6th commandment with minor/vulnerable person). -/
  | clericSixthCommandmentMinor_c1398_1
  /-- 2021 c. 1398 §2 (non-clerical consecrated life member/moderator delict of c. 1398 §1). -/
  | nonClericSixthCommandmentMinor_c1398_2
  deriving DecidableEq, Repr, BEq

/-- Context for evaluating mandatory dismissal under c. 695 §§1–2. -/
structure MandatoryDismissalContext where
  delict : Canon695Delict
  /-- Major superior judges dismissal is not completely necessary (applicable ONLY to the
  explicitly excepted clauses of c. 695 §1). -/
  superiorJudgesDismissalNotCompletelyNecessary : Bool := false
  /-- Amendment of the member, restoration of justice, and reparation of scandal can be
  sufficiently provided in another way (c. 695 §1). -/
  amendmentJusticeAndScandalOtherwiseProvided : Bool := false
  /-- Proofs of fact and imputability collected, presented to member, and right of defense
  granted (c. 695 §2). -/
  proofsPresentedAndDefenseGranted : Bool := true
  deriving DecidableEq, Repr, BEq

/-- Evaluates whether dismissal is mandatory under **c. 695 §1** (2022 *Recognitum Librum VI*):
strictly mandatory for c. 1397, c. 1395 §1, and c. 1398 §2; for c. 1395 §§2–3 and c. 1398 §1,
mandatory UNLESS the major superior judges dismissal is not completely necessary AND
amendment, restoration of justice, and reparation of scandal are sufficiently provided otherwise. -/
def isMandatoryDismissalRequired (ctx : MandatoryDismissalContext) : Bool :=
  let exceptionApplies :=
    ctx.superiorJudgesDismissalNotCompletelyNecessary &&
    ctx.amendmentJusticeAndScandalOtherwiseProvided
  match ctx.delict with
  | .homicideAbortionOrGraveViolence_c1397 => true
  | .persistentConcubinage_c1395_1 => true
  | .nonClericSixthCommandmentMinor_c1398_2 => true
  | .sixthCommandmentForceOrPublic_c1395_2_3 => !exceptionApplies
  | .clericSixthCommandmentMinor_c1398_1 => !exceptionApplies

/-- Procedural validity of a c. 695 mandatory dismissal requires collecting proofs and
granting the member the full right of defense (c. 695 §2). -/
def evaluateMandatoryDismissalProcedure (ctx : MandatoryDismissalContext) : Validity :=
  if ctx.proofsPresentedAndDefenseGranted then .valid else .invalid

theorem canon695_1_homicide_and_abortion_strictly_mandatory (ctx : MandatoryDismissalContext)
    (hdel : ctx.delict = .homicideAbortionOrGraveViolence_c1397) :
    isMandatoryDismissalRequired ctx = true := by
  simp [isMandatoryDismissalRequired, hdel]

theorem canon695_1_exception_requires_all_safeguards (ctx : MandatoryDismissalContext)
    (hno : ctx.amendmentJusticeAndScandalOtherwiseProvided = false) :
    isMandatoryDismissalRequired ctx = true := by
  cases h : ctx.delict <;> simp [isMandatoryDismissalRequired, h, hno]

/-- **Canon 695 §1 (2022 *Recognitum Librum VI*)**: For the excepted clauses (cc. 1395 §§2–3
and 1398 §1), mandatory dismissal yields when the major superior judges dismissal is not
completely necessary AND amendment, restoration of justice, and reparation of scandal can
be sufficiently provided in another way—unlike c. 1397 homicide/abortion. -/
theorem canon695_1_excepted_clause_vs_homicide_contrast :
    isMandatoryDismissalRequired ⟨.sixthCommandmentForceOrPublic_c1395_2_3, true, true, true⟩ = false ∧
    isMandatoryDismissalRequired ⟨.clericSixthCommandmentMinor_c1398_1, true, true, true⟩ = false ∧
    isMandatoryDismissalRequired ⟨.homicideAbortionOrGraveViolence_c1397, true, true, true⟩ = true :=
  ⟨rfl, rfl, rfl⟩

theorem canon695_2_mandatory_dismissal_requires_defense (ctx : MandatoryDismissalContext)
    (hnodef : ctx.proofsPresentedAndDefenseGranted = false) :
    evaluateMandatoryDismissalProcedure ctx = .invalid := by
  simp [evaluateMandatoryDismissalProcedure, hnodef]

/-- Context for discretionary dismissal of a perpetually professed religious (cc. 696–699). -/
structure DiscretionaryDismissalContext where
  /-- c. 696 §1: Causes are grave, external, imputable, and juridically proven. -/
  causeGraveExternalImputableProven : Bool
  /-- c. 697 n. 2°: First written warning (or before two witnesses) with explicit threat of dismissal. -/
  firstWarningWithExplicitThreat : Bool
  /-- c. 697 n. 2°: Second written warning (or before two witnesses) with explicit threat. -/
  secondWarningWithExplicitThreat : Bool
  /-- c. 697 n. 2°: At least 15 days must intervene between the first and second warnings. -/
  daysBetweenWarnings : Nat
  /-- c. 697 n. 2°–3° & c. 698: Member granted full opportunity and right of defense. -/
  rightOfDefenseGranted : Bool
  /-- c. 699 §1: Supreme Moderator's council must consist of at least 4 members for validity. -/
  councilMemberCount : Nat
  /-- c. 699 §1: Decision taken collegially by secret ballot. -/
  collegialSecretBallot : Bool
  deriving DecidableEq, Repr, BEq

/-- Evaluates procedural validity of a discretionary dismissal decree (cc. 696–699). -/
def evaluateDiscretionaryDismissal (ctx : DiscretionaryDismissalContext) : Validity :=
  if ctx.causeGraveExternalImputableProven &&
      ctx.firstWarningWithExplicitThreat &&
      ctx.secondWarningWithExplicitThreat &&
      decide (ctx.daysBetweenWarnings ≥ 15) &&
      ctx.rightOfDefenseGranted &&
      decide (ctx.councilMemberCount ≥ 4) &&
      ctx.collegialSecretBallot then
    .valid
  else
    .invalid

theorem canon697_requires_two_warnings (ctx : DiscretionaryDismissalContext)
    (hmiss : ctx.firstWarningWithExplicitThreat = false ∨
             ctx.secondWarningWithExplicitThreat = false) :
    evaluateDiscretionaryDismissal ctx = .invalid := by
  cases hmiss with
  | inl h => simp [evaluateDiscretionaryDismissal, h]
  | inr h => simp [evaluateDiscretionaryDismissal, h]

theorem canon697_requires_at_least_15_days_between_warnings (ctx : DiscretionaryDismissalContext)
    (hlt : ctx.daysBetweenWarnings < 15) :
    evaluateDiscretionaryDismissal ctx = .invalid := by
  have hnotge : ¬ (ctx.daysBetweenWarnings ≥ 15) := by omega
  simp [evaluateDiscretionaryDismissal, hnotge]

theorem canon697_requires_right_of_defense (ctx : DiscretionaryDismissalContext)
    (hnodef : ctx.rightOfDefenseGranted = false) :
    evaluateDiscretionaryDismissal ctx = .invalid := by
  simp [evaluateDiscretionaryDismissal, hnodef]

theorem canon699_1_requires_council_of_at_least_four (ctx : DiscretionaryDismissalContext)
    (hlt : ctx.councilMemberCount < 4) :
    evaluateDiscretionaryDismissal ctx = .invalid := by
  have hnotge : ¬ (ctx.councilMemberCount ≥ 4) := by omega
  simp [evaluateDiscretionaryDismissal, hnotge]

/-- Decree of dismissal confirmation and suspensive recourse context under **c. 700**
(modeling both the original 1983 CIC **10-day** rule and the 2023 *Expedit ut iura*
**30-day** reform). -/
structure DismissalDecreeContext where
  instituteRight : InstituteApprovalRight
  /-- Confirming authority: must be Holy See (pontifical right) or Diocesan Bishop
  (diocesan right) for the decree to have any force (c. 700). -/
  confirmedBy : Option ConsecratedHigherAuthority
  /-- For VALIDITY, the decree must indicate the religious's right to make recourse to the
  competent authority (c. 700). -/
  indicatesRightOfRecourse : Bool
  /-- Whether the dismissed religious has filed recourse. -/
  recourseFiled : Bool := false
  /-- Days elapsed from notification of the decree to filing recourse. -/
  recourseFilingDay : Nat := 0
  /-- Whether a preliminary c. 1734 §1 *remonstratio* was filed (waived by 2023 *Expedit ut iura*). -/
  preliminaryRemonstratioFiled : Bool := false
  deriving DecidableEq, Repr, BEq

/-- Returns `true` iff the dismissal decree has been confirmed by the competent authority
required by c. 700 (Apostolic See for pontifical right; Diocesan Bishop for diocesan right). -/
def isDismissalConfirmed (ctx : DismissalDecreeContext) : Bool :=
  ctx.confirmedBy == some (higherAuthorityForInstitute ctx.instituteRight)

/-- Evaluates whether timely suspensive recourse was filed within `maxDays`
(`10` in 1983 CIC c. 700; `30` in 2023 *Expedit ut iura* c. 700). -/
def hasTimelySuspensiveRecourse (maxDays : Nat) (ctx : DismissalDecreeContext) : Bool :=
  ctx.recourseFiled && decide (ctx.recourseFilingDay ≤ maxDays)

/-- Evaluates whether a dismissal decree takes immediate operative effect under **1983 CIC
c. 700** (10-day suspensive recourse window). Returns `false` if unconfirmed, invalid for
omitting notice of right of recourse, or suspended by timely recourse within 10 days. -/
def dismissalDecreeTakesEffect1983 (ctx : DismissalDecreeContext) : Bool :=
  ctx.indicatesRightOfRecourse &&
  isDismissalConfirmed ctx &&
  !hasTimelySuspensiveRecourse 10 ctx

/-- Evaluates whether a dismissal decree takes immediate operative effect under **2023
*Expedit ut iura* c. 700** (30-day suspensive recourse window, without requiring a
preliminary c. 1734 §1 *remonstratio*). -/
def dismissalDecreeTakesEffect2023 (ctx : DismissalDecreeContext) : Bool :=
  ctx.indicatesRightOfRecourse &&
  isDismissalConfirmed ctx &&
  !hasTimelySuspensiveRecourse 30 ctx

/-- **Canon 700**: A decree of dismissal has NO effect unless confirmed by the Holy See
(pontifical right) or the Diocesan Bishop (diocesan right). -/
theorem canon700_decree_ineffective_without_confirmation (ctx : DismissalDecreeContext)
    (hnoconf : ctx.confirmedBy = none) :
    dismissalDecreeTakesEffect1983 ctx = false ∧
    dismissalDecreeTakesEffect2023 ctx = false := by
  have hfalse : isDismissalConfirmed ctx = false := by
    unfold isDismissalConfirmed
    rw [hnoconf]
    cases ctx.instituteRight <;> rfl
  simp [dismissalDecreeTakesEffect1983, dismissalDecreeTakesEffect2023, hfalse]

/-- **Canon 700**: For pontifical-right institutes, a Diocesan Bishop's confirmation does
NOT suffice; confirmation by the Holy See is required. -/
theorem canon700_pontifical_institute_cannot_be_confirmed_by_bishop_alone
    (ctx : DismissalDecreeContext)
    (hpont : ctx.instituteRight = .pontificalRight)
    (hbishop : ctx.confirmedBy = some .diocesanBishop) :
    dismissalDecreeTakesEffect1983 ctx = false ∧
    dismissalDecreeTakesEffect2023 ctx = false := by
  have hne : (ConsecratedHigherAuthority.diocesanBishop == .apostolicSee) = false := rfl
  simp [dismissalDecreeTakesEffect1983, dismissalDecreeTakesEffect2023,
    isDismissalConfirmed, higherAuthorityForInstitute, hpont, hbishop, hne]

/-- **Canon 700**: A dismissal decree omitting notice of the member's right of recourse is
INVALID and has no effect. -/
theorem canon700_decree_invalid_without_recourse_notice (ctx : DismissalDecreeContext)
    (hnonotice : ctx.indicatesRightOfRecourse = false) :
    dismissalDecreeTakesEffect1983 ctx = false ∧
    dismissalDecreeTakesEffect2023 ctx = false := by
  simp [dismissalDecreeTakesEffect1983, dismissalDecreeTakesEffect2023, hnonotice]

/-- **1983 CIC c. 700**: Timely recourse filed within 10 days of notification has
SUSPENSIVE effect, preventing the confirmed decree from taking effect pending resolution. -/
theorem canon700_1983_recourse_within_10_days_suspends_decree (ctx : DismissalDecreeContext)
    (hfiled : ctx.recourseFiled = true) (hle : ctx.recourseFilingDay ≤ 10) :
    hasTimelySuspensiveRecourse 10 ctx = true ∧
    dismissalDecreeTakesEffect1983 ctx = false := by
  simp [hasTimelySuspensiveRecourse, dismissalDecreeTakesEffect1983, hfiled, hle]

theorem canon700_1983_recourse_after_10_days_not_suspensive (ctx : DismissalDecreeContext)
    (hgt : ctx.recourseFilingDay > 10) :
    hasTimelySuspensiveRecourse 10 ctx = false := by
  have hnotle : ¬ (ctx.recourseFilingDay ≤ 10) := by omega
  simp [hasTimelySuspensiveRecourse, hnotle]

/-- **2023 *Expedit ut iura* (c. 700)**: Recourse within 30 days suspends the decree
directly without requiring a preliminary c. 1734 §1 *remonstratio*. -/
theorem canon700_2023_recourse_within_30_days_suspends_without_remonstratio
    (ctx : DismissalDecreeContext) (hfiled : ctx.recourseFiled = true)
    (hle : ctx.recourseFilingDay ≤ 30) :
    hasTimelySuspensiveRecourse 30 ctx = true ∧
    dismissalDecreeTakesEffect2023 ctx = false := by
  simp [hasTimelySuspensiveRecourse, dismissalDecreeTakesEffect2023, hfiled, hle]

/-- **1983 CIC vs. 2023 *Expedit ut iura* Contrast (c. 700)**: For a confirmed valid decree
with recourse filed on days 11–30, the recourse is late under 1983 CIC (decree takes effect)
but timely and suspensive under 2023 *Expedit ut iura* (decree suspended). -/
theorem canon700_1983_vs_2023_days_11_to_30_contrast (right : InstituteApprovalRight)
    (day : Nat) (hgt : day > 10) (hle : day ≤ 30) :
    let ctx : DismissalDecreeContext :=
      ⟨right, some (higherAuthorityForInstitute right), true, true, day, false⟩
    dismissalDecreeTakesEffect1983 ctx = true ∧
    dismissalDecreeTakesEffect2023 ctx = false := by
  have hconf : isDismissalConfirmed
      ⟨right, some (higherAuthorityForInstitute right), true, true, day, false⟩ = true := by
    cases right <;> rfl
  have hnot10 : ¬ (day ≤ 10) := by omega
  simp [dismissalDecreeTakesEffect1983, dismissalDecreeTakesEffect2023,
    hasTimelySuspensiveRecourse, hconf, hnot10, hle]

/-! ### Secular Institutes (cc. 710–730) & Societies of Apostolic Life (cc. 731–746) -/

/-- The three major canonical forms in Book II Part III (cc. 607, 710, 731). -/
inductive ConsecratedAndApostolicForm where
  /-- Religious Institute (c. 607 §2): public vows + fraternal life in common + separation from world. -/
  | religiousInstitute
  /-- Secular Institute (cc. 710–711): consecrated life in the world without common life obligation
  and without changing the member's proper lay or clerical condition. -/
  | secularInstitute
  /-- Society of Apostolic Life (c. 731 §§1–2): apostolic purpose + fraternal life in common
  WITHOUT religious vows (some societies optionally assume evangelical counsels by a non-vow bond). -/
  | societyOfApostolicLife (assumesCounselsByBond : Bool)
  deriving DecidableEq, Repr, BEq

/-- Defining canonical traits distinguishing religious institutes, secular institutes,
and societies of apostolic life (cc. 607 §2, 710–711, 731 §§1–2). -/
structure ConsecratedFormTraits where
  pronouncesPublicReligiousVows : Bool
  requiresFraternalCommonLife : Bool
  consecratedInTheWorld : Bool
  changesLayOrClericalCondition : Bool
  deriving DecidableEq, Repr, BEq

/-- Maps each Book II Part III form to its canonical defining traits. -/
def traitsOfForm : ConsecratedAndApostolicForm → ConsecratedFormTraits
  | .religiousInstitute =>
      { pronouncesPublicReligiousVows := true
        requiresFraternalCommonLife := true
        consecratedInTheWorld := false
        changesLayOrClericalCondition := false }
  | .secularInstitute =>
      { pronouncesPublicReligiousVows := false
        requiresFraternalCommonLife := false
        consecratedInTheWorld := true
        changesLayOrClericalCondition := false }
  | .societyOfApostolicLife _ =>
      { pronouncesPublicReligiousVows := false
        requiresFraternalCommonLife := true
        consecratedInTheWorld := false
        changesLayOrClericalCondition := false }

/-- **Canons 710–711 (Secular Institutes)**: Members live consecrated in the world without
an obligation of common life and without altering their lay or clerical canonical condition. -/
theorem canon710_711_secular_institute_traits :
    (traitsOfForm .secularInstitute).consecratedInTheWorld = true ∧
    (traitsOfForm .secularInstitute).requiresFraternalCommonLife = false ∧
    (traitsOfForm .secularInstitute).changesLayOrClericalCondition = false := ⟨rfl, rfl, rfl⟩

/-- **Canon 731 §1 (Societies of Apostolic Life)**: Members pursue a proper apostolic
purpose and lead a fraternal life in common WITHOUT religious vows. -/
theorem canon731_1_society_of_apostolic_life_no_religious_vows (bond : Bool) :
    (traitsOfForm (.societyOfApostolicLife bond)).pronouncesPublicReligiousVows = false ∧
    (traitsOfForm (.societyOfApostolicLife bond)).requiresFraternalCommonLife = true := ⟨rfl, rfl⟩

/-- Structural separation theorem: Religious Institutes (c. 607 §2), Secular Institutes
(c. 710), and Societies of Apostolic Life (c. 731 §1) have pairwise distinct canonical traits. -/
theorem canon607_710_731_three_forms_pairwise_distinct (bond : Bool) :
    traitsOfForm .religiousInstitute ≠ traitsOfForm .secularInstitute ∧
    traitsOfForm .religiousInstitute ≠ traitsOfForm (.societyOfApostolicLife bond) ∧
    traitsOfForm .secularInstitute ≠ traitsOfForm (.societyOfApostolicLife bond) := by
  cases bond <;> decide

end CanonLaw.CuriaAndConsecratedLife
