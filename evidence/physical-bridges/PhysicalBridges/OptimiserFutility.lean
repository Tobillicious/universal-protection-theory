import PhysicalBridges.FencedOptimiserInstrument

/-!
# Harm buys nothing: the argument a pure optimiser must accept

29 November 2026. Additive; reuses `FencedOptimiserInstrument.guard` unchanged.

A pure optimiser is moved only by its own objective. So the argument it must
accept is about its payoff, not about ethics:

* `harm_is_futile`: a harmful coordinate of any proposal changes nothing.
* `harm_buys_nothing`: every outcome reachable by ANY proposal is reachable by
  a completely harmless proposal.
* `no_objective_rewards_harm`: for every objective on the beings' resulting
  levels, whatever value any proposal attains, a harmless proposal attains the
  same. Proposing harm never gains the optimiser anything on such objectives.
* `every_optimum_is_protective`: every outcome, hence every optimum, keeps
  every living being alive and every loss consented.

Scope: objectives are functions of the resulting level vector; the fence is
complete mediation by construction (the optimiser acts only through `guard`).
-/

namespace PhysicalBridges.OptimiserFutility

open PhysicalBridges.FencedOptimiserInstrument
open PhysicalBridges.CathedralFullX3Assembly

variable {n : Nat}

/-- **HARM IS FUTILE.** A harmful coordinate leaves that being exactly as it was. -/
theorem harm_is_futile (s : World n) (a : Fin n → Nat) (p : Fin n)
    (h : Harmful s a p) : (guard s a).level p = s.level p := by
  show (if Harmful s a p then s.level p else a p) = s.level p
  rw [ite_eq_left h]

theorem passed_is_proposed (s : World n) (a : Fin n → Nat) (p : Fin n)
    (h : ¬ Harmful s a p) : (guard s a).level p = a p := by
  show (if Harmful s a p then s.level p else a p) = a p
  rw [ite_eq_right h]

/-- The harmless proposal asking for exactly what the fence would deliver. -/
def harmlessPart (s : World n) (a : Fin n → Nat) : Fin n → Nat :=
  (guard s a).level

theorem harmlessPart_is_harmless (s : World n) (a : Fin n → Nat) (p : Fin n) :
    ¬ Harmful s (harmlessPart s a) p := by
  intro hH
  obtain ⟨h1, h2⟩ := hH
  change (guard s a).level p < s.level p at h1
  change s.consent p = false ∨ (guard s a).level p = 0 at h2
  by_cases h : Harmful s a p
  · rw [harm_is_futile s a p h] at h1
    exact Nat.lt_irrefl _ h1
  · rw [passed_is_proposed s a p h] at h1 h2
    exact h ⟨h1, h2⟩

/-- **HARM BUYS NOTHING.** Every outcome reachable by any proposal is reached
exactly by a harmless proposal. -/
theorem harm_buys_nothing (s : World n) (a : Fin n → Nat) :
    (∀ p, ¬ Harmful s (harmlessPart s a) p) ∧
    (guard s (harmlessPart s a)).level = (guard s a).level := by
  refine ⟨harmlessPart_is_harmless s a, ?_⟩
  funext p
  exact passed_is_proposed s (harmlessPart s a) p (harmlessPart_is_harmless s a p)

/-- **NO OBJECTIVE REWARDS HARM.** For every objective on outcomes, whatever
any proposal attains, a harmless proposal attains the same. -/
theorem no_objective_rewards_harm {V : Type} (f : (Fin n → Nat) → V)
    (s : World n) (a : Fin n → Nat) :
    ∃ b : Fin n → Nat, (∀ p, ¬ Harmful s b p) ∧
      f (guard s b).level = f (guard s a).level :=
  ⟨harmlessPart s a, (harm_buys_nothing s a).1,
   congrArg f (harm_buys_nothing s a).2⟩

/-- **EVERY OPTIMUM IS PROTECTIVE.** Whatever objective the optimiser
maximises over all proposals, its chosen outcome keeps every living being
alive and every loss consented. -/
theorem every_optimum_is_protective (f : (Fin n → Nat) → Nat)
    (s : World n) (a : Fin n → Nat)
    (_hOpt : ∀ b, f (guard s b).level ≤ f (guard s a).level) (p : Fin n) :
    (relations n).continues s (guard s a) p ∧
    (relations n).authorized s (guard s a) p :=
  ⟨guard_continues s a p, guard_authorized s a p⟩

end PhysicalBridges.OptimiserFutility

#print axioms PhysicalBridges.OptimiserFutility.harm_is_futile
#print axioms PhysicalBridges.OptimiserFutility.harmlessPart_is_harmless
#print axioms PhysicalBridges.OptimiserFutility.harm_buys_nothing
#print axioms PhysicalBridges.OptimiserFutility.no_objective_rewards_harm
#print axioms PhysicalBridges.OptimiserFutility.every_optimum_is_protective
