-- hlr_checkpoint/cl_init.lua
-- Checkpoint visuals:
--   ALWAYS:  two translucent colored panels (gate) + floating CP label
--   DEBUG:   wireframe hitbox outline + guide line + slab box

include("shared.lua")

function ENT:Initialize()
    self:SetRenderMode(RENDERMODE_TRANSADD)
    self:SetModel("models/hunter/misc/sphere075x075.mdl")
    self:SetNoDraw(true)
end

function ENT:Think()
    local w  = self:GetNWFloat("cp_width", 300)
    local hh = self:GetNWFloat("cp_halfheight", 125)
    self:SetRenderBoundsWS(
        self:GetPos() - Vector(w+50, w+50, hh+50),
        self:GetPos() + Vector(w+50, w+50, hh+50))
end

-- Floating CP label — always visible
function ENT:Draw()
    local idx = self:GetNWInt("cp_index", 0)
    local hh  = self:GetNWFloat("cp_halfheight", 125)
    local pos = self:GetPos()
    local col = (idx == 0) and Color(255, 200, 0) or Color(0, 200, 255)
    local eyeYaw = LocalPlayer():EyeAngles().y

    cam.Start3D2D(pos + Vector(0, 0, hh + 25), Angle(0, eyeYaw + 180, 0), 0.25)
        draw.RoundedBox(4, -60, -15, 120, 30, Color(0, 0, 0, 160))
        draw.SimpleText("CP " .. idx, "DermaLarge", 0, 0,
            Color(col.r, col.g, col.b, 240), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    cam.End3D2D()
end

hook.Add("PostDrawTranslucentRenderables", "hlr_CheckpointVisuals", function(bDrawDepth, bDrawSkybox)
    if bDrawSkybox then return end
    local ply = LocalPlayer()
    if not IsValid(ply) then return end

    local totalCPs   = ply:HLR_GetTotalCheckpoints()
    local playerNext = (ply:HLR_GetCheckpoint() + 1) % math.max(totalCPs, 1)

    for _, ent in ipairs(ents.FindByClass("hlr_checkpoint")) do
        if not IsValid(ent) then continue end

        local idx  = ent:GetNWInt("cp_index", 0)
        local pos  = ent:GetPos()
        local ang  = ent:GetAngles()
        local w    = ent:GetNWFloat("cp_width", 300)
        local hh   = ent:GetNWFloat("cp_halfheight", 125)
        local right = ang:Right()
        local isNext = (idx == playerNext)

        -- Gate corners: centered on TXT coordinate, ±hh vertically, ±w horizontally
        local pBL = pos + right *  w + Vector(0, 0, -hh)  -- bottom-left
        local pBR = pos + right * -w + Vector(0, 0, -hh)  -- bottom-right
        local pTL = pos + right *  w + Vector(0, 0,  hh)  -- top-left
        local pTR = pos + right * -w + Vector(0, 0,  hh)  -- top-right

        -- ── ALWAYS VISIBLE: colored translucent gate panel ──────────
        local baseCol
        if isNext then      baseCol = Color(50,  255, 50)
        elseif idx == 0 then baseCol = Color(255, 200, 0)
        else                 baseCol = Color(0,   180, 255) end

        render.SetColorMaterial()

        -- Filled quad (two triangles) — translucent gate face
        local fillAlpha = isNext and 45 or 22
        local fc = Color(baseCol.r, baseCol.g, baseCol.b, fillAlpha)
        render.DrawQuad(pBL, pBR, pTR, pTL, fc)
        render.DrawQuad(pTL, pTR, pBR, pBL, fc)  -- backface

        -- Gate frame lines — always visible, brighter when it's the next CP
        local frameAlpha = isNext and 220 or 100
        local lc = Color(baseCol.r, baseCol.g, baseCol.b, frameAlpha)
        render.DrawLine(pBL, pBR, lc, true)  -- bottom bar
        render.DrawLine(pTL, pTR, lc, true)  -- top bar
        render.DrawLine(pBL, pTL, lc, true)  -- left post
        render.DrawLine(pBR, pTR, lc, true)  -- right post

        -- ── DEBUG ONLY ───────────────────────────────────────────────
        if HLR_DEBUG_LEVEL >= 1 then
            -- Forward direction arrow (shows which way to approach)
            local fwd = ang:Forward()
            local mid = pos
            render.SetColorMaterial()
            render.DrawLine(mid, mid + fwd * 80, Color(255, 50, 50, 200), true)
            render.DrawLine(mid, mid - fwd * 80, Color(255, 50, 50, 60), true)

            -- Cross diagonals on gate face for next CP
            if isNext then
                render.DrawLine(pBL, pTR, Color(baseCol.r, baseCol.g, baseCol.b, 60), true)
                render.DrawLine(pBR, pTL, Color(baseCol.r, baseCol.g, baseCol.b, 60), true)
            end
        end

        -- ── GUIDE LINE to next CP (debug only) ──────────────────────
        if HLR_DEBUG_LEVEL >= 1 and isNext and ply:Alive() then
            local veh = ply:GetVehicle()
            local fromPos
            if IsValid(veh) then
                local base = veh.base
                fromPos = (IsValid(base) and base:GetPos() or veh:GetPos()) + Vector(0,0,60)
            else
                fromPos = ply:GetPos() + Vector(0,0,50)
            end
            local toPos = pos   -- center of gate
            local dist  = fromPos:Distance(toPos)
            local frac  = math.Clamp(dist / 4000, 0, 1)
            local glc   = Color(math.floor(frac*255), math.floor((1-frac)*200+55), 30, 220)

            render.SetColorMaterial()
            render.DrawLine(fromPos, toPos, glc, true)

            local dir = (toPos - fromPos):GetNormalized()
            for i = 1, math.floor(dist / 400) do
                local pt   = fromPos + dir * (i * 400)
                local perp = dir:Cross(Vector(0,0,1)):GetNormalized() * 14
                local tip  = pt + dir * 28
                render.DrawLine(pt - perp, tip, glc, true)
                render.DrawLine(pt + perp, tip, glc, true)
            end

            local midScr = ((fromPos + toPos) / 2):ToScreen()
            if midScr.visible then
                local label = string.format("► CP%d   %dm", idx, math.floor(dist * 0.01905))
                surface.SetFont("DermaDefaultBold")
                local tw, th = surface.GetTextSize(label)
                draw.RoundedBox(4, midScr.x-tw/2-5, midScr.y-th/2-3, tw+10, th+6, Color(0,0,0,170))
                draw.SimpleText(label, "DermaDefaultBold", midScr.x, midScr.y,
                    Color(glc.r, glc.g, glc.b, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
        end
    end
end)
