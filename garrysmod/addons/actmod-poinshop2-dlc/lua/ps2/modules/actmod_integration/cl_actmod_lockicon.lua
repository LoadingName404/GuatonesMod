-- Reutiliza el candado visual nativo de ActMod (A_AM.ActMod.ActLck + GetTable_Avs,
-- ver am_actmod.lua/am_actmod_vgi.lua) para los emotes vendidos como base_emote_unlock.
-- Esto es solo UX (icono de candado + bloqueo del click); el bloqueo real y
-- autoritativo esta en sv_actmodhooks.lua (ActMod_sv_DontStartAct).
if not A_AM or not A_AM.ActMod then return end

local LOCK_PREFIX = "PS2_"

-- className (KInventory.Items key) -> lista de EmoteIds, para cada item que
-- herede de base_emote_unlock (un item puede desbloquear varios emotes = pack)
local function GetLockedEmoteClasses( )
	local list = {}
	for className, itemClass in pairs( KInventory.Items ) do
		if itemClass.EmoteIds then
			list[className] = itemClass.EmoteIds
		end
	end
	return list
end

-- El estado de propiedad real vive en 1 sola entrada por className
-- (LOCK_PREFIX..className). Ademas, por cada EmoteId del pack se crea una
-- entrada ActLck/GetTable_Avs propia (LOCK_PREFIX..className.."#"..i) que
-- apunta a ese emote puntual, para que LokTabData (usado por el resto de
-- menus nativos, ej. menu_about.lua/menu_change.lua) tambien lo detecte.
-- Todas las entradas de un mismo item comparten siempre el mismo "ok".
local function SetOwnershipStatus( ply, className, isOwned )
	local ok = isOwned and "Done" or "no"

	local canonicalKey = LOCK_PREFIX .. className
	ply.GetTable_Avs[canonicalKey] = ply.GetTable_Avs[canonicalKey] or { ok = ok, ing = 0 }
	ply.GetTable_Avs[canonicalKey].ok = ok

	for i in ipairs( GetLockedEmoteClasses( )[className] or {} ) do
		local key = LOCK_PREFIX .. className .. "#" .. i
		ply.GetTable_Avs[key] = ply.GetTable_Avs[key] or { ok = ok, ing = 0 }
		ply.GetTable_Avs[key].ok = ok
	end
end

local function EnsureLockEntries( )
	local ply = LocalPlayer( )
	if not IsValid( ply ) then return end

	ply.GetTable_Avs = ply.GetTable_Avs or A_AM.ActMod.Aptmp

	for className, emoteIds in pairs( GetLockedEmoteClasses( ) ) do
		for i, emoteId in ipairs( emoteIds ) do
			local key = LOCK_PREFIX .. className .. "#" .. i
			A_AM.ActMod.ActLck[key] = { T1 = emoteId .. ".png", T2 = "" }
		end

		-- default "no" si todavia no sabemos el estado real (SyncLocks lo corrige despues)
		if not ply.GetTable_Avs[ LOCK_PREFIX .. className ] then
			SetOwnershipStatus( ply, className, false )
		end
	end
end

hook.Add( "InitPostEntity", "PS2ActMod_InitLockEntries", EnsureLockEntries )

net.Receive( "PS2ActMod_SyncLocks", function( )
	local owned = net.ReadTable( )

	local ply = LocalPlayer( )
	if not IsValid( ply ) then return end

	EnsureLockEntries( )
	if not ply.GetTable_Avs then return end

	for className, isOwned in pairs( owned ) do
		SetOwnershipStatus( ply, className, isOwned )
	end
end )

--[[
	El candado nativo (icono + bloqueo de click en el menu de emotes) solo se
	calcula si "actmod_sv_avs" > 0 (ver el `if GetConVar("actmod_sv_avs")...`
	que envuelve el `timer.Simple` que setea `e.GLok` en menu_emotes.lua /
	menu_emotes_vr.lua). En este servidor esa convar esta en 0, asi que ese
	timer nunca corre y `e.GLok` se queda en nil -> el click pasa de largo.

	Sin embargo el chequeo `if s.GLok == true then A_AM.ActMod:ASa(s) return end`
	dentro de e.DoClick SI es incondicional. Por eso alcanza con forzar
	`panel.GLok` nosotros mismos sobre los botones del menu ya abierto,
	sin depender de esa convar ni tocar menu_emotes.lua.
]]
local function ForEachDescendant( panel, fn )
	if not IsValid( panel ) then return end
	for _, child in ipairs( panel:GetChildren( ) ) do
		fn( child )
		ForEachDescendant( child, fn )
	end
end

local function GetLockedEmoteMap( ) -- ActoJi normalizado -> className
	local map = {}
	for className, itemClass in pairs( KInventory.Items ) do
		if itemClass.EmoteIds then
			for _, emoteId in ipairs( itemClass.EmoteIds ) do
				map[ A_AM.ActMod:ReString( emoteId ) ] = className
			end
		end
	end
	return map
end

-- DEBUG TEMPORAL: instrumentacion pura (no cambia el calculo de GLok), solo
-- para ver si esta funcion realmente corre y que encuentra. Se puede borrar
-- una vez resuelto el bug de "actmod_sv_avs 0".
local function DebugLog( ... )
	if not GetConVar( "ps2actmod_debug" ) or not GetConVar( "ps2actmod_debug" ):GetBool( ) then return end
	local args = { ... }
	for i, v in ipairs( args ) do args[i] = tostring( v ) end
	MsgC( Color( 255, 255, 0 ), "[PS2ActMod][EnforceMenuLocks] ", table.concat( args ), "\n" )
end

local function EnforceMenuLocks( )
	local Actoji = A_AM.ActMod.Actoji
	if not Actoji or not IsValid( Actoji.Frame ) then
		DebugLog( "abort: Actoji.Frame no valido" )
		return
	end

	local ply = LocalPlayer( )
	if not IsValid( ply ) or not ply.GetTable_Avs then
		DebugLog( "abort: ply invalido o sin GetTable_Avs" )
		return
	end

	local lockMap = GetLockedEmoteMap( )
	if not next( lockMap ) then
		DebugLog( "abort: lockMap vacio" )
		return
	end

	local matched = 0
	ForEachDescendant( Actoji.Frame, function( panel )
		local actoji = panel.Actoji
		if not isstring( actoji ) then return end

		local className = lockMap[ A_AM.ActMod:ReString( actoji ) ]
		if not className then return end

		matched = matched + 1
		local entry = ply.GetTable_Avs[ LOCK_PREFIX .. className ]
		local newVal = not entry or entry.ok ~= "Done"
		panel.GLok = newVal
		DebugLog( string.format(
			"panel=%s actoji=%s className=%s entry.ok=%s GLok seteado a %s (releido=%s)",
			tostring( panel ), tostring( actoji ), tostring( className ),
			entry and tostring( entry.ok ) or "nil", tostring( newVal ), tostring( panel.GLok )
		) )
	end )

	DebugLog( "run completo, matches=", matched )
end

local nextEnforceCheck = 0
hook.Add( "Think", "PS2ActMod_EnforceMenuLocks", function( )
	if CurTime( ) < nextEnforceCheck then return end
	nextEnforceCheck = CurTime( ) + 0.25
	EnforceMenuLocks( )
end )
