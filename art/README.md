# Source artwork
The 203 original PNGs were transferred byte-for-byte from ESIR. The [import map](../docs/import-manifest.json) and [original hashes](../docs/verification/extraction-art-sha256.json) record the transfer. The [current artwork hashes](../docs/verification/art-sha256.json) cover the full shipping set. The [exotic render inventory](../docs/verification/exotic-ultra.json) records the quality and provenance of the eight exotic families. Installable sprites live under `salvo-projectile-effects/graphics/`.

This directory includes the NeXus [lingering shaders](lingering), [flight design catalogue](flight/option-d.json), and [impact design catalogue](impacts/catalogue.json) from the extraction. These are authoring references. The final frame and timing records used in game live in the installable library.

The ESIR workspace maintains the NeXus generators in `.codex/esir/asset-generators/bullet-visuals`, `bullet-impacts`, and `scripts/art/bullet-lingering`. Their shipping destinations are the sibling SALVO checkout. Review projects and native fixtures are development resources outside the installable mod.
