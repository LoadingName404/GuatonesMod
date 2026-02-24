ACHIEVEMENT = {}
ACHIEVEMENT.Name = "No hay nada que temer."
ACHIEVEMENT.Description = "Mata a Pale Knight."
-- ACHIEVEMENT.Icon = "target.png"
ACHIEVEMENT.Min = 0
ACHIEVEMENT.Max = 1
ACHIEVEMENT.Gamemode = {} -- vacío = todos los modos
ACHIEVEMENT.TTTDelay = true
ACHIEVEMENT.Reward = { items = {"The Hollow Knight"} }

-- CONFIG
local TARGET_STEAMID = "STEAM_0:1:866444283" -- jugador a matar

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