if not SERVER then return end

gameevent.Listen("player_connect")

-- ===== CONFIG =====
local PALABRAS_PROHIBIDAS = {
    "discord.gg/HDtZXyQbA6",
    "HDtZXyQbA6",
    "discord.gg/AfANTxpG",
    "AfANTxpG",
    "discord.gg/Mh3bT9xTch",
    "Mh3bT9xTch",
    "GHACK",
}

local TIEMPO_BAN_MINUTOS = 0 -- 0 = permanente
local MOTIVO = "Spam / Publicidad Discord hacks"

-- ==================

local function ContienePalabraProhibida(texto)
    texto = string.lower(texto)

    for _, palabra in ipairs(PALABRAS_PROHIBIDAS) do
        if string.find(texto, string.lower(palabra), 1, true) then
            return true
        end
    end

    return false
end

local function BanearJugador(ply)
    if not IsValid(ply) then return end
    if ply:IsBot() then return end

    local ip = ply:IPAddress()
    local steamid = ply:SteamID()

    -- Ban por SteamID
    ply:Ban(TIEMPO_BAN_MINUTOS, true)
    ply:Kick(MOTIVO)

    -- Ban por IP (menos fiable, pero solicitado)
    if ip then
        ip = string.Explode(":", ip)[1]
        RunConsoleCommand(
            "ulx",
            "banid",
             "0",
             ip)
    end

    print("[BLACKLIST] Baneado:", steamid, ip or "sin ip")
end

-- CHAT
hook.Add("PlayerSay", "Blacklist_Chat", function(ply, text)
    if ContienePalabraProhibida(text) then
        BanearJugador(ply)
        return ""
    end
end)

-- NOMBRE
hook.Add("PlayerChangedName", "Blacklist_Name", function(ply, oldName, newName)
    if ContienePalabraProhibida(newName) then
        BanearJugador(ply)
    end
end)

-- POR SI ENTRA CON EL NOMBRE YA SETEADO
hook.Add("PlayerInitialSpawn", "Blacklist_InitialName", function(ply)
    timer.Simple(1, function()
        if IsValid(ply) and ContienePalabraProhibida(ply:Nick()) then
            BanearJugador(ply)
        end
    end)
end)

hook.Add("player_connect", "Blacklist_PlayerConnect", function(data)
    if not data or not data.name then return end

    local name = data.name
    local ip = data.address          -- "IP:PORT"
    local steamid = data.networkid   -- "STEAM_0:X:XXXX"

    if ContienePalabraProhibida(name) then
        print("[BLACKLIST] Bloqueado en connect:", name, steamid, ip or "sin ip")

        -- Ban por SteamID
        RunConsoleCommand(
            "ulx",
            "banid",
            steamid,
            "0",
            "Nombre prohibido")

        -- Ban por IP (opcional)
        if ip then
            local cleanIP = string.Explode(":", ip)[1]
            RunConsoleCommand(
                "ulx",
                "banip",
                "0",
                cleanIP)
        end
    end
end)
