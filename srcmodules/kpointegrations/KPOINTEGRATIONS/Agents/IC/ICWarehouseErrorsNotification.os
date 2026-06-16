package KPOINTEGRATIONS::Agents::IC

public object ICWarehouseErrorsNotification inherits LLAGENT::LLAgentObjects::Agents
	override	Integer	fAgentID = 9018
	override	Boolean	fEnabled = true
	public		Integer	fUserID = 1000
	
	override function Assoc Execute()
		Object prgCtx = $sscommon.Utils.GetAdminPrgCtx()
		Assoc settings = $KPOINTEGRATIONS.ICUtils.getICSettings(prgCtx)
		if !settings.ok || !settings.main.IsActive
			return assoc{ "ok" : false, "errMsg" : "Functionality is disabled." }
		end
		Assoc exeRes = $KPOINTEGRATIONS.ICUtils.runICErrorsAgentNow( prgCtx )
		return exeRes
	end
end