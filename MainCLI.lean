import CanonLaw.CLI

/-!
# Executable Entrypoint for `canon-cli` (`MainCLI.lean`)

Native Lean 4 terminal executable (`lake exe canon-cli`) dispatching CLI
arguments through `CanonLaw.CLI.parseArgs` and `CanonLaw.CLI.runCommand`.
-/

def main (args : List String) : IO UInt32 := do
  match CanonLaw.CLI.parseArgs args with
  | .ok cmd =>
      IO.println (CanonLaw.CLI.runCommand cmd)
      return 0
  | .error msg =>
      IO.eprintln s!"Error: {msg}"
      IO.eprintln "Run 'lake exe canon-cli help' for usage and examples."
      return 1
