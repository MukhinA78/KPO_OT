package KPODICTIONARIES::Attrs

public object WebAttrMultiInteger inherits WEBATTRIBUTE::WebAttribute::#'Integer'#
	override	String	fAttrCreateHTML = 'attr/dictMultiAttrEdit.html'
	override	String	fAttrEditHTML = 'attr/dictMultiAttrEdit.html'
	override	String	fAttrPainterHTML = 'attr/dictMultiAttr.html'
	override	String	fAttrRunTimeHTML = 'attr/dictMultiAttr.html'
	override	Boolean	fEnabled = TRUE	
	public		String	fName = [KPODICTIONARIES.PmeDocDictionayMAttrXLATEMsg]
	override	Integer	fType = 620
	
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
			
			tmpStr = request.(fieldName)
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
	
	override function Assoc SubclassAttrCreate2(Object prgCtx, Record request, Assoc response)
		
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
		sqlGetCurrentPkTmpl = "SELECT InternalAttrName as currentPk FROM PMEDocs_DictionariesAttrs where DictId = %1 and IsAPrimaryKey = 1"
		sqlGetCurrentPk = Str.Format(sqlGetCurrentPkTmpl, newInfo.DictionaryID)
		if (dbConnect.StartTrans())
			dbResults = CAPI.Exec(LLConnect, sqlGetCurrentPk)
			dbConnect.EndTrans(IsNotError(dbResults))
		end
		if(IsNotError(dbResults) && Length(dbResults) > 0)
			currentPrimaryKey = dbResults[1].currentPk
		end
		
		newInfo.CurrentPrimaryKey = CurrentPrimaryKey
		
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
		
		// < CurrentPrimaryKey >
		
		sqlGetCurrentPkTmpl = "SELECT InternalAttrName as currentPk FROM PMEDocs_DictionariesAttrs where DictId = %1 and IsAPrimaryKey = 1"
		sqlGetCurrentPk = Str.Format(sqlGetCurrentPkTmpl, updateInfo.DictionaryID)
		
		if (dbConnect.StartTrans())
		
			dbResults = CAPI.Exec(LLConnect, sqlGetCurrentPk)
			dbConnect.EndTrans(IsNotError(dbResults))
		end
		
		if(IsNotError(dbResults) && Length(dbResults) > 0)
		
			CurrentPrimaryKey = dbResults[1].currentPk
		end
		
		updateInfo.CurrentPrimaryKey = CurrentPrimaryKey
		
		return assoc{"ok":true, "ErrMsg":"", "ApiError":""}
	end
end