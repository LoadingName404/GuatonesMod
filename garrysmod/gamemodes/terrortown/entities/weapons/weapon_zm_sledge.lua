AddCSLuaFile()

SWEP.HoldType              = "ar2"

if CLIENT then
   SWEP.PrintName          = "H.U.G.E-249"
   SWEP.Slot               = 2

   SWEP.ViewModelFlip      = false
   SWEP.ViewModelFOV       = 54

   SWEP.Icon               = "vgui/ttt/icon_m249"
   SWEP.IconLetter         = "z"
end

SWEP.Base                  = "weapon_tttbase"

SWEP.Spawnable             = true
SWEP.AutoSpawnable         = true
SWEP.AmmoEnt = "item_ammo_pistol_ttt"

SWEP.Kind                  = WEAPON_HEAVY
SWEP.WeaponID              = AMMO_M249

SWEP.Primary.Damage        = 18
SWEP.Primary.Delay         = 0.08
SWEP.Primary.Cone          = 0.075
SWEP.Primary.ClipSize      = 100
SWEP.Primary.ClipMax       = 200
SWEP.Primary.DefaultClip   = 100
SWEP.Primary.Automatic     = true
SWEP.Primary.Ammo          = "Pistol"
SWEP.Primary.Recoil        = 2.0
SWEP.Primary.Sound         = Sound("Weapon_m249.Single")

SWEP.UseHands              = true
SWEP.ViewModel             = "models/weapons/cstrike/c_mach_m249para.mdl"
SWEP.WorldModel            = "models/weapons/w_mach_m249para.mdl"

SWEP.HeadshotMultiplier    = 3

SWEP.IronSightsPos         = Vector(-5.94, -6, 2.32)
SWEP.IronSightsAng         = Vector(0, 0, 0)
