if not SERVER then return end

local RELAY_URL = "http://127.0.0.1:9001/webhook"

local function Send(type, data)
    HTTP({
        url     = RELAY_URL,
        method  = "POST",
        body    = util.TableToJSON({ channel = "bans", type = type, data = data }),
        headers = { ["Content-Type"] = "application/json" },
        success = function(code) print("[Discord:bans] OK " .. code) end,
        failed  = function(err)  print("[Discord:bans] FAIL " .. err) end,
    })
end

hook.Add(ULib.HOOK_USER_BANNED, "Discord_AdminBan", function(steamid, banData)
    if not banData then return end
    local reason = banData.reason or "Sin razón"

    -- Los bans por karma los maneja ttt_karma_progressive_ban.lua con su propio embed
    if string.find(reason, "Karma bajo", 1, true) or
       string.find(reason, "evitar ban por karma", 1, true) then
        return
    end

    Send("admin_ban", {
        name     = banData.name  or "Desconocido",
        steamid  = steamid,
        admin    = banData.admin or "Consola",
        reason   = reason,
        unban_ts = tonumber(banData.unban) or 0,
        start_ts = tonumber(banData.time)  or os.time(),
    })
end)

hook.Add(ULib.HOOK_USER_UNBANNED, "Discord_AdminUnban", function(steamid, admin)
    local adminName
    if isstring(admin) then
        adminName = admin
    elseif IsValid(admin) then
        adminName = admin:Nick() .. " (" .. admin:SteamID() .. ")"
    else
        adminName = "Consola"
    end
    Send("admin_unban", {
        steamid    = steamid,
        admin_name = adminName,
    })
end)
