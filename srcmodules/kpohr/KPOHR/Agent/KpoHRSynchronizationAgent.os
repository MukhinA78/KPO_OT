package KPOHR::Agent

public object KpoHRSynchronizationAgent inherits LLAGENT::LLAgentObjects::Agents
	override	Integer	fAgentID = 9016
	override	Boolean	fEnabled = true
	public		Integer	fUserID = 1000
	
	override function Assoc Execute()
		Object prgCtx = $sscommon.Utils.GetAdminPrgCtx()
		// get settings
		Dynamic		settings	=	CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'kpohr', 'SynchronizationAgentSettings' )
		if( settings && IsNotError( settings ) )
			if( settings.agentEnabled )
				$KPOHR.Utils.runSynchronizationAgent( prgCtx, .fAgentID )
			end
		end
		return Assoc{}
	end
end
