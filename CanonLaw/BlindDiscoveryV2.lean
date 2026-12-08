import CanonLaw.Basic

/-!
# Inter-Ritual Ascription & Papal Interregnum SMT Certificates (`CanonLaw.BlindDiscoveryV2`)

Kernel-checked Lean 4 formalization and independent proof certificates for the
multi-actor canonical intersections explored by the Z3 SMT discovery script
`tools/blind_corpus_smt_v2.py` (deterministic report in `tools/blind_v2_report.json`).

Z3 operates strictly as an untrusted counterexample oracle over 46 independent symbolic
variables; every concrete witness and every universal negative invariant is independently
proved inside Lean 4's trusted kernel using pure standard-library types.

## Intersections Formalized
1. **Intersection C — *Sui Iuris* Ascription & Transfer (CIC cc. 111–112 + 2016 *De
   Concordia inter Codices* × CCEO cc. 29–38) × Bi-Ritual Faculties × Marriage Form
   (CIC c. 1108 §3, c. 1109, c. 1111 §1 × CCEO cc. 828–830):**
   - **C1 ("Invisible Eastern Catholic" Trap):** Infant of an Eastern Catholic father
     baptized by a Latin priest who attends a Latin parish for 25 years without a formal
     c. 112 §3 transfer remains canonically Eastern (CIC c. 111 §1, c. 112 §2; CCEO
     c. 29 §1, c. 38), rendering a Latin deacon's marriage assistance **INVALID** under
     2016 CIC c. 1108 §3 and CCEO c. 828 §1.
   - **C2a (Asymmetric Widowhood Return Right):** A spouse who transferred *at/during*
     marriage (CIC c. 112 §1 n. 2° / CCEO c. 33) may freely return unilaterally upon the
     spouse's death (*matrimonio autem soluto*), whereas a spouse who transferred via
     Apostolic See rescript (c. 112 §1 n. 1° / CCEO c. 32 §1) cannot unilaterally return.
   - **C2b (Cross-Code Marriage-Transfer Sex Asymmetry):** CIC c. 112 §1 n. 2° empowers
     either spouse (*coniux*) to transfer at marriage, whereas literal CCEO c. 33
     (*Integrum est mulieri ad Ecclesiam sui iuris viri transire*) grants that faculty
     solely to the wife.
   - **C3a (Post-2016 *De Concordia* Parity Invariant):** For ALL married parents and ALL
     baptizands aged ≥ 14, 2016 CIC c. 111 §§1–3 and CCEO cc. 29 §1, 30 produce 100%
     identical canonical ascription.
   - **C3b (Residual Unwed-Mother Ascription Divergence):** For an infant born to an unwed
     Latin Catholic mother and an Eastern Catholic father, CCEO c. 29 §2 n. 1° (*a matre
     non nupta natus*) ascribes the child to the mother's Church (Latin), while 2016 CIC
     c. 111 §1 lacks an unwed-mother clause and ascribes to the father's Church (Eastern).
   - **C4 (Both-Eastern Marriage Before Latin Priest):** Even a validly ordained Latin
     parish priest in his own Latin parish assists **INVALIDLY** (and illicitly without
     bi-ritual faculty) when both spouses are Eastern and no Eastern delegation was granted
     under CCEO c. 830 §1 (2016 CIC c. 1109).
2. **Intersection D — *Sede Apostolica Vacante* & Conclave Constitutional State Machine
   (*Universi Dominici Gregis* 1996 + Benedict XVI 2007 *De aliquibus mutationibus* +
   2013 *Normas nonnullas* + CIC cc. 332–335, 340, 359 + *Praedicate Evangelium* Arts. 18, 190):**
   - **D1 (UDG Art. 33 Age-80 Interregnum Boundary):** A Cardinal aged 79 on the day the
     Apostolic See falls vacant who turns 80 before the Conclave opens remains a valid
     elector, whereas a Cardinal already 80 on vacancy day is strictly barred (universal
     negative invariant proved for all ages `≥ 80`).
   - **D2 (UDG Art. 14 Curial Cessation Split & Major Penitentiary Continuity):** During
     *sede apostolica vacante*, Prefects of DDF / Bishops / Clergy / Signatura cease office,
     an active Ecumenical Council is interrupted *ipso iure* (CIC c. 340), and universal
     governance innovations are barred (CIC c. 335), YET the Major Penitentiary retains full
     internal-forum power to remit Apostolic-See-reserved *latae sententiae* censures
     (UDG Art. 14, *Praedicate Evangelium* Art. 190, *salus animarum* c. 1752).
   - **D3 (2007 Supermajority Restoration & 2013 Early Conclave Opening):** Post-ballot-33
     simple-majority runoff (`60/118`) valid under original 1996 UDG Art. 75 becomes
     strictly invalid under Benedict XVI's 2007 *De aliquibus mutationibus* (universal
     permanent 2/3 supermajority proved for all ballots, with the 2 runoff candidates
     barred from active voice); plus 2013 *Normas nonnullas* Art. 37 early opening (`day 10`
     with all electors present).
   - **D4 (CIC c. 332 §1 & UDG Art. 88 Non-Bishop Papal Elect):** A validly elected
     non-bishop baptized male who accepts papal election does NOT hold full supreme
     pontifical power until episcopal consecration is conferred, whereas an already-consecrated
     bishop acquires full power at the instant of acceptance (universal invariant proved).
-/

namespace CanonLaw.BlindDiscoveryV2

open CanonLaw

/-! ## Intersection C: *Sui Iuris* Ascription & Transfer × Bi-Ritualism × Marriage Form -/

/-- *Sui iuris* Church ritual classification for Latin-Eastern inter-ritual analysis
(CIC cc. 111–112; CCEO cc. 29–38). -/
inductive RitualChurch where
  | latin
  | eastern
  deriving DecidableEq, Repr, BEq

/-- Canonical mechanism for post-baptismal transfer of *sui iuris* Church
(2016 *De Concordia* CIC c. 112 §§1, 3; CCEO cc. 32–33, 36). -/
inductive RiteTransferMode where
  | none
  /-- CIC c. 112 §1 n. 1° / CCEO c. 32 §1: permission of the Apostolic See. -/
  | apostolicSeeRescript
  /-- CCEO c. 32 §2: reciprocal written consent of both Diocesan/Eparchial Bishops in the
  same territory (presumed Apostolic See consent). -/
  | reciprocalBishopsSameTerritory
  /-- CIC c. 112 §1 n. 2° / CCEO c. 33: transfer to spouse's Church at or during marriage. -/
  | atOrDuringMarriage
  deriving DecidableEq, Repr, BEq

