local root = "__salvo-projectile-effects__/graphics/bullet-impacts/"

---@class BulletImpactFamily
---@field key string
---@field ammo string
---@field tiers table<string, data.AnimationVariations>
---@type BulletImpactFamily[]
return {
    {key="firearm", ammo="firearm-magazine", tiers={
        lean={
            {layers={
                {filename=root.."firearm-lean-a-base.png", width=72, height=56, frame_count=12, line_length=6, animation_speed=1, scale=0.5, priority="high", flags={"no-crop"}},
                {filename=root.."firearm-lean-a-glow.png", width=72, height=56, frame_count=12, line_length=6, animation_speed=1, scale=0.5, priority="high", flags={"no-crop"}, draw_as_glow=true},
            }},
            {layers={
                {filename=root.."firearm-lean-b-base.png", width=72, height=56, frame_count=12, line_length=6, animation_speed=1, scale=0.5, priority="high", flags={"no-crop"}},
                {filename=root.."firearm-lean-b-glow.png", width=72, height=56, frame_count=12, line_length=6, animation_speed=1, scale=0.5, priority="high", flags={"no-crop"}, draw_as_glow=true},
            }},
        },
        standard={
            {layers={
                {filename=root.."firearm-standard-a-base.png", width=72, height=56, frame_count=24, line_length=6, animation_speed=1, scale=0.5, priority="high", flags={"no-crop"}},
                {filename=root.."firearm-standard-a-glow.png", width=72, height=56, frame_count=24, line_length=6, animation_speed=1, scale=0.5, priority="high", flags={"no-crop"}, draw_as_glow=true},
            }},
            {layers={
                {filename=root.."firearm-standard-b-base.png", width=72, height=56, frame_count=24, line_length=6, animation_speed=1, scale=0.5, priority="high", flags={"no-crop"}},
                {filename=root.."firearm-standard-b-glow.png", width=72, height=56, frame_count=24, line_length=6, animation_speed=1, scale=0.5, priority="high", flags={"no-crop"}, draw_as_glow=true},
            }},
        },
    }},
    {key="corrosive", ammo="ei-corrosive-ammo", tiers={
        lean={
            {layers={
                {filename=root.."corrosive-lean-a-base.png", width=40, height=32, frame_count=12, line_length=6, animation_speed=1, scale=0.5, priority="high", flags={"no-crop"}},
                {filename=root.."corrosive-lean-a-glow.png", width=40, height=32, frame_count=12, line_length=6, animation_speed=1, scale=0.5, priority="high", flags={"no-crop"}, draw_as_glow=true},
            }},
            {layers={
                {filename=root.."corrosive-lean-b-base.png", width=32, height=40, frame_count=12, line_length=6, animation_speed=1, scale=0.5, priority="high", flags={"no-crop"}},
                {filename=root.."corrosive-lean-b-glow.png", width=32, height=40, frame_count=12, line_length=6, animation_speed=1, scale=0.5, priority="high", flags={"no-crop"}, draw_as_glow=true},
            }},
        },
        standard={
            {layers={
                {filename=root.."corrosive-standard-a-base.png", width=72, height=72, frame_count=48, line_length=6, animation_speed=1, scale=0.5, priority="high", flags={"no-crop"}},
                {filename=root.."corrosive-standard-a-glow.png", width=72, height=72, frame_count=48, line_length=6, animation_speed=1, scale=0.5, priority="high", flags={"no-crop"}, draw_as_glow=true},
            }},
            {layers={
                {filename=root.."corrosive-standard-b-base.png", width=64, height=48, frame_count=48, line_length=6, animation_speed=1, scale=0.5, priority="high", flags={"no-crop"}},
                {filename=root.."corrosive-standard-b-glow.png", width=64, height=48, frame_count=48, line_length=6, animation_speed=1, scale=0.5, priority="high", flags={"no-crop"}, draw_as_glow=true},
            }},
        },
    }},
    {key="morphium", ammo="ei-morphium-ammo", tiers={
        lean={
            {layers={
                {filename=root.."morphium-lean-a-base.png", width=48, height=24, frame_count=12, line_length=6, animation_speed=1, scale=0.5, priority="high", flags={"no-crop"}},
                {filename=root.."morphium-lean-a-glow.png", width=48, height=24, frame_count=12, line_length=6, animation_speed=1, scale=0.5, priority="high", flags={"no-crop"}, draw_as_glow=true},
            }},
            {layers={
                {filename=root.."morphium-lean-b-base.png", width=32, height=40, frame_count=12, line_length=6, animation_speed=1, scale=0.5, priority="high", flags={"no-crop"}},
                {filename=root.."morphium-lean-b-glow.png", width=32, height=40, frame_count=12, line_length=6, animation_speed=1, scale=0.5, priority="high", flags={"no-crop"}, draw_as_glow=true},
            }},
        },
        standard={
            {layers={
                {filename=root.."morphium-standard-a-base.png", width=56, height=40, frame_count=36, line_length=6, animation_speed=1, scale=0.5, priority="high", flags={"no-crop"}},
                {filename=root.."morphium-standard-a-glow.png", width=56, height=40, frame_count=36, line_length=6, animation_speed=1, scale=0.5, priority="high", flags={"no-crop"}, draw_as_glow=true},
            }},
            {layers={
                {filename=root.."morphium-standard-b-base.png", width=48, height=48, frame_count=36, line_length=6, animation_speed=1, scale=0.5, priority="high", flags={"no-crop"}},
                {filename=root.."morphium-standard-b-glow.png", width=48, height=48, frame_count=36, line_length=6, animation_speed=1, scale=0.5, priority="high", flags={"no-crop"}, draw_as_glow=true},
            }},
        },
    }},
    {key="piercing", ammo="piercing-rounds-magazine", tiers={
        lean={
            {layers={
                {filename=root.."piercing-lean-a-base.png", width=88, height=64, frame_count=12, line_length=6, animation_speed=1, scale=0.5, priority="high", flags={"no-crop"}},
                {filename=root.."piercing-lean-a-glow.png", width=88, height=64, frame_count=12, line_length=6, animation_speed=1, scale=0.5, priority="high", flags={"no-crop"}, draw_as_glow=true},
            }},
            {layers={
                {filename=root.."piercing-lean-b-base.png", width=88, height=64, frame_count=12, line_length=6, animation_speed=1, scale=0.5, priority="high", flags={"no-crop"}},
                {filename=root.."piercing-lean-b-glow.png", width=88, height=64, frame_count=12, line_length=6, animation_speed=1, scale=0.5, priority="high", flags={"no-crop"}, draw_as_glow=true},
            }},
        },
        standard={
            {layers={
                {filename=root.."piercing-standard-a-base.png", width=88, height=64, frame_count=24, line_length=6, animation_speed=1, scale=0.5, priority="high", flags={"no-crop"}},
                {filename=root.."piercing-standard-a-glow.png", width=88, height=64, frame_count=24, line_length=6, animation_speed=1, scale=0.5, priority="high", flags={"no-crop"}, draw_as_glow=true},
            }},
            {layers={
                {filename=root.."piercing-standard-b-base.png", width=88, height=64, frame_count=24, line_length=6, animation_speed=1, scale=0.5, priority="high", flags={"no-crop"}},
                {filename=root.."piercing-standard-b-glow.png", width=88, height=64, frame_count=24, line_length=6, animation_speed=1, scale=0.5, priority="high", flags={"no-crop"}, draw_as_glow=true},
            }},
        },
    }},
    {key="uranium", ammo="uranium-rounds-magazine", tiers={
        lean={
            {layers={
                {filename=root.."uranium-lean-a-base.png", width=72, height=56, frame_count=12, line_length=6, animation_speed=1, scale=0.5, priority="high", flags={"no-crop"}},
                {filename=root.."uranium-lean-a-glow.png", width=72, height=56, frame_count=12, line_length=6, animation_speed=1, scale=0.5, priority="high", flags={"no-crop"}, draw_as_glow=true},
            }},
            {layers={
                {filename=root.."uranium-lean-b-base.png", width=72, height=56, frame_count=12, line_length=6, animation_speed=1, scale=0.5, priority="high", flags={"no-crop"}},
                {filename=root.."uranium-lean-b-glow.png", width=72, height=56, frame_count=12, line_length=6, animation_speed=1, scale=0.5, priority="high", flags={"no-crop"}, draw_as_glow=true},
            }},
        },
        standard={
            {layers={
                {filename=root.."uranium-standard-a-base.png", width=72, height=56, frame_count=24, line_length=6, animation_speed=1, scale=0.5, priority="high", flags={"no-crop"}},
                {filename=root.."uranium-standard-a-glow.png", width=72, height=56, frame_count=24, line_length=6, animation_speed=1, scale=0.5, priority="high", flags={"no-crop"}, draw_as_glow=true},
            }},
            {layers={
                {filename=root.."uranium-standard-b-base.png", width=80, height=56, frame_count=24, line_length=6, animation_speed=1, scale=0.5, priority="high", flags={"no-crop"}},
                {filename=root.."uranium-standard-b-glow.png", width=80, height=56, frame_count=24, line_length=6, animation_speed=1, scale=0.5, priority="high", flags={"no-crop"}, draw_as_glow=true},
            }},
        },
    }},
    {key="compound", ammo="ei-compound-ammo", tiers={
        lean={
            {layers={
                {filename=root.."compound-lean-a-base.png", width=40, height=32, frame_count=12, line_length=6, animation_speed=1, scale=0.5, priority="high", flags={"no-crop"}},
                {filename=root.."compound-lean-a-glow.png", width=40, height=32, frame_count=12, line_length=6, animation_speed=1, scale=0.5, priority="high", flags={"no-crop"}, draw_as_glow=true},
            }},
            {layers={
                {filename=root.."compound-lean-b-base.png", width=40, height=40, frame_count=12, line_length=6, animation_speed=1, scale=0.5, priority="high", flags={"no-crop"}},
                {filename=root.."compound-lean-b-glow.png", width=40, height=40, frame_count=12, line_length=6, animation_speed=1, scale=0.5, priority="high", flags={"no-crop"}, draw_as_glow=true},
            }},
        },
        standard={
            {layers={
                {filename=root.."compound-standard-a-base.png", width=88, height=48, frame_count=36, line_length=6, animation_speed=1, scale=0.5, priority="high", flags={"no-crop"}},
                {filename=root.."compound-standard-a-glow.png", width=88, height=48, frame_count=36, line_length=6, animation_speed=1, scale=0.5, priority="high", flags={"no-crop"}, draw_as_glow=true},
            }},
            {layers={
                {filename=root.."compound-standard-b-base.png", width=72, height=72, frame_count=36, line_length=6, animation_speed=1, scale=0.5, priority="high", flags={"no-crop"}},
                {filename=root.."compound-standard-b-glow.png", width=72, height=72, frame_count=36, line_length=6, animation_speed=1, scale=0.5, priority="high", flags={"no-crop"}, draw_as_glow=true},
            }},
        },
    }},
    {key="cryo", ammo="ei-cryo-ammo", tiers={
        lean={
            {layers={
                {filename=root.."cryo-lean-a-base.png", width=48, height=24, frame_count=12, line_length=6, animation_speed=1, scale=0.5, priority="high", flags={"no-crop"}},
                {filename=root.."cryo-lean-a-glow.png", width=48, height=24, frame_count=12, line_length=6, animation_speed=1, scale=0.5, priority="high", flags={"no-crop"}, draw_as_glow=true},
            }},
            {layers={
                {filename=root.."cryo-lean-b-base.png", width=40, height=40, frame_count=12, line_length=6, animation_speed=1, scale=0.5, priority="high", flags={"no-crop"}},
                {filename=root.."cryo-lean-b-glow.png", width=40, height=40, frame_count=12, line_length=6, animation_speed=1, scale=0.5, priority="high", flags={"no-crop"}, draw_as_glow=true},
            }},
        },
        standard={
            {layers={
                {filename=root.."cryo-standard-a-base.png", width=88, height=56, frame_count=36, line_length=6, animation_speed=1, scale=0.5, priority="high", flags={"no-crop"}},
                {filename=root.."cryo-standard-a-glow.png", width=88, height=56, frame_count=36, line_length=6, animation_speed=1, scale=0.5, priority="high", flags={"no-crop"}, draw_as_glow=true},
            }},
            {layers={
                {filename=root.."cryo-standard-b-base.png", width=72, height=72, frame_count=36, line_length=6, animation_speed=1, scale=0.5, priority="high", flags={"no-crop"}},
                {filename=root.."cryo-standard-b-glow.png", width=72, height=72, frame_count=36, line_length=6, animation_speed=1, scale=0.5, priority="high", flags={"no-crop"}, draw_as_glow=true},
            }},
        },
    }},
    {key="oxyfluoride", ammo="ei-oxyfluoride-ammo", tiers={
        lean={
            {layers={
                {filename=root.."oxyfluoride-lean-a-base.png", width=24, height=24, frame_count=12, line_length=6, animation_speed=1, scale=0.5, priority="high", flags={"no-crop"}},
                {filename=root.."oxyfluoride-lean-a-glow.png", width=24, height=24, frame_count=12, line_length=6, animation_speed=1, scale=0.5, priority="high", flags={"no-crop"}, draw_as_glow=true},
            }},
            {layers={
                {filename=root.."oxyfluoride-lean-b-base.png", width=24, height=24, frame_count=12, line_length=6, animation_speed=1, scale=0.5, priority="high", flags={"no-crop"}},
                {filename=root.."oxyfluoride-lean-b-glow.png", width=24, height=24, frame_count=12, line_length=6, animation_speed=1, scale=0.5, priority="high", flags={"no-crop"}, draw_as_glow=true},
            }},
        },
        standard={
            {layers={
                {filename=root.."oxyfluoride-standard-a-base.png", width=56, height=64, frame_count=36, line_length=6, animation_speed=1, scale=0.5, priority="high", flags={"no-crop"}},
                {filename=root.."oxyfluoride-standard-a-glow.png", width=56, height=64, frame_count=36, line_length=6, animation_speed=1, scale=0.5, priority="high", flags={"no-crop"}, draw_as_glow=true},
            }},
            {layers={
                {filename=root.."oxyfluoride-standard-b-base.png", width=48, height=64, frame_count=36, line_length=6, animation_speed=1, scale=0.5, priority="high", flags={"no-crop"}},
                {filename=root.."oxyfluoride-standard-b-glow.png", width=48, height=64, frame_count=36, line_length=6, animation_speed=1, scale=0.5, priority="high", flags={"no-crop"}, draw_as_glow=true},
            }},
        },
    }},
    {key="hexafluoride", ammo="ei-hexafluoride-ammo", tiers={
        lean={
            {layers={
                {filename=root.."hexafluoride-lean-a-base.png", width=32, height=32, frame_count=12, line_length=6, animation_speed=1, scale=0.5, priority="high", flags={"no-crop"}},
                {filename=root.."hexafluoride-lean-a-glow.png", width=32, height=32, frame_count=12, line_length=6, animation_speed=1, scale=0.5, priority="high", flags={"no-crop"}, draw_as_glow=true},
            }},
            {layers={
                {filename=root.."hexafluoride-lean-b-base.png", width=40, height=32, frame_count=12, line_length=6, animation_speed=1, scale=0.5, priority="high", flags={"no-crop"}},
                {filename=root.."hexafluoride-lean-b-glow.png", width=40, height=32, frame_count=12, line_length=6, animation_speed=1, scale=0.5, priority="high", flags={"no-crop"}, draw_as_glow=true},
            }},
        },
        standard={
            {layers={
                {filename=root.."hexafluoride-standard-a-base.png", width=56, height=64, frame_count=48, line_length=6, animation_speed=1, scale=0.5, priority="high", flags={"no-crop"}},
                {filename=root.."hexafluoride-standard-a-glow.png", width=56, height=64, frame_count=48, line_length=6, animation_speed=1, scale=0.5, priority="high", flags={"no-crop"}, draw_as_glow=true},
            }},
            {layers={
                {filename=root.."hexafluoride-standard-b-base.png", width=72, height=64, frame_count=48, line_length=6, animation_speed=1, scale=0.5, priority="high", flags={"no-crop"}},
                {filename=root.."hexafluoride-standard-b-glow.png", width=72, height=64, frame_count=48, line_length=6, animation_speed=1, scale=0.5, priority="high", flags={"no-crop"}, draw_as_glow=true},
            }},
        },
    }},
    {key="arc", ammo="ei-arc-ammo", tiers={
        lean={
            {layers={
                {filename=root.."arc-lean-a-base.png", width=48, height=32, frame_count=12, line_length=6, animation_speed=1, scale=0.5, priority="high", flags={"no-crop"}},
                {filename=root.."arc-lean-a-glow.png", width=48, height=32, frame_count=12, line_length=6, animation_speed=1, scale=0.5, priority="high", flags={"no-crop"}, draw_as_glow=true},
            }},
            {layers={
                {filename=root.."arc-lean-b-base.png", width=40, height=40, frame_count=12, line_length=6, animation_speed=1, scale=0.5, priority="high", flags={"no-crop"}},
                {filename=root.."arc-lean-b-glow.png", width=40, height=40, frame_count=12, line_length=6, animation_speed=1, scale=0.5, priority="high", flags={"no-crop"}, draw_as_glow=true},
            }},
        },
        standard={
            {layers={
                {filename=root.."arc-standard-a-base.png", width=80, height=56, frame_count=24, line_length=6, animation_speed=1, scale=0.5, priority="high", flags={"no-crop"}},
                {filename=root.."arc-standard-a-glow.png", width=80, height=56, frame_count=24, line_length=6, animation_speed=1, scale=0.5, priority="high", flags={"no-crop"}, draw_as_glow=true},
            }},
            {layers={
                {filename=root.."arc-standard-b-base.png", width=72, height=56, frame_count=24, line_length=6, animation_speed=1, scale=0.5, priority="high", flags={"no-crop"}},
                {filename=root.."arc-standard-b-glow.png", width=72, height=56, frame_count=24, line_length=6, animation_speed=1, scale=0.5, priority="high", flags={"no-crop"}, draw_as_glow=true},
            }},
        },
    }},
    {key="neutron", ammo="ei-neutron-ammo", tiers={
        lean={
            {layers={
                {filename=root.."neutron-lean-a-base.png", width=80, height=40, frame_count=12, line_length=6, animation_speed=1, scale=0.5, priority="high", flags={"no-crop"}},
                {filename=root.."neutron-lean-a-glow.png", width=80, height=40, frame_count=12, line_length=6, animation_speed=1, scale=0.5, priority="high", flags={"no-crop"}, draw_as_glow=true},
            }},
            {layers={
                {filename=root.."neutron-lean-b-base.png", width=48, height=64, frame_count=12, line_length=6, animation_speed=1, scale=0.5, priority="high", flags={"no-crop"}},
                {filename=root.."neutron-lean-b-glow.png", width=48, height=64, frame_count=12, line_length=6, animation_speed=1, scale=0.5, priority="high", flags={"no-crop"}, draw_as_glow=true},
            }},
        },
        standard={
            {layers={
                {filename=root.."neutron-standard-a-base.png", width=120, height=48, frame_count=36, line_length=6, animation_speed=1, scale=0.5, priority="high", flags={"no-crop"}},
                {filename=root.."neutron-standard-a-glow.png", width=120, height=48, frame_count=36, line_length=6, animation_speed=1, scale=0.5, priority="high", flags={"no-crop"}, draw_as_glow=true},
            }},
            {layers={
                {filename=root.."neutron-standard-b-base.png", width=72, height=88, frame_count=36, line_length=6, animation_speed=1, scale=0.5, priority="high", flags={"no-crop"}},
                {filename=root.."neutron-standard-b-glow.png", width=72, height=88, frame_count=36, line_length=6, animation_speed=1, scale=0.5, priority="high", flags={"no-crop"}, draw_as_glow=true},
            }},
        },
    }},
}
