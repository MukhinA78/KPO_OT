package KPODICTIONARIES::NoAdminLLRequestHandler::Dict

public object GetCurrentDictionaryAttrs inherits KPODICTIONARIES::NoAdminLLRequestHandler::NoAdminLLRequestHandler
	
	override	Boolean	fEnabled = true
	override	List	fPrototype = {{'currentDictionaryID', IntegerType, 'currentDictionaryID', false}}
	
	override function Dynamic Execute(Dynamic ctxIn, Dynamic ctxOut, Record r)
		
		Object prgCtx	= .PrgSession()
		assoc res = $KPODICTIONARIES.Utils.GetDictionaryAttrs(prgCtx, r.currentDictionaryID)
		
		Dynamic DicrionaryAttrsDataJson = $KPODICTIONARIES.Utils.ConvertToJSONEsc(prgCtx, (res.ok)?res.data:"[]")
		String outString = ""
		outString	= "{""DicrionaryAttrsData"":" + DicrionaryAttrsDataJson.outstring
		outString	+= "}"
		
		return $SSCOMMON.Utils.sendJSON(ctxOut, this, outString)
	end
	
	override function void SetPrototype()
		
		.fPrototype ={{'currentDictionaryID', IntegerType, "currentDictionaryID", false}}
	end
end