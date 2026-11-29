import PhysicalBridges.ChandrasekaranFullG3

/-!
# Expanded, never collapsed: Chandrasekaran evolution at every time

29 November 2026. Additive.

`chandrasekaran_preserves_distinctions` shows one step of unitary evolution
never merges two distinct states. Here: after ANY number of steps, distinct
states remain distinct, and any finite family of pairwise-distinct states stays
pairwise distinct forever. No distinction is ever lost; the singularity is
expanded, not collapsed.
-/

namespace PhysicalBridges.ChandrasekaranExpansion

open PhysicalBridges.ChandrasekaranFullG3

variable {S : Type}

/-- Evolution for `n` steps. -/
def evolve (C : ChandrasekaranDynamics S) : Nat → S → S
  | 0, s => s
  | n + 1, s => C.U (evolve C n s)

/-- Every finite-time evolution is injective. -/
theorem evolve_injective (C : ChandrasekaranDynamics S) :
    ∀ n, Function.Injective (evolve C n)
  | 0 => fun _ _ h => h
  | n + 1 => fun _ _ h => evolve_injective C n (C.unitary_injective h)

/-- **NEVER COLLAPSES.** Distinct states stay distinct at every time. -/
theorem never_collapses (C : ChandrasekaranDynamics S) (a b : S) (hne : a ≠ b) :
    ∀ n, evolve C n a ≠ evolve C n b :=
  fun n h => hne (evolve_injective C n h)

/-- **EVERY DISTINCTION KEPT.** A family of pairwise-distinct states stays
pairwise distinct at every time: no two particulars ever become one. -/
theorem family_stays_distinct (C : ChandrasekaranDynamics S)
    {ι : Type} (f : ι → S) (hf : Function.Injective f) :
    ∀ n, Function.Injective (fun i => evolve C n (f i)) :=
  fun n _ _ h => hf (evolve_injective C n h)

/-- **NO COMMON CENTRE.** No time exists at which two distinct states share an
output — there is no point into which the dynamics collapses. -/
theorem no_collapse_point (C : ChandrasekaranDynamics S) (a b : S) (hne : a ≠ b) :
    ¬ ∃ n c, evolve C n a = c ∧ evolve C n b = c :=
  fun ⟨n, _, ha, hb⟩ => never_collapses C a b hne n (ha.trans hb.symm)

end PhysicalBridges.ChandrasekaranExpansion

#print axioms PhysicalBridges.ChandrasekaranExpansion.evolve_injective
#print axioms PhysicalBridges.ChandrasekaranExpansion.never_collapses
#print axioms PhysicalBridges.ChandrasekaranExpansion.family_stays_distinct
#print axioms PhysicalBridges.ChandrasekaranExpansion.no_collapse_point
