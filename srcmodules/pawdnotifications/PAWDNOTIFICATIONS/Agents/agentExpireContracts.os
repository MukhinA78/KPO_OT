package PAWDNOTIFICATIONS::Agents

public object agentExpireContracts inherits PAWDNOTIFICATIONS::Agents::Agent
	override	Integer	fAgentID = 9023
	override	Boolean	fEnabled = true
	public		Integer	fUserID = 1000

	override function Assoc Execute()
		Object prgCtx = $sscommon.Utils.GetAdminPrgCtx()
		Assoc exeRes = $PAWDNOTIFICATIONS.Utils.runAgent(prgCtx, .fAgentID, false)
		return exeRes
	end
end
