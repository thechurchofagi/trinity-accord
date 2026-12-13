"""Exact terminal probabilities for the ternary ordered family (Section 7.2)."""
from fractions import Fraction as F
from itertools import product

def check(H):
    l=F(1,5)
    lam=F(2,7)
    # X, Y0, Y1, Z0. The public threshold is two uses, including erasures.
    cases=post=0
    for seed in (0,1):
        sums=[F(0)]*4
        def visit(count,mass,ratios,last):
            nonlocal cases,post
            step=sum(count)
            if step==7 or (step>=4 and last==2):
                for i,p in enumerate(mass):
                    sums[i]+=p
                assert mass[0]==mass[1]*ratios[0]
                assert mass[0]==mass[2]*ratios[1]
                if count[0]<=2:
                    assert mass[0]==mass[3]
                if count[0]>2 and mass[0]:
                    post+=1
                cases+=1
                return
            j=(step//2+seed+last)%2
            p=l if j==0 and count[0]>=2 else H
            laws=(p,l if j==0 else p,l if j==1 else p,H)
            nc=count.copy()
            nc[j]+=1
            for y in (0,1,2):
                def prob(u):
                    return (1-lam,lam*u,lam*(1-u))[y]
                nm=[x*prob(u) for x,u in zip(mass,laws)]
                nr=ratios.copy()
                if j==1 or count[0]<2:
                    nr[j]*=prob(H)/prob(l)
                visit(nc,nm,nr,y)
        visit([0,0],[F(1)]*4,[F(1)]*2,0)
        assert sums==[1]*4
    assert post>0
    print('H',H,'terminal histories',cases,'positive post-switch',post)
for H in (F(1),F(9,10)):
    check(H)

