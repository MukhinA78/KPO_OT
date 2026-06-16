package KPODICTIONARIES::NoAdminLLRequestHandler::Get

public object getLiveSearchDataForAttribute inherits KPODICTIONARIES::NoAdminLLRequestHandler::NoAdminLLRequestHandler
	
	override	Boolean	fEnabled = true
	override	List	fPrototype = {
		{'currentDictionaryID', 2, 'currentDictionaryID', false},
		{'dictionaryTableName', -1, 'dictionaryTableName', false},
		{'totalValuesCount', 2, 'totalValuesCount', true},
		{'isReport', 2, 'isReport', true}
	}
	
	override function Dynamic Execute(Dynamic ctxIn, Dynamic ctxOut, Record r)
		
		Object		prgCtx	= .PrgSession()
		Integer		currentDictionaryID = r.currentDictionaryID
		String		cascadeSql, query = (r.query && IsNotError(r.query)) ? r.query : "", dictionaryTableName = r.dictionaryTableName, CurrentPrimaryKey = r.CurrentPrimaryKey
		dynamic		cascadeAttrsParemeters
		assoc		cascadeSqlData
		
		if (IsFeature(r, 'cascadeAttrsParemeters'))
			
			cascadeAttrsParemeters = Web.FromJSON(r.cascadeAttrsParemeters)
			cascadeSqlData = $KPODICTIONARIES.CascadeUtils.GetCascadeAttrSQL(prgCtx, cascadeAttrsParemeters)
			if(cascadeSqlData.ok)
				
				cascadeSql = cascadeSqlData.data
			end
		end
		Dynamic		ret = $KPODICTIONARIES.Utils.getLiveSearchDataForAttribute(
							prgCtx,
							currentDictionaryID,
							query,
							dictionaryTableName,
							CurrentPrimaryKey,
							cascadeSql,
							r.instanceType,
							r.currentValue,
							r.totalValuesCount,
							r.isReport)
		return $SSCOMMON.Utils.sendJSON(ctxOut, this, web.ToJSON(ret))
	end
end