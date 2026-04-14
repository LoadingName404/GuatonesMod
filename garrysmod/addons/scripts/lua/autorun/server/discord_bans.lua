if not SERVER then return end

-- =============================================
-- discord_bans.lua  (autorun/server/)
-- Registra en Discord todos los bans y unbans
-- hechos por admins a través de ULib/ULX.
-- Los bans por karma TTT van por
-- ttt_karma_progressive_ban.lua
-- =============================================

local RELAY_URL = "http://127.0.0.1:9001/webhook"

local function SendDiscord(payload)
    HTTP({
        url     = RELAY_URL,
        method  = "POST",
        body    = util.TableToJSON({ channel = "bans", payload = payload }),
        headers = { ["Content-Type"] = "application/json" },
        success = function(code) print("[Discord:bans] OK " .. code) end,
        failed  = function(err)  print("[Discord:bans] FAIL " .. err) end,
    })
end

local function MinutesToString(mins)
    mins = tonumber(mins) or 0
    if mins <= 0 then return "Permanente" end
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

-- ─── Ban via ULib ────────────────────────────────────────────────────────────
-- banData campos: name, admin, reason, time (timestamp inicio), unban (timestamp fin), steamID
hook.Add(ULib.HOOK_USER_BANNED, "Discord_AdminBan", function(steamid, banData)
    if not banData then return end

    local name    = banData.name  or "Desconocido"
    local admin   = banData.admin or "Consola"
    local reason  = banData.reason or "Sin razón"
    local steamid64 = util.SteamIDTo64(steamid) or "?"

    -- Calcular duración en minutos desde los timestamps
    local unbanTs = tonumber(banData.unban) or 0
    local startTs = tonumber(banData.time)  or os.time()
    local lengthMin = 0
    if unbanTs > 0 then
        lengthMin = math.floor((unbanTs - startTs) / 60)
    end
    local durStr   = MinutesToString(lengthMin)
    local unbanStr = unbanTs > 0 and os.date("%d/%m/%Y %H:%M", unbanTs) or "Nunca"

    -- Historial: cuántas veces ha sido baneado este steamid
    local totalBans = sql.QueryValue(
        "SELECT COUNT(*) FROM ulib_bans WHERE steamid = " .. sql.SQLStr(steamid64)
    ) or "?"

    SendDiscord({
        embeds = {{
            title  = "🔨 Ban de Admin — " .. name,
            color  = 0xE74C3C,
            fields = {
                { name = "Jugador",       value = "`" .. name .. "`",      inline = true  },
                { name = "SteamID",       value = "`" .. steamid .. "`",   inline = true  },
                { name = "Admin",         value = "`" .. admin .. "`",     inline = true  },
                { name = "Razón",         value = "`" .. reason .. "`",    inline = false },
                { name = "Duración",      value = "`" .. durStr .. "`",    inline = true  },
                { name = "Expira",        value = "`" .. unbanStr .. "`",  inline = true  },
                { name = "Total bans",    value = "`" .. tostring(totalBans) .. "x`", inline = true },
            },
            footer    = { text = "SteamID64: " .. steamid64 },
            timestamp = os.date("!%Y-%m-%dT%H:%M:%SZ"),
        }}
    })
end)

-- ─── Unban via ULib ──────────────────────────────────────────────────────────
hook.Add(ULib.HOOK_USER_UNBANNED, "Discord_AdminUnban", function(steamid, admin)
    local steamid64 = util.SteamIDTo64(steamid) or "?"
    local adminName
    if isstring(admin) then
        adminName = admin
    elseif IsValid(admin) then
        adminName = admin:Nick() .. " (" .. admin:SteamID() .. ")"
    else
        adminName = "Consola"
    end

    SendDiscord({
        embeds = {{
            title  = "✅ Unban — " .. steamid,
            color  = 0x2ECC71,
            fields = {
                { name = "SteamID",  value = "`" .. steamid .. "`",  inline = true },
                { name = "Por",      value = "`" .. adminName .. "`", inline = true },
            },
            footer    = { text = "SteamID64: " .. steamid64 },
            timestamp = os.date("!%Y-%m-%dT%H:%M:%SZ"),
        }}
    })
end)
