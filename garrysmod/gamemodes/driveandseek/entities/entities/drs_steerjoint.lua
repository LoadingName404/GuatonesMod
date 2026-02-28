AddCSLuaFile()

ENT.Type = "anim"

if SERVER then
	function ENT:Initialize()
		self:SetModel("models/dav0r/hoverball.mdl")
		self:PhysicsInit(SOLID_VPHYSICS)
		self:SetMoveType(MOVETYPE_VPHYSICS)
		self:SetSolid(SOLID_VPHYSICS)
		self:SetNotSolid(true)
		self:DrawShadow(false)

		local phys = self:GetPhysicsObject()
		phys:SetMass(1)
		phys:EnableMotion(false)
		phys:EnableDrag(false)
		phys:EnableGravity(false)
	end
else
	--function ENT:Draw() end
end



if SERVER then
	function ENT:UpdateTransmitState() return TRANSMIT_NEVER end
	
	function ENT:Think()
		self:SetAngles(self.Car:LocalToWorldAngles(Angle(0,-self.Car:GetSteering()*self.Car.MaxSteer,0)))
		self:NextThink(CurTime())
		return true
	end
end