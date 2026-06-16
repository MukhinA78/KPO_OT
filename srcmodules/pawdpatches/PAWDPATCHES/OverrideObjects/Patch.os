package PAWDPATCHES::OverrideObjects

public object Patch inherits PAWDPATCHES::PAWDPatchesRoot

	public function assoc WrapScript( object obj, string scriptName, script scriptContent )
		
		if( !OS.ReadOnly( obj ) )
			return .err( 'Object''s ospace is unlocked' )
		end
		
		string oldName = str.format( "%1_old", scriptName )
		OS.addFeature( obj, oldName ) 
		obj.( oldName ) = obj.( scriptName )
		obj.( scriptName ) = scriptContent
		
		return .ok()
	end
	
	public function assoc WrapNewScript( object obj, string scriptName, script scriptContent )
		
		if( !OS.ReadOnly( obj ) )
			return .err( 'Object''s ospace is unlocked' )
		end
		
		OS.addFeature( obj, scriptName ) 
		obj.( scriptName ) = scriptContent
		return .ok()
	end
	
	public function err( string msg )
		return Assoc{ "ok":false, "errMsg": msg }
	end
	
	public function ok()
		return Assoc{ "ok":true, "errMsg": "" }
	end
end
