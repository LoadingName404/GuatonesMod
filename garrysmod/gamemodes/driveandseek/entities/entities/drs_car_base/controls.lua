local min = math.min
local max = math.max
local clamp = math.Clamp

--[[---------------------------------------------------------------------------
-- Command Input
-----------------------------------------------------------------------------]]

function ENT:StartCommand(ply, cmd)
	local throttle = clamp(cmd:GetForwardMove(), -1, 1)
	self:SetThrottle(throttle)
	self:Steer(clamp(cmd:GetSideMove(), -1, 1))

	if cmd:KeyDown(IN_JUMP) ~= self:GetHandbrakeOn() then
		self:EnableHandbrake(cmd:KeyDown(IN_JUMP))
	end

	-- Calculate boost based on server's settings externally from this car
	-- Pass our condition for wanting to boost as holding down Shift and W
	-- This function will call self:SetIsBoosting(true/false) as well as self:SetBoostLeft(num) and self:GetBoostLeft()
	-- If you want to override how your car responds to these calls, then override those functions
	-- For us, we just use NetworkVars to make this smoothly networked
	self:CalcBoost(cmd:KeyDown(IN_SPEED) and throttle > 0)

	-- Toggle Headlights
	if cmd:GetImpulse() == 100 then
		self:SetHeadlightOn(not self:GetHeadlightOn())
	end

	if SERVER then
		if cmd:KeyDown(IN_DUCK) then
			self:DoRampTilt()
		elseif self.FinishRampTilt then
			self.FinishRampTilt = nil
			self.NextRampTilt = CurTime() + self.RampTiltCooldown
		end
	end
end

--[[---------------------------------------------------------------------------
-- Handling
-----------------------------------------------------------------------------]]

function ENT:Steer(val)
	if self:GetForwardVelocity() >= self.FastSteerSpeed then val = clamp(val, -self.FastSteerFraction, self.FastSteerFraction) end
	local old = self:GetSteering()
	if val == old then return end

	if val < self:GetSteering() then
		self:SetSteering(max(old - (old > 0 and self.ReturnSteerRate or self.SteerRate)*FrameTime(), val))
	else
		self:SetSteering(min(old + (old < 0 and self.ReturnSteerRate or self.SteerRate)*FrameTime(), val))
	end
end

function ENT:EnableHandbrake(bool)
	self:SetHandbrakeOn(bool)
end