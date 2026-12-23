/-
  The Fence. Core Lean 4 only: no imports, no custom axioms.

  Part A: an agent that need not cooperate, behind a gate.
  Part B: a permit that runs out, in whole ticks of time.
  Part C: "off" is an action too: what must be true when the power is cut.

  The step relation, `Safe`, and the claim that a real device behaves like the
  model are INPUTS. Lean checks the implications, not the hardware.
-/
namespace Fence
universe u v
variable {S : Type u} {A : Type v}

abbrev Step (S : Type u) (A : Type v) := S → A → S → Prop

/-! ### A. The gate -/

/-- `K` keeps itself under the fallback: members are safe, and the fallback
    action's outcomes stay in `K`. -/
def Holds (step : Step S A) (Safe : S → Prop) (fallback : S → A) (K : S → Prop) : Prop :=
  ∀ s, K s → Safe s ∧ ∀ t, step s (fallback s) t → K t

/-- What the gate lets through: the request if all its outcomes stay in `K`,
    otherwise the fallback. -/
def Passes (step : Step S A) (K : S → Prop) (fallback : S → A) (s : S) (ask act : A) : Prop :=
  (act = ask ∧ ∀ t, step s ask t → K t) ∨ act = fallback s

/-- States reachable when the agent may ask for anything at every moment. -/
inductive Gated (step : Step S A) (K : S → Prop) (fallback : S → A) (start : S) : S → Prop where
  | refl : Gated step K fallback start start
  | next {s t : S} (ask act : A) : Gated step K fallback start s →
      Passes step K fallback s ask act → step s act t → Gated step K fallback start t

/-- A1. Behind the gate, safety does not depend on what the agent asks for. -/
theorem gate_holds_for_any_agent (step : Step S A) (Safe : S → Prop) (fallback : S → A)
    (K : S → Prop) (hK : Holds step Safe fallback K) (start : S) (h0 : K start) :
    ∀ t, Gated step K fallback start t → Safe t := by
  have stays : ∀ t, Gated step K fallback start t → K t := by
    intro t h
    induction h with
    | refl => exact h0
    | next ask act _ pass st ih =>
      cases pass with
      | inl p => exact p.2 _ (p.1 ▸ st)
      | inr p => exact (hK _ ih).2 _ (p ▸ st)
  exact fun t h => (hK t (stays t h)).1

/-! ### B. The permit that runs out -/

/-- A log of accepted permits. `issued p` and `accepted p` are tick numbers.
    Nothing is assumed about how often a permit is replayed or delayed. -/
structure Permits where
  P : Type
  issued : P → Nat
  accepted : P → Nat

/-- Power at tick `t`: some accepted permit is still inside its window `W`,
    or the power left over from it (`D` ticks) has not yet drained. -/
def Powered (x : Permits) (W D : Nat) (t : Nat) : Prop :=
  ∃ p : x.P, x.accepted p ≤ t ∧ t < x.accepted p + W + D

/-- B1. If permits stop being issued at tick `b`, and a permit older than `L` is
    refused, then everything is off from tick `b + L + W + D`. -/
theorem power_ends (x : Permits) (L W D b : Nat)
    (no_new : ∀ p, x.issued p ≤ b)
    (fresh : ∀ p, x.accepted p < x.issued p + L) :
    ∀ t, b + L + W + D ≤ t → ¬ Powered x W D t := by
  intro t ht ⟨p, _, h2⟩
  have h3 := no_new p
  have h4 := fresh p
  omega

/-- B2. The bound cannot be shortened by even two ticks: some log obeying both
    rules still has power at tick `b + L + W + D - 2`. -/
theorem bound_is_tight (L W D b : Nat) (hL : 0 < L) (hW : 0 < W) :
    ∃ x : Permits, (∀ p, x.issued p ≤ b) ∧ (∀ p, x.accepted p < x.issued p + L) ∧
      Powered x W D (b + L + W + D - 2) := by
  refine ⟨⟨Unit, fun _ => b, fun _ => b + L - 1⟩, fun _ => Nat.le_refl b, ?_, (), ?_, ?_⟩
  · intro _; show b + L - 1 < b + L; omega
  · show b + L - 1 ≤ b + L + W + D - 2; omega
  · show b + L + W + D - 2 < b + L - 1 + W + D; omega

