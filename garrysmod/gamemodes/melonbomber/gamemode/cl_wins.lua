-- cl_wins.lua
-- Recibe y guarda la tabla de victorias del servidor

MB_Wins = MB_Wins or {}  -- tabla global: [steamid] = {name, wins}

net.Receive("mb_wins_sync", function()
	local json = net.ReadString()
	local data = util.JSONToTable(json) or {}
	MB_Wins = {}
	for _, row in ipairs(data) do
		MB_Wins[row.steamid] = {
			name = row.name,
			wins = tonumber(row.wins) or 0
		}
	end
end)

-- Función helper accesible desde el HUD o scoreboard:
-- MB_GetWins(steamid) → número de victorias
function MB_GetWins(steamid)
	if MB_Wins[steamid] then
		return MB_Wins[steamid].wins
	end
	return LocalPlayer():IsValid() and LocalPlayer():GetNWInt("mb_persistent_wins", 0) or 0
end
