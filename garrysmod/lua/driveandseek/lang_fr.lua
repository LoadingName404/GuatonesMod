if engine.ActiveGamemode() ~= "driveandseek" then return end

return {
	["state.waiting"] = "ESPERANDO JUGADORES",
	["state.headstart"] = "PREPARACIÓN",
	["state.ongoing"] = "TIEMPO RESTANTE",
	["state.postround"] = "FIN DE LA RONDA",

	["winteam.drivers"] = "VICTORIA DE LOS DRIVERS",
	["winteam.seekers"] = "VICTORIA DE LOS SEEKERS",
	["winteam.none"] = "FIN DE LA RONDA",

	["winreason.time"] = "LÍMITE DE TIEMPO AGOTADO",
	["winreason.seekersleft"] = "LOS SEEKERS ABANDONARON LA PARTIDA",
	["winreason.driverscaught"] = "TODOS LOS DRIVERS FUERON ATRAPADOS",
	["winreason.driversleft"] = "LOS DRIVERS ABANDONARON LA PARTIDA",
	["winreason.none"] = "Ronda reiniciada por el administrador",

	["hud.headstartrelease"] = "SERÁS LIBERADO EN",
	["hud.recover.hold"] = "Mantén %s para desatascarte",
	["hud.recover.press"] = "Presiona %s para desatascarte",
	["hud.respawn"] = "Presiona %s para reaparece",
	["hud.ping"] = "Presiona %s para señalar al jugador contrario más cercano",
	["hud.kmh"] = "km/h",

	["alert.lastdriver"] = "ÚLTIMO DRIVER RESTANTE",

	["scoreboard.respawn"] = "Reaparición",
	["scoreboard.respawn.unavailable"] = "Disponible solo para Seekers durante la ronda",

	["console.langnotfound"] = "No se puede encontrar el archivo de idioma para '%s'. Idioma '%s' conservado.",
	["console.langloaded"] = "Idioma '%s' cargado correctamente.",
}