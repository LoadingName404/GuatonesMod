ACHIEVEMENT = {}
ACHIEVEMENT.Name = "Exterminador de Inocentes"
ACHIEVEMENT.Description = "Acaba con 50 vidas inocentes siendo Traidor."
--ACHIEVEMENT.Icon = "50innocent.png"
ACHIEVEMENT.Min = 0
ACHIEVEMENT.Max = 50
ACHIEVEMENT.Gamemode = {"terrortown"}
ACHIEVEMENT.TTTDelay = true
ACHIEVEMENT.Reward = { points = { points = 50, premiumPoints = 0 } }

ACHIEVEMENT.Initialize = function()
			
	hook.Add("PlayerDeath", "Ps2Ach." .. ACHIEVEMENT.Name, function(victim, weapon, killer)
		if victim != killer and killer:IsPlayer()
		and killer:IsActiveTraitor()
		and victim:GetRole() == ROLE_INNOCENT then
			killer:UpdateAchievement(
				Ps2Achievements:GetByName(ACHIEVEMENT.Name),
				1
			)
		end
	end)
		
end
