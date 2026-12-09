local c=require("case")
local crafting=c.progression and require("craft-range")
local function lane(surface,x,y,move,gun_name)
    local target=surface.create_entity{name="salvo-test-biter",position={x+12,y},force="enemy"}
    target.commandable.set_command{type=move and defines.command.go_to_location or defines.command.stop,
        destination={x+12,y+6},radius=0.2,distraction=defines.distraction.none}
    local gun=surface.create_entity{name=gun_name or "gun-turret",position={x,y},force="player",direction=defines.direction.east}
    gun.insert{name="salvo-compound-magazine",count=1}
    local stack=gun.get_inventory(defines.inventory.turret_ammo)[1]
    stack.drain_ammo(stack.ammo-1)
    return {target=target,gun=gun,y=y,physical=0,electric=0}
end
script.on_init(function()
    -- The crafting fixture starts after the native overhaul has initialized.
    if not c.old then
        local exposed = remote.interfaces["salvo-projectile-effects"]
        local guide = script.active_mods.informatron and not (c.disable or c.esir or c.disable_first or c.cube)
        assert((exposed ~= nil) == (not not guide), "Informatron ownership")
        if guide then
            local menu = remote.call("salvo-projectile-effects", "informatron_menu", {player_index=1})
            assert(type(menu) == "table" and next(menu) == nil)
            log("SALVO_GUIDE_MENU_PASS")
        end
    end
    if c.old then
        game.forces.player.technologies.battery.researched=true
        storage.was_old=true
    elseif c.stock then
        local s=game.surfaces[1]
        local box=s.create_entity{name="steel-chest",position={1,1},force="player"}
        local gun=s.create_entity{name="gun-turret",position={6,0},force="player"}
        box.insert{name="salvo-arc-magazine",count=4}
        box.insert{name="iron-plate",count=7}
        gun.insert{name="salvo-arc-magazine",count=1}
        storage.box,storage.gun=box,gun
    elseif c.combat or c.visual then
        local s=game.create_surface("salvo-workshop",{width=128,height=128,seed=97511,
            autoplace_settings={entity={treat_missing_as_default=false,settings={}},decorative={treat_missing_as_default=false,settings={}}}})
        s.request_to_generate_chunks({0,0},2)
        s.force_generate_chunk_requests()
        for _,e in pairs(s.find_entities_filtered{area={{-44,-45},{45,46}},type={"tree","simple-entity","cliff","resource","unit-spawner","turret"}}) do e.destroy() end
        local tiles={}
        for x=-44,44 do for y=-45,45 do tiles[#tiles+1]={name="concrete",position={x,y}} end end
        s.set_tiles(tiles)
        s.daytime=0.40
        s.freeze_daytime=true
        storage.surface=s
        if c.combat then
            local first,second
            if c.turrets then
                first="at-gatling-turret"
                second="gun-ammo-turret-rampant-arsenal"
            end
            storage.lanes={lane(s,-8,-19,false,first),lane(s,-8,21,not c.turrets,second)}
        end
    end
end)
script.on_event(defines.events.on_entity_damaged,function(e)
    for _,lane in ipairs(storage.lanes or {}) do
        if e.entity==lane.target then
            if e.damage_type.name=="physical" then
                if not c.turrets then assert(math.abs(e.original_damage_amount-11)<0.01,"compound direct physical damage") end
                lane.physical=lane.physical+1
            elseif e.damage_type.name=="electric" and e.original_damage_amount>2 then
                if not c.turrets then assert(math.abs(e.original_damage_amount-7)<0.01,"compound direct electric damage") end
                lane.electric=lane.electric+1
            end
        end
    end
end)
script.on_event(defines.events.on_tick,function(e)
    if crafting then crafting.tick(e.tick) end
    if c.upgrade and not storage.checked then
        assert(storage.was_old and game.forces.player.technologies.battery.researched)
        local force=game.forces.player
        local tech=force.technologies["salvo-compound-magazine"]
        assert(not tech.researched and not force.recipes[tech.name].enabled,"new research starts locked")
        tech.researched=true
        assert(force.recipes[tech.name].enabled,"own research unlocks the recipe")
        storage.checked=true
        log("SALVO_UPGRADE_PASS")
    elseif c.remove and not storage.checked then
        assert(not prototypes.item["salvo-arc-magazine"] and storage.box.get_item_count("iron-plate")==7)
        assert(storage.gun.get_inventory(defines.inventory.turret_ammo).is_empty())
        assert(#storage.box.get_inventory(defines.inventory.chest).get_contents()==1)
        storage.checked=true
        log("SALVO_STOCK_REMOVAL_PASS")
    elseif c.combat and storage.lanes and e.tick==125 then
        for _,lane in ipairs(storage.lanes) do
            assert(lane.physical==1 and lane.electric==1,lane.gun.name.." direct hits "..lane.physical.."/"..lane.electric.." ammo="..tostring(lane.gun.get_inventory(defines.inventory.turret_ammo)[1].valid_for_read).." target="..lane.target.health)
            local n=0
            for _,sticker in ipairs(lane.target.stickers or {}) do
                if sticker.name=="salvo-compound-magazine-status" then n=n+1 end
            end
            assert(n==1,"expected a single gameplay sticker, got "..n)
            assert(lane.gun.get_inventory(defines.inventory.turret_ammo).is_empty())
        end
        if not c.turrets then assert(math.abs(storage.lanes[2].target.position.y-storage.lanes[2].y)>0.3,"mobile target did not move") end
        log("SALVO_COMBAT_PASS "..storage.lanes[1].gun.name.." and "..storage.lanes[2].gun.name..": one round, two damage channels and one status each")
    elseif c.visual and game.connected_players[1] and not storage.photo then
        local s=storage.surface
        local viewer=game.connected_players[1]
        if not storage.started then
            if script.active_mods.informatron then
                local panel = viewer.gui.screen.add{type="flow",direction="vertical"}
                remote.call("salvo-projectile-effects", "informatron_page_content",
                    {page_name="salvo-projectile-effects",player_index=viewer.index,element=panel})
                assert(#panel.children==13 and panel.children[4].caption[2]=="[item=salvo-compound-magazine] ")
                panel.destroy()
                log("SALVO_GUIDE_CONTENT_PASS eight magazine rows and five paragraphs")
            end
            viewer.set_controller{type=defines.controllers.god}
            viewer.teleport({0,0},s)
            viewer.force.chart(s,{{-30,-30},{30,30}})
            storage.started=e.tick
        end
        local age=e.tick-storage.started
        if age==40 then
            for i,key in ipairs{"cryo","compound","morphium","arc","oxyfluoride","neutron"} do
                local y=(i-3.5)*2.5
                s.create_entity{name="salvo-ballistic-salvo-"..key.."-magazine-1-1-1",position={-4,y},source={-4,y},
                    target={20,y},force="player",speed=0.45,max_range=30}
            end
        elseif age==48 then
            game.take_screenshot{player=viewer,surface=s,position={0,0},zoom=1.7,resolution={960,840},
                show_gui=false,show_entity_info=false,force_render=true,path="salvo-dusk.png"}
            storage.photo=true
        end
    end
end)
