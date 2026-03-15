-- HL Rally - entities/entities/hlr_checkpoint/init.lua
-- Rectangular gate checkpoint.
--
-- Detection: plane-crossing on the checkpoint's local X axis.
--   The vehicle's localX sign is tracked every tick.
--   When it flips (positive→negative or vice versa) AND the vehicle
--   is within the gate rectangle (±Width on Y, ±HalfHeight on Z),
--   the crossing is registered — regardless of speed.
--   No "depth" slab needed: works even if the vehicle tunnels through
--   in a single tick at high speed.
--
-- TXT format:  hlr_checkpoint  X Y Z  pitch yaw roll  halfwidth
--   e.g.       hlr_checkpoint  100 200 56  0 90 0  300

AddCSLuaFile("cl_init.lua")
AddCSLuaFile("shared.lua")

ENT.Base   = "base_entity"
ENT.Type   = "point"

ENT.CheckpointIndex = 0
ENT.Width           = 300   -- half-width in units (total gate = Width*2)
ENT.HalfHeight      = 125   -- 125 units up AND down from the TXT coordinate = 2.5m each side

------------------------------------------------------------
-- HELPERS: local-space projection
------------------------------------------------------------
-- Returns the position of 'worldPos' in the checkpoint's local frame.
-- local X = along the checkpoint's forward axis (perpendicular to the gate face)
-- local Y = along the checkpoint's right axis  (along the gate width)
-- local Z = vertical
local function CPWorldToLocal(worldPos, cpEnt)
    local safeAng = cpEnt:GetAngles()
    -- WorldToLocal(worldPos, worldAng, originPos, originAng)
    -- We pass Angle(0,0,0) as the "local angle" of the point being transformed
    -- (we only care about position, not orientation).
    local localPos = WorldToLocal(worldPos, Angle(0,0,0), cpEnt:GetPos(), safeAng)
    return localPos
end

------------------------------------------------------------
function ENT:Initialize()
    self:SetSolid(SOLID_NONE)
    self:SetMoveType(MOVETYPE_NONE)
    self:DrawShadow(false)

    self:SetNWInt(  "cp_index",      self.CheckpointIndex)
    self:SetNWFloat("cp_width",      self.Width)
    self:SetNWFloat("cp_halfheight", self.HalfHeight)

    HLR_Verbose("Checkpoint spawned at %s ang=%s (index=%d, width=%d)",
        tostring(self:GetPos()), tostring(self:GetAngles()),
        self.CheckpointIndex, self.Width)

    self:SpawnCones()
    HLR_RegisterCheckpoint(self)
end

function ENT:SpawnCones()
    local ang    = self:GetAngles()
    local right  = ang:Right()
    local center = self:GetPos()
    local spawned = 0

    -- Trace down to floor from each gate edge to place cone bases correctly
    local function ConeGroundPos(worldPt)
        local tr = util.TraceLine({
            start  = worldPt + Vector(0, 0, 150),
            endpos = worldPt - Vector(0, 0, 400),
            mask   = MASK_SOLID_BRUSHONLY,
        })
        return tr.Hit and tr.HitPos or (worldPt - Vector(0,0, self.HalfHeight))
    end

    local leftPos  = ConeGroundPos(center + right *  self.Width)
    local rightPos = ConeGroundPos(center + right * -self.Width)
    local coneAng  = Angle(0, ang.y, 0)

    for side, pos in ipairs({ leftPos, rightPos }) do
        local cone = ents.Create("prop_physics")
        if IsValid(cone) then
            cone:SetModel("models/props_junk/TrafficCone001a.mdl")
            cone:SetPos(pos)
            cone:SetAngles(coneAng)
            cone:Spawn()
            cone:SetMoveType(MOVETYPE_NONE)
            cone:SetSolid(SOLID_VPHYSICS)
            cone:DrawShadow(true)
            local phys = cone:GetPhysicsObject()
            if IsValid(phys) then
                phys:EnableMotion(false)
                phys:Sleep()
            end
            cone:SetHealth(999999)
            cone.HLR_CPCone = true
            cone:SetNWInt("hlr_cp_index", self.CheckpointIndex)
            spawned = spawned + 1
            HLR_Verbose("[CONE] CP%d side=%d: cone spawned at %s", self.CheckpointIndex, side, tostring(pos))
        else
            HLR_Info("[CONE] CP%d side=%d: ents.Create('prop_physics') FAILED", self.CheckpointIndex, side)
        end
    end

    HLR_Info("[CONE] SpawnCones CP%d: created %d/2 cones", self.CheckpointIndex, spawned)

    -- Notify debug panel after a short delay (so other CPs can also spawn first)
    timer.Simple(0.2, function()
        if HLR_BroadcastConeCount then
            HLR_BroadcastConeCount("after_spawn_cp" .. self.CheckpointIndex)
        end
    end)
end

function ENT:KeyValue(key, value)
    if key == "checkpoint_index" or key == "sequence" then
        self.CheckpointIndex = tonumber(value) or 0
        self:SetNWInt("cp_index", self.CheckpointIndex)
    elseif key == "width" then
        self.Width = tonumber(value) or 300
        self:SetNWFloat("cp_width", self.Width)
    end
end

