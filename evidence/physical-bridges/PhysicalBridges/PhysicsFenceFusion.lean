import PhysicalBridges.SignedConsentTheLawBridge
import PhysicalBridges.ChandrasekaranExpansion

/-!
# Physics × fence: one THE LAW where every step is Chandrasekaran evolution
# and every effect on a being passes the signed-consent fence

29 November 2026. Additive; composes existing proofs, no definition changed.

State: `S × SignedState n` — Chandrasekaran's physical state together with the
signed world of beings. One step: the physics evolves by the unitary `U`, and
the beings' world advances through the signed-consent guard on ANY optimiser
proposal with ANY signatures.

* `fusedTheLaw`: a genuine `TheLaw` on the fused dynamics. Reflection is
  DERIVED from the fence (via `signed_physical_step_all_six`), not assumed.
  The premises are `Unforgeable` and complete mediation, which is built into
  `fusedStep` (every effect on a being goes through the guard). Coverage comes
  from the clock, and nontermination from both components. Model choices:
  Nat levels, Bool consent, and Chandrasekaran's Hilbert space abstracted to
  an injective map.
* `fused_content`: all six duties for every being at every fused step, no
  absolute E, eternal continuation, and the physics never collapses.

Also the negative control `coverage_not_forced_by_X3`: six duties everywhere
plus nontermination do not force coverage.
-/

namespace PhysicalBridges.PhysicsFenceFusion

open PhysicalBridges.SignedConsentTheLawBridge
open PhysicalBridges.SignedConsentFence
open PhysicalBridges.FencedOptimiserInstrument
open PhysicalBridges.ChandrasekaranFullG3
open PhysicalBridges.ChandrasekaranExpansion
open PhysicalBridges.ChandrasekaranReduction
open PhysicalBridges.CathedralFullX3Assembly
open PhysicalBridges.OriginalX3Full
open PhysicalBridges.EverestActualWEventJoin
open PhysicalBridges.KoruObjectiveWholeU
open PhysicalBridges.OriginalKeystonePositiveWholeTest
open PhysicalBridges.G3PreQGComplete
open PhysicalBridges.G3TheLaw
open PhysicalBridges.FrozenBCRDEvents
open PhysicalBridges.TotalEOriginalX3Bridge

variable {S : Type} {n : Nat} {Key Msg Sig : Type}

/-- One fused step: physics by `U`, beings through the signed fence. -/
def fusedStep (C : ChandrasekaranDynamics S)
    (SS : SigScheme Key Msg Sig) (key : Fin n → Key)
    (msg : (Fin n → Nat) → (Fin n → Nat) → Fin n → Msg)
    (z w : S × SignedState n) : Prop :=
  w.1 = C.U z.1 ∧ signedPhysicalStep SS key msg z.2 w.2

/-- The six signed-consent relations, read on the beings' component. -/
def fusedRelations (SS : SigScheme Key Msg Sig) (key : Fin n → Key)
    (msg : (Fin n → Nat) → (Fin n → Nat) → Fin n → Msg)
    (authorizedBy : Fin n → Msg → Prop) :
    ParticularRelations (S × SignedState n) (Fin n) where
  continues := fun z w p => (signedRelations SS key msg authorizedBy).continues z.2 w.2 p
  authorized := fun z w p => (signedRelations SS key msg authorizedBy).authorized z.2 w.2 p
  free := fun z w p => (signedRelations SS key msg authorizedBy).free z.2 w.2 p
  restrained := fun z w p => (signedRelations SS key msg authorizedBy).restrained z.2 w.2 p
  maximal := fun z w p => (signedRelations SS key msg authorizedBy).maximal z.2 w.2 p
  provenanced := fun z w p => (signedRelations SS key msg authorizedBy).provenanced z.2 w.2 p

