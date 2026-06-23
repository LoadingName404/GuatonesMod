util.AddNetworkString("PSY_MapVoteStart")
util.AddNetworkString("PSY_MapVoteUpdate")
util.AddNetworkString("PSY_MapVoteCancel")
util.AddNetworkString("RTV_Delay")
util.AddNetworkString("PSY_MapVoteGamemodesDesc")
util.AddNetworkString("PSY_MapVoteMapStatistics")
util.AddNetworkString("PSY_MapVoteGamemodeStatistics")
util.AddNetworkString("PSY_MapVoteGamemodesList")
util.AddNetworkString("PSY_MapVoteCurrentGamemode")
util.AddNetworkString("PSY_MapVoteCountdownSound")
util.AddNetworkString("PSY_MapVoteRatingResults")
util.AddNetworkString("PSY_MapVoteSendRatingsTable")
util.AddNetworkString("PSY_MapVoteSendConfig")
util.AddNetworkString("PSY_MapVoteSendVersionInfo")
util.AddNetworkString("PSY_MapVoteSendHierarchy")
util.AddNetworkString("PSY_MapVoteAddons")
util.AddNetworkString("PSY_MapVoteCancel2")
util.AddNetworkString("PSY_MapVote_LoadConfig")
util.AddNetworkString("PSY_MapVote_SendConfig")
util.AddNetworkString("PSY_MapVoteSendWSID")
util.AddNetworkString("MapVote_SetPing")
util.AddNetworkString("MapVote_UpdatePing")
util.AddNetworkString("MapVote_requestVoterCache")
util.AddNetworkString("PSY_MapVoteUpdateReady")
util.AddNetworkString("PSY_MapVoteUpdateConfirmation")
util.AddNetworkString("PSY_mapvote_announceStart")
util.AddNetworkString("PSY_MapVotePlayerLimits")
util.AddNetworkString( "PSY_mapvote_getGamemodeTimeLimit" )

resource.AddWorkshop( "2428251124" )
gameevent.Listen("player_connect")

if file.Find("mapvote/logo.png", "DATA") then
	resource.AddSingleFile("data/mapvote/logo.png")
end

local allMaps = file.Find("maps/*.bsp", "GAME")
for k,v in ipairs(allMaps) do
	allMaps[k] = string.gsub(v, "%.bsp$", "")
end

PMapVote.Continued = false
PMapVote.VoterQueue = {}
PMapVote.IsProcessingQueue = false
PMapVote.VoterCache = {}
PMapVote.Announced = false
PMapVote.DelayTime = 3.7
PMapVote.GamemodePrefixes = {}

PMapVote.Blacklist = {}
PMapVote.Vote_Maps = {}
PMapVote.Gamemodes = {}
PMapVote.GamemodePrefixes = {}
PMapVote.VotedGamemodeTitle = nil
PMapVote.VotedGamemode = nil
PMapVote.CountDown = nil
PMapVote.RatingResults = {}
PMapVote.Rating_Changed = false

function CalculateWilsonScore(up, down)
	local n = up + down
	if n == 0 then return 0 end

	local z = 1.96
	local phat = up / n

	local numerator = phat + (z * z) / (2 * n) - z * math.sqrt((phat * (1 - phat) + (z * z) / (4 * n)) / n)
	local denominator = 1 + (z * z) / n

	return math.Round(numerator / denominator, 2)
end

local function getMapPreviewHierarchy()
	local xtable = util.JSONToTable(file.Read("mapvote/mappreviewhierarchy.json", "DATA"))
	if GetConVar("mapvote_debug"):GetBool() then print("[MapVote_debug] Reading file mappreviewhierarchy.json") PrintTable(xtable) end
	return xtable
end

local function readLocalRatingsFile()
	local xtable = {}
	if file.Exists( "mapvote/local_ratings.json", "DATA" ) then
		xtable = util.JSONToTable(file.Read("mapvote/local_ratings.json", "DATA"))
	end
	if GetConVar("mapvote_debug"):GetBool() then print("[MapVote_debug] Reading file local_ratings.json") PrintTable(xtable) end
	return xtable
end

local function readSteamRatingsFile()
	local xtable = {}
	if file.Exists( "mapvote/steam_ratings.json", "DATA" ) then
		xtable = util.JSONToTable(file.Read("mapvote/steam_ratings.json", "DATA"))
	end
	if GetConVar("mapvote_debug"):GetBool() then print("[MapVote_debug] Reading file steam_ratings.json") PrintTable(xtable) end
	return xtable
end

local function readStatisticsFile()
	local xtable = util.JSONToTable(file.Read("mapvote/statistics.json", "DATA"))
	if GetConVar("mapvote_debug"):GetBool() then print("[MapVote_debug] Reading file statistics.json") PrintTable(xtable) end
	return xtable
end

local function sortByRating(xtable)
	local x1 = {}
	if PMapVote.Config.UseSteamRatings then
		x1 = readSteamRatingsFile()
	else
		x1 = readLocalRatingsFile()
	end

	table.sort( xtable, function(a, b)
		if not x1[a] then x1[a] = {["score"] = 0} end
		if not x1[b] then x1[b] = {["score"] = 0} end
		return (x1[a]["score"] > x1[b]["score"])
	end)
	return xtable
end

local function sortByPlaycount(xtable)
	local x1 = readStatisticsFile()
	table.sort( xtable, function(a, b)
		if not x1[a] then x1[a] = 0 end
		if not x1[b] then x1[b] = 0 end
		return (x1[a] > x1[b])
	end)
	return xtable
end

local function ProcessVoterQueue()
    if #PMapVote.VoterQueue > 0 then
        local ply = PMapVote.VoterQueue[1].target
        if IsValid(ply) then
            PMapVote.IsProcessingQueue = true
			if not table.IsEmpty(PMapVote.VoterQueue) then
					net.Start("PSY_MapVoteUpdate")
						net.WriteUInt(PMapVote.UPDATE_VOTE, 3)
						net.WriteEntity(PMapVote.VoterQueue[1].player)
						net.WriteUInt(PMapVote.VoterQueue[1].map_id, 32)
					net.Send(ply)
				net.Start("PSY_MapVoteUpdateReady")
				net.Send(ply)
			end

			net.Receive("PSY_MapVoteUpdateConfirmation", function(len, ply)
				PMapVote.IsProcessingQueue = false
				table.remove(PMapVote.VoterQueue, 1)
				ProcessVoterQueue()
			end)
        end
    end
end

net.Receive("MapVote_requestVoterCache", function(len, ply)
    for k,v in ipairs(PMapVote.VoterCache) do
		table.insert(PMapVote.VoterQueue, {["target"] = ply, ["player"] = v.player, ["map_id"] = v.map_id})
	end
    if not PMapVote.IsProcessingQueue then
        ProcessVoterQueue()
    end
end)

net.Receive("MapVote_SetPing", function(len, ply)
    local x = net.ReadInt(32)
    local y = net.ReadInt(32)
    local steamID = net.ReadString()
	local x1 = net.ReadInt(16)
	local y1 = net.ReadInt(16)
    net.Start("MapVote_UpdatePing")
        net.WriteInt(x, 32)
        net.WriteInt(y, 32)
        net.WriteString(steamID)
		net.WriteInt(x1, 16)
        net.WriteInt(y1, 16)
    net.Broadcast()
end)

net.Receive("PSY_MapVoteUpdate", function(len, ply)
    if(PMapVote.Allow) then
        if(IsValid(ply)) then
            local update_type = net.ReadUInt(3)
            
            if(update_type == PMapVote.UPDATE_VOTE) then
                local map_id = net.ReadUInt(32)
                
                if(PMapVote.CurrentMaps[map_id]) then
                    PMapVote.Votes[ply:SteamID()] = map_id
                    table.insert(PMapVote.VoterCache, {["player"] = ply, ["map_id"] = map_id})
                    net.Start("PSY_MapVoteUpdate")
                        net.WriteUInt(PMapVote.UPDATE_VOTE, 3)
                        net.WriteEntity(ply)
                        net.WriteUInt(map_id, 32)
                    net.Broadcast()
                end
            end
        end
    end
end)

function CoolDownDoStuff()
	if PMapVote.Config.MapCooldown and PMapVote.GamemodeVoteCompleted then 
		local cooldownnum = PMapVote.Config.MapsBeforeRevote or 3

		if #PMapVote.recentMaps == cooldownnum then 
			table.remove(PMapVote.recentMaps)
		end
		

		local curmap = game.GetMap():lower()

		if not table.HasValue(PMapVote.recentMaps, curmap) then
			table.insert(PMapVote.recentMaps, 1, curmap)
		end

		file.Write("mapvote/recentmaps.json", util.TableToJSON(PMapVote.recentMaps))
	end

	if PMapVote.Config.GamemodeCooldown and not PMapVote.GamemodeVoteCompleted then
		local cooldownnum = PMapVote.Config.MapsBeforeRevote or 2

		if #PMapVote.recentGamemodes == cooldownnum then 
			table.remove(PMapVote.recentGamemodes)
		end
		

		local curgm = engine.ActiveGamemode()

		if not table.HasValue(PMapVote.recentGamemodes, curgm) then
			table.insert(PMapVote.recentGamemodes, 1, curgm)
		end

		file.Write("mapvote/recentgamemodes.json", util.TableToJSON(PMapVote.recentGamemodes))
	end
	
end

local function notifyPlayers(msg)
	timer.Simple( 0.1, function()
		for i, ply in pairs( player.GetHumans() ) do
			ply:ChatPrint( msg )
		end
	end)
end

local function sendConfig(target)
	local _table = PMapVote.Config
	if target == nil then
		net.Start("PSY_MapVoteSendConfig")
			net.WriteTable(_table)
		net.Broadcast()
	else
		net.Start("PSY_MapVoteSendConfig")
			net.WriteTable(_table)
		net.Send(target)
	end
end

local function sendVersion(target)
	local _version = tostring(PMapVote.MetaData["version"])
	if target == nil then
		net.Start("PSY_MapVoteSendVersionInfo")
			net.WriteString(_version)
		net.Broadcast()
	else
		net.Start("PSY_MapVoteSendVersionInfo")
			net.WriteString(_version)
		net.Send(target)
	end
end

local function sendWSID(_table, _target)
	if _target == nil then
		net.Start("PSY_MapVoteSendWSID")
			net.WriteTable(_table)
		net.Broadcast()
	else
		net.Start("PSY_MapVoteSendWSID")
			net.WriteTable(_table)
		net.Send(_target)
	end
end

