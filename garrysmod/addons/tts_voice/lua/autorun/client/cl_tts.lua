-- ============================================================
--  TTS Chat (Piper) - Cliente
--  Reproduce en 3D, sobre el jugador que escribio, el audio
--  generado por Piper. Si llega un mensaje nuevo mientras el
--  anterior de ese jugador sigue sonando (o se esta descargando),
--  el mas reciente siempre gana (numero de secuencia).
-- ============================================================

local activeChannels = {} -- [ply] = IGModAudioChannel
local latestSeq = {}      -- [ply] = numero de secuencia mas reciente pedido

-- cl_tts_debug 1 en consola del cliente: loguea recepcion de red, tiempo de
-- descarga/decode del audio y reproduccion. Util para diagnosticar mensajes
-- largos que "no suenan" (descartados por obsoletos, o fallo de descarga).
local DEBUG_CVAR = CreateConVar("cl_tts_debug", "0", FCVAR_ARCHIVE,
    "Loguea el flujo completo del TTS (recepcion de red, descarga del audio, reproduccion) en la consola del cliente.")

local function DebugLog(fmt, ...)
    if not DEBUG_CVAR:GetBool() then return end
    print(string.format("[TTS][%s] " .. fmt, os.date("%H:%M:%S"), ...))
end

local function StopCurrent(ply)
    local ch = activeChannels[ply]
    if IsValid(ch) then
        ch:Stop()
    end
    activeChannels[ply] = nil
    hook.Remove("Think", "TTS_Follow_" .. tostring(ply))
end

net.Receive("TTS_Play", function()
    local ply = net.ReadEntity()
    local url = net.ReadString()
    local seq = net.ReadUInt(32)
    -- true = 3D posicional con atenuacion por distancia (voz normal).
    -- false = "global": mismo volumen para todos los que lo recibieron, sin
    -- posicion ni distancia (p.ej. chat de muertos/espectadores). El SERVER
    -- ya decidio quien recibe este mensaje (GM:PlayerCanHearPlayersVoice);
    -- esto solo dice COMO reproducirlo.
    local spatial = net.ReadBool()

    if not IsValid(ply) then
        DebugLog("RX seq=%d: entidad de jugador invalida, descartado", seq)
        return
    end

    DebugLog("RX seq=%d de %s -> %s (espacial=%s, anterior en curso: %s)",
        seq, ply:Nick(), url, tostring(spatial), IsValid(activeChannels[ply]) and "si" or "no")

    latestSeq[ply] = seq

    -- corta lo que este sonando de este jugador para dar paso al nuevo
    StopCurrent(ply)

    local downloadStart = SysTime()

    sound.PlayURL(url, spatial and "3d noblock" or "noblock", function(channel, errID, errName)
        local elapsed = SysTime() - downloadStart

        if not IsValid(ply) then
            DebugLog("seq=%d: descarga OK en %.2fs pero el jugador ya no es valido, se descarta", seq, elapsed)
            if IsValid(channel) then channel:Stop() end
            return
        end

        if not IsValid(channel) then
            print("[TTS] Error reproduciendo audio de " .. ply:Nick() .. ": " .. tostring(errName) .. " (" .. tostring(errID) .. ")")
            DebugLog("%s seq=%d: FALLO descarga/decode tras %.2fs: %s (%s) url=%s", ply:Nick(), seq, elapsed, tostring(errName), tostring(errID), url)
            return
        end

        -- si mientras se descargaba este audio llego uno mas nuevo del mismo
        -- jugador, este ya quedo obsoleto: se descarta sin reproducir.
        if latestSeq[ply] ~= seq then
            DebugLog("%s seq=%d: descartado por obsoleto tras %.2fs (seq actual=%d)", ply:Nick(), seq, elapsed, latestSeq[ply])
            channel:Stop()
            return
        end

        DebugLog("%s seq=%d: reproduciendo (espacial=%s, descarga+decode tardo %.2fs, duracion=%.2fs)",
            ply:Nick(), seq, tostring(spatial), elapsed, channel:GetLength())

        activeChannels[ply] = channel
        if spatial then
            channel:Set3DFadeDistance(150, 1200)
            channel:SetPos(ply:GetShootPos())
        end
        channel:Play()

        -- margen de gracia: justo despues de Play(), el canal puede tardar un
        -- frame en reflejar GMOD_CHANNEL_PLAYING (el motor de audio todavia no
        -- lo arranco). Sin este margen, el primer Think lo ve como "no esta
        -- sonando" y lo mata con Stop() antes de que llegue a empezar -> el
        -- jugador nunca escucha nada aunque la descarga haya sido exitosa.
        local playStartedAt = SysTime()
        local PLAY_GRACE = 0.35

        hook.Add("Think", "TTS_Follow_" .. tostring(ply), function()
            if not IsValid(channel) then
                hook.Remove("Think", "TTS_Follow_" .. tostring(ply))
                if activeChannels[ply] == channel then
                    activeChannels[ply] = nil
                end
                return
            end

            local state = channel:GetState()
            if state ~= GMOD_CHANNEL_PLAYING then
                if SysTime() - playStartedAt < PLAY_GRACE then
                    DebugLog("%s seq=%d: estado=%d aun no PLAYING, dentro del margen de gracia (%.2fs), esperando",
                        ply:Nick(), seq, state, SysTime() - playStartedAt)
                    if spatial and IsValid(ply) then channel:SetPos(ply:GetShootPos()) end
                    return
                end

                channel:Stop()
                hook.Remove("Think", "TTS_Follow_" .. tostring(ply))
                if activeChannels[ply] == channel then
                    activeChannels[ply] = nil
                    DebugLog("%s seq=%d: termino de reproducirse (estado final=%d, %.2fs tras Play)",
                        IsValid(ply) and ply:Nick() or "?", seq, state, SysTime() - playStartedAt)
                end
                return
            end
            if spatial and IsValid(ply) then
                channel:SetPos(ply:GetShootPos())
            end
        end)
    end)
end)