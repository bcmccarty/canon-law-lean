import CanonLaw.Basic

/-!
# Book IV, Parts II & III: Other Acts of Divine Worship, Sacred Places & Sacred Times (`CanonLaw.SacredTimesAndPlaces`)

Machine-checked Lean 4 formalization of Book IV, Parts II and III of the
1983 Code of Canon Law (*Codex Iuris Canonici*, cc. 1166–1253), together with
c. 11 (scope of merely ecclesiastical laws) and c. 97 §1 (age of majority).

## Key Formalized Norms & Theorems
- **Sacramentals & Exorcism** (cc. 1166–1172):
  - Exclusive reservation to the Apostolic See to establish, authentically
    interpret, abolish, or change sacramentals (c. 1167 §1).
  - Ministers of consecrations, dedications, blessings, and lay-administered
    sacramentals (cc. 1168–1169).
  - Major exorcism over the possessed requires **both** a priest (or bishop)
    endowed with piety, knowledge, prudence, and integrity of life **and**
    special, express permission of the Local Ordinary (c. 1172 §§1–2).
- **Ecclesiastical Funerals** (cc. 1176–1185):
  - Deprivation grounds (c. 1184 §1 nn. 1°–3°: notorious apostates/heretics/
    schismatics, anti-Christian cremation motive, manifest sinners causing public
    scandal) **unless** the person gave some sign of repentance before death.
  - Denial of any funeral Mass to those excluded from ecclesiastical funerals
    (c. 1185), while ordinary cremation does not deprive (c. 1176 §3).
- **Vows & Oaths** (cc. 1191–1204):
  - Vows: capacity via suitable use of reason (c. 1191 §2), nullity *ipso iure*
    for grave and unjust fear or fraud (c. 1191 §3), public/private, solemn/
    simple, and personal/real/mixed taxonomy (c. 1192), and strictly personal
    obligation binding only the vow's maker (c. 1193).
  - Oaths: truth, judgment, and justice for liceity (c. 1199 §1); invalidity of
    proxy canonical oaths (c. 1199 §2); **verified 1983 CIC c. 1200 §2** nullity
    *ipso iure* of an oath extorted by fraud, force, or grave fear (noting its
    abrogation of 1917 CIC c. 1317 §2 and its subtle contrast with c. 1191 §3);
    nullity of harmful oaths (c. 1201 §2); and Apostolic See reservation for
    dispensations prejudicing unconsenting third parties (c. 1203).
- **Sacred Places** (cc. 1205–1243):
  - Violation/desecration by gravely injurious act prohibits divine worship
    until repaired by a penitential rite (c. 1211).
  - Loss of dedication or blessing via major destruction or permanent turning
    over to profane use (c. 1212).
  - Relegation of a church to profane but **never sordid** use by the Diocesan
    Bishop, with presbyteral council consultation, consent of legitimate
    right-holders, and protection of the good of souls under c. 1222 §2.
- **Sacred Times, Holy Days of Obligation & Law of Penance** (cc. 1244–1253):
  - All 10 universal Holy Days of Obligation (c. 1246 §1) plus Sundays
    (c. 1247; never suppressible under c. 1246 §2), vigil Mass satisfaction
    (c. 1248 §1), and Papal/Apostolic See reservation for universal feast days
    and penitential days (c. 1244 §1).
  - Complete formalization of the laws of **abstinence** (`age ≥ 14`, Fridays
    excluding solemnities, Ash Wednesday, Good Friday) and **fasting**
    (`18 ≤ age ∧ age < 60`, Ash Wednesday and Good Friday) under cc. 11,
    1250–1252, with exact age-boundary and liturgical-day theorems.
- **Liturgy of the Hours** (cc. 1173–1175, 276 §2 n. 3°): Full daily obligation
  for bishops, priests, and transitional deacons; Episcopal-Conference-defined
  part for permanent deacons; constitutions for consecrated life; earnest
  invitation for ordinary lay faithful.
- **Churches, Oratories, Private Chapels, Shrines, Altars & Cemeteries**
  (cc. 1214–1243):
  - Structural separation of **Churches** (right of entry for all faithful
    c. 1214; express written consent of Diocesan Bishop to build c. 1215),
    **Oratories** (community/group, Ordinary's permission after visitation
    cc. 1223–1224), and **Private Chapels** (individuals; explicit Local
    Ordinary permission required for Mass c. 1228, saving episcopal chapels
    c. 1227).
  - **Shrines** (cc. 1230–1234): Diocesan (Local Ordinary), National
    (Episcopal Conference), and International (Holy See approval c. 1231).
  - **Altars** (cc. 1235–1239): Fixed (dedicated, single natural stone or
    conference-approved solid material) vs. movable (blessed or dedicated);
    desecration or secular relegation of a church does **not** remove an altar's
    dedication/blessing (c. 1238 §2); burial of a corpse beneath an altar
    renders Mass illicit (c. 1239 §2).
  - **Cemeteries** (cc. 1240–1243): Parish/Church cemeteries, blessed plots,
    and strict bar against burial inside churches EXCEPT the Roman Pontiff,
    Cardinals, or Diocesan Bishops (even retired) in their own proper church
    (c. 1242).
-/

namespace CanonLaw.SacredTimesAndPlaces

open CanonLaw

/-! ## Section 1: Sacramentals & Major Exorcism (cc. 1166–1172) -/

/-- Legislative actions concerning sacramentals reserved to the Apostolic See
under c. 1167 §1. -/
inductive SacramentalLegislativeAction where
  | establishNew
  | authenticallyInterpret
  | abolish
  | change
  deriving DecidableEq, Repr, BEq

/-- **Canon 1167 §1**: Only the Apostolic See can establish new sacramentals,
authentically interpret those already received, or abolish or change any of them. -/
def canLegislateSacramental (auth : AuthorityLevel)
    (_act : SacramentalLegislativeAction) : Bool :=
  decide (auth = .apostolicSee)

theorem only_apostolicSee_can_legislate_sacramentals (auth : AuthorityLevel)
    (act : SacramentalLegislativeAction) :
    canLegislateSacramental auth act = true ↔ auth = .apostolicSee := by
  cases auth <;> simp [canLegislateSacramental]

theorem bishop_and_below_cannot_legislate_sacramentals (auth : AuthorityLevel)
    (act : SacramentalLegislativeAction)
    (h : auth ≠ .apostolicSee) :
    canLegislateSacramental auth act = false := by
  cases auth <;> simp_all [canLegislateSacramental]

/-- Kinds of sacramental celebrations distinguished by minister competence under
cc. 1168–1169. -/
inductive SacramentalRite where
  /-- c. 1169 §1: Consecrations and dedications (validly performed by bishops
  and by presbyters permitted by law or legitimate grant). -/
  | consecrationOrDedication
  /-- c. 1169 §2: Blessings reserved to the Roman Pontiff or to bishops. -/
  | reservedEpiscopalOrPapalBlessing
  /-- c. 1169 §2: Ordinary blessings impartable by any presbyter (or bishop). -/
  | ordinaryBlessing
  /-- c. 1169 §3: Blessings expressly permitted by law to deacons. -/
  | deaconExpresslyPermittedBlessing
  /-- c. 1168: Sacramentals that liturgical books and the local ordinary permit
  qualified laypersons to administer. -/
  | layPermittedSacramental
  deriving DecidableEq, Repr, BEq

/-- Evaluates minister competence for sacramentals under cc. 1168–1169. -/
def canAdministerSacramental (minister : Person) (rite : SacramentalRite)
    (hasSpecialLawOrGrant : Bool) (localOrdinaryPermitsLay : Bool) : Bool :=
  match rite with
  | .consecrationOrDedication =>
    minister.isBishop || (minister.isPriestOrBishop && hasSpecialLawOrGrant)
  | .reservedEpiscopalOrPapalBlessing =>
    minister.isBishop || (minister.isPriestOrBishop && hasSpecialLawOrGrant)
  | .ordinaryBlessing =>
    minister.isPriestOrBishop
  | .deaconExpresslyPermittedBlessing =>
    minister.isCleric
  | .layPermittedSacramental =>
    minister.isCleric || localOrdinaryPermitsLay

theorem bishop_can_consecrate_and_dedicate (p : Person) (g l : Bool)
    (hb : p.isBishop = true) :
    canAdministerSacramental p .consecrationOrDedication g l = true := by
  simp [canAdministerSacramental, hb]

theorem deacon_cannot_impart_ordinary_presbyteral_blessing (p : Person) (g l : Bool)
    (hd : p.clericalState = .deacon) :
    canAdministerSacramental p .ordinaryBlessing g l = false := by
  simp [canAdministerSacramental, Person.isPriestOrBishop, ClericalState.isPriestOrBishop, hd]

theorem layperson_can_administer_permitted_sacramental_with_ordinary_judgment
    (p : Person) (g : Bool) :
    canAdministerSacramental p .layPermittedSacramental g true = true := by
  simp [canAdministerSacramental]

/-- Parameters for performing a major exorcism over a possessed person under
c. 1172 §§1–2. -/
structure MajorExorcismRequest where
  minister : Person
  /-- c. 1172 §1: Special and express permission (*peculiarem et expressam
  licentiam*) obtained prior to performing the exorcism. -/
  hasSpecialExpressPermission : Bool
  /-- c. 1172 §1: Authority granting the permission (must be a Local Ordinary
  or higher, c. 134 §2). -/
  grantingAuthority : AuthorityLevel
  /-- c. 1172 §2: Minister endowed with piety, knowledge, prudence, and integrity
  of life. -/
  hasRequiredQualities : Bool
  deriving DecidableEq, Repr, BEq

/-- **Canon 1172 §§1–2**: Major exorcism over the possessed may be performed
legitimately ONLY by a priest (presbyter or bishop) who is not censured, who
possesses piety, knowledge, prudence, and integrity of life, and who has
obtained special and express permission from the Local Ordinary (or higher). -/
def canPerformMajorExorcismLicitly (r : MajorExorcismRequest) : Bool :=
  r.minister.isPriestOrBishop &&
  !r.minister.underExcommunication &&
  !r.minister.suspended &&
  r.hasSpecialExpressPermission &&
  r.grantingAuthority.isLocalOrdinaryOrHigher &&
  r.hasRequiredQualities

