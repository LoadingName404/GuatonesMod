include( 'shared.lua' )
include( 'cl_halos.lua' )

-- ============================================================
-- ROUND STATES
-- ============================================================
ROUND_WAIT   = 1
ROUND_PREP   = 2
ROUND_ACTIVE = 3
ROUND_POST   = 4

GM.RoundState = ROUND_WAIT
function GetRoundState() return GAMEMODE.RoundState end

net.Receive("SL_RoundState", function()
	GAMEMODE.RoundState = net.ReadUInt(4)
end)

-- Resultado de ronda para pantalla de victoria
local RoundResultWinner   = nil
local RoundResultTime     = 0
local RoundResultLastPage = ""   -- nombre del jugador que recogió la última nota
local POST_DISPLAY_TIME = 10
net.Receive("SL_RoundResult", function()
	RoundResultWinner   = net.ReadString()
	RoundResultLastPage = net.ReadString()
	RoundResultTime     = CurTime() + POST_DISPLAY_TIME
end)

-- ============================================================
-- LIMITE DE RONDAS / TIEMPO (cliente: recibe y muestra)
-- ============================================================
local SL_RoundCount   = 0
local SL_RoundLimit   = 0
local SL_MapStartTime = 0
local SL_TimeLimit    = 0  -- en segundos, 0 = sin limite

net.Receive("SL_LimitInfo", function()
	SL_RoundCount   = net.ReadUInt(16)
	SL_RoundLimit   = net.ReadUInt(16)
	SL_MapStartTime = net.ReadFloat()
	SL_TimeLimit    = net.ReadFloat()
end)

-- ============================================================
-- COLA DE SLENDER (cliente)
-- ============================================================
local SL_QueueEnabled = false
local SL_QueueList    = {}  -- nombres en orden

net.Receive("SL_SlenderQueue", function()
	SL_QueueEnabled = net.ReadBool()
	local count = net.ReadUInt(8)
	SL_QueueList = {}
	for i = 1, count do
		local ent = net.ReadEntity()
		if IsValid(ent) then
			table.insert(SL_QueueList, ent:Nick())
		end
	end
end)


-- Tabla que contiene todas las entidades slender activas
-- (tanto jugadores TEAM_SLENDER como bots "slendy")
-- ============================================================
SL_Slenders = {}  -- tabla global; se actualiza via red

net.Receive("SL_SlenderList", function()
	SL_Slenders = {}
	local count = net.ReadUInt(8)
	for i = 1, count do
		local idx = net.ReadUInt(16)
		local ent = Entity(idx)
		if IsValid(ent) then
			table.insert(SL_Slenders, ent)
		end
	end
end)

-- Fallback: si la lista esta vacia, reconstruirla localmente con datos disponibles
local function GetAllSlenders()
	-- Primero preferir la lista sincronizada del servidor
	local valid = {}
	for _, ent in ipairs(SL_Slenders) do
		if IsValid(ent) then table.insert(valid, ent) end
	end
	if #valid > 0 then return valid end

	-- Fallback: buscar por team y clase
	for _, pl in ipairs(player.GetAll()) do
		if IsValid(pl) and pl:Team() == TEAM_SLENDER then
			table.insert(valid, pl)
		end
	end
	for _, bot in ipairs(ents.FindByClass("slendy")) do
		if IsValid(bot) then table.insert(valid, bot) end
	end
	return valid
end

-- ============================================================
-- DEBUG (cliente)
-- ============================================================
local SL_DebugLog = {}
local SL_DebugShow = false

net.Receive("SL_DebugMsg", function()
	local msg = net.ReadString()
	table.insert(SL_DebugLog, {t = CurTime(), msg = msg})
	-- Mantener solo los ultimos 40 mensajes
	if #SL_DebugLog > 40 then table.remove(SL_DebugLog, 1) end
end)

concommand.Add("sl_debug_toggle", function()
	SL_DebugShow = not SL_DebugShow
	chat.AddText(Color(100, 210, 255), "[SL Debug] Panel " .. (SL_DebugShow and "activado" or "desactivado"))
end)

