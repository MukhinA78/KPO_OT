package DIGITALCATALOG::AdminRequestHandlers::Settings::get

public Object getExtSettings inherits DIGITALCATALOG::AdminRequestHandlers::AdminRequestHandler
	
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx	 = .PrgSession()
		boolean isAdmin = $LLIAPI.FactoryUtil.IsCreatable( prgCtx, $WebAdmin.WebAdminPrivilege.fID )
		if( !isAdmin )
			return .err( ctxOut, "Sorry, you don't have permissions for this request." )
		end
		dynamic res = $DIGITALCATALOG.ExtUtils.getExtSettings( prgCtx )
		if( isNotError( res ) )
			return .ok( ctxOut, res.data )
		else
			return .err( ctxOut, "RH::getExtSettings[ getExtSettings ] Error: " + Error.ErrorToString( res ) )
		end
	end
end
