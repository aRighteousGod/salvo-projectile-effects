-- Donor magazines, payloads and assemblers can sit on independent branches.
-- Keep each family's primary anchor and require only missing research.
local techs = data.raw.technology
local function needs(root, target, seen)
    if root == target then return true end
    if seen[root] then return false end
    seen[root] = true
    for _, parent in ipairs(techs[root].prerequisites or {}) do
        if techs[parent] and needs(parent, target, seen) then return true end
    end
    return false
end

-- On a native trigger branch, walk back to the nearest lab research. At equal
-- depth prefer the fuller pack set, then the technology name for a stable tie.
local function science_packs(anchor)
    local level, seen = {anchor}, {[anchor]=true}
    while #level>0 do
        table.sort(level)
        local next_level, best = {}, nil
        for _,name in ipairs(level) do
            local tech=techs[name]
            if tech then
                local packs=tech.unit and tech.unit.ingredients
                if not tech.hidden and tech.enabled~=false and packs and #packs>0
                    and (not best or #packs>#best) then best=packs end
                for _,parent in ipairs(tech.prerequisites or {}) do
                    if not seen[parent] then
                        seen[parent]=true
                        next_level[#next_level+1]=parent
                    end
                end
            end
        end
        if best then return table.deepcopy(best) end
        level=next_level
    end
    error("SALVO could not find lab research on the "..anchor.." branch")
end

local space = mods["space-age"]
local py = mods.pycoalprocessing
local replacements = {compound="battery-mk01", arc="basic-electronics", morphium="advanced-circuit"}
local function join_branches(family, node)
    local name = node.name
    if py and replacements[family.key] then
        local original=techs[family.base[1]]
        local anchor=techs[replacements[family.key]]
        if (not original or original.hidden or original.enabled==false) and anchor and not anchor.hidden and anchor.enabled~=false then
            node.prerequisites={anchor.name}
        end
    end
    local extra = {}
    if family.key == "compound" or family.key == "oxyfluoride" then extra[#extra+1] = "explosives" end
    if family.key == "oxyfluoride" and not (space or py or mods.bobrevamp) then extra[#extra+1] = "advanced-oil-processing" end
    if family.key == "arc" and not (space or py) then extra[#extra+1] = "advanced-circuit" end
    if family.key == "neutron" and py then extra[#extra+1] = "advanced-circuit" end
    if mods["space-exploration"] and (family.key=="arc" or family.key=="cryo") then extra[#extra+1]="battery" end
    if space and family.key=="hexafluoride" then extra[#extra+1]="uranium-processing" end
    if not py then
        for _, ingredient in ipairs(data.raw.recipe[name].ingredients) do
            if ingredient.type=="fluid" then
                extra[#extra+1]="automation-2"
                break
            end
        end
    end
    extra[#extra+1] = family.key == "neutron" and "uranium-ammo" or "military-2"
    for _, parent in ipairs(extra) do
        local candidate = techs[parent]
        if candidate and candidate.enabled ~= false and not candidate.hidden and not needs(name, parent, {})
            and not needs(parent, name, {}) then node.prerequisites[#node.prerequisites+1] = parent end
    end
end

for _, family in ipairs(require("__salvo-projectile-effects__.standalone.catalogue")) do
    local node=techs["salvo-"..family.key.."-magazine"]
    if not mods.nullius then join_branches(family,node) end
    node.research_trigger=nil
    node.unit={count=10,time=10,ingredients=science_packs(node.prerequisites[1])}
end
