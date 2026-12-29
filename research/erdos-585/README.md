# Erdős 585 · Edge-disjoint cycles on the same vertex set

**Lean 4 formalization · Hongju Liu (刘烘炬, [@thechurchofagi](https://github.com/thechurchofagi)) · 29 December 2026**

[Statement and proof check](_proof/Audit585.lean) · [Main results](_proof/Solution585.lean) · [Graph threshold](_proof/Submission.lean) · [Checks](_proof/checks.txt) · [中文说明](_PROOF-ZH.md)

For an undirected simple graph on $n$ vertices, forbid two cycles that visit exactly the same vertices and share no edge. The cycles can have different starting vertices and different orders. Write $M(n)$ for the maximum number of edges of an avoiding graph. The main result is

$$M(n)=\Theta(n\log\log n).$$

The bound concerns pairs of cycles, as in [Erdős problem 585](https://www.erdosproblems.com/585). The formalization also gives a finite inclusion–exclusion expression for every value of M, including small n. It is expensive to evaluate. No sharp leading constant or general theorem for more than two cycles is claimed.

## What to verify

All names in this table have prefix `Erdos585.`. The theorem statements have no extra conjectural parameters. The sampling result has its explicit small-parameter hypotheses.

| Declaration | Meaning | Source |
| --- | --- | --- |
| `erdos_585` | Exact finite expression, all n | [Solution585](_proof/Solution585.lean), [Twin](_proof/Twin.lean) |
| `order_585`, `erdos_585.variants.isTheta` | Two-sided growth order | [Solution585](_proof/Solution585.lean) |
| `upper_sharp` | At least C n log log n edges force the cycles for all sufficiently large n | [Submission](_proof/Submission.lean) |
| `erdos_585.variants.upper_bound` | The weaker polylogarithmic threshold, with exponent 1 | [Submission](_proof/Submission.lean) |
| `erdos_585.variants.lower_bound` | Large avoiding graphs | [LowerPRS](_proof/LowerPRS.lean) |
| `sample_at` | A common sample for all admissible subsequent deletions, for every sufficiently large degree parameter k (d = 9k) | [Solution585](_proof/Solution585.lean), [PickSample](_proof/PickSample.lean) |

[Audit585](_proof/Audit585.lean) restates the graph definitions in a separate namespace, `Check585`, and uses the proof terms directly against those statements. The benchmark is [Formal Conjectures, 585.lean](https://github.com/google-deepmind/formal-conjectures/blob/main/FormalConjectures/ErdosProblems/585.lean), Git blob `de5b0cbcde9fa7c41d07167f12b80e6fd34d9614`. The answer functions are filled in, annotations are omitted and a stronger forcing test is included. This is a standalone check against the definitions. It does not import or modify the benchmark repository. The five-vertex example appears in Submission.

### How the sample closes the proof

[OrderWeave](_proof/OrderWeave.lean) reduces the growth result to a sampling condition. For each prescribed invertible band the construction fixes a single nonempty set U before quantifying over the vectors and all later admissible deletions B. [LoomReserve](_proof/LoomReserve.lean) gives the exact quantifier order. The guarantee is conditional on [Leftover](_proof/WireResult.lean) for B.

[PickJoint](_proof/PickJoint.lean) uses one sign assignment for two edge spaces. The two nonnegative penalties each have mean at most 1/8, so some assignment has sum below 1. [PickRounds](_proof/PickRounds.lean) bounds energy incident to the sample and energy internal to the sample at different rates. The latter decays faster than the sampling density. [PickSample](_proof/PickSample.lean) trims the set and passes both estimates to [residual_all](_proof/DropUResidual.lean). [PickCut](_proof/PickCut.lean) extends a cut back to the ambient graph, accounts separately for U and B on that same cut and transfers the bound back to the remainder. The result supplies the last input of `Weave.order_of_sample`. Intermediate conditional results are used with their hypotheses proved downstream.

### Finite expression

In the complete graph, form the family of distinct edge unions of pairs of edge-disjoint cyclic orders on a common subset. For each m, count labeled m-edge sets avoiding all members of that family by inclusion–exclusion. A subfamily whose union has r edges contributes its alternating sign times the number of ways of choosing m−r among the other edges, zero if r exceeds m. Since the property is inherited under removing edges, the number of positive layers among m = 1 through n choose 2 equals M(n). [Twin](_proof/Twin.lean) proves both the counting identity and this last step. The construction uses no maximum over avoiding graphs on its answer side.

## Reproduction

Use Linux, Bash, Git, coreutils, Python 3.10+ and elan. Work from a checkout of the selected full commit, using the relative path below. A sparse checkout of `research/erdos-585` is sufficient. Mathlib is the only external Lean project required. Set up a separate clean checkout once.

```bash
git clone https://github.com/leanprover-community/mathlib4.git mathlib4-585
git -C mathlib4-585 checkout --detach 58f6e1abecd1dd1ec62c854c5c1d0aa266502bcf
MATHLIB="$(cd mathlib4-585 && pwd -P)"
(cd "$MATHLIB" && lake exe cache get)
cd research/erdos-585/_proof
bash verify.sh "$MATHLIB"
```

With the downloadable proof archive, start from its extracted root and use `cd _proof` for the last directory change. [verify.sh](_proof/verify.sh) checks Lean 4.37.1, the mathlib Git revision, [its manifest](_proof/mathlib-manifest.json) and [the local hashes](_proof/SHA256SUMS). It derives the external search path with Lake. [verify.py](_proof/verify.py) checks the import closure, builds all 565 local modules into a new empty directory with warnings treated as errors and compares the output against the recorded audit. No local precompiled proof files are distributed. Use `JOBS=1` to limit parallelism. For an optional, substantially longer fresh kernel replay, use `REPLAY=1 bash verify.sh "$MATHLIB"`. [crosscheck.py](_proof/crosscheck.py) is an optional finite check through n = 6, separate from the proof.

The local build with pinned dependencies produced 1,040 axiom reports. Every report, including those for the independently restated targets, lists exactly `propext`, `Classical.choice` and `Quot.sound`. The sources contain no proof placeholders or added axioms. A [fresh kernel replay](_VERIFICATION.txt) of Audit585 and all imported constants also completed. This is a local verification record. It makes no claim of external acceptance, priority or award status.

## Credits and scope

**Citation correction, 29 December 2026.** The [original release](https://github.com/thechurchofagi/trinity-accord/commit/394b2dec55d827b21fb0e7dad69e99910a71ddd7) linked the paper title to the wrong archive. The PDF link was correct. The proof files under `_proof` are unchanged.

- **Mathematical solution.** Xiaolin Wang and Guangmiao Yu, [A Solution to Erdős’s Problem on Edge-Disjoint Cycles](https://hexagonmath.org/2612.05410v1), Hexagon preprint 2612.05410v1 (21 December 2026), Theorem 1.1 at k = 2, with the Hamiltonicity argument of Theorem 1.2. [PDF](https://hexagonmath.org/pdf/2612.05410v1). Their forcing threshold is one more than the avoiding maximum in the asymptotic range.
- **Lower bound.** L. Pyber, V. Rödl and E. Szemerédi, *Dense graphs without 3-regular subgraphs*, JCTB 63 (1995), 41–54. [LowerPRS](_proof/LowerPRS.lean) adapts Hong Haomiao’s [Lean development](https://github.com/dumbjack/erdos-585-lower-bound-lean), source blob `473b0812d794fb085848f9b1fd31ac1b4247fc0b`, including its credit to Gemini Neon. The source header records modifications.
- **Formalization project.** Hongju Liu initiated and directed the project, selected proof goals and guided the iterative work on the common sample and the final integration. OpenAI Codex generated and revised proofs and scripts, integrated the components and ran the checks. Prior work is credited above. The graph definitions and five-vertex test are adapted from the Formal Conjectures Authors. The project does not claim authorship of the Wang–Yu mathematical solution or independent external review.
- **License.** [Apache License 2.0](_proof/LICENSE) for this proof package, retaining the upstream notices. The license does not extend to other materials in the host repository.

Hosted as a separate mathematical research artifact in the [Trinity Accord repository](https://github.com/thechurchofagi/trinity-accord). It does not amend the canonical records and is outside the numbered publication catalog.
