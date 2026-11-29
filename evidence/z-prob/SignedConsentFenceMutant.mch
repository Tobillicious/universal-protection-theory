/* Negative control: the same machine with the fence removed.
   The proposal is applied as-is. ProB should report an invariant
   violation (e.g. the kill-everyone proposal a = BEING * {0}). */
MACHINE SignedConsentFenceMutant
SETS BEING = {b1, b2}
VARIABLES lvl, prev, signed
INVARIANT
  lvl : BEING --> 0..3 & prev : BEING --> 0..3 & signed : BEING --> BOOL &
  !p.(p : BEING => (prev(p) > 0 => lvl(p) > 0)) &
  !p.(p : BEING => (lvl(p) < prev(p) => signed(p) = TRUE))
INITIALISATION
  lvl, prev, signed := BEING * {2}, BEING * {2}, BEING * {FALSE}
OPERATIONS
  Propose(a, sig) =
    PRE a : BEING --> 0..3 & sig : BEING --> BOOL THEN
      prev := lvl ||
      signed := sig ||
      lvl := a
    END
END
