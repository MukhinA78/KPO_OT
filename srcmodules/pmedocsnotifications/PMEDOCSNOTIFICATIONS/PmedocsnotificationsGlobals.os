package PMEDOCSNOTIFICATIONS

public object PmedocsnotificationsGlobals inherits KERNEL::Globals
	public 		object  Logger
	public		Object	PMEDocumentAgent = PMEDOCSNOTIFICATIONS::Agent::PMEDocumentAgent
	public		Object	Utils = PMEDOCSNOTIFICATIONS::Utils::Utils
	override	List	f__InitObjs = { PMEDOCSNOTIFICATIONS::pmedocsnotificationsWebModule, PMEDOCSNOTIFICATIONS::pmedocsnotificationsRequestHandlerGroup }
end
