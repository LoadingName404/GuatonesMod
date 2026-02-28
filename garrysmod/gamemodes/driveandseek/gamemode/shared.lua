GM.Name = "// DR5VE & SEEK //"
GM.Author = "Zet0r"
GM.Email = "N/A"
GM.Website = "https://youtube.com/@Zet0r"

--[[		THINGS TO DO		--
	
	✓ 	 = Done
	-	 = Not Done
	?	 = Needs Testing
	X	 = Decided not to implement
	/	 = Couldn't do
	*	 = Partially done

	Submission Ready:
	✓	Round System
	✓	Car spawning (including spawn angles)
		X Some way to detect small indoor areas, and spawn players elsewhere (maybe using navmesh?)
	✓	Car construction (wheels, joints, rigs...)
	✓	Driving mechanics
		✓	Forward/Backward
		✓	Turning
		✓	Handbrake/Drifting
		✓	Boost
		✓	Driving mechanic improvements:
			✓	Smaller steering at high speeds
			✓	Lower acceleration, higher max speed (so it can basically keep climbing)
			✓	Acceleration power curve, so it accelerates faster early, slower later
			✓	Better high-speed turning
			✓	Staircase/Bump handling (maybe traces with SetPos to go up?)
			✓	Less skidding some way, increase traction. Maybe some skidding detection, which requires going above a certain threshold?
			✓	Good aerial control
		✓	Proper CalcView-based thirdperson
			X	Some way to free the rotation of the camera from the car's pitch? It's awkward to control when upside-down
	✓	Headstart
	✓	Upside-Down/Stuck recovery
	✓	Suicide/Cheese handling
	✓	Sounds
		✓	Engine
		✓	Drifting
		✓	Boosting
		X	Headstart (Engine off? Revving sound?)
	✓	HUD
		✓	Team
		✓	Speedometer
		✓	Boost meter
		✓	Timer
		✓	Scoreboard
		✓	Victory screens?
	✓	Third person camera
	✓	Specific Renault Car
	✓	Multiplayer Testing
	✓	Spawning Anti-Stuck (for maps with spawnpoints really close)
	✓	Icon & Menu
	
	Extra Features/Ideas
	X	Anti-hiding mechanics if someone sits still too long?
	-	Spectating?
	-	Engine shutoff when caught (mini individual "headstart")
	-	Powerups?
	-	Slipstream mechanics? (Could help Seekers catch up without giving them higher speed)
	-	Miniature mode? Could make more maps compatible by using regular player-sized hitboxes
	-	Exiting vehicle temporarily and allow you to teleport the location of the vehicle to a spot, as a means to unstuck and move through tight corridors?
	-	Killfeed? (Catch feed)
	✓	Last player standing sound + effect?


	
	Bugs/Changes from quick test:
	✓	Client-related (Unstuck, Firstperson) ConVars do not exist on clients other than server host, thus causing errors in rendering
	✓	New players joining fall out of the world <-- This turns out to be more about the double spawning (see below)
		✓	Fix double-spawning causing players to fall out of the world
	✓ Players double-spawning if their spawning triggers a round restart (such as 2nd player joining)
	✓ You can leave the car
	✓ Bootup sound needs to be lower volume
	✓ Bootup sound plays even for seekers whose cars are disabled
	/ Can we do something about wheels "gluing" to walls?
	✓ We need a respawn button, at the very least for seekers
	✓ Collision tags happen "early"? Can we check to make sure it won't do that, or at least appear like it's not?
	/ Collision tags don't always happen if you hit on the side (such as on the wheels)
	✓ Physics freezing when SetPosAngLinked should wake it
	✓ Unstuck doesn't work if time is set to 0
	✓ Change keybind of toggling thirdperson when toggling is allowed (Ctrl is already used for hop) - IT IS NOW IN_WALK (Alt)
	✓ Slow staircase possible? Maybe add a bit of speed if Throttle is held when speed is near-zero. You can boost up staircases pretty well
	X Add a horn
	✓ Boost should add an increase to braking and near-zero acceleration
	✓ Hop direction should be based on throttle direction
	✓ Seekers that are frozen should not be able to tag
	X Seekers could be blinded with a short-distance blind (black fog)?
	X When a Seeker's engine is disabled, it should show a timer on the screen for how long (If we disable engines upon respawn)
		✓	Instead, just display this timer for Seekers whenever the round is in HEADSTART state (Mid-round freezes should not be displayed)
	✓	Car controls should only work if you are actually in the car
	✓	Custom playermodel convar (disabled = Citizen models)
	✓	Last driver standing sound
	✓	Improved staircase handling/detection

	?	(Model)
		✓	New car model textures need to reference "driveandseek" instead of "cchase"
		?	Grey edges on model (perhaps something with the albedo/phong?)
		✓	Physics collision model should be a little bit more generous on the front for colliding with stairs


	First playtest:
		Maps to consider:
		✓	gm_goldencity_v2 (~8 players)
		✓	gm_bigcity (~8 players)
		✓	gm_industrial_zone (~4-5 players)
		-	rp_southside (~6 players)
		-	rp_downtown_2020 (~6-8 players)

		(Too big/Problematic)
		X	rp_newexton2_v4h (~10+ players)
		X	rp_purelake (~8-10 players)
		X	gm_northbury_day (Spawns inside)

		Bugs:
		✓	Players spawning directly in each other can literally DIE
		✓	Seekers respawning after initial round can drive before headstart is over
		✓	Dying in any other round state than ROUND_ONGOING should not turn you seeker
		X	Players who are dead when the HEADSTART phase ends should automatically respawn
		✓	Jitter over time when playing on the same map for long
		✓	Free firstperson when spawned in firstperson and toggled off has the wrong camera distance
		✓	Thirdperson camera should ignore COLLISION_GROUP_INTERACTIVE_DEBRIS (to ignore other nocollided cars)
		✓	Players don't have their shirt colors set on the first respawn

		Changes:
		✓	We need names when looking at players to see them
		✓	Stronger Pitch force when in midair, but scales up over longer time
		✓	Need a way to fix dislocated wheels (maybe R even when not upside down?)
		✓	Prompt to respawn when dead
		✓	We NEED a "nearest driver" ping ability
		✓	Car wobbly in turns
		✓	R Unstuck hint only to appear when actually upside-down, even though you can use it rightside-up
		✓	Any player can respawn during WAITING or HEADSTART round states
		✓	Language implementation

	Post-Playtest, preparing for final version:
		✓	Set ConVar default values
		✓	Add more ConVars to the main menu selection
		✓	Add hint to use Sonar Ping the first time you're in a match
		✓	Slightly reduce Respawn prompts fade-in time
		✓	Flashlight! (Headlights)
		✓	Control lights on car depending on driving state
		✓	Detect/prevent wobbly cars to better make them sleep?
		✓	Rename and verify the correct sound files for the car's engine
		✓	Move new materials into addon, and remove old ones
		X	Language files to be AddCSLuaFile'd
		X	Ability to turn your car off yourself?
		X	Storing last non-stuck position as you're driving, for Unstuck to revert to if there is no space in the spot you're stuck in
		X	ConVar to kill players who submerge too deep into water? This can make maps with large areas of water (such as islands) become out of bounds
			X	Additional option: Make water teleport you back instead after a short delay and/or make it kill the engine and then Unstuck reverts back up there
		✓	Update main menu logo and icon
		✓	Ping to give a different indicator when very close by?

		


	Final Playtest:
		?	Player Avatars on name above heads
		✓	Adjust name above head angle so it fits more with the slightly more downward angle of the third person camera
		✓	Scale names above heads on distance a little bit
		✓	Make third person camera better when upside down?? (We did it!)
		✓	Fix maps where spawns are awful (rp_southside, half in the fence)
		✓	Fix some maps where too many entities exist momentarily during cleanup (rp_southside)
		✓	Protect HUD from erroring if you have no car
		✓	Fix stair hopping over pipes not working properly (e.g. gm_industrial_zone)
		✓	Improve stair hopping by separating non-Ctrl from Ctrl (Non-Ctrl = Ledge, Ctrl = Ramp)
		✓	Improve stair hopping when sliding sideways into sidewalks
		✓	Prevent stair hopping when driving too sideways to it (where the wheel just shoots down into the floor)
		✓	New players joining as Drivers during Headstart
		✓	Flip ping color so it's more clear it's pointing to the opposite team

		✓	Allow Language files to be able to be loaded as non-lua (so that clients can load local files)
		✓	Fix Boosting not depending on ConVars but instead of vehicle specs
		✓	Rename Unstuck to Recover
		✓	Make Recover also able to recover lost or broken wheels
		✓	Make Recover text only appear if EITHER stuck upside-down, or standing still WHILE THROTTLING
		✓	Look into fixing glueing to walls, if possible, perhaps via Friction Snapshots instead or collision detections?
		✓	Workshop Screenshots, title, thumbnail
		✓	Tutorial video for installation & hosting

	Post-Release: v1.1
		✓	Oxygen meter for underwater
		✓	Fix eyevec for names over head being wrong due to the rotation
		/	Make camera no longer depend on car's pitch *at all*? It's a bit weird in bumpy terrain (gm_boreas example)
		?	Fix error related to clientside BoostTime variables being nil due to faulty networking?
				[] gamemodes/driveandseek/gamemode/driving.lua:101: attempt to perform arithmetic on field 'BoostToggleTime' (a nil value)
					1. CalcBoost - gamemodes/driveandseek/gamemode/driving.lua:101
					2. StartCommand - gamemodes/driveandseek/entities/entities/drs_car_base/controls.lua:23
					3. unknown - gamemodes/driveandseek/gamemode/driving.lua:16 (x35)
		✓	Change some default ConVar values
		✓	Vehicle PlayerLeaveVehicle & PlayerEnteredVehicle hooks
		✓	Vehicle shuts down when the player leaves the vehicle
		✓	Slightly improved ledge stepping over small ledges

]]

