package KPODICTIONARIES::NoAdminLLRequestHandler::Dict

public object SaveMainDictionariesForFilters inherits KPODICTIONARIES::NoAdminLLRequestHandler::NoAdminLLRequestHandler
	
	override	Boolean	fEnabled = true
	override	List	fPrototype = {
		{'requestData', StringType, 'requestData', false},
		{'dictID', IntegerType, 'dictID', true}
	}
	
	override function Dynamic Execute(Dynamic ctxIn, Dynamic ctxOut, Record r)
		
		Object		prgCtx	= .PrgSession()
		assoc res = $KPODICTIONARIES.Utils.SaveCascadeStructure(prgCtx, r.dictID, r.requestData)
		if (res.ok)
			
			return .ok(ctxOut)
		end
		
		return .err(ctxOut, res.errMsg)
	end
end