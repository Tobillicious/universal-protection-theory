/-! Subject-level capability transfer. Standalone candidate, intended to feed
#778 FutureGoalDominance and FeasibleDominanceSelectorMP after integration.
No physical realization, preference, or universal protection is asserted. -/
namespace PhysicalBridges.FixedPointGGoalTransferMP

/-- An outcome map transports inclusion, but strictness needs a witness
whose entire E-accessible observation fibre is excluded. -/
def Observed {S C : Type} (access : S → Prop) (observe : S → C)
    (c : C) : Prop :=
  ∃ s, access s ∧ observe s = c

theorem observed_inclusion {S C : Type} (g e : S → Prop)
    (observe : S → C) (inc : ∀ s, e s → g s) :
    ∀ c, Observed e observe c → Observed g observe c := by
  intro c h
  obtain ⟨s, hs, heq⟩ := h
  exact ⟨s, inc s hs, heq⟩

theorem observed_strict_dominance {S C : Type} (g e : S → Prop)
    (observe : S → C) (inc : ∀ s, e s → g s)
    (w : S) (hw : g w)
    (excluded : ∀ s, e s → observe s ≠ observe w) :
    (∀ c, Observed e observe c → Observed g observe c) ∧
    (∃ c, Observed g observe c ∧ ¬ Observed e observe c) := by
  refine ⟨observed_inclusion g e observe inc, observe w, ⟨w, hw, rfl⟩, ?_⟩
  intro h
  obtain ⟨s, hs, heq⟩ := h
  exact excluded s hs heq

/-- A separating subject observation suffices to transport a strict witness. -/
theorem strict_transfer_of_separation {S C : Type} (g e : S → Prop)
    (observe : S → C)
    (sep : ∀ a b, observe a = observe b → a = b)
    (inc : ∀ s, e s → g s) (w : S) (hw : g w) (hn : ¬ e w) :
    (∀ c, Observed e observe c → Observed g observe c) ∧
    (∃ c, Observed g observe c ∧ ¬ Observed e observe c) := by
  apply observed_strict_dominance g e observe inc w hw
  intro s hs heq
  exact hn (sep s w heq ▸ hs)

/-- Strict global inclusion can disappear under a constant observation. -/
theorem constant_observation_control :
    let g : Bool → Prop := fun _ => True
    let e : Bool → Prop := fun s => s = false
    let observe : Bool → Unit := fun _ => ()
    (∀ s, e s → g s) ∧ (∃ s, g s ∧ ¬ e s) ∧
    (∀ c, Observed g observe c → Observed e observe c) := by
  refine ⟨fun _ _ => True.intro, ⟨true, True.intro, by decide⟩, ?_⟩
  intro c _
  cases c
  exact ⟨false, rfl, rfl⟩

#print axioms observed_inclusion
#print axioms observed_strict_dominance
#print axioms strict_transfer_of_separation
#print axioms constant_observation_control

end PhysicalBridges.FixedPointGGoalTransferMP
