AddCSLuaFile()

SWEP.Base = "weapon_zs_base"

SWEP.PrintName = "Cámara Fotográfica"
SWEP.Description = "Una cámara para tomar fotos.\nPresiona DISPARO PRIMARIO para tomar una foto.\nPresiona DISPARO SECUNDARIO para hacer zoom."

SWEP.ViewModel = "models/weapons/c_arms_animations.mdl"
SWEP.WorldModel = "models/MaxOfS2D/camera.mdl"
SWEP.UseHands = true

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "none"

SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

SWEP.WalkSpeed = SPEED_NORMAL
SWEP.HoldType = "camera"

SWEP.NoDismantle = true
SWEP.Undroppable = true
SWEP.NoMagazine = true
SWEP.NoTransfer = true
SWEP.AutoSwitchFrom = false
SWEP.NoDeploySpeedChange = true
SWEP.AllowQualityWeapons = false

SWEP.ZoomFOV = 30

function SWEP:SetZooming(b)
	self:SetDTBool(1, b)
end

function SWEP:GetZooming()
	return self:GetDTBool(1)
end

function SWEP:PrimaryAttack()
	local owner = self:GetOwner()
	if owner:IsHolding() or owner:GetBarricadeGhosting() then return end
	if self:GetNextPrimaryFire() > CurTime() then return end

	self:SetNextPrimaryFire(CurTime() + 0.5)

	if IsFirstTimePredicted() then
		self:EmitSound("NPC_CScanner.TakePhoto")
		self:SendWeaponAnim(ACT_VM_PRIMARYATTACK)
		self.IdleAnimation = CurTime() + self:SequenceDuration()
	end

	if CLIENT and IsFirstTimePredicted() then
		RunConsoleCommand("jpeg")
	end

	if SERVER and not game.SinglePlayer() then
		local tr = util.TraceLine({
			start = owner:GetShootPos(),
			endpos = owner:GetShootPos() + owner:GetAimVector() * 256,
			filter = owner,
		})
		local effectdata = EffectData()
		effectdata:SetOrigin(tr.HitPos)
		util.Effect("camera_flash", effectdata, true)
	end
end

function SWEP:SecondaryAttack()
	if self:GetNextSecondaryFire() > CurTime() then return end
	self:SetNextSecondaryFire(CurTime() + 0.2)

	self:SetZooming(not self:GetZooming())

	if IsFirstTimePredicted() then
		self:EmitSound("buttons/button17.wav")
	end
end

function SWEP:Reload()
end

function SWEP:Think()
	if self.IdleAnimation and self.IdleAnimation <= CurTime() then
		self.IdleAnimation = nil
		self:SendWeaponAnim(ACT_VM_IDLE)
	end
end

function SWEP:Holster()
	self:SetZooming(false)

	if CLIENT then
		self:Anim_Holster()
	end

	return true
end

if CLIENT then
	SWEP.Slot = 5
	SWEP.SlotPos = 9
	SWEP.DrawCrosshair = false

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
		if GetConVar("crosshair"):GetInt() ~= 1 then return end
		self:DrawCrosshairDot()
	end

	function SWEP:DrawWeaponSelection(x, y, w, h, alpha)
		self:BaseDrawWeaponSelection(x, y, w, h, alpha)
	end
end
