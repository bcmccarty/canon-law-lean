import CanonLaw.Basic
import CanonLaw.Catalog
import CanonLaw.EasternCatalog
import CanonLaw.Marriage
import CanonLaw.ParticularLawMatrix
import CanonLaw.BlindDiscoveryV2
import CanonLaw.OpenTexture
import CanonLaw.DignitasAndRota
import CanonLaw.AmendmentDossier

/-!
# Native Lean 4 Command-Line Interface (`CanonLaw.CLI`)

Self-contained, zero-dependency pure command parser, dispatcher, and academic
formatter exposing the compiled Lean 4 Canon Law evaluators directly from the
terminal (`lake exe canon-cli`).

## Subcommands
- `help`: Usage manual and example invocations.
- `lookup <cic|cceo> <canon>`: Instant lookup across all 3,298 canons of the
  1983 Latin *Codex Iuris Canonici* (`1..1752`) and the 1990 Eastern
  *Codex Canonum Ecclesiarum Orientalium* (`1..1546`).
- `particular`: Multi-jurisdictional Particular Law evaluation across all five
  modeled jurisdictions (`universal`, `usccb`, `canada`, `england`, `germany`)
  for Holy Days of Obligation (c. 1246), Friday Penance (cc. 1250–1253),
  marriage minimum ages (c. 1083 §§1–2), and the 2012 DBK *Kirchenaustritt*
  General Decree alongside 2009 *Omnium in Mentem*.
- `conclave`: *Universi Dominici Gregis* (1996), 2007 *De aliquibus
  mutationibus*, and 2013 *Normas nonnullas* papal election evaluator
  (Art. 33 age-80 interregnum boundary, Art. 62 / Art. 75 permanent 2/3
  supermajority, and CIC c. 332 §1 / Art. 88 acquisition of papal power).
- `open-texture`: 3-valued Strong Kleene ($K_3$) matrimonial open-texture
  engine bridged with Roman Rota jurisprudence (`Dignitas Connubii` Art. 247
  moral certitude and St. John Paul II's 1987–1988 *incapacitas* vs.
  *difficultas* threshold) and minimal decision pivots.
- `dossier`: Structured report of all 17 legislative amendment proposals
  (`8 + 5 + 4`), 18 `vatican.va` web-edition lag checkpoints (38 canons), and
  12 preserved Eastern Catholic traditions (zero-overreach ledger).
- `stats`: Compiled dual-code catalog and formal-library metrics.

All parsing, formatting, and verification proofs are total, terminating
definitions written solely against the Lean 4 standard library and the
compiled formal canon-law modules.
-/

namespace CanonLaw.CLI

open CanonLaw
open CanonLaw.Catalog
open CanonLaw.EasternCatalog
open CanonLaw.Marriage
open CanonLaw.ParticularLawMatrix
open CanonLaw.BlindDiscoveryV2
open CanonLaw.OpenTexture
open CanonLaw.DignitasAndRota
open CanonLaw.AmendmentDossier

/-! ## Section 1: CLI Command AST & Option Types -/

/-- Code selector for dual-code canon lookup (`CIC 1..1752` or `CCEO 1..1546`). -/
inductive CodeSelector where
  | cic
  | cceo
  deriving DecidableEq, Repr, BEq

/-- Parsed parameters for the `particular` subcommand. -/
structure ParticularQuery where
  jurisdiction : Jurisdiction := .universalCIC
  feast : LiturgicalFeast := .assumption
  day : DayOfWeek := .mon
  kirchenaustritt : Bool := false
  regionalFeastsActive : Bool := false
  ascensionOnSunday : Bool := true
  occasionallyTransferred : Bool := false
  deriving DecidableEq, Repr

/-- Parsed parameters for the `conclave` subcommand. -/
structure ConclaveQuery where
  ageAtVacancy : Nat := 75
  ballots : Nat := 1
  votesFor : Nat := 80
  totalElectors : Nat := 120
  post2007 : Bool := true
  runoffActive : Bool := false
  turns80BeforeOpen : Bool := false
  alreadyBishop : Bool := true
  deriving DecidableEq, Repr

/-- Parsed parameters for the `open-texture` subcommand. -/
structure OpenTextureQuery where
  priorBond : Bool := false
  discretion : TriVal := .openPrudential
  certitude : CertitudeDegree := .moralCertitude
  difficultyOnly : Bool := false
  deriving DecidableEq, Repr

/-- Top-level structured CLI command AST. -/
inductive CliCommand where
  | help
  | lookup (code : CodeSelector) (canon : Nat)
  | particular (q : ParticularQuery)
  | conclave (q : ConclaveQuery)
  | openTexture (q : OpenTextureQuery)
  | dossier
  | stats
  deriving DecidableEq, Repr

/-! ## Section 2: Pure Total Argument Parsers -/

/-- Pure ASCII lowercasing of a single `Char`. -/
def asciiLowerChar (c : Char) : Char :=
  if 'A' ≤ c ∧ c ≤ 'Z' then Char.ofNat (c.toNat + 32) else c

/-- Case-insensitive ASCII normalization helper (kernel-reducible). -/
def normToken (s : String) : String :=
  String.ofList (s.toList.map asciiLowerChar)

/-- Pure decimal digit parser over `List Char` (kernel-reducible). -/
def parseDecimalChars (acc : Nat) : List Char → Option Nat
  | [] => some acc
  | c :: rest =>
      if '0' ≤ c ∧ c ≤ '9' then
        parseDecimalChars (acc * 10 + (c.toNat - '0'.toNat)) rest
      else
        none

/-- Pure kernel-reducible check for `--` long-option prefix. -/
def isFlagToken (s : String) : Bool :=
  match s.toList with
  | '-' :: '-' :: _ => true
  | _ => false

/-- Pure kernel-reducible newline joiner for terminal output lines. -/
def joinLines : List String → String
  | [] => ""
  | [x] => x
  | x :: y :: rest => x ++ "\n" ++ joinLines (y :: rest)

