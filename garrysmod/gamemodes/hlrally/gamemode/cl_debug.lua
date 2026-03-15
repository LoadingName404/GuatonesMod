-- HL Rally - cl_debug.lua
-- Debug panel v2 — centrado en los 5 bugs activos.
-- Activar: !debug en chat (admin) → nivel 1 muestra el panel.
-- Toggle visibilidad: F4

------------------------------------------------------------
-- NET RECEIVERS (debug data from server)
------------------------------------------------------------

net.Receive("hlr_debug_freeze", function()
    HLR_DBG_FREEZE = {
        frozen   = net.ReadBool(),
        reason   = net.ReadString(),
        vehValid = net.ReadBool(),
        t        = CurTime(),
    }
end)

net.Receive("hlr_debug_startcmd", function()
    HLR_DBG_STARTCMD = {
        blocked = net.ReadBool(),
        frozen  = net.ReadBool(),
        rstate  = net.ReadInt(8),
        t       = CurTime(),
    }
end)

net.Receive(NET_CP_DEBUG, function()
    local cpI = net.ReadUInt(8)
    HLR_CP_DEBUG = HLR_CP_DEBUG or {}
    HLR_CP_DEBUG[cpI] = {
        dist   = net.ReadFloat(),
        radius = net.ReadFloat(),
        state  = net.ReadString(),
        curCp  = net.ReadInt(8),
        lap    = net.ReadInt(8),
        t      = CurTime(),
    }
end)

------------------------------------------------------------
-- EVENT LOG  (ring buffer — survives across panel redraws)
------------------------------------------------------------
HLR_DBG_EVENTS = HLR_DBG_EVENTS or {}
local MAX_EVENTS = 30

local function LogEvent(category, msg, col)
    table.insert(HLR_DBG_EVENTS, {
        cat  = category,
        msg  = msg,
        col  = col or Color(200,255,200),
        t    = CurTime(),
    })
    if #HLR_DBG_EVENTS > MAX_EVENTS then
        table.remove(HLR_DBG_EVENTS, 1)
    end
    -- Also print to console so everything ends up in the log
    print(string.format("[HLR-DBG][%s] %s", category, msg))
end

-- Hook every relevant net message to log it
local _origDNF = net.Receivers and net.Receivers["hlr_dnf"]
net.Receive(NET_DNF, function()
    local active  = net.ReadBool()
    local secs    = net.ReadFloat()
    local reason  = net.ReadString()
    HLR_CLIENT_DNF_ACTIVE  = active
    HLR_CLIENT_DNF_SECONDS = secs
    HLR_CLIENT_DNF_REASON  = reason
    if active then
        LogEvent("DNF", string.format("GRACE START  reason='%s'  secs=%.0f", reason, secs),
            Color(255,140,0))
        HLR_HUD_ShowMessage(
            string.format("⚠ %s — DNF in %ds", reason, math.ceil(secs)),
            Color(255, 80, 0), 2.5)
        surface.PlaySound("buttons/button10.wav")
    else
        LogEvent("DNF", "GRACE CANCELLED / cleared", Color(100,255,100))
    end
end)

net.Receive(NET_SPECTATE, function()
    local entering = net.ReadBool()
    local reason   = net.ReadString()
    HLR_CLIENT_SPECTATOR = entering
    if entering then
        LogEvent("SPECTATOR", string.format("ENTER  reason='%s'", reason), Color(255,80,80))
        HLR_HUD_ShowMessage("DNF — " .. reason .. "\nYou are now spectating",
            Color(200, 80, 80), 6)
        surface.PlaySound("buttons/button8.wav")
    else
        LogEvent("SPECTATOR", "EXIT spectator mode", Color(100,200,100))
    end
end)

