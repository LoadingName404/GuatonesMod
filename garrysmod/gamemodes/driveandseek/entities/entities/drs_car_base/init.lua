AddCSLuaFile("cl_init.lua")
AddCSLuaFile("shared.lua")
AddCSLuaFile("controls.lua")
AddCSLuaFile("cl_camera.lua")
--AddCSLuaFile("cl_sounds.lua")

include("shared.lua")
include("controls.lua")
include("sv_driving.lua")
include("sv_simulation.lua")
include("sv_physics.lua")


function ENT:Initialize()
	self:SetModel(self.Model)
	self:PhysicsInit(SOLID_VPHYSICS)
	self:SetSolid(SOLID_VPHYSICS)
	self:SetMoveType(MOVETYPE_VPHYSICS)
	--self:SetNotSolid(true)

	local phys = self:GetPhysicsObject()
	phys:SetMass(self.Mass)
	phys:SetInertia(self.Inertia)

	-- Create the seat
	self:CreateSeat()

	-- Create the wheels
	self:CreateWheels()

	-- Create the headlights from the start, if we have any
	if self:GetEngineOn() and self:GetHeadlightOn() then self:CreateHeadlights() end

	--phys:EnableGravity(false)
	--for k,v in pairs(self.Wheels) do v:GetPhysicsObject():EnableGravity(false) end

	self.AerialTime = CurTime() -- Just in case the car spawns in the air

	-- Start the main driving animation, if the car has specified a specific one
	if self.DriveSequence then
		self:ResetSequence(self:LookupSequence(self.DriveSequence))
	end
end

--[[---------------------------------------------------------------------------
-- Attachments
-- Entities which are removed, positioned, and rotated along with this entity
-- This can include wheels, seats, and more
-----------------------------------------------------------------------------]]

function ENT:RegisterAttachment(ent, localpos, localang)
	if not self.AttachedEnts then self.AttachedEnts = {} end
	table.insert(self.AttachedEnts, ent)
	ent.drs_Attachment_LocalPos = localpos
	ent.drs_Attachment_LocalAng = localang
end

function ENT:GetAttachments()
	return self.AttachedEnts
end

function ENT:OnRemove()
	if self.AttachedEnts then
		for k,v in pairs(self.AttachedEnts) do
			if IsValid(v) then v:Remove() end
		end
	end
end

-- Sets the position/angle of the car, along with every attached entity, if they are not parented
function ENT:SetPosAngLinked(pos, ang)
	if pos then self:SetPos(pos) end
	if ang then self:SetAngles(ang) end
	self:ResetAttachmentPos()

	self:Wake()
end

function ENT:ResetAttachmentPos()
	if self.AttachedEnts then
		local pos, ang = self:GetPos(), self:GetAngles()
		for k,v in pairs(self.AttachedEnts) do
			if IsValid(v) and v.drs_Attachment_LocalPos and v.drs_Attachment_LocalAng then
				local pos2, ang2 = LocalToWorld(v.drs_Attachment_LocalPos, v.drs_Attachment_LocalAng, pos, ang)
				v:SetPos(pos2)
				v:SetAngles(ang2)
			end
		end
	end
end

function ENT:ResetCar()
	local old_ang

	local missing_wheels = false
	for k,v in pairs(self.WheelPos) do
		if not IsValid(self.Wheels[k]) then missing_wheels = true break end
	end

	local ang = self:GetAngles()
	ang.p = 0
	ang.r = 0

	if missing_wheels then
		self.PoweredWheels = {}
		self:SetPosAngLinked(nil, Angle(0,0,0))
		timer.Simple(0.05, function()
			if IsValid(self) then
				for k,v in pairs(self.WheelPos) do
					local wheel = self.Wheels[k]
					if not IsValid(wheel) then
						wheel = self:CreateWheel(v)
						self.Wheels[k] = wheel
						wheel:Activate()
					end
					if wheel:IsPowered() then table.insert(self.PoweredWheels, wheel) end
				end

				self:SetPosAngLinked(self:GetPos() + Vector(0,0,self.HeightClearance), ang)
				self:Wake()
			end
		end)
		return
	end

	self:SetPosAngLinked(self:GetPos() + Vector(0,0,self.HeightClearance), ang)
	self:Wake()
end



--[[---------------------------------------------------------------------------
-- Car Component Construction
-----------------------------------------------------------------------------]]

-- Creating the seat
function ENT:CreateSeat()
	local seat = ents.Create("prop_vehicle_prisoner_pod")
	seat:SetModel("models/nova/airboat_seat.mdl")
	seat:SetPos(self:LocalToWorld(self.SeatPos))
	seat:SetAngles(self:LocalToWorldAngles(self.SeatAngles))

	seat:SetParent(self)
	seat:SetOwner(self)
	seat:SetMoveType(MOVETYPE_NONE)
	seat:SetNotSolid(true)

	seat:DrawShadow(false)
	seat:SetNoDraw(true)

	seat:SetKeyValue("vehiclescript", "scripts/vehicles/prisoner_pod.txt")
	seat:SetKeyValue("limitview", 0)

	seat:Spawn()
	seat:Activate()
	seat:PhysicsDestroy()

	self.Seat = seat
	seat.drs_CarEntity = self
	self:RegisterAttachment(seat)
