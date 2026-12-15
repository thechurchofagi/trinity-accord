"""Private clues and erasures. All inequalities use exact rational numbers."""
from fractions import Fraction as F
from math import comb, factorial

# Rows indexed by tests, columns by clues. Lower witness: uniform tests.
# Upper witness: designate only y+1 on observing clue y.
for name, weights, optimum in (("A", (98, 1, 1), F(1, 100)),
                               ("B", (98, 2, 0), F(0))):
    K = [[F(weights[(y - e) % 3], 100) for y in range(3)] for e in range(3)]
    guess = sum(max(column) for column in zip(*K)) / 3
    guaranteed = sum(min(column) for column in zip(*K)) / 3
    hit = [sum(K[e][y] for y in range(3) if (y + 1) % 3 == e)
           for e in range(3)]
    assert guess == F(98, 100) and guaranteed == max(hit) == optimum
    print(f"Channel {name} best guess={guess} p*={guaranteed}")

# Enumerate all stopping lengths on blank histories for small examples.
checks = 0
for p in (F(0), F(1, 100), F(1, 3), F(3, 4), F(1)):
    for d in (F(0), F(1, 2), F(1, 10), F(1)):
        q = 1 - d
        for B in range(11):
            losses = []
            incident = 0
            for n in range(31):
                tail = sum(comb(n, j) * p**j * (1 - p)**(n - j)
                           for j in range(min(n, B) + 1))
                losses.append(incident + q**n * tail / 2)
                incident += d * q**n * tail
                assert min(losses) == min(losses[0], losses[-1])
                checks += 1
print("Endpoint comparisons =", checks)

d, p, target = F(1, 10**6), F(1, 100), F(96, 10000)
q = 1 - d
D = {B: 1 - (q*p / (d + q*p))**(B+1) for B in (95, 96)}
assert D[95] < F("0.009554") < target < F("0.009652") < D[96]
for B in D:
    print(f"B={B} unlimited waiting incident probability={float(D[B]):.12f}")


def exp_lower(z):
    return sum(z**j / factorial(j) for j in range(60))


# Positive partial sums lower-bound exp(z) for z>0.
mean = 20000 * p
assert exp_lower(mean * (1 - 95 / mean)**2 / 2) > 10**10
xi = F(1, 20)
assert exp_lower(2 * 3000 * xi**2) > 24 * 10**5
total = D[95] + F(1, 2 * 10**10) + F(1, 10**5)
assert total < target
print(f"95 erasures including audit, upper bound={float(total):.12f}")
