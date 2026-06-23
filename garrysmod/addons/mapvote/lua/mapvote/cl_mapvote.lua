
PMapVote.Addons = {}
PMapVote.Gamemodes = {}
PMapVote.Config = {}
PMapVote.MapPreviewHierarchy = {}
PMapVote.GamemodeVoteCompleted = false
--PMapVote.MapReported = false
PMapVote.HasVoted = false

PMapVote.MapStatistics = {}
PMapVote.GamemodeStatistics = {}

PMapVote.GamemodeRating = nil
PMapVote.MapRating = nil

PMapVote.ReceivedRatings = {}
PMapVote.MapThumbnailCache = {}
PMapVote.GamemodeThumbnailCache = {}
PMapVote.LangPanel = nil
PMapVote.RatingPanelLink = nil
PMapVote.ButtonImageCounter = 0

CreateClientConVar( "mapvote_language", "english", true, true, "Set the language for the MapVote menu")

if not file.Exists("maps/thumbs", "DATA") then
	file.CreateDir("maps/thumbs")
end
PMapVote.Localization = {
	
	english = { -- English
		["timer"] = "seconds",
		["randombutton"] = "RANDOM",
		["extendbutton"] = "EXTEND CURRENT MAP",
		["replaybutton"] = "REPLAY MAP AND GM",
		["ratingpanel1"] = "Do you like this",
		["ratingPanel2"] = "Rating sent!",
		["ratingPanel3"] = "gamemode",
		["ratingPanel4"] = "map",
		["sandbox_countdown1"] = "Map Change in",
		["sandbox_countdown2"] = "seconds. Save your stuff before it's too late!",
		["mapvote_cooldown1"] = "MapVote cancelled. A recent MapVote has been unsuccessful. You can start a new one in",
		["MapVote Starting in"] = "MapVote Starting in",
		["seconds"] = "seconds"
	},
	
	chinese = { -- Chinese (Simplified)
		["timer"] = "秒",
		["randombutton"] = "随机",
		["extendbutton"] = "延长当前地图",
		["replaybutton"] = "重播地图和GM",
		["ratingpanel1"] = "您如何评价此",
		["ratingPanel2"] = "评分已发送！",
		["ratingPanel3"] = "游戏模式",
		["ratingPanel4"] = "地图",
		["sandbox_countdown1"] = "地图更换倒计时",
		["sandbox_countdown2"] = "秒内。请尽快保存您的物品！",
		["mapvote_cooldown1"] = "地图投票已取消。最近的一次投票未成功。您可以在以下时间后重新开始",
		["MapVote Starting in"] = "地图投票将在以下时间开始",
		["seconds"] = "秒"
	},

	japanese = { -- Japanese
		["timer"] = "秒",
		["randombutton"] = "ランダム",
		["extendbutton"] = "現在のマップを延長",
		["replaybutton"] = "マップとGMをリプレイ",
		["ratingpanel1"] = "この",
		["ratingPanel2"] = "評価が送信されました！",
		["ratingPanel3"] = "ゲームモード",
		["ratingPanel4"] = "マップ",
		["sandbox_countdown1"] = "マップ変更まであと",
		["sandbox_countdown2"] = "秒です。遅くなる前に保存してください！",
		["mapvote_cooldown1"] = "マップ投票がキャンセルされました。最近の投票は失敗しました。再開まで：",
		["MapVote Starting in"] = "マップ投票が開始されます：",
		["seconds"] = "秒"
	},

	korean = { -- Korean
		["timer"] = "초",
		["randombutton"] = "무작위",
		["extendbutton"] = "현재 맵 연장",
		["replaybutton"] = "맵과 GM 다시 재생",
		["ratingpanel1"] = "이",
		["ratingPanel2"] = "평가가 전송되었습니다!",
		["ratingPanel3"] = "게임 모드",
		["ratingPanel4"] = "맵",
		["sandbox_countdown1"] = "맵 변경까지",
		["sandbox_countdown2"] = "초 남았습니다. 너무 늦기 전에 저장하세요!",
		["mapvote_cooldown1"] = "맵 투표가 취소되었습니다. 최근의 투표가 실패했습니다. 다시 시작까지:",
		["MapVote Starting in"] = "맵 투표 시작까지:",
		["seconds"] = "초"
	},

	german = { -- German
		["timer"] = "Sekunden",
		["randombutton"] = "ZUFÄLLIG",
		["extendbutton"] = "AKTUELLE MAP VERLÄNGERN",
		["replaybutton"] = "MAP UND GM WIEDERHOLEN",
		["ratingpanel1"] = "Wie bewertest du diesen",
		["ratingPanel2"] = "Bewertung gesendet!",
		["ratingPanel3"] = "Spielmodus",
		["ratingPanel4"] = "Map",
		["sandbox_countdown1"] = "Kartenwechsel in",
		["sandbox_countdown2"] = "Sekunden. Speichere deine Sachen, bevor es zu spät ist!",
		["mapvote_cooldown1"] = "MapVote abgebrochen. Eine kürzliche Abstimmung war nicht erfolgreich. Du kannst in folgendem Zeitraum eine neue starten",
		["MapVote Starting in"] = "MapVote startet in",
		["seconds"] = "Sekunden"
	},

	spanish = { -- Spanish
		["timer"] = "segundos",
		["randombutton"] = "ALEATORIO",
		["extendbutton"] = "EXTENDER MAPA ACTUAL",
		["replaybutton"] = "REPETIR MAPA Y GM",
		["ratingpanel1"] = "¿Cómo calificas este",
		["ratingPanel2"] = "¡Calificación enviada!",
		["ratingPanel3"] = "modo de juego",
		["ratingPanel4"] = "mapa",
		["sandbox_countdown1"] = "Cambio de mapa en",
		["sandbox_countdown2"] = "segundos. ¡Guarda tus cosas antes de que sea demasiado tarde!",
		["mapvote_cooldown1"] = "MapVote cancelado. Una votación reciente falló. Puedes iniciar otra en",
		["MapVote Starting in"] = "MapVote comenzará en",
		["seconds"] = "segundos"
	},

	french = { -- French
		["timer"] = "secondes",
		["randombutton"] = "ALÉATOIRE",
		["extendbutton"] = "PROLONGER LA CARTE ACTUELLE",
		["replaybutton"] = "REJOUER LA CARTE ET LE GM",
		["ratingpanel1"] = "Quelle note donnes-tu à ce",
		["ratingPanel2"] = "Évaluation envoyée !",
		["ratingPanel3"] = "mode de jeu",
		["ratingPanel4"] = "carte",
		["sandbox_countdown1"] = "Changement de carte dans",
		["sandbox_countdown2"] = "secondes. Sauvegarde tes affaires avant qu’il ne soit trop tard !",
		["mapvote_cooldown1"] = "MapVote annulé. Une précédente tentative a échoué. Vous pouvez en lancer une nouvelle dans",
		["MapVote Starting in"] = "MapVote commence dans",
		["seconds"] = "secondes"
	},

	italian = { -- Italian
		["timer"] = "secondi",
		["randombutton"] = "CASUALE",
		["extendbutton"] = "ESTENDI MAPPA ATTUALE",
		["replaybutton"] = "RIPETI MAPPA E GM",
		["ratingpanel1"] = "Che voto dai a questa",
		["ratingPanel2"] = "Valutazione inviata!",
		["ratingPanel3"] = "modalità di gioco",
		["ratingPanel4"] = "mappa",
		["sandbox_countdown1"] = "Cambio mappa tra",
		["sandbox_countdown2"] = "secondi. Salva i tuoi oggetti prima che sia troppo tardi!",
		["mapvote_cooldown1"] = "MapVote annullato. Un recente voto non ha avuto successo. Puoi iniziarne uno nuovo tra",
		["MapVote Starting in"] = "MapVote inizierà tra",
		["seconds"] = "secondi"
	},

	norwegian = { -- Norwegian
		["timer"] = "sekunder",
		["randombutton"] = "TILFELDIG",
		["extendbutton"] = "FORLENG NÅVÆRENDE KART",
		["replaybutton"] = "SPILL KART OG GM PÅ NYTT",
		["ratingpanel1"] = "Hvordan vurderer du denne",
		["ratingPanel2"] = "Vurdering sendt!",
		["ratingPanel3"] = "spillmodusen",
		["ratingPanel4"] = "kartet",
		["sandbox_countdown1"] = "Kartbytte om",
		["sandbox_countdown2"] = "sekunder. Lagre tingene dine før det er for sent!",
		["mapvote_cooldown1"] = "MapVote avbrutt. En nylig MapVote mislyktes. Du kan starte en ny om",
		["MapVote Starting in"] = "MapVote starter om",
		["seconds"] = "sekunder"
	},

	russian = { -- Russian
		["timer"] = "секунд",
		["randombutton"] = "СЛУЧАЙНО",
		["extendbutton"] = "ПРОДЛИТЬ ТЕКУЩУЮ КАРТУ",
		["replaybutton"] = "ПОВТОРИТЬ КАРТУ И GM",
		["ratingpanel1"] = "Как вы оцениваете этот",
		["ratingPanel2"] = "Оценка отправлена!",
		["ratingPanel3"] = "режим игры",
		["ratingPanel4"] = "карту",
		["sandbox_countdown1"] = "Смена карты через",
		["sandbox_countdown2"] = "секунд. Сохраните свои вещи, пока не стало слишком поздно!",
		["mapvote_cooldown1"] = "Голосование отменено. Предыдущее голосование было неудачным. Вы можете начать новое через",
		["MapVote Starting in"] = "Голосование начнётся через",
		["seconds"] = "секунд"
	},

	swedish = { -- Swedish
		["timer"] = "sekunder",
		["randombutton"] = "SLUMP",
		["extendbutton"] = "FÖRLÄNG NUVARANDE KARTA",
		["replaybutton"] = "SPELA OM KARTA OCH GM",
		["ratingpanel1"] = "Hur betygsätter du detta",
		["ratingPanel2"] = "Betyg skickat!",
		["ratingPanel3"] = "spelläge",
		["ratingPanel4"] = "karta",
		["sandbox_countdown1"] = "Kartbyte om",
		["sandbox_countdown2"] = "sekunder. Spara dina saker innan det är för sent!",
		["mapvote_cooldown1"] = "MapVote avbröts. Ett nyligen försök misslyckades. Du kan starta ett nytt om",
		["MapVote Starting in"] = "MapVote börjar om",
		["seconds"] = "sekunder"
	},

	turkish = { -- Turkish
		["timer"] = "saniye",
		["randombutton"] = "RASTGELE",
		["extendbutton"] = "GEÇERLİ HARİTAYI UZAT",
		["replaybutton"] = "HARİTAYI VE GM'Yİ TEKRARLA",
		["ratingpanel1"] = "Bu",
		["ratingPanel2"] = "Değerlendirme gönderildi!",
		["ratingPanel3"] = "oyun modu",
		["ratingPanel4"] = "harita",
		["sandbox_countdown1"] = "Harita değişimi",
		["sandbox_countdown2"] = "saniye içinde. Çok geç olmadan eşyalarınızı kaydedin!",
		["mapvote_cooldown1"] = "MapVote iptal edildi. Son MapVote başarısız oldu. Şu sürede yenisini başlatabilirsiniz",
		["MapVote Starting in"] = "MapVote şu sürede başlayacak",
		["seconds"] = "saniye"
	}


}

local defaultMapPreviewHierarchy = {
	{["directory"] = "maps/thumb/",["path"] = "GAME"},
	{["directory"] = "maps/",["path"] = "GAME"},
	{["directory"] = "mapicon/",["path"] = "DATA"},
	{["directory"] = "maps/thumbs/",["path"] = "DATA"}
}

CreateConVar( "mapvote_LayoutMenu", 1, FCVAR_ARCHIVE )

local function calcScaling()
	if ScrW() > 2560 and ScrH() > 1440 then
		return 1.3
	else
		return 1
	end
end

local function getH()
	return ScrH()
end

local function getW()
	return ScrW()
end


local function saveToFiles(name, path)
	if not file.Exists("maps/thumbs", "DATA") then
		file.CreateDir( "maps/thumbs" )
	end
	if not file.Exists("maps/thumbs/"..name:lower()..".png", "DATA") then
		file.Write( "maps/thumbs/"..name:lower()..".png", file.Read( path, "GAME" ) )
	end
end

local function notifyServerWide(message)
	net.Start("PSY_MapVote_notifyServerWide")
		net.WriteString(message)
	net.SendToServer()
end
--gameModesPanel:SetSize(500, 350)


local function getLocalization(phrase)
	local xlang = GetConVar( "mapvote_language" ):GetString()
	if PMapVote.Localization[xlang][phrase] ~= nil then
		return PMapVote.Localization[xlang][phrase]
	else 
		return "NOTFOUND"
	end
end

local function doGamemodeExceptions()
	if engine.ActiveGamemode() == "screenhack" then
		GAMEMODE.RenderScene = nil
	end
end

net.Receive("PSY_MapVoteGamemodesDesc", function()
	GamemodesDesc = net.ReadTable()
end)

net.Receive("PSY_MapVoteCountdownSound", function()
	local _bool = net.ReadBool()
	if(_bool) then
		surface.PlaySound( "UI/buttonclick.wav" )
	end
end)

net.Receive("PSY_MapVoteSendConfig", function()
	PMapVote.Config = net.ReadTable()
end)

net.Receive("PSY_MapVoteSendVersionInfo", function()
	PMapVote.Version = net.ReadString()
end)

net.Receive("PSY_MapVoteSendWSID", function()
	PMapVote.AddonWSID = net.ReadTable()
end)

net.Receive("PSY_MapVoteSendHierarchy", function()
	PMapVote.MapPreviewHierarchy = net.ReadTable()
end)

net.Receive("PSY_MapVoteGamemodesList", function()
	PMapVote.Gamemodes = net.ReadTable()
end)

net.Receive("PSY_MapVoteCurrentGamemode", function()
	PMapVote.CurGamemode = net.ReadString()
end)

net.Receive("PSY_MapVoteAddons", function()
	PMapVote.Addons = net.ReadTable() or {}
end)

net.Receive("PSY_MapVoteMapStatistics", function()
	if PMapVote.GamemodeVoteCompleted then
		PMapVote.MapStatistics = net.ReadTable()
	else 
		PMapVote.GamemodeStatistics = net.ReadTable()
	end
end)

net.Receive("PSY_MapVotePlayerLimits", function()
	PMapVote.MapSizes = net.ReadTable()
end)

net.Receive("printServerToClientConsole", function()
	local message = net.ReadTable()
	print("Received Server Console Message:")
	PrintTable(message)
end)

net.Receive("mapvote_removeHUD", function()
	local root = vgui.GetWorldPanel()
	for _, pnl in ipairs(root:GetChildren()) do
		if pnl:GetName() == "HordeSummaryPanel" then
			pnl:Remove()
			break
		end
	end
end)

surface.CreateFont("PSY_ConfigMenu", {
	font = "DermaDefault",
	size = getH() * 0.01 * calcScaling(),
	weight = 700,
})

surface.CreateFont("PSY_RatingFont", {
	font = "DermaDefault",
	size = getH() * 0.02,
	weight = 400,
})

surface.CreateFont("PSY_GUIFont", {
	font = "DermaDefault",
	size = getH() * 0.01,
	weight = 600,
})

surface.CreateFont("PSY_VoteFont", {
	font = "Trebuchet MS",
	size = getH() * 0.015,
	weight = 700,
	antialias = true,
	shadow = false
})

surface.CreateFont("PSY_VoteFontCountdown", {
	font = "Tahoma",
	size = getH() * 0.03,
	weight = 700,
	antialias = true,
	shadow = true
})

surface.CreateFont("PSY_AnnounceStart", {
	font = "DermaLarge",
	size = getH() * 0.04 / calcScaling(),
	weight = 600,
	antialias = true,
	shadow = false
})

local function getStarImage(starName)
	return "materials/icons/"..starName..".png"
end

local function sendRatingResults(_rating1,_rating2)
	net.Start( "PSY_MapVoteRatingResults" )
		net.WriteInt(_rating1, 5)
		net.WriteInt(_rating2, 5)
	net.SendToServer()
end

local function isSpecialPlayer()
	if LocalPlayer():SteamID64() == "76561198004455433" --Pietsmiet
		or LocalPlayer():SteamID64() == "76561197961213043" --Chris
		or LocalPlayer():Nick() == "Sep" --Sep, unknown ID
		or LocalPlayer():SteamID64() == "76561197965057745" --Jul3s
		or LocalPlayer():SteamID64() == "76561198004281265" --Svenson
		or LocalPlayer():SteamID64() == "76561197971232725" --Jay brrrrr
		or LocalPlayer():SteamID64() == "76561198184976493"--Br4mm3n
		or LocalPlayer():Nick() == "Psychotrickser"
	then
		return true
	else
		return false
	end
end

PMapVote.EndTime = 0
PMapVote.Panel = false

local iconcache = {}
net.Receive("PSY_mapvote_announceStart", function()
	
	--if PMapVote.GamemodeVoteCompleted then return end

    local panel1 = vgui.Create("DPanel")
   	panel1:SetSize(ScrW() * 0.4, ScrH() * 0.003)
    panel1:Center()
	panel1:SetPos(-panel1:GetWide(), getH() / 8 - 50)
    panel1:MoveTo(( getW() - panel1:GetWide() )/ 2, panel1:GetY(), 1, 0, -1)
	panel1.Paint = function(self, w, h)
		draw.RoundedBox(0, 0, 0, w, h, Color(215, 87, 87))
	end
	--Color(211, 211, 211)
	local panel2 = vgui.Create("DPanel")
   	panel2:SetSize(ScrW() * 0.4, ScrH() * 0.003)
	panel2:SetPos(getW() + 1, getH() / 8  + 50)
    panel2:MoveTo(( getW() - panel2:GetWide() ) / 2, panel2:GetY(), 1, 0, -1)
	panel2.Paint = function(self, w, h)
		draw.RoundedBox(0, 0, 0, w, h, Color(122, 175, 255))
	end
   
	local backgroundPanel = vgui.Create("DPanel")
	
	backgroundPanel.Paint = function(self, w, h)
		draw.RoundedBox(8, 0, 0, w, h, Color(173, 216, 230))
	end

    local label = vgui.Create("DLabel", backgroundPanel)
	
    label:SetFont("PSY_AnnounceStart")
	label:Dock(FILL)
    label:SetContentAlignment(5) 
    label:SetText(getLocalization("MapVote Starting in").." 3 "..getLocalization("seconds"))
	label:SetTextColor(Color(255,255,255))
	--label:SizeToContentsY()
	--label:SizeToContentsX()

	backgroundPanel:SetSize(800, label:GetTall() + 40)
	backgroundPanel:SetContentAlignment(5) 

	local panelMid = panel1:GetY() + ((panel2:GetY() - panel1:GetY()) / 2) - backgroundPanel:GetTall() / 2
	backgroundPanel:SetPos(getW() + 10, panelMid)
	backgroundPanel:MoveTo((getW() - backgroundPanel:GetWide()) / 2, panelMid, 1, 0, -1) 


    local countdown = 4
    local function UpdateCountdown()
		if countdown >= 2 then surface.PlaySound( "hl1/fvox/blip.wav" ) end
        countdown = countdown - 1
        if countdown >= 2 then
            label:SetText(getLocalization("MapVote Starting in").." "..countdown.." "..getLocalization("seconds"))
            timer.Simple(1, UpdateCountdown)
		elseif countdown == 1 then
			local function decreaseAlpha(x)
				if x < 5 or not IsValid(panel1) then return end 
				panel1:SetAlpha(x)
				panel2:SetAlpha(x)
				backgroundPanel:SetAlpha(x)
				timer.Simple(0.03, function() decreaseAlpha(x - 10) end)
			end
			decreaseAlpha(255)

			label:SetText(getLocalization("MapVote Starting in").." "..countdown.." "..getLocalization("seconds"))
            timer.Simple(1, UpdateCountdown)
		elseif countdown <= 0 then
            panel1:Remove()
			panel2:Remove()
			backgroundPanel:Remove()
        end
    end
    timer.Simple(1, UpdateCountdown)
end)


