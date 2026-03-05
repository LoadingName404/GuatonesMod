-- HL Rally - entities/entities/hlr_waypoint/init.lua
-- Waypoint entity for track navigation aid
-- Based on info_waypoint from hlrally_dll.c (FUN offset 0x8a30 / size 0x158)
--
-- FIX: no model set server-side — ENT.Type "point" cannot render models.
-- Visual only drawn client-side (cl_init.lua) when debug level >= 2.

AddCSLuaFile("cl_init.lua")
AddCSLuaFile("shared.lua")

ENT.Base    = "base_entity"
ENT.Type    = "point"

ENT.WaypointIndex = 0

function ENT:Initialize()
    self:SetSolid(SOLID_NONE)
    self:SetMoveType(MOVETYPE_NONE)
    self:DrawShadow(false)
    self:SetNWInt("wp_index", self.WaypointIndex)
    HLR_Verbose("Waypoint %d created at %s", self.WaypointIndex, tostring(self:GetPos()))
    HLR_RegisterWaypoint(self)
end

function ENT:KeyValue(key, value)
    if key == "waypoint_index" or key == "sequence" then
        self.WaypointIndex = tonumber(value) or 0
        self:SetNWInt("wp_index", self.WaypointIndex)
    end
end
