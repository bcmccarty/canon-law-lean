import CanonLaw.Basic

/-!
# Book III: The Teaching Function of the Church (`CanonLaw.TeachingOffice`)

Machine-checked Lean 4 formalization of Book III of the 1983 Code of Canon Law
(*Codex Iuris Canonici*, cc. 747–833), incorporating Pope St. John Paul II's
1998 Apostolic Letter *Motu Proprio* ***Ad Tuendam Fidem*** (which added
c. 750 §2 and amended pre-2021 c. 1371) together with the corresponding penal
distinctions under the 2021 revised Book VI (*Pascite Gregem Dei*, cc. 1364 §1,
1365 [pre-2021 c. 1371 n. 1°]).

## Key Formalized Norms & Theorems
- **Freedom of Conscience in Embracing the Faith** (c. 748 §2): No one may ever
  be coerced to embrace the Catholic faith against their conscience.
- **4-Tier Magisterial Assent Ladder & Infallibility** (cc. 749–754):
  1. `divineAndCatholicFaith` (c. 750 §1 — divinely revealed dogmas defined by
     the Pope *ex cathedra* c. 749 §1, an Ecumenical Council c. 749 §2, or the
     ordinary and universal magisterium).
  2. `definitiveHolding` (c. 750 §2 *Ad Tuendam Fidem* — truths definitively
     proposed to safeguard and expound the deposit of faith, *definitive tenenda*).
  3. `religiousSubmission` (c. 752 — authentic non-definitive magisterium of the
     Supreme Pontiff or College of Bishops).
  4. `episcopalAuthenticSubmission` (c. 753 — authentic teaching of bishops in
     communion with the head and members of the College).
  - **Manifest Infallibility Presumption** (c. 749 §3): No doctrine is understood
    as infallibly defined unless this is manifestly established.
- **Doctrinal Deviations** (cc. 751, 750 §2, 1364 §1, 2021 c. 1365 [pre-2021 c. 1371 n. 1°]):
  - Formal separation of **Heresy**, **Apostasy**, and **Schism** (all requiring
    prior baptism under c. 751 and incurring *latae sententiae* excommunication
    under c. 1364 §1) from **rejection of c. 750 §2 *definitive tenenda***
    (opposed to Catholic doctrine and punished *ferendae sententiae* under
    2021 Book VI c. 1365 [pre-2021 c. 1371 n. 1°] — **not** heresy!).
- **Preaching & Strict Homily Reservation** (cc. 762–767):
  - Laypersons may be permitted to preach in a church or oratory in specified
    circumstances (c. 766), **but the homily is strictly reserved to a priest or
    deacon** (c. 767 §1) — lay preaching of a homily is always illicit.
- **Catholic Higher Education, Publishing & Profession of Faith** (cc. 807–833):
  - Consent of competent authority required for the title "Catholic" university
    (c. 808); *mandatum* required to teach theological disciplines in higher
    education (c. 812).
  - Prior ecclesiastical approval (*imprimatur* / attestation / permission) for
    Sacred Scripture editions and vernacular translations (c. 825), liturgical
    books and prayer books (c. 826), and catechisms and school textbooks (c. 827).
  - Profession of Faith requirement across all eight canonical categories of
    c. 833 nn. 1°–8° (diocesan bishops, pastors, seminary rectors, theology
    professors, etc.).
- **Missionary Activity & Catechumenate** (cc. 781–792, 748 §2): Supreme
  direction reserved to the Roman Pontiff and College of Bishops (c. 782 §1);
  catechumenate admission prerequisites and absolute bar against coerced
  conversion (cc. 748 §2, 788).
- **Catholic Education & Schools** (cc. 793–806): Parents' primary right and
  duty in education (c. 793); consent of competent ecclesiastical authority for
  the title "Catholic school" (c. 803 §3); Local Ordinary approval/removal of
  religion teachers for faith or morals (c. 805); Diocesan Bishop's visitation
  and directives over Catholic schools including religious-run schools while
  respecting internal management autonomy (c. 806).
- **Social Communications, Censors, *Nihil Obstat* / *Imprimatur* & Religious
  Authors** (cc. 822–832): Mandatory vs. recommended approval tiers
  (cc. 825–827), censor qualifications, impartiality, and written *nihil obstat*
  supporting Local Ordinary *imprimatur* (cc. 824, 830), hostile periodical
  restrictions (c. 831 §1), and major superior permission for religious
  publishing on religion or morals (c. 832).
-/

namespace CanonLaw.TeachingOffice

open CanonLaw

/-! ## Section 1: Freedom of Conscience in Embracing the Faith (cc. 747–748) -/

/-- Evaluation of an evangelization or conversion act under c. 748 §2: it is never
lawful for anyone to coerce others to embrace the Catholic faith against their
conscience. -/
structure FaithProposalAct where
  coercesAgainstConscience : Bool
  respectsHumanDignity : Bool
  deriving DecidableEq, Repr, BEq

/-- Under c. 748 §2, proposing the faith is licit only when free from coercion
against conscience and respectful of human dignity. -/
def isLicitFaithProposal (a : FaithProposalAct) : Bool :=
  !a.coercesAgainstConscience && a.respectsHumanDignity

theorem coercion_to_faith_always_illicit (a : FaithProposalAct)
    (h : a.coercesAgainstConscience = true) :
    isLicitFaithProposal a = false := by
  simp [isLicitFaithProposal, h]

/-! ## Section 2: The 4-Tier Magisterial Assent Ladder (cc. 749–754) -/

/-- The four tiers of magisterial assent in Book III (cc. 749–753, including
the 1998 *Ad Tuendam Fidem* insertion of c. 750 §2). -/
inductive AssentLevel where
  /-- c. 750 §1: Assent of *divine and Catholic faith* (*fides divina et catholica*)
  to truths contained in the Word of God and proposed as divinely revealed. -/
  | divineAndCatholicFaith
  /-- c. 750 §2 (*Ad Tuendam Fidem*): Firm acceptance and retention (*definitive
  tenenda*) of truths definitively proposed as necessary to safeguard reverently
  and expound faithfully the deposit of faith. -/
  | definitiveHolding
  /-- c. 752: Religious submission of intellect and will (*religiosum intellectus
  et voluntatis obsequium*) to authentic non-definitive teaching of the Roman
  Pontiff or College of Bishops. -/
  | religiousSubmission
  /-- c. 753: Religious submission of mind (*religioso animi obsequio*) to the
  authentic teaching of bishops in communion with the Pope and College for the
  faithful entrusted to their care. -/
  | episcopalAuthenticSubmission
  deriving DecidableEq, Repr, BEq

namespace AssentLevel

/-- Numeric binding strength of each tier of magisterial assent (`1` to `4`). -/
def strength : AssentLevel → Nat
  | .episcopalAuthenticSubmission => 1
  | .religiousSubmission => 2
  | .definitiveHolding => 3
  | .divineAndCatholicFaith => 4

instance : LE AssentLevel where
  le a b := a.strength ≤ b.strength

instance : LT AssentLevel where
  lt a b := a.strength < b.strength

instance (a b : AssentLevel) : Decidable (a ≤ b) :=
  inferInstanceAs (Decidable (a.strength ≤ b.strength))

instance (a b : AssentLevel) : Decidable (a < b) :=
  inferInstanceAs (Decidable (a.strength < b.strength))

/-- Returns `true` iff the teaching is proposed definitively (c. 750 §§1–2). -/
def isDefinitive : AssentLevel → Bool
  | .divineAndCatholicFaith => true
  | .definitiveHolding => true
  | .religiousSubmission => false
  | .episcopalAuthenticSubmission => false

/-- Returns `true` iff the teaching requires the theological assent of divine and
Catholic faith (c. 750 §1), whose obstinate denial after baptism constitutes
heresy (c. 751). -/
def requiresDivineAndCatholicFaith : AssentLevel → Bool
  | .divineAndCatholicFaith => true
  | .definitiveHolding => false
  | .religiousSubmission => false
  | .episcopalAuthenticSubmission => false

theorem strict_ladder_order :
    AssentLevel.episcopalAuthenticSubmission < AssentLevel.religiousSubmission ∧
    AssentLevel.religiousSubmission < AssentLevel.definitiveHolding ∧
    AssentLevel.definitiveHolding < AssentLevel.divineAndCatholicFaith := by
  decide

theorem requiresDivineFaith_implies_isDefinitive (l : AssentLevel) :
    l.requiresDivineAndCatholicFaith = true → l.isDefinitive = true := by
  cases l <;> simp [requiresDivineAndCatholicFaith, isDefinitive]

theorem definitiveHolding_definitive_but_not_divineFaith :
    AssentLevel.definitiveHolding.isDefinitive = true ∧
    AssentLevel.definitiveHolding.requiresDivineAndCatholicFaith = false := by
  decide

end AssentLevel

