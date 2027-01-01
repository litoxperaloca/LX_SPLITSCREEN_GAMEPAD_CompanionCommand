--[[
    LX_SPLITSCREEN_GAMEPAD_CompanionCommand - el menu circular, uno propio por jugador.
      - se entra desde el de gestos del juego: cruceta abajo con mando, Q con teclado
      - con teclado, directo con una tecla (F9, se cambia en las opciones)
      - con mando se elige con el stick derecho y A, o soltando la cruceta; B vuelve
]]

require "LXCC_Core"
if not LXCC.ready() then return end
require "ISUI/ISRadialMenu"
require "ISUI/ISEmoteRadialMenu"
require "LXCC_Pages"

local CC = CompanionCommand
local Squad, T = LXCC.Squad, LXCC.text
local function TC(key, ...) return getText("UI_CC_" .. key, ...) end

local Wheel = ISRadialMenu:derive("LXCC_Wheel")
LXCC.Wheel = Wheel

local OUTER = 200
local wheels = {}

local function icon(name, off) return getTexture("media/ui/LXCC/" .. name .. (off and "_off" or "") .. ".png") end

-- =====================================================================
-- Lo que se puede pedir
-- =====================================================================

local function tell(n, ok, message) LXCC.notify(n, message, not ok) end

local function members(n)
    return function()
        local out = {}
        for _, m in ipairs(LXCC.as(n, CC.getMemberList)) do
            local key = m.key
            out[#out + 1] = {
                text = m.name, detail = TC(({ medic = "Role_Medic", scavenger = "Role_Scavenger", guard = "Role_Guard" })[m.role] or "Role_Soldier") .. ", " .. CC.SquadSystems.healthPercent(m) .. "%",
                icon = m.key == (LXCC.selected(n) or {}).key and "picked" or "one", run = function() LXCC.select(n, key); LXCC.changed() end, stay = true,
            }
            if #out == 9 then break end -- mas no se leen: para eso esta la ventana
        end
        return out
    end
end