/-- Complete 24-field inter-ritual ascription, transfer, and marriage-form record mirroring
`IntersectionCModel` in `tools/blind_corpus_smt_v2.py`.

Verbatim Latin anchors:
- **2016 *De Concordia* Art. 1 (CIC c. 111 §1)**: *"quodsi concors voluntas desit,
  Ecclesiae sui iuris ad quam pater pertinet adscribitur."*
- **2016 *De Concordia* Art. 2 (CIC c. 112 §2)**: *"Mos, quamvis diuturnus, sacramenta
  secundum ritum alius Ecclesiae sui iuris recipiendi, non secumfert adscriptionem eidem
  Ecclesiae."*
- **CCEO c. 29 §2 n. 1°**: *"a matre non nupta natus, ascribitur Ecclesiae sui iuris, ad
  quam mater pertinet."*
- **CCEO c. 33**: *"Integrum est mulieri ad Ecclesiam sui iuris viri transire in matrimonio
  celebrando vel eo durante; matrimonio autem soluto libere potest ad pristinam Ecclesiam
  sui iuris redire."*
- **2016 *De Concordia* Art. 6 (CIC c. 1108 §3)**: *"Solus sacerdos valide assistit
  matrimonio inter partes orientales vel inter partem latinam et partem orientalem..."*
- **2016 *De Concordia* Art. 7 (CIC c. 1109)**: *"...dummodo alterutra saltem pars sit
  adscripta Ecclesiae latinae..."* -/
structure InterRitualLifecycleCase where
  ageAtBaptism : Nat
  fatherCatholic : Bool
  fatherRite : RitualChurch
  motherCatholic : Bool
  motherRite : RitualChurch
  parentsMarried : Bool
  parentsAgreeOnRite : Bool
  parentsAgreedRite : RitualChurch
  baptismMinisterRite : RitualChurch
  chosenRiteIf14Plus : RitualChurch
  yearsAttendingOtherRite : Nat
  personSex : Sex
  transferMode : RiteTransferMode
  transferTargetRite : RitualChurch
  formalTransferDeclaration : Bool
  spouseRiteAtTransfer : RitualChurch
  bothBishopsWrittenConsent : Bool
  spouseSubsequentlyDied : Bool
  laterSpouseRite : RitualChurch
  ministerOrder : ClericalState
  ministerIncardinatedRite : RitualChurch
  ministerHasProperDelegation : Bool
  ministerHasBiRitualFaculty : Bool
  celebratedInLatinParish : Bool
  deriving DecidableEq, Repr, BEq

/-- Independent atomic rule — **2016 *De Concordia* Art. 1 (CIC c. 111 §§1–3)**:
Baptismal ascription to a *sui iuris* Church. Crucially, `baptismMinisterRite` NEVER
overrides parental canonical ascription when at least one parent is Catholic! -/
def cic111Post2016Ascription (c : InterRitualLifecycleCase) : RitualChurch :=
  if c.ageAtBaptism ≥ 14 then
    c.chosenRiteIf14Plus
  else if c.fatherCatholic && c.motherCatholic then
    if c.fatherRite = c.motherRite then c.fatherRite
    else if c.parentsAgreeOnRite then c.parentsAgreedRite
    else c.fatherRite
  else if c.fatherCatholic then
    c.fatherRite
  else if c.motherCatholic then
    c.motherRite
  else
    c.baptismMinisterRite

/-- Independent atomic rule — **CCEO cc. 29–30**:
Eastern baptismal ascription, including the explicit unwed-mother rule of **CCEO c. 29 §2 n. 1°**
(*a matre non nupta natus*). -/
def cceo29_30Ascription (c : InterRitualLifecycleCase) : RitualChurch :=
  if c.ageAtBaptism ≥ 14 then
    c.chosenRiteIf14Plus
  else if !c.parentsMarried && c.motherCatholic then
    c.motherRite
  else if c.fatherCatholic && c.motherCatholic then
    if c.fatherRite = c.motherRite then c.fatherRite
    else if c.parentsAgreeOnRite then c.parentsAgreedRite
    else c.fatherRite
  else if c.fatherCatholic then
    c.fatherRite
  else if c.motherCatholic then
    c.motherRite
  else
    c.baptismMinisterRite

/-- Independent atomic rule — **2016 *De Concordia* Art. 2 (CIC c. 112 §§1, 3)**:
Post-baptismal transfer validity under the Latin Code (*coniux* = either spouse). -/
def cic112TransferValid (c : InterRitualLifecycleCase) : Bool :=
  match c.transferMode with
  | .none => false
  | .apostolicSeeRescript => true
  | .reciprocalBishopsSameTerritory =>
    c.bothBishopsWrittenConsent && c.formalTransferDeclaration
  | .atOrDuringMarriage =>
    decide (c.transferTargetRite = c.spouseRiteAtTransfer) && c.formalTransferDeclaration

/-- Independent atomic rule — **CCEO cc. 32–33, 36**:
Post-baptismal transfer validity under the Eastern Code (*mulieri* = wife only under c. 33). -/
def cceo32_33TransferValid (c : InterRitualLifecycleCase) : Bool :=
  match c.transferMode with
  | .none => false
  | .apostolicSeeRescript => true
  | .reciprocalBishopsSameTerritory =>
    c.bothBishopsWrittenConsent && c.formalTransferDeclaration
  | .atOrDuringMarriage =>
    decide (c.personSex = .female) &&
    decide (c.transferTargetRite = c.spouseRiteAtTransfer) &&
    c.formalTransferDeclaration

/-- Effective canonical *sui iuris* Church under CIC cc. 111–112: note **c. 112 §2** —
`yearsAttendingOtherRite` NEVER changes canonical ascription regardless of duration! -/
def effectiveRiteCIC (c : InterRitualLifecycleCase) : RitualChurch :=
  if cic112TransferValid c then c.transferTargetRite else cic111Post2016Ascription c