theorem majorExorcism_requires_priest_and_localOrdinary_permission
    (r : MajorExorcismRequest)
    (h : canPerformMajorExorcismLicitly r = true) :
    r.minister.isPriestOrBishop = true ∧
    r.hasSpecialExpressPermission = true ∧
    r.grantingAuthority.isLocalOrdinaryOrHigher = true := by
  simp [canPerformMajorExorcismLicitly] at h
  exact ⟨h.1.1.1.1.1, h.1.1.2, h.1.2⟩

theorem layperson_cannot_perform_majorExorcism (r : MajorExorcismRequest)
    (hlay : r.minister.clericalState = .lay) :
    canPerformMajorExorcismLicitly r = false := by
  simp [canPerformMajorExorcismLicitly, Person.isPriestOrBishop,
    ClericalState.isPriestOrBishop, hlay]

theorem deacon_cannot_perform_majorExorcism (r : MajorExorcismRequest)
    (hd : r.minister.clericalState = .deacon) :
    canPerformMajorExorcismLicitly r = false := by
  simp [canPerformMajorExorcismLicitly, Person.isPriestOrBishop,
    ClericalState.isPriestOrBishop, hd]

theorem priest_without_express_permission_cannot_perform_majorExorcism
    (r : MajorExorcismRequest)
    (hno : r.hasSpecialExpressPermission = false) :
    canPerformMajorExorcismLicitly r = false := by
  simp [canPerformMajorExorcismLicitly, hno]

theorem pastor_cannot_grant_majorExorcism_permission (r : MajorExorcismRequest)
    (hp : r.grantingAuthority = .pastor) :
    canPerformMajorExorcismLicitly r = false := by
  simp [canPerformMajorExorcismLicitly, hp, AuthorityLevel.isLocalOrdinaryOrHigher,
    AuthorityLevel.atLeast, AuthorityLevel.rank]

/-! ## Section 2: Ecclesiastical Funerals (cc. 1176–1185) -/

/-- The three statutory deprivation grounds for ecclesiastical funerals under
c. 1184 §1 nn. 1°–3°. -/
inductive FuneralDeprivationGround where
  /-- c. 1184 §1 n. 1°: Notorious apostates, heretics, and schismatics. -/
  | notoriousApostateHereticOrSchismatic
  /-- c. 1184 §1 n. 2°: Those who chose the cremation of their bodies for
  reasons contrary to the Christian faith. -/
  | antiChristianCremationMotive
  /-- c. 1184 §1 n. 3°: Other manifest sinners who cannot be granted
  ecclesiastical funerals without public scandal of the faithful. -/
  | manifestSinnerCausingPublicScandal
  deriving DecidableEq, Repr, BEq

/-- Canonical profile of a deceased person evaluated for ecclesiastical funerals
under cc. 1176, 1183–1185. -/
structure FuneralCase where
  /-- cc. 1176 §1, 1183 §1: Catholic faithful or catechumen (catechumens are
  counted among the Christian faithful for funeral rites). -/
  isCatholicOrCatechumen : Bool
  /-- c. 1183 §§2–3: Special permission of the local ordinary (e.g., for children
  whose parents intended baptism, or baptized non-Catholics whose own minister
  is unavailable and who gave no contrary indication). -/
  permittedByLocalOrdinaryUnderC1183 : Bool
  /-- c. 1184 §1 nn. 1°–3°: Any deprivation grounds present in the case. -/
  deprivationGrounds : List FuneralDeprivationGround
  /-- c. 1184 §1 (*nisi ante mortem aliqua dederint paenitentiae signa*):
  Whether the deceased gave some sign of repentance before death. -/
  gaveSignOfRepentanceBeforeDeath : Bool
  /-- c. 1176 §3: Whether cremation was chosen for non-anti-Christian reasons
  (lawful; does NOT constitute a deprivation ground). -/
  ordinaryCremationChosen : Bool
  deriving DecidableEq, Repr, BEq

/-- **Canon 1184 §1**: A person is deprived of ecclesiastical funerals iff at
least one statutory deprivation ground applies AND the person gave no sign of
repentance before death. -/
def isDeprivedOfFuneral (c : FuneralCase) : Bool :=
  !c.deprivationGrounds.isEmpty && !c.gaveSignOfRepentanceBeforeDeath

/-- **Canons 1176 §1, 1183 & 1184 §1**: Eligibility for ecclesiastical funeral
rites. -/
def eligibleForEcclesiasticalFuneral (c : FuneralCase) : Bool :=
  (c.isCatholicOrCatechumen || c.permittedByLocalOrdinaryUnderC1183) &&
  !isDeprivedOfFuneral c

/-- **Canon 1185**: Any kind of funeral Mass must also be denied to a person
excluded from ecclesiastical funerals. -/
def funeralMassPermitted (c : FuneralCase) : Bool :=
  eligibleForEcclesiasticalFuneral c

/-- **Canon 1184 §1 (Repentance Override)**: Giving even some sign of
repentance before death lifts ALL c. 1184 §1 deprivation grounds. -/
theorem repentance_before_death_lifts_deprivation (c : FuneralCase)
    (hrep : c.gaveSignOfRepentanceBeforeDeath = true) :
    isDeprivedOfFuneral c = false := by
  simp [isDeprivedOfFuneral, hrep]

theorem catholic_with_repentance_eligible_despite_grounds (c : FuneralCase)
    (hcath : c.isCatholicOrCatechumen = true)
    (hrep : c.gaveSignOfRepentanceBeforeDeath = true) :
    eligibleForEcclesiasticalFuneral c = true := by
  simp [eligibleForEcclesiasticalFuneral, isDeprivedOfFuneral, hcath, hrep]

theorem c1184_ground_without_repentance_deprives (c : FuneralCase)
    (g : FuneralDeprivationGround)
    (hg : g ∈ c.deprivationGrounds)
    (hnorep : c.gaveSignOfRepentanceBeforeDeath = false) :
    isDeprivedOfFuneral c = true ∧
    eligibleForEcclesiasticalFuneral c = false ∧
    funeralMassPermitted c = false := by
  have hne : c.deprivationGrounds.isEmpty = false := by
    cases hxs : c.deprivationGrounds with
    | nil => simp [hxs] at hg
    | cons _ _ => rfl
  simp [isDeprivedOfFuneral, eligibleForEcclesiasticalFuneral, funeralMassPermitted, hne, hnorep]

/-- **Canon 1176 §3**: Choosing cremation for ordinary (non-anti-Christian)
reasons does NOT deprive a Catholic of an ecclesiastical funeral when no
c. 1184 §1 ground is present. -/
theorem ordinary_cremation_does_not_deprive (c : FuneralCase)
    (hcath : c.isCatholicOrCatechumen = true)
    (hcrem : c.ordinaryCremationChosen = true)
    (hnoground : c.deprivationGrounds = []) :
    eligibleForEcclesiasticalFuneral c = true := by
  have _ := hcrem
  simp [eligibleForEcclesiasticalFuneral, isDeprivedOfFuneral, hcath, hnoground]

/-- **Canon 1185**: Exclusion from ecclesiastical funerals entails exclusion
from any funeral Mass as well. -/
theorem excluded_from_funeral_also_denied_funeral_mass (c : FuneralCase)
    (h : eligibleForEcclesiasticalFuneral c = false) :
    funeralMassPermitted c = false := by
  simp [funeralMassPermitted, h]

/-! ## Section 3: Vows & Oaths (cc. 1191–1204) -/

/-- Public vs. private vows (c. 1192 §1): a vow is public if a legitimate
superior accepts it in the name of the Church; otherwise it is private. -/
inductive VowPublicity where
  | publicVow
  | privateVow
  deriving DecidableEq, Repr, BEq

/-- Solemn vs. simple vows (c. 1192 §2): solemn if recognized as such by the
Church; otherwise simple. -/
inductive VowSolemnity where
  | solemn
  | simple
  deriving DecidableEq, Repr, BEq

/-- Personal, real, or mixed vows (c. 1192 §3): personal promises an action,
real promises a thing, mixed shares both natures. -/
inductive VowObjectKind where
  | personal
  | real
  | mixed
  deriving DecidableEq, Repr, BEq

/-- A vow made to God evaluated under cc. 1191–1193. -/
structure Vow where
  maker : Person
  /-- c. 1191 §1: Deliberate and free promise made to God. -/
  deliberateAndFree : Bool
  /-- c. 1191 §1: Concerns a possible and better good. -/
  possibleAndBetterGood : Bool
  /-- c. 1191 §2: Not prohibited by law from making the vow. -/
  prohibitedByLaw : Bool
  /-- c. 1191 §3 (*metu gravi et iniusto*): Grave AND unjust fear invalidates
  a vow *ipso iure*. -/
  madeOutOfGraveUnjustFear : Bool
  /-- Grave but JUST fear (does NOT invalidate under the exact wording of
  c. 1191 §3 *metu gravi et iniusto*, provided the promise remains deliberate
  and free). -/
  madeOutOfGraveJustFear : Bool
  /-- c. 1191 §3 (*ex dolo*): Malice / fraud invalidates a vow *ipso iure*. -/
  madeOutOfFraud : Bool
  publicity : VowPublicity
  solemnity : VowSolemnity
  objectKind : VowObjectKind
  deriving DecidableEq, Repr, BEq

/-- Classifies a vow as public or private according to c. 1192 §1. -/
def classifyVowPublicity (acceptedByLegitimateSuperiorInNameOfChurch : Bool) :
    VowPublicity :=
  if acceptedByLegitimateSuperiorInNameOfChurch then .publicVow else .privateVow

