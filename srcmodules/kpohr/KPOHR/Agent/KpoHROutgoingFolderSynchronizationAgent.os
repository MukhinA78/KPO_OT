package KPOHR::Agent

public object KpoHROutgoingFolderSynchronizationAgent inherits LLAGENT::LLAgentObjects::Agents
	override	Integer	fAgentID = 9074
	override	Boolean	fEnabled = TRUE
	public		Integer	fUserID = 1000
	
	override function Assoc Execute()
		Object prgCtx = $sscommon.Utils.GetAdminPrgCtx()
		assoc ret = $KPOHR.XMLUtils.CreateXMLDictionariesFile( prgCtx )
		return ret
	end
end