end

function ENT:GetSeatEntity() return self.Seat end

function ENT:CreateWheel(data)
	local pos = data.Pos
	local ang = data.Mirror and self.WheelAngles + Angle(0,0,180) or self.WheelAngles

	local wheel = ents.Create("drs_wheel")
	wheel:SetModel(data.Model or self.WheelModel)
	wheel:SetPos(self:LocalToWorld(pos))
	wheel:SetAngles(ang)
	wheel:SetPowered(data.Powered)

	wheel:SetRadius(self.WheelRadius)
	wheel:SetMass(self.WheelMass)
	wheel:SetInertia(self.WheelInertia)
	wheel:SetWheelMaterial(self.WheelMaterial or "jeeptire")

	wheel:SetOwner(self)
	wheel:Spawn()
	wheel:Activate()
	wheel.Car = self
	
	self:RegisterAttachment(wheel, pos, ang)
	if wheel:IsPowered() then table.insert(self.PoweredWheels, wheel) end

	-- Nocollide with the body
	constraint.NoCollide(self, wheel, 0, 0)

	-- Add suspension!
	local ropelength = data.Mirror and 20 or -20
	constraint.Rope(self, wheel, 0, 0, pos + Vector(ropelength*0.5, ropelength, 0), vector_origin, math.sqrt((ropelength*0.5)^2 + ropelength^2), 0, 0, 0, "cable/cable2", true)
	constraint.Rope(self, wheel, 0, 0, pos + Vector(-ropelength*0.5, ropelength, 0), vector_origin, math.sqrt((ropelength*0.5)^2 + ropelength^2), 0, 0, 0, "cable/cable2", true)
	constraint.Elastic(self, wheel, 0, 0, pos, vector_origin, self.SuspensionConstant, self.SuspensionDamping, self.SuspensionRelDamping, "cable/cable2", 0, false)

	-- Tie to the steering or angle of the car
	local ballsock_parent = data.Steering and self.SteerJoint or self
	constraint.AdvBallsocket(ballsock_parent, wheel, 0, 0, vector_origin, vector_origin, 0, 0, -0.0001, -180, -0.0001, 0.0001, 180, 0.0001, 0, 0, 0, 1, 1)
	constraint.AdvBallsocket(wheel, ballsock_parent, 0, 0, vector_origin, vector_origin, 0, 0, 0.0001, -180, 0.0001, -0.0001, 180, -0.0001, 0, 0, 0, 1, 1)

	return wheel
end

-- Creating the wheels
function ENT:CreateWheels()

	-- Create the steerjoint for the wheels to attach to
	local steerjoint = ents.Create("drs_steerjoint")
	steerjoint:SetPos(self:GetPos())
	steerjoint:Spawn()
	steerjoint.Car = self
	self:RegisterAttachment(steerjoint)
	self.SteerJoint = steerjoint

	-- Now create the wheels
	local old_ang = self:GetAngles()
	self:SetAngles(Angle(0,0,0))

	self.Wheels = {}
	self.PoweredWheels = {}
	for k,v in pairs(self.WheelPos) do
		self.Wheels[k] = self:CreateWheel(v)
	end

	-- Revert the angles and position of the car
	self:SetAngles(old_ang)
	self.SteerJoint:SetAngles(old_ang)
	for k,v in pairs(self.Wheels) do
		v:SetPos(self:LocalToWorld(self.WheelPos[k].Pos))
		v:SetAngles(self:LocalToWorldAngles(self.WheelAngles))
		--v:GetPhysicsObject():EnableMotion(true)
	end
end


--[[---------------------------------------------------------------------------
-- Headlight Handling
-----------------------------------------------------------------------------]]

-- Create the Headlight entities from the Headlights table, if the car has any
-- You can also overwrite this to do your own stuff
function ENT:CreateHeadlights()
	if self.Headlights then
		self.HeadlightEnts = {}
		for k,v in pairs(self.Headlights) do
			local ent = ents.Create("env_projectedtexture")
			ent:SetParent(self)
			ent:SetLocalPos(v.Pos)
			ent:SetLocalAngles(v.Ang)

			ent:SetKeyValue("neaz", 12)
			ent:SetKeyValue("farz", v.FarZ or 1000)
			ent:SetKeyValue("lightfov", v.FOV or 45)
			ent:SetKeyValue("enableshadows", v.Shadows and 1 or 0)
			ent:SetKeyValue("lightcolor", Format("%i %i %i %i", v.Color.r*v.Brightness, v.Color.g*v.Brightness, v.Color.b*v.Brightness, v.Color.a))

			ent:Spawn()
			ent:Input("SpotlightTexture", NULL, NULL, v.Texture)
			self.HeadlightEnts[k] = ent
		end
		self:EmitSound("items/flashlight1.wav", 75)
	end
end