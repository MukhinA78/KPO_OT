package KPODICTIONARIES::NoAdminLLRequestHandler::Get

public object GetDictionaryFields inherits KPODICTIONARIES::NoAdminLLRequestHandler::NoAdminLLRequestHandler
	
	override	Boolean	fEnabled = TRUE
	override	List	fPrototype = {{ 'DictID', IntegerType, 'DictID', false }}
	
	override function Dynamic Execute(Dynamic ctxIn, Dynamic ctxOut, Record r)
		
		Object prgCtx	= .PrgSession()
		
		return $SSCOMMON.Utils.sendJSON(ctxOut, this, $SSCOMMON.Utils.toJSON(
			$KPODICTIONARIES.Utils.GetDictionaryFieldsForUI(prgCtx, r.dictID, r.pk, r.pkValue, r.dictTableName)))
	end
	
	override function void SetPrototype()
		.fPrototype =\
			{\
				{'DictID', IntegerType, "DictID", false}\
			}
	end
end