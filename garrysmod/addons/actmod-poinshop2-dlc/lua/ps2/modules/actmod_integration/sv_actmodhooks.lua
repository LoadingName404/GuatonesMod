-- Puente PS2 <-> ActMod. No toca lua/actmod/*, solo usa los hooks de extension
-- que el propio ActMod ya expone en bessys/am_sys_1_sv.lua (AAStart):
--   ActMod_sv_DontStartAct / ActMod_sv_DontStartGesture -> devolver true cancela el emote.
if not A_AM or not A_AM.ActMod then return end

util.AddNetworkString( "PS2ActMod_SyncLocks" )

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

local function PlayerOwnsItemClass( ply, className )
	if not ply.PS2_Inventory then return false end
	for _, item in pairs( ply.PS2_Inventory:getItems( ) ) do
		if item.class.className == className then
			return true
		end
	end
	return false
end

local function SendLockState( ply )
	if not IsValid( ply ) or not ply:IsPlayer( ) then return end

	local owned = {}
	for className in pairs( GetLockedEmoteClasses( ) ) do
		owned[className] = PlayerOwnsItemClass( ply, className )
	end

	net.Start( "PS2ActMod_SyncLocks" )
	net.WriteTable( owned )
	net.Send( ply )
end

-- Se dispara cuando ps2/server/sv_pointshopcontroller.lua termina de cargar
-- el inventario y equipo del jugador (ver hook.Run("PS2_PlayerFullyLoaded", ply)).
hook.Add( "PS2_PlayerFullyLoaded", "PS2ActMod_SyncLocksOnLoad", SendLockState )

hook.Add( "PS2_PurchasedItem", "PS2ActMod_SyncLocksOnPurchase", function( ply )
	SendLockState( ply )
end )

local function IsEmoteLocked( actString )
	local wanted = A_AM.ActMod:ReString( actString )
	for className, emoteIds in pairs( GetLockedEmoteClasses( ) ) do
		for _, emoteId in ipairs( emoteIds ) do
			if A_AM.ActMod:ReString( emoteId ) == wanted then
				return className
			end
		end
	end
	return nil
end

local function GetItemDisplayName( className )
	local itemClass = KInventory.Items[ className ]
	return itemClass and itemClass.PrintName or className
end

local function BlockIfNotOwned( ply, actString )
	local className = IsEmoteLocked( actString )
	if not className then return end

	if not PlayerOwnsItemClass( ply, className ) then
		if ply:IsPlayer( ) and not ply:IsBot( ) then
			ply:PrintMessage( 3, string.format(
				"(ActMod)!: Ese emote esta bloqueado. Compra \"%s\" en la Pointshop para desbloquearlo.",
				GetItemDisplayName( className )
			) )
		end
		return true
	end
end

hook.Add( "ActMod_sv_DontStartAct", "PS2ActMod_BlockLockedEmotes", function( ply, actString )
	return BlockIfNotOwned( ply, actString )
end )

hook.Add( "ActMod_sv_DontStartGesture", "PS2ActMod_BlockLockedGestures", function( ply, actString )
	return BlockIfNotOwned( ply, actString )
end )
