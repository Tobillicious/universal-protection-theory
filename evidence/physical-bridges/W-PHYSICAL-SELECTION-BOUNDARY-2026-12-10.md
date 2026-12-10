# W physical selection boundary — 10 December 2026

Research-only, negative control and narrower physical continuation route. No canonical theorem or X3 definition is changed. Exact arithmetic enumeration, not a new Lean kernel result.

## Existing source and premises

Pinned main: `5e1591e292fc1eb385fda6b229c3c0805a4f7c59`.
- `PhysicalBridges/FrozenBCRDEvents.lean`: source (W) swaps M0 and M1 (indices 2 and 3), fixes the other four basis positions, and acts by conjugation.
- `PhysicalBridges/BCRDIdentityCharge.lean`: `source_W_is_unitary`, `source_W_is_self_inverse`, `source_action_on_all_matrix_units`; the cross-fixture joint parity is NOT conserved by this W.
- `PhysicalBridges/CoverageIndependence.lean`: coverage and genuine X3 duties are independent; the clock reduction assumes the source is defined from the clock.
- `PhysicalBridges/G3KoruPhysicsLaw.lean`: strict rank advance and a successor for every state are independent structure fields, not consequences of W.
- `PhysicalBridges/WCoverageCycleObstructions.lean`: complete coverage forbids exact-state self-loops and two-cycles.
- `PhysicalBridges/NonstutteringPositiveWGuardian.lean`: a changing source, model coverage and formal source-pullback semantics, not actual-world subject fidelity.

## Exact nonuniqueness within the real signed-permutation family

Let p = (0,1,3,2,4,5). For a sign vector d in {−1,+1}^6 define V_d e_i = d_i e_{p(i)}.
Every V_d is orthogonal and maps every basis projector E_ii to E_{p(i),p(i)}, exactly as W.
V_d^2 = I iff d_i d_{p(i)} = 1 for every i, equivalently d_2 = d_3.
There are 2^5 = 32 such matrices. Conjugation maps E_ij to d_i d_j E_{p(i),p(j)}.
Two sign vectors yield the same conjugation channel iff they agree up to simultaneous global sign: equality of all d_i d_j determines d relative to d_0. Hence exactly 16 distinct channels in this family.

A particularly simple witness is d = (−1,1,1,1,1,1). V_d and W agree on every basis population, are both involutory and norm preserving, but differ on E_02: V_d conjugation gives −E_03 while W gives E_03. On the normalized input (e_0+e_2)/sqrt(2), their outputs are (e_0+e_3)/sqrt(2) and (−e_0+e_3)/sqrt(2), orthogonal. A projector onto the first output has probabilities 1 and 0 respectively; operational access to that preparation and measurement is an additional separate question.

Reproducible enumeration (Python 3, standard library, integer arithmetic):
```python
from itertools import product
p = (0, 1, 3, 2, 4, 5)
signs = [d for d in product((-1, 1), repeat=6)
         if all(d[i] * d[p[i]] == 1 for i in range(6))]
channels = {tuple(d[i] * d[j] for i in range(6) for j in range(6))
            for d in signs}
assert len(signs) == 32
assert len(channels) == 16
d = (-1, 1, 1, 1, 1, 1)
assert d[0]*d[2] == -1
```

This refutes derivability of the exact W *channel* from basis population dynamics, orthogonality, state normalization, and involutivity alone. It does not refute the full frozen source operator, which is explicitly specified and tested on all matrix units, or any independently stated stronger physics law that selects W. A conservation charge or Hamiltonian would need its own independently justified definition and compatibility tests. The sign alternatives are mathematical candidates, not claimed available interventions.

## Narrower physical G

Given a specified total reversible evolution on a nonempty state space, every finite iterate exists and preserves distinctions. For the frozen W, this is an exact local result and does not depend on selecting its channel uniquely from weaker observations. It is not proof of universally nonterminal physical evolution, or protection of any individual. In particular, W squared is the identity, so the represented state dynamics alone does not admit a strictly increasing rank across all W steps. An event-history clock can distinguish equal configurations at different stages but is an additional representation, not a new physical law.

Next: determine which independently justified physical assumptions imply total/injective evolution on the relevant domain without first assuming the desired conclusion, and which source measurements select the channel. Keep original-six authentic reflection separate. No claim of unconditional physical G or a universal empirical derivation of W.
