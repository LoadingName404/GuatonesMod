-- ============================================================
-- guatonesmod/debug/cl_debug_monitor.lua
-- Monitor de rendimiento CLIENT-SIDE
-- Uso: escribe "gm_cl_report" en tu consola para ver y enviar al servidor
-- ============================================================

if not CLIENT then return end

-- Cache de globales (recomendacion del PDF)
local SysTime      = SysTime
local FrameTime    = FrameTime
local math_max     = math.max
local math_floor   = math.floor
local LocalPlayer  = LocalPlayer
local surface      = surface

-- ============================================================
-- CONFIG
-- ============================================================
local CFG = {
    -- Umbral ms para marcar HUDPaint hook como lento
    hudpaint_slow_ms   = 2.0,
    -- Umbral ms para marcar Think hook como lento
    think_slow_ms      = 1.0,
    -- Frames para promediar FPS
    fps_avg_frames     = 120,
    -- Mostrar HUD debug en pantalla
    show_hud           = true,
    -- Solo muestra HUD si eres superadmin
    hud_superadmin_only = false,
}

-- ============================================================
-- ESTADO INTERNO
-- ============================================================
local _fps_samples     = {}
local _fps_current     = 0
local _fps_min         = 9999
local _fps_max         = 0
local _fps_avg         = 0

local _hudStats        = {}   -- [hookName] = { calls, totalTime, maxTime, slow }
local _thinkStats      = {}
local _startTime       = SysTime()
local _frameCount      = 0
local _lastHUDWrap     = false

-- ============================================================
-- MEDICION DE FPS
-- ============================================================
hook.Add("Think", "GDebug_FPSTracker", function()
    local ft = FrameTime()
    if ft <= 0 then return end

    local fps = 1 / ft
    _fps_current = fps
    _fps_min = math.min(_fps_min, fps)
    _fps_max = math_max(_fps_max, fps)

    table.insert(_fps_samples, fps)
    if #_fps_samples > CFG.fps_avg_frames then
        table.remove(_fps_samples, 1)
    end

    -- Promedio
    local sum = 0
    for _, v in ipairs(_fps_samples) do sum = sum + v end
    _fps_avg = sum / #_fps_samples

    _frameCount = _frameCount + 1
end)


-- ============================================================
-- WRAPPER DE HUDPaint (mide cada hook registrado en HUDPaint)
-- ============================================================
local function WrapHUDHooks()
    if _lastHUDWrap then return end
    _lastHUDWrap = true
    _hudStats   = {}
    _thinkStats = {}

    -- PASO 1: snapshot antes de tocar nada (mismo patron que sv)
    local hookTable   = hook.GetTable()
    local snapHUD     = {}
    local snapThink   = {}

    for hookName, fn in pairs(hookTable["HUDPaint"] or {}) do
        if type(fn) == "function" then snapHUD[hookName] = fn end
    end
    for hookName, fn in pairs(hookTable["Think"] or {}) do
        if type(fn) == "function" then snapThink[hookName] = fn end
    end

    -- PASO 2: wrappear HUDPaint
    local countHUD = 0
    for hookName, fn in pairs(snapHUD) do
        local _fn   = fn
        local stat  = { calls=0, totalTime=0, maxTime=0, slow=0 }
        _hudStats[hookName] = stat

        hook.Add("HUDPaint", hookName, function(...)
            local t0 = SysTime()
            local ok, r1, r2 = pcall(_fn, ...)
            local dt = (SysTime() - t0) * 1000

            stat.calls     = stat.calls + 1
            stat.totalTime = stat.totalTime + dt
            stat.maxTime   = math_max(stat.maxTime, dt)
            if dt > CFG.hudpaint_slow_ms then stat.slow = stat.slow + 1 end

            if ok then return r1, r2 end
        end)
        countHUD = countHUD + 1
    end

    -- PASO 3: wrappear Think (saltar nuestros propios hooks)
    local countThink = 0
    for hookName, fn in pairs(snapThink) do
        if hookName ~= "GDebug_FPSTracker" then
            local _fn   = fn
            local stat  = { calls=0, totalTime=0, maxTime=0, slow=0 }
            _thinkStats[hookName] = stat

            hook.Add("Think", hookName, function(...)
                local t0 = SysTime()
                local ok, r1, r2 = pcall(_fn, ...)
                local dt = (SysTime() - t0) * 1000

                stat.calls     = stat.calls + 1
                stat.totalTime = stat.totalTime + dt
                stat.maxTime   = math_max(stat.maxTime, dt)
                if dt > CFG.think_slow_ms then stat.slow = stat.slow + 1 end

                if ok then return r1, r2 end
            end)
            countThink = countThink + 1
        end
    end

    chat.AddText(Color(100,220,100),
        string.format("[GDebug] Wrapping activo: %d HUDPaint + %d Think hooks.", countHUD, countThink))
