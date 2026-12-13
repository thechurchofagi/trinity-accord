"""Test the abstract schedules in Section 8, independently of statistical laws."""
from itertools import product, combinations
from random import Random

if not __debug__:
    raise RuntimeError("Enable assertions")


def subsets(s, limit):
    return [set(t) for k in range(min(len(s),limit)+1) for t in combinations(sorted(s),k)]


def check(n, options, deleted):
    k = len(options)
    B = set(range(k))
    F, D = zip(*options)
    left = B.copy()
    chosen = []
    for i in range(k):
        assert i in F[i] and len(F[i]) <= 3
        assert i not in D[i] and D[i] & B <= F[i]
        if len(F[i] & left) >= 2:
            chosen.append(i)
            left -= F[i]
    h, s = len(chosen), len(left)
    assert 2*h+s <= k
    assert set.union(*(F[i] for i in chosen+sorted(left))) == B
    assert all(not D[i] & left for i in chosen+sorted(left))
    gone = deleted.copy()
    a = 0
    for i in chosen:
        a += int(bool(D[i]-gone))
        gone.update(D[i])
    ell = 0
    for i in sorted(left):
        if len(D[i]-gone) >= 2:
            gone.update(D[i])
            ell += 1
    buckets = {}
    for i in sorted(left):
        rem = D[i]-gone
        if rem:
            assert len(rem) == 1
            buckets.setdefault(next(iter(rem)), []).append(i)
    assert not gone & left
    for gate, group in buckets.items():
        after = gone | D[group[0]]
        assert gate in after and all(D[i] <= after for i in group)
    assert len(buckets) <= n-s-a-2*ell
    # Twice the two expected-cost bounds, excluding completion of a hit.
    first, second = h+s+1, 2*(a+ell)+len(buckets)+1
    assert second <= n-s+h+1
    assert 4*min(first,second) <= 2*k+n+4
    return int(ell>0), int(a<h), int(any(len(v)>1 for v in buckets.values()))


total = 0
for k,n in [(2,4),(3,4),(4,4)]:
    B = set(range(k))
    ext = set(range(k,n))
    menus = [[(f|{i},d) for f in subsets(B-{i},2)
              for d in subsets(f|ext,n)] for i in range(k)]
    for opts in product(*menus):
        for gone in subsets(ext,n):
            check(n,opts,gone)
            total += 1
print("Exhaustive small configurations:",total)

rng = Random(281213)
events = [0,0,0]
for trial in range(6000):
    k = rng.randrange(8,49)
    n = k+rng.randrange(1,33)
    ext = list(range(k,n))
    opts = []
    for i in range(k):
        f = set(rng.sample([j for j in range(k) if j!=i],rng.randrange(3)))
        d = {j for j in sorted(f) if rng.randrange(2)}
        d.update(rng.sample(ext,rng.randrange(min(5,len(ext))+1)))
        opts.append((f|{i},d))
    gone = {i for i in ext if rng.randrange(5)==0}
    events = [a+b for a,b in zip(events,check(n,opts,gone))]
assert all(events)
print("Seeded larger systems:",trial+1)
print("Systems exercising multi-deletion, free selected prefix, shared bucket:",*events)
