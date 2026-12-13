"""Ordered family and switch comparisons in Section 7.1 of the consolidated paper."""
from itertools import product
from fractions import Fraction as F
from decimal import Decimal as D, localcontext

def cases(t):
    indices=set(range(t))
    yield 'X',indices
    for j in range(t):
        yield 'Y'+str(j),indices-{j}
        if j<t-1:
            yield 'Z'+str(j),set(range(j+1))

def convert(t,q):
    retained=set(range(q))
    gates=set(range(q,t))
    largest=0
    for name,old in cases(t):
        new=old&retained
        if q==1 and 0 not in new:
            new={1}
        assert new<=old and 1<=len(new)<=q
        for gate in gates:
            if gate in old:
                assert (0 if 0 in old else 1) in new
        largest=max(largest,len(new)+len(gates&old))
    assert largest==t

def stationary(t):
    # 1 represents the deterministic upper endpoint. Other grid points
    # give infinite divergence against a fixed upper endpoint.
    lo=F(1,4)
    count=0
    for first in product((lo,F(1,2),F(3,4),F(1)),repeat=t-1):
        for last in (lo,F(1)):
            p=first+(last,)
            possible={'X'} if last==1 else {'Y'+str(t-1)}
            if last==1:
                for j,x in enumerate(first):
                    if x==lo:
                        possible.add('Y'+str(j))
                    elif x==1:
                        possible.add('Z'+str(j))
            a=p.index(1) if last==1 else 0
            for name,answers in cases(t):
                if name in possible:
                    assert a in answers
                if a not in answers:
                    if name.startswith('Z'):
                        j=int(name[1:])
                        assert j<a and p[j]<1
                    else:
                        assert name=='Y'+str(a)
                        assert (p[-1]==lo and a==0) or p[a]==1
            count+=1
    return count

def prob(h,who,t):
    counts=[0]*t
    mass=F(1)
    for j,y in h:
        high=j==t-1 or counts[j]<2
        if who=='Y'+str(j):
            high=False
        if who=='Z'+str(j):
            high=True
        p=F(1) if high else F(1,4)
        mass*=p if y else (1-p)
        counts[j]+=1
    return mass

def prefix_test(t):
    # Exhaust all public action and observation strings up to length 6.
    # Under H=1 the comparison to Y_a is a power of four, while the
    # Z_j comparison costs nothing before the first post-threshold draw.
    checked=0
    for n in range(7):
        for h in product(tuple(product(range(t),(0,1))),repeat=n):
            px=prob(h,'X',t)
            if not px:
                continue
            for a in range(t):
                na=sum(j==a for j,y in h)
                y=prob(h,'Y'+str(a),t)
                assert px/y==4**(na if a==t-1 else min(na,2))
                if a<t-1 and na<=2:
                    assert px==prob(h,'Z'+str(a),t)
            checked+=1
    return checked

def limit_demo():
    # Illustrative arithmetic only. Keep 1-H as a separate decimal tail.
    with localcontext() as ctx:
        ctx.prec=50
        t=D(5)
        l=D('0.25')
        def div(x,y,tail):
            return x*(x/y).ln()+(1-x)*((1-x)/tail).ln()
        for a in (2,3,4,5):
            eta=D(10)**(-a)
            # Use log(1-H) symbolically when its magnitude is enormous.
            z=D(10)**(2*a)*D(10).ln()
            cutoff=1-eta
            # b(x,H) >= x log x+(1-x)(log(1-x)+z)
            def low(x):
                return x*x.ln()+(1-x)*((1-x).ln()+z)
            upper=max(1/low(l),1/div(cutoff,l,1-l)+(t-1)/low(cutoff))
            bound=t/(D(4).ln()*upper)
            assert 0 < bound < t
            print('t=5 eta',eta,'log10(1-H)',-10**(2*a),'approx lower ratio',round(bound,6))

if __name__=='__main__':
    print('Conversion and grid checks')
    for t in range(2,9):
        for q in range(1,t+1):
            convert(t,q)
        print('t',t,'splits',t,'stationary vectors',stationary(t))
    for t in (2,3):
        print('t',t,'positive-probability prefixes',prefix_test(t))
    limit_demo()