/-- Parses a boolean string (`true`/`false`/`yes`/`no`/`1`/`0`). -/
def parseBoolStr (s : String) : Except String Bool :=
  match normToken s with
  | "true" | "t" | "yes" | "y" | "1" => .ok true
  | "false" | "f" | "no" | "n" | "0" => .ok false
  | _ => .error s!"Invalid boolean value '{s}' (expected true|false)."

/-- Parses a non-empty natural number from decimal digits. -/
def parseNatStr (label s : String) : Except String Nat :=
  match s.toList with
  | [] => .error s!"Invalid integer for {label}: ''."
  | cs =>
      match parseDecimalChars 0 cs with
      | some n => .ok n
      | none => .error s!"Invalid integer for {label}: '{s}'."

/-- Parses a dual-code selector (`cic` or `cceo`). -/
def parseCodeSelector (s : String) : Except String CodeSelector :=
  match normToken s with
  | "cic" | "latin" | "1983" => .ok .cic
  | "cceo" | "eastern" | "1990" => .ok .cceo
  | _ => .error s!"Unknown code '{s}' (expected 'cic' or 'cceo')."

/-- Parses one of the five modeled canonical jurisdictions. -/
def parseJurisdiction (s : String) : Except String Jurisdiction :=
  match normToken s with
  | "universal" | "universalcic" | "cic" => .ok .universalCIC
  | "usccb" | "us" | "usa" => .ok .usccb
  | "canada" | "cccb" | "cccbcanada" | "ca" => .ok .cccbCanada
  | "england" | "englandwales" | "cbcew" | "cbcewenglandwales" | "uk" =>
      .ok .cbcewEnglandWales
  | "germany" | "dbk" | "dbkgermany" | "de" => .ok .dbkGermany
  | _ =>
      .error s!"Unknown jurisdiction '{s}' (expected universal|usccb|canada|england|germany)."

/-- Parses a liturgical feast name for `ParticularLawMatrix`. -/
def parseFeast (s : String) : Except String LiturgicalFeast :=
  match normToken s with
  | "sunday" | "sun" => .ok .sunday
  | "nativity" | "christmas" | "dec25" => .ok .nativity
  | "epiphany" | "jan6" => .ok .epiphany
  | "ascension" => .ok .ascension
  | "corpus-christi" | "corpuschristi" | "corpus" => .ok .corpusChristi
  | "mary-mother-of-god" | "marymotherofgod" | "jan1" | "mother-of-god" =>
      .ok .maryMotherOfGod
  | "immaculate-conception" | "immaculateconception" | "dec8" =>
      .ok .immaculateConception
  | "assumption" | "aug15" => .ok .assumption
  | "saint-joseph" | "saintjoseph" | "joseph" | "mar19" => .ok .saintJoseph
  | "saints-peter-and-paul" | "saintspeterandpaul" | "peter-and-paul" | "peterpaul" | "jun29" =>
      .ok .saintsPeterAndPaul
  | "all-saints" | "allsaints" | "nov1" => .ok .allSaints
  | "easter-monday" | "eastermonday" | "ostermontag" => .ok .easterMonday
  | "whit-monday" | "whitmonday" | "pfingstmontag" => .ok .whitMonday
  | "saint-stephen" | "saintstephen" | "stephen" | "dec26" => .ok .saintStephenDec26
  | _ =>
      .error s!"Unknown feast '{s}' (e.g., assumption, epiphany, nativity, mary-mother-of-god, immaculate-conception, all-saints, ascension, easter-monday)."

/-- Parses a day of the week (`sun..sat` or full names). -/
def parseDayOfWeek (s : String) : Except String DayOfWeek :=
  match normToken s with
  | "sun" | "sunday" => .ok .sun
  | "mon" | "monday" => .ok .mon
  | "tue" | "tues" | "tuesday" => .ok .tue
  | "wed" | "wednesday" => .ok .wed
  | "thu" | "thur" | "thurs" | "thursday" => .ok .thu
  | "fri" | "friday" => .ok .fri
  | "sat" | "saturday" => .ok .sat
  | _ => .error s!"Unknown day of week '{s}' (expected sun|mon|tue|wed|thu|fri|sat)."

/-- Parses a Strong Kleene 3-valued truth value (`open|true|false`). -/
def parseTriVal (s : String) : Except String TriVal :=
  match normToken s with
  | "open" | "openprudential" | "unknown" | "u" => .ok .openPrudential
  | "true" | "knowntrue" | "yes" | "t" => .ok .knownTrue
  | "false" | "knownfalse" | "no" | "f" => .ok .knownFalse
  | _ => .error s!"Invalid K3 value '{s}' (expected open|true|false)."

/-- Parses a Rotal certitude degree (`mere|preponderance|moral|absolute`). -/
def parseCertitudeDegree (s : String) : Except String CertitudeDegree :=
  match normToken s with
  | "mere" | "mereprobability" | "probability" => .ok .mereProbability
  | "preponderance" | "preponderanceofevidence" => .ok .preponderanceOfEvidence
  | "moral" | "moralcertitude" => .ok .moralCertitude
  | "absolute" | "absolutecertitude" => .ok .absoluteCertitude
  | _ =>
      .error s!"Invalid certitude degree '{s}' (expected mere|preponderance|moral|absolute)."

/-- Pure structural-recursion flag parser for `particular` (supports both `--flags` and
positional invocations, with optional explicit `true|false` on `--kirchenaustritt`). -/
def parseParticularFlags (acc : ParticularQuery) : List String → Except String ParticularQuery
  | [] => .ok acc
  | "--jurisdiction" :: v :: rest => do
      let j ← parseJurisdiction v
      parseParticularFlags { acc with jurisdiction := j } rest
  | "--juris" :: v :: rest => do
      let j ← parseJurisdiction v
      parseParticularFlags { acc with jurisdiction := j } rest
  | "--feast" :: v :: rest => do
      let f ← parseFeast v
      parseParticularFlags { acc with feast := f } rest
  | "--day" :: v :: rest => do
      let d ← parseDayOfWeek v
      parseParticularFlags { acc with day := d } rest
  | "--kirchenaustritt" :: "true" :: rest =>
      parseParticularFlags { acc with kirchenaustritt := true } rest
  | "--kirchenaustritt" :: "false" :: rest =>
      parseParticularFlags { acc with kirchenaustritt := false } rest
  | "--kirchenaustritt" :: rest =>
      parseParticularFlags { acc with kirchenaustritt := true } rest
  | "--regional-feasts" :: rest =>
      parseParticularFlags { acc with regionalFeastsActive := true } rest
  | "--ascension-thursday" :: rest =>
      parseParticularFlags { acc with ascensionOnSunday := false } rest
  | "--transferred" :: rest =>
      parseParticularFlags { acc with occasionallyTransferred := true } rest
  | bad :: _ =>
      .error s!"Unrecognized or incomplete option for 'particular': '{bad}'."

