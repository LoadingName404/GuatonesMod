local text = {
"Visum (Debug ARM)",
"Build Date 15/05/2028",
"[INF] Initializing module range-scan... Done",
"[INF] Initializing module location... Done",
"[INF] Initializing module display... Done",
"[WRN] display: gl_PointSize 0, using quad rendering",
"[INF] display: Spline cache out of date, reticulating...",
"",
"[INF] range-scan: Unrecognized surface material, saving",
"[WRN] range-scan: Error saving new material, ignoring",
"[FTL] Unhandled exception in display, see .log",
"[INF] Restarting module display",
}
surface.CreateFont( "Event_Terminal", {
	font = "Courier New",
	extended = false,
	size = ScreenScale(5.5),
	weight = 500,
	blursize = 0,
	scanlines = 2,
	antialias = false,
	underline = false,
	italic = false,
	strikeout = false,
	symbol = false,
	rotary = false,
	shadow = false,
	additive = false,
	outline = false,
} )

local steps = math.random(4,10)
local curstep = 0
local nextstep = 0
local hideterm = false
InTerminal = false

function Event_TerminalStop(nosound)
	hook.Remove("PreBlind", "a")
	hook.Remove("CreateMove", "Event_TerminalBlockMove")
	InTerminal = false
	if !nosound then
		sound.PlayFile( "sound/reboot.mp3", "", function( station, errCode, errStr ) end )
	end
end


function Event_TerminalBlockMove(cmd)
	cmd:ClearMovement()
	cmd:SetMouseX(0)
	cmd:SetMouseY(0)
	return true
end

function Event_TerminalAdvance()
	if input.IsButtonDown(KEY_LCONTROL) and input.IsButtonDown(KEY_C) and curstep != 30 then
		curstep = 30
		text[#text+1] = "Shutdown"
		blindflip = false
		blindflush = false
		dreamcatcher = true
		net.Start("LIDAR_RSCReset")
		net.SendToServer()
		hook.Remove("PreRender","Blindness")
		LocalPlayer():GetActiveWeapon().BurstStep = 1
		LocalPlayer():GetActiveWeapon():Reload(true)
		timer.Simple(2, function() hideterm = true end)
		timer.Simple(6, function()
			ToggleBlindness(true)
			GlitchIntensity = 1.35
			Event_TerminalStop(true)
			hook.Remove("EntityEmitSound","Echo")
			net.Start("LIDAR_SndReset")
			net.SendToServer()
		end)
		return
	end
	if curstep == 30 then
		return
	end
	if CurTime() > nextstep then
		curstep = curstep+1
		nextstep = CurTime()+0.5+math.random()
		if curstep > steps+1 then
			Event_TerminalStop()
		elseif curstep >= steps+1 then
			hideterm = true
			nextstep = CurTime()+1
		elseif curstep >= steps then
			text[#text] = text[#text].." Done"
			nextstep = CurTime()+4
		else
			text[#text] = text[#text].."."
		end
	end
end


function Event_TerminalReset()
	Event_TerminalAdvance()
	if !hideterm then
		cam.Start2D()
		surface.SetFont("Event_Terminal")
		surface.SetTextColor(255,255,255)
		for k,v in ipairs(text) do
			local tw, th = surface.GetTextSize(v)
			surface.SetTextPos(ScrW()*0.025,ScrH()*0.03-(th-(k*th)))
			surface.DrawText(v)
		end
		if math.abs(math.sin(SysTime()*6.5)) > 0.5 then
			surface.DrawText("▐")
		end
		cam.End2D()
	end
	return true
end

function Event_TerminalStart()
	RunConsoleCommand("stopsound")
	hideterm = false
	InTerminal = true
	steps = math.random(4,10)
	curstep = 0
	text[#text] = "[INF] Restarting module display"
	hook.Add("PreBlind", "a", Event_TerminalReset)
	hook.Add("CreateMove", "Event_TerminalBlockMove", Event_TerminalBlockMove)
end