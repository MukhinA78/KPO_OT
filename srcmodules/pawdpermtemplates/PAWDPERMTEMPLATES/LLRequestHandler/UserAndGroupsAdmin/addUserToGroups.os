package PAWDPERMTEMPLATES::LLRequestHandler::UserAndGroupsAdmin

public object addUserToGroups inherits PAWDPERMTEMPLATES::LLRequestHandler::PAWDPermTemplatesLLRequestHandler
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
			if( !groupsData[i].alreadyAdded && groupsData[i].groupID && r.userID )
				string deleteDate = groupsData[i].exDate//'2024-04-24'
				if( deleteDate )
					string sqlStr = "insert into KUAFChildren_KPOExt( ID, ChildID, FromDate, ToDate) values ( %1, %2, GETDATE(), N'%3')"
					sqlStr = str.format( sqlStr, groupsData[i].groupID, r.userID, deleteDate)
					$SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr )
				end
				
				res = UAPI.AddToByIDs( prgCtx.USession().fSession, r.userID, Str.StringToInteger( str.string( groupsData[i].groupID ) ) )
				if( IsError( res ) )
					errMsg += " (" + groupsData[i].oName + ") " + Error.ErrorToString( res )+ "."
				end 
			end
		end
		if( errMsg )
			
			return .err( ctxOut, errMsg )
		end
		return .ok( ctxOut )
	end
end
