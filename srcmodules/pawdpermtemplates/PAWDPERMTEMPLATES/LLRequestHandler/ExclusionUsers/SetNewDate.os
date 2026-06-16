package PAWDPERMTEMPLATES::LLRequestHandler::ExclusionUsers

public object SetNewDate inherits PAWDPERMTEMPLATES::LLRequestHandler::PAWDPermTemplatesLLRequestHandler
	override	List	fPrototype = { { 'gID', 2, 'group id', FALSE }, { 'uID', 2, 'user id', FALSE }}
	
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx	 = $sscommon.Utils.GetAdminPrgCtx()
		Assoc		ret

		ret.ok = true
		Date newDate = Date.StringToDate(r.newDate, "%Y-%m-%dT%H:%M:%S")
		
		String updateStmt = "update KUAFChildren_KPOExt" + \
 							" set FromDate = :A1, ToDate = :A2" + \
 							" where ID = :A3 and ChildID = :A4"
 		Dynamic res
 		
		//Object prgCtx = $sscommon.Utils.GetAdminPrgCtx()
		res = $SSCOMMON.Utils.execSQL(prgCtx, this, updateStmt, false, {Date.Now(), newDate, .fArgs.gID, .fArgs.uID})
													
		if !res.ok
			ret.ok = false
			ret.errMsg = res.errMsg
			
		end	
		
		
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( ret ) )
	end
end
