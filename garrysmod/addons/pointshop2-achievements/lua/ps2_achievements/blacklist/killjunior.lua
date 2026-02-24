ACHIEVEMENT = {}
ACHIEVEMENT.Name = "Se acabo la fiesta."
ACHIEVEMENT.Description = "Mata a Junior."
-- ACHIEVEMENT.Icon = "target.png"
ACHIEVEMENT.Min = 0
ACHIEVEMENT.Max = 1
ACHIEVEMENT.Gamemode = {} -- vacío = todos los modos
ACHIEVEMENT.TTTDelay = true
ACHIEVEMENT.Reward = { items = {"Deathstroke"} }

-- CONFIG
local TARGET_STEAMID = "STEAM_0:1:123636406" -- jugador a matar

ACHIEVEMENT.Initialize = function()

    hook.Add("PlayerDeath", "Ps2Ach_KillSpecific_" .. ACHIEVEMENT.Name, function(victim, weapon, killer)
        if not IsValid(victim) or not IsValid(killer) then return end
        if not killer:IsPlayer() then return end
        if victim == killer then return end

        if victim:SteamID() == TARGET_STEAMID then
            killer:UpdateAchievement(
                Ps2Achievements:GetByName(ACHIEVEMENT.Name),
                1
            )
        end
    end)

end