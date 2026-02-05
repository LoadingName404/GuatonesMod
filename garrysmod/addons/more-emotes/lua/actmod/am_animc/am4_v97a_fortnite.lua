return{
	["fortnite_tangle"] = {
		Config = {
			Anim = "amod_fortnite_tangle"
			,Name = "Dreamy Keys"
			,class = 7
			,isNew = true
		}
		,About = {
			Author = "AhmedMake_400"
			,Version = "9.71"
		}
		,Camera = { Transition = 1.5 }
		,Custom = {
			Anim = {
				Time2 = 8.3
				,Cycle = 0.08602150529623
			}
			,Sound = {
				Time1 = 34
				,Time2 = 33.2
			}
		}
		,Coop = { Sync = true }
		,Sounds = {
			Start = { Sound = "actmod/i_act/am4/fortnite/Emote_Tangle_Music_Intro.mp3" ,Delay = 0.03 }
			,StartExtra = { Sound = "actmod/i_act/am4/fortnite/Emote_Tangle_Music_Loop.mp3" ,Delay = 0.8 }
			,Repeat = { Sound = "actmod/i_act/am4/fortnite/Emote_Tangle_Music_Loop.mp3" }
		}
	}
	
	,["fortnite_fresh"] = {
		Config = {
			Anim = "amod_fortnite_fresh"
			,Name = "Fresh"
			,class = 7
			,isNew = true
			,Repeat = true
		}
		,About = {
			Author = "AhmedMake_400"
			,Version = "9.71"
		}
		,Camera = { Transition = 1.5 }
		,Coop = { Sync = true }
		,Sounds = { Start = { Sound = "actmod/i_act/am4/fortnite/emote_fresh_music01.mp3" } }
	}

	,["fortnite_bbd"] = {
		Config = {
			Anim = "amod_fortnite_bbd"
			,Name = "Billy Bounce"
			,class = 7
			,isNew = true
		}
		,About = {
			Author = "AhmedMake_400"
			,Version = "9.71"
		}
		,Camera = { Transition = 1.5 }
		,Custom = {
			Anim = { Cycle = 0 }
			,Sound = { Time1 = 11.23333*2 }
		}
		,Movement = {
			Type = 3
			,Speed = 60
			,Motion = {
				Static = "amod_fortnite_bbd"
				,Walk = "amod_fortnite_bbd_walk"
			}
		}
		,Coop = {
			Sync = true
			,MaxDist = 200
		}
		,Sounds = { Start = { Sound = "actmod/i_act/am4/fortnite/Emote_BillyBounce_01.mp3" } }
	}
	
	,["fortnite_outburst"] = {
		Config = {
			Anim = "amod_fortnite_outburst"
			,Name = "Lo-fi Headbang"
			,class = 7
			,isNew = true
		}
		,About = {
			Author = "AhmedMake_400"
			,Version = "9.71"
		}
		,Camera = { Transition = 1 }
		,Custom = {
			Anim = {
				Time2 = 6.23333
				,Cycle = 0.24596774578094
			}
			,Sound = {
				Time1 = 8.26666
				,Time2 = 6.23333
			}
		}
		,Coop = { Sync = true }
		,Sounds = {
			Start = { Sound = "actmod/i_act/am4/fortnite/Emote_Outburst_Music_1.mp3" ,Delay = 0 }
			,StartExtra = { Sound = "actmod/i_act/am4/fortnite/Emote_Outburst_Music_2.mp3" ,Delay = 2.03333 }
			,Repeat = { Sound = "actmod/i_act/am4/fortnite/Emote_Outburst_Music_2.mp3" }
		}
	}
	
	,["fortnite_hi_five"] = {
		Config = {
			Anim = "amod_fortnite_hi_five_1"
			,Name = "High Five"
			,class = 7
			,isNew = true
		}
		,About = {
			Author = "AhmedMake_400"
			,Version = "9.71"
		}
		,Camera = { Transition = 1 }
		,Custom = {
			Anim = {
				Time2 = 0.66667
				,Cycle = 0.6
			}
		}
		,Coop = {
			Sync = true
			,Reverse = true
			,YourAnim = "fortnite_hi_five_s1"
			,OtherAnim = "fortnite_hi_five_s2"
			,ReplaySelf = true
			,NoRepetition = true
			,MaxPlayers = 1
			,SoundOther = true
			,AddAngY_You = 20
			,AddAngY_Other = 20
			,TryFixPos = {
				["+Forward"] = true
				,["*add"] = 1.05
				,["Ani1"] = "amod_fortnite_hi_five_2" ,["Ani2"] = "amod_fortnite_hi_five_2" ,["Cycl"] = 0.4
				,["Bip1"] = "ValveBiped.Bip01_R_Hand" ,["Bip2"] = "ValveBiped.Bip01_R_Hand"
			}
		}
		,Sounds = { Start = { Sound = "actmod/i_act/am4/fortnite/Emote_High_Five_0.mp3" ,Delay = 0.1 } }
	}
	,["fortnite_hi_five_s1"] = {
		Config = {
			Anim = "amod_fortnite_hi_five_2"
			,Name = "High Five"
			,class = -1
			,Repeat = false
		}
		,Camera = { Transition = 2 }
		,Sounds = { Start = { Sound = "actmod/i_act/am4/fortnite/Emote_High_Five_2.mp3" ,Delay = 0 } }
	}
	,["fortnite_hi_five_s2"] = {
		Config = {
			Anim = "amod_fortnite_hi_five_2"
			,Name = "High Five"
			,class = -1
			,Repeat = false
		}
		,Camera = { Transition = 2 }
		,Sounds = { Start = { Sound = "actmod/i_act/am4/fortnite/Emote_High_Five_1.mp3" ,Delay = 0 } }
	}
	
	,["fortnite_asteroid"] = {
		Config = {
			Anim = "amod_fortnite_asteroid"
			,Name = "Deep Explorer"
			,class = 7
			,isNew = true
		}
		,About = {
			Author = "AhmedMake_400"
			,Version = "9.71"
		}
		,Camera = { Transition = 1.5 }
		,Custom = {
			Anim = {
				Time2 = 12.8
				,Cycle = 0.03274559
			}
			,Sound = {
				Time1 = 13.23333
				,Time2 = 12.8
			}
		}
		,Coop = { Sync = true }
		,Sounds = {
			Start = {
				Sound = "actmod/i_act/am4/fortnite/Emote_Asteroid_I.mp3"
				,Delay = 0.05
			}
			,StartExtra = { Sound = "actmod/i_act/am4/fortnite/Emote_Asteroid_L.mp3" ,Delay = 0.45 }
			,Repeat = { Sound = "actmod/i_act/am4/fortnite/Emote_Asteroid_L.mp3" }
		}
	}
	
	,["fortnite_zippy"] = {
		Config = {
			Anim = "amod_fortnite_zippy"
			,Name = "Rambunctious"
			,class = 7
			,isNew = true
		}
		,About = {
			Author = "AhmedMake_400"
			,Version = "9.71"
		}
		,Camera = { Transition = 1.5 }
		,Custom = {
			Anim = { Cycle = 0 }
			,Sound = { Time1 = 3.66667*2 }
		}
		,Movement = {
			Type = 3
			,Speed = 60
			,Motion = {
				Static = "amod_fortnite_bbd"
				,Walk = "amod_fortnite_bbd_walk"
			}
		}
		,Coop = {
			Sync = true
			,MaxDist = 200
		}
		,Sounds = { Start = { Sound = "actmod/i_act/am4/fortnite/emote_zippy_01.mp3" } }
	}
	
	,["fortnite_happywave"] = {
		Config = {
			Anim = "amod_fortnite_happywave"
			,Name = "Hello Friend"
			,class = 7
			,isNew = true
		}
		,About = {
			Author = "AhmedMake_400"
			,Version = "9.71"
		}
		,Camera = { Transition = 1.5 }
		,Custom = {
			Anim = {
				Time2 = 2.33333
				,Cycle = 0.22222
			}
			,Sound = {
				Time1 = 2.33333
			}
		}
		,Sounds = {
			Start = { Sound = "actmod/i_act/am4/fortnite/Emote_HappyWave_L.mp3" ,Delay = 0.66667 }
			,Repeat = { Sound = "actmod/i_act/am4/fortnite/Emote_HappyWave_L.mp3" }
		}
	}
	
	
	,["fortnite_kelplinen_c"] = {
		Config = {
			Anim = "amod_fortnite_kelplinen_c"
			,Name = "Empty Out Your Pockets"
			,class = 7
			,isNew = true
		}
		,About = {
			Author = "AhmedMake_400"
			,Version = "9.72"
		}
		,Camera = { Transition = 1.5 }
		,Custom = {
			Anim = {
				Time2 = 10.43333
				,Cycle = 0.0339506172839506
			}
			,Sound = {
				Time1 = 21.23333
				,Time2 = 20.86666
			}
		}
		,Coop = { Sync = true }
		,Sounds = {
			Start = { Sound = "actmod/i_act/am4/fortnite/Emote_KelpLinen_C_Intro.mp3" ,Delay = 0 }
			,StartExtra = { Sound = "actmod/i_act/am4/fortnite/Emote_KelpLinen_C_Loop.mp3" ,Delay = 0.36667 }
			,Repeat = { Sound = "actmod/i_act/am4/fortnite/Emote_KelpLinen_C_Loop.mp3" }
		}
	}
	
	,["fortnite_electroswing"] = {
		Config = {
			Anim = "amod_fortnite_electroswing"
			,Name = "Electro Swing"
			,class = 7
			,isNew = true
		}
		,About = {
			Author = "AhmedMake_400"
			,Version = "9.72"
		}
		,Camera = { Transition = 1.5 }
		,Custom = {
			Anim = { Cycle = 0 }
			,Sound = { Time1 = 16 }
		}
		,Coop = { Sync = true }
		,Sounds = { Start = { Sound = "actmod/i_act/am4/fortnite/Emotes_ElectroSwing.mp3" } }
	}
	
	,["fortnite_halftime"] = {
		Config = {
			Anim = "amod_fortnite_halftime"
			,Name = "Oblivion"
			,class = 7
			,isNew = true
		}
		,About = {
			Author = "AhmedMake_400"
			,Version = "9.72"
		}
		,Camera = { Transition = 1.5 }
		,Custom = {
			Anim = {
				Time2 = 6.16667
				,Cycle = 0.07960199004975
			}
			,Sound = { Time1 = 24.66667 }
		}
		,Coop = { Sync = true }
		,Sounds = { Start = { Sound = "actmod/i_act/am4/fortnite/Emote_HalfTime_L.mp3" } }
	}
	
	,["fortnite_telenovela"] = {
		Config = {
			Anim = "amod_fortnite_telenovela"
			,Name = "Havana"
			,class = 7
			,isNew = true
		}
		,About = {
			Author = "AhmedMake_400"
			,Version = "9.72"
		}
		,Camera = { Transition = 1.5 }
		,Custom = {
			Anim = {
				Time2 = 9.13333
				,Cycle = 0.06164383561643
			}
			,Sound = {
				Time1 = 19.26
				,Time2 = 18.66
			}
		}
		,Movement = {
			Type = 3
			,Speed = 40
			,Motion = {
				Static = "amod_fortnite_telenovela"
				,Walk = "amod_fortnite_telenovela_walk"
			}
		}
		,Coop = { Sync = true
			,MaxDist = 300 }
		,Sounds = {
			Start = { Sound = "actmod/i_act/am4/fortnite/Emote_Telenovela_1.mp3" }
			,StartExtra = { Sound = "actmod/i_act/am4/fortnite/Emote_Telenovela_2.mp3" ,Delay = 0.6 }
			,Repeat = { Sound = "actmod/i_act/am4/fortnite/Emote_Telenovela_2.mp3" }
		}
	}
	
	,["fortnite_ogrunningman"] = {
		Config = {
			Anim = "amod_fortnite_ogrunningman"
			,Name = "Old School"
			,class = 7
			,isNew = true
		}
		,About = {
			Author = "AhmedMake_400"
			,Version = "9.72"
		}
		,Camera = { Transition = 1.5 }
		,Custom = {
			Anim = { Cycle = 0 }
			,Sound = { Time1 = 31.19 }
		}
		,Coop = { Sync = true }
		,Sounds = {
			Start = { Sound = "actmod/i_act/am4/fortnite/Emote_OGRunningMan_01.mp3" }
		}
	}
	
	,["fortnite_dancediscot3"] = {
		Config = {
			Anim = "amod_fortnite_dancediscot3"
			,Name = "Disco Fever"
			,class = 7
			,isNew = true
		}
		,About = {
			Author = "AhmedMake_400"
			,Version = "9.72"
		}
		,Camera = { Transition = 1.5 }
		,Custom = {
			Anim = { Time2 = 8.76667 ,Cycle = 0.02230483271375 }
			,Sound = { Time1 = 8.54 }
		}
		,Coop = { Sync = true }
		,Sounds = { Start = { Sound = "actmod/i_act/am4/fortnite/Emote_Disco.mp3" ,Delay = 0.4 } }
	}
	
	,["fortnite_tinytremors"] = {
		Config = {
			Anim = "amod_fortnite_tinytremors"
			,Name = "Tiniest Violin"
			,class = 7
			,isNew = true
		}
		,About = {
			Author = "AhmedMake_400"
			,Version = "9.72"
		}
		,Camera = { Transition = 1.5 }
		,Custom = {
			Anim = {
				Time2 = 11.53333
				,Cycle = 0.13715710723192
			}
			,Sound = {
				Time1 = 24.90
				,Time2 = 23.27
			}
		}
		,Sounds = {
			Start = { Sound = "actmod/i_act/am4/fortnite/Emote_TinyTremor_1.mp3" }
			,StartExtra = { Sound = "actmod/i_act/am4/fortnite/Emote_TinyTremor_2.mp3" ,Delay = 1.63 }
			,Repeat = { Sound = "actmod/i_act/am4/fortnite/Emote_TinyTremor_2.mp3" }
		}
	}
	
	,["fortnite_kpopdance_03"] = {
		Config = {
			Anim = "amod_fortnite_kpopdance_03"
			,Name = "Scenario"
			,class = 7
			,isNew = true
		}
		,About = {
			Author = "AhmedMake_400"
			,Version = "9.72"
		}
		,Camera = { Transition = 1.5 }
		,Custom = {
			Anim = { Cycle = 0 }
			,Sound = { Time1 = 32.54 }
		}
		,Coop = { Sync = true }
		,Sounds = { Start = { Sound = "actmod/i_act/am4/fortnite/Emote_KPopDance03.mp3" } }
	}
	
	
	,["fortnite_intensity"] = {
		Config = {
			Anim = "amod_fortnite_intensity"
			,Name = "Intensity"
			,class = 7
			,isNew = true
		}
		,About = {
			Author = "AhmedMake_400"
			,Version = "9.73"
		}
		,Camera = { Transition = 1.1 }
		,Custom = {
			Anim = {
				Time2 = 5.33333
				,Cycle = 0.50920245398773
			}
			,Sound = {
				Time1 = 35.26333
				,Time2 = 28.23
			}
		}
		,Sounds = {
			Start = { Sound = "actmod/i_act/am4/fortnite/emote_Intensity_1.mp3" }
			,StartExtra = { Sound = "actmod/i_act/am4/fortnite/emote_Intensity_2.mp3" ,Delay = 7.03333 }
			,Repeat = { Sound = "actmod/i_act/am4/fortnite/emote_Intensity_2.mp3" }
		}
	}
	
	,["fortnite_fancyfeet"] = {
		Config = {
			Anim = "amod_fortnite_fancyfeet"
			,Name = "Fancy Feet"
			,class = 7
			,isNew = true
		}
		,About = {
			Author = "AhmedMake_400"
			,Version = "9.73"
		}
		,Camera = { Transition = 1.5 }
		,Custom = {
			Anim = { Cycle = 0 }
			,Sound = { Time1 = 16.83 }
		}
		,Coop = { Sync = true }
		,Sounds = { Start = { Sound = "actmod/i_act/am4/fortnite/Emotes_LankyLegs_02.mp3" } }
	}
	
	,["fortnite_chirpingcrickets"] = {
		Config = {
			Anim = "amod_fortnite_chirpingcrickets"
			,Name = "Buddy Holly"
			,class = 7
			,isNew = true
		}
		,About = {
			Author = "AhmedMake_400"
			,Version = "9.73"
		}
		,Camera = { Transition = 1.1 }
		,Custom = {
			Anim = {
				Time2 = 15.86666
				,Cycle = 0.03643724696356
			}
			,Sound = {
				Time1 = 16.46666 
				,Time2 = 15.86666
			}
		}
		,Coop = { Sync = true }
		,Sounds = {
			Start = { Sound = "actmod/i_act/am4/fortnite/Emote_ChirpingCrickets_1.mp3" ,Delay = 0.05 }
			,StartExtra = { Sound = "actmod/i_act/am4/fortnite/Emote_ChirpingCrickets_2.mp3" ,Delay = 0.6 }
			,Repeat = { Sound = "actmod/i_act/am4/fortnite/Emote_ChirpingCrickets_2.mp3" }
		}
	}
	
	,["fortnite_dimeblanketgrace"] = {
		Config = {
			Anim = "amod_fortnite_dimeblanketgrace"
			,Name = "Please Please Please"
			,class = 7
			,isNew = true
		}
		,About = {
			Author = "AhmedMake_400"
			,Version = "9.73"
		}
		,Camera = { Transition = 1.1 }
		,Custom = {
			Anim = {
				Time2 = 8.96667
				,Cycle = 0.08191126279863
			}
			,Sound = {
				Time1 = 36.66668
				,Time2 = 35.86668
			}
		}
		,Coop = { Sync = true }
		,Sounds = {
			Start = { Sound = "actmod/i_act/am4/fortnite/Emote_DimeBlanketGrace_1.mp3" ,Delay = 0.05 }
			,StartExtra = { Sound = "actmod/i_act/am4/fortnite/Emote_DimeBlanketGrace_2.mp3" ,Delay = 0.8 }
			,Repeat = { Sound = "actmod/i_act/am4/fortnite/Emote_DimeBlanketGrace_2.mp3" }
		}
	}
	
	,["fortnite_repetition"] = {
		Config = {
			Anim = "amod_fortnite_repetition"
			,Name = "Social Climber"
			,class = 7
			,isNew = true
		}
		,About = {
			Author = "AhmedMake_400"
			,Version = "9.73"
		}
		,Camera = { Transition = 1.1 }
		,Custom = {
			Anim = {
				Time2 = 7.4
				,Cycle = 0.07883817427385
			}
			,Sound = {
				Time1 = 30.23333
				,Time2 = 29.6
			}
		}
		,Coop = { Sync = true }
		,Sounds = {
			Start = { Sound = "actmod/i_act/am4/fortnite/Emote_Repetition_1.mp3" ,Delay = 0.05 }
			,StartExtra = { Sound = "actmod/i_act/am4/fortnite/Emote_Repetition_2.mp3" ,Delay = 0.63333 }
			,Repeat = { Sound = "actmod/i_act/am4/fortnite/Emote_Repetition_2.mp3" }
		}
	}
	
	,["fortnite_essayviewmyth"] = {
		Config = {
			Anim = "amod_fortnite_essayviewmyth"
			,Name = "The Tylil Dance"
			,class = 7
			,isNew = true
		}
		,About = {
			Author = "AhmedMake_400"
			,Version = "9.73"
		}
		,Camera = { Transition = 1.1 }
		,Custom = {
			Anim = {
				Time2 = 13.33333
				,Cycle = 0.04306220095693
			}
			,Sound = {
				Time1 = 35.35
				,Time2 = 34.85
			}
		}
		,Coop = { Sync = true }
		,Sounds = {
			Start = { Sound = "actmod/i_act/am4/fortnite/Emote_EssayViewMyth.mp3" ,Delay = 0.5 }
			,Repeat = { Sound = "actmod/i_act/am4/fortnite/Emote_EssayViewMyth.mp3" }
		}
	}
	
	,["fortnite_tampatwostep"] = {
		Config = {
			Anim = "amod_fortnite_tampatwostep"
			,Name = "two"
			,class = 7
			,isNew = true
		}
		,About = {
			Author = "AhmedMake_400"
			,Version = "9.73"
		}
		,Camera = { Transition = 1.5 }
		,Custom = {
			Anim = {
				Time2 = 7.53333
				,Cycle = 0.069958850741386
			}
			,Sound = {
				Time1 = 15.6367
				,Time2 = 15.07
			}
		}
		,Coop = { Sync = true }
		,Sounds = {
			Start = { Sound = "actmod/i_act/am4/fortnite/Emote_TampaTwoStep_1.mp3" ,Delay = 0.2 }
			,StartExtra = { Sound = "actmod/i_act/am4/fortnite/Emote_TampaTwoStep_2.mp3" ,Delay = 0.56667 }
			,Repeat = { Sound = "actmod/i_act/am4/fortnite/Emote_TampaTwoStep_2.mp3" }
		}
	}
	
	,["fortnite_artgiant"] = {
		Config = {
			Anim = "amod_fortnite_artgiant"
			,Name = "Toosie Slide"
			,class = 7
			,isNew = true
		}
		,About = {
			Author = "AhmedMake_400"
			,Version = "9.73"
		}
		,Camera = { Transition = 1.5 }
		,Custom = {
			Anim = { Cycle = 0 }
			,Sound = { Time1 = 35.2 }
		}
		,Coop = { Sync = true }
		,Sounds = { Start = { Sound = "actmod/i_act/am4/fortnite/Emote_Art_Giant01.mp3" } }
	}
	
	
	,["fortnite_livinglarge"] = {
		Config = {
			Anim = "amod_fortnite_livinglarge"
			,Name = "Living Large"
			,class = 7
			,isNew = true
		}
		,About = {
			Author = "AhmedMake_400"
			,Version = "9.74"
		}
		,Camera = { Transition = 1.5 }
		,Custom = {
			Anim = { Cycle = 0 }
			,Sound = { Time1 = 16.53333 }
		}
		,Coop = { Sync = true }
		,Sounds = { Start = { Sound = "actmod/i_act/am4/fortnite/emote_LivingLarge_A.mp3" } }
	}
	
	,["fortnite_wiggle"] = {
		Config = {
			Anim = "amod_fortnite_wiggle"
			,Name = "Wiggle"
			,class = 7
			,isNew = true
		}
		,About = {
			Author = "AhmedMake_400"
			,Version = "9.74"
		}
		,Camera = { Transition = 2 }
		,Custom = {
			Anim = { Cycle = 0 }
			,Sound = { Time1 = 5.16 }
		}
		,Coop = { Sync = true }
		,Sounds = { Start = { Sound = "actmod/i_act/am4/fortnite/Wiggle_Music_Loop.mp3" } }
	}
	
	,["fortnite_afterparty"] = {
		Config = {
			Anim = "amod_fortnite_afterparty_1"
			,Name = "Disco (Surf Curse)"
			,class = 7
			,isNew = true
		}
		,About = {
			Author = "AhmedMake_400"
			,S64 = ""
			,Version = "9.74"
		}
		,Camera = { Transition = 1 }
		,Custom = {
			Anim = {
				Time2 = 11.06667
				,Cycle = 0.034883720930232
			}
			,Sound = {
				Time1 = 22.533
				,Time2 = 22.133
			}
		}
		,Coop = {
			Sync = true
			,Reverse = true
			,YourAnim = "fortnite_afterparty"
			,OtherAnim = "fortnite_afterparty_follw"
			,MaxPlayers = 1
			,TryFixPos = {
				["+Forward"] = true
				,["*add"] = 1.3 ,["+add"] = 8 ,["Cycl"] = 0
				,["Ani1"] = "amod_fortnite_afterparty_1" ,["Ani2"] = "amod_fortnite_afterparty_2"
				,["Bip1"] = "ValveBiped.Bip01_L_Foot" ,["Bip2"] = "ValveBiped.Bip01_L_Foot"
			}
		}
		,Sounds = {
			Start = { Sound = "actmod/i_act/am4/fortnite/Emote_Afterparty_1.mp3" ,Delay = 0.03 }
			,StartExtra = { Sound = "actmod/i_act/am4/fortnite/Emote_Afterparty_2.mp3" ,Delay = 0.4 }
			,Repeat = { Sound = "actmod/i_act/am4/fortnite/Emote_Afterparty_2.mp3" }
		}
	}
	,["fortnite_afterparty_follw"] = {
		Config = {
			Anim = "amod_fortnite_afterparty_2"
			,Name = "Disco (Surf Curse) <Follow>"
			,class = -1
		}
		,Camera = { Transition = 2 }
		,Custom = { Anim = { Time2 = 11.06667 ,Cycle = 0.034883720930232 } }
	}
	
	,["fortnite_oilpaint"] = {
		Config = {
			Anim = "amod_fortnite_oilpaint"
			,Name = "Pay it Off"
			,class = 7
			,isNew = true
		}
		,About = {
			Author = "AhmedMake_400"
			,Version = "9.74"
		}
		,Camera = { Transition = 1.5 }
		,Custom = {
			Anim = {
				Time2 = 12.4
				,Cycle = 0.041237113402061
			}
			,Sound = {
				Time1 = 50.13333
				,Time2 = 49.6
			}
		}
		,Coop = { Sync = true }
		,Sounds = {
			Start = { Sound = "actmod/i_act/am4/fortnite/Emote_OilPaint_1.mp3" ,Delay = 0.03 }
			,StartExtra = { Sound = "actmod/i_act/am4/fortnite/Emote_OilPaint_2.mp3" ,Delay = 0.53333 }
			,Repeat = { Sound = "actmod/i_act/am4/fortnite/Emote_OilPaint_2.mp3" }
		}
	}
	
	,["fortnite_teenspirit"] = {
		Config = {
			Anim = "amod_fortnite_teenspirit"
			,Name = "Song 2"
			,class = 7
			,isNew = true
		}
		,About = {
			Author = "AhmedMake_400"
			,Version = "9.74"
		}
		,Camera = { Transition = 1.5 }
		,Custom = {
			Anim = {
				Time2 = 7.4
				,Cycle = 0.059322033898305
			}
			,Sound = {
				Time1 = 18.87667
				,Time2 = 18.41
			}
		}
		,Coop = { Sync = true }
		,Sounds = {
			Start = { Sound = "actmod/i_act/am4/fortnite/Emote_TeenSpirit_1.mp3" ,Delay = 0.03 }
			,StartExtra = { Sound = "actmod/i_act/am4/fortnite/Emote_TeenSpirit_2.mp3" ,Delay = 0.46667 }
			,Repeat = { Sound = "actmod/i_act/am4/fortnite/Emote_TeenSpirit_2.mp3" }
		}
	}
	
	,["fortnite_clerks"] = {
		Config = {
			Anim = "amod_fortnite_clerks"
			,Name = "Keep Me Satisfied"
			,class = 7
			,isNew = true
		}
		,About = {
			Author = "AhmedMake_400"
			,Version = "9.74"
		}
		,Camera = { Transition = 1.5 }
		,Custom = {
			Anim = {
				Time2 = 8
				,Cycle = 0.055118110236220
			}
			,Sound = {
				Time1 = 16.46667
				,Time2 = 16
			}
		}
		,Coop = { Sync = true }
		,Sounds = {
			Start = { Sound = "actmod/i_act/am4/fortnite/Emote_Clerks_1.mp3" ,Delay = 0.03 }
			,StartExtra = { Sound = "actmod/i_act/am4/fortnite/Emote_Clerks_2.mp3" ,Delay = 0.46667 }
			,Repeat = { Sound = "actmod/i_act/am4/fortnite/Emote_Clerks_2.mp3" }
		}
	}
	
	,["fortnite_timberstakesoul"] = {
		Config = {
			Anim = "amod_fortnite_timberstakesoul"
			,Name = "Mingle Game Dance"
			,class = 7
			,isNew = true
		}
		,About = {
			Author = "AhmedMake_400"
			,Version = "9.74"
		}
		,Camera = { Transition = 1.5 }
		,Custom = {
			Anim = {
				Time2 = 12.23333
				,Cycle = 0.215811965811965
			}
			,Sound = {
				Time1 = 27.83333
				,Time2 = 24.46666
			}
		}
		,Coop = { Sync = true }
		,Sounds = {
			Start = { Sound = "actmod/i_act/am4/fortnite/Emote_TimberStakeSoul_1.mp3" ,Delay = 0.17 }
			,StartExtra = { Sound = "actmod/i_act/am4/fortnite/Emote_TimberStakeSoul_2.mp3" ,Delay = 3.36667 }
			,Repeat = { Sound = "actmod/i_act/am4/fortnite/Emote_TimberStakeSoul_2.mp3" }
		}
	}
	
	,["fortnite_bygone"] = {
		Config = {
			Anim = "amod_fortnite_bygone"
			,Name = "Take On Me"
			,class = 7
			,isNew = true
		}
		,About = {
			Author = "AhmedMake_400"
			,Version = "9.74"
		}
		,Camera = { Transition = 1.5 }
		,Custom = {
			Anim = {
				Time2 = 11.4
				,Cycle = 0.044692737430167
			}
			,Sound = {
				Time1 = 11.93333
				,Time2 = 11.4
			}
		}
		,Coop = { Sync = true }
		,Sounds = {
			Start = { Sound = "actmod/i_act/am4/fortnite/Emote_Bygone_1.mp3"  }
			,StartExtra = { Sound = "actmod/i_act/am4/fortnite/Emote_Bygone_2.mp3" ,Delay = 0.53333 }
			,Repeat = { Sound = "actmod/i_act/am4/fortnite/Emote_Bygone_2.mp3" }
		}
	}
	
	
	,["fortnite_ashtonboardwalk"] = {
		Config = {
			Anim = "amod_fortnite_ashtonboardwalk"
			,Name = "Widow’s Pirouette"
			,class = 7
			,isNew = true
			,Repeat = false
		}
		,About = {
			Author = "AhmedMake_400"
			,Version = "9.75"
		}
		,Camera = { Transition = 3 }
		,Sounds = { Start = { Sound = "actmod/i_act/am4/fortnite/Emote_AshtonBoardwalk.mp3" ,Delay = 0.06 } }
	}
	
	,["fortnite_bangthepan"] = {
		Config = {
			Anim = "amod_fortnite_bangthepan"
			,Name = "Pandemonium"
			,class = 7
			,isNew = true
		}
		,About = {
			Author = "AhmedMake_400"
			,Version = "9.75"
		}
		,Camera = { Transition = 3 }
		,Custom = {
			Anim = { Time1 = 3.2 ,Cycle = 0 }
			,Sound = { Time1 = 3.2 }
		}
		,Movement = {
			Type = 3
			,Speed = 126
			,Motion = {
				Static = "amod_fortnite_bangthepan"
				,Walk = "amod_fortnite_bangthepan_walk"
			}
		}
		,Sounds = { Start = { Sound = "actmod/i_act/am4/fortnite/Emote_BangThePan_1.mp3" } }
		,Models = {
			[1] = {
				Model = "models/actmod/prop/potAndspoon_spoon.mdl"
				,Bone = "ValveBiped.Bip01_R_Hand"
				,Vector = {-4,-0.3,-2.5}
				,Angle = {50,140,40}
				,Size = 1
			}
			,[2] = {
				Model = "models/actmod/prop/potAndspoon_pot.mdl"
				,Bone = "ValveBiped.Bip01_L_Hand"
				,Vector = {-1.8,2.9,-1.3}
				,Angle = {-90,0,95}
				,Size = 1
			}
		}
	}
	
	,["fortnite_icedout"] = {
		Config = {
			Anim = "amod_fortnite_icedout"
			,Name = "all red"
			,class = 7
			,isNew = true
		}
		,About = {
			Author = "AhmedMake_400"
			,Version = "9.75"
		}
		,Camera = { Transition = 1.5 }
		,Custom = {
			Anim = {
				Time2 = 6.73333
				,Cycle = 0.060465116279069
			}
			,Sound = {
				Time1 = 13.9
				,Time2 = 13.46667
			}
		}
		,Coop = { Sync = true }
		,Sounds = {
			Start = { Sound = "actmod/i_act/am4/fortnite/Emote_IcedOut_1.mp3" ,Delay = 0.001 }
			,StartExtra = { Sound = "actmod/i_act/am4/fortnite/Emote_IcedOut_2.mp3" ,Delay = 0.43333 }
			,Repeat = { Sound = "actmod/i_act/am4/fortnite/Emote_IcedOut_2.mp3" }
		}
	}
	
	,["fortnite_duckteacher"] = {
		Config = {
			Anim = "amod_fortnite_duckteacher"
			,Name = "Everybody Loves Me"
			,class = 7
			,isNew = true
		}
		,About = {
			Author = "AhmedMake_400"
			,Version = "9.75"
		}
		,Camera = { Transition = 2.1 }
		,Custom = {
			Anim = { Cycle = 0 }
			,Sound = {
				Time1 = 22.66667
			}
		}
		,Coop = { Sync = true }
		,Sounds = {
			Start = { Sound = "actmod/i_act/am4/fortnite/Emote_DuckTeacher.mp3" }
		}
	}
	
	,["fortnite_lineage"] = {
		Config = {
			Anim = "amod_fortnite_lineage"
			,Name = "Dancery"
			,class = 7
			,isNew = true
			,Repeat = true
		}
		,About = {
			Author = "AhmedMake_400"
			,Version = "9.75"
		}
		,Camera = { Transition = 2.5 }
		,Coop = { Sync = true }
		,Sounds = {
			Start = { Sound = "actmod/i_act/am4/fortnite/Emote_Lineage.mp3" }
		}
	}
	
	,["fortnite_statuepose"] = {
		Config = {
			Anim = "amod_fortnite_statuepose"
			,Name = "Statuesque"
			,class = 7
			,isNew = true
		}
		,About = {
			Author = "AhmedMake_400"
			,Version = "9.75"
		}
		,Camera = { Transition = 1.1 }
		,Custom = {
			Anim = {
				Time2 = 7.93333
				,Cycle = 0.206666666666666
			}
			,Sound = {
				Time1 = 39.05
				,Time2 = 37.05
			}
		}
		,Sounds = {
			Start = { Sound = "actmod/i_act/am4/fortnite/Emote_StatuePose_1.mp3" ,Delay = 0.001 }
			,StartExtra = { Sound = "actmod/i_act/am4/fortnite/Emote_StatuePose_2.mp3" ,Delay = 2 }  --2.06667
			,Repeat = { Sound = "actmod/i_act/am4/fortnite/Emote_StatuePose_2.mp3" }
		}
	}
	
	,["fortnite_marat"] = {
		Config = {
			Anim = "amod_fortnite_marat"
			,Name = "Hot Marat"
			,class = 7
			,isNew = true
		}
		,About = {
			Author = "AhmedMake_400"
			,Version = "9.75"
		}
		,Camera = { Transition = 1.5 }
		,Custom = {
			Anim = {
				Time2 = 3.73333
				,Cycle = 0.164179104477611
			}
			,Sound = {
				Time1 = 15.73
				,Time2 = 15
			}
		}
		,Coop = { Sync = true }
		,Sounds = {
			Start = { Sound = "actmod/i_act/am4/fortnite/Emote_WIR_1.mp3" ,Delay = 0.001 }
			,StartExtra = { Sound = "actmod/i_act/am4/fortnite/Emote_WIR_2.mp3" ,Delay = 0.73333 }
			,Repeat = { Sound = "actmod/i_act/am4/fortnite/Emote_WIR_2.mp3" }
		}
	}
	
	,["fortnite_trex"] = {
		Config = {
			Anim = "amod_fortnite_trex"
			,Name = "Rawr"
			,class = 7
			,isNew = true
			,Repeat = false
		}
		,About = {
			Author = "AhmedMake_400"
			,Version = "9.75"
		}
		,Camera = { Transition = 3 }
		,Sounds = { Start = { Sound = "actmod/i_act/am4/fortnite/Emote_Dino_Complete.mp3" ,Delay = 0.03 } }
	}
	
	
	,["fortnite_caffeine"] = {
		Config = {
			Anim = "amod_fortnite_caffeine"
			,Name = "Caffeinated"
			,class = 7
			,isNew = true
		}
		,About = {
			Author = "AhmedMake_400"
			,Version = "9.76"
		}
		,Camera = { Transition = 1.5 }
		,Custom = {
			Anim = {
				Time2 = 9.2
				,Cycle = 0.061224489795918
			}
			,Sound = {
				Time1 = 18.97
				,Time2 = 18.40
			}
		}
		,Coop = { Sync = true }
		,Sounds = {
			Start = { Sound = "actmod/i_act/am4/fortnite/Emote_Caffeine_1.mp3" }
			,StartExtra = { Sound = "actmod/i_act/am4/fortnite/Emote_Caffeine_2.mp3" ,Delay = 0.57 }
			,Repeat = { Sound = "actmod/i_act/am4/fortnite/Emote_Caffeine_2.mp3" }
		}
	}
	
	,["fortnite_camelgram"] = {
		Config = {
			Anim = "amod_fortnite_camelgram"
			,Name = "Peaceful Hips"
			,class = 7
			,isNew = true
		}
		,About = {
			Author = "AhmedMake_400"
			,Version = "9.76"
		}
		,Camera = { Transition = 1.5 }
		,Custom = {
			Anim = {
				Time2 = 13.73333
				,Cycle = 0.067873303167420
			}
			,Sound = {
				Time1 = 7.07
				,Time2 = 6.87
			}
		}
		,Coop = { Sync = true }
		,Sounds = {
			Start = { Sound = "actmod/i_act/am4/fortnite/Emote_CamelGram_1.mp3" ,Delay = 0.05 }
			,StartExtra = { Sound = "actmod/i_act/am4/fortnite/Emote_CamelGram_2.mp3" ,Delay = 0.2 }
			,Repeat = { Sound = "actmod/i_act/am4/fortnite/Emote_CamelGram_2.mp3" }
		}
	}
	
	,["fortnite_coronation"] = {
		Config = {
			Anim = "amod_fortnite_coronation"
			,Name = "Firework"
			,class = 7
			,isNew = true
		}
		,About = {
			Author = "AhmedMake_400"
			,Version = "9.76"
		}
		,Camera = { Transition = 1.5 }
		,Custom = {
			Anim = {
				Time2 = 7.73333
				,Cycle = 0.114503816793893
			}
			,Sound = {
				Time1 = 16.45
				,Time2 = 15.45
			}
		}
		,Coop = { Sync = true }
		,Sounds = {
			Start = { Sound = "actmod/i_act/am4/fortnite/Emote_Coronation_1.mp3" ,Delay = 0.02 }
			,StartExtra = { Sound = "actmod/i_act/am4/fortnite/Emote_Coronation_2.mp3" ,Delay = 1.0 }
			,Repeat = { Sound = "actmod/i_act/am4/fortnite/Emote_Coronation_2.mp3" }
		}
	}
	
	,["fortnite_highlife"] = {
		Config = {
			Anim = "amod_fortnite_highlife"
			,Name = "Sucker"
			,class = 7
			,isNew = true
		}
		,About = {
			Author = "AhmedMake_400"
			,Version = "9.76"
		}
		,Camera = { Transition = 1.5 }
		,Custom = {
			Anim = {
				Time2 = 6.96667
				,Cycle = 0.11063829787234
			}
			,Sound = {
				Time1 = 28.73335
				,Time2 = 27.86668
			}
		}
		,Coop = { Sync = true }
		,Sounds = {
			Start = { Sound = "actmod/i_act/am4/fortnite/Emote_HighLife_1.mp3" ,Delay = 0.01 }
			,StartExtra = { Sound = "actmod/i_act/am4/fortnite/Emote_HighLife_2.mp3" ,Delay = 0.86667 }
			,Repeat = { Sound = "actmod/i_act/am4/fortnite/Emote_HighLife_2.mp3" }
		}
	}
	
	,["fortnite_crabdance"] = {
		Config = {
			Anim = "amod_fortnite_crabdance"
			,Name = "Crabby"
			,class = 7
			,isNew = true
		}
		,About = {
			Author = "AhmedMake_400"
			,Version = "9.76"
		}
		,Camera = { Transition = 1.8 }
		,Custom = {
			Anim = { Cycle = 0 }
			,Sound = { Time1 = 30.4 }
		}
		,Coop = { Sync = true }
		,Sounds = { Start = { Sound = "actmod/i_act/am4/fortnite/Emote_CrabDance_01.mp3" } }
	}
	
	,["fortnite_polkaskate"] = {
		Config = {
			Anim = "amod_fortnite_polkaskate"
			,Name = "Wednesday's Dance"
			,class = 7
			,isNew = true
		}
		,About = {
			Author = "AhmedMake_400"
			,Version = "9.76"
		}
		,Camera = { Transition = 1.8 }
		,Custom = {
			Anim = {
				Time2 = 6.73333
				,Cycle = 0.090090090090090
			}
			,Sound = {
				Time1 = 20.86669
				,Time2 = 20.19999
			}
		}
		,Coop = { Sync = true }
		,Sounds = {
			Start = { Sound = "actmod/i_act/am4/fortnite/Emote_PolkaSkate_1.mp3" ,Delay = 0.31 }
			,StartExtra = { Sound = "actmod/i_act/am4/fortnite/Emote_PolkaSkate_2.mp3" ,Delay = 0.66667 }
			,Repeat = { Sound = "actmod/i_act/am4/fortnite/Emote_PolkaSkate_2.mp3" }
		}
	}
	
	,["fortnite_socks"] = {
		Config = {
			Anim = "amod_fortnite_socks"
			,Name = "Socks"
			,class = 7
			,isNew = true
		}
		,About = {
			Author = "AhmedMake_400"
			,Version = "9.76"
		}
		,Camera = { Transition = 1.8 }
		,Custom = {
			Anim = {
				Time2 = 7.4
				,Cycle = 0.231833910034602
			}
			,Sound = {
				Time1 = 9.63333
				,Time2 = 7.4
			}
		}
		,Coop = { Sync = true }
		,Sounds = {
			Start = { Sound = "actmod/i_act/am4/fortnite/Emote_Socks_1.mp3" ,Delay = 0.362 }
			,StartExtra = { Sound = "actmod/i_act/am4/fortnite/Emote_Socks_2.mp3" ,Delay = 2.23333 }
			,Repeat = { Sound = "actmod/i_act/am4/fortnite/Emote_Socks_2.mp3" }
		}
	}
	
	,["fortnite_flamingpants"] = {
		Config = {
			Anim = "amod_fortnite_flamingpants"
			,Name = "Liar"
			,class = 7
			,isNew = true
		}
		,About = {
			Author = "AhmedMake_400"
			,Version = "9.76"
		}
		,Camera = { Transition = 1.6 }
		,Custom = {
			Anim = {
				Time2 = 8.4
				,Cycle = 0.112676056338028
			}
			,Sound = {
				Time1 = 34.66667
				,Time2 = 33.6
			}
		}
		,Coop = { Sync = true }
		,Sounds = {
			Start = { Sound = "actmod/i_act/am4/fortnite/Emote_FlamingPants_1.mp3" ,Delay = 0.05 }
			,StartExtra = { Sound = "actmod/i_act/am4/fortnite/Emote_FlamingPants_2.mp3" ,Delay = 1.06667 }
			,Repeat = { Sound = "actmod/i_act/am4/fortnite/Emote_FlamingPants_2.mp3" }
		}
	}
	
	
	,["fortnite_vegas"] = {
		Config = {
			Anim = "amod_fortnite_vegas"
			,Name = "Let's Get It Started"
			,class = 7
			,isNew = true
		}
		,About = {
			Author = "AhmedMake_400"
			,Version = "9.77"
		}
		,Camera = { Transition = 1.5 }
		,Custom = {
			Anim = {
				Time2 = 9.13333
				,Cycle = 0.064846416382252
			}
			,Sound = {
				Time1 = 28.03332
				,Time2 = 27.39999
			}
		}
		,Coop = { Sync = true }
		,Sounds = {
			Start = { Sound = "actmod/i_act/am4/fortnite/Emote_Vegas_1.mp3" ,Delay = 0.05 }
			,StartExtra = { Sound = "actmod/i_act/am4/fortnite/Emote_Vegas_2.mp3" ,Delay = 0.63333 }
			,Repeat = { Sound = "actmod/i_act/am4/fortnite/Emote_Vegas_2.mp3" }
		}
	}
	
	,["fortnite_scrolls"] = {
		Config = {
			Anim = "amod_fortnite_scrolls"
			,Name = "Starting Prance"
			,class = 7
			,isNew = true
		}
		,About = {
			Author = "AhmedMake_400"
			,Version = "9.77"
		}
		,Camera = { Transition = 1.5 }
		,Custom = {
			Anim = {
				Time2 = 11.66667
				,Cycle = 0.074074074074074
			}
			,Sound = {
				Time1 = 24.2666
				,Time2 = 23.33334
			}
		}
		,Coop = { Sync = true }
		,Sounds = {
			Start = { Sound = "actmod/i_act/am4/fortnite/Emote_Scrolls_1.mp3" ,Delay = 0.221 }
			,StartExtra = { Sound = "actmod/i_act/am4/fortnite/Emote_Scrolls_2.mp3" ,Delay = 0.93333 }
			,Repeat = { Sound = "actmod/i_act/am4/fortnite/Emote_Scrolls_2.mp3" }
		}
	}
	
	,["fortnite_springbreak"] = {
		Config = {
			Anim = "amod_fortnite_springbreak"
			,Name = "Sparrow Run"
			,class = 7
			,isNew = true
			-- ,Repeat = true
		}
		,About = {
			Author = "AhmedMake_400"
			,Version = "9.77"
		}
		,Camera = { Transition = 2 }
		,Custom = {
			Anim = { Time1 = 4.16667 ,Cycle = 0 }
			,Sound = { Time1 = 31.379 }
		}
		,Movement = {
			Type = 3
			,Speed = 164
			,Motion = {
				Static = "amod_fortnite_springbreak"
				,Walk = "amod_fortnite_springbreak_walk"
			}
		}
		,Sounds = { Start = { Sound = "actmod/i_act/am4/fortnite/Emote_SpringBreak_01.mp3" } }
	}
	
	,["fortnite_gracious"] = {
		Config = {
			Anim = "amod_fortnite_gracious"
			,Name = "HUMBLE"
			,class = 7
			,isNew = true
		}
		,About = {
			Author = "AhmedMake_400"
			,Version = "9.77"
		}
		,Camera = { Transition = 1.5 }
		,Custom = {
			Anim = {
				Time2 = 6.4
				,Cycle = 0.067961165048543
			}
			,Sound = {
				Time1 = 13.26667
				,Time2 = 12.8
			}
		}
		,Coop = { Sync = true }
		,Sounds = {
			Start = { Sound = "actmod/i_act/am4/fortnite/Emote_Gracious_1.mp3" ,Delay = 0.01 }
			,StartExtra = { Sound = "actmod/i_act/am4/fortnite/Emote_Gracious_2.mp3" ,Delay = 0.46667 }
			,Repeat = { Sound = "actmod/i_act/am4/fortnite/Emote_Gracious_2.mp3" }
		}
	}
	
	,["fortnite_brokenspot"] = {
		Config = {
			Anim = "amod_fortnite_brokenspot"
			,Name = "KEHLANI"
			,class = 7
			,isNew = true
		}
		,About = {
			Author = "AhmedMake_400"
			,Version = "9.77"
		}
		,Camera = { Transition = 1.5 }
		,Custom = {
			Anim = {
				Time2 = 11.96667
				,Cycle = 0.032345013477088
			}
			,Sound = {
				Time1 = 12.36667
				,Time2 = 11.96667
			}
		}
		,Coop = { Sync = true }
		,Sounds = {
			Start = { Sound = "actmod/i_act/am4/fortnite/Emote_BrokenSpot_1.mp3" ,Delay = 0.03 }
			,StartExtra = { Sound = "actmod/i_act/am4/fortnite/Emote_BrokenSpot_2.mp3" ,Delay = 0.4 }
			,Repeat = { Sound = "actmod/i_act/am4/fortnite/Emote_BrokenSpot_2.mp3" }
		}
	}
	
	,["fortnite_infinidab"] = {
		Config = {
			Anim = "amod_fortnite_infinidab"
			,Name = "Infinite Dab"
			,class = 7
			,isNew = true
		}
		,About = {
			Author = "AhmedMake_400"
			,Version = "9.77"
		}
		,Camera = { Transition = 1.5 }
		,Custom = {
			Anim = {
				Time2 = 1.06667
				,Cycle = 0.418181818181818
			}
			,Sound = {
				Time1 = 16.22667
				,Time2 = 15.46
			}
		}
		,Coop = { Sync = true }
		,Sounds = {
			Start = { Sound = "actmod/i_act/am4/fortnite/Emote_infinidab_1.mp3" ,Delay = 0.3 }
			,StartExtra = { Sound = "actmod/i_act/am4/fortnite/Emote_infinidab_2.mp3" ,Delay = 0.76667 }
			,Repeat = { Sound = "actmod/i_act/am4/fortnite/Emote_infinidab_2.mp3" }
		}
	}
	
	,["fortnite_sunburst"] = {
		Config = {
			Anim = "amod_fortnite_sunburst"
			,Name = "Stay Afloat"
			,class = 7
			,isNew = true
		}
		,About = {
			Author = "AhmedMake_400"
			,Version = "9.77"
		}
		,Camera = { Transition = 1 }
		,Custom = {
			Anim = {
				Time2 = 11.26667
				,Cycle = 0.045197740112994
			}
			,Sound = {
				Time1 = 11.8
				,Time2 = 11.26667
			}
		}
		,Movement = {
			Type = 3
			,Speed = 109
			,Motion = {
				Static = "amod_fortnite_sunburst"
				,Walk = "amod_fortnite_sunburst_walk"
			}
		}
		,Coop = { Sync = true }
		,Sounds = {
			Start = { Sound = "actmod/i_act/am4/fortnite/Emote_SunBurst_01.mp3" ,Delay = 0.53333 }
			,Repeat = { Sound = "actmod/i_act/am4/fortnite/Emote_SunBurst_01.mp3" }
		}
	}
	
	,["fortnite_sundayspider"] = {
		Config = {
			Anim = "amod_fortnite_sundayspider"
			,Name = "Just a Girl"
			,class = 7
			,isNew = true
		}
		,About = {
			Author = "AhmedMake_400"
			,Version = "9.77"
		}
		,Camera = { Transition = 1.5 }
		,Custom = {
			Anim = {
				Time2 = 8.86667
				,Cycle = 0.056737588652482
			}
			,Sound = {
				Time1 = 18.13333
				,Time2 = 17.6
			}
		}
		,Coop = { Sync = true }
		,Sounds = {
			Start = { Sound = "actmod/i_act/am4/fortnite/Emote_SundaySpider_1.mp3" ,Delay = 0.14 }
			,StartExtra = { Sound = "actmod/i_act/am4/fortnite/Emote_SundaySpider_2.mp3" ,Delay = 0.53333 }
			,Repeat = { Sound = "actmod/i_act/am4/fortnite/Emote_SundaySpider_2.mp3" }
		}
	}
	
	
	,["fortnite_danceloser"] = {
		Config = {
			Anim = "amod_fortnite_danceloser"
			,Name = "Take The L"
			,class = 7
			,isNew = true
		}
		,About = {
			Author = "AhmedMake_400"
			,Version = "9.78"
		}
		,Camera = { Transition = 2 }
		,Custom = { Sound = { Time1 = 12.625 } }
		,Coop = { Sync = true }
		,Sounds = { Start = { Sound = "actmod/i_act/am4/fortnite/Emotes_TakeTheL01.mp3" } }
	}
	
	,["fortnite_shoot"] = {
		Config = {
			Anim = "amod_fortnite_shoot"
			,Name = "Hype"
			,class = 7
			,isNew = true
		}
		,About = {
			Author = "AhmedMake_400"
			,Version = "9.78"
		}
		,Camera = { Transition = 1.4 }
		,Custom = { Sound = { Time1 = 13.43 } }
		,Coop = { Sync = true }
		,Sounds = { Start = { Sound = "actmod/i_act/am4/fortnite/Emotes_Shoot_v7.mp3" } }
	}
	
	,["fortnite_ebony"] = {
		Config = {
			Anim = "amod_fortnite_ebony"
			,Name = "Standing Bow"
			,class = 7
			,isNew = true
		}
		,About = {
			Author = "AhmedMake_400"
			,Version = "9.78"
		}
		,Camera = { Transition = 2.5 }
		,Sounds = { Start = { Sound = "actmod/i_act/am4/fortnite/Emot_Ebony_Start.mp3" } }
	}
	
	,["fortnite_baskisle"] = {
		Config = {
			Anim = "amod_fortnite_baskisle"
			,Name = "Search for Clues"
			,class = 7
			,isNew = true
		}
		,About = {
			Author = "AhmedMake_400"
			,Version = "9.78"
		}
		,Camera = { Transition = 1.5 }
		,Custom = {
			Anim = {
				Time2 = 7.7
				,Cycle = 0.115384615384615
			}
			,Sound = {
				Time1 = 16.36667
				,Time2 = 15.40
			}
		}
		,Movement = {
			Type = 3
			,Speed = 50
			,Motion = {
				Static = "amod_fortnite_baskisle"
				,Walk = "amod_fortnite_baskisle_w"
			}
		}
		,Sounds = {
			Start = { Sound = "actmod/i_act/am4/fortnite/Emote_BaskIsle_1.mp3" ,Delay = 0.015 }
			,StartExtra = { Sound = "actmod/i_act/am4/fortnite/Emote_BaskIsle_2.mp3" ,Delay = 0.96667 }
			,Repeat = { Sound = "actmod/i_act/am4/fortnite/Emote_BaskIsle_2.mp3" }
		}
		,Models = {
			[1] = {
				Model = "models/actmod/prop/BaskIsle_Axe.mdl"
				,Bone = "ValveBiped.Bip01_R_Hand"
				,Vector = {2.5,-0.6,2}
				,Angle = {170,-15,10}
			}
		}
	}
	
	,["fortnite_crackshot"] = {
		Config = {
			Anim = "amod_fortnite_crackshot"
			,Name = "Crackdown"
			,class = 7
			,isNew = true
		}
		,About = {
			Author = "AhmedMake_400"
			,Version = "9.78"
		}
		,Camera = { Transition = 1.6 }
		,Custom = {
			Anim = { Time1 = 6.66667 ,Cycle = 0 }
			,Sound = { Time1 = 26.66667 }
		}
		,Coop = { Sync = true }
		,Sounds = { Start = { Sound = "actmod/i_act/am4/fortnite/Emote_CrackShot_03.mp3" } }
	}
	
	,["fortnite_afrohouse"] = {
		Config = {
			Anim = "amod_fortnite_afrohouse"
			,Name = "Bombastic"
			,class = 7
			,isNew = true
		}
		,About = {
			Author = "AhmedMake_400"
			,Version = "9.78"
		}
		,Camera = { Transition = 1 }
		,Custom = { Sound = { Time1 = 14.8 } }
		,Coop = { Sync = true }
		,Sounds = { Start = { Sound = "actmod/i_act/am4/fortnite/emote_afroHouse_A.mp3" } }
	}
	
	,["fortnite_salute"] = {
		Config = {
			Anim = "amod_fortnite_salute"
			,Name = "Salute"
			,class = 7
			,isNew = true
		}
		,About = {
			Author = "AhmedMake_400"
			,Version = "9.78"
		}
		,Camera = { Transition = 1 }
		,Sounds = { Start = { Sound = "actmod/i_act/am4/fortnite/emote_salute_01.mp3" ,Delay = 0.6 } }
	}
	
	,["fortnite_deflated"] = {
		Config = {
			Anim = "amod_fortnite_deflated"
			,Name = "Pump up the Jam"
			,class = 7
			,isNew = true
		}
		,About = {
			Author = "AhmedMake_400"
			,Version = "9.78"
		}
		,Camera = { Transition = 1.5 }
		,Custom = { Anim = { Cycle = 0 } ,Sound = { Time1 = 15.26667 } }
		,Coop = { Sync = true }
		,Sounds = { Start = { Sound = "actmod/i_act/am4/fortnite/Emote_Deflated_01.mp3" } }
	}
}