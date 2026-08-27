import InfluenceCapacity.CurrentPaper.AnalyticCore
import Mathlib.Analysis.SpecialFunctions.Pow.Asymptotics

/-!
# Exact boundary and diagonal-dynamics consequences

These are the formerly open components of Corollary 10, Proposition 13, and
Theorem 14.  The matrix-coupling perturbation theorem is kept in its own cache
boundary.
-/

namespace InfluenceCapacity.CurrentPaper

noncomputable section

/-- The productive coordinate required to hold the Cobb--Douglas level fixed
while the network coordinate varies. -/
def requiredProduction
    (target K mu0 a b c nu : ℝ) : ℝ :=
  (target / (K * mu0 ^ b)) ^ (1 / a) * nu ^ (-c / a)

/-- The exact compensating path satisfies the fixed-level equation. -/
theorem requiredProduction_cobbDouglas_level
    (target K mu0 a b c nu : ℝ)
    (hTarget : 0 < target) (hK : 0 < K) (hmu : 0 < mu0)
    (ha : 0 < a) (_hb : 0 < b) (_hc : 0 < c) (hnu : 0 < nu) :
    K * (requiredProduction target K mu0 a b c nu) ^ a *
        mu0 ^ b * nu ^ c = target := by
  have hbase : 0 < target / (K * mu0 ^ b) := by positivity
  have hcomp : 0 < (target / (K * mu0 ^ b)) ^ (1 / a) :=
    Real.rpow_pos_of_pos hbase _
  have hnupow : 0 < nu ^ (-c / a) := Real.rpow_pos_of_pos hnu _
  rw [requiredProduction]
  rw [Real.mul_rpow hcomp.le hnupow.le]
  rw [← Real.rpow_mul hbase.le]
  have ha0 : a ≠ 0 := ha.ne'
  have hexp : (1 / a) * a = 1 := by field_simp
  rw [hexp, Real.rpow_one]
  rw [← Real.rpow_mul hnu.le (-c / a) a]
  have hnegative : (-c / a) * a = -c := by field_simp
  rw [hnegative]
  have hnuCancel : nu ^ (-c) * nu ^ c = 1 := by
    rw [← Real.rpow_add hnu]
    simp
  calc
    K * (target / (K * mu0 ^ b) * nu ^ (-c)) * mu0 ^ b * nu ^ c =
        K * (target / (K * mu0 ^ b)) * mu0 ^ b *
          (nu ^ (-c) * nu ^ c) := by ring
    _ = K * (target / (K * mu0 ^ b)) * mu0 ^ b := by rw [hnuCancel]; ring
    _ = target := by
      field_simp [hK.ne', (Real.rpow_pos_of_pos hmu b).ne']
      ring

