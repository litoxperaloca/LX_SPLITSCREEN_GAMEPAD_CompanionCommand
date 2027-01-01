-- LX_SPLITSCREEN_GAMEPAD_CompanionCommand: lee el ORIGINAL de Companion Command instalado
-- (media/lua/client/CC_AmbientSpawn.lua),
-- le aplica estos parches en memoria y lo ejecuta. Si el original cambia y un parche no
-- encaja, se omite y se avisa en pantalla y en console.txt.
-- Generado por gen_companioncommand_split.py: no editar a mano.
require "LXCC_Core"
require "LXCC_Core"

return LXCC.LoadPatched("media/lua/client/CC_AmbientSpawn.lua", {
    {
        id = "el_jugador_que_corresponde",
        count = 1,
        find = [=[
local CC=CompanionCommand
]=],
        repl = [=[
local CC=CompanionCommand
local getPlayer=LXCC.player
]=],
    },
    {
        id = "sueltos_cerca_de_quien",
        count = 1,
        find = [=[
local function hasHostileNear(z,radius)
]=],
        repl = [=[
local function hasHostileNear(z,radius)
    do return LXCC.Threat.hostileNear(z,radius) end
]=],
    },
    {
        id = "sueltos_solo_la_gente",
        count = "*",
        find = [=[
getCell():getZombieList()]=],
        repl = [=[
LXCC.banditList()]=],
    },
    {
        id = "sueltos_lejos_de_todos",
        count = 1,
        find = [=[
        if not (CC.isInsideAnyKnownBase and ]=],
        repl = [=[
        if LXCC.farFromAll(tx,ty) and not (CC.isInsideAnyKnownBase and ]=],
    },
    {
        id = "sueltos_un_solo_reloj",
        count = 1,
        find = [=[
Events.OnTick.Add(CC.Ambient.tick)
Events.OnTick.Add(CC.Ambient.antiStuckTick)
Events.OnTick.Add(CC.Ambient.baseAvoidanceTick)
]=],
        repl = [=[

]=],
    },
})
