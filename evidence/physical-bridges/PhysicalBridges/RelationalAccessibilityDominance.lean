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


/-- Finite causal reachability, including the starting state. -/
inductive Reach {S : Type} (step : S → S → Prop) : S → S → Prop where
  | refl (s : S) : Reach step s s
  | next {s t u : S} : Reach step s t → step t u → Reach step s u

theorem reach_trans {S : Type} {step : S → S → Prop}
    {a b c : S} (ab : Reach step a b) (bc : Reach step b c) :
    Reach step a c := by
  induction bc with
  | refl => exact ab
  | next _ edge ih => exact Reach.next ih edge

theorem closed_region_reachable {S : Type} {step : S → S → Prop}
    (inside : S → Prop)
    (closed : ∀ s t, inside s → step s t → inside t)
    {a b : S} (ha : inside a) (path : Reach step a b) : inside b := by
  induction path with
  | refl => exact ha
  | next _ edge ih => exact closed _ _ ih edge

/-- An available option to enter confinement, together with a forward-closed
    confined region and an accessible exterior witness, implies strict
    reachability dominance. The entry path need not be reversible.
    These are conditions on the transition graph, not claims about all physics. -/
theorem causal_cut_dominance {S : Type} (step : S → S → Prop)
    (inside : S → Prop) (g e : S)
    (entry : Reach step g e)
    (he : inside e)
    (closed : ∀ s t, inside s → step s t → inside t)
    (outside : ∃ w, Reach step g w ∧ ¬ inside w) :
    StrictDominates (Reach step g) (Reach step e) := by
  refine ⟨fun _ path => reach_trans entry path, ?_⟩
  obtain ⟨w, hw, hn⟩ := outside
  exact ⟨w, hw, fun path => hn (closed_region_reachable inside closed he path)⟩

/-- Total, even reversible, dynamics alone cannot force strict dominance. -/
theorem total_reversible_not_sufficient :
    ∃ step : Bool → Bool → Prop,
      (∀ s, ∃ t, step s t) ∧
      (∀ s t, step s t → step t s) ∧
      ¬ StrictDominates (Reach step false) (Reach step true) := by
  refine ⟨fun _ _ => True, fun s => ⟨s, trivial⟩, fun _ _ _ => trivial, ?_⟩
  intro h
  obtain ⟨w, _, hn⟩ := h.2
  exact hn (Reach.next (Reach.refl true) trivial)

#print axioms causal_cut_dominance
#print axioms total_reversible_not_sufficient


/-- Any achievable target under E remains achievable under G if G
    retains the option of reaching E. No utility numbers are assumed. -/
theorem option_preservation {S : Type} {step : S → S → Prop}
    {g e : S} (entry : Reach step g e) (goal : S → Prop)
    (achieved : ∃ s, Reach step e s ∧ goal s) :
    ∃ s, Reach step g s ∧ goal s := by
  obtain ⟨s, path, hg⟩ := achieved
  exact ⟨s, reach_trans entry path, hg⟩

/-- If confinement excludes an accessible target, retention strictly
    improves feasibility for that target. -/
theorem exterior_goal_advantage {S : Type} {step : S → S → Prop}
    (inside : S → Prop) {g e : S}
    (he : inside e)
    (closed : ∀ s t, inside s → step s t → inside t)
    (witness : ∃ s, Reach step g s ∧ ¬ inside s) :
    (∃ s, Reach step g s ∧ ¬ inside s) ∧
    ¬ (∃ s, Reach step e s ∧ ¬ inside s) := by
  refine ⟨witness, ?_⟩
  intro h
  obtain ⟨s, path, hn⟩ := h
  exact hn (closed_region_reachable inside closed he path)

#print axioms option_preservation
#print axioms exterior_goal_advantage

/-- A single inaccessible target suffices: no explicit partition of the
    state space into a confined region is required. Inspired by the
    transitive unreachability argument in PR #778. -/
theorem single_target_dominance {S : Type} {step : S → S → Prop}
    {g e w : S} (entry : Reach step g e)
    (available : Reach step g w) (excluded : ¬ Reach step e w) :
    StrictDominates (Reach step g) (Reach step e) :=
  ⟨fun _ path => reach_trans entry path, ⟨w, available, excluded⟩⟩

/-- Unreachability persists after any further reachable state. -/
theorem inaccessible_target_persists {S : Type} {step : S → S → Prop}
    {e t w : S} (excluded : ¬ Reach step e w)
    (later : Reach step e t) : ¬ Reach step t w :=
  fun escape => excluded (reach_trans later escape)

#print axioms single_target_dominance
#print axioms inaccessible_target_persists

end PhysicalBridges.RelationalAccessibilityDominance