/-- The compensating productive requirement diverges as the network
coordinate approaches zero from the positive side. -/
theorem requiredProduction_tendsto_atTop
    (target K mu0 a b c : ℝ)
    (hTarget : 0 < target) (hK : 0 < K) (hmu : 0 < mu0)
    (ha : 0 < a) (hc : 0 < c) :
    Filter.Tendsto
      (requiredProduction target K mu0 a b c)
      (nhdsWithin 0 (Set.Ioi 0)) Filter.atTop := by
  have hpower : 0 < c / a := div_pos hc ha
  have hinv : Filter.Tendsto (fun x : ℝ => x⁻¹)
      (nhdsWithin 0 (Set.Ioi 0)) Filter.atTop :=
    tendsto_inv_nhdsGT_zero
  have hrpow := (tendsto_rpow_atTop hpower).comp hinv
  have heq :
      (fun x : ℝ => (x⁻¹) ^ (c / a)) =ᶠ[nhdsWithin 0 (Set.Ioi 0)]
        fun x : ℝ => x ^ (-c / a) := by
    filter_upwards [eventually_mem_nhdsWithin] with x hx
    rw [Real.inv_rpow hx.le]
    rw [show -c / a = -(c / a) by ring]
    rw [Real.rpow_neg hx.le]
  have hnegativePower : Filter.Tendsto (fun x : ℝ => x ^ (-c / a))
      (nhdsWithin 0 (Set.Ioi 0)) Filter.atTop :=
    (Filter.Tendsto.congr' heq hrpow)
  have hconstant :
      0 < (target / (K * mu0 ^ b)) ^ (1 / a) := by positivity
  change Filter.Tendsto
    (fun nu => (target / (K * mu0 ^ b)) ^ (1 / a) * nu ^ (-c / a))
    (nhdsWithin 0 (Set.Ioi 0)) Filter.atTop
  exact hnegativePower.const_mul_atTop hconstant

/-- A positive exponential decline path is strictly decreasing. -/
theorem axisPath_strictAnti (x0 delta : ℝ)
    (hx0 : 0 < x0) (hdelta : 0 < delta) :
    StrictAnti (axisPath x0 delta) := by
  intro s t hst
  unfold axisPath
  apply mul_lt_mul_of_pos_left _ hx0
  apply Real.exp_lt_exp.mpr
  nlinarith

/-- The named positive hitting time lies strictly after the initial date when
the threshold is strictly below the initial level. -/
theorem hittingTime_pos (x0 threshold delta : ℝ)
    (hthreshold : 0 < threshold)
    (hbelow : threshold < x0) (hdelta : 0 < delta) :
    0 < hittingTime x0 threshold delta := by
  unfold hittingTime
  have hratio : 1 < x0 / threshold := by
    apply (lt_div_iff₀ hthreshold).2
    simpa using hbelow
  exact div_pos (Real.log_pos hratio) hdelta

/-- Every positive diagonal threshold below the initial level is crossed once
and only once on the nonnegative time domain. -/
theorem axisPath_crossesExactlyOnce
    (x0 threshold delta : ℝ)
    (hx0 : 0 < x0) (hthreshold : 0 < threshold)
    (hbelow : threshold < x0) (hdelta : 0 < delta) :
    0 < hittingTime x0 threshold delta ∧
      axisPath x0 delta (hittingTime x0 threshold delta) = threshold ∧
      ∀ t, 0 ≤ t → axisPath x0 delta t = threshold →
        t = hittingTime x0 threshold delta := by
  refine ⟨hittingTime_pos x0 threshold delta hthreshold hbelow hdelta,
    axisPath_at_hittingTime x0 threshold delta hx0 hthreshold hdelta, ?_⟩
  intro t _ ht
  apply (axisPath_strictAnti x0 delta hx0 hdelta).injective
  rw [ht]
  exact (axisPath_at_hittingTime x0 threshold delta
    hx0 hthreshold hdelta).symm

/-- Because each diagonal crossing is unique, the realized crossing order is
exactly the order of the normalized hitting-time formulas. -/
theorem diagonalCrossingOrder_iff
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
        Real.log (x02 / threshold2) / delta2) := by
  dsimp
  exact ⟨axisPath_crossesExactlyOnce x01 threshold1 delta1
      hx01 ht1 hb1 hd1,
    axisPath_crossesExactlyOnce x02 threshold2 delta2
      hx02 ht2 hb2 hd2,
    by simp only [hittingTime]⟩

