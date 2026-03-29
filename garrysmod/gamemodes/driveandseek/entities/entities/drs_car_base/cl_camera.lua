-- =========================================
-- CONFIG
-- =========================================
local speed_fov_scale = 3000
local speed_fov_scale_firstperson = 12000

-- =========================================
-- ESTADO
-- =========================================
local isThirdPerson = nil
local lastSeat = nil
local pressedV = false
local cameraLerpReset = false -- 🔥 NUEVO

local drs_fp = GetConVar("drs_firstperson")

-- =========================================
-- CONTROL
-- =========================================
hook.Add("Think", "DRS_Camera_Control", function()
    local ply = LocalPlayer()
    if not IsValid(ply) then return end

    local seat = ply:GetVehicle()

    -- reset al salir / cambiar
    if seat ~= lastSeat then
        isThirdPerson = nil
        lastSeat = seat

        cameraLerpReset = true -- 🔥 FIX REAL
    end
    
    if not IsValid(seat) then return end

    local mode = drs_fp:GetInt()

    -- init
    if isThirdPerson == nil then
        if mode == 0 then
            isThirdPerson = true
        elseif mode == 1 then
            isThirdPerson = false
        else
            isThirdPerson = true -- default TP
        end
    end

    -- bloquear UI
    if vgui.GetKeyboardFocus() or gui.IsGameUIVisible() then return end

    -- comportamiento
    if mode == 0 then
        isThirdPerson = true
    elseif mode == 1 then
        isThirdPerson = false
    elseif mode == 2 then
        if input.IsKeyDown(KEY_V) then
            if not pressedV then
                isThirdPerson = not isThirdPerson
                pressedV = true
            end
        else
            pressedV = false
        end
    end
end)

-- =========================================
-- CAMERA
-- =========================================
function ENT:CalcView(ply, origin, angles, fov, znear, zfar)
    local seat = ply:GetVehicle()
    if not IsValid(seat) then return end

    local isTP = isThirdPerson

    -- evitar glitch al iniciar ronda
    if isTP == nil then
        return {
            origin = origin,
            angles = angles,
            fov = fov
        }
    end

    -- 🔥 FIX: reset correcto del lerp
    if cameraLerpReset then
        self._lerp = isTP and 1 or 0
        cameraLerpReset = false
    end
    
    -- suavizado
    self._lerp = self._lerp or (isTP and 1 or 0)
    self._lerp = Lerp(FrameTime()*10, self._lerp, isTP and 1 or 0)

    -- evitar posición inválida
    local basePos = self:GetPos()
    if basePos:Length() == 0 then return end

    -- =========================
    -- FIRST PERSON
    -- =========================
    local fpOrigin = basePos
        + self:GetUp() * 24
        + self:GetForward() * 0
        + self:GetRight() * -15.8

    local fpAngles = angles

    -- =========================
    -- THIRD PERSON
    -- =========================
    local radius = self.ThirdPersonCameraRadius + self.ThirdPersonCameraRadius * seat:GetCameraDistance()

    local tpAngles = angles

    local tr = util.TraceHull({
        start = basePos,
        endpos = basePos - tpAngles:Forward() * radius,
        filter = {self, seat},
        mins = Vector(-4,-4,-4),
        maxs = Vector(4,4,4),
    })

    local tpOrigin = tr.HitPos

    -- =========================
    -- FINAL
    -- =========================
    local finalOrigin = LerpVector(self._lerp, fpOrigin, tpOrigin)
    local finalAngles = isTP and tpAngles or fpAngles

    local speed = self:GetVelocity():Length()

    local fpFov = fov + fov * (speed / speed_fov_scale_firstperson)
    local tpFov = fov + fov * (speed / speed_fov_scale)

    local finalFov = Lerp(self._lerp, fpFov, tpFov)

    return {
        origin = finalOrigin,
        angles = finalAngles,
        fov = finalFov,
        drawviewer = true,
    }
end

-- =========================================
-- HEAD HIDE
-- =========================================
local head, neck
local hidden = false

local function SetupBones(ply)
    if not head then
        head = ply:LookupBone("ValveBiped.Bip01_Head1")
        neck = ply:LookupBone("ValveBiped.Bip01_Neck1")
    end
end

local function SetHead(ply, visible)
    SetupBones(ply)

    local scale = visible and Vector(1,1,1) or Vector(0,0,0)

    if head then ply:ManipulateBoneScale(head, scale) end
    if neck then ply:ManipulateBoneScale(neck, scale) end

    hidden = not visible
end

hook.Add("Think", "DRS_HideHead", function()
    local ply = LocalPlayer()
    if not IsValid(ply) then return end

    local veh = ply:GetVehicle()

    local shouldHide = IsValid(veh) and isThirdPerson == false

    if shouldHide ~= hidden then
        SetHead(ply, not shouldHide)
    end
end)

hook.Add("PlayerSpawn", "DRS_ResetHead", function(ply)
    if ply ~= LocalPlayer() then return end

    head, neck = nil, nil
    hidden = false

    timer.Simple(0, function()
        if IsValid(ply) then
            SetHead(ply, true)
        end
    end)
end)