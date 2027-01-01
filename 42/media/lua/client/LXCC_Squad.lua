--[[
    LX_SPLITSCREEN_GAMEPAD_CompanionCommand - la vuelta de cada recluta y las ordenes.

    El original procesaba a todos en el mismo cuadro, cada 12 cuadros. Aca a cada uno le toca cada 200 ms, repartidos,
    y va mas o menos igual de rapido a 20 cuadros por segundo que a 60.
]]

require "LXCC_Core"
if not LXCC.ready() then return end
require "LXCC_Players"

local CC = CompanionCommand
local T = LXCC.text
local Squad = {}
LXCC.Squad = Squad

local function flat(ax, ay, bx, by)
    local dx, dy = ax - bx, ay - by
    return math.sqrt(dx * dx + dy * dy)
end

local function send(m)
    local b, g = CC.getBrain(m.npc), CC.getGroupInfo(LXCC.player())
    if not b or not b.id then return end
    CC.netSend("State", {
        id = b.id, role = m.role, stance = m.stance, command = m.command, formation = m.formation, lootFilter = m.lootFilter,
        combatStyle = m.combatStyle, groupKey = g.key, groupName = g.name, groupKind = g.kind,
    })
end

-- =====================================================================
-- Ordenes
-- =====================================================================

local function leavePost(m, b)
    m.guardPostId, m._guardHolding, m._guardCombatCooldown = nil, nil, 0
    b.ccGuardPostId = nil
end

local function stay(m, b)
    local z = m.npc
    m.command, b.ccCommand = "stay", "stay"
    m.anchorX, m.anchorY, m.anchorZ = z:getX(), z:getY(), z:getZ()
    b.ccAnchorX, b.ccAnchorY, b.ccAnchorZ = m.anchorX, m.anchorY, m.anchorZ
    m._lootMission, m._treat, m._ccMove, m._playerRescueTicks = nil, nil, nil, 0
    m.autoState = "ON WATCH"
    Bandit.ClearTasks(z)
    Bandit.SetProgram(z, "CCStay", {})
    Bandit.ForceStationary(z, true)
end

local function follow(m, b, p)
    local z = m.npc
    m.command, b.ccCommand = "auto", "auto"
    m.regroupComplete, m._ccMove, m._baseWait, m._restCycles = false, nil, nil, nil
    m.autoState = "REGROUPING"
    b.master = CC.playerId(p)
    Bandit.ClearTasks(z)
    Bandit.ForceStationary(z, false)
    Bandit.SetProgram(z, "Companion", {})
end

local function give(m, what, p)
    local b = CC.getBrain(m.npc)
    if not b or not CC.canControl(m) then return false end
    leavePost(m, b)
    if what == "stay" then stay(m, b) else follow(m, b, p) end
    CC.syncBrain(m.npc, {
        program = b.program, master = b.master, ccCommand = b.ccCommand,
        ccAnchorX = b.ccAnchorX, ccAnchorY = b.ccAnchorY, ccAnchorZ = b.ccAnchorZ,
    })
    LXCC.remember(m)
    send(m)
    return true
end

-- what: "stay" o "follow". all: la cuadrilla entera; si no, el elegido.
function Squad.order(n, what, all)
    return LXCC.as(n, function()
        local p = LXCC.player()
        if not p then return false, "" end
        local done, last = 0, nil
        for _, m in ipairs(all and CC.getMemberList() or { CC.selected() }) do
            if give(m, what, p) then done, last = done + 1, m end
        end
        LXCC.changed()
        if done == 0 then return false, getText("UI_CC_Msg_NoSelected") end
        if all then return true, T(what == "stay" and "all_stay_done" or "all_follow_done", done) end
        return true, T(what == "stay" and "stay_done" or "follow_done", last.name)
    end)
end

-- El del medio de la rueda: si se quedo, que siga; si sigue, que se quede.
function Squad.holding(m) return m ~= nil and (m.command == "stay" or m.guardPostId ~= nil) end

-- Elige uno si no hay elegido: el original dejaba todo apagado hasta hacer clic en la lista.
function Squad.chosen(n)
    local m = LXCC.selected(n)
    if m and m.npc and not m.npc:isDead() then return m end
    local first = LXCC.as(n, CC.getMemberList)[1]
    if first then LXCC.select(n, first.key) end
    return first
