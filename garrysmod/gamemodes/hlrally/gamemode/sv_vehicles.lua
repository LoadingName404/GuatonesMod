-- HL Rally - sv_vehicles.lua (SERVER only)
-- Spawns and manages simfphys vehicles (gmod_sent_vehicle_fphysics_base).
-- Falls back to native HL2 prop_vehicle_jeep when simfphys is not installed.
--
-- HOW SIMFPHYS SPAWN WORKS (from reading spawner.lua + base_functions.lua):
--   1. simfphys.SpawnVehicle(ply, pos, ang, Model, Class, VName, VTable) creates the entity
--   2. VTable.Members is table.Merged into the entity after Spawn()
--   3. InitializeVehicle() runs at +0.1s, creates DriverSeat (prop_vehicle_prisoner_pod)
--   4. SetupVehicle() runs at +0.15+0.1+0.01s ≈ +0.4s total, enables physics
--   5. Player enters via ply:EnterVehicle(veh.DriverSeat)  [NOT the car entity itself]
-- Speed: veh:GetVelocity():Length() * 0.09144 = km/h  (matches simfphys hud.lua line 179)

------------------------------------------------------------
-- SIMFPHYS DETECTION
------------------------------------------------------------
local function SimfphysAvailable()
    -- simfphys registers its global table in lua/autorun/simfphys_init.lua
    -- The entity class only exists if the addon is mounted
    return istable(simfphys) and scripted_ents.IsBasedOn ~= nil
        and scripted_ents.Get("gmod_sent_vehicle_fphysics_base") ~= nil
end

------------------------------------------------------------
-- VEHICLE REGISTRY
------------------------------------------------------------

-- Returns the raw simfphys list (key → {Name, Model, Class, Members, ...})
local function GetSimfphysList()
    if not SimfphysAvailable() then return {} end
    return list.Get("simfphys_vehicles") or {}
end

-- Returns sorted array of {key, name, model} — only entries whose model file exists
function HLR_GetVehicleMenuList()
    local sfList = GetSimfphysList()
    local out = {}
    for key, data in pairs(sfList) do
        if data.Model and file.Exists(data.Model, "GAME") then
            table.insert(out, { key = key, name = data.Name or key, model = data.Model })
        end
    end
    table.sort(out, function(a, b) return a.name < b.name end)

    -- If simfphys has no vehicles (addon missing or no packs), show HL2 fallbacks
    if #out == 0 then
        out = {
            { key = "_hl2_jeep",   name = "HL2 Jeep (no simfphys)",   model = "models/buggy.mdl"   },
            { key = "_hl2_jalopy", name = "HL2 Jalopy (no simfphys)", model = "models/vehicle.mdl" },
        }
    end
    return out
end

-- Find a vehicle data table by key
local function FindVehicle(key)
    if not key or key == "" then return nil end
    -- Simfphys vehicle?
    local sfList = GetSimfphysList()
    if sfList[key] then return sfList[key], false end
    -- HL2 fallback?
    if key == "_hl2_jeep"   then return { _isFallback=true, model="models/buggy.mdl",   script="scripts/vehicles/jeep_test.txt" }, true end
    if key == "_hl2_jalopy" then return { _isFallback=true, model="models/vehicle.mdl", script="scripts/vehicles/jalopy.txt"    }, true end
    return nil, false
end

-- Default: first available vehicle
local function DefaultVehicleKey()
    local list = HLR_GetVehicleMenuList()
    return #list > 0 and list[1].key or "_hl2_jeep"
end

------------------------------------------------------------
-- PLAYER → VEHICLE MAP
------------------------------------------------------------
local PlayerVehicles = {}   -- ply  → car entity (gmod_sent_vehicle_fphysics_base OR prop_vehicle_jeep)

function HLR_GetPlayerVehicle(ply)
    local v = PlayerVehicles[ply]
    return IsValid(v) and v or nil
end

