-- Public data-stage API. ESIR owns standalone suppression automatically.
local visuals=require("__salvo-projectile-effects__.lib.visuals")
local policy=require("__salvo-projectile-effects__.standalone.policy")
local function check_consumer()
    assert(policy.library_only(), "SALVO: call require(\"__salvo-projectile-effects__.lib.integration\").disable_standalone() in your mod's settings.lua before using the graphics API")
end
local api={}
function api.register(family,options)
    check_consumer()
    return visuals.register(family,options)
end
function api.definitions(family,options,names)
    check_consumer()
    return visuals.definitions(family,options,names)
end
return api
