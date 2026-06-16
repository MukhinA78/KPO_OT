package PAWDNOTIFICATIONS::Agents

public object agentFinancialGuaranteeContractor inherits PAWDNOTIFICATIONS::Agents::Agent
	override	Integer	fAgentID = 9012
	override	Boolean	fEnabled = true
	public		Integer	fUserID = 1000

	override function Assoc Execute()
		Object prgCtx = $sscommon.Utils.GetAdminPrgCtx()
		Assoc exeRes = $PAWDNOTIFICATIONS.Utils.runAgent( prgCtx, 9012, false )
		return exeRes
	end
end
