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

-- Icono mas grande en la grilla de la tienda (default de base_pointshop_item es 2x2,
-- igual que los hats de PS2 en sh_base_hat.lua) — util para que se note el gif/vtf animado.
function ITEM.static:GetPointshopIconDimensions( )
	return Pointshop2.GenerateIconSize( 4, 4 )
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
