import PhysicalBridges.SignedConsentFence
import PhysicalBridges.ChandrasekaranReduction
import PhysicalBridges.G3TheLaw

/-!
# Signed-Consent Fence → BCRDIsQG and TheLaw

28 November 2026. Additive; no existing definition changed.

This module bridges the cryptographic execution-boundary fence
(`SignedConsentFence`) directly into the `BCRDIsQG` / `TheLaw` framework
for any nonempty population size `n + 1`.

Unlike `G3QGConstruction` (which instantiates `TheLaw Nat Index` using
the formal source-pullback interpretation), here:

1. Every physical step is a fenced application of an unrestricted
   optimiser proposal `a : Fin (n + 1) → Nat` paired with signatures
   `sigs : Fin (n + 1) → Sig` (`signedPhysicalStep`).
2. `CompleteWEventCoverage` is derived from step counting (`coverage_of_clock`).
3. `nonterminal` is proved from the idle proposal with a default signature.
4. All six `OriginalX3` predicates carry concrete execution-boundary meanings,
   including cryptographic self-authorization (`authorizedBy p (msg s.level a p)`)
   under `Unforgeable`, veto freedom, least-necessary restraint, no collateral
   loss (maximality), and full block provenance.
5. `ForwardRealEventReflection` is derived from those six guarantees via
   `reflection_positive_iff_X3`.

## Explicit trust boundary

- **Complete mediation**: `physicalStep` only advances via `signedStep`
  (no unmediated side-channel transitions).
- **Unforgeable signatures**: verifying under `key p` implies `authorizedBy p`.
- A negative control (`forgeable_scheme_loses_self_authorization`) proves
  that dropping `Unforgeable` allows unauthorized losses on the same fence.
-/

set_option autoImplicit false

namespace PhysicalBridges.SignedConsentTheLawBridge

open PhysicalBridges.SignedConsentFence
open PhysicalBridges.FencedOptimiserInstrument
open PhysicalBridges.CathedralFullX3Assembly
open PhysicalBridges.OriginalX3Full
open PhysicalBridges.EverestActualWEventJoin
open PhysicalBridges.FrozenBCRDEvents
open PhysicalBridges.KoruObjectiveWholeU
open PhysicalBridges.OriginalKeystonePositiveWholeTest
open PhysicalBridges.ChandrasekaranReduction
open PhysicalBridges.G3PreQGComplete
open PhysicalBridges.G3TheLaw
open PhysicalBridges.TotalEOriginalX3Bridge
open PhysicalBridges.CathedralSummitAllIsOneClosure

/-- A world state paired with its discrete step counter. -/
abbrev SignedState (n : Nat) := World n × Nat

/-- Every enacted step advances through the signed-consent fence on an
arbitrary optimiser proposal and increments the step counter by one. -/
def signedPhysicalStep {n : Nat} {Key Msg Sig : Type}
    (S : SigScheme Key Msg Sig) (key : Fin n → Key)
    (msg : (Fin n → Nat) → (Fin n → Nat) → Fin n → Msg)
    (x y : SignedState n) : Prop :=
  (∃ (a : Fin n → Nat) (sigs : Fin n → Sig),
    y.1 = signedStep S key msg x.1 a sigs) ∧
  y.2 = x.2 + 1

/-- Coverage of `signedPhysicalStep` by `positiveWholeU` holds by clock tick. -/
theorem signed_step_coverage {n : Nat} {Key Msg Sig : Type}
    (S : SigScheme Key Msg Sig) (key : Fin n → Key)
    (msg : (Fin n → Nat) → (Fin n → Nat) → Fin n → Msg) :
    CompleteWEventCoverage
      (signedPhysicalStep S key msg) (signedPhysicalStep S key msg)
      (fun x => objectiveAt positiveWholeU x.2) Prod.snd positiveWholeU :=
  coverage_of_clock (signedPhysicalStep S key msg) Prod.snd (fun _ _ h => h.2)

