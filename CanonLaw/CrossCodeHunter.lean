import CanonLaw.Basic

/-!
# Rung 2–3 Cross-Code Contradiction & Historical Calibration Hunter (`CanonLaw.CrossCodeHunter`)

Independent per-canon statutory formalization and exhaustive finite-state
counterexample hunter comparing the **1983 Latin Code of Canon Law** (*Codex Iuris
Canonici*, CIC) across its historical legislative versions against the **1990 Code
of Canons of the Eastern Churches** (*Codex Canonum Ecclesiarum Orientalium*, CCEO).

Unlike Rung 1 (a unified, hand-reconciled evaluator), each statutory canon is
encoded as an **independent atomic clause** directly reflecting its verbatim
official Latin text, with zero hand-smoothing of inter-code or intra-code tensions.
Exhaustive finite-state hunters then sweep the full product domain to discover
concrete counterexample witnesses automatically.

## Structure
1. **Historical Calibration A — Pre-2016 *De Concordia inter Codices* (Pope Francis, May 31, 2016):**
   - Independent encoding of **CIC c. 1108 §1 / §3** vs. **CCEO c. 828 §§1–2**
     (deacon assistance vs. *ritus sacer* priestly blessing).
   - Independent encoding of **CIC c. 111 §§1–2** vs. **CCEO c. 29 §1**
     (infant baptism ascription for mixed-rite and single-Catholic parentage).
   - Constructive proof that the hunter automatically rediscovers the exact
     historical CIC ↔ CCEO conflicts under `.v1983_original` and `.v2009_omniumInMentem`,
     and that `.v2016_deConcordia` resolves them completely (`= []`).
2. **Historical Calibration B — Pre-2009 *Omnium in Mentem* (Pope Benedict XVI, Oct 26, 2009):**
   - Independent encoding of **CIC c. 11**, **c. 1086 §1**, **c. 1091 §2**, **c. 1117**,
     and **c. 1124** with vs. without the `actu formali ab ea defecerit` clause.
   - Constructive proof that the hunter automatically rediscovers the internal
     formal-defection asymmetry under `.v1983_original` (where a formally defected
     Catholic is exempt from c. 1117 form & c. 1086 disparity of cult yet bound by
     c. 11 & c. 1091 §2 ecclesiastical impediments), and that `.v2009_omniumInMentem`
     eliminates it completely (`= []`).
3. **Live 2026 Universal Law Hunt — 4 Real Unpatched CIC 1983 ↔ CCEO 1990 Divergences:**
   - **Conflict 1**: Conditioned marriage (**CIC c. 1102 §2** vs. **CCEO c. 826**).
   - **Conflict 2**: Collateral affinity in the 2nd degree (**CIC c. 1092** vs. **CCEO c. 809 §1**).
   - **Conflict 3**: Spiritual relationship (**CIC 1983 [abolished]** vs. **CCEO c. 811 §1**).
   - **Conflict 4**: Abduction gender scope (**CIC c. 1089** *mulierem raptam* vs. **CCEO c. 806** *personam abductam*).
   - Exhaustive sweep over all **576** states (`allLiveCrossCodeScenarios_complete`)
     constructively discovering all 4 live conflicts with concrete witnesses.
4. **Verified Legislative Patch Engine (`HarmonizationPatch`):**
   - Independent patch switches (supporting both CIC→CCEO and CCEO→CIC directions)
     for all 4 divergences (`3^4 = 81` combinations).
   - Machine-checked **Patch Soundness** (any complete patch yields `= []` conflicts)
     and **Universal Zero-Regression** theorems proving divine/natural law invariants
     (impotence, prior bond, direct/sibling consanguinity), shared ecclesiastical
     invalidators, and clean unimpeded marriages are 100% invariant under EVERY patch.

Pure Lean 4 standard library; zero `sorry`, zero `admit`, zero custom axioms,
zero `native_decide`/`unsafe`/`partial`, zero warnings.
-/

namespace CanonLaw.CrossCodeHunter

open CanonLaw

/-- Constructive decidable list membership using only `DecidableEq`. -/
private def memB [DecidableEq α] (a : α) : List α → Bool
  | [] => false
  | x :: xs => decide (a = x) || memB a xs

private theorem mem_of_memB [DecidableEq α] {a : α} {l : List α} (h : memB a l = true) :
    a ∈ l := by
  induction l with
  | nil => simp [memB] at h
  | cons x xs ih =>
    simp [memB] at h
    rcases h with rfl | hxs
    · exact List.mem_cons_self
    · exact List.mem_cons_of_mem x (ih hxs)

/-! ## 1. Versioned Code Model & Verbatim Latin Traceability -/

/-- Historical legislative version of the 1983 Latin *Code of Canon Law* (CIC). -/
inductive CICVersion where
  /-- Original promulgation (Jan 25, 1983): includes `actu formali ab ea defecerit`
  in cc. 1086 §1, 1117, 1124 and pre-2016 cc. 111, 1108. -/
  | v1983_original
  /-- After *Omnium in mentem* (Oct 26, 2009): excises `actu formali ab ea defecerit`
  from cc. 1086 §1, 1117, 1124; still pre-2016 on cc. 111, 1108. -/
  | v2009_omniumInMentem
  /-- After *De concordia inter Codices* (May 31, 2016): harmonizes c. 111 §§1–2
  and adds c. 1108 §3 (*Solus sacerdos valide assistit*). Current universal law. -/
  | v2016_deConcordia
  deriving DecidableEq, Repr, BEq

/-- Catholic Church *sui iuris* ritual affiliation (CIC c. 111, CCEO cc. 27–29). -/
inductive RitualChurch where
  | latin
  | easternCatholic
  deriving DecidableEq, Repr, BEq

/-- Ecclesial and ritual status of a person across CIC 1983 and CCEO 1990. -/
inductive PartyAffiliation where
  | latinCatholic
  | easternCatholic
  | easternNonCatholic
  | westernBaptizedNonCatholic
  | unbaptized
  deriving DecidableEq, Repr, BEq

namespace PartyAffiliation

def isCatholic : PartyAffiliation → Bool
  | .latinCatholic => true
  | .easternCatholic => true
  | .easternNonCatholic => false
  | .westernBaptizedNonCatholic => false
  | .unbaptized => false

def isEastern : PartyAffiliation → Bool
  | .easternCatholic => true
  | .easternNonCatholic => true
  | .latinCatholic => false
  | .westernBaptizedNonCatholic => false
  | .unbaptized => false

def isBaptized : PartyAffiliation → Bool
  | .unbaptized => false
  | _ => true

def toRitualChurch : PartyAffiliation → Option RitualChurch
  | .latinCatholic => some .latin
  | .easternCatholic => some .easternCatholic
  | _ => none

end PartyAffiliation

/-- Verbatim Latin statutory citation record for audit traceability. -/
structure LatinCanonClause where
  code : String
  canonRef : String
  latinText : String
  deriving DecidableEq, Repr, BEq

