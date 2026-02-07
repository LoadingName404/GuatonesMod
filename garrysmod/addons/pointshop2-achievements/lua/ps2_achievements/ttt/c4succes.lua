ACHIEVEMENT = {}
ACHIEVEMENT.Name = "Ingeniero Improvisado"
ACHIEVEMENT.Description = "Desactiva un C4 cortando el cable correcto."
-- ACHIEVEMENT.Icon = "c4_goodwire.png"
ACHIEVEMENT.Min = 0
ACHIEVEMENT.Max = 1
ACHIEVEMENT.Gamemode = {"terrortown"}
ACHIEVEMENT.TTTDelay = false
ACHIEVEMENT.Reward = nil

ACHIEVEMENT.Initialize = function()

    hook.Add("TTTC4Disarm", "Ps2Ach_C4CorrectWire", function(bomb, result, ply)
        if not result then return end
        if not IsValid(ply) or not ply:IsPlayer() then return end

        ply:UpdateAchievement(
            Ps2Achievements:GetByName(ACHIEVEMENT.Name),
            1
        )
    end)

end
