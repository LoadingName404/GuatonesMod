local min = math.min
local max = math.max
local clamp = math.Clamp

--[[-------------------------------------------------------------------------
-- Main Control Input
---------------------------------------------------------------------------]]

-- If cars have their own StartCommand function, it runs that
-- If cars have their engine frozen, it clears all movement and blocks it from passing onto the car
function GM:StartCommand(ply, cmd)
	local car = ply:GetCar()
	if IsValid(car) and ply:InVehicle() then
		if car:IsEngineFrozen() then cmd:ClearMovement() return end
		if car.StartCommand then
			car:StartCommand(ply, cmd)
		end
	end

	-- Ping (This works even outside cars!)
	if SERVER and cmd:KeyDown(IN_ATTACK2) then
		ply:PingNearestOpponent()
	end
end

--[[-------------------------------------------------------------------------
-- Boosting (Externally handled from cars to allow control over boost times)
---------------------------------------------------------------------------]]
GM.BoostSettings = GAMEMODE and GAMEMODE.BoostSettings or {}
local boosttime, boostcharge, boostdelay = GM.BoostSettings[1], GM.BoostSettings[2], GM.BoostSettings[3]

-- Network boost value changes. This is because cvars callbacks apparently don't work on clients for Replicated ConVars
-- We also do not want to parse the string into floats multiple times every single tick when they rarely change
if SERVER then
	util.AddNetworkString("drs_boostsettings")
	
	GM.BoostSettings = {GetConVar("drs_boost_time"):GetFloat(), GetConVar("drs_boost_recharge_rate"):GetFloat(), GetConVar("drs_boost_recharge_delay"):GetFloat()}
	boosttime, boostcharge, boostdelay = GM.BoostSettings[1], GM.BoostSettings[2], GM.BoostSettings[3]

	local function do_update(cvar, old, new)
		if old ~= new then
			local float = GetConVar(cvar):GetFloat()
			local num = cvar == "drs_boost_time" and 1 or cvar == "drs_boost_recharge_rate" and 2 or 3
			GAMEMODE.BoostSettings[num] = float
			boosttime, boostcharge, boostdelay = GAMEMODE.BoostSettings[1], GAMEMODE.BoostSettings[2], GAMEMODE.BoostSettings[3]

			-- Network to clients
			net.Start("drs_boostsettings")
				net.WriteUInt(num, 2)
				net.WriteFloat(float)
			net.Broadcast()
		end
	end
	cvars.AddChangeCallback("drs_boost_time", do_update)
	cvars.AddChangeCallback("drs_boost_recharge_rate", do_update)
	cvars.AddChangeCallback("drs_boost_recharge_delay", do_update)

	-- Clients requesting a full sync
	net.Receive("drs_boostsettings", function(len, ply)
		net.Start("drs_boostsettings")
			net.WriteUInt(0, 2) -- 0 = all values networked
			for i = 1,3 do
				net.WriteFloat(GAMEMODE.BoostSettings[i])
			end
		net.Send(ply)
	end)
else
	net.Receive("drs_boostsettings", function()
		local num = net.ReadUInt(2)
		if num == 0 then
			for i = 1,3 do
				GAMEMODE.BoostSettings[i] = net.ReadFloat()
			end
		else
			GAMEMODE.BoostSettings[num] = net.ReadFloat()
		end
		boosttime, boostcharge, boostdelay = GAMEMODE.BoostSettings[1], GAMEMODE.BoostSettings[2], GAMEMODE.BoostSettings[3]
	end)

	-- Request a full sync once we've loaded in
	hook.Add("InitPostEntity", "drs_SyncBoostValues", function() net.Start("drs_boostsettings") net.SendToServer() end)
end

-- Actually performing the boosting is done here
local ENTITY = FindMetaTable("Entity")

