"""Finite regression tests for paths and conditional likelihoods. Python 3."""
from fractions import Fraction as F
from itertools import product,combinations

def changes(p):
    return sum(a!=b for a,b in zip(p,p[1:]))

def variation(p):
    return sum((abs(a-b) for a,b in zip(p,p[1:])),F(0))

def path_tests():
    grid=[F(j,8) for j in range(2,7)]
    count=splices=0
    for p in product(grid,repeat=5):
        v=variation(p)
        k=changes(p)
        for t in (F(0),F(1,3),F(2,3),F(1)):
            q=[p[0]+t*(x-p[0]) for x in p]
            assert changes(q)<=k and variation(q)==v*t
            assert max(abs(a-b) for a,b in zip(q,p))<=(1-t)*v
            assert min(p)<=min(q)<=max(q)<=max(p)
            count+=1
        for indices in combinations(range(5),3):
            q=[p[i] for i in indices for repeat in range(i+1)]
            assert variation(q)<=v and changes(q)<=k
            splices+=1
    # Rounding independently to a grid of spacing 1/4 may violate V.
    p=[F(37,100),F(38,100)]
    q=[F(round(x*4),4) for x in p]
    assert variation(q)>variation(p)
    print('Contractions',count,'subsequences with repetitions',splices)
    print('Independent rounding: variation',variation(p),'becomes',variation(q))

def windows():
    tested=0
    for moves in product(range(3),repeat=8):
        # Four two-transition windows in cost units. Boundary terms omitted.
        costs=[sum(moves[i:i+2]) for i in range(0,8,2)]
        for eta in (1,2,3):
            assert eta*sum(c>eta for c in costs)<=sum(moves)
            tested+=1
    print('Survey window inequalities',tested)

def likelihood():
    # Private policy seeds and binary outcomes jointly exhaust a small
    # adaptive tree. After the second distinct 2-hit, shift only that bit.
    a=F(1,4)
    alts=tuple(product(range(4),(0,1)))
    hits=0
    total_shifted=0
    for seed in range(4):
        mass=F(0)
        alt_mass={b:F(0) for b in alts}
        def visit(t,counts,hits_order,previous,px,py,ratio):
            nonlocal mass,hits,total_shifted
            if t==8 or (t>=6 and previous==0):
                mass+=px
                for b in alts:
                    assert px/py[b]==ratio[b]
                    alt_mass[b]+=py[b]
                    hits+=1
                return
            j=(seed+t//2+previous)%4
            p=F(1,2)
            if len(hits_order)>=2 and hits_order[1]==j:
                same_row=hits_order[0]//2==j//2
                p+=F(-1 if same_row else 1,40)
                total_shifted+=1
            new=counts.copy()
            new[j]+=1
            order=hits_order+[j] if new[j]==2 else hits_order
            for y in (0,1):
                f=p if y else 1-p
                updated={}
                factor=ratio.copy()
                for b in alts:
                    q=(a if b[1]==0 else 1-a) if j==b[0] else p
                    updated[b]=py[b]*(q if y else 1-q)
                    if j==b[0]:
                        factor[b]*=f/((1-a) if y==b[1] else a)
                visit(t+1,new,order,y,px*f,updated,factor)
        one={b:F(1) for b in alts}
        visit(0,[0]*4,[],0,F(1),one,one)
        assert mass==1 and all(x==1 for x in alt_mass.values())
    assert total_shifted>0
    print('Terminal likelihood identities',hits,'shifted decision nodes',total_shifted)

def charges():
    tests=0
    # In units where one stage contributes 1/D0 per allocation unit.
    for n in range(1,21):
        for i in range(n+1):
            for j in range(n-i+1):
                for classes in (2,3,7,13):
                    u=[F(i,n),F(j,n),F(n-i-j,n)]
                    v=[int(x*classes) for x in u]
                    for r in range(classes-sum(v)):
                        v[r]+=1
                    assert sum(v)==classes
                    assert sum(abs(x-F(b,classes)) for x,b in zip(u,v))<=F(6,classes)
                    tests+=1
    print('Allocation rounding checks',tests)

if __name__=='__main__':
    path_tests()
    windows()
    likelihood()
    charges()

