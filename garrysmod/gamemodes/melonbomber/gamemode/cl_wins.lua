-- cl_wins.lua
-- Recibe y guarda la tabla de victorias del servidor

MB_Wins = MB_Wins or {}  -- tabla global: [steamid] = {name, wins}

local DBG = true
local function WinsLog(msg)
	if not DBG then return end
	MsgC(Color(100, 255, 180), "[MB Wins CLIENT] ", Color(255, 255, 255), tostring(msg) .. "\n")
end

net.Receive("mb_wins_sync", function()
	local json = net.ReadString()
	WinsLog("net 'mb_wins_sync' recibido (" .. #json .. " bytes)")

	local data = util.JSONToTable(json)
	if not data then
		WinsLog("ERROR: util.JSONToTable devolvió nil — JSON inválido")
		WinsLog("JSON recibido: " .. json)
		return
	end

	WinsLog("JSON parseado OK -> " .. #data .. " entradas")
	MB_Wins = {}
	for _, row in ipairs(data) do
		WinsLog("  steamid=" .. tostring(row.steamid) .. " | name=" .. tostring(row.name) .. " | wins=" .. tostring(row.wins))
		MB_Wins[row.steamid] = {
			name = row.name,
			wins = tonumber(row.wins) or 0
		}
	end
	WinsLog("MB_Wins actualizado, total entradas: " .. table.Count(MB_Wins))
end)

-- Función helper accesible desde el HUD o scoreboard:
-- MB_GetWins(steamid) → número de victorias
function MB_GetWins(steamid)
	if MB_Wins[steamid] then
		return MB_Wins[steamid].wins
	end
	-- fallback al NWInt del propio jugador
	if IsValid(LocalPlayer()) and LocalPlayer():SteamID() == steamid then
		return LocalPlayer():GetNWInt("mb_persistent_wins", 0)
	end
	return 0
end

-- Comando de cliente para diagnosticar el estado local
concommand.Add("mb_wins_debug_cl", function()
	WinsLog("=== Estado local MB_Wins ===")
	local count = table.Count(MB_Wins)
	if count == 0 then
		WinsLog("  MB_Wins está VACÍO")
	else
		for sid, data in pairs(MB_Wins) do
			WinsLog("  " .. sid .. " -> " .. data.name .. " | " .. data.wins .. " wins")
		end
	end
	if IsValid(LocalPlayer()) then
		WinsLog("  Mi NWInt 'mb_persistent_wins' = " .. LocalPlayer():GetNWInt("mb_persistent_wins", -999))
	end
	-- pedir refresco al servidor
	WinsLog("  Solicitando refresco al servidor...")
	net.Start("mb_wins_request")
	net.SendToServer()
end)