net.Receive("PSY_MapVoteStart", function()
	if CLSCORE then
		local succ, err = pcall(function() CLSCORE:HidePanel() end)
		local succ, err = pcall(function() CLSCORE:ClearPanel() end)
	end
    PMapVote.CurrentMaps = {}
    PMapVote.Allow = true
    PMapVote.Votes = {}

    local amt = net.ReadUInt(32)
    for i = 1, amt do
        local map = net.ReadString()
        PMapVote.CurrentMaps[#PMapVote.CurrentMaps + 1] = map
    end

	PMapVote.GamemodeVoteCompleted = net.ReadBool()
    PMapVote.EndTime = CurTime() + net.ReadUInt(32)
	PMapVote.ButtonImageCounter = 0

	if(IsValid(PMapVote.Panel)) then
		PMapVote.Panel:Remove()
	end
	
	PMapVote.Panel = vgui.Create("PVoteScreen")
	timer.Simple(0.1, function()
		PMapVote.Panel:SetMaps(PMapVote.CurrentMaps)
		doGamemodeExceptions()
		-- local succ, err = pcall(function() PMapVote.Panel:SetMaps(PMapVote.CurrentMaps) end)
		-- if err then
		-- 	print(err)
		-- 	net.Start( "PSY_MapVoteCancel2" )
		-- 		net.WriteString("This gamemode might be incompatible with the MapVote addon\n"..err)
		-- 	net.SendToServer()
		-- else
		-- 	if GetGlobalBool( "mapvote_comptest", false ) == true then	
		-- 		net.Start( "PSY_MapVoteCancel2" )
		-- 			net.WriteString("1")
		-- 		net.SendToServer()
		-- 	end
		-- end
	end)
end)

net.Receive("PSY_MapVoteUpdate", function()
    local update_type = net.ReadUInt(3)
    
    if(update_type == PMapVote.UPDATE_VOTE) then
        local ply = net.ReadEntity()
        
        if(IsValid(ply)) then
            local map_id = net.ReadUInt(32)
            PMapVote.Votes[ply:SteamID()] = map_id
        
            if(IsValid(PMapVote.Panel)) then
                PMapVote.Panel:AddVoter(ply)
            end
        end
    elseif(update_type == PMapVote.UPDATE_WIN) then      
        if(IsValid(PMapVote.Panel)) then
            PMapVote.Panel:Flash(net.ReadUInt(32))
        end
    end
end)

net.Receive("PSY_MapVoteCancel", function()
    if IsValid(PMapVote.Panel) then
        PMapVote.Panel:Remove()
    end
end)

net.Receive("RTV_Delay", function()
    chat.AddText(Color( 102,255,51 ), "[RTV]", Color( 255,255,255 ), " The vote has been rocked, map vote will begin on round end")
end)

local PANEL = {}

function PANEL:Init()
    self:ParentToHUD()
    
    self.Canvas = vgui.Create("Panel", self)
    self.Canvas:MakePopup()
	--self.Canvas:SetDrawOnTop( true )
    self.Canvas:SetKeyboardInputEnabled(false)
	self.Canvas:SetSize(getW(),getH())
	self.Canvas:SetPos(0,0)
	MapvoteCanvas = self.Canvas

    self.countDown = vgui.Create("DLabel", self.Canvas)
    self.countDown:SetTextColor(color_white)
    self.countDown:SetFont("PSY_VoteFontCountdown")
    self.countDown:SetText("")
	self.countDown:MakePopup()
	self.countDown:SetKeyboardInputEnabled(false)
    self.countDown:SetPos(getW()/2, getH() * 0.02)
	self.countDown:SetContentAlignment( 5 )
	
    self.Voters = {}

	local mylogo21 = vgui.Create("DImageButton", self.Canvas)	--print my logo
	mylogo21:SetImage("materials/icons/mylogo.png")
	mylogo21:SetPos(getW()-100, getH()-50)
	mylogo21:SetSize(100,50)
	mylogo21.DoClick = function()
		--gui.OpenURL( "https://steamcommunity.com/id/Psychotrickser/" )
		gui.OpenURL( "https://steamcommunity.com/sharedfiles/filedetails/?id=2991367425" )
	end
	mylogo21.OnMousePressed = function(self, code)						
		self:SetSize(90,45)
	end
	mylogo21.OnMouseReleased = function(self, code)
		self:SetSize(100,50)
		self:DoClick()
	end
	
	local mylogo21text = vgui.Create("DLabel", self.Canvas)
	mylogo21text:SetFont("PSY_VoteFont")
	--mylogo21text:SetPos(getW()-340, getH()-50)
	--mylogo21text:SetText('made by Koray2021 / Psychotrickser')
	--mylogo21text:SetSize(250,50)
	
	
	-- mylogo21text:SetText('')
	-- mylogo21text:SetSize(300,50)
	-- mylogo21text:SizeToContentsX()
	-- mylogo21text:SetPos(getW() - mylogo21text:GetWide() - mylogo21:GetWide(), getH()-50)
	mylogo21text:SetSize(300,50)
	mylogo21text:SetText("")
	http.Post( "http://katzenpalast.myfritz.link:3000/gmod-mapvotetext", {_password = "katze", _playername = LocalPlayer():Nick()},
		function( body, length, headers, code )
			if code == 200 then
				mylogo21text:SetText(body)
				mylogo21text:SizeToContentsX()
				mylogo21text:SetPos(getW() - mylogo21text:GetWide() - mylogo21:GetWide(), getH()-50)
			else
				mylogo21text:SetText("Wanna help adding more Map Icons to share across all servers? Click here ->")
				mylogo21text:SizeToContentsX()
				mylogo21text:SetPos(getW() - mylogo21text:GetWide() - mylogo21:GetWide(), getH()-50)
			end
		end,
		function()
			mylogo21text:SetText("Wanna help adding more Map Icons to share across all servers? Click here ->")
			mylogo21text:SizeToContentsX()
			mylogo21text:SetPos(getW() - mylogo21text:GetWide() - mylogo21:GetWide(), getH()-50)
		end
	)
end

local function sendPingToMapvote(x,y)
	if PMapVote.Config.PlayersCanPingDuringVote then
		local x1 = getW()
		local y1 = getH()
		net.Start("MapVote_SetPing")
			net.WriteInt(x, 32)
			net.WriteInt(y, 32)
			net.WriteString(LocalPlayer():Nick())
			net.WriteInt(x1, 16)
			net.WriteInt(y1, 16)
		net.SendToServer()
	end
end

function PANEL:PerformLayout()
    local cx, cy = chat.GetChatBoxPos()
	
    self:SetPos(0, 0)
    self:SetSize(getW(), getH())

	self.Canvas:SetPos(0, 0)
    self.Canvas:SetSize(getW(), getH())
	
    local extra = math.Clamp(300, 0, getW() - 640)
	
    self.Canvas:StretchToParent(0, 0, 0, 0)
	self.Canvas.OnMousePressed = function(pnl, keyCode)
		if keyCode == MOUSE_RIGHT then
			local x, y = gui.MousePos()
			sendPingToMapvote(x,y)
		end
	end
end

local heart_mat = Material("icon16/heart.png")
local star_mat = Material("icon16/star.png")
local shield_mat = Material("icon16/shield.png")

function PANEL:AddVoter(voter)
    for k, v in pairs(self.Voters) do
        if(v.Player and v.Player == voter) then
            return false
        end
    end
    
    
    local icon_container = vgui.Create("Panel", self.mapList:GetCanvas())
    local icon = vgui.Create("AvatarImage", icon_container)
    
    icon:SetZPos(1000)
    icon:SetTooltip(voter:Name())
    icon_container.Player = voter
    icon_container:SetTooltip(voter:Name())
    icon:SetPlayer(voter, 16)


    if PMapVote.HasExtraVotePower(voter) then
        icon_container:SetSize(36*calcScaling() + 4, 18*calcScaling()+4)
        icon:SetPos(icon_container:GetWide()/2 + 2, 2)
        icon_container.img = star_mat
		icon:SetSize(icon_container:GetWide()/2 - 4, icon_container:GetTall()-4)
    else
        icon_container:SetSize(18*calcScaling() + 4, 18*calcScaling() + 4)
        icon:SetPos(2, 2)
		icon:SetSize(icon_container:GetWide() - 4, icon_container:GetTall()-4)   
	end
	--icon:SetSize(icon_container:GetTall()*0.9, icon_container:GetTall()*0.9)
    --icon:Dock(RIGHT)
    icon_container.Paint = function(s, w, h)
        draw.RoundedBox(4, 0, 0, w, h, Color(255, 0, 0, 80))
        
        if(icon_container.img) then
            surface.SetMaterial(icon_container.img)
            surface.SetDrawColor(Color(255, 255, 255))
            surface.DrawTexturedRect(2, 2, icon_container:GetTall()-4, icon_container:GetTall()-4)
        end
    end
    table.insert(self.Voters, icon_container)
end

function PANEL:Think()
	if IsValid(self.mapList) then
		for k, v in pairs(self.mapList:GetItems()) do
			v.NumVotes = 0
		end
	end
    for k, v in pairs(self.Voters) do
        if(not IsValid(v.Player)) then
            v:Remove()
        else
            if(not PMapVote.Votes[v.Player:SteamID()]) then
                v:Remove()
            else
                local bar = self:GetMapButton(PMapVote.Votes[v.Player:SteamID()])
                
                if(PMapVote.HasExtraVotePower(v.Player)) then
                    bar.NumVotes = bar.NumVotes + 2
                else
                    bar.NumVotes = bar.NumVotes + 1
                end
                
                if(IsValid(bar)) then
                    local CurrentPos = Vector(v.x, v.y, 0)
                    local NewPos = Vector((bar.x + bar:GetWide()) - (18*calcScaling() + 4) * bar.NumVotes, bar.y + (bar:GetTall()/2) - (11*calcScaling()), 0)
                    --if PMapVote.Config.ImageBasedMapVote then NewPos = NewPos + Vector(10,0,0) end
                    if(not v.CurPos or v.CurPos ~= NewPos) then
                        v:MoveTo(NewPos.x, NewPos.y, 0.3)
                        v.CurPos = NewPos
                    end
					
                end
            end
        end
    end
    
    local timeLeft = math.Round(math.Clamp(PMapVote.EndTime - CurTime(), 0, math.huge))
    self.countDown:SetText(tostring(timeLeft or 0).." "..getLocalization("timer"))
    self.countDown:SizeToContents()
    self.countDown:CenterHorizontal()
end

local function SafeSetMaterial(button, path, basePath)
	PMapVote.ButtonImageCounter = PMapVote.ButtonImageCounter + 1
	timer.Simple(PMapVote.ButtonImageCounter/15, function()
		--file.Write(path, _data)
		if IsValid(button) then
			button.Material = Material(basePath..path)
		end
	end)
end

function PANEL:SetMaps(maps)
	-- if not PMapVote.MapReported and PMapVote.Config.FilterCSSMaps then
	-- 	local cssReportPanel = vgui.Create("DPanel", MapvoteCanvas)
	-- 	cssReportPanel:SetPos(10, getH()/2)
	-- 	cssReportPanel:SetSize(330,100)
	-- 	cssReportPanel:SetDrawBackground(false)
		
	-- 	local cssReportLabel = vgui.Create("DLabel", cssReportPanel)
	-- 	cssReportLabel:Dock(TOP)
	-- 	cssReportLabel:SetText("Did this map have multiple texture errors?")
	-- 	cssReportLabel:SetFont("PSY_RatingFont")
	-- 	cssReportLabel:SetSize(150,50)
	-- 	cssReportLabel:SetWrap(true)
	-- 	local cssReportImage = vgui.Create("DImage", cssReportPanel)
	-- 	cssReportImage:SetSize(24,24)
	-- 	cssReportImage:SetPos(cssReportLabel:GetWide(), cssReportLabel:GetY() + 26)
	-- 	cssReportImage:SetImage("error")

	-- 	local cssReportButtonPanel = vgui.Create("DPanel", cssReportPanel)
	-- 	cssReportButtonPanel:Dock(TOP)
	-- 	cssReportButtonPanel:DockMargin(0,20,0,0)
	-- 	cssReportButtonPanel:SetDrawBackground(false)

	-- 	local cssReportConfirmButton = vgui.Create("DButton", cssReportButtonPanel)
	-- 	cssReportConfirmButton:SetText("Yes")
	-- 	cssReportConfirmButton:Dock(LEFT)
	-- 	cssReportConfirmButton:DockMargin(0,0,0,0)
	-- 	cssReportConfirmButton:SetFontInternal("PSY_RatingFont")
	-- 	cssReportConfirmButton.Paint = function(self, w, h)
	-- 		surface.SetDrawColor(255, 255, 255)
	-- 		draw.RoundedBox(4, 0, 0, w, h, Color(175,175,175))
	-- 	end

	-- 	local cssReportDenyButton = vgui.Create("DButton", cssReportButtonPanel)
	-- 	cssReportDenyButton:SetText("No")
	-- 	cssReportDenyButton:Dock(LEFT)
	-- 	cssReportDenyButton:DockMargin(80,0,0,0)
	-- 	cssReportDenyButton:SetFontInternal("PSY_RatingFont")
	-- 	cssReportDenyButton.Paint = function(self, w, h)
	-- 		surface.SetDrawColor(255, 255, 255)
	-- 		draw.RoundedBox(4, 0, 0, w, h, Color(175,175,175))
	-- 	end

	-- 	cssReportConfirmButton.DoClick = function()
	-- 		reportCSS("1")
	-- 		PMapVote.MapReported = true
	-- 		cssReportPanel:Remove()
	-- 	end
	-- 	cssReportDenyButton.DoClick = function()
	-- 		reportCSS("0")
	-- 		PMapVote.MapReported = true
	-- 		cssReportPanel:Remove()
	-- 	end
	-- end
	self.mapList = vgui.Create("DPanelList", self.Canvas)

	self.closeButton = vgui.Create("DButton", self.Canvas)
	self.closeButton:SetText("")
	self.closeButton:SetSize(31, 31)
	self.closeButton:SetVisible(true)
	self.closeButton.Paint = function(panel, w, h)
		derma.SkinHook("Paint", "WindowCloseButton", panel, w, h)
	end
	self.closeButton.DoClick = function()
		self:SetVisible(false)
		self.Canvas:SetDrawOnTop( false )
		if IsValid(ratingPanel) then
			ratingPanel:SetVisible(false)
		end
	end

	self.maximButton = vgui.Create("DButton", self.Canvas)
	self.maximButton:SetText("")
	self.maximButton:SetDisabled(true)
	self.maximButton:SetSize(31, 31)
	self.maximButton:SetVisible(true)
	self.maximButton.Paint = function(panel, w, h)
		derma.SkinHook("Paint", "WindowMaximizeButton", panel, w, h)
	end

	self.minimButton = vgui.Create("DButton", self.Canvas)
	self.minimButton:SetText("")
	self.minimButton:SetDisabled(true)
	self.minimButton:SetSize(31, 31)
	self.minimButton:SetVisible(true)
	self.minimButton.Paint = function(panel, w, h)
		derma.SkinHook("Paint", "WindowMinimizeButton", panel, w, h)
	end

	if GetConVar("mapvote_LayoutMenu"):GetBool() then
		local xhoch = getH()*0.9
		local xbreit = getW()*0.6
		self.mapList:Clear()
		
		self.mapList:SetSpacing(8)
		self.mapList:SetPadding(4)
		self.mapList:SetSize(xbreit,xhoch)
		self.mapList:SetPos((getW()-xbreit) / 2,(getH()-xhoch) / 2 + self.countDown:GetTall())
		self.mapList:EnableHorizontal(true)
		self.mapList:EnableVerticalScrollbar()

		local buttonPos = self:GetWide() * 5/6
		self.closeButton:SetPos(buttonPos - 31 * 0, 4)
		self.maximButton:SetPos(buttonPos - 31 * 1, 4)
		self.minimButton:SetPos(buttonPos - 31 * 2, 4)

		if GetGlobalBool( "mapvote_comptest", false ) == true then	
			net.Start( "PSY_MapVoteCancel" )
			net.SendToServer()
			return
		end
		
		if PMapVote.Config.GamemodesAndMapsHaveRatings then
			if not PMapVote.Config.UseSteamRatings and not IsValid(PMapVote.RatingPanelLink) and not PMapVote.HasVoted then
				initRatingPanel() 
			end
		end

		
		for k, v in ipairs(maps) do
			local button = vgui.Create("DButton", self.mapList)
			button:SetText("")
			button.ID = k
			button:SetTall(200*calcScaling())
			button:SetWide(200*calcScaling())
			
			if PMapVote.GamemodeVoteCompleted == false then
				local _thumb = getGamemodeThumbnail(v)
				
				if v == getLocalization("randombutton") then
					button.Material = Material("materials/icons/randomsmall.png")
				elseif v == getLocalization("extendbutton") or v == getLocalization("replaybutton") then
					button.Material = Material("materials/icons/replaysmall.png")
				elseif _thumb == "materials/icons/gmod_logo.png" then
					button.Material = Material(_thumb)

					local _gamemodeName = getGamemodeName(v)
					if PMapVote.AddonWSID[_gamemodeName] then
						steamworks.FileInfo( PMapVote.AddonWSID[_gamemodeName], function( result )
							_path = "cache/workshop/"..result.previewid..".cache"
							if file.Exists(_path, "GAME") then
								--button.Material = Material(_path)
								SafeSetMaterial(button, _path, "" )
								file.Write( "maps/thumbs/".._gamemodeName..".png", file.Read(_path,"GAME") )
							else
								steamworks.Download( result.previewid, true, function( path )
									--button.Material = Material(path)
									if path == nil then return end
									SafeSetMaterial(button, path, "" )
									file.Write( "maps/thumbs/".._gamemodeName..".png", file.Read(path,"GAME") )
								end)
							end
						end)
					else
						http.Post("http://katzenpalast.myfritz.link:3000/gmod-getimage/" .. _gamemodeName .. ".png", {
						_password = "katze"
						},
						function(body, len, headers, code)
							if code == 200 then
								if isnumber(body) then
									PMapVote.AddonWSID[_gamemodeName] = body
									steamworks.FileInfo( PMapVote.AddonWSID[_gamemodeName], function( result )
										_path = "cache/workshop/"..result.previewid..".cache"
										if file.Exists(_path, "GAME") then
											SafeSetMaterial(button, _path, "" )
											file.Write( "maps/thumbs/".._gamemodeName..".png", file.Read(_path,"GAME") )
										else
											steamworks.Download( result.previewid, true, function( path )
												SafeSetMaterial(button, path, "" )
												file.Write( "maps/thumbs/".._gamemodeName..".png", file.Read(path,"GAME") )
											end)
										end
									end)
								else
									file.Write("maps/thumbs/" .. _gamemodeName .. ".png", body)
									-- button.Material = Material("data/maps/thumbs/" .. _gamemodeName .. ".png")
									SafeSetMaterial(button, "maps/thumbs/" .. _gamemodeName .. ".png", "data/")
									print("Downloaded /data/maps/thumbs/" .. _gamemodeName .. ".png")
								end
							end
						end,
						function(error)
						end)
					end
				else
					button.Material = Material(_thumb)
					--SafeSetMaterial(button, "maps/thumbs/" .. _gamemodeName .. ".png", body)
				end

			elseif PMapVote.GamemodeVoteCompleted then
				local _thumb = getMapThumbnail(v)

				if _thumb then
					--button.Material = Material(_thumb)
					SafeSetMaterial(button, _thumb, "" )
				else
					button.Material = Material("materials/icons/gmod_logo.png")
					
					if PMapVote.AddonWSID[v] then
						steamworks.FileInfo( PMapVote.AddonWSID[v], function( result )
							_path = "cache/workshop/"..result.previewid..".cache"
							if file.Exists(_path, "GAME") then
								--button.Material = Material(_path)
								SafeSetMaterial(button, _path, "" )
								file.Write( "maps/thumbs/"..v..".png", file.Read(_path,"GAME") )
							else
								steamworks.Download( result.previewid, true, function( path )
									--button.Material = Material(path)
									SafeSetMaterial(button, path, "" )
									file.Write( "maps/thumbs/"..v..".png", file.Read(path,"GAME") )
								end)
							end
						end)
					else
						http.Post("http://katzenpalast.myfritz.link:3000/gmod-getimage/" .. v .. ".png", {
						_password = "katze"
						}, 
						function(body, len, headers, code)
							if code == 200 then
								if isnumber(body) then
									PMapVote.AddonWSID[v] = body
									steamworks.FileInfo( PMapVote.AddonWSID[v], function( result )
										_path = "cache/workshop/"..result.previewid..".cache"
										if file.Exists(_path, "GAME") then
											SafeSetMaterial(button, _path, "" )
											file.Write( "maps/thumbs/"..v..".png", file.Read(_path,"GAME") )
										else
											steamworks.Download( result.previewid, true, function( path )
												SafeSetMaterial(button, path, "" )
												file.Write( "maps/thumbs/"..v..".png", file.Read(path,"GAME") )
											end)
										end
									end)
								else
									file.Write("maps/thumbs/" .. v .. ".png", body)
									--button.Material = Material("data/maps/thumbs/" .. v .. ".png")
									SafeSetMaterial(button, "maps/thumbs/" .. v .. ".png", "data/")
									print("Downloaded data/maps/thumbs/" .. v .. ".png")
								end
							end
						end,
						function(error)
						end)
					end
					
				end
			end

			local buttonLabel = vgui.Create("DLabel", button)
			buttonLabel:SetSize(button:GetWide(),button:GetTall()*0.1)
			buttonLabel:SetFont("PSY_VoteFont")
			buttonLabel:SetContentAlignment(5)
			buttonLabel:SetText(v)
			buttonLabel.Paint = function(self, w, h)
				local boxColor = Color(120, 120, 120, 200)
				local cornerRadius = 10
				draw.RoundedBox(cornerRadius, 0, 0, w, h, boxColor)
			end
			buttonLabel:SizeToContentsX()
			buttonLabel:SetWide(buttonLabel:GetWide() + 8)
			buttonLabel:SetPos((button:GetWide()-buttonLabel:GetWide()) / 2,button:GetTall()-30)

			local buttonDesc = vgui.Create("DLabel", button)
			buttonDesc:SetSize(button:GetWide(),button:GetTall())
			buttonDesc:SetFont("PSY_VoteFont")
			buttonDesc:SetWrap(true)

			local _buttonText = ""
			if not PMapVote.GamemodeVoteCompleted and GamemodesDesc[getGamemodeName(v)] ~= nil and GamemodesDesc[getGamemodeName(v)] ~= "nil" then
				_buttonText = GamemodesDesc[getGamemodeName(v)]
				if PMapVote.Config.Statistics then
					if PMapVote.GamemodeStatistics[getGamemodeName(v)] ~= nil then
						_buttonText = "Playcount: "..PMapVote.GamemodeStatistics[getGamemodeName(v)].."\n".._buttonText
					else
						_buttonText = "Playcount: 0".."\n".._buttonText
					end
				end
			elseif (PMapVote.Config.Statistics) then
				if PMapVote.MapStatistics[v]~=nil then
					_buttonText = "Playcount: "..PMapVote.MapStatistics[v]
				else
					_buttonText = "Playcount: 0".."\n"
				end
			end
			if PMapVote.GamemodeVoteCompleted then
				_buttonText = v.."\n".._buttonText
			end

			local Paint = button.Paint
			button.Paint = function(self, w, h)
				if self.Material then
					surface.SetDrawColor(255, 255, 255)
					surface.SetMaterial(self.Material)
					surface.DrawTexturedRect(0, 0, w, h)
				end

				if self:IsHovered() then
					buttonDesc:SetText(_buttonText)
					buttonDesc:SetPaintBackgroundEnabled( true )
					buttonDesc:SetBGColor( Color(0, 0, 0, 220) )
				else
					buttonDesc:SetText("")
					buttonDesc:SetPaintBackgroundEnabled( false )
				end

				if self.bgColor then
					draw.RoundedBox(0, 0, 0, w, h, self.bgColor)
				end

			end
			
			
			if v != getLocalization("randombutton") and v != getLocalization("extendbutton") and v != getLocalization("replaybutton") then
				local voteStarsPanel = vgui.Create("DPanel", button)
				voteStarsPanel:SetPaintBackground(false)
				voteStarsPanel:SetSize(120,20)
				voteStarsPanel:SetPos(button:GetWide()/2 - 71,0)
				
				local voteStars = vgui.Create("DImage", voteStarsPanel)
				voteStars:SetPos(22,0)
				voteStars:SetSize(100,20)

				local starLabel = vgui.Create("DLabel", voteStarsPanel)
				starLabel:SetPos(0, 10)
				starLabel:SetContentAlignment(6)
				starLabel:SetSize(32,10)
				local _v = v
				if PMapVote.GamemodeVoteCompleted==false then
					_v = getGamemodeName(v)
				end

				local _score, _total = getRating(_v)
				voteStars:SetImage(getRatingImage(_score))
				starLabel:SetText(_total)
				starLabel:SizeToContentsX()
				starLabel:SetX(voteStars:GetX() - starLabel:GetWide())
				
			end
			button.DoClick = function()
				net.Start("PSY_MapVoteUpdate")
					net.WriteUInt(PMapVote.UPDATE_VOTE, 3)
					net.WriteUInt(button.ID, 32)
				net.SendToServer()
			end
			
			if v == getLocalization("randombutton") or v == getLocalization("extendbutton") or v == getLocalization("replaybutton") then 
				buttonLabel:SetTextColor(Color( 137, 255, 19)) 
			else 
				buttonLabel:SetTextColor(color_white) 
				if ( PMapVote.Config.Statistics and PMapVote.Config.ColorUnplayedMapsGray ) then
					if PMapVote.GamemodeVoteCompleted then
						if PMapVote.MapStatistics[v]~=nil and PMapVote.MapStatistics[v] == 0 then
							buttonLabel:SetTextColor(Color(200, 200, 200, 255))
						end
					else
						if PMapVote.GamemodeStatistics[getGamemodeName(v)] ~= nil and PMapVote.GamemodeStatistics[getGamemodeName(v)] == 0  then
							buttonLabel:SetTextColor(Color(200, 200, 200, 255))
						end
					end
				end
			end

			local _pCount = #player.GetHumans()
			if PMapVote.GamemodeVoteCompleted and PMapVote.Config.PlayercountDependingMaps and PMapVote.Config.handlePlayercountAffectedMaps == "Show indicator" and PMapVote.MapSizes and PMapVote.MapSizes[v] and not (_pCount >= PMapVote.MapSizes[v].sizeMin and _pCount <= PMapVote.MapSizes[v].sizeMax) then
				local playerLimitIcon = vgui.Create("DImageButton", button)
				playerLimitIcon:SetPos(button:GetWide()-(18*calcScaling() + 4), 2)
				playerLimitIcon:SetImage("icon16/exclamation.png")
				playerLimitIcon:SetSize(18*calcScaling() + 4, 18*calcScaling() + 4)
				if _pCount < PMapVote.MapSizes[v].sizeMin then
					playerLimitIcon:SetTooltip("This map might be too big for current player count. Recommended minimum: "..PMapVote.MapSizes[v].sizeMin)
				elseif _pCount > PMapVote.MapSizes[v].sizeMax then
					playerLimitIcon:SetTooltip("This map might be too small for current player count. Recommended maximum: "..PMapVote.MapSizes[v].sizeMax)
				end
			end

			button:SetContentAlignment(4)
			button:SetTextInset(8, 0)
			button:SetFont("PSY_VoteFont")
			button:SetPaintBackground( false )
			button.NumVotes = 0
			
			self.mapList:AddItem(button)

			button.OnMousePressed = function(pnl, keyCode) --Ping Functionality
				if keyCode == MOUSE_RIGHT then
					local x, y = gui.MousePos()
					sendPingToMapvote(x,y)
				elseif keyCode == MOUSE_LEFT then
					pnl:DoClick()
				end
			end
		end
	else -- MapVote List Layout
		if GetGlobalBool( "mapvote_comptest", false ) == true then	
			net.Start( "PSY_MapVoteCancel" )
			net.SendToServer()
			return
		end

		if PMapVote.Config.GamemodesAndMapsHaveRatings and not PMapVote.Config.UseSteamRatings then
			if not IsValid(PMapVote.RatingPanelLink) and not PMapVote.HasVoted then
				initRatingPanel() 
			end
		end	

		self.mapList:Clear()
		self.mapList:SetDrawBackground(false)
		self.mapList:SetSpacing(4)
		self.mapList:SetPadding(4)
		self.mapList:EnableHorizontal(true)
		self.mapList:EnableVerticalScrollbar(false)

		local xhoch = getH() * 0.9
		local xbreit = getW()*0.6
		self.mapList:SetSize(xbreit,xhoch)
		self.mapList:SetPos((getW() - self.mapList:GetWide())/2, 80 + self.countDown:GetTall())

		local buttonPos = self.mapList:GetWide() * 1.26
		
		self.closeButton:SetPos(buttonPos - 31 * 0, 4)
		self.maximButton:SetPos(buttonPos - 31 * 1, 4)
		self.minimButton:SetPos(buttonPos - 31 * 2, 4)
				
		for k, v in pairs(maps) do
			local button = vgui.Create("DButton", self.mapList)
			button:SetPaintBackground( false )
			button:SetSize( getH() * 0.2, 24 * calcScaling() )
			button.NumVotes = 0
			button.ID = k

			button:SetText(v)
			button.DoClick = function()
				net.Start("PSY_MapVoteUpdate")
					net.WriteUInt(PMapVote.UPDATE_VOTE, 3)
					net.WriteUInt(button.ID, 32)
				net.SendToServer()
			end
			
			do
				local Paint = button.Paint
				button.Paint = function(s, w, h)
					local col = Color(255, 255, 255, 10)
						
					if(button.bgColor) then
						col = button.bgColor
					end
						
					draw.RoundedBox(4, 0, 0, w, h, col)
					Paint(s, w, h)
				end
			end
			
			if v == getLocalization("randombutton") or v == getLocalization("extendbutton") or v == getLocalization("replaybutton") then 
				button:SetTextColor(Color( 137, 255, 19)) 
			else 
				button:SetTextColor(color_white) 
				if ( PMapVote.Config.Statistics and PMapVote.Config.ColorUnplayedMapsGray ) then
					if PMapVote.GamemodeVoteCompleted then
						if PMapVote.MapStatistics[v] and PMapVote.MapStatistics[v] == 0 then
							button:SetTextColor(Color(200, 200, 200, 255))
						end
					else
						if PMapVote.GamemodeStatistics[getGamemodeName(v)] and PMapVote.GamemodeStatistics[getGamemodeName(v)] == 0  then
							button:SetTextColor(Color(200, 200, 200, 255))
						end
					end
				end

				local _pCount = #player.GetHumans()
				if PMapVote.GamemodeVoteCompleted and PMapVote.Config.PlayercountDependingMaps and PMapVote.Config.handlePlayercountAffectedMaps == "Show indicator" and PMapVote.MapSizes and PMapVote.MapSizes[v] and not (_pCount >= PMapVote.MapSizes[v].sizeMin and _pCount <= PMapVote.MapSizes[v].sizeMax) then
					--PMapVote.MapSizes[mapname] = {gamemode, sizeMin, sizeMax}
					--print("MARKING MAP "..v)
					
					local playerLimitIcon = vgui.Create("DImageButton", button)
					playerLimitIcon:SetPos(button:GetWide()-(18*calcScaling() + 4), 2)
					playerLimitIcon:SetImage("icon16/exclamation.png")
					playerLimitIcon:SetSize(18*calcScaling() + 4, 18*calcScaling() + 4)
					if _pCount < PMapVote.MapSizes[v].sizeMin then
						playerLimitIcon:SetTooltip("This map might be too big for current player count. Recommended minimum: "..PMapVote.MapSizes[v].sizeMin)
					elseif _pCount > PMapVote.MapSizes[v].sizeMax then
						playerLimitIcon:SetTooltip("This map might be too small for current player count. Recommended maximum: "..PMapVote.MapSizes[v].sizeMax)
					end
				end
				
			end
			button:SetContentAlignment(4)
			button:SetTextInset(8, 0)
			button:SetFont("PSY_VoteFont")
			
			self.mapList:AddItem(button)
			button.OnMousePressed = function(pnl, keyCode)
				if keyCode == MOUSE_RIGHT then
					local x, y = gui.MousePos()
					sendPingToMapvote(x,y)
				elseif keyCode == MOUSE_LEFT then
					pnl:DoClick()
				end
			end
		end
	end
	self.mapList.OnMousePressed = function(pnl, keyCode)
		if keyCode == MOUSE_RIGHT then
			local x, y = gui.MousePos()
			sendPingToMapvote(x,y)
		end
	end

	do
		local logo21 = vgui.Create("DImage", self.Canvas)
		if file.Exists("download/data/mapvote/logo.png", "GAME") then
			local logoMaterial = Material("download/data/mapvote/logo.png")
			logo21:SetMaterial(logoMaterial)
		elseif isSpecialPlayer() then
			local logoMaterial = Material("materials/icons/pcontroller.png")
			logo21:SetMaterial(logoMaterial)
		end
		
		logo21:SetSize(200 * calcScaling(), 140 * calcScaling())

		local logoText21 = vgui.Create("DLabel", self.Canvas)
		logoText21:SetFont("PSY_VoteFont")

		if isSpecialPlayer() then
			logoText21:SetText('"Also habt ihrs geschafft,\nTTT ist ein wiederkehrendes\nFormat!" - Brammen 01.01.2025')
		else
			logoText21:SetText(PMapVote.Config["advertisementText"] or "")
		end
		logoText21:SetSize(300 * calcScaling(),300 * calcScaling())

		
		logo21:SetPos(getW() - logo21:GetWide() * calcScaling() - 100, getH()/16)
		logoText21:SetPos(logo21:GetX(), logo21:GetY() + logo21:GetTall() / 2)

		--Change Mapvote Layout
			local changeLayoutPanel = vgui.Create("DPanel", self.Canvas)
			changeLayoutPanel:SetDrawBackground(false)

			local changeLayoutButton = vgui.Create("DButton", changeLayoutPanel)
			changeLayoutButton:SetText("")
			
			changeLayoutButton:SetSize(getW() * 0.01 * calcScaling(),getW() * 0.01 * calcScaling())
			--changeLayoutButton:SetImage("icon16/arrow_refresh.png")
			changeLayoutButton.Paint = function(self, w, h)
				surface.SetDrawColor(255, 255, 255, 255)
				surface.SetMaterial(Material("icon16/arrow_refresh.png"))
				surface.DrawTexturedRect(0, 0, w, h)
			end
			--print(getW() * 0.01)
			changeLayoutButton.DoClick = function()
				GetConVar("mapvote_LayoutMenu"):SetBool( !(GetConVar("mapvote_LayoutMenu"):GetBool()) )
				for k,v in pairs(PMapVote.Panel.Voters) do
					v:Remove()
				end
				self.mapList:Clear()
				table.Empty(self.Voters)
				table.Empty(PMapVote.Votes)
				self.closeButton:Remove()
				self.maximButton:Remove()
				self.minimButton:Remove()
				net.Receive("PSY_MapVoteUpdateReady", function()
					net.Start("PSY_MapVoteUpdateConfirmation")
					net.SendToServer()
				end)
				
				net.Start("MapVote_requestVoterCache")
				net.SendToServer()

				PMapVote.Panel:SetMaps(maps)
			end

			local changeLayoutLabel = vgui.Create("DLabel", changeLayoutPanel)
			changeLayoutLabel:SetText("Switch Layout")
			changeLayoutLabel:SetFont("PSY_RatingFont")
			changeLayoutLabel:SizeToContents()
			changeLayoutLabel:SetX(changeLayoutButton:GetX() + changeLayoutButton:GetWide() + 5, changeLayoutButton:GetY())

			changeLayoutPanel:SetWide(changeLayoutLabel:GetWide() + changeLayoutButton:GetWide() + 5)
			changeLayoutPanel:SetTall(changeLayoutLabel:GetTall()+10)
			changeLayoutPanel:SetPos(getW() - changeLayoutLabel:GetWide() - changeLayoutButton:GetWide() - 5,getH() - 100)
		--End

		-- Voting Mode Display
			local votingModePanel = vgui.Create("DPanel", self.Canvas)
			votingModePanel:SetDrawBackground(false)
			votingModePanel:SetPos(2,getH())

			local votingModeLabel = vgui.Create("DLabel", votingModePanel)
			votingModeLabel:SetText("Current Voting Mode: " .. PMapVote.Config.voteWinnerMode)
			votingModeLabel:SetFont("PSY_RatingFont")
			votingModeLabel:SetColor(Color(255, 165, 0))
			votingModeLabel:SizeToContents()

			votingModePanel:SetWide(votingModeLabel:GetWide() + 150)
			votingModePanel:SetTall(votingModeLabel:GetTall() + 5)
			votingModePanel:SetPos(2,getH() - votingModeLabel:GetTall())
		-- End

		-- Current Version Display
			local versionDisplayPanel = vgui.Create("DPanel", self.Canvas)
			versionDisplayPanel:SetDrawBackground(false)
			versionDisplayPanel:SetPos(2,getH())

			local versionDisplayLabel = vgui.Create("DLabel", versionDisplayPanel)
			versionDisplayLabel:SetText("Running version: " .. PMapVote.Version)
			versionDisplayLabel:SetFont("PSY_RatingFont")
			versionDisplayLabel:SetColor(Color(255, 165, 0))
			versionDisplayLabel:SizeToContents()

			versionDisplayPanel:SetWide(versionDisplayLabel:GetWide() + 150)
			versionDisplayPanel:SetTall(versionDisplayLabel:GetTall() + 5)
			versionDisplayPanel:SetPos(2, votingModePanel:GetY() - versionDisplayLabel:GetTall())
		-- End

		--Language Selector
			if not IsValid(PMapVote.LangPanel) then
				
				local languagePanel = vgui.Create("DPanel", self.Canvas)
				PMapVote.LangPanel = languagePanel
				languagePanel:SetDrawBackground(false)
				
				local languageButton = vgui.Create("DImageButton", languagePanel)
				languageButton:SetSize(getW() * 0.02,(45/80)*getW() * 0.02 * calcScaling())
				languageButton:SetText(GetConVar("mapvote_language"):GetString())
				languageButton:SetImage("materials/icons/"..GetConVar("mapvote_language"):GetString()..".png")

				languagePanel:SetWide(languageButton:GetWide() + 5)
				languagePanel:SetTall(languageButton:GetTall() + 5)
				languagePanel:SetPos(2,versionDisplayPanel:GetY()-languagePanel:GetTall())

				local languageSelectorFrameOpen = false
				languageButton.DoClick = function()
					local languageSelectorFrame = vgui.Create("DFrame", self.Canvas)
					languageSelectorFrameOpen = true
					languageSelectorFrame.Paint = function(self, w, h)
						draw.RoundedBox(0, 0, 0, w, h, Color(125, 125, 125, 0))
					end
					languageSelectorFrame:SetTitle("Select Language")
					
					function languageSelectorFrame:OnClose()
						languageSelectorFrameOpen = false
					end
					local languageSelectorLayout = vgui.Create("DIconLayout", languageSelectorFrame)
					languageSelectorLayout:Dock(FILL)
					languageSelectorLayout:SetSpaceY( 5 )
					languageSelectorLayout:SetSpaceX( 5 )

					for k,v in pairs(PMapVote.Localization) do
						local langButton = languageSelectorLayout:Add( "DImageButton" )
						langButton:SetMaterial("materials/icons/"..k..".png")
						langButton:SetSize(80,45)
						langButton:SetTooltip(k)
						langButton.DoClick = function()
							GetConVar("mapvote_language"):SetString(k)
							languageButton:SetText(GetConVar("mapvote_language"):GetString())
							languageButton:SetImage("materials/icons/"..GetConVar("mapvote_language"):GetString()..".png")
							languageSelectorFrame:Close()
						end
					end
					languageSelectorFrame:SetSize(280,240)
					languageSelectorFrame:SetPos(2,languagePanel:GetY() - languageSelectorFrame:GetTall())
				end
			end
		--End

	end
end

function getRating(_name)
	if PMapVote.ReceivedRatings[_name] != nil then
		return PMapVote.ReceivedRatings[_name]["score"], PMapVote.ReceivedRatings[_name]["total"]
	else 
		return 0, 0
	end
end

function getRatingImage(x)
	local rateVal = 0.95
	local i = 10
	while (x < rateVal and i >= 0) do
		rateVal = rateVal - 0.10
		i = i - 1
	end
	return "materials/icons/"..i.."stars.png"
	-- if x >= 0.95 then
	-- 	return "materials/icons/10stars.png"
	-- elseif x >= 0.85 then
	-- 	return "materials/icons/9stars.png"
	-- elseif x >= 0.75 then
	-- 	return "materials/icons/8stars.png"
	-- elseif x >= 0.65 then
	-- 	return "materials/icons/7stars.png"
	-- elseif x >= 0.55 then
	-- 	return "materials/icons/6stars.png"
	-- elseif x >= 0.45 then
	-- 	return "materials/icons/5stars.png"
	-- elseif x >= 0.35 then
	-- 	return "materials/icons/4stars.png"
	-- elseif x >= 0.25 then
	-- 	return "materials/icons/3stars.png"
	-- elseif x >= 0.15 then
	-- 	return "materials/icons/2stars.png"
	-- elseif x >= 0.05 then
	-- 	return "materials/icons/1stars.png"
	-- else
	-- 	return "materials/icons/0stars.png"
	-- end
end

function PANEL:GetMapButton(id)
    for k, v in pairs(self.mapList:GetItems()) do
        if(v.ID == id) then return v end
    end
    
    return false
end

function PANEL:Paint()
    --Derma_DrawBackgroundBlur(self)
    
    local CenterY = getH() / 2
    local CenterX = getW() / 2
    
    surface.SetDrawColor(0, 0, 0, 200)
    surface.DrawRect(0, 0, getW(), getH())
end

function initRatingPanel()
	local thumbsTall = getH() * 0.04
	local thumbsWide = getH() * 0.04
	local _invis = 20

	local ratingPanel = vgui.Create( "DPanel", MapvoteCanvas )
	PMapVote.RatingPanelLink = ratingPanel
	ratingPanel:SetSize(getW() * 0.16, getH() * 0.25)
	ratingPanel:SetPaintBackground( false )
	
	local question = vgui.Create( "DLabel", ratingPanel )
	question:SetPos( 0, 0 )
	question:SetFont("PSY_RatingFont")
	question:SetTextColor(color_white)
	question:SetText( getLocalization("ratingpanel1") )
	question:SizeToContents()

	local _offset = 0

	if PMapVote.Config.GamemodeVote then 
		local questionAppend1 = vgui.Create( "DLabel", ratingPanel )
		questionAppend1:SetPos( 0, question:GetY() + question:GetTall() + 5 )
		questionAppend1:SetFont("PSY_RatingFont")
		questionAppend1:SetTextColor(color_white)
		questionAppend1:SetText( "..."..getLocalization("ratingPanel3").."?" )
		questionAppend1:SizeToContents()
		
		
		local thumbsUp1 = vgui.Create("DImageButton", ratingPanel)
		thumbsUp1:SetPos( thumbsWide * 1, questionAppend1:GetY() + questionAppend1:GetTall() + 5)
		thumbsUp1:SetSize( thumbsWide, thumbsTall )
		thumbsUp1:SetImage("icon16/emoticon_grin.png")
		thumbsUp1:SetAlpha(_invis)

		local thumbsDown1 = vgui.Create("DImageButton", ratingPanel)
		thumbsDown1:SetPos( thumbsWide * 3, questionAppend1:GetY() + questionAppend1:GetTall() + 5)
		thumbsDown1:SetSize( thumbsWide, thumbsTall )
		thumbsDown1:SetImage("icon16/emoticon_unhappy.png")
		thumbsDown1:SetAlpha(_invis)

		thumbsUp1.DoClick = function()
			PMapVote.GamemodeRating = 1
			thumbsUp1:SetAlpha(255)
			thumbsDown1:SetAlpha(_invis)
		end

		thumbsDown1.DoClick = function()
			PMapVote.GamemodeRating = -1
			thumbsUp1:SetAlpha(_invis)
			thumbsDown1:SetAlpha(255)
		end

		if questionAppend1 then _offset = questionAppend1:GetY() + questionAppend1:GetTall() + 5
		else _offset = question:GetY() + question:GetTall() + 5 end
	end

	local questionAppend2 = vgui.Create( "DLabel", ratingPanel )
	questionAppend2:SetPos( 0, _offset + thumbsTall )
	questionAppend2:SetFont("PSY_RatingFont")
	questionAppend2:SetTextColor(color_white)
	questionAppend2:SetText( "..."..getLocalization("ratingPanel4").."?" )
	questionAppend2:SizeToContents()

	local thumbsUp2 = vgui.Create("DImageButton", ratingPanel)
	thumbsUp2:SetPos( thumbsWide * 1, questionAppend2:GetY() + questionAppend2:GetTall() + 5)
	thumbsUp2:SetSize( thumbsWide, thumbsTall )
	thumbsUp2:SetImage("icon16/emoticon_grin.png")
	thumbsUp2:SetAlpha(_invis)

	local thumbsDown2 = vgui.Create("DImageButton", ratingPanel)
	thumbsDown2:SetPos( thumbsWide * 3, questionAppend2:GetY() + questionAppend2:GetTall() + 5)
	thumbsDown2:SetSize( thumbsWide, thumbsTall )
	thumbsDown2:SetImage("icon16/emoticon_unhappy.png")
	thumbsDown2:SetAlpha(_invis)

	thumbsUp2.DoClick = function()
		PMapVote.MapRating = 1
		thumbsUp2:SetAlpha(255)
		thumbsDown2:SetAlpha(_invis)
	end

	thumbsDown2.DoClick = function()
		PMapVote.MapRating = -1
		thumbsUp2:SetAlpha(_invis)
		thumbsDown2:SetAlpha(255)
	end

	sendButton = vgui.Create("DImageButton", ratingPanel)
	sendButton:SetImage(getStarImage("sendbutton"))
	sendButton:SetPos(0, questionAppend2:GetY() + questionAppend2:GetTall() + 10 + thumbsTall)
	sendButton:SetSize( getH() * 0.08, getH() * 0.04 )
	sendButton.DoClick = function()
		--if not (PMapVote.MapRating and PMapVote.GamemodeRating) then return end
		if not PMapVote.MapRating then PMapVote.MapRating = 0 end
		if not PMapVote.GamemodeRating then PMapVote.GamemodeRating = 0 end
		ratingPanel:Remove()
		question:SetText( getLocalization("ratingpanel2") )
		sendRatingResults(PMapVote.GamemodeRating, PMapVote.MapRating)
		surface.PlaySound( "hl1/fvox/blip.wav" )
		--notifyServerWide("Player "..LocalPlayer():Nick().." has rated this map!")
		PMapVote.HasVoted = true
	end

	ratingPanel:SizeToContents()
	ratingPanel:SetSize(ratingPanel:GetWide()-60,ratingPanel:GetTall())
	ratingPanel:SetPos(getW() - ratingPanel:GetWide(),getH() * 3/8)
end

net.Receive( "PSY_MapVoteSendRatingsTable", function( )
    PMapVote.ReceivedRatings = net.ReadTable()
end )

function getGamemodeThumbnail(name)
	if PMapVote.GamemodeThumbnailCache[name] then 
		return PMapVote.GamemodeThumbnailCache[name]
	elseif name == getLocalization("randombutton") then
		PMapVote.GamemodeThumbnailCache[name] = "materials/icons/random.png"
	elseif name == getLocalization("extendbutton") or name == getLocalization("replaybutton") then
		PMapVote.GamemodeThumbnailCache[name] = "materials/icons/replay.png"
	elseif file.Exists( "materials/icons/" .. getGamemodeName(name) .. ".png", "GAME") then
		PMapVote.GamemodeThumbnailCache[name] = "materials/icons/" .. getGamemodeName(name) .. ".png"
	elseif file.Exists( "gamemodes/" .. getGamemodeName(name) .. "/" .. "icon24.png", "GAME") then
		PMapVote.GamemodeThumbnailCache[name] = "gamemodes/" .. getGamemodeName(name) .. "/" .. "icon24.png"
	elseif file.Exists( "maps/thumbs/" .. getGamemodeName(name) .. ".png", "DATA") then
		PMapVote.GamemodeThumbnailCache[name] = "data/maps/thumbs/" .. getGamemodeName(name) .. ".png"
	elseif iconcache[getGamemodeName(name)] then
		PMapVote.GamemodeThumbnailCache[name] = AddonMaterial(iconcache[getGamemodeName(name)])
	else
		PMapVote.GamemodeThumbnailCache[name] =  "materials/icons/gmod_logo.png"
    end
	return PMapVote.GamemodeThumbnailCache[name]
end

function getMapThumbnail(name)
	if PMapVote.MapThumbnailCache[name] then 
		return PMapVote.MapThumbnailCache[name] 
	elseif name == getLocalization("randombutton") then
		PMapVote.MapThumbnailCache[name] = "materials/icons/random.png"
	elseif name == getLocalization("extendbutton") or name == getLocalization("replaybutton") then
		PMapVote.MapThumbnailCache[name] = "materials/icons/replay.png"
	else
		if table.IsEmpty(PMapVote.MapPreviewHierarchy) then table.CopyFromTo(defaultMapPreviewHierarchy, PMapVote.MapPreviewHierarchy) end
		for k,v in ipairs(PMapVote.MapPreviewHierarchy) do
			local directory = v.directory..name..".png"
			if file.Exists(directory, v.path) then
				if v.path == "DATA" then directory = "data/"..directory end
				PMapVote.MapThumbnailCache[name] = directory
				break
			end
		end
	end
	return PMapVote.MapThumbnailCache[name]
end

function getGamemodeName( name )
	if PMapVote.Gamemodes[name] ~= nil then
		return PMapVote.Gamemodes[name]
	else 
		return name
	end
end

local function getGamemodeTitle(name)
	if table.HasValue(PMapVote.Gamemodes, name) then
		return table.KeyFromValue( PMapVote.Gamemodes, name )
	else
		return name
	end
end

function PANEL:Flash(id)
    self:SetVisible(true)

    local bar = self:GetMapButton(id)

    if(IsValid(bar)) then
        timer.Simple( 0.0, function() bar.bgColor = Color( 0, 255, 255 ) surface.PlaySound( "hl1/fvox/blip.wav" ) end )
        timer.Simple( 0.2, function() bar.bgColor = nil end )
        timer.Simple( 0.4, function() bar.bgColor = Color( 0, 255, 255 ) surface.PlaySound( "hl1/fvox/blip.wav" ) end )
        timer.Simple( 0.6, function() bar.bgColor = nil end )
        timer.Simple( 0.8, function() bar.bgColor = Color( 0, 255, 255 ) surface.PlaySound( "hl1/fvox/blip.wav" ) end )
        timer.Simple( 1.0, function() bar.bgColor = Color( 0, 255, 200 ) end )
    end
end

derma.DefineControl("PVoteScreen", "", PANEL, "DPanel")

PMapVote.PingCount = PMapVote.PingCount or 0

net.Receive("MapVote_UpdatePing", function()
    local x = net.ReadInt(32)
    local y = net.ReadInt(32)
    local steamID = net.ReadString()
    local x1 = net.ReadInt(16)
    local y1 = net.ReadInt(16)
	x = getW() / x1 * x
	y = getH() / y1 * y

    PMapVote.PingCount = PMapVote.PingCount + 1
    local pingId = "PingFadeOutTimer" .. tostring(PMapVote.PingCount)
    PMapVote.PingActive = true
	PMapVote.PingStartTime = CurTime()
	PMapVote.PingX = x
	PMapVote.PingY = y
	
    local pingLabel = vgui.Create("DLabel", PMapVote.Panel.Canvas)
    pingLabel:SetPos(x, y)
    pingLabel:SetText(steamID)
    pingLabel:SizeToContents()
    pingLabel:SetTextColor(Color(255, 255, 255, 255))
    pingLabel:SetExpensiveShadow(1, Color(0, 0, 0, 200))

    local function fadeOut()
        local alpha = 255
        return function()
            alpha = alpha - 255 * FrameTime()
            if alpha <= 0 then
                pingLabel:Remove()
                timer.Remove(pingId)
            else
				if IsValid(pingLabel) then
                	pingLabel:SetTextColor(Color(255, 255, 255, alpha))
				end
            end
        end
    end

    timer.Simple(1, function()
        if IsValid(pingLabel) then
            timer.Create(pingId, 0.01, 0, fadeOut())
        end
    end)
end)

hook.Add("HUDPaint", "DrawPingEffect", function()
    if PMapVote.PingActive then
        local alpha = math.max(0, 255 - (CurTime() - PMapVote.PingStartTime) * 255)
        local size = (CurTime() - PMapVote.PingStartTime) * 200
        surface.SetDrawColor(255, 255, 255, alpha)
        surface.DrawCircle(PMapVote.PingX, PMapVote.PingY, size, 255, 255, 255, alpha)
        if alpha == 0 then
            PMapVote.PingActive = false
        end
    end
end)

net.Receive("PSY_mapvote_offerGamemodeTimeLimit", function()
	local timelimit = net.ReadInt(15)
	timer.Create("GamemodeTimeLimitDecrease", 1, 0, function()
		timelimit = timelimit - 1
		if timelimit <= 0 then timer.Remove("GamemodeTimeLimitDecrease") hook.Remove("HUDPaint", "DisplayGamemodeTimeLimit") end
	end)
	hook.Add("HUDPaint", "DisplayGamemodeTimeLimit", function()
		local pos = {["x"] = getW()/2, ["y"] = getH() / 8}
		local boxWidth = 240
		local boxHeight = 80
		local boxX = pos.x - boxWidth / 2
		local boxY = pos.y - boxHeight / 2
		draw.RoundedBox(8, boxX, boxY, boxWidth, boxHeight, Color(137,163,232))
		draw.SimpleText(timelimit.." seconds left", "DermaLarge", pos.x, pos.y, Color(255, 255, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end)
end)

local function uncompressString(xString)
	local jsonString = util.Decompress(xString)
	local xTable = util.JSONToTable(jsonString)
	return xTable
end

local function compressTable(xfile)
	local jsonString = util.TableToJSON(xfile)
	local compressedString = util.Compress(jsonString)
	return compressedString
end
---------------------------------------------------------------------------MapVote Config GUI-------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
local function openAssignMapsPanel() -------------------------------- Assign Maps and Prefixes to Gamemode Panel------------------------------------------------------------------------------
	local panel = vgui.Create("DFrame")
	panel:MakePopup()
	panel:SetSize(getW() * 0.75, getH() * 0.75)
	panel:Center()
	panel:SetTitle("")
	panel.Paint = function(self, w, h)
		draw.RoundedBox(0, 0, 0, w, h, Color(125, 125, 125, 0))
	end

	surface.CreateFont( "ButtonFont", {
		font = "DermaLarge", 
		size = 22,
		weight = 900,
	} )
	local outerFilterPanel = vgui.Create("DPanel", panel)
	outerFilterPanel:SetWide(200)
	outerFilterPanel:SetPos(0,30)
	outerFilterPanel:StretchToParent(nil,nil,nil,100)
	outerFilterPanel.Paint = function(self, w, h)
		draw.RoundedBox(0, 0, 0, w, h, Color(125, 125, 125, 232))
	end
	
	local innerFilterPanel = vgui.Create("DPanel", outerFilterPanel)
	innerFilterPanel:StretchToParent(10,10,10,10)
	innerFilterPanel.Paint = function(self, w, h)
		draw.RoundedBox(14, 0, 0, w, h, Color(255, 255, 255))
	end

	local searchTextFieldLabel = vgui.Create("DLabel", innerFilterPanel)
	searchTextFieldLabel:SetSize(innerFilterPanel:GetWide(), 40)
	searchTextFieldLabel:SetText(" Search")
	searchTextFieldLabel:SetTextColor(Color(78,149,230))
	searchTextFieldLabel:SetFont("DermaLarge")

	local searchTextField = vgui.Create("DTextEntry", innerFilterPanel)
	searchTextField:SetPos(0,30)
	searchTextField:StretchToParent(5,40,5,nil)
	searchTextField:SetPlaceholderText("Search Maps...")
	searchTextField:SetEditable( true )
	searchTextField.OnEnter = function( self )
		chat.AddText( self:GetValue() )
	end

	local selectAllButton = vgui.Create("DButton", innerFilterPanel)
	selectAllButton:SetPos(0,searchTextField:GetY() + 28)
	selectAllButton:StretchToParent(5,nil,5,nil)
	selectAllButton:SetTall(40)
	selectAllButton:SetText("Select All")
	selectAllButton:SetFontInternal("ButtonFont")
	selectAllButton:SetTextColor(Color(255,255,255))
	selectAllButton.Paint = function(self, w, h)
		draw.RoundedBox(6, 0, 0, w, h, Color(128, 197, 240))
	end

	local unSelectAllButton = vgui.Create("DButton", innerFilterPanel)
	unSelectAllButton:SetPos(0,selectAllButton:GetY() + selectAllButton:GetTall() + 2)
	unSelectAllButton:StretchToParent(5,nil,5,nil)
	unSelectAllButton:SetTall(selectAllButton:GetTall())
	unSelectAllButton:SetText("Unselect All")
	unSelectAllButton:SetFontInternal("ButtonFont")
	unSelectAllButton:SetTextColor(Color(255,255,255))
	unSelectAllButton.Paint = function(self, w, h)
		draw.RoundedBox(6, 0, 0, w, h, Color(128, 197, 240))
	end

	local assignToGMButton = vgui.Create("DButton", innerFilterPanel)
	assignToGMButton:SetPos(0,unSelectAllButton:GetY() + unSelectAllButton:GetTall() + 2)
	assignToGMButton:StretchToParent(5,nil,5,nil)
	assignToGMButton:SetTall(selectAllButton:GetTall())
	assignToGMButton:SetText("Assign to...")
	assignToGMButton:SetFontInternal("ButtonFont")
	assignToGMButton:SetTextColor(Color(255,255,255))
	assignToGMButton.Paint = function(self, w, h)
		draw.RoundedBox(6, 0, 0, w, h, Color(128, 197, 240))
	end
	
	local comboGMMenu = vgui.Create("DComboBox", innerFilterPanel) 
	comboGMMenu:SetSize(200,20)
	comboGMMenu:StretchToParent(5,nil,5,nil)
	comboGMMenu:SetPos(assignToGMButton:GetX(), assignToGMButton:GetY() + 42)
	comboGMMenu:SetVisible(false)

	local unassignButton = vgui.Create("DButton", innerFilterPanel) 
	unassignButton:StretchToParent(5,nil,5,nil)
	unassignButton:SetTall(assignToGMButton:GetTall())
	unassignButton:SetPos(comboGMMenu:GetX(), comboGMMenu:GetY() +25)
	unassignButton:SetText("Unassign")
	unassignButton:SetFontInternal("ButtonFont")
	unassignButton:SetTextColor(Color(255,255,255))
	unassignButton.Paint = function(self, w, h)
		draw.RoundedBox(6, 0, 0, w, h, Color(128, 197, 240))
	end

	outerFilterPanel:SetTall(panel:GetTall() - 50)
	innerFilterPanel:SetTall(outerFilterPanel:GetTall() - 40)

	local dprop = vgui.Create("DPropertySheet", panel)
	dprop:StretchToParent(outerFilterPanel:GetWide(),0,33,0)
	dprop:DockMargin(10, 25, 10, 10)
	dprop.Paint = function(self, w, h)
		draw.RoundedBox(20, 0, 0, w, h, Color(125, 125, 125, 232))
	end
	
	selectAllButton.DoClick = function()
		selectAllButton.Paint = function(self, w, h)
			draw.RoundedBox(6, 0, 0, w, h, Color(206, 236, 255))
		end
		timer.Simple(0.1, function() 
			selectAllButton.Paint = function(self, w, h)
				draw.RoundedBox(6, 0, 0, w, h, Color(128, 197, 240))
			end
		end)

		if not table.IsEmpty(dprop:GetActiveTab():GetPanel():GetItems()) then
			for _,child in ipairs(dprop:GetActiveTab():GetPanel():GetItems()) do
				local xchild = child:GetChildren()[1]:GetChildren()[2]
				if not xchild:GetChecked() and child:IsVisible() then
					xchild:SetChecked(true)
				end
			end
		end
	end

	unSelectAllButton.DoClick = function()
		unSelectAllButton.Paint = function(self, w, h)
			draw.RoundedBox(6, 0, 0, w, h, Color(206, 236, 255))
		end
		timer.Simple(0.1, function() 
			unSelectAllButton.Paint = function(self, w, h)
				draw.RoundedBox(6, 0, 0, w, h, Color(128, 197, 240))
			end
		end)

		if not table.IsEmpty(dprop:GetActiveTab():GetPanel():GetItems()) then
			for _,child in ipairs(dprop:GetActiveTab():GetPanel():GetItems()) do
				local xchild = child:GetChildren()[1]:GetChildren()[2]

				if xchild:GetChecked() and child:IsVisible() then
					xchild:SetChecked(false)
				end
			end
		end
	end

	searchTextField.OnChange = function(self)
		local searchText = searchTextField:GetText():lower()

		for _, xchild in ipairs(dprop:GetActiveTab():GetPanel():GetItems()) do
			local child = xchild:GetChildren()[2]

			if IsValid(child) and child:GetName() == "DLabel" then
				if string.find(child:GetText():lower(), searchText) then
					xchild:SetVisible(true)
				else
					xchild:SetVisible(false)
				end
			end
		end
		dprop:GetActiveTab():GetPanel():GetCanvas():InvalidateLayout(true)
	end

	
	local function addContentToPanel(pnl, title, amount, blacklisted )
		local tabName = dprop:GetActiveTab():GetText()
		local mapPanel = vgui.Create("DPanel", pnl)
		mapPanel:SetSize(200,240)
		mapPanel:SetBackgroundColor(Color(0, 0, 0, 0))
		if amount and tabName != "All Maps" then mapPanel:SetTooltip("Rightclick to show matching maps") end

		local mapImage = vgui.Create("DImageButton", mapPanel)
		mapImage:SetSize(200,200)
		mapImage:SetPos(0,0)
		mapImage:SetMaterial(getMapThumbnail(title) or "icon16/map.png")
		if title == "nil" or title == "" then mapImage:SetMaterial("icon16/delete.png") end

		local mapImageCheckbox = vgui.Create("DCheckBox", mapImage)
		mapImageCheckbox:SetSize(25,25)
		mapImageCheckbox:SetPos(mapImage:GetWide() - mapImageCheckbox:GetWide(),0)
		mapImage.DoClick = function()
			mapImageCheckbox:Toggle()
		end
		if blacklisted then
			local mapImageCross = vgui.Create("DImage", mapImage)
			mapImageCross:SetSize(50,50)
			mapImageCross:SetPos(0,0)
			mapImageCross:SetMaterial("icon16/cross.png")
			mapPanel:SetTooltip("Is ULX blacklisted")
		end

		local mapLabel = vgui.Create("DLabel", mapPanel)
		mapLabel:SetText(title)
		if title == "nil" or title == "" then mapLabel:SetText("nil") end

		mapLabel:SetSize(200,40)
		mapLabel:SetPos(0,mapPanel:GetTall() - mapLabel:GetTall())
		mapLabel:SetTextColor(Color(0, 0, 0))
		mapLabel:SetContentAlignment(5)
		mapLabel.Paint = function(self, w, h)
			draw.RoundedBox(8, 0, 0, w, h, Color(134, 191, 255))
		end

		if tabName != "All Maps" and tabName != "ULX Blacklist" then 
			mapImage.DoRightClick = function()
				pnl:Clear()
				net.Start("PSY_MapVote_requestMatchingMapsForPrefix")
					net.WriteString(mapLabel:GetText())
					net.WriteString(tabName)
				net.SendToServer()
			end
		end

		if amount then
			local countLabel = vgui.Create("DLabel", mapLabel)
			countLabel:SetText(amount.." matching Maps")
			countLabel:SetSize(200,40)
			countLabel:SetPos(0,14)
			countLabel:SetTextColor(Color(68, 68, 68))
			countLabel:SetContentAlignment(5)
			countLabel.Paint = function(self, w, h)
				draw.RoundedBox(0, 0, 0, w, h, Color(255, 255, 255, 0))
			end
		end
		pnl:AddItem(mapPanel)
	end

	local function requestAllMapsTab()
		net.Start("PSY_MapVote_requestAllMapsForAssignMaps")
		net.SendToServer()
	end
	local TabToPnlList = {}

	local scrollP = vgui.Create("DPanelList", dprop) --all maps tab
	TabToPnlList["All Maps"] = scrollP
	scrollP:SetSpacing(4)
	scrollP:SetPadding(4)
	scrollP:EnableHorizontal(true)
	scrollP:EnableVerticalScrollbar()
	local icon = "icon16/world.png"
	local sheet = dprop:AddSheet("All Maps", scrollP, icon)
	dprop:GetItems()[1].Tab:GetChildren()[1]:SetSize(16,16)
	
	requestAllMapsTab()

	net.Receive("PSY_MapVote_offerAllMapsForAssignMaps", function(len, ply)
		local compressedLength = net.ReadUInt(32)
		local compressedString = net.ReadData(compressedLength)
		local fileContent = uncompressString(compressedString)

		local blackListTable = net.ReadTable()
		TabToPnlList["All Maps"]:Clear()
		
		for x,y in pairs(fileContent) do
			local map = y
			addContentToPanel( scrollP, map, nil, table.HasValue(blackListTable, map) )
		end
	end)


	net.Start("PSY_MapVote_requestGamemodesForAssignMaps")
	net.SendToServer()

	net.Receive("PSY_MapVote_offerGamemodesForAssignMaps", function(len, ply)
		local installedGamemodes = net.ReadTable()
		table.insert(installedGamemodes, 1, {["name"] = "ULX Blacklist", ["title"] = "ULX Blacklist", ["workshopid"] = nil})

		for k, v in ipairs(installedGamemodes) do --gamemode specific tab
			local scrollP = vgui.Create("DPanelList", dprop)
			TabToPnlList[v.name] = scrollP
			scrollP:SetSpacing(4)
			scrollP:SetPadding(4)
			scrollP:EnableHorizontal(true)
			scrollP:EnableVerticalScrollbar()
	
			local icon = getGamemodeThumbnail(v.name, v.workshopid)
			if v.name == "ULX Blacklist" then icon = "icon16/cross.png" end
			local sheet = dprop:AddSheet(v.title, scrollP, icon)
			
			dprop:GetItems()[k + 1].Tab:GetChildren()[1]:SetSize(16,16)
		end
	end)

	local function assignMapsToGamemode_request(tabName)
		local tabNameSend = getGamemodeName(tabName)

		net.Start("PSY_MapVote_requestGamemodesForAssignMaps_fileContent")
			net.WriteString(tabNameSend)
		net.SendToServer()
	end

	function dprop:OnActiveTabChanged( old, new )
		local xtext = tostring(new:GetText())
		if xtext == "All Maps" then
			requestAllMapsTab()
		else
			assignMapsToGamemode_request(xtext)
		end
		
	end

	net.Receive("PSY_MapVote_offerGamemodesForAssignMaps_fileContent", function(len, ply)
		local tabName = net.ReadString()
		if tabName == "ULX Blacklist" then
			local ulxBlackList = net.ReadTable()
			TabToPnlList[tabName]:Clear()

			for k,v in ipairs(ulxBlackList) do
				addContentToPanel(TabToPnlList[tabName], v, nil, true)
			end
		else
			local gamemodeMapList = net.ReadTable()
			local mapCount = net.ReadTable()
			local blackListTable = net.ReadTable() or {}

			TabToPnlList[tabName]:Clear()

			for k,v in ipairs(gamemodeMapList) do
				addContentToPanel(TabToPnlList[tabName], v, mapCount[v] or 0, table.HasValue(blackListTable, v))
			end
		end
	end)

	local function sendNewAssignedMaps(gamemodeName, mapsList)
		local compressedTable = compressTable(mapsList)

		net.Start("PSY_MapVote_assignMapsToGamemode")
			net.WriteString(gamemodeName)
			net.WriteUInt(#compressedTable, 32)
			net.WriteData(compressedTable, #compressedTable)
		net.SendToServer()

	end

	local function sendUnassignedMaps(gamemodeName, mapsList)
		local compressedTable = compressTable(mapsList)

		net.Start("PSY_MapVote_unassignMapsFromGamemode")
			net.WriteString(gamemodeName)
			net.WriteUInt(#compressedTable, 32)
			net.WriteData(compressedTable, #compressedTable)
		net.SendToServer()
	end

	assignToGMButton.DoClick = function()
		local toAssignMaps = {}
		comboGMMenu:Clear()
		
		assignToGMButton.Paint = function(self, w, h)
			draw.RoundedBox(6, 0, 0, w, h, Color(206, 236, 255))
		end

		timer.Simple(0.1, function() 
			assignToGMButton.Paint = function(self, w, h)
				draw.RoundedBox(6, 0, 0, w, h, Color(128, 197, 240))
			end
		end)

		for _,child in ipairs(dprop:GetActiveTab():GetPanel():GetItems()) do
			local xchild = child:GetChildren()[1]:GetChildren()[2] --DCheckBox
			if xchild:GetChecked() then
				table.insert(toAssignMaps, child:GetChildren()[2]:GetText() )
			end
		end

		if not table.IsEmpty(dprop:GetActiveTab():GetPanel():GetItems()) and not table.IsEmpty(toAssignMaps) then
			comboGMMenu:SetVisible(true)
			comboGMMenu:SetSortItems( false )
			for k,v in ipairs(dprop:GetItems()) do
				if not (v.Name == "All Maps") then
					comboGMMenu:AddChoice( v.Name, nil, nil, getGamemodeThumbnail(getGamemodeName(v.Name)) )
				end
			end
			timer.Simple(0, function() 
				comboGMMenu:OpenMenu()
				comboGMMenu:SetMouseInputEnabled(true)
				comboGMMenu:SetKeyboardInputEnabled(false)
			end)
			function comboGMMenu:OnSelect( index, gmode, data )
				self:SetValue( "" )
				sendNewAssignedMaps(getGamemodeName(gmode), toAssignMaps)
				comboGMMenu:SetVisible(false)
			end
		end
		
	end

	unassignButton.DoClick = function()
		if dprop:GetActiveTab():GetText() == "All Maps" then return end
		local toUnassignMaps = {}
		unassignButton.Paint = function(self, w, h)
			draw.RoundedBox(6, 0, 0, w, h, Color(206, 236, 255))
		end

		timer.Simple(0.1, function() 
			unassignButton.Paint = function(self, w, h)
				draw.RoundedBox(6, 0, 0, w, h, Color(128, 197, 240))
			end
		end)

		for _,child in ipairs(dprop:GetActiveTab():GetPanel():GetItems()) do
			local xchild = child:GetChildren()[1]:GetChildren()[2] --DCheckBox
			if xchild:GetChecked() then
				table.insert(toUnassignMaps, child:GetChildren()[2]:GetText() )
			end
		end
		if not table.IsEmpty(dprop:GetActiveTab():GetPanel():GetItems()) and not table.IsEmpty(toUnassignMaps) then
			sendUnassignedMaps(getGamemodeName(dprop:GetActiveTab():GetText()), toUnassignMaps)
			dprop:GetActiveTab():GetPanel():Clear() 
			
			timer.Simple(0, function() dprop:OnActiveTabChanged(dprop:GetActiveTab(), dprop:GetActiveTab()) end)
		end
		
	end
	


	local function sendMapFromText(tabName, text)
		local formattedString = string.Replace( text, ",", "\n" )
		local inputTable = string.Explode("\n", formattedString)

		net.Start("PSY_MapVote_addMapFromText")
			net.WriteString(tabName)
			net.WriteTable(inputTable)
		net.SendToServer()
	end


	local addFromText = vgui.Create("DButton", innerFilterPanel) 
	addFromText:StretchToParent(5,nil,5,nil)
	addFromText:SetTall(unassignButton:GetTall())
	addFromText:SetPos(unassignButton:GetX(), unassignButton:GetY() + unassignButton:GetTall() + 2)
	addFromText:SetText("Manual Add")
	addFromText:SetFontInternal("ButtonFont")
	addFromText:SetTextColor(Color(255,255,255))
	addFromText.Paint = function(self, w, h)
		draw.RoundedBox(6, 0, 0, w, h, Color(128, 197, 240))
	end
	addFromText.DoClick = function()
		local frame = vgui.Create("DFrame",panel)
		frame:SetSize(300, 200)
		frame:Center()
		frame:SetTitle("Enter Prefix or Map Name")
		frame:SetVisible(true)
		frame:SetDraggable(true)
		frame:MakePopup()

		local textEntry = vgui.Create("DTextEntry", frame)
		textEntry:SetMultiline(true)
		textEntry:SetPos(0, 40)
		textEntry:StretchToParent(5,50,5,27)
		textEntry:SetPlaceholderText( "Can be prefix e.g.\n ttt_,cs_,de_ or map name e.g. ttt_minecraft_b5" )

		local gmCombBox = vgui.Create("DComboBox", frame)
		gmCombBox:SetSize(textEntry:GetWide(),20)
		gmCombBox:SetPos(5, textEntry:GetY() - 20)
		gmCombBox:SetValue("Select Gamemode...")
		for k,v in ipairs(dprop:GetItems()) do
			if not (v.Name == "All Maps") then
				gmCombBox:AddChoice( v.Name, nil, nil, getGamemodeThumbnail(getGamemodeName(v.Name)) )
			end
		end
		gmCombBox:SetSortItems( false )

		local submitButton = vgui.Create("DButton", frame)
		submitButton:Dock(BOTTOM)
		submitButton:SetText("Submit")

		submitButton.DoClick = function()
			local enteredText = textEntry:GetValue()
			if gmCombBox:GetValue() == "Select Gamemode..." or gmCombBox:GetValue() == "Please choose a Gamemode!" then 
				gmCombBox:SetValue("Please choose a Gamemode!")
				return
			else
				sendMapFromText(getGamemodeName(gmCombBox:GetValue()),enteredText)
				frame:Close()
			end
		end
	end

	local refreshTabButton = vgui.Create("DButton", innerFilterPanel) 
	refreshTabButton:StretchToParent(5,nil,5,nil)
	refreshTabButton:SetTall(addFromText:GetTall())
	refreshTabButton:SetPos(addFromText:GetX(), addFromText:GetY() + addFromText:GetTall() + 2)
	refreshTabButton:SetText("Refresh Tab")
	refreshTabButton:SetFontInternal("ButtonFont")
	refreshTabButton:SetTextColor(Color(255,255,255))
	refreshTabButton.Paint = function(self, w, h)
		draw.RoundedBox(6, 0, 0, w, h, Color(128, 197, 240))
	end
	refreshTabButton.DoClick = function()
		dprop:OnActiveTabChanged(dprop:GetActiveTab(), dprop:GetActiveTab())
	end


	net.Receive("PSY_MapVote_offerMatchingMapsForPrefix", function(len, ply)
		local tabName = net.ReadString()
		local xtable = net.ReadTable()
		local blackListTable = net.ReadTable() or {}

		for k,v in ipairs(xtable) do
			addContentToPanel( TabToPnlList[getGamemodeName(tabName)], v, nil, table.HasValue(blackListTable, v) )
		end
	end)
end


---------------------------------------------------------------------------GENERAL MAPVOTE MENU GUI-------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------


local function MapVote_CreateGUI()

	local function LoadGamemodeNameList()
		net.Start("PSY_MapVote_LoadGamemodeNameList")
		net.SendToServer()
	end

	local function LoadConfig()
		net.Start("PSY_MapVote_LoadConfig")
		net.SendToServer()
	end

	local function SaveConfig(xtext)
		local fileContent = xtext
		net.Start("PSY_MapVote_SaveConfig")
			net.WriteTable(fileContent)
		net.SendToServer()
	end
	
	local function LoadGameModes()
		net.Start("PSY_MapVote_LoadGameModes")
		net.SendToServer()
	end

	local function LoadEnabledGamemodes()
		net.Start("PSY_MapVote_LoadEnabledGameModes")
		net.SendToServer()
	end
	
	local function SaveEnabledGamemodes(xtable)
		local fileContent = xtable
		net.Start("PSY_MapVote_SaveEnabledGameModes")
			net.WriteTable(fileContent)
		net.SendToServer()
	end
	
	
	local function LoadGamemodePlayerCount()
		net.Start("PSY_MapVote_LoadGamemodePlayerCount")
		net.SendToServer()
	end
	
	local function SaveGamemodePlayerCount(xtext)
		local fileContent = xtext
		net.Start("PSY_MapVote_SaveGamemodePlayerCount")
			net.WriteTable(fileContent)
		net.SendToServer()
	end

	local function LoadMapPlayerCount()
		net.Start("PSY_MapVote_LoadMapPlayerCount")
		net.SendToServer()
	end

	local function SaveMapPlayerCount(xtext)
		local fileContent = xtext
		net.Start("PSY_MapVote_SaveMapPlayerCount")
			net.WriteTable(fileContent)
		net.SendToServer()
	end
	
	local function LoadGamemodesDesc()
		net.Start("PSY_MapVote_LoadGamemodesDesc")
		net.SendToServer()
	end

	local function SaveGamemodesDesc(xtext)
		local fileContent = xtext
		net.Start("PSY_MapVote_SaveGamemodesDesc")
			net.WriteTable(fileContent)
		net.SendToServer()
	end

	local function LoadAutoCommands()
		net.Start("PSY_MapVote_LoadAutoCommands")
		net.SendToServer()
	end

	local function SaveAutoCommands(xtext)
		local fileContent = xtext
		net.Start("PSY_MapVote_SaveAutoCommands")
			net.WriteTable(fileContent)
		net.SendToServer()
	end

	local function LoadMapPreviewHierarchy()
		net.Start("PSY_MapVote_LoadMapPreviewHierarchy")
		net.SendToServer()
	end

	local function SaveMapPreviewHierarchy(xtext)
		local fileContent = xtext
		net.Start("PSY_MapVote_SaveMapPreviewHierarchy")
			net.WriteTable(fileContent)
		net.SendToServer()
	end
	
	local function LoadRatingResults()
		net.Start("PSY_MapVote_LoadRatingResults")
		net.SendToServer()
	end
	
	local function SaveRatingResults(xtext)
		local fileContent = compressTable(xtext)
		net.Start("PSY_MapVote_SaveRatingResults")
			net.WriteUInt(#fileContent, 32)
			net.WriteData(fileContent, #fileContent)
		net.SendToServer()
	end
	
	local function LoadStatistics()
		net.Start("PSY_MapVote_LoadStatistics")
		net.SendToServer()
	end
	
	local function SaveStatistics(xtext)
		local fileContent = compressTable(xtext)

		net.Start("PSY_MapVote_SaveStatistics")
			net.WriteUInt(#fileContent, 32)
			net.WriteData(fileContent, #fileContent)
		net.SendToServer()
	end
	
	local function LoadRecentMaps()
		net.Start("PSY_MapVote_LoadRecentMaps")
		net.SendToServer()
	end
	
	local function SaveRecentMaps(xtext)
		local fileContent = xtext
		net.Start("PSY_MapVote_SaveRecentMaps")
			net.WriteTable(fileContent)
		net.SendToServer()
	end

	-- local function LoadCSSMaps()
	-- 	net.Start("PSY_MapVote_LoadCSSMaps")
	-- 	net.SendToServer()
	-- end

	-- local function SaveCSSMaps(xtext)
	-- 	local fileContent = xtext
	-- 	net.Start("PSY_MapVote_SaveCSSMaps")
	-- 		net.WriteTable(fileContent)
	-- 	net.SendToServer()
	-- end

	local function LoadConVars()
		LoadGameModes()
		net.Start("mapvote_requestGUIConVars")
		net.SendToServer()
	end

	local function LoadInstalledAddons()
		net.Start("PSY_MapVote_LoadInstalledAddons")
		net.SendToServer()
	end

	local function LoadInstalledMaps()
		net.Start("PSY_MapVote_LoadInstalledMaps")
		net.SendToServer()
	end

	local function LoadConCommands()
		net.Start("PSY_MapVote_LoadConCommands")
		net.SendToServer()
	end

	local function LoadUsefulAddons()
		net.Start("PSY_MapVote_LoadUsefulAddons")
		net.SendToServer()
	end

	local function LoadCleanupData()
		net.Start("PSY_MapVote_LoadCleanupData")
		net.SendToServer()
	end

	local frame21 = vgui.Create("DFrame")
	--frame21:SetSize(800, 600)
	frame21:SetSize(getW() * 0.5, getH() * 0.51)
	frame21:Center()
	--frame21:SetTitle("Config Editor")
	frame21:SetTitle("MapVote Config Editor")
	frame21:SetVisible(true)
	frame21:SetDraggable(true)
	frame21:ShowCloseButton(true)
	frame21:SetDeleteOnClose( true )
	frame21:MakePopup()
	frame21.Paint = function(self, w, h)
		draw.RoundedBox(5, 0, 0, w, h, Color(116, 149, 172))
	end

	local MVGuiPanel = vgui.Create("DPropertySheet", frame21)
	MVGuiPanel:SetPos(5, 30)
	MVGuiPanel:SetSize(frame21:GetWide() - 10, frame21:GetTall() - 35)
	LoadGamemodeNameList()

	local functiontable = {
		["Gamemode Prefixes"] = LoadGameModes,
		["Gamemodes Enabler"] = LoadEnabledGamemodes,
		["PlayerCountDependingGameModes"] = LoadGamemodePlayerCount,
		["PlayerCountDependingMaps"] = LoadMapPlayerCount,
		["GamemodesDesc"] = LoadGamemodesDesc,
		["AutoCommands"] = LoadAutoCommands,
		["MapPreviewHierarchy"] = LoadMapPreviewHierarchy,
		["RatingResults"] = LoadRatingResults,
		["Statistics"] = LoadStatistics,
		["RecentMaps"] = LoadRecentMaps,
		["Round Limits"] = LoadConVars,
		["UsefulAddons"] = LoadUsefulAddons,
		["ConCommands"] = LoadConCommands,
		["InstalledAddons"] = LoadInstalledAddons,
		["InstalledMaps"] = LoadInstalledMaps
	}

	local tooltips = {
		["Config"] = "Change Map Vote Addon Configuration",
		["Gamemode Prefixes"] = "Change Map Prefixes for Gamemodes",
		["Gamemodes Enabler"] = "Enable or Disable Gamemodes during Gamemode Votes",
		["PlayerCountDependingGameModes"] = "Change Player Limits for a Gamemode to appear in Gamemode Votes",
		["PlayerCountDependingMaps"] = "Change Player Limits for a Map depending on amount of players",
		["GamemodesDesc"] = "Change Gamemode Descriptions shown during a Gamemode Vote",
		["AutoCommands"] = "Have Console commands run automatically on loading a gamemode",
		["MapPreviewHierarchy"] = "Change the order in which the client's game looks through files to find suitable map thumbnails for each map",
		["RatingResults"] = "Change Rating and Rating Count for Maps and Gamemodes",
		["Statistics"] = "Change Playcount Statistics of Maps and Gamemodes",
		["RecentMaps"] = "Change recently played Maps (only applies with Config>MapCooldown)",
		["Round Limits"] = "Set round or time limits before a MapVote is started",
		["UsefulAddons"] = "Here are some useful addons for your server",
		["InstalledAddons"] = "A List of All installed Addons on the Server",
		["InstalledMaps"] = "A List of All installed Maps on the Server",
		["Cleanup"] = "Automatically delete unused Maps and Gamemodes from save files"
		
	}

	function MVGuiPanel:OnActiveTabChanged( old, new )
		local xtext = tostring(new:GetText())
		if functiontable[xtext]!=nil then
			functiontable[xtext]()
		end
	end

	
	
	-- Config Tab
	local configPanel21 = vgui.Create("DScrollPanel", MVGuiPanel)
	configPanel21.Paint = function(self, w, h)
		draw.RoundedBox(0, 0, 0, w, h, Color(255, 255, 255))
	end

	--Color(147, 190, 219, 255)
	
	net.Receive("PSY_MapVote_SendConfig", function()
		configPanel21:Clear()
		configPanel21:Dock(FILL)
		local fileContent = net.ReadTable()
		local configTooltips = {
			["ReplayMapButton"] = "Allows to vote to replay the current Gamemode and Map",
			["GamemodesAndMapsHaveRatings"] = "Shows Ratings for Gamemodes and Maps",
			["Statistics"] = "Shows a Playcount Statistic for Gamemodes and Maps",
			["GamemodeVote"] = "Enable or disable Gamemode Vote to only vote for Maps",
			["PlayercountDependingGamemodes"] = "Removes/Adds Gamemodes from Gamemode Vote if there's more/less players than specified",
			["PlayercountDependingMaps"] = "Removes/Adds Maps from Mapvote if there's more/less players than specified or only shows a warning",
			["handlePlayercountAffectedMaps"] = "How to handle maps that are affected by the map player limit? Show warning or remove them from the Mapvote?",
			["AdminsHaveMoreVotePower"] = "Gives Admins two Votes at once instead of one",
			["PlayersCanPingDuringVote"] = "Allow Players to send out small Pings during Votes",
			["ColorUnplayedMapsGray"] = "Colors unplayed Gamemode/Map Names in a darker grey",
			["MapCooldown"] = "Cooldown for Maps before reappearing in Map Vote (applies MapsBeforeRevote)",
			["GamemodeCooldown"] = "Cooldown for Gamemodes before reappearing in Gamemode Vote (applies GamemodesBeforeRevote)",
			["FilterCSSMaps"] = "Removes Maps that contain CSS content from Map Votes",
			["MapsBeforeRevote"] = "If MapCooldown is true, specifies how many maps to play before a played Map reappears in Map Vote",
			["GamemodesBeforeRevote"] = "If GamemodeCooldown is true, specifies how many gamemodes to play before a recently played gamemode reappears in Gamemode Vote",
			["MapvoteTimeLimit"] = "How long a Map Vote lasts in seconds",
			["SortMapsBy"] = "What to sort Gamemodes and Maps by",
			["SandboxCountdown"] = "How long to switch from Sandbox to voted Gamemode/Map in seconds",
			["RTVPlayerPercent"] = "What Percentage of players have to type !rtv to start a Vote",
			["StartMapvoteCooldown"] = "How long in seconds before there can be a new Vote after one was unsuccessful",
			["MapLimit"] = "How many selectable Maps to show during a Map Vote",
			["GamemodeTimeLimit"] = "How long a Gamemode Vote lasts in seconds",
			["RTVCooldownAfterMapChange"] = "How long in seconds after a Map Change before players can use !rtv",
			["voteWinnerMode"] = "Set the method to determine the mapvote winner",
			["RTVMinimumPlayersRequired"] = "How many players need to be on the server in order for the RTV feature to be enabled",
			["advertisementText"] = "Display a text in the top right of the mapvote screen",
			["CooldownBetweenRTVs"] = "Prevent people spamming !rtv and !unrtv by setting a cooldown (in seconds)",
			["MapSelectionMode"] = "How should the maps for the mapvote be selected if there's not enough space to fit them all?",
			["UseSteamRatings"] = "Load Map and Gamemode Ratings from steam workshop. If disabled, will use a fresh local file instead",
			["allowRTV"] = "Enable or disable 'Rock The Vote' which allows for starting a mapvote if enough players call !rtv in chat"
		}
		
		local tempval
		local function AddElementToConfigPanel(panel, key, value, tooltip)
			if isbool(value) then
				local checkbox = vgui.Create("DCheckBoxLabel", panel)
				checkbox:Dock(TOP)
				checkbox:SetSize(300, 20)
				checkbox:SetText(key)
				checkbox:SetTextColor(Color(0,0,0))
				checkbox:SetChecked(value)
				checkbox:SetTooltip(tooltip)
				checkbox:DockMargin( 10, 5, 40, 0 )
				function checkbox:OnChange( xvalue )
					fileContent[key] = xvalue
					SaveConfig(fileContent)
				end
			elseif isnumber(value) then
				local slider = vgui.Create("DNumSlider", panel)
				slider:Dock(TOP)
				slider.Label:SetTextColor(Color(0, 0, 0))
				slider:SetText(key)
				if key == "RTVCooldownAfterMapChange" or key == "SandboxCountdown" then 
					slider:SetMinMax(1, 800) 
				else
					slider:SetMinMax(1, 100)
				end
				slider:SetDecimals(0)
				slider:SetValue(math.Round( tonumber(value), 0 ))
				slider:SetTooltip(tooltip)
				slider:DockMargin( 10, 5, 40, 0 )
				function slider:OnValueChanged( xvalue )	
					local roundedValue = math.Round( xvalue, 0 )
					slider:SetValue(roundedValue)
					tempval = roundedValue
					if not timer.Exists("isEditingTimer") then
						timer.Create( "isEditingTimer", 0.5, 0, function() 
							if not slider:IsEditing() then
								fileContent[key] = tempval
								SaveConfig(fileContent)
								timer.Remove("isEditingTimer")
							end
						end )
					end
				end
			elseif key == "advertisementText" then
				local textLabel = vgui.Create("DLabel", panel)
				textLabel:Dock(TOP)
				textLabel:SetText(key)
				textLabel:SetTextColor(Color(0, 0, 0))
				textLabel:DockMargin(10, 5, 40, 0)

				local textEntry = vgui.Create("DTextEntry", panel)
				textEntry:Dock(TOP)
				textEntry:SetValue(value)
				textEntry:SetTooltip(tooltip)
				textEntry:DockMargin(10, 5, 40, 0)

				textEntry.OnLoseFocus = function( self )
					fileContent[key] = self:GetValue()
					SaveConfig(fileContent)
				end
			elseif isstring(value) then
				local dropdownLabel = vgui.Create("DLabel", panel)
				dropdownLabel:Dock(TOP)
				dropdownLabel:SetText(key)
				dropdownLabel:SetTextColor(Color(0, 0, 0))
				dropdownLabel:DockMargin( 10, 5, 40, 0 )

				local dropdown = vgui.Create("DComboBox", panel)
				dropdown:Dock(TOP)
				local choices = {}
				if key == "SortMapsBy" then
					choices = {"name", "rating", "random", "playcount"}
				elseif key == "Language" then
					choices = table.GetKeys( LanguageCode )
				elseif key == "voteWinnerMode" then
					choices = {"Most Votes wins","Least Votes wins","Random from all Voted","Weighted by Amount of Votes"}
				elseif key == "MapSelectionMode" then
					choices = {"Random","Highest Rating","Least Played","50/50 Highest Rating & Least Played"}
				elseif key == "handlePlayercountAffectedMaps" then
					choices = {"Show indicator","Remove from Mapvote"}
				end

				for _, v in ipairs(choices) do
					dropdown:AddChoice(v)
				end
				dropdown:SetValue(value)
				dropdown:SetTooltip(tooltip)
				dropdown:DockMargin( 10, 5, 40, 0 )
				function dropdown:OnSelect( index, text, data )
					fileContent[key] = text
					SaveConfig(fileContent)
				end
			end
		end

		local boolElements = {}
		local numElements = {}
		local textElements = {}
	
		for i, text in SortedPairs(fileContent) do
			if isbool(text) then
				table.insert(boolElements, {i, text})
			elseif isnumber(text) then
				table.insert(numElements, {i, text})
			elseif isstring(text) then
				table.insert(textElements, {i, text})
			end
		end
	
		table.sort(boolElements, function(a, b) return a[1] < b[1] end)
		table.sort(numElements, function(a, b) return a[1] < b[1] end)
		table.sort(textElements, function(a, b) return a[1] < b[1] end)
	
		for _, element in ipairs(boolElements) do
			AddElementToConfigPanel(configPanel21, element[1], element[2], configTooltips[element[1]])
		end
		for _, element in ipairs(numElements) do
			AddElementToConfigPanel(configPanel21, element[1], element[2], configTooltips[element[1]])
		end
		for _, element in ipairs(textElements) do
			AddElementToConfigPanel(configPanel21, element[1], element[2], configTooltips[element[1]])
		end
	end)
	
	MVGuiPanel:AddSheet("Config", configPanel21, "icon16/wrench_orange.png")
	LoadConfig()


	local function OpenTwoInputRequest(title, message, default1, default2, onConfirm)
		local frame = vgui.Create("DFrame")
		frame:SetTitle(title)
		frame:SetSize(400, 180)
		frame:Center()
		frame:MakePopup()
	
		local label = vgui.Create("DLabel", frame)
		label:SetPos(10, 30)
		label:SetSize(380, 20)
		label:SetText(message)
	
		local textEntry1 = vgui.Create("DTextEntry", frame)
		textEntry1:SetPos(10, 60)
		textEntry1:SetSize(380, 20)
		textEntry1:SetPlaceholderText(default1 or "")
	
		local textEntry2 = vgui.Create("DTextEntry", frame)
		textEntry2:SetPos(10, 90)
		textEntry2:SetSize(380, 20)
		textEntry2:SetPlaceholderText(default2 or "")
	
		local confirmButton = vgui.Create("DButton", frame)
		confirmButton:SetText("OK")
		confirmButton:SetPos(10, 120)
		confirmButton:SetSize(185, 30)
		confirmButton.DoClick = function()
			local val1 = textEntry1:GetValue()
			local val2 = textEntry2:GetValue()
			frame:Close()
			if onConfirm then onConfirm(val1, val2) end
		end
	
		local cancelButton = vgui.Create("DButton", frame)
		cancelButton:SetText("Cancel")
		cancelButton:SetPos(205, 120)
		cancelButton:SetSize(185, 30)
		cancelButton.DoClick = function()
			frame:Close()
		end
	end

	-- GameMode Prefixes Tab
	local gameModesPanel21 = vgui.Create("DPanel", MVGuiPanel)
	gameModesPanel21:SetBackgroundColor(Color(240, 240, 240))

	net.Receive("PSY_MapVote_SendGameModes", function()
		gameModesPanel21:Clear()
		local fileContent = net.ReadTable()
		
		local gameModesPrefixList = vgui.Create("DListView", gameModesPanel21)
		gameModesPrefixList:Dock(FILL)
		gameModesPrefixList:AddColumn("Gamemode"):SetFixedWidth(160)
		gameModesPrefixList:AddColumn("Map Prefixes")
		--gameModesPrefixList:SetSize(500,500)
		for k,v in pairs(fileContent) do
			gameModesPrefixList:AddLine(getGamemodeTitle(k),util.TableToJSON(v)):SetTooltip(k)
		end
		gameModesPrefixList:SortByColumn( 1 )

		local assignMapsToGamemodeButton = vgui.Create("DButton", gameModesPanel21)
		assignMapsToGamemodeButton:SetText("Assign Maps and Prefixes to Gamemodes")
		assignMapsToGamemodeButton:SetSize(100, 30)
		assignMapsToGamemodeButton:Dock(BOTTOM)
		assignMapsToGamemodeButton.Paint = function(self, w, h)
			draw.RoundedBox(0, 0, 0, w, h, Color(202, 232, 253))
		end
		
		assignMapsToGamemodeButton.DoClick = function()
			frame21:Remove()
			openAssignMapsPanel()
		end
	end)

	MVGuiPanel:AddSheet("Gamemode Prefixes", gameModesPanel21, "icon16/joystick.png")

	-- Gamemode Enabler Tab
	local gameModesEnablerPanel21 = vgui.Create("DPanel", MVGuiPanel)
	gameModesEnablerPanel21:SetBackgroundColor(Color(240, 240, 240))

	net.Receive("PSY_MapVote_SendEnabledGameModes", function()
		gameModesEnablerPanel21:Clear()
		local fileContent = net.ReadTable()
		
		local gameModesEnablerPanelList = vgui.Create("DScrollPanel", gameModesEnablerPanel21)
		gameModesEnablerPanelList:Dock(FILL)

		for gamemodeName, status in pairs(fileContent) do
			local itemPanel = vgui.Create("DPanel", gameModesEnablerPanelList)
			itemPanel:SetTall(30)
			itemPanel:Dock(TOP)
			itemPanel:DockMargin(0, 0, 0, 5) 
			
			local label = vgui.Create("DLabel", itemPanel)
			label:SetText(getGamemodeTitle(gamemodeName))
			label:Dock(LEFT)
			label:DockMargin(5, 0, 0, 0) 
			label:SetTextColor(Color(0, 0, 0))
			label:SetFont("PSY_GUIFont")
			label:SizeToContentsX()

			local checkbox = vgui.Create("DCheckBox", itemPanel)
			checkbox:Dock(RIGHT)
			checkbox:DockMargin(0, 0, 5, 0)
			if status == "enabled" then 
				checkbox:SetChecked(true)
			else
				checkbox:SetChecked(false)
			end
			checkbox.DoClick = function()
				checkbox:Toggle()
				if checkbox:GetChecked() then 
					fileContent[gamemodeName] = "enabled"
				else
					fileContent[gamemodeName] = "disabled"
				end
			end
			checkbox:SetSize(32,13)
		end

		local saveGameModesEnabledButton = vgui.Create("DButton", gameModesEnablerPanel21)
		saveGameModesEnabledButton:SetText("Save")
		saveGameModesEnabledButton:SetSize(100, 30)
		saveGameModesEnabledButton:Dock(BOTTOM)
		saveGameModesEnabledButton.Paint = function(self, w, h)
			draw.RoundedBox(0, 0, 0, w, h, Color(148, 205, 243))
		end
		saveGameModesEnabledButton.DoClick = function()
			SaveEnabledGamemodes(fileContent)
		end
	end)

	MVGuiPanel:AddSheet("Gamemodes Enabler", gameModesEnablerPanel21, "icon16/joystick.png")
	


	-- ConVars Tab
	local conVarsPanel = vgui.Create("DPanel", MVGuiPanel)
	conVarsPanel:SetBackgroundColor(Color(240, 240, 240))

	net.Receive("mapvote_offerGUIConVars", function()
		conVarsPanel:Clear()
		local fileContent = net.ReadTable()

		local conVarDivider = vgui.Create("DCategoryList", conVarsPanel)
		conVarDivider:Dock(FILL)

		local Cat = conVarDivider:Add( "Round-based" )
		Cat:SetExpanded(true)
		local Cat2 = conVarDivider:Add( "Time-based" )
		Cat2:SetExpanded(true)

		local conVarsListRounds = vgui.Create("DListView")
		conVarsListRounds:Dock(TOP)
		conVarsListRounds:AddColumn("Gamemode")
		conVarsListRounds:AddColumn("Max rounds before MapVote")

		local conVarsListTime = vgui.Create("DListView")
		conVarsListTime:Dock(TOP)
		conVarsListTime:AddColumn("Gamemode")
		conVarsListTime:AddColumn("Time in seconds before MapVote")

		for k,v in pairs(fileContent) do
			if v.hookName then
				conVarsListRounds:AddLine(getGamemodeTitle(k), v.convarValue) --:SetTooltip(getGamemodeTitle(k)
			else
				conVarsListTime:AddLine(getGamemodeTitle(k), v.convarValue)
			end
		end
		conVarsListRounds:SortByColumn( 1 )
		conVarsListTime:SortByColumn( 1 )
		
		function conVarsListRounds:DoDoubleClick(lineID, line)
			local currentItem = self:GetLine(lineID)
			local xgamemode = getGamemodeName(currentItem:GetColumnText(1))
			local currentValue = currentItem:GetColumnText(2)

			Derma_StringRequest(
				"",
				"",
				currentValue,
				function(text)
					currentItem:SetColumnText(2, text)
					net.Start("mapvote_changeConVar")
						net.WriteString(fileContent[xgamemode].convarName)
						net.WriteString(tostring(text))
					net.SendToServer()
				end
			)
		end
		function conVarsListTime:DoDoubleClick(lineID, line)
			local currentItem = self:GetLine(lineID)
			local xgamemode = getGamemodeName(currentItem:GetColumnText(1))
			local currentValue = currentItem:GetColumnText(2)

			Derma_StringRequest(
				"",
				"",
				currentValue,
				function(text)
					currentItem:SetColumnText(2, text)
					net.Start("mapvote_changeConVar")
						net.WriteString(fileContent[xgamemode].convarName)
						net.WriteString(tostring(text))
					net.SendToServer()
				end
			)
		end
		Cat:SetContents( conVarsListRounds )
		Cat2:SetContents( conVarsListTime )
		conVarDivider:InvalidateLayout( true )
	end)

	MVGuiPanel:AddSheet("Round Limits", conVarsPanel, "icon16/joystick.png")




	-- PlayerCountDependingGameModes Tab
	local playerCountGamemodesPanel = vgui.Create("DPanel", MVGuiPanel)
	playerCountGamemodesPanel:SetBackgroundColor(Color(240, 240, 240))

	net.Receive("PSY_MapVote_SendGamemodePlayerCount", function()
		playerCountGamemodesPanel:Clear()
		local fileContent = net.ReadTable()
		playerCountGamemodesPanel:SetSize(500,500)
		
		local playerCountList = vgui.Create("DListView", playerCountGamemodesPanel)
		playerCountList:Dock(FILL)
		--playerCountList:SetSize(500,500)
		playerCountList:AddColumn("Gamemode")
		playerCountList:AddColumn("Min Players")
		playerCountList:AddColumn("Max Players")
		for k,v in pairs(fileContent) do
			playerCountList:AddLine(getGamemodeTitle(k), v.min, v.max)
		end
		playerCountList:SortByColumn( 1 )
		function playerCountList:DoDoubleClick(lineID, line)
			local currentItem = self:GetLine(lineID)
			local xgamemode = getGamemodeName(currentItem:GetColumnText(1))
			local minPlayers = currentItem:GetColumnText(2)
			local maxPlayers = currentItem:GetColumnText(3)
		
			local frame = vgui.Create("DFrame")
			frame:SetSize(200, 150)
			frame:SetTitle("Set Min and Max Players")
			frame:Center()
			frame:MakePopup()
		
			local minLabel = vgui.Create("DLabel", frame)
			minLabel:SetPos(10, 30)
			minLabel:SetText("Min Players:")
		
			local minTextEntry = vgui.Create("DTextEntry", frame)
			minTextEntry:SetPos(100, 30)
			minTextEntry:SetSize(80, 20)
			minTextEntry:SetText(minPlayers)
		
			local maxLabel = vgui.Create("DLabel", frame)
			maxLabel:SetPos(10, 60)
			maxLabel:SetText("Max Players:")
		
			local maxTextEntry = vgui.Create("DTextEntry", frame)
			maxTextEntry:SetPos(100, 60)
			maxTextEntry:SetSize(80, 20)
			maxTextEntry:SetText(maxPlayers)
		
			local confirmButton = vgui.Create("DButton", frame)
			confirmButton:SetPos(60, 100)
			confirmButton:SetSize(80, 30)
			confirmButton:SetText("Confirm")
			confirmButton.DoClick = function()
				local newMinPlayers = tonumber(minTextEntry:GetText())
				local newMaxPlayers = tonumber(maxTextEntry:GetText())
		
				if newMinPlayers and newMaxPlayers then
					currentItem:SetColumnText(2, newMinPlayers)
					currentItem:SetColumnText(3, newMaxPlayers)
					fileContent[xgamemode].min = newMinPlayers
					fileContent[xgamemode].max = newMaxPlayers
					frame:Close()
				else
					Derma_Message("Please insert valid values", "Error", "OK")
				end
			end
		end
		local savePlayerCountButton = vgui.Create("DButton", playerCountGamemodesPanel)
		savePlayerCountButton:SetText("Save")
		savePlayerCountButton:SetSize(100, 30)
		savePlayerCountButton:Dock(BOTTOM)
		savePlayerCountButton.Paint = function(self, w, h)
			draw.RoundedBox(0, 0, 0, w, h, Color(148, 205, 243))
		end
		savePlayerCountButton.DoClick = function()
			SaveGamemodePlayerCount(fileContent)
		end
	end)
	
	MVGuiPanel:AddSheet("PlayerCountDependingGameModes", playerCountGamemodesPanel, "icon16/tag.png")




	-- PlayerCountDependingMaps Tab
	local playerCountMapsPanel = vgui.Create("DPanel", MVGuiPanel)
	playerCountMapsPanel:SetBackgroundColor(Color(240, 240, 240))

	net.Receive("PSY_MapVote_SendMapPlayerCount", function()
		playerCountMapsPanel:Clear()
		local fileContent = net.ReadTable()
		local _gamemodes = net.ReadTable()
		local _maps = net.ReadTable()
		playerCountMapsPanel:SetSize(500,500)
		
		local playerCountList = vgui.Create("DListView", playerCountMapsPanel)
		playerCountList:Dock(FILL)
		--playerCountList:SetSize(500,500)
		playerCountList:AddColumn("Map")
		playerCountList:AddColumn("Gamemode")
		playerCountList:AddColumn("Min Players")
		playerCountList:AddColumn("Max Players")
		playerCountList:AddColumn("synchronize")
		for k,v in pairs(fileContent) do
			for x,y in pairs(v) do
				playerCountList:AddLine(k, x, y.sizeMin, y.sizeMax, y.synchronize)
			end
		end
		playerCountList:SortByColumn( 1 )

		local addMapButton = vgui.Create("DButton", playerCountMapsPanel)
		addMapButton:SetText("Add Map")
		addMapButton:Dock(BOTTOM)
		addMapButton.Paint = function(self, w, h)
			draw.RoundedBox(0, 0, 0, w, h, Color(148, 205, 243))
		end
		addMapButton.DoClick = function()
			local frame = vgui.Create("DFrame")
			frame:SetTitle("Add Map Player Limit")
			frame:SetSize(300, 260)
			frame:Center()
			frame:MakePopup()

			local label1 = vgui.Create("DLabel", frame)
			label1:SetText("Mapname:")
			label1:SizeToContents()
			label1:SetPos(10, 35)

			local mapComboList = vgui.Create("DComboBox", frame)
			mapComboList:SetPos(10, 50)
			mapComboList:SetSize(280, 20)
			mapComboList:SetValue("")
			for k,v in ipairs(_maps) do
				mapComboList:AddChoice(v)
			end

			local label2 = vgui.Create("DLabel", frame)
			label2:SetText("Gamemode:")
			label2:SizeToContents()
			label2:SetPos(10, 80)

			local gamemodeComboList = vgui.Create("DComboBox", frame)
			gamemodeComboList:SetPos(10, 95)
			gamemodeComboList:SetSize(280, 20)
			gamemodeComboList:SetValue("terrortown")
			for k,v in ipairs(_gamemodes) do
				gamemodeComboList:AddChoice(v)
			end

			local label3 = vgui.Create("DLabel", frame)
			label3:SetText("Min Players:")
			label3:SizeToContents()
			label3:SetPos(10, 125)

			local minPlayerEntry = vgui.Create("DTextEntry", frame)
			minPlayerEntry:SetPos(10, 140)
			minPlayerEntry:SetSize(280, 20)
			minPlayerEntry:SetText("1")

			local label4 = vgui.Create("DLabel", frame)
			label4:SetText("Min Players:")
			label4:SizeToContents()
			label4:SetPos(10, 170)

			local maxPlayerEntry = vgui.Create("DTextEntry", frame)
			maxPlayerEntry:SetPos(10, 185)
			maxPlayerEntry:SetSize(280, 20)
			maxPlayerEntry:SetText("99")

			local confirmBtn = vgui.Create("DButton", frame)
			confirmBtn:SetText("OK")
			confirmBtn:SetSize(135, 25)
			confirmBtn:SetPos(10, 230)
			confirmBtn.DoClick = function()
				local val1 = mapComboList:GetValue()
				local val2 = gamemodeComboList:GetValue()
				local val3 = minPlayerEntry:GetValue()
				local val4 = maxPlayerEntry:GetValue()
				if fileContent[val1] and fileContent[val1][val2] then LocalPlayer():ChatPrint("ERROR. Map and Gamemode combination already in list!") return else fileContent[val1] = {} fileContent[val1][val2] = {} end
				frame:Close()
				playerCountList:AddLine(val1, val2, tonumber(val3), tonumber(val4), "false")
				fileContent[val1][val2].sizeMin = tonumber(val3)
				fileContent[val1][val2].sizeMax = tonumber(val4)
				fileContent[val1][val2].synchronize = false
			end

			local cancelBtn = vgui.Create("DButton", frame)
			cancelBtn:SetText("Cancel")
			cancelBtn:SetSize(135, 25)
			cancelBtn:SetPos(155, 230)
			cancelBtn.DoClick = function()
				frame:Close()
				if onCancel then
					onCancel()
				end
			end
		end

		local removeMapButton = vgui.Create("DButton", playerCountMapsPanel)
		removeMapButton:SetText("Remove Map")
		removeMapButton:Dock(BOTTOM)
		removeMapButton.Paint = function(self, w, h)
			draw.RoundedBox(0, 0, 0, w, h, Color(174, 217, 246))
		end
		removeMapButton.DoClick = function()
			for k,v in ipairs( playerCountList:GetSelected() ) do
				local _map = v:GetValue(1)
				local _gamemode = v:GetValue(2)
				fileContent[_map][_gamemode] = nil
				if table.Count(fileContent[_map]) == 0 then fileContent[_map] = nil end
				playerCountList:RemoveLine( v:GetID() )
			end
		end

		function playerCountList:DoDoubleClick(lineID, line)
			local currentItem = self:GetLine(lineID)
			local _map = currentItem:GetColumnText(1)
			local _gamemode = currentItem:GetColumnText(2)
			local minPlayers = currentItem:GetColumnText(3)
			local maxPlayers = currentItem:GetColumnText(4)
		
			local frame = vgui.Create("DFrame")
			frame:SetSize(200, 190)
			frame:SetTitle("Set Min and Max Players")
			frame:Center()
			frame:MakePopup()
		
			local minLabel = vgui.Create("DLabel", frame)
			minLabel:SetPos(10, 30)
			minLabel:SetText("Min Players:")
		
			local minTextEntry = vgui.Create("DTextEntry", frame)
			minTextEntry:SetPos(100, 30)
			minTextEntry:SetSize(80, 20)
			minTextEntry:SetText(minPlayers)
		
			local maxLabel = vgui.Create("DLabel", frame)
			maxLabel:SetPos(10, 60)
			maxLabel:SetText("Max Players:")
		
			local maxTextEntry = vgui.Create("DTextEntry", frame)
			maxTextEntry:SetPos(100, 60)
			maxTextEntry:SetSize(80, 20)
			maxTextEntry:SetText(maxPlayers)

			local synchronizeLabel = vgui.Create("DLabel", frame)
			synchronizeLabel:SetPos(10, 90)
			synchronizeLabel:SetText("Synchronize")

			local synchronizeDropdown = vgui.Create("DComboBox", frame)
			synchronizeDropdown:SetPos(100, 90)
			synchronizeDropdown:SetSize(80, 20)
			synchronizeDropdown:SetValue( "false" )
			synchronizeDropdown:AddChoice( "true" )
			synchronizeDropdown:AddChoice( "false" )
		
			local confirmButton = vgui.Create("DButton", frame)
			confirmButton:SetPos(60, 130)
			confirmButton:SetSize(80, 30)
			confirmButton:SetText("Confirm")
			confirmButton.DoClick = function()
				local newMinPlayers = tonumber(minTextEntry:GetText())
				local newMaxPlayers = tonumber(maxTextEntry:GetText())
				local newSynchronize = tobool(synchronizeDropdown:GetValue())
		
				if newMinPlayers and newMaxPlayers then
					currentItem:SetColumnText(3, newMinPlayers)
					currentItem:SetColumnText(4, newMaxPlayers)
					currentItem:SetColumnText(5, tostring(newSynchronize))
					fileContent[_map][_gamemode].sizeMin = newMinPlayers
					fileContent[_map][_gamemode].sizeMax = newMaxPlayers
					fileContent[_map][_gamemode].synchronize = newSynchronize
					frame:Close()
				else
					Derma_Message("Please insert valid values", "Error", "OK")
				end
			end
		end
		local savePlayerCountButton = vgui.Create("DButton", playerCountMapsPanel)
		savePlayerCountButton:SetText("Save")
		savePlayerCountButton:SetSize(100, 30)
		savePlayerCountButton:Dock(BOTTOM)
		savePlayerCountButton.Paint = function(self, w, h)
			draw.RoundedBox(0, 0, 0, w, h, Color(148, 205, 243))
		end
		savePlayerCountButton.DoClick = function()
			SaveMapPlayerCount(fileContent)
		end
	end)
	
	MVGuiPanel:AddSheet("PlayerCountDependingMaps", playerCountMapsPanel, "icon16/tag.png")
	




	-- GamemodesDesc Tab
	local gamemodeDescPanel = vgui.Create("DPanel", MVGuiPanel)
	gamemodeDescPanel:SetBackgroundColor(Color(240, 240, 240))

	net.Receive("PSY_MapVote_SendGamemodesDesc", function()
		gamemodeDescPanel:Clear()
		local fileContent = net.ReadTable()
		local gamemodeDescList = vgui.Create("DComboBox", gamemodeDescPanel)
		gamemodeDescList:Dock(TOP)
		for k,v in pairs(fileContent) do
			gamemodeDescList:AddChoice(getGamemodeTitle(k))
		end

		local gamemodesDescText = vgui.Create("DTextEntry", gamemodeDescPanel)
		gamemodesDescText:SetMultiline(true)
		gamemodesDescText:Dock(FILL)
		gamemodesDescText:SetFont("PSY_ConfigMenu")

		function gamemodeDescList:OnSelect( index, text, data )
			gamemodesDescText:SetText(fileContent[getGamemodeName(text)])
		end

		function gamemodesDescText:OnChange()
			fileContent[getGamemodeName(gamemodeDescList:GetSelected())] = gamemodesDescText:GetText()
		end
		gamemodeDescList:ChooseOptionID(1)
		local saveGamemodesDescButton21 = vgui.Create("DButton", gamemodeDescPanel)
		saveGamemodesDescButton21:SetText("Save")
		saveGamemodesDescButton21:SetSize(100, 30)
		saveGamemodesDescButton21:Dock(BOTTOM)
		saveGamemodesDescButton21.Paint = function(self, w, h)
			draw.RoundedBox(0, 0, 0, w, h, Color(148, 205, 243))
		end
		saveGamemodesDescButton21.DoClick = function()
			SaveGamemodesDesc(fileContent)
		end
	end)

	MVGuiPanel:AddSheet("GamemodesDesc", gamemodeDescPanel, "icon16/style.png")


	-- AutoCommands Tab
	local autoCommandsPanel = vgui.Create("DPanel", MVGuiPanel)
	autoCommandsPanel:SetBackgroundColor(Color(240, 240, 240))

	net.Receive("PSY_MapVote_SendAutoCommands", function()
		autoCommandsPanel:Clear()
		local _gamemodes = net.ReadTable()
		local fileContent = net.ReadTable()

		local _choices = {}
		local autoCommandsList = vgui.Create("DComboBox", autoCommandsPanel)
		autoCommandsList:Dock(TOP)
		autoCommandsList:AddChoice("New Entry...", nil, false)
		for k,v in pairs(fileContent) do
			autoCommandsList:AddChoice(getGamemodeTitle(k), nil, false, getGamemodeThumbnail(k))
			table.insert(_choices, k)
		end
		autoCommandsList:SetValue("Select Gamemode...")
		autoCommandsList:SetSortItems( false )

		local autoCommandsTextBox = vgui.Create("DTextEntry", autoCommandsPanel)
		autoCommandsTextBox:SetMultiline(true)
		autoCommandsTextBox:Dock(FILL)
		autoCommandsTextBox:SetFont("PSY_ConfigMenu")
		autoCommandsTextBox:SetEditable( false )
		--autoCommandsTextBox:SetPlaceholderText("Lines starting with // are comments and won't be executed. You can also put comments after a valid command: sv_cheats 1 //enable cheats")
		autoCommandsTextBox:SetMultiline(true)

		autoCommandsTextBox.Paint = function(self, w, h)
			self:DrawTextEntryText(self:GetTextColor(), self:GetHighlightColor(), self:GetCursorColor())

			if self:GetValue() == "" then
				draw.DrawText(
					"//this is a comment and will be skipped\nsv_cheats 1 //this is valid\nttt_traitor_pct 1.0\nsv_gravity 200",
					"PSY_GUIFont",
					5, 5,
					Color(0,0,0,200),
					TEXT_ALIGN_LEFT
				)
			end
		end

		function autoCommandsList:OnSelect( index, text, data )
			if text == ("New Entry...") then
				autoCommandsTextBox:SetText("")
				autoCommandsTextBox:SetEditable( false )

				local frame = vgui.Create("DFrame")
				frame:SetTitle("Adding AutoCommands to Gamemode")
				frame:SetSize(400, 120)
				frame:Center()
				frame:MakePopup()
			
				local gamemodeComboBox = vgui.Create("DComboBox", frame)
				gamemodeComboBox:SetPos(10, 40)
				gamemodeComboBox:SetSize(380, 20)
				gamemodeComboBox:SetValue("Select Gamemode...")
				for k,v in ipairs(_gamemodes) do
					if table.HasValue(_choices, v.name) then continue end
					gamemodeComboBox:AddChoice(v.title, nil, false, getGamemodeThumbnail(v.name))
				end
			
				local confirmButton = vgui.Create("DButton", frame)
				confirmButton:SetText("OK")
				confirmButton:SetPos(10, 80)
				confirmButton:SetSize(185, 30)
				confirmButton.DoClick = function()
					if not gamemodeComboBox:GetSelected() then return end
					frame:Close()
					table.insert( _choices, getGamemodeName( gamemodeComboBox:GetSelected() ) )
					autoCommandsTextBox:SetText("")
					autoCommandsList:AddChoice( gamemodeComboBox:GetSelected() )
					-- autoCommandsList:ChooseOption( gamemodeComboBox:GetSelected() )
					autoCommandsList:ChooseOptionID( #_choices+1 )
					autoCommandsTextBox:SetEditable( true )
				end
			
				local cancelButton = vgui.Create("DButton", frame)
				cancelButton:SetText("Cancel")
				cancelButton:SetPos(205, 80)
				cancelButton:SetSize(185, 30)
				cancelButton.DoClick = function()
					frame:Close()
				end
			else
				autoCommandsTextBox:SetEditable( true )
				autoCommandsTextBox:SetText(tostring(fileContent[getGamemodeName(text)] or ""))
			end
		end

		function autoCommandsTextBox:OnChange()
			if autoCommandsTextBox:GetText():match("^%s*$") then 
				fileContent[getGamemodeName(autoCommandsList:GetSelected())] = nil
				return 
			end
			fileContent[getGamemodeName(autoCommandsList:GetSelected())] = autoCommandsTextBox:GetText()
		end
	
		local saveAutoCommandsButton = vgui.Create("DButton", autoCommandsPanel)
		saveAutoCommandsButton:SetText("Save")
		saveAutoCommandsButton:SetSize(100, 30)
		saveAutoCommandsButton:Dock(BOTTOM)
		saveAutoCommandsButton.Paint = function(self, w, h)
			draw.RoundedBox(0, 0, 0, w, h, Color(148, 205, 243))
		end
		saveAutoCommandsButton.DoClick = function()
			if not autoCommandsList:GetSelected() or autoCommandsList:GetSelected() == "New Entry..." then return end
			for k, v in pairs(fileContent) do
				if v:match("^%s*$") then
					fileContent[k] = nil
				end
			end
			SaveAutoCommands(fileContent)
			LoadAutoCommands()
		end
	end)

	MVGuiPanel:AddSheet("AutoCommands", autoCommandsPanel, "icon16/application_osx_terminal.png")


	-- Map Preview Hierarchy Tab
	local mapPreviewHierarchyPanel21 = vgui.Create("DPanel", MVGuiPanel)
	mapPreviewHierarchyPanel21:SetBackgroundColor(Color(240, 240, 240))

	net.Receive("PSY_MapVote_SendMapPreviewHierarchy", function()
		mapPreviewHierarchyPanel21:Clear()
		local fileContent = net.ReadTable()
		
		local mapPreviewHierarchyList = vgui.Create("DListView", mapPreviewHierarchyPanel21)
		mapPreviewHierarchyList:Dock(FILL)
		mapPreviewHierarchyList:AddColumn("Number"):SetFixedWidth(160)
		mapPreviewHierarchyList:AddColumn("Directory")
		mapPreviewHierarchyList:AddColumn("Path")
		--gameModesPrefixList:SetSize(500,500)
		for k,v in ipairs(fileContent) do
			mapPreviewHierarchyList:AddLine(k, v.directory, v.path)
		end
		mapPreviewHierarchyList:SortByColumn( 1 )

		local saveFileButton = vgui.Create("DButton", mapPreviewHierarchyPanel21)
		saveFileButton:SetText("Save")
		saveFileButton:SetSize(100, 30)
		saveFileButton:Dock(BOTTOM)
		saveFileButton.Paint = function(self, w, h)
			draw.RoundedBox(0, 0, 0, w, h, Color(174, 217, 246))
		end
		
		saveFileButton.DoClick = function()
			SaveMapPreviewHierarchy(fileContent)
			LoadMapPreviewHierarchy()
		end

		local addPathButton = vgui.Create("DButton", mapPreviewHierarchyPanel21)
		addPathButton:SetText("Add Path")
		addPathButton:SetSize(100, 30)
		addPathButton:Dock(BOTTOM)
		addPathButton.Paint = function(self, w, h)
			draw.RoundedBox(0, 0, 0, w, h, Color(202, 232, 253))
		end
		
		addPathButton.DoClick = function()
			OpenTwoInputRequest("Two Inputs required", "Type in Path (e.g. DATA) and directory (e.g. maps/thumbs/)", "DATA", "maps/thumbs/", function( path, directory )
				path = string.upper( path )
				directory = string.lower(directory)
				table.insert( fileContent, {["path"] = path, ["directory"] = directory} )
				mapPreviewHierarchyList:AddLine(#fileContent, directory, path)
			end)
		end

		local removePathButton = vgui.Create("DButton", mapPreviewHierarchyPanel21)
		removePathButton:SetText("Remove Path")
		removePathButton:SetSize(100, 30)
		removePathButton:Dock(BOTTOM)
		removePathButton.Paint = function(self, w, h)
			draw.RoundedBox(0, 0, 0, w, h, Color(174, 217, 246))
		end
		
		removePathButton.DoClick = function()
			if mapPreviewHierarchyList:GetSelectedLine() == nil then return end
			local xlinei, xlinep = mapPreviewHierarchyList:GetSelectedLine()
			table.remove( fileContent, xlinei )
			mapPreviewHierarchyList:Clear()
			for k,v in ipairs(fileContent) do
				mapPreviewHierarchyList:AddLine(k, v.directory, v.path)
			end
		end

		local moveDownButton = vgui.Create("DButton", mapPreviewHierarchyPanel21)
		moveDownButton:SetText("Move down")
		moveDownButton:SetSize(100, 30)
		moveDownButton:Dock(BOTTOM)
		moveDownButton.Paint = function(self, w, h)
			draw.RoundedBox(0, 0, 0, w, h, Color(202, 232, 253))
		end
		
		moveDownButton.DoClick = function()
			if mapPreviewHierarchyList:GetSelectedLine() == nil then return end
			local xtable = mapPreviewHierarchyList:GetLines()
			local xlinei, xlinep = mapPreviewHierarchyList:GetSelectedLine()
			if xlinei == #mapPreviewHierarchyList:GetLines() then return end
			
			local movedLine = table.remove( fileContent, xlinei )
			table.insert( fileContent, xlinei+1, movedLine )
			mapPreviewHierarchyList:Clear()
			for k,v in ipairs(fileContent) do
				mapPreviewHierarchyList:AddLine(k, v.directory, v.path)
			end
		end

		local moveUpButton = vgui.Create("DButton", mapPreviewHierarchyPanel21)
		moveUpButton:SetText("Move up")
		moveUpButton:SetSize(100, 30)
		moveUpButton:Dock(BOTTOM)
		moveUpButton.Paint = function(self, w, h)
			draw.RoundedBox(0, 0, 0, w, h, Color(174, 217, 246))
		end
		
		moveUpButton.DoClick = function()
			if mapPreviewHierarchyList:GetSelectedLine() == nil then return end
			local xtable = mapPreviewHierarchyList:GetLines()
			local xlinei, xlinep = mapPreviewHierarchyList:GetSelectedLine()
			if xlinei == 1 then return end
			
			local movedLine = table.remove( fileContent, xlinei )
			table.insert( fileContent, xlinei-1, movedLine )
			mapPreviewHierarchyList:Clear()
			for k,v in ipairs(fileContent) do
				mapPreviewHierarchyList:AddLine(k, v.directory, v.path)
			end
		end
	end)

	MVGuiPanel:AddSheet("MapPreviewHierarchy", mapPreviewHierarchyPanel21, "icon16/arrow_branch.png")

	local function CalculateWilsonScore(up, down)
		local n = up + down
		if n == 0 then return 0 end -- Verhindert Division durch 0

		local z = 1.96 -- 95% Konfidenzniveau
		local phat = up / n

		local numerator = phat + (z * z) / (2 * n) - z * math.sqrt((phat * (1 - phat) + (z * z) / (4 * n)) / n)
		local denominator = 1 + (z * z) / n

		return math.Round(numerator / denominator, 2)
	end

	-- RatingResults Tab
	local ratingResultsPanel21 = vgui.Create("DPanel", MVGuiPanel)
	ratingResultsPanel21:SetBackgroundColor(Color(240, 240, 240))

	net.Receive("PSY_MapVote_SendRatingResults", function()
		ratingResultsPanel21:Clear()
		local compressedLength = net.ReadUInt(32)
		local compressedString = net.ReadData(compressedLength)
		local fileContent = uncompressString(compressedString)
		
		ratingResultsPanel21:SetSize(500,500)

		local ratingResultsList = vgui.Create("DListView", ratingResultsPanel21)
		ratingResultsList:Dock(FILL)
		--ratingResultsList:SetSize(500,500)
		ratingResultsList:AddColumn("Gamemode / Map")
		ratingResultsList:AddColumn("Total Votes")
		ratingResultsList:AddColumn("Upvotes")
		ratingResultsList:AddColumn("Downvotes")
		ratingResultsList:AddColumn("Score")
		for k,v in pairs(fileContent) do
			ratingResultsList:AddLine(k, v.total, v.upvotes, v.downvotes, v.score)
		end
		ratingResultsList:SortByColumn( 1 )
		function ratingResultsList:DoDoubleClick(lineID, line)
			local currentItem = self:GetLine(lineID)
			local _gamemode = currentItem:GetColumnText(1)
			local _total = currentItem:GetColumnText(2)
			local _upvotes = currentItem:GetColumnText(3)
			local _downvotes = currentItem:GetColumnText(3)
			local _score = currentItem:GetColumnText(3)
		
			local frame = vgui.Create("DFrame")
			frame:SetSize(200, 180)
			frame:SetTitle("Set Ratings and Vote Counts")
			frame:Center()
			frame:MakePopup()
		
			local totalLabel = vgui.Create("DLabel", frame)
			totalLabel:SetPos(10, 30)
			totalLabel:SetText("Total Votes:")
		
			local totalEntry = vgui.Create("DTextEntry", frame)
			totalEntry:SetPos(100, 30)
			totalEntry:SetSize(80, 20)
			totalEntry:SetText(_total)
		
			local upLabel = vgui.Create("DLabel", frame)
			upLabel:SetPos(10, 60)
			upLabel:SetText("Upvotes:")
		
			local upEntry = vgui.Create("DTextEntry", frame)
			upEntry:SetPos(100, 60)
			upEntry:SetSize(80, 20)
			upEntry:SetText(_upvotes)

			local downLabel = vgui.Create("DLabel", frame)
			downLabel:SetPos(10, 90)
			downLabel:SetText("Downvotes:")
		
			local downEntry = vgui.Create("DTextEntry", frame)
			downEntry:SetPos(100, 90)
			downEntry:SetSize(80, 20)
			downEntry:SetText(_downvotes)

		
			local confirmButton = vgui.Create("DButton", frame)
			confirmButton:SetPos(60, 140)
			confirmButton:SetSize(80, 30)
			confirmButton:SetText("Confirm")
			confirmButton.DoClick = function()
				local newTotal = tonumber(totalEntry:GetText())
				local newUp = tonumber(upEntry:GetText())
				local newDown = tonumber(downEntry:GetText())

				if newTotal and newUp and newDown then
					local _newScore = CalculateWilsonScore(newUp,newDown)
					currentItem:SetColumnText(2, newTotal)
					currentItem:SetColumnText(3, newUp)
					currentItem:SetColumnText(4, newTotal-newUp)
					currentItem:SetColumnText(5, _newScore)
					fileContent[_gamemode].total = newTotal
					fileContent[_gamemode].upvotes = newUp
					fileContent[_gamemode].downvotes = newTotal-newUp
					fileContent[_gamemode].score = _newScore
					frame:Close()
				else
					Derma_Message("Please insert valid values", "Error", "OK")
				end
			end
		end

		local saveRatingButton = vgui.Create("DButton", ratingResultsPanel21)
		saveRatingButton:SetText("Save")
		saveRatingButton:SetSize(100, 30)
		saveRatingButton:Dock(BOTTOM)
		saveRatingButton.Paint = function(self, w, h)
			draw.RoundedBox(0, 0, 0, w, h, Color(148, 205, 243))
		end
		saveRatingButton.DoClick = function()
			SaveRatingResults(fileContent)
		end
	end)
	
	MVGuiPanel:AddSheet("RatingResults", ratingResultsPanel21, "icon16/star.png")

	--Statistics
	local statisticsPanel21 = vgui.Create("DPanel", MVGuiPanel)
	statisticsPanel21:SetBackgroundColor(Color(240, 240, 240))

	net.Receive("PSY_MapVote_SendStatistics", function()
		statisticsPanel21:Clear()
		local compressedLength = net.ReadUInt(32)
		local compressedString = net.ReadData(compressedLength)
		local fileContent = uncompressString(compressedString)
		
		local fileContentGamemodes = {}
		local fileContentMaps = {}
		for k,v in pairs(fileContent) do
			if table.HasValue(PMapVote.Gamemodes, k) then
				fileContentGamemodes[k] = v
			else
				fileContentMaps[k] = v
			end
		end
		local statisticsDivider = vgui.Create("DCategoryList", statisticsPanel21)
		statisticsDivider:Dock(FILL)

		local Cat = statisticsDivider:Add( "Gamemodes" )
		Cat:SetExpanded(false)
		local Cat2 = statisticsDivider:Add( "Maps" )
		Cat2:SetExpanded(false)

		local statisticsList = vgui.Create("DListView")
		statisticsList:Dock(TOP)
		statisticsList:AddColumn("Gamemode")
		statisticsList:AddColumn("Playcount"):SetFixedWidth(80)
		statisticsList:SetSize(500,500)

		for k,v in pairs(fileContentGamemodes) do
			statisticsList:AddLine(getGamemodeTitle(k),v)
		end
		statisticsList:SortByColumn( 1 )

		function statisticsList:DoDoubleClick(lineID, line)
			local currentItem = self:GetLine(lineID)
			local currentName = getGamemodeName(currentItem:GetColumnText(1))
			local currentValue = currentItem:GetColumnText(2)
			Derma_StringRequest(
				"",
				"",
				currentValue,
				function(text)
					currentItem:SetColumnText(2, text)
					fileContent[currentName] = tonumber(text)
				end
			)
		end

		local statisticsList2 = vgui.Create("DListView")
		statisticsList2:Dock(TOP)
		statisticsList2:AddColumn("Map")
		statisticsList2:AddColumn("Playcount"):SetFixedWidth(80)
		statisticsList2:SetSize(500,500)

		for k,v in pairs(fileContentMaps) do
			statisticsList2:AddLine(k,v)
		end
		statisticsList2:SortByColumn( 1 )

		function statisticsList2:DoDoubleClick(lineID, line)
			local currentItem = self:GetLine(lineID)
			local currentName = currentItem:GetColumnText(1)
			local currentValue = currentItem:GetColumnText(2)
			Derma_StringRequest(
				"",
				"",
				currentValue,
				function(text)
					currentItem:SetColumnText(2, text)
					local xtable = statisticsList2:GetLines()
					for k,v in ipairs(xtable) do
						fileContent[v:GetColumnText(1)] = tonumber(v:GetColumnText(2))
					end
				end
			)
		end

		Cat:SetContents( statisticsList )
		Cat2:SetContents( statisticsList2 )
		statisticsDivider:InvalidateLayout( true )

		local saveStatisticsButton21 = vgui.Create("DButton", statisticsPanel21)
		saveStatisticsButton21:SetText("Save")
		saveStatisticsButton21:SetSize(100, 30)
		saveStatisticsButton21:Dock(BOTTOM)
		saveStatisticsButton21.Paint = function(self, w, h)
			draw.RoundedBox(0, 0, 0, w, h, Color(148, 205, 243))
		end
		saveStatisticsButton21.DoClick = function()
			SaveStatistics(fileContent)
		end
	end)
	
	MVGuiPanel:AddSheet("Statistics", statisticsPanel21, "icon16/layout.png")
	
	-- RecentMaps Tab
	local recentMapsPanel21 = vgui.Create("DPanel", MVGuiPanel)
	recentMapsPanel21:SetBackgroundColor(Color(240, 240, 240))

	net.Receive("PSY_MapVote_SendRecentMaps", function()
		recentMapsPanel21:Clear()
		local fileContent = net.ReadTable()

		local recentMapsList = vgui.Create("DListView", recentMapsPanel21)
		recentMapsList:Dock(FILL)
		recentMapsList:SetMultiSelect(false) 
		recentMapsList:AddColumn("Recently played Maps") 
	
		for _, mapName in ipairs(fileContent) do
			recentMapsList:AddLine(mapName)
		end
	
		local addEntryButton = vgui.Create("DButton", recentMapsPanel21)
		addEntryButton:SetText("Add Entry")
		addEntryButton:SetSize(100, 30)
		addEntryButton:Dock(BOTTOM)
		addEntryButton.DoClick = function()
			Derma_StringRequest(
				"Add Entry",
				"Enter the map name:",
				"",
				function(text)
					recentMapsList:AddLine(text)
					table.insert(fileContent,text)
				end
			)
		end

		local removeEntryButton = vgui.Create("DButton", recentMapsPanel21)
		removeEntryButton:SetText("Remove Entry")
		removeEntryButton:SetSize(100, 30)
		removeEntryButton:Dock(BOTTOM)
		removeEntryButton.DoClick = function()
			local selectedLine = recentMapsList:GetSelectedLine()
			if selectedLine then
				recentMapsList:RemoveLine(selectedLine) 
				table.remove(fileContent, selectedLine)
			end
		end

		local saveRecentMapsButton = vgui.Create("DButton", recentMapsPanel21)
		saveRecentMapsButton:SetText("Save")
		saveRecentMapsButton:SetSize(100, 30)
		saveRecentMapsButton:Dock(BOTTOM)
		saveRecentMapsButton.Paint = function(self, w, h)
			draw.RoundedBox(0, 0, 0, w, h, Color(148, 205, 243))
		end
		saveRecentMapsButton.DoClick = function()
			SaveRecentMaps(fileContent)
		end
	end)

	
	MVGuiPanel:AddSheet("RecentMaps", recentMapsPanel21, "icon16/application_view_list.png")
	
	-- -- CSSMaps Tab
	-- local CSSMapsPanel = vgui.Create("DPanel", MVGuiPanel)
	-- CSSMapsPanel:SetBackgroundColor(Color(240, 240, 240))

	-- net.Receive("PSY_MapVote_SendCSSMaps", function()
	-- 	CSSMapsPanel:Clear()
	-- 	local fileContent = net.ReadTable()

	-- 	local CSSMapsList = vgui.Create("DListView", CSSMapsPanel)
	-- 	CSSMapsList:Dock(FILL)
	-- 	CSSMapsList:SetMultiSelect(false)
	-- 	CSSMapsList:AddColumn("Maps containing CSS content")
	
	-- 	for _, mapName in ipairs(fileContent) do
	-- 		CSSMapsList:AddLine(mapName)
	-- 	end
	
	-- 	local addEntryButton = vgui.Create("DButton", CSSMapsPanel)
	-- 	addEntryButton:SetText("Add Entry")
	-- 	addEntryButton:SetSize(100, 30)
	-- 	addEntryButton:Dock(BOTTOM)
	-- 	addEntryButton.Paint = function(self, w, h)
	-- 		draw.RoundedBox(0, 0, 0, w, h, Color(148, 205, 243))
	-- 	end
	-- 	addEntryButton.DoClick = function()
	-- 		Derma_StringRequest(
	-- 			"Add Entry",
	-- 			"Enter the map name:",
	-- 			"",
	-- 			function(text)
	-- 				CSSMapsList:AddLine(text)
	-- 				table.insert(fileContent,text)
	-- 			end
	-- 		)
	-- 	end

	-- 	local addCurrentMapButton = vgui.Create("DButton", CSSMapsPanel)
	-- 	addCurrentMapButton:SetText("Add Current Map")
	-- 	addCurrentMapButton:SetSize(100, 30)
	-- 	addCurrentMapButton:Dock(BOTTOM)
	-- 	addCurrentMapButton.Paint = function(self, w, h)
	-- 		draw.RoundedBox(0, 0, 0, w, h, Color(174, 217, 246))
	-- 	end
	-- 	addCurrentMapButton.DoClick = function()
	-- 		local _map = game.GetMap()
	-- 		if not table.HasValue(fileContent, _map) then
	-- 			CSSMapsList:AddLine(_map)
	-- 			table.insert(fileContent, _map)
	-- 		end
	-- 	end

	-- 	local removeEntryButton = vgui.Create("DButton", CSSMapsPanel)
	-- 	removeEntryButton:SetText("Remove Entry")
	-- 	removeEntryButton:SetSize(100, 30)
	-- 	removeEntryButton:Dock(BOTTOM)
	-- 	removeEntryButton.Paint = function(self, w, h)
	-- 		draw.RoundedBox(0, 0, 0, w, h, Color(148, 205, 243))
	-- 	end
	-- 	removeEntryButton.DoClick = function()
	-- 		local selectedLine = CSSMapsList:GetSelectedLine()
	-- 		if selectedLine then
	-- 			CSSMapsList:RemoveLine(selectedLine) 
	-- 			table.remove(fileContent, selectedLine)
	-- 		end
	-- 	end

	-- 	local saveCSSMapsButton = vgui.Create("DButton", CSSMapsPanel)
	-- 	saveCSSMapsButton:SetText("Save")
	-- 	saveCSSMapsButton:SetSize(100, 30)
	-- 	saveCSSMapsButton:Dock(BOTTOM)
	-- 	saveCSSMapsButton.Paint = function(self, w, h)
	-- 		draw.RoundedBox(0, 0, 0, w, h, Color(174, 217, 246))
	-- 	end
	-- 	saveCSSMapsButton.DoClick = function()
	-- 		saveCSSMaps(fileContent)
	-- 	end
	-- end)

	
	-- MVGuiPanel:AddSheet("CSSMaps", CSSMapsPanel, "icon16/exclamation.png")



	-- Useful Addons Tab
	local usefulAddonsPanel = vgui.Create("DScrollPanel", MVGuiPanel)
	usefulAddonsPanel:SetBackgroundColor(Color(240, 240, 240))
	usefulAddonsPanel.Paint = function(self, w, h)
		draw.RoundedBox(0, 0, 0, w, h, Color(209, 209, 209)) 
	end
	net.Receive("PSY_MapVote_OfferUsefulAddons", function()
		usefulAddonsPanel:Clear()
		local xtable = net.ReadTable()

		local function AddElementToUsefulAddonsPanel(wsid, desc)
			local addonPanel = vgui.Create("DPanel", usefulAddonsPanel)
			addonPanel:Dock(TOP)
			addonPanel:SetSize(usefulAddonsPanel:GetWide(), usefulAddonsPanel:GetTall() / 4)
			addonPanel:DockMargin( 10, 5, 10, 0 )
			addonPanel.Paint = function(self, w, h)
				draw.RoundedBox(6, 0, 0, w, h, Color(158, 221, 255)) 
			end

			local addonPanelImage = vgui.Create("DImageButton", addonPanel)
			addonPanelImage:SetSize(addonPanel:GetTall() - 20,addonPanel:GetTall() - 20)
			addonPanelImage:SetPos(10,(addonPanel:GetTall() - addonPanelImage:GetTall()) / 2)
			steamworks.FileInfo(wsid, function(result)
				if file.Exists("cache/workshop/"..result.previewid..".cache", "GAME") then
					addonPanelImage:SetMaterial(AddonMaterial("cache/workshop/"..result.previewid..".cache"))
				else
					steamworks.Download(result.previewid, true, function(cachePath)
						if cachePath ~= nil then 
							addonPanelImage:SetMaterial(AddonMaterial(cachePath))
						else
							addonPanelImage:SetMaterial( "materials/icons/gmod_logo.png"  )
						end
					end) 
				end
			end)
			

			local addonPanelLabel = vgui.Create("DLabel", addonPanel)
			addonPanelLabel:SetSize(addonPanel:GetWide() - 210, addonPanelImage:GetTall())
			addonPanelLabel:SetPos(addonPanelImage:GetX() + addonPanelImage:GetWide() + 5,(addonPanel:GetTall() - addonPanelLabel:GetTall()) / 2)
			addonPanelLabel:SetTextColor( Color(0,0,0) )
			addonPanelLabel:SetFont( "PSY_GUIFont" )
			addonPanelLabel:SetText(desc)
			addonPanelLabel:SetTextInset( 5, 0 )
			addonPanelLabel:SetWrap(true)
			addonPanelLabel.Paint = function(self, w, h)
				draw.RoundedBox(6, 0, 0, w, h, Color(255, 255, 255)) 
			end

			addonPanelImage.DoClick = function()
				steamworks.ViewFile( wsid )
			end
		end

		for k,v in ipairs(xtable) do
			AddElementToUsefulAddonsPanel(v.wsid, v.desc)
		end
	end)
	MVGuiPanel:AddSheet("UsefulAddons", usefulAddonsPanel, "icon16/thumb_up.png")

	-- Installed Addons Tab
	local installedAddonsPanel = vgui.Create("DScrollPanel", MVGuiPanel)
	installedAddonsPanel:SetBackgroundColor(Color(240, 240, 240))
	installedAddonsPanel.Paint = function(self, w, h)
		draw.RoundedBox(0, 0, 0, w, h, Color(209, 209, 209)) 
	end

	local installedAddonsPanel2 = vgui.Create("DScrollPanel", installedAddonsPanel)
	installedAddonsPanel2:Dock(FILL)
	installedAddonsPanel2:SetSize(500,640)

	local searchEntry = vgui.Create("DTextEntry", installedAddonsPanel)
	searchEntry:SetPlaceholderText("Search Addons...")
	searchEntry:SetSize(200, 25)
	searchEntry:Dock(TOP)

	net.Receive("PSY_MapVote_OfferInstalledAddons", function()
		installedAddonsPanel2:Clear()
		
		local compressedLength = net.ReadUInt(32)
		local compressedString = net.ReadData(compressedLength) 
		local xtable = uncompressString(compressedString)
		searchEntry.OnChange = function(self)
			local searchText = searchEntry:GetText()
			for _, child in ipairs(installedAddonsPanel2:GetCanvas():GetChildren()) do
				if IsValid(child) and child:GetName() ~= "DTextEntry" then
					local title = child:GetChildren()[2]:GetText():lower()
					if searchText == "" or title:find(searchText, 1, true) then
						child:SetVisible(true)
					else
						child:SetVisible(false)
					end
				end
			end
			installedAddonsPanel2:GetCanvas():InvalidateLayout(true)
		end
		
		local function setContentOfPanel(k, wsid, desc, title)
			if not IsValid(installedAddonsPanel2:GetCanvas():GetChildren()[k]) then return end
			local img = installedAddonsPanel2:GetCanvas():GetChildren()[k]:GetChildren()[1]
			local lab = installedAddonsPanel2:GetCanvas():GetChildren()[k]:GetChildren()[2]
			lab:SetText(title.."\n"..desc)
			if IsValid(img) then
				if iconcache[wsid] ~= nil then 
					img:SetMaterial(AddonMaterial(iconcache[wsid])) 
				else
					steamworks.FileInfo(wsid, function(result)
						if file.Exists("cache/workshop/"..result.previewid..".cache", "GAME") then
							iconcache[wsid] = "cache/workshop/"..result.previewid..".cache"
							img:SetMaterial(AddonMaterial("cache/workshop/"..result.previewid..".cache"))
						else
							steamworks.Download(result.previewid, true, function(cachePath)
								if cachePath ~= nil and IsValid(img) then 
									iconcache[wsid] = cachePath
									img:SetMaterial(AddonMaterial(cachePath))
								elseif IsValid(img) then
									img:SetMaterial(Material("materials/icons/gmod_logo.png")) 
								end
							end) 
						end
					end)
				end

				if IsValid(img) then 
					img.DoClick = function()
						steamworks.ViewFile( wsid )
					end
				end
			end
		end

		local function AddElementToinstalledAddonsPanel(k)
			local addonPanel = vgui.Create("DPanel", installedAddonsPanel2)
			addonPanel.index = k
			addonPanel:Dock(TOP)
			addonPanel:SetSize(installedAddonsPanel2:GetWide(), installedAddonsPanel2:GetTall() / 4)
			addonPanel:DockMargin(10, 5, 10, 0)
			addonPanel.Paint = function(self, w, h)
				draw.RoundedBox(6, 0, 0, w, h, Color(158, 221, 255)) 
			end

			local addonPanelImage = vgui.Create("DImageButton", addonPanel)
			addonPanelImage:SetSize(addonPanel:GetTall() - 20,addonPanel:GetTall() - 20)
			addonPanelImage:SetPos(10, (addonPanel:GetTall() - addonPanelImage:GetTall()) / 2)
			
			local addonPanelLabel = vgui.Create("DLabel", addonPanel)
			addonPanelLabel:SetSize(addonPanel:GetWide() - 210, addonPanelImage:GetTall())
			addonPanelLabel:SetPos(addonPanelImage:GetX() + addonPanelImage:GetWide() + 5, (addonPanel:GetTall() - addonPanelLabel:GetTall()) / 2)
			addonPanelLabel:SetTextColor( Color(0,0,0) )
			addonPanelLabel:SetFont( "PSY_GUIFont" )
			
			addonPanelLabel:SetTextInset(5, 0)
			addonPanelLabel:SetWrap(true)
			addonPanelLabel.Paint = function(self, w, h)
				draw.RoundedBox(6, 0, 0, w, h, Color(255, 255, 255)) 
			end
		end
		
		for k,v in ipairs(xtable) do
			local xresult = {}
			AddElementToinstalledAddonsPanel(k)
			steamworks.FileInfo(v.wsid, function(result) 
				if searchEntry:GetValue() == "" or result.title:lower():find(searchEntry:GetValue():lower(), 1, true) then
					setContentOfPanel(k, v.wsid, result.description, result.title)
				end
			end)
		end
	end)
	MVGuiPanel:AddSheet("InstalledAddons", installedAddonsPanel, "icon16/script.png")


	-- Installed Maps Tab
	local installedMapsPanel = vgui.Create("DScrollPanel", MVGuiPanel)
	installedMapsPanel:SetBackgroundColor(Color(240, 240, 240))
	installedMapsPanel.Paint = function(self, w, h)
		draw.RoundedBox(0, 0, 0, w, h, Color(209, 209, 209)) 
	end

	local installedMapsPanel2 = vgui.Create("DScrollPanel", installedMapsPanel)
	installedMapsPanel2:Dock(FILL)
	installedMapsPanel2:SetSize(500,640)

	local searchEntry = vgui.Create("DTextEntry", installedMapsPanel)
	searchEntry:SetPlaceholderText("Search Maps...")
	searchEntry:SetSize(200, 25)
	searchEntry:Dock(TOP)

	net.Receive("PSY_MapVote_OfferInstalledMaps", function()
		installedMapsPanel2:Clear()
		local compressedLength = net.ReadUInt(32)
		local compressedString = net.ReadData(compressedLength)
		local xtable = uncompressString(compressedString)
		
		searchEntry.OnChange = function(self)
			local searchText = searchEntry:GetText()
			for _, child in ipairs(installedMapsPanel2:GetCanvas():GetChildren()) do
				if IsValid(child) and child:GetName() ~= "DTextEntry" and child:GetName() ~= "Panel" then
					local title = child:GetChildren()[2]:GetText():lower()
					if searchText == "" or title:find(searchText, 1, true) then
						child:SetVisible(true)
					else
						child:SetVisible(false)
					end
				end
			end
			installedMapsPanel2:GetCanvas():InvalidateLayout(true)
		end
		
		local function setContentOfPanel(k, wsid, desc, title)
			if not IsValid(installedMapsPanel2:GetCanvas():GetChildren()[k]) then return end
			local img = installedMapsPanel2:GetCanvas():GetChildren()[k]:GetChildren()[1]
			local lab = installedMapsPanel2:GetCanvas():GetChildren()[k]:GetChildren()[2]
			--local mapButton = installedMapsPanel2:GetCanvas():GetChildren()[k]:GetChildren()[3]:GetChildren()[1]

			lab:SetText(title.."\n"..desc)
			if IsValid(img) then
				if iconcache[wsid] ~= nil then 
					img:SetMaterial(AddonMaterial(iconcache[wsid])) 
				else
					steamworks.FileInfo(wsid, function(result)
						if file.Exists("cache/workshop/"..result.previewid..".cache", "GAME") and IsValid(img) then
							iconcache[wsid] = "cache/workshop/"..result.previewid..".cache"
							img:SetMaterial(AddonMaterial("cache/workshop/"..result.previewid..".cache"))
						else
							steamworks.Download(result.previewid, true, function(cachePath)
								if cachePath ~= nil and IsValid(img) then 
									iconcache[wsid] = cachePath
									img:SetMaterial(AddonMaterial(cachePath))
								elseif IsValid(img) then
									img:SetMaterial(Material("materials/icons/gmod_logo.png")) 
								end
							end) 
						end
					end)
				end

				if IsValid(img) then 
					img.DoClick = function()
						steamworks.ViewFile( wsid )
					end
				end
			end

		end

		local function AddElementToinstalledMapsPanel(k)
			local mapsPanel = vgui.Create("DPanel", installedMapsPanel2)
			mapsPanel.index = k
			mapsPanel:Dock(TOP)
			mapsPanel:SetSize(installedMapsPanel2:GetWide(), installedMapsPanel2:GetTall() / 4)
			mapsPanel:DockMargin(10, 5, 10, 0)
			mapsPanel.Paint = function(self, w, h)
				draw.RoundedBox(6, 0, 0, w, h, Color(158, 221, 255)) 
			end

			local mapsPanelImage = vgui.Create("DImageButton", mapsPanel)
			mapsPanelImage:SetSize(mapsPanel:GetTall() - 20,mapsPanel:GetTall() - 20)
			mapsPanelImage:SetPos(10, (mapsPanel:GetTall() - mapsPanelImage:GetTall()) / 2)
			
			local mapsPanelLabel = vgui.Create("DLabel", mapsPanel)
			mapsPanelLabel:SetSize(mapsPanel:GetWide() - 210, mapsPanelImage:GetTall())
			mapsPanelLabel:SetPos(mapsPanelImage:GetX() + mapsPanelImage:GetWide() + 5, (mapsPanel:GetTall() - mapsPanelLabel:GetTall()) / 2)
			mapsPanelLabel:SetTextColor( Color(0,0,0) )
			mapsPanelLabel:SetFont( "PSY_GUIFont" )

			mapsPanelLabel:SetTextInset(5, 0)
			mapsPanelLabel:SetWrap(true)
			mapsPanelLabel.Paint = function(self, w, h)
				draw.RoundedBox(6, 0, 0, w, h, Color(255, 255, 255)) 
			end

			--local mapsPanelLoadMapPanel =  vgui.Create("Panel", mapsPanel)
			--mapsPanelLoadMapPanel:SetSize(25,25)
			--mapsPanelLoadMapPanel:SetText("")
			--mapsPanelLoadMapPanel:SetPos(mapsPanel:GetWide() - mapsPanelLoadMapPanel:GetWide() * 3 - 12, 120)
			--local mapsPanelLoadMapButton = vgui.Create("DImageButton", mapsPanelLoadMapPanel)
			--mapsPanelLoadMapButton:Dock(FILL)
			--mapsPanelLoadMapButton:SetText("")
			--mapsPanelLoadMapButton:SetMaterial("materials/icons/redo.png")
			--mapsPanelLoadMapButton:SetTooltip("Switch to this Map")
		end
		
		for k,v in ipairs(xtable) do
			local xresult = {}
			AddElementToinstalledMapsPanel(k)
			steamworks.FileInfo(tonumber(v.wsid), function(result) 
				if (searchEntry:GetValue() == "" or result.title:lower():find(searchEntry:GetValue():lower(), 1, true)) and result.description ~= nil then
					setContentOfPanel(k, v.wsid, result.description, result.title)
				end
			end)
		end
	end)
	MVGuiPanel:AddSheet("InstalledMaps", installedMapsPanel, "icon16/script.png")


	-- ConCommands Tab
	local conCommandsPanel = vgui.Create("DScrollPanel", MVGuiPanel)
	conCommandsPanel:SetBackgroundColor(Color(240, 240, 240))
	conCommandsPanel.Paint = function(self, w, h)
		draw.RoundedBox(0, 0, 0, w, h, Color(209, 209, 209)) 
	end
	net.Receive("PSY_MapVote_OfferConCommands", function()
		conCommandsPanel:Clear()
		local xtable = net.ReadTable()

		local function AddElementToConCommandsPanel(command, desc)
			local conCommandButton = vgui.Create("DButton", conCommandsPanel)
			conCommandButton:Dock(TOP)
			conCommandButton:SetSize(conCommandsPanel:GetWide(), conCommandsPanel:GetTall() / 10)
			conCommandButton:DockMargin( 10, 5, 10, 0 )
			conCommandButton:SetText(command)
			conCommandButton:SetTooltip(desc)
			conCommandButton:SetFontInternal("DermaLarge")
			conCommandButton:SetTextColor(Color(255, 255, 255))
			conCommandButton.Paint = function(self, w, h)
				draw.RoundedBox(6, 0, 0, w, h, Color(158, 221, 255)) 
			end

			conCommandButton.DoClick = function()
				net.Start("PSY_MapVote_ExecuteConCommands")
					net.WriteString(command)
				net.SendToServer()
			end
		end

		for k,v in ipairs(xtable) do
			AddElementToConCommandsPanel(v.command, v.desc)
		end
	end)
	MVGuiPanel:AddSheet("ConCommands", conCommandsPanel, "icon16/application_osx_terminal.png")

	-- CleanUp Tab
	local cleanupPanel = vgui.Create("DPanel", MVGuiPanel)
	cleanupPanel:SetBackgroundColor(Color(240, 240, 240))
	do

		local cleanupListView = vgui.Create("DListView", cleanupPanel)
		cleanupListView:Dock(FILL)
		cleanupListView:AddColumn("Map / Gamemode")
		cleanupListView:AddColumn("Path")

		local cleanupTextPanel = vgui.Create("DPanel", cleanupPanel)
		cleanupTextPanel:Dock(BOTTOM)
		cleanupTextPanel:SetSize(500,50)
		cleanupTextPanel:SetText("")

		local generateListButton = vgui.Create("DButton", cleanupTextPanel)
		generateListButton:SetText("Generate List")
		generateListButton:SetTooltip("Generates a List of all Maps and Gamemodes that take up space in saved files but aren't installed on the server")
		generateListButton:Dock(BOTTOM)
		generateListButton.Paint = function(self, w, h)
			draw.RoundedBox(0, 0, 0, w, h, Color(148, 205, 243))
		end
		generateListButton.DoClick = function()
			generateListButton:Remove()
			local cleanDataButton = vgui.Create("DButton", cleanupTextPanel)
			cleanDataButton:SetText("Clean Data")
			cleanDataButton:Dock(BOTTOM)
			cleanDataButton.Paint = function(self, w, h)
				draw.RoundedBox(0, 0, 0, w, h, Color(148, 205, 243))
			end
			cleanDataButton.DoClick = function()
				net.Start("PSY_MapVote_CleanupData")
				net.SendToServer()
				cleanupListView:Clear()
			end
			LoadCleanupData()
		end

		local cleanupTextLabel = vgui.Create("DLabel", cleanupTextPanel)
		cleanupTextLabel:Dock(TOP)
		cleanupTextLabel:SetText("")

		net.Receive("PSY_MapVote_SendCleanupData", function()
			local compressedLength = net.ReadUInt(32)
			local compressedString = net.ReadData(compressedLength)
			local data = uncompressString(compressedString)
			
			cleanupListView:Clear()
			for _, row in ipairs(data) do
				cleanupListView:AddLine(row.thing, row.path)
			end
			
			cleanupTextLabel:SetContentAlignment( 8 )
			if not table.IsEmpty(data) then
				cleanupTextLabel:SetText("Unused Data Sets in total: "..table.Count(data))
			else
				cleanupTextLabel:SetText("Can't Cleanup. No unused Data Sets found!")
			end
			cleanupTextLabel:SetTextColor(Color(0,0,0))
		end)
	end

	MVGuiPanel:AddSheet("Cleanup", cleanupPanel, "icon16/bin_closed.png")

	local function SetTabTooltips(propertySheet)
		
		for _, tab in pairs(propertySheet.Items) do
			local tabName = tab.Tab:GetText()
			if tooltips[tabName] then
				tab.Tab:SetTooltip(tooltips[tabName])
			end
		end
	end
	SetTabTooltips(MVGuiPanel)
end


hook.Add("InitPostEntity", "CreateConfigEditorGUI", function()
	if LocalPlayer():IsAdmin() then
		concommand.Add("mvmenu", function()
			MapVote_CreateGUI()
		end)
	end
end)

net.Receive("PSY_MapVote_OpenCSGUI", function()
	MapVote_CreateGUI()
end)


-- hook.Add( "OnPlayerChat", "OpenMapVoteMenu", function( ply, strText, bTeam, bDead ) 
--    if ( ply != LocalPlayer() ) then return end

-- 	if string.lower(strText) == "!reportcss" then
-- 		reportCSS()
-- 		return
-- 	end
	
-- end)

-- concommand.Add("mapvote_test2", function( ply, cmd, args )
-- 	PrintTable(ents.GetAll())
-- 	PrintTable(ents.FindInSphere( LocalPlayer():GetPos(), tonumber(args[1]) ) )
-- 	local _ = ents.GetAll()
-- 	local _counter = 0
	
-- 	for k,v in ipairs(_) do
-- 		if not v:IsWeapon() then continue end
-- 		_counter = _counter + 1
-- 	end
-- 	print(_counter.." Waffen insgesamt")
	
-- end)