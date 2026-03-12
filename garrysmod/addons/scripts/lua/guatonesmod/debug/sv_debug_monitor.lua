-- ============================================================
-- guatonesmod/debug/sv_debug_monitor.lua
-- Monitor de rendimiento SERVER-SIDE
-- Uso: en consola escribe "gm_perf_report" para ver el reporte
-- ============================================================

if not SERVER then return end

-- ============================================================
-- CONFIG
-- ============================================================
local CFG = {
    -- Umbral en ms para marcar un hook como "lento"
    hook_slow_threshold_ms  = 0.5,
    -- Cada cuantos segundos samplea los timers activos
    timer_sample_interval   = 10,
    -- Cuantos frames de Think acumula antes de promediar
    think_sample_frames     = 300,
    -- Mostrar hooks con 0 llamadas en el reporte
    show_zero_hooks         = false,
}

-- ============================================================
-- ESTADO INTERNO
-- ============================================================
local _hookStats   = {}   -- [eventName][hookName] = { calls, totalTime, maxTime, slow }
local _netStats    = {}   -- [msgName] = { sends, totalBytes }
local _timerSnap   = {}   -- snapshot de timers al momento del reporte
local _playerList  = {}   -- lista propia (evita player.GetAll constante)
local _startTime   = SysTime()

-- Cache de globales (recomendacion del PDF)
local SysTime      = SysTime
local hook_Add     = hook.Add
local hook_GetTable= hook.GetTable
local pairs        = pairs
local ipairs       = ipairs
local math_max     = math.max


-- ============================================================
-- TRACKING DE JUGADORES (lista propia, evita player.GetAll)
-- ============================================================
hook_Add("PlayerInitialSpawn", "GDebug_AddPlayer", function(ply)
    table.insert(_playerList, ply)
end)

hook_Add("PlayerDisconnected", "GDebug_RemovePlayer", function(ply)
    for k, v in ipairs(_playerList) do
        if v == ply then
            table.remove(_playerList, k)
            break
        end
    end
end)


-- ============================================================
-- INTERCEPTOR DE HOOKS
-- Wrappea todos los hooks registrados para medir su tiempo
-- Se activa con "gm_perf_start" y para con "gm_perf_stop"
-- ============================================================
local _hooking = false
local _originalHooks = {}

local function WrapHooks()
    if _hooking then
        MsgC(Color(220,180,100), "[GDebug] Ya esta activo. Usa gm_perf_reset primero si quieres reiniciar.\n")
        return
    end
    _hooking = true
    _hookStats    = {}
    _originalHooks = {}

    -- PASO 1: snapshot completo ANTES de tocar nada
    -- Evita que hook.Add durante la iteracion modifique la tabla que estamos leyendo
    local snapshot = {}
    local hookTable = hook_GetTable()
    for eventName, eventHooks in pairs(hookTable) do
        snapshot[eventName] = {}
        for hookName, fn in pairs(eventHooks) do
            if type(fn) == "function" then
                snapshot[eventName][hookName] = fn
            end
        end
    end

    -- PASO 2: wrappear usando el snapshot (la tabla original ya no se toca aqui)
    local wrapped = 0
    local skipped = 0
    for eventName, eventHooks in pairs(snapshot) do
        _hookStats[eventName]    = {}
        _originalHooks[eventName] = {}

        for hookName, fn in pairs(eventHooks) do
            -- Saltar nuestros propios hooks de debug para no crear recursion
            if hookName == "GDebug_AddPlayer"
            or hookName == "GDebug_RemovePlayer"
            then
                skipped = skipped + 1
            else
                _originalHooks[eventName][hookName] = fn

                local stat = { calls = 0, totalTime = 0, maxTime = 0, slow = 0 }
                _hookStats[eventName][hookName] = stat

                -- Capturar fn y stat en el closure (no usar variables del loop directamente)
                local _fn   = fn
                local _stat = stat
                hook.Add(eventName, hookName, function(...)
                    local t0 = SysTime()
                    local ok, r1, r2, r3, r4 = pcall(_fn, ...)
                    local dt = (SysTime() - t0) * 1000

                    if not ok then
                        -- Si el hook original explota, no queremos que rompa el monitor
                        -- Solo contabilizamos y dejamos pasar
                        _stat.calls     = _stat.calls + 1
                        _stat.totalTime = _stat.totalTime + dt
                        return
                    end

                    _stat.calls     = _stat.calls + 1
                    _stat.totalTime = _stat.totalTime + dt
                    _stat.maxTime   = math_max(_stat.maxTime, dt)
                    if dt > CFG.hook_slow_threshold_ms then
                        _stat.slow = _stat.slow + 1
                    end

                    -- Devolver hasta 4 valores de retorno (evita el table+unpack que causaba errores)
                    return r1, r2, r3, r4
                end)
                wrapped = wrapped + 1
            end
        end
    end

    MsgC(Color(100,220,100), string.format(
        "[GDebug] Hook wrapping activo: %d hooks wrapeados, %d omitidos.\n", wrapped, skipped))
    MsgC(Color(180,180,180), "[GDebug] Usa gm_perf_report para ver resultados.\n")
