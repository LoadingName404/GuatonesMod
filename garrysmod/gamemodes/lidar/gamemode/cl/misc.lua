hook.Add("SpawnMenuEnabled", "LIDAR_blockmenu", function()
	return false
end)

hook.Add("ContextMenuEnabled", "LIDAR_blockmenu", function()
	return false
end)

local heavy = Material("heavy.png")
local nextping = 0
local PLAYER_LINE_FAKE = {
	Init = function( self )

		self.AvatarButton = self:Add( "DButton" )
		self.AvatarButton:Dock( LEFT )
		self.AvatarButton:SetSize( 32, 32 )
		self.AvatarButton.DoClick = function() end

		self.Avatar = self.AvatarButton:Add( "DImage" )
		self.Avatar:SetSize( 32, 32 )

		self.Name = self:Add( "DLabel" )
		self.Name:Dock( FILL )
		self.Name:SetFont( "ScoreboardDefault" )
		self.Name:SetTextColor( Color( 93, 93, 93 ) )
		self.Name:DockMargin( 8, 0, 0, 0 )

		self.Mute = self:Add( "DImageButton" )
		self.Mute:SetSize( 32, 32 )
		self.Mute:Dock( RIGHT )

		self.Ping = self:Add( "DLabel" )
		self.Ping:Dock( RIGHT )
		self.Ping:SetWidth( 50 )
		self.Ping:SetFont( "ScoreboardDefault" )
		self.Ping:SetTextColor( Color( 93, 93, 93 ) )
		self.Ping:SetContentAlignment( 5 )

		self.Deaths = self:Add( "DLabel" )
		self.Deaths:Dock( RIGHT )
		self.Deaths:SetWidth( 50 )
		self.Deaths:SetFont( "ScoreboardDefault" )
		self.Deaths:SetTextColor( Color( 93, 93, 93 ) )
		self.Deaths:SetContentAlignment( 5 )

		self.Kills = self:Add( "DLabel" )
		self.Kills:Dock( RIGHT )
		self.Kills:SetWidth( 50 )
		self.Kills:SetFont( "ScoreboardDefault" )
		self.Kills:SetTextColor( Color( 93, 93, 93 ) )
		self.Kills:SetContentAlignment( 5 )

		self:Dock( TOP )
		self:DockPadding( 3, 3, 3, 3 )
		self:SetHeight( 32 + 3 * 2 )
		self:DockMargin( 2, 0, 2, 2 )
		
		self.NumPing = 183
		self.NumDeaths = 0
		self.NumKills = 0
		self.PName = ""
		self.Ping:SetText( self.NumPing )
		self.Deaths:SetText( self.NumDeaths )
		self.Kills:SetText( self.NumKills )
		self.Name:SetText( self.PName )
		self.Mute:SetImage( "icon32/unmuted.png" )
		self.Avatar:SetImage("1x1.png")
		self:SetZPos( 1 )
	end,

	Setup = function( self )

		self:Think( self )

	end,

	Think = function( self )
		if CurTime() > nextping then
			self.NumPing = 180+math.random(-20,20)
			self.Ping:SetText( self.NumPing )
			nextping = CurTime() +math.random(1, 5)
		end
	end,

	Paint = function( self, w, h )
		draw.RoundedBox( 4, 0, 0, w, h, Color( 230, 230, 230, 255 ) )
	end
}

PLAYER_LINE_FAKE = vgui.RegisterTable( PLAYER_LINE_FAKE, "DPanel" )

hook.Add("InitPostEntity", "LIDAR_scoreboardmod", function()
	if oldScoreboardShow then return end
	oldScoreboardShow = GAMEMODE.ScoreboardShow
	GAMEMODE.ScoreboardShow = function()
		oldScoreboardShow()
		FakePly = FakePly
		ScoreboardModded = ScoreboardModded
		if !ScoreboardModded then
			local old = g_Scoreboard.Think
			g_Scoreboard.Think = function(self, w, h)
				old(self, w, h)
				if !FakePly then
					FakePly = vgui.CreateFromTable( PLAYER_LINE_FAKE )
					FakePly:Setup()
					g_Scoreboard.Scores:AddItem(FakePly)
				end
			end
			ScoreboardModded = true
		end
	end
end)

hook.Add("ScoreboardShow", "LIDAR_scoreboardblock", function()
	if dreamcatcher then
		return true
	end
end)

hook.Add("HUDShouldDraw", "LIDAR_hudblock", function(name)
	if name != "CHudChat" then
		return false
	end
end)