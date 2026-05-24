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
    util.AddNetworkString("GuatonesActMod.AmAnimcFiles")
    if DEBUG_ACTMOD then
        print("[DebugActMod] Network strings registradas al arrancar")
    end
end

-- FIX: GFilszFld bloquea la carga de custom acts en la segunda llamada a aLoadAllTablAS.
-- El DRM de ActMod setea GFilszFld=29350 antes de llamar aLoadAllTablAS(true), y dentro
-- de AA_JetAllAddTabCAct el guard "if ata and not GFilszFld" falla → custom acts no cargan.
-- Aplica en servidor Y cliente (ambos corren el loader de ActMod con el mismo guard).
local function installALoadAllTablASFix(side)
    if not A_AM or not A_AM.ActMod or not A_AM.ActMod.aLoadAllTablAS then
        return false
    end
    if A_AM.ActMod._GFix_Installed then return true end
    A_AM.ActMod._GFix_Installed = true
    local origLAT = A_AM.ActMod.aLoadAllTablAS
    function A_AM.ActMod:aLoadAllTablAS(itsChk)
        local savedFld = A_AM.ActMod.GFilszFld
        A_AM.ActMod.GFilszFld = nil
        origLAT(self, itsChk)
        A_AM.ActMod.GFilszFld = savedFld
    end
    if DEBUG_ACTMOD then
        print("[DebugActMod] Fix activo: aLoadAllTablAS override instalado (" .. side .. ")")
    end
    return true
end

