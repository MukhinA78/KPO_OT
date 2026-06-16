package DIGITALCATALOG::LLRequestHandler::Settings::get

public Object getProjectsTypes inherits DIGITALCATALOG::LLRequestHandler::LLRequestHandler
	
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		request )
		
		Object		prgCtx	= .PrgSession()
		
		dynamic cs = $DIGITALCATALOG.DCUtils.getCommonSettings( prgCtx )
		if!( cs && cs.MDRCompaundTemplateID )
			return .err( ctxOut, "RH::getDCSettings[ getCommonSettings ] Error: " + "Parametr 'MDRCompaundTemplateID' in Common settings was skipped. " )
		end
		
		boolean isAdmin = $LLIAPI.FactoryUtil.IsCreatable( prgCtx, $WebAdmin.WebAdminPrivilege.fID )
		if( !isAdmin )
			boolean isWHAdmin = $DIGITALCATALOG.Utils.checkUserInGroup( prgCtx, prgCtx.fUserID, cs.adminsGroupID )
			if( !isWHAdmin )
				return .err( ctxOut, "Sorry, you don't have permissions for this request." )
			end
		end
		
		assoc typesData = $DIGITALCATALOG.DCUtils.getPrTypesData( prgCtx )
		
		if( !typesData.ok )
			return .err( ctxOut, "RH::getProjectsTypes[ getPrTypesData ] Error: " + typesData.errMsg )
		end
		return .ok( ctxOut, typesData.data )
	end
end
