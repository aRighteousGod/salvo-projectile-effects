-- SALVO data-stage API. Only register() adds prototypes to data.raw.
local root = "__salvo-projectile-effects__"
local flight = require(root..".lib.flight")
local exotics = require(root..".lib.exotics")
local families, impacts = {}, {}
for _, family in ipairs(require(root..".lib.bullet-visual-assets")) do families[family.key] = family end
for _, family in ipairs(require(root..".lib.bullet-impact-assets")) do impacts[family.key] = family.tiers end

local M = {}
local components = {"flight","tracer","residue","impact","lingering","muzzle","magazine_picture"}
local known = {}
for _, key in ipairs(components) do known[key] = true end

local function size(value)
    if value == nil then return 1 end
    assert(type(value) == "number" and value > 0 and value < math.huge, "SALVO expects a finite, positive scale")
    return value
end

local function tier(value)
    assert(value == nil or value == "lean" or value == "standard", "SALVO fidelity must be lean or standard")
    return value or "standard"
end

local function scaled_name(value)
    if value == 1 then return "" end
    return "-"..string.format("%.17g",value):gsub("%.","p")
end

local function sticker_animation(sheet, frames, cell_size)
    return {filename=root.."/graphics/bullet-lingering/"..sheet..".png", width=cell_size or 128, height=cell_size or 128,
        line_length=12, scale=0.625, shift={0,-0.18}, frame_count=frames, animation_speed=1}
end

