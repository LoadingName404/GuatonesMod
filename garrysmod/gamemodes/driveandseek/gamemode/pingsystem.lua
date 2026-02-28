local PLAYER = FindMetaTable("Player")

local ping_setting = GetConVar("drs_ping_cooldown")
local ping_distance_setting = GetConVar("drs_ping_close_distance")

if SERVER then
	util.AddNetworkString("drs_ping")
	
	function PLAYER:PingNearestOpponent()
		if self.NextPingTime and self.NextPingTime > CurTime() then return false end
		local cooldown = ping_setting:GetFloat()
		if cooldown <= 0 then return false end
		local t = self:Team()
		if t ~= TEAM_DRIVERS and t ~= TEAM_SEEKERS then return false end

		local nearest_driver = nil
		local nearest_dist = math.huge
		local pos = self:GetPos()
		for k,v in pairs(team.GetPlayers(t == TEAM_DRIVERS and TEAM_SEEKERS or TEAM_DRIVERS)) do
			local vpos = v:GetPos()
			local dist = (vpos - pos):Length()
			if dist < nearest_dist then
				nearest_dist = dist
				nearest_driver = v
			end
		end

		if not IsValid(nearest_driver) then return false end

		net.Start("drs_ping")
			net.WriteVector(nearest_driver:GetPos())
		net.Send(self)

		self.NextPingTime = CurTime() + cooldown

		return true
	end
else
	local min, Clamp = math.min, math.Clamp

	local pings = {}
	local ping_render_arrows = 2 -- It is actually 3, this is 0-indexed
	local ping_render_angles = Angle(0,90,0)
	local team_cols = {[TEAM_DRIVERS] = GM.TeamColorsPrimary[TEAM_SEEKERS], [TEAM_SEEKERS] = GM.TeamColorsPrimary[TEAM_DRIVERS], [TEAM_CONNECTING] = GM.TeamColorsPrimary[TEAM_CONNECTING]}
	local ping_sound = "driveandseek/sonar_ping.wav"

	local ping_material = Material("driveandseek/ping_direction_arrow.png")
	local ping_render_radius = 100
	local ping_render_radius_expand = 100

	local ping_material_close = Material("particle/particle_ring_sharp")
	local ping_render_radius_close = 125
	local ping_render_radius_expand_close = 150
	
	local num_pings = 0
	local function render_pings()
		local CT = CurTime()
		local ply = LocalPlayer()
		local spec = ply:GetObserverTarget()
		if IsValid(spec) then ply = spec end

		local renderpos = IsValid(ply:GetCar()) and ply:GetCar():GetPos() or ply:GetPos()
		local col = team_cols[ply:Team()] or team_cols[TEAM_CONNECTING]
		local closedist = ping_distance_setting:GetInt()

		cam.Start3D2D(renderpos, ping_render_angles, 1)
			for k,v in pairs(pings) do
				local ping = v[i]
				local dir = v[1] - renderpos
				local dist = dir:Length()
				local dist_scale = dist/10000

				local duration = 0.5 + dist_scale
				local delay = 0.1 + dist_scale*0.66
				
				local elapsed = CT - v[2]
				if elapsed <= (ping_render_arrows*delay) + duration then

					-- Determine the fade between close and far pings
					local alpha_far, alpha_close
					if closedist < 0 then
						alpha_far = 0
						alpha_close = 1
					elseif closedist == 0 then
						alpha_far = 1
						alpha_close = 0
					else
						local faderange = min(closedist/5, 1000)
						alpha_far = min((dist - closedist + faderange)/faderange, 1)
						alpha_close = 1-alpha_far
					end

					-- Render close ping rings if our alpha of that material is above 0
					if alpha_close > 0 then
						surface.SetMaterial(ping_material_close)
						for j = 0, ping_render_arrows do
							local pct = (elapsed-delay*j)/duration
							if pct > 0 then
								local size = ping_render_radius_close + ping_render_radius_expand_close*pct
								surface.SetDrawColor(col.r,col.g,col.b,255*(1-pct)*alpha_close)
								surface.DrawTexturedRectRotated(0, 0, size, size, 0)
							end
						end
					end

					-- Render the far ping arrows if we are far enough away to have an alpha for this above 0
					if alpha_far > 0 then
						dir.z = 0
						dir:Normalize()

						surface.SetMaterial(ping_material)
						for j = 0, ping_render_arrows do
							local pct = (elapsed-delay*j)/duration
							if pct > 0 then
								surface.SetDrawColor(col.r,col.g,col.b,255*(1-pct)*alpha_far)
								surface.DrawTexturedRectRotated(dir.y*(ping_render_radius + ping_render_radius_expand*pct), dir.x*(ping_render_radius + ping_render_radius_expand*pct), 100, 50, 180 + math.deg(math.atan2(dir.y, dir.x)))
							end
						end
					end
				else
					pings[k] = nil
					num_pings = num_pings - 1
				end
			end
		cam.End3D2D()

		if num_pings == 0 then
			hook.Remove("PostDrawTranslucentRenderables", "drs_PingRender")
			ping_render_active = false
			pings = {}
		end
	end

	local has_hook = true
	net.Receive("drs_ping", function()
		local pos = net.ReadVector()
		table.insert(pings, {pos, CurTime()})
		LocalPlayer():EmitSound(ping_sound, 100, 150 - min((pos - EyePos()):Length()/50, 100))
		if num_pings == 0 then
			hook.Add("PostDrawTranslucentRenderables", "drs_PingRender", render_pings)
		end
		num_pings = num_pings + 1

		-- Receiving a ping should remove the hint for the rest of this session
		if has_hook then
			hook.Remove("HUDPaint", "drs_HintPingAbility")
			has_hook = nil
		end
	end)

	-- A little hint text that would allow us to hint the player that they can ping
	local hint_text = string.format(GM:GetLanguageString("hud.ping"), GM:TranslateKeyBind(IN_ATTACK2))
	hook.Add("drs_LanguageChanged", "drs_PingHUDUpdate", function() hint_text = string.format(GAMEMODE:GetLanguageString("hud.ping"), GAMEMODE:TranslateKeyBind(IN_ATTACK2)) end)

	local hinttime = nil
	local font = "drs_font_small"
	local ceil = math.ceil
	hook.Add("HUDPaint", "drs_HintPingAbility", function()
		if ping_setting:GetFloat() > 0 then
			local CT = CurTime()
			if not hinttime and GAMEMODE.RoundState == ROUND_ONGOING then
				hinttime = CT + 30
			end

			if hinttime and hinttime < CT then
				local alpha = ((CT-hinttime)/3)*255

				surface.SetFont(font)
				local w,h = surface.GetTextSize(hint_text)
				local scrw = ScrW()/2
				local x,y = ceil(scrw - w/2), ScrH() - 430 - h
				surface.SetTextColor(0,0,0,alpha)
				for dx = -3, 3, 3 do
					for dy = -3, 3, 3 do
						surface.SetTextPos(x+dx,y+dy)
						surface.DrawText(hint_text)
					end
				end
				
				surface.SetTextColor(255,255,255,alpha)
				surface.SetTextPos(x,y)
				surface.DrawText(hint_text)
			end
		end
	end)
end

