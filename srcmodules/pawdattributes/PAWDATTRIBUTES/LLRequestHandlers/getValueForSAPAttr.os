package PAWDATTRIBUTES::LLRequestHandlers

public object getValueForSAPAttr inherits PAWDATTRIBUTES::LLRequestHandlers::PAWDAttributesLLRequestHandler
	
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		 
		Object		prgCtx	 = .PrgSession();
		 
		assoc ret = $PAWDATTRIBUTES.Utils.getValueForSAPAttr( prgCtx, r )
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( ret ) );
	end
end