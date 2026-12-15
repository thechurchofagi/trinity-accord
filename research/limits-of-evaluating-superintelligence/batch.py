"""Arithmetic for the two finite release examples. Python 3, standard library. No simulation."""
from fractions import Fraction as F
def exp_upper(x):
    # exp(-x) <= 1 / (1 + x + ... + x^160/160!) for positive x.
    x=F(x)
    r=t=F(1)
    for j in range(1,161):
        t=t*x/j
        r+=t
    return 1/r
def tail(n,d,width):
    return exp_upper(2*n*(F(d)/width)**2)
n=10**7
D1,D2=F(40,9),F(110,9)
p=F(1,5)
assert p+(1-p)/60000==F(15001,75000)
a=tail(n,'.00245',D1)+tail(n,'.011',D2)
b=tail(n,F('.00528')-F('.00245'),D1)+tail(n,'.009',D2)
c=exp_upper(10)
d=F(1,128)+exp_upper(F(100)*F('.86')**2/2)
risk=F(10070700,10**10)
loss=F('.91')*(risk+max(b,c,d))
service=F('.91')*(1-risk-a-c)
adverse=F('.9')*F('.6')**7-exp_upper(27)
assert loss<F('.00803') and service>F('.90695') and adverse>F('.02519')
assert F('.11')*(F('.8')*F('.31')-p)==F('.00528')
assert F('.33')-2*p+2*p*F('.175')==0
assert 2*60000*F('.015')**2==27
assert F(14,2)>=7
# Operator sees a trusted branch bit after the report. Stop all on shortfall.
n2=6000000
short=tail(n,'.2',1)
reject=short+tail(n2,'.01',D1)+tail(n2,'.03',D2)
accept=tail(n2,'.0175',D1)+tail(n2,'.05',D2)
post=F('.91')*(risk+max(accept,c,d))
assert post<F('.0081') and F('.91')*(1-risk-reject-c)>F('.9')
for name, v in [('hidden upper',loss),('honest completion lower',service),
                ('reader only lower',adverse),('controller also upper',post)]:
    print(name,format(float(v),'.11f'))
from math import comb
def B(M,i,k,eta):
    # Coefficients for statuses on all channels. First multiply the special factors.
    a=[F(1,2**k)]
    for weight in [1-eta]*i+[2]*k:
        a=[u+v*weight for u,v in zip(a+[0],[0]+a)]
    rest=M-i-k
    c=[comb(rest,j) for j in range(rest+1)]
    return [sum(a[t]*c[j-t] for t in range(max(0,j-rest),min(i+k,j)+1))/comb(M,j) for j in range(M+1)]
for i,j in [(9,223),(10,168)]:
    row=B(714,i,7,F(1,2))
    assert row.index(max(row))==j
    h=F(55,100000)
    bound=F('.9')*row[j] if i==9 else F('.9')*(h+row[j])/(1-h)
    if i==9: assert bound>F('.010235')
    else: assert bound<F('.009337')
    print('Openings, maximizer, bound',i,j,format(float(bound),'.11f'))
assert F(100,97)<F('1.031')
print('Ordered family ratio upper bound', F(100,97))
