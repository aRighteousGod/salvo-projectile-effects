# SALVO

[![SALVO projectile magazine](salvo-projectile-effects/thumbnail.png)](portal/images/thumbnail.png)
**Small Arms Library of Visual Ordnance** is a standalone Factorio 2.1 graphics library. The eleven small-arms families come from Exotic Space Industries: Remembrance. SALVO supplies visual playback. A consuming mod supplies its weapons and gameplay.

The [installable source and API guide](salvo-projectile-effects/README.md) and [consumer example](salvo-projectile-effects/examples/data.lua) sit alongside [art provenance](docs/import-manifest.json), [sprite hashes](docs/verification/art-sha256.json), and the [release ZIP](releases/salvo-projectile-effects_1.0.0.zip).

Run `python scripts/build_package.py` from this directory to build the release from the installable source. Only the mod directory enters the ZIP.

The [night range](night-range/README.md) shows Cryo, Hexafluoride and Compound in Lean and Standard. See the [native captures](media/README.md), [animated projectile, hit and sticker gallery](portal/gallery.md), [design contract](blueprints/projectile-library.md), and [art sources](art/README.md). Run `python scripts/art/verify_art.py` to check the shipping pixels against the current artwork manifest.
