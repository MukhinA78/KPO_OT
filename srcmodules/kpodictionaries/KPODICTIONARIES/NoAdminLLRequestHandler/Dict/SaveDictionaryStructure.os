package KPODICTIONARIES::NoAdminLLRequestHandler::Dict

public object SaveDictionaryStructure inherits KPODICTIONARIES::NoAdminLLRequestHandler::NoAdminLLRequestHandler

	override	Boolean	fEnabled = true
	override	List	fPrototype = {{'DictData', StringType, 'DictData', false}}
	
	override function Dynamic Execute(Dynamic ctxIn, Dynamic ctxOut, Record r)
		
		Object	prgCtx = .PrgSession()
		Assoc	res = $KPODICTIONARIES.Utils.SaveDictionaryStructure(prgCtx, r.DictData)
		if (res.ok)
			return .ok(ctxOut)
		end
		
		return .err(ctxOut, res.errMsg)
	end
	
	override function void SetPrototype()
		
		.fPrototype = {{'DictData', StringType, "DictData", false}}
	end
end