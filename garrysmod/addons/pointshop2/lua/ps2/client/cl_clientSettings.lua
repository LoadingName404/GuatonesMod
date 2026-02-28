Pointshop2.ClientSettings = {}

Pointshop2.ClientSettings.SettingsTable = {
	BasicSettings = {
		info = {
			label = "Ajustes Generales"
		},
		LowendMode = {
			tooltip = "Simplifica todos los íconos para optimizar el rendimiento.",
			label = "Lowend Mode", 
			value = false
		},
		DrawDistance = {
			value = 20000,
			tooltip = "Distancia a la que se renderizan los objetos de PAC.",
			label = "Distancia de renderizado de los objetos",
		},
		VisualsDisabled = {
			label = "Deshabilitar elementos visuales",
			tooltip = "Desactiva todos los elementos visuales de Pointshop2 dentro del juego (estelas, sombreros, mascotas, etc.).",
			value = false
		},
		AutoconfirmSale = {
			label = "Autoconfirmar venta de objetos",
			tooltip = "Desactiva la confirmación al vender un objeto.",
			value = false
		},
		HoverPanelEnabled = {
			label = "Mostrar panel al pasar el cursor",
			tooltip = "Muestra información en el inventario al pasar el cursor.",
			value = false
		}
	}, 
}

function Pointshop2.ClientSettings.SaveSettings( settings )
	Pointshop2.ClientSettings.Settings = settings
	file.Write( "pointshop2-settings.txt", util.TableToJSON( settings ) )
end

function Pointshop2.ClientSettings.LoadSettings( )
	local settings = util.JSONToTable( file.Read( "pointshop2-settings.txt" ) or "{}" )
	
	Pointshop2.ClientSettings.Settings = {}
	Pointshop2.recursiveSettingsInitialize( Pointshop2.ClientSettings.SettingsTable, settings, Pointshop2.ClientSettings.Settings )
	hook.Run( "PS2_ClientSettingsUpdated" )
	
	KLogf( 5, "[PS2] Loaded client settings" )
end

function Pointshop2.ClientSettings.GetSetting( path )
	return Pointshop2.ClientSettings.Settings[path]
end

hook.Add( "PS2_ClientSettingsUpdated", "UpdatePACConvars", function( )
	RunConsoleCommand( "pac_draw_distance", Pointshop2.ClientSettings.GetSetting( "BasicSettings.DrawDistance" ) )
	if IsValid( Pointshop2.Menu ) then
		if Pointshop2.Menu.LowendModeEnabled != Pointshop2.ClientSettings.GetSetting( "BasicSettings.LowendMode" ) then
			Pointshop2.Menu:Remove( )
			Pointshop2.OpenMenu( )
		end
	end
end )

hook.Add("OnReloaded", "reloadsettingsclient", function()
	if LibK.Debug then
		Pointshop2.ClientSettings.LoadSettings( )		
	end
end)