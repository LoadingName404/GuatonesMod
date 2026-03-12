if not SERVER then return end

AFK_WARN_TIME = 300 -- 5 minutos antes
AFK_TIME = 600      -- 10 minutos total

AFK_TABLE = AFK_TABLE or {}
AFK_TABLE.NextAFK = AFK_TABLE.NextAFK or {}
AFK_TABLE.Warning = AFK_TABLE.Warning or {}

hook.Add("PlayerInitialSpawn", "AFK_Init", function(ply)
	AFK_TABLE.NextAFK[ply] = CurTime() + AFK_TIME
	AFK_TABLE.Warning[ply] = false
end)

timer.Create("AFK_Check_Timer", 5, 0, function()
	for _, ply in ipairs(player.GetAll()) do
		local afkTime = AFK_TABLE.NextAFK[ply]

		if not afkTime then
			AFK_TABLE.NextAFK[ply] = CurTime() + AFK_TIME
			AFK_TABLE.Warning[ply] = false
			continue
		end

		-- Aviso
		if not AFK_TABLE.Warning[ply] and CurTime() >= afkTime - AFK_WARN_TIME then
			ply:ChatPrint("AVISO: Estas AFK!")
			ply:ChatPrint("Seras expulsado en 5 minutos si no te mueves.")
			AFK_TABLE.Warning[ply] = true
		end

		-- Kick
		if CurTime() >= afkTime then
			ply:Kick("Expulsado por estar AFK 10 minutos.")
		end
	end
end)

hook.Add("KeyPress", "AFK_Reset", function(ply)
	AFK_TABLE.NextAFK[ply] = CurTime() + AFK_TIME

	if AFK_TABLE.Warning[ply] then
		AFK_TABLE.Warning[ply] = false
		ply:ChatPrint("Ya no estas AFK.")
	end
end)

hook.Add("PlayerDisconnected", "AFK_Clean", function(ply)
	AFK_TABLE.NextAFK[ply] = nil
	AFK_TABLE.Warning[ply] = nil
end)