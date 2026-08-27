import InfluenceCapacity.CurrentPaper.Dynamics
import Mathlib.Analysis.Matrix
import Mathlib.Analysis.Normed.Algebra.MatrixExponential
import Mathlib.Analysis.SpecialFunctions.Exponential
import Mathlib.Analysis.Calculus.MeanValue

/-!
# Small-coupling crossing stability

The carrier is the literal manuscript trajectory
`exp ((-D + epsilon A) t) x0`.  This file first proves its exact baseline,
continuity, and time-derivative identities before applying root stability.
-/

namespace InfluenceCapacity.CurrentPaper

noncomputable section

open Matrix

abbrev Matrix3 := Matrix (Fin 3) (Fin 3) ℝ

local instance : NormedRing Matrix3 := Matrix.linftyOpNormedRing
local instance : NormedAlgebra ℝ Matrix3 := Matrix.linftyOpNormedAlgebra

def coupledGenerator (D : Fin 3 → ℝ) (A : Matrix3) (epsilon : ℝ) : Matrix3 :=
  -Matrix.diagonal D + epsilon • A

def matrixTrajectory
    (D : Fin 3 → ℝ) (A : Matrix3) (x0 : Fin 3 → ℝ)
    (t epsilon : ℝ) : Fin 3 → ℝ :=
  (NormedSpace.exp ℝ (t • coupledGenerator D A epsilon)).mulVec x0

def thresholdResidual
    (D : Fin 3 → ℝ) (A : Matrix3) (x0 threshold : Fin 3 → ℝ)
    (k : Fin 3) (t epsilon : ℝ) : ℝ :=
  matrixTrajectory D A x0 t epsilon k - threshold k

def trajectoryTimeDerivative
    (D : Fin 3 → ℝ) (A : Matrix3) (x0 : Fin 3 → ℝ)
    (k : Fin 3) (t epsilon : ℝ) : ℝ :=
  ((NormedSpace.exp ℝ (t • coupledGenerator D A epsilon) *
      coupledGenerator D A epsilon).mulVec x0) k

lemma coupledGenerator_zero (D : Fin 3 → ℝ) (A : Matrix3) :
    coupledGenerator D A 0 = Matrix.diagonal fun k => -D k := by
  ext i j
  by_cases hij : i = j
  · subst j
    simp [coupledGenerator]
  · simp [coupledGenerator, Matrix.diagonal, hij]

lemma smul_neg_diagonal (D : Fin 3 → ℝ) (t : ℝ) :
    t • (Matrix.diagonal fun k => -D k : Matrix3) =
      Matrix.diagonal fun k => -(D k * t) := by
  ext i j
  by_cases hij : i = j
  · subst j
    simp [Matrix.diagonal]
    ring
  · simp [Matrix.diagonal, hij]

/-- At zero coupling, the literal matrix exponential is exactly the manuscript
coordinate path. -/
theorem matrixTrajectory_zero
    (D : Fin 3 → ℝ) (A : Matrix3) (x0 : Fin 3 → ℝ)
    (k : Fin 3) (t : ℝ) :
    matrixTrajectory D A x0 t 0 k = axisPath (x0 k) (D k) t := by
  rw [matrixTrajectory, coupledGenerator_zero, smul_neg_diagonal]
  rw [Matrix.exp_diagonal]
  simp [Matrix.mulVec, axisPath, Real.exp_eq_exp_ℝ]
  ring

def matrixMulVecCoordinateLinear (x0 : Fin 3 → ℝ) (k : Fin 3) :
    Matrix3 →ₗ[ℝ] ℝ where
  toFun M := M.mulVec x0 k
  map_add' M N := by simp [Matrix.add_mulVec]
  map_smul' c M := by simp [Matrix.smul_mulVec_assoc]

def matrixMulVecCoordinateCLM (x0 : Fin 3 → ℝ) (k : Fin 3) :
    Matrix3 →L[ℝ] ℝ :=
  LinearMap.toContinuousLinearMap (matrixMulVecCoordinateLinear x0 k)

