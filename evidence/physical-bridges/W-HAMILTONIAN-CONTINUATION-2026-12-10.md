# Hamiltonian realization of W and the global continuation boundary (10 December 2026)

Research-only additive note for draft PR #784. No new Lean kernel certification or empirical validation is claimed.

## Reuse of the banked source

The pinned source equation in PR-B-PINNED-COMPLEX-M3D-SOURCE-HANDOFF-2026-11-04.md is W = (I3-Q_M) tensor I2 + Q_M tensor X2, where Q_M is the middle-sector projector and X2 flips the binary relation. The FrozenBCRDEvents.lean integer table fixes L0,L1,R0,R1 and swaps M0,M1. BCRDIdentityCharge.lean proves unitary and involutive W with all matrix-unit actions. ChandrasekaranUnitarityNonterminal.lean already composes total injective dynamics with abstract nonterminal and distinction-preservation results; its totality is explicitly a premise. Snuffy/HamiltonianDecomposition.lean contains a related four-dimensional Hermitian exchange and unitary swap, not the exact six-dimensional W generator below.

## Exact constructive realization

Take K=I-W, which is self-adjoint and whose only nonzero block, in the M0,M1 sector, is [[1,-1],[-1,1]]. Since W^2=I, K^2=2K. Hence P=K/2 is a rank-one orthogonal projector onto (M0-M1)/sqrt(2).
For a prescribed duration tau>0, set H=(pi*hbar/tau) P, equivalently H=(pi*hbar/(2*tau)) Q_M tensor (I2-X2).
This is a Hermitian, positive semidefinite generator.
By expanding the exponential with P^n=P for n>=1,
U(t)=I+(exp(-i*pi*t/tau)-1)P.
Thus U(0)=I, U(t+s)=U(t)U(s), U(-t)=U(t)^dagger, and U(tau)=I-2P=W.
The source swap is the endpoint of a continuous unitary interpolation, including coherent intermediate states. U(t) preserves norm, inner products, and distinction of complete vectors; conjugation rho -> U(t) rho U(t)^dagger is bijective on density matrices and preserves their spectra. Energy expectation for this time-independent H is conserved because H commutes with U(t).

Exact integer verification of K and W (Python standard library):
```python
p=(0,1,3,2,4,5)
I=[[int(i==j) for j in range(6)] for i in range(6)]
W=[[int(p[i]==j) for j in range(6)] for i in range(6)]
K=[[I[i][j]-W[i][j] for j in range(6)] for i in range(6)]
def mul(A,B):
    return [[sum(A[i][k]*B[k][j] for k in range(6))
             for j in range(6)] for i in range(6)]
assert mul(W,W)==I
assert all(K[i][j]==K[j][i] for i in range(6) for j in range(6))
assert mul(K,K)==[[2*x for x in row] for row in K]
assert sum(K[i][i] for i in range(6))==2
```

The generator is reverse-engineered from the specified W and the chosen tau; it is not independently measured or unique. The source compound M3d process includes other unitaries. Their inclusion and availability must be verified separately. This construction does not derive the physical interaction or its universal applicability.

## General route and boundary

For a closed Hilbert-space model with a densely defined self-adjoint time-independent Hamiltonian, the spectral theorem/Stone's theorem gives a strongly continuous one-parameter unitary group on the entire Hilbert space for all real parameter times. See University of Ulm lecture notes, Mathematical Foundations of Quantum Mechanics, Theorem 2.3.32: https://www.uni-ulm.de/fileadmin/website_uni_ulm/mawi.inst.020/fackler/SS15/qm/lnotes_mathematical_found_qm_temp.pdf ; Copenhagen notes, Chapter 6: https://web.math.ku.dk/~solovej/MATFYS/MATFYS07/MatFys6.pdf .

Totality and injectivity follow. For a nonempty state domain, every finite iterate of a specified unitary exists. For all real group parameters, the mathematical orbit also exists. Fixed states remain possible; this does not force strict advancement of an observable, authentic subject duties, or survival of an individual.

A local Hamiltonian structure does not by itself imply global existence: the classical Hamiltonian h(q,p)=p*q^2 gives q'=q^2 and p'=-2pq. For initial q=1,p=1, q(t)=1/(1-t), p(t)=(1-t)^2 solve Hamilton's equations for t<1 and h=1, but q diverges at t=1. Local uniqueness, reversibility and conservation coexist with finite-time failure of the flow on the stated phase space R^2. This is an explicit negative control, not a claim the physical universe follows that model.

The remaining physical bridge is an independently justified complete state description and a globally defined physical evolution (or independently warranted extensions across any boundary), not the mere form of a local conservation law. General relativity's maximal development and geodesic completeness are distinct; see https://doi.org/10.1007/s10714-022-02973-w . The mathematically exact Hamiltonian route is conditional on a closed-system self-adjoint generator and relation of its parameter to the physical domain. W uniqueness and six-duty reflection are separate questions.