-- Dibujar panel de debug
local function DrawDebugPanel()
	if not SL_DebugShow then return end
	local w, h = ScrW(), ScrH()
	local pw, ph = 520, math.min(#SL_DebugLog * 16 + 90, 500)
	local px, py = 10, h / 2 - ph / 2

	-- Fondo
	surface.SetDrawColor(Color(0, 0, 0, 200))
	surface.DrawRect(px, py, pw, ph)
	surface.SetDrawColor(Color(100, 210, 255, 180))
	surface.DrawOutlinedRect(px, py, pw, ph)

	draw.SimpleText("[ SL DEBUG ]  F: sl_debug_toggle", "DermaDefault", px + 6, py + 4, Color(100, 210, 255))
	draw.SimpleText("Round State: " .. tostring(GAMEMODE.RoundState), "DermaDefault", px + 6, py + 20, Color(255, 230, 80))

	-- Slenders activos
	local slenders = GetAllSlenders()
	local slenderInfo = "Slenders (" .. #slenders .. "): "
	for i, s in ipairs(slenders) do
		local name = s.Nick and s:Nick() or ("bot#"..s:EntIndex())
		local vis = ""
		if s.IsPlayer and s:IsPlayer() then
			local wep = IsValid(s:GetActiveWeapon()) and s:GetActiveWeapon():GetClass() == "slenderman" and s:GetActiveWeapon()
			vis = (wep and wep.IsVisible) and (wep:IsVisible() and "[VIS]" or "[INVIS]") or ""
		end
		slenderInfo = slenderInfo .. name .. vis .. (i < #slenders and ", " or "")
	end
	draw.SimpleText(slenderInfo, "DermaDefault", px + 6, py + 36, Color(220, 80, 80))

	-- Humanos
	local humans = team.GetPlayers(TEAM_HUMENS)
	draw.SimpleText("Humanos: " .. #humans, "DermaDefault", px + 6, py + 52, Color(80, 220, 80))

	-- Limites
	local roundInfo = "Ronda: " .. SL_RoundCount .. (SL_RoundLimit > 0 and ("/" .. SL_RoundLimit) or " (sin limite)")
	local timeInfo  = "Tiempo: "
	if SL_TimeLimit > 0 and SL_MapStartTime > 0 then
		local remaining = math.max(0, SL_TimeLimit - (CurTime() - SL_MapStartTime))
		timeInfo = timeInfo .. string.FormattedTime(remaining, "%02i:%02i") .. " / " .. string.FormattedTime(SL_TimeLimit, "%02i:%02i")
	else
		timeInfo = timeInfo .. "sin limite"
	end
	draw.SimpleText(roundInfo, "DermaDefault", px + 6 + 200, py + 36, Color(255, 180, 50))
	draw.SimpleText(timeInfo,  "DermaDefault", px + 6 + 200, py + 52, Color(255, 180, 50))

	-- Log de mensajes
	local logY = py + 68
	for i = math.max(1, #SL_DebugLog - 20), #SL_DebugLog do
		local entry = SL_DebugLog[i]
		if entry and logY < py + ph - 4 then
			local age = CurTime() - entry.t
			local alpha = math.Clamp(255 - age * 8, 60, 255)
			draw.SimpleText(string.format("[%.1f] %s", entry.t, entry.msg), "DermaDefault", px + 6, logY, Color(200, 200, 200, alpha))
			logY = logY + 14
		end
	end
end

surface.CreateFont( "Tahoma_lines50", { font = "Tahoma", size = 50, weight = 500, scanlines = 3, antialias = true} )
surface.CreateFont( "Tahoma_lines30", { font = "Tahoma", size = 30, weight = 700, scanlines = 3, antialias = true} )
surface.CreateFont( "Tahoma_lines18", { font = "Tahoma", size = 18, weight = 700, scanlines = 2, antialias = true} )
surface.CreateFont( "Tahoma_lines23", { font = "Tahoma", size = 23, weight = 700, scanlines = 2, antialias = true} )

surface.CreateFont( "Tahoma_lines60", { font = "Tahoma", size = 60, weight = 700, scanlines = 3, antialias = true} )
surface.CreateFont( "Tahoma_lines80", { font = "Tahoma", size = 80, weight = 700, scanlines = 3, antialias = true} )
surface.CreateFont( "Tahoma_lines130", { font = "Tahoma", size = 130, weight = 700, scanlines = 3, antialias = true} )


--Pretty much zs based ambient/beat system
local Ambient = {}
Ambient[1] = "onetwo.wav"
Ambient[2] = "onetwo.wav"
Ambient[3] = "threefour.wav"
Ambient[4] = "threefour.wav"
Ambient[5] = "fivesix.wav"
Ambient[6] = "fivesix.wav"
Ambient[7] = "seven.wav"
Ambient[8] = "seven.wav"
Ambient[9] = "seven.wav"
Ambient[10] = "seven.wav"
Ambient[11] = "seven.wav"

util.PrecacheSound("onetwo.wav")
util.PrecacheSound("threefour.wav")
util.PrecacheSound("fivesix.wav")
util.PrecacheSound("seven.wav")

util.PrecacheSound("ambient/machines/thumper_hit.wav")

for i=1,5 do
	util.PrecacheSound("ambient/creatures/flies"..i..".wav")
end


CreateClientConVar("slender_beats", 1, true, false)
CreateClientConVar("slender_filmgrain", 0, true, false)

GM.CloseupTime = 0

local starttime = 0
local nexttick = 0

local ambience = nil
local ambiencesound = Sound("ambient/atmosphere/ambience_base.wav")

local MaxSprint = 100
local CurrentSprint = MaxSprint

local SprintDrain = 0.1
local SprintRecharge = 1

local AFKTime = 70 --How much seconds player should be allowed to be idle before being slayed
local CurrentAFKTime = 0
local LastAFKPos = vector_origin

local staticamount = 0

local VotingTime = 0
local Voted = false

local decaltime = 0

local vote_cur_page = 1

--Check how many voting pages we need. Max 8 maps per page.
local function voting_get_max_pages()
	local max = 1
	for i=1, #GAMEMODE.Maps do
		if i > 8 * max then
			max = max + 1
		end
	end
	return max
end

local tr = {mask = MASK_SOLID}
function GM:PaintStuff()
	
	if not LocalPlayer():Alive() then return end
	if decaltime >= CurTime() then return end
	
	local _lp = LocalPlayer()
	local _lpg = _lp.GetPages and _lp:GetPages() or 0
	decaltime = CurTime() + math.random(1,3) + math.Clamp( 4 - _lpg,0,4)
	
	--local test = LocalPlayer():GetEyeTrace()
	
	tr.start = EyePos()
	tr.endpos = VectorRand() * 1300
	tr.filter = player.GetAll()
	
	local test = util.TraceLine( tr )
	
	if test.Hit then
		util.Decal("Blood", test.HitPos + test.HitNormal, test.HitPos - test.HitNormal)
		
		if math.random(40) == 1 then
			sound.Play(math.random(5) == 5 and "ambient/machines/thumper_hit.wav" or "ambient/creatures/flies"..math.random(1,5)..".wav", test.HitPos, 90, math.random(80, 110),1)
		end
	end

end

local checked_first_initial = true
local redownloaded_lightmaps = false

function GM:InitialSpawn()
		
	checked_first_initial = true
	
	starttime = CurTime()
	
	if not ambience and IsValid(LocalPlayer()) then
		ambience = CreateSound(Entity(0),ambiencesound)
	end
	
	CurrentSprint = MaxSprint
	staticamount = 0
	CurrentAFKTime = CurTime() + AFKTime
	
	--just in case
	if GetGlobalBool("night") and !redownloaded_lightmaps then
		timer.Simple(1, function()
			render.RedownloadAllLightmaps( true ) 
		end)
		redownloaded_lightmaps = true
	end
		
	
end

function FixMotionBlur()
	--Preventing distortion glitch
	if render.GetDXLevel() > 81 then
		RunConsoleCommand("mat_motion_blur_enabled", "1")
	end
end

local NextBeat = 0

function GM:CheckAFK()
	
	if !LocalPlayer():Alive() or LocalPlayer():Team() == TEAM_SPECTATOR then 
	CurrentAFKTime = 0
	return end
	if LocalPlayer():IsBot() then return end
	
	if CurrentAFKTime ~= 0 and CurrentAFKTime <= CurTime() then
		chat.AddText( Color( 255,255,255 ),"You were killed for being idle for too long!" )
		
		if LocalPlayer():Team() == TEAM_HUMENS then
			RunConsoleCommand("kill")
		end
		
		if LocalPlayer():Team() == TEAM_SLENDER then
			RunConsoleCommand("afk_slender")
		end
		
		
		CurrentAFKTime = 0
	end
	
	if LastAFKPos ~= LocalPlayer():GetPos() then
		LastAFKPos = LocalPlayer():GetPos()
		CurrentAFKTime = CurTime() + AFKTime
	end
	
end

--Once again zs based ambient sounds
function GM:PlayAmbient(am)	
	
	if not util.tobool(GetConVarNumber("slender_beats")) then return end
	if RealTime() <= NextBeat then return end
	
	local MySelf = LocalPlayer()

	local beats = Ambient
	if not beats then return end

	local snd = beats[am]
	if snd then
		MySelf:EmitSound(snd, 0, 100, 0.8)
		NextBeat = RealTime() + SoundDuration(snd) - 0.025
	end
end

local scale = {
	["ValveBiped.Bip01_R_Clavicle"] = { scale = Vector(1, 1, 1), pos = Vector(0, 0, 0), angle = Angle(0, 55.591, 0) },
	["ValveBiped.Bip01_L_Clavicle"] = { scale = Vector(1, 1, 1), pos = Vector(0, 0, 0), angle = Angle(0, 54.784, 0) }
}

local scale2 = {
	["ValveBiped.Bip01_Head1"] = { scale = Vector(0.009, 0.009, 0.009), pos = Vector(0, 0, 0), angle = Angle(0, 0, 0) },
	["ValveBiped.Bip01_L_Clavicle"] = { scale = Vector(0.009, 0.009, 0.009), pos = Vector(0, 0, 0), angle = Angle(0, 55.591, 0)  },
	["ValveBiped.Bip01_R_Finger01"] = { scale = Vector(0.009, 0.009, 0.009), pos = Vector(0, 0, 0), angle = Angle(0, 0, 0) },
	["ValveBiped.Bip01_L_Finger22"] = { scale = Vector(0.009, 0.009, 0.009), pos = Vector(0, 0, 0), angle = Angle(0, 0, 0) },
	["ValveBiped.Bip01_R_Finger21"] = { scale = Vector(0.009, 0.009, 0.009), pos = Vector(0, 0, 0), angle = Angle(0, 0, 0) },
	["ValveBiped.Bip01_R_Forearm"] = { scale = Vector(0.009, 0.009, 0.009), pos = Vector(0, 0, 0), angle = Angle(0, 0, 0) },
	["ValveBiped.Bip01_R_Finger12"] = { scale = Vector(0.009, 0.009, 0.009), pos = Vector(0, 0, 0), angle = Angle(0, 0, 0) },
	["ValveBiped.Bip01_R_Finger11"] = { scale = Vector(0.009, 0.009, 0.009), pos = Vector(0, 0, 0), angle = Angle(0, 0, 0) },
	["ValveBiped.Bip01_R_UpperArm"] = { scale = Vector(0.009, 0.009, 0.009), pos = Vector(0, 0, 0), angle = Angle(0, 0, 0) },
	["ValveBiped.Bip01_R_Finger2"] = { scale = Vector(0.009, 0.009, 0.009), pos = Vector(0, 0, 0), angle = Angle(0, 0, 0) },
	["ValveBiped.Bip01_R_Finger1"] = { scale = Vector(0.009, 0.009, 0.009), pos = Vector(0, 0, 0), angle = Angle(0, 0, 0) },
	["ValveBiped.Bip01_R_Finger22"] = { scale = Vector(0.009, 0.009, 0.009), pos = Vector(0, 0, 0), angle = Angle(0, 0, 0) },
	["ValveBiped.Bip01_L_Hand"] = { scale = Vector(0.009, 0.009, 0.009), pos = Vector(0, 0, 0), angle = Angle(0, 0, 0) },
	["ValveBiped.Bip01_R_Hand"] = { scale = Vector(0.009, 0.009, 0.009), pos = Vector(0, 0, 0), angle = Angle(0, 0, 0) },
	["ValveBiped.Bip01_L_Finger12"] = { scale = Vector(0.009, 0.009, 0.009), pos = Vector(0, 0, 0), angle = Angle(0, 0, 0) },
	["ValveBiped.Bip01_L_Finger1"] = { scale = Vector(0.009, 0.009, 0.009), pos = Vector(0, 0, 0), angle = Angle(0, 0, 0) },
	["ValveBiped.Bip01_R_Clavicle"] = { scale = Vector(0.009, 0.009, 0.009), pos = Vector(0, 0, 0), angle = Angle(0, 55.591, 0) },
	["ValveBiped.Bip01_L_Finger21"] = { scale = Vector(0.009, 0.009, 0.009), pos = Vector(0, 0, 0), angle = Angle(0, 0, 0) },
	["ValveBiped.Bip01_L_Finger11"] = { scale = Vector(0.009, 0.009, 0.009), pos = Vector(0, 0, 0), angle = Angle(0, 0, 0) },
	["ValveBiped.Bip01_L_Finger0"] = { scale = Vector(0.009, 0.009, 0.009), pos = Vector(0, 0, 0), angle = Angle(0, 0, 0) },
	["ValveBiped.Bip01_L_Forearm"] = { scale = Vector(0.009, 0.009, 0.009), pos = Vector(0, 0, 0), angle = Angle(0, 0, 0) },
	["ValveBiped.Bip01_L_Finger01"] = { scale = Vector(0.009, 0.009, 0.009), pos = Vector(0, 0, 0), angle = Angle(0, 0, 0) },
	["ValveBiped.Bip01_L_Finger02"] = { scale = Vector(0.009, 0.009, 0.009), pos = Vector(0, 0, 0), angle = Angle(0, 0, 0) },
	["ValveBiped.Bip01_R_Finger02"] = { scale = Vector(0.009, 0.009, 0.009), pos = Vector(0, 0, 0), angle = Angle(0, 0, 0) },
	["ValveBiped.Bip01_Neck1"] = { scale = Vector(0.009, 0.009, 0.009), pos = Vector(0, 0, 0), angle = Angle(0, 0, 0) },
	["ValveBiped.Bip01_L_Finger2"] = { scale = Vector(0.009, 0.009, 0.009), pos = Vector(0, 0, 0), angle = Angle(0, 0, 0) },
	["ValveBiped.Bip01_L_UpperArm"] = { scale = Vector(0.009, 0.009, 0.009), pos = Vector(0, 0, 0), angle = Angle(0, 0, 0) },
	["ValveBiped.Bip01_R_Finger0"] = { scale = Vector(0.009, 0.009, 0.009), pos = Vector(0, 0, 0), angle = Angle(0, 0, 0) }
}

local changedbones = false

local nextdrain = 0
local nextcharge = 0
local nextsprint = 0
function GM:Think()
	
	local MySelf = LocalPlayer()
	if not IsValid(MySelf) or not MySelf.IsSlenderman then return end
	
	if not checked_first_initial then
		self:InitialSpawn()
	end
	
	local am = Entity(0):GetDTInt( 1 ) or (MySelf.GetPages and MySelf:GetPages()) or 0
	
	self:PlayAmbient(am)
	
	if MySelf:Team() == TEAM_HUMENS and MySelf:Alive() then
		if not changedbones then
			for k, v in pairs(scale2) do
				local bone = MySelf:LookupBone(k)
				if (!bone) then continue end
					MySelf:ManipulateBoneScale( bone, v.scale  )
					MySelf:ManipulateBoneAngles( bone, v.angle  )
					MySelf:ManipulateBonePosition( bone, v.pos  )
				end
			changedbones = true
		end
	else
		if changedbones then
			MySelf:ResetBones()
			changedbones = false
		end
	end
	
	self:CheckAFK()
	
	self:CheckVoting()	
	
	if MySelf:Team() ~= TEAM_HUMENS then return end
	if !MySelf:Alive() then return end
	
	self:PaintStuff()
	
	if MySelf:KeyDown( IN_SPEED ) and MySelf:GetVelocity():Length() > 10 then
		if CurrentSprint > 0 then
			if nextdrain <= CurTime() then
				CurrentSprint = math.Clamp(CurrentSprint - 1,0,100)
				nextdrain = CurTime() + SprintDrain
				if CurrentSprint == 0 then
					nextsprint = CurTime() + 10
				end
			end
		end
	else
		if CurrentSprint < MaxSprint then
			if nextcharge <= CurTime() then
				CurrentSprint = math.Clamp(CurrentSprint + 1,0,100)
				nextcharge = CurTime() + SprintRecharge
			end
		end
	end
	
end

function GM:HUDPaint()
	local w, h = ScrW(), ScrH()
	local state = self.RoundState or ROUND_WAIT

	local function CenteredOutline(text, font, x, y, col)
		draw.SimpleText(text, font, x+2, y+2, Color(0,0,0,180), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		draw.SimpleText(text, font, x-2, y-2, Color(0,0,0,180), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		draw.SimpleText(text, font, x+2, y-2, Color(0,0,0,180), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		draw.SimpleText(text, font, x-2, y+2, Color(0,0,0,180), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		draw.SimpleText(text, font, x, y, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end

	-- WAITING
	if state == ROUND_WAIT then
		surface.SetDrawColor(Color(0,0,0,130))
		surface.DrawRect(0, h/2-80, w, 160)
		CenteredOutline("ESPERANDO JUGADORES...", "Tahoma_lines60", w/2, h/2-25, Color(255,220,80))
		CenteredOutline("Se necesitan al menos 2 jugadores.", "Tahoma_lines30", w/2, h/2+40, Color(190,190,190))
		DrawDebugPanel()
		-- Cola de slender
		if SL_QueueEnabled then
			local qy = h/2 + 130
			surface.SetDrawColor(Color(0,0,0,100))
			surface.DrawRect(w/2-200, qy-8, 400, 24 + #SL_QueueList * 18)
			draw.SimpleText("Cola de Slender:", "DermaDefault", w/2, qy, Color(255,200,80), TEXT_ALIGN_CENTER)
			if #SL_QueueList == 0 then
				draw.SimpleText("(vacía — escribe !queue para unirte)", "DermaDefault", w/2, qy+18, Color(180,180,180), TEXT_ALIGN_CENTER)
			else
				for i, name in ipairs(SL_QueueList) do
					draw.SimpleText("#"..i.." "..name, "DermaDefault", w/2, qy + i*18, Color(200,240,200), TEXT_ALIGN_CENTER)
				end
			end
		end
		return
	end

	-- PREP
	if state == ROUND_PREP then
		surface.SetDrawColor(Color(0,0,0,120))
		surface.DrawRect(0, h/2-60, w, 120)
		CenteredOutline("PREPARANDO RONDA...", "Tahoma_lines60", w/2, h/2-10, Color(100,210,255))
		CenteredOutline("El juego comienza pronto. Preparense.", "Tahoma_lines30", w/2, h/2+45, Color(190,190,190))
		DrawDebugPanel()
		-- Cola de slender también en PREP
		if SL_QueueEnabled then
			local qy = h/2 + 100
			surface.SetDrawColor(Color(0,0,0,100))
			surface.DrawRect(w/2-200, qy-8, 400, 24 + #SL_QueueList * 18)
			draw.SimpleText("Cola de Slender:", "DermaDefault", w/2, qy, Color(255,200,80), TEXT_ALIGN_CENTER)
			if #SL_QueueList == 0 then
				draw.SimpleText("(vacía — escribe !queue para unirte)", "DermaDefault", w/2, qy+18, Color(180,180,180), TEXT_ALIGN_CENTER)
			else
				for i, name in ipairs(SL_QueueList) do
					draw.SimpleText("#"..i.." "..name, "DermaDefault", w/2, qy + i*18, Color(200,240,200), TEXT_ALIGN_CENTER)
				end
			end
		end
		return
	end

	-- POST (victoria)
	if state == ROUND_POST and RoundResultWinner then
		local timeLeft = math.max(0, math.ceil(RoundResultTime - CurTime()))
		surface.SetDrawColor(RoundResultWinner == "slender" and Color(80,0,0,160) or Color(0,60,0,160))
		surface.DrawRect(0, h/2-110, w, 220)

		if RoundResultWinner == "slender" then
			CenteredOutline("SLENDERMAN GANA", "Tahoma_lines130", w/2, h/2-30, Color(220,30,30))
			CenteredOutline("Los humanos no lograron escapar...", "Tahoma_lines30", w/2, h/2+65, Color(200,150,150))
		else
			CenteredOutline("HUMANOS GANAN", "Tahoma_lines130", w/2, h/2-30, Color(80,220,80))
			if RoundResultLastPage ~= "" then
				CenteredOutline("¡" .. RoundResultLastPage .. " recogió la última nota!", "Tahoma_lines30", w/2, h/2+55, Color(255,230,80))
				CenteredOutline("¡Lograron escapar de Slenderman!", "Tahoma_lines23", w/2, h/2+88, Color(150,220,150))
			else
				CenteredOutline("¡Lograron recolectar todas las notas!", "Tahoma_lines30", w/2, h/2+65, Color(150,220,150))
			end
		end
		CenteredOutline("Nueva ronda en "..timeLeft.." segundos", "Tahoma_lines23", w/2, h/2+110, Color(220,220,220))
		DrawDebugPanel()
		return
	end

	-- Durante ronda activa: solo mostrar debug panel
	DrawDebugPanel()

	-- Contador de rondas y tiempo (esquina superior izquierda, sutil)
	if state == ROUND_ACTIVE then
		local xpos, ypos = 8, 8
		if SL_RoundLimit > 0 then
			draw.SimpleText("Ronda " .. SL_RoundCount .. "/" .. SL_RoundLimit,
				"Tahoma_lines18", xpos, ypos, Color(200,200,200,160), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
			ypos = ypos + 20
		end
		if SL_TimeLimit > 0 and SL_MapStartTime > 0 then
			local remaining = math.max(0, SL_TimeLimit - (CurTime() - SL_MapStartTime))
			local col = remaining < 120 and Color(255,80,80,200) or Color(200,200,200,160)
			draw.SimpleText(string.FormattedTime(remaining, "%02i:%02i"),
				"Tahoma_lines18", xpos, ypos, col, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		end
	end
end

--local lens = Material( "effects/strider_pinch_dudv" ) -- FIX: removido, causaba pantalla negra en DX95
local current = 0
local screenblackout = 0
local static = surface.GetTextureID("filmgrain")

local scoreboard_alpha = 0

-- ============================================================
-- DBG BLACKOUT: debug embebido directamente en cl_init
-- Solo activa cuando sl_dbg_blackout = 1
-- ============================================================
local function DBG_BO(msg)
	local cv = GetConVar("sl_dbg_blackout")
	if not cv or not cv:GetBool() then return end
	print("[SL-DBG][Blackout] " .. tostring(msg))
end

function BlackOut( time )
	DBG_BO(string.format(
		"BlackOut(%s) llamado | CurTime=%.2f | expira=%.2f | Team=%s | Alive=%s",
		tostring(time), CurTime(), CurTime() + (time or 0),
		IsValid(LocalPlayer()) and tostring(LocalPlayer():Team()) or "?",
		IsValid(LocalPlayer()) and tostring(LocalPlayer():Alive()) or "?"
	))
	screenblackout = CurTime() + time
end

local nextclick = 0
function GM:PreDrawOpaqueRenderables()--HUDPaint()PostDrawOpaqueRenderables	
	
	drawhud = true
	

	local MySelf = LocalPlayer()
	if not IsValid(MySelf) or not MySelf.IsSlenderman then return end
	
	local w,h = ScrW(), ScrH()
	local gap = w/21.4
	
	local ang = EyeAngles()
	local p, y, r = ang.p, ang.y, ang.r
	ang:RotateAroundAxis(ang:Up(), -90)
	ang:RotateAroundAxis(ang:Forward(), 90)
	
	local scale = 0.01
	
	
	--hate calculating this shit to fit all resolutions, so hopefully this will work	
	cam.Start3D(EyePos(),EyeAngles(),GetConVarNumber("fov_desired"), 0, 0,w,h)
	
	local forw = ((w+gap*4)*scale)/2
	
	cam.Start3D2D(EyePos()-ang:Up()*forw-ang:Right()*(h*scale)/2-ang:Forward()*(w*scale)/2,ang,scale)
	cam.IgnoreZ(true)
	
	
	if MySelf:Team() ~= TEAM_SLENDER then
	
		surface.SetDrawColor(Color(255,255,255,70))
		
		--frame
		surface.DrawRect(gap*0.8+2, gap, w-2*(gap*0.8), 2)
		surface.DrawRect(gap*0.8, h-gap, w-2*(gap*0.8), 2)
		surface.DrawRect(gap*0.8, gap, 2,  h-2*gap)
		surface.DrawRect(w-gap*0.8, gap+2, 2,  h-2*gap)
		
		--battery
		local batX,batY = gap*1.3, gap*1.3
		local batW,batH = 110, 45
		
		local target = IsValid(MySelf:GetObserverTarget()) and MySelf:GetObserverTarget():IsPlayer() and MySelf:GetObserverTarget() or MySelf
		
		local am = math.Clamp(target:Health()/100,0,1)
		
		if am <= 0.3 then
			surface.SetDrawColor(Color(255,35,35,70))
		end
		
		surface.DrawRect(batX+3,batY+3,(batW-6)*am,batH-6)
		
		surface.DrawOutlinedRect(batX,batY,batW,batH)
		surface.DrawOutlinedRect(batX-1,batY-1,batW+2,batH+2)
		surface.DrawRect(batX+batW+1,batY+batH/4,6,batH/2)
		
		
		local dead = target.BatteryDead and (not target.IsSlenderman or not target:IsSlenderman()) and target:BatteryDead()
		
		if dead then
			draw.SimpleText("BATTERY DEAD", "Tahoma_lines18",batX, batY+batH+5, Color(215,15,15,100), TEXT_ALIGN_LEFT,TEXT_ALIGN_TOP)
		end
		
		--Rec
		local txt = MySelf:Alive() and "REC" or "PLAY"
		local red = MySelf:Alive() and 215 or 15
		local green = MySelf:Alive() and 15 or 215
		
		local time = string.FormattedTime(CurTime() - starttime, "%02i:%02i:%02i")
		draw.SimpleText(txt, "Tahoma_lines50",w-gap*1.3+((MySelf:Alive() and 0) or 4), gap*1.2, Color(red,green,15,100*math.Round(math.Clamp(math.sin(RealTime()*3.5)*2,0,1))), TEXT_ALIGN_RIGHT,TEXT_ALIGN_TOP)
		draw.SimpleText(time, "Tahoma_lines18",w-gap*1.3, gap*1.2+45, Color(255,255,255,100), TEXT_ALIGN_RIGHT,TEXT_ALIGN_TOP)
		
	end
	--spectator thingy
	if IsValid(MySelf:GetObserverTarget()) then
	
		local name = MySelf:GetObserverTarget().Nick and MySelf:GetObserverTarget():Nick() or MySelf:GetObserverTarget().PrintName or "NONE"
		draw.SimpleText("Spectating "..name, "Tahoma_lines18",w-gap*1.3, h-gap*1.3-23, Color(255,255,255,100), TEXT_ALIGN_RIGHT,TEXT_ALIGN_BOTTOM)
		
		local _obsT = MySelf:GetObserverTarget()
		local _pg = _obsT:IsPlayer() and _obsT.GetPages and _obsT:GetPages() or 0
		local _mpg = MySelf.GetMaxPages and MySelf:GetMaxPages() or 0
		draw.SimpleText("Pages ".._pg.."/".._mpg, "Tahoma_lines18",w-gap*1.3, h-gap*1.3, Color(255,255,255,100), TEXT_ALIGN_RIGHT,TEXT_ALIGN_BOTTOM)
		
	else
		if MySelf:Team() == TEAM_SPECTATOR then
			local dlight = DynamicLight( MySelf:EntIndex() )
			if ( dlight ) then
				dlight.Pos = EyePos()+EyeAngles():Forward()*30
				dlight.r = 255
				dlight.g = 255
				dlight.b = 255
				dlight.Brightness = 3
				dlight.Size = 370
				dlight.Decay = 370 * 5
				dlight.DieTime = CurTime() + 1
				dlight.Style = 0
			end
		end
		if MySelf:Team() ~= TEAM_SLENDER then
			local _pg2 = MySelf.GetPages and MySelf:GetPages() or 0
			local _mpg2 = MySelf.GetMaxPages and MySelf:GetMaxPages() or 0
			draw.SimpleText("Pages ".._pg2.."/".._mpg2, "Tahoma_lines18",w-gap*1.3, h-gap*1.3, Color(255,255,255,100), TEXT_ALIGN_RIGHT,TEXT_ALIGN_BOTTOM)
		end
	end
	
	--zoom
	local wep = IsValid(MySelf:GetActiveWeapon()) and MySelf:GetActiveWeapon():GetClass() == "camera" and MySelf:GetActiveWeapon()
		
	if wep and wep.Zoom then
		surface.SetDrawColor(Color(255,255,255,70))
		
		local zoomW,zoomH = 300, 20
		local zoomX,zoomY = w/2-zoomW/2,gap*1.3
		local zoom_barW = (zoomW-6)/10
		
		surface.DrawOutlinedRect(zoomX,zoomY,zoomW,zoomH)
		surface.DrawOutlinedRect(zoomX-1,zoomY-1,zoomW+2,zoomH+2)
		
		surface.DrawRect((zoomX+3)+(zoomW-6-zoom_barW)*(wep.Zoom/40),zoomY+3,zoom_barW,zoomH-6)
	end
	
	--scoreboard
	if MySelf:KeyDown(IN_SCORE) then
		if scoreboard_alpha ~= 100 then
			scoreboard_alpha = math.Approach ( scoreboard_alpha, 100, FrameTime()*200 )
		end
		if MySelf:KeyDown(IN_ATTACK2) then
			gui.EnableScreenClicker( true )
		else
			gui.EnableScreenClicker( false )
		end
	else
		if scoreboard_alpha ~= 0 then
			scoreboard_alpha = math.Approach ( scoreboard_alpha, 0, FrameTime()*200 )
		end
		gui.EnableScreenClicker( false )
	end
	
	if scoreboard_alpha > 0 then
	
		local sW,sH = w/4.6, h/2
		local sX,sY = w-gap*1.3-sW, h/2-sH/2
		
		surface.SetDrawColor(Color(255,255,255,math.Clamp(scoreboard_alpha,0,70)))
		
		surface.DrawOutlinedRect(sX,sY,sW,sH)
		surface.DrawOutlinedRect(sX-1,sY-1,sW+2,sH+2)
		
		draw.SimpleText(math.random(40) == 1 and "NO DATA" or "Stop it, Slender! by NECROSSIN", "Tahoma_lines23",sX+sW-6,sY+4-23*2-8, Color(255,255,255,scoreboard_alpha), TEXT_ALIGN_RIGHT,TEXT_ALIGN_TOP)
		draw.SimpleText(math.random(40) == 1 and "NO DATA" or "version "..(self.Version or "error"), "Tahoma_lines23",sX+sW-6,sY+4-23-6, Color(255,255,255,scoreboard_alpha), TEXT_ALIGN_RIGHT,TEXT_ALIGN_TOP)
		
		local offsetY = 0
		
		local origin = (EyePos()-ang:Up()*forw-ang:Right()*(h*scale)/2-ang:Forward()*(w*scale)/2):ToScreen()

		-- ============================================================
		-- SCOREBOARD MULTI-SLENDER:
		-- Primero mostrar TODOS los jugadores en TEAM_SLENDER (en rojo)
		-- Luego todos los demas (humanos/specs) en blanco
		-- ============================================================
		local slenderPlayers = {}
		for _, pl in ipairs(player.GetAll()) do
			if pl:Team() == TEAM_SLENDER then
				table.insert(slenderPlayers, pl)
			end
		end

		-- Dibujar slenders (jugadores)
		for _, slender in ipairs(slenderPlayers) do
			local name  = slender:Nick()
			local ping  = slender:Ping() or ""
			local muted = slender:IsMuted()

			draw.SimpleText("[SLENDER] "..name, "Tahoma_lines23", sX+6, sY+4+offsetY, Color(215,15,15,scoreboard_alpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
			draw.SimpleText(ping,                "Tahoma_lines23", sX+sW-6, sY+4+offsetY, Color(215,15,15,scoreboard_alpha), TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
			draw.SimpleText(muted and "MUTED" or "", "Tahoma_lines23", sX+sW-6-45, sY+4+offsetY, Color(215,15,15,scoreboard_alpha), TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)

			local mx, my = gui.MousePos()
			if mx > origin.x+sX and mx < origin.x+sX+sW and my > origin.y+sY+offsetY and my < origin.y+sY+offsetY+25 then
				if input.IsMouseDown(MOUSE_LEFT) and nextclick <= CurTime() then
					slender:SetMuted(!muted)
					nextclick = CurTime() + 1
				end
			end
			offsetY = offsetY + 23 + 6
		end

		-- Dibujar bots slendy (si los hay)
		for _, bot in ipairs(ents.FindByClass("slendy")) do
			if IsValid(bot) then
				draw.SimpleText("[SLENDER] " .. (bot.PrintName or "Slenderman") .. " (BOT)", "Tahoma_lines23", sX+6, sY+4+offsetY, Color(180,10,10,scoreboard_alpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
				offsetY = offsetY + 23 + 6
			end
		end

		-- Separador
		if #slenderPlayers > 0 or #ents.FindByClass("slendy") > 0 then
			surface.SetDrawColor(Color(215,15,15,scoreboard_alpha * 0.5))
			surface.DrawRect(sX+4, sY+4+offsetY, sW-8, 1)
			offsetY = offsetY + 6
		end

		-- Dibujar humanos y specs (todos los que NO son slender)
		for _, pl in ipairs(player.GetAll()) do
			if pl:Team() == TEAM_SLENDER then continue end

			local name  = pl:Nick()
			local ping  = pl:Ping() or ""
			local muted = pl:IsMuted()
			local col   = pl:Team() == TEAM_SPECTATOR and Color(150,150,150,scoreboard_alpha) or Color(255,255,255,scoreboard_alpha)
			local prefix = pl:Team() == TEAM_SPECTATOR and "[SPEC] " or ""

			draw.SimpleText(!pl:Alive() and math.random(30) == 1 and "NO DATA" or prefix..name, "Tahoma_lines23", sX+6, sY+4+offsetY, col, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
			draw.SimpleText(ping,                "Tahoma_lines23", sX+sW-6, sY+4+offsetY, col, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
			draw.SimpleText(muted and "MUTED" or "", "Tahoma_lines23", sX+sW-6-45, sY+4+offsetY, col, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)

			local mx, my = gui.MousePos()
			if mx > origin.x+sX and mx < origin.x+sX+sW and my > origin.y+sY+offsetY and my < origin.y+sY+offsetY+25 then
				if input.IsMouseDown(MOUSE_LEFT) and nextclick <= CurTime() then
					pl:SetMuted(!muted)
					nextclick = CurTime() + 1
				end
			end
			offsetY = offsetY + 23 + 2
		end
		
		draw.SimpleText("Click on squeaky player to mute!", "Tahoma_lines23",sX+4,sY+sH-4, Color(255,255,255,scoreboard_alpha), TEXT_ALIGN_LEFT,TEXT_ALIGN_BOTTOM)
		
		local mx,my = gui.MousePos()
		
		draw.SimpleText("X", "Tahoma_lines23",mx+origin.x,my+origin.y, Color(215,15,15,scoreboard_alpha), TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)
		
		draw.SimpleText("Hold [RIGHT MOUSE BUTTON] to enable mouse cursor", "Tahoma_lines23",w/2,h-gap*1.3, Color(255,255,255,scoreboard_alpha), TEXT_ALIGN_CENTER,TEXT_ALIGN_BOTTOM)
	end
	
	if VotingTime and VotingTime > CurTime() then
	
		local mW,mH = w/7, h/3
		local mX,mY = gap*1.3, h/2-mH/2-25
		
		local offsetY = 0
			
		surface.SetDrawColor(Color(255,255,255,70))
		
		draw.SimpleText("Vote for the next map!", "Tahoma_lines23",mX+6,mY+4, Color(215,15,15,70), TEXT_ALIGN_LEFT,TEXT_ALIGN_TOP)
		
		offsetY = offsetY + 23 + 10
		
		local num = 1
		
		for ind = 1 + 8*(vote_cur_page - 1),math.min(#GAMEMODE.Maps,8*vote_cur_page) do
						
			tbl = GAMEMODE.Maps[ind]
			
			if tbl then
			
				draw.SimpleText(num..".", "Tahoma_lines23",mX+6,mY+4+offsetY, Color(255,255,255,70), TEXT_ALIGN_LEFT,TEXT_ALIGN_TOP)
				draw.SimpleText((tbl.map or "error!").."  ("..(tbl.votes or 0)..")", "Tahoma_lines23",mX+6+30,mY+4+offsetY, Color(255,255,255,70), TEXT_ALIGN_LEFT,TEXT_ALIGN_TOP)
				
				offsetY = offsetY + 23 + 2
				
				num = num + 1
			end
		end
		
		if voting_get_max_pages() > 1 then
			
			offsetY = offsetY + 23*2 + 2
			
			if vote_cur_page > 1 then
				draw.SimpleText("9.", "Tahoma_lines23",mX+6,mY+4+offsetY, Color(255,255,255,70), TEXT_ALIGN_LEFT,TEXT_ALIGN_TOP)
				draw.SimpleText("Previous page", "Tahoma_lines23",mX+6+30,mY+4+offsetY, Color(255,255,255,70), TEXT_ALIGN_LEFT,TEXT_ALIGN_TOP)
				offsetY = offsetY + 23 + 2
			end
			
			if vote_cur_page < voting_get_max_pages() then
				draw.SimpleText("0.", "Tahoma_lines23",mX+6,mY+4+offsetY, Color(255,255,255,70), TEXT_ALIGN_LEFT,TEXT_ALIGN_TOP)
				draw.SimpleText("Next page", "Tahoma_lines23",mX+6+30,mY+4+offsetY, Color(255,255,255,70), TEXT_ALIGN_LEFT,TEXT_ALIGN_TOP)
			end
			
		end
		
	end
	
	-- FIX BUG1: screenblackout removido de aqui (estaba dentro de cam.Start3D2D,
	-- lo que causaba que el rect negro siguiera a la camara al sacudirla).
	-- Ahora se dibuja en HUDPaintBackground (espacio 2D puro).
	
	cam.IgnoreZ(false)
	cam.End3D2D()
	
	cam.End3D()
	
	
end

--For some reason when you have flashlight on - some props will be drawn over the hud, no matter what
GM.PostDrawOpaqueRenderables = GM.PreDrawOpaqueRenderables


local slender = NULL
local distortamount = 0

local staticsound = Sound("camera_static/static.wav")
local staticloop

local SpazzSounds = {
	[1] = {min = 401, max = 600, snd = { Sound("camera_static/single1.wav"), Sound("camera_static/single2.wav"), Sound("camera_static/single5.wav") } },
	[2] = {min = 201, max = 400, snd = { Sound("camera_static/single4.wav"),  Sound("camera_static/single6.wav") } },--Sound("camera_static/single3.wav"),
	[3] = {min = 0, max = 200, snd = { Sound("camera_static/single_big1.wav"), Sound("camera_static/single_big2.wav"), Sound("camera_static/single_big3.wav") } },
}

local closeup_sound = Sound("camera_static/closeup_short.wav")

local nextsoundspazz = 0
local spazzplayed = false

--TODO: Remove this blur thingy
local blur = {x = 0, y = 0, f = 0, spin = 0, time = 0}

function MakeBlur(x,y,f,spin,time)
		
	blur.x = x or 0
	blur.y = y or 0
	blur.f = f or 0
	blur.spin = spin or 0
	
	blur.time = CurTime() + time or 0
	
end

function GM:HUDPaintBackground()

	local MySelf = LocalPlayer()
	if not IsValid(MySelf) or not MySelf.IsSlenderman then return end
	local w, h   = ScrW(), ScrH()

	if not staticloop then
		staticloop = CreateSound(MySelf, staticsound)
	end

	local ToWatch = IsValid(MySelf:GetObserverTarget())
		and MySelf:GetObserverTarget():IsPlayer()
		and MySelf:GetObserverTarget():Team() == TEAM_HUMENS
		and MySelf:GetObserverTarget()
		or MySelf

	local addstatic = 0
	local staticX, staticY = w/2, h/2

	-- Estatica por salud baja
	local am = math.Clamp(ToWatch:Health() / 100, 0, 1)
	if am <= 0.3 and am > 0 then
		addstatic = math.Clamp(0.5 - am, 0, 0.5)
	end

	-- ============================================================
	-- MULTI-SLENDER: iterar sobre TODOS los slenders activos
	-- Cada uno contribuye independientemente a la estatica.
	-- Se toma el maximo (el slender mas cercano manda).
	-- ============================================================
	local slenders = GetAllSlenders()

	for _, slenderEnt in ipairs(slenders) do
		if not IsValid(slenderEnt) then continue end

		-- Determinar visibilidad individual de cada slender
		local visible = true
		if slenderEnt:IsPlayer() then
			local wep = IsValid(slenderEnt:GetActiveWeapon())
				and slenderEnt:GetActiveWeapon():GetClass() == "slenderman"
				and slenderEnt:GetActiveWeapon()
			if wep and wep.IsVisible then
				visible = wep:IsVisible()
			end
		end
		-- FIX BUG2: si el slenderEnt es el propio LocalPlayer, la distancia
		-- seria 0 y la contribution 1 (estatica maxima). Lo excluimos.
		if slenderEnt == ToWatch then continue end

		-- Los bots slendy siempre son "visibles" para el calculo de estatica

		if not visible then continue end
		if not ToWatch:Alive() then continue end

		local distVec   = ToWatch:GetPos() - slenderEnt:GetPos()
		local dist      = distVec:Length()
		local facingDot = ToWatch:SyncAngles():Forward():Dot(-distVec:GetNormal())
		local canSee    = TrueVisible(EyePos(), slenderEnt:NearestPoint(EyePos()), ToWatch)

		local inRange = (dist <= 650 and facingDot < -0.3 and canSee) or dist <= 100

		if inRange then
			local contribution = math.Clamp(((650 - dist) / 650) ^ (1/1.1), 0, 1)

			-- Solo actualizar posicion y sonido del slender MAS CERCANO (mayor contribution)
			if contribution > addstatic then
				addstatic = contribution

				local pos = (slenderEnt:GetPos() + vector_up * 60):ToScreen()
				if pos.x > 110 and pos.x < w-110 and pos.y > 110 and pos.y < h-110 then
					staticX, staticY = pos.x, pos.y

					if not spazzplayed then
						local toplay = nil
						for _ = 1, #SpazzSounds do
							local tbl = SpazzSounds[_]
							if dist <= tbl.max and dist >= tbl.min then
								toplay   = tbl.snd and tbl.snd[math.random(1, #tbl.snd)]
								addstatic = _ / 3
								break
							end
						end
						if toplay and ToWatch:Health() > 1 then
							local pitch = math.random(90, 105)
							LocalPlayer():EmitSound(toplay, 150, pitch, 1)
							LocalPlayer():EmitSound(toplay, 0,   pitch, 1)
							LocalPlayer():EmitSound(toplay, 0,   pitch, 1)
							spazzplayed      = true
							nextsoundspazz   = CurTime() + math.random(5, 7)
						end
					end
				else
					if nextsoundspazz <= CurTime() then
						spazzplayed    = false
						nextsoundspazz = CurTime() + 10
					end
				end
			end
		end
	end
	-- ============================================================

	if GAMEMODE.CloseupTime and GAMEMODE.CloseupTime + 3 > CurTime() then
		local l = math.Clamp((CurTime() - GAMEMODE.CloseupTime) / 3, 0, 1)
		addstatic = math.max(addstatic, 0.5 * l)
	end

	local nodistort = false
	if screenblackout and screenblackout >= CurTime() then
		addstatic = 3
		nodistort = true
	end

	staticamount  = math.Approach(staticamount, addstatic, FrameTime() / 2)
	local adddistort = math.Rand(-0.09, 0.09) * staticamount
	distortamount = math.Approach(math.Clamp(distortamount, -0.09, 0.09), adddistort, FrameTime() * 10)

	if staticloop then
		staticloop:PlayEx(staticamount ^ 1.1, math.Rand(75, 145))
	end

	-- FIX: distortions removido (strider_pinch_dudv reemplazado por filmgrain 2D)

	-- ============================================================
	-- DBG STATIC: reportar valores exactos de estática cada 0.5s
	-- cuando staticamount > 0.1, para atrapar el negro
	-- ============================================================
	do
		local cv = GetConVar("sl_dbg_blackout")
		if cv and cv:GetBool() and staticamount > 0.1 then
			local _now = CurTime()
			if not _dbg_static_lastlog then _dbg_static_lastlog = 0 end
			if _now - _dbg_static_lastlog >= 0.5 then
				_dbg_static_lastlog = _now
				local lp = LocalPlayer()
				print(string.format(
					"[SL-DBG][Static] FIXED: filmgrain | staticamount=%.3f addstatic=%.3f nodistort=%s | alpha_global=%.0f alpha_focal=%.0f | Team=%s Alive=%s",
					staticamount, addstatic, tostring(nodistort),
					staticamount * 80 * 0.4,
					staticamount * 80 * 0.7,
					tostring(IsValid(lp) and lp:Team() or "?"),
					tostring(IsValid(lp) and lp:Alive() or "?")
				))
			end
		end
	end
	-- ============================================================

	-- FIX BUG1-ESTATICA: el material "effects/strider_pinch_dudv" (lente de refraccion)
	-- con DX95 oscurece/ennegrece la pantalla completamente incluso con refractamount bajo.
	-- Se reemplaza por filmgrain 2D puro en ambos casos (DX>81 y DX<=81).
	-- Alpha escalado a staticamount*80 para que sea visible pero no negro opaco.
	if staticamount > 0 and not nodistort then
		surface.SetTexture(static)
		-- Dos pasadas: una centrada en el slender (efecto focal) y una global
		local alpha = math.Clamp(staticamount * 80, 0, 200)
		-- Pasada global de filmgrain
		surface.SetDrawColor(Color(255, 255, 255, alpha * 0.4))
		for x = 0, w, 1024 do
			for y = 0, h, 512 do
				surface.DrawTexturedRect(x, y, 1024, 512)
			end
		end
		-- Pasada focal (mas intensa cerca de donde está el slender)
		if staticamount > 0.2 then
			surface.SetDrawColor(Color(255, 255, 255, alpha * 0.7))
			local fSize = math.Clamp(staticamount * 2, 0.5, 1.5)
			surface.DrawTexturedRect(
				staticX - (w * fSize) / 2 + math.Rand(-8, 8),
				staticY - (h * fSize) / 2 + math.Rand(-8, 8),
				w * fSize, h * fSize
			)
		end
	end

	if LocalPlayer():Team() ~= TEAM_SLENDER then
		DrawBloom(0.03, 0.75, 6, 0, 1, 1, 47/255, 196/255, 255/255)
	end
end

-- ============================================================
-- FIX BUG1: El blackout se dibuja aqui, en HUDPaint puro (espacio 2D,
-- sin ningun cam.Start3D/Start3D2D activo, sin guards de equipo).
-- Antes estaba dentro de cam.Start3D2D() en PreDrawOpaqueRenderables
-- (seguia la camara) y ademas dentro de HUDPaintBackground que tiene
-- un guard "if not IsSlenderman then return end" (no se dibujaba para humanos).
-- ============================================================
local _dbg_blackout_was_active = false
local _dbg_blackout_lastlog    = 0

hook.Add("HUDPaint", "SL_ScreenBlackout", function()
	if not IsValid(LocalPlayer()) then return end

	local w, h = ScrW(), ScrH()
	local active = screenblackout and screenblackout >= CurTime()

	-- Debug: log cada vez que cambia de estado
	if active ~= _dbg_blackout_was_active then
		_dbg_blackout_was_active = active
		if active then
			DBG_BO(string.format(
				"ACTIVADO | expira en %.2fs | Team=%s | Alive=%s",
				screenblackout - CurTime(),
				tostring(LocalPlayer():Team()),
				tostring(LocalPlayer():Alive())
			))
		else
			DBG_BO("DESACTIVADO (expiro o fue reseteado)")
		end
	end

	-- Debug: log estado cada 0.5s mientras activo
	if active and CurTime() - _dbg_blackout_lastlog >= 0.5 then
		_dbg_blackout_lastlog = CurTime()
		DBG_BO(string.format(
			"  activo | tiempo restante=%.2fs | Team=%s | Alive=%s | EyeAng=%.0f/%.0f",
			screenblackout - CurTime(),
			tostring(LocalPlayer():Team()),
			tostring(LocalPlayer():Alive()),
			EyeAngles().p, EyeAngles().y
		))
	end

	if not active then return end

	surface.SetDrawColor(Color(0, 0, 0, 255))
	surface.DrawRect(0, 0, w, h)
	surface.SetTexture(static)
	surface.SetDrawColor(Color(255, 255, 255, 15))
	surface.DrawTexturedRect(0, 0, w, h)
	draw.SimpleText("The tape ends there", "Tahoma_lines80", w/2, h/2, Color(255,255,255,100), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end)

-- ============================================================
-- FIX BUG1b: Resetear screenblackout cuando el jugador spawna de nuevo.
-- Sin esto, si el jugador respawna antes de que expiren los 5s del BlackOut,
-- la pantalla sigue negra aunque ya este vivo y jugando.
-- ============================================================
hook.Add("InitPostEntity", "SL_ResetBlackoutOnSpawn", function()
	DBG_BO(string.format(
		"InitPostEntity -> reseteando screenblackout (era=%.2f, CurTime=%.2f)",
		screenblackout or 0, CurTime()
	))
	screenblackout = 0
end)

-- Tambien resetear al cambiar de equipo (nueva ronda o respawn)
-- Detectamos cuando el jugador pasa de muerto/spec a vivo
local _dbg_wasAlive = false
hook.Add("Think", "SL_ResetBlackoutOnRespawn", function()
	if not IsValid(LocalPlayer()) then return end
	local isAlive = LocalPlayer():Alive() and LocalPlayer():Team() ~= TEAM_SPECTATOR
	if isAlive and not _dbg_wasAlive then
		-- Acaba de respawnear
		if screenblackout and screenblackout > CurTime() then
			DBG_BO(string.format(
				"Respawn detectado -> reseteando screenblackout (%.2fs restantes)",
				screenblackout - CurTime()
			))
			screenblackout = 0
		end
	end
	_dbg_wasAlive = isAlive
end)

hook.Add("AdjustMouseSensitivity", "DontLook", function(default_sensitivity)
	local _lp = LocalPlayer()
	if IsValid(_lp) and _lp.IsSlenderman and _lp:Alive() and _lp:Team() == TEAM_HUMENS and staticamount and staticamount > 0 then
		return math.Clamp( 1 - staticamount, 0.4,1)
	end
end)

local blur_am = 0
local function GetMotionBlurValues( x, y, fwd, spin )

	local add_am = 0
	
	if blur.time >= CurTime() then
		add_am = 1
	end
	
	blur_am = math.Approach ( blur_am, add_am, 0.001 )

	return x,y,blur.f*blur_am, spin+blur.spin*blur_am
end
--hook.Add( "GetMotionBlurValues", "SlenderBlur", GetMotionBlurValues )


local NotToDraw = { "CHudHealth","CHudBattery", "CHudSecondaryAmmo","CHudAmmo","CHudCrosshair","CHudVoiceStatus"}
hook.Add("HUDShouldDraw","HideDef",function(name)
	for k,v in pairs(NotToDraw) do
		if (v == name) then 
			return false
		end
	end
end)

function GM:PlayerBindPress(ply, bind, pressed)

	if bind and ply:Team() ~= TEAM_SPECTATOR then
		CurrentAFKTime = CurTime() + AFKTime
	end

	if string.find ( bind, "invnext" ) then
		
		local wep = IsValid(ply:GetActiveWeapon()) and ply:GetActiveWeapon():GetClass() == "camera" and ply:GetActiveWeapon()
		
		if wep and wep.Zoom then
			wep.Zoom = math.Clamp(wep.Zoom-2,0,40)
		end
		
		return true
	end
	
	if string.find ( bind, "invprev" ) then
		
		local wep = IsValid(ply:GetActiveWeapon()) and ply:GetActiveWeapon():GetClass() == "camera" and ply:GetActiveWeapon()
		
		if wep and wep.Zoom then
			wep.Zoom = math.Clamp(wep.Zoom+2,0,40)
		end
		
		return true
	end
	
	if string.find ( bind, "+forward" ) or string.find ( bind, "+back" ) or string.find ( bind, "+moveleft" ) or string.find ( bind, "+moveright" ) or string.find ( bind, "+jump" ) then
		
		local wep = IsValid(ply:GetActiveWeapon()) and ply:GetActiveWeapon():GetClass() == "slenderman" and ply:GetActiveWeapon()
		
		if string.find ( bind, "+jump" ) then
			if wep and wep.FreezeMovement and wep.IsVisible then
				return wep:FreezeMovement() or wep:IsVisible()
			end
		end
		
		if wep and wep.FreezeMovement then
			return wep:FreezeMovement()
		end
	end
	
	if ply:Team() == TEAM_HUMENS and ply:Alive() and string.find ( bind, "+speed" ) then
		return nextsprint and nextsprint >= CurTime() or CurrentSprint and CurrentSprint == 0
	end
	
	if ply:Team() == TEAM_HUMENS and (string.find ( bind, "say_team" ) or string.find ( bind, "messagemode2" )) then
		return true
	end
	
	if ply:Team() == TEAM_SPECTATOR and ((string.find ( bind, "say" ) and not string.find ( bind, "say_team" )) or (string.find ( bind, "messagemode" ) and not string.find ( bind, "messagemode2" ))) then
		return true
	end

end

local function AddSlenderFog()

	render.FogMode( 1 ) 
	render.FogStart( 0 )
	render.FogEnd( 10000  )
	render.FogMaxDensity( 0.9 )

	
	render.FogColor( 1 * 255, 0.1 * 255, 0.1 * 255 )

	return true

end

local function AddSlenderFogSkybox(skyboxscale)

	render.FogMode( 1 ) 
	render.FogStart( 0*skyboxscale )
	render.FogEnd( 10000*skyboxscale  )
	render.FogMaxDensity( 0.9 )

	
	render.FogColor( 1 * 255, 0.1 * 255, 0.1 * 255 )

	return true

end

local function AddNightFog()

	render.FogMode( 1 ) 
	render.FogStart( 0 )
	render.FogEnd( 650  )
	render.FogMaxDensity( 1 )

	
	render.FogColor( 0.0 * 255, 0.0 * 255, 0.0 * 255 )

	return true

end

local function AddNightFogSkybox(skyboxscale)

	render.FogMode( 1 ) 
	render.FogStart( 0*skyboxscale )
	render.FogEnd( 650*skyboxscale  )
	render.FogMaxDensity( 1 )

	
	render.FogColor( 0.0 * 255, 0.0 * 255, 0.0 * 255 )

	return true

end

local drawfog = false
local drawnight = false

hook.Add("Think","SlenderFog",function()
	
	local _lp = LocalPlayer()
	if not IsValid(_lp) or not _lp.IsSlenderman then return end
	if _lp:IsSlenderman() then
		if drawnight then
			hook.Remove( "SetupWorldFog","AddNightFog" )
			hook.Remove( "SetupSkyboxFog","AddNightFogSkybox" )
			drawnight = false
		end
		if not drawfog then
			hook.Add( "SetupWorldFog","AddSlenderFog", AddSlenderFog )
			hook.Add( "SetupSkyboxFog","AddSlenderFogSkybox", AddSlenderFogSkybox )
			drawfog = true
		end
	else
		if drawfog then
			hook.Remove( "SetupWorldFog","AddSlenderFog" )
			hook.Remove( "SetupSkyboxFog","AddSlenderFogSkybox" )
			drawfog = false
		end
		if GAMEMODE:IsNight() and not drawnight then
			hook.Add( "SetupWorldFog","AddNightFog", AddNightFog )
			hook.Add( "SetupSkyboxFog","AddNightFogSkybox", AddNightFogSkybox )
			drawnight = true
		end
	end
	
end)

-- ============================================================
-- FIX BUG3: Vision nocturna para el slender
-- El slender ve en la oscuridad mediante un DynamicLight personal
-- grande y suave que ilumina el area alrededor suyo.
-- Se activa solo cuando el jugador es TEAM_SLENDER y esta vivo.
-- ============================================================
hook.Add("Think", "SlenderNightVision", function()
	local lp = LocalPlayer()
	if not IsValid(lp) then return end
	if not lp.IsSlenderman then return end

	if lp:Team() == TEAM_SLENDER and lp:Alive() then
		local dl = DynamicLight(lp:EntIndex())
		if dl then
			dl.Pos       = lp:GetPos() + Vector(0, 0, 50)
			dl.r         = 220
			dl.g         = 220
			dl.b         = 220
			dl.Brightness = 1.2
			dl.Size      = 800
			dl.Decay     = 800
			dl.DieTime   = CurTime() + 0.05
			dl.Style     = 0
		end
	end
end)


local drawbody = false
local mat = Material( "models/shiny" )
local vector_down = vector_up * -1

function GM:PrePlayerDraw(pl)
	
	local _lp2 = LocalPlayer()
	if IsValid(_lp2) and _lp2.IsSlenderman and _lp2:IsSlenderman() and pl:Team() == TEAM_HUMENS then
		colormodulation = true
		local health = pl:Health() / 100
		cam.IgnoreZ(true)
		render.SuppressEngineLighting( true )
		render.SetColorModulation(1 - health, health, 0)
		render.ModelMaterialOverride( mat )
	end
	if LocalPlayer() == pl and pl:Team() == TEAM_HUMENS and pl:Alive() then
		drawbody = true
		render.EnableClipping( true )
		render.PushCustomClipPlane( vector_down, vector_down:Dot( EyePos() + vector_down*7.5 ) )
	end
end

function GM:PostPlayerDraw(pl)
	if colormodulation then
		render.ModelMaterialOverride()
		render.SetColorModulation(1,1,1)
		render.SuppressEngineLighting( false )
		cam.IgnoreZ(false)
		colormodulation = false
	end
	if drawbody then
		render.PopCustomClipPlane()
		render.EnableClipping( false )
		drawbody = false
	end
end


function GM:CalcView( pl, origin, angles, fov, znear, zfar )
	
	if pl:Team() == TEAM_HUMENS and pl:Alive() then
		
		local att = pl:GetAttachment(pl:LookupAttachment("eyes"))
			
		if att then
		
			angles.pitch = math.Clamp(angles.pitch+att.Ang.pitch*0.65,-90,90)
			angles.roll = att.Ang.roll*0.4
		
			return {origin = att.Pos, angles = angles, drawviewer = true}

		end
	end
	
	return self.BaseClass.CalcView(self, pl, origin, angles, fov, znear, zfar)
end



local function CloseupCalcView(pl, origin, angles, fov, znear, zfar)

	if GAMEMODE.CloseupTime and GAMEMODE.CloseupTime + 3 > CurTime()then
	
		local topos, toang
		
		-- Usar el primer slender valido de la lista
		local slenders = GetAllSlenders()
		local slender = #slenders > 0 and slenders[1] or NULL
		
		if IsValid(slender) then
			local bone = slender:LookupBone("ValveBiped.Bip01_Head1")
			if bone then
				local pos,ang = slender:GetBonePosition(bone)
				
				if pos and ang then
					pos = pos+ang:Right() * 20+ang:Forward()*3
					ang.p = ang.p + 70
					ang.y = ang.y + 180
					ang.r = ang.r - 90
					
					topos, toang = pos, ang
				end	
			end
		end
		
		if topos and toang then
			local l = math.Clamp((CurTime() - GAMEMODE.CloseupTime)/0.22, 0, 1)
			return {origin = LerpVector( l, origin, topos ), angles = LerpAngle( l, angles, toang )}
		end

		return
	end

	hook.Remove("CalcView", "CloseupCalcView")
	
	BlackOut( 5 )
	
end

function ShowCloseup()
	
	GAMEMODE.CloseupTime = CurTime()
	
	LocalPlayer():EmitSound(closeup_sound,0,100,1)
	LocalPlayer():EmitSound(closeup_sound,0,100,1)
	
	hook.Add("CalcView", "CloseupCalcView", CloseupCalcView)
	
end

function GM:RenderScreenspaceEffects()

end

function GM:ScoreboardShow()

end

function GM:ScoreboardHide()

end

hook.Add("OnPlayerChat","Chat Radius",function( player, strText, bTeamOnly, bPlayerIsDead )
	
	if IsValid(LocalPlayer()) and LocalPlayer():Team() ~= TEAM_HUMENS then return false end
	
	if IsValid(player) and player:Team() == TEAM_HUMENS then
		local distance = LocalPlayer():GetPos():Distance(player:GetPos())
		return distance >= 800
	end
	
end)

net.Receive( "InitialSpawn", function( len )
	
	if !IsValid(LocalPlayer()) then 
		checked_first_initial = false
		return 
	end
		
	GAMEMODE:InitialSpawn()
	
end)


function ShowVotingMenu( time )
	
	VotingTime = CurTime() + (time or 15)
	
end


--TODO: Add support for multiple rtv pages on 0 button
local inputs = {
	[KEY_1] = 1, [KEY_2] = 2, [KEY_3] = 3, [KEY_4] = 4, [KEY_5] = 5, [KEY_6] = 6, [KEY_7] = 7, [KEY_8] = 8,
}

local button_delay = 0

function GM:CheckVoting()
	
	if VotingTime <= CurTime() then return end
	
	if button_delay <= CurTime() then
		--prev
		if input.IsKeyDown( KEY_9 ) and vote_cur_page > 1 then
			vote_cur_page = math.Clamp( vote_cur_page - 1, 1, voting_get_max_pages() )
			surface.PlaySound("UI/hint.wav")
			button_delay = CurTime() + 0.5
		end
		--next
		if input.IsKeyDown( KEY_0 ) and vote_cur_page < voting_get_max_pages() then
			vote_cur_page = math.Clamp( vote_cur_page + 1, 1, voting_get_max_pages() )
			surface.PlaySound("UI/hint.wav")
			button_delay = CurTime() + 0.5
		end
	
	end
	
	for key, ind in pairs(inputs) do
		if input.IsKeyDown( key ) and GAMEMODE.Maps[ind+8*(vote_cur_page-1)] and not Voted then
			RunConsoleCommand("vote_map",tostring(ind+8*(vote_cur_page-1)))
			Voted = true
			break
		end	
	end
	
end


util.PrecacheSound("UI/hint.wav")
util.PrecacheSound("buttons/button14.wav")

net.Receive( "UpdateVotes", function( len )
	
	if !IsValid(LocalPlayer()) then return end
	
	local vote = net.ReadInt( 32 )
	
	if GAMEMODE.Maps[vote] then
		GAMEMODE.Maps[vote].votes = GAMEMODE.Maps[vote].votes + 1
		surface.PlaySound("UI/hint.wav")
	end
	
end)

net.Receive( "UpdateMaps", function( len )

	local tbl = net.ReadTable()
	if tbl then
		GAMEMODE.Maps = table.Copy( tbl )
	end
	
end)

function GM:IsNight()
	return GetGlobalBool("night")
end

-- ============================================================
-- HALOS PARA LAS NOTAS
-- ============================================================
hook.Add("PreDrawHalos", "SlenderPageHalos", function()
	local client = LocalPlayer()
	if not IsValid(client) then return end
	if client:Team() ~= TEAM_HUMENS then return end
	if not client:Alive() then return end

	local pages = {}
	for k, v in pairs(ents.FindByClass("page")) do
		if IsValid(v) then
			table.insert(pages, v)
		end
	end

	if #pages > 0 then
		halo.Add(pages, Color(255, 230, 50), 6, 6, 4, true, false)
	end
end)