/-- **CIC c. 112 §1 n. 2° & CCEO c. 33**: Unilateral right to return to one's original
*sui iuris* Church upon dissolution of marriage (*matrimonio autem soluto*) exists ONLY
for transfers executed at or during marriage, NEVER for Apostolic See rescripts. -/
def canFreelyReturnUponWidowhoodCIC (c : InterRitualLifecycleCase) : Bool :=
  decide (c.transferMode = .atOrDuringMarriage) &&
  cic112TransferValid c &&
  c.spouseSubsequentlyDied

/-- True iff at least one spouse in the later marriage is canonically Eastern. -/
def involvesEasternParty (c : InterRitualLifecycleCase) : Bool :=
  decide (effectiveRiteCIC c = .eastern) || decide (c.laterSpouseRite = .eastern)

/-- True iff BOTH spouses in the later marriage are canonically Eastern. -/
def bothPartiesEastern (c : InterRitualLifecycleCase) : Bool :=
  decide (effectiveRiteCIC c = .eastern) && decide (c.laterSpouseRite = .eastern)

/-- Independent atomic rule — **2016 *De Concordia* CIC c. 1108 §3, c. 1109, c. 1111 §1 ×
CCEO cc. 828–830**: Canonical validity of marriage form and territorial jurisdiction. -/
def marriageFormValid2016 (c : InterRitualLifecycleCase) : Bool :=
  let sacredRiteOk :=
    if involvesEasternParty c then
      c.ministerOrder.isPriestOrBishop
    else
      c.ministerOrder.isCleric
  let jurisdictionOk :=
    if bothPartiesEastern c && decide (c.ministerIncardinatedRite = .latin) then
      c.ministerHasProperDelegation
    else
      (c.celebratedInLatinParish && !bothPartiesEastern c &&
        decide (c.ministerIncardinatedRite = .latin)) ||
      c.ministerHasProperDelegation
  sacredRiteOk && jurisdictionOk

/-- Liturgical liceity of a Latin cleric celebrating/assisting at an Eastern-only marriage:
requires a bi-ritual faculty. -/
def biRitualLiturgyLicit (c : InterRitualLifecycleCase) : Bool :=
  if bothPartiesEastern c && decide (c.ministerIncardinatedRite = .latin) then
    c.ministerHasBiRitualFaculty
  else
    true

/-! ### Intersection C: Z3 Witness Replays & Universal Kernel Proofs -/

/-- Exact Z3 witness **C1** (`tools/blind_v2_report.json`): infant of Eastern Catholic father
baptized by a Latin priest, attending a Latin parish for 25 years without formal transfer,
marrying a Latin spouse before a delegated Latin deacon. -/
def witnessC1_invisibleEastern : InterRitualLifecycleCase :=
  { ageAtBaptism := 0
    fatherCatholic := true
    fatherRite := .eastern
    motherCatholic := false
    motherRite := .eastern
    parentsMarried := true
    parentsAgreeOnRite := true
    parentsAgreedRite := .latin
    baptismMinisterRite := .latin
    chosenRiteIf14Plus := .latin
    yearsAttendingOtherRite := 25
    personSex := .male
    transferMode := .none
    transferTargetRite := .latin
    formalTransferDeclaration := false
    spouseRiteAtTransfer := .latin
    bothBishopsWrittenConsent := false
    spouseSubsequentlyDied := false
    laterSpouseRite := .latin
    ministerOrder := .deacon
    ministerIncardinatedRite := .latin
    ministerHasProperDelegation := true
    ministerHasBiRitualFaculty := false
    celebratedInLatinParish := true }

/-- **Z3 Witness Replay C1 ("Invisible Eastern Catholic" Trap)**: Despite Latin-priest
baptism and 25 years of Latin parish attendance, canonical ascription remains `.eastern`
under both CIC c. 111 §1 / c. 112 §2 and CCEO c. 29 §1 / c. 38, rendering the delegated
Latin deacon's marriage assistance **INVALID** under 2016 CIC c. 1108 §3 & CCEO c. 828 §1! -/
theorem z3_C1_invisible_eastern_catholic_trap :
    cic111Post2016Ascription witnessC1_invisibleEastern = .eastern ∧
    cceo29_30Ascription witnessC1_invisibleEastern = .eastern ∧
    effectiveRiteCIC witnessC1_invisibleEastern = .eastern ∧
    marriageFormValid2016 witnessC1_invisibleEastern = false := by
  decide

/-- **Universal c. 112 §2 Invariant**: Changing `yearsAttendingOtherRite` to ANY number of
years (even 80+ years) NEVER alters `effectiveRiteCIC` or `cic111Post2016Ascription`. -/
theorem can112_2_long_custom_never_changes_ascription
    (c : InterRitualLifecycleCase) (yrs : Nat) :
    effectiveRiteCIC { c with yearsAttendingOtherRite := yrs } = effectiveRiteCIC c := by
  rfl

/-- **Universal Baptism-Minister Invariant (CIC c. 111 §§1–2)**: Whenever at least one parent
is Catholic (or age ≥ 14), the rite of the baptizing minister (`baptismMinisterRite`) NEVER
alters canonical ascription! -/
theorem baptism_minister_rite_never_changes_catholic_child_ascription
    (c : InterRitualLifecycleCase)
    (h : c.ageAtBaptism ≥ 14 ∨ c.fatherCatholic = true ∨ c.motherCatholic = true)
    (minRite : RitualChurch) :
    cic111Post2016Ascription { c with baptismMinisterRite := minRite } =
      cic111Post2016Ascription c := by
  rcases h with hage | hf | hm
  · simp [cic111Post2016Ascription, hage]
  · by_cases h14 : c.ageAtBaptism ≥ 14
    · simp [cic111Post2016Ascription, h14]
    · simp [cic111Post2016Ascription, h14, hf]
  · by_cases h14 : c.ageAtBaptism ≥ 14
    · simp [cic111Post2016Ascription, h14]
    · by_cases hfc : c.fatherCatholic = true
      · simp [cic111Post2016Ascription, h14, hfc, hm]
      · simp [cic111Post2016Ascription, h14, hfc, hm]

