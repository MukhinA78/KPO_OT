package KPODICTIONARIES::NoAdminLLRequestHandler::Delete
 
public object DeleteAllAttrMultiValue inherits KPODICTIONARIES::NoAdminLLRequestHandler::NoAdminLLRequestHandler
	
	override	Boolean	fEnabled = TRUE
	override	List	fPrototype = {\
		{'currentDictionaryID', IntegerType, 'currentDictionaryID', false}, \
		{'filtersSql', StringType, 'currentVersion', false}, \
		{'currentDocID', IntegerType, 'currentDocID', false}, \
		{'ObjID', IntegerType, 'ObjID', true} \ 
	}
	
	override function Dynamic Execute(\
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r)
		
		Object		prgCtx	= .PrgSession()
		
		assoc dbRes = $KPODICTIONARIES.Utils.deleteAllAttrMultiValue(\
				prgCtx, 
				r.currentDictionaryID, \
				r.currentDocID, \
				r.filtersSql)
		$KPODICTIONARIES.MultyUtils.updateDisplayValue(
				prgCtx, \
				r.currentDictionaryID, \
				r.currentDocID)
		return $SSCOMMON.Utils.sendJSON(ctxOut, this, Web.ToJSON(dbRes))
	end
end