/-- Verbatim official Latin texts of the CIC 1983 and CCEO 1990 clauses modeled
in this module. -/
def verbatimLatinSources : List LatinCanonClause :=
  [ { code := "CIC 1983 (pre-2016)"
      canonRef := "c. 111 §1"
      latinText := "Ecclesiae latinae per receptum baptismum adscribitur filius parentum, qui ad eam pertinent vel, si alteruter ad eam non pertineat, ambo concordi voluntate optaverint ut proles in Ecclesia latina baptizaretur; quodsi concors voluntas desit, Ecclesiae rituali ad quam pater pertinet adscribitur." }
  , { code := "CCEO 1990"
      canonRef := "c. 29 §1"
      latinText := "Filius, qui decimum quartum aetatis annum nondum explevit, per baptismum ascribitur Ecclesiae sui iuris, cui pater catholicus ascriptus est; si vero sola mater est catholica aut si ambo parentes concordi voluntate petunt, ascribitur Ecclesiae sui iuris, ad quam mater pertinet." }
  , { code := "CIC 1983 (2016 De concordia, Art. 6)"
      canonRef := "c. 1108 §3"
      latinText := "Solus sacerdos valide assistit matrimonio inter partes orientales vel inter partem latinam et partem orientalem sive catholicam sive non catholicam." }
  , { code := "CCEO 1990"
      canonRef := "c. 828 §§1–2"
      latinText := "Ea tantum matrimonia valida sunt, quae celebrantur ritu sacro coram Hierarcha loci vel parocho loci vel sacerdote, cui ab alterutro collata est facultas matrimonium benedicendi, et duobus saltem testibus. Sacer hic censetur ritus ipso interventu sacerdotis assistentis et benedicentis." }
  , { code := "CIC 1983 (pre-2009)"
      canonRef := "c. 1086 §1 / c. 1117 / c. 1124"
      latinText := "Auferenda proinde decernimus in eodem Codice verba: 'neque actu formali ab ea defecerit' canonis 1117, 'nec actu formali ab ea defecerit' canonis 1086 § 1, et 'quaeque nec ab ea actu formali defecerit' canonis 1124. (Omnium in mentem, 2009)" }
  , { code := "CIC 1983"
      canonRef := "c. 1102 §2"
      latinText := "Matrimonium sub condicione de praeterito vel de praesenti initum est validum vel non, prout id quod condicioni subest, exsistit vel non." }
  , { code := "CCEO 1990"
      canonRef := "c. 826"
      latinText := "Matrimonium sub condicione valide celebrari non potest." }
  , { code := "CIC 1983"
      canonRef := "c. 1092"
      latinText := "Affinitas in linea recta matrimonium dirimit in quolibet gradu." }
  , { code := "CCEO 1990"
      canonRef := "c. 809 §1"
      latinText := "Affinitas matrimonium dirimit in quolibet gradu lineae rectae et in secundo gradu lineae collateralis." }
  , { code := "CCEO 1990"
      canonRef := "c. 811 §1"
      latinText := "Ex baptismo oritur inter patrinum et baptizatum eiusque parentes cognatio spiritualis, quae matrimonium dirimit." }
  , { code := "CIC 1983"
      canonRef := "c. 1089"
      latinText := "Inter virum et mulierem raptam vel saltem detentam eo scopo, ut cum ea matrimonium contrahatur, nullum matrimonium esse potest, nisi mulier, a raptore separata et in loco tuto ac libero posita, matrimonium sponte elegerit." }
  , { code := "CCEO 1990"
      canonRef := "c. 806"
      latinText := "Cum persona abducta vel saltem retenta intuitu matrimonii cum ea celebrandi matrimonium valide celebrari non potest, nisi postea illa ab abducente vel retinente separata et in loco tuto ac libero constituta matrimonium sua sponte eligit." }
  ]

/-! ## 2. Historical Calibration A — Pre-2016 *De Concordia inter Codices* Hunter -/

/-- Sacred minister delegated to assist at a canonical wedding (CIC c. 1108 vs. CCEO c. 828). -/
inductive AssistingMinister where
  | delegatedPriest
  | delegatedDeacon
  deriving DecidableEq, Repr, BEq

/-- Mixed-rite wedding form scenario governed simultaneously by Latin and Eastern
canonical form rules (at least one Catholic party and at least one Eastern party). -/
structure MixedRiteFormScenario where
  party1 : PartyAffiliation
  party2 : PartyAffiliation
  assistant : AssistingMinister
  deriving DecidableEq, Repr, BEq

/-- Independent atomic clause for **CIC c. 1108**:
- Pre-2016 (`.v1983_original`, `.v2009_omniumInMentem`): c. 1108 §1 permits
  either a delegated priest *or* a delegated deacon (`sacerdote vel diacono`).
- Post-2016 (`.v2016_deConcordia`, Art. 6): newly inserted **c. 1108 §3**
  (*Solus sacerdos valide assistit*) requires a priest whenever an Eastern party
  (Catholic or non-Catholic) is involved. -/
def cic1108_formValid (ver : CICVersion) (s : MixedRiteFormScenario) : Validity :=
  match ver with
  | .v1983_original | .v2009_omniumInMentem =>
    -- Literal pre-2016 CIC c. 1108 §1: priest OR deacon validly assists.
    .valid
  | .v2016_deConcordia =>
    -- Post-2016 CIC c. 1108 §3: only a priest validly assists when an Eastern party is involved.
    if s.party1.isEastern || s.party2.isEastern then
      match s.assistant with
      | .delegatedPriest => .valid
      | .delegatedDeacon => .invalid
    else
      .valid

/-- Independent atomic clause for **CCEO c. 828 §§1–2** (*ritus sacer*):
whenever an Eastern party is involved, only a priest imparting the sacred blessing
validly assists; a deacon lacks capacity to impart the *ritus sacer*. -/
def cceo828_formValid (s : MixedRiteFormScenario) : Validity :=
  if s.party1.isEastern || s.party2.isEastern then
    match s.assistant with
    | .delegatedPriest => .valid
    | .delegatedDeacon => .invalid
  else
    .valid

/-- Parental agreement regarding the Church *sui iuris* of infant baptism
(CIC c. 111 vs. CCEO c. 29 §1). -/
inductive ParentAscriptionAgreement where
  | noAgreement
  | agreeLatin
  | agreeEastern
  deriving DecidableEq, Repr, BEq

/-- Ritual ascription outcome for an infant under age 14 at baptism. -/
inductive AscriptionResult where
  | ascribed (church : RitualChurch)
  /-- Pre-2016 CIC c. 111 §1 literal fallback *"Ecclesiae rituali ad quam pater pertinet"*
  when the father is non-Catholic (belongs to no Catholic Church *sui iuris*). -/
  | indeterminateNonCatholicFather
  deriving DecidableEq, Repr, BEq

/-- Infant baptism ascription scenario (where at least one parent is Catholic). -/
structure InfantAscriptionScenario where
  father : PartyAffiliation
  mother : PartyAffiliation
  agreement : ParentAscriptionAgreement
  deriving DecidableEq, Repr, BEq

/-- Independent atomic clause for **CIC c. 111**:
- Pre-2016 (`.v1983_original`, `.v2009_omniumInMentem`): literal Latin c. 111 §1
  ascribes to the Latin Church if both belong to it OR (one belongs to it and
  both mutually opt for Latin); otherwise (*quodsi concors voluntas desit*)
  falls back strictly to the ritual Church of the **father** — creating BOTH
  (a) a conflict with CCEO c. 29 §1 when a Latin father + Eastern Catholic mother
  agree on Eastern baptism, AND (b) an indeterminate/null fallback when only the
  mother is Catholic and no mutual Latin opt-in occurred.
- Post-2016 (`.v2016_deConcordia`, Art. 1): adds **c. 111 §2** (single Catholic
  parent determines ascription) and aligns inter-ritual mutual agreement with
  CCEO c. 29 §1. -/
def cic111_ascription (ver : CICVersion) (s : InfantAscriptionScenario) : AscriptionResult :=
  match ver with
  | .v1983_original | .v2009_omniumInMentem =>
    if s.father = .latinCatholic && s.mother = .latinCatholic then
      .ascribed .latin
    else if (s.father = .latinCatholic || s.mother = .latinCatholic) &&
            s.agreement = .agreeLatin then
      .ascribed .latin
    else
      match s.father.toRitualChurch with
      | some ch => .ascribed ch
      | none => .indeterminateNonCatholicFather
  | .v2016_deConcordia =>
    if s.father.isCatholic && !s.mother.isCatholic then
      match s.father.toRitualChurch with
      | some ch => .ascribed ch
      | none => .indeterminateNonCatholicFather
    else if !s.father.isCatholic && s.mother.isCatholic then
      match s.mother.toRitualChurch with
      | some ch => .ascribed ch
      | none => .indeterminateNonCatholicFather
    else
      -- Both parents are Catholic: mutual agreement for mother's Church overrides paternal default.
      match s.mother.toRitualChurch, s.agreement with
      | some .latin, .agreeLatin => .ascribed .latin
      | some .easternCatholic, .agreeEastern => .ascribed .easternCatholic
      | _, _ =>
        match s.father.toRitualChurch with
        | some ch => .ascribed ch
        | none => .indeterminateNonCatholicFather

