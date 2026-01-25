DR.AnnouncerName = DR.AnnouncerName or "HELP" -- incase the file refreshes
DR.AnnouncerColor = DR.AnnouncerColor or DR.Colors.Text.Alizarin

function DR:SetAnnouncerName( name )
	DR.AnnouncerName = name
end

function DR:SetAnnouncerColor( col )
	DR.AnnouncerColor = col
end

function DR:SetAnnouncerTable( tbl )
	msgs = tbl
end

function DR:GetAnnouncerTable( )
	return msgs
end



local msgs = {}

msgs = {
	"No dudes en consultarle al STAFF sobre cualquier cosa, están aqui para ayudarte.",
	"Escribe !rtv para forzar un cambio de mapa.",
	"Escribe !crosshair para customizar tu crosshair.",
	"Escribe !help o presiona F1 para obtener ayuda sobre el modo de juego.",
	"Cambia la posición del HUD presionando F2 o escribiendo !settings.",
	"Cambia la duración de los nombres en pantalla presionando F2 o escribiendo !settings.",
	"Los botones se activan automáticamente.. Solo camina hacia ellos!",
	"¿Sabías que las armas tienen patrones de retroceso? Apunta hacia abajo suavemente para concentrar tu ráfaga.!",
	"¿Demasiado ruido? Mutea a los jugadores a traves del Scoreboard presionando TAB.",
	"Desactiva estos mensajes a traves de !settings o presionando F2.",
	"Activa el modo Thirdperson, desactiva el Autojump, cambia la posición de tu HUD y más presionando F2.",
	"Cambia tu tema de HUD en el menu de F2.",
	"Desconectarse mientras se está en el equipo de la Muerte no está permitido y se considerará como evasión de la muerte.. Se te obligará a jugar 1 ronda adicional como Muerte.",
}

function DR:AddAnnouncement( ann )
	table.insert( msgs, ann or "Blank Announcement" )
end

local AnnouncementInterval = CreateClientConVar("deathrun_announcement_interval", 60, true, false)
local AnnouncementEnabled = CreateClientConVar("deathrun_enable_announcements", 1, true, false)

local idx = 1

local function DoAnnouncements()
	if AnnouncementEnabled:GetBool() == false then return end

	chat.AddText(DR.Colors.Text.Clouds, "[", DR.AnnouncerColor, DR.AnnouncerName, DR.Colors.Text.Clouds, "] "..(msgs[idx]))
	idx = idx + 1
	if idx > #msgs then idx = 1 end
end

cvars.AddChangeCallback( "deathrun_announcement_interval", function( name, old, new )
	timer.Destroy("DeathrunAnnouncementTimer")
	timer.Create("DeathrunAnnouncementTimer", new, 0, function()
		DoAnnouncements()
	end)
end, "DeathrunAnnouncementInterval")

timer.Create("DeathrunAnnouncementTimer", AnnouncementInterval:GetFloat(), 0, function()
	DoAnnouncements()
end)