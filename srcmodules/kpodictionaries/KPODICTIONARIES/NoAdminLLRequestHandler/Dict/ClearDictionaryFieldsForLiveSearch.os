package KPODICTIONARIES::NoAdminLLRequestHandler::Dict

public object ClearDictionaryFieldsForLiveSearch inherits KPODICTIONARIES::NoAdminLLRequestHandler::NoAdminLLRequestHandler
	
	override	Boolean	fEnabled = true
	override	List	fPrototype = {{'DictID', IntegerType, 'DictID', false}}
	
	override function Dynamic Execute(Dynamic ctxIn, Dynamic ctxOut, Record r)
		
		Object	prgCtx = .PrgSession()
		Assoc	ret = $KPODICTIONARIES.Utils.ClearDictionaryFieldsForLiveSearch(prgCtx, r.DictID)
		return $SSCOMMON.Utils.sendJSON(ctxOut, this, Web.ToJSON(ret))
	end
end