-- sutep_actmod_fix.lua
-- Fixes funcionales para problemas con emotes externos del ActMod (commission hub, etc).
-- No imprime nada por si mismo: si sutep_actmod_debug.lua esta cargado y DEBUG_ACTMOD=true,
-- usa el hook GuatonesActModDebugLog para reportar su progreso.

local function dbg(msg)
    if GuatonesActModDebugLog then GuatonesActModDebugLog(msg) end
end

-- Estado expuesto para que sutep_actmod_debug.lua pueda inspeccionarlo sin
-- duplicar logica ni acoplarse a variables locales de este archivo.
GuatonesActModFixState = GuatonesActModFixState or {
    findPatched = false,
    amAnimcFiles = {},
}

-- FIX: Registrar network strings faltantes tempranamente.
-- am_sys_1_sv.lua las registra ~4s despues del arranque (tras SetChfg),
-- pero el cliente puede llamar net.Start antes de eso. Este archivo carga
-- en el arranque del servidor, antes de que conecte cualquier jugador.
if SERVER then
    util.AddNetworkString("A_AM.ActMod.SvToCl_Tab")
    util.AddNetworkString("A_AM.ActMod.ClToSv_Tab")
    util.AddNetworkString("GuatonesActMod.AmAnimcFiles")
    dbg("Network strings registradas al arrancar")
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
    dbg("Fix activo: aLoadAllTablAS override instalado (" .. side .. ")")
    return true
end

if SERVER then
    -- En servidor: 5s despues del arranque.
    timer.Create("GuatonesActModFix_CustomActs", 5, 1, function()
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
        dbg("am_animc files a enviar a clientes: " .. #amAnimcFileList)
        for _, pl in ipairs(player.GetAll()) do
            sendAmAnimcFiles(pl)
        end
    end)

    hook.Add("PlayerInitialSpawn", "GuatonesActMod_SendAmAnimcFiles", function(pl)
        sendAmAnimcFiles(pl)
    end)
end

-- FIX CLIENTE: parcha file.Find para que ActMod encuentre los archivos de am_animc
-- que llegan via AddCSLuaFile (accesibles con file.Exists pero invisibles a file.Find).
if CLIENT then

    local function applyAmAnimcPatch(fnames)
        GuatonesActModFixState.amAnimcFiles = fnames
        if GuatonesActModFixState.findPatched then return end
        GuatonesActModFixState.findPatched = true
        local origFind = file.Find
        file.Find = function(pattern, searchPath, sort)
            local results, dirs = origFind(pattern, searchPath, sort)
            if isstring(pattern) and pattern:find("am_animc") and searchPath == "LUA" then
                local inResults = {}
                for _, v in ipairs(results) do inResults[v] = true end
                for _, fname in ipairs(GuatonesActModFixState.amAnimcFiles) do
                    if not inResults[fname] and file.Exists("actmod/am_animc/" .. fname, "LUA") then
                        table.insert(results, fname)
                    end
                end
            end
            return results, dirs
        end
        dbg("file.Find parchado: " .. #fnames .. " archivos am_animc inyectados")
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
            dbg("Recargando aLoadAllTablAS con archivos de commission hub")
            A_AM.ActMod:aLoadAllTablAS(true)
        end
    end)

    -- Asegurar que el fix de GFilszFld se instale cuando aLoadAllTablAS este disponible
    hook.Add("InitPostEntity", "GuatonesActModFix_CustomActsCL", function()
        local function pollFix()
            if not installALoadAllTablASFix("cl") then
                timer.Simple(2, pollFix)
            end
        end
        timer.Simple(2, pollFix)
    end)
end
