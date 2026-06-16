package KPODICTIONARIES::NoAdminLLRequestHandler::Dict

public object DeleteDict inherits KPODICTIONARIES::NoAdminLLRequestHandler::NoAdminLLRequestHandler
	
	override	Boolean	fEnabled = true
	override	List	fPrototype = {{'DictID', IntegerType, 'DictID', FALSE}, {'TableName', StringType, 'DictID', FALSE}}
	
	override function Dynamic Execute(Dynamic ctxIn, Dynamic ctxOut, Record r)
		
		Object	prgCtx = .PrgSession()
		Assoc	res = $KPODICTIONARIES.Utils.DeleteDictionary(prgCtx, r.DictID, r.TableName)
		if (res.ok)
			return .ok(ctxOut)
		end
		
		return .err(ctxOut, res.errMsg)
	end
	
	override function void SetPrototype()
		
		.fPrototype = {{'DictID', IntegerType, "DictID", false}}
	end
end