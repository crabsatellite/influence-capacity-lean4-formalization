import InfluenceCapacity.CurrentPaper.SemanticMutationAudit
import InfluenceCapacity.CurrentPaper.Contracts

/-!
# Proof-carrying current-paper ledger

Each listed item in the theory manuscript is either a
literal definition/model assumption, a proof term of its exact proposition, or
an explicit empirical/interpretive `scopeOnly` entry.  There is no editable
closed flag.
-/

namespace InfluenceCapacity.CurrentPaper.Ledger

open InfluenceCapacity.CurrentPaper

noncomputable section

inductive ObjectKind where
  | definition
  | hypothesis
  | modelAxiom
  | theorem
  | proposition
  | corollary
  | remark
deriving DecidableEq, BEq, Repr

inductive Evidence : Type where
  | definitional
  | modelAssumption
  | proved (statement : Prop) (proof : statement)
  | scopeOnly (reason : String)
  | unfinished

def Evidence.isUnfinished : Evidence → Bool
  | .unfinished => true
  | _ => false

def Evidence.isScopeOnly : Evidence → Bool
  | .scopeOnly _ => true
  | _ => false

def Evidence.isClosed : Evidence → Bool
  | .definitional => true
  | .modelAssumption => true
  | .proved _ _ => true
  | .scopeOnly _ => true
  | .unfinished => false

structure Entry where
  number : Nat
  label : String
  title : String
  kind : ObjectKind
  binding : String
  evidence : Evidence

def CobbDouglasCharacterizationClaim : Prop :=
  ∀ P : ScalarAggregatorAssumptions 3,
    ∃! pair : ℝ × (Fin 3 → ℝ),
      HasProductRepresentation P.F pair.1 pair.2

theorem cobbDouglasCharacterizationClaim_proved :
    CobbDouglasCharacterizationClaim :=
  fun P => Contracts.cobbDouglasCharacterizationContract P

def DimensionNeutralRepresentationClaim : Prop :=
  ∀ (n : ℕ), 1 ≤ n → ∀ P : DimensionNeutralAssumptions n,
    ∃! pair : ℝ × (Fin n → ℝ),
      HasProductRepresentation P.F pair.1 pair.2

theorem dimensionNeutralRepresentationClaim_proved :
    DimensionNeutralRepresentationClaim :=
  fun n hn P => Contracts.dimensionNeutralRepresentationContract n hn P

def BoundaryNonSubstitutabilityClaim : Prop :=
  (∀ (K pi mu nu : ℝ) (gamma : Exponents),
    cobbDouglas K gamma 0 mu nu = 0 ∧
      cobbDouglas K gamma pi 0 nu = 0 ∧
      cobbDouglas K gamma pi mu 0 = 0) ∧
  (∀ (target K mu0 a b c : ℝ),
    0 < target → 0 < K → 0 < mu0 → 0 < a → 0 < c →
      Filter.Tendsto
        (requiredProduction target K mu0 a b c)
        (nhdsWithin 0 (Set.Ioi 0)) Filter.atTop)

theorem boundaryNonSubstitutabilityClaim_proved :
    BoundaryNonSubstitutabilityClaim := by
  constructor
  · intro K pi mu nu gamma
    exact Contracts.boundaryAnnihilationContract K pi mu nu gamma
  · intro target K mu0 a b c hTarget hK hmu ha hc
    exact Contracts.boundaryDivergenceContract
      target K mu0 a b c hTarget hK hmu ha hc

def FiniteShareElasticityClaim : Prop :=
  ∀ (r Y z : ℝ), 0 < Y →
    HasDerivAt (logTullockShare r Y)
        (r * (1 - tullockShareLogInput r Y z)) z ∧
      Filter.Tendsto (fun s : ℝ => r * (1 - s)) (nhds 0) (nhds r)

theorem finiteShareElasticityClaim_proved : FiniteShareElasticityClaim := by
  intro r Y z hY
  exact ⟨Contracts.finiteShareElasticityContract r Y z hY,
    Contracts.finiteShareElasticityLimitContract r⟩

