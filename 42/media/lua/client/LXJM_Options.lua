--[[
    LX_JUAN_DE_LOS_MUERTOS - opciones (Menu principal -> Opciones -> MODS -> "Juan de los Muertos").
    Valen tambien para partidas ya empezadas. De donde sale la van, a que velocidad viene y si la radio necesita pila
    son las de LX Taxi Driver.
]]

require "LXJM_Core"
if not LXJM then return end
require "LXTD_Crew"

-- TaxiDriver ya avisa si falta su parte Java; aca solo lo que es de este mod.
require("LXTD_Notice").register(function()
    if LXTD.Crew.available() then return {} end
    return { LXJM.text("no_bandits_notice") }
end)

if not PZAPI or not PZAPI.ModOptions then return end

local text, cfg = LXJM.text, LXJM.cfg
local opts = PZAPI.ModOptions:create("LXJuanDeLosMuertos", text("name"))
opts:addDescription(text("desc"))

local controls = {
    price = opts:addSlider("price", text("opt_price"), 0, 300, 25, cfg.price, text("opt_price_tip")),
    patience = opts:addSlider("patience", text("opt_patience"), 30, 300, 15, cfg.patience, text("opt_patience_tip")),
    each = opts:addTickBox("each", text("opt_each"), cfg.each, text("opt_each_tip")),
    street = opts:addSlider("street", text("opt_street"), 0, 30, 5, cfg.street, text("opt_street_tip")),
    minutes = opts:addSlider("minutes", text("opt_minutes"), 0, 30, 1, cfg.minutes, text("opt_minutes_tip")),
    snipe = opts:addTickBox("snipe", text("opt_snipe"), cfg.snipe, text("opt_snipe_tip")),
    ban = opts:addSlider("ban", text("opt_ban"), 0, 168, 12, cfg.ban, text("opt_ban_tip")),
    loot = opts:addTickBox("loot", text("opt_loot"), cfg.loot, text("opt_loot_tip")),
    hud = opts:addTickBox("hud", text("opt_hud"), cfg.hud, text("opt_hud_tip")),
    chat = opts:addTickBox("chat", text("opt_chat"), cfg.chat, text("opt_chat_tip")),
    key = opts:addKeyBind("key", text("opt_key"), cfg.key, text("opt_key_tip")),
}

opts.apply = function()
    for name, control in pairs(controls) do
        local value = control:getValue()
        if value ~= nil then cfg[name] = value end
    end
end

-- PZAPI no llama apply() al cargar: se fuerza al entrar al menu y al iniciar la partida.
Events.OnMainMenuEnter.Add(function() opts:apply() end)
Events.OnGameStart.Add(function() opts:apply() end)
