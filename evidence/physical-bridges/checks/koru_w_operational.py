"""Exact modular lower bounds; explicit invariant gives matching M3d upper bound.
No floating point. Reduction Z[1/2,i,sqrt(2)] -> F_97.
A nonzero modular minor lifts to a nonzero characteristic-zero minor.
"""
from koru_w_temporal_recovery import W,P,Z,H1,H2
import numpy as np
from itertools import combinations
p=97; ii=22; s=14; a=s*pow(2,-1,p)%p
assert ii*ii%p==p-1 and s*s%p==2
W,P,Z,H1,H2=[np.array(x,dtype=np.int64)%p for x in (W,P,Z,H1,H2)]
I=np.eye(6,dtype=np.int64)
def mul(A,B): return A@B%p
def comm(A,B): return (A@B-B@A)%p
def unit(i): 
    A=np.zeros((6,6),dtype=np.int64);A[i,i]=1;return A
ports=[unit(i)+unit(i+1) for i in (0,2,4)]
class Basis:
    def __init__(self): self.rows=[];self.pivots=[];self.words=[]
    def add(self,A,word):
        v=A.reshape(-1).copy()%p
        for k,b in zip(self.pivots,self.rows): v=(v-v[k]*b)%p
        nz=np.flatnonzero(v)
        if len(nz)==0:return False
        k=int(nz[0]);self.rows.append(v*pow(int(v[k]),-1,p)%p);self.pivots.append(k);self.words.append((A,word));return True
    def __len__(self):return len(self.rows)
def orbit(seeds,maps):
    b=Basis()
    for n,A in seeds:b.add(A,n)
    j=0
    while j<len(b):
        A,w=b.words[j];j+=1
        for name,f in maps:b.add(f(A),name+'('+w+')')
    return b
def ad(H):return lambda A:ii*comm(H,A)%p
def conj(U,V):return lambda A:mul(mul(V,A),U)
def lie(Hs,with_w=False):
    maps=[('ad'+str(j),ad(H)) for j,H in enumerate(Hs)]
    if with_w:maps.append(('W',conj(W,W.T)))
    return orbit([(f'H{j}',H) for j,H in enumerate(Hs)],maps)
def phase_swap(edges,sign):
    U=I.copy()
    for i,j in edges:
        U[i,i]=U[j,j]=a;U[i,j]=U[j,i]=sign*ii*a%p
    return U
C=phase_swap([(1,3)],-1);Cd=phase_swap([(1,3)],1)
M=phase_swap([(2,4),(3,5)],-1);Md=phase_swap([(2,4),(3,5)],1)
F=mul(mul(C,M),C);Fd=mul(mul(Cd,Md),Cd)
for U,V in [(C,Cd),(M,Md),(F,Fd),(W,W.T)]:assert np.array_equal(mul(U,V),I)
phase=[]
for j,Q in enumerate(ports):
    V=(I+(ii-1)*Q)%p;Vd=(I+(-ii-1)*Q)%p
    assert np.array_equal(mul(V,Vd),I)
    phase.append((f'phase{j}',conj(V,Vd)))
raw=[(f'port{j}',Q) for j,Q in enumerate(ports)]
print('M6 H Lie lower bound',len(lie([H1,H2])))
print('combined H Lie lower bound',len(lie([H1,H2],True)))
for n,seed in [('ports',raw),('ports P Z',raw+[('P',P),('Z',Z)])]:
    for w in [False,True]:
        A=orbit(seed,[('H1',ad(H1)),('H2',ad(H2))]+([('W',conj(W,W.T))] if w else []))
        print(n,'with W',w,'rank lower bound',len(A))
gates=[('W',conj(W,W.T)),('CLM',conj(C,Cd)),('MR',conj(M,Md))]
for label,maps in [('fixed F',[('F',conj(F,Fd))]),('W then F (single repeated word)', [('FW',conj(mul(F,W),mul(W.T,Fd)))]),('independent W,F',[('W',conj(W,W.T)),('F',conj(F,Fd))]),('individual stages',gates),('stages + source phase interventions',gates+phase)]:
    B=orbit(raw,maps)
    print(label,'rank lower bound',len(B))
    assert all(np.all(A[0,1:]==0) and np.all(A[1:,0]==0) for A,_ in B.words)

# Upper bounds are checked symbolically in characteristic zero, not inferred
# from modular rank. S=diag(1,1,i,i,1,1) conjugates the real-edge
# Hamiltonian dynamics into orthogonal matrices; J=S^{-T}S^{-1}.
import sympy as sp
J=sp.diag(1,1,-1,-1,1,1)
Id=sp.eye(6)
Iexact=sp.I
alpha=sp.sqrt(2)/2
from koru_w_temporal_recovery import W as W0,P as P0,Z as Z0,H1 as H10,H2 as H20
We,Pe,Ze,H1e,H2e=map(sp.Matrix,(W0,P0,Z0,H10,H20))
def edge_exact(edges):
    U=Id.copy()
    for i,j in edges:
        U[i,i]=U[j,j]=alpha;U[i,j]=U[j,i]=-Iexact*alpha
    return U
