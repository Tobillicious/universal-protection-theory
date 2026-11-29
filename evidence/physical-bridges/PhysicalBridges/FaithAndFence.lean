import PhysicalBridges.G3GuardianFixedPointJoin
import PhysicalBridges.HumanQuorum

/-!
# Faith authorizes, the fence enforces

29 November 2026. Additive; composes existing proofs, no definition changed.

One key per being does two jobs under the same unforgeability assumption:
it signs that being's consent to the Guardian (its vote, its faith), and it
is the ONLY key that can authorize any loss to that being.

`faith_authorizes_fence_enforces`: given a community whose members each sign
only what their own faith-ethic permits, with every effect passing the
signed-consent fence,
1. THE LAW holds with reflection derived from the fence (`faithfulLaw`), and
   all six duties hold for every being at every step;
2. every being's own faith-ethic is preserved at every step, even against a
   hostile optimiser that shares none of it;
3. a quorum for the Guardian means at least `k` beings consented themselves;
4. no one's consent to the Guardian is counted on their behalf;
5. the key that signs a being's consent to the Guardian is the only key
   that can authorize a loss to that being.

Premises: `Unforgeable` and complete mediation (built into the signed step).
Faith supplies authorization and legitimacy; the fence supplies enforcement,
independent of what any optimiser believes.
-/

namespace PhysicalBridges.FaithAndFence

open PhysicalBridges.SignedConsentFence
open PhysicalBridges.SignedConsentTheLawBridge
open PhysicalBridges.G3GuardianFixedPointJoin
open PhysicalBridges.HumanQuorum
open PhysicalBridges.FencedOptimiserInstrument
open PhysicalBridges.OriginalX3Full
open PhysicalBridges.G3TheLaw

variable {Key Msg Sig : Type}

/-- THE LAW for a faithful community behind the fence. -/
def faithfulLaw (n : Nat) (SS : SigScheme Key Msg Sig) (key : Fin (n + 1) → Key)
    (msg : (Fin (n + 1) → Nat) → (Fin (n + 1) → Nat) → Fin (n + 1) → Msg)
    (authorizedBy : Fin (n + 1) → Msg → Prop) (hUnf : Unforgeable SS key authorizedBy)
    (defaultSig : Sig) : TheLaw (SignedState (n + 1)) (Fin (n + 1)) :=
  signedConsentTheLaw n SS key msg authorizedBy hUnf defaultSig

/-- **FAITH AUTHORIZES, THE FENCE ENFORCES.** -/
theorem faith_authorizes_fence_enforces {n : Nat}
    (SS : SigScheme Key Msg Sig) (key : Fin n → Key)
    (msg : (Fin n → Nat) → (Fin n → Nat) → Fin n → Msg)
    (authorizedBy : Fin n → Msg → Prop) (hUnf : Unforgeable SS key authorizedBy)
    (defaultSig : Sig)
    (faith : Fin n → Nat → Prop) (hUp : UpwardEthic faith)
    (hSignsByFaith : EthicGatedAuthorization msg authorizedBy faith)
    (guardianConsent : Msg) (votes : Fin n → Sig) :
    -- 1. all six duties for every being at every fenced step
    (∀ x y : SignedState n, signedPhysicalStep SS key msg x y → ∀ p : Fin n,
      OriginalX3
        (signedRelations SS key msg authorizedBy).continues
        (signedRelations SS key msg authorizedBy).authorized
        (signedRelations SS key msg authorizedBy).free
        (signedRelations SS key msg authorizedBy).restrained
        (signedRelations SS key msg authorizedBy).maximal
        (signedRelations SS key msg authorizedBy).provenanced x y p) ∧
    -- 2. every being's own faith-ethic preserved, whatever the optimiser wants
    (∀ x y : SignedState n, signedPhysicalStep SS key msg x y → ∀ p : Fin n,
      faith p (x.1.level p) → faith p (y.1.level p)) ∧
    -- 3. a Guardian quorum of k means k beings consented themselves
    (∀ k, QuorumReached SS key guardianConsent votes k →
      ∃ L : List (Fin n), k ≤ L.length ∧ ∀ p ∈ L, authorizedBy p guardianConsent) ∧
    -- 4. no consent to the Guardian counted on anyone's behalf
    (∀ p, ¬ authorizedBy p guardianConsent → p ∉ counted SS key guardianConsent votes) ∧
    -- 5. one key: the voter's own key is the only key that authorizes its losses
    (∀ (s : World n) (a : Fin n → Nat) (sigs : Fin n → Sig) (p : Fin n),
      (signedStep SS key msg s a sigs).level p < s.level p →
        authorizedBy p (msg s.level a p)) :=
  ⟨signed_physical_step_all_six SS key msg authorizedBy hUnf defaultSig,
   fun x y h => signed_step_preserves_heterogeneous_ethics SS key msg authorizedBy
     faith hUnf hUp hSignsByFaith x y h,
   fun k hQ => quorum_means_k_authors SS key authorizedBy hUnf guardianConsent votes k hQ,
   fun p hNot => no_vote_on_behalf SS key authorizedBy hUnf guardianConsent votes p hNot,
   fun s a sigs p hLoss =>
     signed_loss_is_self_authorized SS key msg authorizedBy hUnf s a sigs p hLoss⟩

end PhysicalBridges.FaithAndFence

#print axioms PhysicalBridges.FaithAndFence.faithfulLaw
#print axioms PhysicalBridges.FaithAndFence.faith_authorizes_fence_enforces
