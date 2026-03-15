-- HL Rally Gamemode for Garry's Mod
-- init.lua - Server-side logic

AddCSLuaFile("cl_init.lua")
AddCSLuaFile("shared.lua")
AddCSLuaFile("cl_hud.lua")
AddCSLuaFile("cl_carselect.lua")
AddCSLuaFile("cl_debug.lua")
AddCSLuaFile("cl_categories.lua")

include("shared.lua")
include("mapdata.lua")
include("sv_vehicles.lua")
include("sv_categories.lua")

------------------------------------------------------------
-- NET CHANNELS
------------------------------------------------------------
util.AddNetworkString(NET_RACE_STATE)
util.AddNetworkString(NET_LAP_UPDATE)
util.AddNetworkString("hlr_ghost_state")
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
util.AddNetworkString(NET_DEBUG_CONES)
util.AddNetworkString("hlr_vote_phase")  -- server→clients: first-race vote phase countdown

CreateConVar("hlr_first_vote_time", "20", FCVAR_NOTIFY, "Seconds for category vote before first race car select opens")

-- Client confirmed ready
net.Receive(NET_READY, function(len, ply)
    if RaceState ~= RACE_STATE_WAITING then return end
    -- Block ready during first-race vote phase so no one starts before votes resolve
    if HLR_FirstVoteEnd ~= nil then
        local rem = math.max(0, HLR_FirstVoteEnd - CurTime())
        HLR_Info("[READY] [VOTE-PHASE] %s tried to ready during vote phase (%.1fs left) — ignored",
            ply:Nick(), rem)
        net.Start(NET_DEBUG_MSG)
            net.WriteString(string.format("Espera la votación de categoría (%.0fs)", rem))
            net.WriteEntity(ply)
        net.Send(ply)
        return
    end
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

------------------------------------------------------------
-- DEBUG: cone count snapshot — sent to ALL clients at key moments
------------------------------------------------------------
local function HLR_CountCones()
    local n = 0
    for _, e in ipairs(ents.GetAll()) do
        if IsValid(e) and e.HLR_CPCone then n = n + 1 end
    end
    return n
end

function HLR_BroadcastConeCount(context)
    if HLR_DEBUG_LEVEL < 1 then return end
    local count = HLR_CountCones()
    HLR_Info("[CONE] count=%d  ctx=%s", count, context or "?")
    net.Start(NET_DEBUG_CONES)
        net.WriteInt(count, 8)
        net.WriteString(context or "")
    net.Broadcast()
end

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
    HLR_Info("[LOBBY] Player joining: %s | VotePhaseActive=%s | t=%.2f",
        ply:Nick(), tostring(HLR_FirstVoteEnd ~= nil), CurTime())

    if HLR_FirstVoteEnd then
        -- Vote phase active: send hlr_vote_phase to this player FIRST (same frame),
        -- THEN send hlr_lobby_status slightly later.  This guarantees the client sets
        -- HLR_VOTE_PHASE_REMAINING > 0 before lobby_status triggers the car-select check.
        local rem   = math.max(0, HLR_FirstVoteEnd - CurTime())
        local total = GetConVar("hlr_first_vote_time"):GetInt()
        HLR_Info("[VOTE-PHASE] Sending vote_phase first (%.1fs rem) to %s, lobby_status after 0.15s",
            rem, ply:Nick())
        net.Start("hlr_vote_phase")
            net.WriteFloat(rem)
            net.WriteFloat(total)
        net.Send(ply)
        -- Small delay so client processes vote_phase before lobby_status
        timer.Simple(0.15, function()
            if IsValid(ply) then
                HLR_Info("[VOTE-PHASE] Now sending delayed lobby_status to %s", ply:Nick())
                BroadcastLobbyStatus()
            end
        end)
    else
        BroadcastLobbyStatus()
    end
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

    -- Reset stale per-player crossing state in every checkpoint entity.
    -- Without this, _crossed=true and _prevLocalX from race 1 carry over into race 2,
    -- causing CP0 to be permanently blocked (player spawns inside the gate, never exits,
    -- so the "outside gate → set nil" branch never runs).
    for _, cpEnt in ipairs(CheckpointEnts) do
        if IsValid(cpEnt) then
            cpEnt._prevLocalX = {}
            cpEnt._crossed    = {}
            cpEnt._cooldown   = {}
        end
    end
    HLR_Info("[CPFIX] Reset crossing state on %d checkpoint entities for new race", #CheckpointEnts)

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
    local conesBefore = HLR_CountCones()
    HLR_Info("[CONE] HLR_ResetRace: removing %d cones", conesBefore)
    HLR_BroadcastConeCount("before_reset_remove")
    for _, ent in ipairs(ents.GetAll()) do
        if IsValid(ent) and ent.HLR_CPCone then ent:Remove() end
    end
    HLR_BroadcastConeCount("after_reset_remove")
    -- Checkpoint entities survive the reset — respawn their cones on the next tick
    -- (timer.Simple(0) ensures Remove() above has been fully processed first)
    timer.Simple(0, function()
        local respawned = 0
        for _, cpEnt in ipairs(CheckpointEnts) do
            if IsValid(cpEnt) then
                cpEnt:SpawnCones()
                respawned = respawned + 1
            end
        end
        HLR_Info("[CONE] Respawned cones on %d checkpoint entities", respawned)
        HLR_BroadcastConeCount("after_cone_respawn")
    end)

    for _, ply in ipairs(player.GetAll()) do
        ply:HLR_SetLap(0)
        ply:HLR_SetCheckpoint(-1)
        ply:HLR_SetFinished(false)
        ply:HLR_SetBestLap(0)
        ply:HLR_SetCurrentLapTime(0)
        ply.hlr_respawn_grace_until = nil
        ply.hlr_reseating           = nil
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

    -- First-race vote phase: give players time to vote for a category
    -- before car select opens (so the vehicle list is properly filtered).
    local voteTime = math.max(5, GetConVar("hlr_first_vote_time"):GetInt())
    HLR_FirstVoteEnd = CurTime() + voteTime
    HLR_Info("[VOTE-PHASE] First vote phase started: %d seconds", voteTime)

    -- Broadcast remaining seconds every second so clients can show a countdown.
    -- Guard against nil: timer.Simple below sets HLR_FirstVoteEnd=nil at the same time
    -- the last tick fires, causing an arithmetic-on-nil error without the guard.
    timer.Create("hlr_first_vote_tick", 1, voteTime, function()
        local rem = HLR_FirstVoteEnd and math.max(0, HLR_FirstVoteEnd - CurTime()) or 0
        HLR_Info("[VOTE-PHASE] Tick: %.1fs remaining (sending to %d clients)", rem, #player.GetAll())
        net.Start("hlr_vote_phase")
            net.WriteFloat(rem)
            net.WriteFloat(voteTime)
        net.Broadcast()
    end)

    -- When the vote phase ends: resolve votes then signal clients to open car select.
    -- Remove tick timer BEFORE setting HLR_FirstVoteEnd=nil to avoid the nil race.
    timer.Simple(voteTime, function()
        timer.Remove("hlr_first_vote_tick")   -- prevent last tick from running after nil
        HLR_FirstVoteEnd = nil
        HLR_Info("[VOTE-PHASE] Vote phase ended — resolving votes and opening car select on clients")
        if HLR_ResolveVote then HLR_ResolveVote() end
        net.Start("hlr_vote_phase")
            net.WriteFloat(0)
            net.WriteFloat(voteTime)
        net.Broadcast()
        HLR_Info("[VOTE-PHASE] hlr_vote_phase(0) broadcast sent to %d clients", #player.GetAll())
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
                HLR_Info("[SPAWN] Spectate(OBS_MODE_ROAMING) applied for %s", ply:Nick())
            end
        end)
        return
    end

    -- Active race + non-spectator: PlayerSpawn firing here is unexpected. It can happen
    -- because GMod's UnSpectate() or EnterVehicle() internally calls Spawn() on a
    -- previously-dead player. If the player has a vehicle, re-seat them so they don't
    -- end up as a walking character on the map during the race.
    if RaceState == RACE_STATE_ACTIVE and not ply.hlr_reseating then
        local veh = HLR_GetPlayerVehicle(ply)
        if IsValid(veh) then
            HLR_Info("[SPAWN] Unexpected spawn during ACTIVE race for %s — queuing re-seat", ply:Nick())
            timer.Simple(0.1, function()
                if not IsValid(ply) or not IsValid(veh) or ply.hlr_spectator then return end
                ply.hlr_reseating = true
                if IsValid(veh.DriverSeat) then
                    ply:EnterVehicle(veh.DriverSeat)
                    HLR_Info("[SPAWN] Re-seated %s in vehicle", ply:Nick())
                else
                    -- DriverSeat not ready yet — try again after simfphys finishes init
                    timer.Simple(0.6, function()
                        if not IsValid(ply) or not IsValid(veh) or ply.hlr_spectator then return end
                        if IsValid(veh.DriverSeat) then
                            ply:EnterVehicle(veh.DriverSeat)
                            HLR_Info("[SPAWN] Re-seated %s (delayed)", ply:Nick())
                        else
                            HLR_Info("[SPAWN] WARNING: could not re-seat %s — DriverSeat still invalid", ply:Nick())
                        end
                    end)
                end
                -- Clear the guard flag after 1s so future legitimate spawns can re-seat too
                timer.Simple(1, function() if IsValid(ply) then ply.hlr_reseating = false end end)
            end)
        end
    end
end

-- Returns a spawn position for ply.
-- Searches hlr_playerspawn entities (spawned from TXT) first,
-- then falls back to hlr_startline, then world origin.
-- If there are more players than spawn slots, overflow players are stacked at the
-- last slot and flagged as ply.hlr_ghost = true so sv_vehicles can apply ghost mode.
function HLR_GetSpawnPosFor(ply)
    local spawns = ents.FindByClass("hlr_playerspawn")
    if #spawns > 0 then
        -- Sort by spawn index so grid order is consistent
        table.sort(spawns, function(a,b)
            return (a.SpawnIndex or 0) < (b.SpawnIndex or 0)
        end)
        local idx = (table.KeyFromValue(player.GetAll(), ply) or 1)

        if idx <= #spawns then
            -- Player has a dedicated grid slot
            ply.hlr_ghost = false
            local slot = spawns[idx]
            if IsValid(slot) then
                local pos = slot:GetPos() + Vector(0, 0, 10)
                local ang = slot:GetAngles()
                HLR_Info("[SPAWNPOS] %s → slot=%d/%d | ang=P%.1f Y%.1f R%.1f | pos=%s",
                    ply:Nick(), idx, #spawns, ang.p, ang.y, ang.r, tostring(pos))
                return pos, ang
            end
        else
            -- Overflow: no free slot — stack at the last grid position and go ghost
            ply.hlr_ghost = true
            local lastSlot = spawns[#spawns]
            if IsValid(lastSlot) then
                HLR_Info("[GHOST] %s has no spawn slot (%d players, %d slots) — ghost mode at last grid position",
                    ply:Nick(), idx, #spawns)
                return lastSlot:GetPos() + Vector(0, 0, 10), lastSlot:GetAngles()
            end
        end
    end

    ply.hlr_ghost = false
    local startlines = ents.FindByClass("hlr_startline")
    if #startlines > 0 then
        local pos = startlines[1]:GetPos() + Vector(0, 0, 10)
        local ang = startlines[1]:GetAngles()
        HLR_Info("[SPAWNPOS] %s → using startline (no spawn entities) | ang=P%.1f Y%.1f R%.1f",
            ply:Nick(), ang.p, ang.y, ang.r)
        return pos, ang
    end

    HLR_Info("[SPAWNPOS] %s → FALLBACK Vector(0,0,64) Angle(0,0,0) — no spawns or startlines!", ply:Nick())
    return Vector(0, 0, 64), Angle(0, 0, 0)
end

------------------------------------------------------------
-- SIMFPHYS INPUT — critical for acceleration, brakes, lights, gear
-- Simfphys uses GMod's numpad system for all vehicle inputs.
-- Without these two hooks the player can sit in the car but nothing works.
------------------------------------------------------------
function GM:PlayerButtonDown(ply, btn)
    -- Block all inputs for spectators to prevent accidental un-spectate via mouse clicks.
    -- GMod's roaming observer mode can react to MOUSE1/MOUSE2 and trigger a respawn.
    if ply.hlr_spectator then
        -- Still allow numpad for spectator camera if ever needed, but block attack buttons.
        if btn == MOUSE_LEFT or btn == MOUSE_RIGHT or btn == KEY_SPACE then
            return
        end
    end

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

    -- Respawn at the CP gate position. Trace down to find the ground below the gate center.
    -- (The old logic searched for the nearest hlr_playerspawn, but those only exist at
    -- the start grid — so every mid-race R-press sent the player back to the start line.)
    local pos, ang
    if IsValid(cpEnt) then
        local cpPos = cpEnt:GetPos()
        local tr = util.TraceLine({
            start  = cpPos + Vector(0, 0, 300),
            endpos = cpPos - Vector(0, 0, 400),
            mask   = MASK_SOLID_BRUSHONLY,
        })
        pos = (tr.Hit and tr.HitPos or cpPos) + Vector(0, 0, 20)
        ang = cpEnt:GetAngles()
        ang.p = 0
        ang.r = 0
        HLR_Info("[RESPAWN] Using CP%d gate position at %s (trace hit=%s)",
            cpIndex, tostring(pos), tostring(tr.Hit))
    end

    if not pos then
        pos, ang = HLR_GetSpawnPosFor(ply)
        HLR_Info("[RESPAWN] No cpEnt — falling back to HLR_GetSpawnPosFor: %s", tostring(pos))
    end

    if HLR_DEBUG_LEVEL >= 1 then
        local veh = HLR_GetPlayerVehicle(ply)
        -- Determine why cpEnt was nil (for Bug 2 diagnosis)
        local fallbackReason = "ok"
        if not IsValid(cpEnt) then
            if cpIndex < 0 then
                fallbackReason = "cpIndex<0 (no CP passed yet)"
            elseif not CheckpointEnts[cpIndex + 1] then
                fallbackReason = "CheckpointEnts[" .. (cpIndex+1) .. "]=nil (totalCPs=" .. #CheckpointEnts .. ")"
            else
                fallbackReason = "cpEnt invalid entity"
            end
        end
        net.Start("hlr_debug_respawn")
            net.WriteInt(cpIndex, 8)
            net.WriteVector(pos)
            net.WriteAngle(ang)
            net.WriteString(IsValid(veh) and veh:GetClass() or "NONE")
            -- Extended fields (Bug 2 diagnosis):
            net.WriteBool(IsValid(cpEnt))
            net.WriteInt(#CheckpointEnts, 8)
            net.WriteString(fallbackReason)
        net.Send(ply)
        HLR_Info("[RESPAWN] cpEntFound=%s totalCPEnts=%d fallbackReason='%s'",
            tostring(IsValid(cpEnt)), #CheckpointEnts, fallbackReason)
    end

    -- Remove the existing vehicle and spawn a fresh one at the target position.
    -- This avoids physics explosions from detached wheels snapping back or
    -- carrying over the vehicle's previous velocity.
    HLR_Info("[RESPAWN] Despawning old vehicle and spawning fresh one for %s", ply:Nick())
    HLR_SpawnVehicleForPlayer(ply, pos, ang)

    -- Grant 8s of DNF immunity. Newly spawned simfphys vehicles report CanStart()=false
    -- for ~1-2s during initialization, which would otherwise immediately fire a false
    -- "critical damage" DNF grace. Also covers the brief on-foot period before SeatInSimfphys.
    ply.hlr_respawn_grace_until = CurTime() + 8
    ply.hlr_dnf_pending = false  -- cancel any ongoing DNF countdown from before the respawn
    HLR_Info("[RESPAWN] Granted 8s DNF immunity for %s", ply:Nick())
    -- Clear any visible DNF countdown on the client
    net.Start(NET_DNF)
        net.WriteBool(false)
        net.WriteFloat(0)
        net.WriteString("")
    net.Send(ply)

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
        -- StripAll is only valid on alive, fully-spawned players.
        -- After Spectate() the player is no longer alive, so skip it.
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

        -- Skip DNF check during the grace window after an R-respawn.
        -- Newly spawned simfphys vehicles have CanStart()=false for ~1-2s during init,
        -- which would otherwise immediately trigger "critical damage" DNF.
        if (ply.hlr_respawn_grace_until or 0) > CurTime() then continue end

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
    -- Resolve category vote before resetting so HLR_ActiveCategory is ready for the lobby
    if HLR_ResolveVote then HLR_ResolveVote() end

    for _, ply in ipairs(player.GetAll()) do
        if IsValid(ply) then
            if ply.hlr_spectator then HLR_RemoveSpectator(ply) end
            ply.hlr_dnf_pending = false
            ply.hlr_ghost       = false
            timer.Remove("hlr_dnf_grace_" .. ply:UserID())
            timer.Remove("hlr_dnf_warn_"  .. ply:UserID())
            timer.Remove("hlr_ghost_"     .. ply:UserID())
        end
    end
    _origResetRace()
end

------------------------------------------------------------
-- Bug 3 diagnostic: ShouldPlayerSpawn fires BEFORE PlayerSpawn.
-- Lets us see whether GMod is about to respawn a spectator on SPACE press.
------------------------------------------------------------
hook.Add("ShouldPlayerSpawn", "hlr_dbg_shouldspawn", function(ply)
    HLR_Info("[SPAWN_GUARD] ShouldPlayerSpawn: %s | hlr_spectator=%s | alive=%s | movetype=%d | RaceState=%d",
        ply:Nick(), tostring(ply.hlr_spectator), tostring(ply:Alive()), ply:GetMoveType(), RaceState)
    -- Block SPACE-respawn for spectators. Without this, GMod briefly spawns them as
    -- a walking player (MOVETYPE_WALK) before the next-tick Spectate() call fires,
    -- which lets them pass through checkpoint trigger volumes.
    -- HLR_MakeSpectator's own timer.Simple(0.2) re-applies Spectate regardless.
    if ply.hlr_spectator then
        HLR_Info("[SPAWN_GUARD] Blocked spawn for spectator %s", ply:Nick())
        return false
    end
end)

------------------------------------------------------------
-- DEBUG DUMP: `hlr_debugdump` in server console / rcon
-- Prints a complete state snapshot to help diagnose the 3 bugs.
------------------------------------------------------------
concommand.Add("hlr_debugdump", function(ply, cmd, args)
    local function P(s) print(s) end
    P("=== HLRally DebugDump ===")
    P(string.format("  RaceState     = %d", RaceState))
    P(string.format("  TotalCPs      = %d  (#CheckpointEnts=%d)", TotalCheckpoints, #CheckpointEnts))
    P(string.format("  HLR_DEBUG_LEVEL = %d", HLR_DEBUG_LEVEL))

    -- Bug 1: cones
    local coneCount = HLR_CountCones()
    P(string.format("  Cones alive   = %d", coneCount))
    for i, cpEnt in ipairs(CheckpointEnts) do
        local cpCones = 0
        local cpIdx = IsValid(cpEnt) and (cpEnt.CheckpointIndex or "?") or "INVALID"
        for _, e in ipairs(ents.GetAll()) do
            if IsValid(e) and e.HLR_CPCone and e:GetNWInt("hlr_cp_index", -1) == (IsValid(cpEnt) and cpEnt.CheckpointIndex or -99) then
                cpCones = cpCones + 1
            end
        end
        P(string.format("    CheckpointEnts[%d]: cpIdx=%s  valid=%s  cones=%d", i, tostring(cpIdx), tostring(IsValid(cpEnt)), cpCones))
    end

    -- Bug 2: player checkpoint state
    for _, p in ipairs(player.GetAll()) do
        local cpI   = p:HLR_GetCheckpoint()
        local cpEnt = CheckpointEnts[cpI + 1]
        P(string.format("  Player '%s': cpIndex=%d  CheckpointEnts[%d]=%s  spectator=%s  finished=%s",
            p:Nick(), cpI, cpI+1, IsValid(cpEnt) and "valid" or "NIL",
            tostring(p.hlr_spectator), tostring(p:HLR_IsFinished())))
    end

    -- Bug 3: spectator state per player
    for _, p in ipairs(player.GetAll()) do
        P(string.format("  Player '%s': movetype=%d  alive=%s  hlr_spectator=%s  obsMode=%d",
            p:Nick(), p:GetMoveType(), tostring(p:Alive()),
            tostring(p.hlr_spectator), p:GetObserverMode()))
    end
    P("=== End DebugDump ===")
end)

------------------------------------------------------------
-- DEBUG DUMP 2: `hlr_cpstate` — dumps internal per-player state of every
-- checkpoint entity.  This is the only way to diagnose the race-2 bug where
-- _prevLocalX / _crossed carry over stale values from race 1.
--
-- Run from server console OR type !cpstate in chat (admin).
-- Also callable mid-race or between races to compare before/after.
------------------------------------------------------------
local function HLR_DumpCPState(recipient)
    -- recipient = player to also ChatPrint to, or nil for console-only
    local function P(s)
        print(s)
        if IsValid(recipient) then recipient:ChatPrint(s) end
    end

    local raceNames = {"WAITING","STARTING","ACTIVE","FINISH","PODIUM"}
    P("=== hlr_cpstate dump ===")
    P(string.format("  RaceState=%d (%s)  TotalCPs=%d  #CheckpointEnts=%d",
        RaceState, raceNames[RaceState+1] or "?", TotalCheckpoints, #CheckpointEnts))

    -- Build UID→name map for readability
    local uidName = {}
    for _, p in ipairs(player.GetAll()) do
        uidName[p:UserID()] = p:Nick()
    end

    for i, cpEnt in ipairs(CheckpointEnts) do
        if not IsValid(cpEnt) then
            P(string.format("  [CP%d] INVALID ENTITY", i-1))
        else
            P(string.format("  [CP%d] pos=%s  valid=YES", cpEnt.CheckpointIndex or (i-1), tostring(cpEnt:GetPos())))

            -- _prevLocalX: last known local-X sign per player — if non-nil between races,
            -- race-2 start can trigger a phantom sign-change crossing.
            local prevX = cpEnt._prevLocalX or {}
            local crossed = cpEnt._crossed or {}
            local cooldown = cpEnt._cooldown or {}

            local allUIDs = {}
            for uid in pairs(prevX)   do allUIDs[uid] = true end
            for uid in pairs(crossed)  do allUIDs[uid] = true end
            for uid in pairs(cooldown) do allUIDs[uid] = true end

            if next(allUIDs) == nil then
                P("    (no per-player state — clean)")
            else
                for uid in pairs(allUIDs) do
                    local name = uidName[uid] or ("UID:"..uid)
                    local px   = prevX[uid]
                    local cr   = crossed[uid]
                    local cd   = cooldown[uid]
                    local cdStr = cd and string.format("%.1fs left", cd - CurTime()) or "nil"
                    -- Flag stale prevLocalX: if it's non-nil while RaceState==WAITING,
                    -- that's exactly the data that will cause a phantom crossing in race 2.
                    local staleWarn = (px ~= nil and RaceState == RACE_STATE_WAITING) and " ← STALE (race-2 bug!)" or ""
                    P(string.format("    %s: prevLocalX=%-8s  crossed=%-5s  cooldown=%s%s",
                        name,
                        px ~= nil and string.format("%.1f", px) or "nil",
                        tostring(cr),
                        cdStr,
                        staleWarn))
                end
            end
        end
    end

    -- Also show each player's current checkpoint progression for context
    P("  --- player progression ---")
    for _, p in ipairs(player.GetAll()) do
        P(string.format("  %s: lap=%d  cp=%d/%d  finished=%s  spectator=%s",
            p:Nick(),
            p:HLR_GetLap(),
            p:HLR_GetCheckpoint(),
            TotalCheckpoints - 1,
            tostring(p:HLR_IsFinished()),
            tostring(p.hlr_spectator)))
    end
    P("=== end hlr_cpstate ===")
end

concommand.Add("hlr_cpstate", function(ply, cmd, args)
    if IsValid(ply) and not ply:IsAdmin() then
        ply:ChatPrint("[HLRally] Admin only.")
        return
    end
    HLR_DumpCPState(IsValid(ply) and ply or nil)
end)

-- Also expose via chat command so it can be run from inside a vehicle
local _origPlayerSay = GM and GM.PlayerSay
hook.Add("PlayerSay", "hlr_cpstate_chat", function(ply, text)
    if text == "!cpstate" then
        if not ply:IsAdmin() then ply:ChatPrint("[HLRally] Admin only.") return "" end
        HLR_DumpCPState(ply)
        return ""
    end
end)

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
