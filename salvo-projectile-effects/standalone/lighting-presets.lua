-- ESIR doctrine values. Concept credit: DataCpt.
local config = {}
config.allowed_values = {"ember", "veiled", "furnace-vigil", "iron-benediction", "signal-threads", "tempered",
    "night-liturgy", "siege-hymn", "cataclysm", "apotheosis"}
config.profiles = {
    ember = {fire=0.60, explosion=0.50, projectile=0, muzzle=0.50, impact=false, nuclear=0},
    veiled = {fire=0.75, explosion=0.65, projectile=0.40, muzzle=0.65, impact=false, nuclear=0},
    ["furnace-vigil"] = {fire=1.20, explosion=0.60, projectile=0, muzzle=0.60, impact=false, nuclear=0},
    ["iron-benediction"] = {fire=0.65, explosion=0.65, projectile=0.35, muzzle=1.30, impact=false, nuclear=0},
    ["signal-threads"] = {fire=0.75, explosion=0.65, projectile=1.35, muzzle=0.75, impact=false, nuclear=0},
    tempered = {fire=0.90, explosion=0.90, projectile=0.75, muzzle=0.90, impact=false, nuclear=0},
    ["night-liturgy"] = {fire=1.10, explosion=1.10, projectile=1, muzzle=1, impact=true, nuclear=0.25},
    ["siege-hymn"] = {fire=0.90, explosion=1.25, projectile=1.10, muzzle=1.30, impact=true, nuclear=0.25},
    cataclysm = {fire=1.35, explosion=1.45, projectile=1.25, muzzle=1.25, impact=true, nuclear=1},
    apotheosis = {fire=1.70, explosion=1.60, projectile=1.40, muzzle=1.40, impact=true, nuclear=1.25},
}

return config
