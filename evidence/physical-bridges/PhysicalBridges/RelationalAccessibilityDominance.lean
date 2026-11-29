/-!
# Relational accessibility dominance

An abstract decision theorem, not a physical derivation.
The inclusion and strict witness must be supplied by a physical model.
No claim that arbitrary agents share the stated preference or decision rule.
-/
namespace PhysicalBridges.RelationalAccessibilityDominance

def StrictDominates {C : Type} (G E : C → Prop) : Prop :=
  (∀ c, E c → G c) ∧ (∃ c, G c ∧ ¬ E c)

theorem strict_accessibility_dominance {C : Type} (G E : C → Prop)
    (h : StrictDominates G E) :
    (∀ c, E c → G c) ∧ ¬ (∀ c, G c → E c) := by
  refine ⟨h.1, ?_⟩
  intro rev
  obtain ⟨c, hg, he⟩ := h.2
  exact he (rev c hg)

inductive Route where
  | guardian
  | ender

theorem unique_guardian_fixed_point {C : Type} (G E : C → Prop)
    (h : StrictDominates G E) (F : Route → Route)
    (select : StrictDominates G E → ∀ r, F r = Route.guardian) :
    F Route.guardian = Route.guardian ∧
    F Route.ender = Route.guardian ∧
    (∀ r, F r = r → r = Route.guardian) := by
  refine ⟨select h _, select h _, ?_⟩
  intro r hr
  exact hr.symm.trans (select h r)

#print axioms strict_accessibility_dominance
#print axioms unique_guardian_fixed_point

end PhysicalBridges.RelationalAccessibilityDominance
