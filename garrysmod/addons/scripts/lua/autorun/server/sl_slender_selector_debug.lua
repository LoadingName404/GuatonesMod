-- ============================================================
-- STOP IT SLENDER - DEBUG DE SELECCION DE SLENDER
-- Coloca en: garrysmod/lua/autorun/server/sl_slender_selector_debug.lua
-- Solo activo en gamemode stopitslender.
-- Activa con: slender_sel_debug 1
-- Comandos: sl_sel_status | sl_sel_log | sl_sel_clear
-- ============================================================

if engine.ActiveGamemode() ~= "stopitslender" then return end

local SEL_DEBUG = CreateConVar("slender_sel_debug", 0, FCVAR_ARCHIVE + FCVAR_NOTIFY,
    "Activa debug de seleccion de slender (0=off, 1=on)")

local log_buffer = {}
local MAX_LOG    = 200

local function slog(msg, tag)
    if not SEL_DEBUG:GetBool() then return end
    tag = tag or "INFO"
    local entry = string.format("[SL-SEL][%s] %s | %s", tag, os.date("%H:%M:%S"), tostring(msg))
    print(entry)
    table.insert(log_buffer, entry)
    if #log_buffer > MAX_LOG then table.remove(log_buffer, 1) end
end

local function slog_always(msg, tag)
    tag = tag or "INFO"
    local entry = string.format("[SL-SEL][%s] %s | %s", tag, os.date("%H:%M:%S"), tostring(msg))
    print(entry)
    table.insert(log_buffer, entry)
    if #log_buffer > MAX_LOG then table.remove(log_buffer, 1) end
end

local function sep(char) slog_always(string.rep(char or "-", 56)) end

