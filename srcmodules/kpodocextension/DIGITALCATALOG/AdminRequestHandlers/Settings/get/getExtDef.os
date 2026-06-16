package DIGITALCATALOG::AdminRequestHandlers::Settings::get

public Object getExtDef inherits DIGITALCATALOG::AdminRequestHandlers::AdminRequestHandler
	
	override	List fPrototype =\
		{\
			{ "catID", IntegerType, "catID", true },
			{ "attrID", IntegerType, "attrID", true }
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
		assoc res = $DIGITALCATALOG.ExtUtils.getExtDef( prgCtx, r.catID, r.attrID )
		if( res.ok )
			if( length( res.data ) > 0 )
				return .ok( ctxOut, res.data )
			else
				return .ok( ctxOut, undefined )
			end
		else
			return .err( ctxOut, "RH::getExtDef[ getExtDef ] Error: " + res.errMsg )
		end
	end
end
