-- ========================================
-- ActMod External Animations Fix v3.3
-- Soluciona:
--   1) Animaciones externas que desaparecen tras reload
--   2) 'Joining error! (Invalid data)' en emotes coop externos
--   3) '[SV] This act is unknown: fivexthirty' (key sin prefijo)
-- ========================================
-- Por qué pasa el problema 3:
--   GetActString() solo convierte "fivexthirty" -> "amod_cumact_fivexthirty"
--   si GTabActO["amod_cumact_fivexthirty"] existe Y tiene campos GetName e ID_ACT.
--   Si no existe, el servidor recibe la key sin prefijo y la rechaza.
--
-- Por qué GTabActO tenía 0 protegidas en v3.0:
--   AA_JetAllAddTabCAct no procesa los archivos am_animc/ en este servidor
--   (validación de checksum/GFilszFld en Linux bloquea el procesamiento).
--   El fix tomaba el snapshot cuando las entradas ya estaban ausentes -> 0.
--
-- Solución v3.1: construir las entradas de GTabActO Y GTabActCoop directamente
--   desde los archivos am_animc/*.lua, replicando la lógica de ActMod.
-- ========================================

if CLIENT then return end

local FIX = {
    debug = true,
    checkInterval = 2,
    knownExternalKeys  = {},  -- kt -> filename
    protectedGTabActO  = {},  -- kt -> entry completa con ID_ACT, GetName, etc.
    protectedGTabCoop  = {},  -- kt -> entry coop
    lastCountO = 0,
    lastCountC = 0,
    initialized = false,
    lastCheck = 0,
}

local function Log(msg, level)
    if not FIX.debug and level ~= "ERROR" then return end
    local color = Color(100, 255, 200)
    if level == "ERROR"   then color = Color(255, 100, 100)
    elseif level == "WARN"    then color = Color(255, 220, 100)
    elseif level == "SUCCESS" then color = Color(100, 255, 120)
    end
    MsgC(color, "[ActMod-Fix-v3.1] " .. tostring(msg) .. "\n")
end

local function WaitForActMod(callback, tries)
    tries = tries or 0
    if A_AM and A_AM.ActMod and A_AM.ActMod.GTabActO and A_AM.ActMod.GTabActCoop then
        callback()
    elseif tries < 120 then
        timer.Simple(0.5, function() WaitForActMod(callback, tries + 1) end)
    else
        Log("ERROR: ActMod no terminó de cargar (60s timeout)", "ERROR")
    end
end

-- ----------------------------------------
-- Construir entrada de GTabActO desde los datos del archivo .lua
-- Replica la lógica de AA_JetAllAddTabCAct en am_actmod_act.lua línea 69+
-- Los campos críticos que GetActString() necesita son: ID_ACT y GetName
-- ----------------------------------------
local function BuildGTabActOEntry(k, v)
    if not istable(v) or not v.Config then return nil end
    local cfg = v.Config
    if not cfg.Name or not cfg.Anim then return nil end
    local anim = tostring(cfg.Anim):gsub("%s+$", "")
    if anim == "" then return nil end

    local entry = {
        ID_ACT           = k,          -- key sin prefijo — CRITICO para GetActString()
        GetName          = cfg.Name,   -- nombre display  — CRITICO para GetActString()
        RNAnim           = anim,
        RNAnim_RDuration = true,
        class            = (isnumber(cfg.class) and cfg.class or 1),
    }

    if isnumber(cfg.Duration) and cfg.Duration > 0 then entry["time"] = cfg.Duration end
    if isnumber(cfg.Cycle)    then entry["Cycle"] = cfg.Cycle end
    if isnumber(cfg.Rate)     then entry["Rate"]  = cfg.Rate  end

    -- Repeat / noRAgain / AutoReAnim (replica lógica de AA_JetAllAddTabCAct)
    -- Con Repeat=true:  AutoReAnim=true  -> loops con PlySLoop==1 o PlySLoop==2
    -- Sin Repeat:       noRAgain=true + AutoReAnim=true -> loops con PlySLoop==2 (default)
    --                   (noRAgain solo bloquea el loop si es un numero, bool true lo permite)
    -- NOTA: No poner solo noRAgain=true sin AutoReAnim porque con PlySLoop==2 (default)
    --       el emote no repetiría: condicion es (PlySLoop==2 AND GokTableB/AutoReAnim)
    if cfg.Repeat then
        entry["AutoReAnim"] = true
    else
        entry["noRAgain"]   = true
        entry["AutoReAnim"] = true  -- necesario para que PlySLoop==2 (default) repita
    end

    -- Movement (replica exactamente la lógica de AA_JetAllAddTabCAct líneas 151-170)
    -- IMPORTANTE: MoveDir y MoveSpeed son necesarios para que el jugador se mueva
    -- durante el emote. Sin ellos el jugador queda quieto aunque la animación avance.
    -- GTabActWlk se llena en ScanAndBuild() después de crear la entrada, porque
    -- necesita la key "kt" con prefijo que no está disponible aquí.
    if istable(v.Movement) then
        local mvType  = v.Movement.Type
        local mvSpeed = v.Movement.Speed
        if isnumber(mvType) and isnumber(mvSpeed) then
            local tt_MoveDir = math.Clamp(math.Round(mvType), 1, 3)
            entry["MoveDir"]   = tt_MoveDir == 3 and 5 or tt_MoveDir
            entry["MoveSpeed"] = mvSpeed
            -- AalowAnim y GTabActWlk para tipo 3 con Motion se manejan en ScanAndBuild
        end
    end

    -- Camera
    if istable(v.Camera) then
        if v.Camera.Follow              then entry["CamParent"] = v.Camera.Follow        end
        if isnumber(v.Camera.Transition) then entry["CamInLerp"] = v.Camera.Transition  end
    end

    -- About (solo si no es el autor original de ActMod)
    if istable(v.About) and isstring(v.About.Author) then
        local tName = string.lower(v.About.Author:gsub("%s+$", ""))
        if tName ~= "ahmedmake400" and not string.find(tName, "ahmedmake400") and tName ~= "am4" then
            entry.About = { Author = v.About.Author:gsub("%s+$", "") }
            if isstring(v.About.S64) then
                local tnum = tonumber(v.About.S64)
                if isnumber(tnum) and tnum > 0 and v.About.S64 ~= "76561199185837385" then
                    entry.About.S64 = v.About.S64
                end
            end
        end
    end

    return entry
end

-- ----------------------------------------
-- Construir entrada de GTabActCoop
-- Replica la lógica de AA_JetAllAddTabCAct en am_actmod_act.lua líneas 172-207
-- ----------------------------------------
local function BuildGTabActCoopEntry(kt, coopData)
    local GTab = coopData
    local entry = {
        ["joining"]      = true,
        ["SoundOne"]     = true,
        ["Sync"]         = GTab.Sync,
        ["rP1"]          = GTab.ReplaySelf,
        ["NoRepetition"] = GTab.NoRepetition,
    }

    -- ani_pl1: animación del jugador que intenta unirse
    if isstring(GTab.OtherAnim) and GTab.OtherAnim:gsub("%s+$","") ~= "" then
        entry["ani_pl1"] = string.lower(GTab.OtherAnim:gsub("%s+$",""))
    else
        entry["ani_pl1"] = kt
    end

    -- ani_pl2: animación alternativa para el host
    if isstring(GTab.YourAnim) and GTab.YourAnim:gsub("%s+$","") ~= "" then
        entry["ani_pl2"] = string.lower(GTab.YourAnim:gsub("%s+$",""))
    end

    if isnumber(GTab.MaxPlayers) and GTab.MaxPlayers > 0 then
        entry["AlPly"] = GTab.MaxPlayers
    end

    if isnumber(GTab.MaxDist) then
        entry["MaxDistance"] = GTab.MaxDist
    end

    if GTab.Reverse or isnumber(GTab.Forward) or isnumber(GTab.Right) or istable(GTab.TryFixPos)
    or isnumber(GTab.AddAngY_You) or isnumber(GTab.AddAngY_Other) then
        entry["rPos"] = true
        entry["rAng"] = true
        if GTab.Reverse              then entry["r180"]      = GTab.Reverse           end
        if isnumber(GTab.Forward)    then entry["Forward"]   = GTab.Forward           end
        if isnumber(GTab.Right)      then entry["Right"]     = GTab.Right             end
        if isnumber(GTab.AddAngY_You)   then entry["AddAngY_P1"] = GTab.AddAngY_You   end
        if isnumber(GTab.AddAngY_Other) then entry["AddAngY_P2"] = GTab.AddAngY_Other end
        if istable(GTab.TryFixPos) and entry["AlPly"] and entry["AlPly"] == 1 then
            entry["joining"]   = nil
            entry["TryFixPos"] = GTab.TryFixPos
        end
    end

    if GTab.SoundOther then
        entry["SoundOne"] = nil
        entry["OnSound"]  = true
        entry["all_stop"] = true
        entry["so_2"]     = true
    end

    return entry
end

-- ----------------------------------------
-- Escanear am_animc/ y construir/guardar
-- todas las entradas de GTabActO y GTabActCoop.
-- También las inyecta directamente en las tablas live.
-- ----------------------------------------
local function ScanAndBuild()
    local files = file.Find("actmod/am_animc/*", "LUA") or {}
    FIX.knownExternalKeys = {}

    local builtO  = 0
    local savedO  = 0
    local builtC  = 0
    local savedC  = 0
    local skipped = 0

    for _, fname in ipairs(files) do
        if string.sub(fname, -4) == ".lua" then
            local ok, data = pcall(function()
                return include("actmod/am_animc/" .. fname)
            end)
            if ok and istable(data) then
                for k, v in pairs(data) do
                    -- Normalizar key exactamente igual que ActMod
                    local k2 = string.lower(tostring(k):gsub("%s+$", ""))
                    local kt = "amod_cumact_" .. k2
                    FIX.knownExternalKeys[kt] = fname

                    -- ---- GTabActO ----
                    if A_AM.ActMod.GTabActO[kt] then
                        local e = A_AM.ActMod.GTabActO[kt]
                        if e["ID_ACT"] and e["GetName"] then
                            -- Existe y tiene los campos criticos: completar Movement si falta
                            if istable(v.Movement) and isnumber(v.Movement.Type) and isnumber(v.Movement.Speed) and not e["MoveDir"] then
                                local tt_MoveDir = math.Clamp(math.Round(v.Movement.Type), 1, 3)
                                e["MoveDir"]   = tt_MoveDir == 3 and 5 or tt_MoveDir
                                e["MoveSpeed"] = v.Movement.Speed
                            end
                            -- Asegurar AutoReAnim para que PlySLoop==2 (default) repita el emote
                            if e["noRAgain"] and not e["AutoReAnim"] then
                                e["AutoReAnim"] = true
                            end
                            FIX.protectedGTabActO[kt] = table.Copy(e)
                            savedO = savedO + 1
                        else
                            -- Existe pero incompleta: construir y reemplazar
                            local entry = BuildGTabActOEntry(k2, v)
                            if entry then
                                FIX.protectedGTabActO[kt] = entry
                                A_AM.ActMod.GTabActO[kt]  = table.Copy(entry)
                                builtO = builtO + 1
                            end
                        end
                    elseif not FIX.protectedGTabActO[kt] then
                        -- No existe: construir e inyectar
                        local entry = BuildGTabActOEntry(k2, v)
                        if entry then
                            FIX.protectedGTabActO[kt] = entry
                            A_AM.ActMod.GTabActO[kt]  = table.Copy(entry)
                            builtO = builtO + 1
                        else
                            skipped = skipped + 1
                        end
                    end

                    -- ---- GTabActWlk (tipo 3 con Motion: animaciones walk/static) ----
                    -- Replica AA_JetAllAddTabCAct lineas 160-168
                    if istable(v.Movement) and isnumber(v.Movement.Type) and math.Round(v.Movement.Type) == 3 then
                        local mot = v.Movement.Motion
                        if istable(mot) and isstring(mot.Walk) and isstring(mot.Static) then
                            local awalk   = mot.Walk:gsub("%s+$", "")
                            local astatic = mot.Static:gsub("%s+$", "")
                            if awalk ~= "" and astatic ~= "" then
                                if not A_AM.ActMod.GTabActWlk then A_AM.ActMod.GTabActWlk = {} end
                                if not A_AM.ActMod.GTabActWlk[kt] then
                                    A_AM.ActMod.GTabActWlk[kt] = { static = astatic, walk = awalk }
                                    -- AalowAnim activa ThinkChingAni que alterna walk<->static segun movimiento
                                    if A_AM.ActMod.GTabActO[kt] then
                                        A_AM.ActMod.GTabActO[kt]["AalowAnim"] = true
                                    end
                                    if FIX.protectedGTabActO[kt] then
                                        FIX.protectedGTabActO[kt]["AalowAnim"] = true
                                    end
                                end
                            end
                        end
                    end

                    -- ---- GTabActCoop ----
                    if istable(v) and istable(v.Coop) then
                        if A_AM.ActMod.GTabActCoop[kt] then
                            if not FIX.protectedGTabCoop[kt] then
                                FIX.protectedGTabCoop[kt] = table.Copy(A_AM.ActMod.GTabActCoop[kt])
                                savedC = savedC + 1
                            end
                        elseif not FIX.protectedGTabCoop[kt] then
                            local coopEntry = BuildGTabActCoopEntry(kt, v.Coop)
                            FIX.protectedGTabCoop[kt]   = coopEntry
                            A_AM.ActMod.GTabActCoop[kt] = table.Copy(coopEntry)
                            builtC = builtC + 1
                        end
                    end
                end
            else
                Log("No se pudo leer: " .. fname .. (ok and "" or (" | " .. tostring(data))), "WARN")
            end
        end
    end

    Log("Escaneo completo (" .. #files .. " archivos):", "SUCCESS")
    Log("  GTabActO  - guardadas: " .. savedO .. " | construidas: " .. builtO, "SUCCESS")
    Log("  GTabActCoop - guardadas: " .. savedC .. " | construidas: " .. builtC, "SUCCESS")
    if skipped > 0 then Log("  Saltadas (Config invalida): " .. skipped, "WARN") end

    return builtO + savedO, builtC + savedC
end

-- ----------------------------------------
-- Restaurar entradas faltantes
-- ----------------------------------------
local function RestoreMissing()
    local restoredO = 0
    local restoredC = 0

    for kt, entry in pairs(FIX.protectedGTabActO) do
        if not A_AM.ActMod.GTabActO[kt] then
            A_AM.ActMod.GTabActO[kt] = table.Copy(entry)
            restoredO = restoredO + 1
        end
    end

    for kt, entry in pairs(FIX.protectedGTabCoop) do
        if not A_AM.ActMod.GTabActCoop[kt] then
            A_AM.ActMod.GTabActCoop[kt] = table.Copy(entry)
            restoredC = restoredC + 1
        end
    end

    if restoredO > 0 then Log("RESTAURADAS GTabActO:    " .. restoredO, "WARN") end
    if restoredC > 0 then Log("RESTAURADAS GTabActCoop: " .. restoredC, "WARN") end

    return restoredO, restoredC
end

-- ----------------------------------------
-- Monitor continuo
-- ----------------------------------------
local function StartMonitoring()
    hook.Remove("Think", "ActMod_Fix_v3_Monitor")
    hook.Add("Think", "ActMod_Fix_v3_Monitor", function()
        if CurTime() - FIX.lastCheck < FIX.checkInterval then return end
        FIX.lastCheck = CurTime()
        if not A_AM or not A_AM.ActMod then return end

        local curO = table.Count(A_AM.ActMod.GTabActO   or {})
        local curC = table.Count(A_AM.ActMod.GTabActCoop or {})

        if curO < FIX.lastCountO or curC < FIX.lastCountC then
            if curO < FIX.lastCountO then
                Log("ALERTA GTabActO: " .. FIX.lastCountO .. " -> " .. curO, "ERROR")
            end
            if curC < FIX.lastCountC then
                Log("ALERTA GTabActCoop: " .. FIX.lastCountC .. " -> " .. curC, "ERROR")
            end
            RestoreMissing()
            curO = table.Count(A_AM.ActMod.GTabActO   or {})
            curC = table.Count(A_AM.ActMod.GTabActCoop or {})
        end

        FIX.lastCountO = table.Count(A_AM.ActMod.GTabActO   or {})
        FIX.lastCountC = table.Count(A_AM.ActMod.GTabActCoop or {})
    end)
    Log("Monitor activo (cada " .. FIX.checkInterval .. "s)", "SUCCESS")
end

-- ----------------------------------------
-- Hook en aLoadAllTablAS para restaurar
-- inmediatamente después de cada reload
-- ----------------------------------------
local function HookActModReload()
    local originalLoad = A_AM.ActMod.aLoadAllTablAS
    if not isfunction(originalLoad) then
        Log("No se encontró aLoadAllTablAS para hookear", "WARN")
        return
    end

    A_AM.ActMod.aLoadAllTablAS = function(self, ...)
        local result = {originalLoad(self, ...)}
        timer.Simple(0.5, function()
            if not FIX.initialized then return end
            Log("Reload de ActMod detectado — restaurando y reconstruyendo...", "WARN")
            RestoreMissing()
            ScanAndBuild()
            FIX.lastCountO = table.Count(A_AM.ActMod.GTabActO   or {})
            FIX.lastCountC = table.Count(A_AM.ActMod.GTabActCoop or {})
        end)
        return table.unpack(result)
    end

    Log("Hook en aLoadAllTablAS instalado", "SUCCESS")
end

-- ----------------------------------------
-- Proteccion contra corte falso por OnGround() en emotes con MoveDir.
-- Cuando un jugador hace un emote tipo conga (tipo 1, avance lineal) el
-- motor fisico puede soltar brevemente el contacto con el suelo durante
-- el paso de la animacion. El Think de ActMod corta el emote en ese frame.
-- Solucion: hookear A_ActMod_OffActing para vetarlo si el emote tiene
-- MoveDir y el jugador lleva menos de 0.5s sin suelo.
-- ----------------------------------------
local groundLostAt = {}  -- SteamID64 -> timestamp cuando perdio suelo

local function HookGroundCutProtection()
    hook.Remove("Think", "ActMod_Fix_v3_GroundTrack")
    hook.Add("Think", "ActMod_Fix_v3_GroundTrack", function()
        if GetConVarNumber("actmod_sv_a_ground") ~= 1 then return end
        local now = CurTime()
        for _, pl in player.Iterator() do
            if IsValid(pl) and pl:A_ActMod_GetIsAct() then
                local sid = pl:SteamID64()
                if not pl:OnGround() then
                    if not groundLostAt[sid] then groundLostAt[sid] = now end
                else
                    groundLostAt[sid] = nil
                end
            end
        end
    end)

    local originalOff = A_AM.ActMod.A_ActMod_OffActing
    if not isfunction(originalOff) then
        Log("No se encontro A_ActMod_OffActing para hookear", "WARN")
        return
    end

    A_AM.ActMod.A_ActMod_OffActing = function(self, ply, ...)
        if IsValid(ply) and ply:IsPlayer() and ply:A_ActMod_GetIsAct() then
            local tmpDir = ply:GetNWString("A_ActMod.TmpDir", "")
            if tmpDir ~= "" then
                local entry = A_AM.ActMod.GTabActO[tmpDir]
                if entry and (entry["MoveDir"] or 0) > 0 then
                    local sid = ply:SteamID64()
                    local lostAt = groundLostAt[sid]
                    if lostAt and (CurTime() - lostAt) < 0.5 then
                        -- Suelo perdido hace menos de 0.5s en emote con Movement -> ignorar corte
                        return
                    end
                end
            end
        end
        return originalOff(self, ply, ...)
    end

    Log("Hook OnGround-cut protection instalado (gracia 0.5s para emotes con MoveDir)", "SUCCESS")
end

-- ----------------------------------------
-- Hook CanUseActMod: restaurar en tiempo real
-- ----------------------------------------
hook.Add("CanUseActMod", "ActMod_Fix_v3_Allow", function(ply, actString)
    if not FIX.initialized or not isstring(actString) then return end

    if FIX.protectedGTabActO[actString] and not A_AM.ActMod.GTabActO[actString] then
        Log("RT-restore GTabActO: " .. actString, "WARN")
        A_AM.ActMod.GTabActO[actString] = table.Copy(FIX.protectedGTabActO[actString])
    end

    if FIX.protectedGTabCoop[actString] and not A_AM.ActMod.GTabActCoop[actString] then
        Log("RT-restore GTabActCoop: " .. actString, "WARN")
        A_AM.ActMod.GTabActCoop[actString] = table.Copy(FIX.protectedGTabCoop[actString])
    end
end)

-- ----------------------------------------
-- INICIALIZACIÓN
-- ----------------------------------------
WaitForActMod(function()
    Log("========================================", "SUCCESS")
    Log("ActMod External Animations Fix v3.3", "SUCCESS")
    Log("========================================", "SUCCESS")

    timer.Simple(8, function()
        if not A_AM or not A_AM.ActMod then
            Log("ActMod desapareció durante la espera inicial", "ERROR")
            return
        end

        Log("GTabActO inicial:    " .. table.Count(A_AM.ActMod.GTabActO   or {}), "SUCCESS")
        Log("GTabActCoop inicial: " .. table.Count(A_AM.ActMod.GTabActCoop or {}), "SUCCESS")

        ScanAndBuild()

        Log("Estado post-scan:", "SUCCESS")
        Log("  GTabActO:    "           .. table.Count(A_AM.ActMod.GTabActO)   .. " animaciones", "SUCCESS")
        Log("  GTabActCoop: "           .. table.Count(A_AM.ActMod.GTabActCoop) .. " entradas coop", "SUCCESS")
        Log("  Protegidas GTabActO:    " .. table.Count(FIX.protectedGTabActO), "SUCCESS")
        Log("  Protegidas GTabActCoop: " .. table.Count(FIX.protectedGTabCoop), "SUCCESS")

        HookActModReload()
        HookGroundCutProtection()

        FIX.lastCountO  = table.Count(A_AM.ActMod.GTabActO   or {})
        FIX.lastCountC  = table.Count(A_AM.ActMod.GTabActCoop or {})
        FIX.lastCheck   = CurTime()
        FIX.initialized = true

        StartMonitoring()

        Log("Sistema completamente activo", "SUCCESS")
        Log("========================================", "SUCCESS")
    end)
end)

-- ----------------------------------------
-- Comandos de consola
-- ----------------------------------------
concommand.Add("actmod_fix_status", function(ply)
    if IsValid(ply) and not ply:IsSuperAdmin() then return end
    Log("========================================")
    Log("ESTADO FIX v3.1")
    Log("Inicializado: " .. tostring(FIX.initialized))
    Log("GTabActO actual:    " .. table.Count(A_AM.ActMod.GTabActO   or {}))
    Log("GTabActCoop actual: " .. table.Count(A_AM.ActMod.GTabActCoop or {}))
    Log("Protegidas GTabActO:    " .. table.Count(FIX.protectedGTabActO))
    Log("Protegidas GTabActCoop: " .. table.Count(FIX.protectedGTabCoop))
    Log("Keys externas conocidas: " .. table.Count(FIX.knownExternalKeys))
    Log("========================================")
end)

concommand.Add("actmod_fix_restore", function(ply)
    if IsValid(ply) and not ply:IsSuperAdmin() then return end
    Log("Restaurando manualmente...", "WARN")
    RestoreMissing()
end)

concommand.Add("actmod_fix_rescan", function(ply)
    if IsValid(ply) and not ply:IsSuperAdmin() then return end
    Log("Re-escaneando am_animc/ completo...", "WARN")
    ScanAndBuild()
    FIX.lastCountO = table.Count(A_AM.ActMod.GTabActO   or {})
    FIX.lastCountC = table.Count(A_AM.ActMod.GTabActCoop or {})
    Log("Listo. GTabActO: " .. FIX.lastCountO .. " | GTabActCoop: " .. FIX.lastCountC, "SUCCESS")
end)

-- Diagnóstico de una animación específica
concommand.Add("actmod_fix_check", function(ply, cmd, args)
    if IsValid(ply) and not ply:IsSuperAdmin() then return end
    local key = args[1]
    if not key then
        Log("Uso: actmod_fix_check <key>  (ej: fivexthirty  o  amod_cumact_fivexthirty)")
        return
    end
    local kt = (string.sub(key, 1, 12) == "amod_cumact_") and key or ("amod_cumact_" .. key)
    Log("Comprobando: " .. kt)
    Log("  GTabActO:     " .. (A_AM.ActMod.GTabActO[kt]   and "SI" or "NO"))
    Log("  GTabActCoop:  " .. (A_AM.ActMod.GTabActCoop[kt] and "SI" or "NO"))
    Log("  Protegida O:  " .. (FIX.protectedGTabActO[kt]   and "SI" or "NO"))
    Log("  Protegida C:  " .. (FIX.protectedGTabCoop[kt]   and "SI" or "NO"))
    Log("  Archivo origen: " .. tostring(FIX.knownExternalKeys[kt]))
    if A_AM.ActMod.GTabActO[kt] then
        local e = A_AM.ActMod.GTabActO[kt]
        Log("  ID_ACT:  " .. tostring(e["ID_ACT"]))
        Log("  GetName: " .. tostring(e["GetName"]))
        Log("  RNAnim:  " .. tostring(e["RNAnim"]))
    end
end)

Log("Fix v3.1 cargado. Esperando ActMod...")
Log("Comandos: actmod_fix_status | actmod_fix_restore | actmod_fix_rescan | actmod_fix_check <key>")

-- ----------------------------------------
-- Diagnóstico de duración de secuencias (temporal)
-- Uso: actmod_diag_seq <key>
-- Ejemplo: actmod_diag_seq amod_cumact_tf2_heavy_conga
-- ----------------------------------------
concommand.Add("actmod_diag_seq", function(ply, cmd, args)
    if IsValid(ply) and not ply:IsSuperAdmin() then return end
    local key = args[1]
    if not key then
        -- Si no se da key, usar el emote actual del primer jugador activo
        for _, pl in ipairs(player.GetAll()) do
            if IsValid(pl) and pl:A_ActMod_GetIsAct() then
                key = pl:GetNWString("A_ActMod.TmpDir", "")
                break
            end
        end
    end
    if not key or key == "" then MsgC(Color(255,100,100), "[Diag] No hay emote activo ni key dada\n") return end

    local entry = A_AM and A_AM.ActMod and A_AM.ActMod.GTabActO and A_AM.ActMod.GTabActO[key]
    if not entry then MsgC(Color(255,100,100), "[Diag] No existe GTabActO['" .. key .. "']\n") return end

    local anim = entry["RNAnim"] or ""
    MsgC(Color(255,255,100), "[Diag] key=" .. key .. "\n")
    MsgC(Color(200,200,255), "[Diag] RNAnim='" .. anim .. "'\n")
    MsgC(Color(200,200,255), "[Diag] RNAnim_RDuration=" .. tostring(entry["RNAnim_RDuration"]) .. "\n")
    MsgC(Color(200,200,255), "[Diag] noRAgain=" .. tostring(entry["noRAgain"]) .. "\n")
    MsgC(Color(200,200,255), "[Diag] AutoReAnim=" .. tostring(entry["AutoReAnim"]) .. "\n")
    MsgC(Color(200,200,255), "[Diag] NoStop=" .. tostring(entry["NoStop"]) .. "\n")
    MsgC(Color(200,200,255), "[Diag] time=" .. tostring(entry["time"]) .. "\n")

    -- Probar la duración de secuencia desde la perspectiva del servidor
    -- usando el primer jugador disponible como referencia de modelo
    local testPly = IsValid(ply) and ply:IsPlayer() and ply or nil
    if not testPly then
        for _, pl in ipairs(player.GetAll()) do
            if IsValid(pl) then testPly = pl break end
        end
    end

    if testPly and anim ~= "" then
        local seq = testPly:LookupSequence(anim)
        local dur = testPly:SequenceDuration(seq)
        local col = (seq > 0 and dur > 0) and Color(100,255,120) or Color(255,100,100)
        MsgC(col, "[Diag] En jugador '" .. testPly:Nick() .. "': LookupSequence='" .. tostring(seq) .. "' SequenceDuration=" .. tostring(dur) .. "\n")
        if seq <= 0 then
            MsgC(Color(255,150,50), "[Diag] >> PROBLEMA: secuencia no encontrada en el servidor (seq=" .. tostring(seq) .. ")\n")
            MsgC(Color(255,150,50), "[Diag] >> time=0 -> timer AA_TEnd expira instantaneamente\n")
            MsgC(Color(255,150,50), "[Diag] >> El emote para apenas empieza aunque AutoReAnim=true\n")
        end
    end
end)