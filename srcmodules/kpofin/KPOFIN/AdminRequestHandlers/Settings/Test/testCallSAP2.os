package KPOFIN::AdminRequestHandlers::Settings::Test

public Object testCallSAP2 inherits KPOFIN::AdminRequestHandlers::AdminRequestHandler
	override	Boolean	fEnabled = true
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx	= .PrgSession()
		
		Dynamic		settings	=	$KPOFIN.Utils.getSAPSettings( prgCtx )
		if IsUndefined(settings)
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, $SSCOMMON.Utils.toJSON( assoc{"ok": false, "errMsg": "Error: Can't read settings"} ) )
		end
		
		dynamic data = Web.FromJSON( r.data )
		Assoc res = $KPOFIN.Utils.callSAPRFC( prgCtx, data.func, data.PY, str.string( data.FI ), '1000', data.outputName )
		
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, $SSCOMMON.Utils.toJSON( res ) )
	end
end
