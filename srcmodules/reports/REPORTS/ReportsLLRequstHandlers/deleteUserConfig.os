package REPORTS::ReportsLLRequstHandlers

public object deleteUserConfig inherits WEBLL::LLRequestHandler
	
	override	Boolean	fEnabled = true
	override	String	fFuncPrefix = 'reports'
	override	List fPrototype =\
			{\
				{ "userID", IntegerType, "userID", false }, \
				{ "reportName",StringType, "reportID", false } \
			}
	override function Dynamic Execute(\
			Dynamic		ctxIn, \
			Dynamic		ctxOut, \
			Record		r)
			
		Object		prgCtx = .PrgSession()
		
		string sqlStr = "delete from [RP_UsersConfig] where [UserId] = %1 and [ConfigName] = N'%2'"
		sqlStr = Str.Format(sqlStr, r.userID, r.reportName)
		assoc res = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlStr, true)
		
		return $SSCOMMON.Utils.sendJSON(ctxOut, this, web.ToJSON(res))
	end
end