//Stop, it Slender! by NECROSSIN
//Originally made to mess around with some friends

//Proxy + Enhanced Distortion + Admin Commands mod by ZET0R
//Also originally made to mess around with some friends, surprise them :P

include("obj_player_extend.lua")
-- No localized indexes in the base file to be manually indexed

-- Could not derive this file; everything had to be copied.
-- Along with cl_init it seemingly caused the game to freeze on death        <--   Not good
-- Don't worry, init.lua as well as most of the entities HAS to be derived for the mod to work,
-- it still won't function without the original mode ;)

TEAM_HUMENS = 3
TEAM_SLENDER = 4
TEAM_PROXY = 5

GM.Name 		= "Stop it Slender [PRX-E]"
GM.Author 		= "NECROSSIN"
GM.Version		= "20/04/2014"
GM.Email 		= ""
GM.Website 		= "http://mrgreengaming.com"

team.SetUp(TEAM_HUMENS, "Humens", Color(0,121,250,192))
team.SetUp(TEAM_SLENDER, "Slenderman", Color(218,11,11,192))
team.SetUp(TEAM_PROXY, "Proxy", Color(30,115,250,192))

function GM:GetGameDescription()
	if GetConVar("slender_surprisemode"):GetInt() == 1 then
		return "Stop it Slender"
	else
		return self.Name
	end
end

//Supported maps in workshop version
GM.Maps = {
	[1] = {map = "slender_forest", votes = 0},
	[2] = {map = "ttt_slender_v2", votes = 0},
	[3] = {map = "zs_clav_segments_v2", votes = 0},
	[4] = {map = "zs_last_mansion_v3", votes = 0},
	[5] = {map = "slender_outland_v3", votes = 0},
	[6] = {map = "slender_janitor_fixed", votes = 0},
	[7] = {map = "slender_infirmary", votes = 0},
	[8] = {map = "de_school", votes = 0},
}

function TrueVisible(posa, posb, owner)
	local filt = owner or player.GetAll()
	return not util.TraceLine({start = posa, endpos = posb,mask = MASK_SHOT, filter = filt}).Hit
end

function GM:ShouldCollide( ent1, ent2 )
	if ent1:IsPlayer() and ent2:IsPlayer() then
		if (ent1:IsSlenderman() and !ent1:IsSlenderVisible() and (ent2:Team() == TEAM_HUMENS or ent2:Team() == TEAM_PROXY)) or (ent2:IsSlenderman() and !ent2:IsSlenderVisible() and (ent1:Team() == TEAM_HUMENS or ent2:Team() == TEAM_PROXY)) then
			return false
		end
	end
	if ent1:IsPlayer() and ent1:IsSlenderman() and (ent2:GetClass() == "prop_physics" or ent2:GetClass() == "prop_door_rotating") or
		ent2:IsPlayer() and ent2:IsSlenderman() and (ent1:GetClass() == "prop_physics" or ent1:GetClass() == "prop_door_rotating") then
		return false
	end
	return true
end

function GM:Move( pl, mv )		
	local wep = IsValid(pl:GetActiveWeapon()) and pl:GetActiveWeapon()
	if wep and wep.Move then
		wep:Move(mv)
	end
end

hook.Add("CalcMainActivity","Slenderman_Animations",function(pl,vel)
	if pl:IsSlenderman() then
		local iSeq, iIdeal = pl:LookupSequence ( "reference" )
		
		local fVel = vel:Length2D()
		
		local wep = IsValid(pl:GetActiveWeapon()) and pl:GetActiveWeapon()
		
		if wep and wep.IsVisible and wep:IsVisible() and fVel > 1 then
			iSeq = pl:LookupSequence ( "walk_all_moderate" )
		end
		
		return iIdeal, iSeq
	end	
end)

hook.Add("UpdateAnimation","Slenderman_UpdateAnimations",function(pl, velocity, maxseqgroundspeed)
	
	if pl:IsSlenderman() then
		if velocity:Length2D() < 1 then
			pl:SetCycle(0)
		else
			pl:SetPlaybackRate(0.7)
		end
		return true
	end

end)

hook.Add("PlayerFootstep","Slenderman_Footsteps", function( pl, pos, foot, sound, volume, rf ) 
	if pl:IsSlenderman() then
		 return true
	end
end)

function GM:PlayerStepSoundTime( ply, iType, bWalking )
	
	local fStepTime = 350
	local fMaxSpeed = ply:GetMaxSpeed()
	
	if ( iType == STEPSOUNDTIME_NORMAL || iType == STEPSOUNDTIME_WATER_FOOT ) then
		
		if ( fMaxSpeed <= 130 ) then 
			fStepTime = 370
		elseif ( fMaxSpeed <= 300 ) then 
			fStepTime = 350
		else 
			fStepTime = 250 
		end
	
	elseif ( iType == STEPSOUNDTIME_ON_LADDER ) then
	
		fStepTime = 450 
	
	elseif ( iType == STEPSOUNDTIME_WATER_KNEE ) then
	
		fStepTime = 600 
	
	end
	
	-- Step slower if crouching
	if ( ply:Crouching() ) then
		fStepTime = fStepTime + 50
	end
	
	return fStepTime
	
end

function GM:KeyPress(ply, key)

	-- FOV Enhanced Distort bug Quickfix
	if IsValid(ply) and ply:Team() == TEAM_HUMENS and key == IN_RELOAD then
		if ply:GetFOV() <= 50 then
			ply:SetFOV(0, 0.1)
		end
	end

end

function GM:GrabEarAnimation( ply )
	-- Removed the animation
end