local function RemovePlayerVehicle(ply)
    local v = PlayerVehicles[ply]
    if IsValid(v) then
        if ply:InVehicle() then ply:ExitVehicle() end
        v:Remove()
    end
    PlayerVehicles[ply] = nil
end

------------------------------------------------------------
-- SPAWN — SIMFPHYS PATH
-- Mirrors exactly what SpawnSimfphysVehicle() in spawner.lua does,
-- minus the undo/cleanup (we manage that ourselves).
------------------------------------------------------------
local function SpawnSimfphys(ply, pos, ang, vKey, vData)
    -- simfphys.SpawnVehicle calls gamemode.Call("PlayerSpawnVehicle") — we bypass
    -- that check because hlrally manages spawn permissions itself.
    -- So we call the internal API directly (same as simfphys.SpawnVehicleSimple but with owner).

    local ent = ents.Create("gmod_sent_vehicle_fphysics_base")
    if not IsValid(ent) then return nil end

    ent:SetModel(vData.Model)
    ent:SetPos(pos)
    ent:SetAngles(ang)
    ent:Spawn()
    ent:Activate()

    -- CRITICAL: must be set BEFORE SetSpawn_List / table.Merge so simfphys
    -- reads Members correctly during InitializeVehicle()
    ent.VehicleName  = vKey
    ent.VehicleTable = vData
    ent.EntityOwner  = ply

    if ent.SetSpawn_List then ent:SetSpawn_List(vKey) end

    if vData.Members then
        table.Merge(ent, vData.Members)

        -- Apply networked physics params (mirrors SpawnVehicle in base_functions.lua lines 295-330)
        if ent.SetEngineSoundPreset  then ent:SetEngineSoundPreset(ent.EngineSoundPreset) end
        if ent.SetMaxTorque          then ent:SetMaxTorque(ent.PeakTorque) end
        if ent.SetDifferentialGear   then ent:SetDifferentialGear(ent.DifferentialGear) end
        if ent.SetSteerSpeed         then ent:SetSteerSpeed(ent.TurnSpeed) end
        if ent.SetFastSteerConeFadeSpeed then ent:SetFastSteerConeFadeSpeed(ent.SteeringFadeFastSpeed) end
        if ent.SetFastSteerAngle     then ent:SetFastSteerAngle(ent.FastSteeringAngle) end
        if ent.SetEfficiency         then ent:SetEfficiency(ent.Efficiency) end
        if ent.SetMaxTraction        then ent:SetMaxTraction(ent.MaxGrip) end
        if ent.SetTractionBias       then ent:SetTractionBias(ent.GripOffset / math.max(ent.MaxGrip, 1)) end
        if ent.SetPowerDistribution  then ent:SetPowerDistribution(ent.PowerBias) end
        if ent.SetBackFire           then ent:SetBackFire(ent.Backfire or false) end
        if ent.SetIdleRPM            then ent:SetIdleRPM(ent.IdleRPM) end
        if ent.SetLimitRPM           then ent:SetLimitRPM(ent.LimitRPM) end
        if ent.SetRevlimiter         then ent:SetRevlimiter(ent.Revlimiter or false) end
        if ent.SetPowerBandEnd       then ent:SetPowerBandEnd(ent.PowerbandEnd) end
        if ent.SetPowerBandStart     then ent:SetPowerBandStart(ent.PowerbandStart) end
        if ent.SetTurboCharged       then ent:SetTurboCharged(ent.Turbocharged or false) end
        if ent.SetSuperCharged       then ent:SetSuperCharged(ent.Supercharged or false) end
        if ent.SetBrakePower         then ent:SetBrakePower(ent.BrakePower) end
        if ent.SetLights_List        then ent:SetLights_List(ent.LightsTable or "no_lights") end
    end

    ent.HLR_Owner     = ply
    ent.HLR_IsRaceCar = true
    simfphys.SetOwner(ply, ent)

    return ent
end

