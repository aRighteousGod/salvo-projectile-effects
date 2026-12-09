local root="__salvo-projectile-effects__"
local visuals=require(root..".lib.visuals")
local catalogue=require(root..".standalone.catalogue")
local nullius=mods.nullius and require(root..".standalone.nullius")
data:extend{
    {type="damage-type",name="salvo-cold"}, {type="damage-type",name="salvo-morphium"},
    {type="damage-type",name="salvo-radiological"},
    {type="damage-type",name="salvo-oxyfluoride"}, {type="damage-type",name="salvo-hexafluoride"}
}
for index,family in ipairs(catalogue) do
    local key=family.key
    local name="salvo-"..key.."-magazine"
    local primary=name.."-status"
    local fx,helpers=visuals.definitions(key,{components={"impact","lingering","muzzle","magazine_picture"}},{primary=primary})
    for _,helper in ipairs(helpers) do
        if helper.name==primary then
            helper.damage_per_tick={amount=family.dot[2]/240,type=family.dot[1]}
            helper.target_movement_modifier=(1+family.move)/2
        end
    end
    data:extend(helpers)
    local hits={fx.impact}
    for _,damage in ipairs(family.damage) do
        hits[#hits+1]={type="damage",damage={type=damage[1],amount=damage[2]/4}}
    end
    for _,sticker in ipairs(fx.lingering) do hits[#hits+1]=sticker end
    hits[#hits+1]={type="activate-impact",deliver_category="bullet"}
    local donor=key=="neutron" and "uranium-rounds-magazine" or "piercing-rounds-magazine"
    if nullius then donor=key=="neutron" and "nullius-magazine-2" or "nullius-magazine" end
    local ammo=table.deepcopy(data.raw.ammo[donor])
    ammo.name,ammo.order,ammo.magazine_size,ammo.pictures=name,"a[salvo]-"..string.format("%02d",index),10,fx.magazine_picture
    ammo.icon=fx.magazine_picture.layers[1].filename
    ammo.icons,ammo.icon_size,ammo.localised_name,ammo.localised_description=nil,64,nil,nil
    ammo.ammo_type={action={type="direct",action_delivery={type="instant",source_effects={fx.muzzle},target_effects=hits}}}
    local spec=(nullius and nullius[key]) or (mods["space-age"] and family.space) or family.base
    local inputs={{type="item",name=donor,amount=5}}
    local category="crafting"
    for i=2,#spec do
        local ingredient,qty=spec[i][1],spec[i][2]
        local fluid=data.raw.fluid[ingredient]~=nil
        if fluid then category="crafting-with-fluid" end
        inputs[#inputs+1]={type=fluid and "fluid" or "item",name=ingredient,amount=qty}
    end
    if nullius then
        ammo.order="nullius-"..ammo.order
        category=category=="crafting" and "small-crafting" or "small-fluid-assembly"
    end
    data:extend{ammo,{type="recipe",name=name,enabled=false,order=nullius and ammo.order or nil,categories={category},energy_required=10,
        ingredients=inputs,results={{type="item",name=name,amount=5}},main_product=name}}
    local tech=assert(data.raw.technology[spec[1]],"SALVO missing unlock: "..spec[1])
    local research={
        type="technology",name=name,icon=ammo.icon,icon_size=ammo.icon_size,
        localised_name={"item-name."..name},localised_description={"salvo-projectile-effects.research",{"item-name."..name}},
        prerequisites={tech.name},effects={{type="unlock-recipe",recipe=name}},order="z[salvo]-"..key
    }
    if nullius then research.order=ammo.order end
    if spec.extra then research.prerequisites[#research.prerequisites+1]=spec.extra end
    -- Final fixes resolve the pack list again after the overhaul's tree settles.
    research.unit={count=10,time=10,ingredients=table.deepcopy(
        tech.unit and tech.unit.ingredients or {{"automation-science-pack",1}})}
    data:extend{research}
end
