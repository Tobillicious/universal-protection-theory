# Effective Koru: search, uncertainty and non-merging

Companion to PR #780. Original Koru unchanged.

For a Boolean relation r on a carrier P and an enumeration p : Nat → P,
scan evaluates outgoing profiles on indices below its budget and returns a
distinguishing index or none. With effective implementations of r and p,
this is a computable finite search. Surjectivity of p implies that an
existing distinguishing witness is found at some finite budget.
Distinct-pair separation makes iterative search terminate on distinct pairs.
Neither surjectivity nor computability follows from the original Koru definition.

## Computability boundary

For a fixed universal machine, take run(e,t) to mean that machine e halts
on its designated input within t steps. The computable relation has row 0
constantly false and row e+1 equal to run(e,t). Then Koru(0,e+1) iff e halts.
A total decider for Koru on this particular structure would decide the
halting problem. The Lean module proves the equivalence for an arbitrary
Boolean bounded evaluator; the universal-machine instantiation and
undecidability theorem are not formalized in this PR.

The finite counterexample is separate: a budget of one misses a real
distinction at index one, and a budget of two finds it.

## Proposed protection rule

Require sound absence of represented distinction as a necessary
condition for authorizing an irreversible merge. A positive witness
then refutes authorization. A failed finite search cannot provide
that absence certificate in general. This is a conditional policy
theorem, not an ethical conclusion from computability alone.
Absence of represented distinction is not sufficient for consent,
physical identity, or permission to destroy. No global deployment.

## Questions for further research

* Which classes of structures admit effective or bounded separation?
* What complexity bounds follow from a known presentation?
* When is separation preserved across computable presentations and
  effective isomorphisms? What changes under partial observation?
* Can an independent certified decision procedure supply sufficient
  evidence for a specified limited operation?

Background reading: Rodney Downey and Alexander Melnikov, computable
structure theory manuscript, https://homepages.ecs.vuw.ac.nz/~melnikal/maindoc.pdf.
No novelty or independent endorsement is asserted.

## Verification

```sh
cd evidence/physical-bridges
lake build PhysicalBridges.KoruEffectiveWitness
lake build
lake env lean PhysicalBridges/KoruEffectiveWitness.lean
```

Fresh CI/kernel replay required. Source review alone is not verification.

## Verification receipt — 4 December 2026

Head `2f2b4e06384b4b0287dbd8526ae16eeef821b330`: all five workflows passed, including [520-job Lean replay](https://github.com/Tobillicious/universal-protection-theory/actions/runs/47217133646). Nine audited theorems use propext only; witnessed_merge_forbidden has no axiom dependencies. No sorryAx reported in these audits. Parent #780 has merged; this PR is retargeted to main and requires a fresh integration replay.