def SmallShareApproximationClaim : Prop :=
  ∀ (leading P sPI sMU sNU eta : ℝ),
    0 < leading →
    P = leading * (1 - sPI) * (1 - sMU) * (1 - sNU) →
    0 ≤ eta → eta < 1 →
    0 ≤ sPI → sPI ≤ eta →
    0 ≤ sMU → sMU ≤ eta →
    0 ≤ sNU → sNU ≤ eta →
    0 ≤ Real.log leading - Real.log P ∧
      Real.log leading - Real.log P ≤ 3 * eta / (1 - eta)

theorem smallShareApproximationClaim_proved :
    SmallShareApproximationClaim := by
  intro leading P sPI sMU sNU eta hleading hP heta0 heta1
    hPI0 hPI hMU0 hMU hNU0 hNU
  exact Contracts.smallShareApproximationContract
    leading P sPI sMU sNU eta hleading hP heta0 heta1
      hPI0 hPI hMU0 hMU hNU0 hNU

def AggregateDiagonalClaim : Prop :=
  (∀ (K pi0 mu0 nu0 dPI dMU dNU t : ℝ) (gamma : Exponents),
    0 < pi0 → 0 < mu0 → 0 < nu0 →
    cobbDouglas K gamma
        (axisPath pi0 dPI t) (axisPath mu0 dMU t) (axisPath nu0 dNU t) =
      cobbDouglas K gamma pi0 mu0 nu0 *
        Real.exp (-(gamma.a * dPI + gamma.b * dMU + gamma.c * dNU) * t)) ∧
  (∀ (K pi0 mu0 nu0 dPI dMU dNU threshold : ℝ) (gamma : Exponents),
    0 < K → 0 < pi0 → 0 < mu0 → 0 < nu0 →
    0 < dPI → 0 < dMU → 0 < dNU → 0 < threshold →
    threshold < cobbDouglas K gamma pi0 mu0 nu0 →
    let rate := gamma.a * dPI + gamma.b * dMU + gamma.c * dNU
    let time := Real.log (cobbDouglas K gamma pi0 mu0 nu0 / threshold) / rate
    0 < time ∧
      cobbDouglas K gamma
          (axisPath pi0 dPI time)
          (axisPath mu0 dMU time)
          (axisPath nu0 dNU time) = threshold)

theorem aggregateDiagonalClaim_proved : AggregateDiagonalClaim := by
  constructor
  · intro K pi0 mu0 nu0 dPI dMU dNU t gamma hpi hmu hnu
    exact Contracts.aggregatePathContract
      K pi0 mu0 nu0 dPI dMU dNU t gamma hpi hmu hnu
  · intro K pi0 mu0 nu0 dPI dMU dNU threshold gamma
      hK hpi hmu hnu hdPI hdMU hdNU hthreshold hbelow
    exact Contracts.aggregateThresholdTimeContract
      K pi0 mu0 nu0 dPI dMU dNU threshold gamma
        hK hpi hmu hnu hdPI hdMU hdNU hthreshold hbelow

def DiagonalHittingTimesClaim : Prop :=
  ∀ (x01 threshold1 delta1 x02 threshold2 delta2 : ℝ),
    0 < x01 → 0 < threshold1 → threshold1 < x01 → 0 < delta1 →
    0 < x02 → 0 < threshold2 → threshold2 < x02 → 0 < delta2 →
    let time1 := hittingTime x01 threshold1 delta1
    let time2 := hittingTime x02 threshold2 delta2
    (0 < time1 ∧ axisPath x01 delta1 time1 = threshold1 ∧
      ∀ t, 0 ≤ t → axisPath x01 delta1 t = threshold1 → t = time1) ∧
    (0 < time2 ∧ axisPath x02 delta2 time2 = threshold2 ∧
      ∀ t, 0 ≤ t → axisPath x02 delta2 t = threshold2 → t = time2) ∧
    (time1 < time2 ↔
      Real.log (x01 / threshold1) / delta1 <
        Real.log (x02 / threshold2) / delta2)

