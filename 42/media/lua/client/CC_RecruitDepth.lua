-- LX_SPLITSCREEN_GAMEPAD_CompanionCommand: lee el ORIGINAL de Companion Command instalado
-- (media/lua/client/CC_RecruitDepth.lua),
-- le aplica estos parches en memoria y lo ejecuta. Si el original cambia y un parche no
-- encaja, se omite y se avisa en pantalla y en console.txt.
-- Generado por gen_companioncommand_split.py: no editar a mano.
require "LXCC_Core"
require "LXCC_Core"

return LXCC.LoadPatched("media/lua/client/CC_RecruitDepth.lua", {
    {
        id = "el_jugador_que_corresponde",
        count = 1,
        find = [=[
local RD=CC.RecruitDepth
]=],
        repl = [=[
local RD=CC.RecruitDepth
local getPlayer=LXCC.player
]=],
    },
    {
        id = "animo_un_solo_reloj",
        count = 1,
        find = [=[
Events.OnTick.Add(tick)
]=],
        repl = [=[
LXCC.depthTick=function() RD._tick=179; tick() end
]=],
    },
})
