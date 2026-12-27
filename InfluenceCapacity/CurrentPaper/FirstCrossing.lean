import InfluenceCapacity.CurrentPaper.Contracts

/- A compact time interval turns local zeros into first crossings. -/
namespace InfluenceCapacity.CurrentPaper
noncomputable section

theorem slope_negative_diagonal
    (D : Fin 3 → ℝ) (A : Matrix3) (x0 threshold : Fin 3 → ℝ)
    (k : Fin 3) (hx : 0 < x0 k) (hd : 0 < D k) (t : ℝ) :
    trajectoryTimeDerivative D A x0 k t 0 < 0 := by
  have hm := thresholdResidual_hasStrictDerivAt_time D A x0 threshold k t 0
  have he : (fun s => thresholdResidual D A x0 threshold k s 0) =
      fun s => axisPath (x0 k) (D k) s - threshold k := by
    funext s
    simp [thresholdResidual, matrixTrajectory_zero]
  rw [he] at hm
  have hexp := (Real.hasStrictDerivAt_exp (-(D k)*t)).comp t
    ((hasStrictDerivAt_id t).const_mul (-(D k)))
  have hc : HasStrictDerivAt (fun s => axisPath (x0 k) (D k) s - threshold k)
      (x0 k * (Real.exp (-(D k)*t) * (-(D k)*1))) t :=
    (hexp.const_mul (x0 k)).sub_const (threshold k)
  have hh : trajectoryTimeDerivative D A x0 k t 0 =
      x0 k * (Real.exp (-(D k)*t) * (-(D k)*1)) :=
    hm.hasDerivAt.unique hc.hasDerivAt
  rw [hh,mul_one]
  exact mul_neg_of_pos_of_neg hx (mul_neg_of_pos_of_neg (Real.exp_pos _) (neg_neg_of_pos hd))

theorem compactSlope (f : ℝ × ℝ → ℝ) (hf : Continuous f)
    (hs : ∀ x, f (x,0) < 0) (H : ℝ) :
    ∃ δ : ℝ, 0 < δ ∧ ∀ ε : ℝ, |ε| < δ →
      ∀ t ∈ Set.Icc (-H) H, f (t,ε) < 0 := by
  let U := {p : ℝ × ℝ | f p < 0}
  have ho : IsOpen U := isOpen_lt hf continuous_const
  have hsub : Set.Icc (-H) H ×ˢ ({0} : Set ℝ) ⊆ U := by
    rintro ⟨s,ε⟩ ⟨_,he⟩
    change ε = 0 at he
    subst ε
    exact hs s
  obtain ⟨u,v,_,hv,hi,h0,hu⟩ :=
    generalized_tube_lemma isCompact_Icc isCompact_singleton ho hsub
  obtain ⟨δ,hδ,hball⟩ := Metric.isOpen_iff.mp hv 0 (h0 (Set.mem_singleton _))
  refine ⟨δ,hδ,?_⟩
  intro ε hε t ht
  have hmem : ε ∈ v := hball (Metric.mem_ball.mpr (by simpa [Real.dist_eq] using hε))
  exact hu (show (t,ε) ∈ u ×ˢ v from ⟨hi ht,hmem⟩)

theorem early_interval
    (D : Fin 3 → ℝ) (A : Matrix3) (x0 threshold : Fin 3 → ℝ)
    (k : Fin 3) (hx : 0 < x0 k) (hl : threshold k < x0 k)
    (hd : 0 < D k) (H : ℝ) :
    ∃ δ : ℝ, 0 < δ ∧ ∀ ε : ℝ, |ε| < δ →
      0 < thresholdResidual D A x0 threshold k 0 ε ∧
      StrictAntiOn (fun t => thresholdResidual D A x0 threshold k t ε) (Set.Icc (-H) H) := by
  obtain ⟨δ,hδ,hneg⟩ := compactSlope
    (fun p => trajectoryTimeDerivative D A x0 k p.1 p.2)
    (continuous_trajectoryTimeDerivative D A x0 k)
    (slope_negative_diagonal D A x0 threshold k hx hd) H
  refine ⟨δ,hδ,?_⟩
  intro ε hε
  have hinit : 0 < thresholdResidual D A x0 threshold k 0 ε := by
    simpa [thresholdResidual, matrixTrajectory, sub_pos] using hl
  refine ⟨hinit,?_⟩
  apply strictAntiOn_of_hasDerivWithinAt_neg (convex_Icc _ _)
    (continuous_thresholdResidual_time D A x0 threshold k ε).continuousOn
  · intro t _
    exact (thresholdResidual_hasStrictDerivAt_time D A x0 threshold k t ε).hasDerivAt.hasDerivWithinAt
  · intro t ht
    exact hneg ε hε t (interior_subset ht)

