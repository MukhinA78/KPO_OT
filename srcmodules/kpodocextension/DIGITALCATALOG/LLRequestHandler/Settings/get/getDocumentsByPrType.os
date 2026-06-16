package DIGITALCATALOG::LLRequestHandler::Settings::get

public Object getDocumentsByPrType inherits DIGITALCATALOG::LLRequestHandler::LLRequestHandler
	override	List fPrototype =\
		{\
			{ "prTypeID", IntegerType, "prTypeID", true } \
		}
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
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
		
		dynamic filters = Web.FromJSON( ( isFeature( r, "filters" ) && isDefined( r.filters ) ) ? r.filters : "{}" )
		assoc prTypesData = $DIGITALCATALOG.DCUtils.getDocumentsByPrType( prgCtx, r.prTypeID, undefined, undefined, filters )
		if( !prTypesData.ok )
			return .err( ctxOut,  "RH::getDocumentsByPrType[ getDocumentsByPrType ] Error: " + prTypesData.errMsg )
		end
		return .ok( ctxOut, prTypesData.data )
	end
end
