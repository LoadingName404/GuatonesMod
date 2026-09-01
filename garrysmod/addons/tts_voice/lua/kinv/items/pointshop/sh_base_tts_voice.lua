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

-- Sin icono/material propio todavia: hereda el placeholder (rectangulo rojo)
-- de base_pointshop_item. Para items reales, agregar un material en
-- materials/ y overridear ITEM:getIcon() / ITEM.static:GetPointshopIconControl()
-- igual que hace sh_base_hat.lua o el sh_base_emote_unlock.lua del DLC de ActMod.
