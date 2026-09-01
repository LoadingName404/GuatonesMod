hook.Add("StartCommand","LIDAR_cmd",function(ply, cmd)
	if cmd:KeyDown(IN_ATTACK) then
		cmd:RemoveKey(IN_DUCK)
	end
	cmd:RemoveKey(IN_SPEED)
end)

hook.Add( "PlayerNoClip", "LIDAR_noclip", function( ply, state )
	if state and !GetConVar("sv_cheats"):GetBool() then
		return false
	end
end )