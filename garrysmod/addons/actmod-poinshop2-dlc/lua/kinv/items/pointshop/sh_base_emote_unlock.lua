ITEM.PrintName = "Emote Unlock Base"
ITEM.baseClass = "base_pointshop_item"
ITEM.category = "Emotes"
ITEM.stackCount = 1

-- Las clases concretas deben definir:
--   ITEM.static.EmoteIds = { "amod_fortnite_xxx", ... }  (uno o mas nombres de act de ActMod, sin ".png")
--   ITEM.material = "ruta/al/icono.png"

function ITEM.static:GetPointshopIconControl( )
	return "DPointshopMaterialIcon"
end

function ITEM.static:GetPointshopLowendIconControl( )
	return "DPointshopMaterialIcon"
end

function ITEM:getIcon( )
	self.icon = vgui.Create( "DPointshopMaterialInvIcon" )
	self.icon:SetItem( self )
	return self.icon
end

-- Solo es un token de propiedad: el desbloqueo lo revisa
-- ps2/modules/actmod_integration mientras el item siga en el inventario.
function ITEM:CanBeUsed( )
	return false
end
