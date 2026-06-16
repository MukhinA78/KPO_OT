package SAPDMUTILS

public object #'SAPDMUtils RequestHandlerGroup'# inherits WEBDSP::RequestHandlerGroup

	override	Boolean	fEnabled = TRUE
	override	List	fRequestHandlers = { { 'sapdmutils.Configure', SAPDMUTILS::Configure } }

end