/-- Exact Z3 witness pair **C2a** (`tools/blind_v2_report.json`): two widowed Latin-born
women who both validly transferred to an Eastern Church — one at marriage (c. 112 §1 n. 2°),
the other via Apostolic See rescript (c. 112 §1 n. 1°). -/
def witnessC2a_marriageTransfer : InterRitualLifecycleCase :=
  { ageAtBaptism := 0
    fatherCatholic := true
    fatherRite := .latin
    motherCatholic := true
    motherRite := .latin
    parentsMarried := true
    parentsAgreeOnRite := false
    parentsAgreedRite := .latin
    baptismMinisterRite := .latin
    chosenRiteIf14Plus := .latin
    yearsAttendingOtherRite := 0
    personSex := .female
    transferMode := .atOrDuringMarriage
    transferTargetRite := .eastern
    formalTransferDeclaration := true
    spouseRiteAtTransfer := .eastern
    bothBishopsWrittenConsent := false
    spouseSubsequentlyDied := true
    laterSpouseRite := .latin
    ministerOrder := .lay
    ministerIncardinatedRite := .latin
    ministerHasProperDelegation := false
    ministerHasBiRitualFaculty := false
    celebratedInLatinParish := false }

def witnessC2a_rescriptTransfer : InterRitualLifecycleCase :=
  { witnessC2a_marriageTransfer with transferMode := .apostolicSeeRescript }

/-- **Z3 Witness Replay C2a (Asymmetric Widowhood Return Right)**: Both widowed spouses
validly transferred to `.eastern`, yet only the marriage-transfer spouse may freely return
upon widowhood (`true`), whereas the Papal-rescript spouse cannot (`false`). -/
theorem z3_C2a_asymmetric_widowhood_return_right :
    cic112TransferValid witnessC2a_marriageTransfer = true ∧
    cic112TransferValid witnessC2a_rescriptTransfer = true ∧
    effectiveRiteCIC witnessC2a_marriageTransfer = .eastern ∧
    effectiveRiteCIC witnessC2a_rescriptTransfer = .eastern ∧
    canFreelyReturnUponWidowhoodCIC witnessC2a_marriageTransfer = true ∧
    canFreelyReturnUponWidowhoodCIC witnessC2a_rescriptTransfer = false := by
  decide

/-- **Universal C2a Invariant**: No spouse who transferred via Apostolic See rescript or
reciprocal bishops can ever invoke the c. 112 §1 n. 2° unilateral widowhood return right. -/
theorem rescript_transfer_never_grants_unilateral_widowhood_return
    (c : InterRitualLifecycleCase)
    (hres : c.transferMode = .apostolicSeeRescript ∨
            c.transferMode = .reciprocalBishopsSameTerritory) :
    canFreelyReturnUponWidowhoodCIC c = false := by
  rcases hres with h | h <;> simp [canFreelyReturnUponWidowhoodCIC, h]

/-- Exact Z3 witness **C2b** (`tools/blind_v2_report.json`): male Catholic spouse declaring
marriage transfer to his wife's rite — valid under CIC c. 112 §1 n. 2° (*coniux*), NOT
covered by literal CCEO c. 33 (*mulieri ad Ecclesiam sui iuris viri*). -/
def witnessC2b_husbandTransfer : InterRitualLifecycleCase :=
  { ageAtBaptism := 0
    fatherCatholic := true
    fatherRite := .latin
    motherCatholic := true
    motherRite := .eastern
    parentsMarried := false
    parentsAgreeOnRite := true
    parentsAgreedRite := .latin
    baptismMinisterRite := .latin
    chosenRiteIf14Plus := .latin
    yearsAttendingOtherRite := 0
    personSex := .male
    transferMode := .atOrDuringMarriage
    transferTargetRite := .latin
    formalTransferDeclaration := true
    spouseRiteAtTransfer := .latin
    bothBishopsWrittenConsent := false
    spouseSubsequentlyDied := false
    laterSpouseRite := .latin
    ministerOrder := .lay
    ministerIncardinatedRite := .latin
    ministerHasProperDelegation := false
    ministerHasBiRitualFaculty := false
    celebratedInLatinParish := false }

/-- **Z3 Witness Replay C2b (CIC c. 112 §1 n. 2° vs. CCEO c. 33 Sex Asymmetry)**:
A husband transferring at marriage satisfies CIC c. 112 §1 n. 2° (`true`) yet falls outside
literal CCEO c. 33 (`false`). -/
theorem z3_C2b_cic112_vs_cceo33_husband_transfer_divergence :
    cic112TransferValid witnessC2b_husbandTransfer = true ∧
    cceo32_33TransferValid witnessC2b_husbandTransfer = false := by
  decide

/-- **Universal Z3 UNSAT Invariant C3a (Post-2016 *De Concordia* Parity)**:
For EVERY case where either `ageAtBaptism ≥ 14` or `parentsMarried = true`, post-2016
CIC c. 111 §§1–3 and CCEO cc. 29 §1, 30 produce 100% identical canonical ascription! -/
theorem z3_C3a_post2016_de_concordia_married_ascription_parity
    (c : InterRitualLifecycleCase)
    (h : c.ageAtBaptism ≥ 14 ∨ c.parentsMarried = true) :
    cic111Post2016Ascription c = cceo29_30Ascription c := by
  rcases h with h14 | hmarr
  · simp [cic111Post2016Ascription, cceo29_30Ascription, h14]
  · by_cases h14 : c.ageAtBaptism ≥ 14
    · simp [cic111Post2016Ascription, cceo29_30Ascription, h14]
    · simp [cic111Post2016Ascription, cceo29_30Ascription, h14, hmarr]

/-- Exact Z3 witness **C3b** (`tools/blind_v2_report.json`): infant born to an unwed Latin
Catholic mother and an Eastern Catholic father — residual post-2016 cross-code divergence
between 2016 CIC c. 111 §1 (no unwed-mother clause → `.eastern`) and CCEO c. 29 §2 n. 1°
(*a matre non nupta natus* → `.latin`). -/
def witnessC3b_unwedParents : InterRitualLifecycleCase :=
  { ageAtBaptism := 0
    fatherCatholic := true
    fatherRite := .eastern
    motherCatholic := true
    motherRite := .latin
    parentsMarried := false
    parentsAgreeOnRite := true
    parentsAgreedRite := .eastern
    baptismMinisterRite := .latin
    chosenRiteIf14Plus := .latin
    yearsAttendingOtherRite := 0
    personSex := .male
    transferMode := .none
    transferTargetRite := .latin
    formalTransferDeclaration := false
    spouseRiteAtTransfer := .latin
    bothBishopsWrittenConsent := false
    spouseSubsequentlyDied := false
    laterSpouseRite := .latin
    ministerOrder := .lay
    ministerIncardinatedRite := .latin
    ministerHasProperDelegation := false
    ministerHasBiRitualFaculty := false
    celebratedInLatinParish := false }

