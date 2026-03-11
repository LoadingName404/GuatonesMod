if not SERVER then return end

local RELAY_URL = "http://127.0.0.1:9001/webhook"

local function SendDiscord(channel, payload, persistent)
    HTTP({
        url    = RELAY_URL,
        method = "POST",
        body   = util.TableToJSON({
            channel    = channel,
            payload    = payload,
            persistent = persistent or false
        }),
        headers = { ["Content-Type"] = "application/json" },
        success = function(code) print("[Discord:" .. channel .. "] OK " .. code) end,
        failed  = function(err)  print("[Discord:" .. channel .. "] FAIL " .. err) end
    })
end

local GAMEMODE_LABELS = {
    cinema_modded            = "Cinema` <:cinema~1:1479553680859467776>",
    deathrun                 = "DeathRun` <:deathrun:1479384533525856387>",
    driveandseek             = "Drive and Seek` <:drs:1477567544096456775>",
    extremefootballthrowdown = "Extreme Football Throwdown` <:eft:1470870082514190369>",
    hideandseek              = "Hide and Seek`",
    melonbomber              = "Melon Bomber` <:mb:1474852077544148992>",
    murder                   = "Murder` <:murder:1466221013867040841>",
    prop_hunt                = "Prop Hunt` <:ph:1466497808348483867>",
    sandbox                  = "Sandbox` <:sandbox:1466180012557205632>",
    stopitslender            = "Stop it, Slender!` <:slender:1466180027350651032>",
    terrortown               = "Trouble in Terrorist Town` <:ttt:1466497752333680854>",
    thehidden                = "The Hidden` <:hdn:1466220005493444628>",
    trashcompactor           = "Trash Compactor` <:trash:1457489674560995482>",
    youtoucheditlast         = "You Touched It Last` <:ytil:1466497785854562478>",
    zombiesurvival           = "Zombie Survival` <:zs:1466220744383008820>",
}

local function BuildStatusPayload(offline)
    if offline then
        return { content = "🔴 **Servidor GMod OFFLINE**" }
    end
    local map     = game.GetMap() or "desconocido"
    local gmRaw   = engine.ActiveGamemode() or "desconocido"
    local gmLabel = GAMEMODE_LABELS[gmRaw] or (gmRaw .. "`")
    local players = player.GetCount()
    local maxp    = game.MaxPlayers()
    return {
        content =
            "🟢 **Servidor GMod ONLINE**\n" ..
            "Mapa: `" .. map .. "`\n" ..
            "Modo: `" .. gmLabel .. "\n" ..
            "Jugadores: **" .. players .. "/" .. maxp .. "**"
    }
end

hook.Add("Initialize", "Discord_ServerStart", function()
    timer.Simple(3, function()
        SendDiscord("status", BuildStatusPayload(), true)
    end)
end)

hook.Add("PlayerInitialSpawn", "Discord_PlayerJoin", function()
    timer.Simple(2, function()
        SendDiscord("status", BuildStatusPayload(), true)
    end)
end)

hook.Add("PlayerDisconnected", "Discord_PlayerLeave", function()
    timer.Simple(0, function()
        SendDiscord("status", BuildStatusPayload(), true)
    end)
end)

hook.Add("ShutDown", "Discord_ServerStop", function()
    SendDiscord("status", BuildStatusPayload(true), true)
end)