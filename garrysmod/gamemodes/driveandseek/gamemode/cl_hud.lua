--[[-------------------------------------------------------------------------
-- Caching
---------------------------------------------------------------------------]]

local surface, draw = surface, draw
local sqrt, max, round, abs, min = math.sqrt, math.max, math.Round, math.abs, math.min
local sin, cos = math.sin, math.cos
local ceil = math.ceil
local FormattedTime = string.FormattedTime
local Lerp = Lerp

local col_bg = Color(0,0,0,200)
local no_team_col = Color(100,100,100)
local col_seeker, col_driver = team.GetColor(TEAM_SEEKERS), team.GetColor(TEAM_DRIVERS)
local white = color_white
local black = color_black

local kmh_ratio = 12069/176000 -- From the Valve wiki

--[[-------------------------------------------------------------------------
-- Color Creation
---------------------------------------------------------------------------]]
local team_cols = {
	[TEAM_CONNECTING] = no_team_col,
	[TEAM_SEEKERS] = col_seeker,
	[TEAM_DRIVERS] = col_driver,
}

local team_cols_dimmer = {}
for k,v in pairs(team_cols) do
	local x,y,z = ColorToHSL(v)
	team_cols_dimmer[k] = HSLToColor(x, y*(2/3), z-0.1)
end

GM.TeamColorsPrimary = team_cols
GM.TeamColorsSecondary = team_cols_dimmer


--[[-------------------------------------------------------------------------
-- Language Tables
---------------------------------------------------------------------------]]

local round_states, reason_texts, team_texts
local noreasontext, noteamtext
local releasetext, lastdrivertext, respawntext, kmh_text
local recover_hold, recover_press

local function update_lang_tables()
	local mode = GAMEMODE or GM
	round_states = {
		[ROUND_WAITING] = string.format("// %s //", mode:GetLanguageString("state.waiting")),
		[ROUND_HEADSTART] = string.format("%s  //  ", mode:GetLanguageString("state.headstart")).."%02i:%02i",
		[ROUND_ONGOING] = string.format("%s  //  ", mode:GetLanguageString("state.ongoing")).."%02i:%02i",
		[ROUND_POSTROUND] = string.format("%s  //  ", mode:GetLanguageString("state.postround")).."%02i:%02i",
	}

	reason_texts = {
		[WIN_TIMESUP] = mode:GetLanguageString("winreason.time"),
		[WIN_SEEKERSABANDON] = mode:GetLanguageString("winreason.seekersleft"),
		[WIN_DRIVERSCAUGHT] = mode:GetLanguageString("winreason.driverscaught"),
		[WIN_DRIVERSABANDON] = mode:GetLanguageString("winreason.driversleft"),
	}
	noreasontext = mode:GetLanguageString("winreason.none")

	team_texts = {
		[TEAM_DRIVERS] = string.format("//  %s  //", mode:GetLanguageString("winteam.drivers")),
		[TEAM_SEEKERS] = string.format("//  %s  //", mode:GetLanguageString("winteam.seekers")),
	}
	noteamtext = string.format("//  %s  //", mode:GetLanguageString("winteam.none"))

	releasetext = string.format("// %s //", mode:GetLanguageString("hud.headstartrelease"))
	lastdrivertext = string.format("// %s //", mode:GetLanguageString("alert.lastdriver"))
	respawntext = string.format(mode:GetLanguageString("hud.respawn"), mode:TranslateKeyBind(IN_JUMP))
	kmh_text = mode:GetLanguageString("hud.kmh")

	recover_hold = string.format(mode:GetLanguageString("hud.recover.hold"), mode:TranslateKeyBind(IN_RELOAD))
	recover_press = string.format(mode:GetLanguageString("hud.recover.press"), mode:TranslateKeyBind(IN_RELOAD))
end

update_lang_tables() -- Initialize them with the initial language
hook.Add("drs_LanguageChanged", "drs_HUDUpdate", update_lang_tables) -- Change them whenever the language is updated

--[[-------------------------------------------------------------------------
-- Banner System
---------------------------------------------------------------------------]]
local font_large, font_medium, font_small = "drs_font_large", "drs_font_medium_italic", "drs_font_small"

