if CLIENT then return end

-- =========================
-- CONFIG
-- =========================

local ENABLED_GAMEMODES = {
    terrortown = true,
    murder = true,
    zombiesurvival = true,
}

local AFK_TIME = 180        -- tiempo AFK real
local ROUND_GRACE_TIME = 10 -- tiempo después de iniciar la ronda
local CHECK_INTERVAL = 1

-- =========================
-- INTERNAL
-- =========================

local afkData = {}
local roundStartTime = 0

local function IsGamemodeEnabled()
    return ENABLED_GAMEMODES[engine.ActiveGamemode()] == true
end

local function ResetPlayerAFK(ply)
    afkData[ply] = {
        pos = ply:GetPos(),
        lastMove = CurTime()
    }
end

-- Detectar movimiento
hook.Add("Think", "AFK_Killer_MovementCheck", function()
    if not IsGamemodeEnabled() then return end
    if roundStartTime == 0 then return end
    if CurTime() < roundStartTime + ROUND_GRACE_TIME then return end

    for _, ply in ipairs(player.GetAll()) do
        if not IsValid(ply) or not ply:Alive() then continue end

        local data = afkData[ply]
        if not data then
            ResetPlayerAFK(ply)
            continue
        end

        if ply:GetPos():DistToSqr(data.pos) > 4 then
            data.pos = ply:GetPos()
            data.lastMove = CurTime()
        end
    end
end)

-- Inicio de ronda
hook.Add("TTTBeginRound", "AFK_Killer_RoundStart", function()
    if not IsGamemodeEnabled() then return end

    roundStartTime = CurTime()
    afkData = {}

    for _, ply in ipairs(player.GetAll()) do
        if IsValid(ply) and ply:Alive() then
            ResetPlayerAFK(ply)
        end
    end

    timer.Create("AFK_Killer_Check", CHECK_INTERVAL, 0, function()
        if not IsGamemodeEnabled() then return end
        if CurTime() < roundStartTime + ROUND_GRACE_TIME then return end

        for _, ply in ipairs(player.GetAll()) do
            if not IsValid(ply) or not ply:Alive() then continue end

            local data = afkData[ply]
            if not data then continue end

            if CurTime() - data.lastMove >= AFK_TIME then
                ply:Kill()
                afkData[ply] = nil
            end
        end
    end)
end)

-- Fin de ronda
hook.Add("TTTEndRound", "AFK_Killer_EndRound", function()
    timer.Remove("AFK_Killer_Check")
    afkData = {}
    roundStartTime = 0
end)

hook.Add("PlayerDisconnected", "AFK_Killer_Disconnect", function(ply)
    afkData[ply] = nil
end)

hook.Add("ShutDown", "AFK_Killer_Shutdown", function()
    hook.Remove("Think", "AFK_Killer_MovementCheck")
    timer.Remove("AFK_Killer_Check")
    afkData = {}
end)
