-- ========================================
-- ActMod External Fix - DEBUG TOOL v1.0
-- Diagnostica ambos problemas:
--   1) Animaciones externas que desaparecen
--   2) "Joining error! (Invalid data)" en coop
-- ========================================
-- INSTALACIÓN: colocar en garrysmod/lua/autorun/server/
-- USO: ejecutar "actmod_debug_full" en consola del servidor
-- ========================================

if CLIENT then return end

-- Esperar a que ActMod cargue
local function WaitForActMod(callback, tries)
    tries = tries or 0
    if A_AM and A_AM.ActMod and A_AM.ActMod.GTabActO then
        callback()
    elseif tries < 60 then
        timer.Simple(1, function() WaitForActMod(callback, tries + 1) end)
    else
        print("[ActMod-DEBUG] ERROR: ActMod nunca cargó después de 60 segundos.")
    end
end

local function Sep(label)
    MsgC(Color(80,200,255), "\n========================================\n")
    if label then MsgC(Color(255,255,100), "  " .. label .. "\n") end
    MsgC(Color(80,200,255), "========================================\n")
end

local function Info(msg)  MsgC(Color(180,255,180), "[INFO]    " .. msg .. "\n") end
local function Warn(msg)  MsgC(Color(255,220,80),  "[WARN]    " .. msg .. "\n") end
local function Err(msg)   MsgC(Color(255,80,80),   "[ERROR]   " .. msg .. "\n") end
local function Good(msg)  MsgC(Color(80,255,120),  "[OK]      " .. msg .. "\n") end
local function Data(msg)  MsgC(Color(200,200,200), "          " .. msg .. "\n") end

