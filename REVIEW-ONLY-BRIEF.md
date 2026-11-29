# Review brief (review only, never merge)

Every other file here is copied byte for byte from `main` at 6f4ccc82.
Excluded: generated `.lake` output, binaries, data/log files, `.github/`.

Lean checks that each proof matches its statement. Please check whether the
statements, definitions and premises mean what the prose says. Be adversarial;
do not assume the conclusions are right.

## Questions

1. Is any premise equivalent to, or a repackaging of, the conclusion?
2. Does the result hold with trivial relations (`True`), an always-true `owed`
   or `authorizedBy`, or a toy model such as `Nat` with successor?
3. Do names, docstrings, README, papers or published descriptions claim more
   than the theorem states ("unconditional", "necessary", "derived", "discharge")?
4. Do the definitions match their intended meaning: `OriginalX3`, `AbsoluteE`,
   `CompleteWEventCoverage`, `ForwardRealEventReflection`, `BCRDIsQG`,
   `TheLaw`, `positiveWholeU`?
5. Do the checks check anything: CI, axiom audit, placeholder scan, Python, Z, B?

## Problems already known (verify; find what is missing)

- `ForwardRealEventReflection` at `positiveWholeU` is equivalent to all six
  duties at every modelled step, so `chandrasekaran_discharge`,
  `chandrasekaran_full_G3` (`hThesis`) and similar assume their conclusion.
- `hBridge` / `hGodLove` in `GKoruGodModusPonens` carry the X3 content.
- `AbsoluteE` is impossible by definition, so "no absolute E" holds for every
  dynamics, harmful ones included.
- `THE_LAW_HOLDS` is on `Nat`, with always-true source relations.
- Fence results hold by construction: steps are defined to pass the guard.
  `Protector` restates the guard's specification.
- `TheoryIsConsistent` uses `authorizedBy := True`; it shows satisfiability only.
- `ChandrasekaranDynamics` is an injective map with a counter. The fit to
  arXiv:2611.34924v1 is prose; the +1 clock and the physics are not formalised.
- `unitary -> nonterminal` holds for any function; unitarity is not used.
- arXiv #1 has translated abstracts still stating a false biconditional, and
  the short version and the quorum file still claim it.
- Build output is tracked in git, so a fast CI pass may not mean a full rebuild.
