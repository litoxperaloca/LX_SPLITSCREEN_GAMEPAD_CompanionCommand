-- LX_SPLITSCREEN_GAMEPAD_CompanionCommand: lee el ORIGINAL de Companion Command instalado
-- (media/lua/client/CC_Bandits.lua),
-- le aplica estos parches en memoria y lo ejecuta. Si el original cambia y un parche no
-- encaja, se omite y se avisa en pantalla y en console.txt.
-- Generado por gen_companioncommand_split.py: no editar a mano.
require "LXCC_Core"
require "LXCC_Core"

return LXCC.LoadPatched("media/lua/client/CC_Bandits.lua", {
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
        id = "textos_antes_de_usarlos",
        count = 1,
        find = [=[
function CC.getBrain(npc)
]=],
        repl = [=[
local function T(key,...) return getText("UI_CC_"..key,...) end

function CC.getBrain(npc)
]=],
    },
})
