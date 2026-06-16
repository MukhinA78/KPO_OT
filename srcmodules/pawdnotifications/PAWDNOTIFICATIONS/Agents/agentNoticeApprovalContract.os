package PAWDNOTIFICATIONS::Agents

public object agentNoticeApprovalContract inherits PAWDNOTIFICATIONS::Agents::Agent
	override	Integer	fAgentID = 9014
	override	Boolean	fEnabled = false //false by BUG2696
	public		Integer	fUserID = 1000

	override function Assoc Execute()
		Object prgCtx = $sscommon.Utils.GetAdminPrgCtx()
		Assoc exeRes = $PAWDNOTIFICATIONS.Utils.runAgent( prgCtx, 9014, false )
		return exeRes	
	end
end
