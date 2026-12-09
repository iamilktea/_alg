import LambdaCalc.Church

/-! Declarative beta reduction and soundness proofs. AI-assisted (ChatGPT). -/
namespace LambdaCalc

/-- A beta step may be performed at any redex in the term. -/
inductive Step : Term → Term → Prop where
  | beta (body arg : Term) :
      Step (.app (.lam body) arg) (instantiate body arg)
  | underLam {t u : Term} : Step t u → Step (.lam t) (.lam u)
  | appLeft {f f' : Term} (a : Term) :
      Step f f' → Step (.app f a) (.app f' a)
  | appRight (f : Term) {a a' : Term} :
      Step a a' → Step (.app f a) (.app f a')

/-- Reflexive transitive closure of beta reduction. -/
inductive MultiStep : Term → Term → Prop where
  | refl (t : Term) : MultiStep t t
  | next {t u v : Term} : Step t u → MultiStep u v → MultiStep t v

/-- A successful root contraction is a legal beta step. -/
theorem contract_sound {t u : Term} (h : contract t = some u) : Step t u := by
  cases t with
  | bvar i => simp [contract] at h
  | fvar x => simp [contract] at h
  | lam body => simp [contract] at h
  | app f a =>
    cases f with
    | bvar i => simp [contract] at h
    | fvar x => simp [contract] at h
    | app g b => simp [contract] at h
    | lam body =>
      simp [contract] at h
      subst u
      exact Step.beta body a

/-- Every successful evaluator step is a legal beta reduction. -/
theorem step_sound {t u : Term} (h : step t = some u) : Step t u := by
  induction t generalizing u with
  | bvar i => simp [step] at h
  | fvar x => simp [step] at h
  | lam body ih =>
    cases hs : step body with
    | none => simp [step, hs] at h
    | some b =>
      have hb : Step body b := by
        apply ih
        exact hs
      simp [step, hs] at h
      subst u
      exact Step.underLam hb
  | app f a ihf iha =>
    cases hc : contract (.app f a) with
    | some v =>
      have hv := contract_sound hc
      simp [step, hc] at h
      subst u
      exact hv
    | none =>
      cases hf : step f with
      | some v =>
        have hv : Step f v := by
          apply ihf
          exact hf
        simp [step, hc, hf] at h
        subst u
        exact Step.appLeft a hv
      | none =>
        cases ha : step a with
        | none => simp [step, hc, hf, ha] at h
        | some v =>
          have hv : Step a v := by
            apply iha
            exact ha
          simp [step, hc, hf, ha] at h
          subst u
          exact Step.appRight f hv

/-- Every result is reachable by zero or more legal beta steps. -/
theorem normalize_sound (fuel : Nat) (t : Term) :
    MultiStep t (normalize fuel t).term := by
  induction fuel generalizing t with
  | zero =>
    cases hs : step t <;> simpa [normalize, hs] using MultiStep.refl t
  | succ fuel ih =>
    cases hs : step t with
    | none => simpa [normalize, hs] using MultiStep.refl t
    | some u =>
      simpa [normalize, hs] using MultiStep.next (step_sound hs) (ih u)

/-- Normal status guarantees the evaluator cannot perform another step. -/
theorem normal_status {fuel : Nat} {t : Term}
    (h : (normalize fuel t).status = .normal) :
    step (normalize fuel t).term = none := by
  induction fuel generalizing t with
  | zero =>
    cases hs : step t with
    | none => simpa [normalize, hs] using hs
    | some u => simp [normalize, hs] at h
  | succ fuel ih =>
    cases hs : step t with
    | none => simpa [normalize, hs] using hs
    | some u =>
      have hn : (normalize fuel u).status = .normal := by
        simpa [normalize, hs] using h
      have hu : step (normalize fuel u).term = none := by
        apply ih
        exact hn
      simpa [normalize, hs] using hu

/-- The identity law holds for every argument, including open terms. -/
theorem identity_beta (t : Term) : step (.app identity t) = some t := by
  rfl

/-- Omega takes a step back to itself; equality is not a stopping criterion. -/
theorem omega_step : step omega = some omega := by
  rfl

end LambdaCalc
