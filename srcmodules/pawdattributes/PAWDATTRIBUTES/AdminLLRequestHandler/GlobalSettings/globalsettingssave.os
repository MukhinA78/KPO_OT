package PAWDATTRIBUTES::AdminLLRequestHandler::GlobalSettings

public object globalsettingssave inherits PAWDATTRIBUTES::AdminLLRequestHandler::PAWDAttributesAdminLLRequestHandler
	
	override	Boolean	fEnabled = TRUE
	
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx	= .PrgSession()
		Assoc		settings = Web.FromJSON( r.data )
		Assoc		ret
		Dynamic		resCapi
		
		resCapi = CAPI.IniPut( prgCtx.fDbConnect.fLogin, 'PAWDATTRIBUTES', 'PAWDGLOBALSETTINGS', settings )
		
		if ( resCapi <> 0 )
			ret = Assoc{ "ok": false, "errMsg": "Data not saved."}
		else
			ret = Assoc{ "ok": true, "errMsg": "Data succssefully saved."}
		end
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( ret ) )
	end
end