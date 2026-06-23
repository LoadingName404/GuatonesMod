hook.Add( "InitPostEntity", "AutoTTTMapVote", function()
	if LocalPlayer():IsAdmin()~=true then return end
	
	
	
	net.Start("PSY_mapvote_getGamemodeTimeLimit")
	net.SendToServer()
	
end)

