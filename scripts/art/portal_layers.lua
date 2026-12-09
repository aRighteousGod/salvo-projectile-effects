local mod = assert(arg[1])
local reactions = dofile(mod .. "/lib/exotics.lua").families
for _, family in ipairs(dofile(mod .. "/lib/bullet-impact-assets.lua")) do
    print(table.concat({"family", family.key, reactions[family.key] and reactions[family.key].duration or 0}, "\t"))
    for index, variant in ipairs(family.tiers.standard) do
        for _, layer in ipairs(variant.layers) do
            assert(layer.scale == 0.5 and layer.animation_speed == 1 and not layer.shift and not layer.tint)
            print(table.concat({"layer", family.key, index, layer.filename:match("[^/]+$"),
                layer.width, layer.height, layer.line_length, layer.frame_count}, "\t"))
        end
    end
end
