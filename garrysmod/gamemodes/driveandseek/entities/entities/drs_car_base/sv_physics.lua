local abs = math.abs
local random = math.random

--[[---------------------------------------------------------------------------
-- Physics sounds and collision interactions
-----------------------------------------------------------------------------]]

function ENT:PhysicsCollide(data, other)

	-- Check if we collided with a staircase we can step up
	--self:CheckBodyStairsCollision(data, other) -- It doesn't really work on the body :/

	if data.Speed > 100 and (not self.StairBounceGracePeriod or self.StairBounceGracePeriod <= CurTime()) then
		local snd = data.Speed >= 500 and self.CollisionSounds_Body_Heavy or self.CollisionSounds_Body_Soft
		if snd then
			self:EmitSound(snd[random(#snd)])
		end
	end
end

function ENT:CheckWheelCollision(wheel, data, other)
	if self:CheckWheelStairsCollision(wheel, data, other) then return true end

	-- Check if the wheel collided with a wall sideways which may want us to trigger anti wall glue
	-- We only check this if we aren't already AntiWallGlue'd and if we are on the ground
	-- We verify by checking that the angle is very close to sideways, and that the velocity is not in the same direction (so it's not a direct impact)
	if not wheel.AntiWallGlue and wheel.WheelOnGround then
		local right = self:GetRight()
		if abs(data.HitNormal:Dot(right)) >= 0.9 and data.OurOldVelocity:GetNormalized():Dot(data.HitNormal) < 0.35 then
			wheel:GetPhysicsObject():SetMaterial("friction_00")
			--wheel:SetMaterial("models/driveandseek/renault_r5/r5_light_back_braking")
			wheel.AntiWallGlue = -data.HitNormal
		end
	end
end

--[[---------------------------------------------------------------------------
-- Wheelie physics - This helps getting over stairs
-----------------------------------------------------------------------------]]

function ENT:DoRampTilt()
	if self.NextRampTilt and self.NextRampTilt > CurTime() then return end
	if not self.FinishRampTilt then
		if not self:GetWheelsOnGround() then return end -- Cannot initiate a bounce if we're not on the ground
		self.FinishRampTilt = CurTime() + self.MaxRampTiltDuration
	end

	local front = self:GetThrottle() >= 0
	local force = self:GetUp()*self.RampTiltLiftForce*((self.FinishRampTilt-CurTime())/self.MaxRampTiltDuration)
	for k,v in pairs(self.Wheels) do
		if v.Powered == front then
			v:GetPhysicsObject():ApplyForceCenter(force)
		end
	end

	if CurTime() >= self.FinishRampTilt then
		self.FinishRampTilt = nil
		self.NextRampTilt = CurTime() + self.RampTiltCooldown
	end
end

function ENT:IsRampTilting()
	return self.FinishRampTilt
end


--[[---------------------------------------------------------------------------
-- Sleep/Wake
-----------------------------------------------------------------------------]]

-- Override to sleep the car's physics or engine
function ENT:Sleep()
	local phys = self:GetPhysicsObject()
	if not phys:IsAsleep() then
		phys:SetVelocity(Vector())
		phys:Sleep()
	end

	for k,v in pairs(self.Wheels) do
		local phys = v:GetPhysicsObject()
		if not phys:IsAsleep() then phys:Sleep() end
	end
end

function ENT:Wake()
	local phys = self:GetPhysicsObject()
	if phys:IsAsleep() then
		phys:Wake()
	end

	for k,v in pairs(self.Wheels) do
		if IsValid(v) then
			local phys = v:GetPhysicsObject()
			if phys:IsAsleep() then phys:Wake() end
		end
	end
end



--[[---------------------------------------------------------------------------
-- Stairs/Step-height management
-----------------------------------------------------------------------------]]

local STAIR_MIN_SPEED_BOOST = 100
local STAIR_SAME_SPOT_DIST_TOLERANCE = 5
local STAIR_SAME_SPOT_GRACE_TIME = 0.5

-- Called from the wheels in their PhysicsCollide functions, this lets us check if they collide with staircases
function ENT:CheckWheelStairsCollision(wheel, data, other)
	local wpos = wheel:GetPos()
	local hpos = data.HitPos
	local CT = CurTime()

	-- If we already checked this spot, we won't check it again within very short grace periods and just hold true to our last result
	if wheel.LastLedgeGrace and wheel.LastLedgeGrace > CT and hpos:Distance(wheel.LastLedgePos) <= (wheel.Radius + STAIR_SAME_SPOT_DIST_TOLERANCE) then
		return wheel.LastEdgePass
	end

	-- Update the last check
	wheel.LastLedgePos = hpos
	wheel.LastLedgeGrace = CT + STAIR_SAME_SPOT_GRACE_TIME
	wheel.LastLedgePass = false

	-- First, check the height of the step. If it's above our MaxStepHeight, we discard it
	-- Additionally, if it's below 0, we will discard it too, as we cannot step downwards
	--local stepheight = hpos.z - wpos.z + wheel.Radius
	local stepheight = hpos.z - (wpos - self:GetUp()*wheel.Radius).z -- Either the wheel's global down direction, or the car's local??
	local max_height = self:IsRampTilting() and self.MaxStepHeightRampTilt or self.MaxStepHeight
	if stepheight <= 0 or stepheight > max_height then if math.abs(hpos.x) < 2 then print("Too flat", stepheight) end return end

	-- Second, discard any that are right along the sides too far
	local norm = data.HitNormal
	local vel = data.OurOldVelocity:GetNormalized()
	if vel:Dot(norm) < 0.1 then return end

	-- Thirdly, check that this isn't flat ground with respect to our car's upwards direction
	-- In the case that it is, if our velocity is sufficiently different, then we still consider it
	-- Otherwise, we discard it here
	local up = self:GetUp()
	if norm:Dot(up) < -0.9 then
		if vel:Dot(up) < -0.7 then return end
	end
	

	-- If we hit at the center or above the wheel's radius, we cannot be sure that this is the top of the ledge
	-- So we fire a trace to check where the real top is (but only if we can actually step above the radius!)
	if wpos.z - hpos.z <= 2 then
		local x,y = hpos.x + norm.x*2, hpos.y + norm.y*2
		local startpos = Vector(x, y, wpos.z + wheel.Radius + max_height + 1)
		local tr = util.TraceLine({
			start = startpos,
			endpos = Vector(x, y, hpos.z),
			filter = {self, wheel},
		})

		-- Check to make sure that we have space in that the trace's hit location must be bigger than the wheel's size
		local hasspace = not tr.StartSolid and (tr.HitPos-startpos):Length() >= wheel.Radius*2
		if not hasspace then return end

		-- Update the hitpos to the top here
		hpos = tr.HitPos
	end

	-- If we're here, it means the hitpos is within our reach
	-- Let's step up to it, and then also restore physics velocities as best as possible
	wheel.LastLedgePass = true

	local phys = wheel:GetPhysicsObject()
	local phys_car = self:GetPhysicsObject()
	local vel = data.OurOldVelocity

	if self:IsRampTilting() then
		vel = vel - (vel:Dot(up)*up*stepheight/16) -- Scale this influence by stepheight so that small steps don't launch us super high upwards if we just happen to tilt over them

		-- Ramp tilting applies the forces to the other parts of the car too
		phys_car:SetVelocityInstantaneous(vel)
		for k,v in pairs(self.Wheels) do
			if v ~= wheel then v:GetPhysicsObject():SetVelocityInstantaneous(vel) end
		end
	else
		vel = vel - vel:Dot(up)*up -- Keep this velocity constrained to the car
		local speed = vel:Length()
		if self:GetThrottle() ~= 0 and speed <= STAIR_MIN_SPEED_BOOST then vel = vel + self:GetForward()*self:GetThrottle()*stepheight*20 end
		--vel.z = -math.abs(vel.z)
	end

	-- Apply the velocities to the wheel, as well as stop the body of the car from reacting angularly
	phys:SetVelocityInstantaneous(vel)
	phys:SetAngleVelocityInstantaneous(data.OurOldAngularVelocity)
	phys_car:SetAngleVelocityInstantaneous(vector_origin)
	
	-- Repeat this again next tick, just to be sure it gets applied
	timer.Simple(0, function()
		if IsValid(phys) then
			local pos = phys:GetPos()
			phys:SetPos(Vector(pos.x, pos.y, hpos.z + wheel.Radius + 5), true)
			phys:SetVelocityInstantaneous(vel)
			phys:SetAngleVelocityInstantaneous(data.OurOldAngularVelocity)
			if IsValid(phys_car) then phys_car:SetAngleVelocityInstantaneous(vector_origin) end

			--debugoverlay.Line(phys:GetPos(), phys:GetPos() + vel, 5, Color(255,255,0), false)
			--debugoverlay.Sphere(phys:GetPos(), 5, 5, Color(255,255,0), false)
		end
	end)

	return true
end