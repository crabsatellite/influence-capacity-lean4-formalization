import InfluenceCapacity.CurrentPaper.AnalyticCore
import InfluenceCapacity.CurrentPaper.Representation
import InfluenceCapacity.CurrentPaper.Dynamics
import InfluenceCapacity.CurrentPaper.Diagnostics
import InfluenceCapacity.CurrentPaper.Perturbation

/-!
# Exact theorem-contract declaration surface

These wrappers give every currently formalized manuscript claim one unique
declaration.  They introduce no project axiom.
-/

namespace InfluenceCapacity.CurrentPaper.Contracts

open InfluenceCapacity.CurrentPaper

noncomputable section

theorem protocolDefinitionContract (P : MeasurementProtocol) :
    Nonempty P.Population →
    P.horizon = P.horizon ∧
    P.PIObservables = P.PIObservables ∧
    P.MUObservables = P.MUObservables ∧
    P.NUObservables = P.NUObservables ∧
    P.piMeasure = P.piMeasure ∧
    P.muMeasure = P.muMeasure ∧
    P.nuMeasure = P.nuMeasure ∧
    P.ExternalOutcome = P.ExternalOutcome ∧
    P.Window = P.Window :=
  measurementProtocol_fields_exact P

theorem continuityAssumptionContract (n : ℕ)
    (P : ScalarAggregatorAssumptions n) : ContinuousOn P.F {x | PositiveOrthant x} :=
  P.continuous

theorem strictMonotonicityAssumptionContract (n : ℕ)
    (P : ScalarAggregatorAssumptions n) :
    ∀ (x : Fin n → ℝ) (k : Fin n) (u v : ℝ),
      PositiveOrthant x → 0 < u → u < v →
      P.F (replaceCoordinate x k u) < P.F (replaceCoordinate x k v) :=
  P.strictCoordinateMonotonicity

theorem coordinateScalingAssumptionContract (n : ℕ)
    (P : ScalarAggregatorAssumptions n) :
    ∀ (x : Fin n → ℝ) (k : Fin n) (lambda : ℝ),
      PositiveOrthant x → 0 < lambda →
      P.F (scaleCoordinate x k lambda) = P.h k lambda * P.F x :=
  P.coordinateScaling

/-- Theorem 6: exact existence and uniqueness on the three-axis carrier. -/
theorem cobbDouglasCharacterizationContract
    (P : ScalarAggregatorAssumptions 3) :
    ∃! pair : ℝ × (Fin 3 → ℝ),
      HasProductRepresentation P.F pair.1 pair.2 :=
  scalarAggregatorRepresentation_unique P

/-- Proposition 7: the same characterization holds for every finite positive
dimension without assuming continuity separately. -/
theorem dimensionNeutralRepresentationContract
    (n : ℕ) (_hn : 1 ≤ n) (P : DimensionNeutralAssumptions n) :
    ∃! pair : ℝ × (Fin n → ℝ),
      HasProductRepresentation P.F pair.1 pair.2 :=
  dimensionNeutralRepresentation_unique P

theorem relaxationDiagnosticsContract : RelaxationDiagnosticsClaim :=
  relaxationDiagnosticsClaim_proved

theorem boundaryAnnihilationContract (K pi mu nu : ℝ) (γ : Exponents) :
    cobbDouglas K γ 0 mu nu = 0 ∧
    cobbDouglas K γ pi 0 nu = 0 ∧
    cobbDouglas K γ pi mu 0 = 0 := by
  exact ⟨cobbDouglas_zero_pi K mu nu γ,
    cobbDouglas_zero_mu K pi nu γ,
    cobbDouglas_zero_nu K pi mu γ⟩

theorem boundaryDivergenceContract
    (target K mu0 a b c : ℝ)
    (hTarget : 0 < target) (hK : 0 < K) (hmu : 0 < mu0)
    (ha : 0 < a) (hc : 0 < c) :
    Filter.Tendsto
      (requiredProduction target K mu0 a b c)
      (nhdsWithin 0 (Set.Ioi 0)) Filter.atTop :=
  requiredProduction_tendsto_atTop target K mu0 a b c
    hTarget hK hmu ha hc

theorem finiteShareElasticityContract
    (r Y z : ℝ) (hY : 0 < Y) :
    HasDerivAt (logTullockShare r Y)
      (r * (1 - tullockShareLogInput r Y z)) z :=
  logTullockShare_hasDerivAt r Y z hY

