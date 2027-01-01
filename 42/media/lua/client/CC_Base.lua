-- LX_SPLITSCREEN_GAMEPAD_CompanionCommand: lee el ORIGINAL de Companion Command instalado
-- (media/lua/client/CC_Base.lua),
-- le aplica estos parches en memoria y lo ejecuta. Si el original cambia y un parche no
-- encaja, se omite y se avisa en pantalla y en console.txt.
-- Generado por gen_companioncommand_split.py: no editar a mano.
require "LXCC_Core"
require "LXCC_Core"

return LXCC.LoadPatched("media/lua/client/CC_Base.lua", {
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
        id = "base_de_la_partida",
        group = "base",
        count = 1,
        find = [=[
local function pd()
]=],
        repl = [=[
local function pd()
    do return LXCC.baseData() end
]=],
    },
    {
        id = "base_de_la_partida_clave",
        group = "base",
        count = "*",
        find = [=[
CC.getGroupKey(getPlayer())]=],
        repl = [=[
LXCC.baseKey()]=],
    },
    {
        id = "base_de_la_partida_poner",
        group = "base",
        count = 1,
        find = [=[
    local g=CC.getGroupInfo(p)
    local old=CC.getBase()
]=],
        repl = [=[
    local g=LXCC.baseGroup()
    local old=CC.getBase()
]=],
    },
    {
        id = "base_de_la_partida_sacar",
        group = "base",
        count = 1,
        find = [=[
    local g=CC.getGroupInfo(getPlayer())
    CC.bases[g.key]=nil
]=],
        repl = [=[
    local g=LXCC.baseGroup()
    CC.bases[g.key]=nil
]=],
    },
    {
        id = "texto_barricadas",
        optional = true,
        count = 1,
        find = [=[
T("Msg_Barricaded",changed)]=],
        repl = [=[
LXCC.text("barricaded",changed)]=],
    },
    {
        id = "texto_sin_barricadas",
        optional = true,
        count = 1,
        find = [=[
T("Msg_NoBarricadesNeeded",#targets)]=],
        repl = [=[
LXCC.text("barricades_ok",#targets)]=],
    },
    {
        id = "texto_desbarricadas",
        optional = true,
        count = 1,
        find = [=[
T("Msg_Unbarricaded",changed)]=],
        repl = [=[
LXCC.text("unbarricaded",changed)]=],
    },
})
