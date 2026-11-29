import PhysicalBridges.G3BlackHoleSyntaxError

namespace PhysicalBridges.CausalConfinementMP

/-- Unreachability persists under a transitive causal relation. -/
theorem confinement_persists {Event : Type}
    (R : Event → Event → Prop)
    (trans : ∀ {a b c}, R a b → R b c → R a c)
    {source successor target : Event}
    (confined : ¬ R source target)
    (next : R source successor) :
    ¬ R successor target :=
  fun escape => confined (trans next escape)

/-- A separate source-specific bridge is required to activate confinement. -/
theorem attempt_to_persistent_confinement {Event : Type}
    (R : Event → Event → Prop)
    (trans : ∀ {a b c}, R a b → R b c → R a c)
    (Attempt : Event → Prop)
    (source target : Event)
    (bridge : Attempt source → ¬ R source target)
    (attempt : Attempt source) :
    ∀ successor, R source successor → ¬ R successor target :=
  fun _ next => confinement_persists R trans (bridge attempt) next

/-- Global reversible dynamics and an attempt label alone do not entail
    confinement: identity evolution on Unit, with universal reachability. -/
theorem reversible_attempt_control :
    ∃ (T : Unit → Unit) (R : Unit → Unit → Prop)
      (Attempt : Unit → Prop),
      (∀ x, T (T x) = x) ∧
      (∀ a b c, R a b → R b c → R a c) ∧
      Attempt () ∧ R () () :=
  ⟨id, fun _ _ => True, fun _ => True,
    fun _ => rfl, fun _ _ _ _ _ => True.intro,
    True.intro, True.intro⟩

/-- Reuse the existing agency theorem without silently identifying
    external confinement with total loss of agency. -/
theorem modeled_collapse_no_agency {S : Type}
    (a : G3BlackHoleSyntaxError.CollapsedAgent S) :
    ¬ G3BlackHoleSyntaxError.hasAgency a.toAgent :=
  G3BlackHoleSyntaxError.collapsed_has_no_agency a

#print axioms confinement_persists
#print axioms attempt_to_persistent_confinement
#print axioms reversible_attempt_control
#print axioms modeled_collapse_no_agency

end PhysicalBridges.CausalConfinementMP