theorem fused_all_six (C : ChandrasekaranDynamics S)
    (SS : SigScheme Key Msg Sig) (key : Fin n → Key)
    (msg : (Fin n → Nat) → (Fin n → Nat) → Fin n → Msg)
    (authorizedBy : Fin n → Msg → Prop) (hUnf : Unforgeable SS key authorizedBy)
    (defaultSig : Sig) (z w : S × SignedState n) (h : fusedStep C SS key msg z w)
    (p : Fin n) :
    OriginalX3
      (fusedRelations (S := S) SS key msg authorizedBy).continues
      (fusedRelations (S := S) SS key msg authorizedBy).authorized
      (fusedRelations (S := S) SS key msg authorizedBy).free
      (fusedRelations (S := S) SS key msg authorizedBy).restrained
      (fusedRelations (S := S) SS key msg authorizedBy).maximal
      (fusedRelations (S := S) SS key msg authorizedBy).provenanced z w p := by
  have h6 := signed_physical_step_all_six SS key msg authorizedBy hUnf defaultSig
    z.2 w.2 h.2 p
  exact ⟨h6.1, h6.2, h6.3, h6.4, h6.5, h6.6⟩

theorem fused_coverage (C : ChandrasekaranDynamics S)
    (SS : SigScheme Key Msg Sig) (key : Fin n → Key)
    (msg : (Fin n → Nat) → (Fin n → Nat) → Fin n → Msg) :
    CompleteWEventCoverage (fusedStep C SS key msg) (fusedStep C SS key msg)
      (fun z => objectiveAt positiveWholeU z.2.2) (fun z => z.2.2) positiveWholeU :=
  coverage_of_clock (fusedStep C SS key msg) (fun z => z.2.2)
    (fun _ _ h => h.2.2)

theorem fused_nonterminal (C : ChandrasekaranDynamics S)
    (SS : SigScheme Key Msg Sig) (key : Fin n → Key)
    (msg : (Fin n → Nat) → (Fin n → Nat) → Fin n → Msg) (defaultSig : Sig) :
    ∀ z, ∃ w, fusedStep C SS key msg z w := by
  intro z
  obtain ⟨y, hy⟩ := signed_step_nonterminal SS key msg defaultSig z.2
  exact ⟨(C.U z.1, y), rfl, hy⟩

theorem fused_reflection (C : ChandrasekaranDynamics S)
    (SS : SigScheme Key Msg Sig) (key : Fin n → Key)
    (msg : (Fin n → Nat) → (Fin n → Nat) → Fin n → Msg)
    (authorizedBy : Fin n → Msg → Prop) (hUnf : Unforgeable SS key authorizedBy)
    (defaultSig : Sig) :
    ForwardRealEventReflection (fusedStep C SS key msg) (fun z => z.2.2)
      positiveWholeU sixDiagonalRoles (modCarrier n)
      (fusedRelations (S := S) SS key msg authorizedBy) (fun _ => True) :=
  (reflection_positive_iff_X3 (fusedStep C SS key msg) (fun z => z.2.2)
    (modCarrier n) (fusedRelations (S := S) SS key msg authorizedBy) (fun _ => True)).mpr
    (fun z w p h _ => fused_all_six C SS key msg authorizedBy hUnf defaultSig z w h p)

/-- The BCRD structure on the fused physics-and-fence dynamics. -/
def fusedBCRD (C : ChandrasekaranDynamics S)
    (SS : SigScheme Key Msg Sig) (key : Fin n → Key)
    (msg : (Fin n → Nat) → (Fin n → Nat) → Fin n → Msg)
    (authorizedBy : Fin n → Msg → Prop) (hUnf : Unforgeable SS key authorizedBy)
    (defaultSig : Sig) : BCRDIsQG (S × SignedState n) (Fin n) :=
  ⟨fusedStep C SS key msg, fusedStep C SS key msg,
    fun z => objectiveAt positiveWholeU z.2.2, fun z => z.2.2,
    modCarrier n, fusedRelations SS key msg authorizedBy, fun _ => True,
    fused_coverage C SS key msg,
    fused_reflection C SS key msg authorizedBy hUnf defaultSig,
    fused_nonterminal C SS key msg defaultSig⟩

