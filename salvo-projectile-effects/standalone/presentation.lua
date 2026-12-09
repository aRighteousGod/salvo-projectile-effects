-- Dress only the eleven SALVO families. Clone a shared projectile before changing its art.
local root="__salvo-projectile-effects__"
local visuals=require(root..".lib.visuals")
local exotics=require(root..".lib.exotics").families
local conventional={firearm="firearm-magazine",piercing="piercing-rounds-magazine",uranium="uranium-rounds-magazine"}
local colors={firearm={1,0.85,0.55},piercing={1,0.55,0.28},uranium={0.4,1,0.3}}
local kr=require(root..".standalone.krastorio")
local realistic=kr.realistic()
if realistic then conventional=kr.magazines end
if mods.nullius then conventional={piercing="nullius-magazine",uranium="nullius-magazine-2"} end
local palettes={}
local trails={}
if mods["bullet-trails"] then
    for _,color in ipairs{"basic","piercing","blue","cyan","green","magenta","olive","orange","purple","red","teal","white","yellow"} do
        for _,suffix in ipairs{"","-faint"} do
            local name="bullet-beam-"..color..suffix
            local effect=data.raw.explosion[name]
            if effect and effect.beam and not effect.created_effect and not effect.explosion_effect then trails[name]=true end
        end
    end
end
local function entries(value)
    if not value then return {} end
    return value.type and {value} or value
end
local function clean(list)
    local result={}
    for _,effect in ipairs(entries(list)) do
        if not ((effect.type=="create-entity" or effect.type=="create-explosion") and trails[effect.entity_name]) then
            result[#result+1]=effect
        end
    end
    return result
end
local function contact(delivery,fx,tracer,add_if_missing)
    if delivery.source_effects and next(trails) then
        local source=clean(delivery.source_effects)
        delivery.source_effects=#source>0 and source or nil
    end
    if not delivery.target_effects then return end
    local hits=clean(delivery.target_effects)
    local present,damage=false,false
    for _,hit in ipairs(hits) do
        if hit.type=="damage" then damage=true end
        if hit.type=="create-entity" or hit.type=="create-explosion" then
            if hit.entity_name=="explosion-hit" then
                hit.type,hit.entity_name=fx.impact.type,fx.impact.entity_name
                hit.offsets,hit.offset_deviation,hit.show_in_tooltip=nil,nil,false
            end
            if hit.entity_name==fx.impact.entity_name then present=true end
        end
    end
    if add_if_missing and damage and not present then hits[#hits+1]=table.deepcopy(fx.impact) end
    if tracer and (present or damage) then hits[#hits+1]=table.deepcopy(fx.tracer) end
    delivery.target_effects=#hits>0 and hits or nil
end
local function dress(p,fx,color)
    p.animation,p.rotatable=table.deepcopy(fx.flight.animation),fx.flight.rotatable
    p.shadow=nil -- Donor shadows have their own variation count and depict the donor round.
    if fx.residue then
        p.smoke=p.smoke or {}
        p.smoke[#p.smoke+1]=table.deepcopy(fx.residue)
    end
    palettes[p.name]=color
    for _,field in ipairs{"action","final_action"} do
        for _,action in ipairs(entries(p[field])) do
            if action.type=="direct" then
                for _,delivery in ipairs(entries(action.action_delivery)) do
                    contact(delivery,fx,false,field=="action")
                end
            end
        end
    end
end
for _,family in ipairs(require(root..".lib.bullet-visual-assets")) do
    local key=family.key
    local ammo=data.raw.ammo[conventional[key] or "salvo-"..key.."-magazine"]
    if ammo and ammo.ammo_type then
        local fx=visuals.register(key,{components={"flight","tracer","residue","impact"},body_scale=0.75})
        local color=colors[key] or exotics[key].light.color
        local rifle_hit=realistic and not conventional[key] and kr.use_rifle(ammo)
        for branch,kind in ipairs(ammo.ammo_type[1] and ammo.ammo_type or {ammo.ammo_type}) do
            for ai,action in ipairs(entries(kind.action)) do
                if action.type=="direct" then
                    for di,delivery in ipairs(entries(action.action_delivery)) do
                        local suffix=ammo.name.."-"..branch.."-"..ai.."-"..di
                        local saved=data.raw.projectile["salvo-ballistic-"..suffix]
                        if saved then dress(saved,fx,color) end
                        if delivery.type=="projectile" and (not saved or delivery.projectile~=saved.name) then
                            local donor=data.raw.projectile[delivery.projectile]
                            if donor then
                                local copy=table.deepcopy(donor)
                                copy.name,copy.hidden="salvo-flight-"..suffix,true
                                if rifle_hit then
                                    copy.action={type="direct",action_delivery={type="instant",target_effects=rifle_hit}}
                                end
                                dress(copy,fx,color)
                                data:extend{copy}
                                delivery.projectile=copy.name
                            end
                        end
                        contact(delivery,fx,delivery.type=="instant",true)
                    end
                end
            end
        end
    end
end
return palettes
