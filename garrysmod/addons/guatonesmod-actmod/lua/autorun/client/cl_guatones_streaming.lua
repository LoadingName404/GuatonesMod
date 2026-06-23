-- GuatonesStreaming: streams ActMod emote audio via FastDL instead of Workshop downloads.
-- Hooks into ActMod's sound system transparently — no per-song configuration needed.
-- Requires: sound files mirrored at BASE_URL matching their garrysmod/sound/ paths.

local BASE_URL = "https://fastdl.guatonesmod.cl/garrysmod-streaming-content/"

-- Active IGModAudioChannels indexed by "entIdx_slot". Value is "pending" while loading.
local GStreams = {}

local function makeKey(pl, slot)
    return pl:EntIndex() .. "_" .. slot
end

local function stopStream(key)
    local ch = GStreams[key]
    GStreams[key] = nil
    hook.Remove("Think", "GStream_" .. key)
    if ch and ch ~= "pending" and IsValid(ch) then
        ch:Stop()
    end
end

-- Mirrors ActMod's volume calculation from A_aSond
local function calcVol(pl, aLevel)
    if not pl:IsPlayer() then
        return math.Remap(math.Clamp(math.min(aLevel / 1.5, 45), 1, 45), 0, 100, 0, 1) * 0.3
    elseif pl == LocalPlayer() then
        local cap = GetConVarNumber("actmod_cl_soundlevel")
        return math.Remap(math.Clamp(math.min(aLevel, cap), 5, 100), 0, 100, 0, 1) * 0.3
    else
        local cap = math.min(GetConVarNumber("actmod_cl_soundlevelother"), GetConVarNumber("actmod_sv_soundlevel"))
        return math.Remap(math.Clamp(math.min(aLevel, cap), 5, 100), 0, 100, 0, 1) * 0.3
    end
end

-- Mirrors ActMod's play-permission checks from A_aSond
local function shouldPlay(pl, onSnd)
    if pl:IsPlayer() and GetConVarNumber("actmod_sv_enabled_addso") == 0 then return false end
    if not pl:IsPlayer() and GetConVarNumber("actmod_cl_sound") == 0 then return false end
    if pl:IsPlayer() and A_AM.ActMod.OptSFPly
    and A_AM.ActMod.OptSFPly[pl:SteamID64()]
    and A_AM.ActMod.OptSFPly[pl:SteamID64()]["noSound"] then return false end

    if onSnd == "1" or onSnd == "1f" then return true end
    if onSnd == "0" or onSnd == "0f" then
        return pl:IsPlayer() and (pl:A_ActModSound() == true or pl:IsBot()) or not pl:IsPlayer()
    end
    return false
end

local function getSoundSlot(pl, slot)
    if slot == "2" then return pl.AAct_S2
    elseif slot == "3" then return pl.AAct_S3
    else return pl.AAct_S1 end
end

local function setSoundSlot(pl, slot, data)
    local t = data and {["Sond_Lc"] = data} or nil
    if slot == "2" then pl.AAct_S2 = t
    elseif slot == "3" then pl.AAct_S3 = t
    else pl.AAct_S1 = t end
end

