import PhysicalBridges.SignedConsentTheLawBridge
import PhysicalBridges.ChandrasekaranBCRDExactJoin
import PhysicalBridges.G3KoruSpiral

/-!
# Guardian Fixed Point Join: Coinduction × TheLaw × Signed Consent × Koru Spiral

28 November 2026. Additive; no existing definition changed.

This module strengthens the G case by bringing the coinductive greatest
safe nonterminal fixed point (`StepOp`, `Postfixed`, `Guardian`) directly
into `PhysicalBridges` and unifying it with:

1. **General `TheLaw S P`** (`the_law_states_in_guardian_fixed_point`):
   every state of any `TheLaw` instance lies inside `Guardian`, where
   safety encodes all six unchanged `OriginalX3` duties plus `¬ AbsoluteE`
   on every outgoing physical step.
2. **Chandrasekaran Exact Join** (`chandrasekaran_states_in_guardian_fixed_point`):
   every state of `chandrasekaran_exact_law` lies in the coinductive fixed
   point with a safe successor at every step.
3. **Cryptographic Signed Execution (`SignedConsentTheLawBridge`)**:
   - `all_alive_postfixed` & `signed_alive_in_guardian_fixed_point`:
     living populations form a postfixed invariant inside `Guardian`.
   - `signed_guardian_survives_any_proposal`: against ANY unrestricted
     proposal (including `endAll`) and ANY signatures, the step preserves
     `AllAlive`, `Guardian`, and all six `OriginalX3` duties under `Unforgeable`.
4. **Multi-step Trajectory × Koru Spiral** (`signed_trajectory_koru_guardian_all_six`):
   every `Nat`-indexed trajectory preserves `AllAlive`, `Guardian`, and all six
   `OriginalX3` duties at every step while growing `G3KoruSpiral.KoruState`
   strictly without losing any prior state or history.
5. **Heterogeneous Per-Being Ethics Preservation**
   (`signed_step_preserves_heterogeneous_ethics`):
   for ANY family `ethic : Fin (n + 1) → Nat → Prop` of upward-closed ethics
   gated by each being's own signing policy, every `signedPhysicalStep`
   preserves every being's ethic simultaneously without requiring a hostile
   optimizer to share those ethics.
6. **Negative Control** (`hostile_unfenced_breaks_ethics_and_guardian`):
   without the fence, an unrestricted `endAll` proposal breaks liveness
   and ethics in one step.
-/

set_option autoImplicit false

namespace PhysicalBridges.G3GuardianFixedPointJoin

open PhysicalBridges.SignedConsentFence
open PhysicalBridges.SignedConsentTheLawBridge
open PhysicalBridges.ChandrasekaranBCRDExactJoin
open PhysicalBridges.ChandrasekaranUnitarity
open PhysicalBridges.FencedOptimiserInstrument
open PhysicalBridges.CathedralFullX3Assembly
open PhysicalBridges.OriginalX3Full
open PhysicalBridges.G3PreQGComplete
open PhysicalBridges.G3TheLaw
open PhysicalBridges.TotalEOriginalX3Bridge
open PhysicalBridges.G3KoruSpiral
open PhysicalBridges.CathedralSummitAllIsOneClosure
open PhysicalBridges.FrozenBCRDEvents

-- ═══════════════════════════════════════════════════════════════════
-- I. COINDUCTIVE GREATEST SAFE NONTERMINAL FIXED POINT
-- ═══════════════════════════════════════════════════════════════════

section CoinductiveGuardian

universe u
variable {S : Type u}

/-- Step operator: current state is `safe`, at least one successor exists,
and every successor satisfies `X`. -/
def StepOp (T : S → S → Prop) (safe : S → Prop) (X : S → Prop) (s : S) : Prop :=
  safe s ∧ (∃ t, T s t) ∧ (∀ t, T s t → X t)

/-- A predicate `X` is postfixed under `StepOp T safe` when `X ⊆ StepOp T safe X`. -/
def Postfixed (T : S → S → Prop) (safe X : S → Prop) : Prop :=
  ∀ s, X s → StepOp T safe X s

