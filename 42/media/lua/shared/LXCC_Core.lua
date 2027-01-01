--[[
    LX_SPLITSCREEN_GAMEPAD_CompanionCommand - nucleo (global LXCC).

    Los archivos de este mod que viven en la MISMA ruta que uno de Companion Command leen el ORIGINAL instalado, le
    aplican reemplazos literales verificados y lo ejecutan en memoria (LXCC_Patch). Nada del autor se redistribuye ni
    se pisa en disco.

    El original guarda todo para una sola persona: sus reclutas, el elegido, su base, su dinero. Aca cada jugador local
    tiene lo suyo, y LXCC.as(n, fn) corre una funcion del original como si ese jugador fuera el unico (LXCC_Players).
]]

LXCC = LXCC or {}

require("LXCC_Patch").install(LXCC, require("LXCC_Target"), "LoadPatched")

LXCC.MAX = 4
LXCC.current = 0 -- el jugador local para el que corre ahora el codigo del original

-- Opciones, con lo de fabrica (LXCC_Options).
LXCC.cfg = LXCC.cfg or {
    shared = true, -- base y dinero del mercado, los mismos para todos los de la pantalla
    seats = true, -- los reclutas dejan asiento a los otros jugadores
    hud = true, -- boton CC en pantalla para quien juega con mouse
    classic = false, -- ventana del original para el jugador 1, si juega solo
    log = false, -- registro de diagnostico del original
    key = Keyboard and Keyboard.KEY_F9 or 67,
}

-- El Lua del juego no trae next().
function LXCC.any(t)
    for _ in pairs(t) do return true end
    return false
end

-- El siguiente (by = 1) o el anterior (by = -1), dando la vuelta. En el Lua del juego -1 % 8 da -1 y no 7.
function LXCC.step(i, by, count) return (i - 1 + by + count) % count + 1 end

-- Una partida de una sola persona, o de varias en la misma pantalla. En linea manda el servidor.
function LXCC.isLocalGame() return not (isClient and isClient()) and not (isServer and isServer()) end

-- Companion Command esta y cargo entero. Lo preguntan los archivos de client/, que el juego carga en cualquier orden.
function LXCC.ready()
    if LXCC.loaded == nil then
        if LXCC.isTargetActive() then require "CC_Init" end
        LXCC.loaded = CompanionCommand ~= nil and CompanionCommand.recruit ~= nil and BanditZombie ~= nil
    end
    return LXCC.loaded
end

-- Lo que el original cree que es "el jugador".
function LXCC.player()
    return getSpecificPlayer(LXCC.current)
end

-- =====================================================================
-- El nombre con el que se guarda cada cuadrilla
-- =====================================================================

-- El original usa getUsername(). En una partida local el juego solo se lo pone al jugador 1, y al entrar: los demas, y
-- el que empieza un personaje nuevo despues de morir, se llaman todos "Bob". Nombre y apellido es lo mismo que ya
-- guardaba para el jugador 1, asi que las partidas empezadas siguen valiendo.
local function fullName(player)
    local desc = player:getDescriptor()
    local name = desc and (tostring(desc:getForename() or "") .. tostring(desc:getSurname() or "")) or ""
    return name ~= "" and name or nil
end

function LXCC.squadName(player)
    if not player or not LXCC.isLocalGame() then return nil end
    local name = fullName(player)
    if not name then return nil end
    local num = player:getPlayerNum()
    for i = 0, num - 1 do
        local other = getSpecificPlayer(i)
        if other and other ~= player and fullName(other) == name then return name .. "#" .. (num + 1) end
    end
    return name
end

return LXCC
