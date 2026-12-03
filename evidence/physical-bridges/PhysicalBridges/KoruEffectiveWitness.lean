import PhysicalBridges.KoruDerivedMP

/-!
# Effective Koru witnesses

Additive computable fragment of the original proposition-valued relation.
Finite search is executable. A failed finite search is not an absence proof.
An irreversible merging policy is a separate, explicit premise.
-/
namespace PhysicalBridges.KoruEffectiveWitness

open PhysicalBridges.Koru
open PhysicalBridges.KoruDerivedMP

universe u
variable {P : Type u}

/-- A Boolean relation represents a decidable outgoing profile. -/
def boolRelationWeb (r : P → P → Bool) : Web P :=
  ⟨fun a c => r a c = true⟩

theorem bool_ne_to_prop_ne {x y : Bool} (h : x ≠ y) :
    (x = true) ≠ (y = true) := by
  cases x <;> cases y <;> simp_all

theorem prop_ne_to_bool_ne {x y : Bool}
    (h : (x = true) ≠ (y = true)) : x ≠ y :=
  fun he => h (congrArg (fun z : Bool => z = true) he)

/-- Search indices below the budget, returning a concrete distinguishing
index if found. Search order is descending, not a complexity claim. -/
def scan (r : P → P → Bool) (probe : Nat → P) (a b : P) :
    Nat → Option Nat
  | 0 => none
  | n + 1 =>
    if r a (probe n) ≠ r b (probe n) then some n
    else scan r probe a b n

theorem scan_sound (r : P → P → Bool) (probe : Nat → P)
    (a b : P) (n k : Nat) :
    scan r probe a b n = some k →
      r a (probe k) ≠ r b (probe k) := by
  induction n with
  | zero => simp [scan]
  | succ n ih =>
    intro h
    by_cases hd : r a (probe n) ≠ r b (probe n)
    · have hk : n = k := by simpa [scan, hd] using h
      rw [← hk]
      exact hd
    · exact ih (by simpa [scan, hd] using h)

/-- Any distinguishing index is returned at its own successor budget. -/
theorem scan_at_witness (r : P → P → Bool) (probe : Nat → P)
    (a b : P) (k : Nat) (h : r a (probe k) ≠ r b (probe k)) :
    scan r probe a b (k + 1) = some k := by
  simp [scan, h]

theorem scan_failure_agrees_below (r : P → P → Bool) (probe : Nat → P)
    (a b : P) (n : Nat) :
    scan r probe a b n = none →
      ∀ k, k < n → r a (probe k) = r b (probe k) := by
  induction n with
  | zero =>
    intro _ k hk
    exact False.elim (Nat.not_lt_zero k hk)
  | succ n ih =>
    intro h k hk
    by_cases hd : r a (probe n) ≠ r b (probe n)
    · simp [scan, hd] at h
    · have hprev : scan r probe a b n = none := by
        simpa [scan, hd] using h
      have hle : k ≤ n := Nat.le_of_lt_succ hk
      rcases Nat.lt_or_eq_of_le hle with hlt | he
      · exact ih hprev k hlt
      · subst k
        cases ha : r a (probe n) <;> cases hb : r b (probe n) <;>
          simp_all

theorem scan_to_difference (r : P → P → Bool) (probe : Nat → P)
    (a b : P) (n k : Nat) (h : scan r probe a b n = some k) :
    ProfileDifference (boolRelationWeb r) a b :=
  ⟨probe k, bool_ne_to_prop_ne (scan_sound r probe a b n k h)⟩

theorem scan_to_koru (r : P → P → Bool) (probe : Nat → P)
    (a b : P) (n k : Nat) (h : scan r probe a b n = some k) :
    koru (boolRelationWeb r) a b :=
  difference_to_koru (boolRelationWeb r) a b
    (scan_to_difference r probe a b n k h)