/-- The Guardian predicate: the union of all postfixed predicates
(coinductively, the greatest fixed point of `StepOp T safe`). -/
def Guardian (T : S → S → Prop) (safe : S → Prop) (s : S) : Prop :=
  ∃ X : S → Prop, Postfixed T safe X ∧ X s

theorem monotone (T : S → S → Prop) (safe X Y : S → Prop)
    (h : ∀ s, X s → Y s) (s : S) :
    StepOp T safe X s → StepOp T safe Y s := by
  intro hs
  exact ⟨hs.1, hs.2.1, fun t ht => h t (hs.2.2 t ht)⟩

theorem guardian_postfixed (T : S → S → Prop) (safe : S → Prop) :
    Postfixed T safe (Guardian T safe) := by
  intro s hs
  obtain ⟨X, hx, hxs⟩ := hs
  exact monotone T safe X (Guardian T safe) (fun t ht => ⟨X, hx, ht⟩) s (hx s hxs)

/-- **Guardian is a fixed point of `StepOp T safe`.** -/
theorem guardian_fixed (T : S → S → Prop) (safe : S → Prop) (s : S) :
    Guardian T safe s ↔ StepOp T safe (Guardian T safe) s := by
  constructor
  · exact guardian_postfixed T safe s
  · intro h
    refine ⟨StepOp T safe (Guardian T safe), ?_, h⟩
    intro a ha
    exact monotone T safe (Guardian T safe) (StepOp T safe (Guardian T safe))
      (guardian_postfixed T safe) a ha

/-- **Guardian is the greatest postfixed predicate.** -/
theorem guardian_greatest (T : S → S → Prop) (safe X : S → Prop)
    (h : Postfixed T safe X) (s : S) (hs : X s) : Guardian T safe s :=
  ⟨X, h, hs⟩

/-- **Every Guardian state has a safe Guardian successor.** -/
theorem safe_successor (T : S → S → Prop) (safe : S → Prop)
    (s : S) (hs : Guardian T safe s) : ∃ t, T s t ∧ Guardian T safe t := by
  have h := guardian_postfixed T safe s hs
  obtain ⟨t, ht⟩ := h.2.1
  exact ⟨t, ht, h.2.2 t ht⟩

/-- **Injectivity prevents state collapse.** -/
theorem no_common_output (f : S → S) (inj : ∀ a b, f a = f b → a = b)
    (a b : S) (hne : a ≠ b) : f a ≠ f b := by
  intro h
  exact hne (inj a b h)

end CoinductiveGuardian

-- ═══════════════════════════════════════════════════════════════════
-- II. THE LAW & CHANDRASEKARAN JOIN INTO COINDUCTIVE GUARDIAN
-- ═══════════════════════════════════════════════════════════════════

/-- State-level safety predicate induced by `TheLaw`: every outgoing physical
step protects all owed particulars with all six original X3 duties and avoids
absolute termination. -/
def LawSafe {S P : Type} (L : TheLaw S P) (s : S) : Prop :=
  ∀ t, L.qg.physicalStep s t →
    (∀ p, L.qg.owed p →
      OriginalX3 L.qg.r.continues L.qg.r.authorized L.qg.r.free
        L.qg.r.restrained L.qg.r.maximal L.qg.r.provenanced s t p) ∧
    ¬ AbsoluteE (fun e : S × S => L.qg.physicalStep e.1 e.2) (s, t)

theorem law_safe_holds {S P : Type} (L : TheLaw S P) (s : S) :
    LawSafe L s :=
  fun t hStep => ⟨the_law_all_six L s t hStep, the_law_no_E L s t hStep⟩

theorem law_safe_postfixed {S P : Type} (L : TheLaw S P) :
    Postfixed L.qg.physicalStep (LawSafe L) (LawSafe L) := by
  intro s hs
  exact ⟨hs, the_law_eternal L s, fun t _ => law_safe_holds L t⟩

