package KPOINTEGRATIONS::Agents::PSR

public object PermissionsByerAgent inherits LLAGENT::LLAgentObjects::Agents
	
	override	Integer	fAgentID = 9024
	override	Boolean	fEnabled = TRUE
	public		Integer	fUserID = 1000
		
	override function Assoc Execute()
		
		Object prgCtx = $sscommon.Utils.GetAdminPrgCtx()
		Dynamic res
		Assoc retVal = Assoc{'ok':true, 'errMsg':'', 'value':Undefined}
		String tempStr
		
		res = CAPI.IniGet(prgCtx.fDbConnect.fLogin, 'PAWDPATCHES', 'PermissionsByerAgent')
		
		String logFile = res.logFile
		
		if IsUndefined(res) or IsError(res)
			
			retVal.ok = false
			retVal.errMsg = "Cannot read settings PAWDPATCHES:PermissionsByerAgent"
			$SSCOMMON.Utils.AgentLog(retVal.errMsg, logFile)
			return retVal
		end		
		
		Boolean EnableLogging = res.EnableLogging
		if (EnableLogging)
			tempStr = "*** Agent started ***"
			$SSCOMMON.Utils.AgentLog(tempStr, logFile)
		end
		
		Dynamic			dbResults
		String			sqlStatement
		Object			dbConnect = prgCtx.fDbConnect
		CAPICONNECT 	LLConnect = dbConnect.fConnection
		
		sqlStatement = 	"select k.RecordID, k.Node, k.UserGroups, k.UserGroupsOld, k.Right1, k.Right2" + \
						" from KPO_PA_BuyersPermsQueue k"
						
		dbResults = CAPI.Exec(LLConnect, sqlStatement)
				
		if IsError(dbResults)
			retVal.ok = FALSE
			retVal.errMsg = Str.String(dbResults)
			return retVal
		end
		
		Dynamic row
		Integer rowCount = Length(dbResults)
		for row in dbResults
			
			if (EnableLogging)
				$SSCOMMON.Utils.AgentLog("Input params: " + Str.String(row), logFile)
			end
			res = $KPOINTEGRATIONS.PsrUtils.SetPermBuyerFromQueue(prgCtx,
					row.Node, 
					Str.StringToValue(row.UserGroups),
					Str.StringToValue(row.UserGroupsOld),
					row.Right1, 
					row.Right2)
			if (EnableLogging)
				$SSCOMMON.Utils.AgentLog("Result: " + Str.String(res), logFile)
			end
			sqlStatement = "delete from KPO_PA_BuyersPermsQueue where RecordID = " + Str.String(row.RecordID)
			res = CAPI.Exec(LLConnect, sqlStatement)
			
		end
		
		if (EnableLogging)
			tempStr = "*** Agent finished, row count = " + Str.String(rowCount) + " ***"
			$SSCOMMON.Utils.AgentLog(tempStr, logFile)
		end
		retVal.value = "Agent executed!"
		return retVal
	end
end