/-- Parses arguments for `particular` (either `--flag` form or 3–4 positional args). -/
def parseParticularArgs (args : List String) : Except String ParticularQuery :=
  match args with
  | [] => .ok {}
  | first :: _ =>
      if isFlagToken first then
        parseParticularFlags {} args
      else
        match args with
        | [jStr, fStr, dStr] => do
            let j ← parseJurisdiction jStr
            let f ← parseFeast fStr
            let d ← parseDayOfWeek dStr
            .ok { jurisdiction := j, feast := f, day := d, kirchenaustritt := false }
        | [jStr, fStr, dStr, kStr] => do
            let j ← parseJurisdiction jStr
            let f ← parseFeast fStr
            let d ← parseDayOfWeek dStr
            let k ← parseBoolStr kStr
            .ok { jurisdiction := j, feast := f, day := d, kirchenaustritt := k }
        | _ =>
            .error "Usage: particular <juris> <feast> <day> [kirchenaustritt]  OR  particular --jurisdiction <j> --feast <f> --day <d> [--kirchenaustritt]"

/-- Pure structural-recursion flag parser for `conclave`. -/
def parseConclaveFlags (acc : ConclaveQuery) : List String → Except String ConclaveQuery
  | [] => .ok acc
  | "--age-at-vacancy" :: v :: rest => do
      let n ← parseNatStr "age-at-vacancy" v
      parseConclaveFlags { acc with ageAtVacancy := n } rest
  | "--ballots" :: v :: rest => do
      let n ← parseNatStr "ballots" v
      parseConclaveFlags { acc with ballots := n } rest
  | "--votes-for" :: v :: rest => do
      let n ← parseNatStr "votes-for" v
      parseConclaveFlags { acc with votesFor := n } rest
  | "--total-electors" :: v :: rest => do
      let n ← parseNatStr "total-electors" v
      parseConclaveFlags { acc with totalElectors := n } rest
  | "--post2007" :: "true" :: rest =>
      parseConclaveFlags { acc with post2007 := true } rest
  | "--post2007" :: "false" :: rest =>
      parseConclaveFlags { acc with post2007 := false } rest
  | "--post2007" :: rest =>
      parseConclaveFlags { acc with post2007 := true } rest
  | "--pre2007" :: rest =>
      parseConclaveFlags { acc with post2007 := false } rest
  | "--1996" :: rest =>
      parseConclaveFlags { acc with post2007 := false } rest
  | "--runoff" :: rest =>
      parseConclaveFlags { acc with runoffActive := true } rest
  | "--turns-80-before-open" :: rest =>
      parseConclaveFlags { acc with turns80BeforeOpen := true } rest
  | "--non-bishop" :: rest =>
      parseConclaveFlags { acc with alreadyBishop := false } rest
  | bad :: _ =>
      .error s!"Unrecognized or incomplete option for 'conclave': '{bad}'."

/-- Parses arguments for `conclave` (either `--flag` form or 4–5 positional args). -/
def parseConclaveArgs (args : List String) : Except String ConclaveQuery :=
  match args with
  | [] => .ok {}
  | first :: _ =>
      if isFlagToken first then
        parseConclaveFlags {} args
      else
        match args with
        | [ageS, balS, votS, totS] => do
            let age ← parseNatStr "ageAtVacancy" ageS
            let bal ← parseNatStr "ballots" balS
            let vot ← parseNatStr "votesFor" votS
            let tot ← parseNatStr "totalElectors" totS
            .ok { ageAtVacancy := age, ballots := bal, votesFor := vot, totalElectors := tot }
        | [ageS, balS, votS, totS, p07S] => do
            let age ← parseNatStr "ageAtVacancy" ageS
            let bal ← parseNatStr "ballots" balS
            let vot ← parseNatStr "votesFor" votS
            let tot ← parseNatStr "totalElectors" totS
            let p07 ← parseBoolStr p07S
            .ok { ageAtVacancy := age, ballots := bal, votesFor := vot,
                  totalElectors := tot, post2007 := p07 }
        | _ =>
            .error "Usage: conclave <ageAtVacancy> <ballots> <votesFor> <totalElectors> [post2007]  OR  conclave --age-at-vacancy <n> --ballots <n> --votes-for <n> --total-electors <n> [--post2007|--pre2007]"

/-- Pure structural-recursion flag parser for `open-texture`. -/
def parseOpenTextureFlags (acc : OpenTextureQuery) : List String → Except String OpenTextureQuery
  | [] => .ok acc
  | "--prior-bond" :: "true" :: rest =>
      parseOpenTextureFlags { acc with priorBond := true } rest
  | "--prior-bond" :: "false" :: rest =>
      parseOpenTextureFlags { acc with priorBond := false } rest
  | "--prior-bond" :: rest =>
      parseOpenTextureFlags { acc with priorBond := true } rest
  | "--discretion" :: v :: rest => do
      let tv ← parseTriVal v
      parseOpenTextureFlags { acc with discretion := tv } rest
  | "--certitude" :: v :: rest => do
      let c ← parseCertitudeDegree v
      parseOpenTextureFlags { acc with certitude := c } rest
  | "--difficulty-only" :: "true" :: rest =>
      parseOpenTextureFlags { acc with difficultyOnly := true } rest
  | "--difficulty-only" :: "false" :: rest =>
      parseOpenTextureFlags { acc with difficultyOnly := false } rest
  | "--difficulty-only" :: rest =>
      parseOpenTextureFlags { acc with difficultyOnly := true } rest
  | bad :: _ =>
      .error s!"Unrecognized or incomplete option for 'open-texture': '{bad}'."