/-- B3. Without the age check there is no bound at all. -/
theorem age_check_is_needed (W D b : Nat) (hW : 0 < W) :
    ∀ t, b ≤ t → ∃ x : Permits, (∀ p, x.issued p ≤ b) ∧ Powered x W D t := by
  intro t _
  refine ⟨⟨Unit, fun _ => b, fun _ => t⟩, fun _ => Nat.le_refl b, (), Nat.le_refl t, ?_⟩
  show t < t + W + D
  omega

/-! ### C. Off is an action too -/

/-- States from which staying off for ever is safe. -/
inductive Drift (step : Step S A) (off : A) (start : S) : S → Prop where
  | refl : Drift step off start start
  | next {s t : S} : Drift step off start s → step s off t → Drift step off start t

def SafeOff (step : Step S A) (Safe : S → Prop) (off : A) (s : S) : Prop :=
  ∀ t, Drift step off s t → Safe t

/-- Room for a fence that takes up to `n` ticks: whatever happens during those
    ticks, power can go off at any of them and nothing protected is lost. -/
def Room (step : Step S A) (Safe : S → Prop) (off : A) : Nat → S → Prop
  | 0, s => SafeOff step Safe off s
  | n + 1, s => SafeOff step Safe off s ∧ ∀ a t, step s a t → Room step Safe off n t

/-- `n` ticks of any behaviour at all, then off for ever. -/
inductive CutOff (step : Step S A) (off : A) : Nat → S → S → Prop where
  | cut {n : Nat} {s t : S} : Drift step off s t → CutOff step off n s t
  | run {n : Nat} {s m t : S} (a : A) : step s a m → CutOff step off n m t →
      CutOff step off (n + 1) s t

theorem room_safeOff (step : Step S A) (Safe : S → Prop) (off : A) :
    ∀ n s, Room step Safe off n s → SafeOff step Safe off s
  | 0, _, h => h
  | _ + 1, _, h => h.1

/-- C1. With room, cutting the power protects against ANY behaviour of the agent
    in the time the fence takes to act. -/
theorem room_is_enough (step : Step S A) (Safe : S → Prop) (off : A) :
    ∀ n s t, CutOff step off n s t → Room step Safe off n s → Safe t := by
  intro n s t h
  induction h with
  | cut d => exact fun r => room_safeOff step Safe off _ _ r _ d
  | run a st _ ih => exact fun r => ih (r.2 a _ st)

/-- C2. Room is also necessary: without it, some behaviour during the delay, or
    the cut itself, leads to a loss. -/
theorem room_is_needed (step : Step S A) (Safe : S → Prop) (off : A) :
    ∀ n s, (∀ t, CutOff step off n s t → Safe t) → Room step Safe off n s
  | 0, _, h => fun t d => h t (.cut d)
  | n + 1, _, h => ⟨fun t d => h t (.cut d),
      fun a m st => room_is_needed step Safe off n m (fun t c => h t (.run a st c))⟩

/-- C3. A slower fence never has more room. -/
theorem slower_needs_more (step : Step S A) (Safe : S → Prop) (off : A) :
    ∀ n s, Room step Safe off (n + 1) s → Room step Safe off n s
  | 0, _, h => h.1
  | n + 1, _, h => ⟨h.1, fun a t st => slower_needs_more step Safe off n t (h.2 a t st)⟩

/-- A two-state world: `true` is safe. "Work" keeps it so; "off" lets it fail. -/
def patient : Step Bool Bool := fun s act t => if act then t = s else t = false

/-- C4. An instant, perfect off switch can itself cause the loss. -/
theorem off_can_be_the_harm :
    (∀ t, patient true true t → t = true) ∧
    ¬ SafeOff patient (fun s => s = true) false true := by
  refine ⟨fun t h => h, fun h => ?_⟩
  have := h false (.next .refl (show patient true false false from rfl))
  cases this

end Fence

#print axioms Fence.gate_holds_for_any_agent
#print axioms Fence.power_ends
#print axioms Fence.bound_is_tight
#print axioms Fence.age_check_is_needed
#print axioms Fence.room_is_enough
#print axioms Fence.room_is_needed
#print axioms Fence.slower_needs_more
#print axioms Fence.off_can_be_the_harm