theorem tullockMechanismFactorizationContract
    (x r Y : Fin 3 → ℝ)
    (hx : ∀ k, 0 < x k) (hY : ∀ k, 0 < Y k) :
    threeContestProduct x r Y =
      threeContestLeadingProduct x r Y *
        ∏ k, (1 - tullockShare (x k) (r k) (Y k)) :=
  threeContestProduct_factorization x r Y hx hY

theorem finiteShareElasticityLimitContract (r : ℝ) :
    Filter.Tendsto (fun s : ℝ => r * (1 - s)) (nhds 0) (nhds r) :=
  finiteShareElasticity_tendsto_nominal r

theorem dependenceElasticityContract
    (dependence serialProduct : ℝ → ℝ) (z dDependence dSerial : ℝ)
    (hDependence : HasDerivAt (fun w => Real.log (dependence w)) dDependence z)
    (hSerial : HasDerivAt (fun w => Real.log (serialProduct w)) dSerial z) :
    HasDerivAt (dependentLogProduct dependence serialProduct)
      (dSerial + dDependence) z :=
  dependentLogProduct_hasDerivAt dependence serialProduct z
    dDependence dSerial hDependence hSerial

theorem smallShareApproximationContract
    (leading P sPI sMU sNU eta : ℝ)
    (hleading : 0 < leading)
    (hP : P = leading * (1 - sPI) * (1 - sMU) * (1 - sNU))
    (heta0 : 0 ≤ eta) (heta1 : eta < 1)
    (hPI0 : 0 ≤ sPI) (hPI : sPI ≤ eta)
    (hMU0 : 0 ≤ sMU) (hMU : sMU ≤ eta)
    (hNU0 : 0 ≤ sNU) (hNU : sNU ≤ eta) :
    0 ≤ Real.log leading - Real.log P ∧
      Real.log leading - Real.log P ≤ 3 * eta / (1 - eta) :=
  uniformSmallShareLogError leading P sPI sMU sNU eta hleading hP
    heta0 heta1 hPI0 hPI hMU0 hMU hNU0 hNU

theorem aggregatePathContract
    (K pi0 mu0 nu0 dPI dMU dNU t : ℝ) (γ : Exponents)
    (hpi : 0 < pi0) (hmu : 0 < mu0) (hnu : 0 < nu0) :
    cobbDouglas K γ
        (axisPath pi0 dPI t) (axisPath mu0 dMU t) (axisPath nu0 dNU t) =
      cobbDouglas K γ pi0 mu0 nu0 *
        Real.exp (-(γ.a * dPI + γ.b * dMU + γ.c * dNU) * t) :=
  cobbDouglas_diagonal K pi0 mu0 nu0 dPI dMU dNU t γ hpi hmu hnu

theorem aggregateThresholdTimeContract
    (K pi0 mu0 nu0 dPI dMU dNU threshold : ℝ) (γ : Exponents)
    (hK : 0 < K) (hpi : 0 < pi0) (hmu : 0 < mu0) (hnu : 0 < nu0)
    (hdPI : 0 < dPI) (hdMU : 0 < dMU) (hdNU : 0 < dNU)
    (hthreshold : 0 < threshold)
    (hbelow : threshold < cobbDouglas K γ pi0 mu0 nu0) :
    let rate := γ.a * dPI + γ.b * dMU + γ.c * dNU
    let time := Real.log (cobbDouglas K γ pi0 mu0 nu0 / threshold) / rate
    0 < time ∧
      cobbDouglas K γ
          (axisPath pi0 dPI time)
          (axisPath mu0 dMU time)
          (axisPath nu0 dNU time) = threshold :=
  aggregatePath_at_threshold K pi0 mu0 nu0 dPI dMU dNU threshold γ
    hK hpi hmu hnu hdPI hdMU hdNU hthreshold hbelow

theorem coupledDynamicsDefinitionContract
    (D : Fin 3 → ℝ) (A : Matrix3) (x0 : Fin 3 → ℝ) (t epsilon : ℝ) :
    coupledGenerator D A epsilon = -Matrix.diagonal D + epsilon • A ∧
      matrixTrajectory D A x0 t epsilon =
        (NormedSpace.exp ℝ (t • (-Matrix.diagonal D + epsilon • A))).mulVec x0 := by
  exact ⟨rfl, rfl⟩

theorem hittingTimeFormulaContract
    (x0 threshold delta : ℝ)
    (hx0 : 0 < x0) (hthreshold : 0 < threshold) (hdelta : 0 < delta) :
    axisPath x0 delta (hittingTime x0 threshold delta) = threshold :=
  axisPath_at_hittingTime x0 threshold delta hx0 hthreshold hdelta

