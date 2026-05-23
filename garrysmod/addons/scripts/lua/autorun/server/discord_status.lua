if not SERVER then return end

local RELAY_URL = "http://127.0.0.1:9001/webhook"

local function SendStatus(offline)
    local data
    if offline then
        data = { offline = true }
    else
        data = {
            offline    = false,
            map        = game.GetMap()          or "desconocido",
            gamemode   = engine.ActiveGamemode() or "desconocido",
            players    = player.GetCount(),
            maxplayers = game.MaxPlayers(),
        }
    end
    HTTP({
        url     = RELAY_URL,
        method  = "POST",
        body    = util.TableToJSON({ channel = "status", type = "status_update", persistent = true, data = data }),
        headers = { ["Content-Type"] = "application/json" },
        success = function(code) print("[Discord:status] OK " .. code) end,
        failed  = function(err)  print("[Discord:status] FAIL " .. err) end,
    })
end

-- Debounce: timer.Create con el mismo nombre reemplaza el timer existente,
-- así múltiples joins/disconnects seguidos generan un solo envío.
local function SendStatusDebounced()
    timer.Create("DiscordStatusDebounce", 3, 1, function() SendStatus(false) end)
end

hook.Add("Initialize", "Discord_ServerStart", function()
    timer.Simple(3, function() SendStatus(false) end)
end)

hook.Add("PlayerInitialSpawn", "Discord_PlayerJoin", function()
    SendStatusDebounced()
end)

hook.Add("PlayerDisconnected", "Discord_PlayerLeave", function()
    SendStatusDebounced()
end)

hook.Add("ShutDown", "Discord_ServerStop", function()
    SendStatus(true)
end)
