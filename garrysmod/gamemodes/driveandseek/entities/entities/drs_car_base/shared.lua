DEFINE_BASECLASS( "base_anim" )

ENT.Type			= "anim"
ENT.PrintName		= "DR5VE & SEEK Car Base"
ENT.Author			= "Zet0r"
ENT.Information		= ""

ENT.Editable		= false
ENT.Spawnable		= false
ENT.AdminOnly		= false
ENT.RenderGroup		= RENDERGROUP_BOTH


--[[---------------------------------------------------------------------------
-- Datatables and Accessors
-----------------------------------------------------------------------------]]
function ENT:SetupDataTables()
	self:NetworkVar("Entity", 0, "Driver")
	self:NetworkVar("Bool", 0, "EngineOn")
	self:NetworkVar("Bool", 1, "HandbrakeOn")
	self:NetworkVar("Float", 0, "Throttle")
	self:NetworkVar("Float", 1, "Steering")

	self:NetworkVar("Float", 2, "BoostLeft")
	self:NetworkVar("Bool", 2, "IsBoosting")

	self:NetworkVar("Bool", 3, "WheelsOnGround")
	self:NetworkVar("Bool", 4, "IsDrifting")

	self:NetworkVar("Bool", 5, "HeadlightOn")

	if SERVER then
		self:SetEngineOn(false)
		self:SetSteering(0)
		self:SetThrottle(0)
		self:SetHandbrakeOn(false)

		self:SetBoostLeft(1)
		self:SetIsBoosting(false)

		self:SetWheelsOnGround(true)
		self:SetIsDrifting(false)
		
		self:NetworkVarNotify("Steering", self.OnSteerChanged)
		self:NetworkVarNotify("HeadlightOn", self.OnHeadlightToggle)
	end
	
	self:NetworkVarNotify("EngineOn", self.OnEngineToggle)
end

--[[---------------------------------------------------------------------------
-- Utility Functions
-----------------------------------------------------------------------------]]
function ENT:GetDirection()
	return self:LocalToWorldAngles(Angle(0,self:GetSteering()*self.MaxSteer, 0))
end

function ENT:GetForwardVelocity()
	return self:GetVelocity():Dot(self:GetForward())
end

function ENT:GetSideVelocity()
	return self:GetVelocity():Dot(self:GetRight())
end

function ENT:GetXYVelocity()
	local vel = self:GetVelocity()
	return vel:Dot(self:GetForward()), vel:Dot(self:GetRight())
end

--[[---------------------------------------------------------------------------
-- Network Toggling Functions (Server-side; Clientside is in cl_init.lua)
-----------------------------------------------------------------------------]]

if SERVER then
	-- Turn on/off the engine
	function ENT:OnEngineToggle(name, old, new)
		if old ~= new then
			self:EnableSimulation(new)
			if new then
				if self:GetHeadlightOn() then self:CreateHeadlights() end
			elseif self.HeadlightEnts then
				for k,v in pairs(self.HeadlightEnts) do
					v:Remove()
				end
				self.HeadlightEnts = nil
				self:EmitSound("items/flashlight1.wav", 75)
			end
		end
	end

	-- Handler to toggling the headlights
	-- This also needs to be injected into the EngineToggle function to properly function with it
	function ENT:OnHeadlightToggle(name, old, new)
		if old ~= new and self:GetEngineOn() then
			if new then
				self:CreateHeadlights()
			elseif self.HeadlightEnts then
				for k,v in pairs(self.HeadlightEnts) do
					v:Remove()
				end
				self.HeadlightEnts = nil
				self:EmitSound("items/flashlight1.wav", 75)
			end
		end
	end

	function ENT:PlayerLeaveVehicle(ply, veh)
		if self:GetEngineOn() then self:SetEngineOn(false) end
	end
end

