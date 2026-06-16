package KPODICTIONARIES::NoAdminLLRequestHandler
public object returnHistoryData inherits KPODICTIONARIES::NoAdminLLRequestHandler::NoAdminLLRequestHandler

	override	Boolean	fEnabled = TRUE
	override	List	fPrototype = {\
		{'currentDocID', 2, 'currentDocID', true}, \
		{'ObjID', 2, 'currentDocID', true}, \
		{'currentAttrID', 2, 'currentAttrID', true} \
	}
	override function Dynamic Execute(\
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r)
		
		Object		prgCtx	= .PrgSession()
		String		outString 
		assoc ret = $KPODICTIONARIES.Utils.returnHistoryData(
				prgCtx, \
				r.currentDocID)
		$KPODICTIONARIES.MultyUtils.updateDisplayValue(
				prgCtx, \
				r.currentDictionaryID, \
				r.currentDocID)
		outString = Web.ToJSON(ret)
		return $SSCOMMON.Utils.sendJSON(ctxOut, this, outString)
	end
end