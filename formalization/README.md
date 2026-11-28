# Lean verification of the real zero set

[QuarticWitness.lean](lean/QuarticWitness.lean) defines the displayed sum of nine squares as a function on ten real coordinates. Lean proves that its real zero set has cardinality 1,152, that each zero is isolated in the product topology, and that 1,152 exceeds 2¹⁰.

## How the count is proved

1. Nonnegativity of the squares makes the sum zero exactly when each of the nine coordinate square equations holds.
2. The first radicand forces 0 ≤ t ≤ 8. For i = 1,…,8 the i-th radicand excludes the open interval (i−1,i). Consequently t is one of nine integral slices.
3. The code proves at each slice that every radicand is nonnegative and exactly seven are positive. It constructs the point from its slice and seven choices of signs using real square roots. Positivity distinguishes the two roots; the zero radicands force zero coordinates. Every real solution recovers its sign choices. This gives an explicit equivalence of types, from which the cardinality and isolation follow.

The function uses one real variable t and nine indexed real coordinates. Its formula is exactly the evaluation in the paper. The formalization does not calculate total degree in a multivariate polynomial ring, define the extremal maximum, verify the real-radical or complex-algebra statements, or prove the general family.

## Replay

Use the Lean release in [lean-toolchain](lean-toolchain) and the pinned mathlib revision in [lakefile.toml](lakefile.toml). With those dependencies installed, run `python3 formalization/verify.py` from the repository root. The [workflow](../.github/workflows/lean.yml) prepares those exact dependencies and checks the four reported declarations against the standard axiom set.

The [Aristotle request](aristotle/REQUEST.md) and [feasibility note](FORMALIZATION_FEASIBILITY_AND_DEPENDENCIES.md) predate this formalization. The checked declaration `polynomial_witness` constructs nine polynomials in `MvPolynomial (Fin 10) ℝ` with total degrees at most two, forms their sum of squares of total degree at most four, and proves that its evaluation on the ten real coordinates is exactly the function counted above. Thus the witness belongs to the sum-of-squares class in the conjecture. The general even-degree family and complex ideal structure use the ordinary proofs in the paper.

The original DOI archive records the August release.
