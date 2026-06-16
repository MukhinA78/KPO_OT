package KPOFIN::Agents

public Object ClearAsyncReports inherits LLAGENT::LLAgentObjects::Agents
	override	Integer	fAgentID = 9037
	override	Boolean	fEnabled = true
	public		String	fName = 'KPO_FIN_ClearAsyncReports'
	public		Integer	fUserID = 1000
	
	override function Assoc Execute()
		Object prgCtx = $sscommon.Utils.GetAdminPrgCtx()
		Assoc ret = assoc{"ok":true, "errMsg":Undefined}
		Dynamic		settings	=	CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'kpofin', 'agentClearAsyncReports' )
		if( settings && IsNotError( settings ) )
			if( settings.agentEnabled )
				ret = $KPOFIN.Utils.runClearAsyncReports( prgCtx, .fAgentID)
			end
		end
		
		return ret
	end
end
