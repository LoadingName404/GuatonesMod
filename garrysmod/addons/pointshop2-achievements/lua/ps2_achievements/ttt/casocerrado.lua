ACHIEVEMENT = {}
ACHIEVEMENT.Name = "Caso Cerrado"
ACHIEVEMENT.Description = "Mata al último traidor siendo detective."
--ACHIEVEMENT.Icon = "lasttraitor.png" -- opcional
ACHIEVEMENT.Min = 0
ACHIEVEMENT.Max = 1
ACHIEVEMENT.Gamemode = {"terrortown"}
ACHIEVEMENT.TTTDelay = false
ACHIEVEMENT.Reward = { points = { points = 75, premiumPoints = 0 } }

-- Solo serverside
ACHIEVEMENT.Initialize = function()

	hook.Add("PlayerDeath", "Ps2Ach." .. ACHIEVEMENT.Name, function(victim, weapon, killer)

		if not IsValid(killer) or not killer:IsPlayer() then return end
		if killer == victim then return end

		-- El killer debe ser detective
		if killer:GetRole() ~= ROLE_DETECTIVE then return end

		-- La víctima debe ser traidor
		if victim:GetRole() ~= ROLE_TRAITOR then return end

		-- Contar traidores vivos (antes de que el muerto salga del conteo)
		local aliveTraitors = 0
		for _, ply in ipairs(player.GetAll()) do
			if ply:IsActiveTraitor() then
				aliveTraitors = aliveTraitors + 1
			end
		end

		-- Si solo quedaba ese traidor
		if aliveTraitors == 1 then
			killer:UpdateAchievement(
				Ps2Achievements:GetByName(ACHIEVEMENT.Name),
				1
			)
		end

	end)

end
