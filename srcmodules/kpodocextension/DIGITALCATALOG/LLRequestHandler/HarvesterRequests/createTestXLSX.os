package DIGITALCATALOG::LLRequestHandler::HarvesterRequests

public Object createTestXLSX inherits DIGITALCATALOG::LLRequestHandler::LLRequestHandler
	override	Boolean	fEnabled = true
	override	List fPrototype =\
		{\
			{ "authorization", StringType, "authorization", false }
		}
	override function Dynamic Execute(\
			Dynamic		ctxIn,\
			Dynamic		ctxOut,\
			Record		r )
		
		object	prgCtx = .PrgSession()
		String	authorizationCode = r.authorization
		
		String JSONdata = $DIGITALCATALOG.HarvesterUtils.getTstJSON()
		//dynamic __check = Web.FromJSON( JSONdata )
		assoc res = $DIGITALCATALOG.HarvesterUtils.createXLSX( prgCtx, authorizationCode, JSONdata )
		return .ok( ctxOut, res )
	end
end