import InfluenceCapacity.CurrentPaper.Representation
import InfluenceCapacity.CurrentPaper.AnalyticCore
import Mathlib.LinearAlgebra.Basis.VectorSpace
import Mathlib.Data.Real.Irrational

/-!
# Assumption-relaxation diagnostics

The witnesses and impossibility result below make the five clauses of the
manuscript's relaxation proposition mathematical rather than editorial prose.
-/

namespace InfluenceCapacity.CurrentPaper

noncomputable section

/-- Dropping strict monotonicity permits the zero-exponent solution. -/
theorem zeroExponent_scalingWitness :
    let F : (Fin 1 → ℝ) → ℝ := fun _ => 1
    let q : Fin 1 → ℝ → ℝ := fun _ _ => 1
    (∀ x, PositiveOrthant x → 0 < F x) ∧
    (∀ x k lambda, PositiveOrthant x → 0 < lambda →
      F (scaleCoordinate x k lambda) = q k lambda * F x) ∧
    ¬(∀ x k u v, PositiveOrthant x → 0 < u → u < v →
      F (replaceCoordinate x k u) < F (replaceCoordinate x k v)) := by
  dsimp
  constructor
  · intro x hx
    norm_num
  constructor
  · intro x k lambda hx hlambda
    norm_num
  · intro hstrict
    have h := hstrict (unitProfile 1) 0 1 2
      (positive_unitProfile 1) zero_lt_one one_lt_two
    norm_num at h

/-- Dropping strict monotonicity also permits a negative-exponent solution. -/
theorem negativeExponent_scalingWitness :
    let F : (Fin 1 → ℝ) → ℝ := fun x => (x 0)⁻¹
    let q : Fin 1 → ℝ → ℝ := fun _ lambda => lambda⁻¹
    (∀ x, PositiveOrthant x → 0 < F x) ∧
    (∀ x k lambda, PositiveOrthant x → 0 < lambda →
      F (scaleCoordinate x k lambda) = q k lambda * F x) ∧
    ∃ x u v, PositiveOrthant x ∧ 0 < u ∧ u < v ∧
      F (replaceCoordinate x 0 v) < F (replaceCoordinate x 0 u) := by
  dsimp
  constructor
  · intro x hx
    exact inv_pos.mpr (hx 0)
  constructor
  · intro x k lambda hx hlambda
    fin_cases k
    simp [scaleCoordinate, replaceCoordinate, unitProfile,
      mul_inv_rev]
    ring
  · refine ⟨unitProfile 1, 1, 2, positive_unitProfile 1,
      zero_lt_one, one_lt_two, ?_⟩
    norm_num [replaceCoordinate, unitProfile]

/-- The additive positive aggregator is continuous and strictly increasing on
the positive orthant but cannot have a base-point-independent scaling factor. -/
theorem additiveAggregator_not_coordinateScaling :
    let F : (Fin 2 → ℝ) → ℝ := fun x => x 0 + x 1
    (∀ x, PositiveOrthant x → 0 < F x) ∧
    (∀ x u v, PositiveOrthant x → 0 < u → u < v →
      F (replaceCoordinate x 0 u) < F (replaceCoordinate x 0 v)) ∧
    ¬∃ q : ℝ → ℝ, ∀ x lambda, PositiveOrthant x → 0 < lambda →
      F (scaleCoordinate x 0 lambda) = q lambda * F x := by
  dsimp
  constructor
  · intro x hx
    nlinarith [hx 0, hx 1]
  constructor
  · intro x u v hx hu huv
    simp [replaceCoordinate]
    exact huv
  · rintro ⟨q, hq⟩
    let x : Fin 2 → ℝ := ![1, 1]
    let y : Fin 2 → ℝ := ![1, 2]
    have hx : PositiveOrthant x := by
      intro k
      fin_cases k <;> norm_num [x]
    have hy : PositiveOrthant y := by
      intro k
      fin_cases k <;> norm_num [y]
    have hqx := hq x 2 hx (by norm_num)
    have hqy := hq y 2 hy (by norm_num)
    norm_num [x, y, scaleCoordinate, replaceCoordinate] at hqx hqy
    nlinarith

