AddCSLuaFile()

SWEP.Author			= "ZET0R"

SWEP.ViewModel			= Model ( "models/weapons/c_arms_cstrike.mdl" )
SWEP.WorldModel			= Model("")

SWEP.Primary.ClipSize		= -1
SWEP.Primary.DefaultClip	= -1
SWEP.Primary.Automatic		= false
SWEP.Primary.Ammo			= "none"

SWEP.Secondary.ClipSize		= -1
SWEP.Secondary.DefaultClip	= -1
SWEP.Secondary.Automatic	= false
SWEP.Secondary.Ammo			= "none"

SWEP.Slot				= 0
SWEP.SlotPos			= 0

SWEP.ChargeSpeed	= 250
SWEP.NormalSpeed	= 150
SWEP.RunSpeed		= 230
SWEP.ChargeLength	= 2
SWEP.HoldType 		= "knife"

SWEP.StuckDistance   = 60
SWEP.AttackDistance  = 650		-- Copied from the Slender SWEP to ensure same detection method
SWEP.DamageDistance  = 645
SWEP.EnergyRegenRate = 5        -- Energy percent per second
SWEP.EnergyDecay 	 = 50		-- Energy lost per second when blinded 
local nextDecay		 = 0

local isChargeReady	 = true
local charging		 = false
local jumping		 = false
SWEP.nextRegen		 = 0
local hasHitZero	 = false
proxyBlinded		 = false
SWEP.proxyEnergy 	 = 100

if SERVER then
	util.AddNetworkString("InformSlender") 
	util.AddNetworkString("InformProxy")
	util.AddNetworkString("ChargeInform")
	util.AddNetworkString("ProxyAttack")
end

function SWEP:SetupDataTables()

	self:NetworkVar( "Bool", 0, "Blinded" )
	self:SetBlinded(false)

end

function SWEP:Initialize()

	self:SetWeaponHoldType( self.HoldType )

end


function SWEP:ProxyAttack( target )

	--print("Started Attack")
	
	if !IsValid( target ) then return end
	if team.NumPlayers(TEAM_PROXY) <= 0 then return end
	
	--print("Attacked")
	
	self.Owner:SetPlaybackRate(4) 
	timer.Create("ProxyStab", 0.35, 4, function() self.Owner:SetAnimation(PLAYER_ATTACK1) end)
	timer.Simple(2, function() self.Owner:SetPlaybackRate(1) end)
	
	if SERVER then
	
		
		--print(target:Nick())
		
		-- Show the Close-Up
			--target:SendLua("ShowCloseupProxy()")
			
			net.Start("ProxyAttack")
				net.WriteEntity(self.Owner)
			net.Send(target)
	
		-- Simple 50 Damage Attack
			--target:TakeDamage( 50, self.Owner, self.Owner)
			
		-- Advanced Attack over Time (Can be saved by blinding)
			timer.Create("ProxyDamage", 2/50, 50, function() if target:Health() > 1 then target:TakeDamage( 1, self.Owner, self.Owner) end end)
			timer.Start("ProxyDamage")
			
			target:Freeze(true)
				timer.Simple(3, function() target:Freeze(false) end)
			self.Owner:Freeze( true )
				timer.Simple(2, function() 
					self.Owner:Freeze( false ) 
					if target:Health() <= 1 then
						target:SendLua("BlackOut(5)")
						timer.Simple(1, function() target:TakeDamage( 1, self.Owner, self.Owner) end)
					end 
				end)
			
		-- Serverside Distortion (Viewpunches and FOV changes)
			hook.Add("Tick", "ProxyDistort", function() target:EnhancedDistortProxy() end)
			timer.Simple(3, function() hook.Remove("Tick", "ProxyDistort") target:SetFOV(0, 0.1) end)
	end
	
	
end




