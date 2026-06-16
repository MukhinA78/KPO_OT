package KPODICTIONARIES::NoAdminLLRequestHandler::Get

public object GetCurrentDictionaryData inherits KPODICTIONARIES::NoAdminLLRequestHandler::NoAdminLLRequestHandler
	
	override	Boolean	fEnabled = true
	override	List	fPrototype = {\
		{'currentDictionaryID', IntegerType, 'currentDictionaryID', false}
	}
	override function Dynamic Execute(Dynamic ctxIn, Dynamic ctxOut, Record r)
		
		Object prgCtx	 = .PrgSession()
		return $SSCOMMON.Utils.sendJSON(ctxOut, this,
			web.toJSON($KPODICTIONARIES.Utils.getCurrentDictionaryDataForUI(
				prgCtx, assoc{
					"cascadeParemeters": (isFeature(r, "cascadeParemeters")) ? r.cascadeParemeters : undefined,
					"currentDictionaryID": (isFeature(r, "currentDictionaryID")) ? r.currentDictionaryID : undefined,
					"filtersData": (isFeature(r, "filtersData")) ? r.filtersData : undefined,
					"cascadeAttrsParemeters": (isFeature(r, "cascadeAttrsParemeters")) ? r.cascadeAttrsParemeters : undefined,
					"sort": (isFeature(r, "sort")) ? r.sort : undefined,
					"IsAttribute": (isFeature(r, "IsAttribute")) ? r.IsAttribute : undefined,
					"IsSearch": (isFeature(r, "IsSearch")) ? r.IsSearch : undefined,
					"page": (isFeature(r, "page")) ? r.page : undefined,
					"limit": (isFeature(r, "limit")) ? r.limit : undefined
				}, .Url())))
	end
end