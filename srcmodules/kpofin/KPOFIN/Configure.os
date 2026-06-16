package KPOFIN

public object Configure inherits WEBADMIN::AdminRequestHandler::Configure
	
	override	Boolean	fEnabled = TRUE
	override	String	fFuncPrefix = 'kpofin'
	
end
