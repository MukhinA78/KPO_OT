package KPODICTIONARIES::Attrs

public object WebAttrInteger inherits WEBATTRIBUTE::WebAttribute::#'Integer'#
	
	override	String	fAttrCreateHTML = 'attr/dictAttrEdit.html'
	override	String	fAttrEditHTML = 'attr/dictAttrEdit.html'
	override	String	fAttrPainterHTML = 'attr/dictAttr.html'
	override	String	fAttrRunTimeHTML = 'attr/dictAttr.html'
	override	Boolean	fEnabled = TRUE
	public		String	fName = [KPODICTIONARIES.PmeDocDictionayAttrXLATEMsg]
	override	Integer	fType = 600
	
	override function Assoc GetValueFromRequest(\
		Object		prgCtx, \
		Record		request, \
		Assoc		response, \
		Assoc		defAssoc, \
		String		fieldName, \
		Assoc		valueAssoc)
		
		String		tmpStr
		Integer		value = UNDEFINED
		
		if IsFeature(request, fieldName)
			
			tmpStr = str.string(request.(fieldName))
			
			if Length(tmpStr) > 0
				
				value = Str.StringToInteger(tmpStr)
				
				if IsUndefined(value)
					
					value = UNDEFINED
				end
			else
				value = UNDEFINED
			end
		end
		
		return assoc{"ok":true, "ErrMsg":"", "ApiError":"", "Value":value}
	end
	
	override function Assoc SubclassAttrCreate2(\
		Object		prgCtx, \
		Record		request, \
		Assoc		response)
		
		Assoc		newInfo = response.data.NewInfo
		String		CurrentPrimaryKey = "TablePrimaryKey", \
					sqlGetCurrentPkTmpl, \
					sqlGetCurrentPk
		Object				dbConnect	=	prgCtx.fDbConnect
		CAPICONNECT			LLConnect	=	dbConnect.fConnection
		Dynamic				dbResults
		
		if IsFeature(request, 'DictionaryID')
			
			newInfo.DictionaryID = Str.StringToValue(request.DictionaryID)
		end
		if IsFeature(request, 'DictionaryTableName')
		
			newInfo.DictionaryTableName = request.DictionaryTableName
		end
		if IsFeature(request, 'CurrentPrimaryKey')
		
			newInfo.CurrentPrimaryKey = request.CurrentPrimaryKey
		end
		if IsFeature(request, 'DictionaryDisplayFieldName')
			
			newInfo.DictionaryDisplayFieldName = request.DictionaryDisplayFieldName
		end
		if IsFeature(request, 'TableFieldName')
			
			newInfo.TableFieldName = request.TableFieldName
		end
		if IsFeature(request, 'AnotherAttrNum')
			
			newInfo.AnotherAttrNum = Str.StringToValue(request.AnotherAttrNum)
		end
		
		sqlGetCurrentPkTmpl = "SELECT InternalAttrName as currentPk FROM PMEDocs_DictionariesAttrs where DictId = %1 and IsAPrimaryKey = 1"
		sqlGetCurrentPk = Str.Format(sqlGetCurrentPkTmpl, newInfo.DictionaryID)
		
		if (dbConnect.StartTrans())
			
			dbResults = CAPI.Exec(LLConnect, sqlGetCurrentPk)
			dbConnect.EndTrans(IsNotError(dbResults))
		end
		if (IsNotError(dbResults) && Length(dbResults) > 0)
			
			currentPrimaryKey = dbResults[1].currentPk
		end
		
		newInfo.CurrentPrimaryKey = CurrentPrimaryKey
		
		// set < DictionaryDisplayFieldName >
		String sqlDisplayFieldNameTmpl = "SELECT InternalAttrName as DisplayFieldName FROM PMEDocs_DictionariesAttrs where DictId = %1 and IsShowInAttribute = 1"
		String sqlGetDisplayFieldName = Str.Format(sqlDisplayFieldNameTmpl, newInfo.DictionaryID)
		String DisplayFieldName = "DisplayFieldName"
		if (dbConnect.StartTrans())
			
			dbResults = CAPI.Exec(LLConnect, sqlGetDisplayFieldName)
			dbConnect.EndTrans(IsNotError(dbResults))
		end
		if (IsNotError(dbResults) && Length(dbResults) > 0)
		
			DisplayFieldName = dbResults[1].DisplayFieldName
		end
		
		newInfo.DictionaryDisplayFieldName = DisplayFieldName
		
		return assoc{"ok":true, "ErrMsg":"", "ApiError":""}
	end
	
	override function Assoc SubclassAttrEdit2(Object prgCtx, Record request, Assoc response)
		
		Assoc		updateInfo = response.data.UpdateInfo
		
		String		CurrentPrimaryKey = "TablePrimaryKey", \
					sqlGetCurrentPkTmpl, \
					sqlGetCurrentPk
		
		Object				dbConnect	=	prgCtx.fDbConnect
		CAPICONNECT			LLConnect	=	dbConnect.fConnection
		Dynamic				dbResults
		
		if IsFeature(request, 'DictionaryID')
			
			updateInfo.DictionaryID = Str.StringToValue(request.DictionaryID)
		end
		if IsFeature(request, 'DictionaryTableName')
			
			updateInfo.DictionaryTableName = request.DictionaryTableName
		end
		
		if IsFeature(request, 'TableFieldName')
			
			updateInfo.TableFieldName = request.TableFieldName
		end
		if IsFeature(request, 'AnotherAttrNum')
			
			updateInfo.AnotherAttrNum = Str.StringToValue(request.AnotherAttrNum)
		end
		
		sqlGetCurrentPkTmpl = "SELECT InternalAttrName as currentPk FROM PMEDocs_DictionariesAttrs where DictId = %1 and IsAPrimaryKey = 1"
		sqlGetCurrentPk = Str.Format(sqlGetCurrentPkTmpl, updateInfo.DictionaryID)
		
		if (dbConnect.StartTrans())
		
			dbResults = CAPI.Exec(LLConnect, sqlGetCurrentPk)
			dbConnect.EndTrans(IsNotError(dbResults))
		end
		if (IsNotError(dbResults) && Length(dbResults) > 0)
			
			CurrentPrimaryKey = dbResults[1].currentPk
		end
		//
		updateInfo.CurrentPrimaryKey = CurrentPrimaryKey
		
		// set < DictionaryDisplayFieldName >
		String sqlDisplayFieldNameTmpl = "SELECT InternalAttrName as DisplayFieldName FROM PMEDocs_DictionariesAttrs where DictId = %1 and IsShowInAttribute = 1"
		String sqlGetDisplayFieldName = Str.Format(sqlDisplayFieldNameTmpl, updateInfo.DictionaryID)
		String DisplayFieldName = "DisplayFieldName"
		if (dbConnect.StartTrans())
			
			dbResults = CAPI.Exec(LLConnect, sqlGetDisplayFieldName)
			dbConnect.EndTrans(IsNotError(dbResults))
		end
		if (IsNotError(dbResults) && Length(dbResults) > 0)
			
			DisplayFieldName = dbResults[1].DisplayFieldName
		end
		//
		updateInfo.DictionaryDisplayFieldName = DisplayFieldName
		
		return assoc{"ok":true, "ErrMsg":"", "ApiError":""}
	end
end