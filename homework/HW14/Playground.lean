import LambdaCalc

/-! Edit these examples in VS Code. AI-assisted source (ChatGPT). -/
open LambdaCalc

-- (λx. x) z
#eval pretty (Named.toTerm (.app (.lam "x" (.var "x")) (.var "z")))
#eval pretty ((normalize 20 (Named.toTerm (.app (.lam "x" (.var "x")) (.var "z")))).term)

-- Try changing 2 and 3 to other natural numbers.
#eval decodeChurch ((normalize 100 (app2 churchAdd (church 2) (church 3))).term)
#eval decodeChurch ((normalize 100 (app2 churchMul (church 2) (church 3))).term)

-- Alpha equivalence and free variables.
#eval alphaEq (.lam "x" (.var "x")) (.lam "y" (.var "y"))
#eval freeVars (Named.toTerm (.lam "x" (.app (.var "x") (.var "y"))))

-- Inspect every intermediate beta step.
#eval (reductionTrace 10 (app2 konst (.fvar "a") (.fvar "b"))).map pretty
#eval (normalize 10 omega).status

-- Inspect the types of the formal proofs.
#check step_sound
#check normalize_sound
#check normal_status
#check identity_beta
#check omega_step
#print axioms step_sound
#print axioms normalize_sound