local function sendMapPreviewHierarchy(target)
	local xTable = getMapPreviewHierarchy()
	if target == nil then
		net.Start("PSY_MapVoteSendHierarchy")
			net.WriteTable(xTable)
		net.Broadcast()
	else
		net.Start("PSY_MapVoteSendHierarchy")
			net.WriteTable(xTable)
		net.Send(target)
	end
end

local function sendAddons(target)
	local addons = engine.GetAddons()
	local addonsStripped = {}
	for k, v in pairs(addons) do
		addonsStripped[k] = 
		{
			["title"] = v.title,
			["wsid"] = v.wsid,
			["tags"] = v.tags
		}
	end
	if addonsStripped != nil and target == nil then
		net.Start("PSY_MapVoteAddons")
			net.WriteTable( addonsStripped )
		net.Broadcast()
	elseif addonsStripped != nil then
		net.Start("PSY_MapVoteAddons")
			net.WriteTable( addonsStripped )
		net.Send(target)
	end
end

local function sendGamemodeDescriptions(target)
	if file.Exists( "mapvote/gamemodesdesc.json", "DATA" ) then --reads the MapVotesGamemodesDesc.json file to receive gamemode descriptions
		GamemodesDesc=util.JSONToTable(file.Read( "mapvote/gamemodesdesc.json", "DATA")) 
		if target == nil then
			net.Start("PSY_MapVoteGamemodesDesc")
				net.WriteTable(GamemodesDesc)
			net.Broadcast()
		else
			net.Start("PSY_MapVoteGamemodesDesc")
				net.WriteTable(GamemodesDesc)
			net.Send(target)
		end
	end
end

local function sendGamemodes(target)
	
	local xlist = {}
	for k,v in ipairs(engine.GetGamemodes()) do
		xlist[v.title] = v.name
	end

	if target == nil then
		net.Start("PSY_MapVoteGamemodesList")
			net.WriteTable( xlist )
		net.Broadcast()
		
		net.Start("PSY_MapVoteCurrentGamemode")
			net.WriteString( engine.ActiveGamemode() )
		net.Broadcast()
	else
		net.Start("PSY_MapVoteGamemodesList")
			net.WriteTable( xlist )
		net.Send(target)
		
		net.Start("PSY_MapVoteCurrentGamemode")
			net.WriteString( engine.ActiveGamemode() )
		net.Send(target)
	end
end


