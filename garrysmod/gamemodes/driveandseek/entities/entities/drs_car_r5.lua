AddCSLuaFile()

ENT.Base			= "drs_car_base"
ENT.Type			= "anim"
ENT.PrintName		= "Renault R5"
ENT.Author			= "Zet0r"
ENT.Information		= ""

-- Misc Data
ENT.ThirdPersonCameraRadius = 30	-- Distance for thirdperson camera
--ENT.DriveSequence = ""			-- You can set this if you want the entity to play a specific sequence upon spawning in		

--[[---------------------------------------------------------------------------
-- Construction Data
-----------------------------------------------------------------------------]]

-- Body
ENT.Model = "models/driveandseek/renault_r5.mdl"
ENT.ModelOffsetAngle = Angle(0,0,0)
ENT.Mass = 1200
ENT.Inertia = Vector(1000,1000,500)
ENT.SeatPos = Vector(-14,16,-16)
ENT.SeatAngles = Angle(0,-90,0)

-- Wheels
ENT.WheelModel = "models/driveandseek/renault_r5_wheel.mdl"
--ENT.WheelMaterial = "friction_00"
ENT.WheelPos = {
	{Pos = Vector(62, 38, -28), Powered = true, Steering = true, Mirror = false}, -- Front Left
	{Pos = Vector(62, -38, -28), Powered = true, Steering = true, Mirror = true}, -- Front Right
	{Pos = Vector(-60, 38, -28), Powered = false, Steering = false, Mirror = false}, -- Back Left
	{Pos = Vector(-60, -38, -28), Powered = false, Steering = false, Mirror = true} -- Back Right
}
ENT.WheelAngles = Angle(0,0,0)
ENT.WheelRadius = 18
ENT.WheelMass = 100
ENT.WheelInertia = Vector(5,10,10)

-- Suspension Data
ENT.SuspensionConstant = 40000
ENT.SuspensionDamping = 4500
ENT.SuspensionRelDamping = 4500

ENT.HeightClearance = 35						-- This value dictates how high up above the ground the car spawns or resets to
ENT.SpawnClearanceMins = Vector(-61, -45, -20)	-- A bounding box that lets you dictate how much space there needs to be in order to spawn the car
ENT.SpawnClearanceMaxs = Vector(63, 45, 40)		-- The bounding boxes here are tested in all 4 directional angles around a spawnpoint. Providing no bounds allows all spawnpoints

--[[---------------------------------------------------------------------------
-- Engine Data
-----------------------------------------------------------------------------]]

-- Speed
ENT.MaxSpeed = 1600					-- Maximum speed the car can move in units/second
ENT.MaxReverseSpeed = 400			-- The max speed at which the car can move in reverse
ENT.Acceleration = 400				-- Acceleration in units/s per second that the car speeds up at (both forward and backward)
ENT.AccelerationExp = 6				-- The exponent for the acceleration curve; Plot "1-x^[this value]" to see how the acceleration is affected
ENT.BrakeDeceleration = 600			-- Deceleration in units/s per second when you hold the breaks
ENT.IdleDeceleration = 100			-- Deceleration in units/s per second when you do not hold down the throttle

-- Steering
ENT.MaxSteer = 45 					-- Maximum angle the car can steer as a baseline
ENT.FastSteerSpeed = 600			-- The speed at which the car switches to a smaller steering fraction
ENT.FastSteerFraction = 0.75		-- The fraction of steering the car can do at high speeds
ENT.SteerRate = 3 					-- Angles per second when holding a steer key
ENT.ReturnSteerRate = 8 			-- Angles per second the car returns to neutral when not holding a steer key

-- Boost
ENT.MaxBoostSpeed = 2400			-- The max speed at which the car can drive in Boost mode
ENT.BoostAcceleration = 400			-- The bonus (flat) acceleration added when boosting
ENT.BoostBrakeForce = 1000			-- A bonus (flat) acceleration that is added when boosting forward while the car is going backwards. This stacks on top of the car's ENT.BrakeDeceleration force
ENT.MaxBoostTime = 5				-- The max amount of time in seconds you can boost with a full boost bar
ENT.BoostRecoveryTime = 10			-- The amount of time in seconds it takes to recover a full boost bar
ENT.BoostRecoveryDelay = 2			-- The delay after boosting at which regeneration begins

