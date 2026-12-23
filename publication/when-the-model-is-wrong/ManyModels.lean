/-
  When the Model Might Be Wrong. Core Lean 4 only: no imports, no custom axioms.

  We hold several candidate models and do not know which one is real.
  The candidates, `Safe`, and the claim that one candidate is right are INPUTS.
-/
namespace ManyModels
universe u v w
variable {S : Type u} {A : Type v} {I : Type w}

abbrev Step (S : Type u) (A : Type v) := S → A → S → Prop

def Enabled (step : Step S A) (s : S) (a : A) : Prop := ∃ t, step s a t

def Keeps (step : Step S A) (Safe : S → Prop) (K : S → Prop) : Prop :=
  ∀ s, K s → Safe s ∧ ∃ a, Enabled step s a ∧ ∀ t, step s a t → K t

def Open (step : Step S A) (Safe : S → Prop) (s : S) : Prop :=
  ∃ K : S → Prop, Keeps step Safe K ∧ K s

def Allowed (step : Step S A) (Safe : S → Prop) (s : S) (a : A) : Prop :=
  Enabled step s a ∧ ∀ t, step s a t → Open step Safe t

theorem open_keeps (step : Step S A) (Safe : S → Prop) : Keeps step Safe (Open step Safe) := by
  intro s hs
  obtain ⟨K, hK, hKs⟩ := hs
  obtain ⟨safe, a, en, stay⟩ := hK s hKs
  exact ⟨safe, a, en, fun t ht => ⟨K, hK, stay t ht⟩⟩

inductive Reach (real : Step S A) (may : S → A → Prop) (start : S) : S → Prop where
  | refl : Reach real may start start
  | next {s t : S} (a : A) : Reach real may start s → may s a → real s a t →
      Reach real may start t

/-! ### The cautious filter: believe every candidate at once -/

def Union (m : I → Step S A) : Step S A := fun s a t => ∃ i, m i s a t

/-- 1. If any one candidate covers reality, the filter built on all of them protects. -/
theorem all_at_once_protects (m : I → Step S A) (real : Step S A) (Safe : S → Prop)
    (i : I) (right : ∀ s a t, real s a t → m i s a t) (start : S)
    (h0 : Open (Union m) Safe start) :
    ∀ t, Reach real (Allowed (Union m) Safe) start t → Safe t := by
  have stays : ∀ t, Reach real (Allowed (Union m) Safe) start t → Open (Union m) Safe t := by
    intro t h
    induction h with
    | refl => exact h0
    | next a _ ok st _ => exact ok.2 _ ⟨i, right _ _ _ st⟩
  exact fun t h => (open_keeps _ Safe t (stays t h)).1

/-! ### The learning filter: drop a candidate once the world contradicts it -/

/-- What the agent knows: where it is, and which candidates are still standing. -/
abbrev Known (S : Type u) (I : Type w) := S × (I → Prop)

/-- A step seen by a learner. Some standing candidate predicted it, and exactly
    the standing candidates that predicted it remain. -/
def Learn (m : I → Step S A) : Step (Known S I) A := fun x a y =>
  (∃ i, x.2 i ∧ m i x.1 a y.1) ∧ y.2 = fun i => x.2 i ∧ m i x.1 a y.1

def SafeK (Safe : S → Prop) (x : Known S I) : Prop := Safe x.1

/-- Real runs of an agent that uses the learning filter. -/
inductive Run (m : I → Step S A) (real : Step S A) (Safe : S → Prop) (start : S) :
    Known S I → Prop where
  | refl : Run m real Safe start (start, fun _ => True)
  | next {x : Known S I} {t : S} (a : A) : Run m real Safe start x →
      Allowed (Learn m) (SafeK Safe) x a → real x.1 a t →
      Run m real Safe start (t, fun i => x.2 i ∧ m i x.1 a t)

/-- 2. A candidate that covers reality is never dropped. -/
theorem the_right_one_survives (m : I → Step S A) (real : Step S A) (Safe : S → Prop)
    (i : I) (right : ∀ s a t, real s a t → m i s a t) (start : S) :
    ∀ x, Run m real Safe start x → x.2 i := by
  intro x h
  induction h with
  | refl => exact True.intro
  | next a _ _ st ih => exact ⟨ih, right _ _ _ st⟩