/-- Independent atomic clause for **CCEO c. 29 §1**:
- If only the mother is Catholic (*si vero sola mater est catholica*), the child
  is ascribed to the mother's Church *sui iuris*.
- If only the father is Catholic, the child is ascribed to the father's Church.
- If both parents are Catholic, the child follows the father's Church unless both
  by mutual agreement request the mother's Church (*aut si ambo parentes concordi
  voluntate petunt, ascribitur Ecclesiae sui iuris, ad quam mater pertinet*). -/
def cceo29_ascription (s : InfantAscriptionScenario) : AscriptionResult :=
  if !s.father.isCatholic && s.mother.isCatholic then
    match s.mother.toRitualChurch with
    | some ch => .ascribed ch
    | none => .indeterminateNonCatholicFather
  else if s.father.isCatholic && !s.mother.isCatholic then
    match s.father.toRitualChurch with
    | some ch => .ascribed ch
    | none => .indeterminateNonCatholicFather
  else
    match s.mother.toRitualChurch, s.agreement with
    | some .latin, .agreeLatin => .ascribed .latin
    | some .easternCatholic, .agreeEastern => .ascribed .easternCatholic
    | _, _ =>
      match s.father.toRitualChurch with
      | some ch => .ascribed ch
      | none => .indeterminateNonCatholicFather

/-- Structured witness discovered by the Calibration A (*De Concordia*) hunter. -/
inductive DeConcordiaConflict where
  | deaconAssistanceConflict
      (scenario : MixedRiteFormScenario)
      (cicResult : Validity)
      (cceoResult : Validity)
  | infantAscriptionConflict
      (scenario : InfantAscriptionScenario)
      (cicResult : AscriptionResult)
      (cceoResult : AscriptionResult)
  deriving DecidableEq, Repr, BEq

/-- All 5 party affiliations enumerated exhaustively. -/
def allPartyAffiliations : List PartyAffiliation :=
  [.latinCatholic, .easternCatholic, .easternNonCatholic, .westernBaptizedNonCatholic, .unbaptized]

/-- Exhaustive finite search domain for mixed-rite canonical form scenarios
(every pair with at least one Catholic party and at least one Eastern party, across
both delegated priest and delegated deacon). -/
def allMixedRiteFormScenarios : List MixedRiteFormScenario :=
  (allPartyAffiliations.flatMap fun p1 =>
    allPartyAffiliations.flatMap fun p2 =>
      if (p1.isCatholic || p2.isCatholic) && (p1.isEastern || p2.isEastern) then
        [⟨p1, p2, .delegatedPriest⟩, ⟨p1, p2, .delegatedDeacon⟩]
      else [])

/-- Exhaustive finite search domain for infant baptism ascription scenarios
(every parent pair with at least one Catholic parent, across all 3 agreement states). -/
def allInfantAscriptionScenarios : List InfantAscriptionScenario :=
  allPartyAffiliations.flatMap fun f =>
    allPartyAffiliations.flatMap fun m =>
      if f.isCatholic || m.isCatholic then
        [⟨f, m, .noAgreement⟩, ⟨f, m, .agreeLatin⟩, ⟨f, m, .agreeEastern⟩]
      else []

/-- Exhaustive Calibration A hunter: sweeps BOTH `allMixedRiteFormScenarios`
(CIC c. 1108 vs. CCEO c. 828) and `allInfantAscriptionScenarios`
(CIC c. 111 vs. CCEO c. 29 §1) for a given `CICVersion`. -/
def huntDeConcordiaConflicts (ver : CICVersion) : List DeConcordiaConflict :=
  let formConflicts :=
    allMixedRiteFormScenarios.filterMap fun s =>
      let rCIC := cic1108_formValid ver s
      let rCCEO := cceo828_formValid s
      if rCIC ≠ rCCEO then
        some (.deaconAssistanceConflict s rCIC rCCEO)
      else
        none
  let ascriptionConflicts :=
    allInfantAscriptionScenarios.filterMap fun s =>
      let rCIC := cic111_ascription ver s
      let rCCEO := cceo29_ascription s
      if rCIC ≠ rCCEO then
        some (.infantAscriptionConflict s rCIC rCCEO)
      else
        none
  formConflicts ++ ascriptionConflicts

/-! ### 2.1 Calibration A Theorems (Pre-2016 Rediscovery & 2016 Resolution) -/

/-- **Calibration A Witness 1 (Pre-2016 Deacon Conflict):** Under `.v2009_omniumInMentem`
(before *De concordia inter Codices*), the hunter automatically discovers that a
Latin Catholic marrying an Eastern Catholic before a delegated Latin deacon is
ruled `.valid` by CIC c. 1108 §1 yet `.invalid` by CCEO c. 828 §§1–2. -/
theorem calibrationA_rediscovers_pre2016_deacon_conflict :
    DeConcordiaConflict.deaconAssistanceConflict
      ⟨.latinCatholic, .easternCatholic, .delegatedDeacon⟩ .valid .invalid ∈
      huntDeConcordiaConflicts .v2009_omniumInMentem :=
  mem_of_memB (by decide)

/-- **Calibration A Witness 2 (Pre-2016 Mixed-Rite Ascription Conflict):** Under
`.v2009_omniumInMentem`, when a Latin Catholic father and an Eastern Catholic
mother mutually agree on Eastern baptism, CIC c. 111 §1 literally ascribes the
infant to `.latin` while CCEO c. 29 §1 ascribes the infant to `.easternCatholic`. -/
theorem calibrationA_rediscovers_pre2016_mixedRite_ascription_conflict :
    DeConcordiaConflict.infantAscriptionConflict
      ⟨.latinCatholic, .easternCatholic, .agreeEastern⟩
      (.ascribed .latin) (.ascribed .easternCatholic) ∈
      huntDeConcordiaConflicts .v2009_omniumInMentem :=
  mem_of_memB (by decide)

/-- **Calibration A Witness 3 (Pre-2016 Single Catholic Mother Lacuna):** Under
`.v2009_omniumInMentem`, when an unbaptized father and an Eastern Catholic mother
have no mutual Latin opt-in, pre-2016 CIC c. 111 §1 falls back to the non-Catholic
father (`.indeterminateNonCatholicFather`) while CCEO c. 29 §1 ascribes the child
to `.easternCatholic`. -/
theorem calibrationA_rediscovers_pre2016_singleMother_ascription_conflict :
    DeConcordiaConflict.infantAscriptionConflict
      ⟨.unbaptized, .easternCatholic, .noAgreement⟩
      .indeterminateNonCatholicFather (.ascribed .easternCatholic) ∈
      huntDeConcordiaConflicts .v2009_omniumInMentem :=
  mem_of_memB (by decide)

/-- **Calibration A Resolution (*De concordia inter Codices*, May 31, 2016):**
Switching to `.v2016_deConcordia` reduces the exhaustive hunter to zero conflicts
across EVERY mixed-rite form and infant ascription scenario (`= []`). -/
theorem calibrationA_deConcordia2016_eliminates_all_conflicts :
    huntDeConcordiaConflicts .v2016_deConcordia = [] := by
  decide

/-- Universal symbolic confirmation of Calibration A resolution across all
`MixedRiteFormScenario` and `InfantAscriptionScenario` values. -/
theorem calibrationA_deConcordia2016_universal_agreement
    (sf : MixedRiteFormScenario) (sa : InfantAscriptionScenario) :
    cic1108_formValid .v2016_deConcordia sf = cceo828_formValid sf ∧
    cic111_ascription .v2016_deConcordia sa = cceo29_ascription sa := by
  constructor
  · cases sf with
    | mk p1 p2 a =>
      cases p1 <;> cases p2 <;> cases a <;> rfl
  · cases sa with
    | mk f m ag =>
      cases f <;> cases m <;> cases ag <;> rfl

/-! ## 3. Historical Calibration B — Pre-2009 *Omnium in Mentem* Defection Asymmetry Hunter -/

/-- Scenario testing the internal coherence of CIC 1983 clauses regarding a person
baptized in or received into the Catholic Church who later executed a formal act
of defection (*actus formalis defectionis ab Ecclesia catholica*). -/
structure DefectionScenario where
  party1BaptizedOrReceivedCatholic : Bool
  party1FormallyDefected : Bool
  party2Affiliation : PartyAffiliation
  hasFourthDegreeCollateralConsanguinity : Bool
  civilCeremonyOnly : Bool
  deriving DecidableEq, Repr, BEq

