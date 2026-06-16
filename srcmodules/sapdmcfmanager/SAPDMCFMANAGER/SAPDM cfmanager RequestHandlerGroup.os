package SAPDMCFMANAGER

public object #'SAPDM cfmanager RequestHandlerGroup'# inherits WEBDSP::RequestHandlerGroup

	override	Boolean	fEnabled = TRUE
	override	List	fRequestHandlers = { { 'SAPDMcfmanager.Configure', SAPDMCFMANAGER::Configure } }

end
