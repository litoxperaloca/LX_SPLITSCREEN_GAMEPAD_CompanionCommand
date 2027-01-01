--[[
    LX_SPLITSCREEN_GAMEPAD_CompanionCommand - la base y el dinero del mercado.

    El original los guarda en el personaje del jugador 1. Aca, en una partida local, son de la partida: los comparten
    los de la pantalla y sobreviven si alguien muere. Con la opcion apagada, cada personaje tiene lo suyo.
    Quedan anotados tambien donde los busca el original, por si algun dia se saca este mod.
]]

require "LXCC_Core"
if not LXCC.ready() then return end
require "LXCC_Players"
require "LXCC_Loot"

local CC = CompanionCommand
local BM = CC.BlackMarket
local T = LXCC.text
local function TC(key, ...) return getText("UI_CC_" .. key, ...) end
local Home = {}
LXCC.Home = Home

function Home.shared() return LXCC.cfg.shared and LXCC.isLocalGame() end

local function own(player)
    local md = player:getModData()
    md.CompanionCommand = md.CompanionCommand or {}
    return md.CompanionCommand
end

-- Lo de la partida. La primera vez toma lo que ya tenia el jugador 1.
local function world()
    local store = ModData.getOrCreate("LXCC")
    if not store.key then
        local p = getSpecificPlayer(0) or LXCC.player()
        if not p then return nil end
        local data = own(p)
        store.key = CC.getGroupInfo(p).key
        store.bases = data.bases or {}
        store.market = data.blackMarket or { balance = 0, stock = {}, lastRestock = 0, inbox = {} }
    end
    return store
end

-- =====================================================================
-- Base: lo que usan los parches de CC_Base
-- =====================================================================

function LXCC.baseKey()
    if Home.shared() then
        local store = world()
        if store then return store.key end
    end
    return CC.getGroupInfo(LXCC.player()).key
end

function LXCC.baseGroup()
    local g = CC.getGroupInfo(LXCC.player())
    return { key = LXCC.baseKey(), name = g.name, kind = g.kind, username = g.username }
end

function LXCC.baseData()
    local p = LXCC.player()
    if Home.shared() then
        local store = world()
        if not store then return nil end
        local first = getSpecificPlayer(0)
        if first then own(first).bases = store.bases end
        return store
    end
    if not p then return nil end
    local data = own(p)
    data.bases = data.bases or {}
    return data
end

-- Las bases de todos los de la pantalla tienen que estar cargadas para que nadie junte cosas de la del otro.
function LXCC.knownBases()
    for n = 0, LXCC.MAX - 1 do if LXCC.alive(n) then LXCC.as(n, CC.getBase) end end
end

-- Al cambiar la opcion, o con un personaje nuevo, lo recordado deja de valer.
function Home.forget() CC.bases = {} end

-- El original borraba los puestos solo de los reclutas de quien lo pedia.
local clearGuardPosts = CC.clearGuardPosts
function CC.clearGuardPosts()
    local ok, message = clearGuardPosts()
    if ok then
        for n = 0, LXCC.MAX - 1 do
            if getSpecificPlayer(n) and (n == LXCC.current or Home.shared()) then
                LXCC.as(n, function()
                    for _, m in pairs(CC.members) do
                        if m.guardPostId then
                            m.guardPostId, m._guardHolding, m._guardCombatCooldown = nil, nil, 0
                            LXCC.remember(m)
                        end
                    end
                end)
            end
        end
    end
    LXCC.changed()
    return ok, message
end

-- El puesto manda sobre la orden de quedarse: el original los dejaba peleando.
local addGuardPostHere = CC.addGuardPostHere
function CC.addGuardPostHere()
    local ok, message = addGuardPostHere()
    local m = ok and CC.selected()
    if m then
        m.command = "auto"
        Bandit.ForceStationary(m.npc, false)
        LXCC.remember(m)
    end
    LXCC.changed()
    return ok, message
end

-- =====================================================================
-- Mercado
-- =====================================================================

-- El dinero y la mercaderia del original, para CC_BlackMarket.
function LXCC.wallet(player)
    local data = own(player)
    if Home.shared() then
        local store = world()
        if store then
            if player == getSpecificPlayer(0) then data.blackMarket = store.market end
            return store.market
        end
    end
    data.blackMarket = data.blackMarket or { balance = 0, stock = {}, lastRestock = 0, inbox = {} }
    return data.blackMarket
end

-- El original muestra una copia del saldo: la de un jugador quedaba vieja cuando gastaba el otro.
local getBalance = BM.getBalance
function BM.getBalance()
    local p = LXCC.isLocalGame() and LXCC.player()
    if not p then return getBalance() end
    return math.floor(tonumber(LXCC.wallet(p).balance) or 0)
end

local function full(player, item)
    return not player:getInventory():hasRoomFor(player, item)
end

-- Al inventario, o al piso si no entra.
local function hand(player, item)
    local square = player:getCurrentSquare()
    if full(player, item) and square then
        square:AddWorldInventoryItem(item, 0.5, 0.5, 0)
        return T("on_floor")
    end
    player:getInventory():AddItem(item)
    return nil
end

function Home.nameOf(fullType)
    local script = getScriptManager():FindItem(fullType)
    return script and script:getDisplayName() or nil
end
local function goodsName(entry, item)
    if item then return item:getDisplayName() end
    return Home.nameOf(entry.fullType) or entry.label
end
Home.goodsName = goodsName

