--[[
    LX_SPLITSCREEN_GAMEPAD_CompanionCommand - lo que va y viene del servidor.

    En linea, cada mensaje llegaba una vez para toda la pantalla y se aplicaba como si fuera del jugador 1. En una
    partida local el original se contestaba a si mismo, y ese eco borraba la cuadrilla del recluta recien tomado y le
    cortaba lo que estuviera haciendo ante cualquier cambio de oficio o de filtro.
]]

require "LXCC_Core"
if not LXCC.ready() then return end
require "LXCC_Players"

local CC = CompanionCommand

local FIELDS = {
    role = "ccRole", stance = "ccStance", command = "ccCommand", combatStyle = "ccCombatStyle", lootFilter = "ccLootFilter", formation = "ccFormation",
    skillAccuracy = "ccSkillAccuracy", skillEndurance = "ccSkillEndurance", skillToughness = "ccSkillToughness",
    skillMedical = "ccSkillMedical", skillScavenging = "ccSkillScavenging", groupKey = "ccGroupKey", groupName = "ccGroupName", groupKind = "ccGroupKind",
}

local LOCAL = {}
-- Ya lo hizo quien llama, sobre el mismo sobreviviente.
LOCAL.Claim = function() end

function LOCAL.State(args)
    local body = LXCC.find(args.id)
    local b = body and CC.getBrain(body)
    if not b then return end
    local sync = {}
    for name, field in pairs(FIELDS) do
        if args[name] ~= nil then b[field], sync[field] = args[name], args[name] end
    end
    CC.syncBrain(body, sync)
end

function LOCAL.Release(args)
    local body = LXCC.find(args.id)
    local b = body and CC.getBrain(body)
    if not b then return end
    b.ccGroupKey, b.ccGroupName, b.ccGroupKind = nil, nil, nil
    CC.syncBrain(body, { ccGroupKey = false, ccGroupName = false, ccGroupKind = false })
    -- La copia que guarda Bandits es otra tabla: ahi false y nil valen lo mismo para quien pregunta.
    b.ccGroupKey, b.ccGroupName, b.ccGroupKind = nil, nil, nil
end

function LOCAL.MemberGone(args)
    local key = tostring(args.id)
    local roster = LXCC.roster(LXCC.player())
    if roster then roster[key] = nil end
    LXCC.forget(key)
end

local netSend = CC.netSend
function CC.netSend(command, args)
    if not LXCC.isLocalGame() then return netSend(command, args) end
    if not LXCC.player() then return false end
    if LOCAL[command] then LOCAL[command](args or {}) else CC.onServerCommand("CompanionCommand", command, args or {}) end
    return true
end

function CC.findBanditById(id) return LXCC.find(id) end

-- Lo que toca cosas del mundo, o el inventario de quien lo pidio, va una vez; el resto, a cada jugador local.
local ONCE = {
    InventoryAdd = true, InventoryRemove = true, ProvokeAmbient = true, Claim = true, Release = true, BaseSet = true, BaseClear = true,
    MarketDepositResult = true, MarketTradeSendResult = true, MarketNotice = true,
}

function LXCC.dispatch(module, command, args)
    if module ~= "CompanionCommand" then return end
    local asker = LXCC.slotByName(args and args.requester)
    if ONCE[command] then
        LXCC.as(asker or 0, CC.onServerCommand, module, command, args)
    else
        for n = 0, LXCC.MAX - 1 do
            if getSpecificPlayer(n) then LXCC.as(n, CC.onServerCommand, module, command, args) end
        end
    end
    LXCC.changed()
end

-- En linea hay que pedir la lista y avisar quien maneja a cada uno: el original lo hacia solo por el jugador 1.
LXCC.task("avisos en linea", 1000, function()
    LXCC.each(function()
        local name = CC.localUsername()
        CC.netSend("RequestRoster", { requester = name })
        for _, m in pairs(CC.members) do
            if m.id ~= nil then CC.netSend("ControllerPing", { id = m.id, requester = name }) end
        end
    end)
end, function() return not LXCC.isLocalGame() end)

return CC.netSend
