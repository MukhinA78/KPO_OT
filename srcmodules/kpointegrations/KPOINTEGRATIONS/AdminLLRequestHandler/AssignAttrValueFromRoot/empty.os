package KPOINTEGRATIONS::AdminLLRequestHandler::AssignAttrValueFromRoot

public object empty inherits KPOINTEGRATIONS::AdminLLRequestHandler::AdminLLRequestHandler
	override	Boolean	fEnabled = TRUE
	override	String	fHTMLFile = 'AssignAttrValueFromRoot\empty.html'
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		return undefined
	end
end
