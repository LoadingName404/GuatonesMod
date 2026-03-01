if not SERVER then return end

local RELAY_URL = "http://127.0.0.1:9001/webhook"

-- =========================
-- ENVÍO AL RELAY
-- =========================
local function SendDiscord(msg)
    if not msg or msg == "" then return end

    HTTP({
        url = RELAY_URL,
        method = "POST",
        body = util.TableToJSON({
            content = msg
        }),
        headers = {
            ["Content-Type"] = "application/json"
        },
        success = function(code)
            print("[Discord] Relay OK", code)
        end,
        failed = function(err)
            print("[Discord] Relay FAIL", err)
        end
    })
end

-- =========================
-- CONSTRUCCIÓN DEL MENSAJE
-- =========================
local function BuildStatusMessage(offline)
    if offline then
        return "🔴 **Servidor GMod OFFLINE**"
    end

    local map = game.GetMap() or "desconocido"
    local gm = engine.ActiveGamemode() or "desconocido"
    if gm == "deathrun" then
        gm = "DeathRun` <:deathrun:1466179980722569338>"
    elseif gm == "driveandseek" then
        gm = "Drive and Seek` <:drs:1477567544096456775>"
    elseif gm == "extremefootballthrowdown" then
        gm = "Extreme Football Throwdown` <:eft:1470870082514190369>"
    elseif gm == "hideandseek" then
        gm = "Hide and Seek`"
    elseif gm == "melonbomber" then
        gm = "Melon Bomber` <:mb:1474852077544148992>"
    elseif gm == "murder" then
        gm = "Murder` <:murder:1466221013867040841>"
    elseif gm == "prop_hunt" then
        gm = "Prop Hunt` <:ph:1466497808348483867>"
    elseif gm == "sandbox" then
        gm = "Sandbox` <:sandbox:1466180012557205632>"
    elseif gm == "stopitslender" then
        gm = "Stop it, Slender!` <:slender:1466180027350651032>"
    elseif gm == "terrortown" then
        gm = "Trouble in Terrorist Town` <:ttt:1466497752333680854>"
    elseif gm == "thehidden" then
        gm = "The Hidden` <:hdn:1466220005493444628>"
    elseif gm == "trashcompactor" then
        gm = "Trash Compactor` <:trash:1457489674560995482>"
    elseif gm == "youtoucheditlast" then
        gm = "You Touched It Last` <:ytil:1466497785854562478>"
    elseif gm == "zombiesurvival" then
        gm = "Zombie Survival` <:zs:1466220744383008820>"
    end
    local players = player.GetCount()
    local maxp = game.MaxPlayers()

    return
        "🟢 **Servidor GMod ONLINE**\n" ..
        "Mapa: `" .. map .. "`\n" ..
        "Modo: `" .. gm .. "\n" ..
        "Jugadores: **" .. players .. "/" .. maxp .. "**"
end

-- =========================
-- EVENTOS
-- =========================

-- Servidor inicia
hook.Add("Initialize", "Discord_ServerStart", function()
    timer.Simple(3, function()
        SendDiscord(BuildStatusMessage())
    end)
end)

-- Jugador entra
hook.Add("PlayerInitialSpawn", "Discord_PlayerJoin", function()
    timer.Simple(2, function()
        SendDiscord(BuildStatusMessage())
    end)
end)

-- Jugador sale
hook.Add("PlayerDisconnected", "Discord_PlayerLeave", function()
    timer.Simple(0, function()
        SendDiscord(BuildStatusMessage())
    end)
end)

-- Servidor se apaga
hook.Add("ShutDown", "Discord_ServerStop", function()
    SendDiscord(BuildStatusMessage(true))
end)