-- Poll until DriverSeat exists, then seat the player
local function SeatInSimfphys(ply, veh)
    local tries = 0
    local function Try()
        if not IsValid(ply) or not IsValid(veh) then return end
        tries = tries + 1
        if IsValid(veh.DriverSeat) then
            ply:EnterVehicle(veh.DriverSeat)
            HLR_Verbose("Seated %s in simfphys vehicle (try %d)", ply:Nick(), tries)
        elseif tries < 30 then
            timer.Simple(0.1, Try)
        else
            HLR_Info("WARNING: could not seat %s after %d attempts", ply:Nick(), tries)
        end
    end
    timer.Simple(0.5, Try)
end

------------------------------------------------------------
-- SPAWN — NATIVE HL2 FALLBACK
------------------------------------------------------------
local function SpawnFallback(ply, pos, ang, vData)
    local veh = ents.Create("prop_vehicle_jeep")
    if not IsValid(veh) then return nil end

    veh:SetModel(vData.model)
    veh:SetKeyValue("vehiclescript", vData.script)
    veh:SetKeyValue("limitview", "0")
    veh:SetKeyValue("StartOn", "1")
    veh:SetPos(pos)
    veh:SetAngles(ang)
    veh.HLR_Owner     = ply
    veh.HLR_IsRaceCar = true
    veh:Spawn()
    veh:Activate()
    veh:SetThirdPersonMode(true)
    veh:SetCameraDistance(160)

    timer.Simple(0.2, function()
        if IsValid(ply) and IsValid(veh) then ply:EnterVehicle(veh) end
    end)
    return veh
end

------------------------------------------------------------
-- PUBLIC API
------------------------------------------------------------

-- Spawn or re-spawn a vehicle for a player at pos/ang
function HLR_SpawnVehicleForPlayer(ply, pos, ang)
    RemovePlayerVehicle(ply)

    local key      = ply:GetNWString("hlr_vehicle_key", "")
    if key == "" then key = DefaultVehicleKey() end

    local vData, isFallback = FindVehicle(key)
    if not vData then
        -- Unknown key — default
        key      = DefaultVehicleKey()
        vData, isFallback = FindVehicle(key)
    end

    -- Height offset: lift above floor so it doesn't clip
    local zOff  = 30
    if vData and not isFallback and vData.Members then
        zOff = math.max((vData.Members.FrontHeight or 10) * 2 + 10, 20)
    end
    local spawnPos = pos + Vector(0, 0, zOff)

    local veh
    if isFallback or not SimfphysAvailable() then
        veh = SpawnFallback(ply, spawnPos, ang, vData)
        HLR_Info("Spawned FALLBACK vehicle for %s [%s]", ply:Nick(), key)
    else
        veh = SpawnSimfphys(ply, spawnPos, ang, key, vData)
        if IsValid(veh) then
            SeatInSimfphys(ply, veh)
            HLR_Info("Spawned simfphys vehicle for %s [%s - %s]", ply:Nick(), key, vData.Name or "?")
        else
            -- simfphys entity creation failed — fallback
            local fb = { model="models/buggy.mdl", script="scripts/vehicles/jeep_test.txt" }
            veh = SpawnFallback(ply, spawnPos, ang, fb)
            HLR_Info("simfphys spawn failed for %s, used fallback", ply:Nick())
        end
    end

    if IsValid(veh) then
        PlayerVehicles[ply] = veh
    end
    return veh
end

