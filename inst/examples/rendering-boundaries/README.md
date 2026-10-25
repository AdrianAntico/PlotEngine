# Renderer integration boundaries

These focused browser witnesses preserve the original findings and corrected behavior rather than transferring historical acceptance to the late renderer contribution.

* Native visual-map detachment keeps the owner's mutation-isolation mechanism while preserving JavaScript functions. The original JSON clone removed formatter callbacks (`undefined`); the corrected plain-object/array copy preserves the function and actual `VALUE-3` invocation.
* Ordinary spatial updates keep immediate native coordinate readback equal to the supplied target. The original new default glided z=1 while metadata already identified targetz=5. Visual interpolation remains available through explicit `native=list(viVisualMotion="matched-vertices")`; the gallery example opts in. In that mode native model/callback coordinates can be transient paint and the private target field is not a qualified public scientific readback contract.

The original and corrected JSON observations and CLI scripts are retained here. The source uses existing renderer/data contracts; no new callback evaluator, data serialization grammar or analytical interpolation is introduced. This is scoped engineering evidence, not full 3D callback/accessibility/performance acceptance.
