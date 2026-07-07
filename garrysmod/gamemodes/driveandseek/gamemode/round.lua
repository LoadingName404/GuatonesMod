
--[[-------------------------------------------------------------------------
-- Synchronization
---------------------------------------------------------------------------]]
util.AddNetworkString("drs_roundstate")
util.AddNetworkString("drs_win")
function GM:SetRoundState(state, time, nonetwork)
	self.RoundState = state
	self.RoundStateTime = time and CurTime() + time
	
	if not nonetwork then
		net.Start("drs_roundstate")
			net.WriteUInt(state, 2)
			if state ~= ROUND_WAITING then
				net.WriteFloat(self.RoundStateTime)
			end
		net.Broadcast()
	end

	hook.Run("drs_RoundStateChanged", state)
end

-- When clients connect, they'll send this request to the server to retrieve the round state
net.Receive("drs_roundstate", function(len, ply)
	net.Start("drs_roundstate")
		net.WriteUInt(GAMEMODE.RoundState, 2)
		if GAMEMODE.RoundState ~= ROUND_WAITING then
			net.WriteFloat(GAMEMODE.RoundStateTime)
		end
	net.Send(ply)
end)


--[[-------------------------------------------------------------------------
-- Round End Conditions
---------------------------------------------------------------------------]]

util.AddNetworkString("drs_caught")
util.AddNetworkString("drs_laststanding")

-- Function is called whenever a driver is turned into a seeker
-- This also includes stuff like suicide and map- or death-related catches
-- 'seeker' is nil when the driver was turned into a seeker by unrelated reasons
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

-- Whenever a player disconnects, we also must check the round conditions
-- We also check to run LastDriverStanding if the leaving player was a Driver and there is only 1 other left
function GM:PlayerDisconnected(ply)
	if IsValid(ply:GetCar()) then ply:GetCar():Remove() end
	if self.RoundState == ROUND_POSTROUND then return end
	
	local t = ply:Team()
	local num = team.NumPlayers(t)
	if (t == TEAM_SEEKERS or t == TEAM_DRIVERS) and num <= 1 then
		self:EndRound(t == TEAM_SEEKERS and WIN_SEEKERSABANDON or WIN_DRIVERSABANDON)
	elseif (self.RoundState == ROUND_ONGOING or self.RoundState == ROUND_HEADSTART) and num == 2 and t == TEAM_DRIVERS then
		local plys = team.GetPlayers(TEAM_DRIVERS)
		hook.Run("drs_LastDriverStanding", plys[1] == ply and plys[2] or plys[1]) -- The other player still on the team
	end
end

-- Whenever a player changes team, we run this
hook.Add("PlayerChangedTeam", "drs_LastDriverStanding", function(ply, old_team, new_team)
	if (GAMEMODE.RoundState == ROUND_ONGOING or GAMEMODE.RoundState == ROUND_HEADSTART) and old_team == TEAM_DRIVERS and team.NumPlayers(TEAM_DRIVERS) == 2 then
		local plys = team.GetPlayers(TEAM_DRIVERS)
		hook.Run("drs_LastDriverStanding", plys[1] == ply and plys[2] or plys[1]) -- The other player still on the team
	end
end)

-- Last Driver Standing hook
function GM:drs_LastDriverStanding(driver)
	net.Start("drs_laststanding")
		net.WriteEntity(driver)
	net.Broadcast()
end

-- This hook is run whenever the round has ended, passing the reason for the end
-- You can iterate players on teams here to declare winners or hand out points
-- Used to trigger win-messages, but this is a placeholder for potential better effects
--[[local reasontexts = {
	[WIN_TIMESUP] = "Time's up! Drivers win!",
	[WIN_SEEKERSABANDON] = "The Seekers left! Drivers win!",
	[WIN_DRIVERSCAUGHT] = "All Drivers have been caught! Seekers win!",
	[WIN_DRIVERSABANDON] = "All Drivers left! Seekers win!",
}]]
function GM:drs_OnRoundEnded(reason)
	--PrintMessage(HUD_PRINTTALK, reason == nil and "Round terminated." or reasontexts[reason])
	local t = (reason == WIN_DRIVERSCAUGHT or reason == WIN_DRIVERSABANDON) and TEAM_SEEKERS or (reason == WIN_TIMESUP or reason == WIN_SEEKERSABANDON) and TEAM_DRIVERS
	if t then
		for k,v in pairs(team.GetPlayers(t)) do
			v:EmitSound("driveandseek/achievement_earned.wav")
		end
	end

	net.Start("drs_win")
		net.WriteUInt(reason, 2)
	net.Broadcast()
