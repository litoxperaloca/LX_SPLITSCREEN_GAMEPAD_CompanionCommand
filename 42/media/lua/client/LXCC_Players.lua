--[[
    LX_SPLITSCREEN_GAMEPAD_CompanionCommand - cada jugador con su cuadrilla.

    El original guarda los reclutas, el elegido y lo que esta pasando en la tabla CompanionCommand, para una persona.
    En reposo esa tabla sigue siendo la del jugador 1, asi que su ventana, PZPlus y cualquier otro mod la encuentran
    como siempre. LXCC.as(n, fn) pone ahi lo del jugador n mientras corre fn, y despues devuelve todo a su lugar.
]]

require "LXCC_Core"
if not LXCC.ready() then return end
require "LXCC_Threat"
require "LXCC_Rhythm"

local CC = CompanionCommand
local Players = {}
LXCC.Players = Players

local function T(key, ...) return getText("UI_LXCC_" .. key, ...) end
LXCC.text = T

-- =====================================================================
-- Ser otro jugador por un rato
-- =====================================================================

local FIELDS = { "members", "selectedKey", "pendingSpawnTicks", "pendingSpawnKind", "lastNetworkNotice", "pendingBaseRadius" }
local slots = {}

local function slot(n)
    local s = slots[n]
    if not s then
        s = { members = {}, market = { balance = 0, stock = {}, inbox = {}, groupKey = "", specials = {}, specialDay = 0 }, category = "weapons" }
        slots[n] = s
    end
    return s
end

local function store(n)
    local s, BM = slot(n), CC.BlackMarket
    for i = 1, #FIELDS do s[FIELDS[i]] = CC[FIELDS[i]] end
    if BM then s.market, s.category = BM.state, BM.category end
    if CC.UI then s.panel = CC.UI.panel end
end

local function bring(n)
    local s, BM = slot(n), CC.BlackMarket
    for i = 1, #FIELDS do CC[FIELDS[i]] = s[FIELDS[i]] end
    if BM then BM.state, BM.category = s.market, s.category end
    if CC.UI then CC.UI.panel = s.panel end
    LXCC.current = n
end

function LXCC.as(n, fn, ...)
    local back = LXCC.current
    if n == back then return fn(...) end
    store(back)
    bring(n)
    local ok, a, b, c, d = pcall(fn, ...)
    store(n)
    bring(back)
    if not ok then error(a, 0) end
    return a, b, c, d
end

-- Los reclutas del jugador n, sin cambiar de jugador.
function LXCC.members(n)
    if n == LXCC.current then return CC.members end
    return slot(n).members
end

function LXCC.selected(n)
    local key = nil
    if n == LXCC.current then key = CC.selectedKey else key = slot(n).selectedKey end
    return key and LXCC.members(n)[key] or nil
end

function LXCC.select(n, key)
    if not LXCC.members(n)[key] then return false end
    if n == LXCC.current then CC.selectedKey = key else slot(n).selectedKey = key end
    return true
end

function LXCC.alive(n)
    local p = getSpecificPlayer(n)
    return p and not p:isDead() and p or nil
end

-- fn(n, jugador) por cada uno con vida, como si fuera el unico.
function LXCC.each(fn)
    for n = 0, LXCC.MAX - 1 do
        local p = LXCC.alive(n)
        if p then LXCC.as(n, fn, n, p) end
    end
end

function LXCC.count(n)
    local total = 0
    for _ in pairs(LXCC.members(n)) do total = total + 1 end
    return total
end

-- El mas cercano, con vida.
function LXCC.closest(x, y)
    local best, bestD = nil, math.huge
    for n = 0, LXCC.MAX - 1 do
        local p = LXCC.alive(n)
        if p then
            local dx, dy = p:getX() - x, p:getY() - y
            if dx * dx + dy * dy < bestD then best, bestD = n, dx * dx + dy * dy end
        end
    end
    return best, math.sqrt(bestD)
end

-- Aviso sobre el personaje, en la parte de la pantalla de ese jugador.
function LXCC.notify(n, text, bad)
    local p = getSpecificPlayer(n)
    if not p or not text or text == "" then return end
    if HaloTextHelper then
        if bad then HaloTextHelper.addBadText(p, text) else HaloTextHelper.addGoodText(p, text) end
    end
    local s = slot(n)
    s.news, s.newsAt, s.newsBad = text, getTimestampMs(), bad
end
function LXCC.news(n)
    local s = slot(n)
    return s.news, s.newsAt or 0, s.newsBad
end

