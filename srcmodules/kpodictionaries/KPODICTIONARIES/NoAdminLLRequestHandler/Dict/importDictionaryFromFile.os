package KPODICTIONARIES::NoAdminLLRequestHandler::Dict

public object importDictionaryFromFile inherits KPODICTIONARIES::NoAdminLLRequestHandler::NoAdminLLRequestHandler
	
	override	Boolean	fEnabled = true
	
	override function Dynamic Execute(Dynamic ctxIn, Dynamic ctxOut, Record r)
		
		Object prgCtx	= .PrgSession()
		assoc res = $KPODICTIONARIES.Utils.importDictionaryFromFile(prgCtx, r.document)
		
		if (!res.ok)
			
			return .err(ctxOut, res.errMsg)
		end
		
		return .ok(ctxOut)
	end
end