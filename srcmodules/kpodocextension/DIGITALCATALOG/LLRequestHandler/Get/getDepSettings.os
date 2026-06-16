package DIGITALCATALOG::LLRequestHandler::Get

public Object getDepSettings inherits DIGITALCATALOG::LLRequestHandler::LLRequestHandler
	
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx	 = .PrgSession()
		dynamic res = $DIGITALCATALOG.DepUtils.getDepSettings( prgCtx )
		if( isDefined( res ) && isNotError( res ) )
			return .ok( ctxOut, res )
		else
			if( isError( res ) )
				return .err( ctxOut, "RH::getDepSettings[ getDepSettings ] Error: " + Error.ErrorToString( res ) )
			else
				return .err( ctxOut, "RH::getDepSettings[ getDepSettings ] Error: " + "Can't read Attributes Dependencies Settings." )
			end
		end
	end
end