SWEP.nextswitch = 0
function SWEP:PrimaryAttack()

	-- Break breakable
	local traceBreak = util.TraceLine( {
		start = self.Owner:EyePos(),
		endpos = self.Owner:EyePos() + self.Owner:EyeAngles():Forward() * 100,
		filter = self.Owner
	} )
		if traceBreak.Hit == true and IsValid(traceBreak.Entity) and traceBreak.Entity:GetClass() == "func_breakable" then
			if SERVER then traceBreak.Entity:Fire("Break") end
			--print("Tried to break")
			return 
		end
	
	-- Charge attack
	if !isChargeReady then return end
	if self.proxyEnergy < 50 then return end
	
	-- Allow Blinded attack if you are close!
	if self:GetBlinded() then 
		local pos = self.Owner:GetShootPos()
		local ang = self.Owner:GetAimVector()
		local tracedata = {}
			tracedata.start = pos
			tracedata.endpos = pos+(ang*70)
			tracedata.filter = self.Owner
		local trace = util.TraceLine(tracedata)
		if trace.HitNonWorld then
			target = trace.Entity
			--print("Tracer hit "..target:GetClass())
			if target:IsPlayer() then
				-- ATTACK
				if target:Team() == TEAM_HUMENS then
					if SERVER then 
						--print("Damaged "..target:Name())
						self:ProxyAttack(target)
					end
				end
			end
		end
	return end
	
	--if self:GetBlinded() and self.proxyEnergy >= 100 then
		-- Decided not to implement
	--end
		
		charging = true
		--print("CHARGING")
		isChargeReady = false
		self.Owner:SetWalkSpeed(500)
		self.Owner:SetRunSpeed(500)
		self.Owner:AnimRestartGesture(GESTURE_SLOT_GRENADE, ACT_HL2MP_RUN_PANICKED, false)
			if SERVER then net.Start("ChargeInform", false)
				net.WriteBit( true )
				net.WriteEntity(self.Owner)
			net.Broadcast() end
		timer.Create("ProxyChargeEnergy", self.ChargeLength/50, 50, function() self.proxyEnergy = self.proxyEnergy - 1 end)
		hook.Add("Tick", "CheckIfHit", function()
			
			--print("LOL")
			self.nextRegen = CurTime() + 1
			
			local pos = self.Owner:GetShootPos()
			local ang = self.Owner:GetAimVector()
			local tracedata = {}
				tracedata.start = pos
				tracedata.endpos = pos+(ang*50)
				tracedata.filter = self.Owner
			local trace = util.TraceLine(tracedata)
			if trace.HitNonWorld then
				target = trace.Entity
				--print("Tracer hit "..target:GetClass())
				if target:IsPlayer() then
					-- ATTACK
					if target:Team() == TEAM_HUMENS then
						if SERVER then 
							--print("Damaged "..target:Name())
							self:ProxyAttack(target)
						end
					end
					hook.Remove("Tick", "CheckIfHit")
					self.Owner:SetWalkSpeed(150)
					self.Owner:SetRunSpeed(300)
					self.Owner:AnimResetGestureSlot(GESTURE_SLOT_GRENADE)
					if SERVER then net.Start("ChargeInform", false)
						net.WriteBit( false )
						net.WriteEntity(self.Owner)
					net.Broadcast() end
					charging = false
				end
			end
		end)
		timer.Simple(self.ChargeLength, function() 
			hook.Remove("Tick", "CheckIfHit") 
			self.Owner:SetWalkSpeed(150)
			self.Owner:SetRunSpeed(300)
			self.Owner:AnimResetGestureSlot(GESTURE_SLOT_GRENADE)
			if SERVER then net.Start("ChargeInform", false)
				net.WriteBit( false )
				net.WriteEntity(self.Owner)
			net.Broadcast() end
			charging = false
		end)
		timer.Simple(2, function() isChargeReady = true end)
	
end

function SWEP:Deploy()
	self.Owner:DrawViewModel(false)
end

