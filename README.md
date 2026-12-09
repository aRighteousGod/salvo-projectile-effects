# SALVO

[![SALVO projectile magazine](salvo-projectile-effects/thumbnail.png)](portal/images/thumbnail.png)
**Small Arms Library of Visual Ordnance** brings eleven small-arms families to Factorio 2.1. Play with eight craftable special magazines, traveling rounds and combat lighting, or use the Lua graphics library in your own mod. ESIR automatically takes ownership when installed.

Download [SALVO 1.0.1](releases/salvo-projectile-effects_1.0.1.zip) or the [original 1.0.0 library](releases/salvo-projectile-effects_1.0.0.zip). The [installable source and API guide](salvo-projectile-effects/README.md), [consumer example](salvo-projectile-effects/examples/data.lua), [art provenance](docs/import-manifest.json) and [sprite hashes](docs/verification/art-sha256.json) are included in this repository.

The [compatibility report](docs/compatibility.md) lists magazine unlocks for Space Exploration and Nullius, Ultracube’s library-only behavior, and tests with Krastorio, Bob’s, Pyanodons, turret packs and enemy mods. The [native release receipt](docs/verification/standalone-1.0.1.json) records the tested profiles.

Run `python scripts/build_package.py` from this directory to build the release from the installable source. Only the mod directory enters the ZIP.

The [night range](night-range/README.md) shows Cryo, Hexafluoride and Compound in Lean and Standard. See the [native captures](media/README.md), [animated projectile, hit and sticker gallery](portal/gallery.md), [design contract](blueprints/projectile-library.md), and [art sources](art/README.md). Run `python scripts/art/verify_art.py` to check the shipping pixels against the current artwork manifest.