/-- Subject exercising teaching authority in the Church (cc. 749, 750, 752, 753). -/
inductive MagisterialSource where
  /-- Roman Pontiff speaking *ex cathedra* as supreme pastor and teacher (c. 749 §1). -/
  | papalExCathedra
  /-- College of Bishops gathered in an Ecumenical Council (c. 749 §2). -/
  | ecumenicalCouncil
  /-- College of Bishops dispersed throughout the world in communion with the Pope
  and one another (ordinary and universal magisterium; cc. 749 §2, 750 §1). -/
  | ordinaryUniversalMagisterium
  /-- Roman Pontiff exercising authentic non-definitive magisterium (c. 752). -/
  | papalAuthenticNonDefinitive
  /-- College of Bishops exercising authentic non-definitive magisterium (c. 752). -/
  | collegialAuthenticNonDefinitive
  /-- Individual bishops, episcopal conferences, or particular councils teaching
  in communion with the Pope and College (c. 753). -/
  | diocesanOrParticularBishops
  /-- Bishop teaching outside communion with the head and members of the College
  (excluded from authentic magisterium by c. 753). -/
  | bishopOutOfCommunion
  deriving DecidableEq, Repr, BEq

namespace MagisterialSource

/-- Returns `true` iff this subject is capable of exercising infallible
magisterium under c. 749 §§1–2 (Supreme Pontiff or College of Bishops). -/
def canExerciseInfallibility : MagisterialSource → Bool
  | .papalExCathedra => true
  | .ecumenicalCouncil => true
  | .ordinaryUniversalMagisterium => true
  | .papalAuthenticNonDefinitive => false
  | .collegialAuthenticNonDefinitive => false
  | .diocesanOrParticularBishops => false
  | .bishopOutOfCommunion => false

/-- Returns `true` iff this source belongs to the supreme magisterium (Pope or
College of Bishops; cc. 749, 752). -/
def isSupremeMagisterium : MagisterialSource → Bool
  | .papalExCathedra => true
  | .ecumenicalCouncil => true
  | .ordinaryUniversalMagisterium => true
  | .papalAuthenticNonDefinitive => true
  | .collegialAuthenticNonDefinitive => true
  | .diocesanOrParticularBishops => false
  | .bishopOutOfCommunion => false

end MagisterialSource

/-- A doctrinal pronouncement evaluated under cc. 749–753. -/
structure MagisterialPronouncement where
  source : MagisterialSource
  /-- Only doctrines concerning faith or morals fall within magisterial
  infallibility and authentic doctrinal assent (cc. 749 §§1–2, 750, 752). -/
  concernsFaithOrMorals : Bool
  /-- Proposed as divinely revealed in Scripture or Tradition (c. 750 §1). -/
  proposedAsDivinelyRevealed : Bool
  /-- Proposed by a definitive act as to be held definitively (cc. 749 §§1–2, 750 §2). -/
  definitivelyProposed : Bool
  /-- **c. 749 §3**: No doctrine is understood as defined infallibly unless this
  is manifestly established (*nisi id manifesto constiterit*). -/
  manifestlyEstablishedAsInfallible : Bool
  /-- Communion with the head and members of the College of Bishops (cc. 749 §2, 753). -/
  inCommunionWithCollege : Bool
  /-- For c. 753, whether the recipient belongs to the faithful entrusted to the
  teaching bishop(s)' care. -/
  forFaithfulInCare : Bool
  deriving DecidableEq, Repr, BEq

/-- Evaluates whether a pronouncement is infallibly defined under c. 749 §§1–3.
Requires:
1. Subject capable of infallibility (Pope *ex cathedra* c. 749 §1, or College of
   Bishops in Ecumenical Council or dispersed in communion c. 749 §2);
2. Subject matter of faith or morals;
3. Definitive act (`definitivelyProposed = true`);
4. **Manifestly established** as infallibly defined (`manifestlyEstablishedAsInfallible = true`,
   c. 749 §3). -/
def isInfalliblyDefined (m : MagisterialPronouncement) : Bool :=
  m.concernsFaithOrMorals &&
  m.definitivelyProposed &&
  m.manifestlyEstablishedAsInfallible &&
  match m.source with
  | .papalExCathedra => true
  | .ecumenicalCouncil => m.inCommunionWithCollege
  | .ordinaryUniversalMagisterium => m.inCommunionWithCollege
  | _ => false

/-- Computes the canonical tier of assent required for a pronouncement under
cc. 749–753 (returns `none` when outside faith/morals, out of communion, or
outside episcopal jurisdiction). -/
def requiredAssent (m : MagisterialPronouncement) : Option AssentLevel :=
  if !m.concernsFaithOrMorals then
    none
  else if isInfalliblyDefined m then
    if m.proposedAsDivinelyRevealed then
      some .divineAndCatholicFaith
    else
      some .definitiveHolding
  else
    match m.source with
    | .papalExCathedra | .papalAuthenticNonDefinitive =>
      some .religiousSubmission
    | .ecumenicalCouncil | .ordinaryUniversalMagisterium | .collegialAuthenticNonDefinitive =>
      if m.inCommunionWithCollege then some .religiousSubmission else none
    | .diocesanOrParticularBishops =>
      if m.inCommunionWithCollege && m.forFaithfulInCare then
        some .episcopalAuthenticSubmission
      else
        none
    | .bishopOutOfCommunion => none

/-- **Canon 749 §3 (Manifest Infallibility Presumption)**: No doctrine is
understood as infallibly defined unless this is manifestly established. -/
theorem not_infalliblyDefined_unless_manifest (m : MagisterialPronouncement)
    (h : m.manifestlyEstablishedAsInfallible = false) :
    isInfalliblyDefined m = false := by
  simp [isInfalliblyDefined, h]

/-- **Canon 749 §3**: Without manifest establishment of infallibility, neither
c. 750 §1 *divine and Catholic faith* nor c. 750 §2 *definitive holding* is
canonically triggered. -/
theorem not_definitive_assent_unless_manifest (m : MagisterialPronouncement)
    (h : m.manifestlyEstablishedAsInfallible = false) :
    requiredAssent m ≠ some .divineAndCatholicFaith ∧
    requiredAssent m ≠ some .definitiveHolding := by
  have hinf : isInfalliblyDefined m = false := not_infalliblyDefined_unless_manifest m h
  unfold requiredAssent
  rw [hinf]
  cases m.concernsFaithOrMorals <;> cases m.source <;>
    cases m.inCommunionWithCollege <;> cases m.forFaithfulInCare <;> simp

/-- **Canons 749 §1 & 750 §1**: A papal *ex cathedra* definition on faith or
morals that is manifestly established and proposed as divinely revealed requires
the assent of divine and Catholic faith. -/
theorem papalExCathedra_revealed_requires_divineAndCatholicFaith
    (m : MagisterialPronouncement)
    (hsrc : m.source = .papalExCathedra)
    (hfm : m.concernsFaithOrMorals = true)
    (hdef : m.definitivelyProposed = true)
    (hman : m.manifestlyEstablishedAsInfallible = true)
    (hrev : m.proposedAsDivinelyRevealed = true) :
    requiredAssent m = some .divineAndCatholicFaith := by
  simp [requiredAssent, isInfalliblyDefined, hsrc, hfm, hdef, hman, hrev]

/-- **Canons 749 §3 & 752**: A papal teaching on faith or morals whose
infallible definition is NOT manifestly established falls under c. 752
religious submission of intellect and will rather than c. 750 dogma. -/
theorem papal_without_manifest_infallibility_is_religiousSubmission
    (m : MagisterialPronouncement)
    (hsrc : m.source = .papalExCathedra)
    (hfm : m.concernsFaithOrMorals = true)
    (hman : m.manifestlyEstablishedAsInfallible = false) :
    requiredAssent m = some .religiousSubmission := by
  simp [requiredAssent, isInfalliblyDefined, hsrc, hfm, hman]

/-- **Canons 749 §2 & 750 §2 (*Ad Tuendam Fidem*)**: A truth on faith or morals
manifestly defined definitively by an Ecumenical Council in communion with the
Pope, though not framed as formally revealed, requires firm acceptance and
retention (`definitiveHolding`). -/
theorem ecumenicalCouncil_definitive_truth_requires_definitiveHolding
    (m : MagisterialPronouncement)
    (hsrc : m.source = .ecumenicalCouncil)
    (hfm : m.concernsFaithOrMorals = true)
    (hdef : m.definitivelyProposed = true)
    (hman : m.manifestlyEstablishedAsInfallible = true)
    (hcom : m.inCommunionWithCollege = true)
    (hrev : m.proposedAsDivinelyRevealed = false) :
    requiredAssent m = some .definitiveHolding := by
  simp [requiredAssent, isInfalliblyDefined, hsrc, hfm, hdef, hman, hcom, hrev]

/-- **Canon 752**: Authentic non-definitive papal teaching on faith or morals
requires religious submission of intellect and will, never infallible faith assent. -/
theorem papal_nonDefinitive_requires_religiousSubmission
    (m : MagisterialPronouncement)
    (hsrc : m.source = .papalAuthenticNonDefinitive)
    (hfm : m.concernsFaithOrMorals = true) :
    requiredAssent m = some .religiousSubmission := by
  simp [requiredAssent, isInfalliblyDefined, hsrc, hfm]

/-- **Canon 753**: Individual bishops, episcopal conferences, and particular
councils do not possess infallibility on their own (`isInfalliblyDefined = false`). -/
theorem particularBishops_never_infallible (m : MagisterialPronouncement)
    (hsrc : m.source = .diocesanOrParticularBishops) :
    isInfalliblyDefined m = false := by
  simp [isInfalliblyDefined, hsrc]

