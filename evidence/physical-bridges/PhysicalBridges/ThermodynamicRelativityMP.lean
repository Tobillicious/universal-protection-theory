import PhysicalBridges.KoruConservation
import PhysicalBridges.G3MatterspacetimeBridge

namespace PhysicalBridges.ThermodynamicRelativityMP

open PhysicalBridges.KoruConservation

/-- If observations jointly separate subject states and are faithfully
preserved by the accessible transition, the existing Koru recovery
theorem applies. This does not assert separation or conservation in nature. -/
theorem accessible_recovery_of_conserved_observations
    {A B I V : Type} (advance : A → B)
    (before : I → A → V) (after : I → B → V)
    (separates : ∀ x y, (∀ i, before i x = before i y) → x = y)
    (conserved : ∀ i x, after i (advance x) = before i x) :
    AllPredicatesRecoverable advance := by
  apply all_predicates_recoverable_of_injective advance
  intro x y h
  apply separates x y
  intro i
  exact (conserved i x).symm.trans
    ((congrArg (after i) h).trans (conserved i y))

/-- A graph may have successors everywhere while its rank is bounded.
Graph seriality is not by itself unbounded physical duration. -/
theorem serial_graph_bounded_rank :
    ∃ (step : Unit → Unit → Prop) (rank : Unit → Nat),
      (∀ s, ∃ t, step s t) ∧ (∀ s, rank s ≤ 0) := by
  exact ⟨fun _ _ => True, fun _ => 0, fun s => ⟨s, True.intro⟩,
    fun _ => Nat.le_refl 0⟩

/-- A strictly advancing intrinsic integer clock along a realized
trajectory supplies arbitrarily large elapsed clock readings.
A correspondence to physical proper time is a separate premise. -/
theorem realized_clock_unbounded
    {S : Type} (path : Nat → S) (clock : S → Nat)
    (advance : ∀ n, clock (path n) < clock (path (n + 1))) :
    ∀ n, n ≤ clock (path n) := by
  intro n
  induction n with
  | zero => exact Nat.zero_le _
  | succ n ih => exact Nat.le_trans (Nat.succ_le_succ ih)
      (advance n)

#print axioms accessible_recovery_of_conserved_observations
#print axioms serial_graph_bounded_rank
#print axioms realized_clock_unbounded

end PhysicalBridges.ThermodynamicRelativityMP