/-- Exact time derivative of the coupled matrix-exponential trajectory. -/
theorem thresholdResidual_hasStrictDerivAt_time
    (D : Fin 3 → ℝ) (A : Matrix3) (x0 threshold : Fin 3 → ℝ)
    (k : Fin 3) (t epsilon : ℝ) :
    HasStrictDerivAt
      (fun time => thresholdResidual D A x0 threshold k time epsilon)
      (trajectoryTimeDerivative D A x0 k t epsilon) t := by
  have hexp := hasStrictDerivAt_exp_smul_const
    (coupledGenerator D A epsilon) t
  have hcoordinate :=
    (hasStrictDerivAt_const t (matrixMulVecCoordinateCLM x0 k)).clm_apply hexp
  simpa [thresholdResidual, matrixTrajectory, trajectoryTimeDerivative,
    matrixMulVecCoordinateCLM, matrixMulVecCoordinateLinear] using
      hcoordinate.sub_const (threshold k)

/-- The residual is jointly continuous in time and coupling. -/
theorem continuous_thresholdResidual
    (D : Fin 3 → ℝ) (A : Matrix3) (x0 threshold : Fin 3 → ℝ)
    (k : Fin 3) :
    Continuous fun p : ℝ × ℝ =>
      thresholdResidual D A x0 threshold k p.1 p.2 := by
  have hgenerator : Continuous fun epsilon : ℝ => coupledGenerator D A epsilon := by
    unfold coupledGenerator
    fun_prop
  have hscaled : Continuous fun p : ℝ × ℝ =>
      p.1 • coupledGenerator D A p.2 := by
    exact continuous_fst.smul (hgenerator.comp continuous_snd)
  have hexp : Continuous fun p : ℝ × ℝ =>
      NormedSpace.exp ℝ (p.1 • coupledGenerator D A p.2) :=
    NormedSpace.exp_continuous.comp hscaled
  have hvec : Continuous fun p : ℝ × ℝ =>
      matrixTrajectory D A x0 p.1 p.2 := by
    exact hexp.matrix_mulVec continuous_const
  exact ((continuous_apply k).comp hvec).sub continuous_const

/-- The exact time derivative is jointly continuous in time and coupling. -/
theorem continuous_trajectoryTimeDerivative
    (D : Fin 3 → ℝ) (A : Matrix3) (x0 : Fin 3 → ℝ) (k : Fin 3) :
    Continuous fun p : ℝ × ℝ =>
      trajectoryTimeDerivative D A x0 k p.1 p.2 := by
  have hgenerator : Continuous fun epsilon : ℝ => coupledGenerator D A epsilon := by
    unfold coupledGenerator
    fun_prop
  have hscaled : Continuous fun p : ℝ × ℝ =>
      p.1 • coupledGenerator D A p.2 := by
    exact continuous_fst.smul (hgenerator.comp continuous_snd)
  have hexp : Continuous fun p : ℝ × ℝ =>
      NormedSpace.exp ℝ (p.1 • coupledGenerator D A p.2) :=
    NormedSpace.exp_continuous.comp hscaled
  have hproduct : Continuous fun p : ℝ × ℝ =>
      NormedSpace.exp ℝ (p.1 • coupledGenerator D A p.2) *
        coupledGenerator D A p.2 :=
    hexp.mul (hgenerator.comp continuous_snd)
  have hvec : Continuous fun p : ℝ × ℝ =>
      (NormedSpace.exp ℝ (p.1 • coupledGenerator D A p.2) *
        coupledGenerator D A p.2).mulVec x0 :=
    hproduct.matrix_mulVec continuous_const
  exact (continuous_apply k).comp hvec