end

-- Round limit -> MapVote integration
-- Every time a round ends (regardless of the reason), count it, and once
-- drs_maxrounds is reached, start a MapVote (mapvote addon) and reset the counter.
-- Set drs_maxrounds to 0 to disable.
local maxrounds = CreateConVar("drs_maxrounds", "8", FCVAR_ARCHIVE, "Number of rounds to play before starting a MapVote (0 to disable)")
local roundsplayed = 0
hook.Add("drs_OnRoundEnded", "drs_MapVoteRoundLimit", function()
	local limit = maxrounds:GetInt()
	if limit <= 0 then return end

	roundsplayed = roundsplayed + 1
	if roundsplayed < limit then return end

	roundsplayed = 0
	if PMapVote and PMapVote.Start then
		PMapVote.Start()
	end
end)



--[[-------------------------------------------------------------------------
-- Round Starting and Ending
---------------------------------------------------------------------------]]
local timelimit = GetConVar("drs_timelimit")
local headstarttime = GetConVar("drs_headstart_time")
local postroundtime = GetConVar("drs_postround_time")

-- A function that ends the round
-- Reason can be WIN_TIMESUP, WIN_DRIVERSCAUGHT, WIN_SEEKERSABANDON, or WIN_DRIVERSABANDON
-- The reason is networked, which can be used to trigger client-side effects
function GM:EndRound(reason)
	local time = postroundtime:GetInt()
	self:SetRoundState(ROUND_POSTROUND, time)
	hook.Run("drs_OnRoundEnded", reason)

	timer.Create("drs_RoundTimer", time, 1, function() GAMEMODE:RestartRound() end)
end

-- Function that restarts the round
-- It cleans up the map, then picks a weighted random player to become the first seeker
-- All players are then respawned and the headstart begins
function GM:internal_RestartRound()
	-- Temporarily set the round state to -1 so that state-based spawn logic does not apply
	self.RoundState = -1

	local players = player.GetAll()
	if #players <= 1 then
		PrintMessage(HUD_PRINTTALK, "Not enough players to begin the round. Awaiting players to join...")
		self:SetRoundState(ROUND_WAITING)
		for k,v in pairs(players) do
			v:SetDriver()
			v:Spawn() -- Allow players to drive around while waiting
		end
		return
	end

	-- Pick a weighted random player to become the first Seeker
	local total = 0
	for k,v in pairs(players) do
		if not v.SeekerChance then v.SeekerChance = 2 end
		total = total + v.SeekerChance
	end

	local ran = math.random(total)
	local cur = 0
	local chosen = nil
	for k,v in pairs(players) do
		cur = cur + v.SeekerChance

		if cur >= ran and chosen == nil then
			chosen = v
			v.SeekerChance = 1
			v:SetSeeker()
		else
			v:SetDriver()
		end

		v:Spawn() -- Don't double-spawn the player that triggered this round restart by them joining
	end

	-- Set the round time limit
	local roundtime = timelimit:GetInt()
	local headstart = headstarttime:GetInt()

	self:SetRoundState(ROUND_HEADSTART, headstart)
	for k,v in pairs(team.GetPlayers(TEAM_SEEKERS)) do
		local car = v:GetCar()
		if IsValid(car) and not car:IsEngineFrozen() then car:FreezeEngine() end
	end
	
	timer.Create("drs_RoundTimer", headstart, 1, function()
		for k,v in pairs(team.GetPlayers(TEAM_SEEKERS)) do
			local car = v:GetCar()
			if IsValid(car) then
				if car:IsEngineFrozen() then car:UnfreezeEngine() end
				if not car:GetEngineOn() then car:SetEngineOn(true) end
			end
		end

		GAMEMODE:SetRoundState(ROUND_ONGOING, roundtime)
		timer.Create("drs_RoundTimer", roundtime, 1, function() GAMEMODE:EndRound(WIN_TIMESUP) end)
	end)
