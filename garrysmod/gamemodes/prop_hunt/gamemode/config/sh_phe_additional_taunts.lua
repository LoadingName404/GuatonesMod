-- In here you can add two team taunts without seperating them.
local taunts = {}

-- Begin Table: Hunters
taunts.Hunter = {
	["Guuuh!"]						=	"vo/k_lab/ba_guh.wav",
	["If you See Dr. Breen"]		= 	"taunts/guatones/hunters/ba_tellbreen.wav"
	["Callate mierda WMV"]			= 	"taunts/guatones/hunters/callate_mierda_wmv.wav"
	["Homero Chino"]				= 	"taunts/guatones/hunters/homero_chino.wav"
	["Prowler"]						= 	"taunts/guatones/hunters/prowler.wav"
	["Las reglas del chat"]			= 	"taunts/guatones/hunters/reglas_del_chat.wav"
	-- Add more Hunters Taunt here...
}
-- Begin Table: Props
taunts.Props = {
	["Windows XP Shutdown"]			=	"taunts/ph_enhanced/ext_xp_off.wav",
	["Windows XP Startup"]			=	"taunts/ph_enhanced/ext_xp_start.wav",
	["Callate mierda"]				=	"taunts/guatones/callate_mierda.wav",
	["Chupame la corneta"]			=	"taunts/guatones/chupame_la_corneta.wav",
	["Estaba viendo porno"]			=	"taunts/guatones/estaba_viendo_porno.wav",
	["Allanamiento corxea"]			=	"taunts/guatones/gope_corxea.wav",
	["Llamada marulete"]			=	"taunts/guatones/llamada_marulete.wav",
	["Maraca kike"]					=	"taunts/guatones/maraca_kike.wav",
	["German callense pendejos"]	=	"taunts/guatones/pendejos_de_mierda.wav"
	["Trololo corxea"]				=	"taunts/guatones/trololo_corxea.wav"
	["Wenapo"]	=	"taunts/guatones/wena_po.wav"
}

-- if everything's done with above, let's add them as the list. 
-- They will be automatically added as soon as the game loads!
for propTaunt,propPath in pairs(taunts.Props) do list.Set("PHE.CustomPropTaunts", propTaunt, propPath) end
for hunterTaunt,hunterPath in pairs(taunts.Hunter) do list.Set("PHE.CustomHunterTaunts", hunterTaunt, hunterPath) end


-- You can also add your custom taunts outside from this scope with your own [ list.Set("PHE.Custom<Prop/Hunter>Taunts", "Taunt Name", "Your Taunt Path") ]