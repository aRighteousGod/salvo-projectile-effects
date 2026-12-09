-- Shared names and data-stage selection. A private startup boolean carries the
-- settings-stage declaration across Factorio's separate startup Lua states.
local root="__salvo-projectile-effects__.standalone."
local policy={marker="salvo-library-only", esir="exotic-space-industries-remembrance",
    order={"ballistics","lighting"}, modules={}}
for _,id in ipairs(policy.order) do
    policy.modules[id]=require(root..id.."-presets")
end
local counterparts = {
    ballistics = {"distant-misfires-2_1-fork", "distant-misfires"},
    lighting = {"fire-lights-fork", "fire-lights"}
}

function policy.has_counterpart(id)
    for _, name in ipairs(counterparts[id]) do
        if mods[name] then return true end
    end
    return false
end

function policy.library_only()
    return mods[policy.esir] ~= nil or settings.startup[policy.marker].value
end

function policy.selected(id)
    local name="salvo-"..id
    local preset=settings.startup[name.."-preset"].value
    local active=settings.startup[name].value and not policy.has_counterpart(id)
    return policy.modules[id].profiles[preset], active
end
return policy
