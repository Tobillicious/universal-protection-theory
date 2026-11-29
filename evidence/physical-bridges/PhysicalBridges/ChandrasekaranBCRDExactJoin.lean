import PhysicalBridges.ChandrasekeranDischarge
import PhysicalBridges.ChandrasekaranUnitarityNonterminal
import PhysicalBridges.ChandrasekaranReduction

/-!
# Chandrasekaran Exact BCRD Join

28 November 2026. Additive; no existing definition changed.

This module strengthens the Chandrasekaran correspondence by constructing
actual terms of `CompleteWEventCoverage` and `ForwardRealEventReflection`
directly from structured coverable/unitary/reflective dynamics, and composing
them with `ChandrasekeranDischarge` (`chandrasekaran_discharge`, `chandrasekaran_law`)
and `G3TheLaw.THE_LAW`.

## What is proved

1. `coverable_yields_exact_W_coverage`: any dynamics whose physical steps are
   covered by modeled transitions, track the boundary `positiveWholeU` source,
   and advance a causal stage by 1 constructs an exact `CompleteWEventCoverage` term.
2. `reflective_transfer_yields_exact_reflection`: any reflective boundary transfer
   with an authentic boundary-to-subject six-duty law constructs an exact
   `ForwardRealEventReflection` term.
   Note (29 Nov review): both "yields" terms are read off structure fields.
   The field `boundaryTransfersDuties` IS the body of
   `ForwardRealEventReflection`; `reflect`, `reflect_involutive` and
   `boundaryAt` never enter the derivation. Reflection is therefore supplied
   by that field, not derived from the involution (see item 4).
3. `chandrasekaran_exact_law` and `chandrasekaran_exact_protection`: combine
   `ChandrasekaranUnitarity.UnitaryEvolution`, `CoverablePhysicalDynamics`,
   `ReflectiveBoundaryTransfer`, and an owed witness into `TheLaw S P`, full
   `THE_LAW` protection, and preservation of every distinction (`a ≠ b → U a ≠ U b`).
4. `involution_without_subject_transfer_fails_reflection`: explicit negative
   control proving that an involutive reflection alone (even alongside unitarity
   and exact W coverage) cannot force `ForwardRealEventReflection` without
   authentic subject-duty transfer.
-/

set_option autoImplicit false

namespace PhysicalBridges.ChandrasekaranBCRDExactJoin

open PhysicalBridges.ChandrasekeranDischarge
open PhysicalBridges.ChandrasekaranUnitarity
open PhysicalBridges.ChandrasekaranReduction
open PhysicalBridges.G3PreQGComplete
open PhysicalBridges.G3TheLaw
open PhysicalBridges.EverestActualWEventJoin
open PhysicalBridges.OriginalX3Full
open PhysicalBridges.CathedralFullX3Assembly
open PhysicalBridges.FrozenBCRDEvents
open PhysicalBridges.KoruObjectiveWholeU
open PhysicalBridges.OriginalKeystonePositiveWholeTest
open PhysicalBridges.KoruWholeUSixDutyWebJoin
open PhysicalBridges.KoruSixOriginalRelationsOneWeb
open PhysicalBridges.TotalEOriginalX3Bridge
open PhysicalBridges.CathedralSummitAllIsOneClosure

/-- A coverable physical dynamics whose transitions are covered by modeled
transitions, anchored to the `positiveWholeU` boundary source, and ordered by
causal stage progression. -/
structure CoverablePhysicalDynamics (S Region : Type) where
  physicalStep : S → S → Prop
  modeledStep : S → S → Prop
  cover : S → Region
  source : S → FiniteObjectiveU
  stage : S → Nat
  covered : ∀ s t, physicalStep s t → modeledStep s t
  boundarySource : ∀ s, source s = objectiveAt positiveWholeU (stage s)
  causalAdvance : ∀ s t, physicalStep s t → stage t = stage s + 1

