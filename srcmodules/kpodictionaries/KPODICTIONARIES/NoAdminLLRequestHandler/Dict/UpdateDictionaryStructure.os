package KPODICTIONARIES::NoAdminLLRequestHandler::Dict

public object UpdateDictionaryStructure inherits KPODICTIONARIES::NoAdminLLRequestHandler::NoAdminLLRequestHandler
	
	override	Boolean	fEnabled = true
	override	List	fPrototype = {{'DictData', -1, 'DictData', false}, {'DictID', 2, 'DictID', false}}
	
	override function Dynamic Execute(Dynamic ctxIn, Dynamic ctxOut, Record r)
		
		Object		prgCtx	= .PrgSession()
		assoc		res = $KPODICTIONARIES.Utils.UpdateDictionaryStructure(prgCtx, r.DictID, r.DictData, r.OldDictData)
		if (res.ok)
			
			return .ok( ctxOut )
		end
		
		return .err( ctxOut, res.errMsg )
	end
	
	override function void SetPrototype()
		
		.fPrototype = {{'DictData', StringType, "DictData", false}, {'DictID', IntegerType, "DictID", false}}
	end
end