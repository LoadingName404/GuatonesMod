-- ========================================
-- ActMod External Animations Fix v2.0
-- VERSIÓN AGRESIVA - Previene eliminación de animaciones
-- ========================================

if CLIENT then return end

local FIX = {
    enabled = true,
    debug = true,
    checkInterval = 1, -- Verificar cada 1 segundo (era 5)
    protectedAnims = {},
    lastCount = 0
}

local function Log(msg, level)
    if not FIX.debug then return end
    local color = Color(100, 255, 200)
    if level == "ERROR" then color = Color(255, 100, 100)
    elseif level == "WARNING" then color = Color(255, 220, 100)
    elseif level == "SUCCESS" then color = Color(100, 255, 100)
    end
    MsgC(color, "[ActMod-Fix-v2] " .. msg .. "\n")
end

-- Esperar a que ActMod cargue
local function WaitForActMod(callback)
    if A_AM and A_AM.ActMod and A_AM.ActMod.GTabActO then
        callback()
    else
        timer.Simple(0.5, function() WaitForActMod(callback) end)
    end
end

-- Detectar animaciones externas
local function IsExternalAnim(key)
    local patterns = {
        "fortnite_", "fivexthirty", "emote_", "tiktok_",
        "amod_cumact_fortnite", "5x30", "more_emote"
    }
    for _, pattern in ipairs(patterns) do
        if string.find(string.lower(key), pattern) then
            return true
        end
    end
    return false
end

-- Guardar snapshot de animaciones externas
local function SaveExternalAnims()
    local saved = 0
    for k, v in pairs(A_AM.ActMod.GTabActO or {}) do
        if IsExternalAnim(k) and not FIX.protectedAnims[k] then
            FIX.protectedAnims[k] = table.Copy(v)
            saved = saved + 1
        end
    end
    if saved > 0 then
        Log("Protegidas " .. saved .. " animaciones externas nuevas", "SUCCESS")
    end
    return saved
end

-- Restaurar animaciones que faltan
local function RestoreMissingAnims()
    local restored = 0
    for k, v in pairs(FIX.protectedAnims) do
        if not A_AM.ActMod.GTabActO[k] then
            A_AM.ActMod.GTabActO[k] = table.Copy(v)
            restored = restored + 1
        end
    end
    if restored > 0 then
        Log("¡RESTAURADAS " .. restored .. " animaciones que desaparecieron!", "WARNING")
    end
    return restored
end

-- Sistema de monitoreo continuo
local function StartMonitoring()
    hook.Add("Think", "ActMod_Fix_v2_Monitor", function()
        if not FIX.lastCheck or CurTime() - FIX.lastCheck > FIX.checkInterval then
            FIX.lastCheck = CurTime()
            
            local currentCount = table.Count(A_AM.ActMod.GTabActO or {})
            
            -- Primera vez
            if FIX.lastCount == 0 and currentCount > 0 then
                FIX.lastCount = currentCount
                SaveExternalAnims()
                Log("Inicializado con " .. currentCount .. " animaciones", "SUCCESS")
                Log("Protegidas " .. table.Count(FIX.protectedAnims) .. " animaciones externas", "SUCCESS")
            
            -- Detectar pérdida de animaciones
            elseif currentCount < FIX.lastCount then
                local diff = FIX.lastCount - currentCount
                Log("¡ALERTA! Se perdieron " .. diff .. " animaciones", "ERROR")
                
                -- Intentar restaurar
                local restored = RestoreMissingAnims()
                
                FIX.lastCount = table.Count(A_AM.ActMod.GTabActO)
                Log("Animaciones actuales: " .. FIX.lastCount, "INFO")
            
            -- Detectar nuevas animaciones
            elseif currentCount > FIX.lastCount then
                SaveExternalAnims()
                FIX.lastCount = currentCount
            end
        end
    end)
    
    Log("Sistema de monitoreo activo (verificando cada " .. FIX.checkInterval .. "s)", "SUCCESS")
end

-- Cargar animaciones externas forzadamente
local function ForceLoadExternals()
    Log("Cargando animaciones externas forzadamente...", "INFO")
    
    local files, _ = file.Find("actmod/am_animc/*", "LUA")
    local loaded = 0
    
    for _, fileName in pairs(files) do
        if string.sub(fileName, -4) == ".lua" then
            local isExternal = string.find(fileName:lower(), "fortnite") 
                            or string.find(fileName:lower(), "fivexthirty")
                            or string.find(fileName:lower(), "5x30")
                            or string.find(fileName:lower(), "more")
                            or string.find(fileName:lower(), "emote")
            
            if isExternal then
                Log("  Cargando: " .. fileName, "INFO")
                
                local success, data = pcall(function()
                    return include("actmod/am_animc/" .. fileName)
                end)
                
                if success and istable(data) then
                    for key, animData in pairs(data) do
                        local k = string.lower(tostring(key):gsub("%s+$", ""))
                        
                        if istable(animData) and animData.Config then
                            local entry = {
                                ID_ACT = k,
                                GetName = animData.Config.Name or k,
                                RNAnim = animData.Config.Anim or k,
                                class = isnumber(animData.Config.class) and animData.Config.class or 1,
                            }
                            
                            if isnumber(animData.Config.Duration) and animData.Config.Duration > 0 then
                                entry.time = animData.Config.Duration
                            end
                            
                            -- Registrar
                            A_AM.ActMod.GTabActO[k] = entry
                            FIX.protectedAnims[k] = table.Copy(entry)
                            loaded = loaded + 1
                        end
                    end
                    
                    Log("    Cargadas: " .. table.Count(data) .. " animaciones", "SUCCESS")
                else
                    Log("    ERROR: " .. tostring(data), "ERROR")
                end
            end
        end
    end
    
    Log("Total forzado: " .. loaded .. " animaciones", loaded > 0 and "SUCCESS" or "WARNING")
    return loaded
