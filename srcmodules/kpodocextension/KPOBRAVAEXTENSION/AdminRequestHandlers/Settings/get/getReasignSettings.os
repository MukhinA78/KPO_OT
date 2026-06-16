package KPOBRAVAEXTENSION::AdminRequestHandlers::Settings::get

public Object getReasignSettings inherits KPOBRAVAEXTENSION::AdminRequestHandlers::AdminRequestHandler
	
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx	 = .PrgSession()
		
		dynamic res = $KPOBRAVAEXTENSION.Utils.getReasignSettings( prgCtx )
		if( isNotError( res ) )
			return .ok( ctxOut, res)
		else
			return .err( ctxOut, "RH::getCommonSettings[ getCommonSettings ] Error: " + Error.ErrorToString( res ) )
		end
	end
end
