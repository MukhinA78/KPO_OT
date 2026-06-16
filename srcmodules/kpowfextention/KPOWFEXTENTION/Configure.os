package KPOWFEXTENTION

public object Configure inherits WEBADMIN::AdminRequestHandler::Configure

	override	Boolean	fEnabled = TRUE
	override	String	fFuncPrefix = 'kpowfextention'

end
