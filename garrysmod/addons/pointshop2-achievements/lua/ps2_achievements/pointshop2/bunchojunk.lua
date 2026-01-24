ACHIEVEMENT = {}
ACHIEVEMENT.Name = "Montón de Chatarra"
ACHIEVEMENT.Description = "Reúne cinco objetos en tu inventario"
ACHIEVEMENT.Icon = "bunchojunk.png" -- The icon that appears in the menu.
ACHIEVEMENT.Min = 0 -- At what stage do you start? Normal starting position is 0.
ACHIEVEMENT.Max = 5 -- At what stage do you earn the achievement? Set to 1 for instant achieve on action completion.
ACHIEVEMENT.Gamemode = {} -- If empty, will register on all gamemodes.
ACHIEVEMENT.TTTDelay = false -- If true, disables achievement broadcasting to other players until round end.
ACHIEVEMENT.Reward = nil -- nil for no reward, otherwise define table as: { items = {}, points = 0, premiumPoints = 0 } 

-- Initialize only runs serverside, if it has passed the above Gamemode checks.
ACHIEVEMENT.Initialize = function()

	hook.Add("PS2_PurchasedItem", "Ps2Ach." .. ACHIEVEMENT.Name, function( ply )
		ply:UpdateAchievement(Ps2Achievements:GetByName(ACHIEVEMENT.Name), 1)
	end)
	
end