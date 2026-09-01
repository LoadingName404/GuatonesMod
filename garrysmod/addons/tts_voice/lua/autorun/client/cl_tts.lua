-- ============================================================
--  TTS Chat (Piper) - Cliente
--  Reproduce en 3D, sobre el jugador que escribio, el audio
--  generado por Piper. Si llega un mensaje nuevo mientras el
--  anterior de ese jugador sigue sonando (o se esta descargando),
--  el mas reciente siempre gana (numero de secuencia).
-- ============================================================

local activeChannels = {} -- [ply] = IGModAudioChannel
local latestSeq = {}      -- [ply] = numero de secuencia mas reciente pedido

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

    if not IsValid(ply) then return end

    latestSeq[ply] = seq

    -- corta lo que este sonando de este jugador para dar paso al nuevo
    StopCurrent(ply)

    sound.PlayURL(url, "3d noblock", function(channel, errID, errName)
        if not IsValid(ply) then
            if IsValid(channel) then channel:Stop() end
            return
        end

        if not IsValid(channel) then
            print("[TTS] Error reproduciendo audio de " .. ply:Nick() .. ": " .. tostring(errName) .. " (" .. tostring(errID) .. ")")
            return
        end

        -- si mientras se descargaba este audio llego uno mas nuevo del mismo
        -- jugador, este ya quedo obsoleto: se descarta sin reproducir.
        if latestSeq[ply] ~= seq then
            channel:Stop()
            return
        end

        activeChannels[ply] = channel
        channel:Set3DFadeDistance(150, 1200)
        channel:SetPos(ply:GetShootPos())
        channel:Play()

        hook.Add("Think", "TTS_Follow_" .. tostring(ply), function()
            if not IsValid(channel) or channel:GetState() ~= GMOD_CHANNEL_PLAYING then
                if IsValid(channel) then channel:Stop() end
                hook.Remove("Think", "TTS_Follow_" .. tostring(ply))
                if activeChannels[ply] == channel then
                    activeChannels[ply] = nil
                end
                return
            end
            if IsValid(ply) then
                channel:SetPos(ply:GetShootPos())
            end
        end)
    end)
end)