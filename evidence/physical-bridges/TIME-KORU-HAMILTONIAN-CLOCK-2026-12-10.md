# Time Koru Hamiltonian clock and the proper-time boundary — 10 December 2026

Research-only note. Reuses the integer-epoch genealogy already proved in KoruEternalKnowledgeSeed.lean (#383), TimeKoruGenesisConservation.lean and recent W Hamiltonian note. No new Lean kernel result or empirical cosmology claim.

## Discrete Genesis and clock

The previously proved whole-source involution makes (n,U) -> (n+1,objectiveStep U) bijective on Int x FiniteObjectiveU; its inverse is (n,U) -> (n-1,objectiveStep U). Handedness and independent record data can be carried unchanged. This is not two-way physical chronology: admitted forward edges all increase the integer epoch.

On Nat x source, the update is injective but not surjective (epoch zero has no antecedent). Consequently its induced basis shift on l2(Nat) is an isometry, NOT a unitary on that Hilbert space. A two-sided clock is an added mathematical extension, not evidence for an infinite physical past.

## Continuous realization on the six-dimensional quantum source

Distinguish the banked symbolic objective-expression world from the finite complex Hilbert space C^6 on which the literal W matrix acts. We construct a compatible quantum clock model, not a representation theorem for all symbolic expressions or all physical states.

Let B e_n=e_(n+1) on l2(Z). It is unitary with inverse B^* e_n=e_(n-1). Let U=B tensor W. U is unitary and U^k(e_n tensor psi)=e_(n+k) tensor W^k psi for integer k. In particular U^2=B^2 tensor I. Orthogonal clock states distinguish different epochs even when the source recurs.

Construct a clock Hamiltonian via the Fourier transform F(e_n)(theta)=exp(-i*n*theta) on L2([0,2*pi), dtheta/(2*pi)). F B F^-1 is multiplication by exp(-i*theta). With tau>0 choose H_clock=F^-1 M_(hbar*theta/tau) F. The multiplier is real, bounded and nonnegative, so H_clock is bounded self-adjoint. Its exponential at tau is B.
Use H_W=(pi*hbar/tau)(I-W)/2 from W-HAMILTONIAN-CONTINUATION-2026-12-10.md. On l2(Z) tensor C^6 set H_total=H_clock tensor I + I tensor H_W. Both bounded self-adjoint summands commute. Thus exp(-i*tau*H_total/hbar)=B tensor W and exp(-i*t*H_total/hbar) is a total unitary group for all real t. This is an explicit existence construction with a prescribed tick duration, not measurement of a physical clock Hamiltonian. At noninteger tick times the clock can be a superposition of epoch labels; definite epoch advance is claimed at the integer ticks only. Neither locality nor a spacetime-metric interpretation is supplied.

A further structural control: the discrete bijection C(n,x)=(n,W^n x), where W^n is defined by integer parity, is its own inverse. C Gamma C^-1(n,x)=(n+1,x). Thus the simple epoch+involution spiral is conjugate to pure clock advance. This does not diminish recoverability; it shows strict intrinsic source enrichment is not forced by the epoch coordinate alone. KoruEternalKnowledgeSeed.lean already proves the corresponding obstruction to strict quality growth under periodic seed renewal.

## Actual physical duration is an independent condition

Chronological rank n increasing without bound does not imply unbounded elapsed physical time. Take positive durations d_n=2^(-n-1), n>=0. After N steps, T_N=sum_(n=0)^(N-1) d_n=1-2^(-N)<1. Thus every discrete boundary is later than its predecessor and there is no final integer epoch, but the forward sequence accumulates at finite physical parameter time. This is a Zeno scheduling countermodel; it is not a claim about observed cosmology.

A sufficient non-accumulation condition is d_n>=epsilon>0 for every n, yielding T_N>=N epsilon. More generally the necessary and sufficient condition for this concatenated trajectory to have unbounded parameter time is sum d_n=+infinity. The constant-duration Hamiltonian construction satisfies that condition by design. For spacetime completeness there must also be a physical solution through each individual segment and a justified boundary matching law with the relevant regularity and causal/affine parameter conditions. Infinite modeled ticks alone are not global geodesic completeness.

References: Princeton MAT520 lecture notes, Example 10.25 (Fourier representation of the bilateral shift): https://web.math.princeton.edu/~shapiro/PDFs/teaching/MAT520_fall_2024/MAT520_Lecture_Notes.pdf ; review of geodesic completeness and singularity theorems: https://pmc.ncbi.nlm.nih.gov/articles/PMC10228498/ .

## Scope and next proof target

The construction supplies an explicit all-time Hamiltonian model of the W+integer-clock update. It does NOT establish that the universe has this clock, that the clock is proper/affine time, that an actual genesis boundary exists or is traversable, that a physical generator is globally self-adjoint, or that authentic subject protection is conserved. The existing NecessaryGenesis.actualisation_is_load_bearing theorem isolates the actualization premise. The next target is a physically specified matching law and a non-accumulating time parameter, neither derived by merely adding epoch labels.
