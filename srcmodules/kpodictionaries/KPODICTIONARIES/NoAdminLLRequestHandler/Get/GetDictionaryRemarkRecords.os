package KPODICTIONARIES::NoAdminLLRequestHandler::Get

public object GetDictionaryRemarkRecords inherits KPODICTIONARIES::NoAdminLLRequestHandler::NoAdminLLRequestHandler
	
	override	Boolean	fEnabled = TRUE
	override	List	fPrototype = {{'groupID', 2, 'groupID', FALSE}}
	
	override function Dynamic Execute(Dynamic ctxIn, Dynamic ctxOut, Record request)
		
		Object	prgCtx	= .PrgSession()
		Assoc	dictionarys = $KPODICTIONARIES.GlobalFuncs.GetDictionaryRemarkRecords(prgCtx, request.groupID)
		
		if (!dictionarys.OK)
			return $SSCOMMON.Utils.sendJSON(ctxOut, this, Web.ToJSON(dictionarys))
		end
		
		return $SSCOMMON.Utils.sendJSON(ctxOut, this, Web.ToJSON(dictionarys))
	end
	
	override function void SetPrototype()
		
		.fPrototype = {{'groupID', IntegerType, "groupID", FALSE}}
	end
end