
--[[---------------------------------------------------------------------------
-- Engine Functions
-----------------------------------------------------------------------------]]
function ENT:Freeze(time)
	self:SetEngineOn(false)
	if time then
		timer.Simple(time, function()
			if IsValid(self) then self:SetEngineOn(true) end
		end)
	end
end

local pow = math.pow
local abs = math.abs
function ENT:CalcAcceleration(curspeed)
	--local curspeed = self:GetForwardVelocity()
	local throttle = self:GetThrottle()
	local is_forward = curspeed >= 0

	
	-- If we're not throttling, decelerate with the idle deceleration
	if throttle == 0 then
		local power = self.IdleDeceleration + self.IdleDeceleration*pow(abs(curspeed)/self.MaxSpeed, self.AccelerationExp)
		return is_forward and -power or power
	end

	-- If we're throttling in the opposite direction of the car's movement, use the brake force
	if is_forward ~= (throttle > 0) then
		local power = self.BrakeDeceleration + self.BrakeDeceleration*pow(abs(curspeed)/self.MaxSpeed, self.AccelerationExp)
		if self:GetIsBoosting() then power = power + self.BoostBrakeForce end
		return power*throttle
	end

	-- Otherwise, return the acceleration force forward
	local maxspeed = self:GetIsBoosting() and self.MaxBoostSpeed or is_forward and self.MaxSpeed or self.MaxReverseSpeed
	local power = 1-pow(abs(curspeed)/maxspeed, self.AccelerationExp)
	local accel = self:GetIsBoosting() and self.Acceleration*throttle + self.BoostAcceleration or self.Acceleration*throttle

	return power*accel
end

--[[---------------------------------------------------------------------------
-- Drift Function
-----------------------------------------------------------------------------]]

-- TODO: Start sounds, skid marks, etc
function ENT:BeginDrift()
	self:SetIsDrifting(true)
end

function ENT:EndDrift()
	self:SetIsDrifting(false)
end



--[[---------------------------------------------------------------------------
-- Think Function for checking driving conditions
-----------------------------------------------------------------------------]]
local OFF_GROUND_DIST_TOLERANCE = 5

-- Think always runs before PhysicsSimulate
function ENT:Think()
	if self:GetThrottle() ~= 0 then self:Wake() end

	-- Get snapshot of physics for the car and wheels
	local snapshot = self:GetPhysicsObject():GetFrictionSnapshot()
	self.BodyOnGround = snapshot[1] ~= nil

	-- Check if the wheels are on the ground
	local wheelsonground = false
	local up = self:GetUp()
	local right = self:GetRight()
	for k,v in pairs(self.Wheels) do
		if IsValid(v) then
			local snapshot = v:GetPhysicsObject():GetFrictionSnapshot()
			local normal = snapshot[1] and -snapshot[1].Normal or nil

			-- On occasion, we lose traction with the ground. When this happens, fire a trace downwards based on the car's downwards angle to check if it's still there
			-- This trace goes down the radius of the wheel + OFF_GROUND_DIST_TOLERANCE, which is essentially how far away from the ground the vehicle needs to be
			-- to be considered airborne
			if normal and normal:Dot(up) >= 0.7 then
				v.WheelOnGround = true
				if v.AntiWallGlue then
					local pos = v:GetPos()
					local tr = util.TraceLine({start = pos, endpos = pos - v.AntiWallGlue*(v.Radius+OFF_GROUND_DIST_TOLERANCE), filter={self, v}})
					if not tr.Hit then
						v:GetPhysicsObject():SetMaterial(v.Material or "jeeptire")
						v.AntiWallGlue = nil
					end
				end
			else
				local pos = v:GetPos()
				local tr = util.TraceLine({start = pos, endpos = pos - up*(v.Radius+OFF_GROUND_DIST_TOLERANCE), filter={self, v}})
				v.WheelOnGround = tr.Hit

				if normal and v.WheelOnGround then
					-- Become frictionless!
					if not v.AntiWallGlue then v:GetPhysicsObject():SetMaterial("friction_00") end
					v.AntiWallGlue = normal
				elseif v.AntiWallGlue then
					v:GetPhysicsObject():SetMaterial(v.Material or "jeeptire")
					v.AntiWallGlue = nil
				end
			end


			--[[if not normal and v.WheelOnGround then
				local pos = v:GetPos()
				local tr = util.TraceLine({start = pos, endpos = pos - up*(v.Radius+OFF_GROUND_DIST_TOLERANCE), filter={self, v}})
				if tr.Hit then normal = tr.HitNormal end
			end

			if normal and math.abs(normal:Dot(self:GetRight())) >= 0.7 then
				v.WheelGlueNormal = normal
				debugoverlay.Line(v:GetPos(), v:GetPos() - normal*25, 3, Color(255,0,0), true)
			elseif v.WheelGlueNormal then
				v.WheelGlueNormal = nil
			end

			v.WheelOnGround = normal and normal:Dot(up) >= 0.8 -- We check if the ground normal is roughly equal to the car's direction, to ensure we don't count as on the ground if we're on the side]]
			--[[if not v.WheelOnGround and normal and abs(normal:Dot(right)) >= 0.75 then
				self:GetPhysicsObject():ApplyForceCenter(normal*1000)
				v:GetPhysicsObject():ApplyForceCenter(normal*100000)
				debugoverlay.Line(v:GetPos(), v:GetPos() + normal*(10000), 5, Color(0,0,255), false)
			end]]
			
			--[[if normal then debugoverlay.Line(v:GetPos(), v:GetPos() - normal*50, 5, v.WheelOnGround and Color(0,255,42) or Color(0,4,255), false) end
			local target_mat = (normal and not v.WheelOnGround) and "friction_00" or "jeeptire"
			if target_mat ~= v.Material then
				v:GetPhysicsObject():SetMaterial(target_mat)
				v.Material = target_mat
			end]]

			if v.Powered and v.WheelOnGround then wheelsonground = true end
		end
	end

	if wheelsonground ~= self:GetWheelsOnGround() then
		self:SetWheelsOnGround(wheelsonground)
		self.AerialTime = not wheelsonground and CurTime() or nil
	end
end