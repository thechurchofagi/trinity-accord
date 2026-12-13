"""Regressions for Sections 9 and 10. Python 3.11+, no -O."""
from fractions import Fraction as Q
from itertools import permutations
from math import factorial

if not __debug__:
    raise RuntimeError("Enable assertions")


def check(m, odd):
    xs = [('X', j) for j in range(m)]
    zs = [('Z', j) for j in range(m)]
    worlds = xs + zs + ([('Y', 0)] if odd else [])
    rows = [('s', j) for j in range(m)] + [('t', j) for j in range(m)]
    if odd:
        rows += [('y', 0)]

    def law(e, w):
        kind, j = e
        if kind == 't' and w == zs[j]:
            return None
        return int(w == ({'s': 'Z', 't': 'X', 'y': 'Y'}[kind], j))

    def differs(w, v):
        return {e for e in rows if None not in (law(e,w),law(e,v))
                and law(e,w) != law(e,v)}

    for i, x in enumerate(xs):
        assert differs(x,zs[i]) == {('s', i)}
        for w in worlds:
            if w != zs[i]:
                assert ('s', i) in differs(w,zs[i])
            if w not in [x,zs[i]]:
                assert ('t', i) in differs(w,x)
        for j, other in enumerate(xs):
            if i != j:
                assert differs(x,other) == {('t', i),('t', j)}
    for mask in range(1 << m):
        active = [x for i,x in enumerate(xs) if not mask >> i & 1]
        protected = xs + [zs[x[1]] for x in active]
        safe = {e for e in rows if all(law(e,w) is not None for w in protected)}
        assert len({tuple(law(e,x) for e in safe) for x in active}) <= 1
        for x in active:
            assert {e for e in safe if law(e,x) != law(e,zs[x[1]])} == {('s',x[1])}
    return 1 << m


count = 0
for m in range(1, 10):
    count += sum(check(m, odd) for odd in (False,True))
    total = [0]*m
    for order in permutations(range(m)):
        for pos,i in enumerate(order,1):
            total[i] += pos
    assert all(Q(x,factorial(m)) == Q(m+1,2) for x in total)
    for ratio in [Q(1),Q(1,10),Q(1,10000)]:
        assert (Q(m+1,2)+ratio)/(1+ratio) == 1+Q(m-1,2)/(1+ratio)
print("Row and subset checks passed:",count,"protected configurations")
print("Permutation checks passed:", sum(factorial(i) for i in range(1,10)), "orders")
for m,q in [(4,3),(5,5),(10,7)]:
    delta = Q(1,10**6)
    print("Finite lower bound, m =",m,"q =",q,"delta =",delta,
          ":",q*Q(m+1,2)*max(0,1-m*delta*(1+3**(q-1))))
