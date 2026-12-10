# Guardian feasibility and optionality — 10 December 2026

Research-only audit, returning from cosmological hypotheses to the decision and implementation argument. No existing theorem modified. New finite enumeration is not a Lean kernel result.

## Reuse, not rebuild

- PhysicalBridges/FencedOptimiserInstrument.lean: guard_continues, harmless_passes, fenced_full_guardian_state and end_all_is_real_and_survived give a constructed nonempty model with separately falsifiable six duty relations; complete mediation and interpretation are by construction, not universal physical evidence.
- PhysicalBridges/SignedConsentFence.lean: signed_loss_is_self_authorized requires Unforgeable; signed_step_never_ends holds in the specified instrument.
- PhysicalBridges/G3GuardianFixedPointJoin.lean: signed_alive_in_guardian_fixed_point and signed_guardian_survives_any_proposal give a concrete model witnessing membership in the greatest safe nonterminal predicate. Greatest fixed predicate is not automatically the unique fixed predicate.
- PhysicalBridges/CathedralCutGuardianCriterion.lean: guardian_exists_iff_fibre_has_common_action and cut_refinement_preserves_guardian give the exact partial-observation common-action criterion. Add genuine successor existence separately if needed: GuardAction's universal successor condition alone can be vacuous.
- PhysicalBridges/G2FailClosedEnactmentBoundary.lean: rejection implies modeled HOLD, with independent EveryActualStepMediated needed to lift to actual effects.
- evidence/execution-boundary/G3-R6-FIXED-MARKER-ACTUAL-EFFECT-EVIDENCE-2026-11-17.md and G3-PROD-01-CERTIFICATION-EVIDENCE-LEDGER.md provide bounded marker-effect test evidence, not independent production or all-subject certification.

The exact feasibility condition at a cut o is: an available action a common to all protected states with observation o, with at least one genuine successor at each such state, all successors protected, and the actual effect relation independently refining the modeled transition relation. No complete state tomography or W uniqueness is required. This supplies a narrower purpose for the W investigation: ensure incompatible protective action sets are distinguishable, not necessarily every state.

## Optionality theorem and exact scope

Compare two independently feasible first actions G and E with equal accounting of remaining time, resources, capabilities and constraints. Define a COMMON outcome domain Y and post-decision reachable sets R_G and R_E of legitimate future task outcomes, with the goal only learned after the first action. If R_E is a subset of R_G, any later achievable goal from E is achievable from G. For finite nonempty sets and any utility u:Y->R, max_R_G u >= max_R_E u. If inclusion is proper, there is a utility with strict improvement (indicator of an outcome in R_G minus R_E); constant utilities tie. Therefore proper inclusion is weak dominance for all such utilities plus strict improvement for at least one, not strict preference for every unknown objective.

Constructed digital-task witness: a one-tick choice between an available resource-reserved reversible pause/resume path and irrevocable shutdown. After the choice, the common task-outcome alphabet is idle, taskA, taskB. The paused system can remain idle or resume either task within the model horizon; shutdown can remain idle only. The witness assumes the resume resource and time reservation are sufficient and task outcomes exclude prohibited effects; those are explicit model premises. R_E={idle}; R_G={idle,taskA,taskB}. The 27 utilities assigning values 0,1,2 to those three outcomes give 27 weak dominance cases, of which 13 strict and 14 tied.

Reproduce:
```python
from itertools import product
nweak=nstrict=ntie=0
for u in product(range(3),repeat=3):
    e=u[0]
    g=max(u)
    nweak += g>=e
    nstrict += g>e
    ntie += g==e
assert (nweak,nstrict,ntie)==(27,13,14)
```

Countercontrols: if a terminal action frees a resource needed for an independently legitimate task that maintaining the guardian consumes, reachability may instead be incomparable (e.g. R_E={idle,external_task}, R_G={idle,resumable_task}). If the compared outcome includes irreversible shutdown itself, G cannot match that outcome while preserving the system. Thus legitimate goal domain, shared external effects, and full time/resource accounting must be justified, not obtained by declaring all G effects preferable. A task maximizing current expected utility may tie even with proper inclusion. A selector rejecting strict option-set dominance is a separate decision rule; two-candidate uniqueness follows only under that rule.

## Proposed evidence route

For the bounded existing runtime, enumerate admissible task/effect outcomes after HOLD/resume vs irreversible disconnection on the same state, hardware, authority and budget. Demonstrate replayed matching witnesses for shared legitimate task outcomes and a legitimate additional retained capability; include overhead, expiry, outage and unavailable-recovery countercontrols. Test actual writer coverage independently, never clear HOLD or extend operational authority. This would establish an independently grounded bounded dominance witness, not universal feasibility or cosmology.
