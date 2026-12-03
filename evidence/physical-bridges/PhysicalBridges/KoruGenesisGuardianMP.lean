import PhysicalBridges.KoruCyclicGenesisForwardJoin
import PhysicalBridges.G3GuardianFixedPointJoin

/-! Direct coinductive join of the original W/genesis model.
No new physical transition or Koru definition; safety here is the
valid, right-handed, intrinsically Koru-bearing sector, not original X3.
-/
namespace PhysicalBridges.KoruGenesisGuardianMP

open PhysicalBridges.KoruCyclicGenesisForwardJoin
open PhysicalBridges.KoruObjectiveWholeU
open PhysicalBridges.KoruDirectorNontrivialSector
open PhysicalBridges.KoruWActionFixedSymmetry
open PhysicalBridges.G3GuardianFixedPointJoin

abbrev B := PhysicalBridges.CyclicGenesisBoundary.localRank

def KoruSector (M : Nat) (s : Combined) : Prop :=
  B s.1 ≤ M ∧ combinedHandedness s = true ∧ WholeHasIntrinsicKoru s.2

theorem valid_has_successor (M : Nat) (s : Combined)
    (h : B s.1 ≤ M) : ∃ t, combinedStep M s t := by
  rcases s with ⟨⟨e, l, o⟩, U⟩
  change l ≤ M at h
  by_cases hl : l < M
  · exact ⟨((e, l + 1, o), objectiveStep U), Or.inl ⟨hl, rfl⟩, rfl⟩
  · have he : l = M := by omega
    exact ⟨((e + 1, 0, o), objectiveStep U), Or.inr ⟨he, rfl⟩, rfl⟩

theorem step_keeps_valid (M : Nat) (s t : Combined)
    (h : combinedStep M s t) : B t.1 ≤ M := by
  rcases h.1 with ⟨hl, ht⟩ | ⟨_, ht⟩
  · rw [ht]
    exact Nat.succ_le_of_lt hl
  · rw [ht]
    exact Nat.zero_le M

theorem sector_closed (M : Nat) (s t : Combined)
    (h : combinedStep M s t) (hs : KoruSector M s) : KoruSector M t :=
  ⟨step_keeps_valid M s t h,
   (each_combined_event_preserves_right_handedness M s t h).trans hs.2.1,
   (each_combined_event_preserves_original_Koru M s t h).mpr hs.2.2⟩

theorem koru_postfixed (M : Nat) :
    Postfixed (combinedStep M) (KoruSector M) (KoruSector M) :=
  fun s hs => ⟨hs, valid_has_successor M s hs.1,
    fun t ht => sector_closed M s t ht hs⟩

/-- The final Koru-to-Guardian implication is a single application. -/
theorem koru_to_guardian_mp (M : Nat) (s : Combined) :
    KoruSector M s → Guardian (combinedStep M) (KoruSector M) s :=
  guardian_greatest (combinedStep M) (KoruSector M) (KoruSector M)
    (koru_postfixed M) s

/-- In this model the Koru sector is exactly the greatest safe
nonterminal fixed predicate for its stated safety condition. -/
theorem koru_sector_iff_guardian (M : Nat) (s : Combined) :
    KoruSector M s ↔ Guardian (combinedStep M) (KoruSector M) s :=
  ⟨koru_to_guardian_mp M s,
   fun h => (guardian_postfixed (combinedStep M) (KoruSector M) s h).1⟩

#print axioms valid_has_successor
#print axioms step_keeps_valid
#print axioms sector_closed
#print axioms koru_postfixed
#print axioms koru_to_guardian_mp
#print axioms koru_sector_iff_guardian

end PhysicalBridges.KoruGenesisGuardianMP
