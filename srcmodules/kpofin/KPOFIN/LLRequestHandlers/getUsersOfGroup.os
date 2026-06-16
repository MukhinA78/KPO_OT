package KPOFIN::LLRequestHandlers

public object getUsersOfGroup inherits KPOFIN::LLRequestHandlers::#'KPOFIN LLRequestHandler'#
	override	Boolean	fEnabled = true
	override	List fPrototype =\
			{\
				{ "groupID", IntegerType, "groupID", false } \
			}
	override function Dynamic Execute(\
			Dynamic		ctxIn,\
			Dynamic		ctxOut,\
			Record		r )
		
		Object	prgCtx = .PrgSession()
		assoc	res	= $KPOFIN.Utils.getUsersOfGroup( prgCtx, r.groupID )
		
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( res ) )
	end
end
