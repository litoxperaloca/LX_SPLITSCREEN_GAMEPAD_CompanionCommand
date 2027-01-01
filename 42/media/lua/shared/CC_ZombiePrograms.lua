-- LX_SPLITSCREEN_GAMEPAD_CompanionCommand: lee el ORIGINAL de Companion Command instalado
-- (media/lua/shared/CC_ZombiePrograms.lua),
-- le aplica estos parches en memoria y lo ejecuta. Si el original cambia y un parche no
-- encaja, se omite y se avisa en pantalla y en console.txt.
-- Generado por gen_companioncommand_split.py: no editar a mano.
require "LXCC_Core"
require "LXCC_Core"

return LXCC.LoadPatched("media/lua/shared/CC_ZombiePrograms.lua", {
    {
        id = "programas_amenazas",
        count = 1,
        find = [=[
local function findThreat(bandit, radius)
]=],
        repl = [=[
local function findThreat(bandit, radius)
    if LXCC.Threat then return LXCC.Threat.target(bandit,radius) end
]=],
    },
    {
        id = "programas_solo_la_gente",
        count = 1,
        find = [=[
    local list=getCell():getZombieList()
    for i=0,list:size()-1 do
        local z=list:get(i)
        if z~=bandit then
]=],
        repl = [=[
    local list=LXCC.banditList and LXCC.banditList() or getCell():getZombieList()
    for i=0,list:size()-1 do
        local z=list:get(i)
        if z~=bandit then
]=],
    },
})