------------------------------------------------------------
-- THINK: rectangular crossing detection
--
-- State per player (keyed by UserID):
--   _lastLocalX[uid]  = local-X of vehicle last tick (sign tracking)
--   _crossed[uid]     = true once a valid sign-change crossing detected
--                       (prevents re-fire until player exits slab)
--   _cooldown[uid]    = CurTime() deadline (used by LapCompleted for CP0)
------------------------------------------------------------
function ENT:Think()
    if RaceState ~= RACE_STATE_ACTIVE then
        self:NextThink(CurTime() + 0.1)
        return true
    end

    if not self._prevLocalX then self._prevLocalX = {} end
    if not self._crossed    then self._crossed    = {} end
    if not self._cooldown   then self._cooldown   = {} end

    local now = CurTime()
    local cpI = self.CheckpointIndex

    for _, ply in ipairs(player.GetAll()) do
        if not IsValid(ply) or not ply:Alive() then
            local uid = ply:UserID()
            self._prevLocalX[uid] = nil
            self._crossed[uid]    = nil
            self._cooldown[uid]   = nil
            continue
        end

        local veh      = HLR_GetPlayerVehicle(ply)
        local worldPos = IsValid(veh) and veh:GetPos() or ply:GetPos()
        local uid      = ply:UserID()
        local debugState = "OUTSIDE"

        local localPos = CPWorldToLocal(worldPos, self)

        -- Check if within the gate width and height (the 2D gate rectangle),
        -- ignoring localX (depth) entirely — depth is handled by sign change below.
        local inGate = math.abs(localPos.y) <= self.Width
                    and localPos.z >= -self.HalfHeight
                    and localPos.z <=  self.HalfHeight

        local prevX = self._prevLocalX[uid]
        self._prevLocalX[uid] = localPos.x  -- always update

        if inGate then
            local cdEnd = self._cooldown[uid]
            if cdEnd and now < cdEnd then
                -- Cooldown: don't fire, just track
                debugState = string.format("COOLDOWN %.1fs left", cdEnd - now)
                HLR_Verbose("[CP%d] %s inside but COOLDOWN %.2fs remaining",
                    cpI, ply:Nick(), cdEnd - now)
                self._crossed[uid] = nil  -- allow fire after cooldown

            elseif self._crossed[uid] then
                debugState = "BLOCKED(inside)"

            elseif prevX ~= nil and prevX * localPos.x < 0 then
                -- Sign change on localX = crossed the plane this tick
                -- prevX * localPos.x < 0 means one is positive and one negative
                self._crossed[uid] = true
                debugState = "FIRED"

                HLR_Verbose("Player %s crossed CP %d (localX: %.0f → %.0f, Y=%.0f, Z=%.0f)",
                    ply:Nick(), cpI, prevX, localPos.x, localPos.y, localPos.z)
                HLR_Info("[CP%d DEBUG] FIRING for %s | currentCp=%d totalCPs=%d  (prevX=%.0f curX=%.0f)",
                    cpI, ply:Nick(),
                    ply:HLR_GetCheckpoint(), ply:HLR_GetTotalCheckpoints(),
                    prevX, localPos.x)

                HLR_CheckpointPassed(ply, cpI)

            elseif prevX == nil then
                -- Just entered the gate area — start tracking without firing
                debugState = "ENTERING"
            else
                -- Inside gate, same side — waiting for sign change
                debugState = string.format("TRACKING X=%.0f", localPos.x)
            end
        else
            -- Outside gate width/height — reset crossing guard
            if self._crossed[uid] then
                HLR_Verbose("[CP%d] %s exited gate area", cpI, ply:Nick())
            end
            self._crossed[uid] = nil
        end

        -- Debug packet to client
        if HLR_DEBUG_LEVEL >= 1 and IsValid(ply) then
            local distToCenter = worldPos:Distance(self:GetPos())
            net.Start(NET_CP_DEBUG)
                net.WriteUInt(cpI, 8)
                net.WriteFloat(distToCenter)
                net.WriteFloat(self.Width)
                net.WriteString(debugState)
                net.WriteInt(ply:HLR_GetCheckpoint(), 8)
                net.WriteInt(ply:HLR_GetLap(), 8)
            net.Send(ply)
        end
    end

    self:NextThink(CurTime() + 0.05)  -- 20Hz
    return true
end

-- Called by HLR_LapCompleted to suppress CP0 re-fire at lap boundary
function ENT:SetPlayerCooldown(ply, duration)
    if not self._cooldown then self._cooldown = {} end
    self._cooldown[ply:UserID()] = CurTime() + (duration or 3)
end

function ENT:OnRemove()
    -- Bug 1 diagnostic: log exactly when/how checkpoint entities get destroyed
    local coneCount = 0
    for _, ent in ipairs(ents.GetAll()) do
        if IsValid(ent) and ent.HLR_CPCone then coneCount = coneCount + 1 end
    end
    HLR_Info("[CONE] ENT:OnRemove CP%d — about to remove ALL %d cones (world cleanup?)",
        self.CheckpointIndex, coneCount)
    for _, ent in ipairs(ents.GetAll()) do
        if IsValid(ent) and ent.HLR_CPCone then
            ent:Remove()
        end
    end
end

-- Prevent physgun / gravity gun from grabbing cones
hook.Add("PhysgunPickup", "hlr_cone_nopickup", function(ply, ent)
    if ent.HLR_CPCone then return false end
end)

hook.Add("GravGunPickupAllowed", "hlr_cone_nogravgun", function(ply, ent)
    if ent.HLR_CPCone then return false end
end)

-- Prevent damage destroying cones
hook.Add("EntityTakeDamage", "hlr_cone_nodamage", function(ent, dmg)
    if ent.HLR_CPCone then dmg:SetDamage(0) end
end)