end

local function UnwrapHooks()
    if not _hooking then return end
    _hooking = false

    for eventName, hooks in pairs(_originalHooks) do
        for hookName, fn in pairs(hooks) do
            hook.Add(eventName, hookName, fn)
        end
    end
    _originalHooks = {}
    MsgC(Color(220,180,100), "[GDebug] Hook wrapping desactivado.\n")
end


-- ============================================================
-- INTERCEPTOR DE NET (mide mensajes enviados y tamaño)
-- ============================================================
local _netOrigWrite = net.Start and net.Start or nil
do
    local _originalStart = net.Start
    local _currentMsg    = ""
    local _currentSize   = 0

    net.Start = function(msgName, unreliable)
        _currentMsg  = msgName
        _currentSize = 0
        return _originalStart(msgName, unreliable)
    end

    -- Wrappear net.Send / net.Broadcast / net.SendToServer
    local function trackSend(bytes)
        if _currentMsg == "" then return end
        _netStats[_currentMsg] = _netStats[_currentMsg] or { sends = 0, totalBytes = 0 }
        _netStats[_currentMsg].sends      = _netStats[_currentMsg].sends + 1
        _netStats[_currentMsg].totalBytes = _netStats[_currentMsg].totalBytes + (bytes or 0)
        _currentMsg = ""
    end

    local _origBroadcast = net.Broadcast
    net.Broadcast = function()
        trackSend(net.BytesWritten and net.BytesWritten() or 0)
        return _origBroadcast()
    end

    local _origSend = net.Send
    net.Send = function(target, unreliable)
        trackSend(net.BytesWritten and net.BytesWritten() or 0)
        return _origSend(target, unreliable)
    end
end


-- ============================================================
-- SNAPSHOT DE TIMERS
-- ============================================================
local function SnapshotTimers()
    _timerSnap = {}
    -- timer.GetAll no existe en GMod, usamos lua_dumptimers internamente
    -- Pero podemos trackear los que creamos nosotros con un proxy de timer.Create
end

-- Proxy de timer.Create para rastrear timers activos
local _timerRegistry = {}
local _origTimerCreate = timer.Create
timer.Create = function(name, delay, reps, fn)
    _timerRegistry[name] = {
        delay = delay,
        reps  = reps,
        active = true,
        created = SysTime(),
    }
    return _origTimerCreate(name, delay, reps, fn)
end

local _origTimerRemove = timer.Remove
timer.Remove = function(name)
    if _timerRegistry[name] then
        _timerRegistry[name].active = false
    end
    return _origTimerRemove(name)
end

local _origTimerSimple = timer.Simple
local _simpleTimerCount = 0
timer.Simple = function(delay, fn)
    _simpleTimerCount = _simpleTimerCount + 1
    return _origTimerSimple(delay, fn)
end


-- ============================================================
-- GENERADOR DE REPORTE
-- ============================================================
local function PadRight(str, len)
    str = tostring(str)
    while #str < len do str = str .. " " end
    return str
end

local function FormatMS(ms)
    if ms < 1 then return string.format("%.3fms", ms) end
    return string.format("%.2fms", ms)
end

