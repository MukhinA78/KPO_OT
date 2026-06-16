package KPODICTIONARIES::NoAdminLLRequestHandler::Dict

public object SaveDictionaryFieldsForLiveSearch inherits KPODICTIONARIES::NoAdminLLRequestHandler::NoAdminLLRequestHandler
	
	override	Boolean	fEnabled = true
	override	List	fPrototype = {{'DictID', IntegerType, 'DictID', false}}
	
	override function Dynamic Execute(Dynamic ctxIn, Dynamic ctxOut, Record r)
		
		Object		prgCtx	= .PrgSession()
		boolean		isAdmin = $LLIAPI.FactoryUtil.IsCreatable(prgCtx, $WebAdmin.WebAdminPrivilege.fID)
		if (!isAdmin)
			
			return .err(ctxOut, "You dont have permissions for this operation.")
		end
		
		Assoc ret = $KPODICTIONARIES.Utils.SaveDictionaryFieldsForLiveSearch(prgCtx, r.DictID, r.data)
		
		return $SSCOMMON.Utils.sendJSON(ctxOut, this, Web.ToJSON(ret))
	end
end