/-- Parses arguments for `open-texture` (either `--flag` form or 4 positional args). -/
def parseOpenTextureArgs (args : List String) : Except String OpenTextureQuery :=
  match args with
  | [] => .ok {}
  | first :: _ =>
      if isFlagToken first then
        parseOpenTextureFlags {} args
      else
        match args with
        | [pbS, discS, certS, diffS] => do
            let pb ← parseBoolStr pbS
            let disc ← parseTriVal discS
            let cert ← parseCertitudeDegree certS
            let diff ← parseBoolStr diffS
            .ok { priorBond := pb, discretion := disc, certitude := cert, difficultyOnly := diff }
        | _ =>
            .error "Usage: open-texture <priorBond> <open|true|false> <mere|preponderance|moral|absolute> <difficultyOnly>"

/-- Top-level pure CLI argument parser (`List String → Except String CliCommand`). -/
def parseArgs : List String → Except String CliCommand
  | [] => .ok .help
  | ["help"] | ["--help"] | ["-h"] => .ok .help
  | ["lookup", codeStr, canonStr] => do
      let code ← parseCodeSelector codeStr
      let num ← parseNatStr "canon" canonStr
      .ok (.lookup code num)
  | ["lookup", "--code", codeStr, "--canon", canonStr] => do
      let code ← parseCodeSelector codeStr
      let num ← parseNatStr "canon" canonStr
      .ok (.lookup code num)
  | "lookup" :: _ =>
      .error "Usage: lookup <cic|cceo> <canon-number>"
  | "particular" :: rest => do
      let q ← parseParticularArgs rest
      .ok (.particular q)
  | "conclave" :: rest => do
      let q ← parseConclaveArgs rest
      .ok (.conclave q)
  | "open-texture" :: rest => do
      let q ← parseOpenTextureArgs rest
      .ok (.openTexture q)
  | ["dossier"] => .ok .dossier
  | "dossier" :: _ => .error "Usage: dossier (takes no additional arguments)"
  | ["stats"] => .ok .stats
  | "stats" :: _ => .error "Usage: stats (takes no additional arguments)"
  | cmd :: _ =>
      .error s!"Unknown subcommand '{cmd}'. Run 'canon-cli help' for available commands."

/-! ## Section 3: Academic Formatting & Pure Evaluation Engine -/

def formatCoverageKind : CoverageKind → String
  | .formalizedLogic mod => s!"Formalized Decision Logic ({mod.moduleName})"
  | .formalizedBoundary mod => s!"Formalized Structural Boundary ({mod.moduleName})"
  | .pastoralOrExhortatory => "Pastoral / Exhortatory (non-mechanical)"
  | .particularLawDelegated => "Delegated to Particular / Liturgical Law"

def formatEasternCoverageKind : EasternCoverageKind → String
  | .formalizedDualCode mod => s!"Formalized Dual-Code Logic (CanonLaw.{mod})"
  | .formalizedEmpiricalAudit mod => s!"Formalized Empirical Corpus Audit (CanonLaw.{mod})"
  | .parallelToCICOnly => "Parallel to Formalized Latin CIC Norms"
  | .pastoralOrParticularLaw => "Eastern Particular Law / Pastoral / Liturgical"

def formatJurisdiction : Jurisdiction → String
  | .universalCIC => "Universal 1983 CIC Baseline"
  | .usccb => "USCCB (United States)"
  | .cccbCanada => "CCCB (Canada)"
  | .cbcewEnglandWales => "CBCEW (England and Wales)"
  | .dbkGermany => "DBK (Germany)"

def formatFeast : LiturgicalFeast → String
  | .sunday => "Sunday"
  | .nativity => "Nativity of the Lord (Dec 25)"
  | .epiphany => "Epiphany (Jan 6)"
  | .ascension => "Ascension of the Lord"
  | .corpusChristi => "Corpus Christi"
  | .maryMotherOfGod => "Mary, Mother of God (Jan 1)"
  | .immaculateConception => "Immaculate Conception (Dec 8)"
  | .assumption => "Assumption of Mary (Aug 15)"
  | .saintJoseph => "St. Joseph (Mar 19)"
  | .saintsPeterAndPaul => "Sts. Peter and Paul (Jun 29)"
  | .allSaints => "All Saints (Nov 1)"
  | .easterMonday => "Easter Monday (Ostermontag)"
  | .whitMonday => "Whit Monday (Pfingstmontag)"
  | .saintStephenDec26 => "St. Stephen (Dec 26)"

def formatDayOfWeek : DayOfWeek → String
  | .sun => "Sunday"
  | .mon => "Monday"
  | .tue => "Tuesday"
  | .wed => "Wednesday"
  | .thu => "Thursday"
  | .fri => "Friday"
  | .sat => "Saturday"

def formatPenance : PenanceObligation → String
  | .liftedBySolemnity => "Lifted by Solemnity (c. 1251)"
  | .meatAbstinenceOrSubstitutePenance => "Meat abstinence OR substitute penance/charity (c. 1253)"
  | .mandatoryMeatAbstinence => "Mandatory meat abstinence (c. 1251)"
  | .mandatoryFastAndMeatAbstinence => "Mandatory fasting (ages 18-59) AND meat abstinence (cc. 1251-1252)"

def formatTriVal : TriVal → String
  | .knownTrue => "KNOWN TRUE (Valid)"
  | .knownFalse => "KNOWN FALSE (Invalid / Null)"
  | .openPrudential => "OPEN PRUDENTIAL (Unsettled — requires judicial moral certitude)"

def formatLawOrigin : LawOrigin → String
  | .divineNatural => "divine natural law"
  | .divinePositive => "divine positive law"
  | .merelyEcclesiastical => "merely ecclesiastical law"

def formatCertitude : CertitudeDegree → String
  | .mereProbability => "Mere Probability (insufficient under DC Art. 247)"
  | .preponderanceOfEvidence => "Preponderance of Evidence (insufficient under DC Art. 247 §2)"
  | .moralCertitude => "Moral Certitude (certitudo moralis, DC Art. 247 §2)"
  | .absoluteCertitude => "Absolute Certitude (exceeds canonical requirement)"

