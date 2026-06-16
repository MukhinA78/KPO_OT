package KPOJOC::LLRequestHandler::UsersProxy

public object removeAssign inherits KPOJOC::LLRequestHandler::KPOJOCLLRequestHandler
	override	List	fPrototype = { 
		{ 'userID', integerType, 0, true, 0 },
		{ 'byDefault', integerType, 0, true, 0 },
		{ 'wfMapID', integerType, 0, true, 0 }
	}
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		object		prgCtx	 = .PrgSession()
		assoc ret
		
		dynamic res
		if( r.byDefault )
			res = UAPI.DeleteUserProxyByID( prgCtx.uSession().fSession, r.userID, UAPI.PROXY_WAPI)
			if( isNotError( res ) )
				ret = assoc{"ok":true}
			else
				ret = assoc{"ok":false, "errMsg": error.errorToString( res ) }
				return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( ret ) )
			end
		end
		// remove custom assign
		if( r.wfMapID )
			string sqlStr = "update KPO_JOC_Users_Proxy set ProxyUserID = null where userID = %1 and WFMapID = %2"
			sqlStr = str.format( sqlStr, r.userID, r.wfMapID )
			ret = $SSCommon.Utils.execSQL( prgCtx, this, sqlStr, true )
		end
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( ret ) )
	end
end
