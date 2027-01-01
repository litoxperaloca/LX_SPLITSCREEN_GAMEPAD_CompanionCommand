--[[
    LX_SPLITSCREEN_GAMEPAD_CompanionCommand - el boton CC y como se abre la ventana.

    El boton del original iba siempre, abajo a la izquierda de la pantalla entera, aunque nadie jugara con mouse. Aca
    va en la parte de quien juega con mouse, y si los dos tienen mando no aparece.
]]

require "LXCC_Core"
if not LXCC.ready() then return end
require "ISUI/ISButton"
require "LXCC_Window"

local CC = CompanionCommand
local Hud = {}
LXCC.Hud = Hud
local classic = CC.UI.toggle

-- La ventana del original entra solo con la pantalla entera para uno, y con mouse.
function Hud.classicFits()
    if not LXCC.cfg.classic or LXCC.Window.hasPad(0) then return false end
    for n = 1, LXCC.MAX - 1 do if getSpecificPlayer(n) then return false end end
    return getCore():getScreenWidth() >= 960 and getCore():getScreenHeight() >= 650
end

function LXCC.toggle(n)
    if n == 0 and not LXCC.Window.isOpen(0) and Hud.classicFits() then return LXCC.as(0, classic) end
    LXCC.Window.toggle(n)
end

-- Lo que llamen otros mods.
function CC.UI.toggle() LXCC.toggle(LXCC.current) end

function LXCC.keyName() return getKeyName(LXCC.cfg.key) end

local SIZE = 44

local function wanted() return LXCC.cfg.hud and LXCC.alive(0) ~= nil and not LXCC.Window.hasPad(0) end

local function create()
    local b = ISButton:new(0, 0, SIZE, SIZE, "CC", nil, function() LXCC.toggle(0) end)
    b:initialise()
    b:instantiate()
    b.font = UIFont.Medium
    b.backgroundColor = { r = 0.1, g = 0.03, b = 0.03, a = 0.8 }
    b.backgroundColorMouseOver = { r = 0.45, g = 0.08, b = 0.08, a = 0.95 }
    b.borderColor = { r = 0.6, g = 0.12, b = 0.12, a = 1 }
    b.textColor = { r = 0.95, g = 0.92, b = 0.92, a = 1 }
    b.tooltip = "Companion Command (" .. LXCC.keyName() .. ")"
    b:addToUIManager()
    return b
end

function Hud.refresh()
    local b = CC.UI.hudButton
    if not wanted() then
        if b and b:getIsVisible() then b:setVisible(false) end
        return
    end
    if not b then
        b = create()
        CC.UI.hudButton = b
    end
    local x, y = getPlayerScreenLeft(0) + 18, getPlayerScreenTop(0) + getPlayerScreenHeight(0) - 74
    if b:getX() ~= x then b:setX(x) end
    if b:getY() ~= y then b:setY(y) end
    if not b:getIsVisible() then b:setVisible(true) end
end
LXCC.task("boton", 1000, Hud.refresh)
Events.OnGameStart.Add(function() CC.UI.hudButton = nil; LXCC.soon("boton") end)

return Hud
