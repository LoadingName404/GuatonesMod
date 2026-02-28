AddCSLuaFile()

DEFINE_BASECLASS( "base_anim" )

ENT.Type			= "anim"
ENT.PrintName		= "CarChase Car Wheel"
ENT.Author			= "Zet0r"
ENT.Information		= ""

ENT.Editable		= false
ENT.Spawnable		= false
ENT.AdminOnly		= false
ENT.RenderGroup		= RENDERGROUP_BOTH


function ENT:SetMass(mass) self.Mass = mass end
function ENT:SetInertia(inertia) self.Inertia = inertia end
function ENT:SetRadius(radius) self.Radius = radius end
function ENT:SetWheelMaterial(mat) self.Material = mat end

function ENT:Initialize()
	if SERVER then
		if not self.Radius then self.Radius = 15 end
		local radius = self.Radius
		self:PhysicsInitSphere(radius, self.Material or "jeeptire")
		--self:PhysicsInitSphere(radius, self.Material or "friction_00")
		self:SetCollisionBounds(Vector(-radius, -radius, -radius), Vector(radius, radius, radius))
		self:SetCollisionGroup(COLLISION_GROUP_WEAPON)
		self:GetPhysicsObject():SetMass(self.Mass)
		self:GetPhysicsObject():SetInertia(self.Inertia)
		--self:SetModel("models/props_vehicles/tire001c_car.mdl")
	else
		local owner = self:GetOwner()
		if IsValid(owner) then
			if not owner.Wheels then owner.Wheels = {} end
			table.insert(owner.Wheels, self)
		end
	end
end

if SERVER then
	function ENT:PhysicsCollide(data, other)
		
		-- Relay staircase logic to the car entity
		if self.Car and self.Car.CheckWheelCollision and self.Car:CheckWheelCollision(self, data, other) then
			self.NextCollisionSound = CurTime() + 0.2
			return
		end

		if (not self.NextCollisionSound or self.NextCollisionSound < CurTime()) and data.Speed > 100 then
			local snd = IsValid(self.Car) and data.Speed >= 500 and self.Car.CollisionSounds_Tire_Heavy or self.Car.CollisionSounds_Tire_Soft
			if snd then
				self:EmitSound(snd[math.random(#snd)])
			end
		end
	end
end

function ENT:IsPowered() return self.Powered end
function ENT:SetPowered(b) self.Powered = b end

function ENT:IsMirrored() return self.Mirrored end
function ENT:SetMirrored(b) self.Mirrored = b end