-- Banner Overlay
local banner = nil
function GM:CreateHUDBanner(identifier, data)
	if banner and banner.End then banner.End(identifier, data) end
	banner = data
end

-- Last Driver Standing
local lastdriver_sound = "ambient/alarms/alarm_citizen_loop1.wav"
local lastdriver_sound_driver = "driveandseek/mvm_warning.wav"
if IsValid(LocalPlayer()) then lastdriver_sound = CreateSound(LocalPlayer(), lastdriver_sound) end
hook.Add("InitPostEntity", "drs_InitializeLastDriverSound", function() lastdriver_sound = CreateSound(LocalPlayer(), lastdriver_sound) end)

hook.Add("drs_LastDriverStanding", "drs_LastDriverStandingBanner", function(last)
	GAMEMODE:CreateHUDBanner("drs_LastDriverStanding", {
		Height = 100,
		Duration = 5,
		Begin = function(ply)
			lastdriver_sound:PlayEx(1,100)
			if last == ply then
				local time = CurTime()
				hook.Add("RenderScreenspaceEffects", "drs_LastDriverStandingEffect", function()
					local elapsed = CurTime() - time
					local refract = elapsed < 0.2 and max(0, elapsed/0.2)+0.1 or cos((elapsed-0.2)/2)
					DrawMaterialOverlay("driveandseek/boost_overlay_edgeblur", -0.3*refract)
					if refract <= 0 then hook.Remove("RenderScreenspaceEffects", "drs_LastDriverStandingEffect") return end
				end)
				surface.PlaySound(lastdriver_sound_driver)
			end
		end,
		Paint = function(x,y,w,h,w2, ply, hud_col)
			local pulse = 0.5 + sin(CurTime()*5)*0.5
			surface.SetDrawColor(hud_col.r + pulse*50, hud_col.g + pulse*50, hud_col.b + pulse*50, 100)
			surface.DrawRect(x, y, w, h)

			draw.SimpleTextOutlined(lastdrivertext, font_small, w2, y+10, white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 3, black)
			draw.SimpleTextOutlined(last:Nick(), font_medium, w2, y+35, white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 3, black)
		end,
		End = function(identifier, replacement)
			if identifier != "drs_LastDriverStanding" then lastdriver_sound:FadeOut(1) end
		end
	})
end)

-- Victory Banners
hook.Add("drs_OnRoundEnded", "drs_WinBanner", function(reason)
	local win_team = reason < 2 and TEAM_DRIVERS or reason < 4 and TEAM_SEEKERS
	local win_text = team_texts[win_team] or noteamtext
	local reason_text = reason_texts[reason] or noreasontext
	local win_color = team_cols[win_team] or no_team_col

	GAMEMODE:CreateHUDBanner("drs_WinBanner", {
		Height = 110,
		Condition = function() return GAMEMODE.RoundState ~= ROUND_POSTROUND end,
		--Duration = 5,
		Paint = function(x,y,w,h,w2, ply, hud_col)
			surface.SetDrawColor(win_color.r, win_color.g, win_color.b, 100)
			surface.DrawRect(x, y, w, h)

			draw.SimpleTextOutlined(win_text, "drs_font_medium", w2, y+15, white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 3, black)
			draw.SimpleTextOutlined(reason_text, "drs_font_small_italic", w2, y+60, white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 3, black)
		end
	})
end)

-- Draw the banners
local function HUD_Banners(CT, w, w2, ply, hud_col)
	if banner then
		if not banner.Time then
			banner.Time = CT
			if banner.Begin then banner.Begin(ply) end
		end

		local pct
		if (banner.Condition and banner.Condition(banner.Time)) or (banner.Duration and (CT - banner.Time) >= banner.Duration) then
			if not banner.EndTime then
				banner.EndTime = CT
				if banner.End then banner.End(ply) end
			end
			pct = 1-(CT-banner.EndTime)/0.2
			if pct <= 0 then banner = nil return end
		else
			pct = min(1, (CT-banner.Time)/0.2)
		end

		local x = w2-w2*pct
		local width = pct*w
		local y = 350
		surface.SetDrawColor(0,0,0,150)
		surface.DrawRect(x, y-10, width, banner.Height+20)
		banner.Paint(x, y, width, banner.Height, w2, ply, hud_col)
	end
