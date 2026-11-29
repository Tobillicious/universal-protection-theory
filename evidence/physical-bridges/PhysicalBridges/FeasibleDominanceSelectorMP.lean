/-!
A decision-level result, not a physical recovery guarantee.
Route denotes a decision label, not a post-confinement physical state.
No assumption that an irreversible physical transition can be undone.
-/
namespace PhysicalBridges.FeasibleDominanceSelectorMP

inductive Route where
  | guardian
  | ender

def StrictDominates {C : Type} (access : Route → C → Prop)
    (a b : Route) : Prop :=
  (∀ c, access b c → access a c) ∧
  (∃ c, access a c ∧ ¬ access b c)

theorem guardian_fixed_of_feasible_dominance
    {C : Type} (access : Route → C → Prop)
    (feasible : Route → Route → Prop) (F : Route → Route)
    (hG : ∀ r, feasible r Route.guardian)
    (hDom : StrictDominates access Route.guardian Route.ender)
    (reject : ∀ r a, feasible r a → ¬ StrictDominates access a (F r)) :
    F Route.guardian = Route.guardian ∧
    F Route.ender = Route.guardian ∧
    (∀ r, F r = r → r = Route.guardian) := by
  have chooseG : ∀ r, F r = Route.guardian := by
    intro r
    cases h : F r with
    | guardian => rfl
    | ender =>
        exact False.elim ((reject r Route.guardian (hG r))
          (by rw [h]; exact hDom))
  exact ⟨chooseG _, chooseG _, fun r hr => hr.symm.trans (chooseG r)⟩

/-- If the Guardian option is physically inaccessible after an irreversible
transition, a selector required to choose feasible options cannot return it. -/
theorem inaccessible_guardian_not_selected
    (feasible : Route → Route → Prop) (F : Route → Route)
    (valid : ∀ r, feasible r (F r))
    (blocked : ¬ feasible Route.ender Route.guardian) :
    F Route.ender ≠ Route.guardian := by
  intro h
  apply blocked
  rw [← h]
  exact valid _

#print axioms guardian_fixed_of_feasible_dominance
#print axioms inaccessible_guardian_not_selected

end PhysicalBridges.FeasibleDominanceSelectorMP
