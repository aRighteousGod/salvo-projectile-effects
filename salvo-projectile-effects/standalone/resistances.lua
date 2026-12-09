-- Use the host's own armor values, including weaknesses and immunities. The
-- first matching affinity wins. An explicit SALVO resistance always wins.
local affinities = {
    {"salvo-cold", "cold", "ice", "frost", "freezing"},
    {"salvo-radiological", "kr-radioactive", "radiation", "radioactive", "radiological"},
    {"salvo-morphium", "morphium", "toxic", "poison"},
    {"salvo-oxyfluoride", "fire"},
    {"salvo-hexafluoride", "acid"},
}

local function inherit(prototypes)
    for _, prototype in pairs(prototypes or {}) do
        local list = prototype.resistances
        if list then
            local existing = {}
            for _, entry in ipairs(list) do existing[entry.type] = entry end
            for _, affinity in ipairs(affinities) do
                local target = affinity[1]
                if not existing[target] then
                    for i = 2, #affinity do
                        local source = existing[affinity[i]]
                        if source then
                            local entry = table.deepcopy(source)
                            entry.type = target
                            list[#list + 1] = entry
                            existing[target] = entry
                            break
                        end
                    end
                end
            end
        end
    end
end

for kind in pairs(defines.prototypes.entity) do inherit(data.raw[kind]) end
inherit(data.raw.armor)
