hook.Add( "PreLoadAnimations", "DynaBase.artistdancesmodelanascreation2loadam", function( gender )
  if gender == WOS_DYNABASE.MALE then
    IncludeModel( "models/player/artistmodelanascreation/amod_artistpack2_m.mdl" )
  elseif gender == WOS_DYNABASE.FEMALE then
    IncludeModel( "models/player/artistmodelanascreation/amod_artistpack2_f.mdl" )
  elseif gender == WOS_DYNABASE.ZOMBIE then
    IncludeModel( "models/player/artistmodelanascreation/amod_artistpack2_f.mdl" )  
  end
end )