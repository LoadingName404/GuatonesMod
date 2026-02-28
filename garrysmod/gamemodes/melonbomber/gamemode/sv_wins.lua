-- sv_wins.lua
-- Victorias persistentes por SteamID guardadas en SQL
-- Se acumulan entre mapas y sesiones de servidor

util.AddNetworkString("mb_wins_sync")
util.AddNetworkString("mb_wins_request")

-- ============================================================
-- DEBUG  (pon DBG = false para silenciar)
-- ============================================================
local DBG = true
local function WinsLog(msg)
	if not DBG then return end
	MsgC(Color(100, 220, 255), "[MB Wins] ", Color(255, 255, 255), tostring(msg) .. "\n")
end

-- ============================================================
-- Tabla SQL
-- ============================================================

function GM:SetupWinsTable()
	WinsLog("SetupWinsTable() ejecutado")
	local res = sql.Query([[
		CREATE TABLE IF NOT EXISTS mb_wins (
			steamid   TEXT PRIMARY KEY,
			name      TEXT,
			wins      INTEGER DEFAULT 0
		)
	]])
	if res == false then
		WinsLog("ERROR creando tabla: " .. sql.LastError())
	else
		WinsLog("Tabla mb_wins OK")
	end
end

-- ============================================================
-- Leer / escribir victorias
-- ============================================================

function GM:GetPlayerWins(steamid)
	local row = sql.QueryRow("SELECT wins FROM mb_wins WHERE steamid = " .. sql.SQLStr(steamid))
	local wins = row and (tonumber(row.wins) or 0) or 0
	WinsLog("GetPlayerWins(" .. steamid .. ") = " .. wins)
	return wins
end

function GM:AddPlayerWin(ply)
	local steamid = ply:SteamID()
	local name    = sql.SQLStr(ply:Nick())
	local sid     = sql.SQLStr(steamid)

	WinsLog("AddPlayerWin() llamado para " .. ply:Nick() .. " (" .. steamid .. ")")

	-- Upsert: inserta si no existe, actualiza si ya existe
	local exists = sql.QueryRow("SELECT steamid FROM mb_wins WHERE steamid = " .. sid)
	if exists then
		WinsLog("  -> jugador encontrado en BD, haciendo UPDATE")
		local r = sql.Query("UPDATE mb_wins SET wins = wins + 1, name = " .. name .. " WHERE steamid = " .. sid)
		if r == false then WinsLog("  -> ERROR UPDATE: " .. sql.LastError()) end
	else
		WinsLog("  -> jugador NO encontrado en BD, haciendo INSERT")
		local r = sql.Query("INSERT INTO mb_wins (steamid, name, wins) VALUES (" .. sid .. ", " .. name .. ", 1)")
		if r == false then WinsLog("  -> ERROR INSERT: " .. sql.LastError()) end
	end

	local newWins = self:GetPlayerWins(steamid)
	WinsLog("  -> wins nuevos en BD: " .. newWins)

	ply:SetNWInt("mb_persistent_wins", newWins)
	WinsLog("  -> NWInt 'mb_persistent_wins' seteado a " .. newWins)

	self:BroadcastWins()
end

-- ============================================================
-- Sincronización con clientes
-- ============================================================

-- Envía la tabla completa de victorias a un jugador (o a todos)
function GM:BroadcastWins(target)
	local rows = sql.Query("SELECT steamid, name, wins FROM mb_wins ORDER BY wins DESC LIMIT 100")
	local data = rows or {}

	WinsLog("BroadcastWins() -> " .. #data .. " filas en BD")
	for i, row in ipairs(data) do
		WinsLog("  [" .. i .. "] " .. tostring(row.name) .. " | wins=" .. tostring(row.wins) .. " | steamid=" .. tostring(row.steamid))
	end

	local json = util.TableToJSON(data)
	WinsLog("  JSON generado (" .. #json .. " bytes)")

	net.Start("mb_wins_sync")
	net.WriteString(json)
	if IsValid(target) then
		WinsLog("  Enviando a: " .. target:Nick())
		net.Send(target)
	else
		WinsLog("  Enviando a todos (Broadcast)")
		net.Broadcast()
	end
end

-- Cuando un jugador se conecta: asignarle su NWInt y mandarle la tabla
function GM:WinsSetupPlayer(ply)
	WinsLog("WinsSetupPlayer() -> esperando 2s para " .. ply:Nick())
	timer.Simple(2, function()
		if not IsValid(ply) then
			WinsLog("WinsSetupPlayer() -> jugador ya no válido, abortando")
			return
		end
		local wins = self:GetPlayerWins(ply:SteamID())
		ply:SetNWInt("mb_persistent_wins", wins)
		WinsLog("WinsSetupPlayer() -> NWInt seteado a " .. wins .. " para " .. ply:Nick())
		self:BroadcastWins(ply)
	end)
end

hook.Add("PlayerInitialSpawn", "mb_wins_init_player", function(ply)
	GAMEMODE:WinsSetupPlayer(ply)
end)

-- Cliente pidiendo refresco manual
net.Receive("mb_wins_request", function(len, ply)
	GAMEMODE:BroadcastWins(ply)
end)

-- ============================================================
-- Comando para ver el ranking en consola/chat (servidor y admins)
-- ============================================================

concommand.Add("mb_wins_top", function(ply, cmd, args)
	local limit = tonumber(args[1]) or 10
	local rows  = sql.Query("SELECT name, wins FROM mb_wins ORDER BY wins DESC LIMIT " .. math.Clamp(limit, 1, 100))

	local lines = {}
	table.insert(lines, "--- Top " .. limit .. " victorias MelonBomber ---")
	if rows then
		for i, row in ipairs(rows) do
			table.insert(lines, i .. ". " .. row.name .. "  -  " .. row.wins .. " victorias")
		end
	else
		table.insert(lines, "(sin datos)")
	end

	if IsValid(ply) then
		for _, line in ipairs(lines) do ply:ChatPrint(line) end
	else
		for _, line in ipairs(lines) do print(line) end
	end
end)

-- Resetear victorias de un jugador (solo admins)
concommand.Add("mb_wins_reset", function(ply, cmd, args)
	if IsValid(ply) and not ply:IsAdmin() then
		ply:ChatPrint("[MelonBomber] No tienes permisos.")
		return
	end
	local target = args[1]
	if not target then
		local msg = "Uso: mb_wins_reset <steamid>"
		if IsValid(ply) then ply:ChatPrint(msg) else print(msg) end
		return
	end
	sql.Query("DELETE FROM mb_wins WHERE steamid = " .. sql.SQLStr(target))
	local msg = "[MelonBomber] Victorias de " .. target .. " reseteadas."
	if IsValid(ply) then ply:ChatPrint(msg) else print(msg) end
	GAMEMODE:BroadcastWins()
end)
