"""Build nominal trees from menus and compute LPs without using the rank formula.
Requires scipy. For faster execution set OPENBLAS_NUM_THREADS=1.
"""
from functools import lru_cache
from itertools import combinations, product
from math import log
from scipy.optimize import linprog

if not __debug__:
    raise RuntimeError("Run with enabled assertions")


def divergence(p,q):
    return p*log(p/q)+(1-p)*log((1-p)/(1-q))


def evaluate(m,odd,u):
    n = 2*m+odd
    worlds = frozenset(range(n))
    X = frozenset(range(m))
    # X: 0,...,m-1 ; Z: m,...,2m-1 ; optional Y: 2m
    # Store the closest endpoint of each interval as the observation model.
    table = {}
    for i in worlds:
        for e in worlds:
            if m<=e<2*m and i==e:
                continue
            high = m+e if e<m else e-m if e<2*m else 2*m
            p = 0.5-u if e<m else 1/3
            table[i,e] = 1-p if i==high else p

    @lru_cache(None)
    def menu(C):
        return tuple(e for e in worlds if all((i,e) in table for i in C))

    @lru_cache(None)
    def shapes(B,C):
        if len(C)==1:
            return ((),)
        groups={}
        for i in sorted(B):
            groups.setdefault(tuple(table[i,e] for e in menu(C)),set()).add(i)
        if len(groups)>1:
            choices = [shapes(frozenset(g),C) for g in groups.values()]
            return tuple(tuple(x for child in children for x in child)
                         for children in product(*choices))
        return tuple(((B,C,j),)+child for j in sorted(C-B)
                     for child in shapes(B,C-{j}))

    @lru_cache(None)
    def rate(i,j,e):
        return divergence(table[i,e],table[j,e])

    def solve(nodes,weights):
        cols = [(p,e) for p,(_,C,_) in enumerate(nodes) for e in menu(C)]
        cost = [sum(weights.get(i,0) for i in nodes[p][0]) for p,e in cols]
        # In a split tree flattened in preorder, a previous node is an
        # ancestor iff its active group contains the present group.
        mat = [[-rate(min(B),j,e) if p<=t and B<=nodes[p][0] else 0
                for p,e in cols] for t,(B,C,j) in enumerate(nodes)]
        sol = linprog(cost,A_ub=mat,b_ub=[-1.0]*len(mat),method="highs")
        assert sol.success
        return sol.fun

    trees=shapes(X,worlds)
    # Permuting indices symmetrizes an optimal mean on X without increasing it.
    best=min(solve(t,{i:1/m for i in X}) for t in trees)
    point=min(solve(t,{0:1}) for t in trees)
    # Other root classes are singletons. Z and Y representatives suffice.
    others=[]
    for i in [m]+([2*m] if odd else []):
        others.append(min(solve(t,{i:1}) for t in shapes(frozenset({i}),worlds)))
    V,W=max([best]+others),max([point]+others)
    d=2*u*log((.5+u)/(.5-u))
    D=log(2)/3
    assert abs(V-((m+1)/(2*d)+1/D))<1e-7
    assert abs(W-(1/d+1/D))<1e-7
    print("n=%d  X-trees=%d  V=%.8f  W=%.8f  ratio=%.8f" %
          (n,len(trees),V,W,V/W),flush=True)


for m,odd in [(2,0),(2,1),(3,0)]:
    evaluate(m,odd,1/8)

# Section 3, test the finite-game floor by optimizing over initial actions.
# After a successful probe the game label identifies the type in this family.
for n in range(3,10):
    for k in range(2,n):
        actions=list(combinations(range(n),k))+[(i,) for i in range(n)]
        A=[[float(i not in a) for a in actions]+[-1] for i in range(n)]
        eq=[[1]*len(actions)+[0]]
        sol=linprog([0]*len(actions)+[1],A_ub=A,b_ub=[0]*n,
                    A_eq=eq,b_eq=[1],method='highs')
        assert sol.success and abs(sol.fun-(1-k/n))<1e-8
print("Finite risk-floor games passed: 28")
print("PASS")

