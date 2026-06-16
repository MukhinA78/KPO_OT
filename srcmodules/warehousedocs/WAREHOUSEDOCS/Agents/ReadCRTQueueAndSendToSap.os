package WAREHOUSEDOCS::Agents

public Object ReadCRTQueueAndSendToSap inherits LLAGENT::LLAgentObjects::Agents
	override	Integer	fAgentID = 9040
	override	Boolean	fEnabled = true
	
	
	override function Assoc Execute()
		Object prgCtx = $sscommon.Utils.GetAdminPrgCtx()
		Assoc ret = assoc{"ok":true, "errMsg":Undefined}
		
		ret = $WAREHOUSEDOCS.UtilsNew.runAgentCRTQueueToSap(prgCtx)	
		
		return ret
	end
end