end

function Squad.cycle(n, by)
    local list, m = LXCC.as(n, CC.getMemberList), Squad.chosen(n)
    if #list < 2 then return m end
    for i, other in ipairs(list) do
        if other == m then
            m = list[LXCC.step(i, by, #list)]
            break
        end
    end
    LXCC.select(n, m.key)
    LXCC.changed()
    return m
end

-- =====================================================================
-- Lo que agregan los parches de CC_Autonomy
-- =====================================================================

local RESCUE_FAR = 15

-- El que tiene orden de quedarse, o un puesto, sale a ayudar solo si esta cerca. El original lo hacia cruzar el mapa.
function LXCC.mayRescue(m, p)
    if m.command ~= "stay" and not (m.role == "guard" and m.guardPostId) then return true end
    local z = m.npc
    if flat(z:getX(), z:getY(), p:getX(), p:getY()) <= RESCUE_FAR and math.abs(z:getZ() - p:getZ()) < 1 then return true end
    m._playerRescueTicks = 0
    return false
end

-- Quedarse: el original lo clavaba al piso en cada vuelta, tambien con un zombi al lado, y despues de un rescate se
-- quedaba donde hubiera terminado.
function LXCC.holdStill(m)
    local z, b = m.npc, CC.getBrain(m.npc)
    if not b then return end
    local ax, ay = b.ccAnchorX or z:getX(), b.ccAnchorY or z:getY()
    if LXCC.Threat.hostileNear(z, 7) then
        m.autoState = "GUARDING"
        return
    end
    if flat(z:getX(), z:getY(), ax, ay) > 1.6 and b.program and b.program.name == "CCStay" then
        if b.program.stage ~= "Return" then b.program.stage = "Return" end
        Bandit.ForceStationary(z, false)
        m.autoState = "REGROUPING"
        return
    end
    Bandit.ForceStationary(z, true)
    m.autoState = "ON WATCH"
end

local SEAT_NEAR = 15

-- Un asiento para este recluta, sin dejar a pie a otro jugador que este por subir.
function LXCC.seatFree(m, p, vehicle)
    if not LXCC.cfg.seats then return true end
    local waiting = 0
    for n = 0, LXCC.MAX - 1 do
        local other = LXCC.alive(n)
        if other and other ~= p and not other:getVehicle() and math.abs(other:getZ() - p:getZ()) < 1
            and flat(other:getX(), other:getY(), p:getX(), p:getY()) <= SEAT_NEAR then waiting = waiting + 1 end
    end
    if waiting == 0 then return true end
    local free = 0
    for seat = 1, vehicle:getMaxPassengers() - 1 do
        if vehicle:isSeatInstalled(seat) and not vehicle:isSeatOccupied(seat) then free = free + 1 end
    end
    return free > waiting
end

-- Donde reaparece uno que quedo muy lejos: un lugar libre, no cualquier casilla.
function LXCC.nextTo(p)
    return CC.findSafeSpawnSquare(p:getX() + 2, p:getY() + 2, p:getZ(), 6)
end

local AMMO_MS = 1500
function LXCC.ammoTurn(m)
    local now = getTimestampMs()
    if now < (m.lxAmmoAt or 0) then return false end
    m.lxAmmoAt = now + AMMO_MS
    return true
end

-- Alguien de esta cuadrilla va camino a su puesto? Lo pregunta cada uno de los demas.
function LXCC.guardTravelling(look)
    local now = getTimestampMs()
    local s = LXCC.travel or {}
    LXCC.travel = s
    local k = s[LXCC.current]
    if not k or now - k.at > 400 then
        k = { at = now, value = look() }
        s[LXCC.current] = k
    end
    return k.value
end

-- =====================================================================
-- La vuelta
-- =====================================================================

local STEP_MS, MOST = 200, 3
local due, dueSlot = {}, {}

-- Que siga siendo el: el juego reusa los cuerpos. Uno que se descargo y volvio a aparecer podia quedar atado a un
-- cuerpo que ahora es otro, y dejaba de hacer caso.
local function bodyOf(m)
    local z = m.npc
    if z then
        local b = CC.getBrain(z)
        if b and tostring(b.id) == m.key and (z:getSquare() or z:isDead()) then return z end
    end
    return m.id ~= nil and BanditZombie.GetInstanceById(m.id) or nil
end

local function died(n, m)
    local roster = LXCC.roster(getSpecificPlayer(n))
    if LXCC.isLocalGame() then
        if roster then roster[m.key] = nil end
    else
        CC.netSend("MemberGone", { id = m.id, requester = CC.localUsername(), observedDead = true })
    end
    LXCC.forget(m.key)
    LXCC.notify(n, T("died", m.name), true)
end

local function step(n, m, p)
    local z = bodyOf(m)
    if not z then
        LXCC.forget(m.key) -- quedo lejos: vuelve a la lista cuando se cargue
        return
    end
    if z ~= m.npc then m.npc, m._ccMove, m._treat, m._lootMission = z, nil, nil, nil end
    if z:isDead() then return died(n, m) end
    if LXCC.isLocalGame() or CC.isLocalController(m) then
        CC.Autonomy.updateMember(m, p)
        if m.lxLootMore then
            m.lxLootMore = nil
            if not m._lootMission then m._lootSearchCooldown = 1 end -- faltaba mirar parte de la zona
        end
    else
        m.autoState = "REMOTE CONTROL"
    end
    if LXCC.stabilize then LXCC.stabilize(m) end
end

local function run(now)
    CC.tick = math.floor((now - LXCC.startedAt) * 0.06) -- el original cuenta cuadros a 60 por segundo
    local count = 0
    for n = 0, LXCC.MAX - 1 do
        if LXCC.alive(n) then
            for _, m in pairs(LXCC.members(n)) do
                if now >= (m.lxAt or 0) then
                    count = count + 1
                    due[count], dueSlot[count] = m, n
                end
            end
        end
    end
    for i = 1, math.min(count, MOST) do
        -- El que mas espera va primero.
        local pick = i
        for j = i + 1, count do if (due[j].lxAt or 0) < (due[pick].lxAt or 0) then pick = j end end
        due[i], due[pick] = due[pick], due[i]
        dueSlot[i], dueSlot[pick] = dueSlot[pick], dueSlot[i]
        local m, n = due[i], dueSlot[i]
        m.lxAt = now + STEP_MS
        LXCC.try("recluta", LXCC.as, n, step, n, m, getSpecificPlayer(n))
    end
    for i = 1, count do due[i] = nil end
end
LXCC.startedAt = getTimestampMs()
LXCC.task("reclutas", 0, run)

-- Donde quedo cada uno, para poder mostrarlo cuando esta lejos.
local function whereabouts()
    LXCC.each(function(n, p)
        local roster = LXCC.roster(p)
        for k, m in pairs(CC.members) do
            local row, z = roster[k], m.npc
            if row and z then LXCC.jot(row, m) end
        end
    end)
end
LXCC.task("donde quedaron", 5000, whereabouts)

-- Los anotados que ahora no estan cargados.
function Squad.away(n)
    local roster, out = LXCC.roster(getSpecificPlayer(n)), {}
    for k, row in pairs(roster or {}) do
        if not LXCC.members(n)[k] and row.lxSeen then out[#out + 1] = { key = k, name = row.name or k, seen = row.lxSeen } end
    end
    table.sort(out, function(a, b) return tostring(a.name) < tostring(b.name) end)
    return out
end

-- =====================================================================
-- Elegir y despedir
-- =====================================================================

local dismiss = CC.dismissSelected
function CC.dismissSelected()
    local m = CC.selected()
    if not m then return false, getText("UI_CC_Msg_NoSelected") end
    local z, b = m.npc, CC.getBrain(m.npc)
    Bandit.ForceStationary(z, false)
    local ok, message = dismiss()
    if ok and b then
        b.ccGuardPostId, b.lxHeld, b.lxDepth, b.permanent = nil, nil, nil, false
        CC.syncBrain(z, { ccGuardPostId = false, permanent = false }) -- el juego ya no tiene que guardarlo para siempre
    end
    LXCC.changed()
    return ok, message
end

return Squad
