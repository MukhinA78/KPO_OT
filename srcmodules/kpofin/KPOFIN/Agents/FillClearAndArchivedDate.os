package KPOFIN::Agents

public object FillClearAndArchivedDate inherits LLAGENT::LLAgentObjects::Agents
	override	Integer	fAgentID = 9032
	override	Boolean	fEnabled = true
	public		String	fName = 'KPO_FIN_Clear_Archive_Date_Agent'
	public		Integer	fUserID = 1000
	
	override function Assoc Execute()
		Object prgCtx = $sscommon.Utils.GetAdminPrgCtx()
		Assoc ret = assoc{"ok":true, "errMsg":Undefined}
		Dynamic		settings	=	CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'kpofin', 'agentFillClearAndArchivedDate' )
		if( settings && IsNotError( settings ) )
			if( settings.agentEnabled )
				ret = $KPOFIN.Utils.runAgentFillClearAndArchivedDate( prgCtx, .fAgentID)
			end
		end
		
		return ret
	end
end
