--STEAM_1:1:397420944
ACHIEVEMENT = {}
ACHIEVEMENT.Name = "?????"
ACHIEVEMENT.Description = "Difícil que entre algún día al servidor, pero para estar atentos ahí queda el logro. :)"
ACHIEVEMENT.Min = 0
ACHIEVEMENT.Max = 1
ACHIEVEMENT.Gamemode = {}
ACHIEVEMENT.TTTDelay = false
ACHIEVEMENT.Reward = nil

ACHIEVEMENT.Initialize = function()
			
	hook.Add("PlayerSpawn", "Ps2Ach." .. ACHIEVEMENT.Name, function( ply )
		if ply:SteamID() == "STEAM_1:1:397420944" then 
		
			timer.Simple(10, function() -- So we can be satisfied :(
				for k, v in pairs(player.GetAll()) do
					v:UpdateAchievement(Ps2Achievements:GetByName(ACHIEVEMENT.Name), 1)
				end
			end)
		end
	end)
end