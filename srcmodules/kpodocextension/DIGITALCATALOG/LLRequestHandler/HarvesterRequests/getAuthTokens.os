package DIGITALCATALOG::LLRequestHandler::HarvesterRequests

public Object getAuthTokens inherits DIGITALCATALOG::LLRequestHandler::LLRequestHandler
	override	Boolean	fEnabled = true
	override	List fPrototype =\
		{\
			{ "clientID", StringType, "clientID", false },
			{ "clientSecret", StringType, "clientSecret", false }
		}
	override function Dynamic Execute(\
			Dynamic		ctxIn,\
			Dynamic		ctxOut,\
			Record		r )
		
		object		prgCtx = .PrgSession()
		
		assoc tokenData = $DIGITALCATALOG.HarvesterUtils.getAuthToken( prgCtx, r.clientID, r.clientSecret )
		return .ok( ctxOut, tokenData )
	end
end