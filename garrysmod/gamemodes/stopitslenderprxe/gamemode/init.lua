AddCSLuaFile("shared.lua")
AddCSLuaFile("cl_init.lua")
AddCSLuaFile("obj_player_extend.lua")

CreateConVar( "slender_surprisemode", GetConVar("slender_startsurprisemode"):GetInt(), { FCVAR_SERVER_CAN_EXECUTE, FCVAR_REPLICATED } )
if GetConVar("slender_surprisemode"):GetInt() == 1 then
	if not ConVarExists( "slender_proxymode" ) then CreateConVar( "slender_proxymode", 3, { FCVAR_SERVER_CAN_EXECUTE } ) end
else
	if not ConVarExists( "slender_proxymode" ) then CreateConVar( "slender_proxymode", 2, { FCVAR_SERVER_CAN_EXECUTE } ) end
end
if not ConVarExists( "slender_proxychance" ) then CreateConVar( "slender_proxychance", 5, { FCVAR_SERVER_CAN_EXECUTE } ) end
CreateConVar( "slender_enhanceddistortions", GetConVar("slender_startenhanceddistortions"):GetInt(), { FCVAR_SERVER_CAN_EXECUTE, FCVAR_REPLICATED } )
CreateConVar( "slender_individualflashlights", 0, { FCVAR_SERVER_CAN_EXECUTE, FCVAR_REPLICATED } )

include("shared.lua")

DeriveGamemode("stopitslender")


cvars.AddChangeCallback( "slender_enhanceddistortions", function( convar, oldval, newval )	
	BroadcastLua("DistortMode("..newval..")")
end)

cvars.AddChangeCallback( "slender_surprisemode", function( convar, oldval, newval )	
	BroadcastLua("SurpriseMode("..newval..")")
end)





ProxyTeam = {}
PrioritizedProxy = {}

util.AddNetworkString("PlayerLoaded")
net.Receive("PlayerLoaded", function(len, ply)

	if GetConVar("slender_surprisemode"):GetBool() then
		ply:SendLua("SurpriseMode(1)")
	else
		ply:SendLua("SurpriseMode(0)")
	end
	ply:SendLua("DistortMode("..GetConVar("slender_enhanceddistortions"):GetInt()..")")
	
end)


--{ Time to Index localized stuff! (Necessary, does not derive)
local a,b = file.Find("materials/models/slenderman/*.*" , "GAME") 
for _, filename in pairs(a) do
	resource.AddFile("materials/models/slenderman/"..string.lower(filename))
end

local a,b = file.Find("materials/models/jason278/slender/sheets/*.*" , "GAME") 
for _, filename in pairs(a) do
	resource.AddFile("materials/models/jason278/slender/sheets/"..string.lower(filename))
end

local a,b = file.Find("models/slenderman/*.*" , "GAME") 
for _, filename in pairs(a) do
	resource.AddFile("models/slenderman/"..string.lower(filename))
end

local a,b = file.Find("models/slender/*.*" , "GAME") 
for _, filename in pairs(a) do
	resource.AddFile("models/slender/"..string.lower(filename))
end

local a,b = file.Find("sound/camera_static/*.*" , "GAME") 
for _, filename in pairs(a) do
	resource.AddFile("sound/camera_static/"..string.lower(filename))
end
--}


resource.AddWorkshop( "171728689" ) -- Stop it Slender (Original mode)
resource.AddWorkshop( "294566972" ) -- The Proxy model

//Used when player is afk and is slenderman at same time
concommand.Add("afk_slender",function(pl,cmg,args)
	
	if (pl:Team() ~= TEAM_SLENDER and pl:Team() != TEAM_PROXY) then return end
	if !pl:Alive() then return end
	
	pl:KillSilent()
	
	pl:SetTeam(TEAM_SPECTATOR)
	
	timer.Simple(3,function()
		GAMEMODE:CheckSlenderman()
	end)

end)

function GM:CheckSlenderman()
	
	if #player.GetAll() <= 1 or #team.GetPlayers(TEAM_SLENDER) <= 0 and #ents.FindByClass("slendy") <=0 then
		local ent = ents.Create( "slendy" )
		ent:SetPos(self:GetSlendermanSpawn() or vector_origin)
		ent:Spawn()
		ent:Activate()
		print("Slenderman is bot!")
		game.GetWorld():SetDTEntity(2,ent)
		--self.LastSlender = ent
	end
	
end