/-- **Canon 753**: Authentic teaching of particular bishops in communion with
the Pope and College binds the faithful in their care with episcopal religious
submission of mind. -/
theorem particularBishops_in_communion_requires_episcopalSubmission
    (m : MagisterialPronouncement)
    (hsrc : m.source = .diocesanOrParticularBishops)
    (hfm : m.concernsFaithOrMorals = true)
    (hcom : m.inCommunionWithCollege = true)
    (hcare : m.forFaithfulInCare = true) :
    requiredAssent m = some .episcopalAuthenticSubmission := by
  simp [requiredAssent, isInfalliblyDefined, hsrc, hfm, hcom, hcare]

/-- **Canon 753**: A bishop teaching out of communion with the head and members
of the College exercises no authentic magisterium binding the faithful. -/
theorem bishopOutOfCommunion_no_authentic_magisterium (m : MagisterialPronouncement)
    (hsrc : m.source = .bishopOutOfCommunion) :
    requiredAssent m = none := by
  cases hfm : m.concernsFaithOrMorals <;> simp [requiredAssent, isInfalliblyDefined, hsrc, hfm]

/-- **Canons 749–753**: Matters outside faith and morals do not engage
magisterial infallibility or canonical doctrinal assent. -/
theorem outside_faith_and_morals_no_assent (m : MagisterialPronouncement)
    (hfm : m.concernsFaithOrMorals = false) :
    isInfalliblyDefined m = false ∧ requiredAssent m = none := by
  simp [isInfalliblyDefined, requiredAssent, hfm]

/-- **Canon 754**: All Christ's faithful who are bound by ecclesiastical law are
obliged to observe constitutions and decrees issued by legitimate ecclesiastical
authority to propose doctrine and proscribe erroneous opinions. -/
def boundByDoctrinalConstitution (p : Person) (issuedByLegitimateAuthority : Bool) : Bool :=
  p.boundByEcclesiasticalLaw && issuedByLegitimateAuthority

theorem boundByDoctrinalConstitution_requires_catholic (p : Person) (hAuth : Bool)
    (h : boundByDoctrinalConstitution p hAuth = true) :
    p.isCatholic = true := by
  simp [boundByDoctrinalConstitution, Person.boundByEcclesiasticalLaw] at h
  exact h.1.1.1

/-! ## Section 3: Doctrinal Deviations — Heresy, Apostasy, Schism & *Definitive Tenenda* (cc. 751, 750 §2, 1364 §1, 2021 c. 1365 [pre-2021 c. 1371 n. 1°]) -/

/-- Canonical classification of doctrinal deviations under c. 751, c. 750 §2
(*Ad Tuendam Fidem*), and 2021 revised Book VI (cc. 1364 §1, 1365 [pre-2021
c. 1371 n. 1°]). -/
inductive DoctrinalDeviation where
  | none
  /-- c. 751: Total repudiation of the Christian faith after baptism. -/
  | apostasy
  /-- c. 751: Obstinate denial or obstinate doubt, after reception of baptism,
  of a truth to be believed by divine and Catholic faith (c. 750 §1). -/
  | heresy
  /-- c. 751: Refusal of submission to the Supreme Pontiff or of communion with
  the members of the Church subject to him. -/
  | schism
  /-- c. 750 §2 & 2021 Book VI c. 1365 (pre-2021 c. 1371 n. 1°): Obstinate
  rejection of a definitively proposed truth (*definitive tenenda*); opposed to
  Catholic doctrine and punishable *ferendae sententiae* after warning, **not**
  heresy. -/
  | contraryToCatholicDoctrine
  /-- cc. 752–753 & 2021 Book VI c. 1365 (pre-2021 c. 1371 n. 1°): Obstinate
  dissent from authentic non-definitive magisterium; not heresy and not subject
  to *latae sententiae* excommunication. -/
  | dissentFromNonDefinitiveTeaching
  deriving DecidableEq, Repr, BEq

/-- A person's doctrinal posture evaluated under cc. 750–753 and c. 751. -/
structure DoctrinalAct where
  actor : Person
  /-- Total repudiation of the Christian faith (c. 751 apostasy). -/
  totalRepudiationOfChristianFaith : Bool
  /-- Refusal of submission to the Supreme Pontiff or communion with members
  subject to him (c. 751 schism). -/
  refusesSubmissionOrCommunion : Bool
  /-- The assent tier of the specific doctrine denied or doubted, if any. -/
  rejectedAssentLevel : Option AssentLevel
  /-- Obstinacy / pertinacity (*pertinax*): required by c. 751 for heresy and
  2021 c. 1365 (pre-2021 c. 1371 n. 1°) for penal rejection of c. 750 §2 / c. 752
  doctrine. -/
  isObstinate : Bool
  deriving DecidableEq, Repr, BEq

/-- Classifies a doctrinal act under c. 751 and c. 750 §2. Because c. 751
explicitly presupposes prior baptism (*post baptismum susceptum*), an unbaptized
person commits none of these canonical delicts. -/
def classifyDoctrinalDeviation (a : DoctrinalAct) : DoctrinalDeviation :=
  if !a.actor.isBaptized then
    .none
  else if a.totalRepudiationOfChristianFaith then
    .apostasy
  else if a.isObstinate && a.rejectedAssentLevel = some .divineAndCatholicFaith then
    .heresy
  else if a.refusesSubmissionOrCommunion then
    .schism
  else if a.isObstinate && a.rejectedAssentLevel = some .definitiveHolding then
    .contraryToCatholicDoctrine
  else if a.isObstinate &&
          (a.rejectedAssentLevel = some .religiousSubmission ||
           a.rejectedAssentLevel = some .episcopalAuthenticSubmission) then
    .dissentFromNonDefinitiveTeaching
  else
    .none

/-- Penal consequence tier linking Book III (cc. 750–752) to 2021 revised Book VI:
- Apostasy, heresy, and schism (c. 751) incur *latae sententiae* excommunication
  (c. 1364 §1).
- Rejection of c. 750 §2 *definitive tenenda* or c. 752 teaching incurs a
  *ferendae sententiae* censure/deprivation after warning (2021 c. 1365,
  pre-2021 c. 1371 n. 1°), NOT *latae sententiae* excommunication. -/
def incursLataeSententiaeExcommunication : DoctrinalDeviation → Bool
  | .apostasy => true
  | .heresy => true
  | .schism => true
  | .contraryToCatholicDoctrine => false
  | .dissentFromNonDefinitiveTeaching => false
  | .none => false

/-- **Canon 751 (*post baptismum*)**: An unbaptized person cannot commit
canonical heresy, apostasy, or schism. -/
theorem unbaptized_no_canonical_doctrinal_deviation (a : DoctrinalAct)
    (hunbap : a.actor.isBaptized = false) :
    classifyDoctrinalDeviation a = .none := by
  simp [classifyDoctrinalDeviation, hunbap]

/-- **Canon 751**: Non-obstinate doubt or error regarding a c. 750 §1 dogma
(without apostasy or schism) does NOT constitute formal heresy. -/
theorem non_obstinate_doubt_not_heresy (a : DoctrinalAct)
    (hobs : a.isObstinate = false) :
    classifyDoctrinalDeviation a ≠ .heresy := by
  unfold classifyDoctrinalDeviation
  cases a.actor.isBaptized <;> cases a.totalRepudiationOfChristianFaith <;>
    cases a.refusesSubmissionOrCommunion <;> simp [hobs]

/-- **Canons 750 §1 & 751**: A baptized person's obstinate denial or doubt of a
truth of divine and Catholic faith (without total apostasy) is heresy. -/
theorem obstinate_denial_of_dogma_is_heresy (a : DoctrinalAct)
    (hbap : a.actor.isBaptized = true)
    (hnoap : a.totalRepudiationOfChristianFaith = false)
    (hlvl : a.rejectedAssentLevel = some .divineAndCatholicFaith)
    (hobs : a.isObstinate = true) :
    classifyDoctrinalDeviation a = .heresy := by
  simp [classifyDoctrinalDeviation, hbap, hnoap, hlvl, hobs]

/-- **Canons 750 §2 (*Ad Tuendam Fidem*), 751 & 2021 Book VI c. 1365 (pre-2021
c. 1371 n. 1°)**: Obstinate rejection of a c. 750 §2 *definitive tenenda* truth
(absent apostasy or schism) renders a person opposed to Catholic doctrine
(`contraryToCatholicDoctrine`) — it is **NOT heresy** and does **NOT** incur
*latae sententiae* excommunication! -/
theorem rejection_of_definitiveHolding_is_contrary_not_heresy (a : DoctrinalAct)
    (hbap : a.actor.isBaptized = true)
    (hnoap : a.totalRepudiationOfChristianFaith = false)
    (hnosch : a.refusesSubmissionOrCommunion = false)
    (hlvl : a.rejectedAssentLevel = some .definitiveHolding)
    (hobs : a.isObstinate = true) :
    classifyDoctrinalDeviation a = .contraryToCatholicDoctrine ∧
    classifyDoctrinalDeviation a ≠ .heresy ∧
    incursLataeSententiaeExcommunication (classifyDoctrinalDeviation a) = false := by
  simp [classifyDoctrinalDeviation, incursLataeSententiaeExcommunication,
    hbap, hnoap, hnosch, hlvl, hobs]