/-- Initial-level component of the displayed crossing-time sensitivity. -/
theorem hittingTime_hasDerivAt_initial
    (x0 threshold delta : ℝ)
    (hx0 : 0 < x0) (hthreshold : 0 < threshold) (hdelta : 0 < delta) :
    HasDerivAt (fun x => hittingTime x threshold delta)
      (1 / (delta * x0)) x0 := by
  have hratio : 0 < x0 / threshold := div_pos hx0 hthreshold
  have hquot := (hasDerivAt_id x0).div_const threshold
  have hlog := (Real.hasDerivAt_log hratio.ne').comp x0 hquot
  have hfinal := hlog.div_const delta
  convert hfinal using 1
  · field_simp [hthreshold.ne', hdelta.ne', hx0.ne']
    ring

/-- Threshold component of the displayed crossing-time sensitivity. -/
theorem hittingTime_hasDerivAt_threshold
    (x0 threshold delta : ℝ)
    (hx0 : 0 < x0) (hthreshold : 0 < threshold) (hdelta : 0 < delta) :
    HasDerivAt (fun level => hittingTime x0 level delta)
      (-(1 / (delta * threshold))) threshold := by
  have hratio : 0 < x0 / threshold := div_pos hx0 hthreshold
  have hquot := (hasDerivAt_const threshold x0).div
    (hasDerivAt_id threshold) hthreshold.ne'
  have hlog := (Real.hasDerivAt_log hratio.ne').comp threshold hquot
  have hfinal := hlog.div_const delta
  convert hfinal using 1
  · field_simp [hthreshold.ne', hdelta.ne', hx0.ne']
    ring

/-- Decay-rate component of the displayed crossing-time sensitivity. -/
theorem hittingTime_hasDerivAt_decay
    (x0 threshold delta : ℝ)
    (_hx0 : 0 < x0) (_hthreshold : 0 < threshold) (hdelta : 0 < delta) :
    HasDerivAt (fun rate => hittingTime x0 threshold rate)
      (-(hittingTime x0 threshold delta / delta)) delta := by
  unfold hittingTime
  have hquot := (hasDerivAt_const delta (Real.log (x0 / threshold))).div
    (hasDerivAt_id delta) hdelta.ne'
  simp only [id_eq, zero_mul, one_mul, zero_sub] at hquot
  convert hquot using 1
  field_simp only [hdelta.ne']
  ring

/-- The aggregate threshold is reached at the manuscript's normalized time. -/
theorem aggregatePath_at_threshold
    (K pi0 mu0 nu0 dPI dMU dNU threshold : ℝ) (gamma : Exponents)
    (hK : 0 < K) (hpi : 0 < pi0) (hmu : 0 < mu0) (hnu : 0 < nu0)
    (hdPI : 0 < dPI) (hdMU : 0 < dMU) (hdNU : 0 < dNU)
    (hthreshold : 0 < threshold)
    (hbelow : threshold < cobbDouglas K gamma pi0 mu0 nu0) :
    let rate := gamma.a * dPI + gamma.b * dMU + gamma.c * dNU
    let time := Real.log (cobbDouglas K gamma pi0 mu0 nu0 / threshold) / rate
    0 < time ∧
      cobbDouglas K gamma
          (axisPath pi0 dPI time)
          (axisPath mu0 dMU time)
          (axisPath nu0 dNU time) = threshold := by
  dsimp
  have hinitial : 0 < cobbDouglas K gamma pi0 mu0 nu0 := by
    unfold cobbDouglas
    positivity
  have hrate : 0 < gamma.a * dPI + gamma.b * dMU + gamma.c * dNU := by
    have ha := gamma.a_pos
    have hb := gamma.b_pos
    have hc := gamma.c_pos
    nlinarith [mul_pos ha hdPI, mul_pos hb hdMU, mul_pos hc hdNU]
  constructor
  · exact hittingTime_pos
      (cobbDouglas K gamma pi0 mu0 nu0) threshold
      (gamma.a * dPI + gamma.b * dMU + gamma.c * dNU)
      hthreshold hbelow hrate
  · rw [cobbDouglas_diagonal K pi0 mu0 nu0 dPI dMU dNU _ gamma hpi hmu hnu]
    simpa [axisPath, hittingTime] using
      axisPath_at_hittingTime
        (cobbDouglas K gamma pi0 mu0 nu0) threshold
        (gamma.a * dPI + gamma.b * dMU + gamma.c * dNU)
        hinitial hthreshold hrate

end

end InfluenceCapacity.CurrentPaper
