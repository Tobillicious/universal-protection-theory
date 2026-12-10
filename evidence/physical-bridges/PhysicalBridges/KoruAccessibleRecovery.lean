import PhysicalBridges.KoruDerivedMP

/-!
# Accessible Koru recovery

An additive companion to the original Koru, KoruDerivedMP, KoruConservation,
and IR132 (fiber constancy). Distinguish global preservation from recovery
through an independently specified observation. No claim about physical
subject identity, six-duty semantics, or universal realizability.
-/
namespace PhysicalBridges.KoruAccessibleRecovery

open PhysicalBridges.Koru
open PhysicalBridges.KoruDerivedMP

universe u v
variable {P : Type u} {V : Type v}

/-- A specified family of relevant relational probes can be read using
only the accessible observation of the subject position. The decoder
is proposition-valued, not a claimed computational or physical procedure. -/
def Readable (w : Web P) (obs : P → V) (relevant : P → Prop) : Prop :=
  ∀ c, relevant c → ∃ read : V → Prop, ∀ a, read (obs a) ↔ w.link a c

/-- Relevant rows of the web agree on every fiber of the observation. -/
def FiberAgreement (w : Web P) (obs : P → V) (relevant : P → Prop) : Prop :=
  ∀ a b, obs a = obs b → ∀ c, relevant c → (w.link a c ↔ w.link b c)

/-- Constructive, on-range recovery criterion for *relational probes*.
Unlike choosing a representative of each fiber, existential pullback
requires neither a default inhabitant nor classical choice. -/
theorem readable_iff_fiber_agreement
    (w : Web P) (obs : P → V) (relevant : P → Prop) :
    Readable w obs relevant ↔ FiberAgreement w obs relevant := by
  constructor
  · intro h a b he c hc
    obtain ⟨read, hr⟩ := h c hc
    have hEq : read (obs a) = read (obs b) := congrArg read he
    constructor
    · intro ha
      exact (hr b).mp (hEq ▸ (hr a).mpr ha)
    · intro hb
      exact (hr a).mp (hEq.symm ▸ (hr b).mpr hb)
  · intro h c hc
    refine ⟨fun z => ∃ b, obs b = z ∧ w.link b c, ?_⟩
    intro a
    constructor
    · rintro ⟨b, he, hb⟩
      exact (h b a he c hc).mp hb
    · intro ha
      exact ⟨a, rfl, ha⟩

/-- An already witnessed Koru distinction remains nonmerged in the
accessible observation if its particular probe is readable.
Propositional extensionality bridges iff and the original Prop inequality. -/
theorem relevant_witness_no_observation_merge
    (w : Web P) (obs : P → V) (relevant : P → Prop)
    (h : Readable w obs relevant) (a b c : P)
    (hc : relevant c) (hd : w.link a c ≠ w.link b c) :
    obs a ≠ obs b :=
  fun he => hd (propext ((readable_iff_fiber_agreement w obs relevant).mp h a b he c hc))

theorem readable_preserves_all_koru_distinctions
    (w : Web P) (obs : P → V)
    (h : Readable w obs (fun _ => True)) (a b : P) :
    koru w a b → obs a ≠ obs b := by
  intro hk
  obtain ⟨c, hc⟩ := hk.2
  exact relevant_witness_no_observation_merge w obs (fun _ => True)
    h a b c trivial hc

/-- A known left inverse yields all probe recovery, with an explicit
decoder rather than a noncomputable witness selection. -/
theorem readable_of_left_inverse
    (w : Web P) (obs : P → V) (decode : V → P)
    (h : ∀ a, decode (obs a) = a) (relevant : P → Prop) :
    Readable w obs relevant := by
  intro c _
  refine ⟨fun z => w.link (decode z) c, ?_⟩
  intro a
  change w.link (decode (obs a)) c ↔ w.link a c
  rw [h a]

/-- Conversely, a witness collision rules out reading that family. -/
theorem hidden_witness_forbids_readability
    (w : Web P) (obs : P → V) (relevant : P → Prop)
    (a b c : P) (hc : relevant c) (hd : w.link a c ≠ w.link b c)
    (he : obs a = obs b) : ¬ Readable w obs relevant :=
  fun h => relevant_witness_no_observation_merge w obs relevant h a b c hc hd he

/-- Negative control: global two-bit permutation preserves the entire
equality web, but a fixed first-coordinate readout can merge distinct
positions. The bits are not a model of real persons. -/
def pairWeb : Web (Bool × Bool) := ⟨fun a b => a = b⟩
def swap (a : Bool × Bool) : Bool × Bool := (a.2, a.1)
def localView (a : Bool × Bool) : Bool := (swap a).1

theorem swap_involutive (a : Bool × Bool) : swap (swap a) = a := by
  cases a
  rfl

theorem swap_faithful : Faithful pairWeb pairWeb swap := by
  intro a b
  change (swap a = swap b) = (a = b)
  apply propext
  constructor
  · intro h
    have he := congrArg swap h
    rw [swap_involutive a, swap_involutive b] at he
    exact he
  · exact congrArg swap

def a0 : Bool × Bool := (false, false)
def a1 : Bool × Bool := (true, false)

theorem pair_witness : pairWeb.link a0 a0 ≠ pairWeb.link a1 a0 := by
  change (a0 = a0) ≠ (a1 = a0)
  intro h
  have he : a1 = a0 := h ▸ rfl
  exact (show a1 ≠ a0 from by decide) he

theorem global_koru_but_local_loss :
    koru pairWeb (swap a0) (swap a1) ∧
    localView a0 = localView a1 ∧
    ¬ Readable pairWeb localView (fun _ => True) :=
  ⟨koru_survives pairWeb pairWeb swap swap_faithful a0 a1 ⟨a0, pair_witness⟩,
   rfl,
   hidden_witness_forbids_readability pairWeb localView (fun _ => True)
     a0 a1 a0 trivial pair_witness rfl⟩

/-- Positive control: a restricted encoding with fixed ancillary bit.
Its first bit before transport is available as the second bit after
transport. Scope: Boolean input, not the complete four-state space. -/
def encodedView (b : Bool) : Bool := (swap (b, false)).2

theorem restricted_code_readable (w : Web Bool) :
    Readable w encodedView (fun _ => True) :=
  readable_of_left_inverse w encodedView id (fun _ => rfl) (fun _ => True)

#print axioms readable_iff_fiber_agreement
#print axioms relevant_witness_no_observation_merge
#print axioms readable_preserves_all_koru_distinctions
#print axioms readable_of_left_inverse
#print axioms hidden_witness_forbids_readability
#print axioms swap_faithful
#print axioms global_koru_but_local_loss
#print axioms restricted_code_readable

end PhysicalBridges.KoruAccessibleRecovery
