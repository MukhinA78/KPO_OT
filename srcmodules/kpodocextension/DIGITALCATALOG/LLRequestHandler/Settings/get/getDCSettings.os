package DIGITALCATALOG::LLRequestHandler::Settings::get

public Object getDCSettings inherits DIGITALCATALOG::LLRequestHandler::LLRequestHandler
	
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx	 = .PrgSession()
		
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
		
		assoc templateAttrsData = $DIGITALCATALOG.DCUtils.getAttrsFromTemplate( prgCtx, cs.MDRCompaundTemplateID )
		assoc templateAttrsExtData = $DIGITALCATALOG.DCUtils.getAttrsFromTemplate( prgCtx, cs.MDRCompaundTemplateExtID )
		
		if( !templateAttrsData.ok )
			return .err( ctxOut, "RH::getDCSettings[ getAttrsFromTemplate ] Error: " + templateAttrsData.errMsg )
		end
		if( templateAttrsExtData.ok )
			dynamic key
			list keys = assoc.keys( templateAttrsExtData.data )
			for key in keys
				templateAttrsData.data.( key ) = templateAttrsExtData.data.( key )
			end
		end
		return .ok( ctxOut, assoc{ "templateAttrs" : templateAttrsData.data } )
	end
end