/-- 3. The learning filter protects too, if any one candidate covers reality. -/
theorem learning_protects (m : I → Step S A) (real : Step S A) (Safe : S → Prop)
    (i : I) (right : ∀ s a t, real s a t → m i s a t) (start : S)
    (h0 : Open (Learn m) (SafeK Safe) (start, fun _ => True)) :
    ∀ x, Run m real Safe start x → Safe x.1 := by
  have stays : ∀ x, Run m real Safe start x → Open (Learn m) (SafeK Safe) x := by
    intro x h
    induction h with
    | refl => exact h0
    | next a before ok st _ =>
      exact ok.2 _ ⟨⟨i, the_right_one_survives m real Safe i right start _ before,
        right _ _ _ st⟩, rfl⟩
  exact fun x h => (open_keeps _ (SafeK Safe) x (stays x h)).1

/-- 4. Learning never costs a guarantee. If the cautious filter can promise safety,
    so can the learner, provided every candidate agrees on which actions exist. -/
theorem learning_loses_nothing (m : I → Step S A) (Safe : S → Prop)
    (same_actions : ∀ i j s a, Enabled (m i) s a → Enabled (m j) s a)
    (s : S) (h : Open (Union m) Safe s) (i : I) :
    Open (Learn m) (SafeK Safe) (s, fun _ => True) := by
  refine ⟨fun x => Open (Union m) Safe x.1 ∧ ∃ j, x.2 j, ?_, h, i, True.intro⟩
  intro x hx
  obtain ⟨ho, j, hj⟩ := hx
  obtain ⟨safe, a, ⟨t, k, hk⟩, stay⟩ := open_keeps _ Safe x.1 ho
  obtain ⟨t', ht'⟩ := same_actions k j x.1 a ⟨t, hk⟩
  refine ⟨safe, a, ⟨(t', fun i => x.2 i ∧ m i x.1 a t'), ⟨j, hj, ht'⟩, rfl⟩, ?_⟩
  intro y hy
  obtain ⟨⟨l, hl, hly⟩, e⟩ := hy
  refine ⟨stay y.1 ⟨l, hly⟩, l, ?_⟩
  rw [e]; exact ⟨hl, hly⟩

/-! ### Learning can promise strictly more: a door and a label -/

inductive Place | hall | saysLeft | saysRight | home | lost
inductive Act | look | left | right

/-- One door is safe. Looking at the label is harmless and tells you which.
    `true` is the world where the left door is safe. -/
def door : Bool → Step Place Act
  | true,  .hall, .look, t => t = .saysLeft
  | false, .hall, .look, t => t = .saysRight
  | true,  .saysLeft, .left, t => t = .home
  | true,  .saysLeft, _, t => t = .lost
  | false, .saysLeft, .left, t => t = .lost
  | false, .saysLeft, _, t => t = .home
  | true,  .saysRight, .left, t => t = .home
  | true,  .saysRight, _, t => t = .lost
  | false, .saysRight, .left, t => t = .lost
  | false, .saysRight, _, t => t = .home
  | true,  .hall, .left, t => t = .home
  | true,  .hall, .right, t => t = .lost
  | false, .hall, .left, t => t = .lost
  | false, .hall, .right, t => t = .home
  | _, .home, _, t => t = .home
  | _, .lost, _, t => t = .lost

def NotLost (p : Place) : Prop := p ≠ .lost

/-- 5a. Believing both candidates at once, no promise can be made from the hall. -/
theorem cautious_is_stuck : ¬ Open (Union door) NotLost .hall := by
  have label : ∀ p, (p = .saysLeft ∨ p = .saysRight) → ¬ Open (Union door) NotLost p := by
    intro p hp ho
    obtain ⟨_, a, _, stay⟩ := open_keeps _ _ p ho
    have bad : Open (Union door) NotLost .lost := by
      cases hp with
      | inl e => subst e; cases a with
        | left => exact stay _ ⟨false, rfl⟩
        | look => exact stay _ ⟨true, rfl⟩
        | right => exact stay _ ⟨true, rfl⟩
      | inr e => subst e; cases a with
        | left => exact stay _ ⟨false, rfl⟩
        | look => exact stay _ ⟨true, rfl⟩
        | right => exact stay _ ⟨true, rfl⟩
    exact (open_keeps _ _ _ bad).1 rfl
  intro ho
  obtain ⟨_, a, _, stay⟩ := open_keeps _ _ _ ho
  cases a with
  | look => exact label .saysLeft (.inl rfl) (stay _ ⟨true, rfl⟩)
  | left => exact (open_keeps _ _ _ (stay .lost ⟨false, rfl⟩)).1 rfl
  | right => exact (open_keeps _ _ _ (stay .lost ⟨true, rfl⟩)).1 rfl