-- Intercepts ActMod's local sound playback and replaces it with URL streaming.
-- Returning true from this hook skips CreateSound() in A_aSond entirely.
hook.Add("ActMod_bPlaySound", "GuatonesStreaming", function(pl, SSond, SettoG, aLevel, onSnd, LSo)
    -- Only replace normal 3D sounds; special loop/local modes (LSo > 0) are left to ActMod
    if LSo and LSo ~= "0" and LSo ~= "-1" and LSo ~= "nil" then return end

    local slot = SettoG or "1"
    local key  = makeKey(pl, slot)
    aLevel = aLevel or 100

    -- Stop previous stream for this slot (C_StopSond already ran before this hook)
    stopStream(key)

    if not shouldPlay(pl, onSnd) then return true end

    GStreams[key] = "pending"

    local soundStartTime = CurTime()

    -- Register a dummy tracking entry so LLSond / C_StopSond can manage timing.
    -- _1 = nil is intentional: LLSond safely skips CSoundPatch calls when _1 is nil.
    local GtXt = pl:GetNWString("A_ActMod.TmpDir", "")
    setSoundSlot(pl, slot, {
        ["_1"]           = nil,
        ["Volume"]       = aLevel,
        ["TimeEnd"]      = 0,
        ["TimeDoneRun"]  = CurTime(),
        ["TimeStartRun"] = CurTime(),
        ["onSnd"]        = onSnd,
        ["GtXt"]         = GtXt ~= "" and GtXt or nil,
    })

    -- Ensure channel cleanup when the player entity is removed
    pl:CallOnRemove("GStream_Remove_" .. pl:EntIndex(), function(ent)
        stopStream(makeKey(ent, "1"))
        stopStream(makeKey(ent, "2"))
        stopStream(makeKey(ent, "3"))
    end)

    sound.PlayURL(BASE_URL .. "sound/" .. SSond, "3d noblock", function(channel, errId, errName)
        if not IsValid(channel) then
            if GStreams[key] == "pending" then GStreams[key] = nil end
            return
        end
        -- Discard if slot was replaced or player left while loading
        if not IsValid(pl) or GStreams[key] ~= "pending" then
            channel:Stop(); return
        end

        channel:SetVolume(calcVol(pl, aLevel))
        channel:Set3DFadeDistance(400, 2000)
        channel:SetPos(A_AM.ActMod:GetEntityBoneCenter(pl))

        -- Seek to match the animation that already started playing
        local elapsed = CurTime() - soundStartTime
        local len = channel:GetLength()
        if elapsed > 0 and len > 0 then
            if elapsed < len then
                channel:SetTime(elapsed)
            else
                -- Audio already finished while loading; nothing to play
                channel:Stop()
                if GStreams[key] == "pending" then GStreams[key] = nil end
                return
            end
        end

        channel:Play()
        GStreams[key] = channel

        local playTime   = CurTime()
        local lenSet     = false
        local lastVolUpd = 0

        hook.Add("Think", "GStream_" .. key, function()
            -- Self-destruct if channel was invalidated or slot replaced
            if not IsValid(channel) or GStreams[key] ~= channel then
                hook.Remove("Think", "GStream_" .. key)
                return
            end
            if not IsValid(pl) then
                channel:Stop(); GStreams[key] = nil
                hook.Remove("Think", "GStream_" .. key)
                return
            end
            -- If ActMod cleared the tracking slot (e.g. trRemoveSoinds), stop our channel
            if not getSoundSlot(pl, slot) then
                channel:Stop(); GStreams[key] = nil
                hook.Remove("Think", "GStream_" .. key)
                return
            end

            channel:SetPos(A_AM.ActMod:GetEntityBoneCenter(pl))

            -- Fill TimeEnd as soon as the channel reports its duration
            if not lenSet then
                local len = channel:GetLength()
                if len and len > 0 then
                    lenSet = true
                    local aSlot = getSoundSlot(pl, slot)
                    if aSlot and aSlot["Sond_Lc"] then
                        aSlot["Sond_Lc"]["TimeEnd"] = playTime + len + 0.05
                    end
                end
            end

            -- Sync volume and playback rate every 0.2s (matches LLSond's cadence)
            local now = CurTime()
            if now - lastVolUpd >= 0.2 then
                lastVolUpd = now
                channel:SetVolume(calcVol(pl, aLevel))
                channel:SetPlaybackRate(A_AM.ActMod:GetFinalTimeScale())
            end
        end)
    end)

    return true -- skip original CreateSound in A_aSond
end)

-- Wrap C_StopSond so URL channels are stopped alongside CSoundPatches.
-- Done in InitPostEntity to guarantee ActMod has already defined the function.
hook.Add("InitPostEntity", "GuatonesStreaming_Init", function()
    if not A_AM or not A_AM.ActMod or not A_AM.ActMod.C_StopSond then return end

    local orig = A_AM.ActMod.C_StopSond
    function A_AM.ActMod:C_StopSond(pl, A_aSo, nOStop)
        if pl and IsValid(pl) then
            if A_aSo == "*" then
                stopStream(makeKey(pl, "1"))
                stopStream(makeKey(pl, "2"))
                stopStream(makeKey(pl, "3"))
            else
                stopStream(makeKey(pl, A_aSo or "1"))
            end
        end
        orig(self, pl, A_aSo, nOStop)
    end
end)
