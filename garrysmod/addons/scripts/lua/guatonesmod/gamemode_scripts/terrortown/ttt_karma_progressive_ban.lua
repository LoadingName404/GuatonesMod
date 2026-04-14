-- ttt_karma_progressive_ban.lua
-- Ubicación: lua/autorun/server/ttt_karma_progressive_ban.lua
--
-- Fix 1: Ban progresivo real (15m -> 30m -> 1h -> 2h -> ...)
-- Fix 2: Detecta RDM + disconnect y aplica ban x10
local DATA_FOLDER = "ttt_karma_bans"
local RELAY_URL   = "http://127.0.0.1:9001/webhook"

local function MinutesToString(mins)
    if mins >= 1440 then
        local d = math.floor(mins / 1440)
        return d .. (d == 1 and " día" or " días")
    elseif mins >= 60 then
        local h = math.floor(mins / 60)
        return h .. (h == 1 and " hora" or " horas")
    else
        return mins .. " min"
    end
end

local function SendBanToDiscord(ply, banCount, lengthMinutes, reason)
    local steamid   = ply:SteamID() or "?"
    local steamid64 = ply:SteamID64() or "?"
    local nick      = ply:Nick() or "Desconocido"
    local ip        = ply:IPAddress() or "?"
    local karma     = math.Round(ply:GetLiveKarma() or 0)
    local durStr    = MinutesToString(lengthMinutes)
    local timestamp = os.date("[%d/%m/%Y - %H:%M:%S]")
    local unbanTs   = os.time() + (lengthMinutes * 60)
    local unbanStr  = os.date("%d/%m/%Y %H:%M", unbanTs)

    local payload = {
        embeds = {{
            title = "🔨 Ban por Karma — " .. nick,
            color = 0xE74C3C,
            fields = {
                { name = "Jugador",      value = "`" .. nick .. "`",      inline = true  },
                { name = "SteamID",      value = "`" .. steamid .. "`",   inline = true  },
                { name = "IP",           value = "`" .. ip .. "`",        inline = true  },
                { name = "Karma",        value = "`" .. karma .. "`",     inline = true  },
                { name = "Razón",        value = "`" .. reason .. "`",    inline = false },
                { name = "Duración",     value = "`" .. durStr .. "`",    inline = true  },
                { name = "Expira",       value = "`" .. unbanStr .. "`",  inline = true  },
                { name = "Veces baneado",value = "`" .. banCount .. "x`", inline = true  },
            },
            footer = { text = "SteamID64: " .. steamid64 },
            timestamp = os.date("!%Y-%m-%dT%H:%M:%SZ"),
        }}
    }

    HTTP({
        url     = RELAY_URL,
        method  = "POST",
        body    = util.TableToJSON({ channel = "bans", payload = payload }),
        headers = { ["Content-Type"] = "application/json" },
        success = function(code) print("[Discord:bans] OK " .. code) end,
        failed  = function(err)  print("[Discord:bans] FAIL " .. err) end,
    })
end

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

    local reason = "Karma bajo (Ban #" .. count .. " — " .. length .. " min)"
    ply:KickBan(length, reason)
    SendBanToDiscord(ply, count, length, reason)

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

    local reason = "Desconexión para evitar ban por karma bajo (Ban #" .. count .. " — " .. length .. " min)"
    ply:KickBan(length, reason)
    SendBanToDiscord(ply, count, length, reason)
end)