package WAREHOUSEDOCS::Utils

public Object SettingsUtils inherits WAREHOUSEDOCS::warehousedocsRoot
	function dynamic getMRRSettings( Object prgCtx )
		dynamic settings = CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'WAREHOUSEDOCS', 'MRR' )
		return settings
	end
	
	function dynamic getConstantsSettings( Object prgCtx )
		dynamic settings = CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'WAREHOUSEDOCS', 'ConstantsSettings' )
		return settings
	end
end
