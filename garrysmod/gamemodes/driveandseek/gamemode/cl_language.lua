--[[-------------------------------------------------------------------------
-- Language & Translation
-- 
-- If you wish to translate this gamemode to your own language, create a new
-- lua file in 'lua/driveandseek/' titled "lang_[code].lua" where [code] is the
-- language shorthand as defined in the 'gmod_language' console variable.
-- For example: English = "lang_en.lua", French = "lang_fr.lua"
--
-- In this file, put the following code:

	return {
		-- Insert language here
	}

-- At the "Insert language here" point, copy all the variables in the "english_lang" table below
-- and paste them into your file. Remember to put commas after each line.
-- Translate all the lines values accordingly. Do not change the values inside the [square brackets].
-- Once complete, reload your game. If your Garry's Mod language is set to this language,
-- the file should load, and all your translated strings should appear throughout the game.
---------------------------------------------------------------------------]]

local english_lang = {
	["state.waiting"] = "AWAITING PLAYERS",
	["state.headstart"] = "HEADSTART",
	["state.ongoing"] = "TIME LEFT",
	["state.postround"] = "ROUND OVER",

	["winteam.drivers"] = "DRIVERS WIN",
	["winteam.seekers"] = "SEEKERS WIN",
	["winteam.none"] = "ROUND OVER",

	["winreason.time"] = "TIME LIMIT RAN OUT",
	["winreason.seekersleft"] = "SEEKERS ABANDONED THE MATCH",
	["winreason.driverscaught"] = "ALL DRIVERS WERE CAUGHT",
	["winreason.driversleft"] = "DRIVERS ABANDONED THE MATCH",
	["winreason.none"] = "Round restarted by administrative power",

	["hud.headstartrelease"] = "YOU WILL BE RELEASED IN",
	["hud.recover.hold"] = "Hold %s to Recover",
	["hud.recover.press"] = "Press %s to Recover",
	["hud.respawn"] = "Press %s to Respawn",
	["hud.ping"] = "Press %s to Ping nearest opposing player",
	["hud.kmh"] = "km/h",

	["alert.lastdriver"] = "LAST DRIVER STANDING",

	["scoreboard.respawn"] = "Respawn",
	["scoreboard.respawn.unavailable"] = "Only available to Seekers during round",

	["console.langnotfound"] = "Could not find language file for language '%s'. Kept language '%s.'",
	["console.langloaded"] = "Successfully loaded language '%s'.",
}

local spanish_lang = {
    ["state.waiting"] = "ESPERANDO JUGADORES",
    ["state.headstart"] = "VENTAJA INICIAL",
    ["state.ongoing"] = "TIEMPO RESTANTE",
    ["state.postround"] = "RONDA TERMINADA",

    ["winteam.drivers"] = "GANAN LOS ESCAPISTAS",
    ["winteam.seekers"] = "GANAN LOS PATRULLEROS",
    ["winteam.none"] = "RONDA TERMINADA",

    ["winreason.time"] = "TIEMPO FUERA",
    ["winreason.seekersleft"] = "LOS PATRULLEROS ABANDONARON LA PARTIDA",
    ["winreason.driverscaught"] = "LOS ESCAPISTAS FUERON ATRAPADOS",
    ["winreason.driversleft"] = "TODOS LOS ESCAPISTAS ABANDONARON LA PARTIDA",
    ["winreason.none"] = "Ronda reiniciada por un Administrador",

    ["hud.headstartrelease"] = "SERÁS LIBERADO EN",
    ["hud.recover.hold"] = "Mantén %s para voltearte",
    ["hud.recover.press"] = "Presiona %s para voltearte",
    ["hud.respawn"] = "Presiona %s para reaparecer",
    ["hud.ping"] = "Presiona %s para señalizar al oponente",
    ["hud.kmh"] = "km/h",

    ["alert.lastdriver"] = "QUEDA UN SOLO JUGADOR",

    ["scoreboard.respawn"] = "REAPARECER",
    ["scoreboard.respawn.unavailable"] = "Disponible exclusivamente para Patrulleros",

    ["console.langnotfound"] = "No se pudo encontrar un archivo para '%s'. Se mantendrá en '%s'.",
    ["console.langloaded"] = "'%s' cargado correctamente.",
}


--[[-------------------------------------------------------------------------
-- Internal language management
---------------------------------------------------------------------------]]
GM.Language = "en"
local cached_lang = english_lang

function GM:LoadLanguage(lan)
	local old_lan = self.Language
	if old_lan == lan and cached_lang then return true end

	-- 🔥 Normalizar idioma (es-es → es)
	local short = string.Split(lan, "-")[1]

	if short == "en" then
	    cached_lang = english_lang

	elseif short == "es" then
	    cached_lang = spanish_lang
	    lan = "es"

	else
		if not file.Exists("lua/driveandseek/lang_"..lan..".lua", "GAME") then
			print("[// DR5VE & SEEK //] "..string.format(cached_lang["console.langnotfound"], lan, old_lan))
			return false
		end
		--cached_lang = include("driveandseek/lang_"..lan..".lua") -- This way really just limits the use case to Server-side only control over what translations the client can use

		-- Construct the language by reading through the local file
		-- I know it is a .lua file, but it is read as plaintext, as this is the only way clients can load their own files
		-- (And for good reason, clientside actual lua could easily accomplish cheating and other bad behaviors)
		local lang = {}
		local str = file.Read("driveandseek/lang_"..lan..".lua", "LUA")
		for key, val in string.gmatch(str, "%[%s*\"([^\"%]]+)\"%s*%]%s*=%s*\"([^\"]+)\"") do -- This pattern essentially matches ["some text here"] = "some other text here"
			lang[key] = val
		end

		-- Fallback on strings that are not part of the translation
		for k,v in pairs(english_lang) do
			if not lang[k] then lang[k] = v end
		end

		cached_lang = lang
	end

	self.Language = lan
	hook.Run("drs_LanguageChanged", old_lan, lan)
	return true
end

function GM:GetCachedLang()
	return cached_lang
end

function GM:GetLanguageString(key)
	return cached_lang[key]
end

function GM:GetLanguageStrings(keys)
	local tbl = {}
	for k,v in pairs(keys) do
		tbl[v] = cached_lang[v]
	end
	return tbl
end

-- Keybind utility
local keybinds = {
	[IN_ATTACK] = "+attack",
	[IN_JUMP] = "+jump",
	[IN_DUCK] = "+duck",
	[IN_USE] = "+use",	
	[IN_ATTACK2] = "+attack2",
	[IN_RELOAD] = "+reload",
	[IN_WALK] = "+walk",
}
function GM:TranslateKeyBind(key)
	return "["..string.upper(input.LookupBinding(keybinds[key]) or "UNBOUND").."]"
end

--[[-------------------------------------------------------------------------
-- Updating the language via the game's settings
---------------------------------------------------------------------------]]
local convar = GetConVar("gmod_language")

local chosenlang = convar:GetString()
if chosenlang ~= "en" and not GM:LoadLanguage(chosenlang) then
	print("[// DR5VE & SEEK //] No language file found for client language '"..chosenlang.."'. Falling back to English.")
end

cvars.AddChangeCallback("gmod_language", function(cvar, old, new)
	if old ~= new then
		if GAMEMODE:LoadLanguage(new) then
			print("[// DR5VE & SEEK //] ".. string.format(cached_lang["console.langloaded"], new))
		end
	end
end, "drs_LanguageChanged")