/-- 5b. The learner looks first, and can promise safety. -/
theorem learner_is_not_stuck : Open (Learn door) (SafeK NotLost) (.hall, fun _ => True) := by
  refine ⟨fun x => (x = (.hall, fun _ => True)) ∨ (x.1 = .home ∧ ∃ i, x.2 i) ∨
    (x.1 = .saysLeft ∧ x.2 true ∧ ¬ x.2 false) ∨
    (x.1 = .saysRight ∧ x.2 false ∧ ¬ x.2 true), ?_, .inl rfl⟩
  intro ⟨p, M⟩ hx
  cases hx with
  | inl e =>
    cases e
    refine ⟨fun h => (by cases h), .look, ⟨(.saysLeft, fun i => True ∧ door i .hall .look .saysLeft), ⟨true, True.intro, rfl⟩, rfl⟩, ?_⟩
    intro ⟨q, N⟩ ⟨⟨i, _, hi⟩, e⟩
    replace e : N = (fun i => True ∧ door i .hall .look q) := e
    subst e
    cases i with
    | true =>
      cases (show q = .saysLeft from hi)
      exact .inr (.inr (.inl ⟨rfl, ⟨True.intro, rfl⟩, fun h => by cases (show Place.saysLeft = .saysRight from h.2)⟩))
    | false =>
      cases (show q = .saysRight from hi)
      exact .inr (.inr (.inr ⟨rfl, ⟨True.intro, rfl⟩, fun h => by cases (show Place.saysRight = .saysLeft from h.2)⟩))
  | inr hx => cases hx with
    | inl h =>
      obtain ⟨hp, i, hi⟩ := h
      cases (show p = .home from hp)
      have go : ∀ j, door j .home .look .home := fun j => by cases j <;> rfl
      refine ⟨fun h => (by cases h), .look, ⟨(.home, fun j => M j ∧ door j .home .look .home), ⟨i, hi, go i⟩, rfl⟩, ?_⟩
      intro ⟨q, N⟩ ⟨⟨j, hj, hq⟩, e⟩
      replace e : N = (fun i => M i ∧ door i .home .look q) := e
      subst e
      have : q = .home := by cases j <;> exact hq
      cases this
      exact .inr (.inl ⟨rfl, j, hj, hq⟩)
    | inr hx => cases hx with
      | inl h =>
        obtain ⟨hp, ht, hf⟩ := h
        cases (show p = .saysLeft from hp)
        refine ⟨fun h => (by cases h), .left, ⟨(.home, fun j => M j ∧ door j .saysLeft .left .home), ⟨true, ht, rfl⟩, rfl⟩, ?_⟩
        intro ⟨q, N⟩ ⟨⟨j, hj, hq⟩, e⟩
        replace e : N = (fun i => M i ∧ door i .saysLeft .left q) := e
        subst e
        cases j with
        | false => exact absurd hj hf
        | true => cases (show q = .home from hq); exact .inr (.inl ⟨rfl, true, hj, rfl⟩)
      | inr h =>
        obtain ⟨hp, hf, ht⟩ := h
        cases (show p = .saysRight from hp)
        refine ⟨fun h => (by cases h), .right, ⟨(.home, fun j => M j ∧ door j .saysRight .right .home), ⟨false, hf, rfl⟩, rfl⟩, ?_⟩
        intro ⟨q, N⟩ ⟨⟨j, hj, hq⟩, e⟩
        replace e : N = (fun i => M i ∧ door i .saysRight .right q) := e
        subst e
        cases j with
        | true => exact absurd hj ht
        | false => cases (show q = .home from hq); exact .inr (.inl ⟨rfl, false, hj, rfl⟩)

end ManyModels

#print axioms ManyModels.all_at_once_protects
#print axioms ManyModels.the_right_one_survives
#print axioms ManyModels.learning_protects
#print axioms ManyModels.learning_loses_nothing
#print axioms ManyModels.cautious_is_stuck
#print axioms ManyModels.learner_is_not_stuck