/-- Pareto comparison on two coordinates is not representable by one real
number with an exact if-and-only-if order correspondence. -/
theorem paretoOrder_not_scalarRepresentable :
    ¬∃ f : (Fin 2 → ℝ) → ℝ,
      ∀ x y, ((∀ k, x k ≤ y k) ↔ f x ≤ f y) := by
  rintro ⟨f, hf⟩
  let x : Fin 2 → ℝ := ![1, 0]
  let y : Fin 2 → ℝ := ![0, 1]
  rcases le_total (f x) (f y) with hxy | hyx
  · have hpareto := (hf x y).2 hxy
    have := hpareto 0
    norm_num [x, y] at this
  · have hpareto := (hf y x).2 hyx
    have := hpareto 1
    norm_num [x, y] at this

/-- There is a discontinuous additive Cauchy solution on the reals.  The proof
constructs a nonzero rational-linear functional vanishing on the rational span
of one; continuity would force real-linearity and hence make it identically
zero. -/
theorem exists_discontinuous_additive :
    ∃ g : ℝ →+ ℝ, ¬Continuous g := by
  let p : Submodule ℚ ℝ := ℚ ∙ (1 : ℝ)
  have hsqrt : Real.sqrt 2 ∉ p := by
    intro hs
    rcases Submodule.mem_span_singleton.mp hs with ⟨q, hq⟩
    apply irrational_sqrt_two
    refine ⟨q, ?_⟩
    simpa using hq
  have hp : p < ⊤ := by
    apply lt_top_iff_ne_top.mpr
    intro heq
    apply hsqrt
    rw [heq]
    exact Submodule.mem_top
  obtain ⟨f, hfne, hker⟩ := p.exists_le_ker_of_lt_top hp
  let castQ : ℚ →ₗ[ℚ] ℝ := Algebra.linearMap ℚ ℝ
  let gLinear : ℝ →ₗ[ℚ] ℝ := castQ.comp f
  have hg_ne : gLinear ≠ 0 := by
    intro hg
    apply hfne
    ext x
    have hx := LinearMap.congr_fun hg x
    dsimp [gLinear, castQ] at hx
    change f x = 0
    apply (Rat.cast_eq_zero (α := ℝ)).mp
    simpa using hx
  have hg_one : gLinear 1 = 0 := by
    have hone : (1 : ℝ) ∈ p := Submodule.mem_span_singleton_self 1
    have hfone : f 1 = 0 := LinearMap.mem_ker.mp (hker hone)
    simp [gLinear, castQ, hfone]
  refine ⟨gLinear.toAddMonoidHom, ?_⟩
  intro hcontinuous
  apply hg_ne
  ext x
  have hlinear := map_real_smul gLinear.toAddMonoidHom hcontinuous x (1 : ℝ)
  change gLinear (x * 1) = x * gLinear 1 at hlinear
  simpa [hg_one] using hlinear

/-- Exponentiating the discontinuous additive solution produces a positive
multiplicative Cauchy solution whose log-coordinate transform is not
continuous. -/
theorem exists_nonregular_multiplicative :
    ∃ q : ℝ → ℝ,
      (∀ x, 0 < q x) ∧
      (∀ x y, 0 < x → 0 < y → q (x * y) = q x * q y) ∧
      ¬Continuous (fun t => Real.log (q (Real.exp t))) := by
  obtain ⟨g, hg⟩ := exists_discontinuous_additive
  let q : ℝ → ℝ := fun x => Real.exp (g (Real.log x))
  refine ⟨q, fun x => Real.exp_pos _, ?_, ?_⟩
  · intro x y hx hy
    dsimp [q]
    rw [Real.log_mul hx.ne' hy.ne', map_add, Real.exp_add]
  · intro hcontinuous
    apply hg
    have heq : (fun t => Real.log (q (Real.exp t))) = g := by
      funext t
      simp [q]
    rw [heq] at hcontinuous
    exact hcontinuous

