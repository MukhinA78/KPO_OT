package KPOHR::Agent

public object UpdatePermissionsFromOrgChartChanges inherits LLAGENT::LLAgentObjects::Agents
	override	Integer	fAgentID = 9036
	override	Boolean	fEnabled = TRUE
	public		Integer	fUserID = 1000
	public 		String	fLogFile = "C:\OPENTEXT\logs\agents\9036_Update_permissions_from_OrgChart_changes_Agent.txt"
	
	override function Assoc Execute()	
		String logFile = .fLogFile
		
		$SSCOMMON.Utils.AgentLog("*** Agent started ***", logFile)
		
		Object prgCtx = $sscommon.Utils.GetAdminPrgCtx()
		Assoc ret = assoc{"ok":true, "errMsg":Undefined}
		Dynamic		settings	=	CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'kpohr', 'UpdatePermissionsFromOrgChartAgentSettings' )
		if( settings && IsNotError( settings ) )
			if( settings.agentEnabled )
				ret = $KPOHR.Utils.runUpdatePermissionsFromOrgChartChangesAgent( prgCtx )
				if( !ret.ok )
					$SSCOMMON.Utils.AgentLog(str.format( "Error: %1", ret.errMsg ), logFile)
				end
			end
		end
		$SSCOMMON.Utils.AgentLog("*** Agent finished ***", logFile)
		$SSCOMMON.Utils.AgentLog(" ", logFile)
		return ret
	end
end
