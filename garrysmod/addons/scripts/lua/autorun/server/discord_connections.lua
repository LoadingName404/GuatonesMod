if not SERVER then return end

-- =============================================
-- discord_connections.lua  (autorun/server/)
-- 3 eventos distintos:
--   1. Solicitud de conexión (antes de cargar)  ← CheckPassword
--   2. Entra físicamente al juego               ← PlayerInitialSpawn
--   3. Se desconecta                            ← PlayerDisconnected
-- =============================================

local RELAY_URL = "http://127.0.0.1:9001/webhook"

local function SendDiscord(msg)
    HTTP({
        url    = RELAY_URL,
        method = "POST",
        body   = util.TableToJSON({
            channel    = "connections",
            payload    = { content = msg },
            persistent = false
        }),
        headers = { ["Content-Type"] = "application/json" },
        success = function(code) print("[Discord:connections] OK " .. code) end,
        failed  = function(err)  print("[Discord:connections] FAIL " .. err) end
    })
end

local function Timestamp()
    return os.date("[%d/%m/%Y - %H:%M:%S]")
end

-- 1. Solicitud de conexión — se dispara al validar Steam, ANTES de que cargue el mapa
--    Parámetros: steamID64 (string), isBot (bool), networkID, name (nick que usó al conectar)
hook.Add("CheckPassword", "Discord_ConnectionRequest", function(steamID64, ipAddress, svPassword, clPassword, name)
    -- Devolver nil para no interferir con la lógica de contraseña del servidor
    timer.Simple(0, function()
        SendDiscord(
            "📡 **" .. (name or "Desconocido") .. "** solicitó conexión\n" ..
            "`" .. Timestamp() .. "` | SteamID64: `" .. (steamID64 or "?") .. "` | IP: `" .. (ipAddress or "?") .. "`"
        )
    end)
    return nil  -- no bloquear la conexión
end)

-- 2. Jugador termina de cargar y aparece en el juego
hook.Add("PlayerInitialSpawn", "Discord_PlayerSpawn", function(ply)
    timer.Simple(1, function()
        if not IsValid(ply) then return end
        SendDiscord(
            "✅ **" .. ply:Nick() .. "** entró al servidor\n" ..
            "`" .. Timestamp() .. "` | `" .. ply:SteamID() .. "` | `" .. ply:IPAddress() .. "`"
        )
    end)
end)

-- 3. Desconexión
hook.Add("PlayerDisconnected", "Discord_Disconnect", function(ply)
    if not IsValid(ply) then return end
    SendDiscord(
        "❌ **" .. ply:Nick() .. "** se desconectó\n" ..
        "`" .. Timestamp() .. "` | `" .. ply:SteamID() .. "`"
    )
end)