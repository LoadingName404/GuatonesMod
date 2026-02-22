--Stop, it Slender! by NECROSSIN
--Originally made to mess around with some friends

-- ============================================================
-- NOTA: El contenido de obj_player_extend.lua fue fusionado
-- directamente aqui para evitar include(), que es interceptado
-- por GLib (bundleado dentro de LibK/Pointshop2) y falla
-- silenciosamente en el contexto del gamemode.
-- obj_player_extend.lua puede quedarse en disco igual porque
-- sigue siendo enviado al cliente via AddCSLuaFile en init.lua.
-- ============================================================

-- -- Player meta --
local meta = FindMetaTable( "Player" )
if (!meta) then return end

function meta:IsSlenderman()
	return self:Team() == TEAM_SLENDER
end

function meta:IsSlenderVisible()
	local wep = IsValid(self:GetActiveWeapon()) and self:GetActiveWeapon():GetClass() == "slenderman" and self:GetActiveWeapon()
	if wep and wep.GetInvisMode then
		return !wep:GetInvisMode()
	end	
	return false
end

function meta:AddPage()
	self:SetPages( self:GetPages() + 1 )
end

function meta:SetPages( am )
	self:SetDTInt( 0, am )
end

function meta:GetPages()
	return self:GetDTInt( 0 )
end

function meta:SetupBattery()
	self:SetDTInt( 1, BATTERY_LIMIT )
end

function meta:BreakBattery( am )
	self:SetDTInt( 1, math.Clamp( self:GetDTInt(1) - am, 0,BATTERY_LIMIT * 2 ))
end

function meta:BatteryDead()
	return self:GetDTInt(1) <= 0
end

function meta:GetMaxPages()
	if SERVER then
		return game.GetWorld():GetDTInt( 0 )
	end
	if CLIENT then
		return Entity(0):GetDTInt( 0 )
	end
end

function meta:UseRTV()
	if CLIENT then return end
	if GAMEMODE.RTV_Players[self:SteamID()] then return end
	GAMEMODE.RTV_Players[self:SteamID()] = true
	if VOTING then return end
	if TOCHANGE then return end
	RTV_NUM = RTV_NUM + 1
	local desired = math.Round(#player.GetAll()*0.6)
	for k,v in pairs(player.GetAll()) do
		v:ChatPrint("Player "..self:Nick().." wants to rock the vote ("..RTV_NUM.."/"..desired.."). Type !rtv to participate.")
	end
	if RTV_NUM >= desired then
		for k,v in pairs(player.GetAll()) do
			v:ChatPrint("Rock the vote has started!")
		end
		GAMEMODE:StartVoting( VOTING_TIME )
	end
end

if SERVER then

util.AddNetworkString( "UpdateMaps" )

function meta:UpdateMaps()
	if !UPDATE_MAP_LIST then return end
	if self.GotUpdatedMaps then return end
	self.GotUpdatedMaps = true
	net.Start( "UpdateMaps" )
		net.WriteTable( GAMEMODE.Maps )
	net.Send( self )
end

end

-- -- Entity meta --
local meta = FindMetaTable( "Entity" )
if (!meta) then return end

function meta:ResetBones()
	for i=0, self:GetBoneCount() - 1 do
		self:ManipulateBoneScale(i, Vector(1, 1, 1))
		self:ManipulateBoneAngles(i, Angle(0, 0, 0))
		self:ManipulateBonePosition(i, vector_origin)
	end
end

--Useful fix by Deco Da Man to prevent physics from breaking (using the version from zs)
function meta:CollisionRulesChanged()
	if not self.m_OldCollisionGroup then self.m_OldCollisionGroup = self:GetCollisionGroup() end
	self:SetCollisionGroup(self.m_OldCollisionGroup == COLLISION_GROUP_DEBRIS and COLLISION_GROUP_WORLD or COLLISION_GROUP_DEBRIS)
	self:SetCollisionGroup(self.m_OldCollisionGroup)
	self.m_OldCollisionGroup = nil
end

-- ============================================================
-- FIN de obj_player_extend.lua fusionado - comienza shared.lua
-- ============================================================

--humens is on purpose
TEAM_HUMENS = 3
TEAM_SLENDER = 4

GM.Name 		= "Stop it Slender"
GM.Author 		= "NECROSSIN"
GM.Version		= "03/12/2016"
GM.Email 		= ""
GM.Website 		= ""

team.SetUp(TEAM_HUMENS, "Humens", Color(0,121,250,192))
team.SetUp(TEAM_SLENDER, "Slenderman", Color(218,11,11,192))

function GM:GetGameDescription()
	return self.Name
end

--Supported maps in workshop version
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
		if ent1:IsSlenderman() and !ent1:IsSlenderVisible() and ent2:Team() == TEAM_HUMENS or ent2:IsSlenderman() and !ent2:IsSlenderVisible() and ent1:Team() == TEAM_HUMENS then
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
	if ( ply:Crouching() ) then
		fStepTime = fStepTime + 50
	end
	return fStepTime
end