package SSEMAILSUPPORT

public object #'SS EMailSupport RequestHandlerGroup'# inherits WEBDSP::RequestHandlerGroup

	override	Boolean	fEnabled = TRUE
	override	List	fRequestHandlers = { { 'SSEMailSupport.Configure', SSEMAILSUPPORT::Configure } }
end
