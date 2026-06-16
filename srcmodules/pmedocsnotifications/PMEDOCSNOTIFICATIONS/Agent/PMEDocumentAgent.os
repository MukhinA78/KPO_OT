package PMEDOCSNOTIFICATIONS::Agent

public object PMEDocumentAgent inherits PMEDOCSNOTIFICATIONS::Agent::#'PmedocsNotifications Agents'#

	override	Integer	fAgentID = 9080 
	override	Boolean	fEnabled = TRUE
	public		String	fServerName
	public		Integer	fUserID = 1000
	
	override function Assoc Execute()
												
		$PMEDOCSNOTIFICATIONS.Utils.MonitoringTask()
		return Assoc{}											
	end

end
