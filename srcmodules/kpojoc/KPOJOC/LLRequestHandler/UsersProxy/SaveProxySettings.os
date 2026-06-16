package KPOJOC::LLRequestHandler::UsersProxy

public object SaveProxySettings inherits KPOJOC::LLRequestHandler::KPOJOCLLRequestHandler
	override	List	fPrototype = { 
		{ 'data', StringType, '[]', true, 0 }
	}
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		object		prgCtx	 = .PrgSession()
		Dynamic data = Web.FromJSON( r.data )
		
		recArray dataToSave = recarray.Create( {"userID", "userName", "WFPapID", "proxyID", "before", "groupID", "groupName" } )
		integer i = 1
		boolean dataExist = false
		list groups
		for( i = 1; i <= length( data ); i += 1 )
			if( data[ i ].userID && data[ i ].userName )
				date before = ( data[ i ].before ) ? Date.StringToDate( data[ i ].before, '%Y-%m-%d') : undefined
				RecArray.AddRecord( dataToSave, {	data[ i ].userID,
													data[ i ].userName,
													data[ i ].WFMapID,
													data[ i ].proxyID,
													before,
													data[ i ].GroupID,
													data[ i ].GroupName	} )
				if( data[ i ].proxyID && data[ i ].byDefault )
					
					UAPI.DeleteUserProxyByID( prgCtx.uSession().fSession, data[ i ].userID, UAPI.PROXY_WAPI)
					UAPI.AddUserProxyByID( prgCtx.uSession().fSession, data[ i ].userID, data[ i ].proxyID, UAPI.PROXY_WAPI )
				end
				if( data[ i ].proxyID && !data[ i ].byDefault )
					
					UAPI.DeleteUserProxyByID( prgCtx.uSession().fSession, data[ i ].userID, UAPI.PROXY_WAPI)
				end
				groups = list.setAdd( groups, data[ i ].GroupID)
				dataExist = true
			end
		end
		assoc ret
		if( dataExist )
			string sqlStm = "delete from KPO_JOC_Users_Proxy where GroupID in ( %1 )"
			sqlStm = str.format( sqlStm, str.join( groups, ',' ) )
			ret = $SSCommon.Utils.execSQL( prgCtx, this, sqlStm, true )
			sqlStm = "insert into KPO_JOC_Users_Proxy( [userID], [userName], [WFMapID], [ProxyUserID], [before], [GroupID], [GroupName] ) values ( :A1, :A2, :A3, :A4, :A5, :A6, :A7 )"
			ret = $SSCommon.Utils.execSQLN( prgCtx, this, sqlStm, dataToSave, true )
		end
		ret = assoc{"ok":true}
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( ret ) )
	end
end
