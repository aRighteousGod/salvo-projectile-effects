local mod = assert(arg[1])
function table.deepcopy(value)
    if type(value) ~= "table" then return value end
    local copy = {}
    for k,v in pairs(value) do copy[k] = table.deepcopy(v) end
    return copy
end
local flight = dofile(mod .. "/lib/flight.lua")
for _, family in ipairs(dofile(mod .. "/lib/bullet-visual-assets.lua")) do
    local animation = flight.animation(family, "flight", {body_scale=0.75, effect_scale=1})
    for _, layer in ipairs(animation.layers) do
        print(table.concat({family.key, layer.filename:match("[^/]+$"), layer.width,
            layer.height, layer.line_length, layer.frame_count, layer.scale,
            layer.shift and layer.shift[1] or 0, layer.shift and layer.shift[2] or 0}, "\t"))
    end
end
