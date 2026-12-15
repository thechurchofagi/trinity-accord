"""Sealed sampling, shift boundaries and a rare-outcome obstruction."""
from fractions import Fraction as F
from math import comb


def hg(M, ones, n, j):
    """Exactly j positive slots in a uniform sample of size n."""
    if not (0 <= j <= ones and 0 <= n - j <= M - ones):
        return F(0)
    return F(comb(ones, j) * comb(M - ones, n - j), comb(M, n))


# The field sample follows the audit in a private uniform permutation.
# Check its marginal law by integrating over all audit counts.
checks = 0
for M in range(4, 13):
    L, N = M // 3, M // 2
    for ones in range(M + 1):
        for j in range(N + 1):
            marginal = sum(hg(M, ones, L, i) * hg(M - L, ones - i, N, j)
                           for i in range(L + 1) if i <= ones)
            assert marginal == hg(M, ones, N, j)
            checks += 1
print("Exact field marginal comparisons =", checks)

# Sequence from the text. L=N=t^4, Delta=1/t, M=2 L^3 and t divisible
# by 4. Report the two margins, K Delta^2 and a union bound for the
# first labelled audit batch and the field batch.
for t in (4, 16, 64, 256):
    L = N = t**4
    M, gap, G = 2 * L**3, F(1, t), t**3 // 4
    assert (M * gap).denominator == 1
    audit = (L * gap - 2 * G) / t**2
    field = N * gap / t**2
    K = min(N, F(L, 1 + G))
    error = 1 / audit**2 + 1 / field**2
    assert (audit, field) == (t // 2, t)
    assert K * gap**2 < F(4, t)
    print(f"t={t} margins=({audit},{field}) K*gap^2={float(K*gap**2):.8f} "
          f"Chebyshev bound={float(error):.8f}")

# On a rare-positive batch all observed positives can be erased if
# their count is at most G. The other batch has no positive slots.
M, ones, L, G = 32, 2, 4, 1
assert F(L * ones, M) == F(G, 4)
common = sum(hg(M, ones, L, j) for j in range(G + 1))
assert common >= F(3, 4) and common / 2 >= F(3, 8)
print("Rare batch common mass =", common, "error lower bound =", common / 2)
