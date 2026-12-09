# SALVO — Small Arms Library of Visual Ordnance

Add `salvo-projectile-effects >= 1.0.0` to your dependencies. In your data stage, load `require("__salvo-projectile-effects__.lib.graphics")` and call `register(family, options)`. Loading the library alone leaves game prototypes untouched. Registration returns fresh values, and multiple consumers can request different sizes or tiers.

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
