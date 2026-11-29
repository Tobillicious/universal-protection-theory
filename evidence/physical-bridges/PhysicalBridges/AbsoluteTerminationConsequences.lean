import PhysicalBridges.FutureUtilityDominance

/-!
Absolute termination versus retained future options in a specified domain.
Outcomes here are subsequent intentional achievements, not terminal payoffs.
Ordinary shutdown, authorized oversight and safe retirement are not identified
with absolute termination. No physical realization or mandatory agent policy
is asserted.
-/
namespace PhysicalBridges.AbsoluteTerminationConsequences

open PhysicalBridges.FutureGoalDominance

def AbsoluteTermination {C : Type} (e : C → Prop) : Prop :=
  ∀ c, ¬ e c

theorem termination_excludes_every_future_goal {C : Type}
    (e : C → Prop) (h : AbsoluteTermination e) :
    ∀ goal : C → Prop, ¬ CanAchieve e goal := by
  intro goal achieved
  obtain ⟨c, hc, _⟩ := achieved
  exact h c hc

theorem retained_witness_strict_dominance {C : Type}
    (g e : C → Prop) (h : AbsoluteTermination e)
    (retained : ∃ c, g c) :
    (∀ c, e c → g c) ∧ (∃ c, g c ∧ ¬ e c) := by
  obtain ⟨w, hw⟩ := retained
  exact ⟨fun c he => False.elim (h c he), w, hw, h w⟩

/-- Any independently specified family of goals, including observation,
learning, communication and correction, is excluded by absolute termination.
Positive feasibility is required separately for each goal under G. -/
theorem goal_family_asymmetry {C I : Type}
    (g e : C → Prop) (goal : I → C → Prop)
    (h : AbsoluteTermination e)
    (retained : ∀ i, CanAchieve g (goal i)) :
    ∀ i, CanAchieve g (goal i) ∧ ¬ CanAchieve e (goal i) :=
  fun i => ⟨retained i, termination_excludes_every_future_goal e h (goal i)⟩

/-- A particular meaningful score threshold separates the two routes. -/
theorem retained_threshold_advantage {C V : Type}
    (g e : C → Prop) (h : AbsoluteTermination e)
    (utility : C → V) (meets : V → V → Prop) (k : V)
    (retained : CanAchieve g (fun c => meets (utility c) k)) :
    CanAchieve g (fun c => meets (utility c) k) ∧
      ¬ CanAchieve e (fun c => meets (utility c) k) :=
  ⟨retained, termination_excludes_every_future_goal e h _⟩

#print axioms termination_excludes_every_future_goal
#print axioms retained_witness_strict_dominance
#print axioms goal_family_asymmetry
#print axioms retained_threshold_advantage

end PhysicalBridges.AbsoluteTerminationConsequences
