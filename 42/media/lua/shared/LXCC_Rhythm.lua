--[[
    LX_SPLITSCREEN_GAMEPAD_CompanionCommand - a que ritmo corre cada cosa.

    El original engancha ocho funciones a OnTick y casi todas recorren la lista entera de zombis. Aca hay un solo
    reloj, en milisegundos y no en cuadros: cada tarea dice cada cuanto y bajo que condicion corre, y por cuadro corren
    pocas para que no caigan juntas.
]]

require "LXCC_Core"

local tasks, order = {}, {}
local MOST = 2 -- tareas con intervalo, por cuadro

-- every: ms entre corridas; 0, en cada cuadro. when: condicion barata, opcional.
function LXCC.task(name, every, fn, when)
    local task = tasks[name]
    if not task then
        task = { name = name }
        tasks[name] = task
        order[#order + 1] = task
        task.late = #order * 41
    end
    task.every, task.fn, task.when = every, fn, when
end

-- Que corra en el proximo cuadro.
function LXCC.soon(name)
    if tasks[name] then tasks[name].at = 0 end
end

-- Un error en una tarea no frena a las demas, y se escribe una sola vez.
function LXCC.try(name, fn, ...)
    local ok, result = pcall(fn, ...)
    if ok then return result end
    LXCC.failed = LXCC.failed or {}
    if not LXCC.failed[name] then
        LXCC.failed[name] = tostring(result)
        LXCC.log("error en " .. name .. ": " .. tostring(result))
    end
    return nil
end

local first = 1
function LXCC.tick()
    local now, done, count = getTimestampMs(), 0, #order
    for i = 0, count - 1 do
        local task = order[(first + i - 1) % count + 1]
        if not task.at then task.at = now + task.late end
        if now >= task.at and (task.every == 0 or done < MOST) then
            if not task.when or LXCC.try(task.name, task.when, now) then
                if task.every > 0 then done = done + 1 end
                LXCC.try(task.name, task.fn, now)
            end
            task.at = now + task.every
        end
    end
    -- La que quedo para despues empieza primera en el cuadro que viene.
    first = first % math.max(1, count) + 1
end

return LXCC
