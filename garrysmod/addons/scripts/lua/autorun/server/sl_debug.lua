-- ============================================================
-- STOP IT SLENDER - ARCHIVO DE DEBUG v2
-- Coloca en: garrysmod/lua/autorun/server/sl_debug.lua
-- Escribe "sl_debug" en la consola del servidor para correr.
-- ============================================================

local GM_NAME = "stopitslender"
local GM_PATH = "gamemodes/" .. GM_NAME .. "/gamemode/"

local FILES_TO_CHECK = {
    "init.lua", "cl_init.lua", "shared.lua",
    "cl_halos.lua", "obj_player_extend.lua", "options_server.lua",
}
local CLIENT_FILES = {
    "shared.lua", "cl_init.lua", "cl_halos.lua", "obj_player_extend.lua",
}

local function log(msg, level)
    local prefix = "[SL-DEBUG] "
    if level == "ok"   then prefix = "[SL-DEBUG] ✓ " end
    if level == "warn" then prefix = "[SL-DEBUG] ⚠ " end
    if level == "err"  then prefix = "[SL-DEBUG] ✗ " end
    print(prefix .. tostring(msg))
end
local function sep() print("============================================================") end

-- ============================================================
-- CHEQUEO NUEVO: GLib / include() hookeado
-- ============================================================
local function CheckGLib()
    sep()
    log("CHEQUEO 0: Conflictos con GLib/Pointshop2 (CAUSA RAIZ)")
    sep()

    -- Detectar si GLib esta activo
    if GLib then
        log("GLib DETECTADO en el servidor!", "err")
        log("  Version: " .. tostring(GLib.Version or "?"))
        log("  GLib hookea include() globalmente. Esto rompe include()")
        log("  dentro del gamemode stopitslender.")
    else
        log("GLib no detectado", "ok")
    end

    -- Detectar si Pointshop2 esta activo
    if Pointshop2 then
        log("Pointshop2 DETECTADO - usa GLib", "warn")
    end

    -- Detectar si include() fue reemplazado
    -- La funcion original de include() viene del engine, es un C function
    -- GLib la reemplaza con una funcion Lua
    local inc_type = tostring(include):sub(1, 8)
    if inc_type == "function" then
        -- En GMod vanilla, include es "C function"
        -- Con GLib es "function" (Lua function)
        local inc_str = tostring(include)
        if string.find(inc_str, "Lua") or not string.find(inc_str, "builtin") then
            log("include() fue REEMPLAZADO por un addon (probablemente GLib)!", "err")
            log("  -> " .. inc_str)
            log("  -> Causa confirmada: include() no funciona en el contexto del gamemode")
        else
            log("include() parece ser el original: " .. inc_str, "ok")
        end
    end

    -- Test directo: intentar compilar obj_player_extend.lua con CompileFile
    log("Probando CompileFile como alternativa a include()...")
    local ok, err = pcall(function()
        local fn = CompileFile(GM_PATH .. "obj_player_extend.lua")
        if fn then
            log("CompileFile(obj_player_extend.lua) -> OK, el archivo es compilable", "ok")
        else
            log("CompileFile(obj_player_extend.lua) -> devolvio nil!", "err")
        end
    end)
    if not ok then
        log("CompileFile lanzo error: " .. tostring(err), "err")
    end

    -- Test con include() normal para ver si crashea
    log("Probando include() de obj_player_extend.lua con pcall...")
    local ok2, err2 = pcall(include, "obj_player_extend.lua")
    if ok2 then
        log("include(obj_player_extend.lua) -> no lanzo error (pero puede haber fallado silenciosamente)", "warn")
    else
        log("include(obj_player_extend.lua) -> LANZO ERROR: " .. tostring(err2), "err")
    end
end

local function CheckFiles()
    sep()
    log("CHEQUEO 1: Existencia de archivos en disco del servidor")
    sep()
    for _, fname in ipairs(FILES_TO_CHECK) do
        local path = GM_PATH .. fname
        local exists = file.Exists(path, "GAME")
        local size   = exists and file.Size(path, "GAME") or 0
        if exists and size > 0 then
            log(fname .. " -> OK (" .. size .. " bytes)", "ok")
        elseif exists and size == 0 then
            log(fname .. " -> EXISTE PERO ESTA VACIO!", "err")
        else
            log(fname .. " -> NO ENCONTRADO en VFS!", "err")
        end
    end
end