-- Lo que hay para vender de eso, tambien en la mochila. Ni favoritos ni lo que lleva en la mano.
local function sellable(player, fullType)
    local found, holder = nil, nil
    LXCC.Loot.walk(player:getInventory(), function(item, container)
        if not found and tostring(item:getFullType()) == fullType and not item:isFavorite() and not player:isEquipped(item) then
            found, holder = item, container
        end
    end)
    return found, holder
end
-- Cuantos hay para vender de cada tipo, mirando el inventario una sola vez.
function Home.ownedAll(player)
    local out = {}
    LXCC.Loot.walk(player:getInventory(), function(item)
        if not item:isFavorite() and not player:isEquipped(item) then
            local full = tostring(item:getFullType())
            out[full] = (out[full] or 0) + 1
        end
    end)
    return out
end

local deposit, buy, sell, trade = BM.depositAll, BM.buy, BM.sell, BM.trade

function BM.depositAll()
    if not LXCC.isLocalGame() then return deposit() end
    local p = LXCC.player()
    if not p then return false, "" end
    BM.requestState()
    local n = LXCC.Loot.countTypes(p:getInventory(), { "Base.Money" })
    if n == 0 then return false, TC("Msg_NoCashBills") end
    LXCC.Loot.takeTypes(p, { "Base.Money" }, n)
    local wallet = LXCC.wallet(p)
    wallet.balance = (tonumber(wallet.balance) or 0) + n * BM.CASH_VALUE
    BM.requestState()
    LXCC.changed()
    return true, T("deposited", n, n * BM.CASH_VALUE)
end

function BM.buy(id)
    if not LXCC.isLocalGame() then return buy(id) end
    local p, entry = LXCC.player(), CC.getBlackMarketCatalogItem(id)
    if not p or not entry then return false, "" end
    BM.requestState()
    local wallet, price = LXCC.wallet(p), BM.getPrice(id)
    if (wallet.stock[id] or 0) < 1 then return false, T("sold_out") end
    if (wallet.balance or 0) < price then return false, T("no_money", price - wallet.balance) end
    local item = instanceItem(entry.fullType)
    if not item then return false, T("not_in_build") end
    local note = hand(p, item)
    wallet.balance, wallet.stock[id] = wallet.balance - price, wallet.stock[id] - 1
    BM.requestState()
    LXCC.changed()
    return true, T("bought", goodsName(entry, item), price) .. (note and " " .. note or "")
end

function BM.sell(id)
    if not LXCC.isLocalGame() then return sell(id) end
    local p, entry = LXCC.player(), CC.getBlackMarketCatalogItem(id)
    if not p or not entry then return false, "" end
    BM.requestState()
    local wallet = LXCC.wallet(p)
    if (wallet.stock[id] or 0) >= CC.getBlackMarketMaxStock(entry) then return false, T("stock_full") end
    local item, holder = sellable(p, entry.fullType)
    if not item then return false, T("none_to_sell") end
    local price = math.floor(BM.getPrice(id) / 2)
    holder:Remove(item)
    holder:setDrawDirty(true)
    wallet.balance, wallet.stock[id] = (wallet.balance or 0) + price, (wallet.stock[id] or 0) + 1
    BM.requestState()
    LXCC.changed()
    return true, T("sold", goodsName(entry, item), price)
end

-- Lo que tiene en la mano o puesto deja de estarlo antes de cambiar de dueno.
function Home.putDown(p, item)
    if p:isEquippedClothing(item) then p:removeWornItem(item) end
    if p:isEquipped(item) then p:removeFromHands(item) end
end

-- El original se lo pasaba al recluta y te lo dejaba tambien en la mano.
local giveItemToRecruit = CC.giveItemToRecruit
function CC.giveItemToRecruit(m, item)
    local p = LXCC.player()
    if p and item and m and CC.canControl(m) then Home.putDown(p, item) end
    local ok, message = giveItemToRecruit(m, item)
    if p then p:getInventory():setDrawDirty(true) end
    LXCC.changed()
    return ok, message
end

local takeRecruitEntry = CC.takeRecruitEntry
function CC.takeRecruitEntry(m, entry)
    local ok, message = takeRecruitEntry(m, entry)
    LXCC.changed()
    return ok, message
end

-- El trueque del original necesita un servidor. En la misma pantalla, el objeto pasa de una mano a la otra.
local TRADE_FAR = 30
function Home.partners(n)
    local out, p = {}, getSpecificPlayer(n)
    for i = 0, LXCC.MAX - 1 do
        local other = i ~= n and LXCC.alive(i)
        if other then
            local dx, dy = other:getX() - p:getX(), other:getY() - p:getY()
            out[#out + 1] = { n = i, name = other:getDescriptor():getForename(), near = dx * dx + dy * dy <= TRADE_FAR * TRADE_FAR }
        end
    end
    return out
end

function Home.give(n, item, to)
    local p, other = LXCC.alive(n), LXCC.alive(to)
    if not p or not other then return false, TC("Trade_NeedRecipient") end
    if not item then return false, TC("Trade_NeedItem") end
    local dx, dy = other:getX() - p:getX(), other:getY() - p:getY()
    if dx * dx + dy * dy > TRADE_FAR * TRADE_FAR then return false, T("too_far") end
    local holder = item:getContainer()
    if not holder then return false, TC("Trade_NeedItem") end
    Home.putDown(p, item)
    holder:Remove(item)
    holder:setDrawDirty(true)
    local note = hand(other, item)
    local name = p:getDescriptor():getForename()
    LXCC.notify(to, T("received", item:getDisplayName(), name) .. (note and " " .. note or ""))
    LXCC.changed()
    return true, T("given", item:getDisplayName(), other:getDescriptor():getForename())
end

return Home