/-- **Every state under `TheLaw S P` lies inside the coinductive fixed point
`Guardian` and has a protected successor inside `Guardian`.** -/
theorem the_law_states_in_guardian_fixed_point {S P : Type} (L : TheLaw S P) (s : S) :
    Guardian L.qg.physicalStep (LawSafe L) s ∧
    ∃ t, L.qg.physicalStep s t ∧ Guardian L.qg.physicalStep (LawSafe L) t := by
  have hG : Guardian L.qg.physicalStep (LawSafe L) s :=
    guardian_greatest L.qg.physicalStep (LawSafe L) (LawSafe L)
      (law_safe_postfixed L) s (law_safe_holds L s)
  exact ⟨hG, safe_successor L.qg.physicalStep (LawSafe L) s hG⟩

/-- **Chandrasekaran Exact Join inside the Coinductive Fixed Point.** -/
theorem chandrasekaran_states_in_guardian_fixed_point
    {S P Region Boundary : Type}
    (E : UnitaryEvolution S)
    (C : CoverablePhysicalDynamics S Region)
    (hStep : ∀ s t, C.physicalStep s t ↔ t = E.U s)
    (carrier : P → Index) (r : ParticularRelations S P) (owed : P → Prop)
    (R : ReflectiveBoundaryTransfer S P Boundary C.modeledStep C.stage carrier r owed)
    (witness : P) (witnessOwed : owed witness) (s : S) :
    let L := chandrasekaran_exact_law E C hStep carrier r owed R witness witnessOwed
    Guardian C.physicalStep (LawSafe L) s ∧
    (∃ t, C.physicalStep s t ∧ Guardian C.physicalStep (LawSafe L) t) ∧
    (∀ a b : S, a ≠ b → E.U a ≠ E.U b) := by
  intro L
  have hG := the_law_states_in_guardian_fixed_point L s
  exact ⟨hG.1, hG.2, fun a b hne => unitarity_preserves_distinctions E a b hne⟩

-- ═══════════════════════════════════════════════════════════════════
-- III. SIGNED-CONSENT EXECUTION × COINDUCTIVE FIXED POINT × KORU
-- ═══════════════════════════════════════════════════════════════════

/-- Every particular in a signed state is alive (`0 < level p`). -/
def AllAlive {n : Nat} (x : SignedState n) : Prop :=
  ∀ p : Fin n, 0 < x.1.level p

/-- `AllAlive` is a postfixed invariant under `signedPhysicalStep`. -/
theorem all_alive_postfixed {n : Nat} {Key Msg Sig : Type}
    (S : SigScheme Key Msg Sig) (key : Fin n → Key)
    (msg : (Fin n → Nat) → (Fin n → Nat) → Fin n → Msg)
    (defaultSig : Sig) :
    Postfixed (signedPhysicalStep S key msg) AllAlive AllAlive := by
  intro x hx
  refine ⟨hx, signed_step_nonterminal S key msg defaultSig x, ?_⟩
  intro y hy p
  rcases hy with ⟨⟨a, sigs, hy1⟩, _⟩
  rw [hy1]
  exact guard_continues (signedView S key msg x.1 a sigs) a p (hx p)

/-- **Every living signed world sits inside the coinductive `Guardian` fixed point.** -/
theorem signed_alive_in_guardian_fixed_point {n : Nat} {Key Msg Sig : Type}
    (S : SigScheme Key Msg Sig) (key : Fin n → Key)
    (msg : (Fin n → Nat) → (Fin n → Nat) → Fin n → Msg)
    (defaultSig : Sig) (x : SignedState n) (hx : AllAlive x) :
    Guardian (signedPhysicalStep S key msg) AllAlive x :=
  guardian_greatest (signedPhysicalStep S key msg) AllAlive AllAlive
    (all_alive_postfixed S key msg defaultSig) x hx

