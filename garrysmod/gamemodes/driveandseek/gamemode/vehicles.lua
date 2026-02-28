local ENTITY = FindMetaTable("Entity")

--[[-------------------------------------------------------------------------
-- Convenience Functions
---------------------------------------------------------------------------]]

function ENTITY:GetDriver()
	local owner = self:GetOwner()
	if IsValid(owner) and owner:IsPlayer() then return owner end
end

function ENTITY:IsSeekerCar()
	return IsValid(self:GetDriver()) and self:GetDriver():IsSeeker()
end

function ENTITY:IsDriverCar()
	return IsValid(self:GetDriver()) and self:GetDriver():IsDriver()
end

-- Retrieves the vehicle entity of the car; often the seat
function ENTITY:GetVehicleEntity()
	return self.GetSeatEntity and self:GetSeatEntity() or self
end

function ENTITY:GetCarEntity()
	return self.drs_CarEntity or self
end


--[[-------------------------------------------------------------------------
-- Vehicle-related Gamemode hooks
-- By default, these just prevent leaving and entering
-- But in the future, these may be used in making a out-of-vehicle mechanic where players could leave their cars for a limited time
---------------------------------------------------------------------------]]
if SERVER then
	function GM:CanExitVehicle(veh, ply)
		return false
	end

	function GM:CanPlayerEnterVehicle(ply, veh, role)
		local car = IsValid(veh.drs_CarEntity) and veh.drs_CarEntity or veh
		return car == ply:GetCar()
	end

	function GM:PlayerEnteredVehicle(ply, veh, role)
		local car = veh:GetCarEntity()
		if IsValid(car) and car.PlayerEnteredVehicle then car:PlayerEnteredVehicle(ply, veh, role) end
	end

	function GM:PlayerLeaveVehicle(ply, veh)
		local car = veh:GetCarEntity()
		if IsValid(car) and car.PlayerLeaveVehicle then car:PlayerLeaveVehicle(ply, veh) end
	end
end

--[[-------------------------------------------------------------------------
-- Car Spawning logic
-- This runs whenever players spawn, creating their cars
---------------------------------------------------------------------------]]
if SERVER then
	local firstperson_setting = GetConVar("drs_firstperson")

	-- Whenever a player spawns, create their car and put them inside it
	-- Also remove the old car if it exists
	function GM:PlayerSpawnCar(ply)
		if IsValid(ply:GetCar()) then
			if ply:InVehicle() then ply:ExitVehicle() end
			ply:GetCar():Remove()
		end
		local car = self:CreateCar(ply)
		ply:SetCar(car)
		if not car:HasSpace() then car:EnableAntiStuck() end

		local seat = IsValid(car.Seat) and car.Seat or car
		ply:EnterVehicle(seat)
		car:SetDriver(ply)
		car:SetOwner(ply)

		if firstperson_setting:GetInt() == 0 then
			seat:SetThirdPersonMode(true)
		end
		seat:SetCameraDistance(6)

		return car
	end

	-- Creates a new car for the player
	function GM:CreateCar(ply)
		local car = ents.Create(self.VehicleClass)
		car:SetOwner(ply)
		car:SetPos(ply:GetPos() + Vector(0,0,(car.HeightClearance or 30) + 10))
		car:SetCarTeam(ply:Team())
		car:Spawn()
		return car
	end
end


--[[-------------------------------------------------------------------------
-- Collision Handling, for tagging Drivers - The central gameplay mechanic
-- This is applied to any Lua-based vehicle when its team is set
---------------------------------------------------------------------------]]
if SERVER then
	-- This function overrides the car's PhysicsCollide function, to inject collision logic
	-- When two cars collides, this first runs the old collision function (to preserve old entity logic), and then
	-- checks the velocity in the collision - If this is high enough, the driver gets caught!!
	local function physcollide_override(self, data, phys)
		if self.drs_PhysicsCollide_Old then self:drs_PhysicsCollide_Old(data, phys) end

		-- If we hit a valid entity and this entity is a Driver's car
		if GAMEMODE.RoundState == ROUND_ONGOING and not self:IsEngineFrozen() and IsValid(data.HitEntity) and data.HitEntity:IsDriverCar() then
			local driver = data.HitEntity:GetDriver()
			if IsValid(driver) then
				timer.Simple(0.1, function()
					if IsValid(driver) then
						driver:SetSeeker()
					end
				end)
			end
		end
	end

	-- Set the car's team
	-- This will change the car's colors, as well as set the physics collide override if they are seeker
	-- The car will also be able to update itself accordingly, if it so desires
	function ENTITY:SetCarTeam(t)
		if self.Team == t then return end
		self.Team = t

		-- Add a Collision callback to the entity so that we can register catching
		if t == TEAM_SEEKERS then
			self.drs_PhysicsCollide_Old = self.PhysicsCollide or false
			self.PhysicsCollide = physcollide_override
			--self.drs_PhysicsCollide_CallbackID = self:AddCallback("PhysicsCollide", physcollide_override)
		elseif self.drs_PhysicsCollide_Old ~= nil then
			self.PhysicsCollide = self.drs_PhysicsCollide_Old or nil
			--self:RemoveCallback("PhysicsCollide", self.drs_PhysicsCollide_CallbackID)
			self.drs_PhysicsCollide_Old = nil
		end

		-- Allow the car to update itself if it wishes
		if self.SetCarChaseTeam and self:SetCarChaseTeam(t) then return end
		-- Or by default just set the color
		self:SetColor(team.GetColor(t))
	end
end


--[[-------------------------------------------------------------------------
-- Engine Freezing
-- This lets you disable controls over a car temporarily
---------------------------------------------------------------------------]]

if SERVER then
	util.AddNetworkString("drs_enginefreeze")

	-- Freezing the engine, making players unable to drive the vehicle
	function ENTITY:FreezeEngine(nonetwork)
		self.EngineFrozen = true
		if self.OnEngineFrozen then self:OnEngineFrozen() end

		if not nonetwork then
			local ply = self:GetDriver()
			if IsValid(ply) then
				net.Start("drs_enginefreeze")
					net.WriteEntity(self)
					net.WriteBool(true)
				net.Send(ply)
			end
		end
	end

	-- Unfreezing a frozen engine, allowing players to drive again
	function ENTITY:UnfreezeEngine()
		self.EngineFrozen = nil
		if self.OnEngineUnfrozen then self:OnEngineUnfrozen() end

		if not nonetwork then
			local ply = self:GetDriver()
			if IsValid(ply) then
				net.Start("drs_enginefreeze")
					net.WriteEntity(self)
					net.WriteBool(false)
				net.Send(ply)
			end
		end
	end
else
	net.Receive("drs_enginefreeze", function(len)
		local ent = net.ReadEntity()
		if IsValid(ent) then
			if net.ReadBool() then
				ent.EngineFrozen = true
				if ent.OnEngineFrozen then ent:OnEngineFrozen() end
			else
				ent.EngineFrozen = nil
				if ent.OnEngineUnfrozen then ent:OnEngineUnfrozen() end
			end
		end
	end)
end

function ENTITY:IsEngineFrozen()
	--local seat = self.Seat or self
	--return seat:IsVehicle() and seat:IsEngineStarted()
	return self.EngineFrozen
end