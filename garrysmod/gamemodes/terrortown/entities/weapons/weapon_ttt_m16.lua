AddCSLuaFile()

SWEP.HoldType              = "ar2"

if CLIENT then
   SWEP.PrintName          = "M16"
   SWEP.Slot               = 2

   SWEP.ViewModelFlip      = false
   SWEP.ViewModelFOV       = 64

   SWEP.Icon               = "vgui/ttt/icon_m16"
   SWEP.IconLetter         = "w"
end

SWEP.Base                  = "weapon_tttbase"

SWEP.Kind                  = WEAPON_HEAVY
SWEP.WeaponID              = AMMO_M16

SWEP.Primary.Delay         = 0.09
SWEP.Primary.Recoil        = 1.6
SWEP.Primary.Automatic     = true
SWEP.Primary.Ammo          = "Pistol"
SWEP.Primary.Damage        = 19
SWEP.Primary.Cone          = 0.018
SWEP.Primary.ClipSize      = 20
SWEP.Primary.ClipMax       = 60
SWEP.Primary.DefaultClip   = 20
SWEP.Primary.Sound         = Sound( "Weapon_M4A1.Single" )

SWEP.AutoSpawnable         = true
SWEP.Spawnable             = true
SWEP.AmmoEnt               = "item_ammo_pistol_ttt"

SWEP.UseHands              = true
SWEP.ViewModel             = "models/weapons/cstrike/c_rif_m4a1.mdl"
SWEP.WorldModel            = "models/weapons/w_rif_m4a1.mdl"

SWEP.IronSightsPos         = Vector(-7.8422, -9, 0.4)
SWEP.IronSightsAng         = Vector(3.65, -2.75, -5.03)

function SWEP:PrimaryAttack(worldsnd)

    if not self:GetIronsights() then
        return self.BaseClass.PrimaryAttack(self, worldsnd)
    end

    if not self:CanPrimaryAttack() then return end

    self.BurstShots = (self.BurstShots or 0) + 1

    self.BaseClass.PrimaryAttack(self, worldsnd)

    if self.BurstShots >= 3 then
        self.BurstShots = 0

        self:SetNextPrimaryFire(CurTime() + 0.45)
        self:SetNextSecondaryFire(CurTime() + 0.45)
    else
        self:SetNextPrimaryFire(CurTime() + 0.045)
        self:SetNextSecondaryFire(CurTime() + 0.045)
    end
end
