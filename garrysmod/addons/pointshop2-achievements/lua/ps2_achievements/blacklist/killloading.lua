ACHIEVEMENT = {}
ACHIEVEMENT.Name = "Nadie está a salvo."
ACHIEVEMENT.Description = "Elimina al dueño del servidor en cualquier modo de juego."
-- ACHIEVEMENT.Icon = "target.png"
ACHIEVEMENT.Min = 0
ACHIEVEMENT.Max = 1
ACHIEVEMENT.Gamemode = {} -- vacío = todos los modos
ACHIEVEMENT.TTTDelay = true
ACHIEVEMENT.Reward = nil

-- CONFIG
local TARGET_STEAMID = "STEAM_0:1:171341039" -- jugador a matar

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