-- ============================================================
-- SNAPSHOT DEL ESTADO DE JUGADORES
-- ============================================================
local function SnapshotPlayers(label)
    if not SEL_DEBUG:GetBool() then return end
    slog("--- SNAPSHOT: " .. label .. " ---", "SNAP")
    local all = player.GetAll()
    slog("Total jugadores: " .. #all, "SNAP")

    local gm = GAMEMODE or gmod.GetGamemode()
    local teamNames = {}
    if TEAM_HUMENS   then teamNames[TEAM_HUMENS]   = "HUMENS"   end
    if TEAM_SLENDER  then teamNames[TEAM_SLENDER]  = "SLENDER"  end
    if TEAM_SPECTATOR then teamNames[TEAM_SPECTATOR] = "SPEC"   end

    for _, pl in ipairs(all) do
        local tn  = teamNames[pl:Team()] or ("TEAM_"..pl:Team())
        local bot = pl:IsBot() and "[BOT]" or "[HUMANO]"
        local last = (gm and gm.LastSlender == pl) and " *LastSlender*" or ""
        slog(string.format("  %s %s -> %s%s", bot, pl:Nick(), tn, last), "SNAP")
    end

    -- Bots slendy
    local bots = ents.FindByClass("slendy")
    slog("Bots slendy activos: " .. #bots, "SNAP")

    -- VersusMode
    if gm then
        slog("VersusMode: " .. tostring(gm.VersusMode), "SNAP")
        if gm.GetNeededSlenderCount then
            local ok, n = pcall(function() return gm:GetNeededSlenderCount() end)
            slog("GetNeededSlenderCount -> " .. (ok and tostring(n) or "ERROR: "..tostring(n)), "SNAP")
        end
        local roundState = "?"
        if gm and gm.GetRoundState then
            roundState = gm:GetRoundState()
        end
        slog("RoundState: " .. tostring(roundState), "SNAP")
    end
end

-- ============================================================
-- HOOKS: INTERCEPTAR PUNTOS CLAVE DE SELECCION
-- ============================================================

-- Cuando BeginRound dispara
hook.Add("InitPostEntity", "SL_SelDebug_Init", function()
    timer.Simple(2, function()
        if not SEL_DEBUG:GetBool() then return end
        sep("=")
        slog("Sistema de debug cargado. slender_sel_debug=1 activo.", "INIT")
        sep("=")
    end)
end)

-- Interceptar SetTeam para rastrear TODOS los cambios de equipo
local orig_SetTeam = debug and debug.getinfo and nil
hook.Add("OnEntityCreated", "SL_SelDebug_WatchSetTeam", function(ent)
    -- No necesitamos esto, usamos otro método
end)

-- Hook más confiable: PlayerChangedTeam 
hook.Add("OnPlayerChangedTeam", "SL_SelDebug_TeamChange", function(pl, oldTeam, newTeam)
    if not SEL_DEBUG:GetBool() then return end
    local teamNames = {}
    if TEAM_HUMENS    then teamNames[TEAM_HUMENS]    = "HUMENS"   end
    if TEAM_SLENDER   then teamNames[TEAM_SLENDER]   = "SLENDER"  end
    if TEAM_SPECTATOR then teamNames[TEAM_SPECTATOR] = "SPEC"     end

    local oldN = teamNames[oldTeam] or ("TEAM_"..tostring(oldTeam))
    local newN = teamNames[newTeam] or ("TEAM_"..tostring(newTeam))
    local bot  = pl:IsBot() and "[BOT]" or "[HUMANO]"

    slog(string.format("CAMBIO EQUIPO: %s %s :: %s -> %s", bot, pl:Nick(), oldN, newN),
        newTeam == TEAM_SLENDER and "SLENDER!" or "TEAM")

    if newTeam == TEAM_SLENDER then
        sep("*")
        slog(">>> JUGADOR ASIGNADO COMO SLENDER: " .. pl:Nick(), "SLENDER!")
        slog("    Steam: " .. pl:SteamID(), "SLENDER!")
        slog("    Es bot: " .. tostring(pl:IsBot()), "SLENDER!")
        -- Stack trace para saber desde dónde se llama
        slog("    Traceback: " .. debug.traceback("", 2):gsub("\n", " | "), "STACK")
        sep("*")
    end
end)

-- Cuando se crea una entidad slendy (bot)
hook.Add("OnEntityCreated", "SL_SelDebug_SlendyBot", function(ent)
    if not SEL_DEBUG:GetBool() then return end
    if not IsValid(ent) or ent:GetClass() ~= "slendy" then return end
    timer.Simple(0, function()
        if not IsValid(ent) then return end
        sep("!")
        slog(">>> BOT SLENDY CREADO (entidad " .. ent:EntIndex() .. ")", "BOT!")
        slog("    Traceback: " .. debug.traceback("", 2):gsub("\n", " | "), "STACK")
        -- Estado del juego al momento de crear el bot
        local gm = GAMEMODE or gmod.GetGamemode()
        if gm then
            local humans  = TEAM_HUMENS  and #team.GetPlayers(TEAM_HUMENS)  or "?"
            local slends  = TEAM_SLENDER and #team.GetPlayers(TEAM_SLENDER) or "?"
            local bots    = #ents.FindByClass("slendy")
            slog("    Estado: humanos=" .. humans .. " slenders_player=" .. slends .. " bots_total=" .. bots, "BOT!")
            slog("    VersusMode=" .. tostring(gm.VersusMode), "BOT!")
            if gm.GetNeededSlenderCount then
                local ok, n = pcall(function() return gm:GetNeededSlenderCount() end)
                slog("    Needed=" .. (ok and tostring(n) or "ERR"), "BOT!")
            end
        end
        sep("!")
    end)
end)

-- Interceptar PlayerInitialSpawn
hook.Add("PlayerInitialSpawn", "SL_SelDebug_InitialSpawn", function(pl)
    if not SEL_DEBUG:GetBool() then return end
    local gm = GAMEMODE or gmod.GetGamemode()
    local rs = gm and gm.GetRoundState and gm:GetRoundState() or "?"
    slog(string.format("PlayerInitialSpawn: %s [%s] | RoundState=%s",
        pl:Nick(), pl:IsBot() and "BOT" or "HUMANO", tostring(rs)), "SPAWN")
end)

-- Snap al inicio de BeginRound
hook.Add("SL_BeginRound", "SL_SelDebug_BeginRound", function()
    if not SEL_DEBUG:GetBool() then return end
    sep("=")
    slog("EVENTO: BeginRound", "ROUND")
    SnapshotPlayers("BeginRound inicio")
    sep("=")
    -- Snapshot diferido para ver el estado post-asignación
    timer.Simple(1,  function() SnapshotPlayers("BeginRound +1s") end)
    timer.Simple(5,  function() SnapshotPlayers("BeginRound +5s") end)
    timer.Simple(21, function() SnapshotPlayers("CheckSlenderman +1s (post-timer 20s)") end)
end)

hook.Add("SL_CheckSlenderman", "SL_SelDebug_CheckSlenderman", function()
    if not SEL_DEBUG:GetBool() then return end
    sep("=")
    slog("EVENTO: CheckSlenderman", "CHECK")
    SnapshotPlayers("CheckSlenderman inicio")
end)

-- ============================================================
-- COMANDOS DE CONSOLA
-- ============================================================
concommand.Add("sl_sel_status", function(pl, cmd, args)
    if IsValid(pl) and not pl:IsAdmin() then return end
    sep("=")
    slog_always("=== STATUS ACTUAL ===", "CMD")
    SnapshotPlayers("sl_sel_status manual")
    sep("=")
    if IsValid(pl) then pl:ChatPrint("[SL-SEL] Ver consola del servidor.") end
end)

concommand.Add("sl_sel_log", function(pl, cmd, args)
    if IsValid(pl) and not pl:IsAdmin() then return end
    local n = tonumber(args[1]) or 50
    print("============ SL-SEL LOG (ultimas " .. n .. " entradas) ============")
    local start = math.max(1, #log_buffer - n + 1)
    for i = start, #log_buffer do
        print(log_buffer[i])
    end
    print("============ FIN LOG ============")
    if IsValid(pl) then pl:ChatPrint("[SL-SEL] Ver consola del servidor.") end
end)

concommand.Add("sl_sel_clear", function(pl, cmd, args)
    if IsValid(pl) and not pl:IsAdmin() then return end
    log_buffer = {}
    slog_always("Log limpiado.", "CMD")
    if IsValid(pl) then pl:ChatPrint("[SL-SEL] Log limpiado.") end
end)

-- Activar/desactivar rápido
concommand.Add("sl_sel_on",  function() RunConsoleCommand("slender_sel_debug", "1") print("[SL-SEL] Debug ACTIVADO.") end)
concommand.Add("sl_sel_off", function() RunConsoleCommand("slender_sel_debug", "0") print("[SL-SEL] Debug DESACTIVADO.") end)

print("[SL-SEL] sl_slender_selector_debug cargado.")
print("[SL-SEL] Comandos: sl_sel_on | sl_sel_off | sl_sel_status | sl_sel_log [n] | sl_sel_clear")