-- ----------------------------------------
-- DIAGNÓSTICO 1: Estado de GTabActO
-- ----------------------------------------
local function DiagGTabActO()
    Sep("DIAGNÓSTICO 1: GTabActO (animaciones registradas)")

    if not A_AM or not A_AM.ActMod or not A_AM.ActMod.GTabActO then
        Err("A_AM.ActMod.GTabActO no existe!")
        return
    end

    local total = table.Count(A_AM.ActMod.GTabActO)
    Info("Total entradas en GTabActO: " .. total)

    -- Clasificar entradas
    local byPrefix = {}
    local noRNAnim = 0
    local noIDACT = 0
    local noGetName = 0

    for k, v in pairs(A_AM.ActMod.GTabActO) do
        -- Detectar prefijo
        local prefix = string.match(k, "^([^_]+_[^_]+)_") or string.match(k, "^([^_]+)_") or "otro"
        byPrefix[prefix] = (byPrefix[prefix] or 0) + 1

        -- Validar campos requeridos
        if not v.RNAnim then noRNAnim = noRNAnim + 1 end
        if not v.ID_ACT then noIDACT = noIDACT + 1 end
        if not v.GetName then noGetName = noGetName + 1 end
    end

    -- Mostrar distribución por prefijos
    local sortedPfx = {}
    for pfx, cnt in pairs(byPrefix) do table.insert(sortedPfx, {pfx=pfx, cnt=cnt}) end
    table.sort(sortedPfx, function(a,b) return a.cnt > b.cnt end)
    Info("Distribución por prefijo:")
    for _, row in ipairs(sortedPfx) do
        Data(string.format("  %-35s : %d", row.pfx, row.cnt))
    end

    -- Problemas de integridad
    if noRNAnim > 0 then Warn("Entradas sin RNAnim: " .. noRNAnim) else Good("Todas las entradas tienen RNAnim") end
    if noIDACT > 0  then Warn("Entradas sin ID_ACT: " .. noIDACT)  else Good("Todas las entradas tienen ID_ACT") end
    if noGetName > 0 then Warn("Entradas sin GetName: " .. noGetName) end

    -- Identificar externas
    local externalKeys = {}
    local externalFiles = {}
    if file then
        local files, _ = file.Find("actmod/am_animc/*", "LUA")
        for _, fname in ipairs(files or {}) do
            if string.sub(fname,-4) == ".lua" then
                local ok, data = pcall(function() return include("actmod/am_animc/" .. fname) end)
                if ok and istable(data) then
                    for k, _ in pairs(data) do
                        local k2 = string.lower(tostring(k):gsub("%s+$",""))
                        local kt = "amod_cumact_" .. k2
                        externalFiles[kt] = fname
                        externalFiles[k2] = fname
                    end
                end
            end
        end
    end

    Info("Entradas del fix (externalFiles detectados en am_animc/): " .. table.Count(externalFiles)/2)

    -- Ver cuáles faltan en GTabActO
    local missingFromGTabActO = {}
    for kt, fname in pairs(externalFiles) do
        if string.find(kt, "amod_cumact_") then
            if not A_AM.ActMod.GTabActO[kt] then
                table.insert(missingFromGTabActO, {key=kt, file=fname})
            end
        end
    end

    if #missingFromGTabActO > 0 then
        Warn("Animaciones externas AUSENTES en GTabActO (" .. #missingFromGTabActO .. "):")
        for _, row in ipairs(missingFromGTabActO) do
            Data("  FALTA: " .. row.key .. "  (de: " .. row.file .. ")")
        end
    else
        Good("Todas las animaciones externas están presentes en GTabActO")
    end
end

-- ----------------------------------------
-- DIAGNÓSTICO 2: Estado de GTabActCoop
-- ----------------------------------------
local function DiagGTabActCoop()
    Sep("DIAGNÓSTICO 2: GTabActCoop (emotes coop)")

    if not A_AM or not A_AM.ActMod or not A_AM.ActMod.GTabActCoop then
        Err("A_AM.ActMod.GTabActCoop no existe!")
        return
    end

    local total = table.Count(A_AM.ActMod.GTabActCoop)
    Info("Total entradas en GTabActCoop: " .. total)

    -- Analizar integridad de cada entrada coop
    local badEntries = {}
    local goodEntries = 0
    for k, v in pairs(A_AM.ActMod.GTabActCoop) do
        local problems = {}
        -- Una entrada válida necesita ani_pl1 O TryFixPos+rAng
        if not v.ani_pl1 and not (v.rAng and v.TryFixPos) then
            table.insert(problems, "sin ani_pl1 ni TryFixPos/rAng")
        end
        if #problems > 0 then
            table.insert(badEntries, {key=k, problems=problems})
        else
            goodEntries = goodEntries + 1
        end
    end

    if #badEntries > 0 then
        Warn("Entradas coop con problemas (" .. #badEntries .. "):")
        for _, row in ipairs(badEntries) do
            Data("  " .. row.key .. " -> " .. table.concat(row.problems, ", "))
        end
    else
        Good("Todas las entradas GTabActCoop tienen estructura válida (" .. goodEntries .. ")")
    end

    -- Verificar que cada ani_pl1 referenciada exista en GTabActO
    Info("Verificando referencias cruzadas GTabActCoop -> GTabActO ...")
    local brokenRefs = {}
    for k, v in pairs(A_AM.ActMod.GTabActCoop) do
        if v.ani_pl1 then
            local refs = istable(v.ani_pl1) and v.ani_pl1 or {v.ani_pl1}
            for _, animRef in ipairs(refs) do
                if isstring(animRef) and not A_AM.ActMod.GTabActO[animRef] then
                    table.insert(brokenRefs, {coop=k, ref=animRef})
                end
            end
        end
    end
    if #brokenRefs > 0 then
        Warn("Referencias rotas (ani_pl1 apunta a anim que no está en GTabActO) (" .. #brokenRefs .. "):")
        for _, row in ipairs(brokenRefs) do
            Data("  GTabActCoop[" .. row.coop .. "].ani_pl1 = '" .. row.ref .. "' -> NO ENCONTRADA en GTabActO")
        end
    else
        Good("Todas las referencias cruzadas coop->GTabActO son válidas")
    end
end

-- ----------------------------------------
-- DIAGNÓSTICO 3: am_animc vs GTabActCoop (el bug principal del "Invalid data")
-- ----------------------------------------
local function DiagExternalCoop()
    Sep("DIAGNÓSTICO 3: Emotes externos con Coop vs GTabActCoop")
    Info("Buscando emotes en am_animc/ que tengan campo Coop ...")

    local files, _ = file.Find("actmod/am_animc/*", "LUA")
    local coopFromFiles = {}   -- kt -> {data de Coop, archivo}
    local totalCoopInFiles = 0

    for _, fname in ipairs(files or {}) do
        if string.sub(fname,-4) == ".lua" then
            local ok, data = pcall(function() return include("actmod/am_animc/" .. fname) end)
            if ok and istable(data) then
                for k, v in pairs(data) do
                    if istable(v) and istable(v.Coop) then
                        local k2 = string.lower(tostring(k):gsub("%s+$",""))
                        local kt = "amod_cumact_" .. k2
                        coopFromFiles[kt] = {coop=v.Coop, file=fname, rawKey=k2}
                        totalCoopInFiles = totalCoopInFiles + 1
                    end
                end
            end
        end
    end

    Info("Emotes con Coop definido en am_animc/: " .. totalCoopInFiles)

    -- Verificar cuáles están en GTabActCoop
    local missingCoop = {}
    local presentCoop = 0
    for kt, info in pairs(coopFromFiles) do
        if A_AM.ActMod.GTabActCoop[kt] then
            presentCoop = presentCoop + 1
        else
            table.insert(missingCoop, {key=kt, file=info.file, rawKey=info.rawKey, coop=info.coop})
        end
    end

    if presentCoop > 0 then
        Good("Emotes externos con Coop YA registrados en GTabActCoop: " .. presentCoop)
    end

    if #missingCoop > 0 then
        Err("PROBLEMA ENCONTRADO: Emotes externos con Coop que FALTAN en GTabActCoop (" .. #missingCoop .. "):")
        Err("  -> Esto causa el error '[ActMod]: Joining error! (Invalid data)'")
        for _, row in ipairs(missingCoop) do
            Data("  FALTA en GTabActCoop: " .. row.key)
            Data("    Archivo: " .. row.file)
            Data("    Coop.Sync = " .. tostring(row.coop.Sync))
            Data("    Coop.MaxDist = " .. tostring(row.coop.MaxDist))
        end
    else
        Good("Todos los emotes externos con Coop están en GTabActCoop")
    end

    -- Verificar también cuales están en GTabActO para esos emotes externos
    Info("\nVerificando si esos mismos emotes con Coop están en GTabActO ...")
    for kt, info in pairs(coopFromFiles) do
        if not A_AM.ActMod.GTabActO[kt] then
            Warn("  FALTA en GTabActO: " .. kt .. " (archivo: " .. info.file .. ")")
        end
    end
end

-- ----------------------------------------
-- DIAGNÓSTICO 4: El fix actual - qué protege y qué no
-- ----------------------------------------
local function DiagCurrentFix()
    Sep("DIAGNÓSTICO 4: Estado del fix actmod_external_fix.lua")

    -- Revisar si FIX existe (si el fix está cargado)
    -- No podemos acceder directamente a la variable local FIX del otro archivo,
    -- pero podemos verificar los timers y hooks que el fix registra.

    local hasMonitorHook = hook.GetTable()["Think"] and hook.GetTable()["Think"]["ActMod_Fix_v2_Monitor"]
    if hasMonitorHook then
        Good("Hook de monitoreo 'ActMod_Fix_v2_Monitor' activo")
    else
        Warn("Hook de monitoreo 'ActMod_Fix_v2_Monitor' NO encontrado")
    end

    local hasCoopHook = hook.GetTable()["CanUseActMod"] and hook.GetTable()["CanUseActMod"]["ActMod_Fix_v2_Allow"]
    if hasCoopHook then
        Good("Hook 'ActMod_Fix_v2_Allow' activo")
    else
        Warn("Hook 'ActMod_Fix_v2_Allow' NO encontrado (el fix no restaura en tiempo real)")
    end

    -- El fix usa IsExternalAnim() que tiene patrones fijos.
    -- Analizar cuántos emotes de am_animc NO matchean esos patrones
    local patterns = {
        "fortnite_", "fivexthirty", "emote_", "tiktok_",
        "amod_cumact_fortnite", "5x30", "more_emote"
    }

    local files, _ = file.Find("actmod/am_animc/*", "LUA")
    local unprotectedByPattern = {}
    local protectedByPattern = {}

    for _, fname in ipairs(files or {}) do
        if string.sub(fname,-4) == ".lua" then
            local ok, data = pcall(function() return include("actmod/am_animc/" .. fname) end)
            if ok and istable(data) then
                for k, _ in pairs(data) do
                    local k2 = string.lower(tostring(k):gsub("%s+$",""))
                    local kt = "amod_cumact_" .. k2
                    local matched = false
                    for _, pat in ipairs(patterns) do
                        if string.find(string.lower(kt), pat) or string.find(string.lower(fname), pat) then
                            matched = true
                            break
                        end
                    end
                    if matched then
                        table.insert(protectedByPattern, {key=kt, file=fname})
                    else
                        table.insert(unprotectedByPattern, {key=kt, file=fname})
                    end
                end
            end
        end
    end

    Info("Emotes protegidos por los patrones del fix: " .. #protectedByPattern)
    if #unprotectedByPattern > 0 then
        Err("PROBLEMA: Emotes externos NO cubiertos por patrones del fix (" .. #unprotectedByPattern .. "):")
        Err("  -> Estos desaparecerán al reset porque SaveExternalAnims() no los guardará")
        for _, row in ipairs(unprotectedByPattern) do
            Data("  SIN PROTECCIÓN: " .. row.key .. "  (archivo: " .. row.file .. ")")
        end
        Warn("SOLUCIÓN: El fix debe proteger TODOS los emotes de am_animc/, no solo por nombre.")
        Warn("  Reemplazar IsExternalAnim() por: 'todos los que no estén en am_actmod_act_base.lua'")
    else
        Good("Todos los emotes de am_animc/ están cubiertos por los patrones del fix")
    end
end

-- ----------------------------------------
-- DIAGNÓSTICO 5: Problema de key mismatch en el fix
-- ----------------------------------------
local function DiagKeyMismatch()
    Sep("DIAGNÓSTICO 5: Análisis de mismatch de keys (bug silencioso)")

    Info("Comprobando si el fix guarda las keys con el prefijo correcto...")

    -- El fix en ForceLoadExternals() registra con key = k (raw key de la tabla del .lua)
    -- Pero AA_JetAllAddTabCAct registra con key = "amod_cumact_"..k en GTabActO
    -- Y cuando un jugador ejecuta un emote, el servidor busca en GTabActO por
    -- la key que viene del cliente, que es "amod_cumact_..."

    -- Demostración: listar las primeras entradas de am_animc para ver sus keys raw vs kt
    local files, _ = file.Find("actmod/am_animc/*", "LUA")
    local examples = {}

    for _, fname in ipairs(files or {}) do
        if string.sub(fname,-4) == ".lua" and #examples < 5 then
            local ok, data = pcall(function() return include("actmod/am_animc/" .. fname) end)
            if ok and istable(data) then
                for k, _ in pairs(data) do
                    local k2 = string.lower(tostring(k):gsub("%s+$",""))
                    local kt = "amod_cumact_" .. k2
                    local inGTabActO_raw = A_AM.ActMod.GTabActO[k2] ~= nil
                    local inGTabActO_kt  = A_AM.ActMod.GTabActO[kt] ~= nil
                    table.insert(examples, {
                        file=fname, raw=k2, prefixed=kt,
                        raw_present=inGTabActO_raw, kt_present=inGTabActO_kt
                    })
                    if #examples >= 8 then break end
                end
            end
        end
        if #examples >= 8 then break end
    end

    if #examples > 0 then
        Info("Ejemplos de keys en am_animc/ y su presencia en GTabActO:")
        Data(string.format("  %-40s  %-5s  %-40s  %-5s  %s", "KEY RAW (k)", "OK?", "KEY PREFIXED (amod_cumact_k)", "OK?", "Archivo"))
        Data(string.rep("-", 140))
        for _, ex in ipairs(examples) do
            local rawOk  = ex.raw_present and "  SI " or "  NO "
            local ktOk   = ex.kt_present  and "  SI " or "  NO "
            Data(string.format("  %-40s  %-5s  %-40s  %-5s  %s", ex.raw, rawOk, ex.prefixed, ktOk, ex.file))
        end

        -- Detectar el patrón del bug
        local rawFoundSomething = false
        local ktFoundSomething = false
        for _, ex in ipairs(examples) do
            if ex.raw_present then rawFoundSomething = true end
            if ex.kt_present  then ktFoundSomething  = true end
        end

        if ktFoundSomething and not rawFoundSomething then
            Good("GTabActO usa keys con prefijo 'amod_cumact_' (correcto)")
        elseif rawFoundSomething and not ktFoundSomething then
            Err("BUG: GTabActO tiene las keys SIN prefijo 'amod_cumact_'")
            Err("  Esto puede causar que el servidor no encuentre la animación al ejecutarla")
        elseif not rawFoundSomething and not ktFoundSomething then
            Err("Las animaciones externas NO están en GTabActO con ninguna de las dos keys!")
            Err("  Esto explica por qué desaparecen: no se están restaurando con la key correcta")
        end
    end
end

-- ----------------------------------------
-- DIAGNÓSTICO 6: Simular el flujo de un join coop externo
-- ----------------------------------------
local function DiagSimulateCoop()
    Sep("DIAGNÓSTICO 6: Simulación del flujo 'Joining error! (Invalid data)'")

    Info("Buscando un jugador que esté haciendo un emote coop externo...")

    local foundCase = false
    for _, ply in ipairs(player.GetAll()) do
        if IsValid(ply) and ply:IsPlayer() then
            local tmpDir = ply:GetNWString("A_ActMod.TmpDir", "")
            if tmpDir ~= "" then
                Info("Jugador: " .. ply:Nick() .. " -> TmpDir = '" .. tmpDir .. "'")

                local inGTabActCoop = A_AM.ActMod.GTabActCoop[tmpDir] ~= nil
                local inGTabActO    = A_AM.ActMod.GTabActO[tmpDir] ~= nil

                if inGTabActCoop then
                    Good("  GTabActCoop['" .. tmpDir .. "'] -> EXISTE (coop join debería funcionar)")
                else
                    Err("  GTabActCoop['" .. tmpDir .. "'] -> NO EXISTE")
                    Err("  -> Cualquier jugador que intente unirse recibirá 'Joining error! (Invalid data)'")
                    foundCase = true
                end

                if inGTabActO then
                    Good("  GTabActO['" .. tmpDir .. "'] -> EXISTE")
                else
                    Warn("  GTabActO['" .. tmpDir .. "'] -> NO EXISTE (posible causa de que el emote desaparezca)")
                end

                -- Revisar si es un emote externo
                local fromAmAnimc = false
                local animcFiles, _ = file.Find("actmod/am_animc/*", "LUA")
                for _, fname in ipairs(animcFiles or {}) do
                    if string.sub(fname,-4) == ".lua" then
                        local ok, data = pcall(function() return include("actmod/am_animc/" .. fname) end)
                        if ok and istable(data) then
                            for k, _ in pairs(data) do
                                local k2 = string.lower(tostring(k):gsub("%s+$",""))
                                local kt = "amod_cumact_" .. k2
                                if kt == tmpDir or k2 == tmpDir then
                                    fromAmAnimc = true
                                    Info("  -> Proviene de am_animc/" .. fname .. " (emote externo confirmado)")
                                end
                            end
                        end
                    end
                end
                if not fromAmAnimc then
                    Info("  -> No encontrado en am_animc/ (emote base/interno)")
                end
            end
        end
    end

    if not foundCase then
        Info("No hay jugadores actualmente haciendo emotes coop externos.")
        Info("Para reproducir el bug: haz que un jugador ejecute un emote externo con Coop,")
        Info("luego otro jugador intente unirse. Vuelve a correr este diagnóstico con alguien activo.")
    end
end

-- ----------------------------------------
-- RESUMEN Y RECOMENDACIONES
-- ----------------------------------------
local function PrintSummaryAndFixes()
    Sep("RESUMEN Y SOLUCIONES RECOMENDADAS")

    MsgC(Color(255,255,100), "\n[PROBLEMA 1] Animaciones externas que desaparecen:\n")
    MsgC(Color(200,200,200), [[
  Causa raíz:
    - aRLoadTabsAct() en am_actmod_act.lua hace GTabActO = {} y GTabActCoop se reinicializa
      al recargar (mapa, reconexión servidor, etc.)
    - El fix solo protege animaciones cuyos keys coinciden con patrones hardcodeados
    - Si agregas nuevos emotes con nombres que no coinciden (ej: "artist_", "custom_"),
      SaveExternalAnims() no los guarda y se pierden en el siguiente reset

  Solución en el fix (actmod_external_fix.lua):
    - Reemplazar IsExternalAnim(k) por una función que detecte TODOS los keys de am_animc/
    - Guardar el listado de keys al inicio, no depender de patrones de nombre
    - También proteger GTabActCoop además de GTabActO

]])

    MsgC(Color(255,255,100), "[PROBLEMA 2] 'Joining error! (Invalid data)' al hacer coop externo:\n")
    MsgC(Color(200,200,200), [[
  Causa raíz:
    - En A_ActMod_AJoing() (am_sys_2_sv.lua línea ~290) se hace:
        local aTab = table.Copy(A_AM.ActMod.GTabActCoop[pl2:GetNWString("A_ActMod.TmpDir","")])
    - Si el emote externo tiene campo "Coop" en su .lua y fue correctamente registrado por
      AA_JetAllAddTabCAct(), debería estar en GTabActCoop con key "amod_cumact_<k>"
    - El error ocurre porque GTabActCoop se pierde igual que GTabActO en el reset,
      pero el fix NO restaura GTabActCoop, solo GTabActO
    - Aunque el emote funcione para el jugador principal (GTabActO restaurado),
      cuando otro intenta hacer join, GTabActCoop[TmpDir] es nil -> "Invalid data"

  Solución en el fix:
    - Guardar snapshot de GTabActCoop igual que GTabActO en SaveExternalAnims()
    - Restaurar GTabActCoop en RestoreMissingAnims()
    - Asegurarse de que la key en GTabActCoop sea "amod_cumact_<k>" (con prefijo)

]])

    MsgC(Color(80,255,200), "Ejecuta 'actmod_debug_full' para ver el diagnóstico completo.\n")
    MsgC(Color(80,255,200), "Ejecuta 'actmod_debug_coop_keys' para listar todas las keys en GTabActCoop.\n")
    MsgC(Color(80,255,200), "Ejecuta 'actmod_debug_external_keys' para listar todas las keys externas y su estado.\n\n")
end

-- ----------------------------------------
-- COMANDO PRINCIPAL
-- ----------------------------------------
concommand.Add("actmod_debug_full", function(ply)
    if IsValid(ply) and not ply:IsSuperAdmin() then return end
    WaitForActMod(function()
        Sep("ActMod External Fix - DEBUG COMPLETO")
        DiagGTabActO()
        DiagGTabActCoop()
        DiagExternalCoop()
        DiagCurrentFix()
        DiagKeyMismatch()
        DiagSimulateCoop()
        PrintSummaryAndFixes()
    end)
end)

-- Listar todas las keys de GTabActCoop
concommand.Add("actmod_debug_coop_keys", function(ply)
    if IsValid(ply) and not ply:IsSuperAdmin() then return end
    WaitForActMod(function()
        Sep("GTabActCoop - todas las keys")
        local keys = {}
        for k, _ in pairs(A_AM.ActMod.GTabActCoop or {}) do table.insert(keys, k) end
        table.sort(keys)
        Info("Total: " .. #keys .. " entradas en GTabActCoop")
        for _, k in ipairs(keys) do
            local v = A_AM.ActMod.GTabActCoop[k]
            local inGTabActO = A_AM.ActMod.GTabActO[k] and "GTabActO:SI" or "GTabActO:NO"
            Data(string.format("  %-55s  ani_pl1=%-30s  %s", k,
                tostring(istable(v.ani_pl1) and "(tabla)" or v.ani_pl1), inGTabActO))
        end
    end)
end)

-- Listar todas las keys externas (de am_animc/) y su estado
concommand.Add("actmod_debug_external_keys", function(ply)
    if IsValid(ply) and not ply:IsSuperAdmin() then return end
    WaitForActMod(function()
        Sep("am_animc/ keys vs GTabActO vs GTabActCoop")
        local files, _ = file.Find("actmod/am_animc/*", "LUA")
        local rows = {}
        for _, fname in ipairs(files or {}) do
            if string.sub(fname,-4) == ".lua" then
                local ok, data = pcall(function() return include("actmod/am_animc/" .. fname) end)
                if ok and istable(data) then
                    for k, v in pairs(data) do
                        local k2 = string.lower(tostring(k):gsub("%s+$",""))
                        local kt = "amod_cumact_" .. k2
                        local hasCoop = istable(v) and istable(v.Coop)
                        local inGO  = A_AM.ActMod.GTabActO[kt]  ~= nil
                        local inGC  = A_AM.ActMod.GTabActCoop[kt] ~= nil
                        table.insert(rows, {
                            file=fname, key=kt,
                            inGO=inGO, inGC=inGC, hasCoop=hasCoop
                        })
                    end
                end
            end
        end
        table.sort(rows, function(a,b) return a.key < b.key end)
        Info(string.format("Total emotes externos: %d", #rows))
        Data(string.format("  %-55s  %-6s  %-9s  %-8s  %s",
            "KEY (amod_cumact_...)", "GTabActO", "GTabActCoop", "TieneCoop", "Archivo"))
        Data(string.rep("-", 140))
        local problems = 0
        for _, row in ipairs(rows) do
            local goStr = row.inGO and "  SI  " or "  NO  "
            local gcStr = row.inGC and "  SI     " or "  NO     "
            local cpStr = row.hasCoop and "  SI    " or "  NO    "
            -- Resaltar problemas
            if not row.inGO or (row.hasCoop and not row.inGC) then
                problems = problems + 1
                MsgC(Color(255,100,100), string.format("  %-55s  %-6s  %-9s  %-8s  %s\n",
                    row.key, goStr, gcStr, cpStr, row.file))
            else
                MsgC(Color(180,255,180), string.format("  %-55s  %-6s  %-9s  %-8s  %s\n",
                    row.key, goStr, gcStr, cpStr, row.file))
            end
        end
        if problems > 0 then
            Err("\nTotal con problemas: " .. problems)
        else
            Good("\nTodos los emotes externos están correctamente registrados!")
        end
    end)
end)

print("[ActMod-DEBUG] Tool cargado. Comandos disponibles:")
print("  actmod_debug_full          -> Diagnóstico completo")
print("  actmod_debug_coop_keys     -> Listar todas las keys de GTabActCoop")
print("  actmod_debug_external_keys -> Listar keys externas vs GTabActO/GTabActCoop")
