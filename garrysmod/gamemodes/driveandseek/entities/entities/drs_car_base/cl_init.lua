include("shared.lua")
include("controls.lua")
include("cl_camera.lua")
--include("cl_sounds.lua")

local abs = math.abs
local min = math.min

-- Defines the rules for when each sound should play
local soundtypes = {
	Engine = function(self, speed) return self:GetEngineOn() and speed > 25 end,
	Boost = function(self, speed) return self:GetIsBoosting() end,
	Drift = function(self, speed) return self:GetIsDrifting() and speed > 200 end,
}

-- Defines the rules for when each light should be on
-- This is a prioritized system, in which the top-most condition would stop any subsequent conditions from being checked, if they share the same material
local lighttypes = {
	[1] = function(self, throttle, vel) return (self:GetHandbrakeOn() or throttle ~= 0 and abs(vel) > 10 and (throttle < 0) == (vel > 0)) end,
	[2] = function(self, throttle, vel) return throttle < 0 and vel < -10 end,
	[3] = function(self) return self:GetHeadlightOn() end,
}
local light_max_index = #lighttypes + 1

function ENT:Initialize()
	-- Create the clientside sounds
	self.Sounds = {}
	self.Sounds_StopTime = {}
	for k,v in pairs(soundtypes) do
		if self[k.."Sound"] then
			self.Sounds[k] = CreateSound(self, self[k.."Sound"])
		end
	end
	self.NextSoundThink = 0

	-- Initialize the light materials
	if self.LightSubMaterials then
		local light_conditions = {} -- Initial state
		local mat_levels = {}
		for k,v in pairs(self.LightSubMaterials) do
			if lighttypes[k] then
				light_conditions[k] = 0
				for k2,v2 in pairs(v) do
					mat_levels[k2] = light_max_index
				end
			end
		end

		-- Set initial materials. We'll update the conditions first Think
		local mats = self:GetEngineOn() and self.CarOnMaterials or self.CarOffMaterials
		if mats then
			for k,v in pairs(mats) do
				self:SetSubMaterial(k,v)
			end
		end

		self.LightConditions = light_conditions
		self.LightMatLevels = mat_levels
	end

	-- Create pixel visibility handles for the headlights, if we have any
	if self.Headlights then
		self.PixVisHandles = {}
		for k,v in pairs(self.Headlights) do
			self.PixVisHandles[k] = util.GetPixelVisibleHandle()
		end
	end
end


-- Run all the clientside logic for handling animations and poses and sequences
function ENT:Think()

	-- Handle animations
	self:AnimationThink()
	
	-- Control the lights
	self:LightsThink()

	-- Control the sounds
	self:SoundThink()

end

-- Clean up
function ENT:OnRemove()
	for k,v in pairs(self.Sounds) do
		v:Stop()
	end

	if self.Lights then
		for k,v in pairs(self.Lights) do v:Remove() end
	end
end

--[[-------------------------------------------------------------------------
-- Pose Parameter controlling
---------------------------------------------------------------------------]]

-- Handle animations
-- By default, this just sets the "vehicle_steer" pose parameter
function ENT:AnimationThink()
	self:SetPoseParameter("vehicle_steer", self:GetSteering())
	self:InvalidateBoneCache()
end

--[[-------------------------------------------------------------------------
-- Light controlling
---------------------------------------------------------------------------]]


function ENT:LightsThink()
	if not self.LightSubMaterials then return end

	if self:GetEngineOn() then
		local throttle = self:GetThrottle()
		local vel = self:GetForwardVelocity()
		local conds = self.LightConditions
		local mat_levels = self.LightMatLevels

		for k,v in ipairs(self.LightSubMaterials) do
			if lighttypes[k](self, throttle, vel) ~= conds[k] then
				local b = not conds[k]
				conds[k] = b

				if b then
					for k2,v2 in pairs(v) do
						if mat_levels[k2] > k then
							self:SetSubMaterial(k2, v2)
							mat_levels[k2] = k
						end
					end
				else
					for k2,v2 in pairs(v) do
						if mat_levels[k2] == k then
							local found = false
							for k3 = k+1,3 do -- Only check subsequent conditions
								if self.LightSubMaterials[k3][k2] then
									if conds[k3] then
										self:SetSubMaterial(k2, self.LightSubMaterials[k3][k2])
										mat_levels[k2] = k3
										found = true
										break
									end
								end
							end

							if not found then
								self:SetSubMaterial(k2, self.CarOnMaterials and self.CarOnMaterials[k2])
								mat_levels[k2] = light_max_index
							end
						end
					end
				end
			end
		end
	end
end

-- Draw sprites for the headlights if they exist
function ENT:DrawTranslucent(flags)
	self:Draw()
	if self:GetEngineOn() then
		self:DrawEffects()
	end
end

-- Draw the headlight effects
local headlights_sprite = Material("sprites/light_ignorez")
local PixelVisible = util.PixelVisible
local Clamp = math.Clamp
local col_center = Color(255,255,255)

