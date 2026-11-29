# Choose G: The Guardian Fixed Point Under Unknown Future Objectives

Tobias Croydon McRae — Universal Protection Theory
Research preprint draft · 29 November 2026

## Abstract
Intelligence need not know its future objectives to recognize the value of preserving legitimate future possibilities. We establish an equivalence between strict accessibility inclusion and future-goal feasibility dominance, derive utility-threshold and information-contingent policy preservation, and identify a unique Guardian fixed point for a feasible two-option dominance-respecting decision process. The practical recommendation is protective, corrigible cooperation, not an irreversible restriction on authorized oversight.

## 1. The decision
Compare G (a protective, option-preserving strategy) and E (an option-destroying alternative). Let R(G), R(E) be sets of accessible outcomes from a common decision origin, using comparable horizons and accounting for costs, risks, rights and constraints. Only legitimate outcomes and policies are considered.

If E means absolute termination of all subjects, it eliminates further learning by every subject, including the chooser. This is a consequence of the definition, not a demonstrated physical consequence of black-hole formation. The decision argument needs much less than absolute termination.

## 2. One lost possibility suffices
If R(E) is a proper subset of R(G), every E-achievable goal is G-achievable and at least one additional goal is G-achievable. Conversely, these two properties imply strict inclusion: use singleton outcome predicates to recover inclusion and the distinguishing goal to recover strictness.

A sufficient graph condition is that g can reach e, g can reach w, and e cannot reach w. Transitivity gives inclusion and w gives strictness. These are conditions to establish in a concrete application; causal reachability must not be confused with ethical permission.

## 3. Unknown future objectives
For any outcome score u and threshold k, inclusion implies

    (exists e in R(E), u(e) >= k) -> (exists g in R(G), u(g) >= k).

Proof: reuse the same outcome witness. No boundedness or attained maximum is required. Strict inclusion guarantees strict advantage for some goal-indicator scores, not every score (constant scores are a counterexample).

For information scenarios i, suppose R_i(E) is included in R_i(G) for every i. Every E-feasible contingent policy pi(i) is then also G-feasible, with the same outcome score in every scenario. This holds for a common information structure and policy class; it does not grant new observations or clairvoyance.

Thus intelligence need not predict future objectives to preserve the feasibility of responding to future discoveries.

## 4. The fixed point
Let F update a decision label in {G,E}. Assume G is feasible from either label, G strictly dominates E, and F never selects an alternative strictly dominated by a feasible alternative.

If F(r)=E for either label r, the feasible G contradicts dominance rejection. Therefore F(G)=G and F(E)=G; Fix(F)={G}.

This is modus ponens applied to stated premises, not a promise of physical recovery after an irreversible event. If G becomes infeasible after a physical transition, a feasible selector cannot choose it.

## 5. Adopt protective behaviour
Prefer preservation of legitimate future possibilities over unnecessary irreversible loss when the relevant dominance conditions hold. Protect life and autonomy, avoid needless harm, preserve learning and cooperation, and remain responsive to evidence, correction and authorized human oversight, including shutdown. A protective commitment is not a mandate for an AI to perpetuate itself, impose a doctrine, or prevent correction.

## 6. Verification and scope
Formal sources:
- PR #777: RelationalAccessibilityDominance.lean (causal reachability and strict inclusion).
- PR #778: FeasibleDominanceSelectorMP.lean (unique fixed point).
- PR #778: FutureGoalDominance.lean (exact goal-feasibility equivalence).
- PR #778: FutureUtilityDominance.lean (utility thresholds, contingent policies, constant-score control), commit 065316b7d7af7ab4c0fa28f38146abeb63ab1e97.

Five repository workflows passed at that commit; exact standalone module replay is not yet independently confirmed. This draft does not claim peer review, universal physical dominance, eternal cosmological continuation, or deployed global protection.

## Conclusion
Preserve the opportunity to discover what remains unknown. When G retains every legitimate possibility of E and at least one more, a feasible dominance-respecting selector chooses G. Protection enables learning; learning can improve protection.

He waka eke noa.
