package PAWDATTRIBUTES::Agents

public object procurementContractsProfileCatAgent inherits PAWDATTRIBUTES::Agents::Agent
	override	Integer	fAgentID = 9015
	override	Boolean	fEnabled = true
	public		Integer	fUserID = 1000
	
	override function Assoc Execute()
		Object prgCtx = $sscommon.Utils.GetAdminPrgCtx()
		Assoc exeRes
		// get settings
		Dynamic settings = $PAWDATTRIBUTES.Utils.getProcurementContractsProfileCatSettings( prgCtx )
		if( settings && IsNotError( settings ) )
			if( settings.asAgent && settings.agentEnabled )
				exeRes = $PAWDATTRIBUTES.AgentUtils.runProcurementContractsProfileCatAgent( prgCtx, .fAgentID )
			end
		end
		return exeRes
	end
end
