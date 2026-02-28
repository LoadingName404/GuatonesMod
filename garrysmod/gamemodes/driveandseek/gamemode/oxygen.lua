local oxygen_setting = GetConVar("drs_underwater_time")

-- Handle oxygen; We only care about this if the round is not ROUND_WAITING. In waiting state, players are free to explore without oxygen meter
if SERVER then
	local damage_delay = 1
	local damage = DamageInfo()
	damage:SetDamage(20)
	damage:SetDamageType(DMG_DROWN)
	
	function GM:PlayerPostThink(ply)
		--if self.RoundState == ROUND_WAITING then return end
		if ply:Alive() and ply:WaterLevel() == 3 then
			local CT = CurTime()
			if not ply.UnderwaterDamageTime then
				local time = oxygen_setting:GetFloat()
				if time < 0 then return end
				ply.UnderwaterDamageTime = CT + time + damage_delay
			end

			if CT > ply.UnderwaterDamageTime then
				damage:SetInflictor(Entity(0))
				damage:SetAttacker(Entity(0))
				ply:TakeDamageInfo(damage)
				ply.UnderwaterDamageTime = CT + damage_delay
			end
		elseif ply.UnderwaterDamageTime then
			ply.UnderwaterDamageTime = nil
		end
	end
else
	function GM:PlayerPostThink(ply)
		--if self.RoundState == ROUND_WAITING then return end
		if ply:Alive() and ply:WaterLevel() == 3 then
			local CT = CurTime()
			if not ply.UnderwaterDeathTime then
				ply.UnderwaterDeathTime = oxygen_setting:GetFloat()
				ply.UnderwaterStartTime = CT
			end
		elseif ply.UnderwaterDeathTime then
			ply.UnderwaterDeathTime = nil
			ply.UnderwaterStartTime = nil
		end
	end

	-- cl_hud.lua handles drawing the bar
	-- Since the way that HUD is coded allows us to fetch the spectated player, if we ever decide to network this properly,
	-- it can easily work with spectated players
end