/-- At a diagonal crossing the exact time derivative is the stated nonzero
transversality value. -/
theorem trajectoryTimeDerivative_at_diagonalCrossing
    (D : Fin 3 → ℝ) (A : Matrix3) (x0 threshold : Fin 3 → ℝ)
    (k : Fin 3)
    (hx0 : 0 < x0 k) (hthreshold : 0 < threshold k) (hD : 0 < D k) :
    trajectoryTimeDerivative D A x0 k
        (hittingTime (x0 k) (threshold k) (D k)) 0 =
      -(D k) * threshold k := by
  have hmatrix := thresholdResidual_hasStrictDerivAt_time
    D A x0 threshold k (hittingTime (x0 k) (threshold k) (D k)) 0
  have hscalar : HasStrictDerivAt
      (fun t => axisPath (x0 k) (D k) t - threshold k)
      (-(D k) * threshold k)
      (hittingTime (x0 k) (threshold k) (D k)) := by
    have hpath : HasStrictDerivAt (axisPath (x0 k) (D k))
        (-(D k) * threshold k)
        (hittingTime (x0 k) (threshold k) (D k)) := by
      have hexp := (Real.hasStrictDerivAt_exp
        (-(D k) * hittingTime (x0 k) (threshold k) (D k))).comp
          (hittingTime (x0 k) (threshold k) (D k))
          ((hasStrictDerivAt_id _).const_mul (-(D k)))
      have hmul := hexp.const_mul (x0 k)
      have hhit := axisPath_at_hittingTime
        (x0 k) (threshold k) (D k) hx0 hthreshold hD
      have hderivEq :
          x0 k * (Real.exp (-(D k) *
              hittingTime (x0 k) (threshold k) (D k)) * (-(D k) * 1)) =
            -(D k) * threshold k := by
        unfold axisPath at hhit
        calc
          x0 k * (Real.exp (-(D k) *
              hittingTime (x0 k) (threshold k) (D k)) * (-(D k) * 1)) =
              -(D k) *
                (x0 k * Real.exp (-(D k) *
                  hittingTime (x0 k) (threshold k) (D k))) := by ring
          _ = -(D k) * threshold k := by rw [hhit]
      convert hmul using 1
      · exact hderivEq.symm
    exact hpath.sub_const (threshold k)
  have heq :
      (fun t => thresholdResidual D A x0 threshold k t 0) =
        fun t => axisPath (x0 k) (D k) t - threshold k := by
    funext t
    simp [thresholdResidual, matrixTrajectory_zero]
  rw [heq] at hmatrix
  exact hmatrix.hasDerivAt.unique hscalar.hasDerivAt

def IsLocalTransversalCrossing
    (D : Fin 3 → ℝ) (A : Matrix3) (x0 threshold : Fin 3 → ℝ)
    (k : Fin 3) (baseTime localRadius epsilon time : ℝ) : Prop :=
  time ∈ Set.Icc (baseTime - localRadius) (baseTime + localRadius) ∧
    thresholdResidual D A x0 threshold k time epsilon = 0 ∧
    trajectoryTimeDerivative D A x0 k time epsilon < 0

theorem continuousAt_thresholdResidual_epsilon
    (D : Fin 3 → ℝ) (A : Matrix3) (x0 threshold : Fin 3 → ℝ)
    (k : Fin 3) (time : ℝ) :
    ContinuousAt
      (fun epsilon => thresholdResidual D A x0 threshold k time epsilon) 0 := by
  have hpair : ContinuousAt (fun epsilon : ℝ => (time, epsilon)) 0 :=
    ContinuousAt.prod
      (continuousAt_const : ContinuousAt (fun _ : ℝ => time) 0)
      (continuousAt_id : ContinuousAt (fun epsilon : ℝ => epsilon) 0)
  have h := (continuous_thresholdResidual D A x0 threshold k).continuousAt.comp hpair
  simpa using h

theorem continuous_thresholdResidual_time
    (D : Fin 3 → ℝ) (A : Matrix3) (x0 threshold : Fin 3 → ℝ)
    (k : Fin 3) (epsilon : ℝ) :
    Continuous fun time => thresholdResidual D A x0 threshold k time epsilon := by
  have hpair : Continuous (fun time : ℝ => (time, epsilon)) :=
    Continuous.prod_mk continuous_id continuous_const
  have h := (continuous_thresholdResidual D A x0 threshold k).comp hpair
  simpa using h

