-- AFK Kicker by Salamafet ulx map ttt_minecraft_b5 terrortown
-- modified by Luiggi33

--------------------------------------------------
AFK_WARN_TIME = 300

AFK_TIME = 600 
--------------------------------------------------

AFK_TABLE = AFK_TABLE or {}
AFK_TABLE.NextAFK = AFK_TABLE.NextAFK or {}
AFK_TABLE.Warning = AFK_TABLE.Warning or {}

hook.Add("PlayerInitialSpawn", "MakeAFKVar", function(ply)
	AFK_TABLE.NextAFK[ply] = CurTime() + AFK_TIME
end)

timer.Create("AFK_Check_Timer", 5, 0, function()
	for _, ply in ipairs(player.GetAll()) do
		local afktime = AFK_TABLE.NextAFK[ply]
		if (!afktime) then
			afktime = CurTime() + AFK_TIME
			AFK_TABLE.NextAFK[ply] = afktime
		end

		if (CurTime() >= afktime - AFK_WARN_TIME and !AFK_TABLE.Warning[ply]) then
			ply:ChatPrint("AVISO: Estas AFK!")
			ply:ChatPrint("Vas a ser expulsado en 5 minutos si no te mueves.")
			AFK_TABLE.Warning[ply] = true
		elseif (CurTime() >= afktime) and (ply.Warning) then
			ply:Kick("\nExpulsado por estar AFK 10 minutos.")
		end
	end
end)

hook.Add("KeyPress", "AFK_PlayerMoved", function(ply, key)
	AFK_TABLE.NextAFK[ply] = CurTime() + AFK_TIME
	if AFK_TABLE.Warning[ply] then
		AFK_TABLE.Warning[ply] = false
		ply:ChatPrint("No estas mas AFK.")
	end
end)

hook.Add("PlayerDisconnected", "AFK_CleanTable", function(ply)
	AFK_TABLE.NextAFK[ply] = nil
	AFK_TABLE.Warning[ply] = nil
end)