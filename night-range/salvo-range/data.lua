local salvo = require("__salvo-projectile-effects__.lib.graphics")
for _, family in ipairs{"cryo","hexafluoride","compound"} do
    for _, fidelity in ipairs{"lean","standard"} do
        salvo.register(family,{components={"lingering"},lingering_fidelity=fidelity})
    end
end
