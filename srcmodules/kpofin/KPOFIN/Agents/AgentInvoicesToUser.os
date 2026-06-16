package KPOFIN::Agents

public object AgentInvoicesToUser inherits LLAGENT::LLAgentObjects::Agents
	override	Integer	fAgentID = 9031
	override	Boolean	fEnabled = true
	public		String	fName = 'KPO_FIN_Invoice_To_User_Agent'
	public		Integer	fUserID = 1000
	
	override function Assoc Execute()
		Object prgCtx = $sscommon.Utils.GetAdminPrgCtx()
		Assoc ret = assoc{"ok":true, "errMsg":Undefined}
		Dynamic		settings	=	CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'kpofin', 'agentInvoicesToUser' )
		if( settings && IsNotError( settings ) )
			if( settings.agentEnabled )
				ret = $KPOFIN.Utils.runAgentInvoicesToUser( prgCtx, .fAgentID)
			end
		end
		
		return ret
	end
end
