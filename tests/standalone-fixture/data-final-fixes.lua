local c=require("case")
if c.old then return end
local prior=data.raw["mod-data"]["salvo-standalone-test-snapshot"].data
local function same(a,b)
    if type(a)~="table" or type(b)~="table" then return a==b end
    for k,v in pairs(a) do if not same(v,b[k]) then return false end end
    for k in pairs(b) do if a[k]==nil then return false end end
    return true
end
local function each(v) return v and (v.type and {v} or v) or {} end
local function delivery(ammo)
    return each(each(ammo.ammo_type.action)[1].action_delivery)[1]
end
local gun=data.raw.ammo["firearm-magazine"]
if c.cube then
    for _,f in ipairs(require("__salvo-projectile-effects__.standalone.catalogue")) do
        local n="salvo-"..f.key.."-magazine"
        assert(not data.raw.ammo[n] and not data.raw.technology[n] and not data.raw.recipe[n])
    end
    assert(not data.raw["damage-type"]["salvo-cold"] and not data.raw.projectile["salvo-ballistic-firearm-magazine-1-1-1"])
    local fx=require("__salvo-projectile-effects__.lib.graphics").register("cryo",{components={"impact"}})
    assert(data.raw.explosion[fx.impact.entity_name])
elseif c.progression then
    -- Crafting and final engine access are checked independently at runtime.
    assert(data.raw.ammo["salvo-neutron-magazine"])
elseif c.overhaul then
    require("overhaul-checks")
elseif c.real_owner then
    local dm=mods["distant-misfires-2_1-fork"]
    assert((data.raw.projectile["salvo-ballistic-firearm-magazine-1-1-1"]==nil)==(dm~=nil))
    for _,f in ipairs(require("__salvo-projectile-effects__.standalone.catalogue")) do
        local n="salvo-"..f.key.."-magazine"
        local valid=0
        for _,act in ipairs(each(data.raw.ammo[n].ammo_type.action)) do
            for _,d in ipairs(each(act.action_delivery)) do
                if d.type=="projectile" then
                    local p=assert(data.raw.projectile[d.projectile])
                    assert(d.projectile:find(dm and "^salvo%-flight%-" or "^salvo%-ballistic%-"),d.projectile)
                    local stickers=0
                    for _,a in ipairs(each(p.action)) do
                        for _,hit in ipairs(each(a.action_delivery)) do
                            for _,effect in ipairs(each(hit.target_effects)) do
                                if effect.sticker==n.."-status" then stickers=stickers+1 end
                            end
                        end
                    end
                    assert(stickers==1)
                    valid=valid+1
                end
            end
        end
        assert(valid==1,n.." expected one flying payload")
    end
elseif c.disable or c.disable_first or c.esir then
    assert(not data.raw.ammo["salvo-cryo-magazine"] and not data.raw.recipe["salvo-arc-magazine"])
    assert(not data.raw.projectile["salvo-ballistic-firearm-magazine-1-1-1"])
    assert(not data.raw.explosion["salvo-light-fire-sticker"])
    for _,key in ipairs{"cold","radiological","morphium","oxyfluoride","hexafluoride"} do
        assert(not data.raw["damage-type"]["salvo-"..key])
    end
    if not c.esir then assert(same(prior.gun,gun.ammo_type)) end
else
    local b_on=c.ballistics_on~=false and c.counterpart~="ballistics"
    if c.manual then b_on=settings.startup["salvo-ballistics"].value end
    local light_on=c.lighting_on~=false and c.counterpart~="lighting"
    local preset=require("__salvo-projectile-effects__.standalone.ballistics-presets").profiles[c.ballistics or "tempered"]
    local rad=require("__salvo-projectile-effects__.standalone.lighting-presets").profiles[c.lighting or "tempered"]
    if c.manual then
        assert(settings.startup["salvo-ballistics-preset"].value==(c.ballistics or "saturation"))
        assert(b_on==(c.ballistics_on==true))
    end
    local roots={"firearm-magazine","piercing-rounds-magazine","uranium-rounds-magazine"}
    for _,f in ipairs(require("__salvo-projectile-effects__.standalone.catalogue")) do
        local n="salvo-"..f.key.."-magazine"
        roots[#roots+1]=n
        local recipe=assert(data.raw.recipe[n])
        local spec=(mods["space-age"] and f.space) or f.base
        local found=0
        local research=assert(data.raw.technology[n])
        assert(research.prerequisites[1]==spec[1])
        for _,t in pairs(data.raw.technology) do for _,e in ipairs(t.effects or {}) do if e.recipe==n then found=found+1 end end end
        assert(#research.effects==1 and research.effects[1].recipe==n and research.unit and not research.research_trigger)
        assert(found==1 and recipe.energy_required==10 and recipe.results[1].amount==5)
        assert(recipe.ingredients[1].amount==5 and #recipe.ingredients==#spec)
        for i=2,#spec do assert(recipe.ingredients[i].name==spec[i][1] and recipe.ingredients[i].amount==spec[i][2]) end
        local sticker=data.raw.sticker[n.."-status"]
        assert(sticker.damage_per_tick.amount==f.dot[2]/240 and sticker.target_movement_modifier==(1+f.move)/2)
        assert(data.raw.sticker["salvo-"..f.key.."-accent"].damage_per_tick==nil)
    end
    for _,n in ipairs(roots) do
        local a=data.raw.ammo[n]
        local d=delivery(a)
        local capacity=settings.startup["catr-ammo-magazine-size-multiplier"]
        if not c.turrets or n:find("^salvo%-") then
            assert(a.magazine_size==math.ceil(10*(capacity and capacity.value or 1)*(b_on and preset.magazine or 1)),n.." magazine")
        end
        assert((d.type=="projectile")==b_on,n.." delivery")
        local hits
        if b_on then
            local p=assert(data.raw.projectile[d.projectile])
            assert(p.animation and p.rotatable and p.hit_at_collision_position)
            assert(d.starting_speed==1 and d.direction_deviation==0.16*preset.scatter)
            assert(d.max_range*(1+d.range_deviation/2)>=30)
            assert((p.light~=nil)==(light_on and rad.projectile>0),n.." lighting")
            if p.light then assert(math.abs(p.light.size-5*rad.projectile)<0.000001) end
            hits=each(each(p.action)[1].action_delivery)[1].target_effects
        else hits=d.target_effects end
        local bursts,tracers,damage,gameplay=0,0,0,0
        for _,h in ipairs(each(hits)) do
            if h.entity_name then
                assert(not h.entity_name:find("bullet%-beam%-"))
                if h.entity_name:find("%-impact%-standard") then bursts=bursts+1 end
                if h.entity_name:find("%-tracer") then tracers=tracers+1 end
            end
            if h.type=="damage" then damage=damage+1 end
            if h.sticker and data.raw.sticker[h.sticker].damage_per_tick then gameplay=gameplay+1 end
        end
        assert(bursts==1 and tracers==(b_on and 0 or 1) and damage>0,n.." effects")
        if n:find("^salvo") then assert(gameplay==1) end
    end
    local shell=each(data.raw.ammo["shotgun-shell"].ammo_type.action)[1]
    assert(shell.repeat_count==each(prior.shells.action)[1].repeat_count)
    if prior.rail then assert(same(prior.rail,data.raw.ammo["railgun-ammo"].ammo_type)) end
    if prior.tesla then assert(same(prior.tesla,data.raw.ammo["tesla-ammo"].ammo_type)) end
end
if c.enemies or c.resistance_fixture then require("resistance-checks") end
if c.turrets then require("turret-checks") end
log("SALVO_PROTOTYPES_PASS "..c.name)
