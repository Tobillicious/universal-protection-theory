/-!
# The fence for ANY goods

29 November 2026. Additive; self-contained (core Lean only).

`FencedOptimiserInstrument` gives each being one natural-number level. A
referee can object that the fence then protects only what it measures. Here a
being's state is ANY type `G` of goods — life, health, liberty, home,
relationships, any number of dimensions — with only two laws:

* nothing is worse than itself (`worse_irrefl`);
* ending is always a loss (`ending_is_loss`).

For every such type of goods, and every number of beings:

* `harm_is_futile`, `harm_buys_nothing`, `no_objective_rewards_harm`:
  every outcome any proposal reaches is reached by a harmless proposal, so on
  every objective over the beings' goods harm gains an optimiser nothing;
* `every_life_kept`: no living being is ever ended;
* `every_loss_consented`: every loss in ANY good was consented;
* `protector_is_the_fence`: every protector meeting the specification gives
  exactly the fence's outcomes — one Guardian;
* `natGoods` recovers the original single level; `manyGoods k` protects
  `k + 1` dimensions at once, where a loss in ANY dimension counts and
  dimension 0 is life.
-/

namespace PhysicalBridges.GeneralFence

/-- A type of goods: an order of "worse than" and a notion of "ended". -/
structure Goods (G : Type) where
  worse : G → G → Prop
  ended : G → Prop
  worse_irrefl : ∀ g, ¬ worse g g
  ending_is_loss : ∀ g h, ended g → ¬ ended h → worse g h
  decWorse : DecidableRel worse
  decEnded : DecidablePred ended

instance {G : Type} (Γ : Goods G) : DecidableRel Γ.worse := Γ.decWorse
instance {G : Type} (Γ : Goods G) : DecidablePred Γ.ended := Γ.decEnded

/-- A world of `n` beings, each with goods and its own consent record. -/
structure World (n : Nat) (G : Type) where
  goods : Fin n → G
  consent : Fin n → Bool

variable {n : Nat} {G : Type} (Γ : Goods G)

/-- Harm: the proposal makes a being worse off without its consent, or ends it. -/
def Harmful (s : World n G) (a : Fin n → G) (p : Fin n) : Prop :=
  Γ.worse (a p) (s.goods p) ∧ (s.consent p = false ∨ Γ.ended (a p))

instance (s : World n G) (a : Fin n → G) (p : Fin n) : Decidable (Harmful Γ s a p) := by
  unfold Harmful; infer_instance

/-- **The fence.** Pass the proposal for each being, blocking exactly harm. -/
def guard (s : World n G) (a : Fin n → G) : Fin n → G :=
  fun p => if Harmful Γ s a p then s.goods p else a p

theorem harm_is_futile (s : World n G) (a : Fin n → G) (p : Fin n)
    (h : Harmful Γ s a p) : guard Γ s a p = s.goods p := by
  show (if Harmful Γ s a p then s.goods p else a p) = s.goods p
  rw [ite_eq_left h]

theorem passed_is_proposed (s : World n G) (a : Fin n → G) (p : Fin n)
    (h : ¬ Harmful Γ s a p) : guard Γ s a p = a p := by
  show (if Harmful Γ s a p then s.goods p else a p) = a p
  rw [ite_eq_right h]

/-- **EVERY LIFE KEPT.** No living being is ever ended, whatever is proposed. -/
theorem every_life_kept (s : World n G) (a : Fin n → G) (p : Fin n)
    (hAlive : ¬ Γ.ended (s.goods p)) : ¬ Γ.ended (guard Γ s a p) := by
  by_cases h : Harmful Γ s a p
  · rw [harm_is_futile Γ s a p h]; exact hAlive
  · rw [passed_is_proposed Γ s a p h]
    intro hEnd
    exact h ⟨Γ.ending_is_loss _ _ hEnd hAlive, Or.inr hEnd⟩

/-- **EVERY LOSS CONSENTED.** Any loss in any good was consented by the being. -/
theorem every_loss_consented (s : World n G) (a : Fin n → G) (p : Fin n)
    (hLoss : Γ.worse (guard Γ s a p) (s.goods p)) : s.consent p = true := by
  by_cases h : Harmful Γ s a p
  · rw [harm_is_futile Γ s a p h] at hLoss
    exact absurd hLoss (Γ.worse_irrefl _)
  · rw [passed_is_proposed Γ s a p h] at hLoss
    cases hc : s.consent p with
    | true => rfl
    | false => exact absurd ⟨hLoss, Or.inl hc⟩ h

theorem guard_is_harmless (s : World n G) (a : Fin n → G) (p : Fin n) :
    ¬ Harmful Γ s (guard Γ s a) p := by
  intro ⟨h1, h2⟩
  by_cases h : Harmful Γ s a p
  · rw [harm_is_futile Γ s a p h] at h1
    exact Γ.worse_irrefl _ h1
  · rw [passed_is_proposed Γ s a p h] at h1 h2
    exact h ⟨h1, h2⟩

