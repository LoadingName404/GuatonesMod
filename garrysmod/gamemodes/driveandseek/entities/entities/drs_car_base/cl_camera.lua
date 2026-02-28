
local bounds = 4
local trace_maxs = Vector(bounds,bounds,bounds)
local trace_mins = -trace_maxs
local speed_fov_scale = 3000
local speed_fov_scale_firstperson = 9000
local vec_up = Vector(0,0,1)

function ENT:CalcView(ply, origin, angles, fov, znear, zfar)
	local seat = ply:GetVehicle()
	if not IsValid(seat) then return end

	if seat:GetThirdPersonMode() then
		-- Thirdperson camera
		local radius = self.ThirdPersonCameraRadius + self.ThirdPersonCameraRadius*seat:GetCameraDistance()
		local l_ang = self:WorldToLocalAngles(angles)
		local p_ang = ply:GetAngles()
		local dot_up = p_ang:Up():Dot(vec_up)
		angles.p = angles.p*dot_up + l_ang.p*(1-math.abs(dot_up))
		--angles.p = l_ang.p
		angles.y = l_ang.y + p_ang.y
		angles.r = 0
		--angles.yaw = angles.yaw - 180
		--angles.yaw = CurTime()*10
		local origin = self:GetPos()

		-- Trace a hull to make sure we don't clip into walls
		local filter = {self, seat}
		if self.Wheels then table.Add(filter, self.Wheels) end
		local tr = util.TraceHull({
			start = origin,
			endpos = origin - angles:Forward()*radius,
			filter = filter,
			mins = trace_mins,
			maxs = trace_maxs,
			--mask = MASK_SOLID_BRUSHONLY,
			collisiongroup = COLLISION_GROUP_INTERACTIVE_DEBRIS,
		})

		return {
			origin = tr.Hit and not tr.StartSolid and tr.HitPos + tr.HitNormal*bounds or tr.HitPos,
			angles = angles,
			fov = fov + fov*(self:GetSmoothedVelocity():Length()/speed_fov_scale),
			znear = znear,
			zfar = zfar,
			drawviewer = true,
		}
	else
		-- Immersive firstperson camera
		return {
			origin = ply:GetAttachment(ply:LookupAttachment("eyes")).Pos,
			angles = angles,
			fov = fov + fov*self:GetSmoothedVelocity():Length()/speed_fov_scale_firstperson,
			znear = znear,
			zfar = zfar,
			drawviewer = true,
		}
	end
end