local function disableForSlender(ply)
	if ply:Team() == TEAM_SLENDER then
		return false
	end
    if ply:GetObserverMode() != OBS_MODE_NONE then
		return false
	end
end
hook.Add( "PS2_VisualsShouldShow", "Hide; TEAM_SLENDER", disableForSlender )
hook.Add( "PS2_PlayermodelShouldShow", "Hide; TEAM_SLENDER", disableForSlender )