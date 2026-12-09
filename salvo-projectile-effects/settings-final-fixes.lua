local policy=require("__salvo-projectile-effects__.standalone.policy")
local marker=data.raw["bool-setting"][policy.marker]
local function unanimous(values,id,field)
    local names={}
    for name in pairs(values) do names[#names+1]=name end
    table.sort(names)
    assert(#names<=1,"SALVO: conflicting "..id.." "..field.." locks: "..table.concat(names,", "))
    return names[1]
end
for _,id in ipairs(policy.order) do
    local name="salvo-"..id
    local toggle=data.raw["bool-setting"][name]
    local selector=data.raw["string-setting"][name.."-preset"]
    local request=(marker.salvo_locks or {})[id]
    if mods[policy.esir] or marker.forced_value or policy.has_counterpart(id) then
        toggle.hidden,toggle.forced_value,selector.hidden=true,false,true
    elseif request then
        local preset=unanimous(request.preset,id,"preset")
        local enabled=unanimous(request.enabled,id,"toggle")
        selector.hidden,selector.default_value,selector.allowed_values=true,preset,{preset}
        if enabled then toggle.hidden,toggle.forced_value=true,enabled=="true" end
    end
end
marker.salvo_locks=nil
marker.salvo_finalized=true
