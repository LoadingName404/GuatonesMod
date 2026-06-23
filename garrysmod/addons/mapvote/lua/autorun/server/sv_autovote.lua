util.AddNetworkString( "PSY_mapvote_getGamemodeTimeLimit" )
util.AddNetworkString("mapvote_removeHUD")
if not ConVarExists("mapvote_debug") then CreateConVar( "mapvote_debug", "0", {FCVAR_ARCHIVE,FCVAR_USERINFO}, "Activate Debug Mode to receive Table Contents" ) end
local function doDebug(text)
	if GetConVar("mapvote_debug"):GetBool() then
		print(text)
	end
end


if not PMapVote then PMapVote = {} end
PMapVote.extendGamemodeBlacklist = {
	"zombiesurvival",
	"screenhack",
	"horde"
}
hook.Add( "Initialize", "AutoMapVote", function()
	for k,v in ipairs(engine.GetGamemodes()) do
		if v.name == GAMEMODE_NAME then
			PMapVote.GamemodeTitle = v.title
			PMapVote.GamemodeName = v.name
			break
		end
	end
	-- if GAMEMODE_NAME == "prop_hunt" then
		-- hook.Add("InitPostEntity", "X2ZCompat", function()
			-- RunConsoleCommand("ph_enable_mapvote", "0")
			-- RunConsoleCommand("ph_use_custom_mapvote", "1")
			-- RunConsoleCommand("ph_custom_mv_func", "PMapVote.Start()")
			-- RunConsoleCommand("ph_custom_mv_concmd", "mapvote")
			-- print("X2Z Compatibility applied by default")
		-- end)

	-- end
	
	local mapvote_autovote = 
	{
		["laststand2"] = {["convarName"] = "mapvote_lst_maxrounds", ["convarValue"] = "1",["hookName"] = "MapChange"},
		["screenhack"] = {["convarName"] = "mapvote_sc_maxrounds", ["convarValue"] = "3", ["hookName"] = "SC_RoundEnd"},
		["amongus"] = {["convarName"] = "mapvote_au_maxrounds", ["convarValue"] = "3", ["hookName"] = "GMAU GameEnd"},
		["guesswho"] = {["convarName"] = "mapvote_gw_maxrounds", ["convarValue"] = "6", ["hookName"] = "GWPostRound"},
		["hideandseek"] = {["convarName"] = "mapvote_hns_maxrounds", ["convarValue"] = "6", ["hookName"] = "HASVotemapStart"},
		["bugboys"] = {["convarName"] = "mapvote_bb_maxrounds", ["convarValue"] = "1", ["hookName"] = "GameRestart"},
		["basebuild"] = {["convarName"] = "mapvote_baseb_maxrounds", ["convarValue"] = "1", ["hookName"] = "round.End"},
		["zombiesurvival"] = {["convarName"] = "mapvote_zombiesurvival_maxrounds", ["convarValue"] = "3", ["hookName"] = "EndRound"},
		["melonbomber"] = {["convarName"] = "mapvote_melonbomber_maxrounds", ["convarValue"] = "8", ["hookName"] = "OnEndRound"},
		["prop_hunt"] = {["convarName"] = "mapvote_prophunt_maxrounds", ["convarValue"] = "8", ["hookName"] = "PH_RoundStart"}, --"OnRoundEnd" old value
		["g-surf"] = {["convarName"] = "mapvote_g-surf_maxtime", ["convarValue"] = "1200", ["hookName"] = nil},
		["tileman"] = {["convarName"] = "mapvote_tileman_maxtime", ["convarValue"] = "1200", ["hookName"] = nil},
		["elevator"] = {["convarName"] = "mapvote_elevator_maxtime", ["convarValue"] = "1800", ["hookName"] = nil},
		["murder"] = {["convarName"] = "mapvote_murder_maxrounds", ["convarValue"] = "8", ["hookName"] = "OnEndRound"},
		["homicide_modded"] = {["convarName"] = "mapvote_homicide_modded_maxrounds", ["convarValue"] = "8", ["hookName"] = "StartNewRound"},
		["homicide"] = {["convarName"] = "mapvote_homicide_maxrounds", ["convarValue"] = "8", ["hookName"] = "StartNewRound"},
		["hl2mp"] = {["convarName"] = "mapvote_halflife_deathmatch_maxrounds", ["convarValue"] = "2", ["hookName"] = "StartRound"},
		["thehiddenirisedition"] = {["convarName"] = "mapvote_thehiddeniris_maxrounds", ["convarValue"] = "8", ["hookName"] = "GAME_StartRound"},
		["terrortown"] = {["convarName"] = "mapvote_terrortown_maxrounds", ["convarValue"] = "6", ["hookName"] = "CheckForMapSwitch"}
		--["horde"] = {["convarName"] = "mapvote_horde_maxrounds", ["convarValue"] = "3", ["hookName"] = "HORDE:GameEnd"}
	}


	for k,v in pairs(mapvote_autovote) do
		if !ConVarExists(v.convarName) then 
			CreateConVar( v.convarName, v.convarValue, {FCVAR_ARCHIVE,FCVAR_NOTIFY}, "Set round limit before mapvote" )
		end
		if mapvote_autovote[k] then
			mapvote_autovote[k].convarValue = GetConVar(v.convarName):GetString()
			cvars.AddChangeCallback(v.convarName, function(name, value_old, value_new)
				mapvote_autovote[k].convarValue = value_new
			end)
		end
	end


	util.AddNetworkString( "PSY_mapvote_offerGamemodeTimeLimit")
	if GAMEMODE_NAME != "terrortown" then
		if mapvote_autovote[GAMEMODE_NAME] ~= nil and mapvote_autovote[GAMEMODE_NAME]["hookName"] ~= nil and tonumber(mapvote_autovote[GAMEMODE_NAME]["convarValue"]) > 0 then
			local currentRound = 0
			
			function StartupMapVote()
				if GetConVar(mapvote_autovote[GAMEMODE_NAME]["convarName"]):GetInt() <= 0 then return end
				currentRound = currentRound + 1
				if currentRound >= GetConVar(mapvote_autovote[GAMEMODE_NAME]["convarName"]):GetInt() then
					PMapVote.Start()
					currentRound = 0
					return
				end
			end
			hook.Add(mapvote_autovote[GAMEMODE_NAME]["hookName"], GAMEMODE_NAME.."Mapvote", StartupMapVote)
			
		elseif (mapvote_autovote[GAMEMODE_NAME] ~= nil and mapvote_autovote[GAMEMODE_NAME]["hookName"] == nil and tonumber(mapvote_autovote[GAMEMODE_NAME]["convarValue"]) > 0) then --(mapvote_autovote[GAMEMODE_NAME] == nil) or 
			function PMapVote.StartGamemodeTimer()
				local originalGamemodeTimeLimit = tonumber(mapvote_autovote[GAMEMODE_NAME] and mapvote_autovote[GAMEMODE_NAME]["convarValue"] or 1200)
				local timelimit = originalGamemodeTimeLimit
				if timelimit == 0 then return end
				timer.Create("GamemodeTimeLimitTimer", 1, 0, function()
					timelimit = timelimit - 1
					if timelimit <= 0 then timer.Stop("GamemodeTimeLimitTimer") PMapVote.Start() timelimit = originalGamemodeTimeLimit end
				end)
				net.Start("PSY_mapvote_offerGamemodeTimeLimit")
					net.WriteInt(timelimit,15)
				net.Broadcast()
				
				net.Receive("PSY_mapvote_getGamemodeTimeLimit", function(len, ply) 
					net.Start("PSY_mapvote_offerGamemodeTimeLimit")
						net.WriteInt(timelimit,15)
					net.Send(ply)
				end)
			end
			PMapVote.StartGamemodeTimer()
		end
	end
	
	
	util.AddNetworkString( "mapvote_changeConVar" )
	util.AddNetworkString( "mapvote_offerGUIConVars" )
	util.AddNetworkString( "mapvote_requestGUIConVars" )
	
	net.Receive("mapvote_changeConVar", function(len,ply)
		if not ply:IsAdmin() then return end
		local _name = net.ReadString()
		local _value = net.ReadString()
		GetConVar(_name):SetString(_value)
	end)

	net.Receive("mapvote_requestGUIConVars", function(len,ply)
		if not ply:IsAdmin() then return end
		net.Start("mapvote_offerGUIConVars")
			net.WriteTable(mapvote_autovote)
		net.Send(ply)
	end)

	if PMapVote.GamemodeName == "terrortown" then
		
		if PMapVote.GamemodeTitle == "Trouble in Terrorist Town" then
			local ttt_time_per_round = 12
			
			-- cvars.AddChangeCallback("mapvote_terrortown_maxrounds", function(name, value_old, value_new)
			-- 	if value_old == value_new then return end
			-- 	local added_rounds = tonumber(value_new) - value_old
			-- 	SetGlobalInt( "ttt_rounds_left", math.max(0, GetGlobalInt("ttt_rounds_left") + added_rounds ) )
			-- 	SetGlobalInt( "ttt_round_limit", tonumber(value_new) ) 
			-- 	SetGlobalInt( "ttt_time_limit_minutes", math.max(0, GetGlobalInt("ttt_time_limit_minutes", 75) + (added_rounds * ttt_time_per_round) ) )
			-- 	GetConVar("ttt_time_limit_minutes"):SetString(math.max(0, GetGlobalInt("ttt_time_limit_minutes", 75) + (added_rounds * ttt_time_per_round) ))
			-- end)

			-- cvars.AddChangeCallback("ttt_round_limit", function(name, value_old, value_new)
			-- 	for i, ply in pairs( player.GetHumans() ) do
			-- 		ply:ChatPrint( "[Perfect MapVote] ttt_round_limit was modified but is ignored. If you wanna change the round limit open up the mapvote menu with chat command !mvmenu>Round Limits and change the value for TTT." )
			-- 	end
			-- end)

			-- cvars.AddChangeCallback("ttt_time_limit_minutes", function(name, value_old, value_new)
			-- 	for i, ply in pairs( player.GetHumans() ) do
			-- 		ply:ChatPrint( "[Perfect MapVote] ttt_time_limit_minutes was modified but is ignored. If you wanna change the round limit open up the mapvote menu with chat command !mvmenu>Round Limits and change the value for TTT." )
			-- 	end
			-- end)

			hook.Add("PlayerConnect", "TTTHOOK", function()
				SetGlobalInt( "ttt_rounds_left", GetConVar("mapvote_terrortown_maxrounds"):GetInt() )
					GetConVar("ttt_round_limit"):SetInt(GetConVar("mapvote_terrortown_maxrounds"):GetInt())
				ttt_time_per_round=GetConVar("ttt_time_limit_minutes"):GetInt() / GetConVar("ttt_round_limit"):GetInt()
				SetGlobalInt( "ttt_time_limit_minutes", GetGlobalInt( "ttt_rounds_left") * ttt_time_per_round )
					GetConVar("ttt_time_limit_minutes"):SetString(GetGlobalInt( "ttt_rounds_left") * ttt_time_per_round)
				hook.Remove("PlayerConnect","TTTHOOK")
			end)

			-- concommand.Add( "mapvote_x", function( ply, cmd, args )
			-- 	print( GetGlobalInt("ttt_time_limit_minutes") )
			-- end )
			
			function CheckForMapSwitch()
				local rounds_left = math.max(0, GetGlobalInt("ttt_rounds_left", 6) - 1 )
				SetGlobalInt("ttt_rounds_left", rounds_left)

				local time_left = math.max(0, (GetGlobalInt("ttt_time_limit_minutes") * 60) - CurTime())
				local switchmap = false
				local nextmap = string.upper(game.GetMapNext())
					
				if rounds_left <= 0 then
					LANG.Msg("limit_round", {mapname = nextmap})
					switchmap = true
				elseif time_left <= 0 then
					LANG.Msg("limit_time", {mapname = nextmap})
					switchmap = true
				end
				
				if switchmap then
					timer.Stop("prep2begin")
					timer.Stop("end2prep")
					timer.Stop("winchecker")
					PMapVote.Start()
				end
			end
		end

		if PMapVote.GamemodeTitle == "Trouble in Terrorist Town 2" then
			hook.Add("PlayerConnect", "TTT2HOOK", function()
					doDebug("ttt_time_limit_minutes initially is "..GetConVar( "ttt_time_limit_minutes" ):GetInt())
					doDebug("gameloop.GetRoundsLeft() initially is "..gameloop.GetRoundsLeft())

				local ttt_time_per_round = gameloop.GetLevelTimeLeft() / 60 / (gameloop.GetRoundsLeft() + 1)
					doDebug("ttt_time_per_round is calculated as "..ttt_time_per_round)

				GetConVar("ttt_round_limit"):SetInt(GetConVar("mapvote_terrortown_maxrounds"):GetInt())
				gameloop.SetRoundsLeft( GetConVar("mapvote_terrortown_maxrounds"):GetInt() - 1 )
					doDebug("gameloop.GetRoundsLeft is after mapvote override "..gameloop.GetRoundsLeft())

				GetConVar( "ttt_time_limit_minutes" ):SetString( (gameloop.GetRoundsLeft()+1) * ttt_time_per_round )
					doDebug("ttt_time_limit_minutes after mapvote override is "..GetConVar( "ttt_time_limit_minutes" ):GetInt())

				-- cvars.AddChangeCallback("mapvote_terrortown_maxrounds", function(name, value_old, value_new)
				-- 	if value_old == value_new then return end
				-- 	local added_rounds = tonumber(value_new) - value_old

				-- 	gameloop.SetRoundsLeft( gameloop.GetRoundsLeft() + added_rounds )
				-- 	GetConVar( "ttt_time_limit_minutes" ):SetString( (gameloop.GetLevelTimeLeft()/60 + added_rounds * ttt_time_per_round) )
				-- end)

				hook.Remove("PlayerConnect","TTT2HOOK")
			end)
				local function CheckForMapSwitch()
					local rounds_left = math.max(-1, gameloop.GetRoundsLeft() - 1 )
					gameloop.SetRoundsLeft(rounds_left)

					local time_left = gameloop.GetLevelTimeLeft()
					local switchmap = false
					local nextmap = string.upper(game.GetMapNext())
						
					if rounds_left < 0 then
						LANG.Msg("limit_round", {mapname = nextmap})
						switchmap = true
					elseif time_left <= 0 then
						LANG.Msg("limit_time", {mapname = nextmap})
						switchmap = true
					end
					
					if switchmap then
						gameloop.StopTimers()
						PMapVote.Start()
					end
				end

				function gameloop.CheckForMapSwitch()
					CheckForMapSwitch()
				end
				function gameloop.DecreaseRoundsLeft()
					return
				end
				
		end
	end

	if GAMEMODE_NAME == "deathrun" then
		if RTV then
			function RTV.Start()
				PMapVote.Start(nil, nil, nil, nil)
			end
		end
	end

	if GAMEMODE_NAME == "zombiesurvival" then
		function ShouldRestartRound()
			return true
		end
		function LoadNextMap()
			return nil
		end
	end

	if GAMEMODE_NAME == "horde" then
		hook.Add("InitPostEntity", "HordeHook1", function()
			function HORDE.VoteChangeMap() --prevent integrated RTV system
				return nil
			end

			HORDE.vote_remaining_time = 999999
			local oldGameEnd = HORDE.GameEnd

			function HORDE:GameEnd(status)
				timer.Simple(8, function() 
					net.Start("mapvote_removeHUD") --remove end screen summary
					net.Broadcast()
					timer.Simple(1, function() PMapVote.Start() end)
				end)

				timer.Simple(2, function()
					timer.Remove("Horde_MapVoteCountdown")
				end)

				return oldGameEnd(self, status)
			end
			
		end)
	end

	
	if GAMEMODE_NAME == "thehiddenirisedition" then
		hook.Add("InitPostEntity", "thehiddenhook", function()
			timer.Simple(10, function() --change variable after variable is initialized
				if ConVarExists("GAME_ROUND_MaxRounds") then 
					GetConVar("GAME_ROUND_MaxRounds"):SetFloat(99.0)
				end
				cvars.AddChangeCallback("GAME_ROUND_MaxRounds", function(name, value_old, value_new)
					if value_old == value_new then return end
					for i, ply in pairs( player.GetHumans() ) do
						ply:ChatPrint( "[Perfect MapVote] GAME_ROUND_MaxRounds was modified but is ignored. If you wanna change the round limit open up the mapvote menu with chat command !mvmenu and change the 'Round Limit' of this gamemode." )
					end
				end)
			end)
		end)
	end


end )


