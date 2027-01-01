--[[
    LX_SPLITSCREEN_GAMEPAD_CompanionCommand - opciones (Menu principal -> Opciones -> MODS) y aviso de version.
    Valen tambien para partidas ya empezadas.
]]

require "LXCC_Core"

local TESTED = "0.22.1" -- la version de Companion Command con la que se probo

local function text(key, ...) return getText("UI_LXCC_" .. key, ...) end

require("LXCC_Notice").register(function()
    if not LXCC.isTargetActive() then return { text("no_target") } end
    if not LXCC.ready() then return { text("not_loaded") } end
    local version = tostring(CompanionCommand.Config.Version)
    if version ~= TESTED then LXCC.log("Companion Command " .. version .. ": se probo con la " .. TESTED) end
    return {}
end)

if not PZAPI or not PZAPI.ModOptions then return end

local cfg = LXCC.cfg
local opts = PZAPI.ModOptions:create("LXCompanionCommand", text("name"))
opts:addDescription(text("desc"))

local controls = {
    shared = opts:addTickBox("shared", text("opt_shared"), cfg.shared, text("opt_shared_tip")),
    seats = opts:addTickBox("seats", text("opt_seats"), cfg.seats, text("opt_seats_tip")),
    hud = opts:addTickBox("hud", text("opt_hud"), cfg.hud, text("opt_hud_tip")),
    classic = opts:addTickBox("classic", text("opt_classic"), cfg.classic, text("opt_classic_tip")),
    log = opts:addTickBox("log", text("opt_log"), cfg.log, text("opt_log_tip")),
    key = opts:addKeyBind("key", text("opt_key"), cfg.key, text("opt_key_tip")),
}

opts.apply = function()
    local was = cfg.shared
    for name, control in pairs(controls) do
        local value = control:getValue()
        if value ~= nil then cfg[name] = value end
    end
    if was ~= cfg.shared and LXCC.Home then LXCC.Home.forget() end
    if LXCC.soon then LXCC.soon("boton") end
end

-- PZAPI no llama apply() al cargar: se fuerza al entrar al menu y al iniciar la partida.
Events.OnMainMenuEnter.Add(function() opts:apply() end)
Events.OnGameStart.Add(function() opts:apply() end)
