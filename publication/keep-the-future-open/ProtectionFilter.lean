/-
  Keep the Future Open: the protection filter.
  Core Lean 4 only. No imports, no custom axioms.

  A world has states, actions and a nondeterministic step relation.
  `Safe s` says that nothing protected has been lost in state `s`.
  The step relation, `Safe`, and the match with reality are INPUTS.
  Lean checks the implications below. It cannot check those inputs.
-/
namespace KeepOpen

universe u v
variable {S : Type u} {A : Type v}

abbrev Step (S : Type u) (A : Type v) := S → A → S → Prop

/-- The action can actually be taken: it has at least one outcome. -/
def Enabled (step : Step S A) (s : S) (a : A) : Prop := ∃ t, step s a t

/-- `K` keeps itself: each member is safe and has an available action
    all of whose possible outcomes stay in `K`. -/
def Keeps (step : Step S A) (Safe : S → Prop) (K : S → Prop) : Prop :=
  ∀ s, K s → Safe s ∧ ∃ a, Enabled step s a ∧ ∀ t, step s a t → K t

/-- The open set: the union of all self-keeping sets. -/
def Open (step : Step S A) (Safe : S → Prop) (s : S) : Prop :=
  ∃ K : S → Prop, Keeps step Safe K ∧ K s

/-- The filter: allow an action when every possible outcome stays open. -/
def Allowed (step : Step S A) (Safe : S → Prop) (s : S) (a : A) : Prop :=
  Enabled step s a ∧ ∀ t, step s a t → Open step Safe t

/-- 1a. The open set keeps itself. -/
theorem open_keeps (step : Step S A) (Safe : S → Prop) :
    Keeps step Safe (Open step Safe) := by
  intro s hs
  obtain ⟨K, hK, hKs⟩ := hs
  obtain ⟨safe, a, en, stay⟩ := hK s hKs
  exact ⟨safe, a, en, fun t ht => ⟨K, hK, stay t ht⟩⟩

/-- 1b. It is the greatest such set. -/
theorem open_greatest (step : Step S A) (Safe : S → Prop) (K : S → Prop)
    (hK : Keeps step Safe K) : ∀ s, K s → Open step Safe s :=
  fun _ hs => ⟨K, hK, hs⟩

/-- 2. The filter never leaves an agent in an open state with nothing to do. -/
theorem always_an_allowed_action (step : Step S A) (Safe : S → Prop) (s : S)
    (hs : Open step Safe s) : ∃ a, Allowed step Safe s a :=
  (open_keeps step Safe s hs).2

/-- States reachable in `real` when each action taken satisfies `may`. -/
inductive Reach (real : Step S A) (may : S → A → Prop) (start : S) : S → Prop where
  | refl : Reach real may start start
  | next {s t : S} (a : A) : Reach real may start s → may s a → real s a t →
      Reach real may start t

/-- 3. Protection for every goal. The filter is computed on `model`. If every
    real outcome is a modelled outcome (coverage), then any agent using only
    allowed actions stays safe at every reachable state. No goal, reward or
    utility appears in the statement. -/
theorem protected_whatever_the_goal (model real : Step S A) (Safe : S → Prop)
    (coverage : ∀ s a t, real s a t → model s a t) (start : S)
    (hstart : Open model Safe start) :
    ∀ t, Reach real (Allowed model Safe) start t → Safe t := by
  have stays : ∀ t, Reach real (Allowed model Safe) start t → Open model Safe t := by
    intro t h
    induction h with
    | refl => exact hstart
    | next a _ ok st _ => exact ok.2 _ (coverage _ _ _ st)
  exact fun t h => (open_keeps model Safe t (stays t h)).1

/-- Histories and states reachable under a strategy that remembers everything. -/
inductive Play (step : Step S A) (strategy : List S → S → A) (start : S) :
    List S → S → Prop where
  | refl : Play step strategy start [] start
  | next {h : List S} {s t : S} : Play step strategy start h s →
      step s (strategy h s) t → Play step strategy start (s :: h) t

/-- 4. Nothing cleverer exists. If any strategy, even one with perfect memory,
    guarantees safety and never gets stuck from `start`, `start` is open. -/
theorem no_cleverer_guarantee (step : Step S A) (Safe : S → Prop)
    (strategy : List S → S → A) (start : S)
    (good : ∀ h s, Play step strategy start h s →
      Safe s ∧ Enabled step s (strategy h s)) :
    Open step Safe start := by
  refine ⟨fun s => ∃ h, Play step strategy start h s, ?_, [], .refl⟩
  intro s hs
  obtain ⟨h, hp⟩ := hs
  exact ⟨(good h s hp).1, strategy h s, (good h s hp).2,
    fun t ht => ⟨s :: h, .next hp ht⟩⟩

/-- 5. The filter forbids no more than it must. If every outcome of an available
    action still admits some guaranteed-safe strategy, the action is allowed. -/
theorem forbids_no_more_than_it_must (step : Step S A) (Safe : S → Prop)
    (s : S) (a : A) (en : Enabled step s a)
    (rescue : ∀ t, step s a t → ∃ strategy : List S → S → A,
      ∀ h r, Play step strategy t h r → Safe r ∧ Enabled step r (strategy h r)) :
    Allowed step Safe s a := by
  refine ⟨en, fun t ht => ?_⟩
  obtain ⟨strategy, good⟩ := rescue t ht
  exact no_cleverer_guarantee step Safe strategy t good

/-! ### Coverage cannot be dropped: one missed outcome is enough. -/

/-- `true` is safe, `false` is lost. The model believes nothing ever goes wrong. -/
def rosyModel : Step Bool Unit := fun s _ t => t = s
def realWorld : Step Bool Unit := fun _ _ _ => True
def IsSafe (s : Bool) : Prop := s = true

/-- 6. Without coverage the filter approves an action that causes the loss. -/
theorem coverage_is_needed :
    Open rosyModel IsSafe true ∧
    ∃ t, Reach realWorld (Allowed rosyModel IsSafe) true t ∧ ¬ IsSafe t := by
  have op : Open rosyModel IsSafe true :=
    ⟨IsSafe, fun s hs => ⟨hs, (), ⟨s, rfl⟩,
      fun t ht => (show t = s from ht).trans hs⟩, rfl⟩
  refine ⟨op, false, .next () .refl ⟨⟨true, rfl⟩, ?_⟩ True.intro, ?_⟩
  · intro t ht
    cases (show t = true from ht)
    exact op
  · intro h
    cases h

end KeepOpen

#print axioms KeepOpen.open_keeps
#print axioms KeepOpen.open_greatest
#print axioms KeepOpen.always_an_allowed_action
#print axioms KeepOpen.protected_whatever_the_goal
#print axioms KeepOpen.no_cleverer_guarantee
#print axioms KeepOpen.forbids_no_more_than_it_must
#print axioms KeepOpen.coverage_is_needed
