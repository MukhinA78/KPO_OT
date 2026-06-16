package KPOINTEGRATIONS::Agents::Emoc

public object KPOINTEGRATIONSEmocSinchronisationAgent inherits LLAGENT::LLAgentObjects::Agents
	override	Integer	fAgentID = 9017
	override	Boolean	fEnabled = true
	public		Integer	fUserID = 1000

	override function Assoc Execute()  
		Object prgCtx = $sscommon.Utils.GetAdminPrgCtx()
		Assoc exeRes = $KPOINTEGRATIONS.EmocUtils.runSynchronizationAgent( prgCtx )
		return exeRes
	end
end
