package KPOHR::Agent

public object DictSyncAgent inherits LLAGENT::LLAgentObjects::Agents
	override	Integer	fAgentID = 9030
	override	Boolean	fEnabled = true
	public		Integer	fUserID = 1000
	
	override function Assoc Execute()
		Object prgCtx = $sscommon.Utils.GetAdminPrgCtx()
		Assoc ret = assoc{"ok":true, "errMsg":Undefined}
		Dynamic		settings	=	CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'kpohr', 'DictSyncAgentSettings' )
		if( settings && IsNotError( settings ) )
			if( settings.agentEnabled )
				ret = $KPOHR.Utils.runDictSyncAgent( prgCtx )
			end
		end
		
		return ret
	end
end
