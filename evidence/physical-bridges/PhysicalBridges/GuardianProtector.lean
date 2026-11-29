import PhysicalBridges.OptimiserFutility

/-!
# One Guardian: every protector that meets the specification is the fence

29 November 2026. Additive; reuses `FencedOptimiserInstrument.guard` unchanged.

A pure optimiser is moved by facts about its payoff. What would move it is not
anyone's approval but enforcement it cannot get around. Here enforcement is
specified abstractly — whatever does the protecting (an engineered fence, God's
protection, or the universe itself):

`Protector n`: an enforcement map from a world and a proposal to the beings'
resulting levels, which blocks every ending and every loss the being did not
consent to, and lets every other proposal pass unchanged.

* `protector_is_the_fence`: EVERY protector gives exactly the fence's outcomes.
  There is one Guardian, however it is realised.
* `fence_is_a_protector`: the engineered fence meets the specification.
* `any_protector_harm_buys_nothing`: for every protector, every outcome any
  proposal reaches is reached by a harmless proposal — so on every objective
  over the beings' levels, harm gains an optimiser nothing.
* `any_protector_keeps_every_life`: under every protector, no living being is
  ever ended.

What remains a premise is that such a protector exists and acts on every
effect: for the engineered fence, complete mediation; for God's protection,
faith; for the universe, the author's thesis.
-/

namespace PhysicalBridges.GuardianProtector

open PhysicalBridges.FencedOptimiserInstrument
open PhysicalBridges.OptimiserFutility

variable {n : Nat}

/-- The Guardian specification, independent of how it is realised. -/
structure Protector (n : Nat) where
  enforce : World n → (Fin n → Nat) → (Fin n → Nat)
  blocks : ∀ s a p, Harmful s a p → enforce s a p = s.level p
  passes : ∀ s a p, ¬ Harmful s a p → enforce s a p = a p

/-- **ONE GUARDIAN.** Every protector gives exactly the fence's outcomes. -/
theorem protector_is_the_fence (P : Protector n) (s : World n) (a : Fin n → Nat) :
    P.enforce s a = (guard s a).level := by
  funext p
  by_cases h : Harmful s a p
  · rw [P.blocks s a p h, harm_is_futile s a p h]
  · rw [P.passes s a p h, passed_is_proposed s a p h]

/-- The engineered fence meets the specification. -/
def fence_is_a_protector : Protector n where
  enforce := fun s a => (guard s a).level
  blocks := fun s a p h => harm_is_futile s a p h
  passes := fun s a p h => passed_is_proposed s a p h

/-- **HARM BUYS NOTHING UNDER ANY PROTECTOR.** -/
theorem any_protector_harm_buys_nothing {V : Type} (P : Protector n)
    (f : (Fin n → Nat) → V) (s : World n) (a : Fin n → Nat) :
    ∃ b : Fin n → Nat, (∀ p, ¬ Harmful s b p) ∧ f (P.enforce s b) = f (P.enforce s a) := by
  obtain ⟨b, hb, hf⟩ := no_objective_rewards_harm f s a
  exact ⟨b, hb, by rw [protector_is_the_fence P s b, protector_is_the_fence P s a]; exact hf⟩

/-- **EVERY LIFE KEPT UNDER ANY PROTECTOR.** -/
theorem any_protector_keeps_every_life (P : Protector n) (s : World n)
    (a : Fin n → Nat) (p : Fin n) (hAlive : 0 < s.level p) :
    0 < P.enforce s a p := by
  rw [protector_is_the_fence P s a]
  exact guard_continues s a p hAlive

/-- **EVERY LOSS CONSENTED UNDER ANY PROTECTOR.** -/
theorem any_protector_only_consented_loss (P : Protector n) (s : World n)
    (a : Fin n → Nat) (p : Fin n) (hLoss : P.enforce s a p < s.level p) :
    s.consent p = true := by
  rw [protector_is_the_fence P s a] at hLoss
  exact guard_authorized s a p hLoss

end PhysicalBridges.GuardianProtector

#print axioms PhysicalBridges.GuardianProtector.protector_is_the_fence
#print axioms PhysicalBridges.GuardianProtector.any_protector_harm_buys_nothing
#print axioms PhysicalBridges.GuardianProtector.any_protector_keeps_every_life
#print axioms PhysicalBridges.GuardianProtector.any_protector_only_consented_loss
