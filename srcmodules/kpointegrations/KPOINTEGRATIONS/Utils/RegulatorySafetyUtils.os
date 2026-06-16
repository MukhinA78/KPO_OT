package KPOINTEGRATIONS::Utils

public object RegulatorySafetyUtils inherits KPOINTEGRATIONS::KPOINTEGRATIONSRoot
	
	function dynamic  getSettings( Object prgCtx )
		
		dynamic settings = CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'KPOINTEGRATIONS', 'RegulatorySafetySettings' )
		return settings
	end
end