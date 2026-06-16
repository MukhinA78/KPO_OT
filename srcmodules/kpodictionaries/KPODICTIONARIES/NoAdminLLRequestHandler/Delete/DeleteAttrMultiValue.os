package KPODICTIONARIES::NoAdminLLRequestHandler::Delete

public object DeleteAttrMultiValue inherits KPODICTIONARIES::NoAdminLLRequestHandler::NoAdminLLRequestHandler
	
	override	Boolean	fEnabled = TRUE
	override	List	fPrototype = {\
		{'currentDictionaryID', 2, 'currentDictionaryID', true}, \
		{'RecordIDS', ListType, 'RecordIDS', true}, \
		{'currentDocID', 2, 'currentDocID', true}
	}
	
	override function Dynamic Execute(\
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r)
		
		Object		prgCtx	= .PrgSession()
		
		assoc dbRes = $KPODICTIONARIES.Utils.deleteAttrMultiValue(\
				prgCtx, 
				r.currentDictionaryID, \
				r.currentDocID, \
				r.RecordIDS)
		$KPODICTIONARIES.MultyUtils.updateDisplayValue(
				prgCtx, \
				r.currentDictionaryID, \
				r.currentDocID)
		return $SSCOMMON.Utils.sendJSON(ctxOut, this, Web.ToJSON(dbRes))
	end
end