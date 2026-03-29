--[[-------------------------------------------------------------------------
-- Synchronization
---------------------------------------------------------------------------]]
util.AddNetworkString("drs_roundstate")
util.AddNetworkString("drs_win")

GM.MapVote_RoundLimit = 5
GM.MapVote_CurrentRounds = 0
GM.MapVote_Started = false

GM.RoundRestarting = false

function GM:SetRoundState(state, time, nonetwork)
	self.RoundState = state
	self.RoundStateTime = (time ~= nil) and (CurTime() + time) or 0
	
	if not nonetwork then
		net.Start("drs_roundstate")
		net.WriteUInt(state, 2)
		net.WriteFloat(self.RoundStateTime or 0)
		net.Broadcast()
	end

	hook.Run("drs_RoundStateChanged", state)
end

net.Receive("drs_roundstate", function(len, ply)
	net.Start("drs_roundstate")
		net.WriteUInt(GAMEMODE.RoundState, 2)
		net.WriteFloat(GAMEMODE.RoundStateTime or 0)
	net.Send(ply)
end)

--[[-------------------------------------------------------------------------
-- Round End Conditions
---------------------------------------------------------------------------]]
util.AddNetworkString("drs_caught")
util.AddNetworkString("drs_laststanding")

function GM:drs_OnDriverCaught(driver, seeker)
	if self.RoundState ~= ROUND_ONGOING then return end

	net.Start("drs_caught")
		net.WriteEntity(driver)
		net.WriteEntity(seeker or Entity(0))
	net.Broadcast()

	if team.NumPlayers(TEAM_DRIVERS) == 0 then
		self:EndRound(WIN_DRIVERSCAUGHT)
	end
end

function GM:PlayerDisconnected(ply)
	if IsValid(ply:GetCar()) then ply:GetCar():Remove() end
	if self.RoundState == ROUND_POSTROUND then return end
	
	local t = ply:Team()
	local num = team.NumPlayers(t)

	if (t == TEAM_SEEKERS or t == TEAM_DRIVERS) and num <= 1 then
		self:EndRound(t == TEAM_SEEKERS and WIN_SEEKERSABANDON or WIN_DRIVERSABANDON)
	elseif (self.RoundState == ROUND_ONGOING or self.RoundState == ROUND_HEADSTART) and num == 2 and t == TEAM_DRIVERS then
		local plys = team.GetPlayers(TEAM_DRIVERS)
		hook.Run("drs_LastDriverStanding", plys[1] == ply and plys[2] or plys[1])
	end
end

hook.Add("PlayerChangedTeam", "drs_LastDriverStanding", function(ply, old_team, new_team)
	if (GAMEMODE.RoundState == ROUND_ONGOING or GAMEMODE.RoundState == ROUND_HEADSTART)
	and old_team == TEAM_DRIVERS
	and team.NumPlayers(TEAM_DRIVERS) == 2 then

		local plys = team.GetPlayers(TEAM_DRIVERS)
		hook.Run("drs_LastDriverStanding", plys[1] == ply and plys[2] or plys[1])
	end
end)

function GM:drs_LastDriverStanding(driver)
	net.Start("drs_laststanding")
		net.WriteEntity(driver)
	net.Broadcast()
end

function GM:drs_OnRoundEnded(reason)

	-- 🔥 BLOQUE DURO
	if self.MapVote_Started then return end

	-- Contador de rondas
	self.MapVote_CurrentRounds = (self.MapVote_CurrentRounds or 0) + 1

	print("[DRS] Ronda:", self.MapVote_CurrentRounds, "/", self.MapVote_RoundLimit)

	if self.MapVote_CurrentRounds >= self.MapVote_RoundLimit then
		self:StartMapVote()
		return
	end

	local t = (reason == WIN_DRIVERSCAUGHT or reason == WIN_DRIVERSABANDON)
		and TEAM_SEEKERS
		or (reason == WIN_TIMESUP or reason == WIN_SEEKERSABANDON)
		and TEAM_DRIVERS

	if t then
		for _, v in pairs(team.GetPlayers(t)) do
			v:EmitSound("driveandseek/achievement_earned.wav")
		end
	end

	net.Start("drs_win")
		net.WriteUInt(reason, 2)
	net.Broadcast()
