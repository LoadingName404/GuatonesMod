print("Loaded pointshop support...")

local hasPointshop = false
local hasPointshop2 = false
local hadRedactedHub = false

if PS then
	hasPointshop = true 
end
if RS then
	hasRedactedHub = true 
end
if Pointshop2 then
	hasPointshop2 = true
end

local defaultFlags = FCVAR_SERVER_CAN_EXECUTE + FCVAR_REPLICATED + FCVAR_NOTIFY + FCVAR_ARCHIVE

local PointshopFinishReward = CreateConVar("deathrun_pointshop_finish_reward", 10, defaultFlags, "¿Cuántos puntos recibe el jugador por completar el mapa?" )
local PointshopKillReward = CreateConVar("deathrun_pointshop_kill_reward", 5, defaultFlags, "¿Cuántos puntos recibe el jugador por eliminar a otro jugador?" )
local PointshopWinReward = CreateConVar("deathrun_pointshop_win_reward", 3, defaultFlags, "¿Cuántos puntos recibe el jugador cuando su equipo gana?" )
local PointshopRewardMessage = CreateConVar("deathrun_pointshop_notify", 1, defaultFlags, "Habilitar mensajes de chat o notificaciones cuando se reciben recompensas - No funciona con PS2.")

if SERVER then

	function DR:RewardPlayer( ply, amt, reason )
		amt = amt or 0
		if hasPointshop then
			ply:PS_GivePoints( amt )
			if PointshopRewardMessage:GetBool() then
				ply:PS_Notify("Has recibido "..tostring( amt ).." puntos por "..(reason or "jugar").."!")
			end
		end
		if hasRedactedHub then
			local storemoney = RS:GetStoreMoney() or 0
			if amt <= storemoney then
				ply:AddMoney( amt )
				RS:SubStoreMoney( amt )
				if PointshopRewardMessage:GetBool() then
					ply:DeathrunChatPrint("Has recibido "..tostring( amt ).." puntos por "..(reason or "jugar").."!")
				end
			else
				if PointshopRewardMessage:GetBool() then
					ply:DeathrunChatPrint("Lamentablemente, la tienda no tiene suficientes puntos para recompensarte.")
				end
			end			
		end
		if hasPointshop2 then
			--if PointshopRewardMessage:GetBool() then
			ply:PS2_AddStandardPoints( amt, "Has recibido "..tostring( amt ).." puntos por "..(reason or "jugar").."!", true)
		end
	end


	hook.Add("DeathrunPlayerFinishMap", "PointshopRewards", function( ply, zname, z, place )
		DR:RewardPlayer( ply, PointshopFinishReward:GetInt(), "al completar el mapa")
	end)

	hook.Add("PlayerDeath", "PointshopRewards", function( ply, inflictor, attacker )
		if attacker:IsPlayer() then
			if ply:Team() ~= attacker:Team() then
				DR:RewardPlayer( attacker, PointshopKillReward:GetInt(), "al eliminar "..ply:Nick())
			end
		end
	end)

	hook.Add("DeathrunRoundWin", "PointshopRewards", function( winner )
		for k,v in ipairs( player.GetAllPlaying() ) do
			if v:Team() == winner then
				DR:RewardPlayer( v, PointshopWinReward:GetInt(), "por ganar la ronda")
			end
		end
	end)
end