/-- **Z3 Witness Replay C3b (Residual Unwed-Mother Ascription Divergence)**:
Even after 2016 *De Concordia*, an infant of an unwed Latin mother and Eastern father
diverges between CIC c. 111 §1 (`.eastern`) and CCEO c. 29 §2 n. 1° (`.latin`). -/
theorem z3_C3b_unwed_mixed_parents_ascription_divergence :
    cic111Post2016Ascription witnessC3b_unwedParents = .eastern ∧
    cceo29_30Ascription witnessC3b_unwedParents = .latin := by
  decide

/-- Exact Z3 witness **C4** (`tools/blind_v2_report.json`): two cradle Eastern Catholics
marrying in a Latin parish before a validly ordained Latin parish priest lacking Eastern
delegation (CCEO c. 830 §1) and bi-ritual faculty. -/
def witnessC4_bothEasternLatinPriest : InterRitualLifecycleCase :=
  { ageAtBaptism := 0
    fatherCatholic := true
    fatherRite := .eastern
    motherCatholic := true
    motherRite := .eastern
    parentsMarried := true
    parentsAgreeOnRite := false
    parentsAgreedRite := .eastern
    baptismMinisterRite := .latin
    chosenRiteIf14Plus := .latin
    yearsAttendingOtherRite := 80
    personSex := .male
    transferMode := .none
    transferTargetRite := .latin
    formalTransferDeclaration := false
    spouseRiteAtTransfer := .latin
    bothBishopsWrittenConsent := false
    spouseSubsequentlyDied := false
    laterSpouseRite := .eastern
    ministerOrder := .priest
    ministerIncardinatedRite := .latin
    ministerHasProperDelegation := false
    ministerHasBiRitualFaculty := false
    celebratedInLatinParish := true }

/-- **Z3 Witness Replay C4 (Both-Eastern Marriage Before Latin Priest)**: Under 2016
CIC c. 1109 and CCEO cc. 829 §1, 830 §1, a Latin parish priest without Eastern delegation
assists **INVALIDLY** (and illicitly without bi-ritual faculty) when both spouses are
Eastern Catholics. -/
theorem z3_C4_latin_priest_both_eastern_without_delegation_invalid :
    bothPartiesEastern witnessC4_bothEasternLatinPriest = true ∧
    marriageFormValid2016 witnessC4_bothEasternLatinPriest = false ∧
    biRitualLiturgyLicit witnessC4_bothEasternLatinPriest = false := by
  decide

/-! ## Intersection D: *Sede Apostolica Vacante* & Conclave Constitutional State Machine -/

/-- Senior Roman Curia offices distinguishing those that cease upon papal vacancy from the
statutory exceptions that continue (**UDG Art. 14**; ***Praedicate Evangelium* Arts. 18, 190**). -/
inductive CurialInterregnumOffice where
  | ddfPrefect
  | bishopsPrefect
  | clergyPrefect
  | signaturaPrefect
  | camerlengo
  | majorPenitentiary
  | vicarGeneralOfRome
  deriving DecidableEq, Repr, BEq

/-- Papal conclave statutory regime across three historical versions:
1. `udg1996`: John Paul II's *Universi Dominici Gregis* (Feb 22, 1996)
2. `post2007_benedictXVI`: Benedict XVI's *De aliquibus mutationibus* (June 11, 2007)
3. `post2013_normasNonnullas`: Benedict XVI's *Normas nonnullas* (Feb 22, 2013) -/
inductive ConclaveRegime where
  | udg1996
  | post2007_benedictXVI
  | post2013_normasNonnullas
  deriving DecidableEq, Repr, BEq

/-- Complete 22-field constitutional interregnum & conclave record mirroring
`IntersectionDModel` in `tools/blind_corpus_smt_v2.py`.

Verbatim Latin anchors:
- **CIC c. 332 §1**: *"Plenam et supremam in Ecclesia potestatem Romanus Pontifex obtinet
  legitima electione ab ipso acceptata una cum episcopali consecratione."*
- **CIC c. 335**: *"Sede romana vacante aut prorsus impedita, nihil innovetur in Ecclesiae
  universae regimine: serventur autem leges speciales pro iisdem adiunctis latae."*
- **CIC c. 340**: *"Si contingat Apostolicam Sedem durante Concilii celebratione vacare,
  ipso iure hoc intermittitur, donec novus Summus Pontifex illud continuari iusserit aut
  dissolverit."*
- **CIC c. 359**: *"Sede Apostolica vacante, Cardinalium Collegium ea tantum in Ecclesia
  gaudet potestate, quae in peculiari lege eidem tribuitur."* -/
structure InterregnumConclaveCase where
  apostolicSeeVacant : Bool
  ecumenicalCouncilInSession : Bool
  curialOffice : CurialInterregnumOffice
  attemptingPapalInnovation : Bool
  penitentHasReservedCensure : Bool
  internalForumPenitentiaryReq : Bool
  cardinalAgeOnVacancyDay : Nat
  daysVacancyToConclave : Nat
  cardinalTurns80BeforeConclave : Bool
  allElectorsPresent : Bool
  conclaveRegime : ConclaveRegime
  cardinalLostElectoralRight : Bool
  ballotNumber : Nat
  electorsPresent : Nat
  runoffActive : Bool
  runoffCandidatesWhoAreElectors : Nat
  votedForSimpleMajorityMode : Bool
  topCandidateVotes : Nat
  candidateIsBaptizedMale : Bool
  candidateIsAlreadyBishop : Bool
  candidateAcceptedElection : Bool
  consecrationConferredAfterAccept : Bool
  deriving DecidableEq, Repr, BEq

/-- Cardinal's age on the day the Conclave actually opens (`80` if turning 80 during the
interregnum after being 79 on vacancy day). -/
def cardinalAgeAtConclaveOpen (d : InterregnumConclaveCase) : Nat :=
  if d.cardinalTurns80BeforeConclave then 80 else d.cardinalAgeOnVacancyDay

