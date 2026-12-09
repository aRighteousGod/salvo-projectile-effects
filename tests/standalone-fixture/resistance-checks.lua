local c=require("case")
local function indexed(prototype)
    local by_type={}
    for _,r in ipairs(prototype.resistances or {}) do
        assert(not by_type[r.type],prototype.name.." duplicate "..r.type)
        by_type[r.type]=r
    end
    return by_type
end
if c.resistance_fixture then
    local map=indexed(data.raw.unit["salvo-test-resistances"])
    assert(map["salvo-radiological"].decrease==7 and map["salvo-radiological"].percent==-55)
    assert(map["salvo-oxyfluoride"].percent==100 and map["salvo-hexafluoride"].percent==37)
    assert(map.physical.decrease==4 and not map["salvo-cold"])
end
if not c.enemies then return end
local counts={}
local aliases={["salvo-cold"]={"cold","ice","frost","freezing"},["salvo-oxyfluoride"]={"fire"},
    ["salvo-hexafluoride"]={"acid"},["salvo-morphium"]={"morphium","toxic","poison"}}
for _,kind in ipairs{"unit","unit-spawner","turret","spider-unit","armor"} do
    for name,p in pairs(data.raw[kind] or {}) do
        local map=indexed(p)
        for dest,sources in pairs(aliases) do
            for _,source in ipairs(sources) do
                if map[source] then
                    assert(map[dest] and map[dest].percent==map[source].percent and map[dest].decrease==map[source].decrease,name.." "..dest)
                    break
                end
            end
        end
        for _,tag in ipairs{"cold","explosive","toxic","armoured","arachnid","electric-unit","pentapod"} do
            if name:find(tag,1,true) then counts[tag]=(counts[tag] or 0)+1 end
        end
        if name:find("cold",1,true) and (map.cold or {}).percent==100 then counts.immune=true end
        if name:find("explosive",1,true) and (map.cold or {}).percent and map.cold.percent<0 then counts.weak=true end
    end
end
for _,tag in ipairs{"cold","explosive","toxic","armoured","arachnid","electric-unit","pentapod"} do assert(counts[tag],tag) end
assert(counts.weak and counts.immune,"cold immunity and explosive vulnerability")
log("SALVO_ENEMY_PASS "..serpent.line(counts))