-- Updates and calculates the car's current boost based on the server's convar settings
-- This boost system is prediction-friendly, as it stores the times at which the boosting is toggled, and calculates the
-- remaining boost based on the time difference thereto. This means even when this is multiple times predicted in the same tick,
-- it will always produce the same amount of boost time left; down to the precision of the Client/Server ping/communication delay
function ENTITY:CalcBoost(wants_to_boost)
	local boost = self:GetBoostLeft()
	local CT = CurTime()
	if wants_to_boost and boost > 0 then
		if not self:GetIsBoosting() or not self.BoostToggleTime then
			self:SetIsBoosting(true)
			self.BoostToggleTime = CT
			self.BoostCache = boost
		end

		self:SetBoostLeft(max(0, self.BoostCache - (CT-self.BoostToggleTime)/boosttime))
		return
	end

	if self:GetIsBoosting() then
		self:SetIsBoosting(false)
		self.BoostToggleTime = CT + boostdelay -- Delay recovery by this amount
		self.BoostCache = boost
	end

	if boost < 1 and CT >= self.BoostToggleTime then
		self:SetBoostLeft(min(1, self.BoostCache + (CT - self.BoostToggleTime)*boostcharge/boosttime))
	end
end

--[[-------------------------------------------------------------------------
-- Third Person Camera
---------------------------------------------------------------------------]]
local toggleperspective_setting = GetConVar("drs_firstperson")

function GM:VehicleMove(ply, vehicle, mv)
	-- Allow toggling of third person mode ONLY if the convar is 2 or higher
	if mv:KeyPressed(IN_WALK) and (toggleperspective_setting:GetInt() > 1) then
		vehicle:SetThirdPersonMode(not vehicle:GetThirdPersonMode())
	end
end

if SERVER then
	cvars.AddChangeCallback("drs_firstperson", function(convar, old, new)
		if new == "0" or new == "1" then
			local bool = new == "0"
			for k,v in pairs(player.GetAll()) do
				if IsValid(v:GetVehicle()) then v:GetVehicle():SetThirdPersonMode(bool) end
			end
		end
	end)
end

--[[-------------------------------------------------------------------------
-- Getting Stuck/Being upside-down
---------------------------------------------------------------------------]]
local recover_setting = GetConVar("drs_recover_delay")
local STUCK_VELOCITY_TOLERANCE = 50 -- Velocity tolerance to be considered "stuck"

--[[function GM:HandlePlayerRecover(ply, car, cmd)
	if cmd:KeyDown(IN_RELOAD) then
		if not ply.RecoverStillHeldDown then
			if car:GetVelocity():Length() <= STUCK_VELOCITY_TOLERANCE then
				local CT = CurTime()
				if not ply.RecoveryTime then
					ply.RecoveryTime = CT + recover_setting:GetFloat()
					if CLIENT then ply.RecoveryStartTime = CT end
				end

				if ply.RecoveryTime <= CT then
					if SERVER and car.ResetCar then car:ResetCar() end
					ply.RecoverStillHeldDown = true
					if CLIENT then ply.RecoveryStartTime = nil end
				end
			elseif ply.RecoverTime then
				ply.RecoveryTime = nil
				if CLIENT then ply.RecoveryStartTime = nil end
			end
		end
	else
		if ply.RecoveryTime then
			ply.RecoveryTime = nil
			if CLIENT then ply.RecoveryStartTime = nil end
		end
		if ply.RecoverStillHeldDown then ply.RecoverStillHeldDown = nil end
	end
end]]

if SERVER then
	util.AddNetworkString("drs_recover")
	net.Receive("drs_recover", function(len, ply)
		if recover_setting:GetFloat() < 0 then return end -- Disabled

		-- Technically, this is only validated at the moment of recover request, meaning it can technically be cheated with client scripting to circumvent the delay, but hey
		-- This isn't too serious of a gamemode, so it doesn't really matter. The code built-in will only send the request once the delay has passed
		local car = ply:GetCar()
		if IsValid(car) and car.ResetCar and car:GetVelocity():Length() <= STUCK_VELOCITY_TOLERANCE then
			car:ResetCar()
		end
	end)

