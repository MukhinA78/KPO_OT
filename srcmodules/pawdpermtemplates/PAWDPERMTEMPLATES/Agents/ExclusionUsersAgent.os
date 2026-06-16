package PAWDPERMTEMPLATES::Agents

public object ExclusionUsersAgent inherits LLAGENT::LLAgentObjects::Agents
	override	Integer	fAgentID = 9027
	override	Boolean	fEnabled = TRUE
	public		Integer	fUserID = 1000
	public 		String	fLogFile = "C:\opentext\logs\agents\exclusion_users.txt"
	
	override function Assoc Execute()	
		Object prgCtx = $sscommon.Utils.GetAdminPrgCtx()
		Dynamic res
		Assoc retVal = Assoc{'ok':true, 'errMsg':''}
		String logFile = .fLogFile
		String tempStr
		
		tempStr = "*** Agent started ***"
		$SSCOMMON.Utils.AgentLog(tempStr, logFile)
				
		res = $PAWDPERMTEMPLATES.Utils.ExcludeTempUsersFromGroups(prgCtx)
		
		Dynamic rec
		for rec in res.data
			String fieldName
			tempStr = ""
			for fieldName in RecArray.FieldNames(rec)
				tempStr += Str.String(rec.(fieldName)) + Str.Tab()
			end
			$SSCOMMON.Utils.AgentLog(tempStr, logFile)
		end
		tempStr = "Agent finished. Rows count: " + Str.String(Length(res.data))
		$SSCOMMON.Utils.AgentLog(tempStr, logFile)
		
		return retVal
	end
end
