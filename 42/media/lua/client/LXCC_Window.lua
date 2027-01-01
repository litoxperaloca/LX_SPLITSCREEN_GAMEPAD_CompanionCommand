--[[
    LX_SPLITSCREEN_GAMEPAD_CompanionCommand - la ventana, una por jugador y dentro de su parte de la pantalla.

    La del original mide 960x650, es una sola, se maneja con mouse y se abre en el medio de la pantalla. Esta es una
    lista de renglones, igual con mando y con mouse. Que dice cada renglon lo arma LXCC_Pages:
      { id, text, right, color, tip, icon, bar, off, run }          A o clic
      { ..., prev, next }                                          cruceta a los lados, o clic en las flechas
      { ..., x, xText, xConfirm, y, yText }                        otra cosa para hacer con X o con Y
    confirm: pide que se apriete dos veces. La lista puede traer x, y, tip y every (ms) para todos los renglones.
    Un renglon sin run ni next es solo para leer.
]]

require "LXCC_Core"
if not LXCC.ready() then return end
require "ISUI/ISPanelJoypad"
require "LXCC_Jobs"

local T = LXCC.text
local SMALL, MEDIUM = UIFont.Small, UIFont.Medium
local PAD, WIDTH, HEIGHT = 10, 640, 690
local REBUILD_MS, STATUS_MS, ARMED_MS = 1000, 8000, 6000

local COLORS = {
    text = { 0.9, 0.9, 0.9 }, dim = { 0.62, 0.62, 0.62 }, good = { 0.55, 0.85, 0.55 }, bad = { 0.95, 0.45, 0.4 }, warn = { 0.95, 0.78, 0.4 },
    title = { 0.95, 0.4, 0.38 },
}

local Window = ISPanelJoypad:derive("LXCC_Window")
LXCC.Window = Window
Window.open = {} -- jugador -> ventana

-- =====================================================================
-- Texto
-- =====================================================================

local function measure(font, text) return getTextManager():MeasureStringX(font, text) end
local function heightOf(font) return getTextManager():getFontHeight(font) end

-- Lo que entra en ese ancho, con puntos suspensivos.
local function fit(text, width, font)
    text = tostring(text or "")
    if width <= 0 then return "" end
    if measure(font, text) <= width then return text end
    local low, high = 0, string.len(text)
    while low < high do
        local middle = math.ceil((low + high) / 2)
        if measure(font, string.sub(text, 1, middle) .. "...") <= width then low = middle else high = middle - 1 end
    end
    return string.sub(text, 1, low) .. "..."
end
Window.fit = fit

