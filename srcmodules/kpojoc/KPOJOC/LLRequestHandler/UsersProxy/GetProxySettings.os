package KPOJOC::LLRequestHandler::UsersProxy

public object GetProxySettings inherits KPOJOC::LLRequestHandler::KPOJOCLLRequestHandler
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		object		prgCtx	 = .PrgSession()
		assoc	ret = $KpoJOC.Utils.getProxySettings( prgCtx )
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( ret ) )
	end
end