-- Algo cambio: que las ventanas abiertas se rehagan.
function LXCC.changed() LXCC.version = (LXCC.version or 0) + 1 end

-- =====================================================================
-- De quien es cada uno
-- =====================================================================

-- getGroupInfo se llama decenas de veces por recluta y por vuelta, y no cambia.
local GROUP_MS = 1000
local groups = {}
local groupOf = CC.getGroupInfo
function CC.getGroupInfo(player)
    player = player or LXCC.player()
    if not player or not player.getPlayerNum then return groupOf(player) end
    local num, now = player:getPlayerNum(), getTimestampMs()
    local g = groups[num]
    if g and g.player == player and now - g.at < GROUP_MS then return g.info end
    groups[num] = { player = player, at = now, info = groupOf(player) }
    return groups[num].info
end
function LXCC.freshGroups() groups = {} end

-- Clave de la cuadrilla -> jugadores locales con vida. En linea, dos de la misma faccion comparten cuadrilla.
local function owners()
    local out = {}
    for n = 0, LXCC.MAX - 1 do
        local p = LXCC.alive(n)
        if p then
            local key = CC.getGroupInfo(p).key
            out[key] = out[key] or {}
            out[key][#out[key] + 1] = n
        end
    end
    return out
end

-- La gente de otro mod nuestro (la cuadrilla del taxi, la de Juan) y los que hay que escoltar no se reclutan.
local function foreign(brain)
    if brain.ccMissionEscort then return true end
    if type(brain.key) == "string" and string.sub(brain.key, 1, 9) == "ccescort:" then return true end
    local name = brain.program and brain.program.name
    if type(name) == "string" and string.sub(name, 1, 2) == "LX" then return true end
    local cid = tostring(brain.cid or "")
    return string.sub(cid, 1, 5) == "LXTD_" or string.sub(cid, 1, 5) == "LXJM_"
end
LXCC.foreign = foreign

local function keyIsLive(key)
    for n = 0, LXCC.MAX - 1 do
        local p = LXCC.alive(n)
        if p and CC.getGroupInfo(p).key == key then return true end
    end
    return false
end

function CC.isRecruitable(npc)
    local brain = CC.getBrain(npc)
    if not brain or foreign(brain) or LXCC.Threat.hostileBrain(brain) then return false end
    local key = brain.ccGroupKey
    if not key then return true end
    if LXCC.isLocalGame() then return not keyIsLive(key) end -- el de alguien que murio se puede volver a reclutar
    return false
end

function CC.findNearestRecruitable()
    local p = LXCC.player()
    if not p then return nil end
    local px, py, pz = p:getX(), p:getY(), p:getZ()
    local best, bestD = nil, (CC.Config.RecruitDistance or 5) ^ 2
    local list = LXCC.banditList()
    for i = 1, list.n do
        local z = list[i]
        local dx, dy = z:getX() - px, z:getY() - py
        local d = dx * dx + dy * dy
        if d <= bestD and math.abs(z:getZ() - pz) < 1 and not z:isDead() and CC.isRecruitable(z) then best, bestD = z, d end
    end
    return best
end

-- =====================================================================
-- La lista guardada
-- =====================================================================

function LXCC.roster(player)
    if not player then return nil end
    local md = player:getModData()
    md.CompanionCommand = md.CompanionCommand or {}
    md.CompanionCommand.roster = md.CompanionCommand.roster or {}
    return md.CompanionCommand.roster
end

-- El original anotaba todo menos donde quedo, y no anotaba en el propio sobreviviente que le gusta juntar.
-- Con "cuerpo a cuerpo" el original le esconde las armas de fuego en una tabla que se perdia al descargarse la zona:
-- al volver a "mixto" ya no las tenia.
function LXCC.jot(row, m)
    row.lxSeen = { x = math.floor(m.npc:getX()), y = math.floor(m.npc:getY()), z = math.floor(m.npc:getZ()) }
    row.lxGuns, row.lxMelee = m._ccRangedBackup, m._ccMeleeBackup
end

local remember = CC.rememberMember
function LXCC.remember(m)
    remember(m)
    local b = CC.getBrain(m.npc)
    if not b then return end
    if LXCC.isLocalGame() then b.lxDepth = m.ccDepth end
    local sync = {
        ccLootFilter = m.lootFilter, ccFormation = m.formation, ccCommand = m.command, ccRole = m.role,
        ccCombatStyle = m.combatStyle, ccGuardPostId = m.guardPostId or false, ccName = m.name,
    }
    local changed = false
    for field, value in pairs(sync) do
        if b[field] ~= value then b[field], changed = value, true end
    end
    if changed then CC.syncBrain(m.npc, sync) end
end
CC.rememberMember = LXCC.remember

local SKILLS = { accuracy = "ccSkillAccuracy", endurance = "ccSkillEndurance", toughness = "ccSkillToughness", medical = "ccSkillMedical", scavenging = "ccSkillScavenging" }

local function skillsOf(b, saved)
    local out, any = {}, false
    for name, field in pairs(SKILLS) do
        out[name] = tonumber(b[field]) or 0
        if out[name] > 0 then any = true end
    end
    if not any and saved and type(saved.skills) == "table" then
        for name in pairs(SKILLS) do out[name] = tonumber(saved.skills[name]) or 0 end
    end
    return out
end

-- El recluta tal como quedo: lo anotado en el personaje del jugador y lo anotado en el propio sobreviviente.
local function rebuild(z, b, saved)
    local first, second = saved or {}, b
    local function pick(name, field, default)
        local a, c = first[name], second[field]
        if not LXCC.isLocalGame() then a, c = c, a end -- en linea lo cambia cualquiera de la faccion
        if a ~= nil then return a end
        if c ~= nil then return c end
        return default
    end
    local stay = pick("command", "ccCommand", "auto") == "stay"
    local m = {
        key = tostring(b.id), id = b.id, npc = z,
        name = pick("name", "ccName", nil) or b.fullname or (getText("UI_CC_DefaultRecruit") .. " " .. string.sub(tostring(b.id), -4)),
        role = pick("role", "ccRole", "soldier"), stance = pick("stance", "ccStance", "balanced"), command = stay and "stay" or "auto",
        formation = pick("formation", "ccFormation", "normal"), lootFilter = pick("lootFilter", "ccLootFilter", "smart"),
        combatStyle = pick("combatStyle", "ccCombatStyle", "mixed"), skills = skillsOf(b, saved),
        anchorX = stay and b.ccAnchorX or z:getX(), anchorY = stay and b.ccAnchorY or z:getY(), anchorZ = stay and b.ccAnchorZ or z:getZ(),
        guardPostId = pick("guardPostId", "ccGuardPostId", nil),
        ccDepth = saved and saved.ccDepth or b.lxDepth, ccBaseRole = saved and saved.ccBaseRole,
        regroupComplete = saved ~= nil, autoState = saved and "READY" or "FIRST REGROUP",
    }
    if saved then m._ccRangedBackup, m._ccMeleeBackup = saved.lxGuns, saved.lxMelee end
    if not CC.Roles[m.role] then m.role = "soldier" end
    if not CC.LootFilters[m.lootFilter] then m.lootFilter = "smart" end
    return m
end

-- =====================================================================
-- Encontrarlos
-- =====================================================================

-- El programa de companero propio de Bandits, sin dueno: uno que otro mod o el panel de PZPlus hizo aparecer.
local function claimant(z, b)
    if b.hostile or b.hostileP or foreign(b) then return nil end
    local name = b.program and b.program.name or ""
    for n = 0, LXCC.MAX - 1 do
        local p = LXCC.alive(n)
        if p then
            local id = CC.playerId(p)
            if id ~= nil and (b.ccOwner == id or ((name == "Companion" or name == "CompanionGuard") and b.master == id)) then return n end
        end
    end
    if name ~= "Companion" and name ~= "CompanionGuard" then return nil end
    return (LXCC.closest(z:getX(), z:getY()))
end

local function tag(z, b, group)
    b.ccGroupKey, b.ccGroupName, b.ccGroupKind = group.key, group.name, group.kind
    CC.syncBrain(z, { ccGroupKey = group.key, ccGroupName = group.name, ccGroupKind = group.kind })
end

local function adopt(n, player, z, b)
    local k = tostring(b.id)
    local m = CC.members[k]
    if m then
        if m.npc ~= z then m.npc, m._ccMove, m._treat, m._lootMission = z, nil, nil, nil end
        m.id = b.id
        return
    end
    if CC.countMembers() >= CC.getSquadLimit() then return end
    local roster = LXCC.roster(player)
    m = rebuild(z, b, roster and roster[k])
    CC.members[k] = m
    if CC.Progression and CC.Progression.applySkills then CC.Progression.applySkills(m) end
    LXCC.remember(m)
    LXCC.changed()
end

-- El de alguien que murio se queda donde esta y se puede volver a reclutar: el original lo seguia moviendo hacia
-- nadie, y con un personaje nuevo no habia forma de recuperarlo.
local function hold(z, b)
    if b.lxHeld or b.hostile or b.hostileP then return end
    b.lxHeld = true
    b.ccAnchorX, b.ccAnchorY, b.ccAnchorZ = z:getX(), z:getY(), z:getZ()
    if Bandit.ClearTasks then Bandit.ClearTasks(z) end
    Bandit.SetProgram(z, "CCStay", {})
    CC.syncBrain(z, { program = b.program })
end

local people = {} -- jugador que habia en cada lugar

local function newcomers()
    for n = 0, LXCC.MAX - 1 do
        local p = getSpecificPlayer(n)
        if people[n] ~= p then
            people[n] = p
            groups[n] = nil
            -- Un personaje nuevo no hereda los del anterior.
            if n == LXCC.current then CC.members, CC.selectedKey = {}, nil
            else
                local s = slot(n)
                s.members, s.selectedKey = {}, nil
            end
            LXCC.changed()
        end
    end
end

-- En el momento: si no, lo que corre hasta la proxima pasada le anota al nuevo los del anterior.
Events.OnCreatePlayer.Add(newcomers)

function LXCC.discover()
    newcomers()
    local byKey, here, localGame = owners(), LXCC.banditList(), LXCC.isLocalGame()
    for i = 1, here.n do
        local z = here[i]
        local b = CC.getBrain(z)
        if b and b.id and not z:isDead() then
            if not b.ccGroupKey then
                local n = claimant(z, b)
                if n then
                    local p = getSpecificPlayer(n)
                    tag(z, b, CC.getGroupInfo(p))
                    if not localGame then LXCC.as(n, CC.netSend, "Claim", { id = b.id, requester = LXCC.as(n, CC.localUsername) }) end
                end
            end
            local list = b.ccGroupKey and byKey[b.ccGroupKey]
            if list then
                b.lxHeld = nil
                for j = 1, #list do LXCC.as(list[j], adopt, list[j], getSpecificPlayer(list[j]), z, b) end
            elseif b.ccGroupKey and localGame then
                hold(z, b)
            end
        end
    end
    -- Los que pasaron a otra cuadrilla.
    LXCC.each(function(n, p)
        local key = CC.getGroupInfo(p).key
        local gone = nil
        for k, m in pairs(CC.members) do
            local b = m.npc and CC.getBrain(m.npc)
            if b and tostring(b.id) == k and b.ccGroupKey and b.ccGroupKey ~= key then
                gone = gone or {}
                gone[#gone + 1] = k
            end
        end
        for _, k in ipairs(gone or {}) do
            local roster = LXCC.roster(p)
            if roster then roster[k] = nil end
            LXCC.forget(k)
        end
    end)
end

-- Saca de la lista viva; lo guardado lo decide quien llama.
function LXCC.forget(key)
    CC.members[key] = nil
    if CC.selectedKey == key then CC.selectedKey = nil end
    LXCC.changed()
end

-- El original la llama con el juego ya cargado, y cuando el servidor avisa.
function CC.discoverCompanions()
    LXCC.freshList()
    LXCC.discover()
end

-- El limite de la cuadrilla es el de las opciones de la partida; el original tenia otro fijo para los que ya estaban.
local recruit = CC.recruit
function CC.recruit(npc)
    local p, b = LXCC.player(), CC.getBrain(npc)
    local roster = LXCC.roster(p)
    if b and roster and b.ccGroupKey and not roster[tostring(b.id)] then
        -- De alguien que ya no esta: conserva nombre, oficio y habilidades.
        local old = rebuild(npc, b, nil)
        roster[old.key] = {
            role = old.role, stance = old.stance, command = "auto", formation = old.formation, lootFilter = old.lootFilter,
            combatStyle = old.combatStyle, name = old.name, skills = old.skills, ccDepth = old.ccDepth,
        }
        b.ccGroupKey, b.ccGuardPostId = nil, nil
    end
    if b then b.lxHeld = nil end
    local ok, message = recruit(npc)
    local m = ok and b and CC.members[tostring(b.id)]
    if m then
        m.id, m.command, b.ccCommand = b.id, "auto", "auto"
        LXCC.remember(m)
    end
    LXCC.changed()
    return ok, message
end

-- El del jugador que lo pide, cuando varios preguntan por el mismo.
function LXCC.slotByName(name)
    if name == nil or name == "" then return nil end
    for n = 0, LXCC.MAX - 1 do
        local p = getSpecificPlayer(n)
        if p and tostring(p:getUsername()) == tostring(name) then return n end
    end
    return nil
end

return Players
