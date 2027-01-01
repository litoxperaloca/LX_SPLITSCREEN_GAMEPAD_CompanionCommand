--[[
    LX_SPLITSCREEN_GAMEPAD_CompanionCommand - quien anda cerca.

    El original recorre la lista completa de zombis varias veces por recluta y por vuelta, pidiendole todo al juego.
    Bandits ya lleva un indice por zonas con la posicion de cada uno: aca se usa ese.
]]

require "LXCC_Core"
if not LXCC.ready() then return end

local CC = CompanionCommand
local Threat = {}
LXCC.Threat = Threat

local function hostile(brain) return brain ~= nil and (brain.hostile == true or brain.hostileP == true) end
Threat.hostileBrain = hostile

-- El mas cercano a (x, y) en el mismo piso, y a que distancia. Devuelve la ficha de Bandits: id, x, y, z, brain.
-- El original no miraba el piso: un zombi en la planta de arriba los dejaba en "rescatando al jugador" para siempre.
local function nearest(x, y, z, radius, best, bestD, skip)
    local limit = bestD or radius
    local square = limit * limit
    for _, light in BanditZombie.IterateNearby(x, y, false, limit) do
        local dx, dy = light.x - x, light.y - y
        local d = dx * dx + dy * dy
        if d < square and math.abs(light.z - z) < 1 then best, square = light, d end
    end
    for id, light in BanditZombie.IterateNearby(x, y, true, limit) do
        if id ~= skip and hostile(light.brain) then
            local dx, dy = light.x - x, light.y - y
            local d = dx * dx + dy * dy
            if d < square and math.abs(light.z - z) < 1 then best, square = light, d end
        end
    end
    return best, best and math.sqrt(square) or limit
end
Threat.nearest = nearest

-- Cerca del jugador o del recluta, lo que este mas cerca de alguno de los dos.
function Threat.near(m, p, radius)
    local best, d = nearest(p:getX(), p:getY(), p:getZ(), radius, nil, radius)
    local z = m.npc
    return nearest(z:getX(), z:getY(), z:getZ(), radius, best, d, m.id)
end

-- Cerca del jugador: lo preguntan todos sus reclutas, y la respuesta vale un momento.
local MEMO_MS = 120
local memo = {}
function Threat.nearPlayer(p, radius)
    local num, now = p:getPlayerNum(), getTimestampMs()
    local k = memo[num]
    if not k then k = {}; memo[num] = k end
    if k.player ~= p or k.radius ~= radius or now - k.at > MEMO_MS then
        k.player, k.radius, k.at = p, radius, now
        k.best, k.d = nearest(p:getX(), p:getY(), p:getZ(), radius, nil, radius)
    end
    return k.best, k.d
end

-- Para los programas de Bandits del original: hace falta el personaje, no la ficha.
function Threat.target(bandit, radius)
    local brain = BanditBrain.Get(bandit)
    local light, d = nearest(bandit:getX(), bandit:getY(), bandit:getZ(), radius or 8, nil, radius or 8, brain and brain.id)
    local body = light and BanditZombie.GetInstanceById(light.id)
    if body then return body, d end
    return nil, radius or 8
end

-- Hay un enemigo cerca de ese sobreviviente?
function Threat.hostileNear(body, radius)
    local brain = BanditBrain.Get(body)
    return nearest(body:getX(), body:getY(), body:getZ(), radius, nil, radius, brain and brain.id) ~= nil
end

-- =====================================================================
-- La lista de gente de Bandits
-- =====================================================================

-- Con la misma forma que getZombieList(), para el codigo del original que solo busca gente: sin los zombis comunes.
local LIST_MS = 250
local people = { n = 0, at = -LIST_MS }
function people:size() return self.n end
function people:get(i) return self[i + 1] end

function LXCC.banditList(now)
    now = now or getTimestampMs()
    if now - people.at < LIST_MS then return people end
    local n = 0
    for id in pairs(BanditZombie.CacheLightB) do
        local body = BanditZombie.GetInstanceById(id)
        if body then
            n = n + 1
            people[n] = body
        end
    end
    for i = n + 1, people.n do people[i] = nil end
    people.n, people.at = n, now
    return people
end

function LXCC.freshList() people.at = -LIST_MS end

-- El sobreviviente con ese numero, si esta cargado.
function LXCC.find(id)
    if id == nil then return nil end
    local body = BanditZombie.GetInstanceById(id) or BanditZombie.GetInstanceById(tonumber(id))
    if body then return body end
    id = tostring(id)
    local list = LXCC.banditList()
    for i = 1, list.n do
        local brain = CC.getBrain(list[i])
        if brain and tostring(brain.id) == id then return list[i] end
    end
    return nil
end

return Threat