-- ConVars
if SERVER then

	-- Round timers
	if not ConVarExists("drs_headstart_time") then CreateConVar("drs_headstart_time", 15, FCVAR_NOTIFY, "The amount of time in which the first Seeker will be unable to move (seconds).") end
	if not ConVarExists("drs_timelimit") then CreateConVar("drs_timelimit", 240, FCVAR_NOTIFY, "The time limit of a round, after which all remaining Drivers will win (seconds).") end
	if not ConVarExists("drs_postround_time") then CreateConVar("drs_postround_time", 10, FCVAR_NOTIFY, "How long time passes after a round finishes, before the next one begins (seconds).") end

	-- Boost values
	if not ConVarExists("drs_boost_time") then CreateConVar("drs_boost_time", 5, FCVAR_NOTIFY, "The max amount of time that vehicles can Boost (seconds).") end
	if not ConVarExists("drs_boost_recharge_rate") then CreateConVar("drs_boost_recharge_rate", 0.5, FCVAR_NOTIFY, "How fast Boost recharges when not in use. Measured as a multiplier of the max Boost time.") end
	if not ConVarExists("drs_boost_recharge_delay") then CreateConVar("drs_boost_recharge_delay", 2, FCVAR_NOTIFY, "The delay after using Boost, at which the Boost-meter begins to recharge (seconds).") end

	-- Gameplay mechanics
	--if not ConVarExists("drs_minimum_speed_to_tag") then CreateConVar("drs_minimum_speed_to_tag", 0, FCVAR_NOTIFY, "The minimum speed at which Seekers must collide with Drivers to catch them (units/s). Set to 0 to make any touch catch.") end
	--if not ConVarExists("drs_caught_engine_shutdown_time") then CreateConVar("drs_caught_engine_shutdown_time", 0, FCVAR_NOTIFY, "The amount of time of which new Seekers will be unable to drive after being caught (seconds). Set to 0 to disable.") end

	-- Cosmetic
	if not ConVarExists("drs_allow_custom_playermodels") then CreateConVar("drs_allow_custom_playermodels", 1, FCVAR_NONE, "Whether to spawn players using their own Sandbox playermodel. If set to 0, all players will spawn as random Citizen characters.") end
