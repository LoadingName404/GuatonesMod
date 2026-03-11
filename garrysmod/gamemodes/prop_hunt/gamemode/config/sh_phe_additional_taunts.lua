-- In here you can add two team taunts without seperating them.
local taunts = {}

-- Begin Table: Hunters
taunts.Hunter = {
	["Guuuh!"]						=	"vo/k_lab/ba_guh.wav",
	["If you See Dr. Breen"]		= 	"vo/k_lab/ba_tellbreen.wav",
	["Callate Mierda WMV"]			= 	"taunts/guatones/hunters/callate_mierda_wmv.wav",
	["Homero Chino"]				= 	"taunts/guatones/hunters/homero_chino.wav",
	["Pacos Comida"]				= 	"taunts/guatones/hunters/paco_comase.wav",
	["Pacos Pico"]					= 	"taunts/guatones/hunters/paco_pico.wav",
	["Pendejo de Mierda"]			= 	"taunts/guatones/hunters/pendejo_de_mierda.wav",
	["Prowler"]						= 	"taunts/guatones/hunters/prowler.wav",
	["Rata Culia Asquerosa"]		= 	"taunts/guatones/hunters/rata_culia_asquerosa.wav",
	["Reglas del Chat"]			    = 	"taunts/guatones/hunters/reglas_del_chat.wav",
	-- Add more Hunters Taunt here...
}
-- Begin Table: Props
taunts.Props = {
	["Windows XP Shutdown"]			=	"taunts/ph_enhanced/ext_xp_off.wav",
	["Windows XP Startup"]			=	"taunts/ph_enhanced/ext_xp_start.wav",

	["Arde Papi"] 					= "taunts/guatones/props/arde_papi.wav",
	["Callate Mierda"] 				= "taunts/guatones/props/callate_mierda.wav",
	["Cumbia Dubstep"] 				= "taunts/guatones/props/cumbia_dubstep.wav",
	["Chao Conchetumare"] 			= "taunts/guatones/props/chao_conchetumare.wav",
	["Chupame La Corneta"] 			= "taunts/guatones/props/chupame_la_corneta.wav",
	["Durito de PS4"]				= "taunts/guatones/props/durito_de_ps4.wav",
	["Estaba viendo Porno"] 		= "taunts/guatones/props/estaba_viendo_porno.wav",
	["Gope Corxea"] 				= "taunts/guatones/props/gope_corxea.wav",
	["Hungry Nigga"] 				= "taunts/guatones/props/hungry_nigga.wav",
	["Kill Chicken"] 				= "taunts/guatones/props/killchicken.wav",
	["Llamada Marulete"] 			= "taunts/guatones/props/llamada_marulete.wav",
	["Maraca Kike"] 				= "taunts/guatones/props/maraca_kike.wav",
	["Meo Melone"] 			    	= "taunts/guatones/props/meo_melone.wav",
	["Mencho"] 				        = "taunts/guatones/props/mencho.wav",
	["Muuaa"] 						= "taunts/guatones/props/muuaa.wav",
	["Pendejos de Mierda"] 			= "taunts/guatones/props/pendejos_de_mierda.wav",
	["Riete un Poquito"] 			= "taunts/guatones/props/riete_un_poquito.wav",
	["Suspension Permanente"] 		= "taunts/guatones/props/suspension_permanente.wav",
	["Trololo Corxea"] 				= "taunts/guatones/props/trololo_corxea.wav",
	["Uyui!"] 						= "taunts/guatones/props/uyui.wav",
	["Wena Po"] 					= "taunts/guatones/props/wena_po.wav",
	["Woman Shriek"] 				= "taunts/guatones/props/woman_shriek.wav",
}

-- if everything's done with above, let's add them as the list. 
-- They will be automatically added as soon as the game loads!
for propTaunt,propPath in pairs(taunts.Props) do list.Set("PHE.CustomPropTaunts", propTaunt, propPath) end
for hunterTaunt,hunterPath in pairs(taunts.Hunter) do list.Set("PHE.CustomHunterTaunts", hunterTaunt, hunterPath) end


-- You can also add your custom taunts outside from this scope with your own [ list.Set("PHE.Custom<Prop/Hunter>Taunts", "Taunt Name", "Your Taunt Path") ]
