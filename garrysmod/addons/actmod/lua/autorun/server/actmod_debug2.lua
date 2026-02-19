-- ========================================
-- ActMod Debug v2 - Movement + Corte por suelo
-- Diagnostica:
--   1) Emotes externos con Movement que no tienen MoveDir/MoveSpeed en GTabActO
--   2) Problema de corte de animación por OnGround() falso
-- ========================================
-- Uso:
--   actmod_debug2_movement    -> problema 1
--   actmod_debug2_groundcut   -> problema 2
--   actmod_debug2_player      -> estado del jugador activo
--   actmod_debug2_full        -> todo junto
-- ========================================

if CLIENT then return end

local function P(msg, col)
    col = col or Color(200,200,200)
    MsgC(col, "[ActMod-Debug2] " .. tostring(msg) .. "\n")
end
local function OK(m)    P(m, Color(100,255,120)) end
local function ERR(m)   P(m, Color(255,100,100)) end
local function WARN(m)  P(m, Color(255,220,100)) end
local function INFO(m)  P(m, Color(150,200,255)) end
local function HDR(m)   P("\n========================================\n  " .. m .. "\n========================================", Color(255,255,100)) end

-- ----------------------------------------
-- DIAGNÓSTICO 1: Movement en emotes externos
-- ----------------------------------------
local function DiagMovement()
    HDR("DIAGNÓSTICO 1: Movement en emotes externos")

    if not A_AM or not A_AM.ActMod or not A_AM.ActMod.GTabActO then
        ERR("ActMod no disponible")
        return
    end

    local files = file.Find("actmod/am_animc/*", "LUA") or {}
    INFO("Archivos en am_animc/: " .. #files)

    local totalWithMovement = 0
    local missingMoveDir    = 0   -- tiene Movement pero GTabActO[kt] no tiene MoveDir
    local missingEntry      = 0   -- tiene Movement pero GTabActO[kt] no existe
    local okMovement        = 0
    local missingWlk        = 0   -- tipo 3 pero GTabActWlk no tiene la entrada

    P(string.format("  %-60s %-8s %-10s %-10s %-10s %-10s %-8s",
        "KEY", "Type", "Speed", "MoveDir", "MoveSpeed", "AalowAnim", "GTabWlk"), Color(200,200,255))
    P(string.rep("-", 130), Color(100,100,100))

    for _, fname in ipairs(files) do
        if string.sub(fname,-4) == ".lua" then
            local ok, data = pcall(function() return include("actmod/am_animc/" .. fname) end)
            if ok and istable(data) then
                for k, v in pairs(data) do
                    if istable(v) and istable(v.Movement) then
                        local k2 = string.lower(tostring(k):gsub("%s+$",""))
                        local kt = "amod_cumact_" .. k2
                        totalWithMovement = totalWithMovement + 1

                        local mvType  = v.Movement.Type
                        local mvSpeed = v.Movement.Speed
                        local hasValidMovement = isnumber(mvType) and isnumber(mvSpeed)

                        local entry = A_AM.ActMod.GTabActO[kt]
                        local inO         = entry ~= nil
                        local hasMoveDir  = inO and entry["MoveDir"]  ~= nil
                        local hasMoveSpd  = inO and entry["MoveSpeed"] ~= nil
                        local hasAalow    = inO and entry["AalowAnim"] ~= nil
                        local hasWlk      = A_AM.ActMod.GTabActWlk and A_AM.ActMod.GTabActWlk[kt] ~= nil

                        local color
                        local status
                        if not inO then
                            missingEntry = missingEntry + 1
                            color  = Color(255,80,80)
                            status = "NO_ENTRY"
                        elseif not hasMoveDir then
                            missingMoveDir = missingMoveDir + 1
                            color  = Color(255,180,50)
                            status = "NO_MOVEDIR"
                        else
                            okMovement = okMovement + 1
                            color = Color(100,255,120)
                            status = "OK"
                        end

                        -- Para tipo 3 con Motion, verificar GTabActWlk
                        local wlkStatus = "N/A"
                        if isnumber(mvType) and math.Round(mvType) == 3 then
                            if hasWlk then
                                wlkStatus = "OK"
                            else
                                wlkStatus = "MISS"
                                missingWlk = missingWlk + 1
                            end
                        end

                        P(string.format("  %-60s %-8s %-10s %-10s %-10s %-10s %-8s  [%s]",
                            kt,
                            tostring(mvType),
                            tostring(mvSpeed),
                            hasMoveDir  and tostring(entry["MoveDir"])   or "---",
                            hasMoveSpd  and tostring(entry["MoveSpeed"]) or "---",
                            hasAalow    and "SI"                         or "NO",
                            wlkStatus,
                            status
                        ), color)
                    end
                end
            end
        end
    end

    P("")
    INFO("Total emotes con Movement en archivos .lua: " .. totalWithMovement)
    if missingEntry  > 0 then ERR("Sin entrada en GTabActO (completo): " .. missingEntry)  end
    if missingMoveDir > 0 then ERR("Tienen entrada pero SIN MoveDir:    " .. missingMoveDir) end
    if missingWlk    > 0 then WARN("Tipo-3 sin entrada en GTabActWlk:   " .. missingWlk)   end
    if okMovement    > 0 then OK( "Correctamente configurados:          " .. okMovement)    end

    -- Mostrar contenido actual de GTabActWlk para referencia
    if A_AM.ActMod.GTabActWlk then
        local wlkCount = table.Count(A_AM.ActMod.GTabActWlk)
        INFO("\nGTabActWlk actual: " .. wlkCount .. " entradas")
        for kt, wlk in pairs(A_AM.ActMod.GTabActWlk) do
            P(string.format("    %-55s static=%-30s walk=%s", kt, tostring(wlk.static), tostring(wlk.walk)), Color(150,150,255))
        end
    else
        ERR("GTabActWlk no existe o es nil")
    end
end

-- ----------------------------------------
-- DIAGNÓSTICO 2: Corte por OnGround
-- ----------------------------------------
local function DiagGroundCut()
    HDR("DIAGNÓSTICO 2: Corte de animación por OnGround()")

    if not A_AM or not A_AM.ActMod then
        ERR("ActMod no disponible")
        return
    end

    -- Estado del convar clave
    local groundConvar = GetConVarNumber("actmod_sv_a_ground")
    INFO("actmod_sv_a_ground = " .. tostring(groundConvar))
    if groundConvar == 1 then
        WARN("  -> El servidor CORTA emotes cuando el jugador no está en el suelo")
        WARN("     Esto puede causar cortes falsos en emotes con Movement (saltos de animación)")
    else
        OK("  -> El convar está desactivado (emotes no se cortan por estar en el aire)")
    end

    P("")
    INFO("actmod_sv_a_move = " .. tostring(GetConVarNumber("actmod_sv_a_move")))
    INFO("actmod_sv_typmovecl = " .. tostring(GetConVarNumber("actmod_sv_typmovecl")))

    -- Estado de cada jugador activo
    P("")
    INFO("Estado de jugadores activos:")
    local activePlayers = 0
    for _, pl in ipairs(player.GetAll()) do
        if IsValid(pl) and pl:A_ActMod_GetIsAct() then
            activePlayers = activePlayers + 1
            local tmpDir    = pl:GetNWString("A_ActMod.TmpDir","")
            local actTime   = pl:GetNWInt("A_AM.ActTime", 0)
            local onGround  = pl:OnGround()
            local moveDir   = pl:GetNWInt("A_ActMod.MoveDir", 0)
            local moveSpd   = pl:GetNWInt("A_AM.MoveSpeed", 0)
            local isActing  = pl:A_ActMod_IsActing()

            -- Determinar si el emote es de duración fija o infinito
            local timeStatus
            if actTime == -2 then
                timeStatus = "INFINITO (loop)"
            else
                timeStatus = "fijo, expira en " .. string.format("%.1f", actTime - CurTime()) .. "s"
            end

            local entryInfo = "---"
            if A_AM.ActMod.GTabActO[tmpDir] then
                local e = A_AM.ActMod.GTabActO[tmpDir]
                entryInfo = string.format("noRAgain=%s AutoReAnim=%s MoveDir=%s",
                    tostring(e["noRAgain"]),
                    tostring(e["AutoReAnim"]),
                    tostring(e["MoveDir"]))
            end

            local col = onGround and Color(100,255,120) or Color(255,100,100)
            P(string.format("  [%s]", pl:Nick()), Color(255,255,100))
            P(string.format("    Emote:    %s", tmpDir), Color(200,200,200))
            P(string.format("    IsActing: %s | ActTime: %s", tostring(isActing), timeStatus), col)
            P(string.format("    OnGround: %s | MoveDir: %d | MoveSpeed: %d", tostring(onGround), moveDir, moveSpd), col)
            P(string.format("    GTabActO: %s", entryInfo), Color(180,180,220))

            if not onGround and groundConvar == 1 then
                ERR("    !! ESTE JUGADOR SERÍA CORTADO AHORA MISMO por OnGround() == false !!")
            end
        end
    end

    if activePlayers == 0 then
        WARN("Ningún jugador con emote activo en este momento")
    end

    -- Analizar emotes de am_animc/ que podrían causar falsos positivos
    P("")
    INFO("Emotes externos con Movement tipo 1 o 2 (avance lineal) que podrían causar despegue:")
    local files = file.Find("actmod/am_animc/*", "LUA") or {}
    local riskCount = 0
    for _, fname in ipairs(files) do
        if string.sub(fname,-4) == ".lua" then
            local ok, data = pcall(function() return include("actmod/am_animc/" .. fname) end)
            if ok and istable(data) then
                for k, v in pairs(data) do
                    if istable(v) and istable(v.Movement) and isnumber(v.Movement.Type) and isnumber(v.Movement.Speed) then
                        local mvType = math.Round(v.Movement.Type)
                        if mvType == 1 or mvType == 2 then
                            local k2 = string.lower(tostring(k):gsub("%s+$",""))
                            local kt = "amod_cumact_" .. k2
                            local spd = v.Movement.Speed
                            -- Alta velocidad = más riesgo de perder contacto con suelo
                            local risk = spd > 80 and "RIESGO ALTO" or spd > 40 and "riesgo medio" or "riesgo bajo"
                            local col = spd > 80 and Color(255,100,100) or spd > 40 and Color(255,200,100) or Color(150,220,150)
                            P(string.format("    %-55s tipo=%d vel=%-6s %s", kt, mvType, tostring(spd), risk), col)
                            riskCount = riskCount + 1
                        end
                    end
                end
            end
        end
    end
    if riskCount == 0 then OK("Ninguno encontrado") end

    P("")
    WARN("CAUSA MÁS PROBABLE del corte:")
    WARN("  Los emotes construidos por el fix (v3.1) tienen 'noRAgain=true' porque")
    WARN("  BuildGTabActOEntry usa cfg.Repeat=nil -> rama else -> noRAgain=true.")
    WARN("  Con noRAgain, el emote tiene duración FIJA = secuencia de la animación.")
    WARN("  Si la animación dura 3s, el emote se corta en 3s aunque el jugador quiera")
    WARN("  seguir. Esto se parece a un 'corte por estar en el aire' pero es otro bug.")
    WARN("  Verificar en actmod_debug2_player si ActTime es fijo o -2 (infinito).")
end

-- ----------------------------------------
-- DIAGNÓSTICO 3: Estado detallado de un jugador
-- ----------------------------------------
local function DiagPlayer()
    HDR("DIAGNÓSTICO 3: Estado de jugadores (todos)")

    for _, pl in ipairs(player.GetAll()) do
        if IsValid(pl) and pl:IsPlayer() then
            local tmpDir  = pl:GetNWString("A_ActMod.TmpDir","")
            local dir     = pl:GetNWString("A_ActMod.Dir","")
            local isAct   = pl:A_ActMod_GetIsAct()
            local isActg  = pl:A_ActMod_IsActing()
            local actTime = pl:GetNWInt("A_AM.ActTime", 0)
            local moveDir = pl:GetNWInt("A_ActMod.MoveDir", 0)
            local moveSpd = pl:GetNWInt("A_AM.MoveSpeed", 0)
            local onGnd   = pl:OnGround()

            P(string.format("[%s]", pl:Nick()), Color(255,255,100))
            P(string.format("  IsAct=%s IsActing=%s OnGround=%s",
                tostring(isAct), tostring(isActg), tostring(onGnd)),
                (isAct and not onGnd) and Color(255,150,50) or Color(180,220,180))
            P(string.format("  TmpDir='%s'  Dir='%s'", tmpDir, dir), Color(200,200,200))

            if actTime == -2 then
                P("  ActTime=-2 (INFINITO / loop)", Color(100,255,120))
            elseif actTime == 0 then
                P("  ActTime=0 (sin emote)", Color(150,150,150))
            else
                local rem = actTime - CurTime()
                local col = rem > 0 and Color(200,255,150) or Color(255,100,100)
                P(string.format("  ActTime=%.1f (expira en %.2fs)", actTime, rem), col)
            end

            P(string.format("  MoveDir=%d  MoveSpeed=%d", moveDir, moveSpd), Color(180,180,255))
            P(string.format("  AalowAnim=%s  AalowAnim_MForward=%s",
                tostring(pl.AalowAnim), tostring(pl.AalowAnim_MForward)), Color(180,180,255))

            if tmpDir ~= "" and A_AM.ActMod.GTabActO[tmpDir] then
                local e = A_AM.ActMod.GTabActO[tmpDir]
                P("  GTabActO entry:", Color(150,200,255))
                P(string.format("    ID_ACT=%s  GetName=%s", tostring(e["ID_ACT"]), tostring(e["GetName"])), Color(200,200,200))
                P(string.format("    noRAgain=%s  AutoReAnim=%s  NoStop=%s",
                    tostring(e["noRAgain"]), tostring(e["AutoReAnim"]), tostring(e["NoStop"])), Color(200,200,200))
                P(string.format("    MoveDir=%s  MoveSpeed=%s  AalowAnim=%s",
                    tostring(e["MoveDir"]), tostring(e["MoveSpeed"]), tostring(e["AalowAnim"])), Color(200,200,200))
                P(string.format("    RNAnim=%s", tostring(e["RNAnim"])), Color(200,200,200))
            elseif tmpDir ~= "" then
                ERR("  GTabActO['" .. tmpDir .. "'] NO EXISTE")
            end
        end
    end
end

-- ----------------------------------------
-- DIAGNÓSTICO 4: Verificar si los emotes externos
-- tienen Repeat configurado (loop) o no (duración fija)
-- ----------------------------------------
local function DiagRepeat()
    HDR("DIAGNÓSTICO 4: Emotes con Repeat (loop infinito) vs sin Repeat (duración fija)")

    local files = file.Find("actmod/am_animc/*", "LUA") or {}
    local withRepeat    = 0
    local withoutRepeat = 0
    local withDuration  = 0

    P(string.format("  %-55s %-8s %-10s %-8s %-8s",
        "KEY", "Repeat", "Duration", "noRAgain", "AutoReA"), Color(200,200,255))
    P(string.rep("-", 100), Color(100,100,100))

    for _, fname in ipairs(files) do
        if string.sub(fname,-4) == ".lua" then
            local ok, data = pcall(function() return include("actmod/am_animc/" .. fname) end)
            if ok and istable(data) then
                for k, v in pairs(data) do
                    if istable(v) and v.Config then
                        local k2 = string.lower(tostring(k):gsub("%s+$",""))
                        local kt = "amod_cumact_" .. k2
                        local cfg = v.Config
                        local hasRepeat   = cfg.Repeat and true or false
                        local hasDuration = isnumber(cfg.Duration) and cfg.Duration > 0

                        if hasRepeat then withRepeat = withRepeat + 1
                        else withoutRepeat = withoutRepeat + 1 end
                        if hasDuration then withDuration = withDuration + 1 end

                        -- Verificar lo que está en GTabActO ahora mismo
                        local entry = A_AM.ActMod.GTabActO[kt]
                        local entryNoR   = entry and tostring(entry["noRAgain"])   or "N/A"
                        local entryAutoR = entry and tostring(entry["AutoReAnim"]) or "N/A"

                        -- Solo mostrar inconsistencias (Repeat=true pero noRAgain en entry)
                        local inconsistente = hasRepeat and entry and entry["noRAgain"]
                        if inconsistente then
                            P(string.format("  %-55s %-8s %-10s %-8s %-8s  !! INCONSISTENTE",
                                kt,
                                tostring(hasRepeat),
                                tostring(hasDuration and cfg.Duration or "-"),
                                entryNoR, entryAutoR
                            ), Color(255,100,100))
                        end
                    end
                end
            end
        end
    end

    P("")
    INFO("Emotes con Repeat=true (deberían ser infinitos/loop): " .. withRepeat)
    INFO("Emotes sin Repeat (duración fija por secuencia):       " .. withoutRepeat)
    INFO("Emotes con Duration explícita:                         " .. withDuration)
    WARN("\nIMPORTANTE: Si un emote NO tiene Repeat y NO tiene Duration,")
    WARN("  su duración = duración de la secuencia de animación del modelo.")
    WARN("  El fix v3.1 pone noRAgain=true para estos, lo que es CORRECTO.")
    WARN("  Si los emotes se cortan muy rápido, la causa es otra (ver Diag 2).")
end

-- ----------------------------------------
-- Comandos
-- ----------------------------------------
concommand.Add("actmod_debug2_movement", function(ply)
    if IsValid(ply) and not ply:IsSuperAdmin() then return end
    DiagMovement()
end)

concommand.Add("actmod_debug2_groundcut", function(ply)
    if IsValid(ply) and not ply:IsSuperAdmin() then return end
    DiagGroundCut()
end)

concommand.Add("actmod_debug2_player", function(ply)
    if IsValid(ply) and not ply:IsSuperAdmin() then return end
    DiagPlayer()
end)

concommand.Add("actmod_debug2_repeat", function(ply)
    if IsValid(ply) and not ply:IsSuperAdmin() then return end
    DiagRepeat()
end)

concommand.Add("actmod_debug2_full", function(ply)
    if IsValid(ply) and not ply:IsSuperAdmin() then return end
    DiagMovement()
    DiagGroundCut()
    DiagRepeat()
    DiagPlayer()
end)

MsgC(Color(100,255,200), "[ActMod-Debug2] Cargado.\n")
MsgC(Color(150,200,255), "  actmod_debug2_movement  -> problema Movement en emotes externos\n")
MsgC(Color(150,200,255), "  actmod_debug2_groundcut -> problema corte por OnGround\n")
MsgC(Color(150,200,255), "  actmod_debug2_repeat    -> verificar loop vs duración fija\n")
MsgC(Color(150,200,255), "  actmod_debug2_player    -> estado detallado de jugadores\n")
MsgC(Color(150,200,255), "  actmod_debug2_full      -> todo junto\n")