/-- **Canon 751**: Total repudiation of the Christian faith by a baptized person
is apostasy. -/
theorem total_repudiation_is_apostasy (a : DoctrinalAct)
    (hbap : a.actor.isBaptized = true)
    (hap : a.totalRepudiationOfChristianFaith = true) :
    classifyDoctrinalDeviation a = .apostasy := by
  simp [classifyDoctrinalDeviation, hbap, hap]

/-- **Canon 751**: Refusal of submission to the Supreme Pontiff or communion
with members subject to him (without apostasy or heresy) is schism. -/
theorem refusal_of_papal_submission_is_schism (a : DoctrinalAct)
    (hbap : a.actor.isBaptized = true)
    (hnoap : a.totalRepudiationOfChristianFaith = false)
    (hnoher : ¬(a.rejectedAssentLevel = some .divineAndCatholicFaith ∧ a.isObstinate = true))
    (hsch : a.refusesSubmissionOrCommunion = true) :
    classifyDoctrinalDeviation a = .schism := by
  have hcond : ¬(a.isObstinate = true ∧ a.rejectedAssentLevel = some .divineAndCatholicFaith) :=
    fun ⟨ho, hr⟩ => hnoher ⟨hr, ho⟩
  simp [classifyDoctrinalDeviation, hbap, hnoap, hcond, hsch]

/-- **Canons 751, 1364 §1 & 2021 c. 1365 (pre-2021 c. 1371 n. 1°)**: Only the
three c. 751 delicts (apostasy, heresy, schism) incur *latae sententiae*
excommunication; rejection of c. 750 §2 or c. 752/753 teachings does not. -/
theorem latae_sententiae_iff_c751_delict (d : DoctrinalDeviation) :
    incursLataeSententiaeExcommunication d = true ↔
      (d = .apostasy ∨ d = .heresy ∨ d = .schism) := by
  cases d <;> simp [incursLataeSententiaeExcommunication]

/-! ## Section 4: Preaching & Strict Homily Reservation (cc. 762–767) -/

/-- Category of preaching act under cc. 763–767. -/
inductive PreachingKind where
  /-- c. 767 §1: The homily, an integral part of the liturgy itself, strictly
  reserved to a priest or deacon (including a bishop). -/
  | homily
  /-- c. 766: Non-homily preaching in a church or oratory. -/
  | nonHomilyInChurchOrOratory
  /-- Preaching/speaking outside a church or oratory (not restricted by c. 766/767). -/
  | outsideChurchOrOratory
  deriving DecidableEq, Repr, BEq

/-- Context for evaluating the liceity of a preaching act under cc. 763–767. -/
structure PreachingAct where
  preacher : Person
  kind : PreachingKind
  /-- c. 764: At least presumed consent of the rector of the church. -/
  rectorConsents : Bool
  /-- cc. 763–764: Whether the competent ordinary has restricted or revoked the
  faculty (or for a bishop, whether the local bishop expressly forbade it). -/
  facultyRestrictedOrRevoked : Bool
  /-- c. 765: Whether preaching takes place to religious in their own church/oratory. -/
  inReligiousChurch : Bool
  /-- c. 765: Permission of the competent superior for religious churches/oratories. -/
  religiousSuperiorPermits : Bool
  /-- c. 766: Necessity in certain circumstances or advantage in particular cases. -/
  necessityOrAdvantage : Bool
  /-- c. 766: Compliance with the prescripts of the conference of bishops. -/
  episcopalConferenceNormsMet : Bool
  deriving DecidableEq, Repr, BEq

/-- Evaluates whether a preaching act is canonically licit under cc. 763–767.
- **Homily (c. 767 §1)**: Strictly reserved to a sacred minister (bishop, priest,
  or deacon — `preacher.isCleric = true`). Never licit for a layperson!
- **Bishops (c. 763)**: Have the right to preach everywhere unless the diocesan
  bishop expressly forbids it in particular cases.
- **Priests & Deacons (cc. 764–765)**: Have the faculty to preach everywhere with
  at least presumed consent of the rector (and superior's permission in religious
  churches), unless restricted or revoked by the competent ordinary.
- **Laypersons in a church/oratory (c. 766)**: Permitted for non-homily preaching
  when necessity or advantage warrants it, in accordance with episcopal conference
  norms and with rector/superior consent. -/
def canPreachLicitly (a : PreachingAct) : Bool :=
  if a.preacher.underExcommunication || a.preacher.suspended then
    false
  else
    match a.kind with
    | .homily =>
      match a.preacher.clericalState with
      | .lay => false
      | .bishop => !a.facultyRestrictedOrRevoked
      | .priest | .deacon =>
        !a.facultyRestrictedOrRevoked &&
        a.rectorConsents &&
        (!a.inReligiousChurch || a.religiousSuperiorPermits)
    | .nonHomilyInChurchOrOratory =>
      match a.preacher.clericalState with
      | .lay =>
        a.necessityOrAdvantage &&
        a.episcopalConferenceNormsMet &&
        a.rectorConsents &&
        (!a.inReligiousChurch || a.religiousSuperiorPermits)
      | .bishop => !a.facultyRestrictedOrRevoked
      | .priest | .deacon =>
        !a.facultyRestrictedOrRevoked &&
        a.rectorConsents &&
        (!a.inReligiousChurch || a.religiousSuperiorPermits)
    | .outsideChurchOrOratory => true

/-- **Canon 767 §1 (Absolute Lay Homily Bar)**: Lay preaching of a homily is
ALWAYS illicit, regardless of necessity, episcopal conference norms, or rector
consent. -/
theorem layperson_homily_always_illicit (a : PreachingAct)
    (hlay : a.preacher.clericalState = .lay)
    (hhom : a.kind = .homily) :
    canPreachLicitly a = false := by
  unfold canPreachLicitly
  cases a.preacher.underExcommunication <;> cases a.preacher.suspended <;>
    simp [hlay, hhom]

/-- **Canon 767 §1**: Any licit homily must be preached by an ordained cleric
(deacon, priest, or bishop). -/
theorem licit_homily_requires_cleric (a : PreachingAct)
    (hhom : a.kind = .homily)
    (hlicit : canPreachLicitly a = true) :
    a.preacher.isCleric = true := by
  unfold canPreachLicitly at hlicit
  cases hcs : a.preacher.clericalState with
  | lay =>
    cases h1 : a.preacher.underExcommunication <;>
      cases h2 : a.preacher.suspended <;>
      simp [hhom, hcs, h1, h2] at hlicit
  | deacon => simp [Person.isCleric, ClericalState.isCleric, hcs]
  | priest => simp [Person.isCleric, ClericalState.isCleric, hcs]
  | bishop => simp [Person.isCleric, ClericalState.isCleric, hcs]

/-- **Canon 766**: A layperson who is not censured CAN licitly preach a
non-homily sermon in a church or oratory when necessity/advantage, episcopal
conference norms, and rector/superior consent are satisfied. -/
theorem layperson_can_preach_nonHomily_under_c766 (a : PreachingAct)
    (hlay : a.preacher.clericalState = .lay)
    (hkind : a.kind = .nonHomilyInChurchOrOratory)
    (hnoex : a.preacher.underExcommunication = false)
    (hnosusp : a.preacher.suspended = false)
    (hnec : a.necessityOrAdvantage = true)
    (hconf : a.episcopalConferenceNormsMet = true)
    (hrec : a.rectorConsents = true)
    (hrel : a.inReligiousChurch = false) :
    canPreachLicitly a = true := by
  simp [canPreachLicitly, hlay, hkind, hnoex, hnosusp, hnec, hconf, hrec, hrel]

/-- **Canons 764 & 767 §1**: A non-censured priest or deacon with unrevoked
faculty and rector consent (outside a religious church) can licitly preach a
homily. -/
theorem priest_or_deacon_can_preach_homily (a : PreachingAct)
    (hord : a.preacher.clericalState = .priest ∨ a.preacher.clericalState = .deacon)
    (hhom : a.kind = .homily)
    (hnoex : a.preacher.underExcommunication = false)
    (hnosusp : a.preacher.suspended = false)
    (hfac : a.facultyRestrictedOrRevoked = false)
    (hrec : a.rectorConsents = true)
    (hrel : a.inReligiousChurch = false) :
    canPreachLicitly a = true := by
  rcases hord with h | h <;>
    simp [canPreachLicitly, h, hhom, hnoex, hnosusp, hfac, hrec, hrel]

/-- **Canon 764**: Revocation or restriction of preaching faculty bars a priest
or deacon from licitly preaching in a church or oratory (homily or otherwise). -/
theorem revoked_faculty_bars_priest_homily (a : PreachingAct)
    (hord : a.preacher.clericalState = .priest ∨ a.preacher.clericalState = .deacon)
    (hhom : a.kind = .homily)
    (hrev : a.facultyRestrictedOrRevoked = true) :
    canPreachLicitly a = false := by
  rcases hord with h | h <;>
    cases h1 : a.preacher.underExcommunication <;>
    cases h2 : a.preacher.suspended <;>
    simp [canPreachLicitly, h, hhom, hrev, h1, h2]

/-- **Canon 767 §2**: A homily is mandatory at all Masses celebrated with a
congregation on Sundays and holy days of obligation and cannot be omitted
without a grave cause. -/
def homilyMandatoryAtMass (isSundayOrHolyDay hasCongregation hasGraveCauseToOmit : Bool) : Bool :=
  isSundayOrHolyDay && hasCongregation && !hasGraveCauseToOmit

