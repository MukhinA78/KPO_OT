package KPOEXCELUTILS::LLRequestHandler

public object ExportExcel inherits KPOEXCELUTILS::LLRequestHandler::LLRequestHandler
	
	override Boolean fEnabled = false
	
	override function Dynamic Execute( \
			Dynamic		ctxIn, \
			Dynamic		ctxOut, \
			Record		request )
			
		return Undefined
	end
	
end
