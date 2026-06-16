package KPODICTIONARIES::NoAdminLLRequestHandler::Dict

public object GetCurrentDictionaryStructure inherits KPODICTIONARIES::NoAdminLLRequestHandler::NoAdminLLRequestHandler
	
	override	Boolean	fEnabled = TRUE
	override	List	fPrototype = {{'DictID', IntegerType, 'DictID', false}}
	
	override function Dynamic Execute(Dynamic ctxIn, Dynamic ctxOut, Record r)
		
		Object prgCtx = .PrgSession()
		Assoc res = $KPODICTIONARIES.Utils.GetCurrentDictionaryStructure(prgCtx, r.DictID)
		
		return $SSCOMMON.Utils.sendJSON(ctxOut, this, Web.ToJSON(res))
	end
	
	override function void SetPrototype()
		
		.fPrototype = {{'DictID', IntegerType, "DictID", false}}
	end
end