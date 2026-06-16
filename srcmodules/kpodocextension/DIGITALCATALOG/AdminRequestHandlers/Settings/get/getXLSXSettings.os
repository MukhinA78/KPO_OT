package DIGITALCATALOG::AdminRequestHandlers::Settings::get

public Object getXLSXSettings inherits DIGITALCATALOG::AdminRequestHandlers::AdminRequestHandler
	
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx	 = .PrgSession()
		boolean isAdmin = $LLIAPI.FactoryUtil.IsCreatable( prgCtx, $WebAdmin.WebAdminPrivilege.fID )
		if( !isAdmin )
			return .err( ctxOut, "Sorry, you don't have permissions for this request." )
		end
		dynamic res = $DIGITALCATALOG.DCUtils.getXLSXSettings( prgCtx )
		if( isNotError( res ) )
			return .ok( ctxOut, res)
		else
			return .err( ctxOut, "RH::getXLSXSettings[ getXLSXSettings ] Error: " + Error.ErrorToString( res ) )
		end
	end
end
