-- LX_SPLITSCREEN_GAMEPAD_CompanionCommand: lee el ORIGINAL de Companion Command instalado
-- (media/lua/client/CC_FriendlyPanic.lua),
-- le aplica estos parches en memoria y lo ejecuta. Si el original cambia y un parche no
-- encaja, se omite y se avisa en pantalla y en console.txt.
-- Generado por gen_companioncommand_split.py: no editar a mano.
require "LXCC_Core"
require "LXCC_Core"

return LXCC.LoadPatched("media/lua/client/CC_FriendlyPanic.lua", {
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
        id = "panico_de_cada_jugador",
        count = 1,
        find = [=[
if Events and Events.OnPlayerUpdate then
    Events.OnPlayerUpdate.Add(onPlayerUpdate)
]=],
        repl = [=[
if LXCC then
    -- lo hace LXCC_Jobs, por jugador y solo cuando sube
elseif Events and Events.OnPlayerUpdate then
    Events.OnPlayerUpdate.Add(onPlayerUpdate)
]=],
    },
})
