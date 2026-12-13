# Rare outcomes and the price of drift in sequential testing

TA-TR-2026-30 v1.0 · 2026-12-13 · [Zenodo edition](https://doi.org/10.5281/zenodo.25156333)

Hongju Liu is the author of record. OpenAI ChatGPT developed the arguments and prepared the manuscript, code and internal checks. This mathematical preprint has not been independently refereed or formally verified. No historical priority is claimed. It does not amend the Trinity Accord.

## Which costs are being compared?

Each policy must be reliable against the same unrestricted adaptive alternatives. We restrict the paths only when evaluating mean time. The hidden type and its set of correct answers stay fixed. All experiments are available. In [TA-TR-2026-29](https://doi.org/10.5281/zenodo.25148176) the comparison concerned a single policy versus pointwise policies under safety constraints. The two records are separate works.

## Where to check the proofs

1. Check the timing convention in Section 1 against the finite game in Sections 8–11. A full response vector is selected before the action for the time comparison. A block approximation must preserve the budget on admissible histories. Rounding path points separately can increase variation.
2. Compare the fixed-instance limit in Section 4 with the family in Section 7.2. In the latter the instance changes with the budget. At fixed positive stationary coefficient and unrestricted type count, three outcomes suffice to attain the factor with zeros. Full support retains the supremum. A common positive lower bound on probabilities changes this conclusion.
3. The bounds under a probability floor match in order under the size and difficulty assumptions of Theorem 2. Read the small-budget construction and the certificate search separately. The result gives neither optimal constants nor a uniform guarantee at a fixed nonzero error tolerance.
4. For the worked example compare the exact construction and the upper bound under the floor. The latter is an upper bound, not an observed ratio. These examples do not estimate the cost of testing a deployed AI system.

## Links to established methods

References [1–2] concern nonstationarity, [3] multiple correct answers, [4,6–8] adversarial or controlled testing, [5,9] expansion and parity search, and [11] information inequalities. See the article for bibliographic links and the hypotheses used. The related-work review is selective.

## Finite checks

Run the commands in README-LICENSE.txt before recompiling. Each Python file has an expected output with the same stem.

- audit_joint checks size restrictions, charge paths, erasure and entropy calculations, and the three-experiment numerical example.
- ordered checks finite stationary choices, adaptive prefixes and the approach to the support boundary.
- variation_bounds computes numerical enclosures and checks small certificate searches and stationary calibrations.
- variation_paths checks variation, survey windows, terminal likelihoods and allocation rounding on finite examples.
- erasure_check enumerates stopped histories under an interleaved policy, with and without support zeros.

None of these computations proves the general theorems. The source hash in AUDIT-RECEIPT.json predates DOI insertion. The SHA256SUMS.txt hashes refer to this edition.