function SWEP:SecondaryAttack()
	
	if jumping == true then timer.Simple(0.1, function() jumping = false end) return end
	if self.proxyEnergy < 20 then return end
	if self.Owner:IsOnGround() == false then return end

	jumping = true
	self.Owner:SetVelocity(self.Owner:GetAimVector() * 500 + Vector(0,0,200))
	self.proxyEnergy = self.proxyEnergy - 20
	self.nextRegen = CurTime() + 1
	timer.Simple(0.1, function() jumping = false end)
	
	--self.Owner:ChatPrint("It twerks")

end

hook.Add("EntityTakeDamage", "ProxyDamage", function(target, dmginfo)
	
	if target:IsPlayer() and target:Team() == TEAM_PROXY then
		if target:Health() != 10010 then target:SetHealth(10010) end
	end
	
end)

function SWEP:Think()

	--if self.Owner:Health() <= 100 then self.Owner:SetHealth(10000) end
	
	local cur = self.Owner:GetPos()
	local curTime = CurTime()
	--print(self:GetBlinded())
	--print(hasHitZero)
	--print(self.Owner:Nick(), self.proxyEnergy)

	for k,v in ipairs(team.GetPlayers(TEAM_HUMENS)) do
		--if v:GetActiveWeapon():GetSwitch() and IsValid(v:GetActiveWeapon()) and IsValid(v) and v:KeyDown(IN_ATTACK2) then
		
		if (IsValid(v) and v:Alive() and 
		(v:GetPos():Distance(cur) <= self.AttackDistance and 
		v:SyncAngles():Forward():Dot((v:GetPos()-cur):GetNormal()) < -0.97 and 
		TrueVisible(v:EyePos(),self.Owner:NearestPoint(v:EyePos()),v)))
		and v:GetActiveWeapon():GetSwitch() and IsValid(v:GetActiveWeapon()) and IsValid(v)
		and v:KeyDown(IN_ATTACK2) 
		then
			if CLIENT then
				-- Lens Flare Blinding
				
			end
			if self:GetBlinded() == false then
				--self.Owner:ChatPrint("blinded")
				hook.Remove("Tick", "CheckIfHit") 
				hook.Remove("Tick", "ProxyDistort")
				if timer.Exists("ProxyDamage") then timer.Stop("ProxyDamage") end
				if timer.Exists("ProxyChargeEnergy") then timer.Stop("ProxyChargeEnergy") end
				self.Owner:SetWalkSpeed(40)
				self.Owner:SetRunSpeed(40)
				self.Owner:Freeze( false )
				--self.Owner:AnimRestartGesture(GESTURE_SLOT_CUSTOM, ACT_HL2MP_RUN_PROTECTED, false)
				--self.Owner:SetCycle(0.5)
				if SERVER then
					net.Start("InformSlender", false)
						net.WriteBit( true )
					net.Send(team.GetPlayers(TEAM_SLENDER))
					net.Start("InformProxy", false)
						net.WriteBit( true )
					net.Send(team.GetPlayers(TEAM_PROXY))
					--self.Owner:SendLua("self:GetBlinded() = true")
				end
				--self.proxyEnergy = 0
				self.nextRegen	= CurTime() + 1
				if SERVER then self:SetBlinded(true) end
			end
			--if hasHitZero == false then
				--if self.proxyEnergy > 0 then
					--self.proxyEnergy = self.proxyEnergy - 1
				--elseif self.proxyEnergy == 0 then hasHitZero = true end
			--end
			break
		else
			--self.Owner:AnimResetGestureSlot(GESTURE_SLOT_CUSTOM)
			if self:GetBlinded() then
				--self.Owner:AnimResetGestureSlot(GESTURE_SLOT_CUSTOM)
				self.Owner:SetWalkSpeed(150)
				self.Owner:SetRunSpeed(300)
				if SERVER then
					net.Start("InformSlender", false)
						net.WriteBit( false )
					net.Send(team.GetPlayers(TEAM_SLENDER))
					net.Start("InformProxy", false)
						net.WriteBit( false )
					net.Send(team.GetPlayers(TEAM_PROXY))
					--self.Owner:SendLua("self:GetBlinded() = false")
					--self.Owner:ChatPrint("Unblinded")
				end
				timer.Simple(1, function() if !self:GetBlinded() then hasHitZero = false end end)
				if SERVER then self:SetBlinded(false) end
			end
		end
	end
	
	if self:GetBlinded() then
		if curTime > nextDecay then
			if hasHitZero == false then
				if self.proxyEnergy > 0 then
					self.proxyEnergy = self.proxyEnergy - 1
				elseif self.proxyEnergy == 0 then hasHitZero = true end
			end
			nextDecay = CurTime() + (1/self.EnergyDecay)
		end
	end

	if self.proxyEnergy < 100 then
		if CurTime() >= self.nextRegen then
			--print(self.Owner:Nick(), "Under Next Regen")
			self.nextRegen = CurTime() + 1/self.EnergyRegenRate
			self.proxyEnergy = self.proxyEnergy + 1
		end
	elseif self.proxyEnergy > 100 then
		self.proxyEnergy = 100
	end
	
	--self.Owner:ChatPrint(self.proxyEnergy)
	