end


-- ============================================================
-- HUD DE DEBUG EN PANTALLA
-- (se dibuja solo si show_hud = true)
-- ============================================================
local _hudFont = "GDebugFont"
surface.CreateFont(_hudFont, {
    font   = "Courier New",
    size   = 14,
    weight = 400,
})

local _hudFontTitle = "GDebugFontTitle"
surface.CreateFont(_hudFontTitle, {
    font   = "Courier New",
    size   = 16,
    weight = 700,
})

hook.Add("HUDPaint", "GDebug_HUDOverlay", function()
    if not CFG.show_hud then return end

    local ply = LocalPlayer()
    if not IsValid(ply) then return end
    if CFG.hud_superadmin_only and not ply:IsSuperAdmin() then return end

    local x, y = 10, 200
    local lh    = 16  -- line height

    local function DrawLine(text, r, g, b)
        surface.SetFont(_hudFont)
        -- Fondo semitransparente
        local tw = surface.GetTextSize(text)
        surface.SetDrawColor(0, 0, 0, 140)
        surface.DrawRect(x - 2, y - 1, tw + 6, lh)
        -- Texto
        draw.SimpleText(text, _hudFont, x, y, Color(r or 255, g or 255, b or 255))
        y = y + lh
    end

    -- Color segun FPS
    local fpsR, fpsG, fpsB = 100, 255, 100
    if _fps_avg < 30 then
        fpsR, fpsG, fpsB = 255, 60, 60
    elseif _fps_avg < 50 then
        fpsR, fpsG, fpsB = 255, 200, 50
    end

    DrawLine("[ GDebug Client ]", 150, 220, 255)
    DrawLine(string.format("FPS: %3d  Avg: %3d  Min: %3d  Max: %3d",
        math_floor(_fps_current),
        math_floor(_fps_avg),
        math_floor(_fps_min),
        math_floor(_fps_max)),
        fpsR, fpsG, fpsB)
    DrawLine(string.format("Frames: %d  Uptime: %.0fs", _frameCount, SysTime() - _startTime), 180, 180, 180)

    -- Hooks lentos detectados
    local slowCount = 0
    for _, stat in pairs(_hudStats)  do if stat.slow > 0 then slowCount = slowCount + 1 end end
    for _, stat in pairs(_thinkStats) do if stat.slow > 0 then slowCount = slowCount + 1 end end

    if slowCount > 0 then
        DrawLine(string.format("! Hooks lentos detectados: %d  (gm_cl_report)", slowCount), 255, 80, 80)
    else
        DrawLine("Hooks: sin problemas detectados", 100, 220, 100)
    end

    DrawLine("gm_cl_report = reporte completo", 160, 160, 160)
end)


