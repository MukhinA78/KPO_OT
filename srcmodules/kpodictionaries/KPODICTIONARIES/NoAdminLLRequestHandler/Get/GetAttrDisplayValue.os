package KPODICTIONARIES::NoAdminLLRequestHandler::Get

public object GetAttrDisplayValue inherits KPODICTIONARIES::NoAdminLLRequestHandler::NoAdminLLRequestHandler
	
	override	Boolean	fEnabled = TRUE 
	override	List	fPrototype = {\
		{'currentDictionaryID', IntegerType, 'currentDictionaryID', false}, \
		{'dictionaryTableName', StringType, 'dictionaryTableName', false}, \
		{'CurrentPrimaryKey', StringType, 'CurrentPrimaryKey', false}, \
		{'RecordID', IntegerType, 'RecordID', false}}
	
	override function Dynamic Execute(Dynamic ctxIn, Dynamic ctxOut, Record r)
		
		Object prgCtx	= $SSCommon.Utils.getAdminPrgCtx()
		
		assoc retValue = $KPODICTIONARIES.Utils.GetAttrDisplayValue(
			prgCtx, r.currentDictionaryID,
			r.RecordID, r.dictionaryTableName, 
			r.CurrentPrimaryKey, isFeature(r, "TableFieldName") ? r.TableFieldName : undefined)
		return $SSCOMMON.Utils.sendJSON(ctxOut, this, Web.ToJSON(retValue))
	end
	
	override function void SetPrototype()
		
		.fPrototype =\
			{\
				{'currentDictionaryID', IntegerType, "currentDictionaryID", false},\
				{'dictionaryTableName', StringType, "dictionaryTableName", false},\
				{'CurrentPrimaryKey', StringType, "CurrentPrimaryKey", false},\
				{'RecordID', IntegerType, "RecordID", false}\
			}
	end
end