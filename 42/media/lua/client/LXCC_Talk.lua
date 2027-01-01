--[[
    LX_SPLITSCREEN_GAMEPAD_CompanionCommand - escribir un apodo.
    Con mando, el teclado en pantalla del juego, angostado para entrar en la parte de ese jugador. Con teclado, el
    cuadro de texto comun.
]]

require "LXCC_Core"
if not LXCC.ready() then return end
require "ISUI/ISTextBox"
require "ISUI/ISTextEntryBox"
require "LXCC_Window"

local CC = CompanionCommand
local T = LXCC.text
local PAD = 10
local Talk = {}
LXCC.Talk = Talk

local Box = ISPanelJoypad:derive("LXCC_TalkBox")

function Box:createChildren()
    local font = getTextManager():getFontHeight(UIFont.Small)
    self.entry = ISTextEntryBox:new(self.ask.text or "", PAD, PAD + font + 6, self.width - PAD * 2, font + 8)
    self.entry:initialise()
    self.entry:instantiate()
    self:addChild(self.entry)
end

function Box:prerender()
    ISPanelJoypad.prerender(self)
    self:drawText(self.ask.title, PAD, PAD, 1, 0.9, 0.88, 1, UIFont.Small)
end

local OVERRIDES = { "accept", "hide", "setX", "setY" }

local function squeeze(osk, width)
    local k, was = width / osk.width, {}
    if k >= 1 then return was end
    local function narrow(element)
        local x, w = element:getX(), element:getWidth()
        was[#was + 1] = { element, x, w }
        element:setX(math.floor(x * k))
        element:setWidth(math.floor(w * k))
    end
    for _, key in pairs(osk.keyPanel:getChildren()) do narrow(key) end
    narrow(osk.keyPanel)
    narrow(osk.entry)
    narrow(osk)
    return was
end

local function finish(box, osk)
    for _, name in ipairs(OVERRIDES) do osk[name] = nil end
    for _, was in ipairs(box.keys) do
        was[1]:setX(was[2])
        was[1]:setWidth(was[3])
    end
    local text = box.send and box.entry:getText() or nil
    box.entry:unfocus()
    box:setVisible(false)
    box:removeFromUIManager()
    Talk.box = nil
    local back = box.ask.back
    if back then back.talk = nil end
    setJoypadFocus(box.num, back and LXCC.Window.open[box.num] == back and back or nil)
    if text then box.ask.done(text) end
end

-- ask: title, text, done(texto), back (la ventana a la que vuelve el mando).
local function withPad(num, ask, joypadData)
    if Talk.box or OnScreenKeyboard.IsVisible() then return false, T("keyboard_busy") end
    local left, top, w, h = LXCC.Window.viewport(num)
    local font = getTextManager():getFontHeight(UIFont.Small)
    local width = math.min(560, w - 40)
    local box = Box:new(left + math.floor((w - width) / 2), top + 50, width, font * 2 + PAD * 2 + 16)
    box.num, box.ask = num, ask
    box.backgroundColor = { r = 0.1, g = 0.06, b = 0.06, a = 0.96 }
    box:initialise()
    box:instantiate()
    box:addToUIManager()
    Talk.box = box

    local osk = OnScreenKeyboard.Show(num, box.entry, joypadData)
    box.keys = squeeze(osk, w - 8)
    osk.accept = function(o)
        box.send = true
        ISOnScreenKeyboard.accept(o)
    end
    osk.hide = function(o)
        ISOnScreenKeyboard.hide(o)
        finish(box, o)
    end
    local full = getCore():getScreenHeight() -- el juego lo centra en la pantalla entera
    osk.setX = function(o) ISUIElement.setX(o, math.max(0, math.min(getCore():getScreenWidth() - o.width, left + (w - o.width) / 2))) end
    osk.setY = function(o, y) ISUIElement.setY(o, y - full + top + h) end
    osk.prevFocus = box
    joypadData.focus = osk
    if ask.back then ask.back.talk = function() if Talk.box == box then osk:hide() end end end
end

local function withKeys(num, ask)
    local left, top, w, h = LXCC.Window.viewport(num)
    local width, height = math.min(420, w - 40), 140
    local function done(_, button)
        if button.internal == "OK" then ask.done(button.parent.entry:getText()) end
    end
    local modal = ISTextBox:new(left + math.floor((w - width) / 2), top + math.floor((h - height) / 2), width, height, ask.title, ask.text or "", nil, done, num)
    modal:initialise()
    modal:addToUIManager()
    modal.entry:focus()
end

function Talk.open(num, ask)
    local joypadData = getJoypadData(num)
    if joypadData then return withPad(num, ask, joypadData) end
    return withKeys(num, ask)
end

function Talk.rename(w, n, key)
    local m = CC.members[key]
    if not m then return false, T("out_of_reach") end
    return Talk.open(n, {
        title = T("name_ask", m.name), text = m.name, back = w,
        done = function(text)
            local ok, message = LXCC.as(n, function()
                if not LXCC.select(n, key) then return false, T("out_of_reach") end
                return CC.setCustomName(text)
            end)
            LXCC.changed()
            if LXCC.Window.open[n] == w then w:say(ok, message) else LXCC.notify(n, message, not ok) end
        end,
    })
end

return Talk
