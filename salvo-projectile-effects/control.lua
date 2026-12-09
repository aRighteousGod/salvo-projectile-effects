-- Informatron discovers pages by enumerating remote interfaces at runtime.
-- Use the same resolved startup marker that gates the standalone prototypes.
local name = "salvo-projectile-effects"
if not script.active_mods.informatron or script.active_mods["exotic-space-industries-remembrance"]
    or settings.startup["salvo-library-only"].value then return end

local families = require("standalone.catalogue")
local function paragraph(parent, caption)
    local label = parent.add{type = "label", caption = caption}
    label.style.single_line = false
    label.style.horizontally_stretchable = true
end

remote.add_interface(name, {
    informatron_menu = function() return {} end,
    informatron_page_content = function(event)
        if event.page_name ~= name then return end
        local page = event.element
        if script.active_mods.nullius then
            paragraph(page,{name..".nullius-start",prototypes.item["nullius-magazine"].localised_name,
                prototypes.item["nullius-magazine-2"].localised_name})
        else
            paragraph(page, {name .. ".start"})
        end
        paragraph(page, {name .. ".tech-tip"})
        paragraph(page, {name .. ".read-armor"})
        for _, family in ipairs(families) do
            local item = "salvo-" .. family.key .. "-magazine"
            paragraph(page, {"", "[item=" .. item .. "] ", {"item-name." .. item}, " — ",
                {name .. ".after-hit", {"damage-type-name." .. family.dot[1]}}})
        end
        paragraph(page, {name .. ".example"})
        local weapons=settings.startup["kr-realistic-weapons"]
        if (script.active_mods.Krastorio2 or script.active_mods["Krastorio2-spaced-out"]) and weapons and weapons.value then
            paragraph(page,{name..".kr-switches"})
        elseif script.active_mods["distant-misfires-2_1-fork"] or script.active_mods["distant-misfires"]
            or script.active_mods["fire-lights-fork"] or script.active_mods["fire-lights"] then
            paragraph(page,{name..".shared-switches"})
        else
            paragraph(page, {name .. ".switches"})
        end
    end
})