end

--[[-------------------------------------------------------------------------
-- Draw main speed + boost HUD
---------------------------------------------------------------------------]]
local function HUD_MainHud(gm, CT, h, pteam, car, vel, hud_col)
	local vel_x, vel_y, boost
	if vel then
		vel_x = vel:Dot(car:GetForward())
		vel_y = vel:Dot(car:GetRight())
		boost = car:GetBoostLeft()
	else
		vel_x, vel_y, boost = 0, 0, 0
	end

	-- Velocity offset to make the HUD dynamic
	local offset_y = round(vel_x/30)
	local offset_x = offset_y - round(vel_y/7)

	-- Draw the main block foreground
	local hud_col_dimmer = team_cols_dimmer[pteam] or no_team_col

	draw.RoundedBox(15, 50 - offset_x, h-220+offset_y, 300, 170, col_bg)
	draw.RoundedBox(10, 60 - offset_x, h-210+offset_y, 280, 150, hud_col_dimmer)

	local kmh = round(abs(vel_x)*kmh_ratio)
	draw.SimpleTextOutlined(kmh, font_large, 220 - offset_x, h-140 + offset_y, white, TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM, 5, black)
	draw.SimpleTextOutlined(kmh_text, font_medium, 230 - offset_x, h-155 + offset_y, white, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM, 3, black)

	local round_text
	draw.SimpleTextOutlined(FormattedTime((gm.RoundStateTime or CT) - CT, round_states[gm.RoundState]), font_small, 75 - offset_x, h-125 + offset_y, white, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM, 3, black)

	-- Draw the boost meter
	surface.SetDrawColor(0,0,0,250)
	draw.NoTexture()

	local y1, y2 = h-120 + offset_y, h-70 + offset_y
	local x1 = 70 - offset_x
	surface.DrawPoly({
		{x = x1, y = y1},
		{x = 770 - offset_x, y = y1},
		{x = 720 - offset_x, y = y2},
		{x = x1, y = y2}
	})

	-- Actual boost meter
	surface.SetDrawColor(hud_col)

	local y1, y2 = h-115 + offset_y, h-75 + offset_y
	local x1 = 75 - offset_x
	surface.DrawPoly({
		{x = x1, y = y1},
		{x = 60 - offset_x + 700*boost, y = y1},
		{x = max(20 + 700*boost, 75) - offset_x, y = y2},
		{x = x1, y = y2}
	})
end

--[[-------------------------------------------------------------------------
-- Drawing hints and popups
---------------------------------------------------------------------------]]

local function HUD_HeadstartReleaseHint(gm, CT, w2)
	draw.SimpleTextOutlined(releasetext, font_small, w2, 360, white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 3, black)
	draw.SimpleTextOutlined(FormattedTime(max(0, gm.RoundStateTime - CT), "%02i:%02i"), font_small, w2, 385, white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 3, black)
end

local respawnfadetexttime = nil
local function HUD_RespawnHint(CT, w2, h, ply)
	-- Draw the death respawn prompt if we're dead
	if not ply:Alive() then
		if not respawnfadetexttime then respawnfadetexttime = CT + 4 end
		local alpha = min(255, (CT - respawnfadetexttime)/2*255)

		surface.SetFont(font_small)
		local tw,th = surface.GetTextSize(respawntext)
		local x,y = ceil(w2 - tw/2), h - 370 - th
		surface.SetTextColor(0,0,0,alpha)
		for dx = -3, 3, 3 do
			for dy = -3, 3, 3 do
				surface.SetTextPos(x+dx,y+dy)
				surface.DrawText(respawntext)
			end
		end
		
		surface.SetTextColor(255,255,255,alpha)
		surface.SetTextPos(x,y)
		surface.DrawText(respawntext)
	elseif respawnfadetexttime then
		respawnfadetexttime = nil
	end
end

