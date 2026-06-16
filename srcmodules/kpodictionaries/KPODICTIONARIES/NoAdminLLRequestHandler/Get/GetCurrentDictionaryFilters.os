package KPODICTIONARIES::NoAdminLLRequestHandler::Get

public object GetCurrentDictionaryFilters inherits KPODICTIONARIES::NoAdminLLRequestHandler::NoAdminLLRequestHandler
	
	override	Boolean	fEnabled = true
	override	List	fPrototype = {\
		{'primaryDictionaryID', IntegerType, 'primaryDictionaryID', false}, \
		{'secondaryDictionaryID', IntegerType, 'secondaryDictionaryID', false} \
	}
	override function Dynamic Execute(Dynamic ctxIn, Dynamic ctxOut, Record r)
			
			return $SSCOMMON.Utils.sendJSON(
				ctxOut,
				this,
				web.toJSON(
					$KPODICTIONARIES.Utils.GetCascadeFilters(
						.PrgSession(),
						r.primaryDictionaryID,
						r.secondaryDictionaryID)))
	end
end