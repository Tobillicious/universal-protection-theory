import PhysicalBridges.FutureGoalDominance

/-!
Decision-level consequences of accessibility inclusion.
The outcome space must encode relevant costs, risks, time and constraints.
No claim that inclusion holds for all physical alternatives, or that any
agent should preserve its own operation against authorized oversight.
-/
namespace PhysicalBridges.FutureUtilityDominance

open PhysicalBridges.FutureGoalDominance

/-- Every attainable score threshold under E remains attainable under G.
An arbitrary comparison relation is sufficient; no supremum is needed. -/
theorem every_utility_threshold_preserved
    {C V : Type} (g e : C → Prop)
    (inc : ∀ c, e c → g c)
    (utility : C → V) (meets : V → V → Prop) (threshold : V) :
    CanAchieve e (fun c => meets (utility c) threshold) →
    CanAchieve g (fun c => meets (utility c) threshold) :=
  (inclusion_iff_all_goal_feasibility g e).mp inc _

/-- In each information scenario, an already available E-policy remains
available under G, with precisely the same outcome and score.
No probability model or additional information is assumed. -/
theorem information_contingent_policy_preserved
    {I C V : Type} (g e : I → C → Prop)
    (inc : ∀ i c, e i c → g i c)
    (policy : I → C) (available : ∀ i, e i (policy i))
    (utility : I → C → V) :
    ∃ alternative : I → C,
      (∀ i, g i (alternative i)) ∧
      (∀ i, utility i (alternative i) = utility i (policy i)) :=
  ⟨policy, fun i => inc i _ (available i), fun _ => rfl⟩

/-- Strict inclusion is not strict superiority under every utility.
A constant utility assigns identical scores to all outcomes. -/
theorem constant_utility_control :
    ∃ (g e : Bool → Prop) (utility : Bool → Nat),
      ((∀ c, e c → g c) ∧ (∃ c, g c ∧ ¬ e c)) ∧
      (∀ a b, utility a = utility b) := by
  refine ⟨fun _ => True, fun c => c = false, fun _ => 0, ?_, ?_⟩
  · exact ⟨fun _ _ => True.intro, true, True.intro, by decide⟩
  · intro a b
    rfl

#print axioms every_utility_threshold_preserved
#print axioms information_contingent_policy_preserved
#print axioms constant_utility_control

end PhysicalBridges.FutureUtilityDominance
