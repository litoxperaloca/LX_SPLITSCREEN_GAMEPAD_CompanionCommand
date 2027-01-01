-- LX_SPLITSCREEN_GAMEPAD_CompanionCommand: lee el ORIGINAL de Companion Command instalado
-- (media/lua/shared/CC_BlackMarketCatalog.lua),
-- le aplica estos parches en memoria y lo ejecuta. Si el original cambia y un parche no
-- encaja, se omite y se avisa en pantalla y en console.txt.
-- Generado por gen_companioncommand_split.py: no editar a mano.
require "LXCC_Core"
require "LXCC_Core"

return LXCC.LoadPatched("media/lua/shared/CC_BlackMarketCatalog.lua", {
    {
        id = "objeto_cargador_m16",
        optional = true,
        count = 1,
        find = [=[
fullType="Base.M16Clip"]=],
        repl = [=[
fullType="Base.556Clip"]=],
    },
    {
        id = "objeto_porotos",
        optional = true,
        count = 1,
        find = [=[
fullType="Base.CannedBeans"]=],
        repl = [=[
fullType="Base.TinnedBeans"]=],
    },
    {
        id = "objeto_atun",
        optional = true,
        count = 1,
        find = [=[
fullType="Base.TinnedTuna"]=],
        repl = [=[
fullType="Base.TunaTin"]=],
    },
    {
        id = "objeto_agua",
        optional = true,
        count = 1,
        find = [=[
fullType="Base.WaterBottleFull"]=],
        repl = [=[
fullType="Base.WaterBottle"]=],
    },
    {
        id = "objeto_cargador_308",
        optional = true,
        count = 1,
        find = [=[
    {id="308_mag", category="magazines", fullType="Base.308Clip", label=".308 Magazine", price=260},
]=],
        repl = [=[
]=],
    },
})
