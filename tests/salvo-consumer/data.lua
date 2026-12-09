-- Compare all vanilla ammo fields before/after explicit registration, including the example.
local before = table.deepcopy(data.raw.ammo)
local salvo = require("__salvo-projectile-effects__.lib.graphics")
local families = {"firearm","piercing","uranium","compound","corrosive","cryo","oxyfluoride","morphium","hexafluoride","arc","neutron"}
local function equal(a,b)
    if type(a) ~= type(b) then return false end
    if type(a) ~= "table" then return a == b end
    for k,v in pairs(a) do if not equal(v,b[k]) then return false end end
    for k in pairs(b) do if a[k] == nil then return false end end
    return true
end
for index,key in ipairs(families) do
    local standard = salvo.register(key)
    for _, kind in ipairs({"flight","tracer","residue","impact","muzzle","lingering","magazine_picture"}) do
        local single = salvo.register(key,{components={kind}})
        assert(equal(single[kind],standard[kind]),key.."/"..kind)
    end
    assert(standard.tracer and standard.flight and standard.impact)
    assert((standard.lingering ~= nil) == (index > 3))
    assert((standard.residue ~= nil) == (index > 2))
    local lean = salvo.register(key,{body_scale=0.5,effect_scale=0.6,impact_scale=0.75,
        flight_fidelity="lean",impact_fidelity="lean",lingering_fidelity="lean"})
    assert(not lean.residue and lean.impact.entity_name ~= standard.impact.entity_name)
    if standard.lingering then assert(#lean.lingering == 1 and #standard.lingering == 2) end
    if key=="compound" then
        for _, effect in ipairs(standard.lingering) do assert(data.raw.sticker[effect.sticker].single_particle) end
        for _, row in ipairs(data.raw.sticker[lean.lingering[1].sticker].update_effects) do
            local a=data.raw["trivial-smoke"][row.effect.smoke_name].animation
            assert(a.width==192 and a.height==192 and a.scale==0.625)
        end
    end
    local repeated = salvo.register(key)
    assert(equal(standard,repeated) and repeated ~= standard and repeated.flight.animation ~= standard.flight.animation)
    for _, fx in ipairs({standard,lean}) do
        assert(fx.impact.type=="create-entity" and fx.tracer.type=="create-explosion",key)
        data:extend{{type="projectile",name="salvo-test-"..key.."-"..fx.impact.entity_name,
            flags={"not-on-map"},acceleration=0,animation=fx.flight.animation,rotatable=true,smoke=fx.flight.smoke,
            action={type="direct",action_delivery={type="instant",target_effects={fx.impact}}}}}
    end
end
require("__salvo-projectile-effects__.examples.data")
assert(equal(before,data.raw.ammo),"vanilla ammunition changed")
log("SALVO_REGISTER_PASS families=11 tiers=2 components=7 vanilla_ammo_unchanged=true")
