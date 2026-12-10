import PhysicalBridges.KoruAccessibleRecovery
import PhysicalBridges.BCRDSourceCoverage
import PhysicalBridges.BCRDTransportedParticularMarker

/-!
# Fixed-probe temporal recovery under the frozen W source

Use the existing jointParity and relationZero operators, without
moving either probe with the subject. The ORDERED two-snapshot history
separates all six certified basis positions, whereas either probe
alone or one simultaneous snapshot does not.

This is mathematical observability of a particular calibrated source
model, not evidence that a physical observer can obtain both noiseless
readings without disturbing the dynamics. It covers pure basis
densities at the W-stage only, not general superpositions, the full
compound M3d process, real subject identity or authentic X3.
-/
namespace PhysicalBridges.KoruWTemporalRecovery

open PhysicalBridges.FrozenBCRDEvents
open PhysicalBridges.BCRDSourceCoverage
open PhysicalBridges.BCRDTransportedParticularMarker
open PhysicalBridges.Koru
open PhysicalBridges.KoruAccessibleRecovery

abbrev Reading := Int × Int
abbrev History := Reading × Reading

/-- Fixed source probes, evaluated by the trace form on the density. -/
def matrixRead (rho : Matrix6) : Reading :=
  (trace (mul rho jointParity), trace (mul rho relationZero))

/-- The equivalent readings on the certified pure basis states. -/
def basisRead (i : Index) : Reading :=
  (jointParity i i, relationZero i i)

theorem source_read_matches :
    ∀ i : Index, matrixRead (matrixUnit i i) = basisRead i := by
  decide

def matrixHistory (rho : Matrix6) : History :=
  (matrixRead rho, matrixRead (evolve rho))

def basisHistory (i : Index) : History :=
  (basisRead i, basisRead (permutation i))

/-- The second reading is computed from the actual W conjugation,
not selected from a candidate subject label. -/
theorem matrix_history_matches (i : Index) :
    matrixHistory (matrixUnit i i) = basisHistory i := by
  simp only [matrixHistory, basisHistory, coverage_action, source_read_matches]

/-- Exhaustive six-basis-state separation, with no assumed injection. -/
theorem basis_history_separates :
    ∀ i j : Index, basisHistory i = basisHistory j → i = j := by
  decide

theorem basis_history_injective : Function.Injective basisHistory := by
  intro i j h
  exact basis_history_separates i j h

/-- Exact actual-matrix reading history is injective on the certified
basis positions. This does not assert full matrix tomography. -/
theorem matrix_history_separates_basis :
    Function.Injective (fun i : Index => matrixHistory (matrixUnit i i)) := by
  intro i j h
  apply basis_history_separates i j
  simpa only [matrix_history_matches] using h

theorem single_snapshot_collision :
    (0 : Index) ≠ 2 ∧ basisRead 0 = basisRead 2 := by
  decide

theorem single_snapshot_not_injective : ¬ Function.Injective basisRead :=
  fun h => single_snapshot_collision.1 (h single_snapshot_collision.2)

def parityHistory (i : Index) : Int × Int :=
  ((basisRead i).1, (basisRead (permutation i)).1)

def relationHistory (i : Index) : Int × Int :=
  ((basisRead i).2, (basisRead (permutation i)).2)

theorem parity_alone_collision :
    (0 : Index) ≠ 5 ∧ parityHistory 0 = parityHistory 5 := by
  decide

theorem relation_alone_collision :
    (0 : Index) ≠ 4 ∧ relationHistory 0 = relationHistory 4 := by
  decide

/-- Explicit two-probe, two-stage positive/negative control.
This establishes minimality within these two fixed probes and
one/two consecutive sample windows, not among all possible probes. -/
theorem both_probes_and_two_stages :
    Function.Injective basisHistory ∧
    ¬ Function.Injective basisRead ∧
    ¬ Function.Injective parityHistory ∧
    ¬ Function.Injective relationHistory :=
  ⟨basis_history_injective, single_snapshot_not_injective,
   fun h => parity_alone_collision.1 (h parity_alone_collision.2),
   fun h => relation_alone_collision.1 (h relation_alone_collision.2)⟩

/-- At any externally indexed finite stage, the two consecutive
readings still uniquely identify the original basis carrier. -/
theorem any_finite_stage_history_separates (n : Nat) :
    Function.Injective (fun i : Index => basisHistory (trackedPosition i n)) := by
  intro i j h
  have hp : trackedPosition i n = trackedPosition j n := basis_history_injective h
  have hm := congrArg (markerAt (fun k : Index => k) n) hp
  simpa only [marker_history_tracks_original_basis_position] using hm

/-- Join to PR 784's accessible relational probe criterion:
ALL original binary-web predicates on the certified source basis
are propositionally recoverable from this fixed temporal signature. -/
theorem all_basis_web_probes_readable (w : Web Index) :
    Readable w (fun i : Index => matrixHistory (matrixUnit i i))
      (fun _ => True) := by
  apply (readable_iff_fiber_agreement w _ _).mpr
  intro i j h c _
  have he : i = j := matrix_history_separates_basis h
  subst j
  exact Iff.rfl

theorem original_koru_separated_by_actual_history (w : Web Index)
    (i j : Index) (h : koru w i j) :
    matrixHistory (matrixUnit i i) ≠ matrixHistory (matrixUnit j j) :=
  readable_preserves_all_koru_distinctions w
    (fun k : Index => matrixHistory (matrixUnit k k))
    (all_basis_web_probes_readable w) i j h

/-- Unnormalised equal mixtures, with common trace two. The same
collision holds after common normalisation over a rational field. -/
def middleMixture : Matrix6 :=
  fun i j => matrixUnit 2 2 i j + matrixUnit 3 3 i j

def rightMixture : Matrix6 :=
  fun i j => matrixUnit 4 4 i j + matrixUnit 5 5 i j

/-- Pure basis recovery does not extend to all diagonal densities:
these distinct equal-trace matrices have identical histories. -/
theorem mixed_state_history_collision :
    trace middleMixture = trace rightMixture ∧
    middleMixture ≠ rightMixture ∧
    matrixHistory middleMixture = matrixHistory rightMixture := by
  refine ⟨by decide, ?_, by decide⟩
  intro h
  have he := congrArg (fun m : Matrix6 => m 2 2) h
  exact (by decide : middleMixture 2 2 ≠ rightMixture 2 2) he

#print axioms mixed_state_history_collision
#print axioms source_read_matches
#print axioms matrix_history_matches
#print axioms basis_history_separates
#print axioms matrix_history_separates_basis
#print axioms both_probes_and_two_stages
#print axioms any_finite_stage_history_separates
#print axioms all_basis_web_probes_readable
#print axioms original_koru_separated_by_actual_history

end PhysicalBridges.KoruWTemporalRecovery