local function lingering(key, preset, names, prototypes)
    local spec = exotics.families[key]
    local prefix = "salvo-"..key.."-"
    -- A solid contact plate has one attachment point regardless of the host's sticker box.
    local single_particle = key == "compound" or nil
    local primary = {type="sticker",name=names.primary or prefix.."sticker",flags={"not-on-map"},
        single_particle=single_particle,
        duration_in_ticks=spec.duration,animation=sticker_animation(key.."-primary",exotics.primary_period[key])}
    local release = exotics.releases[key]
    if release then
        primary.update_effects = {}
        for slot, start in ipairs(release.starts) do
            local lifetime = release.lifetimes[slot]
            local name = (names.release_prefix or prefix.."release-")..slot
            prototypes[#prototypes+1] = {type="trivial-smoke",name=name,flags={"not-on-map"},
                animation=sticker_animation(key.."-release-"..slot,lifetime,release.cell_size),duration=lifetime,
                color={1,1,1,1},affected_by_wind=false,movement_slow_down_factor=0,show_when_smoke_off=true}
            primary.update_effects[slot] = {initial_time_cooldown=start,time_cooldown=release.period,
                effect={type="create-trivial-smoke",smoke_name=name,affects_target=false,only_when_visible=true,show_in_tooltip=false}}
        end
    end
    prototypes[#prototypes+1] = primary
    local effects = {{type="create-sticker",sticker=primary.name}}
    if preset == "standard" then
        local accent = {type="sticker",name=names.accent or prefix.."accent",flags={"not-on-map"},
            single_particle=single_particle,
            duration_in_ticks=spec.accent,animation=sticker_animation(key.."-accent",spec.accent)}
        prototypes[#prototypes+1] = accent
        effects[2] = {type="create-sticker",sticker=accent.name}
    end
    return effects
end

local function style_flash(node, spec)
    if node.filename or node.filenames or node.stripes then
        node.tint, node.scale, node.animation_speed = table.deepcopy(spec.tint), spec.scale, spec.animation_speed
    end
    for _, value in pairs(node) do
        if type(value) == "table" then style_flash(value,spec) end
    end
end

-- Build without registering. Consumers preserving save-stable helpers can supply their own names.
function M.definitions(key, options, names)
    local family = assert(families[key], "Unknown SALVO family: "..tostring(key))
    options, names = options or {}, names or {}
    local want = {}
    for _, part in ipairs(options.components or components) do
        assert(known[part], "Unknown SALVO component: "..tostring(part))
        want[part] = true
    end
    local visual = {body_scale=size(options.body_scale), effect_scale=size(options.effect_scale)}
    local impact_scale = size(options.impact_scale)
    local flight_tier, impact_tier, lingering_tier = tier(options.flight_fidelity), tier(options.impact_fidelity), tier(options.lingering_fidelity)
    local prefix = "salvo-"..key.."-"
    local fx, prototypes = {}, {}
    if want.flight then
        fx.flight = {animation=flight.flight(family,visual),rotatable=true}
    end
    if want.tracer then
        local name = names.tracer or prefix.."tracer"..scaled_name(visual.effect_scale)
        prototypes[#prototypes+1] = {type="explosion",name=name,flags={"not-on-map","placeable-off-grid"},hidden=true,
            beam=true,rotate=true,correct_rotation=true,height=1,animations=flight.animation(family,"tracer",visual)}
        fx.tracer = {type="create-explosion",entity_name=name,only_when_visible=true,show_in_tooltip=false,trigger_created_entity=false}
    end
    if (want.residue or want.flight) and family.residue and flight_tier == "standard" then
        local name = names.residue or prefix.."residue"..scaled_name(visual.effect_scale)
        prototypes[#prototypes+1] = {type="trivial-smoke",name=name,animation=flight.animation(family,"residue",visual),
            duration=12,fade_away_duration=10,color={1,1,1,1},start_scale=1,end_scale=1,spread_duration=0,
            affected_by_wind=false,movement_slow_down_factor=0,cyclic=false,show_when_smoke_off=false}
        fx.residue = {name=name,frequency=0.125,position={0,0},deviation={0,0},
            starting_vertical_speed=0,starting_frame=0,starting_frame_deviation=0}
        if fx.flight then fx.flight.smoke = {table.deepcopy(fx.residue)} end
    end
    if want.impact then
        local name = names.impact or prefix.."impact-"..impact_tier..scaled_name(impact_scale)
        local animations = table.deepcopy(impacts[key][impact_tier])
        for _, variant in ipairs(animations) do
            for _, layer in ipairs(variant.layers) do layer.scale = layer.scale * impact_scale end
        end
        prototypes[#prototypes+1] = {type="explosion",name=name,flags={"not-on-map"},animations=animations,
            scale_initial=1,scale_end=1,scale_increment_per_tick=0,scale_animation_speed=false}
        -- Keep the burst at contact even when the delivering projectile has velocity.
        fx.impact = {type="create-entity",entity_name=name,show_in_tooltip=false}
    end
    local exotic = exotics.families[key]
    if want.lingering and exotic then fx.lingering = lingering(key,lingering_tier,names,prototypes) end
    if want.muzzle and exotic then
        local flash = table.deepcopy(data.raw.explosion["explosion-gunshot"])
        flash.name, flash.flags, flash.subgroup, flash.order = names.muzzle or prefix.."muzzle", {"not-on-map"}, "explosions", "c-a-a"
        flash.light, flash.sound, flash.smoke, flash.smoke_count, flash.created_effect = table.deepcopy(exotic.light), nil, nil, 0, nil
        style_flash(flash.animations,exotic)
        prototypes[#prototypes+1] = flash
        fx.muzzle = {type="create-explosion",entity_name=flash.name}
    end
    if want.magazine_picture and exotic then
        fx.magazine_picture = {layers={{filename=root.."/graphics/items/exotic-magazines/"..key.."-ammo.png",size=64,mipmap_count=4,scale=0.5}}}
    end
    return fx, prototypes
end

function M.register(key, options)
    local fx, prototypes = M.definitions(key, options)
    for _, prototype in ipairs(prototypes) do
        if not (data.raw[prototype.type] and data.raw[prototype.type][prototype.name]) then data:extend{prototype} end
    end
    return fx
end

return M
