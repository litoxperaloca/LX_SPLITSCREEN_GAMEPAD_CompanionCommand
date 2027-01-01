--[[
    LX_SPLITSCREEN_GAMEPAD_CompanionCommand - contratos, veteranos, sobrevivientes sueltos y panico.
]]

require "LXCC_Core"
if not LXCC.ready() then return end
require "LXCC_Squad"
require "LXCC_Net"
require "LXCC_Home"

local CC = CompanionCommand
local P, T = CC.Progression, LXCC.text
local Jobs = {}
LXCC.Jobs = Jobs

local function missionsOf(player)
    local data = player:getModData().CompanionCommand
    data = data and data.progression
    return data and data.missions or nil
end

-- Hay alguno en marcha de ese tipo? Mirarlo no cuesta nada, y es la condicion de casi todo lo de abajo.
local function active(player, template)
    for _, m in ipairs(missionsOf(player) or {}) do
        if m.state == "active" and m.templateId == template then return m end
    end
    return nil
end

local function anyActive(template)
    for n = 0, LXCC.MAX - 1 do
        local p = LXCC.alive(n)
        if p and active(p, template) then return true end
    end
    return false
end

-- =====================================================================
-- Lo que agregan los parches de CC_Progression
-- =====================================================================

-- Sin reclutas a la vista el original tiraba todos los contratos, tambien los que estaban en marcha.
function LXCC.keepActive(data)
    for i = #data.missions, 1, -1 do
        if not data.missions[i] or data.missions[i].state ~= "active" then table.remove(data.missions, i) end
    end
    return data.missions
end

-- Un zombi que cae en la zona cuenta para cada uno que la tenga que limpiar.
function LXCC.onKill(count)
    return function(z)
        for n = 0, LXCC.MAX - 1 do
            local p = LXCC.alive(n)
            if p and active(p, "clearzone") then
                LXCC.as(n, count, z)
                LXCC.changed()
            end
        end
    end
end

local function escortBody(key)
    for id, light in pairs(BanditZombie.CacheLightB) do
        if light.brain and light.brain.key == key then return BanditZombie.GetInstanceById(id), light.brain end
    end
    return nil
end

-- Ya llego, o el contrato se dejo: pasa a ser un sobreviviente mas, y se lo puede reclutar.
local function letGo(key)
    local body, b = escortBody(key)
    if not body then return end
    b.key, b.ccMissionEscort, b.permanent, b.master = nil, nil, false, nil
    Bandit.ClearTasks(body)
    Bandit.SetProgram(body, "Looter", {})
    CC.syncBrain(body, { key = false, ccMissionEscort = false, permanent = false, master = false, program = b.program })
    b.key, b.ccMissionEscort, b.master = nil, nil, nil
end

local function drop(player, mission)
    local missions = missionsOf(player) or {}
    for i = #missions, 1, -1 do if missions[i] == mission then table.remove(missions, i) end end
    LXCC.changed()
end

local LATE_HOURS = 0.5 -- del reloj del juego, para que aparezca quien hay que escoltar

local function escorts()
    LXCC.each(function(n, player)
        local m = active(player, "escort")
        if not m or m.escortDone or not m.escortKey then return end
        local body, b = escortBody(m.escortKey)
        if not body then
            if not m.lxSeen and getGameTime():getWorldAgeHours() - (m.lxSince or 0) > LATE_HOURS then
                drop(player, m)
                LXCC.notify(n, T("escort_missing"), true)
            end
            return
        end
        m.lxSeen, b.ccMissionEscort = true, true
        local id = CC.playerId(player)
        if b.master ~= id then b.master = id end -- a quien acepto el contrato, no al jugador 1
        local dx, dy = body:getX() - (m.destX or 0), body:getY() - (m.destY or 0)
        if m.destX and dx * dx + dy * dy <= 16 then
            m.escortDone = true
            Bandit.ClearTasks(body)
            LXCC.notify(n, getText("UI_CC_Mission_EscortArrived"))
            LXCC.changed()
        end
    end)
end
LXCC.task("escoltas", 1000, escorts, function() return anyActive("escort") end)

local acceptMission = P.acceptMission
function P.acceptMission(index)
    local ok, message = acceptMission(index)
    local m = ok and P.getMissionInfo(index)
    if m then m.lxSince = getGameTime():getWorldAgeHours() end
    LXCC.changed()
    return ok, message
end

local turnInMission = P.turnInMission
function P.turnInMission(index)
    local m = P.getMissionInfo(index)
    local key = m and m.templateId == "escort" and m.escortKey
    local ok, message = turnInMission(index)
    if ok and key then letGo(key) end
    LXCC.changed()
    return ok, message
end

-- El original no dejaba soltar un contrato: uno imposible ocupaba el lugar para siempre.
function Jobs.abandon(n, index)
    return LXCC.as(n, function()
        local player, m = LXCC.player(), P.getMissionInfo(index)
        if not player or not m then return false, "" end
        if m.escortKey then letGo(m.escortKey) end
        drop(player, m)
        P.ensureMissions()
        return true, T("abandoned")
    end)
end

-- =====================================================================
-- Muertes: la escolta perdida y las bajas de cada recluta
-- =====================================================================

