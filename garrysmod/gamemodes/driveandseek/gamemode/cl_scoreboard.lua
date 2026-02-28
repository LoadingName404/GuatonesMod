local team_cols = {}
for k,v in pairs(GM.TeamColorsPrimary) do
	local x,y,z = ColorToHSL(v)
	team_cols[k] = HSLToColor(x, y, 0.7)
end
local col_bg = Color(0,0,0,200)
local col_respawnbutton = Color(200,230,230)
local col_respawnbutton_hover = Color(250,250,250)
local col_respawnbutton_disabled = Color(150,150,150)

surface.CreateFont("drs_scoreboard_header", {
	font = "NouvelR",
	extended = false,
	size = 72,
	weight = 800,
	blursize = 0,
	scanlines = 0,
	antialias = true,
	underline = false,
	italic = false,
	strikeout = false,
	symbol = false,
	rotary = false,
	shadow = false,
	additive = false,
	outline = false,
})

surface.CreateFont("drs_font_hint", {
	font = "NouvelR",
	extended = false,
	size = 18,
	weight = 600,
	blursize = 0,
	scanlines = 0,
	antialias = true,
	underline = false,
	italic = true,
	strikeout = false,
	symbol = false,
	rotary = false,
	shadow = false,
	additive = false,
	outline = false,
})


