-- Each family reloads the same new game. Research only ancestors and verify the
-- first batch in an unlocked native assembler with its unmodified recipe.
local fixture = {}
local case = require("case")
local force_name = "player"
local planets = {oxyfluoride="vulcanus",arc="fulgora",morphium="gleba",cryo="aquilo",hexafluoride="aquilo"}
local function crafting_surface()
    local planet = case.space and game.planets[planets[case.family] or "nauvis"]
    return planet and (planet.surface or planet.create_surface()) or game.surfaces[1]
end
local preferred = {
    ["light-oil"]="advanced-oil-processing", ["uranium-235"]="uranium-processing",
    ["uranium-238"]="uranium-processing", ["fluoroketone-cold"]="fluoroketone-cooling",
    ["cliff-explosives"]="nullius-improvised-explosive", ["u-238"]="split-yellowcake", ["u-235"]="split-yellowcake",
}

local function research_parents(technology, seen)
    for name, parent in pairs(technology.prerequisites) do
        if not seen[name] then
            seen[name] = true
            research_parents(parent, seen)
            parent.researched = true
        end
    end
end

local function available(recipe)
    return recipe and recipe.enabled and not recipe.prototype.hidden
end

local function produces(recipe, name)
    if not available(recipe) then return false end
    if recipe.name:find("recycling",1,true) or recipe.name:find("barrel",1,true)
        or recipe.name:find("unbox",1,true) or recipe.name:find("fuel-reprocessing",1,true) then return false end
    for _, input in ipairs(recipe.ingredients) do
        if input.name == name then return false end
    end
    for _, product in ipairs(recipe.products) do
        if product.name == name then return true end
    end
    return false
end

local function producer(force, name)
    for _, id in ipairs({preferred[name] or name, name}) do
        local recipe = force.recipes[id]
        if produces(recipe,name) then return recipe end
    end
    for _, recipe in pairs(force.recipes) do
        if produces(recipe,name) then return recipe end
    end
end

local function buildable(force, proto)
    if proto.hidden then return false end
    for _, item in ipairs(proto.items_to_place_this or {}) do
        if producer(force,item.name) then return true end
    end
    return false
end

local function ingredient_route(force, name)
    if name=="water" and available(force.recipes["offshore-pump"]) then return "offshore-pump" end
    if name=="fluorine" and prototypes.entity["fluorine-vent"] and available(force.recipes.pumpjack) then
        return "pumpjack/fluorine-vent"
    end
    local recipe = producer(force,name)
    assert(recipe,"no unlocked production route for "..name)
    return recipe.name
end

