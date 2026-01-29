AddCSLuaFile()

SWEP.Base = "weapon_tttbase"

SWEP.HoldType = "camera"

SWEP.PrintName = "Camera"
SWEP.Slot = 6
SWEP.SlotPos = 1

SWEP.Kind = WEAPON_EQUIP
SWEP.WeaponID = AMMO_NONE

SWEP.CanBuy = { ROLE_DETECTIVE } -- cambia si quieres
SWEP.LimitedStock = true

SWEP.UseHands = true
SWEP.ViewModel = Model("models/weapons/c_arms_animations.mdl")
SWEP.WorldModel = Model("models/MaxOfS2D/camera.mdl")

SWEP.DrawAmmo = false
SWEP.DrawCrosshair = false
SWEP.NoSights = true

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "none"

SWEP.Secondary.Automatic = true

SWEP.ShootSound = Sound("NPC_CScanner.TakePhoto")

SWEP.AllowDrop = false

-- -------------------------
-- Network Vars
-- -------------------------
function SWEP:SetupDataTables()
    self:NetworkVar("Float", 0, "Zoom")
    self:NetworkVar("Float", 1, "Roll")

    if SERVER then
        self:SetZoom(70)
        self:SetRoll(0)
    end
end

-- -------------------------
function SWEP:Initialize()
    self:SetHoldType("camera")
end

-- -------------------------
function SWEP:Reload()
    local ply = self:GetOwner()
    if not IsValid(ply) then return end

    if not ply:KeyDown(IN_ATTACK2) then
        self:SetZoom(ply:GetInfoNum("fov_desired", 75))
    end

    self:SetRoll(0)
end

-- -------------------------
function SWEP:PrimaryAttack()
    self:SetNextPrimaryFire(CurTime() + 0.5)

    self:EmitSound(self.ShootSound)
    self:SendWeaponAnim(ACT_VM_PRIMARYATTACK)
    self:GetOwner():SetAnimation(PLAYER_ATTACK1)

    if CLIENT and IsFirstTimePredicted() then
        RunConsoleCommand("jpeg")
    end

    if SERVER then
        local effectdata = EffectData()
        effectdata:SetOrigin(self:GetOwner():GetShootPos() + self:GetOwner():GetAimVector() * 64)
        util.Effect("camera_flash", effectdata, true)
    end
end

-- -------------------------
function SWEP:SecondaryAttack()
end

-- -------------------------
function SWEP:Tick()
    local ply = self:GetOwner()
    if not IsValid(ply) then return end

    if CLIENT and ply ~= LocalPlayer() then return end

    local cmd = ply:GetCurrentCommand()
    if not cmd or not cmd:KeyDown(IN_ATTACK2) then return end

    self:SetZoom(math.Clamp(self:GetZoom() + cmd:GetMouseY() * FrameTime() * 6.6, 10, 175))
    self:SetRoll(self:GetRoll() + cmd:GetMouseX() * FrameTime() * 1.65)
end

-- -------------------------
function SWEP:TranslateFOV(current_fov)
    return self:GetZoom()
end

-- -------------------------
function SWEP:Equip()
    local ply = self:GetOwner()
    if not IsValid(ply) then return end

    if self:GetZoom() == 70 and not ply:IsBot() then
        self:SetZoom(ply:GetInfoNum("fov_desired", 75))
    end
end

-- -------------------------
function SWEP:ShouldDropOnDie()
    return false
end

-- -------------------------
if CLIENT then

    SWEP.WepSelectIcon = surface.GetTextureID("vgui/gmod_camera")

    function SWEP:DrawHUD() end
    function SWEP:PrintWeaponInfo() end

    function SWEP:HUDShouldDraw(name)
        -- HUD base de GMod
        if string.StartWith(name, "CHud") then
            return false
        end

        -- HUD específico de TTT
        if string.StartWith(name, "TTT") then
            return false
        end

        return false
    end

    --Intentando borrar el HUD de voz
    function SWEP:Think()
        if IsValid(g_VoicePanelList) then
            g_VoicePanelList:SetVisible(false)
        end
    end

    function SWEP:Holster()
        if IsValid(g_VoicePanelList) then
            g_VoicePanelList:SetVisible(true)
        end
        return true
    end

    function SWEP:OnRemove()
        if IsValid(g_VoicePanelList) then
            g_VoicePanelList:SetVisible(true)
        end
    end

    function SWEP:FreezeMovement()
        local ply = self:GetOwner()
        if ply:KeyDown(IN_ATTACK2) or ply:KeyReleased(IN_ATTACK2) then
            return true
        end
        return false
    end
    --END intento borrar HUD de voz

    function SWEP:CalcView(ply, origin, angles, fov)
        if self:GetRoll() ~= 0 then
            angles.Roll = self:GetRoll()
        end
        return origin, angles, fov
    end

    function SWEP:AdjustMouseSensitivity()
        if self:GetOwner():KeyDown(IN_ATTACK2) then return 1 end
        return self:GetZoom() / 80
    end

end
