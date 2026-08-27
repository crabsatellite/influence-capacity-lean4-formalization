import InfluenceCapacity.CurrentPaper.Definitions
import Mathlib.Topology.Instances.RealVectorSpace
import Mathlib.Topology.MetricSpace.Bounded

/-!
# Exact finite-dimensional representation theorem

This file follows the manuscript proof literally: scaling factors are shown to
be positive, strictly increasing, and multiplicative; their logarithms solve a
monotone additive Cauchy equation; finite-coordinate induction then yields the
product representation and a one-coordinate probe yields uniqueness.
-/

namespace InfluenceCapacity.CurrentPaper

noncomputable section

open scoped BigOperators

def unitProfile (n : ℕ) : Fin n → ℝ := fun _ => 1

def coordinatesOn {n : ℕ} (s : Finset (Fin n)) (x : Fin n → ℝ) :
    Fin n → ℝ := fun k => if k ∈ s then x k else 1

lemma positive_unitProfile (n : ℕ) : PositiveOrthant (unitProfile n) := by
  intro k
  simp [unitProfile]

lemma positive_coordinatesOn {n : ℕ} (s : Finset (Fin n))
    (x : Fin n → ℝ) (hx : PositiveOrthant x) :
    PositiveOrthant (coordinatesOn s x) := by
  intro k
  by_cases hk : k ∈ s
  · simpa [coordinatesOn, hk] using hx k
  · simp [coordinatesOn, hk]

lemma positive_scaleCoordinate {n : ℕ} (x : Fin n → ℝ) (k : Fin n)
    (lambda : ℝ) (hx : PositiveOrthant x) (hlambda : 0 < lambda) :
    PositiveOrthant (scaleCoordinate x k lambda) := by
  intro j
  by_cases hj : j = k
  · subst j
    simp [scaleCoordinate, replaceCoordinate, hlambda, hx k, mul_pos]
  · simp [scaleCoordinate, replaceCoordinate, Function.update_of_ne hj, hx j]

lemma scaleCoordinate_unit_value {n : ℕ} (k : Fin n) (value : ℝ) :
    scaleCoordinate (unitProfile n) k value =
      replaceCoordinate (unitProfile n) k value := by
  funext j
  by_cases hj : j = k
  · subst j
    simp [scaleCoordinate, replaceCoordinate, unitProfile]
  · simp [scaleCoordinate, replaceCoordinate, unitProfile,
      Function.update_of_ne hj]

lemma scaleCoordinate_same {n : ℕ} (x : Fin n → ℝ) (k : Fin n)
    (lambda eta : ℝ) :
    scaleCoordinate (scaleCoordinate x k eta) k lambda =
      scaleCoordinate x k (lambda * eta) := by
  funext j
  by_cases hj : j = k
  · subst j
    simp [scaleCoordinate, replaceCoordinate, mul_assoc]
  · simp [scaleCoordinate, replaceCoordinate, Function.update_of_ne hj]

lemma scale_coordinatesOn_insert {n : ℕ} (s : Finset (Fin n))
    (x : Fin n → ℝ) (k : Fin n) (hk : k ∉ s) :
    scaleCoordinate (coordinatesOn s x) k (x k) =
      coordinatesOn (insert k s) x := by
  funext j
  by_cases hj : j = k
  · subst j
    simp [scaleCoordinate, replaceCoordinate, coordinatesOn, hk]
  · simp [scaleCoordinate, replaceCoordinate, coordinatesOn,
      Function.update_of_ne hj, hj]