--[[-------------------------------------------------------------------------
-- Recovery Meter
---------------------------------------------------------------------------]]
--[[local recover_setting = GetConVar("drs_recover_delay")
local STUCK_VELOCITY_TOLERANCE = 50 -- Make sure this matches the value in driving.lua for the hint to show up at the correct time

local recover_hintfadein_time = 3
local recover_hintfadein_delay = 3

local recover_hintfadein = nil
local function HUD_Recovery(CT, ply, car, vel)
	if ply.RecoverStillHeldDown then
		if recover_hintfadein then recover_hintfadein = nil end
		return
	end

	local alpha
	if not ply.RecoveryTime then
		if vel:Length() <= STUCK_VELOCITY_TOLERANCE then
			local hintcondition = not car:GetWheelsOnGround() or car:GetThrottle() ~= 0
			if hintcondition then
				if not recover_hintfadein then recover_hintfadein = CT + recover_hintfadein_delay end
			elseif recover_hintfadein and recover_hintfadein > CT then recover_hintfadein = nil end -- Remove it if and only if the text hasn't begun to fade in yet
		elseif recover_hintfadein then
			recover_hintfadein = nil
		end

		if not recover_hintfadein then return end
		alpha = (max(0, CT-recover_hintfadein)/recover_hintfadein_time)*255
	else
		recover_hintfadein = 0
		alpha = 255
	end

	if alpha > 0 then
		local delay = recover_setting:GetFloat()
		if delay < 0 then return end
		local text = delay > 0 and recover_hold or recover_press

		surface.SetFont(font_small)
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
		if ply.RecoveryStartTime then
			if delay > 0 then
				local frac = min(1, (CurTime()-ply.RecoveryStartTime)/delay)
				surface.SetDrawColor(0,0,0,255)
				surface.DrawRect(scrw - 150, y + 30, 300, 30)
				surface.SetDrawColor(255,255,255,255)
				surface.DrawRect(scrw - 145, y + 35, frac*290, 20)
			end
		end
	end
end]]

--[[-------------------------------------------------------------------------
-- Oxygen bar
---------------------------------------------------------------------------]]
local function HUD_Oxygen(CT, w2, h, ply)
	if ply.UnderwaterDeathTime and ply.UnderwaterDeathTime > 0 then
		local frac = 1-(CT-ply.UnderwaterStartTime)/ply.UnderwaterDeathTime
		surface.SetDrawColor(0,0,0,250)
		surface.DrawRect(w2 - 250, h - 355, 500, 15)
		surface.SetDrawColor(255,255,255,255)
		surface.DrawRect(w2 - 245, h - 350, frac*490, 5)
	end
end

--[[-------------------------------------------------------------------------
-- Main HUDPaint Hook
---------------------------------------------------------------------------]]

function GM:HUDPaint()
	local CT = CurTime()
	local lp = LocalPlayer()
	local ply = lp:GetObserverTarget()
	if not IsValid(ply) then ply = lp end

	local h = ScrH()
	local w = ScrW()
	local w2 = w/2

	local pteam = ply:Team()
	local car = ply:GetCar()
	local vel = IsValid(car) and car:GetSmoothedVelocity()
	local hud_col = team_cols[pteam] or no_team_col

	-- Draw the HUD elements!
	HUD_MainHud(self, CT, h, pteam, car, vel, hud_col)						-- Draw the main speedometer + boost meter HUD
	HUD_Banners(CT, w, w2, ply, hud_col)									-- Draw the Banner alert if it exists
	if pteam == TEAM_SEEKERS and self.RoundState == ROUND_HEADSTART then
		HUD_HeadstartReleaseHint(self, CT, w2)								-- Draw the HEADSTART timer at the top for seekers
	end
	HUD_RespawnHint(CT, w2, h, ply)											-- Handle the Respawn hint (this also handles its own conditions and timer)
	HUD_Oxygen(CT, w2, h, ply)
	--if lp == ply then
		--HUD_Recovery(CT, lp, car, vel)									-- Handle Recovery, but only if the current player is the spectated one
	--end
end

--[[-------------------------------------------------------------------------
-- Block default HUDs
---------------------------------------------------------------------------]]
local blocked = {
	["CHudHealth"] = true,
	["CHudBattery"] = true
}
function GM:HUDShouldDraw(name)
	if blocked[name] then return false end
	return true
end