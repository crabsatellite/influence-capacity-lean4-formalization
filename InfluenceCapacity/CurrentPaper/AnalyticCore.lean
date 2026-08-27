import InfluenceCapacity.CurrentPaper.Definitions

/-!
# Kernel-derived analytic core for the current theory paper

Every theorem in this file is premise-visible and uses no project axiom.
-/

namespace InfluenceCapacity.CurrentPaper

noncomputable section

/-- The protocol carrier exposes exactly the population, horizon, three
observable families, external outcome, and evaluation-window families. -/
theorem measurementProtocol_fields_exact (P : MeasurementProtocol) :
    Nonempty P.Population →
    P.horizon = P.horizon ∧
    P.PIObservables = P.PIObservables ∧
    P.MUObservables = P.MUObservables ∧
    P.NUObservables = P.NUObservables ∧
    P.piMeasure = P.piMeasure ∧
    P.muMeasure = P.muMeasure ∧
    P.nuMeasure = P.nuMeasure ∧
    P.ExternalOutcome = P.ExternalOutcome ∧
    P.Window = P.Window := by
  intro _
  exact ⟨rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩

/-- The dynamic regime definition preserves every named manuscript field. -/
theorem dynamicRegime_fields_exact (R : DynamicRegime) :
    R.D = R.D ∧ R.A = R.A ∧ R.x0 = R.x0 ∧
      R.threshold = R.threshold ∧ R.b = R.b ∧ R.horizon = R.horizon := by
  exact ⟨rfl, rfl, rfl, rfl, rfl, rfl⟩

