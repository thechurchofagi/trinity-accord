"""Conflict, permission and hazard examples. Run with Python 3.9+."""
from fractions import Fraction as F
from itertools import combinations
from math import prod, sqrt


def conflicts(decisions):
    for size in range(2, len(decisions) + 1):
        for group in combinations(decisions, size):
            if not set.intersection(*(decisions[i] for i in group)):
                yield group


# The ambiguous state has the full Bernoulli interval. Its upper endpoint
# simultaneously maximizes affinity in every conflict in this example.
groups = list(conflicts({1: {"a"}, 2: {"a"}, 3: {"b"}}))
assert groups == [(1, 3), (2, 3), (1, 2, 3)]
support = {1: {0}, 2: {0, 1}, 3: {1}}
for group in groups:
    # Empty common support forces zero affinity. Otherwise all rows can
    # put unit mass on a common symbol, attaining affinity one.
    shared = set.intersection(*(support[i] for i in group))
    rate_over_time = int(not shared)
    assert rate_over_time == (0 if group == (2, 3) else 1)
    print("Conflict", group, "R_U/T =", rate_over_time)

# Screening and a state-dependent prohibition. The second entry is the
# live row for the perfect test, which kills with certainty in state 3.
rows = {1: ((2/3, 1/3), (1, 0)), 2: ((2/3, 1/3), (0, 1)),
        3: ((1/3, 2/3), (0, 0))}


def rate(group, test, deadline):
    live = [rows[i][test] for i in group]
    affinity = sum(prod(t) ** (1 / len(group)) for t in zip(*live))
    return (1 - affinity) / (1 / deadline + sum(1 - sum(p) for p in live))


for T in (100, 1000, 10000):
    values = [max(rate(g, e, T) for e in range(2))
              for g in conflicts({i: {i} for i in rows})]
    assert min(values) > 0.05 * T
    print(f"Permission example T={T}, R={min(values):.8f}")

# Sharpness family. Recompute affinity from the two live rows and
# the chance of an incident before the first s live outputs.
for s in (10, 100, 1000):
    survival = F(s - 1, s)
    p = (survival / 3, 2 * survival / 3)
    affinity = sum(sqrt(x * y) for x, y in zip(p, reversed(p)))
    assert abs(affinity - float(survival) * 2 * sqrt(2) / 3) < 1e-14
    R = (1 - affinity) / (2 / s + 1 / s**2)
    loss = 1 - survival**s
    assert loss > F(1, 2)
    print(f"Hazard family s={s}, R/s={R/s:.8f}, incident={float(loss):.8f}")

# Replaying a single bit gives only two possible histories at any length.
a, b = F(1, 3), F(2, 3)
assert (min(a, b) + min(1 - a, 1 - b)) / 2 == F(1, 3)
print("Replayed-bit Bayes error = 1/3")
