package CATEGORYEDITOR::AdminRequestHandlers::Settings

public Object getCommonSettings inherits CATEGORYEDITOR::AdminRequestHandlers::AdminRequestHandler
	
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx	 = .PrgSession()
		dynamic res = $CATEGORYEDITOR.Utils.getCommonSettings( prgCtx )
		if( isNotError( res ) )
			return .ok( ctxOut, res)
		else
			return .err( ctxOut, "RH::getCommonSettings[ getCommonSettings ] Error: " + Error.ErrorToString( res ) )
		end
	end
end
