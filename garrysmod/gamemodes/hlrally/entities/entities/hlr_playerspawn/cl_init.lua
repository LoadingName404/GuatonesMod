-- hlr_playerspawn — client side: show marker when debug is on.
include("shared.lua")

function ENT:Draw()
    if HLR_DEBUG_LEVEL < 2 then return end
    local pos = self:GetPos()
    local idx = self:GetNWInt("spawn_index", 0)
    cam.Start3D2D(pos + Vector(0,0,40), Angle(0, LocalPlayer():EyeAngles().y+180, 0), 0.2)
        draw.RoundedBox(3, -50, -14, 100, 28, Color(0,0,0,160))
        draw.SimpleText("SPAWN " .. idx, "DermaDefault", 0, 0,
            Color(255,200,50,230), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    cam.End3D2D()
end
