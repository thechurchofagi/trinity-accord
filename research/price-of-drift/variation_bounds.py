"""Rational enclosures for the four-coordinate example and bounds."""
from fractions import Fraction as F
from math import isqrt
from itertools import combinations
from functools import lru_cache
from decimal import Decimal, localcontext

def logbounds(x):
    z=(x-1)/(x+1)
    n=40
    y=sum(2*z**(2*j+1)/(2*j+1) for j in range(n))
    err=2*abs(z)**(2*n+1)/((2*n+1)*(1-z*z))
    return y-err,y+err

def b(p):
    a=F(1,4)
    return tuple(p*l+(1-p)*r for l,r in zip(logbounds(p/a),logbounds((1-p)/(1-a))))

def sqrtbounds(f):
    scale=10**30
    v=isqrt(f.numerator*scale**2//f.denominator)
    return F(v,scale),F(v+1,scale)

def table():
    d0,d1=b(F(1,2))
    print('V, x nearest, lower down, upper up')
    expected=[(3729,1920,15084),(18644,9832,78966),(37288,20266,167668),(93221,55716,510856)]
    for num,expect in zip((1,5,10,25),expected):
        v=F(num,1000)
        x0=v*sqrtbounds(2/d1)[0]
        x1=v*sqrtbounds(2/d0)[1]
        m0,m1=b(F(1,2)-v)
        p0,p1=b(F(1,2)+v)
        lower0=min(d0/m1-1,d0/p1)/4
        lower1=min(d1/m0-1,d1/p0)/4
        upper0=1/(1-2*x0)**2-1
        upper1=1/(1-2*x1)**2-1
        assert lower0>=x1/32 and upper1<1
        a,c,e=expect
        assert a-F(1,2)<10**6*x0<10**6*x1<a+F(1,2)
        assert c<10**6*lower0<10**6*lower1<c+1
        assert e-1<10**6*upper0<10**6*upper1<e
        print(f'{num/1000:.3f}',*(f'{i/1e6:.6f}' for i in expect))

def square():
    # At the first two threshold hits there is only one permissible bit
    # pattern for those two positions, regardless of the order of queries.
    pairs=list(combinations(range(4),2))
    certs=[dict.fromkeys(p,int(p[0]//2==p[1]//2)) for p in pairs]
    assert all(any(all((x>>j)&1==v for j,v in c.items()) for c in certs) for x in range(16))
    for j,k in pairs:
        for order in [(j,k),(k,j)]:
            first,second=order
            only=[c for c in certs if set(c)==set(order)]
            assert len(only)==1
            for c in certs:
                if c==only[0]:
                    assert second in c
                else:
                    assert len(set(order)-set(c))>=1
                    assert len(set(c)-{second})>=1
    print('Square: 16 assignments, 12 ordered hit pairs x 6 terminal answers')

def graphs():
    for n,edges in [(4,list(combinations(range(4),2))),
                    (6,[(j,k) for j in range(3) for k in range(3,6)])]:
        inc=[[j for j,e in enumerate(edges) if i in e] for i in range(n)]
        assert all(len(a)==3 for a in inc)
        @lru_cache(None)
        def depth(x):
            for i,a in enumerate(inc):
                if all(x[j]>=0 for j in a) and (sum(x[j] for j in a)%2)!=(i==0):
                    return 0
            return 1+min(max(depth(x[:j]+(b,)+x[j+1:]) for b in (0,1))
                         for j,v in enumerate(x) if v<0)
        result=depth((-1,)*len(edges))
        assert result=={4:5,6:7}[n]
        print('Cubic vertices',n,'edges',len(edges),'depth',result)

def scales():
    with localcontext() as ctx:
        ctx.prec=70
        for width in (2,3):
            for i in range(1,11):
                S=Decimal(25)*10**i
                d=width/S
                theta=(1-(-2*d).exp()).sqrt()/2
                assert 0<theta<Decimal('0.25')
                assert abs(-2*width/(1-4*theta**2).ln()/S-1)<Decimal('1e-50')
                assert theta*S.sqrt()<=(Decimal(width)/2).sqrt()
    print('20 stationary calibrations within relative tolerance 1e-50')

if __name__=='__main__':
    table()
    square()
    graphs()
    scales()

