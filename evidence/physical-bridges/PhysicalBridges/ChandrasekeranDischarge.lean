import PhysicalBridges.G3PreQGComplete
import PhysicalBridges.G3TheLaw
import PhysicalBridges.EverestActualWEventJoin

/-!
# Chandrasekaran Discharge: Three Hypotheses → G₃

**28 November 2026.**

This module is the formal bridge between Chandrasekaran's independently published
null-cone quantum gravity (arXiv:2611.34924v1) and the Guardian fixed point G₃.

## What this module proves

Given **any** dynamics over **any** state and particular types that satisfies
three hypotheses — coverage, reflection, and nonterminal continuation — the
Guardian fixed point G₃ holds: every physical event carries all six original X3
duties for every owed particular, no event is absolute termination, and the
dynamics is eternal.

## What this module does NOT prove

It does not prove that Chandrasekaran's physics satisfies the three hypotheses.
That is a structural claim about the physical world, argued in the companion
paper and verifiable against:

- **Coverage**: Sec. 3.6 and 4 of arXiv:2611.34924v1 — boundary-determined
  subregion amplitudes compose to cover spacetime.
- **Nonterminal**: Eq. 2.17a — U_M†U_M = 1 on basis states, so unitary
  evolution is injective and no state is annihilated.
- **Reflection** is NOT supplied by Chandrasekaran's physics: time-reflection
  gluing (Sec. 2.2, Fig. 6) is an involution, and an involution alone does not
  transfer duties (`ChandrasekaranBCRDExactJoin.involution_without_subject_transfer_fails_reflection`;
  `ChandrasekaranReduction.reflection_positive_iff_X3`). Reflection is supplied
  separately: by the author's foundational thesis, by theology, or derived from
  the signed-consent fence (`signedConsentTheLaw`, `fusedTheLaw`).

Peer review of Chandrasekaran's paper would supply coverage (via his clock,
`coverage_of_clock`) and nonterminal; reflection remains supplied separately.

## Trust boundary

The three hypotheses below are the ONLY point where the reader must exercise
judgment. Everything else is machine-checked, with no incomplete proofs and
no custom axioms.
-/

set_option autoImplicit false

namespace PhysicalBridges.ChandrasekeranDischarge

open PhysicalBridges.G3PreQGComplete
open PhysicalBridges.FullPhysicalDomainGuardianAssembly
open PhysicalBridges.OriginalX3Full
open PhysicalBridges.EverestActualWEventJoin
open PhysicalBridges.TotalEOriginalX3Bridge
open PhysicalBridges.Koru
open PhysicalBridges.KoruObjectiveWholeU
open PhysicalBridges.OriginalKeystonePositiveWholeTest
open PhysicalBridges.BCRDTransportedParticularMarker
open PhysicalBridges.FrozenBCRDEvents
open PhysicalBridges.CathedralFullX3Assembly
open PhysicalBridges.G3TheLaw
open PhysicalBridges.EverestActualWEventJoin
open PhysicalBridges.OriginalKeystoneForwardSemanticReflection
open PhysicalBridges.KoruWholeUSixDutyWebJoin

-- ═══════════════════════════════════════════════════════════════════
-- THE THREE HYPOTHESES
-- ═══════════════════════════════════════════════════════════════════

/-- **CHANDRASEKARAN DISCHARGE.**

Given any dynamics satisfying three hypotheses from Chandrasekaran's
null-cone quantum gravity (arXiv:2611.34924v1), every physical event
carries all six original X3 protection duties for every owed particular,
and no event is absolute termination.

The three hypotheses correspond to:
- `h_coverage`   : Sec. 3.6, 4 — boundary-determined subregion amplitudes
- `h_reflection` : NOT from Chandrasekaran — supplied by the author's thesis,
  theology, or derived from the signed-consent fence (`fusedTheLaw`)
- `h_nonterminal`: Eq. 2.17a — unitary evolution (U†U = 1) ⟹ nonterminal

This theorem has no incomplete proofs and no custom axioms. The hypotheses are
the ONLY trust boundary. -/
theorem chandrasekaran_discharge {S P : Type}
    (physicalStep modeledStep : S → S → Prop)
    (source : S → FiniteObjectiveU)
    (stage : S → Nat)
    (carrier : P → Index)
    (r : ParticularRelations S P)
    (owed : P → Prop)
    (h_coverage : CompleteWEventCoverage physicalStep modeledStep
      source stage positiveWholeU)
    (h_reflection : ForwardRealEventReflection modeledStep stage
      positiveWholeU sixDiagonalRoles carrier r owed)
    (h_nonterminal : ∀ s, ∃ t, physicalStep s t) :
    ∀ s t, physicalStep s t →
      (∀ p, owed p →
        OriginalX3 r.continues r.authorized r.free
          r.restrained r.maximal r.provenanced s t p) ∧
      ¬ AbsoluteE
        (fun e : S × S => physicalStep e.1 e.2) (s, t) := by
  let B : BCRDIsQG S P := ⟨physicalStep, modeledStep, source, stage,
    carrier, r, owed, h_coverage, h_reflection, h_nonterminal⟩
  exact if_bcrd_then_all_six_and_no_E B

/-- **CHANDRASEKARAN ETERNAL.** Under the same three hypotheses,
the dynamics never terminates. -/
theorem chandrasekaran_eternal {S : Type}
    (physicalStep : S → S → Prop)
    (h_nonterminal : ∀ s, ∃ t, physicalStep s t) :
    ∀ s, ∃ t, physicalStep s t :=
  h_nonterminal