function GM:RestartRound()

	firstSpawn = true

	if TOCHANGE then
		RunConsoleCommand("changelevel",TOCHANGE)
		return
	end

	game.CleanUpMap()
	self:InitPostEntity()
	
	for k, v in pairs(player.GetAll()) do
		v:SetTeam(TEAM_SPECTATOR)
		self:PlayerInitialSpawn(v)
		v:Spawn()
	end
	
	SLENDER_TELEPORT_STEP = DEFAULT_SLENDER_TELEPORT_STEP
	SLENDER_TELEPORT_FREQUENCY = DEFAULT_SLENDER_TELEPORT_FREQUENCY
	
	
	-- Sets Proxy to anyone from ProxyTeam if Slender is in that table too
	if GetConVar("slender_proxymode"):GetInt() == 3 and #team.GetPlayers(TEAM_PROXY) <= 0 then
		if !(table.Count(ProxyTeam) <= 1) then
			if IsValid(team.GetPlayers(TEAM_SLENDER)[1]) and !team.GetPlayers(TEAM_SLENDER)[1]:IsBot() then
				if table.HasValue(ProxyTeam, team.GetPlayers(TEAM_SLENDER)[1]) then
					print(team.GetPlayers(TEAM_SLENDER)[1]:Nick().." is in the ProxyTeam table, looking for teammate to spawn as Proxy!")
					table.remove(ProxyTeam, table.KeyFromValue(ProxyTeam, team.GetPlayers(TEAM_SLENDER)[1]))
					rProxy = math.random(1, table.Count(ProxyTeam))
					if IsValid(ProxyTeam[rProxy]) and ProxyTeam[rProxy]:IsPlayer() then
						ProxyTeam[rProxy]:SetTeam(TEAM_PROXY)
						ProxyTeam[rProxy]:Spawn()
						print("Spawned "..ProxyTeam[rProxy]:Nick().." as the Proxy!")
					end
					table.insert(ProxyTeam, team.GetPlayers(TEAM_SLENDER)[1])
				end
			end
		else print("Proxymode is set to 3 but there are not enough players in the ProxyTeam table! Add them with the comand 'proxyteam [Names]'") end
	end
	
	-- Sets Proxy to a specific player if Slender is in the ProxyTeam table
	if GetConVar("slender_proxymode"):GetInt() == 4 and #team.GetPlayers(TEAM_PROXY) <= 0 then
		if !(table.Count(ProxyTeam) <= 1) then
			if IsValid(team.GetPlayers(TEAM_SLENDER)[1]) and !team.GetPlayers(TEAM_SLENDER)[1]:IsBot() then
				if table.HasValue(PrioritizedProxy, team.GetPlayers(TEAM_SLENDER)[1]) then
					print(team.GetPlayers(TEAM_SLENDER)[1]:Nick().." is the prioritized Proxy, looking for teammate from ProxyTeam to spawn as Proxy!")
					if table.HasValue(ProxyTeam, team.GetPlayers(TEAM_SLENDER)[1]) then
						table.remove(ProxyTeam, table.KeyFromValue(ProxyTeam, team.GetPlayers(TEAM_SLENDER)[1]))
					end
					rProxy = math.random(1, table.Count(ProxyTeam))
					if IsValid(ProxyTeam[rProxy]) and ProxyTeam[rProxy]:IsPlayer() then
						ProxyTeam[rProxy]:SetTeam(TEAM_PROXY)
						ProxyTeam[rProxy]:Spawn()
						print("Spawned "..ProxyTeam[rProxy]:Nick().." as the Proxy!")
					end
					table.insert(ProxyTeam, team.GetPlayers(TEAM_SLENDER)[1])
				elseif table.HasValue(ProxyTeam, team.GetPlayers(TEAM_SLENDER)[1]) then
					if IsValid(PrioritizedProxy[1]) and PrioritizedProxy[1]:IsPlayer() then
						PrioritizedProxy[1]:SetTeam(TEAM_PROXY)
						PrioritizedProxy[1]:Spawn()
						print("Slender is in the ProxyTeam table and "..PrioritizedProxy[1]:Nick().." is the prioritized Proxy!")
					else print("Proxymode is set to 4 and Slender is in the ProxyTeam table, but there is no prioritized Proxy! Set proxymode to 3 to not use prioritized Proxy!")
					end
				end
			end
		else print("Proxymode is set to 4 but there are not enough players in the ProxyTeam table! Add them with the comand 'proxyteam [Names]'") end
	end
	
	NextSlender = nil
	