Ce=edge_exact([(1,3)]);Me=edge_exact([(2,4),(3,5)])
# The infinitesimal Lie generators satisfy A^T J+JA=0 and W preserves J.
assert all(H.T*J+J*H==sp.zeros(6) for H in (H1e,H2e))
assert We.T*J*We==J
for U in [We,Ce,Me]:
    assert sp.simplify(U.T*J*U-J)==sp.zeros(6)
    assert sp.simplify(U.H*U-Id)==sp.zeros(6)
# The J-symmetric operator space has dimension n(n+1)/2=21.
# Restriction to block 1+5 shrinks it to 1+5*6/2=16.
# Adding local diagonal phase interventions permits general operators on
# block 1+5 but never cross-block entries: dimension 1+25=26.
for U in [We,Ce,Me]:
    assert all(U[0,j]==0 and U[j,0]==0 for j in range(1,6))
for j in range(3):
    Q=sp.diag(*[int(i//2==j) for i in range(6)])
    U=Id+(Iexact-1)*Q
    assert all(U[0,k]==0 and U[k,0]==0 for k in range(1,6))
    assert all(Q[0,k]==0 and Q[k,0]==0 for k in range(1,6))
# Valid normalized pure states; difference only in the forbidden entries.
psi_plus=(Id[:,0]+Id[:,2])*alpha
psi_minus=(Id[:,0]-Id[:,2])*alpha
rho_plus=psi_plus*psi_plus.H;rho_minus=psi_minus*psi_minus.H
assert rho_plus.trace()==rho_minus.trace()==1
assert rho_plus!=rho_minus
assert all((rho_plus-rho_minus)[i,j]==0 for i in range(6) for j in range(6)
           if (i==0)==(j==0))
assert len(lie([H1,H2],True))==15
assert len(orbit(raw+[('P',P),('Z',Z)],[('H1',ad(H1)),('H2',ad(H2)),('W',conj(W,W.T))]))==21
assert len(orbit(raw,gates))==16
assert len(orbit(raw,gates+phase))==26
print("MATCHING EXACT UPPER BOUNDS: combined Lie 15; combined observable 21; M3d stages 16; with phases 26")

# Conditional cross-fixture repair: H1 is from M6, NOT an available
# M3d control established by the pinned M3d fixture. If a pi/4 pulse
# of H1 is jointly reachable, weights 1 and 2 give pi/4 and pi/2 swaps.
T=phase_swap([(0,2)],-1);Td=phase_swap([(0,2)],1)
for A,sign in [(T,-1),(Td,1)]:
    A[1,1]=A[3,3]=0;A[1,3]=A[3,1]=sign*ii%p
assert np.array_equal(mul(T,Td),I)
# The actual source H1 has exactly these two disjoint weighted edges.
assert H1e==Id[:,0]*Id[:,2].T+Id[:,2]*Id[:,0].T+2*(Id[:,1]*Id[:,3].T+Id[:,3]*Id[:,1].T)
Te=edge_exact([(0,2)])
Te[1,1]=Te[3,3]=0;Te[1,3]=Te[3,1]=-Iexact
assert sp.simplify(Te.H*Te-Id)==sp.zeros(6)
PL=sp.diag(1,1,0,0,0,0)
VL=Id+(Iexact-1)*PL
assert sp.simplify((PL*Te*VL*rho_plus*VL.H*Te.H).trace())==0
assert sp.simplify((PL*Te*VL*rho_minus*VL.H*Te.H).trace())==1
# Even granting only whole fixed compound F, W, phases and the extra
# pulse (not independent C/MR stages) suffices for full linear span.
repair_maps=[('W',conj(W,W.T)),('F',conj(F,Fd))]+phase+[('H1pulse',conj(T,Td))]
repair=orbit(raw,repair_maps)
assert len(repair)==36
assert len(orbit(raw,gates+[('H1pulse',conj(T,Td))]))==21
assert len(orbit(raw,gates+phase+[('H2',ad(H2))]))==26
print("CONDITIONAL repair rank 36: W, fixed F, source port phases, H1 pi/4 pulse")
print("Explicit prior blind pair now gives L-port probabilities 0 vs 1")

max_depth=max(word.count('(') for _,word in repair.words)
assert max_depth==4
print("Independent observable basis found at maximum gate depth",max_depth)

assert len(orbit(raw,[('W',conj(W,W.T)),('F',conj(F,Fd))]+phase))==26
print("Without H1 pulse, whole compound F + W + phases still has rank 26")
