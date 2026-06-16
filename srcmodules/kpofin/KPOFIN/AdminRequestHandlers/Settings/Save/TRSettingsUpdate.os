package KPOFIN::AdminRequestHandlers::Settings::Save

public Object TRSettingsUpdate inherits KPOFIN::AdminRequestHandlers::AdminRequestHandler
	override	Boolean	fEnabled = TRUE
	override function Dynamic Execute(
		Dynamic ctxIn,
		Dynamic ctxOut,
		Record r )
		
		object	prgCtx = .fPrgCtx
		assoc	ret = assoc{ "ok" : true, "errMsg" : "" }
		
		if( !isFeature( r, "data" ) )
			ret = assoc{ "ok" : false, "errMsg" : "Incorrect data for save." }
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( ret ) )
		end
		
		dynamic	settings	=	Web.FromJSON( r.data )
		dynamic res			=	CAPI.IniPut( prgCtx.fDbConnect.fLogin, 'kpofin', 'TRSettings', settings )
		
		if IsUndefined( res ) or IsError( res )
			ret = assoc{ "ok" : false, "errMsg" : "Settings not saved." }
		end
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( ret ) )
	end
end