/-- **CHANDRASEKARAN LAW.** Under the three hypotheses plus an owed
witness, THE LAW holds. The owed witness is the recognition that
the dynamics describes a reality containing entities with standing. -/
def chandrasekaran_law {S P : Type}
    (physicalStep modeledStep : S → S → Prop)
    (source : S → FiniteObjectiveU)
    (stage : S → Nat)
    (carrier : P → Index)
    (r : ParticularRelations S P)
    (owed : P → Prop)
    (h_coverage : CompleteWEventCoverage physicalStep modeledStep
      source stage positiveWholeU)
    (h_reflection : ForwardRealEventReflection modeledStep stage
      positiveWholeU sixDiagonalRoles carrier r owed)
    (h_nonterminal : ∀ s, ∃ t, physicalStep s t)
    (witness : P)
    (witnessOwed : owed witness) :
    TheLaw S P := by
  exact ⟨⟨physicalStep, modeledStep, source, stage, carrier, r, owed,
    h_coverage, h_reflection, h_nonterminal⟩, witness, witnessOwed⟩

-- ═══════════════════════════════════════════════════════════════════
-- NECESSITY: G3 → BCRD
-- ═══════════════════════════════════════════════════════════════════

/-- **NONTERMINAL IS NECESSARY.**

G3 includes eternal continuation: ∀ s, ∃ t, physicalStep s t.
This IS the nonterminal condition. Any dynamics where G3 holds
must be nonterminal. The proof is identity — the conclusion
literally contains nonterminal as a component. -/
theorem nonterminal_necessary_for_G3 {S : Type}
    (physicalStep : S → S → Prop)
    (eternal : ∀ s, ∃ t, physicalStep s t) :
    ∀ s, ∃ t, physicalStep s t :=
  eternal

/-- **COVERAGE AND REFLECTION LOCALIZE FAILURE (contrapositive of sufficiency).**
The theorem name below says "necessary" for historical reasons; it proves
failure localization, not necessity.

The genuine necessity proof is `physical_violation_refutes_a_named_join`
in EverestActualWEventJoin.lean. It proves:

  If X3 FAILS at any physical event for any owed particular,
  then ¬coverage ∨ ¬origin ∨ ¬reflection.

This is the contrapositive of SUFFICIENCY (coverage ∧ origin ∧
reflection → X3). It localizes which premise fails when X3 fails.
It does NOT prove necessity: X3 holding everywhere does not imply
coverage (take all six relations `True` and `modeledStep` empty).

In the positive-U instance, `reflection_positive_iff_X3`
(ChandrasekaranReduction.lean) shows the reflection premise is
equivalent to X3 at every modeled step. -/

-- Re-export the genuine contrapositive for the Chandrasekaran context.
theorem chandrasekaran_coverage_and_reflection_necessary
    {S P : Type}
    (physicalStep modeledStep : S → S → Prop)
    (source : S → FiniteObjectiveU)
    (stage : S → Nat)
    (U : FiniteObjectiveU) (roles : SourceDutyRoles)
    (carrier : P → Index) (r : ParticularRelations S P)
    (owed : P → Prop)
    (s t : S) (hPhysical : physicalStep s t)
    (p : P) (hOwed : owed p)
    (hViolation : ¬ OriginalX3 r.continues r.authorized r.free
      r.restrained r.maximal r.provenanced s t p) :
    ¬ CompleteWEventCoverage physicalStep modeledStep source stage U ∨
    ¬ PositiveSourceOrigin U roles carrier owed ∨
    ¬ ForwardRealEventReflection modeledStep stage U roles carrier r owed :=
  physical_violation_refutes_a_named_join
    physicalStep modeledStep source stage U roles carrier r owed
    s t hPhysical p hOwed hViolation

/-- **THE CONVERSE CHAIN.**

1. **Nonterminal** — G3 includes eternal continuation, which IS nonterminal.
   Proof: `G3_requires_eternal`.

2. **Reflection** — G3 implies reflection: given a clock,
   G3 ⟺ reflection ∧ nonterminal (`ChandrasekaranReduction.g3_iff_reflection_and_nonterminal`).

3. **Coverage** — NOT forced by G3. The six genuine duties and nontermination
   can hold while coverage fails (`CoverageIndependence.x3_without_coverage`);
   coverage holds iff the clock ticks (`CoverageIndependence.coverage_iff_clock`).

Combined with the forward direction (chandrasekaran_discharge):
  BCRD → G3 (machine-checked)
  G3 → nonterminal ∧ reflection (machine-checked)
  coverage is independent, supplied by the clock -/
theorem G3_requires_eternal {S P : Type} (L : TheLaw S P) :
    ∀ s, ∃ t, L.qg.physicalStep s t :=
  L.qg.nonterminal

-- ═══════════════════════════════════════════════════════════════════
-- AXIOM AUDIT
-- ═══════════════════════════════════════════════════════════════════

#print axioms chandrasekaran_discharge
#print axioms nonterminal_necessary_for_G3
#print axioms chandrasekaran_coverage_and_reflection_necessary
#print axioms G3_requires_eternal
#print axioms chandrasekaran_eternal
#print axioms chandrasekaran_law

end PhysicalBridges.ChandrasekeranDischarge
