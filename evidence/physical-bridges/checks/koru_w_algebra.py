"""Exact certificate for algebraic separation by frozen BCRD generators."""
from koru_w_temporal_recovery import W,P,Z,H1,H2
from sympy import Matrix, eye, zeros
from itertools import product
W,P,Z,H1,H2 = map(Matrix,(W,P,Z,H1,H2))
I=eye(6)
root=(I+P)*Z*H2**2
assert root==2*I[:,2]*I[:,2].T
routes=[H1,H1*W,I,W,H2*W,H2]
weights=[1,2,1,1,1,1]
for i,j in product(range(6),repeat=2):
    C=routes[i]*root*routes[j].T
    assert C==2*weights[i]*weights[j]*I[:,i]*I[:,j].T

def rank_closure(gens):
    basis=[]; pivots=[]
    def add(M):
        v=list(M)
        for p,b in zip(pivots,basis):
            v=[x-v[p]*y for x,y in zip(v,b)]
        p=next((i for i,x in enumerate(v) if x),None)
        if p is None: return
        v=[x/v[p] for x in v]
        pivots.append(p);basis.append(v)
    add(I); i=0
    while i<len(basis):
        A=Matrix(6,6,basis[i])
        for g in gens: add(A*g)
        i+=1
    return len(basis)
assert rank_closure([P,Z,H1,H2])==18
assert rank_closure([P,Z,H1,H2,W])==36
# A blind pair even with arbitrary products of the W-free generators.
plus=(I[:,2]+I[:,3]);minus=(I[:,2]-I[:,3])
rho_plus=plus*plus.T/2;rho_minus=minus*minus.T/2
assert rho_plus!=rho_minus
assert all((g*(rho_plus-rho_minus)).trace()==0 for g in [I,P,Z,H1,H2])
assert (W*rho_plus).trace()==1 and (W*rho_minus).trace()==-1
print("36/36 scaled matrix-unit certificates; W-free dimension 18; with W dimension 36")
print("W distinguishes relative-phase +/- states across the disconnected sectors")

# W can be used solely as evolution: the pullback of H1 supplies a
# cross-sector bridge. Direct measurement of W is not needed algebraically.
Q=W.T*H1*W
phase_routes=[H1,Q,I,Q*H1,H2*Q*H1,H2]
for i,j in product(range(6),repeat=2):
    assert phase_routes[i]*root*phase_routes[j].T == 2*weights[i]*weights[j]*I[:,i]*I[:,j].T
assert rank_closure([P,Z,H1,H2,Q])==36
phase_probes=[I,P,Z,H1,H2]+[W.T*g*W for g in [P,Z,H1,H2]]
assert Matrix.hstack(*[g.reshape(36,1) for g in phase_probes]).rank()==8
print("36/36 with W only as evolution of H1; raw two-phase linear readouts rank 8")

# Hermitianization is a separate step: a nonsymmetric real word is
# not itself a quantum observable. Imaginary skew words require access
# to the complex phase of the generated algebra.
from sympy import I as imaginary
hermitian=[]
for i in range(6):
    hermitian.append(phase_routes[i]*root*phase_routes[i].T)
for i in range(6):
    for j in range(i+1,6):
        C=phase_routes[i]*root*phase_routes[j].T
        hermitian.extend([C+C.T,imaginary*(C-C.T)])
assert all(M==M.H for M in hermitian)
assert Matrix.hstack(*[M.reshape(36,1) for M in hermitian]).rank()==36
p=I[:,2]+imaginary*I[:,3]
m=I[:,2]-imaginary*I[:,3]
rp=p*p.H/2; rm=m*m.H/2
assert rp!=rm
assert all((g*(rp-rm)).trace()==0 for g in phase_probes)
assert any((g*(rp-rm)).trace()!=0 for g in hermitian)
print("36 Hermitian certificates after complexification; imaginary-coherence blind control for raw real probes")
