if not A_AM or not A_AM.ActMod or not A_AM.ActMod.SetChfg then return end
A_AM.ActMod.LuaFon = true
if SERVER then return end

local Actoji = A_AM.ActMod.Actoji
if Actoji and IsValid(Actoji.Underlay) then
	if IsValid(Actoji.Underlay.modelmenu) then Actoji.Underlay.modelmenu:Remove() end
	Actoji.Underlay:Remove()
end


surface.CreateFont("ActMod_close", {
	font = "Roboto Bk",
	extended = false,
	bold = true,
	size = 25,
	weight = 500,
	blursize = 0,
	scanlines = 0,
	antialias = true,
})

surface.CreateFont( "ActMod_a1", {
	font = "Roboto",
	extended = false,
	bold = true,
	size = 25,
	weight = 500,
	blursize = 0,
	scanlines = 0,
	antialias = false
} )

surface.CreateFont( "ActMod_a2", {
	font = "CloseCaption_Bold",
	extended = false,
	bold = true,
	size = 20,
	weight = 500,
	blursize = 0,
	scanlines = 0,
	antialias = true
} )

surface.CreateFont( "ActMod_a3", {
	font = "Roboto",
	extended = false,
	bold = true,
	size = 20,
	weight = 500,
	blursize = 0,
	scanlines = 0,
	antialias = true
} )

surface.CreateFont( "ActMod_a4", {
	font = "CloseCaption_Bold",
	extended = false,
	bold = true,
	size = 12,
	weight = 500,
	blursize = 0,
	scanlines = 0,
	antialias = true
} )
	
surface.CreateFont( "ActMod_a5",{
	font = "",
	extended = false,
	size = 17,
	weight = 500,
	blursize = 0,
	scanlines = 0,
	antialias = false,
	underline = false,
	italic = false,
	strikeout = false,
	symbol = false,
	rotary = false,
	shadow = true,
	additive = false,
	outline = false,
} )
	
surface.CreateFont( "ActMod_a6",{
	font = "",
	extended = false,
	size = 25,
	weight = 500,
	blursize = 0,
	scanlines = 0,
	antialias = false,
	underline = false,
	italic = false,
	strikeout = false,
	symbol = false,
	rotary = false,
	shadow = true,
	additive = false,
	outline = false,
} )

surface.CreateFont( "ActMod_e1", {
	font = "CloseCaption_Bold",
	extended = false,
	bold = true,
	size = 16,
	weight = 500,
	blursize = 0,
	scanlines = 0,
	antialias = true
} )



function A_AM.ActMod.aGetTextSize(atxt,afont,w_h)
	if atxt and afont then
		surface.SetFont( afont )
		local width, height = surface.GetTextSize( atxt )
		if w_h then return {width, height} else return width end
	end
	return 0
end



local PANEL = {}

AccessorFunc( PANEL, "m_HideButtons", "HideButtons" )

function PANEL:Init()
	self.Offset = 0
	self.Scroll = 0
	self.CanvasSize = 1
	self.BarSize = 1
	self.btnUp = vgui.Create( "DButton", self )
	self.btnUp:SetText( "" )
	self.btnUp.DoClick = function( self ) self:GetParent():AddScroll( -1 ) end
	self.btnUp.Paint = function( panel, w, h ) derma.SkinHook( "Paint", "ButtonUp", panel, w, h ) end
	self.btnDown = vgui.Create( "DButton", self )
	self.btnDown:SetText( "" )
	self.btnDown.DoClick = function( self ) self:GetParent():AddScroll( 1 ) end
	self.btnDown.Paint = function( panel, w, h ) derma.SkinHook( "Paint", "ButtonDown", panel, w, h ) end
	self.btnGrip = vgui.Create( "DScrollBarGrip", self )
	self:SetSize( 15, 15 )
	self:SetHideButtons( false )
end