-- Teleport existing vehicle to a new position (respawn at checkpoint)
function HLR_TeleportPlayerVehicle(ply, pos, ang)
    local veh = HLR_GetPlayerVehicle(ply)
    if not IsValid(veh) then
        HLR_SpawnVehicleForPlayer(ply, pos, ang)
        return
    end

    local newPos = pos + Vector(0, 0, 50)
    local phys   = veh:GetPhysicsObject()

    if IsValid(phys) then
        phys:EnableMotion(true)
        phys:Wake()
        phys:SetVelocity(Vector(0, 0, 0))
        phys:SetAngleVelocity(Vector(0, 0, 0))
    end

    veh:SetPos(newPos)
    veh:SetAngles(ang)

    -- Simfphys: also reset wheel velocities
    if veh.Wheels then
        for _, w in pairs(veh.Wheels) do
            if IsValid(w) then
                local wp = w:GetPhysicsObject()
                if IsValid(wp) then
                    wp:SetVelocity(Vector(0,0,0))
                    wp:SetAngleVelocity(Vector(0,0,0))
                    wp:Wake()
                end
            end
        end
    end

    if IsValid(phys) then phys:Wake() end
    HLR_Verbose("Teleported %s to %s", ply:Nick(), tostring(newPos))
end

function HLR_FreezePlayerVehicle(ply)
    local veh = HLR_GetPlayerVehicle(ply)
    if not IsValid(veh) then
        HLR_Info("[FREEZE] FreezePlayerVehicle called for %s but no vehicle found!", ply:Nick())
        return
    end

    veh.HLR_Frozen = true

    -- Notify client immediately
    net.Start("hlr_debug_freeze")
        net.WriteBool(true)
        net.WriteString("FreezePlayerVehicle called")
        net.WriteBool(IsValid(veh))
    net.Send(ply)

    local function ApplyFreeze()
        if not IsValid(ply) or not IsValid(veh) then return end
        if not veh.HLR_Frozen then return end
        local phys = veh:GetPhysicsObject()
        if IsValid(phys) then phys:EnableMotion(false) end
        if veh.SetActive then veh:SetActive(false) end
        HLR_Verbose("[FREEZE] Applied to %s (phys=%s)", ply:Nick(), tostring(IsValid(phys)))
    end

    ApplyFreeze()
    timer.Simple(0.65, ApplyFreeze)
    timer.Simple(1.2,  ApplyFreeze)
end

function HLR_UnfreezePlayerVehicle(ply)
    local veh = HLR_GetPlayerVehicle(ply)
    if not IsValid(veh) then
        HLR_Info("[FREEZE] UnfreezePlayerVehicle called for %s but no vehicle found!", ply:Nick())
        -- Still send notification so client debug panel sees it
        if IsValid(ply) then
            net.Start("hlr_debug_freeze")
                net.WriteBool(false)
                net.WriteString("UnfreezePlayerVehicle - NO VEHICLE")
                net.WriteBool(false)
            net.Send(ply)
        end
        return
    end

    veh.HLR_Frozen = false   -- clear FIRST so re-apply timers bail

    local phys = veh:GetPhysicsObject()
    if IsValid(phys) then
        phys:EnableMotion(true)
        phys:Wake()
    end
    if veh.SetActive then veh:SetActive(true) end

    HLR_Info("[FREEZE] Unfroze vehicle for %s (phys=%s)", ply:Nick(), tostring(IsValid(phys)))

    net.Start("hlr_debug_freeze")
        net.WriteBool(false)
        net.WriteString("UnfreezePlayerVehicle OK")
        net.WriteBool(IsValid(veh))
    net.Send(ply)
end

function HLR_IsVehicleFrozen(ply)
    local veh = HLR_GetPlayerVehicle(ply)
    return IsValid(veh) and veh.HLR_Frozen == true
end

-- Cleanup
function HLR_RemoveAllVehicles()
    for ply, veh in pairs(PlayerVehicles) do
        if IsValid(veh) then veh:Remove() end
    end
    PlayerVehicles = {}
    HLR_Info("All race vehicles removed")
end

function HLR_RemoveVehicleForPlayer(ply)
    RemovePlayerVehicle(ply)
end

hook.Add("PlayerDisconnected", "hlr_VehicleCleanup", function(ply)
    RemovePlayerVehicle(ply)
end)

