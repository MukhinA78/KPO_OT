package SAPDMWFEXTENSION

public object #'SAPDMWFExtension RequestHandlerGroup'# inherits WEBDSP::RequestHandlerGroup

	override	Boolean	fEnabled = TRUE
	override	List	fRequestHandlers = { { 'sapdmwfextension.Configure', SAPDMWFEXTENSION::Configure } }

end
