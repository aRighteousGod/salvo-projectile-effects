-- Compare specialist payloads across a pair of runs with identical external mods.
local c=require("case")
local function accepts(a,category)
    if a.ammo_category==category then return true end
    for _,value in ipairs(a.ammo_categories or {}) do if value==category then return true end end
    return false
end
local reach,count,shotguns=0,0,0
local turrets=data.raw["ammo-turret"]
for _,p in pairs(turrets) do
    local a=p.attack_parameters
    if accepts(a,"bullet") then reach=math.max(reach,a.range);count=count+1 end
    if accepts(a,"shotgun-shell") then shotguns=shotguns+1 end
end
assert(accepts(turrets["at-gatling-turret"].attack_parameters,"gatling"))
for _,n in ipairs{"at-gatling-turret","minigun-turret-hd","bob-sniper-turret-1","w93-hmg-turret","snouz_long_electric_gun_turret"} do
    assert(accepts(assert(turrets[n],n).attack_parameters,"bullet"),n)
end
local rampant=0
for name,p in pairs(turrets) do
    if name:find("rampant%-arsenal") and accepts(p.attack_parameters,"bullet") then rampant=rampant+1 end
end
assert(rampant>0 and shotguns>0)
for _,n in ipairs{"firearm-magazine","piercing-rounds-magazine","uranium-rounds-magazine"} do
    log("SALVO_CAPACITY "..n.." "..data.raw.ammo[n].magazine_size)
end
local records={}
for name,ammo in pairs(data.raw.ammo) do
    if ammo.ammo_category~="bullet" and ammo.ammo_category~="shotgun-shell" then
        records[#records+1]=serpent.line({name,ammo.ammo_type},{sortkeys=true,comment=false})
    end
end
table.sort(records)
local hash=0
for _,line in ipairs(records) do
    for i=1,#line do hash=(hash*31+line:byte(i))%2147483647 end
end
log("SALVO_SPECIALIST_DIGEST "..#records.." "..hash)
if not c.disable then
    local d=data.raw.ammo["salvo-arc-magazine"].ammo_type.action.action_delivery
    assert(d.max_range*(1-d.range_deviation/2)>=reach,"short of longest turret")
    log("SALVO_TURRETS_PASS bullet="..count.." shotgun="..shotguns.." rampant="..rampant.." longest="..reach)
end
