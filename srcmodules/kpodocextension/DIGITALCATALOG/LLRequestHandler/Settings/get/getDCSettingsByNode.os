package DIGITALCATALOG::LLRequestHandler::Settings::get

public Object getDCSettingsByNode inherits DIGITALCATALOG::LLRequestHandler::LLRequestHandler
	override	List fPrototype =\
		{\
			{ "nodeID", IntegerType, "nodeID", true }
		}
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
		assoc res = $DIGITALCATALOG.DCUtils.getDCSettingsByNode( prgCtx, r.nodeID )
		if( res.ok )
			if( length( res.data ) > 0 )
				return .ok( ctxOut, res.data[ 1 ] )
			else
				return .ok( ctxOut, assoc{"Settings":assoc{"rules" :{} } } )
			end
		else
			return .err( ctxOut, "RH::getDCSettingsByNode[ getDCSettingsByNode ] Error: " + res.errMsg )
		end
	end
end
