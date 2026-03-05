-- HL Rally - entities/entities/hlr_startline/init.lua
-- Start/Finish line entity
-- Based on info_player_start / info_player_start_reverse from hlrally_dll.c
--
-- FIX: no model set server-side — ENT.Type "point" cannot render models.

AddCSLuaFile("cl_init.lua")
AddCSLuaFile("shared.lua")

ENT.Base    = "base_entity"
ENT.Type    = "point"

ENT.IsReverse = false

function ENT:Initialize()
    self:SetSolid(SOLID_NONE)
    self:SetMoveType(MOVETYPE_NONE)
    self:DrawShadow(false)
    HLR_Info("Start line created at %s (reverse=%s)",
        tostring(self:GetPos()), tostring(self.IsReverse))
end

function ENT:KeyValue(key, value)
    if key == "reverse" then
        self.IsReverse = tobool(value)
    end
end

function ENT:GetSpawnPos()
    return self:GetPos() + Vector(0, 0, 50)
end

function ENT:GetSpawnAngle()
    return self:GetAngles()
end
