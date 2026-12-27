import InfluenceCapacity.CurrentPaper.FirstCrossing

namespace InfluenceCapacity.CurrentPaper
noncomputable section

/-- Eight atoms in order 000, 100, 010, 001, 110, 101, 011, 111. -/
def AttainableUnion (u : ℝ) : Prop :=
  ∃ a b c d e f g h : ℝ,
    0 ≤ a ∧ 0 ≤ b ∧ 0 ≤ c ∧ 0 ≤ d ∧ 0 ≤ e ∧ 0 ≤ f ∧ 0 ≤ g ∧ 0 ≤ h ∧
    a+b+c+d+e+f+g+h = 1 ∧ b+e+f+h = 1/2 ∧ c+e+g+h = 1/2 ∧ d+f+g+h = 1/2 ∧
    h = 1/8 ∧ u = 1-a

theorem union_range (u : ℝ) :
    AttainableUnion u ↔ 11/16 ≤ u ∧ u ≤ 1 := by
  constructor
  · rintro ⟨a,b,c,d,e,f,g,h,ha,hb,hc,hd,he,hf,hg,hh,total,s1,s2,s3,all3,hu⟩
    constructor <;> linarith
  · rintro ⟨hlo,hhi⟩
    let b := (2*u - 11/8)/3
    let c := (5/4-u)/3
    refine ⟨1-u,b,b,b,c,c,c,1/8,?_⟩
    dsimp [b,c]
    refine ⟨by linarith,by linarith,by linarith,by linarith,by linarith,
      by linarith,by linarith,by norm_num,by ring,by ring,by ring,by ring,rfl,by ring⟩

theorem nonidentification : AttainableUnion (11/16) ∧ AttainableUnion 1 ∧
    (11/16 : ℝ) ≠ 1 - (1-1/2)^3 ∧ (1:ℝ) ≠ 1-(1-1/2)^3 := by
  simp only [union_range]
  norm_num

theorem elasticity_row_test (g b : ℝ) (h : ∀ t : ℝ, 0 ≤ g + b*t) : b = 0 := by
  by_contra hb
  have hbad := h ((-1-g)/b)
  rw [mul_div_cancel₀ _ hb] at hbad
  linarith

theorem diagonal_gap_protected {x y x' y' : ℝ}
    (h : x < y) (hx : |x'-x| < (y-x)/3) (hy : |y'-y| < (y-x)/3) : x' < y' := by
  rcases abs_lt.mp hx with ⟨_,h1⟩
  rcases abs_lt.mp hy with ⟨h2,_⟩
  linarith

end
end InfluenceCapacity.CurrentPaper
