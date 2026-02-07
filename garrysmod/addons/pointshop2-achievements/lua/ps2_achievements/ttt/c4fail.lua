ACHIEVEMENT = {}
ACHIEVEMENT.Name = "Daltonico"
ACHIEVEMENT.Description = "Corta el cable equivocado de un C4."
-- ACHIEVEMENT.Icon = "c4_badwire.png"
ACHIEVEMENT.Min = 0
ACHIEVEMENT.Max = 1
ACHIEVEMENT.Gamemode = {"terrortown"}
ACHIEVEMENT.TTTDelay = false
ACHIEVEMENT.Reward = nil

ACHIEVEMENT.Initialize = function()

    hook.Add("TTTC4Disarm", "Ps2Ach_C4WrongWire", function(bomb, result, ply)
        if result then return end
        if not IsValid(ply) or not ply:IsPlayer() then return end

        ply:UpdateAchievement(
            Ps2Achievements:GetByName(ACHIEVEMENT.Name),
            1
        )
    end)

end
