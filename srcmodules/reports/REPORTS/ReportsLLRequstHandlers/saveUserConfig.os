package REPORTS::ReportsLLRequstHandlers

public object saveUserConfig inherits WEBLL::LLRequestHandler
	
	override	Boolean	fEnabled = true
	override	String	fFuncPrefix = 'reports'
	override	List fPrototype =\
			{\
				{ "userID", IntegerType, "userID", false }, \
				{ "configData", StringType, "configData", false } \
			}
	override function Dynamic Execute(\
			Dynamic		ctxIn, \
			Dynamic		ctxOut, \
			Record		r)
			
		Object		prgCtx = .PrgSession()
		Assoc configData = Web.FromJSON(r.configData)
		String configName = configData.name
		Integer reportId = configData.reportId
		
		string sqlStr = "delete from [RP_UsersConfig] where [UserId] = %1 and [ConfigName] = N'%2'"
		sqlStr = Str.Format(sqlStr, r.userID, configName)
		assoc res = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlStr, true)
		if(!res.ok)
			return $SSCOMMON.Utils.sendJSON(ctxOut, this, web.ToJSON(assoc{"ok" : false, "errMsg": "Error deleting data."}))
		end
		sqlStr = "insert into [RP_UsersConfig] (" + \
			"[UserId], [ReportId], [ConfigName], [Config]) " + \
			"values (:A1, :A2, :A3, :A4)"
		res = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlStr, true, {r.UserID, reportId, configName, r.configData})
		
		return $SSCOMMON.Utils.sendJSON(ctxOut, this, web.ToJSON(assoc{"ok" : true }))
	end
end