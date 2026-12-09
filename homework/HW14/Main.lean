import LambdaCalc

/-! Executable demonstrations. AI-assisted source (ChatGPT). -/
open LambdaCalc

def statusText : Status → String
  | .normal => "normal form"
  | .exhausted => "fuel exhausted"

def demo (title : String) (term : Term) (fuel : Nat := 100) : IO Unit := do
  let r := normalize fuel term
  IO.println s!"\n[{title}]"
  IO.println s!"  input  : {pretty term}"
  IO.println s!"  result : {pretty r.term}"
  IO.println s!"  steps  : {r.steps} ({statusText r.status})"

def demoNumber (title : String) (term : Term) : IO Unit := do
  let r := normalize 200 term
  demo title term 200
  match r.status, decodeChurch r.term with
  | .normal, some n => IO.println s!"  number : {n}"
  | _, _ => IO.println "  number : not a canonical numeral / unfinished"

def demoBool (title : String) (term : Term) : IO Unit := do
  let r := normalize 100 term
  demo title term
  match r.status, decodeBool r.term with
  | .normal, some b => IO.println s!"  boolean: {b}"
  | _, _ => IO.println "  boolean: not a canonical boolean / unfinished"

def showTrace (term : Term) (fuel : Nat) : IO Unit := do
  IO.println "\n[Beta reduction trace]"
  let mut i := 0
  for t in reductionTrace fuel term do
    IO.println s!"  {i}: {pretty t}"
    i := i + 1

def main : IO Unit := do
  IO.println "=== Lambda Calculus in Lean 4 ==="
  IO.println "#i = bound variable index, $name = free variable"
  demo "Identity: (lambda x. x) a" (.app identity (.fvar "a"))
  demo "Capture avoidance: (lambda x. lambda y. x) y" captureExample
  let same := alphaEq (.lam "x" (.var "x")) (.lam "y" (.var "y"))
  IO.println s!"\nAlpha-equivalence: {same}"
  demo "S K K" (app2 combinatorS konst konst)
  demoBool "NOT TRUE" (.app churchNot churchTrue)
  demoBool "TRUE AND FALSE" (app2 churchAnd churchTrue churchFalse)
  demoBool "FALSE OR TRUE" (app2 churchOr churchFalse churchTrue)
  demoNumber "SUCC 2" (.app churchSucc (church 2))
  demoNumber "2 + 3" (app2 churchAdd (church 2) (church 3))
  demoNumber "2 * 3" (app2 churchMul (church 2) (church 3))
  demo "IF TRUE yes Omega" (app3 churchIf churchTrue (.fvar "yes") omega)
  demo "Omega (non-terminating)" omega 10
  showTrace (app2 konst (.fvar "a") (.fvar "b")) 10
