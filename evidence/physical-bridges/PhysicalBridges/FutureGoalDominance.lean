/-!
Future-goal dominance: exact characterization of option inclusion.
Goals are predicates on a common outcome space. This is feasibility,
not a claim about utility, time costs, probabilities, or cosmology.
-/
namespace PhysicalBridges.FutureGoalDominance

def CanAchieve {C : Type} (access goal : C → Prop) : Prop :=
  ∃ c, access c ∧ goal c

theorem inclusion_iff_all_goal_feasibility
    {C : Type} (g e : C → Prop) :
    (∀ c, e c → g c) ↔
      (∀ goal : C → Prop, CanAchieve e goal → CanAchieve g goal) := by
  constructor
  · intro inc goal h
    obtain ⟨c, hc, hg⟩ := h
    exact ⟨c, inc c hc, hg⟩
  · intro h c hc
    obtain ⟨d, hd, eq⟩ := h (fun x => x = c) ⟨c, hc, rfl⟩
    exact eq ▸ hd

theorem strict_inclusion_iff_future_goal_advantage
    {C : Type} (g e : C → Prop) :
    ((∀ c, e c → g c) ∧ (∃ c, g c ∧ ¬ e c)) ↔
    ((∀ goal : C → Prop, CanAchieve e goal → CanAchieve g goal) ∧
      (∃ goal : C → Prop, CanAchieve g goal ∧ ¬ CanAchieve e goal)) := by
  constructor
  · rintro ⟨inc, w, hw, hn⟩
    refine ⟨(inclusion_iff_all_goal_feasibility g e).mp inc,
      fun x => x = w, ⟨w, hw, rfl⟩, ?_⟩
    rintro ⟨x, hx, eq⟩
    exact hn (eq ▸ hx)
  · rintro ⟨all, goal, hg, hn⟩
    obtain ⟨w, hw, hp⟩ := hg
    exact ⟨(inclusion_iff_all_goal_feasibility g e).mpr all,
      w, hw, fun he => hn ⟨w, he, hp⟩⟩

#print axioms inclusion_iff_all_goal_feasibility
#print axioms strict_inclusion_iff_future_goal_advantage

end PhysicalBridges.FutureGoalDominance
