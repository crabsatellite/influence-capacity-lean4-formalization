# Beyond GDP

Lean 4 source for the three-axis theory of national influence capacity.

[Paper archive](https://doi.org/10.5281/zenodo.20036716) · [SSRN 6716498](https://papers.ssrn.com/sol3/papers.cfm?abstract_id=6716498)

## Reproduce the current checks

Install the Lean 4.16.0 toolchain specified here. Keep lake-manifest.json unchanged. From this directory use Python 3.10 or later.

```
lake exe cache get
python verify_current_paper.py --check
```

This builds the current root, checks the expected file and declaration lists and reads the axioms of 31 named declarations. A subsequent local replay can use `python verify_current_paper.py --check --cache-only`. The script compares both source and compiled module hashes with a successful local run. This convenience check assumes a trusted local build. Earlier source-bound caches belong to the earlier releases.

## Scope

The 18 ledger items include definitions, model assumptions and three scope statements alongside mathematical results. A ledger entry does not turn an empirical interpretation into a mathematical proof. In particular, no theorem selects the number or economic meaning of the input axes.

- Representation and Contracts check scaling on the positive orthant. The finite-dimensional proof needs no continuity hypothesis.
- AnalyticCore covers the logarithmic derivatives and finite-share approximation to the product of conditional marginal probabilities.
- FirstCrossing extends the local zero argument to least crossing times before a specified horizon using a compact interval and a negative derivative.
- SemanticMutationAudit checks the full attainable range of the union probability from eight nonnegative cell probabilities, the elasticity obstruction and the effect of a fixed time gap.

The paper explains the measurement choices, the interpretation of assumptions, and which statements each calculation supports. The quantitative national application is a separate work.

MIT licence for the author's source. Dependency licences remain with the original projects.