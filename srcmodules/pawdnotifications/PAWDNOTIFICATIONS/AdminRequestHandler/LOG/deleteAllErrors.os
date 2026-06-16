package PAWDNOTIFICATIONS::AdminRequestHandler::LOG

public object deleteAllErrors inherits PAWDNOTIFICATIONS::AdminRequestHandler::AdminRequestHandler
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx	 = $sscommon.Utils.GetAdminPrgCtx()
		Assoc		ret	= $SSCOMMON.Utils.execSQL( prgCtx, this, "delete from PAWDNotificationsErrorLog", true )
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( ret ) )
	end
end
