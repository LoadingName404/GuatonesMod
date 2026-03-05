-- HL Rally Gamemode for Garry's Mod
-- init.lua - Server-side logic

AddCSLuaFile("cl_init.lua")
AddCSLuaFile("shared.lua")
AddCSLuaFile("cl_hud.lua")
AddCSLuaFile("cl_carselect.lua")
AddCSLuaFile("cl_debug.lua")

include("shared.lua")
include("mapdata.lua")
include("sv_vehicles.lua")

------------------------------------------------------------
-- NET CHANNELS
------------------------------------------------------------
util.AddNetworkString(NET_RACE_STATE)
util.AddNetworkString(NET_LAP_UPDATE)
util.AddNetworkString(NET_CHECKPOINT_PASS)
util.AddNetworkString(NET_RACE_FINISH)
util.AddNetworkString(NET_CAR_SELECT)
util.AddNetworkString(NET_DEBUG_MSG)
util.AddNetworkString(NET_COUNTDOWN)
util.AddNetworkString(NET_PLAYER_POS)
util.AddNetworkString(NET_VEHICLE_LIST)
util.AddNetworkString(NET_VEHICLE_SELECT)
util.AddNetworkString("hlr_lobby_status")
util.AddNetworkString("hlr_debug_freeze")
util.AddNetworkString("hlr_debug_startcmd")
util.AddNetworkString("hlr_debug_respawn")
util.AddNetworkString("hlr_debug_carpreview")
util.AddNetworkString(NET_CP_DEBUG)
util.AddNetworkString(NET_DNF)
util.AddNetworkString(NET_SPECTATE)
util.AddNetworkString(NET_READY)

-- Client confirmed ready
net.Receive(NET_READY, function(len, ply)
    if RaceState ~= RACE_STATE_WAITING then return end
    local key = ply:GetNWString("hlr_vehicle_key", "")
    if key == "" then
        HLR_Info("[READY] %s pressed ready but has no vehicle selected!", ply:Nick())
        return
    end
    HLR_Info("[READY] %s is ready (vehicle='%s')", ply:Nick(), key)
    HLR_SetPlayerReady(ply)
end)

------------------------------------------------------------
-- CONVARS
------------------------------------------------------------
local cvar_laps        = CreateConVar("hlr_laps",           "3",   FCVAR_NOTIFY, "Number of laps per race")
local cvar_startdelay  = CreateConVar("hlr_startdelay",     "5",   FCVAR_NOTIFY, "Countdown seconds before race start")
local cvar_podiumtime  = CreateConVar("hlr_podiumtime",     "15",  FCVAR_NOTIFY, "Seconds to show podium after race")
local cvar_minplayers  = CreateConVar("hlr_minplayers",     "1",   FCVAR_NOTIFY, "Min players to start race")
local cvar_lobbytime   = CreateConVar("hlr_lobbytime",      "30",  FCVAR_NOTIFY, "Max lobby wait seconds after min players reached")
local cvar_wrongway    = CreateConVar("hlr_wrongway",       "1",   FCVAR_NOTIFY, "Enable wrong-way detection")
local cvar_maxspeed    = CreateConVar("hlr_maxspeed",       "600", FCVAR_NOTIFY, "Max car speed (GMod units/s)")

------------------------------------------------------------
-- RACE STATE
------------------------------------------------------------
RaceState         = RACE_STATE_WAITING   -- global so sv_vehicles.lua can read it
local RaceStartTime   = 0
local CountdownTimer  = 0
local TotalCheckpoints = 0
local FinishOrder     = {}
local CheckpointEnts  = {}
local WaypointEnts    = {}

-- Lobby: tracks which players have picked a vehicle.
-- "loaded" tracking via PlayerFullLoad removed — that hook is unreliable in GMod.
-- Once the first player is ready, a grace timer starts (hlr_lobbytime).
-- Race begins when timer expires OR all players ready.
local LobbyPlayers = {}   -- [ply] = { ready=bool }

local function SetRaceState(newState)
    RaceState = newState
    HLR_Info("Race state changed to %d", newState)
    net.Start(NET_RACE_STATE)
        net.WriteInt(newState, 8)
        net.WriteFloat(RaceStartTime)
    net.Broadcast()
end

function GM:GetRaceState()
    return RaceState
end

------------------------------------------------------------
-- LOBBY HELPERS
------------------------------------------------------------
local function CountReady()
    local ready = 0
    for ply, data in pairs(LobbyPlayers) do
        if IsValid(ply) and data.ready then ready = ready + 1 end
    end
    return ready
end

local function BroadcastLobbyStatus()
    local total  = #player.GetAll()
    local ready  = CountReady()
    local graceEnd = 0
    if timer.Exists("hlr_lobby_wait") then
        graceEnd = CurTime() + (timer.TimeLeft("hlr_lobby_wait") or 0)
    end
    net.Start("hlr_lobby_status")
        net.WriteUInt(total, 8)
        net.WriteUInt(total, 8)
        net.WriteUInt(ready, 8)
        net.WriteFloat(graceEnd)
    net.Broadcast()
