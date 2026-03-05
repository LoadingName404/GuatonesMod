-- HL Rally Gamemode for Garry's Mod
-- Port based on hlrally GoldSource mod (decompiled via Ghidra)
-- shared.lua - Constants and shared logic

GM.Name    = "HL Rally"
GM.Author  = "Port by AI - Original by HL Rally Team"
GM.Website = "www.hlrally.net"

------------------------------------------------------------
-- RACE STATE CONSTANTS
-- (mirrors mp_racemode values from hlrally_dll.c)
------------------------------------------------------------
RACE_STATE_WAITING  = 0   -- Waiting for players
RACE_STATE_STARTING = 1   -- Countdown running
RACE_STATE_ACTIVE   = 2   -- Race in progress (mp_racemode == 2)
RACE_STATE_FINISH   = 3   -- Someone finished
RACE_STATE_PODIUM   = 4   -- Podium/scoreboard display

------------------------------------------------------------
-- CAR PHYSICS CONSTANTS
-- (extracted from client_dll.c steer variables)
------------------------------------------------------------
CAR_STEER_DELTA_DEC    = 1.5    -- cl_steer_delta_dec default
CAR_STEER_DELTA_MUL    = 2.0    -- cl_steer_delta_mul default
CAR_STEER_THRESHOLD    = 0.05   -- cl_steer_threshold
CAR_STEER_CENTER_SPEED = 2.5    -- cl_steer_center_speed
CAR_MAX_SPEED          = 600    -- sv_maxspeed equivalent (GMod units/s)
CAR_GRAVITY_SCALE      = 1.0
CAR_MAX_GEARS          = 6

------------------------------------------------------------
-- RACE SETTINGS
------------------------------------------------------------
RACE_MAX_LAPS_DEFAULT  = 3
RACE_COUNTDOWN_TIME    = 5      -- seconds
RACE_PODIUM_TIME       = 15     -- seconds showing results

------------------------------------------------------------
-- NETMESSAGE NAMES
------------------------------------------------------------
NET_RACE_STATE        = "hlr_race_state"
NET_LAP_UPDATE        = "hlr_lap_update"
NET_CHECKPOINT_PASS   = "hlr_checkpoint_pass"
NET_RACE_FINISH       = "hlr_race_finish"
NET_CAR_SELECT        = "hlr_car_select"
NET_DEBUG_MSG         = "hlr_debug_msg"
NET_COUNTDOWN         = "hlr_countdown"
NET_PLAYER_POS        = "hlr_player_pos"
NET_VEHICLE_LIST      = "hlr_vehicle_list"
NET_VEHICLE_SELECT    = "hlr_vehicle_select"
NET_CP_DEBUG          = "hlr_cp_debug"
NET_DNF               = "hlr_dnf"
NET_SPECTATE          = "hlr_spectate"
NET_READY             = "hlr_ready"       -- client→server: player confirms ready

------------------------------------------------------------
-- DEBUG SYSTEM
-- Change HLR_DEBUG_LEVEL here to control verbosity.
-- No convars needed — just edit this number and reload the gamemode.
--
--   0 = off (production)
--   1 = basic    (state changes, checkpoint passes, lap completions)
--   2 = verbose  (entity events, positions, wrong-way checks)
--   3 = physics  (vehicle speed, gear changes, movement vectors)
------------------------------------------------------------
HLR_DEBUG_LEVEL = 0   -- ← change this line to enable debug output

function HLR_Log(level, msg, ...)
    if HLR_DEBUG_LEVEL < level then return end
    local ok, formatted = pcall(string.format, "[HLRally][L" .. level .. "] " .. msg, ...)
    if not ok then
        formatted = "[HLRally][L" .. level .. "] (format error) " .. tostring(msg)
    end
    -- Always print to console on both server and client
    print(formatted)
    -- NOTE: do NOT push debug logs to chat — that causes every message to appear
    -- twice (once from server print, once from client chat.AddText).
    -- Chat is reserved for HLR_HUD_ShowMessage() in cl_hud.lua only.
end

-- Shorthand helpers
function HLR_Info(msg, ...)    HLR_Log(1, msg, ...) end
function HLR_Verbose(msg, ...) HLR_Log(2, msg, ...) end
function HLR_Physics(msg, ...) HLR_Log(3, msg, ...) end

------------------------------------------------------------
-- UTILITY: format lap time as MM:SS.mmm
------------------------------------------------------------
function HLR_FormatTime(secs)
    if not secs or secs <= 0 then return "--:--.---" end
    local minutes = math.floor(secs / 60)
    local seconds = math.floor(secs % 60)
    local millis  = math.floor((secs - math.floor(secs)) * 1000)
    return string.format("%02d:%02d.%03d", minutes, seconds, millis)
end

------------------------------------------------------------
-- PLAYER extension methods (shared)
------------------------------------------------------------
local pmeta = FindMetaTable("Player")

function pmeta:HLR_SetLap(n)
    self:SetNWInt("hlr_lap", n)
end
function pmeta:HLR_GetLap()
    return self:GetNWInt("hlr_lap", 0)
end

function pmeta:HLR_SetCheckpoint(n)
    self:SetNWInt("hlr_checkpoint", n)
end
function pmeta:HLR_GetCheckpoint()
    return self:GetNWInt("hlr_checkpoint", -1)
end

function pmeta:HLR_SetRacePos(n)
    self:SetNWInt("hlr_racepos", n)
end
function pmeta:HLR_GetRacePos()
    return self:GetNWInt("hlr_racepos", 0)
end

function pmeta:HLR_SetBestLap(t)
    self:SetNWFloat("hlr_bestlap", t)
end
function pmeta:HLR_GetBestLap()
    return self:GetNWFloat("hlr_bestlap", 0)
end