------------------------------------------------------------
-- VEHICLE ENTRY LOCKS
------------------------------------------------------------
function GM:CanExitVehicle(veh, ply)
    if RaceState == RACE_STATE_WAITING or RaceState == RACE_STATE_PODIUM then
        return true
    end
    return false
end

function GM:CanPlayerEnterVehicle(ply, veh, role)
    local owned = HLR_GetPlayerVehicle(ply)
    -- veh might be the DriverSeat (prop_vehicle_prisoner_pod), whose .base points to car
    local carEnt = (veh.base and IsValid(veh.base)) and veh.base or veh
    if IsValid(owned) and (carEnt == owned or veh == owned) then return true end
    if veh.HLR_Owner == ply or (veh.base and veh.base.HLR_Owner == ply) then return true end
    return false
end

------------------------------------------------------------
-- SPEED NW UPDATE (for HUD)
-- Matches simfphys hud.lua conversion: Length() * 0.09144 = km/h
------------------------------------------------------------
hook.Add("Think", "hlr_SpeedUpdate", function()
    for ply, veh in pairs(PlayerVehicles) do
        if IsValid(ply) and IsValid(veh) then
            local kmh = veh:GetVelocity():Length() * 0.09144
            ply:SetNWFloat("hlr_speed_kmh", kmh)
            -- Gear: simfphys GetGear() returns 1=reverse, 2=neutral, 3=1st... so subtract 2
            local gear = 0
            if veh.GetGear then gear = math.max(0, veh:GetGear() - 2) end
            ply:SetNWInt("hlr_gear", gear)
        end
    end
end)

------------------------------------------------------------
-- NET: vehicle list request / selection
-- Client calls hlr_vehicle_list to get available vehicles,
-- then sends hlr_vehicle_select with the chosen key.
------------------------------------------------------------
util.AddNetworkString(NET_VEHICLE_LIST)
util.AddNetworkString(NET_VEHICLE_SELECT)
util.AddNetworkString("hlr_debug_freeze")    -- freeze state change → client
util.AddNetworkString("hlr_debug_startcmd")  -- StartCommand sample → client

net.Receive(NET_VEHICLE_LIST, function(len, ply)
    local vlist = HLR_GetVehicleMenuList()
    net.Start(NET_VEHICLE_LIST)
        net.WriteUInt(#vlist, 8)
        for _, v in ipairs(vlist) do
            net.WriteString(v.key)
            net.WriteString(v.name)
            net.WriteString(v.model or "")
        end
    net.Send(ply)
    HLR_Verbose("Sent vehicle list (%d entries) to %s", #vlist, ply:Nick())
end)

net.Receive(NET_VEHICLE_SELECT, function(len, ply)
    local key = net.ReadString()
    ply:SetNWString("hlr_vehicle_key", key)
    HLR_Info("[CARSELECT] Player %s selected vehicle: '%s'  RaceState=%d",
        ply:Nick(), key, RaceState)

    -- Confirm back to client
    net.Start(NET_VEHICLE_SELECT)
        net.WriteString(key)
        net.WriteBool(true)
    net.Send(ply)

    -- Debug: tell client a preview was requested
    if HLR_DEBUG_LEVEL >= 1 then
        net.Start("hlr_debug_carpreview")
            net.WriteString(key)
        net.Send(ply)
    end

    -- Spawn/respawn vehicle in lobby so player can see their choice.
    -- DO NOT call HLR_SetPlayerReady here — the player must press the
    -- Ready button explicitly. This just spawns the preview vehicle.
    if RaceState == RACE_STATE_WAITING then
        local pos, ang = HLR_GetSpawnPosFor(ply)
        HLR_Info("[CARSELECT] Spawning preview vehicle at %s", tostring(pos))
        HLR_SpawnVehicleForPlayer(ply, pos, ang)
        timer.Simple(1.3, function()
            if IsValid(ply) then HLR_FreezePlayerVehicle(ply) end
        end)
    end
end)