--[[---------------------------------------------------------------------------
-- Extra Forces & Maneuverability
-----------------------------------------------------------------------------]]

-- Driving
ENT.WheelGlueForce = 600 			-- An extra force that pushes the wheels down on the ground when they are touching the ground. This is akin to "AddGravity" in vehicle scripts which adds stability
ENT.AntiWobbleDamping = 0.75		-- The amount of dampening that will be applied on the car body's angular velocity when it is on the ground
ENT.SteerDamping = 0.015			-- Dampens the rotation of the car body's yaw by this amount proportional to speed
ENT.SteerSideForce = 2.0			-- An extra force on the body of the car applied when steering; This is multiplied by the steer and forward velocity

-- Stepping-related
ENT.MaxStepHeight = 18				-- Similar to players on stairs, this is a step height that allows the car and wheels to "teleport" above ledges within this height, whenever they impact them. As this depends on impact, it will still have a hit to speed
ENT.RampTiltLiftForce = 7500		-- An amount of force applied to the front wheels when the user presses [CTRL]. This helps with getting up over stairs or ledges
ENT.MaxRampTiltDuration = 1			-- How long max the user can hold Ctrl to continuously apply the force
ENT.RampTiltCooldown = 1			-- The cooldown on using the Wheelie force
ENT.MaxStepHeightRampTilt = 36		-- This value replace MaxStepHeight during any Ramp Tilt; This allows the car to pass much higher obstacles with [CTRL]

-- Drifting
ENT.DriftBeginDot = 0.5				-- The Dot Product (of velocity to the side direction) at which the car loses traction and begins drifting
ENT.DriftRecoverDot = 0.25			-- The Dot Product at which the car regains traction and stops drifting
ENT.MinimumDriftSpeed = 50			-- The car will also recover from drifting if it falls below this forward speed
ENT.DriftFriction = 0				-- The amount of sideways force proportional to speed which the car is slowed down when drifting
ENT.DriftSteerSideForce = 0.5		-- Similar to SteerSideForce, this affects the car when drifting
ENT.DriftSteerRotationForce = 2.5	-- Similar to above, but for the rotation of the car. Increasing this lets you steer the car more while drifting
ENT.DriftSteerDamping = 0.01		-- Dampens the steering of the car while drifting proportional to speed by this amount
ENT.AntiDriftForce = 50				-- When the car is *NOT* drifting, this force proportional to sideways speed pushes against the drift side to stabilize the car and keep it on track

ENT.DriftBoostCorrectionForce = 5	-- When the car is boosting while drifting, this force is applied against the drift to correct its course more strongly back to forward
ENT.DriftBoostConversionForce = 2	-- The ratio of sideways speed converted into forward force when boosting during a drift. This will cause the car to seem like it maintains some of the drift speed going into a boost correction

-- Aerial
ENT.AerialControlPitch = 2000 		-- Angular force that you can push the car's pitch with using throttle in midair
ENT.AerialControlYaw = 2000 		-- Angular force that you can push the car's direction with using steering in midair
ENT.AerialKeepUprightForce = 10		-- Angular force applied to the car proportional to its distance from being upright
ENT.AerialDampen = 10				-- A dampening force applied to the angular velocity of the vehicle in midair

-- Upside-down
ENT.UpsideDownControl = 800			-- Same as the aerial control, but for when the car is upside-down


