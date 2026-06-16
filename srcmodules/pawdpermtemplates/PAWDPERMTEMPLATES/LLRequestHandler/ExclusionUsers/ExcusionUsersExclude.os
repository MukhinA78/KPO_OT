package PAWDPERMTEMPLATES::LLRequestHandler::ExclusionUsers

public object ExcusionUsersExclude inherits PAWDPERMTEMPLATES::LLRequestHandler::PAWDPermTemplatesLLRequestHandler
	override	List	fPrototype = { { 'gID', 2, 'group id', FALSE }, { 'uID', 2, 'user id', FALSE } }
	
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx	 = $sscommon.Utils.GetAdminPrgCtx()
		Assoc		ret

		ret.ok = true
		
		Dynamic res
		String deleteStmt = "delete from KUAFChildren_KPOExt where ID = :A1 and ChildID = :A2"
		
		Dynamic status = $LLIAPI.UsersPkg.GroupUpdate(
							 prgCtx.USession(),
							 .fArgs.gID,
							 Undefined,
							 Undefined,
							 Undefined,
							 {.fArgs.uID},
							 Undefined)

		if ( status.ok )
				res = $SSCOMMON.Utils.execSQL(prgCtx, this, deleteStmt, false,
							{.fArgs.gID, .fArgs.uID})
															
				if !res.ok
					  	ret.ok = false
						ret.errMsg = res.errMsg
				else
						ret.ok = true
				end
		else
					ret.ok = false
					ret.errMsg = status.errMsg
		end
		
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( ret ) )
	end
end
