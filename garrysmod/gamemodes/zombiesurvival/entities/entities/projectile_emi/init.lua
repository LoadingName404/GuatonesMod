INC_SERVER()

ENT.SubProjectile = "projectile_emi_sub"

function ENT:Initialize()
	self:SetModel("models/dav0r/hoverball.mdl")
	self:PhysicsInitSphere(1)
	self:SetSolid(SOLID_VPHYSICS)
	self:SetModelScale(0.4)
	self:SetupGenericProjectile(false)

	self:EmitSound("weapons/physcannon/energy_sing_flyby2.wav", 70, math.random(125, 135))
	self:Fire("kill", "", 2.5)

	self.NextShoot = 0
end

function ENT:Think()
	if self.PhysicsData then
		self:Hit(self.PhysicsData.HitPos, self.PhysicsData.HitNormal, self.PhysicsData.HitEntity)
	end

	if self.Exploded then
		self:Remove()
	end

	local type = self:GetDTInt(5)

    if type == 1 then
		if CurTime() > self.NextShoot then
			self.NextShoot = CurTime() + 0.15
	
			local owner = self:GetOwner()
			if not owner:IsValidLivingHuman() then owner = self end
	
	
			local shocked = {}
			local target
			
			for i = 1, 4 do
				local pos
				
				if target then
					pos = target:WorldSpaceCenter()
				else
					pos = self:WorldSpaceCenter()
				end
				
				if i > 1 and math.random(1,5) <= 4 then
					for k, v in pairs(ents.FindInSphere(pos, 120 / i ^ 0.5)) do
						if not shocked[v] and v:IsValidLivingZombie() and not v:GetZombieClassTable().NeverAlive then
							if WorldVisible(pos, v:NearestPoint(pos)) then
								shocked[v] = true
								target = v
								
								local damage = self.ProjDamage
								
								--timer.Simple(i * 0.15, function()
									if not v:IsValid() or not v:IsValidLivingZombie() or not WorldVisible(pos, v:NearestPoint(pos)) then return end
		
									target:TakeSpecialDamage(damage * 1.2, DMG_DISSOLVE, owner, self.CurWep)
		
									local worldspace = v:WorldSpaceCenter()
									effectdata = EffectData()
									effectdata:SetOrigin(worldspace)
									effectdata:SetStart(pos)
									effectdata:SetEntity(target)
									util.Effect("tracer_zapper", effectdata)
								--end)
							break
						end
					end
				end
			end
		end
	end
elseif type ~= 1 then

	if CurTime() > self.NextShoot then
	self.NextShoot = CurTime() + 0.1
					
	local owner = self:GetOwner()
	if not owner:IsValidLivingHuman() then owner = self end
					
		local origin = self:GetPos()			
					
		for k, v in pairs(ents.FindInSphere(origin, 40)) do
			if v:IsValidLivingZombie() then
			
				local damage = self.ProjDamage
				
				v:TakeSpecialDamage(damage * 1.3, DMG_DISSOLVE, owner, owner:GetActiveWeapon())
				
				local fire = v:GiveStatus("human_fire")
				
				if fire and fire:IsValid() then
					fire:AddDamage(math.Round((self.CurWep.BurnDamage * math.Rand(0.5,2)) + (owner.FireAddedDuration or 0),0))
					fire.Damager = owner
				end
			end
		end
					
		-- local effectdata = EffectData()
			-- effectdata:SetOrigin(origin)
			-- effectdata:SetNormal(Vector(0, 0, 1))
		-- util.Effect("explosion_emi", effectdata)
	end
end
end

function ENT:OnRemove()
	self:Hit(self:GetPos(), Vector(0, 0, 1), NULL)
end

function ENT:Hit(vHitPos, vHitNormal, eHitEntity)
	if self.Exploded then return end
	self.Exploded = true

	local owner = self:GetOwner()
	if not owner:IsValid() then owner = self end

	vHitPos = vHitPos or self:GetPos()
	vHitNormal = vHitNormal or Vector(0, 0, 1)

	local effectdata = EffectData()
		effectdata:SetOrigin(vHitPos)
		effectdata:SetNormal(vHitNormal)
	util.Effect("explosion_emi", effectdata)
end

function ENT:PhysicsCollide(data, phys)
	if not self:HitFence(data, phys) then
		self.PhysicsData = data
	end

	self:NextThink(CurTime())
end