local function science_route(force, name)
    if name~="nullius-physics-pack" and name~="nullius-astronomy-pack" then
        return ingredient_route(force,name)
    end
    -- Nullius produces full boxes. Verify the original source as well as
    -- unpacking, so packing loose science back into a box cannot prove access.
    local suffix=name:sub(#"nullius-"+1)
    local box="nullius-box-"..suffix
    local unpack=force.recipes["nullius-unbox-"..suffix]
    assert(available(unpack) and unpack.ingredients[1].name==box and unpack.products[1].name==name)
    if name=="nullius-physics-pack" then
        assert(produces(force.recipes[name],box) and force.recipes[name].ingredients[1].name~=name)
    else
        assert(available(force.recipes["nullius-silo"]) and available(force.recipes["nullius-satellite"]))
        for _, product in ipairs(prototypes.item["nullius-satellite"].rocket_launch_products) do
            if product.name==box and product.amount>0 then return end
        end
        error("Nullius satellite must return astronomy science")
    end
end

local function laboratory(force, tech)
    for _, ingredient in ipairs(tech.research_unit_ingredients) do
        science_route(force,ingredient.name)
    end
    for name, lab in pairs(prototypes.get_entity_filtered{{filter="type",type="lab"}}) do
        local accepts = {}
        for _, pack in ipairs(lab.lab_inputs) do accepts[pack] = true end
        local complete = true
        for _, ingredient in ipairs(tech.research_unit_ingredients) do
            if not accepts[ingredient.name] then complete = false end
        end
        if complete and buildable(force,lab) then return name end
    end
    error("no reachable lab for "..tech.name)
end

local function fits(proto, recipe)
    for _, cat in ipairs(recipe.prototype.categories) do
        if proto.crafting_categories[cat] then return true end
    end
    return false
end

local function run_recipe(force, recipe, x)
    local surface = crafting_surface()
    local function place(proto)
        if not (proto and fits(proto,recipe) and buildable(force,proto)) then return end
        local m = surface.create_entity{name=proto.name,force=force,position={x,0}}
        if not m then return end
        m.set_recipe(recipe.name)
        local selected = m.get_recipe()
        if selected and selected.name==recipe.name then return m end
        m.destroy()
    end
    local machine
    for _, id in ipairs({"assembling-machine-1","assembling-machine-2","nullius-small-assembler-1","nullius-medium-assembler-1"}) do
        machine = place(prototypes.entity[id])
        if machine then break end
    end
    if not machine then
        for _, proto in pairs(prototypes.get_entity_filtered{{filter="type",type="assembling-machine"},{filter="type",type="furnace"}}) do
            machine = place(proto)
            if machine then break end
        end
    end
    assert(machine,"no unlocked machine accepts "..recipe.name.." on "..surface.name)
    if surface.name=="aquilo" then
        local box=machine.bounding_box
        local heater=assert(surface.create_entity{name="heat-interface",force=force,
            position={math.ceil(box.right_bottom.x)+0.5,math.floor(machine.position.y)+0.5}})
        heater.temperature=500
        heater.set_heat_setting{mode="exactly",temperature=500}
    end
    local fuel = machine.get_fuel_inventory()
    if fuel then
        for _, id in ipairs({"nutrients","coal","wood","solid-fuel"}) do
            if prototypes.item[id] and fuel.insert{name=id,count=5}>0 then break end
        end
    end
    for _, v in ipairs(recipe.ingredients) do
        local inserted
        if v.type=="fluid" then
            inserted=machine.insert_fluid{name=v.name,amount=v.amount,temperature=v.minimum_temperature or prototypes.fluid[v.name].default_temperature}
        else
            inserted=machine.insert{name=v.name,count=v.amount}
        end
        assert(inserted==v.amount,recipe.name.." rejected "..v.name.." in "..machine.name)
    end
    return machine
end

local function setup()
    local surface = crafting_surface()
    surface.request_to_generate_chunks({0,0},2)
    surface.force_generate_chunk_requests()
    local tiles={}
    local ground=surface.name=="aquilo" and "foundation" or "landfill"
    for x=-22,22 do for y=-8,8 do tiles[#tiles+1]={name=ground,position={x,y}} end end
    surface.set_tiles(tiles)
    for _, e in pairs(surface.find_entities_filtered{area={{-22,-8},{22,8}},type={"tree","simple-entity","cliff","unit","unit-spawner"}}) do e.destroy() end
    local force = game.forces[force_name]
    local name = "salvo-"..case.family.."-magazine"
    local tech = assert(force.technologies[name])
    assert(tech.enabled and not tech.prototype.hidden and not tech.researched,name.." research visibility")
    research_parents(tech,{})
    local recipe = assert(force.recipes[name])
    assert(not recipe.enabled and not recipe.prototype.hidden,name.." premature or hidden")
    local donor = "piercing-rounds-magazine"
    local neutron = case.family=="neutron"
    if script.active_mods.nullius then donor=neutron and "nullius-magazine-2" or "nullius-magazine"
    elseif case.kr_real then donor=neutron and "kr-uranium-rifle-magazine" or "kr-armor-piercing-rifle-magazine"
    elseif neutron then donor="uranium-rounds-magazine" end
    local routes,parents={},{}
    local donors=0
    for _,input in ipairs(recipe.ingredients) do
        routes[#routes+1] = input.name.." via "..ingredient_route(force,input.name)
        if input.name==donor then donors=input.amount end
    end
    for id in pairs(tech.prerequisites) do parents[#parents+1]=id end
    table.sort(routes)
    table.sort(parents)
    assert(donors==5 and #recipe.ingredients==3 and recipe.energy==10,name.." batch cost")
    local row={name=name,donor=donor,parents=table.concat(parents," + "),inputs=table.concat(routes,", ")}
    storage.batch=row
    assert(not tech.prototype.research_trigger and tech.research_unit_count==10,name.." must use ten lab cycles")
    local lab=laboratory(force,tech)
    local lab_surface=game.surfaces[1]
    local floor="landfill"
    if lab=="se-space-science-lab" then
        local orbit=remote.call("space-exploration","get_zone_from_name",{zone_name="Nauvis Orbit"})
        lab_surface=remote.call("space-exploration","zone_get_make_surface",{zone_index=orbit.index})
        floor="se-space-platform-scaffold"
    end
    lab_surface.request_to_generate_chunks({-12,0},1)
    lab_surface.force_generate_chunk_requests()
    local pad={}
    for x=-18,-6 do for y=-6,6 do pad[#pad+1]={name=floor,position={x,y}} end end
    lab_surface.set_tiles(pad)
    row.lab=assert(lab_surface.create_entity{name=lab,force=force,position={-12,0}})
    row.packs=tech.research_unit_ingredients
    local supplies={}
    for _, pack in ipairs(row.packs) do
        local inserted=row.lab.insert{name=pack.name,count=prototypes.item[pack.name].stack_size}
        assert(inserted>0,"lab rejected "..pack.name)
        supplies[#supplies+1]=pack.name.." x"..pack.amount
    end
    local fuel=row.lab.get_fuel_inventory()
    if fuel then
        for _,id in ipairs({"coal","wood","solid-fuel"}) do
            if prototypes.item[id] and fuel.insert{name=id,count=10}>0 then break end
        end
    end
    row.unlock="science in "..lab
    row.science=table.concat(supplies,", ")
    assert(force.add_research(name),"could not queue "..name)
end

function fixture.tick(tick)
    if not case.family or storage.craft_done then return end
    if not storage.batch then setup() end
    local row=storage.batch
    row.lab.energy=10000000
    if not row.machine and tick%60==0 then
        -- Refill the native lab while it runs, including perishable science.
        for _, pack in ipairs(row.packs) do
            row.lab.insert{name=pack.name,count=prototypes.item[pack.name].stack_size}
        end
    end
    local force=game.forces[force_name]
    if force.technologies[row.name].researched and not row.machine then
        assert(force.recipes[row.name].enabled,"completed research did not unlock "..row.name)
        row.machine=run_recipe(force,force.recipes[row.name],12)
    end
    if row.machine then
        row.machine.energy=10000000
        if row.machine.get_output_inventory().get_item_count(row.name)==5 then
            assert(row.machine.products_finished==1,row.name.." expected one batch")
            log("SALVO_CRAFT_PASS "..row.name.." = 5; donor="..row.donor.."; machine="..row.machine.name.."; surface="..row.machine.surface.name.."; unlock="..row.unlock.."; prerequisites="..row.parents.."; inputs="..row.inputs.."; science="..row.science)
            log("SALVO_ALL_BATCHES_PASS")
            storage.craft_done=true
            return
        end
    end
    if tick%600==0 then
        local m=row.machine or row.lab
        local progress = m==row.lab and force.research_progress or m.crafting_progress
        log("SALVO_CRAFT_WAIT "..row.name.." machine="..m.name.." status="..m.status.." progress="..progress.." unlock="..row.unlock)
    end
end
return fixture
