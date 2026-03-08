-- ============================================================
--  mu_ps2_identity  |  sv_mu_ps2_identity.lua
--  Lado SERVIDOR
-- ============================================================

if engine.ActiveGamemode() ~= "murder" then return end

-- ============================================================
--  ConVars
-- ============================================================

local cv_names = CreateConVar("mu_ps2id_realnames", "1", FCVAR_ARCHIVE,
    "1 = nombres de jugadores reales | 0 = nombres bystander clasicos de Murder")
local cv_skins = CreateConVar("mu_ps2id_realskins", "1", FCVAR_ARCHIVE,
    "1 = skin PS2 del jugador donante | 0 = skin HL2 citizen aleatoria de Murder")
local cv_debug = CreateConVar("mu_ps2id_debug",     "1", FCVAR_ARCHIVE,
    "1 = logs de debug | 0 = silencioso")
local cv_delay = CreateConVar("mu_ps2id_delay",     "1.5", FCVAR_ARCHIVE,
    "Segundos de delay para aplicar el modelo (debe ser > 1.0 por el timer interno de PS2)")

-- NWStrings que el cliente lee para bloquear que PS2 pise el modelo asignado
local NW_MODEL = "mu_ps2id_model"
local NW_SKIN  = "mu_ps2id_skin"

-- ============================================================
--  Debug
-- ============================================================

local function dbg(fmt, ...)
    if cv_debug:GetBool() then
        print("[MU_PS2_ID] " .. string.format(fmt, ...))
    end
end

local function dbgP(ply, fmt, ...)
    dbg("[%s] " .. fmt, ply:Nick(), ...)
end

-- ============================================================
--  Helpers PS2
-- ============================================================

local function GetPS2Model(ply)
    if not IsValid(ply)          then return nil, "jugador invalido" end
    if not Pointshop2            then return nil, "Pointshop2 no cargado" end
    if not ply.PS2_GetItemInSlot then return nil, "PS2_GetItemInSlot no existe" end
    local item = ply:PS2_GetItemInSlot("Model")
    if not item                  then return nil, "sin item en slot Model" end
    if not item.playerModel or item.playerModel == "" then
                                      return nil, "playerModel vacio" end
    return item.playerModel, "ok"
end

local function GetPS2Skin(ply)
    if not IsValid(ply) or not Pointshop2 or not ply.PS2_GetItemInSlot then return 0 end
    local item = ply:PS2_GetItemInSlot("Model")
    return (item and item.skin) or 0
end

-- ============================================================
--  Limpiar asignaciones al terminar ronda
-- ============================================================

local function ClearAssignments()
    for _, ply in ipairs(player.GetAll()) do
        if IsValid(ply) then
            ply:SetNWString(NW_MODEL, "")
            ply:SetNWInt(NW_SKIN, 0)
        end
    end
    dbg("Asignaciones limpiadas (fin de ronda)")
end

hook.Add("OnEndRound",       "MU_PS2_ID_Clear",       ClearAssignments)
hook.Add("OnEndRoundResult", "MU_PS2_ID_ClearResult", ClearAssignments)

-- ============================================================
--  Hook principal: OnStartRound
-- ============================================================