theorem sunday_congregation_mass_requires_homily_without_grave_cause :
    homilyMandatoryAtMass true true false = true := rfl

theorem grave_cause_excuses_sunday_homily :
    homilyMandatoryAtMass true true true = false := rfl

/-! ## Section 5: Catholic Universities, *Mandatum*, Publishing & Profession of Faith (cc. 807–833) -/

/-- **Canon 808**: No university, even if it is in fact Catholic, may bear the
title or name of "Catholic university" without the consent of competent
ecclesiastical authority. -/
def mayBearCatholicUniversityTitle
    (_isInFactCatholic : Bool) (hasCompetentAuthorityConsent : Bool) : Bool :=
  hasCompetentAuthorityConsent

theorem de_facto_catholic_university_still_needs_consent :
    mayBearCatholicUniversityTitle true false = false := rfl

/-- Teaching appointment in higher education evaluated under c. 812. -/
structure HigherEdTeachingPosition where
  teacher : Person
  inHigherEducationInstitute : Bool
  teachesTheologicalDiscipline : Bool
  /-- **c. 812**: Mandate (*mandatum*) from competent ecclesiastical authority. -/
  hasMandatum : Bool
  deriving DecidableEq, Repr, BEq

/-- **Canon 812**: Those who teach theological disciplines in any institute of
higher studies whatsoever must have a *mandatum* from competent ecclesiastical
authority. -/
def satisfiesCanon812Mandatum (pos : HigherEdTeachingPosition) : Bool :=
  !(pos.inHigherEducationInstitute && pos.teachesTheologicalDiscipline) || pos.hasMandatum

theorem theology_professor_requires_mandatum (pos : HigherEdTeachingPosition)
    (hhi : pos.inHigherEducationInstitute = true)
    (htheo : pos.teachesTheologicalDiscipline = true)
    (hsat : satisfiesCanon812Mandatum pos = true) :
    pos.hasMandatum = true := by
  simp [satisfiesCanon812Mandatum, hhi, htheo] at hsat
  exact hsat

theorem theology_professor_without_mandatum_violates_c812 (pos : HigherEdTeachingPosition)
    (hhi : pos.inHigherEducationInstitute = true)
    (htheo : pos.teachesTheologicalDiscipline = true)
    (hno : pos.hasMandatum = false) :
    satisfiesCanon812Mandatum pos = false := by
  simp [satisfiesCanon812Mandatum, hhi, htheo, hno]

theorem non_theology_professor_does_not_require_mandatum (pos : HigherEdTeachingPosition)
    (hnot : pos.teachesTheologicalDiscipline = false) :
    satisfiesCanon812Mandatum pos = true := by
  simp [satisfiesCanon812Mandatum, hnot]

/-! ### Prior Ecclesiastical Approval of Books (*Imprimatur* / Approval, cc. 825–827) -/

/-- Category of publication regulated under cc. 825–827. -/
inductive PublicationCategory where
  /-- c. 825 §1: Editions of books of Sacred Scripture. -/
  | sacredScriptureEdition
  /-- c. 825 §1: Vernacular translations of Sacred Scripture (require approval
  AND necessary and sufficient annotations). -/
  | sacredScriptureVernacularTranslation
  /-- c. 826 §§1–2: Republications or vernacular translations of liturgical books
  (require local ordinary attestation of conformity to the approved edition). -/
  | liturgicalBookReprint
  /-- c. 826 §3: Books of prayers for public or private use of the faithful. -/
  | prayerBook
  /-- c. 827 §1: Catechisms and other writings pertaining to catechetical
  instruction (or their translations). -/
  | catechismOrCatecheticalText
  /-- c. 827 §2: Books on Scripture, theology, canon law, church history, or
  religious/moral disciplines used as school textbooks. -/
  | schoolReligiousTextbook
  /-- c. 827 §3: General books on Scripture, theology, or morals not used as
  textbooks (submission recommended, not mandatory for prior approval). -/
  | generalTheologicalWork
  deriving DecidableEq, Repr, BEq

/-- Ecclesiastical authority granting prior approval/permission under cc. 825–827. -/
inductive PublicationApprovalAuthority where
  | none
  | localOrdinary
  | episcopalConference
  | apostolicSee
  deriving DecidableEq, Repr, BEq

/-- A publication evaluated for prior ecclesiastical approval under cc. 825–827. -/
structure PublicationSubmission where
  category : PublicationCategory
  approvalAuthority : PublicationApprovalAuthority
  /-- c. 825 §1: Necessary and sufficient explanatory annotations for vernacular
  Scripture translations. -/
  hasRequiredAnnotations : Bool
  /-- c. 826 §2: Verified conformity with the officially approved liturgical edition. -/
  conformsToApprovedEdition : Bool
  deriving DecidableEq, Repr, BEq

/-- Evaluates whether a publication satisfies the prior ecclesiastical approval
requirements (*imprimatur* / attestation / permission) of cc. 825–827. -/
def isLicitPublication (s : PublicationSubmission) : Bool :=
  match s.category with
  | .sacredScriptureEdition =>
    decide (s.approvalAuthority = .apostolicSee ∨ s.approvalAuthority = .episcopalConference)
  | .sacredScriptureVernacularTranslation =>
    decide (s.approvalAuthority = .apostolicSee ∨ s.approvalAuthority = .episcopalConference) &&
    s.hasRequiredAnnotations
  | .liturgicalBookReprint =>
    decide (s.approvalAuthority ≠ .none) && s.conformsToApprovedEdition
  | .prayerBook =>
    decide (s.approvalAuthority ≠ .none)
  | .catechismOrCatecheticalText =>
    decide (s.approvalAuthority ≠ .none)
  | .schoolReligiousTextbook =>
    decide (s.approvalAuthority ≠ .none)
  | .generalTheologicalWork =>
    true

/-- **Canon 825 §1**: Books of Sacred Scripture require approval of the
Apostolic See or the Conference of Bishops; local ordinary approval alone does
not suffice. -/
theorem scripture_localOrdinary_approval_insufficient (s : PublicationSubmission)
    (hcat : s.category = .sacredScriptureEdition ∨
            s.category = .sacredScriptureVernacularTranslation)
    (hauth : s.approvalAuthority = .localOrdinary) :
    isLicitPublication s = false := by
  rcases hcat with h | h <;> simp [isLicitPublication, h, hauth]

/-- **Canon 825 §1**: Vernacular translations of Sacred Scripture require BOTH
Apostolic See / Episcopal Conference approval AND necessary and sufficient
annotations. -/
theorem scripture_translation_requires_annotations (s : PublicationSubmission)
    (hcat : s.category = .sacredScriptureVernacularTranslation)
    (hno : s.hasRequiredAnnotations = false) :
    isLicitPublication s = false := by
  simp [isLicitPublication, hcat, hno]

/-- **Canon 826 §2**: Reprints or translations of liturgical books require both
ecclesiastical attestation and conformity with the approved edition. -/
theorem liturgical_reprint_requires_attestation_and_conformity (s : PublicationSubmission)
    (hcat : s.category = .liturgicalBookReprint)
    (hlicit : isLicitPublication s = true) :
    s.approvalAuthority ≠ .none ∧ s.conformsToApprovedEdition = true := by
  simp [isLicitPublication, hcat] at hlicit
  exact hlicit

/-- **Canons 826 §3 & 827 §§1–2**: Prayer books, catechisms, and school
religious textbooks cannot be published/used licitly without prior ecclesiastical
approval (`approvalAuthority ≠ .none`). -/
theorem prayerBook_catechism_textbook_require_approval (s : PublicationSubmission)
    (hcat : s.category = .prayerBook ∨
            s.category = .catechismOrCatecheticalText ∨
            s.category = .schoolReligiousTextbook)
    (hno : s.approvalAuthority = .none) :
    isLicitPublication s = false := by
  rcases hcat with h | h | h <;> simp [isLicitPublication, h, hno]

/-- **Canon 827 §3**: General theological books (not used as school textbooks)
are recommended to be submitted to the local ordinary, but lack of prior approval
does not render publication illicit under cc. 825–827. -/
theorem general_theological_work_prior_approval_not_mandatory (s : PublicationSubmission)
    (hcat : s.category = .generalTheologicalWork) :
    isLicitPublication s = true := by
  simp [isLicitPublication, hcat]

/-! ### Profession of Faith (c. 833) -/

