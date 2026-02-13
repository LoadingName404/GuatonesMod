
util.AddNetworkString("kill_feed_add")

function GM:AddKillFeed(ply, inflictor, attacker)
	net.Start("kill_feed_add")
	net.WriteEntity(ply)
	net.WriteEntity(inflictor)
	net.WriteEntity(attacker)
	
	local dmgtype
	if (attacker == ply) or IsValid(attacker) == true then
		dmgtype = DMG_BLAST
	else
		dmgtype = DMG_AIRBOAT
	end
	
	if ply.LastDamageInfo then
		net.WriteUInt(dmgtype, 32)
	else
		net.WriteUInt(0, 32)
	end
	net.Broadcast()
end