end

--[[-------------------------------------------------------------------------
-- Round Starting and Ending
---------------------------------------------------------------------------]]
local timelimit = GetConVar("drs_timelimit")
local headstarttime = GetConVar("drs_headstart_time")
local postroundtime = GetConVar("drs_postround_time")

function GM:EndRound(reason)
	if self.RoundState == ROUND_POSTROUND then return end

	timer.Remove("drs_PostRoundTimer")
	timer.Remove("drs_HeadstartTimer")
	timer.Remove("drs_MainRoundTimer")

	local time = postroundtime:GetInt()
	self:SetRoundState(ROUND_POSTROUND, time)

	hook.Run("drs_OnRoundEnded", reason)

	timer.Create("drs_PostRoundTimer", time, 1, function()
		if not GAMEMODE or GAMEMODE.MapVote_Started then return end
		GAMEMODE:RestartRound()
	end)
end

function GM:internal_RestartRound()
	if self.MapVote_Started then return end

	local players = player.GetAll()

	if #players <= 1 then
		PrintMessage(HUD_PRINTTALK, "Not enough players to begin the round.")
		self:SetRoundState(ROUND_WAITING, 0)

		for _, v in pairs(players) do
			v:SetDriver()
			v:Spawn()
		end

		self.RoundRestarting = false
		return
	end

	local total = 0
	for _, v in pairs(players) do
		if not v.SeekerChance then v.SeekerChance = 2 end
		total = total + v.SeekerChance
	end

	local ran = math.random(total)
	local cur = 0
	local chosen = nil

	for _, v in pairs(players) do
		cur = cur + v.SeekerChance

		if cur >= ran and not chosen then
			chosen = v
			v.SeekerChance = 1
			v:SetSeeker()
		else
			v:SetDriver()
		end

		v:Spawn()
	end

	local roundtime = timelimit:GetInt()
	local headstart = headstarttime:GetInt()

	self:SetRoundState(ROUND_HEADSTART, headstart)

	for _, v in pairs(team.GetPlayers(TEAM_SEEKERS)) do
		local car = v:GetCar()
		if IsValid(car) and not car:IsEngineFrozen() then
			car:FreezeEngine()
		end
	end
	
	timer.Create("drs_HeadstartTimer", headstart, 1, function()
		if not GAMEMODE or GAMEMODE.MapVote_Started then return end

		for _, v in pairs(team.GetPlayers(TEAM_SEEKERS)) do
			local car = v:GetCar()
			if IsValid(car) then
				if car:IsEngineFrozen() then car:UnfreezeEngine() end
				if not car:GetEngineOn() then car:SetEngineOn(true) end
			end
		end

		GAMEMODE:SetRoundState(ROUND_ONGOING, roundtime)

		timer.Create("drs_MainRoundTimer", roundtime, 1, function()
			GAMEMODE:EndRound(WIN_TIMESUP)
		end)
	end)

	self.RoundRestarting = false
end

function GM:RestartRound()

	-- 🔥 BLOQUE TOTAL
	if self.MapVote_Started then return end

	if self.RoundRestarting then return end
	self.RoundRestarting = true

	-- 🔥 PROTECCIÓN REAL
	if game.CleanUpMapRunning and game.CleanUpMapRunning() then
		print("[DRS] CleanUpMap ya está corriendo, cancelando RestartRound")
		self.RoundRestarting = false
		return
	end

	game.CleanUpMap(false, nil, function()
		if not GAMEMODE then return end
		GAMEMODE:internal_RestartRound()
	end)
end

--[[-------------------------------------------------------------------------
-- New Players joining & spawning logic
---------------------------------------------------------------------------]]

