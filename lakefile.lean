import Lake

open Lake DSL

/-! Lake project for the Influence Capacity paper formalization. -/

package «InfluenceCapacity» where
  leanOptions := #[
    ⟨`pp.unicode.fun, true⟩,
    ⟨`autoImplicit, false⟩
  ]

require mathlib from git
  "https://github.com/leanprover-community/mathlib4.git" @ "v4.16.0"

@[default_target]
lean_lib «InfluenceCapacity» where
  roots := #[
    `InfluenceCapacity.CurrentPaper.PublicationRoot,
    `InfluenceCapacity.CurrentPaper.TheoremMap,
    `InfluenceCapacity.CurrentPaper.AxiomAudit,
    `InfluenceCapacity.CurrentPaper.SemanticMutationAudit
  ]
