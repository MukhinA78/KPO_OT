package KPOPOSTPREAWARD::AdminLLRequestHandler::Settings

public object saveNegativeSettings inherits KPOPOSTPREAWARD::AdminLLRequestHandler::AdminLLRequestHandler
	override		String	fError = ''
	
	override	List fPrototype =\
			{\
				{ "data", StringType, "data", false }
			}
	override function Dynamic Execute(\
			Dynamic		ctxIn,\
			Dynamic		ctxOut,\
			Record		r )
		
		Object		prgCtx = .PrgSession()
		dynamic	data = web.fromJSON( Web.Unescape( r.data ) )
		CAPI.IniPut( prgCtx.fDbConnect.fLogin, 'kpopostPreAward', 'NegativeSettings', data )
		return .ok( ctxOut )
	end
end
