import PhysicalBridges.G3MatterspacetimeBridge

/-! Reuse the existing MST successor theorem. A representation of time
is not a certificate that each represented transition is realized.
The transport below requires coverage of actual states and forward
realization of model edges. It does not assert either about cosmology. -/
namespace PhysicalBridges.FixedPointGMSTProgressMP

open PhysicalBridges.G3GeodesicBridge
open PhysicalBridges.G3MatterspacetimeBridge

theorem mst_progress_transport
    {S : Type} (physical : S → S → Prop) (decode : Nat → S)
    (coverage : ∀ s : S, ∃ n : Nat, decode n = s)
    (realization : ∀ n m : Nat, MSTSpacetime.next n m →
      physical (decode n) (decode m)) :
    ∀ s : S, ∃ t : S, physical s t := by
  intro s
  obtain ⟨n, hn⟩ := coverage s
  obtain ⟨m, hm⟩ := mst_is_complete n
  exact ⟨decode m, hn ▸ realization n m hm⟩

/-- Intrinsic time with two complete events and one forward transition.
There is no external clock and no represented empty event; nevertheless
the last event has no successor. This is a logical control, not a
claim that the actual cosmos has a final event. -/
def finiteEvent (s : Bool) : MSTEvent Nat :=
  ⟨1, 0, if s then 1 else 0⟩

def finiteNext (s t : Bool) : Prop := s = false ∧ t = true

theorem intrinsic_time_control :
    (∀ s : Bool, isComplete (finiteEvent s)) ∧
    finiteNext false true ∧
    (∀ t : Bool, ¬ finiteNext true t) := by
  refine ⟨fun s => event_completeness (finiteEvent s), ⟨rfl, rfl⟩, ?_⟩
  intro t h
  cases h.1

#print axioms mst_progress_transport
#print axioms intrinsic_time_control

end PhysicalBridges.FixedPointGMSTProgressMP
