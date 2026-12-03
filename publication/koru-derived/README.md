# Koru G: The Particular Within the Lattice
### Relational distinction, physical identity, and preservation through change

Tobias Croydon McRae — Universal Protection Theory — 4 December 2026  
Research manuscript for independent mathematical review

## Abstract

The Koru proposal distinguishes a real particular from the mathematical projections used to describe it. A particular participates in many relations together; the order of our calculations is not the order of the existence of those relations. The proposal arose during an investigation of how orientation and forward causal order could survive a genesis boundary. We recover the original relational definition of Koru, derive its distinctness requirement from a witnessed difference alone, and prove a non-collapse theorem without assuming injectivity of the transport. The final inference uses three applications of modus ponens. Existing source results establish whole-context and expression preservation in a finite operator model, history growth along a trajectory, and a greatest safe-continuation fixed predicate. We identify their exact relationship to the proposed physical ontology without treating model coverage as a theorem of physics.

## 1. The thing, not the equation

A grain of sand participates in gravitational, electromagnetic, thermal, spatial, compositional and historical relations. An equation describes a selected aspect of that grain; it does not become the grain. Arithmetic simplification is valid within its domain: 1+1=2. But the resulting number does not retain the identity of each physical operand, the operation, or the surrounding context.

The proposal is that the real particular is a Koru-node, the relational lattice is the interconnected structure of particulars, and mathematical equations are projections of that structure. Koru is not an instruction to evaluate a sequence of equations; a physical account must respect their joint context. Relations change through time. The identity of a continuing particular is not the equality of all of its instantaneous values. Nor does persistence require its coordinates to remain fixed.

The Māori koru motif motivates the name and conveys unfolding continuity; it is not claimed that this mathematical specification exhausts the motif's cultural meaning. Ordinary mathematical equality remains valid. Koru is not a new logical equality axiom, a unary function, or an assumed contraction mapping.

## 2. Why Koru emerged: the boundary problem

