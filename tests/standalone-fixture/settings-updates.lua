local c=require("case")
if c.old then return end
if c.kr_real~=nil then
    local real=data.raw["bool-setting"]["kr-realistic-weapons"]
    local aim=data.raw["bool-setting"]["kr-realistic-weapons-auto-aim"]
    real.hidden,real.forced_value=true,c.kr_real
    aim.hidden,aim.forced_value=true,c.auto_aim
end
local api=require("__salvo-projectile-effects__.lib.integration")
if c.disable_first then api.disable_standalone() end
for _,id in ipairs{"ballistics","lighting"} do
    if c[id] then
        local opts={enabled=c[id.."_on"]}
        local ok,reason=api.lock_preset(id,c[id],opts)
        if c.esir then assert(not ok and reason=="esir-active") end
        if c.cube then assert(not ok and reason=="library-only") end
        if c.counterpart==id or c.counterpart=="both" then assert(not ok and reason=="counterpart-active") end
        if c.disable_first then assert(not ok) end
        api.lock_preset(id,c[id],opts)
    end
end
if c.conflict then api.lock_preset("ballistics","needle-oath") end
if c.disable then api.disable_standalone() end
if c.esir then
    local ok,reason=api.disable_standalone()
    assert(not ok and reason=="esir-active")
    for _,name in ipairs{"ei-ballistic-divergence","ei-pyric-radiance"} do
        local toggle=assert(data.raw["bool-setting"][name])
        toggle.hidden,toggle.forced_value=true,false
    end
end