hook.Add("OnStartRound", "MU_PS2_IdentitySwap", function()

    dbg("=== OnStartRound ===")

    local allPlayers    = player.GetAll()
    local murderPlayers = {}
    for _, p in ipairs(allPlayers) do
        if p:Team() == 2 and p:Alive() then
            table.insert(murderPlayers, p)
        end
    end

    dbg("Total=%d | En ronda=%d", #allPlayers, #murderPlayers)
    if #murderPlayers == 0 then return end

    -- ── Capturar modelos citizen que Murder ya asignó ──────────────────────
    -- Murder llama PlayerSetModel antes de OnStartRound, asi que ply:GetModel()
    -- ya tiene el citizen asignado. PS2 aun no lo pisó (su timer es de 1s).
    -- Guardamos esto como fallback para donantes sin PS2.
    local citizenModels = {}
    for _, ply in ipairs(murderPlayers) do
        citizenModels[ply] = ply:GetModel()
        dbgP(ply, "CITIZEN_CAPTURADO | modelo=%s", ply:GetModel())
    end

    -- ── Pre-calcular asignaciones ──────────────────────────────────────────
    local assignments = {}
    for _, ply in ipairs(murderPlayers) do
        local donor       = allPlayers[math.random(#allPlayers)]
        local ps2Model, modelMsg = GetPS2Model(donor)
        local ps2Skin     = GetPS2Skin(donor)

        -- Nombre
        if cv_names:GetBool() then
            ply:SetBystanderName(donor:Nick())
            dbgP(ply, "NOMBRE => '%s'", donor:Nick())
        end

        if cv_skins:GetBool() then
            if ps2Model then
                -- Donante tiene PS2: usamos su modelo
                assignments[ply] = {
                    model  = ps2Model,
                    skin   = ps2Skin,
                    donor  = donor,
                    source = "PS2",
                }
                dbgP(ply, "ASIGNACION | donante=%s | fuente=PS2 | modelo=%s | skin=%d",
                    donor:Nick(), ps2Model, ps2Skin)
            else
                -- Donante sin PS2: usamos el citizen que Murder asignó al jugador
                -- (el jugador recibe la skin "default" que Murder le tocó, no la suya)
                local fallback = citizenModels[ply] or "models/player/group01/male_01.mdl"
                assignments[ply] = {
                    model  = fallback,
                    skin   = 0,
                    donor  = donor,
                    source = "CITIZEN_FALLBACK",
                }
                dbgP(ply, "ASIGNACION | donante=%s | fuente=CITIZEN_FALLBACK (donante sin PS2: %s) | modelo=%s",
                    donor:Nick(), modelMsg, fallback)
            end
        end
    end

    -- ── Aplicar modelos con delay (PS2 tiene timer.Simple(1) interno) ──────
    local delay = math.max(0.1, cv_delay:GetFloat())
    dbg("Aplicando modelos en %.2fs...", delay)

    timer.Simple(delay, function()
        dbg("=== Timer %.2fs disparado ===", delay)

        for ply, data in pairs(assignments) do
            if not IsValid(ply) then continue end

            -- Guardar en NWString ANTES de SetModel
            -- El cliente lee esto para bloquear que PS2 lo vuelva a pisar
            ply:SetNWString(NW_MODEL, data.model)
            ply:SetNWInt(NW_SKIN, data.skin)

            local antes = ply:GetModel()
            util.PrecacheModel(data.model)
            ply:SetModel(data.model)
            ply:SetSkin(data.skin)
            local despues = ply:GetModel()

            dbgP(ply, "MODELO APLICADO | donante=%s | fuente=%s | modelo=%s | skin=%d | antes=%s | despues=%s | COINCIDE=%s",
                data.donor:Nick(), data.source, data.model, data.skin,
                antes, despues, tostring(despues == data.model))

            -- Verificacion 1s despues
            local ref      = ply
            local expected = data.model
            timer.Simple(1, function()
                if not IsValid(ref) then return end
                local final = ref:GetModel()
                dbgP(ref, "CHECK 1s | esperado=%s | actual=%s | OK=%s",
                    expected, final, tostring(final == expected))
                if final ~= expected then
                    dbgP(ref, "!! SOBREESCRITO en servidor. Traceback:\n%s",
                        debug.traceback("", 2))
                end
            end)
        end
    end)
end)

-- ============================================================
--  Debug: loguear disparos de PlayerSetModel en servidor
-- ============================================================

hook.Add("PlayerSetModel", "MU_PS2_ID_SVDebug", function(ply)
    if not cv_debug:GetBool() then return end
    if not GAMEMODE or GAMEMODE.RoundStage ~= 1 then return end
    if not IsValid(ply) then return end
    local corto = debug.traceback("", 2):match("([^\n]*\n[^\n]*\n[^\n]*)") or ""
    dbgP(ply, "[SV] PlayerSetModel | modelo=%s\n%s", ply:GetModel(), corto)
end)

-- ============================================================
--  mu_ps2id_status
-- ============================================================

concommand.Add("mu_ps2id_status", function(ply)
    if IsValid(ply) and not ply:IsAdmin() then return end
    local function out(s) if IsValid(ply) then ply:ChatPrint(s) else print(s) end end
    out("=== mu_ps2_identity STATUS ===")
    out("mu_ps2id_realnames = " .. tostring(cv_names:GetBool()))
    out("mu_ps2id_realskins = " .. tostring(cv_skins:GetBool()))
    out("mu_ps2id_debug     = " .. tostring(cv_debug:GetBool()))
    out("mu_ps2id_delay     = " .. cv_delay:GetFloat() .. "s")
    out("Pointshop2 cargado = " .. tostring(Pointshop2 ~= nil))
    out("")
    for _, p in ipairs(player.GetAll()) do
        local model, msg = GetPS2Model(p)
        local assigned   = p:GetNWString(NW_MODEL, "")
        out(string.format("  [%s] ps2=%s (%s) | asignado_activo=%s",
            p:Nick(), tostring(model), msg,
            assigned == "" and "ninguno" or assigned))
    end
end)