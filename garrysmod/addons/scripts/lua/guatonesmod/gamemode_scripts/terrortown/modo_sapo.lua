-- =========================
-- CONFIG
-- =========================
local MAX_JUGADORES = 3
local TIEMPO_REQUERIDO = 60 -- segundos

-- =========================
-- ESTADO
-- =========================
local tiempoInicio = nil
local modoSapoActivo = false

-- =========================
local function EsTTT()
    return engine.ActiveGamemode() == "terrortown"
end

local function ContarVivos()
    local count = 0
    for _, ply in ipairs(player.GetAll()) do
        if IsValid(ply) and ply:IsTerror() and ply:Alive() then
            count = count + 1
        end
    end
    return count
end

-- =========================
local function ActivarModoSapo()
    if modoSapoActivo then return end

    modoSapoActivo = true
    PrintMessage(HUD_PRINTTALK, "[MODO SAPO] Activado.")
    RunConsoleCommand("ulx", "csay", "¡MODO SAPO ACTIVADO!")
end

local function DesactivarModoSapo()
    modoSapoActivo = false
    tiempoInicio = nil
end

-- =========================
-- CONTROL DE RONDA
-- =========================
hook.Add("Think", "TTT_ModoSapo_Check", function()
    if not EsTTT() then return end
    if GetRoundState() ~= ROUND_ACTIVE then return end

    local vivos = ContarVivos()

    if vivos <= MAX_JUGADORES then
        if not tiempoInicio then
            tiempoInicio = CurTime()
        elseif CurTime() - tiempoInicio >= TIEMPO_REQUERIDO then
            ActivarModoSapo()
        end
    else
        tiempoInicio = nil
    end
end)

hook.Add("TTTEndRound", "TTT_ModoSapo_End", DesactivarModoSapo)
hook.Add("TTTBeginRound", "TTT_ModoSapo_Begin", DesactivarModoSapo)

hook.Add("ShutDown", "TTT_ModoSapo_Shutdown", function()
    hook.Remove("Think", "TTT_ModoSapo_Check")
    hook.Remove("PlayerCanHearPlayersVoice", "TTT_ModoSapo_Voice")
    hook.Remove("PlayerCanSeePlayersChat", "TTT_ModoSapo_Chat")
end)

-- =========================
-- VOICE OVERRIDE (CLAVE)
-- =========================
hook.Add("PlayerCanHearPlayersVoice", "TTT_ModoSapo_Voice", function(listener, talker)
    if not modoSapoActivo then return end
    if not EsTTT() then return end
    if GetRoundState() ~= ROUND_ACTIVE then return end

    -- muerto/spec hablando a un vivo: global (no espacial, los muertos no tienen posición real)
    if talker:IsSpec() and listener:IsTerror() and listener:Alive() then
        return true, false
    end
end)

-- =========================
-- CHAT OVERRIDE
-- =========================
hook.Add("PlayerCanSeePlayersChat", "TTT_ModoSapo_Chat", function(text, teamOnly, listener, speaker)
    if not modoSapoActivo then return end
    if not EsTTT() then return end
    if GetRoundState() ~= ROUND_ACTIVE then return end
    if not teamOnly then return end -- ya es global, no intervenir

    -- muerto/spec escribiendo: los vivos pueden ver el mensaje
    if IsValid(speaker) and speaker:IsSpec() and IsValid(listener) and listener:IsTerror() and listener:Alive() then
        return true
    end
end)
