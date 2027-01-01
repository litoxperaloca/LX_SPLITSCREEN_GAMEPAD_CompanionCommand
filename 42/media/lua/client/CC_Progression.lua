-- LX_SPLITSCREEN_GAMEPAD_CompanionCommand: lee el ORIGINAL de Companion Command instalado
-- (media/lua/client/CC_Progression.lua),
-- le aplica estos parches en memoria y lo ejecuta. Si el original cambia y un parche no
-- encaja, se omite y se avisa en pantalla y en console.txt.
-- Generado por gen_companioncommand_split.py: no editar a mano.
require "LXCC_Core"
require "LXCC_Core"

return LXCC.LoadPatched("media/lua/client/CC_Progression.lua", {
    {
        id = "el_jugador_que_corresponde",
        count = 1,
        find = [=[
local P=CC.Progression
]=],
        repl = [=[
local P=CC.Progression
local getPlayer=LXCC.player
]=],
    },
    {
        id = "contrato_de_comida",
        optional = true,
        count = 1,
        find = [=[
"Base.CannedBeans"]=],
        repl = [=[
"Base.TinnedBeans"]=],
    },
    {
        id = "no_tirar_los_aceptados",
        count = 1,
        find = [=[
    if CC.countMembers()==0 then d.missions={}; return d.missions end
]=],
        repl = [=[
    if CC.countMembers()==0 then return LXCC.keepActive(d) end
]=],
    },
    {
        id = "no_tirar_los_aceptados_2",
        count = 1,
        find = [=[
or not missionTargetValid(m) then table.remove(d.missions,i) end
]=],
        repl = [=[
or (m.state~="active" and not missionTargetValid(m)) then table.remove(d.missions,i) end
]=],
    },
    {
        id = "contar_en_las_mochilas",
        group = "mochilas",
        count = 1,
        find = [=[
local function countInventoryTypes(inv,types)
]=],
        repl = [=[
local function countInventoryTypes(inv,types)
    do return LXCC.Loot.countTypes(inv,types) end
]=],
    },
    {
        id = "entregar_de_las_mochilas",
        group = "mochilas",
        count = 1,
        find = [=[
local function removeMissionItems(inv,t,amount)
]=],
        repl = [=[
local function removeMissionItems(inv,t,amount)
    do return LXCC.Loot.takeTypes(getPlayer(),t.types,amount) end
]=],
    },
    {
        id = "zona_de_cada_jugador",
        count = 1,
        find = [=[
if Events.OnZombieDead then Events.OnZombieDead.Add(onMissionKill) end
]=],
        repl = [=[
Events.OnZombieDead.Add(function(z) if LXCC.onKill then LXCC.onKill(onMissionKill)(z) end end)
]=],
    },
    {
        id = "escoltas_un_solo_reloj",
        count = 1,
        find = [=[
Events.OnTick.Add(specialMissionTick)
]=],
        repl = [=[

]=],
    },
})