def formatMarriagePivot : MarriageOpenFactor → String
  | .lackOfDiscretion_c1095_2 => "c. 1095 n. 2° (Grave lack of discretion of judgment)"
  | .psychicIncapacity_c1095_3 => "c. 1095 n. 3° (Psychic incapacity to assume essential obligations)"
  | .graveFear_c1103 => "c. 1103 (Force or grave fear)"
  | .simulation_c1101_2 => "c. 1101 §2 (Simulation of consent)"

def formatTier : AmendmentTier → String
  | .mechanicalCrossrefRestoration => "Part I: Mechanical Cross-Reference Restoration"
  | .vocarePeccatoresHarmonization => "Part II: Post-2023 Vocare Peccatores Harmonization"
  | .dualCodeStructuralLacuna => "Part III: Dual-Code Structural Lacunae"

def formatTargetCode : TargetCode → String
  | .cic => "CIC (1983)"
  | .cceo => "CCEO (1990)"
  | .bothCodes => "CIC + CCEO"

def formatHelp : String :=
  joinLines
    [ "Codex Iuris Canonici (1983) & CCEO (1990) — Native Lean 4 CLI (canon-cli)"
    , "========================================================================="
    , ""
    , "USAGE:"
    , "  lake exe canon-cli <subcommand> [options]"
    , ""
    , "SUBCOMMANDS:"
    , "  help"
    , "      Display this manual and example invocations."
    , ""
    , "  lookup <cic|cceo> <canon>"
    , "      Query any of the 3,298 official canons (CIC 1..1752 or CCEO 1..1546)."
    , "      Examples:"
    , "        lake exe canon-cli lookup cic 1078"
    , "        lake exe canon-cli lookup cceo 1380"
    , ""
    , "  particular [--jurisdiction <j>] [--feast <f>] [--day <d>] [--kirchenaustritt]"
    , "  particular <juris> <feast> <day> [kirchenaustritt]"
    , "      Evaluate Holy Days (c. 1246), Friday penance (cc. 1251-1253), marriage"
    , "      minimum ages (c. 1083), and 2012 DBK Kirchenaustritt across 5 jurisdictions"
    , "      (universal | usccb | canada | england | germany)."
    , "      Example:"
    , "        lake exe canon-cli particular --jurisdiction germany --feast assumption --day monday --kirchenaustritt"
    , ""
    , "  conclave [--age-at-vacancy <n>] [--ballots <n>] [--votes-for <n>] [--total-electors <n>] [--post2007|--pre2007]"
    , "  conclave <ageAtVacancy> <ballots> <votesFor> <totalElectors> [post2007]"
    , "      Evaluate UDG Art. 33 elector eligibility, Art. 62/75 supermajority,"
    , "      2007 De aliquibus mutationibus runoff rules, and CIC c. 332 §1 papal power."
    , "      Example:"
    , "        lake exe canon-cli conclave --age-at-vacancy 79 --ballots 35 --votes-for 80 --total-electors 120 --post2007"
    , ""
    , "  open-texture <priorBond> <open|true|false> <mere|preponderance|moral|absolute> <difficultyOnly>"
    , "  open-texture [--prior-bond <bool>] [--discretion <tri>] [--certitude <deg>] [--difficulty-only <bool>]"
    , "      Evaluate Strong Kleene (K3) open-texture matrimonial validity, minimal"
    , "      decision pivots, and Roman Rota evidentiary refinement (DC Art. 247, c. 1095)."
    , "      Example:"
    , "        lake exe canon-cli open-texture false open moral false"
    , ""
    , "  dossier"
    , "      Print all 17 legislative amendment proposals (8 + 5 + 4), 18 vatican.va"
    , "      web-edition lag checkpoints (38 canons), and 12 preserved Eastern traditions."
    , ""
    , "  stats"
    , "      Print compiled dual-code catalog totals and formal dossier metrics."
    ]

def formatLookup (code : CodeSelector) (canon : Nat) : String :=
  match code with
  | .cic =>
      match lookupCanon canon with
      | none =>
          s!"CIC Canon {canon}: OUT OF RANGE (1983 Code of Canon Law spans Canons 1..1752)."
      | some sec =>
          joinLines
            [ s!"1983 Codex Iuris Canonici — Canon {canon}"
            , "------------------------------------------------------------"
            , s!"Book       : {sec.book.englishTitle} ({sec.book.latinTitle})"
            , s!"Section    : cc. {sec.startCanon}-{sec.endCanon} — {sec.title}"
            , s!"Coverage   : {formatCoverageKind sec.coverage}"
            , s!"Note       : {sec.note}"
            ]
  | .cceo =>
      match lookupCCEOCanon canon with
      | none =>
          s!"CCEO Canon {canon}: OUT OF RANGE (1990 Eastern Code spans Canons 1..1546)."
      | some sec =>
          joinLines
            [ s!"1990 Codex Canonum Ecclesiarum Orientalium — Canon {canon}"
            , "------------------------------------------------------------"
            , s!"Title      : {sec.title.englishTitle} ({sec.title.latinTitle})"
            , s!"Section    : cc. {sec.startCanon}-{sec.endCanon} — {sec.heading}"
            , s!"Coverage   : {formatEasternCoverageKind sec.coverage}"
            , s!"Note       : {sec.note}"
            ]