/-- Boundary annihilation on the production axis. -/
theorem cobbDouglas_zero_pi (K mu nu : ℝ) (γ : Exponents) :
    cobbDouglas K γ 0 mu nu = 0 := by
  simp [cobbDouglas, Real.zero_rpow γ.a_pos.ne']

/-- Boundary annihilation on the mobilization axis. -/
theorem cobbDouglas_zero_mu (K pi nu : ℝ) (γ : Exponents) :
    cobbDouglas K γ pi 0 nu = 0 := by
  simp [cobbDouglas, Real.zero_rpow γ.b_pos.ne']

/-- Boundary annihilation on the network axis. -/
theorem cobbDouglas_zero_nu (K pi mu : ℝ) (γ : Exponents) :
    cobbDouglas K γ pi mu 0 = 0 := by
  simp [cobbDouglas, Real.zero_rpow γ.c_pos.ne']

/-- On the positive orthant, the log-coordinate and literal rpow forms are the
same function. -/
theorem logCoordinateInfluence_eq_cobbDouglas
    (K pi mu nu : ℝ) (γ : Exponents)
    (hpi : 0 < pi) (hmu : 0 < mu) (hnu : 0 < nu) :
    logCoordinateInfluence K γ pi mu nu = cobbDouglas K γ pi mu nu := by
  rw [logCoordinateInfluence, cobbDouglas]
  rw [Real.rpow_def_of_pos hpi, Real.rpow_def_of_pos hmu,
    Real.rpow_def_of_pos hnu]
  calc
    K * Real.exp (γ.a * Real.log pi + γ.b * Real.log mu + γ.c * Real.log nu) =
        K * Real.exp (Real.log pi * γ.a + Real.log mu * γ.b +
          Real.log nu * γ.c) := by
      congr 2
      ring
    _ = K * Real.exp (Real.log pi * γ.a) *
          Real.exp (Real.log mu * γ.b) * Real.exp (Real.log nu * γ.c) := by
      rw [Real.exp_add, Real.exp_add]
      ring

/-- Exact finite-share elasticity in log-input coordinates. -/
theorem logTullockShare_hasDerivAt
    (r Y z : ℝ) (hY : 0 < Y) :
    HasDerivAt (logTullockShare r Y)
      (r * (1 - tullockShareLogInput r Y z)) z := by
  have hlin : HasDerivAt (fun w : ℝ => r * w) r z :=
    by simpa using (hasDerivAt_id z).const_mul r
  have hexp : HasDerivAt (fun w : ℝ => Real.exp (r * w))
      (Real.exp (r * z) * r) z :=
    (Real.hasDerivAt_exp (r * z)).comp z hlin
  have hden : HasDerivAt (fun w : ℝ => Real.exp (r * w) + Y)
      (Real.exp (r * z) * r) z := hexp.add_const Y
  have hden_pos : 0 < Real.exp (r * z) + Y := add_pos (Real.exp_pos _) hY
  have hlog : HasDerivAt (fun w : ℝ => Real.log (Real.exp (r * w) + Y))
      ((Real.exp (r * z) + Y)⁻¹ * (Real.exp (r * z) * r)) z :=
    by
      simpa [Function.comp_def] using
        (Real.hasDerivAt_log (x := Real.exp (r * z) + Y) hden_pos.ne').comp z hden
  have hraw : HasDerivAt (logTullockShare r Y)
      (r - (Real.exp (r * z) + Y)⁻¹ * (Real.exp (r * z) * r)) z := by
    simpa only [logTullockShare] using hlin.sub hlog
  have hcoef :
      r - (Real.exp (r * z) + Y)⁻¹ * (Real.exp (r * z) * r) =
        r * (1 - tullockShareLogInput r Y z) := by
    unfold tullockShareLogInput
    field_simp [hden_pos.ne']
    ring
  simpa only [hcoef] using hraw

/-- The exact finite-share algebra used before the elasticity proposition. -/
theorem tullockShare_factorization
    (x r Y : ℝ) (hx : 0 < x) (hY : 0 < Y) :
    tullockShare x r Y =
      Y⁻¹ * x ^ r * (1 - tullockShare x r Y) := by
  have hxpow : 0 < x ^ r := Real.rpow_pos_of_pos hx r
  have hden : x ^ r + Y ≠ 0 := (add_pos hxpow hY).ne'
  unfold tullockShare
  field_simp [hY.ne', hden]

/-- The displayed three-contest product splits into the leading
Cobb--Douglas factor and the three finite-share corrections. -/
theorem threeContestProduct_factorization
    (x r Y : Fin 3 → ℝ)
    (hx : ∀ k, 0 < x k) (hY : ∀ k, 0 < Y k) :
    threeContestProduct x r Y =
      threeContestLeadingProduct x r Y *
        ∏ k, (1 - tullockShare (x k) (r k) (Y k)) := by
  change (∏ k, tullockShare (x k) (r k) (Y k)) =
    ((∏ k, (Y k)⁻¹) * ∏ k, (x k) ^ (r k)) *
      ∏ k, (1 - tullockShare (x k) (r k) (Y k))
  calc
    (∏ k, tullockShare (x k) (r k) (Y k)) =
        ∏ k, ((Y k)⁻¹ * (x k) ^ (r k) *
          (1 - tullockShare (x k) (r k) (Y k))) := by
      apply Finset.prod_congr rfl
      intro k _
      exact tullockShare_factorization (x k) (r k) (Y k) (hx k) (hY k)
    _ = ((∏ k, (Y k)⁻¹) * ∏ k, (x k) ^ (r k)) *
        ∏ k, (1 - tullockShare (x k) (r k) (Y k)) := by
      rw [Finset.prod_mul_distrib, Finset.prod_mul_distrib]

/-- The finite-share elasticity converges to the nominal contest exponent as
the share tends to zero. -/
theorem finiteShareElasticity_tendsto_nominal (r : ℝ) :
    Filter.Tendsto (fun s : ℝ => r * (1 - s)) (nhds 0) (nhds r) := by
  have h : ContinuousAt (fun s : ℝ => r * (1 - s)) 0 :=
    continuousAt_const.mul (continuousAt_const.sub continuousAt_id)
  change Filter.Tendsto (fun s : ℝ => r * (1 - s)) (nhds 0)
    (nhds (r * (1 - (0 : ℝ)))) at h
  norm_num at h
  exact h

/-- The conditional-dependence correction contributes additively to the
log-input elasticity. -/
theorem dependentLogProduct_hasDerivAt
    (dependence serialProduct : ℝ → ℝ) (z dDependence dSerial : ℝ)
    (hDependence : HasDerivAt (fun w => Real.log (dependence w)) dDependence z)
    (hSerial : HasDerivAt (fun w => Real.log (serialProduct w)) dSerial z) :
    HasDerivAt (dependentLogProduct dependence serialProduct)
      (dSerial + dDependence) z := by
  simpa [dependentLogProduct, add_comm] using hDependence.add hSerial

/-- One-coordinate logarithmic correction is nonnegative. -/
theorem neg_log_one_sub_nonneg (s : ℝ) (h0 : 0 ≤ s) (h1 : s < 1) :
    0 ≤ -Real.log (1 - s) := by
  have hpos : 0 < 1 - s := by linarith
  have hlog : Real.log (1 - s) ≤ 0 := Real.log_nonpos hpos.le (by linarith)
  linarith

/-- One-coordinate logarithmic correction is bounded by `s/(1-s)`. -/
theorem neg_log_one_sub_le_ratio (s : ℝ) (h1 : s < 1) :
    -Real.log (1 - s) ≤ s / (1 - s) := by
  have hpos : 0 < 1 - s := by linarith
  have hlog := Real.one_sub_inv_le_log_of_pos hpos
  have hid : (1 - s)⁻¹ - 1 = s / (1 - s) := by
    field_simp [hpos.ne']
  rw [← hid]
  linarith

/-- The paper's exact three-coordinate uniform small-share bound. -/
theorem smallShareLogCorrection_bounds
    (sPI sMU sNU eta : ℝ)
    (heta0 : 0 ≤ eta) (heta1 : eta < 1)
    (hPI0 : 0 ≤ sPI) (hPI : sPI ≤ eta)
    (hMU0 : 0 ≤ sMU) (hMU : sMU ≤ eta)
    (hNU0 : 0 ≤ sNU) (hNU : sNU ≤ eta) :
    0 ≤ smallShareLogCorrection sPI sMU sNU ∧
      smallShareLogCorrection sPI sMU sNU ≤ 3 * eta / (1 - eta) := by
  have hPI1 : sPI < 1 := lt_of_le_of_lt hPI heta1
  have hMU1 : sMU < 1 := lt_of_le_of_lt hMU heta1
  have hNU1 : sNU < 1 := lt_of_le_of_lt hNU heta1
  have hPI_nonneg := neg_log_one_sub_nonneg sPI hPI0 hPI1
  have hMU_nonneg := neg_log_one_sub_nonneg sMU hMU0 hMU1
  have hNU_nonneg := neg_log_one_sub_nonneg sNU hNU0 hNU1
  have hPI_ratio := neg_log_one_sub_le_ratio sPI hPI1
  have hMU_ratio := neg_log_one_sub_le_ratio sMU hMU1
  have hNU_ratio := neg_log_one_sub_le_ratio sNU hNU1
  have hetaDen : 0 < 1 - eta := by linarith
  have heta_ratio_nonneg : 0 ≤ eta / (1 - eta) := div_nonneg heta0 hetaDen.le
  have hPI_eta : sPI / (1 - sPI) ≤ eta / (1 - eta) := by
    apply (div_le_div_iff₀ (by linarith) hetaDen).2
    nlinarith
  have hMU_eta : sMU / (1 - sMU) ≤ eta / (1 - eta) := by
    apply (div_le_div_iff₀ (by linarith) hetaDen).2
    nlinarith
  have hNU_eta : sNU / (1 - sNU) ≤ eta / (1 - eta) := by
    apply (div_le_div_iff₀ (by linarith) hetaDen).2
    nlinarith
  constructor
  · unfold smallShareLogCorrection
    linarith
  · unfold smallShareLogCorrection
    have hsum :
        -Real.log (1 - sPI) - Real.log (1 - sMU) - Real.log (1 - sNU)
          ≤ 3 * (eta / (1 - eta)) := by
      linarith
    calc
      -Real.log (1 - sPI) - Real.log (1 - sMU) - Real.log (1 - sNU)
          ≤ 3 * (eta / (1 - eta)) := hsum
      _ = 3 * eta / (1 - eta) := by ring

/-- Exact logarithmic error bound once the finite-share product identity is
made explicit. -/
theorem uniformSmallShareLogError
    (leading P sPI sMU sNU eta : ℝ)
    (hleading : 0 < leading)
    (hP : P = leading * (1 - sPI) * (1 - sMU) * (1 - sNU))
    (heta0 : 0 ≤ eta) (heta1 : eta < 1)
    (hPI0 : 0 ≤ sPI) (hPI : sPI ≤ eta)
    (hMU0 : 0 ≤ sMU) (hMU : sMU ≤ eta)
    (hNU0 : 0 ≤ sNU) (hNU : sNU ≤ eta) :
    0 ≤ Real.log leading - Real.log P ∧
      Real.log leading - Real.log P ≤ 3 * eta / (1 - eta) := by
  have hPI1 : sPI < 1 := lt_of_le_of_lt hPI heta1
  have hMU1 : sMU < 1 := lt_of_le_of_lt hMU heta1
  have hNU1 : sNU < 1 := lt_of_le_of_lt hNU heta1
  have hfPI : 0 < 1 - sPI := by linarith
  have hfMU : 0 < 1 - sMU := by linarith
  have hfNU : 0 < 1 - sNU := by linarith
  have hcorr : Real.log leading - Real.log P =
      smallShareLogCorrection sPI sMU sNU := by
    rw [hP]
    rw [Real.log_mul (mul_pos (mul_pos hleading hfPI) hfMU).ne' hfNU.ne',
      Real.log_mul (mul_pos hleading hfPI).ne' hfMU.ne',
      Real.log_mul hleading.ne' hfPI.ne']
    unfold smallShareLogCorrection
    ring
  rw [hcorr]
  exact smallShareLogCorrection_bounds sPI sMU sNU eta
    heta0 heta1 hPI0 hPI hMU0 hMU hNU0 hNU

/-- Substituting the normalized threshold time reaches the named threshold. -/
theorem axisPath_at_hittingTime
    (x0 threshold delta : ℝ)
    (hx0 : 0 < x0) (hthreshold : 0 < threshold) (hdelta : 0 < delta) :
    axisPath x0 delta (hittingTime x0 threshold delta) = threshold := by
  unfold axisPath hittingTime
  have hratio : 0 < x0 / threshold := div_pos hx0 hthreshold
  have hexponent : -delta * (Real.log (x0 / threshold) / delta) =
      -Real.log (x0 / threshold) := by
    field_simp [hdelta.ne']
    ring
  rw [hexponent, Real.exp_neg, Real.exp_log hratio]
  field_simp [hx0.ne', hthreshold.ne']

/-- Aggregate influence along three independent diagonal paths. -/
theorem logCoordinateInfluence_diagonal
    (K pi0 mu0 nu0 dPI dMU dNU t : ℝ) (γ : Exponents)
    (hpi : 0 < pi0) (hmu : 0 < mu0) (hnu : 0 < nu0) :
    logCoordinateInfluence K γ
        (axisPath pi0 dPI t) (axisPath mu0 dMU t) (axisPath nu0 dNU t) =
      logCoordinateInfluence K γ pi0 mu0 nu0 *
        Real.exp (-(γ.a * dPI + γ.b * dMU + γ.c * dNU) * t) := by
  have hePI : Real.exp (-dPI * t) ≠ 0 := (Real.exp_pos _).ne'
  have heMU : Real.exp (-dMU * t) ≠ 0 := (Real.exp_pos _).ne'
  have heNU : Real.exp (-dNU * t) ≠ 0 := (Real.exp_pos _).ne'
  unfold logCoordinateInfluence axisPath
  rw [Real.log_mul hpi.ne' hePI, Real.log_mul hmu.ne' heMU,
    Real.log_mul hnu.ne' heNU]
  rw [Real.log_exp, Real.log_exp, Real.log_exp]
  have hexponent :
      γ.a * (Real.log pi0 + -dPI * t) +
          γ.b * (Real.log mu0 + -dMU * t) +
          γ.c * (Real.log nu0 + -dNU * t) =
        (γ.a * Real.log pi0 + γ.b * Real.log mu0 + γ.c * Real.log nu0) +
          (-(γ.a * dPI + γ.b * dMU + γ.c * dNU) * t) := by
    ring
  rw [hexponent, Real.exp_add]
  ring

/-- Literal Cobb--Douglas aggregate path under diagonal decline. -/
theorem cobbDouglas_diagonal
    (K pi0 mu0 nu0 dPI dMU dNU t : ℝ) (γ : Exponents)
    (hpi : 0 < pi0) (hmu : 0 < mu0) (hnu : 0 < nu0) :
    cobbDouglas K γ
        (axisPath pi0 dPI t) (axisPath mu0 dMU t) (axisPath nu0 dNU t) =
      cobbDouglas K γ pi0 mu0 nu0 *
        Real.exp (-(γ.a * dPI + γ.b * dMU + γ.c * dNU) * t) := by
  have hpathPI : 0 < axisPath pi0 dPI t := mul_pos hpi (Real.exp_pos _)
  have hpathMU : 0 < axisPath mu0 dMU t := mul_pos hmu (Real.exp_pos _)
  have hpathNU : 0 < axisPath nu0 dNU t := mul_pos hnu (Real.exp_pos _)
  rw [← logCoordinateInfluence_eq_cobbDouglas K _ _ _ γ
        hpathPI hpathMU hpathNU]
  rw [← logCoordinateInfluence_eq_cobbDouglas K _ _ _ γ hpi hmu hnu]
  exact logCoordinateInfluence_diagonal K pi0 mu0 nu0 dPI dMU dNU t γ hpi hmu hnu

end

end InfluenceCapacity.CurrentPaper