local PLAYER_LINE = {
	Init = function(self)
		self.AvatarButton = self:Add("DButton")
		self.AvatarButton:Dock(LEFT)
		self.AvatarButton:SetSize(32,32)
		self.AvatarButton:DockMargin(0,0,32+3*2,0)
		self.AvatarButton.DoClick = function() self.Player:ShowProfile() end

		self.Avatar = vgui.Create("AvatarImage", self.AvatarButton)
		self.Avatar:SetSize(32,32)
		self.Avatar:SetMouseInputEnabled(false)

		self.Name = self:Add("DLabel")
		self.Name:Dock(FILL)
		self.Name:SetFont("drs_font_small")
		self.Name:SetTextColor(color_black)
		self.Name:SetContentAlignment(5)

		self.Mute = self:Add("DImageButton")
		self.Mute:SetSize(32,32)
		self.Mute:Dock(RIGHT)
		self.Mute.DoClick = function() self.Player:SetMuted(not self.Muted) end
		self.Mute.OnMouseWheel = function(s, delta)
			self.Player:SetVoiceVolumeScale(self.Player:GetVoiceVolumeScale() + delta/100*5)
			s.LastTick = CurTime()
		end
		self.Mute.PaintOver = function(s, w, h)
			if not IsValid(self.Player) then return end
			local a = 255 - math.Clamp(CurTime() - (s.LastTick or 0), 0, 3)*255
			if a <= 0 then return end

			draw.RoundedBox(4, 0, 0, w, h, Color(0, 0, 0, a*0.75))
			draw.SimpleText(math.ceil(self.Player:GetVoiceVolumeScale()*100) .. "%", "drs_font_smaller", w/2, h/2, Color(255,255,255,a), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end

		self.Ping = self:Add("DLabel")
		self.Ping:Dock(RIGHT)
		self.Ping:SetWidth(50)
		self.Ping:SetFont("drs_font_small")
		self.Ping:SetTextColor(color_black)
		self.Ping:SetContentAlignment(5)

		self:SetHeight(42 + 3*2)
		self:Dock(TOP)
		self:DockPadding(8,8,8,8)
		self:DockMargin(2,0,2,2)
	end,

	Setup = function(self, ply)
		self.Player = ply
		self.Avatar:SetPlayer(ply)
		self:Think()
	end,

	Think = function(self)
		if not IsValid(self.Player) then
			self:SetZPos(9999)
			self:Remove()
			return
		end

		if self.PName == nil or self.PName ~= self.Player:Nick() then
			self.PName = self.Player:Nick()
			self.Name:SetText(self.PName)
		end

		if self.PPing == nil or self.PPing ~= self.Player:Ping() then
			self.PPing = self.Player:Ping()
			self.Ping:SetText(self.PPing)
		end

		if self.Team == nil or self.Team ~= self.Player:Team() then
			self.Team = self.Player:Team()
			self.Color = team_cols[self.Team]
			self:SetZPos(self.Team*1000 + self.Player:EntIndex())
		end

		if self.Muted == nil or self.Muted ~= self.Player:IsMuted() then
			self.Muted = self.Player:IsMuted()
			self.Mute:SetImage(self.Muted and "icon32/muted.png" or "icon32/unmuted.png")
		end
	end,

	Paint = function(self, w, h)
		if not IsValid(self.Player) then return end
		draw.RoundedBox(6, 0, 0, w, h, col_bg)
		draw.RoundedBox(4, 5, 5, w-10, h-10, self.Color)
	end,
}
PLAYER_LINE = vgui.RegisterTable(PLAYER_LINE, "DPanel")

local SCOREBOARD = {
	Init = function(self)
		self.Header = self:Add("Panel")
		self.Header:Dock(TOP)
		self.Header:SetHeight(100)

		self.Name = self.Header:Add("DLabel")
		self.Name:SetFont("drs_scoreboard_header")
		self.Name:SetTextColor(color_white)
		self.Name:Dock(TOP)
		self.Name:SetHeight(80)
		self.Name:SetContentAlignment(5)
		self.Name:SetExpensiveShadow(2, Color(0,0,0,200))

		self.Players = self:Add("DScrollPanel")
		self.Players:Dock(TOP)
		self.Players.PerformLayout = function(p)
			p:SetHeight(math.min(p:GetCanvas():ChildCount()*(42+6+2), ScrH() - 500))
		end

		-- Control panel (for respawn button etc) on the Scoreboard
		self.ControlPanel = self:Add("Panel")
		self.ControlPanel:Dock(TOP)
		self.ControlPanel:SetHeight(100)
		self.ControlPanel:DockMargin(0,10,0,0)

		self.RespawnButton = self.ControlPanel:Add("DButton")
		self.RespawnButton:SetSize(200, 40)
		self.RespawnButton:SetPos(350 - 100, 0)
		self.RespawnButton:SetText(GAMEMODE:GetLanguageString("scoreboard.respawn"))
		self.RespawnButton:SetFont("drs_font_smaller")
		self.RespawnButton.Paint = function(b, w, h)
			draw.RoundedBox(6, 0, 0, w, h, col_bg)
			draw.RoundedBox(4, 5, 5, w-10, h-10, b:IsEnabled() and (b.Hovered and col_respawnbutton_hover or col_respawnbutton) or col_respawnbutton_disabled)
		end
		self.RespawnButton.DoClick = function() GAMEMODE:RequestRespawn() end

		self.RespawnText = self.ControlPanel:Add("DLabel")
		self.RespawnText:SetText(string.format("(%s)", GAMEMODE:GetLanguageString("scoreboard.respawn.unavailable")))
		self.RespawnText:SetFont("drs_font_hint")
		self.RespawnText:SetTextColor(Color(255,255,255))
		self.RespawnText:SizeToContents()
		local x,y = self.RespawnText:GetTextSize()
		self.RespawnText:SetPos(350-x/2, 40)
	end,

	PerformLayout = function(self)
		self:SetSize(700, ScrH() - 200)
		self:SetPos(ScrW()/2 - 350, 100)
	end,

	Paint = function(self, w, h)
	end,

	Think = function(self)
		self.Name:SetText(GetHostName())

		for k,v in pairs(player.GetAll()) do
			if not IsValid(v.ScoreboardEntry) then
				v.ScoreboardEntry = vgui.CreateFromTable(PLAYER_LINE)
				v.ScoreboardEntry:Setup(v)
				
				self.Players:AddItem(v.ScoreboardEntry)
			end
		end

		if self.RespawnEnabled == nil or self.RespawnEnabled ~= LocalPlayer():CanRespawn() then
			self.RespawnEnabled = LocalPlayer():CanRespawn()
			self.RespawnButton:SetEnabled(self.RespawnEnabled)
			self.RespawnText:SetVisible(not self.RespawnEnabled)
		end
	end,
}
SCOREBOARD = vgui.RegisterTable(SCOREBOARD, "EditablePanel")

function GM:ScoreboardShow()
	if not IsValid(GAMEMODE.Scoreboard) then
		GAMEMODE.Scoreboard = vgui.CreateFromTable(SCOREBOARD)
	end
	
	GAMEMODE.Scoreboard:Show()
	GAMEMODE.Scoreboard:MakePopup()
	GAMEMODE.Scoreboard:SetKeyboardInputEnabled(false)
end

function GM:ScoreboardHide()
	if IsValid(GAMEMODE.Scoreboard) then
		GAMEMODE.Scoreboard:Hide()
	end
end

-- Update the language
hook.Add("drs_LanguageChanged", "drs_UpdateScoreboard", function()
	if IsValid(GAMEMODE.Scoreboard) then
		GAMEMODE.Scoreboard.RespawnButton:SetText(GAMEMODE:GetLanguageString("scoreboard.respawn"))
		GAMEMODE.Scoreboard.RespawnText:SetText(string.format("(%s)", GAMEMODE:GetLanguageString("scoreboard.respawn.unavailable")))
	end
end)