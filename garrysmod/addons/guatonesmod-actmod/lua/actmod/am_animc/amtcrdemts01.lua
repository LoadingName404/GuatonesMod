// Emotes/Dances other (commissions)
// 2026-AM4|1639|148635
return{
	["tde_dbullymaguire"] = {
		Config = {
			Anim = "amod_am4_bullymaguiredance",Name = "Bully Maguire Dance",class = 1,isNew = true,Repeat = true
			,CList = { Title = "AM4 Expansion Pack",Icon = "actmod/imgl/ic.png",Background = "actmod/imgl/b1.jpg",BColor = Color(0,0,0,100) }
		}
		,About = { Author = "AhmedMake_400",Version = "2.3" } ,Camera = { Follow = false,Transition = 1.1 } ,Coop = { Sync = true }
		,Custom = { Anim = { Cycle = 0 },Sound = { Time1 = 19.6 } }
		,Sounds = { Start = { Sound = "actmod/i_act/am4/tde/BullyMaguireDance.mp3" } }
	}
	
	,["tde_dicwit"] = {
		Config = { Anim = "Amod_AM4_DICWit",Name = "I Cant Wait Feat GUMI",CList = { Title = "AM4 Expansion Pack" },class = 1,isNew = true }
		,About = { Author = "AhmedMake400" ,Version = "4.3" } ,Camera = { Transition = 1.5 } ,Coop = { Sync = true }
		,Custom = { Anim = { Time2 = 7.375,Cycle = 0.2745901639344262 },Sound = { Time1 = 47.68366,Time2 = 44.892 } }
		,Sounds = {
			Start = { Sound = "actmod/i_act/am4/tde/DICWit_1.mp3" }
			,StartExtra = { Sound = "actmod/i_act/am4/tde/DICWit_2.mp3" ,Delay = 2.791 }
			,Repeat = { Sound = "actmod/i_act/am4/tde/DICWit_2.mp3" }
		}
	}
	
	,["tde_thomman"] = {
		Config = { Anim = "amod_am4_thomman",Name = "Thicc Omni Man",class = 3,isNew = true,Repeat = true,CList = {Title="ActMod Commission Hub",OFtn=true} }
		,About = { Author = "AhmedMake400",Version = "3.5" } ,Camera = { Follow = false,Transition = 1.8 } ,Coop = { Sync = true }
		,Sounds = { Start = { Sound = "actmod/i_act/am4/tde/ThiccOmniMan01.mp3" } }
	}
}
