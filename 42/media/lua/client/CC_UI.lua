-- LX_SPLITSCREEN_GAMEPAD_CompanionCommand: lee el ORIGINAL de Companion Command instalado
-- (media/lua/client/CC_UI.lua),
-- le aplica estos parches en memoria y lo ejecuta. Si el original cambia y un parche no
-- encaja, se omite y se avisa en pantalla y en console.txt.
-- Generado por gen_companioncommand_split.py: no editar a mano.
require "LXCC_Core"
require "LXCC_Core"

return LXCC.LoadPatched("media/lua/client/CC_UI.lua", {
    {
        id = "boton_en_la_mitad_de_cada_uno",
        count = 1,
        find = [=[
Events.OnCreatePlayer.Add(function() createHud() end)
]=],
        repl = [=[

]=],
    },
})
