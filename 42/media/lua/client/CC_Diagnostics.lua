-- LX_SPLITSCREEN_GAMEPAD_CompanionCommand: lee el ORIGINAL de Companion Command instalado
-- (media/lua/client/CC_Diagnostics.lua),
-- le aplica estos parches en memoria y lo ejecuta. Si el original cambia y un parche no
-- encaja, se omite y se avisa en pantalla y en console.txt.
-- Generado por gen_companioncommand_split.py: no editar a mano.
require "LXCC_Core"
require "LXCC_Core"

return LXCC.LoadPatched("media/lua/client/CC_Diagnostics.lua", {
    {
        id = "el_jugador_que_corresponde",
        count = 1,
        find = [=[
local D=CC.Diagnostics
]=],
        repl = [=[
local D=CC.Diagnostics
local getPlayer=LXCC.player
]=],
    },
    {
        id = "registro_a_pedido",
        count = 3,
        find = [=[
CC.S("DiagnosticLogging",true)]=],
        repl = [=[
LXCC.logging()]=],
    },
    {
        id = "registro_solo_la_gente",
        count = 1,
        find = [=[
getCell() and getCell():getZombieList() or nil]=],
        repl = [=[
LXCC.banditList()]=],
    },
    {
        id = "registro_un_solo_reloj",
        count = 1,
        find = [=[
Events.OnTick.Add(D.tick)
]=],
        repl = [=[

]=],
    },
})
