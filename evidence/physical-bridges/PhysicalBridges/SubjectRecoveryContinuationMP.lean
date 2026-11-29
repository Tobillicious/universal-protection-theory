import PhysicalBridges.G3KoruLatticeUnity
import PhysicalBridges.ChandrasekeranDischarge

namespace PhysicalBridges.SubjectRecoveryContinuationMP

theorem subject_recovery_composes
    {A B C : Type}
    (f : A → B) (g : B → C)
    (r : B → A) (s : C → B)
    (hf : ∀ x, r (f x) = x)
    (hg : ∀ y, s (g y) = y) :
    ∀ x, r (s (g (f x))) = x := by
  intro x
  rw [hg, hf]

/-- A total model successor yields nonterminal physical continuation
only when every actual state admits its realization. -/
theorem nonterminal_from_realized_successor
    {S M : Type}
    (physicalStep : S → S → Prop)
    (encode : S → M) (next : M → M)
    (realize : ∀ s, ∃ t, physicalStep s t ∧ encode t = next (encode s)) :
    ∀ s, ∃ t, physicalStep s t :=
  fun s => let ⟨t, h, _⟩ := realize s; ⟨t, h⟩

/-- Inhabitation and a reversible total mathematical map do not ensure
that the independently specified physical relation has any successor. -/
theorem reversible_model_without_physical_successor :
    ∃ (next : Unit → Unit) (physicalStep : Unit → Unit → Prop),
      (∀ s, next (next s) = s) ∧
      Nonempty Unit ∧
      ¬ (∀ s, ∃ t, physicalStep s t) := by
  refine ⟨id, fun _ _ => False, fun _ => rfl, ⟨()⟩, ?_⟩
  intro h
  obtain ⟨_, bad⟩ := h ()
  exact bad

#print axioms subject_recovery_composes
#print axioms nonterminal_from_realized_successor
#print axioms reversible_model_without_physical_successor

end PhysicalBridges.SubjectRecoveryContinuationMP