/-- Offices and functions enumerated in c. 833 nn. 1°–8° (together with a
non-enumerated lay volunteer role for contrast). -/
inductive ProfessionOfFaithRole where
  /-- c. 833 n. 1°: Participants with deliberative or consultative vote in an
  Ecumenical or particular council, Synod of Bishops, or diocesan synod. -/
  | councilOrSynodParticipant
  /-- c. 833 n. 2°: Those promoted to the cardinalatial dignity. -/
  | cardinal
  /-- c. 833 n. 3°: All those promoted to the episcopate and those equivalent in
  law to a diocesan bishop. -/
  | diocesanBishopOrEquivalent
  /-- c. 833 n. 4°: The diocesan administrator. -/
  | diocesanAdministrator
  /-- c. 833 n. 5°: Vicars general, episcopal vicars, and judicial vicars. -/
  | vicarGeneralEpiscopalOrJudicial
  /-- c. 833 n. 6°: Pastors (parish priests). -/
  | pastor
  /-- c. 833 n. 6°: Seminary rectors. -/
  | seminaryRector
  /-- c. 833 n. 6°: Seminary professors of theology or philosophy. -/
  | seminaryTheologyOrPhilosophyProfessor
  /-- c. 833 n. 6°: Those about to be promoted to the order of diaconate. -/
  | diaconateCandidate
  /-- c. 833 n. 7°: Rectors of ecclesiastical or Catholic universities. -/
  | catholicUniversityRector
  /-- c. 833 n. 7°: University teachers instructing in disciplines pertaining to
  faith or morals. -/
  | universityTheologyOrMoralsProfessor
  /-- c. 833 n. 8°: Superiors in clerical religious institutes and clerical
  societies of apostolic life. -/
  | clericalInstituteSuperior
  /-- Ordinary parish volunteer not listed in c. 833. -/
  | ordinaryLayVolunteer
  deriving DecidableEq, Repr, BEq

/-- Designated canonical witness before whom the Profession of Faith is made
under c. 833 nn. 1°–8°. -/
inductive ProfessionWitness where
  | presidentOrDelegate
  | perCollegeOfCardinalsStatutes
  | apostolicSeeDelegate
  | collegeOfConsultors
  | diocesanBishopOrDelegate
  | localOrdinaryOrDelegate
  | grandChancellorOrLocalOrdinary
  | rectorOrLocalOrdinary
  | perInstituteConstitutions
  deriving DecidableEq, Repr, BEq

/-- Returns the designated witness before whom the Profession of Faith must be
made under c. 833 nn. 1°–8°, or `none` if the role is not listed in c. 833. -/
def professionWitness : ProfessionOfFaithRole → Option ProfessionWitness
  | .councilOrSynodParticipant => some .presidentOrDelegate
  | .cardinal => some .perCollegeOfCardinalsStatutes
  | .diocesanBishopOrEquivalent => some .apostolicSeeDelegate
  | .diocesanAdministrator => some .collegeOfConsultors
  | .vicarGeneralEpiscopalOrJudicial => some .diocesanBishopOrDelegate
  | .pastor => some .localOrdinaryOrDelegate
  | .seminaryRector => some .localOrdinaryOrDelegate
  | .seminaryTheologyOrPhilosophyProfessor => some .localOrdinaryOrDelegate
  | .diaconateCandidate => some .localOrdinaryOrDelegate
  | .catholicUniversityRector => some .grandChancellorOrLocalOrdinary
  | .universityTheologyOrMoralsProfessor => some .rectorOrLocalOrdinary
  | .clericalInstituteSuperior => some .perInstituteConstitutions
  | .ordinaryLayVolunteer => none

/-- **Canon 833**: Returns `true` iff the office/function personally obliges its
holder to make the Profession of Faith according to the formula approved by the
Apostolic See. -/
def requiresProfessionOfFaith (r : ProfessionOfFaithRole) : Bool :=
  (professionWitness r).isSome

/-- Evaluates whether a person may licitly assume an ecclesiastical office or
function with respect to c. 833. -/
def canAssumeOfficeUnderC833 (r : ProfessionOfFaithRole)
    (madeApprovedProfessionOfFaith : Bool) : Bool :=
  !requiresProfessionOfFaith r || madeApprovedProfessionOfFaith

theorem flagship_offices_require_profession_of_faith :
    requiresProfessionOfFaith .diocesanBishopOrEquivalent = true ∧
    requiresProfessionOfFaith .pastor = true ∧
    requiresProfessionOfFaith .seminaryRector = true ∧
    requiresProfessionOfFaith .seminaryTheologyOrPhilosophyProfessor = true ∧
    requiresProfessionOfFaith .universityTheologyOrMoralsProfessor = true := by
  decide

theorem cannot_licitly_assume_c833_office_without_profession (r : ProfessionOfFaithRole)
    (hreq : requiresProfessionOfFaith r = true) :
    canAssumeOfficeUnderC833 r false = false := by
  simp [canAssumeOfficeUnderC833, hreq]

theorem profession_made_satisfies_c833 (r : ProfessionOfFaithRole) :
    canAssumeOfficeUnderC833 r true = true := by
  simp [canAssumeOfficeUnderC833]

theorem ordinary_lay_volunteer_not_bound_by_c833 :
    requiresProfessionOfFaith .ordinaryLayVolunteer = false ∧
    canAssumeOfficeUnderC833 .ordinaryLayVolunteer false = true := by
  decide

/-! ## Section 6: Missionary Activity of the Church & Catechumenate (cc. 781–792, 748 §2) -/

/-- Subjects engaged in missionary activity and cooperation (cc. 781–782). -/
inductive MissionaryAuthority where
  | romanPontiff
  | collegeOfBishops
  | individualBishop
  | episcopalConference
  | pastor
  | layMissionary
  deriving DecidableEq, Repr, BEq

/-- **Canon 782 §1**: The supreme direction and coordination of endeavors and
actions belonging to missionary work and missionary cooperation belong to the
Roman Pontiff and the College of Bishops. -/
def hasSupremeMissionaryDirection : MissionaryAuthority → Bool
  | .romanPontiff => true
  | .collegeOfBishops => true
  | .individualBishop => false
  | .episcopalConference => false
  | .pastor => false
  | .layMissionary => false

theorem supreme_missionary_direction_iff_pope_or_college (a : MissionaryAuthority) :
    hasSupremeMissionaryDirection a = true ↔
      (a = .romanPontiff ∨ a = .collegeOfBishops) := by
  cases a <;> simp [hasSupremeMissionaryDirection]

theorem individual_bishop_lacks_supreme_missionary_direction :
    hasSupremeMissionaryDirection .individualBishop = false := rfl

/-- Admission to the catechumenate evaluated under cc. 748 §2 and 788 §§1–3. -/
structure CatechumenateAdmission where
  candidate : Person
  /-- c. 788 §1: Period of the precatechumenate has been completed. -/
  completedPrecatechumenate : Bool
  /-- cc. 748 §2, 788 §1: Candidate has freely manifested the intention to
  embrace faith in Christ. -/
  freelyManifestedIntention : Bool
  /-- c. 748 §2: Whether any coercion against conscience is present (always
  renders conversion/admission illicit). -/
  coercedAgainstConscience : Bool
  /-- c. 788 §1: Admitted in liturgical ceremonies. -/
  admittedInLiturgicalCeremony : Bool
  /-- c. 788 §1: Name inscribed in the book designated for catechumens. -/
  inscribedInCatechumenateBook : Bool
  /-- c. 788 §3: Statutes of the Conference of Bishops observed. -/
  conformsToConferenceStatutes : Bool
  deriving DecidableEq, Repr, BEq

/-- **Canons 748 §2 & 788 §§1–3**: Evaluates whether admission to the
catechumenate satisfies all canonical prerequisites (unbaptized candidate,
completed precatechumenate, free intention without coercion against conscience,
liturgical admission, registration, and compliance with conference statutes). -/
def canAdmitToCatechumenateLicitly (c : CatechumenateAdmission) : Bool :=
  !c.candidate.isBaptized &&
  c.completedPrecatechumenate &&
  c.freelyManifestedIntention &&
  !c.coercedAgainstConscience &&
  c.admittedInLiturgicalCeremony &&
  c.inscribedInCatechumenateBook &&
  c.conformsToConferenceStatutes

/-- **Canon 748 §2**: Coercion against conscience ALWAYS bars licit admission
to the catechumenate, even if all external ceremonies are performed. -/
theorem coerced_catechumenate_admission_always_illicit (c : CatechumenateAdmission)
    (hcoer : c.coercedAgainstConscience = true) :
    canAdmitToCatechumenateLicitly c = false := by
  simp [canAdmitToCatechumenateLicitly, hcoer]

/-- **Canon 788 §1**: An already-baptized person is not admitted to the
catechumenate (which initiates the unbaptized into Christian life). -/
theorem already_baptized_cannot_enter_catechumenate (c : CatechumenateAdmission)
    (hbap : c.candidate.isBaptized = true) :
    canAdmitToCatechumenateLicitly c = false := by
  simp [canAdmitToCatechumenateLicitly, hbap]

/-- **Canons 748 §2 & 788 §1**: Licit admission to the catechumenate requires
prior completion of the precatechumenate, free intention, absence of coercion,
and liturgical inscription. -/
theorem catechumenate_requires_precatechumenate_and_free_intention
    (c : CatechumenateAdmission)
    (hlicit : canAdmitToCatechumenateLicitly c = true) :
    c.candidate.isBaptized = false ∧
    c.completedPrecatechumenate = true ∧
    c.freelyManifestedIntention = true ∧
    c.coercedAgainstConscience = false ∧
    c.inscribedInCatechumenateBook = true := by
  simp [canAdmitToCatechumenateLicitly] at hlicit
  exact ⟨hlicit.1.1.1.1.1.1, hlicit.1.1.1.1.1.2, hlicit.1.1.1.1.2,
    hlicit.1.1.1.2, hlicit.1.2⟩

/-! ## Section 7: Catholic Education & Schools (cc. 793–806) -/