function GM:PlayerInitialSpawn(ply, transition)
	if self.MapVote_Started then
		ply:SetDriver()
		return
	end
	
	if transition then return end

	if self.RoundState == ROUND_WAITING
	and player.GetCount() >= 2
	and not self.RoundRestarting then
		self:RestartRound()
		return
	end

	if self.RoundState == ROUND_HEADSTART then
		ply:SetDriver()
	else
		ply:SetSeeker()
	end
end

function GM:PlayerSpawn(ply, transition)
	if transition then return end

	local mdl = ply:GetModel()

	if not mdl or mdl == "" or mdl == "models/error.mdl" or mdl == "models/player.mdl" or not util.IsValidModel(mdl) then
    
    	ply:UpdatePlayerModel()
	end
	
	local car = self:PlayerSpawnCar(ply)

	if ply:IsSeeker() and self.RoundState == ROUND_HEADSTART then
		car:FreezeEngine()
	else
		timer.Simple(1, function()
			if IsValid(car) and not car:IsEngineFrozen() then
				car:SetEngineOn(true)
			end
		end)
	end
end

hook.Add("PlayerSelectSpawn", "drs_RemoveCarBeforeSpawning", function(ply, transition)
	if not transition and IsValid(ply:GetCar()) then
		if ply:InVehicle() then ply:ExitVehicle() end
		ply:GetCar():Remove()
	end
end)

--[[-------------------------------------------------------------------------
-- Spawnpoint System (IMPORTANTE - NO ELIMINADO)
---------------------------------------------------------------------------]]

local spawnpointmin = Vector(-16, -16, 0)
local spawnpointmax = Vector(16, 16, 64)
GM.ClearedSpawnpoints = {}

function GM:IsSpawnpointSuitable(ply, spawnpoint, makesuitable)
	if ply:Team() == TEAM_SPECTATOR then return true end

	local idx = spawnpoint:MapCreationID()
	if idx ~= -1 and self.ClearedSpawnpoints[idx] == nil then
		local ent = scripted_ents.GetStored(self.VehicleClass)
		if ent and ent.t.SpawnClearanceMins and ent.t.SpawnClearanceMaxs then
			local pos = spawnpoint:GetPos() + Vector(0,0,ent.t.HeightClearance or 0)

			local tr = util.TraceHull({
				start = pos,
				endpos = pos,
				mins = ent.t.SpawnClearanceMins,
				maxs = ent.t.SpawnClearanceMaxs,
				mask = MASK_NPCWORLDSTATIC,
			})

			self.ClearedSpawnpoints[idx] = not tr.Hit
		else
			self.ClearedSpawnpoints[idx] = true
		end
	end

	if self.ClearedSpawnpoints[idx] == false then return false end
	if makesuitable then return true end

	local pos = spawnpoint:GetPos()
	for _, v in pairs(ents.FindInBox(pos + spawnpointmin, pos + spawnpointmax)) do
		if IsValid(v) and v ~= ply and v:GetClass() == "player" and v:Alive() then
			return false
		end
	end

	return true
end

--[[-------------------------------------------------------------------------
-- Player Death Handling
---------------------------------------------------------------------------]]

function GM:PlayerDeath(ply, inflictor, attacker)
	if self.RoundState ~= ROUND_ONGOING then return end
	ply:SetSeeker(attacker)
end

function GM:PlayerSilentDeath(ply)
	if self.RoundState ~= ROUND_ONGOING then return end
	ply:SetSeeker()
end

--[[-------------------------------------------------------------------------
-- MapVOTE
---------------------------------------------------------------------------]]

function GM:StartMapVote()
	if self.MapVote_Started then return end
	self.MapVote_Started = true

	print("[DRS] Iniciando MapVote...")

	-- 🔥 MATAR TODO antes de que algo llame RestartRound
	timer.Remove("drs_PostRoundTimer")
	timer.Remove("drs_HeadstartTimer")
	timer.Remove("drs_MainRoundTimer")

	-- 🔥 bloquear restart
	self.RoundRestarting = true

	self:SetRoundState(ROUND_WAITING, 0)
	self.MapVote_CurrentRounds = 0

	if PMapVote and PMapVote.Start then
		PMapVote.Start()
	end
end