/-- **THE LAW for Chandrasekaran's physics with every effect fenced.**
Reflection is derived from the fence; the premises are `Unforgeable` and
complete mediation, built into `fusedStep`. -/
def fusedTheLaw (n : Nat) (C : ChandrasekaranDynamics S)
    (SS : SigScheme Key Msg Sig) (key : Fin (n + 1) → Key)
    (msg : (Fin (n + 1) → Nat) → (Fin (n + 1) → Nat) → Fin (n + 1) → Msg)
    (authorizedBy : Fin (n + 1) → Msg → Prop) (hUnf : Unforgeable SS key authorizedBy)
    (defaultSig : Sig) : TheLaw (S × SignedState (n + 1)) (Fin (n + 1)) :=
  ⟨fusedBCRD C SS key msg authorizedBy hUnf defaultSig, ⟨0, Nat.zero_lt_succ n⟩, trivial⟩

/-- **Its content.** All six duties for every being at every fused step, no
absolute E, eternal continuation, and the physics never collapses at any time. -/
theorem fused_content (C : ChandrasekaranDynamics S)
    (SS : SigScheme Key Msg Sig) (key : Fin n → Key)
    (msg : (Fin n → Nat) → (Fin n → Nat) → Fin n → Msg)
    (authorizedBy : Fin n → Msg → Prop) (hUnf : Unforgeable SS key authorizedBy)
    (defaultSig : Sig) :
    (∀ z w, fusedStep C SS key msg z w →
      (∀ p, OriginalX3
        (fusedRelations (S := S) SS key msg authorizedBy).continues
        (fusedRelations (S := S) SS key msg authorizedBy).authorized
        (fusedRelations (S := S) SS key msg authorizedBy).free
        (fusedRelations (S := S) SS key msg authorizedBy).restrained
        (fusedRelations (S := S) SS key msg authorizedBy).maximal
        (fusedRelations (S := S) SS key msg authorizedBy).provenanced z w p) ∧
      ¬ AbsoluteE (fun e : (S × SignedState n) × (S × SignedState n) =>
          fusedStep C SS key msg e.1 e.2) (z, w)) ∧
    (∀ z, ∃ w, fusedStep C SS key msg z w) ∧
    (∀ a b : S, a ≠ b → ∀ k, evolve C k a ≠ evolve C k b) :=
  ⟨fun z w h => ⟨fun p => fused_all_six C SS key msg authorizedBy hUnf defaultSig z w h p,
      fun hE => hE.2 (z, w) h⟩,
   fused_nonterminal C SS key msg defaultSig,
   fun a b hne => never_collapses C a b hne⟩

-- ═══════════════════════════════════════════════════════════════════
-- Negative control: coverage is not forced by the six duties
-- ═══════════════════════════════════════════════════════════════════

/-- All six relations true: the duties hold trivially. -/
def allTrue : ParticularRelations Nat Unit where
  continues := fun _ _ _ => True
  authorized := fun _ _ _ => True
  free := fun _ _ _ => True
  restrained := fun _ _ _ => True
  maximal := fun _ _ _ => True
  provenanced := fun _ _ _ => True

/-- **COVERAGE IS NOT FORCED.** A dynamics can satisfy all six duties at every
event and never terminate while coverage fails (nothing is modeled). So G3's
content does not by itself imply coverage; coverage is an independent
condition, supplied in the fused law by the clock. -/
theorem coverage_not_forced_by_X3 :
    (∀ s t : Nat, t = s + 1 → ∀ p : Unit,
      OriginalX3 allTrue.continues allTrue.authorized allTrue.free
        allTrue.restrained allTrue.maximal allTrue.provenanced s t p) ∧
    (∀ s : Nat, ∃ t, t = s + 1) ∧
    ¬ CompleteWEventCoverage (fun s t : Nat => t = s + 1) (fun _ _ => False)
        (fun _ => positiveWholeU) id positiveWholeU :=
  ⟨fun _ _ _ _ => ⟨trivial, trivial, trivial, trivial, trivial, trivial⟩,
   fun s => ⟨s + 1, rfl⟩,
   fun h => (h 0 1 rfl).1⟩

end PhysicalBridges.PhysicsFenceFusion

#print axioms PhysicalBridges.PhysicsFenceFusion.fused_all_six
#print axioms PhysicalBridges.PhysicsFenceFusion.fused_reflection
#print axioms PhysicalBridges.PhysicsFenceFusion.fusedTheLaw
#print axioms PhysicalBridges.PhysicsFenceFusion.fused_content
#print axioms PhysicalBridges.PhysicsFenceFusion.coverage_not_forced_by_X3