/-- Independent atomic rule — **UDG Art. 33**: A Cardinal is a valid elector iff he had
NOT completed his 80th year on the day the Apostolic See became vacant (`< 80` on vacancy
day) and has not lost active voice. -/
def cardinalIsValidElector (d : InterregnumConclaveCase) : Bool :=
  decide (d.cardinalAgeOnVacancyDay < 80) && !d.cardinalLostElectoralRight

/-- Independent atomic rule — **UDG Art. 37 vs. 2013 *Normas nonnullas***:
- 1996 / 2007: strictly `15 ≤ days ≤ 20`.
- 2013 *Normas nonnullas*: `15 ≤ days ≤ 20`, OR earlier (`days < 15`) if all electors are present. -/
def conclaveStartTimingValid (d : InterregnumConclaveCase) : Bool :=
  let standardWindow := decide (15 ≤ d.daysVacancyToConclave ∧ d.daysVacancyToConclave ≤ 20)
  match d.conclaveRegime with
  | .post2013_normasNonnullas =>
    standardWindow || (d.allElectorsPresent && decide (d.daysVacancyToConclave < 15))
  | _ => standardWindow

/-- Independent atomic rule — **UDG Art. 14 & *Praedicate Evangelium* Art. 18**:
Upon papal vacancy, heads of Dicasteries cease office EXCEPT Camerlengo, Major
Penitentiary, and Vicar General of Rome. -/
def curialOfficeActive (d : InterregnumConclaveCase) : Bool :=
  if d.apostolicSeeVacant then
    match d.curialOffice with
    | .camerlengo | .majorPenitentiary | .vicarGeneralOfRome => true
    | .ddfPrefect | .bishopsPrefect | .clergyPrefect | .signaturaPrefect => false
  else
    true

/-- Independent atomic rule — **CIC c. 340**: An active Ecumenical Council is interrupted
*ipso iure* when the Apostolic See falls vacant. -/
def ecumenicalCouncilInterruptedIpsoIure (d : InterregnumConclaveCase) : Bool :=
  d.apostolicSeeVacant && d.ecumenicalCouncilInSession

/-- Independent atomic rule — **CIC cc. 335, 359**: Universal governance innovations are
forbidden while the Roman See is vacant. -/
def papalInnovationPermitted (d : InterregnumConclaveCase) : Bool :=
  !d.apostolicSeeVacant || !d.attemptingPapalInnovation

/-- Independent atomic rule — **UDG Art. 14, *Praedicate Evangelium* Art. 190, CIC c. 1752**:
The Major Penitentiary retains full internal-forum power to remit Apostolic-See-reserved
*latae sententiae* censures even during *sede apostolica vacante*. -/
def majorPenitentiaryCanRemitReservedCensure (d : InterregnumConclaveCase) : Bool :=
  decide (d.curialOffice = .majorPenitentiary) &&
  curialOfficeActive d &&
  d.penitentHasReservedCensure &&
  d.internalForumPenitentiaryReq

/-- **UDG Art. 75 & 2007 *De aliquibus mutationibus***: Active voting electors during a
ballot — during the post-33 two-candidate runoff, the two candidates themselves lose active
voice and cannot cast ballots. -/
def activeVotingElectors (d : InterregnumConclaveCase) : Nat :=
  if d.runoffActive then
    d.electorsPresent - d.runoffCandidatesWhoAreElectors
  else
    d.electorsPresent

/-- Independent atomic rule — **UDG Arts. 62, 75 (1996 vs. 2007 *De aliquibus mutationibus*
/ 2013 *Normas nonnullas*)**:
- Standard rule: qualified 2/3 supermajority (`3 * votes ≥ 2 * active`).
- Original 1996 UDG Art. 75 ONLY: after ballot 33, if Cardinals chose simple majority mode,
  strict absolute majority (`2 * votes > active`) sufficed.
- Post-2007 / Post-2013: permanent 2/3 supermajority ALWAYS required, even in runoff! -/
def ballotElectionValid (d : InterregnumConclaveCase) : Bool :=
  let active := activeVotingElectors d
  let twoThirds := decide (3 * d.topCandidateVotes ≥ 2 * active)
  let simpleMaj := decide (2 * d.topCandidateVotes > active)
  decide (active > 0) &&
  decide (d.topCandidateVotes ≤ active) &&
  match d.conclaveRegime with
  | .udg1996 =>
    if decide (d.ballotNumber > 33) && d.votedForSimpleMajorityMode then
      simpleMaj
    else
      twoThirds
  | .post2007_benedictXVI | .post2013_normasNonnullas =>
    twoThirds

/-- Independent atomic rule — **CIC c. 332 §1 & UDG Art. 88**:
Full and supreme pontifical power is acquired at acceptance ONLY together with episcopal
consecration (immediately if already a bishop; after consecration if a non-bishop elect). -/
def holdsFullSupremePontificalPower (d : InterregnumConclaveCase) : Bool :=
  ballotElectionValid d &&
  d.candidateIsBaptizedMale &&
  d.candidateAcceptedElection &&
  (d.candidateIsAlreadyBishop || d.consecrationConferredAfterAccept)

/-! ### Intersection D: Z3 Witness Replays & Universal Kernel Proofs -/

/-- Exact Z3 witness pair **D1** (`tools/blind_v2_report.json`): both Cardinals are 80 when
the Conclave opens on day 15, yet Cardinal A was 79 on vacancy day (valid elector) while
Cardinal B was already 80 on vacancy day (barred). -/
def witnessD1_turning80DuringInterregnum : InterregnumConclaveCase :=
  { apostolicSeeVacant := true
    ecumenicalCouncilInSession := false
    curialOffice := .ddfPrefect
    attemptingPapalInnovation := false
    penitentHasReservedCensure := false
    internalForumPenitentiaryReq := false
    cardinalAgeOnVacancyDay := 79
    daysVacancyToConclave := 15
    cardinalTurns80BeforeConclave := true
    allElectorsPresent := false
    conclaveRegime := .post2013_normasNonnullas
    cardinalLostElectoralRight := false
    ballotNumber := 34
    electorsPresent := 3
    runoffActive := false
    runoffCandidatesWhoAreElectors := 1
    votedForSimpleMajorityMode := true
    topCandidateVotes := 0
    candidateIsBaptizedMale := false
    candidateIsAlreadyBishop := false
    candidateAcceptedElection := false
    consecrationConferredAfterAccept := true }