function PANEL:SetEnabled( b )
	if ( !b ) then
		self.Offset = 0
		self:SetScroll( 0 )
		self.HasChanged = true
	end
	self:SetMouseInputEnabled( b )
	self:SetVisible( b )
	if ( self.Enabled != b ) then
		self:GetParent():InvalidateLayout()
		if ( self:GetParent().OnScrollbarAppear ) then
			self:GetParent():OnScrollbarAppear()
		end
	end
	self.Enabled = b
end

function PANEL:Value() return self.Pos end

function PANEL:BarScale()
	if ( self.BarSize == 0 ) then return 1 end
	return self.BarSize / ( self.CanvasSize + self.BarSize )
end

function PANEL:SetUp( _barsize_, _canvassize_ )
	self.BarSize = _barsize_
	self.CanvasSize = math.max( _canvassize_ - _barsize_, 1 )
	self:SetEnabled( _canvassize_ > _barsize_ )
	self:InvalidateLayout()
end

function PANEL:OnMouseWheeled( dlta )
	if ( !self:IsVisible() ) then return false end
	return self:AddScroll( dlta * -2 )
end

local length,ease,amount = 0.5,0.25,30

local function sign( num ) return num > 0 end

local function getBiggerPos( signOld, signNew, old, new )
	if signOld != signNew then return new end
	if signNew then
		return math.max(old, new) else return math.min(old, new)
	end
end

local tScroll = 0
local newerT = 0
function PANEL:AddScroll( dlta )
	self.Old_Pos = nil
	self.Old_Sign = nil
	local OldScroll = self:GetScroll()
	dlta = dlta * amount
	local anim = self:NewAnimation( length, 0, ease )
	anim.StartPos = OldScroll
	anim.TargetPos = OldScroll + dlta + tScroll
	tScroll = tScroll + dlta
	local ctime = RealTime()
	local doing_scroll = true
	newerT = ctime
	anim.Think = function( anim, pnl, fraction )
		local nowpos = Lerp( fraction, anim.StartPos, anim.TargetPos )
		if ctime == newerT then
			self:SetScroll( getBiggerPos( self.Old_Sign, sign(dlta), self.Old_Pos, nowpos ) )
			tScroll = tScroll - (tScroll * fraction)
		end
		if doing_scroll then
			self.Old_Sign = sign(dlta)
			self.Old_Pos = nowpos
		end
		if ctime != newerT then doing_scroll = false end
	end
	return math.Clamp( self:GetScroll() + tScroll, 0, self.CanvasSize ) != self:GetScroll()
end

function PANEL:SetScroll( scrll )
	if ( !self.Enabled ) then self.Scroll = 0 return end
	self.Scroll = math.Clamp( scrll, 0, self.CanvasSize )
	self:InvalidateLayout()
	local func = self:GetParent().OnVScroll
	if ( func ) then
		func( self:GetParent(), self:GetOffset() )
	else
		self:GetParent():InvalidateLayout()
	end
end

function PANEL:AnimateTo( scrll, length, delay, ease )
	local anim = self:NewAnimation( length, delay, ease )
	anim.StartPos = self.Scroll
	anim.TargetPos = scrll
	anim.Think = function( anim, pnl, fraction )
		pnl:SetScroll( Lerp( fraction, anim.StartPos, anim.TargetPos ) )
	end
end

function PANEL:GetScroll()
	if ( !self.Enabled ) then self.Scroll = 0 end
	return self.Scroll
end

function PANEL:GetOffset()
	if ( !self.Enabled ) then return 0 end
	return self.Scroll * -1
end

function PANEL:Think() end

function PANEL:Paint( w, h )
	derma.SkinHook( "Paint", "VScrollBar", self, w, h )
	return true
end

function PANEL:OnMousePressed()
	local x, y = self:CursorPos()
	local PageSize = self.BarSize
	if ( y > self.btnGrip.y ) then
		self:SetScroll( self:GetScroll() + PageSize )
	else
		self:SetScroll( self:GetScroll() - PageSize )
	end
end

