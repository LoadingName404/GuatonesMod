-- hlr_playerspawn — race grid spawn point.
-- Uses its own class so it's never confused with the map's info_player_start.

AddCSLuaFile("shared.lua")
include("shared.lua")

ENT.SpawnIndex = 0

function ENT:Initialize()
    self:SetSolid(SOLID_NONE)
    self:SetMoveType(MOVETYPE_NONE)
    self:DrawShadow(false)
    self:SetNWInt("spawn_index", self.SpawnIndex)
end
