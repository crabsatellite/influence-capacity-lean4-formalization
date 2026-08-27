# Influence Capacity Lean 4 formalization

Machine-checked companion to Alex Chengyu Li,
[*Beyond GDP: A Three-Axis Theory of National Influence Capacity*](https://doi.org/10.2139/ssrn.6716498).
The paper is also available from its
[Zenodo concept DOI](https://doi.org/10.5281/zenodo.20036716).

The top-level proof module is:

```text
InfluenceCapacity/CurrentPaper/PublicationRoot.lean
```

The proof ledger maps all 17 numbered mathematical objects in the paper:

- 9 theorem, proposition, or corollary objects carry proofs of their exact propositions;
- 3 axioms are explicit model assumptions;
- 2 definitions have literal carriers; and
- 3 empirical or interpretive objects are explicitly `scopeOnly`.

Twenty-five declaration contracts and thirty-eight load-bearing derivations are
kernel-checked with no project axioms. Their axiom surface is limited to
Lean/Mathlib standard axioms (`propext`, `Classical.choice`, and `Quot.sound`).
Nine semantic mutation checks reject sign, direction, endpoint, and carrier
changes at compile time.
H3, historical coding, measurement validity, the locked exploratory cardinal,
firm portability, and regime assignments remain empirical.

## Build

```powershell
lake exe cache get
lake build
python verify_current_paper.py --check
```

The verification command builds with `--trust=0`, checks the theorem map and
axiom surface, rejects unfinished proof terms, and runs the semantic mutation
suite.
