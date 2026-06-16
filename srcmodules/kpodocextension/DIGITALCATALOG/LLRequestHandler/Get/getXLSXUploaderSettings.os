package DIGITALCATALOG::LLRequestHandler::Get

public Object getXLSXUploaderSettings inherits DIGITALCATALOG::LLRequestHandler::LLRequestHandler
	
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx	 = .PrgSession()
		dynamic res = $DIGITALCATALOG.XLSXUtils.getXLSXUploaderSettings( prgCtx )
		if( isDefined( res ) && isNotError( res ) )
			return .ok( ctxOut, res )
		else
			if( isError( res ) )
				return .err( ctxOut, "RH::getXLSXUploaderSettings[ getXLSXUploaderSettings ] Error: " + Error.ErrorToString( res ) )
			else
				return .err( ctxOut, "RH::getXLSXUploaderSettings[ getXLSXUploaderSettings ] Error: " + "Can't read XLSXUploader Settings." )
			end
		end
	end
end
