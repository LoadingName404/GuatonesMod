if not SERVER then return end

local RELAY_URL = "http://127.0.0.1:9001/webhook"

local function SendRoundEnd(data)
    HTTP({
        url     = RELAY_URL,
        method  = "POST",
        body    = util.TableToJSON({ channel = "ttt", type = "round_end", data = data }),
        headers = { ["Content-Type"] = "application/json" },
        success = function(code) print("[Discord:ttt] OK " .. code) end,
        failed  = function(err)  print("[Discord:ttt] FAIL " .. err) end,
    })
end

local roundEvents = {}
local roundStart  = 0
local roundNum    = 0
local roundActive = false

local function RoundSecs()
    return math.max(0, CurTime() - roundStart)
end

hook.Add("TTTBeginRound", "DiscordTTT_RoundStart", function()
    roundEvents = {}
    roundStart  = CurTime()
    roundNum    = roundNum + 1
    roundActive = true
end)

hook.Add("EntityTakeDamage", "DiscordTTT_Damage", function(victim, dmginfo)
    if not roundActive then return end
    if not IsValid(victim) or not victim:IsPlayer() then return end
    local attacker = dmginfo:GetAttacker()
    if not IsValid(attacker) or not attacker:IsPlayer() then return end
    if attacker == victim then return end
    local dmg = math.Round(dmginfo:GetDamage())
    if dmg <= 0 then return end

    table.insert(roundEvents, {
        evt = "dmg",
        t   = RoundSecs(),
        an  = attacker:Nick(),
        ar  = attacker:GetRole(),
        ars = attacker:GetRoleString(),
        vn  = victim:Nick(),
        vr  = victim:GetRole(),
        vrs = victim:GetRoleString(),
        dmg = dmg,
    })
end)

hook.Add("DoPlayerDeath", "DiscordTTT_Kill", function(victim, attacker, dmginfo)
    if not roundActive then return end
    if not IsValid(victim) or not victim:IsPlayer() then return end

    local entry = {
        t   = RoundSecs(),
        vn  = victim:Nick(),
        vr  = victim:GetRole(),
        vrs = victim:GetRoleString(),
    }

    if IsValid(attacker) and attacker:IsPlayer() then
        entry.evt = "kill"
        entry.an  = attacker:Nick()
        entry.ar  = attacker:GetRole()
        entry.ars = attacker:GetRoleString()
        local wep     = "desconocido"
        local fromWep = util.WeaponFromDamage(dmginfo)
        if IsValid(fromWep) then
            wep = fromWep:GetClass()
        elseif IsValid(dmginfo:GetInflictor()) and dmginfo:GetInflictor() ~= attacker then
            wep = dmginfo:GetInflictor():GetClass()
        end
        entry.wep = wep
    else
        entry.evt = "kill_world"
    end

    table.insert(roundEvents, entry)
end)

hook.Add("TTTEndRound", "DiscordTTT_RoundEnd", function(result)
    roundActive = false
    SendRoundEnd({ round_num = roundNum, result = result, events = roundEvents })
    roundEvents = {}
end)
