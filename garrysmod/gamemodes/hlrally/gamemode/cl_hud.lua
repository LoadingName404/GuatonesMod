-- HL Rally - cl_hud.lua
-- HUD: laps, checkpoints, race position, messages, lobby panel.
-- NOTE: speedometer/gear are intentionally OMITTED — simfphys provides its own
--       detailed HUD (RPM, gear, speed, fuel) that we must not duplicate.

------------------------------------------------------------
-- MESSAGE SYSTEM
------------------------------------------------------------
local hudMessages = {}

function HLR_HUD_ShowMessage(text, color, duration)
    table.insert(hudMessages, {
        text   = text,
        color  = color or Color(255,255,255),
        expire = CurTime() + (duration or 3),
    })
    if #hudMessages > 5 then table.remove(hudMessages, 1) end
end

------------------------------------------------------------
-- LOBBY STATE (populated by net.Receive in cl_init.lua)
------------------------------------------------------------
HLR_LOBBY_TOTAL  = 0
HLR_LOBBY_LOADED = 0
HLR_LOBBY_READY  = 0

------------------------------------------------------------
-- RACE POSITION
------------------------------------------------------------
local ordinals = {"1ST","2ND","3RD","4TH","5TH","6TH","7TH","8TH"}
local function DrawRacePosition(pos, x, y)
    local posStr = ordinals[pos] or (pos.."TH")
    local col    = (pos == 1) and Color(255,215,0) or Color(255,255,255)
    draw.SimpleText(posStr, "HudHintTextLarge", x, y, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

------------------------------------------------------------
-- LAP / CHECKPOINT INFO (top-left strip)
------------------------------------------------------------
local function DrawRaceStrip(ply, x, y)
    local maxLaps  = GetConVar("hlr_laps") and GetConVar("hlr_laps"):GetInt() or 3
    local curLap   = math.min(ply:HLR_GetLap() + 1, maxLaps)
    local curTime  = ply:HLR_GetCurrentLapTime()
    local bestLap  = ply:HLR_GetBestLap()
    local totalCPs = ply:HLR_GetTotalCheckpoints()
    local curCP    = math.max(ply:HLR_GetCheckpoint() + 1, 0)

    -- Background strip
    draw.RoundedBox(4, x - 6, y - 4, 190, 84, Color(0,0,0,150))

    draw.SimpleText(string.format("LAP  %d / %d", curLap, maxLaps),
        "DermaDefaultBold", x, y, Color(255,255,255,230), TEXT_ALIGN_LEFT)
    y = y + 20
    draw.SimpleText("Time  " .. HLR_FormatTime(curTime),
        "DermaDefault", x, y, Color(200,255,200,220), TEXT_ALIGN_LEFT)
    y = y + 17
    draw.SimpleText("Best  " .. (bestLap > 0 and HLR_FormatTime(bestLap) or "--:--.--"),
        "DermaDefault", x, y,
        bestLap > 0 and Color(255,215,0,220) or Color(160,160,160,180),
        TEXT_ALIGN_LEFT)
    y = y + 17
    draw.SimpleText(string.format("CP   %d / %d", curCP, totalCPs),
        "DermaDefault", x, y, Color(180,200,255,200), TEXT_ALIGN_LEFT)
end

------------------------------------------------------------
-- LOBBY PANEL (shown while RACE_STATE_WAITING)
------------------------------------------------------------
local function DrawLobbyPanel()
    local scrW, scrH = ScrW(), ScrH()
    local W, H = 300, 110
    local x = scrW/2 - W/2
    local y = scrH * 0.72

    draw.RoundedBox(6, x, y, W, H, Color(0, 0, 0, 180))
    draw.RoundedBox(6, x, y, W, 24, Color(20, 100, 30, 220))
    draw.SimpleText("HL RALLY — LOBBY", "DermaDefaultBold",
        scrW/2, y + 12, Color(160,255,160), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

    -- Player counts
    draw.SimpleText(
        string.format("Players: %d   Ready: %d", HLR_LOBBY_TOTAL, HLR_LOBBY_READY),
        "DermaDefault", scrW/2, y + 35, Color(200,220,200), TEXT_ALIGN_CENTER)

    -- Vehicle selection state
    local selectedKey = LocalPlayer():GetNWString("hlr_vehicle_key", "")
    local vehicleText = selectedKey ~= "" and ("Vehicle: " .. selectedKey) or "No vehicle selected!"
    local vehicleCol  = selectedKey ~= "" and Color(120,255,120) or Color(255,120,120)
    draw.SimpleText(vehicleText, "DermaDefault",
        scrW/2, y + 53, vehicleCol, TEXT_ALIGN_CENTER)

    -- Grace timer or hint
    if HLR_LOBBY_GRACE_END and HLR_LOBBY_GRACE_END > CurTime() then
        local secs = math.ceil(HLR_LOBBY_GRACE_END - CurTime())
        draw.SimpleText(
            string.format("Starting in %ds...", secs),
            "DermaDefaultBold", scrW/2, y + 73,
            Color(255, 220, 50), TEXT_ALIGN_CENTER)
        draw.SimpleText("(pick !ready to skip wait)", "DermaDefault",
            scrW/2, y + 90, Color(140,180,140), TEXT_ALIGN_CENTER)
    elseif selectedKey ~= "" then
        draw.SimpleText("You are ready!  Press F3 to change vehicle",
            "DermaDefault", scrW/2, y + 73, Color(140,180,140), TEXT_ALIGN_CENTER)
    else
        draw.SimpleText("Press F3 to pick a vehicle",
            "DermaDefaultBold", scrW/2, y + 73, Color(255,200,50), TEXT_ALIGN_CENTER)
        draw.SimpleText("Selecting a vehicle marks you as ready",
            "DermaDefault", scrW/2, y + 90, Color(140,180,140), TEXT_ALIGN_CENTER)
    end
end

------------------------------------------------------------
-- DEBUG OVERLAY
------------------------------------------------------------
local function DrawDebugOverlay(ply)
    if HLR_DEBUG_LEVEL < 1 then return end

    local lines = {
        "[HLRally DEBUG]",
        string.format("State      : %d", HLR_CLIENT_RACE_STATE or 0),
        string.format("Lap        : %d", ply:HLR_GetLap()),
        string.format("Checkpoint : %d", ply:HLR_GetCheckpoint()),
        string.format("Race Pos   : %d", ply:HLR_GetRacePos()),
        string.format("Vehicle    : %s", ply:GetNWString("hlr_vehicle_key","none")),
        string.format("Best Lap   : %s", HLR_FormatTime(ply:HLR_GetBestLap())),
    }
    if HLR_DEBUG_LEVEL >= 2 then
        local veh = ply:GetVehicle()
        if IsValid(veh) then
            table.insert(lines, string.format("Veh class  : %s", veh:GetClass()))
            -- Check if it's a simfphys car (DriverSeat is a prisoner pod)
            local base = veh.base
            if IsValid(base) then
                table.insert(lines, string.format("Veh base   : %s", tostring(base)))
            end
        end
        table.insert(lines, string.format("Speed km/h : %.0f", ply:GetNWFloat("hlr_speed_kmh", 0)))
        table.insert(lines, string.format("Gear       : %d",   ply:GetNWInt("hlr_gear", 0)))
        table.insert(lines, string.format("Pos        : %.0f %.0f %.0f",
            ply:GetPos().x, ply:GetPos().y, ply:GetPos().z))
    end

    local bx, by = 10, 300
    draw.RoundedBox(4, bx-4, by-4, 210, #lines * 16 + 8, Color(0,0,0,180))
    for i, line in ipairs(lines) do
        local col = (i == 1) and Color(255,200,50) or Color(200,255,200)
        draw.SimpleText(line, "DermaDefault", bx, by + (i-1)*16, col)
    end
end

------------------------------------------------------------
-- MAIN HUD PAINT
------------------------------------------------------------
hook.Add("HUDPaint", "hlr_hud", function()
    local scrW = ScrW()
    local scrH = ScrH()
    local ply  = LocalPlayer()
    if not IsValid(ply) then return end

    local raceState = HLR_CLIENT_RACE_STATE or RACE_STATE_WAITING

    -- Messages (center screen, any state)
    local now  = CurTime()
    local msgY = scrH * 0.28
    for i = #hudMessages, 1, -1 do
        local m = hudMessages[i]
        if now > m.expire then
            table.remove(hudMessages, i)
        else
            local alpha = math.Clamp((m.expire - now) * 120, 0, 255)
            local col   = Color(m.color.r, m.color.g, m.color.b, alpha)
            draw.SimpleText(m.text, "HudHintTextLarge",
                scrW/2, msgY, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            msgY = msgY + 40
        end
    end

    -- WAITING: show lobby panel only
    if raceState == RACE_STATE_WAITING then
        if HLR_DrawActiveCategoryChip then HLR_DrawActiveCategoryChip() end
        DrawLobbyPanel()
        DrawDebugOverlay(ply)
        return
    end

    -- PODIUM
    if raceState == RACE_STATE_PODIUM then
        draw.SimpleText("RACE FINISHED", "HudHintTextLarge",
            scrW/2, scrH/2 - 30, Color(255,215,0,255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        DrawDebugOverlay(ply)
        return
    end

    -- STARTING (countdown) — just show the countdown messages, no race HUD yet
    if raceState == RACE_STATE_STARTING then
        DrawDebugOverlay(ply)
        return
    end

    -- ACTIVE RACE HUD
    -- Top-left: lap/time/CP strip
    DrawRaceStrip(ply, 12, 12)

    -- Top-right: race position
    local racePos = ply:HLR_GetRacePos()
    if racePos > 0 then
        DrawRacePosition(racePos, scrW - 60, 30)
    end

    -- DNF grace countdown bar (center-bottom)
    if HLR_CLIENT_DNF_ACTIVE then
        local secs   = math.max(HLR_CLIENT_DNF_SECONDS, 0)
        local frac   = secs / 30
        local bW     = 320
        local bH     = 22
        local bX     = scrW/2 - bW/2
        local bY     = scrH - 100
        -- Background
        draw.RoundedBox(4, bX-2, bY-22, bW+4, 44+4, Color(0,0,0,180))
        -- Warning text
        draw.SimpleText(
            string.format("⚠  %s  —  DNF in %ds", HLR_CLIENT_DNF_REASON, math.ceil(secs)),
            "DermaDefaultBold", scrW/2, bY - 10,
            Color(255, 130, 0, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        -- Progress bar (red, draining right to left)
        local barCol = frac > 0.5 and Color(255,180,0) or Color(255,60,0)
        draw.RoundedBox(2, bX, bY+4, bW, bH, Color(50,50,50,200))
        draw.RoundedBox(2, bX, bY+4, math.floor(bW * frac), bH, barCol)
        draw.SimpleText(string.format("%.0fs", secs), "DermaDefault",
            scrW/2, bY + 4 + bH/2, Color(255,255,255,220), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    -- Spectator overlay
    if HLR_CLIENT_SPECTATOR then
        draw.RoundedBox(4, scrW/2 - 160, scrH - 70, 320, 34, Color(0,0,0,180))
        draw.SimpleText("SPECTATING  —  Press R to respawn (next race)",
            "DermaDefault", scrW/2, scrH - 53,
            Color(180, 180, 255, 220), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    -- Ghost mode indicator (overflow spawn, waiting for space)
    if HLR_CLIENT_GHOST then
        draw.RoundedBox(4, scrW/2 - 170, scrH - 110, 340, 34, Color(0,0,0,180))
        draw.SimpleText("GHOST MODE — waiting for a clear position...",
            "DermaDefault", scrW/2, scrH - 93,
            Color(100, 200, 255, 220), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    -- R respawn hint (bottom-center, during active race, not spectator)
    if not HLR_CLIENT_SPECTATOR and not HLR_CLIENT_DNF_ACTIVE then
        draw.SimpleText("[R] Respawn at last checkpoint",
            "DermaDefault", scrW/2, scrH - 28,
            Color(200, 200, 200, 120), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    -- Debug overlay
    DrawDebugOverlay(ply)
end)

------------------------------------------------------------
-- GHOST MODE INDICATOR
------------------------------------------------------------
HLR_CLIENT_GHOST = false

net.Receive("hlr_ghost_state", function()
    HLR_CLIENT_GHOST = net.ReadBool()
end)

------------------------------------------------------------
-- HIDE CONFLICTING DEFAULT HUD ELEMENTS
-- (simfphys draws its own speed/gear, we don't need health/ammo)
------------------------------------------------------------
hook.Add("HUDShouldDraw", "hlr_HideDefaultHUD", function(name)
    if name == "CHudCrosshair"      then return false end
    if name == "CHudHealth"         then return false end
    if name == "CHudBattery"        then return false end
    if name == "CHudAmmo"           then return false end
    if name == "CHudSecondaryAmmo"  then return false end
    -- Let simfphys draw its own HUD elements untouched
end)
