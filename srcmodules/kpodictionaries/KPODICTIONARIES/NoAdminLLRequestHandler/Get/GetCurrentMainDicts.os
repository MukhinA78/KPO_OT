package KPODICTIONARIES::NoAdminLLRequestHandler::Get

public object GetCurrentMainDicts inherits KPODICTIONARIES::NoAdminLLRequestHandler::NoAdminLLRequestHandler

	override	Boolean	fEnabled = true
	override	List	fPrototype = { \
		{'secondaryDictionaryID', IntegerType, 'secondaryDictionaryID', false} \
	}
	override function Dynamic Execute(Dynamic ctxIn, Dynamic ctxOut, Record r)
		
		return $SSCOMMON.Utils.sendJSON(
			ctxOut,
			this,
			web.toJSON(
				$KPODICTIONARIES.Utils.GetMainDictionaries(
					.PrgSession(),
					r.secondaryDictionaryID)))
	end
end