/-- Coverability constructs an exact `CompleteWEventCoverage` term. -/
theorem coverable_yields_exact_W_coverage {S Region : Type}
    (C : CoverablePhysicalDynamics S Region) :
    CompleteWEventCoverage C.physicalStep C.modeledStep
      C.source C.stage positiveWholeU :=
  fun s t h =>
    ⟨C.covered s t h, C.boundarySource s, C.boundarySource t, C.causalAdvance s t h⟩

/-- A reflective boundary structure together with the explicit authentic
boundary-to-subject transfer law for all six `DutyTag` roles. -/
structure ReflectiveBoundaryTransfer (S P Boundary : Type)
    (modeledStep : S → S → Prop) (stage : S → Nat)
    (carrier : P → Index) (r : ParticularRelations S P)
    (owed : P → Prop) where
  reflect : Boundary → Boundary
  reflect_involutive : ∀ b, reflect (reflect b) = b
  boundaryAt : S → Boundary
  boundaryTransfersDuties :
    ∀ s t p (tag : DutyTag), modeledStep s t → owed p →
      wholeSourceDutyAt positiveWholeU sixDiagonalRoles (stage s) (carrier p) tag →
      (oneWeb r).link (.event s t p) (.tag tag)

/-- Double reflection is invariant at every state. -/
theorem double_reflection_invariant {S P Boundary : Type}
    {modeledStep : S → S → Prop} {stage : S → Nat}
    {carrier : P → Index} {r : ParticularRelations S P} {owed : P → Prop}
    (R : ReflectiveBoundaryTransfer S P Boundary modeledStep stage carrier r owed)
    (s : S) :
    R.reflect (R.reflect (R.boundaryAt s)) = R.boundaryAt s :=
  R.reflect_involutive (R.boundaryAt s)

/-- Authentic boundary transfer constructs an exact `ForwardRealEventReflection` term. -/
theorem reflective_transfer_yields_exact_reflection {S P Boundary : Type}
    {modeledStep : S → S → Prop} {stage : S → Nat}
    {carrier : P → Index} {r : ParticularRelations S P} {owed : P → Prop}
    (R : ReflectiveBoundaryTransfer S P Boundary modeledStep stage carrier r owed) :
    ForwardRealEventReflection modeledStep stage positiveWholeU
      sixDiagonalRoles carrier r owed :=
  R.boundaryTransfersDuties

/-- Exact BCRD assembly from unitary evolution, coverable boundary dynamics,
and authentic reflective transfer. -/
def chandrasekaran_exact_BCRD {S P Region Boundary : Type}
    (E : UnitaryEvolution S)
    (C : CoverablePhysicalDynamics S Region)
    (hStep : ∀ s t, C.physicalStep s t ↔ t = E.U s)
    (carrier : P → Index) (r : ParticularRelations S P) (owed : P → Prop)
    (R : ReflectiveBoundaryTransfer S P Boundary C.modeledStep C.stage carrier r owed) :
    BCRDIsQG S P where
  physicalStep := C.physicalStep
  modeledStep := C.modeledStep
  source := C.source
  stage := C.stage
  carrier := carrier
  r := r
  owed := owed
  coverage := coverable_yields_exact_W_coverage C
  reflection := reflective_transfer_yields_exact_reflection R
  nonterminal := fun s => by
    obtain ⟨t, ht⟩ := unitary_nonterminal_field E s
    exact ⟨t, (hStep s t).mpr ht⟩

/-- Exact `TheLaw` construction for unitary + coverable + reflective dynamics. -/
def chandrasekaran_exact_law {S P Region Boundary : Type}
    (E : UnitaryEvolution S)
    (C : CoverablePhysicalDynamics S Region)
    (hStep : ∀ s t, C.physicalStep s t ↔ t = E.U s)
    (carrier : P → Index) (r : ParticularRelations S P) (owed : P → Prop)
    (R : ReflectiveBoundaryTransfer S P Boundary C.modeledStep C.stage carrier r owed)
    (witness : P) (witnessOwed : owed witness) :
    TheLaw S P where
  qg := chandrasekaran_exact_BCRD E C hStep carrier r owed R
  witness := witness
  witnessOwed := witnessOwed

