--[[
    LX_SPLITSCREEN_GAMEPAD_CompanionCommand - lo que dice la ventana en cada solapa.

    Cada funcion corre como el jugador dueno de la ventana (LXCC.as) y devuelve los renglones y, si cambia, el titulo.
    Lo que hacen los renglones son las funciones del original; donde contestaba en aleman hay un texto propio.
]]

require "LXCC_Core"
if not LXCC.ready() then return end
require "LXCC_Window"

local CC = CompanionCommand
local P, BM, SS, RD = CC.Progression, CC.BlackMarket, CC.SquadSystems, CC.RecruitDepth
local Squad, Home = LXCC.Squad, LXCC.Home
local T = LXCC.text
local function TC(key, ...) return getText("UI_CC_" .. key, ...) end

local Pages = { TABS = { "Squad", "Inventory", "Base", "Contracts", "BlackMarket", "Trade", "Skills", "Systems" } }
LXCC.Pages = Pages
function Pages.title(tab) return TC("Tab_" .. tab) end

-- =====================================================================
-- Piezas
-- =====================================================================

local function info(id, text, right, color) return { id = id, text = text, right = right, color = color or "dim" } end
local function gap(id) return { id = id, text = "" } end

local function add(rows, row)
    rows[#rows + 1] = row
    return row
end

-- Uno de varios: cruceta a los lados, A pasa al siguiente.
local function choice(id, text, options, value, label, set)
    local at = 1
    for i, option in ipairs(options) do if option == value then at = i end end
    local function go(by)
        return function(w, n) return set(options[LXCC.step(at, by, #options)], w, n) end
    end
    return { id = id, text = text, right = label(value), prev = go(-1), next = go(1) }
end

local DIRS = { "E", "SE", "S", "SW", "W", "NW", "N", "NE" }
-- "a 34 pasos, al NE"
local function where(p, x, y)
    local dx, dy = x - p:getX(), y - p:getY()
    local d = math.sqrt(dx * dx + dy * dy)
    if d < 3 then return T("here") end
    local turn = (math.floor(math.atan2(dy, dx) / (math.pi / 4) + 0.5) + 8) % 8
    return T("away", math.floor(d + 0.5), T("dir_" .. DIRS[turn + 1]))
end
Pages.where = where

local function stateOf(m)
    local state = tostring(m._ccDisplayState or m.autoState or "READY")
    local key = "UI_CC_Status_" .. string.gsub(string.gsub(state, "[^%w]+", "_"), "_+$", "")
    local text = getTextOrNull(key)
    return text or state
end

local function healthColor(pct) return pct > 60 and "text" or pct > 30 and "warn" or "bad" end

local ROLES, ROLE = { "soldier", "medic", "scavenger", "guard" }, { soldier = "Role_Soldier", medic = "Role_Medic", scavenger = "Role_Scavenger", guard = "Role_Guard" }
local LOOTS, LOOT = { "smart", "medical", "weapons", "food", "survival", "all" },
    { smart = "Loot_Smart", medical = "Loot_Medical", weapons = "Loot_Weapons", food = "Loot_Food", survival = "Loot_Survival", all = "Loot_All" }
local STYLES, STYLE = { "mixed", "melee", "ranged" }, { mixed = "Combat_Mixed", melee = "Combat_Melee", ranged = "Combat_Ranged" }

local function orderOf(m) return m.guardPostId and T("order_post") or m.command == "stay" and T("order_stay") or T("order_follow") end

local function flipOrder(key)
    return function(_, n)
        if not LXCC.select(n, key) then return false, T("out_of_reach") end
        return Squad.order(n, Squad.holding(CC.members[key]) and "follow" or "stay")
    end
end

-- Con cual se trabaja en las solapas que son de uno.
local function picker(rows, n)
    local m = Squad.chosen(n)
    if not m then
        add(rows, info("none", TC("NoRecruit"), nil, "warn"))
        add(rows, info("none2", TC("Empty1")))
        return nil
    end
    local function by(step)
        return function() Squad.cycle(n, step) end
    end
    add(rows, { id = "who", text = T("recruit"), right = m.name, prev = by(-1), next = by(1), tip = T("recruit_tip") })
    return m
end

-- =====================================================================
-- Cuadrilla
-- =====================================================================

local function recruitNearest() return CC.recruitNearest() end

function Pages.Squad(w, n)
    local rows = { y = recruitNearest, yText = T("hint_recruit") }
    local list = CC.getMemberList()
    for _, m in ipairs(list) do
        local pct = SS.healthPercent(m)
        add(rows, {
            id = "m" .. m.key, text = m.name, right = stateOf(m), bar = pct / 100, color = healthColor(pct),
            tip = T("member_tip", TC(ROLE[m.role]), orderOf(m), pct, where(LXCC.player(), m.npc:getX(), m.npc:getY())),
            run = function()
                LXCC.select(n, m.key)
                w:push(Pages.recruit(m.key))
            end,
            x = flipOrder(m.key), xText = T(Squad.holding(m) and "hint_follow" or "hint_stay"), aText = T("hint_open"),
        })
    end
    if #list == 0 then
        add(rows, info("empty", TC("NoSurvivors"), nil, "warn"))
        add(rows, info("empty1", TC("Empty1")))
        add(rows, info("empty2", TC("Empty2")))
    end
    for _, gone in ipairs(Squad.away(n)) do
        add(rows, info("a" .. gone.key, gone.name, T("far_off") .. ", " .. where(LXCC.player(), gone.seen.x, gone.seen.y)))
    end
    add(rows, gap("g1"))
    local near = CC.findNearestRecruitable()
    local b = near and CC.getBrain(near)
    add(rows, {
        id = "recruit", text = TC("Recruit"), right = near and (b.ccName or b.fullname or TC("DefaultRecruit")) or T("nobody_near"), color = near and "good" or nil,
        off = not near and TC("Msg_NoRecruitable") or nil, run = recruitNearest, tip = T("recruit_near_tip"),
    })
    if #list > 0 then
        add(rows, { id = "follow", text = T("all_follow"), run = function() return Squad.order(n, "follow", true) end, tip = T("all_follow_tip") })
        add(rows, { id = "stay", text = T("all_stay"), run = function() return Squad.order(n, "stay", true) end, tip = T("all_stay_tip") })
    end
    return rows, TC("Squad") .. "  " .. #list .. " / " .. CC.getSquadLimit()
end

-- "Pistola M9, 24 balas", contando los cargadores.
local function gunText(w)
    if not w or not w.name then return "-" end
    local more = w.type == "mag" and (tonumber(w.magCount) or 0) * (tonumber(w.magSize) or 0) or tonumber(w.ammoCount) or 0
    return T("weapon_bullets", Home.nameOf(w.name) or w.name, (tonumber(w.bulletsLeft) or 0) + more)
end
local function meleeText(full)
    if not full or full == "Base.BareHands" then return "-" end
    return Home.nameOf(full) or full
end

-- Uno: lo que se le puede pedir arriba, como esta abajo.
function Pages.recruit(key)
    return function(w, n)
        local m = CC.members[key]
        local row = (LXCC.roster(LXCC.player()) or {})[key]
        if not m then return { info("gone", T("out_of_reach"), nil, "warn") }, row and row.name or TC("DefaultRecruit") end
        LXCC.select(n, key)
        local rows, pct = {}, SS.healthPercent(m)
        add(rows, {
            id = "order", text = T("order"), right = orderOf(m), run = flipOrder(key), prev = flipOrder(key), next = flipOrder(key),
            tip = T(Squad.holding(m) and "order_stay_tip" or "order_follow_tip"),
        })
        add(rows, choice("role", TC("Role"), ROLES, m.role, function(v) return TC(ROLE[v]) end, function(v) return CC.setRole(v) end)).tip = T("role_" .. m.role)
        add(rows, choice("loot", TC("LootProfile"), LOOTS, m.lootFilter, function(v) return TC(LOOT[v]) end, function(v) return CC.setLootFilter(v) end)).tip = T("loot_tip")
        add(rows, choice("combat", TC("Label_CombatSystem"), STYLES, m.combatStyle or "mixed", function(v) return TC(STYLE[v]) end,
            function(v) return CC.setCombatStyle(v) end)).tip = T("combat_tip")
        add(rows, { id = "items", text = TC("RecruitInventory"), right = string.format("%.1f kg", SS.inventoryWeight(m)), run = function() w:go("Inventory") end })
        add(rows, { id = "skills", text = TC("Skills_Title"), right = T("points", P.getSkillPoints()), run = function() w:go("Skills") end })
        add(rows, { id = "post", text = TC("SetGuardPost"), off = not CC.getBase() and TC("Msg_NeedBaseFirst") or nil, tip = T("post_tip"), run = function() return CC.addGuardPostHere() end })
        add(rows, { id = "name", text = TC("Nickname"), right = m.name, run = function() return LXCC.Talk.rename(w, n, key) end, tip = T("name_tip") })
        add(rows, {
            id = "dismiss", text = TC("Dismiss"), color = "bad", confirm = true, tip = T("dismiss_tip"),
            run = function()
                LXCC.select(n, key)
                local ok, message = CC.dismissSelected()
                if ok then w:back() end
                return ok, message
            end,
        })
        add(rows, gap("g1"))
        add(rows, { id = "health", text = T("health"), right = pct .. "%", bar = pct / 100, color = healthColor(pct) })
        add(rows, info("state", T("doing"), stateOf(m), "text"))
        -- Con "cuerpo a cuerpo" las de fuego estan guardadas, pero las tiene.
        local weapons, stored = CC.getBrain(m.npc).weapons or {}, m._ccRangedBackup or {}
        add(rows, info("g_a", T("weapon_1"), gunText(stored.primary or weapons.primary)))
        add(rows, info("g_b", T("weapon_2"), gunText(stored.secondary or weapons.secondary)))
        add(rows, info("g_c", T("weapon_3"), meleeText(m._ccMeleeBackup or weapons.melee)))
        add(rows, info("meds", T("meds"), tostring(SS.medicalCount(m))))
        add(rows, info("traits", TC("TraitsLabel"), RD.traitsText(m)))
        local _, rank = RD.getVeteranRank(m)
        add(rows, info("rank", T("rank"), rank .. "  (" .. T("kills", RD.ensure(m).kills) .. ")"))
        add(rows, info("mood", TC("MoraleLabel") .. " / " .. TC("LoyaltyLabel"), RD.getMorale(m) .. "  /  " .. RD.getLoyalty(m)))
        return rows, m.name
    end
end

-- =====================================================================
-- Inventario: una lista por vez, la tuya o la del recluta
-- =====================================================================

local KINDS = { "all", "weapons", "medical", "food", "survival", "literature", "other" }
local KIND = { all = "Loot_All", weapons = "Loot_Weapons", food = "Loot_Food", survival = "Loot_Survival" }
local function kindName(kind) return kind == "medical" and T("meds") or KIND[kind] and TC(KIND[kind]) or T("kind_" .. kind) end

-- Los iguales van en un solo renglon.
local function pile(entries, kind)
    local out, byKey = {}, {}
    for _, entry in ipairs(entries) do
        local item = entry.item
        if kind == "all" or LXCC.Loot.cat(item) == kind then
            local name = item:getDisplayName()
            local key = tostring(item:getFullType()) .. "|" .. name .. "|" .. tostring(entry.label)
            local group = byKey[key]
            if not group then
                group = { key = key, name = name, label = entry.label, icon = item:getTex(), entries = {} }
                byKey[key], out[#out + 1] = group, group
            end
            group.entries[#group.entries + 1] = entry
        end
    end
    table.sort(out, function(a, b) return a.name < b.name or (a.name == b.name and a.key < b.key) end)
    return out
end

local function kindRow(w)
    w.kind = w.kind or "all"
    local row = choice("kind", T("show"), KINDS, w.kind, kindName, function(v) w.kind = v end)
    row.tip = T("show_tip")
    return row
end

-- A pasa uno, Y pasa todos los iguales.
local function itemRows(rows, groups, one, hint)
    for _, group in ipairs(groups) do
        local count = #group.entries
        local function many(most)
            return function(w, n)
                local ok, message, done = false, nil, 0
                for i = 1, math.min(most, count) do
                    ok, message = one(group.entries[i], w, n)
                    if not ok then break end
                    done = done + 1
                end
                if done > 1 then message = T("moved", done, group.name) end
                return done > 0, message
            end
        end
        add(rows, {
            id = "i" .. group.key, text = count > 1 and group.name .. " x" .. count or group.name, right = group.label, icon = group.icon,
            run = many(1), aText = hint, y = count > 1 and many(count) or nil, yText = count > 1 and T("hint_all") or nil,
        })
    end
    if #groups == 0 then add(rows, info("nothing", T("nothing"))) end
end

function Pages.Inventory(w, n)
    local rows = { every = 2000 }
    local m = picker(rows, n)
    if not m then return rows end
    local theirs = w.bag == "theirs"
    local function flip() w.bag = theirs and "mine" or "theirs" end
    rows.x, rows.xText = flip, T(theirs and "hint_mine" or "hint_theirs")
    local p = LXCC.player()
    local inventory = p:getInventory()
    add(rows, {
        id = "side", text = TC(theirs and "RecruitInventory" or "PlayerInventory"), prev = flip, next = flip,
        right = theirs and string.format("%.1f kg", SS.inventoryWeight(m)) or string.format("%.1f / %d kg", inventory:getCapacityWeight(), inventory:getMaxWeight()),
        tip = T(theirs and "side_theirs_tip" or "side_mine_tip"),
    })
    add(rows, kindRow(w))
    local key = m.key
    if theirs then
        itemRows(rows, pile(CC.getRecruitInventoryEntries(m), w.kind), function(entry) return CC.takeRecruitEntry(CC.members[key], entry) end, T("hint_take"))
    else
        itemRows(rows, pile(CC.getPlayerInventoryEntries(), w.kind), function(entry)
            if entry.item:isFavorite() then return false, T("favorite") end
            return CC.giveItemToRecruit(CC.members[key], entry.item)
        end, T("hint_give"))
    end
    return rows, TC(theirs and "RecruitInventory" or "PlayerInventory")
end

-- =====================================================================
-- Base
-- =====================================================================

local RADII = { 10, 15, 20, 25, 30, 40, 50 }

function Pages.Base(w, n)
    local rows, base, p = {}, CC.getBase(), LXCC.player()
    if base then
        add(rows, info("state", TC("Center"), where(p, base.x, base.y), "good"))
        add(rows, info("posts", TC("GuardPosts"), tostring(#(base.posts or {}))))
    else
        add(rows, info("state", TC("StatusNoBase"), nil, "warn"))
        add(rows, info("hint", TC("SetBaseHint")))
    end
    if Home.shared() and #Home.partners(n) > 0 then add(rows, info("shared", T("base_shared"))) end
    add(rows, { id = "set", text = TC("SetBase"), confirm = base ~= nil, tip = T(base and "base_move_tip" or "base_set_tip"), run = function() return CC.setBaseHere() end })
    local radius = CC.getBaseRadiusSetting()
    local nearest = RADII[1]
    for _, value in ipairs(RADII) do if math.abs(value - radius) < math.abs(nearest - radius) then nearest = value end end
    local row = choice("radius", TC("ProtectionRadius"), RADII, nearest, function() return radius .. " " .. TC("Tiles") end, function(v) return CC.setBaseRadiusValue(v) end)
    row.tip = T("radius_tip")
    add(rows, row)
    if base then
        add(rows, gap("g1"))
        local m = picker(rows, n)
        add(rows, { id = "post", text = TC("SetGuardPost"), off = not m and TC("Msg_SelectRecruit") or nil, tip = T("post_tip"), run = function() return CC.addGuardPostHere() end })
        add(rows, { id = "noposts", text = TC("RemovePosts"), off = #(base.posts or {}) == 0 and T("no_posts") or nil, confirm = true, run = function() return CC.clearGuardPosts() end })
        add(rows, gap("g2"))
        local left = CC.getBarricadeCooldownRemaining()
        add(rows, {
            id = "barricade", text = TC("BarricadeBase"), right = left > 0 and string.format("%d:%02d", math.floor(left / 60), left % 60) or nil, tip = T("barricade_tip"),
            off = left > 0 and T("barricade_wait") or nil, run = function() return CC.barricadeBase() end,
        })
        add(rows, { id = "unbarricade", text = TC("RemoveBarricades"), confirm = true, run = function() return CC.unbarricadeBase() end })
        add(rows, { id = "remove", text = TC("RemoveBase"), color = "bad", confirm = true, tip = T("base_remove_tip"), run = function() return CC.clearBase() end })
    end
    return rows
end

-- =====================================================================
-- Contratos
-- =====================================================================

local function rewardText(index)
    local points, cash = P.getMissionReward(index), P.getMissionCashReward(index)
    return points == 1 and TC("MissionReward_One", cash) or TC("MissionReward_Many", cash, points)
end

function Pages.Contracts(w, n)
    local rows, p = {}, LXCC.player()
    local missions = P.getMissions()
    add(rows, info("points", TC("Skills_Points"), tostring(P.getSkillPoints()), "text"))
    if #missions == 0 then add(rows, info("need", TC("Contracts_NeedRecruit"), nil, "warn")) end
    for i, mission in ipairs(missions) do
        local active, ready = mission.state == "active", P.canTurnIn(i)
        local x, y = mission.destX or mission.zoneX, mission.destY or mission.zoneY
        add(rows, gap("g" .. i))
        add(rows, {
            id = "c" .. i, text = P.missionTitle(i), right = P.missionStateText(i), color = ready and "good" or active and "warn" or nil,
            tip = P.missionRequirement(i) .. ". " .. rewardText(i) .. ".",
            aText = active and TC("Mission_TurnIn") or TC("Mission_Accept"),
            run = function() if active then return P.turnInMission(i) end return P.acceptMission(i) end,
            x = active and function() return LXCC.Jobs.abandon(n, i) end or nil, xConfirm = true, xText = T("hint_abandon"),
        })
        add(rows, info("d" .. i, active and x and where(p, x, y) or P.missionRequirement(i), rewardText(i)))
    end
    return rows
end

-- =====================================================================
-- Mercado negro
-- =====================================================================

local STATE_MS = 5000

function Pages.BlackMarket(w, n)
    if not BM.isEnabled() then return { info("off", TC("Market_Disabled"), nil, "warn") } end
    local now, p = getTimestampMs(), LXCC.player()
    if now - (w.marketAt or 0) > STATE_MS then
        w.marketAt = now
        BM.requestState()
    end
    local rows, owned = { every = 3000 }, Home.ownedAll(p)
    local bills = LXCC.Loot.countTypes(p:getInventory(), { "Base.Money" })
    add(rows, info("balance", TC("Market_Balance"), "$" .. BM.getBalance(), "good"))
    add(rows, {
        id = "deposit", text = TC("Market_Deposit"), right = T("bills", bills), off = bills == 0 and TC("Msg_NoCashBills") or nil,
        tip = T("deposit_tip", BM.CASH_VALUE), run = function() return BM.depositAll() end,
    })
    w.goods = w.goods or CC.BlackMarketCategories[1]
    add(rows, choice("category", TC("Market_Category"), CC.BlackMarketCategories, w.goods, function(v) return TC("MarketCat_" .. v) end, function(v) w.goods = v end))
    for _, entry in ipairs(CC.BlackMarketCatalog) do
        if entry.category == w.goods then
            local id, stock, price, mine = entry.id, BM.getStock(entry.id), BM.getPrice(entry.id), owned[entry.fullType] or 0
            local sale = BM.getSpecialDiscount(id)
            local broke = price > BM.getBalance()
            add(rows, {
                id = "b" .. id, text = Home.goodsName(entry), right = T("goods", price, stock) .. (mine > 0 and "  " .. T("goods_mine", mine) or ""),
                color = sale > 0 and "good" or (broke or stock < 1) and "dim" or nil,
                tip = T("goods_tip", math.floor(price / 2)) .. (sale > 0 and " " .. T("goods_sale", sale) or ""),
                aText = TC("Market_Buy"), run = function() return BM.buy(id) end,
                x = mine > 0 and function() return BM.sell(id) end or nil, xText = mine > 0 and T("hint_sell") or nil,
            })
        end
    end
    return rows, TC("Market_Title") .. "  $" .. BM.getBalance()
end

-- =====================================================================
-- Comercio: en la misma pantalla va de mano en mano; en linea, por el servidor
-- =====================================================================

local function tradeHere(w, n)
    local rows, others = { every = 2000 }, Home.partners(n)
    if #others == 0 then
        add(rows, info("alone", T("trade_alone"), nil, "warn"))
        add(rows, info("alone2", T("trade_alone2")))
        return rows
    end
    local to = others[1]
    for _, other in ipairs(others) do if other.n == w.partner then to = other end end
    local row = choice("to", T("trade_to"), others, to, function(v) return v.name end, function(v) w.partner = v.n end)
    row.right = to.name .. (to.near and "" or "  (" .. T("too_far") .. ")")
    row.tip = T("trade_tip")
    add(rows, row)
    add(rows, kindRow(w))
    itemRows(rows, pile(CC.getPlayerInventoryEntries(), w.kind), function(entry) return Home.give(n, entry.item, to.n) end, T("hint_give"))
    return rows
end

local function tradeOnline(w, n)
    local rows, names = { every = 2000 }, {}
    for _, name in pairs(BM.getPlayers()) do
        name = tostring(type(name) == "table" and (name.username or name.name) or name)
        if name ~= CC.localUsername() then names[#names + 1] = name end
    end
    for i, entry in ipairs(BM.getInbox()) do
        add(rows, { id = "in" .. i, text = TC("Trade_Inbox") .. ": " .. tostring(entry.label), right = tostring(entry.from or ""), aText = TC("Trade_Claim"), color = "good",
            run = function() return BM.claim(i) end })
    end
    if #names == 0 then
        add(rows, info("alone", TC("Trade_NeedRecipient"), nil, "warn"))
        return rows
    end
    local to = names[1]
    for _, name in ipairs(names) do if name == w.recipient then to = name end end
    add(rows, choice("to", T("trade_to"), names, to, function(v) return v end, function(v) w.recipient = v end))
    add(rows, kindRow(w))
    itemRows(rows, pile(CC.getPlayerInventoryEntries(), w.kind), function(entry) return BM.trade(entry.item, to) end, TC("Trade_Send"))
    return rows
end

function Pages.Trade(w, n)
    if LXCC.isLocalGame() then return tradeHere(w, n), TC("Trade_Title") end
    return tradeOnline(w, n), TC("Trade_Title")
end

-- =====================================================================
-- Habilidades
-- =====================================================================

function Pages.Skills(w, n)
    local rows = {}
    local m = picker(rows, n)
    local points = P.getSkillPoints()
    add(rows, info("points", TC("Skills_Points"), tostring(points), points > 0 and "good" or "dim"))
    if not m then return rows end
    add(rows, gap("g1"))
    local skills, spent, key = P.getSkills(m), 0, m.key
    for _, name in ipairs(P.SkillKeys) do
        local level = skills[name] or 0
        spent = spent + level
        add(rows, {
            id = "s" .. name, text = TC("Skill_" .. name), right = level .. " / " .. P.MaxSkillLevel, tip = TC("SkillTip_" .. name), aText = T("hint_raise"),
            off = level >= P.MaxSkillLevel and TC("Skill_MaxReached") or points < 1 and TC("Skill_NoPoints") or nil,
            run = function() return P.addSkill(CC.members[key], name) end,
        })
    end
    add(rows, gap("g2"))
    add(rows, { id = "reset", text = TC("Skill_Reset"), color = "bad", confirm = true, tip = TC("Skill_ResetHint"), off = spent == 0 and TC("Skill_NothingToReset") or nil,
        run = function() return P.resetSkills(CC.members[key]) end })
    add(rows, info("how", T("points_how")))
    return rows, TC("Skills_Title")
end

-- =====================================================================
-- Sistemas: que hacen solos, y los botones
-- =====================================================================

local SYSTEMS = { { "AutoFollow", "sys_follow" }, { "AutoProtect", "sys_protect" }, { "Healing", "sys_heal" }, { "SmartLoot", "sys_loot" }, { "AmmoShare", "sys_ammo" }, { "VehicleFollow", "sys_vehicle" } }

function Pages.Systems(w, n)
    local rows = {}
    local function lines(id, text, color)
        for i, line in ipairs(LXCC.Window.wrap(text, w.width - 40, UIFont.Small)) do add(rows, info(id .. i, line, nil, color)) end
    end
    for _, system in ipairs(SYSTEMS) do
        add(rows, info(system[1], TC(system[1]), nil, "title"))
        lines(system[1], T(system[2]))
    end
    add(rows, gap("g1"))
    add(rows, info("help", T("help"), nil, "title"))
    lines("help", T(LXCC.Window.hasPad(n) and "help_pad" or "help_keys", LXCC.keyName and LXCC.keyName() or "F9"))
    return rows
end

return Pages
