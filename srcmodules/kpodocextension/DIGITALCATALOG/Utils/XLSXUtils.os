package DIGITALCATALOG::Utils

public Object XLSXUtils inherits DIGITALCATALOG::DIGITALCATALOGRoot
	
	function dynamic getXLSXUploaderSettings( object prgCtx )
		dynamic settings = CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'DCCATALOG', 'XLSXUploaderSettings' )
		return settings
	end
end