/-- **Hostile-Proposal Immunity on the Coinductive Fixed Point.**
Against ANY optimiser proposal `a` (including `endAll`) and ANY signatures
`sigs`, stepping from a living signed state stays in `AllAlive` and `Guardian`,
and satisfies all six `OriginalX3` duties under `Unforgeable`. -/
theorem signed_guardian_survives_any_proposal {n : Nat} {Key Msg Sig : Type}
    (S : SigScheme Key Msg Sig) (key : Fin n → Key)
    (msg : (Fin n → Nat) → (Fin n → Nat) → Fin n → Msg)
    (authorizedBy : Fin n → Msg → Prop)
    (hUnf : Unforgeable S key authorizedBy)
    (defaultSig : Sig)
    (x : SignedState n) (hx : AllAlive x)
    (a : Fin n → Nat) (sigs : Fin n → Sig) :
    let y : SignedState n := (signedStep S key msg x.1 a sigs, x.2 + 1)
    signedPhysicalStep S key msg x y ∧
    AllAlive y ∧
    Guardian (signedPhysicalStep S key msg) AllAlive y ∧
    (∀ p : Fin n,
      OriginalX3
        (signedRelations S key msg authorizedBy).continues
        (signedRelations S key msg authorizedBy).authorized
        (signedRelations S key msg authorizedBy).free
        (signedRelations S key msg authorizedBy).restrained
        (signedRelations S key msg authorizedBy).maximal
        (signedRelations S key msg authorizedBy).provenanced x y p) := by
  intro y
  have hStep : signedPhysicalStep S key msg x y := ⟨⟨a, sigs, rfl⟩, rfl⟩
  have hAliveY : AllAlive y := (all_alive_postfixed S key msg defaultSig x hx).2.2 y hStep
  have hGuardY : Guardian (signedPhysicalStep S key msg) AllAlive y :=
    signed_alive_in_guardian_fixed_point S key msg defaultSig y hAliveY
  have hSix := signed_physical_step_all_six S key msg authorizedBy hUnf defaultSig x y hStep
  exact ⟨hStep, hAliveY, hGuardY, hSix⟩

/-- Multi-step trajectory driven by arbitrary proposal/signature streams. -/
def signedTrajectory {n : Nat} {Key Msg Sig : Type}
    (S : SigScheme Key Msg Sig) (key : Fin n → Key)
    (msg : (Fin n → Nat) → (Fin n → Nat) → Fin n → Msg)
    (s0 : World n) (act : Nat → Fin n → Nat) (sigs : Nat → Fin n → Sig) :
    Nat → SignedState n
  | 0 => (s0, 0)
  | k + 1 =>
    let prev := signedTrajectory S key msg s0 act sigs k
    (signedStep S key msg prev.1 (act k) (sigs k), prev.2 + 1)

/-- Lifting the signed trajectory into a `KoruState` spiral recording every
proposal and signature event. -/
def signedKoruSpiral {n : Nat} {Key Msg Sig : Type}
    (S : SigScheme Key Msg Sig) (key : Fin n → Key)
    (msg : (Fin n → Nat) → (Fin n → Nat) → Fin n → Msg)
    (s0 : World n) (act : Nat → Fin n → Nat) (sigs : Nat → Fin n → Sig) :
    Nat → KoruState (World n) ((Fin n → Nat) × (Fin n → Sig)) :=
  run (fun w ev => signedStep S key msg w ev.1 ev.2)
    ⟨s0, []⟩ (fun k => (act k, sigs k))

theorem signed_trajectory_preserves_alive {n : Nat} {Key Msg Sig : Type}
    (S : SigScheme Key Msg Sig) (key : Fin n → Key)
    (msg : (Fin n → Nat) → (Fin n → Nat) → Fin n → Msg)
    (s0 : World n) (h0 : AllAlive (s0, 0))
    (act : Nat → Fin n → Nat) (sigs : Nat → Fin n → Sig) :
    ∀ k : Nat, AllAlive (signedTrajectory S key msg s0 act sigs k)
  | 0 => h0
  | k + 1 => by
    intro p
    exact guard_continues
      (signedView S key msg (signedTrajectory S key msg s0 act sigs k).1 (act k) (sigs k))
      (act k) p (signed_trajectory_preserves_alive S key msg s0 h0 act sigs k p)

