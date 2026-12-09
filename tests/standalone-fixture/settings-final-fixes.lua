local c=require("case")
if c.old then return end
for _,id in ipairs{"ballistics","lighting"} do
    local selector=data.raw["string-setting"]["salvo-"..id.."-preset"]
    local toggle=data.raw["bool-setting"]["salvo-"..id]
    local suppressed=c.esir or c.cube or c.disable or c.disable_first or c.counterpart==id or (c.counterpart=="both")
    assert((selector.hidden==true)==(not not (suppressed or c[id])),id.." dropdown visibility")
    assert((toggle.hidden==true)==(not not (suppressed or c[id.."_on"]~=nil)),id.." toggle visibility")
    if suppressed then assert(toggle.forced_value==false) end
    if c[id] and not suppressed then
        assert(selector.default_value==c[id] and #selector.allowed_values==1)
        if c[id.."_on"]~=nil then assert(toggle.forced_value==c[id.."_on"]) end
    end
end
log("SALVO_UI_PASS "..c.name)
