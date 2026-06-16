package KPODICTIONARIES::NoAdminLLRequestHandler::Get

public object GetDictionaryColumnData inherits KPODICTIONARIES::NoAdminLLRequestHandler::NoAdminLLRequestHandler
	
	override	Boolean	fEnabled = true
	override	List	fPrototype = {
		{'dictID', IntegerType, 'dictID', false},
		{'dictFieldID', IntegerType, 'dictFieldID', false}
	}
	
	override function Dynamic Execute(\
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r)
		
		Object		prgCtx	= .PrgSession()
		
		Assoc		res,
					dictionaryAttrsData	= $KPODICTIONARIES.Utils.GetDictionaryFields(prgCtx, r.DictID),
					dictionaryHeaderData = $KPODICTIONARIES.Utils.getCurrentDictionaryHeaderData( prgCtx, r.DictID)
		String		tableName, pK = undefined, columnName = undefined, actualLocale = $KPODICTIONARIES.Utils.GetUserLocale(prgCtx)
		if !(dictionaryHeaderData.ok && dictionaryAttrsData.ok)
			return $SSCOMMON.Utils.sendJSON(ctxOut, this, $SSCOMMON.Utils.toJSON(assoc{"ok" : false, "errMsg" : str.format("Error get data for dictionary ID:%1 FieldID:%2", r.DictID, r.dictFieldID)}))
		end
		tableName = dictionaryHeaderData.DictHeader.(actualLocale).TableName
		pK = dictionaryHeaderData.DictHeader.(actualLocale).pK
		integer i
		for (i = 1; i <= length(dictionaryAttrsData.value); i += 1)
			
			if (dictionaryAttrsData.value[ i ].ID == r.dictFieldID)
				columnName = dictionaryAttrsData.value[ i ].InternalAttrName
			end
		end
		if (columnName == undefined)
			return $SSCOMMON.Utils.sendJSON(ctxOut, this, $SSCOMMON.Utils.toJSON(assoc{"ok" : false, "errMsg" : str.format("Error get Column Name for dictionary ID:%1 FieldID:%2", r.DictID, r.dictFieldID)}))
		end
		if (pK == undefined)
			return $SSCOMMON.Utils.sendJSON(ctxOut, this, $SSCOMMON.Utils.toJSON(assoc{"ok" : false, "errMsg" : str.format("Error get pK for dictionary ID:%1 FieldID:%2", r.DictID, r.dictFieldID)}))
		end
		
		
		String sqlStr = str.format("select [%1] value, [%2] name  from [%3]", pK, columnName, tableName)
		res = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlStr)
			
		return $SSCOMMON.Utils.sendJSON(ctxOut, this, $SSCOMMON.Utils.toJSON(res))
	end
	
	override function void SetPrototype()
		.fPrototype =\
			{\
				{'dictID', IntegerType, "dictID", FALSE}, \
				{'dictFieldID', IntegerType, "dictFieldID", FALSE} \
			}
	end
end