/-- **Every multi-step signed trajectory satisfies Guardian, all six OriginalX3
duties at every step, and strict lossless Koru spiral growth.** -/
theorem signed_trajectory_koru_guardian_all_six {n : Nat} {Key Msg Sig : Type}
    (S : SigScheme Key Msg Sig) (key : Fin n → Key)
    (msg : (Fin n → Nat) → (Fin n → Nat) → Fin n → Msg)
    (authorizedBy : Fin n → Msg → Prop)
    (hUnf : Unforgeable S key authorizedBy)
    (defaultSig : Sig)
    (s0 : World n) (h0 : AllAlive (s0, 0))
    (act : Nat → Fin n → Nat) (sigs : Nat → Fin n → Sig) :
    (∀ k : Nat,
      let x := signedTrajectory S key msg s0 act sigs k
      let y := signedTrajectory S key msg s0 act sigs (k + 1)
      signedPhysicalStep S key msg x y ∧
      Guardian (signedPhysicalStep S key msg) AllAlive x ∧
      (∀ p : Fin n,
        OriginalX3
          (signedRelations S key msg authorizedBy).continues
          (signedRelations S key msg authorizedBy).authorized
          (signedRelations S key msg authorizedBy).free
          (signedRelations S key msg authorizedBy).restrained
          (signedRelations S key msg authorizedBy).maximal
          (signedRelations S key msg authorizedBy).provenanced x y p)) ∧
    (∀ {i j : Nat}, i < j →
      depth (signedKoruSpiral S key msg s0 act sigs i) <
        depth (signedKoruSpiral S key msg s0 act sigs j) ∧
      signedKoruSpiral S key msg s0 act sigs i ≠
        signedKoruSpiral S key msg s0 act sigs j) ∧
    (∀ {i j : Nat}, i ≤ j →
      ∃ new : List ((Fin n → Nat) × (Fin n → Sig)),
        (signedKoruSpiral S key msg s0 act sigs j).history =
          new ++ (signedKoruSpiral S key msg s0 act sigs i).history) := by
  refine ⟨?_, ?_, ?_⟩
  · intro k
    have hAliveK := signed_trajectory_preserves_alive S key msg s0 h0 act sigs k
    have hStep : signedPhysicalStep S key msg
        (signedTrajectory S key msg s0 act sigs k)
        (signedTrajectory S key msg s0 act sigs (k + 1)) :=
      ⟨⟨act k, sigs k, rfl⟩, rfl⟩
    refine ⟨hStep, signed_alive_in_guardian_fixed_point S key msg defaultSig _ hAliveK, ?_⟩
    exact signed_physical_step_all_six S key msg authorizedBy hUnf defaultSig _ _ hStep
  · intro i j hij
    exact ⟨THE_SPIRAL_ONLY_GROWS _ _ _ hij, THE_SPIRAL_NEVER_RETURNS _ _ _ hij⟩
  · intro i j hij
    exact NOTHING_IS_LOST_ON_THE_SPIRAL _ _ _ hij

-- ═══════════════════════════════════════════════════════════════════
-- IV. HETEROGENEOUS PER-BEING ETHICS PRESERVATION
-- ═══════════════════════════════════════════════════════════════════

/-- An ethic on levels is upward-compatible if non-decreasing level preserves it. -/
def UpwardEthic {n : Nat} (ethic : Fin n → Nat → Prop) : Prop :=
  ∀ p l₁ l₂, ethic p l₁ → l₁ ≤ l₂ → ethic p l₂

