"""Finite stress tests of the merged paper's additional claims, Python 3.11+."""
from fractions import Fraction as F
from itertools import product
from decimal import Decimal as D, localcontext

def caps():
    count=0
    for m,n,q in product(range(4,51),range(9,61),range(6,65)):
        v=2*(min(2*m//3,(n-1)//3,q//4)//2)
        b=min(m-1,n-2,q-1)
        assert 3*v//2 <= m and 3*v+1 <= n and 4*v<=q
        assert 4*v>=b-8
        assert 3*(v+2)//2>m or 3*(v+2)+1>n or 4*(v+2)>q
        count+=1
    print('Graph size constraints and maximality:',count)

def accounting():
    # Each target has a subset of the five false types as rivals.
    # A stage gives at least one unit to all surviving rivals of its
    # answer (first test) or to one selected false type (second test).
    # The grid has three units per retirement, with adversarial schedules.
    from functools import lru_cache
    def max_turns(targets):
        @lru_cache(None)
        def recur(state):
            if any(all(state[j]>=3 for j in rival) for rival in targets):
                return 0
            return 1+max(recur(tuple(min(3,x+(j in r)) for j,x in enumerate(state)))
                         for r in targets)
        return recur((0,)*5)
    first=[(0,1),(1,2,4),(3,4)]
    assert max_turns(first)<=3*len(first)
    # For type charging the worst time is the time until the last false
    # type reaches the threshold. Restrict charges to remaining rivals.
    @lru_cache(None)
    def slow(state):
        children=[state[:j]+(x+1,)+state[j+1:] for j,x in enumerate(state) if x<3]
        return 0 if not children else 1+max(map(slow,children))
    assert slow((0,)*5)==15
    print('Charge paths: answer max',max_turns(first),'of 9, type max 15 of 15')

def tv(p,q):
    return sum(abs(a-b) for a,b in zip(p,q))/2

def kl(p,q):
    return sum(a*(a/b).ln() for a,b in zip(p,q) if a)

def ternary():
    # Exact rational arithmetic for mass, TV, and the floor. Decimal for KL.
    cnt=0
    with localcontext() as ctx:
        ctx.prec=65
        for k,i,j in product(range(1,21),range(5,16),range(5,16)):
            beta=F(k,100)
            lam=4*beta
            p,q=F(i,20),F(j,20)
            def er(x):
                return 1-lam,lam*x,lam*(1-x)
            P,Q=er(p),er(q)
            assert min(P+Q)>=beta and sum(P)==sum(Q)==1
            assert tv(P,Q)==lam*abs(p-q)
            dec=lambda f:D(f.numerator)/f.denominator
            X,Y=tuple(map(dec,P)),tuple(map(dec,Q))
            u,v=dec(p),dec(q)
            assert abs(kl(X,Y)-dec(lam)*kl((u,1-u),(v,1-v)))<D('1e-61')
            cnt+=1
    print('Erasure identities and floor:',cnt)

def derivative():
    with localcontext() as ctx:
        ctx.prec=60
        for i,j in product(range(1,101),repeat=2):
            x,y=D(i)/100,D(j)/100
            z=(x/y).ln()
            assert x*z-x+y>=min(x,y)*z*z/2
        print('Scalar entropy inequality: 10000 pairs')

def examples():
    with localcontext() as ctx:
        ctx.prec=90
        t=3
        l=D(-100).exp()
        lam=D(1)/2500
        S=1/(-lam*l.ln())
        assert abs(S-25)<D('1e-85')
        cost=(t-1)*lam*(1-l)
        assert cost<D('.0008')
        ceiling=1/(1-D(12).sqrt()*D('.005'))**2
        assert ceiling<D('1.036')
        print('S',round(S,3),'C',round(t*S,3),'V used',round(cost,12),'floor ceiling',round(ceiling,10))
        # For H=1-exp(-T) use -log(1-H)=T symbolically. Lower-bound
        # b(p,H) by dropping -p log H. Upper-bound d_H by 100.
        cutoff=D('0.999999')
        T=D(10)**12
        def lower(x):
            return x*x.ln()+(1-x)*((1-x).ln()+T)
        dcut=kl((cutoff,1-cutoff),(l,1-l))
        bound=max(1/lower(l),1/dcut+2/lower(cutoff))
        assert 2*bound/25 < D('.001')
        assert 3/(100*bound)>D('2.999')
        print('Full-support analytic example: ratio lower approx',round(3/(100*bound),8))

if __name__=='__main__':
    caps()
    accounting()
    ternary()
    derivative()
    examples()

