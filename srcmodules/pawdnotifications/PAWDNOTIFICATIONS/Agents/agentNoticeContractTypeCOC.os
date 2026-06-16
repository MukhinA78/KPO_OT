package PAWDNOTIFICATIONS::Agents

public object agentNoticeContractTypeCOC inherits PAWDNOTIFICATIONS::Agents::Agent
	override	Integer	fAgentID = 9011
	override	Boolean	fEnabled = true
	public		Integer	fUserID = 1000

	override function Assoc Execute()
		Object prgCtx = $sscommon.Utils.GetAdminPrgCtx()
		Assoc exeRes = $PAWDNOTIFICATIONS.Utils.runAgent( prgCtx, 9011, false )
		return exeRes
	end
	
end
