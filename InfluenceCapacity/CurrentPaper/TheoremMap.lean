import InfluenceCapacity.CurrentPaper.SemanticMutationAudit
import InfluenceCapacity.CurrentPaper.Status

open InfluenceCapacity.CurrentPaper

/-! ## Definition 1: scope and measurement protocol. -/
#check MeasurementProtocol
#check Contracts.protocolDefinitionContract

/-! ## Hypothesis 2: H3 remains empirical and has no kernel producer. -/

/-! ## Axioms 3--5: exact model-assumption carriers. -/
#check ScalarAggregatorAssumptions
#check Contracts.continuityAssumptionContract
#check Contracts.strictMonotonicityAssumptionContract
#check Contracts.coordinateScalingAssumptionContract

/-! ## Theorem 6: Cobb--Douglas characterization. -/
#check dimensionScalingFactor_pos
#check dimensionScalingFactor_strict
#check dimensionScalingFactor_mul
#check strictMono_additive_linear
#check strictMono_multiplicative_power
#check dimension_factorization
#check dimensionNeutralRepresentation_unique
#check scalarAggregatorRepresentation_unique
#check Contracts.cobbDouglasCharacterizationContract

/-! ## Proposition 7: axiom economy and arbitrary finite dimension. -/
#check DimensionNeutralAssumptions
#check Contracts.dimensionNeutralRepresentationContract

/-! ## Proposition 9: five assumption-relaxation diagnostics. -/
#check zeroExponent_scalingWitness
#check negativeExponent_scalingWitness
#check additiveAggregator_not_coordinateScaling
#check paretoOrder_not_scalarRepresentable
#check exists_discontinuous_additive
#check exists_nonregular_multiplicative
#check Contracts.relaxationDiagnosticsContract

/-! ## Corollary 10: formalized boundary component. -/
#check cobbDouglas
#check cobbDouglas_zero_pi
#check cobbDouglas_zero_mu
#check cobbDouglas_zero_nu
#check Contracts.boundaryAnnihilationContract
#check requiredProduction
#check requiredProduction_cobbDouglas_level
#check requiredProduction_tendsto_atTop
#check Contracts.boundaryDivergenceContract

/-! ## Proposition 11: finite-share elasticity. -/
#check tullockShareLogInput
#check logTullockShare
#check logTullockShare_hasDerivAt
#check Contracts.finiteShareElasticityContract
#check finiteShareElasticity_tendsto_nominal
#check Contracts.finiteShareElasticityLimitContract

/-! ## Proposition 12: uniform small-share approximation. -/
#check smallShareLogCorrection
#check neg_log_one_sub_nonneg
#check neg_log_one_sub_le_ratio
#check smallShareLogCorrection_bounds
#check uniformSmallShareLogError
#check Contracts.smallShareApproximationContract

/-! ## Proposition 13: diagonal aggregate path. -/
#check axisPath
#check logCoordinateInfluence
#check logCoordinateInfluence_eq_cobbDouglas
#check logCoordinateInfluence_diagonal
#check cobbDouglas_diagonal
#check Contracts.aggregatePathContract
#check aggregatePath_at_threshold
#check Contracts.aggregateThresholdTimeContract

/-! ## Theorem 14: formalized hitting-time formula component. -/
#check hittingTime
#check axisPath_at_hittingTime
#check Contracts.hittingTimeFormulaContract
#check axisPath_strictAnti
#check axisPath_crossesExactlyOnce
#check Contracts.diagonalCrossingUniquenessContract
#check diagonalCrossingOrder_iff
#check Contracts.diagonalCrossingOrderContract
#check Contracts.diagonalHittingTimesContract
#check hittingTime_hasDerivAt_initial
#check hittingTime_hasDerivAt_threshold
#check hittingTime_hasDerivAt_decay
#check Contracts.hittingTimeSensitivityContract

/-! ## Theorem 15: strict crossing-order preservation under small coupling. -/
#check coupledGenerator
#check matrixTrajectory
#check Contracts.coupledDynamicsDefinitionContract
#check matrixTrajectory_zero
#check thresholdResidual_hasStrictDerivAt_time
#check continuous_thresholdResidual
#check continuous_trajectoryTimeDerivative
#check trajectoryTimeDerivative_at_diagonalCrossing
#check matrixTrajectory_localCrossing_stable
#check matrixTrajectory_threeAxis_order_stable
#check Contracts.smallCouplingOrderPreservationContract

/-! ## Definition 17: ex-ante dynamic regime. -/
#check DynamicRegime
#check LockedDynamicRegime
#check Contracts.dynamicRegimeDefinitionContract
#check Contracts.lockedDynamicRegimeDefinitionContract

/-! ## Load-bearing displayed mechanism derivations. -/
#check tullockShare_factorization
#check threeContestProduct_factorization
#check Contracts.tullockMechanismFactorizationContract
#check dependentLogProduct_hasDerivAt
#check Contracts.dependenceElasticityContract

#check Ledger.currentPaperEntries
#check Ledger.currentPaper_status_gate

open InfluenceCapacity.CurrentPaper
#check union_range
#check nonidentification
#check elasticity_row_test
#check diagonal_gap_protected
#check firstCrossingOrder
#check firstCrossingBefore
