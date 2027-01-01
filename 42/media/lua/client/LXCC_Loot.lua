--[[
    LX_SPLITSCREEN_GAMEPAD_CompanionCommand - objetos: que es cada uno, donde hay y cuantos tiene alguien.

    Buscar que juntar era lo mas caro del original: hasta 1369 casillas de una vez por recluta, y por cada objeto de
    cada mueble varias busquedas de texto. Aca los muebles se anotan por zonas de 8x8 que sirven a todos los reclutas,
    de a pocas zonas por vez, y lo que es cada objeto se averigua una sola vez por tipo.
]]

require "LXCC_Core"
if not LXCC.ready() then return end

local CC = CompanionCommand
local Loot = {}
LXCC.Loot = Loot

-- =====================================================================
-- Que es cada objeto (las reglas son las del original)
-- =====================================================================

local function has(s, word) return string.find(s, word, 1, true) ~= nil end
local function hasAny(s, words)
    for i = 1, #words do if has(s, words[i]) then return true end end
    return false
end

local JUNK = {
    "remote", "fernbedien", "toy", "doll", "plush", "rubberduck", "comb", "makeup", "lipstick", "perfume", "cologne", "earbuds",
    "headphones", "videogame", "gameboy", "cdplayer", "newspaper", "magazinecrossword", "comic", "photo", "picture", "ornament",
    "decoration", "spiffo", "dice", "playingcards", "yoyo",
}
local TOOLS = {
    "hammer", "screwdriver", "crowbar", "axe", "hatchet", "saw", "wrench", "pipewrench", "canopener", "lighter", "matches",
    "flashlight", "handtorch", "battery", "knife", "multitool", "scissors", "needle", "thread", "tweezers",
}
-- En esta version las cajas de balas y los cargadores no dicen "ammo" ni "magazine".
local AMMO = { "ammo", "magazine", "bullets", "shells" }

local function lower(s) return string.lower(tostring(s or "")) end

local function classify(item, full)
    local ft, cat, show = lower(full), lower(item:getCategory()), lower(item:getDisplayCategory())
    local text = ft .. " " .. lower(item:getDisplayName())
    local ammo = has(show, "ammo") or hasAny(ft, AMMO) or string.find(tostring(full), "%d+%a*Clip$") ~= nil
    local kind
    if has(cat, "literature") or has(show, "literature") or has(show, "book") then kind = "literature"
    elseif has(cat, "weapon") or ammo then kind = "weapons"
    elseif has(cat, "food") then kind = "food"
    elseif hasAny(ft, { "bandage", "rippedsheet", "pills", "antibiotic", "alcoholwipes", "disinfect" }) then kind = "medical"
    elseif hasAny(ft, { "water", "battery", "flashlight", "handtorch", "bag", "backpack" }) then kind = "survival"
    else kind = "other" end

    local worth = nil -- lo fijo; nil: depende de quien busca
    if hasAny(text, JUNK) or kind == "literature" then worth = -100
    elseif kind == "weapons" and ammo then worth = 102
    elseif kind ~= "medical" and kind ~= "weapons" and kind ~= "food" then
        if has(text, "water") then worth = 82
        elseif has(text, "backpack") or has(text, "bag") then worth = 72
        elseif hasAny(text, TOOLS) then worth = 66
        else worth = -20 end
    end
    return {
        cat = kind, worth = worth,
        bandage = has(text, "bandage") or has(text, "rippedsheet"),
        drug = has(text, "antibiotic") or has(text, "painkiller") or has(text, "pills"),
    }
end

local kinds = {}
local function kindOf(item)
    local full = item:getFullType()
    local kind = kinds[full]
    if not kind then
        kind = classify(item, full)
        kinds[full] = kind
    end
    return kind
end

function Loot.cat(item) return kindOf(item).cat end

function Loot.countOf(m, cat)
    local inv = m.npc:getInventory()
    if not inv then return 0 end
    local items, n = inv:getItems(), 0
    for i = 0, items:size() - 1 do
        if kindOf(items:get(i)).cat == cat then n = n + 1 end
    end
    return n
end

function Loot.score(m, item)
    if not item then return -100 end
    local kind = kindOf(item)
    if kind.worth then return kind.worth end
    if kind.cat == "medical" then
        local medic = m.role == "medic"
        if kind.bandage then return medic and 120 or 108 end
        if kind.drug then return medic and 115 or 100 end
        return 95
    end
    if kind.cat == "weapons" then return m.npc:getPrimaryHandItem() and 64 or 96 end
    return Loot.countOf(m, "food") < 3 and 78 or 46
end

local function value(m, item, filter)
    if filter == "smart" then return Loot.score(m, item) end
    if filter == "all" or kindOf(item).cat == filter then return 60 end
    return -999
end

-- =====================================================================
-- Donde hay algo
-- =====================================================================

local BLOCK, KEEP_MS, MOST = 8, 30000, 6 -- lado de la zona, cuanto vale, y cuantas se anotan por pedido
local blocks, kept = {}, 0

