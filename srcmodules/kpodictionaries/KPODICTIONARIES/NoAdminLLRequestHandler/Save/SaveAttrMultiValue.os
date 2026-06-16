package KPODICTIONARIES::NoAdminLLRequestHandler::Save


public object SaveAttrMultiValue inherits KPODICTIONARIES::NoAdminLLRequestHandler::NoAdminLLRequestHandler
	
	override	Boolean	fEnabled = TRUE
	override	List	fPrototype = {\
		{'currentDictionaryID', IntegerType, 'currentDictionaryID', false}, \
		{'RecordIDS', ListType, 'RecordIDS', true}, \
		{'currentDocID', 2, 'currentDocID', true}, \
		{'objID', IntegerType, 'NodeID', true} \
	}
	
	override function Dynamic Execute(Dynamic ctxIn, Dynamic ctxOut, Record r)
		
		object prgCtx = .PrgSession()
		assoc res = $KPODICTIONARIES.Utils.putValuesToMultiDictAttribute(
			prgCtx,
			r.currentDictionaryID,
			r.currentDocID,
			r.RecordIDS,
			r.filtersSql
		)
		$KPODICTIONARIES.MultyUtils.updateDisplayValue(
				prgCtx, \
				r.currentDictionaryID, \
				r.currentDocID )
		return $SSCOMMON.Utils.sendJSON(ctxOut, this, Web.ToJSON(res))
	end
end