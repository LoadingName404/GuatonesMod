--[[
	Block hooks that weren't created by the gamemode
]]
local comp = CreateConVar("LIDAR_CompatibilityMode", 1, {FCVAR_REPLICATED, FCVAR_ARCHIVE})
if !comp:GetBool() then print("Compatibility CVar is off") return end
if hookAdd_old then return end
hookAdd_old = hook.Add
local bc = 0
function hookAdd_detour(hook, name, func)
	if !func then return end
	local info = debug.getinfo(func)
	if info.source:find("lidar") then
		hookAdd_old(hook, name, func)
	else
		bc = bc+1
	end
end
hook.Add = hookAdd_detour
timer.Simple(1, function() print("Blocked ",bc," hooks") end)

timer.Simple(2, function()
	bc = 0
	for k,v in pairs(hook.GetTable()) do
		for l,b in pairs(v) do
			local src = debug.getinfo(b).source
			if !src:find("lidar") and !src:find("lua/includes") and !src:find("gamemodes/sandbox") then
				hook.Remove(k, l)
				bc = bc+1
			end
		end
	end
	print("Removed ",bc," hooks")
end)