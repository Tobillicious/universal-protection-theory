import PhysicalBridges.FencedTotalEOriginalSixJoin
import PhysicalBridges.ChandrasekaranReduction

/-!
# Coverage is exactly the clock, and independent of the six duties

29 November 2026. Additive; no definition changed.

Strengthens `PhysicsFenceFusion.coverage_not_forced_by_X3`, whose relations are
all `True`. Here every counterexample uses the fenced instrument's GENUINE,
falsifiable duties (`FencedOptimiserInstrument.relations`).

1. `coverage_iff_clock`: when the model tracks every physical step, coverage
   holds IF AND ONLY IF every step advances the clock by one.
2. `x3_without_coverage`: on the fenced instrument all six genuine duties hold
   at every step and the dynamics never stops, yet with the clock stopped
   coverage fails.
3. `coverage_without_x3`: with the clock running but the fence removed,
   coverage holds and the duties fail on the kill-everyone step.
4. `coverage_independent_of_x3`: so coverage and the six duties are logically
   independent. Given that the model tracks every physical step and the source
   is read from the clock, coverage holds iff the clock ticks.
-/

namespace PhysicalBridges.CoverageIndependence

open PhysicalBridges.FencedOptimiserInstrument
open PhysicalBridges.FencedTotalEOriginalSixJoin
open PhysicalBridges.ChandrasekaranReduction
open PhysicalBridges.CathedralFullX3Assembly
open PhysicalBridges.OriginalX3Full
open PhysicalBridges.EverestActualWEventJoin
open PhysicalBridges.KoruObjectiveWholeU
open PhysicalBridges.OriginalKeystonePositiveWholeTest

/-- **COVERAGE IS EXACTLY THE CLOCK.** -/
theorem coverage_iff_clock {S : Type} (step : S → S → Prop) (clock : S → Nat) :
    CompleteWEventCoverage step step
        (fun s => objectiveAt positiveWholeU (clock s)) clock positiveWholeU ↔
      ∀ s t, step s t → clock t = clock s + 1 :=
  ⟨fun h s t hs => (h s t hs).2.2.2, coverage_of_clock step clock⟩

/-- A concrete world of `n` beings. -/
def someWorld (n : Nat) : World n :=
  ⟨fun _ => 0, fun _ => false, fun _ => 0, fun _ => false⟩

/-- **GENUINE DUTIES WITHOUT COVERAGE.** On the fenced instrument, all six
falsifiable duties hold at every step and every state has a successor, but a
stopped clock leaves coverage false. -/
theorem x3_without_coverage (n : Nat) :
    (∀ s t : World n, ∀ p : Fin n, (instrument n).step s t →
      OriginalX3 (relations n).continues (relations n).authorized
        (relations n).free (relations n).restrained
        (relations n).maximal (relations n).provenanced s t p) ∧
    (∀ s : World n, ∃ t, (instrument n).step s t) ∧
    ¬ CompleteWEventCoverage (instrument n).step (instrument n).step
        (fun _ => objectiveAt positiveWholeU 0) (fun _ => 0) positiveWholeU := by
  refine ⟨fun s t p h => ?_, fun s => ⟨guard s s.level, s.level, rfl⟩, ?_⟩
  · obtain ⟨a, rfl⟩ := h
    exact ⟨guard_continues s a p, guard_authorized s a p, guard_free s a p,
      guard_restrained s a p, guard_maximal s a p, guard_provenanced s a p⟩
  intro hCov
  have h := (hCov (someWorld n) (guard (someWorld n) (someWorld n).level)
    ⟨(someWorld n).level, rfl⟩).2.2.2
  exact Nat.succ_ne_zero 0 h.symm

/-- The unfenced dynamics with a running clock. -/
def unfencedClocked (z w : World 1 × Nat) : Prop :=
  (∃ a, w.1 = unfenced z.1 a) ∧ w.2 = z.2 + 1

/-- The genuine duties, read on the world component. -/
def liftedRelations : ParticularRelations (World 1 × Nat) (Fin 1) where
  continues := fun z w p => (relations 1).continues z.1 w.1 p
  authorized := fun z w p => (relations 1).authorized z.1 w.1 p
  free := fun z w p => (relations 1).free z.1 w.1 p
  restrained := fun z w p => (relations 1).restrained z.1 w.1 p
  maximal := fun z w p => (relations 1).maximal z.1 w.1 p
  provenanced := fun z w p => (relations 1).provenanced z.1 w.1 p

/-- **COVERAGE WITHOUT THE DUTIES.** A running clock gives coverage, yet with
the fence removed the genuine duties fail on the kill-everyone step. -/
theorem coverage_without_x3 :
    CompleteWEventCoverage unfencedClocked unfencedClocked
        (fun z => objectiveAt positiveWholeU z.2) Prod.snd positiveWholeU ∧
    ¬ (∀ z w : World 1 × Nat, ∀ p : Fin 1, unfencedClocked z w →
        OriginalX3 liftedRelations.continues liftedRelations.authorized
          liftedRelations.free liftedRelations.restrained
          liftedRelations.maximal liftedRelations.provenanced z w p) := by
  refine ⟨coverage_of_clock unfencedClocked Prod.snd (fun _ _ h => h.2), ?_⟩
  intro hAll
  have hx := hAll (demo, 0) (unfenced demo endAll, 1) 0 ⟨⟨endAll, rfl⟩, rfl⟩
  exact fence_is_load_bearing.1 hx.1

/-- **INDEPENDENCE.** Neither coverage nor the six genuine duties implies the
other. Given the model tracks every step and the source is read from the
clock, coverage is exactly the clock (`coverage_iff_clock`); in the
Chandrasekaran laws it is supplied by his clock. -/
theorem coverage_independent_of_x3 :
    (∃ (n : Nat) (step : World n → World n → Prop),
      (∀ s t p, step s t →
        OriginalX3 (relations n).continues (relations n).authorized
          (relations n).free (relations n).restrained
          (relations n).maximal (relations n).provenanced s t p) ∧
      ¬ CompleteWEventCoverage step step
          (fun _ => objectiveAt positiveWholeU 0) (fun _ => 0) positiveWholeU) ∧
    (CompleteWEventCoverage unfencedClocked unfencedClocked
        (fun z => objectiveAt positiveWholeU z.2) Prod.snd positiveWholeU ∧
      ¬ (∀ z w p, unfencedClocked z w →
        OriginalX3 liftedRelations.continues liftedRelations.authorized
          liftedRelations.free liftedRelations.restrained
          liftedRelations.maximal liftedRelations.provenanced z w p)) :=
  ⟨⟨1, (instrument 1).step, (x3_without_coverage 1).1, (x3_without_coverage 1).2.2⟩,
   coverage_without_x3⟩

end PhysicalBridges.CoverageIndependence

#print axioms PhysicalBridges.CoverageIndependence.coverage_iff_clock
#print axioms PhysicalBridges.CoverageIndependence.x3_without_coverage
#print axioms PhysicalBridges.CoverageIndependence.coverage_without_x3
#print axioms PhysicalBridges.CoverageIndependence.coverage_independent_of_x3