end

local RolledProxy = 0
firstSpawn = true
NextSlender = nil
NextProxy = nil
function GM:PlayerInitialSpawn( pl )

	-- Force specific player to become Slender if set via command
	if NextSlender != nil and firstSpawn then
		if IsValid(NextSlender) and NextSlender:IsPlayer() then 
			--NextSlender:SetTeam(TEAM_SLENDER)
			--self.LastSlender = NextSlender
			--game.GetWorld():SetDTEntity(2,NextSlender)
			--NextSlender:CollisionRulesChanged()
			print("Forced "..NextSlender:Nick().." to become Slender!")
			--NextSlender = nil
		else 
			print("NextSlender is not valid or has disconnected")
			NextSlender = nil
		end
	end
	
	-- Force specific player to become Proxy if set via command
	if NextProxy != nil and firstSpawn then
		if IsValid(NextProxy) and NextProxy:IsPlayer() then 
			--NextProxy:SetTeam(TEAM_PROXY)
			--NextProxy:CollisionRulesChanged()
			print("Forced "..NextProxy:Nick().." to become the Proxy!")
			--NextProxy = nil
		else 
			print("NextProxy is not valid or has disconnected")
			NextProxy = nil
		end
	end

	-- Roll a random Proxy
	if GetConVar("slender_proxymode"):GetInt() == 2 and firstSpawn then
		if math.random(0, GetConVar("slender_proxychance"):GetInt() ) == 0 then -- Chance of a Proxy Spawning
			randomProxy = math.random(1, #player.GetAll())
			print("Random Proxy Rolled!")
		else 
			print("Proxy Roll returned false!") 
			randomProxy = nil
		end
	end

	if CurTime() - ROUNDTIME <= 2*60 or #player.GetAll() <= 1 then
	
		if #player.GetAll() > 1 and #team.GetPlayers(TEAM_SLENDER) <= 0 and #ents.FindByClass("slendy") <=0 then
		
			local slendy = player.GetAll()[math.random(1,#player.GetAll())]
					
			if self.VersusMode and !pl:IsBot() and ((self.LastSlender ~= pl and NextSlender == nil) or NextSlender == pl) and NextProxy != pl then
				pl:SetTeam(TEAM_SLENDER)
				--print(pl:Nick().." became Slender!")
				self.LastSlender = pl
				game.GetWorld():SetDTEntity(2,pl)
				pl:CollisionRulesChanged()
				NextSlender = nil
			elseif ( (GetConVar("slender_proxymode"):GetInt() == 1 and NextProxy == nil) or NextProxy == pl) and !pl:IsBot() and #team.GetPlayers(TEAM_PROXY) <= 0 then
				pl:SetTeam(TEAM_PROXY)
				--print(pl:Nick().." became Proxy!")
				pl:CollisionRulesChanged()
				NextProxy = nil
			else
				pl:SetTeam(TEAM_HUMENS)
				print(pl, "Got flashlight2")
				--print(pl:Nick().." became Human!")
				pl:CollisionRulesChanged()
			end
		elseif ( (GetConVar("slender_proxymode"):GetInt() == 1 and NextProxy == nil) or NextProxy == pl) and !pl:IsBot() and #team.GetPlayers(TEAM_PROXY) <= 0 then
			pl:SetTeam(TEAM_PROXY)
			--print(pl:Nick().." became Proxy!")
			pl:CollisionRulesChanged()	
			NextProxy = nil
		else
			pl:SetTeam(TEAM_HUMENS)
			print(pl, "Got flashlight2")
			--print(pl:Nick().." became Human!")
			pl:CollisionRulesChanged()			
		end
		
		if GetConVar("slender_proxymode"):GetInt() == 2 and #team.GetPlayers(TEAM_PROXY) <= 0 then
			if pl == player.GetAll()[randomProxy] then
				if !pl:IsBot() then
					if !(pl:Team() == TEAM_SLENDER) then
						pl:SetTeam(TEAM_PROXY)
						print("Proxy Rolled! It was "..pl:Nick().."!")
					else print("Proxy Rolled on Slender, Proxy did not spawn!") end
				else print("Proxy Rolled on a bot, Proxy did not spawn!") end
			end
		end
		
	else
		pl:SetTeam(TEAM_SPECTATOR)
		pl:CollisionRulesChanged()
	end
	
	pl:SetCustomCollisionCheck(true)

	pl:SetFrags(0)
	pl:SetDeaths(0)
	
	pl:SetPages( 0 )

	net.Start( "InitialSpawn" )
	net.Send(pl)
	
	pl:UpdateMaps()
	
	pl:SendLua("FixMotionBlur()")
	
	firstSpawn = false
end


function GM:PlayerSpawn( pl )

	local name = pl:GetInfo("cl_playermodel")
	local modelname = player_manager.TranslatePlayerModel(#name == 0 and "models/player/kleiner.mdl" or name)
	local lowermodelname = string.lower(modelname)
			
	if lowermodelname == "models/player/zombie_classic.mdl" or lowermodelname == "models/player/chell.mdl" or lowermodelname == "models/slender_arrival/chaser.mdl" then
		lowermodelname = "models/player/kleiner.mdl"
	end
			
	pl:SetModel(lowermodelname)
	pl:SetCanZoom(false)
	pl:Freeze(false)

	
	if pl:Team() == TEAM_HUMENS then
	
		//pl:SetDSP(115)//115
		
		pl:ResetBones()
		pl:SetRenderMode(RENDERMODE_NORMAL)
		pl:StripWeapons()
		pl:ShouldDropWeapon( false )
		pl:SprintEnable()

		pl:UnSpectate()

		pl:SetWalkSpeed(125)
		pl:SetRunSpeed(190)
		
		pl:SetJumpPower(160)
			
		pl:SetHealth( 100 )
		pl:SetMaxHealth( 100 )
		
		pl:SetupBattery()
		
		pl:Give("camera")
		
		pl:ChatPrint("Tired of current map? Type !rtv to rock the vote!")
	end
	
	if pl:Team() == TEAM_SLENDER then
		
		pl:SetDSP(0)
		
		pl:SetModel("models/slenderman/slenderman.mdl")
		
		for i=1, 2 do
			for k, v in pairs( self.SlenderBoneMods ) do
				local bone = pl:LookupBone(k)
				if (!bone) then continue end
				pl:ManipulateBoneScale( bone, v.scale  )
				pl:ManipulateBoneAngles( bone, v.angle  )
				pl:ManipulateBonePosition( bone, v.pos  )
			end
		end
		
		pl:StripWeapons()
		pl:ShouldDropWeapon( false )
		pl:SprintEnable()

		pl:UnSpectate()

		pl:SetWalkSpeed(260)
		pl:SetRunSpeed(260)
		
		pl:SetJumpPower(210)
			
		pl:SetHealth( 10000 )
		pl:SetMaxHealth( 10000 )
		
		pl:Give("slenderman")
		
		pl:SetPos(self:GetSlendermanSpawn() or vector_origin)
		
	end
	
	if pl:Team() == TEAM_PROXY then
	
		pl:SetDSP(115)//115
		
		pl:ResetBones()
		pl:SetModel("models/slender_arrival/chaser.mdl")
		pl:SetRenderMode(RENDERMODE_NORMAL)
		pl:StripWeapons()
		pl:ShouldDropWeapon( false )
		pl:SprintEnable()
		pl:SetupHands()

		pl:UnSpectate()

		pl:SetWalkSpeed(150)
		pl:SetRunSpeed(300)
		
		pl:SetJumpPower(160)
			
		pl:SetHealth( 10000 )
		pl:SetMaxHealth( 10000 )
		
		pl:Give("proxy")
		
		pl:ChatPrint("You are the Proxy")
		
		pl:SetPos(self:GetSlendermanSpawn() or vector_origin)
		--pl:SetCollisionGroup(COLLISION_GROUP_DEBRIS)
			--timer.Simple(20, function() pl:SetCollisionGroup(COLLISION_GROUP_NONE) end)
		
	end
	
	if pl:Team() == TEAM_SPECTATOR then
	
		pl:SetDSP(0)
		pl:ResetBones()
		pl:KillSilent()
	
	end
	
	pl:CollisionRulesChanged()
	
end


function GM:PlayerCanHearPlayersVoice( pListener, pTalker )
	
	local sv_alltalk = GetConVar( "sv_alltalk" )
	
	local alltalk = sv_alltalk:GetInt()
	if ( alltalk > 0 ) then return true, alltalk == 2 end

	if pTalker:Team() == TEAM_HUMENS and pListener:Team() == TEAM_HUMENS then
		return true, true //3d for humans
	end
	
	if pTalker:Team() == TEAM_HUMENS and pListener:Team() == TEAM_SLENDER then
		return true, false
	end
	
	if pTalker:Team() == TEAM_HUMENS and pListener:Team() == TEAM_PROXY then
		return true, false
	end
	
	if pTalker:Team() == TEAM_HUMENS and pListener:Team() == TEAM_SPECTATOR then
		return true, false
	end
	
	if pTalker:Team() == TEAM_SPECTATOR and pListener:Team() == TEAM_HUMENS then
		return false, false
	end
	
	if pTalker:Team() == TEAM_SPECTATOR and pListener:Team() == TEAM_SLENDER then
		return true, false
	end
	
	if pTalker:Team() == TEAM_SPECTATOR and pListener:Team() == TEAM_PROXY then
		return true, false
	end
	
	if pTalker:Team() == TEAM_SLENDER and pListener:Team() == TEAM_PROXY then
		return true, false
	end
	
	if pTalker:Team() == TEAM_PROXY and pListener:Team() == TEAM_SLENDER then
		return true, false
	end
	
	return pListener:Team() == pTalker:Team(), false
	
end

function GM:CanPlayerSuicide( ply )
	
	if ply:Team() != TEAM_SLENDER and ply:Team() != TEAM_PROXY then return true end
	return ply:Team() ~= TEAM_SLENDER
	
end

function GM:PlayerSay(ply, text, team_only)
	if not IsValid(ply) then return end
	
	if string.lower(string.sub(text,1, 4)) == "!rtv" then
		ply:UseRTV()
	end

	if ply:Team() == TEAM_HUMENS and team_only then
		return ""
	end
   
	if ply:Team() == TEAM_SPECTATOR and !team_only then
		return ""
	end
   
   return text
end

function GM:PlayerCanSeePlayersChat( Text, TeamOnly, Listener, Speaker )
 
	if ( TeamOnly ) then
 
		if ( !IsValid( Speaker ) || !IsValid( Listener ) ) then return false end
		
		if Listener:Team() == TEAM_SLENDER and Speaker:Team() == TEAM_PROXY then return true end
		if Listener:Team() == TEAM_PROXY and Speaker:Team() == TEAM_SLENDER then return true end
		if ( Listener:Team() != Speaker:Team() ) then return false end
 
	end
 
	return true
 
end

function GM:PlayerDeathThink( pl )
	
	if pl:Team() ~= TEAM_SPECTATOR then return end
	
	if pl:KeyPressed( IN_ATTACK ) then
		
		if GetConVar("slender_proxymode"):GetInt() == 5 then
			print(pl:Nick().." has been respawned as a Proxy!")
			pl:SetTeam(TEAM_PROXY)
			pl:Spawn()
		return end
	
		pl.Spectated = (pl.Spectated or 0) + 1
		
		local tospec = {}
		for k, v in pairs(team.GetPlayers(TEAM_HUMENS)) do
			if v:Alive() then 
				table.insert(tospec, v) 
			end
		end
		tospec = table.Add( tospec , ents.FindByClass("slendy") )
		tospec = table.Add( tospec , team.GetPlayers(TEAM_SLENDER) )
		
		local spec = tospec[pl.Spectated]
		
		if spec then
			if spec:IsPlayer() then
				pl:Spectate(OBS_MODE_IN_EYE)
			else
				pl:Spectate(OBS_MODE_CHASE)
			end
			
			pl:SpectateEntity(spec)
		else
			pl:Spectate(OBS_MODE_ROAMING)
			pl:SpectateEntity(NULL)
			pl.Spectated = nil
		end
		
	end
	
end

function GM:StartVoting( time )
	
	if VOTING then return end
	print("Started Map Vote")
	
	VOTING = true
	
	for k,v in pairs(player.GetAll()) do
		v:SendLua("ShowMapVotingMenu( "..time.." )")
	end
	
	timer.Simple(time,function() if self then self:EndVoting() end end)
	

end

--[[function GM:PlayerSetHandsModel( ply, ent )

	if ply:Team() != TEAM_PROXY then return end

	local simplemodel = player_manager.TranslateToPlayerModelName( ply:GetModel() )
	local info = player_manager.TranslatePlayerHands( simplemodel )
	if ( info ) then
		ent:SetModel( info.model )
		ent:SetSkin( info.skin )
		ent:SetBodyGroups( info.body )
	end

end]]


function ForceNextSlender( ply, command, targetName )

	if not (ply == NULL or ply:IsSuperAdmin()) then return end
	
	if targetName[1] == nil then print("Be sure to put in a name!") return end
	
	for k,v in pairs(player.GetAll()) do
		if v:Nick() == targetName[1] then
			if v == NextProxy then print(v:Nick().." is currently set to be the next Proxy, failed. Run command 'forcenextproxycancel' to clear the next Proxy flag") return end
			print(v:Nick().." has been flagged to become the next Slender")
			NextSlender = v
			break
		elseif v == player.GetAll()[#player.GetAll()] then
			print("Could not find any player called "..targetName[1]..". Make sure you enter his/her Steam Nickname!")
		end
	end
	
end
concommand.Add("forcenextslender", ForceNextSlender, nil, "Sets a player to be the Slender in the next round. Can only set 1 at a time", 268435456)

function ForceNextSlenderCancel( ply, command, targetName )

	if not (ply == NULL or ply:IsSuperAdmin()) then return end
	
	if NextSlender == nil then print("There are currently no players flagged to become Slender next round") return end
	if !IsValid(NextSlender) then print("NextSlender is invalid, setting to nil") NextSlender = nil return end
	
	print("Removed the flag from "..NextSlender:Nick())
	NextSlender = nil
	
end
concommand.Add("forcenextslendercancel", ForceNextSlenderCancel, nil, "Removes the flag from the player designated to be Slender next round, returning it to normal selection", 268435456)

function RespawnHumen( ply, command, targetName )
	
	if not (ply == NULL or ply:IsSuperAdmin()) then return end
	
	if targetName[1] == nil then print("Be sure to put in a name!") return end
	
	for k,v in pairs(player.GetAll()) do
		if v:Nick() == targetName[1] then
			print(v:Nick().." has been respawned as a Humen!")
			v:SetTeam(TEAM_HUMENS)
			v:Spawn()
			break
		elseif v == player.GetAll()[#player.GetAll()] then
			print("Could not find any player called "..targetName[1]..". Make sure you enter his/her Steam Nickname!")
		end
	end
	
end
concommand.Add("respawnhumen", RespawnHumen, nil, "Respawns the specified player as a Humen. Use quotation marks for names with spaces", 268435456)

function RespawnSlender( ply, command, targetName )

	if not (ply == NULL or ply:IsSuperAdmin()) then return end
	
	if targetName[1] == nil then print("Be sure to put in a name!") return end
	
	for k,v in pairs(player.GetAll()) do
		if v:Nick() == targetName[1] then
			print(v:Nick().." has been respawned as Slender!")
			v:SetTeam(TEAM_SLENDER)
			v:Spawn()
			game.GetWorld():SetDTEntity(2,v)
			break
		elseif v == player.GetAll()[#player.GetAll()] then
			print("Could not find any player called "..targetName[1]..". Make sure you enter his/her Steam Nickname!")
		end
	end
	
end
concommand.Add("respawnslender", RespawnSlender, nil, "Respawns the specified player as Slender. Use quotation marks for names with spaces", 268435456)

function RespawnProxy( ply, command, targetName )

	if not (ply == NULL or ply:IsSuperAdmin()) then return end
	
	if targetName[1] == nil then print("Be sure to put in a name!") return end
	
	for k,v in pairs(player.GetAll()) do
		if v:Nick() == targetName[1] then
			print(v:Nick().." has been respawned as a Proxy!")
			v:SetTeam(TEAM_PROXY)
			v:Spawn()
			break
		elseif v == player.GetAll()[#player.GetAll()] then
			print("Could not find any player called "..targetName[1]..". Make sure you enter his/her Steam Nickname!")
		end
	end
	
end
concommand.Add("respawnproxy", RespawnProxy, nil, "Respawns the specified player as a Proxy. Use quotation marks for names with spaces", 268435456)

function SlenderProxyTeam( ply, command, targetName )

	if not (ply == NULL or ply:IsSuperAdmin()) then return end
	if targetName[1] == nil then print("Be sure to put in a name!") return end
	
	
	for i = 1, table.Count(targetName) do
		for k,v in pairs(player.GetAll()) do
			if v:Nick() == targetName[i] then
				if !(table.HasValue(ProxyTeam, v)) then
					table.insert(ProxyTeam, v)
					print("Inserted "..v:Nick().." into the ProxyTeam table!")
				else
					print(v:Nick().." is already in the ProxyTable")
				end
				break
			elseif v == player.GetAll()[#player.GetAll()] then
				print("Could not find any player called "..targetName[i]..". Make sure you enter his/her Steam Nickname!")
			end
		end
	end
	
end
concommand.Add("proxyteam", SlenderProxyTeam, nil, "Adds specified player(s) to the Proxy Team list used with Proxy Mode 3 and 4. Spaces separate names, use quotation marks for names with spaces", 268435456)

function SlenderProxyTeamRemove( ply, command, targetName )

	if not (ply == NULL or ply:IsSuperAdmin()) then return end
	if targetName[1] == nil then print("Be sure to put in a name!") return end
	
	
	for i = 1, table.Count(targetName) do
		for k,v in pairs(player.GetAll()) do
			if v:Nick() == targetName[i] then
				if table.HasValue(ProxyTeam, v) then
					table.remove(ProxyTeam, table.KeyFromValue(ProxyTeam, v))
					print("Removed "..v:Nick().." from the ProxyTeam table!")
				else
					print(v:Nick().." is not in the ProxyTable")
				end
				break
			elseif v == player.GetAll()[#player.GetAll()] then
				print("Could not find any player called "..targetName[i]..". Make sure you enter his/her Steam Nickname!")
			end
		end
	end
	
end
concommand.Add("proxyteam_remove", SlenderProxyTeamRemove, nil, "Removes specified player(s) to the Proxy Team list used with Proxy Mode 3 and 4. Spaces separate names, use quotation marks for names with spaces", 268435456)

function SlenderProxyTeamPrint(ply, command, targetName )

	if not (ply == NULL or ply:IsSuperAdmin()) then return end
	
	PrintTable(ProxyTeam)
	
end
concommand.Add("proxyteam_print", SlenderProxyTeamPrint, nil, "Outputs the current list of players in the Proxy Team list", 268435456)

function SlenderProxyTeamPrioritized( ply, command, targetName )

	if not (ply == NULL or ply:IsSuperAdmin()) then return end
	if targetName[1] == nil then print("Be sure to put in a name!") return end
	
	for k,v in pairs(player.GetAll()) do 
		if v:Nick() == targetName[1] then
			if table.HasValue(PrioritizedProxy, v) then
				print(v:Nick().." is already the prioritized Proxy!")
			else
				table.Empty(PrioritizedProxy)
				table.insert(PrioritizedProxy, v)
				print("Flagged "..v:Nick().." as the prioritized Proxy!")
			end
		elseif v == player.GetAll()[#player.GetAll()] then
			print("Could not find any player called "..targetName[1]..". Make sure you enter his/her Steam Nickname!")
		end
	end
	
end
concommand.Add("proxyteam_prioritized", SlenderProxyTeamPrioritized, nil, "Sets the prioritized Proxy used with Proxy Mode 4. This player will always be Proxy when Slender is another player in the Proxy Team list", 268435456)

function ForceNextProxy( ply, command, targetName )

	if not (ply == NULL or ply:IsSuperAdmin()) then return end
	
	if targetName[1] == nil then print("Be sure to put in a name!") return end
	
	for k,v in pairs(player.GetAll()) do
		if v:Nick() == targetName[1] then
			if v == NextSlender then print(v:Nick().." is currently set to be the next Slender, failed. Run command 'forcenextslendercancel' to clear next Slender flag") return end
			print(v:Nick().." has been flagged to become the next Proxy")
			NextProxy = v
			break
		elseif v == player.GetAll()[#player.GetAll()] then
			print("Could not find any player called "..targetName[1]..". Make sure you enter his/her Steam Nickname!")
		end
	end
	
end
concommand.Add("forcenextproxy", ForceNextProxy, nil, "Sets a player to be the Proxy in the next round. Can only set 1 at a time", 268435456)

function ForceNextProxyCancel( ply, command, targetName )

	if not (ply == NULL or ply:IsSuperAdmin()) then return end
	
	if NextProxy == nil then print("There are currently no players flagged to become Proxy next round") return end
	if !IsValid(NextProxy) then print("NextProxy is invalid, setting to nil") NextProxy = nil return end
	
	print("Removed the flag from "..NextProxy:Nick())
	NextProxy = nil
	
end
concommand.Add("forcenextproxycancel", ForceNextProxyCancel, nil, "Removes the flag from the player designated to be Slender next round, returning it to normal selection", 268435456)