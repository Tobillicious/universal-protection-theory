import PhysicalBridges.SignedConsentFence

/-!
# The human quorum: signer owns signature

29 November 2026. Additive; reuses `SignedConsentFence.SigScheme` and
`Unforgeable` unchanged.

Each being may vote for a premise (for example, that every being ought to be
kept) by signing it with its own key. A vote is counted only if it verifies
under that voter's own key. Under `Unforgeable`:

* `every_counted_vote_is_the_voters_own`: every counted vote was cast by the
  voter itself;
* `no_vote_on_behalf`: no one who did not authorize the premise is counted;
* `quorum_means_k_authors`: a quorum of `k` means at least `k` counted voters,
  each of whom authorized the premise themselves.
-/

namespace PhysicalBridges.HumanQuorum

open PhysicalBridges.SignedConsentFence

variable {n : Nat} {Key Msg Sig : Type}

/-- The voters whose submitted signature verifies under their own key. -/
def counted (S : SigScheme Key Msg Sig) (key : Fin n → Key)
    (premise : Msg) (votes : Fin n → Sig) : List (Fin n) :=
  (List.finRange n).filter (fun p => S.verify (key p) premise (votes p))

def QuorumReached (S : SigScheme Key Msg Sig) (key : Fin n → Key)
    (premise : Msg) (votes : Fin n → Sig) (k : Nat) : Prop :=
  k ≤ (counted S key premise votes).length

theorem every_counted_vote_is_the_voters_own
    (S : SigScheme Key Msg Sig) (key : Fin n → Key)
    (authorizedBy : Fin n → Msg → Prop) (hUnf : Unforgeable S key authorizedBy)
    (premise : Msg) (votes : Fin n → Sig) :
    ∀ p ∈ counted S key premise votes, authorizedBy p premise := by
  intro p hp
  have h := (List.mem_filter.mp hp).2
  exact hUnf p premise (votes p) h

theorem no_vote_on_behalf
    (S : SigScheme Key Msg Sig) (key : Fin n → Key)
    (authorizedBy : Fin n → Msg → Prop) (hUnf : Unforgeable S key authorizedBy)
    (premise : Msg) (votes : Fin n → Sig) (p : Fin n)
    (hNot : ¬ authorizedBy p premise) :
    p ∉ counted S key premise votes :=
  fun hp => hNot (every_counted_vote_is_the_voters_own S key authorizedBy hUnf
    premise votes p hp)

theorem quorum_means_k_authors
    (S : SigScheme Key Msg Sig) (key : Fin n → Key)
    (authorizedBy : Fin n → Msg → Prop) (hUnf : Unforgeable S key authorizedBy)
    (premise : Msg) (votes : Fin n → Sig) (k : Nat)
    (hQ : QuorumReached S key premise votes k) :
    ∃ L : List (Fin n), k ≤ L.length ∧ ∀ p ∈ L, authorizedBy p premise :=
  ⟨counted S key premise votes, hQ,
   every_counted_vote_is_the_voters_own S key authorizedBy hUnf premise votes⟩

end PhysicalBridges.HumanQuorum

#print axioms PhysicalBridges.HumanQuorum.every_counted_vote_is_the_voters_own
#print axioms PhysicalBridges.HumanQuorum.no_vote_on_behalf
#print axioms PhysicalBridges.HumanQuorum.quorum_means_k_authors
