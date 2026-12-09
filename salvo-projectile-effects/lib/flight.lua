local function animation(family, kind, visual)
    local layers = {}
    -- Effects draw first so the opaque body covers any overlap at its rear.
    local sources = {}
    for _, layer in ipairs(family[kind]) do sources[#sources+1]={sprite=layer, body=false} end
    if kind=="flight" then
        for _, layer in ipairs(family.body) do sources[#sources+1]={sprite=layer, body=true} end
    end
    for _, source in ipairs(sources) do
        local layer=source.sprite
        local sprite = table.deepcopy(layer)
        if source.body and sprite.frame_count~=family.flight[1].frame_count then
            -- Factorio requires all layers to cover the same animation cycle.
            sprite.repeat_count=family.flight[1].frame_count/sprite.frame_count
        end
        sprite.scale=(sprite.scale or 1)*(source.body and visual.body_scale or visual.effect_scale)
        sprite.priority="high"
        if kind=="flight" and not source.body and family.flight_body_anchor then
            -- Move the straight wake with the resized body's rear; its own size stays independent.
            sprite.shift={0,family.flight_body_anchor*(visual.body_scale-visual.effect_scale)}
        end
        if kind=="flight" or kind=="tracer" then
            -- Preserve the shared padded origin when core and wake rotate.
            sprite.flags={"no-crop"}
            sprite.rotate_shift=true
        end
        layers[#layers+1]=sprite
    end
    return {layers=layers}
end

local varied_flight = {arc=true, corrosive=true, cryo=true, hexafluoride=true,
    morphium=true, neutron=true, oxyfluoride=true}

local function flight_animation(family, visual)
    local flight=animation(family,"flight",visual)
    if varied_flight[family.key] then
        local variations={flight}
        for _, offset in ipairs{2,4} do
            local variant=table.deepcopy(flight)
            for _, layer in ipairs(variant.layers) do
                -- Rotate each sheet by the same number of ticks. The shorter body still loops six times.
                layer.frame_sequence={}
                for tick=0,layer.frame_count-1 do
                    layer.frame_sequence[tick+1]=(tick+offset)%layer.frame_count+1
                end
            end
            variations[#variations+1]=variant
        end
        return variations
    else
        return flight
    end
end
return {animation=animation, flight=flight_animation}