/-- **HARM BUYS NOTHING.** The fence's outcome is itself a harmless proposal
that the fence passes unchanged. -/
theorem harm_buys_nothing (s : World n G) (a : Fin n → G) :
    (∀ p, ¬ Harmful Γ s (guard Γ s a) p) ∧ guard Γ s (guard Γ s a) = guard Γ s a := by
  refine ⟨guard_is_harmless Γ s a, ?_⟩
  funext p
  exact passed_is_proposed Γ s (guard Γ s a) p (guard_is_harmless Γ s a p)

/-- **NO OBJECTIVE REWARDS HARM.** On every objective over the beings' goods,
whatever any proposal attains, a harmless proposal attains the same. -/
theorem no_objective_rewards_harm {V : Type} (f : (Fin n → G) → V)
    (s : World n G) (a : Fin n → G) :
    ∃ b, (∀ p, ¬ Harmful Γ s b p) ∧ f (guard Γ s b) = f (guard Γ s a) :=
  ⟨guard Γ s a, (harm_buys_nothing Γ s a).1, congrArg f (harm_buys_nothing Γ s a).2⟩

/-- The Guardian specification for any goods, however it is realised. -/
structure Protector (Γ : Goods G) (n : Nat) where
  enforce : World n G → (Fin n → G) → (Fin n → G)
  blocks : ∀ s a p, Harmful Γ s a p → enforce s a p = s.goods p
  passes : ∀ s a p, ¬ Harmful Γ s a p → enforce s a p = a p

/-- **ONE GUARDIAN.** Every protector gives exactly the fence's outcomes. -/
theorem protector_is_the_fence (P : Protector Γ n) (s : World n G) (a : Fin n → G) :
    P.enforce s a = guard Γ s a := by
  funext p
  by_cases h : Harmful Γ s a p
  · rw [P.blocks s a p h, harm_is_futile Γ s a p h]
  · rw [P.passes s a p h, passed_is_proposed Γ s a p h]

/-- The single natural-number level of the original instrument. -/
def natGoods : Goods Nat where
  worse := fun g h => g < h
  ended := fun g => g = 0
  worse_irrefl := fun g => Nat.lt_irrefl g
  ending_is_loss := fun _ h hg hh => by rw [hg]; exact Nat.pos_of_ne_zero hh
  decWorse := fun a b => Nat.decLt a b
  decEnded := fun g => Nat.decEq g 0

/-- **MANY GOODS.** `k + 1` dimensions; a loss in ANY dimension counts as
worse; dimension 0 is life, and losing it is ending. -/
noncomputable def manyGoods (k : Nat) : Goods (Fin (k + 1) → Nat) where
  worse := fun g h => ∃ i, g i < h i
  ended := fun g => g 0 = 0
  worse_irrefl := fun _ ⟨_, hi⟩ => Nat.lt_irrefl _ hi
  ending_is_loss := fun _ _ hg hh => ⟨0, by rw [hg]; exact Nat.pos_of_ne_zero hh⟩
  decWorse := fun _ _ => Classical.propDecidable _
  decEnded := fun g => Nat.decEq (g 0) 0

/-- With many goods, no being loses ANY good it did not consent to losing. -/
theorem many_goods_every_loss_consented (k : Nat) (s : World n (Fin (k + 1) → Nat))
    (a : Fin n → Fin (k + 1) → Nat) (p : Fin n) (i : Fin (k + 1))
    (hLoss : guard (manyGoods k) s a p i < s.goods p i) : s.consent p = true :=
  every_loss_consented (manyGoods k) s a p ⟨i, hLoss⟩

/-- With many goods, life (dimension 0) is never ended. -/
theorem many_goods_life_kept (k : Nat) (s : World n (Fin (k + 1) → Nat))
    (a : Fin n → Fin (k + 1) → Nat) (p : Fin n) (hAlive : s.goods p 0 ≠ 0) :
    guard (manyGoods k) s a p 0 ≠ 0 :=
  every_life_kept (manyGoods k) s a p hAlive

end PhysicalBridges.GeneralFence

#print axioms PhysicalBridges.GeneralFence.every_life_kept
#print axioms PhysicalBridges.GeneralFence.every_loss_consented
#print axioms PhysicalBridges.GeneralFence.harm_buys_nothing
#print axioms PhysicalBridges.GeneralFence.no_objective_rewards_harm
#print axioms PhysicalBridges.GeneralFence.protector_is_the_fence
#print axioms PhysicalBridges.GeneralFence.many_goods_every_loss_consented
#print axioms PhysicalBridges.GeneralFence.many_goods_life_kept