-- Log race state changes
net.Receive(NET_RACE_STATE, function()
    -- This runs AFTER cl_init.lua's receiver; state is already updated.
    -- We just log it here.
    local state = HLR_CLIENT_RACE_STATE or -1
    local names = {"WAITING","STARTING","ACTIVE","FINISH","PODIUM"}
    LogEvent("RACE", string.format("state → %d (%s)", state, names[state+1] or "?"),
        Color(200,200,255))
end)

-- Log vehicle selection confirmations
net.Receive(NET_VEHICLE_SELECT, function()
    local key    = net.ReadString()
    local ok     = net.ReadBool()
    LogEvent("CARSELECT", string.format("Server confirmed key='%s'  ok=%s  RaceState=%d",
        key, tostring(ok), HLR_CLIENT_RACE_STATE or -1),
        Color(255,220,100))
    -- Update local state (replicate what cl_carselect.lua does)
    HLR_DBG_SELECTED_KEY = key
end)

-- Log checkpoint passes
net.Receive(NET_CHECKPOINT_PASS, function()
    local cpIndex = net.ReadInt(16)
    local lapNum  = net.ReadInt(8)
    LogEvent("CP", string.format("PASSED cp=%d  lap=%d", cpIndex+1, lapNum+1),
        Color(50,255,50))
    surface.PlaySound("buttons/blip1.wav")
end)

-- Log lap completions
net.Receive(NET_LAP_UPDATE, function()
    local lapNum   = net.ReadInt(8)
    local lapTime  = net.ReadFloat()
    local bestLap  = net.ReadFloat()
    local isBest   = net.ReadBool()
    local msg = string.format("LAP %d  time=%s  best=%s  isBest=%s",
        lapNum, HLR_FormatTime(lapTime), HLR_FormatTime(bestLap), tostring(isBest))
    LogEvent("LAP", msg, Color(200,255,100))
    HLR_CLIENT_LAST_LAPTIME = lapTime
    HLR_CLIENT_BEST_LAP     = bestLap
    if isBest then
        HLR_HUD_ShowMessage(string.format("Lap %d: %s ★ BEST!", lapNum, HLR_FormatTime(lapTime)),
            Color(255,215,0), 4)
        surface.PlaySound("vo/npc/male01/wow01.wav")
    else
        HLR_HUD_ShowMessage(string.format("Lap %d: %s", lapNum, HLR_FormatTime(lapTime)),
            Color(200,255,200), 3)
    end
end)

-- Log finish
net.Receive(NET_RACE_FINISH, function()
    local ply      = net.ReadEntity()
    local position = net.ReadInt(8)
    local time     = net.ReadFloat()
    local name     = IsValid(ply) and ply:Nick() or "?"
    local isMine   = IsValid(ply) and ply == LocalPlayer()
    LogEvent("FINISH", string.format("player='%s'  pos=%d  time=%s  mine=%s",
        name, position, HLR_FormatTime(time), tostring(isMine)),
        isMine and Color(255,215,0) or Color(200,200,255))
    if isMine then
        local posStr = ({"1st","2nd","3rd"})[position] or (position.."th")
        HLR_HUD_ShowMessage(
            string.format("FINISHED! %s - %s", posStr, HLR_FormatTime(time)),
            Color(255,215,0), 8)
        surface.PlaySound("ambient/levels/labs/electric_explosion1.wav")
    else
        local posStr = ({"1st","2nd","3rd"})[position] or (position.."th")
        HLR_HUD_ShowMessage(string.format("%s finished %s!", name, posStr),
            Color(200,200,255), 3)
    end
end)

-- Log player spawn (client-side hook, detects when we respawn unexpectedly)
hook.Add("OnEntityCreated", "hlr_dbg_spawncreated", function(ent)
    if not IsValid(ent) then return end
    if HLR_DEBUG_LEVEL < 1 then return end
    timer.Simple(0, function()
        if not IsValid(ent) then return end
        local ply = LocalPlayer()
        if ent == ply then
            LogEvent("SPAWN", string.format(
                "LocalPlayer entity seen  spectator=%s  DNF=%s  RaceState=%d",
                tostring(HLR_CLIENT_SPECTATOR),
                tostring(HLR_CLIENT_DNF_ACTIVE),
                HLR_CLIENT_RACE_STATE or -1),
                Color(255,100,100))
        end
    end)
end)

