/-
  Project-owned semantic mutation tests for the current paper contracts.

  Each block changes a sign, direction, endpoint, or carrier and requires Lean
  to reject direct reuse of the genuine publication root.
-/

import InfluenceCapacity.CurrentPaper.Contracts

namespace InfluenceCapacity.CurrentPaper.SemanticMutationAudit

open InfluenceCapacity.CurrentPaper

/-- Mutation 1: replace positive representation exponents by negative ones. -/
example (P : ScalarAggregatorAssumptions 3) : True := by
  have hRoot := Contracts.cobbDouglasCharacterizationContract P
  fail_if_success
    have _hMutated : ∃! pair : ℝ × (Fin 3 → ℝ),
        0 < pair.1 ∧ (∀ k, pair.2 k < 0) ∧
          ∀ x, PositiveOrthant x →
            P.F x = pair.1 * ∏ k, (x k) ^ (pair.2 k) := by
      exact hRoot
  trivial

/-- Mutation 2: replace boundary annihilation by a unit boundary value. -/
example (K pi mu nu : ℝ) (gamma : Exponents) : True := by
  have hRoot := Contracts.boundaryAnnihilationContract K pi mu nu gamma
  fail_if_success
    have _hMutated : cobbDouglas K gamma 0 mu nu = 1 := by
      exact hRoot.1
  trivial

/-- Mutation 3: reverse compensating-path divergence from `atTop` to `atBot`. -/
example (target K mu0 a b c : ℝ)
    (hTarget : 0 < target) (hK : 0 < K) (hmu : 0 < mu0)
    (ha : 0 < a) (hc : 0 < c) : True := by
  have hRoot := Contracts.boundaryDivergenceContract
    target K mu0 a b c hTarget hK hmu ha hc
  fail_if_success
    have _hMutated : Filter.Tendsto
        (requiredProduction target K mu0 a b c)
        (nhdsWithin 0 (Set.Ioi 0)) Filter.atBot := by
      exact hRoot
  trivial

/-- Mutation 4: reverse the finite-share saturation correction. -/
example (r Y z : ℝ) (hY : 0 < Y) : True := by
  have hRoot := Contracts.finiteShareElasticityContract r Y z hY
  fail_if_success
    have _hMutated : HasDerivAt (logTullockShare r Y)
        (r * (1 + tullockShareLogInput r Y z)) z := by
      exact hRoot
  trivial

/-- Mutation 5: reverse the nonnegative small-share log error. -/
example (leading P sPI sMU sNU eta : ℝ)
    (hleading : 0 < leading)
    (hP : P = leading * (1 - sPI) * (1 - sMU) * (1 - sNU))
    (heta0 : 0 ≤ eta) (heta1 : eta < 1)
    (hPI0 : 0 ≤ sPI) (hPI : sPI ≤ eta)
    (hMU0 : 0 ≤ sMU) (hMU : sMU ≤ eta)
    (hNU0 : 0 ≤ sNU) (hNU : sNU ≤ eta) : True := by
  have hRoot := Contracts.smallShareApproximationContract
    leading P sPI sMU sNU eta hleading hP heta0 heta1
      hPI0 hPI hMU0 hMU hNU0 hNU
  fail_if_success
    have _hMutated : Real.log leading - Real.log P ≤ 0 := by
      exact hRoot.1
  trivial

/-- Mutation 6: reverse the sign of aggregate diagonal decay. -/
example (K pi0 mu0 nu0 dPI dMU dNU t : ℝ) (gamma : Exponents)
    (hpi : 0 < pi0) (hmu : 0 < mu0) (hnu : 0 < nu0) : True := by
  have hRoot := Contracts.aggregatePathContract
    K pi0 mu0 nu0 dPI dMU dNU t gamma hpi hmu hnu
  fail_if_success
    have _hMutated :
        cobbDouglas K gamma
            (axisPath pi0 dPI t) (axisPath mu0 dMU t) (axisPath nu0 dNU t) =
          cobbDouglas K gamma pi0 mu0 nu0 *
            Real.exp ((gamma.a * dPI + gamma.b * dMU + gamma.c * dNU) * t) := by
      exact hRoot
  trivial

/-- Mutation 7: replace the exact hitting endpoint by twice the threshold. -/
example (x0 threshold delta : ℝ)
    (hx0 : 0 < x0) (hthreshold : 0 < threshold) (hdelta : 0 < delta) : True := by
  have hRoot := Contracts.hittingTimeFormulaContract
    x0 threshold delta hx0 hthreshold hdelta
  fail_if_success
    have _hMutated :
        axisPath x0 delta (hittingTime x0 threshold delta) = 2 * threshold := by
      exact hRoot
  trivial

/-- Mutation 8: reverse the threshold sensitivity sign. -/
example (x0 threshold delta : ℝ)
    (hx0 : 0 < x0) (hthreshold : 0 < threshold) (hdelta : 0 < delta) : True := by
  have hRoot := Contracts.hittingTimeSensitivityContract
    x0 threshold delta hx0 hthreshold hdelta
  fail_if_success
    have _hMutated : HasDerivAt (fun level => hittingTime x0 level delta)
        (1 / (delta * threshold)) threshold := by
      exact hRoot.2.1
  trivial

/-- Mutation 9: reverse the transversal derivative at a diagonal crossing. -/
example (D : Fin 3 → ℝ) (A : Matrix3) (x0 threshold : Fin 3 → ℝ)
    (k : Fin 3) (hx0 : 0 < x0 k) (hthreshold : 0 < threshold k)
    (hD : 0 < D k) : True := by
  have hRoot := trajectoryTimeDerivative_at_diagonalCrossing
    D A x0 threshold k hx0 hthreshold hD
  fail_if_success
    have _hMutated : trajectoryTimeDerivative D A x0 k
        (hittingTime (x0 k) (threshold k) (D k)) 0 =
      D k * threshold k := by
      exact hRoot
  trivial

end InfluenceCapacity.CurrentPaper.SemanticMutationAudit
