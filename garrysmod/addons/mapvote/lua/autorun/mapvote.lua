PMapVote = {}
PMapVote.Config = {}
local allmaps = file.Find("maps/*.bsp", "GAME")

function PMapVote.HasExtraVotePower(ply)
    if ply:IsAdmin() and PMapVote.Config["AdminsHaveMoreVotePower"] == true then
		return true
	else 
		return false
	end
end

PMapVote.CurrentMaps = {}
PMapVote.Votes = {}

PMapVote.Allow = false

PMapVote.UPDATE_VOTE = 1
PMapVote.UPDATE_WIN = 3

PMapVote.mapPlayerLimitGamemodes = 
{
	["terrortown"] = "ttt_",
	["prop_hunt"] = "ph_,cs_,de_"
}

if SERVER then
	PMapVote.ConCommands = {}
	PMapVote.MetaData= {}
	local _randNum = math.random(1,3)

	PMapVote.DefaultMetaData = {
		--lastCssMapsSynchronization = nil,
		lastMapPlayerLimitSynchronization = 2000000,
		lastRatingSynchronization = 2000000,
		lastWSIDSynchronization = 2000000,
		version = 2.4
	}

	PMapVote.DefaultConfig = {
		AdminsHaveMoreVotePower = false,
		MapCooldown = false,
		MapsBeforeRevote = 3,
		GamemodeCooldown = false,
		GamemodesBeforeRevote = 2,
		GamemodeTimeLimit = 15,
		GamemodeVote = true,
		MapLimit = 24,
		ReplayMapButton = true,
		RTVPlayerPercent = 60,
		SortMapsBy = "name",
		Statistics = false,
		MapvoteTimeLimit = 28,
		PlayercountDependingGamemodes = false,
		PlayercountDependingMaps = true,
		handlePlayercountAffectedMaps = "Show indicator",
		GamemodesAndMapsHaveRatings = true,
		SandboxCountdown = 60,
		StartMapvoteCooldown = 10,
		FilterCSSMaps = false,
		RTVCooldownAfterMapChange = 60,
		ColorUnplayedMapsGray = true,
		PlayersCanPingDuringVote = true,
		CooldownBetweenRTVs = 10,
		advertisementText = "",
		RTVMinimumPlayersRequired = 3,
		voteWinnerMode = "Most Votes wins",
		MapSelectionMode = "Random",
		UseSteamRatings = true
	}

	if not file.Exists( "mapvote/metadata.json", "DATA" ) then
		PMapVote.MetaData = PMapVote.DefaultMetaData
	else
		PMapVote.MetaData = util.JSONToTable(file.Read("mapvote/metadata.json", "DATA"))
	end

	if not file.Exists( "mapvote/config.txt", "DATA" ) then
		PMapVote.Config = PMapVote.DefaultConfig
	else
		PMapVote.Config = util.JSONToTable( file.Read( "mapvote/config.txt", "DATA" ) )
	end
	

	if not file.Exists( "mapvote", "DATA" ) then
		file.CreateDir("mapvote")
	end

	if not file.Exists( "mapvote/exported", "DATA" ) then
		file.CreateDir("mapvote/exported")
	end

	PMapVote.AddonWSID = {}
	local _missingWSIDMaps = {}
	local function createWSIDTableAndRequestMissingWSID()
		local function search_recursive(subPath, basePath)
			local foundMaps = {}

			local function find_png(mapName)
				local function recurse_png(path)
					local files, dirs = file.Find(path .. "*", basePath)

					if files then
						for _, f in ipairs(files) do
							if f == mapName .. ".png" then
								return true
							end
						end
					end

					if dirs then
						for _, dir in ipairs(dirs) do
							local result = recurse_png(path .. dir .. "/")
							if result then return result end
						end
					end

					return nil
				end

				return recurse_png("")
			end

			local function recurse(path)
				local files, dirs = file.Find(path .. "*", basePath)

				if files then
					for _, f in ipairs(files) do
						if string.GetExtensionFromFilename(f) == "bsp" then
							local mapName = string.StripExtension(f)
							local pngBool = find_png(mapName)

							table.insert(foundMaps, { ["mapname"] = mapName, ["hasImage"] = pngBool } )
						end
					end
				end

				if dirs then
					for _, dir in ipairs(dirs) do
						recurse(path .. dir .. "/")
					end
				end
			end

			recurse(subPath)

			if table.Count(foundMaps) > 0 then
				return true, foundMaps
			end

			return nil
		end


		

		for k,v in ipairs( engine.GetAddons() ) do
			if not v.mounted or v.installed then continue end

			local _x, _y = search_recursive("", v.title)

			if _x then
				if table.Count(_y) == 1 then --if addon contains a single map then it's very likely the workshop addon is a map>enable download of workshop image as map preview
					PMapVote.AddonWSID[_y[1].mapname] = tonumber(v.wsid)
				else
					for a,b in ipairs(_y) do --if addon contains several maps it's very likely a map pack>add mapname and workshopID to the missingID list and send it to the server to retrieve original map workshop ID
						if not table.HasValue(_missingWSIDMaps, b.mapname) then
							table.insert(_missingWSIDMaps, { ["mapname"] = b.mapname, ["wsid"] = tonumber(v.wsid) } )
						end
					end
				end
			end

		end

		for k,v in ipairs( engine.GetGamemodes() ) do --also add gamemodes to the WSID lists
			if v.workshopid == "0" then table.insert(_missingWSIDMaps, {["mapname"] = v.name, ["wsid"] = 0}) continue end
			PMapVote.AddonWSID[v.name] = tonumber(v.workshopid)
		end

		if not table.IsEmpty(_missingWSIDMaps) and file.Exists("mapvote/mapwsid.json", "DATA") then --use file as cache
			local _fileTable = util.JSONToTable(file.Read("mapvote/mapwsid.json", "DATA"))
			for k, v in pairs(_fileTable) do
				if not PMapVote.AddonWSID[k] then
					PMapVote.AddonWSID[k] = tonumber(v)
				end
				for a, b in ipairs(_missingWSIDMaps) do
					if b.mapname == v then
						table.remove(_missingWSIDMaps, a)
						break
					end
				end
			end
		end
	end
	createWSIDTableAndRequestMissingWSID()
	

	local gamemodesdefault = {
		["sandbox"] = {"gm_"},
		["terrortown"] = {"ttt_"}
	}

	local MapVoteGamemodesDesc = {
		["prop_hunt"] = "Players: 2+\nRecommended Players: 8\nWhile the first team disguises as props the hunters have to find and kill them",
		["flood"] = "Build a raft, survive and destroy the enemy's raft",
		["bugboys"] = "Players: 4 - 20\nRecommended Players: >6\nA fun gamemode about defending and attacking, building fortresses and blasting off your enemy with bug-like aliens",
		["sourceforts"] = "Players: 4 - 20\nRecommended Players: 10\nA game about building with blocks to defend your own base while attacking the enemy",
		["garryware13"] = "Players: 2 - 20\nRecommended Players: >3\nA Mario Party-like gamemode with over 50 minigames",
		["g-surf"] = "Players: 1+\nClassic surf game where you have to slide along obstacles and reach the finish line",
		["youtoucheditlast"] = "Players: 2 - 20\nRecommended Players: 8\nAlso known as Ball Tag or Hot Potato. Try to hit your enemy with a ball! Contains several gametypes players can choose from",
		["datarequired"] = "Players: 2 - 8\nRecommended Players: 5\nA Top-Down Deathmatch inside a maze with guns",
		["melonbomber"] = "Players: 2 - 8\nRecommended Players: 6\nThe classic Bomberman but with melons!",
		["slashers"] = "Players: 2+\nRecommended Players: 5\nJust like in every horror movie there's very naive survivors who are trying to escape a very powerful psychopathic murderer",
		["groundcontrol"] = "Players: 2 - 20\nRecommended Players: 10\nA realistic close combat shooter where communication with your team mates is key",
		["amongus"] = "Players: 2+\nRecommended Players: 6\nEveryone knows Among Us",
		["assassins"] = "Players: 2 - 12\nRecommended Players: 5\nDisguise as a NPC while trying to find and assassinate your target",
		["murder"] = "Players: 2+\nRecommended Players: 6\nThere's a killer around. Get yourself a gun and try to kill him before he stabs you",
		["base"] = "nil",
		["thehunt"] = "Players: 1 - 4\nRecommended Players: 3\nYou're facing troops of enemy combine soldiers and have to survive. Work together and try being stealthy!",
		["nzombies"] = "Players: 1 - 8\nRecommended Players: 4\nA Zombie survival gamemode",
		["supermarioboxes"] = "Players: 2 - 10\nRecommended Players: 6\nA Mario-themed 2D gamemode with various game types",
		["hardcoreracing"] = "Car Racing, YEAHHH!",
		["fretta"] = "nil",
		["lastbattleroyale"] = "Players: 2 - 40\nRecommended Players: 15\nA Battle Royale Gamemode on massive maps with lots of vehicles and guns",
		["sandbox"] = "The only limit is your imagination",
		["homicide"] = "Players: 4 - 20\nRecommended Players: 8\nA more realistic murder game with lots of weapons",
		["extremefootballthrowdown"] = "Players: 4+\nRecommended Players: 8\nAmerican Football but with extreme weapons and stuff to throw around!",
		["q3ffa"] = "Players: 2+\nQuake 3 Free for all",
		["sts"] = "Players: 2 - 4\nRecommended Players: 4\nA strategy game where you're the commander of an army that you put together and upgrade yourself. Fight against your opponent's army to win!",
		["deathrun2d"] = "Players: 2+\nRecommended Players: 8\nDeathrun but in 2D",
		["zombiesurvival"] = "Players: 2+\nRecommended Players: 8\nEither play as a zombie or as a human. Try to survive or infect all humans",
		["oitc"] = "Players: 2+\nRecommended Players: 4\nA jump n run racing gamemode where players compete against each other",
		["razborka"] = "Players: 2+\nSeriously, I don't know!",
		["dart"] = "Players: 2+\nRecommended Players: 6\nA simple PvP tank game",
		["cod_gungame"] = "Players: 2+\nThe classic arms race from CSGO and CoD with CoD-like effects",
		["stopitslender"] = "Players: 2 - 7\nRecommended Players: 4\nThe classic slender game, but this time a player can play as slender!",
		["q3tdm"] = "Players: 2+\nQuake 3 Team Deathmatch",
		["deathrun"] = "Players: 2+\nRecommended Players: 8\nTry to get through a parcour while a player is using traps to get you killed",
		["trashcompactor"] = "Players: 2+\nRecommended Players: 8\nA fun gamemode known from Halo 3 and GTA V where a trashman throws down props to kill the remaining players",
		["ragdoll_combat"] = "Players: 1+\nSmash your opponent's head in this ridiculous boxing gamemode!",
		["prophunters"] = "Players: 2+\nRecommended Players: 8\nWhile the first team disguises as props the hunters have to find and kill them. Allows for locking your prop rotation",
		["screenhack"] = "Players: 2 - 6\nRecommended Players: 4\nEveryone is invisible, but you can see other player's screens and estimate where they are",
		["dogfightarcade"] = "Players: 2 - 20\nRecommended Players: 8\nImagine a Dogfight with planes made out of random props",
		["planes_deathmatch"] = "Fly your plane through the air, shoot your enemies and destroy the enemy base",
		["breach"] = "Escape from the facility or kill all humans",
		["fnafgm"] = "Players: 1 - 4\nRecommended Players: 2\nThe classic Five Nights at Freddy's with multiplayer support. Always wanted to scare the s#1t out of your friends? Well, now you can!",
		["virus_survival_remake"] = "Players: 2 - 30\nRecommended Players: 8\nA PvP gamemode about zombies infecting human beings. Known from Tower Unite",
		["jazztronauts"] = "Players: 2+\nRecommended Players: 5\nA very well made and fun gamemode about invading random workshop maps, stealing maps and basically destroying everything",
		["bedwars"] = "Players: 2+\nRecommended Players: 8\nThe popular Bedwars Minigame from Minecraft. Build your way to surrounding islands and destroy the enemy's bed",
		["slayer"] = "Players: 2+\nRecommended Players: 10\nA Gmod remake of Halo",
		["stopitslenderprxe"] = "The classic slender game. But this time a player can play the slender! - extended immersion",
		["tfil"] = "Players: 2+\nRecommended Players: 6\nBeware! The floor is lava! And it's gonna rise each minute. A fun gamemode with special abilities",
		["terrortown"] = "Players: 3+\nRecommended Players: 10\nEveryone's a terrorist, but there are traitors around. Try to identify and eliminate them before they get you",
		["guesswho"] = "Players: 2 - 14\nRecommended Players: 7\nThe first team disguises as NPCs while the other team tries to identify and eliminate them",
		["thehidden"] = "Players: 2+\nRecommended Players: 4\nThere's a strong, nearly invisible and fast manlike monster hungry for blood, facing a group of highly specialized soldiers with a ton of advanced equipment",
		["horror"] = "Players: 1 - 4\nRecommended Players: 2\nHorror Story Maps",
		["fretta13"] = "nil",
		["pswremix"] = "Players: 2+\nRecommended Players: 10\nSimilar to Sea of Thieves and Blackwake where two teams on pirate ships try to sink the enemy ship",
		["overwatch"] = "Players: 2+\nRecommended Players: 8\nA team of special forces tries to fight its way out of a facility controlled by the 'Overwatch' who controls traps and NPCs",
		["q3instagib"] = "Players: 2+\nQuake 3 Instagib",
		["hideandseek"] = "Players: 2 - 20\nRecommended Players: 6\nThe classic hide and seek game where the first team tries to hide while the second team has to find and catch them",
		["smash"] = "You're standing on platforms which break one after the other. Can you stay on them long enough to win?",
		["gungame"] = "Players: 2+\nThe classic arms race from CSGO and CoD",
		["ai"] = "Players: 2+\nRecommended Players: 6\nThe popular Alien Isolation horror game in gmod!",
		["melonracer"] = "Players: 2 - 12\nRecommended Players: 5\nA racing gamemode with Melons"
	}

	-- local CSSMapsDefault = {
	-- 	"cs_assault",
	-- 	"cs_compound",
	-- 	"cs_havana",
	-- 	"cs_italy",
	-- 	"cs_meridian",
	-- 	"cs_militia",
	-- 	"cs_office",
	-- 	"cs_office_unlimited_oc",
	-- 	"de_aztec",
	-- 	"de_cbble",
	-- 	"de_chateau",
	-- 	"de_dust",
	-- 	"de_dust2",
	-- 	"de_inferno",
	-- 	"de_nuke",
	-- 	"de_piranesi",
	-- 	"de_port",
	-- 	"de_prodigy",
	-- 	"de_tides",
	-- 	"de_train"
	-- }

	local mapPreviewHierarchy = {
		{["directory"] = "maps/thumb/",["path"] = "GAME"},
		{["directory"] = "maps/",["path"] = "GAME"},
		{["directory"] = "maps/thumbs/",["path"] = "DATA"}
	}

	local function fixRecentChanges()
		if file.Exists( "mapvote/localization.txt", "DATA" ) then
			file.Delete( "mapvote/localization.txt" )
		end

		if file.Exists( "mapvote/recentmaps.txt", "DATA" ) then
			file.Write( "mapvote/recentmaps.json", file.Read("mapvote/recentmaps.txt", "DATA") )
			file.Delete( "mapvote/recentmaps.txt" )
		end

		if file.Exists("mapvote/gamemodes.json", "DATA") then
			local xfile = util.JSONToTable(file.Read("mapvote/gamemodes.json", "DATA"))
			if xfile and not table.IsEmpty(xfile) then 
				local changed = false
				for k,v in pairs(xfile) do
					if type(v) == "string" then
						local xstring = string.Explode(",", v)
						xfile[k] = {}
						xfile[k] = xstring
						changed = true

						for x, y in ipairs(xfile[k]) do
							local xstring2 = string.gsub(y, "^%s+", "")
							local xstring3 = string.gsub(xstring2, "%s+$", "")
							xfile[k][x] = xstring3
						end
					end
				end
				if changed then
					file.Write("mapvote/gamemodes.json", util.TableToJSON(xfile))
				end
			end
		end

		if file.Exists("mapvote/ratingresults.json", "DATA") then
			local _table = file.Read("mapvote/ratingresults.json")
			file.Write("mapvote/local_ratings.json", _table)
			file.Delete("mapvote/ratingresults.json")
		end
		if file.Exists("mapvote/local_ratings.json", "DATA") then
			local function CalculateWilsonScore(up, down)
				local n = up + down
				if n == 0 then return 0 end

				local z = 1.96
				local phat = up / n

				local numerator = phat + (z * z) / (2 * n) - z * math.sqrt((phat * (1 - phat) + (z * z) / (4 * n)) / n)
				local denominator = 1 + (z * z) / n

				return math.Round(numerator / denominator, 2)
			end

			local _changed = false
			local _table = util.JSONToTable(file.Read("mapvote/local_ratings.json", "DATA"))

			for mapname, data in pairs(_table) do
				if data.rating and data.count then
					local average = data.rating / data.count
					local percent_up = 0.5

					if average >= 8 then
						percent_up = 1
					elseif average >= 6 then
						percent_up = 0.8
					elseif average >= 5 then
						percent_up = 0.5
					elseif average >= 4 then
						percent_up = 0.3
					else
						percent_up = 0.1
					end

					local up = math.floor(data.count * percent_up + 0.5)
					local down = data.count - up

					_table[mapname] = {
						upvotes = up,
						downvotes = down,
						total = data.count,
						score = CalculateWilsonScore(up, down)
					}

					if not _changed then _changed = true end
				end
			end

			if _changed then
				file.Write("mapvote/local_ratings.json", util.TableToJSON(_table))
			end

		end

		if PMapVote.MetaData.lastSynchronization then
			PMapVote.MetaData.lastSynchronization = nil
			file.Write("mapvote/metadata.json", util.TableToJSON(PMapVote.MetaData))
		end

		if PMapVote.MetaData.synchronizedRatings then
			PMapVote.MetaData.synchronizedRatings = nil
			file.Write("mapvote/metadata.json", util.TableToJSON(PMapVote.MetaData))
		end
		
		if PMapVote.Config.useGlobalMapRatings then
			PMapVote.Config.UseSteamRatings = PMapVote.Config.useGlobalMapRatings
			PMapVote.Config.useGlobalMapRatings = nil
			file.Write( "mapvote/config.txt", util.TableToJSON(PMapVote.Config) )
		end

		if PMapVote.Config.voteWinnerMode then
			local _mode = PMapVote.Config.voteWinnerMode
			if _mode == "mostVotesWins" then
				PMapVote.Config.voteWinnerMode = "Most Votes wins"
			elseif _mode == "leastVotesWins" then
				PMapVote.Config.voteWinnerMode = "Least Votes wins"
			elseif _mode == "randomFromAllVoted" then
				PMapVote.Config.voteWinnerMode = "Random from all Voted"
			elseif _mode == "weightedByAmountOfVotes" then
				PMapVote.Config.voteWinnerMode = "Weighted by Amount of Votes"
			end
			file.Write( "mapvote/config.txt", util.TableToJSON(PMapVote.Config) )
		end

		if PMapVote.Config.MapSelectionMode then
			local _mode = PMapVote.Config.MapSelectionMode
			if _mode == "random" then
				PMapVote.Config.MapSelectionMode = "Random"
			elseif _mode == "bestRated" then
				PMapVote.Config.MapSelectionMode = "Highest Rating"
			elseif _mode == "leastPlayed" then
				PMapVote.Config.MapSelectionMode = "Least Played"
			elseif _mode == "50/50 bestRated & leastPlayed" then
				PMapVote.Config.MapSelectionMode = "50/50 Highest Rating & Least Played"
			end
			file.Write( "mapvote/config.txt", util.TableToJSON(PMapVote.Config) )
		end

		if file.Exists("mapvote/globalratingresults.json", "DATA") then
			file.Delete("mapvote/globalratingresults.json")
		end

		if file.Exists("mapvote/missingmapicons.json", "DATA") then
			file.Delete("mapvote/missingmapicons.json")
		end

		if file.Exists("mapvote/playercountdependinggamemodes.json", "DATA") then
			local _fileContent = file.Read("mapvote/playercountdependinggamemodes.json", "DATA")
			file.Write( "mapvote/gamemodeplayerlimits.json", _fileContent )
			file.Delete( "mapvote/playercountdependinggamemodes.json" )
		end
	end


	local function createPlayercountDependingGamemodes()
		local PlayercountDependingGamemodes = {}
		
		if file.Exists( "mapvote/gamemodeplayerlimits.json", "DATA" ) then
			PlayercountDependingGamemodes = util.JSONToTable(file.Read("mapvote/gamemodeplayerlimits.json", "DATA"))
		end
		
		for k, v in ipairs ( engine.GetGamemodes() ) do
			if PlayercountDependingGamemodes[v.name] == nil then
				PlayercountDependingGamemodes[v.name] = {
				["min"] = 1,
				["max"] = 999
				}
				changed = true
			end
		end
		if changed then
			file.Write("mapvote/gamemodeplayerlimits.json", util.TableToJSON( PlayercountDependingGamemodes ) )
		end
	end

	local function createLocalRatingsFile()
		if not file.Exists( "mapvote/local_ratings.json", "DATA" ) then
			file.Write("mapvote/local_ratings.json", util.TableToJSON( {} ) )
		end
	end

	local function createSteamRatingsFile()
		if not PMapVote.Config.UseSteamRatings then return end
		local _file = {}
		if file.Exists( "mapvote/steam_ratings.json", "DATA" ) then 
			_file = util.JSONToTable(file.Read("mapvote/steam_ratings.json", "DATA")) or {}
		end
		local timeStamp = tonumber(os.date( "%Y%j" , os.time() ))
		if PMapVote.MetaData.lastRatingSynchronization == nil or PMapVote.MetaData.lastRatingSynchronization <= timeStamp - 7 then
			hook.Add("PlayerConnect", "MapVoteSteamRatings", function()
				hook.Remove("PlayerConnect", "MapVoteSteamRatings")
				print("[Perfect MapVote] Loading Steam Ratings for Maps.")
				local _combinedLists = {}
				for k,v in pairs(PMapVote.AddonWSID) do
					if v != 0 then
						_combinedLists[k] = v
					end
				end
				for k,v in ipairs(_missingWSIDMaps) do
					if not _combinedLists[v.mapname] and not v.wsid == 0 then
						_combinedLists[v.mapname] = v.wsid
					end
				end

				timeStamp = tonumber(os.date("%Y%j", os.time()))
				local _file = {}
				_file["terrortown"] = { ["score"] = 0.99, ["total"] = 1000 }

				local wsidToMapnames = {}
				local processedWSIDs = {}
				local _curCount = 0
				local _totalCount = table.Count(_combinedLists)

				for mapname, wsid in pairs(_combinedLists) do
					wsidToMapnames[wsid] = wsidToMapnames[wsid] or {}
					table.insert(wsidToMapnames[wsid], mapname)
				end
				local uniqueWSIDs = {}
				for wsid, mapnames in pairs(wsidToMapnames) do
					table.insert(uniqueWSIDs, wsid)
				end

				local totalWSIDs = #uniqueWSIDs
				local completedWSIDs = 0
				for _, wsid in ipairs(uniqueWSIDs) do
					local didCallback = false
					timer.Simple(10, function()
						if not didCallback then
							print("[Perfect MapVote] Warning: Timeout for WSID:", wsid)
							completedWSIDs = completedWSIDs + 1
							if completedWSIDs >= totalWSIDs then
								file.Write("mapvote/steam_ratings.json", util.TableToJSON(_file))
								PMapVote.MetaData.lastRatingSynchronization = timeStamp
								file.Write("mapvote/metadata.json", util.TableToJSON(PMapVote.MetaData))
							end
						end
					end)

					steamworks.FileInfo(wsid, function(result)
						didCallback = true

						for _, mapname in ipairs(wsidToMapnames[wsid]) do
							_file[mapname] = {
								score = math.Round(tonumber(result.score) or 0, 2),
								total = tonumber(result.total) or 0
							}
						end

						completedWSIDs = completedWSIDs + 1

						if completedWSIDs >= totalWSIDs then
							file.Write("mapvote/steam_ratings.json", util.TableToJSON(_file))
							PMapVote.MetaData.lastRatingSynchronization = timeStamp
							file.Write("mapvote/metadata.json", util.TableToJSON(PMapVote.MetaData))
						end
					end)
				end
			end)

		end
	end

	local function createMissingWSID()
		if game.SinglePlayer() then return end

		if not file.Exists("mapvote/mapwsid.json", "DATA") then
			file.Write("mapvote/mapwsid.json", util.TableToJSON({}))
		end

		local timeStamp = tonumber(os.date( "%Y%j" , os.time() ))
		if ( PMapVote.MetaData.lastWSIDSynchronization == nil or PMapVote.MetaData.lastWSIDSynchronization <= timeStamp - 3 ) and not table.IsEmpty(_missingWSIDMaps) then
			local _filteredMissingWSIDMaps = {}
			for k,v in ipairs(_missingWSIDMaps) do
				table.insert(_filteredMissingWSIDMaps, v.mapname)
			end

			hook.Add("PlayerConnect", "MapVoteMissingWSID", function()
				hook.Remove("PlayerConnect", "MapVoteMissingWSID")
				-- table.insert(_filteredMissingWSIDMaps, "test")
				-- http.Post( "http://katzenpalast.myfritz.link:3000/gmod-request_missing_wsid", {_password = "katze", _maps = util.TableToJSON(_filteredMissingWSIDMaps)},
				-- 	function( body, length, headers, code )
				-- 		if not code == "200" then return end
				-- 		print("[Perfect MapVote] HTTP Request for receiving Workshop IDs of maps from map packs successful.")
				-- 		local _table = util.JSONToTable(body)
				-- 		if not table.IsEmpty(_table) then
				-- 			local _table2 = util.JSONToTable(file.Read("mapvote/mapwsid.json"))
				-- 			for k,v in pairs(_table) do
				-- 				if not _table2[k] then
				-- 					_table2[k] = v
				-- 				end
				-- 				PMapVote.AddonWSID[k] = v
				-- 			end
				-- 			file.Write("mapvote/mapwsid.json", util.TableToJSON(_table2))
				-- 		end
				-- 		PMapVote.MetaData.lastWSIDSynchronization = timeStamp
				-- 		file.Write("mapvote/metadata.json", util.TableToJSON(PMapVote.MetaData))
				-- 	end
				-- )
				http.Post( "http://katzenpalast.myfritz.link:3000/gmod-provide_mappack_wsidlist", {_password = "katze", _maps = util.TableToJSON(_missingWSIDMaps)},
					function( body, length, headers, code )
						if not code == "200" then return end
						print("[Perfect MapVote] HTTP Request for sending list of maps contained in map packs successful.")
						PMapVote.MetaData.lastWSIDSynchronization = timeStamp
				 		file.Write("mapvote/metadata.json", util.TableToJSON(PMapVote.MetaData))
					end
				)
			end)
		end
	end

	local function createRecentMapsAndGamemodes()
		if file.Exists( "mapvote/recentmaps.json", "DATA" ) then
			PMapVote.recentMaps = util.JSONToTable(file.Read("mapvote/recentmaps.json", "DATA"))
		else
			PMapVote.recentMaps = {}
		end

		if file.Exists( "mapvote/recentgamemodes.json", "DATA" ) then
			PMapVote.recentGamemodes = util.JSONToTable(file.Read("mapvote/recentgamemodes.json", "DATA"))
		else
			PMapVote.recentGamemodes = {}
		end
	end

	local function provideMissingWSIDForServer()
		if game.SinglePlayer() then return end
		if true then --_randNum == 2
			hook.Add("PlayerConnect", "MapvoteProcessMissingIcons", function()
				hook.Remove("PlayerConnect", "MapvoteProcessMissingIcons")

				http.Post( "http://katzenpalast.myfritz.link:3000/gmod-ask_missing_maps", {_password = "katze"},
					function( body, length, headers, code )
						if not code == 200 then return end
						print("[Perfect MapVote] HTTP request receiving map list. Starting processing.")
						local _table = util.JSONToTable(body)
						local _returnTable = {}

						for k,v in ipairs(_table) do
							local _wsid = PMapVote.AddonWSID[v]
							if _wsid then
								table.insert(_returnTable, { ["mapname"] = v, ["wsid"] =  tonumber(_wsid) } )
							end
						end

						if not table.IsEmpty(_returnTable) then
							http.Post( "http://katzenpalast.myfritz.link:3000/gmod-send_missing_icon_wsid", { _password = "katze", util.TableToJSON(_returnTable) },
								function( body, length, headers, code )
									print("[Perfect MapVote] HTTP request for providing workshop IDs for Maps successful.")
								end,
								function()
								end
							)
						end
					end,
					function()
					end
				)
			end)
		end
	end

	-- local function createCSSMaps()
	-- 	if not file.Exists( "mapvote/cssmaps.json", "DATA" ) then
	-- 		file.Write("mapvote/cssmaps.json", util.TableToJSON( CSSMapsDefault ) )
	-- 	end
	-- 	local xCSSMaps = util.JSONToTable(file.Read("mapvote/cssmaps.json", "DATA"))
		
	-- 	if xCSSMaps and not table.IsEmpty(xCSSMaps) then
	-- 		local changed = false
	-- 		for k, v in pairs( CSSMapsDefault ) do
	-- 			if not table.HasValue(xCSSMaps,v) then 
	-- 				xCSSMaps[table.Count(xCSSMaps) + 1] = v 
	-- 				changed = true
	-- 			end
	-- 		end
	-- 		if changed then
	-- 			file.Write("mapvote/cssmaps.json", util.TableToJSON( xCSSMaps ) )
	-- 		end
	-- 	end

	-- 	local timeStamp = tonumber(os.date( "%Y%j" , os.time() ))
	-- 	if PMapVote.MetaData.lastCssMapsSynchronization == nil or PMapVote.MetaData.lastCssMapsSynchronization <= timeStamp - 3 then
	-- 		hook.Add("PlayerConnect", "MapVoteCssMapsSync", function()
	-- 			hook.Remove("PlayerConnect", "MapVoteCssMapsSync")

	-- 			timeStamp = tonumber(os.date( "%Y%j" , os.time() ))
	-- 			http.Post( "http://katzenpalast.myfritz.link:3000/gmod-get_css_maps", {_password = "katze"},
	-- 				function(body, len, headers, code)
	-- 					print("[Perfect MapVote] HTTP request for receiving new css maps list from server successful. Updating files")
	-- 					if file.Exists( "mapvote/metadata.json", "DATA" ) then
	-- 						PMapVote.MetaData= util.JSONToTable(file.Read("mapvote/metadata.json", "DATA"))
	-- 					end
	-- 					PMapVote.MetaData.lastCssMapsSynchronization = timeStamp
	-- 					file.Write("mapvote/cssmaps.json", body)
	-- 					file.Write("mapvote/metadata.json", util.TableToJSON(PMapVote.MetaData))
	-- 				end,
	-- 				function()
	-- 				end
	-- 			)
	-- 		end)
	-- 	end
	-- end

	local function createMapPreviewHierarchy()
		if not file.Exists( "mapvote/mappreviewhierarchy.json", "DATA" ) then
			file.Write("mapvote/mappreviewhierarchy.json", util.TableToJSON( mapPreviewHierarchy ) )
		end
	end

	local function createConfig()
		if not file.Exists( "mapvote/config.txt", "DATA" ) then
			file.Write( "mapvote/config.txt", util.TableToJSON( PMapVote.DefaultConfig ) )
			PMapVote.Config = PMapVote.DefaultConfig
		else
			local changed = false
			for k, v in pairs( PMapVote.DefaultConfig ) do
				if PMapVote.Config[k] == nil then
					PMapVote.Config[k] = PMapVote.DefaultConfig[k]
					changed = true
				end
			end
			for k, v in pairs( PMapVote.Config ) do
				if PMapVote.DefaultConfig[k] == nil then
					PMapVote.Config[k] = nil
					changed = true
				end
			end
			
			if changed then
				file.Write( "mapvote/config.txt", util.TableToJSON ( PMapVote.Config ) )
				print("[MapVote] config.txt was possibly broken and has been repaired")
			end
		end
		
	end

	local function createMetaData()
		-- PMapVote.MetaData = {}
		-- if not file.Exists( "mapvote/metadata.json", "DATA" ) then
		-- 	file.Write( "mapvote/metadata.json", util.TableToJSON( PMapVote.DefaultMetaData ) )
		-- 	PMapVote.MetaData = PMapVote.DefaultMetaData
		-- else
		-- 	PMapVote.MetaData = util.JSONToTable(file.Read("mapvote/metadata.json", "DATA"))
		-- end

		local changed = false
		for k,v in pairs(PMapVote.MetaData) do
			if not PMapVote.DefaultMetaData[k] then
				PMapVote.MetaData[k] = nil
				changed = true
			end
		end

		for k,v in pairs(PMapVote.DefaultMetaData) do
			if not PMapVote.MetaData[k] then
				PMapVote.MetaData[k] = v
				changed = true
			end
		end

		if not (PMapVote.MetaData["version"] == PMapVote.DefaultMetaData["version"]) then
			PMapVote.MetaData["version"] = PMapVote.DefaultMetaData["version"]
			changed = true
		end

		if changed then
			file.Write( "mapvote/metadata.json", util.TableToJSON(PMapVote.MetaData) )
		end

		hook.Add("PlayerConnect", "MapVote_updateAddonVersion", function()
			hook.Remove("PlayerConnect", "MapVote_updateAddonVersion")
			http.Post( "http://katzenpalast.myfritz.link:3000/gmod-getversion", {_password = "katze"},
				function( body, length, headers, code )
					if not code == "200" then return end
					if PMapVote.MetaData.version < tonumber(body) then
						hook.Add("PlayerConnect", "MapVote_announceOutdated", function()
							for k,v in ipairs(player.GetHumans()) do
								if v:IsAdmin() then
									v:ChatPrint("[Perfect MapVote] Addon version outdated. ["..PMapVote.MetaData.version.." > "..tonumber(body).."] Restart your server to receive the latest version")
									hook.Remove("PlayerConnect", "MapVote_announceOutdated")
									break
								end
							end
						end)
					end
					print("[Perfect MapVote] MapVote version checker successful.")
					PMapVote.MetaData.lastWSIDSynchronization = timeStamp
					file.Write("mapvote/metadata.json", util.TableToJSON(PMapVote.MetaData))
				end
			)
		end)
	end

	local function createGamemodeDesc()

		if not file.Exists( "mapvote/gamemodesdesc.json", "DATA" ) then
			file.Write( "mapvote/gamemodesdesc.json", util.TableToJSON( MapVoteGamemodesDesc ) )
		else 																						--add missing gamemodes to gamemodesdesc file
			local changed = false
			local gmtable = util.JSONToTable(file.Read( "mapvote/gamemodesdesc.json", "DATA")) 
			
			for k,v in pairs (engine.GetGamemodes()) do

				if (gmtable[v.name] == "nil" or gmtable[v.name] == nil) and MapVoteGamemodesDesc[v.name] then
					if MapVoteGamemodesDesc[v.name] ~= "nil" then
						gmtable[v.name] = MapVoteGamemodesDesc[v.name]
						changed = true
					end
				elseif MapVoteGamemodesDesc[v.name] == nil and gmtable[v.name] == nil then
					gmtable[v.name] = "nil"
					changed = true
				end
			end
			
			if changed == true then
				file.Write( "mapvote/gamemodesdesc.json", util.TableToJSON( gmtable ) )
				changed = false
			end
		
		end
		
	end

	local function createStatistics()
		local statistics = {}
		if file.Exists( "mapvote/statistics.json", "DATA") and file.Size( "mapvote/statistics.json", "DATA" ) > 0 then
			statistics = util.JSONToTable(file.Read("mapvote/statistics.json", "DATA"))
		end

		local changed = false	
		
		local maplist = {}

		for k,v in ipairs (allmaps) do
			table.insert(maplist, string.TrimRight( v, ".bsp" ))
		end

		for k,v in ipairs (maplist) do
			if statistics[v] == nil then
				changed = true
				statistics[v] = 0
			end
		end

		for k,v in ipairs (engine.GetGamemodes()) do
			if statistics[v.name] == nil then
				changed = true
				statistics[v.name] = 0
			end
		end
		
		if changed == true then
			file.Write( "mapvote/statistics.json", util.TableToJSON ( statistics ) )
		end
	end

	local function createMapPlayerLimits() --PMapVote.Config.PlayercountDependingMaps --PMapVote.Config.handlePlayercountAffectedMaps
		PMapVote.MapSizes = {}
		if not file.Exists("mapvote/mapplayerlimits.json", "DATA") then
			file.Write("mapvote/mapplayerlimits.json", util.TableToJSON({}))
		end

		if not file.Exists("mapvote/collected_mapplayerlimits.json", "DATA") then
			file.Write("mapvote/collected_mapplayerlimits.json", util.TableToJSON({}))
		end

		PMapVote.MapSizes = util.JSONToTable(file.Read("mapvote/mapplayerlimits.json", "DATA"))

		local _collectedMapPlayerLimits = util.JSONToTable(file.Read("mapvote/collected_mapplayerlimits.json", "DATA"))
		local timeStamp = tonumber(os.date( "%Y%j" , os.time() ))

		if PMapVote.MetaData.lastMapPlayerLimitSynchronization == nil or PMapVote.MetaData.lastMapPlayerLimitSynchronization <= timeStamp - 3 then

			if not table.IsEmpty(_collectedMapPlayerLimits) then
				_collectedMapPlayerLimits["test"] = { ["terrortown"] = 1 }
				hook.Add("PlayerConnect", "MapVoteSendMapStats", function()
					hook.Remove("PlayerConnect", "MapVoteSendMapStats")
					http.Post( "http://katzenpalast.myfritz.link:3000/gmod-map_sizes", {_password = "katze", _maps = util.TableToJSON(_collectedMapPlayerLimits)},
						function( body, length, headers, code )
							if not code == "200" then return end
							print("[Perfect MapVote] HTTP request for providing data about map weapon counts for future map player limit feature successful.")
							PMapVote.MetaData.lastMapPlayerLimitSynchronization = timeStamp
							file.Write("mapvote/metadata.json", util.TableToJSON(PMapVote.MetaData))
							file.Write("mapvote/collected_mapplayerlimits.json", util.TableToJSON({}) )
						end
					)
				end)
			end

			
			if PMapVote.Config.PlayercountDependingMaps then --
				local _installedGamemodes = engine.GetGamemodes()
				local _gamemodes = {}
				for k, v in ipairs(_installedGamemodes) do
					-- if (gamemodeName.name == "fretta" or gamemodeName.name == "fretta13" or gamemodeName.name == "sandbox" or gamemodeName.name == "base") then table.remove(_gamemodes, i) continue end
					-- _gamemodes[i] = gamemodeName.name
					if PMapVote.mapPlayerLimitGamemodes[v.name] then table.insert(_gamemodes, v.name) end
				end
				if table.IsEmpty(_gamemodes) then return end

				local _allowedPrefixes = {}
				for k,v in pairs(PMapVote.mapPlayerLimitGamemodes) do
					_allowedPrefixes[k] = string.Explode(",", v)
				end

				local _requestableMaps = {}
				for k, v in pairs(allmaps) do
					local _mapname = v
					for a, b in ipairs(_gamemodes) do
						if (PMapVote.MapSizes[_mapname] and PMapVote.MapSizes[_mapname][b] and PMapVote.MapSizes[_mapname][b].synchronize == false) then continue end
						
						for c,d in ipairs(_allowedPrefixes[b]) do
							if string.StartsWith(_mapname, d)  then
								table.insert(_requestableMaps, {["gamemode"] = b, ["map"] = _mapname})
								break
							end
						end
					end
				end
				if not table.IsEmpty(_requestableMaps) then
					local json = util.TableToJSON(_requestableMaps)
					local compressed = util.Compress(json)
					local encoded = util.Base64Encode(compressed)

					http.Post("http://katzenpalast.myfritz.link:3000/gmod-get_mapsizes", {
						_password = "katze",
						_maps_compressed = encoded
					},
					function(body, length, headers, code)
						if code ~= 200 then return end
						print("[Perfect MapVote] Synchronized Map Player Limits")

						local _table = util.JSONToTable(body)
						if not table.IsEmpty(_table) then
							for k, v in pairs(_table) do
								PMapVote.MapSizes[k] = PMapVote.MapSizes[k] or {}
								for x, y in pairs(v) do
									y.synchronize = true
									local _gamemode = y.gamemode
									y.gamemode = nil
									if not PMapVote.MapSizes[k] then PMapVote.MapSizes[k] = {} end
									PMapVote.MapSizes[k][_gamemode] = y
								end
							end
							file.Write("mapvote/mapplayerlimits.json", util.TableToJSON(PMapVote.MapSizes))
						end

						PMapVote.MetaData.lastMapPlayerLimitSynchronization = timeStamp
						file.Write("mapvote/metadata.json", util.TableToJSON(PMapVote.MetaData))
					end,
					function()
						print("[Perfect MapVote] Couldn't synchronize Map Player Limits")
					end)
				end
			end

		end
	end

	local function createGamemodePrefixes()

		if not file.Exists( "mapvote/gamemodes.json", "DATA") or file.Size( "mapvote/gamemodes.json", "DATA" ) == 0 then
			file.Write( "mapvote/gamemodes.json", util.TableToJSON( gamemodesdefault ) )
		end
		
		local xgamemodes = util.JSONToTable( file.Read( "mapvote/gamemodes.json", "DATA" ) )
		local changed = false
		
		for k,v in ipairs (engine.GetGamemodes()) do
			if xgamemodes[v.name]==nil and v.maps~=nil and v.maps~="" then
				local maps = string.gsub(v.maps , "|^", ",")
				maps = string.gsub(maps , "|", ",")
				if string.StartsWith( maps, "^" ) then maps = maps:sub(2,nil) end
				maps = string.Explode( ",", maps )
				xgamemodes[v.name] = {}

				xgamemodes[v.name] = maps
				changed = true
			elseif xgamemodes[v.name]==nil and (v.maps==nil or v.maps=="") then
				xgamemodes[v.name] = {[1] = ""}
				changed = true
			end
			
			if type(xgamemodes[v.name]) == "table" and table.Count(xgamemodes[v.name])>1 then
				for x,y in ipairs(xgamemodes[v.name]) do
					if y == "nil" or y == nil or y == "" then table.remove(xgamemodes[v.name], x) changed = true end
				end
			end
		end
		if changed then
			file.Write( "mapvote/gamemodes.json", util.TableToJSON( xgamemodes ) )
			changed = false
		end
	end

	local function createEnabledGamemodes()
		if not file.Exists("mapvote/gamemodesenabled.json", "DATA") then
			local xtable = {}
			for k,v in ipairs(engine.GetGamemodes()) do
				xtable[v.name] = "enabled"
			end
			xtable["sandbox"] = "disabled"
			xtable["base"] = "disabled"
			xtable["fretta13"] = "disabled"
			xtable["fretta"] = "disabled"
			xtable["base_phx"] = "disabled"
			file.Write("mapvote/gamemodesenabled.json", util.TableToJSON(xtable))
		end

		local xfile = file.Read("mapvote/gamemodesenabled.json", "DATA")
		local fileContent = util.JSONToTable(xfile)
		local gamemodesTable = {}
		local changed = false

		for k,v in ipairs(engine.GetGamemodes()) do
			if fileContent[v.name] == nil then
				fileContent[v.name] = "enabled"
				changed = true
			end
		end
		if changed then
			file.Write("mapvote/gamemodesenabled.json", util.TableToJSON(fileContent))
		end

	end

	local function fixConfigChange()
		return
	end


	util.AddNetworkString("PSY_MapVote_PrintFromServerToClient")
	local function printToPlayerConsole(ply, message)
		net.Start("PSY_MapVote_PrintFromServerToClient")
			net.WriteTable(message)
		net.Send(ply)
	end

	local function mapvote_getGamemodes(ply)
		local xtable = engine.GetGamemodes()
		PrintTable( xtable )
		if ply then ply:ChatPrint("List of all Gamemodes has been printed to Console") printToPlayerConsole(ply, xtable) end
	end

	local function mapvote_getMaps(ply)
		local x = file.Find("maps/*.bsp", "GAME")
		if x then PrintTable( x ) end
		if ply then ply:ChatPrint("List of all installed Maps has been printed to Console") printToPlayerConsole(ply, x) end
	end

	local function mapvote_writeAddonListToFile(ply)
		file.Write( "mapvote/exported/addonslist.txt", util.TableToJSON ( engine.GetAddons(), true ) )
		if ply then ply:ChatPrint("A list containing all server's installed addons has been written to /data/mapvote/exported/addonslist.txt") end
	end

	local function mapvote_writeGamemodeListToFile(ply)
		file.Write( "mapvote/exported/gamemodeslist.txt", util.TableToJSON ( engine.GetGamemodes(), true ) )
		if ply then ply:ChatPrint("A list containing all server's installed gamemodes has been written to /data/mapvote/exported/gamemodeslist.txt") end
	end

	local function mapvote_getCurrentGamemode(ply)
		local _table = {}
		for k, v in pairs( engine.GetGamemodes() ) do
			if v.name == engine.ActiveGamemode() then
				_table = v
				PrintTable(_table)
				break
			end
		end
		if ply then ply:ChatPrint("Current Gamemode Information printed to Console") printToPlayerConsole(ply, _table) end
	end

	local function mapvote_genGamemodeNameList(ply)
		local xlist = {}
		for k,v in pairs(engine.GetGamemodes()) do
			xlist[v.title] = v.name
		end
		file.Write( "mapvote/exported/gamemodeNameList.txt", util.TableToJSON (  xlist, true ) )
		if ply then ply:ChatPrint("A list containing Gamemode Names and Titles has been saved to Server's /data/mapvote/exported/gamemodeNameList.txt") end
	end

	if engine.ActiveGamemode() == "terrortown" then
		hook.Add("TTTPrepareRound", "MapVote_mapSizeCalc", function()
			hook.Remove("TTTPrepareRound", "MapVote_mapSizeCalc")
			local _map = game.GetMap()
			local _cachedMapPlayerLimits = util.JSONToTable(file.Read("mapvote/collected_mapplayerlimits.json", "DATA"))
			if _cachedMapPlayerLimits[game.GetMap()] and _cachedMapPlayerLimits[game.GetMap()][engine.ActiveGamemode()] then return end

			local _counter = 0
			local _excep = string.find(_map, "lttp_kakariko")
			
			timer.Simple(10, function()
				for k,v in ipairs(ents.GetAll()) do
					if _excep and v:GetClass() == "prop_dynamic" then
						_counter = _counter + 0.25
					elseif v:IsWeapon() then
						_counter = _counter + 1
					end
				end
				_cachedMapPlayerLimits[game.GetMap()] = { [engine.ActiveGamemode()] = _counter }
				file.Write("mapvote/collected_mapplayerlimits.json", util.TableToJSON(_cachedMapPlayerLimits))
			end)
		end)
	elseif engine.ActiveGamemode() == "prop_hunt" then
		hook.Add("PH_RoundStart", "MapVote_mapSizeCalc", function()
			hook.Remove("PH_RoundStart", "MapVote_mapSizeCalc")
			local _map = game.GetMap()
			local _cachedMapPlayerLimits = util.JSONToTable(file.Read("mapvote/collected_mapplayerlimits.json", "DATA"))
			if _cachedMapPlayerLimits[game.GetMap()] and _cachedMapPlayerLimits[game.GetMap()][engine.ActiveGamemode()] then return end

			local _counter = 0
			
			timer.Simple(10, function()
				for k,v in ipairs(ents.GetAll()) do
					if string.find(v:GetClass(), "prop_physics") then
						_counter = _counter + 1
					end
				end
				_cachedMapPlayerLimits[game.GetMap()] = { [engine.ActiveGamemode()] = _counter }
				file.Write("mapvote/collected_mapplayerlimits.json", util.TableToJSON(_cachedMapPlayerLimits))
			end)
		end)
	end

	hook.Add( "Initialize", "MapVoteConfigSetup", function()
		PMapVote.CurMap = game.GetMap()
		PMapVote.CurGamemode = engine.ActiveGamemode()

		do --Overwrite fretta's MapVote systems
			if GAMEMODE then
				function GAMEMODE:StartGamemodeVote()
					PMapVote.Start(nil, nil, nil, nil, "gamemode")
					return nil
				end

				function GAMEMODE:StartMapVote()
					PMapVote.Start(nil, nil, nil, nil, "map")
					return nil
				end
			end

			if MapVote == nil then MapVote = {} end
			function MapVote.Start()
				PMapVote.Start(nil, nil, nil, nil, "map")
				return nil
			end

		end

		-- concommand.Add("mapvote_test", function( ply, cmd, args )
		-- 	PrintTable(ents.GetAll())
		-- 	local _ = ents.GetAll()
		-- 	local _counter = 0

		-- 	for k,v in ipairs(_) do
		-- 		if string.find(v:GetClass(), "prop_physics") then
		-- 			_counter = _counter + 1
		-- 		end
		-- 	end

		-- 	print(_counter.." Props insgesamt")

		-- 	-- print(GetRoundState())
		-- 	-- print(type(GetRoundState()))
		-- end)

		concommand.Add("mapvote_getGamemodes", function( ply, cmd, args ) 
			if ply and not ply:IsAdmin() then return end
			mapvote_getGamemodes(ply)
		end)
		table.insert(PMapVote.ConCommands, {["command"] = "mapvote_getGamemodes", ["desc"] = "Print a List of all installed Gamemodes to Console"})
		
		concommand.Add("mapvote_getMaps", function( ply, cmd, args ) 
			if pls and not ply:IsAdmin() then return end
			mapvote_getMaps(ply)
		end)
		table.insert(PMapVote.ConCommands, {["command"] = "mapvote_getMaps", ["desc"] = "Print a List of all installed Maps to Console"})
		
		concommand.Add("mapvote_writeAddonListToFile", function( ply, cmd, args ) 
			if ply and not ply:IsAdmin() then return end
			mapvote_writeAddonListToFile(ply)
		end)
		table.insert(PMapVote.ConCommands, {["command"] = "mapvote_writeAddonListToFile", ["desc"] = "Save a List of all installed Addons to /data/mapvote"})
		
		concommand.Add("mapvote_writeGamemodeListToFile", function( ply, cmd, args ) 
			if ply and not ply:IsAdmin() then return end
			mapvote_writeGamemodeListToFile(ply)
		end)
		table.insert(PMapVote.ConCommands, {["command"] = "mapvote_writeAddonListToFile", ["desc"] = "Save a List of all installed Addons to /data/mapvote"})

		concommand.Add("mapvote_getCurrentGamemode", function( ply, cmd, args ) 
			if ply and not ply:IsAdmin() then return end
			mapvote_getCurrentGamemode(ply)
		end)
		table.insert(PMapVote.ConCommands, {["command"] = "mapvote_getCurrentGamemode", ["desc"] = "Print Information about the current Gamemode to Console"})
		
		concommand.Add("mapvote_genGamemodeNameList", function( ply, cmd, args ) 
			if ply and not ply:IsAdmin() then return end
			mapvote_genGamemodeNameList(ply)
		end)
		table.insert(PMapVote.ConCommands, {["command"] = "mapvote_genGamemodeNameList", ["desc"] = "Save a List of matching Gamemode Names and Gamemode Titles to data/mapvote"})
		
		-- Comandos para sistema de pesos de gamemodes
		concommand.Add("mapvote_showWeights", function( ply, cmd, args )
			if ply and not ply:IsAdmin() then return end
			
			local weights = {}
			if file.Exists("mapvote/gamemode_weights.json", "DATA") then
				weights = util.JSONToTable(file.Read("mapvote/gamemode_weights.json", "DATA"))
			end
			
			if table.IsEmpty(weights) then
				if ply then
					ply:ChatPrint("[MapVote] No hay pesos registrados aún. Se crearán automáticamente después de la primera votación.")
				else
					print("[MapVote] No hay pesos registrados aún.")
				end
				return
			end
			
			if ply then
				ply:ChatPrint("========== Pesos de Gamemodes ==========")
			else
				print("========== Pesos de Gamemodes ==========")
			end
			
			for gamemode, weight in SortedPairsByValue(weights, true) do
				local msg = string.format("%s: %d%% (%s)", gamemode, weight, 
					weight == 100 and "Sin penalización" or 
					weight == 0 and "BLOQUEADO" or 
					string.format("Penalizado %d%%", 100 - weight))
				
				if ply then
					ply:ChatPrint(msg)
				else
					print(msg)
				end
			end
		end)
		table.insert(PMapVote.ConCommands, {["command"] = "mapvote_showWeights", ["desc"] = "Muestra los pesos actuales de los gamemodes"})
		
		concommand.Add("mapvote_resetWeights", function( ply, cmd, args )
			if ply and not ply:IsSuperAdmin() then return end
			
			if file.Exists("mapvote/gamemode_weights.json", "DATA") then
				file.Delete("mapvote/gamemode_weights.json")
				local msg = "[MapVote] Todos los pesos de gamemodes han sido reseteados a 100%"
				if ply then
					ply:ChatPrint(msg)
				else
					print(msg)
				end
			else
				local msg = "[MapVote] No había archivo de pesos para resetear."
				if ply then
					ply:ChatPrint(msg)
				else
					print(msg)
				end
			end
		end)
		table.insert(PMapVote.ConCommands, {["command"] = "mapvote_resetWeights", ["desc"] = "Resetea todos los pesos de gamemodes a 100% (Solo SuperAdmin)"})
		
		
		
			fixRecentChanges()
		createPlayercountDependingGamemodes()
		createLocalRatingsFile()
		--createCSSMaps()
		createMapPreviewHierarchy()
		createGamemodePrefixes()
		createEnabledGamemodes()
		createMetaData()
		createConfig() 
			fixConfigChange()
		createGamemodeDesc()
		createStatistics()
		createMapPlayerLimits()
		createSteamRatingsFile()
		createMissingWSID()
		createRecentMapsAndGamemodes()
		--provideMissingWSIDForServer() --doesn't work as originally intended


		
		local activeGamemode = engine.ActiveGamemode()
		if not file.Exists( "mapvote/autoexec.json", "DATA" ) then file.Write( "mapvote/autoexec.json", util.TableToJSON({}) ) end
		timer.Simple( 5, function()
				local concoms = util.JSONToTable(file.Read("mapvote/autoexec.json", "DATA"))
				if table.IsEmpty(concoms) or not concoms[activeGamemode] then return end

				local temptable={}
				local temptable2={}
				temptable=string.Explode( "\n", concoms[activeGamemode] )
				
				for k,v in pairs (temptable) do
					local _commandLine = v:gsub("//.*$", "")
					_commandLine = string.TrimRight(_commandLine)

					if _commandLine:match("^%s*$") then continue end

					temptable2=string.Explode( " ", _commandLine )
					if #temptable2 == 5 then
						RunConsoleCommand( temptable2[1], temptable2[2], temptable2[3], temptable2[4], temptable2[5] )
						print("[MapVote] Ran command: ",temptable2[1]," ",temptable2[2]," ",temptable2[3]," ",temptable2[4]," ",temptable2[5])
					elseif #temptable2 == 4 then
						RunConsoleCommand( temptable2[1], temptable2[2], temptable2[3], temptable2[4] )
						print("[MapVote] Ran command: ",temptable2[1]," ",temptable2[2]," ",temptable2[3]," ",temptable2[4])
					elseif #temptable2 == 3 then
						RunConsoleCommand( temptable2[1], temptable2[2], temptable2[3] )
						print("[MapVote] Ran command: ",temptable2[1]," ",temptable2[2]," ",temptable2[3])
					elseif #temptable2 == 2 then
						RunConsoleCommand( temptable2[1], temptable2[2] )
						print("[MapVote] Ran command: ",temptable2[1]," ",temptable2[2])
					elseif #temptable2 == 1 then
						RunConsoleCommand( string.Trim(temptable2[1]),"" )
						print("[MapVote] Ran command: ",temptable2[1])
					end
				end
		end)
	

		net.Receive("PSY_MapVote_LoadConCommands", function(len, ply)
			if not ply:IsAdmin() then return end
			net.Start("PSY_MapVote_OfferConCommands")
				net.WriteTable(PMapVote.ConCommands)
			net.Send(ply)
		end)

		net.Receive("PSY_MapVote_ExecuteConCommands", function(len, ply)
			if not ply:IsAdmin() then return end
			local xcommand = net.ReadString()
			game.ConsoleCommand( xcommand.."\n" )
		end)
		
	end )

    AddCSLuaFile()
    AddCSLuaFile("mapvote/cl_mapvote.lua")
    include("mapvote/sv_mapvote.lua")
    include("mapvote/rtv.lua")
	
	if ulx == nil then
		hook.Add( "PlayerSay", "addMapvoteCommandWithoutUlx", function( ply, text )
			if ( string.find( string.lower(text),"!mapvote" )  ) then
				text = string.Explode( " ", text )
				if ply:IsSuperAdmin() then 
					PMapVote.Start(text[2], nil, nil, nil, "map")
					return
				end
			end
			if ( string.find( string.lower(text),"!gmvote" )  ) then
				text = string.Explode( " ", text )
				if ply:IsSuperAdmin() then 
					PMapVote.Start(text[2], nil, nil, nil, "gamemode")
					return
				end
			end
			if ( string.find( string.lower(text),"!unmapvote" ) or string.find( string.lower(text),"!ungmvote" )  ) then
				if ply:IsSuperAdmin() then 
					PMapVote.Cancel()
					return
				end
			end
		end )	
		concommand.Add("mapvote", function( ply, cmd, args ) 
			if not ply:IsSuperAdmin() then return end
			PMapVote.Start(args[1], nil, nil, nil, "map")
		end)
		concommand.Add("mapvote", function( ply, cmd, args ) 
			if not ply:IsSuperAdmin() then return end
			PMapVote.Start(args[1], nil, nil, nil, "gamemode")
		end)
		concommand.Add("unmapvote", function( ply, cmd, args ) 
			if not ply:IsSuperAdmin() then return end
			PMapVote.Cancel()
		end)
		concommand.Add("ungmvote", function( ply, cmd, args ) 
			if not ply:IsSuperAdmin() then return end
			PMapVote.Cancel()
		end)
	end
else
    include("mapvote/cl_mapvote.lua")
end

