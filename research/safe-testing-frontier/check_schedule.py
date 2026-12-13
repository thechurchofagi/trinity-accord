"""Independent finite checks of Lemma 4 and the gate/target reduction.
Only the standard library is needed. Run without -O.
"""
from collections import Counter
from itertools import permutations
from random import Random

if not __debug__:
    raise RuntimeError("Run with enabled assertions")

counts = Counter()


def schedule(n, edges, exhaustive=False):
    # Use all vertices as possible targets. This is stronger than using a subset.
    universe = (1 << n) - 1
    marked = 0
    first, second = [], []
    for size, selected in [(3,first),(2,second)]:
        for e in edges:
            if (e & ~marked).bit_count() >= size:
                selected.append(e)
                marked |= e
    h, b, s = len(first), len(second), (universe ^ marked).bit_count()
    assert 3*h+2*b+s <= n
    designated = {1<<i: next(e for e in edges if e & (1<<i)) for i in range(n)}
    if s <= h:
        counts['shuffle all'] += 1
        fixed, shuffled = [], first + second + [e for x,e in designated.items() if not x & marked]
    else:
        counts['large first'] += 1
        fixed, shuffled = first, second
    alpha, beta = len(fixed), len(shuffled)
    assert 4*alpha+2*beta <= n
    M = 0
    for e in fixed:
        M |= e
    for x in designated:
        # Check every possible choice of designated incident edge in the
        # second schedule. Either done now or one fixed list position suffices.
        for e in (edges if s>h else [designated[x]]):
            if not x&e:
                continue
            assert x&M or not e&~(M|x) or any((z&x) or not e&~(M|z|x) for z in shuffled)
    if not exhaustive:
        return
    # Directly measure success times and compare the whole CDF with the rank CDF.
    cdf = [[0]*(alpha+beta+1) for x in designated]
    norders = 0
    for order in permutations(shuffled):
        norders += 1
        a = 0
        for t,e in enumerate([0]+fixed+list(order)):
            a |= e
            for i,(x,d) in enumerate(designated.items()):
                if x&a or not d&~(a|x):
                    cdf[i][t] += 1
    counts['permutations'] += norders
    for row in cdf:
        assert row[-1] == norders
        for t in range(alpha,alpha+beta+1):
            assert row[t]*beta >= (t-alpha)*norders


for n in range(1,5):
    limit = (1<<n)-1
    for family in range(1,1<<limit):
        edges = [j+1 for j in range(limit) if family >> j & 1]
        union = 0
        for e in edges:
            union |= e
        if union != limit:
            continue
        counts['exhaustive families'] += 1
        schedule(n, edges, True)

rng = Random(130226)
for test in range(4000):
    n = rng.randint(5,40)
    edges = [sum(1<<i for i in rng.sample(range(n),rng.randint(1,min(8,n))))
             for _ in range(rng.randint(1,n))]
    for i in range(n):
        if not any(e>>i&1 for e in edges):
            edges.append((1<<i) | (1<<rng.randrange(n)))
    rng.shuffle(edges)
    schedule(n,edges,test<100 and n<=12)
    counts['seeded families'] += 1

# Generate ordered deletion lists, allowing a type to serve both roles.
# Check availability of every comparison coordinate in every free-check case.
for trial in range(3000):
    n = rng.randint(8,30)
    k = rng.randint(6,n)
    B = set(range(k))
    rows = []
    for i in range(k):
        F = {i} | set(rng.sample(sorted(B-{i}),rng.randint(0,3)))
        eligible = sorted((set(range(n))-B) | (F-{i}))
        D = rng.sample(eligible,rng.randint(0,len(eligible)))
        rows.append((i,D,F))
    G = set().union(*(set(D) for _,D,_ in rows))
    covered = set()
    for i,D,F in rows:
        E = set(D) | ({i}-G)
        covered |= E
        assert E & B <= F
        for j in E & B:
            already = (E-{j}) & G
            needed = D[:D.index(j)] if j in G else D
            counts['gate checks' if j in G else 'target checks'] += 1
            assert set(needed)<=already and j not in already
            # A row safe after deleting A is available whenever A is gone.
            safe = set(range(n))-set(needed)
            assert (set(range(n))-already) <= safe
    assert covered == B|G

# Check the scalar envelope over all decompositions up to 150 vertices.
for n in range(1,151):
    for h in range(n//3+1):
        for b in range((n-3*h)//2+1):
            s = n-3*h-2*b
            alpha,beta = (0,h+b+s) if s<=h else (h,b)
            assert 4*alpha+2*beta <= n
            for q in (50,95,100):
                assert 200*alpha+2*q*beta <= q*n
            counts['scalar decompositions'] += 1

for name in sorted(counts):
    print(name,counts[name])
print("PASS")

