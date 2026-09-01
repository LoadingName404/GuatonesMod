-- Mismo patron que lua/ps2/modules/pointshop2/playermodel/sh_slot.lua (slot
-- "Model") del core de PS2: un slot exclusivo para una sola clase base.
Pointshop2.AddEquipmentSlot( "TTS Voice", function( item )
	return instanceOf( Pointshop2.GetItemClassByName( "base_tts_voice" ), item )
end, 5 )