set_option maxHeartbeats 1200000 in
/-- A transversal diagonal crossing persists as a unique transversal crossing
in an arbitrarily small requested neighborhood.  Both neighborhood and
coupling radii are produced by the exact matrix-exponential trajectory. -/
theorem matrixTrajectory_localCrossing_stable
    (D : Fin 3 → ℝ) (A : Matrix3) (x0 threshold : Fin 3 → ℝ)
    (k : Fin 3)
    (hx0 : 0 < x0 k) (hthreshold : 0 < threshold k)
    (hbelow : threshold k < x0 k) (hD : 0 < D k)
    (requestedRadius : ℝ) (hrequested : 0 < requestedRadius) :
    let baseTime := hittingTime (x0 k) (threshold k) (D k)
    0 < baseTime ∧
      ∃ localRadius epsilon0 : ℝ,
        0 < localRadius ∧ localRadius < requestedRadius ∧ 0 < epsilon0 ∧
        ∀ epsilon, |epsilon| < epsilon0 →
          ∃! time : ℝ, IsLocalTransversalCrossing
            D A x0 threshold k baseTime localRadius epsilon time := by
  dsimp
  let baseTime := hittingTime (x0 k) (threshold k) (D k)
  constructor
  · exact hittingTime_pos (x0 k) (threshold k) (D k)
      hthreshold hbelow hD
  have hbaseDeriv :
      trajectoryTimeDerivative D A x0 k baseTime 0 =
        -(D k) * threshold k := by
    exact trajectoryTimeDerivative_at_diagonalCrossing
      D A x0 threshold k hx0 hthreshold hD
  have hbaseDerivNeg :
      trajectoryTimeDerivative D A x0 k baseTime 0 < 0 := by
    rw [hbaseDeriv]
    nlinarith [mul_pos hD hthreshold]
  have hderivativeNeighborhood :
      (fun p : ℝ × ℝ => trajectoryTimeDerivative D A x0 k p.1 p.2) ⁻¹'
          Set.Iio 0 ∈ nhds (baseTime, 0) :=
    (continuous_trajectoryTimeDerivative D A x0 k).continuousAt
      (Iio_mem_nhds hbaseDerivNeg)
  obtain ⟨derivativeRadius, hDerivativeRadius,
      hDerivativeBall⟩ := Metric.mem_nhds_iff.mp hderivativeNeighborhood
  let localRadius := min (requestedRadius / 2) (derivativeRadius / 2)
  have hLocalRadius : 0 < localRadius := by
    dsimp [localRadius]
    positivity
  have hLocalRequested : localRadius < requestedRadius := by
    exact lt_of_le_of_lt (min_le_left _ _)
      (half_lt_self hrequested)
  have hLocalDerivative : localRadius < derivativeRadius := by
    exact lt_of_le_of_lt (min_le_right _ _)
      (half_lt_self hDerivativeRadius)
  let leftTime := baseTime - localRadius
  let rightTime := baseTime + localRadius
  have hLeftBefore : leftTime < baseTime := by
    dsimp [leftTime]
    linarith
  have hBeforeRight : baseTime < rightTime := by
    dsimp [rightTime]
    linarith
  have hBaseCrossing :
      axisPath (x0 k) (D k) baseTime = threshold k := by
    exact axisPath_at_hittingTime (x0 k) (threshold k) (D k)
      hx0 hthreshold hD
  have hLeftPositive :
      0 < thresholdResidual D A x0 threshold k leftTime 0 := by
    rw [thresholdResidual, matrixTrajectory_zero]
    have hanti := axisPath_strictAnti (x0 k) (D k) hx0 hD
    have hstrict := hanti hLeftBefore
    rw [hBaseCrossing] at hstrict
    linarith
  have hRightNegative :
      thresholdResidual D A x0 threshold k rightTime 0 < 0 := by
    rw [thresholdResidual, matrixTrajectory_zero]
    have hanti := axisPath_strictAnti (x0 k) (D k) hx0 hD
    have hstrict := hanti hBeforeRight
    rw [hBaseCrossing] at hstrict
    linarith
  have hLeftContinuous := continuousAt_thresholdResidual_epsilon
    D A x0 threshold k leftTime
  have hRightContinuous := continuousAt_thresholdResidual_epsilon
    D A x0 threshold k rightTime
  have hLeftNeighborhood :
      (fun epsilon => thresholdResidual D A x0 threshold k leftTime epsilon) ⁻¹'
          Set.Ioi 0 ∈ nhds 0 :=
    hLeftContinuous (Ioi_mem_nhds hLeftPositive)
  have hRightNeighborhood :
      (fun epsilon => thresholdResidual D A x0 threshold k rightTime epsilon) ⁻¹'
          Set.Iio 0 ∈ nhds 0 :=
    hRightContinuous (Iio_mem_nhds hRightNegative)
  obtain ⟨leftRadius, hLeftRadius, hLeftBall⟩ :=
    Metric.mem_nhds_iff.mp hLeftNeighborhood
  obtain ⟨rightRadius, hRightRadius, hRightBall⟩ :=
    Metric.mem_nhds_iff.mp hRightNeighborhood
  let epsilon0 := min (derivativeRadius / 2) (min leftRadius rightRadius)
  have hEpsilon : 0 < epsilon0 := by
    dsimp [epsilon0]
    positivity
  refine ⟨localRadius, epsilon0, hLocalRadius, hLocalRequested, hEpsilon, ?_⟩
  intro epsilon hEpsilonBound
  have hEpsilonDerivative : |epsilon| < derivativeRadius := by
    have hle : epsilon0 ≤ derivativeRadius / 2 := min_le_left _ _
    have hhalf : derivativeRadius / 2 < derivativeRadius :=
      half_lt_self hDerivativeRadius
    exact hEpsilonBound.trans_le hle |>.trans hhalf
  have hEpsilonLeft : |epsilon| < leftRadius := by
    have hle : epsilon0 ≤ leftRadius :=
      (min_le_right _ _).trans (min_le_left _ _)
    exact hEpsilonBound.trans_le hle
  have hEpsilonRight : |epsilon| < rightRadius := by
    have hle : epsilon0 ≤ rightRadius :=
      (min_le_right _ _).trans (min_le_right _ _)
    exact hEpsilonBound.trans_le hle
  have hLeftPositiveEpsilon :
      0 < thresholdResidual D A x0 threshold k leftTime epsilon := by
    exact hLeftBall (by
      apply Metric.mem_ball.mpr
      simpa [Real.dist_eq] using hEpsilonLeft)
  have hRightNegativeEpsilon :
      thresholdResidual D A x0 threshold k rightTime epsilon < 0 := by
    exact hRightBall (by
      apply Metric.mem_ball.mpr
      simpa [Real.dist_eq] using hEpsilonRight)
  have hDerivativeNegative :
      ∀ time ∈ Set.Icc leftTime rightTime,
        trajectoryTimeDerivative D A x0 k time epsilon < 0 := by
    intro time htime
    have htimeAbs : |time - baseTime| ≤ localRadius := by
      rw [abs_le]
      dsimp [leftTime, rightTime] at htime
      constructor <;> linarith [htime.1, htime.2]
    have htimeDistance : dist time baseTime < derivativeRadius := by
      rw [Real.dist_eq]
      exact htimeAbs.trans_lt hLocalDerivative
    have hpairDistance : dist (time, epsilon) (baseTime, 0) < derivativeRadius := by
      rw [Prod.dist_eq]
      apply max_lt htimeDistance
      simpa [Real.dist_eq] using hEpsilonDerivative
    have hmem := hDerivativeBall (Metric.mem_ball.mpr hpairDistance)
    change trajectoryTimeDerivative D A x0 k time epsilon < 0 at hmem
    exact hmem
  have hTimeContinuous := continuous_thresholdResidual_time
    D A x0 threshold k epsilon
  have hInterval : leftTime ≤ rightTime := by linarith
  have hZeroBetween :
      (0 : ℝ) ∈ Set.Icc
        (thresholdResidual D A x0 threshold k rightTime epsilon)
        (thresholdResidual D A x0 threshold k leftTime epsilon) := by
    exact ⟨hRightNegativeEpsilon.le, hLeftPositiveEpsilon.le⟩
  obtain ⟨time, htimeInterval, htimeZero⟩ :=
    intermediate_value_Icc' hInterval hTimeContinuous.continuousOn hZeroBetween
  have hStrictAnti : StrictAntiOn
      (fun time => thresholdResidual D A x0 threshold k time epsilon)
      (Set.Icc leftTime rightTime) := by
    apply strictAntiOn_of_hasDerivWithinAt_neg (convex_Icc _ _)
      hTimeContinuous.continuousOn
    · intro time htime
      exact (thresholdResidual_hasStrictDerivAt_time
        D A x0 threshold k time epsilon).hasDerivAt.hasDerivWithinAt
    · intro time htime
      exact hDerivativeNegative time (interior_subset htime)
  have htimeDerivative :
      trajectoryTimeDerivative D A x0 k time epsilon < 0 :=
    hDerivativeNegative time htimeInterval
  refine ⟨time, ?_, ?_⟩
  · exact ⟨htimeInterval, htimeZero, htimeDerivative⟩
  intro other hother
  change IsLocalTransversalCrossing
    D A x0 threshold k baseTime localRadius epsilon other at hother
  apply hStrictAnti.injOn hother.1 htimeInterval
  exact hother.2.1.trans htimeZero.symm

