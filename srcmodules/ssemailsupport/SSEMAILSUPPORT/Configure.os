package SSEMAILSUPPORT

public object Configure inherits WEBADMIN::AdminRequestHandler::Configure
	
	override	Boolean	fEnabled = true
	override	String	fFuncPrefix = 'SSEMailSupport'
end