-- Button presses logged only in debug mode
local TRACKKEYS = {
    [KEY_R]     = "R (respawn)",
    [KEY_F3]    = "F3 (carselect?)",
    [KEY_F4]    = "F4 (debug toggle)",
    [KEY_SPACE] = "SPACE (jump/respawn?)",  -- Bug 3: spectator presses SPACE
}
hook.Add("PlayerButtonDown", "hlr_dbg_keys", function(ply, btn)
    if HLR_DEBUG_LEVEL < 1 then return end
    local name = TRACKKEYS[btn]
    if name then
        LogEvent("KEY", string.format("PRESSED %s  spectator=%s  RaceState=%d",
            name, tostring(HLR_CLIENT_SPECTATOR), HLR_CLIENT_RACE_STATE or -1),
            Color(200,200,255))
    end
end)

------------------------------------------------------------
-- PANEL VISIBILITY
------------------------------------------------------------
local panelVisible = true
hook.Add("PlayerButtonDown", "hlr_debug_toggle", function(ply, btn)
    if btn == KEY_F4 then panelVisible = not panelVisible end
end)

------------------------------------------------------------
-- KEEP HLR_DEBUG_LEVEL IN SYNC WITH SERVER
------------------------------------------------------------
hook.Add("Think", "hlr_debug_level_sync", function()
    local ply = LocalPlayer()
    if not IsValid(ply) then return end
    local srv = ply:GetNWInt("hlr_debug_level", -1)
    if srv >= 0 and srv ~= HLR_DEBUG_LEVEL then
        HLR_DEBUG_LEVEL = srv
    end
end)

------------------------------------------------------------
-- DRAW PANEL
------------------------------------------------------------
local function Sec(t) return string.format("%.1fs ago", CurTime() - t) end

