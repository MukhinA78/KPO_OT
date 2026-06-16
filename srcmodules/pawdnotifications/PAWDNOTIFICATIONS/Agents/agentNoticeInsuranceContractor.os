package PAWDNOTIFICATIONS::Agents

public object agentNoticeInsuranceContractor inherits PAWDNOTIFICATIONS::Agents::Agent
	override	Integer	fAgentID = 9013
	override	Boolean	fEnabled = true
	public		Integer	fUserID = 1000
	
	override function Assoc Execute()
		Object prgCtx = $sscommon.Utils.GetAdminPrgCtx()
		Assoc exeRes = $PAWDNOTIFICATIONS.Utils.runAgent( prgCtx, 9013, false )
		return exeRes
	end
end
