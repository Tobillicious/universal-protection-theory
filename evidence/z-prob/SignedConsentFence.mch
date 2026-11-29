/* Signed-consent fence, B model for ProB.
   Mirrors Lean PhysicalBridges.SignedConsentFence / FencedOptimiserInstrument.guard.
   An unrestricted optimiser proposes ANY next level for each being, with ANY
   signature bits. sig(p) = TRUE models a signature that verifies under p's own
   key (unforgeability is the stated assumption, not modelled here).
   The fence blocks exactly the harmful coordinates: any ending, and any loss
   without p's own signature. */
MACHINE SignedConsentFence
SETS BEING = {b1, b2}
VARIABLES lvl, prev, signed
INVARIANT
  lvl : BEING --> 0..3 & prev : BEING --> 0..3 & signed : BEING --> BOOL &
  /* continuation: no living being is ever ended */
  !p.(p : BEING => (prev(p) > 0 => lvl(p) > 0)) &
  /* authorization: every loss was signed by the being that suffers it */
  !p.(p : BEING => (lvl(p) < prev(p) => signed(p) = TRUE))
INITIALISATION
  lvl, prev, signed := BEING * {2}, BEING * {2}, BEING * {FALSE}
OPERATIONS
  Propose(a, sig) =
    PRE a : BEING --> 0..3 & sig : BEING --> BOOL THEN
      prev := lvl ||
      signed := sig ||
      lvl := {p, v | p : BEING & v : 0..3 &
        (( a(p) < lvl(p) & (sig(p) = FALSE or a(p) = 0) & v = lvl(p)) or
         (not(a(p) < lvl(p) & (sig(p) = FALSE or a(p) = 0)) & v = a(p)))}
    END
END
