-- LX_SPLITSCREEN_GAMEPAD_CompanionCommand: lee el ORIGINAL de Companion Command instalado
-- (media/lua/client/CC_Network.lua),
-- le aplica estos parches en memoria y lo ejecuta. Si el original cambia y un parche no
-- encaja, se omite y se avisa en pantalla y en console.txt.
-- Generado por gen_companioncommand_split.py: no editar a mano.
require "LXCC_Core"
require "LXCC_Core"

return LXCC.LoadPatched("media/lua/client/CC_Network.lua", {
    {
        id = "el_jugador_que_corresponde",
        count = 1,
        find = [=[
local CC = CompanionCommand
]=],
        repl = [=[
local CC = CompanionCommand
local getPlayer=LXCC.player
]=],
    },
    {
        id = "mensajes_para_cada_jugador",
        count = 1,
        find = [=[
Events.OnServerCommand.Add(CC.onServerCommand)
]=],
        repl = [=[
Events.OnServerCommand.Add(function(...) return LXCC.dispatch(...) end)
]=],
    },
})