def formatParticular (q : ParticularQuery) : String :=
  let cfg : RegionalCalendarConfig :=
    { usccbAscensionOnSunday := q.ascensionOnSunday
      dbkRegionalFeastsActive := q.regionalFeastsActive }
  let oblig := isHolyDayObligatory q.jurisdiction q.feast q.day q.occasionallyTransferred cfg
  let lentenFri := evaluateFridayPenance q.jurisdiction .lentenFridayNonSolemnity
  let ordFri := evaluateFridayPenance q.jurisdiction .nonLentenFridayNonSolemnity
  let (mLic, fLic) := c1083LiceityMinAges q.jurisdiction
  let ageOrig := Marriage.DirimentImpediment.age.origin
  let ka := evaluateKirchenaustritt
    { jurisdiction := q.jurisdiction
      declaredCivilKirchenaustritt := q.kirchenaustritt
      internalApostasyHeresySchismIntent := false
      inDangerOfDeath := false
      showedRepentanceBeforeDeath := false }
  joinLines
    [ s!"Particular Law Evaluation — {formatJurisdiction q.jurisdiction}"
    , "============================================================"
    , s!"Liturgical Query      : {formatFeast q.feast} on {formatDayOfWeek q.day}"
    , s!"Holy Day Obligatory   : {if oblig then "YES (Mass attendance obligated, c. 1246)" else "NO (not obligated under local norm / transfer)"}"
    , s!"Friday Penance (Lent) : {formatPenance lentenFri}"
    , s!"Friday Penance (Ord.) : {formatPenance ordFri}"
    , s!"Marriage Age Validity : 16M / 14F universal floor (c. 1083 §1; origin: {formatLawOrigin ageOrig})"
    , s!"Marriage Age Liceity  : {mLic}M / {fLic}F under c. 1083 §2 conference norm"
    , "------------------------------------------------------------"
    , s!"Civil Kirchenaustritt : {q.kirchenaustritt}"
    , s!"2012 DBK Decree Active: {ka.dbkTerritorialDecreeActive} (c. 12 §3 territoriality)"
    , s!"Ordinary Sacraments   : {if ka.canReceiveOrdinarySacraments then "PERMITTED" else "BARRED outside danger of death (DBK 2012)"}"
    , s!"Danger-of-Death Access: {if ka.canReceiveDangerOfDeathSacraments then "ALWAYS PERMITTED (cc. 921, 976)" else "BARRED"}"
    , s!"Sponsor / Office      : {if ka.canActAsSponsorOrHoldOffice then "ELIGIBLE" else "BARRED (DBK 2012)"}"
    , s!"Catholic Funeral      : {if ka.entitledToCatholicFuneral then "ENTITLED" else "DENIED absent sign of repentance (c. 1184 §1 n. 1°)"}"
    , s!"Bound by Form c. 1117 : {ka.boundByCanonicalFormC1117} (2009 Omnium in Mentem)"
    , s!"Auto Excomm. c. 1364  : {ka.automaticExcommunicationC1364} (requires internal apostasy/heresy/schism)"
    ]

def formatConclave (q : ConclaveQuery) : String :=
  let regime : ConclaveRegime :=
    if q.post2007 then .post2013_normasNonnullas else .udg1996
  let runoff := q.runoffActive || decide (q.ballots > 33)
  let runoffCands := if runoff then 2 else 0
  let caseRec : InterregnumConclaveCase :=
    { apostolicSeeVacant := true
      ecumenicalCouncilInSession := false
      curialOffice := .majorPenitentiary
      attemptingPapalInnovation := false
      penitentHasReservedCensure := true
      internalForumPenitentiaryReq := true
      cardinalAgeOnVacancyDay := q.ageAtVacancy
      daysVacancyToConclave := 15
      cardinalTurns80BeforeConclave := q.turns80BeforeOpen
      allElectorsPresent := false
      conclaveRegime := regime
      cardinalLostElectoralRight := false
      ballotNumber := q.ballots
      electorsPresent := q.totalElectors
      runoffActive := runoff
      runoffCandidatesWhoAreElectors := runoffCands
      votedForSimpleMajorityMode := !q.post2007 && decide (q.ballots > 33)
      topCandidateVotes := q.votesFor
      candidateIsBaptizedMale := true
      candidateIsAlreadyBishop := q.alreadyBishop
      candidateAcceptedElection := true
      consecrationConferredAfterAccept := false }
  let validElector := cardinalIsValidElector caseRec
  let activeVoters := activeVotingElectors caseRec
  let reqTwoThirds := (2 * activeVoters + 2) / 3
  let validBallot := ballotElectionValid caseRec
  let fullPower := holdsFullSupremePontificalPower caseRec
  let valid1996 := ballotElectionValid { caseRec with
    conclaveRegime := .udg1996
    votedForSimpleMajorityMode := decide (q.ballots > 33) }
  let regimeLabel :=
    if q.post2007 then
      "Post-2007 (De aliquibus mutationibus / 2013 Normas nonnullas — permanent 2/3)"
    else
      "Original 1996 UDG (Art. 75 simple-majority runoff option after ballot 33)"
  joinLines
    [ "Papal Interregnum & Conclave Constitutional Evaluation"
    , "============================================================"
    , s!"Statutory Regime      : {regimeLabel}"
    , s!"Cardinal Age (Vacancy): {q.ageAtVacancy} (at Conclave open: {cardinalAgeAtConclaveOpen caseRec})"
    , s!"UDG Art. 33 Elector   : {if validElector then "VALID CARDINAL ELECTOR (< 80 on vacancy day)" else "BARRED (>= 80 on vacancy day)"}"
    , s!"Ballot Number         : {q.ballots} (runoff active: {runoff})"
    , s!"Electors Present      : {q.totalElectors} (active voting electors: {activeVoters})"
    , s!"Votes for Top Cand.   : {q.votesFor} (2/3 threshold = {reqTwoThirds}/{activeVoters})"
    , s!"Ballot Election Valid : {if validBallot then "VALID ELECTION" else "NO ELECTION (threshold not met)"}"
    , s!"1996 UDG Comparison   : {if valid1996 then "would elect under 1996 UDG Art. 75" else "would NOT elect under 1996 UDG"}"
    , s!"CIC c. 332 §1 Power   : {if fullPower then "FULL SUPREME PONTIFICAL POWER ACQUIRED" else "NOT YET ACQUIRED (invalid ballot or awaiting episcopal consecration)"}"
    , s!"UDG Art. 14 Continuity: Major Penitentiary active = {majorPenitentiaryCanRemitReservedCensure caseRec} (salus animarum c. 1752)"
    ]

