local root="__salvo-projectile-effects__.standalone."
local policy=require(root.."policy")
if policy.library_only() then return end
require(root.."research")
require(root.."resistances")
local kr=require(root.."krastorio")
if kr.realistic() then
    kr.recipe_donors()
elseif not policy.has_counterpart("ballistics") then
    require(root.."ballistics")
end
require(root.."presentation")
if not policy.has_counterpart("lighting") then require(root.."lighting") end