/-- A strictly monotone additive real function is a positive linear map. -/
theorem strictMono_additive_linear (phi : ℝ → ℝ)
    (hadd : ∀ x y, phi (x + y) = phi x + phi y)
    (hmono : StrictMono phi) :
    ∃ gamma : ℝ, 0 < gamma ∧ ∀ t, phi t = gamma * t := by
  have hzero : phi 0 = 0 := by
    have h := hadd 0 0
    simp only [zero_add] at h
    linarith
  let phiHom : ℝ →+ ℝ :=
    { toFun := phi
      map_zero' := hzero
      map_add' := hadd }
  have hbounded : Bornology.IsBounded (phiHom '' Set.Ioo (-1 : ℝ) 1) := by
    apply (Metric.isBounded_Icc (phi (-1)) (phi 1)).subset
    intro y hy
    rcases hy with ⟨x, hx, rfl⟩
    exact Set.mem_Icc.mpr
      ⟨hmono.monotone hx.1.le, hmono.monotone hx.2.le⟩
  have hcontinuous : Continuous phiHom :=
    phiHom.continuous_of_isBounded_nhds_zero
      (Ioo_mem_nhds (by norm_num) (by norm_num)) hbounded
  let gamma := phi 1
  have hgamma : 0 < gamma := by
    dsimp [gamma]
    rw [← hzero]
    exact hmono zero_lt_one
  refine ⟨gamma, hgamma, ?_⟩
  intro t
  have hlinear := map_real_smul phiHom hcontinuous t (1 : ℝ)
  change phi (t * 1) = t * phi 1 at hlinear
  dsimp [gamma]
  simpa [mul_comm] using hlinear

/-- Positive strictly increasing multiplicative functions on the positive
reals are exactly positive powers. -/
theorem strictMono_multiplicative_power
    (q : ℝ → ℝ)
    (hpositive : ∀ x, 0 < x → 0 < q x)
    (hstrict : ∀ x y, 0 < x → x < y → q x < q y)
    (hmul : ∀ x y, 0 < x → 0 < y → q (x * y) = q x * q y) :
    ∃ gamma : ℝ, 0 < gamma ∧
      ∀ x, 0 < x → q x = x ^ gamma := by
  let phi : ℝ → ℝ := fun t => Real.log (q (Real.exp t))
  have hphi_add : ∀ s t, phi (s + t) = phi s + phi t := by
    intro s t
    dsimp [phi]
    rw [Real.exp_add, hmul _ _ (Real.exp_pos s) (Real.exp_pos t)]
    rw [Real.log_mul
      (hpositive _ (Real.exp_pos s)).ne'
      (hpositive _ (Real.exp_pos t)).ne']
  have hphi_strict : StrictMono phi := by
    intro s t hst
    apply Real.strictMonoOn_log
      (hpositive _ (Real.exp_pos s))
      (hpositive _ (Real.exp_pos t))
    exact hstrict _ _ (Real.exp_pos s) (Real.exp_lt_exp.mpr hst)
  obtain ⟨gamma, hgamma, hphi⟩ :=
    strictMono_additive_linear phi hphi_add hphi_strict
  refine ⟨gamma, hgamma, ?_⟩
  intro x hx
  have hlog := hphi (Real.log x)
  dsimp [phi] at hlog
  rw [Real.exp_log hx] at hlog
  calc
    q x = Real.exp (Real.log (q x)) :=
      (Real.exp_log (hpositive x hx)).symm
    _ = Real.exp (gamma * Real.log x) := by rw [hlog]
    _ = x ^ gamma := by
      rw [Real.rpow_def_of_pos hx]
      congr 1
      ring

lemma dimensionScalingFactor_pos {n : ℕ}
    (P : DimensionNeutralAssumptions n) (k : Fin n) (lambda : ℝ)
    (hlambda : 0 < lambda) : 0 < P.q k lambda := by
  have hunit := P.positive (unitProfile n) (positive_unitProfile n)
  have hscaled := P.positive (scaleCoordinate (unitProfile n) k lambda)
    (positive_scaleCoordinate _ _ _ (positive_unitProfile n) hlambda)
  have hscale := P.coordinateScaling (unitProfile n) k lambda
    (positive_unitProfile n) hlambda
  rw [hscale] at hscaled
  rcases mul_pos_iff.mp hscaled with hpos | hneg
  · exact hpos.1
  · exact (not_lt_of_ge (le_of_lt hunit) hneg.2).elim

lemma dimensionScalingFactor_strict {n : ℕ}
    (P : DimensionNeutralAssumptions n) (k : Fin n) :
    ∀ x y, 0 < x → x < y → P.q k x < P.q k y := by
  intro x y hx hxy
  have hy : 0 < y := hx.trans hxy
  have hF := P.strictCoordinateMonotonicity (unitProfile n) k x y
    (positive_unitProfile n) hx hxy
  have hsx := P.coordinateScaling (unitProfile n) k x
    (positive_unitProfile n) hx
  have hsy := P.coordinateScaling (unitProfile n) k y
    (positive_unitProfile n) hy
  rw [← scaleCoordinate_unit_value k x, ← scaleCoordinate_unit_value k y] at hF
  rw [hsx, hsy] at hF
  exact (mul_lt_mul_right
    (P.positive (unitProfile n) (positive_unitProfile n))).mp hF

lemma dimensionScalingFactor_mul {n : ℕ}
    (P : DimensionNeutralAssumptions n) (k : Fin n) :
    ∀ x y, 0 < x → 0 < y → P.q k (x * y) = P.q k x * P.q k y := by
  intro x y hx hy
  have hxy : 0 < x * y := mul_pos hx hy
  have hunit := positive_unitProfile n
  have hyScaled := positive_scaleCoordinate (unitProfile n) k y hunit hy
  have hwhole := P.coordinateScaling (unitProfile n) k (x * y) hunit hxy
  have hfirst := P.coordinateScaling (unitProfile n) k y hunit hy
  have hsecond := P.coordinateScaling
    (scaleCoordinate (unitProfile n) k y) k x hyScaled hx
  have heq :
      P.q k (x * y) * P.F (unitProfile n) =
        (P.q k x * P.q k y) * P.F (unitProfile n) := by
    calc
      P.q k (x * y) * P.F (unitProfile n) =
          P.F (scaleCoordinate (unitProfile n) k (x * y)) := hwhole.symm
      _ = P.F (scaleCoordinate (scaleCoordinate (unitProfile n) k y) k x) := by
        rw [scaleCoordinate_same]
      _ = P.q k x * P.F (scaleCoordinate (unitProfile n) k y) := hsecond
      _ = P.q k x * (P.q k y * P.F (unitProfile n)) := by rw [hfirst]
      _ = (P.q k x * P.q k y) * P.F (unitProfile n) := by ring
  exact (mul_right_cancel₀
    (ne_of_gt (P.positive (unitProfile n) hunit))) heq

theorem dimensionScalingFactor_eq_rpow {n : ℕ}
    (P : DimensionNeutralAssumptions n) (k : Fin n) :
    ∃ gamma : ℝ, 0 < gamma ∧
      ∀ x, 0 < x → P.q k x = x ^ gamma :=
  strictMono_multiplicative_power (P.q k)
    (dimensionScalingFactor_pos P k)
    (dimensionScalingFactor_strict P k)
    (dimensionScalingFactor_mul P k)

lemma dimension_factorization_on_finset {n : ℕ}
    (P : DimensionNeutralAssumptions n) (x : Fin n → ℝ)
    (hx : PositiveOrthant x) (s : Finset (Fin n)) :
    P.F (coordinatesOn s x) =
      P.F (unitProfile n) * ∏ k ∈ s, P.q k (x k) := by
  classical
  induction s using Finset.induction_on with
  | empty =>
      have hempty : coordinatesOn (∅ : Finset (Fin n)) x = unitProfile n := by
        funext k
        simp [coordinatesOn, unitProfile]
      simp [hempty]
  | @insert k s hk ih =>
      have hspos := positive_coordinatesOn s x hx
      have hscale := P.coordinateScaling (coordinatesOn s x) k (x k)
        hspos (hx k)
      rw [scale_coordinatesOn_insert s x k hk] at hscale
      rw [hscale, ih]
      simp [Finset.prod_insert hk]
      ring

lemma dimension_factorization {n : ℕ}
    (P : DimensionNeutralAssumptions n) (x : Fin n → ℝ)
    (hx : PositiveOrthant x) :
    P.F x = P.F (unitProfile n) * ∏ k, P.q k (x k) := by
  have huniv : coordinatesOn (Finset.univ : Finset (Fin n)) x = x := by
    funext k
    simp [coordinatesOn]
  simpa [huniv] using
    dimension_factorization_on_finset P x hx Finset.univ

lemma product_singleCoordinate {n : ℕ} (k : Fin n) (value : ℝ)
    (gamma : Fin n → ℝ) :
    (∏ j, (replaceCoordinate (unitProfile n) k value j) ^ gamma j) =
      value ^ gamma k := by
  classical
  rw [Finset.prod_eq_single k]
  · simp [replaceCoordinate]
  · intro j _ hj
    simp [replaceCoordinate, Function.update_of_ne hj, unitProfile]
  · simp

/-- Existence of the manuscript's finite-dimensional product representation. -/
theorem dimensionNeutralRepresentation_exists {n : ℕ}
    (P : DimensionNeutralAssumptions n) :
    ∃ C gamma, HasProductRepresentation P.F C gamma := by
  choose gamma hgamma hq using fun k => dimensionScalingFactor_eq_rpow P k
  refine ⟨P.F (unitProfile n), gamma,
    P.positive (unitProfile n) (positive_unitProfile n), hgamma, ?_⟩
  intro x hx
  rw [dimension_factorization P x hx]
  congr 1
  apply Finset.prod_congr rfl
  intro k _
  exact hq k (x k) (hx k)

/-- The constants and all coordinate exponents are unique. -/
theorem dimensionNeutralRepresentation_unique {n : ℕ}
    (P : DimensionNeutralAssumptions n) :
    ∃! pair : ℝ × (Fin n → ℝ),
      HasProductRepresentation P.F pair.1 pair.2 := by
  obtain ⟨C, gamma, hrepresentation⟩ :=
    dimensionNeutralRepresentation_exists P
  refine ⟨(C, gamma), hrepresentation, ?_⟩
  intro pair hpair
  rcases pair with ⟨C', gamma'⟩
  have hC : C' = C := by
    have hleft := hpair.2.2 (unitProfile n) (positive_unitProfile n)
    have hright := hrepresentation.2.2
      (unitProfile n) (positive_unitProfile n)
    simp [unitProfile] at hleft hright
    linarith
  have hgamma : gamma' = gamma := by
    funext k
    let probe := replaceCoordinate (unitProfile n) k (Real.exp 1)
    have hprobe : PositiveOrthant probe := by
      intro j
      by_cases hj : j = k
      · subst j
        simp [probe, replaceCoordinate, Real.exp_pos]
      · simp [probe, replaceCoordinate, Function.update_of_ne hj, unitProfile]
    have hleft := hpair.2.2 probe hprobe
    have hright := hrepresentation.2.2 probe hprobe
    rw [product_singleCoordinate k (Real.exp 1) gamma'] at hleft
    rw [product_singleCoordinate k (Real.exp 1) gamma] at hright
    rw [hC] at hleft
    have hCpos : 0 < C := hrepresentation.1
    have hpowers : (Real.exp 1) ^ gamma' k = (Real.exp 1) ^ gamma k := by
      nlinarith
    rw [Real.rpow_def_of_pos (Real.exp_pos 1),
      Real.rpow_def_of_pos (Real.exp_pos 1)] at hpowers
    simp only [Real.log_exp, one_mul] at hpowers
    exact Real.exp_injective hpowers
  simp [hC, hgamma]

/-- The current three-axis assumptions inherit the dimension-neutral theorem. -/
def ScalarAggregatorAssumptions.toDimensionNeutral {n : ℕ}
    (P : ScalarAggregatorAssumptions n) : DimensionNeutralAssumptions n where
  F := P.F
  q := P.h
  positive := P.positive
  strictCoordinateMonotonicity := P.strictCoordinateMonotonicity
  coordinateScaling := P.coordinateScaling

theorem scalarAggregatorRepresentation_unique {n : ℕ}
    (P : ScalarAggregatorAssumptions n) :
    ∃! pair : ℝ × (Fin n → ℝ),
      HasProductRepresentation P.F pair.1 pair.2 :=
  dimensionNeutralRepresentation_unique P.toDimensionNeutral

end

end InfluenceCapacity.CurrentPaper