-- ============================================================
-- GENERADOR DE REPORTE CLIENTE
-- ============================================================
local function GenerateClientReport()
    local lines = {}
    local function add(s) table.insert(lines, s) end

    local uptime = SysTime() - _startTime

    add("=============================================================")
    add("  GUATONESMOD - REPORTE RENDIMIENTO CLIENTE")
    add(string.format("  Jugador: %s  |  Uptime: %.0fs  |  Frames: %d",
        IsValid(LocalPlayer()) and LocalPlayer():Nick() or "?",
        uptime, _frameCount))
    add("=============================================================")

    -- FPS
    add("")
    add("[ FPS ]")
    add(string.format("  Actual: %.1f   Promedio: %.1f   Min: %.1f   Max: %.1f",
        _fps_current, _fps_avg, _fps_min, _fps_max))

    local rating = "BUENO"
    if _fps_avg < 30 then rating = "CRITICO - jugador con lag severo"
    elseif _fps_avg < 50 then rating = "BAJO - posibles microlags"
    elseif _fps_avg < 60 then rating = "ACEPTABLE" end
    add("  Estado: " .. rating)

    -- HUDPaint hooks
    add("")
    add("[ HUDPaint HOOKS - por tiempo total ]")
    if not _lastHUDWrap then
        add("  (sin datos - usa gm_cl_start primero)")
    else
        add(string.format("  %-35s %8s %10s %10s %6s",
            "Hook Name", "Llamadas", "Total(ms)", "Max(ms)", "Lentos"))
        add("  " .. string.rep("-", 75))

        local list = {}
        for name, stat in pairs(_hudStats) do
            table.insert(list, { name=name, calls=stat.calls, total=stat.totalTime, max=stat.maxTime, slow=stat.slow })
        end
        table.sort(list, function(a,b) return a.total > b.total end)

        for i, h in ipairs(list) do
            if i > 20 then break end
            local flag = h.slow > 0 and " <<<LENTO" or ""
            add(string.format("  %-35s %8d %10.3f %10.3f %6d%s",
                h.name:sub(1,35), h.calls, h.total, h.max, h.slow, flag))
        end
    end

    -- Think hooks cliente
    add("")
    add("[ Think CLIENT HOOKS - por tiempo total ]")
    if not _lastHUDWrap then
        add("  (sin datos - usa gm_cl_start primero)")
    else
        add(string.format("  %-35s %8s %10s %10s %6s",
            "Hook Name", "Llamadas", "Total(ms)", "Max(ms)", "Lentos"))
        add("  " .. string.rep("-", 75))

        local list = {}
        for name, stat in pairs(_thinkStats) do
            table.insert(list, { name=name, calls=stat.calls, total=stat.totalTime, max=stat.maxTime, slow=stat.slow })
        end
        table.sort(list, function(a,b) return a.total > b.total end)

        for i, h in ipairs(list) do
            if i > 20 then break end
            local flag = h.slow > 0 and " <<<LENTO" or ""
            add(string.format("  %-35s %8d %10.3f %10.3f %6d%s",
                h.name:sub(1,35), h.calls, h.total, h.max, h.slow, flag))
        end
    end

    -- Cantidad de hooks registrados client-side
    add("")
    add("[ HOOKS REGISTRADOS CLIENT-SIDE ]")
    local hookTable = hook.GetTable()
    local eventCounts = {}
    for evName, hooks in pairs(hookTable) do
        local count = 0
        for _ in pairs(hooks) do count = count + 1 end
        table.insert(eventCounts, { event=evName, count=count })
    end
    table.sort(eventCounts, function(a,b) return a.count > b.count end)
    for i, e in ipairs(eventCounts) do
        if i > 15 then break end
        add(string.format("  %-40s %d hooks", e.event, e.count))
    end

    add("")
    add("=============================================================")
    add("  FIN REPORTE CLIENTE - " .. os.date("%H:%M:%S"))
    add("=============================================================")

    return table.concat(lines, "\n")
end


-- ============================================================
-- COMANDOS DE CONSOLA CLIENTE
-- ============================================================
concommand.Add("gm_cl_start", function()
    WrapHUDHooks()
    _fps_min = 9999
    _fps_max = 0
    _startTime = SysTime()
    _frameCount = 0
    print("[GDebug] Monitoreo cliente iniciado.")
end, nil, "Inicia monitoreo client-side")

concommand.Add("gm_cl_hud_toggle", function()
    CFG.show_hud = not CFG.show_hud
    print("[GDebug] HUD " .. (CFG.show_hud and "activado" or "desactivado"))
end, nil, "Toggle del HUD de debug")

concommand.Add("gm_cl_report", function()
    -- Iniciar wrapper si no estaba activo
    if not _lastHUDWrap then WrapHUDHooks() end

    local report = GenerateClientReport()
    -- Imprimir local
    print(report)
    -- Enviar al servidor para que el admin lo vea
    net.Start("GDebug_ClientReport")
    net.WriteString(report:sub(1, 60000))
    net.SendToServer()
end, nil, "Genera y envia reporte de rendimiento al servidor")

concommand.Add("gm_cl_reset", function()
    _fps_min    = 9999
    _fps_max    = 0
    _fps_samples = {}
    _hudStats   = {}
    _thinkStats = {}
    _startTime  = SysTime()
    _frameCount = 0
    _lastHUDWrap = false
    print("[GDebug] Stats cliente reiniciadas.")
end, nil, "Reinicia estadisticas cliente")

-- Recibir reporte del servidor y mostrarlo
net.Receive("GDebug_Report", function()
    local report = net.ReadString()
    print(report)
end)

print("[GDebug] Monitor cliente cargado. Comandos: gm_cl_start | gm_cl_report | gm_cl_hud_toggle")