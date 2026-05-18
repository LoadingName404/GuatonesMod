-- sutep_actmod_debug.lua
-- Modo debug para diagnosticar problemas con emotes externos del ActMod.
-- Poner DEBUG_ACTMOD = false para desactivar todos los prints de debug.
local DEBUG_ACTMOD = true

-- FIX: Registrar network strings faltantes tempranamente.
-- am_sys_1_sv.lua las registra ~4s despues del arranque (tras SetChfg),
-- pero el cliente puede llamar net.Start antes de eso. Este archivo carga
-- en el arranque del servidor, antes de que conecte cualquier jugador.
if SERVER then
    util.AddNetworkString("A_AM.ActMod.SvToCl_Tab")
    util.AddNetworkString("A_AM.ActMod.ClToSv_Tab")
    if DEBUG_ACTMOD then
        print("[DebugActMod] Network strings registradas al arrancar")
    end
end

-- FIX: GFilszFld bloquea la carga de custom acts en la segunda llamada a aLoadAllTablAS.
-- El DRM de ActMod setea GFilszFld=29350 antes de llamar aLoadAllTablAS(true), y dentro
-- de AA_JetAllAddTabCAct el guard "if ata and not GFilszFld" falla → custom acts no cargan.
-- Solución: wrapper que pone GFilszFld=nil durante la llamada y luego lo restaura.
if SERVER then
    timer.Create("DebugActMod_FixCustomActs", 5, 1, function()
        if not A_AM or not A_AM.ActMod or not A_AM.ActMod.aLoadAllTablAS then
            print("[DebugActMod] Fix: aLoadAllTablAS no disponible a los 5s")
            return
        end
        local origLAT = A_AM.ActMod.aLoadAllTablAS
        function A_AM.ActMod:aLoadAllTablAS(itsChk)
            local savedFld = A_AM.ActMod.GFilszFld
            A_AM.ActMod.GFilszFld = nil
            origLAT(self, itsChk)
            A_AM.ActMod.GFilszFld = savedFld
        end
        print("[DebugActMod] Fix activo: aLoadAllTablAS override instalado")
    end)
end

if not DEBUG_ACTMOD then return end

-- Imprimir estado de actmod ~8s despues del arranque (despues del timer de 4s + recheck)
if SERVER then
    timer.Create("DebugActMod_State", 8, 1, function()
        if not A_AM or not A_AM.ActMod then
            print("[DebugActMod] ERROR: A_AM.ActMod no inicializado a los 8s!")
            return
        end

        print("[DebugActMod] ========== ESTADO DE ACTMOD ==========")
        print("[DebugActMod] LuaOri  : " .. tostring(A_AM.ActMod.GFilsz and A_AM.ActMod.GFilsz["LuaOri"]))
        print("[DebugActMod] GFilszFld: " .. tostring(A_AM.ActMod.GFilszFld))
        print("[DebugActMod] Total actos en GTabActO: " .. table.Count(A_AM.ActMod.GTabActO or {}))

        -- Listar actos custom (amod_cumact_*)
        local customList = {}
        for k in pairs(A_AM.ActMod.GTabActO or {}) do
            if string.sub(k, 1, 12) == "amod_cumact_" then
                table.insert(customList, k)
            end
        end
        table.sort(customList)
        print("[DebugActMod] Actos custom cargados (" .. #customList .. "):")
        for _, k in ipairs(customList) do
            print("  -> " .. k)
        end

        if #customList == 0 then
            print("[DebugActMod] *** ADVERTENCIA: sin actos custom. Dump GFilsz: ***")
            for k, v in pairs(A_AM.ActMod.GFilsz or {}) do
                print("  GFilsz[" .. tostring(k) .. "] = " .. tostring(v))
            end
        end
        print("[DebugActMod] =========================================")
    end)

    -- Wrapper sobre A_ActMod_GetActString: imprime solo cuando un acto NO se encuentra
    timer.Create("DebugActMod_Wrap", 9, 1, function()
        if not A_AM or not A_AM.ActMod or not A_AM.ActMod.A_ActMod_GetActString then
            print("[DebugActMod] ERROR: A_ActMod_GetActString no existe a los 9s!")
            return
        end

        local orig = A_AM.ActMod.A_ActMod_GetActString
        A_AM.ActMod.A_ActMod_GetActString = function(self, st)
            local result = orig(self, st)
            if not A_AM.ActMod.GTabActO or not A_AM.ActMod.GTabActO[result.txt] then
                print("[DebugActMod] Acto NO encontrado: input='" .. tostring(st)
                    .. "' resolved='" .. tostring(result.txt) .. "'")
                -- Buscar si existe con prefijo amod_cumact_ para diagnostico
                local withPrefix = "amod_cumact_" .. tostring(st):lower():gsub("%s+$","")
                if A_AM.ActMod.GTabActO and A_AM.ActMod.GTabActO[withPrefix] then
                    print("[DebugActMod]   (SI existe como '" .. withPrefix .. "' - fallo de resolucion)")
                end
            end
            return result
        end
        print("[DebugActMod] Wrapper instalado en A_ActMod_GetActString")
    end)
end
