import Lean

/-!
# Untyped lambda calculus: syntax and evaluator
AI assistance: this source was generated with ChatGPT.
Bound variables use zero-based De Bruijn indices; free variables keep names.
-/
namespace LambdaCalc

/-- Syntax: a bound variable, free variable, abstraction or application. -/
inductive Term where
  | bvar : Nat → Term
  | fvar : String → Term
  | lam : Term → Term
  | app : Term → Term → Term
  deriving Repr, BEq, DecidableEq

/-- Named surface syntax for writing examples. -/
inductive Named where
  | var : String → Named
  | lam : String → Named → Named
  | app : Named → Named → Named
  deriving Repr

/-- Find the closest enclosing binder (index 0 is the closest). -/
def indexOf (name : String) : List String → Option Nat
  | [] => none
  | x :: xs =>
    if name == x then some 0 else (indexOf name xs).map Nat.succ

/-- Translate named syntax into locally nameless syntax. -/
def lower (env : List String) : Named → Term
  | .var x =>
    match indexOf x env with
    | some i => .bvar i
    | none => .fvar x
  | .lam x body => .lam (lower (x :: env) body)
  | .app f a => .app (lower env f) (lower env a)

def Named.toTerm (t : Named) : Term := lower [] t

/-- Alpha-equivalence becomes structural equality after translation. -/
def alphaEq (a b : Named) : Bool := a.toTerm == b.toTerm

/-- Free names, with repeated occurrences retained. -/
def freeVars : Term → List String
  | .bvar _ => []
  | .fvar x => [x]
  | .lam body => freeVars body
  | .app f a => freeVars f ++ freeVars a

/-- No dangling bound indices at the specified surrounding binder depth. -/
def wellScoped (depth : Nat) : Term → Bool
  | .bvar i => decide (i < depth)
  | .fvar _ => true
  | .lam body => wellScoped (depth + 1) body
  | .app f a => wellScoped depth f && wellScoped depth a

/-- A closed term is well-scoped and has no free names. -/
def isClosed (t : Term) : Bool := wellScoped 0 t && (freeVars t).isEmpty

/-- Display indices explicitly; free variables are prefixed with a dollar sign. -/
def pretty : Term → String
  | .bvar i => "#" ++ toString i
  | .fvar x => "$" ++ x
  | .lam body => "(λ. " ++ pretty body ++ ")"
  | .app f a => "(" ++ pretty f ++ " " ++ pretty a ++ ")"

/-- Shift every index at or above cutoff upward by amount. -/
def shift (amount cutoff : Nat) : Term → Term
  | .bvar i => if i >= cutoff then .bvar (i + amount) else .bvar i
  | .fvar x => .fvar x
  | .lam body => .lam (shift amount (cutoff + 1) body)
  | .app f a => .app (shift amount cutoff f) (shift amount cutoff a)

/--
Remove binder k and substitute its occurrences with replacement.
Going beneath a lambda shifts the replacement so that its outer references
remain outer references. Indices above the deleted binder decrease by one.
The replacement is already expressed in the context at the insertion site,
with the deleted binder absent. Beta reduction starts at k = 0.
-/
def subst (k : Nat) (replacement : Term) : Term → Term
  | .bvar i =>
    if i == k then replacement
    else if i > k then .bvar (i - 1)
    else .bvar i
  | .fvar x => .fvar x
  | .lam body => .lam (subst (k + 1) (shift 1 0 replacement) body)
  | .app f a => .app (subst k replacement f) (subst k replacement a)

/-- Substitute the argument for the lambda's innermost binder. -/
def instantiate (body arg : Term) : Term := subst 0 arg body

/-- Contract only a beta-redex at the root. -/
def contract : Term → Option Term
  | .app (.lam body) arg => some (instantiate body arg)
  | _ => none

/-- One leftmost-outermost beta step (including underneath abstractions). -/
def step : Term → Option Term
  | .bvar _ => none
  | .fvar _ => none
  | .lam body => (step body).map Term.lam
  | .app f a =>
    match contract (.app f a) with
    | some next => some next
    | none =>
      match step f with
      | some f' => some (.app f' a)
      | none => (step a).map (Term.app f)

inductive Status where
  | normal
  | exhausted
  deriving Repr, BEq, DecidableEq

structure Result where
  term : Term
  steps : Nat
  status : Status
  deriving Repr

/-- At most fuel contractions. Check normality even when fuel reaches zero. -/
def normalize : Nat → Term → Result
  | 0, t =>
    match step t with
    | none => ⟨t, 0, .normal⟩
    | some _ => ⟨t, 0, .exhausted⟩
  | fuel + 1, t =>
    match step t with
    | none => ⟨t, 0, .normal⟩
    | some next =>
      let r := normalize fuel next
      ⟨r.term, r.steps + 1, r.status⟩

/-- Initial term followed by at most fuel reduction steps. -/
def reductionTrace : Nat → Term → List Term
  | 0, t => [t]
  | fuel + 1, t =>
    match step t with
    | none => [t]
    | some next => t :: reductionTrace fuel next

end LambdaCalc