hook.Add("HUDPaint", "hlr_debug_panel", function()
    if HLR_DEBUG_LEVEL < 1 then return end
    if not panelVisible then return end

    local ply = LocalPlayer()
    if not IsValid(ply) then return end

    local sw, sh = ScrW(), ScrH()
    local lh = 14
    local now = CurTime()

    -- ── COLUMN 1: Player / vehicle / spectator / DNF state ──────────
    local col1x, col1y = 10, 10
    local col1w = 360
    local lines1 = {}
    local function L(t, c) table.insert(lines1, {t=t, c=c or Color(200,255,200)}) end
    local function LR(t)   L(t, Color(255,80,80)) end
    local function LY(t)   L(t, Color(255,220,50)) end
    local function LG(t)   L(t, Color(80,255,80)) end
    local function LW(t)   L(t, Color(160,160,160)) end

    L("══ HLRally DEBUG  (F4 toggle) ══", Color(255,200,50))

    -- Race state
    local rsNames = {"WAITING","STARTING","ACTIVE","FINISH","PODIUM"}
    local rs = HLR_CLIENT_RACE_STATE or 0
    L(string.format("RaceState  : %d (%s)", rs, rsNames[rs+1] or "?"))

    -- Spectator / DNF state  ← BUG 1, 2, 3
    L("── Spectator / DNF ─────────────────────", Color(200,200,150))
    local specCol = HLR_CLIENT_SPECTATOR and Color(255,80,80) or Color(80,255,80)
    L(string.format("hlr_spectator : %s", tostring(HLR_CLIENT_SPECTATOR)), specCol)
    local dnfCol = HLR_CLIENT_DNF_ACTIVE and Color(255,140,0) or Color(80,255,80)
    L(string.format("DNF active    : %s  secs=%.1f  reason='%s'",
        tostring(HLR_CLIENT_DNF_ACTIVE),
        HLR_CLIENT_DNF_SECONDS or 0,
        HLR_CLIENT_DNF_REASON or ""), dnfCol)

    -- Alive / movetype (detects "walking on foot" bug)  ← BUG 1
    local alive    = ply:Alive()
    local movetype = ply:GetMoveType()
    local movetypeNames = {[0]="NONE",[2]="WALK",[4]="STEP",[9]="NOCLIP",[10]="OBSERVER"}
    L(string.format("Alive         : %s  MoveType=%d (%s)",
        tostring(alive), movetype, movetypeNames[movetype] or "?"),
        (HLR_CLIENT_SPECTATOR and movetype ~= 10) and Color(255,80,80) or Color(200,255,200))
    -- Observer mode (should be OBS_MODE_ROAMING=1 when spectating)
    if HLR_CLIENT_SPECTATOR then
        local obsMode = ply:GetObserverMode()
        local obsModeNames = {[0]="NONE",[1]="CHASE_DIST",[2]="CHASE_LOCKED",[3]="IN_EYE",[4]="ROAMING",[5]="FREEZECAM"}
        L(string.format("ObserverMode  : %d (%s)  ← should be 4 ROAMING",
            obsMode, obsModeNames[obsMode] or "?"),
            obsMode == 4 and Color(80,255,80) or Color(255,80,80))
    end

    -- Vehicle state  ← BUG 4 (respawn)
    L("── Vehicle ──────────────────────────────", Color(200,200,150))
    local vkey = ply:GetNWString("hlr_vehicle_key", "")
    L(string.format("Selected key  : '%s'", vkey ~= "" and vkey or "(none)"),
        vkey ~= "" and Color(200,255,200) or Color(255,220,50))

    local veh = ply:GetVehicle()
    if IsValid(veh) then
        LG(string.format("InVehicle     : YES  %s", veh:GetClass()))
        local base = veh.base
        if IsValid(base) then
            LG(string.format("  base        : %s", base:GetClass()))
            local phys = base:GetPhysicsObject()
            if IsValid(phys) then
                local motion = phys:IsMotionEnabled()
                L(string.format("  physics     : motion=%s", tostring(motion)),
                    motion and Color(80,255,80) or Color(255,80,80))
            else
                LR("  physics     : INVALID")
            end
            L(string.format("  pos         : %s", tostring(base:GetPos())), Color(160,200,255))
            L(string.format("  health      : %.0f / %.0f",
                base:GetNWFloat("Health", 0), base:GetNWFloat("MaxHealth", 2000)))
            local fuel  = base:GetNWFloat("Fuel", -1)
            local maxFuel = base:GetNWFloat("MaxFuel", 60)
            if fuel >= 0 then
                L(string.format("  fuel        : %.1f / %.1f", fuel, maxFuel),
                    fuel > 0 and Color(200,255,200) or Color(255,80,80))
            else
                LW("  fuel        : (no fuel system)")
            end
        end
    else
        local specOk = HLR_CLIENT_SPECTATOR
        if specOk then
            LW("InVehicle     : NO  (correct — spectator)")
        else
            LR("InVehicle     : NO  ← not seated!")
        end
    end

    -- Respawn debug  ← BUG 2 (R key goes to finish line)
    L("── Last R Respawn ───────────────────────", Color(200,200,150))
    if HLR_DBG_LAST_RESPAWN then
        local r = HLR_DBG_LAST_RESPAWN
        local cpColor = r.cpEntFound and Color(80,255,80) or Color(255,80,80)
        L(string.format("  cpIndex=%d  cpEntFound=%s  totalCPEnts=%d",
            r.cpIndex, tostring(r.cpEntFound), r.totalCPEnts), cpColor)
        if r.fallbackReason ~= "ok" then
            LR(string.format("  FALLBACK reason: %s", r.fallbackReason))
        else
            LG("  Used CP entity position (no fallback)")
        end
        L(string.format("  spawnPos=%s", r.spawnPos))
        L(string.format("  spawnAng=%s  veh=%s  %s", r.spawnAng, r.vehClass, Sec(r.t)))
    else
        LW("  (no R press yet)")
    end

    -- Cone history  ← BUG 1 (cones disappear after race 1)
    L("── Cone Count History ───────────────────", Color(200,200,150))
    if #HLR_DBG_CONE_HISTORY == 0 then
        LW("  (no cone data yet)")
    else
        local last = HLR_DBG_CONE_HISTORY[#HLR_DBG_CONE_HISTORY]
        local coneCol = last.count == 0 and Color(255,80,80) or Color(80,255,80)
        L(string.format("  Current: %d cones  (ctx=%s  %s)", last.count, last.ctx, Sec(last.t)), coneCol)
        -- Show last 3 entries so we can see the moment they disappeared
        local start = math.max(1, #HLR_DBG_CONE_HISTORY - 2)
        for i = start, #HLR_DBG_CONE_HISTORY do
            local h = HLR_DBG_CONE_HISTORY[i]
            local c = h.count == 0 and Color(255,80,80) or Color(160,200,160)
            L(string.format("  [%d] cnt=%d  ctx=%s  %s", i, h.count, h.ctx, Sec(h.t)), c)
        end
    end

    -- Car select state  ← BUG 5
    L("── Car Select ───────────────────────────", Color(200,200,150))
    L(string.format("hlr_vehicle_key NW : '%s'", vkey ~= "" and vkey or "(none)"))
    L(string.format("DBG confirmed key  : '%s'",
        HLR_DBG_SELECTED_KEY and HLR_DBG_SELECTED_KEY or "(none)"))
    if HLR_DBG_CARSELECT_LAST then
        local cs = HLR_DBG_CARSELECT_LAST
        L(string.format("Last preview : '%s'  %s", cs.key, Sec(cs.t)), Color(160,200,255))
    end

    -- Draw column 1
    local h1 = #lines1 * lh + 6
    draw.RoundedBox(4, col1x-2, col1y-2, col1w+4, h1+4, Color(0,0,0,200))
    for i, ln in ipairs(lines1) do
        draw.SimpleText(ln.t, "DermaDefault", col1x+4, col1y + (i-1)*lh, ln.c)
    end

    -- ── COLUMN 2: Event Log ──────────────────────────────────────────
    local col2x = col1x + col1w + 10
    local col2y = 10
    local col2w = 420
    local lines2 = {}
    local function E(t, c) table.insert(lines2, {t=t, c=c or Color(200,255,200)}) end

    E("══ EVENT LOG (newest first) ══", Color(255,200,50))
    E("  [category]  message  (age)", Color(180,180,180))

    local shown = 0
    for i = #HLR_DBG_EVENTS, 1, -1 do
        if shown >= 24 then break end
        local ev  = HLR_DBG_EVENTS[i]
        local age = now - ev.t
        local ageStr = age < 60 and string.format("%.1fs", age) or string.format("%.0fm", age/60)
        E(string.format("[%-10s] %s  (%s)", ev.cat, ev.msg, ageStr), ev.col)
        shown = shown + 1
    end

    if shown == 0 then
        E("  (no events yet — run a race to populate)", Color(130,130,130))
    end

    local h2 = #lines2 * lh + 6
    draw.RoundedBox(4, col2x-2, col2y-2, col2w+4, h2+4, Color(0,0,0,200))
    for i, ln in ipairs(lines2) do
        draw.SimpleText(ln.t, "DermaDefault", col2x+4, col2y + (i-1)*lh, ln.c)
    end
end)

------------------------------------------------------------
-- SERVER-SIDE RESPAWN DATA RELAY
-- Server sends respawn details right before teleporting
------------------------------------------------------------
util.AddNetworkString = util.AddNetworkString or function() end
net.Receive("hlr_debug_respawn", function()
    local cpIndex      = net.ReadInt(8)
    local spawnPos     = net.ReadVector()
    local spawnAng     = net.ReadAngle()
    local vehClass     = net.ReadString()
    -- Extended fields (Bug 2 diagnosis):
    local cpEntFound   = net.ReadBool()
    local totalCPEnts  = net.ReadInt(8)
    local fallbackReason = net.ReadString()

    HLR_DBG_LAST_RESPAWN = {
        cpIndex        = cpIndex,
        spawnPos       = tostring(spawnPos),
        spawnAng       = tostring(spawnAng),
        vehClass       = vehClass,
        cpEntFound     = cpEntFound,
        totalCPEnts    = totalCPEnts,
        fallbackReason = fallbackReason,
        t              = CurTime(),
    }
    local col = (not cpEntFound) and Color(255,80,80) or Color(200,200,255)
    LogEvent("RESPAWN", string.format(
        "cpIndex=%d  cpEntFound=%s  totalCPEnts=%d  fallback='%s'  veh=%s",
        cpIndex, tostring(cpEntFound), totalCPEnts, fallbackReason, vehClass), col)
end)

-- Car preview debug relay
net.Receive("hlr_debug_carpreview", function()
    local key = net.ReadString()
    HLR_DBG_CARSELECT_LAST = { key = key, t = CurTime() }
    LogEvent("PREVIEW", string.format("previewing key='%s'", key), Color(255,220,100))
end)

------------------------------------------------------------
-- NET: cone count snapshots (Bug 1 diagnosis)
------------------------------------------------------------
HLR_DBG_CONE_HISTORY = HLR_DBG_CONE_HISTORY or {}
local MAX_CONE_HISTORY = 10

net.Receive(NET_DEBUG_CONES, function()
    local count   = net.ReadInt(8)
    local context = net.ReadString()
    local entry   = { count = count, ctx = context, t = CurTime() }
    table.insert(HLR_DBG_CONE_HISTORY, entry)
    if #HLR_DBG_CONE_HISTORY > MAX_CONE_HISTORY then
        table.remove(HLR_DBG_CONE_HISTORY, 1)
    end
    local col = count == 0 and Color(255,80,80) or Color(80,255,80)
    LogEvent("CONE", string.format("count=%d  ctx=%s", count, context), col)
end)

------------------------------------------------------------
-- Bug 3: movetype change detection
-- If hlr_spectator=true but movetype changes away from OBSERVER (10),
-- that is the exact moment the spectator bug triggers.
------------------------------------------------------------
local _dbg_lastMovetype = nil
local MOVETYPE_NAMES = {[0]="NONE",[2]="WALK",[4]="STEP",[9]="NOCLIP",[10]="OBSERVER"}

hook.Add("Think", "hlr_dbg_movetype_watch", function()
    if HLR_DEBUG_LEVEL < 1 then return end
    local ply = LocalPlayer()
    if not IsValid(ply) then return end
    local mt = ply:GetMoveType()
    if mt ~= _dbg_lastMovetype then
        local prev = _dbg_lastMovetype or -1
        local col = (HLR_CLIENT_SPECTATOR and mt ~= 10) and Color(255,80,80) or Color(200,255,200)
        LogEvent("MOVETYPE",
            string.format("%s(%d) → %s(%d)  spectator=%s",
                MOVETYPE_NAMES[prev] or "?", prev,
                MOVETYPE_NAMES[mt]   or "?", mt,
                tostring(HLR_CLIENT_SPECTATOR)), col)
        _dbg_lastMovetype = mt
    end
end)

------------------------------------------------------------
-- GLOBALS init
------------------------------------------------------------
HLR_DBG_FREEZE        = nil
HLR_DBG_STARTCMD      = nil
HLR_DBG_LAST_RESPAWN  = nil
HLR_DBG_SELECTED_KEY  = nil
HLR_DBG_CARSELECT_LAST = nil
HLR_CP_DEBUG          = {}
HLR_DBG_CONE_HISTORY  = {}