local function wrap(text, width, font, most)
    local out, line = {}, ""
    for word in string.gmatch(tostring(text or ""), "%S+") do
        local longer = line == "" and word or line .. " " .. word
        if line ~= "" and measure(font, longer) > width then
            out[#out + 1] = line
            line = word
        else
            line = longer
        end
    end
    if line ~= "" then out[#out + 1] = line end
    if most and #out > most then
        out[most] = fit(out[most] .. " " .. out[most + 1], width, font)
        for i = most + 1, #out do out[i] = nil end
    end
    return out
end
Window.wrap = wrap

-- La parte de la pantalla de ese jugador.
function Window.viewport(num)
    return getPlayerScreenLeft(num), getPlayerScreenTop(num), getPlayerScreenWidth(num), getPlayerScreenHeight(num)
end

function Window.hasPad(num) return getJoypadData(num) ~= nil end

-- =====================================================================
-- Abrir y cerrar
-- =====================================================================

function Window.isOpen(num)
    local w = Window.open[num]
    return w ~= nil and w:isReallyVisible()
end

function Window.show(num, tab, page)
    if not LXCC.alive(num) then return nil end
    local w = Window.open[num]
    if not w then
        local left, top, vw, vh = Window.viewport(num)
        local width, height = math.min(WIDTH, vw - 16), math.min(HEIGHT, vh - 16)
        w = Window:new(left + math.floor((vw - width) / 2), top + math.floor((vh - height) / 2), width, height)
        w.num = num
        w.playerNum = num
        w.disableJoypadNavigation = true -- RB cambia de solapa, no abre la navegacion del juego
        w.backgroundColor = { r = 0.06, g = 0.06, b = 0.065, a = 0.94 }
        w.borderColor = { r = 0.55, g = 0.12, b = 0.12, a = 1 }
        w.moveWithMouse = true
        w.pages, w.focus, w.scroll, w.hover, w.tabAt = {}, 1, 0, nil, {}
        w:initialise()
        w:instantiate()
        w:setWantKeyEvents(false)
        Window.open[num] = w
        w:addToUIManager()
    end
    w:go(tab or w.tab or LXCC.Pages.TABS[1], page)
    w:bringToTop()
    if Window.hasPad(num) then setJoypadFocus(num, w) end
    return w
end

function Window:close()
    Window.open[self.num] = nil
    if self.talk then self.talk() end
    self:setVisible(false)
    self:removeFromUIManager()
    if getJoypadFocus(self.num) == self then setJoypadFocus(self.num, nil) end
end

function Window.toggle(num)
    if Window.isOpen(num) then Window.open[num]:close() else Window.show(num) end
end

function Window:go(tab, page)
    if tab ~= self.tab or page then self.pages = {} end
    if page then self.pages[1] = page end
    self.tab, self.focus, self.scroll, self.armed = tab, 1, 0, nil
    self:rebuild(true)
end

-- Una pagina adentro de la solapa: build(w, n) devuelve los renglones y el titulo.
function Window:push(build)
    self.pages[#self.pages + 1] = { build = build, focus = self.focus, scroll = self.scroll }
    self.focus, self.scroll, self.armed = 1, 0, nil
    self:rebuild(true)
end

function Window:back()
    local page = table.remove(self.pages)
    if not page then return self:close() end
    self.focus, self.scroll, self.armed = page.focus or 1, page.scroll or 0, nil
    self:rebuild()
    self.focus = math.min(page.focus or 1, math.max(1, #self.rows))
    self:settle(0)
end

-- =====================================================================
-- Renglones
-- =====================================================================

local function selectable(row) return row.run ~= nil or row.next ~= nil end

function Window:layout()
    local small, medium = heightOf(SMALL), heightOf(MEDIUM)
    self.headH = medium + 12
    self.tabH = small + 8
    self.rowH = small + 7
    self.listY = self.headH + self.tabH * 2 + 6
    self.footH = small * 4 + 18
    self.visible = math.max(1, math.floor((self.height - self.listY - self.footH) / self.rowH))
end

function Window:rebuild(fresh)
    self:layout()
    local held = not fresh and self.rows and self.rows[self.focus]
    local page = self.pages[#self.pages]
    local build = page and page.build or LXCC.Pages[self.tab]
    local ok, rows, title = pcall(LXCC.as, self.num, build, self, self.num)
    if not ok then
        LXCC.log("ventana, " .. tostring(self.tab) .. ": " .. tostring(rows))
        rows, title = { { id = "error", text = T("page_error"), color = "bad" } }, nil
    end
    self.rows, self.title = rows, title or LXCC.Pages.title(self.tab)
    self.builtAt, self.version = getTimestampMs(), LXCC.version

    local inner = self.width - PAD * 2 - 8
    for _, row in ipairs(rows) do
        local color = COLORS[row.color or "text"] or COLORS.text
        row.rgb = row.off and COLORS.dim or color
        local left = row.icon and self.rowH or 0
        local right = row.right and fit(row.right, inner * 0.62, SMALL) or nil
        row.showRight = right
        row.show = fit(row.text, inner - left - (right and measure(SMALL, right) + 14 or 0) - (row.next and 34 or 0), row.head and MEDIUM or SMALL)
    end
    -- El foco sigue en el mismo renglon aunque la lista haya cambiado.
    if held then
        for i, row in ipairs(rows) do
            if row.id == held.id then self.focus = i; break end
        end
    end
    self.focus = math.max(1, math.min(self.focus, math.max(1, #rows)))
    self:settle(0)
end

-- Lleva el foco a un renglon que se pueda usar, hacia by; si no hay, mueve la lista.
function Window:settle(by)
    local rows, count = self.rows, #self.rows
    if count == 0 then return end
    local i, any = self.focus + by, false
    for _, row in ipairs(rows) do if selectable(row) then any = true; break end end
    if any then
        local way = by < 0 and -1 or 1
        i = math.max(1, math.min(count, i))
        local from = i
        while rows[i] and not selectable(rows[i]) do i = i + way end
        if not rows[i] then
            i = from
            while rows[i] and not selectable(rows[i]) do i = i - way end
        end
        self.focus = i or self.focus
        -- Se ve tambien lo que hay arriba del primero que se puede elegir.
        local first = self.focus
        while rows[first - 1] and not selectable(rows[first - 1]) do first = first - 1 end
        if self.focus - first >= self.visible then first = self.focus end
        if first <= self.scroll then self.scroll = first - 1 end
        if self.focus > self.scroll + self.visible then self.scroll = self.focus - self.visible end
    else
        self.scroll = self.scroll + by
    end
    self.scroll = math.max(0, math.min(self.scroll, math.max(0, count - self.visible)))
end

function Window:say(ok, text)
    if text == nil or text == "" then return end
    self.status, self.statusBad, self.statusAt = tostring(text), ok == false, getTimestampMs()
end

-- Corre la accion de un renglon; lo que devuelve (bien, texto) va a la linea de estado.
function Window:act(fn, row)
    if not fn then return end
    if row and row.off then
        if type(row.off) == "string" then self:say(false, row.off) end
        return
    end
    -- Lo que no se puede deshacer pide que se apriete dos veces.
    local now = getTimestampMs()
    if row and row.confirm and fn == row.run and (self.armed ~= row.id or now - self.armedAt > ARMED_MS) then
        self.armed, self.armedAt = row.id, now
        return self:say(false, T("again"))
    end
    self.armed = nil
    local ok, done, text = pcall(LXCC.as, self.num, fn, self, self.num)
    if not ok then
        LXCC.log("ventana, accion: " .. tostring(done))
        done, text = false, T("page_error")
    end
    if Window.open[self.num] ~= self then return end
    if done ~= nil then self:say(done, text) end
    self:rebuild()
end

function Window:side(row)
    local x = { id = row.id .. "#x", run = row.x, confirm = row.xConfirm }
    self:act(x.run, x)
end

-- =====================================================================
-- Mando
-- =====================================================================

function Window:tabBy(by)
    local tabs = LXCC.Pages.TABS
    for i, tab in ipairs(tabs) do
        if tab == self.tab then
            self.status = nil
            return self:go(tabs[LXCC.step(i, by, #tabs)])
        end
    end
end

function Window:focused() return self.rows[self.focus] end

function Window:onJoypadDown(button)
    local row = self:focused()
    if button == Joypad.AButton then
        if row then self:act(row.run or row.next, row) end
    elseif button == Joypad.BButton then self:back()
    elseif button == Joypad.LBumper then self:tabBy(-1)
    elseif button == Joypad.RBumper then self:tabBy(1)
    elseif button == Joypad.XButton then
        if row and row.x then self:side(row) elseif self.rows.x then self:act(self.rows.x) end
    elseif button == Joypad.YButton then
        if row and row.y then self:act(row.y, { id = row.id .. "#y" }) elseif self.rows.y then self:act(self.rows.y) end
    end
end

function Window:onJoypadDirUp() self.armed = nil; self:settle(-1) end
function Window:onJoypadDirDown() self.armed = nil; self:settle(1) end

local PAGE = 8
function Window:onJoypadDirLeft()
    local row = self:focused()
    if row and row.prev then self:act(row.prev, row) else self:settle(-PAGE) end
end
function Window:onJoypadDirRight()
    local row = self:focused()
    if row and row.next then self:act(row.next, row) else self:settle(PAGE) end
end

function Window:onJoypadButtonReleased() end

-- El mando se desconecto: no dejar la ventana esperandolo.
function Window:onJoypadBeforeDeactivate() self:close() end

-- =====================================================================
-- Mouse
-- =====================================================================

function Window:rowAt(y)
    local i = math.floor((y - self.listY) / self.rowH) + 1
    if y < self.listY or i > self.visible then return nil end
    return self.rows[i + self.scroll] and i + self.scroll or nil
end

function Window:tabIndexAt(x, y)
    if y < self.headH or y >= self.headH + self.tabH * 2 then return nil end
    local column = math.floor((x - PAD) / ((self.width - PAD * 2) / 4))
    if column < 0 or column > 3 then return nil end
    return math.floor((y - self.headH) / self.tabH) * 4 + column + 1
end

function Window:onMouseDown(x, y)
    self:bringToTop()
    if y < self.headH then
        if x > self.width - self.headH then return self:close() end
        return ISPanelJoypad.onMouseDown(self, x, y)
    end
    local tab = self:tabIndexAt(x, y)
    if tab then
        self.status = nil
        self.pages = {} -- tocar la misma solapa vuelve a su lista
        if LXCC.Pages.TABS[tab] then self:go(LXCC.Pages.TABS[tab]) end
        return
    end
    local i = self:rowAt(y)
    local row = i and self.rows[i]
    if not row or not selectable(row) then return end
    self.focus = i
    if row.y and isShiftKeyDown() then return self:act(row.y, { id = row.id .. "#y" }) end
    if row.prev and x < self.width - PAD - 26 and x >= self.width - PAD - 60 - (row.showRight and measure(SMALL, row.showRight) or 0) then
        return self:act(row.prev, row)
    end
    self:act(row.run or row.next, row)
end

-- Con el boton derecho, lo que con mando es X.
function Window:onRightMouseDown(x, y)
    local i = self:rowAt(y)
    local row = i and self.rows[i]
    if row and row.x then
        self.focus = i
        self:side(row)
    end
end

function Window:onMouseMove(dx, dy)
    ISPanelJoypad.onMouseMove(self, dx, dy)
    self.hover = self:rowAt(self:getMouseY())
end
function Window:onMouseMoveOutside(dx, dy)
    ISPanelJoypad.onMouseMoveOutside(self, dx, dy)
    self.hover = nil
end
function Window:onMouseWheel(del)
    self.scroll = math.max(0, math.min(self.scroll + del * 3, math.max(0, #self.rows - self.visible)))
    return true
end

-- Que no se vaya de la parte de la pantalla de ese jugador.
local function keepInside(self)
    local left, top, vw, vh = Window.viewport(self.num)
    self:setX(math.max(left, math.min(self.x, left + vw - self.width)))
    self:setY(math.max(top, math.min(self.y, top + vh - self.height)))
end
function Window:onMouseUp(x, y)
    ISPanelJoypad.onMouseUp(self, x, y)
    keepInside(self)
end
function Window:onMouseUpOutside(x, y)
    ISPanelJoypad.onMouseUpOutside(self, x, y)
    keepInside(self)
end

-- =====================================================================
-- Dibujo
-- =====================================================================

function Window:update()
    if not LXCC.alive(self.num) then return self:close() end
    local left, top, vw, vh = Window.viewport(self.num)
    if self.width > vw or self.height > vh or self.x < left or self.y < top or self.x + self.width > left + vw or self.y + self.height > top + vh then
        -- Entro o salio otro jugador, o cambio la resolucion.
        self:setWidth(math.min(WIDTH, vw - 16))
        self:setHeight(math.min(HEIGHT, vh - 16))
        keepInside(self)
        self:rebuild()
    end
    local now = getTimestampMs()
    if self.version ~= LXCC.version or now - self.builtAt > (self.rows.every or REBUILD_MS) then self:rebuild() end
    local news, at, bad = LXCC.news(self.num)
    if at > (self.statusAt or 0) and now - at < 4000 then self:say(not bad, news) end
end

local function hint(self, x, y, size, texture, label)
    if texture then self:drawTextureScaledAspect(texture, x, y, size, size, 1, 1, 1, 1) end
    self:drawText(label, x + size + 4, y, 0.8, 0.8, 0.8, 1, SMALL)
    return x + size + 4 + measure(SMALL, label) + 12
end

function Window:drawRow(row, i, y)
    local h, w = self.rowH, self.width
    local pad = self.joyfocus ~= nil
    if selectable(row) then
        if i == self.focus and (pad or not self.hover) then
            self:drawRect(PAD, y, w - PAD * 2, h - 2, 0.55, 0.5, 0.1, 0.1)
            self:drawRectBorder(PAD, y, w - PAD * 2, h - 2, 0.9, 0.95, 0.35, 0.3)
        elseif i == self.hover and not pad then
            self:drawRect(PAD, y, w - PAD * 2, h - 2, 0.45, 0.45, 0.14, 0.14)
        else
            self:drawRect(PAD, y, w - PAD * 2, h - 2, 0.5, 0.14, 0.14, 0.15)
        end
    end
    if row.bar then
        local good = row.bar > 0.6 and COLORS.good or row.bar > 0.3 and COLORS.warn or COLORS.bad
        self:drawRect(PAD, y + h - 5, math.floor((w - PAD * 2) * math.max(0, math.min(1, row.bar))), 3, 0.9, good[1], good[2], good[3])
    end
    local x, c, ty = PAD + 6, row.rgb, y + 2
    if row.icon then
        self:drawTextureScaledAspect(row.icon, x - 2, y + 1, h - 4, h - 4, row.off and 0.4 or 1, 1, 1, 1)
        x = x + h
    end
    self:drawText(row.show, x, row.head and y - 1 or ty, c[1], c[2], c[3], 1, row.head and MEDIUM or SMALL)
    local edge = w - PAD - 6
    if row.next then
        self:drawTextRight(">", edge, ty, 0.95, 0.5, 0.45, row.off and 0.3 or 1, SMALL)
        edge = edge - 16
    end
    if row.showRight then
        self:drawTextRight(row.showRight, edge, ty, c[1], c[2], c[3], 0.9, SMALL)
        edge = edge - measure(SMALL, row.showRight) - 6
    end
    if row.prev then self:drawTextRight("<", edge, ty, 0.95, 0.5, 0.45, row.off and 0.3 or 1, SMALL) end
end

function Window:prerender()
    ISPanelJoypad.prerender(self)
    if not self.rows then return end
    local small = heightOf(SMALL)
    -- Titulo
    self:drawRect(0, 0, self.width, self.headH, 0.9, 0.16, 0.05, 0.05)
    self:drawText(fit(self.title, self.width - 200, MEDIUM), PAD, 6, 1, 0.92, 0.9, 1, MEDIUM)
    local p = getSpecificPlayer(self.num)
    local who = p and p:getDescriptor():getForename() or ""
    self:drawTextRight(who, self.width - self.headH - 4, 8, 0.75, 0.7, 0.68, 1, SMALL)
    self:drawTextCentre("X", self.width - self.headH / 2, 8, 0.95, 0.5, 0.45, 1, SMALL)
    -- Solapas
    local tw = (self.width - PAD * 2) / 4
    for i, tab in ipairs(LXCC.Pages.TABS) do
        local x, y = PAD + ((i - 1) % 4) * tw, self.headH + math.floor((i - 1) / 4) * self.tabH
        local on = tab == self.tab
        self:drawRect(x + 1, y + 1, tw - 2, self.tabH - 2, on and 0.9 or 0.5, on and 0.45 or 0.16, 0.08, 0.08)
        self.tabText = self.tabText or {}
        self.tabText[i] = self.tabText[i] or fit(LXCC.Pages.title(tab), tw - 8, SMALL)
        self:drawTextCentre(self.tabText[i], x + tw / 2, y + 3, on and 1 or 0.75, on and 0.95 or 0.72, on and 0.92 or 0.7, 1, SMALL)
    end
    -- Renglones
    for i = self.scroll + 1, math.min(#self.rows, self.scroll + self.visible) do
        self:drawRow(self.rows[i], i, self.listY + (i - self.scroll - 1) * self.rowH)
    end
    if #self.rows > self.visible then
        local track = self.visible * self.rowH
        local size = math.max(14, track * self.visible / #self.rows)
        local at = (track - size) * self.scroll / math.max(1, #self.rows - self.visible)
        self:drawRect(self.width - 6, self.listY + at, 3, size, 0.9, 0.7, 0.25, 0.22)
    end
    -- Pie: ayuda del renglon, estado y botones
    local y = self.height - self.footH + 4
    self:drawRect(PAD, y - 3, self.width - PAD * 2, 1, 0.8, 0.5, 0.12, 0.12)
    local row = self.rows[self.hover or self.focus]
    local tip = row and row.tip or self.rows.tip
    if tip ~= self.tipFor then self.tipFor, self.tipLines = tip, tip and wrap(tip, self.width - PAD * 2, SMALL, 2) or {} end
    for i, line in ipairs(self.tipLines or {}) do self:drawText(line, PAD, y + (i - 1) * small, 0.72, 0.72, 0.72, 1, SMALL) end
    if self.status and getTimestampMs() - self.statusAt < STATUS_MS then
        local c = self.statusBad and COLORS.bad or COLORS.good
        if self.statusFor ~= self.status then self.statusFor, self.statusShow = self.status, fit(self.status, self.width - PAD * 2, SMALL) end
        self:drawText(self.statusShow, PAD, y + small * 2 + 2, c[1], c[2], c[3], 1, SMALL)
    end
    self:drawHints(y + small * 3 + 6, small)
end

function Window:drawHints(y, size)
    if not Window.hasPad(self.num) then
        self:drawText(T("hint_mouse"), PAD, y, 0.55, 0.55, 0.55, 1, SMALL)
        return
    end
    local row, tex, x = self:focused() or {}, Joypad.Texture, PAD
    if row.run or row.next then x = hint(self, x, y, size, tex.AButton, row.aText or self.rows.aText or T("hint_a")) end
    local xText = row.x and row.xText or not row.x and self.rows.x and self.rows.xText
    if xText then x = hint(self, x, y, size, tex.XButton, xText) end
    local yText = row.y and row.yText or not row.y and self.rows.y and self.rows.yText
    if yText then x = hint(self, x, y, size, tex.YButton, yText) end
    x = hint(self, x, y, size, tex.BButton, T(#self.pages > 0 and "hint_back" or "hint_close"))
    hint(self, x, y, size, tex.LBumper, "")
    hint(self, x + size + 2, y, size, tex.RBumper, T("hint_tabs"))
end

-- Con otra partida, o en el menu, ninguna queda de la anterior.
Events.OnGameStart.Add(function() Window.open = {} end)
Events.OnMainMenuEnter.Add(function() Window.open = {} end)

return Window