if SERVER then
    -- En servidor: 5s despues del arranque.
    timer.Create("DebugActMod_FixCustomActs", 5, 1, function()
        installALoadAllTablASFix("sv")
    end)

    -- FIX CLIENTE: recopilar todos los archivos de am_animc a los 13s (despues
    -- de que commission hub haya cargado) y enviarlos a los clientes.
    -- En el cliente, file.Find("actmod/am_animc/*.lua","LUA") devuelve vacio
    -- porque los archivos llegan via AddCSLuaFile (no estan en el addon dir).
    -- El cliente parchea file.Find para inyectar esta lista y que ActMod los encuentre.
    local amAnimcFileList = nil

    local function sendAmAnimcFiles(pl)
        if not amAnimcFileList then return end
        net.Start("GuatonesActMod.AmAnimcFiles")
        net.WriteUInt(#amAnimcFileList, 8)
        for _, fname in ipairs(amAnimcFileList) do
            net.WriteString(fname)
        end
        net.Send(pl)
    end

    timer.Create("GuatonesActMod_CollectAmAnimcFiles", 13, 1, function()
        amAnimcFileList = file.Find("actmod/am_animc/*.lua", "LUA") or {}
        if DEBUG_ACTMOD then
            print("[DebugActMod-SV] am_animc files a enviar a clientes: " .. #amAnimcFileList)
        end
        for _, pl in ipairs(player.GetAll()) do
            sendAmAnimcFiles(pl)
        end
    end)

    hook.Add("PlayerInitialSpawn", "GuatonesActMod_SendAmAnimcFiles", function(pl)
        sendAmAnimcFiles(pl)
    end)
end

-- Variables de scope de archivo para que el debug del cliente pueda leerlas.
local _findPatched = false
local _amAnimcFiles = {}

-- FIX CLIENTE: parcha file.Find para que ActMod encuentre los archivos de am_animc
-- que llegan via AddCSLuaFile (accesibles con file.Exists pero invisibles a file.Find).
if CLIENT then

    local function applyAmAnimcPatch(fnames)
        _amAnimcFiles = fnames
        if _findPatched then return end
        _findPatched = true
        local origFind = file.Find
        file.Find = function(pattern, searchPath, sort)
            local results, dirs = origFind(pattern, searchPath, sort)
            if isstring(pattern) and pattern:find("am_animc") and searchPath == "LUA" then
                local inResults = {}
                for _, v in ipairs(results) do inResults[v] = true end
                for _, fname in ipairs(_amAnimcFiles) do
                    if not inResults[fname] and file.Exists("actmod/am_animc/" .. fname, "LUA") then
                        table.insert(results, fname)
                    end
                end
            end
            return results, dirs
        end
        if DEBUG_ACTMOD then
            print("[DebugActMod-CL] file.Find parchado: " .. #fnames .. " archivos am_animc inyectados")
        end
    end

    -- Recibir lista de archivos del servidor y activar el parche
    net.Receive("GuatonesActMod.AmAnimcFiles", function()
        local count = net.ReadUInt(8)
        local fnames = {}
        for i = 1, count do fnames[i] = net.ReadString() end

        applyAmAnimcPatch(fnames)
        installALoadAllTablASFix("cl")

        -- Si ActMod ya inicializo y ya cargo emotes, recargar para incluir commission hub
        if A_AM and A_AM.ActMod and A_AM.ActMod.aLoadAllTablAS
        and table.Count(A_AM.ActMod.GTabActO or {}) > 0 then
            if DEBUG_ACTMOD then
                print("[DebugActMod-CL] Recargando aLoadAllTablAS con archivos de commission hub")
            end
            A_AM.ActMod:aLoadAllTablAS(true)
        end
    end)

    -- Asegurar que el fix de GFilszFld se instale cuando aLoadAllTablAS este disponible
    hook.Add("InitPostEntity", "DebugActMod_FixCustomActsCL", function()
        local function pollFix()
            if not installALoadAllTablASFix("cl") then
                timer.Simple(2, pollFix)
            end
        end
        timer.Simple(2, pollFix)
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

-- =====================================================================
-- DEBUG COMMISSION HUB: diagnostico especifico para categoria "None"
-- Corre ~12s despues del arranque (despues de que el HTTP fetch de Aadons
-- y la segunda llamada a aLoadAllTablAS deberian haber completado).
-- =====================================================================
if SERVER then
    timer.Create("DebugActMod_CommissionHub", 12, 1, function()
        if not A_AM or not A_AM.ActMod then return end

        print("[DebugActMod-CH] ====== DIAGNOSTICO COMMISSION HUB ======")

        -- 1. Verificar Aadons (titulos de categorias autorizados, viene del HTTP fetch)
        local aadons = A_AM.ActMod.Aadons
        if istable(aadons) then
            print("[DebugActMod-CH] Aadons (" .. #aadons .. " entradas):")
            for i, v in ipairs(aadons) do
                print("  [" .. i .. "] " .. tostring(v))
            end
            if table.HasValue(aadons, "ActMod Commission Hub") then
                print("[DebugActMod-CH] *** 'ActMod Commission Hub' ESTA en Aadons → archivos necesitan firma valida")
            else
                print("[DebugActMod-CH] 'ActMod Commission Hub' NO esta en Aadons → titulo libre de usar sin firma")
            end
        else
            print("[DebugActMod-CH] Aadons = nil (HTTP fetch no completo o fallo)")
        end

        -- 2. Verificar Aedons (IDs de autores autorizados)
        local aedons = A_AM.ActMod.Aedons
        if istable(aedons) then
            print("[DebugActMod-CH] Aedons tiene " .. #aedons .. " entradas")
        else
            print("[DebugActMod-CH] Aedons = nil")
        end

        -- 3. Estado de TDCustom[40] (ranura Commission Hub)
        local tdCustom = A_AM.ActMod.TDCustom
        if istable(tdCustom) and istable(tdCustom[40]) then
            local ch = tdCustom[40]
            print("[DebugActMod-CH] TDCustom[40] EXISTE: t='" .. tostring(ch.t) .. "'")
            if istable(ch.N) then
                print("[DebugActMod-CH] TDCustom[40].N (clases registradas): " .. table.concat(ch.N, ", "))
            else
                print("[DebugActMod-CH] TDCustom[40].N = nil → ningun emote comision cargado correctamente")
            end
        else
            print("[DebugActMod-CH] *** TDCustom[40] NO EXISTE → categoria Commission Hub no fue creada")
            if istable(tdCustom) then
                local keys = {}
                for k in pairs(tdCustom) do table.insert(keys, tostring(k)) end
                print("[DebugActMod-CH] Claves en TDCustom: " .. (#keys > 0 and table.concat(keys, ", ") or "(vacio)"))
            else
                print("[DebugActMod-CH] TDCustom = nil")
            end
        end

        -- 4. Emotes de comision en GTabActO (clase 41-48 = original 1-8 + 40)
        local commissionActs = {}
        for k, v in pairs(A_AM.ActMod.GTabActO or {}) do
            if isnumber(v.class) and v.class >= 41 and v.class <= 48 then
                table.insert(commissionActs, { key = k, name = tostring(v.GetName), class = v.class })
            end
        end
        if #commissionActs > 0 then
            print("[DebugActMod-CH] Emotes con clase Commission Hub (41-48) en GTabActO (" .. #commissionActs .. "):")
            for _, e in ipairs(commissionActs) do
                print("  -> '" .. e.key .. "' name='" .. e.name .. "' class=" .. e.class)
            end
        else
            print("[DebugActMod-CH] *** NINGÚN emote con clase 41-48 en GTabActO")
        end

        -- 5. Errores registrados por AA_JetAllAddTabCAct para archivos de comision
        local errTab = A_AM.ActMod.GetAllErrTabAct
        if istable(errTab) and istable(errTab["Errors"]) then
            local hasErrors = false
            for fname, fErrs in pairs(errTab["Errors"]) do
                -- solo mostrar archivos que tengan errores
                if istable(fErrs) and not table.IsEmpty(fErrs) then
                    hasErrors = true
                    print("[DebugActMod-CH] Errores en '" .. tostring(fname) .. "':")
                    for k, v in pairs(fErrs) do
                        if istable(v) then
                            for _, msg in ipairs(v) do print("    [" .. tostring(k) .. "] " .. tostring(msg)) end
                        else
                            print("    " .. tostring(v))
                        end
                    end
                end
            end
            if not hasErrors then
                print("[DebugActMod-CH] Sin errores registrados en GetAllErrTabAct[Errors]")
            end
        else
            print("[DebugActMod-CH] GetAllErrTabAct[Errors] = nil o vacio")
        end

        -- 6. Log de carga por archivo (muestra hasta donde llego cada uno)
        if istable(errTab) and istable(errTab["log"]) then
            print("[DebugActMod-CH] Log de carga por archivo de am_animc/:")
            for fname, fLog in pairs(errTab["log"]) do
                if istable(fLog) then
                    -- buscar la ultima entrada del log para ver hasta donde llego
                    local lastMsg = ""
                    for _, v in pairs(fLog) do
                        if isstring(v) then lastMsg = v
                        elseif istable(v) then
                            for _, msg in ipairs(v) do lastMsg = tostring(msg) end
                        end
                    end
                    print("  [" .. tostring(fname) .. "] ultima entrada: " .. lastMsg)
                end
            end
        end

        -- 7. Verificar tamaño actual de los archivos de comision vs. lo declarado en el header
        print("[DebugActMod-CH] Verificacion de tamaño de archivos s_fortnite_* en am_animc:")
        local files = file.Find("actmod/am_animc/s_fortnite_*.lua", "LUA") or {}
        for _, fname in ipairs(files) do
            local content = file.Read("actmod/am_animc/" .. fname, "LUA")
            if content then
                if content:sub(1,3) == "\239\187\191" then content = content:sub(4) end
                local actualSize = #content
                -- leer el header (segunda linea del archivo)
                local lines = string.Explode("\n", content)
                local declaredSize = nil
                local secret = nil
                for _, line in ipairs(lines) do
                    local trimmed = string.Trim(line)
                    if trimmed:StartWith("//") then
                        local authLine = string.Trim(trimmed:sub(3))
                        local parts = string.Explode("|", authLine)
                        if #parts >= 3 then
                            declaredSize = tonumber(parts[2])
                            secret = parts[3]
                            break
                        end
                    end
                end
                if declaredSize then
                    local match = (declaredSize == actualSize)
                    print("  " .. fname .. ": tamaño actual=" .. actualSize
                        .. " declarado=" .. tostring(declaredSize)
                        .. (match and " [OK]" or " [*** DIFERENTE - archivo modificado ***]"))
                else
                    print("  " .. fname .. ": sin header de tamaño (tamaño actual=" .. actualSize .. ")")
                end
            else
                print("  " .. fname .. ": NO SE PUDO LEER")
            end
        end

        print("[DebugActMod-CH] ==========================================")
    end)
end

-- =====================================================================
-- DEBUG SV: verificar si los emotes de commission hub estan listos
-- cuando un jugador conecta (problema de timing con el fix de GFilszFld).
-- =====================================================================
if SERVER then
    hook.Add("PlayerInitialSpawn", "DebugActMod_SvPlayerJoin", function(pl)
        local commCount = 0
        for _, v in pairs(A_AM and A_AM.ActMod and A_AM.ActMod.GTabActO or {}) do
            if isnumber(v.class) and v.class >= 41 and v.class <= 48 then
                commCount = commCount + 1
            end
        end
        print("[DebugActMod-SV] Jugador '" .. pl:GetName() .. "' conectando. "
            .. "Commission Hub en GTabActO: " .. commCount
            .. (commCount > 0 and " [OK - seran incluidos en el sync]"
                              or " [*** AUN NO CARGADOS - no se incluiran en el sync al cliente ***]"))
    end)
end

-- =====================================================================
-- DEBUG CL: verificar que llego al cliente despues del sync de ActMod.
-- Corre 10s despues de entrar al juego para dar tiempo al sync.
-- Diagnostica dos causas posibles:
--   A) Archivos am_animc/ no enviados al cliente (AddCSLuaFile faltante)
--   B) Sync de ActMod no incluye entradas de Commission Hub
-- =====================================================================
if CLIENT then
    hook.Add("InitPostEntity", "DebugActMod_ClientState", function()
        timer.Simple(10, function()
            print("[DebugActMod-CL] ====== ESTADO CLIENTE POST-SYNC ======")

            if not A_AM or not A_AM.ActMod then
                print("[DebugActMod-CL] A_AM.ActMod no disponible en cliente")
                return
            end

            -- 0. Estado del fix, parche file.Find y authorization en cliente
            print("[DebugActMod-CL] _GFix_Installed: " .. tostring(A_AM.ActMod._GFix_Installed))
            print("[DebugActMod-CL] GFilszFld: " .. tostring(A_AM.ActMod.GFilszFld))
            print("[DebugActMod-CL] file.Find parchado: " .. tostring(_findPatched))
            print("[DebugActMod-CL] archivos am_animc inyectados: " .. #_amAnimcFiles)
            local aedons = A_AM.ActMod.Aedons
            print("[DebugActMod-CL] Aedons en cliente: " .. (istable(aedons) and #aedons .. " entradas" or "nil"))
            local aadons = A_AM.ActMod.Aadons
            print("[DebugActMod-CL] Aadons en cliente: " .. (istable(aadons) and table.concat(aadons, ", ") or "nil"))

            -- 1. Total de emotes en GTabActO del cliente
            local gtab = A_AM.ActMod.GTabActO or {}
            print("[DebugActMod-CL] Total emotes en GTabActO: " .. table.Count(gtab))

            -- 2. TDCustom[40] en cliente (categoria Commission Hub)
            local td = A_AM.ActMod.TDCustom
            if td and td[40] then
                print("[DebugActMod-CL] TDCustom[40] EXISTE: t='" .. tostring(td[40].t) .. "'")
                if istable(td[40].N) then
                    print("[DebugActMod-CL] TDCustom[40].N: " .. table.concat(td[40].N, ", "))
                else
                    print("[DebugActMod-CL] TDCustom[40].N = nil")
                end
            else
                print("[DebugActMod-CL] *** TDCustom[40] NO EXISTE → Commission Hub no fue sincronizada al cliente ***")
            end

            -- 3. Emotes Commission Hub en GTabActO del cliente
            local commActs = {}
            for k, v in pairs(gtab) do
                if isnumber(v.class) and v.class >= 41 and v.class <= 48 then
                    table.insert(commActs, k)
                end
            end
            table.sort(commActs)
            print("[DebugActMod-CL] Emotes Commission Hub (clase 41-48): " .. #commActs)
            if #commActs == 0 then
                print("[DebugActMod-CL] *** PROBLEMA CONFIRMADO: el cliente no recibio emotes de commission hub ***")
            else
                for _, k in ipairs(commActs) do
                    print("[DebugActMod-CL]   -> " .. k)
                end
            end

            -- 4. Verificar si los archivos de commission hub son accesibles en el cliente.
            --    En GMod, file.Exists(path, "LUA") solo devuelve true si el servidor
            --    llamo AddCSLuaFile para ese archivo. Si todos son false, el servidor
            --    no esta enviando los Lua de commission hub → fix: AddCSLuaFile en sutep_actmod.lua
            print("[DebugActMod-CL] Acceso a archivos am_animc desde cliente (solo accesibles si AddCSLuaFile fue llamado):")
            local testFiles = {
                "actmod/am_animc/s_fortnite_youthflume.lua",
                "actmod/am_animc/s_fortnite_bibbidiba.lua",
                "actmod/am_animc/s_fortnite_modernmix.lua",
                "actmod/am_animc/s_fortnite_miine.lua",
                "actmod/am_animc/s_fortnite_timeless.lua",
                "actmod/am_animc/s_fortnite_veniceg.lua",
                "actmod/am_animc/s_fortnite_bringitar.lua",
                "actmod/am_animc/s_fortnite_ggreeting.lua",
                "actmod/am_animc/s_fortnite_gsummer.lua",
                "actmod/am_animc/s_fortnite_thoughtiwasdead.lua",
            }
            local anyAccessible = false
            for _, f in ipairs(testFiles) do
                local exists = file.Exists(f, "LUA")
                if exists then anyAccessible = true end
                print("  " .. f .. ": " .. (exists and "[ACCESIBLE]" or "[NO ACCESIBLE - no enviado por sv]"))
            end
            if not anyAccessible then
                print("[DebugActMod-CL] → CAUSA A: ningun archivo am_animc llego al cliente")
                print("[DebugActMod-CL]   FIX: agregar AddCSLuaFile() en sutep_actmod.lua para los archivos de commission hub")
            elseif #commActs == 0 then
                print("[DebugActMod-CL] → CAUSA B: archivos accesibles pero GTabActO sin emotes commission hub")
                print("[DebugActMod-CL]   FIX: el cliente necesita incluir/ejecutar estos archivos igual que el servidor")
            end

            print("[DebugActMod-CL] =======================================")
        end)
    end)
end
