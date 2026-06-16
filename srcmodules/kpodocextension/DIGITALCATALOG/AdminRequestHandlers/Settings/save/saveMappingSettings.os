package DIGITALCATALOG::AdminRequestHandlers::Settings::save

public Object saveMappingSettings inherits DIGITALCATALOG::AdminRequestHandlers::AdminRequestHandler
	
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx	 = .PrgSession()
		
		boolean isAdmin = $LLIAPI.FactoryUtil.IsCreatable( prgCtx, $WebAdmin.WebAdminPrivilege.fID )
		if( !isAdmin )
			return .err( ctxOut, "Sorry, you don't have permissions for this request." )
		end
		Dynamic		dataForSave	=	Web.FromJSON( r.data )
		if(	dataForSave )
			CAPI.IniPut( prgCtx.fDbConnect.fLogin, 'DCCATALOG', 'MappingSettings', dataForSave )
			return .ok( ctxOut)
		else
			return .err( ctxOut, "RH::saveMappingSettings[ IniPut ] Error: " + 'Incorrect data for save.' )
		end
	end
end