function PANEL:OnMouseReleased()
	self.Dragging = false
	self.DraggingCanvas = nil
	self:MouseCapture( false )
	self.btnGrip.Depressed = false
end

function PANEL:OnCursorMoved( x, y )
	if ( !self.Enabled ) then return end
	if ( !self.Dragging ) then return end
	local x, y = self:ScreenToLocal( 0, gui.MouseY() )
	y = y - self.btnUp:GetTall()
	y = y - self.HoldPos
	local BtnHeight = self:GetWide()
	if ( self:GetHideButtons() ) then BtnHeight = 0 end
	local TrackSize = self:GetTall() - BtnHeight * 2 - self.btnGrip:GetTall()
	y = y / TrackSize
	self:SetScroll( y * self.CanvasSize )
end

function PANEL:Grip()
	if ( !self.Enabled ) then return end
	if ( self.BarSize == 0 ) then return end
	self:MouseCapture( true )
	self.Dragging = true
	local x, y = self.btnGrip:ScreenToLocal( 0, gui.MouseY() )
	self.HoldPos = y
	self.btnGrip.Depressed = true
end

function PANEL:PerformLayout()
	local Wide = self:GetWide()
	local BtnHeight = Wide
	if ( self:GetHideButtons() ) then BtnHeight = 0 end
	local Scroll = self:GetScroll() / self.CanvasSize
	local BarSize = math.max( self:BarScale() * ( self:GetTall() - ( BtnHeight * 2 ) ), 10 )
	local Track = self:GetTall() - ( BtnHeight * 2 ) - BarSize
	Track = Track + 1
	Scroll = Scroll * Track
	self.btnGrip:SetPos( 0, BtnHeight + Scroll )
	self.btnGrip:SetSize( Wide, BarSize )
	if ( BtnHeight > 0 ) then
		self.btnUp:SetPos( 0, 0, Wide, Wide )
		self.btnUp:SetSize( Wide, BtnHeight )
		self.btnDown:SetPos( 0, self:GetTall() - BtnHeight )
		self.btnDown:SetSize( Wide, BtnHeight )
		self.btnUp:SetVisible( true )
		self.btnDown:SetVisible( true )
	else
		self.btnUp:SetVisible( false )
		self.btnDown:SetVisible( false )
		self.btnDown:SetSize( Wide, BtnHeight )
		self.btnUp:SetSize( Wide, BtnHeight )
	end
end

derma.DefineControl( "AM4_DVScrollBar", "AM4 Scrollbar", PANEL, "Panel" )




local PANEL = {}
AccessorFunc( PANEL, "Padding", "Padding" )
AccessorFunc( PANEL, "pnlCanvas", "Canvas" )

function PANEL:Init()

	self.pnlCanvas = vgui.Create( "Panel", self )
	self.pnlCanvas.OnMousePressed = function( self, code ) self:GetParent():OnMousePressed( code ) end
	self.pnlCanvas:SetMouseInputEnabled( true )
	self.pnlCanvas.PerformLayout = function( pnl )
		self:PerformLayoutInternal()
		self:InvalidateParent()
	end

	self.VBar = vgui.Create( "AM4_DVScrollBar", self )
	self.VBar:Dock( RIGHT )
	
	self:SetPadding( 0 )
	self:SetMouseInputEnabled( true )
	self:SetPaintBackgroundEnabled( false )
	self:SetPaintBorderEnabled( false )
	self:SetPaintBackground( false )
end

function PANEL:AddItem( pnl )
	pnl:SetParent( self:GetCanvas() )
end

function PANEL:OnChildAdded( child )
	self:AddItem( child )
end

function PANEL:SizeToContents()
	self:SetSize( self.pnlCanvas:GetSize() )
end

function PANEL:GetVBar()
	return self.VBar
end

function PANEL:GetCanvas()
	return self.pnlCanvas
end

function PANEL:InnerWidth()
	return self:GetCanvas():GetWide()
end

