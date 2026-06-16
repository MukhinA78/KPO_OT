package KPOHR::AdminRequestHandlers::Settings::Get

public object getFTPStorageSettings inherits KPOHR::#'KPOHR AdminLLRequestHandler'#
	
	override	Boolean	fEnabled = true
	
	override function Dynamic Execute( Dynamic ctxIn, Dynamic ctxOut, Record r )
		Object		prgCtx	 = .PrgSession()
		dynamic settings = CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'kpohr', 'FTPStorage' )
		if( !isDefined( settings ) )
			settings = assoc{"out":"", "in":"", "outFile":"", "inFile":""} 
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( assoc{ "ok":true, "data":settings } ) )
		end
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( assoc{ "ok":true, "data":settings } ) )
	end
end