theorem diagonalCrossingUniquenessContract
    (x0 threshold delta : ℝ)
    (hx0 : 0 < x0) (hthreshold : 0 < threshold)
    (hbelow : threshold < x0) (hdelta : 0 < delta) :
    0 < hittingTime x0 threshold delta ∧
      axisPath x0 delta (hittingTime x0 threshold delta) = threshold ∧
      ∀ t, 0 ≤ t → axisPath x0 delta t = threshold →
        t = hittingTime x0 threshold delta :=
  axisPath_crossesExactlyOnce x0 threshold delta
    hx0 hthreshold hbelow hdelta

theorem diagonalCrossingOrderContract
    (x01 threshold1 delta1 x02 threshold2 delta2 : ℝ) :
    hittingTime x01 threshold1 delta1 <
        hittingTime x02 threshold2 delta2 ↔
      Real.log (x01 / threshold1) / delta1 <
        Real.log (x02 / threshold2) / delta2 := by
  simp only [hittingTime]

theorem diagonalHittingTimesContract
    (x01 threshold1 delta1 x02 threshold2 delta2 : ℝ)
    (hx01 : 0 < x01) (ht1 : 0 < threshold1)
    (hb1 : threshold1 < x01) (hd1 : 0 < delta1)
    (hx02 : 0 < x02) (ht2 : 0 < threshold2)
    (hb2 : threshold2 < x02) (hd2 : 0 < delta2) :
    let time1 := hittingTime x01 threshold1 delta1
    let time2 := hittingTime x02 threshold2 delta2
    (0 < time1 ∧ axisPath x01 delta1 time1 = threshold1 ∧
      ∀ t, 0 ≤ t → axisPath x01 delta1 t = threshold1 → t = time1) ∧
    (0 < time2 ∧ axisPath x02 delta2 time2 = threshold2 ∧
      ∀ t, 0 ≤ t → axisPath x02 delta2 t = threshold2 → t = time2) ∧
    (time1 < time2 ↔
      Real.log (x01 / threshold1) / delta1 <
        Real.log (x02 / threshold2) / delta2) :=
  diagonalCrossingOrder_iff x01 threshold1 delta1 x02 threshold2 delta2
    hx01 ht1 hb1 hd1 hx02 ht2 hb2 hd2

theorem hittingTimeSensitivityContract
    (x0 threshold delta : ℝ)
    (hx0 : 0 < x0) (hthreshold : 0 < threshold) (hdelta : 0 < delta) :
    HasDerivAt (fun x => hittingTime x threshold delta)
        (1 / (delta * x0)) x0 ∧
      HasDerivAt (fun level => hittingTime x0 level delta)
        (-(1 / (delta * threshold))) threshold ∧
      HasDerivAt (fun rate => hittingTime x0 threshold rate)
        (-(hittingTime x0 threshold delta / delta)) delta := by
  exact ⟨hittingTime_hasDerivAt_initial x0 threshold delta hx0 hthreshold hdelta,
    hittingTime_hasDerivAt_threshold x0 threshold delta hx0 hthreshold hdelta,
    hittingTime_hasDerivAt_decay x0 threshold delta hx0 hthreshold hdelta⟩

theorem smallCouplingOrderPreservationContract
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
              D A x0 threshold epsilon separation radii times :=
  matrixTrajectory_threeAxis_order_stable
    D A x0 threshold hx0 hthreshold hbelow hD hdistinct

theorem dynamicRegimeDefinitionContract (R : DynamicRegime) :
    R.D = R.D ∧ R.A = R.A ∧ R.x0 = R.x0 ∧
      R.threshold = R.threshold ∧ R.b = R.b ∧ R.horizon = R.horizon :=
  dynamicRegime_fields_exact R

theorem lockedDynamicRegimeDefinitionContract (R : LockedDynamicRegime) :
    R.toDynamicRegime.D = R.toDynamicRegime.D ∧
      R.toDynamicRegime.A = R.toDynamicRegime.A ∧
      R.toDynamicRegime.x0 = R.toDynamicRegime.x0 ∧
      R.toDynamicRegime.threshold = R.toDynamicRegime.threshold ∧
      R.toDynamicRegime.b = R.toDynamicRegime.b ∧
      R.toDynamicRegime.horizon = R.toDynamicRegime.horizon ∧
      R.lockedWithoutRealizedOrder := by
  exact ⟨rfl, rfl, rfl, rfl, rfl, rfl, R.lockWitness⟩

end

end InfluenceCapacity.CurrentPaper.Contracts
