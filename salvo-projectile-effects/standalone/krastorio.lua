-- K2 owns projectile motion and aiming when realistic weapons are active.
local kr = {
    magazines = {firearm="kr-rifle-magazine", piercing="kr-armor-piercing-rifle-magazine", uranium="kr-uranium-rifle-magazine"}
}

function kr.realistic()
    return (mods.Krastorio2 or mods["Krastorio2-spaced-out"])
        and settings.startup["kr-realistic-weapons"] and settings.startup["kr-realistic-weapons"].value
end

-- Borrow the published rifle launch, retaining the exotic's source and hit.
-- The presentation pass will apply that hit to its private projectile clone.
function kr.use_rifle(ammo)
    local original = ammo.ammo_type.action.action_delivery
    if not original or original.type ~= "instant" then return end
    local rifle = data.raw.ammo[kr.magazines.firearm]
    local kind = table.deepcopy(rifle.ammo_type)
    local launch = kind.action[1].action_delivery[1]
    launch.source_effects = original.source_effects
    ammo.ammo_type, ammo.ammo_category = kind, rifle.ammo_category
    return original.target_effects
end

function kr.recipe_donors()
    for _, family in ipairs(require("__salvo-projectile-effects__.standalone.catalogue")) do
        local recipe = data.raw.recipe["salvo-" .. family.key .. "-magazine"]
        for _, ingredient in ipairs(recipe.ingredients) do
            if ingredient.name == "uranium-rounds-magazine" then ingredient.name = kr.magazines.uranium
            elseif ingredient.name == "piercing-rounds-magazine" then ingredient.name = kr.magazines.piercing end
        end
    end
end

return kr