theorem diagonalHittingTimesClaim_proved : DiagonalHittingTimesClaim := by
  intro x01 threshold1 delta1 x02 threshold2 delta2
    hx01 ht1 hb1 hd1 hx02 ht2 hb2 hd2
  exact Contracts.diagonalHittingTimesContract
    x01 threshold1 delta1 x02 threshold2 delta2
      hx01 ht1 hb1 hd1 hx02 ht2 hb2 hd2

def SmallCouplingOrderClaim : Prop :=
  ∀ (D : Fin 3 → ℝ) (A : Matrix3) (x0 threshold : Fin 3 → ℝ),
    (∀ k, 0 < x0 k) → (∀ k, 0 < threshold k) →
    (∀ k, threshold k < x0 k) → (∀ k, 0 < D k) →
    (∀ i j, i ≠ j →
      diagonalBaseTimes D x0 threshold i ≠
        diagonalBaseTimes D x0 threshold j) →
    let separation := threeTimeSeparation (diagonalBaseTimes D x0 threshold)
    0 < separation ∧
      ∃ epsilon0 : ℝ, 0 < epsilon0 ∧
        ∀ epsilon, |epsilon| < epsilon0 →
          ∃ radii times : Fin 3 → ℝ,
            IsThreeAxisLocalCrossingFamily
              D A x0 threshold epsilon separation radii times

theorem smallCouplingOrderClaim_proved : SmallCouplingOrderClaim := by
  intro D A x0 threshold hx0 hthreshold hbelow hD hdistinct
  exact Contracts.smallCouplingOrderPreservationContract
    D A x0 threshold hx0 hthreshold hbelow hD hdistinct

def FirstHitClaim : Prop :=
  ∀ (D : Fin 3 → ℝ) (A : Matrix3) (x0 threshold : Fin 3 → ℝ),
    (∀ k, 0 < x0 k) → (∀ k, 0 < threshold k) →
    (∀ k, threshold k < x0 k) → (∀ k, 0 < D k) →
    (∀ i j, i ≠ j →
      diagonalBaseTimes D x0 threshold i ≠
        diagonalBaseTimes D x0 threshold j) →
    ∀ H : ℝ, (∀ k, diagonalBaseTimes D x0 threshold k < H) →
    ∃ δ : ℝ, 0 < δ ∧ ∀ ε : ℝ, |ε| < δ →
      ∃ t : Fin 3 → ℝ, SameStrictOrder (diagonalBaseTimes D x0 threshold) t ∧
       ∀ k, 0 < t k ∧ t k < H ∧
         IsLeast {s : ℝ | 0 ≤ s ∧ thresholdResidual D A x0 threshold k s ε ≤ 0} (t k)

theorem firstHitClaim_proved : FirstHitClaim := firstCrossingBefore

def UnionClaim : Prop := ∀ u : ℝ, AttainableUnion u ↔ 11/16 ≤ u ∧ u ≤ 1