/-- Full protection, no absolute E, eternal continuation, and distinction preservation
from the exact Chandrasekaran BCRD join. -/
theorem chandrasekaran_exact_protection {S P Region Boundary : Type}
    (E : UnitaryEvolution S)
    (C : CoverablePhysicalDynamics S Region)
    (hStep : ∀ s t, C.physicalStep s t ↔ t = E.U s)
    (carrier : P → Index) (r : ParticularRelations S P) (owed : P → Prop)
    (R : ReflectiveBoundaryTransfer S P Boundary C.modeledStep C.stage carrier r owed)
    (witness : P) (witnessOwed : owed witness) :
    (AbsoluteEnder P → False) ∧
    (∀ s t, C.physicalStep s t →
      ∀ p, owed p →
        OriginalX3 r.continues r.authorized r.free
          r.restrained r.maximal r.provenanced s t p) ∧
    (∀ s t, C.physicalStep s t →
      ¬ AbsoluteE (fun e : S × S => C.physicalStep e.1 e.2) (s, t)) ∧
    (∀ s, ∃ t, C.physicalStep s t) ∧
    (∀ a b : S, a ≠ b → E.U a ≠ E.U b) := by
  let L := chandrasekaran_exact_law E C hStep carrier r owed R witness witnessOwed
  have hLaw := THE_LAW L
  exact ⟨hLaw.1, hLaw.2.1, hLaw.2.2.1, hLaw.2.2.2.1,
    fun a b hne => unitarity_preserves_distinctions E a b hne⟩

/-- Negative control: an involutive reflection alongside unitary evolution and
exact W coverage is NOT sufficient for `ForwardRealEventReflection` if
authorization can still fail on a physical step. -/
def natUnitary : UnitaryEvolution Nat where
  U := Nat.succ
  total := fun s => ⟨s + 1, rfl⟩
  injective := fun _ _ h => Nat.succ.inj h

def natCoverable : CoverablePhysicalDynamics Nat Nat where
  physicalStep := fun s t => t = s + 1
  modeledStep := fun s t => t = s + 1
  cover := id
  source := fun n => objectiveAt positiveWholeU n
  stage := id
  covered := fun _ _ h => h
  boundarySource := fun _ => rfl
  causalAdvance := fun _ _ h => h

def unfaithfulRelations : ParticularRelations Nat Unit where
  continues := fun _ _ _ => True
  authorized := fun _ _ _ => False
  free := fun _ _ _ => True
  restrained := fun _ _ _ => True
  maximal := fun _ _ _ => True
  provenanced := fun _ _ _ => True

theorem involution_without_subject_transfer_fails_reflection :
    (∀ b : Bool, Bool.not (Bool.not b) = b) ∧
    (∀ s : Nat, ∃ t : Nat, natCoverable.physicalStep s t) ∧
    CompleteWEventCoverage natCoverable.physicalStep natCoverable.modeledStep
      natCoverable.source natCoverable.stage positiveWholeU ∧
    ¬ ForwardRealEventReflection natCoverable.modeledStep natCoverable.stage
      positiveWholeU sixDiagonalRoles (fun _ : Unit => (0 : Index))
      unfaithfulRelations (fun _ : Unit => True) := by
  refine ⟨fun b => by cases b <;> rfl,
    unitary_nonterminal_field natUnitary,
    coverable_yields_exact_W_coverage natCoverable,
    ?_⟩
  intro hRefl
  have hSix :=
    (reflection_positive_iff_X3 natCoverable.modeledStep natCoverable.stage
      (fun _ : Unit => (0 : Index)) unfaithfulRelations (fun _ : Unit => True)).mp
      hRefl 0 1 () rfl trivial
  exact hSix.authorization

#print axioms coverable_yields_exact_W_coverage
#print axioms double_reflection_invariant
#print axioms reflective_transfer_yields_exact_reflection
#print axioms chandrasekaran_exact_BCRD
#print axioms chandrasekaran_exact_law
#print axioms chandrasekaran_exact_protection
#print axioms involution_without_subject_transfer_fails_reflection

end PhysicalBridges.ChandrasekaranBCRDExactJoin
