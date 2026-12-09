-- List reachable input producers under the actual selected research tree.
-- Exclude recycling outputs and bulk intermediates consumed and returned unchanged.
local techs=data.raw.technology
local unlocked={}
for name,t in pairs(techs) do
    if not t.hidden and t.enabled~=false then
        for _,e in ipairs(t.effects or {}) do
            if e.type=="unlock-recipe" then
                unlocked[e.recipe]=unlocked[e.recipe] or {}
                unlocked[e.recipe][#unlocked[e.recipe]+1]=name
            end
        end
    end
end
local producers={}
for name,r in pairs(data.raw.recipe) do
    if not r.hidden and not name:find("recycling",1,true) and not name:find("barrel",1,true) then
        for _,result in ipairs(r.results or {}) do
            if not result.ignored_by_productivity and (not r.main_product or r.main_product=="" or r.main_product==result.name) then
                producers[result.name]=producers[result.name] or {}
                local candidates=unlocked[name] or {}
                if r.enabled~=false then producers[result.name]["<start>"]=true end
                for _,t in ipairs(candidates) do producers[result.name][t]=true end
            end
        end
    end
end
-- Offshore water and mined fluids use map resources instead of recipe unlocks.
producers.water=producers.water or {}
producers.water["<start>"]=true
local vent=data.raw.resource["fluorine-vent"]
if vent then
    for _,p in ipairs(vent.minable.results or {}) do
        if p.name=="fluorine" then
            producers.fluorine=producers.fluorine or {}
            for _,gate in ipairs(unlocked.pumpjack or {}) do producers.fluorine[gate]=true end
        end
    end
end
if mods.pycoalprocessing then
    for _,tech in ipairs{"battery","battery-mk01","sulfur-processing","explosives","military-2","military-3","military-4","laser","processing-unit","uranium-processing","uranium-ammo","basic-electronics","advanced-circuit","plastics","fluid-processing-machines-1","coal-processing-2","nuclear-power","uranium-mk01"} do
        local t=techs[tech]
        if t then log("SALVO_PY_TECH "..tech.." available="..tostring(t.enabled~=false and not t.hidden).." parents="..table.concat(t.prerequisites or {},",")) end
    end
    for name,r in pairs(data.raw.recipe) do
        if name:find("uranium") or name:find("yellowcake") then
            local products={}
            for _,p in ipairs(r.results or {}) do products[#products+1]=p.name end
            if table.concat(products,","):find("uranium%-23") or name=="uranium-rounds-magazine" then
                log("SALVO_PY_URANIUM "..name.." enabled="..tostring(r.enabled~=false).." hidden="..tostring(r.hidden).." products="..table.concat(products,",").." research="..table.concat(unlocked[name] or {},","))
            end
        end
    end
end
local function ancestors(name,out)
    if out[name] then return end
    out[name]=true
    for _,p in ipairs((techs[name] or {}).prerequisites or {}) do ancestors(p,out) end
end
for _,f in ipairs(require("__salvo-projectile-effects__.standalone.catalogue")) do
    local name="salvo-"..f.key.."-magazine"
    local node=techs[name]
    local available={["<start>"]=true}
    for _,p in ipairs(node.prerequisites or {}) do ancestors(p,available) end
    local fields={}
    for _,i in ipairs(data.raw.recipe[name].ingredients) do
        local options={}
        local reachable=false
        for tech in pairs(producers[i.name] or {}) do
            options[#options+1]=tech
            if available[tech] then reachable=true end
        end
        table.sort(options)
        fields[#fields+1]=i.name.."="..(reachable and "ok" or table.concat(options,","))
        if not require("case").audit_only and (mods.Krastorio2 or mods.bobtech or mods.pycoalprocessing) then
            assert(reachable,"unmet ingredient path "..f.key.." "..i.name.." candidates="..table.concat(options,","))
        end
    end
    log("SALVO_RESEARCH "..f.key.." parent="..table.concat(node.prerequisites or {},",").." "..table.concat(fields," "))
end