def currentPaperEntries : List Entry := [
  ⟨1, "def:protocol", "Scope and measurement protocol", .definition,
    "Contracts.protocolDefinitionContract", .definitional⟩,
  ⟨2, "hyp:h3", "Three-axis ontology H3", .hypothesis,
    "scope-only empirical ontology", .scopeOnly "held-out empirical ontology"⟩,
  ⟨3, "ax:continuity", "Continuity", .modelAxiom,
    "Contracts.continuityAssumptionContract", .modelAssumption⟩,
  ⟨4, "ax:monotonicity", "Strict coordinate monotonicity", .modelAxiom,
    "Contracts.strictMonotonicityAssumptionContract", .modelAssumption⟩,
  ⟨5, "ax:scaling", "Base-point-independent coordinate scaling", .modelAxiom,
    "Contracts.coordinateScalingAssumptionContract", .modelAssumption⟩,
  ⟨6, "thm:representation", "Cobb--Douglas characterization", .theorem,
    "Contracts.cobbDouglasCharacterizationContract",
    .proved CobbDouglasCharacterizationClaim cobbDouglasCharacterizationClaim_proved⟩,
  ⟨7, "prop:dimension-neutral", "Axiom economy and dimension neutrality", .proposition,
    "Contracts.dimensionNeutralRepresentationContract",
    .proved DimensionNeutralRepresentationClaim dimensionNeutralRepresentationClaim_proved⟩,
  ⟨8, "remark:scaling-empirical", "Empirical content of scaling", .remark,
    "scope-only empirical rejection rule", .scopeOnly "empirical interpretation"⟩,
  ⟨9, "prop:relaxation", "What changes when assumptions are relaxed", .proposition,
    "Contracts.relaxationDiagnosticsContract",
    .proved RelaxationDiagnosticsClaim Contracts.relaxationDiagnosticsContract⟩,
  ⟨10, "cor:nonsub", "Boundary annihilation and non-substitutability", .corollary,
    "Contracts.boundaryAnnihilationContract|Contracts.boundaryDivergenceContract",
    .proved BoundaryNonSubstitutabilityClaim boundaryNonSubstitutabilityClaim_proved⟩,
  ⟨11, "prop:tullock", "Finite-share elasticity", .proposition,
    "Contracts.finiteShareElasticityContract|Contracts.finiteShareElasticityLimitContract",
    .proved FiniteShareElasticityClaim finiteShareElasticityClaim_proved⟩,
  ⟨12, "prop:small-share", "Uniform small-share approximation", .proposition,
    "Contracts.smallShareApproximationContract",
    .proved SmallShareApproximationClaim smallShareApproximationClaim_proved⟩,
  ⟨13, "prop:aggregate-path", "Aggregate influence under diagonal decline", .proposition,
    "Contracts.aggregatePathContract|Contracts.aggregateThresholdTimeContract",
    .proved AggregateDiagonalClaim aggregateDiagonalClaim_proved⟩,
  ⟨14, "thm:diagonal", "Diagonal hitting times", .theorem,
    "Contracts.diagonalHittingTimesContract",
    .proved DiagonalHittingTimesClaim diagonalHittingTimesClaim_proved⟩,
  ⟨15, "thm:perturbation", "Robustness under small coupling", .theorem,
    "firstCrossingBefore",
    .proved FirstHitClaim firstHitClaim_proved⟩,
  ⟨16, "remark:perturbation-domain", "Domain of perturbation result", .remark,
    "scope-only domain interpretation", .scopeOnly "interpretive domain boundary"⟩,
  ⟨17, "def:regime", "Ex-ante dynamic regime", .definition,
    "Contracts.lockedDynamicRegimeDefinitionContract", .definitional⟩,
  ⟨18, "prop:union", "Sharp attainable union interval", .proposition,
    "union_range", .proved UnionClaim union_range⟩
]

def currentPaperClosed : List Entry :=
  currentPaperEntries.filter fun entry => entry.evidence.isClosed

def currentPaperUnfinished : List Entry :=
  currentPaperEntries.filter fun entry => entry.evidence.isUnfinished

def currentPaperScopeOnly : List Entry :=
  currentPaperEntries.filter fun entry => entry.evidence.isScopeOnly

def currentPaperLabels : List String := currentPaperEntries.map (·.label)

theorem currentPaper_count : currentPaperEntries.length = 18 := by decide
theorem currentPaper_all_closed : currentPaperClosed.length = 18 := by decide
theorem currentPaper_no_unfinished : currentPaperUnfinished.length = 0 := by decide
theorem currentPaper_scope_count : currentPaperScopeOnly.length = 3 := by decide
theorem currentPaper_labels_nodup : currentPaperLabels.Nodup := by decide

end

end InfluenceCapacity.CurrentPaper.Ledger