end

hook.Add("PlayerInitialSpawn", "hlr_LobbyAdd", function(ply)
    LobbyPlayers[ply] = { ready = false }
    HLR_Info("Player joining lobby: %s", ply:Nick())
    BroadcastLobbyStatus()
end)

hook.Add("PlayerDisconnected", "hlr_LobbyRemove", function(ply)
    LobbyPlayers[ply] = nil
    BroadcastLobbyStatus()
    HLR_Info("Player left: %s", ply:Nick())
    timer.Simple(1, function()
        if #player.GetAll() == 0 then HLR_ResetRace() end
    end)
end)

-- Mark a player as ready after they pick a vehicle (called from sv_vehicles.lua)
function HLR_SetPlayerReady(ply)
    if not LobbyPlayers[ply] then LobbyPlayers[ply] = {} end
    LobbyPlayers[ply].ready = true
    HLR_Info("Player ready: %s", ply:Nick())
    BroadcastLobbyStatus()
    HLR_CheckLobbyReady()
end

-- Called whenever a player's state changes.
-- Logic: once ANY player is ready and minplayers reached,
-- start the lobby grace timer (hlr_lobbytime).
-- When timer fires → start race regardless of how many are ready.
-- If ALL players become ready before timer fires → start immediately.
function HLR_CheckLobbyReady()
    if RaceState ~= RACE_STATE_WAITING then return end

    local total = #player.GetAll()
    local ready = CountReady()

    if total < cvar_minplayers:GetInt() then return end
    if ready == 0 then return end   -- nobody ready yet, nothing to do

    -- Start the grace timer once (first ready player triggers it)
    if not timer.Exists("hlr_lobby_wait") then
        local waitSecs = cvar_lobbytime:GetInt()
        HLR_Info("First player ready — lobby grace timer: %ds", waitSecs)
        timer.Create("hlr_lobby_wait", waitSecs, 1, function()
            HLR_TryStartRace(true)
        end)
        BroadcastLobbyStatus()  -- broadcast with graceEnd now set
    end

    -- All players ready? Cancel the wait timer and start immediately
    if ready >= total then
        HLR_Info("All %d players ready — starting early", total)
        timer.Remove("hlr_lobby_wait")
        HLR_TryStartRace(true)
    end
end

------------------------------------------------------------
-- CHECKPOINT / WAYPOINT REGISTRATION
------------------------------------------------------------
function HLR_RegisterCheckpoint(ent)
    for _, existing in ipairs(CheckpointEnts) do
        if existing == ent then return end
    end
    table.insert(CheckpointEnts, ent)
    table.sort(CheckpointEnts, function(a,b)
        return (a.CheckpointIndex or 0) < (b.CheckpointIndex or 0)
    end)
    TotalCheckpoints = #CheckpointEnts
    HLR_Info("Checkpoint registered: index=%d, total=%d", ent.CheckpointIndex or 0, TotalCheckpoints)
    for _, ply in ipairs(player.GetAll()) do
        ply:HLR_SetTotalCheckpoints(TotalCheckpoints)
    end
end

function HLR_RegisterWaypoint(ent)
    for _, existing in ipairs(WaypointEnts) do
        if existing == ent then return end
    end
    table.insert(WaypointEnts, ent)
    table.sort(WaypointEnts, function(a,b)
        return (a.WaypointIndex or 0) < (b.WaypointIndex or 0)
    end)
    HLR_Verbose("Waypoint registered: index=%d", ent.WaypointIndex or 0)
end

function HLR_GetCheckpointCount()
    return TotalCheckpoints
end

------------------------------------------------------------
-- RACE POSITION CALCULATION
------------------------------------------------------------
local function CalculateRacePositions()
    local ranking = {}
    for _, ply in ipairs(player.GetAll()) do
        if ply:Alive() and not ply:HLR_IsFinished() then
            local lap = ply:HLR_GetLap()
            local cp  = ply:HLR_GetCheckpoint()
            local progressScore = lap * 10000 + cp * 100
            local nextCp = CheckpointEnts[cp + 2]
            if IsValid(nextCp) then
                local dist = ply:GetPos():Distance(nextCp:GetPos())
                progressScore = progressScore + (10000 / math.max(dist, 1))
            end
            table.insert(ranking, {ply = ply, score = progressScore})
        end
    end
    table.sort(ranking, function(a,b) return a.score > b.score end)
    for i, entry in ipairs(ranking) do
        entry.ply:HLR_SetRacePos(i)
        net.Start(NET_PLAYER_POS)
            net.WriteEntity(entry.ply)
            net.WriteInt(i, 8)
        net.Broadcast()
    end
end