else
	-- String table for this
	local hold_string, press_string = string.format(GM:GetLanguageString("hud.recover.hold"), GM:TranslateKeyBind(IN_RELOAD)), string.format(GM:GetLanguageString("hud.recover.press"), GM:TranslateKeyBind(IN_RELOAD))
	hook.Add("drs_LanguageChanged", "drs_RecoverUpdate", function()
		hold_string, press_string = string.format(GAMEMODE:GetLanguageString("hud.recover.hold"), GAMEMODE:TranslateKeyBind(IN_RELOAD)), string.format(GAMEMODE:GetLanguageString("hud.recover.press"), GAMEMODE:TranslateKeyBind(IN_RELOAD))
	end)


	-- Clientside, this is checked along with the HUD
	local hintfadein_time = 3
	local hintfadein_delay = 3
	local font = "drs_font_small"

	local hintfadein = nil
	local holdtime = nil
	local max, ceil, min = math.max, math.ceil, math.min
	hook.Add("HUDPaint", "drs_RecoverHUD", function()
		local delay = recover_setting:GetFloat()
		if delay < 0 then return end -- Disabled

		-- Check if the car is stuck
		local ply = LocalPlayer()
		local car = ply:Alive() and not IsValid(ply:GetObserverTarget()) and ply:GetCar() or nil
		if IsValid(car) then
			if car:GetVelocity():Length() <= STUCK_VELOCITY_TOLERANCE then
				local ct = CurTime()
				local hintcondition = not car:GetWheelsOnGround() or car:GetThrottle() ~= 0
				if hintcondition then
					if not hintfadein then hintfadein = ct + hintfadein_delay end
				elseif hintfadein and hintfadein > ct then hintfadein = nil end -- Remove it if and only if the text hasn't begun to fade in yet

				-- Instantly make it appear if the key was pressed, regardless of hint delay
				if ply:KeyPressed(IN_RELOAD) then
					hintfadein = 0
					holdtime = ct
				end

				if not hintfadein then return end

				-- Fade in the hint text over time if we've been stuck for a while
				local alpha = (max(0, ct-hintfadein)/hintfadein_time)*255
				if alpha > 0 then
					local text = delay > 0 and hold_string or press_string

					surface.SetFont(font)
					local w,h = surface.GetTextSize(text)
					local scrw = ScrW()/2
					local x,y = ceil(scrw - w/2), ScrH() - 400 - h
					surface.SetTextColor(0,0,0,alpha)
					for dx = -3, 3, 3 do
						for dy = -3, 3, 3 do
							surface.SetTextPos(x+dx,y+dy)
							surface.DrawText(text)
						end
					end
					
					surface.SetTextColor(255,255,255,alpha)
					surface.SetTextPos(x,y)
					surface.DrawText(text)

					-- If we pressed the key, continuously check if we're still holding it
					-- If so, progress a bar matching the time delay, and upon finish, network to the server that you wish to be recovered
					if holdtime then
						if not ply:KeyDown(IN_RELOAD) then
							holdtime = nil
							return
						end

						if delay > 0 then
							local frac = min(1, (CurTime()-holdtime)/delay)
							if frac < 1 then
								surface.SetDrawColor(0,0,0,255)
								surface.DrawRect(scrw - 150, y + 30, 300, 30)
								surface.SetDrawColor(255,255,255,255)
								surface.DrawRect(scrw - 145, y + 35, frac*290, 20)
								return
							end
						end

						-- Ask the server to recover us!
						net.Start("drs_recover")
						net.SendToServer()
						holdtime = nil
						hintfadein = nil
					end
				end
			elseif hintfadein then
				hintfadein = nil
				holdtime = nil
			end
		end
	end)
end