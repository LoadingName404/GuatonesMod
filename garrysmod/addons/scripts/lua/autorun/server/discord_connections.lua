if not SERVER then return end

local RELAY_URL = "http://127.0.0.1:9001/webhook"

local function Send(type, data)
    HTTP({
        url     = RELAY_URL,
        method  = "POST",
        body    = util.TableToJSON({ channel = "connections", type = type, data = data }),
        headers = { ["Content-Type"] = "application/json" },
        success = function(code) print("[Discord:connections] OK " .. code) end,
        failed  = function(err)  print("[Discord:connections] FAIL " .. err) end,
    })
end

hook.Add("CheckPassword", "Discord_ConnectionRequest", function(steamID64, ipAddress, svPassword, clPassword, name)
    timer.Simple(0, function()
        Send("connect_request", {
            name      = name      or "Desconocido",
            steamid64 = steamID64 or "?",
            ip        = ipAddress or "?",
        })
    end)
    return nil
end)

hook.Add("PlayerInitialSpawn", "Discord_PlayerSpawn", function(ply)
    timer.Simple(1, function()
        if not IsValid(ply) then return end
        Send("player_join", {
            nick    = ply:Nick(),
            steamid = ply:SteamID(),
            ip      = ply:IPAddress(),
        })
    end)
end)

hook.Add("PlayerDisconnected", "Discord_Disconnect", function(ply)
    if not IsValid(ply) then return end
    Send("player_disconnect", {
        nick    = ply:Nick(),
        steamid = ply:SteamID(),
    })
end)