def formatOpenTexture (q : OpenTextureQuery) : String :=
  let baseCase : OpenMarriageCase :=
    { hasPriorBond := q.priorBond
      hasPerpetualImpotence := false
      hasUndispensedConsanguinity := false
      formSatisfied := true
      lackOfDiscretion := q.discretion
      psychicIncapacity := .knownFalse
      graveFear := .knownFalse
      simulation := .knownFalse }
  let baseRuling := evalMarriageTri baseCase
  let basePivots := marriagePivots baseCase
  let evBasis : EvidentiaryBasis :=
    { degree := q.certitude
      derivedFromActsAndProofs := true
      excludesPrudentPositiveDoubt := decide (CertitudeDegree.moralCertitude ≤ q.certitude)
      abstractPossibilityOfContraryRemains := true }
  let psychProfile : PsychicConditionProfile :=
    { antecedentToWedding := true
      gravePsychicAnomaly := true
      impairmentKind := if q.difficultyOnly then .mereDifficulty else .trueIncapacity
      affectsCriticalDiscretion := true
      preventsAssumingEssentialObligations := false }
  let expertRec : ExpertInquiryRecord :=
    { ground := .psychicIncapacity_c1095
      evidentlyUselessFromCircumstances := false
      courtExpertEmployed := true
      adheresToChristianAnthropology := true
      answeredArt209Questions := true
      privateExpertAdmittedByJudge := false }
  let dossier : RotaEvidentiaryDossier :=
    { psychicDossier := some
        { profile := psychProfile
          expertInquiry := expertRec
          certitude := evBasis
          negatedC1095_2 := false
          negatedC1095_3 := false } }
  let refinedCase := resolveOpenMarriageByRotaEvidence baseCase dossier
  let refinedRuling := evalMarriageTri refinedCase
  let refinedPivots := marriagePivots refinedCase
  let moralCert := attainsCanonicalMoralCertitude evBasis
  let rota1095_2 := satisfiesRotaC1095_2 psychProfile
  let priorNeverDisp := Marriage.DirimentImpediment.priorBond.isNeverDispensable
  let fmtPivots (ps : List MarriageOpenFactor) : String :=
    if ps.isEmpty then "[] (none — canonically determined)"
    else String.intercalate "; " (ps.map formatMarriagePivot)
  joinLines
    [ "Open-Texture K3 Lattice & Roman Rota Jurisprudence Evaluation"
    , "============================================================"
    , s!"Black-Letter PriorBond: {q.priorBond} (c. 1085 never dispensable: {priorNeverDisp})"
    , s!"Baseline c. 1095 n. 2°: {formatTriVal q.discretion}"
    , s!"Baseline K3 Ruling    : {formatTriVal baseRuling}"
    , s!"Baseline Pivots       : {fmtPivots basePivots}"
    , "------------------------------------------------------------"
    , s!"DC Art. 247 Certitude : {formatCertitude q.certitude} (moral certitude attained: {moralCert})"
    , s!"JPII 1987 Threshold   : {if q.difficultyOnly then "mereDifficulty (NEVER invalidates c. 1095)" else "trueIncapacity"} (satisfies c. 1095 n. 2°: {rota1095_2})"
    , s!"Rota-Refined K3 Ruling: {formatTriVal refinedRuling}"
    , s!"Refined Pivots        : {fmtPivots refinedPivots}"
    ]

def formatDossier : String :=
  let t1 := allProposals.filter (fun p => decide (p.tier = .mechanicalCrossrefRestoration))
  let t2 := allProposals.filter (fun p => decide (p.tier = .vocarePeccatoresHarmonization))
  let t3 := allProposals.filter (fun p => decide (p.tier = .dualCodeStructuralLacuna))
  let lagCanons := (webEditionSyncChecklist.map (·.canonCount)).sum
  let cicLag := ((webEditionSyncChecklist.filter (fun w => decide (w.code = .cic))).map (·.canonCount)).sum
  let cceoLag := ((webEditionSyncChecklist.filter (fun w => decide (w.code = .cceo))).map (·.canonCount)).sum
  let propLines := allProposals.map fun p =>
    s!"  [{p.id}] {p.canonRef} ({formatTargetCode p.code}) — {formatTier p.tier} " ++
    s!"[witnesses: {p.witnessTheoremCount}, patches: {p.patchTheoremCount}]"
  let lagLines := webEditionSyncChecklist.map fun w =>
    let unit := if w.canonCount == 1 then "canon" else "canons"
    s!"  [{w.id}] {w.canonScope} ({formatTargetCode w.code}, {w.enactmentYear}, {w.canonCount} {unit})"
  let tradLines := preservedEasternTraditions.map fun et =>
    s!"  [{et.id}] {et.canonRef} (CCEO c. {et.cceoCanonNum})"
  joinLines
    ([ "Legislative Amendment Dossier (Dicastery for Legislative Texts)"
     , "============================================================"
     , s!"Total Legislative Proposals : {allProposals.length} " ++
         s!"(Part I: {t1.length} mechanical + Part II: {t2.length} Vocare Peccatores + Part III: {t3.length} dual-code)"
     , s!"Vatican.va Web-Edition Lags : {webEditionSyncChecklist.length} checkpoints totaling {lagCanons} canons ({cicLag} CIC + {cceoLag} CCEO)"
     , s!"Preserved Eastern Traditions: {preservedEasternTraditions.length} (zero overlap with all 17 proposals)"
     , ""
     , "PROPOSALS:"
     ] ++ propLines ++
     [ ""
     , "VATICAN.VA WEB-EDITION LAG CHECKPOINTS:"
     ] ++ lagLines ++
     [ ""
     , "PRESERVED EASTERN TRADITIONS (EXPLICIT NON-AMENDMENT LEDGER):"
     ] ++ tradLines)