local function GenerateReport()
    local lines = {}
    local function add(s) table.insert(lines, s) end

    local uptime = SysTime() - _startTime
    local uptimeStr = string.format("%dh %dm %ds",
        math.floor(uptime/3600),
        math.floor((uptime%3600)/60),
        math.floor(uptime%60)
    )

    add("=============================================================")
    add("  GUATONESMOD - REPORTE DE RENDIMIENTO SERVIDOR")
    add("  Uptime: " .. uptimeStr .. "  |  Jugadores: " .. #_playerList)
    add("  Hook wrapping: " .. (_hooking and "ACTIVO" or "INACTIVO - usa gm_perf_start"))
    add("=============================================================")

    -- ---- HOOKS ----
    add("")
    add("[ HOOKS - Top por tiempo total ]")
    add(string.format("  %-35s %-25s %8s %10s %10s %6s",
        "Evento", "Hook Name", "Llamadas", "Total(ms)", "Max(ms)", "Lentos"))
    add("  " .. string.rep("-", 100))

    -- Recolectar y ordenar
    local hookList = {}
    for evName, hooks in pairs(_hookStats) do
        for hName, stat in pairs(hooks) do
            if stat.calls > 0 or CFG.show_zero_hooks then
                table.insert(hookList, {
                    event = evName,
                    name  = hName,
                    calls = stat.calls,
                    total = stat.totalTime,
                    max   = stat.maxTime,
                    slow  = stat.slow,
                })
            end
        end
    end
    table.sort(hookList, function(a, b) return a.total > b.total end)

    local shown = 0
    for _, h in ipairs(hookList) do
        if shown >= 30 then break end
        local flag = h.slow > 0 and " <<<LENTO" or ""
        add(string.format("  %-35s %-25s %8d %10s %10s %6d%s",
            h.event:sub(1,35),
            h.name:sub(1,25),
            h.calls,
            FormatMS(h.total),
            FormatMS(h.max),
            h.slow,
            flag
        ))
        shown = shown + 1
    end

    if #hookList == 0 then
        add("  (sin datos - usa gm_perf_start primero)")
    end

    -- ---- HOOKS POR EVENTO (cuantos hooks tiene cada evento) ----
    add("")
    add("[ HOOKS POR EVENTO - cantidad registrada ]")
    local hookTable = hook_GetTable()
    local eventCounts = {}
    for evName, hooks in pairs(hookTable) do
        local count = 0
        for _ in pairs(hooks) do count = count + 1 end
        table.insert(eventCounts, { event = evName, count = count })
    end
    table.sort(eventCounts, function(a,b) return a.count > b.count end)
    for i, e in ipairs(eventCounts) do
        if i > 20 then break end
        add(string.format("  %-40s %d hooks", e.event, e.count))
    end

    -- ---- TIMERS ----
    add("")
    add("[ TIMERS REGISTRADOS ]")
    add(string.format("  timer.Simple() llamados desde inicio: %d", _simpleTimerCount))
    add(string.format("  %-40s %-8s %-8s %-8s", "Nombre", "Delay", "Reps", "Estado"))
    add("  " .. string.rep("-", 70))

    local timerList = {}
    for name, t in pairs(_timerRegistry) do
        table.insert(timerList, { name=name, delay=t.delay, reps=t.reps, active=t.active })
    end
    table.sort(timerList, function(a,b) return a.delay < b.delay end)

    local activeCount = 0
    for _, t in ipairs(timerList) do
        if t.active then activeCount = activeCount + 1 end
        local estado = t.active and "ACTIVO" or "removido"
        add(string.format("  %-40s %-8s %-8s %-8s",
            tostring(t.name):sub(1,40),
            tostring(t.delay),
            tostring(t.reps == 0 and "inf" or t.reps),
            estado
        ))
    end
    add(string.format("  Total activos: %d / %d registrados", activeCount, #timerList))

    -- ---- NET ----
    add("")
    add("[ NET MESSAGES ]")
    add(string.format("  %-40s %8s %12s %10s",
        "Mensaje", "Envios", "Bytes Total", "Avg Bytes"))
    add("  " .. string.rep("-", 75))

    local netList = {}
    for msg, stat in pairs(_netStats) do
        table.insert(netList, { msg=msg, sends=stat.sends, bytes=stat.totalBytes })
    end
    table.sort(netList, function(a,b) return a.bytes > b.bytes end)

    for _, n in ipairs(netList) do
        local avg = n.sends > 0 and (n.bytes / n.sends) or 0
        add(string.format("  %-40s %8d %12d %10.1f",
            n.msg:sub(1,40), n.sends, n.bytes, avg))
    end
    if #netList == 0 then add("  (sin mensajes de red registrados)") end

    -- ---- JUGADORES ----
    add("")
    add("[ JUGADORES ACTUALES ]")
    if #_playerList == 0 then
        add("  (ninguno conectado)")
    else
        for _, ply in ipairs(_playerList) do
            if IsValid(ply) then
                add(string.format("  %-30s  Ping: %3dms  FPS aprox: ver cl_report",
                    ply:Nick(), ply:Ping()))
            end
        end
    end

    add("")
    add("=============================================================")
    add("  FIN DEL REPORTE - " .. os.date("%H:%M:%S"))
    add("  Para FPS de clientes: pide a cada jugador que escriba gm_cl_report")
    add("  Para reiniciar estadisticas: gm_perf_reset")
    add("=============================================================")

    return table.concat(lines, "\n")
end


-- ============================================================
-- COMANDOS DE CONSOLA
-- ============================================================
concommand.Add("gm_perf_start", function(ply)
    if IsValid(ply) and not ply:IsSuperAdmin() then return end
    WrapHooks()
end, nil, "Inicia el monitoreo de hooks (solo superadmin)")

concommand.Add("gm_perf_stop", function(ply)
    if IsValid(ply) and not ply:IsSuperAdmin() then return end
    UnwrapHooks()
end, nil, "Detiene el monitoreo de hooks")

concommand.Add("gm_perf_reset", function(ply)
    if IsValid(ply) and not ply:IsSuperAdmin() then return end
    _hookStats  = {}
    _netStats   = {}
    _timerRegistry = {}
    _simpleTimerCount = 0
    _startTime  = SysTime()
    MsgC(Color(100,200,255), "[GDebug] Estadisticas reiniciadas.\n")
end, nil, "Reinicia todas las estadisticas")

concommand.Add("gm_perf_report", function(ply)
    if IsValid(ply) and not ply:IsSuperAdmin() then return end
    local report = GenerateReport()

    -- Imprimir linea por linea (print() corta el output en consola de servidor)
    for _, line in ipairs(string.Explode("\n", report)) do
        MsgC(Color(220, 220, 220), line .. "\n")
    end

    -- Si lo ejecuto un jugador desde el juego, enviarle el reporte en chunks
    if IsValid(ply) then
        local CHUNK = 10000  -- net.WriteString tiene limite ~64KB, usamos chunks seguros
        local total = #report
        local sent  = 0
        local chunk_idx = 1

        while sent < total do
            local piece = report:sub(sent + 1, sent + CHUNK)
            local is_last = (sent + CHUNK) >= total

            net.Start("GDebug_Report")
            net.WriteUInt(chunk_idx, 8)  -- indice del chunk
            net.WriteBool(is_last)       -- es el ultimo?
            net.WriteString(piece)
            net.Send(ply)

            sent = sent + #piece
            chunk_idx = chunk_idx + 1
        end
    end
end, nil, "Genera reporte de rendimiento")

-- Registrar el mensaje net
util.AddNetworkString("GDebug_Report")
util.AddNetworkString("GDebug_ClientReport")

-- Recibir reporte de cliente en chunks
local _clReportBuf = {}
net.Receive("GDebug_ClientReport", function(len, ply)
    if not IsValid(ply) then return end
    local idx     = net.ReadUInt(8)
    local is_last = net.ReadBool()
    local piece   = net.ReadString()

    local sid = ply:SteamID()
    _clReportBuf[sid] = _clReportBuf[sid] or {}
    _clReportBuf[sid][idx] = piece

    if is_last then
        local full = table.concat(_clReportBuf[sid])
        _clReportBuf[sid] = nil
        MsgC(Color(150,220,255), "\n[GDebug] === REPORTE CLIENTE: " .. ply:Nick() .. " ===\n")
        for _, line in ipairs(string.Explode("\n", full)) do
            MsgC(Color(200, 240, 255), line .. "\n")
        end
        MsgC(Color(150,220,255), "[GDebug] === FIN REPORTE " .. ply:Nick() .. " ===\n")
    end
end)

MsgC(Color(100,220,100), "[GDebug] Monitor servidor cargado. Comandos: gm_perf_start | gm_perf_report | gm_perf_reset\n")