/-- **Canon 1191 §§1–3**: Evaluates canonical validity of a vow.
Requires suitable use of reason (c. 1191 §2), deliberate and free promise of a
possible and better good (c. 1191 §1), absence of legal prohibition (c. 1191 §2),
and freedom from grave unjust fear or fraud/malice (c. 1191 §3). -/
def vowValidity (v : Vow) : Validity :=
  if v.maker.hasUseOfReason &&
     v.deliberateAndFree &&
     v.possibleAndBetterGood &&
     !v.prohibitedByLaw &&
     !v.madeOutOfGraveUnjustFear &&
     !v.madeOutOfFraud then
    .valid
  else
    .invalid

/-- **Canon 1193**: By its nature, a valid vow obliges ONLY the person who
makes it. -/
def vowBindsPerson (v : Vow) (target : Person) : Bool :=
  decide (vowValidity v = .valid) && decide (target.id = v.maker.id)

theorem vow_without_use_of_reason_invalid (v : Vow)
    (h : v.maker.hasUseOfReason = false) :
    vowValidity v = .invalid := by
  simp [vowValidity, h]

theorem vow_grave_unjust_fear_invalid (v : Vow)
    (h : v.madeOutOfGraveUnjustFear = true) :
    vowValidity v = .invalid := by
  simp [vowValidity, h]

theorem vow_fraud_invalid (v : Vow)
    (h : v.madeOutOfFraud = true) :
    vowValidity v = .invalid := by
  simp [vowValidity, h]

theorem vow_grave_just_fear_does_not_nullify_when_valid_otherwise (v : Vow)
    (hreas : v.maker.hasUseOfReason = true)
    (hfree : v.deliberateAndFree = true)
    (hgood : v.possibleAndBetterGood = true)
    (hnoproh : v.prohibitedByLaw = false)
    (hnounjust : v.madeOutOfGraveUnjustFear = false)
    (hjust : v.madeOutOfGraveJustFear = true)
    (hnofraud : v.madeOutOfFraud = false) :
    vowValidity v = .valid := by
  have _ := hjust
  simp [vowValidity, hreas, hfree, hgood, hnoproh, hnounjust, hnofraud]

/-- **Canon 1193**: A vow never binds anyone other than its maker. -/
theorem vow_binds_only_maker (v : Vow) (target : Person)
    (h : vowBindsPerson v target = true) :
    target.id = v.maker.id := by
  simp [vowBindsPerson] at h
  exact h.2

theorem invalid_vow_binds_nobody (v : Vow) (target : Person)
    (hinv : vowValidity v = .invalid) :
    vowBindsPerson v target = false := by
  simp [vowBindsPerson, hinv]

/-! ### Oaths (cc. 1199–1203)

