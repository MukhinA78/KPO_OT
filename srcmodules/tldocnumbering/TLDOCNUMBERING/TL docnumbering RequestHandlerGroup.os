package TLDOCNUMBERING

public object #'TL docnumbering RequestHandlerGroup'# inherits WEBDSP::RequestHandlerGroup

	override	Boolean	fEnabled = TRUE
	override	List	fRequestHandlers = { { 'TLdocnumbering.Configure', TLDOCNUMBERING::Configure } }
end