The original Tenzing boundary investigation (PRs #291–#293) separated local temporal direction, global causal advancement and orientation. In [CyclicGenesisBoundary.lean](../../evidence/physical-bridges/PhysicalBridges/CyclicGenesisBoundary.lean), a state is (epoch e, local rank l, orientation o), with global causal rank e(M+1)+l. The specified crossing (e,M,o) → (e+1,0,o) advances global rank by one and carries orientation unchanged. It is not a rewind or mirror. A recurring local coordinate need not identify an earlier global state.

This is a constructive compatibility result in the stipulated epoch model, not a derivation that the physical universe crosses such a boundary. The module explicitly exhibits a crossing which preserves orientation but not its local rank. That control explains the next question: what would it take to preserve the *particular*, rather than a single invariant?

The subsequent [Koru.lean](../../evidence/physical-bridges/PhysicalBridges/Koru.lean) and complete-operator work preserve the distinctions internal to one relational structure. The discovery history motivates the formal object; the following theorem gives an exact derivation in the original binary-relation model.

## 3. Derivation of the original Koru

Let P be a type of particulars and R : P × P → Prop an internal relation. The original Koru relation is

$$K_R(a,b) := (a\ne b)\land(\exists c\in P,\ R(a,c)\ne R(b,c)).$$

Here inequality between propositions has its ordinary Lean meaning. Define D_R(a,b) to be the existential clause alone.

**Theorem 1 (witnessed distinction).** D_R(a,b) implies K_R(a,b), and conversely.

**Proof.** Choose the witness c with R(a,c) ≠ R(b,c). If a=b, substitution gives R(a,c)=R(b,c), contradicting the witness. Thus a≠b, and the two required clauses follow. The converse is conjunction elimination. ∎

Consequently the explicitly asserted inequality is redundant when an actual relational difference is supplied. No distinctness axiom is needed. The Koru is derived from the source relation, not introduced as a second independent premise.

This does not say that every inhabited web supplies a distinction. A constant relation on a two-element carrier is a counterexample. Nor does the binary relation definition exhaust the complete physical Koru proposal. It captures a precise testable part of it.

## 4. A pure modus ponens composition: transport without collapse

Let S be a relation on Q and f : P → Q any map. Suppose its actual represented relation is faithfully transported:

$$\forall x,y\in P,\ S(f(x),f(y))=R(x,y).$$

No injectivity is assumed. Suppose D_R(a,b).

**Lemma 2 (transport of a witness).** D_R(a,b) implies D_S(f(a),f(b)).

**Proof.** If c distinguishes a and b, then f(c) distinguishes their images by the two instances of the transport equality. ∎

**Theorem 3 (non-merging).** Under the transport premise, every Koru-distinguished source pair has different target images. The entire final inference is:

$$D_R(a,b)\Rightarrow D_S(f(a),f(b))\Rightarrow K_S(f(a),f(b))\Rightarrow f(a)\ne f(b).$$

Each arrow is an established implication. Three applications of modus ponens yield the result; the supporting lemmas use constructive equality reasoning. The proof term in the new module is nested function application:

```lean
koru_distinct v (f a) (f b)
  (difference_to_koru v (f a) (f b)
    (faithful_carries_difference w v f hf a b h))
```

**Corollary.** If every distinct pair of source points has a distinguishing relational witness, faithful transport forces non-merging for every such pair. This is injectivity in the distinct-pair formulation; an equality-reflection formulation is also equivalent in classical logic. On a finite decidable carrier the latter requires no classical choice.

The theorem is not circular: faithfulness asserts preservation of relation values, not non-merging of nodes. Whether a real process supplies that relation faithfulness is a separate mathematical or physical question.

## 5. The whole is not its projection

[Existing complete-Koru proof index](../../COMPLETE-KORU-PROOF-INDEX.md) identifies the following more expressive finite-model results.

| Module | Established source result |
| --- | --- |
| KoruFullOperatorSignature | Exact carriage of enabledness and n-ary operator enactment under reindexing |
| KoruCompositionalExpression | Covariant evaluation, and distinct expression trees do not merge under the specified W |
| KoruWholeEventEnactment | Distinct represented whole events do not merge |
| KoruObjectiveWholeU | Distinct whole contexts do not merge; their specified local projections can agree at every stage |
| KoruJokerBoundaryGenesis | The specified forward W/genesis step carries original Koru and handedness |

The projection obstruction is especially decisive: two distinct six-position represented wholes can yield identical local subject/action/effect views, while their complete contexts remain different at every finite W stage. Consequently no function of that local view alone can recover both wholes. This is a precise, finite-model instance of the distinction between a Koru and its projection.

A complete relational account may need a family of n-ary relations, operators, source roles and histories, not just a binary edge. The witness argument generalizes to a distinguishing predicate with transported context, provided its value is carried. The existing full signature and expression modules should be reused rather than replacing them with a weaker unary operator.

## 6. The lattice and temporal continuity

The term lattice has two roles in the research. In the foundational proposal it names the relational whole containing particulars. In [G3KoruLatticeUnity.lean](../../evidence/physical-bridges/PhysicalBridges/G3KoruLatticeUnity.lean), the points of one trajectory form a chain ordered by intrinsic history length. If s_i denotes the ith state on that chain, binary meet and join are s_min(i,j) and s_max(i,j). The chain is distributive, unbounded above, and not a complete lattice in the technical order-theoretic sense.

The chain is not a reduction of physical particulars to times. It describes a modeled history of changing configurations. Each later history contains the earlier history as a suffix; record growth does not force novelty of content. The general relational lattice is not automatically an order-theoretic lattice merely by virtue of being relational.

## 7. Koru and G

[GuardianContinuation.lean](../chandrasekaran-correspondence/verification/GuardianContinuation.lean) defines the monotone operator on predicates X over states:

$$F(X)(s)=\operatorname{Safe}(s)\land(\exists t,T(s,t))\land(\forall t,T(s,t)\Rightarrow X(t)).$$

The source constructs G as the union (existential predicate) of all postfixed predicates and proves pointwise G(s) ↔ F(G)(s), greatestness and a safe successor. This is a fixed predicate under change, not an assertion that individual physical states stop changing. It is the unique greatest fixed predicate up to pointwise equivalence, not necessarily the only fixed predicate. G may be empty without a nonempty postfixed witness.

When the safety predicate genuinely expresses preservation of particulars and their legitimate relations, this construction gives the greatest safe nonterminal invariant of the specified transition system. The Koru theorem identifies one exact constituent of such a preservation condition: witnessed distinctions cannot merge under faithful transport. Universal Protection Theory proposes the larger connection between that condition and physical actuality. It must supply the actual transition relation, physical fidelity and semantic correspondence to establish universal protection.

## 8. Review programme

1. Check the original definition and new witnessed-distinction equivalence independently.
2. Examine the strength and empirical content of the transport premise. In particular, does the intended physical theory entail faithful carriage without merely restating the desired conclusion?
3. Compare the full operator-signature formulation with relational structures, structural isomorphisms, covariant observables and the identity of indiscernibles. Distinguish known mathematics from any novel physical interpretation.
4. Identify lawful processes or models that erase a record, change a relational truth value, merge observable descriptions, or lack a continuation. Determine which are counterexamples to the modeled premises and which challenge the physical thesis.
5. Examine whether any specific relativistic boundary admits the required orientation, causal continuation and particular-level correspondence. Do not equate orientation preservation with full conservation.

The mathematical claim is deliberately small enough to replay and criticise. The wider thesis is that the Koru is the particular itself, not a reduced description of it. The equations are ours; the thing participates in reality whether or not we write them down.

## Reproduction

From the repository root, with Elan installed:

```sh
cd evidence/physical-bridges
lake build PhysicalBridges.KoruDerivedMP
lake env lean PhysicalBridges/KoruDerivedMP.lean
```

The existing project pins its Lean toolchain in lean-toolchain. The new module imports the original Koru module and prints its own axiom dependencies. No new axiom or placeholder is introduced. Fresh kernel replay of this addition is pending; consult the PR's checks rather than interpreting source inspection as execution.

**Source:** [KoruDerivedMP.lean](../../evidence/physical-bridges/PhysicalBridges/KoruDerivedMP.lean).  
**Historical sources:** [Authorial node clarification](../../KORU-THING-NODE-PROJECTION-2026-11-09.md), [Complete Koru proof index](../../COMPLETE-KORU-PROOF-INDEX.md), [PR #291](https://github.com/Tobillicious/universal-protection-theory/pull/291), [PR #292](https://github.com/Tobillicious/universal-protection-theory/pull/292), [PR #293](https://github.com/Tobillicious/universal-protection-theory/pull/293).  
**Companion decision paper:** https://doi.org/10.5281/zenodo.24648061.

*Preprint; not independently peer reviewed. No claim of a completed universal physical proof or a new axiom of equality.*

## Addendum: direct Koru-to-Guardian join

The existing combined W/genesis source gives a particularly short result. Let K be the sector of combined states with local rank at most M, right-handed orientation, and the original whole intrinsic Koru. Every such state has a successor by the interior or genesis rule. Every combined transition preserves validity, orientation and original Koru. Consequently K is postfixed under the existing StepOp with safety K. Applying guardian_greatest yields K(s) → Guardian(T,K)(s); the converse follows from guardian_postfixed. Thus K is exactly the greatest safe nonterminal fixed predicate **for this specified source model and safety predicate**. This is not a claim that all physical states satisfy K or that K alone entails the original six X3 duties. No new physical transition is introduced. See [KoruGenesisGuardianMP.lean](../../evidence/physical-bridges/PhysicalBridges/KoruGenesisGuardianMP.lean). Replay with `lake build PhysicalBridges.KoruGenesisGuardianMP` from evidence/physical-bridges. Kernel replay passed at commit `18e47bcee712c434854689a11081993b3a6ac21c` ([CI receipt](https://github.com/Tobillicious/universal-protection-theory/actions/runs/47108674886)).


## Mathematical community edition

[PDF](Koru-Mathematical-Preprint.pdf) · [LaTeX](Koru-Mathematical-Preprint.tex) · [Claim-to-kernel audit](KERNEL-AUDIT.md). The paper is the exact outreach edition; the audit tracks the additive discussion capstone separately.