/-- The boundary-zero clause is a derived consequence of positive exponents,
not an independent interior assumption. -/
theorem boundaryAnnihilation_isDerived
    (K pi mu nu : ℝ) (gamma : Exponents) :
    cobbDouglas K gamma 0 mu nu = 0 ∧
      cobbDouglas K gamma pi 0 nu = 0 ∧
      cobbDouglas K gamma pi mu 0 = 0 := by
  exact ⟨cobbDouglas_zero_pi K mu nu gamma,
    cobbDouglas_zero_mu K pi nu gamma,
    cobbDouglas_zero_nu K pi mu gamma⟩

def RelaxationDiagnosticsClaim : Prop :=
  (let F : (Fin 1 → ℝ) → ℝ := fun _ => 1
   let q : Fin 1 → ℝ → ℝ := fun _ _ => 1
   (∀ x, PositiveOrthant x → 0 < F x) ∧
   (∀ x k lambda, PositiveOrthant x → 0 < lambda →
      F (scaleCoordinate x k lambda) = q k lambda * F x) ∧
   ¬(∀ x k u v, PositiveOrthant x → 0 < u → u < v →
      F (replaceCoordinate x k u) < F (replaceCoordinate x k v))) ∧
  (let F : (Fin 1 → ℝ) → ℝ := fun x => (x 0)⁻¹
   let q : Fin 1 → ℝ → ℝ := fun _ lambda => lambda⁻¹
   (∀ x, PositiveOrthant x → 0 < F x) ∧
   (∀ x k lambda, PositiveOrthant x → 0 < lambda →
      F (scaleCoordinate x k lambda) = q k lambda * F x) ∧
   ∃ x u v, PositiveOrthant x ∧ 0 < u ∧ u < v ∧
      F (replaceCoordinate x 0 v) < F (replaceCoordinate x 0 u)) ∧
  (let F : (Fin 2 → ℝ) → ℝ := fun x => x 0 + x 1
   (∀ x, PositiveOrthant x → 0 < F x) ∧
   (∀ x u v, PositiveOrthant x → 0 < u → u < v →
      F (replaceCoordinate x 0 u) < F (replaceCoordinate x 0 v)) ∧
   ¬∃ q : ℝ → ℝ, ∀ x lambda, PositiveOrthant x → 0 < lambda →
      F (scaleCoordinate x 0 lambda) = q lambda * F x) ∧
  (¬∃ f : (Fin 2 → ℝ) → ℝ,
      ∀ x y, ((∀ k, x k ≤ y k) ↔ f x ≤ f y)) ∧
  (∃ q : ℝ → ℝ,
      (∀ x, 0 < q x) ∧
      (∀ x y, 0 < x → 0 < y → q (x * y) = q x * q y) ∧
      ¬Continuous (fun t => Real.log (q (Real.exp t)))) ∧
  ∀ (K pi mu nu : ℝ) (gamma : Exponents),
    cobbDouglas K gamma 0 mu nu = 0 ∧
      cobbDouglas K gamma pi 0 nu = 0 ∧
      cobbDouglas K gamma pi mu 0 = 0

theorem relaxationDiagnosticsClaim_proved : RelaxationDiagnosticsClaim := by
  exact ⟨zeroExponent_scalingWitness,
    negativeExponent_scalingWitness,
    additiveAggregator_not_coordinateScaling,
    paretoOrder_not_scalarRepresentable,
    exists_nonregular_multiplicative,
    boundaryAnnihilation_isDerived⟩

end

end InfluenceCapacity.CurrentPaper
