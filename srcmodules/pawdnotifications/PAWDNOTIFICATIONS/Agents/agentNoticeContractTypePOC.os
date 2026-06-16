package PAWDNOTIFICATIONS::Agents

public object agentNoticeContractTypePOC inherits PAWDNOTIFICATIONS::Agents::Agent
	override	Integer	fAgentID = 9010
	override	Boolean	fEnabled = true
	public		Integer	fUserID = 1000

	override function Assoc Execute()
		Object prgCtx = $sscommon.Utils.GetAdminPrgCtx()
		Assoc exeRes = $PAWDNOTIFICATIONS.Utils.runAgent( prgCtx, 9010, false )
		return exeRes
	end
	
end
