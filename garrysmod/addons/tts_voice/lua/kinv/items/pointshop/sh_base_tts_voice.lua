ITEM.PrintName = "TTS Voice Base"
ITEM.baseClass = "base_pointshop_item"
ITEM.category = "Voces TTS"
ITEM.stackCount = 1

-- Las clases concretas deben definir:
--   ITEM.static.VoiceId = "es_es_sharvard"   (debe coincidir EXACTO con una key
--                                              del diccionario VOICES en app.py)
--
-- No hace falta sincronizar estado de "equipado" a mano: sv_tts.lua consulta
-- ply:PS2_GetItemInSlot("TTS Voice") en el momento de generar el audio, asi
-- que el inventario/equipo de PS2 ya es la unica fuente de verdad.

-- Restringe este item exclusivamente al slot "TTS Voice" (creado en
-- ps2/modules/tts_voice/sh_slot.lua). Sin esto, PS2 no sabria en que slot
-- puede ir.
function ITEM:CanBeEquippedInSlot( slotName )
	return slotName == "TTS Voice"
end

-- Icono: mismo patron que sh_base_emote_unlock.lua del DLC de ActMod (item
-- "token" plano, no un modelo 3D como los hats). Sin esto, poner
-- ITEM.material en la clase concreta no alcanza -- base_pointshop_item no
-- sabe usarlo y sigue mostrando el placeholder rojo.
function ITEM.static:GetPointshopIconControl( )
	return "DPointshopMaterialIcon"
end

function ITEM.static:GetPointshopLowendIconControl( )
	return "DPointshopMaterialIcon"
end

function ITEM.static:GetPointshopIconDimensions( )
	return Pointshop2.GenerateIconSize( 4, 4 )
end

function ITEM:getIcon( )
	self.icon = vgui.Create( "DPointshopMaterialInvIcon" )
	self.icon:SetItem( self )
	return self.icon
end
