--[[

   --contains commands for zombiesurvival gamemode

   TODO:
   -- currently nothing.

]]

-- ZS COMMANDS --
if engine.ActiveGamemode() == "zombiesurvival" or engine.ActiveGamemode() == string.lower("zombiesurvivaldiversion") or engine.ActiveGamemode() == string.lower("zombiesurvivalmen") then
	-- generates our weapon table for auto completion on giveweapon.
	ulx.weapon_list = {}
	local added = {}
	ulx.item_list = {
		"comp_modbarrel",
		"comp_burstmech",
		"comp_basicecore",
		"comp_busthead",
		"comp_sawblade",
		"comp_propanecan",
		"comp_electrobattery",
		"comp_contaecore",
		"comp_pumpaction",
		"comp_focusbarrel",
		"comp_gaussframe",
		"comp_metalpole",
		"comp_salleather",
		"comp_gyroscope",
		"comp_reciever",
		"comp_cpuparts",
		"comp_launcher",
		"comp_launcherh",
		"comp_shortblade",
		"comp_multibarrel",
		"comp_holoscope",
		"comp_linearactuator",
		"comp_pulsespool",
		"comp_flak",
		"comp_precision",
	}
	--LMFAOOOOOO
	local added_trinkets = {}
	-- i believe ulx stuff is loaded before our GAMEMODE.Items table is built, so we use this hook to delay it.
	hook.Add("InitPostEntity", "ulxweaponlist", function()
		for k, v in ipairs(GAMEMODE.Items) do
			if v.SWEP and not added[v.SWEP] and weapons.Get(v.SWEP) then
				added[v.SWEP] = true
				ulx.weapon_list[#ulx.weapon_list + 1] = v.SWEP
			end
		end
	end)

	hook.Add("InitPostEntity", "ulxitemlist", function()
		for k, v in pairs(GAMEMODE.Skills) do
			if v.Trinket and not added_trinkets[v.Trinket] then
				added_trinkets[v.Trinket] = true
				ulx.item_list[#ulx.item_list + 1] = "trinket_" .. v.Trinket
			end
		end
	end)

	----- REROLL SIGILS -----

	function ulx.rerollsigils(calling_ply)
		for k, v in ipairs(ents.GetAll()) do
			if v:GetClass() == "prop_obj_sigil" then
				v:Remove()
			end
		end
		timer.Simple(0.1, function()
			ulx.fancyLogAdmin(calling_ply, "#A has rerolled the sigils!")
			GAMEMODE:CreateSigils()
		end)
	end
	local rerollsigils = ulx.command("Noon ZS Module", "ulx rerollsigils", ulx.rerollsigils, "!rerollsigils")
	rerollsigils:defaultAccess(ULib.ACCESS_SUPERADMIN)
	rerollsigils:help("rerolls all sigil locations.")

	----- APPLY SKILLS -----

	function ulx.applyskills(calling_ply, target_plys)
		local affected_plys = {}
		for i = 1, #target_plys do
			local v = target_plys[ i ]
			if v:IsValidLivingHuman() then
				v:ApplySkills()
				table.insert( affected_plys, v )
			end
		end
	end
	local applyskills = ulx.command("Noon ZS Module", "ulx applyskills", ulx.applyskills, "!applyskills")
	applyskills:defaultAccess(ULib.ACCESS_SUPERADMIN)
	applyskills:addParam{type = ULib.cmds.PlayersArg}
	applyskills:help("Forces a players skill tree to update.")

	----- GIVE WEAPON -----
	function ulx.giveweapon(calling_ply, target_plys, weapon)
		local affected_plys = {}
		for i = 1, #target_plys do
			local v = target_plys[ i ]
			if weapons.Get(weapon) then
				v:Give(weapon)
				local wep = weapons.Get(weapon)
				if wep.Primary.Ammo then
					v:GiveAmmo(wep.Primary.ClipSize, wep.Primary.Ammo)
				end
				table.insert( affected_plys, v )
			end
		end
	end
	local giveweapon = ulx.command("Noon ZS Module", "ulx giveweapon", ulx.giveweapon, "!giveweapon")
	giveweapon:defaultAccess(ULib.ACCESS_SUPERADMIN)
	giveweapon:addParam{type = ULib.cmds.PlayersArg}
	giveweapon:addParam{type = ULib.cmds.StringArg, hint = "Weapon Name", ULib.cmds.optional, ULib.cmds.takeRestOfLine, completes = ulx.weapon_list}
	giveweapon:help("Gives the specified weapon to the targets.")

	----- FORCE BOSS -----
	function ulx.forceboss(calling_ply, target_plys)
		local affected_plys = {}
		for i = 1, #target_plys do
			local v = target_plys[ i ]
			if v:IsValidZombie() then
				GAMEMODE:SpawnBossZombie(v)
				table.insert( affected_plys, v )
			end
		end
	end
	local forceboss = ulx.command("Noon ZS Module", "ulx forceboss", ulx.forceboss, "!forceboss")
	forceboss:defaultAccess( ULib.ACCESS_SUPERADMIN )
	forceboss:addParam{type = ULib.cmds.PlayersArg}
	forceboss:help("Forces the specified targets to become bosses.")

	----- REDEEM -----
	function ulx.redeem(calling_ply, target_plys)
		local affected_plys = {}
		for i = 1, #target_plys do
			local v = target_plys[ i ]
			if v:IsValidZombie() then
				v:Redeem()
				table.insert( affected_plys, v )
			end
		end
		ulx.fancyLogAdmin( calling_ply, "#A redeemed #T ", affected_plys )
	end
	local redeem = ulx.command("Noon ZS Module", "ulx redeem", ulx.redeem, "!redeem")
	redeem:defaultAccess( ULib.ACCESS_SUPERADMIN )
	redeem:addParam{type = ULib.cmds.PlayersArg}
	redeem:help("Redeems the specified targets.")

	----- RELOAD MAP -----
	function ulx.reloadmap(calling_ply)
		ulx.fancyLogAdmin( calling_ply, "#A reloaded the map.")
		game.ConsoleCommand("changelevel " .. game.GetMap() .. "\n")
	end
	local reloadmap = ulx.command("Noon ZS Module", "ulx reloadmap", ulx.reloadmap, "!reloadmap")
	reloadmap:defaultAccess( ULib.ACCESS_SUPERADMIN )
	reloadmap:help("Reloads the map.")

	----- ADD POINTS -----
	function ulx.addpoints(calling_ply, target_plys, amount)
		local affected_plys = {}
		for i = 1, #target_plys do
			local v = target_plys[ i ]
			if v:IsValidLivingHuman() then
				v:AddPoints(amount)
				table.insert( affected_plys, v )
			end
		end
		ulx.fancyLogAdmin( calling_ply, "#A gave #T " .. string.lower(amount) .. " points", affected_plys )
	end
	local addpoints = ulx.command("Noon ZS Module", "ulx addpoints", ulx.addpoints, "!addpoints")
	addpoints:defaultAccess(ULib.ACCESS_SUPERADMIN)
	addpoints:addParam{type = ULib.cmds.PlayersArg}
	addpoints:addParam{type = ULib.cmds.NumArg, min = 1, max = 99999, hint = "Amount", ULib.cmds.round}
	addpoints:help("Give the specified amount of points to your targets.")

	----- APPLY STATUS EFFECT -----
	function ulx.ase(calling_ply, target_plys, status, seconds) -- i hated using lua_run for this, so lets use a ulx module instead
		local affected_plys = {}

		for i = 1, #target_plys do
			local v = target_plys[ i ]

			v:GiveStatus(string.lower(status), seconds)
			table.insert( affected_plys, v )
		end
		ulx.fancyLogAdmin( calling_ply, "#A gave #T " .. string.lower(status) .. " for " .. seconds .. " seconds ", affected_plys )
	end
	local ASE = ulx.command("Noon ZS Module", "ulx ase", ulx.ase, "!ase")
	ASE:defaultAccess(ULib.ACCESS_SUPERADMIN)
	ASE:addParam{type = ULib.cmds.PlayersArg}
	ASE:addParam{type = ULib.cmds.StringArg, hint = "Status effect", ULib.cmds.optional}
	ASE:addParam{type = ULib.cmds.NumArg, min = 0, max = 9999, hint = "Duration", ULib.cmds.round}
	ASE:help("Applies the given status effect to the given targets.")


	----- REMOVE STATUS EFFECT -----
	function ulx.rse(calling_ply, target_plys, status) -- used for purging buffs/debuffs from players.
		local affected_plys = {}
		for i = 1, #target_plys do
			local v = target_plys[ i ]
			v:RemoveStatus(string.lower(status))
			table.insert( affected_plys, v )
		end
		ulx.fancyLogAdmin( calling_ply, "#A removed " .. string.lower(status) .. " from #T" , affected_plys )
	end
	local RSE = ulx.command("Noon ZS Module", "ulx rse", ulx.rse, "!rse")
	RSE:defaultAccess(ULib.ACCESS_SUPERADMIN)
	RSE:addParam{type = ULib.cmds.PlayersArg}
	RSE:addParam{type = ULib.cmds.StringArg, hint = "Status effect", ULib.cmds.optional}
	RSE:help("Removes the given status effect from the given targets.")


	----- SLAY ALL BOTS -----
	function ulx.slayallbots(calling_ply) -- self explanatory, slays all bots
		for k, v in pairs(player.GetAll()) do
			 if v:Team() == TEAM_UNDEAD and v:IsBot() then
				v:Kill()
			end
		end
		ulx.fancyLogAdmin(calling_ply, "#A slayed all zombie bots.")
	end
	local SAB = ulx.command("Noon ZS Module", "ulx slayallbots", ulx.slayallbots, "!slayallbots")
	SAB:defaultAccess(ULib.ACCESS_ADMIN)
	SAB:help("Slays all zombie bots.")

	----- WAVE LENGTH END -----
	function ulx.setwaveend(calling_ply, seconds) -- sets the length of the current wave, useful for navmeshing or testing
		gamemode.Call("SetWaveEnd", CurTime() + seconds)
		ulx.fancyLogAdmin(calling_ply, "#A set the wave length to " .. seconds .. " seconds.")
	end
	local setwaveend = ulx.command("Noon ZS Module", "ulx setwaveend", ulx.setwaveend, "!setwaveend")
	setwaveend:defaultAccess(ULib.ACCESS_SUPERADMIN)
	setwaveend:addParam{ type = ULib.cmds.NumArg, hint = "seconds", ULib.cmds.optional, min = 0, max = 99999}
	setwaveend:help("Sets the length of the current wave. Does not work on prep wave or intermission.")

	----- WAVE LENGTH START -----
	function ulx.setwavestart(calling_ply, seconds) -- sets the length of the current wave, useful for navmeshing or testing
		gamemode.Call("SetWaveStart", CurTime() + seconds)

		ulx.fancyLogAdmin(calling_ply, "#A set the time until wave start to " .. seconds .. " seconds.")
	end
	local setwavestart = ulx.command("Noon ZS Module", "ulx setwavestart", ulx.setwavestart, "!setwavestart")
	setwavestart:defaultAccess(ULib.ACCESS_SUPERADMIN)
	setwavestart:addParam{ type = ULib.cmds.NumArg, hint = "seconds", ULib.cmds.optional, min = 0, max = 99999}
	setwavestart:help("Sets the time for the wave to start.")

	----- SET ZOMBIE CLASS -----
	function ulx.setclass(calling_ply, target_plys, zombieclass) -- sets the zombie to the specified class.
		local affected_plys = {}

		for i = 1, #target_plys do
			local v = target_plys[ i ]
			if v:IsValid() and v:Team() == TEAM_UNDEAD then
				v:Kill()
			   v:SetZombieClassName(zombieclass)
			   table.insert( affected_plys, v )
			else
				ULib.tsayError( calling_ply, v:Nick() .. " is not a zombie!", true )
			end
		end
		ulx.fancyLogAdmin(calling_ply, "#A set #T's zombie class to " .. zombieclass, affected_plys )
	end
	local setclass = ulx.command("Noon ZS Module", "ulx setclass", ulx.setclass, "!setclass")
	setclass:defaultAccess(ULib.ACCESS_SUPERADMIN)
	setclass:addParam{type = ULib.cmds.PlayersArg}
	setclass:addParam{type = ULib.cmds.StringArg, hint = "Zombie Class", ULib.cmds.optional}
	setclass:help("Sets the targets zombie class to your input. This command is case sensitive.")

	----- ADD INVENTORY ITEM -----
	function ulx.addinvitem(calling_ply, target_plys, itemname)
		local affected_plys = {}

		for i = 1, #target_plys do
			local v = target_plys[ i ]

			if v:Team() == TEAM_UNDEAD then
				ULib.tsayError( calling_ply, v:Nick() .. " is a zombie!", true )
			end
			if v:IsValidLivingHuman() then
				if v:HasInventoryItem(itemname) then
					ULib.tsayError( calling_ply, v:Nick() .. " has that item!", true )
				else
					v:AddInventoryItem(itemname)
					table.insert( affected_plys, v )
				end
			end
		end
		ulx.fancyLogAdmin(calling_ply, "#A added " .. itemname .. " to #T's inventory." , affected_plys)
	end
	local addinvitem = ulx.command("Noon ZS Module", "ulx addinvitem", ulx.addinvitem, "!addinvitem")
	addinvitem:defaultAccess(ULib.ACCESS_SUPERADMIN)
	addinvitem:addParam{type = ULib.cmds.PlayersArg}
	addinvitem:addParam{type = ULib.cmds.StringArg, hint = "Trinket or component name", ULib.cmds.optional, ULib.cmds.takeRestOfLine, completes = ulx.item_list}
	--addinvitem:addParam{type = ULib.cmds.StringArg, hint = "Trinket or component name", ULib.cmds.optional}
	addinvitem:help("Adds the given trinket or component to the targets inventory.")

	----- TAKE INVENTORY ITEM -----
	function ulx.takeinvitem(calling_ply, target_plys, itemname)
		local affected_plys = {}

		for i = 1, #target_plys do
			local v = target_plys[ i ]

			if v:Team() == TEAM_UNDEAD then
				ULib.tsayError( calling_ply, v:Nick() .. " is a zombie!", true )
			end

			if v:IsValidLivingHuman() then
				v:TakeInventoryItem(itemname)
				table.insert( affected_plys, v )
			end
		end
		ulx.fancyLogAdmin(calling_ply, "#A removed " .. itemname .. " from #T's inventory." , affected_plys)
	end
	local takeinvitem = ulx.command("Noon ZS Module", "ulx takeinvitem", ulx.takeinvitem, "!takeinvitem")
	takeinvitem:defaultAccess(ULib.ACCESS_SUPERADMIN)
	takeinvitem:addParam{type = ULib.cmds.PlayersArg}
	takeinvitem:addParam{type = ULib.cmds.StringArg, hint = "Trinket or component name", ULib.cmds.optional}
	takeinvitem:help("Takes the given trinket or component from the targets inventory.")

	----- GHOST -----
	function ulx.ghost(calling_ply)
		if not calling_ply:IsValid() then
			Msg("You cannot use this command from console.\n")
			return
		end

		if calling_ply:IsValidLivingHuman() then
			Ghostpos = calling_ply:GetPos()
			calling_ply:Spectate(OBS_MODE_ROAMING)

			ulx.fancyLogAdmin(calling_ply, "#A entered ghost.")
		else
			ULib.tsayError(calling_ply, "You are a zombie!", true)
		end
	end
	local ghost = ulx.command("Noon ZS Module", "ulx ghost", ulx.ghost, "!ghost")
	ghost:defaultAccess(ULib.ACCESS_SUPERADMIN)
	ghost:help("Puts you into free-cam, bots should ignore you in this mode.")

	----- UNGHOST -----
	function ulx.unghost(calling_ply)
		if calling_ply:IsValid() and not calling_ply:IsValidLivingZombie() then
			calling_ply:UnSpectate()
			calling_ply:Spawn()
			calling_ply:SetPos(Ghostpos)

			ulx.fancyLogAdmin(calling_ply, "#A left ghost.")
		elseif calling_ply:IsValidLivingZombie() then
			ULib.tsayError(calling_ply, "You are a zombie!", true)
		end
	end
	local unghost = ulx.command("Noon ZS Module", "ulx unghost", ulx.unghost, "!unghost")
	unghost:defaultAccess(ULib.ACCESS_SUPERADMIN)
	unghost:help("Used to leave ghost, will respawn you and remove all your weapons/trinkets.")

	----- REMNAIL -----
	function ulx.remnail(calling_ply, target) -- im not sure if you can target a single player with ulx, so i did a for loop to get our target. 
		local nails = ents.FindByClass("prop_nail")
		local remnailtarget

		if not nails then
			return
		end

		for i = 1, #target do
			 remnailtarget = target[i]
		end

		if remnailtarget:IsValid() then
			for i, nail in pairs(nails) do
				if nail:GetOwner() == remnailtarget then
					nail:Remove()
				elseif nail:GetOwner() ~= remnailtarget then
				end
			end
			ulx.fancyLogAdmin(calling_ply, "#A unnailed " .. remnailtarget:Nick() .. "'s props.")
		end
	end
	local remnail = ulx.command("Noon ZS Module", "ulx remnail", ulx.remnail, "!remnail")
	remnail:defaultAccess(ULib.ACCESS_ADMIN)
	remnail:addParam{type = ULib.cmds.PlayersArg}
	remnail:help("Will unnail all of the targets props.")

	----- FORCE BRING -----
	function ulx.fbring(calling_ply, target_plys)
		if not calling_ply:IsValid() then
			Msg("You cannot use this command from console.\n")
			return
		end

		local affected_plys = {}
		for i = 1, #target_plys do
			local v = target_plys[ i ]
			if v:IsValid() and v:Alive() then

				local fbringpos = calling_ply:GetPos()
				local fbringangles = calling_ply:EyeAngles()

				v:SetPos(fbringpos)
				v:SetAngles(fbringangles)

				table.insert(affected_plys, v)
			else
				ULib.tsayError(calling_ply, v:Nick() .. " is not alive!", true)
			end
		end
		ulx.fancyLogAdmin(calling_ply, "#A brought #T to their position.", affected_plys)
	end
	local fbring = ulx.command("Noon ZS Module", "ulx fbring", ulx.fbring, "!fbring")
	fbring:defaultAccess(ULib.ACCESS_ADMIN)
	fbring:addParam{type = ULib.cmds.PlayersArg, target = "!^"}
	fbring:help("Will bring a player to your exact position, even if something is in the way.")

	----- CREATE ZOMBIE SPAWN -----
	function ulx.createzspawn(calling_ply) -- will create a nest at your location. i just copy pasted the fleshcreeper placement code lol, should work though
		if not calling_ply:IsValid() then
			Msg("You cannot use this command from console.\n")
			return
		end

		local allzombies = team.GetPlayers(TEAM_HUMAN)
		local pos = calling_ply:GetPos()
		local ang = calling_ply:EyeAngles()
		ang.pitch = 0
		ang.roll = 0
		local forward = ang:Forward()
		local right = ang:Right()
		local endpos = pos + forward * 32

		local tr = util.TraceLine({start = pos, endpos = endpos, filter = allzombies, mask = MASK_PLAYERSOLID})


		tr = util.TraceLine({start = endpos, endpos = endpos + Vector(0, 0, -48), filter = allzombies, mask = MASK_PLAYERSOLID})
		local hitnormal = tr.HitNormal
		local z = hitnormal.z
		if not tr.HitWorld or tr.HitSky or z < 0.75 then
			ULib.tsayError(calling_ply, "Not enough room for a nest!", true)
			return
		end

		local hitpos = tr.HitPos

		for x = -20, 20, 20 do
			for y = -20, 20, 20 do
				local start = endpos + x * right + y * forward
				tr = util.TraceLine({start = start, endpos = start + Vector(0, 0, -48), filter = allzombies, mask = MASK_PLAYERSOLID})
				if not tr.HitWorld or tr.HitSky or math.abs(tr.HitNormal.z - z) >= 0.2 then
					ULib.tsayError(calling_ply, "Not enough room for a nest!", true)
					return
				end
			end
		end

		local spawnpositions = {
			Vector(17, 17, 0),
			Vector(-17, -17, 0),
			Vector(17, 17, 64),
			Vector(-17, -17, 64)
		}
		for _, spos in pairs(spawnpositions) do
			if bit.band(util.PointContents(hitpos + spos), CONTENTS_SOLID) == CONTENTS_SOLID then
				ULib.tsayError(calling_ply, "Not enough room for a nest!", true)
				return
			end
		end

		local ent = ents.Create("prop_creepernest")
		if ent:IsValid() then
			ent:SetPos(pos)
			ent:SetAngles(ang)
			ent:Spawn()

			ent:SetNestHealth(1000)
			ent:SetNestBuilt(true)
			ent:SetNestOwner(calling_ply)

			ulx.fancyLogAdmin(calling_ply, "#A created a zombie nest.", affected_plys)
		end
	end
	local createzspawn = ulx.command("Noon ZS Module", "ulx createzspawn", ulx.createzspawn, "!createzspawn")
	createzspawn:defaultAccess(ULib.ACCESS_SUPERADMIN)
	createzspawn:help("Will create a zombie nest at your position.")

	----- END ROUND -----
	function ulx.endround(calling_ply, teamname) -- will end the game, the winner will be the team you input.
		if string.lower(teamname) == "human" then
			gamemode.Call("EndRound", TEAM_HUMAN)
			ulx.fancyLogAdmin(calling_ply, "#A ended the game early, human team won." , affected_plys)
		elseif string.lower(teamname) == "zombie" then
			gamemode.Call("EndRound", TEAM_UNDEAD)
			ulx.fancyLogAdmin(calling_ply, "#A ended the game early, zombie team won." , affected_plys)
		else
			ULib.tsayError( calling_ply, "That is not a valid team!", true )
		end
	end
	local endround = ulx.command("Noon ZS Module", "ulx endround", ulx.endround, "!endround")
	endround:defaultAccess(ULib.ACCESS_SUPERADMIN)
	endround:addParam{type = ULib.cmds.StringArg, hint = "Winning Team", ULib.cmds.optional}
	endround:help("Will instantly end the game, the winning team will be the team you input.")

	----- CLEAR ALL LOOT -----
	function ulx.clearloot(calling_ply) -- will delete every dropped item / weapon on the map
		for k, v in pairs(ents.GetAll()) do
			if v:GetClass() == "prop_invitem" then
				v:Remove()
			elseif v:GetClass() == "prop_ammo" then
				v:Remove()
			elseif v:GetClass() == "prop_weapon" then
				v:Remove()
			end
		end
		ulx.fancyLogAdmin(calling_ply, "#A cleared all loot on the map.")
	end
	local clearloot = ulx.command("Noon ZS Module", "ulx clearloot", ulx.clearloot, "!clearloot")
	clearloot:defaultAccess(ULib.ACCESS_SUPERADMIN)
	clearloot:help("Will delete every dropped item currently on the map.")

	----- SET WAVE -----
	function ulx.setwave(calling_ply, wave) -- will set the current wave to your input.
		gamemode.Call("SetWave", wave)
		ulx.fancyLogAdmin(calling_ply, "#A set the current wave to wave " .. wave .. ".")
	end
	local setwave = ulx.command("Noon ZS Module", "ulx setwave", ulx.setwave, "!setwave")
	setwave:defaultAccess(ULib.ACCESS_SUPERADMIN)
	setwave:addParam{type = ULib.cmds.NumArg, min = 1, max = 6, hint = "Wave", ULib.cmds.round}
	setwave:help("Will set the current wave to your input.")

	----- GIVE AMMO -----

	ulx.ammo_types = {
		"Pistol",
		"Buckshot",
		"SMG1",
		"Assault Rifle",
		"Rifle",
		"Pulse",
		"XbowBolt",
		"Explosives",
		"Chemical",
		"Nails",
		"Medical Supplies",
		"Boards",
		"Scrap"
	}

	function ulx.sgiveammo(calling_ply, target_plys, amount, ammo_type) -- will silently give ammo to your targets. probably could have coded this better but whatever
		local affected_plys = {}
		for i = 1, #target_plys do
			local v = target_plys[ i ]
			if v:IsValidLivingHuman() then

				if ammo_type ~= "" then
					v:GiveAmmo(amount, string.lower(ammo_type), true)
				end

				if ammo_type == "Nails" then
					v:GiveAmmo(amount, "GaussEnergy", true)
				end

				if ammo_type == "Boards" then
					v:GiveAmmo(amount, "SniperRound", true)
				end

				if ammo_type == "Assault Rifle" then
					v:GiveAmmo(amount, "AR2", true)
				end

				if ammo_type == "Rifle" then
					v:GiveAmmo(amount, "357", true)
				end

				if ammo_type == "Explosives" then
					v:GiveAmmo(amount, "impactmine", true)
				end

				if ammo_type == "Medical Supplies" then
					v:GiveAmmo(amount, "Battery", true)
				end

			else
				ULib.tsayError( calling_ply, "that player is not human!", true )
			end
		end
	end
	local sgiveammo = ulx.command("Noon ZS Module", "ulx sgiveammo", ulx.sgiveammo, "!sgiveammo")
	sgiveammo:defaultAccess(ULib.ACCESS_SUPERADMIN)
	sgiveammo:addParam{type = ULib.cmds.PlayersArg}
	sgiveammo:addParam{type = ULib.cmds.NumArg, min = 1, max = 9999, hint = "Ammo amount", ULib.cmds.round}
	sgiveammo:addParam{type = ULib.cmds.StringArg, hint = "Ammo Type", ULib.cmds.optional, ULib.cmds.takeRestOfLine, completes = ulx.ammo_types}
	sgiveammo:help("Will silently give ammo to your targets.")

	----- GIVE CURRENT WEAPON AMMO -----
	function ulx.giveheldammo(calling_ply, target_plys, amount)
		local affected_plys = {}
		for i = 1, #target_plys do
			local v = target_plys[ i ]
			if v:IsValidLivingHuman() then
				local weapon = v:GetActiveWeapon()
				v:GiveAmmo(amount, weapon:GetPrimaryAmmoType())
				table.insert( affected_plys, v )
			else
			ULib.tsayError( calling_ply, v:Nick() .. " is not a human!", true )
			end
		end
		ulx.fancyLogAdmin(calling_ply, "#A gave #T " .. amount .. " ammo for their current weapon.", affected_plys)
	end
	local giveheldammo = ulx.command("Noon ZS Module", "ulx giveheldammo", ulx.giveheldammo, "!giveheldammo")
	giveheldammo:defaultAccess(ULib.ACCESS_SUPERADMIN)
	giveheldammo:addParam{type = ULib.cmds.PlayersArg}
	giveheldammo:addParam{type = ULib.cmds.NumArg, min = 1, max = 9999, hint = "Ammo amount", ULib.cmds.round}
	giveheldammo:help("Will give ammo for whatever weapon your targets are holding.")
end