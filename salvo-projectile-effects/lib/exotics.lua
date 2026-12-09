local primary_period = {compound=240, corrosive=240, cryo=216, oxyfluoride=96,
    morphium=144, hexafluoride=252, arc=48, neutron=144}

-- Each row starts at the native simulation's handoff pose. The remaining motion
-- is baked around the launch position, so later target movement cannot pull it back.
local releases = {
    cryo = {period=72, starts={13,49,42}, lifetimes={59,59,59}},
    corrosive = {period=240, starts={1,63,123,183}, lifetimes={66,70,63,66}},
    oxyfluoride = {period=16, starts={1}, lifetimes={48}},
    hexafluoride = {period=252, starts={21,112,114,184}, lifetimes={46,50,48,55}},
    neutron = {period=144, starts={10,59,108}, lifetimes={35,37,33}},
    compound = {period=240, cell_size=192, starts={7,23,49,75,90,112,140,157,180,199,216},
        lifetimes={23,27,23,18,29,28,19,27,31,20,24}},
}

local families = {
    compound={duration=240, accent=102,
        tint={r = 0.32, g = 0.96, b = 1.0, a = 0.96}, light={intensity = 0.58, size = 18, color = {r = 0.34, g = 0.92, b = 1.0}},
        scale=0.72, animation_speed=0.46},
    corrosive={duration=300, accent=96,
        tint={r = 0.94, g = 1.0, b = 0.28, a = 0.96}, light={intensity = 0.5, size = 16, color = {r = 0.92, g = 1.0, b = 0.32}},
        scale=0.66, animation_speed=0.34},
    cryo={duration=300, accent=108,
        tint={r = 0.72, g = 0.9, b = 1.0, a = 0.94}, light={intensity = 0.4, size = 17, color = {r = 0.76, g = 0.92, b = 1.0}},
        scale=0.8, animation_speed=0.26},
    oxyfluoride={duration=240, accent=84,
        tint={r = 1.0, g = 0.82, b = 0.34, a = 0.98}, light={intensity = 0.9, size = 21, color = {r = 1.0, g = 0.9, b = 0.56}},
        scale=0.82, animation_speed=0.88},
    morphium={duration=420, accent=180,
        tint={r = 0.92, g = 0.22, b = 1.0, a = 0.94}, light={intensity = 0.38, size = 15, color = {r = 0.86, g = 0.28, b = 1.0}},
        scale=0.7, animation_speed=0.36},
    hexafluoride={duration=360, accent=120,
        tint={r = 0.22, g = 0.94, b = 0.72, a = 0.95}, light={intensity = 0.52, size = 17, color = {r = 0.34, g = 0.96, b = 0.8}},
        scale=0.7, animation_speed=0.5},
    arc={duration=150, accent=54,
        tint={r = 0.32, g = 0.42, b = 1.0, a = 0.98}, light={intensity = 0.84, size = 17, color = {r = 0.46, g = 0.34, b = 1.0}},
        scale=0.62, animation_speed=0.9},
    neutron={duration=360, accent=180,
        tint={r = 0.88, g = 0.95, b = 1.0, a = 0.9}, light={intensity = 0.62, size = 18, color = {r = 0.72, g = 0.86, b = 1.0}},
        scale=0.68, animation_speed=0.42},
}
return {families=families, primary_period=primary_period, releases=releases}
