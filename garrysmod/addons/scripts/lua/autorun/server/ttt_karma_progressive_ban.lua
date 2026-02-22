-- ttt_karma_progressive_ban.lua
-- Ubicación: lua/autorun/server/ttt_karma_progressive_ban.lua
--
-- Fix 1: Ban progresivo real (15m -> 30m -> 1h -> 2h -> ...)
-- Fix 2: Detecta RDM + disconnect y aplica ban x10

if engine.ActiveGamemode() ~= "terrortown" then return end

local DATA_FOLDER = "ttt_karma_bans"

if not file.Exists(DATA_FOLDER, "DATA") then
    file.CreateDir(DATA_FOLDER)
end

-- ─── Utilidades de persistencia ─────────────────────────────────────────────

local function GetBanCount(steamid64)
    local path = DATA_FOLDER .. "/" .. steamid64 .. ".txt"
    if not file.Exists(path, "DATA") then return 0 end
    return tonumber(file.Read(path, "DATA") or "0") or 0
end

local function SetBanCount(steamid64, count)
    local path = DATA_FOLDER .. "/" .. steamid64 .. ".txt"
    file.Write(path, tostring(count))
end

-- Duración exponencial: ban #1 = 15m, #2 = 30m, #3 = 60m, #4 = 120m...
local function GetBanLength(count)
    local base = GetConVar("ttt_karma_low_ban_minutes"):GetInt()
    if base <= 0 then base = 15 end
    return base * (2 ^ (count - 1))
end

-- ─── Fix 1: Ban progresivo ───────────────────────────────────────────────────
-- Retornamos FALSE para que TTT NO ejecute su propio KickBan de 15 min fijos.
-- Nosotros mismos aplicamos el ban con la duración correcta.

hook.Add("TTTKarmaLow", "ProgressiveKarmaBan", function(ply)
    if not IsValid(ply) then return false end

    local steamid64 = ply:SteamID64()
    if not steamid64 then return false end

    local count = GetBanCount(steamid64) + 1
    SetBanCount(steamid64, count)

    local length = GetBanLength(count)

    print(string.format("[TTT Karma Ban] Jugador: %s | Ban #%d | Duración: %d minutos",
        ply:Nick(), count, length))

    -- Marcar como karma_kicked para que TTT no haga su propia lógica de disconnect
    ply.karma_kicked = true

    ply:KickBan(length, "Karma bajo (Ban #" .. count .. " — " .. length .. " min)")

    -- Retornar FALSE le dice a TTT que NO ejecute su propio ban
    return false
end)

-- ─── Fix 2: Detección de RDM + disconnect ───────────────────────────────────
--
-- Al inicio de cada ronda guardamos el karma base de cada jugador.
-- Cuando alguien se desconecta durante una ronda activa, calculamos
-- cuánto karma "perdería" (LiveKarma < BaseKarma guardado).
-- Si el karma resultante está por debajo del umbral, se banea x10.

-- Karma base al inicio de la ronda, indexado por SteamID64
local roundStartKarma = {}

-- Guarda el karma base de todos al empezar la ronda
hook.Add("TTTPrepareRound", "TrackRoundStartKarma", function()
    roundStartKarma = {}
    for _, ply in player.Iterator() do
        local sid = ply:SteamID64()
        if sid then
            roundStartKarma[sid] = ply:GetBaseKarma()
        end
    end
end)

hook.Add("TTTBeginRound", "TrackRoundStartKarmaBegin", function()
    for _, ply in player.Iterator() do
        local sid = ply:SteamID64()
        if sid and not roundStartKarma[sid] then
            roundStartKarma[sid] = ply:GetBaseKarma()
        end
    end
end)

-- También registrar jugadores que se unan durante la partida
hook.Add("PlayerInitialSpawn", "TrackNewPlayerKarma", function(ply)
    -- Usamos un pequeño delay para que el karma esté inicializado
    timer.Simple(3, function()
        if IsValid(ply) then
            local sid = ply:SteamID64()
            if sid then
                roundStartKarma[sid] = ply:GetBaseKarma()
            end
        end
    end)
end)

hook.Add("PlayerDisconnected", "AntiRDMDisconnect", function(ply)
    -- Si ya fue baneado por karma normal, no doble-banear
    if ply.karma_kicked then return end

    -- Solo actuar durante una ronda activa
    local state = GetRoundState and GetRoundState() or -1
    -- ROUND_ACTIVE = 3 en TTT
    if state ~= ROUND_ACTIVE then return end

    local sid = ply:SteamID64()
    if not sid then return end

    local karmaAtStart = roundStartKarma[sid]
    if not karmaAtStart then return end

    -- El karma "live" refleja el daño hecho durante esta ronda
    local liveKarma = ply:GetLiveKarma()
    local kickLevel = GetConVar("ttt_karma_low_amount"):GetInt()

    -- Solo actuar si el karma live cayó por debajo del umbral
    -- (es decir, hizo suficiente daño como para ser kickeado)
    if liveKarma > kickLevel then return end

    -- Si su karma al inicio ya era bajo (y se fue antes del kick del round end),
    -- también lo atrapamos
    local count = GetBanCount(sid) + 1
    SetBanCount(sid, count)

    local baseBanMinutes = GetConVar("ttt_karma_low_ban_minutes"):GetInt()
    if baseBanMinutes <= 0 then baseBanMinutes = 15 end

    -- Multiplicador x10 por intentar evitar el ban desconectándose
    local length = GetBanLength(count) * 10

    print(string.format(
        "[TTT Karma Ban] %s se desconectó para evitar ban. Karma: %.0f (umbral: %d) | Ban #%d | Duración: %d minutos",
        ply:Nick(), liveKarma, kickLevel, count, length
    ))

    ply.karma_kicked = true

    -- BanID banea por SteamID directamente (funciona incluso al desconectarse)
    game.KickID(ply:UserID(), "Desconexión para evitar ban por karma bajo")

    -- Aplicar el ban via SteamID usando el sistema de bans de Gmod
    -- Necesitamos usar RunConsoleCommand ya que el jugador puede ya no estar válido
    timer.Simple(0.5, function()
        RunConsoleCommand("banid", tostring(length), sid)
        RunConsoleCommand("writeid")
    end)
end)