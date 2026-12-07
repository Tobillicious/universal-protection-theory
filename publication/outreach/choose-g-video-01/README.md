# Choose G — Video 01 production package

Draft for human review, 7 December 2026. All animations are source-rendered, silent explanatory graphics. Nothing is deployed or merged.

- SCRIPT.md: narration and edit cues.
- render.py: three silent 960x540 MP4 inserts using Pillow and FFmpeg.
- RESEARCH.md: precise formulas, counterexample and assumptions.
- Run: `python -m pip install Pillow`; install FFmpeg on PATH; `python render.py`. The clips are written alongside the source. DejaVu Sans is preferred; pass a local font path with FONT if necessary. Use `python render.py` from this directory.
- Generated MP4s are intentionally not committed as large binary objects. This PR contains the reproducible animation source.
- Film: camera horizontal, quiet room, natural light; record five short takes. Insert clip 1 at G/E, clip 2 at fixed point, clip 3 at braking. Add source link and captions.

Sources:
- Choose G: A Pure Modus Ponens Argument: https://doi.org/10.5281/zenodo.24648061
- [ExternalJointEffectRefinement](../../../evidence/physical-bridges/PhysicalBridges/ExternalJointEffectRefinement.lean)
- [IRWatchdogLatencyEffects](../../../evidence/physical-bridges/PhysicalBridges/IRWatchdogLatencyEffects.lean)
- [IR134RealHoldEffectRefinement](../../../evidence/physical-bridges/PhysicalBridges/IR134RealHoldEffectRefinement.lean)
- [IRInterSampleEnvelope](../../../evidence/physical-bridges/PhysicalBridges/IRInterSampleEnvelope.lean)

The clips are mathematical illustrations, not empirical tests. The stopping formula is established kinematics; this is an explanatory application, not a novelty claim. No new Lean replay, hardware calibration, or universal guarantee.
