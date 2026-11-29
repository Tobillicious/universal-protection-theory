import PhysicalBridges.PhysicsFenceFusion

/-!
# The theory is consistent: a model in which every premise holds

29 November 2026. Additive.

The Lean kernel accepts a theorem only with a proof, so every compiled theorem
is true as stated, relative to Lean's logic. What can further be shown inside
Lean is that the premises are not contradictory: here is one concrete model in
which all premises of the physics-and-fence law hold at once — Chandrasekaran
dynamics (`natDynamics`), a signature scheme with unforgeability, two beings,
complete mediation and a witness. A contradictory theory would have no model,
so the premises are jointly consistent and the theory is not vacuous.

(Lean's own consistency cannot be proved inside Lean — Gödel's second
incompleteness theorem — and is not claimed here.)
-/

namespace PhysicalBridges.TheoryIsConsistent

open PhysicalBridges.PhysicsFenceFusion
open PhysicalBridges.ChandrasekaranFullG3
open PhysicalBridges.SignedConsentFence
open PhysicalBridges.SignedConsentTheLawBridge
open PhysicalBridges.G3TheLaw

/-- A signature scheme: a signature bit verifies exactly when it is set. -/
def modelScheme : SigScheme Unit Unit Bool := ⟨fun _ _ σ => σ⟩

/-- Unforgeability holds in the model. -/
theorem modelUnforgeable :
    Unforgeable (n := 2) modelScheme (fun _ => ()) (fun _ _ => True) :=
  fun _ _ _ _ => trivial

/-- **THE MODEL.** THE LAW for Chandrasekaran dynamics with every effect fenced,
for two beings. -/
def theModel : TheLaw (Nat × SignedState 2) (Fin 2) :=
  fusedTheLaw 1 natDynamics modelScheme (fun _ => ()) (fun _ _ _ => ())
    (fun _ _ => True) modelUnforgeable false

/-- **THE PREMISES ARE CONSISTENT.** -/
theorem theory_is_consistent : Nonempty (TheLaw (Nat × SignedState 2) (Fin 2)) :=
  ⟨theModel⟩

/-- No argument can show the premises refute themselves. -/
theorem premises_not_contradictory :
    ¬ (TheLaw (Nat × SignedState 2) (Fin 2) → False) :=
  fun h => h theModel

/-- In the model, the full content holds: all six duties at every fused step, no
absolute E, eternal continuation, and the physics never collapses. -/
theorem model_content :
    (∀ z w, fusedStep natDynamics modelScheme (fun _ : Fin 2 => ()) (fun _ _ _ => ()) z w →
      ∀ p, OriginalX3Full.OriginalX3
        (fusedRelations (S := Nat) modelScheme (fun _ => ()) (fun _ _ _ => ()) (fun _ _ => True)).continues
        (fusedRelations (S := Nat) modelScheme (fun _ => ()) (fun _ _ _ => ()) (fun _ _ => True)).authorized
        (fusedRelations (S := Nat) modelScheme (fun _ => ()) (fun _ _ _ => ()) (fun _ _ => True)).free
        (fusedRelations (S := Nat) modelScheme (fun _ => ()) (fun _ _ _ => ()) (fun _ _ => True)).restrained
        (fusedRelations (S := Nat) modelScheme (fun _ => ()) (fun _ _ _ => ()) (fun _ _ => True)).maximal
        (fusedRelations (S := Nat) modelScheme (fun _ => ()) (fun _ _ _ => ()) (fun _ _ => True)).provenanced
        z w p) ∧
    (∀ z, ∃ w, fusedStep natDynamics modelScheme (fun _ : Fin 2 => ()) (fun _ _ _ => ()) z w) ∧
    (∀ a b : Nat, a ≠ b → ∀ k,
      ChandrasekaranExpansion.evolve natDynamics k a ≠ ChandrasekaranExpansion.evolve natDynamics k b) :=
  let c := fused_content natDynamics modelScheme (fun _ : Fin 2 => ()) (fun _ _ _ => ())
    (fun _ _ => True) modelUnforgeable false
  ⟨fun z w h => (c.1 z w h).1, c.2.1, c.2.2⟩

end PhysicalBridges.TheoryIsConsistent

#print axioms PhysicalBridges.TheoryIsConsistent.theory_is_consistent
#print axioms PhysicalBridges.TheoryIsConsistent.premises_not_contradictory
#print axioms PhysicalBridges.TheoryIsConsistent.model_content
