package KPOHR::Agent

public object KpoHRIncommingFolderSynchronizationAgent inherits LLAGENT::LLAgentObjects::Agents
	override	Integer	fAgentID = 9073
	override	Boolean	fEnabled = TRUE
	public		Integer	fUserID = 1000
	
	override function Assoc Execute()
		Object prgCtx = $sscommon.Utils.GetAdminPrgCtx()
		//assoc ret = $KPOHR.XMLUtils.ExportAttibutesOfXMLMap(prgCtx)
		assoc ret = $KPOHR.XMLUtils.UploadCVsFromDisc(prgCtx)
		return ret
	end
end