/-- Educational agents distinguished under c. 793 §§1–2. -/
inductive EducationalAgent where
  | parentsOrGuardians
  | parishCommunity
  | diocesanAuthority
  | civilSociety
  deriving DecidableEq, Repr, BEq

/-- **Canon 793 §1**: Parents (and those who take their place) hold the primary
right and obligation to educate their offspring and choose suitable means and
institutions for their Catholic education. -/
def holdsPrimaryEducationRightAndDuty : EducationalAgent → Bool
  | .parentsOrGuardians => true
  | .parishCommunity => false
  | .diocesanAuthority => false
  | .civilSociety => false

theorem only_parents_hold_primary_education_right (a : EducationalAgent) :
    holdsPrimaryEducationRightAndDuty a = true ↔ a = .parentsOrGuardians := by
  cases a <;> simp [holdsPrimaryEducationRightAndDuty]

theorem civil_society_does_not_hold_primary_education_right :
    holdsPrimaryEducationRightAndDuty .civilSociety = false := rfl

/-- Governance basis of a school under c. 803 §1. -/
inductive SchoolGovernanceBasis where
  /-- Directed by a competent ecclesiastical authority. -/
  | directedByEcclesiasticalAuthority
  /-- Directed by a public ecclesiastical juridic person. -/
  | directedByPublicJuridicPerson
  /-- Recognized as a Catholic school by ecclesiastical authority in a written
  document. -/
  | recognizedInWritingByAuthority
  /-- Privately founded and run *de facto* in a Catholic spirit, without
  ecclesiastical direction or written recognition. -/
  | privateDeFactoCatholic
  deriving DecidableEq, Repr, BEq

/-- **Canon 803 §1**: A school is canonically a Catholic school iff directed by
a competent ecclesiastical authority or public ecclesiastical juridic person, or
recognized as such by ecclesiastical authority in a written document. -/
def isCanonicalCatholicSchool : SchoolGovernanceBasis → Bool
  | .directedByEcclesiasticalAuthority => true
  | .directedByPublicJuridicPerson => true
  | .recognizedInWritingByAuthority => true
  | .privateDeFactoCatholic => false

/-- Claim to bear the title "Catholic school" under c. 803 §§1–3. -/
structure CatholicSchoolTitleClaim where
  governance : SchoolGovernanceBasis
  /-- Even if *in fact* Catholic, consent of competent ecclesiastical authority
  is mandatory under c. 803 §3. -/
  isInFactCatholic : Bool
  hasCompetentAuthorityConsent : Bool
  deriving DecidableEq, Repr, BEq

/-- **Canon 803 §3**: Even if a school is in fact Catholic, no school may bear
the name "Catholic school" without the consent of competent ecclesiastical
authority. -/
def mayBearCatholicSchoolTitle (s : CatholicSchoolTitleClaim) : Bool :=
  s.hasCompetentAuthorityConsent

theorem de_facto_catholic_school_cannot_bear_title_without_consent
    (s : CatholicSchoolTitleClaim)
    (hfact : s.isInFactCatholic = true)
    (hno : s.hasCompetentAuthorityConsent = false) :
    mayBearCatholicSchoolTitle s = false := by
  have _ := hfact
  simp [mayBearCatholicSchoolTitle, hno]

theorem catholic_school_title_iff_competent_consent (s : CatholicSchoolTitleClaim) :
    mayBearCatholicSchoolTitle s = true ↔ s.hasCompetentAuthorityConsent = true := by
  simp [mayBearCatholicSchoolTitle]

theorem private_unrecognized_school_not_canonical_catholic_school :
    isCanonicalCatholicSchool .privateDeFactoCatholic = false := rfl

/-- Action concerning a teacher of religion under c. 805. -/
inductive ReligionTeacherActionKind where
  | appointOrApprove
  | removeOrDemandRemoval
  deriving DecidableEq, Repr, BEq

/-- Context for exercising c. 805 authority over teachers of religion. -/
structure ReligionTeacherAction where
  authority : AuthorityLevel
  /-- c. 805: Exercised for the Local Ordinary's own diocese. -/
  inOwnDiocese : Bool
  actionKind : ReligionTeacherActionKind
  /-- c. 805: Reasons of religion or morals requiring removal. -/
  reasonOfReligionOrMorals : Bool
  deriving DecidableEq, Repr, BEq

/-- **Canon 805**: For his own diocese, the Local Ordinary has the right to
appoint or approve teachers of religion and, if reasons of religion or morals
require it, to remove them or demand that they be removed. -/
def canActOnReligionTeacherUnderC805 (a : ReligionTeacherAction) : Bool :=
  a.authority.isLocalOrdinaryOrHigher &&
  a.inOwnDiocese &&
  match a.actionKind with
  | .appointOrApprove => true
  | .removeOrDemandRemoval => a.reasonOfReligionOrMorals

theorem localOrdinary_can_remove_religion_teacher_for_faith_or_morals
    (a : ReligionTeacherAction)
    (hauth : a.authority.isLocalOrdinaryOrHigher = true)
    (hdioc : a.inOwnDiocese = true)
    (hact : a.actionKind = .removeOrDemandRemoval)
    (hreas : a.reasonOfReligionOrMorals = true) :
    canActOnReligionTeacherUnderC805 a = true := by
  simp [canActOnReligionTeacherUnderC805, hauth, hdioc, hact, hreas]

theorem religion_teacher_removal_requires_religion_or_morals_reason
    (a : ReligionTeacherAction)
    (hact : a.actionKind = .removeOrDemandRemoval)
    (hno : a.reasonOfReligionOrMorals = false) :
    canActOnReligionTeacherUnderC805 a = false := by
  simp [canActOnReligionTeacherUnderC805, hact, hno]

theorem pastor_cannot_exercise_c805_teacher_removal (a : ReligionTeacherAction)
    (hp : a.authority = .pastor) :
    canActOnReligionTeacherUnderC805 a = false := by
  simp [canActOnReligionTeacherUnderC805, hp, AuthorityLevel.isLocalOrdinaryOrHigher,
    AuthorityLevel.atLeast, AuthorityLevel.rank]

/-- Context for a Diocesan Bishop's vigilance, visitation, and directives over
Catholic schools under c. 806 §1. -/
structure SchoolVisitationAction where
  authority : AuthorityLevel
  /-- c. 806 §1: School located within the Diocesan Bishop's territory. -/
  inBishopTerritory : Bool
  /-- c. 806 §1: Whether the school is founded or directed by members of a
  religious institute. -/
  directedByReligiousInstitute : Bool
  /-- c. 806 §1: Whether the action is a general regulatory directive (which must
  respect internal management autonomy of religious-run schools). -/
  isGeneralDirective : Bool
  /-- c. 806 §1: Respects religious institute autonomy regarding internal
  management of the school. -/
  respectsInternalManagementAutonomy : Bool
  deriving DecidableEq, Repr, BEq

/-- **Canon 806 §1**: The Diocesan Bishop has the right to watch over and visit
Catholic schools in his territory—including those founded or directed by
members of religious institutes—and to issue general directives, saving the
autonomy of religious institutes regarding internal management. -/
def canExerciseEpiscopalSchoolVigilance (v : SchoolVisitationAction) : Bool :=
  v.authority.atLeast .diocesanBishop &&
  v.inBishopTerritory &&
  (!v.directedByReligiousInstitute || !v.isGeneralDirective ||
    v.respectsInternalManagementAutonomy)

theorem diocesanBishop_can_visit_religious_catholic_schools
    (v : SchoolVisitationAction)
    (hb : v.authority = .diocesanBishop)
    (hterr : v.inBishopTerritory = true)
    (hrel : v.directedByReligiousInstitute = true)
    (hvis : v.isGeneralDirective = false) :
    canExerciseEpiscopalSchoolVigilance v = true := by
  have _ := hrel
  simp [canExerciseEpiscopalSchoolVigilance, hb, hterr, hvis,
    AuthorityLevel.atLeast, AuthorityLevel.rank]

theorem general_directive_must_respect_religious_internal_autonomy
    (v : SchoolVisitationAction)
    (hrel : v.directedByReligiousInstitute = true)
    (hdir : v.isGeneralDirective = true)
    (hviol : v.respectsInternalManagementAutonomy = false) :
    canExerciseEpiscopalSchoolVigilance v = false := by
  simp [canExerciseEpiscopalSchoolVigilance, hrel, hdir, hviol]

theorem authority_below_diocesanBishop_lacks_c806_school_visitation
    (v : SchoolVisitationAction)
    (hauth : v.authority = .localOrdinary ∨ v.authority = .pastor) :
    canExerciseEpiscopalSchoolVigilance v = false := by
  rcases hauth with h | h <;>
    simp [canExerciseEpiscopalSchoolVigilance, h, AuthorityLevel.atLeast, AuthorityLevel.rank]

/-! ## Section 8: Social Communications, Censors (*Nihil Obstat* / *Imprimatur*) & Religious Authors (cc. 822–832) -/

/-- Distinction between mandatory prior ecclesiastical approval (cc. 825–827 §§1–2)
and recommended submission to the Local Ordinary (c. 827 §3). -/
inductive ApprovalRequirementTier where
  | mandatoryApproval
  | recommendedApproval
  deriving DecidableEq, Repr, BEq

