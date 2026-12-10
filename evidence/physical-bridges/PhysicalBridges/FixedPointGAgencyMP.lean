import PhysicalBridges.G3BlackHoleSyntaxError

/-! Explicit MP interface for the physical endpoint. No physical premise
is discharged by this interface. Agency uses the existing goal-reachability
definition, not an assertion of total information loss. -/

namespace PhysicalBridges.FixedPointGAgencyMP

open PhysicalBridges.G3BlackHoleSyntaxError

universe u v

theorem tear_no_agency_of_correspondence
    {Event : Type u} {S : Type v}
    (tear horizon : Event → Prop)
    (subject : Event → Agent S)
    (tearToHorizon : ∀ e, tear e → horizon e)
    (horizonToCollapse : ∀ e, horizon e →
      ∃ c : CollapsedAgent S, c.toAgent = subject e)
    (e : Event) (h : tear e) :
    ¬ hasAgency (subject e) := by
  obtain ⟨c, hc⟩ := horizonToCollapse e (tearToHorizon e h)
  rw [← hc]
  exact collapsed_has_no_agency c

/-- A full endpoint requires distinct evidence for each loss predicate. -/
theorem total_loss_of_components
    {Outcome : Type u}
    (identityLost informationLost agencyLost actionLost computationLost : Outcome → Prop)
    (o : Outcome)
    (hi : identityLost o) (hf : informationLost o)
    (hg : agencyLost o) (ha : actionLost o) (hc : computationLost o) :
    identityLost o ∧ informationLost o ∧ agencyLost o ∧ actionLost o ∧ computationLost o :=
  ⟨hi, hf, hg, ha, hc⟩

#print axioms tear_no_agency_of_correspondence
#print axioms total_loss_of_components

end PhysicalBridges.FixedPointGAgencyMP
