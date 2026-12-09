# SALVO (Small Arms Library of Visual Ordnance)

## Playing with SALVO

Standalone SALVO equips the three conventional bullet magazines and adds eight exotic magazines. Each ten-second batch upgrades five piercing magazines into five exotic magazines. Neutron uses five uranium magazines. Research each magazine in a lab for ten cycles of ten seconds. It takes the science packs from its main research branch. If the parent is a planetary or production milestone, SALVO uses the nearest lab research already completed on that branch. The table lists the main branch and payload ingredients. Independent donor, payload and assembler research also appears as a prerequisite where needed.

| Family | Base game | Space Age |
|---|---|---|
| Compound | Battery · 2 batteries, 1 explosive | Same on Nauvis |
| Corrosive | Sulfur processing · 5 sulfur, 20 sulfuric acid | Same on Nauvis |
| Oxyfluoride | Military 3 · 3 explosives, 10 light oil | Tungsten carbide · 2 tungsten carbide, 3 explosives |
| Arc | Laser · 4 batteries, 1 advanced circuit | Electromagnetic plant · 1 supercapacitor, 1 holmium plate |
| Morphium | Processing unit · 1 processing unit, 2 plastic bars | Bioflux · 2 bioflux, 1 advanced circuit |
| Cryo | Military 4 · 2 batteries, 20 water | Cryogenic plant · 10 cold fluoroketone, 1 lithium plate |
| Hexafluoride | Uranium processing · 1 uranium-238, 20 sulfuric acid | Cryogenic plant · 1 uranium-238, 10 fluorine |
| Neutron | Uranium ammo · 1 uranium-235, 1 processing unit | Quantum processor · 1 quantum processor, 1 uranium-235 |

Ballistic Divergence and Pyric Radiance each start enabled on Tempered. Switching off ballistics restores instant delivery for SALVO magazines in an otherwise unmodified game. A Distant Misfires or Fire Lights counterpart owns its respective system when installed. ESIR always takes ownership of both systems and ammunition.

**Save compatibility:** switching to library-only mode removes SALVO's standalone magazines, including existing inventory and turret stacks. Library effects explicitly registered by consumers keep their existing prototype names.

### Krastorio 2 and Spaced Out

With Krastorio's **Realistic weapons** on, its rifle system owns projectile travel. SALVO's exotic rounds use the rifle's actual launch speed, spread, range, collision and auto-aim choice. They fit rifle-fed turrets, keep their own hit and status, and craft from the corresponding rifle magazines. Krastorio retains its pistol and anti-materiel ammunition. SALVO's ballistic preset takes effect again when realistic weapons are off. Lighting is independent.

### Research in other overhauls

Krastorio 2, Spaced Out and Bob's keep each magazine's original research branch. Independent branches for the donor magazine or payload join it where needed. For example, Compound also needs Explosives, and Spaced Out Neutron joins Quantum processor and Uranium ammo. The full Pyanodons suite replaces the original Battery, Laser and Processing unit branches: Compound uses `battery-mk01`, Arc uses `basic-electronics`, and Morphium uses `advanced-circuit`. Py supplies its native battery and isotope substitutions.

Space Exploration keeps the base recipes. The research follows the overhaul’s final science packs. Corrosive requires Automation 2 for a fluid-capable assembler, and Arc requires Battery alongside Laser and Military 2. Cryo uses the same science packs as Military 4. Neutron follows Uranium ammo into space science.

In Nullius, five Magazine 1 rounds become five exotics in ten seconds. Neutron takes five Magazine 2 rounds instead. Compound, Corrosive and Cryo branch from Demolitions 1. Arc also needs Electronics 2. Oxyfluoride follows Hydrocarbon combustion 3, Morphium follows Electronics 3, Hexafluoride follows Uranium processing, and Neutron follows Wildlife management 1. Small assemblers handle solid recipes. Medium assemblers handle the recipes with a fluid input.

Ultracube automatically selects library-only mode. Its peaceful progression stays intact, and other mods can still register SALVO effects through the Lua API.

### Damage and enemy packs

Each exotic hit has a physical component and one or more payloads. Compound and Arc use electric damage. Corrosive uses acid. Five other damage types belong to standalone SALVO. The table lists the resistance names SALVO looks for, in priority order, on each entity and wearable armor. It copies both the flat reduction and percentage, including negative values. An explicit SALVO resistance takes priority. A target with no matching resistance receives the normal payload.

