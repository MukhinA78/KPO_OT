package KPOJOC::LLRequestHandler::UsersProxy

public object removeSettingsRow inherits KPOJOC::LLRequestHandler::KPOJOCLLRequestHandler
	override	List	fPrototype = { 
		{ 'userID', integerType, 0, true, 0 },
		{ 'wfMapID', integerType, 0, false, 0 }
	}
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		object		prgCtx	 = .PrgSession()
		assoc ret
		
		string sqlStr = "delete from KPO_JOC_Users_Proxy where userID = :A1 and WFMapID = :A2"
		ret = $SSCommon.Utils.execSQL( prgCtx, this, sqlStr, true, { r.userID, r.wfMapID } )
		
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( ret ) )
	end
end
