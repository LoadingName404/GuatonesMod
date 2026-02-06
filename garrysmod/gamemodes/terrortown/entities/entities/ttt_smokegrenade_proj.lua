AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "ttt_basegrenade_proj"
ENT.Model = Model("models/weapons/w_eq_smokegrenade_thrown.mdl")

AccessorFunc(ENT, "radius", "Radius", FORCE_NUMBER)

local SMOKE_DURATION = 30
local SMOKE_RADIUS   = 200
local EXTINGUISH_SOUND = "ambient/fire/mtov_flame2.wav"

function ENT:Initialize()
   if not self:GetRadius() then
      self:SetRadius(20)
   end

   return self.BaseClass.Initialize(self)
end

if CLIENT then

   local smokeparticles = {
      Model("particle/particle_smokegrenade"),
      Model("particle/particle_noisesphere")
   }

   function ENT:CreateSmoke(center)
      local em = ParticleEmitter(center)
      local r = self:GetRadius()

      for i = 1, 20 do
         local prpos = VectorRand() * r
         prpos.z = prpos.z + 32

         local p = em:Add(table.Random(smokeparticles), center + prpos)
         if p then
            local gray = math.random(75, 200)

            p:SetColor(gray, gray, gray)
            p:SetStartAlpha(255)
            p:SetEndAlpha(0)
            p:SetVelocity(VectorRand() * math.Rand(900, 1300))
            p:SetLifeTime(0)
            p:SetDieTime(math.Rand(SMOKE_DURATION - 2, SMOKE_DURATION + 2))
            p:SetStartSize(math.random(140, 150))
            p:SetEndSize(math.random(40, 60))
            p:SetRoll(math.random(-180, 180))
            p:SetRollDelta(math.Rand(-0.1, 0.1))
            p:SetAirResistance(600)
            p:SetCollide(true)
            p:SetBounce(0.4)
            p:SetLighting(false)
         end
      end

      em:Finish()
   end
end

local function ExtinguishNearby(pos)
   for _, ent in ipairs(ents.FindInSphere(pos, SMOKE_RADIUS)) do
      if not IsValid(ent) then continue end

      -- Apagado instantáneo de fuego TTT
      if ent:GetClass() == "ttt_flame" then
         ent:Remove()
         sound.Play(EXTINGUISH_SOUND, pos, 60, 15)
         return true
      end

      -- Fuego del motor
      if ent:GetClass() == "env_fire" then
         ent:Fire("Extinguish", "", 0)
         ent:Remove()
         sound.Play(EXTINGUISH_SOUND, pos, 30, 10)
         return true
      end

      -- Jugadores en llamas
      if ent:IsPlayer() and ent:Alive() and ent:IsOnFire() then
         ent:Extinguish()
         sound.Play(EXTINGUISH_SOUND, pos, 70, 200)
         return true
      end
   end

   return false
end

function ENT:Explode(tr)
   if SERVER then
      self:SetNoDraw(true)
      self:SetSolid(SOLID_NONE)

      if tr.Fraction ~= 1.0 then
         self:SetPos(tr.HitPos + tr.HitNormal * 0.6)
      end

      local pos = self:GetPos()
      local id  = self:EntIndex()
      local played_sound = false
      local interval = 0.1

      timer.Create("ttt_smoke_extinguish_" .. id, interval, SMOKE_DURATION / interval, function()
         if not played_sound then
            played_sound = ExtinguishNearby(pos)
         else
            ExtinguishNearby(pos)
         end
      end)

      timer.Simple(SMOKE_DURATION, function()
         timer.Remove("ttt_smoke_extinguish_" .. id)
      end)

      self:Remove()
   else
      local spos = self:GetPos()
      local trs = util.TraceLine({
         start = spos + Vector(0,0,64),
         endpos = spos + Vector(0,0,-128),
         filter = self
      })

      util.Decal("SmallScorch", trs.HitPos + trs.HitNormal, trs.HitPos - trs.HitNormal)

      self:SetDetonateExact(0)

      if tr.Fraction ~= 1.0 then
         spos = tr.HitPos + tr.HitNormal * 0.6
      end

      if GetRoundState() == ROUND_POST then return end

      self:CreateSmoke(spos)
   end
end