function PANEL:Rebuild()
	self:GetCanvas():SizeToChildren( false, true )
	if ( self.m_bNoSizing && self:GetCanvas():GetTall() < self:GetTall() ) then
		self:GetCanvas():SetPos( 0, ( self:GetTall() - self:GetCanvas():GetTall() ) * 0.5 )
	end
end

function PANEL:OnMouseWheeled( dlta )
	return self.VBar:OnMouseWheeled( dlta )
end

function PANEL:OnVScroll( iOffset )
	self.pnlCanvas:SetPos( 0, iOffset )
end

function PANEL:ScrollToChild( panel )
	self:InvalidateLayout( true )
	local x, y = self.pnlCanvas:GetChildPosition( panel )
	local w, h = panel:GetSize()
	y = y + h * 0.5
	y = y - self:GetTall() * 0.5
	self.VBar:AnimateTo( y, 0.5, 0, 0.5 )
end

function PANEL:PerformLayoutInternal()
	local Tall = self.pnlCanvas:GetTall()
	local Wide = self:GetWide()
	local YPos = 0
	self:Rebuild()
	self.VBar:SetUp( self:GetTall(), self.pnlCanvas:GetTall() )
	YPos = self.VBar:GetOffset()
	if ( self.VBar.Enabled ) then Wide = Wide - self.VBar:GetWide() end
	self.pnlCanvas:SetPos( 0, YPos )
	self.pnlCanvas:SetWide( Wide )
	self:Rebuild()
	if ( Tall != self.pnlCanvas:GetTall() ) then
		self.VBar:SetScroll( self.VBar:GetScroll() )
	end
end

function PANEL:PerformLayout()
	self:PerformLayoutInternal()
end

function PANEL:Clear()
	return self.pnlCanvas:Clear()
end

derma.DefineControl( "AM4_DScrollPanel", "", PANEL, "DPanel" )





local PANEL = {}
function PANEL:Init()
	if LocalPlayer():GetObserverMode() == 4 or LocalPlayer():GetObserverMode() == 5 or LocalPlayer():GetObserverMode() == 6 then
		local mdlname = LocalPlayer():GetInfo( "cl_playermodel" )
		local mdlpath = player_manager.TranslatePlayerModel( mdlname )
		self:SetModel(tostring(mdlpath)) else self:SetModel(LocalPlayer():GetModel())
	end
	
	local ent = self:GetEntity()
	if ( !IsValid( ent ) ) then return end
	local skin = LocalPlayer():GetInfoNum( "cl_playerskin", 0 )
	ent:SetSkin( skin )
	
	local groups = LocalPlayer():GetInfo( "cl_playerbodygroups" )
	if ( groups == nil ) then groups = "" end
	local groups = string.Explode( " ", groups )
	for k = 0, ent:GetNumBodyGroups() - 1 do
		local v = tonumber( groups[ k + 1 ] ) or 0
		ent:SetBodygroup( k, v )
	end
	
	ent:SetLOD( 0 )

	local PrevMins, PrevMaxs = self.Entity:GetRenderBounds()
	self.GSetPs = ent:GetBonePosition(0) + Vector(PrevMins:Distance(PrevMaxs)*1.2, 0, PrevMins:Distance(PrevMaxs)*0.2)
	self.GDisCam = self:GetCamPos():Distance(ent:GetBonePosition(0))
	self.GCtLerp = self.GSetPs
	self.zEnd = 0
	self:SetCamPos(self.GSetPs)
	self:SetFOV(45)
	self.PMins = PrevMins
	self.PMaxs = PrevMaxs
	
	self.EntityT = ClientsideModel( "models/hunter/blocks/cube8x8x025.mdl", RENDERGROUP_OTHER )
	if ( !IsValid( self.EntityT ) ) then return end
	self.EntityT:SetNoDraw( true )
end

