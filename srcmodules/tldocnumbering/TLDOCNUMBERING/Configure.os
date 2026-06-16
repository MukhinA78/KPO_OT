package TLDOCNUMBERING

public object Configure inherits WEBADMIN::AdminRequestHandler::Configure

	override	Boolean	fEnabled = TRUE
	override	String	fFuncPrefix = 'TLdocnumbering'
	override	Boolean	fHasDbSchema = TRUE
end