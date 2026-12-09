import LambdaCalc.Proofs

/-! Compile-time regression checks. AI-assisted source (ChatGPT). -/
namespace LambdaCalc

set_option maxRecDepth 4096
set_option maxHeartbeats 2000000

-- Alpha equivalence, shadowing and free names.
#guard alphaEq (.lam "x" (.var "x")) (.lam "y" (.var "y"))
#guard !(alphaEq (.lam "x" (.var "z")) (.lam "z" (.var "z")))
#guard (Named.toTerm (.lam "x" (.lam "x" (.var "x")))) == .lam (.lam (.bvar 0))
#guard freeVars (Named.toTerm (.lam "x" (.app (.var "x") (.var "y")))) == ["y"]
#guard isClosed identity
#guard !(isClosed (.fvar "y"))
#guard !(wellScoped 0 (.bvar 0))

-- Capture avoidance: (λx. λy. x) y -> λ. $y, not λ. #0.
def captureExample : Term :=
  Named.toTerm (.app (.lam "x" (.lam "y" (.var "x"))) (.var "y"))

#guard (normalize 10 captureExample).term == .lam (.fvar "y")

-- Under an outer lambda: inserting #0 beneath another binder must shift it.
def outerReference : Term :=
  .lam (.app (.lam (.lam (.bvar 1))) (.bvar 0))

#guard (normalize 10 outerReference).term == .lam (.lam (.bvar 1))

-- Deleting the inner binder also decrements higher indices.
#guard step (.lam (.app (.lam (.bvar 1)) (.fvar "a"))) == some (.lam (.bvar 0))

-- I, K and S K K.
#guard step (.app identity (.fvar "a")) == some (.fvar "a")
#guard (normalize 20 (app2 konst (.fvar "a") omega)).term == .fvar "a"
#guard (normalize 50 (app2 combinatorS konst konst)).term == identity

-- Zero fuel: normal terms are recognized, reducible terms are exhausted.
#guard (normalize 0 identity).status == .normal
#guard (normalize 0 omega).status == .exhausted
#guard (normalize 1 (.app identity (.fvar "a"))).status == .normal
#guard (normalize 12 omega).status == .exhausted
#guard (normalize 12 omega).steps == 12
#guard (reductionTrace 3 omega).length == 4

-- Church boolean truth tables.
#guard (normalize 30 (.app churchNot churchTrue)).term == churchFalse
#guard (normalize 30 (.app churchNot churchFalse)).term == churchTrue
#guard (normalize 30 (app2 churchAnd churchTrue churchTrue)).term == churchTrue
#guard (normalize 30 (app2 churchAnd churchTrue churchFalse)).term == churchFalse
#guard (normalize 30 (app2 churchAnd churchFalse churchTrue)).term == churchFalse
#guard (normalize 30 (app2 churchAnd churchFalse churchFalse)).term == churchFalse
#guard (normalize 30 (app2 churchOr churchTrue churchTrue)).term == churchTrue
#guard (normalize 30 (app2 churchOr churchTrue churchFalse)).term == churchTrue
#guard (normalize 30 (app2 churchOr churchFalse churchTrue)).term == churchTrue
#guard (normalize 30 (app2 churchOr churchFalse churchFalse)).term == churchFalse
#guard (normalize 30 (app3 churchIf churchTrue (.fvar "yes") omega)).term == .fvar "yes"
#guard (normalize 30 (app3 churchIf churchFalse omega (.fvar "no"))).term == .fvar "no"

-- Numerals and arithmetic.
#guard decodeChurch (church 0) == some 0
#guard decodeChurch (church 5) == some 5
#guard decodeChurch identity == none
#guard decodeChurch (normalize 100 (.app churchSucc (church 2))).term == some 3
#guard decodeChurch (normalize 100 (app2 churchAdd (church 2) (church 3))).term == some 5
#guard decodeChurch (normalize 100 (app2 churchMul (church 2) (church 3))).term == some 6
#guard decodeChurch (normalize 100 (app2 churchMul (church 0) (church 3))).term == some 0
#guard decodeChurch (normalize 100 (app2 churchMul (church 3) (church 0))).term == some 0

-- Small concrete equalities are also stated as Lean theorems.
theorem church_one_plus_one :
    (normalize 30 (app2 churchAdd (church 1) (church 1))).term = church 2 := by
  rfl

theorem church_two_times_two :
    (normalize 50 (app2 churchMul (church 2) (church 2))).term = church 4 := by
  rfl

end LambdaCalc