def witnessD1_already80OnVacancyDay : InterregnumConclaveCase :=
  { witnessD1_turning80DuringInterregnum with
    cardinalAgeOnVacancyDay := 80
    cardinalTurns80BeforeConclave := false
    runoffActive := true
    runoffCandidatesWhoAreElectors := 2 }

/-- **Z3 Witness Replay D1 (UDG Art. 33 Age-80 Interregnum Boundary)**: Both Cardinals are
80 on Conclave opening day, yet only the one aged 79 on vacancy day is a valid elector. -/
theorem z3_D1_age_80_interregnum_boundary :
    cardinalAgeAtConclaveOpen witnessD1_turning80DuringInterregnum = 80 ∧
    cardinalAgeAtConclaveOpen witnessD1_already80OnVacancyDay = 80 ∧
    cardinalIsValidElector witnessD1_turning80DuringInterregnum = true ∧
    cardinalIsValidElector witnessD1_already80OnVacancyDay = false := by
  decide

/-- **Universal Z3 UNSAT Invariant D1b (UDG Art. 33)**: No Cardinal aged `≥ 80` on the day
the Apostolic See falls vacant can EVER be a valid elector. -/
theorem z3_D1b_age_80_on_vacancy_day_always_barred
    (d : InterregnumConclaveCase) (hage : d.cardinalAgeOnVacancyDay ≥ 80) :
    cardinalIsValidElector d = false := by
  have hnotlt : ¬ (d.cardinalAgeOnVacancyDay < 80) := by omega
  simp [cardinalIsValidElector, hnotlt]

/-- Exact Z3 witness pair **D2** (`tools/blind_v2_report.json`): during *sede apostolica
vacante*, the DDF Prefect ceases office while the Major Penitentiary continues and remits
a reserved *latae sententiae* censure (even while an Ecumenical Council is interrupted
*ipso iure* under CIC c. 340 and papal innovations are barred under CIC c. 335). -/
def witnessD2_ceasedDDFPrefect : InterregnumConclaveCase :=
  { apostolicSeeVacant := true
    ecumenicalCouncilInSession := true
    curialOffice := .ddfPrefect
    attemptingPapalInnovation := true
    penitentHasReservedCensure := true
    internalForumPenitentiaryReq := true
    cardinalAgeOnVacancyDay := 30
    daysVacancyToConclave := 0
    cardinalTurns80BeforeConclave := false
    allElectorsPresent := false
    conclaveRegime := .udg1996
    cardinalLostElectoralRight := false
    ballotNumber := 34
    electorsPresent := 3
    runoffActive := true
    runoffCandidatesWhoAreElectors := 1
    votedForSimpleMajorityMode := true
    topCandidateVotes := 0
    candidateIsBaptizedMale := false
    candidateIsAlreadyBishop := false
    candidateAcceptedElection := false
    consecrationConferredAfterAccept := true }

def witnessD2_continuingMajorPenitentiary : InterregnumConclaveCase :=
  { witnessD2_ceasedDDFPrefect with
    curialOffice := .majorPenitentiary
    cardinalAgeOnVacancyDay := 80
    runoffCandidatesWhoAreElectors := 2 }

/-- **Z3 Witness Replay D2 (UDG Art. 14 Curial Cessation & Major Penitentiary Continuity)**:
DDF Prefect ceases office (`false`), Ecumenical Council is suspended *ipso iure* (`true`),
universal innovations are barred (`false`), YET Major Penitentiary remains active (`true`)
and validly remits Apostolic-See-reserved internal-forum censures (`true`). -/
theorem z3_D2_curial_cessation_and_major_penitentiary_continuity :
    curialOfficeActive witnessD2_ceasedDDFPrefect = false ∧
    curialOfficeActive witnessD2_continuingMajorPenitentiary = true ∧
    ecumenicalCouncilInterruptedIpsoIure witnessD2_continuingMajorPenitentiary = true ∧
    papalInnovationPermitted witnessD2_continuingMajorPenitentiary = false ∧
    majorPenitentiaryCanRemitReservedCensure witnessD2_continuingMajorPenitentiary = true := by
  decide

/-- **Universal D2 Invariant (UDG Art. 14 & *Praedicate Evangelium* Arts. 18, 190)**:
During *sede apostolica vacante*, all four major Dicastery Prefects cease ordinary office
while the Camerlengo, Major Penitentiary, and Vicar General of Rome continue uninterrupted. -/
theorem curial_cessation_partition_sede_vacante (d : InterregnumConclaveCase)
    (hvac : d.apostolicSeeVacant = true) :
    curialOfficeActive { d with curialOffice := .ddfPrefect } = false ∧
    curialOfficeActive { d with curialOffice := .bishopsPrefect } = false ∧
    curialOfficeActive { d with curialOffice := .clergyPrefect } = false ∧
    curialOfficeActive { d with curialOffice := .signaturaPrefect } = false ∧
    curialOfficeActive { d with curialOffice := .camerlengo } = true ∧
    curialOfficeActive { d with curialOffice := .majorPenitentiary } = true ∧
    curialOfficeActive { d with curialOffice := .vicarGeneralOfRome } = true := by
  simp [curialOfficeActive, hvac]

/-- Exact Z3 witness pair **D3a** (`tools/blind_v2_report.json`): ballot 34 two-candidate
runoff with 120 electors present (118 active voters after excluding the 2 runoff candidates)
and `60` votes for the top candidate — VALID under 1996 UDG Art. 75 simple-majority rule,
INVALID under Benedict XVI's 2007 *De aliquibus mutationibus* (requiring ≥ 79/118). -/
def witnessD3a_valid1996Runoff : InterregnumConclaveCase :=
  { apostolicSeeVacant := true
    ecumenicalCouncilInSession := false
    curialOffice := .ddfPrefect
    attemptingPapalInnovation := false
    penitentHasReservedCensure := false
    internalForumPenitentiaryReq := false
    cardinalAgeOnVacancyDay := 30
    daysVacancyToConclave := 15
    cardinalTurns80BeforeConclave := false
    allElectorsPresent := false
    conclaveRegime := .udg1996
    cardinalLostElectoralRight := false
    ballotNumber := 34
    electorsPresent := 120
    runoffActive := true
    runoffCandidatesWhoAreElectors := 2
    votedForSimpleMajorityMode := true
    topCandidateVotes := 60
    candidateIsBaptizedMale := false
    candidateIsAlreadyBishop := false
    candidateAcceptedElection := false
    consecrationConferredAfterAccept := true }