/-- Surjective enumeration makes every existing witness discoverable
at some finite budget. This is an existential termination certificate
for iterative search, not a total negative-decision algorithm. -/
theorem existing_difference_discoverable (r : P → P → Bool)
    (probe : Nat → P) (cover : ∀ c, ∃ k, probe k = c) (a b : P) :
    ProfileDifference (boolRelationWeb r) a b →
      ∃ n k, scan r probe a b n = some k := by
  intro h
  obtain ⟨c, hc⟩ := h
  obtain ⟨k, hk⟩ := cover c
  have hd : r a (probe k) ≠ r b (probe k) := by
    rw [hk]
    exact prop_ne_to_bool_ne hc
  exact ⟨k + 1, k, scan_at_witness r probe a b k hd⟩

/-- Faithful transport of a recovered witness uses the original
three-MP non-merging theorem, not a new Koru definition. -/
theorem scanned_no_merge (r : P → P → Bool) (probe : Nat → P)
    {Q : Type u} (v : Web Q) (f : P → Q)
    (hf : Faithful (boolRelationWeb r) v f)
    (a b : P) (n k : Nat) (h : scan r probe a b n = some k) :
    f a ≠ f b :=
  no_merge_mp (boolRelationWeb r) v f hf a b
    (scan_to_difference r probe a b n k h)

/-- A concrete late witness: budget one misses it, budget two finds it. -/
def lateRelation (a c : Nat) : Bool := (a == 1) && (c == 1)

theorem finite_failure_with_real_distinction :
    scan lateRelation id 0 1 1 = none ∧
    scan lateRelation id 0 1 2 = some 1 ∧
    koru (boolRelationWeb lateRelation) 0 1 :=
  ⟨by decide, by decide,
   scan_to_koru lateRelation id 0 1 2 1 (by decide)⟩

/-- Abstract bounded computation encoding. To derive undecidability,
instantiate run with a universal machine's computable bounded evaluator
and separately invoke the halting theorem. -/
def computationRelation (run : Nat → Nat → Bool) : Nat → Nat → Bool
  | 0, _ => false
  | e + 1, t => run e t

theorem computation_koru_iff (run : Nat → Nat → Bool) (e : Nat) :
    koru (boolRelationWeb (computationRelation run)) 0 (e + 1) ↔
      ∃ t, run e t = true := by
  rw [koru_iff_profile_difference]
  constructor
  · intro h
    obtain ⟨t, ht⟩ := h
    have hd := prop_ne_to_bool_ne ht
    change false ≠ run e t at hd
    refine ⟨t, ?_⟩
    cases h : run e t with
    | false => exact False.elim (hd (by simp [h]))
    | true => rfl
  · intro h
    obtain ⟨t, ht⟩ := h
    refine ⟨t, bool_ne_to_prop_ne ?_⟩
    change false ≠ run e t
    rw [ht]
    decide

/-- Proposed policy: permission for irreversible merging requires a
sound certificate that no represented distinction exists.
Not derived from computability, and not sufficient for ethical permission. -/
theorem witnessed_merge_forbidden (w : Web P) (a b : P)
    (PermitMerge : Prop)
    (certificate : PermitMerge → ¬ ProfileDifference w a b)
    (h : ProfileDifference w a b) : ¬ PermitMerge :=
  fun permitted => certificate permitted h

theorem failed_search_not_safe_to_merge (PermitMerge : Prop)
    (certificate : PermitMerge →
      ¬ ProfileDifference (boolRelationWeb lateRelation) 0 1) :
    scan lateRelation id 0 1 1 = none ∧ ¬ PermitMerge :=
  ⟨finite_failure_with_real_distinction.1,
   witnessed_merge_forbidden (boolRelationWeb lateRelation) 0 1
     PermitMerge certificate
     (scan_to_difference lateRelation id 0 1 2 1 (by decide))⟩

#print axioms scan_sound
#print axioms scan_at_witness
#print axioms scan_failure_agrees_below
#print axioms scan_to_koru
#print axioms existing_difference_discoverable
#print axioms scanned_no_merge
#print axioms finite_failure_with_real_distinction
#print axioms computation_koru_iff
#print axioms witnessed_merge_forbidden
#print axioms failed_search_not_safe_to_merge

end PhysicalBridges.KoruEffectiveWitness
