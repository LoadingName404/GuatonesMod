-- hlr_waypoint/cl_init.lua
include("shared.lua")

function ENT:Draw()
    if (HLR_DEBUG_LEVEL or 0) < 2 then return end
    local pos = self:GetPos()
    cam.Start3D2D(pos + Vector(0,0,40), Angle(0,0,0), 0.2)
        draw.SimpleText("WP " .. (self:GetNWInt("wp_index",0)), "DermaDefault", 0, 0,
            Color(150,150,255), TEXT_ALIGN_CENTER)
    cam.End3D2D()
end
