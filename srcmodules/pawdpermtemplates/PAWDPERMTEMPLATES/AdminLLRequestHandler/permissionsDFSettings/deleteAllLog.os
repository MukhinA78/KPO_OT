package PAWDPERMTEMPLATES::AdminLLRequestHandler::permissionsDFSettings

public object deleteAllLog inherits PAWDPERMTEMPLATES::AdminLLRequestHandler::AdminLLRequestHandler
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
				
		Object		prgCtx	 = $sscommon.Utils.GetAdminPrgCtx();
		Assoc		ret	= $SSCOMMON.Utils.execSQL( prgCtx, this, "delete from PAWDDFRightsLog", true );
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( ret ) );
	end
end
