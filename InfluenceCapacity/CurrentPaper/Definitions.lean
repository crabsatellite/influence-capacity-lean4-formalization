import Mathlib.Analysis.SpecialFunctions.ExpDeriv
import Mathlib.Analysis.SpecialFunctions.Log.Deriv
import Mathlib.Analysis.SpecialFunctions.Pow.Deriv
import Mathlib.Topology.Basic

/-!
# Definitions used by the paper
-/

namespace InfluenceCapacity.CurrentPaper

noncomputable section

/-- The three functional capacities used throughout the current series. -/
inductive Axis where
  | production
  | mobilization
  | network
deriving DecidableEq, Repr

/-- A positive three-axis profile on the comparison domain. -/
structure AxisProfile where
  pi : ℝ
  mu : ℝ
  nu : ℝ
  pi_pos : 0 < pi
  mu_pos : 0 < mu
  nu_pos : 0 < nu

/-- Positive exponents in the multiplicative representation. -/
structure Exponents where
  a : ℝ
  b : ℝ
  c : ℝ
  a_pos : 0 < a
  b_pos : 0 < b
  c_pos : 0 < c

/-- The manuscript's scoped empirical protocol carrier.  The fields are types
because the theory does not impose one universal observable or window type. -/
structure MeasurementProtocol where
  Population : Type
  PIObservables : Type
  MUObservables : Type
  NUObservables : Type
  ExternalOutcome : Type
  Window : Type
  horizon : ℝ
  piMeasure : PIObservables → ℝ
  muMeasure : MUObservables → ℝ
  nuMeasure : NUObservables → ℝ

/-- Positive orthant for an arbitrary finite coordinate carrier. -/
def PositiveOrthant {n : ℕ} (x : Fin n → ℝ) : Prop := ∀ k, 0 < x k

/-- Replace one coordinate while preserving the literal carrier. -/
def replaceCoordinate {n : ℕ} (x : Fin n → ℝ) (k : Fin n) (value : ℝ) :
    Fin n → ℝ := Function.update x k value

/-- Scale exactly one coordinate. -/
def scaleCoordinate {n : ℕ} (x : Fin n → ℝ) (k : Fin n) (lambda : ℝ) :
    Fin n → ℝ := replaceCoordinate x k (lambda * x k)

/-- The manuscript's three scalar-aggregator assumptions, stated independently
of the dimension-neutral characterization proof. -/
structure ScalarAggregatorAssumptions (n : ℕ) where
  F : (Fin n → ℝ) → ℝ
  h : Fin n → ℝ → ℝ
  positive : ∀ x, PositiveOrthant x → 0 < F x
  continuous : ContinuousOn F {x | PositiveOrthant x}
  strictCoordinateMonotonicity :
    ∀ (x : Fin n → ℝ) (k : Fin n) (u v : ℝ),
      PositiveOrthant x → 0 < u → u < v →
      F (replaceCoordinate x k u) < F (replaceCoordinate x k v)
  coordinateScaling :
    ∀ (x : Fin n → ℝ) (k : Fin n) (lambda : ℝ),
      PositiveOrthant x → 0 < lambda →
      F (scaleCoordinate x k lambda) = h k lambda * F x

/-- The dimension-neutral interior assumptions.  Continuity is deliberately
omitted: strict coordinate monotonicity supplies the regularity needed for the
monotone Cauchy argument. -/
structure DimensionNeutralAssumptions (n : ℕ) where
  F : (Fin n → ℝ) → ℝ
  q : Fin n → ℝ → ℝ
  positive : ∀ x, PositiveOrthant x → 0 < F x
  strictCoordinateMonotonicity :
    ∀ (x : Fin n → ℝ) (k : Fin n) (u v : ℝ),
      PositiveOrthant x → 0 < u → u < v →
      F (replaceCoordinate x k u) < F (replaceCoordinate x k v)
  coordinateScaling :
    ∀ (x : Fin n → ℝ) (k : Fin n) (lambda : ℝ),
      PositiveOrthant x → 0 < lambda →
      F (scaleCoordinate x k lambda) = q k lambda * F x