local function detectInstalledGamemodes()
	if file.Exists( "mapvote/gamemodesenabled.json", "DATA" ) then --reads the gamemodesenabled.json file to receive enabled/disabled gamemodes
		gamemodesenabledjson = util.JSONToTable(file.Read( "mapvote/gamemodesenabled.json", "DATA")) 
	end
	for k, gm in ipairs(engine.GetGamemodes()) do
		local gmname = gm.name
		if PMapVote.Config.PlayercountDependingGamemodes then --automatically detect installed gamemodes if limited to playercount
			if gamemodesenabledjson[gmname]=="enabled" and PlayercountDependingGamemodes[gmname]["min"] <= #player.GetHumans() and PlayercountDependingGamemodes[gmname]["max"] >= #player.GetHumans() and ( PMapVote.Config.GamemodeCooldown and not table.HasValue(PMapVote.recentGamemodes, gmname) or not PMapVote.Config.GamemodeCooldown ) then
				PMapVote.Gamemodes[#PMapVote.Gamemodes+1]=gmname	
			end
		elseif gamemodesenabledjson[gmname]=="enabled" and ( PMapVote.Config.GamemodeCooldown and not table.HasValue(PMapVote.recentGamemodes, gmname) or not PMapVote.Config.GamemodeCooldown ) then --automatically detect installed gamemodes
			PMapVote.Gamemodes[#PMapVote.Gamemodes+1]=gmname	
		end
	end
	if #PMapVote.Gamemodes<2 then --skip gamemode vote if there's only one gamemode
		PMapVote.GamemodeVoteCompleted=true 
		PMapVote.VotedGamemode=PMapVote.Gamemodes[1] 
		return #PMapVote.Gamemodes
	end
	if GetConVar("mapvote_debug"):GetBool() then print("[MapVote_debug] Detecting installed Gamemodes") PrintTable(PMapVote.Gamemodes) end
end

local function findMaps()
	PMapVote.GamemodePrefixes={}
	
	if table.IsEmpty(PMapVote.GamemodePrefixes) then
		if file.Exists( "mapvote/gamemodes.json", "DATA" ) then --reads the gamemodes.json file to receive map prefixes
			PMapVote.GamemodePrefixes=util.JSONToTable(file.Read( "mapvote/gamemodes.json", "DATA")) 
		end
	end

	if PMapVote.GamemodePrefixes[PMapVote.VotedGamemode] and not table.IsEmpty(PMapVote.GamemodePrefixes[PMapVote.VotedGamemode]) then 
		PMapVote.GamemodePrefixes=PMapVote.GamemodePrefixes[PMapVote.VotedGamemode] or "*"
	else
		PMapVote.GamemodePrefixes = {"*"}
		-- for k, gm in ipairs(engine.GetGamemodes()) do 
		-- 	if gm.name==PMapVote.VotedGamemode then 
		-- 		local temporarystring=gm.maps
		-- 		PMapVote.GamemodePrefixes=string.Explode("|", temporarystring) 
		-- 		break
		-- 	end
		-- end
				
		-- for h=1, #PMapVote.GamemodePrefixes do --remove the ^ at the beginning of each map name if found
		-- 	if string.sub( PMapVote.GamemodePrefixes[h], 1, 1 ) == "^" then 
		-- 		PMapVote.GamemodePrefixes[h]=string.sub( PMapVote.GamemodePrefixes[h], 2, nil ) 
		-- 	end 
		-- end 
	end
	if GetConVar("mapvote_debug"):GetBool() then print("[MapVote_debug] Finding Prefix for Gamemode") PrintTable(PMapVote.GamemodePrefixes) end
end

local function getVotedGamemodeTitle()
	for k, gm in pairs(engine.GetGamemodes()) do 
		if ( PMapVote.VotedGamemode == gm.name ) then 
			PMapVote.VotedGamemodeTitle = gm.title
			break
		end
	end
end

local function receiveCSSFilter()
	--local xtable = util.JSONToTable(file.Read("mapvote/cssmaps.json", "DATA"))
	local CSSMapsDefault = {
		"cs_assault",
		"cs_compound",
		"cs_havana",
		"cs_italy",
		"cs_meridian",
		"cs_militia",
		"cs_office",
		"cs_office_unlimited_oc",
		"de_aztec",
		"de_cbble",
		"de_chateau",
		"de_dust",
		"de_dust2",
		"de_inferno",
		"de_nuke",
		"de_piranesi",
		"de_port",
		"de_prodigy",
		"de_tides",
		"de_train"
	}
	return CSSMapsDefault
end

local function receiveBlacklist()
	if file.Exists( "ulx/gamemodes/" .. PMapVote.VotedGamemodeTitle .. "/votemaps.txt", "DATA" ) then --ulx gamemode specific map Blacklist
		PMapVote.Blacklist=file.Read( "ulx/gamemodes/" .. PMapVote.VotedGamemodeTitle .. "/votemaps.txt", "DATA" )
		PMapVote.Blacklist=string.Explode( "\n", PMapVote.Blacklist )
	elseif file.Exists( "ulx/votemaps.txt", "DATA" ) then --use general ulx map PMapVote.Blacklist if there is no gamemode specific one
		PMapVote.Blacklist=file.Read( "ulx/votemaps.txt", "DATA" )
		PMapVote.Blacklist=string.Explode( "\n", PMapVote.Blacklist )
	end

	if PMapVote.Config.FilterCSSMaps then
		local xCSSMaps = receiveCSSFilter()
		table.Add( PMapVote.Blacklist, xCSSMaps )
	end

	if GetConVar("mapvote_debug"):GetBool() then print("[MapVote_debug] Reading Map Blacklist from ULXs ulx/gamemodes/" .. PMapVote.VotedGamemodeTitle .. "/votemaps.txt") PrintTable(PMapVote.Blacklist) end
end

local function addFinalMaps()
	for k, map in RandomPairs(allMaps) do
		if ( (PMapVote.Config.MapCooldown and table.HasValue(PMapVote.recentMaps, map)) or table.HasValue(PMapVote.Vote_Maps, map) ) then continue end
		for k, v in pairs(PMapVote.GamemodePrefixes) do
			if ConVarExists( "ulx_votemapmapmode" ) and GetConVar("ulx_votemapmapmode"):GetInt() == 0 then
				if ( string.find(map, "^"..v) and table.HasValue( PMapVote.Blacklist, map) ) or v=="*" then --only add map when in PMapVote.Blacklist
					PMapVote.Vote_Maps[#PMapVote.Vote_Maps + 1] = map
					break
				end
			else
				if ( string.find(map, "^"..v) and not table.HasValue( PMapVote.Blacklist, map ) ) or v=="*" then --only add map when not in PMapVote.Blacklist
					PMapVote.Vote_Maps[#PMapVote.Vote_Maps + 1] = map
					break
				end
			end
		end

	end

	for i=1, #PMapVote.GamemodePrefixes do --add maps that are in the gamemode's prefixes
		if ( (PMapVote.Config.MapCooldown and table.HasValue(PMapVote.recentMaps, PMapVote.GamemodePrefixes[i])) or table.HasValue(PMapVote.Vote_Maps, map) ) then continue end
		if table.HasValue( allMaps, PMapVote.GamemodePrefixes[i] ) and not table.HasValue( PMapVote.Vote_Maps, PMapVote.GamemodePrefixes[i] ) then
			PMapVote.Vote_Maps[#PMapVote.Vote_Maps+1]=PMapVote.GamemodePrefixes[i]
		end
	end

	if GetConVar("mapvote_debug"):GetBool() then print("[MapVote_debug] Adding final maps for mapvote") PrintTable(PMapVote.Vote_Maps) end
end

local function checkWithPlayerLimits()
	if PMapVote.Config.PlayercountDependingMaps and PMapVote.Config.handlePlayercountAffectedMaps == "Remove from Mapvote" then
		local _playerCount = #player.GetHumans()
		for i = #PMapVote.Vote_Maps, 0, -1 do
			local _map = PMapVote.Vote_Maps[i]
			local _gamemode = PMapVote.VotedGamemode
			if PMapVote.MapSizes[_map] and PMapVote.MapSizes[_map][_gamemode] and PMapVote.MapSizes[_map][_gamemode].sizeMin <= _playerCount and PMapVote.MapSizes[_map][_gamemode].sizeMax >= _playerCount then
				if GetConVar("mapvote_debug"):GetBool() then print("[MapVote_debug] Excluded Map ".._map.." from Mapvote due to Player Limit") end
				table.remove(PMapVote.Vote_Maps, i)
			end
		end
	end
end


local function checkMapLimitExceeded()
	if PMapVote.Config.ReplayMapButton == true and PMapVote.GamemodeVoteCompleted == true then
		table.RemoveByValue( PMapVote.Vote_Maps, game.GetMap() )
	end

	if (PMapVote.GamemodeVoteCompleted and MV and nominations_backup and engine.ActiveGamemode() == "deathrun") then
		local vote_maps_backup = {}
		local nominations_backup = {}
		table.CopyFromTo( PMapVote.Vote_Maps, vote_maps_backup )
		table.CopyFromTo( MV.Nominations, nominations_backup )
		
		while #PMapVote.Vote_Maps<limit do
			if #nominations_backup > 1 then -- Deathrun nominate
				local randnum = math.random( 0, #nominations_backup - 1 )
				table.insert( PMapVote.Vote_Maps, nominations_backup[ randnum ] )
				table.remove( nominations_backup, randnum )
			elseif #vote_maps_backup > 1 then
				local randnum = math.random( 0, #vote_maps_backup - 1 )
				if not table.HasValue( PMapVote.Vote_Maps, vote_maps_backup[randnum] ) then
					table.insert( PMapVote.Vote_Maps, vote_maps_backup[randnum] )
				end
				table.remove( vote_maps_backup, randnum )
			else
				break
			end
		end
	elseif (#PMapVote.Vote_Maps>limit) then
		if GetConVar("mapvote_debug"):GetBool() then print("[MapVote_debug] Map Limit exceeded. Applying Map Selection Logic") end
		xMapSelectionMode = PMapVote.Config.MapSelectionMode
		if xMapSelectionMode == "Random" then
			while #PMapVote.Vote_Maps>limit do 
				table.remove( PMapVote.Vote_Maps, math.random( 1,#PMapVote.Vote_Maps ))
			end
		elseif xMapSelectionMode == "Highest Rating" then
			local sortedTable = sortByRating(PMapVote.Vote_Maps)
			while #PMapVote.Vote_Maps>limit do 
				table.RemoveByValue( PMapVote.Vote_Maps, table.remove( sortedTable ) )
			end
		elseif xMapSelectionMode == "Least Played" then
			local sortedTable = sortByPlaycount(PMapVote.Vote_Maps)
			while #PMapVote.Vote_Maps>limit do 
				table.RemoveByValue( PMapVote.Vote_Maps, table.remove( sortedTable, 1 ) )
			end
		elseif xMapSelectionMode == "50/50 Highest Rating & Least Played" then
			local playCountSorted = {}
			table.CopyFromTo(sortByPlaycount(PMapVote.Vote_Maps), playCountSorted)
			local ratingSorted = {}
			table.CopyFromTo(sortByRating(PMapVote.Vote_Maps), ratingSorted)
			table.Empty(PMapVote.Vote_Maps)

			for i = 1, (math.floor(limit/2) + limit%2) do
				table.insert( PMapVote.Vote_Maps, table.remove(playCountSorted) )
				if table.IsEmpty(playCountSorted) then break end
			end
			for i = (math.floor(limit/2) + limit%2 + 1), limit do
				table.insert( PMapVote.Vote_Maps, table.remove(ratingSorted, 1) )
				if table.IsEmpty(ratingSorted) then break end
			end
		end
	end
	
end

local function sortMapsGamemodes()
	table.sort(PMapVote.Vote_Maps) 
end

local function shuffleMapsGamemodes()
	table.Shuffle(PMapVote.Vote_Maps)
end

local function printErrorMessage()
	print("[Mapvote] I couldn't find any maps. Is there something wrong?") 
	print("[Mapvote] Chosen gamemode is: "..PMapVote.VotedGamemode)
	print("[Mapvote] Available Maps are: ")
	PrintTable(PMapVote.Vote_Maps)
	print("[Mapvote] Viable Prefixes are: ")
	PrintTable(PMapVote.GamemodePrefixes)
	print("Cooldown Maps are: ")
	PrintTable(PMapVote.recentMaps)
	if not table.IsEmpty(PMapVote.Blacklist) then
		print("ULX blacklisted maps are: ")
		PrintTable(PMapVote.Blacklist)
	end
	notifyPlayers("Mapvote cancelled. No maps found. See Server Console for details")
	timer.Destroy("PSY_MapVote")
end



local function addReplayMapButton()
	--apparently some gamemodes stop working when extending the current map so let's do a PMapVote.Blacklist
	local blackListedGamemodes = PMapVote.extendGamemodeBlacklist

	if (table.HasValue(blackListedGamemodes, engine.ActiveGamemode())) then
		table.insert(PMapVote.Vote_Maps, 1, "REPLAY MAP AND GM") 
		return
	end
	table.insert(PMapVote.Vote_Maps, 1, "EXTEND CURRENT MAP") 
	return
end

local function insertRandomButton()
	table.insert(PMapVote.Vote_Maps,1,"RANDOM")
end

local function sendMapsGamemodes(target)
	if target == nil then
		net.Start("PSY_MapVoteStart") --send maps/gamemodes to client
			net.WriteUInt(#PMapVote.Vote_Maps, 32)
			for i = 1, #PMapVote.Vote_Maps do
				net.WriteString(PMapVote.Vote_Maps[i])
			end
			net.WriteBool ( PMapVote.GamemodeVoteCompleted )
			net.WriteUInt( length, 32 )
		net.Broadcast()
	else
		net.Start("PSY_MapVoteStart") --send maps/gamemodes to client
			net.WriteUInt(#PMapVote.Vote_Maps, 32)
			for i = 1, #PMapVote.Vote_Maps do
				net.WriteString(PMapVote.Vote_Maps[i])
			end
			net.WriteBool ( PMapVote.GamemodeVoteCompleted )
			net.WriteUInt( PMapVote.CountDown, 32 )
		net.Send(target)
	end
end

local function sendMapPlayerLimits(_target)
	
	if not ( PMapVote.Config.PlayercountDependingMaps and PMapVote.Config.handlePlayercountAffectedMaps == "Show indicator" ) or PMapVote.mapPlayerLimitGamemodes[PMapVote.VotedGamemode] == nil then return end
	if PMapVote.selectedMapSizes == nil then
		PMapVote.selectedMapSizes = {}
		for a, b in pairs(PMapVote.MapSizes) do
			if table.HasValue(PMapVote.Vote_Maps, a) then
				if ( b[PMapVote.VotedGamemode] ) then
					PMapVote.selectedMapSizes[a] = b[PMapVote.VotedGamemode]
					break
				end
			end
		end
	end
	
	if _target == nil then
		net.Start("PSY_MapVotePlayerLimits")
			net.WriteTable(PMapVote.selectedMapSizes)
		net.Broadcast()
	else
		net.Start("PSY_MapVotePlayerLimits")
			net.WriteTable(PMapVote.selectedMapSizes)
		net.Send(_target)
	end
end

local function sendStatistics(target)
	local mapvote_statistics = readStatisticsFile()
	local mapvote_statistics_map = {}
	for i = 1, #PMapVote.Vote_Maps do	
		mapvote_statistics_map[PMapVote.Vote_Maps[i]] = mapvote_statistics[PMapVote.Vote_Maps[i]] or 0
	end

	if target == nil then
		net.Start("PSY_MapVoteMapStatistics")
			net.WriteTable(mapvote_statistics_map)
		net.Broadcast()
	else
		net.Start("PSY_MapVoteMapStatistics")
			net.WriteTable(mapvote_statistics_map)
		net.Send(target)
	end
end

local function prepareGamemodeVote()
	print("[MapVote] Starting Gamemode Vote...")
	if GamemodeDesc then 
		sendGamemodeDescriptions()
	end
	sendGamemodes()
	is_expression = false
	PMapVote.Vote_Maps = {}
	PMapVote.Gamemodes = {} --effective gamemodes for gamemode vote
	local decider = detectInstalledGamemodes()
	
	if decider == 1 then return false elseif decider == 0 then return 0 end
	for i=1,#PMapVote.Gamemodes do
		PMapVote.Vote_Maps[i]=PMapVote.Gamemodes[i]
	end
	
	if PMapVote.Config.SortMapsBy == "name" then --sorts maps / gamemodes if set to true in config file
		sortMapsGamemodes()
	elseif PMapVote.Config.SortMapsBy == "rating" then
		PMapVote.Vote_Maps = sortByRating(PMapVote.Vote_Maps)
	elseif PMapVote.Config.SortMapsBy == "random" then
		shuffleMapsGamemodes()
	elseif PMapVote.Config.SortMapsBy == "playcount" then
		PMapVote.Vote_Maps = sortByPlaycount(PMapVote.Vote_Maps)
	end
	
	
	if PMapVote.Config.ReplayMapButton then --adds replay current map button if set to true in config file
		addReplayMapButton()
	end
		
	insertRandomButton()
	ConvertGamemodes(PMapVote.Vote_Maps,PMapVote.Vote_Maps) --change internal gamemode names to more readable ones
	sendMapsGamemodes()
	ConvertGamemodes(PMapVote.Vote_Maps,PMapVote.Vote_Maps) --change internal gamemode names to more readable ones
	if PMapVote.Config.Statistics then
		sendStatistics()		
	end
end

local function prepareMapVote()
	print("[MapVote] Starting Mapvote...")
	is_expression = false
    PMapVote.Vote_Maps = {}
	
	PMapVote.GamemodePrefixes = {}
	findMaps()--finds suitable maps depending on stored map prefixes for chosen gamemode
	getVotedGamemodeTitle()
	receiveBlacklist()
	addFinalMaps()
	checkWithPlayerLimits()
	checkMapLimitExceeded()
	if (PMapVote.Config.GamemodesAndMapsHaveRatings) then
		sendRatingsTable()
	end
	
	if PMapVote.Config.SortMapsBy == "name" then 
		sortMapsGamemodes()
	elseif PMapVote.Config.SortMapsBy == "rating" then
		PMapVote.Vote_Maps = sortByRating(PMapVote.Vote_Maps)
	elseif PMapVote.Config.SortMapsBy == "random" then
		shuffleMapsGamemodes()
	end
		

	if #PMapVote.Vote_Maps==1 then
		PMapVote.Change(PMapVote.VotedGamemode,PMapVote.Vote_Maps[1],"[Mapvote] Mapvote has been skipped since there's just one viable map")
		return
	elseif #PMapVote.Vote_Maps<1 then 
		printErrorMessage()
		closeClientPanel()
		PMapVote.GamemodeVoteCompleted = false
		PMapVote.Cancel()
		return false
	end
	
	
	if PMapVote.Config.ReplayMapButton then --adds replay current map button if set to true in config file
		addReplayMapButton()
	end
		
	
	insertRandomButton()
	sendMapsGamemodes()
	sendMapPlayerLimits()
	
	if PMapVote.Config.Statistics then
		sendStatistics()		
	end
end

local function announceMapVote()
	PMapVote.Announced = true
	net.Start("PSY_mapvote_announceStart")
	net.Broadcast()
end

function PMapVote.Start(xlength, xcurrent, xlimit, xprefix, override)
	if GetConVar("mapvote_debug"):GetBool() then print("[MapVote_debug] Starting MapVote with config") PrintTable(PMapVote.Config) end
	if LockedTime then
		if CurTime() < LockedTime then 
			timer.Simple(0.1, function()
				GetGlobalEntity( "MapVoteCallingPly" ):ChatPrint( "MapVote cancelled. A recent MapVote has been unsuccessful. You can start a new one in".." "..math.Round(LockedTime-CurTime()).." ".."seconds")
			end)
		return end
	end

	if inprogress then 
		return 
	else
		inprogress = true
	end

	if not PMapVote.Announced then
		announceMapVote()
	end

	timer.Simple(PMapVote.DelayTime, function()
		PMapVote.DelayTime = 0
		if (#player.GetHumans() == 0) then
			changeNow(engine.ActiveGamemode(),game.GetMap())
			print("[MapVote] No Players online. Reloading gamemode and map")
		end
		
		if file.Exists( "mapvote/config.txt", "DATA" ) then
			PMapVote.Config = util.JSONToTable(file.Read("mapvote/config.txt", "DATA"))
		else
			PMapVote.Config = {}
		end

		if PMapVote.Config==nil then 
			notifyPlayers("[MapVote] ERROR. Mapvote Config File contains a typo!") 
			closeClientPanel()
			PMapVote.Cancel() 
			return 
		end
		
		if xlength == 998 then xlength = nil end
		if (xlength ~= nil) then length2 = xlength else length2 = PMapVote.Config.GamemodeTimeLimit end
		if (PMapVote.Config.MapLimit ~= nil) then limit = PMapVote.Config.MapLimit else limit = 24 end
		if (PMapVote.Config.MapPreviews ~= nil) then previews = PMapVote.Config.MapPreviews else previews = true end
		if (PMapVote.Config.GamemodeDesc ~= nil) then GamemodeDesc = PMapVote.Config.GamemodeDesc else GamemodeDesc = true end
		if (PMapVote.Config.GamemodeVote ~= nil) then if (PMapVote.Config.GamemodeVote == false and OverrideGamemodeSkipConfig ~= true) then PMapVote.GamemodeVoteCompleted = true PMapVote.VotedGamemode = engine.ActiveGamemode() OverrideGamemodeSkipConfig = false if length2~=nil then length = length2 else length = PMapVote.Config.MapvoteTimeLimit end end end
		if (PMapVote.Config.PlayercountDependingGamemodes ~= nil) then 
			if PMapVote.Config.PlayercountDependingGamemodes then
				PlayercountDependingGamemodes = util.JSONToTable( file.Read( "mapvote/gamemodeplayerlimits.json", "DATA") ) 
			end
		end
		if override == "gamemode" then
			PMapVote.GamemodeVoteCompleted = false
		elseif override == "map" then
			PMapVote.GamemodeVoteCompleted = true
			length = xlength or PMapVote.Config.MapvoteTimeLimit
			PMapVote.VotedGamemode = engine.ActiveGamemode()
		end
		sendAddons()
		sendConfig()
		sendVersion()
		sendWSID(PMapVote.AddonWSID)
		sendMapPreviewHierarchy()
		

		InitMapVote()
	end)
end

function InitMapVote()
	
	
	if not PMapVote.GamemodeVoteCompleted then
		if length2~=nil then 
			length = length2
		else 
			length = PMapVote.Config.GamemodeTimeLimit 
		end
		
		local decider = prepareGamemodeVote()
		if (PMapVote.Config.GamemodesAndMapsHaveRatings ~= nil and PMapVote.Config.GamemodesAndMapsHaveRatings) then
			sendRatingsTable()
		end
		if decider == false then 
			prepareMapVote() 
		elseif decider == 0 then 
			notifyPlayers("Mapvote cancelled because there are no gamemodes") 
			PMapVote.GamemodeVoteCompleted = false 
			return 
		end
	elseif PMapVote.GamemodeVoteCompleted then
		if prepareMapVote() == false then return end
	end
	

	
	-----------------------------------------------------------
    PMapVote.Allow = true
    PMapVote.CurrentMaps = PMapVote.Vote_Maps
    PMapVote.Votes = {}
	--Start hook for late joiners
		PMapVote.CountDown = length - 1
		if timer.Exists("PMapVote.CountDown") then timer.Remove("PMapVote.CountDown") end 
		timer.Create( "PMapVote.CountDown", 1, PMapVote.CountDown, function() --keep track of MapVote Timer
			PMapVote.CountDown = PMapVote.CountDown - 1
		end)
		
		local load_queue = {}
		hook.Add( "PlayerInitialSpawn", "mapVoteLateJoiners", function( ply )
			load_queue[ ply ] = true
		end )

		hook.Add( "StartCommand", "mapVoteLateJoiners", function( ply, cmd )
			if load_queue[ ply ] and not cmd:IsForced() then
				load_queue[ ply ] = nil
				
				sendAddons(ply)
				sendConfig(ply)
				sendVersion(ply)
				sendWSID(PMapVote.AddonWSID, ply)
				sendMapPreviewHierarchy(ply)
				sendRatingsTable(ply)
				sendGamemodeDescriptions(ply)
				sendGamemodes(ply)
				sendMapsGamemodes(ply)
				sendMapPlayerLimits(ply)
			end
		end )
	--End hook for late joiners
	
    timer.Create("PSY_MapVote", length, 1, function()
	
        PMapVote.Allow = false
        local map_results = {}
        
        for k, v in pairs(PMapVote.Votes) do
            if(not map_results[v]) then
                map_results[v] = 0
            end
            
            for k2, v2 in pairs(player.GetHumans()) do
                if(v2:SteamID() == k) then
                    if(v2:IsAdmin() and PMapVote.Config.AdminsHaveMoreVotePower) then
                        map_results[v] = map_results[v] + 2
                    else
                        map_results[v] = map_results[v] + 1
                    end
                end
            end
            
        end
		
		CoolDownDoStuff()

		local function whoWon(xmap_results)
			--Most Votes wins, Least Votes wins, Random from all Voted, Weighted by Amount of Votes
			local xmode = PMapVote.Config.voteWinnerMode
			if table.Count(xmap_results) == 0 then return math.random(1,#PMapVote.Vote_Maps) end
			if xmode == "Most Votes wins" then
				return table.GetWinningKey(xmap_results)
			elseif xmode == "Least Votes wins" then
				local lowestValue = 1000
				local lowestKey = 0
				for k,v in pairs(xmap_results) do
					if v <= lowestValue then
						lowestValue = v
						lowestKey = k
					end
				end
				return lowestKey
			elseif xmode == "Random from all Voted" then
				return table.Random(table.GetKeys(xmap_results))
			elseif xmode == "Weighted by Amount of Votes" then
				local sum = 0
				for k,v in pairs(xmap_results) do
					sum = sum+v
				end
				local chances = {}
				for k,v in pairs(xmap_results) do
					chances[k] = v/sum
				end
				local rand = math.Rand(0, 1)
				local cumulative = 0
				for name, chance in pairs(chances) do
					cumulative = cumulative + chance
					if rand <= cumulative then
						return name
					end
				end
			end
		end
        local winner = whoWon(map_results)
        net.Start("PSY_MapVoteUpdate")
            net.WriteUInt(PMapVote.UPDATE_WIN, 3)
            net.WriteUInt(winner, 32)
        net.Broadcast()
        
        local map = PMapVote.CurrentMaps[winner]
		if map == "REPLAY MAP AND GM" then
			timer.Simple(4, function()
				hook.Run("MapVoteChange", game.GetMap())
				PMapVote.Change(engine.ActiveGamemode(),game.GetMap(),"[MapVote] Changing Gamemode and Map")
			end)
        elseif map == "EXTEND CURRENT MAP" then
			timer.Simple(4, function()
				closeClientPanel()
				PMapVote.Allow = true
				PMapVote.Cancel()
				RTV2.resetVotes()
						
				if timer.Exists("GamemodeTimeLimitTimer") then PMapVote.StartGamemodeTimer() end
				notifyPlayers("[PMapVote] Current Gamemode and Map extended.")

				if engine.ActiveGamemode() == "terrortown" then
					notifyPlayers("[PMapVote] Fast forwarding time until round start...")
					local prev_timescale = game.GetTimeScale() --no way to accelerate TTT2 endround timer so accelerate time itself in accordance to thermodynamic laws in non-euclidian spaces wooosh
					game.SetTimeScale( 5 )
					timer.Simple(GetConVar("ttt_posttime_seconds"):GetInt()+1, function() game.SetTimeScale(prev_timescale) end)

					if PMapVote.GamemodeTitle == "Trouble in Terrorist Town" then
						SetGlobalInt("ttt_rounds_left", GetConVar("mapvote_terrortown_maxrounds"):GetInt() + 1 )
						SetGlobalFloat("ttt_round_end", (GetConVar("ttt_posttime_seconds"):GetInt()) + CurTime())

						SetGlobalInt("ttt_time_limit_minutes", (GetGlobalInt("ttt_rounds_left") - 1) * 12)
						GetConVar("ttt_time_limit_minutes"):SetString((GetGlobalInt("ttt_rounds_left") - 1) * 12)

						-- print("NEW TIME LIMIT IS "..GetGlobalInt("ttt_time_limit_minutes"))
						timer.Start("end2prep")
					elseif PMapVote.GamemodeTitle == "Trouble in Terrorist Town 2" then
						gameloop.SetPhaseEnd( CurTime() + GetConVar("ttt_posttime_seconds"):GetInt()+1 )
						gameloop.StopTimers()
						gameloop.Reset()
						gameloop.SetRoundsLeft( gameloop.GetRoundsLeft() - 1 )
					end
					
				end
				return
			end)
		elseif map == "RANDOM" then
			timer.Simple(4, function()
				if PMapVote.Config.ReplayMapButton then
					map=PMapVote.CurrentMaps[math.random( 3, #PMapVote.CurrentMaps )]
				else 
					map=PMapVote.CurrentMaps[math.random( 2, #PMapVote.CurrentMaps )]
				end
				
				if PMapVote.GamemodeVoteCompleted then
					hook.Run("MapVoteChange", map)
					PMapVote.Change(PMapVote.VotedGamemode,map,"[MapVote] Changing Gamemode and Map")
				else
					PMapVote.VotedGamemode=map
					PMapVote.GamemodeVoteCompleted=true 
					inprogress = false
					PMapVote.Start(nil, nil, nil, nil)
				end
			end)
        elseif PMapVote.GamemodeVoteCompleted then --changes gamemode and map after mapvote if "RANDOM" and "REPLAY" didn't get chosen
			timer.Simple(4, function()
				hook.Run("MapVoteChange", map)
				PMapVote.Change(PMapVote.VotedGamemode,map,"[MapVote] Changing Gamemode and Map")
			end)
			
		else 
			timer.Simple(4, function() --end gamemode voting
				PMapVote.GamemodeVoteCompleted=true 
				PMapVote.VotedGamemode=map
				inprogress = false
				PMapVote.Start() --start voting for map
			end)
		end
		
    end)
	
end

function ConvertGamemodes( fromgamemode , togamemode )

	if istable(fromgamemode) then --checks if a table or a single gamemode is converted
		for k, gm in pairs(engine.GetGamemodes()) do 
			
			if table.HasValue( fromgamemode, gm.name )==true then 
				togamemode[table.KeyFromValue( fromgamemode, gm.name )]=gm.title	
			elseif table.HasValue( fromgamemode, gm.title )==true then 
				togamemode[table.KeyFromValue( fromgamemode, gm.title )]=gm.name
			end
			
		end
	else
	
		for k, gm in pairs(engine.GetGamemodes()) do --converts gamemode vote winner to internal name

			if ( fromgamemode == gm.title ) then 
				return gm.name
			end

		end
	end
	
end

function closeClientPanel()
	net.Start("PSY_MapVoteCancel")
	net.Broadcast()
	inprogress = false
end

function PMapVote.Cancel()
    if PMapVote.Allow then
		LockedTime = CurTime() + PMapVote.Config.StartMapvoteCooldown
		PMapVote.VotedGamemode = nil
		PMapVote.GamemodeVoteCompleted = false
		inprogress = false
		PMapVote.Allow = false
		PMapVote.RatingResults = {}
		closeClientPanel()
		PMapVote.Announced = false
		PMapVote.DelayTime = 3.7
		PMapVote.selectedMapSizes = nil
		table.Empty(PMapVote.VoterCache)
		timer.Stop("PMapVote.CountDown")
		--remove hook for late joiners
		hook.Remove("PlayerInitialSpawn", "mapVoteLateJoiners")
		hook.Remove("StartCommand", "mapVoteLateJoiners")
		---------------------------
		timer.Destroy("PSY_MapVote")
	end
end

function PMapVote.Change(xgamemode,map,msg) --initiate gamemode/map change
	PMapVote.Statistics(xgamemode,map)

	http.Post("http://katzenpalast.myfritz.link:3000/gmod-send_playcount", {_password = "katze", _gamemode = xgamemode, _map = map},
		function( body, length, headers, code )
			return
		end,
		function()
		end
	)

	if PMapVote.Config.GamemodesAndMapsHaveRatings then
		writeRatingResultsToFile()
	end
	if engine.ActiveGamemode() == "sandbox" then
		SandboxMapChangeCountdown(xgamemode,map)
		return
	end
	
	if msg ~= nil then
		print(msg)
	end
	inprogress = false
	
	changeNow(xgamemode,map)
	
end


function changeNow(xgamemode,xmap)

	if xgamemode ~= nil then
		timer.Simple( 0.2, function() RunConsoleCommand("gamemode",xgamemode) end )
	end
	if xmap ~= nil then
		timer.Simple( 0.2, function() RunConsoleCommand("changelevel",xmap) end )
	end
end

function PMapVote.Statistics(xgamemode,map)
	if PMapVote.Config.Statistics then
		mapvote_statistics = readStatisticsFile()
		if xgamemode~=nil then
			if mapvote_statistics[xgamemode] ~= nil then 
				mapvote_statistics[xgamemode] = mapvote_statistics[xgamemode] + 1
			else 
				mapvote_statistics[xgamemode] = 1
			end
		end
		if map!=nil then
			if mapvote_statistics[map] != nil then
				mapvote_statistics[map] = mapvote_statistics[map] + 1
			else 
				mapvote_statistics[map] = 1
			end
		end
		file.Write( "mapvote/statistics.json", util.TableToJSON( mapvote_statistics ) )
	end


end

function playCountdownClientSound()	
	net.Start( "PSY_MapVoteCountdownSound" )
		net.WriteBool(true)
	net.Broadcast()
end

function SandboxMapChangeCountdown(_gamemode,_map)
	local x = PMapVote.Config.SandboxCountdown
	closeClientPanel()
	timer.Create( "MapChangeCountdown", 1, x+1, function()
		for i, ply in ipairs( player.GetHumans() ) do
			ply:PrintMessage( HUD_PRINTCENTER, "Map Change in".." "..x.." ".."seconds. Save your stuff before it's too late!" )
		end
		
		if x%10==0 or x<10 then
			playCountdownClientSound()
		end
		
		x = x - 1
		
		if x < 0 then 
			inprogress = false
			PMapVote.Statistics(gamemode,map)
			
			changeNow(_gamemode, _map)
		end
	end)
	
	timer.Start("MapChangeCountdown")
end

local function compressTable(xfile)
	local jsonString = util.TableToJSON(xfile)
	local compressedString = util.Compress(jsonString)
	return compressedString
end

local function uncompressString(xString)
	local jsonString = util.Decompress(xString)
	local xTable = util.JSONToTable(jsonString)
	return xTable
end

local function saveRatingResults(xrating1,xrating2)
	

	if table.IsEmpty(PMapVote.RatingResults) then
		PMapVote.RatingResults = readLocalRatingsFile()
	end

	-- local _table = {PMapVote.CurGamemode, PMapVote.CurMap}
	-- for k, v in ipairs(_table) do
	-- 	if not PMapVote.RatingResults[v] then
	-- 		PMapVote.RatingResults[v] = {["total"] = 0, ["upvotes"] = 0, ["downvotes"] = 0}
	-- 	end
	-- 	PMapVote.RatingResults[v].total = PMapVote.RatingResults[v].total + 1
	-- 	PMapVote.RatingResults[v].upvotes = PMapVote.RatingResults[v].upvotes + _upInc
	-- 	PMapVote.RatingResults[v].downvotes = PMapVote.RatingResults[v].downvotes + _downInc
	-- 	PMapVote.RatingResults[v].score = CalculateWilsonScore(PMapVote.RatingResults[v].upvotes, PMapVote.RatingResults[v].downvotes)
	-- end
	local ratingVal = xrating1
	local _item = PMapVote.CurGamemode
	for i=1, 2, 1 do
		local _upInc = 0
		local _downInc = 0
		
		if ratingVal != 0 then
			
			if not PMapVote.RatingResults[_item] then
				PMapVote.RatingResults[_item] = {["total"] = 0, ["upvotes"] = 0, ["downvotes"] = 0}
			end

			if ratingVal == 1 then 
				_upInc = 1
			elseif ratingVal == -1 then 
				_downInc = 1
			end

			PMapVote.RatingResults[_item].total = PMapVote.RatingResults[_item].total + 1
			PMapVote.RatingResults[_item].upvotes = PMapVote.RatingResults[_item].upvotes + _upInc
			PMapVote.RatingResults[_item].downvotes = PMapVote.RatingResults[_item].downvotes + _downInc
			PMapVote.RatingResults[_item].score = CalculateWilsonScore(PMapVote.RatingResults[_item].upvotes, PMapVote.RatingResults[_item].downvotes)
			if not PMapVote.Rating_Changed then PMapVote.Rating_Changed = true end
		end
		ratingVal = xrating2
		_item = PMapVote.CurMap
	end
end

net.Receive("PSY_MapVoteRatingResults", function()
    rating1 = net.ReadInt(5)
	rating2 = net.ReadInt(5)
	saveRatingResults(rating1, rating2)
end)

function writeRatingResultsToFile()
	if PMapVote.Rating_Changed then
		file.Write("mapvote/local_ratings.json", util.TableToJSON( PMapVote.RatingResults ) )
		PMapVote.RatingResults = {}
		PMapVote.Rating_Changed = false
	end
end

function sendRatingsTable(target)
	local _ratings = {}
	if PMapVote.Config.UseSteamRatings then
		_ratings = readSteamRatingsFile()
	else
		_ratings = readLocalRatingsFile()
	end
	
	local xTable2 = {}
	for k,v in ipairs(PMapVote.Vote_Maps) do
		local xValue = _ratings[v]
		if xValue != nil then
			xTable2[v] = _ratings[v]
		end
	end
	-- if not table.IsEmpty(xTable2) then
	-- 	local compressedString = compressTable(xTable2)
		
	-- 	if target == nil then
	-- 		net.Start("PSY_MapVoteSendRatingsTable")
	-- 			net.WriteUInt(#compressedString, 32)
	-- 			net.WriteData(compressedString, #compressedString)
	-- 		net.Broadcast()
	-- 	else 
	-- 		net.Start("PSY_MapVoteSendRatingsTable")
	-- 			net.WriteUInt(#compressedString, 32)
	-- 			net.WriteData(compressedString, #compressedString)
	-- 		net.Send(target)
	-- 	end
	-- end

	if not table.IsEmpty(xTable2) then
		if target == nil then
			net.Start("PSY_MapVoteSendRatingsTable")
				net.WriteTable(xTable2)
			net.Broadcast()
		else 
			net.Start("PSY_MapVoteSendRatingsTable")
				net.WriteTable(xTable2)
			net.Send(target)
		end
	end
end

net.Receive("PSY_MapVoteCancel2", function(len, ply)
	if not ply:IsAdmin() then return end
	local readX = net.ReadString()
	if readX!="1" then
		notifyPlayers("MapVote cancelled. Error Message printed to console")
	else
		print("MapVote was successful!")
	end
	closeClientPanel()
	PMapVote.Cancel()
end)

util.AddNetworkString("PSY_MapVote_notifyServerWide")
net.Receive("PSY_MapVote_notifyServerWide", function(len, ply)
	local message = net.ReadString()

	for k,v in pairs(player.GetAll()) do
		v:ChatPrint(message)
	end
end)

---------------------------------------------------------------------------MapVote Client Config GUI-------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------


util.AddNetworkString("PSY_MapVote_LoadGamemodeNameList")
net.Receive("PSY_MapVote_LoadGamemodeNameList", function(len, ply)
	if not ply:IsAdmin() then return end
	sendGamemodes()
end)

-- installedAddons and installedMaps Tab Preparation
local xtable = engine.GetAddons()
local sharedMaps = {}
local sharedAddons = {}
for k,v in ipairs(xtable) do
	if string.find(v.tags, "map") then 
		table.insert(sharedMaps, v) 
	else
		table.insert(sharedAddons, v) 
	end
end

-- Config Tab
util.AddNetworkString("PSY_MapVote_LoadConfig")
util.AddNetworkString("PSY_MapVote_SendConfig")
util.AddNetworkString("PSY_MapVote_SaveConfig")

net.Receive("PSY_MapVote_LoadConfig", function(len, ply)
	if not ply:IsAdmin() or not file.Exists("mapvote/config.txt", "DATA") then return end
	local fileContent = util.JSONToTable(file.Read("mapvote/config.txt", "DATA"))
	net.Start("PSY_MapVote_SendConfig")
		net.WriteTable(fileContent)
	net.Send(ply)
end)

net.Receive("PSY_MapVote_SaveConfig", function(len, ply)
	if not ply:IsAdmin() or not file.Exists("mapvote/config.txt", "DATA") then return end
	local fileContent = net.ReadTable()
	file.Write("mapvote/config.txt", util.TableToJSON(fileContent))
	print("config.txt has been saved on the server by "..tostring(ply))
	ply:ChatPrint("config.txt has been saved on the server")
end)


-- GameModes Tab
util.AddNetworkString("PSY_MapVote_LoadGameModes")
util.AddNetworkString("PSY_MapVote_SendGameModes")

net.Receive("PSY_MapVote_LoadGameModes", function(len, ply)
	if not ply:IsAdmin() or not file.Exists("mapvote/gamemodes.json", "DATA") then return end
	local fileContent = util.JSONToTable(file.Read("mapvote/gamemodes.json", "DATA"))
	net.Start("PSY_MapVote_SendGameModes")
		net.WriteTable(fileContent)
	net.Send(ply)
end)



util.AddNetworkString("PSY_MapVote_LoadEnabledGameModes")
util.AddNetworkString("PSY_MapVote_SendEnabledGameModes")
util.AddNetworkString("PSY_MapVote_SaveEnabledGameModes")

net.Receive("PSY_MapVote_LoadEnabledGameModes", function(len, ply)
	if not ply:IsAdmin() or not file.Exists("mapvote/gamemodesenabled.json", "DATA") then return end
	local fileContent = util.JSONToTable(file.Read("mapvote/gamemodesenabled.json", "DATA"))
	net.Start("PSY_MapVote_SendEnabledGameModes")
		net.WriteTable(fileContent)
	net.Send(ply)
end)

net.Receive("PSY_MapVote_SaveEnabledGameModes", function(len, ply)
	if not ply:IsAdmin() or not file.Exists("mapvote/gamemodesenabled.json", "DATA") then return end
	local fileContent = net.ReadTable()
	file.Write("mapvote/gamemodesenabled.json", util.TableToJSON(fileContent))
	print("gamemodesenabled.json has been saved on the server by "..tostring(ply))
	ply:ChatPrint("gamemodesenabled.json has been saved on the server")
end)


-- PlayerCountDependingGameModes Tab
util.AddNetworkString("PSY_MapVote_LoadGamemodePlayerCount")
util.AddNetworkString("PSY_MapVote_SendGamemodePlayerCount")
util.AddNetworkString("PSY_MapVote_SaveGamemodePlayerCount")

net.Receive("PSY_MapVote_LoadGamemodePlayerCount", function(len, ply)
	if not ply:IsAdmin() or not file.Exists("mapvote/gamemodeplayerlimits.json", "DATA") then return end
	local fileContent = util.JSONToTable(file.Read("mapvote/gamemodeplayerlimits.json", "DATA"))
	net.Start("PSY_MapVote_SendGamemodePlayerCount")
		net.WriteTable(fileContent)
	net.Send(ply)
end)

net.Receive("PSY_MapVote_SaveGamemodePlayerCount", function(len, ply)
	if not ply:IsAdmin() or not file.Exists("mapvote/gamemodeplayerlimits.json", "DATA") then return end
	local fileContent = net.ReadTable()
	file.Write("mapvote/gamemodeplayerlimits.json", util.TableToJSON(fileContent))
	print("gamemodeplayerlimits.json has been saved on the server by "..tostring(ply))
	ply:ChatPrint("gamemodeplayerlimits.json has been saved on the server")
end)

-- PlayerCountDependingMaps Tab
util.AddNetworkString("PSY_MapVote_LoadMapPlayerCount")
util.AddNetworkString("PSY_MapVote_SendMapPlayerCount")
util.AddNetworkString("PSY_MapVote_SaveMapPlayerCount")

net.Receive("PSY_MapVote_LoadMapPlayerCount", function(len, ply)
	if not ply:IsAdmin() or not file.Exists("mapvote/mapplayerlimits.json", "DATA") then return end
	local fileContent = util.JSONToTable(file.Read("mapvote/mapplayerlimits.json", "DATA"))

	local _gamemodes = {}
	for k,v in ipairs(engine.GetGamemodes()) do
		table.insert(_gamemodes, v.name)
	end

	net.Start("PSY_MapVote_SendMapPlayerCount")
		net.WriteTable(fileContent)
		net.WriteTable(_gamemodes)
		net.WriteTable(allMaps)
	net.Send(ply)
end)

net.Receive("PSY_MapVote_SaveMapPlayerCount", function(len, ply)
	if not ply:IsAdmin() or not file.Exists("mapvote/mapplayerlimits.json", "DATA") then return end
	local fileContent = net.ReadTable()
	file.Write("mapvote/mapplayerlimits.json", util.TableToJSON(fileContent))
	print("mapplayerlimits.json has been saved on the server by "..tostring(ply))
	ply:ChatPrint("mapplayerlimits.json has been saved on the server")
end)


-- GamemodesDesc Tab
util.AddNetworkString("PSY_MapVote_LoadGamemodesDesc")
util.AddNetworkString("PSY_MapVote_SendGamemodesDesc")
util.AddNetworkString("PSY_MapVote_SaveGamemodesDesc")

net.Receive("PSY_MapVote_LoadGamemodesDesc", function(len, ply)
	if not ply:IsAdmin() or not file.Exists("mapvote/gamemodesdesc.json", "DATA") then return end
    local fileContent = util.JSONToTable(file.Read("mapvote/gamemodesdesc.json", "DATA"))
    net.Start("PSY_MapVote_SendGamemodesDesc")
    	net.WriteTable(fileContent)
    net.Send(ply)
end)


net.Receive("PSY_MapVote_SaveGamemodesDesc", function(len, ply)
	if not ply:IsAdmin() or not file.Exists("mapvote/gamemodesdesc.json", "DATA") then return end
    local fileContent = net.ReadTable()
    file.Write("mapvote/gamemodesdesc.json", util.TableToJSON(fileContent))
    print("gamemodesdesc.json has been saved on the server by " .. tostring(ply))
	ply:ChatPrint("gamemodesdesc.json has been saved on the server")
end)

-- AutoCommands Tab
util.AddNetworkString("PSY_MapVote_LoadAutoCommands")
util.AddNetworkString("PSY_MapVote_SendAutoCommands")
util.AddNetworkString("PSY_MapVote_SaveAutoCommands")

net.Receive("PSY_MapVote_LoadAutoCommands", function(len, ply)
	if not ply:IsAdmin() then return end
	local gamemodesList = engine.GetGamemodes()
    local fileContent = util.JSONToTable(file.Read("mapvote/autoexec.json", "DATA"))
    net.Start("PSY_MapVote_SendAutoCommands")
		net.WriteTable(gamemodesList)
    	net.WriteTable(fileContent)
    net.Send(ply)
end)


net.Receive("PSY_MapVote_SaveAutoCommands", function(len, ply)
	if not ply:IsAdmin() then return end
    local fileContent = net.ReadTable()
    file.Write("mapvote/autoexec.json", util.TableToJSON(fileContent))
    print("mapvote/autoexec.json has been saved on the server by " .. tostring(ply))
	ply:ChatPrint("mapvote/autoexec.json has been saved on the server")
end)

-- MapPreviewHierarchy Tab
util.AddNetworkString("PSY_MapVote_LoadMapPreviewHierarchy")
util.AddNetworkString("PSY_MapVote_SendMapPreviewHierarchy")
util.AddNetworkString("PSY_MapVote_SaveMapPreviewHierarchy")

net.Receive("PSY_MapVote_LoadMapPreviewHierarchy", function(len, ply)
	if not ply:IsAdmin() or not file.Exists("mapvote/mappreviewhierarchy.json", "DATA") then return end
    local fileContent = util.JSONToTable(file.Read("mapvote/mappreviewhierarchy.json", "DATA"))
    net.Start("PSY_MapVote_SendMapPreviewHierarchy")
    	net.WriteTable(fileContent)
    net.Send(ply)
end)


net.Receive("PSY_MapVote_SaveMapPreviewHierarchy", function(len, ply)
	if not ply:IsAdmin() then return end
    local fileContent = net.ReadTable()
    file.Write("mapvote/mappreviewhierarchy.json", util.TableToJSON(fileContent))
    print("mappreviewhierarchy.json has been saved on the server by " .. tostring(ply))
	ply:ChatPrint("mappreviewhierarchy.json has been saved on the server")
end)



-- RatingResults Tab
util.AddNetworkString("PSY_MapVote_LoadRatingResults")
util.AddNetworkString("PSY_MapVote_SendRatingResults")
util.AddNetworkString("PSY_MapVote_SaveRatingResults")


net.Receive("PSY_MapVote_LoadRatingResults", function(len, ply)
	if not ply:IsAdmin() or not file.Exists("mapvote/local_ratings.json", "DATA") then return end
	local fileContent = util.JSONToTable(file.Read("mapvote/local_ratings.json", "DATA"))
	if table.IsEmpty(fileContent) then return end
	local xstring = compressTable(fileContent)
	
	net.Start("PSY_MapVote_SendRatingResults")
		net.WriteUInt(#xstring, 32)
		net.WriteData(xstring, #xstring)
	net.Send(ply)

end)

net.Receive("PSY_MapVote_SaveRatingResults", function(len, ply)
	if not ply:IsAdmin() or not file.Exists("mapvote/local_ratings.json", "DATA") then return end
	local compressedLength = net.ReadUInt(32)
	local compressedString = net.ReadData(compressedLength)
	local fileContent = uncompressString(compressedString)
	
	file.Write("mapvote/local_ratings.json", util.TableToJSON(fileContent))
	print("local_ratings.json has been saved on the server by "..tostring(ply))
	ply:ChatPrint("local_ratings.json has been saved on the server")
end)


-- Statistics Tab
util.AddNetworkString("PSY_MapVote_LoadStatistics")
util.AddNetworkString("PSY_MapVote_SendStatistics")
util.AddNetworkString("PSY_MapVote_SaveStatistics")

net.Receive("PSY_MapVote_LoadStatistics", function(len, ply)
	if not ply:IsAdmin() or not file.Exists("mapvote/statistics.json", "DATA") then return end
	local xTable = readStatisticsFile()
	local fileContent = compressTable( xTable )
	
	net.Start("PSY_MapVote_SendStatistics")
		net.WriteUInt(#fileContent, 32)
		net.WriteData(fileContent, #fileContent)
	net.Send(ply)
end)

net.Receive("PSY_MapVote_SaveStatistics", function(len, ply)
	if not ply:IsAdmin() or not file.Exists("mapvote/statistics.json", "DATA") then return end
	local compressedLength = net.ReadUInt(32)
	local compressedString = net.ReadData(compressedLength) 
	local fileContent = uncompressString(compressedString)
	file.Write( "mapvote/statistics.json", util.TableToJSON(fileContent) )
	print("statistics.json has been saved on the server by "..tostring(ply))
	ply:ChatPrint("statistics.json has been saved on the server")
end)


-- RecentMaps Tab
util.AddNetworkString("PSY_MapVote_LoadRecentMaps")
util.AddNetworkString("PSY_MapVote_SendRecentMaps")
util.AddNetworkString("PSY_MapVote_SaveRecentMaps")

net.Receive("PSY_MapVote_LoadRecentMaps", function(len, ply)
	if not ply:IsAdmin() or not file.Exists("mapvote/recentmaps.json", "DATA") then return end
	local fileContent = util.JSONToTable(file.Read("mapvote/recentmaps.json", "DATA"))
	if fileContent!=nil then
		net.Start("PSY_MapVote_SendRecentMaps")
			net.WriteTable(fileContent)
		net.Send(ply)
	end
end)

net.Receive("PSY_MapVote_SaveRecentMaps", function(len, ply)
	if not ply:IsAdmin() or not file.Exists("mapvote/recentmaps.json", "DATA") then return end
	local fileContent = net.ReadTable()
	file.Write("mapvote/recentmaps.json", util.TableToJSON(fileContent))
	print("recentmaps.json has been saved on the server by "..tostring(ply))
	ply:ChatPrint("recentmaps.json has been saved on the server")
end)

-- -- CSSMaps Tab
-- util.AddNetworkString("PSY_MapVote_LoadCSSMaps")
-- util.AddNetworkString("PSY_MapVote_SendCSSMaps")
-- util.AddNetworkString("PSY_MapVote_SaveCSSMaps")

-- net.Receive("PSY_MapVote_LoadCSSMaps", function(len, ply)
-- 	if not ply:IsAdmin() or not file.Exists("mapvote/cssmaps.json", "DATA") then return end
-- 	local fileContent = util.JSONToTable(file.Read("mapvote/cssmaps.json", "DATA"))
-- 	if fileContent!=nil then
-- 		net.Start("PSY_MapVote_SendCSSMaps")
-- 			net.WriteTable(fileContent)
-- 		net.Send(ply)
-- 	end
-- end)

-- net.Receive("PSY_MapVote_SaveCSSMaps", function(len, ply)
-- 	if not ply:IsAdmin() or not file.Exists("mapvote/cssmaps.json", "DATA") then return end
-- 	local fileContent = net.ReadTable()
-- 	file.Write("mapvote/cssmaps.json", util.TableToJSON(fileContent))
-- 	print("cssmaps.json has been saved on the server by "..tostring(ply))
-- 	ply:ChatPrint("cssmaps.json has been saved on the server")
-- end)

-- Useful Addons Tab
util.AddNetworkString("PSY_MapVote_LoadUsefulAddons")
util.AddNetworkString("PSY_MapVote_OfferUsefulAddons")
net.Receive("PSY_MapVote_LoadUsefulAddons", function(len, ply)
	if not ply:IsAdmin() then return end
	local xtable = {
		{["wsid"] = "2428251124", ["desc"] = "Map Vote - This addon doesn't just provide a Mapvoting System with lots of configuration options but also allows for voting for a Gamemode. It's the best addon for setting up multi-gamemode servers and is being developed actively"},
		{["wsid"] = "2965162101", ["desc"] = "Workshop Download Manager - This addon let's you setup gamemode-specific Workshop Downloads which means players will only download addons that are needed for the active gamemode. This cuts loading times to a fraction, especially on servers with lots of gamemodes"},
		{["wsid"] = "2991367425", ["desc"] = "Super Map Icon Maker - There's lots of maps that don't have a preview image and appear gray or with a default image during Map Votes. This addon let's you make your own map previews and upload them to your server. Additionally you can setup automatic synchronization between server and clients so that the server sends the previews to all players. No need for Map Icon Packs!"},
		{["wsid"] = "3143803678", ["desc"] = "Custom Commands Menu - This menu combines all other menus and grants you easy and quick access to commands and GUIs. You can manually bind commands to its buttons so you'll never have to memorize all the different Gmod commands anymore"},
		{["wsid"] = "3146490878", ["desc"] = "Random Server Starting Map - This addon let's your server start with a random map with a prefix (e.g. ttt_) of your choice! That way you won't get bored starting on the same exact map every time"},
		{["wsid"] = "3137165771", ["desc"] = "Auto Execute Commands Depending On Gamemode - This is already included in this Map Vote addon. It's a separate addon if you want its functionality without this Map Vote System"},
		{["wsid"] = "3222734936", ["desc"] = "Traitor Quickchat - The part of the game where communication grants the traitors a huge advantage over the innocent often comes up short especially when chatting on Discord. A tactical game turns into a deathmatch.To solve this issue and revive tactical gameplay this addon adds a Traitor-Only Quickchat with lots of useful commands. You can ping enemies, ask traitor buddys for help, give general commands and even start a timer for a powerful collective attack!"},
		{["wsid"] = "3476105169", ["desc"] = "Simple FTP Client - This addon allows you to use Gmod's .net functions to easily transfer files between your client and the server from an ingame menu. No need for external FTP clients!"}
		
	}
	net.Start("PSY_MapVote_OfferUsefulAddons")
		net.WriteTable(xtable)
	net.Send(ply)
end)

-- Installed Addons Tab
util.AddNetworkString("PSY_MapVote_LoadInstalledAddons")
util.AddNetworkString("PSY_MapVote_OfferInstalledAddons")
net.Receive("PSY_MapVote_LoadInstalledAddons", function(len, ply)
	if not ply:IsAdmin() then return end

	table.sort( sharedAddons, function(a, b) return a.title < b.title end )
	local xsharedAddons = compressTable(sharedAddons)
	net.Start("PSY_MapVote_OfferInstalledAddons")
		net.WriteUInt(#xsharedAddons, 32)
		net.WriteData(xsharedAddons, #xsharedAddons)
	net.Send(ply)
end)

-- Installed Maps Tab
util.AddNetworkString("PSY_MapVote_LoadInstalledMaps")
util.AddNetworkString("PSY_MapVote_OfferInstalledMaps")
util.AddNetworkString("PSY_MapVote_LoadMapFromGUI")
net.Receive("PSY_MapVote_LoadInstalledMaps", function(len, ply)
	if not ply:IsAdmin() then return end

	table.sort( sharedMaps, function(a, b) return a.title < b.title end )

	local xsharedMaps = compressTable(sharedMaps)
	net.Start("PSY_MapVote_OfferInstalledMaps")
		net.WriteUInt(#xsharedMaps, 32)
		net.WriteData(xsharedMaps, #xsharedMaps) 
	net.Send(ply)
end)

-- ConCommands Tab
util.AddNetworkString("PSY_MapVote_LoadConCommands")
util.AddNetworkString("PSY_MapVote_OfferConCommands")
util.AddNetworkString("PSY_MapVote_ExecuteConCommands")

-- Cleanup Tab
util.AddNetworkString("PSY_MapVote_LoadCleanupData")
util.AddNetworkString("PSY_MapVote_SendCleanupData")
util.AddNetworkString("PSY_MapVote_CleanupData")

net.Receive("PSY_MapVote_LoadCleanupData", function(len, ply)
	if not ply:IsAdmin() or not file.Exists("mapvote/local_ratings.json", "DATA")  or not file.Exists("mapvote/statistics.json", "DATA") then return end

	local installedMaps = allMaps

	local installedGamemodes = engine.GetGamemodes()
	for k,v in ipairs(installedGamemodes) do
		installedGamemodes[k] = v.name
	end

	local path1 = "mapvote/local_ratings.json"
	local path2 = "mapvote/statistics.json"

	local file1 = util.JSONToTable(file.Read(path1, "DATA"))
	local file2 = util.JSONToTable(file.Read(path2, "DATA"))
	local uninstalledMapsAndGamemodes = {}

	for k,v in pairs(file1) do
		if not table.HasValue(installedMaps, k) and not table.HasValue(installedGamemodes, k) then
			table.insert(uninstalledMapsAndGamemodes, {["thing"] = k, ["path"] = path1})
		end
	end

	for k,v in pairs(file2) do
		if not table.HasValue(installedGamemodes, k) and not table.HasValue(installedMaps, k) then
			table.insert(uninstalledMapsAndGamemodes, {["thing"] = k, ["path"] = path2})
		end
	end
	
	local xuninstalledMapsAndGamemodes = compressTable(uninstalledMapsAndGamemodes)
	net.Start("PSY_MapVote_SendCleanupData")
		net.WriteUInt(#xuninstalledMapsAndGamemodes, 32)
		net.WriteData(xuninstalledMapsAndGamemodes, #xuninstalledMapsAndGamemodes) 
	net.Send(ply)

	net.Receive("PSY_MapVote_CleanupData", function(len, ply)
		if not ply:IsAdmin() then return end
		if table.IsEmpty(uninstalledMapsAndGamemodes) then return end
		local changed = false
		local counter = 0
		for k,v in ipairs(uninstalledMapsAndGamemodes) do
			if v.path == path1 then
				file1[v.thing] = nil
				changed = true
				counter = counter + 1
			elseif v.path == path2 then
				file2[v.thing] = nil
				changed = true
				counter = counter + 1
			end
		end
		if changed then
			file.Write( path1, util.TableToJSON(file1) )
			file.Write( path2, util.TableToJSON(file2) )
			ply:ChatPrint("Successfully deleted "..counter.." Data Sets")
		end
	end)

end)

util.AddNetworkString("PSY_MapVote_OpenCSGUI")
hook.Add( "PlayerSay", "openMapVoteGUI", function( ply, text )
	if ( string.find( string.lower(text),"!mvmenu" )  ) then
		if ply:IsAdmin() then 
			print("Player "..ply:Nick().." opened the MapVote GUI")
			net.Start("PSY_MapVote_OpenCSGUI")
			net.Send(ply)
			return
		end
	end
end )



------------------------------------------Assign Prefixes and Maps to Gamemodes Panel---------------------------------------

local mapForPrefix = {}

local function getULXMapBlacklist()
	local xtable = ( file.Exists( "ulx/votemaps.txt", "DATA" ) and file.Read( "ulx/votemaps.txt", "DATA" ) ) or ""
	local blackListTable = string.Explode("\n", xtable )
	
	if blackListTable then
		for i = #blackListTable, 1, -1 do
			if blackListTable[i] and ( blackListTable[i] == "" or string.StartsWith(blackListTable[i], ";") ) then
				table.remove(blackListTable, i)
			end
		end

		return blackListTable
	end

	return nil
end

util.AddNetworkString("PSY_MapVote_requestAllMapsForAssignMaps")
util.AddNetworkString("PSY_MapVote_offerAllMapsForAssignMaps")
net.Receive("PSY_MapVote_requestAllMapsForAssignMaps", function(len, ply)
	if not ply:IsAdmin() then return end
	local _allMaps = allMaps
	local compressedTable = compressTable(_allMaps)
	PMapVote.Blacklist = getULXMapBlacklist()

	net.Start("PSY_MapVote_offerAllMapsForAssignMaps")
		net.WriteUInt(#compressedTable, 32)
		net.WriteData(compressedTable, #compressedTable)
		net.WriteTable(PMapVote.Blacklist)
	net.Send(ply)

end)



util.AddNetworkString("PSY_MapVote_requestGamemodesForAssignMaps")
util.AddNetworkString("PSY_MapVote_offerGamemodesForAssignMaps")
net.Receive("PSY_MapVote_requestGamemodesForAssignMaps", function(len, ply)
	if not ply:IsAdmin() then return end

	local installedGamemodes = engine.GetGamemodes()
	net.Start("PSY_MapVote_offerGamemodesForAssignMaps")
		net.WriteTable(installedGamemodes)
	net.Send(ply)

end)


util.AddNetworkString("PSY_MapVote_requestGamemodesForAssignMaps_fileContent")
util.AddNetworkString("PSY_MapVote_offerGamemodesForAssignMaps_fileContent")
local function findMapsForPrefix(mapPrefix)
	local xtable = file.Find("maps/"..mapPrefix.."*.bsp", "GAME")
	return xtable
end

net.Receive("PSY_MapVote_requestGamemodesForAssignMaps_fileContent", function(len, ply)
	if not ply:IsAdmin() then return end
	local tabName = net.ReadString()
	PMapVote.Blacklist = getULXMapBlacklist()
	if tabName == "ULX Blacklist" then
		if not table.IsEmpty(PMapVote.Blacklist) then
			net.Start("PSY_MapVote_offerGamemodesForAssignMaps_fileContent")
				net.WriteString(tabName)
				net.WriteTable(PMapVote.Blacklist)
			net.Send(ply)
		end
	else
		local mapCount = {}
		local xfile = file.Exists("mapvote/gamemodes.json", "DATA") and file.Read("mapvote/gamemodes.json", "DATA")
		local fileContent = util.JSONToTable(xfile) or {}

		for k,v in pairs(fileContent[tabName]) do
			if v == "nil" or v == "" then continue end
			local maps = findMapsForPrefix(v)
			mapCount[v] = #maps or 0
			if mapForPrefix[v] == nil then 
				for k,v in ipairs(maps) do
					maps[k] = v
				end
				mapForPrefix[v] = maps
			end
		end

		if fileContent[tabName] then
			net.Start("PSY_MapVote_offerGamemodesForAssignMaps_fileContent")
				net.WriteString(tabName)
				net.WriteTable(fileContent[tabName])
				net.WriteTable(mapCount)
				net.WriteTable(PMapVote.Blacklist)
			net.Send(ply)
		end
	end

end)

util.AddNetworkString("PSY_MapVote_assignMapsToGamemode")
net.Receive("PSY_MapVote_assignMapsToGamemode", function(len, ply)
	if not ply:IsAdmin() or not file.Exists("mapvote/gamemodes.json", "DATA") then return end

	local gamemodeName = net.ReadString()
	local compressedLength = net.ReadUInt(32)
	local compressedString = net.ReadData(compressedLength)
	local fileContent = uncompressString(compressedString)
	
	local changed = false
	local counter = 0
	local xtable = {}

	if gamemodeName != "ULX PMapVote.Blacklist" then 
		if not file.Exists("mapvote/gamemodes.json", "DATA") then return end
		xtable = util.JSONToTable(file.Read("mapvote/gamemodes.json", "DATA"))
	else
		xtable[gamemodeName] = getULXMapBlacklist()
	end

	for k,v in ipairs(fileContent) do
		if not table.HasValue(xtable[gamemodeName], v) then
			table.insert(xtable[gamemodeName], v)
			counter = counter + 1
			changed = true
		end
		if table.Count(xtable[gamemodeName]) > 1 and ( table.HasValue(xtable[gamemodeName], "nil") or table.HasValue(xtable[gamemodeName], "") ) then 
			table.RemoveByValue(xtable[gamemodeName], "nil")
			table.RemoveByValue(xtable[gamemodeName], "")
			changed = true
		end
		
	end
	if changed then
		local path = ""
		if gamemodeName == "ULX PMapVote.Blacklist" then
			path = "ulx/votemaps.txt"
			file.Write(path, table.concat(xtable[gamemodeName], "\n"))
		else
			path = "mapvote/gamemodes.json"
			file.Write(path, util.TableToJSON(xtable))
		end
		ply:ChatPrint("1Successfully assigned "..counter.." Maps to "..gamemodeName)
	end
end)

util.AddNetworkString("PSY_MapVote_unassignMapsFromGamemode")
net.Receive("PSY_MapVote_unassignMapsFromGamemode", function(len, ply)
	if not ply:IsAdmin() then return end
	
	local gamemodeName = net.ReadString()
	local compressedLength = net.ReadUInt(32)
	local compressedString = net.ReadData(compressedLength)
	local fileContent = uncompressString(compressedString)
	local xtable = {}

	if gamemodeName != "ULX PMapVote.Blacklist" then 
		if not file.Exists("mapvote/gamemodes.json", "DATA") then return end
		xtable = util.JSONToTable(file.Read("mapvote/gamemodes.json", "DATA"))
	else
		xtable[gamemodeName] = string.Explode( "\n", file.Read("ulx/votemaps.txt", "DATA") )
	end

	local changed = false
	local counter = 0

	for k,v in ipairs(fileContent) do
		if v == "nil" then v = "" end
		if table.HasValue(xtable[gamemodeName], v) then
			table.RemoveByValue(xtable[gamemodeName], v)
			counter = counter + 1
			changed = true
		end
		
	end

	if changed then
		local path = ""
		if gamemodeName == "ULX PMapVote.Blacklist" then
			path = "ulx/votemaps.txt"
			file.Write(path, table.concat(xtable[gamemodeName], "\n"))
		else
			path = "mapvote/gamemodes.json"
			file.Write(path, util.TableToJSON(xtable))
		end
		ply:ChatPrint("Successfully unassigned "..counter.." Maps from "..gamemodeName)
	end

end)

util.AddNetworkString("PSY_MapVote_addMapFromText")
net.Receive("PSY_MapVote_addMapFromText", function(len, ply)
	if not ply:IsAdmin() then return end
	local gamemodeName = net.ReadString()
	local mapTable = net.ReadTable()
	local changed = false
	local counter = 0

	local xfile = util.JSONToTable(file.Read("mapvote/gamemodes.json", "DATA"))

	for k,v in ipairs(mapTable) do
		if xfile[gamemodeName] == nil then xfile[gamemodeName] = {} end
		if not table.HasValue(xfile[gamemodeName], v) then
			table.insert(xfile[gamemodeName], v)
			changed = true
			counter = counter + 1
		end
		
		if table.Count(xfile[gamemodeName]) > 1 and ( table.HasValue(xfile[gamemodeName], "nil") or table.HasValue(xfile[gamemodeName], "") ) then 
			table.RemoveByValue(xfile[gamemodeName], "nil")
			table.RemoveByValue(xfile[gamemodeName], "")
			changed = true
		end
	end
	
	if changed then
		file.Write("mapvote/gamemodes.json", util.TableToJSON(xfile))
		ply:ChatPrint("Successfully assigned "..counter.." prefixes/maps to "..gamemodeName)
	end

end)

util.AddNetworkString("PSY_MapVote_requestMatchingMapsForPrefix")
util.AddNetworkString("PSY_MapVote_offerMatchingMapsForPrefix")
net.Receive("PSY_MapVote_requestMatchingMapsForPrefix", function(len, ply)
	if not ply:IsAdmin() then return end
	local mapPrefix = net.ReadString()
	local tabName = net.ReadString()
	local xtable = {}

	if mapForPrefix[mapPrefix] then
		xtable = mapForPrefix[mapPrefix]
	else
		xtable = findMapsForPrefix(mapPrefix)
	end
	local xblacklist = getULXMapBlacklist()
	

	net.Start("PSY_MapVote_offerMatchingMapsForPrefix")
		net.WriteString(tabName)
		net.WriteTable(xtable)
		net.WriteTable(xblacklist)
	net.Send(ply)

end)