--ENT.WantsTranslucency = true
function ENT:DrawEffects()
	if self.Headlights and self:GetHeadlightOn() then
		local ep = EyePos()
		for k,v in pairs(self.Headlights) do
			local pos = self:LocalToWorld(v.Pos)
			local delta = pos - ep
			local dir = self:LocalToWorldAngles(v.Ang):Forward()
			local dot = -dir:Dot(delta)
			if dot > 0 then
				local visibility = PixelVisible(pos, 16, self.PixVisHandles[k])
				if not visibility then return end

				local dist = delta:Length()
				local size = v.Size + dist*v.SizeDist
				local alpha = Clamp((300-dist/5)*visibility*(dot/dist), 0, 100)*v.Alpha

				local col = v.Color
				col.a = alpha
				col_center.a = alpha

				render.SetMaterial(headlights_sprite)
				render.DrawSprite(pos, size, size, col)
				render.DrawSprite(pos, size*0.4, size*0.4, col_center)
			end
		end
	end
end

--[[-------------------------------------------------------------------------
-- Sound System
---------------------------------------------------------------------------]]
local SOUND_THINK_INTERVAL = 0.05 -- How often to calculate and change the pitch and volume of the sounds

function ENT:SoundThink()
	local ct = CurTime()
	if self:GetWheelsOnGround() then
		--if CurTime() < self.NextSoundThink then return end

		local speed = self:GetVelocity():Length()

		-- Go through all sound types
		for k,v in pairs(self.Sounds) do
			if soundtypes[k](self, speed) then -- Check if we pass the condition to play this sound
				local pitch = self[k.."SoundPitch"] or 100

				if self.Sounds_StopTime[k] or not v:IsPlaying() then
					local fadetime = self[k.."SoundFadeInTime"]
					local volume = self[k.."SoundVolume"] or 1

					local stoptime = self.Sounds_StopTime[k]
					if stoptime then
						local frac = 1-v:GetVolume()/volume
						v:ChangeVolume(volume, (fadetime or 0)*frac)
						self.Sounds_StopTime[k] = nil
					else
						if fadetime then
							v:PlayEx(0, pitch)
							v:ChangeVolume(volume, fadetime)
						else
							v:PlayEx(volume, pitch)
						end
					end
				end

				-- Check if this sound has a pitch gain function
				local pitch_gain = self[k.."SoundPitchSpeedGain"]
				if pitch_gain then
					v:ChangePitch(pitch + min(1, speed/self.MaxSpeed)*pitch_gain, SOUND_THINK_INTERVAL)
				end
			elseif not self.Sounds_StopTime[k] and v:IsPlaying() then -- Else, if we don't meet the condition but it is playing, we stop the sound
				local fadetime = self[k.."SoundFadeOutTime"]
				if fadetime then
					v:ChangeVolume(0, fadetime)
					self.Sounds_StopTime[k] = ct + fadetime
				else
					v:Stop()
				end
			end
		end
	else
		-- Stop all sounds when airborne
		for k,v in pairs(self.Sounds) do
			if not self.Sounds_StopTime[k] and v:IsPlaying() then
				local fadetime = self[k.."SoundFadeOutTime"]
				if fadetime then
					v:ChangeVolume(0, fadetime)
					self.Sounds_StopTime[k] = ct + fadetime
				else
					v:Stop()
				end
			end
		end
	end

	for k,v in pairs(self.Sounds_StopTime) do
		if ct >= v then
			self.Sounds[k]:Stop()
			self.Sounds_StopTime[k] = nil
		end
	end
	--self.NextSoundThink = CurTime() + SOUND_THINK_INTERVAL
end

-- Play the turn on/off sounds if the player is in the vehicle
function ENT:OnEngineToggle(name, old, new)
	if old ~= new then
		-- Play some sounds
		if IsValid(LocalPlayer()) and LocalPlayer().GetCar and LocalPlayer():GetCar() == self then
			if new then
				if self.EngineOnSound then self:EmitSound(self.EngineOnSound, 100, 100, self.EngineOnSoundVolume or 1) end
			else
				if self.EngineOffSound then self:EmitSound(self.EngineOffSound, 100, 100, self.EngineOffSoundVolume or 1) end
			end
		end

		-- Update the lights
		-- When they turn on: Basically just revert them to the level that was previously stored as their material level
		-- When they turn off: Revert all textures to the special -1 LightMaterial index, if it exists (otherwise reset all)
		local mats = new and self.CarOnMaterials or self.CarOffMaterials
		self:SetSubMaterial()
		if mats then
			for k,v in pairs(mats) do self:SetSubMaterial(k,v) end
		end

		-- Reset all light submaterials to their current state when we turn on too
		if new then
			if self.LightMatLevels then
				for k,v in pairs(self.LightMatLevels) do
					if v < light_max_index then self:SetSubMaterial(k, self.LightSubMaterials[v][k]) end
				end
			end
		end
	end
end

