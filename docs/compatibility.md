# SALVO 1.0.1 compatibility

## Turrets and combat mods

The native combined profile includes 17 bullet turrets, two shotgun turrets and a maximum bullet acquisition range of 52 tiles. The Additional Turrets Gatling and Rampant Gun Turret Mk II each fired a Compound round against a biter. Both delivered the two impact damage channels and exactly one gameplay sticker. The 83 specialist ammunition definitions in this profile retained their original delivery payloads.

| Mod Portal release | Integration checked |
|---|---|
| [Rampant Arsenal (Fork) 1.2.0](https://mods.factorio.com/mod/RampantArsenalFork) | Rifle and upgraded gun turrets accept bullet magazines. Cannon, capsule and rocket ammunition retains its own delivery. |
| [Additional Turrets 0.1.62](https://mods.factorio.com/mod/Additional-Turret-revived) | The Gatling accepts both ordinary bullets and its own Gatling category. Both categories remain available. |
| [Minigun Turret HD 1.1.0](https://mods.factorio.com/mod/minigun-turret-HD) and [Focused Gun Turrets 1.0.9](https://mods.factorio.com/mod/snouz_long_electric_gun_turret) | Both bullet consumers enter the native range calculation. |
| [Modular Turrets 8.1.4](https://mods.factorio.com/mod/scattergun_turret) | Heavy machine guns, Gatlings and scatterguns retain their respective magazine and shell categories. |
| [Bob's Warfare 3.0.3](https://mods.factorio.com/mod/bobwarfare) | Includes upgraded gun turrets and sniper turrets. Native measurements use final prototype ranges. |
| [Ammo & Turret Tweaks 1.0.0](https://mods.factorio.com/mod/ammo-turret-tweaks) | Its range and capacity changes run before SALVO reads the firing range and applies its preset. |
| [Distant Misfires 2.1 fork](https://mods.factorio.com/mod/distant-misfires-2_1-fork) and [Fire Lights fork](https://mods.factorio.com/mod/fire-lights-fork) | Checked separately and together. Each owns its system. Exotic rounds retain one flying payload and one gameplay sticker. |
| [Bullet Trails](https://mods.factorio.com/mod/bullet-trails) | Tested with physical and instant delivery. SALVO replaces the overlapping tracer on its own families. |

## Technology trees and overhauls

Each of the eight exotic magazines has a separate lab technology. Each costs ten cycles of ten seconds. SALVO reads the main branch’s final science packs. When its parent is a native milestone, it uses the nearest prerequisite with a science cost. Independent branches for the donor magazine, payload or fluid-capable assembler join the main branch where required. The five-for-five recipes retain their costs.

The [first-batch receipt](verification/magazine-crafting-1.0.1.json) records every family in vanilla, Space Age, Krastorio 2, Krastorio 2 Spaced Out, the thirteen-mod Bob’s suite and the full Pyanodons suite. Both Krastorios ran with realistic weapons off and on. Each case starts on its own copy of a fresh save. Only the magazine’s ancestors are marked researched. A native lab consumes science packs to finish the magazine’s own technology, then a native assembler receives exactly one batch of ingredients. The receipt records the lab, science, direct prerequisites, ingredient routes, assembler, surface and five finished magazines. Inputs and energy are supplied by the fixture.

| Mod Portal release | Verified |
|---|---|
| [Krastorio 2 2.1.4](https://mods.factorio.com/mod/Krastorio2) | Realistic weapons off, on with manual aim, and on with auto-aim. In realistic mode all eight exotics follow the native rifle trajectory and aiming settings. The pistol and anti-materiel categories retain their existing ordnance. |
| [Krastorio 2 Spaced Out 2.0.19](https://mods.factorio.com/mod/Krastorio2-spaced-out) | The same three modes with Space Age. Planet technologies remain the anchors. Neutron requires both Quantum processor and Uranium ammo. |
| [Bob's Technology](https://mods.factorio.com/mod/bobtech), [Metals, Chemicals and Intermediates](https://mods.factorio.com/mod/bobplates) and [Warfare](https://mods.factorio.com/mod/bobwarfare) | Tested with thirteen Bob's packages including electronics, revamp and enemies. Arc joins Laser and Advanced circuit. The donor magazine branch joins the recipes that need it. |
| [Pyanodons](https://mods.factorio.com/mod/pyalternativeenergy) | Tested the full production suite including Alien Life, HighTech, Alternative Energy and Post-processing. Compound, Arc and Morphium follow the usable Py battery and electronics research. Native Py substitutions supply the battery and isotope inputs. |
| [Factorio+ 2.12.6](https://mods.factorio.com/mod/factorioplus) and [5dim Battlefield 2.1.2](https://mods.factorio.com/mod/5dim_battlefield) | Loaded separately. Checked eight visible family technologies, donor magazines, contact payloads and gameplay stickers. |

The enemy checks cover Cold, Explosive, Toxic and Armoured Biters, the separate Armoured compatibility fork, Electric Flying Enemies and Arachnids, alongside the Space Age enemies. A cold immunity and an explosive biter’s weakness to cold are both preserved. The custom-resistance fixture covers the radioactive aliases, flat reduction, negative percentages, immunity and explicit SALVO overrides.

### Space Exploration and Nullius magazine research

Each entry lists the direct prerequisites of a separate SALVO technology. Space Exploration keeps the base magazine recipes. Nullius uses five Magazine 1 rounds per batch, or five Magazine 2 rounds for Neutron. All eight yield five rounds in ten seconds.

| Magazine | [Space Exploration 0.7.64](https://mods.factorio.com/mod/space-exploration) | [Nullius 2.1.3](https://mods.factorio.com/mod/nullius) | Nullius payload ingredients |
|---|---|---|---|
| Compound | Battery, Explosives, Military 2 | Demolitions 1 | 2 × Battery 1, 1 × Explosive |
| Corrosive | Sulfur processing, Military 2, Automation 2 | Demolitions 1 | 5 sodium sulfate, 20 sulfuric acid |
| Oxyfluoride | Military 3, Explosives, Advanced oil processing, Automation 2 | Hydrocarbon combustion 3 | 3 × Explosive, 10 diesel |
| Arc | Laser, Battery, Military 2 | Electronics 2, Demolitions 1 | 4 × Battery 1, 1 × Processor 1 |
| Morphium | Processing unit, Military 2 | Electronics 3 | 1 × Processor 2, 2 plastic |
| Cryo | Military 4 | Demolitions 1 | 2 × Battery 1, 20 water |
| Hexafluoride | Uranium processing, Military 2 | Uranium processing | 1 uranium, 20 sulfuric acid |
| Neutron | Uranium ammo | Wildlife management 1 | 1 enriched uranium, 1 × Processor 2 |

The [packaged acceptance receipt](verification/standalone-1.0.1.json) records the eight batches in each overhaul. Space Exploration includes Postprocess 0.7.8. Cryo uses Military 4’s packs in a ground lab. Neutron uses a space science lab in Nauvis Orbit.

[Ultracube 0.8.3](https://mods.factorio.com/mod/Ultracube/faq) automatically selects library-only mode. The packaged test checks that standalone magazines, recipes, research and combat settings are suppressed, then requests a Cryo impact through the public API.

## Other candidates in the portal scan

[Schall Ammo Turrets](https://mods.factorio.com/mod/SchallAmmoTurrets) has relevant bullet-fed weapons but its listed release targets 2.0. [Freight Forwarding](https://mods.factorio.com/mod/FreightForwarding) and [Industrial Revolution 3](https://mods.factorio.com/mod/IndustrialRevolution3) list 1.1 releases. The turret test uses the active Rampant Arsenal fork above; the separate [Rampant Arsenal: Updated](https://mods.factorio.com/mod/rampant-arsenal-updated) listing is deprecated.
