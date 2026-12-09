# Qualification

The [1.0.1 Mod Portal ZIP](../../releases/salvo-projectile-effects_1.0.1.zip) has SHA-256 `55f318eb91fe55d78a3c971daef405cf1c2fa4877cc4299b10e97073c63be51e`. The native tests used `40e55e2f1c7e5fa44964430c3a1b5a66ad30ad168427d905f344664b87591924`. A comparison of all 260 archive entries found a single change to `changelog.txt` after testing.

[1.0.1 packaged acceptance](standalone-1.0.1.json) covers standalone gameplay, settings ownership, turret and overhaul compatibility, and the Informatron guide. The [night comparison](standalone-dusk.png) shows the same six projectiles with lighting disabled and enabled.

The [first-batch receipt](magazine-crafting-1.0.1.json) covers every exotic magazine in vanilla, Space Age, both Krastorios, Bob’s and Pyanodons. Both Krastorios also use their realistic-weapons donors in a separate run. Each saved result names the lab, science packs, assembler, surface and unlocked source for every magazine ingredient. To repeat a profile, run `python tests/check_magazine_progression.py --factorio PATH_TO_FACTORIO --output EXISTING_DIRECTORY --profile base`. For an overhaul, supply `--mods DIRECTORY_OF_MOD_ZIPS`. Use `--realistic` with `k2` or `spaced` to select rifle magazines.

The packaged acceptance receipt records another sixteen first batches across Space Exploration and Nullius. A separate Ultracube profile checks library-only startup and a consumer’s Cryo impact registration. See the [research table](../compatibility.md#space-exploration-and-nullius-magazine-research) for the overhaul unlocks.

## 1.0.0 library and artwork
The [extraction hashes](extraction-art-sha256.json) and [first ZIP inventory](extraction-package.json) record the 203 original sheets and magazine pictures. The separate `tests/salvo-consumer` mod exercises all eleven families and each component on base-only Factorio, including the documented example and independent Lean/Standard registrations. It is excluded from the retail archive.

| Evidence | Result on Factorio 2.1.25 |
|---|---|
| [Stationary impact capture](impact-contact.json) | All eleven families fired against a medium biter in Lean and Standard, with both projectile and instant delivery. The range sampled each burst at the contact point throughout playback and checked that traveling rounds expired on contact. |
| [1.0.0 portal upload ZIP](portal-release.json) | Factorio 2.1.25 created saves with base, the standalone packaged library, and its separate consumer. Base and standalone share prototype-list checksum 2955447631. The consumer exercised all eleven families and confirmed the vanilla ammo table stayed identical. |
| [1.0.0 ZIP inventory](package.json) | 213 gameplay PNGs plus the 144-pixel portal thumbnail, across 223 entries. The inventory records which sheets differ from the original extraction. Each ZIP member matches its installable source file. |
| [Exotic Ultra renders](exotic-ultra.json) | 162 exotic effect sheets have Ultra provenance across both gameplay fidelity settings. Five lingering reactions were rendered from their approved NeXus caches. The eight magazine pictures retain their original raster art. |
| [Base only](baseline.json), [SALVO installed](standalone.json), [separate consumer](consumer.json) | The complete vanilla ammo prototype table has the same digest in all three runs. |
| [ESIR magazine scenario](exotic-magazines-standard-ballistic.json) | 31 native checks passed for the assembled magazines, crafting components, and mod selection. |
| [Standard ballistic](bullet-visuals-standard-ballistic.json), [Lean instant](bullet-visuals-lean-instant.json) | 436 and 413 native assertions passed using the actual SALVO ZIP. The fixture compares real projectile behavior and instant delivery with the pre-presentation baseline. |
| [Existing ESIR save](save.json) | Loaded the existing core smoke save against the packaged dependency and advanced 60 ticks. |
| [Moving-target release](release-range.json) | Four graphical lanes completed. Snowflakes and puffs occupied the former target position in both modes. The [native comparison](../../media/release-range.png) shows the result. |
| [Offline ESIR fixture results](offline-esir.json) | 27 combinations of flight, impact, and lingering styles, 162 delivery and compatibility scenarios, and 72 scale and delivery scenarios. |
| [Managed extraction checks](managed-esir.json) | Ten profiles and 4,568 native assertions passed across two strict runs. An isolated checkout with identical source files completed the two Bullet Trails profiles. |
| [Compound contact discharge](compound-discharge.json) | Measures one attached plate against a single-sprite reference, the transparent margin around each of eleven spark volleys, and two complete cycles on a stationary host. The [Factorio capture](../../media/compound-waves.webp) shows the four-second effect on a moving biter in Lean and Standard. |
