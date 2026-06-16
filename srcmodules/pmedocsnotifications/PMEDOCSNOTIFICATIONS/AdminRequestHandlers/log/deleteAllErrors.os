package PMEDOCSNOTIFICATIONS::AdminRequestHandlers::log

public object deleteAllErrors inherits PMEDOCSNOTIFICATIONS::#'PMEDocsNotifications ADminRequestHandlers'#
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
				
		Object		prgCtx	 = $sscommon.Utils.GetAdminPrgCtx();
		Assoc		ret	= $SSCOMMON.Utils.execSQL( prgCtx, this, "delete from PMEDOCSNotificationsErrorLog", true );
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( ret ) );
	end
end
