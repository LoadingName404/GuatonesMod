AddCSLuaFile()

SWEP.Base = "weapon_base"

SWEP.HoldType = "camera"

if CLIENT then
	SWEP.PrintName = "Cámara Fotográfica"

	SWEP.Slot    = 4
	SWEP.SlotPos = 9

	SWEP.DrawCrosshair = false
end

SWEP.AutoSpawnable  = false
SWEP.AllowDrop      = false
SWEP.Spawnable      = false
SWEP.AdminSpawnable = false

SWEP.AutoSwitchTo   = false
SWEP.AutoSwitchFrom = false

SWEP.UseHands     = true
SWEP.ViewModel    = "models/weapons/c_arms_animations.mdl"
SWEP.WorldModel   = "models/MaxOfS2D/camera.mdl"
SWEP.ViewModelFOV = 54

SWEP.Primary.ClipSize    = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic   = false
SWEP.Primary.Ammo        = "none"

SWEP.Secondary.ClipSize    = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic   = false
SWEP.Secondary.Ammo        = "none"

SWEP.ZoomFOV = 30

function SWEP:SetZooming(b)
	self:SetNWBool("Zooming", b)
end

function SWEP:GetZooming()
	return self:GetNWBool("Zooming", false)
end

function SWEP:Initialize()
	self:SetHoldType(self.HoldType)
end

function SWEP:PrimaryAttack()
	if not IsValid(self.Owner) then return end
	if self.NextPrimaryAttack and CurTime() < self.NextPrimaryAttack then return end

	self.NextPrimaryAttack = CurTime() + 0.5

	if IsFirstTimePredicted() then
		self:EmitSound("NPC_CScanner.TakePhoto")
		self.Weapon:SendWeaponAnim(ACT_VM_PRIMARYATTACK)
	end

	if CLIENT and IsFirstTimePredicted() then
		RunConsoleCommand("jpeg")
	end

	if SERVER and not game.SinglePlayer() then
		local tr = util.TraceLine({
			start  = self.Owner:GetShootPos(),
			endpos = self.Owner:GetShootPos() + self.Owner:GetAimVector() * 256,
			filter = self.Owner,
		})
		local effectdata = EffectData()
		effectdata:SetOrigin(tr.HitPos)
		util.Effect("camera_flash", effectdata, true)
	end
end

function SWEP:SecondaryAttack()
	if not IsValid(self.Owner) then return end
	if self.NextSecondaryAttack and CurTime() < self.NextSecondaryAttack then return end

	self.NextSecondaryAttack = CurTime() + 0.2

	self:SetZooming(not self:GetZooming())

	if IsFirstTimePredicted() then
		self:EmitSound("buttons/button17.wav")
	end
end

function SWEP:Reload()
end

function SWEP:Think()
end

function SWEP:Deploy()
	self:SetZooming(false)
	return true
end

function SWEP:Holster()
	self:SetZooming(false)
	return true
end

if CLIENT then
	function SWEP:TranslateFOV(fov)
		if self:GetZooming() then
			return self.ZoomFOV
		end
		return fov
	end

	function SWEP:AdjustMouseSensitivity()
		if self:GetZooming() then
			return self.ZoomFOV / 80
		end
	end

	function SWEP:DrawHUD()
	end

	function SWEP:DrawWeaponSelection(x, y, w, h, alpha)
		self:BaseDrawWeaponSelection(x, y, w, h, alpha)
	end
end
