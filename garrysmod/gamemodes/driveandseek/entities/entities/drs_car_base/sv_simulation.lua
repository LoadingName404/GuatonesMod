--[[---------------------------------------------------------------------------
-- Starting the Physics Simulation
-----------------------------------------------------------------------------]]
function ENT:EnableSimulation(b)
	if b then
		self:StartMotionController()
		for k,v in pairs(self.Wheels) do
			self:AddToMotionController(v:GetPhysicsObject())
		end
	else
		self:StopMotionController()
	end
end

-- Wake the wheels when steering changes
function ENT:OnSteerChanged(name, old, new)
	for k,v in pairs(self.PoweredWheels) do
		if IsValid(v) then v:PhysWake() end
	end
end

function ENT:EnableHandbrake(bool)
	self:SetHandbrakeOn(bool)
	if bool then
		for k,v in pairs(self.Wheels) do
			if not v:IsPowered() then
				v.HandbrakeConstraint = constraint.AdvBallsocket(v, self, 0, 0, vector_origin, vector_origin, 0, 0, -0.001, -0.001, -0.001, 0.001, 0.001, 0.001, 0, 0, 0, 1, 1)
			end
		end
	else
		for k,v in pairs(self.Wheels) do
			if IsValid(v.HandbrakeConstraint) then v.HandbrakeConstraint:Remove() end
		end
	end
end



--[[---------------------------------------------------------------------------
-- Main Physics Simulate entrypoint
-----------------------------------------------------------------------------]]

function ENT:PhysicsSimulate(phys, deltatime)
	-- Simulate the wheels
	local ent = phys:GetEntity()
	if ent ~= self then return self:SimulateWheels(ent, phys, deltatime) end

	-- Check if our wheels are touching the ground
	if self:GetWheelsOnGround() then return self:SimulateGround(phys, deltatime) end

	-- If we are still touching the ground, then simulate upside-down
	if self.BodyOnGround then return self:SimulateUpsideDown(phys, deltatime) end

	-- Otherwise, simulate aerial controls
	return self:SimulateAerial(phys, deltatime)
end

--[[---------------------------------------------------------------------------
-- Sub-Simulation Categories
-----------------------------------------------------------------------------]]
local vector_origin = vector_origin
local abs = math.abs
local min, max = math.min, math.max

-- If we are on the ground as normal, push the vehicle by the engine's force
function ENT:SimulateGround(phys, deltatime)
	local vel = phys:GetVelocity()
	local speed = vel:Length()
	local ang = phys:GetAngles()
	local ang_vel = phys:GetAngleVelocity()
	local vel_x, vel_y = vel:Dot(ang:Forward()), vel:Dot(ang:Right())
	--if not self.Sim_AngleForce then self.Sim_AngleForce = Vector(0,0,0) end
	--if not self.Sim_LinForce then self.Sim_LinForce = Vector(0,0,0) end

	--local sim_ang = self.Sim_AngleForce
	--local sim_lin = self.Sim_LinForce

	-- Engine force
	local engine_force = self:CalcAcceleration(vel_x)

	-- Body forces
	local side_force = 0
	local steerdampen = 0
	local steer = self:GetSteering()

	-- Determine drifting
	if self:GetIsDrifting() then
		if self:GetIsBoosting() then
			side_force = vel_y*self.DriftBoostCorrectionForce - self.DriftSteerSideForce*steer*speed
			engine_force = engine_force + vel_y*self.DriftBoostConversionForce
		else
			side_force = vel_y*self.DriftFriction - self.DriftSteerSideForce*steer*speed
		end

		steerdampen = -ang_vel.z*speed*self.DriftSteerDamping - self.DriftSteerRotationForce*steer*speed

		-- Catch traction again if we recover
		if speed < self.MinimumDriftSpeed or (not self:GetHandbrakeOn() and abs(vel_y/speed) <= self.DriftRecoverDot) then
			self:EndDrift()
		end
	else
		side_force = (steer == 0 and vel_y or (vel_x > 0 and steer or -steer) < 0 and max(vel_y, 0) or min(vel_y, 0))*self.AntiDriftForce
		if abs(steer) > 0 then side_force = side_force - self.SteerSideForce*steer*abs(vel_x) end

		-- If we are not steering anywhere, fix our angle velocity so we go perfectly straight
		if steer == 0 then
			phys:SetAngleVelocityInstantaneous(Vector(ang_vel.x, ang_vel.y, 0))
		else
			steerdampen = -ang_vel.z*speed*self.SteerDamping
		end


		if (self:GetHandbrakeOn() or abs(vel_y/speed) >= self.DriftBeginDot) and speed > self.MinimumDriftSpeed then
			self:BeginDrift()
		end
	end

	-- Clamp the side force so it doesn't accelerate our car more than it should go
	side_force = math.Clamp(side_force, -2500, 2500)
	return Vector(0, 0, steerdampen), Vector(engine_force, side_force, 0), SIM_LOCAL_ACCELERATION
end



-- If we are upside-down, let the user control roll and pitch with the steering and throttle controls
function ENT:SimulateUpsideDown(phys, deltatime)
	return Vector(self:GetSteering()*self.UpsideDownControl, self:GetThrottle()*self.UpsideDownControl, 0), vector_origin, SIM_LOCAL_ACCELERATION
end

-- When in the air, provide stability, but also allow the user to rotate the yaw with steering, and the pitch with throttling
-- The AERIAL_CONTROL_TIME denotes how long we must be in the air to gain full control over the vehicle
-- The amount of control the driver has scales from 0% to 100% up until we've been in the air for this amount of time
-- This helps with moments where you hold W going off a ramp, but avoids nose-diving immediately, giving some time to let go of the key
local AERIAL_CONTROL_TIME = 1
function ENT:SimulateAerial(phys, deltatime)
	local steer_scale = min(1, (CurTime()-self.AerialTime)/AERIAL_CONTROL_TIME)
	local pitch_scale = self:GetThrottle()*steer_scale
	local steer_force = Vector(0, pitch_scale*self.AerialControlPitch, -self:GetSteering()*self.AerialControlYaw*steer_scale)

	-- Attempt to keep the car upright
	local ang = phys:GetAngles()
	local upright_force = Vector(ang.r > 180 and 360-ang.r or -ang.r, ang.p > 180 and 360-ang.p or -ang.p, 0)*self.AerialKeepUprightForce*(1-abs(pitch_scale))

	local dampen_force = -phys:GetAngleVelocity()*self.AerialDampen
	return steer_force + upright_force + dampen_force, vector_origin, SIM_LOCAL_ACCELERATION
end



function ENT:SimulateWheels(wheel, phys, deltatime)
	-- Glue the wheels downwards for stability
	if not wheel.WheelOnGround or (self:GetIsDrifting() and not wheel.HandbrakeConstraint) then return vector_origin, vector_origin, SIM_NOTHING end
	local force = -self:GetUp()*self.WheelGlueForce
	return vector_origin, force, SIM_GLOBAL_ACCELERATION
end