def formatStats : String :=
  let lagCanons := (webEditionSyncChecklist.map (·.canonCount)).sum
  joinLines
    [ "Dual-Code Formalization Metrics (Compiled Lean 4 Kernel Constants)"
    , "============================================================"
    , s!"1983 Latin CIC Canons        : {totalCatalogCanons} " ++
        s!"({totalFormalizedCanons} formalized [{totalFormalizedLogicCanons} logic + {totalFormalizedBoundaryCanons} boundary], " ++
        s!"{totalPastoralOrDelegatedCanons} pastoral/delegated)"
    , s!"1990 Eastern CCEO Canons     : {totalCCEOCanons} " ++
        s!"({totalDirectlyFormalizedCCEOCanons} directly formalized/audited [{totalDualCodeFormalizedCanons} dual-code + {totalEmpiricalAuditCanons} empirical], " ++
        s!"{totalParallelToCICCanons} parallel to CIC, {totalPastoralOrParticularLawCanons} particular/pastoral)"
    , s!"Combined Dual-Code Canons    : {totalDualCodeCanons} (1,752 CIC + 1,546 CCEO)"
    , s!"Particular Law Jurisdictions : {allJurisdictions.length} (Universal, USCCB, CCCB, CBCEW, DBK)"
    , s!"Dignitas Connubii Clusters   : {dcReconciliationCatalog.length}"
    , s!"Amendment Dossier Proposals  : {allProposals.length} (8 + 5 + 4)"
    , s!"Web-Edition Lag Canons       : {lagCanons} ({webEditionSyncChecklist.length} checkpoints)"
    , s!"Preserved Eastern Traditions : {preservedEasternTraditions.length}"
    ]

/-- Pure command evaluator mapping a parsed `CliCommand` to its rendered terminal report. -/
def runCommand : CliCommand → String
  | .help => formatHelp
  | .lookup code canon => formatLookup code canon
  | .particular q => formatParticular q
  | .conclave q => formatConclave q
  | .openTexture q => formatOpenTexture q
  | .dossier => formatDossier
  | .stats => formatStats

/-! ## Section 4: Pure Parsing & Dispatch Verification Theorems -/

/-- Pure helper lemma: `joinLines (head :: tail)` is always non-empty whenever
`head` is non-empty (zero string unfolding of long formatted reports). -/
theorem joinLines_cons_ne_empty (head : String) (tail : List String)
    (hhead : head ≠ "") :
    joinLines (head :: tail) ≠ "" := by
  intro hemp
  cases tail with
  | nil =>
      exact hhead hemp
  | cons next rest =>
      have hlen : (head ++ "\n" ++ joinLines (next :: rest)).length = 0 := by
        simpa [joinLines] using congrArg String.length hemp
      simp only [String.length_append] at hlen
      have hzero : head.length = 0 := by omega
      exact hhead (String.length_eq_zero_iff.mp hzero)

theorem parseArgs_empty_is_help :
    parseArgs [] = .ok .help := rfl

theorem parseArgs_help :
    parseArgs ["help"] = .ok .help ∧
    parseArgs ["--help"] = .ok .help ∧
    parseArgs ["-h"] = .ok .help := ⟨rfl, rfl, rfl⟩

theorem parseArgs_lookup_cic :
    parseArgs ["lookup", "cic", "1078"] = .ok (.lookup .cic 1078) := rfl

theorem parseArgs_lookup_cceo :
    parseArgs ["lookup", "cceo", "1380"] = .ok (.lookup .cceo 1380) := rfl

theorem parseArgs_dossier :
    parseArgs ["dossier"] = .ok .dossier := rfl

theorem parseArgs_stats :
    parseArgs ["stats"] = .ok .stats := rfl

theorem parseArgs_conclave_flags :
    parseArgs ["conclave", "--age-at-vacancy", "79", "--ballots", "35",
      "--votes-for", "80", "--total-electors", "120", "--post2007"] =
    .ok (.conclave { ageAtVacancy := 79, ballots := 35, votesFor := 80,
                     totalElectors := 120, post2007 := true }) := rfl

theorem parseArgs_particular_flags :
    parseArgs ["particular", "--jurisdiction", "germany", "--feast", "assumption",
      "--day", "monday", "--kirchenaustritt"] =
    .ok (.particular { jurisdiction := .dbkGermany, feast := .assumption,
                       day := .mon, kirchenaustritt := true }) := rfl

theorem parseArgs_openTexture_positional :
    parseArgs ["open-texture", "false", "open", "moral", "false"] =
    .ok (.openTexture { priorBond := false, discretion := .openPrudential,
                        certitude := .moralCertitude, difficultyOnly := false }) := rfl

theorem runCommand_lookup_cic_1078_nonempty :
    (lookupCanon 1078).isSome = true ∧
    runCommand (.lookup .cic 1078) ≠ "" := by
  refine ⟨by decide, ?_⟩
  simp only [runCommand, formatLookup]
  cases h : lookupCanon 1078 with
  | none =>
      have : (lookupCanon 1078).isSome = true := by decide
      rw [h] at this; cases this
  | some sec =>
      exact joinLines_cons_ne_empty _ _ (by decide)

theorem runCommand_lookup_cceo_1380_nonempty :
    (lookupCCEOCanon 1380).isSome = true ∧
    runCommand (.lookup .cceo 1380) ≠ "" := by
  refine ⟨by decide, ?_⟩
  simp only [runCommand, formatLookup]
  cases h : lookupCCEOCanon 1380 with
  | none =>
      have : (lookupCCEOCanon 1380).isSome = true := by decide
      rw [h] at this; cases this
  | some sec =>
      exact joinLines_cons_ne_empty _ _ (by decide)

theorem runCommand_dossier_and_stats_nonempty :
    runCommand .dossier ≠ "" ∧
    runCommand .stats ≠ "" := by
  refine ⟨?_, ?_⟩
  · exact joinLines_cons_ne_empty _ _ (by decide)
  · exact joinLines_cons_ne_empty _ _ (by decide)

theorem runCommand_particular_conclave_openTexture_nonempty :
    runCommand (.particular { jurisdiction := .dbkGermany, feast := .assumption,
                              day := .mon, kirchenaustritt := true }) ≠ "" ∧
    runCommand (.conclave { ageAtVacancy := 79, ballots := 35, votesFor := 80,
                            totalElectors := 120, post2007 := true }) ≠ "" ∧
    runCommand (.openTexture { priorBond := false, discretion := .openPrudential,
                               certitude := .moralCertitude, difficultyOnly := false }) ≠ "" := by
  refine ⟨?_, ?_, ?_⟩
  · exact joinLines_cons_ne_empty _ _ (by decide)
  · exact joinLines_cons_ne_empty _ _ (by decide)
  · exact joinLines_cons_ne_empty _ _ (by decide)

end CanonLaw.CLI
