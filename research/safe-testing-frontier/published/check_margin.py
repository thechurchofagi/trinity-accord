"""Exact and LP-based tests of the contamination margin formulas in Section 12."""
from fractions import Fraction as F
from random import Random
from itertools import combinations
from math import log
from scipy.optimize import linprog

if not __debug__:
    raise RuntimeError("Enable assertions")


def threshold(rows):
    M = sum(max(row[t] for row in rows) for t in range(len(rows[0])))
    return 1-1/M


def independently_optimize(rows):
    # Unknowns are a common response vector r and contamination epsilon.
    s = len(rows[0])
    A, b = [], []
    for row in rows:
        for t,p in enumerate(row):
            line = [0]*(s+1)
            line[t] = -1
            line[-1] = -float(p)
            A.append(line)
            b.append(-float(p))
    result = linprog([0]*s+[1],A_ub=A,b_ub=b,A_eq=[[1]*s+[0]],b_eq=[1],
                     bounds=(0,1),method='highs')
    assert result.success
    return result.fun


rng = Random(54228)
for trial in range(500):
    s = rng.randint(2,7)
    rows = []
    for i in range(rng.randint(2,9)):
        v=[rng.randint(0,8) for _ in range(s)]
        if sum(v)==0:
            v[0]=1
        rows.append([F(x,sum(v)) for x in v])
    crit = threshold(rows)
    assert abs(float(crit)-independently_optimize(rows))<1e-8
    if not crit:
        continue
    r = [(1-crit)*max(col) for col in zip(*rows)]
    assert sum(r)==1
    K = 2/(crit*(1-crit))
    for lam in (F(1,2),F(1,16),F(1,256)):
        tau=lam*crit
        laws=[[(1-lam)*a+lam*b for a,b in zip(r,row)] for row in rows]
        for row,law in zip(rows,laws):
            assert all(z >= (1-crit+tau)*p for p,z in zip(row,law))
        for a,b in combinations(laws,2):
            for x,y in zip(a,b):
                if not x:
                    assert not y
                else:
                    assert abs(log(float(x/y))) <= float(K*tau)+1e-13
            for p,q in [(a,b),(b,a)]:
                chi=sum((x-y)**2/y for x,y in zip(p,q) if y)
                assert chi <= K*K*tau*tau
print("Intersection LPs and near-threshold alternatives passed: 500 channels")

systems = subsets = 0
for n in range(4,10):
    m = n//2
    for u in (F(1,8), F(1,16), F(1,32)):
        answers=[]
        for size in range(2,n+1):
            for C in combinations(range(n),size):
                probes=[]
                for e in range(n):
                    if m<=e<2*m and e in C:
                        continue
                    high = m+e if e<m else e-m if e<2*m else 2*m
                    p = F(1,2)-u if e<m else F(1,3)
                    rows=[(p,1-p) if i!=high else (1-p,p) for i in C]
                    probes.append(threshold(rows))
                answers.append(max(probes,default=F(0)))
                subsets+=1
        assert min(answers)==2*u/(1+2*u)
        systems+=1
print("Exact nominal families:",systems,"uncovered subsets:",subsets)
print("PASS")

