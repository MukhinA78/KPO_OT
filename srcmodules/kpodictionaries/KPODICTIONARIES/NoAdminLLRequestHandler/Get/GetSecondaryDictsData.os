package KPODICTIONARIES::NoAdminLLRequestHandler::Get

public object GetSecondaryDictsData inherits KPODICTIONARIES::NoAdminLLRequestHandler::NoAdminLLRequestHandler
	
	override	Boolean	fEnabled = true
	override	List	fPrototype = {\
		{'primaryDictID', IntegerType, 'primaryictionaryID', false}, \
		{'recordID', IntegerType, 'recordID', false}
	}
	override function Dynamic Execute(Dynamic ctxIn, Dynamic ctxOut, Record r)
		
		Object	prgCtx = .PrgSession()
		assoc	res = $KPODICTIONARIES.CascadeUtils.getSecondaryDictsHeaderData(prgCtx, r.primaryDictID)
		res.recordID = r.recordID
		
		return $SSCOMMON.Utils.sendJSON(ctxOut, this, web.toJSON(res))
	end
end