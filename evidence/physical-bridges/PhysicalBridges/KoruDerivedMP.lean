import PhysicalBridges.Koru

/-!
# Koru derived from relational distinction

Additive companion: use the original Koru predicate, not a substitute.
Exact relation transport implies non-collapse without assuming injectivity.
The final compositions use modus ponens; supporting lemmas use constructive
equality reasoning. No claim of universal physical coverage.
-/
namespace PhysicalBridges.KoruDerivedMP

open PhysicalBridges.Koru

universe u v
variable {P : Type u} {Q : Type v}

/-- A distinction in the internal relation, prior to asserting node inequality. -/
def ProfileDifference (w : Web P) (a b : P) : Prop :=
  ∃ c, w.link a c ≠ w.link b c

/-- Exact carriage of the represented relation on all source pairs.
No injectivity or Guardian premise is part of this definition. -/
def Faithful (w : Web P) (v : Web Q) (f : P → Q) : Prop :=
  ∀ a b, v.link (f a) (f b) = w.link a b

/-- The witness itself forces distinctness; no extra inequality hypothesis. -/
theorem difference_forces_distinct (w : Web P) (a b : P) :
    ProfileDifference w a b → a ≠ b := by
  intro h hab
  obtain ⟨c, hc⟩ := h
  exact hc (congrArg (fun x => w.link x c) hab)

/-- The original Koru is derived from the difference alone. -/
theorem difference_to_koru (w : Web P) (a b : P) :
    ProfileDifference w a b → koru w a b :=
  fun h => ⟨difference_forces_distinct w a b h, h⟩

/-- Exact equivalence: the apparently additional distinctness condition
in the original Koru follows from the witness. -/
theorem koru_iff_profile_difference (w : Web P) (a b : P) :
    koru w a b ↔ ProfileDifference w a b :=
  ⟨fun h => h.2, difference_to_koru w a b⟩

/-- All transported probes include the source witness. -/
theorem faithful_carries_difference (w : Web P) (v : Web Q)
    (f : P → Q) (hf : Faithful w v f) (a b : P) :
    ProfileDifference w a b → ProfileDifference v (f a) (f b) := by
  intro h
  obtain ⟨c, hc⟩ := h
  refine ⟨f c, ?_⟩
  rw [hf a c, hf b c]
  exact hc

/-- Two applications of modus ponens to the established implications. -/
theorem koru_survives (w : Web P) (v : Web Q)
    (f : P → Q) (hf : Faithful w v f) (a b : P)
    (h : ProfileDifference w a b) : koru v (f a) (f b) :=
  difference_to_koru v (f a) (f b)
    (faithful_carries_difference w v f hf a b h)

/-- Three applications of modus ponens; injectivity is a consequence
on every pair with a distinguishing witness, not an assumption. -/
theorem no_merge_mp (w : Web P) (v : Web Q)
    (f : P → Q) (hf : Faithful w v f) (a b : P)
    (h : ProfileDifference w a b) : f a ≠ f b :=
  koru_distinct v (f a) (f b)
    (difference_to_koru v (f a) (f b)
      (faithful_carries_difference w v f hf a b h))

/-- On a separated source, exact relation carriage forces injectivity. -/
theorem faithful_injective_of_separated (w : Web P) (v : Web Q)
    (f : P → Q) (hf : Faithful w v f)
    (sep : ∀ a b, a ≠ b → ProfileDifference w a b)
    (a b : P) (hne : a ≠ b) : f a ≠ f b :=
  no_merge_mp w v f hf a b (sep a b hne)

/-- Existence of a Koru requires a witness, not a stipulated Koru. -/
theorem koru_exists_of_difference (w : Web P)
    (h : ∃ a b, ProfileDifference w a b) : ∃ a b, koru w a b := by
  obtain ⟨a, b, hd⟩ := h
  exact ⟨a, b, difference_to_koru w a b hd⟩

/-- A concrete source witness: equality as an internal relation. -/
def boolWeb : Web Bool := ⟨fun a b => a = b⟩

theorem bool_profile_difference : ProfileDifference boolWeb true false := by
  refine ⟨true, ?_⟩
  intro h
  have ht : boolWeb.link true true := rfl
  rw [h] at ht
  exact Bool.noConfusion ht

theorem koru_is_witnessed : koru boolWeb true false :=
  difference_to_koru boolWeb true false bool_profile_difference

/-- Negative control: inhabited nodes alone do not supply relational
distinction. A constant relation on two distinct points has no Koru
in the original binary-profile sense. -/
def flatWeb : Web Bool := ⟨fun _ _ => False⟩

theorem flat_web_no_koru (a b : Bool) : ¬ koru flatWeb a b := by
  intro h
  obtain ⟨_, c, hc⟩ := h
  exact hc rfl

#print axioms difference_forces_distinct
#print axioms difference_to_koru
#print axioms koru_iff_profile_difference
#print axioms faithful_carries_difference
#print axioms koru_survives
#print axioms no_merge_mp
#print axioms faithful_injective_of_separated
#print axioms koru_exists_of_difference
#print axioms koru_is_witnessed
#print axioms flat_web_no_koru

end PhysicalBridges.KoruDerivedMP
