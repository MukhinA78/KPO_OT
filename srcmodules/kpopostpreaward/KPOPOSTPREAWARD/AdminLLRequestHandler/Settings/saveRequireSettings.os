package KPOPOSTPREAWARD::AdminLLRequestHandler::Settings

public object saveRequireSettings inherits KPOPOSTPREAWARD::AdminLLRequestHandler::AdminLLRequestHandler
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
		dynamic	dataForSave = web.fromJSON( Web.Unescape( r.data ) )
		
		if(	dataForSave )
			
			CAPI.IniPut( prgCtx.fDbConnect.fLogin, 'kpopostPreAward', 'RequireSettings', dataForSave )
			return .ok( ctxOut )
		else
			return .err( ctxOut, 'Incorrect data saving.' )
		end
	end
end
