import LambdaCalc.Core

/-! Church encodings and example terms. AI-assisted source (ChatGPT). -/
namespace LambdaCalc

-- I = λx. x; K = λx. λy. x
def identity : Term := .lam (.bvar 0)
def konst : Term := .lam (.lam (.bvar 1))

-- S = λx. λy. λz. x z (y z)
def combinatorS : Term :=
  .lam (.lam (.lam (.app (.app (.bvar 2) (.bvar 0))
    (.app (.bvar 1) (.bvar 0)))))

-- Ω = (λx. x x) (λx. x x)
def omega : Term :=
  let self : Term := .lam (.app (.bvar 0) (.bvar 0))
  .app self self

-- TRUE = λt. λf. t; FALSE = λt. λf. f
def churchTrue : Term := .lam (.lam (.bvar 1))
def churchFalse : Term := .lam (.lam (.bvar 0))

-- IF = λb. λt. λf. b t f
def churchIf : Term :=
  .lam (.lam (.lam (.app (.app (.bvar 2) (.bvar 1)) (.bvar 0))))

-- NOT = λp. p FALSE TRUE
def churchNot : Term :=
  .lam (.app (.app (.bvar 0) churchFalse) churchTrue)

-- AND = λp. λq. p q p
def churchAnd : Term :=
  .lam (.lam (.app (.app (.bvar 1) (.bvar 0)) (.bvar 1)))

-- OR = λp. λq. p p q
def churchOr : Term :=
  .lam (.lam (.app (.app (.bvar 1) (.bvar 1)) (.bvar 0)))

/-- n applications of f (#1) to x (#0). -/
def churchBody : Nat → Term
  | 0 => .bvar 0
  | n + 1 => .app (.bvar 1) (churchBody n)

/-- Church numeral n = λf. λx. f^n x. -/
def church (n : Nat) : Term := .lam (.lam (churchBody n))

-- SUCC = λn. λf. λx. f (n f x)
def churchSucc : Term :=
  .lam (.lam (.lam (.app (.bvar 1)
    (.app (.app (.bvar 2) (.bvar 1)) (.bvar 0)))))

-- ADD = λm. λn. λf. λx. m f (n f x)
def churchAdd : Term :=
  .lam (.lam (.lam (.lam
    (.app (.app (.bvar 3) (.bvar 1))
      (.app (.app (.bvar 2) (.bvar 1)) (.bvar 0))))))

-- MUL = λm. λn. λf. λx. m (n f) x
def churchMul : Term :=
  .lam (.lam (.lam (.lam
    (.app (.app (.bvar 3) (.app (.bvar 2) (.bvar 1))) (.bvar 0)))))

/-- Convenience constructor for f a b. -/
def app2 (f a b : Term) : Term := .app (.app f a) b

/-- Convenience constructor for f a b c. -/
def app3 (f a b c : Term) : Term := .app (app2 f a b) c

private def decodeBody : Term → Option Nat
  | .bvar 0 => some 0
  | .app (.bvar 1) rest => (decodeBody rest).map Nat.succ
  | _ => none

/-- Recognize canonical Church numerals; normalize before decoding. -/
def decodeChurch : Term → Option Nat
  | .lam (.lam body) => decodeBody body
  | _ => none

/-- Recognize canonical Church booleans. -/
def decodeBool : Term → Option Bool
  | .lam (.lam (.bvar 1)) => some true
  | .lam (.lam (.bvar 0)) => some false
  | _ => none

end LambdaCalc