def diagonalBaseTimes
    (D x0 threshold : Fin 3 → ℝ) (k : Fin 3) : ℝ :=
  hittingTime (x0 k) (threshold k) (D k)

def threeTimeSeparation (times : Fin 3 → ℝ) : ℝ :=
  min |times 0 - times 1|
    (min |times 0 - times 2| |times 1 - times 2|)

theorem threeTimeSeparation_pos
    (times : Fin 3 → ℝ)
    (hdistinct : ∀ i j, i ≠ j → times i ≠ times j) :
    0 < threeTimeSeparation times := by
  unfold threeTimeSeparation
  apply lt_min
  · exact abs_pos.mpr (sub_ne_zero.mpr (hdistinct 0 1 (by decide)))
  apply lt_min
  · exact abs_pos.mpr (sub_ne_zero.mpr (hdistinct 0 2 (by decide)))
  · exact abs_pos.mpr (sub_ne_zero.mpr (hdistinct 1 2 (by decide)))

theorem threeTimeSeparation_le_abs
    (times : Fin 3 → ℝ) (i j : Fin 3) (hij : i ≠ j) :
    threeTimeSeparation times ≤ |times i - times j| := by
  fin_cases i
  · fin_cases j
    · contradiction
    · exact min_le_left _ _
    · exact (min_le_right _ _).trans (min_le_left _ _)
  · fin_cases j
    · calc
        threeTimeSeparation times ≤ |times 0 - times 1| := min_le_left _ _
        _ = |times 1 - times 0| := abs_sub_comm _ _
    · contradiction
    · exact (min_le_right _ _).trans (min_le_right _ _)
  · fin_cases j
    · calc
        threeTimeSeparation times ≤ |times 0 - times 2| :=
          (min_le_right _ _).trans (min_le_left _ _)
        _ = |times 2 - times 0| := abs_sub_comm _ _
    · calc
        threeTimeSeparation times ≤ |times 1 - times 2| :=
          (min_le_right _ _).trans (min_le_right _ _)
        _ = |times 2 - times 1| := abs_sub_comm _ _
    · contradiction