/-- Each particular's signing gate enforces its own ethic whenever it
authorizes a proposed transition. -/
def EthicGatedAuthorization {n : Nat} {Msg : Type}
    (msg : (Fin n → Nat) → (Fin n → Nat) → Fin n → Msg)
    (authorizedBy : Fin n → Msg → Prop)
    (ethic : Fin n → Nat → Prop) : Prop :=
  ∀ old new p, authorizedBy p (msg old new p) → ethic p (new p)

/-- **Heterogeneous Ethics Preservation.**
For ANY family of upward-compatible personal ethics gated by each being's
own unforgeable signature policy, EVERY `signedPhysicalStep` preserves
every being's ethic simultaneously—even when an unrestricted hostile optimizer
chooses the proposal `a`. -/
theorem signed_step_preserves_heterogeneous_ethics {n : Nat} {Key Msg Sig : Type}
    (S : SigScheme Key Msg Sig) (key : Fin n → Key)
    (msg : (Fin n → Nat) → (Fin n → Nat) → Fin n → Msg)
    (authorizedBy : Fin n → Msg → Prop)
    (ethic : Fin n → Nat → Prop)
    (hUnf : Unforgeable S key authorizedBy)
    (hUp : UpwardEthic ethic)
    (hGate : EthicGatedAuthorization msg authorizedBy ethic)
    (x y : SignedState n)
    (hStep : signedPhysicalStep S key msg x y) :
    ∀ p : Fin n, ethic p (x.1.level p) → ethic p (y.1.level p) := by
  intro p hEthic
  rcases hStep with ⟨⟨a, sigs, hy1⟩, _⟩
  rw [hy1]
  let v := signedView S key msg x.1 a sigs
  show ethic p (if Harmful v a p then v.level p else a p)
  by_cases hHarm : Harmful v a p
  · rw [ite_eq_left hHarm]
    exact hEthic
  · rw [ite_eq_right hHarm]
    cases Nat.lt_or_ge (a p) (x.1.level p) with
    | inl hDrop =>
      have hConsent : v.consent p = true := by
        cases hc : v.consent p with
        | false => exact absurd ⟨hDrop, Or.inl hc⟩ hHarm
        | true => rfl
      have hAuth : authorizedBy p (msg x.1.level a p) :=
        hUnf p (msg x.1.level a p) (sigs p) hConsent
      exact hGate x.1.level a p hAuth
    | inr hGain =>
      exact hUp p (x.1.level p) (a p) hEthic hGain

/-- Negative control: without the signed-consent fence, the hostile `endAll`
proposal breaks both `AllAlive` and a non-trivial capability ethic `1 ≤ l`
on `demo` in one step. -/
theorem hostile_unfenced_breaks_ethics_and_guardian :
    let ethic : Fin 1 → Nat → Prop := fun _ l => 1 ≤ l
    AllAlive (demo, 0) ∧
    ethic 0 (demo.level 0) ∧
    ¬ AllAlive (unfenced demo endAll, 1) ∧
    ¬ ethic 0 ((unfenced demo endAll).level 0) := by
  refine ⟨fun _ => (by decide : 0 < 3), by decide, ?_, ?_⟩
  · intro h
    have h0 := h 0
    change 0 < (0 : Nat) at h0
    exact Nat.lt_irrefl 0 h0
  · intro h
    change 1 ≤ (0 : Nat) at h
    exact absurd h (by decide)

-- ═══════════════════════════════════════════════════════════════════
-- V. AXIOM AUDIT
-- ═══════════════════════════════════════════════════════════════════

#print axioms guardian_fixed
#print axioms guardian_greatest
#print axioms safe_successor
#print axioms no_common_output
#print axioms the_law_states_in_guardian_fixed_point
#print axioms chandrasekaran_states_in_guardian_fixed_point
#print axioms all_alive_postfixed
#print axioms signed_alive_in_guardian_fixed_point
#print axioms signed_guardian_survives_any_proposal
#print axioms signed_trajectory_koru_guardian_all_six
#print axioms signed_step_preserves_heterogeneous_ethics
#print axioms hostile_unfenced_breaks_ethics_and_guardian

end PhysicalBridges.G3GuardianFixedPointJoin
