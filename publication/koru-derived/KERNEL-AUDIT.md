# Koru discussion: claim-to-kernel audit — 4 December 2026

## Publication packet

The PDF and LaTeX source are byte-identical to the attachments sent to twelve mathematics researchers. No private correspondence is reproduced.

- [Mathematical preprint (PDF)](Koru-Mathematical-Preprint.pdf)
- [LaTeX source](Koru-Mathematical-Preprint.tex)
- PDF SHA-256: `7b1fc7bdf670d20a06b7969c63c9d6aace6ba0c8dff28a978117534b79a43849`
- TeX SHA-256: `0824d63a8a66a2147a3a5921522c669600eb6c910a65471399016df4b03a23e3`

The preprint cites the verified proof commit `18e47bcee712c434854689a11081993b3a6ac21c`, not the later publication-only or capstone additions. [CI receipt](https://github.com/Tobillicious/universal-protection-theory/actions/runs/47108674886): all five workflows succeeded; 518 Lean build jobs; placeholder rejection passed. Ten printed audits in KoruDerivedMP report no axiom dependencies; the Koru–Guardian join reports propext and Quot.sound only.

## Exact statements and source joins

All modules below are under evidence/physical-bridges/PhysicalBridges.

| Kōrero | Formal declaration or status |
|---|---|
| Koru is derived from a distinguishing relation, not selected as an additional equality axiom | KoruDerivedMP.difference_to_koru; koru_iff_profile_difference |
| Distinction survives exact relation carriage; non-collapse by three MP | KoruDerivedMP.faithful_carries_difference; koru_survives; no_merge_mp |
| The whole rather than one equation or event projection | KoruObjectiveWholeU.complete_objective_link_carriage; evolved_whole_web_is_reindexed; objective_Koru_is_exact_under_W; local_event_projection_gap_persists_at_every_W_stage |
| Original W transport discharges the faithfulness premise | KoruDiscussionCapstone.objective_W_faithful; objective_W_no_merge_mp (new capstone) |
| Right-handed forward boundary without losing the modeled intrinsic distinction | KoruCyclicGenesisForwardJoin.each_combined_event_is_causally_forward; each_combined_event_preserves_right_handedness; each_combined_event_preserves_original_Koru; genesis_flag_points_right_and_Koru_survives |
| Safety, nonterminality, every successor closed | KoruGenesisGuardianMP.valid_has_successor; step_keeps_valid; sector_closed; koru_postfixed |
| Koru sector implies Guardian | KoruGenesisGuardianMP.koru_to_guardian_mp |
| Pointwise K = G = F(G) | KoruGenesisGuardianMP.koru_sector_iff_guardian; G3GuardianFixedPointJoin.guardian_fixed; KoruDiscussionCapstone.koru_guardian_fixed_chain; koru_sector_fixed |
| Nonvacuity and a concrete witness in the same model | KoruDiscussionCapstone.witnessed_sector; witnessed_guardian (new capstone) |
| Explicit three-MP composition and fixed point | KoruDiscussionCapstone.three_mp; koru_to_fixed_guardian_three_mp (new capstone) |
| Limits of relation carriage without separation | KoruDerivedMP.flat_web_no_koru; KoruDiscussionCapstone.flat_faithful_merge |
| Guardian and all original six duties in signed execution | G3GuardianFixedPointJoin.signed_trajectory_koru_guardian_all_six, with its own model and premises |
| No automatic arbitrary ethical transfer from whole-source boundary preservation | KoruJokerBoundaryGenesis.whole_source_genesis_does_not_force_arbitrary_ethical_transfer |

The capstone is additive; fresh verification is required for its commit. The verified source statements above are unchanged.

## Meaning and limits

The broader Koru proposal is that things are particulars in a relational whole, with simultaneously applicable relationships that evolve through time; numerical projections are not the thing itself. Koru is not a unary numeric operator, not a replacement for ordinary equality, and not a temporal index. The order-theoretic lattice of predicates used for the greatest fixed point is not automatically the physical relation web. The formal binary predicate captures outgoing relational distinction; it does not assert all physical particulars are separated by a single relation. The modeled boundary is a forward transition stipulated in the source, not an observed cosmological event. Koru-sector safety means valid local rank, true orientation and intrinsic Koru existence; it does not mean all six X3 duties. No proof of physical universality, unique fixed point among all predicates, or global deployment is claimed. Existing X3 and physical correspondence obligations remain distinct.

## Replay

```sh
cd evidence/physical-bridges
lake build PhysicalBridges.KoruDiscussionCapstone
lake build
lake env lean PhysicalBridges/KoruDiscussionCapstone.lean
```

Pure modus ponens describes the composition layer, not the equality, arithmetic, and source transport arguments used to establish its implications.