function pmeta:HLR_SetCurrentLapTime(t)
    self:SetNWFloat("hlr_curlap", t)
end
function pmeta:HLR_GetCurrentLapTime()
    return self:GetNWFloat("hlr_curlap", 0)
end

function pmeta:HLR_SetCar(carName)
    self:SetNWString("hlr_car", carName)
end
function pmeta:HLR_GetCar()
    return self:GetNWString("hlr_car", "car_default")
end

function pmeta:HLR_SetFinished(b)
    self:SetNWBool("hlr_finished", b)
end
function pmeta:HLR_IsFinished()
    return self:GetNWBool("hlr_finished", false)
end

function pmeta:HLR_SetFinishTime(t)
    self:SetNWFloat("hlr_finishtime", t)
end
function pmeta:HLR_GetFinishTime()
    return self:GetNWFloat("hlr_finishtime", 0)
end

function pmeta:HLR_SetTotalCheckpoints(n)
    self:SetNWInt("hlr_total_checkpoints", n)
end
function pmeta:HLR_GetTotalCheckpoints()
    return self:GetNWInt("hlr_total_checkpoints", 0)
end

------------------------------------------------------------
-- CAR DEFINITIONS
-- In original hlrally, cars were defined in carinfo.txt
-- We re-define them here as Lua tables.
-- Content (models) must be mounted separately.
------------------------------------------------------------
HLR_CARS = {
    car_default = {
        name        = "Default Rally Car",
        model       = "models/hlrally/car_default.mdl", -- placeholder
        maxSpeed    = 600,
        acceleration= 80,
        braking     = 200,
        handling    = 1.0,
        mass        = 800,
        gears       = 5,
        gearRatios  = {3.5, 2.2, 1.6, 1.2, 0.9},
    },
    car_sport = {
        name        = "Sport Car",
        model       = "models/hlrally/car_sport.mdl",
        maxSpeed    = 750,
        acceleration= 110,
        braking     = 250,
        handling    = 0.85,
        mass        = 700,
        gears       = 6,
        gearRatios  = {3.8, 2.5, 1.8, 1.4, 1.0, 0.8},
    },
}

------------------------------------------------------------
-- UTILITY: format lap time as MM:SS.mmm
------------------------------------------------------------
function HLR_FormatTime(secs)
    if not secs or secs <= 0 then return "--:--.---" end
    local minutes = math.floor(secs / 60)
    local seconds = math.floor(secs % 60)
    local millis  = math.floor((secs - math.floor(secs)) * 1000)
    return string.format("%02d:%02d.%03d", minutes, seconds, millis)
end

------------------------------------------------------------
-- PLAYER extension methods (shared)
------------------------------------------------------------
local pmeta = FindMetaTable("Player")

function pmeta:HLR_SetLap(n)
    self:SetNWInt("hlr_lap", n)
end
function pmeta:HLR_GetLap()
    return self:GetNWInt("hlr_lap", 0)
end

function pmeta:HLR_SetCheckpoint(n)
    self:SetNWInt("hlr_checkpoint", n)
end
function pmeta:HLR_GetCheckpoint()
    return self:GetNWInt("hlr_checkpoint", -1)
end

function pmeta:HLR_SetRacePos(n)
    self:SetNWInt("hlr_racepos", n)
end
function pmeta:HLR_GetRacePos()
    return self:GetNWInt("hlr_racepos", 0)
end

function pmeta:HLR_SetBestLap(t)
    self:SetNWFloat("hlr_bestlap", t)
end
function pmeta:HLR_GetBestLap()
    return self:GetNWFloat("hlr_bestlap", 0)
end

function pmeta:HLR_SetCurrentLapTime(t)
    self:SetNWFloat("hlr_curlap", t)
end
function pmeta:HLR_GetCurrentLapTime()
    return self:GetNWFloat("hlr_curlap", 0)
end

function pmeta:HLR_SetCar(carName)
    self:SetNWString("hlr_car", carName)
end
function pmeta:HLR_GetCar()
    return self:GetNWString("hlr_car", "car_default")
end

function pmeta:HLR_SetFinished(b)
    self:SetNWBool("hlr_finished", b)
end
function pmeta:HLR_IsFinished()
    return self:GetNWBool("hlr_finished", false)
end

function pmeta:HLR_SetFinishTime(t)
    self:SetNWFloat("hlr_finishtime", t)
end
function pmeta:HLR_GetFinishTime()
    return self:GetNWFloat("hlr_finishtime", 0)
end

function pmeta:HLR_SetTotalCheckpoints(n)
    self:SetNWInt("hlr_total_checkpoints", n)
end
function pmeta:HLR_GetTotalCheckpoints()
    return self:GetNWInt("hlr_total_checkpoints", 0)
end

------------------------------------------------------------
-- CAR DEFINITIONS
-- In original hlrally, cars were defined in carinfo.txt
-- We re-define them here as Lua tables.
-- Content (models) must be mounted separately.
------------------------------------------------------------
HLR_CARS = {
    car_default = {
        name        = "Default Rally Car",
        model       = "models/hlrally/car_default.mdl", -- placeholder
        maxSpeed    = 600,
        acceleration= 80,
        braking     = 200,
        handling    = 1.0,
        mass        = 800,
        gears       = 5,
        gearRatios  = {3.5, 2.2, 1.6, 1.2, 0.9},  -- from carinfo.txt gearratio concept
    },
    car_sport = {
        name        = "Sport Car",
        model       = "models/hlrally/car_sport.mdl",
        maxSpeed    = 750,
        acceleration= 110,
        braking     = 250,
        handling    = 0.85,
        mass        = 700,
        gears       = 6,
        gearRatios  = {3.8, 2.5, 1.8, 1.4, 1.0, 0.8},
    },
}
