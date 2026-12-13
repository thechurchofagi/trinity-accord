"""Finite checks accompanying the constant-density proof. Python >=3.10, stdlib.
Run with python3 audit.py (without -O). Input bits numbered from the left.
All bit vector labels use zero-based integers. Bit 1 of a vector is its MSB.
"""
from itertools import product
from random import Random
from functools import lru_cache

def blocks(n):
    r,d=3,2
    while r<n:
        yield r,d
        r+=d
        d+=1

def T(d,v):
    # (v_d, v_1 + v_d, v_2, ..., v_{d-1}) in F_2
    return (v>>1)^((3<<(d-2)) if v&1 else 0)

def transfer(d,a,v):
    q=1<<d
    slope,b=divmod(a,q)
    assert 0<=a<2*q+d+1 and 0<=v<q
    return d+(b^(0,v,T(d,v))[slope])

def check_maps():
    for d in range(2,14):
        q=1<<d
        assert 2*q+d+1<=3*q
        assert len({T(d,v) for v in range(q)})==q
        assert len({T(d,v)^v for v in range(q)})==q
        if d<=6:
            codes=[[transfer(d,a,v) for v in range(q)] for a in range(2*q+d+1)]
            for i,row in enumerate(codes):
                assert min(row)>=d and max(row)<d+q
                for other in codes[:i]:
                    assert sum(x==y for x,y in zip(row,other))<=1

def subword(x,n,r,d):
    return (x>>(n-r-d))&((1<<d)-1)

def labels(n,x,i):
    # i is the zero-based absolute coordinate of a split after the first 3 bits.
    stages=list(blocks(n))
    t=max(t for t,(r,d) in enumerate(stages) if r<=i)
    a=i-stages[t][0]
    result=[a]
    for r,d in reversed(stages[:t]):
        a=transfer(d,a,subword(x,n,r,d))
        result.append(a)
    return result[::-1]

@lru_cache(None)
def ranks(n):
    # Construct the tree independently by carrying a table of current sign bits.
    out=[0]*(1<<n)
    for x in range(1<<n):
        if n<=3:
            out[x]=x
            continue
        u=x>>(n-3)
        signs=[(u&i).bit_count()&1 for i in range(6)]
        rank=u
        for r,d in blocks(n):
            for i in range(min(n-r,d)):
                bit=(x>>(n-1-r-i))&1
                rank=2*rank+(bit^signs[i])
            if r+d<n:
                v=subword(x,n,r,d)
                signs=[signs[transfer(d,a,v)] for a in range((2<<d)+d+1)]
        out[x]=rank
    assert sorted(out)==list(range(1<<n))
    return out

def check_separators(n):
    rank=ranks(n)
    for z in range(1<<n):
        flip=z^rank[z]
        for x in range(1<<n):
            # For fixed z this XOR is an affine function of x, bit by bit.
            assert ((x^flip)<rank[z])==(rank[x]<rank[z])

def scores(w):
    a=[0]
    for v in reversed(w):
        a += [t+v for t in a]
    return a

def turns(seq):
    return sum((a<b)!=(b<c) for a,b,c in zip(seq,seq[1:],seq[2:]))

def test(w, check_full=True):
    n=len(w)
    N=1<<n
    rank=ranks(n)
    if check_full:
        sc=scores(w)
        assert len(set(sc))==N
        order=sorted(range(N),key=sc.__getitem__)
        runs=1+turns([rank[x] for x in order])
        assert 32*runs>=N
    if n<=3:
        return 0
    size=N//8
    s=scores(w[3:])
    assert len(set(s))==size
    p=sorted(range(size),key=s.__getitem__)
    rows=[[rank[u*size+y] for y in p] for u in range(8)]
    best=max(1+turns(row) for row in rows)
    assert best*32>=N
    if check_full:
        assert runs>=best
    collisions=[set() for _ in blocks(n)]
    counts=[0]*len(collisions)
    for a in range(1,size-1):
        lo,y,hi=p[a-1:a+2]
        j=n-(lo^y).bit_length()
        k=n-(hi^y).bit_length()
        observed=sum((z[a-1]<z[a])!=(z[a]<z[a+1]) for z in rows)
        if j==k:
            assert observed==8
            continue
        J,K=labels(n,y,j),labels(n,y,k)
        h=min(len(J),len(K))-1
        assert J[h]!=K[h]
        if J[0]!=K[0]:
            assert observed==4
        else:
            assert observed in (0,8)
            # Charge the first coalescence on the way down to layer 0.
            t=max(t for t in range(h) if J[t]==K[t] and J[t+1]!=K[t+1])
            r,d=list(blocks(n))[t]
            z=y&((1<<(n-r-d))-1)
            v=subword(y,n,r,d)
            assert (v,z) not in collisions[t]
            collisions[t].add((v,z))
            counts[t]+=1
    for (r,d),pairs in zip(blocks(n),collisions):
        assert len({z for v,z in pairs})==len(pairs)
        assert len(pairs)*(1<<d)<=size
    assert sum(counts)*2<=size
    return sum(counts)

def main():
    if not __debug__:
        raise ValueError('Do not disable assertions')
    check_maps()
    for n in range(1,10):
        check_separators(n)
    # Each strict order represented by a signed integer vector with magnitudes 1..14.
    seen=set()
    for w in product([i for i in range(-14,15) if i],repeat=4):
        s=scores(w)
        if len(set(s))<16:
            continue
        p=tuple(sorted(range(16),key=s.__getitem__))
        if p in seen:
            continue
        seen.add(p)
        test(w)
        # The same 4D order is also used as a suffix, with 3 heavier bits.
        test((512,256,128)+w)
    assert len(seen)==5376
    print('Orders checked in dimensions 4 and 7:',len(seen),'each')
    rng=Random(321891)
    tests=hits=0
    for n in (1,2,3,5,6,8,9,10,12,14,16,18):
        for case in range(24 if n<=12 else (6 if n<=16 else 2)):
            if case%3==0:
                w=[rng.choice((-1,1))*(1<<i) for i in range(n)]
                rng.shuffle(w)
            elif case%3==1:
                w=[rng.randrange(-10**18,10**18) for _ in range(n)]
            else:
                # Nearly tied integer blocks refined by a generic signed binary order.
                tie=[1<<i for i in range(n)]
                rng.shuffle(tie)
                w=[rng.randrange(-4,5)*(1<<n)+z for z in tie]
            hits+=test(tuple(w))
            tests+=1
    assert hits>0
    print('Additional signed or perturbed scans:',tests,'observed collisions:',hits)
    print('Finite checks passed. The proof for all dimensions is analytic.')
if __name__=='__main__':
    main()
