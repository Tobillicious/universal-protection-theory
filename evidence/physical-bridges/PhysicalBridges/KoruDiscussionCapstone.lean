import PhysicalBridges.KoruDerivedMP
import PhysicalBridges.KoruGenesisGuardianMP

/-! Exact joins from the 4 December Koru discussion. No new source dynamics,
physical coverage assumptions, or replacement of the original Koru. -/
namespace PhysicalBridges.KoruDiscussionCapstone

open PhysicalBridges.Koru
open PhysicalBridges.KoruDerivedMP
open PhysicalBridges.FrozenBCRDEvents
open PhysicalBridges.BCRDTransportedParticularMarker
open PhysicalBridges.KoruObjectiveWholeU
open PhysicalBridges.KoruCyclicGenesisForwardJoin
open PhysicalBridges.KoruGenesisGuardianMP
open PhysicalBridges.KoruWActionFixedSymmetry
open PhysicalBridges.G3GuardianFixedPointJoin

/-- Faithfulness is derived from the actual finite W source, not stipulated
as an extra premise for this instance. -/
theorem objective_W_faithful (U : FiniteObjectiveU) (n : Nat) :
    Faithful (sourceWholeWeb U) (sourceWholeWeb (objectiveAt U n))
      (fun i => trackedPosition i n) :=
  fun i j => propext (complete_objective_link_carriage U i j n)

/-- The new three-MP non-collapse proof instantiated on the old W model. -/
theorem objective_W_no_merge_mp (U : FiniteObjectiveU) (n : Nat)
    (i j : Index) (h : ProfileDifference (sourceWholeWeb U) i j) :
    trackedPosition i n ≠ trackedPosition j n :=
  no_merge_mp (sourceWholeWeb U) (sourceWholeWeb (objectiveAt U n))
    (fun k => trackedPosition k n) (objective_W_faithful U n) i j h

/-- A genuine original distinction, not an empty fixed predicate. -/
theorem witnessed_sector (M : Nat) :
    KoruSector M ((0, 0, true), KoruWitnessObjective) :=
  ⟨Nat.zero_le M, rfl, ⟨2, 3, genuine_objective_koru_distinction⟩⟩

theorem witnessed_guardian (M : Nat) :
    Guardian (combinedStep M) (KoruSector M)
      ((0, 0, true), KoruWitnessObjective) :=
  koru_to_guardian_mp M _ (witnessed_sector M)

/-- K itself is a fixed predicate, pointwise. -/
theorem koru_sector_fixed (M : Nat) (s : Combined) :
    KoruSector M s ↔ StepOp (combinedStep M) (KoruSector M) (KoruSector M) s :=
  ⟨koru_postfixed M s, fun h => h.1⟩

/-- The complete pointwise K = G = F(G) statement. -/
theorem koru_guardian_fixed_chain (M : Nat) (s : Combined) :
    (KoruSector M s ↔ Guardian (combinedStep M) (KoruSector M) s) ∧
    (Guardian (combinedStep M) (KoruSector M) s ↔
      StepOp (combinedStep M) (KoruSector M)
        (Guardian (combinedStep M) (KoruSector M)) s) :=
  ⟨koru_sector_iff_guardian M s, guardian_fixed (combinedStep M) (KoruSector M) s⟩

/-- Three-MP composition, isolated from the supporting proofs. -/
theorem three_mp {P Q R L : Prop}
    (hPQ : P → Q) (hQR : Q → R) (hRL : R → L) (hP : P) : L :=
  hRL (hQR (hPQ hP))

/-- The explicit three-MP route from the sector to F(G). -/
theorem koru_to_fixed_guardian_three_mp (M : Nat) (s : Combined) :
    KoruSector M s →
      StepOp (combinedStep M) (KoruSector M)
        (Guardian (combinedStep M) (KoruSector M)) s :=
  three_mp (koru_postfixed M s)
    (fun h => guardian_greatest (combinedStep M) (KoruSector M) (KoruSector M)
      (koru_postfixed M) s h.1)
    (guardian_fixed (combinedStep M) (KoruSector M) s).mp

/-- A flat two-point web admits exact carriage by a merging map.
Faithfulness without separation is not enough for global injectivity. -/
theorem flat_faithful_merge :
    Faithful flatWeb flatWeb (fun _ => false) ∧
      (true : Bool) ≠ false ∧
      (fun _ : Bool => false) true = (fun _ : Bool => false) false :=
  ⟨fun _ _ => rfl, by decide, rfl⟩

#print axioms objective_W_faithful
#print axioms objective_W_no_merge_mp
#print axioms witnessed_sector
#print axioms witnessed_guardian
#print axioms koru_sector_fixed
#print axioms koru_guardian_fixed_chain
#print axioms three_mp
#print axioms koru_to_fixed_guardian_three_mp
#print axioms flat_faithful_merge

end PhysicalBridges.KoruDiscussionCapstone
