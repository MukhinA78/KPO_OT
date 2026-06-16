package SAPDMWFEXTENSION

public object SapdmwfextensionGlobals inherits KERNEL::Globals

	public		Object	AgentDataUtils = SAPDMWFEXTENSION::AgentDataUtils
	public		Object	SapdmViewUtils = SAPDMWFEXTENSION::SapdmViewUtils
	public		Object	WFButtonLocalization = SAPDMWFEXTENSION::WFButtonLocalization
	public		Object	WFTaskInstructions = SAPDMWFEXTENSION::WFTaskInstructions
	override	List	f__InitObjs = { SAPDMWFEXTENSION::#'SAPDMWFExtension WebModule'#, 
										SAPDMWFEXTENSION::#'SAPDMWFExtension RequestHandlerGroup'#, 
										SAPDMWFEXTENSION::AgentTask, 
										SAPDMWFEXTENSION::AgentTaskPaint, 
										SAPDMWFEXTENSION::AgentTaskWork, 
										SAPDMWFEXTENSION::WFSapdmView, 
										SAPDMWFEXTENSION::SapdmView, 
										SAPDMWFEXTENSION::SapdmViewWork, 
										SAPDMWFEXTENSION::SapdmWFExtCallbackScripts }

end