/-- Classifies every `PublicationCategory` into mandatory prior approval
(cc. 825–827 §§1–2) vs. recommended submission (c. 827 §3). -/
def approvalRequirementTier : PublicationCategory → ApprovalRequirementTier
  | .sacredScriptureEdition => .mandatoryApproval
  | .sacredScriptureVernacularTranslation => .mandatoryApproval
  | .liturgicalBookReprint => .mandatoryApproval
  | .prayerBook => .mandatoryApproval
  | .catechismOrCatecheticalText => .mandatoryApproval
  | .schoolReligiousTextbook => .mandatoryApproval
  | .generalTheologicalWork => .recommendedApproval

/-- **Canons 825–827**: Every category in the mandatory approval tier is illicit
if published with `approvalAuthority = .none`, whereas the recommended tier
(`generalTheologicalWork`, c. 827 §3) remains licit without prior approval. -/
theorem mandatory_tier_requires_approval_while_recommended_does_not
    (s : PublicationSubmission) (hnone : s.approvalAuthority = .none) :
    (approvalRequirementTier s.category = .mandatoryApproval →
      isLicitPublication s = false) ∧
    (approvalRequirementTier s.category = .recommendedApproval →
      isLicitPublication s = true) := by
  cases hcat : s.category <;> simp [approvalRequirementTier, isLicitPublication, hcat, hnone]

/-- Evaluation of a book censor's review (*nihil obstat*) under c. 830 §§1–3. -/
structure CensorReview where
  /-- c. 830 §1: Censor is outstanding in knowledge, correct doctrine, and
  prudence. -/
  hasKnowledgeDoctrinePrudence : Bool
  /-- c. 830 §2: Censor laid aside any favoritism (*omni personarum acceptione
  seposita*). -/
  laidAsideFavoritism : Bool
  /-- c. 830 §2: Judged solely by the doctrine of the Church concerning faith
  and morals as proposed by the ecclesiastical magisterium. -/
  judgedSolelyByMagisterium : Bool
  /-- c. 830 §3: Judgment delivered in writing. -/
  judgmentGivenInWriting : Bool
  /-- Favorable judgment finding nothing contrary to faith or morals
  (*nihil obstat*). -/
  nothingContraryToFaithOrMorals : Bool
  deriving DecidableEq, Repr, BEq

/-- **Canon 830 §§1–3**: Evaluates whether a censor's *nihil obstat* satisfies
all canonical qualifications, impartiality standards, and written-form rules. -/
def isValidNihilObstat (r : CensorReview) : Bool :=
  r.hasKnowledgeDoctrinePrudence &&
  r.laidAsideFavoritism &&
  r.judgedSolelyByMagisterium &&
  r.judgmentGivenInWriting &&
  r.nothingContraryToFaithOrMorals

/-- Grant of an ecclesiastical *imprimatur* under cc. 824 §1 and 830. -/
structure ImprimaturGrant where
  /-- c. 824 §1: Must be a Local Ordinary (or higher). -/
  grantingAuthority : AuthorityLevel
  /-- c. 824 §1: Author's proper Local Ordinary or Ordinary of the place of
  publication. -/
  isProperOrPublicationPlaceOrdinary : Bool
  /-- c. 830: Underlying censor review (*nihil obstat*). -/
  censorReview : CensorReview
  deriving DecidableEq, Repr, BEq

/-- **Canons 824 §1 & 830**: Evaluates whether an *imprimatur* is canonically
regular (proper or publication-place Local Ordinary acting on a valid written
*nihil obstat*). -/
def isValidImprimatur (g : ImprimaturGrant) : Bool :=
  g.grantingAuthority.isLocalOrdinaryOrHigher &&
  g.isProperOrPublicationPlaceOrdinary &&
  isValidNihilObstat g.censorReview

theorem censor_judgment_must_be_in_writing (r : CensorReview)
    (horal : r.judgmentGivenInWriting = false) :
    isValidNihilObstat r = false := by
  simp [isValidNihilObstat, horal]

theorem censor_must_judge_solely_by_magisterium_without_favoritism
    (r : CensorReview)
    (h : isValidNihilObstat r = true) :
    r.hasKnowledgeDoctrinePrudence = true ∧
    r.laidAsideFavoritism = true ∧
    r.judgedSolelyByMagisterium = true ∧
    r.judgmentGivenInWriting = true := by
  simp [isValidNihilObstat] at h
  exact ⟨h.1.1.1.1, h.1.1.1.2, h.1.1.2, h.1.2⟩

theorem imprimatur_requires_localOrdinary_and_written_nihilObstat
    (g : ImprimaturGrant) (h : isValidImprimatur g = true) :
    g.grantingAuthority.isLocalOrdinaryOrHigher = true ∧
    g.isProperOrPublicationPlaceOrdinary = true ∧
    g.censorReview.judgmentGivenInWriting = true := by
  simp [isValidImprimatur, isValidNihilObstat] at h
  exact ⟨h.1.1, h.1.2, h.2.1.2⟩

theorem pastor_cannot_grant_imprimatur (g : ImprimaturGrant)
    (hp : g.grantingAuthority = .pastor) :
    isValidImprimatur g = false := by
  simp [isValidImprimatur, hp, AuthorityLevel.isLocalOrdinaryOrHigher,
    AuthorityLevel.atLeast, AuthorityLevel.rank]

/-- Publishing context for religious institute members (c. 832) and writing for
periodicals hostile to Catholic faith or morals (c. 831 §1). -/
structure AuthorPublishingContext where
  author : Person
  /-- c. 832: Author is a member of a religious institute. -/
  isMemberOfReligiousInstitute : Bool
  /-- c. 832: Writing deals with questions of religion or morals. -/
  dealsWithReligionOrMorals : Bool
  /-- c. 832: Permission of the author's major superior according to the norm
  of the institute's constitutions. -/
  hasMajorSuperiorPermission : Bool
  /-- c. 831 §1: Writing for newspapers, magazines, or periodicals accustomed to
  attack openly the Catholic religion or good morals. -/
  forHostilePeriodical : Bool
  /-- c. 831 §1: Just and reasonable cause for writing in such a periodical. -/
  hasJustAndReasonableCause : Bool
  /-- c. 831 §1: Permission of the Local Ordinary (required for clerics and
  members of religious institutes). -/
  hasLocalOrdinaryPermission : Bool
  deriving DecidableEq, Repr, BEq

/-- **Canon 832**: Members of religious institutes require the permission of
their major superior according to the norm of their constitutions to publish
writings dealing with questions of religion or morals. -/
def satisfiesCanon832ReligiousPublishing (ctx : AuthorPublishingContext) : Bool :=
  !(ctx.isMemberOfReligiousInstitute && ctx.dealsWithReligionOrMorals) ||
    ctx.hasMajorSuperiorPermission

/-- **Canon 831 §1**: Except for a just and reasonable cause, Christ's faithful
are not to write for periodicals accustomed to attack openly the Catholic
religion or good morals; clerics and members of religious institutes may do so
only with the permission of the Local Ordinary. -/
def satisfiesCanon831HostilePeriodical (ctx : AuthorPublishingContext) : Bool :=
  !ctx.forHostilePeriodical ||
    (ctx.hasJustAndReasonableCause &&
      (!(ctx.author.isCleric || ctx.isMemberOfReligiousInstitute) ||
        ctx.hasLocalOrdinaryPermission))

theorem religious_publishing_religion_or_morals_requires_major_superior
    (ctx : AuthorPublishingContext)
    (hrel : ctx.isMemberOfReligiousInstitute = true)
    (htopic : ctx.dealsWithReligionOrMorals = true)
    (hno : ctx.hasMajorSuperiorPermission = false) :
    satisfiesCanon832ReligiousPublishing ctx = false := by
  simp [satisfiesCanon832ReligiousPublishing, hrel, htopic, hno]

theorem religious_with_major_superior_permission_satisfies_c832
    (ctx : AuthorPublishingContext)
    (hperm : ctx.hasMajorSuperiorPermission = true) :
    satisfiesCanon832ReligiousPublishing ctx = true := by
  simp [satisfiesCanon832ReligiousPublishing, hperm]

theorem religious_non_religious_topic_not_barred_by_c832
    (ctx : AuthorPublishingContext)
    (hnot : ctx.dealsWithReligionOrMorals = false) :
    satisfiesCanon832ReligiousPublishing ctx = true := by
  simp [satisfiesCanon832ReligiousPublishing, hnot]

theorem cleric_or_religious_hostile_periodical_requires_localOrdinary
    (ctx : AuthorPublishingContext)
    (hhost : ctx.forHostilePeriodical = true)
    (hstat : ctx.author.isCleric = true ∨ ctx.isMemberOfReligiousInstitute = true)
    (hno : ctx.hasLocalOrdinaryPermission = false) :
    satisfiesCanon831HostilePeriodical ctx = false := by
  rcases hstat with h | h <;>
    simp [satisfiesCanon831HostilePeriodical, hhost, h, hno]

theorem hostile_periodical_without_just_cause_prohibited_to_all
    (ctx : AuthorPublishingContext)
    (hhost : ctx.forHostilePeriodical = true)
    (hno : ctx.hasJustAndReasonableCause = false) :
    satisfiesCanon831HostilePeriodical ctx = false := by
  simp [satisfiesCanon831HostilePeriodical, hhost, hno]

end CanonLaw.TeachingOffice
