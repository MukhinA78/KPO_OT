package KPODICTIONARIES::NoAdminLLRequestHandler::Get

public object GetCascadeSQL inherits KPODICTIONARIES::NoAdminLLRequestHandler::NoAdminLLRequestHandler
	
	override	Boolean	fEnabled = true
	override	List	fPrototype = {\
		{'primaryDictionaryID', IntegerType, 'primaryictionaryID', false}, \
		{'secondaryDictionaryID', IntegerType, 'secondaryDictionaryID', false}, \
		{'primaryRecordID', IntegerType, 'primaryRecordID', false}
	}
	
	override function Dynamic Execute(Dynamic ctxIn, Dynamic ctxOut, Record r)
		
		Object prgCtx = .PrgSession()
		assoc res = $KPODICTIONARIES.CascadeUtils.GetCascadeSQL(prgCtx, r.primaryDictionaryID, r.secondaryDictionaryID, r.primaryRecordID)
		return $SSCOMMON.Utils.sendJSON(ctxOut, this, web.toJSON(res))
	end
end