def SameStrictOrder (baseline perturbed : Fin 3 → ℝ) : Prop :=
  ∀ i j, baseline i < baseline j → perturbed i < perturbed j

def IsThreeAxisLocalCrossingFamily
    (D : Fin 3 → ℝ) (A : Matrix3) (x0 threshold : Fin 3 → ℝ)
    (epsilon separation : ℝ) (radii times : Fin 3 → ℝ) : Prop :=
  (∀ k, 0 < radii k ∧ radii k < separation / 3 ∧
    IsLocalTransversalCrossing D A x0 threshold k
      (diagonalBaseTimes D x0 threshold k) (radii k) epsilon (times k)) ∧
  SameStrictOrder (diagonalBaseTimes D x0 threshold) times ∧
  ∀ k other,
    IsLocalTransversalCrossing D A x0 threshold k
      (diagonalBaseTimes D x0 threshold k) (radii k) epsilon other →
    other = times k

lemma separatedIntervals_preserve_order
    (baseOne baseTwo radiusOne radiusTwo separation timeOne timeTwo : ℝ)
    (hbase : baseOne < baseTwo)
    (hseparation : separation ≤ |baseOne - baseTwo|)
    (hradiusOne : radiusOne < separation / 3)
    (hradiusTwo : radiusTwo < separation / 3)
    (htimeOne : timeOne ∈ Set.Icc (baseOne - radiusOne) (baseOne + radiusOne))
    (htimeTwo : timeTwo ∈ Set.Icc (baseTwo - radiusTwo) (baseTwo + radiusTwo)) :
    timeOne < timeTwo := by
  rw [abs_of_neg (sub_neg.mpr hbase)] at hseparation
  linarith [htimeOne.2, htimeTwo.1]

