-- HL Rally - cl_init.lua
-- Client-side initialization

include("shared.lua")

GM.Name    = "HL Rally"
GM.Author  = "Port by AI - Original by HL Rally Team"

-- Include client files
include("cl_hud.lua")
include("cl_carselect.lua")
include("cl_debug.lua")
include("cl_categories.lua")

------------------------------------------------------------
-- NET RECEIVERS (client-side)
------------------------------------------------------------

-- Race state changed
net.Receive(NET_RACE_STATE, function()
    local newState  = net.ReadInt(8)
    local startTime = net.ReadFloat()

    HLR_CLIENT_RACE_STATE = newState
    HLR_CLIENT_RACE_START = startTime

    HLR_Info("Race state -> %d", newState)
    hook.Run("hlr_RaceStateChanged", newState)

    if newState == RACE_STATE_ACTIVE then
        surface.PlaySound("buttons/blip1.wav")
        HLR_HUD_ShowMessage("GO!", Color(50, 255, 50), 2)
        gui.EnableScreenClicker(false)  -- ensure cursor is off when race begins
    elseif newState == RACE_STATE_STARTING then
        HLR_HUD_ShowMessage("Race starting!", Color(255, 220, 50), 2)
        -- Close vehicle select if open
        if IsValid(carSelectFrame) then carSelectFrame:Close() end
        gui.EnableScreenClicker(false)
    elseif newState == RACE_STATE_WAITING then
        HLR_HUD_ShowMessage("Waiting for players...", Color(200,200,200), 3)
    elseif newState == RACE_STATE_PODIUM then
        HLR_HUD_ShowMessage("Race Finished!", Color(255, 200, 50), 5)
        surface.PlaySound("ambient/levels/citadel/portal_beam_shoot1.wav")
    end
end)

-- Countdown update
net.Receive(NET_COUNTDOWN, function()
    local count = net.ReadInt(8)
    if count > 0 then
        HLR_HUD_ShowMessage(tostring(count), Color(255, 255, 50), 1)
        surface.PlaySound("buttons/button17.wav")
    else
        HLR_HUD_ShowMessage("GO!", Color(50, 255, 50), 2)
        surface.PlaySound("buttons/blip2.wav")
    end
    HLR_Info("Countdown: %d", count)
end)

-- Lap update
net.Receive(NET_LAP_UPDATE, function()
    local lapNum   = net.ReadInt(8)
    local lapTime  = net.ReadFloat()
    local bestLap  = net.ReadFloat()
    local isBest   = net.ReadBool()

    HLR_Info("Lap %d completed in %s (best: %s)", lapNum, HLR_FormatTime(lapTime), HLR_FormatTime(bestLap))

    local msg = string.format("Lap %d: %s", lapNum, HLR_FormatTime(lapTime))
    if isBest then
        msg = msg .. " ★ BEST LAP!"
        HLR_HUD_ShowMessage(msg, Color(255, 215, 0), 4)
        surface.PlaySound("vo/npc/male01/wow01.wav")
    else
        HLR_HUD_ShowMessage(msg, Color(200, 255, 200), 3)
    end
    -- Store for HUD
    HLR_CLIENT_LAST_LAPTIME = lapTime
    HLR_CLIENT_BEST_LAP     = bestLap
end)

-- Checkpoint passed
net.Receive(NET_CHECKPOINT_PASS, function()
    local cpIndex = net.ReadInt(16)
    local lapNum  = net.ReadInt(8)
    surface.PlaySound("buttons/blip1.wav")
    HLR_Info("Checkpoint %d passed (lap %d)", cpIndex+1, lapNum+1)
end)

-- Race finish for a player
net.Receive(NET_RACE_FINISH, function()
    local ply      = net.ReadEntity()
    local position = net.ReadInt(8)
    local time     = net.ReadFloat()

    if ply == LocalPlayer() then
        local posStr = ({"1st","2nd","3rd"})[position] or (position.."th")
        HLR_HUD_ShowMessage(
            string.format("FINISHED! %s - %s", posStr, HLR_FormatTime(time)),
            Color(255, 215, 0), 8
        )
        surface.PlaySound("ambient/levels/labs/electric_explosion1.wav")
    else
        local name = IsValid(ply) and ply:Nick() or "Someone"
        local posStr = ({"1st","2nd","3rd"})[position] or (position.."th")
        HLR_HUD_ShowMessage(
            string.format("%s finished %s!", name, posStr),
            Color(200, 200, 255), 3
        )
    end
end)

-- Race position update
net.Receive(NET_PLAYER_POS, function()
    local ply = net.ReadEntity()
    local pos = net.ReadInt(8)
    if ply == LocalPlayer() then
        HLR_CLIENT_RACE_POS = pos
    end
end)

-- Debug messages from server
net.Receive(NET_DEBUG_MSG, function()
    local msg = net.ReadString()
    local ply = net.ReadEntity()
    if ply == LocalPlayer() then
        HLR_HUD_ShowMessage(msg, Color(255, 80, 80), 3)
        surface.PlaySound("buttons/button10.wav")
    end
end)