end

if CLIENT then 



	function SWEP:TranslateFOV( current_fov )
	
		--current = math.Approach(current,self.Zoom,FrameTime()*10)
	
		return self.Owner:GetFOV() - (current or 0)

	end

	local vecfake = Vector(0, 0, 32000)
	function SWEP:DrawHUD()
	
		local light = Entity(0):GetDTEntity(3)
		
		if light and IsValid(light) then
			light:SetOwner(LocalPlayer())
			light:SetPos(EyePos())
			light:SetAngles(EyeAngles())
		end
		
		for k,v in pairs(team.GetPlayers(TEAM_HUMENS)) do
			local pos = (v:GetPos()+Vector(0,0,74)):ToScreen()
			draw.SimpleText(v:GetPages().."/"..v:GetMaxPages(), "Tahoma_lines23",pos.x, pos.y, Color(215,215,215,250), TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)
		end
	
		for k,v in pairs(team.GetPlayers(TEAM_SLENDER)) do
			local pos = (v:GetPos()+ Vector(0,0,95)):ToScreen()
			draw.SimpleText("SLENDER", "Tahoma_lines23",pos.x, pos.y, Color(215,215,215,250), TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)
		end
		if #ents.FindByClass("slendy") >= 1 then
		for k,v in pairs(ents.FindByClass("slendy")) do
			local pos = (v:GetPos()+ Vector(0,0,95)):ToScreen()
			draw.SimpleText("SLENDER [BOT]", "Tahoma_lines23",pos.x, pos.y, Color(215,215,215,250), TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)
		end
		end
	
		draw.SimpleText(self:GetBlinded() and "Blinded!" or "Not Blinded", "Tahoma_lines60",50, ScrH()-100, self:GetBlinded() and Color(215,15,15,100) or Color(15,215,15,100), TEXT_ALIGN_LEFT,TEXT_ALIGN_CENTER)
		draw.SimpleText("Proxy", "Tahoma_lines30",50, ScrH()-140, self:GetBlinded() and Color(215,15,15,100) or Color(15,215,15,100), TEXT_ALIGN_LEFT,TEXT_ALIGN_CENTER)
		draw.SimpleText(self.proxyEnergy.."%", "Tahoma_lines60",ScrW()-50, ScrH()-100, self:GetBlinded() and Color(215,15,15,100) or Color(15,215,15,100), TEXT_ALIGN_RIGHT,TEXT_ALIGN_CENTER)
		draw.SimpleText("Energy:", "Tahoma_lines30",ScrW()-50, ScrH()-140, self:GetBlinded() and Color(215,15,15,100) or Color(15,215,15,100), TEXT_ALIGN_RIGHT,TEXT_ALIGN_CENTER)

	
	
	end

	function SWEP:DrawWorldModel()
		if LocalPlayer() ~= self.Owner then
			self:DrawModel()
		end
	end


end

net.Receive("InformProxy", function()
	if net.ReadBit() == 0 then
		proxyBlinded = false
	else
		proxyBlinded = true
	end
end)