local function root(player)
    local n = player:getPlayerNum()
    return function()
        return LXCC.as(n, function()
            local out, m, total = {}, Squad.chosen(n), LXCC.count(n)
            local near = CC.findNearestRecruitable()
            local b = near and CC.getBrain(near)
            out[#out + 1] = { text = T("wheel_window"), icon = "window", run = function() LXCC.toggle(n) end }
            out[#out + 1] = {
                text = T("wheel_recruit"), detail = b and (b.ccName or b.fullname) or nil, off = not near and T("nobody_near") or nil, icon = "recruit",
                run = function() tell(n, LXCC.as(n, CC.recruitNearest)) end,
            }
            if not m then return out end
            local holding = Squad.holding(m)
            out[#out + 1] = {
                text = T(holding and "wheel_one_follow" or "wheel_one_stay", m.name), icon = holding and "follow" or "stay",
                run = function() tell(n, Squad.order(n, holding and "follow" or "stay")) end,
            }
            if total > 1 then
                out[#out + 1] = { text = T("wheel_follow"), icon = "all_follow", run = function() tell(n, Squad.order(n, "follow", true)) end }
                out[#out + 1] = { text = T("wheel_stay"), icon = "all_stay", run = function() tell(n, Squad.order(n, "stay", true)) end }
                out[#out + 1] = { text = T("wheel_choose"), detail = m.name, icon = "choose", menu = members(n) }
            end
            out[#out + 1] = {
                text = T("wheel_post", m.name), icon = "post", off = not CC.getBase() and TC("Msg_NeedBaseFirst") or nil,
                run = function() tell(n, LXCC.as(n, CC.addGuardPostHere)) end,
            }
            out[#out + 1] = { text = T("wheel_items", m.name), icon = "items", run = function() LXCC.Window.show(n, "Inventory") end }
            return out
        end)
    end
end

-- =====================================================================
-- La rueda
-- =====================================================================

-- El centro muestra un renglon por cada salto de linea, y el agujero mide lo mismo que el aro.
local function lines(self, message) return table.concat(LXCC.Window.wrap(message, self.lxOuter - 24, UIFont.Medium), "\n") end

function Wheel:refill()
    local depth = #self.stack
    self.actions = self.stack[depth]()
    if depth > 1 then self.actions[#self.actions + 1] = { text = T("hint_back"), icon = "return", run = false } end
    self:clear()
    for _, action in ipairs(self.actions) do
        local more, name = action.off or action.detail, lines(self, action.text)
        self:addSlice(more and name .. "\n" .. lines(self, more) or name, icon(action.icon, action.off ~= nil))
    end
end

function Wheel:back()
    if #self.stack <= 1 then return self:undisplay() end
    table.remove(self.stack)
    self:refill()
end

-- index desde 1; 0 es que no hay nada marcado.
function Wheel:pick(index)
    local action = self.actions[index]
    if not action or action.off then return end
    if action.run == false then return self:back() end
    if action.menu then
        self.stack[#self.stack + 1] = action.menu
        return self:refill()
    end
    if action.stay then -- elegir a otro vuelve al primer nivel, ya con su nombre
        action.run()
        return self:back()
    end
    self:undisplay()
    if not self.player:isDead() then LXCC.try("rueda", action.run) end
end

function Wheel:onMouseDown(x, y)
    if self.joyfocus then return end
    local index = self.javaObject:getSliceIndexFromMouse(x, y) + 1
    if index > 0 then self:pick(index) else self:undisplay() end
end

function Wheel:onJoypadDown(button, joypadData)
    if button == Joypad.AButton then
        self:pick(self.javaObject:getSliceIndexFromJoypad(joypadData.id) + 1)
    elseif button == Joypad.BButton then
        self:back()
    end
end

function Wheel:onJoypadButtonReleased(button, joypadData)
    if button ~= Joypad.DPadUp and button ~= Joypad.DPadDown then return end
    local index = self.javaObject:getSliceIndexFromJoypad(joypadData.id) + 1
    if index > 0 then self:pick(index) else self:undisplay() end
end

-- El del juego suelta el mando solo si ya lo habia tomado; aca puede abrirse y cerrarse en el mismo cuadro.
function Wheel:undisplay()
    ISRadialMenu.undisplay(self)
    local pad = JoypadState.players[self.playerNum + 1]
    if pad and pad.focus == self then pad.focus = nil end
end

function Wheel.open(player)
    local num = player:getPlayerNum()
    if player:isDead() then return end
    -- Con tres o cuatro jugadores cada parte tiene la mitad de alto.
    local outer = math.min(OUTER, math.floor(getPlayerScreenHeight(num) / 2) - 4)
    local wheel = wheels[num]
    if not wheel or wheel.lxOuter ~= outer then
        if wheel and wheel:isReallyVisible() then wheel:undisplay() end
        wheel = Wheel:new(0, 0, math.floor(outer / 2), outer, num)
        wheel.lxOuter = outer
        wheel:initialise()
        wheel:instantiate()
        wheels[num] = wheel
    end
    local vanilla = getPlayerRadialMenu(num)
    if vanilla and vanilla:isReallyVisible() then vanilla:undisplay() end
    wheel.player, wheel.stack = player, { root(player) }
    wheel:refill()
    wheel:center()
    wheel:addToUIManager()
    if JoypadState.players[num + 1] then
        setJoypadFocus(num, wheel)
        player:setJoypadIgnoreAimUntilCentered(true)
    end
end

function Wheel.visible(num)
    local wheel = wheels[num]
    return wheel ~= nil and wheel:isReallyVisible()
end

-- =====================================================================
-- Entradas
-- =====================================================================

-- El de gestos: solo en el primer nivel.
local fillMenu = ISEmoteRadialMenu.fillMenu
function ISEmoteRadialMenu:fillMenu(submenu, ...)
    fillMenu(self, submenu, ...)
    if submenu then return end
    getPlayerRadialMenu(self.playerNum):addSlice("Companion Command", icon("cc"), Wheel.open, self.character)
end

local function onKey(key)
    if key == 0 or key ~= LXCC.cfg.key or getGameSpeed() == 0 then return end
    local player = LXCC.alive(0)
    if not player then return end
    if Wheel.visible(0) then wheels[0]:undisplay()
    elseif LXCC.Window.isOpen(0) then LXCC.Window.open[0]:close()
    else Wheel.open(player) end
end

Events.OnKeyPressed.Add(onKey)
Events.OnGameStart.Add(function() wheels = {} end)

return Wheel
