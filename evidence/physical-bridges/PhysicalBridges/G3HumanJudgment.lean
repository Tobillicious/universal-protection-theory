import PhysicalBridges.GKoruGodModusPonens

/-!
# Human judgment and the theological Guardian implication

Each reviewer can supply their own theological proposition and interpretation
of aroha. For each interpretation, the two substantive implications are
explicit. Once they are supplied, that reviewer's theological premise
suffices for the original six X3 duties on the same event and subject domain.

A report of assent is a different proposition from the premise affirmed.
The counterexample also allows assent by a person who never reviewed
the inference. Neither result attributes endorsement to any actual person.
-/

namespace PhysicalBridges.G3HumanJudgment

open PhysicalBridges.CathedralFullX3Assembly
open PhysicalBridges.G3TikangaEthicsTree
open PhysicalBridges.G3TreeGrowth
open PhysicalBridges.GKoruGodModusPonens
open PhysicalBridges.GKoruGodModusPonens.ArohaCorrespondence

/-- The same Guardian conclusion follows in each reviewer's own premise
context, provided both implications for that interpretation have been justified. -/
theorem guardian_under_each_reviewed_premise
    {Reviewer S P : Type}
    (actual : S → S → Prop) (owed : P → Prop)
    (r : ParticularRelations S P)
    (divine : Reviewer → Prop)
    (aroha : Reviewer → Obligation S P)
    (godEntailsAroha : ∀ reviewer, divine reviewer → ∀ s t, actual s t →
      ObligationSatisfied (aroha reviewer) owed s t)
    (arohaEntailsDuty : ∀ reviewer i, Stronger (aroha reviewer)
      ((originalSixBundle r.continues r.authorized r.free
        r.restrained r.maximal r.provenanced).duty i)) :
    ∀ reviewer, divine reviewer →
      GuardianX3 actual owed r.continues r.authorized r.free
        r.restrained r.maximal r.provenanced := by
  intro reviewer premise
  exact god_aroha_modus_ponens_x3 actual owed r
    (divine reviewer) premise (aroha reviewer)
    (godEntailsAroha reviewer) (arohaEntailsDuty reviewer)

/-- Agreement can coexist with a false conclusion and a missing review,
even when the implication from the agreed premise is valid. -/
theorem shared_assent_does_not_establish_truth_or_review :
    ∃ (premise conclusion : Prop) (assents reviewed : Bool → Prop),
      (premise → conclusion) ∧ (∀ person, assents person) ∧
        ¬ conclusion ∧ (∃ person, ¬ reviewed person) := by
  refine ⟨False, False, fun _ => True, fun person => person = true,
    id, fun _ => True.intro, id, false, ?_⟩
  decide

end PhysicalBridges.G3HumanJudgment

#print axioms PhysicalBridges.G3HumanJudgment.guardian_under_each_reviewed_premise
#print axioms PhysicalBridges.G3HumanJudgment.shared_assent_does_not_establish_truth_or_review
