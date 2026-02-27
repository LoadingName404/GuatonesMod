-- sv_wins.lua
-- Victorias persistentes por SteamID guardadas en SQL
-- Se acumulan entre mapas y sesiones de servidor

util.AddNetworkString("mb_wins_sync")
util.AddNetworkString("mb_wins_request")

-- ============================================================
-- Tabla SQL
-- ============================================================

function GM:SetupWinsTable()
	local res = sql.Query([[
		CREATE TABLE IF NOT EXISTS mb_wins (
			steamid   TEXT PRIMARY KEY,
			name      TEXT,
			wins      INTEGER DEFAULT 0
		)
	]])
	if res == false then
		print("[MelonBomber Wins] SQL error al crear tabla: " .. sql.LastError())
	end
end

-- ============================================================
-- Leer / escribir victorias
-- ============================================================

function GM:GetPlayerWins(steamid)
	local row = sql.QueryRow("SELECT wins FROM mb_wins WHERE steamid = " .. sql.SQLStr(steamid))
	if row then
		return tonumber(row.wins) or 0
	end
	return 0
end

function GM:AddPlayerWin(ply)
	local steamid = ply:SteamID()
	local name    = sql.SQLStr(ply:Nick())
	local sid     = sql.SQLStr(steamid)

	-- Upsert: inserta si no existe, actualiza si ya existe
	local exists = sql.QueryRow("SELECT steamid FROM mb_wins WHERE steamid = " .. sid)
	if exists then
		sql.Query("UPDATE mb_wins SET wins = wins + 1, name = " .. name .. " WHERE steamid = " .. sid)
	else
		sql.Query("INSERT INTO mb_wins (steamid, name, wins) VALUES (" .. sid .. ", " .. name .. ", 1)")
	end

	local newWins = self:GetPlayerWins(steamid)
	ply:SetNWInt("mb_persistent_wins", newWins)
	self:BroadcastWins()
end

-- ============================================================
-- Sincronización con clientes
-- ============================================================

-- Envía la tabla completa de victorias a un jugador (o a todos)
function GM:BroadcastWins(target)
	local rows = sql.Query("SELECT steamid, name, wins FROM mb_wins ORDER BY wins DESC LIMIT 100")
	local data = rows or {}

	local json = util.TableToJSON(data)

	net.Start("mb_wins_sync")
	net.WriteString(json)
	if IsValid(target) then
		net.Send(target)
	else
		net.Broadcast()
	end
end

-- Cuando un jugador se conecta: asignarle su NWInt y mandarle la tabla
function GM:WinsSetupPlayer(ply)
	timer.Simple(2, function()
		if not IsValid(ply) then return end
		local wins = self:GetPlayerWins(ply:SteamID())
		ply:SetNWInt("mb_persistent_wins", wins)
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
