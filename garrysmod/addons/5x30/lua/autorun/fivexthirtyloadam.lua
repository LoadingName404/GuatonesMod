hook.Add( "PreLoadAnimations", "DynaBase.fivexthirtyloadam", function( gender )
  if gender == WOS_DYNABASE.MALE then
    IncludeModel( "models/player/fivexthirty/amod_fivexthirty.mdl" )
  elseif gender == WOS_DYNABASE.FEMALE then
    IncludeModel( "models/player/fivexthirty/amod_fivexthirty.mdl" )
  elseif gender == WOS_DYNABASE.ZOMBIE then
    IncludeModel( "models/player/fivexthirty/amod_fivexthirty.mdl" )
  end
end )

hook.Add( "PreLoadAnimations", "DynaBase.fivexthirtyloadam", function( gender )
  if gender == WOS_DYNABASE.SHARED then
    IncludeModel( "models/player/fivexthirty/amod_fivexthirty.mdl" )
  end
end )
