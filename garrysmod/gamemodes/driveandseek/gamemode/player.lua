local PLAYER = FindMetaTable("Player")

--[[-------------------------------------------------------------------------
-- Data Tables
---------------------------------------------------------------------------]]

hook.Add("OnEntityCreated", "drs_PlayerDataTables", function(ent)
	if ent:IsPlayer() then
		ent:InstallDataTable()
		ent:NetworkVar("Entity", 0, "Car")
	end
end)

--[[-------------------------------------------------------------------------
-- Player Models
---------------------------------------------------------------------------]]
if CLIENT then
	CreateConVar( "cl_playerskin", "1", { FCVAR_ARCHIVE, FCVAR_USERINFO, FCVAR_DONTRECORD }, "The skin to use, if the model has any" )
	CreateConVar( "cl_playerbodygroups", "1", { FCVAR_ARCHIVE, FCVAR_USERINFO, FCVAR_DONTRECORD }, "The bodygroups to use, if the model has any" )
end

if SERVER then
	local allow_custom_playermodels = GetConVar("drs_allow_custom_playermodels")
	local default_models = {
		"models/player/group01/female_01.mdl",
		"models/player/group01/female_02.mdl",
		"models/player/group01/female_03.mdl",
		"models/player/group01/female_04.mdl",
		"models/player/group01/female_05.mdl",
		"models/player/group01/female_06.mdl",
		"models/player/group01/male_01.mdl",
		"models/player/group01/male_02.mdl",
		"models/player/group01/male_03.mdl",
		"models/player/group01/male_04.mdl",
		"models/player/group01/male_05.mdl",
		"models/player/group01/male_06.mdl",
		"models/player/group01/male_07.mdl",
		"models/player/group01/male_08.mdl",
		"models/player/group01/male_09.mdl"
	}

	function PLAYER:UpdatePlayerModel()
		local mdl = allow_custom_playermodels:GetBool() and player_manager.TranslatePlayerModel(self:GetInfo("cl_playermodel")) or default_models[math.random(#default_models)]
		util.PrecacheModel(mdl)
		self:SetModel(mdl)
		--self:SetPlayerColor(Vector(self:GetInfo("cl_playercolor")))
	end
end

--[[-------------------------------------------------------------------------
-- Animations
---------------------------------------------------------------------------]]

hook.Add("CalcMainActivity", "drs_DriveAnimation", function(ply, vel)
	if ply:InVehicle() then
		return ACT_DRIVE_JEEP, ply:LookupSequence("drive_jeep")
	end
end)

hook.Add("UpdateAnimation", "drs_DriveAnimation", function(ply, vel, seqgroundspeed)
	if ply:InVehicle() then
		local car = ply:GetCar()
		if IsValid(car) and car.GetSteering then
			ply:SetPoseParameter("vehicle_steer", car:GetSteering())
			if CLIENT then ply:InvalidateBoneCache() end
			return true
		end
	end
end)


--[[-------------------------------------------------------------------------
-- Team/Gameplay Functions
---------------------------------------------------------------------------]]
local TEAM_SEEKERS = TEAM_SEEKERS
local TEAM_DRIVERS = TEAM_DRIVERS

function PLAYER:IsSeeker()
	return self:Team() == TEAM_SEEKERS
end

function PLAYER:IsDriver()
	return self:Team() == TEAM_DRIVERS
end

if SERVER then
	function PLAYER:SetSeeker(inflictor)
		if self:IsSeeker() then return end
		
		local col = team.GetColor(TEAM_SEEKERS)
		self:SetTeam(TEAM_SEEKERS)
		self:SetPlayerColor(Vector(col.r/255, col.g/255, col.b/255))
		if IsValid(self:GetCar()) then
			self:GetCar():SetCarTeam(TEAM_SEEKERS)
		end

		-- Call the related gamemode hook to check win conditions and run hooks that may be registered
		hook.Run("drs_OnDriverCaught", self, inflictor)
	end

	function PLAYER:SetDriver()
		local col = team.GetColor(TEAM_DRIVERS)
		self:SetTeam(TEAM_DRIVERS)
		self:SetPlayerColor(Vector(col.r/255, col.g/255, col.b/255))
		if IsValid(self:GetCar()) then
			self:GetCar():SetCarTeam(TEAM_DRIVERS)
		end
	end
end


--[[-------------------------------------------------------------------------
-- Respawn capability
---------------------------------------------------------------------------]]

-- Determine the rules of whether the player can respawn
-- Condition: Round state is either WAITING or HEADSTART, or you are a Seeker (any round state is then possible)
function PLAYER:CanRespawn()
	return GAMEMODE.RoundState < 2 or self:IsSeeker()
end

if SERVER then
	util.AddNetworkString("drs_respawn")
	net.Receive("drs_respawn", function(len, ply)
		if ply:CanRespawn() then ply:Spawn() end
	end)
else
	function GM:RequestRespawn()
		if not LocalPlayer():CanRespawn() then return end
		net.Start("drs_respawn")
		net.SendToServer()
	end
end

--[[-------------------------------------------------------------------------
-- Voice Chat
---------------------------------------------------------------------------]]

-- Mismo equipo: global. Equipo distinto: espacial. Fin de ronda: todos global.
function GM:PlayerCanHearPlayersVoice(listener, talker)
	if not IsValid(listener) or not IsValid(talker) then
		return false, false
	end

	-- Fin de ronda: todos se escuchan en global
	if GAMEMODE.RoundState == ROUND_POSTROUND then
		return true, false
	end

	if listener:Team() == talker:Team() then
		return true, false -- mismo equipo, global
	end

	return true, true -- equipo contrario, espacial
end