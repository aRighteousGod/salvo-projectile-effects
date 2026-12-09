-- Public settings-stage API. Call during settings.lua or settings-updates.lua.
-- Store requests on the common marker because individual mods cache require independently.
local policy=require("__salvo-projectile-effects__.standalone.policy")
local api={}
local function marker()
    local m=data and data.raw["bool-setting"] and data.raw["bool-setting"][policy.marker]
    assert(m and not m.salvo_finalized,"SALVO configuration requires settings.lua or settings-updates.lua")
    return m
end

function api.disable_standalone()
    if mods[policy.esir] then return false,"esir-active" end
    marker().forced_value=true
    return true
end

function api.lock_preset(id,preset,options)
    if mods[policy.esir] then return false,"esir-active" end
    local m=marker()
    if m.forced_value then return false,"library-only" end
    local module=assert(policy.modules[id],"SALVO: unknown module "..tostring(id))
    if policy.has_counterpart(id) then return false,"counterpart-active" end
    assert(module.profiles[preset],"SALVO: unknown "..id.." preset "..tostring(preset))
    assert(options==nil or type(options)=="table","SALVO: expected an options table")
    for key,value in pairs(options or {}) do
        assert(key=="enabled" and type(value)=="boolean","SALVO: expected {enabled=true} or {enabled=false}")
    end
    m.salvo_locks=m.salvo_locks or {}
    local request=m.salvo_locks[id] or {preset={},enabled={}}
    request.preset[preset]=true
    if options and options.enabled~=nil then request.enabled[tostring(options.enabled)]=true end
    m.salvo_locks[id]=request
    return true
end
return api