--[[---------------------------------------------------------------------------
-- Sound Data
-----------------------------------------------------------------------------]]
--[[ Sounds to test
	-- Engine
	"driveandseek/renault_r5/sonvsp-renaultjmj.wav" 			1/10
	"driveandseek/renault_r5/r5_electric_engine.wav"			3/10
	"driveandseek/renault_r5/r5_electric_engine_test.wav"		6/10
	"driveandseek/renault_r5/r5_electric_engine_test2.wav"		7/10
	"driveandseek/renault_r5/r5_electric_engine_test3.wav"		2/10
	"thrusters/rocket00.wav"									1/10
	"thrusters/hover00.wav"										1/10
	"thrusters/hover02.wav"										1/10
	"vehicles/apc/apc_cruise_loop3.wav"							6/10
	"vehicles/apc/apc_idle1.wav"								7/10
	"ambient/machines/city_ventpump_loop1.wav"					7/10
	"ambient/machines/combine_shield_loop3.wav"					6/10
	"ambient/machines/lab_loop1.wav"							8/10
	"ambient/machines/machine6.wav"								5/10
	"ambient/machines/thumper_amb.wav"							9/10
	"ambient/machines/train_idle.wav"							7/10
	"ambient/machines/wall_loop1.wav"							7/10

	-- Drifting
	"sfx/skidding.wav"
	"vehicles/v8/skid_highfriction.wav"
	"vehicles/v8/skid_lowfriction.wav"
	"vehicles/v8/skid_normalfriction.wav"
	"driveandseek/renault_r5/tireskid.wav"
	"driveandseek/renault_r5/tire_skid_loop.wav"

	-- Boosting
	"thrusters/rocket01.wav"
	"thrusters/rocket02.wav"
	"thrusters/rocket03.wav"
	"thrusters/rocket04.wav"
	"thrusters/hover01.wav"
	"vehicles/v8/v8_turbo_on_loop1.wav"

	-- Impacts
	"vehicles/v8/vehicle_impact_[heavy/medium][1-4].wav"
	"vehicles/v8/vehicle_rollover[1-2].wav"
]]

ENT.SoundLevel = 70												-- The sound level for the sounds below

-- [Engine] The sound that plays from the engine while the car is driving. This must be a looping file, and will be pitch-shifted according to speed
ENT.EngineSound = "driveandseek/renault_r5/r5_electric_engine.wav"
ENT.EngineSoundVolume = 1										-- The volume of the engine sound
ENT.EngineSoundPitch = 30										-- The base pitch the engine sound will play at at 0 speed
ENT.EngineSoundPitchSpeedGain = 150								-- The extra pitch gained (when the car is driving at or above MaxSpeed) - Note, this can go higher if you exceed this speed
ENT.EngineSoundFadeInTime = 0.5									-- The amount of time it takes for the sound to fade in and out when starting or stopping the vehicle
ENT.EngineSoundFadeOutTime = 1									-- The amount of time it takes for the sound to fade in and out when starting or stopping the vehicle

----------------------------------------------------------------------------------------------------------------------------------------------
-- NOTE: Each of the properties above can be repeated for each of the sound types: "Engine", "Boost", "Drift", and "Driving"				--
-- For example, "ENT.BoostSoundPitchSpeedGain" etc. All that are not defined will have default values. For example, default pitch is 100.	--
-- Default volume is 1. Default fade times are 0.																							--
-- Defining no sound will make all the logic not calculate for this particular sound.														--
----------------------------------------------------------------------------------------------------------------------------------------------

-- [Boost] The sound that plays when boosting. Note that the pitch of the Engine sound already increases with boosted speeds, so this is an optional sound
ENT.BoostSound = nil
ENT.BoostSoundPitch = 30
ENT.BoostSoundPitchSpeedGain = 150
ENT.BoostSoundFadeOutTime = 0.25

-- [Drift] The sound that plays when the car is drifting
ENT.DriftSound = "driveandseek/renault_r5/tireskid.wav"
ENT.DriftFadeInTime = 0.25
ENT.DriftFadeOutTime = 0.5


--[[---------------------------------------------------------------------------
-- Driver Sounds
-- Only audible to the player who is driving the car
--		EnterSound: Played when a player spawns inside the car (or enters it by any means)
--		EngineOnSound: Played when the engine is turned on. For Drivers, this is at round start. For Seekers, this is when headstart is over
--		EngineffSound: Played when the engine is turned off. For Seekers, this plays at round start. Whenever an engine is frozen, this will also play
-----------------------------------------------------------------------------]]

ENT.EngineOnSound = "driveandseek/renault_r5/renault_neoretro_welcome.wav"
ENT.EngineOnSoundVolume = 0.75

--[[---------------------------------------------------------------------------
-- Physics Sounds
-- Played whenever the car crashes into things
-- These are emitted with ENTITY:EmitSound(), and thus they work with sound.Add sounds
-----------------------------------------------------------------------------]]

ENT.CollisionSounds_Body_Soft = {"MetalVehicle.ImpactSoft"}
ENT.CollisionSounds_Body_Heavy = {"MetalVehicle.ImpactHard"}