------------------------------------------------------------
-- CHECKPOINT PASSED
------------------------------------------------------------
function HLR_CheckpointPassed(ply, cpIndex)
    if RaceState ~= RACE_STATE_ACTIVE then return end
    if not IsValid(ply) then return end

    local currentCp  = ply:HLR_GetCheckpoint()
    local expectedCp = (currentCp + 1) % TotalCheckpoints

    HLR_Info("[CPDEBUG] HLR_CheckpointPassed: ply=%s cpIndex=%d currentCp=%d expectedCp=%d totalCPs=%d lap=%d",
        ply:Nick(), cpIndex, currentCp, expectedCp, TotalCheckpoints, ply:HLR_GetLap())

    if cvar_wrongway:GetBool() then
        if cpIndex ~= expectedCp then
            HLR_Info("[CPDEBUG] WRONG WAY blocked: got %d expected %d", cpIndex, expectedCp)
            net.Start(NET_DEBUG_MSG)
                net.WriteString("WRONG WAY!")
                net.WriteEntity(ply)
            net.Send(ply)
            return
        end
    end

    ply:HLR_SetCheckpoint(cpIndex)

    if cpIndex == 0 and currentCp == TotalCheckpoints - 1 then
        HLR_Info("[CPDEBUG] LAP TRIGGER: cpIndex=0, currentCp=%d == totalCPs-1=%d → calling LapCompleted",
            currentCp, TotalCheckpoints - 1)
        HLR_LapCompleted(ply)
    else
        net.Start(NET_CHECKPOINT_PASS)
            net.WriteInt(cpIndex, 16)
            net.WriteInt(ply:HLR_GetLap(), 8)
        net.Send(ply)
        HLR_Info("Player %s passed checkpoint %d/%d (lap %d)",
            ply:Nick(), cpIndex+1, TotalCheckpoints, ply:HLR_GetLap()+1)
    end

    CalculateRacePositions()
end

------------------------------------------------------------
-- LAP COMPLETED
------------------------------------------------------------
function HLR_LapCompleted(ply)
    if not IsValid(ply) then return end

    local currentLap = ply:HLR_GetLap()
    local lapTime    = CurTime() - ply:GetNWFloat("hlr_lapstart", CurTime())
    local maxLaps    = cvar_laps:GetInt()

    local bestLap = ply:HLR_GetBestLap()
    if bestLap <= 0 or lapTime < bestLap then
        ply:HLR_SetBestLap(lapTime)
    end

    HLR_Info("Lap %d/%d completed by %s in %s", currentLap+1, maxLaps, ply:Nick(), HLR_FormatTime(lapTime))

    net.Start(NET_LAP_UPDATE)
        net.WriteInt(currentLap + 1, 8)
        net.WriteFloat(lapTime)
        net.WriteFloat(ply:HLR_GetBestLap())
        net.WriteBool(lapTime == ply:HLR_GetBestLap())
    net.Send(ply)

    if currentLap + 1 >= maxLaps then
        HLR_PlayerFinished(ply)
    else
        ply:HLR_SetLap(currentLap + 1)
        -- Set to 0 (not -1) — CP0 was just passed to complete the lap,
        -- so the next expected checkpoint is CP1, not CP0 again.
        ply:HLR_SetCheckpoint(0)
        ply:SetNWFloat("hlr_lapstart", CurTime())
        ply:HLR_SetCurrentLapTime(0)

        -- Cooldown on CP0 so it can't double-fire while still inside
        for _, ent in ipairs(ents.FindByClass("hlr_checkpoint")) do
            if IsValid(ent) and ent.CheckpointIndex == 0 then
                ent:SetPlayerCooldown(ply, 4)
                HLR_Info("[CPDEBUG] Applied 4s cooldown on CP0 for %s after lap completion", ply:Nick())
                break
            end
        end
    end

    CalculateRacePositions()
end

------------------------------------------------------------
-- PLAYER FINISHED
------------------------------------------------------------
function HLR_PlayerFinished(ply)
    if ply:HLR_IsFinished() then return end

    ply:HLR_SetFinished(true)
    ply:HLR_SetFinishTime(CurTime() - RaceStartTime)
    table.insert(FinishOrder, {ply = ply, time = ply:HLR_GetFinishTime()})

    local position = #FinishOrder
    HLR_Info("FINISH: %s in position %d, time %s",
        ply:Nick(), position, HLR_FormatTime(ply:HLR_GetFinishTime()))

    net.Start(NET_RACE_FINISH)
        net.WriteEntity(ply)
        net.WriteInt(position, 8)
        net.WriteFloat(ply:HLR_GetFinishTime())
    net.Broadcast()

    -- Count who is still active (not finished AND not spectator/DNF)
    local activePlayers  = 0
    local spectatorCount = 0
    local finishedCount  = 0
    for _, p in ipairs(player.GetAll()) do
        if p:HLR_IsFinished() then
            finishedCount = finishedCount + 1
        elseif p.hlr_spectator then
            spectatorCount = spectatorCount + 1
        else
            activePlayers = activePlayers + 1
        end
    end
    HLR_Info("[FINISH DEBUG] finished=%d spectator/DNF=%d stillRacing=%d",
        finishedCount, spectatorCount, activePlayers)

    if activePlayers == 0 then
        HLR_Info("All players finished or DNF! Going to podium.")
        SetRaceState(RACE_STATE_PODIUM)
        timer.Simple(cvar_podiumtime:GetInt(), function()
            HLR_ResetRace()
        end)
    end
