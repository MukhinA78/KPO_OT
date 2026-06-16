package KPODICTIONARIES::NoAdminLLRequestHandler::Save

public object SaveValueToDictionary inherits KPODICTIONARIES::NoAdminLLRequestHandler::NoAdminLLRequestHandler
	
	override	Boolean	fEnabled = true
	override	List	fPrototype = {\
		{'pkValue', IntegerType, 'pkValue', true}, \
		{'pk', StringType, 'Primary key', true}, \
		{'Data', StringType, 'Record data', true} \
	}
	
	override function Dynamic Execute(Dynamic ctxIn, Dynamic ctxOut, Record r)
		
		Object prgCtx = .PrgSession()
		assoc	res = $KPODICTIONARIES.Utils.SaveValueToDictionary(prgCtx, Web.FromJSON(r.Data), r.pk, r.pkValue)
		return $SSCOMMON.Utils.sendJSON(ctxOut, this, Web.ToJSON(res))
	end
end