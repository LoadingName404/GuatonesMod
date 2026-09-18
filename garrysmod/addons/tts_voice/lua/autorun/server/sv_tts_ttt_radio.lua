-- ============================================================
--  TTS Chat (Piper) - Adaptador especifico de TTT: radio rapida
--  Los comandos rapidos de radio (tecla de radio: Si/No/Ayuda/Sospecho/
--  Es un traidor/etc.) aparecen en el chat via GM:TTTPlayerRadioCommand +
--  net "TTT_RadioMsg", NO via PlayerSay -> sv_tts.lua nunca los ve, asi
--  que no generaban audio. Este archivo los intercepta puntualmente y los
--  manda al mismo pipeline de TTS (TTS_Voice.Speak, definido en sv_tts.lua).
--
--  Especifico de terrortown: sale inmediatamente en cualquier otro
--  gamemode, para no interferir (mismo patron que
--  scripts/lua/guatonesmod/gamemode_scripts/terrortown/afk_killer.lua).
-- ============================================================

if engine.ActiveGamemode() ~= "terrortown" then return end

-- Texto propio en espanol para cada radio command (msg_name -> plantilla,
-- "%s" donde va el objetivo). No reusamos el sistema LANG de TTT: las
-- traducciones (LANG.Strings) viven solo en cl_lang.lua, que se manda con
-- AddCSLuaFile pero nunca se "include()" en el server -- no existen del
-- lado server. Por eso armamos el texto nosotros mismos.
local RADIO_PHRASES = {
    quick_yes     = { text = "Si.",              format = false },
    quick_no      = { text = "No.",               format = false },
    quick_help    = { text = "Necesito ayuda!",   format = false },
    quick_check   = { text = "Voy a revisar.",    format = false },
    quick_imwith  = { text = "Estoy con %s.",     format = true },
    quick_see     = { text = "Veo a %s.",         format = true },
    quick_suspect = { text = "Sospecho de %s.",   format = true },
    quick_traitor = { text = "%s es un traidor!", format = true },
    quick_inno    = { text = "%s es inocente.",   format = true },
}

-- Cuando no hay una entidad concreta de objetivo, el server (gamemsg.lua)
-- deja el string tal cual llego del cliente (ver RADIO:GetTargetType() en
-- cl_voice.lua): "quick_nobody" (nadie a la vista), "quick_disg" (alguien
-- disfrazado), "quick_corpse" (cadaver sin identificar).
local TARGET_PHRASES = {
    quick_nobody = "nadie",
    quick_disg   = "alguien disfrazado",
    quick_corpse = "un cadaver",
}

local function ResolveTargetName(msg_target)
    if isstring(msg_target) then
        return TARGET_PHRASES[msg_target] or "alguien"
    end

    if IsValid(msg_target) then
        if msg_target:IsPlayer() then
            return msg_target:Nick()
        elseif msg_target:GetClass() == "prop_ragdoll" then
            return CORPSE.GetPlayerNick(msg_target, "un cadaver")
        end
    end

    return "alguien"
end

-- Debounce propio: no depende del anti-spam interno de TTT
-- (ply.LastRadioCommand, chequeado en GM:TTTPlayerRadioCommand) porque
-- hook.Call ejecuta los hooks agregados con hook.Add ANTES que la funcion
-- del gamemode -- si nos colgamos del mismo campo, todavia no fue
-- actualizado por TTT cuando llegamos aca. Este debounce es independiente,
-- solo para no saturar a Piper si alguien mantiene apretada la tecla.
local RADIO_TTS_COOLDOWN = 0.5

hook.Add("TTTPlayerRadioCommand", "TTS_TTTRadioHook", function(ply, msg_name, msg_target)
    if not IsValid(ply) or ply:IsBot() then return end
    -- defensivo: no asumir el orden de carga alfabetico entre archivos de
    -- autorun/server/ (sv_tts.lua define este namespace antes que este
    -- archivo en la practica, pero no vale la pena depender de eso).
    if not TTS_Voice or not TTS_Voice.Speak then return end

    local phrase = RADIO_PHRASES[msg_name]
    if not phrase then return end

    if ply.TTS_LastRadioCommand and ply.TTS_LastRadioCommand > (CurTime() - RADIO_TTS_COOLDOWN) then
        return
    end
    ply.TTS_LastRadioCommand = CurTime()

    local text = phrase.format and string.format(phrase.text, ResolveTargetName(msg_target)) or phrase.text

    -- Sin teamChat (queda en false): la radio rapida siempre la manda un
    -- jugador vivo (ver el chequeo ply:IsTerror() en gamemsg.lua antes de
    -- llegar a este hook), y TTS_Voice.Speak con teamChat=false + hablante
    -- vivo hace que GM:PlayerCanSeePlayersChat de TTT devuelva true para
    -- cualquier listener -- efectivamente un broadcast a todos, que es
    -- exactamente como se comporta "TTT_RadioMsg" en el juego real
    -- (net.Broadcast sin filtro, ver gamemsg.lua).
    TTS_Voice.Speak(ply, text)

    -- OJO: nunca devolver algo no-nil aca. hook.Call("TTTPlayerRadioCommand", ...)
    -- corta apenas un hook devuelve no-nil y NUNCA llega a llamar a
    -- GM:TTTPlayerRadioCommand (el anti-spam nativo de TTT) -- devolver
    -- true bloquearia el mensaje de radio real para todos los jugadores.
end)