local function CheckGMLoaded()
    sep()
    log("CHEQUEO 2: Estado del gamemode cargado")
    sep()
    local gm = gmod and gmod.GetGamemode and gmod.GetGamemode()
    if not gm then log("gmod.GetGamemode() devolvio nil!", "err") return end

    log("Gamemode activo: " .. tostring(gm.FolderName or gm.Name or "?"), "ok")
    if gm.FolderName ~= GM_NAME then
        log("FolderName incorrecto: '" .. tostring(gm.FolderName) .. "'", "err")
    else
        log("FolderName correcto", "ok")
    end

    -- Constantes
    local constants = { TEAM_HUMENS=TEAM_HUMENS, TEAM_SLENDER=TEAM_SLENDER, BATTERY_LIMIT=BATTERY_LIMIT, ROUND_WAIT=ROUND_WAIT }
    log("Constantes de shared.lua/options_server.lua:")
    local anyConst = false
    for name, val in pairs(constants) do
        anyConst = true
        if val ~= nil then
            log("  " .. name .. " = " .. tostring(val), "ok")
        else
            log("  " .. name .. " = NIL -> shared.lua NO se cargo!", "err")
        end
    end
    if not anyConst then log("  (todas son nil - shared.lua crasheo en la primera linea)", "err") end

    -- Funciones
    local funcs = { "BeginRound","EndRoundResult","CheckSlenderman","StartWaitingPhase","SetRoundState" }
    log("Funciones de init.lua:")
    for _, fname in ipairs(funcs) do
        if type(gm[fname]) == "function" then
            log("  GM:" .. fname .. " -> OK", "ok")
        else
            log("  GM:" .. fname .. " -> NO DEFINIDA (init.lua fallo)", "err")
        end
    end
end

local function CheckNetStrings()
    sep()
    log("CHEQUEO 3: Net strings (si son 0, init.lua no termino)")
    sep()
    local nets = { "SL_RoundState","SL_RoundResult","SL_SlenderList","SL_LimitInfo","InitialSpawn","UpdateVotes" }
    for _, netname in ipairs(nets) do
        local id = util.NetworkStringToID(netname)
        if id and id > 0 then
            log(netname .. " -> OK (ID=" .. id .. ")", "ok")
        else
            log(netname .. " -> NO registrada (init.lua no corrio completo)", "err")
        end
    end
end

local function CheckRoundState()
    sep()
    log("CHEQUEO 4: Estado de ronda y jugadores")
    sep()
    local gm = gmod and gmod.GetGamemode and gmod.GetGamemode()
    if not gm then log("Gamemode no disponible", "err") return end

    local stateNames = { [1]="WAIT", [2]="PREP", [3]="ACTIVE", [4]="POST" }
    local state = gm.RoundState
    log("RoundState = " .. tostring(state) .. " (" .. (stateNames[state] or "NIL/DESCONOCIDO") .. ")")
    log("ENDROUND = " .. tostring(ENDROUND))

    local pls = player.GetAll()
    log("Jugadores: " .. #pls)
    for _, pl in ipairs(pls) do
        local tname = team.GetName(pl:Team()) or "?"
        log(string.format("  %s | %s (%d) | Alive:%s", pl:Nick(), tname, pl:Team(), tostring(pl:Alive())))
    end

    if TEAM_SLENDER then log("Slender players: " .. #team.GetPlayers(TEAM_SLENDER)) end
    if TEAM_HUMENS  then log("Human players:   " .. #team.GetPlayers(TEAM_HUMENS))  end
    log("Slendy bots: " .. #ents.FindByClass("slendy"))
end

local function RunAllChecks()
    sep()
    log("STOP IT SLENDER - DIAGNOSTICO v2")
    log("Mapa: " .. game.GetMap() .. " | " .. os.date())
    sep()
    CheckGLib()
    CheckFiles()
    CheckGMLoaded()
    CheckNetStrings()
    CheckRoundState()
    sep()
    log("FIN DEL DIAGNOSTICO")
    sep()
end

concommand.Add("sl_debug", function(pl, cmd, args)
    if IsValid(pl) and not pl:IsAdmin() then
        pl:ChatPrint("[SL-DEBUG] Solo admins.") return
    end
    RunAllChecks()
    if IsValid(pl) then pl:ChatPrint("[SL-DEBUG] Ver consola del servidor.") end
end)

hook.Add("InitPostEntity", "SL_AutoDebug", function()
    timer.Simple(3, function() RunAllChecks() end)
end)

log("sl_debug v2 cargado. Escribe 'sl_debug' para diagnosticar.")