theorem firstCrossingOrder
    (D : Fin 3 → ℝ) (A : Matrix3) (x0 threshold : Fin 3 → ℝ)
    (hx : ∀ k, 0 < x0 k) (hp : ∀ k, 0 < threshold k)
    (hl : ∀ k, threshold k < x0 k) (hd : ∀ k, 0 < D k)
    (hne : ∀ i j, i ≠ j → diagonalBaseTimes D x0 threshold i ≠
      diagonalBaseTimes D x0 threshold j) :
    let b := diagonalBaseTimes D x0 threshold
    ∃ δ : ℝ, 0 < δ ∧ ∀ ε : ℝ, |ε| < δ →
      ∃ r t : Fin 3 → ℝ,
       IsThreeAxisLocalCrossingFamily D A x0 threshold ε (threeTimeSeparation b) r t ∧
       ∀ k, 0 < t k ∧ ∀ s : ℝ, 0 ≤ s → s < t k →
         0 < thresholdResidual D A x0 threshold k s ε := by
  let b := diagonalBaseTimes D x0 threshold
  let sep := threeTimeSeparation b
  obtain ⟨hs,e,he,H⟩ := matrixTrajectory_threeAxis_order_stable D A x0 threshold hx hp hl hd hne
  change 0 < sep at hs
  choose δ hdpos Hδ using fun k =>
    early_interval D A x0 threshold k (hx k) (hl k) (hd k) (b k + sep)
  refine ⟨min e (min (δ 0) (min (δ 1) (δ 2))), ?_, ?_⟩
  · exact lt_min he (lt_min (hdpos 0) (lt_min (hdpos 1) (hdpos 2)))
  intro ε hε
  obtain ⟨he',hk⟩ := lt_min_iff.mp hε
  obtain ⟨r,t,h⟩ := H ε he'
  refine ⟨r,t,h,?_⟩
  intro k
  have hk' : |ε| < δ k := by
    simp only [lt_min_iff] at hk
    fin_cases k
    · exact hk.1
    · exact hk.2.1
    · exact hk.2.2
  obtain ⟨hi,ha⟩ := Hδ k ε hk'
  have hb : 0 < b k := hittingTime_pos _ _ _ (hp k) (hl k) (hd k)
  have hrad : r k < sep/3 := (h.1 k).2.1
  have hloc : t k ∈ Set.Icc (b k-r k) (b k+r k) := (h.1 k).2.2.1
  have hz : thresholdResidual D A x0 threshold k (t k) ε = 0 := (h.1 k).2.2.2.1
  have hmem : t k ∈ Set.Icc (-(b k+sep)) (b k+sep) :=
    ⟨by linarith [hloc.1],by linarith [hloc.2]⟩
  constructor
  · by_contra! hle
    have h0 : (0:ℝ) ∈ Set.Icc (-(b k+sep)) (b k+sep) := ⟨by linarith,by linarith⟩
    have hf : thresholdResidual D A x0 threshold k 0 ε ≤
        thresholdResidual D A x0 threshold k (t k) ε := ha.antitoneOn hmem h0 hle
    linarith
  · intro s hs0 hst
    have hsm : s ∈ Set.Icc (-(b k+sep)) (b k+sep) :=
      ⟨by linarith, hst.le.trans hmem.2⟩
    exact lt_of_eq_of_lt hz.symm (ha hsm hmem hst)

