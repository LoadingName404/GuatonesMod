include("cl_language.lua")
include("cl_fonts.lua")

include("shared.lua")
include("player.lua")
include("vehicles.lua")
include("driving.lua")
include("cl_hud.lua")
include("cl_scoreboard.lua")
include("pingsystem.lua")
include("oxygen.lua")

--[[-------------------------------------------------------------------------
-- Network Round State Syncing
---------------------------------------------------------------------------]]
net.Receive("drs_roundstate", function()
	GAMEMODE.RoundState = net.ReadUInt(2)
	if GAMEMODE.RoundState ~= ROUND_WAITING then
		GAMEMODE.RoundStateTime = net.ReadFloat()
	end
	hook.Run("drs_RoundStateChanged", GAMEMODE.RoundState)
end)

-- Request a full round sync upon loading in
hook.Add("InitPostEntity", "drs_InitSync", function()
	net.Start("drs_roundstate")
	net.SendToServer()
end)

-- Receive hook calls to drivers being caught
net.Receive("drs_caught", function()
	local driver = net.ReadEntity()
	local seeker = net.ReadEntity()
	hook.Run("drs_OnDriverCaught", driver, seeker)
end)

-- And the same for last standing
net.Receive("drs_laststanding", function()
	local driver = net.ReadEntity()
	hook.Run("drs_LastDriverStanding", driver)
end)

net.Receive("drs_win", function()
	local reason = net.ReadUInt(2)
	hook.Run("drs_OnRoundEnded", reason)
end)

--[[-------------------------------------------------------------------------
-- Smooth Speed for an entity
---------------------------------------------------------------------------]]
local ENTITY = FindMetaTable("Entity")
function ENTITY:GetSmoothedVelocity()
	if self.drs_SmoothVelTime == CurTime() then return self.drs_LastSmoothedVel end

	local vel = self:GetVelocity()
	if not self.drs_LastSmoothedVel then
		self.drs_LastSmoothedVel = vel
		return vel
	end

	local last_vel = self.drs_LastSmoothedVel
	local diff = (vel + last_vel)/2 - last_vel
	self.drs_LastSmoothedVel = last_vel + diff/10
	self.drs_SmoothVelTime = CurTime()
	return self.drs_LastSmoothedVel
end

--[[-------------------------------------------------------------------------
-- Camera View
---------------------------------------------------------------------------]]

function GM:CalcView(ply, origin, angles, fov, znear, zfar)
	local spec = ply:GetObserverTarget()
	if IsValid(spec) then ply = spec end

	-- Use the car's CalcView function, if it has one
	if ply:Alive() then
		local car = ply:GetCar()
		if IsValid(car) and car.CalcView then
			local carview = car:CalcView(ply, origin, angles, fov, znear, zfar)
			if carview then return carview end
		end
	end

	local view = {
		origin = origin,
		angles = angles,
		fov = fov,
		znear = znear,
		zfar = zfar,
		drawviewer = false
	}

	local seat = ply:GetVehicle()
	if IsValid(seat) then return hook.Run("CalcVehicleView", seat, ply, view) end

	-- We don't need weapon or drive system code here
	return view
end

local vec_up = Vector(0,0,1)
function GM:InputMouseApply(cmd, x, y, ang)
	local ply = LocalPlayer()
	local spec = ply:GetObserverTarget()
	if IsValid(spec) then ply = spec end

	local veh = ply:GetVehicle()
	if IsValid(veh) and veh:GetThirdPersonMode() then
		--if x~= 0 then print(x, cmd:GetMouseX()) end
		--local dot_up = veh:GetUp():Dot(vec_up)
		--y = y*dot_up
		--x = x*dot_up

		--cmd:SetMouseY(y)
		--ang.p = ang.p + y/50
		--ang.y = ang.y + 
		--cmd:SetViewAngles(ang)
		--return true
	end
end

