package DIGITALCATALOG::LLRequestHandler::Settings

public Object checkPermissions inherits DIGITALCATALOG::LLRequestHandler::LLRequestHandler
	
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		request )
		
		//Object		prgCtx	 = .PrgSession()
		
		return .ok( ctxOut, true )
	end
end