local function onDead(z)
    local b = CC.getBrain(z)
    if b and type(b.key) == "string" and string.sub(b.key, 1, 9) == "ccescort:" then
        for n = 0, LXCC.MAX - 1 do
            local p = getSpecificPlayer(n)
            local m = p and active(p, "escort")
            if m and m.escortKey == b.key and not m.escortDone then
                drop(p, m)
                LXCC.notify(n, T("escort_died"), true)
            end
        end
    end
    -- El original se las preguntaba al personaje con una funcion que los zombis no tienen: nadie pasaba de novato.
    local killer = z:getAttackedBy()
    if not killer or not instanceof(killer, "IsoZombie") then return end
    local kb = CC.getBrain(killer)
    if not kb or not kb.ccGroupKey or (b and not LXCC.Threat.hostileBrain(b)) then return end
    for n = 0, LXCC.MAX - 1 do
        local m = LXCC.members(n)[tostring(kb.id)]
        if m then
            LXCC.as(n, function()
                local depth = CC.RecruitDepth.ensure(m)
                depth.kills = depth.kills + 1
            end)
        end
    end
end
Events.OnZombieDead.Add(function(z) LXCC.try("muertes", onDead, z) end)

LXCC.task("animo", 3000, function()
    if LXCC.depthTick then LXCC.each(function() if LXCC.any(CC.members) then LXCC.depthTick() end end) end
end)

-- =====================================================================
-- Sobrevivientes sueltos
-- =====================================================================

local turn = 0
LXCC.task("sobrevivientes", 5000, function()
    -- Una vez cerca de cada uno: el original los hacia aparecer siempre alrededor del jugador 1.
    local list = {}
    for n = 0, LXCC.MAX - 1 do if LXCC.alive(n) then list[#list + 1] = n end end
    if #list == 0 then return end
    local before = CC.Ambient.lastSpawnMs
    LXCC.as(list[turn % #list + 1], CC.Ambient.tick)
    if CC.Ambient.lastSpawnMs ~= before then turn = turn + 1 end
end, function() return CC.S("FriendlySpawnsEnabled", true) end)

-- Ni encima del otro jugador.
function LXCC.farFromAll(x, y)
    local _, d = LXCC.closest(x, y)
    return d >= math.min(CC.Config.FriendlySpawnMinRadius, 14)
end

local function someLoose()
    for _, light in pairs(BanditZombie.CacheLightB) do
        if light.brain and type(light.brain.key) == "string" and string.sub(light.brain.key, 1, 10) == "ccambient:" then return true end
    end
    return false
end
LXCC.task("sueltos trabados", 600, function() CC.Ambient.antiStuckTick() end, someLoose)
LXCC.task("sueltos en la base", 2100, function() CC.Ambient.baseAvoidanceTick() end, function() return LXCC.any(CC.bases) and someLoose() end)

-- =====================================================================
-- Panico
-- =====================================================================

-- Para el juego los reclutas son zombis, y asustan. El original lo queria evitar, pero con funciones que ya no
-- existen: no hacia nada. Solo se mira algo si el panico subio desde la ultima vez.
local FRIEND_NEAR, ENEMY_NEAR = 7, 10
local panic = {}

local function friendNear(n, x, y)
    for _, m in pairs(LXCC.members(n)) do
        local dx, dy = m.npc:getX() - x, m.npc:getY() - y
        if dx * dx + dy * dy <= FRIEND_NEAR * FRIEND_NEAR then return true end
    end
    return false
end

LXCC.task("panico", 250, function()
    for n = 0, LXCC.MAX - 1 do
        local p = LXCC.alive(n)
        if p then
            local stats = p:getStats()
            local now, last = stats:get(CharacterStat.PANIC), panic[n]
            if last and last.player == p and now > last.value then
                local x, y = p:getX(), p:getY()
                local friends = false
                for i = 0, LXCC.MAX - 1 do friends = friends or friendNear(i, x, y) end -- los del otro jugador tampoco asustan
                if friends and not LXCC.Threat.nearest(x, y, p:getZ(), ENEMY_NEAR, nil, ENEMY_NEAR) then
                    stats:set(CharacterStat.PANIC, last.value)
                    now = last.value
                end
            end
            panic[n] = last or {}
            panic[n].player, panic[n].value = p, now
        end
    end
end, function()
    for n = 0, LXCC.MAX - 1 do if LXCC.any(LXCC.members(n)) then return true end end
    return false
end)

-- =====================================================================
-- Marcas en el mapa
-- =====================================================================

local MAP_MS = 500
-- Cada mapa es de quien lo abrio. El original ponia en todos las del jugador 1, y lo revisaba en cada cuadro.
function LXCC.mapMarks(map, update)
    local now = getTimestampMs()
    if now < (map.lxMarksAt or 0) then return end
    map.lxMarksAt = now + MAP_MS
    LXCC.try("marcas del mapa", LXCC.as, map.playerNum or 0, update, map)
end

-- =====================================================================
-- Registro
-- =====================================================================

function LXCC.logging() return LXCC.cfg.log and CC.S("DiagnosticLogging", true) end
LXCC.task("registro", 4000, function()
    LXCC.each(function()
        CC.Diagnostics.lastPeriodic = 0
        CC.Diagnostics.tick()
    end)
end, LXCC.logging)

-- =====================================================================
-- El reloj
-- =====================================================================

LXCC.task("descubrir", 1500, LXCC.discover)
Events.OnTick.Add(LXCC.tick)

return Jobs
