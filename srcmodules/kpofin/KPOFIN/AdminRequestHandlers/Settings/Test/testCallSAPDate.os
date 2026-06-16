package KPOFIN::AdminRequestHandlers::Settings::Test

public Object testCallSAPDate inherits KPOFIN::AdminRequestHandlers::AdminRequestHandler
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
		Assoc res = $KPOFIN.Utils.setDateToSAPRFC(prgCtx, r.RFCName, data.GJAHR, data.BELNR, Date.StringToDate(data.theDate, "%Y-%m-%d"), data.BUKRS)
		
				
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, $SSCOMMON.Utils.toJSON( res ) )
	end
end
