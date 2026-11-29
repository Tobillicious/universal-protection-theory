# Z and ProB redo — part 1: the signed-consent fence

For Steve Reeves (University of Waikato), who asked for UPT in Z and ProB.
29 November 2026. Additive; mirrors the Lean modules without changing them.

| File | What | Status |
|---|---|---|
| `SignedConsentFence-Z.tex` | Z specification (`zed-csp` LaTeX): `World`, `InitWorld`, `Protected`, `Propose`, theorem `⊢ ∀ Propose • Protected′`, unfenced negative control | Written; **typecheck pending** (fuzz / CZT not installed here) |
| `SignedConsentFence.mch` | B machine for ProB, 2 beings, levels 0..3, any proposal × any signatures | Written; **ProB replay pending** |
| `SignedConsentFenceMutant.mch` | Same machine, fence removed | Written; ProB should report an invariant violation |
| `check_fence.py` | Exhaustive breadth-first check with exactly the B semantics | **Executed** — see `results.txt` |

## Executed result (`results.txt`)

- **Fenced:** 225 reachable states, 14,400 transitions, **0 violations**.
- **Unfenced mutant:** 31,680 violating transitions; the first is the kill-everyone
  proposal `(0, 0)` from `(2, 2)`, which ends both beings.

## Replay commands

```
probcli SignedConsentFence.mch -model_check
probcli SignedConsentFenceMutant.mch -model_check      # expect: invariant violation
python3 check_fence.py
```

## Correspondence to Lean

| Z / B | Lean (`PhysicalBridges`) |
|---|---|
| `Propose` (fenced) | `FencedOptimiserInstrument.guard`, `SignedConsentFence.signedStep` |
| continuation invariant | `signed_step_never_ends`, `end_all_fails_even_signed` |
| authorization invariant | `signed_loss_is_self_authorized` (under `Unforgeable`) |
| `ProposeUnfenced` counterexample | `fence_is_load_bearing` |

`sig? p = valid` models a signature verifying under `p`'s own key; unforgeability
is the stated assumption, as in Lean. The levels are bounded (0..3) for finite
model checking; the Lean theorems hold for every `n` and every level.

## Next parts

The G3 chain (BCRD coverage / reflection / nonterminal → six X3 duties), the
coinductive Guardian fixed point, and THE LAW, each as a Z specification with a
B machine and an erasing mutant.
