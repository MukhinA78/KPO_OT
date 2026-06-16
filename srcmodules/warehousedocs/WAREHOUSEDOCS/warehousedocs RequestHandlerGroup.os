package WAREHOUSEDOCS

public object #'warehousedocs RequestHandlerGroup'# inherits WEBDSP::RequestHandlerGroup

	override	Boolean	fEnabled = TRUE
	override	List	fRequestHandlers = { { 'warehousedocs.Configure', WAREHOUSEDOCS::Configure } }

end