-- Motion blur for driving fast (This can be disabled by disabling Motion Blur in the game's own graphics settings)
function GM:GetMotionBlurValues(x, y, fwd, spin)
	local ply = LocalPlayer()
	local spec = ply:GetObserverTarget()
	if IsValid(spec) then ply = spec end

	-- If the player is in a car, use the car's velocity to determine a forward motion blur
	if ply:Alive() and ply:InVehicle() then
		local car = ply:GetCar()
		if IsValid(car) then
			local vel = car:GetVelocity():Length()
			return x, y, math.max(0, (vel-1200)/7000), spin
		end
	end
	return x, y, fwd, spin
end


--[[-------------------------------------------------------------------------
-- Player Names above heads or cars
---------------------------------------------------------------------------]]

local col_text = Color(255,255,255)
local col_outline = Color(0,0,0)
local vec_rot_ang = Angle(-25,0,0)
local vec_car_add, vec_ply_add = Vector(0,0,50), Vector(0,0,80)

function GM:PostDrawTranslucentRenderables(drawingDepth, drawingSkybox)
	local ply = LocalPlayer()
	local spec = ply:GetObserverTarget()
	if IsValid(spec) then ply = spec end

	local eyepos, eyevec = EyePos(), (EyeVector():Angle() + vec_rot_ang):Forward()
	for k,v in pairs(player.GetAll()) do
		if v ~= ply then
			local vpos = IsValid(v:GetCar()) and v:GetCar():GetPos() + vec_car_add or v:GetPos() + vec_ply_add
			local delta = vpos - eyepos
			local dist = delta:Length()
			if dist <= 5000 and eyevec:Dot(delta:GetNormalized()) >= 0.95 then
				vpos.z = vpos.z + dist/300
				cam.Start3D2D(vpos, Angle(0, delta:Angle().y-90, 90), 0.2 + dist/7000)
					if IsValid(v.drs_PlayerAvatar) then
						local avatar = v.drs_PlayerAvatar
						local nick = v:Nick()
						if nick ~= avatar.LastNick then
							surface.SetFont("drs_font_medium_italic")
							local tx, ty = surface.GetTextSize(nick)
							local ax, ay = avatar:GetSize()
							local aposx = -(tx + ax + 10)/2
							avatar:SetPos(aposx, -ay/2)
							avatar.LastNick = nick
							avatar.TextOffset = aposx + ax + 10
						end

						avatar:PaintManual(true)
						draw.SimpleTextOutlined(nick, "drs_font_medium_italic", avatar.TextOffset, 0, col_text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, 5, col_outline)
					else
						draw.SimpleTextOutlined(v:Nick(), "drs_font_medium_italic", 0, 0, col_text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 5, col_outline)
					end
				cam.End3D2D()
			end
		end
	end
end

-- Create the VGUI Elements for the name above head
hook.Add("OnEntityCreated", "drs_PlayerAvatars", function(ent)
	if ent:IsPlayer() and ent ~= LocalPlayer() then
		if IsValid(ent.drs_PlayerAvatar) then ent.drs_PlayerAvatar:Remove() end

		-- Option 1: Player profile pictures
		local pnl = vgui.Create("AvatarImage")
		pnl:SetPlayer(ent, 64)

		-- Option 2: Player model spawnicon
		--local pnl = vgui.Create("SpawnIcon")
		--pnl:SetModel(ent:GetModel())
		--pnl:SetSkin(ent:GetSkin())

		pnl:SetSize(64, 64)
		pnl:SetPaintedManually(true)
		ent.drs_PlayerAvatar = pnl
	end
end)

-- Remove the player's panel again
hook.Add("EntityRemoved", "drs_PlayerAvatars", function(ent, fullupdate)
	if fullupdate then return end
	if ent:IsPlayer() and IsValid(ent.drs_PlayerAvatar) then
		ent.drs_PlayerAvatar:Remove()
	end
end)

-- Optional hook to update SpawnIcon-based models at the start of each round, if that version is used
-- Enable this code if you change to Option 2 above
--[[hook.Add("drs_RoundStateChanged", "drs_PlayerAvatars", function(state)
	if state == ROUND_HEADSTART then
		for k,v in pairs(player.GetAll()) do
			if IsValid(v.drs_PlayerAvatar) then
				local mdl = v:GetModel()
				local skn = v:GetSkin()
				if v.drs_PlayerAvatar:GetModelName() ~= mdl then v.drs_PlayerAvatar:SetModel(mdl) end
				if v.drs_PlayerAvatar:GetSkin() ~= skn then v.drs_PlayerAvatar:SetModel(skn) end
			end
		end
	end
end)]]