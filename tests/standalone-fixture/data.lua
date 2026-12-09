local function snapshot(prototype)
    return table.deepcopy(prototype)
end
if require("case").combat then
    local target=table.deepcopy(data.raw.unit["medium-biter"])
    target.name,target.max_health,target.resistances="salvo-test-biter",1000,{}
    data:extend{target}
end
if require("case").resistance_fixture then
    local target=table.deepcopy(data.raw.unit["medium-biter"])
    target.name="salvo-test-resistances"
    data:extend{{type="damage-type",name="salvo-test-unused"}}
    if not data.raw["damage-type"].radiation then data:extend{{type="damage-type",name="radiation"}} end
    target.resistances={{type="physical",decrease=4,percent=11},{type="radiation",decrease=7,percent=-55},
        {type="fire",percent=100},{type="acid",decrease=2,percent=18},{type="salvo-hexafluoride",percent=37}}
    data:extend{target}
end
local key="salvo-standalone-test-snapshot"
-- Preserve incoming third-party and vanilla payloads for final-fixes comparisons.
data:extend{{type="mod-data",name=key,data={
    shells=snapshot(data.raw.ammo["shotgun-shell"].ammo_type),
    gun=snapshot(data.raw.ammo["firearm-magazine"].ammo_type),
    rail=mods["space-age"] and snapshot(data.raw.ammo["railgun-ammo"].ammo_type) or nil,
    tesla=mods["space-age"] and snapshot(data.raw.ammo["tesla-ammo"].ammo_type) or nil
}}}
