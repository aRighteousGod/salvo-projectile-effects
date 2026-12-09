-- ESIR doctrine values. Concept credit: DataCpt.
local config = {}
config.allowed_values = {"needle-oath", "measured-volleys", "breach-doctrine", "tempered", "distant-thunder",
    "fortress-oath", "wildfire-doctrine", "crossfire", "saturation", "terminal-barrage"}
config.profiles = {
    ["needle-oath"] = {overtravel_tiles=0, scatter=0, magazine=1, shotgun_variation=1, terrain=false},
    ["measured-volleys"] = {overtravel_tiles=2, scatter=0.25, magazine=1, shotgun_variation=1, terrain=true},
    ["breach-doctrine"] = {overtravel_tiles=0, scatter=0.75, magazine=1.25, shotgun_variation=2, terrain=false},
    tempered = {overtravel_tiles=3, scatter=0.50, magazine=1, shotgun_variation=1.50, terrain=false},
    ["distant-thunder"] = {overtravel_tiles=8, scatter=0.35, magazine=1, shotgun_variation=1.50, terrain=false},
    ["fortress-oath"] = {overtravel_tiles=5, scatter=0.65, magazine=1.50, shotgun_variation=2, terrain=true},
    ["wildfire-doctrine"] = {overtravel_tiles=6, scatter=1, magazine=1.75, shotgun_variation=4, terrain=true},
    crossfire = {overtravel_tiles=8, scatter=1.25, magazine=1.50, shotgun_variation=3, terrain=false},
    saturation = {overtravel_tiles=11, scatter=1.50, magazine=2, shotgun_variation=3, terrain=true},
    ["terminal-barrage"] = {overtravel_tiles=16, scatter=2, magazine=3, shotgun_variation=4, terrain=false},
}

return config