-- DNF grace countdown
net.Receive(NET_DNF, function()
    local active  = net.ReadBool()
    local seconds = net.ReadFloat()
    local reason  = net.ReadString()
    HLR_CLIENT_DNF_ACTIVE  = active
    HLR_CLIENT_DNF_SECONDS = seconds
    HLR_CLIENT_DNF_REASON  = reason
    if active then
        HLR_HUD_ShowMessage(
            string.format("⚠ %s — DNF in %ds", reason, math.ceil(seconds)),
            Color(255, 80, 0), 2.5)
        surface.PlaySound("buttons/button10.wav")
    end
end)

-- Spectator mode
net.Receive(NET_SPECTATE, function()
    local entering = net.ReadBool()
    local reason   = net.ReadString()
    HLR_CLIENT_SPECTATOR = entering
    if entering then
        HLR_HUD_ShowMessage("DNF — " .. reason .. "\nYou are now spectating", Color(200, 80, 80), 6)
        surface.PlaySound("buttons/button8.wav")
    end
end)

------------------------------------------------------------
-- GLOBAL CLIENT STATE
------------------------------------------------------------
HLR_CLIENT_RACE_STATE = RACE_STATE_WAITING
HLR_CLIENT_RACE_START = 0
HLR_CLIENT_LAST_LAPTIME = 0
HLR_CLIENT_BEST_LAP   = 0
HLR_CLIENT_RACE_POS   = 0
HLR_CLIENT_DNF_ACTIVE  = false
HLR_CLIENT_DNF_SECONDS = 0
HLR_CLIENT_DNF_REASON  = ""
HLR_CLIENT_SPECTATOR   = false

------------------------------------------------------------
-- SIMFPHYS TWEAKS
-- Disable cruise control on KEY_R (conflicts with HLR respawn).
-- Disable autostart so the engine doesn't cut off when switching seats in lobby.
------------------------------------------------------------
hook.Add("InitPostEntity", "hlr_simfphys_tweaks", function()
    -- Set cruise control key to 0 (none) so R is free for HLR respawn
    RunConsoleCommand("cl_simfphys_cruisecontrol", "0")
    -- Keep engine running when player exits seat (needed for lobby seat-switching)
    local prevAutostart = GetConVar("cl_simfphys_autostart") and GetConVar("cl_simfphys_autostart"):GetInt() or "cvar_missing"
    RunConsoleCommand("cl_simfphys_autostart", "0")
    HLR_Info("[ENGINE-DBG] InitPostEntity: cl_simfphys_autostart %s → 0 (HLR forced, reason: lobby seat-switching)",
        tostring(prevAutostart))
end)

-- Log every engine state change on client side
hook.Add("simfphysOnEngine", "hlr_engine_debug", function(veh, isStarting)
    if not IsValid(veh) then return end
    local owner = IsValid(veh.EntityOwner) and veh.EntityOwner:Nick() or "?"
    local lp = LocalPlayer()
    local isMyVeh = IsValid(lp) and (veh.EntityOwner == lp or veh:GetDriver() == lp)
    if not isMyVeh then return end
    HLR_Info("[ENGINE-DBG] t=%.2f | %s | veh=%s | isStarting=%s | RaceState=%d | autostart=%s",
        CurTime(), owner, tostring(veh), tostring(isStarting),
        HLR_CLIENT_RACE_STATE or -1,
        tostring(GetConVar("cl_simfphys_autostart") and GetConVar("cl_simfphys_autostart"):GetInt()))
    -- Print stack-like context via debug.traceback (2 levels is enough)
    local trace = debug.traceback("", 2)
    local shortTrace = string.match(trace, "stack traceback:\n(.-)%s*$") or trace
    -- Only first 2 lines to keep output short
    local lines = string.Explode("\n", shortTrace)
    HLR_Info("[ENGINE-DBG]   caller: %s", lines[1] or "?")
    HLR_Info("[ENGINE-DBG]   caller: %s", lines[2] or "?")
end)

-- Log vehicle angle when LocalPlayer enters a simfphys vehicle (to diagnose 90° rotation bug)
hook.Add("VehicleChanged", "hlr_vehicleangle_debug", function(ply, old, new)
    if ply ~= LocalPlayer() then return end
    if not IsValid(new) then return end
    -- Small delay so the vehicle has fully initialized its angles
    timer.Simple(0.2, function()
        if not IsValid(new) or not IsValid(ply) then return end
        local vang = new:GetAngles()
        local eang = ply:EyeAngles()
        local key  = new.VehicleName or "?"
        HLR_Info("[ROT-DBG] t=%.2f | VehicleChanged | key='%s' | veh:GetAngles()=P%.1f Y%.1f R%.1f | EyeAngles Y=%.1f",
            CurTime(), key, vang.p, vang.y, vang.r, eang.y)
    end)
    timer.Simple(1.0, function()
        if not IsValid(new) or not IsValid(ply) then return end
        local vang = new:GetAngles()
        local eang = ply:EyeAngles()
        HLR_Info("[ROT-DBG] t=%.2f | 1s after entry | veh:GetAngles()=P%.1f Y%.1f R%.1f | EyeAngles Y=%.1f",
            CurTime(), vang.p, vang.y, vang.r, eang.y)
    end)
end)

------------------------------------------------------------
-- GAMEMODE HOOKS (client)
------------------------------------------------------------
function GM:Think()
    -- Local display update happens in cl_hud.lua HUDPaint
end
