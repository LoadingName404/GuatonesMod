if not SERVER then return end
if engine.ActiveGamemode() ~= "terrortown" then return end

-- =============================================
-- discord_ttt_logs.lua  (autorun/server/)
-- =============================================

local RELAY_URL = "http://127.0.0.1:9001/webhook"

local function SendDiscord(payload)
    HTTP({
        url    = RELAY_URL,
        method = "POST",
        body   = util.TableToJSON({
            channel    = "ttt",
            payload    = payload,
            persistent = false
        }),
        headers = { ["Content-Type"] = "application/json" },
        success = function(code) print("[Discord:ttt] OK " .. code) end,
        failed  = function(err)  print("[Discord:ttt] FAIL " .. err) end
    })
end

local roundLogs   = {}
local roundStart  = 0
local roundNum    = 0
local roundActive = false

-- Se llama dentro de hooks, cuando el gamemode ya cargó
local function RoleLabel(ply)
    local role = ply:GetRole()
    local emoji =
        (role == ROLE_TRAITOR)   and "🔴" or
        (role == ROLE_DETECTIVE) and "🔵" or
        (role == ROLE_INNOCENT)  and "🟢" or "⚪"
    return emoji .. " " .. ply:GetRoleString()
end

local function RoundTime()
    local t = math.max(0, CurTime() - roundStart)
    return string.format("%02d:%05.2f", math.floor(t / 60), t % 60)
end

-- Inicio de ronda
hook.Add("TTTBeginRound", "DiscordTTT_RoundStart", function()
    roundLogs   = {}
    roundStart  = CurTime()
    roundNum    = roundNum + 1
    roundActive = true
    table.insert(roundLogs, "**Ronda #" .. roundNum .. " iniciada**")
end)

-- Daño (ROUND_ACTIVE = 3, no usar la constante porque puede no existir al registrar el hook)
hook.Add("EntityTakeDamage", "DiscordTTT_Damage", function(victim, dmginfo)
    if not roundActive then return end
    if not IsValid(victim) or not victim:IsPlayer() then return end

    local attacker = dmginfo:GetAttacker()
    if not IsValid(attacker) or not attacker:IsPlayer() then return end
    if attacker == victim then return end

    local dmg = math.Round(dmginfo:GetDamage())
    if dmg <= 0 then return end

    table.insert(roundLogs,
        "`" .. RoundTime() .. "` DMG: **" .. attacker:Nick() ..
        "** [" .. RoleLabel(attacker) .. "] → **" ..
        victim:Nick() .. "** [" .. RoleLabel(victim) ..
        "] por **" .. dmg .. "** dmg"
    )
end)

-- Kill
hook.Add("DoPlayerDeath", "DiscordTTT_Kill", function(victim, attacker, dmginfo)
    if not roundActive then return end
    if not IsValid(victim) or not victim:IsPlayer() then return end

    local line
    if IsValid(attacker) and attacker:IsPlayer() then
        local wep = "desconocido"
        local fromWep = util.WeaponFromDamage(dmginfo)
        if IsValid(fromWep) then
            wep = fromWep:GetClass()
        elseif IsValid(dmginfo:GetInflictor()) and dmginfo:GetInflictor() ~= attacker then
            wep = dmginfo:GetInflictor():GetClass()
        end

        line =
            "`" .. RoundTime() .. "` ☠️ KILL: **" .. attacker:Nick() ..
            "** [" .. RoleLabel(attacker) .. "] eliminó a **" ..
            victim:Nick() .. "** [" .. RoleLabel(victim) ..
            "] con `" .. wep .. "`"
    else
        line =
            "`" .. RoundTime() .. "` ☠️ KILL: **" .. victim:Nick() ..
            "** [" .. RoleLabel(victim) .. "] murió (mundo/trampa)"
    end

    table.insert(roundLogs, line)
end)

-- Fin de ronda
hook.Add("TTTEndRound", "DiscordTTT_RoundEnd", function(result)
    roundActive = false

    -- Comparar con números directamente (las constantes pueden no estar al registrar)
    -- ROUND_INNOCENT=1, ROUND_TRAITOR=2, ROUND_JESTER=3, ROUND_NONE=0
    local resultMap = {
        [0] = "⬛ Sin resultado",
        [1] = "🟢 Ganan los Inocentes",
        [2] = "🔴 Ganan los Traidores",
        [3] = "🟡 Gana el Jester",
    }
    local resultStr = resultMap[result] or ("Resultado: " .. tostring(result))
    table.insert(roundLogs, "**Ronda terminada — " .. resultStr .. "**")

    local lines  = table.concat(roundLogs, "\n")
    local MAX    = 1900
    local chunks = {}
    while #lines > MAX do
        local cut = string.match(lines:sub(1, MAX), "^(.+)\n") or lines:sub(1, MAX)
        table.insert(chunks, cut)
        lines = lines:sub(#cut + 2)
    end
    if #lines > 0 then table.insert(chunks, lines) end

    for i, chunk in ipairs(chunks) do
        local prefix = (i > 1) and "*(continuacion)*\n" or ""
        timer.Simple((i - 1) * 0.5, function()
            SendDiscord({ content = prefix .. chunk })
        end)
    end

    roundLogs = {}
end)