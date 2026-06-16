package DIGITALCATALOG::Utils

public Object DepUtils inherits DIGITALCATALOG::DIGITALCATALOGRoot
	
	function dynamic getDepSettings( object prgCtx )
		dynamic settings = CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'DCCATALOG', 'AttributesDependenciesSettings' )
		return settings
	end
end
