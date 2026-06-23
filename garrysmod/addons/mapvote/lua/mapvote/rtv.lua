RTV2 = {}

RTV2.ChatCommands = {
	
	"!rtv",
	"/rtv",
	"rtv"

}


RTV2.TotalVotes = 0

local xconfig = {
	RTVPlayerPercent = 60,
	RTVCooldownAfterMapChange = 60,
	CooldownBetweenRTVs = 10,
	RTVMinimumPlayersRequired = 3,
	allowRTV = true
}

if file.Exists( "mapvote/config.txt", "DATA" ) then 
	xconfig = util.JSONToTable(file.Read( "mapvote/config.txt", "DATA" ))
end

RTV2.PlayerPercent = tonumber(xconfig.RTVPlayerPercent) / 100
RTV2.CooldownBetweenRTVs = tonumber(xconfig.CooldownBetweenRTVs)
RTV2.Wait = tonumber(xconfig.RTVCooldownAfterMapChange)
RTV2._ActualWait = CurTime() + RTV2.Wait
RTV2._ActualWaitPlayers = {}
RTV2._ActualWaitUnRTVPlayers = {}

function RTV2.ShouldChange()
	return RTV2.TotalVotes >= math.Round(#player.GetHumans()*RTV2.PlayerPercent)
end

function RTV2.RemoveVoteOnLeave()
	RTV2.TotalVotes = math.Clamp( RTV2.TotalVotes - 1, 0, math.huge )
	PrintMessage( HUD_PRINTTALK, "A player has left. RTV: ("..RTV2.TotalVotes.."/"..math.Round(#player.GetHumans()*RTV2.PlayerPercent)..")".."["..math.Round(100*RTV2.TotalVotes/#player.GetHumans()).."% / "..(RTV2.PlayerPercent*100).."%]"  )
end

function RTV2.Start()
	RTV2.ChangingMaps = true
	if GAMEMODE_NAME == "terrortown" then
		net.Start("RTV_Delay")
		net.Broadcast()

		hook.Add("TTTEndRound", "MapvoteDelayed", function()
			PMapVote.Start(nil, nil, nil, nil)
			hook.Remove("TTTEndRound", "MapvoteDelayed")
		end)
	elseif GAMEMODE_NAME == "deathrun" then
		net.Start("RTV_Delay")
		net.Broadcast()

		hook.Add("RoundEnd", "MapvoteDelayed", function()
			PMapVote.Start(nil, nil, nil, nil)
			hook.Remove("RoundEnd", "MapvoteDelayed")
		end)

	else
		PrintMessage( HUD_PRINTTALK, "The vote has been rocked, MapVote imminent")
		timer.Simple(4, function()
			PMapVote.Start(nil, nil, nil, nil)
		end)
	end
end


function RTV2.CanVote( ply )
	local plyCount = table.Count(player.GetHumans())
	
	if not xconfig.allowRTV then
		return false, "RTV has been disabled by the server"
	end
	
	if RTV2._ActualWaitPlayers and RTV2._ActualWaitPlayers[ply] then
		if RTV2._ActualWaitPlayers[ply] >= CurTime() then
			return false, "You must wait a bit before voting again!"
		end
	end
	
	if RTV2._ActualWait >= CurTime() then
		return false, "You must wait a bit before voting!"
	end
	
	if GetGlobalBool( "In_Voting" ) then
		return false, "There is currently a vote in progress!"
	end

	if ply.RTVoted then
		return false, "You have already voted to Rock the Vote!"
	end

	if RTV2.ChangingMaps then
		return false, "There has already been a vote, the map is going to change!"
	end
	
	if plyCount < 1 then
        return false, "You need more players before you can rock the vote!"
    end

	return true

end

function RTV2.AddVote( ply )

	if (#player.GetHumans() >= xconfig.RTVMinimumPlayersRequired) and RTV2.CanVote( ply ) then
		RTV2.TotalVotes = RTV2.TotalVotes + 1
		ply.RTVoted = true
		MsgN( ply:Nick().." has voted to Rock the Vote." )
		PrintMessage( HUD_PRINTTALK, ply:Nick().." has voted to Rock the Vote. ("..RTV2.TotalVotes.."/"..math.Round(#player.GetHumans()*RTV2.PlayerPercent)..")".." ["..math.Round(100*RTV2.TotalVotes/#player.GetHumans()).."% / "..(RTV2.PlayerPercent*100).."%]"  )
		
		RTV2._ActualWaitUnRTVPlayers[ply] = CurTime() + RTV2.CooldownBetweenRTVs
		if RTV2.ShouldChange() then
			RTV2.Start()
		end
	elseif (#player.GetHumans() < xconfig.RTVMinimumPlayersRequired) then
		ply:ChatPrint("Not enough players to use RTV. Required: "..tostring(xconfig.RTVMinimumPlayersRequired))	
	end
	
end

function RTV2.resetVotes()
	for i, ply in ipairs(player.GetHumans()) do
		if ply.RTVoted != nil and ply.RTVoted then
			ply.RTVoted = false
			RTV2.TotalVotes = RTV2.TotalVotes - 1
		end
	end
	RTV2.ChangingMaps = false
end

function RTV2.CanUnVote( ply )

	if RTV2._ActualWaitUnRTVPlayers and RTV2._ActualWaitUnRTVPlayers[ply] then
		if RTV2._ActualWaitUnRTVPlayers[ply] >= CurTime() then
			return false, "You must wait a bit before unvoting again!"
		end
	end

	if GetGlobalBool( "In_Voting" ) then
		return false, "There is currently a vote in progress!"
	end

	if not ply.RTVoted then
		return false, "You haven't voted to Rock the Vote!"
	end

	if RTV2.ChangingMaps then
		return false, "Can't revoke your vote, the map is going to change!"
	end

	return true

end

function RTV2.RemoveVote( ply )
	local can, err = RTV2.CanUnVote(ply)

	if not can then
		ply:PrintMessage( HUD_PRINTTALK, err )
		return
	end
	
	ply.RTVoted = false
	RTV2.TotalVotes = RTV2.TotalVotes - 1
	PrintMessage( HUD_PRINTTALK, ply:Nick().." has unvoted to Rock the Vote. ("..RTV2.TotalVotes.."/"..math.Round(#player.GetHumans()*RTV2.PlayerPercent)..")".." ["..math.Round(100*RTV2.TotalVotes/#player.GetHumans()).."% / "..(RTV2.PlayerPercent*100).."%]"  )
	RTV2._ActualWaitPlayers[ply] = CurTime() + RTV2.CooldownBetweenRTVs
end




function RTV2.CanUnVoteOnLeave( ply )

	if GetGlobalBool( "In_Voting" ) then
		return false, "There is currently a vote in progress!"
	end

	if not ply.RTVoted then
		return false, "You haven't voted to Rock the Vote!"
	end

	if RTV2.ChangingMaps then
		return false, "Can't revoke your vote, the map is going to change!"
	end

	return true

end

function RTV2.StartVote( ply )

	local can, err = RTV2.CanVote(ply)

	if not can then
		ply:PrintMessage( HUD_PRINTTALK, err )
		return
	end

	RTV2.AddVote( ply )

end

hook.Add( "Initialize", "MapVoteRTVSetup", function()
	if RTV then
		RTV = RTV2
		hook.Add( "PlayerSay", "RTV2 Chat Commands", function( ply, text )
			if(string.lower(text) == "!unrtv") then
				RTV2.RemoveVote( ply )
				return ""
			end	
		end )
		
	else
		hook.Add( "PlayerDisconnected", "Remove RTV2", function( ply )
			local can, err = RTV2.CanUnVoteOnLeave(ply)
			if can then
				RTV2.RemoveVoteOnLeave()
			end
		end )

		hook.Add( "PlayerSay", "RTV2 Chat Commands", function( ply, text )
			if table.HasValue( RTV2.ChatCommands, string.lower(text) ) then
				RTV2.StartVote( ply )
				return ""
			elseif(string.lower(text) == "!unrtv") then
				RTV2.RemoveVote( ply )
				return ""
			end	

		end )
		concommand.Add( "rtv_start", RTV2.StartVote )
	end
	if engine.ActiveGamemode() == "thehidden" then
		function GAMEMODE:PlayerSay( ply, text )
			return text
		end

		if RTV.Commands then 
			RTV2.Commands = {} 
			table.CopyFromTo(RTV.Commands, RTV2.Commands) 
		end

		hook.Add( "PlayerDisconnected", "Remove RTV2", function( ply )
			local can, err = RTV2.CanUnVoteOnLeave(ply)
			if can then
				RTV2.RemoveVoteOnLeave()
			end
		end )

		hook.Add( "PlayerSay", "RTV2 Chat Commands", function( ply, text )
			if table.HasValue( RTV2.ChatCommands, string.lower(text) ) then
				RTV2.StartVote( ply )
				return ""
			elseif(string.lower(text) == "!unrtv") then
				RTV2.RemoveVote( ply )
				return ""
			end	

		end )
	end
end)