ENT.CollisionSounds_Tire_Soft = {"Rubber_Tire.ImpactSoft"}
ENT.CollisionSounds_Tire_Heavy = {"Rubber_Tire.ImpactHard"}

--[[---------------------------------------------------------------------------
-- Lights information
-- This uses SubMaterials to overwrite the materials of the car to match the lighting
-- This only needs to be client-sided.
-- If you need other functionality, overwrite ENT:LightsThink()
-----------------------------------------------------------------------------]]
if CLIENT then

	

	ENT.CarOnMaterials = {[5] = "models/driveandseek/renault_r5/r5_light_white_on"} -- Whenever the car turns on, these materials are set. All non-specified are defaults
	ENT.CarOffMaterials = nil -- We have no off lights (they all just revert to default)

	-- Priotitized conditional lighting: 1 = Brake, 2 = Reverse, 3 = Headlights
	-- This is prioritized, meaning that the lower-number conditions will always overwrite the higher number ones; E.g. if both "Brake" and "Headlights" affect the same texture, "Brake" will always take priority
	-- Only material indexes specified in any of these keys are checked for updates
	ENT.LightSubMaterials = {
		[1] = {[6] = "models/driveandseek/renault_r5/r5_light_back_braking", [8] = "models/driveandseek/renault_r5/r5_light_brake_on"},
		[2] = {[4] = "models/driveandseek/renault_r5/r5_light_white_on"},
		[3] = {[9] = "models/driveandseek/renault_r5/r5_light_white_on", [6] = "models/driveandseek/renault_r5/r5_light_back_on"} -- This condition happens last, but it also manages the same light texture as the Brake light does. But Brake is prioritized higher, so it will always be on top
	}
end

--[[---------------------------------------------------------------------------
-- Headlights
-- This gives the car parented env_projectedtexture entities that toggle on and off with F
-- A sprite is also drawn on clientside at these positions if the Headlights is on
-----------------------------------------------------------------------------]]

-- Set this to give the car Flashlight functionality. This is essentially toggleable Headlights, that the player can toggle with F. You do not need a Headlights sub material for this to work, and vice-versa
-- Each entry in the table is a projected texture created. Be careful with the Shadows property, as it can drastically decrease the framerate and there is a limit of 8 across the whole map!
-- Here's some effects from Sandbox' Lamp tool you can try if you don't know what to go for
-- "effects/flashlight001"
-- "effects/flashlight/hard"
-- "effects/flashlight/soft"
-- "effects/flashlight/square"

if SERVER then
	-- Server-side, we use information to create env_projectedtexture entities to act as flashlights for the car
	ENT.Headlights = {
		[1] = {
			Pos = Vector(90, 32, -13),			-- The local position relative to the car where this light exists
			Ang = Angle(0,0,0),					-- The local angle where the light points
			Texture = "effects/flashlight001",	-- The texture of the projected texture
			Brightness = 3,					-- The brightness
			Color = color_white,				-- The color
			FarZ = 1000,						-- How far the light reaches before it fades out
			FOV = 90,							-- How wide an angle the light has
			Shadows = false,
		},

		[2] = {
			Pos = Vector(90, -32, -13),
			Ang = Angle(0,0,0),
			Texture = "effects/flashlight001",
			Brightness = 3,
			Color = color_white,
			FarZ = 1000,
			FOV = 90,
			Shadows = false,
		},
	}
else
	-- On client, we use it to draw sprites when looking at the light
	-- These don't technically have to match the server lights, and this can save some performance!
	ENT.Headlights = {
		[1] = {
			Pos = Vector(85, 28, 3),			-- The local position relative to the car where the sprite should exist
			Ang = Angle(0,0,0),					-- The direction the light has
			Size = 130,							-- The size of the sprite, at 0 distance
			SizeDist = 0.65,					-- The amount which the sprite gets bigger based on distance
			Alpha = 1,							-- Scales the alpha by this amount
			Color = Color(255,255,255)			-- The color of the sprite. IT IS IMPORTANT HERE that you make a NEW COPY: **DO NOT USE color_white OR OTHER GLOBALS**. This is because this color will be modified during render!
		},
		[2] = {
			Pos = Vector(85, -28, 3),
			Ang = Angle(0,0,0),
			Size = 130,
			SizeDist = 0.65,
			Alpha = 1,
			Color = Color(255,255,255)
		},
	}
end