package KPODICTIONARIES::AdminRequestHandler::MultiDictRegionsSettings

public object SaveMultiDictRegionsSettings inherits KPODICTIONARIES::AdminRequestHandler::AdminRequestHandler
	
	override	Boolean	fEnabled = true
	
	override function Dynamic Execute(\
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r)
		
		Object		prgCtx	= .PrgSession()
		Dynamic		item, data
		Assoc		indexingData
		Assoc		ret = Assoc{'ok':true, 'data':'', 'errMsg':''}
		
		if (isFeature(r, 'data'))
			data = Web.FromJSON(r.data);
			if (IsDefined(data) && IsNotError(data))
				CAPI.IniPut(prgCtx.fDbConnect.fLogin, 'PMEDOCSDICTIONARYS', 'MultiDictRegionsSettings', data)
				if (Length(data) > 0)
					for item in data
						
						if (!isFeature(indexingData, item.categoryId))
							indexingData.(item.categoryId) = Assoc.CreateAssoc()
						end
						if (isFeature(indexingData, item.categoryId) && 
							!isFeature(indexingData.(item.categoryId), item.attributeId))
							
							indexingData.(item.categoryId).(item.attributeId) = Assoc.CreateAssoc()
						end
						if (isFeature(indexingData, item.categoryId) &&
							isFeature(indexingData.(item.categoryId), item.attributeId))
							
							indexingData.(item.categoryId).(item.attributeId).(item.dictionaryField) = 
							Assoc{"postfix":item.regionPostfix, "tableName":item.tableName, "tablePK":item.teblePK }
						end
					end
					
					CAPI.IniPut(prgCtx.fDbConnect.fLogin, 'PMEDOCSDICTIONARYS', 'MultiDictRegionsIndexingSettings', indexingData)
				end
				
				ret = Assoc{'ok':true, 'data':'', 'errMsg':''}
			else
				
				ret = Assoc{'ok':false, 'data':'', 'errMsg':"Incorrect saved data"}
			end
		else
			
			ret = Assoc{'ok':false, 'data':'', 'errMsg':"Request not containing parameter data"}
		end
		return $SSCOMMON.Utils.sendJSON(ctxOut, this, Web.ToJSON(ret))
	end
end