end

function GM:RestartRound()
	-- Run game.CleanUpMap but where the RestartRound function is the CALLBACk;
	-- This bypasses the entity limit when the map is cleaning up, preventing errors on maps with many entities that are only there during initialization
	game.CleanUpMap(false, nil, function() self:internal_RestartRound() end)
end



--[[-------------------------------------------------------------------------
-- New Players joining & spawning logic
---------------------------------------------------------------------------]]

function GM:PlayerInitialSpawn(ply, transition)
	if transition then return end
	if self.RoundState == ROUND_WAITING and player.GetCount() >= 2 then
		self:RestartRound()
		return
	end

	-- If the player joins during Headstart, they'll be Driver
	-- If the player joins mid-round, they'll be Seeker
	if self.RoundState == ROUND_HEADSTART then
		ply:SetDriver()
	else
		ply:SetSeeker()
	end
end

-- Every time players spawn, they'll have their car created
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

-- Removing the player's old car before spawning
-- This essentially ensures players who are in the vehicle upon respawning do not fall out of the world
hook.Add("PlayerSelectSpawn", "drs_RemoveCarBeforeSpawning", function(ply, transition)
	if not transition and IsValid(ply:GetCar()) then

		-- MAKE SURE TO EXIT THE VEHICLE FIRST!
		-- This is what prevents players from falling out of the world when spawning while they are still in the (previous life's) car!!
		if ply:InVehicle() then ply:ExitVehicle() end

		-- Remove the car
		ply:GetCar():Remove()
	end
end)

-- Whether spawnpoints are suitable
-- We don't check based on the bounds of the vehicle, instead we 
local spawnpointmin = Vector(-16, -16, 0)
local spawnpointmax = Vector(16, 16, 64)
GM.ClearedSpawnpoints = {}
function GM:IsSpawnpointSuitable(ply, spawnpoint, makesuitable)
	if ply:Team() == TEAM_SPECTATOR then return true end

	-- Check the spawnpoint if it hasn't already been cleared before
	local idx = spawnpoint:MapCreationID()
	if idx ~= -1 and self.ClearedSpawnpoints[idx] == nil then
		local ent = scripted_ents.GetStored(self.VehicleClass)
		if ent and ent.t.SpawnClearanceMins and ent.t.SpawnClearanceMaxs then

			-- Perform a trace to see if there is space for our car's desired Clearance
			local pos = spawnpoint:GetPos() + Vector(0,0,ent.t.HeightClearance or 0)
			local tr = util.TraceHull({
				start = pos,
				endpos = pos,
				mins = ent.t.SpawnClearanceMins,
				maxs = ent.t.SpawnClearanceMaxs,
				mask = MASK_NPCWORLDSTATIC,
			})

			-- Mark this spawnpoint as valid/invalid depending on the result
			self.ClearedSpawnpoints[idx] = not tr.Hit
		else

			-- If we don't have any clearance, it's just always valid (we'll still check for players below)
			self.ClearedSpawnpoints[idx] = true
		end
	end

	-- Any spawnpoint checked to not be valid we cannot spawn at, even if makesuitable is true
	if self.ClearedSpawnpoints[idx] == false then return false end
	if makesuitable then return true end -- If we make suitable, then this is valid. We don't need to kill players, our anti-stuck nocollide handles that

	-- Check if any other living player has spawned at this position; then it is not valid
	local pos = spawnpoint:GetPos()
	for k,v in pairs(ents.FindInBox(pos + spawnpointmin, pos + spawnpointmax)) do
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
	ply:SetSeeker(attacker) -- The attacker is responsible for turning them seeker
end

function GM:PlayerSilentDeath(ply)
	if self.RoundState ~= ROUND_ONGOING then return end
	ply:SetSeeker() -- They are turned Seeker without any inflictor
end