set_option maxHeartbeats 1200000 in
/-- The three local roots share one positive coupling radius and retain every
pairwise strict order of the distinct diagonal hitting times. -/
theorem matrixTrajectory_threeAxis_order_stable
    (D : Fin 3 → ℝ) (A : Matrix3) (x0 threshold : Fin 3 → ℝ)
    (hx0 : ∀ k, 0 < x0 k) (hthreshold : ∀ k, 0 < threshold k)
    (hbelow : ∀ k, threshold k < x0 k) (hD : ∀ k, 0 < D k)
    (hdistinct : ∀ i j, i ≠ j →
      diagonalBaseTimes D x0 threshold i ≠
        diagonalBaseTimes D x0 threshold j) :
    let separation := threeTimeSeparation (diagonalBaseTimes D x0 threshold)
    0 < separation ∧
      ∃ epsilon0 : ℝ, 0 < epsilon0 ∧
        ∀ epsilon, |epsilon| < epsilon0 →
          ∃ radii times : Fin 3 → ℝ,
            IsThreeAxisLocalCrossingFamily
              D A x0 threshold epsilon separation radii times := by
  dsimp
  let baseline := diagonalBaseTimes D x0 threshold
  let separation := threeTimeSeparation baseline
  have hSeparation : 0 < separation :=
    threeTimeSeparation_pos baseline hdistinct
  constructor
  · exact hSeparation
  have hRequested : 0 < separation / 3 := by positivity
  have hlocal0 := matrixTrajectory_localCrossing_stable
    D A x0 threshold 0 (hx0 0) (hthreshold 0) (hbelow 0) (hD 0)
      (separation / 3) hRequested
  have hlocal1 := matrixTrajectory_localCrossing_stable
    D A x0 threshold 1 (hx0 1) (hthreshold 1) (hbelow 1) (hD 1)
      (separation / 3) hRequested
  have hlocal2 := matrixTrajectory_localCrossing_stable
    D A x0 threshold 2 (hx0 2) (hthreshold 2) (hbelow 2) (hD 2)
      (separation / 3) hRequested
  rcases hlocal0 with ⟨_, radius0, epsilon0, hradius0,
    hradius0Requested, hepsilon0, hcase0⟩
  rcases hlocal1 with ⟨_, radius1, epsilon1, hradius1,
    hradius1Requested, hepsilon1, hcase1⟩
  rcases hlocal2 with ⟨_, radius2, epsilon2, hradius2,
    hradius2Requested, hepsilon2, hcase2⟩
  let commonEpsilon := min epsilon0 (min epsilon1 epsilon2)
  have hCommonEpsilon : 0 < commonEpsilon := by
    dsimp [commonEpsilon]
    positivity
  refine ⟨commonEpsilon, hCommonEpsilon, ?_⟩
  intro epsilon hepsilon
  have hepsilon0Bound : |epsilon| < epsilon0 :=
    hepsilon.trans_le (min_le_left _ _)
  have hepsilon1Bound : |epsilon| < epsilon1 :=
    hepsilon.trans_le ((min_le_right _ _).trans (min_le_left _ _))
  have hepsilon2Bound : |epsilon| < epsilon2 :=
    hepsilon.trans_le ((min_le_right _ _).trans (min_le_right _ _))
  rcases hcase0 epsilon hepsilon0Bound with ⟨time0, htime0, hunique0⟩
  rcases hcase1 epsilon hepsilon1Bound with ⟨time1, htime1, hunique1⟩
  rcases hcase2 epsilon hepsilon2Bound with ⟨time2, htime2, hunique2⟩
  let radii : Fin 3 → ℝ := ![radius0, radius1, radius2]
  let times : Fin 3 → ℝ := ![time0, time1, time2]
  have hfamily : ∀ k, 0 < radii k ∧ radii k < separation / 3 ∧
      IsLocalTransversalCrossing D A x0 threshold k
        (diagonalBaseTimes D x0 threshold k) (radii k) epsilon (times k) := by
    intro k
    fin_cases k
    · exact ⟨hradius0, hradius0Requested, htime0⟩
    · exact ⟨hradius1, hradius1Requested, htime1⟩
    · exact ⟨hradius2, hradius2Requested, htime2⟩
  refine ⟨radii, times, hfamily, ?_, ?_⟩
  · intro i j hij
    have hne : i ≠ j := by
      intro heq
      subst j
      exact (lt_irrefl _ hij)
    have hsep := threeTimeSeparation_le_abs baseline i j hne
    apply separatedIntervals_preserve_order
      (diagonalBaseTimes D x0 threshold i)
      (diagonalBaseTimes D x0 threshold j)
      (radii i) (radii j) separation (times i) (times j)
      hij
    · simpa [baseline, separation] using hsep
    · exact (hfamily i).2.1
    · exact (hfamily j).2.1
    · exact (hfamily i).2.2.1
    · exact (hfamily j).2.2.1
  · intro k other hother
    fin_cases k
    · exact hunique0 other hother
    · exact hunique1 other hother
    · exact hunique2 other hother

end

end InfluenceCapacity.CurrentPaper