/-- Independent atomic clause for **CIC c. 11** (*Legibus mere ecclesiasticis
tenentur baptizati in Ecclesia catholica vel in eandem recepti...*): c. 11 NEVER
contained a formal-defection carve-out. -/
def cic11_subjectedToEcclesiasticalLaw (s : DefectionScenario) : Bool :=
  s.party1BaptizedOrReceivedCatholic || s.party2Affiliation.isCatholic

/-- Independent atomic clause for **CIC c. 1091 §2** (3rd/4th-degree collateral
consanguinity, an ecclesiastical impediment governed by c. 11 with NO formal-defection
carve-out in any version of CIC 1983). -/
def cic1091_fourthDegConsanguinityBinds (s : DefectionScenario) : Bool :=
  s.hasFourthDegreeCollateralConsanguinity && cic11_subjectedToEcclesiasticalLaw s

/-- Independent atomic clause for **CIC c. 1086 §1** (disparity of cult):
- `.v1983_original`: contained `nec actu formali ab ea defecerit` (exempted formally
  defected Catholics!).
- `.v2009_omniumInMentem` & `.v2016_deConcordia`: clause deleted by Art. 3 of
  *Omnium in mentem*. -/
def cic1086_disparityOfCultBinds (ver : CICVersion) (s : DefectionScenario) : Bool :=
  let p1CountsAsCatholic :=
    match ver with
    | .v1983_original => s.party1BaptizedOrReceivedCatholic && !s.party1FormallyDefected
    | .v2009_omniumInMentem | .v2016_deConcordia => s.party1BaptizedOrReceivedCatholic
  p1CountsAsCatholic && !s.party2Affiliation.isBaptized

/-- Independent atomic clause for **CIC c. 1117** (obligation of canonical form):
- `.v1983_original`: contained `neque actu formali ab ea defecerit`.
- `.v2009_omniumInMentem` & `.v2016_deConcordia`: clause deleted by Art. 4 of
  *Omnium in mentem*. -/
def cic1117_canonicalFormBinds (ver : CICVersion) (s : DefectionScenario) : Bool :=
  let p1CountsAsCatholic :=
    match ver with
    | .v1983_original => s.party1BaptizedOrReceivedCatholic && !s.party1FormallyDefected
    | .v2009_omniumInMentem | .v2016_deConcordia => s.party1BaptizedOrReceivedCatholic
  p1CountsAsCatholic || s.party2Affiliation.isCatholic

/-- Independent atomic clause for **CIC c. 1124** (mixed-marriage permission):
- `.v1983_original`: contained `quaeque nec ab ea actu formali defecerit`.
- `.v2009_omniumInMentem` & `.v2016_deConcordia`: clause deleted by Art. 5 of
  *Omnium in mentem*. -/
def cic1124_mixedMarriageBinds (ver : CICVersion) (s : DefectionScenario) : Bool :=
  let p1CountsAsCatholic :=
    match ver with
    | .v1983_original => s.party1BaptizedOrReceivedCatholic && !s.party1FormallyDefected
    | .v2009_omniumInMentem | .v2016_deConcordia => s.party1BaptizedOrReceivedCatholic
  p1CountsAsCatholic && !s.party2Affiliation.isCatholic && s.party2Affiliation.isBaptized

/-- Internal statutory asymmetry witness discovered when the exact same Catholic
party is simultaneously treated as subject to ecclesiastical marriage law under
cc. 11 & 1091 §2 yet exempted as non-Catholic under c. 1117 (and c. 1086 §1 / c. 1124). -/
structure DefectionAsymmetryWitness where
  scenario : DefectionScenario
  boundByC11AndC1091 : Bool
  boundByC1117Form : Bool
  boundByC1086Disparity : Bool
  boundByC1124Mixed : Bool
  deriving DecidableEq, Repr, BEq

/-- Exhaustive finite domain of formal-defection scenarios (every combination of
Catholic baptism, formal defection, partner affiliation, 4th-degree consanguinity,
and civil-only ceremony). -/
def allDefectionScenarios : List DefectionScenario :=
  [false, true].flatMap fun cath =>
    [false, true].flatMap fun defected =>
      allPartyAffiliations.flatMap fun p2 =>
        [false, true].flatMap fun cousins =>
          [false, true].map fun civil =>
            ⟨cath, defected, p2, cousins, civil⟩

/-- Exhaustive Calibration B hunter: detects every scenario where c. 11 subjects
the marriage to ecclesiastical law (e.g. binding the party under c. 1091 §2) while
c. 1117 simultaneously treats the exact same couple as exempt from Catholic form
(and c. 1086 §1 / c. 1124 diverge accordingly). -/
def huntDefectionAsymmetry (ver : CICVersion) : List DefectionAsymmetryWitness :=
  allDefectionScenarios.filterMap fun s =>
    let b11 := cic11_subjectedToEcclesiasticalLaw s
    let b1091 := cic1091_fourthDegConsanguinityBinds s
    let b1117 := cic1117_canonicalFormBinds ver s
    let b1086 := cic1086_disparityOfCultBinds ver s
    let b1124 := cic1124_mixedMarriageBinds ver s
    -- Asymmetry: c. 11 subjects the couple to ecclesiastical marriage law, yet c. 1117 exempts them!
    if b11 ≠ b1117 then
      some ⟨s, b11 && b1091, b1117, b1086, b1124⟩
    else
      none

/-! ### 3.1 Calibration B Theorems (Pre-2009 Rediscovery & 2009 Resolution) -/

/-- **Calibration B Witness (Pre-2009 Formal Defection Asymmetry):** Under
`.v1983_original`, a baptized Catholic who formally defected (`true`) marrying an
unbaptized first cousin in a civil ceremony is simultaneously STILL bound by c. 11
and c. 1091 §2 (`true`), yet EXEMPT from c. 1117 canonical form (`false`) and
c. 1086 §1 disparity of cult (`false`). -/
theorem calibrationB_rediscovers_pre2009_defection_asymmetry :
    DefectionAsymmetryWitness.mk
      ⟨true, true, .unbaptized, true, true⟩
      true false false false ∈
      huntDefectionAsymmetry .v1983_original :=
  mem_of_memB (by decide)

/-- **Calibration B Resolution (*Omnium in mentem*, Oct 26, 2009):** Deleting the
`actu formali ab ea defecerit` clauses in `.v2009_omniumInMentem` (and `.v2016_deConcordia`)
eliminates 100% of formal-defection asymmetries across the entire search space (`= []`). -/
theorem calibrationB_omniumInMentem2009_eliminates_all_asymmetries :
    huntDefectionAsymmetry .v2009_omniumInMentem = [] ∧
    huntDefectionAsymmetry .v2016_deConcordia = [] := by
  decide

/-- Universal symbolic confirmation: post-2009, c. 1117 scope matches c. 11
subjection identically for every `DefectionScenario`. -/
theorem calibrationB_post2009_c11_c1117_coherence (s : DefectionScenario) :
    cic1117_canonicalFormBinds .v2009_omniumInMentem s = cic11_subjectedToEcclesiasticalLaw s ∧
    cic1117_canonicalFormBinds .v2016_deConcordia s = cic11_subjectedToEcclesiasticalLaw s := by
  simp [cic1117_canonicalFormBinds, cic11_subjectedToEcclesiasticalLaw]

/-! ## 4. Live 2026 Universal Law Hunt — 4 Real Unpatched CIC 1983 ↔ CCEO 1990 Divergences -/

/-- Condition attached to matrimonial consent (CIC c. 1102 §§1–2 vs. CCEO c. 826). -/
inductive ConditionClause where
  | none
  /-- Future condition: invalid in BOTH CIC c. 1102 §1 and CCEO c. 826. -/
  | future
  /-- Past/present condition that IS fulfilled: **VALID** in CIC c. 1102 §2,
  **INVALID** in CCEO c. 826! -/
  | pastOrPresentTrue
  /-- Past/present condition that is NOT fulfilled: invalid in BOTH Codes. -/
  | pastOrPresentFalse
  deriving DecidableEq, Repr, BEq