/-- A positive finite-dimensional Cobb--Douglas representation on the literal
positive orthant. -/
def HasProductRepresentation {n : ℕ}
    (F : (Fin n → ℝ) → ℝ) (C : ℝ) (gamma : Fin n → ℝ) : Prop :=
  0 < C ∧ (∀ k, 0 < gamma k) ∧
    ∀ x, PositiveOrthant x →
      F x = C * ∏ k, (x k) ^ (gamma k)

/-- The ex-ante dynamic regime carrier.  `A` is the coupling matrix and `b`
is the shock-loading rule; both retain the same three-coordinate carrier. -/
structure DynamicRegime where
  D : Fin 3 → ℝ
  A : Matrix (Fin 3) (Fin 3) ℝ
  x0 : Fin 3 → ℝ
  threshold : Fin 3 → ℝ
  Shock : Type
  b : Shock → Fin 3 → ℝ
  horizon : ℝ

/-- An admissible regime prediction carries an explicit ex-ante lock that is
logically prior to (and independent of) a realized crossing order. -/
structure LockedDynamicRegime extends DynamicRegime where
  lockedWithoutRealizedOrder : Prop
  lockWitness : lockedWithoutRealizedOrder

/-- Cobb--Douglas influence on real coordinates, including the named boundary
extension used by the non-substitutability corollary. -/
def cobbDouglas (K : ℝ) (γ : Exponents) (pi mu nu : ℝ) : ℝ :=
  K * pi ^ γ.a * mu ^ γ.b * nu ^ γ.c

/-- The exact one-contest Tullock share written in log-input coordinates.
Here `z = log x`, so `exp (r*z) = x^r` on the positive domain. -/
def tullockShareLogInput (r Y z : ℝ) : ℝ :=
  Real.exp (r * z) / (Real.exp (r * z) + Y)

/-- Literal one-contest Tullock share in the positive input coordinate. -/
def tullockShare (x r Y : ℝ) : ℝ :=
  x ^ r / (x ^ r + Y)

def threeContestProduct
    (x r Y : Fin 3 → ℝ) : ℝ :=
  ∏ k, tullockShare (x k) (r k) (Y k)

def threeContestLeadingProduct
    (x r Y : Fin 3 → ℝ) : ℝ :=
  (∏ k, (Y k)⁻¹) * ∏ k, (x k) ^ (r k)

/-- Joint-success log decomposition with an explicit conditional-dependence
factor. -/
def dependentLogProduct (dependence serialProduct : ℝ → ℝ) (z : ℝ) : ℝ :=
  Real.log (dependence z) + Real.log (serialProduct z)

/-- Log of the Tullock share, expanded before differentiation. -/
def logTullockShare (r Y z : ℝ) : ℝ :=
  r * z - Real.log (Real.exp (r * z) + Y)

/-- The exact log correction between the leading small-share product and the
finite-share three-contest product. -/
def smallShareLogCorrection (sPI sMU sNU : ℝ) : ℝ :=
  -Real.log (1 - sPI) - Real.log (1 - sMU) - Real.log (1 - sNU)

/-- Diagonal coordinate decline with positive initial level. -/
def axisPath (x0 delta t : ℝ) : ℝ :=
  x0 * Real.exp (-delta * t)

/-- The paper's normalized threshold time. -/
def hittingTime (x0 threshold delta : ℝ) : ℝ :=
  Real.log (x0 / threshold) / delta

/-- Log-coordinate form of the multiplicative aggregator. -/
def logCoordinateInfluence
    (K : ℝ) (γ : Exponents) (pi mu nu : ℝ) : ℝ :=
  K * Real.exp (γ.a * Real.log pi + γ.b * Real.log mu + γ.c * Real.log nu)

end

end InfluenceCapacity.CurrentPaper
