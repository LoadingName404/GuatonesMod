ACHIEVEMENT = {}
ACHIEVEMENT.Name = "Dragon Dildo"
ACHIEVEMENT.Description = "Has muerto por primera vez en Deathrun."
-- ACHIEVEMENT.Icon = "firstdeath.png"
ACHIEVEMENT.Min = 0
ACHIEVEMENT.Max = 1
ACHIEVEMENT.Gamemode = {"deathrun"}
ACHIEVEMENT.TTTDelay = false
ACHIEVEMENT.Reward = nil

ACHIEVEMENT.Initialize = function()

    hook.Add("PlayerDeath", "Ps2Ach_FirstDeath_" .. ACHIEVEMENT.Name, function(victim, weapon, killer)
        if not IsValid(victim) or not victim:IsPlayer() then return end

        victim:UpdateAchievement(
            Ps2Achievements:GetByName(ACHIEVEMENT.Name),
            1
        )
    end)

end
