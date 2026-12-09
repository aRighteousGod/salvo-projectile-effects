-- Each pair shares a camera offset. Capture the release after the host moves.
local lanes={{"cryo","lean",-6},{"cryo","standard",-2},{"hexafluoride","lean",2},{"hexafluoride","standard",6},
    {"compound","lean",-10},{"compound","standard",10}}
local function capture(surface, frame)
    for _, lane in ipairs(lanes) do
        game.take_screenshot{player=1,surface=surface,position={0,lane[3]-0.3},zoom=2,
            resolution={640,lane[1]=="compound" and 272 or 184},path="salvo-range/"..lane[1].."-"..lane[2].."-"..frame..".png",
            show_gui=false,show_entity_info=false,hide_health_bars=true,force_render=true}
    end
end
script.on_event(defines.events.on_player_created,function(event)
    local player=game.get_player(event.player_index)
    local surface=game.create_surface("salvo-range",{width=64,height=64,
        autoplace_settings={entity={treat_missing_as_default=false},decorative={treat_missing_as_default=false}}})
    surface.request_to_generate_chunks({0,0},1)
    surface.force_generate_chunk_requests()
    surface.always_day=true
    local tiles={}
    for x=-14,14 do for y=-14,14 do tiles[#tiles+1]={name="lab-dark-1",position={x,y}} end end
    surface.set_tiles(tiles)
    player.set_controller{type=defines.controllers.god}
    player.teleport({0,0},surface)
    player.force.chart(surface,{{-16,-16},{16,16}})
    storage.start=game.tick+30
    storage.units={}
end)
script.on_event(defines.events.on_tick,function(event)
    if not storage.start then return end
    local t=event.tick-storage.start
    if t<0 or t>270 then return end
    local surface=game.surfaces["salvo-range"]
    if t==0 then capture(surface,"empty") end
    if t==8 then
        for i,lane in ipairs(lanes) do
            local u=assert(surface.create_entity{name="medium-biter",position={-2,lane[3]},force="player"})
            u.commandable.set_command{type=defines.command.stop}
            u.destructible=false
            storage.units[i]=u
            local function attach(suffix)
                assert(surface.create_entity{name="salvo-"..lane[1]..suffix,position=u.position,target=u})
            end
            attach("-sticker")
            if lane[2]=="standard" then attach("-accent") end
        end
    end
    if t>=32 and t<=44 then
        for i,u in ipairs(storage.units) do
            assert(u.teleport({-2+4*(t-31)/13,lanes[i][3]}))
        end
    end
    if t==28 or t==46 or t==150 or t==250 then capture(surface,t) end
    if t==270 then helpers.write_file("salvo-range/done.txt","Six lanes finished") end
end)
