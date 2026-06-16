package KPODICTIONARIES::NoAdminLLRequestHandler::Dict

public object SaveCascadeFilters inherits KPODICTIONARIES::NoAdminLLRequestHandler::NoAdminLLRequestHandler
	
	override	Boolean	fEnabled = true
	override	List	fPrototype = {{'requestData', StringType, 'requestData', false}}
	
	override function Dynamic Execute(Dynamic ctxIn, Dynamic ctxOut, Record r)
		
		Object prgCtx	= .PrgSession()
		Assoc res = $KPODICTIONARIES.Utils.SaveCascadeFilters(prgCtx, r.requestData)
		
		if (res.ok)
			
			return .ok(ctxOut)
		end
		
		return .err(ctxOut, res.errMsg)
	end
	
	override function void SetPrototype()
		
		.fPrototype = {{'requestData', StringType, "requestData", false}}
	end
end