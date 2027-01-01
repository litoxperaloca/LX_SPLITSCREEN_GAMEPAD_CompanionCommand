-- LX_SPLITSCREEN_GAMEPAD_CompanionCommand: lee el ORIGINAL de Companion Command instalado
-- (media/lua/client/CC_Core.lua),
-- le aplica estos parches en memoria y lo ejecuta. Si el original cambia y un parche no
-- encaja, se omite y se avisa en pantalla y en console.txt.
-- Generado por gen_companioncommand_split.py: no editar a mano.
require "LXCC_Core"
require "LXCC_Core"

return LXCC.LoadPatched("media/lua/client/CC_Core.lua", {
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
        id = "solo_la_gente",
        count = "*",
        find = [=[
getCell() and getCell():getZombieList() or nil]=],
        repl = [=[
LXCC.banditList()]=],
    },
    {
        id = "solo_la_gente_2",
        count = "*",
        find = [=[
getCell():getZombieList()]=],
        repl = [=[
LXCC.banditList()]=],
    },
    {
        id = "un_solo_reloj",
        count = 1,
        find = [=[
Events.OnTick.Add(CC.update)
]=],
        repl = [=[
LXCC.stabilize=stabilizeDisplayState
]=],
    },
    {
        id = "anotar_donde_quedo",
        count = 1,
        find = [=[
        ccDepth=m.ccDepth or old.ccDepth, ccBaseRole=m.ccBaseRole or old.ccBaseRole
    }
]=],
        repl = [=[
        ccDepth=m.ccDepth or old.ccDepth, ccBaseRole=m.ccBaseRole or old.ccBaseRole
    }
    if LXCC.jot then LXCC.jot(pd.roster[m.key],m) end
]=],
    },
    {
        id = "texto_elegir",
        optional = true,
        count = 2,
        find = [=[
"Rekrut und Gegenstand auswaehlen."]=],
        repl = [=[
T("Msg_SelectRecruit")]=],
    },
    {
        id = "texto_otro_grupo",
        optional = true,
        count = 2,
        find = [=[
"Dieser Rekrut gehoert einer anderen Gruppe."]=],
        repl = [=[
LXCC.text("other_group")]=],
    },
    {
        id = "texto_entregado",
        optional = true,
        count = 1,
        find = [=[
"Uebergeben: "..tostring(item:getDisplayName())]=],
        repl = [=[
LXCC.text("given",item:getDisplayName(),m.name)]=],
    },
    {
        id = "texto_recuperado",
        optional = true,
        count = 1,
        find = [=[
"Genommen: "..tostring(entry.item:getDisplayName())]=],
        repl = [=[
LXCC.text("taken",entry.item:getDisplayName(),m.name)]=],
    },
    {
        id = "texto_mano",
        optional = true,
        count = 1,
        find = [=[
"Primaer"]=],
        repl = [=[
LXCC.text("in_hand")]=],
    },
    {
        id = "texto_mano_2",
        optional = true,
        count = 1,
        find = [=[
"Sekundaer"]=],
        repl = [=[
LXCC.text("in_hand")]=],
    },
    {
        id = "texto_puesto",
        optional = true,
        count = 1,
        find = [=[
"Kleidung"]=],
        repl = [=[
LXCC.text("worn")]=],
    },
    {
        id = "texto_colgado",
        optional = true,
        count = 1,
        find = [=[
"Angelegt"]=],
        repl = [=[
LXCC.text("attached")]=],
    },
    {
        id = "texto_encima",
        optional = true,
        count = 1,
        find = [=[
T("WornLabel")]=],
        repl = [=[
T("InventoryLabel")]=],
    },
})