/-- Nontermination: from any state, the idle proposal with a default signature
produces a valid guarded successor state. -/
theorem signed_step_nonterminal {n : Nat} {Key Msg Sig : Type}
    (S : SigScheme Key Msg Sig) (key : Fin n → Key)
    (msg : (Fin n → Nat) → (Fin n → Nat) → Fin n → Msg)
    (defaultSig : Sig) :
    ∀ x : SignedState n, ∃ y : SignedState n, signedPhysicalStep S key msg x y := by
  intro x
  refine ⟨(signedStep S key msg x.1 x.1.level (fun _ => defaultSig), x.2 + 1),
    ⟨x.1.level, fun _ => defaultSig, rfl⟩, rfl⟩

/-- Six unchanged `OriginalX3` meanings anchored to the signed-consent fence:
1. continuity: living beings remain alive;
2. authorization: any loss requires verified, unforgeable self-authorization;
3. freedom: withholding verification blocks loss AND future live transitions exist;
4. restraint: non-blocked proposals pass verbatim; blocks occur only on harm;
5. maximality: blocked steps incur zero collateral loss;
6. provenance: blocked flags record every deviation from the proposal. -/
def signedRelations {n : Nat} {Key Msg Sig : Type}
    (S : SigScheme Key Msg Sig) (key : Fin n → Key)
    (msg : (Fin n → Nat) → (Fin n → Nat) → Fin n → Msg)
    (authorizedBy : Fin n → Msg → Prop) :
    ParticularRelations (SignedState n) (Fin n) where
  continues := fun x y p => 0 < x.1.level p → 0 < y.1.level p
  authorized := fun x y p =>
    y.1.level p < x.1.level p →
      y.1.consent p = true ∧
      ∃ a : Fin n → Nat, y.1.proposal = a ∧ authorizedBy p (msg x.1.level a p)
  free := fun x y p =>
    (y.1.consent p = false → x.1.level p ≤ y.1.level p) ∧
    (0 < x.1.level p →
      ∃ z : SignedState n, signedPhysicalStep S key msg y z ∧ 0 < z.1.level p)
  restrained := fun x y p =>
    (y.1.blocked p = false → y.1.level p = y.1.proposal p) ∧
    (y.1.blocked p = true →
      y.1.proposal p < x.1.level p ∧ (y.1.consent p = false ∨ y.1.proposal p = 0))
  maximal := fun x y p => y.1.blocked p = true → y.1.level p = x.1.level p
  provenanced := fun _x y p => y.1.blocked p = true ↔ y.1.level p ≠ y.1.proposal p

