-- Use this file in the data stage of a mod that depends on SALVO.
local salvo = require("__salvo-projectile-effects__.lib.graphics")
local fx = salvo.register("cryo", {components={"flight","impact","lingering"}, impact_fidelity="lean"})
local hits = {fx.impact}
for _, sticker in ipairs(fx.lingering) do hits[#hits+1] = sticker end
hits[#hits+1] = {type="damage",damage={amount=5,type="physical"}}
data:extend{{
    type="projectile", name="example-salvo-cryo-round", flags={"not-on-map"}, acceleration=0,
    animation=fx.flight.animation, rotatable=fx.flight.rotatable, smoke=fx.flight.smoke,
    action={type="direct",action_delivery={type="instant",target_effects=hits}}
}}
