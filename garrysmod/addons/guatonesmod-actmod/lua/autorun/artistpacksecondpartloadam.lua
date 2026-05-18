hook.Add( "PreLoadAnimations", "DynaBase.artistpacksecondpartloadam", function( gender )
  if gender == WOS_DYNABASE.MALE then
    IncludeModel( "models/player/artistmodelanascreation/amod_artistpacksecondpart_m.mdl" )
  elseif gender == WOS_DYNABASE.FEMALE then
    IncludeModel( "models/player/artistmodelanascreation/amod_artistpacksecondpart_f.mdl" )
  elseif gender == WOS_DYNABASE.ZOMBIE then
    IncludeModel( "models/player/artistmodelanascreation/amod_artistpacksecondpart_f.mdl" )  
  end
end )