package KPOPOSTPREAWARD::LLRequestHandler::get

public Object getDepartmentUsersAndFBType inherits KPOPOSTPREAWARD::LLRequestHandler::LLRequestHandler
	override	Boolean	fEnabled = true
	override function Dynamic Execute(\
			Dynamic		ctxIn,\
			Dynamic		ctxOut,\
			Record		r )
		
		object		uPprgCtx = .PrgSession()
		Object		prgCtx = $SSCommon.Utils.getAdminPrgCtx()
		integer		userID = uPprgCtx.fUserID
		dynamic cs = $KPOPostPreAward.Utils.getCommonSettings( prgCtx )
		
		if( !isDefined( cs ) )
			return .err( ctxOut, "Module KPOPostPreAward is't configured." )
		end
		
		assoc		ret = assoc{ "type" : 1, "users" : undefined }
		boolean		isUser = $KPOPostPreAward.Utils.userIsExistInGroup( prgCtx, cs.UserRoleID, userID ),
					isExpeditor = $KPOPostPreAward.Utils.userIsExistInGroup( prgCtx, cs.ExpeditorRoleID, userID )
		if( !isUser && isExpeditor )
			ret.type = 2
			return .ok( ctxOut, ret )
		end
		assoc usersData
		integer performerDepartmentID, udGroupID
		
		if( isUser && !isExpeditor )
			performerDepartmentID = $KPOPostPreAward.Utils.getPerformerDepartment( prgCtx, cs, userID )
		end
		
		if( !performerDepartmentID )
			return .err( ctxOut, "Error getting department for User." )
		end
		
		udGroupID = $KPOPostPreAward.Utils.getUserGroup( prgCtx, performerDepartmentID )
		
		if( !udGroupID )
			return .err( ctxOut, "Error getting User Manager Group." )
		end
		
		usersData = $KPOPostPreAward.Utils.getUsersOfGroup( prgCtx, udGroupID )
		if( !usersData.ok )
			return .err( ctxOut, "Error getting Users of User Manager Group." )
		end
		ret.users = usersData.data;
		return .ok( ctxOut, ret  )
	end
end