| SALVO damage | Matching resistance IDs |
|---|---|
| Cold | `cold`, `ice`, `frost`, `freezing` |
| Radiological | `kr-radioactive`, `radiation`, `radioactive`, `radiological` |
| Morphium | `morphium`, `toxic`, `poison` |
| Oxyfluoride burn | `fire` |
| Hexafluoride etching | `acid` |

Cold, Explosive, Toxic and Armoured Biters, their supported Armoured fork, Electric Flying Enemies and Arachnids load before this pass. Other packs with matching resistances participate automatically when their prototypes are present. Foreign ammunition keeps its own damage types. Space Age creatures use the same rules.

With Informatron installed, open the **SALVO field guide** for a turret-loading example, all eight lingering payloads and a short guide to reading a creature’s armor. Library-only saves leave this entry to the consuming mod.

## Using the graphics library

Add `salvo-projectile-effects >= 1.0.1` to your dependencies. In your mod's `settings.lua` declare library-only mode so Factorio can hide the standalone controls before it loads the prototypes.

```lua
require("__salvo-projectile-effects__.lib.integration").disable_standalone()
```

In the data stage, load `require("__salvo-projectile-effects__.lib.graphics")` and call `register(family, options)`. Registration returns fresh values. Multiple consumers can request different sizes or tiers. See the [settings example](examples/settings.lua) and [data example](examples/data.lua).

## Configuring standalone presets

A mod that configures standalone SALVO can call the following from `settings.lua` or `settings-updates.lua`. A chosen preset hides its dropdown. Supplying a boolean `enabled` also forces and hides the module's enable toggle.

```lua
local salvo = require("__salvo-projectile-effects__.lib.integration")
salvo.lock_preset("ballistics", "terminal-barrage")
salvo.lock_preset("lighting", "night-liturgy", {enabled = true})
```

Both calls return true when accepted. ESIR returns `false, "esir-active"` for either interface. A disabled standalone or matching counterpart also declines a lock. Library-only mode takes precedence over every lock. Identical requests combine; incompatible active requests report the module, control and conflicting values at startup.

| Module | Preset IDs |
|---|---|
| ballistics | needle-oath, measured-volleys, breach-doctrine, tempered, distant-thunder, fortress-oath, wildfire-doctrine, crossfire, saturation, terminal-barrage |
| lighting | ember, veiled, furnace-vigil, iron-benediction, signal-threads, tempered, night-liturgy, siege-hymn, cataclysm, apotheosis |

## Visual components

| Family IDs | Flight, tracer, impact | Standard flight residue | Muzzle, lingering reaction, magazine picture | Detached material |
|---|---|---|---|---|
| firearm, piercing | Yes | — | — | — |
| uranium | Yes | Yes | — | — |
| arc, morphium | Yes | Yes | Yes | — |
| compound, corrosive, cryo, hexafluoride, neutron, oxyfluoride | Yes | Yes | Yes | Yes |

Omit `components` to get the full family. Select a list to register individual pieces. Unauthored components return nil. Illustrations of actual integration are in [examples/data.lua](examples/data.lua).

| Component | Returned value and use |
|---|---|
| flight | Assign `fx.flight.animation` and `rotatable` to a projectile. Append any `fx.flight.smoke` entries to existing smoke. |
| tracer | Add `fx.tracer` to an instant delivery for a straight tracer. |
| residue | `fx.residue` is the same native smoke emitter included with Standard flight. Add it once. |
| impact | Insert `fx.impact` into contact effects for one burst. |
| lingering | Append each trigger in `fx.lingering` to effects on the victim. Stickers are visual only. |
| muzzle | Insert `fx.muzzle` into the source effects of a shot. |
| magazine_picture | Use `fx.magazine_picture` as the ammo item's ground picture. |

`flight_fidelity`, `impact_fidelity` and `lingering_fidelity` each accept `"lean"` or `"standard"` (default). Lean flight omits residue, Lean impact selects the shorter burst, and Lean lingering omits the attached accent. Both lingering tiers keep the full primary and its scheduled world releases.

`body_scale`, `effect_scale` and `impact_scale` accept finite positive numbers and default to 1 (authored size). The first two size the projectile body and its flight effects independently. Your mod owns speed, targeting, sound, damage, and slowing.

For a save-compatible integration, `definitions(family, options, names)` returns the same visual handles and a list of fresh, unregistered prototypes. Optional name overrides are `tracer`, `residue`, `impact`, `muzzle`, `primary`, `accent`, and `release_prefix` (followed by a 1-based slot). Copy visual fields onto an existing status sticker to keep its ID and gameplay payload. Never attach both that sticker and the library's equivalent primary.

Original art by the ESIR project. Muzzle flashes refer to the installed base game. Distributed under GPL-3.0-or-later.