end

-- Recovery
if not ConVarExists("drs_recover_delay") then CreateConVar("drs_recover_delay", 1, {FCVAR_NOTIFY, FCVAR_REPLICATED, FCVAR_ARCHIVE}, "How long you must hold [RELOAD] to Recover when the vehicle is still. Set to 0 for instant, set to -1 to disable the ability to Recover.") end
if not ConVarExists("drs_firstperson") then CreateConVar("drs_firstperson", 0, {FCVAR_NOTIFY, FCVAR_REPLICATED}, "Whether the game is played in First Person or Third Person. 0 = Third Person, 1 = First Person, 2 = Free to choose (ALT to toggle).") end

-- Ping settings
if not ConVarExists("drs_ping_cooldown") then CreateConVar("drs_ping_cooldown", 5, {FCVAR_NOTIFY, FCVAR_REPLICATED}, "The cooldown between players being able to Ping [RMB]. If set to 0, this power is disabled.") end
if not ConVarExists("drs_ping_close_distance") then CreateConVar("drs_ping_close_distance", 2500, {FCVAR_NOTIFY, FCVAR_REPLICATED}, "How close players can get to their ping target before the directional arrows fade into rings (units). Set to 0 to always have directional arrows, set to -1 to always have rings.") end

-- Oxygen
if not ConVarExists("drs_underwater_time") then CreateConVar("drs_underwater_time", 10, {FCVAR_NOTIFY, FCVAR_REPLICATED}, "How long time a player can remain underwater before drowning (seconds). Set to 0 to instantly start drowning. Set to -1 for infinite time.") end


-- Team info
TEAM_DRIVERS = 1
TEAM_SEEKERS = 2

--[[
	R5 Colors:
	Color(246,199,68)
	Color(64,144,79)
	Color(49,51,72)
	Color(255,255,255)
	Color(20,20,20)
]]

team.SetUp(TEAM_SEEKERS, "Seekers", Color(246,199,68), false)
team.SetUp(TEAM_DRIVERS, "Drivers", Color(64,144,79), false)

-- Round state enums
ROUND_WAITING = 0
ROUND_HEADSTART = 1
ROUND_ONGOING = 2
ROUND_POSTROUND = 3

-- Initial state
GM.RoundState = GM.RoundState or ROUND_WAITING

-- Round win reasons (0-1) = Drivers win, (2-3) = Seekers win
WIN_TIMESUP = 0
WIN_SEEKERSABANDON = 1
WIN_DRIVERSCAUGHT = 2
WIN_DRIVERSABANDON = 3

-- Set the class of vehicle the gamemode will use
GM.VehicleClass = "drs_car_r5"