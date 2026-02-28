local ENTITY = FindMetaTable("Entity")

local ANTISTUCK_CHECK_FREQUENCY = 2

function ENTITY:GetAllAttachedEntities()
	local entities = table.GetKeys(constraint.GetAllConstrainedEntities(self))
	for k,v in pairs(self:GetChildren()) do table.insert(entities, v) end
	return entities
end

function ENTITY:HasSpace(filter)
	local mins, maxs = self:WorldSpaceAABB()
	local filter = filter or self:GetAllAttachedEntities()

	local tr = util.TraceHull({
		start = vector_origin,
		endpos = vector_origin,
		mins = mins,
		maxs = maxs,
		filter = filter,
		ignoreworld = true,
	})
	return not tr.Hit
end

function ENTITY:EnableAntiStuck()
	local entities = self:GetAllAttachedEntities()
	for k,v in pairs(entities) do
		if not v.drs_OldCollisionGroup then v.drs_OldCollisionGroup = v:GetCollisionGroup() end
		v:SetCollisionGroup(COLLISION_GROUP_INTERACTIVE_DEBRIS)
	end

	local nextcheck = CurTime() + ANTISTUCK_CHECK_FREQUENCY
	local id = self:EntIndex()
	hook.Add("Think", "drs_AntiStuckThink_"..id, function()
		if CurTime() < nextcheck then return end
		if not IsValid(self) then hook.Remove("Think", "drs_AntiStuckThink_"..id) return end
		if self:HasSpace(entities) then
			for k,v in pairs(entities) do
				v:SetCollisionGroup(v.drs_OldCollisionGroup)
				v.drs_OldCollisionGroup = nil
			end
			hook.Remove("Think", "drs_AntiStuckThink_"..id)
		end
		nextcheck = CurTime() + ANTISTUCK_CHECK_FREQUENCY
	end)
end