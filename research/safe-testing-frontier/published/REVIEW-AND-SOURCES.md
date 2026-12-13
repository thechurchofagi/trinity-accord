# Sharp limits of safe sequential testing under adaptive responses

TA-TR-2026-29 v1.0 issued on 2026-12-13. [Zenodo edition](https://doi.org/10.5281/zenodo.25148176). This follows [TA-TR-2026-28](https://doi.org/10.5281/zenodo.25146932). The two DOIs identify different papers. Hongju Liu is the author of record. OpenAI ChatGPT developed the mathematical arguments and prepared the manuscript and checks. No independent review, formal verification or priority is claimed. This work does not amend the Trinity Accord.

## Related work and scope

The fixed-law trees and mean lower-bound family come from [1]. Sections 7–9 address the open asymptotic coefficient and go beyond the mean. Section 3 concerns overlapping response sets. The exact time theorem has narrower assumptions. Section 12 studies the threshold over uncovered groups under conditional Huber mixtures. The binary likelihood method, Huber model and maximal leakage are established concepts. See references [2], [3] and [12]–[14]. Reference [15] compares error exponents for a fixed-budget Gaussian problem. Our objectives compare time under a common failure constraint. The targeted review of this literature does not establish historical priority.

## What to audit first

1. Read the scheduling lemma on pages 10–11 and the mapping on pages 12–13. The key edge is the deletion set together with the target only if it never serves as a deletion index. In particular a target inside the union of deletion sets needs a designated prefix that deletes it. When only that target remains protected in the prefix, the free comparison may look only at coordinates available before that deletion. Changing this rule can invalidate the proof.
2. Check that the coupling on pages 7–9 uses just one reference source for each response set. Pair-dependent alternatives are allowed because the error budget holds universally. Without condition (1) the paper gives a sandwich, without claiming equality.
3. Inspect the order of limits on pages 14–16. The floor and the time are different objects. At q=1 the deadline allows a vanishing probability of overrun. The normalized ratio uses the worst pointwise optimum. It is not a maximum of typewise ratios.
4. Read the contamination result on pages 18–20 separately. It assumes a mixture neighborhood at each history. It is not a fixed quota of altered samples. Its rate bound is uniform as the margin shrinks, while the sharp coefficient theorem uses the fixed-model limit first.

## Reproduce

Use Python 3.12 with assertions enabled. The reference run used SciPy 1.17.0 and the HiGHS backend. The schedule check needs only Python. Run from the unpacked directory.

~~~sh
sha256sum -c SHA256SUMS.txt
python3 check_schedule.py | diff -u schedule-results.txt -
OPENBLAS_NUM_THREADS=1 python3 check_menus.py | diff -u menu-results.txt -
python3 check_margin.py | diff -u margin-results.txt -
~~~

Use XeLaTeX twice on safe-testing-frontier-v1.0.tex to rebuild the article. Recompilation can change PDF metadata and bytes. Verify checksums before rebuilding. The source requires standard LaTeX packages listed in the preamble.

## What the computations check

- The schedule program checks every covering family of distinct nonempty edges on up to four labeled vertices in a fixed enumeration order. It enumerates scheduled permutations, checks marginal completion distributions, samples larger systems and tests the two distinct free-check cases. It does not exhaust every greedy order or every statistical model.
- The menu program generates the branching shapes from the safe menu and response equalities. For each X-subtree it optimizes its mean and a pointwise objective by linear programming. Symmetry of this specific family permits reduction of the minimax objective to an average and one representative per other root-class orbit. The three instances have 8, 80 and 5,760 X-subtrees. It also solves 28 elementary games for the pairwise-feasibility example.
- The margin program compares the common-distribution threshold against a separate linear feasibility formulation for 500 seeded channels. It checks likelihood inequalities on constructed alternatives and enumerates every uncovered subset in 18 nominal families.
- Floating-point results can vary in their last digits by solver version. Exact integer or rational arithmetic is used where indicated by the code.

The scripts are finite consistency checks. None proves the asymptotic theorems, certifies historical novelty, or validates assumptions about a deployed system.