local function scan(bx, by, z)
    local cell, out = getCell(), {}
    for x = bx * BLOCK, bx * BLOCK + BLOCK - 1 do
        for y = by * BLOCK, by * BLOCK + BLOCK - 1 do
            local square = cell:getGridSquare(x, y, z)
            if square then
                local objects = square:getObjects()
                for i = 0, objects:size() - 1 do
                    local object = objects:get(i)
                    local container = object:getContainer()
                    if container then out[#out + 1] = { x = x, y = y, square = square, object = object, container = container } end
                end
            end
        end
    end
    return out
end

-- Las zonas que hacen falta; las que faltan anotar se van haciendo de a pocas. Devuelve si quedaron pendientes.
local function gather(x, y, z, radius, now, out)
    local budget = MOST
    for bx = math.floor((x - radius) / BLOCK), math.floor((x + radius) / BLOCK) do
        for by = math.floor((y - radius) / BLOCK), math.floor((y + radius) / BLOCK) do
            local key = bx .. ":" .. by .. ":" .. z
            local block = blocks[key]
            if not block or now - block.at > KEEP_MS then
                if budget > 0 then
                    budget = budget - 1
                    if not block then kept = kept + 1 end
                    block = { at = now, list = scan(bx, by, z) }
                    blocks[key] = block
                else
                    budget = -1
                    block = nil
                end
            end
            if block then out[#out + 1] = block.list end
        end
    end
    return budget < 0
end

local function prune(now)
    if kept < 400 then return end
    kept = 0
    for key, block in pairs(blocks) do
        if now - block.at > KEEP_MS then blocks[key] = nil else kept = kept + 1 end
    end
end

function Loot.forget() blocks, kept = {}, 0 end

local function radiusOf(m)
    local config, scavenger = CC.Config, m.role == "scavenger"
    local wanted = CC.lootRadius() + (scavenger and (config.ScavengerSearchBonus or 0) or 0)
    return math.max(4, math.min(wanted, scavenger and (config.ScavengerSearchRadiusCap or 18) or (config.LootSearchRadiusCap or 12)))
end

-- Lo mismo que buscaba el original: lo que mas vale y, a igual valor, lo mas cerca. Devuelve casilla, mueble,
-- distancia y puntaje.
function Loot.find(m, p)
    local body, now = m.npc, getTimestampMs()
    local x, y, z = body:getX(), body:getY(), math.floor(body:getZ())
    local radius, lists = radiusOf(m), {}
    LXCC.knownBases()
    m.lxLootMore = gather(x, y, z, radius, now, lists)
    prune(now)

    local leash = m.role == "scavenger" and CC.Config.ScavengerLootLeash or CC.Config.LootMaxPlayerDistance
    local px, py, inBase = p and p:getX(), p and p:getY(), CC.S("LootInsideBase", false)
    local filter = m.lootFilter or "smart"
    local least = filter == "smart" and CC.Config.SmartLootMinScore or 1
    local best, bestD, bestScore = nil, 99999, -999
    for i = 1, #lists do
        for j = 1, #lists[i] do
            local box = lists[i][j]
            local dx, dy = x - box.x, y - box.y
            local near = math.abs(dx) <= radius and math.abs(dy) <= radius
            if near and p then near = (box.x - px) ^ 2 + (box.y - py) ^ 2 <= leash * leash end
            if near and not box.container:isEmpty() and (inBase or not CC.isInsideAnyKnownBase(box.x, box.y, z, 0)) then
                local items, top = box.container:getItems(), -999
                for n = 0, items:size() - 1 do
                    local worth = value(m, items:get(n), filter)
                    if worth > top then top = worth end
                end
                local d = math.sqrt(dx * dx + dy * dy)
                -- El mueble pudo irse desde que se anoto.
                if top >= least and (top > bestScore or (top == bestScore and d < bestD)) and box.object:getObjectIndex() >= 0 then
                    best, bestD, bestScore = box, d, top
                end
            end
        end
    end
    if best then return best.square, best.container, bestD, bestScore end
    return nil, nil, 99999, -999
end

-- =====================================================================
-- Lo que lleva alguien encima, tambien adentro de las mochilas
-- =====================================================================

-- El original solo miraba el primer nivel del inventario: lo que estaba en la mochila no contaba.
local function walk(container, fn, depth)
    if not container then return end
    local items = container:getItems()
    for i = 0, items:size() - 1 do
        local item = items:get(i)
        fn(item, container)
        if depth < 4 and item:IsInventoryContainer() then walk(item:getInventory(), fn, depth + 1) end
    end
end
Loot.walk = function(container, fn) walk(container, fn, 0) end

local function setOf(types)
    local wanted = {}
    for _, full in ipairs(types or {}) do wanted[tostring(full)] = true end
    return wanted
end

function Loot.countTypes(inventory, types)
    local wanted, n = setOf(types), 0
    Loot.walk(inventory, function(item) if wanted[tostring(item:getFullType())] and not item:isFavorite() then n = n + 1 end end)
    return n
end

-- Saca esa cantidad, o nada. Los favoritos no se tocan, y lo que esta en la mano va ultimo.
function Loot.takeTypes(player, types, amount)
    local wanted, loose, held = setOf(types), {}, {}
    Loot.walk(player:getInventory(), function(item, container)
        if wanted[tostring(item:getFullType())] and not item:isFavorite() then
            local list = player:isEquipped(item) and held or loose
            list[#list + 1] = { item = item, container = container }
        end
    end)
    for _, entry in ipairs(held) do loose[#loose + 1] = entry end
    if #loose < amount then return false end
    for i = 1, amount do
        local entry = loose[i]
        if player:isEquipped(entry.item) then player:removeFromHands(entry.item) end
        entry.container:Remove(entry.item)
        entry.container:setDrawDirty(true)
    end
    return true, loose[1] and loose[1].item
end

return Loot
