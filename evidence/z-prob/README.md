# Z and ProB redo — part 1: the signed-consent fence

For Steve Reeves (University of Waikato), who asked for UPT in Z and ProB.
29 November 2026. Additive; mirrors the Lean modules without changing them.

| File | What | Status |
|---|---|---|
| `SignedConsentFence-Z.tex` | Z specification (`zed-csp` LaTeX): `World`, `InitWorld`, `Protected`, `Propose`, theorem `⊢ ∀ Propose • Protected′`, unfenced negative control | Native CZT 1.5.0 typecheck passed (receipt below) |
| `SignedConsentFence.mch` | B machine for ProB, 2 beings, levels 0..3, any proposal × any signatures | Native ProB 1.16.0 exhaustive check passed (receipt below) |
| `SignedConsentFenceMutant.mch` | Same machine, fence removed | Native ProB detected the expected invariant violation (receipt below) |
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

## Native verification receipt — 4 December 2026

PR #782, workflow [47219117181](https://github.com/Tobillicious/universal-protection-theory/actions/runs/47219117181),
head commit `dd265bc5b8a1adbec4ddcb62595645f1a5a1b0cb`.

- ProB 1.16.0-final: 225 initialized reachable states analyzed, 14,401 transitions including initialization; all states visited, no counterexample. The unfenced mutant triggered the expected invariant violation, with both protection predicates false.
- CZT 1.5.0: parsing/typechecking completed with 0 warnings and errors. This is not a proof of the Z theorem.
- Python replay matched the original results.txt.
- All six workflows succeeded at the cited head. Later commits require fresh replay.
- Download SHA-256 values were taken from this successful run and pinned in the workflow to detect drift. These are observed digests, not independently authenticated upstream checksums.
- These results concern the finite model and its stated signature-validity assumption; they do not establish cryptographic unforgeability or enforcement in a deployed system.

The checksum-pinned replay at head `0031129dc80c0b6a682ac0f35b9bfe29cccbb3de` also passed all six workflows, including both native verification jobs ([run 47219918892](https://github.com/Tobillicious/universal-protection-theory/actions/runs/47219918892)). Fresh integration replay follows the merge of #780 and #781.