> **Canonical Verification Note (1983 CIC c. 1200 §2 vs. 1917 CIC c. 1317 §2)**:
> Under the **1917 Code** (c. 1317 §2), an oath extorted by force or grave fear
> remained valid (*valet*) though dispensable by an ecclesiastical superior
> (*sed a Superiore ecclesiastico relaxari potest*). The **1983 Code**
> expressly reversed that discipline in **c. 1200 §2**:
> *"Iusiurandum dolo, vi aut metu gravi extortum, ipso iure nullum est"*
> ("An oath extorted by malice/fraud, force, or grave fear is null by the law
> itself"). Both vows (c. 1191 §3) and oaths (c. 1200 §2) are thus express
> statutory exceptions to c. 125 §2 on general juridic acts, while differing in
> a subtle nuance: c. 1191 §3 invalidates a vow for grave **and unjust** fear
> (*metu gravi et iniusto*) or malice, whereas c. 1200 §2 invalidates an oath
> extorted by **any** malice, force, or grave fear (*dolo, vi aut metu gravi*)!
-/

/-- An oath invoking the divine name in witness to truth, evaluated under the
1983 CIC (cc. 1199–1203). -/
structure Oath where
  swearer : Person
  /-- c. 1199 §1: Taken in truth (*in veritate*). -/
  inTruth : Bool
  /-- c. 1199 §1: Taken in judgment (*in iudicio*). -/
  inJudgment : Bool
  /-- c. 1199 §1: Taken in justice (*in iustitia*). -/
  inJustice : Bool
  /-- c. 1199 §2: Whether the oath is one required or permitted by the canons. -/
  requiredOrPermittedByCanons : Bool
  /-- c. 1199 §2: Whether the oath was attempted through a proxy (invalid for
  oaths required or permitted by the canons). -/
  takenByProxy : Bool
  /-- c. 1200 §2 (*dolo*): Extorted by deceit / malice / fraud. -/
  extortedByFraud : Bool
  /-- c. 1200 §2 (*vi*): Extorted by force. -/
  extortedByForce : Bool
  /-- c. 1200 §2 (*metu gravi*): Extorted by grave fear (note: no "unjust"
  qualifier is required by c. 1200 §2, unlike c. 1191 §3). -/
  extortedByGraveFear : Bool
  /-- c. 1201 §2: Directly tends toward the harm of others or prejudice to the
  public good or eternal salvation (has no reinforcing force). -/
  tendsToHarmOrPublicPrejudice : Bool
  deriving DecidableEq, Repr, BEq

/-- **Canon 1199 §1**: An oath cannot be taken licitly unless in truth,
judgment, and justice. -/
def oathLicitConditionsMet (o : Oath) : Bool :=
  o.inTruth && o.inJudgment && o.inJustice

/-- **1983 CIC cc. 1199 §2, 1200 §2 & 1201 §2**: Evaluates canonical validity
of an oath. An oath extorted by fraud, force, or grave fear is *ipso iure*
invalid (c. 1200 §2), a canonical oath taken by proxy is invalid (c. 1199 §2),
and an oath attached to a harmful act has no force (c. 1201 §2). -/
def oathValidity (o : Oath) : Validity :=
  if o.swearer.hasUseOfReason &&
     !(o.requiredOrPermittedByCanons && o.takenByProxy) &&
     !o.extortedByFraud &&
     !o.extortedByForce &&
     !o.extortedByGraveFear &&
     !o.tendsToHarmOrPublicPrejudice then
    .valid
  else
    .invalid

/-- Combined validity and liceity outcome of an oath (cc. 1199–1201). -/
def evaluateOath (o : Oath) : ActOutcome :=
  match oathValidity o with
  | .invalid => ActOutcome.invalidIllicit
  | .valid =>
    if oathLicitConditionsMet o then ActOutcome.validLicit else ActOutcome.validIllicit

/-- **Canon 1203**: Dispensation from a promissory oath is ordinarily available
to those with power to dispense a vow (c. 1196: pastor and above for subjects),
EXCEPT when dispensation tends to the disadvantage of others who refuse to remit
the obligation, in which case **only the Apostolic See** can dispense. -/
def canDispensePromissoryOath (auth : AuthorityLevel)
    (prejudicesUnconsentingThirdParty : Bool) : Bool :=
  if prejudicesUnconsentingThirdParty then
    decide (auth = .apostolicSee)
  else
    auth.atLeast .pastor

theorem oath_extorted_by_fraud_invalid (o : Oath)
    (h : o.extortedByFraud = true) :
    oathValidity o = .invalid := by
  simp [oathValidity, h]

theorem oath_extorted_by_force_invalid (o : Oath)
    (h : o.extortedByForce = true) :
    oathValidity o = .invalid := by
  simp [oathValidity, h]

theorem oath_extorted_by_grave_fear_invalid (o : Oath)
    (h : o.extortedByGraveFear = true) :
    oathValidity o = .invalid := by
  simp [oathValidity, h]

theorem canonical_oath_by_proxy_invalid (o : Oath)
    (hcan : o.requiredOrPermittedByCanons = true)
    (hprox : o.takenByProxy = true) :
    oathValidity o = .invalid := by
  simp [oathValidity, hcan, hprox]

theorem harmful_oath_invalid (o : Oath)
    (h : o.tendsToHarmOrPublicPrejudice = true) :
    oathValidity o = .invalid := by
  simp [oathValidity, h]

theorem oath_missing_truth_judgment_or_justice_illicit (o : Oath)
    (h : o.inTruth = false ∨ o.inJudgment = false ∨ o.inJustice = false) :
    (evaluateOath o).liceity = .illicit := by
  have hnot : oathLicitConditionsMet o = false := by
    rcases h with h | h | h <;> simp [oathLicitConditionsMet, h]
  unfold evaluateOath
  cases oathValidity o <;> simp [hnot, ActOutcome.invalidIllicit, ActOutcome.validIllicit]

theorem oath_dispensation_prejudicing_third_party_reserved_to_apostolicSee
    (auth : AuthorityLevel) :
    canDispensePromissoryOath auth true = true ↔ auth = .apostolicSee := by
  cases auth <;> simp [canDispensePromissoryOath]

/-- **1983 CIC cc. 1191 §3 & 1200 §2 Alignment**: Under the 1983 Code, BOTH a
vow made out of fraud and an oath extorted by fraud are null *ipso iure*
(contrasting with general juridic acts under c. 125 §2). -/
theorem vow_and_oath_both_null_under_fraud (v : Vow) (o : Oath)
    (hv : v.madeOutOfFraud = true) (ho : o.extortedByFraud = true) :
    vowValidity v = .invalid ∧ oathValidity o = .invalid :=
  ⟨vow_fraud_invalid v hv, oath_extorted_by_fraud_invalid o ho⟩

/-! ## Section 4: Sacred Places (cc. 1205–1243) -/

/-- Canonical status of a sacred place (church, oratory, chapel, sanctuary,
cemetery) under cc. 1205, 1211–1212. -/
structure SacredPlaceStatus where
  /-- c. 1205: Designated for divine worship or burial by liturgical dedication
  or blessing. -/
  isDedicatedOrBlessed : Bool
  /-- c. 1211: Violated by a gravely injurious act done with scandal to the
  faithful, judged by the local ordinary to be so grave and contrary to the
  holiness of the place as to prohibit worship. -/
  violatedByGraveInjuriousAct : Bool
  /-- c. 1211: Repaired by a penitential rite according to liturgical books. -/
  repairedByPenitentialRite : Bool
  /-- c. 1212: Destroyed in great part. -/
  destroyedInGreatPart : Bool
  /-- c. 1212: Permanently turned over to profane use by decree of the competent
  ordinary or in fact (*de facto*). -/
  permanentlyTurnedToProfaneUse : Bool
  deriving DecidableEq, Repr, BEq

/-- **Canon 1212**: A sacred place retains its dedication or blessing iff it was
dedicated/blessed and has neither been destroyed in great part nor permanently
turned over to profane use. -/
def retainsDedicationOrBlessing (s : SacredPlaceStatus) : Bool :=
  s.isDedicatedOrBlessed &&
  !s.destroyedInGreatPart &&
  !s.permanentlyTurnedToProfaneUse

/-- **Canons 1211–1212**: Divine worship is permitted in a sacred place iff it
retains its dedication/blessing and is either unviolated or has been repaired
by a penitential rite. -/
def worshipPermittedInSacredPlace (s : SacredPlaceStatus) : Bool :=
  retainsDedicationOrBlessing s &&
  (!s.violatedByGraveInjuriousAct || s.repairedByPenitentialRite)

theorem violated_church_prohibits_worship_until_repaired (s : SacredPlaceStatus)
    (hviol : s.violatedByGraveInjuriousAct = true)
    (hunrep : s.repairedByPenitentialRite = false) :
    worshipPermittedInSacredPlace s = false := by
  simp [worshipPermittedInSacredPlace, hviol, hunrep]

theorem penitential_rite_restores_worship (s : SacredPlaceStatus)
    (hret : retainsDedicationOrBlessing s = true)
    (hrep : s.repairedByPenitentialRite = true) :
    worshipPermittedInSacredPlace s = true := by
  simp [worshipPermittedInSacredPlace, hret, hrep]

theorem destroyed_in_great_part_loses_dedication (s : SacredPlaceStatus)
    (hdest : s.destroyedInGreatPart = true) :
    retainsDedicationOrBlessing s = false ∧
    worshipPermittedInSacredPlace s = false := by
  simp [retainsDedicationOrBlessing, worshipPermittedInSacredPlace, hdest]

theorem permanent_profane_use_loses_dedication (s : SacredPlaceStatus)
    (hprof : s.permanentlyTurnedToProfaneUse = true) :
    retainsDedicationOrBlessing s = false ∧
    worshipPermittedInSacredPlace s = false := by
  simp [retainsDedicationOrBlessing, worshipPermittedInSacredPlace, hprof]

/-- Statutory ground for relegating a church to profane use under c. 1222. -/
inductive ChurchRelegationGround where
  /-- c. 1222 §1: Church cannot be used in any way for divine worship and there
  is no possibility of repairing it. -/
  | unusableAndIrreparable
  /-- c. 1222 §2: Other grave causes suggest the church should no longer be used
  for divine worship. -/
  | otherGraveCauses
  deriving DecidableEq, Repr, BEq

/-- Nature of the secular use proposed for a relegated church under c. 1222. -/
inductive ProposedSecularUse where
  /-- Profane but NOT sordid/indecorous use (*ad usum profanum non sordidum*). -/
  | profaneNotSordid
  /-- Sordid/indecorous use (ALWAYS prohibited by c. 1222 §§1–2). -/
  | sordid
  deriving DecidableEq, Repr, BEq

/-- Proposal to relegate a church to profane use under c. 1222 §§1–2. -/
structure ChurchRelegationProposal where
  /-- Must be the Diocesan Bishop (or higher, e.g., Apostolic See). -/
  authority : AuthorityLevel
  ground : ChurchRelegationGround
  proposedUse : ProposedSecularUse
  /-- c. 1222 §2: Presbyteral council has been heard (*audito consilio presbyterali*). -/
  heardPresbyteralCouncil : Bool
  /-- c. 1222 §2: Consent of those who legitimately claim rights for themselves
  in the church. -/
  consentOfRightHolders : Bool
  /-- c. 1222 §2: Provided the good of souls suffers no detriment thereby. -/
  goodOfSoulsUnharmed : Bool
  deriving DecidableEq, Repr, BEq

/-- **Canon 1222 §§1–2**: Evaluates whether a church relegation decree satisfies
all canonical prerequisites. -/
def isLicitChurchRelegation (p : ChurchRelegationProposal) : Bool :=
  p.authority.atLeast .diocesanBishop &&
  decide (p.proposedUse = .profaneNotSordid) &&
  match p.ground with
  | .unusableAndIrreparable => true
  | .otherGraveCauses =>
    p.heardPresbyteralCouncil && p.consentOfRightHolders && p.goodOfSoulsUnharmed

theorem sordid_relegation_always_forbidden (p : ChurchRelegationProposal)
    (hsord : p.proposedUse = .sordid) :
    isLicitChurchRelegation p = false := by
  simp [isLicitChurchRelegation, hsord]

theorem localOrdinary_below_diocesanBishop_cannot_relegate_church
    (p : ChurchRelegationProposal)
    (hauth : p.authority = .localOrdinary ∨ p.authority = .pastor) :
    isLicitChurchRelegation p = false := by
  rcases hauth with h | h <;>
    simp [isLicitChurchRelegation, h, AuthorityLevel.atLeast, AuthorityLevel.rank]

theorem relegation_under_c1222_s2_requires_council_consent_and_salus
    (p : ChurchRelegationProposal)
    (hg : p.ground = .otherGraveCauses)
    (hlicit : isLicitChurchRelegation p = true) :
    p.authority.atLeast .diocesanBishop = true ∧
    p.proposedUse = .profaneNotSordid ∧
    p.heardPresbyteralCouncil = true ∧
    p.consentOfRightHolders = true ∧
    p.goodOfSoulsUnharmed = true := by
  simp [isLicitChurchRelegation, hg] at hlicit
  exact ⟨hlicit.1.1, hlicit.1.2, hlicit.2.1.1, hlicit.2.1.2, hlicit.2.2⟩

/-! ## Section 5: Sacred Times, Holy Days of Obligation & Law of Penance (cc. 1244–1253) -/

/-- **Canon 1244 §1**: Only the supreme ecclesiastical authority (Apostolic See)
can establish, transfer, and suppress feast days and days of penance common to
the universal Church (without prejudice to c. 1246 §2). -/
def canModifyUniversalSacredTimes (auth : AuthorityLevel) : Bool :=
  decide (auth = .apostolicSee)

theorem only_apostolicSee_can_modify_universal_sacred_times (auth : AuthorityLevel) :
    canModifyUniversalSacredTimes auth = true ↔ auth = .apostolicSee := by
  cases auth <;> simp [canModifyUniversalSacredTimes]

/-- The **10 universal Holy Days of Obligation** enumerated in **c. 1246 §1**
(in addition to Sunday, the primordial holy day of obligation). -/
inductive UniversalHolyDay where
  /-- Nativity of our Lord Jesus Christ (December 25). -/
  | nativity
  /-- Epiphany of the Lord (January 6). -/
  | epiphany
  /-- Ascension of the Lord. -/
  | ascension
  /-- Most Holy Body and Blood of Christ (Corpus Christi). -/
  | corpusChristi
  /-- Holy Mary, the Mother of God (January 1). -/
  | maryMotherOfGod
  /-- Immaculate Conception of the Blessed Virgin Mary (December 8). -/
  | immaculateConception
  /-- Assumption of the Blessed Virgin Mary (August 15). -/
  | assumption
  /-- Saint Joseph (March 19). -/
  | saintJoseph
  /-- Saints Peter and Paul, Apostles (June 29). -/
  | saintsPeterAndPaul
  /-- All Saints (November 1). -/
  | allSaints
  deriving DecidableEq, Repr, BEq

/-- Complete enumerated list of the 10 universal Holy Days of Obligation under
c. 1246 §1. -/
def allUniversalHolyDays : List UniversalHolyDay :=
  [ .nativity
  , .epiphany
  , .ascension
  , .corpusChristi
  , .maryMotherOfGod
  , .immaculateConception
  , .assumption
  , .saintJoseph
  , .saintsPeterAndPaul
  , .allSaints
  ]

theorem allUniversalHolyDays_count : allUniversalHolyDays.length = 10 := rfl

theorem allUniversalHolyDays_complete (d : UniversalHolyDay) :
    d ∈ allUniversalHolyDays := by
  cases d <;> simp [allUniversalHolyDays]

theorem allUniversalHolyDays_pairwise_distinct :
    allUniversalHolyDays.Pairwise (· ≠ ·) := by
  decide

/-- Obligatory feast days under cc. 1246–1247: Sundays (primordial holy day
of obligation by apostolic tradition) and the 10 universal Holy Days of
Obligation. -/
inductive ObligatoryFeastDay where
  | sunday
  | universalHolyDay (d : UniversalHolyDay)
  deriving DecidableEq, Repr, BEq

/-- **Canon 1246 §2**: A conference of bishops can suppress some of the
universal holy days of obligation or transfer them to a Sunday, ONLY with the
prior approval of the Apostolic See. Sunday itself can NEVER be suppressed. -/
def canSuppressOrTransferFeastDay (isConferenceOfBishops hasApostolicSeePriorApproval : Bool)
    (day : ObligatoryFeastDay) : Bool :=
  match day with
  | .sunday => false
  | .universalHolyDay _ => isConferenceOfBishops && hasApostolicSeePriorApproval

/-- **Canons 11, 1246 & 1247**: Obligation to participate in Mass and abstain
from works/affairs hindering divine worship and the joy/rest proper to the
Lord's Day on Sundays and unsuppressed Holy Days of Obligation. -/
def boundByFeastDayObligation (p : Person) (day : ObligatoryFeastDay)
    (suppressedWithHolySeeApproval : Bool) : Bool :=
  match day with
  | .sunday => p.boundByEcclesiasticalLaw
  | .universalHolyDay _ =>
    p.boundByEcclesiasticalLaw && !suppressedWithHolySeeApproval

/-- **Canon 1248 §1**: The precept of participating in Mass is satisfied by
assisting at a Mass celebrated anywhere in a Catholic rite either on the feast
day itself or in the evening of the preceding day. -/
def satisfiesMassPrecept (attendedMassInCatholicRite onDayOrPrecedingEvening : Bool) : Bool :=
  attendedMassInCatholicRite && onDayOrPrecedingEvening

theorem sunday_never_suppressible (c a : Bool) :
    canSuppressOrTransferFeastDay c a .sunday = false := rfl

theorem holyDay_suppression_requires_apostolicSee_approval (d : UniversalHolyDay)
    (c : Bool) :
    canSuppressOrTransferFeastDay c false (.universalHolyDay d) = false := by
  cases c <;> rfl

theorem vigil_mass_satisfies_precept :
    satisfiesMassPrecept true true = true := rfl

theorem non_catholic_not_bound_by_sunday_or_holyDay (p : Person)
    (day : ObligatoryFeastDay) (sup : Bool)
    (hnoncath : p.isCatholic = false) :
    boundByFeastDayObligation p day sup = false := by
  cases day <;> simp [boundByFeastDayObligation, Person.boundByEcclesiasticalLaw, hnoncath]

/-! ### Law of Abstinence & Fasting (cc. 1249–1253)

> **Canonical Age-Bound Note (c. 1252)**:
> Canon 1252 reads: *"Lege abstinentiae tenentur qui decimum quartum aetatis
> annum expleverint; lege vero ieiunii adstringuntur omnes aetate maiores usque
> ad annum inceptum sexagesimum."*
> - **Abstinence**: binds Catholics with use of reason who have completed their
>   14th year (`age ≥ 14`).
> - **Fasting**: binds Catholics with use of reason who have attained majority
>   (`age ≥ 18`, c. 97 §1) until the beginning of their 60th year. Following
>   the widely published pastoral/USCCB formulation ("ages 18 through 59
>   inclusive", ceasing at age 60), we formalize the fasting window as
>   `18 ≤ age ∧ age < 60` (noting in commentary that strict Latin ordinal
>   computation counts the 60th year as beginning on the 59th birthday, i.e.,
>   `age < 59`).
> - Because both laws are merely ecclesiastical (c. 11), non-Catholics and those
>   lacking the use of reason are bound by neither!
-/

/-- Liturgical day classification relevant to universal penance under
cc. 1250–1251. -/
inductive LiturgicalDay where
  /-- c. 1251: Ash Wednesday — both abstinence and fasting. -/
  | ashWednesday
  /-- c. 1251: Good Friday — both abstinence and fasting. -/
  | goodFriday
  /-- cc. 1250–1251: Ordinary Friday (not a solemnity and not Good Friday) —
  abstinence only. -/
  | ordinaryFriday
  /-- c. 1251: A Friday on which a solemnity falls — solemnity lifts Friday
  abstinence! -/
  | fridaySolemnity
  /-- c. 1250: Lenten weekday other than Ash Wednesday or Friday (penitential
  season, but neither universal abstinence nor universal fast under c. 1251). -/
  | lentenWeekday
  /-- Ordinary non-Friday, non-Lenten day. -/
  | ordinaryDay
  deriving DecidableEq, Repr, BEq

/-- **Canon 1250**: Universal penitential days and times are every Friday of
the whole year (unless superseded by a solemnity) and the season of Lent. -/
def isUniversalPenitentialDay : LiturgicalDay → Bool
  | .ashWednesday => true
  | .goodFriday => true
  | .ordinaryFriday => true
  | .lentenWeekday => true
  | .fridaySolemnity => false
  | .ordinaryDay => false

/-- **Canon 1251**: Universal abstinence is observed on all Fridays unless a
solemnity falls on Friday, as well as on Ash Wednesday and Good Friday. -/
def dayRequiresAbstinence : LiturgicalDay → Bool
  | .ashWednesday => true
  | .goodFriday => true
  | .ordinaryFriday => true
  | .fridaySolemnity => false
  | .lentenWeekday => false
  | .ordinaryDay => false

/-- **Canon 1251**: Universal fasting is observed on Ash Wednesday and Good
Friday. -/
def dayRequiresFasting : LiturgicalDay → Bool
  | .ashWednesday => true
  | .goodFriday => true
  | .ordinaryFriday => false
  | .fridaySolemnity => false
  | .lentenWeekday => false
  | .ordinaryDay => false

/-- **Canons 11 & 1252**: Whether a person is personally bound by the
ecclesiastical law of abstinence (Catholic + sufficient use of reason +
completed age 14, i.e., `age ≥ 14`). -/
def boundByAbstinenceLaw (p : Person) : Bool :=
  p.isCatholic && p.hasUseOfReason && decide (p.age ≥ 14)

/-- **Canons 11, 97 §1 & 1252**: Whether a person is personally bound by the
ecclesiastical law of fasting (Catholic + sufficient use of reason + majority
`age ≥ 18` up to age 60, i.e., `18 ≤ age ∧ age < 60`). -/
def boundByFastingLaw (p : Person) : Bool :=
  p.isCatholic && p.hasUseOfReason && decide (p.age ≥ 18) && decide (p.age < 60)

/-- Concrete obligation to abstain on a given liturgical day (cc. 11, 1251–1252). -/
def mustAbstainOn (p : Person) (d : LiturgicalDay) : Bool :=
  boundByAbstinenceLaw p && dayRequiresAbstinence d

/-- Concrete obligation to fast on a given liturgical day (cc. 11, 1251–1252). -/
def mustFastOn (p : Person) (d : LiturgicalDay) : Bool :=
  boundByFastingLaw p && dayRequiresFasting d

/-! ### Exact Boundary & Structural Theorems for Abstinence and Fasting (cc. 11, 97 §1, 1250–1252) -/

/-- Everyone bound by the law of abstinence is a fortiori bound by merely
ecclesiastical laws under c. 11 (`age ≥ 14` implies `age ≥ 7`). -/
theorem boundByAbstinenceLaw_implies_boundByEcclesiasticalLaw (p : Person)
    (h : boundByAbstinenceLaw p = true) :
    p.boundByEcclesiasticalLaw = true := by
  simp [boundByAbstinenceLaw] at h
  rcases h with ⟨⟨hcath, hreas⟩, hage⟩
  simp [Person.boundByEcclesiasticalLaw, hcath, hreas]
  omega

/-- Everyone bound by the law of fasting is also bound by the law of abstinence
(`18 ≤ age` implies `14 ≤ age`). -/
theorem boundByFastingLaw_implies_boundByAbstinenceLaw (p : Person)
    (h : boundByFastingLaw p = true) :
    boundByAbstinenceLaw p = true := by
  simp [boundByFastingLaw] at h
  rcases h with ⟨⟨⟨hcath, hreas⟩, hge18⟩, _⟩
  simp [boundByAbstinenceLaw, hcath, hreas]
  omega

/-- Everyone bound by the law of fasting has attained canonical majority under
c. 97 §1 (`age ≥ 18`). -/
theorem boundByFastingLaw_implies_isMajor (p : Person)
    (h : boundByFastingLaw p = true) :
    p.isMajor = true := by
  simp [boundByFastingLaw] at h
  simp [Person.isMajor, h.1.2]

/-- **Boundary 1 (Age 13 / under 14)**: A 13-year-old (and anyone under 14) is
bound by NEITHER abstinence NOR fasting (c. 1252). -/
theorem under_14_bound_by_neither (p : Person) (hage : p.age < 14) :
    boundByAbstinenceLaw p = false ∧ boundByFastingLaw p = false := by
  have h14 : ¬(p.age ≥ 14) := by omega
  have h18 : ¬(p.age ≥ 18) := by omega
  simp [boundByAbstinenceLaw, boundByFastingLaw, h14, h18]

theorem age_13_bound_by_neither (p : Person) (hage : p.age = 13) :
    boundByAbstinenceLaw p = false ∧ boundByFastingLaw p = false :=
  under_14_bound_by_neither p (by omega)

/-- **Boundary 2 (Ages 14–17)**: A Catholic with use of reason aged 14 through
17 is bound by abstinence ONLY, and NOT by fasting (c. 1252). -/
theorem age_14_to_17_bound_by_abstinence_only (p : Person)
    (hcath : p.isCatholic = true)
    (hreas : p.hasUseOfReason = true)
    (hlo : 14 ≤ p.age) (hhi : p.age < 18) :
    boundByAbstinenceLaw p = true ∧ boundByFastingLaw p = false := by
  have hnot18 : ¬(p.age ≥ 18) := by omega
  simp [boundByAbstinenceLaw, boundByFastingLaw, hcath, hreas, hlo, hnot18]

/-- **Boundary 3 (Ages 18–59)**: A Catholic with use of reason aged 18 through
59 is bound by BOTH abstinence AND fasting (c. 1252). -/
theorem age_18_to_59_bound_by_both (p : Person)
    (hcath : p.isCatholic = true)
    (hreas : p.hasUseOfReason = true)
    (hlo : 18 ≤ p.age) (hhi : p.age < 60) :
    boundByAbstinenceLaw p = true ∧ boundByFastingLaw p = true := by
  have h14 : 14 ≤ p.age := by omega
  simp [boundByAbstinenceLaw, boundByFastingLaw, hcath, hreas, h14, hlo, hhi]

/-- **Boundary 4 (Ages 60+)**: A Catholic with use of reason aged 60 or older
is bound by abstinence ONLY, and is exempt from fasting (c. 1252). -/
theorem age_60_and_over_bound_by_abstinence_only (p : Person)
    (hcath : p.isCatholic = true)
    (hreas : p.hasUseOfReason = true)
    (h60 : p.age ≥ 60) :
    boundByAbstinenceLaw p = true ∧ boundByFastingLaw p = false := by
  have h14 : 14 ≤ p.age := by omega
  have hnot60 : ¬(p.age < 60) := by omega
  simp [boundByAbstinenceLaw, boundByFastingLaw, hcath, hreas, h14, hnot60]

/-- **Complete 4-Tier Age Partition (c. 1252)**: Every Catholic with use of
reason falls into one of four exact penance obligation regimes by age:
`< 14` (neither), `14..17` (abstinence only), `18..59` (both), `≥ 60`
(abstinence only). -/
theorem exact_age_partition_for_rational_catholic (p : Person)
    (hcath : p.isCatholic = true) (hreas : p.hasUseOfReason = true) :
    (p.age < 14 ∧ boundByAbstinenceLaw p = false ∧ boundByFastingLaw p = false) ∨
    (14 ≤ p.age ∧ p.age < 18 ∧ boundByAbstinenceLaw p = true ∧ boundByFastingLaw p = false) ∨
    (18 ≤ p.age ∧ p.age < 60 ∧ boundByAbstinenceLaw p = true ∧ boundByFastingLaw p = true) ∨
    (60 ≤ p.age ∧ boundByAbstinenceLaw p = true ∧ boundByFastingLaw p = false) := by
  by_cases h14 : p.age < 14
  · left
    exact ⟨h14, under_14_bound_by_neither p h14⟩
  · by_cases h18 : p.age < 18
    · right; left
      exact ⟨by omega, h18, age_14_to_17_bound_by_abstinence_only p hcath hreas (by omega) h18⟩
    · by_cases h60 : p.age < 60
      · right; right; left
        exact ⟨by omega, h60, age_18_to_59_bound_by_both p hcath hreas (by omega) h60⟩
      · right; right; right
        exact ⟨by omega, age_60_and_over_bound_by_abstinence_only p hcath hreas (by omega)⟩

/-- **Canon 1251 (Solemnity Override)**: A solemnity falling on Friday lifts
the obligation of Friday abstinence (and carries no fasting obligation). -/
theorem solemnity_on_friday_lifts_abstinence (p : Person) :
    mustAbstainOn p .fridaySolemnity = false ∧
    mustFastOn p .fridaySolemnity = false := by
  simp [mustAbstainOn, mustFastOn, dayRequiresAbstinence, dayRequiresFasting]

/-- **Canon 1251**: An ordinary Friday binds eligible Catholics to abstinence
only, not fasting. -/
theorem ordinary_friday_abstinence_only (p : Person)
    (habst : boundByAbstinenceLaw p = true) :
    mustAbstainOn p .ordinaryFriday = true ∧
    mustFastOn p .ordinaryFriday = false := by
  simp [mustAbstainOn, mustFastOn, habst, dayRequiresAbstinence, dayRequiresFasting]

/-- **Canons 1251–1252**: Ash Wednesday binds Catholics subject to fasting
(ages 18–59) to BOTH abstinence AND fasting. -/
theorem ashWednesday_binds_both (p : Person)
    (hfast : boundByFastingLaw p = true) :
    mustAbstainOn p .ashWednesday = true ∧
    mustFastOn p .ashWednesday = true := by
  have habst := boundByFastingLaw_implies_boundByAbstinenceLaw p hfast
  simp [mustAbstainOn, mustFastOn, habst, hfast, dayRequiresAbstinence, dayRequiresFasting]

/-- **Canons 1251–1252**: Good Friday binds Catholics subject to fasting
(ages 18–59) to BOTH abstinence AND fasting. -/
theorem goodFriday_binds_both (p : Person)
    (hfast : boundByFastingLaw p = true) :
    mustAbstainOn p .goodFriday = true ∧
    mustFastOn p .goodFriday = true := by
  have habst := boundByFastingLaw_implies_boundByAbstinenceLaw p hfast
  simp [mustAbstainOn, mustFastOn, habst, hfast, dayRequiresAbstinence, dayRequiresFasting]

/-- **Canon 11 Scope**: Non-Catholics (unbaptized or baptized non-Catholics)
are bound by NEITHER the ecclesiastical law of abstinence NOR fasting on ANY
liturgical day. -/
theorem non_catholic_bound_by_neither (p : Person) (d : LiturgicalDay)
    (hnoncath : p.isCatholic = false) :
    boundByAbstinenceLaw p = false ∧
    boundByFastingLaw p = false ∧
    mustAbstainOn p d = false ∧
    mustFastOn p d = false := by
  simp [boundByAbstinenceLaw, boundByFastingLaw, mustAbstainOn, mustFastOn, hnoncath]

/-- **Canon 11 Scope**: Persons lacking sufficient use of reason are bound by
neither abstinence nor fasting on any liturgical day. -/
theorem lacking_use_of_reason_bound_by_neither (p : Person) (d : LiturgicalDay)
    (hnoreas : p.hasUseOfReason = false) :
    boundByAbstinenceLaw p = false ∧
    boundByFastingLaw p = false ∧
    mustAbstainOn p d = false ∧
    mustFastOn p d = false := by
  simp [boundByAbstinenceLaw, boundByFastingLaw, mustAbstainOn, mustFastOn, hnoreas]

/-! ## Section 6: The Liturgy of the Hours (cc. 1173–1175, 276 §2 n. 3°) -/

/-- Distinction between transitional deacons (aspiring to the priesthood) and
permanent deacons for the Liturgy of the Hours under c. 276 §2 n. 3°. -/
inductive DiaconateKind where
  | transitional
  | permanent
  deriving DecidableEq, Repr, BEq

/-- Canonical obligation tier for celebrating the Liturgy of the Hours under
cc. 276 §2 n. 3° and 1174 §§1–2. -/
inductive LiturgyOfHoursObligation where
  /-- Full daily Liturgy of the Hours (bishops, priests, transitional deacons). -/
  | fullDailyHours
  /-- Part of the Liturgy of the Hours determined by the Conference of Bishops
  (permanent deacons, c. 276 §2 n. 3°). -/
  | conferenceDeterminedPart
  /-- Bound according to the constitutions of an institute of consecrated life
  or society of apostolic life (c. 1174 §1). -/
  | perInstituteConstitutions
  /-- Earnestly invited, not bound by canonical obligation (other lay faithful,
  c. 1174 §2). -/
  | earnestlyInvitedNotBound
  deriving DecidableEq, Repr, BEq

/-- Subject profile evaluated for the Liturgy of the Hours under cc. 1174 and
276 §2 n. 3°. -/
structure HoursSubject where
  person : Person
  /-- Relevant when `person.clericalState = .deacon` (defaults to transitional
  if `none`). -/
  diaconateKind : Option DiaconateKind
  /-- Member of an institute of consecrated life or society of apostolic life
  whose constitutions oblige celebration of the Hours (c. 1174 §1). -/
  boundByInstituteConstitutions : Bool
  deriving DecidableEq, Repr, BEq

/-- **Canons 276 §2 n. 3° & 1174 §§1–2**: Determines a person's canonical
obligation regarding the Liturgy of the Hours. -/
def liturgyOfHoursObligation (s : HoursSubject) : LiturgyOfHoursObligation :=
  match s.person.clericalState with
  | .bishop => .fullDailyHours
  | .priest => .fullDailyHours
  | .deacon =>
    match s.diaconateKind with
    | some .permanent => .conferenceDeterminedPart
    | _ => .fullDailyHours
  | .lay =>
    if s.boundByInstituteConstitutions then
      .perInstituteConstitutions
    else
      .earnestlyInvitedNotBound

theorem priests_and_bishops_obliged_to_full_hours (s : HoursSubject)
    (h : s.person.clericalState = .priest ∨ s.person.clericalState = .bishop) :
    liturgyOfHoursObligation s = .fullDailyHours := by
  rcases h with h | h <;> simp [liturgyOfHoursObligation, h]

theorem transitional_deacons_obliged_to_full_hours (s : HoursSubject)
    (hd : s.person.clericalState = .deacon)
    (ht : s.diaconateKind = some .transitional) :
    liturgyOfHoursObligation s = .fullDailyHours := by
  simp [liturgyOfHoursObligation, hd, ht]

theorem permanent_deacons_obliged_to_conference_part_not_full (s : HoursSubject)
    (hd : s.person.clericalState = .deacon)
    (hp : s.diaconateKind = some .permanent) :
    liturgyOfHoursObligation s = .conferenceDeterminedPart ∧
    liturgyOfHoursObligation s ≠ .fullDailyHours := by
  simp [liturgyOfHoursObligation, hd, hp]

theorem consecrated_lay_bound_by_constitutions (s : HoursSubject)
    (hlay : s.person.clericalState = .lay)
    (hinst : s.boundByInstituteConstitutions = true) :
    liturgyOfHoursObligation s = .perInstituteConstitutions := by
  simp [liturgyOfHoursObligation, hlay, hinst]

theorem ordinary_lay_faithful_invited_not_bound (s : HoursSubject)
    (hlay : s.person.clericalState = .lay)
    (hno : s.boundByInstituteConstitutions = false) :
    liturgyOfHoursObligation s = .earnestlyInvitedNotBound := by
  simp [liturgyOfHoursObligation, hlay, hno]

/-! ## Section 7: Churches, Oratories, Private Chapels, Shrines, Altars & Cemeteries (cc. 1214–1243) -/

/-! ### Churches, Oratories & Private Chapels (cc. 1214–1215, 1223–1228) -/

/-- Canonical classification of sacred buildings for divine worship under
cc. 1214, 1223, 1226–1227. -/
inductive WorshipPlaceKind where
  /-- c. 1214: Church — sacred building to which all the faithful have the
  right of entry for the public exercise of divine worship. -/
  | church
  /-- c. 1223: Oratory — designated by permission of the Ordinary for a
  community or group of the faithful; others may enter with superior consent. -/
  | oratory
  /-- c. 1226: Private chapel — designated by permission of the Local Ordinary
  for the benefit of one or more physical persons. -/
  | privateChapel
  /-- c. 1227: Private chapel established by a Bishop for himself, enjoying the
  same rights as an oratory. -/
  | episcopalPrivateChapel
  deriving DecidableEq, Repr, BEq

/-- **Canon 1214**: Only a church gives ALL the Christian faithful a right of
entry for the public exercise of divine worship. -/
def allFaithfulHaveRightOfEntry : WorshipPlaceKind → Bool
  | .church => true
  | .oratory => false
  | .privateChapel => false
  | .episcopalPrivateChapel => false

theorem all_faithful_right_of_entry_iff_church (k : WorshipPlaceKind) :
    allFaithfulHaveRightOfEntry k = true ↔ k = .church := by
  cases k <;> simp [allFaithfulHaveRightOfEntry]

/-- Proposal to construct a new church evaluated under c. 1215 §§1–3. -/
structure ChurchBuildingProposal where
  /-- c. 1215 §1: Must be the Diocesan Bishop (or higher). -/
  consentingAuthority : AuthorityLevel
  /-- c. 1215 §1: Express consent given in writing. -/
  expressWrittenConsent : Bool
  /-- c. 1215 §2: Presbyteral council has been heard. -/
  heardPresbyteralCouncil : Bool
  /-- c. 1215 §2: Rectors of neighboring churches have been heard. -/
  heardNeighboringRectors : Bool
  /-- c. 1215 §2: Bishop judges the new church can serve the good of souls. -/
  servesGoodOfSouls : Bool
  /-- c. 1215 §2: Necessary means for building and worship will not be lacking. -/
  necessaryMeansAvailable : Bool
  /-- c. 1215 §3: Even if a religious institute has bishop's consent to erect a
  new house, specific permission for building a church in a determined place is
  still required (captured by `expressWrittenConsent`). -/
  religiousInstituteHasHouseConsent : Bool
  deriving DecidableEq, Repr, BEq

/-- **Canon 1215 §§1–3**: No church may be built without the express written
consent of the Diocesan Bishop, given after hearing the presbyteral council and
neighboring rectors and verifying the good of souls and necessary means. -/
def canBuildChurchLicitly (p : ChurchBuildingProposal) : Bool :=
  p.consentingAuthority.atLeast .diocesanBishop &&
  p.expressWrittenConsent &&
  p.heardPresbyteralCouncil &&
  p.heardNeighboringRectors &&
  p.servesGoodOfSouls &&
  p.necessaryMeansAvailable

theorem building_church_requires_express_written_bishop_consent
    (p : ChurchBuildingProposal)
    (h : canBuildChurchLicitly p = true) :
    p.consentingAuthority.atLeast .diocesanBishop = true ∧
    p.expressWrittenConsent = true ∧
    p.heardPresbyteralCouncil = true ∧
    p.heardNeighboringRectors = true := by
  simp [canBuildChurchLicitly] at h
  exact ⟨h.1.1.1.1.1, h.1.1.1.1.2, h.1.1.1.2, h.1.1.2⟩

theorem religious_house_consent_alone_cannot_authorize_building_church
    (p : ChurchBuildingProposal)
    (hhouse : p.religiousInstituteHasHouseConsent = true)
    (hno : p.expressWrittenConsent = false) :
    canBuildChurchLicitly p = false := by
  have _ := hhouse
  simp [canBuildChurchLicitly, hno]

/-- Establishment of an oratory evaluated under cc. 1223–1224. -/
structure OratoryEstablishment where
  /-- c. 1223: Designated for a community or group of the faithful. -/
  forCommunityOrGroup : Bool
  /-- c. 1223: Permission of the Ordinary (Local Ordinary or competent higher
  Ordinary). -/
  grantingAuthority : AuthorityLevel
  hasOrdinaryPermission : Bool
  /-- c. 1224 §1: Ordinary personally or through another first visited the place
  and found it properly prepared. -/
  previouslyVisitedAndProperlyPrepared : Bool
  deriving DecidableEq, Repr, BEq

/-- **Canons 1223–1224 §1**: Establishing an oratory requires a community/group
beneficiary, prior visitation finding the place properly prepared, and the
Ordinary's permission. -/
def canEstablishOratoryLicitly (o : OratoryEstablishment) : Bool :=
  o.forCommunityOrGroup &&
  o.grantingAuthority.isLocalOrdinaryOrHigher &&
  o.hasOrdinaryPermission &&
  o.previouslyVisitedAndProperlyPrepared

theorem oratory_requires_prior_visitation (o : OratoryEstablishment)
    (hno : o.previouslyVisitedAndProperlyPrepared = false) :
    canEstablishOratoryLicitly o = false := by
  simp [canEstablishOratoryLicitly, hno]

/-- Celebration of Mass or sacred functions in a private chapel under
cc. 1226–1228. -/
structure PrivateChapelMassContext where
  /-- c. 1226: Designated for one or more physical individuals. -/
  forIndividuals : Bool
  /-- c. 1227: Private chapel established by a Bishop for himself (enjoys the
  rights of an oratory). -/
  isBishopsOwnPrivateChapel : Bool
  /-- c. 1226: Permission of Local Ordinary to establish the private chapel. -/
  hasEstablishmentPermissionFromLocalOrdinary : Bool
  /-- c. 1228: Explicit permission of the Local Ordinary required for Mass or
  other sacred celebrations in any non-episcopal private chapel. -/
  hasLocalOrdinaryPermissionForMass : Bool
  deriving DecidableEq, Repr, BEq

/-- **Canons 1226–1228**: Mass may be celebrated licitly in a private chapel
either if it is a Bishop's own private chapel (c. 1227, enjoying oratory rights)
or if the Local Ordinary has granted both establishment permission (c. 1226)
and explicit permission for Mass/sacred celebrations (c. 1228). -/
def canCelebrateMassInPrivateChapelLicitly (c : PrivateChapelMassContext) : Bool :=
  c.isBishopsOwnPrivateChapel ||
    (c.forIndividuals &&
     c.hasEstablishmentPermissionFromLocalOrdinary &&
     c.hasLocalOrdinaryPermissionForMass)

theorem privateChapel_mass_requires_explicit_localOrdinary_permission
    (c : PrivateChapelMassContext)
    (hnotbp : c.isBishopsOwnPrivateChapel = false)
    (hnomass : c.hasLocalOrdinaryPermissionForMass = false) :
    canCelebrateMassInPrivateChapelLicitly c = false := by
  simp [canCelebrateMassInPrivateChapelLicitly, hnotbp, hnomass]

theorem bishops_own_privateChapel_enjoys_oratory_rights_for_mass
    (c : PrivateChapelMassContext)
    (hbp : c.isBishopsOwnPrivateChapel = true) :
    canCelebrateMassInPrivateChapelLicitly c = true := by
  simp [canCelebrateMassInPrivateChapelLicitly, hbp]

/-! ### Shrines (cc. 1230–1234) -/

/-- Jurisdictional tier of a Catholic shrine (cc. 1230–1232). -/
inductive ShrineTier where
  | diocesan
  | national
  | international
  deriving DecidableEq, Repr, BEq

/-- Competent approving authority for shrine designation and statutes under
cc. 1230–1232 §1. -/
inductive ShrineApprovingAuthority where
  | localOrdinary
  | episcopalConference
  | holySee
  deriving DecidableEq, Repr, BEq

/-- **Canons 1230–1232 §1**: Maps each shrine tier to the sole authority
competent to approve its title and statutes (Local Ordinary for diocesan,
Conference of Bishops for national, Holy See for international). -/
def requiredShrineApprover : ShrineTier → ShrineApprovingAuthority
  | .diocesan => .localOrdinary
  | .national => .episcopalConference
  | .international => .holySee

/-- Shrine designation request evaluated under cc. 1230–1232. -/
structure ShrineDesignation where
  tier : ShrineTier
  approver : ShrineApprovingAuthority
  /-- c. 1230: Numerous faithful make pilgrimage for a special reason of piety. -/
  isPilgrimageSiteForPiety : Bool
  /-- c. 1232 §1: Statutes approved by the competent authority. -/
  statutesApproved : Bool
  deriving DecidableEq, Repr, BEq

/-- Evaluates whether a shrine title and status are canonically approved under
cc. 1230–1232. -/
def isCanonicallyApprovedShrine (s : ShrineDesignation) : Bool :=
  s.isPilgrimageSiteForPiety &&
  s.statutesApproved &&
  decide (s.approver = requiredShrineApprover s.tier)

theorem shrine_approvers_exact :
    requiredShrineApprover .diocesan = .localOrdinary ∧
    requiredShrineApprover .national = .episcopalConference ∧
    requiredShrineApprover .international = .holySee := by
  decide

theorem international_shrine_requires_holySee_approval (s : ShrineDesignation)
    (ht : s.tier = .international)
    (happ : isCanonicallyApprovedShrine s = true) :
    s.approver = .holySee := by
  simp [isCanonicallyApprovedShrine, ht, requiredShrineApprover] at happ
  exact happ.2

theorem episcopalConference_cannot_approve_international_shrine
    (s : ShrineDesignation)
    (ht : s.tier = .international)
    (ha : s.approver = .episcopalConference) :
    isCanonicallyApprovedShrine s = false := by
  simp [isCanonicallyApprovedShrine, ht, ha, requiredShrineApprover]

theorem localOrdinary_cannot_approve_national_shrine (s : ShrineDesignation)
    (ht : s.tier = .national)
    (ha : s.approver = .localOrdinary) :
    isCanonicallyApprovedShrine s = false := by
  simp [isCanonicallyApprovedShrine, ht, ha, requiredShrineApprover]

/-! ### Altars (cc. 1235–1239) -/

/-- Fixed (attached to floor) vs. movable altar (c. 1235 §1). -/
inductive AltarKind where
  | fixed
  | movable
  deriving DecidableEq, Repr, BEq

/-- Table material of an altar evaluated under c. 1236 §§1–2. -/
inductive AltarTableMaterial where
  /-- c. 1236 §1: Single natural stone (traditional standard for fixed altars). -/
  | singleNaturalStone
  /-- c. 1236 §1: Other worthy and solid material approved by the Conference of
  Bishops. -/
  | conferenceApprovedSolidMaterial
  /-- c. 1236 §2: Other solid material suitable for liturgical use (permitted
  for movable altars, not fixed altars without conference approval). -/
  | otherSolidLiturgicalMaterial
  /-- Unsuitable / non-solid material. -/
  | unsuitableMaterial
  deriving DecidableEq, Repr, BEq

/-- Liturgical dedication or blessing status of an altar (c. 1237 §1). -/
inductive AltarRiteStatus where
  | unblessed
  | blessed
  | dedicated
  deriving DecidableEq, Repr, BEq

/-- **Canon 1236 §§1–2**: Evaluates whether an altar's table material conforms
to universal law. -/
def isValidAltarMaterial (k : AltarKind) (m : AltarTableMaterial) : Bool :=
  match k with
  | .fixed =>
    decide (m = .singleNaturalStone ∨ m = .conferenceApprovedSolidMaterial)
  | .movable =>
    decide (m ≠ .unsuitableMaterial)

/-- **Canon 1237 §1**: Fixed altars must be dedicated; movable altars must be
either dedicated or blessed. -/
def hasRequiredAltarRite (k : AltarKind) (r : AltarRiteStatus) : Bool :=
  match k with
  | .fixed => decide (r = .dedicated)
  | .movable => decide (r = .dedicated ∨ r = .blessed)

/-- Complete canonical status of an altar evaluated under cc. 1235–1239. -/
structure AltarState where
  kind : AltarKind
  material : AltarTableMaterial
  riteStatus : AltarRiteStatus
  /-- c. 1211: Whether the surrounding church was desecrated/violated (does NOT
  remove the altar's own dedication or blessing). -/
  churchDesecrated : Bool
  /-- c. 1238 §2: Whether the surrounding church or sacred place was turned over
  to profane/secular use (does NOT remove the altar's dedication or blessing!). -/
  churchTurnedToProfaneUse : Bool
  /-- cc. 1212, 1238 §1: Whether the altar ITSELF was destroyed in great part or
  permanently turned over to profane use. -/
  altarItselfDestroyedOrProfaned : Bool
  /-- c. 1239 §2: Whether a corpse is buried beneath the altar (renders Mass
  celebration at that altar illicit!). -/
  corpseBuriedBeneathAltar : Bool
  /-- c. 1239 §1: Whether the altar is being put to secular usage (forbidden). -/
  usedForSecularUsage : Bool
  deriving DecidableEq, Repr, BEq

/-- **Canon 1238 §§1–2**: An altar retains its dedication or blessing iff it
received the required rite (c. 1237 §1) and has NOT itself suffered destruction
or permanent profane conversion under c. 1212. Neither desecration nor secular
relegation of the surrounding church removes an altar's dedication or blessing
(c. 1238 §2)! -/
def altarRetainsDedicationOrBlessing (a : AltarState) : Bool :=
  hasRequiredAltarRite a.kind a.riteStatus &&
  !a.altarItselfDestroyedOrProfaned

/-- **Canons 1235–1239**: Evaluates whether celebrating Mass at an altar is
canonically licit with respect to altar law (valid material, intact dedication/
blessing, no corpse buried beneath it, and reserved strictly for divine worship). -/
def canCelebrateMassAtAltarLicitly (a : AltarState) : Bool :=
  isValidAltarMaterial a.kind a.material &&
  altarRetainsDedicationOrBlessing a &&
  !a.corpseBuriedBeneathAltar &&
  !a.usedForSecularUsage

theorem fixed_altar_requires_dedication_not_mere_blessing :
    hasRequiredAltarRite .fixed .dedicated = true ∧
    hasRequiredAltarRite .fixed .blessed = false := by
  decide

theorem movable_altar_may_be_blessed_or_dedicated :
    hasRequiredAltarRite .movable .blessed = true ∧
    hasRequiredAltarRite .movable .dedicated = true ∧
    hasRequiredAltarRite .movable .unblessed = false := by
  decide

theorem fixed_altar_rejects_unapproved_other_material :
    isValidAltarMaterial .fixed .singleNaturalStone = true ∧
    isValidAltarMaterial .fixed .conferenceApprovedSolidMaterial = true ∧
    isValidAltarMaterial .fixed .otherSolidLiturgicalMaterial = false := by
  decide

/-- **Canon 1238 §2**: Desecration OR relegation of the church to secular/profane
use does NOT remove the dedication or blessing of fixed or movable altars! -/
theorem church_desecration_or_profane_use_does_not_remove_altar_dedication
    (a : AltarState) (d p : Bool) :
    altarRetainsDedicationOrBlessing
      { a with churchDesecrated := d, churchTurnedToProfaneUse := p } =
    altarRetainsDedicationOrBlessing a := rfl

/-- **Canon 1238 §1 & c. 1212**: Destruction or permanent profane conversion of
the altar itself DOES strip its dedication or blessing. -/
theorem altar_itself_destroyed_loses_dedication (a : AltarState)
    (h : a.altarItselfDestroyedOrProfaned = true) :
    altarRetainsDedicationOrBlessing a = false ∧
    canCelebrateMassAtAltarLicitly a = false := by
  simp [altarRetainsDedicationOrBlessing, canCelebrateMassAtAltarLicitly, h]

/-- **Canon 1239 §2**: No corpse may be buried beneath an altar; otherwise it is
NOT licit to celebrate Mass at that altar. -/
theorem corpse_beneath_altar_renders_mass_illicit (a : AltarState)
    (hcorpse : a.corpseBuriedBeneathAltar = true) :
    canCelebrateMassAtAltarLicitly a = false := by
  simp [canCelebrateMassAtAltarLicitly, hcorpse]

/-- **Canon 1239 §1**: An altar is reserved for divine worship alone, excluding
any secular usage. -/
theorem secular_use_of_altar_renders_mass_illicit (a : AltarState)
    (hsec : a.usedForSecularUsage = true) :
    canCelebrateMassAtAltarLicitly a = false := by
  simp [canCelebrateMassAtAltarLicitly, hsec]

/-! ### Cemeteries & Prohibition of Burial Inside Churches (cc. 1240–1243) -/

/-- Categories of burial places regulated under cc. 1240–1242. -/
inductive BurialLocation where
  /-- cc. 1240 §1, 1241 §1: Church, parish, or religious-institute cemetery. -/
  | churchOrParishCemetery
  /-- c. 1240 §1: Duly blessed area reserved for the faithful in a public cemetery. -/
  | blessedAreaInPublicCemetery
  /-- c. 1240 §2: Individually blessed grave when a Church cemetery/area is
  unavailable. -/
  | individuallyBlessedGrave
  /-- Unblessed public grave lacking individual blessing. -/
  | unblessedPublicGrave
  /-- c. 1242: Burial inside a church building. -/
  | insideChurch
  deriving DecidableEq, Repr, BEq

/-- Ecclesial dignity of the deceased relevant to the c. 1242 exception for
burial inside churches. -/
inductive DeceasedChurchBurialRank where
  | romanPontiff
  | cardinal
  | diocesanBishop
  | retiredDiocesanBishop
  | auxiliaryBishop
  | priestOrDeacon
  | layFaithful
  deriving DecidableEq, Repr, BEq

/-- Request for burial inside a church evaluated under c. 1242. -/
structure ChurchBurialRequest where
  rank : DeceasedChurchBurialRank
  /-- c. 1242: Whether the church is the diocesan bishop's own proper church
  (*in propria Ecclesia*). -/
  inOwnProperChurch : Bool
  deriving DecidableEq, Repr, BEq

/-- **Canon 1242**: Bodies are NOT to be buried in churches, EXCEPT the Roman
Pontiff, Cardinals, or Diocesan Bishops (even retired) in their own proper
churches. -/
def isPermittedChurchBurial (r : ChurchBurialRequest) : Bool :=
  match r.rank with
  | .romanPontiff => true
  | .cardinal => true
  | .diocesanBishop => r.inOwnProperChurch
  | .retiredDiocesanBishop => r.inOwnProperChurch
  | .auxiliaryBishop => false
  | .priestOrDeacon => false
  | .layFaithful => false

/-- **Canons 1240–1242**: Evaluates whether a proposed burial place satisfies
ecclesiastical cemetery and church-burial law. -/
def isLawfulCatholicBurialLocation (loc : BurialLocation)
    (churchReq : ChurchBurialRequest) : Bool :=
  match loc with
  | .churchOrParishCemetery => true
  | .blessedAreaInPublicCemetery => true
  | .individuallyBlessedGrave => true
  | .unblessedPublicGrave => false
  | .insideChurch => isPermittedChurchBurial churchReq

theorem pope_and_cardinals_may_be_buried_in_church (own : Bool) :
    isPermittedChurchBurial ⟨.romanPontiff, own⟩ = true ∧
    isPermittedChurchBurial ⟨.cardinal, own⟩ = true := by
  cases own <;> decide

theorem diocesan_bishop_even_retired_church_burial_iff_own_church
    (r : ChurchBurialRequest)
    (hb : r.rank = .diocesanBishop ∨ r.rank = .retiredDiocesanBishop) :
    isPermittedChurchBurial r = true ↔ r.inOwnProperChurch = true := by
  rcases hb with h | h <;> simp [isPermittedChurchBurial, h]

theorem non_exempt_ranks_never_buried_in_church (r : ChurchBurialRequest)
    (hr : r.rank = .auxiliaryBishop ∨ r.rank = .priestOrDeacon ∨ r.rank = .layFaithful) :
    isPermittedChurchBurial r = false ∧
    isLawfulCatholicBurialLocation .insideChurch r = false := by
  rcases hr with h | h | h <;>
    simp [isPermittedChurchBurial, isLawfulCatholicBurialLocation, h]

theorem canonical_cemetery_and_blessed_graves_lawful (r : ChurchBurialRequest) :
    isLawfulCatholicBurialLocation .churchOrParishCemetery r = true ∧
    isLawfulCatholicBurialLocation .blessedAreaInPublicCemetery r = true ∧
    isLawfulCatholicBurialLocation .individuallyBlessedGrave r = true ∧
    isLawfulCatholicBurialLocation .unblessedPublicGrave r = false := by
  simp [isLawfulCatholicBurialLocation]

end CanonLaw.SacredTimesAndPlaces
