package KPOPOSTPREAWARD::Agents

public object RemoveDelegationAgent inherits LLAGENT::LLAgentObjects::Agents
	override	Integer	fAgentID = 9034
	override	Boolean	fEnabled = true
	public		String	fName = 'KPO_Remove_Deleaation_Agent'
	public		Integer	fUserID = 1000
	
	override function Assoc Execute()
		Object prgCtx = $sscommon.Utils.GetAdminPrgCtx()
		Dynamic		settings	=	CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'kpopostPreAward', 'KPORemoveDelegationAgentSettings' )
		if( settings && IsNotError( settings ) )
			if( settings.agentEnabled )
				$KPOPOSTPREAWARD.Utils.runRemoveDelegationAgent( prgCtx, .fAgentID )
			end
		end
		
		return assoc{ "ok":true, "errMsg":Undefined }
	end
end
