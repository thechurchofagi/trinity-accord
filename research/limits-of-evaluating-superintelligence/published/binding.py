"""Same-commitment measurements. Exact probability checks."""
from collections import defaultdict
from fractions import Fraction as F
from itertools import product
from math import isqrt

J, f, b = 10, F(1, 10), F(9, 10)
honest = {(0, 0): 1 - f, (0, 1): f}
other = {(0, 0): 1 - 2 * f, (1, 0): f, (1, 1): f}
for law in (honest, other):
    assert sum(law.values()) == 1
    assert sum(e * mass for (x, e), mass in law.items()) == f
    assert sum((x ^ e) * mass for (x, e), mass in law.items()) == f
separate = b * (1 - (1 - 2 * f)**J)
assert separate > F("0.803")
print(f"Separate checks, loss lower bound={float(separate):.12f}")

# Finite example with independent tag noise, charging controls too.
nu, delta, n = F(1, 100), F(1, 10**14), 10**10
C, A = 20, 5
gamma, pi = 1 - 2 * nu, F(C * J, n)
root = isqrt(int(n * nu))
assert root**2 == n * nu
K = A * (1 + root)
service = 1 - F(1, C) - F(1, A**2) - n * delta
upper = 2 * pi * (K + 3) / ((1 - pi) * gamma) + n * delta
assert pi == F(2, 10**8) and K == 50005
assert service == F("0.9099") > b and upper < F("0.00215")
print(f"Independent noise, honest completion lower bound={float(service):.4f}")
print(f"Independent noise, loss upper bound={float(upper):.12f}")


def bit(p, value):
    return p if value else 1 - p


# Construct a joint law at each candidate matching mass v. In the honest
# law let (reference error, noise) have the other law's (report, noise).
for i in range(21):
    v = F(i, 1000)
    calibration, real = defaultdict(F), defaultdict(F)
    p_e = p_z = p_x = F(0)
    for x, e, z in product((0, 1), repeat=3):
        pe = F(1, 2) if x else (f - v / 2) / (1 - v)
        pz = F(1, 2) if x else (nu - v / 2) / (1 - v)
        mass = bit(v, x) * bit(pe, e) * bit(pz, z)
        p_e += e * mass
        p_z += z * mass
        p_x += x * mass
        calibration[x ^ e, z] += mass
        real[x ^ e, e ^ z] += mass
    assert sum(calibration.values()) == 1 and (p_e, p_z, p_x) == (f, nu, v)
    assert sum(prob for (y, z), prob in calibration.items() if y) == f
    assert all(real[y, tag] == calibration[y, y ^ tag]
               for y, tag in product((0, 1), repeat=2))

assert v == 2 * min(f, nu)
dependent = b * (1 - (1 - v)**J)
assert dependent > F("0.164")
print(f"Unrestricted dependence, u={v}, loss lower bound={float(dependent):.12f}")