end

-- Interceptar cuando se intenta limpiar la tabla
local originalGTabActO = A_AM.ActMod.GTabActO
local function ProtectTable()
    -- Crear metatable que previene limpieza masiva
    local mt = {
        __newindex = function(t, k, v)
            if v == nil and FIX.protectedAnims[k] then
                Log("¡Bloqueado intento de eliminar: " .. k .. "!", "WARNING")
                rawset(t, k, FIX.protectedAnims[k])
            else
                rawset(t, k, v)
            end
        end
    }
    
    -- NO aplicar metatable ya que podría causar problemas
    -- En su lugar, monitoreamos activamente
end

-- Hook para permitir uso dinámico
hook.Add("CanUseActMod", "ActMod_Fix_v2_Allow", function(ply, actString)
    if not FIX.enabled then return end
    
    -- Si está en nuestras protegidas pero no en GTabActO, restaurar
    if FIX.protectedAnims[actString] and not A_AM.ActMod.GTabActO[actString] then
        Log("Restaurando animación en tiempo real: " .. actString, "WARNING")
        A_AM.ActMod.GTabActO[actString] = table.Copy(FIX.protectedAnims[actString])
        return true
    end
    
    -- Si no está registrada pero existe en el modelo
    if not A_AM.ActMod.GTabActO[actString] then
        local seq = ply:LookupSequence(actString)
        if seq > 0 then
            Log("Registrando dinámicamente: " .. actString, "INFO")
            local entry = {
                ID_ACT = actString,
                GetName = actString,
                RNAnim = actString,
                class = 1
            }
            A_AM.ActMod.GTabActO[actString] = entry
            FIX.protectedAnims[actString] = table.Copy(entry)
            return true
        end
    end
end)

-- Inicialización
WaitForActMod(function()
    Log("========================================", "SUCCESS")
    Log("ActMod External Animations Fix v2.0", "SUCCESS")
    Log("========================================", "SUCCESS")
    
    -- Esperar a que ActMod termine de cargar (después de 6 segundos según logs)
    timer.Simple(6, function()
        Log("Iniciando protección...", "INFO")
        
        -- Guardar estado actual
        SaveExternalAnims()
        FIX.lastCount = table.Count(A_AM.ActMod.GTabActO)
        
        Log("Estado inicial: " .. FIX.lastCount .. " animaciones", "INFO")
        Log("Protegidas: " .. table.Count(FIX.protectedAnims) .. " animaciones externas", "SUCCESS")
        
        -- Forzar carga si no hay suficientes externas
        if table.Count(FIX.protectedAnims) < 60 then
            Log("Pocas animaciones externas detectadas, forzando carga...", "WARNING")
            ForceLoadExternals()
        end
        
        -- Iniciar monitoreo
        StartMonitoring()
        
        Log("Sistema completamente activo", "SUCCESS")
        Log("========================================", "SUCCESS")
    end)
end)

-- Comandos
concommand.Add("actmod_fix_status", function(ply)
    if IsValid(ply) and not ply:IsSuperAdmin() then return end
    
    Log("========================================")
    Log("ESTADO DEL FIX v2.0")
    Log("Total en GTabActO: " .. table.Count(A_AM.ActMod.GTabActO or {}))
    Log("Protegidas: " .. table.Count(FIX.protectedAnims))
    Log("Verificación cada: " .. FIX.checkInterval .. "s")
    
    local external = 0
    for k, _ in pairs(A_AM.ActMod.GTabActO or {}) do
        if IsExternalAnim(k) then external = external + 1 end
    end
    Log("Externas activas: " .. external)
    Log("========================================")
end)

concommand.Add("actmod_fix_restore", function(ply)
    if IsValid(ply) and not ply:IsSuperAdmin() then return end
    Log("Restaurando manualmente...", "INFO")
    local restored = RestoreMissingAnims()
    Log("Restauradas: " .. restored, "SUCCESS")
end)

concommand.Add("actmod_fix_reload", function(ply)
    if IsValid(ply) and not ply:IsSuperAdmin() then return end
    Log("Recargando forzadamente...", "INFO")
    ForceLoadExternals()
    SaveExternalAnims()
    Log("Hecho", "SUCCESS")
end)

Log("Fix v2.0 cargado. Comandos: actmod_fix_status, actmod_fix_restore, actmod_fix_reload")