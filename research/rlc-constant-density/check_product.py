"""Check the product estimate by constructing the induced orders from scratch.
Python 3.10+, standard library. No imports from audit.py. Bit indices start at 0.
"""
from itertools import product
from random import Random
from fractions import Fraction

def boundaries(m):
    start, width = 0, 2
    while start < m:
        yield start, min(start+width, m), width
        start += width
        width += 1

def update(index, word):
    d = len(word)
    q = 1 << d
    assert d >= 2 and 0 <= index < 2*q+d+1
    if index < q:
        a = (0,)*d
    elif index < 2*q:
        a = word
    else:
        a = (word[-1], (word[0]+word[-1])%2) + word[1:-1]
    return d + (int(''.join(map(str,a)), 2) ^ (index % q))

def tag(i, steps, center, lower):
    # Map the index of an absolute suffix coordinate to the requested layer.
    h = next(b for b,(a,z,_) in enumerate(steps) if a<=i<z)
    assert h >= lower
    index = i-steps[h][0]
    for b in range(h-1, lower-1, -1):
        a,z,d = steps[b]
        assert z-a==d
        index = update(index,center[a:z])
    return index

def diff(a,b):
    return next(i for i in range(len(a)) if a[i]!=b[i])

def triples(order):
    return zip(order,order[1:],order[2:])

def run_count(values):
    return 1+sum((a<b)!=(b<c) for a,b,c in triples(values))

def check(w):
    # w is the list of suffix weights. Three heavier bits are unnecessary
    # since the row bound applies to every merge that includes these rows.
    m = len(w)
    steps = list(boundaries(m))
    V = list(product((0,1),repeat=m))
    key = lambda y: sum(a*b for a,b in zip(y,w))
    assert len(set(map(key,V))) == len(V)
    V.sort(key=key)
    # Recompute every layer on its own shorter list of scores.
    counts, systems, charged = [], [], []
    for t,(a,b,d) in enumerate(steps):
        U = list(product((0,1), repeat=m-a))
        U.sort(key=lambda z: sum(x*y for x,y in zip(z,w[a:])))
        systems.append({z:(l,r) for l,z,r in triples(U)})
        bad=set()
        for l,z,r in triples(U):
            j,k=a+diff(l,z),a+diff(z,r)
            if j!=k and tag(j,steps,(0,)*a+z,t)==tag(k,steps,(0,)*a+z,t):
                bad.add(z)
        counts.append(bad)
        charged.append(set())
    assert not counts[-1]
    for t in range(len(steps)-1):
        a,b,d = steps[t]
        for x in counts[t]:
            z=x[d:]
            low,high=systems[t][x]
            assert x[:d]==low[:d]==high[:d]
            assert systems[t+1][z]==(low[d:],high[d:])
            if z not in counts[t+1]:
                assert z not in charged[t]
                charged[t].add(z)
        q=1<<d
        assert len(counts[t]) <= (q-1)*len(counts[t+1])+(1<<(m-b))-2
    good = Fraction(1)
    for a,b,d in steps[:-1]:
        good *= Fraction((1<<d)-1,1<<d)
    assert (len(V)-len(counts[0])) >= good*len(V)
    assert good >= Fraction(147,256)
    # Use binary strings and lexicographic comparison, without integer ranks.
    keys=[tuple(tag(j,steps,y,0) for j in range(m)) for y in V]
    runs=[]
    for u in range(8):
        values=[tuple(bit ^ (bin(u&i).count('1')%2) for bit,i in zip(y,tags))
                for y,tags in zip(V,keys)]
        assert len(set(values))==len(V)
        runs.append(run_count(values))
    assert sum(runs) >= 4*(len(V)-len(counts[0]))
    assert 4096*max(runs) >= 147*(8<<m)
    return [len(s) for s in counts], [len(s) for s in charged],runs

def main():
    if not __debug__:
        raise RuntimeError("Enable assertions")
    for w in [(64,32,2,16,8,4,1),(8192,4096,2048,1024,512,2,256,128,64,32,16,8,4,1)]:
        C,new,R=check(w)
        t=0 if len(w)==7 else 1
        assert new[t]>0 and (t!=0 or C[0]==30)
        print("n =",len(w)+3,"C =",C,"new tails =",new,"row runs =",R)
    rng=Random(20261213)
    for size in range(1,13):
        for i in range(6):
            if i<3:
                w=[1<<j for j in range(size)]
                rng.shuffle(w)
            else:
                w=[rng.randrange(1,10**14) for _ in range(size)]
            check([v*rng.choice((-1,1)) for v in w])
    print('72 additional signed suffix orders and both targeted cases passed.')

if __name__=='__main__':
    main()
