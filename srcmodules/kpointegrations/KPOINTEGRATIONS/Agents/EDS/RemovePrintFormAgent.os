package KPOINTEGRATIONS::Agents::EDS

public object RemovePrintFormAgent inherits LLAGENT::LLAgentObjects::Agents
	override	Integer	fAgentID = 9070
	override	Boolean	fEnabled = true
	public		Integer	fUserID = 1000

	override function Assoc Execute()  
		Object prgCtx = $sscommon.Utils.GetAdminPrgCtx()
		Assoc exeRes = $KPOINTEGRATIONS.SignUtils.removePrintForms( prgCtx )
		return exeRes
	end
end
