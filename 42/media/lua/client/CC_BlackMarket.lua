-- LX_SPLITSCREEN_GAMEPAD_CompanionCommand: lee el ORIGINAL de Companion Command instalado
-- (media/lua/client/CC_BlackMarket.lua),
-- le aplica estos parches en memoria y lo ejecuta. Si el original cambia y un parche no
-- encaja, se omite y se avisa en pantalla y en console.txt.
-- Generado por gen_companioncommand_split.py: no editar a mano.
require "LXCC_Core"
require "LXCC_Core"

return LXCC.LoadPatched("media/lua/client/CC_BlackMarket.lua", {
    {
        id = "el_jugador_que_corresponde",
        count = 1,
        find = [=[
local BM=CC.BlackMarket
]=],
        repl = [=[
local BM=CC.BlackMarket
local getPlayer=LXCC.player
]=],
    },
    {
        id = "dinero_de_la_partida",
        count = 1,
        find = [=[
    local md=p:getModData(); md.CompanionCommand=md.CompanionCommand or {}; md.CompanionCommand.blackMarket=md.CompanionCommand.blackMarket or {balance=0,stock={},lastRestock=0,inbox={}}
    local d=md.CompanionCommand.blackMarket; d.stock=d.stock or {}; d.inbox=d.inbox or {}
]=],
        repl = [=[
    local d=LXCC.wallet(p); d.stock=d.stock or {}; d.inbox=d.inbox or {}
]=],
    },
})