function PANEL:Paint()
	if ( !IsValid( self.Entity ) ) then return end
	local x, y = self:LocalToScreen( 0, 0 )
	self:LayoutEntity( self.Entity )
	local ang = self.aLookAngle
	if ( !ang ) then
		ang = (self.vLookatPos-self.vCamPos):Angle()
	end
	local w, h = self:GetSize()
	local zw,zh ,pw,ph
	if self.pbase and self.zbase then
		pw, ph = self.pbase[1],self.pbase[2]
		zw, zh = self.zbase[1],self.zbase[2]
		LocalPlayer().attTab = {self.pbase,self.zbase}
	elseif self.Entity.pbase and self.Entity.zbase then
		pw, ph = self.Entity.pbase[1],self.Entity.pbase[2]
		zw, zh = self.Entity.zbase[1],self.Entity.zbase[2]
	else
		zw, zh = 760,math.Clamp(ScrH() / 1.3 ,355,680)
		pw, ph = ScrW()/2-zw/2,ScrH()-zh+5
	end
	render.SetScissorRect( pw, ph, pw+zw, ph+zh, true )
	cam.Start3D( self.vCamPos, ang, self.fFOV, x, y, w, h, 5, math.max(self.zEnd,5) )
		render.SuppressEngineLighting( true )
		local FogSN = math.max(self.zEnd,5)
		render.FogMode(1)
		render.FogStart(1+FogSN/6)
		render.FogColor(100, 150, 170)
		render.FogMaxDensity(1)
		render.FogEnd(0+FogSN)
		render.SetLightingOrigin( self.Entity:GetPos() )
		render.ResetModelLighting( 0.6, 0.6, 0.6 )
		render.SetColorModulation( 1, 1, 1 )
		for i = 0, 6 do if self.DirectionalLight[ i ] then render.SetModelLighting( i, 1.4, 1.4, 1.2 ) end end
		self.Entity:DrawModel()
		self:DrawOtherModels()
		render.SuppressEngineLighting( false )
	cam.End3D()
	render.SetScissorRect( 0, 0, 0, 0, false )
	if self.Entity.noR then
		self.zEnd = math.max( self.zEnd - RealFrameTime() * 1500 ,0)
		if self.zEnd < 5 then
			if self.Entity.GLast.modelmenu and IsValid(self.Entity.GLast.modelmenu) and not self.aLast then
				self.aLast = true
				self.Entity.GLast.modelmenu:Remove()
			end
		end
	elseif self.zEnd < 500 then
		self.zEnd = self.zEnd + RealFrameTime() * 600
	end
	self.LastPaint = RealTime()
end

function PANEL:DrawOtherModels()
	local ply = LocalPlayer()
	if self.EntityT and IsValid(self.EntityT) then
		if not self.EntityT.Eaaa then
			self.EntityT.Eaaa = true
			self.EntityT:SetPos(Vector(0, 0, -15))
			self.EntityT:SetAngles(Angle(0, 0, 0))
			self.EntityT:SetModelScale(2)
		end
		self.EntityT:DrawModel()
	end
	
	if not self.Eaaa then
		self.Eaaa = true
		local ent = self:GetEntity()
		if not ent.Eaaa and IsValid(ent) then
			ent.Eaaa = true
			local skin = LocalPlayer():GetInfoNum( "cl_playerskin", 0 )
			ent:SetSkin( skin )
			
			local groups = LocalPlayer():GetInfo( "cl_playerbodygroups" )
			if ( groups == nil ) then groups = "" end
			local groups = string.Explode( " ", groups )
			for k = 0, ent:GetNumBodyGroups() - 1 do
				local v = tonumber( groups[ k + 1 ] ) or 0
				ent:SetBodygroup( k, v )
			end
			if GetConVar("cl_playercolor") and tostring(GetConVar("cl_playercolor")) == "ConVar [cl_playercolor]" and isstring(GetConVarString("cl_playercolor")) then
				self.Entity.GetPlayerColor = function() return Vector(GetConVarString("cl_playercolor")) end
			else
				self.Entity.GetPlayerColor = function() end
			end
		end
	end
end

vgui.Register('AM4_DModelPreview', PANEL, 'DModelPanel')

A_AM.ActMod.LuaFon_Done = true