theorem horizon_negative
    (D : Fin 3 → ℝ) (A : Matrix3) (x0 threshold : Fin 3 → ℝ)
    (k : Fin 3) (hx : 0 < x0 k) (hp : 0 < threshold k) (hd : 0 < D k)
    (H : ℝ) (hb : diagonalBaseTimes D x0 threshold k < H) :
    ∃ δ : ℝ, 0 < δ ∧ ∀ ε : ℝ, |ε| < δ → thresholdResidual D A x0 threshold k H ε < 0 := by
  have hn := axisPath_strictAnti (x0 k) (D k) hx hd hb
  unfold diagonalBaseTimes at hn
  rw [axisPath_at_hittingTime _ _ _ hx hp hd] at hn
  have hv : thresholdResidual D A x0 threshold k H 0 < 0 := by
    simpa [thresholdResidual,matrixTrajectory_zero,sub_neg] using hn
  have hm : (fun ε => thresholdResidual D A x0 threshold k H ε) ⁻¹'
      Set.Iio 0 ∈ nhds 0 :=
    continuousAt_thresholdResidual_epsilon D A x0 threshold k H (Iio_mem_nhds hv)
  obtain ⟨δ,hδ,hs⟩ := Metric.mem_nhds_iff.mp hm
  exact ⟨δ,hδ,fun ε hε => hs (show ε ∈ Metric.ball (0:ℝ) δ from
    Metric.mem_ball.mpr (by simpa [Real.dist_eq] using hε))⟩

theorem firstCrossingBefore
    (D : Fin 3 → ℝ) (A : Matrix3) (x0 threshold : Fin 3 → ℝ)
    (hx : ∀ k, 0 < x0 k) (hp : ∀ k, 0 < threshold k)
    (hl : ∀ k, threshold k < x0 k) (hd : ∀ k, 0 < D k)
    (hne : ∀ i j, i ≠ j → diagonalBaseTimes D x0 threshold i ≠
      diagonalBaseTimes D x0 threshold j)
    (H : ℝ) (hb : ∀ k, diagonalBaseTimes D x0 threshold k < H) :
    ∃ δ : ℝ, 0 < δ ∧ ∀ ε : ℝ, |ε| < δ →
      ∃ t : Fin 3 → ℝ, SameStrictOrder (diagonalBaseTimes D x0 threshold) t ∧
       ∀ k, 0 < t k ∧ t k < H ∧
         IsLeast {s : ℝ | 0 ≤ s ∧ thresholdResidual D A x0 threshold k s ε ≤ 0} (t k) := by
  obtain ⟨e,he,hfirst⟩ := firstCrossingOrder D A x0 threshold hx hp hl hd hne
  choose δ hdpos hδ using fun k =>
    horizon_negative D A x0 threshold k (hx k) (hp k) (hd k) H (hb k)
  refine ⟨min e (min (δ 0) (min (δ 1) (δ 2))), ?_, ?_⟩
  · exact lt_min he (lt_min (hdpos 0) (lt_min (hdpos 1) (hdpos 2)))
  intro ε hε
  obtain ⟨he',hk⟩ := lt_min_iff.mp hε
  obtain ⟨r,t,hfam,h⟩ := hfirst ε he'
  refine ⟨t,hfam.2.1,?_⟩
  intro k
  have hk' : |ε| < δ k := by
    simp only [lt_min_iff] at hk
    fin_cases k
    · exact hk.1
    · exact hk.2.1
    · exact hk.2.2
  have hH : 0 < H := (hittingTime_pos _ _ _ (hp k) (hl k) (hd k)).trans (hb k)
  have hz : thresholdResidual D A x0 threshold k (t k) ε = 0 := (hfam.1 k).2.2.2.1
  refine ⟨(h k).1,?_,⟨(h k).1.le,hz.le⟩,?_⟩
  · have hn := hδ k ε hk'
    rcases lt_trichotomy H (t k) with hlt|heq|hgt
    · exact False.elim (not_lt_of_ge ((h k).2 H hH.le hlt).le hn)
    · rw [heq,hz] at hn
      exact False.elim (lt_irrefl _ hn)
    · exact hgt
  · intro s hs
    exact le_of_not_gt fun hlt => (not_le_of_gt ((h k).2 s hs.1 hlt)) hs.2

end
end InfluenceCapacity.CurrentPaper
