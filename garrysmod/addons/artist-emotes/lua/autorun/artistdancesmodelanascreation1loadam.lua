hook.Add( "PreLoadAnimations", "DynaBase.artistdancesmodelanascreation1loadam", function( gender )
  if gender == WOS_DYNABASE.MALE then
    IncludeModel( "models/player/artistmodelanascreation/amod_artistpack_m.mdl" )
  elseif gender == WOS_DYNABASE.FEMALE then
    IncludeModel( "models/player/artistmodelanascreation/amod_artistpack_f.mdl" )
  elseif gender == WOS_DYNABASE.ZOMBIE then
    IncludeModel( "models/player/artistmodelanascreation/amod_artistpack_f.mdl" )  
  end
end )