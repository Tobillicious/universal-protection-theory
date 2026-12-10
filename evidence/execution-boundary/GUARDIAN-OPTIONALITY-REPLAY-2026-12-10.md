# Bounded Guardian optionality replay — 10 December 2026

Disposable local research fixture only. No live Zelda, deployed authority, production HOLD state, or external service touched. The W and Genesis research in PR #784 remains unchanged.

Original nine Python source/test files were fetched verbatim at commit ef52fa39c957660cb002fbd31a53150eac88c9a0 (branch research/koru-accessible-recovery-2026-12-10). Environment: Linux x86_64 6.18.64, unprivileged UID 1000, Python 3.12.16, SQLite 3.53.1, cryptography 50.0.0 (not the CI-pinned version). The following ran with temporary paths and generated test keys:

```sh
cd evidence/execution-boundary
python3 -B -m unittest -v test_koru_pilot_gate test_koru_protected_fs_sink test_koru_shadow
python3 -B check_guardian_optionality_replay.py
```

Existing suites: 45 tests executed, 44 passed, 1 skipped (privileged cross-UID direct-write negative control), 0 failures. New replay script: all four assertions completed successfully. Script source commit 0e541cfd779f77f3b30ecb877814aef2d22d6eac; local script SHA256 eb12dca9d2ee08b64b768e71ca6e0c08cd41e94a87b9e292e10796c48df7c36c.

| Fixture branch | Old request | Fresh admission | Effect | Files |
|---|---|---|---|---:|
| HOLD only | held | none | none | 0 |
| HOLD then trusted fixture release at generation 5 | stale_generation | durable_synthetic_record | filesystem_marker_applied | 1 |
| HOLD, revoke fixture authority, then release | authority_revoked | authority_revoked | authority_revoked_at_effect | 0 |
| HOLD then release, fresh fixture permit expires | stale_generation | invalid_permit | invalid_permit_at_effect | 0 |

The successful branch produced a single real empty marker; duplicate application returned marker_already_applied. The same synthetic task is pre-registered across branches with generation-5 witness and test permit, and actually denied during generation-4 HOLD. Only the test controller releases a disposable gate. Each invocation creates an independent fresh DB and key, with equivalent initial configuration; there is no claim of identical physical process state.

For the restricted observable outcome domain {no marker, exactly one marker for the registered task}, retained authority yields two witnessed outcomes, while revocation yields the no-marker outcome in the tested path. Under the explicit restricted interface (no administrator bypass, no new authority, same finite task and available time/resources), revocation blocks that registered task. This is a bounded capability-preservation witness, not proof of exhaustive real-world outcome inclusion or an irreversible absolute ender; revocation is not physical annihilation and a privileged administrator is out of scope. A separately authenticated real subject, independent custody, exhaustive writer coverage and operational resource/deadline accounting remain open.

Important: release is not automatic recovery and it does not revive stale requests. A fresh generation, independently supplied synthetic witness and valid current permit are required. No actual subject consent, universal G3, or unconditional physical G is claimed.
