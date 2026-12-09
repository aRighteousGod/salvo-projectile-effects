local c=require("case")
require("research-audit")
if c.audit_only then return end
local catalogue=require("__salvo-projectile-effects__.standalone.catalogue")
local kr=require("__salvo-projectile-effects__.standalone.krastorio")
local function one(t) return t.type and t or t[1] end
local function launch(ammo)
    return one(one(ammo.ammo_type.action).action_delivery)
end
local ballistic=data.raw.projectile["salvo-ballistic-salvo-arc-magazine-1-1-1"]
assert((ballistic~=nil)==(not c.kr_real),"flight ownership: expected "..tostring(c.kr_real).." actual realistic="..tostring(kr.realistic()).." ballistic="..tostring(ballistic~=nil))
local rifle=c.kr_real and data.raw.ammo[kr.magazines.firearm]
if rifle then
    assert(settings.startup["kr-realistic-weapons-auto-aim"].value==c.auto_aim)
    for _,id in pairs(kr.magazines) do assert(launch(data.raw.ammo[id]).projectile:find("^salvo%-flight%-")) end
    assert(launch(data.raw.ammo["kr-anti-materiel-rifle-magazine"]).projectile=="kr-anti-materiel-rifle-magazine-projectile")
end
for _,family in ipairs(catalogue) do
    local name="salvo-"..family.key.."-magazine"
    local a,r=assert(data.raw.ammo[name]),assert(data.raw.recipe[name])
    local spec=mods["space-age"] and family.space or family.base
    local anchor=spec[1]
    if mods.pycoalprocessing then
        local expected={compound="battery-mk01",arc="basic-electronics",morphium="advanced-circuit"}
        anchor=expected[family.key] or anchor
    end
    local tech=assert(data.raw.technology[anchor])
    assert(tech.enabled~=false and not tech.hidden and r.hidden~=true,name.." unavailable unlock "..spec[1])
    local hits=0
    local child=assert(data.raw.technology[name])
    assert(child.prerequisites[1]==tech.name)
    assert(child.enabled~=false and not child.hidden and child.effects[1].recipe==name)
    assert(child.unit and child.unit.count==10 and child.unit.time==10 and not child.research_trigger)
    for _,t in pairs(data.raw.technology) do
        if not t.hidden and t.enabled~=false then for _,e in ipairs(t.effects or {}) do if e.recipe==name then hits=hits+1 end end end
    end
    assert(hits==1,name.." missing/duplicate unlock")
    local exp=family.key=="neutron" and (rifle and kr.magazines.uranium or "uranium-rounds-magazine")
        or (rifle and kr.magazines.piercing or "piercing-rounds-magazine")
    local donor=assert(data.raw.ammo[exp])
    assert(not donor.hidden and r.ingredients[1].name==exp and r.ingredients[1].amount==5 and r.results[1].amount==5, name.." wrong or hidden input "..r.ingredients[1].name)
    local d=launch(a)
    if rifle then
        local ref=launch(rifle)
        assert(a.ammo_category==rifle.ammo_category and a.ammo_type.target_type==rifle.ammo_type.target_type,name.." aim")
        assert(d.starting_speed==ref.starting_speed and d.direction_deviation==ref.direction_deviation and d.max_range==ref.max_range)
        assert(data.raw.projectile[d.projectile].acceleration==data.raw.projectile[ref.projectile].acceleration)
    end
    local impacts=one(one(data.raw.projectile[d.projectile].action).action_delivery).target_effects
    local status,physical=0,0
    for _,effect in ipairs(impacts) do
        if effect.sticker==name.."-status" then status=status+1 end
        if effect.damage and effect.damage.type=="physical" then physical=physical+1 end
    end
    assert(status==1 and physical==1,name.." duplicated payload")
end
log("SALVO_OVERHAUL_PASS "..c.name.." eight visible unlocks, donors, contact and status")