end

------------------------------------------------------------
-- RACE FLOW
------------------------------------------------------------
function HLR_TryStartRace(force)
    if RaceState ~= RACE_STATE_WAITING then return end
    if #player.GetAll() < cvar_minplayers:GetInt() then
        HLR_Info("Not enough players (%d/%d)", #player.GetAll(), cvar_minplayers:GetInt())
        return
    end
    if TotalCheckpoints == 0 then
        HLR_Info("No checkpoints! Cannot start race.")
        return
    end

    SetRaceState(RACE_STATE_STARTING)
    CountdownTimer = cvar_startdelay:GetInt()

    net.Start(NET_COUNTDOWN)
        net.WriteInt(CountdownTimer, 8)
    net.Broadcast()

    timer.Create("hlr_countdown", 1, CountdownTimer, function()
        CountdownTimer = CountdownTimer - 1
        net.Start(NET_COUNTDOWN)
            net.WriteInt(CountdownTimer, 8)
        net.Broadcast()
        if CountdownTimer <= 0 then
            HLR_StartRace()
        end
    end)
end

function HLR_StartRace()
    HLR_Info("RACE START!")
    RaceStartTime = CurTime()
    FinishOrder   = {}
    SetRaceState(RACE_STATE_ACTIVE)

    for _, ply in ipairs(player.GetAll()) do
        ply:HLR_SetLap(0)
        ply:HLR_SetCheckpoint(-1)
        ply:HLR_SetFinished(false)
        ply:HLR_SetBestLap(0)
        ply:HLR_SetCurrentLapTime(0)
        ply:HLR_SetTotalCheckpoints(TotalCheckpoints)
        ply:SetNWFloat("hlr_lapstart", CurTime())
        ply:HLR_SetRacePos(0)

        -- KEY FIX: spawn the vehicle NOW (with chosen car) and unfreeze it
        -- If player already has a vehicle (shouldn't happen in new flow), just unfreeze
        local existingVeh = HLR_GetPlayerVehicle(ply)
        if IsValid(existingVeh) then
            HLR_UnfreezePlayerVehicle(ply)
        else
            -- Spawn vehicle for players who somehow have none
            local pos, ang = HLR_GetSpawnPosFor(ply)
            local veh = HLR_SpawnVehicleForPlayer(ply, pos, ang)
            -- Unfreeze after simfphys finishes init (~0.7s total)
            timer.Simple(0.8, function()
                if IsValid(ply) then HLR_UnfreezePlayerVehicle(ply) end
            end)
        end
    end

    timer.Create("hlr_race_tick", 1, 0, function()
        if RaceState ~= RACE_STATE_ACTIVE then
            timer.Remove("hlr_race_tick")
            return
        end
        for _, ply in ipairs(player.GetAll()) do
            if IsValid(ply) and not ply:HLR_IsFinished() then
                ply:HLR_SetCurrentLapTime(CurTime() - ply:GetNWFloat("hlr_lapstart", CurTime()))
            end
        end
        CalculateRacePositions()
    end)
end

function HLR_ResetRace()
    HLR_Info("Resetting race...")
    timer.Remove("hlr_race_tick")
    timer.Remove("hlr_countdown")
    timer.Remove("hlr_lobby_wait")
    FinishOrder  = {}
    LobbyPlayers = {}

    HLR_RemoveAllVehicles()

    -- Remove traffic cones spawned by checkpoints
    for _, ent in ipairs(ents.GetAll()) do
        if IsValid(ent) and ent.HLR_CPCone then ent:Remove() end
    end

    for _, ply in ipairs(player.GetAll()) do
        ply:HLR_SetLap(0)
        ply:HLR_SetCheckpoint(-1)
        ply:HLR_SetFinished(false)
        ply:HLR_SetBestLap(0)
        ply:HLR_SetCurrentLapTime(0)
    end

    SetRaceState(RACE_STATE_WAITING)
    LobbyPlayers = {}
    for _, ply in ipairs(player.GetAll()) do
        LobbyPlayers[ply] = { ready = false }
        ply:SetNWString("hlr_vehicle_key", "")
    end
    BroadcastLobbyStatus()
end

------------------------------------------------------------
-- GAMEMODE HOOKS
------------------------------------------------------------
function GM:InitPostEntity()
    CheckpointEnts = {}
    WaypointEnts   = {}
    TotalCheckpoints = 0
    FinishOrder    = {}
    LobbyPlayers   = {}
    RaceState      = RACE_STATE_WAITING

    HLR_Info("HL Rally gamemode initialized on map: %s", game.GetMap())

    timer.Simple(0.5, function()
        local settings, counts = HLR_MapData.Load(game.GetMap())

        if settings then
            HLR_MapData.ApplySettings(settings)
            HLR_Info("MapData loaded — %d checkpoints, %d waypoints, %d spawns",
                counts.checkpoint, counts.waypoint, counts.playerspawn)
        else
            HLR_Info("No mapdata TXT found. Falling back to Hammer/BSP entities.")
        end
        -- Don't auto-start — wait for lobby system
    end)
end

-- PlayerSpawn is called when ply:Spawn() is called (e.g. on connect, on reset).
-- KEY CHANGE: during WAITING/STARTING we do NOT spawn a vehicle here.
-- The vehicle is spawned only when the player confirms their selection (SetPlayerReady),
-- or at race start (HLR_StartRace).
function GM:PlayerSpawn(ply)
    HLR_Info("[SPAWN] PlayerSpawn fired: %s | hlr_spectator=%s | RaceState=%d",
        ply:Nick(), tostring(ply.hlr_spectator), RaceState)

    ply:SetNoDraw(true)
    ply:SetWalkSpeed(0)
    ply:SetRunSpeed(0)
    ply:SetJumpPower(0)
    ply:HLR_SetTotalCheckpoints(TotalCheckpoints)

    -- Spectator: block the spawn and re-apply spectate mode on next tick.
    -- Calling ply:Spectate() mid-PlayerSpawn causes an error in some GMod builds
    -- because the entity isn't fully initialized yet.
    if ply.hlr_spectator then
        HLR_Info("[SPAWN] %s is spectator — queuing Spectate for next tick", ply:Nick())
        timer.Simple(0, function()
            if IsValid(ply) and ply.hlr_spectator then
                ply:Spectate(OBS_MODE_ROAMING)
                ply:StripAll()
                HLR_Info("[SPAWN] Spectate(OBS_MODE_ROAMING) applied for %s", ply:Nick())
            end
        end)
    end
end

-- Returns a spawn position for ply.
-- Searches hlr_playerspawn entities (spawned from TXT) first,
-- then falls back to hlr_startline, then world origin.
-- NOTE: we use our own class "hlr_playerspawn" — NOT "info_player_start",
-- which would pick up the map's sandbox spawns instead of our race grid.
function HLR_GetSpawnPosFor(ply)
    local spawns = ents.FindByClass("hlr_playerspawn")
    if #spawns > 0 then
        -- Sort by spawn index so grid order is consistent
        table.sort(spawns, function(a,b)
            return (a.SpawnIndex or 0) < (b.SpawnIndex or 0)
        end)
        local idx  = (table.KeyFromValue(player.GetAll(), ply) or 1)
        local slot = spawns[((idx - 1) % #spawns) + 1]
        if IsValid(slot) then
            return slot:GetPos() + Vector(0, 0, 10), slot:GetAngles()
        end
    end

    local startlines = ents.FindByClass("hlr_startline")
    if #startlines > 0 then
        return startlines[1]:GetPos() + Vector(0, 0, 10), startlines[1]:GetAngles()
    end

    return Vector(0, 0, 64), Angle(0, 0, 0)
end

------------------------------------------------------------
-- SIMFPHYS INPUT — critical for acceleration, brakes, lights, gear
-- Simfphys uses GMod's numpad system for all vehicle inputs.
-- Without these two hooks the player can sit in the car but nothing works.
------------------------------------------------------------
function GM:PlayerButtonDown(ply, btn)
    numpad.Activate(ply, btn)

    -- R = respawn vehicle at last checkpoint during an active race
    if btn == KEY_R and RaceState == RACE_STATE_ACTIVE then
        if not ply:HLR_IsFinished() and not ply.hlr_spectator then
            HLR_RespawnAtCheckpoint(ply)
        end
    end
end

function GM:PlayerButtonUp(ply, btn)
    numpad.Deactivate(ply, btn)
end

function GM:PlayerDeath(ply, inflictor, attacker)
    HLR_Info("[DEATH] %s died | RaceState=%d | hlr_spectator=%s | finished=%s",
        ply:Nick(), RaceState, tostring(ply.hlr_spectator), tostring(ply:HLR_IsFinished()))

    if RaceState == RACE_STATE_ACTIVE then
        if not ply.hlr_spectator and not ply:HLR_IsFinished() then
            -- Player died mid-race (damage, explosion, fall etc.)
            -- Send straight to spectator — no respawning on foot.
            HLR_Info("[DEATH] %s died in active race → spectator", ply:Nick())
            timer.Simple(0.1, function()
                if IsValid(ply) then
                    HLR_MakeSpectator(ply, "died mid-race")
                end
            end)
        end
        -- Already spectator or finished — do nothing, PlayerSpawn handles the rest
        return
    end

    -- Outside of an active race (lobby, podium etc.) — normal respawn behavior
    -- PlayerSpawn will handle setting up the player state
end

-- KEY FIX: ONLY block input if HLR_Frozen flag is true.
local _startCmdSampleNext = {}  -- [ply] = next CurTime to send sample

function GM:StartCommand(ply, cmd)
    local frozen  = HLR_IsVehicleFrozen(ply)
    local blocked = frozen

    if blocked then
        cmd:ClearButtons()
        cmd:ClearMovement()
    end

    -- Send debug sample to client every 0.5s (not every tick, that would flood)
    local now = CurTime()
    if not _startCmdSampleNext[ply] or now >= _startCmdSampleNext[ply] then
        _startCmdSampleNext[ply] = now + 0.5
        net.Start("hlr_debug_startcmd")
            net.WriteBool(blocked)
            net.WriteBool(frozen)
            net.WriteInt(RaceState, 8)
        net.Send(ply)
    end
end

function GM:PlayerDisconnected(ply)
    HLR_Info("Player disconnected: %s", ply:Nick())
    LobbyPlayers[ply] = nil
    timer.Simple(1, function()
        if #player.GetAll() == 0 then HLR_ResetRace() end
    end)
end

function GM:PlayerSay(ply, text)
    if text == "!debug" or text == "!hlrdebug" then
        if not ply:IsAdmin() then ply:ChatPrint("[HLRally] Admin only.") return "" end
        HLR_DEBUG_LEVEL = (HLR_DEBUG_LEVEL + 1) % 4
        RunConsoleCommand("hlr_debug_sync", HLR_DEBUG_LEVEL)  -- server sets NW var
        -- Broadcast via NWInt on a dummy ent — simplest approach is to set on each client
        for _, p in ipairs(player.GetAll()) do
            p:SetNWInt("hlr_debug_level", HLR_DEBUG_LEVEL)
        end
        local msg = "[HLRally] Debug level: " .. HLR_DEBUG_LEVEL
        ply:ChatPrint(msg) print(msg)
        return ""
    end
    if text == "!restart" and ply:IsAdmin() then HLR_ResetRace() return "" end
    if text == "!start"   and ply:IsAdmin() then HLR_TryStartRace(true) return "" end
    if text == "!status" then
        ply:ChatPrint(string.format("[HLRally] State=%d  CPs=%d  Laps=%d  Debug=%d",
            RaceState, TotalCheckpoints, cvar_laps:GetInt(), HLR_DEBUG_LEVEL))
        return ""
    end
    if text == "!ready" then
        if RaceState == RACE_STATE_WAITING then
            local key = ply:GetNWString("hlr_vehicle_key", "")
            if key == "" then
                ply:ChatPrint("[HLRally] Pick a vehicle first (F3)!")
            else
                ply:ChatPrint("[HLRally] You are ready!")
                HLR_SetPlayerReady(ply)
            end
        end
        return ""
    end
end

------------------------------------------------------------
-- RESPAWN AT CHECKPOINT
------------------------------------------------------------
function HLR_RespawnAtCheckpoint(ply)
    local cpIndex = ply:HLR_GetCheckpoint()

    HLR_Info("[RESPAWN] %s | cpIndex=%d | RaceState=%d | hlr_spectator=%s",
        ply:Nick(), cpIndex, RaceState, tostring(ply.hlr_spectator))

    -- Find the checkpoint entity to get a reference position
    local cpEnt
    if cpIndex >= 0 and CheckpointEnts[cpIndex + 1] then
        cpEnt = CheckpointEnts[cpIndex + 1]
    end

    -- Find the hlr_playerspawn nearest to the last checkpoint
    local pos, ang
    local spawns = ents.FindByClass("hlr_playerspawn")
    if #spawns > 0 and IsValid(cpEnt) then
        local cpPos    = cpEnt:GetPos()
        local bestDist = math.huge
        local bestSpawn = nil
        for _, sp in ipairs(spawns) do
            if IsValid(sp) then
                local d = sp:GetPos():Distance(cpPos)
                if d < bestDist then
                    bestDist  = d
                    bestSpawn = sp
                end
            end
        end
        if IsValid(bestSpawn) then
            pos = bestSpawn:GetPos() + Vector(0, 0, 10)
            ang = bestSpawn:GetAngles()
            ang.p = 0; ang.r = 0
            HLR_Info("[RESPAWN] Using nearest hlr_playerspawn at %s (dist=%.0f to CP%d)",
                tostring(pos), bestDist, cpIndex)
        end
    end

    if not pos then
        pos, ang = HLR_GetSpawnPosFor(ply)
        HLR_Info("[RESPAWN] Falling back to HLR_GetSpawnPosFor: %s", tostring(pos))
    end

    if HLR_DEBUG_LEVEL >= 1 then
        local veh = HLR_GetPlayerVehicle(ply)
        net.Start("hlr_debug_respawn")
            net.WriteInt(cpIndex, 8)
            net.WriteVector(pos)
            net.WriteAngle(ang)
            net.WriteString(IsValid(veh) and veh:GetClass() or "NONE")
        net.Send(ply)
    end

    -- Remove the existing vehicle and spawn a fresh one at the target position.
    -- This avoids physics explosions from detached wheels snapping back or
    -- carrying over the vehicle's previous velocity.
    HLR_Info("[RESPAWN] Despawning old vehicle and spawning fresh one for %s", ply:Nick())
    HLR_SpawnVehicleForPlayer(ply, pos, ang)

    -- Re-freeze is not needed during active race (vehicle spawns unfrozen)
end

------------------------------------------------------------
-- SPECTATOR MODE
------------------------------------------------------------
function HLR_MakeSpectator(ply, reason)
    if not IsValid(ply) then return end
    if ply.hlr_spectator then
        HLR_Info("[SPECTATOR] %s already spectator, skipping", ply:Nick())
        return
    end
    ply.hlr_spectator = true
    ply.hlr_dnf_pending = false

    -- Cancel DNF timers FIRST so they can't send active=true after we send false
    local uid = ply:UserID()
    timer.Remove("hlr_dnf_grace_" .. uid)
    timer.Remove("hlr_dnf_warn_"  .. uid)

    HLR_Info("[SPECTATOR] %s → spectator (%s) | IsFinished=%s | RaceState=%d",
        ply:Nick(), reason or "?",
        tostring(ply:HLR_IsFinished()), RaceState)

    HLR_RemoveVehicleForPlayer(ply)

    ply:KillSilent()
    HLR_Info("[SPECTATOR] KillSilent called for %s", ply:Nick())

    -- Spectate is applied immediately in PlayerSpawn (which KillSilent triggers),
    -- but we also apply it here with a tiny delay as a safety net.
    timer.Simple(0.2, function()
        if not IsValid(ply) then return end
        ply:Spectate(OBS_MODE_ROAMING)
        ply:StripAll()
        HLR_Info("[SPECTATOR] Spectate(OBS_MODE_ROAMING) applied for %s", ply:Nick())
    end)

    -- Clear DNF HUD on client (timers already killed above so nothing will re-set it)
    net.Start(NET_DNF)
        net.WriteBool(false)
        net.WriteFloat(0)
        net.WriteString("")
    net.Send(ply)

    net.Start(NET_SPECTATE)
        net.WriteBool(true)
        net.WriteString(reason or "")
    net.Send(ply)

    -- Check if all non-spectators have now finished → podium
    timer.Simple(0.5, function()
        local activePlayers = 0
        for _, p in ipairs(player.GetAll()) do
            if not p:HLR_IsFinished() and not p.hlr_spectator then
                activePlayers = activePlayers + 1
            end
        end
        HLR_Info("[SPECTATOR] After DNF of %s: stillRacing=%d", ply:Nick(), activePlayers)
        if activePlayers == 0 and RaceState == RACE_STATE_ACTIVE then
            HLR_Info("[SPECTATOR] All players DNF or finished → going to podium")
            SetRaceState(RACE_STATE_PODIUM)
            timer.Simple(cvar_podiumtime:GetInt(), function()
                HLR_ResetRace()
            end)
        end
    end)
end

function HLR_RemoveSpectator(ply)
    if not IsValid(ply) then return end
    ply.hlr_spectator = false
    ply:UnSpectate()
    timer.Remove("hlr_dnf_grace_" .. ply:UserID())
    timer.Remove("hlr_dnf_warn_"  .. ply:UserID())
    net.Start(NET_SPECTATE)
        net.WriteBool(false)
        net.WriteString("")
    net.Send(ply)
end

------------------------------------------------------------
-- DNF: 30 second grace when simfphys vehicle can't start
------------------------------------------------------------
local DNF_GRACE = 30  -- seconds

function HLR_TriggerDNFGrace(ply, reason)
    if not IsValid(ply) then return end
    if ply.hlr_spectator then return end
    if ply.hlr_dnf_pending then return end  -- already counting down
    if ply:HLR_IsFinished() then return end
    if RaceState ~= RACE_STATE_ACTIVE then return end

    ply.hlr_dnf_pending = true
    HLR_Info("DNF grace started for %s — %s (%ds)", ply:Nick(), reason, DNF_GRACE)

    -- Notify client: start countdown display
    net.Start(NET_DNF)
        net.WriteBool(true)    -- grace active
        net.WriteFloat(DNF_GRACE)
        net.WriteString(reason)
    net.Send(ply)

    local uid     = ply:UserID()
    local endTime = CurTime() + DNF_GRACE

    -- Countdown warning at each second
    timer.Create("hlr_dnf_warn_" .. uid, 1, DNF_GRACE, function()
        if not IsValid(ply) then return end
        local remaining = math.ceil(endTime - CurTime())
        net.Start(NET_DNF)
            net.WriteBool(true)
            net.WriteFloat(remaining)
            net.WriteString(reason)
        net.Send(ply)
    end)

    -- Grace expires → spectator
    timer.Create("hlr_dnf_grace_" .. uid, DNF_GRACE, 1, function()
        if not IsValid(ply) then return end
        if ply:HLR_IsFinished() then
            -- Managed to finish during grace — cancel
            ply.hlr_dnf_pending = false
            net.Start(NET_DNF) net.WriteBool(false) net.WriteFloat(0) net.WriteString("") net.Send(ply)
            return
        end
        ply.hlr_dnf_pending = false
        HLR_MakeSpectator(ply, "DNF — " .. reason)
    end)
end

------------------------------------------------------------
-- SIMFPHYS VEHICLE HEALTH/FUEL MONITOR (runs every 2s during race)
------------------------------------------------------------
hook.Add("Think", "hlr_DNFMonitor", function()
    if RaceState ~= RACE_STATE_ACTIVE then return end

    -- Sample every 2 seconds (not every tick)
    if (HLR_DNF_NEXT_CHECK or 0) > CurTime() then return end
    HLR_DNF_NEXT_CHECK = CurTime() + 2

    for _, ply in ipairs(player.GetAll()) do
        if not IsValid(ply) or ply.hlr_spectator or ply:HLR_IsFinished() then continue end
        if ply.hlr_dnf_pending then continue end

        local veh = HLR_GetPlayerVehicle(ply)
        if not IsValid(veh) then continue end

        -- Only check simfphys vehicles (they have CanStart / GetFuel)
        if not veh.CanStart then continue end

        -- Destroyed (health = 0 and the vehicle's internal destroyed flag)
        if veh.destroyed then
            HLR_TriggerDNFGrace(ply, "vehicle destroyed")
            continue
        end

        -- Engine can't start: health too low OR out of fuel
        if not veh:CanStart() then
            local reason
            if veh:GetCurHealth() <= (veh:GetMaxHealth() * 0.1) then
                reason = "critical damage"
            elseif simfphys and simfphys.Fuel and veh:GetFuel() <= 0 then
                reason = "out of fuel"
            else
                reason = "engine failure"
            end
            HLR_TriggerDNFGrace(ply, reason)
        end
    end
end)

------------------------------------------------------------
-- Cancel DNF grace / spectator state on race reset
------------------------------------------------------------
local _origResetRace = HLR_ResetRace
function HLR_ResetRace()
    for _, ply in ipairs(player.GetAll()) do
        if IsValid(ply) then
            if ply.hlr_spectator then HLR_RemoveSpectator(ply) end
            ply.hlr_dnf_pending = false
            timer.Remove("hlr_dnf_grace_" .. ply:UserID())
            timer.Remove("hlr_dnf_warn_"  .. ply:UserID())
        end
    end
    _origResetRace()
end

------------------------------------------------------------
-- NET: old car select (keep for compatibility)
------------------------------------------------------------
net.Receive(NET_CAR_SELECT, function(len, ply)
    -- legacy: ignored
end)

------------------------------------------------------------
-- ULX COMMANDS
------------------------------------------------------------
if ULib and ulx then
    local function ulxHLRStart(calling_ply)
        HLR_TryStartRace(true)
        ulx.fancyLog(calling_ply, " started the HL Rally race")
    end
    local function ulxHLRReset(calling_ply)
        HLR_ResetRace()
        ulx.fancyLog(calling_ply, " reset the HL Rally race")
    end
    local function ulxHLRDebug(calling_ply, level)
        HLR_DEBUG_LEVEL = math.Clamp(math.floor(level), 0, 3)
        for _, p in ipairs(player.GetAll()) do
            p:SetNWInt("hlr_debug_level", HLR_DEBUG_LEVEL)
        end
        ulx.fancyLog(calling_ply, " set HL Rally debug level to %s", HLR_DEBUG_LEVEL)
    end

    local hlrStartCmd = ulx.command("HL Rally", "ulx hlrstart", ulxHLRStart)
    hlrStartCmd:defaultAccess(ULib.ACCESS_ADMIN)
    hlrStartCmd:help("Start the HL Rally race")

    local hlrResetCmd = ulx.command("HL Rally", "ulx hlrreset", ulxHLRReset)
    hlrResetCmd:defaultAccess(ULib.ACCESS_ADMIN)
    hlrResetCmd:help("Reset the HL Rally race")

    local hlrDebugCmd = ulx.command("HL Rally", "ulx hlrdebug", ulxHLRDebug)
    hlrDebugCmd:addParam{type=ULib.cmds.NumArg, min=0, max=3, hint="level"}
    hlrDebugCmd:defaultAccess(ULib.ACCESS_ADMIN)
    hlrDebugCmd:help("Set HL Rally debug level (0-3)")
end