def witnessD3a_invalid2007Runoff : InterregnumConclaveCase :=
  { witnessD3a_valid1996Runoff with conclaveRegime := .post2007_benedictXVI }

/-- **Z3 Witness Replay D3a (2007 *De aliquibus mutationibus* Supermajority Restoration)**:
In the exact same ballot-34 runoff (`60` of `118` active votes), election was VALID under
1996 UDG Art. 75 (`true`) yet becomes strictly INVALID under 2007 law (`false`). -/
theorem z3_D3a_2007_supermajority_restoration_contrast :
    activeVotingElectors witnessD3a_valid1996Runoff = 118 ∧
    ballotElectionValid witnessD3a_valid1996Runoff = true ∧
    ballotElectionValid witnessD3a_invalid2007Runoff = false := by
  decide

/-- **Universal Z3 UNSAT Invariant D3b (Permanent 2/3 Supermajority, 2007 / 2013)**:
Under post-2007 and post-2013 papal election law, NO ballot of ANY number (even after 33+
ballots in a two-candidate runoff) can validly elect a Roman Pontiff with fewer than 2/3
of active voting electors! -/
theorem z3_D3b_post2007_permanent_two_thirds_invariant
    (d : InterregnumConclaveCase)
    (hreg : d.conclaveRegime = .post2007_benedictXVI ∨
            d.conclaveRegime = .post2013_normasNonnullas)
    (hbelow : 3 * d.topCandidateVotes < 2 * activeVotingElectors d) :
    ballotElectionValid d = false := by
  have hnotge : ¬ (3 * d.topCandidateVotes ≥ 2 * activeVotingElectors d) := by omega
  rcases hreg with h | h <;> simp [ballotElectionValid, h, hnotge]

/-- Exact Z3 witness pair **D3c** (`tools/blind_v2_report.json`): opening the Conclave on
day 10 with all Cardinal electors present — barred pre-2013, valid under 2013 *Normas nonnullas*. -/
def witnessD3c_barredPre2013 : InterregnumConclaveCase :=
  { witnessD1_turning80DuringInterregnum with
    daysVacancyToConclave := 10
    allElectorsPresent := true
    conclaveRegime := .post2007_benedictXVI
    runoffActive := true
    runoffCandidatesWhoAreElectors := 2 }

def witnessD3c_validPost2013 : InterregnumConclaveCase :=
  { witnessD3c_barredPre2013 with
    cardinalAgeOnVacancyDay := 30
    cardinalTurns80BeforeConclave := false
    conclaveRegime := .post2013_normasNonnullas }

/-- **Z3 Witness Replay D3c (2013 *Normas nonnullas* Art. 37 Early Opening)**:
Opening on day 10 when all electors are present was invalid under pre-2013 UDG Art. 37
(`false`) and became valid under 2013 *Normas nonnullas* (`true`). -/
theorem z3_D3c_2013_normas_nonnullas_early_opening :
    conclaveStartTimingValid witnessD3c_barredPre2013 = false ∧
    conclaveStartTimingValid witnessD3c_validPost2013 = true := by
  decide

/-- Exact Z3 witness pair **D4a** (`tools/blind_v2_report.json`): validly elected candidate
(`85/120` votes) who accepts election — non-bishop awaiting consecration vs. already-consecrated
bishop acquiring full supreme pontifical power immediately upon acceptance. -/
def witnessD4a_nonBishopElect : InterregnumConclaveCase :=
  { apostolicSeeVacant := true
    ecumenicalCouncilInSession := false
    curialOffice := .ddfPrefect
    attemptingPapalInnovation := false
    penitentHasReservedCensure := false
    internalForumPenitentiaryReq := false
    cardinalAgeOnVacancyDay := 30
    daysVacancyToConclave := 15
    cardinalTurns80BeforeConclave := false
    allElectorsPresent := false
    conclaveRegime := .post2013_normasNonnullas
    cardinalLostElectoralRight := false
    ballotNumber := 5
    electorsPresent := 120
    runoffActive := false
    runoffCandidatesWhoAreElectors := 0
    votedForSimpleMajorityMode := false
    topCandidateVotes := 85
    candidateIsBaptizedMale := true
    candidateIsAlreadyBishop := false
    candidateAcceptedElection := true
    consecrationConferredAfterAccept := false }

def witnessD4a_bishopElect : InterregnumConclaveCase :=
  { witnessD4a_nonBishopElect with candidateIsAlreadyBishop := true }

/-- **Z3 Witness Replay D4a (CIC c. 332 §1 & UDG Art. 88 Non-Bishop Papal Elect Gap)**:
An already-consecrated bishop acquires full supreme pontifical power immediately at
acceptance (`true`), whereas a non-bishop elect who has accepted does NOT hold full power
(`false`) until episcopal consecration is conferred (`true` once conferred!). -/
theorem z3_D4a_non_bishop_papal_elect_power_gap :
    ballotElectionValid witnessD4a_nonBishopElect = true ∧
    holdsFullSupremePontificalPower witnessD4a_nonBishopElect = false ∧
    holdsFullSupremePontificalPower
      { witnessD4a_nonBishopElect with consecrationConferredAfterAccept := true } = true ∧
    holdsFullSupremePontificalPower witnessD4a_bishopElect = true := by
  decide

/-- **Universal Z3 UNSAT Invariant D4b (CIC c. 332 §1 & UDG Art. 88)**:
No non-bishop papal elect can EVER hold full supreme pontifical power before episcopal
consecration is conferred! -/
theorem z3_D4b_non_bishop_never_holds_power_before_consecration
    (d : InterregnumConclaveCase)
    (hnotBish : d.candidateIsAlreadyBishop = false)
    (hnotCons : d.consecrationConferredAfterAccept = false) :
    holdsFullSupremePontificalPower d = false := by
  simp [holdsFullSupremePontificalPower, hnotBish, hnotCons]

end CanonLaw.BlindDiscoveryV2
