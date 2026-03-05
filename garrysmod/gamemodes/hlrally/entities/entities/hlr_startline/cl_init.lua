-- hlr_startline/cl_init.lua
include("shared.lua")

function ENT:Draw()
    local pos = self:GetPos()
    cam.Start3D2D(pos + Vector(0,0,100), Angle(0,0,0), 0.5)
        draw.SimpleText("START / FINISH", "DermaLarge", 0, 0, Color(255, 215, 0), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    cam.End3D2D()
end
