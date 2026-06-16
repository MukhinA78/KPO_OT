package PAWDPERMTEMPLATES::LLRequestHandler::UserAndGroupsAdmin

public object delUserOfGroups inherits PAWDPERMTEMPLATES::LLRequestHandler::PAWDPermTemplatesLLRequestHandler
	override	List	fPrototype = { 
		{ 'userID', IntegerType, 'userID', false }
	}
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \ 
		Record		r )
		
		Object		prgCtx	= $SSCommon.Utils.getAdminPrgCtx()
		Dynamic		res, groupsData = Web.FromJSON( r.groups )
		integer		i  
		string		errMsg = ""
		for( i = 1; i<=Length( groupsData ); i+=1 )
			if( groupsData[i].groupID && r.userID ) 
				res = UAPI.DeleteFromByIDs( prgCtx.USession().fSession, r.userID, Str.StringToInteger( str.string( groupsData[i].groupID ) ) )
				if( IsError( res ) )
					errMsg += " (" + groupsData[i].oName + ") " + Error.ErrorToString( res )+ "."
				end
				string sqlStr = "delete from KUAFChildren_KPOExt where ID=%1 and ChildID=%2"
				sqlStr = str.format( sqlStr, groupsData[i].groupID, r.userID )
				$SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr )
			end
		end
		
		if( errMsg )
			
			return .err( ctxOut, errMsg )
		end
		return .ok( ctxOut )
	end
end
