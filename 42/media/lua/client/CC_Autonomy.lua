-- LX_SPLITSCREEN_GAMEPAD_CompanionCommand: lee el ORIGINAL de Companion Command instalado
-- (media/lua/client/CC_Autonomy.lua),
-- le aplica estos parches en memoria y lo ejecuta. Si el original cambia y un parche no
-- encaja, se omite y se avisa en pantalla y en console.txt.
-- Generado por gen_companioncommand_split.py: no editar a mano.
require "LXCC_Core"
require "LXCC_Core"

return LXCC.LoadPatched("media/lua/client/CC_Autonomy.lua", {
    {
        id = "el_jugador_que_corresponde",
        count = 1,
        find = [=[
local A=CC.Autonomy
]=],
        repl = [=[
local A=CC.Autonomy
local getPlayer=LXCC.player
]=],
    },
    {
        id = "amenazas_nearestThreat",
        count = 1,
        find = [=[
local function nearestThreat(m,p,rad)
]=],
        repl = [=[
local function nearestThreat(m,p,rad)
    do return LXCC.Threat.near(m,p,rad) end
]=],
    },
    {
        id = "amenazas_nearestPlayerThreat",
        count = 1,
        find = [=[
local function nearestPlayerThreat(m,p,rad)
]=],
        repl = [=[
local function nearestPlayerThreat(m,p,rad)
    do return LXCC.Threat.nearPlayer(p,rad) end
]=],
    },
    {
        id = "rescate_con_limite",
        count = 1,
        find = [=[
    if playerRescueLogic(m,p,rescueBase) then return end
]=],
        repl = [=[
    if LXCC.mayRescue(m,p) and playerRescueLogic(m,p,rescueBase) then return end
]=],
    },
    {
        id = "quedarse_y_defenderse",
        count = 1,
        find = [=[
        ensureStayProgram(m,p)
        if Bandit and Bandit.ForceStationary then
            pcall(function() Bandit.ForceStationary(m.npc,true) end)
        end
        m.autoState="ON WATCH"
]=],
        repl = [=[
        ensureStayProgram(m,p)
        LXCC.holdStill(m)
]=],
    },
    {
        id = "asiento_para_el_otro_jugador",
        count = 1,
        find = [=[
            local forwardVector=Vector3f.new(vx,vy,0)
]=],
        repl = [=[
            local forwardVector=Vector3f.new(vx,vy,0)
            if not LXCC.seatFree(m,p,pv) then m.autoState="TO VEHICLE"; return true end
]=],
    },
    {
        id = "reaparecer_en_un_lugar_libre",
        count = 1,
        find = [=[
    local sq=getCell():getGridSquare(math.floor(p:getX()+2),math.floor(p:getY()+2),p:getZ())
]=],
        repl = [=[
    local sq=LXCC.nextTo(p)
]=],
    },
    {
        id = "municion_de_a_uno",
        count = 1,
        find = [=[
        if CC.tick%CC.Config.AmmoShareInterval==0 then
]=],
        repl = [=[
        if LXCC.ammoTurn(m) then
]=],
    },
    {
        id = "puestos_una_vez",
        group = "puestos",
        count = 1,
        find = [=[
local function assignedGuardStillTravelling()
]=],
        repl = [=[
local function guardsOnTheWay()
]=],
    },
    {
        id = "puestos_una_vez_2",
        group = "puestos",
        count = 1,
        find = [=[
local function baseDuty(m,p,base)
]=],
        repl = [=[
local function assignedGuardStillTravelling() return LXCC.guardTravelling(guardsOnTheWay) end

local function baseDuty(m,p,base)
]=],
    },
    {
        id = "objetos_por_tipo",
        count = 1,
        find = [=[
local function itemCat(it)
]=],
        repl = [=[
local function itemCat(it)
    do return LXCC.Loot.cat(it) end
]=],
    },
    {
        id = "cuenta_por_tipo",
        count = 1,
        find = [=[
local function inventoryCountByCategory(m,cat)
]=],
        repl = [=[
local function inventoryCountByCategory(m,cat)
    do return LXCC.Loot.countOf(m,cat) end
]=],
    },
    {
        id = "puntaje_por_tipo",
        count = 1,
        find = [=[
local function smartScore(m,it)
]=],
        repl = [=[
local function smartScore(m,it)
    do return LXCC.Loot.score(m,it) end
]=],
    },
    {
        id = "busqueda_por_zonas",
        count = 1,
        find = [=[
local function findLoot(m,p)
]=],
        repl = [=[
local function findLoot(m,p)
    do return LXCC.Loot.find(m,p) end
]=],
    },
})
