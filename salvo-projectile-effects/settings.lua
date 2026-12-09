local policy=require("__salvo-projectile-effects__.standalone.policy")
data:extend{{type="bool-setting",name=policy.marker,setting_type="startup",hidden=true,
    default_value=false,forced_value=mods.Ultracube~=nil}}
for index,id in ipairs(policy.order) do
    local name="salvo-"..id
    data:extend{
        {type="bool-setting",name=name,setting_type="startup",default_value=true,order=index.."-a"},
        {type="string-setting",name=name.."-preset",setting_type="startup",default_value="tempered",
            allowed_values=policy.modules[id].allowed_values,order=index.."-b"}
    }
end