/-- Affinity relation arising from a prior valid marriage (CIC c. 1092 vs. CCEO c. 809 §1). -/
inductive AffinityClause where
  | none
  /-- Direct-line affinity (e.g. step-parent/child, parent-in-law): invalid in BOTH Codes. -/
  | directLine
  /-- 2nd-degree collateral affinity (e.g. deceased spouse's sibling): **VALID** in
  CIC c. 1092 (abolished 1983), **INVALID** in CCEO c. 809 §1! -/
  | collateralSecondDegree
  deriving DecidableEq, Repr, BEq

/-- Abduction/detention relation with view to marriage (CIC c. 1089 vs. CCEO c. 806). -/
inductive AbductionClause where
  | none
  /-- Man abducts/detains woman: invalid in BOTH CIC c. 1089 and CCEO c. 806. -/
  | manAbductsWoman
  /-- Woman abducts/detains man: **NOT captured** by literal Latin CIC c. 1089
  (*inter virum et mulierem raptam*), **INVALID** under CCEO c. 806 (*cum persona abducta*)! -/
  | womanAbductsMan
  deriving DecidableEq, Repr, BEq

/-- Unified finite-domain matrimonial scenario spanning divine/natural law invariants
and all four live 2026 CIC 1983 ↔ CCEO 1990 statutory divergences (576 total states). -/
structure CrossCodeScenario where
  /-- Divine/natural law (CIC c. 1084 §1 / CCEO c. 801 §1): antecedent perpetual impotence. -/
  hasImpotence : Bool := false
  /-- Divine/natural law (CIC c. 1085 §1 / CCEO c. 802 §1): existing prior valid bond. -/
  hasPriorBond : Bool := false
  /-- Divine/natural law & never-dispensable (CIC c. 1091, c. 1078 §3 / CCEO c. 808):
  direct-line or 2nd-degree collateral (sibling) consanguinity. -/
  hasDirectOrSiblingConsanguinity : Bool := false
  /-- Conflict 1: Conditioned consent (CIC c. 1102 §§1–2 vs. CCEO c. 826). -/
  condition : ConditionClause := .none
  /-- Conflict 2: Affinity (CIC c. 1092 vs. CCEO c. 809 §1). -/
  affinity : AffinityClause := .none
  /-- Conflict 3: Spiritual relationship between baptismal sponsor and godchild or
  godchild's parent (abolished in CIC 1983 vs. diriment impediment in CCEO c. 811 §1). -/
  hasSpiritualRelationship : Bool := false
  /-- Conflict 4: Abduction gender scope (CIC c. 1089 vs. CCEO c. 806). -/
  abduction : AbductionClause := .none
  deriving DecidableEq, Repr, BEq

/-- Classification tag for the 4 live 2026 CIC 1983 ↔ CCEO 1990 conflicts. -/
inductive LiveConflictKind where
  | conditionedMarriage_CIC1102_vs_CCEO826
  | collateralAffinity2nd_CIC1092_vs_CCEO809
  | spiritualRelationship_CIC_vs_CCEO811
  | abductionGenderScope_CIC1089_vs_CCEO806
  deriving DecidableEq, Repr, BEq

/-! ### 4.1 Independent Atomic Clause Encoders (Unpatched Live 2026 Law) -/

/-- Divine/natural law validity barrier shared identically by CIC 1983 and CCEO 1990
(impotence, prior bond, direct/sibling consanguinity). -/
def passesDivineLawBarriers (s : CrossCodeScenario) : Bool :=
  !s.hasImpotence && !s.hasPriorBond && !s.hasDirectOrSiblingConsanguinity

/-- Independent atomic **CIC 1983 c. 1102 §§1–2** clause. -/
def cic1102_conditionValid (c : ConditionClause) : Bool :=
  match c with
  | .none => true
  | .pastOrPresentTrue => true
  | .pastOrPresentFalse => false
  | .future => false

/-- Independent atomic **CCEO 1990 c. 826** clause (*Matrimonium sub condicione
valide celebrari non potest*). -/
def cceo826_conditionValid (c : ConditionClause) : Bool :=
  match c with
  | .none => true
  | _ => false

/-- Independent atomic **CIC 1983 c. 1092** clause (direct line only). -/
def cic1092_affinityValid (a : AffinityClause) : Bool :=
  match a with
  | .none => true
  | .collateralSecondDegree => true
  | .directLine => false

/-- Independent atomic **CCEO 1990 c. 809 §1** clause (direct line AND 2nd-degree collateral). -/
def cceo809_affinityValid (a : AffinityClause) : Bool :=
  match a with
  | .none => true
  | .directLine => false
  | .collateralSecondDegree => false

/-- Independent atomic **CIC 1983** spiritual-relationship clause (impediment abolished in 1983). -/
def cic_spiritualRelationshipValid (_hasRel : Bool) : Bool :=
  true

/-- Independent atomic **CCEO 1990 c. 811 §1** spiritual-relationship clause. -/
def cceo811_spiritualRelationshipValid (hasRel : Bool) : Bool :=
  !hasRel

/-- Independent atomic **CIC 1983 c. 1089** clause (*inter virum et mulierem raptam*). -/
def cic1089_abductionValid (ab : AbductionClause) : Bool :=
  match ab with
  | .none => true
  | .manAbductsWoman => false
  | .womanAbductsMan => true

/-- Independent atomic **CCEO 1990 c. 806** clause (*cum persona abducta*). -/
def cceo806_abductionValid (ab : AbductionClause) : Bool :=
  match ab with
  | .none => true
  | .manAbductsWoman => false
  | .womanAbductsMan => false

/-- Current live 2026 **CIC 1983** validity evaluator composed strictly from the
independent atomic CIC clauses. -/
def evalCICLive (s : CrossCodeScenario) : Validity :=
  if passesDivineLawBarriers s &&
     cic1102_conditionValid s.condition &&
     cic1092_affinityValid s.affinity &&
     cic_spiritualRelationshipValid s.hasSpiritualRelationship &&
     cic1089_abductionValid s.abduction then
    .valid
  else
    .invalid

/-- Current live 2026 **CCEO 1990** validity evaluator composed strictly from the
independent atomic CCEO clauses. -/
def evalCCEOLive (s : CrossCodeScenario) : Validity :=
  if passesDivineLawBarriers s &&
     cceo826_conditionValid s.condition &&
     cceo809_affinityValid s.affinity &&
     cceo811_spiritualRelationshipValid s.hasSpiritualRelationship &&
     cceo806_abductionValid s.abduction then
    .valid
  else
    .invalid

/-- Diagnoses which of the 4 live 2026 divergences fire on scenario `s`. -/
def diagnoseLiveDivergences (s : CrossCodeScenario) : List LiveConflictKind :=
  (if cic1102_conditionValid s.condition ≠ cceo826_conditionValid s.condition then
     [.conditionedMarriage_CIC1102_vs_CCEO826] else []) ++
  (if cic1092_affinityValid s.affinity ≠ cceo809_affinityValid s.affinity then
     [.collateralAffinity2nd_CIC1092_vs_CCEO809] else []) ++
  (if cic_spiritualRelationshipValid s.hasSpiritualRelationship ≠
      cceo811_spiritualRelationshipValid s.hasSpiritualRelationship then
     [.spiritualRelationship_CIC_vs_CCEO811] else []) ++
  (if cic1089_abductionValid s.abduction ≠ cceo806_abductionValid s.abduction then
     [.abductionGenderScope_CIC1089_vs_CCEO806] else [])

/-- Concrete counterexample conflict record produced by the live 2026 hunter. -/
structure CrossCodeConflict where
  scenario : CrossCodeScenario
  cicVerdict : Validity
  cceoVerdict : Validity
  causes : List LiveConflictKind
  deriving DecidableEq, Repr, BEq

/-- All `4 × 3 × 2 × 3 = 72` ecclesiastical-clause combinations for fixed
divine-law barrier flags. -/
def ecclesiasticalSlice (imp bond cons : Bool) : List CrossCodeScenario :=
  [ConditionClause.none, .future, .pastOrPresentTrue, .pastOrPresentFalse].flatMap fun cond =>
    [AffinityClause.none, .directLine, .collateralSecondDegree].flatMap fun aff =>
      [false, true].flatMap fun spir =>
        [AbductionClause.none, .manAbductsWoman, .womanAbductsMan].map fun abd =>
          { hasImpotence := imp
            hasPriorBond := bond
            hasDirectOrSiblingConsanguinity := cons
            condition := cond
            affinity := aff
            hasSpiritualRelationship := spir
            abduction := abd }

/-- Exhaustive enumeration of ALL `2 × 2 × 2 × 72 = 576` possible
`CrossCodeScenario` states. -/
def allLiveCrossCodeScenarios : List CrossCodeScenario :=
  [false, true].flatMap fun imp =>
    [false, true].flatMap fun bond =>
      [false, true].flatMap fun cons =>
        ecclesiasticalSlice imp bond cons

/-- **Search-Space Completeness Theorem:** `allLiveCrossCodeScenarios` is 100%
exhaustive — EVERY possible `CrossCodeScenario` value belongs to it! -/
theorem allLiveCrossCodeScenarios_complete (s : CrossCodeScenario) :
    s ∈ allLiveCrossCodeScenarios := by
  cases s with
  | mk imp bond cons cond aff spir abd =>
    unfold allLiveCrossCodeScenarios ecclesiasticalSlice
    rw [List.mem_flatMap]; refine ⟨imp, by cases imp <;> simp, ?_⟩
    rw [List.mem_flatMap]; refine ⟨bond, by cases bond <;> simp, ?_⟩
    rw [List.mem_flatMap]; refine ⟨cons, by cases cons <;> simp, ?_⟩
    rw [List.mem_flatMap]; refine ⟨cond, by cases cond <;> simp, ?_⟩
    rw [List.mem_flatMap]; refine ⟨aff, by cases aff <;> simp, ?_⟩
    rw [List.mem_flatMap]; refine ⟨spir, by cases spir <;> simp, ?_⟩
    rw [List.mem_map]; exact ⟨abd, by cases abd <;> simp, rfl⟩

/-- Exact cardinality of each ecclesiastical slice (`72` states). -/
theorem ecclesiasticalSlice_length (imp bond cons : Bool) :
    (ecclesiasticalSlice imp bond cons).length = 72 := by
  cases imp <;> cases bond <;> cases cons <;> decide

/-- Exact cardinality of the exhaustive search space (`576` states). -/
theorem allLiveCrossCodeScenarios_length :
    allLiveCrossCodeScenarios.length = 576 := by
  unfold allLiveCrossCodeScenarios
  simp [ecclesiasticalSlice_length]

/-- Exhaustive live 2026 cross-code hunter: sweeps all 576 states and reports
every concrete scenario where CIC 1983 and CCEO 1990 return opposite validity verdicts. -/
def huntLiveCrossCodeConflicts : List CrossCodeConflict :=
  allLiveCrossCodeScenarios.filterMap fun s =>
    let rCIC := evalCICLive s
    let rCCEO := evalCCEOLive s
    if rCIC ≠ rCCEO then
      some ⟨s, rCIC, rCCEO, diagnoseLiveDivergences s⟩
    else
      none

/-! ### 4.2 Concrete Pure Witnesses for All 4 Live 2026 Conflicts -/

/-- Pure witness 1: Past/present true condition (`CIC c. 1102 §2` valid vs. `CCEO c. 826` invalid). -/
def witnessConditionedMarriage : CrossCodeScenario :=
  { condition := .pastOrPresentTrue }

/-- Pure witness 2: 2nd-degree collateral affinity (`CIC c. 1092` valid vs. `CCEO c. 809 §1` invalid). -/
def witnessCollateralAffinity : CrossCodeScenario :=
  { affinity := .collateralSecondDegree }

/-- Pure witness 3: Spiritual relationship (`CIC 1983` valid vs. `CCEO c. 811 §1` invalid). -/
def witnessSpiritualRelationship : CrossCodeScenario :=
  { hasSpiritualRelationship := true }

/-- Pure witness 4: Woman abducts man (`CIC c. 1089` valid vs. `CCEO c. 806` invalid). -/
def witnessAbductionGenderScope : CrossCodeScenario :=
  { abduction := .womanAbductsMan }

/-- **Live Conflict 1 Discovered (`CIC c. 1102 §2` vs. `CCEO c. 826`):**
Automatically hunted with concrete witness `witnessConditionedMarriage`. -/
theorem live_conflict1_conditioned_marriage_discovered :
    CrossCodeConflict.mk witnessConditionedMarriage .valid .invalid
      [.conditionedMarriage_CIC1102_vs_CCEO826] ∈ huntLiveCrossCodeConflicts :=
  mem_of_memB (by decide)

/-- **Live Conflict 2 Discovered (`CIC c. 1092` vs. `CCEO c. 809 §1`):**
Automatically hunted with concrete witness `witnessCollateralAffinity`. -/
theorem live_conflict2_collateral_affinity_discovered :
    CrossCodeConflict.mk witnessCollateralAffinity .valid .invalid
      [.collateralAffinity2nd_CIC1092_vs_CCEO809] ∈ huntLiveCrossCodeConflicts :=
  mem_of_memB (by decide)

/-- **Live Conflict 3 Discovered (`CIC 1983 [abolished]` vs. `CCEO c. 811 §1`):**
Automatically hunted with concrete witness `witnessSpiritualRelationship`. -/
theorem live_conflict3_spiritual_relationship_discovered :
    CrossCodeConflict.mk witnessSpiritualRelationship .valid .invalid
      [.spiritualRelationship_CIC_vs_CCEO811] ∈ huntLiveCrossCodeConflicts :=
  mem_of_memB (by decide)

/-- **Live Conflict 4 Discovered (`CIC c. 1089` vs. `CCEO c. 806`):**
Automatically hunted with concrete witness `witnessAbductionGenderScope`. -/
theorem live_conflict4_abduction_gender_discovered :
    CrossCodeConflict.mk witnessAbductionGenderScope .valid .invalid
      [.abductionGenderScope_CIC1089_vs_CCEO806] ∈ huntLiveCrossCodeConflicts :=
  mem_of_memB (by decide)

/-- Exact exhaustive conflict count across all 576 live 2026 states: exactly **15**
distinct valid-vs-invalid divergence states (4 pure single-cause witnesses + 11
compound multi-cause interactions, all occurring strictly when divine-law barriers hold). -/
theorem huntLiveCrossCodeConflicts_exact_count :
    huntLiveCrossCodeConflicts.length = 15 := by
  have hzero : ∀ (imp bond cons : Bool), (imp = true ∨ bond = true ∨ cons = true) →
      ((ecclesiasticalSlice imp bond cons).filterMap fun s =>
        let rCIC := evalCICLive s
        let rCCEO := evalCCEOLive s
        if rCIC ≠ rCCEO then
          some (CrossCodeConflict.mk s rCIC rCCEO (diagnoseLiveDivergences s))
        else none) = [] := by
    intro imp bond cons h
    rw [List.filterMap_eq_nil_iff]
    intro s hs
    unfold ecclesiasticalSlice at hs
    simp only [List.mem_flatMap, List.mem_map] at hs
    rcases hs with ⟨cond, _, aff, _, spir, _, abd, _, rfl⟩
    have hbar : passesDivineLawBarriers
        { hasImpotence := imp, hasPriorBond := bond,
          hasDirectOrSiblingConsanguinity := cons, condition := cond, affinity := aff,
          hasSpiritualRelationship := spir, abduction := abd } = false := by
      rcases h with rfl | rfl | rfl <;> simp [passesDivineLawBarriers]
    simp [evalCICLive, evalCCEOLive, hbar]
  have h72 :
      ((ecclesiasticalSlice false false false).filterMap fun s =>
        let rCIC := evalCICLive s
        let rCCEO := evalCCEOLive s
        if rCIC ≠ rCCEO then
          some (CrossCodeConflict.mk s rCIC rCCEO (diagnoseLiveDivergences s))
        else none).length = 15 := by
    decide
  unfold huntLiveCrossCodeConflicts allLiveCrossCodeScenarios
  simp only [List.flatMap_cons, List.flatMap_nil, List.append_nil, List.filterMap_append]
  rw [hzero false false true (Or.inr (Or.inr rfl)),
      hzero false true false (Or.inr (Or.inl rfl)),
      hzero false true true (Or.inr (Or.inl rfl)),
      hzero true false false (Or.inl rfl),
      hzero true false true (Or.inl rfl),
      hzero true true false (Or.inl rfl),
      hzero true true true (Or.inl rfl)]
  simpa using h72

/-! ## 5. Verified Legislative Patch Engine (`HarmonizationPatch`) -/

/-- Direction of a candidate legislative harmonization patch between CIC 1983 and CCEO 1990. -/
inductive PatchChoice where
  /-- Status quo (unpatched 2026 law). -/
  | unpatched
  /-- Amend CIC 1983 to adopt the CCEO 1990 norm. -/
  | alignCICtoCCEO
  /-- Amend CCEO 1990 to adopt the CIC 1983 norm. -/
  | alignCCEOtoCIC
  deriving DecidableEq, Repr, BEq

/-- Returns `true` iff a harmonization patch choice modifies either Code. -/
def PatchChoice.isPatched : PatchChoice → Bool
  | .unpatched => false
  | .alignCICtoCCEO => true
  | .alignCCEOtoCIC => true

/-- Modular legislative harmonization patch set covering all four live 2026
CIC 1983 ↔ CCEO 1990 divergences independently (`3^4 = 81` combinations). -/
structure HarmonizationPatch where
  /-- Conflict 1: CIC c. 1102 §2 vs. CCEO c. 826 (conditioned marriage). -/
  conditionsPatch : PatchChoice := .unpatched
  /-- Conflict 2: CIC c. 1092 vs. CCEO c. 809 §1 (2nd-degree collateral affinity). -/
  collateralAffinityPatch : PatchChoice := .unpatched
  /-- Conflict 3: CIC 1983 vs. CCEO c. 811 §1 (spiritual relationship). -/
  spiritualRelationshipPatch : PatchChoice := .unpatched
  /-- Conflict 4: CIC c. 1089 (*mulierem*) vs. CCEO c. 806 (*personam*). -/
  abductionGenderPatch : PatchChoice := .unpatched
  deriving DecidableEq, Repr, BEq

namespace HarmonizationPatch

/-- Unpatched 2026 status quo. -/
def none : HarmonizationPatch := {}

/-- Single patch: amend CIC c. 1102 §2 to match CCEO c. 826 (invalidate all conditions). -/
def harmonizeConditionsToCCEO826 : HarmonizationPatch :=
  { conditionsPatch := .alignCICtoCCEO }

/-- Single patch: amend CCEO c. 826 to match CIC c. 1102 §2 (permit true past/present conditions). -/
def harmonizeConditionsToCIC1102 : HarmonizationPatch :=
  { conditionsPatch := .alignCCEOtoCIC }

/-- Single patch: amend CCEO c. 809 §1 to match CIC c. 1092 (direct-line affinity only). -/
def alignCollateralAffinityToCIC : HarmonizationPatch :=
  { collateralAffinityPatch := .alignCCEOtoCIC }

/-- Single patch: amend CCEO c. 811 §1 to match CIC 1983 (abolish spiritual relationship). -/
def alignSpiritualRelationshipToCIC : HarmonizationPatch :=
  { spiritualRelationshipPatch := .alignCCEOtoCIC }

/-- Single patch: amend CIC c. 1089 `mulierem raptam` → `personam raptam` (matching CCEO c. 806). -/
def makeAbductionGenderNeutral : HarmonizationPatch :=
  { abductionGenderPatch := .alignCICtoCCEO }

/-- Complete harmonization aligning all 4 CIC clauses to CCEO 1990. -/
def fullHarmonizationToCCEO : HarmonizationPatch :=
  { conditionsPatch := .alignCICtoCCEO
    collateralAffinityPatch := .alignCICtoCCEO
    spiritualRelationshipPatch := .alignCICtoCCEO
    abductionGenderPatch := .alignCICtoCCEO }

/-- Complete balanced harmonization proposal:
- Conditions → CCEO c. 826 (no conditional marriages at all)
- Collateral affinity → CIC c. 1092 (direct line only)
- Spiritual relationship → CIC 1983 (abolished)
- Abduction → CCEO c. 806 (gender-neutral `personam raptam` in CIC c. 1089). -/
def fullHarmonizationBalanced : HarmonizationPatch :=
  { conditionsPatch := .alignCICtoCCEO
    collateralAffinityPatch := .alignCCEOtoCIC
    spiritualRelationshipPatch := .alignCCEOtoCIC
    abductionGenderPatch := .alignCICtoCCEO }

/-- Predicate characterizing a complete patch set (every divergence addressed in
either direction). -/
def isComplete (p : HarmonizationPatch) : Bool :=
  p.conditionsPatch.isPatched &&
  p.collateralAffinityPatch.isPatched &&
  p.spiritualRelationshipPatch.isPatched &&
  p.abductionGenderPatch.isPatched

end HarmonizationPatch

/-- Applies a `PatchChoice` to a CIC/CCEO boolean clause pair for the CIC side. -/
def applyPatchCIC (choice : PatchChoice) (cicVal cceoVal : Bool) : Bool :=
  match choice with
  | .unpatched => cicVal
  | .alignCICtoCCEO => cceoVal
  | .alignCCEOtoCIC => cicVal

/-- Applies a `PatchChoice` to a CIC/CCEO boolean clause pair for the CCEO side. -/
def applyPatchCCEO (choice : PatchChoice) (cicVal cceoVal : Bool) : Bool :=
  match choice with
  | .unpatched => cceoVal
  | .alignCICtoCCEO => cceoVal
  | .alignCCEOtoCIC => cicVal

/-- Patched **CIC 1983** validity evaluator under legislative patch `p`. -/
def evalCICPatched (p : HarmonizationPatch) (s : CrossCodeScenario) : Validity :=
  if passesDivineLawBarriers s &&
     applyPatchCIC p.conditionsPatch
       (cic1102_conditionValid s.condition) (cceo826_conditionValid s.condition) &&
     applyPatchCIC p.collateralAffinityPatch
       (cic1092_affinityValid s.affinity) (cceo809_affinityValid s.affinity) &&
     applyPatchCIC p.spiritualRelationshipPatch
       (cic_spiritualRelationshipValid s.hasSpiritualRelationship)
       (cceo811_spiritualRelationshipValid s.hasSpiritualRelationship) &&
     applyPatchCIC p.abductionGenderPatch
       (cic1089_abductionValid s.abduction) (cceo806_abductionValid s.abduction) then
    .valid
  else
    .invalid

/-- Patched **CCEO 1990** validity evaluator under legislative patch `p`. -/
def evalCCEOPatched (p : HarmonizationPatch) (s : CrossCodeScenario) : Validity :=
  if passesDivineLawBarriers s &&
     applyPatchCCEO p.conditionsPatch
       (cic1102_conditionValid s.condition) (cceo826_conditionValid s.condition) &&
     applyPatchCCEO p.collateralAffinityPatch
       (cic1092_affinityValid s.affinity) (cceo809_affinityValid s.affinity) &&
     applyPatchCCEO p.spiritualRelationshipPatch
       (cic_spiritualRelationshipValid s.hasSpiritualRelationship)
       (cceo811_spiritualRelationshipValid s.hasSpiritualRelationship) &&
     applyPatchCCEO p.abductionGenderPatch
       (cic1089_abductionValid s.abduction) (cceo806_abductionValid s.abduction) then
    .valid
  else
    .invalid

/-- Exhaustive patched conflict hunter across all 576 states under candidate patch `p`. -/
def huntLiveCrossCodeConflictsPatched (p : HarmonizationPatch) : List CrossCodeConflict :=
  allLiveCrossCodeScenarios.filterMap fun s =>
    let rCIC := evalCICPatched p s
    let rCCEO := evalCCEOPatched p s
    if rCIC ≠ rCCEO then
      some ⟨s, rCIC, rCCEO, diagnoseLiveDivergences s⟩
    else
      none

/-! ### 5.1 Patch Soundness & Universal Zero-Regression Theorems -/

/-- The unpatched evaluator is identically equal to the live 2026 evaluator. -/
theorem patched_none_eq_live (s : CrossCodeScenario) :
    evalCICPatched .none s = evalCICLive s ∧
    evalCCEOPatched .none s = evalCCEOLive s := by
  simp [evalCICPatched, evalCCEOPatched, evalCICLive, evalCCEOLive,
    HarmonizationPatch.none, applyPatchCIC, applyPatchCCEO]

/-- Helper: whenever a `PatchChoice` is not `.unpatched`, CIC and CCEO evaluate
that clause identically. -/
theorem applyPatch_agrees_when_patched (choice : PatchChoice) (h : choice ≠ .unpatched)
    (vCIC vCCEO : Bool) :
    applyPatchCIC choice vCIC vCCEO = applyPatchCCEO choice vCIC vCCEO := by
  cases choice with
  | unpatched => exact absurd rfl h
  | alignCICtoCCEO => rfl
  | alignCCEOtoCIC => rfl

/-- **Universal Patch Soundness Theorem:** Under ANY complete `HarmonizationPatch`
(regardless of whether each individual clause aligns CIC→CCEO or CCEO→CIC), CIC 1983
and CCEO 1990 return the EXACT same validity verdict for EVERY `CrossCodeScenario`. -/
theorem complete_patch_eliminates_all_cross_code_conflicts
    (p : HarmonizationPatch) (hcomp : p.isComplete = true) (s : CrossCodeScenario) :
    evalCICPatched p s = evalCCEOPatched p s := by
  cases p with
  | mk pc pa ps pab =>
    cases pc <;> cases pa <;> cases ps <;> cases pab <;>
      simp [HarmonizationPatch.isComplete, PatchChoice.isPatched] at hcomp <;>
      simp [evalCICPatched, evalCCEOPatched, applyPatchCIC, applyPatchCCEO]

/-- **Exhaustive Hunter Elimination Theorem:** For ANY complete `HarmonizationPatch`,
the exhaustive 576-state hunter returns `[]` (zero remaining conflicts). -/
theorem huntLiveCrossCodeConflictsPatched_empty_of_complete
    (p : HarmonizationPatch) (hcomp : p.isComplete = true) :
    huntLiveCrossCodeConflictsPatched p = [] := by
  unfold huntLiveCrossCodeConflictsPatched
  rw [List.filterMap_eq_nil_iff]
  intro s _
  have heq := complete_patch_eliminates_all_cross_code_conflicts p hcomp s
  simp [heq]

/-- Concrete corollaries for the two flagship full harmonization presets. -/
theorem flagship_patches_eliminate_all_conflicts :
    huntLiveCrossCodeConflictsPatched .fullHarmonizationBalanced = [] ∧
    huntLiveCrossCodeConflictsPatched .fullHarmonizationToCCEO = [] :=
  ⟨huntLiveCrossCodeConflictsPatched_empty_of_complete .fullHarmonizationBalanced rfl,
   huntLiveCrossCodeConflictsPatched_empty_of_complete .fullHarmonizationToCCEO rfl⟩

/-- **Targeted Single-Patch Verification:** Each individual single-clause patch
eliminates its corresponding pure witness conflict immediately. -/
theorem targeted_single_patches_resolve_their_witnesses :
    evalCICPatched .harmonizeConditionsToCCEO826 witnessConditionedMarriage =
      evalCCEOPatched .harmonizeConditionsToCCEO826 witnessConditionedMarriage ∧
    evalCICPatched .harmonizeConditionsToCIC1102 witnessConditionedMarriage =
      evalCCEOPatched .harmonizeConditionsToCIC1102 witnessConditionedMarriage ∧
    evalCICPatched .alignCollateralAffinityToCIC witnessCollateralAffinity =
      evalCCEOPatched .alignCollateralAffinityToCIC witnessCollateralAffinity ∧
    evalCICPatched .alignSpiritualRelationshipToCIC witnessSpiritualRelationship =
      evalCCEOPatched .alignSpiritualRelationshipToCIC witnessSpiritualRelationship ∧
    evalCICPatched .makeAbductionGenderNeutral witnessAbductionGenderScope =
      evalCCEOPatched .makeAbductionGenderNeutral witnessAbductionGenderScope := by
  decide

/-- **Universal Zero-Regression Theorem on Divine & Natural Law Invariants:**
Under EVERY candidate `HarmonizationPatch` (all 81 combinations) and EVERY
`CrossCodeScenario`, divine/natural law diriment impediments — impotence
(CIC c. 1084 / CCEO c. 801), prior bond (CIC c. 1085 / CCEO c. 802), and direct-line
or 2nd-degree collateral (sibling) consanguinity (CIC c. 1091 / CCEO c. 808) —
remain 100% invalidating in BOTH Codes. -/
theorem zero_regression_divine_law_invariants
    (p : HarmonizationPatch) (s : CrossCodeScenario) :
    (s.hasImpotence = true →
      evalCICPatched p s = .invalid ∧ evalCCEOPatched p s = .invalid) ∧
    (s.hasPriorBond = true →
      evalCICPatched p s = .invalid ∧ evalCCEOPatched p s = .invalid) ∧
    (s.hasDirectOrSiblingConsanguinity = true →
      evalCICPatched p s = .invalid ∧ evalCCEOPatched p s = .invalid) := by
  refine ⟨?_, ?_, ?_⟩
  · intro h; simp [evalCICPatched, evalCCEOPatched, passesDivineLawBarriers, h]
  · intro h; simp [evalCICPatched, evalCCEOPatched, passesDivineLawBarriers, h]
  · intro h; simp [evalCICPatched, evalCCEOPatched, passesDivineLawBarriers, h]

/-- **Universal Zero-Regression Theorem on Shared Ecclesiastical Invariants &
Clean Unimpeded Marriages:** Under EVERY candidate `HarmonizationPatch`:
1. Future conditions, unfulfilled past/present conditions, direct-line affinity,
   and abduction of a woman remain 100% invalidating in BOTH Codes.
2. A clean unimpeded marriage (`{}`) remains 100% `.valid` in BOTH Codes (no patch
   ever introduces false-positive invalidation). -/
theorem zero_regression_shared_invariants_and_clean_marriage
    (p : HarmonizationPatch) (s : CrossCodeScenario) :
    (s.condition = .future →
      evalCICPatched p s = .invalid ∧ evalCCEOPatched p s = .invalid) ∧
    (s.condition = .pastOrPresentFalse →
      evalCICPatched p s = .invalid ∧ evalCCEOPatched p s = .invalid) ∧
    (s.affinity = .directLine →
      evalCICPatched p s = .invalid ∧ evalCCEOPatched p s = .invalid) ∧
    (s.abduction = .manAbductsWoman →
      evalCICPatched p s = .invalid ∧ evalCCEOPatched p s = .invalid) ∧
    (evalCICPatched p {} = .valid ∧ evalCCEOPatched p {} = .valid) := by
  cases p with
  | mk pc pa ps pab =>
    refine ⟨?_, ?_, ?_, ?_, ?_⟩
    · intro h
      cases pc <;> simp [evalCICPatched, evalCCEOPatched, applyPatchCIC, applyPatchCCEO,
        cic1102_conditionValid, cceo826_conditionValid, h]
    · intro h
      cases pc <;> simp [evalCICPatched, evalCCEOPatched, applyPatchCIC, applyPatchCCEO,
        cic1102_conditionValid, cceo826_conditionValid, h]
    · intro h
      cases pa <;> simp [evalCICPatched, evalCCEOPatched, applyPatchCIC, applyPatchCCEO,
        cic1092_affinityValid, cceo809_affinityValid, h]
    · intro h
      cases pab <;> simp [evalCICPatched, evalCCEOPatched, applyPatchCIC, applyPatchCCEO,
        cic1089_abductionValid, cceo806_abductionValid, h]
    · cases pc <;> cases pa <;> cases ps <;> cases pab <;> decide

end CanonLaw.CrossCodeHunter
