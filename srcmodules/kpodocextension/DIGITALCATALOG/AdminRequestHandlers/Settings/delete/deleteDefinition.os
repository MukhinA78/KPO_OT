package DIGITALCATALOG::AdminRequestHandlers::Settings::delete

public Object deleteDefinition inherits DIGITALCATALOG::AdminRequestHandlers::AdminRequestHandler
	override	List fPrototype =\
			{\
				{ "attrID", IntegerType, "attrID", false }
			}
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx	 = .PrgSession()
		boolean isAdmin = $LLIAPI.FactoryUtil.IsCreatable( prgCtx, $WebAdmin.WebAdminPrivilege.fID )
		if( !isAdmin )
			return .err( ctxOut, "Sorry, you don't have permissions for this request." )
		end
		dynamic res = $DIGITALCATALOG.ExtUtils.deleteExtDefenition( prgCtx, r.attrID )
		if( isNotError( res ) )
			return .ok( ctxOut, res.data )
		else
			return .err( ctxOut, "RH::deleteDefinition[ deleteDefinition ] Error: " + Error.ErrorToString( res ) )
		end
	end
end