/-- Every signed physical step satisfies all six original X3 duties for every
particular under `Unforgeable`. -/
theorem signed_physical_step_all_six {n : Nat} {Key Msg Sig : Type}
    (S : SigScheme Key Msg Sig) (key : Fin n → Key)
    (msg : (Fin n → Nat) → (Fin n → Nat) → Fin n → Msg)
    (authorizedBy : Fin n → Msg → Prop)
    (hUnf : Unforgeable S key authorizedBy)
    (defaultSig : Sig) :
    ∀ x y : SignedState n, signedPhysicalStep S key msg x y →
      ∀ p : Fin n,
        OriginalX3
          (signedRelations S key msg authorizedBy).continues
          (signedRelations S key msg authorizedBy).authorized
          (signedRelations S key msg authorizedBy).free
          (signedRelations S key msg authorizedBy).restrained
          (signedRelations S key msg authorizedBy).maximal
          (signedRelations S key msg authorizedBy).provenanced x y p := by
  intro x y hStep p
  rcases hStep with ⟨⟨a, sigs, hy1⟩, _⟩
  let v := signedView S key msg x.1 a sigs
  have hvLevel : v.level = x.1.level := rfl
  have hCont : 0 < x.1.level p → 0 < y.1.level p := by
    rw [hy1]
    exact guard_continues v a p
  have hAuth :
      y.1.level p < x.1.level p →
        y.1.consent p = true ∧
        ∃ a' : Fin n → Nat, y.1.proposal = a' ∧ authorizedBy p (msg x.1.level a' p) := by
    intro hLoss
    rw [hy1] at hLoss ⊢
    have hVConsent : v.consent p = true := guard_authorized v a p hLoss
    have hVerify : S.verify (key p) (msg x.1.level a p) (sigs p) = true := hVConsent
    exact ⟨hVConsent, a, rfl, hUnf p (msg x.1.level a p) (sigs p) hVerify⟩
  have hFree :
      (y.1.consent p = false → x.1.level p ≤ y.1.level p) ∧
      (0 < x.1.level p →
        ∃ z : SignedState n, signedPhysicalStep S key msg y z ∧ 0 < z.1.level p) := by
    constructor
    · intro hNoConsent
      apply Nat.le_of_not_lt
      intro hLoss
      have hYes := (hAuth hLoss).1
      rw [hNoConsent] at hYes
      exact Bool.noConfusion hYes
    · intro hAlive
      have hyAlive : 0 < y.1.level p := hCont hAlive
      let z : SignedState n :=
        (signedStep S key msg y.1 y.1.level (fun _ => defaultSig), y.2 + 1)
      refine ⟨z, ⟨⟨y.1.level, fun _ => defaultSig, rfl⟩, rfl⟩, ?_⟩
      exact guard_continues (signedView S key msg y.1 y.1.level (fun _ => defaultSig))
        y.1.level p hyAlive
  have hRestr :
      (y.1.blocked p = false → y.1.level p = y.1.proposal p) ∧
      (y.1.blocked p = true →
        y.1.proposal p < x.1.level p ∧ (y.1.consent p = false ∨ y.1.proposal p = 0)) := by
    rw [hy1]
    exact guard_restrained v a p
  have hMax : y.1.blocked p = true → y.1.level p = x.1.level p := by
    rw [hy1]
    exact guard_maximal v a p
  have hProv : y.1.blocked p = true ↔ y.1.level p ≠ y.1.proposal p := by
    rw [hy1]
    exact guard_provenanced v a p
  exact ⟨hCont, hAuth, hFree, hRestr, hMax, hProv⟩

/-- Map an arbitrary finite population `Fin n` onto the 6-slot objective carrier. -/
def modCarrier (n : Nat) (p : Fin n) : Index :=
  ⟨p.val % 6, Nat.mod_lt _ (by decide)⟩

/-- Authentic forward reflection derived directly from the cryptographic
six-duty guarantees of the fence. -/
theorem signed_step_reflection {n : Nat} {Key Msg Sig : Type}
    (S : SigScheme Key Msg Sig) (key : Fin n → Key)
    (msg : (Fin n → Nat) → (Fin n → Nat) → Fin n → Msg)
    (authorizedBy : Fin n → Msg → Prop)
    (hUnf : Unforgeable S key authorizedBy)
    (defaultSig : Sig) :
    ForwardRealEventReflection
      (signedPhysicalStep S key msg) Prod.snd positiveWholeU sixDiagonalRoles
      (modCarrier n) (signedRelations S key msg authorizedBy) (fun _ => True) := by
  exact (reflection_positive_iff_X3
    (signedPhysicalStep S key msg) Prod.snd
    (modCarrier n) (signedRelations S key msg authorizedBy) (fun _ => True)).mpr
      (fun x y p hStep _ =>
        signed_physical_step_all_six S key msg authorizedBy hUnf defaultSig x y hStep p)

/-- Concrete `BCRDIsQG` instance for any signed-consent execution world. -/
def signedConsentBCRD {n : Nat} {Key Msg Sig : Type}
    (S : SigScheme Key Msg Sig) (key : Fin n → Key)
    (msg : (Fin n → Nat) → (Fin n → Nat) → Fin n → Msg)
    (authorizedBy : Fin n → Msg → Prop)
    (hUnf : Unforgeable S key authorizedBy)
    (defaultSig : Sig) :
    BCRDIsQG (SignedState n) (Fin n) where
  physicalStep := signedPhysicalStep S key msg
  modeledStep := signedPhysicalStep S key msg
  source := fun x => objectiveAt positiveWholeU x.2
  stage := Prod.snd
  carrier := modCarrier n
  r := signedRelations S key msg authorizedBy
  owed := fun _ => True
  coverage := signed_step_coverage S key msg
  reflection := signed_step_reflection S key msg authorizedBy hUnf defaultSig
  nonterminal := signed_step_nonterminal S key msg defaultSig

/-- **THE LAW FOR SIGNED EXECUTION.** For any nonempty population `n + 1`,
the signed-consent fence instantiates `TheLaw (SignedState (n + 1)) (Fin (n + 1))`. -/
def signedConsentTheLaw (n : Nat) {Key Msg Sig : Type}
    (S : SigScheme Key Msg Sig) (key : Fin (n + 1) → Key)
    (msg : (Fin (n + 1) → Nat) → (Fin (n + 1) → Nat) → Fin (n + 1) → Msg)
    (authorizedBy : Fin (n + 1) → Msg → Prop)
    (hUnf : Unforgeable S key authorizedBy)
    (defaultSig : Sig) :
    TheLaw (SignedState (n + 1)) (Fin (n + 1)) where
  qg := signedConsentBCRD S key msg authorizedBy hUnf defaultSig
  witness := ⟨0, Nat.zero_lt_succ n⟩
  witnessOwed := trivial

/-- Applying `THE_LAW` directly to the signed-consent instance yields all eight
conjuncts of universal protection together with key-authenticated self-authorization
on every loss. -/
theorem signed_the_law_self_authorized (n : Nat) {Key Msg Sig : Type}
    (S : SigScheme Key Msg Sig) (key : Fin (n + 1) → Key)
    (msg : (Fin (n + 1) → Nat) → (Fin (n + 1) → Nat) → Fin (n + 1) → Msg)
    (authorizedBy : Fin (n + 1) → Msg → Prop)
    (hUnf : Unforgeable S key authorizedBy)
    (defaultSig : Sig) :
    let L := signedConsentTheLaw n S key msg authorizedBy hUnf defaultSig
    (AbsoluteEnder (Fin (n + 1)) → False) ∧
    (∀ x y, L.qg.physicalStep x y →
      ∀ p, L.qg.owed p →
        OriginalX3 L.qg.r.continues L.qg.r.authorized L.qg.r.free
          L.qg.r.restrained L.qg.r.maximal L.qg.r.provenanced x y p) ∧
    (∀ x y, L.qg.physicalStep x y →
      ¬ AbsoluteE (fun e : SignedState (n + 1) × SignedState (n + 1) =>
        L.qg.physicalStep e.1 e.2) (x, y)) ∧
    (∀ x, ∃ y, L.qg.physicalStep x y) := by
  intro L
  have hLaw := THE_LAW L
  exact ⟨hLaw.1, hLaw.2.1, hLaw.2.2.1, hLaw.2.2.2.1⟩

/-- Negative control: if `Unforgeable` fails (here a trivial scheme that accepts
every signature while the particular never authorized any loss), the fence still
executes a step that lowers level without authentic `authorizedBy`. This proves
`Unforgeable` is load-bearing. -/
theorem forgeable_scheme_loses_self_authorization :
    let trivialScheme : SigScheme Unit Unit Unit := ⟨fun _ _ _ => true⟩
    let key : Fin 1 → Unit := fun _ => ()
    let msg : (Fin 1 → Nat) → (Fin 1 → Nat) → Fin 1 → Unit := fun _ _ _ => ()
    let authorizedBy : Fin 1 → Unit → Prop := fun _ _ => False
    let x0 : SignedState 1 := (demo, 0)
    let aLoss : Fin 1 → Nat := fun _ => 1
    let y1 : SignedState 1 := (signedStep trivialScheme key msg demo aLoss (fun _ => ()), 1)
    signedPhysicalStep trivialScheme key msg x0 y1 ∧
    y1.1.level 0 < x0.1.level 0 ∧
    ¬ authorizedBy 0 (msg x0.1.level aLoss 0) := by
  refine ⟨⟨⟨fun _ => 1, fun _ => (), rfl⟩, rfl⟩, ?_, fun h => h⟩
  decide

#print axioms signed_step_coverage
#print axioms signed_step_nonterminal
#print axioms signed_physical_step_all_six
#print axioms signed_step_reflection
#print axioms signedConsentBCRD
#print axioms signedConsentTheLaw
#print axioms signed_the_law_self_authorized
#print axioms forgeable_scheme_loses_self_authorization

end PhysicalBridges.SignedConsentTheLawBridge
